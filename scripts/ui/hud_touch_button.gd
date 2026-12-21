class_name HudTouchButton
extends TextureButton
## Mobil HUD düğmesi: basış geri bildirimi (scale + glow) ve prosedürel cooldown halkası.
## Dokunuşları HUD denetleyicisi (çoklu dokunuş) yönetir; bu düğme fare/GUI girişini yutmaz.

const GLYPHS := {
	&"jump": preload("res://assets/ui/jump.png"),
	&"left": preload("res://assets/ui/arrow_left.png"),
	&"right": preload("res://assets/ui/arrow_right.png"),
}
@export var glyph: StringName = &""
## 1.0 = az önce kullanıldı (tam bekleme), 0.0 = hazır.
var cooldown: float = 0.0:
	set(v):
		var nv := clampf(v, 0.0, 1.0)
		if absf(nv - cooldown) < 0.004 and nv != 0.0 and cooldown != 0.0:
			return
		cooldown = nv
		queue_redraw()

## Sağ yarıdaki kaydırmanın bekleme süresi, Zıpla simgesinin altındaki ince çizgi.
var dash_cooldown := 0.0:
	set(value):
		if not is_equal_approx(dash_cooldown, value):
			dash_cooldown = clampf(value, 0.0, 1.0)
			queue_redraw()

var held: bool = false
# Dolum ve basış rengi tek yerde birleşir, çocuk halkalar HDR rengi devralmaz.
var charge_tint := Color.WHITE:
	set(value):
		charge_tint = value
		_update_tint()
var _glow: float = 0.0:
	set(v):
		_glow = v
		_update_tint()
		queue_redraw()
var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if GLYPHS.has(glyph):
		ignore_texture_size = true
		stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		texture_normal = GLYPHS[glyph]
	resized.connect(_update_pivot)
	_update_pivot()


func _update_tint() -> void:
	self_modulate = charge_tint if charge_tint != Color.WHITE else Color.WHITE.lerp(Color(1.22, 1.15, 1.14), _glow)


func _update_pivot() -> void:
	pivot_offset = size * 0.5


## Dokunuş koordinatı (viewport/canvas) bu düğmenin dairesinde mi? Parmak payı +6.
func hit_distance(pos: Vector2) -> float:
	var c := get_global_rect().get_center()
	var r := maxf(size.x, size.y) * 0.5 + 6.0
	var d := c.distance_to(pos)
	return d if d <= r else -1.0


func set_held(v: bool) -> void:
	if held == v:
		return
	held = v
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", Vector2(0.88, 0.88) if v else Vector2.ONE, 0.07 if v else 0.12)
	_tween.tween_property(self, "_glow", 1.0 if v else 0.0, 0.07 if v else 0.2)


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5
	if dash_cooldown > 0.0:
		var bar := Rect2(size.x * 0.2, size.y, size.x * 0.6, 3)
		draw_rect(bar, Palette.VOID)
		bar.size.x *= 1.0 - dash_cooldown
		draw_rect(bar, Palette.ROSE_BRONZE)
	if _glow > 0.01:
		draw_circle(c, r, Color(Palette.CRIMSON, 0.30 * _glow))
		draw_arc(c, r - 1.5, 0.0, TAU, 40, Color(Palette.IVORY, 0.65 * _glow), 3.0, false)
	if cooldown > 0.001:
		var start := -PI * 0.5
		var end := start + TAU * cooldown
		var pts := PackedVector2Array([c])
		var steps := maxi(3, int(48.0 * cooldown))
		for i in steps + 1:
			var a := start + (end - start) * float(i) / float(steps)
			pts.append(c + Vector2(cos(a), sin(a)) * (r - 2.0))
		draw_colored_polygon(pts, Color(Palette.VOID, 0.62))
		draw_arc(c, r - 2.0, start, end, 48, Color(Palette.PALE_LILAC, 0.95), 3.0, false)
