extends SceneTree
## Ara sahne parlaklık ve yazı okunurluğu ölçümü için aynı kareyi dört katmanda çizer:
## ham (yalnız resim), isik (ışık/sis/parçacık), zemin (alt gölge dahil, yazısız), tam (yazılı).
## Çalıştır: W=2400 H=1080 trr <ajan> shot cinematic_brightness_capture.gd -- <sahne>:<çekim> …   (çıktı: user://qa/shots/olc_*.png)
const Overlay := preload("res://scripts/ui/cinematic_overlay.gd")
const Shots := preload("res://scripts/ui/cinematic_shots.gd")
const View := preload("res://scripts/ui/cinematic_shot_view.gd")
const SETTLE_SEC := 2.0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_TOUCH_UI", "1")
	_run.call_deferred()


func _save(tag: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path("user://qa/shots")
	DirAccess.make_dir_recursive_absolute(dir)
	root.get_texture().get_image().save_png("%s/olc_%s.png" % [dir, tag])


func _measure(id: String, index: int) -> void:
	var o: CanvasLayer = Overlay.new()
	if Overlay.CUTSCENES.has(id):
		o._configure(id)
	else:
		o._configure_clip(id)
	root.add_child(o)
	while o._phase != Overlay.Phase.PLAYING or o._elapsed < 0.7:
		await process_frame
	if index > 0:
		o._show_shot(index)
	var lines: Array = (Shots.shots(id)[index] as Dictionary)["lines"]
	var best := 0
	for i in lines.size():
		if String(lines[i]).length() > String(lines[best]).length():
			best = i
	o._show_line(best)
	o._complete_line()
	await create_timer(SETTLE_SEC).timeout
	## Kare donar: dört görüntü aynı kamera ve aynı ışıkla karşılaştırılır.
	o.set_process(false)
	var view: Control = o._views[-1]
	view.set_process(false)
	for p in view._particles:
		p.speed_scale = 0.0
	var tag := "%s_s%d" % [id, index + 1]
	await _save(tag + "_tam")
	o._text_band.visible = false
	await _save(tag + "_zemin")
	o._skip_button.visible = false
	(o._stage.find_child("BottomGradient", true, false) as Control).visible = false
	await _save(tag + "_isik")
	for child in view.get_children():
		(child as CanvasItem).visible = child == view._frame
	var plain := Shader.new()
	plain.code = _plain_code()
	view._material.shader = plain
	await _save(tag + "_ham")
	print("OLC ", tag, " konusmaci=", o._speaker_label.get_global_rect(), " yazi=", o._subtitle_label.get_global_rect(),
		" gorunum=", root.get_visible_rect().size, " renk=", o._speaker_label.get_theme_color("font_color").to_html(false))
	o._abort()
	await process_frame
	await process_frame


## Aynı çerçeveleme, hiçbir efekt yok.
func _plain_code() -> String:
	var code: String = View.SHADER_CODE
	var start := code.find("	float lum = ")
	var end := code.find("	COLOR = vec4(c, COLOR.a);")
	assert(start > 0 and end > start)
	return code.substr(0, start) + code.substr(end)


func _run() -> void:
	await process_frame
	await process_frame
	for arg in OS.get_cmdline_user_args():
		for id: String in Shots.TABLE:
			if id == arg.get_slice(":", 0) or id.begins_with(arg.get_slice(":", 0) + "_"):
				var want := int(arg.get_slice(":", 1)) if ":" in arg else 0
				for i in Shots.shots(id).size():
					if want == 0 or want == i + 1:
						await _measure(id, i)
	print("CAPTURE DONE")
	quit(0)
