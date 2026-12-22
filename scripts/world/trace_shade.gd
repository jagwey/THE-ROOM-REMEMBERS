extends Node2D
## İz gölgesi: savaşsız, hasarsız. Waypoint'ler boyunca yürür; oyuncu wait_radius dışındaysa bir
## sonraki waypoint'te bekler. Son waypoint'te: gerçekse `reached`, sahteyse fısıldar ve söner.

signal reached(shade_id: StringName)

@export var waypoints: PackedVector2Array = PackedVector2Array()
@export var wait_radius: float = 96.0
@export var speed: float = 70.0
@export var fake: bool = false
@export var fake_line: String = ""
@export var shade_id: StringName = &""

const GUIDE_FRAMES_PATH := "res://assets/characters/guide_shadow.tres"
const BASE_OFFSET := Vector2(0, -45)
const JITTER_INTERVAL := 0.45
const JITTER_PX := 2.0

var _idx: int = 0
var _running: bool = false
var _done: bool = false
var _dissolving: bool = false
var _jitter_t: float = 0.0
var _jitter_active: bool = false
var _jitter_dir: float = 1.0
var _spr: AnimatedSprite2D = null


func _ready() -> void:
	if _spr == null:
		_spr = get_node_or_null("GuideSprite") as AnimatedSprite2D


func setup_guide_sprite(tint: Color = Color.WHITE) -> AnimatedSprite2D:
	if _spr != null and is_instance_valid(_spr):
		_spr.queue_free()
	var spr := AnimatedSprite2D.new()
	spr.name = "GuideSprite"
	spr.sprite_frames = load(GUIDE_FRAMES_PATH)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.offset = BASE_OFFSET
	spr.scale = Vector2.ONE
	spr.modulate = tint
	if waypoints.size() >= 2 and absf(waypoints[1].x - waypoints[0].x) > 0.5:
		spr.flip_h = waypoints[1].x < waypoints[0].x
	add_child(spr)
	_spr = spr
	_play_anim(&"wait_beckon")
	return spr


func _play_anim(anim: StringName) -> void:
	if _spr == null or not is_instance_valid(_spr) or _spr.sprite_frames == null:
		return
	if not _spr.sprite_frames.has_animation(anim):
		return
	if _spr.animation != anim or not _spr.is_playing():
		_spr.play(anim)


func start() -> void:
	if _running or _done:
		return
	if waypoints.is_empty():
		push_warning("trace_shade '%s': waypoints empty, not running" % shade_id)
		return
	_idx = 0
	_done = false
	_dissolving = false
	_running = true
	_play_anim(&"glide_walk")


func _process(delta: float) -> void:
	if _spr == null or not is_instance_valid(_spr) or _done or _dissolving:
		return
	## Sahte iz: bekleme klibinde kol uzatmaz (f0/f1'de kalir) ve yumusak alfa yerine keskin piksel titremesi yasar.
	if fake:
		if _spr.animation == &"wait_beckon" and _spr.frame > 1:
			_spr.frame = 0
		if GameSettings.shake_enabled():
			if _jitter_active:
				_jitter_active = false
				_spr.offset = BASE_OFFSET
			else:
				_jitter_t += delta
				if _jitter_t >= JITTER_INTERVAL:
					_jitter_t = 0.0
					_jitter_dir = -_jitter_dir
					_jitter_active = true
					_spr.offset = BASE_OFFSET + Vector2(_jitter_dir * JITTER_PX, 0.0)
		else:
			_jitter_active = false
			_spr.offset = BASE_OFFSET


func _physics_process(delta: float) -> void:
	if not _running or _done or waypoints.is_empty():
		return
	if UiGate.pauses_world_threats():
		## Diyalog açıkken yerinde kaymasın, dursun.
		_play_anim(&"wait_beckon")
		return
	var target := waypoints[_idx]
	var to_target := target - global_position
	var step := speed * delta
	if to_target.length() > step:
		global_position += to_target.normalized() * step
		if _spr != null and is_instance_valid(_spr):
			if absf(to_target.x) > 0.5:
				_spr.flip_h = to_target.x < 0.0
			_play_anim(&"glide_walk")
		return
	global_position = target
	if not _player_near():
		if _spr != null and is_instance_valid(_spr):
			if not fake and _idx + 1 < waypoints.size():
				var next_dx := waypoints[_idx + 1].x - global_position.x
				if absf(next_dx) > 0.5:
					_spr.flip_h = next_dx < 0.0
			_play_anim(&"wait_beckon")
		return
	if _idx >= waypoints.size() - 1:
		_finish()
		return
	_idx += 1


func _player_near() -> bool:
	for p in get_tree().get_nodes_in_group("player"):
		if p is Node2D and (p as Node2D).global_position.distance_to(global_position) <= wait_radius:
			return true
	return false


func play_dissolve(on_done: Callable = Callable()) -> void:
	if _dissolving:
		## Zaten dağılıyor: temizlik isteği kaybolmasın, klip bitince çağrılır.
		if on_done.is_valid():
			if visible and _spr != null and is_instance_valid(_spr) and _spr.is_playing():
				_spr.animation_finished.connect(on_done, CONNECT_ONE_SHOT)
			else:
				on_done.call()
		return
	_dissolving = true
	_done = true
	_running = false
	_jitter_active = false
	if _spr == null or not is_instance_valid(_spr) or _spr.sprite_frames == null or not _spr.sprite_frames.has_animation(&"dissolve"):
		hide()
		if on_done.is_valid():
			on_done.call()
		return
	_spr.offset = BASE_OFFSET
	_spr.play(&"dissolve")
	_spr.animation_finished.connect(func() -> void:
		hide()
		if on_done.is_valid():
			on_done.call()
	, CONNECT_ONE_SHOT)


func _finish() -> void:
	_done = true
	_running = false
	_jitter_active = false
	if _spr != null and is_instance_valid(_spr):
		_spr.offset = BASE_OFFSET
	if fake:
		if fake_line != "":
			DialogueManager.whisper("Noroi", fake_line)
		play_dissolve(hide)
	else:
		_play_anim(&"wait_beckon")
		reached.emit(shade_id)
