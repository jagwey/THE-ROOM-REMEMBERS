extends SceneTree
## trr v2 test v123_ui_audit.gd / trr v2 shot v123_ui_audit.gd <output> <before|after> <16x9|20x9>

const SHORT := "Neden?"
const LONG := "Askıdaki paltonun iç cebinde saatimin kayışı var. Bir de fotoğrafın yırtık öbür yarısı."
const LONG_NOTE := "Mart 1923’te ilk kırmızı çiçeği buldum, nisanda fideler çürüdü. Mayısta serayı kapatıp anahtarı bana verdiler."
const SEAL_TEXTURE := "res://assets/props/seal.png"
var _hud: CanvasLayer
var _dialogue: Node
var _death: Node
var _out := ""
var _tag := ""
var _failed := 0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_TOUCH_UI", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() == 3:
		_out = args[0]
		_tag = "%s_%s" % [args[1], args[2]]
		DirAccess.make_dir_recursive_absolute(_out)
		root.size = Vector2i(1600, 720) if args[2] == "20x9" else Vector2i(1280, 720)
	var gs := root.get_node("GameState")
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	gs.player_progress_knowledge["ability_shadow_dash"] = false
	_dialogue = root.get_node("DialogueManager")
	_death = root.get_node("DeathManager")
	change_scene_to_file("res://scenes/main/main.tscn")
	await create_timer(0.8).timeout
	_hud = get_first_node_in_group("hud")
	_dialogue.clear()
	root.get_node("UiGate").set_story(false)
	_hud.refresh_touch_controls()
	if args.size() == 3 and args[1].begins_with("r2_"):
		await _audit_seal_variants()
		print("V2 R2 failures=", _failed)
		quit(1 if _failed else 0)
		return
	await _shot("dash")
	_check(_hud.btn_dash.is_visible_in_tree(), "M1 basic dash visible")
	_audit_dash(gs)
	await _shot("shadow_dash")
	gs.player_progress_knowledge["ability_shadow_dash"] = false
	_hud.refresh_touch_controls()

	var sizes: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1600, 720)]
	if not _out.is_empty():
		sizes.assign([root.size])
	for sz in sizes:
		root.size = sz
		await process_frame
		await process_frame
		var short_size := await _audit_line(SHORT, "short")
		var long_size := await _audit_line(LONG, "long")
		var note_size := await _audit_line(LONG_NOTE, "long_note", "S.'nin Günlüğü")
		print("V2 viewport=", root.get_visible_rect().size, " short=", short_size, " long=", long_size, " note=", note_size)
		_check(short_size.x < long_size.x and short_size.y < long_size.y, "U2 both dimensions respond to the page")
		await _audit_high_player()

	await _audit_seal()
	if not _out.is_empty():
		await _audit_mourning()
	print("V2 failures=", _failed)
	quit(1 if _failed else 0)


func _audit_dash(gs: Node) -> void:
	var input := root.get_node("MobileInputManager")
	var count := [0]
	var increment := func(): count[0] += 1
	input.dash_pressed.connect(increment)
	var position: Vector2 = _hud.btn_dash.get_global_rect().get_center()
	_touch(position, true)
	var button_fired: bool = count[0] == 1 and input.dash_held
	_check(get_first_node_in_group("player").is_dashing(), "M1 touch starts Noroi's base dash in Awakening")
	var drag := InputEventScreenDrag.new()
	drag.index = 7
	drag.position = position - Vector2(65.0, 0.0)
	_hud._input(drag)
	_touch(drag.position, false)
	_check(button_fired and count[0] == 1 and not input.dash_held, "M1 dash button fires once and releases even when dragged")
	position = Vector2(_hud.safe_area.size.x * 0.58, _hud.safe_area.size.y * 0.45) + _hud.safe_area.global_position
	_touch(position, true)
	drag.position = position + Vector2(65.0, 0.0)
	_hud._input(drag)
	_touch(drag.position, false)
	_check(count[0] == 2 and not input.dash_held, "M1 right-side swipe remains a separate dash path")
	for mapped in InputMap.action_get_events(&"dash"):
		if mapped is InputEventKey:
			var key := mapped.duplicate() as InputEventKey
			key.pressed = true
			root.push_input(key, true)
			key.pressed = false
			root.push_input(key, true)
			break
	_check(count[0] == 3 and not input.dash_held, "M1 the mapped keyboard key still fires and releases dash")
	input.dash_pressed.disconnect(increment)
	var before: Color = _hud.btn_dash.modulate
	gs.player_progress_knowledge["ability_shadow_dash"] = true
	_hud.refresh_touch_controls()
	var caption := _hud.btn_dash.get_node("DashCaption") as Label
	var cap_rect: Rect2 = caption.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, caption.size)
	_check(_hud.btn_dash.is_visible_in_tree() and _hud.btn_dash.modulate != before and caption.text == "Gölge Atıl",
		"M1 shadow upgrade stands out")
	_check(cap_rect.position.x >= 0.0 and cap_rect.end.x <= root.get_visible_rect().size.x,
		"M1 dash caption stays within viewport bounds")


func _audit_line(line: String, name: String, speaker: String = "Noroi") -> Vector2:
	_dialogue.say(speaker, line)
	await process_frame
	await process_frame
	var panel: Control = _hud.dialogue_panel
	var initial := panel.size
	_dialogue.advance()
	await create_timer(0.23).timeout
	var bounds: Rect2 = panel.get_global_rect()
	_check(initial.is_equal_approx(bounds.size), "U2 %s size stable during reveal" % name)
	_check(_hud.safe_area.get_global_rect().encloses(bounds), "U2 %s safe area" % name)
	var label: Label = _hud.dialogue_text
	_check(bounds.encloses(label.get_global_rect()), "U2 %s text box within panel" % name)
	if speaker == "Noroi":
		var portrait: Rect2 = _hud._medallion.get_global_rect()
		_check(bounds.encloses(portrait), "U2 %s portrait within panel" % name)
		_check(not label.get_global_rect().intersects(portrait), "U2 %s text clear of portrait" % name)
	else:
		_check(not _hud._medallion.visible, "U2 %s no portrait inset" % name)
	_check(_dialogue.visible_page_text().replace("\n", " ") == line, "U2 %s real line stays whole" % name)
	await _shot(name)
	_dialogue.clear()
	return bounds.size


func _audit_high_player() -> void:
	var player := get_first_node_in_group("player") as Node2D
	var from := player.global_position
	var vp := root.get_visible_rect().size
	player.global_position = player.get_canvas_transform().affine_inverse() * Vector2(vp.x * 0.5, 90.0)
	_dialogue.say("Noroi", LONG)
	await process_frame
	var panel := _hud.dialogue_panel as Control
	var player_rect: Rect2 = _hud._dialogue_player_rect()
	player_rect.position += _hud.safe_area.global_position
	_check(not panel.get_global_rect().intersects(player_rect), "U2 elevated player avoids the long bubble")
	_check(_hud.safe_area.get_global_rect().encloses(panel.get_global_rect()), "U2 displaced bubble stays inside safe area")
	_dialogue.clear()
	player.global_position = from
	await process_frame


func _audit_seal() -> void:
	var rooms := root.get_node("RoomManager")
	rooms.enter_room(&"library_witness")
	await create_timer(0.55).timeout
	_dialogue.clear()
	var seal := rooms.get_active_room_root().get_node("Interactive/SealEcho") as Area2D
	var sprite := seal.get_node("Sprite2D") as Sprite2D
	var player := get_first_node_in_group("player") as Node2D
	player.global_position = seal.global_position + Vector2(-58.0, 18.0)
	await create_timer(0.65).timeout
	var visible_size := Vector2(sprite.texture.get_image().get_used_rect().size) * sprite.scale.abs()
	var hit_rect: Rect2 = _hud._tap_rect(seal)
	var view_hit := seal.get_canvas_transform() * hit_rect
	print("V2 SealEcho scale=", sprite.scale, " emblem=", visible_size, " viewport tap rect=", view_hit)
	_check(sprite.scale == Vector2.ONE and sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
		"U4 red echo seal uses integer-scale pixel art")
	var tap: Vector2 = sprite.get_global_transform_with_canvas() * Vector2(23.0, 0.0)
	_check(view_hit.size.x >= 48.0 and _hud._world_tap_target(tap) == seal, "U4 direct hit on enlarged seal edge")
	await _shot("seal")
	_touch(tap, true, true)
	_touch(tap, false, true)
	_check(root.get_node("EchoManager").active_echo == &"witness_seal", "U4 edge tap opens the real echo")
	_dialogue.clear()


func _audit_seal_variants() -> void:
	var rooms := root.get_node("RoomManager")
	var visits := [
		[&"library_witness", ["ClockEcho", "FlowerEcho", "SealEcho", "WitnessSeal"]],
		[&"decay_vines", ["VineLever"]],
		[&"decay_greenhouse", ["GlassNote"]],
		[&"experiment_authority", ["AuthoritySeal"]],
		[&"library_forbidden_wing", ["ProtocolSeal", "Shard1", "ProtocolSeal2"]],
		[&"mirrors_gallery", ["GallerySeal"]],
		[&"mirrors_shrine", ["Shard2"]],
		[&"core_seal_chamber", ["Bond1", "Bond2", "Bond3"]],
		[&"mirrors_reverse", ["ShieldAura"]],
	]
	for visit in visits:
		var id: StringName = visit[0]
		rooms.enter_room(id)
		await create_timer(0.35).timeout
		_dialogue.clear()
		var room: Node2D = rooms.get_active_room_root()
		var player := get_first_node_in_group("player") as Node2D
		var focus := Vector2.ZERO
		for item: String in visit[1]:
			var target := room.find_child(item, true, false) as Node2D
			if target:
				focus += target.global_position
		focus /= visit[1].size()
		player.global_position.x = focus.x - (34.0 if id == &"library_witness" else 46.0)
		if id == &"library_forbidden_wing":
			# Capture from the front so the back-side sensor does not open the first seal.
			var first_seal := room.find_child("ProtocolSeal", true, false) as Node2D
			player.global_position.x = first_seal.global_position.x - 38.0
		var camera := get_first_node_in_group("follow_camera") as Camera2D
		camera.set("_goal_pan_pending", false)
		camera.call("snap_to_target")
		await create_timer(0.28).timeout
		for item: String in visit[1]:
			var target := room.find_child(item, true, false) as Node2D
			var sprite := _seal_sprite(target)
			_check(sprite != null and sprite.is_visible_in_tree(), "%s/%s visible in active room" % [id, item])
			if sprite:
				_measure_seal(id, item, sprite)
				if target.has_method("on_interact") and _tag.begins_with("r2_after"):
					var hit: Rect2 = target.get_canvas_transform() * _hud._tap_rect(target)
					print("V2 TAP ", id, "/", item, " sprite target=", hit.size)
					_check(hit.size.x >= 48.0 and hit.size.y >= 48.0, "%s/%s has a 48 px tap target" % [id, item])
		await _shot(String(id))
		if id == &"library_witness":
			await _check_mourning_visual(room)
			var receiver := room.find_child("WitnessSeal", true, false) as Node2D
			player.global_position.x = receiver.global_position.x - 52.0
			camera.call("snap_to_target")
			await _shot("witness_receiver")


func _seal_sprite(target: Node2D) -> Sprite2D:
	if target is Sprite2D:
		return target
	if target == null:
		return null
	for sprite: Sprite2D in target.find_children("*", "Sprite2D", true, false):
		if sprite.texture and (sprite.texture.resource_path == SEAL_TEXTURE or sprite.name == &"SealSigil"):
			return sprite
	return target.get_node_or_null("Sprite2D") as Sprite2D


func _measure_seal(id: StringName, item: String, sprite: Sprite2D) -> void:
	var sprite_rect := sprite.get_rect()
	var image := sprite.texture.get_image()
	if sprite.hframes > 1 or sprite.vframes > 1:
		var frame_size := Vector2i(sprite_rect.size)
		image = image.get_region(Rect2i(sprite.frame_coords * frame_size, frame_size))
	var used := Rect2(image.get_used_rect())
	used.position += sprite_rect.position
	var rect: Rect2 = sprite.get_global_transform_with_canvas() * used
	var px := rect.size * Vector2(root.size) / root.get_visible_rect().size
	var inside := root.get_visible_rect().encloses(rect)
	print("V2 SEAL ", id, "/", item, " scale=", sprite.scale, " screen=", rect.size,
		" output=", px, " inside=", inside,
		" texture=", sprite.texture.resource_path)
	_check(inside, "%s/%s emblem entirely in capture" % [id, item])
	if not item == "ShieldAura":
		_check(sprite.scale == Vector2.ONE and rect.size.x >= 40.0, "%s/%s readable at native scale" % [id, item])


func _check_mourning_visual(room: Node2D) -> void:
	var keeper := get_first_node_in_group("keeper")
	var seal: Node2D = room.find_child("SealEcho", true, false)
	var player := get_first_node_in_group("player") as Node2D
	_death.is_dying = true
	_death.cinematic = false
	_death.phase_changed.emit(2)
	keeper.mourn_corpse(player.global_position, "")
	seal.call("_pulse_visual")
	await create_timer(0.23).timeout
	print("V2 PULSE ", seal.modulate)
	if _tag.begins_with("r2_after"):
		_check(seal.modulate.r > 1.0 and seal.modulate.g <= 1.0 and seal.modulate.b <= 1.0, "seal pulse lifts red only")
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(_out.path_join("%s_mourning_pulse.png" % _tag))
	await create_timer(0.13).timeout
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(_out.path_join("%s_mourning_clear.png" % _tag))
	var hint: Label = keeper.hint
	var rect: Rect2 = hint.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, hint.size)
	var scale := Vector2(image.get_size()) / root.get_visible_rect().size
	var pixels := Rect2i(rect.position * scale, rect.size * scale)
	print("V2 HINT rect=", rect, " pixels=", pixels, " font=", hint.get_theme_font_size("font_size"),
		" layer=", hint.get_canvas_layer_node().layer if hint.get_canvas_layer_node() else 0,
		" parent_alpha=", (hint.get_parent() as CanvasItem).modulate.a if hint.get_parent() is CanvasItem else 1.0)
	_check(root.get_visible_rect().grow(-12.0).encloses(rect), "mourning is inside the safe area")
	var fg := hint.get_theme_color("font_color")
	var bg := image.get_pixelv(pixels.position + Vector2i(8, pixels.size.y / 2))
	var nearest := Color.BLACK
	var min_error := INF
	for y in range(maxi(0, pixels.position.y), mini(image.get_height(), pixels.end.y)):
		for x in range(maxi(0, pixels.position.x), mini(image.get_width(), pixels.end.x)):
			var c := image.get_pixel(x, y)
			var error := absf(c.r - fg.r) + absf(c.g - fg.g) + absf(c.b - fg.b)
			if error < min_error:
				min_error = error
				nearest = c
	var ratio := (_relative_luminance(nearest) + 0.05) / (_relative_luminance(bg) + 0.05)
	print("V2 CONTRAST fg=#", nearest.to_html(false), " bg=#", bg.to_html(false), " ratio=", ratio, " fg_error=", min_error)
	_check(ratio >= 4.5 and min_error < 0.06, "mourning screenshot contrast at least 4.5:1")
	if _tag.begins_with("r2_after"):
		_check(hint.get_canvas_layer_node().layer > _hud.layer and hint.get_theme_font_size("font_size") == 20
			and hint.get_theme_constant("outline_size") > 0, "mourning is outlined and above the HUD")
		var actor := keeper as Node2D
		var keeper_position := actor.global_position
		actor.global_position = actor.get_canvas_transform().affine_inverse() * Vector2(-10.0, 10.0)
		keeper._show_hint(hint.text)
		var edge_rect := hint.get_global_rect()
		_check(_hud.safe_area.get_global_rect().grow(-12.0).encloses(edge_rect), "mourning stays in bounds at the screen edge")
		actor.global_position = keeper_position
	_touch(rect.get_center(), true, true)
	_touch(rect.get_center(), false, true)
	await create_timer(0.10).timeout
	_check(not hint.visible, "mourning tap skips the overlay")
	_death.is_dying = false
	_death.phase_changed.emit(0)


func _relative_luminance(color: Color) -> float:
	var linear := color.srgb_to_linear()
	return 0.2126 * linear.r + 0.7152 * linear.g + 0.0722 * linear.b


func _audit_mourning() -> void:
	var keeper := get_first_node_in_group("keeper")
	_death.is_dying = true
	_death.cinematic = false
	_death.phase_changed.emit(2)
	var start := Time.get_ticks_msec()
	keeper.mourn_corpse(Vector2.ZERO, "")
	await _shot("mourning")
	while keeper.hint.visible and Time.get_ticks_msec() - start < 3000:
		await process_frame
	var elapsed := Time.get_ticks_msec() - start
	print("V2 repeated mourning (automatic) ms=", elapsed)
	_check(elapsed >= 1250 and elapsed < 2500, "U3 recurring hint fits reading time")
	keeper.mourn_corpse(Vector2.ZERO, "")
	await create_timer(0.22).timeout
	_touch(Vector2(340.0, 180.0), true, true)
	_touch(Vector2(340.0, 180.0), false, true)
	await create_timer(0.10).timeout
	_check(not keeper.hint.visible, "U3 real touch skips recurring hint")
	_death.cinematic = true
	var pages: Array[int] = []
	var on_line := func(_speaker: String, _text: String): pages.append(Time.get_ticks_msec())
	_dialogue.line_shown.connect(on_line)
	keeper.mourn_corpse(Vector2.ZERO, "")
	start = Time.get_ticks_msec()
	while keeper._busy and Time.get_ticks_msec() - start < 12000:
		await process_frame
	_dialogue.line_shown.disconnect(on_line)
	var gaps: Array[int] = []
	for i in range(1, pages.size()):
		gaps.append(pages[i] - pages[i - 1])
	print("V2 first mourning page intervals ms=", gaps)
	_check(gaps.size() == 2 and gaps[0] < 1100 and gaps[1] > 3200 and not keeper._busy,
		"U3 first mourning auto-advances according to page length")
	_death.is_dying = false


func _touch(position: Vector2, pressed: bool, whole_tree: bool = false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 7
	event.position = position
	event.pressed = pressed
	if whole_tree:
		root.push_input(event, true)
	else:
		_hud._input(event)


func _shot(name: String) -> void:
	if _out.is_empty():
		return
	await create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(_out.path_join("%s_%s.png" % [_tag, name]))


func _check(ok: bool, message: String) -> void:
	print("V2 ", "PASS " if ok else "FAIL ", message)
	if not ok:
		_failed += 1
