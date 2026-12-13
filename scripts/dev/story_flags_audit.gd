extends SceneTree
## Hikâye bayrakları + kayıt v6 denetimi: set/has, kaydet-yükle turu, v5 göçü, yeni oyun temizliği.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/story_flags_audit.gd
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("FLAGS ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _run() -> void:
	var sm := root.get_node("SaveManager")
	var gs := root.get_node("GameState")
	var path := String(sm.SAVE_PATH)
	if not ("qa/" in path):
		print("FLAGS SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	check(int(sm.SAVE_VERSION) == 6, "SAVE_VERSION == 6")
	check(gs.STORY_FLAGS.size() == 14, "14 known story flags")

	## API
	gs.clear_story_flags()
	check(not gs.has_story_flag(&"intro_completed"), "unset flag is false")
	var seen: Array = []
	gs.story_flag_changed.connect(func(id: StringName, v: bool) -> void: seen.append([id, v]))
	gs.set_story_flag(&"intro_completed")
	gs.set_story_flag(&"intro_completed")
	check(gs.has_story_flag(&"intro_completed"), "set_story_flag stores true")
	check(seen.size() == 1 and seen[0][0] == &"intro_completed" and seen[0][1] == true, "signal fires once on change")
	gs.set_story_flag(&"x_revealed", false)
	check(not gs.has_story_flag(&"x_revealed"), "explicit false stored")
	gs.set_story_flag(&"made_up_flag")
	check(gs.has_story_flag(&"made_up_flag"), "unknown id still stored (warning only)")
	gs.story_flags = {&"first_shadow_seen": true, &"x_revealed": false}
	seen.clear()
	gs.clear_story_flags()
	check(gs.story_flags.is_empty(), "clear_story_flags empties")
	check(seen.size() == 1 and seen[0][0] == &"first_shadow_seen" and seen[0][1] == false, "clear_story_flags emits story_flag_changed(false) once per set (true) flag")

	## Kaydet-yükle turu
	gs.set_story_flag(&"first_warning_heard")
	gs.set_story_flag(&"core_access_granted")
	check(sm.commit_save(&"test"), "commit_save ok")
	var raw: Variant = sm._read_save(path)
	var sf: Variant = (raw as Dictionary).get("story_flags", null)
	check(sf is Dictionary and (sf as Dictionary).has("first_warning_heard"), "save JSON has String-keyed story_flags")
	gs.clear_story_flags()
	check(sm.load_committed(false), "load_committed ok")
	check(gs.has_story_flag(&"first_warning_heard") and gs.has_story_flag(&"core_access_granted"), "flags survive roundtrip")
	check(not gs.has_story_flag(&"game_completed"), "unset flag stays unset after roundtrip")
	check(gs.story_flags.has(&"first_warning_heard") and gs.story_flags.keys()[0] is StringName, "loaded keys are StringName")

	## v5 göçü: story_flags yok, durumdan türetilir
	var v5 := {
		"version": 5,
		"player_progress_knowledge": {
			"deaths": 2, "shilda_named": true, "rooms_visited": ["awakening", "core_threshold"],
			"first_corpse_line_seen": true, "lore_seen": ["crypt_ledger"],
		},
		"world_memory_state": {"puzzles": {"awakening_weight": true, "experiment_authority": true}},
		"character_current_life_knowledge": {},
		"hearts": 3,
	}
	_write(path, JSON.stringify(v5))
	gs.clear_story_flags()
	check(sm.load_committed(false), "v5 save loads via load_committed without error")
	for id in [&"shilda_name_known", &"first_death_completed", &"core_access_granted", &"intro_completed", &"first_corpse_discovered", &"dimension_origin_discovered", &"shilda_past_discovered"]:
		check(gs.has_story_flag(id), "v5 migration derives %s" % String(id))
	check(not gs.has_story_flag(&"game_completed") and not gs.has_story_flag(&"final_seal_broken"), "v5 migration leaves underivable flags unset")
	check(gs.player_progress_knowledge.has("deaths") and gs.world_memory_state.has("flags") and gs.world_memory_state.has("traces"), "v5 migration keeps safe defaults")

	## Negatif: crypt_ledger tek başına shilda_past_discovered türetmez (itiraf experiment_authority'de)
	var v5_ledger_only := {
		"version": 5,
		"player_progress_knowledge": {"deaths": 0, "rooms_visited": ["awakening"], "lore_seen": ["crypt_ledger"]},
		"world_memory_state": {"puzzles": {"awakening_weight": true}},
		"character_current_life_knowledge": {},
		"hearts": 3,
	}
	_write(path, JSON.stringify(v5_ledger_only))
	gs.world_memory_state = sm._new_world.duplicate(true)
	gs.clear_story_flags()
	check(sm.load_committed(false), "v5 ledger-only save loads")
	check(gs.has_story_flag(&"dimension_origin_discovered"), "ledger-only v5 derives dimension_origin_discovered")
	check(not gs.has_story_flag(&"shilda_past_discovered"), "crypt_ledger alone does not derive shilda_past_discovered")

	## Eski kayıt: intro_completed var ama yeni bayraklar yok -> oynanmış kayıt mantıklı yüklenir
	var old_mid := {
		"version": 5,
		"player_progress_knowledge": {"deaths": 0, "rooms_visited": ["awakening", "awakening_passage", "balcony"], "awakening_mystery_seen": true},
		"world_memory_state": {},
		"character_current_life_knowledge": {},
		"hearts": 3,
	}
	_write(path, JSON.stringify(old_mid))
	gs.world_memory_state = sm._new_world.duplicate(true)
	gs.clear_story_flags()
	check(sm.load_committed(false), "old past-passage save loads")
	check(gs.has_story_flag(&"intro_completed") and gs.has_story_flag(&"first_shadow_seen") and gs.has_story_flag(&"first_warning_heard"), "old past-passage save derives intro/shadow/warning flags")
	check(not gs.has_story_flag(&"shilda_name_known") and not gs.is_shilda_named(), "old save without naming stays ??? ")
	var old_start := {"version": 5, "player_progress_knowledge": {"rooms_visited": ["awakening"]}, "hearts": 3}
	_write(path, JSON.stringify(old_start))
	gs.world_memory_state = sm._new_world.duplicate(true)
	gs.clear_story_flags()
	check(sm.load_committed(false), "old awakening-only save loads")
	check(not gs.has_story_flag(&"intro_completed"), "awakening-only old save: intro not derived")

	## Bare v5 (sources absent) -> nothing derived, no error
	_write(path, JSON.stringify({"version": 4, "player_progress_knowledge": {}, "hearts": 3}))
	gs.world_memory_state = sm._new_world.duplicate(true)
	gs.set_story_flag(&"x_revealed")
	check(sm.load_committed(false), "bare v4 save loads")
	check(gs.story_flags.is_empty(), "bare old save yields no flags ")

	## Yeni oyun temizler
	gs.set_story_flag(&"game_completed")
	sm.start_new_game()
	check(gs.story_flags.is_empty(), "start_new_game clears story flags")

	_check_flag_wiring()

	for f in [path, path + ".bak", path + ".prev", path + ".tmp", sm.resume_path()]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("FLAGS failures=", failures)
	quit(failures)


func _collect_files(dir: String, ext: String, out: Array[String]) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() == ext:
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		if d.begins_with(".") or d == "dev":
			continue
		_collect_files(dir.path_join(d), ext, out)


## §5.5: tek yazicilar (shilda_past_discovered, game_completed), okuyucular, keeper core bolge kilidi.
func _check_flag_wiring() -> void:
	var files: Array[String] = []
	_collect_files("res://scripts", "gd", files)
	_collect_files("res://scenes", "tscn", files)
	var past_writers: Array[String] = []
	var comp_writers: Array[String] = []
	var past_re := RegEx.create_from_string(r'\b(?:set_story_flag|_flag)\(\s*&"shilda_past_discovered"|story_flag_ids\s*=\s*PackedStringArray\([^)]*shilda_past_discovered')
	var comp_re := RegEx.create_from_string(r'\b(?:set_story_flag|_flag)\(\s*&"game_completed"|story_flag_ids\s*=\s*PackedStringArray\([^)]*game_completed')
	for p in files:
		if p == "res://scripts/autoload/save_manager.gd":
			continue
		var src := FileAccess.get_file_as_string(p)
		if past_re.search(src) != null:
			past_writers.append(p)
		if comp_re.search(src) != null:
			comp_writers.append(p)
	check(past_writers == ["res://scripts/story/story_beat.gd"], "shilda_past_discovered set only in story_beat.gd (%s)" % str(past_writers))
	var sb_src := FileAccess.get_file_as_string("res://scripts/story/story_beat.gd")
	var auth_i := sb_src.find("func _experiment_authority")
	var auth_end := sb_src.find("\nfunc ", auth_i + 10)
	var auth_body := sb_src.substr(auth_i, (auth_end if auth_end != -1 else sb_src.length()) - auth_i) if auth_i >= 0 else ""
	check(auth_body.contains('set_story_flag(&"shilda_past_discovered")'), "shilda_past_discovered set inside _experiment_authority")
	check(comp_writers == ["res://scripts/story/final_sequence.gd"], "game_completed set only in final_sequence.gd (%s)" % str(comp_writers))
	var sroom_src := FileAccess.get_file_as_string("res://scripts/world/s_room_shrine.gd")
	check(sroom_src.contains('has_story_flag(&"game_completed")'), "s_room_shrine.gd reads game_completed")
	var obj_src := FileAccess.get_file_as_string("res://scripts/story/campaign_objectives.gd")
	var sroom_obj_ok := obj_src.find('"awakening_s_room":') >= 0 and obj_src.find('has_story_flag(&"game_completed")', obj_src.find('"awakening_s_room":')) >= 0
	var core_obj_ok := obj_src.find('"core":') >= 0 and obj_src.find('has_story_flag(&"game_completed")', obj_src.find('"core":')) >= 0
	check(sroom_obj_ok and core_obj_ok, "CampaignObjectives reads game_completed for s_room and core")
	var kc_src := FileAccess.get_file_as_string("res://scripts/keeper/keeper_controller.gd")
	var trust_i := kc_src.find("Bana… güvenebilir misin?")
	var trust_ctx := kc_src.substr(maxi(0, trust_i - 320), 340) if trust_i >= 0 else ""
	check(trust_i >= 0 and trust_ctx.contains('begins_with("core")'), "keeper_controller trust offer gated to core region")
