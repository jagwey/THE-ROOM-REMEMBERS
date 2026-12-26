class_name CreditsScroll
extends ScrollContainer
## Kayan jenerik metni (içerik CreditsData'da). Başlık ekranı "Jenerik" sayfası ve final sonrası jenerik
## aynı bileşeni kullanır: `play(süre)` metni alttan üste kaydırır, bitince `finished` yayar.

signal finished

## Satırlar üst ve alt kenarda bu kadar mesafede yumuşakça söner (zemin rengi ne olursa olsun).
const EDGE_FADE_PX := 34.0
const FONT_REG_PATH := "res://assets/fonts/Spectral-Medium.ttf"
const FONT_BOLD_PATH := "res://assets/fonts/Spectral-SemiBold.ttf"
const FONT_TITLE_PATH := "res://assets/fonts/Spectral-Bold.ttf"
const FONT_ITALIC_PATH := "res://assets/fonts/Spectral-Italic.ttf"
const FALLBACK_VOID := Color("#09060a")
const FALLBACK_IVORY := Color("#eae2e4")
const FALLBACK_LILAC := Color("#c6b6cc")
const FALLBACK_CRIMSON := Color("#d95b6e")
const EDGE_FADE_CODE := "shader_type canvas_item;
uniform float top;
uniform float bottom;
uniform float band;
varying float canvas_y;
void vertex() { canvas_y = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y; }
void fragment() { COLOR.a *= smoothstep(0.0, band, canvas_y - top) * smoothstep(0.0, band, bottom - canvas_y); }"

var _tween: Tween
var _speed := 1.0
var _box: VBoxContainer


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	var shader := Shader.new()
	shader.code = EDGE_FADE_CODE
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter(&"band", EDGE_FADE_PX)
	material = mat
	item_rect_changed.connect(_sync_edges)


func _ready() -> void:
	_build()


func _autoload(node_name: String) -> Node:
	var tree := get_tree()
	return tree.root.get_node_or_null(node_name) if tree != null and tree.root != null else null


func _palette_color(prop: String, fallback: Color) -> Color:
	var pal := _autoload("Palette")
	if pal != null and prop in pal:
		return pal.get(prop) as Color
	return fallback


func _build() -> void:
	if _box != null:
		return
	var ut := _autoload("UiTheme")
	var hint_sz := int(ut.get("HINT")) if ut != null else 14
	var body_sz := int(ut.get("BODY")) if ut != null else 16
	var ivory := _palette_color("IVORY", FALLBACK_IVORY)
	var lilac := _palette_color("PALE_LILAC", FALLBACK_LILAC)
	var head_col := _palette_color("CRIMSON", FALLBACK_CRIMSON).lightened(0.35)

	_box = VBoxContainer.new()
	_box.use_parent_material = true
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 4)
	add_child(_box)
	var lead := Control.new() ## metin alttan girsin; ilk satır çerçeveye yapışmasın
	lead.custom_minimum_size.y = 120
	_box.add_child(lead)
	var t := Label.new()
	t.text = CreditsData.TITLE
	t.use_parent_material = true
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_apply_credit_style(t, 24, true, ivory, true, false)
	_box.add_child(t)
	_line(CreditsData.TAGLINE, hint_sz, false, lilac, true)
	for s in CreditsData.SECTIONS:
		_line("", 8, false, ivory)
		if String(s["head"]) != "":
			_line(String(s["head"]).to_upper(), hint_sz, true, head_col)
		for l in s["lines"]:
			_line(String(l), body_sz, false, ivory)
	var tail := Control.new()
	tail.custom_minimum_size.y = 72
	_box.add_child(tail)


func _line(text: String, size: int, bold: bool, color: Color, italic: bool = false) -> void:
	var l := Label.new()
	l.text = text
	l.use_parent_material = true
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = false
	_apply_credit_style(l, size, bold, color, false, italic)
	## Dış çizgi, etiketin kutusunun dışında kalmasın.
	l.custom_minimum_size.y = float(size) + 10.0
	_box.add_child(l)


func _apply_credit_style(lbl: Label, size: int, bold: bool, color: Color, title: bool, italic: bool) -> void:
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var ut := _autoload("UiTheme")
	if ut != null and ut.has_method("apply_cinematic_outlined"):
		ut.call("apply_cinematic_outlined", lbl, size, bold, color, title, italic)
		return
	var shadow_col := FALLBACK_VOID
	var path := FONT_TITLE_PATH if title else (FONT_BOLD_PATH if bold else (FONT_ITALIC_PATH if italic else FONT_REG_PATH))
	var font := load(path) as Font if ResourceLoader.exists(path) else (load(FONT_REG_PATH) as Font if ResourceLoader.exists(FONT_REG_PATH) else null)
	if font is FontFile:
		var ff := font as FontFile
		ff.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
		ff.hinting = TextServer.HINTING_LIGHT
	if font != null:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(shadow_col, 0.84))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_shadow_color", Color(shadow_col, 0.56))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.add_theme_constant_override("shadow_outline_size", 8)


## Metni baştan alttan üste kaydırır. seconds: toplam kayma süresi.
func play(seconds: float, lead_in: float = 0.8) -> void:
	stop()
	scroll_vertical = 0
	_sync_edges.call_deferred()
	_tween = create_tween().set_speed_scale(_speed)
	_tween.tween_interval(lead_in)
	_tween.tween_method(func(v: float):
		var bar := get_v_scroll_bar()
		scroll_vertical = int(v * maxf(0.0, bar.max_value - bar.page)), 0.0, 1.0, seconds)
	_tween.tween_callback(func(): finished.emit())


func stop() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null


## Kaymayı hızlandırır ya da normale döndürür; kaldığı yerden sürer.
func set_speed(scale_by: float) -> void:
	if is_equal_approx(_speed, scale_by):
		return
	_speed = scale_by
	if _tween != null and _tween.is_valid():
		_tween.set_speed_scale(_speed)


func _sync_edges() -> void:
	var rect := get_global_rect()
	var mat := material as ShaderMaterial
	mat.set_shader_parameter(&"top", rect.position.y)
	mat.set_shader_parameter(&"bottom", rect.end.y)
