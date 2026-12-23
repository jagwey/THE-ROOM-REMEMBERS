extends SceneTree
## Konuşma biter bitmez ara sahne açılmaz: son satır kapandıktan sonra yaklaşık 1.0–1.4 sn nefes payı vardır,
## bu sürede girdi kilitlidir, sonunda bırakılır. Süreler gerçek saatle, gerçek çağıranlar üzerinden ölçülür.
## DIALOGUE_BREATH_SEC sıfırlanırsa bu denetim FAIL verir.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/cinematic_breath_audit.gd
const BREATH_MIN_MS := 1000
const BREATH_MAX_MS := 1400
const SHOWN_MAX_MS := 2000
const CALLERS: Array[String] = [
	"res://scripts/keeper/keeper_controller.gd",
	"res://scripts/story/shilda_garden_trust.gd",
	"res://scripts/story/page_order_puzzle.gd",
	"res://scripts/story/final_sequence.gd",
	"res://scripts/world/cinematic_relic.gd",
]

var failures := 0
var passes := 0
var gate: Node
var gs: Node
var dm: Node
var rm: Node
var pm: Node
var deaths: Node
var curse: Node
var player: CharacterBody2D
## Tekiller kurulmadan derlenmesin diye çalışırken yüklenir.
var Overlay: GDScript

var _watching := false
var _closed_ms := -1
var _unlocked_frames := 0
var _watched_frames := 0
var _start_x := 0.0
var _moved := 0.0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_TOUCH_UI", "1")
	_run.call_deferred()


func check(ok: bool, label: String, detail: Variant = "") -> void:
	if ok:
		passes += 1
	else:
		failures += 1
	print("BREATH ", "PASS " if ok else "FAIL ", label, " ", detail)


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _run() -> void:
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("BREATH SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	Overlay = load("res://scripts/ui/cinematic_overlay.gd")
	gate = root.get_node("UiGate")
	gs = root.get_node("GameState")
	dm = root.get_node("DialogueManager")
	rm = root.get_node("RoomManager")
	pm = root.get_node("PuzzleManager")
	deaths = root.get_node("DeathManager")
	curse = root.get_node("CurseManager")
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.5)
	dm.clear()
	gate.set_story(false)
	player = current_scene.get_node("Player")
	dm.dialogue_closed.connect(func() -> void: _closed_ms = Time.get_ticks_msec())
	process_frame.connect(_sample)
	Overlay.debug_force_play = true
	## `-- olcum` ya da `-- kesinti` yalnız bir yarıyı koşar (paralel koşu için); boşsa hepsi.
	var part := OS.get_cmdline_user_args()
	if part.is_empty() or "olcum" in part:
		_test_callers()
		await _test_no_dialogue()
		await _test_garden()
		await _test_intake()
		await _test_night()
		await _test_book()
		await _test_vigil()
		await _test_shard()
	if part.is_empty() or "kesinti" in part:
		await _test_room_change()
		await _test_possession()
		await _test_death()
		await _test_pause()
		await _test_background()
		await _test_scene_change()
	Overlay.debug_force_play = false
	sm.delete_all_save_files()
	print("BREATH DONE passes=", passes, " failures=", failures)
	quit(1 if failures else 0)


## Konuşma kapanışından resim görünene kadar her karede kilide ve oyuncunun yerine bakar.
func _sample() -> void:
	if not _watching or _closed_ms < 0:
		return
	_watched_frames += 1
	if not (gate.is_cutscene() and gate.blocks_movement() and gate.blocks_combat()
			and gate.blocks_gameplay_input() and gate.pauses_world_threats()):
		_unlocked_frames += 1
	_moved = maxf(_moved, absf(player.global_position.x - _start_x))


func _enter(id: StringName) -> Node:
	rm.enter_room(id, &"default", false)
	await _wait(0.5)
	dm.clear()
	gate.set_story(false)
	await _wait(0.2)
	## Önceki konuşma bu ölçüme karışmasın.
	dm.last_closed_ms = -1
	return (rm._rooms[id] as Dictionary)["root"]


func _unsee(id: String) -> void:
	gs.set_world_flag(Overlay.flag_name(id), false)


func _touch(at := Vector2(320, 90)) -> void:
	for down: bool in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 3
		e.position = at
		e.pressed = down
		root.push_input(e, true)


## Konuşmayı gerçek dokunuşlarla sonuna kadar geçer; kapanış anı `_closed_ms` olur.
func _tap_dialogue_closed(label: String) -> bool:
	var until := Time.get_ticks_msec() + 4000
	while not dm.is_open and Time.get_ticks_msec() < until:
		await process_frame
	if not dm.is_open:
		check(false, "%s konuşması açıldı" % label)
		return false
	_closed_ms = -1
	_start_x = player.global_position.x
	_moved = 0.0
	_unlocked_frames = 0
	_watched_frames = 0
	_watching = true
	until = Time.get_ticks_msec() + 20000
	while _closed_ms < 0 and Time.get_ticks_msec() < until:
		_touch()
		if _closed_ms < 0:
			await _wait(0.05)
	check(_closed_ms >= 0, "%s konuşması dokunuşla kapandı" % label)
	return _closed_ms >= 0


func _overlay_soon() -> CanvasLayer:
	for i in 30:
		if Overlay.is_playing():
			return Overlay.get_active_overlay()
		await process_frame
	return null


## Kapanıştan resme kadar ölçer, sonra sahneyi geçip kilidin bırakıldığını doğrular.
func _measure(label: String, id: String) -> void:
	if not await _tap_dialogue_closed(label):
		_watching = false
		return
	Input.action_press(&"ui_right")
	var o := await _overlay_soon()
	check(o != null and String(o._cutscene_id) == id, "%s sahnesi sırada" % label)
	if o == null:
		Input.action_release(&"ui_right")
		_watching = false
		return
	var breath_end := -1
	var until := Time.get_ticks_msec() + 5000
	var next_tap := 0
	while o._phase != Overlay.Phase.PLAYING and Time.get_ticks_msec() < until:
		if breath_end < 0 and o._phase != Overlay.Phase.BREATH:
			breath_end = Time.get_ticks_msec()
		## Sabırsız dokunuşlar: beklemeyi kısaltmaz, ilk yazıyı da geçirmez.
		if Time.get_ticks_msec() >= next_tap:
			_touch()
			next_tap = Time.get_ticks_msec() + 120
		await process_frame
	_watching = false
	Input.action_release(&"ui_right")
	var shown: int = o._scene_shown_ms
	var breath: int = breath_end - _closed_ms
	check(breath_end > 0 and breath >= BREATH_MIN_MS and breath <= BREATH_MAX_MS, "%s nefes payı (ms)" % label, breath)
	check(shown > 0 and shown - _closed_ms >= BREATH_MIN_MS and shown - _closed_ms <= SHOWN_MAX_MS, "%s kapanıştan resme (ms)" % label, shown - _closed_ms)
	check(_watched_frames > 5 and _unlocked_frames == 0, "%s kilit hiç düşmedi (kare)" % label, "%d/%d" % [_unlocked_frames, _watched_frames])
	check(_moved < 1.0, "%s oyuncu yerinde" % label, _moved)
	check(o._shot_index == 0 and o._line_index == 0 and not o._closing, "%s ilk yazı yerinde" % label)
	check(o._line_complete == (GameSettings.text_cps() <= 0.0), "%s ilk yazı baştan yazılıyor" % label)
	await _close(o, label)


func _close(o: Variant, label: String) -> void:
	if is_instance_valid(o) and not o._closing:
		o._finish(true)
	await _wait(1.3)
	dm.clear()
	await _wait(0.3)
	dm.clear()
	gate.set_story(false)
	check(not gate.is_cutscene() and not gate.blocks_movement(), "%s sonunda kilit bırakıldı" % label, gate.current_layer())


## ---- Çağıranlar ----
func _test_callers() -> void:
	## Bekleme tek yerde: çağıranlarda oynatmadan hemen önce ayrı zamanlayıcı yok.
	for path in CALLERS:
		var lines := FileAccess.get_file_as_string(path).split("\n")
		var calls := 0
		var timers := 0
		for i in lines.size():
			if not ("play_once(" in lines[i] or "play_clip(" in lines[i]) or lines[i].strip_edges().begins_with("#"):
				continue
			calls += 1
			for j in range(maxi(0, i - 3), i):
				if "create_timer" in lines[j] and not lines[j].strip_edges().begins_with("#"):
					timers += 1
		check(calls > 0 and timers == 0, "ayrı zamanlayıcı yok: %s" % path.get_file(), "çağrı=%d" % calls)
	check(Overlay.DIALOGUE_BREATH_SEC >= 1.0 and Overlay.DIALOGUE_BREATH_SEC <= 1.4, "nefes payı sabiti", Overlay.DIALOGUE_BREATH_SEC)


func _test_no_dialogue() -> void:
	await _enter(&"library_page")
	var t := Time.get_ticks_msec()
	Overlay.play_clip(self, "fin02b_shard_pull")
	var o := await _overlay_soon()
	check(o != null and o._phase == Overlay.Phase.BLACKOUT, "önünde konuşma yoksa beklenmez")
	while o != null and o._phase != Overlay.Phase.PLAYING and Time.get_ticks_msec() - t < 3000:
		await process_frame
	check(Time.get_ticks_msec() - t < 900, "konuşmasız açılış (ms)", Time.get_ticks_msec() - t)
	await _close(o, "konuşmasız")
	## Çoktan bitmiş konuşma da bekletmez.
	dm.last_closed_ms = Time.get_ticks_msec() - 5000
	Overlay.play_clip(self, "fin02b_shard_pull")
	o = await _overlay_soon()
	check(o != null and o._phase == Overlay.Phase.BLACKOUT, "eski konuşma bekletmez")
	await _close(o, "eski konuşma")
	## İstenen en az nefes, önünde konuşma olmasa da uygulanır (cs01).
	dm.last_closed_ms = -1
	_unsee("cs01_awakening_rift")
	t = Time.get_ticks_msec()
	Overlay.play_once(self, "cs01_awakening_rift", false, Overlay.DIALOGUE_BREATH_SEC)
	o = await _overlay_soon()
	check(o != null and o._phase == Overlay.Phase.BREATH and gate.is_cutscene(), "en az nefes kilitli başlar")
	while o != null and o._phase == Overlay.Phase.BREATH and Time.get_ticks_msec() - t < 3000:
		await process_frame
	t = Time.get_ticks_msec() - t
	check(t >= BREATH_MIN_MS and t <= BREATH_MAX_MS, "en az nefes (ms)", t)
	await _close(o, "en az nefes")


func _test_garden() -> void:
	var room := await _enter(&"decay_garden")
	gs.set_story_flag(&"shilda_name_known", true)
	gs.player_progress_knowledge["shilda_garden_beat"] = false
	_unsee("cs02_shilda_garden")
	var node: Node = null
	for n in room.find_children("*", "Area2D", true, false):
		if n.get_script() != null and (n.get_script() as Script).resource_path.ends_with("shilda_garden_trust.gd"):
			node = n
	check(node != null, "bahçe konuşması bulundu")
	if node == null:
		return
	node.on_interact(player)
	await _measure("bahçe", "cs02_shilda_garden")


func _test_intake() -> void:
	var room := await _enter(&"experiment_intake")
	_unsee("cs03_subject_14")
	room.get_node("Interactive/Admission").on_interact(player)
	await _measure("kabul", "cs03_subject_14")


func _test_night() -> void:
	var room := await _enter(&"mirrors_1927")
	_unsee("cs04_night_1927")
	pm.mark_solved(&"mirrors_1927_walk")
	dm.clear()
	room.get_node("Interactive/NightEcho").on_interact(player)
	await _measure("1927 gecesi", "cs04_night_1927")


func _test_book() -> void:
	await _enter(&"library_page")
	gs.set_story_flag(&"memory_book_taken", false)
	_unsee("cs05_memory_book")
	var puzzle := get_first_node_in_group("page_order_puzzle")
	check(puzzle != null, "sayfa bulmacası bulundu")
	if puzzle == null:
		return
	puzzle._reveal_memory_book()
	await _measure("kitap", "cs05_memory_book")


func _test_vigil() -> void:
	await _enter(&"awakening_vigil")
	_unsee("cs01_awakening_rift")
	gs.player_progress_knowledge["vigil_parted"] = false
	gs.player_progress_knowledge["vigil_talk_done"] = true
	var keeper := get_first_node_in_group("keeper")
	dm.say("Noroi", "Deneme.")
	## Gerçek akıştaki sıra: konuşma kapanır, aynı anda nöbet kapanışı çağrılır.
	dm.dialogue_finished.connect(func(_ok: bool) -> void:
		keeper._vigil_finishing = false
		pm.mark_solved(&"awakening_vigil_trace")
		keeper._vigil_try_finish(), CONNECT_ONE_SHOT)
	await _measure("nöbet", "cs01_awakening_rift")
	check(bool(gs.player_progress_knowledge.get("vigil_parted", false)), "nöbet sonunda Shilda gitmiş sayılır")
	## Uygulama sahnenin ortasında kapandıysa: kayıt "konuşma ve iz tamam, sahne görülmedi" der; odaya dönünce oynar.
	await _enter(&"library_page")
	_unsee("cs01_awakening_rift")
	gs.player_progress_knowledge["vigil_parted"] = false
	rm.enter_room(&"awakening_vigil", &"default", false)
	var until := Time.get_ticks_msec() + 5000
	while not Overlay.is_playing() and Time.get_ticks_msec() < until:
		await process_frame
	var o: CanvasLayer = Overlay.get_active_overlay()
	check(o != null and String(o._cutscene_id) == "cs01_awakening_rift", "yarıda kalan nöbet sahnesi odaya dönünce oynar")
	if o != null:
		while o._phase != Overlay.Phase.PLAYING and Time.get_ticks_msec() < until + 5000:
			await process_frame
		await _close(o, "yarıda kalan nöbet")
	check(bool(gs.player_progress_knowledge.get("vigil_parted", false)), "yarıda kalan nöbet kapanır")


func _test_shard() -> void:
	await _enter(&"library_page")
	dm.say("X", "Deneme.")
	dm.dialogue_finished.connect(func(_ok: bool) -> void: Overlay.play_clip(self, "fin02b_shard_pull"), CONNECT_ONE_SHOT)
	await _measure("parçanın çekilişi", "fin02b_shard_pull")


## ---- Kesintiler: kilit hiçbirinde takılı kalmaz. ----
func _start_breath(id: String) -> CanvasLayer:
	_unsee(id)
	dm.say("Noroi", "Deneme.")
	dm.dialogue_finished.connect(func(_ok: bool) -> void: Overlay.play_once(self, id), CONNECT_ONE_SHOT)
	if not await _tap_dialogue_closed("kesinti"):
		return null
	_watching = false
	var o := await _overlay_soon()
	await _wait(0.2)
	check(o != null and o._phase == Overlay.Phase.BREATH and gate.is_cutscene(), "nefes payı sürüyor")
	return o


func _check_free(label: String, id: String) -> void:
	check(not Overlay.is_playing() and not gate.is_cutscene(), "%s kilit bırakıldı" % label, gate.current_layer())
	check(not Overlay.has_seen(self, id), "%s bayrak yazılmadı" % label)


func _test_room_change() -> void:
	await _enter(&"library_page")
	await _start_breath("cs05_memory_book")
	rm.enter_room(&"library_hall", &"default", false)
	await _wait(0.3)
	_check_free("oda değişimi", "cs05_memory_book")
	dm.clear()


func _test_possession() -> void:
	await _enter(&"library_page")
	await _start_breath("cs05_memory_book")
	curse._begin_possession()
	await process_frame
	check(not Overlay.is_playing() and not Overlay.has_seen(self, "cs05_memory_book"), "ele geçirilme sahneyi keser, bayrak yok")
	var until := Time.get_ticks_msec() + 30000
	while curse.possessing and Time.get_ticks_msec() < until:
		await process_frame
	await _wait(0.5)
	dm.clear()
	check(not curse.possessing and not gate.is_cutscene(), "ele geçirilme bitince kilit yok", gate.current_layer())


func _test_death() -> void:
	await _enter(&"library_page")
	var o := await _start_breath("cs05_memory_book")
	deaths.request_death(&"thorn")
	await _wait(0.1)
	## Ölüm isteği sahne bitene kadar bekler; sahne kapanınca ölüm işler, kilit kalmaz.
	check(not deaths.is_dying and Overlay.is_playing(), "beklemede ölüm başlamaz")
	if is_instance_valid(o):
		o._abort()
	await _wait(0.2)
	check(deaths.is_dying, "bekleyen ölüm sahneden sonra işler")
	var until := Time.get_ticks_msec() + 30000
	while deaths.is_dying and Time.get_ticks_msec() < until:
		if dm.is_open:
			dm.advance()
		await process_frame
	await _wait(0.3)
	dm.clear()
	gate.set_story(false)
	check(not deaths.is_dying and not gate.is_cutscene() and not gate.blocks_movement(), "ölümden sonra kilit yok", gate.current_layer())


func _test_pause() -> void:
	await _enter(&"library_page")
	var o := await _start_breath("cs05_memory_book")
	gate.set_pause_menu(true)
	await process_frame
	var left: float = o._breath_left
	await _wait(1.6)
	check(is_instance_valid(o) and o._phase == Overlay.Phase.BREATH and is_equal_approx(o._breath_left, left), "duraklatınca sayaç durur", left)
	gate.set_pause_menu(false)
	var until := Time.get_ticks_msec() + 4000
	while o._phase != Overlay.Phase.PLAYING and Time.get_ticks_msec() < until:
		await process_frame
	check(o._phase == Overlay.Phase.PLAYING, "duraklat kapanınca sahne açılır")
	await _close(o, "duraklatma")


func _test_background() -> void:
	await _enter(&"library_page")
	var o := await _start_breath("cs05_memory_book")
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await _wait(0.4)
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await _wait(0.2)
	check(is_instance_valid(o) and Overlay.is_playing(), "arka plana gidince sahne kaybolmaz")
	var hud_menu: bool = gate.current_layer() == gate.Layer.PAUSE_MENU
	if hud_menu:
		check(o._phase == Overlay.Phase.BREATH, "arka planda sayaç durur")
		for n in root.find_children("*", "CanvasLayer", true, false):
			if n.has_method("close_menu"):
				n.close_menu()
		gate.set_pause_menu(false)
	paused = false
	var until := Time.get_ticks_msec() + 4000
	while is_instance_valid(o) and o._phase != Overlay.Phase.PLAYING and Time.get_ticks_msec() < until:
		await process_frame
	check(is_instance_valid(o) and o._phase == Overlay.Phase.PLAYING, "dönünce sahne açılır", "menü=%s" % hud_menu)
	await _close(o, "arka plan")


func _test_scene_change() -> void:
	await _enter(&"library_page")
	await _start_breath("cs05_memory_book")
	change_scene_to_file("res://scenes/main/main.tscn")
	await _wait(0.6)
	check(not Overlay.is_playing() and not Overlay.has_seen(self, "cs05_memory_book"), "sahne değişince ara sahne açılmaz")
	check(not gate.has_cutscene_source(&"cinematic_overlay") and gate.current_layer() != gate.Layer.CUTSCENE, "sahne değişince kilit yok", gate.current_layer())
