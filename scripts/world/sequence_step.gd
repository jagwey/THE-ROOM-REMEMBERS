extends Area2D
## sequence_shrine çocuğu. pips > 0 ise taşın üstünde okunur noktalar çizer.

@export var step_id: String = "a"
@export var label: String = "Taş"
@export var texture_path: String = "res://assets/props/red_flower.png"
@export var sprite_scale: float = 0.55
@export var tint: Color = Color.WHITE
@export var pips: int = 0

var _sprite: Sprite2D
var _lit: bool = false
var _base_tex: Texture2D
var _lit_tex: Texture2D


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	if get_node_or_null("CollisionShape2D") == null:
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(36, 48)
		cs.shape = rect
		cs.position = Vector2(0, -16)
		add_child(cs)
	var is_ring_pedestal := texture_path.contains("ring_pedestal_")
	_sprite = Sprite2D.new()
	_base_tex = load(texture_path)
	_sprite.texture = _base_tex
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(sprite_scale, sprite_scale)
	var is_shelf := texture_path.contains("/shelf_")
	_sprite.position = Vector2(0, -28) if is_ring_pedestal else Vector2(0, -18)
	if is_shelf:
		## Raf tabanı zemine oturur; sembolü zaten farklı, renk katılmaz.
		tint = Color.WHITE
		_sprite.position = Vector2(0, -_base_tex.get_height() * 0.5 * sprite_scale)
	elif is_ring_pedestal:
		tint = Color.WHITE
		var lit_path := texture_path.replace(".png", "_lit.png")
		if ResourceLoader.exists(lit_path):
			_lit_tex = load(lit_path)
	else:
		_apply_distinct_tint()
	_sprite.modulate = tint
	add_child(_sprite)
	queue_redraw()


func get_interact_label() -> String:
	var shrine := get_parent()
	if shrine and shrine.has_method("step_label"):
		return String(shrine.call("step_label", step_id, label))
	return label


func get_glow_kind() -> StringName:
	return &"memory"


func set_lit(on: bool) -> void:
	_lit = on
	if _sprite:
		if _lit_tex != null:
			_sprite.texture = _lit_tex if on else _base_tex
			_sprite.modulate = Color.WHITE
		else:
			_sprite.modulate = Color(1.35, 1.15, 1.05) if on else tint
	queue_redraw()


func on_interact(_by: Node) -> void:
	var shrine := get_parent()
	if shrine and shrine.has_method("press"):
		shrine.press(step_id, self)


func _draw() -> void:
	if pips <= 0:
		return
	var col := Palette.IVORY if _lit else Color(0.78, 0.36, 0.42, 0.95)
	var span := float(pips - 1) * 6.0
	for i in pips:
		draw_circle(Vector2(-span * 0.5 + float(i) * 6.0, -40.0), 2.4, col)


## Aynı sahnedeki taşların tint'leri çoğu zaman benzer; kardeş sırasına göre ayrışık palet ata.
func _apply_distinct_tint() -> void:
	var par := get_parent()
	if par == null:
		return
	var idx := 0
	var count := 0
	for c in par.get_children():
		if c.get_script() == get_script():
			if c == self:
				idx = count
			count += 1
	if count > 1:
		tint = Palette.SEQUENCE_TINTS[idx % Palette.SEQUENCE_TINTS.size()]
