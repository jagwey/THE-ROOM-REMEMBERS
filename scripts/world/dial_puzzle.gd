extends Node2D
## Kadran bulmacası — her hedef için etkileşimli bir kadran (1..12). Etkileşim değeri 1→12→1 döndürür.
## Hepsi hedef değerde → puzzle_id (+ also_solve) çözülür. Çözülmüş odada kadranlar hedefte kilitlidir.

@export var puzzle_id: StringName = &"dial_puzzle"
@export var targets: PackedInt32Array = PackedInt32Array([3, 9, 6])
@export var labels: PackedStringArray = PackedStringArray()
@export var spacing: float = 200.0
@export var also_solve: PackedStringArray = PackedStringArray()
@export var solved_line: String = "Kadranlar yerine oturdu."

var _values: PackedInt32Array = PackedInt32Array()
var _dials: Array = []
var _value_labels: Array = []
var _solved: bool = false
## Yankı Sınavı: çözülmüş odada tek kadran geçici olarak döner; çözüme/kayda dokunmaz.
var _trial_index: int = -1


class Dial extends Area2D:
	const TURN_LOCK_MS := 80
	var owner_puzzle: Node
	var index: int = 0
	var stand: Sprite2D
	var _last_turn_ms: int = -1000

	func draw_hand() -> void:
		var hour: int = owner_puzzle.values()[index]
		var direction := Vector2.UP.rotated(TAU * hour / 12.0)
		## Kadranın merkezi dokuda (25,25); akrep tam piksel adımlarıyla ilerler.
		var center := Vector2(0, -6)
		## 12 saat çentiği (3/6/9/12 daha belirgin): okunabilirlik artar.
		for h in 12:
			var tick_dir := Vector2.UP.rotated(TAU * float(h) / 12.0)
			var major := (h % 3) == 0
			var tick_pos := center + (tick_dir * 13.0).round()
			var tick_sz := Vector2(2, 2) if major else Vector2(1, 1)
			var tick_col := Color(Palette.IVORY, 0.72) if major else Color(Palette.PALE_LILAC, 0.42)
			stand.draw_rect(Rect2(tick_pos - tick_sz * 0.5, tick_sz), tick_col)
		var aligned: bool = owner_puzzle != null and owner_puzzle.has_method("is_dial_aligned") and bool(owner_puzzle.call("is_dial_aligned", index))
		var hand_col := Palette.SOLVED_GREEN if aligned else Palette.ATTENTION
		for step in range(1, 12):
			var pixel := center + (direction * step).round()
			stand.draw_rect(Rect2(pixel, Vector2(2, 2)), hand_col)
		stand.draw_rect(Rect2(center - Vector2.ONE, Vector2(3, 3)), Palette.IVORY)

	func get_interact_cooldown_ms() -> int:
		return TURN_LOCK_MS

	func get_glow_kind() -> StringName:
		return &"normal"

	func get_interact_label() -> String:
		if owner_puzzle and owner_puzzle.has_method("get_dial_label"):
			return String(owner_puzzle.call("get_dial_label", index))
		return "Kadran"

	func on_interact(_by: Node) -> void:
		var now := Time.get_ticks_msec()
		if now - _last_turn_ms < TURN_LOCK_MS:
			return
		_last_turn_ms = now
		var step := -1 if (Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("ui_down")) else 1
		owner_puzzle.call("turn", index, step)


func _ready() -> void:
	if not RoomManager.room_changed.is_connected(_on_room_changed):
		RoomManager.room_changed.connect(_on_room_changed)
	_values.resize(targets.size())
	_values.fill(12)
	var half := float(targets.size() - 1) * 0.5
	for i in targets.size():
		var d := Dial.new()
		d.owner_puzzle = self
		d.set_meta(&"hide_interact_name", true)
		d.index = i
		d.name = "Dial%d" % i
		d.collision_layer = 8
		d.collision_mask = 0
		d.monitoring = false
		d.monitorable = true
		d.position = Vector2((float(i) - half) * spacing, 0)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(64, 64)
		cs.shape = rect
		d.add_child(cs)
		d.stand = Sprite2D.new()
		d.stand.texture = preload("res://assets/props/clock_dial_stand.png")
		d.stand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		d.stand.position.y = -23
		d.stand.draw.connect(d.draw_hand)
		d.add_child(d.stand)
		var lbl := Label.new()
		lbl.name = "DialValue"
		lbl.z_index = 5 ## oyuncu kadranın önünde dururken saat okunur kalsın
		lbl.position = Vector2(-60, -69)
		lbl.size = Vector2(120, 22)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		UiTheme.apply_outlined(lbl, UiTheme.HINT, false, Palette.IVORY)
		UiTheme.track_world(lbl, UiTheme.HINT)
		var scrim := StyleBoxFlat.new()
		scrim.bg_color = Color("#19141F", 0.82)
		scrim.border_width_left = 1
		scrim.border_width_top = 1
		scrim.border_width_right = 1
		scrim.border_width_bottom = 1
		scrim.border_color = Color(Palette.ROSE_BRONZE, 0.72)
		scrim.content_margin_left = 4.0
		scrim.content_margin_right = 4.0
		scrim.content_margin_top = 1.0
		scrim.content_margin_bottom = 1.0
		scrim.anti_aliasing = false
		lbl.add_theme_stylebox_override("normal", scrim)
		d.add_child(lbl)
		add_child(d)
		_dials.append(d)
		_value_labels.append(lbl)
	sync_from_state()


func _exit_tree() -> void:
	if is_instance_valid(RoomManager) and RoomManager.room_changed.is_connected(_on_room_changed):
		RoomManager.room_changed.disconnect(_on_room_changed)


func _on_room_changed(_from: StringName, _to: StringName) -> void:
	_heal_also_solve()


func sync_from_state() -> void:
	var solved := PuzzleManager.is_solved(puzzle_id)
	if SaveManager.applying_save or solved != _solved:
		_trial_index = -1
		_values.fill(12)
	_solved = solved
	_heal_also_solve()
	for i in _dials.size():
		if _solved and i != _trial_index:
			_values[i] = targets[i]
		_refresh(i)


## Eski kayıt onarımı: kadranlar çözülmüş ama bağlı kapı bulmacası işaretsiz kalmışsa tamamla.
func _heal_also_solve() -> void:
	if not PuzzleManager.is_solved(puzzle_id):
		return
	for id in also_solve:
		var sid := StringName(id)
		if PuzzleManager.is_solved(sid):
			continue
		if SaveManager.applying_save:
			var pz: Variant = GameState.world_memory_state.get("puzzles", {})
			if pz is Dictionary:
				(pz as Dictionary)[String(sid)] = true
			PuzzleManager.solved[String(sid)] = true
		else:
			PuzzleManager.mark_solved(sid)


func values() -> PackedInt32Array:
	return _values


func begin_trial(index: int) -> void:
	if index < 0 or index >= _values.size():
		return
	_trial_index = index
	_values[index] = 12
	_refresh(index)


func end_trial() -> void:
	if _trial_index < 0:
		return
	var i := _trial_index
	_trial_index = -1
	if i < _values.size() and i < targets.size():
		_solved = _solved or PuzzleManager.is_solved(puzzle_id)
		_values[i] = targets[i] if _solved else 12
		_refresh(i)


func is_dial_aligned(index: int) -> bool:
	if _trial_index >= 0 or index < 0 or index >= _values.size() or index >= targets.size():
		return false
	if _solved:
		return true
	return _values[index] == targets[index]


func _step_value(cur: int, step: int) -> int:
	if step < 0:
		return 12 if cur <= 1 else cur - 1
	return 1 if cur >= 12 else cur + 1


func _pulse_dial(index: int) -> void:
	if index < 0 or index >= _dials.size():
		return
	var d := _dials[index] as Dial
	if d and d.stand:
		var tw := d.create_tween()
		tw.tween_property(d.stand, "scale", Vector2(1.09, 0.94), 0.05).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(d.stand, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func turn(index: int, step: int = 1) -> void:
	if index < 0 or index >= _values.size():
		return
	if _trial_index >= 0:
		if index != _trial_index:
			return
		_values[index] = _step_value(_values[index], step)
		_refresh(index)
		_pulse_dial(index)
		var tam := get_node_or_null("/root/AudioManager")
		if tam:
			tam.play_sfx(&"plate_press")
		return
	if _solved:
		return
	_values[index] = _step_value(_values[index], step)
	_refresh(index)
	_pulse_dial(index)
	var am := get_node_or_null("/root/AudioManager")
	if am:
		var pitch := 1.16 if is_dial_aligned(index) else (0.92 if step < 0 else 1.0)
		am.play_sfx(&"clock_tick", -4.0, pitch)
	for i in targets.size():
		if _values[i] != targets[i]:
			if _values[index] == 12:
				PuzzleManager.register_fail(&"library_clockroom" if puzzle_id == &"library_clock_dials" else puzzle_id)
			return
	_solve()


func _solve() -> void:
	_solved = true
	PuzzleManager.mark_solved(puzzle_id)
	for id in also_solve:
		PuzzleManager.mark_solved(StringName(id))
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"seal_open")
	SaveManager.save_game()
	if solved_line != "":
		DialogueManager.say("Noroi", solved_line)
	for i in _dials.size():
		_refresh(i)


func get_dial_label(index: int) -> String:
	var val: int = _values[index] if index >= 0 and index < _values.size() else 12
	if index >= 0 and index < labels.size() and labels[index] != "":
		return "%s (%d)" % [labels[index], val]
	return "Kadran %d (%d)" % [index + 1, val]


func _refresh(i: int) -> void:
	if i >= _value_labels.size():
		return
	var prefix := ""
	if i < labels.size() and labels[i] != "":
		prefix = labels[i] + " · "
	var aligned := is_dial_aligned(i)
	(_dials[i] as Dial).stand.queue_redraw()
	var lbl := _value_labels[i] as Label
	lbl.text = "%s%d%s" % [prefix, _values[i], " ✓" if aligned and _trial_index < 0 else ""]
	if _trial_index == i:
		(_dials[i] as Node2D).modulate = Palette.ATTENTION
		lbl.add_theme_color_override("font_color", Palette.ATTENTION)
	elif _solved:
		(_dials[i] as Node2D).modulate = Palette.SOLVED_GREEN
		lbl.add_theme_color_override("font_color", Palette.SOLVED_GREEN)
	elif aligned:
		(_dials[i] as Node2D).modulate = Color(1.06, 1.04, 0.98, 1.0)
		lbl.add_theme_color_override("font_color", Palette.ATTENTION)
	else:
		(_dials[i] as Node2D).modulate = Color(1, 1, 1, 1)
		lbl.add_theme_color_override("font_color", Palette.IVORY)
