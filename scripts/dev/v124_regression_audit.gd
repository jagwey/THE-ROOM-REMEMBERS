extends SceneTree
## v1.24 deneme turu bulguları: günlük parmak kaydırma, ikinci parmak, yön oku geçişi, günlük düğmesinden kaydırma,
## arka plana alma, geri ipucu, güvenli alan, plakadaki taş, ruh kıvılcımı, mühürsüz ele geçirilme.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/v124_regression_audit.gd
var failures := 0
var gate: Node
var dm: Node
var rm: Node
var sm: Node
var inp: Node
var hud: Node
var journal: Node
var player: CharacterBody2D


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_TOUCH_UI", "1")
	_run.call_deferred()


func check(ok: bool, label: String, detail: Variant = "") -> void:
	print("V124 ", "PASS " if ok else "FAIL ", label, " ", detail)
	if not ok:
		failures += 1


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _touch(index: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = at
	e.pressed = down
	root.push_input(e, true)


func _drag(index: int, at: Vector2, rel: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = at
	e.relative = rel
	root.push_input(e, true)


func _enter(id: StringName) -> Node:
	rm.enter_room(id, &"default", false)
	await _wait(0.4)
	dm.clear()
	gate.set_story(false)
	await _wait(0.2)
	return (rm._rooms[id] as Dictionary)["root"]


func _run() -> void:
	sm = root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("V124 SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	gate = root.get_node("UiGate")
	dm = root.get_node("DialogueManager")
	rm = root.get_node("RoomManager")
	inp = root.get_node("MobileInputManager")
	root.get_node("GameState").player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.5)
	dm.clear()
	gate.set_story(false)
	player = current_scene.get_node("Player")
	hud = get_first_node_in_group("hud")
	journal = get_first_node_in_group("journal_ui")
	await _test_journal_scroll()
	await _test_arrows()
	await _test_journal_button()
	await _test_pause_and_back()
	await _test_safe_fit()
	await _test_stone()
	await _test_spark()
	await _test_first_possession()
	await _test_bond_wave()
	await _test_shrine_dash()
	await _test_shilda_after_final()
	await _test_orphan_title_card()
	await _test_shilda_wall_live()
	await _test_journal_cutscene_replay()
	sm.delete_all_save_files()
	print("V124 DONE failures=", failures)
	quit(1 if failures else 0)


func _test_journal_scroll() -> void:
	journal._open_page("gunluk")
	await _wait(0.3)
	for side in ["LeftPage", "RightPage"]:
		var scroll: ScrollContainer = journal.get_node("BookRoot/%s/Scroll" % side)
		scroll.visible = true
		var content := scroll.get_child(0) as Control
		content.custom_minimum_size.y = 900
		await _wait(0.1)
		scroll.scroll_vertical = 0
		var at := scroll.get_global_rect().get_center()
		_touch(0, at, true)
		for i in 5:
			_drag(0, at - Vector2(0, 12.0 * (i + 1)), Vector2(0, -12))
		var moved := scroll.scroll_vertical
		check(moved > 20, side + " parmakla kayar", moved)
		_touch(1, at, true)
		_drag(1, at, Vector2(0, 40))
		_touch(1, at, false)
		check(scroll.scroll_vertical == moved, side + " ikinci parmak listeyi oynatmaz", scroll.scroll_vertical)
		_drag(0, at - Vector2(0, 80), Vector2(0, -20))
		check(scroll.scroll_vertical > moved, side + " ilk parmak sürdürür", scroll.scroll_vertical)
		_touch(0, at, false)
		content.custom_minimum_size.y = 0
	journal.close_journal()
	await _wait(0.3)


func _test_arrows() -> void:
	var before: int = GameSettings.touch_layout
	GameSettings.touch_layout = GameSettings.TouchLayout.ARROWS
	hud.refresh_touch_controls()
	await _wait(0.2)
	var left: Control = hud._arrows[0]
	var right: Control = hud._arrows[1]
	var edge := left.get_global_rect().position + Vector2(2, left.size.y * 0.5)
	hud._input(_ev(0, edge, true))
	check(inp.move_vector.x < 0.0, "ok kenarı yürütür", inp.move_vector)
	await _wait(0.2)
	var d := InputEventScreenDrag.new()
	d.index = 0
	d.position = edge
	hud._input(d)
	check(inp.move_vector.x < 0.0, "basılı ok küçülünce yürüme sürer", inp.move_vector)
	var rc := right.get_global_rect().get_center()
	hud._input(_ev(1, rc, true))
	check(inp.move_vector.x > 0.0, "ikinci parmak yönü devralır", inp.move_vector)
	var out := InputEventScreenDrag.new()
	out.index = 1
	out.position = rc + Vector2(0.0, -400.0)
	hud._input(out)
	check(inp.move_vector.x < 0.0, "ikinci parmak okun dışına kayınca ilk parmak yürütür", inp.move_vector)
	out.position = rc
	hud._input(out)
	check(inp.move_vector.x > 0.0, "ikinci parmak oka dönünce yönü geri alır", inp.move_vector)
	hud._input(_ev(0, edge, false))
	check(inp.move_vector.x > 0.0, "ilk parmak kalkınca hareket sürer", inp.move_vector)
	hud._input(_ev(0, edge, true))
	hud._input(_ev(0, edge, false))
	check(inp.move_vector.x > 0.0, "son parmak kalkınca basılı olana döner", inp.move_vector)
	hud._input(_ev(1, rc, false))
	check(inp.move_vector.x == 0.0, "tüm parmaklar kalkınca durur", inp.move_vector)
	GameSettings.touch_layout = before
	hud.refresh_touch_controls()
	await _wait(0.1)


func _ev(index: int, at: Vector2, down: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = at
	e.pressed = down
	return e


func _test_journal_button() -> void:
	var at: Vector2 = hud.btn_journal.get_global_rect().get_center()
	hud._input(_ev(3, at, true))
	check(not hud._swipes.has(3), "günlük düğmesinden atılma kaydırması başlamaz")
	hud._input(_ev(3, at, false))


func _test_pause_and_back() -> void:
	var at: Vector2 = hud.btn_jump.get_global_rect().get_center()
	hud._input(_ev(4, at, true))
	check(not hud._btn_touch.is_empty(), "zıpla basılı")
	hud.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(hud._btn_touch.is_empty(), "arka planda basılı düğme bırakılır")
	await _wait(0.3)
	if journal.visible:
		journal.close_journal()
	await _wait(0.3)
	GameSettings.back_hint_count = 0
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait(0.2)
	var hint: Label = inp._back_hint
	var ok := hint != null and hint.is_visible_in_tree()
	check(ok, "geri ipucu ekranda")
	if ok:
		var r := hint.get_global_rect()
		var view := hint.get_viewport_rect()
		check(view.encloses(r) and absf(r.get_center().x - view.get_center().x) < 2.0, "geri ipucu ortada", r)
	await _wait(1.6)


func _test_safe_fit() -> void:
	## Autoload'lardan önce derlenmesin diye çalışırken yüklenir.
	var panel: Control = load("res://scripts/ui/gothic_modal_panel.gd").new()
	panel.setup("Deneme", Vector2(554, 310))
	var host := CanvasLayer.new()
	root.add_child(host)
	host.add_child(panel)
	await process_frame
	var view := panel.get_viewport_rect()
	check(panel.frame.scale == Vector2.ONE and panel.frame.get_global_rect().get_center().distance_to(view.get_center()) < 1.0, "çentiksiz panel ortada ve tam boy", panel.frame.get_global_rect())
	inp.fit_to_safe(panel.frame, Vector2(554, 310), Rect2(0, 0, 500, 300))
	check(panel.frame.scale.x < 1.0 and is_equal_approx(panel.frame.scale.x, panel.frame.scale.y), "dar alanda orantılı küçülür", panel.frame.scale)
	host.free()
	await process_frame


func _test_stone() -> void:
	var room := await _enter(&"decay_weight")
	var stone := room.get_node("WeightStone") as CharacterBody2D
	var plate := room.get_node("Interactive/PressurePlate") as Node2D
	stone.global_position = plate.global_position + Vector2(-30, 0)
	await _wait(0.3)
	player.global_position = stone.global_position + Vector2(-20, 0)
	inp.set_move_vector(Vector2.RIGHT)
	await _wait(1.6)
	inp.set_move_vector(Vector2.ZERO)
	await _wait(0.2)
	check(player.global_position.x > plate.global_position.x + 20.0, "oyuncu taşın yanından geçti", player.global_position.x)
	check(plate.is_pressed() and absf(stone.global_position.x - plate.global_position.x) < 12.0, "taş plakanın ortasında kaldı", stone.global_position.x)
	var x := stone.global_position.x
	await stone.step_push(1.0, player)
	check(stone.global_position.x > x + 20.0, "Etkileş taşı plakadan iter", stone.global_position.x)
	hud._on_live_feedback(&"x", true)
	check(hud.hint_label.visible, "canlı geri bildirim görünür")
	var parent := hud.get_parent()
	parent.remove_child(hud)
	hud._on_live_feedback(&"x", true)
	parent.add_child(hud)
	await _wait(0.1)


func _test_spark() -> void:
	var wave_script := load("res://scripts/player/soul_slash_wave.gd")
	var hits := [0]
	var target := StaticBody2D.new()
	target.collision_layer = 0
	target.set_script(_hit_script())
	target.set("hits", hits)
	root.add_child(target)
	var wave: Node = wave_script.new()
	root.add_child(wave)
	wave._touch(target)
	check(hits[0] == 0, "gövdesiz hedefe vuruş kare sonuna kalır", hits[0])
	await process_frame
	await process_frame
	check(hits[0] == 1, "vuruş bir kez işlenir", hits[0])
	target.free()
	if is_instance_valid(wave):
		wave.free()


func _hit_script() -> GDScript:
	var s := GDScript.new()
	s.source_code = "extends StaticBody2D\nvar hits: Array\nfunc receive_sword_hit(_a: Node, _d: float, _c: int) -> void:\n\thits[0] += 1\n"
	s.reload()
	return s


func _test_first_possession() -> void:
	check(sm._write_atomic(sm.SAVE_PATH, sm._build_fresh_commit_data()), "yeni oyun kaydı yazıldı")
	rm.enter_room(&"decay_weight")
	await _wait(0.4)
	dm.clear()
	gate.set_story(false)
	sm.save_game()
	root.get_node("CurseManager")._reload_committed()
	await _wait(0.5)
	check(rm._current == &"decay_weight", "mühürsüz ilk ele geçirilme odayı korur", rm._current)
	var data: Dictionary = sm._build_fresh_commit_data()
	data["commit_reason"] = "seal"
	sm._write_atomic(sm.SAVE_PATH, data)
	root.get_node("CurseManager")._reload_committed()
	await _wait(0.5)
	check(rm._current == &"awakening", "mühürden sonra mühür odasına döner", rm._current)


func _test_bond_wave() -> void:
	var pm: Node = root.get_node("PuzzleManager")
	var room := await _enter(&"core_seal_chamber")
	var bond := room.get_node("Interactive/Bond1") as Node2D
	var wave: Node2D = load("res://scripts/player/soul_slash_wave.gd").new()
	room.add_child(wave)
	wave.global_position = bond.global_position + Vector2(-40, -40)
	for i in 30:
		dm.clear()
		gate.set_story(false)
		await physics_frame
	check(pm.is_solved(&"core_seal_bond_1"), "ilk bağ kesildi")
	check(not is_instance_valid(wave), "dalga bağda biter")
	await _wait(0.6)
	check(not pm.is_solved(&"core_seal_bond_2"), "tek dalga ikinci bağı kesmez")


func _test_shrine_dash() -> void:
	root.get_node("GameState").player_progress_knowledge["ability_shadow_dash"] = true
	var room := await _enter(&"mirrors_shrine")
	var barrier := room.get_node("Interactive/Barrier3") as Node2D
	player.global_position = barrier.global_position + Vector2(-26, 0)
	player.velocity = Vector2.ZERO
	await _wait(0.4)
	player._facing = 1.0
	player._on_dash()
	await _wait(0.8)
	var x := player.global_position.x
	check(x > barrier.global_position.x + 11.0 and x < 772.0 and player.is_on_floor(), "son bariyerden atılan zeminde kalır", x)


func _test_shilda_after_final() -> void:
	var gs: Node = root.get_node("GameState")
	var keeper: Node = get_first_node_in_group("keeper")
	check(keeper != null, "Shilda düğümü bulundu")
	if keeper == null:
		return
	await _enter(&"core")
	check(keeper.visible, "finalden önce Çekirdek'te")
	gs.set_story_flag(&"game_completed", true)
	await _enter(&"core_bloom_garden")
	await _enter(&"core")
	check(not keeper.visible, "finalden sonra Çekirdek'te değil")
	gs.set_story_flag(&"game_completed", false)


## Sahne değişirken kurulan kart ağaca giremezse bölge duyurulmuş sayılmaz, sonraki istek yeni kart kurar.
func _test_orphan_title_card() -> void:
	var card_script: GDScript = load("res://scripts/ui/region_title_card.gd")
	var known: Dictionary = root.get_node("GameState").player_progress_knowledge
	known["regions_announced"] = []
	var old: Node = card_script.instance
	var orphan: Node = card_script.new()
	card_script.instance = orphan
	card_script._host = null
	orphan.display_card("mirrors")
	check((known["regions_announced"] as Array).is_empty(), "ağaca girmemiş kart bölgeyi tüketmez")
	card_script.show_region_title("mirrors")
	await _wait(0.2)
	var now: Node = card_script.instance
	check(now != orphan and now.is_inside_tree() and (known["regions_announced"] as Array).has("mirrors"), "sonraki istek yeni kartla duyurur")
	if is_instance_valid(old) and old != now:
		old.queue_free()


## ODA 08 (decay_shilda_wall) canlı duvar kırma regresyonu: sol sınır x>=500, cesetten geçme,
## sekme sonrası ikinci hücumla duvarın yıkılması ve sıkışma/pençe spamı olmaması.
func _test_shilda_wall_live() -> void:
	var gs: Node = root.get_node("GameState")
	var pm: Node = root.get_node("PuzzleManager")
	pm.solved.erase("decay_shilda_wall_broken")
	var pz: Dictionary = gs.world_memory_state.get("puzzles", {})
	pz.erase("decay_shilda_wall_broken")
	var walls: Dictionary = gs.world_memory_state.get("walls", {})
	walls.erase("decay_shilda_wall")
	gs.world_memory_state["walls"] = walls
	gs.player_progress_knowledge["wall_chase_deaths"] = 0
	var room := await _enter(&"decay_shilda_wall")
	root.get_node("CurseManager").restore_curse(0.0)
	gs.hearts = gs.max_hearts
	var wall := room.get_node("Interactive/CrackedWall") as StaticBody2D
	wall.sync_from_state()
	var keeper := get_first_node_in_group("keeper") as CharacterBody2D
	check(wall != null and keeper != null and not wall.is_broken(), "ODA 08 canlı: duvar ve Shilda hazır")
	if wall == null or keeper == null:
		return
	## Yerde ceset varken Shilda cesede takılmamalı.
	var corpse: Node2D = (load("res://scenes/world/corpse.tscn") as PackedScene).instantiate()
	room.add_child(corpse)
	corpse.call("setup_from_data", {"id": "v124_wall_corpse", "room": "decay_shilda_wall", "position": {"x": 830.0, "y": 288.0}, "echo_id": "v124_wall_echo", "life_index": 1})
	## 1) Sol sınır testi: oyuncu solda (x=490, bulut kenarı) iken Shilda sola hücum etse de x>=500 kalır.
	keeper.global_position = Vector2(560.0, 288.0)
	player.global_position = Vector2(490.0, 288.0)
	player.velocity = Vector2.ZERO
	keeper.start_encounter(&"shilda_wall")
	keeper.set("_attack_grace", 0.0)
	keeper.set("_combat_timer", 0.02)
	var min_x := keeper.global_position.x
	for _i in 90:
		dm.clear()
		gate.set_story(false)
		root.get_node("CurseManager").restore_curse(0.0)
		gs.hearts = gs.max_hearts
		await physics_frame
		min_x = minf(min_x, keeper.global_position.x)
	check(min_x >= 499.5, "ODA 08 canlı: Shilda sol sınırda kalır (x>=500)", min_x)
	## 2) Duvar kırma canlı döngüsü: iki gerçek hücum + sekme ile CrackedWall yıkılır.
	keeper.global_position = Vector2(760.0, 288.0)
	keeper.set("_combat_phase", &"idle")
	keeper.set("_combat_timer", 0.02)
	keeper.set("_attack_grace", 0.0)
	var saw_hit_1 := false
	var rebound_x := 9999.0
	for _f in 720:
		dm.clear()
		gate.set_story(false)
		root.get_node("CurseManager").restore_curse(0.0)
		gs.hearts = gs.max_hearts
		## Oyuncuyu duvar önünde tutup hücum başladığında yukarı çekerek darbenin duvara gitmesini sağla.
		var phase: StringName = keeper.get("_combat_phase")
		if phase == &"charge":
			player.global_position = Vector2(920.0, 180.0)
		else:
			player.global_position = Vector2(945.0, 288.0)
		player.velocity = Vector2.ZERO
		await physics_frame
		min_x = minf(min_x, keeper.global_position.x)
		if not saw_hit_1 and wall.hits() >= 1:
			saw_hit_1 = true
			rebound_x = keeper.global_position.x
		if wall.is_broken():
			break
	check(saw_hit_1, "ODA 08 canlı: ilk hücum duvarı çatlattı")
	check(rebound_x <= 920.0, "ODA 08 canlı: ilk çarpma sonrası sekme yeterli", rebound_x)
	check(wall.is_broken() and pm.is_solved(&"decay_shilda_wall_broken"), "ODA 08 canlı: ikinci hücum duvarı yıktı", [wall.hits(), wall.is_broken()])
	check(min_x >= 499.5, "ODA 08 canlı: tüm savaşta x>=500 korundu", min_x)
	keeper.end_encounter(false)
	if is_instance_valid(corpse):
		corpse.queue_free()
	await process_frame


## Kitap Ara Sahne Tekrar İzleme testi: izlenmeyen gizli, izlenen görünür, cs01 ve cs06_new_horizon
## tekrar izleme siyahta takılmaz ve hiçbir hikâye/görülme bayrağını değiştirmez.
func _test_journal_cutscene_replay() -> void:
	var gs: Node = root.get_node("GameState")
	var co: GDScript = load("res://scripts/ui/cinematic_overlay.gd")
	await _enter(&"awakening")
	## Tüm görülme bayraklarını temizle → izlenmeyenler günlükte görünmemeli.
	var flags: Dictionary = gs.world_memory_state.get("flags", {})
	for item in journal.CUTSCENE_CATALOG:
		flags.erase(String(co.flag_name(String(item[0]))))
	co._fallback_seen_flags.clear()
	gs.set_story_flag(&"game_completed", false)
	gs.set_shilda_named(false)
	journal.open_journal()
	await process_frame
	var replays_before: Array = journal._entries.filter(func(e): return e is Dictionary and String(e.get("kind", "")) == "cutscene_replay")
	check(replays_before.is_empty(), "kitap tekrar: izlenmeyen ara sahneler gizli", replays_before.size())
	journal.close_journal()
	## Yalnız cs01, cs02 ve cs06_new_horizon izlenmiş olsun (fin02b otomatik açılır; cs03 gizli kalır).
	co.mark_seen(self, "cs01_awakening_rift")
	co.mark_seen(self, "cs02_shilda_garden")
	co.mark_seen(self, "cs06_new_horizon")
	journal.open_journal()
	await process_frame
	var replay_ids: Array = []
	var cs02_idx := -1
	var cs01_idx := -1
	for i in journal._entries.size():
		var e: Dictionary = journal._entries[i]
		if String(e.get("kind", "")) == "cutscene_replay":
			var cid := String(e.get("cutscene_id", ""))
			replay_ids.append(cid)
			if cid == "cs01_awakening_rift":
				cs01_idx = i
			elif cid == "cs02_shilda_garden":
				cs02_idx = i
	check(replay_ids == ["cs01_awakening_rift", "cs02_shilda_garden", "fin02b_shard_pull", "cs06_new_horizon"],
		"kitap tekrar: yalnız izlenen sahneler sıralı görünür", replay_ids)
	check(cs02_idx >= 0, "kitap tekrar: cs02 listede")
	if cs02_idx >= 0:
		var btn_item := journal.entry_list.get_child(cs02_idx) as Button
		journal._on_entry_selected(cs02_idx)
		check(not btn_item.text.contains("Shilda") and not journal.detail_title.text.contains("Shilda"),
			"kitap tekrar: ad bilinmeden Shilda maskelenir", [btn_item.text, journal.detail_title.text])
	var rbtn := journal.find_child("ReplayCutsceneBtn", true, false) as Button
	check(rbtn != null and rbtn.visible, "kitap tekrar: Tekrar İzle düğmesi görünür")
	## Düğmeden headless tekrar izleme: günlüğü kapatır, bayrak yazmadan oynatır, günlüğe geri döner.
	var flags_snap := var_to_str([gs.world_memory_state.get("flags", {}).duplicate(true), gs.story_flags.duplicate(true)])
	if cs01_idx >= 0 and rbtn != null:
		journal._on_entry_selected(cs01_idx)
		rbtn.pressed.emit()
		for _w in 120:
			await process_frame
			if journal.visible and not journal.get("_replaying_cutscene"):
				break
		check(journal.visible and not journal.get("_replaying_cutscene"), "kitap tekrar: düğme sonrası günlüğe döner")
	journal.close_journal()
	## Gerçek oynatma yolu (debug_force_play=true): cs01 ve cs06_new_horizon siyahta kalmaz, bayrak değiştirmez.
	co.debug_force_play = true
	for cid in ["cs01_awakening_rift", "cs06_new_horizon"]:
		var done := [false]
		var runner := func() -> void:
			await co.play_replay(self, cid)
			done[0] = true
		runner.call()
		var ov: Node = null
		for _w in 30:
			ov = co.get_active_overlay()
			if ov != null:
				break
			await process_frame
		check(ov != null and bool(ov.get("_replay_mode")) and not bool(ov.get("_write_flag")),
			"kitap tekrar %s: replay modu aktif ve bayraksız" % cid)
		if ov != null:
			check(int(ov.get("_phase")) != int(co.Phase.BREATH), "kitap tekrar %s: 0 nefes gecikmesi" % cid, ov.get("_phase"))
			var limit := Time.get_ticks_msec() + 3000
			while is_instance_valid(ov) and int(ov.get("_phase")) != int(co.Phase.PLAYING) and Time.get_ticks_msec() < limit:
				await process_frame
			ov._finish(true)
			var cur_a := 1.0
			limit = Time.get_ticks_msec() + 4000
			while not done[0] and Time.get_ticks_msec() < limit:
				if is_instance_valid(ov) and ov.get("_fade_curtain") != null:
					cur_a = (ov.get("_fade_curtain") as ColorRect).modulate.a
				await process_frame
			check(done[0] and not co.is_playing() and gate.current_layer() == 0,
				"kitap tekrar %s: siyahta kalmadan kapandı" % cid, [done[0], gate.current_layer(), cur_a])
			check(cur_a < 0.2, "kitap tekrar %s: siyah perde açıldı" % cid, cur_a)
	co.debug_force_play = false
	var flags_after := var_to_str([gs.world_memory_state.get("flags", {}).duplicate(true), gs.story_flags.duplicate(true)])
	check(flags_after == flags_snap and not co.has_seen(self, "cs03_subject_14"),
		"kitap tekrar: hiçbir hikâye veya görülme bayrağı değişmez")
