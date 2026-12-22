extends Node2D
## Nöbet odası iz gölgeleri: 3 gölge, biri doğru. Doğru olan sağdaki kapıya kadar yürür ve
## `awakening_vigil_trace` bulmacasını çözer. Sahteler yarıda söner. Gölgeler kayda geçmez:
## iz çözüldüyse hiç kurulmaz, konuşma bittiyse (yeniden giriş) kendiliğinden başlar.

const SHADE := preload("res://scripts/world/trace_shade.gd")
const TRACE_ID := &"awakening_vigil_trace"
const REAL_ID := &"vigil_shade_true"

const FAKE_TINT := Color("#9BB0A2")

var _shades: Array = []
var _dissolving: Array = []


func _ready() -> void:
	add_to_group("vigil_shades")
	sync_from_state()


func sync_from_state() -> void:
	if PuzzleManager.is_solved(TRACE_ID) or PuzzleManager.is_solved(&"awakening_vigil"):
		_clear_shades()
		return
	var talked := bool(GameState.player_progress_knowledge.get("vigil_talk_done", false))
	if SaveManager.applying_save:
		_clear_shades()
	if _shades.is_empty():
		_spawn_all()
	if talked:
		start_all()


func _spawn_all() -> void:
	_spawn(&"vigil_shade_true", false, "", PackedVector2Array([Vector2(720, 288), Vector2(900, 288), Vector2(1080, 288), Vector2(1225, 288)]))
	_spawn(&"vigil_shade_left", true, "Bu iz soğuk. Yanlış gölgenin peşine düştüm.", PackedVector2Array([Vector2(1000, 288), Vector2(880, 288), Vector2(800, 288)]))
	_spawn(&"vigil_shade_near", true, "Ses vermiyor, sadece solup gitti. Bu da değil.", PackedVector2Array([Vector2(420, 288), Vector2(480, 288), Vector2(540, 288)]))


func start_all() -> void:
	for s in _shades:
		if is_instance_valid(s):
			s.start()


func _spawn(id: StringName, is_fake: bool, line: String, path: PackedVector2Array) -> void:
	var s := Node2D.new()
	s.set_script(SHADE)
	s.name = String(id)
	s.set("shade_id", id)
	s.set("fake", is_fake)
	s.set("fake_line", line)
	s.set("waypoints", path)
	## Tam sayi piksel olcegi (1.0): sahte golge yalniz renk + yatay piksel titresimiyle ayrilir.
	s.call("setup_guide_sprite", FAKE_TINT if is_fake else Color.WHITE)
	s.z_index = 3
	add_child(s)
	s.global_position = path[0]
	s.connect("reached", _on_reached)
	_shades.append(s)


func _on_reached(shade_id: StringName) -> void:
	if shade_id != REAL_ID or PuzzleManager.is_solved(TRACE_ID):
		return
	PuzzleManager.mark_solved(TRACE_ID)
	var active := _shades.duplicate()
	_shades.clear()
	for s in active:
		if not is_instance_valid(s):
			continue
		if not s.visible:
			remove_child(s)
			s.queue_free()
			continue
		_dissolving.append(s)
		s.call("play_dissolve", func() -> void:
			_dissolving.erase(s)
			if is_instance_valid(s):
				s.queue_free()
		)
	SaveManager.request_resume_save()


## İz çözülünce kalan gölgeler (sahteler dahil) kaldırılır; oda önbellekte kalsa da yürümeye devam etmez.
func _clear_shades() -> void:
	for arr in [_shades, _dissolving]:
		for s in arr:
			if is_instance_valid(s):
				if s.get_parent() == self:
					remove_child(s)
				s.queue_free()
		arr.clear()
