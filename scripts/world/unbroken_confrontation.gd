extends Node2D
## Kırılmayan Ayna: görünür yansıma sunaktan yankı plakasına yürür; Noroi'nin yankısı
## plakaya bastığında `mirrors_unbroken_mimic` çözülür ve Shilda yüzleşmesi açılır.

const SHADE := preload("res://scripts/world/trace_shade.gd")
const MirrorGlass := preload("res://scripts/world/mirror_glass.gd")
const START := Vector2(260, 288)
const PATH := [Vector2(345, 288), Vector2(430, 288)]
const MIMIC_ID := &"mirrors_unbroken_mimic"

const MIRROR_TINT := Color("#9EB0C9")

var _shade: Node2D = null
var _dissolving_shade: Node2D = null
var _guide_line: Line2D = null


func _ready() -> void:
	add_to_group("unbroken_reflection")
	if not PuzzleManager.puzzle_solved.is_connected(_on_solved):
		PuzzleManager.puzzle_solved.connect(_on_solved)
	_build_guide()
	MirrorGlass.attach.call_deferred(owner) ## Oda built_room değil; cam düğümünü burası ekler.
	sync_from_state()


func _exit_tree() -> void:
	if is_instance_valid(PuzzleManager) and PuzzleManager.puzzle_solved.is_connected(_on_solved):
		PuzzleManager.puzzle_solved.disconnect(_on_solved)


func _build_guide() -> void:
	_guide_line = Line2D.new()
	_guide_line.name = "EchoGuideLine"
	_guide_line.width = 2.0
	_guide_line.default_color = Color(0.75, 0.86, 1.0, 0.45)
	_guide_line.points = PackedVector2Array([Vector2(260, 294), Vector2(430, 294)])
	_guide_line.z_index = 2
	add_child(_guide_line)


func sync_from_state() -> void:
	var solved := PuzzleManager.is_solved(MIMIC_ID) or PuzzleManager.is_solved(&"mirrors_unbroken")
	if _guide_line != null:
		_guide_line.visible = not solved
	if is_instance_valid(_dissolving_shade) and (solved or SaveManager.applying_save):
		if _dissolving_shade.get_parent() == self:
			remove_child(_dissolving_shade)
		_dissolving_shade.queue_free()
		_dissolving_shade = null
	if is_instance_valid(_shade) and (solved or SaveManager.applying_save):
		remove_child(_shade)
		_shade.queue_free()
		_shade = null
	if not solved and not is_instance_valid(_shade):
		_spawn()


func _on_solved(id: StringName) -> void:
	if id != MIMIC_ID and id != &"mirrors_unbroken":
		return
	if id == MIMIC_ID and is_instance_valid(_shade) and not SaveManager.applying_save:
		var dying := _shade
		_shade = null
		_dissolving_shade = dying
		dying.call("play_dissolve", func() -> void:
			if _dissolving_shade == dying:
				_dissolving_shade = null
			if is_instance_valid(dying):
				dying.queue_free()
		)
		if _guide_line != null:
			_guide_line.visible = false
	else:
		sync_from_state()
	if id == MIMIC_ID and not PuzzleManager.is_solved(&"mirrors_unbroken") \
			and RoomManager.get_active_room_id() == &"mirrors_unbroken":
		var am := get_node_or_null("/root/AudioManager")
		if am and am.has_method("play_sfx"):
			am.play_sfx(&"seal_open")
		var hud := get_tree().get_first_node_in_group("hud")
		if hud and hud.has_method("queue_toast"):
			hud.call("queue_toast", "Yankı plakayı tuttu. Kırılmayan Ayna'da Shilda ile yüzleş.", 3.5)


func _spawn() -> void:
	var s := Node2D.new()
	s.set_script(SHADE)
	s.name = "Reflection"
	s.set("shade_id", &"mirrors_unbroken_reflection")
	s.set("fake", false)
	s.set("waypoints", PackedVector2Array(PATH))
	s.call("setup_guide_sprite", MIRROR_TINT)
	s.z_index = 3
	add_child(s)
	s.global_position = START
	_shade = s
	s.call("start")
