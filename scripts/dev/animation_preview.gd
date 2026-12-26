extends Control
## Noroi & Shilda 2D animation comparison / inspection scene (Godot 4.7.2).
## Interactive modes + deterministic env-driven capture mode for CI & Wave 3 QA.
##
## Environment variables (capture mode triggers when TRR_PREVIEW_OUT_DIR is set):
##   TRR_PREVIEW_MODE           = old_vs_new | noroi_shilda | shilda_compare | ground_sync
##   TRR_PREVIEW_CLIP           = clip name (e.g. run, idle, observe, walk, attack, dash)
##   TRR_PREVIEW_SHILDA_CLIP    = optional separate Shilda clip in noroi_shilda mode
##   TRR_PREVIEW_BG             = awakening | decay | library
##   TRR_PREVIEW_NEW_DIR        = directory of external PNG frames (old_vs_new right, noroi_shilda left, ground_sync runner)
##   TRR_PREVIEW_NEW_FPS        = float FPS for external PNG frames (default 12.0)
##   TRR_PREVIEW_BOUNDARIES     = comma-separated float gait boundaries (e.g. "0,12.5,...,82") for ground_sync (8f/16f/any N)
##   TRR_PREVIEW_SHILDA_ATLAS   = external polished Shilda PNG sheet path (832x1152)
##   TRR_PREVIEW_SPEED          = playback speed multiplier (default 1.0)
##   TRR_PREVIEW_FLIP           = 1 to flip sprites horizontally (flip_h)
##   TRR_PREVIEW_GUIDES         = 0 to hide pivot crosshair & y=288 floor line (default 1)
##   TRR_PREVIEW_UI             = 0 to hide top toolbar chrome (default 1)
##   TRR_PREVIEW_OUT_DIR        = output directory for captured PNGs
##   TRR_PREVIEW_CAPTURE_FRAMES = "0,2,4" (frame indices), "0-7" (range), or "live:<count>"

const VIEWPORT_W := 640
const VIEWPORT_H := 360
const FLOOR_Y := 288.0
const TILE_SIZE := 32
const FLOOR_COLS := 26 ## covers 832 px (>640) for seamless scrolling modulo 96 px (3 cols)
const FLOOR_WRAP_PX := 96.0

## Exact in-game sprite offsets (player_controller.gd & keeper_controller.gd)
const NOROI_OFFSET := Vector2(0.0, -44.0)
const SHILDA_OFFSET := Vector2(0.0, -59.0)

## Exact in-game player locomotion constants (player_controller.gd)
const RUN_SPEED := 175.0
const WALK_BOUNDARIES: Array[float] = [0.0, 3.0, 7.0, 10.5, 14.0, 17.5, 21.5, 25.0, 28.5]
const RUN_BOUNDARIES: Array[float] = [0.0, 12.0, 27.5, 40.5, 53.5, 63.5, 77.5, 90.5, 103.5]
const CARRY_RUN_BOUNDARIES: Array[float] = [0.0, 12.0, 27.5, 40.5, 53.5, 63.5, 77.5, 90.5, 103.5]
const PUSH_BOUNDARIES: Array[float] = [0.0, 7.5, 13.5, 20.5, 26.0, 33.0, 40.0, 47.0, 53.5]

const NOROI_FRAMES_PATH := "res://assets/characters/noroi.tres"
const KEEPER_FRAMES_PATH := "res://assets/characters/keeper.tres"
const TERRAIN_ATLAS_PATH := "res://assets/tiles/terrain_atlas.png"

const MODE_IDS: Array[String] = ["old_vs_new", "noroi_shilda", "shilda_compare", "ground_sync"]
const MODE_LABELS: Dictionary = {
	"old_vs_new": "ESKİ vs YENİ",
	"noroi_shilda": "NOROI + SHILDA",
	"shilda_compare": "SHILDA KIYAS",
	"ground_sync": "ZEMİN SENKRON",
}
const BACKGROUNDS: Array[String] = ["awakening", "decay", "library"]
const BG_LABELS: Dictionary = {
	"awakening": "Uyanış",
	"decay": "Çürüme",
	"library": "Kütüphane",
}
const SPEED_PRESETS: Array[float] = [0.1, 0.25, 0.5, 1.0, 1.5, 2.0]
const SPEED_LABELS: Array[String] = ["0.1×", "0.25×", "0.5×", "1.0×", "1.5×", "2.0×"]

## Scene anchor positions on y = 288 floor
const POS_LEFT := Vector2(216.0, FLOOR_Y)
const POS_RIGHT := Vector2(424.0, FLOOR_Y)
const POS_PAIR_NOROI := Vector2(276.0, FLOOR_Y)
const POS_PAIR_SHILDA := Vector2(368.0, FLOOR_Y)
const POS_SYNC_NOROI := Vector2(320.0, FLOOR_Y)

## Palette & UI styling (strictly aligned with game canon + high contrast)
const COL_BG_BAR := Color(0.09, 0.07, 0.11, 0.90)
const COL_BORDER := Color(0.36, 0.30, 0.40, 1.0)
const COL_ACTIVE_BG := Color(0.38, 0.14, 0.20, 0.96)
const COL_ACTIVE_BORDER := Color(0.85, 0.36, 0.43, 1.0)
const COL_TEXT := Color(0.92, 0.87, 0.86, 1.0)
const COL_TEXT_DIM := Color(0.70, 0.63, 0.70, 1.0)
const COL_GUIDE_FLOOR := Color(0.96, 0.76, 0.40, 0.92)
const COL_GUIDE_PIVOT := Color(0.88, 0.36, 0.45, 0.95)
const COL_GUIDE_TICK := Color(0.62, 0.72, 0.84, 0.55)
const COL_TAG_OLD := Color(0.68, 0.62, 0.72, 1.0)
const COL_TAG_NEW := Color(0.56, 0.78, 0.64, 1.0)
const COL_TAG_WARN := Color(0.98, 0.76, 0.38, 1.0)
const COL_BADGE_BG := Color(0.10, 0.08, 0.13, 0.86)

const STAGE_LABEL_Y := 136.0
const STAGE_SUBLABEL_Y := 152.0
const STAGE_WARN_Y := 228.0

@onready var stage: SubViewport = $Stage
@onready var cam: Camera2D = $Stage/PreviewCamera
@onready var backdrop_root: Node2D = $Stage/Backdrop
@onready var floor_layer: TileMapLayer = $Stage/FloorLayer
@onready var actors_root: Node2D = $Stage/Actors
@onready var guides_root: Node2D = $Stage/Guides
@onready var labels_root: Node2D = $Stage/StageLabels
@onready var screen: TextureRect = $Screen
@onready var overlay: MarginContainer = $Overlay

var _bg_sprites: Array[Sprite2D] = []
var _left_sprite: AnimatedSprite2D
var _right_sprite: AnimatedSprite2D

var _noroi_frames: SpriteFrames
var _keeper_orig_frames: SpriteFrames
var _keeper_polished_frames: SpriteFrames
var _new_dir_frames: SpriteFrames

var _mode: String = "old_vs_new"
var _bg_name: String = "awakening"
var _clip_name: String = "run"
var _shilda_clip_name: String = "observe"
var _speed_idx: int = 3 ## 1.0x
var _paused: bool = false
var _flipped: bool = false
var _guides_on: bool = true
var _shilda_use_polished: bool = false
var _ground_sync_locked: bool = true
var _new_dir_path: String = ""
var _new_dir_fps: float = 12.0
var _custom_boundaries: Array[float] = []
var _custom_boundaries_status: String = ""
var _shilda_atlas_path: String = ""
var _atlas_status_msg: String = ""
var _new_dir_status_msg: String = ""

## Ground scrolling state
var _scroll_dist: float = 0.0
var _gait_dist: float = 0.0
var _ground_base_x: float = 0.0

## Stage overlays drawn inside 640x360 SubViewport
var _guides_canvas: Node2D
var _left_tag: Label
var _right_tag: Label
var _left_meta: Label
var _right_meta: Label
var _center_notice: Label
var _sync_banner: Label

## Interactive UI controls (root viewport, crisp native font scaling)
var _ui_root: VBoxContainer
var _toolbar: PanelContainer
var _footer_bar: PanelContainer
var _opt_mode: OptionButton
var _opt_bg: OptionButton
var _opt_clip: OptionButton
var _opt_shilda_clip: OptionButton
var _opt_speed: OptionButton
var _btn_play: Button
var _btn_prev: Button
var _btn_next: Button
var _btn_flip: Button
var _btn_guides: Button
var _btn_shilda_ver: Button
var _btn_sync_lock: Button
var _btn_load_atlas: Button
var _lbl_status: Label
var _lbl_keys: Label
var _file_dialog: FileDialog
var _populating_ui: bool = false

## Capture mode state
var _capture_active: bool = false
var _capture_out_dir: String = ""
var _capture_spec: String = ""


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage.size = Vector2i(VIEWPORT_W, VIEWPORT_H)
	stage.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	cam.position = Vector2(VIEWPORT_W * 0.5, VIEWPORT_H * 0.5)
	screen.texture = stage.get_texture()
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	screen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	_load_base_resources()
	_read_env_config()
	_build_backdrop()
	_build_floor()
	_build_actors()
	_build_guides()
	_build_stage_labels()
	_build_ui()
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)

	_apply_background(_bg_name)
	_apply_mode(_mode, true)
	_update_ui_state()

	if _capture_active:
		call_deferred("_run_capture_sequence")


func _load_base_resources() -> void:
	_noroi_frames = load(NOROI_FRAMES_PATH) as SpriteFrames
	_keeper_orig_frames = load(KEEPER_FRAMES_PATH) as SpriteFrames
	if _noroi_frames == null:
		push_error("AnimationPreview: failed to load %s" % NOROI_FRAMES_PATH)
	if _keeper_orig_frames == null:
		push_error("AnimationPreview: failed to load %s" % KEEPER_FRAMES_PATH)


func _read_env_config() -> void:
	var env_mode := OS.get_environment("TRR_PREVIEW_MODE").strip_edges().to_lower()
	if MODE_IDS.has(env_mode):
		_mode = env_mode

	var env_bg := OS.get_environment("TRR_PREVIEW_BG").strip_edges().to_lower()
	if BACKGROUNDS.has(env_bg):
		_bg_name = env_bg

	var env_clip := OS.get_environment("TRR_PREVIEW_CLIP").strip_edges()
	if not env_clip.is_empty():
		_clip_name = env_clip
		_shilda_clip_name = env_clip

	var env_sclip := OS.get_environment("TRR_PREVIEW_SHILDA_CLIP").strip_edges()
	if not env_sclip.is_empty():
		_shilda_clip_name = env_sclip

	var env_new_fps := OS.get_environment("TRR_PREVIEW_NEW_FPS").strip_edges()
	if env_new_fps.is_valid_float():
		_new_dir_fps = maxf(env_new_fps.to_float(), 1.0)

	var env_new_dir := OS.get_environment("TRR_PREVIEW_NEW_DIR").strip_edges()
	if not env_new_dir.is_empty():
		_load_external_frame_dir(env_new_dir, _clip_name, _new_dir_fps)

	var env_bounds := OS.get_environment("TRR_PREVIEW_BOUNDARIES").strip_edges()
	if not env_bounds.is_empty():
		_parse_boundaries_env(env_bounds)

	var env_atlas := OS.get_environment("TRR_PREVIEW_SHILDA_ATLAS").strip_edges()
	if not env_atlas.is_empty():
		_load_shilda_atlas(env_atlas)
		if _keeper_polished_frames != null:
			_shilda_use_polished = true

	var env_speed := OS.get_environment("TRR_PREVIEW_SPEED").strip_edges()
	if env_speed.is_valid_float():
		var target := env_speed.to_float()
		var best_idx := _speed_idx
		var best_diff := INF
		for i in SPEED_PRESETS.size():
			var d := absf(SPEED_PRESETS[i] - target)
			if d < best_diff:
				best_diff = d
				best_idx = i
		_speed_idx = best_idx

	var env_flip := OS.get_environment("TRR_PREVIEW_FLIP").strip_edges().to_lower()
	if env_flip in ["1", "true", "yes"]:
		_flipped = true

	var env_guides := OS.get_environment("TRR_PREVIEW_GUIDES").strip_edges().to_lower()
	if env_guides in ["0", "false", "no"]:
		_guides_on = false

	_capture_out_dir = OS.get_environment("TRR_PREVIEW_OUT_DIR").strip_edges()
	_capture_spec = OS.get_environment("TRR_PREVIEW_CAPTURE_FRAMES").strip_edges()
	if not _capture_out_dir.is_empty():
		_capture_active = true


func _build_backdrop() -> void:
	for c in backdrop_root.get_children():
		c.queue_free()
	_bg_sprites.clear()
	for i in 3:
		var s := Sprite2D.new()
		s.name = ["Far", "Mid", "Front"][i]
		s.centered = false
		s.position = Vector2.ZERO
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.z_index = -10 + i
		backdrop_root.add_child(s)
		_bg_sprites.append(s)


func _build_floor() -> void:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	var source := TileSetAtlasSource.new()
	var tex := load(TERRAIN_ATLAS_PATH) as Texture2D
	if tex == null:
		push_error("AnimationPreview: failed to load %s" % TERRAIN_ATLAS_PATH)
		return
	source.texture = tex
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for ty in 4:
		for tx in 4:
			source.create_tile(Vector2i(tx, ty))
	tile_set.add_source(source, 0)
	floor_layer.tile_set = tile_set
	floor_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	floor_layer.position = Vector2(0.0, FLOOR_Y)
	floor_layer.clear()
	for x in FLOOR_COLS:
		## Repeat modulo 3 columns (96 px) so ground_sync scrolling wraps seamlessly.
		var col := x % 3
		floor_layer.set_cell(Vector2i(x, 0), 0, Vector2i(col, 0))
		floor_layer.set_cell(Vector2i(x, 1), 0, Vector2i(col, 1))
		floor_layer.set_cell(Vector2i(x, 2), 0, Vector2i(col, 1))


func _build_actors() -> void:
	_left_sprite = AnimatedSprite2D.new()
	_left_sprite.name = "LeftActor"
	_left_sprite.centered = true
	_left_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_left_sprite.position = POS_LEFT
	actors_root.add_child(_left_sprite)

	_right_sprite = AnimatedSprite2D.new()
	_right_sprite.name = "RightActor"
	_right_sprite.centered = true
	_right_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_right_sprite.position = POS_RIGHT
	actors_root.add_child(_right_sprite)


func _build_guides() -> void:
	_guides_canvas = _GuidesDrawer.new()
	_guides_canvas.owner_preview = self
	_guides_canvas.visible = _guides_on
	guides_root.add_child(_guides_canvas)


func _build_stage_labels() -> void:
	_left_tag = _make_stage_label("LeftTag", 10, COL_TAG_OLD)
	_left_meta = _make_stage_label("LeftMeta", 9, COL_TEXT_DIM)
	_right_tag = _make_stage_label("RightTag", 10, COL_TAG_NEW)
	_right_meta = _make_stage_label("RightMeta", 9, COL_TEXT_DIM)
	_center_notice = _make_stage_label("CenterNotice", 10, COL_TAG_WARN)
	_center_notice.visible = false
	_sync_banner = _make_stage_label("SyncBanner", 9, COL_GUIDE_FLOOR)
	_sync_banner.position = Vector2(120.0, FLOOR_Y + 34.0)
	_sync_banner.size = Vector2(400.0, 16.0)
	_sync_banner.visible = false


func _make_stage_label(node_name: String, font_sz: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.name = node_name
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl.size = Vector2(200.0, 14.0)
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.11, 1.0))
	lbl.add_theme_constant_override("outline_size", 3)
	var style := StyleBoxFlat.new()
	style.bg_color = COL_BADGE_BG
	style.content_margin_left = 4.0
	style.content_margin_right = 4.0
	style.content_margin_top = 1.0
	style.content_margin_bottom = 1.0
	style.anti_aliasing = false
	lbl.add_theme_stylebox_override("normal", style)
	labels_root.add_child(lbl)
	return lbl


func _make_button_style(bg: Color, border: Color, bw: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = bw
	s.border_width_top = bw
	s.border_width_right = bw
	s.border_width_bottom = bw
	s.content_margin_left = 4.0
	s.content_margin_right = 4.0
	s.content_margin_top = 1.0
	s.content_margin_bottom = 1.0
	s.anti_aliasing = false
	return s


func _style_tool_button(btn: BaseButton, active: bool = false, font_sz: int = 9) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	var norm_bg := COL_ACTIVE_BG if active else Color(0.14, 0.11, 0.17, 0.94)
	var norm_bd := COL_ACTIVE_BORDER if active else COL_BORDER
	btn.add_theme_stylebox_override("normal", _make_button_style(norm_bg, norm_bd))
	btn.add_theme_stylebox_override("hover", _make_button_style(Color(0.24, 0.19, 0.28, 0.98), Color(0.75, 0.66, 0.74, 1.0)))
	btn.add_theme_stylebox_override("pressed", _make_button_style(COL_ACTIVE_BG, COL_ACTIVE_BORDER))
	btn.add_theme_stylebox_override("hover_pressed", _make_button_style(COL_ACTIVE_BG, COL_ACTIVE_BORDER))
	btn.add_theme_stylebox_override("disabled", _make_button_style(Color(0.12, 0.10, 0.14, 0.65), Color(0.24, 0.20, 0.27, 0.7)))
	btn.add_theme_stylebox_override("focus", _make_button_style(Color(0.14, 0.11, 0.17, 0.0), COL_TEXT))
	btn.add_theme_color_override("font_color", COL_TEXT)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.50, 0.56, 0.75))


func _configure_option(opt: OptionButton, min_w: float) -> void:
	opt.fit_to_longest_item = false
	opt.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	opt.custom_minimum_size = Vector2(min_w, 18)
	_style_tool_button(opt, false, 9)


func _build_ui() -> void:
	_ui_root = VBoxContainer.new()
	_ui_root.name = "UiStack"
	_ui_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ui_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(_ui_root)

	## Top toolbar (compact 2-row panel, stays strictly above y = 52 px)
	_toolbar = PanelContainer.new()
	_toolbar.name = "Toolbar"
	_toolbar.add_theme_stylebox_override("panel", _make_button_style(COL_BG_BAR, COL_BORDER))
	_ui_root.add_child(_toolbar)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	_toolbar.add_child(v)

	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 3)
	v.add_child(row1)

	_opt_mode = OptionButton.new()
	_opt_mode.name = "ModeSelect"
	_opt_mode.tooltip_text = "Görünüm modu (M)"
	for mid in MODE_IDS:
		_opt_mode.add_item(String(MODE_LABELS[mid]))
	_configure_option(_opt_mode, 120)
	_opt_mode.item_selected.connect(func(idx: int):
		if not _populating_ui:
			_apply_mode(MODE_IDS[idx], false)
	)
	row1.add_child(_opt_mode)

	_opt_bg = OptionButton.new()
	_opt_bg.name = "BgSelect"
	_opt_bg.tooltip_text = "Oda arka planı (B)"
	for bg in BACKGROUNDS:
		_opt_bg.add_item(String(BG_LABELS[bg]))
	_configure_option(_opt_bg, 82)
	_opt_bg.item_selected.connect(func(idx: int):
		if not _populating_ui:
			_apply_background(BACKGROUNDS[idx])
			_update_ui_state()
	)
	row1.add_child(_opt_bg)

	_opt_clip = OptionButton.new()
	_opt_clip.name = "ClipSelect"
	_opt_clip.tooltip_text = "Aktif klip (↑/↓)"
	_configure_option(_opt_clip, 96)
	_opt_clip.item_selected.connect(_on_primary_clip_selected)
	row1.add_child(_opt_clip)

	_opt_shilda_clip = OptionButton.new()
	_opt_shilda_clip.name = "ShildaClipSelect"
	_opt_shilda_clip.tooltip_text = "Shilda klibi (1:1 modunda)"
	_configure_option(_opt_shilda_clip, 90)
	_opt_shilda_clip.item_selected.connect(_on_shilda_clip_selected)
	row1.add_child(_opt_shilda_clip)

	_opt_speed = OptionButton.new()
	_opt_speed.name = "SpeedSelect"
	_opt_speed.tooltip_text = "Oynatma hızı (1-6)"
	for lbl in SPEED_LABELS:
		_opt_speed.add_item(lbl)
	_configure_option(_opt_speed, 54)
	_opt_speed.item_selected.connect(func(idx: int):
		if not _populating_ui:
			_speed_idx = idx
			_update_ui_state()
	)
	row1.add_child(_opt_speed)

	var spacer1 := Control.new()
	spacer1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row1.add_child(spacer1)

	_lbl_status = Label.new()
	_lbl_status.name = "StatusLabel"
	_lbl_status.add_theme_font_size_override("font_size", 9)
	_lbl_status.add_theme_color_override("font_color", COL_GUIDE_FLOOR)
	_lbl_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lbl_status.custom_minimum_size = Vector2(72, 0)
	row1.add_child(_lbl_status)

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 3)
	v.add_child(row2)

	_btn_prev = _make_btn("◄", "Önceki kare (←)", func(): _step_frames(-1))
	row2.add_child(_btn_prev)

	_btn_play = _make_btn("Duraklat", "Oynat / Duraklat (Space)", _toggle_pause)
	_btn_play.custom_minimum_size = Vector2(58, 18)
	row2.add_child(_btn_play)

	_btn_next = _make_btn("►", "Sonraki kare (→)", func(): _step_frames(1))
	row2.add_child(_btn_next)

	_btn_flip = _make_btn("Çevir (F)", "Yatay çevir (F)", _toggle_flip)
	row2.add_child(_btn_flip)

	_btn_guides = _make_btn("Kılavuz (G)", "Pivot (+) ve y=288 çizgisi (G)", _toggle_guides)
	row2.add_child(_btn_guides)

	_btn_shilda_ver = _make_btn("Shilda: Orijinal (S)", "Orijinal / Cilalı geçiş (S)", _toggle_shilda_version)
	row2.add_child(_btn_shilda_ver)

	_btn_sync_lock = _make_btn("Sınır Kilidi: AÇIK", "RUN/WALK BOUNDARIES vs serbest FPS", _toggle_sync_lock)
	row2.add_child(_btn_sync_lock)

	_btn_load_atlas = _make_btn("Atlas…", "Harici Shilda atlası yükle", func(): _file_dialog.popup_centered_ratio(0.65))
	row2.add_child(_btn_load_atlas)

	var mid_spacer := Control.new()
	mid_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(mid_spacer)

	## Slim bottom shortcut hint strip (stays at bottom edge, leaves y = 288..338 clear)
	_footer_bar = PanelContainer.new()
	_footer_bar.name = "FooterBar"
	_footer_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_footer_bar.add_theme_stylebox_override("panel", _make_button_style(Color(0.08, 0.06, 0.10, 0.78), Color(0.28, 0.23, 0.32, 0.75)))
	_ui_root.add_child(_footer_bar)

	_lbl_keys = Label.new()
	_lbl_keys.add_theme_font_size_override("font_size", 9)
	_lbl_keys.add_theme_color_override("font_color", COL_TEXT_DIM)
	_lbl_keys.text = "Space: Oynat  ←/→: Kare  ↑/↓: Klip  M: Mod  S: Shilda  F: Çevir  G: Kılavuz  B: Oda  R: Yenile  H: Gizle"
	_lbl_keys.clip_text = true
	_footer_bar.add_child(_lbl_keys)

	_file_dialog = FileDialog.new()
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_file_dialog.filters = PackedStringArray(["*.png ; PNG Görsel"])
	_file_dialog.title = "Cilalı Shilda Atlası Seç (832×1152)"
	_file_dialog.file_selected.connect(func(path: String):
		_load_shilda_atlas(path)
		if _keeper_polished_frames != null:
			_shilda_use_polished = true
		_apply_mode(_mode, false)
	)
	add_child(_file_dialog)

	var env_ui := OS.get_environment("TRR_PREVIEW_UI").strip_edges().to_lower()
	if env_ui in ["0", "false", "no"]:
		_toolbar.visible = false
		_footer_bar.visible = false


func _make_btn(text_val: String, tip: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text_val
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(0, 18)
	_style_tool_button(b)
	b.pressed.connect(cb)
	return b


func _apply_safe_area() -> void:
	if not OS.has_feature("mobile"):
		overlay.add_theme_constant_override("margin_left", 4)
		overlay.add_theme_constant_override("margin_right", 4)
		overlay.add_theme_constant_override("margin_top", 2)
		overlay.add_theme_constant_override("margin_bottom", 2)
		return
	var win_size := Vector2(DisplayServer.window_get_size())
	var vp_size := get_viewport_rect().size
	if win_size.x <= 1.0 or win_size.y <= 1.0:
		return
	var safe := Rect2(DisplayServer.get_display_safe_area())
	if safe.size.x <= 1.0 or safe.size.y <= 1.0:
		overlay.add_theme_constant_override("margin_left", 4)
		overlay.add_theme_constant_override("margin_right", 4)
		overlay.add_theme_constant_override("margin_top", 2)
		overlay.add_theme_constant_override("margin_bottom", 2)
		return
	var sx := vp_size.x / win_size.x
	var sy := vp_size.y / win_size.y
	var pad_l := int(maxf(4.0, safe.position.x * sx))
	var pad_t := int(maxf(2.0, safe.position.y * sy))
	var pad_r := int(maxf(4.0, (win_size.x - (safe.position.x + safe.size.x)) * sx))
	var pad_b := int(maxf(2.0, (win_size.y - (safe.position.y + safe.size.y)) * sy))
	overlay.add_theme_constant_override("margin_left", mini(pad_l, 48))
	overlay.add_theme_constant_override("margin_right", mini(pad_r, 48))
	overlay.add_theme_constant_override("margin_top", mini(pad_t, 24))
	overlay.add_theme_constant_override("margin_bottom", mini(pad_b, 24))


func _apply_background(bg: String) -> void:
	if not BACKGROUNDS.has(bg):
		return
	_bg_name = bg
	var names := ["far", "mid", "front"]
	for i in 3:
		var path := "res://assets/backgrounds/%s/%s.png" % [bg, names[i]]
		var tex := load(path) as Texture2D
		if tex:
			_bg_sprites[i].texture = tex
			_bg_sprites[i].visible = true
		else:
			_bg_sprites[i].visible = false


func _apply_mode(new_mode: String, preserve_env_clip: bool) -> void:
	if not MODE_IDS.has(new_mode):
		return
	_mode = new_mode
	_scroll_dist = 0.0
	_gait_dist = 0.0
	floor_layer.position = Vector2(_ground_base_x, FLOOR_Y)
	_center_notice.visible = false
	_sync_banner.visible = false

	match _mode:
		"old_vs_new":
			_left_sprite.visible = true
			_left_sprite.position = POS_LEFT
			_left_sprite.offset = NOROI_OFFSET
			_left_sprite.sprite_frames = _noroi_frames
			_right_sprite.visible = (_new_dir_frames != null)
			_right_sprite.position = POS_RIGHT
			_right_sprite.offset = NOROI_OFFSET
			_right_sprite.sprite_frames = _new_dir_frames
			_clip_name = _pick_valid_clip(_noroi_frames, _clip_name, "run")
			if not _new_dir_path.is_empty() and _new_dir_frames != null:
				_rebuild_external_clip_name(_clip_name)
			elif _new_dir_frames == null:
				_center_notice.text = _new_dir_status_msg if not _new_dir_status_msg.is_empty() else "TRR_PREVIEW_NEW_DIR belirtilmedi"
				_center_notice.position = Vector2(324.0, STAGE_WARN_Y)
				_center_notice.visible = true

		"noroi_shilda":
			var use_ext_ns := (_new_dir_frames != null)
			_left_sprite.visible = true
			_left_sprite.position = POS_PAIR_NOROI
			_left_sprite.offset = NOROI_OFFSET
			_left_sprite.sprite_frames = _new_dir_frames if use_ext_ns else _noroi_frames
			_right_sprite.visible = true
			_right_sprite.position = POS_PAIR_SHILDA
			_right_sprite.offset = SHILDA_OFFSET
			_right_sprite.sprite_frames = _active_shilda_frames()
			if use_ext_ns:
				if _clip_name.is_empty():
					_clip_name = "idle"
				_rebuild_external_clip_name(_clip_name)
			else:
				_clip_name = _pick_valid_clip(_noroi_frames, _clip_name, "idle")
			if preserve_env_clip and _keeper_orig_frames != null and _keeper_orig_frames.has_animation(StringName(_shilda_clip_name)):
				pass
			else:
				_shilda_clip_name = _pick_valid_clip(_active_shilda_frames(), _shilda_clip_name, "observe")

		"shilda_compare":
			_left_sprite.visible = true
			_left_sprite.position = POS_LEFT
			_left_sprite.offset = SHILDA_OFFSET
			_left_sprite.sprite_frames = _keeper_orig_frames
			_right_sprite.visible = true
			_right_sprite.position = POS_RIGHT
			_right_sprite.offset = SHILDA_OFFSET
			_right_sprite.sprite_frames = _keeper_polished_frames if _keeper_polished_frames != null else _keeper_orig_frames
			_clip_name = _pick_valid_clip(_keeper_orig_frames, _clip_name, "observe")
			if _keeper_polished_frames == null:
				_center_notice.text = _atlas_status_msg if not _atlas_status_msg.is_empty() else "Cilalı atlas yüklenmedi (Atlas… veya TRR_PREVIEW_SHILDA_ATLAS)"
				_center_notice.position = Vector2(324.0, STAGE_WARN_Y)
				_center_notice.size = Vector2(210.0, 28.0)
				_center_notice.visible = true
			else:
				_center_notice.size = Vector2(200.0, 14.0)

		"ground_sync":
			var use_ext_gs := (_new_dir_frames != null)
			_left_sprite.visible = true
			_left_sprite.position = POS_SYNC_NOROI
			_left_sprite.offset = NOROI_OFFSET
			_left_sprite.sprite_frames = _new_dir_frames if use_ext_gs else _noroi_frames
			_right_sprite.visible = false
			if use_ext_gs:
				if _clip_name.is_empty():
					_clip_name = "run"
				_rebuild_external_clip_name(_clip_name)
				if not _custom_boundaries.is_empty():
					var ext_cnt := _clip_count(_new_dir_frames, _clip_name)
					if ext_cnt > 0 and _custom_boundaries.size() != ext_cnt + 1:
						push_warning("AnimationPreview: TRR_PREVIEW_BOUNDARIES count (%d) != frame_count+1 (%d)" % [_custom_boundaries.size(), ext_cnt + 1])
			elif not preserve_env_clip or not _has_gait_boundaries(_clip_name):
				_clip_name = _pick_valid_clip(_noroi_frames, _clip_name, "run")
			_sync_banner.visible = true

	_apply_clip_to_sprites(0)
	_apply_flip()
	_refresh_stage_labels()
	_populate_clip_dropdowns()
	_update_ui_state()
	if _guides_canvas:
		_guides_canvas.queue_redraw()


func _active_shilda_frames() -> SpriteFrames:
	if _shilda_use_polished and _keeper_polished_frames != null:
		return _keeper_polished_frames
	return _keeper_orig_frames


func _pick_valid_clip(sf: SpriteFrames, wanted: String, fallback: String) -> String:
	if sf == null:
		return wanted
	if sf.has_animation(StringName(wanted)):
		return wanted
	if sf.has_animation(StringName(fallback)):
		return fallback
	var names := sf.get_animation_names()
	return String(names[0]) if not names.is_empty() else ""


func _apply_clip_to_sprites(start_frame: int = 0) -> void:
	if _left_sprite.sprite_frames and _left_sprite.sprite_frames.has_animation(StringName(_clip_name)):
		_left_sprite.play(StringName(_clip_name))
		_left_sprite.pause()
		var cnt := _left_sprite.sprite_frames.get_frame_count(StringName(_clip_name))
		if cnt > 0:
			_left_sprite.set_frame_and_progress(posmod(start_frame, cnt), 0.0)
	if _right_sprite.visible and _right_sprite.sprite_frames:
		var rclip := _shilda_clip_name if _mode == "noroi_shilda" else _clip_name
		if not _right_sprite.sprite_frames.has_animation(StringName(rclip)):
			rclip = _pick_valid_clip(_right_sprite.sprite_frames, rclip, _clip_name)
		if _right_sprite.sprite_frames.has_animation(StringName(rclip)):
			_right_sprite.play(StringName(rclip))
			_right_sprite.pause()
			var rcnt := _right_sprite.sprite_frames.get_frame_count(StringName(rclip))
			if rcnt > 0:
				_right_sprite.set_frame_and_progress(posmod(start_frame, rcnt), 0.0)
	_refresh_stage_labels()


func _apply_flip() -> void:
	_left_sprite.flip_h = _flipped
	_right_sprite.flip_h = _flipped


func _has_gait_boundaries(anim: String) -> bool:
	if not _custom_boundaries.is_empty():
		return true
	return anim in ["run", "walk", "carry_run", "push"]


func _boundaries_for_clip(anim: String) -> Array[float]:
	if not _custom_boundaries.is_empty():
		return _custom_boundaries
	match anim:
		"walk":
			return WALK_BOUNDARIES
		"carry_run":
			return CARRY_RUN_BOUNDARIES
		"push":
			return PUSH_BOUNDARIES
		_:
			return RUN_BOUNDARIES


func _speed_for_clip(anim: String) -> float:
	match anim:
		"walk":
			return RUN_SPEED * 0.5
		"carry_run":
			return RUN_SPEED * 0.78
		"push":
			return RUN_SPEED * 0.6
		_:
			return RUN_SPEED


func _process(delta: float) -> void:
	if _capture_active:
		return
	_advance_playback(delta)


func _advance_playback(delta: float) -> void:
	if _paused:
		return
	var mult := SPEED_PRESETS[_speed_idx]
	var dt := delta * mult
	if _mode == "ground_sync":
		var spd := _speed_for_clip(_clip_name)
		var dx := spd * dt * (-1.0 if _flipped else 1.0)
		_scroll_dist = fposmod(_scroll_dist + dx, FLOOR_WRAP_PX)
		floor_layer.position = Vector2(_ground_base_x - roundf(_scroll_dist), FLOOR_Y)
		if _ground_sync_locked and _has_gait_boundaries(_clip_name):
			var bounds := _boundaries_for_clip(_clip_name)
			var total := bounds[-1]
			_gait_dist = fposmod(_gait_dist + absf(dx), total)
			var f := clampi(bounds.bsearch(_gait_dist, false) - 1, 0, bounds.size() - 2)
			var span := bounds[f + 1] - bounds[f]
			var lcnt := _clip_count(_left_sprite.sprite_frames, String(_left_sprite.animation))
			var safe_f := clampi(f, 0, maxi(0, lcnt - 1)) if lcnt > 0 else f
			_left_sprite.set_frame_and_progress(safe_f, (_gait_dist - bounds[f]) / maxf(span, 0.001))
		else:
			_step_sprite_time(_left_sprite, dt)
	else:
		_step_sprite_time(_left_sprite, dt)
		if _right_sprite.visible:
			_step_sprite_time(_right_sprite, dt)

	_refresh_stage_labels()
	_update_status_label()


func _step_sprite_time(sp: AnimatedSprite2D, dt: float) -> void:
	var sf := sp.sprite_frames
	if sf == null:
		return
	var anim := sp.animation
	if not sf.has_animation(anim):
		return
	var cnt := sf.get_frame_count(anim)
	if cnt <= 0:
		return
	var fps := maxf(sf.get_animation_speed(anim), 1.0)
	var cur := sp.frame
	var prog := sp.frame_progress
	var dur := maxf(sf.get_frame_duration(anim, cur), 0.01)
	prog += dt * fps / dur
	while prog >= 1.0:
		prog -= 1.0
		cur = (cur + 1) % cnt
		dur = maxf(sf.get_frame_duration(anim, cur), 0.01)
	sp.set_frame_and_progress(cur, prog)


func _set_both_frame(frame_idx: int) -> void:
	if _left_sprite.sprite_frames and _left_sprite.sprite_frames.has_animation(_left_sprite.animation):
		var lcnt := _left_sprite.sprite_frames.get_frame_count(_left_sprite.animation)
		if lcnt > 0:
			_left_sprite.set_frame_and_progress(posmod(frame_idx, lcnt), 0.0)
	if _right_sprite.visible and _right_sprite.sprite_frames and _right_sprite.sprite_frames.has_animation(_right_sprite.animation):
		var rcnt := _right_sprite.sprite_frames.get_frame_count(_right_sprite.animation)
		if rcnt > 0:
			_right_sprite.set_frame_and_progress(posmod(frame_idx, rcnt), 0.0)
	if _mode == "ground_sync" and _ground_sync_locked and _has_gait_boundaries(_clip_name):
		var bounds := _boundaries_for_clip(_clip_name)
		if bounds.size() >= 2:
			var f := posmod(frame_idx, bounds.size() - 1)
			_gait_dist = bounds[f]
			var dir_sign := -1.0 if _flipped else 1.0
			_scroll_dist = fposmod(_gait_dist * dir_sign, FLOOR_WRAP_PX)
			floor_layer.position = Vector2(_ground_base_x - roundf(_scroll_dist), FLOOR_Y)
	_refresh_stage_labels()
	_update_status_label()


func _refresh_stage_labels() -> void:
	var l_anim := String(_left_sprite.animation)
	var l_fps := _clip_fps(_left_sprite.sprite_frames, l_anim)
	var l_cnt := _clip_count(_left_sprite.sprite_frames, l_anim)
	var r_anim := String(_right_sprite.animation)
	var r_fps := _clip_fps(_right_sprite.sprite_frames, r_anim)
	var r_cnt := _clip_count(_right_sprite.sprite_frames, r_anim)

	match _mode:
		"old_vs_new":
			_place_pair_labels(POS_LEFT.x, POS_RIGHT.x)
			_left_tag.text = "[E] ESKİ noroi.tres"
			_left_tag.add_theme_color_override("font_color", COL_TAG_OLD)
			_left_meta.text = "%s · f%d/%d (%dk) · %s fps" % [l_anim, _left_sprite.frame, maxi(l_cnt - 1, 0), l_cnt, _fmt_fps(l_fps)]
			_right_tag.visible = true
			_right_meta.visible = true
			if _new_dir_frames != null:
				var ext_lbl := _external_dir_label()
				_right_tag.text = "[Y] %s" % (ext_lbl if not ext_lbl.is_empty() else "YENİ PROTOTİP")
				_right_tag.add_theme_color_override("font_color", COL_TAG_NEW)
				_right_meta.text = "%s · f%d/%d (%dk) · %s fps" % [r_anim, _right_sprite.frame, maxi(r_cnt - 1, 0), r_cnt, _fmt_fps(r_fps)]
			else:
				_right_tag.text = "[Y] YENİ (YOK)"
				_right_tag.add_theme_color_override("font_color", COL_TAG_WARN)
				_right_meta.text = "TRR_PREVIEW_NEW_DIR boş"

		"noroi_shilda":
			_place_pair_labels(POS_PAIR_NOROI.x - 48.0, POS_PAIR_SHILDA.x + 48.0)
			if _new_dir_frames != null:
				var ext_ns := _external_dir_label()
				_left_tag.text = "[Y] %s" % (ext_ns if not ext_ns.is_empty() else "HARİCİ NOROI")
				_left_tag.add_theme_color_override("font_color", COL_TAG_NEW)
				_left_meta.text = "%s · f%d/%d (%dk) · %s fps" % [l_anim, _left_sprite.frame, maxi(l_cnt - 1, 0), l_cnt, _fmt_fps(l_fps)]
			else:
				_left_tag.text = "NOROI (96×96)"
				_left_tag.add_theme_color_override("font_color", COL_TAG_OLD)
				_left_meta.text = "%s · f%d/%d · %s fps" % [l_anim, _left_sprite.frame, maxi(l_cnt - 1, 0), _fmt_fps(l_fps)]
			var s_label := "[C] SHILDA CİLALI" if (_shilda_use_polished and _keeper_polished_frames != null) else "[E] SHILDA ORİJİNAL"
			_right_tag.visible = true
			_right_meta.visible = true
			_right_tag.text = s_label
			_right_tag.add_theme_color_override("font_color", COL_TAG_NEW if (_shilda_use_polished and _keeper_polished_frames != null) else COL_TAG_OLD)
			_right_meta.text = "%s · f%d/%d · %s fps" % [r_anim, _right_sprite.frame, maxi(r_cnt - 1, 0), _fmt_fps(r_fps)]

		"shilda_compare":
			_place_pair_labels(POS_LEFT.x, POS_RIGHT.x)
			_left_tag.text = "[E] SHILDA ORİJİNAL"
			_left_tag.add_theme_color_override("font_color", COL_TAG_OLD)
			_left_meta.text = "%s · f%d/%d · %s fps" % [l_anim, _left_sprite.frame, maxi(l_cnt - 1, 0), _fmt_fps(l_fps)]
			_right_tag.visible = true
			_right_meta.visible = true
			if _keeper_polished_frames != null:
				_right_tag.text = "[C] SHILDA CİLALI"
				_right_tag.add_theme_color_override("font_color", COL_TAG_NEW)
			else:
				_right_tag.text = "[E] KOPYA (ATLAS YOK)"
				_right_tag.add_theme_color_override("font_color", COL_TAG_WARN)
			_right_meta.text = "%s · f%d/%d · %s fps" % [r_anim, _right_sprite.frame, maxi(r_cnt - 1, 0), _fmt_fps(r_fps)]

		"ground_sync":
			const GS_W := 340.0
			_left_tag.position = Vector2(POS_SYNC_NOROI.x - GS_W * 0.5, STAGE_LABEL_Y)
			_left_meta.position = Vector2(POS_SYNC_NOROI.x - GS_W * 0.5, STAGE_SUBLABEL_Y)
			_left_tag.size = Vector2(GS_W, 14.0)
			_left_meta.size = Vector2(GS_W, 14.0)
			var spd := _speed_for_clip(_clip_name)
			if _new_dir_frames != null:
				_left_tag.text = "ZEMİN SENKRON · %.0f px/sn · %s" % [spd, _external_dir_label()]
			else:
				_left_tag.text = "ZEMİN SENKRON · %.0f px/sn" % spd
			_left_tag.add_theme_color_override("font_color", COL_GUIDE_FLOOR)
			_sync_banner.position = Vector2(80.0, FLOOR_Y + 34.0)
			_sync_banner.size = Vector2(480.0, 16.0)
			if _ground_sync_locked and _has_gait_boundaries(_clip_name):
				var bounds := _boundaries_for_clip(_clip_name)
				var total := maxf(bounds[-1], 0.001)
				var eff_fps := (float(maxi(l_cnt, 1)) * spd) / total
				var src_lbl := "ENV SINIR" if not _custom_boundaries.is_empty() else "BOUNDARIES KİLİTLİ"
				_left_meta.text = "%s · f%d/%d (%dk) · %s · ~%s fps" % [l_anim, _left_sprite.frame, maxi(l_cnt - 1, 0), l_cnt, src_lbl, _fmt_fps(eff_fps)]
				_sync_banner.text = "Mesafe: %.1f / %.1f px  |  Zemin sargı: %.1f / %.0f px  |  Sınır: %dk" % [_gait_dist, total, _scroll_dist, FLOOR_WRAP_PX, bounds.size() - 1]
			else:
				_left_meta.text = "%s · f%d/%d (%dk) · SERBEST FPS · %s fps" % [l_anim, _left_sprite.frame, maxi(l_cnt - 1, 0), l_cnt, _fmt_fps(l_fps)]
				_sync_banner.text = "Mesafe: %.1f px  |  Zemin sargı: %.1f / %.0f px" % [_gait_dist, _scroll_dist, FLOOR_WRAP_PX]
			_right_tag.visible = false
			_right_meta.visible = false


func _place_pair_labels(lx: float, rx: float) -> void:
	const BOX_W := 166.0
	_left_tag.size = Vector2(BOX_W, 14.0)
	_left_meta.size = Vector2(BOX_W, 14.0)
	_right_tag.size = Vector2(BOX_W, 14.0)
	_right_meta.size = Vector2(BOX_W, 14.0)
	_left_tag.position = Vector2(lx - BOX_W * 0.5, STAGE_LABEL_Y)
	_left_meta.position = Vector2(lx - BOX_W * 0.5, STAGE_SUBLABEL_Y)
	_right_tag.position = Vector2(rx - BOX_W * 0.5, STAGE_LABEL_Y)
	_right_meta.position = Vector2(rx - BOX_W * 0.5, STAGE_SUBLABEL_Y)


func _external_dir_label() -> String:
	if _new_dir_path.is_empty():
		return ""
	var clean := _new_dir_path.trim_suffix("/")
	var leaf := clean.get_file()
	var parent := clean.get_base_dir().get_file()
	if parent.is_empty():
		return leaf
	return "%s/%s" % [parent, leaf]


func _fmt_fps(fps: float) -> String:
	if absf(fps - roundf(fps)) < 0.05:
		return "%.0f" % roundf(fps)
	return "%.1f" % fps


func _clip_fps(sf: SpriteFrames, anim: String) -> float:
	if sf == null or not sf.has_animation(StringName(anim)):
		return 0.0
	return sf.get_animation_speed(StringName(anim))


func _clip_count(sf: SpriteFrames, anim: String) -> int:
	if sf == null or not sf.has_animation(StringName(anim)):
		return 0
	return sf.get_frame_count(StringName(anim))


func _populate_clip_dropdowns() -> void:
	_populating_ui = true
	_opt_clip.clear()
	var primary_sf := _keeper_orig_frames if _mode == "shilda_compare" else _noroi_frames
	if primary_sf:
		var sel := 0
		var found := false
		var names := primary_sf.get_animation_names()
		for i in names.size():
			var nm := String(names[i])
			_opt_clip.add_item(nm)
			if nm == _clip_name:
				sel = i
				found = true
		if not found and not _clip_name.is_empty():
			_opt_clip.add_item(_clip_name)
			sel = _opt_clip.item_count - 1
		_opt_clip.selected = sel

	_opt_shilda_clip.clear()
	if _keeper_orig_frames:
		var ssel := 0
		var snames := _keeper_orig_frames.get_animation_names()
		for i in snames.size():
			var nm := String(snames[i])
			_opt_shilda_clip.add_item(nm)
			if nm == _shilda_clip_name:
				ssel = i
		_opt_shilda_clip.selected = ssel
	_opt_shilda_clip.visible = (_mode == "noroi_shilda")
	_populating_ui = false


func _on_primary_clip_selected(idx: int) -> void:
	if _populating_ui or idx < 0:
		return
	var nm := _opt_clip.get_item_text(idx)
	_clip_name = nm
	if _mode in ["old_vs_new", "noroi_shilda", "ground_sync"] and not _new_dir_path.is_empty():
		_rebuild_external_clip_name(nm)
	_gait_dist = 0.0
	_apply_clip_to_sprites(0)
	_update_status_label()


func _on_shilda_clip_selected(idx: int) -> void:
	if _populating_ui or idx < 0:
		return
	_shilda_clip_name = _opt_shilda_clip.get_item_text(idx)
	_apply_clip_to_sprites(0)
	_update_status_label()


func _update_ui_state() -> void:
	_populating_ui = true
	_opt_mode.selected = maxi(0, MODE_IDS.find(_mode))
	_opt_bg.selected = maxi(0, BACKGROUNDS.find(_bg_name))
	_opt_speed.selected = _speed_idx
	_populating_ui = false

	_btn_play.text = "Oynat" if _paused else "Duraklat"
	_style_tool_button(_btn_play, _paused)
	_style_tool_button(_btn_flip, _flipped)
	_style_tool_button(_btn_guides, _guides_on)

	_btn_shilda_ver.visible = (_mode == "noroi_shilda")
	if _keeper_polished_frames != null:
		_btn_shilda_ver.disabled = false
		_btn_shilda_ver.text = "Shilda: Cilalı (S)" if _shilda_use_polished else "Shilda: Orijinal (S)"
		_style_tool_button(_btn_shilda_ver, _shilda_use_polished)
	else:
		_btn_shilda_ver.disabled = true
		_btn_shilda_ver.text = "Shilda: Atlas Yok"
		_style_tool_button(_btn_shilda_ver, false)

	_btn_sync_lock.visible = (_mode == "ground_sync")
	if _ground_sync_locked:
		_btn_sync_lock.text = "Sınır Kilidi: ENV" if not _custom_boundaries.is_empty() else "Sınır Kilidi: AÇIK"
	else:
		_btn_sync_lock.text = "Sınır Kilidi: KAPALI"
	_style_tool_button(_btn_sync_lock, _ground_sync_locked)

	_btn_load_atlas.visible = (_mode in ["noroi_shilda", "shilda_compare"])
	_update_status_label()


func _update_status_label() -> void:
	var sp_lbl := SPEED_LABELS[clampi(_speed_idx, 0, SPEED_LABELS.size() - 1)]
	var f_str := "f%d" % _left_sprite.frame
	var flip_str := " | FLIP" if _flipped else ""
	_lbl_status.text = "%s · %s%s" % [f_str, sp_lbl, flip_str]


func _toggle_pause() -> void:
	_paused = not _paused
	_update_ui_state()


func _step_frames(dir: int) -> void:
	_paused = true
	_set_both_frame(_left_sprite.frame + dir)
	_update_ui_state()


func _toggle_flip() -> void:
	_flipped = not _flipped
	_apply_flip()
	_update_ui_state()


func _toggle_guides() -> void:
	_guides_on = not _guides_on
	if _guides_canvas:
		_guides_canvas.visible = _guides_on
		_guides_canvas.queue_redraw()
	_update_ui_state()


func _toggle_shilda_version() -> void:
	if _keeper_polished_frames == null:
		return
	_shilda_use_polished = not _shilda_use_polished
	if _mode == "noroi_shilda":
		var cur_f := _right_sprite.frame
		_right_sprite.sprite_frames = _active_shilda_frames()
		_apply_clip_to_sprites(cur_f)
	_update_ui_state()


func _toggle_sync_lock() -> void:
	_ground_sync_locked = not _ground_sync_locked
	_refresh_stage_labels()
	_update_ui_state()


func _cycle_clip(dir: int) -> void:
	if _opt_clip.item_count <= 0:
		return
	var next_idx := posmod(_opt_clip.selected + dir, _opt_clip.item_count)
	_opt_clip.select(next_idx)
	_on_primary_clip_selected(next_idx)


func _reload_externals() -> void:
	if not _new_dir_path.is_empty():
		_load_external_frame_dir(_new_dir_path, _clip_name, _new_dir_fps)
	if not _shilda_atlas_path.is_empty():
		_load_shilda_atlas(_shilda_atlas_path)
	_apply_mode(_mode, false)


func _input(event: InputEvent) -> void:
	if _capture_active:
		return
	if _file_dialog and _file_dialog.visible:
		return
	if not (event is InputEventKey):
		return
	var kev := event as InputEventKey
	if not kev.pressed or kev.echo:
		return
	## Allow open OptionButton popups to handle their own arrow/enter keys.
	for opt in [_opt_mode, _opt_bg, _opt_clip, _opt_shilda_clip, _opt_speed]:
		if opt and opt.get_popup().visible:
			return
	match kev.keycode:
		KEY_SPACE:
			_toggle_pause()
		KEY_LEFT:
			_step_frames(-1)
		KEY_RIGHT:
			_step_frames(1)
		KEY_UP:
			_cycle_clip(-1)
		KEY_DOWN:
			_cycle_clip(1)
		KEY_F:
			_toggle_flip()
		KEY_G:
			_toggle_guides()
		KEY_M:
			var next_m := (MODE_IDS.find(_mode) + 1) % MODE_IDS.size()
			_apply_mode(MODE_IDS[next_m], false)
		KEY_S:
			if _mode == "noroi_shilda":
				_toggle_shilda_version()
		KEY_B:
			var next_b := (BACKGROUNDS.find(_bg_name) + 1) % BACKGROUNDS.size()
			_apply_background(BACKGROUNDS[next_b])
			_update_ui_state()
		KEY_R:
			_reload_externals()
		KEY_H, KEY_F1:
			_toolbar.visible = not _toolbar.visible
			_footer_bar.visible = _toolbar.visible
		KEY_1:
			_speed_idx = 0
			_update_ui_state()
		KEY_2:
			_speed_idx = 1
			_update_ui_state()
		KEY_3:
			_speed_idx = 2
			_update_ui_state()
		KEY_4:
			_speed_idx = 3
			_update_ui_state()
		KEY_5:
			_speed_idx = 4
			_update_ui_state()
		KEY_6:
			_speed_idx = 5
			_update_ui_state()
		_:
			return
	get_viewport().set_input_as_handled()


## --- External asset loaders (zero mutation of repo resources) ---

func _load_external_frame_dir(dir_path: String, anim_name: String, fps: float) -> void:
	_new_dir_path = dir_path
	_new_dir_frames = null
	_new_dir_status_msg = ""
	var da := DirAccess.open(dir_path)
	if da == null:
		_new_dir_status_msg = "Klasör bulunamadı: %s" % dir_path.get_file()
		push_warning("AnimationPreview: cannot open TRR_PREVIEW_NEW_DIR: %s" % dir_path)
		return
	var pngs: Array[String] = []
	for fname in da.get_files():
		if fname.to_lower().ends_with(".png"):
			pngs.append(fname)
	pngs.sort()
	if pngs.is_empty():
		_new_dir_status_msg = "Klasörde PNG yok: %s" % dir_path.get_file()
		push_warning("AnimationPreview: no PNG files in %s" % dir_path)
		return
	var sf := SpriteFrames.new()
	var key := StringName(anim_name if not anim_name.is_empty() else "run")
	if key != &"default" and sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	sf.add_animation(key)
	sf.set_animation_speed(key, fps)
	sf.set_animation_loop(key, true)
	var loaded_cnt := 0
	for fname in pngs:
		var img := Image.load_from_file(dir_path.path_join(fname))
		if img == null or img.is_empty():
			continue
		sf.add_frame(key, ImageTexture.create_from_image(img))
		loaded_cnt += 1
	if loaded_cnt == 0:
		_new_dir_status_msg = "PNG yüklenemedi: %s" % dir_path.get_file()
		return
	_new_dir_frames = sf


func _parse_boundaries_env(raw: String) -> void:
	_custom_boundaries.clear()
	_custom_boundaries_status = ""
	var parsed: Array[float] = []
	for token in raw.split(",", false):
		var t := token.strip_edges()
		if not t.is_valid_float():
			_custom_boundaries_status = "Geçersiz sınır değeri: %s" % t
			push_warning("AnimationPreview: invalid TRR_PREVIEW_BOUNDARIES value: %s" % t)
			return
		var v := t.to_float()
		if not parsed.is_empty() and v < parsed[-1]:
			_custom_boundaries_status = "Sınır dizisi artan olmalı"
			push_warning("AnimationPreview: TRR_PREVIEW_BOUNDARIES must be non-decreasing: %s" % raw)
			return
		parsed.append(v)
	if parsed.size() < 2 or parsed[-1] <= parsed[0]:
		_custom_boundaries_status = "En az 2 farklı sınır değeri gerekli"
		push_warning("AnimationPreview: TRR_PREVIEW_BOUNDARIES needs >=2 values with last > first: %s" % raw)
		return
	_custom_boundaries = parsed


func _rebuild_external_clip_name(anim_name: String) -> void:
	if _new_dir_frames == null:
		return
	var key := StringName(anim_name)
	if _new_dir_frames.has_animation(key):
		return
	var names := _new_dir_frames.get_animation_names()
	if names.is_empty():
		return
	var old_sf := _new_dir_frames
	var old_key := names[0]
	var fps := old_sf.get_animation_speed(old_key)
	var frames: Array[Texture2D] = []
	for i in old_sf.get_frame_count(old_key):
		frames.append(old_sf.get_frame_texture(old_key, i))
	var sf := SpriteFrames.new()
	if key != &"default" and sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	sf.add_animation(key)
	sf.set_animation_speed(key, fps)
	sf.set_animation_loop(key, true)
	for tex in frames:
		sf.add_frame(key, tex)
	_new_dir_frames = sf
	if _left_sprite and _left_sprite.sprite_frames == old_sf:
		_left_sprite.sprite_frames = sf
	if _right_sprite and _right_sprite.sprite_frames == old_sf:
		_right_sprite.sprite_frames = sf


func _load_shilda_atlas(png_path: String) -> void:
	_shilda_atlas_path = png_path
	_keeper_polished_frames = null
	_atlas_status_msg = ""
	if _keeper_orig_frames == null:
		_atlas_status_msg = "keeper.tres yüklenemedi"
		return
	if not FileAccess.file_exists(png_path):
		_atlas_status_msg = "Atlas bulunamadı: %s" % png_path.get_file()
		push_warning("AnimationPreview: Shilda atlas not found: %s" % png_path)
		return
	var img := Image.load_from_file(png_path)
	if img == null or img.is_empty():
		_atlas_status_msg = "Atlas okunamadı: %s" % png_path.get_file()
		push_warning("AnimationPreview: failed to load Shilda atlas image: %s" % png_path)
		return
	var new_tex := ImageTexture.create_from_image(img)
	## Build a fresh SpriteFrames cloning keeper.tres regions so cached subresources stay untouched.
	var cloned := SpriteFrames.new()
	cloned.remove_animation(&"default")
	for anim in _keeper_orig_frames.get_animation_names():
		cloned.add_animation(anim)
		cloned.set_animation_speed(anim, _keeper_orig_frames.get_animation_speed(anim))
		cloned.set_animation_loop(anim, _keeper_orig_frames.get_animation_loop(anim))
		var cnt := _keeper_orig_frames.get_frame_count(anim)
		for i in cnt:
			var src_tex := _keeper_orig_frames.get_frame_texture(anim, i)
			var dur := _keeper_orig_frames.get_frame_duration(anim, i)
			if src_tex is AtlasTexture:
				var at := AtlasTexture.new()
				at.atlas = new_tex
				at.region = (src_tex as AtlasTexture).region
				at.margin = (src_tex as AtlasTexture).margin
				at.filter_clip = (src_tex as AtlasTexture).filter_clip
				cloned.add_frame(anim, at, dur)
			else:
				cloned.add_frame(anim, src_tex, dur)
	_keeper_polished_frames = cloned


## --- Automated deterministic capture mode ---

func _run_capture_sequence() -> void:
	var err := DirAccess.make_dir_recursive_absolute(_capture_out_dir)
	if err != OK:
		push_error("AnimationPreview: cannot create TRR_PREVIEW_OUT_DIR=%s (err=%d)" % [_capture_out_dir, err])
		get_tree().quit(1)
		return

	_paused = true
	await get_tree().process_frame
	await get_tree().process_frame

	var spec := _capture_spec
	if spec.is_empty():
		spec = "0"

	var saved := 0
	if spec.begins_with("live:"):
		var count_str := spec.substr(5).strip_edges()
		var n := maxi(1, count_str.to_int())
		var step_dt := 1.0 / 30.0
		_paused = false
		_set_both_frame(0)
		for i in n:
			_refresh_stage_labels()
			_update_status_label()
			if _guides_canvas:
				_guides_canvas.queue_redraw()
			await RenderingServer.frame_post_draw
			var out_path := _capture_out_dir.path_join("live_%03d.png" % i)
			if not _save_viewport_png(out_path):
				get_tree().quit(1)
				return
			saved += 1
			_advance_playback(step_dt)
	else:
		var indices := _parse_frame_indices(spec)
		for idx in indices:
			_set_both_frame(idx)
			if _guides_canvas:
				_guides_canvas.queue_redraw()
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var out_path := _capture_out_dir.path_join("frame_%02d.png" % idx)
			if not _save_viewport_png(out_path):
				get_tree().quit(1)
				return
			saved += 1

	print("ANIM_PREVIEW_CAPTURE mode=%s clip=%s bg=%s saved=%d out=%s" % [_mode, _clip_name, _bg_name, saved, _capture_out_dir])
	get_tree().quit(0)


func _parse_frame_indices(spec: String) -> Array[int]:
	var result: Array[int] = []
	for raw in spec.split(",", false):
		var part := raw.strip_edges()
		if "-" in part:
			var ab := part.split("-", false)
			if ab.size() == 2 and ab[0].is_valid_int() and ab[1].is_valid_int():
				var a := ab[0].to_int()
				var b := ab[1].to_int()
				var step := 1 if b >= a else -1
				var v := a
				while true:
					result.append(maxi(0, v))
					if v == b:
						break
					v += step
		elif part.is_valid_int():
			result.append(maxi(0, part.to_int()))
	if result.is_empty():
		result.append(0)
	return result


func _save_viewport_png(path: String) -> bool:
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		push_error("AnimationPreview: captured empty viewport image for %s" % path)
		return false
	var err := img.save_png(path)
	if err != OK:
		push_error("AnimationPreview: save_png failed for %s (err=%d)" % [path, err])
		return false
	return true


## --- Crisp pixel-aligned floor & pivot crosshair drawer ---

class _GuidesDrawer extends Node2D:
	var owner_preview: Control

	func _draw() -> void:
		if owner_preview == null:
			return
		## Full-width y = 288 floor datum line
		draw_line(Vector2(0.0, FLOOR_Y), Vector2(float(VIEWPORT_W), FLOOR_Y), COL_GUIDE_FLOOR, 1.0)
		## 32px ruler ticks along floor line
		for x in range(0, VIEWPORT_W + 1, 32):
			draw_line(Vector2(float(x), FLOOR_Y - 3.0), Vector2(float(x), FLOOR_Y + 3.0), COL_GUIDE_TICK, 1.0)

		## Pivot crosshairs (+) under active actors (with 1px center gap to keep foot pixel visible)
		var pivots: Array[Vector2] = []
		if owner_preview._left_sprite and owner_preview._left_sprite.visible:
			pivots.append(owner_preview._left_sprite.position)
		if owner_preview._right_sprite and owner_preview._right_sprite.visible:
			pivots.append(owner_preview._right_sprite.position)
		for p in pivots:
			draw_line(Vector2(p.x - 8.0, p.y), Vector2(p.x - 2.0, p.y), COL_GUIDE_PIVOT, 1.0)
			draw_line(Vector2(p.x + 2.0, p.y), Vector2(p.x + 8.0, p.y), COL_GUIDE_PIVOT, 1.0)
			draw_line(Vector2(p.x, p.y - 8.0), Vector2(p.x, p.y - 2.0), COL_GUIDE_PIVOT, 1.0)
			draw_line(Vector2(p.x, p.y + 2.0), Vector2(p.x, p.y + 8.0), COL_GUIDE_PIVOT, 1.0)
			## Vertical reference hairline up to center of sprite
			draw_line(Vector2(p.x, p.y - 122.0), Vector2(p.x, p.y - 10.0), Color(COL_GUIDE_PIVOT, 0.22), 1.0)
