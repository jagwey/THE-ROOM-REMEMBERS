extends SceneTree
## v1.23 aynalar denetimi: yansıma, %50 kuralı, camda kalanlar, bir kezlik konuşmalar.
## ~/.cache/trr_qa/bin/trr v3 test v123_mirror_audit.gd

const Dwellers := preload("res://scripts/world/mirror_dwellers.gd")
const ROOMS: Array[StringName] = [&"mirrors_reverse", &"mirrors_gallery", &"mirrors_unbroken", &"mirrors_labyrinth", &"mirrors_shrine", &"mirrors_1927"]
## Yalnız bir bölümü koşmak için: -- mirrors_gallery,rule
const DT := 1.0 / 30.0

## Autoload adları derlenmiş olsun diye çalışırken yüklenir.
var Glass: GDScript
var Talk: GDScript
var failures := 0
var checks := 0
var gs: Node
var cm: Node
var dm: Node
var gate: Node
var rooms: Node
var glass: Node2D
var player: Node2D


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	call_deferred("_run")


func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", what)


func _quiet() -> void:
	dm.clear()
	gate.set_story(false)


## Camı elle adımla: gerçek zamandan bağımsız; kamera her adımda oyuncuya oturtulur.
func _step(seconds: float, vx: float = 0.0) -> void:
	for i in int(ceilf(seconds / DT)):
		if vx != 0.0:
			player.global_position.x += vx * DT
			_aim()
		glass.call("_process", DT)
		if i % 30 == 29:
			await process_frame


func _aim() -> void:
	var cam := root.get_viewport().get_camera_2d()
	cam.call("snap_to_target")
	cam.force_update_scroll()


func _enter(id: StringName) -> void:
	rooms.call("enter_room", id, &"default")
	await create_timer(0.5).timeout
	_quiet()
	var room: Node = rooms.call("get_active_room_root")
	var auto := room.get_node_or_null("MirrorGlass")
	if auto == null:
		print("NOTE %s: MirrorGlass otomatik takılı değil, denetim ekledi" % id)
	_check(auto != null, "%s MirrorGlass takılı" % id)
	glass = Glass.attach(room)
	_check(Glass.attach(room) == glass, "%s attach tekrarında ikinci düğüm yok" % id)
	glass.set_process(false)
	player = get_first_node_in_group("player") as Node2D
	player.set_physics_process(false)
	player.set_process(false)
	(player.get_node("AnimatedSprite2D") as AnimatedSprite2D).pause()
	## Düşman/tuzak ölçümü bozmasın (lanet, ölüm). Cam elle adımlandığı için etkilenmez.
	room.process_mode = Node.PROCESS_MODE_DISABLED
	root.get_viewport().get_camera_2d().set_physics_process(false)


func _place(x: float, facing: float) -> void:
	player.global_position = Vector2(x, 288)
	(player.get_node("AnimatedSprite2D") as AnimatedSprite2D).flip_h = facing < 0.0
	for key in ["facing", "_facing"]:
		if key in player:
			player.set(key, facing)
	_aim()
	await process_frame
	_aim()


func _visible_area() -> float:
	var sum := 0.0
	for pane in glass.get("_panes"):
		for origin in glass.pane_origins(pane):
			for part in glass.clip_to_glass(pane, origin, glass._reflection_quad(pane, origin)):
				sum += Glass._area(part)
	return sum


func _run() -> void:
	Glass = load("res://scripts/world/mirror_glass.gd")
	Talk = load("res://scripts/world/mirror_talk.gd")
	gs = root.get_node("GameState")
	cm = root.get_node("CurseManager")
	dm = root.get_node("DialogueManager")
	gate = root.get_node("UiGate")
	rooms = root.get_node("RoomManager")
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.8).timeout
	_quiet()
	for kind in Dwellers.ROWS:
		var widths := {}
		for row in Dwellers.ROWS[kind]:
			widths[String(row).length()] = true
		_check(widths.size() == 1, "%s satırları eşit genişlikte" % kind)
	var args := OS.get_cmdline_user_args()
	var only: PackedStringArray = String(args[0]).split(",", false) if args.size() > 0 else PackedStringArray()
	for id in ROOMS:
		if only.is_empty() or only.has(String(id)):
			await _test_room(id)
	if only.is_empty() or only.has("keeper"):
		await _test_keeper()
	if only.is_empty() or only.has("rule"):
		await _test_rule()
	_test_talks()
	print("MIRROR AUDIT checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)


func _test_room(id: StringName) -> void:
	Glass.reset_state()
	cm.set_curse(20.0)
	gs.player_progress_knowledge.erase("mirror_vanish_seen")
	await _enter(id)
	## Önceki turlar söz açıp katmanı kapatmasın; söz ayrı sınanır.
	for r in ROOMS:
		gs.player_progress_knowledge["mirror_talk_" + String(r)] = true
	var width := float(rooms.call("get_active_room_root").get("bounds").size.x)
	var seen_at := 0
	var spill := 0
	var stops := 0
	var x := 60.0
	while x < width - 40.0:
		await _place(x, 1.0)
		await _step(0.2)
		stops += 1
		for pane in glass.get("_panes"):
			for origin in glass.pane_origins(pane):
				var poly := PackedVector2Array()
				for p in pane["poly"]:
					poly.append(p + origin)
				for part in glass.clip_to_glass(pane, origin, glass._reflection_quad(pane, origin)):
					var outside := 0.0
					for rest in Geometry2D.clip_polygons(part, poly):
						outside += Glass._area(rest)
					if outside > 1.0:
						spill += 1
		if glass.is_reflection_on_glass():
			seen_at += 1
		x += 60.0
	_check(spill == 0, "%s yansıma cam dışına taşmıyor (%d)" % [id, spill])
	_check(seen_at >= 2, "%s yansıma en az iki durakta görünüyor (%d/%d)" % [id, seen_at, stops])
	## Kare ve yön canlı figürden.
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	await _place(width * 0.5, -1.0)
	await _step(0.6)
	var shown: Dictionary = glass.get("_shown")
	_check(bool(shown["flip"]) and shown["tex"] == sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame), "%s kare/yön aynı" % id)
	## Camda kalanlar: koşul sağlanınca belirir, üstüne yürünce çekilir.
	var groups: Array = glass.get("_groups")
	_check(not groups.is_empty(), "%s camda biri var" % id)
	for gi in groups.size():
		var g: Dictionary = groups[gi]
		var found := false
		for sx in range(80, int(width) - 60, 60):
			for f in [1.0, -1.0]:
				if found:
					break
				await _place(float(sx), f)
				g["alpha"] = 0.0
				g["cooldown"] = 0.0
				g["approach"] = 0.0
				g["armed"] = 0.0
				g["leaving"] = false
				_check(float(g["alpha"]) == 0.0, "%s küme %d baştan görünmez" % [id, gi])
				await _step(6.0)
				if float(g["alpha"]) > 0.9:
					found = true
					var dir := signf(float(g["x"]) - player.global_position.x)
					print("INFO %s küme %d (%s) x=%d yön=%d uzaklık=%d" % [id, gi, g["rule"], sx, int(f), int(absf(float(g["x"]) - sx))])
					await _step(1.4, 90.0 * dir)
					_check(float(g["alpha"]) < 0.1, "%s küme %d üstüne yürününce çekiliyor (%.2f)" % [id, gi, float(g["alpha"])])
			if found:
				break
		_check(found, "%s küme %d görünebiliyor" % [id, gi])
	_quiet()


func _test_rule() -> void:
	Glass.reset_state()
	cm.set_curse(20.0)
	gs.player_progress_knowledge.erase("mirror_vanish_seen")
	gs.player_progress_knowledge.erase("mirror_return_seen")
	gs.player_progress_knowledge["mirror_talk_mirrors_shrine"] = true ## Sunak konuşması aşağıda ayrıca denenir.
	var heard: Array[String] = []
	var hear := func(_s: String, t: String) -> void: heard.append(t.replace("\n", " "))
	dm.line_shown.connect(hear)
	await _enter(&"mirrors_shrine")
	var spot := -1.0
	for sx in range(80, 900, 20):
		await _place(float(sx), 1.0)
		await _step(0.2)
		if glass.is_reflection_on_glass():
			spot = sx
			break
	_check(spot > 0.0 and _visible_area() > 200.0, "yansıma görünür (alan %.0f)" % _visible_area())
	_check(is_equal_approx(float(glass.strength), 1.0), "%20 lanette tam güç")
	var low: float = glass.reflection_delay()
	cm.set_curse(49.0)
	_check(glass.reflection_delay() > low + 0.1, "lanet arttıkça gecikme uzuyor")
	cm.set_curse(50.0)
	await _step(0.3)
	_check(not Glass.is_reflection_absent(), "tam %50'de yansıma var")
	cm.set_curse(51.0)
	await _step(0.3)
	_check(int(glass.phase) == Glass.Phase.FROZEN and is_equal_approx(float(glass.strength), 1.0), "önce donuyor")
	var frozen: Vector2 = glass.get("_shown")["pos"]
	await _step(0.2, 60.0)
	_check((glass.get("_shown")["pos"] as Vector2).is_equal_approx(frozen), "donmuşken izlemiyor")
	await _step(0.5)
	_check(float(glass.strength) > 0.0 and float(glass.strength) < 1.0, "kademeli siliniyor (%.2f)" % float(glass.strength))
	await _step(1.6)
	_check(is_zero_approx(float(glass.strength)), "sonunda yok")
	_check(bool(gs.player_progress_knowledge.get("mirror_vanish_seen", false)) and dm.is_open, "ilk kayboluşta Noroi tepki veriyor")
	_check(heard == ["Camdaki yansımam durdu, sonra silinip gitti."], "silinmeyi izleyen doğru cümleyi duyuyor: %s" % [heard])
	_quiet()
	var flips := 0
	var was: bool = Glass.is_reflection_absent()
	for i in 20:
		cm.set_curse(49.0 if i % 2 == 0 else 51.0)
		await _step(0.1)
		if Glass.is_reflection_absent() != was:
			flips += 1
			was = not was
	_check(flips == 0, "%49–51 arası titreme yok")
	_check(not dm.is_open and heard.size() == 1, "tepki tekrar etmiyor")
	cm.set_curse(40.0)
	await _step(1.6)
	_check(is_equal_approx(float(glass.strength), 1.0), "%50 altına inince dönüyor")
	await _place(spot, 1.0)
	await _step(0.8)
	_check(bool(gs.player_progress_knowledge.get("mirror_return_seen", false)), "dönüş sözü bir kez")
	_check(heard.back() == "Yansımam geri geldi." and heard.size() == 2, "dönüşte doğru cümle: %s" % [heard])
	dm.line_shown.disconnect(hear)
	_quiet()
	## Cam önünde beklemek sunak konuşmasını bir kez açar.
	gs.player_progress_knowledge.erase("mirror_talk_mirrors_shrine")
	await _step(3.0)
	_check(dm.is_open, "sunakta beklemek konuşmayı açıyor")
	_quiet()
	## Maliyet: 600 adım.
	var t0 := Time.get_ticks_usec()
	for i in 600:
		glass.call("_process", DT)
		for pane in glass.get("_panes"):
			for origin in glass.pane_origins(pane):
				glass.clip_to_glass(pane, origin, glass._reflection_quad(pane, origin))
	print("INFO maliyet ~%.3f ms/kare" % (float(Time.get_ticks_usec() - t0) / 600000.0))


## Uçtan uca: Shilda'yla etkileşim odanın sözünü bir kez açar; 1927'de söz camdan başlar.
func _test_keeper() -> void:
	gs.player_progress_knowledge["shilda_named"] = true
	if gs.has_method("reveal_shilda_name"):
		gs.call("reveal_shilda_name")
	print("INFO adı biliniyor mu: ", gs.is_shilda_named())
	var spoken: Array[String] = []
	dm.line_shown.connect(func(_s: String, t: String) -> void: spoken.append(t.replace("\n", " ")))
	for id in [&"mirrors_gallery", &"mirrors_labyrinth"]:
		Glass.reset_state()
		cm.set_curse(20.0)
		gs.player_progress_knowledge.erase("mirror_talk_" + String(id))
		await _enter(id)
		var keeper := get_first_node_in_group("keeper")
		var want := String(Talk.lines_for(String(id), false, false)[0][1])
		for round_no in 2:
			spoken.clear()
			keeper.call("on_interact", player)
			for i in 40:
				await process_frame
				if dm.is_open:
					dm.advance()
			var hit := spoken.has(want)
			_check(hit == (round_no == 0), "%s Shilda sözü tur %d: %s" % [id, round_no + 1, str(spoken)])
			_quiet()
			for i in 5:
				await process_frame
	Glass.reset_state()
	gs.player_progress_knowledge.erase("mirror_talk_mirrors_1927")
	await _enter(&"mirrors_1927")
	await _place(330.0, 1.0)
	await _step(5.0)
	_check(dm.is_open, "1927: beklerken dokuz kişi belirince söz başlıyor")
	_quiet()


func _test_talks() -> void:
	var all := {}
	for id in ROOMS:
		for absent in [false, true]:
			for seen in [false, true]:
				var lines: Array = Talk.lines_for(String(id), absent, seen)
				_check(not lines.is_empty() or (id == &"mirrors_reverse" and absent), "%s sözü var" % id)
				for l in lines:
					var key := String(l[1])
					if all.has(key) and all[key] != id:
						_check(false, "tekrar eden satır: %s" % key)
					all[key] = id
		var flag: String = Talk.FLAG_PREFIX + String(id)
		gs.player_progress_knowledge[flag] = true
		_check(not Talk.play(String(id), false), "%s ikinci kez söylenmiyor" % id)
	var src := FileAccess.get_file_as_string("res://scripts/keeper/keeper_controller.gd")
	_check(not src.contains("Aynalara uzun bakma"), "eski tekrar satırı kalktı")
