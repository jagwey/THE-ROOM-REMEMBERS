extends SceneTree
## Finali baştan sona gerçek hızda, gerçek dokunuşlarla oynatır (hızlı kip değil): sahne sırası, ara sahneler,
## müzik, kilit ve başlığa dönüş. Yalnız bitiş kartı ile jenerik hızlandırılır.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/final_playthrough_audit.gd -- birlikte|ayri
const LIMIT_MS := 240000
const TAP_EVERY_MS := 220
const FAST_STAGES: Array[String] = ["title_card", "part_two_teaser", "credits"]
const FAST_SCALE := 4.0

var failures := 0
var passes := 0
var gate: Node
var gs: Node
var dm: Node
var am: Node
var FS: GDScript
var Overlay: GDScript

var _together := true
var _events: Array[String] = []
var _music: Dictionary = {}
var _open_frames := 0
var _frames := 0
var _lines := 0
var _longest_open_ms := 0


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
	print("PLAY ", "PASS " if ok else "FAIL ", label, " ", detail)


func _touch(at := Vector2(320, 90)) -> void:
	for down: bool in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 3
		e.position = at
		e.pressed = down
		root.push_input(e, true)


func _note(event: String) -> void:
	if _events.is_empty() or _events.back() != event:
		_events.append(event)
		_music[event] = String(am.get("_music_track"))
		print("PLAY INFO ", Time.get_ticks_msec(), " ", event, " müzik=", _music[event])


func _run() -> void:
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("PLAY SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	_together = not ("ayri" in OS.get_cmdline_user_args())
	FS = load("res://scripts/story/final_sequence.gd")
	Overlay = load("res://scripts/ui/cinematic_overlay.gd")
	gate = root.get_node("UiGate")
	gs = root.get_node("GameState")
	dm = root.get_node("DialogueManager")
	am = root.get_node("AudioManager")
	var em := root.get_node("EndingManager")
	am.debug_force_enable()
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.5).timeout
	dm.clear()
	gate.set_story(false)
	root.get_node("PuzzleManager").mark_solved(&"core_seal")
	for flag: StringName in [&"seal_shard_1", &"seal_shard_2"]:
		gs.set_world_flag(flag, true)
	gs.set_shilda_named(true)
	gs.player_progress_knowledge["ability_soul_slash"] = true
	gs.player_progress_knowledge["trusted_keeper"] = _together
	gs.player_progress_knowledge["truth_seen"] = _together
	root.get_node("RoomManager").enter_room(&"core", &"default", false)
	await create_timer(1.0).timeout
	dm.clear()
	gate.set_story(false)
	_note("başlangıç")
	check(String(am.get("_music_track")) == "file:core", "Çekirdek müziği çalıyor", am.get("_music_track"))
	var old_scene := current_scene
	Overlay.debug_force_play = true
	dm.line_shown.connect(func(_who: String, _text: String) -> void: _lines += 1)

	var begun := Time.get_ticks_msec()
	em.trigger(em.Ending.PART_ONE, false)
	await _drive(begun)
	Engine.time_scale = 1.0
	var took := (Time.get_ticks_msec() - begun) / 1000.0
	var r: Dictionary = FS.last_run
	check(bool(r.get("title_requested", false)) and not bool(r.get("save_failed", true)), "final sona vardı ve kaydedildi (sn)", took)
	check(String(r.get("variant", "")) == ("together" if _together else "apart"), "kapanış türü", r.get("variant"))

	var cs06 := "cs06_new_horizon" if _together else "cs06_new_horizon_apart"
	var want: Array[String] = ["başlangıç", "setup", "seal_break", "shilda_human", "exit_door_opens", "x_enters",
		"domain_screens", "shard_pull", "ara:fin02b_shard_pull", "portal"]
	if not _together:
		want.append("shilda_departs")
	want.append_array(["escape_through_gate", "ara:" + cs06, "title_card", "part_two_teaser", "credits", "finish"])
	var got := _events.filter(func(e: String) -> bool: return e in want or e.begins_with("ara:") or e == "shilda_departs")
	check(got == want, "sahne sırası", got)
	check(r.get("flag_order", []) == ["final_seal_broken", "x_revealed", "game_completed"], "bayrak sırası", r.get("flag_order"))
	check(bool(r.get("kneel_pose", false)), "kıymık sahnesinden sonra Noroi diz çökmüş")
	check(_lines >= 20, "konuşmalar dokunuşla geçti", _lines)
	for e: String in ["shard_pull", "ara:fin02b_shard_pull", "portal"]:
		check(String(_music.get(e, "")) == "file:core", "%s Çekirdek müziğiyle" % e, _music.get(e))
	for e: String in ["ara:" + cs06, "title_card", "credits"]:
		check(String(_music.get(e, "")) == "file:finale", "%s final müziğiyle" % e, _music.get(e))
	check(_longest_open_ms <= 200, "final boyunca oyuncuya boşta girdi verilmedi (ms)", "%d · %d/%d kare" % [_longest_open_ms, _open_frames, _frames])

	## Başlığa dönüldü: yeni sahne kuruldu, hiçbir kilit takılı değil.
	await create_timer(1.5).timeout
	check(is_instance_valid(current_scene) and current_scene != old_scene, "başlık sahnesi yeniden kuruldu")
	check(not gate.is_cutscene() and not gate.is_ending() and not FS.is_running and not Overlay.is_playing(), "kilit takılı değil", gate.current_layer())
	gate.set_title(false)
	dm.clear()
	gate.set_story(false)
	await process_frame
	check(not gate.blocks_movement(), "başlıktan sonra oyuncu hareket edebilir", gate.current_layer())
	Overlay.debug_force_play = false
	sm.delete_all_save_files()
	print("PLAY DONE passes=", passes, " failures=", failures)
	quit(1 if failures else 0)


## Oyuncu gibi dokunur: konuşmada ve ara sahnede ekrana basar, başka yerde yalnız izler.
func _drive(begun: int) -> void:
	var next_tap := 0
	var open_since := -1
	var stage_count := 0
	while Time.get_ticks_msec() - begun < LIMIT_MS:
		var now := Time.get_ticks_msec()
		var stages: Array = FS.last_run.get("stages", []) if FS.is_running or stage_count > 0 else []
		while stage_count < stages.size():
			_note(String(stages[stage_count]))
			stage_count += 1
		if bool(FS.last_run.get("title_requested", false)) and stage_count > 0:
			return
		var o: CanvasLayer = Overlay.get_active_overlay()
		if o != null:
			_note("ara:" + String(o._cutscene_id))
		## Örtü siyahken ağır çekim denenmez; yalnız kart ve jenerik hızlanır.
		if stage_count > 0 and String(stages.back()) in FAST_STAGES:
			Engine.time_scale = FAST_SCALE
		if stage_count > 0 and FS.is_running:
			_frames += 1
			if not dm.is_open and not gate.blocks_movement():
				_open_frames += 1
				if open_since < 0:
					open_since = now
				_longest_open_ms = maxi(_longest_open_ms, now - open_since)
			else:
				open_since = -1
		if now >= next_tap and (dm.is_open or (o != null and o._phase == Overlay.Phase.PLAYING and not o._closing)):
			_touch()
			next_tap = now + TAP_EVERY_MS
		await process_frame
	check(false, "final süre sınırında bitmedi", _events)
