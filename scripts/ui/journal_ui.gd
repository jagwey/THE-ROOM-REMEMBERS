extends CanvasLayer
## İki sayfa günlük: sol liste, sağ ayrıntı. Tree pause YOK — UiGate ile oynanış durur.

signal closed

const NookRecordScript := preload("res://scripts/world/nook_record.gd")
const EchoTrialScript := preload("res://scripts/world/echo_trial.gd")
const MemoryShrineScript := preload("res://scripts/world/memory_shrine.gd")
@onready var book_art: TextureRect = $BookRoot/BookArt
@onready var tab_gunluk: Button = $BookRoot/Tabs/Gunluk
@onready var tab_notlar: Button = $BookRoot/Tabs/Notlar
@onready var tab_izler: Button = $BookRoot/Tabs/Izler
@onready var tab_harita: Button = $BookRoot/Tabs/Harita
@onready var tab_menu: Button = $BookRoot/Tabs/Menu
@onready var left_page: Control = $BookRoot/LeftPage
@onready var right_page: Control = $BookRoot/RightPage
@onready var map_view: JournalMap = $BookRoot/MapView
@onready var list_title: Label = $BookRoot/LeftPage/ListTitle
@onready var entry_list: VBoxContainer = $BookRoot/LeftPage/Scroll/EntryList
@onready var detail_title: Label = $BookRoot/RightPage/DetailTitle
@onready var scroll: ScrollContainer = $BookRoot/RightPage/Scroll
@onready var detail_body: RichTextLabel = $BookRoot/RightPage/Scroll/DetailBody
@onready var empty_label: Label = $BookRoot/RightPage/EmptyLabel
@onready var btn_close: Button = $BookRoot/Tabs/Close

var _section: String = "gunluk"
var _reading_section: String = "gunluk"
var _menu_content: Control
var _entries: Array = []
var _selected_index: int = -1
## İzler sekmesinde listenin başındaki sayaç satırı (düğme değil) -> düğme indeksleri bu kadar kayar.
var _list_offset: int = 0

## Ceset dönüşümü iz türlerinin Türkçe adları; bilinmeyen tür "İz".
const TRACE_KIND_TR := {"flower": "Çiçek İzi", "silhouette": "Silüet İzi", "stain": "Leke İzi"}
## AN3-012: BookRoot 482x320 = atlasın 2.5 katı (193x128 oranı korunur, 360 taban yüksekliğe sığar).
const JOURNAL_ATLAS := Rect2(63, 2, 193, 128)
const INK := Color(0.239, 0.071, 0.125)
const INK_SOFT := Color(0.36, 0.17, 0.22)


func _ready() -> void:
	add_to_group("journal_ui")
	visible = false
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/panels/journal.png")
	atlas.region = JOURNAL_ATLAS
	book_art.texture = atlas
	book_art.stretch_mode = TextureRect.STRETCH_SCALE
	book_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Parşömen üstü koyu bordo mürekkep (yüksek kontrast).
	list_title.add_theme_color_override("font_color", INK)
	detail_title.add_theme_color_override("font_color", INK)
	detail_body.add_theme_color_override("default_color", INK)
	detail_body.add_theme_constant_override("line_separation", 4)
	empty_label.add_theme_color_override("font_color", INK_SOFT)
	UiTheme.apply_label(list_title, UiTheme.SPEAKER, true)
	UiTheme.apply_label(detail_title, UiTheme.HINT, true)
	detail_title.max_lines_visible = 2
	detail_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UiTheme.apply_label(detail_body, UiTheme.BODY, false)
	detail_body.add_theme_constant_override("line_separation", 4)
	detail_body.add_theme_color_override("default_color", INK)
	UiTheme.apply_label(empty_label, UiTheme.BODY, false)
	for tab in [tab_gunluk, tab_notlar, tab_izler, tab_harita, tab_menu, btn_close]:
		if tab:
			GothicModalPanel.style_button(tab, UiTheme.HINT)
			tab.custom_minimum_size.y = 28.0
	for tab in [tab_gunluk, tab_notlar, tab_izler, tab_harita, tab_menu]:
		var on := StyleBoxFlat.new()
		on.bg_color = Palette.DARK_RED
		on.border_color = Palette.IVORY
		on.set_border_width_all(2)
		tab.add_theme_stylebox_override("disabled", on)
		tab.add_theme_color_override("font_disabled_color", Palette.IVORY)
	map_view.visible = false
	tab_menu.hide()
	tab_gunluk.pressed.connect(func(): _show_section("gunluk"))
	tab_notlar.pressed.connect(func(): _show_section("notlar"))
	tab_izler.pressed.connect(func(): _show_section("izler"))
	tab_harita.pressed.connect(func(): _show_section("harita"))
	tab_menu.pressed.connect(show_menu_page)
	btn_close.pressed.connect(close_journal)
	map_view.travel_requested.connect(_on_travel_requested)
	EchoManager.journal_updated.connect(func(): if visible and not is_menu_page(): _show_section(_section))
	set_process_unhandled_input(true)


func _unhandled_input(event: InputEvent) -> void:
	var menu := get_tree().get_first_node_in_group("session_menu")
	if menu and menu.is_overlay_open():
		return
	if event.is_action_pressed("journal"):
		toggle_journal()
		get_viewport().set_input_as_handled()
		return
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		if is_menu_page() and menu:
			menu.handle_back()
		else:
			close_journal()
		get_viewport().set_input_as_handled()


## Günlük yalnız serbest oyunda (NONE) açılır; hikâye/diyalog, mühür, ölüm ve sinematikte açılmaz.
static func can_open_in_layer(layer: int) -> bool:
	return layer == UiGate.Layer.NONE or layer == UiGate.Layer.JOURNAL


func mount_menu(content: Control) -> void:
	_menu_content = content
	tab_menu.show()
	content.hide()
	$BookRoot.add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func is_menu_page() -> bool:
	return visible and _section == "menu"


func show_menu_page() -> void:
	if _menu_content == null or not can_open_in_layer(UiGate.current_layer()):
		return
	_open_page("menu")


func open_journal() -> void:
	if can_open_in_layer(UiGate.current_layer()):
		_open_page(_reading_section)


func _open_page(section: String) -> void:
	GameState.player_progress_knowledge["journal_unlocked"] = true
	show()
	UiGate.set_journal(true)
	_show_section(section)
	btn_close.grab_focus()


func close_journal() -> void:
	if not visible:
		return
	visible = false
	UiGate.set_journal(false)
	MobileInputManager.clear_held_inputs()
	closed.emit()


## Harita sekmesinden hızlı seyahat: günlüğü kapat, sonra kararma ile odaya geç.
func _on_travel_requested(room_id: StringName) -> void:
	if RoomManager.fast_travel_block_reason(room_id) != "":
		return
	close_journal()
	RoomManager.fast_travel(room_id)


func toggle_journal() -> void:
	if visible:
		close_journal()
	else:
		open_journal()


func _show_section(section: String) -> void:
	_section = section
	var is_menu := section == "menu"
	if _menu_content:
		_menu_content.visible = is_menu
	if is_menu:
		_highlight_tabs()
		map_view.hide()
		left_page.hide()
		right_page.hide()
		return
	_reading_section = section
	if section != "harita":
		GameState.journal_mark_seen(section) ## sekme açıldı: "yeni" rozeti söner
	_highlight_tabs()
	var is_map := section == "harita"
	map_view.visible = is_map
	left_page.visible = not is_map
	right_page.visible = not is_map
	if is_map:
		map_view.refresh()
		return
	var label := "Günlük"
	match section:
		"notlar":
			label = "Notlar"
		"izler":
			label = "İzler"
		_:
			label = "Günlük"
	list_title.text = label
	list_title.add_theme_font_size_override("font_size", UiTheme.SPEAKER)
	_entries = EchoManager.get_notes_for_section(section)
	if section == "gunluk":
		var hint: Dictionary = PuzzleManager.journal_hint_for_active_room()
		if not hint.is_empty():
			_entries = _entries.duplicate()
			_entries.push_front(hint)
	if section == "izler":
		_entries = _entries.duplicate()
		_append_world_traces(_entries)
	_rebuild_list()
	if section == "izler":
		_add_stats_row()
	if _entries.is_empty():
		detail_title.text = ""
		detail_body.text = ""
		empty_label.visible = true
		empty_label.text = "Sayfa boş.\nHenüz bir yankı yok."
		return
	empty_label.visible = false
	_on_entry_selected(0)


## Girdiler sarmalı (autowrap) düğmeler: uzun başlıklar kesilmez, liste kaydırılır.
func _rebuild_list() -> void:
	_list_offset = 0
	for c in entry_list.get_children():
		entry_list.remove_child(c)
		c.queue_free()
	for i in _entries.size():
		var n: Variant = _entries[i]
		if not (n is Dictionary):
			continue
		var b := Button.new()
		b.text = String(n.get("title", "Kayıt"))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.clip_text = false
		b.custom_minimum_size = Vector2(148, 26)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_ALL
		UiTheme.apply_label(b, UiTheme.BODY, false)
		for col in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(col, INK)
		b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		b.add_theme_stylebox_override("hover", _entry_box(0.10))
		b.add_theme_stylebox_override("pressed", _entry_box(0.28))
		b.add_theme_stylebox_override("focus", _entry_box(0.16))
		b.pressed.connect(_on_entry_selected.bind(i))
		entry_list.add_child(b)


## İzler sayaçları: başlığa sığmadığı için listenin ilk satırında, sarılan küçük etiket olarak.
func _add_stats_row() -> void:
	var l := Label.new()
	l.text = "Kayıtlar %d/%d · Sınavlar %d/%d · Anılar %d/%d" % [NookRecordScript.count(), NookRecordScript.TOTAL, EchoTrialScript.count(), EchoTrialScript.TOTAL, MemoryShrineScript.count(), MemoryShrineScript.TOTAL]
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(148, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_color_override("font_color", INK_SOFT)
	UiTheme.apply_label(l, UiTheme.HINT, false)
	entry_list.add_child(l)
	entry_list.move_child(l, 0)
	_list_offset = 1


func _on_entry_selected(index: int) -> void:
	if index < 0 or index >= _entries.size():
		return
	var n: Variant = _entries[index]
	if not (n is Dictionary):
		return
	_selected_index = index
	for i in entry_list.get_child_count():
		var b := entry_list.get_child(i) as Button
		if b:
			b.add_theme_stylebox_override("normal", _entry_box(0.22) if i - _list_offset == index else StyleBoxEmpty.new())
	var raw_title := String(n.get("title", ""))
	var raw_body := String(n.get("body", ""))
	if not GameState.is_shilda_named():
		raw_body = raw_body.replace("Shilda'yı", "gölgeyi") \
			.replace("Shilda'nın", "gölgenin") \
			.replace("Shilda'ya", "gölgeye") \
			.replace("Shilda ile", "gölge ile") \
			.replace("Shilda", "Gölge")
		raw_title = raw_title.replace("Shilda", "Gölge")
	detail_title.text = raw_title
	detail_body.text = raw_body
	detail_body.scroll_to_line(0)


func _tab_base_text(id: String) -> String:
	match id:
		"notlar":
			return "Notlar"
		"izler":
			return "İzler"
	return "Günlük"


func _highlight_tabs() -> void:
	for pair in [[tab_gunluk, "gunluk"], [tab_notlar, "notlar"], [tab_izler, "izler"], [tab_harita, "harita"], [tab_menu, "menu"]]:
		var btn: Button = pair[0]
		var id: String = pair[1]
		if id not in ["harita", "menu"]:
			btn.text = _tab_base_text(id) + (" •" if id != _section and GameState.journal_unseen(id) > 0 else "")
		if id == _section:
			btn.modulate = Color.WHITE
			btn.disabled = true
		else:
			btn.modulate = Color(1, 1, 1, 1)
			btn.disabled = false


func _append_world_traces(notes: Array) -> void:
	var flags: Dictionary = GameState.world_memory_state.get("flags", {})
	if bool(flags.get("awakening_trap_sprung", false)):
		notes.append({"title": "Yarık", "body": "Zemin yalan söyledi. Oda bunu hatırlıyor."})
	if bool(flags.get("awakening_door_opened", false)):
		notes.append({"title": "Ağırlık", "body": "Bir beden plakaya yetti. Yol açıldı."})
	if bool(flags.get("awakening_crystal_cracked", false)):
		notes.append({"title": "314", "body": "Mühür, hatırladığım sayıyla açıldı."})
	for t in GameState.world_memory_state.get("traces", []):
		if t is Dictionary:
			notes.append({
				"title": String(TRACE_KIND_TR.get(String(t.get("kind", "")), "İz")),
				"body": "Fazla cesetten kalan iz. Oda unutmaz.",
			})
	## Parçalanmış Ruhlar: oda başına durum (toplam + oda satırları).
	if SoulManager.collected_count() > 0 or SoulManager.total_count() > 0:
		notes.append({
			"title": "Parçalanmış Ruhlar %d/%d" % [SoulManager.collected_count(), SoulManager.total_count()],
			"body": "\n".join(SoulManager.journal_lines()),
		})


func _entry_box(alpha: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.45, 0.12, 0.2, alpha)
	sb.border_color = Color(INK, 0.8)
	sb.set_border_width_all(1)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb
