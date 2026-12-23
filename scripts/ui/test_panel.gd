extends GothicModalPanel
## Deneme paneli: solda bölümler, sağda seçili bölümün düğmeleri. Mantık TestMode'da.

const TouchScroll := preload("res://scripts/ui/touch_settings_scroll.gd")
const PANEL_SIZE := Vector2(624, 350)
const ROW_H := 36.0
const NAV_W := 112.0
const NAV_ROW_H := 32.0
const SECTIONS: Dictionary = {
	&"room": "Oda",
	&"player": "Oyuncu",
	&"curse": "Lanet",
	&"ability": "Yetenek",
	&"puzzle": "Bulmaca",
	&"clip": "Ara sahne",
	&"info": "Bilgi",
	&"save": "Kayıt",
}

## Panel yeniden açıldığında son bölümden sürer.
static var last_section: StringName = &"room"

var section: StringName = &"room"
var content: VBoxContainer
var content_scroll: ScrollContainer
var nav_buttons: Dictionary = {}
var close_button: Button

var _on_title: bool = false


func _ready() -> void:
	add_to_group("page_puzzle") ## Android geri tuşu bu grup üzerinden kapatır.
	_on_title = TestMode.is_title_open()
	var view := get_viewport_rect().size
	var ins: Vector4 = MobileInputManager.safe_insets(view)
	var room := Vector2(view.x - ins.x - ins.z - 8.0, view.y - ins.y - ins.w - 6.0)
	setup("", PANEL_SIZE.min(room), 0.82)
	on_close = TestMode.close_panel
	title_label.hide()
	_build_header()
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var nav := _scroll_column(row)
	(nav.get_parent() as Control).custom_minimum_size.x = NAV_W
	(nav.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	nav.add_theme_constant_override("separation", 2)
	for id: StringName in SECTIONS:
		var b := _button(SECTIONS[id], show_section.bind(id), nav)
		b.toggle_mode = true
		b.custom_minimum_size.y = NAV_ROW_H
		nav_buttons[id] = b
	content = _scroll_column(row)
	content_scroll = content.get_parent()
	show_section(last_section)


func close_puzzle() -> void:
	TestMode.close_panel()


func _build_header() -> void:
	var row := HBoxContainer.new()
	body.add_child(row)
	var name_label := Label.new()
	name_label.text = "TEST PANELİ"
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.apply_outlined(name_label, UiTheme.BODY, true, Palette.CRIMSON_BRIGHT)
	row.add_child(name_label)
	close_button = _button("Kapat", TestMode.close_panel, row)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	close_button.custom_minimum_size.x = 84.0


func _scroll_column(parent: Control) -> VBoxContainer:
	var scroll: ScrollContainer = TouchScroll.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 6)
	scroll.add_child(col)
	return col


func _button(text: String, action: Callable, parent: Control) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = ROW_H
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	GothicModalPanel.style_button(b, UiTheme.HINT)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	content.add_child(row)
	return row


func _note(text: String, color: Color = Palette.PALE_LILAC) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_outlined(l, UiTheme.HINT, false, color)
	content.add_child(l)


## Aç/kapa düğmesi: basınca değeri çevirir ve bölümü tazeler.
func _toggle(text: String, on: bool, apply: Callable, parent: Control = null) -> Button:
	var b := _button("%s: %s" % [text, "AÇIK" if on else "KAPALI"], func() -> void:
		apply.call(not on)
		_refresh_section(), parent if parent != null else content)
	_mark(b, on)
	return b


func _mark(b: Button, on: bool) -> void:
	if on:
		for state in ["font_color", "font_hover_color", "font_focus_color"]:
			b.add_theme_color_override(state, Palette.SOLVED_SAGE)


## Dünyayı değiştiren eylem: panel kapanır, gerekiyorsa deneme kaydı açılır, sonra çalışır.
func _play(action: Callable, message: String = "") -> void:
	TestMode.run_in_play(action, message)


## Değeri panel açıkken değiştirir; başlıktaysa önce oyuna girer.
func _value(action: Callable) -> void:
	if _on_title:
		_play(action)
		return
	action.call()
	_refresh_section()


func show_section(id: StringName) -> void:
	section = id
	last_section = id
	for key: StringName in nav_buttons:
		(nav_buttons[key] as Button).set_pressed_no_signal(key == id)
	content_scroll.scroll_vertical = 0
	_refresh_section()


func _refresh_section() -> void:
	for c in content.get_children():
		content.remove_child(c)
		c.queue_free()
	call("_section_" + String(section))


func _room_label(room: StringName) -> String:
	return RoomManager.get_room_number_and_title(room).trim_prefix("ODA ")


func _title_note() -> void:
	if _on_title:
		_note("Başlıktasın: bu düğmeler önce deneme kaydını açar.", Palette.ATTENTION)


func _section_room() -> void:
	_title_note()
	var step := _row()
	_button("Önceki oda", _play.bind(TestMode.step_room.bind(-1)), step)
	_button("Sonraki oda", _play.bind(TestMode.step_room.bind(1)), step)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	content.add_child(grid)
	var here := RoomManager.get_active_room_id()
	for id in TestMode.active_rooms():
		var b := _button(_room_label(StringName(id)), _play.bind(TestMode.travel.bind(StringName(id))), grid)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.set_meta("room", id)
		_mark(b, not _on_title and StringName(id) == here)


func _section_player() -> void:
	_toggle("Ölümsüzlük", TestMode.godmode, func(on: bool) -> void: TestMode.godmode = on)
	_toggle("Uçma ve duvardan geçme", TestMode.noclip, TestMode.set_noclip)
	_note("Uçarken Zıpla yukarı, Atıl aşağı götürür. Çubuk yatay yöndür.")
	var speeds := _row()
	for v in TestMode.SPEEDS:
		var b := _button("Hız %sx" % String.num(v), func() -> void:
			TestMode.set_speed(v)
			_refresh_section(), speeds)
		_mark(b, is_equal_approx(TestMode.speed, v))
	_title_note()
	var row := _row()
	_button("Canı doldur (%d/%d)" % [GameState.hearts, GameState.max_hearts], _value.bind(TestMode.refill_hearts), row)
	_button("Şimdi öl", _play.bind(TestMode.die_now), row)


func _section_curse() -> void:
	_title_note()
	_note("Lanet şu an %d." % int(CurseManager.curse))
	var row := _row()
	for v in [0, 25, 50, 75, 90]:
		var b := _button(str(v), _value.bind(TestMode.set_curse_value.bind(float(v))), row)
		_mark(b, int(CurseManager.curse) == v)
	_toggle("Laneti dondur", TestMode.curse_freeze, TestMode.set_curse_freeze)
	_note("Dondurunca lanet kendiliğinden artmaz ve azalmaz. Üstteki düğmeler yine çalışır.")


func _section_ability() -> void:
	_title_note()
	for id: String in TestMode.ABILITIES:
		var on := TestMode.has_ability(id)
		var b := _button("%s: %s" % [TestMode.ABILITIES[id], "AÇIK" if on else "KAPALI"], _value.bind(TestMode.set_ability.bind(id, not on)), content)
		_mark(b, on)
	_button("Hepsini aç", _value.bind(TestMode.unlock_all_abilities), content)


func _section_puzzle() -> void:
	_title_note()
	if not _on_title:
		var room := RoomManager.get_active_room_id()
		var ids := TestMode.room_puzzle_ids(room)
		var done := ids.filter(func(id: StringName) -> bool: return PuzzleManager.is_solved(id)).size()
		_note("%s: %d bulmacadan %d çözülü." % [_room_label(room), ids.size(), done])
	_button("Bu odanın bulmacalarını çöz", _play.bind(TestMode.solve_room_and_flash), content)
	_button("Bu odayı baştan kur", _play.bind(TestMode.reset_room, "Oda baştan kuruldu"), content)


func _section_clip() -> void:
	_title_note()
	for id: String in TestMode.CLIPS:
		_button(TestMode.CLIPS[id], _play.bind(TestMode.play_clip.bind(id)), content).set_meta("clip", id)
	_button("Finalin hemen öncesine git", _play.bind(TestMode.jump_to_final, "Kristale dokununca final başlar"), content)


func _section_info() -> void:
	_toggle("Bilgi yazısı", TestMode.info_visible, TestMode.set_info_visible)
	_note("Oyunda kare hızı, RAM, oda, konum, lanet ve sürümü gösterir.")
	_toggle("TEST düğmesini gizle", TestMode.button_hidden, TestMode.set_button_hidden)
	_note("Gizliyken köşede küçük bir T kalır. Ona dokununca düğme geri gelir.")


func _section_save() -> void:
	if TestMode.copy_failed:
		_note("Gerçek kayıt kopyalanamadı. Deneme kaydı şu an boş, yeniden dene.", Palette.ATTENTION)
	_note("Deneme kaydı ayrı durur. Gerçek kaydına hiçbir şey yazılmaz.")
	_button("Gerçek kayıttan yeniden kopyala", TestMode.rebuild_test_save.bind(true), content)
	_button("Deneme kaydını sıfırla", TestMode.rebuild_test_save.bind(false), content)
	_button("Test modunu kapat", TestMode.disable, content)
	_note("Kapatınca deneme kaydı silinir ve başlığa gerçek kaydınla dönersin.")
