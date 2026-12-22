extends SceneTree
## v1.23 aynalar görüntüsü: oda başına lanet %20 / %70 ve camda kalanlar.
## ~/.cache/trr_qa/bin/trr v3 shot v123_mirror_capture.gd <mutlak_klasör> [oda1,oda2]

const ROOMS: Array[StringName] = [&"mirrors_reverse", &"mirrors_gallery", &"mirrors_unbroken", &"mirrors_labyrinth", &"mirrors_shrine", &"mirrors_1927"]

var out := ""
var Glass: GDScript ## Autoload adları derlenmiş olsun diye çalışırken yüklenir.


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	call_deferred("_run")


func _snap(label: String) -> void:
	root.get_node("DialogueManager").clear() ## Oda sözleri kadrajı kapatmasın.
	root.get_node("UiGate").set_story(false)
	for i in 12:
		await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out.path_join(label + ".png"))
	print("SHOT ", label)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	var only: PackedStringArray = String(args[1]).split(",", false) if args.size() > 1 else PackedStringArray()
	DirAccess.make_dir_recursive_absolute(out)
	Glass = load("res://scripts/world/mirror_glass.gd")
	var gs := root.get_node("GameState")
	var cm := root.get_node("CurseManager")
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.8).timeout
	for id in ROOMS:
		if not only.is_empty() and not only.has(String(id)):
			continue
		for k in ["mirror_vanish_seen", "mirror_return_seen", "mirror_talk_" + String(id)]:
			gs.player_progress_knowledge[k] = true
		Glass.reset_state()
		cm.set_curse(20.0)
		root.get_node("RoomManager").call("enter_room", id, &"default")
		await create_timer(0.7).timeout
		var room: Node = root.get_node("RoomManager").call("get_active_room_root")
		var glass: Node2D = Glass.attach(room)
		var player := get_first_node_in_group("player") as Node2D
		var width := float(room.get("bounds").size.x)
		root.get_node("DialogueManager").clear()
		root.get_node("UiGate").set_story(false)
		player.set_physics_process(false)
		## Gövdenin cama en çok düştüğü yer.
		var best := -1.0
		for sx in range(120, int(width) - 80, 30):
			player.global_position = Vector2(sx, 288)
			for i in 25:
				await process_frame
			if glass.is_reflection_on_glass():
				best = sx
				if absf(sx - width * 0.5) < 160.0:
					break
		player.global_position = Vector2(best if best > 0.0 else width * 0.5, 288)
		await create_timer(0.7).timeout
		await _snap("%s_20" % id)
		print("INFO %s x=%.0f" % [id, player.global_position.x])
		cm.set_curse(70.0)
		await create_timer(2.2).timeout
		await _snap("%s_70" % id)
		cm.set_curse(20.0)
		await create_timer(1.5).timeout
		var groups: Array = glass.get("_groups")
		for gi in groups.size():
			var g: Dictionary = groups[gi]
			var done := false
			for sx in range(120, int(width) - 80, 60):
				player.global_position = Vector2(sx, 288)
				for i in 20:
					await process_frame
				var ax: float = glass._anchor_near(g, float(sx))
				var view: Rect2 = glass.view_rect()
				var d := absf(ax - sx)
				if is_nan(ax) or d < float(g["near"]) + 15.0 or d > float(g["far"]) - 15.0 or ax < view.position.x + 40.0 or ax > view.end.x - 40.0:
					continue
				g["alpha"] = 0.999
				g["leaving"] = false
				g["cooldown"] = 0.0
				g["approach"] = 0.0
				glass.set_process(false)
				g["x"] = ax
				for c in glass.get_children():
					c.queue_redraw()
				await _snap("%s_kalan%d" % [id, gi])
				glass.set_process(true)
				g["alpha"] = 0.0
				done = true
				break
			if not done:
				print("WARN %s küme %d için kadraj bulunamadı" % [id, gi])
		player.set_physics_process(true)
	print("CAPTURE DONE")
	quit()
