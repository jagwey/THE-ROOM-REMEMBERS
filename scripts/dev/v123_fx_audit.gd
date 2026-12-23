extends SceneTree
## v1.23 FX Entegrasyon Denetimi (A3 Ruh Kesimi, A4 Yol Gosteren Golge, A5 Kristal Muhur Kirilmasi + M5).
## Headless denetim: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/v123_fx_audit.gd
## Gorsel yakalama:  TORIMON_TEST=1 godot --path . --audio-driver Dummy -s res://scripts/dev/v123_fx_audit.gd -- --capture <mutlak_klasor>

const MAX_NEON_RATIO := 0.015
const NEON_SAT := 0.72
const NEON_VAL := 0.72

const EXPECTED_TEXTURES := {
	"res://assets/characters/guide_shadow_sheet.png": Vector2i(576, 288),
	"res://assets/props/slash.png": Vector2i(48, 48),
	"res://assets/props/slash_icon_sheet.png": Vector2i(192, 48),
	"res://assets/props/soul_slash_wave_sheet.png": Vector2i(192, 56),
	"res://assets/props/soul_slash_wave_hit.png": Vector2i(144, 56),
	"res://assets/props/core_crystal_break_sheet.png": Vector2i(1024, 128),
	"res://assets/props/seal_chains_break_sheet.png": Vector2i(960, 160),
	"res://assets/props/crystal_shards.png": Vector2i(64, 16),
	"res://assets/props/soul_seal_break_sheet.png": Vector2i(256, 64),
}

var failures := 0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func check(ok: bool, label: String, detail: Variant = "") -> void:
	print("V123_FX ", "PASS " if ok else "FAIL ", label, " ", detail)
	if not ok:
		failures += 1


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var capture_dir := ""
	for i in args.size():
		if args[i] == "--capture" and i + 1 < args.size():
			capture_dir = String(args[i + 1])
		if args[i] == "--record" and i + 1 < args.size():
			await _run_recordings(String(args[i + 1]))
			quit(0)
			return
	if capture_dir != "":
		await _run_captures(capture_dir)
		quit(0)
		return
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("V123_FX SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	_check_textures_and_pixels()
	_check_guide_shadow_tres()
	_check_source_invariants()
	await _check_live_fx()
	await _check_guide_lifecycle()
	await _check_wave_lifecycle()
	await _check_seal_timeline()
	print("V123_FX_AUDIT failures=%d" % failures)
	quit(1 if failures > 0 else 0)


# --- 1. Doku, Piksel ve SpriteFrames Denetimi ------------------------------------------------

func _load_raw_image(res_path: String) -> Image:
	var img := Image.new()
	var abs_path := ProjectSettings.globalize_path(res_path)
	if img.load(abs_path) != OK:
		return null
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img


func _scan_pixels(img: Image, rect: Rect2i) -> Dictionary:
	var opaque := 0
	var semi := 0
	var neon := 0
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var c := img.get_pixel(x, y)
			var a := int(round(c.a * 255.0))
			if a == 0:
				continue
			if a < 255:
				semi += 1
				continue
			opaque += 1
			if c.s > NEON_SAT and c.v > NEON_VAL:
				neon += 1
	return {"opaque": opaque, "semi": semi, "neon": neon}


func _check_textures_and_pixels() -> void:
	for path in EXPECTED_TEXTURES.keys():
		var want: Vector2i = EXPECTED_TEXTURES[path]
		var exists := FileAccess.file_exists(path)
		check(exists, "asset exists: %s" % path)
		if not exists:
			continue
		var tex := load(path) as Texture2D
		check(tex != null, "Texture2D loads: %s" % path)
		var img := _load_raw_image(path)
		check(img != null, "raw Image loads: %s" % path)
		if img == null:
			continue
		var got := Vector2i(img.get_width(), img.get_height())
		check(got == want, "dimensions %s == %s" % [path.get_file(), str(want)], got)
		var st := _scan_pixels(img, Rect2i(0, 0, got.x, got.y))
		var opaque := int(st["opaque"])
		var semi := int(st["semi"])
		var neon_ratio := float(st["neon"]) / float(maxi(1, opaque))
		check(opaque > 100, "%s has opaque pixels (%d)" % [path.get_file(), opaque])
		check(semi == 0, "%s has 0 semi-alpha pixels" % path.get_file(), semi)
		check(neon_ratio <= MAX_NEON_RATIO, "%s neon_ratio <= %.3f" % [path.get_file(), MAX_NEON_RATIO], neon_ratio)


func _check_guide_shadow_tres() -> void:
	var p := "res://assets/characters/guide_shadow.tres"
	check(FileAccess.file_exists(p), "guide_shadow.tres exists")
	var sf := load(p) as SpriteFrames
	check(sf != null, "guide_shadow.tres loads as SpriteFrames")
	if sf == null:
		return
	var img := _load_raw_image("res://assets/characters/guide_shadow_sheet.png")
	var spec := {
		&"glide_walk": [6, true, 9.0],
		&"wait_beckon": [4, true, 6.0],
		&"dissolve": [5, false, 10.0],
	}
	for anim in spec.keys():
		var arr: Array = spec[anim]
		check(sf.has_animation(anim), "guide_shadow has '%s'" % String(anim))
		if not sf.has_animation(anim):
			continue
		check(sf.get_frame_count(anim) == int(arr[0]), "guide_shadow.%s frames==%d" % [String(anim), int(arr[0])], sf.get_frame_count(anim))
		check(sf.get_animation_loop(anim) == bool(arr[1]), "guide_shadow.%s loop==%s" % [String(anim), str(arr[1])], sf.get_animation_loop(anim))
		check(is_equal_approx(sf.get_animation_speed(anim), float(arr[2])), "guide_shadow.%s fps==%.1f" % [String(anim), float(arr[2])], sf.get_animation_speed(anim))
		var ok_frames := true
		for i in sf.get_frame_count(anim):
			var t := sf.get_frame_texture(anim, i)
			if not (t is AtlasTexture):
				ok_frames = false
				continue
			var at := t as AtlasTexture
			if at.region.size != Vector2(96, 96) or not at.filter_clip:
				ok_frames = false
			if img != null:
				var r := Rect2i(int(at.region.position.x), int(at.region.position.y), 96, 96)
				var st := _scan_pixels(img, r)
				if int(st["opaque"]) < 50:
					ok_frames = false
		check(ok_frames, "guide_shadow.%s all 96x96 AtlasTextures non-empty + filter_clip" % String(anim))


func _check_source_invariants() -> void:
	var fs_src := FileAccess.get_file_as_string("res://scripts/story/final_sequence.gd")
	var FS: GDScript = load("res://scripts/story/final_sequence.gd")
	check(float(FS.get("SEAL_BREAK_FLASH_SEC")) <= 0.05, "seal_break flash <= 50 ms", FS.get("SEAL_BREAK_FLASH_SEC"))
	check(fs_src.contains("GameSettings.shake_enabled()"), "final_sequence gates flash on GameSettings.shake_enabled()")
	check(not fs_src.contains("Line2D.new()"), "final_sequence no longer draws Line2D red seal sticks")
	var wave_src := FileAccess.get_file_as_string("res://scripts/player/soul_slash_wave.gd")
	check(not wave_src.contains("Polygon2D"), "soul_slash_wave no longer uses procedural Polygon2D")
	var vigil_src := FileAccess.get_file_as_string("res://scripts/world/vigil_shades.gd")
	check(not vigil_src.contains("memory_echo.png"), "vigil_shades no longer uses memory_echo.png")
	check(not vigil_src.contains("0.92"), "vigil_shades has no non-integer 0.92 scale")


# --- 2. Canli Sahne, Olcek, Animasyon ve Sizinti Denetimi ------------------------------------

func _boot_main() -> void:
	var gs := root.get_node("GameState")
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.4).timeout
	root.get_node("DialogueManager").clear()
	root.get_node("UiGate").set_story(false)


func _check_live_fx() -> void:
	await _boot_main()
	var rm := root.get_node("RoomManager")
	var gs := root.get_node("GameState")
	var pm := root.get_node("PuzzleManager")
	var dm := root.get_node("DialogueManager")
	var gate := root.get_node("UiGate")
	GameSettings.ensure_loaded()

	## A4: ODA 04 (awakening_vigil) — 3 guide_shadow, y=288, tam sayi olcek 1.0, sahte tint + titresim.
	rm.enter_room(&"awakening_vigil", &"default")
	await create_timer(0.2).timeout
	dm.clear()
	gate.set_story(false)
	var vigil := get_first_node_in_group("vigil_shades")
	check(vigil != null, "vigil_shades node present in awakening_vigil")
	if vigil != null:
		var shades: Array = vigil.get("_shades")
		check(shades.size() == 3, "3 shades spawned in awakening_vigil", shades.size())
		var all_ok := true
		var real_shade: Node2D = null
		var fake_shade: Node2D = null
		for s in shades:
			var spr := s.get_node_or_null("GuideSprite") as AnimatedSprite2D
			var wps: PackedVector2Array = s.get("waypoints")
			var is_fake := bool(s.get("fake"))
			if spr == null or spr.scale != Vector2.ONE or spr.offset != Vector2(0, -45) or spr.texture_filter != CanvasItem.TEXTURE_FILTER_NEAREST:
				all_ok = false
			for wp in wps:
				if not is_equal_approx(wp.y, 288.0):
					all_ok = false
			if is_fake:
				if spr.modulate != Color("#9BB0A2"):
					all_ok = false
				fake_shade = s
			else:
				if spr.modulate != Color.WHITE:
					all_ok = false
				real_shade = s
		check(all_ok, "vigil shades use guide_shadow.tres, scale=1.0, offset=(0,-45), y=288, exact tints")
		if fake_shade != null:
			var fspr := fake_shade.get_node("GuideSprite") as AnimatedSprite2D
			fspr.play(&"wait_beckon")
			fspr.frame = 3
			fake_shade._process(0.016)
			check(fspr.frame <= 1, "fake shade never beckons (wait_beckon frame <= 1)", fspr.frame)
			GameSettings.screen_shake = true
			fake_shade.set("_jitter_t", 0.5)
			fake_shade._process(0.016)
			check(absf(fspr.offset.x) == 2.0, "fake shade jitters +/-2px when shake_enabled=true", fspr.offset)
			GameSettings.screen_shake = false
			fake_shade._process(0.016)
			check(fspr.offset == Vector2(0, -45), "fake shade does not jitter when shake_enabled=false", fspr.offset)
			GameSettings.screen_shake = true
			fake_shade.call("_finish")
			check(fspr.animation == &"dissolve", "fake shade plays dissolve on finish", fspr.animation)
		if real_shade != null:
			var rspr := real_shade.get_node("GuideSprite") as AnimatedSprite2D
			real_shade.call("start")
			check(rspr.animation == &"glide_walk", "real shade starts in glide_walk", rspr.animation)

	## A4: ODA 22 (mirrors_unbroken) + ODA 25 (mirrors_1927).
	rm.enter_room(&"mirrors_unbroken", &"default")
	await create_timer(0.15).timeout
	dm.clear()
	var unb := get_first_node_in_group("unbroken_reflection")
	var unb_shade: Node2D = unb.get("_shade") if unb != null else null
	var unb_spr := unb_shade.get_node_or_null("GuideSprite") as AnimatedSprite2D if unb_shade != null else null
	check(unb_spr != null and unb_spr.scale == Vector2.ONE and unb_spr.modulate == Color("#9EB0C9"),
		"mirrors_unbroken Reflection uses guide_shadow, scale=1.0, tint=#9EB0C9")

	rm.enter_room(&"mirrors_1927", &"default")
	await create_timer(0.15).timeout
	dm.clear()
	var nw := get_first_node_in_group("night_walk")
	var nw_shade: Node2D = nw.get("_shade") if nw != null else null
	var nw_spr := nw_shade.get_node_or_null("GuideSprite") as AnimatedSprite2D if nw_shade != null else null
	check(nw_spr != null and nw_spr.scale == Vector2.ONE and nw_spr.modulate == Color.WHITE,
		"mirrors_1927 NightShade uses guide_shadow, scale=1.0, tint=WHITE")
	if nw_shade != null:
		nw_shade.call("_finish")
		await create_timer(0.65).timeout
		check(not is_instance_valid(nw_shade), "mirrors_1927 NightShade dissolved and freed cleanly")

	## A3 + A5 (soul_seal): ODA 14 (library_forbidden_wing).
	rm.enter_room(&"library_forbidden_wing", &"default")
	await create_timer(0.2).timeout
	dm.clear()
	gate.set_story(false)
	var room14: Node = rm._rooms[&"library_forbidden_wing"]["root"]
	var pickup := room14.get_node_or_null("Interactive/SoulSlash")
	var pickup_spr := pickup.get_node_or_null("PickupAnim") as AnimatedSprite2D if pickup != null else null
	check(pickup_spr != null and pickup_spr.scale == Vector2.ONE and pickup_spr.modulate == Color.WHITE
		and pickup_spr.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST
		and pickup_spr.sprite_frames.get_frame_count(&"idle") == 4,
		"ODA 14 SoulSlash pickup uses 4-frame AnimatedSprite2D at 1.0 scale, WHITE tint")
	var seal1 := room14.get_node_or_null("Interactive/ProtocolSeal")
	var sigil := seal1.find_child("SealSigil", true, false) as Sprite2D if seal1 != null else null
	check(sigil != null and sigil.hframes == 4 and sigil.scale == Vector2.ONE and sigil.modulate == Color.WHITE
		and sigil.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
		"ODA 14 ProtocolSeal uses soul_seal_break_sheet (4 frames, scale=1.0, WHITE)")
	## Canli Ruh Kesimi dalgasi + muhur kirma + sizinti kontrolu.
	var wave := Area2D.new()
	wave.set_script(load("res://scripts/player/soul_slash_wave.gd"))
	wave.set("direction", 1.0)
	room14.add_child(wave)
	wave.global_position = Vector2(368, 264)
	var wspr := wave.get_node_or_null("WaveSprite") as AnimatedSprite2D
	check(wspr != null and wspr.scale == Vector2.ONE and wspr.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST
		and wspr.sprite_frames.get_frame_count(&"fly") == 4 and wspr.sprite_frames.get_frame_count(&"hit") == 3
		and wave.find_children("*", "Polygon2D", true, false).is_empty(),
		"soul_slash_wave uses 4f fly + 3f hit AnimatedSprite2D, scale=1.0, no Polygon2D")
	for _i in 6:
		await physics_frame
	check(pm.is_solved(&"soul_seal_forbidden"), "soul_slash_wave hits and solves ProtocolSeal")
	await create_timer(0.8).timeout
	check(not is_instance_valid(wave), "soul_slash_wave freed cleanly after hit animation")
	if seal1 != null:
		check((seal1.get("_fx_nodes") as Array).is_empty(), "soul_seal cleaned up all FX particle nodes")

	## A5 + M5: ODA 30 (core) — core_crystal_break_sheet + _seal_break + erisilebilirlik kapisi.
	pm.mark_solved(&"core_seal")
	gs.set_world_flag(&"seal_shard_1", true)
	gs.set_world_flag(&"seal_shard_2", true)
	gs.player_progress_knowledge["ability_soul_slash"] = true
	gs.set_shilda_named(true)
	rm.enter_room(&"core", &"default")
	await create_timer(0.2).timeout
	dm.clear()
	gate.set_story(false)
	var crystal := get_first_node_in_group("core_crystal")
	var cspr := crystal.get_node_or_null("Sprite2D") as Sprite2D if crystal != null else null
	check(cspr != null and cspr.hframes == 8 and cspr.frame == 0 and cspr.scale == Vector2.ONE
		and cspr.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
		"CoreCrystal uses core_crystal_break_sheet (8 frames, f0 intact, scale=1.0)")
	## M5 uyum kontrolu: savunma cozulmeden is_ready_for_final() false; cozulunce true.
	check(crystal != null and not crystal.is_ready_for_final(), "M5: crystal not ready before core_defense solved")
	pm.mark_solved(&"core_defense")
	check(crystal != null and crystal.is_ready_for_final(), "M5: crystal ready for final touch after core_defense")
	## shake_enabled = false iken _flash_screen bastirilir ama _seal_break tam calisir.
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "")
	GameSettings.screen_shake = false
	var FS: GDScript = load("res://scripts/story/final_sequence.gd")
	var em := root.get_node("EndingManager")
	await em.trigger(em.Ending.PART_ONE, true)
	var lr: Dictionary = FS.get("last_run")
	check(bool(lr.get("seal_break_fx", false)), "final_sequence ran new _seal_break choreography")
	check(int(lr.get("seal_break_flash_ms", 999)) <= 50, "seal_break fullscreen flash <= 50 ms", lr.get("seal_break_flash_ms"))
	check(int(lr.get("crystal_final_frame", -1)) == 7, "crystal ends on persistent broken pedestal frame 7", lr.get("crystal_final_frame"))
	check(gs.has_story_flag(&"final_seal_broken"), "final_seal_broken flag written")
	check(current_scene.find_child("FinalSealBonds", true, false) == null
		and current_scene.find_child("SealShockRing", true, false) == null
		and current_scene.find_child("SealBreakLight", true, false) == null,
		"no leaked seal_break FX nodes after completion")
	GameSettings.screen_shake = true
	## Oda yeniden girisinde kalici kirik taban (f7) korunur.
	rm.enter_room(&"core", &"default")
	await create_timer(0.15).timeout
	var crystal2 := get_first_node_in_group("core_crystal")
	check(crystal2 != null and crystal2.get_break_frame() == 7, "CoreCrystal persists frame 7 on re-entry")


## Golgenin altindaki zemin (katman 1) y degeri; bulunamazsa INF.
func _ground_y(from: Vector2) -> float:
	var q := PhysicsRayQueryParameters2D.create(from + Vector2(0, -12), from + Vector2(0, 80), 1)
	q.hit_from_inside = false
	var hit := (current_scene as Node2D).get_world_2d().direct_space_state.intersect_ray(q)
	return (hit["position"] as Vector2).y if not hit.is_empty() else INF


func _fresh_room(id: StringName) -> Node:
	var rm := root.get_node("RoomManager")
	rm.enter_room(id, &"default")
	await create_timer(0.2).timeout
	root.get_node("DialogueManager").clear()
	root.get_node("UiGate").set_story(false)
	return rm._rooms[id]["root"]


# --- 2b. Golge: zemin, varis sinyali, temizlik ------------------------------------------------

func _check_guide_lifecycle() -> void:
	var pm := root.get_node("PuzzleManager")
	var player := current_scene.get_node("Player") as Node2D
	pm.solved.erase(&"awakening_vigil_trace")
	await _fresh_room(&"awakening_vigil")
	var vigil := get_first_node_in_group("vigil_shades")
	vigil.call("_clear_shades")
	vigil.call("_spawn_all")
	var real: Node2D = null
	var fakes: Array = []
	for s in vigil.get("_shades"):
		if bool(s.get("fake")): fakes.append(s)
		else: real = s
	await physics_frame
	await physics_frame
	var worst := 0.0
	for s in vigil.get("_shades"):
		for wp in s.get("waypoints"):
			worst = maxf(worst, absf(_ground_y(wp) - wp.y))
	check(worst <= 4.0, "ODA 04 waypoints sit on the floor (<= 4 px)", worst)
	## Gercek yuruyus: son noktaya 40 px kala basla, oyuncu yaninda. Bir sahte o sirada dagiliyor olsun.
	var got: Array = []
	real.connect("reached", func(id: StringName) -> void: got.append(id))
	real.call("start")
	var wps: PackedVector2Array = real.get("waypoints")
	real.set("_idx", wps.size() - 1)
	real.global_position = wps[wps.size() - 1] - Vector2(40, 0)
	player.global_position = wps[wps.size() - 1] - Vector2(60, 0)
	var t0 := Time.get_ticks_msec()
	var fake_started := false
	while got.is_empty() and Time.get_ticks_msec() - t0 < 4000:
		if not fake_started and real.global_position.distance_to(wps[wps.size() - 1]) < 14.0:
			fake_started = true
			fakes[0].call("_finish")
		await physics_frame
	check(got == [&"vigil_shade_true"], "real shade walks to the door and emits reached once", got)
	check(pm.is_solved(&"awakening_vigil_trace"), "reached solves awakening_vigil_trace")
	await create_timer(1.0).timeout
	var left := 0
	for c in vigil.get_children():
		if c.get_script() == load("res://scripts/world/trace_shade.gd") and not c.is_queued_for_deletion():
			left += 1
	check(left == 0 and (vigil.get("_dissolving") as Array).is_empty(), "all vigil shades freed after dissolve (incl. fake already dissolving)", left)
	## ODA 25 yolu: platform ustundeki ara nokta dahil her nokta bir zemine basiyor.
	pm.solved.erase(&"mirrors_1927_walk")
	await _fresh_room(&"mirrors_1927")
	await physics_frame
	var nw := get_first_node_in_group("night_walk")
	worst = 0.0
	for wp in nw.get("PATH"):
		worst = maxf(worst, absf(_ground_y(wp) - wp.y))
	check(worst <= 4.0, "ODA 25 waypoints sit on floor/platform (<= 4 px)", worst)


# --- 2c. Dalga: omur sonu, engel olmayan hedef, kapali muhur ----------------------------------

func _make_wave(host: Node, pos: Vector2) -> Area2D:
	var w := Area2D.new()
	w.set_script(load("res://scripts/player/soul_slash_wave.gd"))
	w.set("direction", 1.0)
	host.add_child(w)
	w.global_position = pos
	return w


func _check_wave_lifecycle() -> void:
	var room := await _fresh_room(&"awakening_vigil")
	var w := _make_wave(room, Vector2(300, 60))
	var saw_hit := false
	var t0 := Time.get_ticks_msec()
	while is_instance_valid(w) and Time.get_ticks_msec() - t0 < 3000:
		if (w.get_node("WaveSprite") as AnimatedSprite2D).animation == &"hit":
			saw_hit = true
		await process_frame
	check(saw_hit and not is_instance_valid(w), "wave without a target: life ends -> hit clip -> queue_free", Time.get_ticks_msec() - t0)
	## Engel olmayan iki damar + bir kapali muhur: her dalga ilk kapali bagda biter, kesilmis bagdan gecer.
	var SEAL := load("res://scripts/world/soul_seal.gd")
	var seals: Array = []
	for i in 3:
		var sl := StaticBody2D.new()
		sl.set_script(SEAL)
		sl.set("puzzle_id", StringName("fx_audit_seal_%d" % i))
		sl.set("blocking", i == 2)
		room.add_child(sl)
		sl.global_position = Vector2(330 + i * 36, 110)
		seals.append(sl)
	var pm := root.get_node("PuzzleManager")
	var one_each := true
	for i in 2:
		w = _make_wave(room, Vector2(300, 60))
		t0 = Time.get_ticks_msec()
		while is_instance_valid(w) and Time.get_ticks_msec() - t0 < 1200:
			await process_frame
		for j in 3:
			one_each = one_each and pm.is_solved(StringName("fx_audit_seal_%d" % j)) == (j <= i)
	check(one_each, "each wave cuts only the first closed bond")
	w = _make_wave(room, Vector2(300, 60))
	var frames_seen: Array = []
	var stop_x := 0.0
	var burst_seen := false
	var sig := seals[2].find_child("SealSigil", true, false) as Sprite2D
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1200:
		if is_instance_valid(w):
			stop_x = w.global_position.x
		if room.find_child("WaveHitBurst*", false, false) != null:
			burst_seen = true
		if sig.is_visible_in_tree() and (frames_seen.is_empty() or frames_seen[-1] != sig.frame):
			frames_seen.append(sig.frame)
		await process_frame
	check(pm.is_solved(&"fx_audit_seal_0") and pm.is_solved(&"fx_audit_seal_1") and pm.is_solved(&"fx_audit_seal_2"),
		"third wave passes two cut bonds and cuts the blocking seal behind them")
	check(not is_instance_valid(w) and stop_x < 410.0, "wave stops at the blocking seal", stop_x)
	check(burst_seen and room.find_child("WaveHitBurst*", false, false) == null, "pass-through hit burst shown and freed")
	check(frames_seen == [0, 1, 2, 3], "soul_seal break order f0 f1 f2 f3", frames_seen)
	for sl in seals:
		sl.queue_free()


# --- 2d. Final muhru: gercek zamanda kare sirasi, hitstop, parlama, kayit ---------------------

## _seal_break'i gercek hizda tek basina kurar (diyaloglar olmadan).
func _make_final() -> RefCounted:
	var FS: GDScript = load("res://scripts/story/final_sequence.gd")
	var f: RefCounted = FS.new()
	FS.set("_run_gen", int(FS.get("_run_gen")) + 1)
	f.set("_gen", FS.get("_run_gen"))
	f.set("_owner_gen", FS.get("_run_gen"))
	f.set("_tree", self)
	f.set("_scene", current_scene)
	FS.set("is_running", true)
	FS.set("last_run", {"flag_order": [], "stages": []})
	f.set("_player", get_first_node_in_group("player"))
	f.set("_keeper", get_first_node_in_group("keeper"))
	f.set("_crystal", get_first_node_in_group("core_crystal"))
	f.call("_build_overlay")
	return f


func _end_final(f: RefCounted) -> void:
	f.call("_abort_cleanup")
	var ov: Node = f.get("_overlay")
	if ov != null and is_instance_valid(ov):
		ov.queue_free()


func _reset_final_flags() -> void:
	var gs := root.get_node("GameState")
	for id in [&"final_seal_broken", &"x_revealed", &"game_completed"]:
		gs.set_story_flag(id, false)
	var c := get_first_node_in_group("core_crystal")
	if c != null:
		c.sync_from_state()


func _run_timeline(f: RefCounted) -> Dictionary:
	var out := {"frames": [], "alpha": 0.0, "flash_ms": 0, "flash_runs": 0, "min_scale": 1.0, "ms": 0}
	var crystal := get_first_node_in_group("core_crystal")
	var flash := f.get("_flash") as ColorRect
	var state := {"done": false}
	var run := func() -> void:
		await f.call("_seal_break")
		state["done"] = true
	run.call()
	var t0 := Time.get_ticks_msec()
	var lit_from := -1
	while not state["done"] and Time.get_ticks_msec() - t0 < 6000:
		var fr := int(crystal.get_break_frame())
		if (out["frames"] as Array).is_empty() or out["frames"][-1] != fr:
			out["frames"].append(fr)
		out["min_scale"] = minf(out["min_scale"], Engine.time_scale)
		var bright: bool = flash.color.a > 0.02 and flash.color.get_luminance() > 0.5
		out["alpha"] = maxf(out["alpha"], flash.color.a)
		if bright and lit_from < 0:
			lit_from = Time.get_ticks_msec()
			out["flash_runs"] += 1
		elif not bright and lit_from >= 0:
			out["flash_ms"] = maxi(out["flash_ms"], Time.get_ticks_msec() - lit_from)
			lit_from = -1
		await process_frame
	out["ms"] = Time.get_ticks_msec() - t0
	return out


func _check_seal_timeline() -> void:
	OS.set_environment("TORIMON_TIME_HOLDS", "1")
	var gs := root.get_node("GameState")
	var sm := root.get_node("SaveManager")
	var dmg := root.get_node("DeathManager")
	await _fresh_room(&"core")
	_reset_final_flags()
	var crystal := get_first_node_in_group("core_crystal")
	## a) shake acik: tek kisa parlama, f0..f7, hitstop sonrasi 1.0.
	GameSettings.screen_shake = true
	var f := _make_final()
	var r: Dictionary = await _run_timeline(f)
	check(r["frames"] == [0, 1, 2, 3, 4, 5, 6, 7], "crystal frame order f0..f7 at game speed", r["frames"])
	check(r["ms"] >= 1700 and r["ms"] <= 2400, "seal break lasts about 1.85 s real time", r["ms"])
	check(r["min_scale"] < 0.1 and is_equal_approx(Engine.time_scale, 1.0), "hitstop applied and time_scale back to 1", [r["min_scale"], Engine.time_scale])
	check(r["flash_runs"] == 1 and r["flash_ms"] <= 50 + 17, "one bright full-screen flash, <= 50 ms (+1 frame sampling)", [r["flash_runs"], r["flash_ms"]])
	_end_final(f)
	## b) Final yarida kesildi (bayrak var, game_completed yok): oyuncu yeniden dokunabilir.
	check(crystal.get_break_frame() == 7 and crystal.is_ready_for_final(), "interrupted final (seal broken, not completed) can still be finished")
	## c) Kayittan yukleme: f7 geri gelir.
	check(sm.save_game(), "save written with broken seal")
	gs.set_story_flag(&"final_seal_broken", false)
	crystal.sync_from_state()
	check(crystal.get_break_frame() == 0, "crystal back to f0 before loading")
	var loaded: bool = sm.load_game()
	await create_timer(0.3).timeout
	root.get_node("DialogueManager").clear()
	if root.get_node("RoomManager").get_active_room_id() != &"core":
		await _fresh_room(&"core")
	crystal = get_first_node_in_group("core_crystal")
	check(loaded and gs.has_story_flag(&"final_seal_broken") and crystal.get_break_frame() == 7, "crystal is f7 after loading the save", [loaded, crystal.get_break_frame()])
	## d) shake kapali: tam ekran parlama hic yok.
	_reset_final_flags()
	GameSettings.screen_shake = false
	f = _make_final()
	r = await _run_timeline(f)
	check(r["alpha"] == 0.0 and r["frames"] == [0, 1, 2, 3, 4, 5, 6, 7], "no full-screen flash when shake is off, frames still play", r["alpha"])
	_end_final(f)
	GameSettings.screen_shake = true
	## e) Hitstop ortasinda duraklatma: olcek 1'e doner.
	dmg.hold_time_scale(0.05, 0.4)
	await process_frame
	var held := Engine.time_scale
	dmg.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(held < 0.1 and is_equal_approx(Engine.time_scale, 1.0), "app pause during hitstop restores time_scale", [held, Engine.time_scale])
	dmg.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	dmg.hold_time_scale(0.05, 0.1)
	paused = true
	await create_timer(0.25, true, false, true).timeout
	check(is_equal_approx(Engine.time_scale, 1.0), "tree pause during hitstop: hold still ends", Engine.time_scale)
	paused = false
	## f) Muhur kirilirken sahne degisir: iptal temizligi + olcek 1.
	_reset_final_flags()
	f = _make_final()
	current_scene.tree_exiting.connect(f._on_scene_tree_exiting)
	f.call("_seal_break")
	var t0 := Time.get_ticks_msec()
	while Engine.time_scale > 0.5 and Time.get_ticks_msec() - t0 < 2000:
		await process_frame
	held = Engine.time_scale
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await process_frame
	check(held < 0.1 and is_equal_approx(Engine.time_scale, 1.0), "scene change during hitstop restores time_scale", [held, Engine.time_scale])
	await create_timer(0.3).timeout
	check(not bool(load("res://scripts/story/final_sequence.gd").get("is_running")), "scene change aborts the final sequence")
	OS.set_environment("TORIMON_TIME_HOLDS", "")


# --- 2e. Gercek akistan kare kaydi (GIF kaynagi): -- --record <mutlak dizin> ------------------

var _rec: Array = []


func _record_for(sec: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(sec * 1000.0):
		await RenderingServer.frame_post_draw
		_rec.append([Time.get_ticks_msec(), root.get_texture().get_image()])


func _flush_rec(dir: String, tag: String) -> void:
	var t0: int = _rec[0][0]
	for r in _rec:
		(r[1] as Image).save_jpg(dir.path_join("%s_%05d.jpg" % [tag, int(r[0]) - t0]), 0.96)
	print("D3_REC ", tag, " frames=", _rec.size(), " ms=", int(_rec[-1][0]) - t0)
	_rec.clear()


func _quiet_ui() -> void:
	root.get_node("DialogueManager").clear()
	root.get_node("UiGate").set_story(false)
	for h in get_nodes_in_group("hud"):
		h.visible = false


func _run_recordings(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	OS.set_environment("TORIMON_TIME_HOLDS", "1")
	await _boot_main()
	GameSettings.ensure_loaded()
	GameSettings.screen_shake = true
	var pm := root.get_node("PuzzleManager")
	var gs := root.get_node("GameState")
	var player := current_scene.get_node("Player") as Node2D
	## ODA 04: yuruyus, bekleme, sahte dagilisi.
	await _fresh_room(&"awakening_vigil")
	await create_timer(2.5).timeout
	_quiet_ui()
	player.global_position = Vector2(620, 288)
	var vigil := get_first_node_in_group("vigil_shades")
	vigil.call("start_all")
	await _record_for(4.0)
	_flush_rec(dir, "vigil")
	## ODA 25: gece yuruyusu platform ustunden.
	await _fresh_room(&"mirrors_1927")
	await create_timer(1.5).timeout
	_quiet_ui()
	player.global_position = Vector2(330, 288)
	await _record_for(3.5)
	_flush_rec(dir, "night")
	## ODA 14: gercek dalga + gercek muhur.
	var room := await _fresh_room(&"library_forbidden_wing")
	await create_timer(1.5).timeout
	_quiet_ui()
	player.global_position = Vector2(300, 288)
	await _record_for(0.35)
	var spr := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if spr != null and spr.sprite_frames.has_animation(&"soul_cast"):
		spr.play(&"soul_cast")
	_make_wave(room, Vector2(318, 262))
	await _record_for(1.2)
	_flush_rec(dir, "soulcut")
	## ODA 30: gercek _seal_break.
	pm.mark_solved(&"core_seal")
	pm.mark_solved(&"core_defense")
	gs.player_progress_knowledge["ability_soul_slash"] = true
	await _fresh_room(&"core")
	await create_timer(1.5).timeout
	_quiet_ui()
	player.global_position = Vector2(360, 288)
	root.get_node("UiGate").set_cutscene(true)
	await create_timer(0.3).timeout
	_quiet_ui()
	var f := _make_final()
	f.call("_seal_break")
	await _record_for(2.6)
	_end_final(f)
	_flush_rec(dir, "seal")


# --- 3. Canli Gorsel Yakalama (gamescope --backend headless) ---------------------------------

func _save_shot(out_dir: String, filename: String) -> void:
	await process_frame
	await process_frame
	var img: Image = get_root().get_viewport().get_texture().get_image()
	var path := out_dir.path_join(filename)
	img.save_png(path)
	print("D3_SHOT ", path, " ", img.get_size())


func _run_captures(out_dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(out_dir)
	await _boot_main()
	var rm := root.get_node("RoomManager")
	var dm := root.get_node("DialogueManager")
	var gate := root.get_node("UiGate")
	var gs := root.get_node("GameState")
	var pm := root.get_node("PuzzleManager")
	var player := current_scene.get_node("Player") as Node2D

	## 1) ODA 04: Gercek yol gosteren golge (f2 beckon) + sahte golge (tint #9BB0A2) ayni karede.
	rm.enter_room(&"awakening_vigil", &"default")
	await create_timer(0.35).timeout
	dm.clear()
	gate.set_story(false)
	player.global_position = Vector2(650, 288)
	var vigil := get_first_node_in_group("vigil_shades")
	if vigil != null:
		for s in vigil.get("_shades"):
			var spr := s.get_node_or_null("GuideSprite") as AnimatedSprite2D
			if spr == null:
				continue
			if bool(s.get("fake")) and String(s.name) == "vigil_shade_near":
				s.global_position = Vector2(540, 288)
				spr.play(&"glide_walk")
				spr.frame = 2
			elif bool(s.get("fake")):
				s.global_position = Vector2(880, 288)
				spr.play(&"wait_beckon")
				spr.frame = 0
			else:
				s.global_position = Vector2(745, 288)
				spr.play(&"wait_beckon")
				spr.frame = 2
	await create_timer(0.35).timeout
	await _save_shot(out_dir, "01_vigil_guide_and_fake.png")

	## 2) ODA 22: Kirilmayan Ayna — ayna tintli yol gosteren golge (#9EB0C9).
	rm.enter_room(&"mirrors_unbroken", &"default")
	await create_timer(0.35).timeout
	dm.clear()
	gate.set_story(false)
	player.global_position = Vector2(210, 288)
	await create_timer(0.25).timeout
	await _save_shot(out_dir, "02_unbroken_mirror_guide.png")

	## 3) ODA 14: Ruh Kesimi sunagi (1.0 olcek, 4 kare animasyonlu) + ProtocolSeal (1.0 olcek) + Shard1.
	rm.enter_room(&"library_forbidden_wing", &"default")
	await create_timer(0.35).timeout
	dm.clear()
	gate.set_story(false)
	player.global_position = Vector2(210, 288)
	await create_timer(0.25).timeout
	await _save_shot(out_dir, "03_soul_cut_pickup_and_seal.png")

	## 4) ODA 14: Canli Ruh Kesimi dalgasi (fly) + carpma / soul_seal kirilma ani.
	var room14: Node = rm._rooms[&"library_forbidden_wing"]["root"]
	player.global_position = Vector2(290, 288)
	var wave := Area2D.new()
	wave.set_script(load("res://scripts/player/soul_slash_wave.gd"))
	wave.set("direction", 1.0)
	wave.set("speed", 0.0)
	wave.set("ignore_gate", true)
	room14.add_child(wave)
	wave.global_position = Vector2(342, 260)
	await create_timer(0.15).timeout
	await _save_shot(out_dir, "04_soul_cut_wave_fly.png")
	## Carpma + soul_seal kirilma karesi.
	wave.global_position = Vector2(382, 260)
	wave.call("trigger_hit")
	var seal1 := room14.get_node_or_null("Interactive/ProtocolSeal")
	if seal1 != null:
		var sigil := seal1.find_child("SealSigil", true, false) as Sprite2D
		if sigil != null:
			sigil.frame = 2
		seal1.call("_spawn_pixel_burst", 10, Color("#7E2D3A"), Color("#AB98A9"), Vector2(0, 280), 85.0, 150.0, 0.45, 3.0)
	await create_timer(0.06).timeout
	await _save_shot(out_dir, "05_soul_cut_hit_and_seal_break.png")

	## 5) ODA 30: Kristal muhur kirilma asamalari (bagli f0 -> patlama f5 + zincir f4 + parcacik + halka -> kirik f7).
	pm.mark_solved(&"core_seal")
	pm.mark_solved(&"core_defense")
	gs.set_world_flag(&"seal_shard_1", true)
	gs.set_world_flag(&"seal_shard_2", true)
	gs.player_progress_knowledge["ability_soul_slash"] = true
	rm.enter_room(&"core", &"default")
	await create_timer(0.35).timeout
	dm.clear()
	gate.set_story(false)
	player.global_position = Vector2(360, 288)
	var crystal := get_first_node_in_group("core_crystal") as Node2D
	var cpos := crystal.global_position if crystal != null else Vector2(480, 250)
	var chains := Sprite2D.new()
	chains.texture = load("res://assets/props/seal_chains_break_sheet.png")
	chains.hframes = 6
	chains.vframes = 1
	chains.frame = 0
	chains.offset = Vector2(0, -10)
	chains.scale = Vector2.ONE
	chains.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	chains.z_index = 4
	current_scene.add_child(chains)
	chains.global_position = cpos
	await create_timer(0.25).timeout
	await _save_shot(out_dir, "06_core_crystal_bound.png")

	## Patlama karesi (crystal f5 + chains f4 + crystal_shards + ruh kulu + sok halkasi).
	if crystal != null and crystal.has_method("set_break_frame"):
		crystal.set_break_frame(5)
	chains.frame = 4
	var shards := CPUParticles2D.new()
	shards.z_index = 7
	shards.texture = load("res://assets/props/crystal_shards.png")
	shards.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat := CanvasItemMaterial.new()
	mat.particles_animation = true
	mat.particles_anim_h_frames = 4
	mat.particles_anim_v_frames = 1
	shards.material = mat
	shards.anim_offset_max = 1.0
	shards.one_shot = true
	shards.explosiveness = 1.0
	shards.emitting = true
	shards.amount = 20
	shards.lifetime = 0.85
	shards.direction = Vector2(0, -1)
	shards.spread = 115.0
	shards.gravity = Vector2(0, 380)
	shards.initial_velocity_min = 110.0
	shards.initial_velocity_max = 260.0
	current_scene.add_child(shards)
	shards.global_position = cpos
	var ash := CPUParticles2D.new()
	ash.z_index = 7
	ash.one_shot = true
	ash.explosiveness = 1.0
	ash.emitting = true
	ash.amount = 32
	ash.lifetime = 1.2
	ash.direction = Vector2(0, -1)
	ash.spread = 180.0
	ash.gravity = Vector2(0, -35)
	ash.initial_velocity_min = 24.0
	ash.initial_velocity_max = 72.0
	ash.scale_amount_min = 2.0
	ash.scale_amount_max = 2.0
	ash.color = Color("#E1D3D1")
	current_scene.add_child(ash)
	ash.global_position = cpos
	var FS: GDScript = load("res://scripts/story/final_sequence.gd")
	var ring: Node2D = FS.ShockRing.new()
	ring.z_index = 7
	ring.set("duration", 0.5)
	ring.set("_t", 0.16)
	current_scene.add_child(ring)
	ring.global_position = cpos
	await create_timer(0.12).timeout
	await _save_shot(out_dir, "07_core_seal_shatter.png")

	## Kalici kirik taban (crystal f7) — final_seal_broken bayragi ile sonuk kaide.
	chains.queue_free()
	shards.queue_free()
	ash.queue_free()
	if is_instance_valid(ring):
		ring.queue_free()
	gs.set_story_flag(&"final_seal_broken", true)
	if crystal != null and crystal.has_method("set_break_frame"):
		crystal.set_break_frame(7)
	dm.clear()
	gate.set_story(false)
	await create_timer(0.25).timeout
	await _save_shot(out_dir, "08_core_crystal_broken_f7.png")
	print("D3_CAPTURE_DONE")
