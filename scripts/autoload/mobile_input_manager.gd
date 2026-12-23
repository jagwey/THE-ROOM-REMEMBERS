extends Node
## Mobil sanal joystick + düğme durumu. Klavye/gamepad yedekleri de buradan okunur.

signal attack_pressed
signal dash_pressed
signal interact_pressed
signal jump_pressed
signal jump_released
signal skill_pressed

var move_vector: Vector2 = Vector2.ZERO
var attack_held: bool = false
var dash_held: bool = false
var interact_held: bool = false
var jump_held: bool = false
var _jump_sources: Dictionary = {}
## Mobil haptik titreşim tercihi (ayar menüsünden değiştirilebilir).
## Türetilmiş: asıl değer GameSettings.haptics_level (0 Kapalı · 1 Hafif · 2 Normal · 3 Güçlü).
var haptics_enabled: bool:
	get:
		return GameSettings.haptics_on()
	set(v):
		GameSettings.haptics_level = 2 if v else 0
## Adlı titreşim kalıpları: pozitif = titreşim ms, negatif = bekleme ms.
const HAPTIC_PATTERNS := {
	&"damage": [25],
	&"death": [60, -90, 120],
	&"solve": [15, -60, 20],
	&"ui": [10],
}
## Kontrol yeniden verilince (diyalog/ölüm/menü sonrası) basılı kalan yön girişi
## karakteri kendi kendine koşturmasın: önce nötre dönülmeli (taze basış şartı).
var _need_neutral: bool = true


## Dokunmatik veya Android haptik titreşimi.
func vibrate(duration_ms: int = 20) -> void:
	if not haptics_enabled:
		return
	if OS.has_feature("mobile") or OS.has_feature("android") or OS.get_environment("TORIMON_TEST_HAPTICS") == "1":
		Input.vibrate_handheld(GameSettings.scale_haptic_ms(duration_ms))


## Adlı kalıp çalar (&"damage" | &"death" | &"solve" | &"ui"). Kapalıysa hiçbir şey yapmaz.
func haptic(kind: StringName) -> void:
	if not haptics_enabled or not HAPTIC_PATTERNS.has(kind):
		return
	_play_haptic_pattern(HAPTIC_PATTERNS[kind])


func _play_haptic_pattern(steps: Array) -> void:
	for s in steps:
		var ms := int(s)
		if ms < 0:
			if not is_inside_tree():
				return
			await get_tree().create_timer(float(-ms) / 1000.0, true, false, true).timeout
		else:
			vibrate(ms)


## Dokunmatik arayüz mü (Android/iOS)? Metinler klavye tuşu yerine HUD buton adı söyler.
func is_touch_ui() -> bool:
	return OS.has_feature("mobile") or OS.get_environment("TORIMON_TOUCH_UI") == "1"


## HUD ve ana menü aynı pencere pikselini mantıksal viewport birimine dönüştürür.
func safe_insets(view_size: Vector2) -> Vector4:
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var win := Vector2(DisplayServer.window_get_size())
	if not safe.has_area() or win.x <= 0 or win.y <= 0:
		return Vector4.ZERO
	var scale := view_size / win
	var start := safe.position * scale
	var end := (win - safe.end) * scale
	if start.x + end.x >= view_size.x * 0.9 or start.y + end.y >= view_size.y * 0.9:
		return Vector4.ZERO
	return Vector4(clampf(start.x, 0, 64), clampf(start.y, 0, 48), clampf(end.x, 0, 64), clampf(end.y, 0, 48))


## Ortalı paneli güvenli alana oturtur: çentik varsa içeri kayar, sığmıyorsa orantılı küçülür.
func fit_to_safe(panel: Control, base_size: Vector2, area: Rect2) -> void:
	var view := panel.get_viewport_rect().size
	var ins := safe_insets(view)
	var room := area.intersection(Rect2(ins.x, ins.y, view.x - ins.x - ins.z, view.y - ins.y - ins.w))
	if not room.has_area():
		return
	var shift := (room.get_center() - area.get_center()).round()
	panel.offset_left = shift.x - base_size.x * 0.5
	panel.offset_right = shift.x + base_size.x * 0.5
	panel.offset_top = shift.y - base_size.y * 0.5
	panel.offset_bottom = shift.y + base_size.y * 0.5
	panel.pivot_offset = base_size * 0.5
	panel.scale = Vector2.ONE * minf(1.0, minf(room.size.x / base_size.x, room.size.y / base_size.y))


## Eylemin oyuncuya gösterilecek adı: masaüstünde tuş, mobilde HUD butonu.
func control_name(action: StringName) -> String:
	var touch := is_touch_ui()
	match action:
		&"interact":
			return "Dokun" if touch else "E"
		&"attack":
			return "Kılıç" if touch else "Z"
		&"dash":
			return "Atıl" if touch else "X"
		&"jump":
			return "Zıpla" if touch else "W/Space"
		&"skill":
			return "Kılıcı basılı tutup bırak" if touch else "Q"
		&"journal":
			return "Günlük" if touch else "I"
	return String(action)


func set_move_vector(v: Vector2) -> void:
	move_vector = v.limit_length(1.0)


func get_move_axis() -> Vector2:
	if UiGate.blocks_movement():
		_need_neutral = true
		return Vector2.ZERO
	var axis := move_vector
	if axis.length() < 0.05:
		axis = Vector2(Input.get_axis("ui_left", "ui_right"), 0.0)
	else:
		axis.y = 0.0
	if _need_neutral:
		if absf(axis.x) < 0.2:
			_need_neutral = false
		return Vector2.ZERO
	return axis


func clear_held_inputs() -> void:
	move_vector = Vector2.ZERO
	_need_neutral = true
	attack_held = false
	dash_held = false
	interact_held = false
	_jump_sources.clear()
	if jump_held:
		jump_held = false
		jump_released.emit()


func press_jump(source: StringName = &"keyboard") -> void:
	if UiGate.blocks_movement() or _jump_sources.has(source):
		return
	_jump_sources[source] = true
	if not jump_held:
		jump_held = true
		jump_pressed.emit()


func release_jump(source: StringName = &"keyboard") -> void:
	if _jump_sources.erase(source) and _jump_sources.is_empty():
		jump_held = false
		jump_released.emit()


func press_skill() -> void:
	if UiGate.blocks_combat():
		return
	skill_pressed.emit()


func press_attack() -> void:
	if UiGate.blocks_combat():
		return
	attack_held = true
	attack_pressed.emit()


func release_attack() -> void:
	attack_held = false


func press_dash() -> void:
	if UiGate.blocks_combat():
		return
	dash_held = true
	dash_pressed.emit()


func release_dash() -> void:
	dash_held = false


func press_interact() -> void:
	if UiGate.is_cutscene() or UiGate.blocks_dialogue_advance():
		return
	interact_held = true
	interact_pressed.emit()


func release_interact() -> void:
	interact_held = false


func _notification(what: int) -> void:
	# Odak kaybı / arka plan — tutulan girişleri bırak
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		clear_held_inputs()
	# v1.4.1: FOCUS_OUT Android'de geçici overlay'lerde de gelir (bildirim perdesi, jest çubuğu,
	# kenar kaydırma). Menüyü yalnız gerçek arka plana geçişte (PAUSED) aç; odak kaybında sadece kaydet.
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_autosave_and_pause()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_autosave_only()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		if save_pending:
			_try_autosave(false)
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_go_back()


var _last_back_frame: int = -100


func _ready() -> void:
	## Android geri: bildirim, kök pencere sinyali ve KEY_BACK — hangisi gelirse; aynı karede bir kez işlenir.
	get_tree().root.go_back_requested.connect(_on_go_back)


func _input(event: InputEvent) -> void:
	if UiGate.is_cutscene():
		return
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_BACK:
		_on_go_back()
		get_viewport().set_input_as_handled()


const _FINAL_SEQUENCE := preload("res://scripts/story/final_sequence.gd")


func _is_ending_active() -> bool:
	return EndingManager.current != EndingManager.Ending.NONE or _FINAL_SEQUENCE.is_running or UiGate.current_layer() == UiGate.Layer.ENDING


func _on_go_back() -> void:
	if UiGate.is_cutscene():
		return
	var frame := Engine.get_process_frames()
	if frame - _last_back_frame < 3:
		return
	_last_back_frame = frame
	if _is_ending_active():
		return
	var hud := get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("cancel_seal_code") and hud.has_method("is_seal_code_open") and hud.is_seal_code_open():
		hud.cancel_seal_code()
		return
	for page_puzzle in get_tree().get_nodes_in_group("page_puzzle"):
		if page_puzzle.visible and page_puzzle.has_method("close_puzzle"):
			page_puzzle.close_puzzle()
			return
	var menu := get_tree().get_first_node_in_group("session_menu")
	var journal := get_tree().get_first_node_in_group("journal_ui")
	if journal and journal.visible:
		if menu and (menu.is_overlay_open() or menu.is_menu_open()):
			menu.handle_back()
		else:
			journal.close_journal()
		return
	if menu == null or not menu.has_method("handle_back"):
		return
	# v1.4.1: oyun sırasında Android kenar-kaydırma "geri" jesti (sol joystick ekran kenarında)
	# menüyü sürekli açıyordu. Oynanışta menü için 1.5 sn içinde ikinci geri gerekir.
	if _is_gameplay_back(menu):
		var now := Time.get_ticks_msec()
		if now - _first_back_ms > BACK_CONFIRM_MS:
			_first_back_ms = now
			## Bildirim yayılırken düğüm eklenemez; yazı kare sonunda kurulur.
			_show_back_hint.call_deferred()
			return
		_first_back_ms = -100000
	if _back_hint_tween != null and _back_hint_tween.is_valid():
		_back_hint_tween.kill()
	if is_instance_valid(_back_hint):
		_back_hint.visible = false
	menu.handle_back()


const BACK_CONFIRM_MS := 1500
var _first_back_ms: int = -100000
var _back_hint: Label = null
var _back_hint_tween: Tween = null


func _is_gameplay_back(menu: Node) -> bool:
	if UiGate.current_layer() != UiGate.Layer.NONE:
		return false
	if menu.has_method("is_title_open") and menu.is_title_open():
		return false
	if menu.has_method("is_confirm_open") and menu.is_confirm_open():
		return false
	if menu.has_method("is_menu_open") and menu.is_menu_open():
		return false
	return true


func _show_back_hint() -> void:
	if TestMode.active: return ## ortak ayar dosyasındaki sayaç harcanmasın
	## Yalnız ilk iki gösterimde (kalıcı sayaç); sonra çift geri sessizce çalışır.
	GameSettings.ensure_loaded()
	if GameSettings.back_hint_count >= GameSettings.BACK_HINT_MAX:
		return
	GameSettings.back_hint_count += 1
	GameSettings.save_settings()
	if _back_hint == null:
		var layer := CanvasLayer.new()
		layer.layer = 90
		add_child(layer)
		_back_hint = Label.new()
		_back_hint.text = "Kitabı açmak için tekrar geri"
		_back_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.apply_outlined(_back_hint, UiTheme.scaled(UiTheme.HINT), false, Color("#E1D3D1"))
		_back_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_back_hint)
		_back_hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_back_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_back_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 48)
	_back_hint.modulate.a = 1.0
	_back_hint.visible = true
	if _back_hint_tween != null and _back_hint_tween.is_valid():
		_back_hint_tween.kill()
	_back_hint_tween = create_tween()
	_back_hint_tween.tween_interval(1.0)
	_back_hint_tween.tween_property(_back_hint, "modulate:a", 0.0, 0.4)


## Odak kaybı: menü açmadan ilerlemeyi kaydet.
func _autosave_only() -> void:
	_try_autosave(false)


var _last_autosave_frame: int = -100
## Arka plan kaydı en az bu kadar aralıkla yazılır (bildirim perdesi çekip bırakma IO patlaması).
const AUTOSAVE_DEBOUNCE_MS := 2000
const PENDING_SAVE_RETRY_S := 0.25
const PENDING_SAVE_MAX_TRIES := 40
var _last_save_ms: int = -100000
var save_pending: bool = false
var _pending_retry_running: bool = false
## Test için: masaüstünde de mobil yolu çalıştır.
var force_mobile_for_test: bool = false
## Test için: bekleyen kayıt deneme aralığı (<= 0 → PENDING_SAVE_RETRY_S).
var retry_interval_for_test: float = 0.0
## P1-3: denemeler bittiğinde son yazım hâlâ başarısızsa true (ve autosave_failed yayılır).
var last_autosave_failed: bool = false
var _last_attempt_failed: bool = false
## Yeni oyun / başlığa dönüş eski bekleyen döngüyü geçersiz kılar (bayat kayıt yazılmasın).
var _autosave_gen: int = 0
signal autosave_failed

const _ROOM_TRANSITION := preload("res://scripts/world/room_transition.gd")

## Possession veya kapı geçişi sırasında konum/oda uyuşmayabilir; kayıt ertelenir.
func _unsafe_to_autosave() -> bool:
	return CurseManager.possessing or _ROOM_TRANSITION.is_transitioning()


## Kayıt yolunun ortak gövdesi. Güvensizse yazma; geçiş/ele geçirme bitince kayıt yaz (save_pending).
## Dönüş: kayıt şimdi yazıldı mı.
func _try_autosave(open_menu: bool) -> bool:
	if not (OS.has_feature("mobile") or force_mobile_for_test) or get_tree() == null or get_tree().current_scene == null:
		return false
	var menu := get_tree().get_first_node_in_group("session_menu")
	if menu and menu.has_method("is_title_open") and menu.is_title_open():
		return false
	if DeathManager.is_dying or _is_ending_active():
		return false
	if _unsafe_to_autosave():
		_schedule_pending_save()
		return false
	var wrote := false
	var now := Time.get_ticks_msec()
	if now - _last_save_ms >= AUTOSAVE_DEBOUNCE_MS:
		## P1-3: yalnız gerçekten yazıldıysa debounce ilerler ve bekleyen kayıt temizlenir.
		wrote = SaveManager.save_resume_point()
		if not wrote:
			_last_attempt_failed = true
			push_warning("Otomatik kayıt yazılamadı — tekrar denenecek")
			_schedule_pending_save()
			return false
		_last_save_ms = now
		_last_attempt_failed = false
		last_autosave_failed = false
	save_pending = false
	if open_menu and menu and menu.has_method("open_menu") and UiGate.current_layer() == UiGate.Layer.NONE:
		menu.open_menu()
	return wrote


func _schedule_pending_save() -> void:
	save_pending = true
	if _pending_retry_running:
		return
	_pending_retry_running = true
	_run_pending_save()


func _run_pending_save() -> void:
	var gen := _autosave_gen
	var tries := 0
	while save_pending and tries < PENDING_SAVE_MAX_TRIES:
		tries += 1
		var tree := get_tree()
		if tree == null:
			break
		var wait := retry_interval_for_test if retry_interval_for_test > 0.0 else PENDING_SAVE_RETRY_S
		await tree.create_timer(wait).timeout
		if gen != _autosave_gen:
			return ## iptal edildi (yeni oyun / başlık); yeni döngünün bayrağına dokunma
		if not save_pending:
			break
		if DeathManager.is_dying or UiGate.current_layer() == UiGate.Layer.ENDING:
			save_pending = false
			break
		if _unsafe_to_autosave():
			continue
		_try_autosave(false)
	_pending_retry_running = false
	if save_pending and tries >= PENDING_SAVE_MAX_TRIES:
		save_pending = false
		if _last_attempt_failed:
			_notify_autosave_failed()


## P1-3: tekrar denemeler tükendi ve kayıt yazılamadı — sessiz kalma, oyuncuyu uyar.
func _notify_autosave_failed() -> void:
	last_autosave_failed = true
	push_warning("Otomatik kayıt tekrar denemelere rağmen yazılamadı")
	autosave_failed.emit()
	var banner: Variant = load("res://scripts/ui/seal_banner.gd")
	if banner and get_tree() and get_tree().current_scene:
		banner.show_banner("Kayıt başarısız", "Otomatik kayıt yazılamadı — depolama alanını kontrol et")


## Bekleyen otomatik kaydı iptal eder (yeni oyun / başlığa dönüş / sıfırlama).
func cancel_pending_autosave() -> void:
	save_pending = false
	_pending_retry_running = false
	_last_attempt_failed = false
	_autosave_gen += 1


## Uygulama arka plana geçince ilerlemeyi yaz ve oyunu duraklat (telefon araması, ana ekran).
func _autosave_and_pause() -> void:
	var frame := Engine.get_process_frames()
	if frame == _last_autosave_frame:
		return
	_last_autosave_frame = frame
	_try_autosave(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and not event.is_echo():
		press_attack()
	elif event.is_action_released("attack"):
		release_attack()
	if event.is_action_pressed("dash") and not event.is_echo():
		press_dash()
	elif event.is_action_released("dash"):
		release_dash()
	if event.is_action_pressed("jump") and not event.is_echo():
		press_jump()
	elif event.is_action_released("jump"):
		release_jump()
	if event.is_action_pressed("skill") and not event.is_echo():
		press_skill()
	if event.is_action_pressed("interact") and not event.is_echo():
		press_interact()
	elif event.is_action_released("interact"):
		release_interact()
