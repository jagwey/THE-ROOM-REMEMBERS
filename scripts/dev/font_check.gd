extends SceneTree

const TR_GLYPHS := "ğüşıöçİĞÜŞÖÇ«»—…·âÂ"
const Overlay := preload("res://scripts/ui/cinematic_overlay.gd")

var _failures := 0


func _check(ok: bool, msg: String, detail: Variant = "") -> void:
	if not ok:
		_failures += 1
	print("FONT_CHECK ", "PASS " if ok else "FAIL ", msg, " ", detail)


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await process_frame
	await create_timer(0.8).timeout

	## 1. Mevcut PixeloidSans piksel oda HUD fontu bozulmadı.
	var hud = root.find_child("HUD", true, false)
	if hud == null:
		hud = root.get_tree().get_first_node_in_group("hud")
	_check(hud != null, "HUD bulundu")
	if hud:
		var text = hud.find_child("Text", true, false)
		var speaker = hud.find_child("Speaker", true, false)
		var hint = hud.find_child("Hint", true, false)
		for n in [text, speaker, hint]:
			if n:
				var f: Font = n.get_theme_font("font")
				var p: String = f.resource_path if f else "null"
				print("FONT_CHECK ", n.name, " path=", p, " sz=", n.get_theme_font_size("font_size"))
				_check("PixeloidSans" in p, "HUD %s piksel fontunu koruyor" % n.name, p)

	## 2. Yeni anti-aliased sinematik fontlar (Spectral) yüklü ve ayarları doğru.
	var ut := root.get_node_or_null("UiTheme")
	_check(ut != null, "UiTheme autoload var")
	if ut != null:
		var fonts := {
			"font_cinematic": ut.get("font_cinematic") as Font,
			"font_cinematic_bold": ut.get("font_cinematic_bold") as Font,
			"font_cinematic_title": ut.get("font_cinematic_title") as Font,
			"font_cinematic_italic": ut.get("font_cinematic_italic") as Font,
		}
		for key: String in fonts:
			var f: Font = fonts[key]
			_check(f != null and "Spectral" in f.resource_path, "%s yüklü" % key, f.resource_path if f else "null")
			if f is FontFile:
				var ff := f as FontFile
				_check(ff.antialiasing == TextServer.FONT_ANTIALIASING_GRAY, "%s AA=GRAY" % key, ff.antialiasing)
				_check(ff.subpixel_positioning == TextServer.SUBPIXEL_POSITIONING_AUTO, "%s subpixel=AUTO" % key, ff.subpixel_positioning)
				_check(ff.hinting == TextServer.HINTING_LIGHT, "%s hinting=LIGHT" % key, ff.hinting)
			if f != null:
				var missing: Array[String] = []
				for i in TR_GLYPHS.length():
					var ch := TR_GLYPHS.substr(i, 1)
					if not f.has_char(ch.unicode_at(0)):
						missing.append(ch)
				_check(missing.is_empty(), "%s TR glifleri (%s)" % [key, TR_GLYPHS], "".join(missing))

	## 3. CinematicOverlay ve CreditsScroll yeni sinematik fontu kullanıyor.
	var ov: CanvasLayer = Overlay.new()
	ov._configure_clip("cs05_memory_book")
	root.add_child(ov)
	ov.set_process(false)
	var sub_f: Font = ov._subtitle_label.get_theme_font("font")
	var spk_f: Font = ov._speaker_label.get_theme_font("font")
	var skp_f: Font = ov._skip_button.get_theme_font("font")
	_check(sub_f != null and "Spectral-Medium" in sub_f.resource_path, "CinematicOverlay altyazı Spectral-Medium", sub_f.resource_path if sub_f else "null")
	_check(spk_f != null and "Spectral-SemiBold" in spk_f.resource_path, "CinematicOverlay konuşmacı Spectral-SemiBold", spk_f.resource_path if spk_f else "null")
	_check(skp_f != null and "Spectral-Medium" in skp_f.resource_path, "CinematicOverlay Geç düğmesi Spectral-Medium", skp_f.resource_path if skp_f else "null")
	ov._abort()
	await process_frame

	var credits_script := load("res://scripts/ui/credits_scroll.gd") as GDScript
	_check(credits_script != null, "CreditsScroll script yüklendi")
	if credits_script != null:
		var cr: ScrollContainer = credits_script.new()
		root.add_child(cr)
		await process_frame
		var cr_labels := cr.find_children("*", "Label", true, false)
		var cr_ok := not cr_labels.is_empty()
		for lbl in cr_labels:
			var cf: Font = (lbl as Label).get_theme_font("font")
			if cf == null or not ("Spectral" in cf.resource_path):
				cr_ok = false
		_check(cr_ok, "CreditsScroll tüm satırlar Spectral kullanıyor", cr_labels.size())
		cr.queue_free()
		await process_frame

	print("FONT_CHECK DONE failures=", _failures)
	quit(1 if _failures > 0 else 0)
