extends RefCounted
## Ortak başlık kartı görünümü (bölge kartı + Hafıza Mührü bildirimi): koyu zemin, iki ince çizgi, başlık + alt yazı.

## `container` içine zemin, çizgiler ve iki etiket kurar. `width`: içerik genişliği, `line_h`: üst-alt çizgi aralığı.
## Dönen sözlük: backing, top_line, bottom_line, title, sub.
static func build(container: Control, width: float, line_h: float, line_color: Color) -> Dictionary:
	var backing := _strip(container, width, 0, line_h, Color(Palette.VOID, 0.84))
	backing.name = "Backing"
	var top := _strip(container, width, 0, 1, line_color)
	var vbox := VBoxContainer.new()
	vbox.position = Vector2(0, 2)
	vbox.size = Vector2(width, line_h - 4.0)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(vbox)

	var title := Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.apply_outlined(title, 16 if line_h <= 48 else UiTheme.TITLE, true, Palette.IVORY)
	vbox.add_child(title)

	var sub := Label.new()
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.apply_outlined(sub, 12 if line_h <= 48 else UiTheme.HINT, false, Palette.PALE_LILAC)
	vbox.add_child(sub)

	var bottom := _strip(container, width, line_h - 1, 1, line_color)
	return {"backing": backing, "top_line": top, "bottom_line": bottom, "title": title, "sub": sub}


static func _strip(parent: Control, width: float, y: float, height: float, color: Color) -> TextureRect:
	var gradient := Gradient.new()
	var edge := Color(color, 0.0)
	gradient.offsets = PackedFloat32Array([0.0, 0.18, 0.82, 1.0])
	gradient.colors = PackedColorArray([edge, color, color, edge])
	var texture := GradientTexture1D.new()
	texture.gradient = gradient
	texture.width = 128
	var strip := TextureRect.new()
	strip.texture = texture
	strip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	strip.position.y = y
	strip.size = Vector2(width, height)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(strip)
	return strip
