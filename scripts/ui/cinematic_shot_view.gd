extends Control
## Tek çekimin canlı görüntüsü: durağan resim üstünde sonsuz kamera salınımı, derinlik kayması,
## ışık/sis ve parçacıklar. Zamanlayıcısı yoktur; oynatıcı ne kadar beklerse o kadar yaşar.

const PICTURE_ASPECT := 16.0 / 9.0
## Kamera "to" noktasına bu zaman sabitiyle yaklaşır, hiçbir zaman çarpıp durmaz.
const PUSH_TAU := 7.0
## Geniş ekranda (20:9) kesilen payın çoğu alttan gider; yüzler yukarıda kalır.
const CROP_UP_BIAS := 0.25
const PARALLAX := Vector2(0.013, 0.008)
const EDGE_MARGIN := 0.010
const BLINK_SEC := 0.16
const MAX_LIGHTS := 4
const LOW_MOTION := 0.3
const FX_DIR := "res://assets/cinematics/fx/"

const SHADER_CODE := "shader_type canvas_item;
uniform sampler2D picture : source_color, filter_linear, repeat_disable;
uniform sampler2D blink_picture : source_color, filter_linear, repeat_disable;
uniform sampler2D depth_map : filter_linear, repeat_disable;
uniform sampler2D fog_noise : filter_linear, repeat_enable, hint_default_black;
uniform bool has_depth = false;
uniform float blink = 0.0;
uniform vec2 center = vec2(0.5);
uniform vec2 extent = vec2(1.0);
uniform vec2 parallax = vec2(0.0);
uniform vec4 light_shape[4];
uniform vec4 light_color[4];
uniform vec4 fog = vec4(0.0);
uniform vec2 fog_scroll = vec2(0.0);
uniform float fog_top = 0.5;
uniform vec4 sweep = vec4(0.0);
uniform vec2 sweep_shape = vec2(0.0, 0.2);

void fragment() {
	vec2 uv = center + (UV - 0.5) * extent;
	float near = has_depth ? texture(depth_map, uv).r : smoothstep(0.25, 1.0, uv.y) * 0.7;
	uv += parallax * (near - 0.45);
	vec3 c = texture(picture, uv).rgb;
	if (blink > 0.0) {
		c = mix(c, texture(blink_picture, uv).rgb, blink);
	}
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	if (fog.a > 0.0) {
		float n = texture(fog_noise, uv * vec2(1.1, 1.5) + fog_scroll).r;
		n *= texture(fog_noise, uv * vec2(1.9, 2.3) - fog_scroll * 0.7).r * 1.8;
		float band = smoothstep(fog_top, fog_top + 0.35, uv.y);
		c = mix(c, fog.rgb, clamp(n * band * fog.a, 0.0, 0.7));
	}
	for (int i = 0; i < 4; i++) {
		if (light_color[i].a != 0.0) {
			vec2 d = (uv - light_shape[i].xy) * vec2(1.7778, 1.0);
			float fall = exp(-dot(d, d) / (light_shape[i].z * light_shape[i].z) * 2.5);
			c += light_color[i].rgb * (light_color[i].a * fall * (0.12 + lum));
		}
	}
	if (sweep.a > 0.0) {
		float s = (uv.x + uv.y * 0.35 - sweep_shape.x) / sweep_shape.y;
		c += sweep.rgb * (sweep.a * exp(-s * s) * (0.35 + lum));
	}
	vec2 v = UV - 0.5;
	c *= 1.0 - dot(v, v) * 0.16;
	COLOR = vec4(c, COLOR.a);
}
"

static var _shader: Shader = null
static var _fog_texture: Texture2D = null

var shot: Dictionary = {}
var time := 0.0
var motion := 1.0

var _frame: ColorRect
var _material: ShaderMaterial
var _pages: Control
var _page_state: Array[Dictionary] = []
var _page_textures: Array[Texture2D] = []
var _particles: Array[CPUParticles2D] = []
var _has_blink := false
var _next_blink := 2.6
var _shake_left := 0.0
var _center := Vector2(0.5, 0.5)
var _extent := Vector2.ONE


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true


## `picture` hiçbir zaman null gelmez (oynatıcı yedek fon verir); `depth` ve `blink` null olabilir.
func setup(shot_data: Dictionary, picture: Texture2D, depth: Texture2D, blink: Texture2D, motion_on: bool) -> void:
	shot = shot_data
	motion = 1.0 if motion_on else LOW_MOTION
	_shake_left = 0.45 if motion_on and shot.has("shake") else 0.0
	_has_blink = blink != null
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER_CODE
	_material = ShaderMaterial.new()
	_material.shader = _shader
	_material.set_shader_parameter("picture", picture)
	if blink != null:
		_material.set_shader_parameter("blink_picture", blink)
	_material.set_shader_parameter("has_depth", depth != null)
	if depth != null:
		_material.set_shader_parameter("depth_map", depth)
	var fog: Dictionary = shot.get("fog", {})
	if not fog.is_empty():
		var fc: Color = fog["color"]
		_material.set_shader_parameter("fog_noise", _get_fog_texture())
		_material.set_shader_parameter("fog", Vector4(fc.r, fc.g, fc.b, float(fog["power"]) * 1.6))
		_material.set_shader_parameter("fog_top", float(fog["top"]))
	_frame = ColorRect.new()
	_frame.name = "Picture"
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame.material = _material
	add_child(_frame)
	_build_pages()
	_build_particles()
	resized.connect(_place_particles)


func _process(delta: float) -> void:
	time += minf(delta, 0.1)
	_update_camera()
	_update_lights()
	_update_blink()
	if _pages != null:
		_step_pages(minf(delta, 0.1))
		_pages.queue_redraw()


## Resim noktasını (0–1) bu kontrolün pikseline çevirir.
func picture_to_view(at: Vector2) -> Vector2:
	return ((at - _center) / _extent + Vector2(0.5, 0.5)) * size


func _update_camera() -> void:
	if size.x < 1.0 or size.y < 1.0:
		return
	var from: Vector3 = shot.get("from", Vector3(0.5, 0.5, 1.08))
	var to: Vector3 = shot.get("to", Vector3(0.5, 0.5, 1.14))
	var cam := from.lerp(to, 1.0 - exp(-time / PUSH_TAU))
	## Periyotları birbirine oturmayan salınımlar: döngü noktası hiç belli olmaz.
	var sway := Vector2(
		sin(time * 0.43) * 0.7 + sin(time * 0.19 + 1.3) * 0.3,
		sin(time * 0.31 + 0.8) * 0.6 + sin(time * 0.23) * 0.4) * motion
	var zoom := maxf(1.04, cam.z * (1.0 + sin(time * 0.27) * 0.006 * motion))
	var aspect := size.x / size.y
	var ext := Vector2.ONE
	if aspect > PICTURE_ASPECT:
		ext.y = PICTURE_ASPECT / aspect
	else:
		ext.x = aspect / PICTURE_ASPECT
	var center := Vector2(cam.x, cam.y - (1.0 - ext.y) * CROP_UP_BIAS / zoom)
	center += sway * Vector2(0.006, 0.005)
	_extent = ext / zoom
	if _shake_left > 0.0:
		_shake_left = maxf(0.0, _shake_left - get_process_delta_time())
		var amount := float(shot["shake"]) * (_shake_left / 0.45) / size.x
		center += Vector2(sin(time * 71.0), cos(time * 83.0)) * amount
	var half := _extent * 0.5 + Vector2(EDGE_MARGIN, EDGE_MARGIN)
	_center = Vector2(
		clampf(center.x, minf(half.x, 0.5), maxf(1.0 - half.x, 0.5)),
		clampf(center.y, minf(half.y, 0.5), maxf(1.0 - half.y, 0.5)))
	_material.set_shader_parameter("center", _center)
	_material.set_shader_parameter("extent", _extent)
	_material.set_shader_parameter("parallax", -sway * PARALLAX)
	_material.set_shader_parameter("fog_scroll", Vector2(time * 0.011, time * 0.003))
	var sweep: Dictionary = shot.get("sweep", {})
	if not sweep.is_empty():
		var sc: Color = sweep["color"]
		_material.set_shader_parameter("sweep", Vector4(sc.r, sc.g, sc.b, float(sweep["power"])))
		_material.set_shader_parameter("sweep_shape",
			Vector2(0.65 + sin(time * 0.24 - 1.2) * 0.75, float(sweep["width"])))


func _update_lights() -> void:
	var shapes: Array[Vector4] = []
	var colors: Array[Vector4] = []
	for i in MAX_LIGHTS:
		shapes.append(Vector4(0.0, 0.0, 1.0, 0.0))
		colors.append(Vector4.ZERO)
	var lights: Array = shot.get("lights", [])
	for i in mini(lights.size(), MAX_LIGHTS):
		var l: Dictionary = lights[i]
		var at: Vector2 = l["at"]
		var c: Color = l["color"]
		shapes[i] = Vector4(at.x, at.y, float(l["r"]), 0.0)
		colors[i] = Vector4(c.r, c.g, c.b, float(l["power"]) * 1.9 * _light_level(String(l["mode"]), float(i) * 2.1))
	_material.set_shader_parameter("light_shape", shapes)
	_material.set_shader_parameter("light_color", colors)


## 0–1 arası parlaklık. Sert yanıp sönme yok; hareket ayarı kapalıyken oynama iyice azalır.
func _light_level(mode: String, phase: float) -> float:
	match mode:
		"pulse":
			return 0.62 + sin(time * 1.5 + phase) * 0.36 * maxf(motion, 0.4)
		"candle":
			return 0.72 + (sin(time * 7.3 + phase) * 0.12 + sin(time * 11.9 + phase * 1.7) * 0.08 + sin(time * 2.1 + phase) * 0.10) * motion
		"flicker":
			var dip := smoothstep(0.90, 1.0, sin(time * 0.9 + phase) * 0.6 + sin(time * 2.3) * 0.4)
			return 0.85 - dip * 0.45 * motion
		"fade":
			return maxf(0.06, exp(-time / 5.0)) * (0.9 + sin(time * 2.0) * 0.1 * motion)
	return 0.8


func _update_blink() -> void:
	if not _has_blink:
		return
	var amount := 0.0
	if time >= _next_blink:
		amount = 1.0
		if time >= _next_blink + BLINK_SEC:
			amount = 0.0
			_next_blink = time + 3.1 + fmod(time * 1.37, 2.6)
	_material.set_shader_parameter("blink", amount)


static func _get_fog_texture() -> Texture2D:
	if _fog_texture == null:
		var noise := FastNoiseLite.new()
		noise.seed = 314
		noise.frequency = 0.016
		noise.fractal_octaves = 3
		var img := noise.get_seamless_image(256, 128)
		_fog_texture = ImageTexture.create_from_image(img)
	return _fog_texture


## ---- Kitap sayfaları: her sayfa kıvrılan üç boyutlu bir şerit olarak çizilir. ----
func _build_pages() -> void:
	var cfg: Dictionary = shot.get("pages", {})
	if cfg.is_empty():
		return
	for i in 3:
		var tex := _fx_texture("page_%d.webp" % (i + 1))
		if tex != null:
			_page_textures.append(tex)
	if _page_textures.is_empty():
		return
	_pages = Control.new()
	_pages.name = "Pages"
	_pages.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pages.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pages.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_pages.draw.connect(_draw_pages)
	add_child(_pages)
	var count := int(cfg["count"])
	for i in count:
		var life := 8.0 + fmod(i * 1.93, 3.0)
		_page_state.append({
			"life": life, "age": life * float(i) / count, "seed": i * 2.399,
			"tex": i % _page_textures.size(), "far": 0.55 + fmod(i * 0.618, 1.0) * 0.75,
		})


func _step_pages(delta: float) -> void:
	for p in _page_state:
		p["age"] = float(p["age"]) + delta * lerpf(0.55, 1.0, motion)
		if float(p["age"]) >= float(p["life"]):
			p["age"] = 0.0
			p["seed"] = float(p["seed"]) + 1.7


func _draw_pages() -> void:
	var cfg: Dictionary = shot["pages"]
	var origin: Vector2 = cfg["at"]
	var clear_left := float(cfg.get("clear_left", -1.0))
	var unit := size.y / _extent.y
	for p in _page_state:
		var t := float(p["age"]) / float(p["life"])
		var seed_v := float(p["seed"])
		var far := float(p["far"])
		## Kitaptan kalkar, genişleyen bir sarmalla yükselir ve sönerek kaybolur.
		var angle := seed_v + t * 4.2
		var radius := 0.05 + 0.34 * pow(t, 0.8) * far
		var at := origin + Vector2(
			cos(angle) * radius * 0.85 + 0.10 * t,
			sin(angle) * radius * 0.30 - 0.70 * pow(t, 0.9))
		var center := picture_to_view(at)
		var alpha := smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.72, 1.0, t))
		if clear_left >= 0.0:
			alpha *= smoothstep(clear_left, clear_left + 0.06, at.x)
		if alpha <= 0.01:
			continue
		var height := unit * 0.105 * far * lerpf(0.45, 1.0, smoothstep(0.0, 0.25, t))
		var spin := sin(seed_v + time * 0.5) * 0.7 + t * 1.6
		var turn := cos(seed_v * 1.7 + time * 0.9 * lerpf(0.5, 1.0, motion))
		var bend := sin(seed_v + time * 1.7) * 0.22
		var glow := Color(1.0, 0.80, 0.78).lerp(Color.WHITE, smoothstep(0.1, 0.6, t))
		_draw_page(_page_textures[int(p["tex"])], center, height, spin, turn, bend, Color(glow, alpha))


func _draw_page(tex: Texture2D, center: Vector2, height: float, spin: float, turn: float, bend: float, tint: Color) -> void:
	const COLS := 5
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var width := height * 0.75
	## Tam yandan bakışta bile ince bir kenar kalsın.
	var squash := signf(turn) * maxf(absf(turn), 0.12) if turn != 0.0 else 0.12
	for i in COLS + 1:
		var u := float(i) / COLS
		var curve := sin(u * PI) * bend * height
		var x := (u - 0.5) * width * squash
		var slope := cos(u * PI) * bend * 2.0
		var shade := clampf(0.80 + slope * 0.9 + turn * 0.12, 0.45, 1.05)
		for v in 2:
			points.append(center + Vector2(x, (v - 0.5) * height + curve).rotated(spin))
			uvs.append(Vector2(u, v))
			colors.append(Color(tint.r * shade, tint.g * shade, tint.b * shade, tint.a))
		if i > 0:
			var k := i * 2
			indices.append_array(PackedInt32Array([k - 2, k - 1, k, k - 1, k + 1, k]))
	RenderingServer.canvas_item_add_triangle_array(_pages.get_canvas_item(), indices, points, colors, uvs,
		PackedInt32Array(), PackedFloat32Array(), tex.get_rid())


## ---- Parçacıklar ----
func _build_particles() -> void:
	for kind: String in ["dust", "embers", "petals", "leaves"]:
		var amount := float(shot.get(kind, 0.0))
		if amount > 0.0:
			_add_particles(kind, amount)
	_place_particles()


func _add_particles(kind: String, amount: float) -> void:
	var p := CPUParticles2D.new()
	p.name = kind.capitalize()
	p.set_meta("kind", kind)
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.gravity = Vector2.ZERO
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.18, 0.75, 1.0])
	var tone := Color.WHITE
	var slow := lerpf(0.5, 1.0, motion)
	match kind:
		"dust":
			p.texture = _fx_texture("mote.png")
			p.amount = maxi(1, int(26 * amount))
			p.lifetime = 9.0
			p.direction = Vector2(0.6, -1.0)
			p.spread = 50.0
			p.initial_velocity_min = 2.0 * slow
			p.initial_velocity_max = 8.0 * slow
			p.scale_amount_min = 0.05
			p.scale_amount_max = 0.14
			tone = Color(0.95, 0.90, 0.88, 0.55)
		"embers":
			p.texture = _fx_texture("mote.png")
			p.amount = maxi(1, int(22 * amount))
			p.lifetime = 5.0
			p.direction = Vector2(0.15, -1.0)
			p.spread = 28.0
			p.initial_velocity_min = 14.0 * slow
			p.initial_velocity_max = 36.0 * slow
			p.scale_amount_min = 0.06
			p.scale_amount_max = 0.17
			tone = Color(1.0, 0.36, 0.34, 0.9)
		"petals", "leaves":
			var petal := kind == "petals"
			p.texture = _fx_texture("petal.png" if petal else "leaf.png")
			p.amount = maxi(1, int((12 if petal else 14) * amount))
			p.lifetime = 9.0 if petal else 5.5
			p.direction = Vector2(-0.45, 1.0) if petal else Vector2(1.0, 0.12)
			p.spread = 18.0
			p.initial_velocity_min = (18.0 if petal else 70.0) * slow
			p.initial_velocity_max = (34.0 if petal else 135.0) * slow
			p.angle_min = -180.0
			p.angle_max = 180.0
			p.angular_velocity_min = -55.0 * slow
			p.angular_velocity_max = 55.0 * slow
			p.scale_amount_min = 0.16
			p.scale_amount_max = 0.34
			tone = Color(1.0, 1.0, 1.0, 0.9)
	fade.colors = PackedColorArray([Color(tone, 0.0), tone, tone, Color(tone, 0.0)])
	p.color_ramp = fade
	## İlk karede sahne boş başlamasın.
	p.preprocess = p.lifetime
	add_child(p)
	_particles.append(p)


func _place_particles() -> void:
	for p in _particles:
		var half := size * 0.5
		match String(p.get_meta("kind")):
			"petals":
				p.position = Vector2(size.x * 0.58, size.y * 0.10)
				p.emission_rect_extents = Vector2(size.x * 0.60, size.y * 0.22)
			"leaves":
				p.position = Vector2(size.x * 0.10, size.y * 0.42)
				p.emission_rect_extents = Vector2(size.x * 0.25, size.y * 0.40)
			"embers":
				p.position = Vector2(half.x, size.y * 0.72)
				p.emission_rect_extents = Vector2(size.x * 0.42, size.y * 0.22)
			_:
				p.position = half
				p.emission_rect_extents = half


static func _fx_texture(file: String) -> Texture2D:
	var path := FX_DIR + file
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
