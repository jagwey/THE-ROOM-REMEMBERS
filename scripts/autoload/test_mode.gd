extends Node
## Sahibin telefonda denemesi için ayrı kayıtlı deneme kipi. Kapalıyken hiçbir düğüm üretmez,
## hiçbir şey göstermez ve oyunun davranışına dokunmaz (kancalar tek satırlık koruma).
## Arayüz: scripts/ui/test_panel.gd (panel) + scripts/ui/test_overlay.gd (düğme, bilgi, başlık işareti).

signal mode_changed(active: bool)

const PANEL := preload("res://scripts/ui/test_panel.gd")
const OVERLAY := preload("res://scripts/ui/test_overlay.gd")
const SUFFIXES: Array[String] = ["", ".bak", ".prev"]
const SPEEDS: Array[float] = [1.0, 1.5, 2.0]
const ABILITIES: Dictionary = {
	"ability_soul_slash": "Ruh Kesimi",
	"ability_shadow_dash": "Gölge Atılması",
}
const CLIPS: Dictionary = {
	"cs01_awakening_rift": "Uyanış yarığı",
	"cs02_shilda_garden": "Shilda'nın bahçesi",
	"cs03_subject_14": "Denek 14",
	"cs04_night_1927": "1927 gecesi",
	"cs05_memory_book": "Unutulanların Kitabı",
	"cs06_new_horizon": "Yeni ufuk",
	"cs06_new_horizon_apart": "Yeni ufuk (ayrı)",
	"fin02b_shard_pull": "Parçanın çekilişi",
}

## Giriş: yalnız özet saklanır. Sıranın kendisi hiçbir dosyada yazmaz.
const GATE_SALT := "0567eda6d3d7084f"
const GATE_HASH := "c8eae8e1f2b7a7347763107e061f070786c6e1642a3300ffce7722a49a3b5ca0"
const GATE_TAPS := 6
const GATE_WINDOW := 6.0
const TAP_MAX_SEC := 0.5
const TAP_MAX_MOVE := 14.0
const ZONE_W := 0.22
const ZONE_H := 0.30

const RESCUE_Y := 330.0

## Testler kendi değerlerini koyar.
var gate_salt: String = GATE_SALT
var gate_hash: String = GATE_HASH
var clock_skew: float = 0.0

var active: bool = false
var godmode: bool = false
var noclip: bool = false
var speed: float = 1.0
var curse_freeze: bool = false
var button_hidden: bool = false
var info_visible: bool = false
var copy_failed := false ## son yeniden kopyalama yarım kaldı; panel söyler

var overlay: CanvasLayer
var panel: Control

var _real_path: String = ""
var _switching: bool = false
var _busy: bool = false
var _frozen_value: float = 0.0
var _force_death: bool = false

var _taps: Array[Dictionary] = []
var _down: Dictionary = {}

var _safe_room: StringName = &""
var _safe_samples: Array[Dictionary] = []
var _rescue_pending: bool = false
var _rescue_times: Array[float] = []
var _hazard_since: float = -1.0
var _hazard_last: float = -1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_real_path = SaveManager.SAVE_PATH
	DeathManager.rebirth_completed.connect(_on_rebirth)
	set_physics_process(false)
	if _boot_allowed() and FileAccess.file_exists(_mode_path()):
		_activate_paths()
		_load_options()
		_set_active(true)


## Test ortamında artık bayrak başka denetimleri deneme kipine sokmasın.
func _boot_allowed() -> bool:
	return OS.get_environment("TORIMON_TEST") != "1" or OS.get_environment("TORIMON_ADMIN_BOOT") == "1"


# --- Kayıt kümesi -------------------------------------------------------------

func admin_dir() -> String:
	return _real_path.get_base_dir().trim_suffix("/") + "/admin/" if _real_path.get_base_dir() != "user://" else "user://admin/"


func test_save_path() -> String:
	return admin_dir() + "torimon_save.json"


func real_save_path() -> String:
	return _real_path


func _mode_path() -> String:
	return admin_dir() + "mode.cfg"


## SaveManager._write_atomic koruması: kip açıkken yalnız deneme kümesine, kapalıyken yalnız
## gerçek kümeye yazılır; geçiş sürerken hiçbir yere yazılmaz.
func blocks_write(path: String) -> bool:
	return _switching or active != path.begins_with(admin_dir())


func _activate_paths() -> void:
	SaveManager.SAVE_PATH = test_save_path()
	SaveManager._save_serial = SaveManager._max_serial_on_disk()


func _set_active(on: bool) -> void:
	active = on
	set_physics_process(on)
	if on:
		_build_ui.call_deferred()
	else:
		_free_ui()
	mode_changed.emit(on)


func _set_paths(base: String) -> Array[String]:
	var out: Array[String] = []
	for b in [base, base.get_basename() + "_resume.json"]:
		for s in SUFFIXES:
			out.append(String(b) + s)
	return out


## Yalnız deneme klasöründeki dosyaları siler; başka yol verilirse reddeder.
func _remove_admin_file(path: String) -> void:
	if path.begins_with(admin_dir()) and FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _delete_test_set() -> void:
	for p in _set_paths(test_save_path()):
		_remove_admin_file(p)
		_remove_admin_file(p + ".tmp")


## Gerçek kaydın bayt bayt kopyası. Gerçek dosya yalnız okunur.
func _copy_real_set() -> bool:
	_delete_test_set()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(admin_dir()))
	var from := _set_paths(_real_path)
	var to := _set_paths(test_save_path())
	for i in from.size():
		if not FileAccess.file_exists(from[i]):
			continue
		var data := FileAccess.get_file_as_bytes(from[i])
		if data.is_empty() and FileAccess.get_open_error() != OK:
			return false
		var f := FileAccess.open(to[i], FileAccess.WRITE)
		if f == null:
			return false
		f.store_buffer(data)
		f.close()
		if FileAccess.get_file_as_bytes(to[i]) != data:
			return false
	return true


func _save_options() -> void:
	if not active:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("mode", "on", true)
	cfg.set_value("mode", "button_hidden", button_hidden)
	cfg.set_value("mode", "info", info_visible)
	cfg.save(_mode_path())


func _load_options() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(_mode_path()) == OK:
		button_hidden = bool(cfg.get_value("mode", "button_hidden", false))
		info_visible = bool(cfg.get_value("mode", "info", false))


# --- Açma / kapama --------------------------------------------------------------

## Bekleyen kayıt isteklerini düşürür; yeni sahne kaydını yükleyene dek yazma kapalı kalır
## (arada bellekte boş/deneme durumu vardır; o an yazılsa gerçek ilerlemenin önüne geçerdi).
func _begin_switch() -> void:
	_switching = true
	MobileInputManager.cancel_pending_autosave()
	SaveManager.reset_all_runtime_state()
	SaveManager._pending_resume = false


func _reload_title() -> void:
	var menu := _menu()
	var old := get_tree().current_scene
	menu.return_to_title()
	await _scene_changed(old)
	_switching = false


func enable(open_after: bool = false) -> bool:
	if active or _busy or _menu() == null:
		return false
	_busy = true
	_real_path = SaveManager.SAVE_PATH
	_begin_switch()
	if not _copy_real_set():
		_delete_test_set()
		await _reload_title()
		_busy = false
		return false
	_reset_cheats()
	_set_active(true)
	_activate_paths()
	_save_options()
	await _reload_title()
	_busy = false
	if open_after:
		open_panel()
	return true


func disable() -> void:
	if not active or _busy or _menu() == null:
		return
	_busy = true
	close_panel()
	_begin_switch()
	_reset_cheats()
	button_hidden = false
	info_visible = false
	## Önce kip işareti: arada uygulama ölürse sonraki açılış normal oyundur.
	_remove_admin_file(_mode_path())
	_delete_test_set()
	if DirAccess.dir_exists_absolute(admin_dir()):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(admin_dir()))
	SaveManager.SAVE_PATH = _real_path
	SaveManager._save_serial = SaveManager._max_serial_on_disk()
	_set_active(false)
	await _reload_title()
	_busy = false


## Deneme kaydını sıfırla (from_real=false) ya da gerçek kayıttan yeniden kopyala.
func rebuild_test_save(from_real: bool) -> void:
	if not active or _busy or _menu() == null:
		return
	_busy = true
	close_panel()
	_begin_switch()
	copy_failed = from_real and not _copy_real_set()
	if not from_real or copy_failed:
		_delete_test_set()
	_activate_paths()
	await _reload_title()
	_busy = false
	open_panel()


func _reset_cheats() -> void:
	copy_failed = false
	godmode = false
	noclip = false
	speed = 1.0
	curse_freeze = false
	_force_death = false
	_rescue_pending = false
	_safe_samples.clear()
	_rescue_times.clear()


# --- Oyun kancaları (kapalıyken hepsi etkisiz) -------------------------------------

func is_invulnerable() -> bool:
	return active and (godmode or noclip)


func curse_frozen() -> bool:
	return active and curse_freeze


func speed_factor() -> float:
	return speed if active else 1.0


## DeathManager.request_death koruması. Düşüşte oyuncu güvenli yere döner, diğer ölümler yok sayılır.
func absorbs_death(_reason: StringName) -> bool:
	if not is_invulnerable() or _force_death:
		return false
	var player := _player()
	if player == null:
		return true
	var now := _now()
	if now - _hazard_last > 0.3:
		_hazard_since = now
	_hazard_last = now
	## Zemin üstü tehlike görmezden gelinir; çukurda ya da tehlikede kalındıysa kurtarılır.
	if not noclip and not _rescue_pending and (player.global_position.y >= RESCUE_Y or now - _hazard_since > 1.5):
		_rescue_pending = true
		_rescue.call_deferred()
	return true


func _rescue() -> void:
	_rescue_pending = false
	_hazard_since = _now()
	var player := _player()
	if player == null or not active:
		return
	var now := _now()
	_rescue_times = _rescue_times.filter(func(t: float) -> bool: return now - t < 4.0)
	_rescue_times.append(now)
	player.respawn_at(_safe_position(_rescue_times.size() >= 3))


func _safe_position(force_default: bool = false) -> Vector2:
	var room := RoomManager.get_active_room_id()
	if not force_default and room == _safe_room:
		for i in range(_safe_samples.size() - 1, -1, -1):
			if _now() - float(_safe_samples[i]["t"]) >= 0.4:
				return _safe_samples[i]["pos"]
	return RoomManager.get_room_default_checkpoint(room)


func _physics_process(_delta: float) -> void:
	if not active or noclip or _rescue_pending:
		return
	var player := _player() as CharacterBody2D
	if player == null or UiGate.current_layer() != UiGate.Layer.NONE or DeathManager.is_dying:
		return
	var room := RoomManager.get_active_room_id()
	if room != _safe_room:
		_safe_room = room
		_safe_samples.clear()
	if not player.is_on_floor() or player.global_position.y >= RESCUE_Y or _now() - _hazard_last < 0.3:
		return
	if _safe_samples.is_empty() or _now() - float(_safe_samples[-1]["t"]) >= 0.2:
		_safe_samples.append({"pos": player.global_position, "t": _now()})
		if _safe_samples.size() > 8:
			_safe_samples.pop_front()


## Uçma: true dönerse oyuncunun olağan fizik adımı atlanır.
func noclip_step(player: CharacterBody2D, delta: float) -> bool:
	if not active or not noclip:
		return false
	var x := MobileInputManager.get_move_axis().x
	## HUD joystick'i dikey eksen vermez: Zıpla basılı = yukarı, Atıl basılı = aşağı.
	var y := Input.get_axis("ui_up", "ui_down")
	if MobileInputManager.jump_held:
		y -= 1.0
	if MobileInputManager.dash_held:
		y += 1.0
	player.velocity = Vector2.ZERO
	var b := RoomManager.get_active_room_bounds()
	var pos: Vector2 = player.global_position + Vector2(x, clampf(y, -1.0, 1.0)) * 220.0 * speed * delta
	player.global_position = pos.clamp(b.position + Vector2(12, 40), b.end - Vector2(12, 60))
	if absf(x) > 0.1:
		player.face_direction(signf(x))
	return true


func set_noclip(on: bool) -> void:
	noclip = on
	var player := _player() as CharacterBody2D
	if on or player == null:
		return
	var stuck := player.test_move(player.global_transform, Vector2.ZERO)
	player.respawn_at(_safe_position() if stuck else player.global_position)


func _on_rebirth() -> void:
	_safe_samples.clear()
	if curse_frozen():
		CurseManager.restore_curse(_frozen_value)


# --- Eylemler ----------------------------------------------------------------------

func set_speed(v: float) -> void:
	speed = v


func set_curse_value(v: float) -> void:
	CurseManager.set_curse(v)
	_frozen_value = CurseManager.curse


func set_curse_freeze(on: bool) -> void:
	curse_freeze = on
	_frozen_value = CurseManager.curse


func refill_hearts() -> void:
	GameState.hearts = GameState.max_hearts
	GameState.hearts_changed.emit(GameState.hearts, GameState.max_hearts)


func die_now() -> void:
	await get_tree().process_frame
	_force_death = true
	DeathManager.request_death(&"hearts")
	_force_death = false


func has_ability(id: String) -> bool:
	return bool(GameState.player_progress_knowledge.get(id, false))


func set_ability(id: String, on: bool) -> void:
	GameState.player_progress_knowledge[id] = on
	GameState.knowledge_changed.emit(&"player")
	RoomManager.sync_all_rooms()
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null:
		hud.refresh_touch_controls()


func active_rooms() -> PackedStringArray:
	return RoomManager.PROGRESS_ORDER


## Hızlı seyahat kurallarından bağımsız yol; oyuncunun fast_travel_block_reason'ı değişmez.
func travel(room_id: StringName) -> bool:
	if not active or not RoomManager.has_room(room_id) or DeathManager.is_dying:
		return false
	DialogueManager.clear()
	RoomManager.cancel_travel()
	_safe_samples.clear()
	_rescue_times.clear()
	RoomManager.enter_room(room_id, &"default")
	return RoomManager.get_active_room_id() == room_id


func step_room(dir: int) -> bool:
	var i := active_rooms().find(String(RoomManager.get_active_room_id()))
	return travel(StringName(active_rooms()[posmod(i + dir, active_rooms().size())]))


## Odanın bulmacaları + oda kapılarının dinlediği kimlikler.
func room_puzzle_ids(room: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in PuzzleManager.ROOM_PUZZLES.get(String(room), []):
		out.append(id)
	var root := RoomManager.get_active_room_root() if room == RoomManager.get_active_room_id() else null
	if root != null:
		for node in root.find_children("*", "", true, false):
			for prop in ["puzzle_listen", "puzzle_listen_all", "puzzle_id", "also_solve"]:
				var v: Variant = node.get(prop)
				if v is String or v is StringName:
					v = [v]
				if not (v is Array or v is PackedStringArray):
					continue
				for id in v:
					## Başka odanın bulmacası bu düğmeyle çözülmesin.
					if String(id) != "" and not out.has(StringName(id)) and _owner_room(StringName(id)) in ["", String(room)]:
						out.append(StringName(id))
	if String(room) == "decay_garden" and not out.has(&"decay_archive_key"):
		out.append(&"decay_archive_key")
	return out


func _owner_room(id: StringName) -> String:
	for room: String in PuzzleManager.ROOM_PUZZLES:
		if id in PuzzleManager.ROOM_PUZZLES[room]:
			return room
	return ""


func unlock_all_abilities() -> void:
	for id: String in ABILITIES:
		set_ability(id, true)


func solve_room_and_flash() -> void:
	var n := solve_room()
	if overlay != null and is_instance_valid(overlay):
		overlay.flash("%d bulmaca çözüldü" % n)


func solve_room() -> int:
	var n := 0
	for id in room_puzzle_ids(RoomManager.get_active_room_id()):
		if not PuzzleManager.is_solved(id):
			PuzzleManager.mark_solved(id)
			n += 1
	RoomManager.sync_all_rooms()
	SaveManager.save_game()
	return n


const ROOM_FLAGS: Dictionary = {
	"awakening_weight": "awakening_door_opened",
	"awakening_memory_code": "awakening_crystal_cracked",
	"decay_vine_shortcut": "decay_vine_open",
	"decay_vines": "decay_vine_open",
	"decay_archive_key": "decay_archive_open",
	"decay_weight_latch": "decay_weight_latched",
}


## Oda baştan: çözüm izleri silinir, deneme kaydına yazılır ve sahne o kayıttan yeniden kurulur.
func reset_room() -> void:
	if not active or _busy:
		return
	_busy = true
	var room := RoomManager.get_active_room_id()
	var ids := room_puzzle_ids(room)
	for id: StringName in PuzzleManager.LEGACY_ROOM_DONE.get(String(room), []):
		ids.append(id)
	var pz: Dictionary = GameState.world_memory_state.get("puzzles", {})
	for id in ids:
		var key := String(id)
		PuzzleManager.solved.erase(key)
		pz.erase(key)
		PuzzleManager._partial_dict().erase(key)
		if ROOM_FLAGS.has(key):
			GameState.set_world_flag(StringName(ROOM_FLAGS[key]), false)
		for counter in ["hint_fails", "hint_deaths"]:
			var c: Variant = GameState.world_memory_state.get(counter)
			if c is Dictionary:
				(c as Dictionary).erase(key)
	PuzzleManager.reset_live_for_load()
	var player := _player()
	if player != null:
		player.respawn_at(RoomManager.get_room_default_checkpoint(room))
	SaveManager.save_resume_point()
	await _reload_play()
	_busy = false


func play_clip(id: String) -> void:
	var flag := CinematicOverlay.flag_name(id)
	var key := String(flag)
	var had_flag: bool = GameState.get_world_flag(flag, null) != null
	var old: Variant = GameState.get_world_flag(flag, false)
	var had_fallback := CinematicOverlay._fallback_seen_flags.has(key)
	var clip := CinematicOverlay.new()
	if CinematicOverlay.CUTSCENES.has(id):
		clip._configure(id)
	else:
		clip._configure_clip(id)
	await CinematicOverlay._run_overlay(get_tree(), clip)
	if not had_fallback:
		CinematicOverlay._fallback_seen_flags.erase(key)
	if CinematicOverlay.CUTSCENES.has(id):
		GameState.set_world_flag(flag, old)
		if not had_flag:
			(GameState.world_memory_state["flags"] as Dictionary).erase(key)


## Finalin hemen öncesi: kristal hazır, oyuncu yanında. Dokununca gerçek final başlar.
func jump_to_final() -> bool:
	for flag in [&"game_completed", &"final_seal_broken", &"x_revealed", &"final_together"]:
		GameState.set_story_flag(flag, false)
	GameState.set_world_flag(&"seal_shard_1", true)
	GameState.set_world_flag(&"seal_shard_2", true)
	GameState.set_shilda_named(true)
	set_ability("ability_soul_slash", true)
	for id: StringName in [&"core_seal_bond_1", &"core_seal_bond_2", &"core_seal_bond_3", &"core_seal", &"core_defense"]:
		PuzzleManager.mark_solved(id)
	if not travel(&"core"):
		return false
	RoomManager.sync_all_rooms()
	var keeper := get_tree().get_first_node_in_group("keeper") as Node2D
	if keeper != null:
		keeper.visible = true
		keeper.global_position = Vector2(560, 280)
	var crystal := get_tree().get_first_node_in_group("core_crystal") as Node2D
	var player := _player()
	if crystal != null and player != null:
		player.respawn_at(Vector2(crystal.global_position.x - 56.0, player.global_position.y))
	return true


# --- Oyuna geçiş -------------------------------------------------------------------

## Başlıktayken önce deneme kaydıyla oyuna girer, sonra eylemi çalıştırır.
## Oyundayken panel kapandıktan hemen sonra closure bağımlılığı ve calm beklemesi olmadan çalışır.
func run_in_play(action: Callable, message: String = "") -> void:
	if not active or _busy:
		return
	var was_title := is_title_open()
	close_panel()
	if was_title:
		_busy = true
		await _reload_play()
		_busy = false
		## Açılış diyaloğu sahneden birkaç kare sonra gelir: oyun 12 kare boş kalınca başla.
		var calm := 0
		var guard := 0
		while calm < 12 and guard < 240:
			guard += 1
			await get_tree().process_frame
			if not active or _busy or is_title_open():
				return
			calm = calm + 1 if UiGate.current_layer() == UiGate.Layer.NONE else 0
	else:
		await get_tree().process_frame
		if not active or _busy or is_title_open():
			return
	if not action.is_valid():
		return
	await action.call()
	if message != "" and overlay != null and is_instance_valid(overlay):
		overlay.flash(message)


func _reload_play() -> void:
	var menu := _menu()
	if not SaveManager.has_save():
		var fresh: Dictionary = SaveManager._build_fresh_commit_data()
		fresh["player_progress_knowledge"]["awakening_mystery_seen"] = true
		fresh["story_flags"]["intro_completed"] = true
		SaveManager._write_atomic(SaveManager.SAVE_PATH, fresh)
	MobileInputManager.cancel_pending_autosave()
	SaveManager._pending_resume = false
	menu._force_title = false
	menu._title_shown = true
	UiGate.set_title(false)
	var old := get_tree().current_scene
	SaveManager.reset_all_runtime_state()
	RoomManager.reset_registry()
	get_tree().reload_current_scene()
	await _scene_changed(old)
	## "Nerede kalmıştım?" karşılaması deneme eylemini bekletmesin.
	for i in 240:
		DialogueManager.clear()
		await get_tree().process_frame
		if i > 20 and UiGate.current_layer() == UiGate.Layer.NONE:
			break


func _scene_changed(old: Node) -> void:
	for i in 1200:
		await get_tree().process_frame
		var now := get_tree().current_scene
		if now != null and now != old and now.is_node_ready():
			break
	await get_tree().process_frame
	await get_tree().process_frame


# --- Arayüz ------------------------------------------------------------------------

func _build_ui() -> void:
	if not active or overlay != null:
		return
	overlay = OVERLAY.new()
	overlay.name = "TestOverlay"
	add_child(overlay)


func _free_ui() -> void:
	close_panel()
	if overlay != null:
		remove_child(overlay)
		overlay.queue_free()
		overlay = null


func open_panel() -> void:
	if not active or _busy or is_panel_open():
		return
	_build_ui()
	if not is_title_open():
		if _menu() != null and _menu().is_menu_open():
			_menu().close_menu()
		var journal := get_tree().get_first_node_in_group("journal_ui")
		if journal != null and journal.visible and journal.has_method("close_journal"):
			journal.close_journal()
		if UiGate.current_layer() != UiGate.Layer.NONE:
			return
		UiGate.set_pause_menu(true)
	MobileInputManager.clear_held_inputs()
	panel = PANEL.new()
	panel.name = "TestPanel"
	overlay.add_child(panel)


func close_panel() -> void:
	if not is_panel_open():
		return
	panel.get_parent().remove_child(panel)
	panel.queue_free()
	panel = null
	if not is_title_open():
		UiGate.set_pause_menu(false)
	MobileInputManager.clear_held_inputs()


func is_panel_open() -> bool:
	return panel != null and is_instance_valid(panel)


func set_button_hidden(on: bool) -> void:
	button_hidden = on
	_save_options()


func set_info_visible(on: bool) -> void:
	info_visible = on
	_save_options()


## HUD, düğmeye inen parmağı oyun dokunuşu saymasın.
func owns_touch(event: InputEvent) -> bool:
	return active and overlay != null and overlay.owns_touch(event)


## Kip satırının (Panel, Gizle, Kapat) durduğu yerler: başlık ana sayfası ve oyun içi menü.
func in_menu() -> bool:
	var menu := _menu()
	return _title_main_ready() or (menu != null and menu.is_menu_open() and not menu.is_overlay_open())


func is_title_open() -> bool:
	var menu := _menu()
	return menu != null and menu.is_title_open()


func _menu() -> Node:
	return get_tree().get_first_node_in_group("session_menu")


func _player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0 + clock_skew


# --- Giriş (yalnız başlık ana sayfası; olay tüketilmez, iz bırakılmaz) -----------------

func _input(event: InputEvent) -> void:
	if active:
		if is_panel_open() and event.is_action_pressed("ui_cancel"):
			close_panel()
			get_viewport().set_input_as_handled()
		return
	var touch := event as InputEventScreenTouch
	var click := event as InputEventMouseButton
	if touch == null and (click == null or click.button_index != MOUSE_BUTTON_LEFT):
		return
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if _busy or not _title_main_ready():
		_forget_taps()
		return
	var index := touch.index if touch != null else -1
	var pos: Vector2 = touch.position if touch != null else click.position
	if event.is_pressed():
		var zone := zone_at(pos)
		if zone == "" or not _down.is_empty():
			_forget_taps()
			return
		_down[index] = {"zone": zone, "pos": pos, "t": _now()}
		return
	if not _down.has(index):
		return
	var start: Dictionary = _down[index]
	_down.erase(index)
	var canceled: bool = touch != null and touch.canceled
	if canceled or zone_at(pos) != start["zone"] or pos.distance_to(start["pos"]) > TAP_MAX_MOVE or _now() - float(start["t"]) > TAP_MAX_SEC:
		_forget_taps()
		return
	_taps.append({"zone": start["zone"], "t": start["t"]})
	if _taps.size() > GATE_TAPS:
		_taps.pop_front()
	if _taps.size() == GATE_TAPS and _now() - float(_taps[0]["t"]) <= GATE_WINDOW:
		var names := PackedStringArray()
		for tap in _taps:
			names.append(tap["zone"])
		if (gate_salt + ":" + ",".join(names)).sha256_text() == gate_hash:
			_forget_taps()
			enable.call_deferred(true)


func _forget_taps() -> void:
	_taps.clear()
	_down.clear()


func _title_main_ready() -> bool:
	var menu := _menu()
	if menu == null or not menu.is_title_open() or menu.is_overlay_open():
		return false
	var title: Control = menu._title_screen
	return title != null and title.is_visible_in_tree() and title._page == &"main" and not title._closing \
			and not (title._credits_panel != null and title._credits_panel.visible)


func zone_at(pos: Vector2) -> String:
	var zones := corner_zones()
	for id: String in zones:
		if (zones[id] as Rect2).has_point(pos):
			return id
	return ""


## Köşe alanları güvenli kenardan başlar; etkileşimli bir denetime değen kısım kırpılır.
func corner_zones() -> Dictionary:
	var size := get_viewport().get_visible_rect().size
	var ins: Vector4 = MobileInputManager.safe_insets(size)
	var w := size.x * ZONE_W
	var h := size.y * ZONE_H
	var zones := {
		"TL": Rect2(0, 0, ins.x + w, ins.y + h),
		"TR": Rect2(size.x - ins.z - w, 0, ins.z + w, ins.y + h),
		"BL": Rect2(0, size.y - ins.w - h, ins.x + w, ins.w + h),
		"BR": Rect2(size.x - ins.z - w, size.y - ins.w - h, ins.z + w, ins.w + h),
	}
	var blocks := interactive_rects()
	for id: String in zones:
		for block in blocks:
			zones[id] = _trim(zones[id], block, id)
	return zones


func interactive_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var menu := _menu()
	if menu == null or menu._title_screen == null:
		return out
	for node in (menu._title_screen as Control).find_children("*", "Control", true, false):
		var c := node as Control
		if c.is_visible_in_tree() and (c is BaseButton or c is Range or c.theme_type_variation == &"SaveCard"):
			out.append(c.get_global_rect().grow(4.0))
	return out


func _trim(zone: Rect2, block: Rect2, id: String) -> Rect2:
	if not zone.intersects(block):
		return zone
	var by_x := zone
	var by_y := zone
	if id.ends_with("L"):
		by_x.size.x = maxf(0.0, block.position.x - zone.position.x)
	else:
		by_x.position.x = minf(zone.end.x, block.end.x)
		by_x.size.x = zone.end.x - by_x.position.x
	if id.begins_with("T"):
		by_y.size.y = maxf(0.0, block.position.y - zone.position.y)
	else:
		by_y.position.y = minf(zone.end.y, block.end.y)
		by_y.size.y = zone.end.y - by_y.position.y
	return by_x if by_x.get_area() >= by_y.get_area() else by_y
