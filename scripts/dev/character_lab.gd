extends Control
## Character Test Lab — 640×360 (16:9) & 800×360 (20:9) izole karakter doğrulama sahnesi.
## 6 bölge + karanlık oda + Shilda silueti + canlı HUD diyalog/portre + staging A/B hot-swap + CLI matris yakalama.
## KURAL: Yalnızca 7 kanonik Palette.* sabiti veya yerel Color(...) literalleri kullanılır.
## -- --capture <dir> kısa seçki, -- --auto-capture-matrix <dir> tam kombinasyonlar.
## Tab: oyun / seçili aday. Shift+Tab: sonraki aday. R: yeniden tara.

const REGIONS: Array[String] = ["awakening", "decay", "library", "experiment", "mirrors", "core", "void"]
const ZOOMS: Array[int] = [1, 2, 4, 8]
const FOCUS_MODES: Array[String] = ["Pair", "Noroi", "Shilda", "Feet"]
const DIALOGUE_PRESETS: Array[Dictionary] = [
	{"id": "off", "label": "Off", "speaker": "", "text": "", "named": false},
	{"id": "noroi", "label": "Noroi", "speaker": "Noroi", "text": "Bu odanın duvarları beni hâlâ hatırlıyor.", "named": false},
	{"id": "shilda", "label": "Shilda", "speaker": "Shilda", "text": "Adımı söyledin. Ama hâlâ neyi unuttuğunu bilmiyorsun.", "named": true},
	{"id": "unknown", "label": "???", "speaker": "???", "text": "Dur. Bu eşikten geçmeden önce dinle.", "named": false},
	{"id": "x", "label": "X", "speaker": "X", "text": "Kayıt hâlâ açık. Bu oda hiçbir şeyi silmez.", "named": false},
	{"id": "narrator", "label": "Anlatıcı", "speaker": "", "text": "Soğuk taşların arasından eski bir koku yükseliyor.", "named": false},
]
const FPS_MODES: Array[Dictionary] = [
	{"label": "1.0×", "kind": "scale", "value": 1.0},
	{"label": "0.5×", "kind": "scale", "value": 0.5},
	{"label": "0.25×", "kind": "scale", "value": 0.25},
	{"label": "2.0×", "kind": "scale", "value": 2.0},
	{"label": "4 fps", "kind": "fixed", "value": 4.0},
	{"label": "8 fps", "kind": "fixed", "value": 8.0},
	{"label": "12 fps", "kind": "fixed", "value": 12.0},
]

const FLOOR_Y := 288.0
const NOROI_POS := Vector2(284.0, 288.0)
const SHILDA_POS := Vector2(356.0, 288.0)
const GHOST_POS := Vector2(448.0, 288.0)
const NOROI_HEIGHT_PX := 74.0
const SHILDA_HEIGHT_PX := 89.0
const LEGACY_DIALOGUE_BOTTOM_Y := 194.0
const SILHOUETTE_MODULATE := Color(0.22, 0.17, 0.28, 0.88)
const FLOOR_TILE_PATH := "res://assets/tiles/tile_00.png"
const STAGING_REL_DIR := "docs/specs/refs/staging"

@onready var stage: SubViewport = $Stage
@onready var cam: Camera2D = $Stage/LabCamera
@onready var backdrop: Node2D = $Stage/Backdrop
@onready var floor_root: Node2D = $Stage/Floor
@onready var noroi: AnimatedSprite2D = $Stage/Noroi
@onready var shilda: AnimatedSprite2D = $Stage/Shilda
@onready var dark_room: CanvasModulate = $Stage/DarkRoom
@onready var glow: PointLight2D = $Stage/Glow
@onready var guides: Node2D = $Stage/Guides
@onready var live_hud: CanvasLayer = $Stage/LiveHUD
@onready var screen: TextureRect = $Screen
@onready var console: Control = $Console

var _bg_sprites: Array[Sprite2D] = []
var _void_checker: Sprite2D
var _noroi_onion_prev: Sprite2D
var _noroi_onion_next: Sprite2D
var _shilda_onion_prev: Sprite2D
var _shilda_onion_next: Sprite2D
var _ghost_sprite: AnimatedSprite2D

var _prod_noroi_frames: SpriteFrames
var _prod_shilda_frames: SpriteFrames
var _noroi_clips: PackedStringArray = PackedStringArray()
var _shilda_clips: PackedStringArray = PackedStringArray()

var _region_idx: int = 0
var _zoom_idx: int = 0
var _focus_idx: int = 0
var _wide_20_9: bool = false
var _dark_on: bool = false
var _silhouette_on: bool = false
var _guides_on: bool = false
var _onion_on: bool = false
var _heatmaps: Array[Sprite2D] = []
var _ramps: Array[Dictionary] = []
var _split_on: bool = false
var _paused: bool = false
var _fps_mode_idx: int = 0
var _dialogue_idx: int = 0
var _pan_offset: Vector2 = Vector2.ZERO

## Staging adayları: [{"label": String, "char": "shilda"|"noroi", "kind": "sheet"|"strip"|"dir", "path": String, "clip": String}]
var _staging_candidates: Array[Dictionary] = []
var _staging_idx: int = -1 ## -1 = Production (assets/)
var _selected_candidate := 0
var _staging_frames_cache: Dictionary = {}
var _cli_noroi_frames: SpriteFrames = null
var _cli_shilda_frames: SpriteFrames = null
var _cli_noroi_label: String = ""
var _cli_shilda_label: String = ""

## Console UI referansları
var _opt_region: OptionButton
var _opt_dialogue: OptionButton
var _opt_noroi_clip: OptionButton
var _opt_shilda_clip: OptionButton
var _opt_fps: OptionButton
var _opt_focus: OptionButton
var _btn_zoom: Button
var _btn_aspect: Button
var _btn_dark: Button
var _btn_sil: Button
var _btn_guides: Button
var _btn_onion: Button
var _btn_play: Button
var _btn_flip: Button
var _btn_ab: Button
var _btn_split: Button
var _lbl_status: Label


func _enter_tree() -> void:
	OS.set_environment("TORIMON_TEST", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")


func _ready() -> void:
	var cli := _parse_cli_args()
	if not String(cli.capture_dir).is_empty() and DisplayServer.get_name() == "headless":
		set_process(false)
		_capture_with_display()
		return
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	screen.texture = stage.get_texture()
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	console.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_prod_noroi_frames = noroi.sprite_frames
	_prod_shilda_frames = shilda.sprite_frames
	noroi.position = NOROI_POS
	noroi.offset = Vector2(0.0, -44.0)
	noroi.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shilda.position = SHILDA_POS
	shilda.offset = Vector2(0.0, -59.0)
	shilda.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_noroi_clips = _ordered_clips(_prod_noroi_frames, [
		"idle", "run", "jump", "fall", "land", "attack", "dash",
		"hurt", "death", "soul_cast", "interact", "push", "carry_idle", "carry_run",
	])
	_shilda_clips = _ordered_clips(_prod_shilda_frames, [
		"observe", "walk", "attack", "grieve", "talk", "warn",
		"dash", "flower", "disappear", "human_idle",
	])

	_build_backdrop()
	_build_floor()
	_setup_light()
	_setup_onion_and_ghost()
	_setup_heatmaps()
	guides.draw.connect(_draw_guides)
	_sanitize_live_hud()
	_scan_staging()
	_build_console_ui()

	noroi.play(&"idle")
	shilda.play(&"observe")
	_apply_region(0)
	_apply_viewport_and_camera()
	_apply_dark_room(false)
	_apply_silhouette(false)
	_apply_guides(false)
	_apply_onion(false)
	_apply_dialogue(0)
	_refresh_ui_labels()

	if not String(cli["staging_shilda"]).is_empty():
		if not _load_cli_staging("shilda", String(cli["staging_shilda"])):
			push_error("Invalid Shilda staging path: " + String(cli.staging_shilda))
			get_tree().quit(2)
			return
	if not String(cli["staging_noroi"]).is_empty():
		if not _load_cli_staging("noroi", String(cli["staging_noroi"])):
			push_error("Invalid Noroi staging path: " + String(cli.staging_noroi))
			get_tree().quit(2)
			return
	if not String(cli["capture_dir"]).is_empty():
		call_deferred("_run_capture_matrix", String(cli.capture_dir), bool(cli.full))


func _exit_tree() -> void:
	if is_instance_valid(DialogueManager) and DialogueManager.is_open:
		DialogueManager.clear()


func _process(delta: float) -> void:
	if _zoom_idx > 0:
		var pan_dir := Vector2.ZERO
		if Input.is_key_pressed(KEY_I):
			pan_dir.y -= 1.0
		if Input.is_key_pressed(KEY_K):
			pan_dir.y += 1.0
		if Input.is_key_pressed(KEY_J):
			pan_dir.x -= 1.0
		if Input.is_key_pressed(KEY_L):
			pan_dir.x += 1.0
		if pan_dir != Vector2.ZERO:
			_pan_offset += pan_dir.normalized() * (120.0 / float(ZOOMS[_zoom_idx])) * delta
			_apply_viewport_and_camera()

	if _onion_on:
		_sync_onion_sprites()
	if _heatmaps[0].visible:
		_update_heatmap(noroi, 0)
		_update_heatmap(shilda, 1)
	if _split_on and _ghost_sprite.visible:
		_sync_ghost_sprite()
	if _guides_on:
		guides.queue_redraw()
	_update_status_line()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var kev := event as InputEventKey
	if not kev.pressed or kev.echo:
		return

	if kev.alt_pressed and kev.keycode >= KEY_0 and kev.keycode <= KEY_5:
		_apply_dialogue(kev.keycode - KEY_0)
		get_viewport().set_input_as_handled()
		return

	match kev.keycode:
		KEY_1:
			_set_zoom(0)
		KEY_2:
			_set_zoom(1)
		KEY_3:
			_set_zoom(2)
		KEY_4:
			_set_zoom(3)
		KEY_SPACE:
			_toggle_play_pause()
		KEY_LEFT:
			_step_frames(-1)
		KEY_RIGHT:
			_step_frames(1)
		KEY_UP, KEY_DOWN:
			var step := 1 if kev.keycode == KEY_DOWN else -1
			if kev.shift_pressed:
				_cycle_shilda_clip(step)
			else:
				_cycle_noroi_clip(step)
		KEY_TAB:
			if kev.shift_pressed:
				_cycle_staging(1)
			else:
				_toggle_staging()
		KEY_B:
			_toggle_split()
		KEY_D:
			_apply_dark_room(not _dark_on)
		KEY_S:
			_apply_silhouette(not _silhouette_on)
		KEY_G:
			_apply_guides(not _guides_on)
		KEY_O:
			_apply_onion(not _onion_on)
		KEY_M:
			for overlay in _heatmaps:
				overlay.visible = not overlay.visible
		KEY_W:
			_toggle_aspect()
		KEY_F:
			_toggle_shilda_flip()
		KEY_H, KEY_F1:
			console.visible = not console.visible
		KEY_F2:
			_apply_region((_region_idx + 1) % REGIONS.size())
		KEY_Q:
			_cycle_noroi_clip(-1)
		KEY_E:
			_cycle_noroi_clip(1)
		KEY_Z:
			_cycle_shilda_clip(-1)
		KEY_X:
			_cycle_shilda_clip(1)
		KEY_V:
			_apply_dialogue((_dialogue_idx + 1) % DIALOGUE_PRESETS.size())
		KEY_R:
			_reload_staging()
		_:
			return
	get_viewport().set_input_as_handled()


# --- Kurulum yardımcıları ---

func _ordered_clips(frames: SpriteFrames, preferred: Array[String]) -> PackedStringArray:
	var out := PackedStringArray()
	if frames == null:
		return out
	var existing := frames.get_animation_names()
	for name in preferred:
		if existing.has(StringName(name)):
			out.append(name)
	for anim in existing:
		var s := String(anim)
		if not out.has(s):
			out.append(s)
	return out


func _build_backdrop() -> void:
	for c in backdrop.get_children():
		c.queue_free()
	_bg_sprites.clear()

	# Nötr dama zemin ("void" modu)
	var chk := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var c0 := Palette.VOID
	var c1 := Palette.DEEP_STONE
	for y in range(32):
		for x in range(32):
			chk.set_pixel(x, y, c0 if ((x / 16) + (y / 16)) % 2 == 0 else c1)
	_void_checker = Sprite2D.new()
	_void_checker.name = "VoidChecker"
	_void_checker.texture = ImageTexture.create_from_image(chk)
	_void_checker.centered = false
	_void_checker.position = Vector2(-320.0, 0.0)
	_void_checker.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_void_checker.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_void_checker.region_enabled = true
	_void_checker.region_rect = Rect2(0, 0, 1280, 360)
	_void_checker.visible = false
	backdrop.add_child(_void_checker)

	for i in range(3):
		var s := Sprite2D.new()
		s.name = ["Far", "Mid", "Front"][i]
		s.centered = false
		s.position = Vector2(-320.0, 0.0)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.region_enabled = true
		s.region_rect = Rect2(-320, 0, 1280, 360)
		backdrop.add_child(s)
		_bg_sprites.append(s)


func _build_floor() -> void:
	for c in floor_root.get_children():
		c.queue_free()
	floor_root.position = Vector2(0.0, FLOOR_Y)
	var tile := Sprite2D.new()
	tile.name = "FloorTiles"
	tile.texture = load(FLOOR_TILE_PATH)
	tile.centered = false
	tile.position = Vector2(-320.0, 0.0)
	tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tile.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	tile.region_enabled = true
	tile.region_rect = Rect2(0, 0, 1280, 32)
	floor_root.add_child(tile)

	var found := Polygon2D.new()
	found.name = "Foundation"
	found.polygon = PackedVector2Array([
		Vector2(-320.0, 32.0), Vector2(960.0, 32.0),
		Vector2(960.0, 96.0), Vector2(-320.0, 96.0),
	])
	found.color = Color(0.08, 0.06, 0.1, 1.0)
	floor_root.add_child(found)


func _setup_light() -> void:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	glow.texture = tex
	glow.position = NOROI_POS + Vector2(0.0, -24.0)
	glow.color = Color(0.85, 0.8, 1.0, 1.0)
	glow.energy = 0.9
	glow.texture_scale = 0.7


func _setup_onion_and_ghost() -> void:
	_noroi_onion_prev = _make_onion("NoroiOnionPrev", NOROI_POS, Vector2(0.0, -44.0), Color(0.28, 0.58, 1.0, 0.35))
	_noroi_onion_next = _make_onion("NoroiOnionNext", NOROI_POS, Vector2(0.0, -44.0), Color(0.95, 0.28, 0.42, 0.28))
	_shilda_onion_prev = _make_onion("ShildaOnionPrev", SHILDA_POS, Vector2(0.0, -59.0), Color(0.28, 0.58, 1.0, 0.35))
	_shilda_onion_next = _make_onion("ShildaOnionNext", SHILDA_POS, Vector2(0.0, -59.0), Color(0.95, 0.28, 0.42, 0.28))

	_ghost_sprite = AnimatedSprite2D.new()
	_ghost_sprite.name = "GhostCompare"
	_ghost_sprite.position = GHOST_POS
	_ghost_sprite.offset = Vector2(0.0, -59.0)
	_ghost_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ghost_sprite.sprite_frames = _prod_shilda_frames
	_ghost_sprite.visible = false
	stage.add_child(_ghost_sprite)
	stage.move_child(_ghost_sprite, shilda.get_index() + 1)


func _make_onion(node_name: String, pos: Vector2, off: Vector2, tint: Color) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = node_name
	s.position = pos
	s.offset = off
	s.modulate = tint
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.visible = false
	stage.add_child(s)
	if node_name.ends_with("Prev"):
		stage.move_child(s, noroi.get_index())
	return s


func _setup_heatmaps() -> void:
	var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/meta/character_palettes.json"))
	for actor: AnimatedSprite2D in [noroi, shilda]:
		var colors := {}
		for ramp in config[String(actor.name).to_lower()].ramps.values():
			for code in ramp:
				colors[Color(code).to_rgba32()] = true
		_ramps.append(colors)
		var overlay := Sprite2D.new()
		overlay.name = "PixelErrors"
		overlay.offset = actor.offset
		overlay.visible = false
		actor.add_child(overlay)
		_heatmaps.append(overlay)


func _update_heatmap(actor: AnimatedSprite2D, index: int) -> void:
	var overlay := _heatmaps[index]
	overlay.flip_h = actor.flip_h
	var texture := actor.sprite_frames.get_frame_texture(actor.animation, actor.frame)
	if not texture or overlay.get_meta(&"source_id", 0) == texture.get_instance_id():
		return
	overlay.set_meta(&"source_id", texture.get_instance_id())
	var img := texture.get_image()
	var mask := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var pixel := img.get_pixel(x, y)
			if pixel.a == 0:
				continue
			if pixel.a < 1:
				mask.set_pixel(x, y, Color.GREEN)
			elif _isolated(img, x, y):
				mask.set_pixel(x, y, Color.YELLOW)
			elif not _ramps[index].has(pixel.to_rgba32()):
				mask.set_pixel(x, y, Color.MAGENTA)
	overlay.texture = ImageTexture.create_from_image(mask)


func _isolated(img: Image, x: int, y: int) -> bool:
	for j in range(maxi(0, y - 1), mini(y + 2, img.get_height())):
		for k in range(maxi(0, x - 1), mini(x + 2, img.get_width())):
			if (k != x or j != y) and img.get_pixel(k, j).a == 1.0:
				return false
	return true


func _sanitize_live_hud() -> void:
	if live_hud == null:
		return
	var safe := live_hud.get_node_or_null("SafeArea")
	if safe:
		for child in safe.get_children():
			if child.name == "Dialogue":
				continue
			if child is CanvasItem:
				(child as CanvasItem).visible = false
	for child in live_hud.get_children():
		if child.name == "SafeArea":
			continue
		if child is CanvasItem:
			(child as CanvasItem).visible = false


# --- Durum değiştiriciler ---

func _apply_region(idx: int) -> void:
	_region_idx = posmod(idx, REGIONS.size())
	var reg := REGIONS[_region_idx]
	var is_void := reg == "void"
	_void_checker.visible = is_void
	floor_root.visible = not is_void
	var layer_names := ["far", "mid", "front"]
	for i in range(3):
		_bg_sprites[i].visible = not is_void
		if not is_void:
			var path := "res://assets/backgrounds/%s/%s.png" % [reg, layer_names[i]]
			if ResourceLoader.exists(path):
				_bg_sprites[i].texture = load(path)
	if _opt_region and _opt_region.selected != _region_idx:
		_opt_region.select(_region_idx)
	_refresh_ui_labels()


func _set_zoom(idx: int) -> void:
	_zoom_idx = clampi(idx, 0, ZOOMS.size() - 1)
	if _zoom_idx == 0:
		_pan_offset = Vector2.ZERO
	_apply_viewport_and_camera()
	_refresh_ui_labels()


func _toggle_aspect() -> void:
	_wide_20_9 = not _wide_20_9
	_apply_viewport_and_camera()
	_refresh_ui_labels()


func _apply_viewport_and_camera() -> void:
	var target_size := Vector2i(800, 360) if _wide_20_9 else Vector2i(640, 360)
	if stage.size != target_size:
		stage.size = target_size
	var z := float(ZOOMS[_zoom_idx])
	cam.zoom = Vector2(z, z)
	if _zoom_idx == 0:
		# 1×'te daima gerçek oda kamerası merkezi (320, 180) korunur.
		cam.position = Vector2(320.0, 180.0)
	else:
		var base := Vector2(320.0, 240.0)
		match FOCUS_MODES[_focus_idx]:
			"Noroi":
				base = NOROI_POS + Vector2(0.0, -40.0)
			"Shilda":
				base = SHILDA_POS + Vector2(0.0, -48.0)
			"Feet":
				base = Vector2(320.0, FLOOR_Y - 6.0)
		cam.position = (base + _pan_offset).round()
	cam.force_update_scroll()
	if _guides_on:
		guides.queue_redraw()


func _apply_dark_room(enabled: bool) -> void:
	_dark_on = enabled
	dark_room.visible = _dark_on
	dark_room.color = Color(0.16, 0.13, 0.2, 1.0)
	glow.enabled = _dark_on
	_refresh_ui_labels()


func _apply_silhouette(enabled: bool) -> void:
	_silhouette_on = enabled
	shilda.modulate = SILHOUETTE_MODULATE if _silhouette_on else Color.WHITE
	_refresh_ui_labels()


func _apply_guides(enabled: bool) -> void:
	_guides_on = enabled
	guides.visible = _guides_on
	if _guides_on:
		guides.queue_redraw()
	_refresh_ui_labels()


func _apply_onion(enabled: bool) -> void:
	_onion_on = enabled
	_noroi_onion_prev.visible = _onion_on
	_noroi_onion_next.visible = _onion_on
	_shilda_onion_prev.visible = _onion_on
	_shilda_onion_next.visible = _onion_on
	if _onion_on:
		_sync_onion_sprites()
	_refresh_ui_labels()


func _toggle_shilda_flip() -> void:
	shilda.flip_h = not shilda.flip_h
	_sync_onion_sprites()
	_refresh_ui_labels()


func _toggle_play_pause() -> void:
	_paused = not _paused
	if _paused:
		noroi.pause()
		shilda.pause()
	else:
		_apply_fps_mode(_fps_mode_idx)
		noroi.play()
		shilda.play()
	_refresh_ui_labels()


func _step_frames(delta_step: int) -> void:
	if not _paused:
		_paused = true
		noroi.pause()
		shilda.pause()
	_step_sprite(noroi, delta_step)
	_step_sprite(shilda, delta_step)
	if _onion_on:
		_sync_onion_sprites()
	if _split_on:
		_sync_ghost_sprite()
	_refresh_ui_labels()


func _step_sprite(spr: AnimatedSprite2D, delta_step: int) -> void:
	if spr.sprite_frames == null or not spr.sprite_frames.has_animation(spr.animation):
		return
	var count := spr.sprite_frames.get_frame_count(spr.animation)
	if count <= 0:
		return
	spr.frame = posmod(spr.frame + delta_step, count)
	spr.frame_progress = 0.0


func _select_noroi_clip(idx: int) -> void:
	if _noroi_clips.is_empty():
		return
	var i := posmod(idx, _noroi_clips.size())
	var anim := StringName(_noroi_clips[i])
	if noroi.sprite_frames and noroi.sprite_frames.has_animation(anim):
		noroi.animation = anim
		noroi.frame = 0
		noroi.frame_progress = 0.0
		_apply_fps_to(noroi)
		if not _paused:
			noroi.play(anim)
	if _opt_noroi_clip and _opt_noroi_clip.selected != i:
		_opt_noroi_clip.select(i)
	if _onion_on:
		_sync_onion_sprites()
	_refresh_ui_labels()


func _cycle_noroi_clip(delta_i: int) -> void:
	var cur := _noroi_clips.find(String(noroi.animation))
	_select_noroi_clip(cur + delta_i)


func _select_shilda_clip(idx: int) -> void:
	if _shilda_clips.is_empty():
		return
	var i := posmod(idx, _shilda_clips.size())
	var anim := StringName(_shilda_clips[i])
	if shilda.sprite_frames and shilda.sprite_frames.has_animation(anim):
		shilda.animation = anim
		shilda.frame = 0
		shilda.frame_progress = 0.0
		_apply_fps_to(shilda)
		if not _paused:
			shilda.play(anim)
	if _opt_shilda_clip and _opt_shilda_clip.selected != i:
		_opt_shilda_clip.select(i)
	if _onion_on:
		_sync_onion_sprites()
	if _split_on:
		_sync_ghost_sprite()
	_refresh_ui_labels()


func _cycle_shilda_clip(delta_i: int) -> void:
	var cur := _shilda_clips.find(String(shilda.animation))
	_select_shilda_clip(cur + delta_i)


func _apply_fps_mode(idx: int) -> void:
	_fps_mode_idx = clampi(idx, 0, FPS_MODES.size() - 1)
	_apply_fps_to(noroi)
	_apply_fps_to(shilda)
	if _opt_fps and _opt_fps.selected != _fps_mode_idx:
		_opt_fps.select(_fps_mode_idx)
	_refresh_ui_labels()


func _apply_fps_to(spr: AnimatedSprite2D) -> void:
	var mode: Dictionary = FPS_MODES[_fps_mode_idx]
	if String(mode["kind"]) == "scale":
		spr.speed_scale = float(mode["value"])
	else:
		var base_fps := 8.0
		if spr.sprite_frames and spr.sprite_frames.has_animation(spr.animation):
			base_fps = maxf(spr.sprite_frames.get_animation_speed(spr.animation), 0.1)
		spr.speed_scale = float(mode["value"]) / base_fps


func _sync_onion_sprites() -> void:
	_sync_onion_pair(noroi, _noroi_onion_prev, _noroi_onion_next)
	_sync_onion_pair(shilda, _shilda_onion_prev, _shilda_onion_next)


func _sync_onion_pair(src: AnimatedSprite2D, prev_s: Sprite2D, next_s: Sprite2D) -> void:
	if src.sprite_frames == null or not src.sprite_frames.has_animation(src.animation):
		prev_s.texture = null
		next_s.texture = null
		return
	var count := src.sprite_frames.get_frame_count(src.animation)
	if count <= 1:
		prev_s.texture = null
		next_s.texture = null
		return
	prev_s.texture = src.sprite_frames.get_frame_texture(src.animation, posmod(src.frame - 1, count))
	next_s.texture = src.sprite_frames.get_frame_texture(src.animation, posmod(src.frame + 1, count))
	prev_s.flip_h = src.flip_h
	next_s.flip_h = src.flip_h


# --- Canlı HUD Diyalog & Portre Önizleme ---

func _apply_dialogue(idx: int) -> void:
	_dialogue_idx = posmod(idx, DIALOGUE_PRESETS.size())
	var preset: Dictionary = DIALOGUE_PRESETS[_dialogue_idx]
	var id := String(preset["id"])
	if is_instance_valid(DialogueManager):
		DialogueManager.clear()
	var dlg := _get_live_dialogue_panel()
	if id == "off":
		if dlg:
			dlg.visible = false
		if live_hud:
			live_hud.visible = false
	else:
		if live_hud:
			live_hud.visible = true
		if is_instance_valid(GameState) and GameState.has_method("set_shilda_named"):
			GameState.set_shilda_named(bool(preset["named"]))
		if is_instance_valid(DialogueManager):
			DialogueManager.say(String(preset["speaker"]), String(preset["text"]))
			if DialogueManager.has_method("is_typing") and DialogueManager.is_typing():
				DialogueManager.advance()
		# LiveHUD process_mode=4 olduğu için open_tween'i hemen tamamla (tam opaklık).
		if dlg:
			if dlg.has_meta(&"open_tween"):
				var tw := dlg.get_meta(&"open_tween") as Tween
				if tw and tw.is_valid():
					tw.custom_step(1.0)
			dlg.visible = true
			dlg.modulate.a = 1.0
	_sanitize_live_hud()
	if _opt_dialogue and _opt_dialogue.selected != _dialogue_idx:
		_opt_dialogue.select(_dialogue_idx)
	if _guides_on:
		guides.queue_redraw()
	_refresh_ui_labels()


func _get_live_dialogue_panel() -> Control:
	if live_hud == null:
		return null
	return live_hud.get_node_or_null("SafeArea/Dialogue") as Control


# --- Bellek-içi Staging A/B Hot-Swapper (assets/ ve .tres DOKUNULMAZ) ---

func _scan_staging() -> void:
	_staging_candidates.clear()
	_staging_frames_cache.clear()
	var root_abs := ProjectSettings.globalize_path("res://" + STAGING_REL_DIR)
	if not DirAccess.dir_exists_absolute(root_abs):
		return
	var files: Array[String] = []
	_collect_pngs(root_abs, files)
	files.sort()
	var noroi_dirs_seen: Dictionary = {}
	for abs_path in files:
		var rel := abs_path.trim_prefix(root_abs).trim_prefix("/")
		if rel.contains("/refs/") or rel.begins_with("refs/"):
			continue
		var img := Image.load_from_file(abs_path)
		if img == null or img.is_empty():
			continue
		var w := img.get_width()
		var h := img.get_height()
		if w == 832 and h == 1152:
			_staging_candidates.append({
				"label": "shilda:" + rel,
				"char": "shilda",
				"kind": "sheet",
				"path": abs_path,
				"clip": "observe",
			})
		elif h == 128 and w % 104 == 0:
			_staging_candidates.append({
				"label": "shilda:" + rel,
				"char": "shilda",
				"kind": "strip",
				"path": abs_path,
				"clip": _infer_clip_name(abs_path, _shilda_clips, "observe"),
			})
		elif h == 96 and w % 96 == 0:
			var parent_dir := abs_path.get_base_dir()
			var parent_name := parent_dir.get_file()
			if _noroi_clips.has(parent_name):
				var char_dir := parent_dir.get_base_dir()
				if not noroi_dirs_seen.has(char_dir):
					noroi_dirs_seen[char_dir] = true
					var dir_rel := char_dir.trim_prefix(root_abs).trim_prefix("/")
					_staging_candidates.append({
						"label": "noroi:" + (dir_rel if not dir_rel.is_empty() else "dir"),
						"char": "noroi",
						"kind": "dir",
						"path": char_dir,
						"clip": parent_name,
					})
			else:
				_staging_candidates.append({
					"label": "noroi:" + rel,
					"char": "noroi",
					"kind": "strip",
					"path": abs_path,
					"clip": _infer_clip_name(abs_path, _noroi_clips, "idle"),
				})


func _collect_pngs(dir_abs: String, out: Array[String]) -> void:
	var d := DirAccess.open(dir_abs)
	if d == null:
		return
	d.list_dir_begin()
	var item := d.get_next()
	while not item.is_empty():
		if not item.begins_with("."):
			var full := dir_abs.path_join(item)
			if d.current_is_dir():
				_collect_pngs(full, out)
			elif item.to_lower().ends_with(".png"):
				out.append(full)
		item = d.get_next()
	d.list_dir_end()


func _infer_clip_name(abs_path: String, valid_clips: PackedStringArray, fallback: String) -> String:
	var stem := abs_path.get_file().get_basename().to_lower()
	var parent := abs_path.get_base_dir().get_file().to_lower()
	var sorted: Array[String] = []
	for c in valid_clips:
		sorted.append(c)
	sorted.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	for c in sorted:
		if parent == c or stem == c or stem.contains("_" + c) or stem.begins_with(c + "_"):
			return c
	return fallback


func _toggle_staging() -> void:
	if _staging_idx >= 0:
		_apply_staging_index(-1)
	elif not _staging_candidates.is_empty():
		_apply_staging_index(_selected_candidate % _staging_candidates.size())


func _cycle_staging(step: int) -> void:
	if _staging_candidates.is_empty():
		_scan_staging()
	if not _staging_candidates.is_empty():
		_apply_staging_index(posmod(_selected_candidate + step, _staging_candidates.size()))


func _reload_staging() -> void:
	var prev_path := ""
	if _staging_idx >= 0 and _staging_idx < _staging_candidates.size():
		prev_path = String(_staging_candidates[_staging_idx]["path"])
	_scan_staging()
	var found := -1
	for i in range(_staging_candidates.size()):
		if String(_staging_candidates[i]["path"]) == prev_path:
			found = i
			break
	_apply_staging_index(found)


func _apply_staging_index(idx: int) -> void:
	_staging_idx = idx
	var n_anim := noroi.animation
	var n_frame := noroi.frame
	var s_anim := shilda.animation
	var s_frame := shilda.frame

	noroi.sprite_frames = _cli_noroi_frames if _cli_noroi_frames else _prod_noroi_frames
	shilda.sprite_frames = _cli_shilda_frames if _cli_shilda_frames else _prod_shilda_frames

	if _staging_idx >= 0 and _staging_idx < _staging_candidates.size():
		_selected_candidate = _staging_idx
		var cand: Dictionary = _staging_candidates[_staging_idx]
		var built := _build_candidate_frames(cand)
		if built != null:
			if String(cand["char"]) == "shilda":
				shilda.sprite_frames = built
			else:
				noroi.sprite_frames = built

	_restore_anim_state(noroi, n_anim, n_frame)
	_restore_anim_state(shilda, s_anim, s_frame)
	if _onion_on:
		_sync_onion_sprites()
	if _split_on:
		_sync_ghost_sprite()
	_refresh_ui_labels()


func _restore_anim_state(spr: AnimatedSprite2D, anim: StringName, frame_i: int) -> void:
	if spr.sprite_frames == null or not spr.sprite_frames.has_animation(anim):
		return
	spr.animation = anim
	var count := spr.sprite_frames.get_frame_count(anim)
	spr.frame = clampi(frame_i, 0, maxi(count - 1, 0))
	_apply_fps_to(spr)
	if not _paused:
		spr.play(anim)


func _build_candidate_frames(cand: Dictionary) -> SpriteFrames:
	var key := String(cand["path"])
	if _staging_frames_cache.has(key):
		return _staging_frames_cache[key] as SpriteFrames
	var who := String(cand["char"])
	var kind := String(cand["kind"])
	var base := _prod_shilda_frames if who == "shilda" else _prod_noroi_frames
	if base == null:
		return null
	var dup := base.duplicate(true) as SpriteFrames
	if kind == "sheet":
		var img := Image.load_from_file(key)
		if who != "shilda" or not img or img.get_size() != Vector2i(832, 1152):
			return null
		var tex := ImageTexture.create_from_image(img)
		for anim in dup.get_animation_names():
			for i in range(dup.get_frame_count(anim)):
				var ft := dup.get_frame_texture(anim, i)
				if ft is AtlasTexture:
					var at := (ft as AtlasTexture).duplicate() as AtlasTexture
					at.atlas = tex
					dup.set_frame(anim, i, at, dup.get_frame_duration(anim, i))
	elif kind == "strip":
		var img := Image.load_from_file(key)
		if img == null or img.is_empty():
			return null
		var cell_w := 104 if who == "shilda" else 96
		var cell_h := 128 if who == "shilda" else 96
		if img.get_height() != cell_h or img.get_width() % cell_w != 0:
			return null
		var tex := ImageTexture.create_from_image(img)
		var count := maxi(1, img.get_width() / cell_w)
		var clip := StringName(String(cand["clip"]))
		if not dup.has_animation(clip):
			dup.add_animation(clip)
		dup.clear(clip)
		for i in range(count):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * cell_w, 0, cell_w, cell_h)
			dup.add_frame(clip, at)
		if count == 1:
			var single_at := dup.get_frame_texture(clip, 0)
			if who == "shilda" and clip == &"observe":
				for alias_clip in [&"talk", &"human_idle"]:
					if not dup.has_animation(alias_clip):
						dup.add_animation(alias_clip)
					dup.clear(alias_clip)
					dup.add_frame(alias_clip, single_at)
			elif who == "noroi" and clip == &"idle":
				if not dup.has_animation(&"carry_idle"):
					dup.add_animation(&"carry_idle")
				dup.clear(&"carry_idle")
				dup.add_frame(&"carry_idle", single_at)
	elif kind == "dir":
		var replacements := 0
		for clip in dup.get_animation_names():
			var sub := key.path_join(clip)
			if not DirAccess.dir_exists_absolute(sub):
				continue
			for i in dup.get_frame_count(clip):
				var p := sub.path_join("%02d.png" % i)
				if not FileAccess.file_exists(p):
					continue
				var fimg := Image.load_from_file(p)
				if not fimg or fimg.get_size() != Vector2i(dup.get_frame_texture(clip, i).get_size()):
					return null
				dup.set_frame(clip, i, ImageTexture.create_from_image(fimg), dup.get_frame_duration(clip, i))
				replacements += 1
		if replacements == 0:
			return null
	_staging_frames_cache[key] = dup
	return dup


func _load_cli_staging(who: String, path_in: String) -> bool:
	var abs_path := path_in
	if path_in.begins_with("res://"):
		abs_path = ProjectSettings.globalize_path(path_in)
	elif not abs_path.is_absolute_path():
		abs_path = ProjectSettings.globalize_path("res://" + path_in)
	var kind := "dir" if DirAccess.dir_exists_absolute(abs_path) else "strip"
	if kind == "strip":
		if not FileAccess.file_exists(abs_path):
			return false
		var img := Image.load_from_file(abs_path)
		if img != null and img.get_width() == 832 and img.get_height() == 1152:
			kind = "sheet"
	var clip := _infer_clip_name(abs_path, _shilda_clips if who == "shilda" else _noroi_clips, "observe" if who == "shilda" else "idle")
	var cand := {"label": who + ":" + abs_path.get_file(), "char": who, "kind": kind, "path": abs_path, "clip": clip}
	var built := _build_candidate_frames(cand)
	if built == null:
		return false
	if who == "shilda":
		_cli_shilda_frames = built
		_cli_shilda_label = String(cand["label"])
		shilda.sprite_frames = built
		_restore_anim_state(shilda, shilda.animation, shilda.frame)
	else:
		_cli_noroi_frames = built
		_cli_noroi_label = String(cand["label"])
		noroi.sprite_frames = built
		_restore_anim_state(noroi, noroi.animation, noroi.frame)
	_refresh_ui_labels()
	return true


func _toggle_split() -> void:
	_split_on = not _split_on
	_ghost_sprite.visible = _split_on
	if _split_on:
		_sync_ghost_sprite()
	_refresh_ui_labels()


func _sync_ghost_sprite() -> void:
	var is_noroi_cand := _staging_idx >= 0 and _staging_idx < _staging_candidates.size() and String(_staging_candidates[_staging_idx]["char"]) == "noroi"
	if is_noroi_cand:
		_ghost_sprite.sprite_frames = _prod_noroi_frames
		_ghost_sprite.offset = Vector2(0.0, -44.0)
		_ghost_sprite.position = Vector2(204.0, FLOOR_Y)
		_ghost_sprite.flip_h = noroi.flip_h
		_ghost_sprite.animation = noroi.animation
		var cnt := _prod_noroi_frames.get_frame_count(noroi.animation) if _prod_noroi_frames.has_animation(noroi.animation) else 1
		_ghost_sprite.frame = clampi(noroi.frame, 0, maxi(cnt - 1, 0))
	else:
		_ghost_sprite.sprite_frames = _prod_shilda_frames
		_ghost_sprite.offset = Vector2(0.0, -59.0)
		_ghost_sprite.position = GHOST_POS
		_ghost_sprite.flip_h = shilda.flip_h
		_ghost_sprite.animation = shilda.animation
		var cnt := _prod_shilda_frames.get_frame_count(shilda.animation) if _prod_shilda_frames.has_animation(shilda.animation) else 1
		_ghost_sprite.frame = clampi(shilda.frame, 0, maxi(cnt - 1, 0))


# --- Cetvel, Hitbox & Diyalog Sınırı Çizimi ---

func _draw_guides() -> void:
	# 1. Zemin çizgisi (y = 288)
	guides.draw_line(Vector2(-160.0, FLOOR_Y), Vector2(800.0, FLOOR_Y), Color(0.88, 0.28, 0.38, 0.92), 1.0)

	# 2. Noroi 74 px hedef yüksekliği (y = 214) ve 96×96 hücre + hitbox
	var noroi_top := FLOOR_Y - NOROI_HEIGHT_PX
	guides.draw_line(Vector2(NOROI_POS.x - 48.0, noroi_top), Vector2(NOROI_POS.x + 48.0, noroi_top), Color(0.62, 0.72, 0.85, 0.9), 1.0)
	guides.draw_rect(Rect2(NOROI_POS.x - 48.0, NOROI_POS.y - 44.0 - 48.0, 96.0, 96.0), Color(0.62, 0.72, 0.85, 0.32), false, 1.0)
	# Noroi çarpışma kutusu (18×36) ve saldırı kutusu (28×24)
	guides.draw_rect(Rect2(NOROI_POS.x - 9.0, FLOOR_Y - 36.0, 18.0, 36.0), Color(0.45, 0.85, 0.55, 0.25), true)
	guides.draw_rect(Rect2(NOROI_POS.x - 9.0, FLOOR_Y - 36.0, 18.0, 36.0), Color(0.45, 0.85, 0.55, 0.75), false, 1.0)
	guides.draw_rect(Rect2(NOROI_POS.x + 14.0, FLOOR_Y - 32.0, 28.0, 24.0), Color(0.85, 0.32, 0.42, 0.45), false, 1.0)
	guides.draw_rect(Rect2(NOROI_POS.x - 12.0, FLOOR_Y - 46.0, 64.0, 56.0), Color(Palette.PALE_LILAC, 0.6), false, 1.0)

	# 3. Shilda 89 px hedef yüksekliği (y = 199) ve 104×128 hücre + hitbox
	var shilda_top := FLOOR_Y - SHILDA_HEIGHT_PX
	guides.draw_line(Vector2(SHILDA_POS.x - 52.0, shilda_top), Vector2(SHILDA_POS.x + 52.0, shilda_top), Color(0.83, 0.71, 0.65, 0.92), 1.0)
	guides.draw_rect(Rect2(SHILDA_POS.x - 52.0, SHILDA_POS.y - 59.0 - 64.0, 104.0, 128.0), Color(0.83, 0.71, 0.65, 0.32), false, 1.0)
	# Shilda çarpışma kutusu (28×56) ve blocker (36×64)
	guides.draw_rect(Rect2(SHILDA_POS.x - 14.0, FLOOR_Y - 56.0, 28.0, 56.0), Color(0.85, 0.55, 0.35, 0.22), true)
	guides.draw_rect(Rect2(SHILDA_POS.x - 14.0, FLOOR_Y - 56.0, 28.0, 56.0), Color(0.85, 0.55, 0.35, 0.72), false, 1.0)
	guides.draw_rect(Rect2(SHILDA_POS.x - 18.0, FLOOR_Y - 60.0, 36.0, 64.0), Color(Palette.PALE_LILAC, 0.45), false, 1.0)

	# 4. Diyalog alt sınırı: y = 194 (referans) + canlı Dialogue alt kenarı
	guides.draw_dashed_line(Vector2(-160.0, LEGACY_DIALOGUE_BOTTOM_Y), Vector2(800.0, LEGACY_DIALOGUE_BOTTOM_Y), Color(0.95, 0.62, 0.32, 0.85), 1.0, 4.0)
	var dlg := _get_live_dialogue_panel()
	if dlg and dlg.visible:
		var live_bottom := (stage.get_canvas_transform().affine_inverse() * dlg.get_global_rect().end).y
		if absf(live_bottom - LEGACY_DIALOGUE_BOTTOM_Y) > 0.5:
			guides.draw_line(Vector2(-160.0, live_bottom), Vector2(800.0, live_bottom), Color(Palette.IVORY, 0.75), 1.0)

	# 5. 20:9 modunda 16:9 (0..640) güvenli çerçeve sınırları
	if _wide_20_9:
		guides.draw_dashed_line(Vector2(0.0, 0.0), Vector2(0.0, 360.0), Color(Palette.PALE_LILAC, 0.65), 1.0, 4.0)
		guides.draw_dashed_line(Vector2(640.0, 0.0), Vector2(640.0, 360.0), Color(Palette.PALE_LILAC, 0.65), 1.0, 4.0)


# --- İnce Geliştirici Konsolu ([H] ile gizlenir) ---

func _build_console_ui() -> void:
	for c in console.get_children():
		c.queue_free()

	var top_panel := _make_bar_panel(true)
	console.add_child(top_panel)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 4)
	top_panel.add_child(top)

	_opt_region = _make_option(REGIONS, _apply_region)
	top.add_child(_opt_region)

	_btn_zoom = _make_button("1×", func() -> void: _set_zoom((_zoom_idx + 1) % ZOOMS.size()))
	top.add_child(_btn_zoom)

	_opt_focus = _make_option(FOCUS_MODES, func(i: int) -> void:
		_focus_idx = i
		_pan_offset = Vector2.ZERO
		_apply_viewport_and_camera()
	)
	top.add_child(_opt_focus)

	_btn_aspect = _make_button("16:9", _toggle_aspect)
	top.add_child(_btn_aspect)

	_btn_dark = _make_button("Dark", func() -> void: _apply_dark_room(not _dark_on))
	top.add_child(_btn_dark)

	_btn_sil = _make_button("Sil", func() -> void: _apply_silhouette(not _silhouette_on))
	top.add_child(_btn_sil)

	_btn_guides = _make_button("Guides", func() -> void: _apply_guides(not _guides_on))
	_btn_guides.tooltip_text = "G · Cetvel    M · Kusurlar (yeşil alfa, sarı tek piksel, mor palet dışı)"
	top.add_child(_btn_guides)

	_btn_onion = _make_button("Onion", func() -> void: _apply_onion(not _onion_on))
	top.add_child(_btn_onion)

	var dlg_labels: Array[String] = []
	for p in DIALOGUE_PRESETS:
		dlg_labels.append("Dlg:" + String(p["label"]))
	_opt_dialogue = _make_option(dlg_labels, _apply_dialogue)
	top.add_child(_opt_dialogue)

	_btn_ab = _make_button("A/B", _toggle_staging)
	_btn_ab.tooltip_text = "Tab · Oyun ve aday arasında geçiş    Shift+Tab · Sonraki aday    R · Yeniden tara"
	top.add_child(_btn_ab)
	top.add_child(_make_button("›", func() -> void: _cycle_staging(1)))

	_btn_split = _make_button("Split", _toggle_split)
	top.add_child(_btn_split)

	var bot_panel := _make_bar_panel(false)
	console.add_child(bot_panel)
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 4)
	bot_panel.add_child(bot)

	var n_list: Array[String] = []
	for c in _noroi_clips:
		n_list.append("N:" + c)
	_opt_noroi_clip = _make_option(n_list, _select_noroi_clip)
	bot.add_child(_opt_noroi_clip)

	var s_list: Array[String] = []
	for c in _shilda_clips:
		s_list.append("S:" + c)
	_opt_shilda_clip = _make_option(s_list, _select_shilda_clip)
	bot.add_child(_opt_shilda_clip)

	_btn_play = _make_button("Pause", _toggle_play_pause)
	bot.add_child(_btn_play)

	bot.add_child(_make_button("<", func() -> void: _step_frames(-1)))
	bot.add_child(_make_button(">", func() -> void: _step_frames(1)))

	var fps_labels: Array[String] = []
	for fm in FPS_MODES:
		fps_labels.append(String(fm["label"]))
	_opt_fps = _make_option(fps_labels, _apply_fps_mode)
	bot.add_child(_opt_fps)

	_btn_flip = _make_button("FlipS", _toggle_shilda_flip)
	bot.add_child(_btn_flip)

	_lbl_status = Label.new()
	_lbl_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_status.clip_text = true
	_lbl_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl_status.add_theme_font_size_override("font_size", 10)
	_lbl_status.add_theme_color_override("font_color", Palette.IVORY)
	bot.add_child(_lbl_status)


func _make_bar_panel(is_top: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.anchor_left = 0.0
	p.anchor_right = 1.0
	if is_top:
		p.anchor_top = 0.0
		p.anchor_bottom = 0.0
		p.offset_top = 2.0
		p.offset_bottom = 26.0
	else:
		p.anchor_top = 1.0
		p.anchor_bottom = 1.0
		p.offset_top = -26.0
		p.offset_bottom = -2.0
	p.offset_left = 4.0
	p.offset_right = -4.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(Palette.VOID, 0.84)
	sb.border_color = Palette.STONE
	sb.set_border_width_all(1)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	p.add_theme_stylebox_override("panel", sb)
	return p


func _make_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 10)
	b.pressed.connect(cb)
	return b


func _make_option(items: Array[String], cb: Callable) -> OptionButton:
	var o := OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	o.add_theme_font_size_override("font_size", 10)
	for item in items:
		o.add_item(item)
	o.item_selected.connect(cb)
	return o


func _refresh_ui_labels() -> void:
	if _btn_zoom == null:
		return
	_btn_zoom.text = "%d×" % ZOOMS[_zoom_idx]
	_btn_aspect.text = "20:9" if _wide_20_9 else "16:9"
	_btn_dark.modulate = Palette.CRIMSON if _dark_on else Color.WHITE
	_btn_sil.modulate = Palette.PALE_LILAC if _silhouette_on else Color.WHITE
	_btn_guides.modulate = Palette.CRIMSON if _guides_on else Color.WHITE
	_btn_onion.modulate = Palette.PALE_LILAC if _onion_on else Color.WHITE
	_btn_split.modulate = Palette.CRIMSON if _split_on else Color.WHITE
	_btn_play.text = "Play" if _paused else "Pause"
	_btn_flip.text = "S:L" if shilda.flip_h else "S:R"
	if _staging_idx < 0:
		_btn_ab.text = "A · %d" % _staging_candidates.size()
		_btn_ab.modulate = Color.WHITE
	else:
		_btn_ab.text = "B · %d" % (_staging_idx + 1)
		_btn_ab.modulate = Palette.CRIMSON
	_update_status_line()


func _update_status_line() -> void:
	if _lbl_status == null:
		return
	var src := "prod"
	if _staging_idx >= 0 and _staging_idx < _staging_candidates.size():
		src = String(_staging_candidates[_staging_idx]["label"])
	elif not _cli_noroi_label.is_empty() or not _cli_shilda_label.is_empty():
		var cli_parts: PackedStringArray = PackedStringArray()
		if not _cli_noroi_label.is_empty():
			cli_parts.append(_cli_noroi_label)
		if not _cli_shilda_label.is_empty():
			cli_parts.append(_cli_shilda_label)
		src = " + ".join(cli_parts)
	_lbl_status.text = "N[%d] S[%d]  %s" % [noroi.frame, shilda.frame, src.get_file()]
	_lbl_status.tooltip_text = src


# --- CLI Matris Yakalayıcı (-- --capture <out_dir>) ---

func _capture_with_display() -> void:
	# Godot's dummy renderer cannot read back a SubViewport. Use a real GL
	# context and pass through the original user arguments and exit status.
	var executable := OS.get_executable_path()
	var args := PackedStringArray(["--path", ProjectSettings.globalize_path("res://"),
		"--windowed", "--resolution", "640x360", "--audio-driver", "Dummy",
		"res://scenes/dev/character_lab.tscn", "--"])
	args.append_array(OS.get_cmdline_user_args())
	if FileAccess.file_exists("/usr/bin/xvfb-run"):
		args = PackedStringArray(["-a", executable]) + args
		executable = "/usr/bin/xvfb-run"
	elif OS.get_environment("DISPLAY").is_empty() and OS.get_environment("WAYLAND_DISPLAY").is_empty():
		push_error("CharacterLab: PNG capture requires xvfb-run or a display.")
		get_tree().quit(2)
		return
	var output := []
	var exit_code := OS.execute(executable, args, output, true)
	for line in output:
		print(line)
	get_tree().quit(exit_code if exit_code >= 0 else 2)


func _parse_cli_args() -> Dictionary:
	var out := {"capture_dir": "", "staging_shilda": "", "staging_noroi": "", "full": false}
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		var a := args[i]
		if (a == "--capture" or a == "--out") and i + 1 < args.size():
			out["capture_dir"] = args[i + 1]
			i += 2
		elif a == "--staging-shilda" and i + 1 < args.size():
			out["staging_shilda"] = args[i + 1]
			i += 2
		elif a == "--staging-noroi" and i + 1 < args.size():
			out["staging_noroi"] = args[i + 1]
			i += 2
		elif a == "--auto-capture-matrix":
			out.full = true
			if i + 1 < args.size() and not args[i + 1].begins_with("--"):
				i += 1
				out.capture_dir = args[i]
			elif String(out["capture_dir"]).is_empty():
				out["capture_dir"] = "/tmp/trr_lab_matrix"
			i += 1
		else:
			i += 1
	return out


func _save_stage_shot(out_dir: String, filename: String) -> bool:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var tex := stage.get_texture()
	if tex == null:
		push_warning("CharacterLab: Stage texture unavailable (headless?)")
		return false
	var img := tex.get_image()
	if img == null or img.is_empty():
		push_warning("CharacterLab: Empty viewport image for " + filename)
		return false
	var abs_path := out_dir.path_join(filename)
	var err := img.save_png(abs_path)
	if err != OK:
		push_warning("CharacterLab: Failed saving %s (err=%d)" % [abs_path, err])
		return false
	print("CAPTURE_OK ", abs_path)
	return true


func _run_capture_matrix(out_dir: String, full: bool) -> void:
	console.visible = false
	_paused = true
	noroi.pause()
	shilda.pause()
	if DirAccess.make_dir_recursive_absolute(out_dir) != OK:
		push_error("CharacterLab: Cannot create " + out_dir)
		get_tree().quit(2)
		return

	var shots: Array[Dictionary] = [
		{"file": "01_awakening_1x_clean.png", "reg": 0, "zoom": 0, "wide": false, "dark": false, "sil": false, "guides": false, "dlg": 0, "n": "idle", "s": "observe", "flip": true},
		{"file": "02_awakening_1x_dark.png", "reg": 0, "zoom": 0, "wide": false, "dark": true, "sil": false, "guides": false, "dlg": 0, "n": "idle", "s": "observe", "flip": true},
		{"file": "03_awakening_1x_dlg_noroi.png", "reg": 0, "zoom": 0, "wide": false, "dark": false, "sil": false, "guides": false, "dlg": 1, "n": "idle", "s": "observe", "flip": true},
		{"file": "04_awakening_1x_dlg_shilda.png", "reg": 0, "zoom": 0, "wide": false, "dark": false, "sil": false, "guides": false, "dlg": 2, "n": "idle", "s": "talk", "flip": true},
		{"file": "05_awakening_1x_dlg_unknown.png", "reg": 0, "zoom": 0, "wide": false, "dark": false, "sil": true, "guides": false, "dlg": 3, "n": "idle", "s": "observe", "flip": true},
		{"file": "06_awakening_1x_dlg_x.png", "reg": 0, "zoom": 0, "wide": false, "dark": false, "sil": false, "guides": false, "dlg": 4, "n": "idle", "s": "observe", "flip": true},
		{"file": "07_awakening_1x_dlg_narrator.png", "reg": 0, "zoom": 0, "wide": false, "dark": false, "sil": false, "guides": false, "dlg": 5, "n": "idle", "s": "observe", "flip": true},
		{"file": "08_mirrors_1x_guides.png", "reg": 4, "zoom": 0, "wide": false, "dark": false, "sil": false, "guides": true, "dlg": 2, "n": "idle", "s": "observe", "flip": false},
		{"file": "09_core_20x9_dlg_shilda.png", "reg": 5, "zoom": 0, "wide": true, "dark": false, "sil": false, "guides": true, "dlg": 2, "n": "idle", "s": "human_idle", "flip": true},
		{"file": "10_decay_4x_pair.png", "reg": 1, "zoom": 2, "wide": false, "dark": false, "sil": false, "guides": true, "dlg": 0, "n": "idle", "s": "observe", "flip": false},
		{"file": "11_library_1x_dark.png", "reg": 2, "zoom": 0, "wide": false, "dark": true, "sil": false, "guides": false, "dlg": 0, "n": "idle", "s": "observe", "flip": true},
		{"file": "12_experiment_1x_silhouette.png", "reg": 3, "zoom": 0, "wide": false, "dark": false, "sil": true, "guides": false, "dlg": 0, "n": "idle", "s": "observe", "flip": true},
	]

	if full:
		shots.clear()
		for region in range(6):
			for dark in [false, true]:
				for dlg in DIALOGUE_PRESETS.size():
					for zoom_idx in [0, 2]:
						var filename := "%s_%s_%s_%dx.png" % [REGIONS[region],
							"dark" if dark else "light", DIALOGUE_PRESETS[dlg].id, ZOOMS[zoom_idx]]
						shots.append({"file": filename, "reg": region, "zoom": zoom_idx,
							"wide": false, "dark": dark, "sil": false, "guides": false,
							"dlg": dlg, "n": "idle", "s": "observe", "flip": true})

	var saved := 0
	for shot in shots:
		_apply_region(int(shot["reg"]))
		_wide_20_9 = bool(shot["wide"])
		_focus_idx = 0
		_pan_offset = Vector2.ZERO
		if int(shot.zoom) == 2:
			# Show faces below the medallion, or the entire 89 px figure without it.
			_pan_offset.y = -46.0 if int(shot.dlg) != 0 else 4.0
		_set_zoom(int(shot["zoom"]))
		_apply_dark_room(bool(shot["dark"]))
		_apply_silhouette(bool(shot["sil"]))
		_apply_guides(bool(shot["guides"]))
		shilda.flip_h = bool(shot["flip"])
		var ni := _noroi_clips.find(String(shot["n"]))
		if ni >= 0:
			_select_noroi_clip(ni)
		var si := _shilda_clips.find(String(shot["s"]))
		if si >= 0:
			_select_shilda_clip(si)
		_apply_dialogue(int(shot["dlg"]))
		if await _save_stage_shot(out_dir, String(shot["file"])):
			saved += 1

	_apply_dialogue(0)
	print("CHARACTER_LAB_CAPTURE_DONE saved=%d total=%d" % [saved, shots.size()])
	get_tree().quit(0 if saved == shots.size() else 1)
