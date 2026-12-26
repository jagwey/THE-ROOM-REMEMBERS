extends CanvasLayer
## Kalpler + mobil kontroller + hikâye diyaloğu (atlas çerçeve) + mühür girişi.

const InteractGlowLib := preload("res://scripts/world/interact_glow.gd")
@onready var hearts_row: HBoxContainer = $SafeArea/Hearts
@onready var joystick_base: TextureRect = $SafeArea/Joystick/Base
@onready var joystick_thumb: TextureRect = $SafeArea/Joystick/Thumb
@onready var btn_attack: HudTouchButton = $SafeArea/Buttons/Attack
@onready var btn_dash: HudTouchButton = $SafeArea/Buttons/Dash
@onready var btn_interact: HudTouchButton = $SafeArea/Buttons/Interact
@onready var btn_jump: HudTouchButton = $SafeArea/Buttons/Jump
@onready var btn_skill: HudTouchButton = $SafeArea/Buttons/Skill
@onready var dialogue_panel: NinePatchRect = $SafeArea/Dialogue
@onready var dialogue_speaker: Label = $SafeArea/Dialogue/Margin/VBox/Speaker
@onready var dialogue_text: Label = $SafeArea/Dialogue/Margin/VBox/Text
@onready var dialogue_continue: TextureRect = $SafeArea/Dialogue/Continue
@onready var hint_label: Label = $SafeArea/Hint
@onready var btn_journal: TextureButton = $SafeArea/JournalBtn
@onready var safe_area: Control = $SafeArea
@onready var joystick_root: Control = $SafeArea/Joystick
@onready var buttons_root: Control = $SafeArea/Buttons
@onready var seal_root: GothicModalPanel = $SafeArea/SealCode
var seal_digits: Label
signal seal_submitted(code: String)

var _joy_active: bool = false
var _joy_touch_index: int = -1
## Yön oklarına basan parmaklar (sıra = basış sırası): iki parmakla geçişte hareket kesilmez.
var _arrow_touches: Dictionary = {}
var _joy_input_origin: Vector2
var _joy_jump: bool = false
var _arrows: Array[HudTouchButton] = []
const JOY_DEADZONE := 0.18
const JOY_JUMP_START := 0.65
const JOY_JUMP_RELEASE := 0.38
## Görsel yarıçap 50 (eski 40'ın %25 fazlası); sabit modda kabul alanı biraz daha geniş.
const JOY_RADIUS := 50.0
const JOY_ACCEPT := 65.0
const JOY_BASE_SIZE := 100.0
## Joystick ev konumu: güvenli alana göre sol-alt (ağır başparmak payı + jest çubuğu).
const JOY_MARGIN_X := 26.0
const JOY_MARGIN_Y := 30.0
const CHIP_HIT_PAD := 6.0
const PROMPT_GAP := CHIP_HIT_PAD + 6.0 # Düğmelerin dokunma payı
const PROMPT_MIN_WIDTH := 96.0 # El simgesi, çerçeve ve kısaltılmış ad
var _joy_radius: float = JOY_RADIUS
var _joy_accept: float = JOY_ACCEPT
## Düğme/joystick ölçeği için ev (başlangıç) ofsetleri: ad -> Vector4(left, top, right, bottom).
var _btn_home: Dictionary = {}
## Etkileş şu an Zıpla yuvasında mı (diyalog/Zıpla gizli).
## v1.20.6 tek eylem düğmesi (btn_interact): dokun = kılıç, basılı tut (SOUL_HOLD_MS) + bırak = Ruh Kesimi.
## Beden sırttayken düğme "Bırak" olur. Etkileşim düğmesi yok: nesneye dokunulur. Attack/Dash/Skill düğmeleri gizli.
var _action_drop: bool = false
var _sword_press_ms: int = -1
var _sword_charged: bool = false
var _sword_charge_ratio: float = 0.0
var _sword_charge_ring: Control
const SOUL_HOLD_MS := 350
const SOUL_CHARGE_TINT := Palette.PALE_LILAC * 2.0
const TOAST_SOUL_SLASH_MOBILE := "Kılıç tuşuna basılı tutup bırak = Ruh Kesimi"
## Dünyaya dokunuş = etkileşim: parmak indeksi -> [hedef, başlangıç konumu, ms]. Bırakışta çözülür.
var _world_taps: Dictionary = {}
const TAP_SLOP := 14.0
const TAP_MAX_MS := 500
## Dokunma payı: görüntü yüksekliğinin oranı (~4.5 mm her yöne; toplam >= ~9 mm hedef).
const TAP_PAD_FRAC := 0.045
const FAR_HINT_TEXT := "Yaklaşmalıyım"
var _far_hint_until: int = 0
## Son basış kılıç olarak mı başladı (bırakırken doğru giriş bırakılsın).
var _action_pressed_attack: bool = false
var _attack_cooldown: float = 0.0
var _skill_cooldown: float = 0.0
var _interact_tex: Texture2D
var _attack_tex: Texture2D
## Sağ yarıda yatay kaydırma = Atıl. Parmak indeksi -> [başlangıç konumu, ms, tetiklendi].
var _swipes: Dictionary = {}
const SWIPE_MIN := 42.0
const SWIPE_WINDOW_MS := 350
## Yüzen mod: sol-alt çeyrekte (x < %50, y > %50) herhangi bir dokunuş joystick'i oraya taşır.
var _joy_home := Vector4.ZERO
## Çoklu dokunuş: parmak indeksi -> HudTouchButton.
var _btn_touch: Dictionary = {}
var _buttons_by_name: Dictionary = {}
var _journal: CanvasLayer

var _seal_buffer: String = ""
var _seal_waiting: bool = false
var _trial_strip: PanelContainer
var _trial_timer: Label
var _trial_sequence: Label
var _trial_active := false
const PortraitsLib := preload("res://scripts/ui/dialogue_portraits.gd")
const MedallionScript := preload("res://scripts/ui/portrait_medallion.gd")
const DIALOGUE_MARGIN_BASE := 30
const DIALOGUE_MIN_WIDTH := 184.0
const DIALOGUE_MAX_WIDTH := 512.0
const DIALOGUE_EDGE := 12.0
const DIALOGUE_TEXT_GUTTER := 8.0
var _medallion: Control
var _portrait_speaker: String = "~none~"
var _portrait_inset: float = 0.0
var _header_label: Label
var _header_tween: Tween
var _objective: Label
var _context_hint: Label
## Parçalanmış Ruhlar sayacı günlük düğmesinin solunda, ruhsuz odada gizli.
var _soul_label: Label
## Üst üste binen etkileşim nesneleri için seçici (alt orta, zemin şeridi üstünde).
var _chooser: VBoxContainer
var _chooser_targets: Array = []
const CHOOSER_MAX := 3
## Dokunmatik: alt ortadaki hedef adı dokunulabilir çip (el simgesi + çerçeve); dokununca hedef kullanılır.
var _hint_chip: PanelContainer
var _hint_chip_label: Label
var _hint_chip_target: Node2D = null
var _hint_chip_text: String = ""
var _hint_chip_tween: Tween
## Arkasında etkileşim nesnesi / Noroi kalan düğme saydamlaşır (çalışmaya devam eder).
const OCCLUDED_ALPHA := 0.45
const FADE_SPEED := 8.0
var _hint_tick: float = 0.0
var _hint_keeper: Node
## Masaüstünde sanal joystick/düğmeler gizli; ilk gerçek dokunuşta açılır.
var _touch_seen: bool = false
var _continue_tween: Tween
var _continue_base := Vector2.ZERO
var _continue_tint: Color = Color("#9A8DA6")
var _dialogue_body_color: Color = Palette.IVORY


func _ready() -> void:
	add_to_group("hud")
	GameSettings.ensure_loaded()
	_apply_fonts()
	_setup_seal_pad()
	_apply_safe_area()
	_setup_textures()
	_joy_home = Vector4(joystick_root.offset_left, joystick_root.offset_top, joystick_root.offset_right, joystick_root.offset_bottom)
	_buttons_by_name = {&"attack": btn_attack, &"dash": btn_dash, &"interact": btn_interact, &"jump": btn_jump, &"skill": btn_skill}
	for bn in _buttons_by_name:
		var b: Control = _buttons_by_name[bn]
		_btn_home[bn] = Vector4(b.offset_left, b.offset_top, b.offset_right, b.offset_bottom)
	## Atıl düğmesi: Zıpla'nın (184..260, 128..204) üstünde temiz konumda, çakışmadan.
	_btn_home[&"dash"] = Vector4(192.0, 40.0, 256.0, 104.0)
	_setup_mobile_action_decorators()
	_setup_direction_buttons()
	apply_button_scale()
	safe_area.resized.connect(apply_button_scale)
	DeathManager.death_loop_helper.connect(_on_death_loop_helper)
	DeathManager.rebirth_completed.connect(_flush_toasts)
	DeathManager.rebirth_completed.connect(_refresh_objective_now)
	CorpseManager.corpses_changed.connect(_on_corpses_changed_objective)
	CorpseManager.corpse_lost_to_limit.connect(_on_corpse_lost_to_limit)
	GameState.room_changed.connect(_check_puzzle_reset_notice)
	SaveManager.game_loaded.connect(_check_puzzle_reset_notice)
	GameState.journal_seen_changed.connect(_refresh_journal_badge)
	_setup_journal_badge()
	var ambient := preload("res://scripts/world/room_ambient.gd").new()
	ambient.name = "RoomAmbient"
	add_child(ambient)
	_refresh_hearts(GameState.hearts, GameState.max_hearts)
	GameState.hearts_changed.connect(_refresh_hearts)
	GameState.room_changed.connect(_refresh_objective_now)
	GameState.room_changed.connect(_on_room_header_changed)
	GameState.knowledge_changed.connect(_refresh_objective_now)
	GameState.knowledge_changed.connect(_update_control_visibility_arg)
	PuzzleManager.puzzle_solved.connect(_on_puzzle_solved_objective)
	PuzzleManager.live_changed.connect(_on_puzzle_live_changed)
	PuzzleManager.live_feedback.connect(_on_live_feedback)
	DialogueManager.line_shown.connect(_on_dialogue_line)
	DialogueManager.page_shown.connect(_on_dialogue_page)
	DialogueManager.dialogue_closed.connect(_on_dialogue_closed)
	DialogueManager.dialogue_cancelled.connect(_on_dialogue_closed)
	DialogueManager.typing_finished.connect(_on_typing_finished)
	DialogueManager.choices_shown.connect(_on_choices_shown)
	DialogueManager.choice_selected.connect(_refresh_choice_highlight)
	DialogueManager.choices_cleared.connect(_hide_choices)
	dialogue_panel.visible = false
	_apply_default_hint()
	btn_journal.pressed.connect(_toggle_journal)
	_refresh_journal_tooltip()
	GameState.story_flag_changed.connect(_on_story_flag_changed_hud)
	SaveManager.game_loaded.connect(_refresh_journal_tooltip)
	_journal = get_tree().get_first_node_in_group("journal_ui") as CanvasLayer
	get_tree().root.size_changed.connect(_apply_safe_area)
	UiGate.gate_changed.connect(_on_gate_changed)
	_setup_guidance()
	_bind_hint_keeper()
	RoomManager.room_changed.connect(_bind_hint_keeper.unbind(2))
	_setup_portrait()
	_setup_room_header()
	safe_area.resized.connect(_fit_room_header)
	apply_text_size_setting(false)
	_update_control_visibility()
	call_deferred("_sync_dialogue_metrics")


func _apply_fonts() -> void:
	## Pixeloid hiyerarşi: hint 10 · body 12 · speaker 13 · seal 13/20
	UiTheme.apply_outlined(hint_label, UiTheme.HINT, false, Palette.IVORY)
	hint_label.add_theme_constant_override("outline_size", 5)
	UiTheme.apply_outlined(dialogue_speaker, UiTheme.SPEAKER, true)
	UiTheme.apply_outlined(dialogue_text, UiTheme.BODY, false)
	dialogue_text.add_theme_constant_override("line_spacing", 2)


func _setup_textures() -> void:
	joystick_base.texture = load("res://assets/hud/joystick_base.png")
	joystick_thumb.texture = load("res://assets/hud/joystick_thumb.png")
	btn_attack.texture_normal = load("res://assets/hud/attack.png")
	btn_dash.texture_normal = load("res://assets/hud/dash.png")
	_interact_tex = load("res://assets/hud/interact.png")
	_attack_tex = btn_attack.texture_normal
	btn_interact.texture_normal = _attack_tex
	btn_journal.texture_normal = load("res://assets/hud/journal.png")
	dialogue_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dialogue_continue.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_dialogue_skin("")


## Balon rengi konuşmacıya sabittir, ruh haliyle değişmez: Noroi ve Shilda kırmızı, kalan herkes siyah.
const DIALOGUE_RED := preload("res://assets/trr_refresh/dialogue/dialogue_warning.png")
const DIALOGUE_BLACK := preload("res://assets/trr_refresh/dialogue/dialogue_black.png")
const DIALOGUE_NEXT := preload("res://assets/ui/next_arrow.png")
const DIALOGUE_LAST := preload("res://assets/ui/last_line_diamond.png")
## Adsız anlatıcı satırları: portre ve konuşmacı etiketi yok.
const NARRATOR_NAMES := ["", "Sistem", "Kayıt"]


func _skin_for(speaker: String, sad: bool = false, stern: bool = false) -> StringName:
	return PortraitsLib.skin_key_for(speaker, sad, stern)


func _is_narrator(speaker: String) -> bool:
	return NARRATOR_NAMES.has(speaker.strip_edges())


func _apply_dialogue_skin(speaker: String, sad: bool = false, stern: bool = false) -> void:
	var skin := _skin_for(speaker, sad, stern)
	match skin:
		&"noroi", &"noroi_sad", &"shilda", &"shilda_sad", &"shilda_stern":
			dialogue_panel.texture = DIALOGUE_RED
		_:
			# "???" de siyah: adı açılmadan önce kırmızı balon Shilda'yı ele verirdi.
			dialogue_panel.texture = DIALOGUE_BLACK

	var style: Dictionary = Palette.speaker_style(skin)
	var speaker_col: Color = style.get("speaker", Palette.IVORY)
	var body_col: Color = style.get("body", Palette.IVORY)
	_dialogue_body_color = body_col
	_continue_tint = style.get("continue", Color("#9A8DA6"))
	dialogue_panel.self_modulate = style.get("border_tint", Color.WHITE)
	dialogue_speaker.add_theme_color_override("font_color", speaker_col)
	dialogue_text.add_theme_color_override("font_color", body_col)
	dialogue_continue.modulate = Color(_continue_tint, dialogue_continue.modulate.a)

	var narrator := _is_narrator(speaker)
	dialogue_speaker.visible = not narrator
	var margin := $SafeArea/Dialogue/Margin as MarginContainer
	margin.add_theme_constant_override("margin_top", 38 if narrator else 28)
	margin.add_theme_constant_override("margin_bottom", 28 if narrator else 20)
	margin.add_theme_constant_override("margin_right", 44)
	dialogue_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if narrator else VERTICAL_ALIGNMENT_TOP


func _setup_seal_pad() -> void:
	seal_root.setup("Anı mührü", Vector2(320, 296), 0.82)
	seal_root.on_close = cancel_seal_code
	seal_digits = seal_root.add_label("", UiTheme.TITLE, false)
	seal_digits.name = "Digits"
	UiTheme.apply_outlined(seal_digits, UiTheme.TITLE, true, Palette.ROSE_BRONZE)
	var grid := GridContainer.new()
	grid.name = "Keypad"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	seal_root.body.add_child(grid)
	for digit in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Sil", "0", "OK"]:
		var key := seal_root.add_button(digit, _seal_press.bind(digit), grid)
		key.custom_minimum_size.y = 34
		key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seal_root.add_button("Vazgeç", cancel_seal_code)


func prompt_seal_code() -> String:
	if _seal_waiting:
		return ""
	_seal_buffer = ""
	_seal_waiting = true
	_refresh_seal_digits()
	seal_root.show()
	UiGate.set_seal(true)
	MobileInputManager.clear_held_inputs()
	return await seal_submitted


func is_seal_code_open() -> bool:
	return _seal_waiting


func cancel_seal_code() -> void:
	_finish_seal("")


func _finish_seal(code: String) -> void:
	if not _seal_waiting:
		return
	_seal_waiting = false
	seal_root.hide()
	UiGate.set_seal(false)
	MobileInputManager.clear_held_inputs()
	seal_submitted.emit(code)


func _seal_press(digit: String) -> void:
	if not _seal_waiting:
		return
	match digit:
		"Sil":
			if _seal_buffer.length() > 0:
				_seal_buffer = _seal_buffer.substr(0, _seal_buffer.length() - 1)
		"OK":
			if _seal_buffer.is_empty():
				return
			_finish_seal(_seal_buffer)
			return
		_:
			if _seal_buffer.length() < 3:
				_seal_buffer += digit
	_refresh_seal_digits()


func _refresh_seal_digits() -> void:
	var shown := _seal_buffer
	while shown.length() < 3:
		shown += "_"
	seal_digits.text = shown


func _apply_safe_area() -> void:
	## DisplayServer güvenli alanı → içerik (640×360 viewport) inset'leri.
	if safe_area == null:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		vp_size = Vector2(640, 360)
	var insets := MobileInputManager.safe_insets(vp_size)
	safe_area.offset_left = insets.x
	safe_area.offset_top = insets.y
	safe_area.offset_right = -insets.z
	safe_area.offset_bottom = -insets.w
	if seal_root and seal_root.has_node("Dim"):
		var sdim := seal_root.get_node("Dim") as ColorRect
		sdim.anchor_left = 0.0
		sdim.anchor_top = 0.0
		sdim.anchor_right = 1.0
		sdim.anchor_bottom = 1.0
		sdim.offset_left = -safe_area.offset_left
		sdim.offset_top = -safe_area.offset_top
		sdim.offset_right = -safe_area.offset_right
		sdim.offset_bottom = -safe_area.offset_bottom
	call_deferred("_sync_dialogue_metrics")


## Masaüstünde tuş özeti; mobilde butonlar zaten görünür, ipucu gizli kalır.
func _apply_default_hint() -> void:
	hint_label.text = "WASD yürü · Space zıpla · Z saldır · X atıl · E etkileş · I günlük" + (" •" if GameState.journal_any_unseen() else "")
	_update_guidance_visibility()


func apply_text_size_setting(resync: bool = true) -> void:
	if dialogue_text == null:
		return
	UiTheme.apply_outlined(dialogue_text, UiTheme.scaled(UiTheme.BODY), false, _dialogue_body_color)
	if _objective:
		UiTheme.apply_outlined(_objective, UiTheme.scaled(UiTheme.HINT))
		_layout_objective_and_hint()
	if _choice_box:
		_refresh_choice_highlight(DialogueManager.choice_index())
		_place_choice_box.call_deferred()
	if resync:
		_sync_dialogue_metrics()


func _dialogue_max_width() -> float:
	return minf(DIALOGUE_MAX_WIDTH, safe_area.size.x - 2.0 * DIALOGUE_EDGE)


func _dialogue_line_height() -> float:
	var font := dialogue_text.get_theme_font("font")
	var font_size := dialogue_text.get_theme_font_size("font_size")
	return ceilf(font.get_height(font_size)) + dialogue_text.get_theme_constant("line_spacing")


func _sync_dialogue_metrics() -> void:
	if dialogue_text == null or safe_area.size.x <= 0.0:
		return
	var margin := $SafeArea/Dialogue/Margin as MarginContainer
	var text_width := _dialogue_max_width() - DIALOGUE_MARGIN_BASE \
		- margin.get_theme_constant("margin_right") - DIALOGUE_TEXT_GUTTER
	# İlk satırın yüksekliğini dinamik kutudan okumak uzun satırları yanlış sayfalardı.
	# Sayfa sınırı pencereye ve yazı ayarına bağlıdır.
	var max_lines := clampi(floori((safe_area.size.y * 0.4 - 70.0) / _dialogue_line_height()), 2, 4)
	DialogueManager.rebuild_pages_for_metrics(text_width, max_lines,
		dialogue_text.get_theme_font_size("font_size"), dialogue_text.get_theme_font("font"))
	if dialogue_panel.visible:
		_layout_dialogue()


func _toggle_journal() -> void:
	var layer := UiGate.current_layer()
	if layer != UiGate.Layer.NONE and layer != UiGate.Layer.JOURNAL:
		return
	if _journal == null:
		_journal = get_tree().get_first_node_in_group("journal_ui") as CanvasLayer
	if _journal and _journal.has_method("toggle_journal"):
		_journal.toggle_journal()


func _refresh_hearts(current: int, maximum: int) -> void:
	for c in hearts_row.get_children():
		c.queue_free()
	var full_tex: Texture2D = load("res://assets/hud/heart_full.png")
	var empty_tex: Texture2D = load("res://assets/hud/heart_empty.png")
	for i in range(maximum):
		var tr := TextureRect.new()
		tr.texture = full_tex if i < current else empty_tex
		tr.custom_minimum_size = Vector2(28, 28)
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hearts_row.add_child(tr)


func _on_dialogue_line(speaker: String, text: String) -> void:
	var stern := speaker in ["@shilda:stern", "Shilda:stern"]
	if stern:
		speaker = GameState.keeper_speaker_name()
	var sad := DialogueManager.last_was_whisper or DeathManager.is_dying
	dialogue_speaker.text = DialogueManager.display_speaker(speaker)
	dialogue_text.text = text
	dialogue_text.visible_characters = DialogueManager.visible_page_text().length()
	_apply_dialogue_skin(speaker, sad, stern)
	_update_portrait(speaker, stern)
	_layout_dialogue()
	_set_continue(false, false)
	if not dialogue_panel.visible:
		dialogue_panel.show()
		dialogue_panel.create_tween().tween_property(dialogue_panel, "modulate:a", 1.0, 0.12).from(0.0)
	hint_label.visible = false
	_update_control_visibility()


func _on_dialogue_page(_speaker: String, _text: String, _page: int, _page_count: int) -> void:
	# Yazı akarken yalnızca görünür karakter sayısı değişir.
	dialogue_text.visible_characters = DialogueManager.visible_page_text().length()


func _layout_dialogue() -> void:
	var margin := $SafeArea/Dialogue/Margin as MarginContainer
	var sides := margin.get_theme_constant("margin_left") + margin.get_theme_constant("margin_right")
	var font := dialogue_text.get_theme_font("font")
	var font_size := dialogue_text.get_theme_font_size("font_size")
	var text_width := 0.0
	var lines := dialogue_text.text.split("\n")
	for line in lines:
		text_width = maxf(text_width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	var speaker_height := 0.0
	if dialogue_speaker.visible:
		var title_font := dialogue_speaker.get_theme_font("font")
		var title_size := dialogue_speaker.get_theme_font_size("font_size")
		text_width = maxf(text_width, title_font.get_string_size(dialogue_speaker.text, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x)
		speaker_height = dialogue_speaker.get_minimum_size().y + 4.0
	var max_width := _dialogue_max_width()
	var min_width := minf(max_width, DIALOGUE_MIN_WIDTH + _portrait_inset)
	var width := clampf(ceilf(text_width) + sides + DIALOGUE_TEXT_GUTTER, min_width, max_width)
	if DialogueManager.page_count() > 1:
		width = max_width
	var height := margin.get_theme_constant("margin_top") + margin.get_theme_constant("margin_bottom") \
		+ speaker_height + _dialogue_line_height() * lines.size()
	if _portrait_inset > 0.0:
		height = maxf(height, _medallion.size.y + 24.0)
		_medallion.position = Vector2(20.0, floorf((height - _medallion.size.y) * 0.5))
	dialogue_panel.size = Vector2(width, ceilf(height))
	_place_dialogue_panel()


func _dialogue_player_rect() -> Rect2:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not player.is_visible_in_tree():
		return Rect2()
	# Noroi'nin ayak noktası, 74 px silueti ve hareket için küçük bir boşluk.
	var bounds := Rect2(Vector2(-30.0, -82.0), Vector2(60.0, 90.0))
	var rect := player.get_global_transform_with_canvas() * bounds
	rect.position -= safe_area.global_position
	return rect


func _place_dialogue_panel() -> void:
	var padded := Rect2(Vector2.ZERO, safe_area.size).grow(-DIALOGUE_EDGE)
	var box := Rect2(Vector2((safe_area.size.x - dialogue_panel.size.x) * 0.5, DIALOGUE_EDGE), dialogue_panel.size)
	var player := _dialogue_player_rect()
	if player.has_area() and box.intersects(player):
		var candidates := [
			Vector2(box.position.x, ceilf(player.end.y)),
			Vector2(floorf(player.position.x - box.size.x), box.position.y),
			Vector2(ceilf(player.end.x), box.position.y),
		]
		for candidate: Vector2 in candidates:
			var trial := Rect2(candidate, box.size)
			if padded.encloses(trial):
				box = trial
				break
	dialogue_panel.position = box.position.round()


## Yazı bitince devam oku veya son satır işareti görünür.
func _set_continue(show_arrow: bool, more: bool) -> void:
	dialogue_continue.texture = DIALOGUE_NEXT if more else DIALOGUE_LAST
	dialogue_continue.visible = show_arrow
	dialogue_continue.modulate = Color(_continue_tint, 1.0 if more else 0.6)
	if _continue_tween and _continue_tween.is_valid():
		_continue_tween.kill()
	if not show_arrow:
		return
	if _continue_base == Vector2.ZERO:
		_continue_base = Vector2(dialogue_continue.offset_top, dialogue_continue.offset_bottom)
	_continue_tween = create_tween().set_loops()
	_continue_tween.tween_method(_pulse_continue, -2.0, 2.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_continue_tween.tween_method(_pulse_continue, 2.0, -2.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _pulse_continue(d: float) -> void:
	dialogue_continue.offset_top = _continue_base.x + d
	dialogue_continue.offset_bottom = _continue_base.y + d


## Diyalog sırasında üst-orta oda başlığı gizlenir (panelle üst üste binmesin).
func _set_header_hidden(hidden: bool) -> void:
	var box := get_node_or_null("SafeArea/RoomHeader") as Control
	if box:
		box.visible = not hidden
	if hearts_row:
		hearts_row.visible = not hidden


func _on_typing_finished() -> void:
	if dialogue_panel.visible:
		_set_continue(true, DialogueManager.has_more_content())


var _choice_box: VBoxContainer = null
var _choice_scroll: ScrollContainer = null


func _on_choices_shown(options: PackedStringArray) -> void:
	_hide_choices()
	_choice_box = VBoxContainer.new()
	_choice_box.add_theme_constant_override("separation", 4)
	for i in options.size():
		var b := Button.new()
		b.text = options[i]
		GothicModalPanel.style_button(b, UiTheme.scaled(UiTheme.HINT))
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 40)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(DialogueManager.choose.bind(i))
		_choice_box.add_child(b)
	$SafeArea.add_child(_choice_box)
	_refresh_choice_highlight(DialogueManager.choice_index())
	await get_tree().process_frame
	if _choice_box == null or not is_instance_valid(_choice_box):
		return
	_place_choice_box()


## Seçim kutusu: panelin üstüne sığıyorsa üstüne, sığmıyorsa (panel üst kenara yakın) altına; sağdaki
## Etkileş düğmesine ve ekran/güvenli alan (sa.end.y) kenarına binmez; taşarsa daraltır veya kaydırır.
func _place_choice_box() -> void:
	if _choice_box == null or not is_instance_valid(_choice_box):
		return
	var r := dialogue_panel.get_global_rect()
	var sa := safe_area.get_global_rect()
	var pad := 4.0
	var gap := 6.0
	var avail_above := maxf(0.0, r.position.y - gap - (sa.position.y + pad))
	var avail_below := maxf(0.0, (sa.end.y - pad) - (r.end.y + gap))
	_choice_box.add_theme_constant_override("separation", 4)
	var count := _choice_box.get_child_count()
	for ch in _choice_box.get_children():
		if ch is Control:
			(ch as Control).custom_minimum_size = Vector2(0, 40)
	var base_w := r.size.x
	for button: Button in _choice_box.get_children():
		var text := "> " + button.text.lstrip("> ").strip_edges()
		var font := button.get_theme_font("font")
		var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
		base_w = maxf(base_w, ceilf(text_width) + 20.0)
	base_w = minf(base_w, sa.size.x - 2.0 * pad)
	var left := clampf(r.position.x, sa.position.x + pad, sa.end.x - pad - base_w)
	var right := left + base_w
	_choice_box.size = Vector2(base_w, 0)
	var nat_h := maxf(_choice_box.get_combined_minimum_size().y, _choice_box.size.y)
	var place_above := nat_h <= avail_above or (nat_h > avail_below and avail_above > avail_below)
	var avail_h := avail_above if place_above else avail_below
	var use_scroll := false
	var h := nat_h
	if nat_h > avail_h and count > 0:
		var sep := 2
		_choice_box.add_theme_constant_override("separation", sep)
		var max_btn_h := floorf((avail_h - float(maxi(0, count - 1) * sep)) / float(count))
		if max_btn_h >= 28.0:
			var btn_h := clampf(max_btn_h, 28.0, 40.0)
			for ch in _choice_box.get_children():
				if ch is Control:
					(ch as Control).custom_minimum_size = Vector2(0, btn_h)
			_choice_box.size = Vector2(base_w, 0)
			h = minf(avail_h, maxf(_choice_box.get_combined_minimum_size().y, _choice_box.size.y))
		else:
			for ch in _choice_box.get_children():
				if ch is Control:
					(ch as Control).custom_minimum_size = Vector2(0, 28.0)
			use_scroll = true
			h = maxf(28.0, avail_h)
	var y := (r.position.y - h - gap) if place_above else (r.end.y + gap)
	y = clampf(y, sa.position.y + pad, maxf(sa.position.y + pad, sa.end.y - pad - h))
	if btn_interact.visible:
		var ib := btn_interact.get_global_rect()
		if y + h > ib.position.y - 2.0 and y < ib.end.y + 2.0:
			right = minf(right, ib.position.x - 6.0)
	var w := maxf(120.0, right - left)
	if use_scroll:
		if _choice_scroll == null or not is_instance_valid(_choice_scroll):
			_choice_scroll = ScrollContainer.new()
			_choice_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			_choice_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
			$SafeArea.add_child(_choice_scroll)
			if _choice_box.get_parent() != _choice_scroll:
				_choice_box.reparent(_choice_scroll, false)
		_choice_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_choice_scroll.size = Vector2(w, h)
		_choice_scroll.global_position = Vector2(left, y)
		_choice_box.custom_minimum_size = Vector2(w, 0)
	else:
		if _choice_scroll != null and is_instance_valid(_choice_scroll):
			if _choice_box.get_parent() == _choice_scroll:
				_choice_box.reparent($SafeArea, false)
			_choice_scroll.queue_free()
			_choice_scroll = null
		_choice_box.custom_minimum_size = Vector2.ZERO
		_choice_box.size = Vector2(w, h)
		_choice_box.global_position = Vector2(left, y)


func _refresh_choice_highlight(sel: int) -> void:
	if _choice_box == null or not is_instance_valid(_choice_box):
		return
	for i in _choice_box.get_child_count():
		var b := _choice_box.get_child(i) as Button
		var active := i == sel
		b.text = ("> " if active else "  ") + String(b.text).lstrip("> ").strip_edges()
		UiTheme.apply_label(b, UiTheme.scaled(UiTheme.HINT))
		if active:
			var chosen_sb: StyleBox = b.get_theme_stylebox("panel", "Chosen")
			b.add_theme_stylebox_override("normal", chosen_sb if chosen_sb != null else b.get_theme_stylebox("pressed"))
			b.add_theme_color_override("font_color", Palette.IVORY)
			if _choice_scroll != null and is_instance_valid(_choice_scroll):
				_choice_scroll.ensure_control_visible(b)
		else:
			b.remove_theme_stylebox_override("normal")
			b.remove_theme_color_override("font_color")


func _hide_choices() -> void:
	if _choice_scroll != null and is_instance_valid(_choice_scroll):
		_choice_scroll.queue_free()
	elif _choice_box != null and is_instance_valid(_choice_box):
		_choice_box.queue_free()
	_choice_scroll = null
	_choice_box = null


func _on_dialogue_closed() -> void:
	_hide_choices()
	dialogue_panel.visible = false
	_set_continue(false, false)
	_portrait_speaker = "~none~"
	_apply_portrait_inset(0.0)
	_apply_default_hint()
	_update_control_visibility()


func _on_gate_changed(_layer: UiGate.Layer) -> void:
	_update_control_visibility()
	if UiGate.blocks_gameplay_input():
		_release_joystick()
		_release_all_buttons()


## Kapı/ölüm sonrası dışarıdan çağrılır: dokunmatik HUD'u güncel UiGate katmanına göre yeniler.
func refresh_touch_controls() -> void:
	_update_control_visibility()
	_release_joystick()
	_release_all_buttons()


func _update_control_visibility() -> void:
	var blocked := UiGate.blocks_gameplay_input()
	# Masaüstünde sanal joystick/düğmeler yok: yalnız dokunmatik modda ya da ilk dokunuştan sonra.
	var touch := _touch_seen or MobileInputManager.is_touch_ui()
	# Hikâye diyaloğunda hareket ve savaş düğmeleri gizlenir.
	joystick_root.visible = touch and not blocked
	var use_arrows := GameSettings.touch_layout == GameSettings.TouchLayout.ARROWS
	joystick_base.visible = not use_arrows
	joystick_thumb.visible = not use_arrows
	for arrow in _arrows:
		arrow.visible = use_arrows
	btn_attack.visible = false
	btn_dash.visible = touch and not blocked
	var shadow := _has_shadow_dash()
	btn_dash.modulate = Color("#e3bdff") if shadow else Color.WHITE
	var dash_caption := btn_dash.get_node_or_null("DashCaption") as Label
	if dash_caption:
		dash_caption.text = "Gölge Atıl" if shadow else "Atıl"
	btn_skill.visible = false
	btn_jump.visible = touch and not blocked
	btn_interact.visible = touch and not blocked
	var layer := UiGate.current_layer()
	_set_header_hidden(layer != UiGate.Layer.NONE or dialogue_panel.visible)
	btn_journal.visible = layer == UiGate.Layer.NONE and not dialogue_panel.visible
	_update_guidance_visibility()
	buttons_root.modulate.a = 1.0 if btn_interact.visible or btn_jump.visible or btn_dash.visible else 0.0
	if _sword_charge_ring != null:
		_sword_charge_ring.queue_redraw()
	## Göz açma sinematiği: kalp/hedef/düğme hiçbiri görünmez.
	## Günlük (kitap) açıkken de HUD gizli; günlük kendi kapat düğmesini taşır.
	safe_area.visible = not UiGate.is_cutscene() and layer not in [UiGate.Layer.JOURNAL, UiGate.Layer.TITLE, UiGate.Layer.PAUSE_MENU]


## Görünür dokunmatik düğme + joystick tabanının ekran (viewport) dikdörtgenleri; kapı etiketi kaçınması için.
## Dokunmatik arayüz görünmüyorsa boş döner.
func get_touch_button_screen_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var ctrls: Array[Control] = [btn_attack, btn_dash, btn_interact, btn_jump, btn_skill, btn_journal, joystick_base]
	ctrls.append_array(_arrows)
	for c in ctrls:
		if c != null and c.is_visible_in_tree():
			var r: Rect2 = c.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, c.size)
			if c == btn_dash:
				var cap := btn_dash.get_node_or_null("DashCaption") as Control
				if cap != null and cap.is_visible_in_tree():
					r = r.merge(cap.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, cap.size))
			out.append(r)
	return out


## Düğme basışı (parmak indeksiyle). Kapı (gate) mantığı eski düğme sinyalleriyle aynı.
func _press_button(btn: HudTouchButton, index: int) -> void:
	if _btn_touch.has(index) or _btn_touch.values().has(btn):
		return
	var key := &""
	for k in _buttons_by_name:
		if _buttons_by_name[k] == btn:
			key = k
	match key:
		&"attack":
			if UiGate.blocks_combat():
				return
			MobileInputManager.press_attack()
		&"dash":
			if UiGate.blocks_combat():
				return
			MobileInputManager.press_dash()
		&"interact":
			if _action_drop:
				if UiGate.blocks_dialogue_advance() or UiGate.current_layer() == UiGate.Layer.JOURNAL or UiGate.current_layer() == UiGate.Layer.ENDING:
					return
				_action_pressed_attack = false
				MobileInputManager.press_interact()
			else:
				if UiGate.blocks_combat():
					return
				## İki eylemden yalnız biri, parmak bırakıldığında çalışır.
				_action_pressed_attack = true
				_sword_press_ms = Time.get_ticks_msec()
				_set_sword_charged(false)
		&"jump":
			if UiGate.blocks_movement():
				return
			MobileInputManager.press_jump(&"hud_jump")
		&"skill":
			if UiGate.blocks_combat():
				return
			MobileInputManager.press_skill()
		_:
			return
	_btn_touch[index] = btn
	btn.set_held(true)


## fire=false: iptal/arayüz yenileme bırakışı (dolmuş Ruh Kesimi ateşlenmez).
func _release_button(btn: HudTouchButton, fire: bool = true) -> void:
	btn.set_held(false)
	if btn == btn_attack:
		MobileInputManager.release_attack()
	elif btn == btn_dash:
		MobileInputManager.release_dash()
	elif btn == btn_interact:
		if _action_pressed_attack:
			if fire and not _action_drop and not UiGate.blocks_combat():
				if _has_soul_slash() and Time.get_ticks_msec() - _sword_press_ms >= SOUL_HOLD_MS:
					MobileInputManager.press_skill()
				else:
					MobileInputManager.press_attack()
					MobileInputManager.release_attack()
		else:
			MobileInputManager.release_interact()
		_action_pressed_attack = false
		_sword_press_ms = -1
		_set_sword_charged(false)
	elif btn == btn_jump:
		MobileInputManager.release_jump(&"hud_jump")


## Dokunuş bitti/iptal: o parmağın tuttuğu düğme ve joystick bırakılır (gate'ten bağımsız).
func _release_touch_index(index: int, fire: bool = true) -> void:
	if _btn_touch.has(index):
		var btn: HudTouchButton = _btn_touch[index]
		_btn_touch.erase(index)
		if is_instance_valid(btn):
			_release_button(btn, fire)
	var was_joy := (index == _joy_touch_index)
	_arrow_touches.erase(index)
	if was_joy:
		if _arrow_touches.is_empty():
			_release_joystick()
		else:
			_joy_touch_index = _arrow_touches.keys().back()
			_refresh_arrow_direction()
	elif not _arrow_touches.is_empty():
		_refresh_arrow_direction()
	var swiped := false
	if _swipes.has(index):
		swiped = _swipes[index][2]
		_swipes.erase(index)
		if swiped:
			MobileInputManager.release_dash()
	if _world_taps.has(index):
		var tap: Array = _world_taps[index]
		_world_taps.erase(index)
		if fire and not swiped and not was_joy and Time.get_ticks_msec() - int(tap[2]) <= TAP_MAX_MS:
			_resolve_world_tap(tap[0])


func _release_all_buttons() -> void:
	for idx in _btn_touch.keys():
		var btn: HudTouchButton = _btn_touch[idx]
		if is_instance_valid(btn):
			_release_button(btn, false)
	_btn_touch.clear()
	for idx in _swipes.keys():
		if _swipes[idx][2]:
			MobileInputManager.release_dash()
	_swipes.clear()
	_world_taps.clear()


## Beden sırttayken eylem düğmesi "Bırak" (el dokusu); aksi halde kılıç (+ kılıç bekleme halkası).
func _set_action_drop(v: bool) -> void:
	if v == _action_drop:
		return
	_action_drop = v
	btn_interact.texture_normal = _interact_tex if v else _attack_tex
	btn_interact.cooldown = 0.0 if v else maxf(_attack_cooldown, _skill_cooldown if _has_soul_slash() else 0.0)
	if _sword_charge_ring != null:
		_sword_charge_ring.queue_redraw()


func _has_soul_slash() -> bool:
	return bool(GameState.player_progress_knowledge.get("ability_soul_slash", false))


func _has_shadow_dash() -> bool:
	return bool(GameState.player_progress_knowledge.get("ability_shadow_dash", false))


func _setup_mobile_action_decorators() -> void:
	if btn_interact != null and btn_interact.get_node_or_null("SoulChargeRing") == null:
		_sword_charge_ring = Control.new()
		_sword_charge_ring.name = "SoulChargeRing"
		_sword_charge_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_sword_charge_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sword_charge_ring.draw.connect(_draw_sword_charge_ring)
		btn_interact.add_child(_sword_charge_ring)
	if btn_dash != null and btn_dash.get_node_or_null("DashCaption") == null:
		var cap := Label.new()
		cap.name = "DashCaption"
		cap.text = "Atıl"
		cap.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		cap.grow_horizontal = Control.GROW_DIRECTION_BOTH
		cap.offset_top = 1.0
		cap.offset_bottom = 14.0
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UiTheme.apply_outlined(cap, 9, true, Palette.IVORY)
		btn_dash.add_child(cap)


func _draw_sword_charge_ring() -> void:
	if _sword_charge_ring == null or _action_drop:
		return
	var sz := _sword_charge_ring.size
	if sz.x <= 4.0 or sz.y <= 4.0:
		return
	var c := sz * 0.5
	var r := minf(sz.x, sz.y) * 0.5 + 2.0
	if _sword_charge_ratio > 0.01:
		_sword_charge_ring.draw_arc(c, r, 0.0, TAU, 40, Color(Palette.VOID, 0.9), 5.5, false)
		var start := -PI * 0.5
		var end := start + TAU * _sword_charge_ratio
		var col := Palette.ATTENTION if _sword_charged else Palette.PALE_LILAC
		_sword_charge_ring.draw_arc(c, r, start, end, 48, col, 3.5, false)
		if _sword_charged:
			_sword_charge_ring.draw_arc(c, r + 3.0, 0.0, TAU, 40, Color(Palette.IVORY, 0.85), 1.5, false)
	elif _has_soul_slash():
		_sword_charge_ring.draw_arc(c, r, 0.0, TAU, 36, Color(Palette.PALE_LILAC, 0.35), 1.5, false)


func _check_soul_slash_tip() -> void:
	if not _has_soul_slash():
		return
	if not (_touch_seen or MobileInputManager.is_touch_ui()):
		return
	if bool(GameState.player_progress_knowledge.get("soul_slash_touch_tip_shown", false)):
		return
	GameState.player_progress_knowledge["soul_slash_touch_tip_shown"] = true
	queue_toast(TOAST_SOUL_SLASH_MOBILE, 3.5)


func _set_sword_charged(v: bool) -> void:
	if v and not _sword_charged:
		MobileInputManager.haptic(&"ui")
	_sword_charged = v
	if not v:
		_sword_charge_ratio = 0.0
		btn_interact.charge_tint = Color.WHITE
	if _sword_charge_ring != null:
		_sword_charge_ring.queue_redraw()


## Kılıç basılı tutuluyor: Ruh Kesimi dolumu (düğme morumsu parlar + şarj halkası dolar; dolunca tam parlak + titreşim).
func _tick_sword_charge() -> void:
	if not _action_pressed_attack or not _has_soul_slash():
		if _sword_charge_ratio > 0.0:
			_sword_charge_ratio = 0.0
			if _sword_charge_ring != null:
				_sword_charge_ring.queue_redraw()
		return
	var k := clampf(float(Time.get_ticks_msec() - _sword_press_ms) / float(SOUL_HOLD_MS), 0.0, 1.0)
	_sword_charge_ratio = k
	if k >= 1.0 and not _sword_charged:
		_set_sword_charged(true)
	var tint: Color = SOUL_CHARGE_TINT if _sword_charged else Color.WHITE.lerp(SOUL_CHARGE_TINT, k * 0.55)
	btn_interact.charge_tint = Color(tint, 1.0)
	if _sword_charge_ring != null:
		_sword_charge_ring.queue_redraw()


## Ekran noktasının altındaki etkileşim nesnesi (menzildeki adaylar + parlayan tüm nesneler).
## Hedefin görsel dikdörtgeni ~9 mm'lik dokunma payıyla büyütülür; en yakın kazanır, eşitlikte menzildeki.
func _world_tap_target(screen_pos: Vector2) -> Node2D:
	if UiGate.current_layer() != UiGate.Layer.NONE or DialogueManager.is_open or UiGate.blocks_movement():
		return null
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not player.has_method("get_interaction_candidates"):
		return null
	var ct := get_viewport().get_canvas_transform()
	var zoom := maxf(absf(ct.get_scale().x), 0.01)
	var world: Vector2 = ct.affine_inverse() * screen_pos
	var pad := get_viewport().get_visible_rect().size.y * TAP_PAD_FRAC / zoom
	var pool: Array = []
	if player.has_method("is_carrying") and player.is_carrying():
		pool.append(player.get_interaction_target())
	else:
		pool.append_array(player.get_interaction_candidates())
		for g in get_tree().get_nodes_in_group(&"interact_glow"):
			var p := g.get_parent()
			if p is Node2D and not pool.has(p):
				pool.append(p)
	var best: Node2D = null
	var best_d := INF
	var best_c := INF
	for n in pool:
		if not (n is Node2D) or not is_instance_valid(n) or not n.is_visible_in_tree() or not n.can_process():
			continue
		if not _is_in_active_room(n):
			continue
		if n.has_method("can_interact") and not bool(n.call("can_interact")):
			continue
		if player.has_method("is_interaction_suppressed") and player.is_interaction_suppressed(n):
			continue
		var r := _tap_rect(n)
		var d := _rect_distance(r, world)
		if d > pad:
			continue
		## Üst üste binen nesneler (ikisi de 0 uzaklık): merkezi dokunuşa en yakın olan kazanır.
		var c := r.get_center().distance_to(world)
		if d < best_d - 0.5 or (absf(d - best_d) <= 0.5 and c < best_c):
			best_d = d
			best_c = c
			best = n
	return best


func _is_in_active_room(n: Node) -> bool:
	var active_id: StringName = RoomManager.get_active_room_id()
	if active_id == &"":
		return true
	var p: Node = n
	while p != null:
		if "room_id" in p:
			return StringName(p.get("room_id")) == active_id
		p = p.get_parent()
	return true


static func _rect_distance(r: Rect2, p: Vector2) -> float:
	var cp := Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))
	return cp.distance_to(p)


## Nesnenin dünya-uzayı görsel dikdörtgeni: ilk görünür AnimatedSprite2D / dokulu Sprite2D (hale hariç).
static func _tap_rect(n: Node2D) -> Rect2:
	for c in n.get_children():
		if c is AnimatedSprite2D and (c as AnimatedSprite2D).visible and (c as AnimatedSprite2D).sprite_frames:
			var a := c as AnimatedSprite2D
			var tex: Texture2D = a.sprite_frames.get_frame_texture(a.animation, a.frame)
			if tex != null:
				var sz := tex.get_size()
				var pos := (-sz * 0.5 if a.centered else Vector2.ZERO) + a.offset
				return _with_name_label(n, a.get_global_transform() * Rect2(pos, sz))
	for c in n.get_children():
		if c is Sprite2D and (c as Sprite2D).visible and (c as Sprite2D).texture and c.name != InteractGlowLib.NODE_NAME:
			var s := c as Sprite2D
			return _with_name_label(n, s.get_global_transform() * s.get_rect())
	return _with_name_label(n, Rect2(n.global_position + Vector2(-12.0, -28.0), Vector2(24.0, 28.0)))


## Nesne hedefken üstünde yüzen isim etiketi de dokunma alanına katılır (nesne düğme arkasındaysa ismine dokunulur).
static func _with_name_label(n: Node2D, r: Rect2) -> Rect2:
	var lbl := n.get_node_or_null(NodePath(InteractGlowLib.LABEL_NAME)) as Control
	if lbl != null and lbl.visible and lbl.modulate.a > 0.1 and lbl.size.x > 0.0:
		return r.merge(lbl.get_global_rect())
	return r


## Dokunulan nesne menzildeyse kullanılır (oyuncu ona döner); değilse "Yaklaşmalıyım" (otomatik yürüme yok).
func _resolve_world_tap(t) -> void:
	if not (t is Node2D) or not is_instance_valid(t):
		return
	if UiGate.current_layer() != UiGate.Layer.NONE or DialogueManager.is_open:
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not player.has_method("interact_with"):
		return
	var carrying: bool = player.has_method("is_carrying") and player.is_carrying()
	if carrying:
		if t == player.get_interaction_target():
			player.interact_with(t)
			_hint_tick = 0.0
		return
	if player.get_interaction_candidates().has(t):
		var dx: float = (t as Node2D).global_position.x - player.global_position.x
		if player.has_method("face_direction") and absf(dx) > 4.0 and not bool(player.get("_input_locked")):
			player.face_direction(signf(dx))
		player.interact_with(t)
	else:
		_far_hint_until = Time.get_ticks_msec() + 1400
	_hint_tick = 0.0


func _in_swipe_zone(screen_pos: Vector2) -> bool:
	var bounds := safe_area.get_global_rect()
	return bounds.has_point(screen_pos) and screen_pos.x > bounds.get_center().x


## Sağ yarıda hızlı yatay kaydırma = Atıl (kaydırma yönüne). Pencere aşılırsa başlangıç kayar.
func _update_swipe(event: InputEventScreenDrag) -> void:
	var s: Array = _swipes[event.index]
	if s[2]:
		return
	var now := Time.get_ticks_msec()
	if now - int(s[1]) > SWIPE_WINDOW_MS:
		_swipes[event.index] = [event.position, now, false]
		return
	var d: Vector2 = event.position - (s[0] as Vector2)
	if absf(d.x) < SWIPE_MIN * GameSettings.button_scale() or absf(d.x) < absf(d.y) * 1.3:
		return
	if UiGate.blocks_combat() or DialogueManager.is_open:
		return
	s[2] = true
	_world_taps.erase(event.index)
	var pl := get_tree().get_first_node_in_group("player")
	if pl and pl.has_method("set_swipe_dash_dir"):
		pl.set_swipe_dash_dir(signf(d.x))
	elif pl and pl.has_method("face_direction") and absf(MobileInputManager.get_move_axis().x) < 0.1:
		pl.face_direction(signf(d.x))
	MobileInputManager.press_dash()


func _button_at(pos: Vector2) -> HudTouchButton:
	var best: HudTouchButton = null
	var best_d := INF
	for k in _buttons_by_name:
		var b: HudTouchButton = _buttons_by_name[k]
		if not b.is_visible_in_tree() or not buttons_root.visible:
			continue
		var d := b.hit_distance(pos)
		if d >= 0.0 and d < best_d:
			best_d = d
			best = b
	return best


## HUD dışından (oynanış) çağrılır: 1.0 = bekleme başladı, 0.0 = hazır.
## Adlar: attack, dash, interact, jump, skill
func set_button_cooldown(button_name: StringName, ratio: float) -> void:
	var key := StringName(String(button_name).to_lower())
	var b: HudTouchButton = _buttons_by_name.get(key)
	if b:
		b.cooldown = ratio
	if key == &"attack":
		_attack_cooldown = ratio
	elif key == &"dash":
		btn_jump.dash_cooldown = 0.0 if btn_dash.visible else ratio
	elif key == &"skill":
		_skill_cooldown = ratio
	if (key == &"attack" or key == &"skill") and not _action_drop:
		btn_interact.cooldown = maxf(_attack_cooldown, _skill_cooldown if _has_soul_slash() else 0.0)


func _input(event: InputEvent) -> void:
	if TestMode.owns_touch(event): return
	if UiGate.is_cutscene():
		return # Atlamayı sinematik yönetir. Gate açılırken tutulan tüm girişler bırakıldı.
	# Dokunmatikte motor her dokunuşa ek bir "taklit fare" olayı üretir. Aynı dokunuş iki kez
	# işlenirse diyaloğu kapatan dokunuş joystick'i de başlatıyordu (kendi kendine koşma).
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch and not _touch_seen:
		_touch_seen = true
		_update_control_visibility()
	# Bırakmalar her koşulda işlenir (kapı değişse bile takılı giriş kalmasın).
	if event is InputEventScreenTouch and (not event.pressed or event.canceled):
		_release_touch_index(event.index, not event.canceled)
		return
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not (event as InputEventMouseButton).pressed:
		_release_touch_index(0)
		return
	if _seal_waiting:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode >= KEY_0 and event.keycode <= KEY_9:
				_seal_press(str(event.keycode - KEY_0))
			elif event.keycode == KEY_BACKSPACE:
				_seal_press("Sil")
			elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				_seal_press("OK")
			elif event.keycode == KEY_ESCAPE:
				cancel_seal_code()
			get_viewport().set_input_as_handled()
		return
	if UiGate.blocks_dialogue_advance():
		return
	## Seçici açıkken Tab sıradaki nesneye geçer.
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_TAB 			and _chooser != null and _chooser.visible and not DialogueManager.is_open:
		var pl := get_tree().get_first_node_in_group("player")
		if pl and pl.has_method("cycle_interaction"):
			pl.cycle_interaction()
			_hint_tick = 0.0
		get_viewport().set_input_as_handled()
		return
	if DialogueManager.is_open and DialogueManager.has_choices():
		## Seçim açıkken: yukarı/aşağı vurgu, panel dokunuşu yok (butonlar kendi basışını alır).
		if event.is_action_pressed("ui_up"):
			DialogueManager.move_choice(-1)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_down"):
			DialogueManager.move_choice(1)
			get_viewport().set_input_as_handled()
			return
		if event is InputEventScreenTouch or event is InputEventMouseButton:
			return
	if UiGate.current_layer() == UiGate.Layer.DEATH:
		# Ölüm sahnesi: joystick/düğme yok; yalnız yas/uyanış diyaloğu dokunuşla geçilebilir.
		if DialogueManager.is_open and _is_advance_press(event):
			DialogueManager.advance()
			get_viewport().set_input_as_handled()
		return
	if UiGate.blocks_movement() and not DialogueManager.is_open:
		# Günlük/final: joystick yakalama yok
		if event is InputEventScreenTouch or event is InputEventScreenDrag:
			return
	if DialogueManager.is_open and event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and not _is_in_joystick_zone(st.position) and _button_at(st.position) == null:
			# v1.20.6: ekranın herhangi bir yerine dokunuş -> devam (joystick/düğme hariç)
			DialogueManager.advance()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if DialogueManager.is_open and mb.pressed and not _is_in_joystick_zone(mb.position) and _button_at(mb.position) == null:
			DialogueManager.advance()
			get_viewport().set_input_as_handled()
			return
		var fake := InputEventScreenTouch.new()
		fake.pressed = mb.pressed
		fake.position = mb.position
		fake.index = 0
		_handle_touch(fake)
	elif event is InputEventMouseMotion and _joy_active and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var drag := InputEventScreenDrag.new()
		drag.position = (event as InputEventMouseMotion).position
		drag.index = 0
		_handle_drag(drag)


func _in_float_zone(screen_pos: Vector2) -> bool:
	var bounds := safe_area.get_global_rect()
	return bounds.has_point(screen_pos) and screen_pos.x < bounds.get_center().x and screen_pos.y > bounds.get_center().y


func _is_in_joystick_zone(screen_pos: Vector2) -> bool:
	if not joystick_root.is_visible_in_tree():
		return false
	match GameSettings.touch_layout:
		GameSettings.TouchLayout.FLOATING:
			return _in_float_zone(screen_pos)
		GameSettings.TouchLayout.ARROWS:
			return _direction_at(screen_pos) != 0
	var center := joystick_base.get_global_rect().get_center()
	return center.distance_to(screen_pos) <= _joy_accept


func _setup_direction_buttons() -> void:
	for direction in [&"left", &"right"]:
		var arrow := HudTouchButton.new()
		arrow.glyph = direction
		joystick_root.add_child(arrow)
		_arrows.append(arrow)


func _direction_at(screen_pos: Vector2) -> int:
	## Basılı ok küçülerek çizilir; dokunma alanı küçülmesin.
	var local: Vector2 = joystick_root.get_global_transform().affine_inverse() * screen_pos
	for i in _arrows.size():
		if Rect2(_arrows[i].position, _arrows[i].size).has_point(local):
			return -1 if i == 0 else 1
	return 0


func _set_arrow_direction(direction: int) -> void:
	_arrows[0].set_held(direction < 0)
	_arrows[1].set_held(direction > 0)
	MobileInputManager.set_move_vector(Vector2(float(direction), 0.0))


## En son basılan ve hâlâ bir okun üstünde duran parmak yönü belirler; okun dışına kayan parmak ötekini susturmaz.
func _refresh_arrow_direction() -> void:
	var touches: Array = _arrow_touches.values()
	touches.reverse()
	for at: Vector2 in touches:
		var direction := _direction_at(at)
		if direction != 0:
			_set_arrow_direction(direction)
			return
	_set_arrow_direction(0)


func _is_in_dialogue_zone(screen_pos: Vector2) -> bool:
	if not dialogue_panel.visible:
		return false
	var r := dialogue_panel.get_global_rect()
	return r.has_point(screen_pos)


## Yüzen mod: joystick tabanını dokunuş noktasına taşı (güvenli alan içinde tut).
func _recenter_joystick(screen_pos: Vector2) -> void:
	var bounds := safe_area.get_global_rect().grow(-_joy_radius)
	var target := Vector2(
		clampf(screen_pos.x, bounds.position.x, maxf(bounds.position.x, bounds.end.x)),
		clampf(screen_pos.y, bounds.position.y, maxf(bounds.position.y, bounds.end.y)))
	# Yüzen taban orta çizgiye yaklaşırken çipi ezmesin. Girdi başlangıcı parmakta kalır.
	var max_center := buttons_root.global_position.x + btn_interact.position.x - 2.0 * PROMPT_GAP - PROMPT_MIN_WIDTH - _joy_radius
	target.x = clampf(target.x, bounds.position.x, maxf(bounds.position.x, max_center))
	var center_local: Vector2 = joystick_base.position + joystick_base.size * 0.5
	joystick_root.global_position = target - center_local
	_fit_touch_prompts()


func _restore_joystick_home() -> void:
	joystick_root.offset_left = _joy_home.x
	joystick_root.offset_top = _joy_home.y
	joystick_root.offset_right = _joy_home.z
	joystick_root.offset_bottom = _joy_home.w
	_fit_touch_prompts()


func _is_advance_press(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).pressed
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		return mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	return false


func _handle_touch(event: InputEventScreenTouch) -> void:
	if not event.pressed or event.canceled:
		_release_touch_index(event.index, not event.canceled)
		return
	var btn := _button_at(event.position)
	if btn != null:
		_press_button(btn, event.index)
		return
	if _chooser_hit(event.position) or _hint_chip_hit(event.position):
		get_viewport().set_input_as_handled()
		return
	## Günlük düğmesinden başlayan kaydırma atılma sayılmaz; dokunuşu düğmenin kendisi işler.
	if btn_journal.is_visible_in_tree() and btn_journal.get_global_rect().has_point(event.position):
		return
	## Nesneye dokunuş: bırakışta (kaydırma/sürükleme olmadıysa) etkileşim. Sabit joystick/ok tuşu üstü hariç.
	var on_fixed_stick := GameSettings.touch_layout != GameSettings.TouchLayout.FLOATING and _is_in_joystick_zone(event.position)
	if not on_fixed_stick:
		var tap_target := _world_tap_target(event.position)
		if tap_target != null:
			_world_taps[event.index] = [tap_target, event.position, Time.get_ticks_msec()]
	if not _is_in_joystick_zone(event.position) and _in_swipe_zone(event.position) \
			and not UiGate.blocks_combat() and not DialogueManager.is_open:
		_swipes[event.index] = [event.position, Time.get_ticks_msec(), false]
		return
	if UiGate.blocks_movement() or not _is_in_joystick_zone(event.position):
		return
	var arrows := GameSettings.touch_layout == GameSettings.TouchLayout.ARROWS
	if _joy_active and not arrows:
		return
	## Hareket parmağı (yüzen joystick dahil) yanlışlıkla dünya nesnesini tetiklemesin (FA2-009).
	_world_taps.erase(event.index)
	_joy_active = true
	_joy_touch_index = event.index
	if arrows:
		_arrow_touches.erase(event.index)
		_arrow_touches[event.index] = event.position
		_set_arrow_direction(_direction_at(event.position))
		return
	_joy_input_origin = joystick_base.get_global_rect().get_center()
	if GameSettings.touch_layout == GameSettings.TouchLayout.FLOATING:
		_joy_input_origin = event.position
		_recenter_joystick(event.position)
	_update_joy(event.position)


func _handle_drag(event: InputEventScreenDrag) -> void:
	## Parmak kaydıysa dokunuş değil: nesne etkileşimi iptal.
	if _world_taps.has(event.index) and (event.position - (_world_taps[event.index][1] as Vector2)).length() > TAP_SLOP * GameSettings.button_scale():
		_world_taps.erase(event.index)
	if _swipes.has(event.index):
		_update_swipe(event)
		return
	if _arrow_touches.has(event.index):
		_arrow_touches[event.index] = event.position
		if _joy_active and not UiGate.blocks_movement() and GameSettings.touch_layout == GameSettings.TouchLayout.ARROWS:
			_refresh_arrow_direction()
			return
	## Kapıdan geçerken basılı kalan parmak: joystick parmağın durduğu yerde yeniden doğar.
	if not _joy_active and GameSettings.touch_layout == GameSettings.TouchLayout.FLOATING and not UiGate.blocks_movement() \
			and joystick_root.visible and not _btn_touch.has(event.index) and _is_in_joystick_zone(event.position):
		_joy_active = true
		_joy_touch_index = event.index
		_joy_input_origin = event.position
		_recenter_joystick(event.position)
	if not _joy_active or event.index != _joy_touch_index:
		return
	if UiGate.blocks_movement():
		_release_joystick()
		return
	if GameSettings.touch_layout == GameSettings.TouchLayout.ARROWS:
		_set_arrow_direction(_direction_at(event.position))
	else:
		_update_joy(event.position)


func _update_joy(screen_pos: Vector2) -> void:
	var displacement := (screen_pos - _joy_input_origin) / _joy_radius
	# A vertical swipe never weakens or steers horizontal movement.
	var horizontal := signf(displacement.x) * remap(clampf(absf(displacement.x), JOY_DEADZONE, 1.0), JOY_DEADZONE, 1.0, 0.0, 1.0)
	var up := clampf(-displacement.y, 0.0, 1.0) if GameSettings.touch_up_to_jump else 0.0
	var jump_threshold := JOY_JUMP_RELEASE if _joy_jump else JOY_JUMP_START
	_set_joystick_jump(up >= jump_threshold)
	var thumb_offset := Vector2(horizontal, -up).limit_length(1.0) * _joy_radius * 0.68
	var center := joystick_base.position + joystick_base.size * 0.5
	joystick_thumb.position = center + thumb_offset - joystick_thumb.size * 0.5
	MobileInputManager.set_move_vector(Vector2(horizontal, 0.0))


func _set_joystick_jump(active: bool) -> void:
	if _joy_jump == active:
		return
	_joy_jump = active
	if active:
		MobileInputManager.press_jump(&"joystick")
	else:
		MobileInputManager.release_jump(&"joystick")


func _release_joystick() -> void:
	_joy_active = false
	_joy_touch_index = -1
	_arrow_touches.clear()
	_set_joystick_jump(false)
	if not _arrows.is_empty():
		_set_arrow_direction(0)
	if joystick_base and joystick_thumb:
		var center := joystick_base.position + joystick_base.size * 0.5
		joystick_thumb.position = center - joystick_thumb.size * 0.5
	if joystick_root:
		_restore_joystick_home()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		_release_joystick()
		_release_all_buttons()


## Buton boyutu ayarı (%80..%120): düğmeler sağ-alt köşeye, joystick sol-alt köşeye göre ölçeklenir;
## gerçek boyutlar değiştiği için dokunma alanı ve güvenli alan denetimi aynen çalışır.
func apply_button_scale() -> void:
	if buttons_root == null or joystick_root == null or _btn_home.is_empty():
		return
	var s := GameSettings.button_scale()
	var cw := buttons_root.offset_right - buttons_root.offset_left
	var ch := buttons_root.offset_bottom - buttons_root.offset_top
	## Mevcut sağ-alt kümenin ölçek sınırı. Konuşma balonunun boyutu kontrollere yansımaz.
	var h_i: Vector4 = _btn_home[&"interact"]
	var room := safe_area.size.y + buttons_root.offset_top + ch - 191.0
	var cap := maxf(room / maxf(1.0, ch - h_i.y), 0.86)
	for bn in _buttons_by_name:
		var b: Control = _buttons_by_name[bn]
		var h: Vector4 = _btn_home[bn]
		var bs := s
		if bn == &"interact":
			bs = minf(s, cap)
			## Zıpla'nın soluna 8 birim boşlukla dizilir; bağlam ipucu yazısına (ortalı) taşmaz.
			var hj: Vector4 = _btn_home[&"jump"]
			var jump_left := cw - (cw - hj.x) * s
			var room_x := safe_area.size.x * 0.5 + buttons_root.offset_left + cw - 94.0
			bs = minf(bs, maxf((jump_left - 8.0 * s - cw + room_x) / maxf(1.0, h.z - h.x), 0.86))
			b.offset_right = minf(cw - (cw - h.z) * bs, jump_left - 8.0 * s)
			b.offset_left = b.offset_right - (h.z - h.x) * bs
			b.offset_top = ch - (ch - h.y) * bs
			b.offset_bottom = ch - (ch - h.w) * bs
			continue
		elif bn == &"dash":
			## Zıpla üstünde sabit dikey yığın: sağ-alt köşeye göre ölçeklenir.
			bs = s
		b.offset_left = cw - (cw - h.x) * bs
		b.offset_right = cw - (cw - h.z) * bs
		b.offset_top = ch - (ch - h.y) * bs
		b.offset_bottom = ch - (ch - h.w) * bs
	if _joy_active:
		_release_joystick()
	var js := JOY_BASE_SIZE * s
	var bottom := -JOY_MARGIN_Y
	_joy_home = Vector4(JOY_MARGIN_X, bottom - js, JOY_MARGIN_X + js, bottom)
	_restore_joystick_home()
	joystick_base.offset_left = 0.0
	joystick_base.offset_top = 0.0
	joystick_base.offset_right = js
	joystick_base.offset_bottom = js
	joystick_thumb.offset_left = js * 0.25
	joystick_thumb.offset_top = js * 0.25
	joystick_thumb.offset_right = js * 0.75
	joystick_thumb.offset_bottom = js * 0.75
	_joy_radius = JOY_RADIUS * s
	_joy_accept = JOY_ACCEPT * s
	var arrow_size := 60.0 * s
	for i in _arrows.size():
		_arrows[i].position = Vector2(i * (arrow_size + 8.0), js - arrow_size)
		_arrows[i].size = Vector2(arrow_size, arrow_size)
	_fit_touch_prompts()


## --- Hedef vurgusu (nabız) ---
var _obj_tween: Tween
var _obj_last_text: String = ""
var _obj_pulse_pending: bool = false
var _obj_session_pulsed: bool = false
var _obj_free_time: float = 0.0


func _can_pulse_objective() -> bool:
	return not _trial_active and UiGate.current_layer() == UiGate.Layer.NONE and not DialogueManager.is_open and not DeathManager.is_dying


## Hedef etiketi ~1.2 sn parlar + kısa titreşim. Önceki tween öldürülür.
func pulse_objective() -> void:
	if _objective == null:
		return
	if _obj_tween != null and _obj_tween.is_valid():
		_obj_tween.kill()
	_objective.modulate = Color(1.22, 1.12, 1.15, 1.0)
	_obj_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_obj_tween.tween_property(_objective, "modulate", Color.WHITE, 1.2)
	MobileInputManager.vibrate(15)
	_obj_pulse_pending = false


## Hedef metni gerçekten değiştiyse nabız: diyalog/sahne sürerken beklemeye alınır.
func _note_objective_text(text: String) -> void:
	var changed := _obj_last_text != "" and text != _obj_last_text
	_obj_last_text = text
	if changed:
		if _can_pulse_objective():
			pulse_objective()
		else:
			_obj_pulse_pending = true


func _tick_objective_pulse(delta: float) -> void:
	if not _can_pulse_objective():
		_obj_free_time = 0.0
		return
	_obj_free_time += delta
	if _obj_pulse_pending and _obj_free_time >= 0.5:
		pulse_objective()
	elif not _obj_session_pulsed and _obj_free_time >= 2.0:
		## Oturumda kontrol ilk kez oyuncudayken (yeni oyun/uyanış dahil) hedef bir kez vurgulanır.
		_obj_session_pulsed = true
		pulse_objective()


## --- Ölüm döngüsü yardımı ---
var _helper_label: Label
var _helper_tween: Tween


func _on_death_loop_helper(room_id: StringName) -> void:
	var hint := PuzzleManager.helper_hint_for_room(room_id)
	if hint == "":
		pulse_objective() ## odaya özel ipucu yok: hedefi nabızla yeniden göster
		return
	if _helper_label == null:
		_helper_label = Label.new()
		_helper_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		_helper_label.offset_left = -130.0
		_helper_label.offset_right = 130.0
		_helper_label.offset_top = -100.0
		_helper_label.offset_bottom = -58.0
		_helper_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_helper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_helper_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		_helper_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_helper_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UiTheme.apply_outlined(_helper_label, UiTheme.HINT, false, Palette.ROSE_BRONZE)
		safe_area.add_child(_helper_label)
	_helper_label.text = "Takıldın mı? Küçük bir ipucu:\n" + hint
	_helper_label.modulate.a = 1.0
	_helper_label.visible = true
	if _helper_tween != null and _helper_tween.is_valid():
		_helper_tween.kill()
	_helper_tween = create_tween()
	_helper_tween.tween_interval(7.0)
	_helper_tween.tween_property(_helper_label, "modulate:a", 0.0, 0.6)
	_helper_tween.tween_callback(func(): _helper_label.visible = false)


## --- Dokunmatik ilk açılış ipucu ---
func _refresh_objective_now(_room_id: StringName = &"") -> void:
	if _objective == null:
		return
	_objective.text = GameState.get_current_objective()
	_note_objective_text(_objective.text)
	_layout_objective_and_hint()
	_layout_objective_and_hint.call_deferred()


## Hedef 2 satira sarinca kontrol ipucunu altina iter (ust uste binmesin).
func _layout_objective_and_hint() -> void:
	if _objective == null or hint_label == null:
		return
	_fit_guidance_width()
	var lines: int = maxi(1, _objective.get_line_count())
	var h: float = float(lines * _objective.get_line_height()) + 4.0
	_objective.size = Vector2(_objective.size.x, h)
	hint_label.position.y = _objective.position.y + _objective.size.y + 2.0


## Hedef/ipucu yazısı her en-boy oranında güvenli alanın içinde kalır: sol >= 8, sağ günlük
## düğmesi ve lanet göstergesinin soluna kadar; dar ekranda genişlik daralır ve yazı sarılır.
const GUIDE_LEFT := 12.0
const GUIDE_MAX_W := 440.0
const GUIDE_RIGHT_RESERVE := 164.0
const TRIAL_MAX_W := 440.0


var _guide_fit_width: float = -1.0


func _fit_guidance_width() -> void:
	if _objective == null or safe_area == null:
		return
	## Yalnız güvenli alan genişliği değişince yeniden uygula (her karede değil).
	if is_equal_approx(_guide_fit_width, safe_area.size.x):
		return
	_guide_fit_width = safe_area.size.x
	var avail := safe_area.size.x - GUIDE_LEFT - GUIDE_RIGHT_RESERVE
	if avail <= 0.0:
		avail = GUIDE_MAX_W
	var w := clampf(avail, 120.0, GUIDE_MAX_W)
	if absf(_objective.size.x - w) > 0.5 or _objective.position.x != GUIDE_LEFT:
		_objective.position.x = GUIDE_LEFT
		_objective.size.x = w
	hint_label.position.x = GUIDE_LEFT
	hint_label.size.x = w
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fit_trial_strip()


func _fit_trial_strip() -> void:
	if _trial_strip == null or safe_area == null:
		return
	var sw := safe_area.size.x
	if sw <= 0.0:
		sw = 640.0
	var w := minf(sw - 24.0, clampf(sw - GUIDE_RIGHT_RESERVE * 2.0, 220.0, TRIAL_MAX_W))
	var half := roundf(w * 0.5)
	_trial_strip.offset_left = -half
	_trial_strip.offset_right = half


func _on_puzzle_solved_objective(_puzzle_id: StringName) -> void:
	_refresh_objective_now()


func _on_puzzle_live_changed(_puzzle_id: StringName, _live: bool) -> void:
	_refresh_objective_now()


func _on_corpses_changed_objective(_count: int) -> void:
	_refresh_objective_now()


const MULTI_WEIGHT_ROOMS := [&"decay_weight"]
var _live_hint_timer: SceneTreeTimer = null


func _needs_another_weight(puzzle_id: StringName) -> bool:
	var room_id := RoomManager.get_active_room_id()
	if room_id not in MULTI_WEIGHT_ROOMS:
		return false
	var list: Array = PuzzleManager.ROOM_PUZZLES.get(String(room_id), [])
	if list.size() < 2:
		return false
	for candidate in list:
		var other := StringName(String(candidate))
		if other != puzzle_id and not PuzzleManager.is_solved(other) and not PuzzleManager.is_live(other):
			return true
	return false


func _on_live_feedback(_puzzle_id: StringName, live: bool) -> void:
	## Odadan çıkarken basılı plaka kapanış sinyali yollar; ağaç dışında zamanlayıcı yok.
	if not live or hint_label == null or not is_inside_tree():
		return
	hint_label.text = "Bir ağırlık daha gerekiyor." if _needs_another_weight(_puzzle_id) else "Bir şey açıldı."
	hint_label.visible = true
	var t := get_tree().create_timer(2.5)
	_live_hint_timer = t
	await t.timeout
	## Yalnız en yeni zamanlayıcı satırı temizler.
	if t == _live_hint_timer and is_instance_valid(hint_label):
		_live_hint_timer = null
		_apply_default_hint()


func _setup_trial_strip() -> void:
	_trial_strip = PanelContainer.new()
	_trial_strip.name = "EchoTrial"
	_trial_strip.theme_type_variation = &"TrialStrip"
	_trial_strip.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_trial_strip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_trial_strip.offset_top = 44
	_trial_strip.offset_bottom = 44
	_trial_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trial_strip.hide()
	safe_area.add_child(_trial_strip)
	_fit_trial_strip()
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 1)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trial_strip.add_child(column)
	_trial_timer = Label.new()
	_trial_sequence = Label.new()
	for line in [_trial_timer, _trial_sequence]:
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(line)
	UiTheme.apply_label(_trial_timer, 14, true)
	_trial_timer.add_theme_color_override("font_color", Palette.ROSE_BRONZE)
	UiTheme.apply_label(_trial_sequence, 13)
	_trial_sequence.add_theme_color_override("font_color", Palette.IVORY)


func show_echo_trial(timer_text: String, sequence: String) -> void:
	_trial_timer.text = timer_text
	_trial_sequence.text = sequence
	_fit_trial_strip()
	if not _trial_active:
		_trial_active = true
		_update_guidance_visibility()


func clear_echo_trial() -> void:
	_trial_active = false
	_update_guidance_visibility()


func _update_guidance_visibility() -> void:
	if not _objective:
		return
	var playable := UiGate.current_layer() == UiGate.Layer.NONE and not dialogue_panel.visible
	_soul_label.visible = false
	_trial_strip.visible = playable and _trial_active
	_objective.visible = playable and not _trial_active and not _objective.text.is_empty()
	var early_rooms: bool = GameState.player_progress_knowledge.get("rooms_visited", []).size() <= 2
	hint_label.visible = _objective.visible and (_live_hint_timer != null or (early_rooms and not (_touch_seen or MobileInputManager.is_touch_ui())))


func notification_top() -> float:
	var bottom := 76.0
	for item in [_objective, hint_label, _trial_strip]:
		if item.visible:
			bottom = maxf(bottom, item.position.y + item.size.y)
	return bottom + 10.0


func _setup_guidance() -> void:
	_setup_trial_strip()
	_objective = Label.new()
	_objective.position = Vector2(12, 44)
	_objective.size = Vector2(440, 32)
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.apply_outlined(_objective, UiTheme.HINT, false, Palette.IVORY)
	var scrim := StyleBoxFlat.new()
	scrim.bg_color = Color("#09060A", 0.52)
	scrim.expand_margin_left = 4.0
	scrim.expand_margin_right = 4.0
	_objective.add_theme_stylebox_override("normal", scrim)
	safe_area.add_child(_objective)
	_context_hint = Label.new()
	# Alt orta: anchor ile ortali (genis ekranda da ortada).
	_context_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_context_hint.offset_left = -220.0
	_context_hint.offset_right = 220.0
	_context_hint.offset_top = -52.0
	_context_hint.offset_bottom = -16.0
	_context_hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_context_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_context_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_context_hint.clip_text = false
	_context_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.apply_outlined(_context_hint, UiTheme.BODY, true)
	safe_area.add_child(_context_hint)
	_setup_hint_chip()
	_chooser = VBoxContainer.new()
	_chooser.name = "InteractChooser"
	_chooser.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_chooser.offset_left = -150.0
	_chooser.offset_right = 150.0
	_chooser.offset_top = -14.0
	_chooser.offset_bottom = -14.0
	_chooser.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_chooser.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_chooser.add_theme_constant_override("separation", 2)
	_chooser.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chooser.visible = false
	safe_area.add_child(_chooser)
	_soul_label = Label.new()
	_soul_label.name = "SoulCounter"
	_soul_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_soul_label.offset_left = -210
	_soul_label.offset_right = -84
	_soul_label.offset_top = 5
	_soul_label.offset_bottom = 23
	_soul_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_soul_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_soul_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.apply_outlined(_soul_label, 12, false, Palette.PALE_LILAC)
	_soul_label.visible = false
	safe_area.add_child(_soul_label)
	GameState.room_changed.connect(_refresh_souls)
	SoulManager.souls_changed.connect(_refresh_souls)
	SaveManager.game_loaded.connect(_refresh_souls)
	_refresh_souls()
	_refresh_objective_now()


func _refresh_souls(_arg: Variant = null) -> void:
	if _soul_label == null:
		return
	## Sağ üst Ruhlar sayacı kaldırıldı (node gizli ve temiz kalır).
	_soul_label.text = ""
	_soul_label.visible = false
	_update_guidance_visibility()
	_fit_room_header()


func _process(delta: float) -> void:
	if _objective == null:
		return
	var playable := UiGate.current_layer() == UiGate.Layer.NONE
	_update_guidance_visibility()
	_context_hint.visible = playable
	_tick_sword_charge()
	_tick_control_fade(delta)
	if dialogue_panel.visible:
		var player := _dialogue_player_rect()
		if player.has_area() and Rect2(dialogue_panel.position, dialogue_panel.size).intersects(player):
			var old_pos := dialogue_panel.position
			_place_dialogue_panel()
			if old_pos != dialogue_panel.position:
				_place_choice_box()
	if not playable:
		_hide_chooser()
		_set_hint_chip(null)
	if _helper_label != null:
		_helper_label.visible = _helper_label.visible and playable
	_fit_guidance_width()
	_tick_objective_pulse(delta)
	_tick_toasts(delta, playable)
	_badge_tick -= delta
	if _badge_tick <= 0.0:
		_badge_tick = 0.4
		_refresh_journal_badge()
	_hint_tick -= delta
	if _hint_tick > 0.0 or not playable:
		return
	_hint_tick = 0.15
	var obj_text := GameState.get_current_objective()
	if obj_text != _objective.text:
		_objective.text = obj_text
		_note_objective_text(obj_text)
		_layout_objective_and_hint()
	_refresh_interaction_hints()


func _bind_hint_keeper() -> void:
	var keeper := get_tree().get_first_node_in_group("keeper")
	if keeper == _hint_keeper:
		return
	if is_instance_valid(_hint_keeper):
		_hint_keeper.mode_changed.disconnect(_on_hint_keeper_mode_changed)
	_hint_keeper = keeper
	if keeper != null:
		keeper.mode_changed.connect(_on_hint_keeper_mode_changed)


func _on_hint_keeper_mode_changed(mode: int) -> void:
	if mode not in [_hint_keeper.Mode.COMBAT, _hint_keeper.Mode.INTERVENE]:
		return
	## 150 ms yenileme aralığını beklemeden zorunlu hedefleri yeniden seç.
	if UiGate.current_layer() == UiGate.Layer.NONE:
		_refresh_interaction_hints()
	else:
		_hide_chooser()
		_set_hint_chip(null)


func _refresh_interaction_hints() -> void:
	var player := get_tree().get_first_node_in_group("player")
	_context_hint.text = ""
	var touch_hint: bool = _touch_seen or MobileInputManager.is_touch_ui()
	var cands: Array = []
	var target: Node2D = null
	if player and player.has_method("get_interaction_target"):
		target = player.get_interaction_target()
		if target and player.has_method("get_interaction_candidates"):
			cands = player.get_interaction_candidates()
	var chip_target: Node2D = null
	if cands.size() >= 2 and cands.has(target):
		_refresh_chooser(cands, target, touch_hint)
	else:
		_hide_chooser()
		if target:
			## Dokunmatikte hedef adı dokunulabilir çipte (el simgesi); klavyede yüzen etiketle çift yazıyı önle.
			if touch_hint:
				chip_target = target
			elif target.is_in_group("echo_altar"):
				_context_hint.text = ""
			elif _has_world_label(target):
				_context_hint.text = "E · Etkileş"
			else:
				_context_hint.text = "E · " + _target_label(target)
	## Beden sırttayken kılıç düğmesi "Bırak" olur.
	_set_action_drop(player != null and player.has_method("is_carrying") and player.is_carrying())
	if Time.get_ticks_msec() < _far_hint_until:
		_context_hint.text = FAR_HINT_TEXT
		chip_target = null
	_set_hint_chip(chip_target)


func _has_world_label(target: Node2D) -> bool:
	if target == null:
		return false
	var nl := target.get_node_or_null(NodePath(InteractGlowLib.LABEL_NAME)) as Control
	if nl != null and nl.visible and nl.modulate.a > 0.1:
		return true
	var dl := target.get_node_or_null("DoorLabel") as Control
	if dl != null and dl.visible:
		return true
	return false


func _target_label(target: Node2D) -> String:
	var target_name := InteractGlowLib.label_for(target)
	if target_name == "İncele" or target.has_method("apply_push"):
		target_name = _friendly_target(String(target.name))
	return target_name


## Seçici satırlarını yeniden kur: seçili satır parlak ve "Dokun ·" önekli, diğerleri soluk.
func _refresh_chooser(cands: Array, selected: Node2D, touch_hint: bool) -> void:
	var list: Array = cands.slice(0, CHOOSER_MAX)
	if not list.has(selected):
		list[list.size() - 1] = selected
	_chooser_targets = list
	var labels := list.map(_target_label)
	while _chooser.get_child_count() < list.size():
		_chooser.add_child(_make_chooser_row())
	for i in _chooser.get_child_count():
		var row := _chooser.get_child(i) as PanelContainer
		if i >= list.size():
			row.visible = false
			continue
		row.visible = true
		var on: bool = list[i] == selected
		var lbl := row.get_child(0) as Label
		var key := ("Dokun · " if touch_hint else "E · ") if on else ""
		var title: String = labels[i]
		if labels.count(title) > 1:
			var ordinal := 0
			for j in list.size():
				if labels[j] == title and list[j].get_instance_id() < list[i].get_instance_id():
					ordinal += 1
			title += " " + ["I", "II", "III"][ordinal]
		lbl.text = ("▸ " if on else "   ") + key + title
		lbl.add_theme_color_override("font_color", Palette.IVORY if on else Palette.PALE_LILAC)
		row.theme_type_variation = &"Chosen" if on else &"Chooser"
	_chooser.visible = true
	_fit_touch_prompts()


func _make_chooser_row() -> PanelContainer:
	var row := PanelContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UiTheme.apply_outlined(lbl, UiTheme.HINT, false)
	row.add_child(lbl)
	return row


func _hide_chooser() -> void:
	if _chooser != null and _chooser.visible:
		_chooser.visible = false
	_chooser_targets = []


## Seçici satırına dokunuş: o nesneyi seç ve kullan. Dokunuş joystick'e gitmez.
func _chooser_hit(pos: Vector2) -> bool:
	if _chooser == null or not _chooser.visible or UiGate.current_layer() != UiGate.Layer.NONE:
		return false
	for i in mini(_chooser_targets.size(), _chooser.get_child_count()):
		var row := _chooser.get_child(i) as Control
		if row.visible and row.get_global_rect().grow(2.0).has_point(pos):
			var t: Node2D = _chooser_targets[i]
			var player := get_tree().get_first_node_in_group("player")
			if is_instance_valid(t) and player and player.has_method("interact_with"):
				player.interact_with(t)
				_hint_tick = 0.0
			return true
	return false


## Alt orta hedef çipi: koyu zemin + kızıl çerçeve + el simgesi = "buna dokunabilirsin".
func _setup_hint_chip() -> void:
	_hint_chip = PanelContainer.new()
	_hint_chip.name = "TargetChip"
	_hint_chip.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint_chip.offset_left = 0.0
	_hint_chip.offset_right = 0.0
	_hint_chip.offset_top = -18.0
	_hint_chip.offset_bottom = -18.0
	_hint_chip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint_chip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_chip.theme_type_variation = &"TargetChip"
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	_hint_chip.add_child(row)
	var icon := TextureRect.new()
	icon.name = "Hand"
	icon.texture = _interact_tex
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(26, 26)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	_hint_chip_label = Label.new()
	_hint_chip_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_chip_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_chip_label.clip_text = true
	_hint_chip_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hint_chip_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiTheme.apply_outlined(_hint_chip_label, UiTheme.BODY, false, Palette.IVORY)
	row.add_child(_hint_chip_label)
	_hint_chip.visible = false
	safe_area.add_child(_hint_chip)


## Basış animasyonunun ölçeklediği görsel yerine düğmenin sabit yuvasını kullan.
func _fit_touch_prompts() -> void:
	if _chooser == null or _hint_chip == null:
		return
	var left := 0.0
	var right := safe_area.size.x
	if _touch_seen or MobileInputManager.is_touch_ui():
		left = joystick_root.position.x + joystick_root.size.x
		if GameSettings.touch_layout == GameSettings.TouchLayout.ARROWS and not _arrows.is_empty():
			var arrow := _arrows.back() as Control
			left = joystick_root.position.x + arrow.position.x + arrow.size.x
		left += PROMPT_GAP
		right = buttons_root.position.x + btn_interact.position.x - PROMPT_GAP
	var available := maxf(0.0, right - left)
	var center := safe_area.size.x * 0.5
	var width := minf(300.0, available)
	_chooser.offset_left = clampf(center - width * 0.5, left, right - width) - center
	_chooser.offset_right = _chooser.offset_left + width
	if _hint_chip.visible:
		var font := _hint_chip_label.get_theme_font("font")
		var font_size := _hint_chip_label.get_theme_font_size("font_size")
		var text_width := font.get_string_size(_hint_chip_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		width = minf(available, _hint_chip.get_combined_minimum_size().x + ceilf(text_width))
		_hint_chip.offset_left = clampf(center - width * 0.5, left, right - width) - center
		_hint_chip.offset_right = _hint_chip.offset_left + width


## Çipi hedefe göre göster/gizle; yeni hedef gelince iki kez parlayıp "dokun" der.
func _set_hint_chip(t: Node2D) -> void:
	if _hint_chip == null:
		return
	_hint_chip_target = t
	if t == null:
		_hint_chip.visible = false
		_hint_chip_text = ""
		return
	var txt := _target_label(t)
	if t.is_in_group("blood_thorn") and _has_world_label(t):
		txt = "Dikene dokun"
	if txt != _hint_chip_text or not _hint_chip.visible:
		_hint_chip_label.text = txt
		_hint_chip_text = txt
		_hint_chip.visible = true
		_fit_touch_prompts()
		if _hint_chip_tween != null and _hint_chip_tween.is_valid():
			_hint_chip_tween.kill()
		_hint_chip.modulate = Color.WHITE
		_hint_chip_tween = create_tween()
		for i in 2:
			_hint_chip_tween.tween_property(_hint_chip, "modulate", Color(1.22, 1.12, 1.15, 1.0), 0.16)
			_hint_chip_tween.tween_property(_hint_chip, "modulate", Color.WHITE, 0.24)


## Çipin dokunma alanı: görselden biraz büyük (>= ~9 mm yükseklik).
func hint_chip_hit_rect() -> Rect2:
	return _hint_chip.get_global_rect().grow(CHIP_HIT_PAD)


## Çipe dokunuş: hedefi kullan (menzil dışıysa "Yaklaşmalıyım"). Dokunuş joystick'e gitmez.
func _hint_chip_hit(pos: Vector2) -> bool:
	if _hint_chip == null or not _hint_chip.is_visible_in_tree() or UiGate.current_layer() != UiGate.Layer.NONE or DialogueManager.is_open:
		return false
	if not hint_chip_hit_rect().has_point(pos):
		return false
	if is_instance_valid(_hint_chip_target):
		_resolve_world_tap(_hint_chip_target)
	return true


## Dokunmatik kontrollerin (Kılıç, Zıpla, joystick, oklar) arkasında etkileşim nesnesi veya Noroi varsa
## kontrol saydamlaşır; basılıyken tam görünür. Saydamken de dokunuşları alır.
func _tick_control_fade(delta: float) -> void:
	var ctrls: Array[Control] = []
	for c in [btn_interact, btn_jump, btn_dash, joystick_root]:
		if c != null and c.is_visible_in_tree():
			ctrls.append(c)
	for a in _arrows:
		if a.is_visible_in_tree():
			ctrls.append(a)
	if ctrls.is_empty():
		return
	var ct := get_viewport().get_canvas_transform()
	var blockers: Array[Rect2] = []
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and player.is_visible_in_tree():
		blockers.append(ct * _tap_rect(player))
	for g in get_tree().get_nodes_in_group(&"interact_glow"):
		var p := g.get_parent()
		if p is Node2D and (p as Node2D).is_visible_in_tree() and p.can_process():
			blockers.append(ct * _tap_rect(p))
	var held: Array = _btn_touch.values()
	var k := clampf(delta * FADE_SPEED, 0.0, 1.0)
	for c in ctrls:
		var rect_src: Control = joystick_base if c == joystick_root else c
		var r := rect_src.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, rect_src.size)
		var hidden := false
		if not held.has(c) and not (c == joystick_root and _joy_active):
			for b in blockers:
				if r.intersects(b):
					hidden = true
					break
		c.modulate.a = lerpf(c.modulate.a, OCCLUDED_ALPHA if hidden else 1.0, k)


func _friendly_target(node_name: String) -> String:
	var n := node_name.to_lower()
	if "keeper" in n or "shilda" in n:
		return GameState.keeper_speaker_name() + " ile konuş"
	if "exit" in n or "transition" in n or "portal" in n or "door" in n:
		return "Geçidi kullan"
	if "seal" in n:
		return "Mührü incele"
	if "altar" in n:
		return "Yankı Sunağı"
	if "echo" in n:
		return "Ses İzi"
	if "stone" in n:
		return "Ağırlığı it"
	if "reset" in n:
		return "Taşı yerine çek"
	if "lever" in n:
		return "Kolu çek"
	if "plate" in n:
		return "Plakaya bas"
	if "dial" in n:
		return "Kadranı çevir"
	if "clock" in n or "watch" in n:
		return "Saati incele"
	if "mirror" in n:
		return "Aynaya bak"
	if "shrine" in n:
		return "Anıya dokun"
	if "record" in n or "nook" in n:
		return "Anı Kaydı"
	if "thorn" in n:
		return "Kan Dikeni"
	if "corpse" in n or "body" in n:
		return "Bedeni incele"
	if "scroll" in n or "page" in n or "book" in n:
		return "Sayfayı oku"
	if "flower" in n:
		return "Kırmızı Çiçek"
	return "İncele"


func _update_control_visibility_arg(_a = null) -> void:
	_update_control_visibility()
	_check_soul_slash_tip()


## --- Oda başlığı ---
func _setup_room_header() -> void:
	_header_label = get_node_or_null("SafeArea/RoomHeader/RoomHeaderLabel") as Label
	if _header_label == null:
		return
	UiTheme.apply_outlined(_header_label, UiTheme.SPEAKER, true, Palette.IVORY)
	_header_label.text = RoomManager.get_room_number_and_title(StringName(String(GameState.character_current_life_knowledge.get("room", &"awakening"))))
	_fit_room_header()


## Başlık kutusu metne göre büyür: yazı genişliği + iki yan süs payı, [MIN, MAX] arası.
const HEADER_MIN_W := 220.0
const HEADER_MAX_W := 440.0
const HEADER_INSET := 28.0 ## RoomHeaderLabel yan boşluğu (hud.tscn offset_left/right ile aynı)


## Verilen metin için gereken kutu genişliği (sıkıştırılmamış). Audit de bunu kullanır.
static func header_needed_width(text: String, font: Font, font_size: int) -> float:
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	# +6: dış çizgi (outline 3px x2) taşması
	return ceilf(tw) + 6.0 + HEADER_INSET * 2.0


func _fit_room_header() -> void:
	if _header_label == null:
		return
	var box := _header_label.get_parent() as Control
	var font: Font = _header_label.get_theme_font("font")
	if font == null:
		font = ThemeDB.fallback_font
	var left := hearts_row.position.x + hearts_row.size.x + 6.0
	var right := safe_area.size.x - GUIDE_RIGHT_RESERVE
	var available := clampf(right - left, 120.0, HEADER_MAX_W)
	var fsize := UiTheme.SPEAKER
	while fsize > 11 and header_needed_width(_header_label.text, font, fsize) > available:
		fsize -= 1
	_header_label.add_theme_font_size_override("font_size", fsize)
	var w := minf(available, maxf(HEADER_MIN_W, header_needed_width(_header_label.text, font, fsize)))
	var start := clampf((safe_area.size.x - w) * 0.5, left, maxf(left, right - w))
	box.offset_left = roundf(start - safe_area.size.x * 0.5)
	box.offset_right = box.offset_left + w


func _on_room_header_changed(room_id: StringName) -> void:
	if _header_label == null:
		return
	_header_label.text = RoomManager.get_room_number_and_title(room_id)
	_fit_room_header()
	var box := _header_label.get_parent() as Control
	if _header_tween and _header_tween.is_valid():
		_header_tween.kill()
	# Giriş parıltısı: kısa süre parlak, sonra kalıcı (tavan kontrollü fildişi-gül nabız).
	box.modulate = Color(1.18, 1.12, 1.15, 1.0)
	_header_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_header_tween.tween_property(box, "modulate", Color.WHITE, 1.4)


## --- Diyalog portresi ---
func _setup_portrait() -> void:
	if dialogue_panel == null:
		return
	_medallion = MedallionScript.new()
	_medallion.name = "PortraitMedallion"
	dialogue_panel.add_child(_medallion)


func _apply_portrait_inset(inset: float) -> void:
	_portrait_inset = inset
	var margin := get_node_or_null("SafeArea/Dialogue/Margin") as MarginContainer
	if margin:
		margin.add_theme_constant_override("margin_left", DIALOGUE_MARGIN_BASE + int(inset))


func _update_portrait(speaker: String, stern: bool = false) -> void:
	if _medallion == null:
		return
	var sad := DialogueManager.last_was_whisper or DeathManager.is_dying
	var key: StringName = PortraitsLib.key_for(speaker, sad, stern)
	var changed := speaker != _portrait_speaker
	_portrait_speaker = speaker
	_apply_portrait_inset(PortraitsLib.TEXT_INSET if key != &"" else 0.0)
	_medallion.show_key(key, changed)


## --- Kısa bildirimler (toast): ölüm sinematiği/diyalog sürerken kuyrukta bekler ---
const TOAST_CORPSE_LOST := "En eski bedenin toprağa karıştı."
const TOAST_PUZZLE_RESET := "Bu odadaki düzenek sıfırlandı."
const NotificationLane := preload("res://scripts/ui/region_title_card.gd")
const TOAST_DURATION := NotificationLane.FADE_IN + NotificationLane.HOLD + NotificationLane.FADE_OUT
var _toast_durations: Dictionary = {}
var _toast_label: Label
var _toast_queue: Array[String] = []
var _toast_time_left: float = 0.0
var _toast_fade := 0.6
var _toast_shown_log: Array[String] = [] ## test/audit: gösterilen metinler


func _on_corpse_lost_to_limit(_trace: Dictionary) -> void:
	queue_toast(TOAST_CORPSE_LOST)


func queue_toast(text: String, duration: float = TOAST_DURATION) -> void:
	if text == "" or _toast_queue.has(text):
		return
	_toast_durations[text] = maxf(duration, 0.1)
	_toast_queue.append(text)
	_flush_toasts()


func _toast_allowed() -> bool:
	return UiGate.current_layer() == UiGate.Layer.NONE and not DeathManager.is_dying and not DialogueManager.is_open


func _flush_toasts() -> void:
	if _toast_queue.is_empty() or _toast_time_left > 0.0 or not _toast_allowed():
		return
	if is_instance_valid(_toast_label) and _toast_label.get_parent() != safe_area:
		return # Shared lane owns the card until its fade ends.
	var text: String = _toast_queue.front()
	var duration := float(_toast_durations[text])
	# The shared region/seal queue has a fixed lifetime. Explicitly timed
	# messages borrow its position only while that lane is free.
	var lane := NotificationLane.lane() if is_equal_approx(duration, TOAST_DURATION) else null
	if lane == null and NotificationLane.is_showing():
		return
	_toast_queue.pop_front()
	_toast_durations.erase(text)
	_toast_shown_log.append(text)
	if is_instance_valid(_toast_label):
		_toast_label.queue_free()
	var width := minf(NotificationLane.WIDTH, safe_area.size.x) if safe_area != null and safe_area.size.x > 0.0 else NotificationLane.WIDTH
	_toast_label = Label.new()
	_toast_label.custom_minimum_size = Vector2(width, 0.0)
	_toast_label.size = Vector2(width, NotificationLane.HEIGHT)
	_toast_label.text = text
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_outlined(_toast_label, UiTheme.HINT, false, Palette.IVORY)
	NotificationLane.style_toast(_toast_label)
	_toast_label.size = Vector2(width, NotificationLane.HEIGHT)
	if lane:
		_toast_label.set_meta(&"title", text)
		lane.enqueue(_toast_label)
	else:
		safe_area.add_child(_toast_label)
		_toast_time_left = duration
		_toast_fade = minf(0.6, duration * 0.3)
		_position_toast()


func _position_toast() -> void:
	var width := NotificationLane.toast_width(_toast_label, minf(NotificationLane.WIDTH, safe_area.size.x))
	_toast_label.custom_minimum_size = Vector2(width, 0.0)
	_toast_label.size = Vector2(width, NotificationLane.toast_height(_toast_label))
	_toast_label.position = Vector2(roundf((safe_area.size.x - width) * 0.5), notification_top())


func _tick_toasts(delta: float, playable: bool) -> void:
	if _toast_time_left > 0.0 and is_instance_valid(_toast_label):
		_toast_label.visible = playable and _toast_allowed() and not NotificationLane.is_showing()
		if not _toast_label.visible:
			return
		_position_toast()
		_toast_time_left -= delta
		_toast_label.modulate.a = clampf(_toast_time_left / _toast_fade, 0.0, 1.0)
		if _toast_time_left <= 0.0:
			_toast_label.hide()
	_flush_toasts()


func _check_puzzle_reset_notice(_arg = null) -> void:
	await get_tree().create_timer(0.8).timeout
	if not is_inside_tree():
		return
	var room := RoomManager.get_active_room_id()
	if room != &"" and PuzzleManager.take_reset_notice(room):
		queue_toast(TOAST_PUZZLE_RESET)


## --- Günlük "yeni" rozeti & Unutulanların Kitabı parıltısı ---
var _journal_dot: Panel
var _badge_tick: float = 0.0
var _badge_state: bool = false
var _book_flash_tween: Tween


func _on_story_flag_changed_hud(flag_id: StringName, _value: bool) -> void:
	if flag_id == &"memory_book_taken":
		_refresh_journal_tooltip()


func _refresh_journal_tooltip(_arg: Variant = null) -> void:
	if btn_journal == null:
		return
	btn_journal.tooltip_text = "Unutulanların Kitabı" if GameState.has_story_flag(&"memory_book_taken") else "Günlük ve menü"


## Unutulanların Kitabı alındığında veya ölüm sonrası anıları geri getirdiğinde kısa kızıl-altın parıltı + toast.
func flash_memory_book(toast_text: String) -> void:
	_refresh_journal_tooltip()
	if btn_journal != null and is_instance_valid(btn_journal):
		if _book_flash_tween != null and _book_flash_tween.is_valid():
			_book_flash_tween.kill()
		btn_journal.modulate = Color.WHITE
		_book_flash_tween = create_tween()
		_book_flash_tween.tween_property(btn_journal, "modulate", Color(1.32, 0.88, 0.62, 1.0), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_book_flash_tween.tween_property(btn_journal, "modulate", Color(1.18, 0.72, 0.52, 1.0), 0.24).set_trans(Tween.TRANS_SINE)
		_book_flash_tween.tween_property(btn_journal, "modulate", Color.WHITE, 0.58).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if toast_text != "":
		queue_toast(toast_text, 1.8)


func _setup_journal_badge() -> void:
	_journal_dot = Panel.new()
	_journal_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_journal_dot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_journal_dot.offset_left = -16.0
	_journal_dot.offset_right = -4.0
	_journal_dot.offset_top = 4.0
	_journal_dot.offset_bottom = 16.0
	_journal_dot.theme_type_variation = &"JournalBadge"
	_journal_dot.visible = false
	btn_journal.add_child(_journal_dot)


func _refresh_journal_badge() -> void:
	if _journal_dot == null:
		return
	var on := GameState.journal_any_unseen()
	_journal_dot.visible = on
	if on != _badge_state:
		_badge_state = on
		if hint_label.text.begins_with("WASD"):
			_apply_default_hint()
