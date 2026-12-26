extends SceneTree
## v1.23 mekanik denetimi: M1 atılış, M2 kan dikeni sahnesi, M3 ters kontrol, M4 labirent basamakları, M5 final sırası.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/v123_mechanics_audit.gd -- [m1 m2 m3 m4 m5]
## Görüntü (ekransız gamescope): ... -s res://scripts/dev/v123_mechanics_audit.gd -- capture <mutlak_klasör>
var failures := 0
var gs: Node
var gate: Node
var pm: Node
var dm: Node
var rm: Node
var sm: Node
var em: Node
var death: Node
var curse: Node
var inp: Node
var player: CharacterBody2D


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	call_deferred("_run")


func check(ok: bool, label: String, detail: Variant = "") -> void:
	print("V123 ", "PASS " if ok else "FAIL ", label, " ", detail)
	if not ok:
		failures += 1


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _run() -> void:
	sm = root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("V123 SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	gs = root.get_node("GameState")
	gate = root.get_node("UiGate")
	pm = root.get_node("PuzzleManager")
	dm = root.get_node("DialogueManager")
	rm = root.get_node("RoomManager")
	em = root.get_node("EndingManager")
	death = root.get_node("DeathManager")
	curse = root.get_node("CurseManager")
	inp = root.get_node("MobileInputManager")
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	await _boot()
	var args := OS.get_cmdline_user_args()
	if args.has("capture"):
		await _capture(args[args.size() - 1])
	else:
		for id in ["m1", "m2", "m3", "m4", "m5"]:
			if args.is_empty() or args.has(id):
				print("V123 --- ", id)
				await call("_test_" + id)
	sm.delete_all_save_files()
	print("V123 DONE failures=", failures)
	quit(1 if failures else 0)


func _boot() -> void:
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.3)
	dm.clear()
	gate.set_story(false)
	player = current_scene.get_node("Player")


func _enter(id: StringName, spawn: StringName = &"default") -> Node:
	rm.enter_room(id, spawn, false)
	await _wait(0.3)
	dm.clear()
	gate.set_story(false)
	return (rm._rooms[id] as Dictionary)["root"]


func _place(pos: Vector2) -> void:
	player.velocity = Vector2.ZERO
	player.global_position = pos
	player.force_update_transform()


func _wait_rebirth() -> bool:
	for i in 600:
		await process_frame
		if not death.is_dying and not bool(player.get("_input_locked")):
			return true
	return false


## ---------------------------------------------------------------- M1
func _ready_dash(x: float = 400.0) -> void:
	inp.clear_held_inputs()
	inp.set_move_vector(Vector2.ZERO)
	_place(Vector2(x, 288))
	player.set("_dash_cd", 0.0)
	player.face_direction(1.0)
	await _wait(0.12)
	player.set("_dash_cd", 0.0)


func _dash_dx(fire: Callable) -> float:
	var x0 := player.global_position.x
	fire.call()
	await _wait(0.3)
	return player.global_position.x - x0


func _key(action: StringName) -> void:
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			for pressed in [true, false]:
				var k := (ev as InputEventKey).duplicate() as InputEventKey
				k.pressed = pressed
				Input.parse_input_event(k)
			return


func _swipe(dir: float) -> void:
	var hud := get_first_node_in_group("hud")
	if hud == null:
		hud = current_scene.find_child("HUD", true, false)
	var a := Vector2(420, 120)
	var t := InputEventScreenTouch.new()
	t.index = 7
	t.pressed = true
	t.position = a
	hud.get("_swipes")[7] = [a, Time.get_ticks_msec(), false]
	var d := InputEventScreenDrag.new()
	d.index = 7
	d.position = a + Vector2(140.0 * dir, 0)
	hud.call("_update_swipe", d)
	hud.get("_swipes").erase(7)


func _test_m1() -> void:
	await _enter(&"awakening_s_room")
	check(not player.has_shadow_dash(), "M1 oyuncuda Gölge Atılması yok (ön koşul)")
	await _ready_dash()
	check(await _dash_dx(func(): _key(&"dash")) > 40.0, "M1 klavye atılışı yeteneksiz çalışır")
	await _ready_dash()
	check(await _dash_dx(func(): inp.press_dash()) > 40.0, "M1 düğme sinyali yeteneksiz çalışır")
	await _ready_dash()
	check(await _dash_dx(func(): _swipe(-1.0)) < -40.0, "M1 dokunmatik kaydırma sola atılır")
	await _ready_dash()
	check(await _dash_dx(func(): _swipe(1.0)) > 40.0, "M1 dokunmatik kaydırma sağa atılır")
	## Arayüz kilidi: açıkken atılmaz, kapanınca atılır.
	await _ready_dash()
	gate.set_journal(true)
	var dx: float = await _dash_dx(func(): inp.press_dash())
	check(absf(dx) < 2.0, "M1 günlük açıkken atılmaz", dx)
	gate.set_journal(false)
	await _ready_dash()
	check(await _dash_dx(func(): inp.press_dash()) > 40.0, "M1 günlük kapanınca atılır")
	## Atılışın ortasında arayüz açılırsa durum "dash"te takılmaz.
	await _ready_dash()
	inp.press_dash()
	await _wait(0.05)
	gate.set_journal(true)
	await _wait(0.2)
	gate.set_journal(false)
	check(player.get("_state") != &"dash", "M1 yarıda kesilen atılış takılmaz", player.get("_state"))
	await _ready_dash()
	check(await _dash_dx(func(): inp.press_dash()) > 40.0, "M1 kesintiden sonra yine atılır")
	## Yüksek lanet.
	curse.add_curse(70.0, &"test")
	await _ready_dash()
	check(await _dash_dx(func(): inp.press_dash()) > 40.0, "M1 yüksek lanette atılır")
	curse.reset_for_new_life()
	## Beden taşırken.
	var body := Node2D.new()
	current_scene.add_child(body)
	player.set_carrying(body)
	await _ready_dash()
	check(await _dash_dx(func(): inp.press_dash()) > 40.0, "M1 taşırken atılır")
	player.set_carrying(null)
	body.free()
	## Ters yön: sağ girdi sola atar, kilit bırakmaz.
	player.invert_x = true
	await _ready_dash()
	inp.set_move_vector(Vector2(1, 0))
	check(await _dash_dx(func(): inp.press_dash()) < -40.0, "M1 ters kontrolde yön ters")
	inp.set_move_vector(Vector2.ZERO)
	player.invert_x = false
	await _ready_dash()
	check(await _dash_dx(func(): inp.press_dash()) > 40.0, "M1 ters kontrolden sonra düz atılır")
	## Atılış sırasında ölüm → doğuş.
	await _ready_dash()
	inp.press_dash()
	await _wait(0.05)
	death.request_death(&"hazard")
	check(await _wait_rebirth(), "M1 ölümden sonra girdi kilidi kalkar")
	dm.clear()
	await _ready_dash(player.global_position.x)
	dx = await _dash_dx(func(): inp.press_dash())
	check(absf(dx) > 40.0, "M1 doğuştan sonra atılır", dx)
	## Oda geçişi.
	await _enter(&"decay_weight")
	await _ready_dash(200.0)
	check(await _dash_dx(func(): inp.press_dash()) > 40.0, "M1 oda geçişinden sonra atılır")


## ---------------------------------------------------------------- M2
const THORN_ROOMS := [&"awakening", &"awakening_balcony", &"awakening_passage", &"decay_weight", &"decay_greenhouse",
	&"decay_shilda_wall", &"experiment_cells", &"experiment_quarantine", &"mirrors_labyrinth", &"core_threshold"]


func _thorns(room_root: Node) -> Array:
	return get_nodes_in_group("blood_thorn").filter(func(t): return room_root.is_ancestor_of(t))


func _test_m2() -> void:
	for id in THORN_ROOMS:
		var room_root: Node = await _enter(id)
		var list := _thorns(room_root)
		check(not list.is_empty(), "M2 %s: diken var" % id)
		for t in list:
			await _strike_case(String(id), t)
	sm.delete_all_save_files()
	await _boot()


func _strike_case(room: String, t: Node2D) -> void:
	if t.call("_occupied") or (t.hold_corpse and t.call("_bridge_exists")):
		print("V123 SKIP M2 %s/%s dolu" % [room, t.name])
		return
	var tag := "M2 %s/%s: " % [room, t.name]
	_place(t.global_position + Vector2(-20, 0))
	await _wait(0.1)
	dm.clear()
	var n0: int = gs.world_memory_state.get("corpses", []).size()
	var ids0: Array = t.call("_corpse_ids")
	t.on_interact(player)
	await process_frame
	check(dm.is_open and not death.is_dying, tag + "ilk temas uyarır, öldürmez")
	dm.clear()
	await process_frame
	for old in get_nodes_in_group("thorn_blood"):
		old.free()
	## İkinci dokunuş: ölümden ÖNCE diken fırlar, kan sıçrar.
	var seen := {"strike": false, "blood": false}
	t.on_interact(player)
	for i in 240:
		if t.has_method("is_striking") and t.is_striking():
			seen["strike"] = true
		if not get_nodes_in_group("thorn_blood").is_empty():
			seen["blood"] = true
		if death.is_dying:
			break
		await process_frame
	check(death.is_dying, tag + "ikinci dokunuş öldürür")
	check(seen["strike"], tag + "ölümden önce diken fırlar")
	check(seen["blood"], tag + "ölümden önce kan görünür")
	check(await _wait_rebirth(), tag + "doğuş tamam, kilit yok")
	dm.clear()
	check(not t.has_method("is_striking") or not t.is_striking(), tag + "fırlayan diken geri çekilir")
	var fresh: Array = gs.world_memory_state.get("corpses", []).filter(func(c): return not ids0.has(String(c.get("id", ""))))
	var cx := INF
	if not fresh.is_empty():
		cx = float((fresh[-1]["position"] as Dictionary).get("x", INF))
	check(absf(cx - t.anchor_x) < 30.0, tag + "beden anchor_x'te", [cx, t.anchor_x, n0])
	for pid in t.solve_on_death:
		check(pm.is_solved(StringName(pid)), tag + "bulmaca çözüldü " + pid)


## ---------------------------------------------------------------- M3
func _test_m3() -> void:
	var room_root: Node = await _enter(&"mirrors_reverse")
	check(player.invert_x, "M3 girişte (x=150) kontrol ters")
	var gaps: Array = []
	for x in range(80, 900, 40):
		for y in [288.0, 180.0, 90.0]:
			_place(Vector2(x, y))
			await physics_frame
			await physics_frame
			if not player.invert_x:
				gaps.append(Vector2(x, y))
	check(gaps.is_empty(), "M3 oda boyunca (zıplama dahil) hiç kopmaz", gaps.size())
	## Giriş satırı bir kez söylenir; okunurken oyuncu durur (her diyalogda olduğu gibi), kapanınca yürür.
	for i in 120:
		if dm.is_open:
			break
		await process_frame
	check(dm.is_open, "M3 giriş satırı söylenir")
	dm.clear()
	_place(Vector2(780, 288))
	await _wait(0.15)
	check(not dm.is_open, "M3 giriş satırı bir kez söylenir")
	inp.set_move_vector(Vector2(1, 0))
	await _wait(0.3)
	inp.set_move_vector(Vector2.ZERO)
	check(player.global_position.x < 775.0, "M3 sağ girdi sola yürütür (x=780)", player.global_position.x)
	gate.set_journal(true)
	await _wait(0.15)
	gate.set_journal(false)
	await _wait(0.1)
	check(player.invert_x, "M3 günlük açıp kapatınca sürer")
	for n in 2:
		_place(Vector2(200, 288))
		death.request_death(&"hazard")
		await _wait_rebirth()
		await _wait(0.1)
		dm.clear()
		check(rm.get_active_room_id() == &"mirrors_reverse" and player.invert_x, "M3 ölüm/doğuş %d sonrası sürer" % (n + 1), rm.get_active_room_id())
	await _enter(&"mirrors_gallery", &"default")
	check(not player.invert_x, "M3 odadan çıkınca kesin biter")
	await _wait(0.3)
	check(not player.invert_x, "M3 çıkıştan sonra geri gelmez")
	var fr0 := room_root.find_child("InvertZone", true, false).get_node_or_null("MirrorFrame") as CanvasLayer
	check(fr0 != null and not fr0.visible, "M3 çıkınca ayna çerçevesi kapanır")
	await _enter(&"mirrors_reverse", &"from_dual")
	check(player.invert_x, "M3 sağ kapıdan girişte de ters")
	## Ölümle başka odada doğma: ters kalmaz.
	rm.enter_room(&"mirrors_gallery", &"default", false)
	death.request_death(&"hazard")
	await _wait_rebirth()
	dm.clear()
	check(player.invert_x == (rm.get_active_room_id() == &"mirrors_reverse"), "M3 başka odada doğunca durum odaya uyar", rm.get_active_room_id())
	var zone := room_root.find_child("InvertZone", true, false)
	var frame := zone.get_node_or_null("MirrorFrame") if zone else null
	check(frame != null, "M3 oda genelinde ayna çerçevesi işareti var")
	if frame != null:
		var view := root.get_visible_rect().size
		var corners: Array = [false, false, false, false]
		for child in frame.get_children():
			if not child is Control:
				continue
			var q := (child as Control).get_global_rect()
			if q.size.x < 40.0 or q.size.y < 40.0:
				continue
			var left := absf(q.position.x) < 1.0
			var right := absf(q.end.x - view.x) < 1.0
			var top := absf(q.position.y) < 1.0
			var bottom := absf(q.end.y - view.y) < 1.0
			corners[0] = corners[0] or (left and top)
			corners[1] = corners[1] or (right and top)
			corners[2] = corners[2] or (left and bottom)
			corners[3] = corners[3] or (right and bottom)
		check(not corners.has(false), "M3 ayna kırığı çerçevesi dört köşeyi de sarar", [corners, view])
	var obj := String(load("res://scripts/story/campaign_objectives.gd").objective_for_room("mirrors_reverse"))
	check(obj.contains("ters"), "M3 hedef satırı terslikle uyumlu", obj)
	await _enter(&"awakening")


## ---------------------------------------------------------------- M4
func _test_m4() -> void:
	var room_root: Node = await _enter(&"mirrors_labyrinth")
	var steps: Array = []
	for v in room_root.get("invisible_platforms"):
		steps.append([v, "gizli"])
	for v in room_root.get("platforms"):
		steps.append([v, "görünür"])
	for i in steps.size():
		for j in range(i + 1, steps.size()):
			var a: Vector3 = steps[i][0]
			var b: Vector3 = steps[j][0]
			var over := minf(a.x + a.z, b.x + b.z) - maxf(a.x, b.x)
			if over > 0.0 and absf(a.y - b.y) < 60.0:
				check(false, "M4 basamaklar iç içe: %s %s / %s %s" % [steps[i][1], a, steps[j][1], b], over)
	steps.sort_custom(func(p, q): return p[0].x < q[0].x)
	check(steps.size() == 5, "M4 beş ayrı basamak", steps.size())
	## Gerçek fizik: her basamaktan sıradakine zıplanır, iki yönde.
	var chain: Array = [Vector3(200, 288, 100)]
	for s in steps:
		var v: Vector3 = s[0]
		if chain.size() > 1 and absf(v.x - chain[-1].x) < 60.0:
			continue
		chain.append(v)
	for i in range(chain.size() - 1):
		await _hop(chain[i], chain[i + 1])
	for i in range(chain.size() - 1, 0, -1):
		await _hop(chain[i], chain[i - 1])
	var thorn := room_root.find_child("BridgeThorn", true, false) as Node2D
	var last: Vector3 = chain[-1]
	check(thorn.global_position.x > last.x and thorn.global_position.x < last.x + last.z and absf(thorn.global_position.y - last.y) < 4.0,
		"M4 köprü dikeni son basamağın üstünde", [thorn.global_position, last])
	## Son boşluk bedenle kapanır ve geçilir.
	_place(Vector2(last.x + last.z - 30.0, last.y - 1.0))
	await _wait(0.15)
	dm.clear()
	thorn.on_interact(player)
	await process_frame
	dm.clear()
	await process_frame
	thorn.on_interact(player)
	for i in 240:
		await process_frame
		if death.is_dying:
			break
	await _wait_rebirth()
	dm.clear()
	await _wait(0.2)
	check(thorn.call("_bridge_exists"), "M4 beden köprü oldu")
	var plank := Vector3(thorn.anchor_x - thorn.bridge_plank_width * 0.5, thorn.anchor_y - 15.0, thorn.bridge_plank_width)
	await _hop(last, plank)
	await _hop(plank, Vector3(1080, 288, 60))
	await _hop(Vector3(1080, 288, 60), plank)
	await _hop(plank, last)


func _hop(a: Vector3, b: Vector3) -> void:
	var dir := signf((b.x + b.z * 0.5) - (a.x + a.z * 0.5))
	var x0 := a.x + a.z - 8.0 if dir > 0.0 else a.x + 8.0
	inp.clear_held_inputs()
	inp.set_move_vector(Vector2.ZERO)
	_place(Vector2(x0, a.y - 1.0))
	await _wait(0.12)
	var goal := b.x + minf(b.z * 0.5, 30.0) if dir > 0.0 else b.x + b.z - minf(b.z * 0.5, 30.0)
	inp.set_move_vector(Vector2(dir, 0))
	inp.press_jump()
	var ok := false
	for i in 120:
		await physics_frame
		if (goal - player.global_position.x) * dir <= 0.0:
			inp.set_move_vector(Vector2.ZERO)
		if death.is_dying:
			break
		var px := player.global_position.x
		if i > 6 and player.is_on_floor() and px > b.x - 8.0 and px < b.x + b.z + 8.0 and absf(player.global_position.y - b.y) < 6.0:
			ok = true
			break
	inp.set_move_vector(Vector2.ZERO)
	inp.release_jump()
	check(ok, "M4 zıplama %d→%d" % [int(a.x), int(b.x)], player.global_position)
	if death.is_dying:
		await _wait_rebirth()
		dm.clear()


## ---------------------------------------------------------------- M5
func _prep_final() -> void:
	em.reset_for_smoke()
	pm.mark_solved(&"core_seal")
	gs.set_world_flag(&"seal_shard_1", true)
	gs.set_world_flag(&"seal_shard_2", true)
	gs.player_progress_knowledge["ability_soul_slash"] = true
	gs.set_shilda_named(true)


func _drain(sec: float) -> void:
	var t := 0.0
	while t < sec:
		if dm.is_open:
			dm.advance()
		await _wait(0.05)
		t += 0.05


func _test_m5() -> void:
	var objectives: GDScript = load("res://scripts/story/campaign_objectives.gd")
	_prep_final()
	var room_root: Node = await _enter(&"core")
	var crystal := room_root.find_child("CoreCrystal", true, false)
	if crystal == null:
		crystal = get_first_node_in_group("core_crystal")
	var defense := get_first_node_in_group("core_defense")
	var before := String(objectives.objective_for_room("core"))
	crystal.on_interact(player)
	await _drain(0.6)
	check(defense.is_active() and defense.shade_count() == 4, "M5 dokunuş son dalgayı başlatır", defense.shade_count())
	defense.debug_clear_wave()
	check(pm.is_solved(&"core_defense"), "M5 dalga bitti, savunma çözüldü")
	crystal.on_interact(player)
	await process_frame
	check(em.current == em.Ending.NONE and not (crystal.has_method("is_ready_for_final") and crystal.is_ready_for_final()),
		"M5 ruhlar toplanırken dokunuş finali başlatmaz", em.current)
	await _drain(2.0)
	check(em.current == em.Ending.NONE, "M5 dalga bitince final kendiliğinden BAŞLAMAZ", em.current)
	if em.current != em.Ending.NONE:
		return
	check(crystal.has_method("is_ready_for_final") and crystal.is_ready_for_final(), "M5 kristal son dokunuşa hazır")
	var after := String(objectives.objective_for_room("core"))
	check(after != before and after.length() <= 70, "M5 HUD hedefi yeni adımı söyler", after)
	var hint: Dictionary = pm.journal_hint_for_room(&"core")
	check(String(hint.get("body", "")).contains("kristal"), "M5 günlük ipucu yeni adımı anlatır", hint)
	## Kaydet / çık / yükle.
	check(sm.save_game() != false, "M5 dalga sonrası kayıt")
	OS.set_environment("TORIMON_FRESH", "0")
	sm.reset_all_runtime_state()
	var loaded: Variant = sm.load_game()
	OS.set_environment("TORIMON_FRESH", "1")
	await _boot()
	em.reset_for_smoke()
	await _enter(&"core")
	crystal = get_first_node_in_group("core_crystal")
	defense = get_first_node_in_group("core_defense")
	check(loaded != false and pm.is_solved(&"core_defense"), "M5 yüklemede dalga çözülü kalır", loaded)
	check(crystal.has_method("is_ready_for_final") and crystal.is_ready_for_final(), "M5 yüklemeden sonra kristal hazır")
	check(em.current == em.Ending.NONE, "M5 yükleme finali başlatmaz")
	_place(crystal.global_position + Vector2(-20, 0))
	await _wait(0.2)
	check(player.get_interaction_target() == crystal, "M5 kristale dokunulabilir", player.get_interaction_target())
	crystal.on_interact(player)
	for i in 60:
		await process_frame
		if em.current != em.Ending.NONE:
			break
	check(em.current == em.Ending.PART_ONE, "M5 son dokunuş finali başlatır", em.current)


## ---------------------------------------------------------------- Görüntü
func _shot(out: String, label: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out.path_join(label + ".png"))


func _capture(out: String) -> void:
	DirAccess.make_dir_recursive_absolute(out)
	var room_root: Node = await _enter(&"awakening")
	_place(Vector2(720, 288))
	await _wait(1.0)
	await _shot(out, "m2_awakening_far")
	var t: Node2D = _thorns(room_root)[0]
	_place(Vector2(758, 288))
	await _wait(0.6)
	await _shot(out, "m2_awakening_near")
	t.on_interact(player)
	await _wait(0.8)
	await _shot(out, "m2_awakening_warn")
	dm.clear()
	await process_frame
	t.on_interact(player)
	for i in 14:
		await _wait(0.07)
		await _shot(out, "m2_strike_%02d" % i)
	await _wait_rebirth()
	dm.clear()
	for id in [&"awakening_balcony", &"mirrors_labyrinth"]:
		room_root = await _enter(id)
		var th: Node2D = _thorns(room_root)[0]
		_place(th.global_position + Vector2(-26, -1))
		await _wait(1.0)
		await _shot(out, "m2_%s" % id)
	await _enter(&"mirrors_reverse")
	await _wait(0.8)
	await _shot(out, "m3_entry")
	_place(Vector2(700, 288))
	await _wait(1.0)
	await _shot(out, "m3_right")
	_prep_final()
	await _enter(&"core")
	_place(Vector2(440, 288))
	await _wait(0.8)
	await _shot(out, "m5_before")
	var defense := get_first_node_in_group("core_defense")
	defense.start()
	await _wait(0.5)
	defense.debug_clear_wave()
	for i in 6:
		await _wait(0.35)
		await _shot(out, "m5_after_%d" % i)
	dm.clear()
	await _wait(0.6)
	await _shot(out, "m5_ready")
