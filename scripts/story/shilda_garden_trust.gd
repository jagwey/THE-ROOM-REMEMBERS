extends Area2D
## Bahçe — Shilda (Bekçi) güven konuşması (Dalga 2A).
## İlk konuşma: güvene göre iki dal → CS02 sinematiği (bir kez) → `decay_garden_trust` çözülür,
## sağdaki arşiv kapısı (library_hall) açılır. Sonraki konuşmalar kısa satır.

const PUZZLE_ID := &"decay_garden_trust"
const BEAT_KEY := "shilda_garden_beat"
## Güven puanı konuşma tekrarlansa da (sinematik kesildiyse) bir kez verilir.
const TRUST_GIVEN_KEY := "shilda_garden_trust_given"
const CS_ID := "cs02_shilda_garden"
const CinematicOverlayScript := preload("res://scripts/ui/cinematic_overlay.gd")

var _busy: bool = false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true


## Shilda odada görünürken etkileşim onun üstünde; aynı kişi için iki etiket çıkmasın.
func can_interact() -> bool:
	var keeper := get_tree().get_first_node_in_group("keeper") as Node2D
	if keeper == null or not keeper.is_visible_in_tree() or not keeper.has_method("can_interact"):
		return true
	return not (bool(keeper.call("can_interact")) and int(keeper.get("collision_layer")) != 0)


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
			DialogueManager.say(keeper_name, "Yavaş yürü. Kökler hâlâ kıpırdıyor.")
		await DialogueManager.dialogue_finished
		if not is_inside_tree():
			_busy = false
			return
		## Konuşma yapılmış ama CS02 hiç tamamlanmamışsa (eski kayıt / kesinti) şimdi oynat.
		if not CinematicOverlayScript.has_seen(get_tree(), CS_ID):
			await CinematicOverlayScript.play_once(get_tree(), CS_ID)
		## Eski kayıt: konuşma yapılmış ama kapı açılmamışsa şimdi aç.
		if is_inside_tree() and not PuzzleManager.is_solved(PUZZLE_ID):
			_open_way()
		_busy = false
		return

	DialogueManager.say(keeper_name, "Kökler seni de çeker. Yanımda dur.")
	if trusted:
		DialogueManager.say("Noroi", "Çiçeklere dokunmadım.")
		DialogueManager.say(keeper_name, "Gördüm. Yavaş yürüyorsun, iyi.")
	else:
		DialogueManager.say("Noroi", "Buradan nasıl çıkarım?")
		DialogueManager.say(keeper_name, "Acele ediyorsun. Koşarsan kökler bacağına dolanır.")
	DialogueManager.say(keeper_name, "Dur. Gitmeden bilmen gereken bir şey var.")

	var ok: bool = await DialogueManager.dialogue_finished
	if ok and is_inside_tree():
		if trusted and not bool(GameState.player_progress_knowledge.get(TRUST_GIVEN_KEY, false)):
			GameState.player_progress_knowledge[TRUST_GIVEN_KEY] = true
			GameState.add_vigil_trust(1)
		## CS02 — Bahçe: Shilda kırmızı çiçeğin sahibini söyler (bir kez; headless/test'te atlanır).
		## Konuşma bayrağı + kayıt yalnız sinematik gerçekten bitince/atlanınca yazılır (D2a-08);
		## kesilirse (ele geçirilme / sahne değişimi) bir sonraki konuşmada yeniden oynar.
		var start_room: StringName = RoomManager.get_active_room_id()
		await CinematicOverlayScript.play_once(get_tree(), CS_ID)
		if is_inside_tree() and CinematicOverlayScript.has_seen(get_tree(), CS_ID):
			GameState.player_progress_knowledge[BEAT_KEY] = true
			_open_way()
			if is_visible_in_tree() and RoomManager.get_active_room_id() == start_room \
					and RoomManager.get_active_room_id() == &"decay_garden" \
					and not DeathManager.is_dying and not CurseManager.possessing \
					and UiGate.current_layer() == UiGate.Layer.NONE and not DialogueManager.is_open:
				DialogueManager.say(keeper_name, "Arşiv kapısı sağda. Seni ben geçireceğim.")
				await DialogueManager.dialogue_finished
	_busy = false


func _open_way() -> void:
	PuzzleManager.mark_solved(PUZZLE_ID)
	PuzzleManager.mark_solved(&"decay_archive_key")
	SaveManager.save_game()
