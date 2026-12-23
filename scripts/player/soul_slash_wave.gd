extends Area2D
## Ruh Kesimi dalgası — mühürlü sarmaşık/ruh kapılarını (receive_soul_slash) açar,
## kırılabilirlere de kılıç darbesi gibi vurur.

const WAVE_SHEET_PATH := "res://assets/props/soul_slash_wave_sheet.png"
const HIT_SHEET_PATH := "res://assets/props/soul_slash_wave_hit.png"
const FRAME_W := 48
const FRAME_H := 56
const FLY_FRAMES := 4
const HIT_FRAMES := 3
const WAVE_FPS := 16.0

static var _cached_frames: SpriteFrames = null

var direction: float = 1.0
var speed: float = 360.0
var life: float = 0.45
var ignore_gate: bool = false
var visual_dy: float = 0.0 ## yalnız görsel kayma; çarpışma kutusu değişmez
var _hit: Array = []
var _spr: AnimatedSprite2D = null
var _shattering: bool = false
var _hit_life: float = 0.0


static func _get_frames() -> SpriteFrames:
	if _cached_frames != null:
		return _cached_frames
	var frames := SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	var fly_tex := load(WAVE_SHEET_PATH) as Texture2D
	frames.add_animation(&"fly")
	frames.set_animation_loop(&"fly", true)
	frames.set_animation_speed(&"fly", WAVE_FPS)
	if fly_tex != null:
		for i in FLY_FRAMES:
			var atlas := AtlasTexture.new()
			atlas.atlas = fly_tex
			atlas.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
			atlas.filter_clip = true
			frames.add_frame(&"fly", atlas)
	var hit_tex := load(HIT_SHEET_PATH) as Texture2D
	frames.add_animation(&"hit")
	frames.set_animation_loop(&"hit", false)
	frames.set_animation_speed(&"hit", WAVE_FPS)
	if hit_tex != null:
		for i in HIT_FRAMES:
			var atlas := AtlasTexture.new()
			atlas.atlas = hit_tex
			atlas.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
			atlas.filter_clip = true
			frames.add_frame(&"hit", atlas)
	_cached_frames = frames
	return frames


func _ready() -> void:
	collision_layer = 0
	collision_mask = 4 | 8 | 32
	monitoring = not ignore_gate
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(26, 44)
	shape.shape = rect
	add_child(shape)
	_spr = AnimatedSprite2D.new()
	_spr.name = "WaveSprite"
	_spr.sprite_frames = _get_frames()
	_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_spr.scale = Vector2.ONE
	_spr.position.y = visual_dy
	_spr.flip_h = direction < 0.0
	_spr.play(&"fly")
	add_child(_spr)
	z_index = 6
	area_entered.connect(_touch)
	body_entered.connect(_touch)


func _physics_process(delta: float) -> void:
	if not ignore_gate and UiGate.pauses_world_threats():
		return
	if _shattering:
		_hit_life -= delta
		if _hit_life <= 0.0:
			queue_free()
		return
	position.x += direction * speed * delta
	life -= delta
	if not ignore_gate:
		## Yedek: fizik sorgusu kaçırırsa mühür/duvar hedeflerini mesafeyle yakala.
		for group in ["soul_seal", "cracked_wall"]:
			for t in get_tree().get_nodes_in_group(group):
				if t is Node2D and (t as Node2D).is_visible_in_tree() and not _hit.has(t):
					var d := (t as Node2D).global_position - global_position
					if absf(d.x) < 24.0 and d.y > -20.0 and d.y < 90.0:
						_touch(t)
						if _shattering:
							return
	if life <= 0.0:
		trigger_hit()


func trigger_hit() -> void:
	if _shattering:
		return
	_shattering = true
	speed = 0.0
	_hit_life = 0.25
	set_deferred("monitoring", false)
	if _spr != null and is_instance_valid(_spr) and _spr.sprite_frames != null and _spr.sprite_frames.has_animation(&"hit"):
		_spr.play(&"hit")
		_spr.animation_finished.connect(queue_free, CONNECT_ONE_SHOT)
	else:
		queue_free()


func _touch(n: Node) -> void:
	if _shattering:
		return
	var t: Node = n
	if not t.has_method("receive_soul_slash") and not t.has_method("receive_sword_hit"):
		t = n.get_parent()
	if t == null or _hit.has(t):
		return
	_hit.append(t)
	## Vurmadan önce bak: mühür açılınca çarpışma katmanı hemen sıfırlanıyor.
	var solid := _is_solid(t) or _is_closed_bond(t)
	## Çarpışma sinyali içinde düşman ölürse kıvılcım alanı eklenemez; gövdeli olmayan hedefe kare sonunda vur.
	if t.has_method("receive_soul_slash"):
		if solid:
			t.receive_soul_slash(self)
		else:
			t.receive_soul_slash.call_deferred(self)
	elif t.has_method("receive_sword_hit"):
		if solid:
			t.receive_sword_hit(self, direction, 1)
		else:
			t.receive_sword_hit.call_deferred(self, direction, 1)
	else:
		return
	if solid:
		trigger_hit()
	else:
		_spawn_hit_burst()


## Dalga yalnız geçit kapatan gövdede (duvar, kapalı mühür) kırılır; düşman ve duvar damarından geçip gider.
func _is_solid(t: Node) -> bool:
	if not t is StaticBody2D or ((t as StaticBody2D).collision_layer & 1) == 0:
		return false
	return t.get("blocking") != false


## Gövdesiz mühür bağı: her bağ ayrı kesim ister, dalga ilk kapalı bağda biter.
func _is_closed_bond(t: Node) -> bool:
	return t.is_in_group("soul_seal") and t.get("blocking") == false and not PuzzleManager.is_solved(t.get("puzzle_id"))


func _spawn_hit_burst() -> void:
	var host := get_parent()
	if host == null:
		return
	var burst := AnimatedSprite2D.new()
	burst.name = "WaveHitBurst"
	burst.sprite_frames = _get_frames()
	burst.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	burst.flip_h = direction < 0.0
	burst.z_index = z_index
	burst.position = position
	burst.animation_finished.connect(burst.queue_free, CONNECT_ONE_SHOT)
	host.add_child.call_deferred(burst)
	burst.play(&"hit")
