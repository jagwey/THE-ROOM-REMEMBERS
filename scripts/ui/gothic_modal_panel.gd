class_name GothicModalPanel
extends Control
## Yeniden kullanılabilir gotik modal: karartma + NinePatch çerçeve + başlık + içerik kutusu.
const FRAME := preload("res://assets/ui/modal_frame_9slice.png")

var dim: ColorRect
var frame: NinePatchRect
var title_label: Label
## İçerik bu kutuya eklenir (title sonrası).
var body: VBoxContainer

## Esc / geri ile kapanınca çağrılır (UiGate kilidini bırakmak için).
var on_close: Callable = Callable()

var _inner: PanelContainer
var _panel_size := Vector2.ZERO


func setup(title: String, panel_size: Vector2, dim_alpha: float = 0.78) -> GothicModalPanel:
	_panel_size = panel_size
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	dim = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(Palette.VOID, dim_alpha)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	frame = NinePatchRect.new()
	frame.name = "Frame"
	frame.texture = FRAME
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		frame.set_patch_margin(side, 20)
	frame.set_anchors_preset(Control.PRESET_CENTER)
	frame.offset_left = -panel_size.x * 0.5
	frame.offset_right = panel_size.x * 0.5
	frame.offset_top = -panel_size.y * 0.5
	frame.offset_bottom = panel_size.y * 0.5
	frame.grow_horizontal = Control.GROW_DIRECTION_BOTH
	frame.grow_vertical = Control.GROW_DIRECTION_BOTH
	frame.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(frame)

	_inner = PanelContainer.new()
	_inner.name = "Inner"
	_inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inner.offset_left = 15
	_inner.offset_right = -15
	_inner.offset_top = 15
	_inner.offset_bottom = -15
	frame.add_child(_inner)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	_inner.add_child(col)
	title_label = Label.new()
	title_label.name = "Title"
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_outlined(title_label, UiTheme.SPEAKER, true)
	UiTheme.track(title_label, UiTheme.SPEAKER)
	col.add_child(title_label)
	body = VBoxContainer.new()
	body.name = "Body"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	col.add_child(body)
	_fit_safe()
	return self


func _notification(what: int) -> void:
	if what in [NOTIFICATION_READY, NOTIFICATION_RESIZED, NOTIFICATION_VISIBILITY_CHANGED]:
		_fit_safe()


func _fit_safe() -> void:
	if frame != null and frame.is_inside_tree() and size.x > 0.0 and size.y > 0.0:
		MobileInputManager.fit_to_safe(frame, _panel_size, get_global_rect())


func set_title(text: String) -> void:
	if title_label:
		title_label.text = text


func add_label(text: String, size: int = UiTheme.HINT, wrap: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_outlined(l, size, false, Palette.PALE_LILAC)
	UiTheme.track(l, size)
	body.add_child(l)
	return l


func add_button(text: String, on_pressed: Callable, parent: Control = null) -> Button:
	var b := Button.new()
	b.text = text
	style_button(b)
	UiTheme.track(b, UiTheme.BODY)
	b.pressed.connect(on_pressed)
	(parent if parent != null else body).add_child(b)
	return b


static func style_button(b: Button, font_size: int = UiTheme.BODY) -> void:
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 30.0)
	b.focus_mode = Control.FOCUS_ALL
	UiTheme.apply_label(b, font_size, false)


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_BACK):
		if on_close.is_valid():
			on_close.call()
		else:
			hide()
		get_viewport().set_input_as_handled()
