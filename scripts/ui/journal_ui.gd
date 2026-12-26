extends CanvasLayer
## İki sayfa günlük: sol liste, sağ ayrıntı. Tree pause YOK — UiGate ile oynanış durur.

signal closed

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
var _newest_note_index: int = -1
var _list_offset: int = 0
var _hint_next_btn: Button
var _replay_btn: Button
var _replaying_cutscene: bool = false
var _hint_override_by_room: Dictionary = {}

## İzlenen ara sahnelerin günlükteki sırası (yalnız oyuncunun gerçekten izledikleri listelenir).
const CUTSCENE_CATALOG: Array = [
	["cs01_awakening_rift", "Uyanış Yarığı"],
	["cs02_shilda_garden", "Shilda'nın Bahçesi"],
	["cs03_subject_14", "Denek 14"],
	["cs04_night_1927", "1927 Gecesi"],
	["cs05_memory_book", "Unutulanların Kitabı"],
	["fin02b_shard_pull", "Parçanın Çekilişi"],
	["cs06_new_horizon", "Yeni Ufuk"],
	["cs06_new_horizon_apart", "Yeni Ufuk · Tek Başına"],
]

## Ceset dönüşümü iz türlerinin Türkçe adları; bilinmeyen tür "İz".
const TRACE_KIND_TR := {"flower": "Çiçek İzi", "silhouette": "Silüet İzi", "stain": "Leke İzi"}
const BOOK_SIZE := Vector2(552, 312)
const INK := Palette.DARK_RED
const INK_SOFT := Palette.STONE


func apply_text_size_setting() -> void:
	UiTheme.apply_label(detail_body, UiTheme.scaled(UiTheme.BODY))
	UiTheme.apply_label(empty_label, UiTheme.scaled(UiTheme.BODY))
	for item in entry_list.get_children():
		UiTheme.apply_label(item, UiTheme.scaled(UiTheme.BODY if item is Button else UiTheme.HINT))


func _ready() -> void:
	add_to_group("journal_ui")
	visible = false
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	$Dim.color = Color(Palette.VOID, 0.78)
	book_art.texture = preload("res://assets/ui/journal_book.png")
	# Parşömen üstü koyu bordo mürekkep (yüksek kontrast).
	list_title.add_theme_color_override("font_color", INK)
	detail_title.add_theme_color_override("font_color", INK)
	detail_body.add_theme_color_override("default_color", INK)
	empty_label.add_theme_color_override("font_color", INK_SOFT)
	UiTheme.apply_label(list_title, UiTheme.SPEAKER, true)
	UiTheme.track(list_title, UiTheme.SPEAKER)
	UiTheme.apply_label(detail_title, UiTheme.HINT, true)
	UiTheme.track(detail_title, UiTheme.HINT)
	detail_title.max_lines_visible = 2
	detail_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	apply_text_size_setting()
	for tab in [tab_gunluk, tab_notlar, tab_izler, tab_harita, tab_menu, btn_close]:
		if tab:
			GothicModalPanel.style_button(tab, UiTheme.HINT)
			UiTheme.track(tab, UiTheme.HINT)
			tab.custom_minimum_size.y = 28.0
	for tab in [tab_gunluk, tab_notlar, tab_izler, tab_harita, tab_menu]:
		tab.pressed.connect(func(): AudioManager.play_sfx(&"ui_click", -6.0))
		tab.add_theme_stylebox_override("disabled", tab.get_theme_stylebox("pressed"))
		tab.add_theme_color_override("font_disabled_color", Palette.IVORY)
	map_view.visible = false
	tab_menu.hide()
	## 3 sade sekme: Günlük · Harita · Menü (Notlar ve İzler düğümleri gizli tutulur, silinmez).
	tab_notlar.visible = false
	tab_izler.visible = false
	_hint_next_btn = Button.new()
	_hint_next_btn.name = "NextHintBtn"
	_hint_next_btn.text = "Sonraki İpucu"
	_hint_next_btn.custom_minimum_size = Vector2(0, 28.0)
	_hint_next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GothicModalPanel.style_button(_hint_next_btn, UiTheme.HINT)
	UiTheme.track(_hint_next_btn, UiTheme.HINT)
	_hint_next_btn.pressed.connect(_on_reveal_next_hint)
	_hint_next_btn.hide()
	right_page.add_child(_hint_next_btn)
	_replay_btn = Button.new()
	_replay_btn.name = "ReplayCutsceneBtn"
	_replay_btn.text = "Tekrar İzle"
	_replay_btn.custom_minimum_size = Vector2(0, 28.0)
	_replay_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GothicModalPanel.style_button(_replay_btn, UiTheme.HINT)
	UiTheme.track(_replay_btn, UiTheme.HINT)
	_replay_btn.pressed.connect(_on_replay_cutscene)
	_replay_btn.hide()
	right_page.add_child(_replay_btn)
	tab_gunluk.pressed.connect(func(): _show_section("gunluk"))
	tab_notlar.pressed.connect(func(): _show_section("gunluk"))
	tab_izler.pressed.connect(func(): _show_section("gunluk"))
	tab_harita.pressed.connect(func(): _show_section("harita"))
	tab_menu.pressed.connect(show_menu_page)
	btn_close.pressed.connect(close_journal)
	get_viewport().size_changed.connect(_fit_book)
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


func _fit_book() -> void:
	MobileInputManager.fit_to_safe($BookRoot, BOOK_SIZE, $BookRoot.get_viewport_rect())


func _open_page(section: String) -> void:
	GameState.player_progress_knowledge["journal_unlocked"] = true
	if not visible:
		show()
		if is_instance_valid(AudioManager):
			AudioManager.play_sfx(&"ui_open", -6.0)
		_fit_book()
		UiTheme.animate_open($BookRoot)
	UiGate.set_journal(true)
	_show_section(section)
	btn_close.grab_focus()


func close_journal() -> void:
	if not visible:
		return
	visible = false
	if is_instance_valid(AudioManager):
		AudioManager.play_sfx(&"ui_close", -6.0)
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
	if section in ["notlar", "izler"]:
		section = "gunluk"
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
	var had_unseen := section != "harita" and GameState.journal_any_unseen()
	if section != "harita":
		for sec in ["gunluk", "notlar", "izler"]:
			GameState.journal_mark_seen(sec) ## birleşik sekme açıldı: "yeni" rozeti söner
	_highlight_tabs()
	var is_map := section == "harita"
	map_view.visible = is_map
	left_page.visible = not is_map
	right_page.visible = not is_map
	if is_map:
		map_view.refresh()
		return
	list_title.text = "Unutulanların Kitabı" if GameState.has_story_flag(&"memory_book_taken") else "Günlük"
	UiTheme.track(list_title, UiTheme.SPEAKER if list_title.text.length() < 12 else UiTheme.HINT + 2)
	_entries = _build_unified_entries()
	_rebuild_list()
	scroll.size_flags_vertical = Control.SIZE_FILL if _entries.is_empty() else Control.SIZE_EXPAND_FILL
	if _entries.is_empty():
		detail_title.text = ""
		detail_body.text = ""
		if _hint_next_btn:
			_hint_next_btn.hide()
		if _replay_btn:
			_replay_btn.hide()
		empty_label.visible = true
		empty_label.text = "Sayfa boş.\nHenüz bir kayıt yok."
		return
	empty_label.visible = false
	var initial_index := 0
	if _newest_note_index >= 0 and (had_unseen or int(_entries[0].get("tier", 0)) == 0):
		initial_index = _newest_note_index
	_on_entry_selected(initial_index)


func _build_unified_entries() -> Array:
	var out: Array = []
	out.append(_build_room_hint_entry())
	out.append(_build_timeline_entry())
	## Birleşik Günlük: gunluk + notlar + izler tek listede, keşif sırasıyla.
	var _init_guard := EchoManager.get_notes_for_section("gunluk")
	var _unused := _init_guard.size()
	_newest_note_index = -1
	var seen_ids: Dictionary = {}
	var raw_notes: Variant = GameState.player_progress_knowledge.get("journal_notes", [])
	if raw_notes is Array:
		for n in raw_notes:
			if not (n is Dictionary):
				continue
			var sec := String(n.get("section", "gunluk"))
			if sec not in ["gunluk", "notlar", "izler", ""]:
				continue
			var eid := String(n.get("evidence_id", ""))
			if eid != "":
				if seen_ids.has(eid):
					continue
				seen_ids[eid] = true
			out.append(n)
			_newest_note_index = out.size() - 1
	_append_cutscene_replays(out)
	_append_world_traces(out)
	return out


func _active_room_puzzle_id(room_id: StringName) -> StringName:
	var room := String(RoomManager.resolve_room_id(room_id))
	var legacy_map: Variant = PuzzleManager.get("LEGACY_ROOM_DONE")
	if legacy_map is Dictionary:
		for legacy in legacy_map.get(room, []):
			if PuzzleManager.is_solved(StringName(String(legacy))):
				return &""
	var room_map: Variant = PuzzleManager.get("ROOM_PUZZLES")
	if room_map is Dictionary:
		var live_fallback := &""
		for candidate in room_map.get(room, []):
			var pid := StringName(String(candidate))
			if not PuzzleManager.is_solved(pid):
				if not PuzzleManager.is_live(pid):
					return pid
				live_fallback = pid
		if live_fallback != &"":
			return live_fallback
	return &""


func _hint_text_for_tier(pid: StringName, tier: int) -> String:
	var h: Dictionary = PuzzleManager.get_hints(pid)
	match clampi(tier, 1, 3):
		1:
			return String(h.get("goal", ""))
		2:
			return String(h.get("orientation", ""))
		_:
			return String(h.get("explicit", ""))


func _build_room_hint_entry() -> Dictionary:
	var room_id := RoomManager.get_active_room_id()
	var room_key := String(room_id)
	var pid := _active_room_puzzle_id(room_id)
	if pid == &"":
		return {
			"kind": "room_hint",
			"title": "Bu Oda · İpucu",
			"body": "Bu odadaki düzenekler tamamlandı. İlerleyebilir ya da Harita sekmesinden başka bir odaya geçebilirsin.",
			"tier": 3,
			"has_puzzle": false,
		}
	if not PuzzleManager.is_journal_hint_fully_unlocked():
		if PuzzleManager.is_emergency_hint_unlocked(pid):
			var etier := mini(2, maxi(1, GameSettings.max_hint_tier()))
			return {
				"kind": "room_hint",
				"title": "Bu Oda · İpucu",
				"body": "[b]Acil İpucu[/b]\n%s\n\nTam ipucu kademeleri Arşiv'deki Unutulanların Kitabı alındığında açılır." % _hint_text_for_tier(pid, etier),
				"tier": etier,
				"has_puzzle": false,
				"emergency": true,
			}
		return {
			"kind": "room_hint",
			"title": "Bu Oda · İpucu",
			"body": "Sayfalar henüz boş. Unutulanların Kitabı bulununca dolacak.",
			"tier": 0,
			"has_puzzle": false,
			"locked": true,
		}
	var tier := 1
	if PuzzleManager.has_method("get_hint_tier_for_room"):
		tier = clampi(int(PuzzleManager.call("get_hint_tier_for_room", room_id)), 1, 3)
	else:
		var visits: Variant = GameState.player_progress_knowledge.get("hint_visits", {})
		if visits is Dictionary:
			tier = clampi(int((visits as Dictionary).get(room_key, 1)), 1, 3)
	var body := ""
	if _hint_override_by_room.has(room_key):
		var ov: Dictionary = _hint_override_by_room[room_key]
		if StringName(ov.get("pid", &"")) == pid and int(ov.get("tier", 0)) >= tier and String(ov.get("body", "")) != "":
			tier = clampi(int(ov.get("tier", tier)), 1, 3)
			body = String(ov.get("body", ""))
	if body == "":
		body = _hint_text_for_tier(pid, tier)
	var tier_label := "Çözüm (3/3)" if tier >= 3 else "Kademe %d/3" % tier
	return {
		"kind": "room_hint",
		"title": "Bu Oda · İpucu",
		"body": "[b]%s[/b]\n%s" % [tier_label, body],
		"tier": tier,
		"has_puzzle": true,
	}


## Çift dokunuş iki kademeyi birden açmasın; tam çözüm ikinci bir onay ister.
const HINT_TAP_GAP_MS := 500
const HINT_CONFIRM_MS := 4000
var _hint_last_ms: int = -HINT_TAP_GAP_MS
var _hint_confirm_ms: int = -HINT_CONFIRM_MS


func _on_reveal_next_hint() -> void:
	if not PuzzleManager.is_journal_hint_fully_unlocked():
		return
	var now := Time.get_ticks_msec()
	if now - _hint_last_ms < HINT_TAP_GAP_MS:
		return
	_hint_last_ms = now
	if PuzzleManager.get_hint_tier_for_room(RoomManager.get_active_room_id()) == 2 and now - _hint_confirm_ms > HINT_CONFIRM_MS:
		_hint_confirm_ms = now
		AudioManager.play_sfx(&"ui_click", -6.0)
		_hint_next_btn.text = "Emin misin? Çözümü göster"
		return
	_hint_confirm_ms = -HINT_CONFIRM_MS
	AudioManager.play_sfx(&"ui_click", -6.0)
	var room_id := RoomManager.get_active_room_id()
	var room_key := String(room_id)
	var pid := _active_room_puzzle_id(room_id)
	if pid == &"":
		return
	var next_tier := 2
	var next_body := ""
	if PuzzleManager.has_method("reveal_next_hint_tier"):
		var res: Variant = PuzzleManager.call("reveal_next_hint_tier", room_id)
		if res is Dictionary and not (res as Dictionary).is_empty():
			var d := res as Dictionary
			next_tier = clampi(int(d.get("tier", next_tier)), 1, 3)
			next_body = String(d.get("body", d.get("text", d.get("hint", ""))))
	else:
		var visits: Dictionary = GameState.player_progress_knowledge.get("hint_visits", {})
		var cur := clampi(int(visits.get(room_key, 1)), 1, 3)
		next_tier = mini(cur + 1, 3)
		visits[room_key] = next_tier
		GameState.player_progress_knowledge["hint_visits"] = visits
		next_body = _hint_text_for_tier(pid, next_tier)
	if next_body == "":
		next_body = _hint_text_for_tier(pid, next_tier)
	_hint_override_by_room[room_key] = {"pid": pid, "tier": next_tier, "body": next_body}
	if not _entries.is_empty():
		_entries[0] = _build_room_hint_entry()
		_on_entry_selected(0)


func _build_timeline_entry() -> Dictionary:
	var blocks := PackedStringArray()
	if GameState.has_method("get_timeline_entries"):
		var raw: Variant = GameState.call("get_timeline_entries")
		if raw is Array:
			for item in raw:
				if item is Dictionary:
					var d := item as Dictionary
					var yr := String(d.get("year", d.get("era", d.get("date", "")))).strip_edges()
					var ttl := String(d.get("title", "")).strip_edges()
					var txt := String(d.get("body", d.get("text", d.get("summary", d.get("desc", ""))))).strip_edges()
					var unlocked := bool(d.get("unlocked", d.get("discovered", true)))
					var head := yr
					if ttl != "":
						head = ("%s · %s" % [yr, ttl]) if yr != "" else ttl
					if not unlocked:
						blocks.append("[b]%s · ???[/b]\nHenüz açılmadı." % (yr if yr != "" else "???"))
					elif head != "" and txt != "":
						blocks.append("[b]%s[/b]\n%s" % [head, txt])
					elif head != "":
						blocks.append("[b]%s[/b]" % head)
					elif txt != "":
						blocks.append(txt)
				elif item is String and not String(item).strip_edges().is_empty():
					blocks.append(String(item).strip_edges())
	if blocks.is_empty():
		var ev: Dictionary = GameState.player_progress_knowledge.get("evidence", {})
		var s1921 := "Ekim 1921. Araştırma Yardımcısı S. klinikte göreve başladı." if (GameState.get_s_diary_count() > 0 or GameState.has_story_flag(&"shilda_past_discovered") or PuzzleManager.is_solved(&"memory_uyanis")) else "İlk kayıtlar henüz okunmadı."
		var s1927 := "17 Haziran 1927. Aynalı galeride saatler durdu, kapılar kilitlendi." if (PuzzleManager.is_solved(&"memory_aynalar") or PuzzleManager.is_solved(&"mirrors_1927_walk") or GameState.has_story_flag(&"dimension_origin_discovered")) else "Durmuş saatlerin ve kırık aynaların yılı."
		var s1995 := "Saat dokuzda durdu; arşiv dosyaları mühürlendi." if (ev.has("ev_clock_1995") or PuzzleManager.is_solved(&"library_clockroom")) else "Saatlerde işaretli, ama kaydı henüz eksik."
		var stoday := "Oda her ölümü ve her adımı kayıt altında tutuyor."
		blocks.append("[b]1921[/b]\n" + s1921)
		blocks.append("[b]1927[/b]\n" + s1927)
		blocks.append("[b]1995[/b]\n" + s1995)
		blocks.append("[b]BUGÜN[/b]\n" + stoday)
	return {
		"kind": "timeline",
		"title": "Zaman Çizelgesi",
		"body": "\n\n".join(blocks),
	}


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
		var lbl := String(n.get("title", "Kayıt"))
		if not GameState.is_shilda_named():
			lbl = _mask_shilda_name(lbl)
		b.text = lbl
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.clip_text = false
		b.custom_minimum_size = Vector2(148, 26)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_ALL
		b.theme_type_variation = &"BookEntry"
		b.toggle_mode = true
		UiTheme.apply_label(b, UiTheme.scaled(UiTheme.BODY))
		b.pressed.connect(_on_entry_selected.bind(i))
		entry_list.add_child(b)


static func _is_sentence_start(text: String, pos: int) -> bool:
	var i := pos - 1
	while i >= 0:
		var ch := text[i]
		if ch == " " or ch == "\t":
			i -= 1
			continue
		if ch == "]":
			var open_i := text.rfind("[", i)
			if open_i >= 0:
				i = open_i - 1
				continue
		return ch == "\n" or ch == "." or ch == "!" or ch == "?" or ch == ":" or ch == "—" or ch == "·"
	return true


static func _mask_shilda_name(text: String) -> String:
	if not text.contains("Shilda"):
		return text
	const FORMS := [
		["Shilda'yı", "Silüeti", "silüeti"],
		["Shilda'nın", "Silüetin", "silüetin"],
		["Shilda'ya", "Silüete", "silüete"],
		["Shilda'da", "Silüette", "silüette"],
		["Shilda ile", "Silüet ile", "silüet ile"],
		["Shilda", "Silüet", "silüet"],
	]
	var out := text
	var idx := out.find("Shilda")
	while idx >= 0:
		var cap := _is_sentence_start(out, idx)
		var matched := false
		for form in FORMS:
			var src: String = form[0]
			if out.substr(idx, src.length()) == src:
				var rep: String = form[1] if cap else form[2]
				out = out.substr(0, idx) + rep + out.substr(idx + src.length())
				idx = out.find("Shilda", idx + rep.length())
				matched = true
				break
		if not matched:
			idx = out.find("Shilda", idx + 6)
	return out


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
			b.set_pressed_no_signal(i - _list_offset == index)
	var raw_title := String(n.get("title", ""))
	var raw_body := String(n.get("body", ""))
	if not GameState.is_shilda_named():
		raw_body = _mask_shilda_name(raw_body)
		raw_title = _mask_shilda_name(raw_title)
	detail_title.text = raw_title
	detail_body.text = raw_body
	scroll.scroll_vertical = 0
	if _hint_next_btn != null:
		var is_hint := String(n.get("kind", "")) == "room_hint" and bool(n.get("has_puzzle", false))
		_hint_next_btn.visible = is_hint
		if is_hint:
			var tier := clampi(int(n.get("tier", 1)), 1, 3)
			if tier < 3 and tier >= GameSettings.max_hint_tier():
				## Ayardaki ipucu seviyesi sonraki kademeyi kapatıyor: sessizce hiçbir şey yapmayan etkin düğme olmasın.
				_hint_next_btn.text = "Ayarlarda İpucu: %s (%d/3)" % [GameSettings.HINT_LEVEL_NAMES[GameSettings.max_hint_tier() - 1], tier]
				_hint_next_btn.disabled = true
			elif tier <= 1:
				_hint_next_btn.text = "Sonraki İpucu (1/3 → 2/3)"
				_hint_next_btn.disabled = false
			elif tier == 2:
				_hint_next_btn.text = "Sonraki İpucu (2/3 → Çözüm)"
				_hint_next_btn.disabled = false
			else:
				_hint_next_btn.text = "Çözüm Açıldı (3/3)"
				_hint_next_btn.disabled = true


	if _replay_btn != null:
		var is_replay := String(n.get("kind", "")) == "cutscene_replay" and String(n.get("cutscene_id", "")) != ""
		_replay_btn.visible = is_replay
		_replay_btn.disabled = false


func _has_watched_cutscene(cutscene_id: String) -> bool:
	if cutscene_id == "fin02b_shard_pull":
		return GameState.has_story_flag(&"game_completed") \
			or CinematicOverlay.has_seen(get_tree(), "cs06_new_horizon") \
			or CinematicOverlay.has_seen(get_tree(), "cs06_new_horizon_apart")
	return CinematicOverlay.has_seen(get_tree(), cutscene_id)


func _append_cutscene_replays(notes: Array) -> void:
	for item in CUTSCENE_CATALOG:
		var cid: String = item[0]
		if not _has_watched_cutscene(cid):
			continue
		var title: String = item[1]
		var lines := PackedStringArray()
		for shot in CinematicOverlay.Shots.shots(cid):
			for line in (shot as Dictionary).get("lines", []):
				var s := String(line).strip_edges()
				if s != "":
					lines.append(s)
		notes.append({
			"kind": "cutscene_replay",
			"cutscene_id": cid,
			"title": "Ara Sahne · %s" % title,
			"body": "[b]%s[/b]\n\n%s" % [title, "\n".join(lines)],
		})


func _on_replay_cutscene() -> void:
	if _replaying_cutscene or _selected_index < 0 or _selected_index >= _entries.size():
		return
	var n: Variant = _entries[_selected_index]
	if not (n is Dictionary) or String(n.get("kind", "")) != "cutscene_replay":
		return
	var cid := String(n.get("cutscene_id", ""))
	if cid == "" or DeathManager.is_dying or CurseManager.possessing or CinematicOverlay.is_playing():
		return
	AudioManager.play_sfx(&"ui_click", -6.0)
	_replaying_cutscene = true
	var saved_index := _selected_index
	close_journal()
	await CinematicOverlay.play_replay(get_tree(), cid)
	_replaying_cutscene = false
	if not is_inside_tree() or DeathManager.is_dying or CurseManager.possessing:
		return
	if can_open_in_layer(UiGate.current_layer()):
		open_journal()
		if saved_index >= 0 and saved_index < _entries.size():
			_on_entry_selected(saved_index)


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
		if id == "gunluk":
			btn.text = "Günlük" + (" •" if _section != "gunluk" and GameState.journal_any_unseen() else "")
		elif id not in ["harita", "menu"]:
			btn.text = _tab_base_text(id) + (" •" if id != _section and GameState.journal_unseen(id) > 0 else "")
		btn.disabled = id == _section


func _append_world_traces(notes: Array) -> void:
	var flags: Dictionary = GameState.world_memory_state.get("flags", {})
	if bool(flags.get("awakening_trap_sprung", false)):
		notes.append({"title": "Yarık", "body": "Zemin çökmüştü. Kırmızı halkaya bir daha basmam."})
	if bool(flags.get("awakening_door_opened", false)) or PuzzleManager.is_solved(&"awakening_corpse_plate"):
		notes.append({"title": "Ağırlık", "body": "Plakaya bir beden yetti. Kapı açıldı."})
	var codes: Dictionary = GameState.player_progress_knowledge.get("memory_codes", {})
	if codes.has("awakening_passage"):
		notes.append({"title": "Geçit: 3-1-4", "body": "Yarıktaki ses halkaların sırasını verdi."})
	var seal_solved := PuzzleManager.is_solved(&"awakening_memory_code")
	var has_any_seal_digit := false
	for digit in GameState.SEAL_CODE:
		if GameState.has_seal_digit(digit):
			has_any_seal_digit = true
			break
	if seal_solved or has_any_seal_digit:
		var digits := PackedStringArray()
		for digit in GameState.SEAL_CODE:
			digits.append(digit if seal_solved or GameState.has_seal_digit(digit) else "?")
		notes.append({"title": "Mühür: " + "-".join(digits), "body": "İzler balkondaki mercekte, mahzendeki tablette ve yatakta."})
	for t in GameState.world_memory_state.get("traces", []):
		if t is Dictionary:
			notes.append({
				"title": String(TRACE_KIND_TR.get(String(t.get("kind", "")), "İz")),
				"body": "Önceki düşüşten kalan iz. Hâlâ yerinde duruyor.",
			})
	## Parçalanmış Ruhlar: oda başına durum (toplam + oda satırları).
	## Kütüphane görülmeden ya da ilk ruh alınmadan liste açılmaz (oda/ruh spoilerı).
	var rooms_seen: Array = GameState.player_progress_knowledge.get("rooms_visited", [])
	var souls_known: bool = SoulManager.collected_count() > 0 or rooms_seen.has("library_hall")
	if souls_known and SoulManager.total_count() > 0:
		notes.append({
			"title": "Parçalanmış Ruhlar %d/%d" % [SoulManager.collected_count(), SoulManager.total_count()],
			"body": "\n".join(SoulManager.journal_lines()),
		})
