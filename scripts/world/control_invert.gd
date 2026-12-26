extends Area2D
## Ters kontrol bölgesi: oyuncunun yatay girdisi tersine döner (player.invert_x).
## room_wide (varsayılan): etki odanın TAMAMINDA, girişten çıkışa kesintisizdir; zıplama, ölüm/yeniden
## doğuş ve açılan sayfalar bozmaz, odadan çıkınca kesin biter. Kapalıysa yalnız `size` alanında geçerlidir.

const CORNER := Vector2i(112, 100)
## Köşeden dışa doğru küçülen kırıklar (sol üst köşe; diğerleri aynalanır).
const CORNER_SHARDS := [
	[Vector2(0, 0), Vector2(44, 0), Vector2(0, 34)],
	[Vector2(46, 0), Vector2(78, 0), Vector2(37, 17)],
	[Vector2(0, 37), Vector2(0, 68), Vector2(16, 26)],
	[Vector2(81, 0), Vector2(111, 0), Vector2(86, 8)],
	[Vector2(0, 71), Vector2(0, 99), Vector2(8, 66)],
	[Vector2(24, 22), Vector2(33, 16), Vector2(30, 31)],
	[Vector2(13, 44), Vector2(20, 36), Vector2(15, 57)],
]
## Koyu kenar, iki cam yüzü, parlama.
const GLASS_TONES: Array[Color] = [Color("221b27"), Color("4a5468"), Color("5f6c84"), Color("9eb0c9")]
const LINE_DELAY := 0.5
## Uzun giriş satırı kayıt başına bir kez; sonraki her girişte terslik bu kısa satırla belli olur.
const REENTRY_LINE := "Yine ters."

@export var size: Vector2 = Vector2(400, 200)
@export var room_wide: bool = true
@export var enter_line: String = ""
@export var exit_line: String = ""
@export var tint_color: Color = Color(0.55, 0.7, 1.0, 0.10)

var _inside: bool = false
var _spoke: bool = false  ## bu girişte giriş satırı söylendi mi
var _line_wait: float = 0.0
var _tint: ColorRect = null
var _frame: CanvasLayer = null
static var _corner: ImageTexture = null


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


## Oda geneli işaret: ekranın dört köşesinde opak ayna kırıkları (HUD'un altında, ortası boş).
func _build_mirror_frame() -> void:
	_frame = CanvasLayer.new()
	_frame.name = "MirrorFrame"
	_frame.layer = 4
	_frame.visible = false
	add_child(_frame)
	if _corner == null:
		_corner = ImageTexture.create_from_image(_corner_image())
	for right in 2:
		for bottom in 2:
			var r := TextureRect.new()
			r.name = "Corner%d%d" % [right, bottom]
			r.texture = _corner
			r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			r.flip_h = right == 1
			r.flip_v = bottom == 1
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_frame.add_child(r)
			r.anchor_left = right
			r.anchor_right = right
			r.anchor_top = bottom
			r.anchor_bottom = bottom
			r.offset_left = -CORNER.x * right
			r.offset_right = CORNER.x * (1 - right)
			r.offset_top = -CORNER.y * bottom
			r.offset_bottom = CORNER.y * (1 - bottom)


## Sol üst köşe: her üçgen bir cam parçası; koyu kenar, düz yüz, tek eğik parlama.
static func _corner_image() -> Image:
	var img := Image.create(CORNER.x, CORNER.y, false, Image.FORMAT_RGBA8)
	for i in CORNER_SHARDS.size():
		var t: Array = CORNER_SHARDS[i]
		var a: Vector2 = t[0]
		var b: Vector2 = t[1]
		var c: Vector2 = t[2]
		var turn := signf((b - a).cross(c - a))
		for y in CORNER.y:
			for x in CORNER.x:
				var p := Vector2(x + 0.5, y + 0.5)
				var inner := INF
				for e in [[a, b], [b, c], [c, a]]:
					var d: Vector2 = (e[1] - e[0]).normalized()
					inner = minf(inner, d.cross(p - e[0]) * turn)
				if inner < 0.0:
					continue
				var col: Color = GLASS_TONES[i % 2 + 1]
				if inner < 1.3 and x > 0 and y > 0:
					col = GLASS_TONES[0]
				elif posmod(x + y + i * 7, 23) < 3:
					col = GLASS_TONES[3]
				img.set_pixel(x, y, col)
	return img


func _exit_tree() -> void:
	if _inside:
		var p := _player()
		if p:
			p.set("invert_x", false)
