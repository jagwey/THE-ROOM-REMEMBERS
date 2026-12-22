extends Area2D
## Ters kontrol bölgesi: oyuncunun yatay girdisi tersine döner (player.invert_x).
## room_wide (varsayılan): etki odanın TAMAMINDA, girişten çıkışa kesintisizdir; zıplama, ölüm/yeniden
## doğuş ve açılan sayfalar bozmaz, odadan çıkınca kesin biter. Kapalıysa yalnız `size` alanında geçerlidir.

const EDGE_SIDE := 74.0
const EDGE_TOP := 40.0
const LINE_DELAY := 0.5
## Uzun giriş satırı kayıt başına bir kez; sonraki her girişte terslik bu kısa satırla belli olur.
const REENTRY_LINE := "Yine ters."

@export var size: Vector2 = Vector2(400, 200)
@export var room_wide: bool = true
@export var enter_line: String = ""
@export var exit_line: String = ""
@export var tint_color: Color = Color(0.55, 0.7, 1.0, 0.10)
@export var frame_color: Color = Color(0.62, 0.76, 1.0, 0.34)

var _inside: bool = false
var _spoke: bool = false  ## bu girişte giriş satırı söylendi mi
var _line_wait: float = 0.0
var _tint: ColorRect = null
var _frame: CanvasLayer = null


func _ready() -> void:
	add_to_group("control_invert")
	collision_layer = 0
	monitorable = false
	if get_node_or_null("CollisionShape2D") == null:
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = size
		cs.shape = rect
		add_child(cs)
	_build_reflection_tint()
	if room_wide:
		collision_mask = 0
		monitoring = false
		## Oyuncunun fizik adımından önce çalış: respawn_at() bayrağı silse de tek kare düz girdi olmaz.
		process_physics_priority = -100
		_build_mirror_frame()
		RoomManager.room_changed.connect(_on_room_changed)
	else:
		set_physics_process(false)
		collision_mask = 2
		monitoring = true
		body_entered.connect(_on_enter)
		body_exited.connect(_on_exit)


func _player() -> Node:
	return get_tree().get_first_node_in_group("player")


func _room_id() -> StringName:
	var n: Node = get_parent()
	while n != null:
		if "room_id" in n:
			return StringName(String(n.get("room_id")))
		n = n.get_parent()
	return &""


## Oda etkinken bayrağı her fizik adımında doğrula (tek doğru kaynak: etkin oda).
func _physics_process(delta: float) -> void:
	if RoomManager.get_active_room_id() != _room_id():
		return
	var p := _player()
	if p == null:
		return
	p.set("invert_x", true)
	if not _inside:
		_inside = true
		_spoke = false
		_line_wait = LINE_DELAY
		_frame.visible = true
		AudioManager.play_sfx(&"curse_whisper")
	if _spoke or enter_line == "":
		return
	if DialogueManager.is_open or UiGate.blocks_gameplay_input() or DeathManager.is_dying:
		return
	_line_wait -= delta
	if _line_wait <= 0.0:
		_say_enter()


func _flag(kind: String) -> String:
	return "invert_%s_%s" % [kind, String(_room_id())]


func _say_enter() -> void:
	_spoke = true
	var key := _flag("spoke")
	var known := bool(GameState.player_progress_knowledge.get(key, false))
	GameState.player_progress_knowledge[key] = true
	DialogueManager.say("Noroi", REENTRY_LINE if known else enter_line)


## Çıkış satırı kayıt başına bir kez, yalnız bu girişte giriş satırı duyulduysa.
func _say_exit() -> void:
	var key := _flag("exit")
	if exit_line == "" or not _spoke or bool(GameState.player_progress_knowledge.get(key, false)):
		return
	GameState.player_progress_knowledge[key] = true
	DialogueManager.say("Noroi", exit_line)


## Oda değişince (bu oda artık işlenmiyor olsa da) etki ve işaret kesin kapanır.
func _on_room_changed(_from: StringName, to: StringName) -> void:
	if to == _room_id() or not _inside:
		return
	_inside = false
	_frame.visible = false
	var p := _player()
	if p:
		p.set("invert_x", false)
	if not DeathManager.is_dying and not DialogueManager.is_open:
		_say_exit()


func _on_enter(b: Node) -> void:
	if not b.is_in_group("player") or not is_visible_in_tree():
		return
	if b is Node2D and absf((b as Node2D).global_position.x - global_position.x) > size.x * 0.5 + 24.0:
		return
	_inside = true
	_spoke = false
	b.set("invert_x", true)
	if enter_line != "":
		_say_enter()


func _on_exit(b: Node) -> void:
	if not b.is_in_group("player"):
		return
	_inside = false
	b.set("invert_x", false)
	_say_exit()


## Yansıma görseli: bölge zemini soluk mavi tonlu, hafifçe nefes alan bir şerit.
func _build_reflection_tint() -> void:
	_tint = ColorRect.new()
	_tint.color = tint_color
	_tint.size = Vector2(size.x, 36)
	_tint.position = Vector2(-size.x * 0.5, size.y * 0.5 - 20)
	_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tint.z_index = -1
	add_child(_tint)
	var tw := create_tween().set_loops()
	tw.tween_property(_tint, "modulate:a", 0.45, 1.4)
	tw.tween_property(_tint, "modulate:a", 1.0, 1.4)


## Oda geneli işaret: ekran kenarlarında ayna camı gibi soğuk, sakin bir parıltı (HUD'un altında).
func _build_mirror_frame() -> void:
	_frame = CanvasLayer.new()
	_frame.name = "MirrorFrame"
	_frame.layer = 4
	_frame.visible = false
	add_child(_frame)
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(holder)
	## [çapalar (sol, üst, sağ, alt), kenar payları, dolgu başlangıcı, dolgu bitişi]
	for e in [
		[Vector4(0, 0, 0, 1), Vector4(0, 0, EDGE_SIDE, 0), Vector2(0, 0), Vector2(1, 0)],
		[Vector4(1, 0, 1, 1), Vector4(-EDGE_SIDE, 0, 0, 0), Vector2(1, 0), Vector2(0, 0)],
		[Vector4(0, 0, 1, 0), Vector4(0, 0, 0, EDGE_TOP), Vector2(0, 0), Vector2(0, 1)],
		[Vector4(0, 1, 1, 1), Vector4(0, -EDGE_TOP, 0, 0), Vector2(0, 1), Vector2(0, 0)],
	]:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.06, 0.09, 1.0])
		var clear := frame_color
		clear.a = 0.0
		var soft := frame_color
		soft.a *= 0.62
		g.colors = PackedColorArray([frame_color, frame_color, soft, clear])
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.width = 64
		tex.height = 64
		tex.fill_from = e[2]
		tex.fill_to = e[3]
		var r := TextureRect.new()
		r.texture = tex
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_SCALE
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(r)
		for side in 4:
			r.set_anchor(side, e[0][side], true)
			r.set_offset(side, e[1][side])
	var tw := holder.create_tween().set_loops()
	tw.tween_property(holder, "modulate:a", 0.7, 2.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(holder, "modulate:a", 1.0, 2.2).set_trans(Tween.TRANS_SINE)


func _exit_tree() -> void:
	if _inside:
		var p := _player()
		if p:
			p.set("invert_x", false)
