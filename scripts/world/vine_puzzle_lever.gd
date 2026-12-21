extends Area2D
## Sarmaşık kısayolu — tek seferlik çözüm.

@export var puzzle_id: StringName = &"decay_vine_shortcut"

var _busy: bool = false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	if get_node_or_null("Sprite2D") == null:
		var spr := Sprite2D.new()
		spr.name = "Sprite2D"
		spr.texture = load("res://assets/props/seal.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.45, 0.45)
		spr.modulate = Color(0.55, 0.78, 0.48, 0.9)
		add_child(spr)
	if not PuzzleManager.puzzle_solved.is_connected(_on_puzzle_solved):
		PuzzleManager.puzzle_solved.connect(_on_puzzle_solved)
	_sync_passive_state()


func _exit_tree() -> void:
	if is_instance_valid(PuzzleManager) and PuzzleManager.puzzle_solved.is_connected(_on_puzzle_solved):
		PuzzleManager.puzzle_solved.disconnect(_on_puzzle_solved)


func _is_vines_cleared() -> bool:
	return PuzzleManager.is_solved(&"decay_vines") \
		or PuzzleManager.is_solved(puzzle_id) \
		or bool(GameState.get_world_flag(&"decay_vine_open", false))


func _sync_passive_state() -> void:
	var cleared := _is_vines_cleared()
	monitorable = not cleared
	collision_layer = 0 if cleared else 8
	visible = not cleared


func _on_puzzle_solved(id: StringName) -> void:
	if id == &"decay_vines" or id == puzzle_id:
		_sync_passive_state()


func can_interact() -> bool:
	return not _is_vines_cleared()


func on_interact(_by: Node) -> void:
	if _busy or _is_vines_cleared():
		return
	_busy = true
	DialogueManager.say("Noroi", "Düğümü çözüyorum.")
	var ok: bool = await DialogueManager.dialogue_finished
	if ok and is_inside_tree():
		PuzzleManager.mark_solved(&"decay_vines")
		GameState.set_world_flag(&"decay_vine_open", true)
		GameState.set_world_flag(&"decay_vine_cleared", true)
		_sync_passive_state()
		SaveManager.save_game()
		DialogueManager.say("Noroi", "Sarmaşık çekildi.")
	_busy = false
