extends Area2D
## Çekirdek kristal — hazırsa 1 yoğun savunma dalgasını başlatır, ardından kesintisiz
## BÖLÜM I SONU'na geçer; hazır değilse eksikleri söyler.

var _busy: bool = false


func _ready() -> void:
	add_to_group("core_crystal")
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	if has_node("Sprite2D"):
		$Sprite2D.texture = load("res://assets/layers/core_crystal.png")
		$Sprite2D.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not RoomManager.room_changed.is_connected(_on_room_changed):
		RoomManager.room_changed.connect(_on_room_changed)


func _exit_tree() -> void:
	if is_instance_valid(RoomManager) and RoomManager.room_changed.is_connected(_on_room_changed):
		RoomManager.room_changed.disconnect(_on_room_changed)


func _on_room_changed(_from: StringName, to: StringName) -> void:
	## Girişteki eski Yankı Sunağı adımı kaldırıldığı için çekirdeğe girilince çözülmüş say.
	if to == &"core" and not PuzzleManager.is_solved(&"core_entry_echo"):
		PuzzleManager.mark_solved(&"core_entry_echo")


func get_interact_label() -> String:
	return "Çekirdek Kristali"


func get_glow_kind() -> StringName:
	return &"normal"


func on_interact(_by: Node) -> void:
	if _busy or EndingManager.current != EndingManager.Ending.NONE:
		return
	if GameState.has_story_flag(&"game_completed"):
		DialogueManager.say("Noroi", "Kristal sustu, artık söyleyeceği bir şey yok.")
		await DialogueManager.dialogue_finished
		return
	var missing_shard := GameState.missing_seal_shard_message()
	if missing_shard != "":
		DialogueManager.say("", missing_shard)
		return
	if EndingManager.can_begin_final():
		var defense := get_tree().get_first_node_in_group("core_defense")
		if defense != null and not PuzzleManager.is_solved(defense.puzzle_id):
			if defense.is_active():
				return
			_busy = true
			DialogueManager.say(GameState.keeper_speaker_name(), "Son dalga geliyor. Kristali koru!")
			var ok: bool = await DialogueManager.dialogue_finished
			_busy = false
			if not ok or RoomManager.get_active_room_id() != &"core":
				return
			defense.start()
			return
		await EndingManager.trigger(EndingManager.Ending.PART_ONE)
		return
	CurseManager.add_curse(8.0, &"core_adjacent")
	var st: Dictionary = EndingManager.prep_status()
	DialogueManager.say("Noroi", "Çekirdek uğulduyor, mühür hâlâ sağlam.")
	if not PuzzleManager.is_solved(&"core_seal"):
		DialogueManager.say("", "Mühür odasındaki bağlar henüz çözülmedi.")
	if not st["slash"]:
		DialogueManager.say("", "Bağları kesecek güç henüz uyanmadı: Ruh Kesimi.")
	await DialogueManager.dialogue_finished
