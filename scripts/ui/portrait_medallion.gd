extends Control
## Diyalog portre madalyonu: yumuşak (lineer+mipmap) illüstrasyon, dairesel maske + hafif vinyet,
## konuşmacıya eşleşik gotik çift halka (Palette.SPEAKER_PALETTE). Yıkıcı RGB tint YOK.

const SHADER_CODE := "shader_type canvas_item;
uniform float vignette = 0.14;
uniform vec3 tint = vec3(1.0);
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float r = length(UV - vec2(0.5)) * 2.0;
	c.rgb *= tint;
	c.rgb *= 1.0 - smoothstep(0.55, 1.0, r) * vignette;
	c.a *= 1.0 - smoothstep(0.95, 1.0, r);
	COLOR = c;
}"

var rect: TextureRect
var key: StringName = &""
var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(84, 84)
	size = Vector2(84, 84)
	rect = TextureRect.new()
	rect.name = "Portrait"
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.offset_left = 4.0
	rect.offset_top = 4.0
	rect.offset_right = -4.0
	rect.offset_bottom = -4.0
	var sh := Shader.new()
	sh.code = SHADER_CODE
	var mat := ShaderMaterial.new()
	mat.shader = sh
	rect.material = mat
	add_child(rect)
	visible = false


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5
	var style: Dictionary = Palette.speaker_style(key if key != &"" else &"default")
	var outer_ring: Color = style.get("outer_ring", Palette.PALE_LILAC)
	var inner_ring: Color = style.get("inner_ring", Palette.STONE)
	## Tüm portreler için ortak opak stüdyo zemini (#16111E); 4× mor sis daireleri ve sarı GOLD_DIM halka kaldırıldı.
	draw_circle(c, r - 1.0, Palette.PORTRAIT_BG)
	draw_arc(c, r - 1.0, 0.0, TAU, 56, Color(outer_ring, 0.95), 1.8, true)
	draw_arc(c, r - 4.0, 0.0, TAU, 56, Color(inner_ring, 0.90), 1.0, true)
	## 4 yönlü minik gotik baklava pimleri (tamamen [0, 84] madalyon sınırları içinde).
	var pip_col := Color(outer_ring, 0.95)
	var pip_dist := r - 2.2
	var pip_r := 2.0
	for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var p: Vector2 = c + dir * pip_dist
		draw_colored_polygon(PackedVector2Array([
			p + Vector2(0.0, -pip_r),
			p + Vector2(pip_r, 0.0),
			p + Vector2(0.0, pip_r),
			p + Vector2(-pip_r, 0.0),
		]), pip_col)


## Anahtar boşsa gizlenir. animate: konuşmacı değişti -> kısa fade + soldan kayma.
func show_key(new_key: StringName, animate: bool) -> void:
	key = new_key
	if _tween and _tween.is_valid():
		_tween.kill()
	if new_key == &"":
		visible = false
		return
	rect.texture = load("res://scripts/ui/dialogue_portraits.gd").texture_for(new_key)
	## Yıkıcı RGB tint tamamen kaldırıldı: tüm karakterler kendi gerçek paletiyle görünür.
	var vignette := 0.08 if new_key == &"shilda_unknown" else 0.12
	var mat := rect.material as ShaderMaterial
	mat.set_shader_parameter(&"tint", Vector3.ONE)
	mat.set_shader_parameter(&"vignette", vignette)
	queue_redraw()
	visible = true
	if not animate:
		modulate.a = 1.0
		rect.position.x = 4.0
		return
	modulate.a = 0.0
	rect.position.x = -6.0
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "modulate:a", 1.0, 0.22)
	_tween.tween_property(rect, "position:x", 4.0, 0.22)
