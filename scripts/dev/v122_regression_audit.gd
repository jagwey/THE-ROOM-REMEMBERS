extends SceneTree
## v1.22.1 Regresyon Zırhı (7 Kapı + 0 ObjectDB/RID Leak):
## 1) test_quarantine_thorn_and_cloud: 3 ruh temiz + curse=50.0 + CloudThorn tek cesetle bulut geçişi + Cassette.
## 2) test_retired_16_committed_possession: 16 emekli oda disk JSON committed save + Lanet 100 _reload_committed(),
##    0 sınır dışı koordinat, 0 haksız ölüm, emekli ceset→iz (MAX_CORPSES=3), 0 s_diary çift sayım.
## 3) test_travel_and_uigate_reset_races: UiGate çoklu kaynak + reset_all_runtime_state(), fast_travel /
##    _run_door_travel ortasında new_game() / death_started → 0 oda kaçırma, 0 CallbackTweener hatası.
## 4) test_core_defense_and_final_teardown: CoreDefense dalga sonu → son dokunuş, iptal/ele geçirme koruması,
##    FinalSequence sahne teardown / abort_active() 0 crash + 0 leak, apart/together metinleri + Shilda ayrılışı.
## 5) test_ghost_ui_and_timeline_spoilers: Yeni oyunda Zaman Çizelgesi 0 spoiler, Mühür ?-?-? / Kayıtlar 0/8 yok,
##    memory_shrine preload 0, 31 oda tamamlanınca 6/6 bölge mührü + prep_status(weight=true, code=true),
##    D1b-03 8+ kilitli kapı odasında dolu ipucu.
## 6) test_audio_ghost_combat_and_quit_leak: Pasif oda SoulEnemy.is_engaged()==false, AudioManager.debug_force_enable()
##    + aktif _combat_player + shutdown_for_quit(), CinematicOverlay canlı örnekleme + grace(0.55) + SkipButton
##    grace engeli + dış queue_free() finished emit + mark_seen yalnız normal bitişte.
## 7) test_pit_death_zero_flush_errors: Çukur ölümü 0 fizik flushing hatası + ODA 01 CorpsePlate collision_mask & 2
##    onboarding + decay_weight canlı plaka 2. adım geçişi.
## Çalıştır:
##   TORIMON_TEST=1 TORIMON_FRESH=1 godot --headless --path . -s res://scripts/dev/v122_regression_audit.gd --verbose

var failures := 0
var passes := 0
var _gate_failures := {}
var _current_gate := ""

var sm: Node
var rm: Node
var gs: Node
var pm: Node
var dm: Node
var gate: Node
var curse: Node
var death: Node
var souls: Node
var em: Node
var audio: Node
var mim: Node


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func _begin_gate(gate_name: String) -> void:
	_current_gate = gate_name
	_gate_failures[gate_name] = 0
	print("\n=== [V122] %s ===" % gate_name)


func check(ok: bool, label: String, detail: Variant = "") -> void:
	var suffix := "" if str(detail) == "" else " :: %s" % str(detail)
	print("V122 %s [%s] %s%s" % ["PASS" if ok else "FAIL", _current_gate, label, suffix])
	if ok:
		passes += 1
	else:
		failures += 1
		if _current_gate != "":
			_gate_failures[_current_gate] = int(_gate_failures.get(_current_gate, 0)) + 1


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _player() -> CharacterBody2D:
	return current_scene.get_node_or_null("Player") as CharacterBody2D if current_scene else null


func _room_root(rid: StringName) -> Node2D:
	var e: Dictionary = rm._rooms.get(rid, {})
	return e.get("root") as Node2D


func _boot_main() -> void:
	if dm != null:
		dm.clear()
	if gate != null:
		gate.clear_all_cutscenes()
		gate.set_story(false)
	if mim != null:
		mim.clear_held_inputs()
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.35)
	dm.clear()
	gate.set_story(false)


func _run() -> void:
	sm = root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("V122 SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	rm = root.get_node("RoomManager")
	gs = root.get_node("GameState")
	pm = root.get_node("PuzzleManager")
	dm = root.get_node("DialogueManager")
	gate = root.get_node("UiGate")
	curse = root.get_node("CurseManager")
	death = root.get_node("DeathManager")
	souls = root.get_node("SoulManager")
	em = root.get_node("EndingManager")
	audio = root.get_node("AudioManager")
	mim = root.get_node("MobileInputManager")

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(String(sm.SAVE_PATH).get_base_dir()))
	sm.delete_all_save_files()
	await _boot_main()

	await test_quarantine_thorn_and_cloud()
	await test_retired_16_committed_possession()
	await test_travel_and_uigate_reset_races()
	await test_core_defense_and_final_teardown()
	await test_ghost_ui_and_timeline_spoilers()
	await test_pit_death_zero_flush_errors()
	## Audio shutdown en sonda: aktif ses sistemini test edip prepare_and_quit ile sızıntısız çık.
	await test_audio_ghost_combat_and_quit_leak()

	print("\n=== V122 REGRESSION GATE SUMMARY ===")
	for g in _gate_failures.keys():
		var gf := int(_gate_failures[g])
		print("V122 GATE %-40s %s (fails=%d)" % [g, "PASS" if gf == 0 else "FAIL", gf])
	print("V122 SUMMARY pass=%d failures=%d" % [passes, failures])

	mim.clear_held_inputs()
	dm.clear()
	gate.clear_all_cutscenes()
	sm.delete_all_save_files()
	var code := 1 if failures > 0 else 0
	if audio._enabled:
		await audio.prepare_and_quit(code)
	else:
		quit(code)


## ---------------------------------------------------------------------------
## Gate 1: ODA 19 · experiment_quarantine CloudThorn + Cloud + Cassette
## ---------------------------------------------------------------------------
func test_quarantine_thorn_and_cloud() -> void:
	_begin_gate("test_quarantine_thorn_and_cloud")
	sm.reset_all_runtime_state()
	await _boot_main()
	## Odadaki 3 opsiyonel ruhun tamamını temizle.
	for e in souls.SOULS.get("experiment_quarantine", []):
		souls.collect(String(e["id"]))
	rm.enter_room(&"experiment_quarantine", &"default", false)
	await _wait(0.25)
	dm.clear()

	var qroot := _room_root(&"experiment_quarantine")
	check(qroot != null, "experiment_quarantine room root loaded")
	if qroot == null:
		return

	var remaining_enemies := 0
	for n in qroot.find_children("*", "Node", true, false):
		if n.is_in_group("soul_enemy"):
			remaining_enemies += 1
	check(remaining_enemies == 0, "all 3 optional souls cleared -> 0 enemies in quarantine", remaining_enemies)

	var thorn := qroot.find_child("CloudThorn", true, false) as Area2D
	var cloud := qroot.find_child("Cloud", true, false) as Area2D
	var cassette := qroot.find_child("Cassette", true, false) as Area2D
	check(thorn != null and bool(thorn.get("hold_corpse")) and is_equal_approx(float(thorn.get("anchor_x")), 660.0),
		"CloudThorn present with hold_corpse=true and anchor_x=660")
	check(cloud != null and is_equal_approx(float(cloud.get("safe_radius")), 185.0),
		"Cloud present with safe_radius=185.0", cloud.get("safe_radius") if cloud else null)
	check(cassette != null, "Cassette present in experiment_quarantine")
	if thorn == null or cloud == null or cassette == null:
		return

	var player := _player()
	curse.restore_curse(50.0)
	check(is_equal_approx(curse.curse, 50.0), "starting curse set to 50.0 (worst-case post-possession)", curse.curse)

	## 1. dokunuş: dikeni kurar (diyalog); 2. dokunuş: diken ölümü + ceset x=660'ta sabitlenir.
	player.global_position = Vector2(440.0, 288.0)
	thorn.on_interact(player)
	await process_frame
	dm.clear()
	await process_frame
	thorn.on_interact(player)

	var t0 := Time.get_ticks_msec()
	while not death.is_dying and Time.get_ticks_msec() - t0 < 2000:
		await process_frame
	check(death.is_dying, "second touch on CloudThorn triggers thorn death")
	t0 = Time.get_ticks_msec()
	while death.is_dying and Time.get_ticks_msec() - t0 < 8000:
		await process_frame
	await _wait(0.25)
	dm.clear()

	## Ceset bulut içinde sabitlendi mi ve tüm bulut genişliğini (480..840) güvenle kaplıyor mu?
	var anchored_corpse_ok := false
	for c in get_nodes_in_group("corpse"):
		if c is Node2D and (c as Node2D).is_visible_in_tree():
			if absf((c as Node2D).global_position.x - 660.0) <= 24.0:
				anchored_corpse_ok = true
	check(anchored_corpse_ok, "anchored corpse rests at cloud center x≈660")
	var span_safe := true
	for x in [480.0, 560.0, 660.0, 760.0, 840.0]:
		if not bool(cloud.call("_is_safe", Vector2(x, 288.0))):
			span_safe = false
	check(span_safe, "single anchored corpse shields full 360px cloud span (480..840)")

	## Lanet 50.0 ile yürüyerek bulutu geç (gölge atılması olmadan, ele geçirme tetiklenmeden).
	curse.restore_curse(50.0)
	player.global_position = Vector2(460.0, 288.0)
	player.velocity = Vector2.ZERO
	await physics_frame
	var crossed := false
	for _i in range(260):
		mim.set_move_vector(Vector2.RIGHT)
		await physics_frame
		if dm.is_open:
			dm.clear()
		if curse.possessing:
			break
		if player.global_position.x >= 855.0:
			crossed = true
			break
	mim.clear_held_inputs()
	check(crossed and not curse.possessing and curse.curse < 100.0,
		"player crosses cloud with curse=50.0 using single corpse without possession",
		"x=%.1f curse=%.1f poss=%s" % [player.global_position.x, curse.curse, str(curse.possessing)])

	## Raftaki Cassette etkileşimi bulmacayı çözer.
	player.global_position = cassette.global_position
	await physics_frame
	cassette.on_interact(player)
	await _wait(0.15)
	for _k in range(10):
		if not dm.is_open:
			break
		dm.advance()
		await process_frame
	await _wait(0.15)
	check(pm.is_solved(&"experiment_quarantine_done"), "Cassette interaction solves experiment_quarantine_done")


## ---------------------------------------------------------------------------
## Gate 2: 16 emekli oda disk JSON committed save + Lanet 100 _reload_committed()
## ---------------------------------------------------------------------------
func test_retired_16_committed_possession() -> void:
	_begin_gate("test_retired_16_committed_possession")
	var retired_ids: Array = rm.RETIRED_ROOM_FALLBACK.keys()
	check(retired_ids.size() == 16, "RETIRED_ROOM_FALLBACK has 16 retired rooms", retired_ids.size())

	var oob_count := 0
	var unfair_deaths := 0
	var retired_corpse_leaks := 0
	var diary_double_counts := 0
	var max_corpse_violations := 0

	for rid_var in retired_ids:
		var rid := String(rid_var)
		var expected := String(rm.resolve_room_id(StringName(rid)))
		var data: Dictionary = sm._build_data().duplicate(true)
		var life: Dictionary = data["character_current_life_knowledge"]
		life["room"] = rid
		life["checkpoint_room"] = rid
		life["checkpoint"] = [2400.0, 288.0]
		life["spawn_id"] = "checkpoint"

		var prog: Dictionary = data["player_progress_knowledge"]
		prog["rooms_visited"] = ["awakening", rid]
		prog["s_diary_migrated"] = false
		prog["s_diary_pages"] = ["s_diary_1", "s_diary_2"]
		prog["deaths"] = 5

		var world: Dictionary = data["world_memory_state"]
		var pz: Dictionary = world.get("puzzles", {}) if world.get("puzzles", {}) is Dictionary else {}
		pz["memory_uyanis"] = true
		pz["memory_decay"] = true
		world["puzzles"] = pz
		world["corpses"] = [
			{"id": "ret_c_%s" % rid, "room": rid, "position": [2400.0, 288.0], "anchored": true},
			{"id": "act_c_1", "room": "awakening", "position": [340.0, 288.0], "anchored": false},
			{"id": "act_c_2", "room": "awakening_balcony", "position": [300.0, 288.0], "anchored": false},
			{"id": "act_c_3", "room": "decay_weight", "position": [340.0, 288.0], "anchored": false},
		]
		world["traces"] = []
		data["version"] = int(sm.SAVE_VERSION)

		## 2a) Gerçek disk JSON dosyasını yükle: resume dosyasını temizle ki committed SAVE_PATH okunsun.
		## Emekli ceset ize dönüşmeli, MAX_CORPSES=3 korunmalı, s_diary çift sayılmamalı.
		sm.delete_all_save_files()
		var wf := FileAccess.open(sm.SAVE_PATH, FileAccess.WRITE)
		if wf == null:
			check(false, "write committed save for %s" % rid)
			continue
		wf.store_string(JSON.stringify(data))
		wf.close()
		sm.load_game(false)

		var corpses_after: Array = gs.world_memory_state.get("corpses", [])
		var traces_after: Array = gs.world_memory_state.get("traces", [])
		var has_ret_corpse := false
		for c in corpses_after:
			if c is Dictionary and rm.is_retired_room(str((c as Dictionary).get("room", ""))):
				has_ret_corpse = true
		if has_ret_corpse or traces_after.is_empty():
			retired_corpse_leaks += 1
		if corpses_after.size() > int(root.get_node("CorpseManager").MAX_CORPSES):
			max_corpse_violations += 1
		if gs.get_s_diary_count() != 2:
			diary_double_counts += 1

		## 2b) Ham eski disk committed save + Lanet 100 _reload_committed(): hedef aktif oda + sınır içi + 0 haksız ölüm.
		var wf2 := FileAccess.open(sm.SAVE_PATH, FileAccess.WRITE)
		wf2.store_string(JSON.stringify(data))
		wf2.close()
		var deaths_before: int = int(gs.player_progress_knowledge.get("deaths", 0))
		curse._reload_committed()
		await physics_frame
		await physics_frame
		dm.clear()

		var player := _player()
		var active := String(rm.get_active_room_id())
		var bounds: Rect2 = rm.get_room_bounds(StringName(expected))
		var pos_ok := player != null and active == expected and bounds.has_area() and bounds.has_point(player.global_position)
		if not pos_ok:
			oob_count += 1
			print("V122 OOB detail: retired=%s expected=%s active=%s pos=%s bounds=%s" % [
				rid, expected, active, str(player.global_position if player else Vector2.ZERO), str(bounds)
			])
		if int(gs.player_progress_knowledge.get("deaths", 0)) != deaths_before or death.is_dying:
			unfair_deaths += 1

	check(oob_count == 0, "all 16 retired rooms _reload_committed inside target room bounds", "oob=%d" % oob_count)
	check(unfair_deaths == 0, "all 16 retired rooms _reload_committed cause 0 unfair deaths", "unfair_deaths=%d" % unfair_deaths)
	check(retired_corpse_leaks == 0, "retired corpses converted to traces across all 16 rooms", "leaks=%d" % retired_corpse_leaks)
	check(max_corpse_violations == 0, "MAX_CORPSES=3 preserved after retired corpse migration", "violations=%d" % max_corpse_violations)
	check(diary_double_counts == 0, "s_diary legacy migration causes 0 double counts", "double_counts=%d" % diary_double_counts)


## ---------------------------------------------------------------------------
## Gate 3: UiGate multi-source reset & fast_travel / _run_door_travel races
## ---------------------------------------------------------------------------
func test_travel_and_uigate_reset_races() -> void:
	_begin_gate("test_travel_and_uigate_reset_races")
	## 3a) UiGate çoklu kaynak + SaveManager.reset_all_runtime_state()
	gate.push_cutscene(&"fast_travel")
	gate.push_cutscene(&"cinematic_overlay")
	check(gate.is_cutscene(), "UiGate.is_cutscene() true with fast_travel + cinematic_overlay")
	sm.reset_all_runtime_state()
	check(not gate.is_cutscene(), "SaveManager.reset_all_runtime_state() clears all UiGate cutscene sources")
	check(not gate.has_cutscene_source(&"fast_travel") and not gate.has_cutscene_source(&"cinematic_overlay"),
		"fast_travel & cinematic_overlay sources removed after reset")

	## 3b) fast_travel() ortasında start_new_game() → oda kaçırma 0
	await _boot_main()
	gs.player_progress_knowledge["rooms_visited"] = ["awakening", "decay_vines"]
	rm.fast_travel(&"decay_vines")
	await process_frame
	await process_frame
	sm.start_new_game()
	await _wait(0.6)
	dm.clear()
	gate.set_story(false)
	check(rm.get_active_room_id() == &"awakening", "start_new_game() mid-fast_travel keeps room at awakening (0 hijack)", rm.get_active_room_id())
	check(not gate.is_cutscene(), "UiGate not stuck in cutscene after mid-fast_travel new_game")

	## 3c) _run_door_travel() ortasında DeathManager.death_started → oda kaçırma 0, scripted_walk temiz
	rm.enter_room(&"awakening", &"default", false)
	await _wait(0.2)
	dm.clear()
	var awake_root := _room_root(&"awakening")
	var door_to_balcony: Node2D = null
	if awake_root:
		for n in awake_root.find_children("*", "Area2D", true, false):
			if n.is_in_group("room_door") and StringName(n.get("target_room_id")) == &"awakening_balcony":
				door_to_balcony = n as Node2D
				break
	check(door_to_balcony != null, "found awakening -> awakening_balcony door for travel-death race")
	if door_to_balcony != null:
		var player := _player()
		player.global_position = Vector2(door_to_balcony.global_position.x - 40.0, 288.0)
		await physics_frame
		door_to_balcony.on_interact(player)
		await process_frame
		await process_frame
		death.request_death(&"hazard")
		var t0 := Time.get_ticks_msec()
		while death.is_dying and Time.get_ticks_msec() - t0 < 8000:
			await process_frame
		await _wait(0.4)
		dm.clear()
		check(rm.get_active_room_id() == &"awakening", "death mid-door-travel does not hijack room to balcony", rm.get_active_room_id())
		check(not bool(player.get("scripted_walk")), "scripted_walk cleared after travel abort on death")
		check(not gate.is_cutscene(), "UiGate cutscene cleared after travel abort on death")


## ---------------------------------------------------------------------------
## Gate 4: CoreDefense dalga sonu iptali + FinalSequence teardown + apart/together
## ---------------------------------------------------------------------------
func test_core_defense_and_final_teardown() -> void:
	_begin_gate("test_core_defense_and_final_teardown")
	var fs_script: GDScript = load("res://scripts/story/final_sequence.gd")
	em.reset_for_smoke()
	await _boot_main()

	## Final önkoşullarını aç.
	pm.mark_solved(&"core_seal")
	gs.set_world_flag(&"seal_shard_1", true)
	gs.set_world_flag(&"seal_shard_2", true)
	gs.player_progress_knowledge["ability_soul_slash"] = true
	gs.set_shilda_named(true)
	rm.enter_room(&"core", &"default", false)
	await _wait(0.25)
	dm.clear()

	## 4a) v1.23: dalga bitince final kendiliğinden başlamaz; bitiş satırı iptal edilse de
	## (dialogue_finished(false)) kristal son dokunuşa hazır kalır (softlock yok).
	var core_root := _room_root(&"core")
	var defense: Node = core_root.find_child("CoreDefense", true, false) if core_root else null
	check(defense != null, "CoreDefense node found in core room")
	if defense != null:
		var crystal: Node = get_first_node_in_group("core_crystal")
		defense.start()
		await process_frame
		defense.debug_clear_wave()
		check(defense.is_collecting() and not crystal.is_ready_for_final(), "souls are collected before the last touch opens")
		for i in 400:
			await process_frame
			if dm.is_open:
				break
		check(dm.is_open, "CoreDefense speaks its finish line after souls are collected")
		dm.clear() ## dialogue_finished(false) yayar
		await _wait(0.2)
		check(em.current == em.Ending.NONE and not bool(fs_script.get("is_running")),
			"CoreDefense does not trigger final when dialogue is aborted")
		check(crystal.is_ready_for_final(), "crystal stays ready after the aborted line")

		## Ele geçirme sırasında da final başlatmaz.
		curse.possessing = true
		em.trigger(em.Ending.PART_ONE, true)
		await process_frame
		check(em.current == em.Ending.NONE and not bool(fs_script.get("is_running")),
			"EndingManager.trigger blocked while CurseManager.possessing=true")
		curse.possessing = false

	## 4b) FinalSequence ortasında sahne yenileme / abort_active() → 0 crash, 0 leak.
	em.trigger(em.Ending.PART_ONE, true)
	await process_frame
	await process_frame
	await process_frame
	check(bool(fs_script.get("is_running")), "FinalSequence entered running state before teardown test")
	em.reset_for_smoke()
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.4)
	dm.clear()
	check(not bool(fs_script.get("is_running")) and em.current == em.Ending.NONE,
		"FinalSequence clean teardown after abort_active() + scene reload")

	## 4c) apart & together varyant seçimi ve Shilda ayrılış metinleri / davranışı.
	gs.set_world_flag(&"final_choice_together", false)
	check(em.final_variant() == &"apart", "final_choice_together=false selects apart variant")
	gs.set_world_flag(&"final_choice_together", true)
	check(em.final_variant() == &"together", "final_choice_together=true selects together variant")
	var fs_src := FileAccess.get_file_as_string("res://scripts/story/final_sequence.gd")
	check(fs_src.contains("Kapı açıldı.") and fs_src.contains("Ayrı yürümeyi ben seçtim; Shilda açık kapıdan çıkıp gitti."),
		"final_sequence.gd contains coherent apart dialogue lines")
	check(fs_src.contains("O zaman onları bulacağız. Birlikte."),
		"final_sequence.gd contains together closing line")
	check(fs_src.contains("_shilda_departs") or fs_src.contains("play_disappear"),
		"final_sequence.gd moves/departs Shilda on apart variant")


## ---------------------------------------------------------------------------
## Gate 5: Ghost UI, Timeline spoilers, preloads, 6/6 seals, prep_status, D1b-03
## ---------------------------------------------------------------------------
func test_ghost_ui_and_timeline_spoilers() -> void:
	_begin_gate("test_ghost_ui_and_timeline_spoilers")
	sm.reset_all_runtime_state()
	await _boot_main()

	## 5a) Yeni oyunda Zaman Çizelgesi 0 spoiler.
	var jui := current_scene.get_node_or_null("Journal")
	check(jui != null, "JournalUI node found in main scene")
	if jui != null:
		var tl: Dictionary = jui.call("_build_timeline_entry")
		var tl_body := String(tl.get("body", ""))
		check(tl_body.contains("Henüz açılmadı."), "locked timeline eras display 'Henüz açılmadı.'")
		var spoiler_hits: Array = []
		for word in ["Noroi", "kıymık", "Shilda", "03:14"]:
			if tl_body.contains(word):
				spoiler_hits.append(word)
		check(spoiler_hits.is_empty(), "new game Timeline has 0 spoilers (Noroi/kıymık/Shilda/03:14)", spoiler_hits)

		## 5b) Hayalet UI izleri yok: Mühür ?-?-? ve Kayıtlar 0/8 yok.
		var traces: Array = []
		jui.call("_append_world_traces", traces)
		var trace_blob := str(traces)
		check(not trace_blob.contains("Mühür: ?-?-?") and not trace_blob.contains("Kayıtlar 0/8"),
			"new game JournalUI traces have no 'Mühür: ?-?-?' or 'Kayıtlar 0/8'", trace_blob)

	## 5c) journal_map.gd & journal_ui.gd içinde memory_shrine.gd preload 0.
	var jm_src := FileAccess.get_file_as_string("res://scripts/ui/journal_map.gd")
	var ju_src := FileAccess.get_file_as_string("res://scripts/ui/journal_ui.gd")
	check(not jm_src.contains("memory_shrine.gd") and not ju_src.contains("memory_shrine.gd"),
		"0 memory_shrine.gd preloads in journal_map.gd and journal_ui.gd")

	## 5d) 31 oda tamamlanınca 6/6 bölge mührü + EndingManager.prep_status() weight=true, code=true.
	for pid in [
		&"awakening_corpse_plate", &"awakening_passage_rings", &"awakening_vigil",
		&"decay_vines", &"library_page_order", &"experiment_authority",
		&"mirrors_unbroken", &"core_seal",
	]:
		pm.mark_solved(pid)
	var jm_script = load("res://scripts/ui/journal_map.gd")
	var seals_lit := 0
	for r in jm_script.REGIONS:
		var s_main := StringName(r.get("seal", &""))
		var s_alt := StringName(r.get("seal_alt", &""))
		if (s_main != &"" and pm.is_solved(s_main)) or (s_alt != &"" and pm.is_solved(s_alt)):
			seals_lit += 1
	check(seals_lit == 6, "31-room completion lights 6/6 region seals", "%d/6" % seals_lit)
	var prep: Dictionary = em.prep_status()
	check(bool(prep.get("weight", false)) and bool(prep.get("code", false)),
		"EndingManager.prep_status() returns weight=true and code=true on active 31-room completion", prep)

	## 5e) D1b-03: 8+ çok-adımlı kilitli kapı odasının hepsinde son adım kilidi açıkken ipucu boş dönmüyor.
	var locked_door_rooms := [
		"awakening_vigil", "library_hall", "experiment_cells",
		"mirrors_reverse", "mirrors_gallery", "mirrors_unbroken",
		"mirrors_1927", "core_threshold", "core_seal_chamber", "core_bloom_garden",
	]
	var empty_hints: Array = []
	for rid in locked_door_rooms:
		pm.solved.clear()
		var list: Array = pm.ROOM_PUZZLES.get(rid, [])
		if list.size() >= 2:
			for i in range(list.size() - 1):
				pm.mark_solved(StringName(String(list[i])))
		var hint: Dictionary = pm.journal_hint_for_room(StringName(rid))
		if hint.is_empty() or String(hint.get("body", "")).strip_edges().is_empty():
			empty_hints.append(rid)
	check(empty_hints.is_empty(), "D1b-03: all %d multi-step locked-door rooms return non-empty 2nd-step hints" % locked_door_rooms.size(), empty_hints)


## ---------------------------------------------------------------------------
## Gate 7: Pit death 0 flush errors + ODA 01 CorpsePlate + decay_weight live plate
## ---------------------------------------------------------------------------
func test_pit_death_zero_flush_errors() -> void:
	_begin_gate("test_pit_death_zero_flush_errors")
	sm.reset_all_runtime_state()
	await _boot_main()

	## 7a) ODA 01 awakening CorpsePlate collision_mask & 2 != 0 ve canlı oyuncu onboarding ipucu.
	rm.enter_room(&"awakening", &"default", false)
	await _wait(0.2)
	dm.clear()
	var awake := _room_root(&"awakening")
	var plate := awake.get_node_or_null("Interactive/CorpsePlate") as Area2D if awake else null
	check(plate != null and (plate.collision_mask & 2) != 0,
		"ODA 01 CorpsePlate has collision_mask & 2 != 0 for living player onboarding",
		plate.collision_mask if plate else -1)
	if plate != null:
		var player := _player()
		player.global_position = Vector2(plate.global_position.x, 288.0)
		for _i in range(6):
			await physics_frame
		check(bool(awake.get("_plate_hint_shown")) and dm.is_open,
			"ODA 01 living player stepping on CorpsePlate triggers onboarding hint",
			"shown=%s dm=%s" % [str(awake.get("_plate_hint_shown")), str(dm.is_open)])
		dm.clear()

	## 7b) decay_weight: 1. plaka (decay_weight_latch) canlıyken ipucu 2. adıma (decay_weight_corpse) geçer.
	pm.solved.clear()
	pm.reset_live_for_load()
	pm.set_live(&"decay_weight_latch", true)
	var next_pid: StringName = pm._active_unsolved_puzzle_for_room(&"decay_weight")
	var w_hint: Dictionary = pm.journal_hint_for_room(&"decay_weight")
	check(next_pid == &"decay_weight_corpse" and not w_hint.is_empty(),
		"decay_weight live plate advances active hint to 2nd step (decay_weight_corpse)",
		"pid=%s hint=%s" % [String(next_pid), str(w_hint.get("body", ""))])
	pm.set_live(&"decay_weight_latch", false)

	## 7c) Çukur ölümü (awakening_balcony Pit*): deferred request_death, 0 fizik flush hatası, güvenli doğuş.
	var built_src := FileAccess.get_file_as_string("res://scripts/world/built_room.gd")
	check(built_src.contains("request_death.call_deferred"), "built_room.gd pit triggers request_death via call_deferred")
	rm.enter_room(&"awakening_balcony", &"default", false)
	await _wait(0.2)
	dm.clear()
	var bal := _room_root(&"awakening_balcony")
	var pit: Area2D = null
	if bal:
		for n in bal.find_children("Pit*", "Area2D", true, false):
			pit = n as Area2D
			break
	check(pit != null, "Pit Area2D found in awakening_balcony")
	if pit != null:
		var player := _player()
		var deaths_before: int = int(gs.player_progress_knowledge.get("deaths", 0))
		player.global_position = Vector2(pit.global_position.x, 360.0)
		var t0 := Time.get_ticks_msec()
		while not death.is_dying and Time.get_ticks_msec() - t0 < 2000:
			await physics_frame
		check(death.is_dying, "dropping into awakening_balcony pit triggers death cleanly")
		t0 = Time.get_ticks_msec()
		while death.is_dying and Time.get_ticks_msec() - t0 < 8000:
			await process_frame
		await _wait(0.25)
		dm.clear()
		var bounds: Rect2 = rm.get_room_bounds(&"awakening_balcony")
		check(int(gs.player_progress_knowledge.get("deaths", 0)) == deaths_before + 1,
			"pit death increments death counter cleanly by 1", gs.player_progress_knowledge.get("deaths", 0))
		check(bounds.has_point(player.global_position) and player.global_position.y < 320.0,
			"player respawns safely on floor after pit death", player.global_position)


## ---------------------------------------------------------------------------
## Gate 6: Pasif oda hayalet çatışma + CinematicOverlay canlı yaşam döngüsü + AudioManager quit
## ---------------------------------------------------------------------------
func test_audio_ghost_combat_and_quit_leak() -> void:
	_begin_gate("test_audio_ghost_combat_and_quit_leak")
	sm.reset_all_runtime_state()
	await _boot_main()

	## 6a) Pasif odadaki SoulEnemy.is_engaged() == false.
	rm.enter_room(&"library_hall", &"default", false)
	await _wait(0.2)
	dm.clear()
	var hall_enemies := get_nodes_in_group("soul_enemy").size()
	check(hall_enemies > 0, "library_hall spawns at least 1 soul_enemy", hall_enemies)
	rm.enter_room(&"decay_garden", &"default", false)
	await _wait(0.2)
	dm.clear()
	var player := _player()
	player.global_position = Vector2(520.0, 288.0) ## library_hall crawler X konumu
	await physics_frame
	var ghost_engaged: Array = []
	for e in get_nodes_in_group("soul_enemy"):
		if e.has_method("is_engaged") and bool(e.call("is_engaged")):
			ghost_engaged.append(String(e.name))
	check(ghost_engaged.is_empty(), "passive room SoulEnemy.is_engaged() == false (0 ghost combat)", ghost_engaged)

	## 6b) CinematicOverlay canlı örnekleme + grace(0.55) + SkipButton grace engeli + dış queue_free() + mark_seen.
	var co_script: GDScript = load("res://scripts/ui/cinematic_overlay.gd")
	var grace: float = float(co_script.SKIP_GRACE_SEC)
	check(grace >= 0.50 and is_equal_approx(grace, 0.55),
		"CinematicOverlay.SKIP_GRACE_SEC == 0.55", grace)
	gs.set_world_flag(&"cs_seen_cs01_awakening_rift", false)
	var ov1: CanvasLayer = co_script.new()
	ov1.call("_configure", "cs01_awakening_rift")
	var fin1 := [0]
	ov1.finished.connect(func() -> void: fin1[0] += 1)
	current_scene.add_child(ov1)
	await process_frame
	check(gate.is_cutscene(), "live CinematicOverlay locks UiGate")
	## Grace süresi içinde SkipButton engellenir.
	ov1.set("_elapsed", 0.05)
	ov1.call("_on_skip_pressed")
	await process_frame
	check(not bool(ov1.get("_closing")) and not bool(co_script.call("has_seen", self, "cs01_awakening_rift")),
		"SkipButton blocked during SKIP_GRACE_SEC and mark_seen stays false")
	## Dış queue_free(): finished yayılır, kilit kalkar, mark_seen YAZILMAZ.
	ov1.queue_free()
	await process_frame
	await process_frame
	check(fin1[0] == 1, "external queue_free() emits finished once", fin1[0])
	check(not gate.is_cutscene(), "external queue_free() releases UiGate lock")
	check(not bool(co_script.call("has_seen", self, "cs01_awakening_rift")),
		"external queue_free() does NOT write mark_seen")

	## Normal bitiş (grace sonrası SkipButton): finished yayılır VE mark_seen yazılır.
	var ov2: CanvasLayer = co_script.new()
	ov2.call("_configure", "cs01_awakening_rift")
	var fin2 := [0]
	ov2.finished.connect(func() -> void: fin2[0] += 1)
	current_scene.add_child(ov2)
	await process_frame
	## Resim açılana kadar düğme sayılmaz; açılınca koruma süresi de geçmiş olsun.
	var open_until := Time.get_ticks_msec() + 3000
	while int(ov2.get("_phase")) != int(co_script.Phase.PLAYING) and Time.get_ticks_msec() < open_until:
		await process_frame
	ov2.set("_elapsed", grace + 0.1)
	ov2.call("_on_skip_pressed")
	check(float(ov2.get("_skip_armed_left")) > 0.0, "first skip press arms the confirm")
	check(not bool(ov2.get("_closing")), "first skip press only asks")
	await _wait(0.4)
	ov2.call("_on_skip_pressed")
	await _wait(1.4)
	check(fin2[0] == 1, "normal skip after grace emits finished once", fin2[0])
	check(bool(co_script.call("has_seen", self, "cs01_awakening_rift")),
		"normal completion writes mark_seen")
	check(not gate.is_cutscene(), "normal completion releases UiGate lock")

	## 6c) AudioManager.debug_force_enable() + aktif _combat_player + shutdown_for_quit() temiz kapanış.
	audio.debug_force_enable()
	await process_frame
	var started_combat := bool(audio.call("_start_combat_layer"))
	await process_frame
	check(started_combat and audio._combat_player != null and audio._combat_player.stream != null,
		"AudioManager._start_combat_layer() activates _combat_player")
	audio.shutdown_for_quit()
	check(not audio._combat_music and audio._combat_tween == null and audio._duck_tween == null,
		"shutdown_for_quit() clears _combat_music and kills _combat_tween/_duck_tween")
	check(audio._combat_player != null and not audio._combat_player.playing and audio._combat_player.stream == null,
		"shutdown_for_quit() stops _combat_player and releases its stream (0 leak)")
