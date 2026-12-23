extends SceneTree
## Deneme kipi: gizli giriş (denetim kendi tuz/özetini koyar), ayrı kayıt kümesi, yeniden başlatma,
## panel eylemleri, hileler, TEST düğmesinin yeri ve kip kapalıyken değişmeyen davranış.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/test_mode_audit.gd
const SIZES: Array[Vector2i] = [Vector2i(2712, 1220), Vector2i(2400, 1080), Vector2i(2340, 1080), Vector2i(2778, 1284),
	Vector2i(1920, 1080), Vector2i(1600, 720), Vector2i(1280, 800), Vector2i(1280, 720), Vector2i(2048, 1536), Vector2i(1024, 768)]
const HUD_SIZES: Array[Vector2i] = [Vector2i(2712, 1220), Vector2i(2400, 1080), Vector2i(1280, 720), Vector2i(1024, 768)]
const SEQ: Array[String] = ["TL", "TR", "TL", "BL", "BR", "TR"]
const CHILD := "--restart-check"

var failures := 0
var passes := 0
var tm: Node
var sm: Node
var gs: Node
var gate: Node
var rm: Node
var dm: Node
var pm: Node
var cm: Node
var deaths: Node
var mim: Node
## Sınıf adları otomatik yüklemelerden önce derlenir; çalışırken yüklenir.
var final_seq: GDScript
var cinematic: GDScript


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_TOUCH_UI", "1")
	OS.set_environment("TORIMON_FORCE_TITLE", "1")
	if CHILD in OS.get_cmdline_user_args():
		_child.call_deferred()
	else:
		_run.call_deferred()


func check(ok: bool, label: String) -> void:
	if ok:
		passes += 1
	else:
		failures += 1
		print("TESTMODE FAIL ", label)


func _stage(label: String) -> void:
	print("TESTMODE -- %s (passes=%d failures=%d t=%.1fs)" % [label, passes, failures, Time.get_ticks_msec() / 1000.0])


func _wait(n: int) -> void:
	for i in n:
		await process_frame


func _calm(n: int = 14) -> void:
	var quiet := 0
	for i in 400:
		dm.clear()
		await process_frame
		quiet = quiet + 1 if gate.current_layer() == 0 else 0
		if quiet >= n:
			return


func _bind() -> void:
	tm = root.get_node("TestMode")
	sm = root.get_node("SaveManager")
	gs = root.get_node("GameState")
	gate = root.get_node("UiGate")
	rm = root.get_node("RoomManager")
	dm = root.get_node("DialogueManager")
	pm = root.get_node("PuzzleManager")
	cm = root.get_node("CurseManager")
	deaths = root.get_node("DeathManager")
	mim = root.get_node("MobileInputManager")
	final_seq = load("res://scripts/story/final_sequence.gd")
	cinematic = load("res://scripts/ui/cinematic_overlay.gd")


func _menu() -> Node:
	return current_scene.get_node("SessionMenu")


func _title() -> Control:
	return _menu()._title_screen


func _player() -> CharacterBody2D:
	return current_scene.get_node("Player")


func _boot() -> void:
	change_scene_to_file("res://scenes/main/main.tscn")
	await _wait(30)


# --- Yeniden başlatma: ayrı süreç -------------------------------------------------

func _child() -> void:
	_bind()
	var ok: bool = tm.active and sm.SAVE_PATH == tm.test_save_path() and tm.info_visible
	await _boot()
	ok = ok and tm.overlay != null and tm.overlay.title_mark.visible and _menu().is_title_open()
	print("TESTMODE CHILD active=", tm.active, " ok=", ok)
	quit(10 if ok else (11 if tm.active else 12))


func _restart(boot_env: String = "1") -> int:
	OS.set_environment("TORIMON_ADMIN_BOOT", boot_env)
	var out: Array = []
	var rc := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://scripts/dev/test_mode_audit.gd", "--", CHILD], out, true)
	OS.set_environment("TORIMON_ADMIN_BOOT", "")
	return rc


# --- Dosya izleri ------------------------------------------------------------------

func _base() -> String:
	return String(tm.real_save_path()).get_base_dir()


## Gerçek kümenin bütün dosyaları: ad → [özet, değişme zamanı].
func _real_snapshot() -> Dictionary:
	var out := {}
	for f in DirAccess.get_files_at(_base()):
		if f.begins_with("torimon_save"):
			var p := _base() + "/" + f
			out[f] = [FileAccess.get_sha256(p), FileAccess.get_modified_time(p)]
	return out


func _hash(path: String) -> String:
	return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""


# --- Dokunuş ----------------------------------------------------------------------

func _touch(pos: Vector2, down: bool, emulated: bool = false) -> void:
	var t := InputEventScreenTouch.new()
	t.position = pos
	t.pressed = down
	root.push_input(t, true)
	if emulated:
		var m := InputEventMouseButton.new()
		m.device = InputEvent.DEVICE_ID_EMULATION
		m.button_index = MOUSE_BUTTON_LEFT
		m.position = pos
		m.pressed = down
		root.push_input(m, true)


func _mouse(pos: Vector2, down: bool) -> void:
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	m.position = pos
	m.global_position = pos
	m.pressed = down
	root.push_input(m, true)


func _spot(zone: String) -> Vector2:
	return (tm.corner_zones()[zone] as Rect2).get_center()


func _tap(zone: String, emulated: bool = true) -> void:
	var p := _spot(zone)
	_touch(p, true, emulated)
	await process_frame
	_touch(p, false, emulated)
	await process_frame


func _taps(zones: Array) -> void:
	for z: String in zones:
		await _tap(z)


## Başlığın görünen hâli + çalan sesler: dokunurken hiçbir şey değişmemeli.
func _look() -> String:
	var out := PackedStringArray()
	for node in current_scene.find_children("*", "Control", true, false):
		var c := node as Control
		if c.is_visible_in_tree() and _title().is_ancestor_of(c):
			## Arka plan katmanları kendiliğinden kayar, başlık yazısı kendiliğinden parlar: onlar sayılmaz.
			var where: Variant = "" if c is TextureRect else c.get_global_rect()
			out.append("%s %s %s %s %s" % [c.name, where, c.get("text"), c.has_focus(), c.modulate if c is BaseButton else ""])
	for node in root.find_children("*", "AudioStreamPlayer", true, false):
		if (node as AudioStreamPlayer).playing and (node as AudioStreamPlayer).stream != null:
			out.append("snd %s" % (node as AudioStreamPlayer).stream.resource_path)
	out.append("nodes %d" % tm.get_child_count())
	return "\n".join(out)


func _entry_tests() -> void:
	check(tm.gate_hash == tm.GATE_HASH and tm.gate_hash.length() == 64, "yalnız özet saklı")
	tm.gate_salt = "audit-salt"
	tm.gate_hash = ("audit-salt:" + ",".join(SEQ)).sha256_text()
	await _wait(60)
	check(tm._title_main_ready(), "başlık ana sayfası hazır")
	var before := _look()
	await _taps(SEQ.slice(0, 5))
	await _wait(3)
	check(not tm.active and not tm.is_panel_open(), "6 doğrunun 5'i açmaz")
	var after := _look()
	check(after == before, "dokunurken görünüm ve ses değişmez")
	if after != before:
		var old_lines := before.split("\n")
		for line in after.split("\n"):
			if not old_lines.has(line):
				print("  değişti: ", line)
	tm._forget_taps()
	var wrong := SEQ.duplicate()
	wrong.reverse()
	await _taps(wrong)
	await _wait(3)
	check(not tm.active, "yanlış sıra açmaz")
	check(_look() == before, "yanlış sırada da iz yok")
	tm._forget_taps()
	## Yavaş: toplam 6 saniyeyi aşar.
	for z in SEQ:
		await _tap(z)
		tm.clock_skew += 1.3
	await _wait(3)
	check(not tm.active, "çok yavaş açmaz")
	tm._forget_taps()
	## Uzun basış ve kaydırma dokunuş sayılmaz.
	await _taps(SEQ.slice(0, 5))
	_touch(_spot(SEQ[5]), true)
	tm.clock_skew += 0.7
	_touch(_spot(SEQ[5]), false)
	await _wait(3)
	check(not tm.active, "uzun basış sayılmaz")
	tm._forget_taps()
	await _taps(SEQ.slice(0, 5))
	_touch(_spot(SEQ[5]), true)
	_touch(_spot(SEQ[5]) + Vector2(20, 0), false)
	await _wait(3)
	check(not tm.active, "kaydırma sayılmaz")
	tm._forget_taps()
	## Köşe dışı dokunuş pencereyi siler.
	await _taps(SEQ.slice(0, 5))
	var mid := root.get_visible_rect().size * Vector2(0.5, 0.02)
	check(tm.zone_at(mid) == "", "orta üst köşe değil")
	_touch(mid, true)
	_touch(mid, false)
	await _tap(SEQ[5])
	await _wait(3)
	check(not tm.active, "köşe dışı dokunuş sırayı siler")
	tm._forget_taps()
	## Diğer sayfalar.
	var title := _title()
	for page: StringName in [&"settings", &"confirm"]:
		title._show_page(page)
		await _wait(3)
		await _taps(SEQ)
		await _wait(3)
		check(not tm.active, "%s sayfasında açmaz" % page)
	title._show_page(&"main")
	title._open_credits()
	await _wait(3)
	await _taps(SEQ)
	await _wait(3)
	check(not tm.active, "emeği geçenlerde açmaz")
	title._close_credits()
	await _wait(30)
	## Menü düğmeleri aynen çalışır.
	var pressed := [0]
	var b: Button = title._start_button
	for node in title.find_children("*", "Button", true, false):
		if (node as Button).is_visible_in_tree() and (node as Button).text == "Ayarlar":
			b = node
	b.pressed.connect(func() -> void: pressed[0] += 1)
	var c := b.get_global_rect().get_center()
	_mouse(c, true)
	await process_frame
	_mouse(c, false)
	await _wait(3)
	check(pressed[0] == 1, "menü düğmesi (%s) çalışır" % b.text)
	title._show_page(&"main")
	await _wait(10)


func _zone_tests() -> void:
	var title := _title()
	var had: bool = title._update_button.visible
	var old := root.size
	for show_update in [false, true]:
		title._update_button.visible = show_update
		title._update_button.text = "Güncelle → v9.99.9"
		for sz in SIZES:
			root.size = sz
			await _wait(4)
			var zones: Dictionary = tm.corner_zones()
			var sc := float(sz.y) / root.get_visible_rect().size.y
			var tag := "%dx%d güncelle=%s" % [sz.x, sz.y, show_update]
			for id: String in zones:
				var z: Rect2 = zones[id]
				check(minf(z.size.x, z.size.y) * sc >= 90.0, "%s %s alanı dar %s" % [tag, id, z])
				for node in title.find_children("*", "Control", true, false):
					var ctl := node as Control
					var live := ctl is BaseButton or ctl is Range or not ctl.gui_input.get_connections().is_empty()
					if live and ctl != title and ctl.is_visible_in_tree() and ctl.mouse_filter == Control.MOUSE_FILTER_STOP:
						check(not z.intersects(ctl.get_global_rect()), "%s %s alanı %s (%s) üstünde" % [tag, id, ctl.name, ctl.get("text")])
				for other: String in zones:
					check(other == id or not z.intersects(zones[other]), "%s %s/%s çakışıyor" % [tag, id, other])
	title._update_button.visible = had
	root.size = old
	await _wait(4)


# --- Kapalıyken davranış --------------------------------------------------------------

func _off_tests() -> void:
	check(tm.get_child_count() == 0 and tm.overlay == null, "kapalıyken düğüm yok")
	tm.godmode = true
	tm.noclip = true
	tm.speed = 2.0
	tm.curse_freeze = true
	check(tm.speed_factor() == 1.0 and not tm.is_invulnerable() and not tm.curse_frozen(), "kapalıyken bayraklar etkisiz")
	check(not tm.absorbs_death(&"thorn") and not tm.noclip_step(_player(), 0.1), "kapalıyken kancalar etkisiz")
	check(not tm.blocks_write(sm.SAVE_PATH) and tm.blocks_write(tm.test_save_path()), "kapalıyken yalnız gerçek küme yazılır")
	var hearts: int = gs.hearts
	gs.damage(1)
	check(gs.hearts == hearts - 1, "kapalıyken hasar aynen")
	gs.hearts = hearts
	var curse: float = cm.curse
	cm.add_curse(5.0, &"audit")
	check(cm.curse > curse, "kapalıyken lanet aynen")
	cm.set_curse(curse)
	tm._reset_cheats()


# --- Panel ------------------------------------------------------------------------------

func _press(section: StringName, key: String, value: Variant) -> bool:
	tm.open_panel()
	if not tm.is_panel_open():
		return false
	tm.panel.show_section(section)
	for node in tm.panel.content.find_children("*", "Button", true, false):
		var b := node as Button
		if (key == "text" and b.text.begins_with(String(value))) or (key != "text" and b.has_meta(key) and b.get_meta(key) == value):
			b.pressed.emit()
			return true
	return false


func _until(cond: Callable, frames: int = 600) -> bool:
	for i in frames:
		if cond.call():
			return true
		dm.clear()
		await process_frame
	return cond.call()


func _room_tests() -> void:
	var pit_room := ""
	var pit_x := 0.0
	check(Array(tm.active_rooms()) == Array(rm.PROGRESS_ORDER) and tm.active_rooms().has("awakening_s_room"), "liste bütün odalar")
	for id in tm.active_rooms():
		await _calm()
		check(_press(&"room", "room", id), "%s düğmesi panelde" % id)
		check(await _until(func() -> bool: return rm.get_active_room_id() == StringName(id) and not tm.is_panel_open()), "%s odasına gidilir" % id)
		await _calm()
		var ids: Array = tm.room_puzzle_ids(StringName(id))
		tm.solve_room()
		await _wait(2)
		check(ids.all(func(p: StringName) -> bool: return pm.is_solved(p)), "%s bulmacaları çözülür %s" % [id, ids])
		if pit_room == "":
			for a in rm.get_active_room_root().find_children("*", "Area2D", true, false):
				if absf((a as Area2D).position.y - 420.0) < 1.0:
					pit_room = id
					pit_x = (a as Area2D).global_position.x
	await _calm()
	tm.travel(&"awakening")
	tm.step_room(1)
	check(rm.get_active_room_id() == &"awakening_balcony", "sonraki oda")
	tm.step_room(-1)
	check(rm.get_active_room_id() == &"awakening", "önceki oda")
	await _calm()
	_stage("odalar; çukur odası=%s" % pit_room)
	await _god_tests(pit_room, pit_x)


func _god_tests(pit_room: String, pit_x: float) -> void:
	var count0 := int(gs.player_progress_knowledge.get("deaths", 0))
	tm.refill_hearts()
	check(_press(&"player", "text", "Ölümsüzlük"), "ölümsüzlük düğmesi")
	tm.close_panel()
	check(tm.godmode, "ölümsüzlük açıldı")
	var full: int = gs.hearts
	gs.damage(1)
	gs.damage(99)
	check(gs.hearts == full, "ölümsüz: hasar yok")
	check(not _player().receive_hazard_hit(0.0) and gs.hearts == full, "ölümsüz: diken vuruşu yok")
	for reason: StringName in [&"thorn", &"hazard", &"hearts", &"enemy"]:
		deaths.request_death(reason)
		await _wait(3)
		check(not deaths.is_dying, "ölümsüz: %s öldürmez" % reason)
	check(pit_room != "", "çukurlu oda bulundu")
	if pit_room != "":
		tm.travel(StringName(pit_room))
		await _calm(40)
		_player().global_position = Vector2(pit_x, 400)
		_player().velocity = Vector2(0, 200)
		await create_timer(1.6).timeout
		check(not deaths.is_dying and _player().global_position.y < 330.0 and _player().is_on_floor(), "ölümsüz: çukurdan güvenli yere %s" % _player().global_position)
	_player().global_position = Vector2(300, 600)
	await create_timer(1.2).timeout
	check(not deaths.is_dying and _player().global_position.y < 330.0, "ölümsüz: dünya altından geri %s" % _player().global_position)
	check(int(gs.player_progress_knowledge.get("deaths", 0)) == count0, "ölümsüz: ölüm sayısı aynı")
	tm.godmode = false
	gs.damage(1)
	check(gs.hearts == full - 1, "ölümsüzlük kapanınca hasar döner")
	tm.refill_hearts()
	check(gs.hearts == gs.max_hearts, "can dolar")
	## Uçma.
	tm.travel(&"awakening")
	await _calm()
	tm.set_noclip(true)
	var y0 := _player().global_position.y
	mim.jump_held = true
	await create_timer(0.4).timeout
	mim.jump_held = false
	check(_player().global_position.y < y0 - 30.0, "uçma yukarı")
	tm.set_noclip(false)
	await create_timer(1.0).timeout
	check(_player().is_on_floor() and not deaths.is_dying, "uçma kapanınca yere iner")
	## Lanet.
	for v in [0, 25, 50, 75, 90]:
		var seen := [-1.0]
		var hook := func(x: float, _y: Variant = null) -> void: seen[0] = x
		cm.curse_changed.connect(hook)
		check(_press(&"curse", "text", str(v)), "lanet %d düğmesi" % v)
		tm.close_panel()
		cm.curse_changed.disconnect(hook)
		check(is_equal_approx(cm.curse, float(v)) and (v == 0 or is_equal_approx(seen[0], float(v))), "lanet %d sinyalle (%s/%s)" % [v, cm.curse, seen[0]])
		await _calm(4)
	tm.set_curse_value(50.0)
	tm.set_curse_freeze(true)
	cm.add_curse(10.0, &"audit")
	cm.clear_curse(10.0)
	await create_timer(0.5).timeout
	check(is_equal_approx(cm.curse, 50.0), "donuk lanet değişmez %s" % cm.curse)
	tm.set_curse_freeze(false)
	cm.add_curse(10.0, &"audit")
	check(cm.curse > 50.0, "çözülünce lanet artar")
	tm.set_curse_value(0.0)
	## Yetenekler.
	for id: String in tm.ABILITIES:
		tm.set_ability(id, false)
		check(_press(&"ability", "text", tm.ABILITIES[id]) and tm.has_ability(id), "%s açılır" % id)
		check(_press(&"ability", "text", tm.ABILITIES[id]) and not tm.has_ability(id), "%s kapanır" % id)
	check(_press(&"ability", "text", "Hepsini aç") and tm.ABILITIES.keys().all(tm.has_ability), "hepsini aç")
	tm.close_panel()
	## Hız.
	tm.set_speed(2.0)
	check(tm.speed_factor() == 2.0, "hız 2x")
	tm.set_speed(1.0)
	## Oda baştan.
	tm.travel(&"awakening_balcony")
	await _calm()
	var ids: Array = tm.room_puzzle_ids(&"awakening_balcony")
	check(not ids.is_empty() and pm.is_solved(ids[0]), "balkon çözülü")
	await tm.reset_room()
	await _calm()
	check(rm.get_active_room_id() == &"awakening_balcony" and not ids.any(func(p: StringName) -> bool: return pm.is_solved(p)), "oda baştan kurulur")
	## Şimdi öl: tam döngü.
	tm.godmode = true
	check(_press(&"player", "text", "Şimdi öl"), "şimdi öl düğmesi")
	check(await _until(func() -> bool: return deaths.is_dying, 200), "şimdi öl ölümü başlatır (ölümsüzken bile)")
	var t0 := Time.get_ticks_msec()
	while deaths.is_dying and Time.get_ticks_msec() - t0 < 25000:
		await process_frame
	check(not deaths.is_dying and int(gs.player_progress_knowledge.get("deaths", 0)) == count0 + 1, "ölüm döngüsü biter")
	tm.godmode = false
	await _calm()


func _progress() -> String:
	## Oyun süresi sayacı klipten bağımsız akar.
	var know: Dictionary = gs.player_progress_knowledge.duplicate(true)
	know.erase("play_time_sec")
	return var_to_str([gs.world_memory_state, know, gs.story_flags, pm.solved, gs.hearts, cm.curse, rm.get_active_room_id()])


func _clip_tests() -> void:
	var scenes: Array = CinematicOverlay.Shots.TABLE.keys()
	var ids: Array = tm.CLIPS.keys()
	check(scenes.all(func(f: String) -> bool: return ids.has(f)) and ids.all(func(f: String) -> bool: return scenes.has(f)), "bütün sahneler listede %s" % [scenes])
	for id: String in ids:
		await _calm()
		var before := _progress()
		check(_press(&"clip", "clip", id), "%s düğmesi" % id)
		check(await _until(func() -> bool: return cinematic.is_playing(), 200), "%s oynar" % id)
		var clip: Node = cinematic.get_active_overlay()
		var deadline := Time.get_ticks_msec() + 5000
		while is_instance_valid(clip) and not (clip._phase == clip.Phase.PLAYING and clip._elapsed > 0.3) and Time.get_ticks_msec() < deadline:
			await process_frame
		check(is_instance_valid(clip) and clip._phase == clip.Phase.PLAYING, "%s resmi görünür" % id)
		if is_instance_valid(clip):
			clip._finish(true)
		check(await _until(func() -> bool: return not cinematic.is_playing() and gate.current_layer() == 0), "%s oyuna döner" % id)
		await _calm()
		var after := _progress()
		check(after == before, "%s ilerlemeyi değiştirmez" % id)
		if after != before:
			var old_lines := before.split("\n")
			for line in after.split("\n"):
				if not old_lines.has(line):
					print("  değişti: ", line)


func _button_tests() -> void:
	await _calm()
	gs.player_progress_knowledge["journal_unlocked"] = true
	var hud: CanvasLayer = get_first_node_in_group("hud")
	var saved := [GameSettings.button_scale_idx, GameSettings.touch_layout, root.size]
	var stub := Node2D.new()
	stub.name = "KeeperStub"
	root.add_child(stub)
	for layout in GameSettings.TOUCH_LAYOUT_NAMES.size():
		GameSettings.touch_layout = layout
		for idx in GameSettings.BUTTON_SCALE_PCT.size():
			GameSettings.button_scale_idx = idx
			for sz in HUD_SIZES:
				root.size = sz
				await _wait(3)
				var vpr := root.get_visible_rect().size
				var inset := minf(80.0 / minf(sz.x / vpr.x, sz.y / vpr.y), 64.0)
				hud.safe_area.offset_left = inset
				hud.safe_area.offset_right = -inset
				hud.apply_button_scale()
				hud.refresh_touch_controls()
				hud._context_hint.text = "Geçidi kullan"
				hud._soul_label.text = "Ruhlar 1/3 (9/9)"
				hud._soul_label.visible = true
				hud._hint_tick = 999.0
				hud._set_hint_chip(stub)
				await _wait(4)
				var tag := "%dx%d %d%% %s" % [sz.x, sz.y, GameSettings.BUTTON_SCALE_PCT[idx], GameSettings.TOUCH_LAYOUT_NAMES[layout]]
				var b: Button = tm.overlay.button
				var r := b.get_global_rect().merge(tm.overlay.hide_button.get_global_rect())
				check(b.is_visible_in_tree() and hud.safe_area.get_global_rect().grow(0.5).encloses(r), tag + " TEST güvenli alanda görünür")
				check(minf(r.size.x, r.size.y) * sz.y / vpr.y >= 48.0, tag + " TEST dokunma boyu")
				var parts := {"Attack": hud.btn_attack, "Dash": hud.btn_dash, "Jump": hud.btn_jump, "Skill": hud.btn_skill, "Interact": hud.btn_interact,
					"Joystick": hud.joystick_base, "Left": hud._arrows[0], "Right": hud._arrows[1], "Hearts": hud.hearts_row, "Journal": hud.btn_journal,
					"Souls": hud._soul_label, "Context": hud._context_hint, "Chip": hud._hint_chip}
				for n: String in parts:
					var ctl: Control = parts[n]
					if ctl.is_visible_in_tree():
						check(not r.intersects(ctl.get_global_rect()), "%s TEST %s üstünde" % [tag, n])
				check(not r.intersects(hud.hint_chip_hit_rect()), tag + " TEST hedef alanında")
	hud._set_hint_chip(null)
	hud._hint_tick = 0.0
	stub.free()
	GameSettings.button_scale_idx = saved[0]
	GameSettings.touch_layout = saved[1]
	root.size = saved[2]
	await _wait(4)
	hud.apply_button_scale()
	hud.refresh_touch_controls()
	await _calm()
	## Düğme paneli açar, oyun durur, geri tuşu kapatır.
	tm.overlay.button.pressed.emit()
	check(tm.is_panel_open() and gate.current_layer() == 8, "TEST paneli açar, duraklatma katmanı")
	await _wait(6)
	mim._on_go_back()
	await _wait(2)
	check(not tm.is_panel_open() and gate.current_layer() == 0 and not _menu().is_menu_open(), "geri tuşu yalnız paneli kapatır")
	## Gizle / geri getir.
	tm.set_button_hidden(true)
	await _wait(3)
	check(not tm.overlay.button.visible and not tm.overlay.hide_button.visible and tm.overlay.handle.visible, "düğme gizlenir, tutamaç kalır")
	tm.overlay.handle.pressed.emit()
	await _wait(2)
	check(tm.overlay.button.visible and not tm.overlay.handle.visible and not tm.button_hidden, "tutamaç geri getirir")
	tm.overlay.hide_button.pressed.emit()
	await _wait(2)
	check(tm.button_hidden and not tm.overlay.button.visible, "Gizle düğmesi gizler")
	## Oyun içi menüde kip satırı durur; Panel menüyü kapatıp paneli açar.
	tm.set_button_hidden(false)
	_menu().open_menu()
	await _wait(4)
	check(_menu().is_menu_open() and tm.overlay.title_mark.visible, "oyun menüsünde kip satırı")
	tm.open_panel()
	await _wait(4)
	check(tm.is_panel_open() and not _menu().is_menu_open() and gate.current_layer() == 8, "menüden panel açılır")
	tm.close_panel()
	await _wait(2)
	check(gate.current_layer() == 0 and tm.overlay.button.visible, "panel kapanınca oyuna dönülür")
	tm.set_info_visible(true)
	await _wait(30)
	check("FPS" in tm.overlay.info.text and "MB" in tm.overlay.info.text and tm.overlay.info.visible, "bilgi yazısı")


func _final_test() -> void:
	await _calm()
	check(_press(&"clip", "text", "Finalin"), "final düğmesi")
	check(await _until(func() -> bool: return rm.get_active_room_id() == &"core"), "finalde core odası")
	await _calm()
	var ending := root.get_node("EndingManager")
	check(ending.can_begin_final() and gs.missing_seal_shard_message() == "", "final başlamaya hazır")
	check(not gs.has_story_flag(&"game_completed") and not final_seq.is_running, "final henüz başlamadı")
	var crystal := get_first_node_in_group("core_crystal")
	crystal.on_interact(_player())
	var t0 := Time.get_ticks_msec()
	while not final_seq.is_running and Time.get_ticks_msec() - t0 < 5000:
		await process_frame
	check(final_seq.is_running, "kristale dokununca final başlar")


# --- Akış ---------------------------------------------------------------------------------

func _run() -> void:
	_bind()
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("TESTMODE SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	var real: String = sm.SAVE_PATH
	check(real.begins_with("user://qa/") and tm.test_save_path().begins_with("user://qa/admin/"), "bütün yollar user://qa/ altında")
	sm.delete_all_save_files()
	tm._delete_test_set()
	tm._remove_admin_file(tm._mode_path())
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	gs.set_story_flag(&"intro_completed", true)
	await _boot()
	check(not tm.active, "başlangıçta kapalı")
	## Gerçek kayıt: iki commit (yedek oluşsun) + devam noktası.
	gs.player_progress_knowledge["audit_marker"] = "gercek"
	sm.commit_save(&"audit", Vector2(300, 280), &"awakening_balcony")
	sm.commit_save(&"audit", Vector2(310, 280), &"awakening_balcony")
	sm._write_atomic(sm.resume_path(), sm._read_save(real))
	_menu().return_to_title()
	await _wait(40)
	_off_tests()
	var before := _real_snapshot()
	check(before.size() >= 3, "gerçek küme hazır %s" % [before.keys()])
	_stage("hazırlık")
	await _zone_tests()
	_stage("köşe alanları")
	await _entry_tests()
	check(_real_snapshot() == before, "giriş denemeleri kayda dokunmaz")
	_stage("giriş reddi")
	## Yanlışların ardından doğru sıra; açılırken bekleyen kayıt isteği de var.
	await _taps(["BR", "BR", "TL"])
	await _taps(SEQ.slice(0, 5))
	_touch(_spot(SEQ[5]), true, true)
	await process_frame
	_touch(_spot(SEQ[5]), false, true)
	sm.request_resume_save()
	check(await _until(func() -> bool: return tm.active and tm.is_panel_open(), 1500), "doğru sıra açar ve panel gelir")
	check(_menu().is_title_open() and sm.SAVE_PATH == tm.test_save_path(), "deneme kaydına geçildi")
	check(_real_snapshot() == before, "açılış gerçek kayda dokunmaz")
	for s in ["", ".bak", ".prev"]:
		check(_hash(real + s) == _hash(tm.test_save_path() + s), "kopya birebir (%s)" % s)
	tm.close_panel()
	await _wait(10)
	check(tm.overlay.title_mark.visible and not tm.overlay.button.visible, "başlıkta TEST MODU işareti")
	tm.set_button_hidden(true)
	await _wait(3)
	check(not tm.overlay.title_mark.visible and tm.overlay.handle.visible, "başlıkta gizlenir, tutamaç kalır")
	tm.set_button_hidden(false)
	await _wait(3)
	## Yazma koruması: kip açıkken gerçek dosyaya doğrudan yazma da reddedilir.
	check(not sm._write_atomic(real, sm._build_data()) and _real_snapshot() == before, "açıkken gerçek dosyaya yazılamaz")
	check(not sm._write_atomic(real.get_basename() + "_resume.json", sm._build_data()) and _real_snapshot() == before, "açıkken gerçek devam dosyasına yazılamaz")
	## Yeniden başlatma.
	tm.set_info_visible(true)
	check(_restart() == 10, "yeniden başlatınca kip açık")
	check(_restart("") == 12, "test ortamında artık bayrak başka denetimi etkilemez")
	check(_real_snapshot() == before, "yeniden başlatma gerçek kayda dokunmaz")
	tm.set_info_visible(false)
	_stage("açılış ve yeniden başlatma")
	## Oturum.
	await tm.run_in_play(func() -> void: pass)
	await _calm()
	check(gate.current_layer() == 0 and gs.player_progress_knowledge.get("audit_marker") == "gercek", "deneme kaydı gerçek ilerlemeyle başlar")
	await _taps(["TL", "TR"])
	await _button_tests()
	_stage("düğme")
	await _room_tests()
	_stage("hileler")
	await _clip_tests()
	_stage("klipler")
	check(_real_snapshot() == before, "gezme, ölüm, çözüm, klip gerçek kayda dokunmaz")
	## Duraklatma ve arka plan kaydı.
	await _calm()
	tm.travel(&"awakening")
	await _calm()
	_player().global_position = Vector2(300, 288)
	await create_timer(0.4).timeout
	mim.force_mobile_for_test = true
	mim._last_save_ms = -100000
	var test_resume: String = sm.resume_path()
	var old_resume := _hash(test_resume)
	mim.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await _wait(10)
	check(_hash(test_resume) != old_resume and _hash(test_resume) != "", "arka plan kaydı deneme kümesine yazıldı")
	check(_real_snapshot() == before, "arka plan kaydı gerçek kayda dokunmaz")
	mim.force_mobile_for_test = false
	## Kaydet ve Çık.
	var old_main := _hash(tm.test_save_path())
	_menu()._save_and_exit()
	await _wait(60)
	check(_menu().is_title_open() and _hash(tm.test_save_path()) != old_main, "Kaydet ve Çık deneme kümesine yazdı")
	check(_real_snapshot() == before, "Kaydet ve Çık gerçek kayda dokunmaz")
	## Sıfırla / yeniden kopyala.
	await tm.rebuild_test_save(false)
	check(tm.is_panel_open() and not FileAccess.file_exists(tm.test_save_path()), "deneme kaydı sıfırlanır")
	## Hedef yazılamazsa (yerinde klasör var) yarım küme kalmaz, panel söyler.
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(tm.test_save_path()))
	await tm.rebuild_test_save(true)
	check(tm.copy_failed and tm.is_panel_open(), "kopyalama hatası panelde söylenir")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tm.test_save_path()))
	await tm.rebuild_test_save(true)
	check(not tm.copy_failed and _hash(tm.test_save_path()) == _hash(real), "gerçekten yeniden kopyalanır")
	## Ortak ayar dosyasındaki tek seferlik ipuçları deneme sırasında harcanmaz.
	GameSettings.ensure_loaded()
	GameSettings.back_hint_count = 0
	mim._show_back_hint()
	check(GameSettings.back_hint_count == 0, "geri ipucu sayacı deneme sırasında artmaz")
	await _final_test()
	_stage("final")
	## Final sürerken, bekleyen kayıt isteğiyle kapat.
	sm.request_resume_save()
	tm.disable()
	check(tm._switching and not sm.save_game(), "geçiş sürerken eski sahne kayıt yazamaz")
	sm.request_resume_save()
	check(await _until(func() -> bool: return not tm._busy, 1500), "kapanış tamamlanır")
	await create_timer(1.0).timeout
	check(not sm._write_atomic(tm.test_save_path(), sm._build_data()), "kapalıyken deneme kümesine yazılamaz")
	check(not tm.active and sm.SAVE_PATH == real and _menu().is_title_open(), "kapanınca gerçek yol ve başlık")
	check(_real_snapshot() == before, "kapanış gerçek kayda dokunmaz (bayt + zaman)")
	check(not DirAccess.dir_exists_absolute(tm.admin_dir()), "deneme klasörü silindi")
	check(tm.get_child_count() == 0 and tm.overlay == null and not tm.is_physics_processing(), "geriye görünür iz kalmaz")
	check(not final_seq.is_running and not cinematic.is_playing(), "final temiz kesildi")
	check(_restart() == 12, "kapatınca yeniden başlatma normal")
	## Gerçek kayıtla oyun sürer ve yine yazılır.
	var title := _title()
	title._start_button.pressed.emit()
	await _wait(60)
	await _calm()
	check(not _menu().is_title_open() and rm.get_active_room_id() == &"awakening_balcony", "Devam Et gerçek odadan (%s)" % rm.get_active_room_id())
	check(gs.player_progress_knowledge.get("audit_marker") == "gercek" and not tm.has_ability("ability_shadow_dash"), "deneme ilerlemesi sızmadı")
	await _taps(SEQ)
	await _wait(5)
	check(not tm.active, "oyunda sıra açmaz")
	sm.commit_save(&"audit", Vector2(300, 280), &"awakening_balcony")
	check(_real_snapshot() != before, "kapandıktan sonra gerçek kayıt yazılır")
	tm.gate_salt = tm.GATE_SALT
	tm.gate_hash = tm.GATE_HASH
	sm.delete_all_save_files()
	print("TESTMODE DONE passes=%d failures=%d" % [passes, failures])
	quit(1 if failures else 0)
