extends Area2D
## Sarmaşık kesimi — kalıcı kısa yol.

@export var puzzle_id: StringName = &"decay_vine_shortcut"


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	PuzzleManager.puzzle_solved.connect(_on_solved)
	sync_from_state()


func _on_solved(id: StringName) -> void:
	if id == puzzle_id:
		sync_from_state()


func sync_from_state() -> void:
	visible = not PuzzleManager.is_solved(puzzle_id)
	RoomManager.set_room_layer(self, 8 if visible else 0)


func on_interact(_by: Node) -> void:
	if PuzzleManager.is_solved(puzzle_id):
		DialogueManager.say("Noroi", "Geçit açık.")
		return
	DialogueManager.say("Noroi", "Sarmaşık burayı tıkıyor.")
	DialogueManager.say("Noroi", "Bu ince dallar kılıçla kesilir; kol da aynı düğümü çözer.")
	var ok: bool = await DialogueManager.dialogue_finished
	if not ok:
		return
	_open_vines()


func receive_sword_hit(_from: Node, _dir: float, _combo: int) -> void:
	if PuzzleManager.is_solved(puzzle_id):
		return
	_open_vines()


func _open_vines() -> void:
	if PuzzleManager.is_solved(puzzle_id):
		return
	PuzzleManager.mark_solved(puzzle_id)
	GameState.set_world_flag(&"decay_vine_cleared", true)
	GameState.set_world_flag(&"decay_vine_open", true)
	SaveManager.save_game()
	DialogueManager.say("Noroi", "Kısa yol açıldı.")
