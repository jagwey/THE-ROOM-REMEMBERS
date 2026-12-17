extends Area2D
## Bahçe — Shilda (Bekçi) güven konuşması (Dalga 2A).
## İlk konuşma: güvene göre iki dal → CS02 sinematiği (bir kez) → `decay_garden_trust` çözülür,
## sağdaki arşiv kapısı (library_hall) açılır. Sonraki konuşmalar kısa satır.

const PUZZLE_ID := &"decay_garden_trust"
const BEAT_KEY := "shilda_garden_beat"

var _busy: bool = false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true


func get_interact_label() -> String:
	return GameState.keeper_speaker_name()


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
	var keeper_name := GameState.keeper_speaker_name()
	var trusted: bool = GameState.is_shilda_trusted()

	if bool(GameState.player_progress_knowledge.get(BEAT_KEY, false)):
		if trusted:
			DialogueManager.say(keeper_name, "Burada kökler çekmez. Durabilirsin.")
		else:
			DialogueManager.say(keeper_name, "Adımlarına dikkat et. Kökler hâlâ huzursuz.")
		await DialogueManager.dialogue_finished
		## Eski kayıt: konuşma yapılmış ama kapı açılmamışsa şimdi aç.
		if not PuzzleManager.is_solved(PUZZLE_ID):
			_open_way()
		_busy = false
		return

	DialogueManager.say(keeper_name, "Kökler seni de çeker. Yanımda dur.")
	if trusted:
		DialogueManager.say("Noroi", "Çiçeklere dokunmadım.")
		DialogueManager.say(keeper_name, "Gördüm. Yavaş yürüyorsun, iyi.")
		GameState.add_vigil_trust(1)
	else:
		DialogueManager.say("Noroi", "Buradan nasıl çıkarım?")
		DialogueManager.say(keeper_name, "Acele ediyorsun. Kökler acele edeni çeker.")
	DialogueManager.say(keeper_name, "Arşiv kapısı sağda. Seni ben geçireceğim.")

	var ok: bool = await DialogueManager.dialogue_finished
	if ok and is_inside_tree():
		GameState.player_progress_knowledge[BEAT_KEY] = true
		SaveManager.save_game()
		## CS02 — Bahçe: Shilda adını ve kırmızı çiçeğin sahibini söyler (bir kez; headless/test'te atlanır).
		await load("res://scripts/ui/cinematic_overlay.gd").play_once(get_tree(), "cs02_shilda_garden")
		if is_inside_tree():
			_open_way()
	_busy = false


func _open_way() -> void:
	PuzzleManager.mark_solved(PUZZLE_ID)
	PuzzleManager.mark_solved(&"decay_archive_key")
	SaveManager.save_game()
