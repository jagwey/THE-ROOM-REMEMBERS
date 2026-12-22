extends Node2D
## Çekirdek savunması — 1 kısa, yoğun final dalgası kristale yürür; kristalin canı biterse dalga sıfırlanır.
## Dalga bitince ruhlar kristale toplanır, kristal son dokunuşa hazır olur; BÖLÜM I SONU'nu oyuncu başlatır.
## Oyuncu ölmez, ceset oluşmaz. Odadan çıkınca aktif dalga iptal edilir.

signal wave_started(i: int)
signal defended

const SHADE_SCENE := "res://scenes/world/memory_shade_walking.tscn"

@export var puzzle_id: StringName = &"core_defense"
@export var waves: PackedInt32Array = PackedInt32Array([4])
@export var spawn_points: PackedVector2Array = PackedVector2Array([Vector2(120, 288), Vector2(840, 288)])
@export var crystal_hp: int = 3
@export var finish_line: String = "Ruhlar arındı. Kristale son kez dokun; mühür kırılsın."
@export var fail_line: String = "Kristal titriyor. Gölgeler yeniden geliyor."

var _active: bool = false
var _wave: int = 0
var _hp: int = 0
var _gen: int = 0
var _shades: Array = []
var _label: Label = null
var _collecting: bool = false
var _soul_spots: PackedVector2Array = PackedVector2Array()
var _motes: Array[Node2D] = []


func _ready() -> void:
	add_to_group("core_defense")
	if not RoomManager.room_changed.is_connected(_on_room_changed):
		RoomManager.room_changed.connect(_on_room_changed)
	if not CurseManager.possession_started.is_connected(_on_possession_started):
		CurseManager.possession_started.connect(_on_possession_started)
	_label = Label.new()
	_label.position = Vector2(360, 166)
	_label.size = Vector2(240, 22)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", UiTheme.HINT)
	_label.visible = false
	add_child(_label)


func _exit_tree() -> void:
	if is_instance_valid(RoomManager) and RoomManager.room_changed.is_connected(_on_room_changed):
		RoomManager.room_changed.disconnect(_on_room_changed)
	if is_instance_valid(CurseManager) and CurseManager.possession_started.is_connected(_on_possession_started):
		CurseManager.possession_started.disconnect(_on_possession_started)
	_active = false
	_gen += 1
	_cancel()


func is_active() -> bool:
	return _active


func wave_index() -> int:
	return _wave


func hp() -> int:
	return _hp


func shade_count() -> int:
	return _shades.size()


func crystal_x() -> float:
	var c := get_tree().get_first_node_in_group("core_crystal") as Node2D
	return c.global_position.x if c != null else 480.0


func start() -> void:
	if _active or PuzzleManager.is_solved(puzzle_id):
		return
	_active = true
	_hp = crystal_hp
	_wave = 0
	_gen += 1
	_soul_spots.clear()
	_begin_wave()


func _begin_wave() -> void:
	if not _active:
		return
	_update_label()
	wave_started.emit(_wave)
	var scn := load(SHADE_SCENE) as PackedScene
	if scn == null or _wave >= waves.size():
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var cx := crystal_x()
	var n: int = waves[_wave]
	for k in n:
		var sp: Vector2 = spawn_points[k % spawn_points.size()]
		# Oyuncunun üstüne doğma: yakınsa en uzaktaki noktayı seç.
		if player != null and absf(player.global_position.x - sp.x) < 80.0:
			for cand in spawn_points:
				if absf(player.global_position.x - cand.x) > absf(player.global_position.x - sp.x):
					sp = cand
		sp.x += signf(cx - sp.x) * 34.0 * float(k / maxi(spawn_points.size(), 1))
		var shade := scn.instantiate() as CharacterBody2D
		shade.set_meta("defense", self)
		shade.position = sp
		add_child(shade)
		shade.tree_exited.connect(_on_shade_gone.bind(shade))
		_shades.append(shade)
	_update_label()


## Gölge kristale değdi: can düşer, gölge söner.
func shade_reached(shade: Node) -> void:
	if not _active or not _shades.has(shade):
		return
	_forget(shade)
	if is_instance_valid(shade):
		shade.queue_free()
	if _hit_crystal():
		return  # kayip: dalgalar zaten sifirlandi
	if _active and _hp > 0 and _shades.is_empty():
		_wave_done()


## Test ve savunma içi: kristale doğrudan 1 hasar.
func hit_crystal() -> void:
	if _active:
		_hit_crystal()


## Dönüş: kristal çöktü ve dalgalar sıfırlandıysa true.
func _hit_crystal() -> bool:
	_hp = maxi(_hp - 1, 0)
	_update_label()
	var c := get_tree().get_first_node_in_group("core_crystal") as CanvasItem
	if c != null:
		c.modulate = Color(1.0, 0.45, 0.45)
		c.create_tween().tween_property(c, "modulate", Color.WHITE, 0.3)
	if _hp <= 0:
		_fail()
		return true
	return false


func _fail() -> void:
	_cancel()
	DialogueManager.say("", fail_line)
	_active = true
	_hp = crystal_hp
	_wave = 0
	_gen += 1
	_after(1.5 if OS.get_environment("TORIMON_TEST") != "1" else 0.0, _begin_wave, true)


func _after(sec: float, cb: Callable, wait_dialogue: bool = false) -> void:
	var g := _gen
	if sec <= 0.0:
		cb.call_deferred()
		return
	if not is_inside_tree():
		return
	_run_unpaused_delay(g, sec, cb, wait_dialogue)


func _run_unpaused_delay(g: int, sec: float, cb: Callable, wait_dialogue: bool) -> void:
	if wait_dialogue and DialogueManager.is_open:
		var ok: bool = await DialogueManager.dialogue_finished
		if g != _gen or not _active or not is_inside_tree():
			return
		if not ok or CurseManager.possessing:
			_cancel()
			return
	var left := sec
	while left > 0.0:
		if g != _gen or not _active or not is_inside_tree() or CurseManager.possessing:
			return
		await get_tree().process_frame
		if g != _gen or not _active or not is_inside_tree() or CurseManager.possessing:
			return
		if not UiGate.pauses_world_threats():
			left -= get_process_delta_time()
	if g == _gen and _active and is_inside_tree() and not CurseManager.possessing:
		cb.call()


func _note_soul(shade: Node) -> void:
	if is_instance_valid(shade) and shade is Node2D:
		_soul_spots.append((shade as Node2D).position + Vector2(0, -18))


func _forget(shade: Node) -> void:
	_note_soul(shade)
	_shades.erase(shade)
	if is_instance_valid(shade) and shade.tree_exited.is_connected(_on_shade_gone.bind(shade)):
		shade.tree_exited.disconnect(_on_shade_gone.bind(shade))


func _on_shade_gone(shade: Node) -> void:
	if not _active or not _shades.has(shade):
		return
	_note_soul(shade)
	_shades.erase(shade)
	_update_label()
	if _shades.is_empty() and _hp > 0:
		_wave_done()


func _wave_done() -> void:
	_wave += 1
	if _wave >= waves.size():
		_finish()
		return
	_gen += 1
	_after(1.2 if OS.get_environment("TORIMON_TEST") != "1" else 0.0, _begin_wave)


func _finish() -> void:
	_active = false
	if _label != null:
		_label.visible = false
	PuzzleManager.mark_solved(puzzle_id)
	SaveManager.save_game()
	defended.emit()
	_collecting = true
	## Son gölge ağaçtan çıkarken çağrılmış olabilir; yeni düğümler bir sonraki adımda eklenir.
	_collect_souls.call_deferred(_gen)


## Ruhlar kristale akıyor mu (son dokunuş henüz açılmadı)?
func is_collecting() -> bool:
	return _collecting


## Düşen gölgelerin ruhları yükselir, kızıldan arınmış ışığa döner ve kristale akar.
## Final burada BAŞLAMAZ: kristal hazır olur, son dokunuş oyuncunundur (core_crystal.gd).
func _collect_souls(g: int) -> void:
	if g != _gen or not _collecting or not is_inside_tree():
		return
	var c := get_tree().get_first_node_in_group("core_crystal") as Node2D
	var goal := to_local(c.global_position) if c != null else Vector2(480, 250)
	var last: Tween = null
	for i in _soul_spots.size():
		var m := Node2D.new()
		m.name = "SoulMote%d" % i
		m.z_index = 5
		m.position = _soul_spots[i]
		m.modulate = Color(1.0, 0.35, 0.42, 0.0)
		m.draw.connect(_draw_mote.bind(m))
		add_child(m)
		_motes.append(m)
		var tw := m.create_tween()
		tw.tween_interval(0.16 * i)
		tw.tween_property(m, "modulate:a", 1.0, 0.15)
		tw.parallel().tween_property(m, "position:y", m.position.y - 46.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(m, "modulate", Color(0.95, 0.93, 1.0, 1.0), 0.7)
		tw.tween_property(m, "position", goal, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(m, "modulate:a", 0.0, 0.12)
		last = tw
	if last != null:
		await last.finished
	if g != _gen or not _collecting or not is_inside_tree():
		return
	_end_collect()
	AudioManager.play_sfx(&"seal_open")
	if DeathManager.is_dying or CurseManager.possessing or RoomManager.get_active_room_id() != &"core":
		return
	DialogueManager.say(GameState.keeper_speaker_name(), finish_line)


func _draw_mote(m: Node2D) -> void:
	m.draw_circle(Vector2.ZERO, 9.0, Color(1, 1, 1, 0.16))
	m.draw_circle(Vector2.ZERO, 5.0, Color(1, 1, 1, 0.4))
	m.draw_circle(Vector2.ZERO, 2.5, Color.WHITE)


func _end_collect() -> void:
	_collecting = false
	for m in _motes:
		if is_instance_valid(m):
			m.queue_free()
	_motes.clear()
	_soul_spots.clear()


## Aktif dalgayı iptal eder: gölgeler silinir, sinyal bağları kopar, savunma pasif.
func _cancel() -> void:
	_active = false
	_gen += 1
	_end_collect()
	for s in _shades.duplicate():
		_forget(s)
		if is_instance_valid(s):
			s.queue_free()
	_shades.clear()
	_wave = 0
	if _label != null:
		_label.visible = false


func _on_room_changed(_from: StringName, to: StringName) -> void:
	if to != &"core":
		_cancel()


func _on_possession_started() -> void:
	_cancel()


func _update_label() -> void:
	if _label != null:
		if waves.size() <= 1:
			_label.text = "Kristal %d/%d · Son Dalga (%d)" % [_hp, crystal_hp, _shades.size()]
		else:
			_label.text = "Kristal %d/%d · Dalga %d/%d" % [_hp, crystal_hp, _wave + 1, waves.size()]
		_label.visible = _active


## Yalnız TORIMON_TEST: mevcut dalgayı anında bitirir.
func debug_clear_wave() -> void:
	if OS.get_environment("TORIMON_TEST") != "1" or not _active:
		return
	for s in _shades.duplicate():
		_forget(s)
		if is_instance_valid(s):
			s.queue_free()
	_shades.clear()
	_wave_done()
