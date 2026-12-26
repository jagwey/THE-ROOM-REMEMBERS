extends StaticBody2D
## Mor ruh mührü / mühürlü sarmaşık — yalnız Ruh Kesimi (Soul Slash) açar. Açılınca puzzle_id çözülür.

@export var puzzle_id: StringName = &"soul_seal"
@export var height: float = 110.0
## Mührün "arka" yüzü: 1 = sağ, -1 = sol, 0 = yok. Oyuncu arka taraftan gelirse
## (ör. başka yoldan mahzene girip geri dönerse) mühür kendiliğinden çözülür;
## yoksa Ruh Kesimi olmadan odada kapana kısılırdı.
@export var back_side: int = 0
## Yetenek yokken söylenen ret repliği (boşsa varsayılan satır). Yeteneğin alındığı odanın adını içermeli.
@export var refusal_line: String = ""
## Doluysa bu puzzle çözülmeden kesim reddedilir (yanlış kesim hiçbir şeyi bozmaz).
@export var requires: StringName = &""
## false: çarpışma gövdesi yok (duvardaki damar); yine de kesimle açılır.
@export var blocking: bool = true
@export var wrong_line: String = ""

const SEAL_BREAK_SHEET_PATH := "res://assets/props/soul_seal_break_sheet.png"
const SEAL_BREAK_FRAMES := 4

var _vis: Node2D
var _vines: Sprite2D
var _sigil: Sprite2D
var _shape: CollisionShape2D
var _hint_done: bool = false
var _solving: bool = false
var _open_gen: int = 0
var _fx_nodes: Array[Node] = []


func _ready() -> void:
	add_to_group("soul_seal")
	collision_layer = 1 | 32
	collision_mask = 0
	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, height)
	_shape.shape = rect
	_shape.disabled = not blocking
	_shape.position = Vector2(0, -height * 0.5)
	add_child(_shape)
	_vis = Node2D.new()
	add_child(_vis)
	_vines = Sprite2D.new()
	_vines.name = "SealVines"
	## Tavandan inen zincir, boyunduruk ve zemin bağları; alt kenar zemine oturur.
	_vines.texture = load("res://assets/props/seal_bond.png")
	_vines.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_vines.centered = false
	_vines.position = Vector2(-32, -320)
	_vis.add_child(_vines)
	_sigil = Sprite2D.new()
	_sigil.name = "SealSigil"
	_sigil.texture = load(SEAL_BREAK_SHEET_PATH)
	_sigil.hframes = SEAL_BREAK_FRAMES
	_sigil.vframes = 1
	_sigil.frame = 0
	_sigil.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sigil.position = Vector2(0, -roundf(height * 0.55))
	_sigil.scale = Vector2.ONE
	_sigil.modulate = Color.WHITE
	_vis.add_child(_sigil)
	PuzzleManager.puzzle_solved.connect(func(id: StringName): if id == puzzle_id and not _solving and (_shape.disabled == false or not blocking): _open(false))
	if back_side != 0:
		_add_back_sensor()
	sync_from_state()


func _exit_tree() -> void:
	_clear_fx()


func sync_from_state() -> void:
	_open_gen += 1
	_clear_fx()
	_solving = false
	_vis.modulate = Color.WHITE
	if _sigil != null:
		_sigil.frame = 0
		_sigil.visible = true
	if _vines != null:
		_vines.visible = true
	if PuzzleManager.is_solved(puzzle_id):
		_open(false)
	else:
		_vis.visible = true
		RoomManager.set_room_layer(self, 1 | 32)
		_shape.set_deferred("disabled", not blocking)


func _add_back_sensor() -> void:
	var sensor := Area2D.new()
	sensor.name = "BackSensor"
	sensor.collision_layer = 0
	sensor.collision_mask = 0xFFFF
	sensor.monitorable = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(56, height)
	cs.shape = r
	cs.position = Vector2(float(signi(back_side)) * 44.0, -height * 0.5)
	sensor.add_child(cs)
	add_child(sensor)
	sensor.body_entered.connect(_on_back_body)


func _on_back_body(body: Node) -> void:
	if not body.is_in_group("player") or PuzzleManager.is_solved(puzzle_id):
		return
	if signf(body.global_position.x - global_position.x) != float(signi(back_side)):
		return
	_solve("Mühür bu yandan sadece bir sürgü. Çektim, çözüldü.")


func receive_soul_slash(_from: Node) -> void:
	if is_inside_tree():
		for t in get_tree().get_nodes_in_group("echo_trial"):
			if t.has_method("note_ability"):
				t.note_ability(&"soul_slash", self)
	if PuzzleManager.is_solved(puzzle_id):
		return
	if requires != &"" and not PuzzleManager.is_solved(requires):
		if wrong_line != "":
			DialogueManager.whisper("Noroi", wrong_line)
		return
	_solve("Mühür ruhumu tanıdı ve çözüldü.")


func _solve(line: String) -> void:
	_solving = true
	PuzzleManager.mark_solved(puzzle_id)
	MobileInputManager.vibrate(35)
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"seal_open")
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.3)
	DialogueManager.whisper("Noroi", line)
	SaveManager.save_game()
	_open(true)


func receive_sword_hit(_from: Node, _dir: float, _combo: int) -> void:
	if PuzzleManager.is_solved(puzzle_id) or _hint_done:
		return
	_hint_done = true
	if bool(GameState.player_progress_knowledge.get("ability_soul_slash", false)):
		DialogueManager.whisper("Noroi", "Kılıç taşı keser ama bu mühür ruh istiyor.")
		_toast("Ruh mühürleri Ruh Kesimi ile açılır: %s" % MobileInputManager.control_name(&"skill"))
	elif refusal_line != "":
		DialogueManager.whisper("Noroi", refusal_line)
	else:
		DialogueManager.whisper("Noroi", "Kılıç işe yaramıyor, mühür ruh istiyor. O gücü henüz tanımıyorum.")


func set_trial_ghost(on: bool) -> void:
	if not PuzzleManager.is_solved(puzzle_id) or _vis == null:
		return
	if on:
		_open_gen += 1
		_clear_fx()
		if _sigil != null:
			_sigil.frame = 0
			_sigil.visible = true
		if _vines != null:
			_vines.visible = true
	_vis.visible = on
	_vis.modulate = Color(0.85, 0.55, 1.0, 0.55) if on else Color(1.0, 1.0, 1.0, 0.0)


func _open(animate: bool) -> void:
	RoomManager.set_room_layer(self, 0)
	_shape.set_deferred("disabled", true)
	_open_gen += 1
	var gen := _open_gen
	if animate and is_inside_tree():
		_play_break_fx(gen)
	else:
		_clear_fx()
		_vis.visible = false


func _play_break_fx(gen: int) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_sfx"):
		am.play_sfx(&"wall_crack", -2.0)
	var dm := get_node_or_null("/root/DeathManager")
	if dm != null and dm.has_method("hold_time_scale"):
		dm.hold_time_scale(0.05, 0.05)
	_vis.visible = true
	if _sigil != null:
		_sigil.visible = true
		_sigil.frame = 1
	await get_tree().create_timer(0.05, true, false, true).timeout
	if gen != _open_gen or not is_inside_tree():
		return
	if _sigil != null:
		_sigil.frame = 2
	_spawn_pixel_burst(10, Color("#7E2D3A"), Color("#AB98A9"), Vector2(0, 280), 85.0, 150.0, 0.45, 3.0)
	await get_tree().create_timer(0.10).timeout
	if gen != _open_gen or not is_inside_tree():
		return
	if _sigil != null:
		_sigil.frame = 3
	if _vines != null:
		_vines.visible = false
	await get_tree().create_timer(0.10).timeout
	if gen != _open_gen or not is_inside_tree():
		return
	if _sigil != null:
		_sigil.visible = false
	_vis.visible = false
	_spawn_pixel_burst(6, Color("#AB98A9"), Color("#E1D3D1"), Vector2(0, -35), 18.0, 42.0, 0.35, 2.0)
	await get_tree().create_timer(0.45).timeout
	if gen == _open_gen:
		_clear_fx()


func _spawn_pixel_burst(count: int, col_a: Color, col_b: Color, grav: Vector2, vel_min: float, vel_max: float, life: float, px_size: float) -> void:
	var p := CPUParticles2D.new()
	p.position = Vector2(0, -height * 0.55)
	p.z_index = 6
	p.one_shot = true
	p.explosiveness = 1.0
	p.emitting = true
	p.amount = count
	p.lifetime = life
	p.spread = 180.0
	p.direction = Vector2(0, -1)
	p.gravity = grav
	p.initial_velocity_min = vel_min
	p.initial_velocity_max = vel_max
	p.scale_amount_min = px_size
	p.scale_amount_max = px_size
	var grad := Gradient.new()
	grad.set_color(0, col_a)
	grad.set_color(1, col_b)
	p.color_initial_ramp = grad
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(p)
	_fx_nodes.append(p)


func _clear_fx() -> void:
	for n in _fx_nodes:
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			n.queue_free()
	_fx_nodes.clear()


func _toast(text: String) -> void:
	var hud := get_tree().get_first_node_in_group(&"hud")
	if hud != null and hud.has_method("queue_toast"):
		hud.queue_toast(text)
