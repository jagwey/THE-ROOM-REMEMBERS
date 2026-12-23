extends SceneTree
## Deneme kipi ekran görüntüleri (ekran dışı): başlık işareti, panel bölümleri, oyundaki düğme ve bilgi.
## Çalıştır: trr <ajan> shot test_mode_capture.gd   (çıktı: user://qa/shots/tm_*.png)
var tm: Node
var gate: Node


func _initialize() -> void:
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_TOUCH_UI", "1")
	OS.set_environment("TORIMON_FORCE_TITLE", "1")
	_run.call_deferred()


func _wait(n: int) -> void:
	for i in n:
		await process_frame


func _shot(id: String) -> void:
	await _wait(8)
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path("user://qa/shots")
	DirAccess.make_dir_recursive_absolute(dir)
	root.get_texture().get_image().save_png("%s/tm_%s.png" % [dir, id])
	print("SHOT ", dir, "/tm_", id, ".png")


func _calm() -> void:
	for i in 60:
		root.get_node("DialogueManager").clear()
		await process_frame


func _sections(prefix: String) -> void:
	tm.open_panel()
	await _wait(4)
	for id: StringName in tm.panel.SECTIONS:
		tm.panel.show_section(id)
		await _shot(prefix + String(id))
	tm.close_panel()


func _run() -> void:
	tm = root.get_node("TestMode")
	gate = root.get_node("UiGate")
	var gs := root.get_node("GameState")
	root.get_node("SaveManager").delete_all_save_files()
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await _wait(60)
	await _shot("title_off")
	print("enable ", await tm.enable(false))
	await _wait(60)
	await _shot("title_on")
	tm.open_panel()
	await _shot("title_panel")
	await tm.run_in_play(func() -> void: pass)
	await _wait(60)
	await _calm()
	print("layer ", gate.current_layer(), " room ", root.get_node("RoomManager").get_active_room_id())
	await _shot("play_button")
	tm.set_button_hidden(true)
	await _shot("play_hidden")
	tm.set_button_hidden(false)
	get_first_node_in_group("session_menu").open_menu()
	await _wait(10)
	await _shot("play_menu")
	get_first_node_in_group("session_menu").close_menu()
	tm.set_info_visible(true)
	tm.travel(&"mirrors_gallery")
	await _calm()
	tm.overlay.flash("2 bulmaca çözüldü")
	await _shot("play_info")
	await _sections("panel_")
	await tm.disable()
	await _wait(60)
	await _shot("title_after_off")
	print("CAPTURE DONE")
	quit(0)
