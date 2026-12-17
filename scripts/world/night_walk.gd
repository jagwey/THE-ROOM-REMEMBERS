extends Node2D
## 1927 Gecesi: sessiz yürüyüş. Bir iz gölgesi sahne boyunca yürür; Noroi onu sonuna dek izlerse
## `mirrors_1927_walk` çözülür ve oda gecenin tanığını/tarih tuğlasını açar. Diyalog yok.

const SHADE := preload("res://scripts/world/trace_shade.gd")
const START := Vector2(120, 288)
const PATH := [Vector2(260, 288), Vector2(430, 250), Vector2(600, 288), Vector2(760, 288)]
const SHADE_ID := &"mirrors_1927_night"
const WALK_ID := &"mirrors_1927_walk"
const SHADE_WAIT_RADIUS := 180.0
const SHADE_SPEED := 82.0
const STALL_ADVANCE_SEC := 1.6

var _shade: Node2D = null
var _last_shade_pos := Vector2.ZERO
var _stall_time := 0.0


func _ready() -> void:
	add_to_group("night_walk")
	sync_from_state()


func sync_from_state() -> void:
	var solved := PuzzleManager.is_solved(WALK_ID) or PuzzleManager.is_solved(&"mirrors_1927")
	if is_instance_valid(_shade) and (solved or SaveManager.applying_save):
		remove_child(_shade)
		_shade.queue_free()
		_shade = null
	if not solved and not is_instance_valid(_shade):
		_spawn()


func _spawn() -> void:
	var s := Node2D.new()
	s.set_script(SHADE)
	s.name = "NightShade"
	s.set("shade_id", SHADE_ID)
	s.set("fake", false)
	s.set("wait_radius", SHADE_WAIT_RADIUS)
	s.set("speed", SHADE_SPEED)
	s.set("waypoints", PackedVector2Array(PATH))
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/props/memory_echo.png")
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(0.6, 0.6)
	spr.modulate = Color(0.85, 0.8, 1.0, 0.55)
	s.add_child(spr)
	s.z_index = 3
	s.connect("reached", _on_reached)
	add_child(s)
	s.global_position = START
	_shade = s
	_last_shade_pos = START
	_stall_time = 0.0
	s.call("start")


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_shade) or not bool(_shade.get("_running")) or bool(_shade.get("_done")):
		_stall_time = 0.0
		return
	if UiGate.pauses_world_threats() or RoomManager.get_active_room_id() != &"mirrors_1927":
		return
	if _shade.global_position.distance_to(_last_shade_pos) > 0.5:
		_last_shade_pos = _shade.global_position
		_stall_time = 0.0
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var idx := int(_shade.get("_idx"))
	var dx := absf(player.global_position.x - _shade.global_position.x)
	if idx < PATH.size() - 1:
		_stall_time += delta
		## Yatayda yaklaşınca (yüksek nokta y=250 dahil) veya kısa bekleme sonrası akıcı devam et.
		if dx <= 200.0 or _stall_time >= STALL_ADVANCE_SEC:
			_shade.set("_idx", idx + 1)
			_stall_time = 0.0
	else:
		## Son noktada oyuncu yeterince yaklaştığında veya hizaya geldiğinde yürüyüşü tamamla.
		if dx <= 190.0 or player.global_position.x >= 600.0:
			_shade.call("_finish")


func _on_reached(id: StringName) -> void:
	if id != SHADE_ID:
		return
	PuzzleManager.mark_solved(WALK_ID)
	SaveManager.request_resume_save()
	if is_instance_valid(_shade):
		var tw := _shade.create_tween()
		tw.tween_property(_shade, "modulate:a", 0.0, 1.2)
		tw.tween_callback(_shade.queue_free)
