extends SceneTree
## Gotik kapı sistemi testi: boyut/katmanlar, açık kapı geçişi, çift dokunuş koruması,
## kilitli kapı mesajları + mühür, çözülünce geçiş, ölümden sonra kilit geri gelmez.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/door_audit.gd
var failures := 0
var _changes := 0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("DOOR ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _door_in(rm: Node, room_id: StringName, target: StringName) -> Area2D:
	var root: Node = (rm._rooms[room_id] as Dictionary)["root"]
	for n in root.find_children("*", "Area2D", true, false):
		if n.get_script() and String(n.get_script().resource_path).ends_with("room_transition.gd") \
				and n.target_room_id == target:
			return n
	return null


func _wait_transition(door_script) -> float:
	var t := 0.0
	while door_script.is_transitioning() and t < 5.0:
		await create_timer(0.05).timeout
		t += 0.05
	return t


func _run() -> void:
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("DOOR SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	var state := root.get_node("GameState")
	var gate := root.get_node("UiGate")
	var pm := root.get_node("PuzzleManager")
	var dm := root.get_node("DialogueManager")
	state.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.3).timeout
	dm.clear()
	gate.set_story(false)
	var rm := root.get_node("RoomManager")
	rm.room_changed.connect(func(_a, _b): _changes += 1)
	rm.enter_room(&"awakening", &"default")
	await create_timer(0.3).timeout
	var player: CharacterBody2D = current_scene.get_node("Player")
	var player_h := 74.0
	var ps := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	if ps and ps.sprite_frames:
		var tex := ps.sprite_frames.get_frame_texture(&"idle", 0)
		if tex:
			## Hücre değil, karakterin Texture2D mantıksal boyutuna göre görünen boyu.
			var img := tex.get_image()
			if img and img.get_height() > 0:
				player_h = float(img.get_used_rect().size.y) * (float(tex.get_height()) / float(img.get_height())) * absf(ps.scale.y)

	## 1) Görsel: katmanlar + boy oranı.
	var door := _door_in(rm, &"awakening", &"awakening_balcony")
	check(door != null, "awakening → balcony door found")
	if door == null:
		quit(1)
		return
	var frame := door.get_node_or_null("DoorFrame") as Sprite2D
	check(door.get_node_or_null("DoorBack") != null and frame != null and door.get_node_or_null("DoorInnerLight") != null, "door layers back/light/frame exist")
	var ratio := float(frame.texture.get_height()) / player_h if frame else 0.0
	## master_v2_b tutam dahil 79 px (saçsız kafatası 77 px → 1.51x; tutam dahil 116/79 = 1.47x).
	check(ratio >= 1.45 and ratio <= 2.5, "door height %.2fx player (%.0f px)" % [ratio, player_h])
	check(door.get_node("DoorBack").z_index == 0 and door.get_node("DoorFrame").z_index == 0, "door drawn behind the player (z_index == 0)")
	check(not door.is_locked() and not (door.get_node("DoorSeal") as Sprite2D).visible, "open door has no seal")
	check(door.get_glow_kind() == &"normal", "open door glow = normal")
	var legacy_visible := 0
	for c in door.get_parent().get_children():
		if c is Sprite2D and (c as Sprite2D).visible and (c as Sprite2D).texture \
				and String((c as Sprite2D).texture.resource_path).ends_with("door_closed.png") \
				and absf((c as Sprite2D).position.x - door.position.x) < 48.0:
			legacy_visible += 1
	check(legacy_visible == 0, "legacy small door sprite hidden")

	## 2) Açık kapı geçişi + çift dokunuş.
	player.global_position = door.global_position + Vector2(-30, 0)
	await create_timer(0.1).timeout
	_changes = 0
	door.on_interact(player)
	door.on_interact(player) ## ikinci dokunuş yok sayılmalı
	check(door.is_transitioning(), "transition started")
	check(gate.blocks_movement(), "input blocked during transition")
	await create_timer(0.12).timeout
	check(player.scripted_walk and ps.animation == &"walk", "walk-in plays walk anim [%s]" % ps.animation)
	var waited := await _wait_transition(door)
	check(not door.is_transitioning(), "transition finished (%.2fs)" % waited)
	check(rm.get_active_room_id() == &"awakening_balcony", "arrived in target room (%s)" % rm.get_active_room_id())
	check(_changes == 1, "double interact → single room change (%d)" % _changes)
	check(not gate.blocks_movement(), "control returned")
	check(not player.scripted_walk and player.modulate == Color.WHITE, "player state restored")
	check(current_scene.get_tree().root.get_node_or_null("DoorFade") == null, "fade layer freed")

	## 3) Kilitli kapı (Paket B: Ses Geçidi halka kapısı → Nöbet Odası).
	rm.enter_room(&"awakening_passage", &"default")
	await create_timer(0.3).timeout
	var ldoor := _door_in(rm, &"awakening_passage", &"awakening_vigil")
	check(ldoor != null, "passage rings locked door found")
	if ldoor:
		var was_solved: bool = pm.is_solved(&"awakening_passage_rings")
		check(not was_solved and ldoor.is_locked(), "door locked before puzzle")
		await create_timer(0.05).timeout
		check((ldoor.get_node("DoorSeal") as Sprite2D).visible, "seal visible while locked")
		var leaves := ldoor.get_node("DoorLeaves") as Sprite2D
		var threshold := ldoor.get_node("DoorInnerLight") as Sprite2D
		var caption := ldoor.get_node("DoorLabel") as Label
		check(leaves.visible and not threshold.visible and caption.text.ends_with("Mühürlü"), "locked door shows leaves and no travel prompt")
		check(ldoor.get_glow_kind() == &"cursed" and ldoor.get_interact_label() == "Mühürlü Kapı", "locked glow=cursed, label=Mühürlü Kapı")
		var msgs := []
		for i in 3:
			dm.clear()
			ldoor._last_locked_ms = -10000
			ldoor.on_interact(player)
			msgs.append(ldoor._locked_tries)
			await create_timer(0.05).timeout
		check(rm.get_active_room_id() == &"awakening_passage", "locked door does not travel")
		dm.clear()
		check(not ldoor.is_transitioning() and not gate.blocks_movement(), "locked door leaves control (after message)")
		var before: int = ldoor._locked_tries
		ldoor.on_interact(player) ## debounce: hemen tekrar → sayılmaz
		check(ldoor._locked_tries == before, "locked spam debounced")
		var variants := {}
		for i in 4:
			variants[ldoor.locked_message if i == 0 else String(ldoor.LOCKED_VARIANTS[i - 1])] = true
		check(variants.size() == 4, "4 distinct locked messages")
		dm.clear()
		## Çöz → mühür kalkar → geçer.
		pm.mark_solved(&"awakening_passage_rings")
		await create_timer(0.05).timeout
		check(not ldoor.is_locked() and not (ldoor.get_node("DoorSeal") as Sprite2D).visible, "solved → seal hidden")
		check(not leaves.visible and threshold.visible and caption.text.ends_with("Geç"), "unlocked door shows lit threshold and travel prompt")
		## Ölüm → kilit geri gelmez.
		state.damage(99)
		var death := root.get_node("DeathManager")
		var t := 0.0
		while death.is_dying and t < 20.0:
			await create_timer(0.25).timeout
			t += 0.25
			dm.clear()
		check(not death.is_dying, "death finished")
		check(pm.is_solved(&"awakening_passage_rings") and not ldoor.is_locked(), "lock stays open after death")
		rm.enter_room(&"awakening_passage", &"default")
		await create_timer(0.3).timeout
		dm.clear()
		gate.set_story(false)
		player.global_position = ldoor.global_position + Vector2(-30, 0)
		_changes = 0
		ldoor.on_interact(player)
		await _wait_transition(ldoor)
		check(rm.get_active_room_id() == &"awakening_vigil", "unlocked door travels (%s)" % rm.get_active_room_id())
	## 4) Gözlem Balkonu (Paket B: mahzen emekli): Ses Geçidi tarafından girilince geçiş bölgesi
	## işaretlenir, ruh mührü yok, oyuncu hapsolmaz (karşı yakaya yürüyebilir).
	gate.set_story(false)
	check(not pm.is_solved(&"awakening_balcony_crossed"), "balcony crossing starts unsolved")
	rm.enter_room(&"awakening_balcony", &"from_awakening_passage")
	await create_timer(0.4).timeout
	dm.clear()
	gate.set_story(false)
	var start_x := player.global_position.x
	await process_frame
	Input.action_press(&"ui_left")
	await create_timer(0.35).timeout
	Input.action_release(&"ui_left")
	await create_timer(0.2).timeout
	dm.clear()
	check(pm.is_solved(&"awakening_balcony_crossed"), "crossing zone marks crossed when entering from passage side")
	check(player.global_position.x < 840.0 and not root.get_node("DeathManager").is_dying, "player walks past the crossing zone from passage side (%.0f → %.0f)" % [start_x, player.global_position.x])
	var balc_root: Node = rm._rooms[&"awakening_balcony"]["root"]
	check(get_nodes_in_group("soul_seal").filter(func(n): return balc_root.is_ancestor_of(n)).is_empty(), "no soul seal barrier on balcony")
	## 5) Ayna Tapınağı yan kapısı: bulunabilir olmalı, dönüş spawn'ı sahnede tanımlı olmalı.
	var shrine_scene := load("res://scenes/rooms/mirrors_shrine.tscn") as PackedScene
	var st := shrine_scene.get_state()
	var scene_has_spawn := false
	for i in st.get_node_count():
		if st.get_node_name(i) == &"from_mirrors_labyrinth":
			scene_has_spawn = true
	check(scene_has_spawn, "shrine_spawn_exists: mirrors_shrine scene defines from_mirrors_labyrinth")
	var sdoor := _door_in(rm, &"mirrors_labyrinth", &"mirrors_shrine")
	check(sdoor != null and sdoor.name == &"Door_mirrors_shrine", "shrine forward door present in mirrors_labyrinth")
	if sdoor:
		check(sdoor.door_title == "Ayna Tapınağı" and sdoor.get_node_or_null("DoorLabel") != null \
				and sdoor.get_node_or_null("DoorInnerLight") != null \
				and sdoor.get_node_or_null("DoorMark") != null, "shrine_door_marked: title + label + glow + mark")
		var smark := sdoor.get_node_or_null("DoorMark") as Sprite2D
		check(smark != null and smark.visible and smark.modulate.a > 0.0, "shrine DoorMark visible, alpha > 0")
	var missing: Array = []
	var main_script: Script = current_scene.get_script()
	var side_doors: Dictionary = main_script.get_script_constant_map()["SIDE_DOORS"]
	for rid in side_doors.keys():
		for d in side_doors[rid]:
			var tgt := StringName(String(d["to"]))
			if not rm.has_room(tgt):
				missing.append("%s(room)" % tgt)
				continue
			var scn := load(String((rm._rooms[tgt] as Dictionary).get("scene_path", "res://scenes/rooms/%s.tscn" % tgt))) as PackedScene
			var tst := scn.get_state() if scn else null
			var found := false
			if tst:
				for i in tst.get_node_count():
					if tst.get_node_name(i) == StringName("from_%s" % rid):
						found = true
			if not found:
				missing.append("%s<-%s" % [tgt, rid])
	var shrine_missing := missing.filter(func(m): return String(m).begins_with("mirrors_shrine"))
	var other_missing := missing.filter(func(m): return not String(m).begins_with("mirrors_shrine"))
	check(shrine_missing.is_empty(), "all_side_doors_have_spawn (mirrors_shrine) %s" % str(shrine_missing))
	print("DOOR WARN scene lacks from_<src> marker (built at runtime by main.gd): ", other_missing)
	## 6) Kapı etiketleri (gerçek metin boyu) hiçbir odada üst üste binmemeli.
	var overlaps: Array = []
	for rid2 in rm._rooms.keys():
		rm.enter_room(rid2, &"default")
		await create_timer(0.25).timeout
		dm.clear()
		gate.set_story(false)
		var rects: Array = []
		for dn in root.get_tree().get_nodes_in_group("room_door"):
			var lbl := dn.get_node_or_null("DoorLabel") as Label
			if lbl == null or not (rm._rooms[rid2]["root"] as Node).is_ancestor_of(dn):
				continue
			var font := lbl.get_theme_default_font()
			var fs := lbl.get_theme_font_size("font_size")
			var tw := 0.0
			for ln in lbl.text.split("\n"):
				tw = maxf(tw, font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			var th := font.get_height(fs) * 2.0
			## Headless'ta kamera yok. Etiket, metin genişliğiyle ölçülür ve oda sınırından 16 px içeride kalır.
			var rw: float = rm.get_room_bounds(rid2).size.x
			var box_x := clampf(dn.global_position.x - lbl.size.x * 0.5, 16.0, rw - 16.0 - lbl.size.x)
			var cx := box_x + lbl.size.x * 0.5
			var ly: float = dn.global_position.y + lbl.position.y
			rects.append([Rect2(cx - tw * 0.5, ly, tw, th), String(dn.name)])
		for a in rects.size():
			for b in range(a + 1, rects.size()):
				if (rects[a][0] as Rect2).intersects(rects[b][0]):
					overlaps.append("%s: %s/%s" % [rid2, rects[a][1], rects[b][1]])
	check(overlaps.is_empty(), "no_door_labels_overlap %s" % str(overlaps))
	print("DOOR_AUDIT failures=", failures)
	sm.delete_all_save_files()
	quit(1 if failures else 0)
