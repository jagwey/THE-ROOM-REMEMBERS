extends Area2D
## Ters kontrol bölgesi: içindeyken oyuncunun yatay girdisi tersine döner.
## Oda çıkışı, ölüm/yeniden doğuş ve bölgeden çıkışta sıfırlanır (player.invert_x).

@export var size: Vector2 = Vector2(400, 200)
@export var enter_line: String = ""

var _inside: bool = false
@export var exit_line: String = ""
@export var tint_color: Color = Color(0.55, 0.7, 1.0, 0.10)

var _spoke_exit: bool = false
var _spoke: bool = false
var _tint: ColorRect = null


func _ready() -> void:
	add_to_group("control_invert")
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	if get_node_or_null("CollisionShape2D") == null:
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = size
		cs.shape = rect
		add_child(cs)
	_build_reflection_tint()
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)


func _on_enter(b: Node) -> void:
	if not b.is_in_group("player") or not is_visible_in_tree():
		return
	if b is Node2D and absf((b as Node2D).global_position.x - global_position.x) > size.x * 0.5 + 24.0:
		return
	_inside = true
	b.set("invert_x", true)
	if enter_line != "" and not _spoke:
		_spoke = true
		DialogueManager.say("Noroi", enter_line)


func _on_exit(b: Node) -> void:
	if not b.is_in_group("player"):
		return
	_inside = false
	b.set("invert_x", false)
	if exit_line != "" and _spoke and not _spoke_exit:
		_spoke_exit = true
		DialogueManager.say("Noroi", exit_line)


## Yansıma görseli: bölge zemini soluk mavi tonlu, hafifçe nefes alan bir şerit.
func _build_reflection_tint() -> void:
	_tint = ColorRect.new()
	_tint.color = tint_color
	_tint.size = Vector2(size.x, 36)
	_tint.position = Vector2(-size.x * 0.5, size.y * 0.5 - 20)
	_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tint.z_index = -1
	add_child(_tint)
	var tw := create_tween().set_loops()
	tw.tween_property(_tint, "modulate:a", 0.45, 1.4)
	tw.tween_property(_tint, "modulate:a", 1.0, 1.4)


func _exit_tree() -> void:
	if _inside:
		var p := get_tree().get_first_node_in_group("player")
		if p:
			p.set("invert_x", false)
