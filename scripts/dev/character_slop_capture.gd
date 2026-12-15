extends SceneTree
## Noroi & Shilda anti-slop gorsel kanit yakalama betigi (goruntulu; headless degil).
## godot --path . -s res://scripts/dev/character_slop_capture.gd -- <cikti_klasoru>

func _wait_frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _show_line(dm: Node, speaker: String, text: String) -> void:
	dm.clear()
	await _wait_frames(2)
	dm.say(speaker, text)
	await _wait_frames(2)
	if dm.is_typing():
		dm.advance()
	await create_timer(0.22).timeout
	await _wait_frames(4)


func _save_shot(out_abs: String, filename: String) -> void:
	await _wait_frames(3)
	var img: Image = get_root().get_viewport().get_texture().get_image()
	var path := out_abs.path_join(filename)
	img.save_png(path)
	print("SHOT ", path)


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_TEST", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	var args := OS.get_cmdline_user_args()
	var out_abs: String = args[0] if args.size() > 0 else ProjectSettings.globalize_path("user://char_audit")
	DirAccess.make_dir_recursive_absolute(out_abs)
	change_scene_to_file("res://scenes/main/main.tscn")
	await _wait_frames(5)
	await create_timer(0.8).timeout

	var dm := root.get_node("DialogueManager")
	var gs := root.get_node("GameState")
	var rooms := root.get_node("RoomManager")
	var main_node := current_scene
	var player := main_node.get_node_or_null("Player") as Node2D
	var keeper := main_node.get_node_or_null("Keeper") as Node2D

	# Clear intro dialogue
	if dm.is_open:
		dm.clear()
	await _wait_frames(3)

	# 1. Awakening Vigil (where Keeper is natively present) - place Noroi and Shilda cleanly in frame
	if rooms.call("has_room", &"awakening_vigil"):
		rooms.call("enter_room", &"awakening_vigil", &"default")
		await create_timer(0.5).timeout
		if dm.is_open:
			dm.clear()
		if player and keeper:
			keeper.visible = true
			keeper.modulate = Color.WHITE
			keeper.global_position = Vector2(player.global_position.x + 110.0, 288.0)
			if keeper.has_node("AnimatedSprite2D"):
				var ks := keeper.get_node("AnimatedSprite2D") as AnimatedSprite2D
				ks.flip_h = true
				ks.play(&"observe")
		await _show_line(dm, "Noroi", "Bu odanın duvarları beni hatırlıyor.")
		await _save_shot(out_abs, "live_awakening_noroi_dlg.png")

		gs.call("set_shilda_named", true)
		await _show_line(dm, "Shilda", "Adımı söyledin. Ama hâlâ neyi unuttuğunu bilmiyorsun.")
		await _save_shot(out_abs, "live_awakening_shilda_dlg.png")

		gs.call("set_shilda_named", false)
		await _show_line(dm, "???", "Dur. Bu eşikten geçmeden önce dinle.")
		await _save_shot(out_abs, "live_awakening_unknown_dlg.png")

		await _show_line(dm, "", "Soğuk taşların arasından eski bir koku yükseliyor.")
		await _save_shot(out_abs, "live_awakening_narrator_dlg.png")
		dm.clear()

	# 2. Clean in-room pair captures (Library Hall & Mirrors Gallery)
	for pair in [
		[&"library_hall", "live_library_pair.png", false],
		[&"mirrors_gallery", "live_mirrors_pair.png", false],
		[&"core_bloom_garden", "live_core_human_pair.png", true],
	]:
		var rid: StringName = pair[0]
		var fname: String = pair[1]
		var is_human: bool = pair[2]
		if rooms.call("has_room", rid):
			rooms.call("enter_room", rid, &"default")
			await create_timer(0.5).timeout
			if dm.is_open:
				dm.clear()
			if player and keeper:
				keeper.visible = true
				keeper.modulate = Color.WHITE
				keeper.global_position = Vector2(player.global_position.x + 100.0, 288.0)
				if keeper.has_node("AnimatedSprite2D"):
					var ks := keeper.get_node("AnimatedSprite2D") as AnimatedSprite2D
					ks.flip_h = true
					ks.play(&"human_idle" if is_human else &"observe")
			await _save_shot(out_abs, fname)

	print("CHARACTER SLOP CAPTURE COMPLETE")
	quit()
