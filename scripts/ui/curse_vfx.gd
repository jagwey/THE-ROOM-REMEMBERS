extends CanvasLayer
## Bantlar (CurseManager): 0–49 yok; 50–69 kırmızı ton + fısıltı + mühür; 70–89 kenar damarları + ara sıra hafif takılma;
## 90–99 güçlü nabız + kalp atışı. Geç: küçük mühür.
## Fısıltı ortam bildirimi — modal diyalogla çakışmaz; eski tween iptal edilir.

signal stagger_pulse

@onready var veil: ColorRect = $Veil
@onready var seal: TextureRect = $SealIndicator
@onready var whisper_label: Label = $Whisper

var _indicators := Control.new()
var _curse_text := Label.new()
var _curse_fill := ColorRect.new()
var _pulse: float = 0.0
var _stagger_cd: float = 0.0
var _whisper_tween: Tween
var _whisper_gen: int = 0
var _whisper_queue: Array[String] = []
var _whisper_showing: bool = false
var _vignette: ColorRect
var _vig_mat: ShaderMaterial
var _vig_t: float = 0.0
var _vig_smooth: float = 0.0
var _hb_clock: float = 0.0
var _shown: float = 0.0

const VIGNETTE_SHADER := """
shader_type canvas_item;
uniform float intensity = 0.0;
uniform float pulse = 0.0;
uniform float aspect = 1.78;
uniform vec3 vein_color : source_color = vec3(0.45, 0.04, 0.09);
uniform float t_anim = 0.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 q_uv = (floor(UV * vec2(320.0, 180.0)) + 0.5) / vec2(320.0, 180.0);
	vec2 c = (q_uv - 0.5) * vec2(aspect, 1.0);
	float d = length(c) / (0.5 * sqrt(aspect * aspect + 1.0));
	float n = vnoise(c * 5.0 + vec2(t_anim * 0.05, 0.0)) * 0.6 + vnoise(c * 11.0 - vec2(0.0, t_anim * 0.04)) * 0.4;
	float ridge = 1.0 - abs(vnoise(c * 7.0 + vec2(3.1, 1.7)) * 2.0 - 1.0);
	ridge = pow(ridge, 7.0);
	float f = d + (n - 0.5) * 0.32 - ridge * 0.16 * intensity;
	float th = mix(1.3, 0.38, intensity) - pulse * 0.05 * intensity;
	float creep = smoothstep(th, th + 0.5, f);
	float vein = ridge * smoothstep(th - 0.18, th + 0.25, f);
	float a = (creep * 0.82 + vein * 0.55) * clamp(intensity * 1.25, 0.0, 1.0);
	a *= 1.0 + 0.18 * pulse * intensity;
	vec3 col = mix(vec3(0.03, 0.0, 0.04), vein_color, clamp(vein * 1.5, 0.0, 1.0));
	COLOR = vec4(col, clamp(a, 0.0, 0.92));
}
"""


func _ready() -> void:
	add_to_group("curse_vfx")
	# Dünya atmosferi HUD'un altında; okunur UI üstte kalsın.
	layer = 8
	veil.color = Color(Palette.CRIMSON.r, Palette.CRIMSON.g, Palette.CRIMSON.b, 0.0)
	whisper_label.add_theme_color_override("font_color", Palette.IVORY)
	whisper_label.add_theme_color_override("font_outline_color", Palette.VOID)
	whisper_label.add_theme_constant_override("outline_size", 3)
	UiTheme.apply_label(whisper_label, UiTheme.BODY, false)
	UiTheme.track(whisper_label, UiTheme.BODY)
	seal.texture = load("res://assets/hud/diamond_selected.png")
	seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	seal.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_indicators.name = "SafeIndicators"
	_indicators.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_indicators.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_indicators)
	seal.reparent(_indicators, false)
	seal.offset_left = -131.0
	seal.offset_top = 25.0
	seal.offset_right = -113.0
	seal.offset_bottom = 43.0
	seal.visible = CurseManager.visible_meter
	_build_meter()
	whisper_label.reparent(_indicators, false)
	whisper_label.text = ""
	whisper_label.visible = false
	whisper_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	whisper_label.offset_left = -180.0
	whisper_label.offset_top = -124.0
	whisper_label.offset_right = 180.0
	whisper_label.offset_bottom = -96.0
	_bind_safe_area.call_deferred()
	whisper_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_build_vignette()
	CurseManager.curse_changed.connect(_on_curse)
	CurseManager.curse_whisper.connect(_on_whisper)
	_on_curse(CurseManager.curse)
	_shown = CurseManager.curse


func _bind_safe_area() -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud and hud.has_node("SafeArea"):
		var safe := hud.get_node("SafeArea") as Control
		var fit := func():
			_indicators.position = safe.position
			_indicators.size = safe.size
		safe.item_rect_changed.connect(fit)
		fit.call()


func _build_meter() -> void:
	_curse_text.name = "CurseValue"
	_curse_text.position = Vector2(-30, 18)
	_curse_text.size = Vector2(78, 16)
	_curse_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_curse_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.apply_outlined(_curse_text, 11, true)
	seal.add_child(_curse_text)
	var track := ColorRect.new()
	track.name = "CurseTrack"
	track.color = Palette.PALE_LILAC
	track.position = Vector2(-25, 36)
	track.size = Vector2(68, 5)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal.add_child(track)
	var inset := ColorRect.new()
	inset.color = Palette.VOID
	inset.position = Vector2.ONE
	inset.size = track.size - Vector2(2, 2)
	inset.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(inset)
	_curse_fill.color = Palette.CRIMSON
	_curse_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inset.add_child(_curse_fill)


func _process(delta: float) -> void:
	_indicators.visible = not UiGate.pauses_world_threats() and not DialogueManager.is_open
	if UiGate.pauses_world_threats():
		return
	_pulse += delta
	## v1.19.5: ekran tonu laneti yavaşça izler (ani kararma yok): artış ~6/sn, azalış ~12/sn.
	var real := CurseManager.curse
	var rate := (6.0 if real > _shown else 12.0) * delta
	_shown = move_toward(_shown, real, rate)
	var c := _shown
	var t := c / CurseManager.CURSE_MAX
	var band := CurseManager.band_for(c)
	## Bant 0'da ton yok; 50'den itibaren 0..1 şiddet.
	var sev := clampf((c - CurseManager.BAND_FIRST_SIGNS) / (CurseManager.CURSE_MAX - CurseManager.BAND_FIRST_SIGNS), 0.0, 1.0)
	_update_vignette(delta, t, _band_intensity(c))
	var wobble := 0.02 * sev * sin(_pulse * (2.0 + t * 4.0))
	veil.color.a = clampf(0.14 + sev * 0.24 + wobble if band > 0 else 0.0, 0.0, 0.45) ## band 50 girişinde bile belirgin kırmızı ton
	_stagger_cd = maxf(0.0, _stagger_cd - delta)
	## Takılma yalnız 70+ ve seyrek (kritik bantta biraz sık); oyuncu tarafı tehlike/havada ise yok sayar.
	if band >= CurseManager.Band.DANGER and _stagger_cd <= 0.0 and sin(_pulse * 1.3) > 0.92:
		_stagger_cd = 3.0 if band == CurseManager.Band.CRITICAL else 4.5
		stagger_pulse.emit()
	if band == CurseManager.Band.CRITICAL:
		_heartbeat_sfx(delta, t)
	seal.visible = CurseManager.visible_meter
	if seal.visible:
		seal.self_modulate = Color(Palette.IVORY.lerp(Palette.CRIMSON, t), 0.7 + t * 0.3)
	# Modal diyalog bitince kuyruk
	if not _whisper_showing and not _whisper_queue.is_empty() and not DialogueManager.is_open:
		_show_whisper(_whisper_queue.pop_front())


func _on_curse(value: float) -> void:
	var ratio := clampf(value / CurseManager.CURSE_MAX, 0.0, 1.0)
	_curse_text.text = "Lanet %%%d" % roundi(100 * ratio)
	_curse_fill.size = Vector2(roundf(66 * ratio), 3)
	if value >= CurseManager.BAND_FIRST_SIGNS:
		CurseManager.unlock_indicator()


## Kenar damarı yoğunluğu banda göre: 0–49 yok, 50–69 hafif, 70–89 belirgin, 90+ güçlü.
func _band_intensity(c: float) -> float:
	match CurseManager.band_for(c):
		CurseManager.Band.FIRST_SIGNS:
			return lerpf(0.14, 0.3, (c - 50.0) / 20.0)
		CurseManager.Band.DANGER:
			return lerpf(0.45, 0.7, (c - 70.0) / 20.0)
		CurseManager.Band.CRITICAL:
			return lerpf(0.85, 1.0, clampf((c - 90.0) / 10.0, 0.0, 1.0))
	return 0.0


## TODO(audio): clock_tick yer tutucu; gerçek kalp atışı sesiyle değiştir.
func _heartbeat_sfx(delta: float, t: float) -> void:
	_hb_clock += delta
	var period := 60.0 / (56.0 + 64.0 * t)
	if _hb_clock >= period:
		_hb_clock = 0.0
		AudioManager.play_sfx(&"clock_tick", -9.0, 0.55)


func _on_whisper(text: String) -> void:
	if DialogueManager.is_open:
		_whisper_queue.append(text)
		return
	_show_whisper(text)


func _show_whisper(text: String) -> void:
	_whisper_gen += 1
	var gen := _whisper_gen
	if _whisper_tween and _whisper_tween.is_valid():
		_whisper_tween.kill()
	_whisper_showing = true
	whisper_label.text = text
	whisper_label.visible = true
	whisper_label.modulate.a = 0.0
	_whisper_tween = create_tween()
	_whisper_tween.tween_property(whisper_label, "modulate:a", 1.0, 0.15)
	var hold := clampf(1.2 + float(text.length()) * 0.02, 1.2, 3.2)
	_whisper_tween.tween_interval(hold)
	_whisper_tween.tween_property(whisper_label, "modulate:a", 0.0, 0.45)
	_whisper_tween.tween_callback(func():
		if gen != _whisper_gen:
			return
		whisper_label.visible = false
		_whisper_showing = false
	)


func _build_vignette() -> void:
	var sh := Shader.new()
	sh.code = VIGNETTE_SHADER
	_vig_mat = ShaderMaterial.new()
	_vig_mat.shader = sh
	_vignette = ColorRect.new()
	_vignette.name = "CurseVignette"
	_vignette.color = Color.WHITE
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vignette.material = _vig_mat
	_vignette.visible = false
	add_child(_vignette)
	move_child(_vignette, 0)


func _update_vignette(delta: float, t: float, target: float) -> void:
	_vig_t += delta
	_vig_smooth = move_toward(_vig_smooth, target, delta * 0.5)
	if _vig_smooth < 0.01:
		_vignette.visible = false
		return
	_vignette.visible = true
	# heartbeat: lub-dub, faster as the curse grows
	var bpm := 56.0 + 64.0 * t
	var p := fmod(_vig_t * bpm / 60.0, 1.0)
	var beat := exp(-p * 9.0)
	if p > 0.3:
		beat += 0.6 * exp(-(p - 0.3) * 10.0)
	var sz := _vignette.size
	_vig_mat.set_shader_parameter("intensity", _vig_smooth)
	_vig_mat.set_shader_parameter("pulse", beat * clampf(t * 1.5, 0.0, 1.0))
	_vig_mat.set_shader_parameter("aspect", sz.x / maxf(sz.y, 1.0))
	_vig_mat.set_shader_parameter("t_anim", _vig_t)
