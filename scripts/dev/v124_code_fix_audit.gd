extends SceneTree
## Kod inceleme düzeltmeleri (docs/qa/night_2026-12-24): dönüşte saldırı yönü, koşu mesafesi ve adım teması,
## taş teması/sınırı, savaşta ipucu = E = dokunma hedefi, taşırken kol katmanı, kapalı kapının üstü.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/v124_code_fix_audit.gd
const FLOOR_Y := 288.0
const RUN_ROOM := &"experiment_intake"
const GATE_ROOMS := [&"experiment_intake", &"decay_weight", &"mirrors_gallery",
	&"awakening", &"decay_greenhouse", &"decay_garden", &"experiment_cells", &"decay_vines"]
const SOLVE_RECORD_ROOMS := [&"experiment_quarantine", &"mirrors_1927", &"decay_garden"]
## Ayak bandı: karenin alt kenarından bu oran kadar piksel (229 px dokuda 6 px).
const FOOT_BAND := 6.0 / 229.0
## Çizimden ölçülen ayak süpürmesi ile tablo arasındaki pay (ayak bandı ölçümü ±birkaç px kaba).
const ART_TOLERANCE := 0.25

var failures := 0
var gate: Node
var dm: Node
var rm: Node
var sm: Node
var inp: Node
var gs: Node
var hud: Node
var player: CharacterBody2D


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_TOUCH_UI", "1")
	_run.call_deferred()


func check(ok: bool, label: String, detail: Variant = "") -> void:
	print("V124F ", "PASS " if ok else "FAIL ", label, " ", detail)
	if not ok:
		failures += 1


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


## n fizik adımı; diyalog ve hikâye kilidi ölçümü bölmesin.
func _tick(n: int = 1) -> void:
	for i in n:
		if dm.is_open:
			dm.clear()
		gate.set_story(false)
		await physics_frame


func _move(dir: float) -> void:
	inp.set_move_vector(Vector2(dir, 0.0))


func _place(x: float, facing: float = 1.0, y: float = FLOOR_Y) -> void:
	_move(0.0)
	player.global_position = Vector2(x, y)
	player.velocity = Vector2.ZERO
	player.face_direction(facing)
	await _tick(12)


func _enter(id: StringName) -> Node:
	inp.clear_held_inputs()
	rm.enter_room(id, &"default", false)
	await _wait(0.4)
	dm.clear()
	gate.set_story(false)
	await _wait(0.2)
	return (rm._rooms[id] as Dictionary)["root"]


func _stone_in(room: Node) -> CharacterBody2D:
	for s in get_nodes_in_group("weight_stone"):
		if room.is_ancestor_of(s):
			return s
	return null


## Bölüm seçimi: `-- only=gait,stone`. Seçim yoksa hepsi koşar.
func _wants(part: String) -> bool:
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if a.begins_with("only="):
			return part in a.trim_prefix("only=").split(",")
	return true


func _run() -> void:
	sm = root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("V124F SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	gate = root.get_node("UiGate")
	dm = root.get_node("DialogueManager")
	rm = root.get_node("RoomManager")
	inp = root.get_node("MobileInputManager")
	gs = root.get_node("GameState")
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.5)
	dm.clear()
	gate.set_story(false)
	player = current_scene.get_node("Player")
	hud = get_first_node_in_group("hud")
	if _wants("turn"):
		await _test_turn_attack()
	if _wants("pose"):
		await _test_run_pose_kept()
	if _wants("gait"):
		_test_gait_art(&"run", player.RUN_BOUNDARIES, player.RUN_CONTACT_FRAMES)
		_test_gait_art(&"carry_run", player.CARRY_RUN_BOUNDARIES, player.CARRY_RUN_CONTACT_FRAMES)
		await _test_run_cycle()
	if _wants("stone"):
		await _test_stone_contact()
		await _test_stone_limit()
	if _wants("arm"):
		await _test_carry_arm()
	if _wants("combat"):
		await _test_combat_target()
		await _test_solve_records()
	if _wants("gate"):
		await _test_gate_height()
	sm.delete_all_save_files()
	print("V124F DONE failures=", failures)
	quit(1 if failures else 0)


# --- 1) Dönüşte saldırı --------------------------------------------------------

func _test_turn_attack() -> void:
	await _enter(RUN_ROOM)
	for inverted in [false, true]:
		player.invert_x = inverted
		var sgn := -1.0 if inverted else 1.0
		for old_dir in [1.0, -1.0]:
			for frames_after in [0, 2]:
				var tag := "%s%d kare sonra, %s" % ["ters eksen, " if inverted else "", frames_after, "sağ→sol" if old_dir > 0.0 else "sol→sağ"]
				await _place(400.0, old_dir)
				_move(old_dir * sgn)
				await _tick(20)
				_move(-old_dir * sgn)
				await _tick(frames_after)
				if frames_after > 0:
					check(player.get_facing() == old_dir and player.sprite.animation == &"run", "fren sırasında yüz kayma yönünde (%s)" % tag, player.get_facing())
				inp.attack_pressed.emit()
				await _tick(2)
				check(player._state == &"attack" and player.get_facing() == -old_dir and signf(player.attack_area.position.x) == -old_dir,
					"dönüşte saldırı basılan yöne (%s)" % tag, [player.get_facing(), player.attack_area.position.x])
				## Salınım başladıktan sonra girdi değişse de yön sabit.
				_move(old_dir * sgn)
				var swing_facing: float = player.get_facing()
				var steady := true
				for i in 60:
					if player._state != &"attack":
						break
					steady = steady and player.get_facing() == swing_facing
					await _tick()
				check(steady, "salınım boyunca yön değişmez (%s)" % tag)
				_move(0.0)
				await _tick(30)
	player.invert_x = false
	## Kombo: sonraki salınım kendi başında yeniden nişan alır.
	await _place(400.0, 1.0)
	inp.attack_pressed.emit()
	await _tick(4)
	_move(-1.0)
	inp.attack_pressed.emit()
	var first_facing: float = player.get_facing()
	for i in 60:
		if player._combo == 1:
			break
		await _tick()
	await _tick()
	check(first_facing == 1.0 and player._combo == 1 and player.get_facing() == -1.0, "kombonun ikinci salınımı yeni yöne", [first_facing, player.get_facing()])
	_move(0.0)
	await _tick(50)
	await _place(400.0, -1.0)
	inp.attack_pressed.emit()
	await _tick(2)
	check(player.get_facing() == -1.0, "yön basılı değilken saldırı baktığı yöne")
	await _tick(50)


## Koşarken saldırı/atılma bitince ilk karede koşu görünmeli; araya duruş karesi girmesin.
func _test_run_pose_kept() -> void:
	await _enter(RUN_ROOM)
	for action in [&"attack", &"dash"]:
		for dir in [1.0, -1.0]:
			for held in [true, false]:
				await _place(400.0, dir)
				await _tick(40)
				_move(dir)
				await _tick(20)
				if action == &"attack":
					inp.attack_pressed.emit()
				else:
					inp.dash_pressed.emit()
				await _tick(2)
				var started: bool = player._state == action
				if not held:
					_move(0.0)
				for i in 90:
					if player._state != action:
						break
					await _tick()
				var want := &"run" if held or action == &"dash" else &"idle"
				check(started and player.is_on_floor() and player.sprite.animation == want,
					"%s bitince ilk kare %s (yön %d, tuş %s)" % [action, want, int(dir), "basılı" if held else "bırakıldı"],
					[started, player._state, player.sprite.animation])
				_move(0.0)
				await _tick(30)


# --- 7) Koşu: tablo ↔ çizim ↔ gerçek yol ----------------------------------------

## Karenin en alt bandındaki ayak: [orta x (dünya px), yerde mi hesabı için alt kenar (dünya px)].
func _foot(tex: Texture2D) -> Vector2:
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	var used := img.get_used_rect()
	var band := maxi(2, roundi(img.get_height() * FOOT_BAND))
	var lo := used.end.x
	var hi := used.position.x
	for y in range(used.end.y - band, used.end.y):
		for x in range(used.position.x, used.end.x):
			if img.get_pixel(x, y).a > 0.5:
				lo = mini(lo, x)
				hi = maxi(hi, x)
	return Vector2((lo + hi) * 0.5, used.end.y) * (tex.get_width() / float(img.get_width()))


## Ayak öne sıçradığı karede yere basar; sonraki yer karelerinde gövdeye göre geriye süpürülür.
func _test_gait_art(anim: StringName, bounds: Array, contacts: Array) -> void:
	var sf: SpriteFrames = player.sprite.sprite_frames
	var n := sf.get_frame_count(anim)
	check(bounds.size() == n + 1, "%s tablosu kare sayısıyla uyumlu" % anim, [bounds.size(), n])
	if bounds.size() != n + 1:
		return
	var feet: Array[Vector2] = []
	var ground := 0.0
	for i in n:
		feet.append(_foot(sf.get_frame_texture(anim, i)))
		ground = maxf(ground, feet[i].y)
	var touchdowns: Array = []
	var art := 0.0
	var table := 0.0
	for i in n:
		var next := (i + 1) % n
		if feet[next].y > ground - 1.0 and feet[next].x > feet[i].x:
			touchdowns.append(next)
		elif feet[i].y > ground - 1.0 and feet[next].y > ground - 1.0:
			art += feet[i].x - feet[next].x
			table += float(bounds[i + 1]) - float(bounds[i])
	touchdowns.sort()
	check(touchdowns == contacts, "%s adım sesi kareleri çizimdeki temas kareleri" % anim, [touchdowns, contacts])
	check(table > 0.0 and absf(art / table - 1.0) <= ART_TOLERANCE, "%s mesafe tablosu çizimdeki ayak süpürmesine uyuyor" % anim, "çizim=%.1f tablo=%.1f" % [art, table])


func _test_run_cycle() -> void:
	var room := await _enter(RUN_ROOM)
	_stone_in(room).global_position.x = _stone_in(room).max_x
	var bounds: Array = player.RUN_BOUNDARIES
	var cycle := float(bounds[-1])
	var tick_px: float = player.SPEED / Engine.physics_ticks_per_second
	var am: Node = root.get_node("AudioManager")
	await _place(90.0)
	_move(1.0)
	await _tick(16)
	var prev: int = player.sprite.frame
	var foot: bool = am._foot_alt
	var wraps: Array[float] = []
	var heard: Array = []
	var frame_x := -1.0
	var worst := 0.0
	var skipped := false
	for i in 260:
		await _tick()
		if player.global_position.x > 640.0:
			break
		var f: int = player.sprite.frame
		var x := player.global_position.x
		if am._foot_alt != foot:
			foot = am._foot_alt
			if not heard.has(f):
				heard.append(f)
		if f == prev:
			continue
		skipped = skipped or f != (prev + 1) % (bounds.size() - 1)
		if frame_x >= 0.0:
			worst = maxf(worst, absf(x - frame_x - (float(bounds[prev + 1]) - float(bounds[prev]))))
		frame_x = x
		if f == 0:
			wraps.append(x)
		prev = f
	_move(0.0)
	heard.sort()
	var cycles := wraps.size() - 1
	var real := (wraps[-1] - wraps[0]) / cycles if cycles > 0 else -1.0
	check(cycles >= 2 and absf(real - cycle) <= tick_px / maxf(cycles, 1.0) + 0.1, "bir koşu döngüsünün gerçek yolu = tablo", "yol=%.2f tablo=%.2f döngü=%d" % [real, cycle, cycles])
	check(not skipped and worst <= tick_px + 0.1, "her koşu karesi tablodaki yol kadar sürer", "en büyük sapma=%.2f px (adım %.2f)" % [worst, tick_px])
	check(heard == player.RUN_CONTACT_FRAMES, "adım sesi yalnız temas karelerinde duyulur", heard)
	await _tick(20)


# --- 5) Taş teması ve sınırı -----------------------------------------------------

func _test_stone_contact() -> void:
	var room := await _enter(&"decay_weight")
	var stone := _stone_in(room)
	var start := stone.global_position.x
	await _place(start - 110.0)
	_move(1.0)
	var contact := -1.0
	for i in 90:
		await _tick()
		if absf(stone.global_position.x - start) > 0.1:
			contact = stone.global_position.x - player.global_position.x
			break
	await _tick(12)
	var sf: SpriteFrames = player.sprite.sprite_frames
	check(player.sprite.animation == &"push", "taş ilerlerken itme pozu", player.sprite.animation)
	## Avuç ucu itme karelerinden ölçülür: taşın kenarı avuçtan en çok birkaç piksel uzakta hareket etmeli.
	var palm := 0.0
	for i in sf.get_frame_count(&"push"):
		var tex := sf.get_frame_texture(&"push", i)
		var img := tex.get_image()
		palm = maxf(palm, img.get_used_rect().end.x * tex.get_width() / float(img.get_width()) - tex.get_width() * 0.5)
	var look := stone.find_children("*", "Sprite2D", true, false)[0] as Sprite2D
	var expected := look.get_rect().size.x * absf(look.global_scale.x) * 0.5 + palm
	check(contact > 0.0 and absf(contact - expected) <= 6.0, "taş avuç değince ilerler", "mesafe=%.1f beklenen=%.1f" % [contact, expected])
	_move(0.0)
	await _tick(20)


func _test_stone_limit() -> void:
	var room := await _enter(RUN_ROOM)
	var stone := _stone_in(room)
	var old_min: float = stone.min_x
	var old_max: float = stone.max_x
	stone.min_x = 500.0
	stone.max_x = 500.0
	stone.global_position.x = 500.0
	await _tick(4)
	for dir in [1.0, -1.0]:
		var side := "sağa" if dir > 0.0 else "sola"
		await _place(500.0 - dir * 90.0, dir)
		_move(dir)
		var pushed := false
		for i in 90:
			await _tick()
			pushed = pushed or player.is_pushing() or player.sprite.animation == &"push"
		var gap: float = (stone.global_position.x - player.global_position.x) * dir
		check(not pushed, "sınırdaki taş itiliyor sayılmaz (%s)" % side)
		check(gap > stone.half_width, "oyuncu sınırdaki taşın içinden yürümez (%s)" % side, gap)
		check(absf(player.velocity.x) < 1.0 and player.sprite.animation == &"idle", "taşa dayanınca yerinde koşmaz (%s)" % side, player.sprite.animation)
		## Sıkışma yok: geri dönebilir, üstünden atlayabilir, taşın içinden çıkabilir.
		var at := player.global_position.x
		_move(-dir)
		await _tick(25)
		check((at - player.global_position.x) * dir > 30.0, "taştan geri dönebilir (%s)" % side, player.global_position.x - at)
		await _place(500.0 - dir * 44.0, dir)
		_move(dir)
		await _tick(6)
		player._on_jump()
		await _tick(70)
		player._on_jump_released()
		check((player.global_position.x - 500.0) * dir > stone.half_width, "taşın üstünden atlayabilir (%s)" % side, player.global_position.x)
		await _place(500.0 - dir * 6.0, dir)
		_move(-dir)
		await _tick(25)
		check((500.0 - player.global_position.x) * dir > 40.0, "taşla üst üsteyken çıkabilir (%s)" % side, player.global_position.x)
	## Kucağında beden varken de taşın öbür yanına geçilebilir.
	await _place(430.0)
	var c := _spawn_corpse(room, 436.0)
	await _tick(4)
	c.pick_up(player)
	await _tick(4)
	await _place(456.0)
	_move(1.0)
	await _tick(6)
	player._on_jump()
	await _tick(80)
	player._on_jump_released()
	check(player.is_carrying() and player.global_position.x > 500.0 + stone.half_width, "bedenle taşın üstünden atlayabilir", player.global_position.x)
	_move(0.0)
	c.on_interact(player)
	await _tick(20)
	if is_instance_valid(c):
		c.queue_free()
	stone.min_x = old_min
	stone.max_x = old_max
	stone.reset_to_start()
	await _tick(4)


# --- 3-4) Taşırken kol katmanı -----------------------------------------------------

func _spawn_corpse(room: Node, x: float) -> Node2D:
	var c: Node2D = (load("res://scenes/world/corpse.tscn") as PackedScene).instantiate()
	room.add_child(c)
	c.call("setup_from_data", {"id": "v124f", "room": String(rm.get_active_room_id()), "position": {"x": x, "y": FLOOR_Y}, "echo_id": "v124f", "life_index": 1})
	return c


## Kol katmanı bu gövde karesinin kendisiyle eşleşiyor mu.
func _arm_ok(want: StringName) -> bool:
	var arm: AnimatedSprite2D = player._carry_arm
	var body: AnimatedSprite2D = player.sprite
	return arm.visible and arm.animation == want and arm.flip_h == body.flip_h \
		and arm.frame == clampi(body.frame, 0, arm.sprite_frames.get_frame_count(want) - 1)


func _test_carry_arm() -> void:
	var room := await _enter(&"decay_weight")
	await _place(230.0)
	var c := _spawn_corpse(room, 240.0)
	await _tick(6)
	c.pick_up(player)
	await _tick(20)
	check(player.is_carrying() and _arm_ok(&"idle"), "taşırken durma kolu", [player.sprite.animation, player._carry_arm.animation])
	_move(1.0)
	await _tick(25)
	check(player.sprite.animation == &"carry_run" and _arm_ok(&"run"), "taşırken koşu kolu", [player.sprite.animation, player._carry_arm.animation])
	gs.hearts = gs.max_hearts
	player._hurt_cooldown = 0.0
	var hit: bool = player.receive_hazard_hit(player.global_position.x + 20.0)
	await _tick(2)
	## Gövde karesi değişince kol en çok bir fizik adımı geriden gelir; iki adım üst üste uyumsuzluk = donma.
	var frozen := 0
	var seen := 0
	var late := false
	for i in 14:
		if player._stagger_timer > 0.0 and player.sprite.animation == &"hurt":
			seen += 1
			var ok := _arm_ok(&"idle")
			if late and not ok:
				frozen += 1
			late = not ok
		await _tick()
	check(hit and player.is_carrying() and seen > 5 and frozen == 0, "hasar alınca kol gövdeyle değişir", "bakılan kare=%d takılan=%d" % [seen, frozen])
	_move(0.0)
	await _tick(25)
	player._start_action_pose(&"soul_cast", player.SOUL_CAST_POSE_SEC)
	await _tick(4)
	check(player.sprite.animation == &"soul_cast" and _arm_ok(&"idle"), "ruh dalgasında kol gövdeye yakın", [player.sprite.animation, player._carry_arm.animation])
	await _tick(30)
	player.sprite.play(&"walk")
	player.sprite.pause()
	player._sync_carry_arm()
	check(_arm_ok(&"idle"), "yürüyüş karesinde kol gövdeye yakın", player._carry_arm.animation)
	c.on_interact(player)
	await _tick(20)
	if is_instance_valid(c):
		c.queue_free()
	await _tick(2)


# --- 2) Savaşta ipucu = E = dokunma ------------------------------------------------

func _screen_of(n: Node2D) -> Vector2:
	return n.get_viewport().get_canvas_transform() * hud._tap_rect(n).get_center()


func _hint_target() -> Node2D:
	hud._refresh_interaction_hints()
	if is_instance_valid(hud._hint_chip_target):
		return hud._hint_chip_target
	return player.get_interaction_target() if hud._chooser_targets.has(player.get_interaction_target()) else null


func _test_combat_target() -> void:
	var pm: Node = root.get_node("PuzzleManager")
	pm.solved.erase("decay_shilda_wall_broken")
	(gs.world_memory_state.get("puzzles", {}) as Dictionary).erase("decay_shilda_wall_broken")
	(gs.world_memory_state.get("walls", {}) as Dictionary).erase("decay_shilda_wall")
	gs.player_progress_knowledge["wall_chase_deaths"] = 0
	var room := await _enter(&"decay_shilda_wall")
	var note := room.get_node("Interactive/WallMarks") as Node2D
	var keeper := get_first_node_in_group("keeper") as CharacterBody2D
	var c := _spawn_corpse(room, note.global_position.x + 34.0)
	await _place(note.global_position.x - 4.0)
	check(player.get_interaction_candidates().has(note), "sakin odada not etkileşime açık")
	keeper.global_position = Vector2(560.0, FLOOR_Y)
	keeper.start_encounter(&"shilda_wall")
	keeper.set_physics_process(false) ## hedef seçimi ölçülür; hücum oyuncuyu itmesin
	await _tick(6)
	check(keeper.mode in [keeper.Mode.COMBAT, keeper.Mode.INTERVENE], "karşılaşma başladı", keeper.mode)
	var used: Node2D = player.get_interaction_target()
	check(used != note and not player.get_interaction_candidates().has(note), "savaşta E notu açmaz", used)
	check(used == c and _hint_target() == used, "savaşta ipucu = E hedefi", [_hint_target(), used])
	var tapped: Node2D = hud._world_tap_target(_screen_of(note))
	check(tapped != note, "savaşta nota dokunmak notu seçmez", tapped)
	check(hud._world_tap_target(_screen_of(c)) == c, "savaşta bedene dokunmak bedeni seçer")
	note.solve_puzzle = &"v124f_probe"
	await _tick(2)
	check(player.get_interaction_candidates().has(note), "bulmaca kaydı savaşta E ile açılır")
	used = player.get_interaction_target()
	check(used != null and _hint_target() == used, "bulmaca kaydıyla da ipucu = E hedefi", [_hint_target(), used])
	check(hud._world_tap_target(_screen_of(note)) == note, "bulmaca kaydına savaşta dokunulabilir")
	note.solve_puzzle = &""
	keeper.set_physics_process(true)
	keeper.end_encounter(false)
	c.queue_free()
	await _tick(4)
	check(player.get_interaction_candidates().has(note), "savaş bitince not yeniden açık")


func _test_solve_records() -> void:
	## Çalışma anında yükle: preload, otomatik yüklemelerden önce derlenip HUD'un kullandığı betiği bozar.
	var glow: GDScript = load("res://scripts/world/interact_glow.gd")
	for id in SOLVE_RECORD_ROOMS:
		var room := (load("res://scenes/rooms/%s.tscn" % id) as PackedScene).instantiate()
		var records := room.find_children("*", "", true, false).filter(
			func(n: Node) -> bool: return n.get("solve_puzzle") is StringName and n.get("solve_puzzle") != &"")
		var blocked := records.filter(func(n: Node) -> bool: return glow.is_combat_suppressed_target(n))
		check(not records.is_empty() and blocked.is_empty(), "%s bulmaca kaydı savaşta elenmez" % id, blocked)
		room.free()
	await _tick()


# --- 6) Taş + kapı odaları ----------------------------------------------------------

## Odadaki kapı: gate_blocker (dinlediği bulmacalar) ya da sarmaşık geçidi.
func _closed_gate(room: Node) -> StaticBody2D:
	for n in room.find_children("*", "StaticBody2D", true, false):
		if n.has_method("_listen_ids") or n.is_in_group("vine_gate"):
			return n
	return null


## Kapıya doğru zıplar (dash_wait < 0: atılmadan); kapı kapalıyken öte yüzü geçtiyse true.
func _jump_past(g: StaticBody2D, from_x: float, y: float, dash_wait: int) -> bool:
	await _place(from_x, 1.0, y)
	_move(1.0)
	player._on_jump()
	var crossed := false
	for k in 70:
		if k == dash_wait:
			inp.dash_pressed.emit()
		await _tick()
		crossed = crossed or (not g._is_open() and player.global_position.x > g.global_position.x + 16.0)
	player._on_jump_released()
	_move(0.0)
	return crossed


func _test_gate_height() -> void:
	for id in GATE_ROOMS:
		var room := await _enter(id)
		var g := _closed_gate(room)
		var gx := g.global_position.x
		## Sarmaşıkta zemin tehlikesi kapıya yakın: beden tehlikeyle kapı arasına düşer.
		var sx := gx - (28.0 if id == &"decay_vines" else 45.0)
		check(not g._is_open(), "%s kapısı kapalı başlar" % id)
		## En yüksek yol: kapı dibindeki cesetten zıpla (+ tepede atıl).
		var c := _spawn_corpse(room, sx)
		await _tick(5)
		var crossed := false
		for wait in [-1, 10, 24]:
			crossed = await _jump_past(g, sx, 273.0, wait) or crossed
		check(not crossed and not g._is_open(), "%s kapalı kapının üstünden geçilmez" % id, player.global_position.x)
		c.queue_free()
		## Açık kapı engel değildir.
		for p in (g._listen_ids() if g.has_method("_listen_ids") else [g.burn_puzzle]):
			root.get_node("PuzzleManager").mark_solved(StringName(p))
		await _tick(4)
		await _place(sx)
		_move(1.0)
		await _tick(50)
		_move(0.0)
		check(g._is_open() and player.global_position.x > gx + 20.0, "%s açık kapıdan yürünür" % id, player.global_position.x)
