extends Area2D
## Kapalı bir engelin önünde kısa açıklama. Engel açılınca kendini etkileşimden çeker.

@export var gate_path: NodePath
@export var interact_label: String = "Kapalı Kapı"
@export var line: String = ""


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44, 48)
	cs.shape = rect
	add_child(cs)


func can_interact() -> bool:
	var gate := get_node_or_null(gate_path)
	var shape := gate.get_node_or_null("CollisionShape2D") as CollisionShape2D if gate != null else null
	return shape != null and not shape.disabled


func get_interact_label() -> String:
	return interact_label


func on_interact(_by: Node) -> void:
	var parts := line.split("|", true, 1)
	if parts.size() == 2:
		DialogueManager.say(parts[0], parts[1])
