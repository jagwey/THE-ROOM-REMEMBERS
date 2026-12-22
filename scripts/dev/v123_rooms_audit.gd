extends SceneTree
## v1.23 Oda Görselleri Entegrasyon Denetimi — D3b (ODA 27/28, ODA 02, ODA 03).
## 14 onaylı PNG'nin piksel/hiza sözleşmesini, sahne/betik bağlantısını, gerçek diken ölümü
## köprü cesedi gizlemesini, halo baskılamasını (dokunma isabeti korunarak) ve halka rotasyonunu doğrular.
##
## Headless denetim:
##   TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/v123_rooms_audit.gd
## Canlı ekran görüntüsü yakalama (gamescope headless altında):
##   TORIMON_TEST=1 godot --path . --audio-driver Dummy -s res://scripts/dev/v123_rooms_audit.gd -- --shots <mutlak_klasor>

const EXPECTED_ASSETS := {
	"res://assets/backgrounds/core/far_alt.png": Vector2i(640, 360),
	"res://assets/backgrounds/awakening/balcony_arch.png": Vector2i(960, 360),
	"res://assets/props/balcony_gap_ruin.png": Vector2i(240, 72),
	"res://assets/props/corpse_bridge.png": Vector2i(96, 44),
	"res://assets/props/ring_pedestal_1.png": Vector2i(40, 56),
	"res://assets/props/ring_pedestal_3.png": Vector2i(40, 56),
	"res://assets/props/ring_pedestal_4.png": Vector2i(40, 56),
	"res://assets/props/ring_pedestal_1_lit.png": Vector2i(40, 56),
	"res://assets/props/ring_pedestal_3_lit.png": Vector2i(40, 56),
	"res://assets/props/ring_pedestal_4_lit.png": Vector2i(40, 56),
	"res://assets/props/rift_echo_stele.png": Vector2i(192, 56),
	"res://assets/props/memory_rift_ring.png": Vector2i(116, 116),
	"res://assets/props/passage_mass.png": Vector2i(180, 42),
	"res://assets/props/passage_steps.png": Vector2i(160, 66),
}

const NEON_SAT := 0.72
const NEON_VAL := 0.72

var passes := 0
var failures := 0
var shots_dir := ""
var sm: Node
var rm: Node
var gs: Node
var dm: Node
var gate: Node
var death_mgr: Node
var corpse_mgr: Node


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	var uargs := OS.get_cmdline_user_args()
	for i in uargs.size():
		if uargs[i] == "--shots" and i + 1 < uargs.size():
			shots_dir = uargs[i + 1]
	call_deferred("_run")


func check(ok: bool, label: String, detail: Variant = "") -> void:
	var suffix := "" if str(detail) == "" else " :: %s" % str(detail)
	print("V123R %s %s%s" % ["PASS" if ok else "FAIL", label, suffix])
	if ok:
		passes += 1
	else:
		failures += 1


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _snap(label: String) -> void:
	if shots_dir.is_empty():
		return
	dm.clear()
	gate.set_story(false)
	for _i in 10:
		await process_frame
	dm.clear()
	gate.set_story(false)
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_viewport().get_texture().get_image()
	var path := shots_dir.path_join(label + ".png")
	var err := img.save_png(path)
	check(err == OK, "shot saved: %s" % label, "" if err == OK else "err=%d" % err)


func _enter(room_id: StringName) -> Node:
	rm.enter_room(room_id, &"default", false)
	await _wait(0.25)
	dm.clear()
	gate.clear_all_cutscenes()
	gate.set_story(false)
	return rm.get_active_room_root()


func _drain_dialogue() -> Array[String]:
	var lines: Array[String] = []
	var safety := 0
	while dm.is_open and safety < 24:
		var line := String(dm.get("_current_text")) if "_current_text" in dm else ""
		if not line.is_empty():
			lines.append(line)
		dm.advance()
		await _wait(0.05)
		safety += 1
	return lines


func _screen_pos(hud: Node, world: Vector2) -> Vector2:
	return hud.get_viewport().get_canvas_transform() * world


func _run() -> void:
	sm = root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("V123R SKIP (run with TORIMON_TEST=1)")
		quit(1)
		return
	if not shots_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(shots_dir)
	rm = root.get_node("RoomManager")
	gs = root.get_node("GameState")
	dm = root.get_node("DialogueManager")
	gate = root.get_node("UiGate")
	death_mgr = root.get_node("DeathManager")
	corpse_mgr = root.get_node("CorpseManager")

	_audit_assets_and_pixels()

	dm.clear()
	gate.clear_all_cutscenes()
	gate.set_story(false)
	sm.reset_all_runtime_state()
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.4)
	dm.clear()
	gate.set_story(false)

	await _audit_rooms_27_28()
	await _audit_room_02_balcony()
	await _audit_room_03_passage()

	print("V123_ROOMS_AUDIT passes=%d failures=%d" % [passes, failures])
	sm.delete_all_save_files()
	quit(1 if failures > 0 else 0)


func _audit_assets_and_pixels() -> void:
	var loaded_count := 0
	for path in EXPECTED_ASSETS.keys():
		var expected_size: Vector2i = EXPECTED_ASSETS[path]
		var exists := FileAccess.file_exists(path)
		check(exists, "asset exists: %s" % path)
		if not exists:
			continue
		var tex := load(path) as Texture2D
		check(tex != null, "asset loads as Texture2D: %s" % path)
		if tex == null:
			continue
		loaded_count += 1
		var img := tex.get_image()
		check(img != null and img.get_size() == expected_size, "asset size matches %s: %s" % [str(expected_size), path], str(img.get_size() if img else Vector2i.ZERO))
		if img == null:
			continue
		var semi_alpha := 0
		var neon_px := 0
		var opaque_px := 0
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a8 > 0 and c.a8 < 255:
					semi_alpha += 1
				if c.a8 == 255:
					opaque_px += 1
					if c.s >= NEON_SAT and c.v >= NEON_VAL:
						neon_px += 1
		check(semi_alpha == 0, "semi_alpha == 0: %s" % path, "semi=%d" % semi_alpha)
		check(neon_px == 0, "neon_px == 0: %s" % path, "neon=%d/%d" % [neon_px, opaque_px])

	check(loaded_count == 14, "all 14 staging assets loaded (%d/14)" % loaded_count)

	# Pixel collision alignment checks per d2_rooms.md
	var gap_img := (load("res://assets/props/balcony_gap_ruin.png") as Texture2D).get_image()
	var gap_upper_opaque := 0
	for y in range(0, 26):
		for x in range(10, 230):
			if gap_img.get_pixel(x, y).a8 > 0:
				gap_upper_opaque += 1
	check(gap_upper_opaque == 0, "balcony_gap_ruin.png has 0 opaque px in cols 10..229, rows 0..25", "found=%d" % gap_upper_opaque)

	var bridge_img := (load("res://assets/props/corpse_bridge.png") as Texture2D).get_image()
	var top_filled := 0
	var top_band := 0
	for x in range(8, 88):
		if bridge_img.get_pixel(x, 3).a8 > 0 or bridge_img.get_pixel(x, 4).a8 > 0:
			top_filled += 1
		if bridge_img.get_pixel(x, 3).a8 > 0 or bridge_img.get_pixel(x, 4).a8 > 0 or bridge_img.get_pixel(x, 5).a8 > 0 or bridge_img.get_pixel(x, 6).a8 > 0:
			top_band += 1
	check(top_filled >= 78 and top_band == 80, "corpse_bridge.png top walkable line covers cols 8..87 (r3-4=%d/80 r3-6=%d/80)" % [top_filled, top_band])

	var ring_img := (load("res://assets/props/memory_rift_ring.png") as Texture2D).get_image()
	var hole_opaque := 0
	for y in ring_img.get_height():
		for x in ring_img.get_width():
			if Vector2(x + 0.5 - 58.0, y + 0.5 - 58.0).length() < 24.5 and ring_img.get_pixel(x, y).a8 > 0:
				hole_opaque += 1
	check(hole_opaque == 0, "memory_rift_ring.png inner hole r < 24.5 is empty", "opaque=%d" % hole_opaque)

	var mass_img := (load("res://assets/props/passage_mass.png") as Texture2D).get_image()
	var mass_top_clear := 0
	var mass_row2 := 0
	for x in 180:
		if mass_img.get_pixel(x, 0).a8 > 0 or mass_img.get_pixel(x, 1).a8 > 0:
			mass_top_clear += 1
		if mass_img.get_pixel(x, 2).a8 > 0:
			mass_row2 += 1
	check(mass_top_clear == 0 and mass_row2 == 180, "passage_mass.png aligns 1:1 with y=248 surface", "top_leak=%d row2=%d" % [mass_top_clear, mass_row2])

	var steps_img := (load("res://assets/props/passage_steps.png") as Texture2D).get_image()
	var step_leaks := 0
	for x in range(0, 60):
		for y in range(0, 2):
			if steps_img.get_pixel(x, y).a8 > 0:
				step_leaks += 1
	for x in range(60, 110):
		for y in range(0, 26):
			if steps_img.get_pixel(x, y).a8 > 0:
				step_leaks += 1
	for x in range(110, 160):
		for y in range(0, 44):
			if steps_img.get_pixel(x, y).a8 > 0:
				step_leaks += 1
	var high_ok := 0
	for x in range(0, 60):
		if steps_img.get_pixel(x, 2).a8 > 0:
			high_ok += 1
	var mid_ok := 0
	for x in range(60, 110):
		if steps_img.get_pixel(x, 26).a8 > 0:
			mid_ok += 1
	var low_ok := 0
	for x in range(110, 160):
		if steps_img.get_pixel(x, 44).a8 > 0:
			low_ok += 1
	check(step_leaks == 0 and high_ok == 60 and mid_ok == 50 and low_ok == 50,
		"passage_steps.png aligns 1:1 with High/Mid/Low steps",
		"leaks=%d high=%d/60 mid=%d/50 low=%d/50" % [step_leaks, high_ok, mid_ok, low_ok])


func _audit_rooms_27_28() -> void:
	for rid in [&"core_seal_chamber", &"core_memory_vault"]:
		var room := await _enter(rid)
		check(room != null, "entered %s" % String(rid))
		if room == null:
			continue
		var far_spr := room.find_child("FarA", true, false) as Sprite2D
		if far_spr == null:
			var pfar := room.get_node_or_null("ParallaxFar")
			if pfar != null:
				for c in pfar.get_children():
					if c is Sprite2D:
						far_spr = c
						break
		check(far_spr != null and far_spr.texture != null and far_spr.texture.resource_path == "res://assets/backgrounds/core/far_alt.png",
			"%s uses core/far_alt.png" % String(rid),
			far_spr.texture.resource_path if (far_spr and far_spr.texture) else "missing")
		var player := current_scene.get_node_or_null("Player") as Node2D
		if player:
			player.global_position = Vector2(320, 288)
		await _snap("oda27_core_seal_chamber" if rid == &"core_seal_chamber" else "oda28_core_memory_vault")


func _audit_room_02_balcony() -> void:
	var room := await _enter(&"awakening_balcony")
	check(room != null, "entered awakening_balcony")
	if room == null:
		return

	var arch := room.get_node_or_null("RoomArchitecture") as Sprite2D
	check(arch != null and arch.z_index == -6 and not arch.centered and arch.texture != null and arch.texture.resource_path == "res://assets/backgrounds/awakening/balcony_arch.png",
		"ODA 02 RoomArchitecture configured with balcony_arch.png")
	for pname in ["ParallaxFar", "ParallaxMid", "ParallaxFront"]:
		var pl := room.get_node_or_null(pname) as CanvasItem
		if pl != null:
			check(not pl.visible, "ODA 02 %s hidden when RoomArchitecture present" % pname)

	var ruin := room.get_node_or_null("BalconyGapRuin") as Sprite2D
	check(ruin != null and ruin.z_index == 1 and ruin.position == Vector2(690, 316) and ruin.texture != null and ruin.texture.resource_path == "res://assets/props/balcony_gap_ruin.png",
		"ODA 02 BalconyGapRuin configured at (690, 316)")

	var thorn := room.find_child("BridgeThorn", true, false) as Area2D
	check(thorn != null, "ODA 02 BridgeThorn found")
	if thorn == null:
		return
	check(thorn.get_node_or_null("Strike") != null, "blood_thorn N1 Strike node preserved")
	check(String(thorn.get("DEATH_WARNING")).length() > 10, "blood_thorn N1 DEATH_WARNING preserved")
	var plank := thorn.get_node_or_null("BridgePlank") as StaticBody2D
	var bspr := plank.get_node_or_null("BridgeSprite") as Sprite2D if plank else null
	check(plank != null and not plank.visible, "BridgePlank exists and hidden before thorn death")
	check(bspr != null and bspr.texture != null and bspr.texture.resource_path == "res://assets/props/corpse_bridge.png"
		and bspr.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and bspr.position == Vector2(0, 14),
		"BridgePlank uses corpse_bridge.png at (0, 14) with nearest filter")

	var player := current_scene.get_node_or_null("Player") as CharacterBody2D
	if player:
		player.global_position = Vector2(280, 288)
	await _snap("oda02_balcony_left_arches")
	if player:
		player.global_position = Vector2(510, 288)
	await _snap("oda02_balcony_gap_before_bridge")

	# Real thorn death test: 1st interact warns (N1 DEATH_WARNING), 2nd interact kills and spawns bridge corpse.
	var heard_lines: Array[String] = []
	var on_line := func(_w: String, t: String): heard_lines.append(t)
	dm.line_shown.connect(on_line)
	thorn.on_interact(player)
	await _wait(0.15)
	check(dm.is_open, "BridgeThorn 1st interact opens warning dialogue")
	await _drain_dialogue()
	dm.line_shown.disconnect(on_line)
	var warned := false
	for l in heard_lines:
		if l.replace("\n", " ").contains(String(thorn.get("DEATH_WARNING"))):
			warned = true
	check(warned, "BridgeThorn 1st interact spoke N1 DEATH_WARNING", str(heard_lines))

	# 2nd interact: real thorn death + drag + rebirth
	thorn.on_interact(player)
	var elapsed := 0.0
	var saw_dying := false
	while elapsed < 14.0:
		await _wait(0.1)
		elapsed += 0.1
		if dm.is_open:
			dm.clear()
		if death_mgr.is_dying:
			saw_dying = true
		elif saw_dying and not death_mgr.is_dying and not gate.blocks_movement():
			break
	await _wait(0.4)
	dm.clear()
	gate.clear_all_cutscenes()
	gate.set_story(false)
	check(saw_dying and not death_mgr.is_dying, "real BridgeThorn death + rebirth completed", "elapsed=%.1fs dying=%s" % [elapsed, str(death_mgr.is_dying)])
	check(plank.visible, "BridgePlank visible after real thorn death")
	var pcs := plank.get_child(0) as CollisionShape2D
	check(pcs != null and not pcs.disabled, "BridgePlank collision enabled after real thorn death")
	check(plank.global_position.is_equal_approx(Vector2(690, 278)), "BridgePlank at (690, 278) -> top y=273", str(plank.global_position))

	var bridge_corpse: Node = null
	for c in get_nodes_in_group("corpse"):
		if is_instance_valid(c) and bool(c.get("is_anchored")) and String(c.get("_anchor_plate")) == "corpse_bridge":
			bridge_corpse = c
			break
	check(bridge_corpse != null, "anchored bridge corpse spawned in ODA 02")
	if bridge_corpse != null:
		var cspr := bridge_corpse.get_node_or_null("Sprite2D") as Sprite2D
		check(cspr != null and not cspr.visible, "bridge corpse hides body_echo.png (no double body render)")

	# Stand player on the bridge plank and capture live screenshot
	if player:
		player.global_position = Vector2(690, 273)
		player.velocity = Vector2.ZERO
	await _wait(0.25)
	await _snap("oda02_balcony_bridge_active")

	# Verify non-plank hold_corpse room keeps body_echo.png visible
	var qroom := await _enter(&"experiment_quarantine")
	check(qroom != null, "entered experiment_quarantine for non-plank corpse check")
	if qroom != null:
		var corpses: Array = gs.world_memory_state.get("corpses", [])
		corpses.append({
			"id": "qa_non_plank_corpse",
			"position": {"x": 660.0, "y": 288.0},
			"room": "experiment_quarantine",
			"life_index": 99,
			"has_flower": false,
			"mourn_flower": false,
			"echo_id": "echo_qa_non_plank",
			"weight": 1,
			"usable_for_puzzle": false,
			"reason": "thorn",
			"anchored": true,
			"anchoring": true,
			"anchor_plate": "quarantine_cloud_corpse",
		})
		corpse_mgr.rebuild_world_corpses()
		await process_frame
		var qcorpse: Node = null
		for c in get_nodes_in_group("corpse"):
			if is_instance_valid(c) and String(c.get("corpse_id")) == "qa_non_plank_corpse":
				qcorpse = c
				break
		var qspr := qcorpse.get_node_or_null("Sprite2D") as Sprite2D if qcorpse else null
		check(qspr != null and qspr.visible, "non-plank hold_corpse keeps body_echo.png visible")
		for i in range(corpses.size() - 1, -1, -1):
			if String((corpses[i] as Dictionary).get("id", "")) == "qa_non_plank_corpse":
				corpses.remove_at(i)
		corpse_mgr.rebuild_world_corpses()


func _audit_room_03_passage() -> void:
	var room := await _enter(&"awakening_passage")
	check(room != null, "entered awakening_passage")
	if room == null:
		return

	var player := current_scene.get_node_or_null("Player") as CharacterBody2D
	var hud := get_first_node_in_group("hud")

	# 1) Ring pedestals
	var ring_specs := {
		"Ring4": "res://assets/props/ring_pedestal_4.png",
		"Ring1": "res://assets/props/ring_pedestal_1.png",
		"Ring3": "res://assets/props/ring_pedestal_3.png",
	}
	for rname in ring_specs.keys():
		var base_path: String = ring_specs[rname]
		var lit_path := base_path.replace(".png", "_lit.png")
		var rnode := room.find_child(rname, true, false) as Area2D
		check(rnode != null, "ODA 03 %s found" % rname)
		if rnode == null:
			continue
		check(String(rnode.get("texture_path")) == base_path, "%s texture_path == %s" % [rname, base_path])
		check(is_equal_approx(float(rnode.get("sprite_scale")), 1.0) and int(rnode.get("pips")) == 0,
			"%s sprite_scale=1.0 pips=0" % rname)
		var rspr := rnode.get("_sprite") as Sprite2D
		check(rspr != null and rspr.position == Vector2(0, -28) and rspr.modulate == Color.WHITE and rspr.texture != null and rspr.texture.resource_path == base_path,
			"%s sprite at (0,-28) uncolored base texture" % rname)
		rnode.call("set_lit", true)
		check(rspr != null and rspr.texture != null and rspr.texture.resource_path == lit_path and rspr.modulate == Color.WHITE,
			"%s set_lit(true) swaps to _lit.png uncolored" % rname)
		rnode.call("set_lit", false)
		check(rspr != null and rspr.texture != null and rspr.texture.resource_path == base_path and rspr.modulate == Color.WHITE,
			"%s set_lit(false) restores base .png" % rname)

		var glow := rnode.get_node_or_null("InteractGlow") as Sprite2D
		var lbl := rnode.get_node_or_null("InteractNameLabel") as Label
		check(glow != null and glow.is_in_group(&"interact_glow") and glow.texture == null,
			"%s InteractGlow suppresses halo.png while staying in interact_glow group" % rname)
		check(lbl != null, "%s InteractNameLabel preserved" % rname)
		if hud != null and player != null:
			player.global_position = Vector2(rnode.global_position.x - 40.0, 288.0)
			await _wait(0.35)
			dm.clear()
			gate.set_story(false)
			var tap_hit: Node2D = hud._world_tap_target(_screen_pos(hud, rnode.global_position + Vector2(0, -28)))
			check(tap_hit == rnode, "%s touch tap hit area works with suppressed halo" % rname, str(tap_hit))

	# 2) RiftEchoStone stele
	var stele := room.find_child("RiftEchoStone", true, false) as Area2D
	check(stele != null, "ODA 03 RiftEchoStone found")
	if stele != null:
		check(bool(stele.get_meta(&"suppress_halo", false)), "RiftEchoStone sets suppress_halo meta")
		check(stele.modulate == Color.WHITE, "RiftEchoStone has no blinding idle modulate tween", str(stele.modulate))
		var anim := stele.get_node_or_null("SteleSprite") as AnimatedSprite2D
		check(anim != null and anim.position == Vector2(0, -12) and anim.sprite_frames != null
			and anim.sprite_frames.get_frame_count(&"idle") == 4
			and is_equal_approx(anim.sprite_frames.get_animation_speed(&"idle"), 6.0),
			"RiftEchoStone SteleSprite 4-frame 6fps AnimatedSprite2D at (0, -12)")
		if anim != null and anim.sprite_frames != null and anim.sprite_frames.get_frame_count(&"idle") > 0:
			var f0 := anim.sprite_frames.get_frame_texture(&"idle", 0)
			check(f0 != null and f0.get_size() == Vector2(48, 56), "RiftEchoStone frame size == 48x56")
		var sglow := stele.get_node_or_null("InteractGlow") as Sprite2D
		var slbl := stele.get_node_or_null("InteractNameLabel") as Label
		check(sglow != null and sglow.is_in_group(&"interact_glow") and sglow.texture == null,
			"RiftEchoStone InteractGlow suppresses halo.png")
		check(slbl != null, "RiftEchoStone InteractNameLabel preserved")
		if hud != null and player != null:
			player.global_position = Vector2(stele.global_position.x - 40.0, 288.0)
			await _wait(0.35)
			dm.clear()
			gate.set_story(false)
			var stap: Node2D = hud._world_tap_target(_screen_pos(hud, stele.global_position + Vector2(0, -12)))
			check(stap == stele, "RiftEchoStone touch tap hit area works with suppressed halo", str(stap))

	# 3) MemoryStrip rotating ring
	var strip := room.find_child("MemoryStrip", true, false) as Area2D
	var terrain := room.get_node_or_null("WalkableTerrain") as Node2D
	check(strip != null and terrain != null, "ODA 03 MemoryStrip + WalkableTerrain found")
	if strip != null:
		var mspr := strip.get_node_or_null("Sprite2D") as Sprite2D
		check(mspr != null and mspr.visible and mspr.texture != null
			and mspr.texture.resource_path == "res://assets/props/memory_rift_ring.png"
			and mspr.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST
			and mspr.position == Vector2.ZERO and mspr.modulate == Color.WHITE,
			"MemoryStrip renders memory_rift_ring.png at (0,0) uncolored nearest")
		check(terrain != null and strip.z_index < terrain.z_index,
			"MemoryStrip z_index (%d) < WalkableTerrain z_index (%d) for clean floor emergence" % [strip.z_index, terrain.z_index if terrain else -1])
		strip.call("set_ring_phase", 0.5)
		check(is_equal_approx(mspr.rotation, 0.5), "MemoryStrip set_ring_phase syncs sprite rotation")
		# At _spin = 0.5, opposite side (0.5 + PI) is solid arc; _spin side (0.5) is gap.
		var solid_pt := strip.global_position + Vector2.from_angle(0.5 + PI) * 39.0
		var gap_pt := strip.global_position + Vector2.from_angle(0.5) * 39.0
		var hole_pt := strip.global_position + Vector2.from_angle(0.5 + PI) * 10.0
		check(bool(strip.call("blocks_point", solid_pt)) and not bool(strip.call("blocks_point", gap_pt)) and not bool(strip.call("blocks_point", hole_pt)),
			"MemoryStrip blocks_point matches ring geometry & gap")

	# 4) WalkableTerrain PassageMass & PassageSteps (and flat polygons removed)
	if terrain != null:
		for old_poly in ["LessonFill", "LessonFillSteps", "LessonLip", "LessonLipSteps"]:
			check(terrain.get_node_or_null(old_poly) == null, "ODA 03 old flat polygon %s removed" % old_poly)
		var pmass := terrain.get_node_or_null("PassageMass") as Sprite2D
		var psteps := terrain.get_node_or_null("PassageSteps") as Sprite2D
		check(pmass != null and not pmass.centered and pmass.position == Vector2(910, 246)
			and pmass.texture != null and pmass.texture.resource_path == "res://assets/props/passage_mass.png",
			"ODA 03 PassageMass at (910, 246) centered=false")
		check(psteps != null and not psteps.centered and psteps.position == Vector2(1220, 222)
			and psteps.texture != null and psteps.texture.resource_path == "res://assets/props/passage_steps.png",
			"ODA 03 PassageSteps at (1220, 222) centered=false")

	# Live screenshots for ODA 03
	if not shots_dir.is_empty() and player != null:
		var r1 := room.find_child("Ring1", true, false)
		if r1:
			r1.call("set_lit", true)
		player.global_position = Vector2(310, 288)
		await _wait(0.25)
		await _snap("oda03_passage_left_stele_pedestals")

		if strip:
			# Show arc clearly emerging from floor at top-right / bottom-right
			strip.call("set_ring_phase", 2.2)
		player.global_position = Vector2(680, 288)
		await _wait(0.25)
		await _snap("oda03_passage_mid_ring_hazard")

		if r1:
			r1.call("set_lit", false)
		player.global_position = Vector2(1250, 224)
		await _wait(0.25)
		await _snap("oda03_passage_right_steps")
