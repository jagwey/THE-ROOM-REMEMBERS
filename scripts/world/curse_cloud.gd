extends Area2D
## Yoğun kırmızı lanet bulutu — canlı girersen saniyede +50 lanet.
## İçinde ölmüş bir bedenin (ceset) etrafındaki safe_radius px laneti sünger gibi emer:
## orada güvenli bir koridor açılır (Lanet Paratoneri).
## Görsel: opak piksel öbekleri. Arka katman eşyaların arkasında, ön katman oyuncunun önünde.
## Her öbek tek dokudan bir bölge kullanan Sprite2D'dir; kare başına yeniden çizim yoktur.

@export var size: Vector2 = Vector2(420, 150)
@export var curse_per_second: float = 50.0
@export var safe_radius: float = 120.0

const BACK_Z := -2 ## Duvar düzlemlerinin (-7..-4) önü, Decor (-1) ve eşyaların (0) arkası.
const FRONT_Z := 4
const FLOOR_Y := 288.0 ## Yürünen taşın üstü; sis bu çizginin altına taşmaz.
const CELL := Vector2i(72, 26)
const VARIANTS := 8
const BASE := 8 ## Öbeğin oturma çizgisinin hücre altından yüksekliği.
const SIZES := [Vector2(66, 17), Vector2(42, 9), Vector2(20, 4)] ## Yığın, şerit, tutam.
const DRIFT_STEP := 0.2 ## Sürüklenme saniyede 5 kez, tam piksel adımla ilerler.
## Gölge, gövde, ışık alan kenar. Bordo paletinden; doygun/parlak kırmızı kullanılmaz.
const BACK_TONES := [Color("321924"), Color("44202b"), Color("5c2431")]
const FRONT_TONES := [Color("44202b"), Color("5c2431"), Color("7e2d3a")]

static var _atlas: ImageTexture

var _player_inside: bool = false
var _t: float = 0.0
var _step_left: float = 0.0
var _clumps: Array[Sprite2D] = []
var _homes := PackedVector2Array()
var _phases := PackedFloat32Array()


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
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _atlas == null:
		_atlas = _make_atlas()
	_build_clumps()


## 8 çeşit x 3 boy x 2 ton. Bir kez üretilir, bütün bulutlar aynı dokuyu paylaşır.
static func _make_atlas() -> ImageTexture:
	var img := Image.create(CELL.x * VARIANTS, CELL.y * SIZES.size() * 2, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 19270617
	for layer in 2:
		var tones: Array = FRONT_TONES if layer == 1 else BACK_TONES
		for s in SIZES.size():
			for v in VARIANTS:
				_paint_clump(img, Vector2i(v * CELL.x, (layer * SIZES.size() + s) * CELL.y), SIZES[s], tones, rng)
	return ImageTexture.create_from_image(img)


## Uçlara doğru incelen sis yığını: basamaklı üst kenar, sarkan alt kenar, uçlarda kopuk pikseller.
static func _paint_clump(img: Image, at: Vector2i, box: Vector2, tones: Array, rng: RandomNumberGenerator) -> void:
	var ox := at.x + int((CELL.x - box.x) * 0.5)
	var base := at.y + CELL.y - BASE
	var p1 := rng.randf() * TAU
	var p2 := rng.randf() * TAU
	var peak := rng.randf_range(0.35, 0.65)
	var run := 0
	var up := 0
	var down := 0
	for x in int(box.x):
		if run <= 0:
			run = rng.randi_range(2, 4)
			var f := float(x) / box.x
			var taper := sin(PI * pow(f, log(0.5) / log(peak)))
			var wave := 0.72 + 0.2 * sin(f * 11.0 + p1) + 0.12 * sin(f * 23.0 + p2)
			up = int(roundf(box.y * taper * wave))
			down = mini(BASE - 1, int(roundf(box.y * 0.3 * taper * (0.7 + 0.5 * sin(f * 17.0 + p2)))))
		run -= 1
		if up < 1:
			continue
		for y in range(base - up, base + down + 1):
			var depth := y - (base - up)
			var tone := 1
			if depth == 0 or (depth == 1 and up > 8 and (x + y) % 2 == 0):
				tone = 2
			elif y >= base or (y >= base - 2 and (x + y) % 2 == 0):
				tone = 0
			img.set_pixel(ox + x, y, tones[tone])
	for i in 4:
		var px := ox + (rng.randi_range(-2, 5) if i % 2 == 0 else int(box.x) - rng.randi_range(3, 8))
		img.fill_rect(Rect2i(px, base - rng.randi_range(1, 4), rng.randi_range(2, 4), 1), tones[1])


func _build_clumps() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(name)) + int(size.x)
	var half := size.x * 0.5
	var floor_y := minf(0.0, FLOOR_Y - global_position.y)
	var top := size.y + floor_y
	## [katman, zeminden oran, adım px, boy, dağılma px]. Zeminde sık, yukarıda seyrek.
	var rows := [
		[0, 0.94, 62.0, 2, 8.0], [0, 0.78, 46.0, 2, 10.0], [0, 0.64, 50.0, 1, 10.0], [0, 0.50, 36.0, 1, 9.0],
		[0, 0.36, 34.0, 0, 8.0], [0, 0.22, 26.0, 0, 7.0], [0, 0.09, 22.0, 0, 4.0], [0, 0.01, 26.0, 0, 1.0],
		[1, 0.62, 88.0, 2, 10.0], [1, 0.34, 62.0, 2, 10.0], [1, 0.17, 44.0, 1, 6.0], [1, 0.01, 24.0, 1, 2.0],
	]
	for row in rows:
		var kind: int = row[3]
		var reach: float = half - SIZES[kind].x * 0.5
		var pitch: float = row[2]
		var x := -reach
		while x <= reach + 0.5:
			var jx := 0.0 if x == -reach else rng.randf_range(-pitch, pitch) * 0.3
			var at := Vector2(clampf(x + jx, -reach, reach), floor_y - top * float(row[1]) + rng.randf_range(-row[4], row[4]))
			## Kenarlar basamaklı incelir: üst sıralar yanlarda içeri çekilir.
			var inset: float = float(row[1]) * 34.0 * rng.randf_range(0.2, 1.0)
			at.x = clampf(at.x, -reach + inset, reach - inset)
			at.y = clampf(at.y, floor_y - top + SIZES[kind].y, floor_y - 4.0)
			_add_clump(int(row[0]), kind, at.round(), rng)
			x += pitch
		## Tehlikenin bittiği yer okunsun: her sıranın son öbeği sağ sınırdadır.
		if float(row[1]) < 0.4:
			_add_clump(int(row[0]), kind, Vector2(reach, floor_y - maxf(4.0, top * float(row[1]))).round(), rng)


func _add_clump(layer: int, kind: int, at: Vector2, rng: RandomNumberGenerator) -> void:
	var s := Sprite2D.new()
	s.name = "%s%d" % ["Front" if layer == 1 else "Back", _clumps.size()]
	s.texture = _atlas
	s.region_enabled = true
	s.region_rect = Rect2(Vector2(rng.randi() % VARIANTS * CELL.x, (layer * SIZES.size() + kind) * CELL.y), CELL)
	s.flip_h = rng.randi() % 2 == 0
	s.centered = false
	s.offset = Vector2(-CELL.x * 0.5, -(CELL.y - BASE))
	s.position = at
	s.z_as_relative = false
	s.z_index = FRONT_Z if layer == 1 else BACK_Z
	add_child(s)
	_clumps.append(s)
	_homes.append(at)
	_phases.append(rng.randf() * TAU)


func _physics_process(delta: float) -> void:
	_t += delta
	_step_left -= delta
	if _step_left <= 0.0:
		_step_left = DRIFT_STEP
		if is_visible_in_tree():
			_drift()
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


## Yavaş yatay süzülme + cesedin açtığı koridorun gösterimi.
func _drift() -> void:
	var corpses := PackedFloat32Array()
	for c in get_tree().get_nodes_in_group("corpse"):
		if c is Node2D and (c as Node2D).is_visible_in_tree() and _contains((c as Node2D).global_position):
			corpses.append(to_local((c as Node2D).global_position).x)
	for i in _clumps.size():
		var home := _homes[i]
		var clear := false
		for cx in corpses:
			if absf(home.x - cx) <= safe_radius:
				clear = true
				break
		var clump := _clumps[i]
		if clump.visible == clear:
			clump.visible = not clear
		if clear:
			continue
		var at := Vector2(home.x + roundf(sin(_t * 0.5 + _phases[i]) * 3.0), home.y + roundf(sin(_t * 0.37 + _phases[i] * 2.0)))
		if clump.position != at:
			clump.position = at


func _is_safe(at: Vector2) -> bool:
	for c in get_tree().get_nodes_in_group("corpse"):
		if c is Node2D and (c as Node2D).is_visible_in_tree() and _contains((c as Node2D).global_position):
			if absf((c as Node2D).global_position.x - at.x) <= safe_radius:
				return true
	return false


func _contains(p: Vector2) -> bool:
	var local := to_local(p)
	return absf(local.x) <= size.x * 0.5 + 8.0 and local.y <= 8.0 and local.y >= -size.y - 8.0
