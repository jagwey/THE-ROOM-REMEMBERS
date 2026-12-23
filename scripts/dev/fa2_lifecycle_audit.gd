extends SceneTree
## export PATH="$HOME/.local/bin:$PATH"; TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/fa2_lifecycle_audit.gd
## Aynı sahnede ileri/geri yükleme ve kayıtlı/kayıtsız ana sahne açılışları.

class ErrorLog extends Logger:
	var errors := 0

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String, _editor_notify: bool, error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING:
			errors += 1


var failures := 0
var loads := 0
var log_errors := ErrorLog.new()
var sm: Node
var gs: Node
var pm: Node
var rm: Node


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "")
	OS.set_environment("TORIMON_SMOKE", "")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.add_logger(log_errors)
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("FA2 ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _boot() -> void:
	change_scene_to_file("res://scenes/main/main.tscn")
	await scene_changed
	await create_timer(0.35).timeout
	root.get_node("DialogueManager").clear()


func _room(id: StringName) -> Node:
	return rm._rooms[id]["root"]


func _run() -> void:
	sm = root.get_node("SaveManager")
	gs = root.get_node("GameState")
	pm = root.get_node("PuzzleManager")
	rm = root.get_node("RoomManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("FA2 SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	sm.delete_all_save_files()
	sm.game_loaded.connect(func(): loads += 1)
	var curse := root.get_node("CurseManager")
	var souls := root.get_node("SoulManager")
	var dm := root.get_node("DialogueManager")
	var echo := root.get_node("EchoManager")
	var corpses := root.get_node("CorpseManager")
	gs.set_world_flag(&"dirty", true)
	pm.mark_solved(&"dirty_puzzle")
	var clean: Dictionary = sm._deserialize_world({"flags": {"new": true}, "puzzles": {"saved": true}})
	check(clean.flags.has("new") and clean.puzzles.has("saved") and not clean.flags.has("dirty") and not clean.puzzles.has("dirty_puzzle"), "world uses clean defaults")
	gs.world_memory_state.corpses.append({"id": "test"})
	gs.player_progress_knowledge["dirty"] = true
	gs.set_story_flag(&"first_warning_heard")
	pm.set_live(&"dirty_live", true)
	souls.collect("library_hall/crawler")
	curse.set_curse(75.0)
	echo.play_echo(&"awakening_rift_echo")
	check(sm.save_game(), "resume-only setup")
	sm.request_resume_save()
	sm.discard_resume()
	await process_frame
	check(not sm.has_save() and not gs.player_progress_knowledge.has("dirty") and not gs.has_story_flag(&"first_warning_heard"), "discard cancels pending writes and progress")
	check(not pm.is_live(&"dirty_live") and pm.solved.is_empty() and not gs.get_world_flag(&"dirty", false), "no live or permanent puzzles after discard")
	check(corpses.get_corpses().is_empty() and souls.collected_count() == 0 and echo.active_echo == &"" and not dm.is_open and curse.curse == 0.0 and not curse.visible_meter, "runtime managers reset")
	pm.mark_solved(&"second_dirty")
	sm.reset_all_runtime_state()
	check(pm.solved.is_empty() and gs.world_memory_state.puzzles.is_empty(), "explicit runtime reset")

	## Disksiz QA ön yüklemesi korunur.
	gs.player_progress_knowledge.awakening_mystery_seen = true
	pm.mark_solved(&"awakening_weight")
	pm.mark_solved(&"awakening_corpse_plate")
	var before := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	await _boot()
	check(loads == 0 and not current_scene._continued and pm.is_solved(&"awakening_weight") and gs.player_progress_knowledge.awakening_mystery_seen, "no-save boot preserves seeded state")
	check(sm.commit_save(&"audit"), "base commit")
	gs.player_progress_knowledge.vigil_talk_done = true
	gs.player_progress_knowledge.wall_chase_deaths = 3
	pm.mark_solved(&"library_hall_shelves")
	pm.mark_solved(&"mirrors_1927_walk")
	pm.mark_solved(&"soul_seal_forbidden")
	gs.set_world_flag(&"decay_vine_open", true)
	curse.restore_curse(75.0)
	check(sm.save_game(), "advanced resume")
	sm.reset_all_runtime_state()
	await _boot()
	var gate := _room(&"awakening").get_node("Interactive/DoorGate")
	check(loads == 1 and current_scene._continued and not gate.visible and gate.collision_layer == 0, "open gate loaded once before ready")
	var delta := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) - before
	check(delta == 0 and log_errors.errors == 0, "gate boots errors=%d orphans_delta=%d" % [log_errors.errors, delta])
	## Paket B: library_upper_stacks (ShelfBridge) emekli; raf sırası library_hall HallShrine'da (köprüsüz).
	var shelf := _room(&"library_hall").get_node("Interactive/HallShrine")
	var vigil := _room(&"awakening_vigil").get_node("VigilShades")
	var wall := _room(&"decay_shilda_wall").get_node("Interactive/CrackedWall")
	var brick := _room(&"mirrors_1927").get_node("Interactive/DateBrick")
	var seal := _room(&"library_forbidden_wing").get_node("Interactive/ProtocolSeal")
	var vines := _room(&"decay_vines").get_node("Interactive/ShortcutBlock")
	var vfx := get_first_node_in_group("curse_vfx")
	check(pm.is_solved(&"library_hall_shelves") and not shelf.has_node("ShelfBridge") and wall.max_hits == 1 and brick.visible, "continued boot restores shelf, mercy and date")
	check(vfx._shown == 75.0 and vfx._vig_smooth == vfx._band_intensity(75.0) and vfx.seal.visible, "continued boot shows full curse intensity")
	check(not seal._vis.visible and seal._shape.disabled and not vines.visible and vines.shape.disabled, "saved seal and vine gate open silently")
	## Aynı oda düğümleri bellekte kalırken önce eski, sonra yeni kaydı aç.
	var advanced: Dictionary = sm._read_save(sm.resume_path())
	check(sm.load_committed(false), "rewind to base")
	await process_frame
	check(seal._vis.visible and not seal._shape.disabled and vines.visible and not vines.shape.disabled, "rewind closes seal and vine gate")
	check(seal.collision_layer == 0 and vines.collision_layer == 0 and seal.get_meta("room_saved_layer") == 33 and vines.get_meta("room_saved_layer") == 33, "closed barriers remain suspended while outside their rooms")
	check(vfx._shown == 0.0 and vfx._vig_smooth == 0.0 and not vfx.seal.visible, "rewind removes curse effects")
	check(not pm.is_solved(&"library_hall_shelves") and wall.max_hits == 2 and not brick.visible and not vigil.get_child(0)._running, "rewind clears solved visuals and mercy")
	gs.set_world_flag(&"dirty", true)
	pm.mark_solved(&"dirty_puzzle")
	check(sm._write_atomic(sm.resume_path(), advanced) and sm.load_game(false), "reload advanced state in place")
	check(not gs.get_world_flag(&"dirty", false) and not pm.is_solved(&"dirty_puzzle"), "no leaked RAM state")
	rm.sync_all_rooms()
	check(pm.is_solved(&"library_hall_shelves") and shelf.find_children("*", "StaticBody2D", false, false).is_empty(), "hall shelves solved, no leftover ShelfBridge")
	check(vigil.get_child_count() == 3 and vigil.get_child(0)._running and not pm.is_solved(&"awakening_vigil_trace"), "unfinished vigil starts exactly once")
	check(wall.max_hits == 1 and brick.visible, "loaded mercy and DateBrick")
	check(curse.curse == 75.0 and curse.band == curse.Band.DANGER and vfx._shown == 75.0, "curse manager and VFX synchronized")
	rm.enter_room(&"library_hall")
	check(rm.get_active_room_id() == &"library_hall" and pm.is_solved(&"library_hall_shelves"), "hall shelves stay solved on room entry")
	var cam := get_first_node_in_group("follow_camera")
	cam.focus_pulse(Vector2(240, 288), 5.0)
	var marker: Node = cam._focus
	rm.enter_room(&"awakening")
	check(marker != null and marker.is_queued_for_deletion() and cam._focus == null, "transition clears focus pulse")
	await process_frame
	check(sm.load_committed(false), "second rewind")
	pm.mark_solved(&"mirrors_1927_walk")
	check(brick.visible, "DateBrick live unlock")
	rm.enter_room(&"decay_shilda_wall")
	gs.player_progress_knowledge.wall_chase_deaths = 2
	_room(&"decay_shilda_wall").get_node("Interactive/Encounter")._running = true ## yalnız kovalamaca ölümü sayılır
	root.get_node("DeathManager").death_started.emit(&"audit")
	await process_frame
	check(wall.max_hits == 1 and not wall.is_broken(), "live third chase death enables mercy")
	wall.receive_keeper_charge(null)
	check(wall.is_broken() and pm.is_solved(&"decay_shilda_wall_broken"), "one charge unlocks both exits")
	dm.clear()
	rm.enter_room(&"awakening")
	await process_frame
	await _check_interactions()
	await root.get_node("DeathManager").request_death(&"audit")
	await process_frame
	var reborn: Dictionary = sm._read_save(sm.resume_path())
	check(curse.curse == 0.0 and reborn.curse == 0.0 and reborn.character_current_life_knowledge.curse == 0.0, "rebirth persists zero curse")
	check(log_errors.errors == 0, "engine errors=%d" % log_errors.errors)
	OS.remove_logger(log_errors)
	sm.delete_all_save_files()
	print("FA2_LIFECYCLE FAILURES=", failures)
	quit(1 if failures else 0)


func _check_interactions() -> void:
	var player := current_scene.get_node("Player")
	_room(&"awakening_balcony").get_node("Interactive/CrossedZone")._on_body_entered(player)
	await process_frame
	check(sm._read_save(sm.resume_path()).world_memory_state.puzzles.get("awakening_balcony_crossed", false), "crossing saved")
	_room(&"mirrors_reverse").get_node("Interactive/CrossedMarker")._on_body(player)
	await process_frame
	check(sm._read_save(sm.resume_path()).world_memory_state.puzzles.get("mirrors_reverse", false), "reach marker extra puzzle saved")
	var dm := root.get_node("DialogueManager")
	dm.clear()
	_room(&"mirrors_shrine").get_node("Interactive/ShrineEcho").on_interact(player)
	for i in 32:
		if not dm.is_open:
			break
		dm.advance()
	await process_frame
	check(sm._read_save(sm.resume_path()).player_progress_knowledge.get("npc_talk_echo_shrine", 0) == 1, "completed NPC counter saved")
	root.get_node("CurseManager").restore_curse(40.0)
	var spark: Node = load("res://scripts/world/soul_spark.gd").spawn_at(current_scene, Vector2(900, 100), "library_hall/crawler")
	spark.claim()
	await process_frame
	var data: Dictionary = sm._read_save(sm.resume_path())
	check("library_hall/crawler" in data.world_memory_state.souls.collected and data.curse == 30.0, "soul collection and reduced curse saved")
