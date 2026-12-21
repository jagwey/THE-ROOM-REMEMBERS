extends Area2D
## Yoğun kırmızı lanet bulutu — canlı girersen saniyede +50 lanet.
## İçinde ölmüş bir bedenin (ceset) etrafındaki safe_radius px laneti sünger gibi emer:
## orada güvenli bir koridor açılır (Lanet Paratoneri).

@export var size: Vector2 = Vector2(420, 150)
@export var curse_per_second: float = 50.0
@export var safe_radius: float = 120.0

var _mist: Array[Texture2D] = []

var _player_inside: bool = false
var _t: float = 0.0
var _puffs := PackedVector3Array() # x, y, dalga fazı


func _ready() -> void:
	add_to_group("curse_cloud")
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	cs.shape = rect
	cs.position = Vector2(0, -size.y * 0.5)
	add_child(cs)
	body_entered.connect(func(b): if b.is_in_group("player"): _player_inside = true)
	body_exited.connect(func(b): if b.is_in_group("player"): _player_inside = false)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(name))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for i in 4:
		_mist.append(_make_wisp(rng))
	for y in range(14, int(size.y), 9):
		for x in range(rng.randi_range(4, 10), int(size.x), 12):
			var px := x - size.x * 0.5 + rng.randi_range(-3, 3)
			_puffs.append(Vector3(px, -y + rng.randi_range(-2, 2), rng.randf() * TAU))
	z_index = 4


## Dört küçük doku yalnız oda kurulurken üretilir. Doku yüksekliği 16 px.
func _make_wisp(rng: RandomNumberGenerator) -> Texture2D:
	var img := Image.create(24, 16, false, Image.FORMAT_RGBA8)
	var phase := rng.randf() * TAU
	for x in 24:
		var ridge := 7.5 + 2.0 * sin(phase + x * 0.35)
		for y in 16:
			var edge := absf(x - 11.5) / 12.0 + absf(y - ridge) / 8.0
			var density := clampf(1.35 - edge + rng.randf_range(-0.2, 0.2), 0.0, 1.0)
			var dither := 0.25 if (x + y) % 2 == 0 else 0.75
			var opacity := floorf(density * 4.0 + dither) * 0.25
			var tint := Color("610f27").lerp(Color("de2543"), density * density)
			img.set_pixel(x, y, Color(tint, opacity))
	return ImageTexture.create_from_image(img)


func _physics_process(delta: float) -> void:
	var frame := int(_t * 15.0)
	_t += delta
	if frame != int(_t * 15.0):
		queue_redraw()
	if not _player_inside or UiGate.pauses_world_threats() or DeathManager.is_dying:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	if _is_safe(player.global_position):
		return
	if player.has_method("is_shadow_dashing") and player.is_shadow_dashing():
		return
	CurseManager.add_curse(curse_per_second * delta, &"curse_cloud")


func _is_safe(at: Vector2) -> bool:
	for c in get_tree().get_nodes_in_group("corpse"):
		if c is Node2D and (c as Node2D).is_visible_in_tree() and _contains((c as Node2D).global_position):
			if absf((c as Node2D).global_position.x - at.x) <= safe_radius:
				return true
	return false


func _contains(p: Vector2) -> bool:
	var local := to_local(p)
	return absf(local.x) <= size.x * 0.5 + 8.0 and local.y <= 8.0 and local.y >= -size.y - 8.0


func _draw() -> void:
	var corpses: Array = []
	for c in get_tree().get_nodes_in_group("corpse"):
		if c is Node2D and (c as Node2D).is_visible_in_tree() and _contains((c as Node2D).global_position):
			corpses.append(to_local((c as Node2D).global_position).x)
	for p in _puffs:
		var phase := _t * 1.2 + p.z
		var pos := Vector2(p.x + sin(phase) * 5.0, p.y + cos(phase) * 4.0).round()
		pos.y = minf(pos.y, -8.0)
		var wave := sin(p.x * 0.045 + _t) * 9.0
		var band := sin((p.y + wave) * 0.15 + _t * 0.7)
		var alpha := 0.48 + 0.26 * band + 0.1 * sin(phase)
		for cx in corpses:
			if absf(pos.x - float(cx)) <= safe_radius:
				alpha = 0.0
				break
		if alpha > 0.0:
			var wisp := _mist[int(p.z * _mist.size() / TAU) % _mist.size()]
			draw_texture(wisp, pos - Vector2(12, 8), Color(Color.WHITE, alpha))
