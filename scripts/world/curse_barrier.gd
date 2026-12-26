extends StaticBody2D
## Lanetli bariyer — katman 16. Yalnız Gölge Atılması (shadow dash) içinden geçer.

@export var height: float = 120.0
## Gölge Atılması yokken söylenen ret repliği (boşsa varsayılan satır). Yeteneğin alındığı odanın adını içermeli.
@export var refusal_line: String = ""

## Demir çerçeveli kumaş perde: 47×134; kumaş 120, korniş 14 piksel.
const VEIL := preload("res://assets/props/curse_curtain.png")
var _hint_done: bool = false
var _touching_player: Node2D = null


func _ready() -> void:
	add_to_group("curse_barrier")
	collision_layer = 16
	collision_mask = 0
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(22, height)
	cs.shape = rect
	cs.position = Vector2(0, -height * 0.5)
	add_child(cs)
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var cs2 := CollisionShape2D.new()
	var r2 := RectangleShape2D.new()
	r2.size = Vector2(40, height)
	cs2.shape = r2
	cs2.position = Vector2(0, -height * 0.5)
	area.add_child(cs2)
	area.body_entered.connect(_touch)
	area.body_exited.connect(_untouch)
	add_child(area)
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var pulse := create_tween().set_loops()
	pulse.tween_property(self, "self_modulate", Color(0.84, 0.84, 0.84), 0.8)
	pulse.tween_property(self, "self_modulate", Color.WHITE, 0.8)


func _process(_delta: float) -> void:
	if _touching_player != null and is_instance_valid(_touching_player):
		if _touching_player.has_method("is_shadow_dashing") and bool(_touching_player.call("is_shadow_dashing")):
			_notify_echo_trial()


func _draw() -> void:
	draw_texture(VEIL, Vector2(-23, -VEIL.get_height()))


func _touch(b: Node) -> void:
	if not b.is_in_group("player"):
		return
	_touching_player = b as Node2D
	if b.has_method("is_shadow_dashing") and bool(b.call("is_shadow_dashing")):
		_notify_echo_trial()
		return
	if b.has_method("has_shadow_dash") and b.has_shadow_dash():
		return
	if _hint_done:
		return
	_hint_done = true
	DialogueManager.whisper("Noroi", refusal_line if refusal_line != "" else "Kırmızı perde bedenimi itiyor, gölge olsaydım geçebilirdim.")


func _untouch(b: Node) -> void:
	if b == _touching_player:
		if b.has_method("is_shadow_dashing") and bool(b.call("is_shadow_dashing")):
			_notify_echo_trial()
		_touching_player = null


func _notify_echo_trial() -> void:
	if not is_inside_tree():
		return
	for t in get_tree().get_nodes_in_group("echo_trial"):
		if t.has_method("note_ability"):
			t.note_ability(&"shadow_dash", self)
