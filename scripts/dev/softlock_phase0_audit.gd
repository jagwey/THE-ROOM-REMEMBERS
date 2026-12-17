extends SceneTree
## Faz 0 softlock denetimi (Paket B+): decay_vines çiçek kaynağı, çiçek->ceset aktarımı, emekli oda yönlendirmeleri.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/softlock_phase0_audit.gd
var failures := 0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("PHASE0 ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _run() -> void:
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("PHASE0 SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	_static_checks()
	var state := root.get_node("GameState")
	var cm := root.get_node("CorpseManager")
	var dm := root.get_node("DialogueManager")
	var rm := root.get_node("RoomManager")
	state.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.3).timeout
	dm.clear()
	root.get_node("UiGate").set_story(false)
	rm.enter_room(&"decay_vines", &"default")
	await create_timer(0.4).timeout
	var room_root: Node = (rm._rooms[&"decay_vines"] as Dictionary)["root"]
	var src := room_root.find_child("FlowerSource", true, false)
	var player: Node = current_scene.get_node("Player")
	if src == null:
		check(false, "flower_transfers_to_corpse (no source)")
		check(false, "flower_source_reusable (no source)")
		quit(1)
		return
	check((src as CollisionObject2D).collision_layer == 8, "flower_source_interact_layer_8")
	src.on_interact(player)
	await process_frame
	check(bool(state.character_current_life_knowledge.get("flower_in_hand", false)), "flower_picked_up")
	dm.clear()
	var id: String = cm.record_corpse_at(Vector2(300, 288), &"thorn")
	state.reset_character_life()
	var has_flower := false
	for c in state.world_memory_state["corpses"]:
		if c is Dictionary and String(c.get("id", "")) == id:
			has_flower = bool(c.get("has_flower", false))
	check(has_flower and not bool(state.character_current_life_knowledge.get("flower_in_hand", false)), "flower_transfers_to_corpse")
	# çiçeksiz ölüm + kaynak yeniden kullanılabilir
	var id2: String = cm.record_corpse_at(Vector2(330, 288), &"thorn")
	state.reset_character_life()
	var plain := true
	for c in state.world_memory_state["corpses"]:
		if c is Dictionary and String(c.get("id", "")) == id2:
			plain = not bool(c.get("has_flower", false))
	src.on_interact(player)
	await process_frame
	check(plain and bool(state.character_current_life_knowledge.get("flower_in_hand", false)), "flower_source_reusable")
	# eski kayıt: flower_in_hand anahtarı yok -> false
	var sv := root.get_node("SaveManager")
	var loaded: Dictionary = sv._deserialize_life({"room": "decay_vines"})
	check(loaded.has("flower_in_hand") and not bool(loaded["flower_in_hand"]), "old_life_without_flower_key_loads_false")
	check(rm.is_retired_room(&"decay_catacombs") and rm.resolve_room_id(&"decay_catacombs") == &"decay_vines", "retired_catacombs_resolves_to_vines")
	check(rm.is_retired_room(&"decay_cistern") and rm.resolve_room_id(&"decay_cistern") == &"decay_weight", "retired_cistern_resolves_to_weight")
	_trim_cases(cm, state)
	# ölüm yolu: DeathManager.request_death çiçeği cesede aktarır
	state.character_current_life_knowledge["flower_in_hand"] = true
	var dmgr := root.get_node("DeathManager")
	dmgr.request_death(&"thorn")
	await create_timer(0.3).timeout
	var corpses: Array = state.world_memory_state["corpses"]
	var last: Dictionary = corpses[corpses.size() - 1] if corpses.size() > 0 else {}
	check(bool(last.get("has_flower", false)) and not bool(state.character_current_life_knowledge.get("flower_in_hand", false)), "death_manager_transfers_flower")
	quit(1 if failures > 0 else 0)


func _trim_cases(cm: Node, state: Node) -> void:
	var corpses: Array = state.world_memory_state["corpses"]
	for with_flower in [true, false]:
		corpses.clear()
		state.world_memory_state["traces"].clear()
		for i in range(cm.MAX_CORPSES + 1):
			corpses.append({"id": "t%d" % i, "room": "decay_vines", "position": {"x": 0, "y": 0}, "has_flower": with_flower and i == 0})
		var before := int(state.world_memory_state["flowers_left"])
		cm._trim_excess()
		var delta := int(state.world_memory_state["flowers_left"]) - before
		check(delta == (0 if with_flower else 1), "trim_flower_count_%s" % ("no_double" if with_flower else "plain_counts"))
	corpses.clear()


func _static_checks() -> void:
	var packed := load("res://scenes/rooms/decay_vines.tscn") as PackedScene
	var inst := packed.instantiate()
	var src := inst.find_child("FlowerSource", true, false) as Node2D
	check(src != null and src.position.x < 380.0 and src.has_method("on_interact"), "vines_flower_source_exists")
	inst.free()
	var pm := root.get_node("PuzzleManager")
	var rm := root.get_node("RoomManager")
	check(not pm.HINTS.has(&"decay_catacombs"), "catacomb_orphan_hint_removed")
	for k in [&"decay_vines"]:
		var h: Variant = pm.HINTS.get(k, {})
		var ok: bool = h is Dictionary and str(h.get("orientation", "")) != "" and str(h.get("orientation", "")).length() <= 70 and str(h.get("explicit", "")) != "" and str(h.get("explicit", "")).length() <= 90
		check(ok, "hint_lengths_%s" % String(k))
	## Emekli Katakomb / Sarnıç: aktif odaya çözülür, hiçbir aktif kapı onlara gitmez (yetenek şartı da yok).
	for rid in ["decay_catacombs", "decay_cistern"]:
		var to := String(rm.resolve_room_id(StringName(rid)))
		check(rm.is_retired_room(rid) and to != rid and Array(rm.ROOM_ORDER).has(to), "%s_retired_resolves_%s" % [rid, to])
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	check(not main_src.contains("\"to\": \"decay_cistern\"") and not main_src.contains("\"to\": \"decay_catacombs\""), "no_active_door_to_retired_cistern_catacombs")
