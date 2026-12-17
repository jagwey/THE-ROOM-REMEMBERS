extends Area2D
## Bahçe — tek kırmızı çiçek (Dalga 2A). Kod/yaprak sayımı yok; çiçeğin kime ait olduğunu sezdirir.
## Asıl açıklama Shilda'nın güven konuşmasından sonraki CS02 sinematiğinde gelir.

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
	DialogueManager.say("Noroi", "Tek bir kırmızı çiçek; her düşüşümde yanımda bulduğum çiçeğin aynısı.")
	if not PuzzleManager.is_solved(&"decay_garden_trust"):
		DialogueManager.say("Noroi", "Bunu buraya biri bırakıyor. Shilda bilir.")
	await DialogueManager.dialogue_finished
	_busy = false
