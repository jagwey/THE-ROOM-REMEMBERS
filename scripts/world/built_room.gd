extends "res://scripts/world/room_root.gd"
## Veri-güdümlü oda kurucu (v1.0 genişleme odaları). Sahnede yalnız içerik düğümleri bulunur;
## zemin, duvarlar, parallax, platformlar, kapılar, spawnlar ve karanlık mod burada üretilir.
## Spawn noktaları: kapılardan "from_<hedef>" adıyla otomatik + default.

const TILE := preload("res://assets/tiles/tile_00.png")
const DOOR_SCRIPT := preload("res://scripts/world/room_transition.gd")
const DRESS := preload("res://scripts/world/platform_dress.gd")
const MirrorGlass := preload("res://scripts/world/mirror_glass.gd")
## ODA 02 balkonunun kırık, köklü taş uçları; tüm çukurların iki kenarında kullanılır.
const PIT_RUIN := preload("res://assets/props/balcony_gap_ruin.png")
const PIT_RUIN_W := 54.0
const PIT_RUIN_OVERLAP := 10.0
## Kenardan içeri koyulaşan taş yüz (dıştan içe).
const PIT_FACE_TONES: Array[Color] = [Color8(24, 19, 30), Color8(37, 30, 45), Color8(52, 43, 60)]
const PIT_FACE_REACH: Array[float] = [28.0, 19.0, 10.0]
const PIT_RUIN_Y := 268.0
const PIT_RUIN_TINT := Color(1.7, 1.6, 1.65, 1.0)
## Zemin taşlarının boşluğa taşan kırık uçları: (doku satırı, yükseklik, taşma). Yürünen üst taş taşmaz.
const PIT_STUBS: Array[Vector3] = [Vector3(5, 5, 4), Vector3(10, 4, 2), Vector3(14, 6, 9), Vector3(20, 4, 6), Vector3(24, 3, 3), Vector3(27, 5, 6)]
const PIT_STUB_TINT := Color(0.86, 0.84, 0.9, 1.0)
## Labirentte taş yansımalarının altındaki kırık ayna dilimi.
const GLASS := preload("res://assets/trr_refresh/mirrors/fractured_glass_cluster.png")
const GLASS_SLAB := Rect2(11, 60, 65, 35)
const GLASS_TINT := Color(0.84, 0.82, 0.94, 1.0)

@export var room_width: float = 960.0
@export var bg_region: String = "awakening"
## Her öğe: Vector3(x, y_top, width) — tek yönlü platform.
@export var platforms: PackedVector3Array = PackedVector3Array()
## Zemindeki boşluklar: Vector2(x_start, x_end) — düşen ölür (hazard).
@export var floor_gaps: PackedVector2Array = PackedVector2Array()
## Her öğe: {"x": float, "y"?, "to": String, "spawn"?, "req"?, "msg"?, "title"?, "mark"?, "label_dy"?, "wall_recessed"?, "missed_relic"?, "missed_line"?}
@export var doors: Array = []
@export var dark: bool = false
@export var dark_color: Color = Color(0.16, 0.13, 0.2, 1.0)
@export var default_spawn: Vector2 = Vector2(80, 288)
## Görünmez platformlar: yalnız tavandaki aynada (mirror_line etrafında simetrik) yansımaları görünür.
@export var invisible_platforms: PackedVector3Array = PackedVector3Array()
## Aynada görünen ama basılmayan yalan basamaklar (Vector3 x, y_top, width).
@export var false_reflections: PackedVector3Array = PackedVector3Array()
@export var mirror_line: float = 160.0

var _glow: PointLight2D


func _ready() -> void:
	bounds = Rect2(0, 0, room_width, 360)
	if atmosphere_bg == "":
		atmosphere_bg = "res://assets/backgrounds/%s" % bg_region
	if not has_node("RoomArchitecture"):
		_build_parallax()
	_build_floor()
	_build_platforms()
	_build_invisible_platforms()
	_build_walls()
	_build_spawns_and_doors()
	if get_node_or_null("Corpse") == null:
		var corpse_root := Node2D.new()
		corpse_root.name = "Corpse"
		corpse_root.add_to_group("corpses_root")
		add_child(corpse_root)
	if dark:
		add_to_group("dark_room")
		var cm := CanvasModulate.new()
		cm.color = dark_color
		add_child(cm)
		_glow = PointLight2D.new()
		_glow.texture = load("res://scripts/world/corpse.gd").make_light_texture()
		_glow.texture_scale = 0.7
		_glow.energy = 0.9
		_glow.color = Color(0.85, 0.8, 1.0, 1.0)
		add_child(_glow)
	super._ready()
	MirrorGlass.attach(self)


func _process(_delta: float) -> void:
	if _glow and visible:
		var p := get_tree().get_first_node_in_group("player") as Node2D
		if p:
			_glow.global_position = p.global_position + Vector2(0, -24)


func _build_parallax() -> void:
	var layers := [["ParallaxFar", "far", 0.15], ["ParallaxMid", "mid", 0.45], ["ParallaxFront", "front", 1.0]]
	var child_idx := 0
	for l in layers:
		if get_node_or_null(String(l[0])):
			child_idx += 1
			continue
		var px := Parallax2D.new()
		px.name = String(l[0])
		px.repeat_size = Vector2(640, 0)
		px.repeat_times = int(ceil(room_width / 640.0)) + 2
		px.scroll_scale = Vector2(float(l[2]), float(l[2]))
		var spr := Sprite2D.new()
		spr.texture = load("res://assets/backgrounds/%s/%s.png" % [bg_region, String(l[1])])
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.centered = false
		px.add_child(spr)
		add_child(px)
		move_child(px, child_idx)
		child_idx += 1


func _floor_segments() -> Array:
	var segs: Array = [Vector2(0, room_width)]
	for g in floor_gaps:
		var next: Array = []
		for s in segs:
			if g.y <= s.x or g.x >= s.y:
				next.append(s)
				continue
			if g.x > s.x:
				next.append(Vector2(s.x, g.x))
			if g.y < s.y:
				next.append(Vector2(g.y, s.y))
		segs = next
	return segs


func _build_floor() -> void:
	var terrain := Node2D.new()
	terrain.name = "WalkableTerrain"
	terrain.z_index = 2
	add_child(terrain)
	var i := 0
	for seg in _floor_segments():
		var w: float = seg.y - seg.x
		if w <= 1.0:
			continue
		var body := StaticBody2D.new()
		body.name = "Floor%d" % i
		body.collision_layer = 1
		var pad_left := 20.0 if seg.x <= 0.5 else 0.0
		var pad_right := 20.0 if seg.y >= room_width - 0.5 else 0.0
		var col_w := w + pad_left + pad_right
		body.position = Vector2(seg.x - pad_left + col_w * 0.5, 360)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(col_w, 144)
		cs.shape = rect
		body.add_child(cs)
		add_child(body)
		terrain.add_child(_tile_strip(Vector2(seg.x, 288), w))
		var found := Polygon2D.new()
		found.polygon = PackedVector2Array([Vector2(seg.x, 320), Vector2(seg.y, 320), Vector2(seg.y, 360), Vector2(seg.x, 360)])
		found.color = Color(0.08, 0.06, 0.1, 1)
		terrain.add_child(found)
		i += 1
	## Boşluklar: dibe düşen ölür (geniş/derin tuzak kutusu — hızlı düşüşte boşluğa kaçış olmasın).
	for g in floor_gaps:
		var pit := Area2D.new()
		pit.name = "Pit%d" % int(g.x)
		pit.add_to_group("pit")
		pit.collision_layer = 0
		pit.collision_mask = 2
		pit.position = Vector2((g.x + g.y) * 0.5, 420)
		var cs2 := CollisionShape2D.new()
		var r2 := RectangleShape2D.new()
		r2.size = Vector2((g.y - g.x) + 28.0, 160)
		cs2.shape = r2
		pit.add_child(cs2)
		pit.body_entered.connect(func(b): if b.is_in_group("player") and not DeathManager.is_dying: DeathManager.request_death.call_deferred(&"hazard"))
		add_child(pit)
		if not has_node("RoomArchitecture"):
			_draw_pit(g)


## Yalnız görüntü: karanlık boşluk, içeri koyulaşan taş yüz ve kırık kenar. Ölüm alanı `Pit%d` düğümünde.
func _draw_pit(g: Vector2) -> void:
	var art := Node2D.new()
	art.name = "PitArt%d" % int(g.x)
	art.z_index = 1
	add_child(art)
	var abyss := Polygon2D.new()
	abyss.name = "Abyss"
	abyss.polygon = PackedVector2Array([Vector2(g.x, 288), Vector2(g.y, 288), Vector2(g.y, 360), Vector2(g.x, 360)])
	abyss.color = Color(0.05, 0.03, 0.07, 1)
	art.add_child(abyss)
	for t in PIT_FACE_TONES.size():
		var reach := minf(PIT_FACE_REACH[t], (g.y - g.x) * 0.3)
		for side in [1.0, -1.0]:
			var face := Polygon2D.new()
			face.name = "Face%s%d" % ["L" if side > 0.0 else "R", t]
			face.polygon = _pit_face(g.x if side > 0.0 else g.y, side, reach, t)
			face.color = PIT_FACE_TONES[t]
			art.add_child(face)
	var piece_w := minf(PIT_RUIN_W, floorf((g.y - g.x) * 0.5) + PIT_RUIN_OVERLAP)
	var tex_size := PIT_RUIN.get_size()
	var left := _pit_ruin(Rect2(0, 0, piece_w, tex_size.y), Vector2(g.x - PIT_RUIN_OVERLAP, PIT_RUIN_Y))
	left.name = "EdgeL"
	art.add_child(left)
	var right := _pit_ruin(Rect2(tex_size.x - piece_w, 0, piece_w, tex_size.y), Vector2(g.y + PIT_RUIN_OVERLAP - piece_w, PIT_RUIN_Y))
	right.name = "EdgeR"
	art.add_child(right)
	for n in PIT_STUBS.size():
		_pit_stub(art, "StubL%d" % n, g.x, PIT_STUBS[n], false, PIT_STUBS[n])
		_pit_stub(art, "StubR%d" % n, g.y, PIT_STUBS[(n + 2) % PIT_STUBS.size()], true, PIT_STUBS[n])


func _pit_stub(art: Node2D, node_name: String, edge_x: float, shape: Vector3, right: bool, row: Vector3) -> void:
	var s := Sprite2D.new()
	s.name = node_name
	s.texture = TILE
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.region_enabled = true
	s.region_rect = Rect2(2, row.x, shape.z, row.y)
	s.position = Vector2(edge_x - shape.z if right else edge_x, 288.0 + row.x)
	s.modulate = PIT_STUB_TINT
	art.add_child(s)


## Taş sıralarına (8 birim) göre girintili çıkıntılı yüz; aşağı indikçe daralır.
func _pit_face(edge_x: float, side: float, reach: float, tone: int) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2(edge_x, 288)])
	var steps := [0.0, 4.0, 1.0, 5.0, 2.0, 6.0, 3.0, 7.0, 4.0]
	for row in steps.size():
		var bite: float = steps[(row + tone * 2) % steps.size()]
		var x := edge_x + side * maxf(2.0, roundf((reach - bite) * (1.0 - row * 0.08)))
		pts.append(Vector2(x, 288 + row * 8))
		pts.append(Vector2(x, 288 + (row + 1) * 8))
	pts.append(Vector2(edge_x, 360))
	return pts


func _pit_ruin(region: Rect2, at: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = PIT_RUIN
	s.modulate = PIT_RUIN_TINT
	s.centered = false
	s.position = at
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.region_enabled = true
	s.region_rect = region
	return s


func _tile_strip(at: Vector2, w: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = TILE
	s.centered = false
	s.position = at
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, w, 32)
	return s


func _build_platforms() -> void:
	var i := 0
	for p in platforms:
		var body := StaticBody2D.new()
		body.name = "Platform%d" % i
		body.collision_layer = 1
		body.position = Vector2(p.x + p.z * 0.5, p.y + 6)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(p.z, 12)
		cs.shape = rect
		cs.one_way_collision = true
		body.add_child(cs)
		var strip := _tile_strip(Vector2(-p.z * 0.5, -6), p.z)
		strip.region_rect = Rect2(0, 0, p.z, 14)
		strip.z_index = 2
		body.add_child(strip)
		add_child(body)
		if not has_node("RoomArchitecture"):
			_add_dress("PlatformDress%d" % i, p.x, p.y, p.z, false, false)
		i += 1


func _build_invisible_platforms() -> void:
	if invisible_platforms.is_empty() and false_reflections.is_empty():
		return
	var i := 0
	for p in invisible_platforms:
		var body := StaticBody2D.new()
		body.name = "Hidden%d" % i
		body.collision_layer = 1
		body.position = Vector2(p.x + p.z * 0.5, p.y + 6)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(p.z, 12)
		cs.shape = rect
		cs.one_way_collision = true
		body.add_child(cs)
		add_child(body)
		## Yansıma: tavandan asılı kırık aynanın içinde, ters yönde.
		_add_glass("MirrorGlass%d" % i, p.x, 2.0 * mirror_line - p.y - 14.0, p.z)
		var refl := _tile_strip(Vector2(p.x, 2.0 * mirror_line - p.y - 14.0), p.z)
		refl.region_rect = Rect2(0, 0, p.z, 14)
		refl.flip_v = true
		refl.modulate = Color(0.75, 0.9, 1.0, 0.85)
		refl.z_index = 2
		add_child(refl)
		_add_dress("MirrorDress%d" % i, p.x, 2.0 * mirror_line - p.y - 14.0, p.z, true, false)
		i += 1
	var f := 0
	for p in false_reflections:
		_add_glass("LieGlass%d" % f, p.x, 2.0 * mirror_line - p.y - 14.0, p.z)
		var lie := _tile_strip(Vector2(p.x, 2.0 * mirror_line - p.y - 14.0), p.z)
		lie.name = "FalseReflection%d" % f
		lie.region_rect = Rect2(0, 0, p.z, 14)
		lie.flip_v = true
		## Soluk kırmızı: telefondan mavi gerçek taşlardan ayrılır.
		lie.modulate = Color(1.0, 0.45, 0.42, 0.42)
		lie.z_index = 2
		add_child(lie)
		_add_dress("LieDress%d" % f, p.x, 2.0 * mirror_line - p.y - 14.0, p.z, true, true)
		f += 1


## Yansıyan taşın arkasındaki kırık ayna dilimleri. Doğru ve yalan basamakta aynı çizim:
## ayrımı eskisi gibi yalnız taşın mavi/kırmızı rengi verir.
func _add_glass(node_name: String, x: float, y: float, w: float) -> void:
	var holder := Node2D.new()
	holder.name = node_name
	holder.position = Vector2(x, y)
	holder.z_index = 1
	add_child(holder)
	var count := maxi(1, int(ceil((w - 8.0) / GLASS_SLAB.size.x)))
	var step := 0.0 if count == 1 else (w - GLASS_SLAB.size.x) / float(count - 1)
	for n in count:
		var s := Sprite2D.new()
		s.texture = GLASS
		s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.region_enabled = true
		s.region_rect = GLASS_SLAB
		s.flip_h = n % 2 == 1
		s.modulate = GLASS_TINT
		var px := (w - GLASS_SLAB.size.x) * 0.5 if count == 1 else step * n
		s.position = Vector2(roundf(px), -11)
		holder.add_child(s)


func _add_dress(node_name: String, x: float, y: float, w: float, as_reflection: bool, is_lie: bool) -> void:
	var dress := Node2D.new()
	dress.name = node_name
	dress.set_script(DRESS)
	dress.z_index = 1
	add_child(dress)
	dress.call("configure", x, y, w, room_width, floor_gaps, as_reflection, is_lie, mirror_line)


func _build_walls() -> void:
	for side in [[-16.0, "LeftWall"], [room_width + 16.0, "RightWall"]]:
		if get_node_or_null(String(side[1])):
			continue
		var body := StaticBody2D.new()
		body.name = String(side[1])
		body.collision_layer = 1
		body.position = Vector2(float(side[0]), 180)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(40, 400)
		cs.shape = rect
		body.add_child(cs)
		add_child(body)


func _build_spawns_and_doors() -> void:
	var spawns := get_node_or_null("Spawns") as Node2D
	if spawns == null:
		spawns = Node2D.new()
		spawns.name = "Spawns"
		add_child(spawns)
	if spawns.get_node_or_null("default") == null:
		var d := Marker2D.new()
		d.name = "default"
		d.position = default_spawn
		spawns.add_child(d)
	var interactive := get_node_or_null("Interactive") as Node2D
	if interactive == null:
		interactive = Node2D.new()
		interactive.name = "Interactive"
		add_child(interactive)
	for d in doors:
		if not (d is Dictionary):
			continue
		var x := float(d.get("x", 40.0))
		var y := float(d.get("y", 268.0))
		var target := String(d.get("to", ""))
		var door := Area2D.new()
		door.name = "Door_%s" % target
		door.set_script(DOOR_SCRIPT)
		door.position = Vector2(x, y)
		door.set("target_room_id", StringName(target))
		door.set("target_spawn_id", StringName(String(d.get("spawn", "from_%s" % String(room_id)))))
		if String(d.get("req", "")) != "":
			door.set("required_puzzle", StringName(String(d.get("req"))))
		if String(d.get("msg", "")) != "":
			door.set("locked_message", String(d.get("msg")))
		if String(d.get("title", "")) != "":
			door.set("door_title", String(d.get("title")))
		if d.has("label_dy"):
			door.set("label_dy", float(d.get("label_dy")))
		if String(d.get("missed_relic", "")) != "":
			door.set("missed_relic", String(d.get("missed_relic")))
			door.set("missed_line", String(d.get("missed_line", "")))
		door.set("wall_recessed", bool(d.get("wall_recessed", false)))
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(44, 96)
		cs.shape = rect
		door.add_child(cs)
		interactive.add_child(door)
		if bool(d.get("mark", false)):
			DOOR_SCRIPT.add_door_mark(door)
		## Bu kapıdan gelene spawn: kapının biraz içi (yüksek raftaki kapılar yüksekliğini korur).
		var sname := "from_%s" % target
		if spawns.get_node_or_null(sname) == null:
			var m := Marker2D.new()
			m.name = sname
			var inward := 48.0 if x < room_width * 0.5 else -48.0
			var spawn_y := y if y < 250.0 else 288.0
			m.position = Vector2(clampf(x + inward, 48.0, room_width - 48.0), spawn_y)
			spawns.add_child(m)
