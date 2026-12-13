extends SceneTree
## Kayıt sağlamlığı (BUG-011/012/030): yanlış tipli alanlar çökmeden güvenli varsayılana düşer,
## bozuk JSON yedeğe düşer, başarısız yazma eski iyi kaydı bozmaz, yeni oyun eski kaydı commit başarısızken silmez.
## Çalıştır (izole kopya + TORIMON_TEST=1): docs/gelistirme/Run-Audit.ps1
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("ROBUSTNESS ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return f.get_as_text() if f != null else ""


func _reset_state(gs: Node, sm: Node) -> void:
	gs.player_progress_knowledge = sm._new_progress.duplicate(true)
	gs.world_memory_state = sm._new_world.duplicate(true)
	gs.character_current_life_knowledge = sm._new_life.duplicate(true)
	gs.clear_story_flags()
	gs.hearts = gs.max_hearts


func _run() -> void:
	var sm := root.get_node("SaveManager")
	var gs := root.get_node("GameState")
	var path := String(sm.SAVE_PATH)
	if not ("qa/" in path):
		print("ROBUSTNESS SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	sm.delete_all_save_files()
	var rpath: String = sm.resume_path()

	## (a1) Her alan yanlış tipte: çökme yok, güvenli varsayılan.
	_reset_state(gs, sm)
	_write(path, JSON.stringify({
		"version": 6,
		"save_serial": [5],
		"player_progress_knowledge": "bozuk",
		"world_memory_state": {
			"corpses": "x", "traces": 5, "echo_sites": {"a": 1}, "forbidden_touched": 7,
			"flowers_left": [1], "flags": "bad", "puzzles": [1],
		},
		"character_current_life_knowledge": {
			"interacted": "x", "dialogue_flags": [1], "checkpoint": {"x": [1], "y": "abc"},
			"curse": [1], "curse_visible": "x",
		},
		"story_flags": [1],
		"discovered_seals": "x",
		"possession_count": [1],
		"hearts": {"a": 1},
		"curse": [1],
	}))
	gs.session_loaded_from_save = false
	var ok: Variant = sm.load_committed(false)
	check(ok == true and gs.session_loaded_from_save, "a1: wrong-typed fields -> load completes (returns true, state applied)")
	var pk: Variant = gs.player_progress_knowledge
	check(typeof(pk) == TYPE_DICTIONARY and typeof(pk.get("rooms_visited")) == TYPE_ARRAY and int(pk.get("deaths", -1)) == 0, "a1: progress string -> default dictionary (rooms_visited array, deaths 0)")
	var w: Dictionary = gs.world_memory_state
	check(typeof(w.get("corpses")) == TYPE_ARRAY and typeof(w.get("traces")) == TYPE_ARRAY and typeof(w.get("echo_sites")) == TYPE_ARRAY, "a1: corpses/traces/echo_sites -> arrays")
	check(typeof(w.get("forbidden_touched")) == TYPE_ARRAY, "a1: forbidden_touched -> array")
	check(typeof(w.get("flowers_left")) == TYPE_INT, "a1: flowers_left -> int")
	check(typeof(w.get("flags")) == TYPE_DICTIONARY and typeof(w.get("puzzles")) == TYPE_DICTIONARY, "a1: flags/puzzles -> dictionaries")
	var life: Dictionary = gs.character_current_life_knowledge
	check(typeof(life.get("interacted")) == TYPE_ARRAY and typeof(life.get("dialogue_flags")) == TYPE_DICTIONARY, "a1: interacted array, dialogue_flags dictionary")
	check(life.get("checkpoint") is Vector2, "a1: checkpoint -> Vector2")
	check(gs.hearts >= 1 and gs.hearts <= gs.max_hearts, "a1: hearts clamped")
	check(sm.save_game() and sm._read_save(rpath) != null, "a1: save after bad load round-trips")

	## (a2) Ceset listesinde bozuk öğeler: yalnız sözlükler kalır.
	_reset_state(gs, sm)
	var good_corpse := {"id": "c1", "room": "awakening", "position": {"x": 10, "y": 20}}
	_write(path, JSON.stringify({
		"version": 6,
		"player_progress_knowledge": {"deaths": 2},
		"world_memory_state": {"corpses": [good_corpse, "junk", 5, null], "forbidden_touched": ["a"], "flowers_left": 3},
	}))
	ok = sm.load_committed(false)
	var corpses: Variant = gs.world_memory_state.get("corpses")
	var all_dicts: bool = corpses is Array
	if corpses is Array:
		for c in corpses:
			all_dicts = all_dicts and c is Dictionary
	check(ok == true and all_dicts and (corpses as Array).size() == 1, "a2: non-dictionary corpse entries dropped, good one kept")

	## (a3) Doğru tipler aynen korunur (geriye dönük uyumluluk).
	check(int(gs.player_progress_knowledge.get("deaths", -1)) == 2 and int(gs.world_memory_state.get("flowers_left", -1)) == 3, "a3: valid values preserved")
	check((gs.world_memory_state.get("forbidden_touched") as Array) == ["a"], "a3: valid forbidden_touched preserved")
	check(gs.player_progress_knowledge.has("rooms_visited") and gs.player_progress_knowledge.has("memory_codes"), "a3: missing progress keys filled with defaults")

	## (a4) Bozuk save_serial ana dosyada yükleme/serial okumayı çökertmez.
	var s1: Variant = sm._serial_of({"save_serial": [1, 2]})
	var s2: Variant = sm._serial_of({"save_serial": "7"})
	check(typeof(s1) == TYPE_INT and s1 == 0 and typeof(s2) == TYPE_INT and s2 == 7, "a4: _serial_of tolerant of wrong-typed save_serial")

	## (b) Bozuk JSON -> mevcut yedek/varsayılan davranışı.
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	gs.player_progress_knowledge["deaths"] = 3
	sm.commit_save(&"b1")
	gs.player_progress_knowledge["deaths"] = 4
	sm.commit_save(&"b2")
	_write(path, "{\"player_progress_kno")
	check(sm.load_committed(false) and int(gs.player_progress_knowledge["deaths"]) == 3, "b1: truncated JSON -> .prev")
	_write(path, "[1,2,3]")
	check(sm._read_save(path) == null, "b2: valid JSON, wrong root type -> rejected")
	_write(path, "garbage")
	_write(path + ".prev", "garbage")
	_write(path + ".bak", "garbage")
	check(not sm.load_committed(false), "b3: everything corrupt -> false, no crash")
	_reset_state(gs, sm)
	check(int(gs.player_progress_knowledge.get("deaths", -1)) == 0, "b3: state stays default")

	## (c1) Geçici dosya yolu yazılamıyor (dizin): false döner, eski iyi kayıt bozulmaz.
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	gs.player_progress_knowledge["deaths"] = 8
	check(sm.commit_save(&"c0"), "c1: baseline commit ok")
	var before := _text(path)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path + ".tmp"))
	gs.player_progress_knowledge["deaths"] = 9
	check(sm.commit_save(&"c1") == false, "c1: unwritable temp path -> false")
	check(_text(path) == before and sm._read_save(path) != null, "c1: old good save untouched")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".tmp"))

	## (c2) Yazılamayan hedef klasör: false.
	var bad_dir := "user://qa/yok_dizin_%d/torimon.json" % Time.get_ticks_msec()
	check(sm._write_atomic(bad_dir, {"player_progress_knowledge": {}}) == false, "c2: missing directory -> false")

	## (c3) Test kancası: yazma hatası eski kaydı bozmaz.
	sm.force_fail_for_test = true
	check(sm.commit_save(&"c3") == false and _text(path) == before, "c3: forced failure -> false, old save intact")
	sm.force_fail_for_test = false

	## (c4) Başarılı yazma sonrası artık dosya yok ve yeni veri okunur.
	gs.player_progress_knowledge["deaths"] = 10
	check(sm.commit_save(&"c4") and int(sm._read_save(path)["player_progress_knowledge"]["deaths"]) == 10, "c4: success writes new data")
	check(not FileAccess.file_exists(path + ".tmp"), "c4: no leftover .tmp")

	## (d) Yeni oyun: commit başarısızsa eski committed kayıt silinmez (BUG-030).
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	gs.player_progress_knowledge["deaths"] = 3
	check(sm.commit_save(&"d0"), "d: old game committed")
	var old_text := _text(path)
	sm.force_fail_for_test = true
	sm.start_new_game()
	sm.force_fail_for_test = false
	check(FileAccess.file_exists(path) and _text(path) == old_text, "d1: failed commit in start_new_game keeps old committed save")
	check(sm._read_save(path) != null and int(sm._read_save(path)["player_progress_knowledge"]["deaths"]) == 3, "d1: old save still readable (deaths 3)")
	## (d1b) P1-2: başarısız yeni oyun devam dosyasını ve canlı durumu silmez; Devam Et aynı ilerlemeyi açar.
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	gs.player_progress_knowledge["deaths"] = 3
	check(sm.commit_save(&"d1b"), "d1b: committed written")
	gs.player_progress_knowledge["qa_marker"] = "resume_marker"
	check(sm.save_game(), "d1b: resume written (higher serial)")
	var resume_text := _text(rpath)
	sm.force_fail_for_test = true
	var ng_ok: bool = sm.start_new_game()
	sm.force_fail_for_test = false
	check(not ng_ok, "d1b: start_new_game returns false on write failure")
	check(FileAccess.file_exists(rpath) and _text(rpath) == resume_text, "d1b: resume file kept after failed new game")
	check(gs.player_progress_knowledge.get("qa_marker", "") == "resume_marker" and int(gs.player_progress_knowledge.get("deaths", 0)) == 3, "d1b: live state not wiped after failed new game")
	_reset_state(gs, sm)
	check(sm.load_game(false) and gs.player_progress_knowledge.get("qa_marker", "") == "resume_marker", "d1b: Continue restores the resume marker")

	## (d2) Başarılı yeni oyun: yeni kayıt yazılır, eski oyunun .prev/.bak kopyası kalmaz.
	_reset_state(gs, sm)
	gs.player_progress_knowledge["deaths"] = 3
	check(sm.commit_save(&"d2"), "d2: old game committed again")
	sm.start_new_game()
	var fresh: Variant = sm._read_save(path)
	check(fresh != null and int(fresh["player_progress_knowledge"]["deaths"]) == 0, "d2: new game save written with deaths 0")
	check(not FileAccess.file_exists(path + ".prev") and not FileAccess.file_exists(path + ".bak"), "d2: old game backups removed after successful new game")

	## (e) BUG-031: yetenek/mühür parçası commit_save ile kalıcı; Ana Menüye Dön (discard_resume) sonrası Devam Et korur.
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	gs.player_progress_knowledge["qa_ability"] = true
	sm.save_game()
	check(sm.commit_save(&"ability_pickup"), "e1: ability pickup commit written")
	sm.discard_resume()
	_reset_state(gs, sm)
	check(sm.load_game(false) and gs.player_progress_knowledge.get("qa_ability", false) == true, "e1: ability survives discard_resume + Continue")

	## (f) BUG-032: committed bozuksa _reload_committed resume kaydina duser (cokme yok, warning).
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	gs.character_current_life_knowledge["checkpoint_room"] = "awakening_vigil"
	check(sm.save_game(), "f: resume written")
	_write(path, "garbage")
	_write(path + ".prev", "garbage")
	_write(path + ".bak", "garbage")
	check(sm._read_save(path) == null and sm._read_with_fallback(rpath) is Dictionary, "f1: committed unreadable, resume valid")
	var cm := root.get_node("CurseManager")
	cm._reload_committed()
	check(String(gs.character_current_life_knowledge.get("checkpoint_room", "")) == "awakening_vigil", "f2: _reload_committed fell back to resume checkpoint (no crash)")
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	cm._reload_committed()
	check(true, "f3: _reload_committed with no saves does not crash")

	## (g) P1-1: has_save ile load_game aynı seçiciyi kullanır (ana dosya yok/bozuk, yedekler sağlam).
	var good_marker := func(m: String) -> String:
		_reset_state(gs, sm)
		gs.player_progress_knowledge["qa_marker"] = m
		return JSON.stringify(sm._build_data())
	for case in [[path + ".bak", "g1 committed .bak only"], [path + ".prev", "g2 committed .prev only"],
			[rpath + ".bak", "g3 resume .bak only"]]:
		sm.delete_all_save_files()
		_write(case[0], good_marker.call(case[1]))
		_reset_state(gs, sm)
		var hs: bool = sm.has_save()
		var lg: bool = sm.load_game(false)
		check(hs and lg and gs.player_progress_knowledge.get("qa_marker", "") == case[1], "g: %s → has_save=%s load_game=%s" % [case[1], hs, lg])
	sm.delete_all_save_files()
	for p2 in [path, path + ".bak", path + ".prev", rpath, rpath + ".bak", rpath + ".prev"]:
		_write(p2, "garbage{")
	check(not sm.has_save() and not sm.load_game(false), "g4: all files unreadable → has_save false, load_game false")
	sm.delete_all_save_files()
	_write(path, "garbage{")
	check(not sm.has_save(), "g5: only an unreadable main file → no Continue")

	## (h) P1-3: başarısız otomatik kayıt bekleyen kayıt olarak kalır, debounce ilerlemez, sonunda uyarır.
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	var mim := root.get_node("MobileInputManager")
	var scene_node := Node.new()
	root.add_child(scene_node)
	current_scene = scene_node
	mim.force_mobile_for_test = true
	mim.retry_interval_for_test = 0.01
	mim.cancel_pending_autosave()
	mim._last_save_ms = -100000
	var failed_signals := [0]
	mim.autosave_failed.connect(func() -> void: failed_signals[0] += 1)
	sm.force_fail_for_test = true
	var h_wrote: bool = mim._try_autosave(false)
	check(not h_wrote and mim.save_pending and mim._last_save_ms == -100000, "h1: failed autosave → pending, debounce not advanced")
	check(not FileAccess.file_exists(rpath), "h1: no resume file written")
	var waited := 0
	while mim._pending_retry_running and waited < 600:
		await process_frame
		waited += 1
	check(failed_signals[0] == 1 and mim.last_autosave_failed and not mim.save_pending, "h2: retries exhausted → autosave_failed notified")
	sm.force_fail_for_test = false
	mim._last_save_ms = -100000
	check(mim._try_autosave(false) and FileAccess.file_exists(rpath) and not mim.save_pending and not mim.last_autosave_failed, "h3: later success writes and clears failure")
	sm.force_fail_for_test = true
	mim._last_save_ms = -100000
	mim._try_autosave(false)
	mim.cancel_pending_autosave()
	sm.force_fail_for_test = false
	for _i in 20:
		await process_frame
	check(not mim.save_pending and failed_signals[0] == 1, "h4: cancel_pending_autosave stops retry loop silently")
	mim.force_mobile_for_test = false
	mim.retry_interval_for_test = 0.0
	current_scene = null
	scene_node.free()

	## (i) P1-4: final kaydı başarısızsa final_seen/başlık işaretlenmez; tekrar deneme yalnız kaydı yazar.
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	check(sm.commit_save(&"i0"), "i: pre-final committed")
	var fs_script: GDScript = load("res://scripts/story/final_sequence.gd")
	var cfg_path: String = fs_script._settings_path()
	var cfg := ConfigFile.new()
	var cfg_loaded := cfg.load(cfg_path) == OK
	var had_seen: Variant = cfg.get_value("progress", "final_seen", null) if cfg_loaded else null
	if cfg_loaded and cfg.has_section_key("progress", "final_seen"):
		cfg.erase_section_key("progress", "final_seen")
		cfg.save(cfg_path)
	var fseq: RefCounted = fs_script.new()
	fseq.fast = true
	fseq._tree = self
	fs_script.last_run = {"stages": [], "flag_order": [], "title_requested": false}
	sm.force_fail_for_test = true
	fseq._finish()
	sm.force_fail_for_test = false
	var disk_i: Variant = sm._read_save(path)
	var disk_flags: Dictionary = disk_i.get("story_flags", {}) if disk_i is Dictionary else {}
	check(gs.has_story_flag(&"game_completed") and not disk_flags.has("game_completed"), "i1: game_completed in memory, not on disk after failed final save")
	check(not fs_script.final_seen() and not fs_script.last_run["title_requested"] and fs_script.last_run.get("save_failed", false), "i1: final_seen/title not marked, save_failed set")
	check(fseq.retry_final_save(), "i2: retry_final_save succeeds")
	disk_i = sm._read_save(path)
	disk_flags = disk_i.get("story_flags", {}) if disk_i is Dictionary else {}
	check(disk_flags.has("game_completed") and fs_script.final_seen() and fs_script.last_run["title_requested"], "i2: final saved, final_seen + title after retry")
	check((fs_script.last_run["stages"] as Array).count("finish") == 1 and (fs_script.last_run["flag_order"] as Array).count("game_completed") == 1, "i2: finish stage/flag recorded once")
	cfg = ConfigFile.new()
	cfg.load(cfg_path)
	if had_seen == null:
		if cfg.has_section_key("progress", "final_seen"):
			cfg.erase_section_key("progress", "final_seen")
	else:
		cfg.set_value("progress", "final_seen", had_seen)
	cfg.save(cfg_path)
	fs_script.last_run = {}

	## (j) P1-5: bozuk bölge listeleri / koordinatlar çökme yaratmaz.
	var rm := root.get_node("RoomManager")
	var room_root := Node2D.new()
	root.add_child(room_root)
	rm.register_room(&"qaregion_room", room_root, Rect2(0, 0, 400, 320), {}, Vector2(77, 250))
	for bad in ["x", {"a": 1}, 5, [1, "awakening", {}]]:
		sm.delete_all_save_files()
		_reset_state(gs, sm)
		var dj: Dictionary = sm._build_data()
		dj["world_memory_state"]["regions_visited"] = bad
		dj["player_progress_knowledge"]["discovered_regions"] = bad
		_write(path, JSON.stringify(dj))
		check(sm.load_game(false), "j1: load with regions=%s" % str(bad))
		var rv: Variant = gs.world_memory_state.get("regions_visited")
		var dr: Variant = gs.player_progress_knowledge.get("discovered_regions")
		var all_str := rv is Array and dr is Array
		if all_str:
			for v in (rv as Array) + (dr as Array):
				all_str = all_str and v is String
		check(all_str, "j1: regions sanitized to String arrays (%s)" % str(bad))
		gs.world_memory_state["regions_visited"] = bad ## canlı durum yine de bozulsa
		gs.player_progress_knowledge["discovered_regions"] = bad
		rm.enter_room(&"qaregion_room", &"default", false)
		check((gs.world_memory_state["regions_visited"] as Array).has("qaregion"), "j2: enter_room survives corrupt live regions (%s)" % str(bad))
	gs.character_current_life_knowledge["resume"] = {"room": "qaregion_room", "x": {}, "y": "abc"}
	check(sm.take_resume_point(&"qaregion_room") == null, "j3: invalid resume coords → null (no crash)")
	gs.character_current_life_knowledge["resume"] = {"room": "qaregion_room", "x": 10, "y": 20.5}
	check(sm.take_resume_point(&"qaregion_room") == Vector2(10, 20.5), "j3: valid resume coords still work")
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	var dk: Dictionary = sm._build_data()
	dk["character_current_life_knowledge"]["checkpoint"] = {"x": {}, "y": [1]}
	dk["character_current_life_knowledge"]["checkpoint_room"] = "qaregion_room"
	_write(path, JSON.stringify(dk))
	cm._reload_committed()
	check(gs.character_current_life_knowledge.get("checkpoint") == Vector2(77, 250) and String(gs.character_current_life_knowledge.get("room")) == "qaregion_room", "j4: corrupt committed checkpoint → room default checkpoint")
	check(cm.curse == cm.POSSESSION_SAFE_CURSE and FileAccess.file_exists(rpath), "j4: safe curse restored and resume saved")
	rm.reset_registry()
	room_root.free()

	## (k) P2-1: .bak taşınamaz ve kopyalanamazsa hedef silinmez, yazım false döner.
	sm.delete_all_save_files()
	_reset_state(gs, sm)
	gs.player_progress_knowledge["deaths"] = 7
	check(sm.commit_save(&"k0"), "k: baseline committed")
	var k_text := _text(path)
	for d in [path + ".bak", path + ".prev"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d + "/block"))
	gs.player_progress_knowledge["deaths"] = 8
	check(not sm.commit_save(&"k1"), "k1: commit returns false when backup cannot be made")
	check(FileAccess.file_exists(path) and _text(path) == k_text and not FileAccess.file_exists(path + ".tmp"), "k1: target untouched, no .tmp left")
	for d in [path + ".bak", path + ".prev"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(d + "/block"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(d))

	sm.delete_all_save_files()
	print("ROBUSTNESS failures=", failures)
	quit(1 if failures else 0)
