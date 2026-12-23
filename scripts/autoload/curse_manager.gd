extends Node
## Lanet — bantlar: 0–49 kontrol, 50–69 ilk belirtiler, 70–89 tehlike, 90–99 kritik.
## 100 → ölüm DEĞİL: ele geçirilme sekansı, ardından son committed kayıt yüklenir (ceset/ruh/yatak yok, final değil).

signal curse_changed(value: float)
signal band_changed(band: int)
signal curse_whisper(text: String)
signal possession_started
signal possession_finished
signal curse_possession_started
signal curse_possession_finished
signal curse_failed_life

enum Band { CONTROL, FIRST_SIGNS, DANGER, CRITICAL }

const CURSE_MAX := 100.0
const BAND_FIRST_SIGNS := 50.0
const BAND_DANGER := 70.0
const BAND_CRITICAL := 90.0
## Ele geçirilmeden sonra lanet bu değere çekilir (Bant 1 - İlk İşaretler).
const POSSESSION_SAFE_CURSE := 50.0
const PossessionOverlay := preload("res://scripts/ui/possession_overlay.gd")

var curse: float = 0.0
var visible_meter: bool = false ## lanet 0'ın üstüne çıktığı an küçük mühür görünür
var band: int = Band.CONTROL
var possessing: bool = false
## Yeni oyun / başlığa dönüşte artar: sahne yenilenince asılı kalan ele geçirme coroutine'i bayatlar (BUG-002).
var _possession_gen: int = 0
var is_possessing: bool:
	get: return possessing
	set(v): possessing = v


static func band_for(value: float) -> int:
	if value >= BAND_CRITICAL:
		return Band.CRITICAL
	if value >= BAND_DANGER:
		return Band.DANGER
	if value >= BAND_FIRST_SIGNS:
		return Band.FIRST_SIGNS
	return Band.CONTROL


func get_band() -> int:
	return band


func add_curse(amount: float, reason: StringName = &"") -> void:
	if amount <= 0.0 or possessing or DeathManager.is_dying:
		return
	if reason != &"":
		var touched: Array = GameState.world_memory_state["forbidden_touched"]
		var key := String(reason)
		if not touched.has(key):
			touched.append(key)
	if reason == &"strike_keeper":
		_note_keeper_strike()
	if TestMode.curse_frozen(): return
	set_curse(curse + amount)


## Shilda'ya vuruş: gizli sayaç yerine açık geri bildirim (fısıltı + kalıcı sayaç).
## Final varyantını bahçedeki açık seçim (final_choice_together) belirler; vuruş onu sessizce silmez.
func _note_keeper_strike() -> void:
	var n := int(GameState.get_world_flag(&"keeper_strikes", 0)) + 1
	GameState.set_world_flag(&"keeper_strikes", n)
	var named := GameState.is_shilda_named()
	if n == 1:
		if named:
			curse_whisper.emit("Shilda'ya vurdum. Lanet bunu sevdi; o sevmedi.")
		else:
			curse_whisper.emit("O silüete vurdum. Lanet bunu sevdi; o sevmedi.")
	else:
		if named:
			curse_whisper.emit("Yine vurdum. Shilda'nın güveni sarsılıyor; bahçede onunla konuşmalıyım.")
		else:
			curse_whisper.emit("Yine vurdum. O silüetin güveni sarsılıyor; ona kılıç kaldırmamalıyım.")


func clear_curse(amount: float) -> void:
	if amount <= 0.0 or possessing:
		return
	if TestMode.curse_frozen(): return
	set_curse(curse - amount)


## Lanet değerini ayarla (0–100). 100'e ulaşırsa ele geçirilme başlar.
func set_curse(value: float) -> void:
	if possessing or DeathManager.is_dying:
		return
	var prev := curse
	curse = clampf(value, 0.0, CURSE_MAX)
	curse_changed.emit(curse)
	_update_band(prev)
	if curse > 0.0:
		visible_meter = true
	if curse >= CURSE_MAX:
		_begin_possession()


## Kayıt yüklemesi: değer ele geçirilmeyi tetiklemez (en çok 99), bant sessizce eşitlenir.
func restore_curse(value: float) -> void:
	curse = clampf(value, 0.0, CURSE_MAX - 1.0)
	if curse > 0.0:
		visible_meter = true
	curse_changed.emit(curse)
	var new_band := band_for(curse)
	if new_band != band:
		band = new_band
		band_changed.emit(band)


func _update_band(prev: float) -> void:
	var new_band := band_for(curse)
	if new_band != band:
		var old := band
		band = new_band
		band_changed.emit(band)
		if band > old:
			match band:
				Band.FIRST_SIGNS:
					curse_whisper.emit("Kulaklarımda uğultu var.")
				Band.DANGER:
					curse_whisper.emit("Kırmızı. Her yerde.")
				Band.CRITICAL:
					curse_whisper.emit("Dayanamıyorum—")
	if prev < 40.0 and curse >= 40.0:
		curse_whisper.emit("İçimde bir şey büyüyor.")


func _begin_possession() -> void:
	## Ölüm/final sırasında ele geçirme başlamaz.
	if DeathManager.is_dying or EndingManager.current != EndingManager.Ending.NONE:
		return
	## Yeniden giriş koruması: sekans sürerken ikinci çağrı çift overlay / çift sayaç üretmesin (BUG-010).
	if possessing:
		return
	var gen := _possession_gen
	possessing = true
	release_motion_locks()
	possession_started.emit()
	curse_possession_started.emit()
	curse_failed_life.emit()
	DialogueManager.clear()
	var repeat: bool = GameState.possession_count > 0
	GameState.possession_count += 1
	UiGate.set_cutscene(true)
	var scene := get_tree().current_scene
	var overlay: CanvasLayer = PossessionOverlay.new()
	scene.add_child(overlay)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var tint: Tween = null
	if player:
		tint = player.create_tween()
		tint.tween_property(player, "modulate", Color(1.6, 0.2, 0.3, 1.0), 0.6)
	await overlay.play(repeat)
	if gen != _possession_gen:
		return
	if tint and tint.is_valid():
		tint.kill() ## atlamada tint, yeniden doğan oyuncuyu kırmızı bırakmasın
	_reload_committed()
	await overlay.finish(repeat)
	if gen != _possession_gen:
		return
	UiGate.set_cutscene(false)
	possessing = false
	release_motion_locks()
	possession_finished.emit()
	curse_possession_finished.emit()


## Contract entrypoint (Interface Contract 1 / docs/reference/PROJECT.md)
func fail_curse_possession() -> void:
	if DeathManager.is_dying:
		return
	_begin_possession()


## Legacy alias for compatibility with R4/dispatch requirements
func _fail_life() -> void:
	_begin_possession()


## Son committed kayda dön: oda + güvenli konum; kalıcı dünya ilerlemesi (world_memory_state, PuzzleManager, player_progress_knowledge) KORUNUR.
func _reload_committed() -> void:
	var committed_data: Variant = SaveManager._read_with_fallback(SaveManager.SAVE_PATH)
	if not (committed_data is Dictionary):
		## BUG-032: committed bozuk/yok -> gecerliyse resume/yedek kaydina dus (asla cokme).
		push_warning("Committed kayıt okunamadı — resume/yedek kayda düşülüyor")
		committed_data = SaveManager._read_with_fallback(SaveManager.resume_path())
	elif String(committed_data.get("commit_reason", "")) == "new_game":
		## Henüz mühür yok: "Yeni Oyun" kaydı oyuncuyu en başa atmasın, bulunduğu odanın güvenli noktasına dön.
		var resume: Variant = SaveManager._read_with_fallback(SaveManager.resume_path())
		if resume is Dictionary and SaveManager._serial_of(resume) > SaveManager._serial_of(committed_data):
			committed_data = resume
	var life: Dictionary = GameState.character_current_life_knowledge
	if committed_data is Dictionary:
		var life_raw: Variant = committed_data.get("character_current_life_knowledge", {})
		life = life_raw if life_raw is Dictionary else {}
	var room_raw: Variant = life.get("checkpoint_room", life.get("room", &""))
	var room := StringName(str(room_raw)) if (room_raw is String or room_raw is StringName) else &""
	var was_retired := RoomManager.is_retired_room(room)
	room = RoomManager.resolve_room_id(room)
	## Oda sicili kurulmadan okunan geçerli devam kaydının oda kimliğini koru.
	var registered := RoomManager.has_room(room)
	if not registered and (RoomManager.has_room(&"awakening") or not RoomManager.ROOM_ORDER.has(String(room))):
		room = &"awakening"
	var cp: Variant = SaveManager.read_coord(life.get("checkpoint"))
	var pos := RoomManager.get_room_default_checkpoint(room)
	var safe_bounds := RoomManager.get_room_bounds(room).grow(-16.0)
	if registered and not was_retired and cp is Vector2 and safe_bounds.has_area() and safe_bounds.has_point(cp):
		pos = cp
	if was_retired:
		SaveManager.sync_retired_commit(true)

	GameState.character_current_life_knowledge["checkpoint"] = pos
	GameState.character_current_life_knowledge["checkpoint_room"] = room
	GameState.character_current_life_knowledge["room"] = room
	GameState.character_current_life_knowledge["spawn_id"] = &"checkpoint"

	if RoomManager.has_room(room):
		RoomManager.enter_room(room, &"checkpoint", false)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and player.has_method("respawn_at"):
		player.respawn_at(pos)
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("snap_to_target"):
		cam.snap_to_target()

	restore_curse(POSSESSION_SAFE_CURSE)
	CorpseManager.rebuild_world_corpses()
	SaveManager.save_game()


## Lanet / ele geçirme hareket etkisi bırakmaz: zaman ölçeği 1.0, hız çarpanı yok.
func release_motion_locks() -> void:
	DeathManager.release_time_scale()


func reset_for_new_life() -> void:
	_possession_gen += 1
	if possessing:
		UiGate.set_cutscene(false) ## sekans sırasında sahne yenilendiyse cutscene kilidi takılı kalmasın
	possessing = false
	release_motion_locks()
	curse = 0.0
	if band != Band.CONTROL:
		band = Band.CONTROL
		band_changed.emit(band)
	# Gösterge: meta olarak en az bir kez 50+ gördüyse açık kalabilir
	if not bool(GameState.player_progress_knowledge.get("curse_indicator_seen", false)):
		visible_meter = false
	curse_changed.emit(curse)


func unlock_indicator() -> void:
	visible_meter = true
	GameState.player_progress_knowledge["curse_indicator_seen"] = true
