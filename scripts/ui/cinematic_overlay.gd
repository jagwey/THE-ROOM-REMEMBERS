class_name CinematicOverlay
extends CanvasLayer
## Dokunarak ilerleyen resimli ara sahne oynatıcısı. Sahneler `cinematic_shots.gd` tablosundan gelir.
## Tek satırla çağrılır: `await CinematicOverlay.play_once(get_tree(), "cs01_awakening_rift")`
## Bayrak yazmayan sahne: `await CinematicOverlay.play_clip(get_tree(), "fin02b_shard_pull")`
##
## Hiçbir şey kendiliğinden ilerlemez: ilk dokunuş yazıyı tamamlar, sonraki dokunuş geçer.
## Akış: BREATH (konuşma sonrası nefes payı) -> BLACKOUT (kararma) -> PLAYING.
## Siyahta devreden sahnelerde ek adım: LINGER (son sözden sonra resim yazısız kalır). Girdi kilidi en baştan tutulur.

signal finished
## Perde açılmaya başladı, ilk resim görünüyor.
signal scene_shown

enum Phase { BREATH, BLACKOUT, PLAYING, LINGER }

const Shots := preload("res://scripts/ui/cinematic_shots.gd")
const ShotView := preload("res://scripts/ui/cinematic_shot_view.gd")

const CINEMATICS_DIR := "res://assets/cinematics"
const GATE_SOURCE := &"cinematic_overlay"  ## Önek; her örnek kendi `cinematic_<id>` anahtarını kullanır.

## Son konuşma satırı kapandıktan sonra ara sahneye geçmeden beklenen süre (sn). Tek ayar noktası burası:
## bütün çağıranlar bundan geçer, hiçbirinde ayrı zamanlayıcı yoktur. Önünde konuşma yoksa beklenmez.
const DIALOGUE_BREATH_SEC := 1.2

const COLOR_LETTERBOX := Color("#09060a")
const COLOR_SUBTITLE := Color("#EFE7E9")
const COLOR_OUTLINE := Color("#09060a")
const COLOR_TEXT_OUTLINE := Color(0.035, 0.024, 0.039, 0.84)
const COLOR_MARKER := Color("#D95B6E")
## Alt gölge resmi karartmasın: %70'ten yukarı çıkmaz, en altta bile yarı saydamdır.
const VEIL_TOP := 0.70
const VEIL_ALPHA := 0.64
## Doğal sinema altyazısı: pikselli kalın kenar yerine zarif koyu kontur + yumuşak drop-shadow.
const TEXT_OUTLINE := 4
const TEXT_HALO := 10
const TEXT_HALO_ALPHA := 0.54
const COLOR_BTN_BG := Color(0.086, 0.063, 0.106, 0.80)
const COLOR_BTN_BG_HOVER := Color(0.165, 0.098, 0.145, 0.92)
const COLOR_BTN_BORDER := Color(0.620, 0.498, 0.471, 0.55)
const COLOR_BTN_BORDER_HOVER := Color(0.851, 0.357, 0.431, 0.92)

const BLACKOUT_SEC := 0.40
const FADE_IN_SEC := 0.50
const CROSSFADE_SEC := 0.70
const FADE_OUT_SEC := 0.22
const SKIP_FADE_OUT_SEC := 0.12
## Siyahta devreden sahnede son sözden sonra resmin yazısız kaldığı süre; bekleme boş siyahta geçmez.
const LINGER_SEC := 1.0
## Sahne kapandıktan sonra odanın siyahtan açılma süresi; girdi kilidi açılış bitince bırakılır.
const REVEAL_SEC := 0.45
## Oda göründükten sonra çağırana dönmeden önceki boşluk: sıradaki konuşma hemen üstüne binmesin.
const AFTER_GAP_SEC := 0.40
const SKIP_GRACE_SEC := 0.55
## Geçmek iki basış ister: ilki sorar, ikincisi bu süre içinde gelmezse düğme eski hâline döner.
const SKIP_CONFIRM_SEC := 2.5
## Tek fiziksel geri basışı hem tuş hem geri isteği olarak gelebilir; ikincisi onay sayılmaz.
const SKIP_DEBOUNCE_SEC := 0.25
const SKIP_TEXT := "Geç"
const SKIP_CONFIRM_TEXT := "Geçilsin mi?"
const TAP_HINT_TEXT := "Devam etmek için dokun"
const TAP_HINT_FLAG := &"cs_tap_hint_seen"
const HEADLESS_SETTLE_SEC := 0.01
## Takılan kare nefes payını ya da yazıyı bir anda yutmasın.
const MAX_STEP_SEC := 0.1
const MAX_STACKED_VIEWS := 3

const FONT_REG_PATH := "res://assets/fonts/Spectral-Medium.ttf"
const FONT_BOLD_PATH := "res://assets/fonts/Spectral-SemiBold.ttf"
const FONT_FALLBACK_PATH := "res://assets/fonts/PixeloidSans.ttf"
const SUBTITLE_BASE_SIZE := 17
const SPEAKER_BASE_SIZE := 15
const SKIP_BTN_BASE_SIZE := 14
const TEXT_MAX_WIDTH := 580.0
const TEXT_SIDE_PAD := 24.0
const HINT_SIZE := 13

## Bitince arkasından başka bir tam ekran sahne gelenler: oda hiç görünmez, çağıran siyahta devralır.
const HANDOVER_AT_BLACK: Array[String] = ["cs06_new_horizon", "cs06_new_horizon_apart"]

## Kanonik ara sahneler: kimlik -> satırlar (gösterim sırasıyla). Kaynak: `cinematic_shots.gd`.
static var CUTSCENES: Dictionary = Shots.flagged_lines()

## Kendi resmi yoksa eşleşen ana ara sahnenin resmini kullan.
const MEDIA_FALLBACK := {
	"cs06_new_horizon_apart": "cs06_new_horizon",
}

static var _active_overlay: CanvasLayer = null
static var _fallback_seen_flags: Dictionary = {}
## Yalnız denetimler: başsız ortamda da gerçek oynatma yolunu açar.
static var debug_force_play: bool = false

var _cutscene_id: String = ""
var _shots: Array = []
var _shot_index: int = -1
var _line_index: int = -1
var _line_complete: bool = false
var _phase: Phase = Phase.BLACKOUT
var _phase_time: float = 0.0
var _breath_left: float = 0.0
var _linger_left: float = 0.0
var _elapsed: float = 0.0  ## Resim göründüğünden beri geçen süre.
var _scene_shown_ms: int = -1
var _typed: float = 0.0
var _marker_time: float = 0.0
var _pending_sfx: Array[Dictionary] = []
var _preloading: Dictionary = {}
var _suspended_frame: int = -100
var _closing: bool = false
var _gate_locked: bool = false
var _gate_opened: bool = false
var _audio_ducked: bool = false
var _gate_key: StringName = &""
var _emitted_finished: bool = false
var _completed: bool = false
var _write_flag: bool = true
var _replay_mode: bool = false
var _skip_armed_left: float = 0.0
var _show_hint: bool = false
var _on_black: Callable = Callable()

var _root_control: Control
var _stage: Control
var _picture_layer: Control
var _views: Array[Control] = []
var _text_band: Control
var _speaker_label: Label
var _subtitle_label: Label
var _marker: Control
var _hint_label: Label
var _skip_button: Button
var _fade_curtain: ColorRect
var _fade_tween: Tween


func _init() -> void:
	layer = 35
	process_mode = Node.PROCESS_MODE_ALWAYS
	name = "CinematicOverlay"


## Ara sahneyi dünya bayrağı (`cs_seen_<id>`) kontrolüyle tek seferlik oynatır.
## Headless / TORIMON_TEST / TORIMON_SMOKE ortamlarında sahneyi açmadan bayrağı yazar ve <=0.02 sn'de döner.
## `min_breath`: önünde konuşma olmasa da beklenecek en az nefes süresi (sn).
## `on_black`: sahne tamamlanınca, ekran tam siyahken bir kez çağrılır; kesilen sahnede çağrılmaz.
static func play_once(tree: SceneTree, cutscene_id: String, force: bool = false, min_breath: float = 0.0, on_black: Callable = Callable()) -> void:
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
		if on_black.is_valid():
			on_black.call()
		return

	if not await _wait_for_turn(tree):
		return
	if not force and has_seen(tree, cutscene_id):
		return

	var overlay := new()
	overlay._configure(cutscene_id)
	overlay._on_black = on_black
	await _run_overlay(tree, overlay, min_breath)


## Bayrak okumayan/yazmayan sahne: her çağrıda oynar.
## Headless / TORIMON_TEST / TORIMON_SMOKE ortamlarında hiçbir şey açmadan <=0.02 sn'de döner.
static func play_clip(tree: SceneTree, clip_id: String, on_black: Callable = Callable()) -> void:
	if tree == null or tree.root == null:
		return
	if not Shots.has(clip_id):
		push_warning("CinematicOverlay: bilinmeyen sahne kimliği: %s" % clip_id)
		return
	if is_headless_or_test():
		await tree.create_timer(HEADLESS_SETTLE_SEC, true, false, true).timeout
		if on_black.is_valid():
			on_black.call()
		return
	if not await _wait_for_turn(tree):
		return

	var overlay := new()
	overlay._configure_clip(clip_id)
	overlay._on_black = on_black
	await _run_overlay(tree, overlay)


## Kitaptan / günlükten tekrar izleme: Shots.has(cutscene_id) olan her sahneyi bayrak yazmadan,
## nefes payı beklemeden ve bitince siyahta bırakmadan oynatır.
static func play_replay(tree: SceneTree, cutscene_id: String) -> void:
	if tree == null or tree.root == null:
		return
	if not Shots.has(cutscene_id):
		push_warning("CinematicOverlay: bilinmeyen tekrar sahne kimliği: %s" % cutscene_id)
		return
	if is_headless_or_test():
		await tree.create_timer(HEADLESS_SETTLE_SEC, true, false, true).timeout
		return
	if not await _wait_for_turn(tree):
		return
	var overlay := new()
	overlay._configure_clip(cutscene_id)
	overlay._replay_mode = true
	await _run_overlay(tree, overlay, 0.0)


## Başka bir ara sahne ya da açık konuşma varken bekler; kilit tutmaz, yoksa konuşma hiç kapanamazdı.
## Eşzamanlı çağrılar sırayla oynar (M-P1-05). Sahne bu arada değiştiyse, oyuncu ölüyor ya da ele
## geçiriliyorsa false döner: sahne açılmaz, görülme bayrağı da yazılmaz.
static func _wait_for_turn(tree: SceneTree) -> bool:
	var scene := tree.current_scene
	var scene_id := scene.get_instance_id() if scene != null else 0
	var waited := false
	while is_playing() or _dialogue_open(tree):
		waited = true
		await tree.process_frame
	if not waited:
		return true
	var now := tree.current_scene
	if (now.get_instance_id() if now != null else 0) != scene_id:
		return false
	var dm := _get_autoload(tree, "DeathManager")
	var cm := _get_autoload(tree, "CurseManager")
	return not ((dm != null and bool(dm.get("is_dying"))) or (cm != null and bool(cm.get("possessing"))))


static func _dialogue_open(tree: SceneTree) -> bool:
	var dlg := _get_autoload(tree, "DialogueManager")
	return dlg != null and bool(dlg.get("is_open"))


## Son konuşmanın kapanışından bu yana geçen süreye göre kalan nefes payı (sn).
static func _breath_after_dialogue(tree: SceneTree) -> float:
	var dlg := _get_autoload(tree, "DialogueManager")
	if dlg == null or int(dlg.get("last_closed_ms")) < 0:
		return 0.0
	var since := (Time.get_ticks_msec() - int(dlg.get("last_closed_ms"))) / 1000.0
	return maxf(0.0, DIALOGUE_BREATH_SEC - since)


static func _run_overlay(tree: SceneTree, overlay: CinematicOverlay, min_breath: float = 0.0) -> void:
	_active_overlay = overlay
	var breath := 0.0 if overlay._replay_mode else maxf(_breath_after_dialogue(tree), min_breath)
	overlay._set_breath(breath)
	var host: Node = tree.current_scene if is_instance_valid(tree.current_scene) else tree.root
	host.add_child(overlay)
	if not overlay._emitted_finished:
		await overlay.finished


## Şu an ekranda kapanmamış bir sinematik var mı? (Nefes payı ve kararma da sayılır.)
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


static func poster_path(cutscene_id: String) -> String:
	return "%s/%s.png" % [CINEMATICS_DIR, cutscene_id]


static func _has_media_file(path: String) -> bool:
	return ResourceLoader.exists(path) or FileAccess.file_exists(path)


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


## Çekimin resmi: kendi dosyası -> eşleşen sahnenin aynı çekimi -> eski tek kare. Hiçbiri yoksa "".
static func resolve_picture_path(cutscene_id: String, index: int) -> String:
	var primary := Shots.picture_path(cutscene_id, index)
	if ResourceLoader.exists(primary):
		return primary
	var fb := String(MEDIA_FALLBACK.get(cutscene_id, ""))
	if fb != "" and ResourceLoader.exists(Shots.picture_path(fb, index)):
		return Shots.picture_path(fb, index)
	var poster := resolve_poster_path(cutscene_id)
	return poster if _has_media_file(poster) else ""


static func is_headless_or_test() -> bool:
	if debug_force_play:
		return false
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
	_shots = Shots.shots(cutscene_id)


func _configure_clip(clip_id: String) -> void:
	_configure(clip_id)
	_write_flag = false


func _set_breath(seconds: float) -> void:
	_breath_left = seconds
	_phase = Phase.BREATH if seconds > 0.0 else Phase.BLACKOUT


func _ready() -> void:
	_gate_key = StringName("cinematic_%d" % get_instance_id())
	_lock_gate()
	_build_ui()
	_apply_safe_area()
	_connect_interrupts()
	_sync_modal_yield()
	_preload_shot(0)
	if _phase == Phase.BLACKOUT:
		_duck_audio()


func _exit_tree() -> void:
	## Sahne değişimi / dış queue_free: bekleyen coroutine askıda kalmasın (M-P1-05).
	_disconnect_interrupts()
	_kill_tweens()
	_drain_preloads()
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
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()


## Android geri jesti atlama sayılır; ölüm / ele geçirilme sinematiği temiz biçimde keser.
func _connect_interrupts() -> void:
	var tree := get_tree()
	var vp := get_viewport()
	if vp != null and not vp.size_changed.is_connected(_apply_safe_area):
		vp.size_changed.connect(_apply_safe_area)
	if tree != null and tree.root != null and not tree.root.go_back_requested.is_connected(_on_go_back_requested):
		tree.root.go_back_requested.connect(_on_go_back_requested)
	for link: Array in _interrupt_links():
		var node := _get_autoload(tree, link[0])
		if node != null and node.has_signal(link[1]) and not node.is_connected(link[1], link[2]):
			node.connect(link[1], link[2])


func _disconnect_interrupts() -> void:
	var vp := get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe_area):
		vp.size_changed.disconnect(_apply_safe_area)
	var tree := get_tree()
	if tree == null:
		return
	if tree.root != null and tree.root.go_back_requested.is_connected(_on_go_back_requested):
		tree.root.go_back_requested.disconnect(_on_go_back_requested)
	for link: Array in _interrupt_links():
		var node := _get_autoload(tree, link[0])
		if node != null and node.has_signal(link[1]) and node.is_connected(link[1], link[2]):
			node.disconnect(link[1], link[2])


func _interrupt_links() -> Array[Array]:
	return [
		["DeathManager", &"death_started", _on_interrupt_death],
		["CurseManager", &"possession_started", _on_interrupt_possession],
		["RoomManager", &"room_changed", _on_room_changed],
		["UiGate", &"gate_changed", _on_gate_changed],
	]


func _on_gate_changed(_layer: Variant = null) -> void:
	if not _closing:
		_sync_modal_yield()


func _on_go_back_requested() -> void:
	## Duraklat menüsü üstteyken geri tuşu menüyündür, alttaki sahneyi atlatmaz.
	if _is_suspended() or Engine.get_process_frames() - _suspended_frame < 3:
		return
	_on_skip_pressed()


func _on_interrupt_death(_reason: Variant = null) -> void:
	_abort()


func _on_interrupt_possession(_a: Variant = null, _b: Variant = null) -> void:
	_abort()


## Resim daha açılmadan oda değiştiyse sahne yeni odada başlamasın.
func _on_room_changed(_from: Variant = null, _to: Variant = null) -> void:
	if _phase != Phase.PLAYING:
		_abort()


## Kesinti: fade beklemeden kapat; görülme bayrağı yazılmaz (sahne tamamlanmadı).
func _abort() -> void:
	if _emitted_finished:
		return
	_closing = true
	_kill_tweens()
	_pending_sfx.clear()
	if _skip_button != null:
		_skip_button.disabled = true
	_unduck_audio()
	_release_gate()
	_emit_finished_once()
	queue_free()


## Çentik / jest çubuğu güvenli alanı: yalnız yazı bandı ve Geç düğmesi içeri alınır, resim tam ekran kalır.
func _apply_safe_area() -> void:
	var vp := get_viewport()
	if _stage == null or vp == null:
		return
	var vis := vp.get_visible_rect().size
	## Tekil adla değil ağaçtan: bu sınıf tekiller kurulmadan da derlenebilmeli.
	var mim := _get_autoload(get_tree(), "MobileInputManager")
	var ins: Vector4 = mim.call("safe_insets", vis) if mim != null else Vector4.ZERO
	## Yazı ekranın ortasında kalsın diye iki yandan da büyük olan pay düşülür.
	var side := maxf(ins.x, ins.z) + TEXT_SIDE_PAD
	var half := minf(TEXT_MAX_WIDTH * 0.5, vis.x * 0.5 - side)
	_text_band.offset_left = -half
	_text_band.offset_right = half
	_text_band.offset_top = -94.0 - ins.w
	_text_band.offset_bottom = -6.0 - ins.w
	_skip_button.offset_left = -136.0 - ins.z
	_skip_button.offset_right = -16.0 - ins.z
	_skip_button.offset_top = 10.0 + ins.y
	_skip_button.offset_bottom = 54.0 + ins.y


## Duraklat menüsü / başlık / günlük / mühür / ağaç duraklaması: sayaç yürümez, modal kapanınca sürer.
func _is_suspended() -> bool:
	if not is_inside_tree():
		return true
	if get_tree().paused:
		return true
	var gate := _get_autoload(get_tree(), "UiGate")
	if gate == null or not gate.has_method("current_layer"):
		return false
	var top := int(gate.call("current_layer"))
	if top == int(gate.Layer.PAUSE_MENU) or top == int(gate.Layer.TITLE) \
			or top == int(gate.Layer.JOURNAL) or top == int(gate.Layer.SEAL) \
			or top == int(gate.Layer.DEATH):
		return true
	## UiGate.current_layer() içinde CUTSCENE, JOURNAL/SEAL'dan üsttedir;
	## kendi kilidimiz aktifken de açık kalan Günlük / Mühür panelleri ara sahneyi askıya alır.
	return bool(gate.get("_journal")) or bool(gate.get("_seal"))


## Günlük (layer 20) ve Mühür (HUD) bu katmanın (layer 35) altındadır; açıkken üstünü örtme ve tıklamayı yutma.
func _has_underlay_modal() -> bool:
	var gate := _get_autoload(get_tree(), "UiGate")
	if gate == null:
		return false
	if gate.has_method("current_layer"):
		var top := int(gate.call("current_layer"))
		if top == int(gate.Layer.JOURNAL) or top == int(gate.Layer.SEAL):
			return true
	return bool(gate.get("_journal")) or bool(gate.get("_seal"))


func _sync_modal_yield() -> void:
	var yield_modal := _has_underlay_modal()
	visible = not yield_modal
	if _root_control != null and not _gate_opened:
		_root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE if yield_modal else Control.MOUSE_FILTER_STOP


func _process(delta: float) -> void:
	if _closing:
		return
	_sync_modal_yield()
	if _is_suspended():
		_suspended_frame = Engine.get_process_frames()
		return
	var step := minf(delta, MAX_STEP_SEC)
	match _phase:
		Phase.BREATH:
			_breath_left -= step
			if _breath_left <= 0.0:
				_phase = Phase.BLACKOUT
				_duck_audio()
		Phase.BLACKOUT:
			_phase_time += step
			_fade_curtain.modulate.a = smoothstep(0.0, 1.0, _phase_time / BLACKOUT_SEC)
			if _phase_time >= BLACKOUT_SEC:
				_open_stage()
		Phase.PLAYING:
			_elapsed += step
			_fade_curtain.modulate.a = 1.0 - smoothstep(0.0, 1.0, _elapsed / FADE_IN_SEC)
			_step_crossfade(step)
			_step_sfx(step)
			_step_text(step)
			if _skip_armed_left > 0.0:
				_arm_skip(_skip_armed_left - step)
		Phase.LINGER:
			_step_crossfade(step)
			_step_sfx(step)
			_linger_left -= step
			if _linger_left <= 0.0:
				_finish(false)


func _open_stage() -> void:
	_phase = Phase.PLAYING
	_elapsed = 0.0
	_stage.visible = true
	_scene_shown_ms = Time.get_ticks_msec()
	var gs := _get_autoload(get_tree(), "GameState")
	_show_hint = _write_flag and gs != null and not bool(gs.call("get_world_flag", TAP_HINT_FLAG, false))
	_show_shot(0)
	scene_shown.emit()


func _show_shot(index: int) -> void:
	_shot_index = index
	if index >= _shots.size():
		_line_complete = true
		return
	var shot: Dictionary = _shots[index]
	var view := ShotView.new()
	view.setup(shot, _take_picture(index), _take_optional(Shots.picture_path(_cutscene_id, index, "_depth")),
		_take_optional(Shots.picture_path(_cutscene_id, index, "_blink")) if shot.get("blink", false) else null,
		GameSettings.shake_enabled())
	## İlk çekim perdenin altında hazırdır; sonrakiler öncekinin üstüne yumuşakça açılır.
	view.modulate.a = 1.0 if _views.is_empty() else 0.0
	_picture_layer.add_child(view)
	_views.append(view)
	while _views.size() > MAX_STACKED_VIEWS:
		(_views.pop_front() as Control).queue_free()
	_preload_shot(index + 1)
	_show_line(0)


func _step_crossfade(step: float) -> void:
	if _views.size() < 2:
		return
	var top: Control = _views.back()
	top.modulate.a = minf(1.0, top.modulate.a + step / CROSSFADE_SEC)
	if top.modulate.a >= 1.0:
		while _views.size() > 1:
			(_views.pop_front() as Control).queue_free()


func _current_lines() -> Array:
	if _shot_index < 0 or _shot_index >= _shots.size():
		return []
	return (_shots[_shot_index] as Dictionary).get("lines", [])


func _show_line(index: int) -> void:
	_line_index = index
	_typed = 0.0
	_marker_time = 0.0
	_marker.visible = false
	_hint_label.visible = false
	var shot: Dictionary = _shots[_shot_index]
	var lines := _current_lines()
	var text := String(lines[index]) if index < lines.size() else ""
	_line_complete = text.is_empty()
	_subtitle_label.text = text
	_subtitle_label.visible_characters = 0
	var speaker := _speaker_name(String(shot.get("speaker", "")))
	_speaker_label.text = speaker
	_speaker_label.visible = not speaker.is_empty() and not text.is_empty()
	for hit: Dictionary in shot.get("sfx", []):
		if int(hit.get("line", 0)) == index:
			_pending_sfx.append({"left": float(hit.get("delay", 0.0)), "id": hit["id"], "db": float(hit.get("db", 0.0))})
	## Metin hızı "anında" ise satır bütün gelir.
	if GameSettings.text_cps() <= 0.0:
		_complete_line()


func _step_text(step: float) -> void:
	if not _line_complete:
		_typed += step * GameSettings.text_cps()
		_subtitle_label.visible_characters = int(_typed)
		if int(_typed) >= _subtitle_label.text.length():
			_complete_line()
		return
	_marker_time += step
	_marker.visible = true
	_marker.modulate.a = 0.62 + cos(_marker_time * 4.2) * 0.38
	if _show_hint and not _hint_label.visible:
		_hint_label.visible = true
		_place_marker(_hint_label.get_minimum_size().x * 0.5 + 14.0)


func _complete_line() -> void:
	_line_complete = true
	_marker_time = 0.0
	_subtitle_label.visible_characters = -1


## Oyuncunun dokunuşu: yazılıyorsa tamamla, tamamsa sonraki satır / çekim / kapanış.
func _advance() -> void:
	if _closing or _phase != Phase.PLAYING or _elapsed < SKIP_GRACE_SEC:
		return
	_arm_skip(0.0)
	if not _line_complete:
		_complete_line()
		return
	if _show_hint:
		_show_hint = false
		_place_marker(0.0)
		_get_autoload(get_tree(), "GameState").call("set_world_flag", TAP_HINT_FLAG, true)
	if _line_index + 1 < _current_lines().size():
		_play_sfx(&"page_turn", -5.0)
		_show_line(_line_index + 1)
	elif _shot_index + 1 < _shots.size():
		_play_sfx(&"page_turn", -4.0)
		_show_shot(_shot_index + 1)
	else:
		_play_sfx(&"page_turn", -6.0)
		if _cutscene_id in HANDOVER_AT_BLACK and not _replay_mode:
			_linger()
		else:
			_finish(false)


## Son söz bitti: yazı ve düğme kalkar, resim kısa bir süre tek başına kalır.
func _linger() -> void:
	_phase = Phase.LINGER
	_linger_left = LINGER_SEC
	_subtitle_label.text = ""
	_speaker_label.visible = false
	_marker.visible = false
	_hint_label.visible = false
	if _skip_button != null:
		_skip_button.visible = false


func _place_marker(shift: float) -> void:
	_marker.offset_left = shift
	_marker.offset_right = shift


func _play_sfx(id: StringName, db: float) -> void:
	var am := _get_autoload(get_tree(), "AudioManager")
	if am != null and am.has_method("play_sfx"):
		am.call("play_sfx", id, db)


func _speaker_name(speaker: String) -> String:
	if speaker != "@shilda":
		return speaker
	var gs := _get_autoload(get_tree(), "GameState")
	return String(gs.call("keeper_speaker_name")) if gs != null and gs.has_method("keeper_speaker_name") else "Shilda"


func _step_sfx(step: float) -> void:
	for i in range(_pending_sfx.size() - 1, -1, -1):
		var hit := _pending_sfx[i]
		hit["left"] = float(hit["left"]) - step
		if float(hit["left"]) <= 0.0:
			_pending_sfx.remove_at(i)
			_play_sfx(StringName(hit["id"]), float(hit["db"]))


## ---- Resim yükleme: sıradaki çekim arka planda hazırlanır, dokununca takılma olmaz. ----
func _preload_shot(index: int) -> void:
	if index >= _shots.size():
		return
	var paths: Array[String] = [resolve_picture_path(_cutscene_id, index), Shots.picture_path(_cutscene_id, index, "_depth")]
	if (_shots[index] as Dictionary).get("blink", false):
		paths.append(Shots.picture_path(_cutscene_id, index, "_blink"))
	for path in paths:
		if path != "" and not _preloading.has(path) and ResourceLoader.exists(path) \
				and ResourceLoader.load_threaded_request(path) == OK:
			_preloading[path] = true


func _take_optional(path: String) -> Texture2D:
	if _preloading.erase(path):
		return ResourceLoader.load_threaded_get(path) as Texture2D
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _take_picture(index: int) -> Texture2D:
	var path := resolve_picture_path(_cutscene_id, index)
	var tex: Texture2D = null
	if path != "":
		tex = _take_optional(path)
		if tex == null:
			tex = _load_poster_texture(path)
	return tex if tex != null else _build_fallback_backdrop(_cutscene_id)


func _drain_preloads() -> void:
	for path: String in _preloading:
		ResourceLoader.load_threaded_get(path)
	_preloading.clear()


## ---- Girdi ----
func _input(event: InputEvent) -> void:
	if not is_inside_tree() or _is_suspended():
		return
	var skip := _is_skip_event(event)
	var tap := _is_tap(event)
	if not skip and not tap and not _is_accept_event(event):
		return
	if tap and _phase == Phase.PLAYING and _hits_skip_button(event):
		## Geç düğmesi kendi basışını alır.
		return
	## Basışlar alttaki oyuna sızmaz; bırakmalar geçer ki tutulu tuş kalmasın.
	get_viewport().set_input_as_handled()
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		## Dokunuşun fareye kopyası (ya da tersi): aynı basış iki kez sayılmaz.
		return
	if skip:
		_on_skip_pressed()
	else:
		_advance()


func _is_tap(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).pressed
	if event is InputEventMouseButton:
		var me := event as InputEventMouseButton
		return me.pressed and me.button_index == MOUSE_BUTTON_LEFT
	return false


func _hits_skip_button(event: InputEvent) -> bool:
	return _skip_button.get_global_rect().has_point(event.get("position"))


## Bütün sahneyi geçen tuşlar.
func _is_skip_event(event: InputEvent) -> bool:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode in [KEY_ESCAPE, KEY_BACK] or ke.physical_keycode == KEY_ESCAPE):
			return true
	return InputMap.has_action(&"ui_cancel") and event.is_action_pressed(&"ui_cancel")


## Yazıyı ilerleten tuşlar. Basılı tutmak (echo) satır atlatmaz.
func _is_accept_event(event: InputEvent) -> bool:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E] \
				or ke.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E]):
			return true
	for action: StringName in [&"ui_accept", &"interact"]:
		if InputMap.has_action(action) and event.is_action_pressed(action):
			return true
	return false


## ---- Arayüz ----
func _build_ui() -> void:
	## Kök her zaman tam ekran ve STOP: nefes payında da alttaki düğmelere basılamaz.
	_root_control = Control.new()
	_root_control.name = "Root"
	_root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_control.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root_control)

	_stage = Control.new()
	_stage.name = "Stage"
	_stage.visible = false
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(_stage)

	var backdrop := ColorRect.new()
	backdrop.name = "Letterbox"
	backdrop.color = COLOR_LETTERBOX
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(backdrop)

	_picture_layer = Control.new()
	_picture_layer.name = "Pictures"
	_picture_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_picture_layer)

	_stage.add_child(_build_bottom_veil())
	_build_text_band()
	_build_skip_button()

	## Yumuşak kararma / açılma perdesi.
	_fade_curtain = ColorRect.new()
	_fade_curtain.name = "FadeCurtain"
	_fade_curtain.color = COLOR_LETTERBOX
	_fade_curtain.modulate.a = 0.0
	_fade_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(_fade_curtain)


## Resmin altına yalnız hafif bir gölge: çizim alt kenara kadar görünür, okunurluğu yazının konturu taşır.
func _build_bottom_veil() -> TextureRect:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	grad.colors = PackedColorArray([
		Color(COLOR_LETTERBOX, 0.0),
		Color(COLOR_LETTERBOX, 0.50),
		Color(COLOR_LETTERBOX, VEIL_ALPHA),
	])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill_from = Vector2(0.0, 0.0)
	grad_tex.fill_to = Vector2(0.0, 1.0)
	grad_tex.width = 8
	grad_tex.height = 128
	var veil := TextureRect.new()
	veil.name = "BottomGradient"
	veil.texture = grad_tex
	veil.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	veil.stretch_mode = TextureRect.STRETCH_SCALE
	veil.anchor_top = VEIL_TOP
	veil.anchor_right = 1.0
	veil.anchor_bottom = 1.0
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return veil


func _build_text_band() -> void:
	_text_band = Control.new()
	_text_band.name = "TextBand"
	_text_band.anchor_left = 0.5
	_text_band.anchor_right = 0.5
	_text_band.anchor_top = 1.0
	_text_band.anchor_bottom = 1.0
	_text_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_text_band)

	_speaker_label = _band_label("SpeakerLabel", 0.0, 22.0)
	var pal := _get_autoload(get_tree(), "Palette")
	var speaker_color := COLOR_SUBTITLE
	if pal != null:
		speaker_color = (pal.call("speaker_style", &"shilda") as Dictionary)["speaker"]
	_style_label(_speaker_label, SPEAKER_BASE_SIZE, true, speaker_color)

	_subtitle_label = _band_label("SubtitleLabel", 22.0, 74.0)
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	## Satır kırılımı baştan bellidir: yazılırken kelime alt satıra zıplamaz.
	_subtitle_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_style_label(_subtitle_label, SUBTITLE_BASE_SIZE, false, COLOR_SUBTITLE)

	_marker = Control.new()
	_marker.name = "ContinueMarker"
	_marker.visible = false
	_marker.anchor_left = 0.5
	_marker.anchor_right = 0.5
	_marker.offset_top = 76.0
	_marker.offset_bottom = 84.0
	_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marker.draw.connect(func() -> void:
		var tri := PackedVector2Array([Vector2(-6.0, 0.0), Vector2(6.0, 0.0), Vector2(0.0, 7.0)])
		var edge := PackedVector2Array([Vector2(-9.5, -2.0), Vector2(9.5, -2.0), Vector2(0.0, 10.0)])
		_marker.draw_colored_polygon(edge, COLOR_OUTLINE)
		_marker.draw_colored_polygon(tri, COLOR_MARKER))
	_text_band.add_child(_marker)

	## Yalnız ilk ara sahnenin ilk satırında, bir kez görünür.
	_hint_label = _band_label("TapHint", 71.0, 89.0)
	_hint_label.text = TAP_HINT_TEXT
	_hint_label.visible = false
	_style_label(_hint_label, HINT_SIZE, false, COLOR_MARKER)


func _band_label(node_name: String, top: float, bottom: float) -> Label:
	var lbl := Label.new()
	lbl.name = node_name
	lbl.anchor_right = 1.0
	lbl.offset_top = top
	lbl.offset_bottom = bottom
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text_band.add_child(lbl)
	return lbl


## Sağ üst tıklanabilir "Geç" düğmesi: ikinci basışta bütün sahneyi geçer.
## Boyutu iki yazıda da aynıdır; parmak ikinci basışta düğmeyi aramasın.
func _build_skip_button() -> void:
	_skip_button = Button.new()
	_skip_button.name = "SkipButton"
	_skip_button.text = SKIP_TEXT
	_skip_button.anchor_left = 1.0
	_skip_button.anchor_right = 1.0
	_skip_button.offset_left = -136.0
	_skip_button.offset_right = -16.0
	_skip_button.offset_top = 10.0
	_skip_button.offset_bottom = 54.0
	_skip_button.custom_minimum_size = Vector2(120.0, 44.0)
	_skip_button.focus_mode = Control.FOCUS_NONE
	_style_skip_button(_skip_button)
	_skip_button.pressed.connect(_on_skip_pressed)
	_stage.add_child(_skip_button)


func _style_label(lbl: Label, base_size: int, bold: bool, color: Color) -> void:
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var ut := _get_autoload(get_tree(), "UiTheme")
	var sz := base_size
	if ut != null and ut.has_method("scaled"):
		sz = clampi(int(ut.call("scaled", base_size)), 14, 20)
	if ut != null and ut.has_method("apply_cinematic_outlined"):
		ut.call("apply_cinematic_outlined", lbl, sz, bold, color)
	elif ut != null and ut.has_method("apply_outlined"):
		ut.call("apply_outlined", lbl, sz, bold, color)
	else:
		var font := _load_fallback_font(bold)
		if font != null:
			lbl.add_theme_font_override("font", font)
		lbl.add_theme_font_size_override("font_size", sz)
		lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", COLOR_TEXT_OUTLINE)
	lbl.add_theme_constant_override("outline_size", TEXT_OUTLINE)
	lbl.add_theme_color_override("font_shadow_color", Color(COLOR_OUTLINE, TEXT_HALO_ALPHA))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.add_theme_constant_override("shadow_outline_size", TEXT_HALO)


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

	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_color_override("font_color", COLOR_SUBTITLE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)

	var ut := _get_autoload(get_tree(), "UiTheme")
	if ut != null and ut.has_method("apply_cinematic_label"):
		ut.call("apply_cinematic_label", btn, SKIP_BTN_BASE_SIZE, false)
	elif ut != null and ut.has_method("apply_label"):
		ut.call("apply_label", btn, SKIP_BTN_BASE_SIZE, false)
	else:
		var font := _load_fallback_font(false)
		if font != null:
			btn.add_theme_font_override("font", font)
		btn.add_theme_font_size_override("font_size", SKIP_BTN_BASE_SIZE)


func _load_fallback_font(bold: bool = false) -> Font:
	var primary := FONT_BOLD_PATH if bold else FONT_REG_PATH
	for path: String in [primary, FONT_REG_PATH, FONT_FALLBACK_PATH]:
		if ResourceLoader.exists(path):
			var f := load(path) as Font
			if f is FontFile and path != FONT_FALLBACK_PATH:
				var ff := f as FontFile
				ff.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
				ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
				ff.hinting = TextServer.HINTING_LIGHT
			if f != null:
				return f
	return null


## Resim henüz yoksa temiz gotik yedek arka plan üretir.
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


## Geç düğmesi ve geri tuşu aynı kuraldan geçer: ilk basış sorar, ikincisi sahneyi kapatır.
func _on_skip_pressed() -> void:
	if _closing or _phase != Phase.PLAYING or _elapsed < SKIP_GRACE_SEC:
		return
	if _skip_armed_left <= 0.0:
		_arm_skip(SKIP_CONFIRM_SEC)
	elif SKIP_CONFIRM_SEC - _skip_armed_left >= SKIP_DEBOUNCE_SEC:
		_finish(true)


func _arm_skip(left: float) -> void:
	_skip_armed_left = maxf(0.0, left)
	_skip_button.text = SKIP_CONFIRM_TEXT if _skip_armed_left > 0.0 else SKIP_TEXT


func _finish(skipped: bool) -> void:
	if _closing:
		return
	_closing = true
	_kill_tweens()
	_pending_sfx.clear()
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

	_unduck_audio()
	set_process(false)
	_stage.visible = false
	if _on_black.is_valid():
		_on_black.call()
		if _emitted_finished or not is_inside_tree():
			return
	if not _replay_mode and _cutscene_id in HANDOVER_AT_BLACK:
		_open_gate()
		_end_scene()
		return
	## Oda bir anda belirmesin: önce perde açılır, sonra girdi verilir, kısa boşluktan sonra çağırana dönülür.
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade_curtain, "modulate:a", 0.0, REVEAL_SEC).set_trans(Tween.TRANS_SINE)
	_fade_tween.tween_callback(_open_gate)
	_fade_tween.tween_interval(AFTER_GAP_SEC)
	_fade_tween.tween_callback(_end_scene)


## Oyuncuyu serbest bırakır; bundan sonra bu katman hiçbir girdiye karışmaz.
func _open_gate() -> void:
	if _gate_opened:
		return
	_gate_opened = true
	set_process_input(false)
	if _root_control != null:
		_root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_release_gate()


func _end_scene() -> void:
	_disconnect_interrupts()
	if not is_queued_for_deletion():
		queue_free()
	_emit_finished_once()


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
