extends Node2D
## Su seviyesi bulmaca parçası (0..3). Seviye 0 yalnız tahliye açıkken (drain_open) izinli.
## Raft (AnimatableBody2D) level_y[level]'e tween'lenir; durum world flag "<puzzle_key>_level".

signal level_changed(level: int)

@export var level_y: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
@export var start_level: int = 1
@export var puzzle_key: StringName = &""
## Doluysa: bu bulmaca çözülene dek odaya girişte ve yeniden doğuşta seviye start_level'a döner
## (vanalar sal üstünde; yüksek seviyede yere basan oyuncu vanaya yetişemez).
@export var reset_until_solved: StringName = &""
## true ise reset_until_solved çözüldükten sonra sal start_level'a (zemin köprüsü) iner ve orada kalır:
## oyuncu kapıdan geçtikten sonra boşluğu geri yürüyerek aşabilir (dönüş yolu kilitlenmez).
@export var settle_after_solved: bool = false

var level: int = 1
var drain_open: bool = false
var _raft: AnimatableBody2D
var _tween: Tween


func _flag() -> StringName:
	return StringName(String(puzzle_key) + "_level")


func _ready() -> void:
	_raft = get_node_or_null("Raft") as AnimatableBody2D
	if _raft == null:
		_raft = AnimatableBody2D.new()
		_raft.name = "Raft"
		add_child(_raft)
	_raft.sync_to_physics = true
	if level_y.size() < 4:
		push_warning("water_level '%s': level_y has %d entries (need 4)" % [puzzle_key, level_y.size()])
	sync_from_state()
	if reset_until_solved != &"":
		RoomManager.room_changed.connect(_on_room_changed)
		DeathManager.rebirth_completed.connect(_reset_if_needed)
		## Kayıttan doğrudan bu odaya devam (apply_initial_room room_changed yaymaz): oda görünür olunca da sıfırla.
		visibility_changed.connect(_reset_if_needed)
		_reset_if_needed()
		if settle_after_solved:
			PuzzleManager.puzzle_solved.connect(_on_puzzle_solved)


func sync_from_state() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	var old_level := level
	level = clampi(int(GameState.get_world_flag(_flag(), start_level)), 0 if drain_open else 1, 3)
	if not level_y.is_empty():
		_raft.position.y = level_y[mini(level, level_y.size() - 1)]
	if old_level != level:
		level_changed.emit(level)


func _on_puzzle_solved(id: StringName) -> void:
	if id != reset_until_solved or level == start_level:
		return
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree() and PuzzleManager.is_solved(id) and level != start_level:
		_set_level(start_level)


func _on_room_changed(_from: StringName, _to: StringName) -> void:
	_reset_if_needed()


func _reset_if_needed() -> void:
	if reset_until_solved == &"":
		return
	if PuzzleManager.is_solved(reset_until_solved) and not settle_after_solved:
		return
	if not is_visible_in_tree():
		return
	reset_to_start()


## Seviyeyi start_level'a anında döndür (tween yok).
func reset_to_start() -> void:
	if level == start_level:
		return
	level = clampi(start_level, 1, 3)
	GameState.set_world_flag(_flag(), level)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if _raft != null and not level_y.is_empty():
		_raft.position.y = level_y[mini(level, level_y.size() - 1)]
	level_changed.emit(level)


func step(delta: int) -> void:
	_set_level(level + delta)


func set_drain(open: bool) -> void:
	drain_open = open
	if not open and level == 0:
		_set_level(1)


func _set_level(target: int) -> void:
	var lo := 0 if drain_open else 1
	var new_level := clampi(target, lo, 3)
	if new_level == level:
		return
	level = new_level
	GameState.set_world_flag(_flag(), level)
	if _raft != null and not level_y.is_empty():
		if _tween != null and _tween.is_valid():
			_tween.kill()
		_tween = create_tween()
		_tween.tween_property(_raft, "position:y", level_y[mini(level, level_y.size() - 1)], 0.5)
	level_changed.emit(level)
