extends SceneTree
## FIX-1 regresyonları (an2/an3 onaylı P0/P1), set_live maskesi YOK — plaka canlılığı fizikten gelir:
##  1) AN2-001: bellroom plakasındaki ceset başka odadaki 3 ölümle kırpılır → diken yeniden ölüme izin verir,
##     yeni beden plakayı gerçekten basar (is_live) ve Yankı Sınavı adımı kabul edilir. (+ AN2-004 sarnıç dikeni)
##  2) AN2-002: dokunarak etkileşim (HUD _resolve_world_tap → interact_with) EchoAltar kaydına "interact" yazar.
##  3) AN2-003: Android geri → açık sayfa bulmacası kapanır, UiGate NONE'a döner.
##  4) V2-001: yankı plakası zeminde duran oyuncuyu algılar.
##  5) AN2-006: ters (invert_x) bölgede atılma, joystick ve kaydırmada yürüme gibi ters yöne gider.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/fix1_p0_audit.gd
var failures := 0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func check(ok: bool, label: String, info: Variant = null) -> void:
	print("FIX1 ", "PASS " if ok else "FAIL ", label, "" if info == null else "  [%s]" % str(info))
	if not ok:
		failures += 1


func _find_all(n: Node, pred: Callable, out: Array) -> void:
	for c in n.get_children():
		if pred.call(c):
			out.append(c)
		_find_all(c, pred, out)


func _first(n: Node, pred: Callable) -> Node:
	var l: Array = []
	_find_all(n, pred, l)
	return l[0] if l.size() > 0 else null


func _enter(rm: Node, rid: StringName, dm: Node, gate: Node) -> Node:
	rm.enter_room(rid, &"default")
	await create_timer(0.4).timeout
	dm.clear()
	gate.set_story(false)
	return rm._rooms[rid]["root"]


func _settle(player: CharacterBody2D, pos: Vector2, frames: int = 40) -> void:
	player.global_position = pos
	player.velocity = Vector2.ZERO
	for i in frames:
		await physics_frame


func _wait_live(pm: Node, id: StringName, want: bool, secs: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(secs * 1000.0):
		if bool(pm.is_live(id)) == want:
			return true
		await physics_frame
	return bool(pm.is_live(id)) == want


func _run() -> void:
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("FIX1 SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	var state := root.get_node("GameState")
	var gate := root.get_node("UiGate")
	var dm := root.get_node("DialogueManager")
	var pm := root.get_node("PuzzleManager")
	var rm := root.get_node("RoomManager")
	var cm := root.get_node("CorpseManager")
	var death := root.get_node("DeathManager")
	var mi := root.get_node("MobileInputManager")
	state.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.3).timeout
	dm.clear()
	gate.set_story(false)
	var player: CharacterBody2D = current_scene.get_node("Player")

	await _scenario_thorn(state, gate, dm, pm, rm, cm, death, player)
	await _scenario_cistern(dm, gate, pm, rm)
	await _scenario_tap_altar(dm, gate, rm, player)
	await _scenario_echo_plate(dm, gate, rm, player)
	await _scenario_back(dm, gate, pm, rm, mi)
	await _scenario_invert_dash(mi, player)

	print("FIX1 done, failures=%d" % failures)
	quit(failures)


## 1) AN2-001
func _scenario_thorn(state: Node, gate: Node, dm: Node, pm: Node, rm: Node, cm: Node, death: Node, player: CharacterBody2D) -> void:
	const RID := &"awakening_bellroom"
	const HOLD := &"awakening_bellroom_corpse"
	(state.world_memory_state["corpses"] as Array).clear()
	var rroot: Node = await _enter(rm, RID, dm, gate)
	var thorn: Node = _first(rroot, func(x): return x.is_in_group("blood_thorn") and x.get("puzzle_hint") == HOLD)
	check(thorn != null, "AN2-001: bellroom thorn found")
	if thorn == null:
		return
	var ax: float = float(thorn.get("anchor_x"))
	## Oyuncu plakanın yanında zemine otursun; beden plaka merkezine düşsün.
	await _settle(player, Vector2(ax - 60.0, player.global_position.y - 20.0))
	var cid: String = cm.record_corpse_at(Vector2(ax, player.global_position.y - 8.0), &"audit")
	check(cid != "", "AN2-001: corpse recorded on the plate")
	check(await _wait_live(pm, HOLD, true, 2.0), "AN2-001: the corpse presses the plate (is_live via physics)")
	pm.mark_solved(HOLD) ## ilk diken ölümünün solve_on_death etkisi
	check(thorn._occupied(), "AN2-001: thorn refuses death while the plate is held")

	## Başka odada 3 ölüm (ceset kaydı) → sınır plakadaki bedeni kırpar.
	await _enter(rm, &"awakening_vigil", dm, gate)
	await _settle(player, player.global_position, 20)
	for i in 3:
		cm.record_corpse_at(player.global_position + Vector2(30.0 * i, -8.0), &"audit")
		await physics_frame
	var left_on_plate := false
	for c in state.world_memory_state["corpses"]:
		if String((c as Dictionary).get("id", "")) == cid:
			left_on_plate = true
	check(not left_on_plate, "AN2-001: corpse limit trimmed the plate corpse in another room")
	check((state.world_memory_state["corpses"] as Array).size() <= cm.MAX_CORPSES, "AN2-001: corpse count within limit")

	## Geri dön: bulmaca çözülü ama plaka boş → diken yeniden ölüme izin vermeli.
	rroot = await _enter(rm, RID, dm, gate)
	thorn = _first(rroot, func(x): return x.is_in_group("blood_thorn") and x.get("puzzle_hint") == HOLD)
	check(await _wait_live(pm, HOLD, false, 2.0), "AN2-001: plate empty after trim")
	check(pm.is_solved(HOLD), "AN2-001: puzzle stays solved after trim")
	check(not thorn._occupied(), "AN2-001: thorn allows re-death (plate not live)")

	## Gerçek diken ölümü (onay adımı atlanır: _armed).
	await _settle(player, Vector2(ax - 30.0, player.global_position.y - 20.0), 20)
	thorn.set("_armed", true)
	thorn.on_interact(player)
	var t0 := Time.get_ticks_msec()
	while not death.is_dying and Time.get_ticks_msec() - t0 < 2000:
		await process_frame
	check(death.is_dying, "AN2-001: thorn death started")
	t0 = Time.get_ticks_msec()
	while death.is_dying and Time.get_ticks_msec() - t0 < 30000:
		await process_frame
		if dm.is_open:
			dm.clear()
	check(not death.is_dying, "AN2-001: rebirth completes")
	await create_timer(0.3).timeout
	dm.clear()
	gate.set_story(false)
	check(rm.get_active_room_id() == RID, "AN2-001: respawn in bellroom", rm.get_active_room_id())
	check(await _wait_live(pm, HOLD, true, 3.0), "AN2-001: new body presses the plate (is_live true)")

	## Yankı Sınavı: hold_live plakası canlıyken ilk adım kabul edilir.
	rroot = rm._rooms[RID]["root"]
	var trial: Node = _first(rroot, func(x): return x.is_in_group("echo_trial"))
	check(trial != null, "AN2-001: bellroom trial present")
	if trial == null:
		return
	var sh: Node = trial.get_node(trial.shrine_path)
	pm.mark_solved(RID)
	sh._set_all_lit(true)
	check(trial.begin() and trial.is_active(), "AN2-001: trial starts")
	var first_step := String(Array(trial.order)[0])
	for c in sh.get_children():
		if "step_id" in c and String(c.step_id) == first_step:
			c.on_interact(null)
			break
	await process_frame
	check(trial.get_progress() == 1, "AN2-001: trial step accepted with the re-held plate", trial.get_progress())
	if trial.has_method("cancel"):
		trial.cancel()


## AN2-004: sarnıç dikeni artık ölümle kalıcı çözmüyor; plaka boşken yeniden ölüme izin veriyor.
func _scenario_cistern(dm: Node, gate: Node, pm: Node, rm: Node) -> void:
	var rroot: Node = await _enter(rm, &"decay_cistern", dm, gate)
	var thorns: Array = []
	_find_all(rroot, func(x): return x.is_in_group("blood_thorn"), thorns)
	check(thorns.size() > 0, "AN2-004: cistern thorn found")
	for th in thorns:
		check((th.get("solve_on_death") as PackedStringArray).is_empty(), "AN2-004: %s has no solve_on_death" % th.name)
		var hint: StringName = th.get("puzzle_hint")
		if hint != &"" and not pm.is_live(hint):
			pm.mark_solved(hint)
			check(not th._occupied(), "AN2-004: %s allows re-death while its plate is empty" % th.name)


## 2) AN2-002
func _scenario_tap_altar(dm: Node, gate: Node, rm: Node, player: CharacterBody2D) -> void:
	var rroot: Node = await _enter(rm, &"experiment_circuit", dm, gate)
	var altar: Node = _first(rroot, func(x): return x.is_in_group("echo_altar"))
	check(altar != null, "AN2-002: circuit altar found")
	if altar == null:
		return
	await create_timer(0.1).timeout
	var lever: Node2D = null
	for sw in altar._switches:
		if String(sw.get("kind")) == "lever":
			lever = sw
			break
	check(lever != null, "AN2-002: circuit has an echo lever")
	if lever == null:
		return
	await _settle(player, (altar as Node2D).global_position + Vector2(0, -12), 20)
	altar._start_recording(player)
	check(bool(altar._recording), "AN2-002: altar recording")
	await _settle(player, lever.global_position + Vector2(-10, -12), 20)
	check(player.get_interaction_candidates().has(lever), "AN2-002: lever is in reach")
	var hud := get_first_node_in_group("hud")
	if hud and hud.has_method("_resolve_world_tap"):
		hud._resolve_world_tap(lever)
	else:
		player.interact_with(lever)
	await process_frame
	var got := false
	for e in altar._events:
		if String(e[1]) == "interact":
			got = true
	check(got, "AN2-002: tap interact is written to the echo recording", altar._events)
	altar._cancel_recording()


## 4) V2-001
func _scenario_echo_plate(dm: Node, gate: Node, rm: Node, player: CharacterBody2D) -> void:
	var rroot: Node = await _enter(rm, &"experiment_circuit", dm, gate)
	var altar: Node = _first(rroot, func(x): return x.is_in_group("echo_altar"))
	if altar == null:
		check(false, "V2-001: circuit altar found")
		return
	await create_timer(0.1).timeout
	var plate: Area2D = null
	for sw in altar._switches:
		if String(sw.get("kind")) == "plate":
			plate = sw
			break
	check(plate != null, "V2-001: circuit has an echo plate")
	if plate == null:
		return
	await _settle(player, plate.global_position + Vector2(0, -40), 60)
	check(player.is_on_floor(), "V2-001: player stands on the floor", player.global_position)
	check(bool(plate.get("active")), "V2-001: echo plate detects the standing player", [player.global_position, plate.global_position])
	await _settle(player, plate.global_position + Vector2(-160, -40), 20)


## 3) AN2-003
func _scenario_back(dm: Node, gate: Node, pm: Node, rm: Node, mi: Node) -> void:
	var rroot: Node = await _enter(rm, &"library_page", dm, gate)
	var pp: Node = _first(rroot, func(x): return x.is_in_group("page_puzzle"))
	check(pp != null, "AN2-003: page puzzle found")
	if pp == null:
		return
	pm.mark_solved(&"library_clockroom")
	pp.open_puzzle()
	await create_timer(0.1).timeout
	check(pp.visible and int(gate.current_layer()) != 0, "AN2-003: page puzzle open, gate not NONE", gate.current_layer())
	for i in 4:
		await process_frame
	mi._on_go_back()
	await create_timer(0.1).timeout
	check(not pp.visible, "AN2-003: back closes the page puzzle")
	check(int(gate.current_layer()) == 0, "AN2-003: gate back to NONE", gate.current_layer())


## 5) AN2-006
func _dash_case(mi: Node, player: CharacterBody2D, invert: bool, stick: float, swipe: float) -> float:
	player.invert_x = invert
	player.set("_state", &"idle")
	player.set("_dash_cd", 0.0)
	mi.set("_need_neutral", false)
	mi.set_move_vector(Vector2(stick, 0.0))
	## Beklenen yönün tersine bak: atılma yön okuyamazsa _facing'e düşer ve test FAIL verir.
	var expect := (-1.0 if invert else 1.0) * signf(stick if swipe == 0.0 else swipe)
	player.face_direction(-expect)
	if swipe != 0.0:
		player.set_swipe_dash_dir(swipe)
	player._on_dash()
	var got := float(player.get("_dash_dir"))
	mi.set_move_vector(Vector2.ZERO)
	player.set("_state", &"idle")
	player.velocity = Vector2.ZERO
	return got


func _scenario_invert_dash(mi: Node, player: CharacterBody2D) -> void:
	check(_dash_case(mi, player, false, 1.0, 0.0) == 1.0, "AN2-006: normal room, stick right dashes right")
	check(_dash_case(mi, player, true, 1.0, 0.0) == -1.0, "AN2-006: inverted room, stick right dashes left (like walking)")
	check(_dash_case(mi, player, true, -1.0, 0.0) == 1.0, "AN2-006: inverted room, stick left dashes right")
	check(_dash_case(mi, player, true, 0.0, 1.0) == -1.0, "AN2-006: inverted room, swipe right dashes left")
	player.invert_x = false
