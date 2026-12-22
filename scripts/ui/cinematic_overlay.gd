class_name CinematicOverlay
extends CanvasLayer
## 2D gotik anime ara sahne oynatıcısı (Theora .ogv + Ken Burns .png yedeği).
## Tek satırla çağrılır: `await CinematicOverlay.play_once(get_tree(), "cs01_awakening_rift")`
## Bayrak yazmayan serbest klip: `await CinematicOverlay.play_clip(get_tree(), id, ogv, png, cues, sfx)`

signal finished

const CINEMATICS_DIR := "res://assets/cinematics"
const GATE_SOURCE := &"cinematic_overlay"  ## Önek; her örnek kendi `cinematic_<id>` anahtarını kullanır.

const COLOR_LETTERBOX := Color("#09060a")
const COLOR_SCRIM := Color(0.035, 0.024, 0.039, 0.90)
const COLOR_SCRIM_BORDER := Color(0.494, 0.176, 0.227, 0.38)
const COLOR_SUBTITLE := Color("#EAE2E4")
const COLOR_OUTLINE := Color("#09060a")
const COLOR_BTN_BG := Color(0.086, 0.063, 0.106, 0.80)
const COLOR_BTN_BG_HOVER := Color(0.165, 0.098, 0.145, 0.92)
const COLOR_BTN_BORDER := Color(0.620, 0.498, 0.471, 0.55)
const COLOR_BTN_BORDER_HOVER := Color(0.851, 0.357, 0.431, 0.92)

const DEFAULT_DURATION_SEC := 5.0
const VIDEO_WATCHDOG_PAD_SEC := 0.85
const FADE_IN_SEC := 0.20
const FADE_OUT_SEC := 0.22
const SKIP_FADE_OUT_SEC := 0.12
const SKIP_GRACE_SEC := 0.55
const HEADLESS_SETTLE_SEC := 0.01

const FONT_REG_PATH := "res://assets/fonts/PixeloidSans.ttf"
const SUBTITLE_BASE_SIZE := 16
const SKIP_BTN_BASE_SIZE := 14

## Kanonik ara sahneler ve 2 zamanlı Türkçe altyazı dizileri.
const CUTSCENES := {
	"cs01_awakening_rift": [
		"Saat 03:14'te durmuş. Düştüğün yerde bedenin kalıyor.",
		"Koridorun ucunda biri duruyor; her uyanışını izliyor.",
	],
	"cs02_shilda_garden": [
		"Mühür yüzünden sana el kaldırıyorum. İstesem de duramıyorum.",
		"Her düştüğünde yanına o kırmızı çiçeği koyan bendim.",
	],
	"cs03_subject_14": [
		"1995, Denek 14. Belgeyi kendin imzaladın; o gece hafızanı sildiler.",
		"Göğsünün solunda bir iz kaldı. Oraya ne koyduklarını kayda geçmediler.",
	],
	"cs04_night_1927": [
		"17 Haziran 1927, saat 03:14. Tesisteki tüm saatler durdu.",
		"Kapılar dışarıdan kilitlendi. Camın arkasında biri durup içeriyi izledi.",
	],
	"cs05_memory_book": [
		"Kızıl cildin üstünde kendi adın yazıyor; sayfalar eski ölümlerinle dolu.",
		"Her düşüşte unuttuğun her anı, Unutulanların Kitabı senin için sakladı.",
	],
	"cs06_new_horizon": [
		"Gerçek rüzgâr yüzünüze vuruyor; gökte devasa Kızıl Ay yükseliyor.",
		"İkiniz de özgürsünüz. X'in izi bu yeni dünyanın ötesine uzanıyor.",
	],
	"cs06_new_horizon_apart": [
		"Gerçek rüzgâr yüzüne vuruyor; gökte devasa Kızıl Ay yükseliyor.",
		"Eşik geride kaldı. X'in izi bu yeni dünyanın ötesine uzanıyor.",
	],
}

## Ayrı medya dosyası yoksa eşleşen ana ara sahnenin .ogv/.png varlığını kullan.
const MEDIA_FALLBACK := {
	"cs06_new_horizon_apart": "cs06_new_horizon",
}

## Zaman damgalı altyazılar (sn). Burada olmayan klipler CUTSCENES'in 2 satırlık orta nokta geçişini kullanır.
const TIMED_SUBTITLES := {
	"cs01_awakening_rift": [
		{"from": 0.3, "to": 3.3, "text": "Saat 03:14'te durmuş."},
		{"from": 3.8, "to": 7.2, "text": "Düştüğün yerde bedenin kalıyor."},
		{"from": 7.8, "to": 11.2, "text": "Koridorun ucunda biri duruyor; her uyanışını izliyor."},
		{"from": 11.6, "to": 14.6, "text": "Sen de ona bakıyorsun."},
		{"from": 15.2, "to": 17.7, "text": "Gitmiş. Geriye bir zambak kalmış."},
	],
}

## Zaman damgalı sesler (sn); AudioManager.play_sfx ile çalınır.
const TIMED_SFX := {
	"cs01_awakening_rift": [
		{"at": 0.0, "id": &"clock_tick", "db": 0.0},
		{"at": 3.6, "id": &"death_chord", "db": -12.0},
		{"at": 7.6, "id": &"curse_whisper", "db": -10.0},
		{"at": 11.2, "id": &"breath", "db": -6.0},
		{"at": 15.1, "id": &"echo_playback", "db": -8.0},
	],
}

const TIMED_TAIL_SEC := 0.3  ## Video yoksa son işaretten sonra ekranda kalma payı.
const SFX_STALE_SEC := 0.6  ## Takılma sonrası bu kadar geciken ses çalınmaz (üst üste binmesin).

static var _active_overlay: CanvasLayer = null
static var _fallback_seen_flags: Dictionary = {}

var _cutscene_id: String = ""
var _subtitles: Array[String] = []
var _elapsed: float = 0.0
var _duration: float = DEFAULT_DURATION_SEC
var _subtitle_index: int = -1
var _closing: bool = false
var _using_video: bool = false
var _video_finished_waiting: bool = false  ## Video bitti, son karede altyazı süresi doluyor.
var _gate_locked: bool = false
var _audio_ducked: bool = false
var _gate_key: StringName = &""
var _emitted_finished: bool = false
var _completed: bool = false
var _timed_cues: Array = []
var _timed_sfx: Array = []
var _sfx_cursor: int = 0
var _cue_time: float = 0.0
var _write_flag: bool = true
var _video_override: String = ""
var _poster_override: String = ""

var _root_control: Control
var _letterbox: ColorRect
var _aspect_box: AspectRatioContainer
var _frame_clip: Control
var _poster_rect: TextureRect
var _video_player: VideoStreamPlayer
var _scrim_band: PanelContainer
var _subtitle_label: Label
var _skip_button: Button
var _fade_curtain: ColorRect
var _sub_tween: Tween
var _ken_burns_tween: Tween
var _fade_tween: Tween


func _init() -> void:
	layer = 35
	process_mode = Node.PROCESS_MODE_ALWAYS
	name = "CinematicOverlay"


## Ara sahneyi dünya bayrağı (`cs_seen_<id>`) kontrolüyle tek seferlik oynatır.
## Headless / TORIMON_TEST / TORIMON_SMOKE ortamlarında videoyu açmadan bayrağı yazar ve <=0.02 sn'de döner.
static func play_once(tree: SceneTree, cutscene_id: String, force: bool = false) -> void:
	if tree == null or tree.root == null:
		return
	if not CUTSCENES.has(cutscene_id):
		push_warning("CinematicOverlay: bilinmeyen ara sahne kimliği: %s" % cutscene_id)
		return
	if not force and has_seen(tree, cutscene_id):
		return

	if is_headless_or_test():
		await tree.create_timer(HEADLESS_SETTLE_SEC, true, false, true).timeout
		## Görülme bayrağı ancak sahne gerçekten bittikten sonra yazılır (D2a-08).
		mark_seen(tree, cutscene_id)
		return

	## Eşzamanlı çağrılar sırayla oynar: biri kapanırken bekleyen ikinci çağrı yenisini açabilir,
	## bu yüzden `if` değil `while` (M-P1-05).
	while is_playing():
		await _active_overlay.finished
	if not force and has_seen(tree, cutscene_id):
		return

	var overlay := new()
	overlay._configure(cutscene_id)
	await _run_overlay(tree, overlay)


## Serbest klip oynatır: dünya bayrağı okumaz/yazmaz, her çağrıda oynar.
## timed_cues: [{"from": sn, "to": sn, "text": String}], timed_sfx: [{"at": sn, "id": StringName, "db": float}]
## Headless / TORIMON_TEST / TORIMON_SMOKE ortamlarında hiçbir şey açmadan <=0.02 sn'de döner.
static func play_clip(tree: SceneTree, clip_id: String, video_res: String, poster_res: String, timed_cues: Array = [], timed_sfx: Array = []) -> void:
	if tree == null or tree.root == null:
		return
	if is_headless_or_test():
		await tree.create_timer(HEADLESS_SETTLE_SEC, true, false, true).timeout
		return
	while is_playing():
		await _active_overlay.finished

	var overlay := new()
	overlay._configure_clip(clip_id, video_res, poster_res, timed_cues, timed_sfx)
	await _run_overlay(tree, overlay)


static func _run_overlay(tree: SceneTree, overlay: CinematicOverlay) -> void:
	_active_overlay = overlay
	var host: Node = tree.current_scene if is_instance_valid(tree.current_scene) else tree.root
	host.add_child(overlay)
	if not overlay._emitted_finished:
		await overlay.finished


## Şu an ekranda kapanmamış bir sinematik var mı?
static func is_playing() -> bool:
	if not is_instance_valid(_active_overlay):
		return false
	if _active_overlay.is_queued_for_deletion():
		return false
	return not bool(_active_overlay.get("_emitted_finished"))


## Etkin (kapanmamış) sinematik örneği; yoksa null.
static func get_active_overlay() -> CanvasLayer:
	return _active_overlay if is_playing() else null


static func flag_name(cutscene_id: String) -> StringName:
	return StringName("cs_seen_" + cutscene_id)


static func video_path(cutscene_id: String) -> String:
	return "%s/%s.ogv" % [CINEMATICS_DIR, cutscene_id]


static func poster_path(cutscene_id: String) -> String:
	return "%s/%s.png" % [CINEMATICS_DIR, cutscene_id]


static func _has_media_file(path: String) -> bool:
	return ResourceLoader.exists(path) or FileAccess.file_exists(path)


static func resolve_video_path(cutscene_id: String) -> String:
	var primary := video_path(cutscene_id)
	if _has_media_file(primary):
		return primary
	var fb := String(MEDIA_FALLBACK.get(cutscene_id, ""))
	if fb != "":
		var alt := video_path(fb)
		if _has_media_file(alt):
			return alt
	return primary


static func resolve_poster_path(cutscene_id: String) -> String:
	var primary := poster_path(cutscene_id)
	if _has_media_file(primary):
		return primary
	var fb := String(MEDIA_FALLBACK.get(cutscene_id, ""))
	if fb != "":
		var alt := poster_path(fb)
		if _has_media_file(alt):
			return alt
	return primary


static func is_headless_or_test() -> bool:
	if DisplayServer.get_name() == "headless":
		return true
	if OS.get_environment("TORIMON_TEST") == "1":
		return true
	if OS.get_environment("TORIMON_SMOKE") == "1":
		return true
	return false


static func has_seen(tree: SceneTree, cutscene_id: String) -> bool:
	var flag := flag_name(cutscene_id)
	var gs := _get_autoload(tree, "GameState")
	if gs != null and gs.has_method("get_world_flag"):
		return bool(gs.call("get_world_flag", flag, false))
	return bool(_fallback_seen_flags.get(String(flag), false))


static func mark_seen(tree: SceneTree, cutscene_id: String) -> void:
	var flag := flag_name(cutscene_id)
	_fallback_seen_flags[String(flag)] = true
	var gs := _get_autoload(tree, "GameState")
	if gs != null and gs.has_method("set_world_flag"):
		gs.call("set_world_flag", flag, true)


static func _get_autoload(tree: SceneTree, node_name: String) -> Node:
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null(node_name)


func _configure(cutscene_id: String) -> void:
	_cutscene_id = cutscene_id
	_subtitles.clear()
	var lines: Variant = CUTSCENES.get(cutscene_id, [])
	if lines is Array:
		for line in lines:
			_subtitles.append(String(line))
	_set_timeline(TIMED_SUBTITLES.get(cutscene_id, []), TIMED_SFX.get(cutscene_id, []))


func _configure_clip(clip_id: String, video_res: String, poster_res: String, cues: Array, sfx: Array) -> void:
	_cutscene_id = clip_id
	_subtitles.clear()
	_write_flag = false
	_video_override = video_res
	_poster_override = poster_res
	_set_timeline(cues, sfx)


func _set_timeline(cues: Array, sfx: Array) -> void:
	_timed_cues = cues.duplicate()
	_timed_sfx = sfx.duplicate()
	_timed_sfx.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.get("at", 0.0)) < float(b.get("at", 0.0)))
	_sfx_cursor = 0
	_cue_time = 0.0
	## Video açılamazsa poster yedeği bütün işaretleri gösterecek kadar sürsün.
	for cue: Dictionary in _timed_cues:
		_duration = maxf(_duration, float(cue.get("to", 0.0)) + TIMED_TAIL_SEC)
	for hit: Dictionary in _timed_sfx:
		_duration = maxf(_duration, float(hit.get("at", 0.0)) + TIMED_TAIL_SEC)


func _ready() -> void:
	_gate_key = StringName("cinematic_%d" % get_instance_id())
	_lock_gate()
	_duck_audio()
	_build_ui()
	_apply_safe_area()
	_connect_interrupts()
	_start_media()
	if _uses_timed_subtitles():
		_subtitle_label.text = ""
		_scrim_band.modulate.a = 0.0
	else:
		_set_subtitle_index(0, false)
	_play_fade_in()


func _exit_tree() -> void:
	## Sahne değişimi / dış queue_free: bekleyen coroutine askıda kalmasın (M-P1-05).
	_disconnect_interrupts()
	_kill_tweens()
	_unduck_audio()
	_release_gate()
	if _active_overlay == self:
		_active_overlay = null
	_emit_finished_once()


func _emit_finished_once() -> void:
	if _emitted_finished:
		return
	_emitted_finished = true
	if _active_overlay == self:
		_active_overlay = null
	finished.emit()


func _kill_tweens() -> void:
	for tw in [_sub_tween, _ken_burns_tween, _fade_tween]:
		if tw != null and (tw as Tween).is_valid():
			(tw as Tween).kill()


## Android geri jesti atlama sayılır; ölüm / ele geçirilme sinematiği temiz biçimde keser.
func _connect_interrupts() -> void:
	var tree := get_tree()
	if tree != null and tree.root != null and not tree.root.go_back_requested.is_connected(_on_go_back_requested):
		tree.root.go_back_requested.connect(_on_go_back_requested)
	var dm := _get_autoload(tree, "DeathManager")
	if dm != null and dm.has_signal(&"death_started") and not dm.is_connected(&"death_started", _on_interrupt_death):
		dm.connect(&"death_started", _on_interrupt_death)
	var cm := _get_autoload(tree, "CurseManager")
	if cm != null and cm.has_signal(&"possession_started") and not cm.is_connected(&"possession_started", _on_interrupt_possession):
		cm.connect(&"possession_started", _on_interrupt_possession)


func _disconnect_interrupts() -> void:
	var tree := get_tree()
	if tree == null:
		return
	if tree.root != null and tree.root.go_back_requested.is_connected(_on_go_back_requested):
		tree.root.go_back_requested.disconnect(_on_go_back_requested)
	var dm := _get_autoload(tree, "DeathManager")
	if dm != null and dm.is_connected(&"death_started", _on_interrupt_death):
		dm.disconnect(&"death_started", _on_interrupt_death)
	var cm := _get_autoload(tree, "CurseManager")
	if cm != null and cm.is_connected(&"possession_started", _on_interrupt_possession):
		cm.disconnect(&"possession_started", _on_interrupt_possession)


func _on_go_back_requested() -> void:
	if _closing or _elapsed < SKIP_GRACE_SEC:
		return
	_finish(true)


func _on_interrupt_death(_reason: Variant = null) -> void:
	_abort()


func _on_interrupt_possession(_a: Variant = null, _b: Variant = null) -> void:
	_abort()


## Kesinti: fade beklemeden kapat; görülme bayrağı yazılmaz (sahne tamamlanmadı).
func _abort() -> void:
	if _emitted_finished:
		return
	_closing = true
	_kill_tweens()
	if _skip_button != null:
		_skip_button.disabled = true
	if _video_player != null and _video_player.is_playing():
		_video_player.stop()
	_unduck_audio()
	_release_gate()
	_emit_finished_once()
	queue_free()


## Çentik / jest çubuğu güvenli alanı: kök kontrolü güvenli dikdörtgene daralt.
func _apply_safe_area() -> void:
	if _root_control == null:
		return
	var vp := get_viewport()
	if vp == null:
		return
	var safe := DisplayServer.get_display_safe_area()
	var screen := DisplayServer.screen_get_size()
	if safe.size.x <= 0 or safe.size.y <= 0 or screen.x <= 0 or screen.y <= 0:
		return
	var vis := vp.get_visible_rect().size
	var sx := vis.x / float(screen.x)
	var sy := vis.y / float(screen.y)
	var left := maxf(0.0, float(safe.position.x) * sx)
	var top := maxf(0.0, float(safe.position.y) * sy)
	var right := maxf(0.0, float(screen.x - safe.end.x) * sx)
	var bottom := maxf(0.0, float(screen.y - safe.end.y) * sy)
	## Yalnız altyazı bandı ve Geç düğmesi içeri alınır; letterbox tam ekran kalır.
	if _scrim_band != null:
		_scrim_band.offset_top -= bottom
		_scrim_band.offset_bottom -= bottom
	if _skip_button != null:
		_skip_button.offset_left -= right
		_skip_button.offset_right -= right
		_skip_button.offset_top += top
		_skip_button.offset_bottom += top
	if left > 0.0 and _scrim_band != null:
		_scrim_band.offset_left = maxf(_scrim_band.offset_left, -vis.x * 0.5 + left + 8.0)


func _process(delta: float) -> void:
	if _closing:
		return
	_elapsed += delta
	_advance_timeline()
	if not _uses_timed_subtitles() and _subtitles.size() >= 2 and _subtitle_index == 0 and _elapsed >= _duration * 0.5:
		_set_subtitle_index(1, true)

	if _using_video:
		if _video_finished_waiting and _elapsed >= _duration:
			_finish(false)
		elif _elapsed >= _duration + VIDEO_WATCHDOG_PAD_SEC:
			_finish(false)
	else:
		if _elapsed >= _duration:
			_finish(false)


## Serbest klipte altyazı yoksa da bant gizli kalır.
func _uses_timed_subtitles() -> bool:
	return not _timed_cues.is_empty() or not _write_flag


## Zaman damgasız altyazıların rahat okunması için gereken en kısa toplam süre (sn).
func _min_subtitle_duration() -> float:
	if _uses_timed_subtitles() or _subtitles.is_empty():
		return 0.0
	var total := 0.0
	for line in _subtitles:
		total += maxf(2.8, float(line.length()) / 20.0 + 0.65)
	return total


## Altyazı ve sesler videonun kendi saatini izler; video yoksa geçen süreyi.
func _advance_timeline() -> void:
	var now := _elapsed
	if _using_video and _video_player != null and _video_player.is_playing():
		now = _video_player.stream_position
	_cue_time = maxf(_cue_time, now)

	while _sfx_cursor < _timed_sfx.size():
		var hit: Dictionary = _timed_sfx[_sfx_cursor]
		var at := float(hit.get("at", 0.0))
		if at > _cue_time:
			break
		_sfx_cursor += 1
		if _cue_time - at <= SFX_STALE_SEC:
			_play_timed_sfx(hit)

	if not _uses_timed_subtitles():
		return
	var active := -1
	for i in _timed_cues.size():
		var cue: Dictionary = _timed_cues[i]
		if _cue_time >= float(cue.get("from", 0.0)) and _cue_time < float(cue.get("to", 0.0)):
			active = i
			break
	if active != _subtitle_index:
		_show_timed_cue(active)


func _play_timed_sfx(hit: Dictionary) -> void:
	var id := StringName(hit.get("id", &""))
	var am := _get_autoload(get_tree(), "AudioManager")
	if id != &"" and am != null and am.has_method("play_sfx"):
		am.call("play_sfx", id, float(hit.get("db", 0.0)))


## idx = -1: iki altyazı arası; bant da söner.
func _show_timed_cue(idx: int) -> void:
	_subtitle_index = idx
	if _subtitle_label == null or _scrim_band == null:
		return
	if _sub_tween != null and _sub_tween.is_valid():
		_sub_tween.kill()
	if idx >= 0:
		_subtitle_label.text = String((_timed_cues[idx] as Dictionary).get("text", ""))
	_sub_tween = create_tween()
	_sub_tween.tween_property(_scrim_band, "modulate:a", 1.0 if idx >= 0 else 0.0, 0.18).set_trans(Tween.TRANS_QUAD)


func _input(event: InputEvent) -> void:
	if _closing or not is_inside_tree():
		return
	if _elapsed < SKIP_GRACE_SEC:
		## Grace sırasında olay alttaki oyuna sızmasın.
		if _is_skip_event(event):
			var gvp := get_viewport()
			if gvp != null:
				gvp.set_input_as_handled()
		return
	if _is_skip_event(event):
		var vp := get_viewport()
		if vp != null:
			vp.set_input_as_handled()
		_finish(true)


func _is_skip_event(event: InputEvent) -> bool:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E, KEY_BACK] \
					or ke.physical_keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E]:
				return true
	if InputMap.has_action(&"ui_cancel") and event.is_action_pressed(&"ui_cancel"):
		return true
	if InputMap.has_action(&"ui_accept") and event.is_action_pressed(&"ui_accept"):
		return true
	if InputMap.has_action(&"interact") and event.is_action_pressed(&"interact"):
		return true
	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed:
			return true
	if event is InputEventMouseButton:
		var me := event as InputEventMouseButton
		if me.pressed and me.button_index == MOUSE_BUTTON_LEFT:
			return true
	return false


func _build_ui() -> void:
	_root_control = Control.new()
	_root_control.name = "Root"
	_root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_control.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root_control)

	## Tam ekran #09060a letterbox / pillarbox fon (16:9 ve 20:9 mobil taşmasız).
	_letterbox = ColorRect.new()
	_letterbox.name = "Letterbox"
	_letterbox.color = COLOR_LETTERBOX
	_letterbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_letterbox.mouse_filter = Control.MOUSE_FILTER_STOP
	_root_control.add_child(_letterbox)

	## Ortalanmış 16:9 sahne çerçevesi.
	_aspect_box = AspectRatioContainer.new()
	_aspect_box.name = "Aspect16x9"
	_aspect_box.ratio = 16.0 / 9.0
	_aspect_box.stretch_mode = AspectRatioContainer.STRETCH_FIT
	_aspect_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_aspect_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(_aspect_box)

	_frame_clip = Control.new()
	_frame_clip.name = "FrameClip"
	_frame_clip.clip_contents = true
	_frame_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_frame_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_frame_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aspect_box.add_child(_frame_clip)

	_poster_rect = TextureRect.new()
	_poster_rect.name = "PosterFallback"
	_poster_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_poster_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_poster_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_poster_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_poster_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_clip.add_child(_poster_rect)

	_video_player = VideoStreamPlayer.new()
	_video_player.name = "VideoPlayer"
	_video_player.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_video_player.expand = true
	_video_player.volume_db = -80.0
	_video_player.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_video_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video_player.finished.connect(_on_video_finished)
	_frame_clip.add_child(_video_player)

	## Alt koyu gotik scrim bant + 2 zamanlı Türkçe altyazı (16:9 ve 20:9 güvenli kenar payı).
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.32, 1.0])
	grad.colors = PackedColorArray([
		Color(COLOR_LETTERBOX.r, COLOR_LETTERBOX.g, COLOR_LETTERBOX.b, 0.0),
		Color(COLOR_LETTERBOX.r, COLOR_LETTERBOX.g, COLOR_LETTERBOX.b, 0.68),
		Color(COLOR_LETTERBOX.r, COLOR_LETTERBOX.g, COLOR_LETTERBOX.b, 0.94),
	])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill_from = Vector2(0.0, 0.0)
	grad_tex.fill_to = Vector2(0.0, 1.0)
	grad_tex.width = 8
	grad_tex.height = 96

	var bottom_veil := TextureRect.new()
	bottom_veil.name = "BottomGradient"
	bottom_veil.texture = grad_tex
	bottom_veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bottom_veil.stretch_mode = TextureRect.STRETCH_SCALE
	bottom_veil.anchor_left = 0.0
	bottom_veil.anchor_right = 1.0
	bottom_veil.anchor_top = 1.0
	bottom_veil.anchor_bottom = 1.0
	bottom_veil.offset_top = -98.0
	bottom_veil.offset_bottom = 0.0
	bottom_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(bottom_veil)

	_scrim_band = PanelContainer.new()
	_scrim_band.name = "SubtitleScrim"
	_scrim_band.anchor_left = 0.5
	_scrim_band.anchor_right = 0.5
	_scrim_band.anchor_top = 1.0
	_scrim_band.anchor_bottom = 1.0
	_scrim_band.offset_left = -292.0
	_scrim_band.offset_right = 292.0
	_scrim_band.offset_top = -72.0
	_scrim_band.offset_bottom = -10.0
	_scrim_band.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_scrim_band.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_scrim_band.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var scrim_style := StyleBoxFlat.new()
	scrim_style.bg_color = COLOR_SCRIM
	scrim_style.border_color = COLOR_SCRIM_BORDER
	scrim_style.border_width_top = 1
	scrim_style.border_width_bottom = 1
	scrim_style.corner_radius_top_left = 4
	scrim_style.corner_radius_top_right = 4
	scrim_style.corner_radius_bottom_left = 4
	scrim_style.corner_radius_bottom_right = 4
	scrim_style.content_margin_left = 16.0
	scrim_style.content_margin_right = 16.0
	scrim_style.content_margin_top = 7.0
	scrim_style.content_margin_bottom = 7.0
	_scrim_band.add_theme_stylebox_override("panel", scrim_style)
	_root_control.add_child(_scrim_band)

	_subtitle_label = Label.new()
	_subtitle_label.name = "SubtitleLabel"
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_subtitle_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_subtitle_label(_subtitle_label)
	_scrim_band.add_child(_subtitle_label)

	## Sağ üst tıklanabilir "Geç" düğmesi.
	_skip_button = Button.new()
	_skip_button.name = "SkipButton"
	_skip_button.text = "Geç"
	_skip_button.anchor_left = 1.0
	_skip_button.anchor_right = 1.0
	_skip_button.anchor_top = 0.0
	_skip_button.anchor_bottom = 0.0
	_skip_button.offset_left = -84.0
	_skip_button.offset_right = -16.0
	_skip_button.offset_top = 12.0
	_skip_button.offset_bottom = 42.0
	_skip_button.custom_minimum_size = Vector2(68.0, 30.0)
	_skip_button.focus_mode = Control.FOCUS_NONE
	_style_skip_button(_skip_button)
	_skip_button.pressed.connect(_on_skip_pressed)
	_root_control.add_child(_skip_button)

	## Yumuşak giriş/çıkış karartma perdesi.
	_fade_curtain = ColorRect.new()
	_fade_curtain.name = "FadeCurtain"
	_fade_curtain.color = COLOR_LETTERBOX
	_fade_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(_fade_curtain)


func _style_subtitle_label(lbl: Label) -> void:
	var ut := _get_autoload(get_tree(), "UiTheme")
	if ut != null and ut.has_method("apply_outlined"):
		var sz := SUBTITLE_BASE_SIZE
		if ut.has_method("scaled"):
			sz = clampi(int(ut.call("scaled", SUBTITLE_BASE_SIZE)), 14, 19)
		ut.call("apply_outlined", lbl, sz, false, COLOR_SUBTITLE)
		return
	var font := _load_fallback_font()
	if font != null:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", SUBTITLE_BASE_SIZE)
	lbl.add_theme_color_override("font_color", COLOR_SUBTITLE)
	lbl.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	lbl.add_theme_constant_override("outline_size", 3)


func _style_skip_button(btn: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = COLOR_BTN_BG
	normal.border_color = COLOR_BTN_BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 10.0
	normal.content_margin_right = 10.0
	normal.content_margin_top = 4.0
	normal.content_margin_bottom = 4.0

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = COLOR_BTN_BG_HOVER
	hover.border_color = COLOR_BTN_BORDER_HOVER

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_color_override("font_color", COLOR_SUBTITLE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)

	var ut := _get_autoload(get_tree(), "UiTheme")
	if ut != null and ut.has_method("apply_label"):
		ut.call("apply_label", btn, SKIP_BTN_BASE_SIZE, false)
	else:
		var font := _load_fallback_font()
		if font != null:
			btn.add_theme_font_override("font", font)
		btn.add_theme_font_size_override("font_size", SKIP_BTN_BASE_SIZE)


func _load_fallback_font() -> Font:
	if ResourceLoader.exists(FONT_REG_PATH):
		return load(FONT_REG_PATH) as Font
	return null


func _start_media() -> void:
	var png_res := _poster_override if not _write_flag else resolve_poster_path(_cutscene_id)
	var poster_tex := _load_poster_texture(png_res)
	if poster_tex != null:
		_poster_rect.texture = poster_tex
	else:
		_poster_rect.texture = _build_fallback_backdrop(_cutscene_id)

	var ogv_res := _video_override if not _write_flag else resolve_video_path(_cutscene_id)
	var stream := _load_video_stream(ogv_res)
	if stream != null:
		_video_player.stream = stream
		_video_player.play()
		var stream_len := _video_player.get_stream_length()
		if stream_len > 1.0 and stream_len < 30.0:
			_duration = stream_len
		_duration = maxf(_duration, _min_subtitle_duration())
		if _video_player.is_playing():
			_using_video = true
			return

	## .ogv yüklenemezse veya oynatılamazsa .png (veya gotik yedek fon) üstünde Ken Burns.
	_using_video = false
	_duration = maxf(_duration, _min_subtitle_duration())
	_video_player.hide()
	_start_ken_burns()


## Medya henüz assets/cinematics/ içine alınmadıysa temiz gotik yedek arka plan üretir.
static func _build_fallback_backdrop(cutscene_id: String) -> Texture2D:
	var grad := Gradient.new()
	var tex := GradientTexture2D.new()
	tex.width = 128
	tex.height = 72
	if cutscene_id.begins_with("cs06"):
		grad.offsets = PackedFloat32Array([0.0, 0.42, 0.72, 1.0])
		grad.colors = PackedColorArray([
			Color("#6e1424"),
			Color("#35101b"),
			Color("#150b14"),
			Color("#09060a"),
		])
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.34)
		tex.fill_to = Vector2(0.5, 1.0)
	else:
		grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		grad.colors = PackedColorArray([
			Color("#3b1420"),
			Color("#1a0c16"),
			Color("#09060a"),
		])
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.46)
		tex.fill_to = Vector2(0.5, 1.0)
	tex.gradient = grad
	return tex


static func _load_poster_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			return tex
	if FileAccess.file_exists(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


static func _load_video_stream(path: String) -> VideoStream:
	if ResourceLoader.exists(path):
		var s := load(path) as VideoStream
		if s != null:
			return s
	if FileAccess.file_exists(path):
		var theora := VideoStreamTheora.new()
		theora.file = path
		return theora
	return null


func _start_ken_burns() -> void:
	if _poster_rect == null:
		return
	_frame_clip.resized.connect(_sync_poster_pivot)
	_sync_poster_pivot.call_deferred()
	if _ken_burns_tween and _ken_burns_tween.is_valid():
		_ken_burns_tween.kill()
	_ken_burns_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_ken_burns_tween.tween_property(_poster_rect, "scale", Vector2(1.065, 1.065), _duration).from(Vector2.ONE)
	_ken_burns_tween.tween_property(_poster_rect, "position", Vector2(-8.0, -4.0), _duration).from(Vector2.ZERO)


func _sync_poster_pivot() -> void:
	if _poster_rect != null and _frame_clip != null:
		_poster_rect.pivot_offset = _frame_clip.size * 0.5


func _set_subtitle_index(idx: int, animate: bool) -> void:
	if _subtitle_label == null:
		return
	if idx < 0 or idx >= _subtitles.size():
		_subtitle_label.text = ""
		return
	_subtitle_index = idx
	var next_text := _subtitles[idx]
	if _sub_tween and _sub_tween.is_valid():
		_sub_tween.kill()
	if not animate:
		_subtitle_label.text = next_text
		_subtitle_label.modulate.a = 1.0
		return
	_sub_tween = create_tween()
	_sub_tween.tween_property(_subtitle_label, "modulate:a", 0.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_sub_tween.tween_callback(func() -> void:
		if _subtitle_label != null:
			_subtitle_label.text = next_text
	)
	_sub_tween.tween_property(_subtitle_label, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_skip_pressed() -> void:
	if _closing or _elapsed < SKIP_GRACE_SEC:
		return
	_finish(true)


func _play_fade_in() -> void:
	if _fade_curtain == null:
		return
	_fade_curtain.modulate.a = 1.0
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	var tw := _fade_tween
	tw.tween_property(_fade_curtain, "modulate:a", 0.0, FADE_IN_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_video_finished() -> void:
	if _closing:
		return
	## Klip altyazılardan kısaysa son kare ekranda kalır; atlama hâlâ çalışır.
	if _elapsed < _duration:
		_video_finished_waiting = true
		return
	_finish(false)


func _finish(skipped: bool) -> void:
	if _closing:
		return
	_closing = true
	_kill_tweens()
	if _skip_button != null:
		_skip_button.disabled = true
	## Tamamlandı ya da oyuncu atladı → artık görülmüş sayılır (D2a-08).
	_completed = true
	if _write_flag:
		mark_seen(get_tree(), _cutscene_id)

	var out_dur := SKIP_FADE_OUT_SEC if skipped else FADE_OUT_SEC
	if _fade_curtain != null and is_inside_tree():
		_fade_tween = create_tween()
		_fade_tween.tween_property(_fade_curtain, "modulate:a", 1.0, out_dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await _fade_tween.finished
	if _emitted_finished or not is_inside_tree():
		return

	if _video_player != null and _video_player.is_playing():
		_video_player.stop()

	_unduck_audio()
	_release_gate()
	_emit_finished_once()
	queue_free()


func _duck_audio() -> void:
	if _audio_ducked:
		return
	var am := _get_autoload(get_tree(), "AudioManager")
	if am != null and am.has_method("set_cinematic_duck"):
		am.call("set_cinematic_duck", true)
		_audio_ducked = true


func _unduck_audio() -> void:
	if not _audio_ducked:
		return
	_audio_ducked = false
	var am := _get_autoload(get_tree(), "AudioManager")
	if am != null and am.has_method("set_cinematic_duck"):
		am.call("set_cinematic_duck", false)


func _lock_gate() -> void:
	if _gate_locked:
		return
	var gate := _get_autoload(get_tree(), "UiGate")
	if gate != null:
		if gate.has_method("push_cutscene"):
			gate.call("push_cutscene", _gate_source_key())
			_gate_locked = true
		elif gate.has_method("set_ending"):
			gate.call("set_ending", true)
			_gate_locked = true


func _release_gate() -> void:
	if not _gate_locked:
		return
	_gate_locked = false
	var tree := get_tree()
	var gate := _get_autoload(tree, "UiGate")
	if gate != null:
		if gate.has_method("pop_cutscene"):
			gate.call("pop_cutscene", _gate_source_key())
		elif gate.has_method("set_ending"):
			gate.call("set_ending", false)


func _gate_source_key() -> StringName:
	if _gate_key == &"":
		_gate_key = StringName("cinematic_%d" % get_instance_id())
	return _gate_key
