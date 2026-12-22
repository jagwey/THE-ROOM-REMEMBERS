extends Area2D
## Bahçe — tek kırmızı çiçek (Dalga 2A). Kod/yaprak sayımı yok; çiçeğin kime ait olduğunu sezdirir.
## Asıl açıklama Shilda'nın güven konuşmasından sonraki CS02 sinematiğinde gelir.

## Uzun ilk bakış bir kez söylenir; bayrak kayıtta tutulur.
const SEEN_KEY := "garden_flower_seen"

var _busy: bool = false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true


func get_interact_label() -> String:
	return "Kırmızı Çiçek"


func get_glow_kind() -> StringName:
	return &"memory"


func on_interact(_by: Node) -> void:
	if _busy or DialogueManager.is_open:
		return
	_busy = true
	if not GameState.is_shilda_named():
		var keeper := get_tree().get_first_node_in_group("keeper")
		if keeper and keeper.has_method("_run_naming_scene"):
			await keeper._run_naming_scene()
		if not is_inside_tree() or DeathManager.is_dying or CurseManager.possessing:
			_busy = false
			return
	var asking := not PuzzleManager.is_solved(&"decay_garden_trust")
	var named := GameState.is_shilda_named()
	if bool(GameState.player_progress_knowledge.get(SEEN_KEY, false)):
		var again := "Aynı kırmızı çiçek."
		if asking:
			again += " Shilda'ya sormalıyım." if named else " O silüet biliyordur."
		DialogueManager.say("Noroi", again)
		await DialogueManager.dialogue_finished
		_busy = false
		return
	DialogueManager.say("Noroi", "Tek bir kırmızı çiçek. Her uyandığımda yanımda bulduğumun aynısı.")
	if asking:
		DialogueManager.say("Noroi", "Bunu buraya biri koyuyor. " + ("Shilda'ya sormalıyım." if named else "O silüet biliyordur."))
	if await DialogueManager.dialogue_finished:
		GameState.player_progress_knowledge[SEEN_KEY] = true
		SaveManager.save_game()
	_busy = false
