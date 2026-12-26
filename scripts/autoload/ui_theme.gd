extends Node
## Yazı boyutu ayarı değişti; kutusunu elle ölçen etiketler (kapı, sunak) bunu dinler.
signal font_scale_changed

## Pixeloid Sans — OFL piksel UI fontu; TR glifleri (ğüşıöç) doğrulandı.
## Hiyerarşi (base px, 640x360; canvas_items yerel çözünürlükte çizer):
## hint 14 · body 16 · speaker 19 · title 24
const HINT := 14
const BODY := 16
const SPEAKER := 19
const TITLE := 24
const OUTLINE := 3
## `track` ile izlenen etiketin ayar öncesi taban boyutu.
const BASE_META := &"base_font_size"

const FONT_REG := "res://assets/fonts/PixeloidSans.ttf"
const FONT_BOLD := "res://assets/fonts/PixeloidSans-Bold.ttf"

## Spectral — OFL sinematik/jenerik serif font ailesi; tam TR glifleri ve düz rakamlar (1927, 03:14).
const FONT_CINEMATIC_REG := "res://assets/fonts/Spectral-Medium.ttf"
const FONT_CINEMATIC_BOLD := "res://assets/fonts/Spectral-SemiBold.ttf"
const FONT_CINEMATIC_TITLE := "res://assets/fonts/Spectral-Bold.ttf"
const FONT_CINEMATIC_ITALIC := "res://assets/fonts/Spectral-Italic.ttf"
const CINEMATIC_OUTLINE := 3
const CINEMATIC_SHADOW := Color("#09060a")

var font_regular: Font
var font_bold: Font
var font_cinematic: Font
var font_cinematic_bold: Font
var font_cinematic_title: Font
var font_cinematic_italic: Font


func _ready() -> void:
	font_regular = _load_pixel_font(FONT_REG)
	font_bold = _load_pixel_font(FONT_BOLD)
	font_cinematic = _load_cinematic_font(FONT_CINEMATIC_REG)
	font_cinematic_bold = _load_cinematic_font(FONT_CINEMATIC_BOLD)
	font_cinematic_title = _load_cinematic_font(FONT_CINEMATIC_TITLE)
	font_cinematic_italic = _load_cinematic_font(FONT_CINEMATIC_ITALIC)
	if font_regular == null:
		push_warning("UiTheme: PixeloidSans yüklenemedi")
		return
	var theme := ThemeDB.get_project_theme()
	if theme == null:
		# Proje teması yoksa kök temayı oluştur.
		theme = Theme.new()
		theme.default_font = font_regular
		theme.default_font_size = BODY
		call_deferred("_apply_root_theme", theme)
	else:
		theme.default_font = font_regular
		theme.default_font_size = BODY
	_apply_type(theme, "Label", font_regular, BODY)
	_apply_type(theme, "Button", font_regular, HINT)
	if font_bold:
		theme.set_font("bold_font", "RichTextLabel", font_bold)
		theme.set_font("bold_italics_font", "RichTextLabel", font_bold)
	theme.set_font("normal_font", "RichTextLabel", font_regular)
	theme.set_font("italics_font", "RichTextLabel", font_regular)
	theme.set_font("mono_font", "RichTextLabel", font_regular)


func _apply_root_theme(theme: Theme) -> void:
	var tree := get_tree()
	if tree and tree.root:
		tree.root.theme = theme


func _load_pixel_font(path: String) -> Font:
	var f := load(path) as Font
	if f is FontFile:
		var ff := f as FontFile
		ff.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		ff.hinting = TextServer.HINTING_NONE
		ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	return f


func _load_cinematic_font(path: String) -> Font:
	if not ResourceLoader.exists(path):
		return null
	var f := load(path) as Font
	if f is FontFile:
		var ff := f as FontFile
		ff.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
		ff.hinting = TextServer.HINTING_LIGHT
	return f


func _pick_cinematic_font(bold: bool = false, title: bool = false, italic: bool = false) -> Font:
	if title and font_cinematic_title:
		return font_cinematic_title
	if bold and font_cinematic_bold:
		return font_cinematic_bold
	if italic and font_cinematic_italic:
		return font_cinematic_italic
	if font_cinematic:
		return font_cinematic
	return font_bold if bold and font_bold else font_regular


## Sinematik ara sahne ve jenerik için yumuşak anti-aliased serif font uygular (piksel oda UI etkilenmez).
func apply_cinematic_label(label: Control, size: int, bold: bool = false, title: bool = false, italic: bool = false) -> void:
	var f := _pick_cinematic_font(bold, title, italic)
	if f == null or label == null:
		return
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if label is RichTextLabel:
		var rtl := label as RichTextLabel
		var reg := font_cinematic if font_cinematic else font_regular
		var bld := font_cinematic_bold if font_cinematic_bold else (font_bold if font_bold else reg)
		var itl := font_cinematic_italic if font_cinematic_italic else reg
		rtl.add_theme_font_override("normal_font", reg)
		rtl.add_theme_font_override("bold_font", bld)
		rtl.add_theme_font_override("italics_font", itl)
		rtl.add_theme_font_size_override("normal_font_size", size)
		rtl.add_theme_font_size_override("bold_font_size", size)
		rtl.add_theme_font_size_override("italics_font_size", size)
	else:
		label.add_theme_font_override("font", f)
		label.add_theme_font_size_override("font_size", size)


## Boyalı sinematik/jenerik üstünde doğal sinema altyazısı: ince koyu kontur + yumuşak drop-shadow.
func apply_cinematic_outlined(label: Control, size: int, bold: bool = false, color: Color = Palette.IVORY, title: bool = false, italic: bool = false) -> void:
	if label == null:
		return
	apply_cinematic_label(label, size, bold, title, italic)
	var outline_col := Color(CINEMATIC_SHADOW, 0.84)
	var shadow_col := Color(CINEMATIC_SHADOW, 0.56)
	if label is RichTextLabel:
		label.add_theme_color_override("default_color", color)
		label.add_theme_color_override("font_outline_color", outline_col)
		label.add_theme_constant_override("outline_size", CINEMATIC_OUTLINE)
		label.add_theme_color_override("font_shadow_color", shadow_col)
		label.add_theme_constant_override("shadow_offset_x", 0)
		label.add_theme_constant_override("shadow_offset_y", 2)
		label.add_theme_constant_override("shadow_outline_size", 8)
	else:
		label.add_theme_color_override("font_color", color)
		label.add_theme_color_override("font_outline_color", outline_col)
		label.add_theme_constant_override("outline_size", CINEMATIC_OUTLINE)
		label.add_theme_color_override("font_shadow_color", shadow_col)
		label.add_theme_constant_override("shadow_offset_x", 0)
		label.add_theme_constant_override("shadow_offset_y", 2)
		label.add_theme_constant_override("shadow_outline_size", 8)


func _apply_type(theme: Theme, type_name: String, font: Font, size: int) -> void:
	theme.set_font("font", type_name, font)
	theme.set_font_size("font_size", type_name, size)


func apply_label(label: Control, size: int, bold: bool = false) -> void:
	var f: Font = font_bold if bold and font_bold else font_regular
	if f == null or label == null:
		return
	if label is RichTextLabel:
		var rtl := label as RichTextLabel
		rtl.add_theme_font_override("normal_font", font_regular)
		if font_bold:
			rtl.add_theme_font_override("bold_font", font_bold)
		rtl.add_theme_font_size_override("normal_font_size", size)
		rtl.add_theme_font_size_override("bold_font_size", size)
	else:
		label.add_theme_font_override("font", f)
		label.add_theme_font_size_override("font_size", size)


## Koyu zemin üstünde okunur metin: IVORY dolgu + 3px VOID kontur + gölge.
func apply_outlined(label: Control, size: int, bold: bool = false, color: Color = Palette.IVORY) -> void:
	if label == null:
		return
	apply_label(label, size, bold)
	var shadow := Color(Palette.VOID, 0.85)
	if label is RichTextLabel:
		label.add_theme_color_override("default_color", color)
		label.add_theme_color_override("font_outline_color", Palette.VOID)
		label.add_theme_constant_override("outline_size", OUTLINE)
		label.add_theme_color_override("font_shadow_color", shadow)
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 2)
	else:
		label.add_theme_color_override("font_color", color)
		label.add_theme_color_override("font_outline_color", Palette.VOID)
		label.add_theme_constant_override("outline_size", OUTLINE)
		label.add_theme_color_override("font_shadow_color", shadow)
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 2)


## Etiketi "Yazı boyutu" ayarına bağlar: `size` taban boyuttur, ayar değişince `rescale` yeniden uygular.
## apply_label / apply_outlined'dan sonra çağrılır. `cap`: dar kutuda (kitap sayfası) büyüyebileceği en fazla boyut; 0 = sınırsız.
func track(label: Control, size: int, cap: int = 0) -> void:
	if label == null:
		return
	label.set_meta(BASE_META, Vector2i(size, cap))
	_apply_tracked(label)


## Yeri ve kutusu sabit yazılmış dünya etiketi: büyük yazıda ortası ve altı yerinde kalır, yukarı büyür.
func track_world(label: Control, size: int) -> void:
	if label == null:
		return
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	track(label, size)


## Yazı boyutu ayarı değişince `root` altındaki izlenen bütün etiketleri yeniden ölçekler.
func rescale(root: Node) -> void:
	_rescale_tree(root)
	font_scale_changed.emit()


func _apply_tracked(label: Control) -> void:
	var base: Vector2i = label.get_meta(BASE_META)
	var size := scaled(base.x)
	label.add_theme_font_size_override("font_size", mini(size, base.y) if base.y > 0 else size)


func _rescale_tree(node: Node) -> void:
	if node is Control and node.has_meta(BASE_META):
		_apply_tracked(node as Control)
	for child in node.get_children(true):
		_rescale_tree(child)


## V3-003: karanlık odada CanvasModulate, LIGHT_MODE_UNSHADED etiketi de karartır.
## Etiketin self_modulate'ini odanın dark_color tersine çeker (kanal başına ≤ 4).
## Oda grubu (_ready sırası) hazır olsun diye çağıranlar bunu call_deferred ile çağırır.
func compensate_dark_room(item: CanvasItem) -> void:
	if item == null or not is_instance_valid(item) or not item.is_inside_tree():
		return
	var n: Node = item.get_parent()
	while n:
		if n.is_in_group("dark_room") and "dark_color" in n:
			var c: Color = n.get("dark_color")
			item.self_modulate = Color(
				minf(1.0 / maxf(c.r, 0.25), 4.0),
				minf(1.0 / maxf(c.g, 0.25), 4.0),
				minf(1.0 / maxf(c.b, 0.25), 4.0), 1.0)
			return
		n = n.get_parent()
	item.self_modulate = Color.WHITE

func scaled(size: int) -> int:
	return roundi(size * GameSettings.font_scale())


## İki kenar birlikte hareket eder, böylece ortalanmış ve alt kenara bağlı paneller boyut değiştirmez.
func animate_open(panel: Control) -> void:
	var previous := panel.get_meta(&"open_tween") as Tween if panel.has_meta(&"open_tween") else null
	if previous and previous.is_valid():
		previous.custom_step(1.0)
	var tween := panel.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	panel.set_meta(&"open_tween", tween)
	tween.tween_property(panel, "modulate:a", 1.0, 0.12).from(0.0)
	tween.tween_property(panel, "offset_top", panel.offset_top, 0.12).from(panel.offset_top + 4.0)
	tween.tween_property(panel, "offset_bottom", panel.offset_bottom, 0.12).from(panel.offset_bottom + 4.0)
