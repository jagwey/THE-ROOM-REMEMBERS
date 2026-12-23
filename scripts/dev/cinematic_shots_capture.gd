extends SceneTree
## Ara sahnelerin her çekimini en uzun satırıyla ekran dışı çizer; ayrıca ipucu ve geçme sorusu.
## Çalıştır: W=1600 H=720 trr <ajan> shot cinematic_shots_capture.gd [-- <sahne önekleri>]   (çıktı: user://qa/shots/cs_*.png)
const Overlay := preload("res://scripts/ui/cinematic_overlay.gd")
const Shots := preload("res://scripts/ui/cinematic_shots.gd")
const SETTLE_SEC := 1.6

var _size := ""


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_TOUCH_UI", "1")
	_run.call_deferred()


func _shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path("user://qa/shots")
	DirAccess.make_dir_recursive_absolute(dir)
	root.get_texture().get_image().save_png("%s/cs_%s_%s.png" % [dir, id, _size])
	print("SHOT cs_", id, "_", _size)


func _longest(lines: Array) -> int:
	var best := 0
	for i in lines.size():
		if String(lines[i]).length() > String(lines[best]).length():
			best = i
	return best


func _open(id: String) -> CanvasLayer:
	var o: CanvasLayer = Overlay.new()
	if Overlay.CUTSCENES.has(id):
		o._configure(id)
	else:
		o._configure_clip(id)
	root.add_child(o)
	while o._phase != Overlay.Phase.PLAYING or o._elapsed < 0.7:
		await process_frame
	return o


func _run() -> void:
	await process_frame
	await process_frame
	var win := root.size
	_size = "%dx%d" % [win.x, win.y]
	var only := OS.get_cmdline_user_args()
	for id: String in Shots.TABLE:
		if not only.is_empty() and not (id.get_slice("_", 0) in only):
			continue
		root.get_node("GameState").set_world_flag(String(Overlay.TAP_HINT_FLAG), id != "cs01_awakening_rift")
		var o := await _open(id)
		var shots: Array = Shots.shots(id)
		for i in shots.size():
			if i > 0:
				o._show_shot(i)
			o._show_line(_longest((shots[i] as Dictionary)["lines"]))
			o._complete_line()
			o._marker_time = 0.0
			await create_timer(SETTLE_SEC).timeout
			o._marker_time = 0.0
			await _shot("%s_s%d" % [id, i + 1])
			if id == "cs01_awakening_rift" and i == 0:
				o._on_skip_pressed()
				await _shot("%s_soru" % id)
				o._arm_skip(0.0)
				o._show_hint = false
				o._hint_label.visible = false
				o._place_marker(0.0)
		o._abort()
		await process_frame
		await process_frame
	print("CAPTURE DONE")
	quit(0)
