extends "res://scripts/world/ordered_relic.gd"
## Ara sahneye bağlı iz: kısa giriş konuşması → sahne (bir kez) → sahneden sonraki konuşma.
## Sahne yarıda kaldıysa (uygulama kapandı, oda değişti) odaya yeniden girilince kendiliğinden oynar.

const CinematicOverlayScript := preload("res://scripts/ui/cinematic_overlay.gd")
## Oda açılışı bittikten sonra oyuncunun etrafı görmesi için beklenen süre (sn).
const RESUME_DELAY_SEC := 1.0

@export var cutscene_id: String = ""
## Sahne bittikten sonra söylenen diyalog seti (aynı `dialogue_room` dosyasından).
@export var after_set: StringName = &""
## `requires_puzzle` çözülmemişken söylenen satır; boşsa sessiz kalır.
@export var requires_line: String = ""

var _resuming := false
var _resume_gen := 0


func _ready() -> void:
	super._ready()
	if not RoomManager.room_changed.is_connected(_on_room_changed):
		RoomManager.room_changed.connect(_on_room_changed)
	## Kayıttan doğrudan bu odaya devam (apply_initial_room room_changed yaymaz): oda görünür olunca da dene.
	if not visibility_changed.is_connected(_on_visibility_changed):
		visibility_changed.connect(_on_visibility_changed)


func _exit_tree() -> void:
	_cancel_resume()


func on_interact(by: Node) -> void:
	if _busy:
		return
	if requires_line != "" and requires_puzzle != &"" and not PuzzleManager.is_solved(requires_puzzle):
		_busy = true
		DialogueManager.say("Noroi", requires_line)
		await DialogueManager.dialogue_finished
		_busy = false
		return
	await super.on_interact(by)
	await _play_scene()


## Kayıt okunmuş ama sahnesi görülmemiş mi?
func scene_pending() -> bool:
	if cutscene_id == "" or not is_inside_tree():
		return false
	var seen: Dictionary = GameState.player_progress_knowledge.get("relics", {})
	return bool(seen.get(relic_id, false)) and not CinematicOverlayScript.has_seen(get_tree(), cutscene_id)


func _play_scene() -> void:
	if _busy or not scene_pending() or DeathManager.is_dying or CurseManager.possessing:
		return
	_cancel_resume()
	var start_room: StringName = RoomManager.get_active_room_id()
	_busy = true
	await CinematicOverlayScript.play_once(get_tree(), cutscene_id)
	if is_inside_tree() and is_visible_in_tree() and after_set != &"" and not scene_pending() \
			and RoomManager.get_active_room_id() == start_room \
			and RoomManager.get_active_room_id() == dialogue_room \
			and not DeathManager.is_dying and not CurseManager.possessing \
			and UiGate.current_layer() == UiGate.Layer.NONE and not DialogueManager.is_open:
		for line in DialogueData.get_set(dialogue_room, after_set):
			DialogueManager.say(String(line[0]), String(line[1]))
		if DialogueManager.is_open:
			await DialogueManager.dialogue_finished
	_busy = false


func _on_room_changed(_from: StringName, to: StringName) -> void:
	if to == dialogue_room:
		_resume_scene()
	else:
		_cancel_resume()


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		_resume_scene()
	else:
		_cancel_resume()


func _can_resume_context() -> bool:
	return is_inside_tree() and is_visible_in_tree() and scene_pending() \
			and RoomManager.get_active_room_id() == dialogue_room \
			and not DeathManager.is_dying and not CurseManager.possessing


func _is_gameplay_free() -> bool:
	return UiGate.current_layer() == UiGate.Layer.NONE and not DialogueManager.is_open


func _watch_resume_gate() -> void:
	if not UiGate.gate_changed.is_connected(_on_resume_gate_changed):
		UiGate.gate_changed.connect(_on_resume_gate_changed)


func _unwatch_resume_gate() -> void:
	if UiGate.gate_changed.is_connected(_on_resume_gate_changed):
		UiGate.gate_changed.disconnect(_on_resume_gate_changed)


func _cancel_resume() -> void:
	_resume_gen += 1
	_resuming = false
	_unwatch_resume_gate()


func _on_resume_gate_changed(layer: UiGate.Layer) -> void:
	if not _can_resume_context():
		_cancel_resume()
		return
	if layer == UiGate.Layer.NONE:
		## Başlık kapanışı gibi aynı karede ertelenen katmanların (EyeOpenIntro) önce kilidi almasına izin ver.
		call_deferred("_resume_scene")
	elif _resuming:
		## Bekleme sürerken modal/günlük/menü/diyalog açıldı: zamanlayıcıyı iptal et, kapanınca yeniden dene.
		_resume_gen += 1
		_resuming = false


func _resume_scene() -> void:
	if _busy or _resuming:
		return
	if not _can_resume_context():
		_cancel_resume()
		return
	if not _is_gameplay_free():
		_watch_resume_gate()
		return
	_resuming = true
	_resume_gen += 1
	var gen := _resume_gen
	_watch_resume_gate()
	await get_tree().process_frame
	if gen != _resume_gen or not _can_resume_context():
		if gen == _resume_gen:
			_cancel_resume()
		return
	if not _is_gameplay_free():
		_resuming = false
		return
	await get_tree().create_timer(RESUME_DELAY_SEC).timeout
	if gen != _resume_gen or not _can_resume_context():
		if gen == _resume_gen:
			_cancel_resume()
		return
	if not _is_gameplay_free():
		_resuming = false
		return
	_cancel_resume()
	await _play_scene()
