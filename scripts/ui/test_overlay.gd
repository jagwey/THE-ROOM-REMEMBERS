extends CanvasLayer
## Deneme kipinin ekran katmanı: oyundaki TEST düğmesi, bilgi yazısı ve başlıktaki kip işareti.
## Yalnız kip açıkken vardır (TestMode kurar ve kaldırır).

const BUTTON_SIZE := Vector2(46, 34)
const INFO_SIZE := Vector2(176, 76)
const HIDE_SIZE := Vector2(46, 26)
const HANDLE_SIZE := Vector2(26, 26)
const GAP := 2.0

var button: Button
var hide_button: Button
var handle: Button ## Gizliyken kalan küçük tutamaç; bir dokunuşla geri getirir.
var info: Label
var title_mark: HBoxContainer

var _flash: String = ""
var _flash_until: float = 0.0
var _layout_key: String = ""
var _info_tick: float = 0.0


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	button = _play_button("TestButton", "TEST", BUTTON_SIZE, TestMode.open_panel)
	hide_button = _play_button("TestHide", "Gizle", HIDE_SIZE, TestMode.set_button_hidden.bind(true))
	handle = _play_button("TestHandle", "T", HANDLE_SIZE, TestMode.set_button_hidden.bind(false))
	button.modulate.a = 0.92
	hide_button.modulate.a = 0.8
	handle.modulate.a = 0.4

	info = Label.new()
	info.name = "TestInfo"
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	info.add_theme_constant_override("line_spacing", -2)
	UiTheme.apply_outlined(info, UiTheme.HINT, false, Palette.IVORY)
	add_child(info)

	title_mark = HBoxContainer.new()
	title_mark.name = "TestTitleMark"
	title_mark.add_theme_constant_override("separation", 6)
	var mark := Label.new()
	mark.text = "TEST MODU"
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiTheme.apply_outlined(mark, UiTheme.HINT, true, Palette.CRIMSON_BRIGHT)
	title_mark.add_child(mark)
	for entry: Array in [["Panel", TestMode.open_panel], ["Gizle", TestMode.set_button_hidden.bind(true)], ["Kapat", TestMode.disable]]:
		var b := Button.new()
		b.text = entry[0]
		b.custom_minimum_size = Vector2(64, 34)
		GothicModalPanel.style_button(b, UiTheme.HINT)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(entry[1])
		title_mark.add_child(b)
	add_child(title_mark)
	_refresh(0.0)


func _process(delta: float) -> void:
	_refresh(delta)


func _play_button(id: String, text: String, box_size: Vector2, action: Callable) -> Button:
	var b := Button.new()
	b.name = id
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = box_size
	b.size = box_size
	b.clip_text = true
	UiTheme.apply_label(b, UiTheme.HINT, true)
	## Tema iç boşluğu dar düğmede yazıyı kırpıyor.
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Palette.DARK_RED if state == "pressed" else Palette.DEEP_STONE
		box.border_color = Palette.ROSE_BRONZE
		box.set_border_width_all(1)
		b.add_theme_stylebox_override(state, box)
	b.pressed.connect(action)
	add_child(b)
	return b


## Kısa sonuç satırı (panel kapandıktan sonra bilgi yazısının yerinde görünür).
func flash(text: String) -> void:
	_flash = text
	_flash_until = Time.get_ticks_msec() / 1000.0 + 2.5
	_info_tick = 0.0


func _refresh(delta: float) -> void:
	var in_play := _in_play()
	var in_menu := TestMode.in_menu() and not TestMode.is_panel_open()
	button.visible = in_play and not TestMode.button_hidden
	hide_button.visible = button.visible
	title_mark.visible = in_menu and not TestMode.button_hidden
	handle.visible = TestMode.button_hidden and (in_play or in_menu)
	if in_menu and handle.visible:
		var pad: Vector4 = MobileInputManager.safe_insets(_view())
		handle.position = Vector2(pad.x + 12.0, _view().y - pad.w - HANDLE_SIZE.y - 10.0)
		_layout_key = ""
	if title_mark.visible:
		var ins: Vector4 = MobileInputManager.safe_insets(_view())
		title_mark.position = Vector2(ins.x + 12.0, _view().y - ins.w - title_mark.size.y - (10.0 if MobileInputManager.is_touch_ui() else 34.0))
	var flashing := Time.get_ticks_msec() / 1000.0 < _flash_until
	info.visible = in_play and (TestMode.info_visible or flashing)
	if in_play:
		_place()
	if info.visible:
		_info_tick -= delta
		if _info_tick <= 0.0:
			_info_tick = 0.25
			info.text = _info_text(flashing)


func _in_play() -> bool:
	return UiGate.current_layer() == UiGate.Layer.NONE and not UiGate.is_cutscene() \
			and not DialogueManager.is_open and not DeathManager.is_dying and _hud() != null


func _info_text(flashing: bool) -> String:
	var lines := PackedStringArray()
	if flashing:
		lines.append(_flash)
	if TestMode.info_visible:
		var room := RoomManager.get_active_room_id()
		var player := TestMode._player()
		var pos := player.global_position if player != null else Vector2.ZERO
		lines.append("%d FPS · %s" % [int(Engine.get_frames_per_second()), memory_text()])
		lines.append("%s %s" % [RoomManager.get_room_code(room), room])
		lines.append("x %d  y %d · Lanet %d" % [int(pos.x), int(pos.y), int(CurseManager.curse)])
		lines.append("v%s" % ProjectSettings.get_setting("application/config/version", "?"))
	return "\n".join(lines)


## Yayın derlemesinde motorun statik bellek sayacı 0 döner; önce sürecin kendi belleği okunur.
static func memory_text() -> String:
	var f := FileAccess.open("/proc/self/statm", FileAccess.READ)
	if f != null:
		var parts := f.get_buffer(64).get_string_from_ascii().split(" ")
		if parts.size() > 1 and parts[1].is_valid_int():
			return "%d MB" % int(parts[1].to_int() * 4096.0 / 1048576.0)
	var bytes := OS.get_static_memory_usage()
	if bytes > 0:
		return "%d MB" % int(bytes / 1048576.0)
	return "%d MB doku" % int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0)


# --- Yerleşim -------------------------------------------------------------------

func _view() -> Vector2:
	return get_viewport().get_visible_rect().size


func _hud() -> CanvasLayer:
	return get_tree().get_first_node_in_group("hud") as CanvasLayer


## HUD'un kapladığı ve metin geldikçe kaplayabileceği dikdörtgenler.
func hud_rects(hud: CanvasLayer) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var nodes: Array = [hud.btn_attack, hud.btn_dash, hud.btn_interact, hud.btn_jump, hud.btn_skill,
		hud.joystick_base, hud.hearts_row, hud.btn_journal, hud.hint_label, hud._soul_label,
		hud._context_hint, hud._header_label, hud._medallion, hud._objective, hud._helper_label,
		hud._trial_strip, hud._toast_label, hud._chooser, hud._hint_chip]
	nodes.append_array(hud._arrows)
	for node: Variant in nodes:
		if not is_instance_valid(node):
			continue
		var c := node as Control
		if c != null and c.is_inside_tree() and c.size.x > 0.0:
			out.append(c.get_global_rect().grow(GAP))
	if is_instance_valid(hud._hint_chip):
		out.append(hud.hint_chip_hit_rect())
	return out


func _place() -> void:
	var hud := _hud()
	var rects := hud_rects(hud)
	var safe: Rect2 = hud.safe_area.get_global_rect()
	var key := "%s|%s|%s" % [safe, rects, info.visible]
	if key == _layout_key:
		return
	_layout_key = key
	## Gizle önce TEST'in altına, orada boş yer yoksa yanına konur.
	var hide_offset := Vector2(0.0, BUTTON_SIZE.y + GAP)
	var block := Vector2(BUTTON_SIZE.x, BUTTON_SIZE.y + GAP + HIDE_SIZE.y)
	var spot := _find_spot(block, safe, rects, button.position)
	if not _is_free(Rect2(spot, block), safe, rects):
		hide_offset = Vector2(BUTTON_SIZE.x + GAP, 0.0)
		block = Vector2(BUTTON_SIZE.x + GAP + HIDE_SIZE.x, maxf(BUTTON_SIZE.y, HIDE_SIZE.y))
		spot = _find_spot(block, safe, rects, button.position)
	button.size = BUTTON_SIZE
	button.position = spot
	hide_button.position = spot + hide_offset
	handle.position = spot + Vector2(BUTTON_SIZE.x - HANDLE_SIZE.x, 0.0)
	rects.append(Rect2(button.position, block).grow(GAP))
	info.size = INFO_SIZE
	info.position = _find_spot(INFO_SIZE, safe, rects, info.position)
	var on_left := info.position.x + INFO_SIZE.x * 0.5 < _view().x * 0.5
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if on_left else HORIZONTAL_ALIGNMENT_RIGHT


## Yeri hâlâ boşsa kıpırdamaz; değilse sağ kenar, sol kenar, sonra bütün ekran taranır.
func _find_spot(size: Vector2, safe: Rect2, rects: Array[Rect2], current: Vector2) -> Vector2:
	if current != Vector2.ZERO and _is_free(Rect2(current, size), safe, rects):
		return current
	var right := safe.end.x - size.x - 6.0
	var left := safe.position.x + 6.0
	var columns: Array[float] = [right, left]
	var x := right - 8.0
	while x > left:
		columns.append(x)
		x -= 8.0
	for column in columns:
		var y := safe.position.y + 44.0
		while y <= safe.end.y - size.y - 4.0:
			if _is_free(Rect2(column, y, size.x, size.y), safe, rects):
				return Vector2(column, y)
			y += 4.0
	return Vector2(right, safe.position.y + 44.0)


func _is_free(r: Rect2, safe: Rect2, rects: Array[Rect2]) -> bool:
	if not safe.encloses(r):
		return false
	for other in rects:
		if other.intersects(r):
			return false
	return true


# --- Dokunuş ----------------------------------------------------------------------

func owns_touch(event: InputEvent) -> bool:
	if TestMode.is_panel_open():
		return true
	if not event.is_pressed() or not (event is InputEventScreenTouch or event is InputEventMouseButton):
		return false
	var pos: Vector2 = event.get("position")
	for b: Button in [button, hide_button, handle]:
		if b.visible and b.get_global_rect().has_point(pos):
			return true
	if title_mark != null and title_mark.visible and title_mark.get_global_rect().has_point(pos):
		return true
	return false
