extends Area2D
## Yankı Sunağı — etkileşince oyuncunun 8 saniyelik hareketi kaydedilir; sonra yarı saydam
## bir Noroi ikizi (EchoTwin) bu hareketi dünyada fiziksel olarak tekrarlar. İkiz plakaya
## basar / kolu çeker; oyuncu eşzamanlı olarak diğer mekanizmayı tetikler.
## Tüm anahtarlar (EchoSwitch) aynı anda aktifse puzzle_id çözülür.

const TWIN_SCRIPT := preload("res://scripts/world/echo_twin.gd")
const SWITCH_SCRIPT := preload("res://scripts/world/echo_switch.gd")
const TOUCH_AVOID_PAD := 6.0
## echo_altar_pedestal.png 64 px yüksek, üst 3 satırı boş: merkezden görünen tepeye 29 px.
const PEDESTAL_HALF := 29.0
const LABEL_GAP := 22.0

@export var puzzle_id: StringName = &"experiment_circuit"
@export var record_seconds: float = 8.0
@export var intro_speaker: String = "Shilda"
@export_multiline var intro_text: String = "Sunağa dokun; yankın sekiz saniyeni tekrarlar."
@export var solved_text: String = "İki devre birleşti, yol açık."
## "plate" (üstünde durulmalı) veya "lever" (çekildikten sonra kısa süre aktif)
@export var switch_kinds: PackedStringArray = PackedStringArray(["plate", "lever"])
@export var switch_positions: PackedVector2Array = PackedVector2Array([Vector2(-180, 32), Vector2(230, 0)])
@export var lever_hold_seconds: float = 1.6
## Plaka anahtarları üstünden inildikten sonra bu kadar süre aktif kalır (0 = anında söner).
@export var plate_hold_seconds: float = 0.0
## true: tüm anahtarlar aktifken puzzle_id yalnız "canlı" olur (çözülmez); biri düşünce canlılık söner.
@export var live_only: bool = false

## >= 0 ise ikiz kaydı bu x eksenine göre aynalı oynatır (x' = 2*axis - x).
@export var mirror_axis_x: float = -1.0

var _recording: bool = false
var _elapsed: float = 0.0
var _frames: Array = [] ## [t, pos, facing, anim]
var _events: Array = [] ## [t, "interact"]
var _twin: Node2D
var _switches: Array = []
var _mirror_levers: Array = []
var _label: Label
var _intro_done: bool = false
var _start_pos: Vector2
var _last_rec_interact_frame: int = -1


## Aynalı yankı odalarında kolun simetrik dokunma noktası (dokunmatik + kayıtta aktif).
class MirrorLever extends Area2D:
	var altar: Node = null
	## an3 #16 / V3-002: kristal değil, kendi silueti olan kol (çubuk + topuz), PALE_LILAC.
	var _art: Node2D

	func _ready() -> void:
		collision_layer = 8
		collision_mask = 0
		monitoring = false
		monitorable = true
		visible = false
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(36, 56)
		cs.shape = rect
		add_child(cs)
		_art = Node2D.new()
		_art.name = "LeverArt"
		_art.position = Vector2(0, 14)
		add_child(_art)
		_art.draw.connect(_draw_lever)
		_art.queue_redraw()

	func _draw_lever() -> void:
		_art.draw_rect(Rect2(-9, -3, 18, 5), Palette.DEEP_STONE)
		_art.draw_rect(Rect2(-9, -3, 18, 1), Palette.STONE)
		_art.draw_rect(Rect2(-1, -34, 3, 32), Palette.PALE_LILAC)
		_art.draw_rect(Rect2(1, -34, 1, 32), Color(Palette.PALE_LILAC.darkened(0.35)))
		_art.draw_circle(Vector2(0.5, -37), 5.0, Palette.PALE_LILAC)
		_art.draw_rect(Rect2(-2, -40, 2, 2), Palette.IVORY)

	func can_interact() -> bool:
		return altar != null and is_instance_valid(altar) and bool(altar.get("_recording"))

	func get_interact_label() -> String:
		return "Yankı Kolu"

	func get_glow_kind() -> StringName:
		return &"normal"

	func on_interact(_by: Node) -> void:
		if not can_interact():
			return
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx(&"plate_press")
		if _art:
			var tw := create_tween()
			tw.tween_property(_art, "rotation", -0.35, 0.08)
			tw.tween_property(_art, "rotation", 0.0, 0.2)
		altar.call("notify_player_interact")


func _ready() -> void:
	add_to_group("echo_altar")
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	var spr := get_node_or_null("Sprite2D") as Sprite2D
	if spr == null:
		spr = Sprite2D.new()
		spr.name = "Sprite2D"
		add_child(spr)
	## Etkileşim noktası bazı odalarda y=268, diğerlerinde doğrudan zeminde.
	spr.position.y = clampf(288.0 - position.y, 0.0, 20.0) - 32.0
	spr.texture = preload("res://assets/props/echo_altar_pedestal.png")
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var pulse := spr.create_tween().set_loops()
	pulse.tween_property(spr, "modulate", Palette.PALE_LILAC.lerp(Color.WHITE, 0.55), 1.2)
	pulse.tween_property(spr, "modulate", Color.WHITE, 1.2)
	_label = Label.new()
	_label.position = Vector2(-80, -78)
	_label.size = Vector2(160, 24)
	_label.clip_text = false
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if UiTheme.has_method("apply_outlined"):
		UiTheme.call("apply_outlined", _label, 14)
	else:
		UiTheme.apply_label(_label, 14)
	UiTheme.track(_label, UiTheme.HINT)
	UiTheme.font_scale_changed.connect(_refit_label)
	var scrim := StyleBoxFlat.new()
	scrim.bg_color = Color("#19141F", 0.86)
	scrim.border_width_left = 1
	scrim.border_width_top = 1
	scrim.border_width_right = 1
	scrim.border_width_bottom = 1
	scrim.border_color = Color(Palette.ROSE_BRONZE, 0.85)
	scrim.content_margin_left = 6.0
	scrim.content_margin_right = 6.0
	scrim.content_margin_top = 2.0
	scrim.content_margin_bottom = 2.0
	scrim.anti_aliasing = false
	_label.add_theme_stylebox_override("normal", scrim)
	var um := CanvasItemMaterial.new()
	um.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_label.material = um
	_label.z_index = 20
	add_child(_label)
	UiTheme.compensate_dark_room.call_deferred(_label)
	RoomManager.room_changed.connect(_on_room_changed)
	if not DeathManager.death_started.is_connected(_on_death_started):
		DeathManager.death_started.connect(_on_death_started)
	if not CurseManager.possession_started.is_connected(_on_possession_started):
		CurseManager.possession_started.connect(_on_possession_started)
	if not UiGate.gate_changed.is_connected(_on_gate_changed):
		UiGate.gate_changed.connect(_on_gate_changed)
	if not PuzzleManager.puzzle_solved.is_connected(_on_puzzle_solved):
		PuzzleManager.puzzle_solved.connect(_on_puzzle_solved)
	_on_gate_changed(UiGate.current_layer())
	call_deferred("_build_switches")
	_refresh_label()


func sync_from_state() -> void:
	var solved := PuzzleManager.is_solved(puzzle_id)
	if solved:
		_abort()
		for sw in _switches:
			if is_instance_valid(sw) and sw.has_method("set_locked_on"):
				sw.call("set_locked_on")
	elif SaveManager.applying_save:
		_abort()
		_intro_done = false
	_refresh_label()


func _on_puzzle_solved(id: StringName) -> void:
	if id == puzzle_id:
		sync_from_state()


func _build_switches() -> void:
	for i in switch_kinds.size():
		var sw := Area2D.new()
		sw.set_script(SWITCH_SCRIPT)
		sw.set("kind", switch_kinds[i])
		sw.set("hold_seconds", lever_hold_seconds)
		sw.set("release_delay", plate_hold_seconds)
		sw.position = position + (switch_positions[i] if i < switch_positions.size() else Vector2(120 * i, 0))
		get_parent().add_child(sw)
		sw.connect("state_changed", _on_switch_changed)
		_switches.append(sw)
		if RoomManager.get_active_room_id() != _room_id():
			if not sw.has_meta("room_physics_suspended"):
				sw.set_meta("room_saved_layer", sw.collision_layer)
				sw.set_meta("room_saved_mask", sw.collision_mask)
				sw.set_meta("room_physics_suspended", true)
			sw.collision_layer = 0
			sw.collision_mask = 0
		if mirror_axis_x >= 0.0 and switch_kinds[i] == "lever":
			var mirror_pos_x := 2.0 * mirror_axis_x - sw.global_position.x
			if absf(mirror_pos_x - sw.global_position.x) > 24.0:
				var ml := MirrorLever.new()
				ml.name = "MirrorLever_%d" % i
				ml.altar = self
				ml.position = Vector2(sw.position.x + (mirror_pos_x - sw.global_position.x), sw.position.y)
				get_parent().add_child(ml)
				_mirror_levers.append(ml)
				if RoomManager.get_active_room_id() != _room_id():
					if not ml.has_meta("room_physics_suspended"):
						ml.set_meta("room_saved_layer", ml.collision_layer)
						ml.set_meta("room_saved_mask", ml.collision_mask)
						ml.set_meta("room_physics_suspended", true)
					ml.collision_layer = 0
					ml.collision_mask = 0
	if PuzzleManager.is_solved(puzzle_id):
		for sw in _switches:
			sw.call("set_locked_on")


func get_interact_label() -> String:
	return "Yankı Sunağı"


func get_glow_kind() -> StringName:
	return &"normal"


func on_interact(by: Node) -> void:
	if PuzzleManager.is_solved(puzzle_id):
		DialogueManager.say("Noroi", solved_text)
		return
	if _recording:
		_finish_recording()
		return
	if not _intro_done:
		_intro_done = true
		DialogueManager.say(intro_speaker, intro_text)
		var ok: bool = await DialogueManager.dialogue_finished
		if not ok or DeathManager.is_dying or CurseManager.possessing or RoomManager.get_active_room_id() != _room_id():
			_intro_done = false
			return
	_start_recording(by as Node2D)


func _start_recording(player: Node2D) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	_clear_twin()
	_recording = true
	_elapsed = 0.0
	_frames.clear()
	_events.clear()
	_start_pos = player.global_position
	if not MobileInputManager.interact_pressed.is_connected(_on_rec_interact):
		MobileInputManager.interact_pressed.connect(_on_rec_interact)
	if not MobileInputManager.attack_pressed.is_connected(_on_rec_attack):
		MobileInputManager.attack_pressed.connect(_on_rec_attack)
	if not MobileInputManager.skill_pressed.is_connected(_on_rec_skill):
		MobileInputManager.skill_pressed.connect(_on_rec_skill)
	_sfx(&"echo_record")
	_set_mirror_levers_active(true)
	if not bool(GameState.player_progress_knowledge.get("echo_altar_tip_shown", false)):
		GameState.player_progress_knowledge["echo_altar_tip_shown"] = true
		var hud := get_tree().get_first_node_in_group("hud")
		if hud and hud.has_method("queue_toast"):
			hud.call("queue_toast", "Sekiz saniye boyunca yankın seni izler, sonra aynısını yapar.", 4.0)
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.12)


func notify_player_interact() -> void:
	_on_rec_interact()


func _on_rec_interact() -> void:
	if _recording and _elapsed > 0.05:
		var frame := Engine.get_process_frames()
		if frame == _last_rec_interact_frame:
			return
		_last_rec_interact_frame = frame
		_events.append([_elapsed, "interact"])


func _on_rec_attack() -> void:
	if _recording and _elapsed > 0.05:
		_events.append([_elapsed, "attack"])


func _on_rec_skill() -> void:
	if _recording and _elapsed > 0.05:
		_events.append([_elapsed, "skill"])


func _cleanup_recording_signals() -> void:
	if MobileInputManager.interact_pressed.is_connected(_on_rec_interact):
		MobileInputManager.interact_pressed.disconnect(_on_rec_interact)
	if MobileInputManager.attack_pressed.is_connected(_on_rec_attack):
		MobileInputManager.attack_pressed.disconnect(_on_rec_attack)
	if MobileInputManager.skill_pressed.is_connected(_on_rec_skill):
		MobileInputManager.skill_pressed.disconnect(_on_rec_skill)


func _set_mirror_levers_active(on: bool) -> void:
	for ml in _mirror_levers:
		if is_instance_valid(ml):
			ml.visible = on and not PuzzleManager.is_solved(puzzle_id)


func _cancel_recording() -> void:
	_recording = false
	_set_mirror_levers_active(false)
	_cleanup_recording_signals()
	_frames.clear()
	_events.clear()
	_refresh_label()


func _abort() -> void:
	_cancel_recording()
	_clear_twin()
	if live_only and is_instance_valid(PuzzleManager):
		PuzzleManager.set_live(puzzle_id, false)


func _on_gate_changed(layer) -> void:
	if _label:
		_label.visible = int(layer) == int(UiGate.Layer.NONE)


func _on_room_changed(from_room: StringName, to_room: StringName) -> void:
	if from_room == _room_id() or to_room != _room_id():
		if _recording or _twin != null or live_only:
			_abort()


func _on_death_started(_reason: StringName) -> void:
	if _recording or _twin != null or live_only:
		_abort()


func _on_possession_started() -> void:
	_abort()


func _exit_tree() -> void:
	_abort()
	if is_instance_valid(RoomManager) and RoomManager.room_changed.is_connected(_on_room_changed):
		RoomManager.room_changed.disconnect(_on_room_changed)
	if is_instance_valid(DeathManager) and DeathManager.death_started.is_connected(_on_death_started):
		DeathManager.death_started.disconnect(_on_death_started)
	if is_instance_valid(CurseManager) and CurseManager.possession_started.is_connected(_on_possession_started):
		CurseManager.possession_started.disconnect(_on_possession_started)
	if is_instance_valid(UiGate) and UiGate.gate_changed.is_connected(_on_gate_changed):
		UiGate.gate_changed.disconnect(_on_gate_changed)
	if is_instance_valid(PuzzleManager) and PuzzleManager.puzzle_solved.is_connected(_on_puzzle_solved):
		PuzzleManager.puzzle_solved.disconnect(_on_puzzle_solved)


func _physics_process(delta: float) -> void:
	if not _recording:
		return
	if RoomManager.get_active_room_id() != _room_id():
		_cancel_recording()
		return
	if UiGate.pauses_world_threats():
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	_elapsed += delta
	var spr := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	_frames.append([_elapsed, player.global_position, spr.flip_h if spr else false, String(spr.animation) if spr else "idle"])
	_set_label_text(("Yankı dinliyor · %.1f" % maxf(0.0, record_seconds - _elapsed)).replace(".", ","))
	if _elapsed >= record_seconds:
		_finish_recording()


func _finish_recording() -> void:
	_recording = false
	_set_mirror_levers_active(false)
	_cleanup_recording_signals()
	if _frames.size() < 4:
		_refresh_label()
		return
	## Oyuncu "şimdiye" döner: kaydın başladığı yere.
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		player.global_position = _start_pos
		if player is CharacterBody2D:
			(player as CharacterBody2D).velocity = Vector2.ZERO
	_twin = Node2D.new()
	_twin.set_script(TWIN_SCRIPT)
	get_parent().add_child(_twin)
	if mirror_axis_x >= 0.0:
		_twin.call("set_mirror", mirror_axis_x)
	_twin.call("play_recording", _frames.duplicate(), _events.duplicate())
	_twin.connect("finished", _on_twin_finished)
	_sfx(&"echo_playback")
	_set_label_text("Yankın hareket ediyor")


func _on_twin_finished() -> void:
	_twin = null
	if not PuzzleManager.is_solved(puzzle_id):
		_set_label_text("Yankı söndü · yeniden kaydet")


func _on_switch_changed(_active: bool) -> void:
	if live_only:
		var all_on := not _switches.is_empty()
		for sw in _switches:
			if not bool(sw.get("active")):
				all_on = false
				break
		PuzzleManager.set_live(puzzle_id, all_on)
		return
	if PuzzleManager.is_solved(puzzle_id) or _switches.is_empty():
		return
	for sw in _switches:
		if not bool(sw.get("active")):
			return
	PuzzleManager.mark_solved(puzzle_id)
	for sw in _switches:
		sw.call("set_locked_on")
	_sfx(&"door_open")
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("zoom_to"):
		cam.zoom_to(1.22, 1.4)
	SaveManager.save_game()
	DialogueManager.say("Noroi", "Yankım yerini tuttu, kilit açıldı.")
	DialogueManager.say("Noroi", solved_text)
	_refresh_label()


func _clear_twin() -> void:
	if _twin and is_instance_valid(_twin):
		_twin.queue_free()
	_twin = null


## AN3-003: uzun metin (ör. "Yankı söndü · yeniden kaydet") 160 px'e sığmazsa kutu genişler, ortada kalır.
func _set_label_text(t: String) -> void:
	if _label == null:
		return
	_label.text = t
	var font := _label.get_theme_font("font")
	var w := 160.0
	if font:
		w = maxf(160.0, font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, _label.get_theme_font_size("font_size")).x + 20.0)
	_label.size = Vector2(w, 26)
	_place_label()


func _refit_label() -> void:
	_set_label_text(_label.text)


func _process(_delta: float) -> void:
	if _label.is_visible_in_tree():
		_place_label()


## Etiketin alt kenarı: kaidenin görünen tepesinden ölçülür; altlık hangi yükseklikte olursa olsun
## yazı kaideye de arkasındaki insan boyu figürün başına da binmez.
func _label_bottom() -> float:
	var spr := get_node_or_null("Sprite2D") as Sprite2D
	var top := (spr.position.y if spr else -32.0) - PEDESTAL_HALF
	return top - LABEL_GAP


func _place_label() -> void:
	## Her karede sabit çıpadan başla, kamera uzaklaşınca etiketi yerine getir.
	var anchor := Vector2(-_label.size.x * 0.5, _label_bottom() - _label.size.y)
	var hud := get_tree().get_first_node_in_group("hud")
	if hud == null or not hud.has_method("get_touch_button_screen_rects"):
		_label.position = anchor
		return
	var buttons: Array[Rect2] = hud.get_touch_button_screen_rects()
	if buttons.is_empty():
		_label.position = anchor
		return
	var xf := get_global_transform_with_canvas()
	var screen := xf * Rect2(anchor, _label.size)
	var view := get_viewport_rect()
	for _step in buttons.size():
		var previous := screen.position
		for button in buttons:
			var padded := button.grow(TOUCH_AVOID_PAD)
			if not screen.intersects(padded):
				continue
			var above := padded.position.y - screen.size.y
			if above >= view.position.y:
				screen.position.y = above
			elif padded.position.x - screen.size.x >= view.position.x:
				screen.position.x = padded.position.x - screen.size.x
			else:
				screen.position.x = padded.end.x
		if screen.position == previous:
			break
	_label.position = xf.affine_inverse() * screen.position


func _refresh_label() -> void:
	if _label == null:
		return
	if PuzzleManager.is_solved(puzzle_id):
		_set_label_text("Yankı Sunağı · çözüldü")
	else:
		_set_label_text("Yankı Sunağı · %s: kaydet" % MobileInputManager.control_name(&"interact"))


func _room_id() -> StringName:
	var p: Node = get_parent()
	while p:
		if "room_id" in p:
			return p.get("room_id")
		p = p.get_parent()
	return RoomManager.get_active_room_id()


func _sfx(id: StringName) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(id)


## Test/otomasyon kancası: kaydı doğrudan verilen karelerle başlat.
func debug_play(frames: Array, events: Array) -> void:
	var p := get_tree().get_first_node_in_group("player") as Node2D
	if p:
		_start_pos = p.global_position
	_frames = frames
	_events = events
	_recording = true
	_finish_recording()
