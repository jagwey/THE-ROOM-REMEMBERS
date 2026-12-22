extends Node2D
## Aynalar bölgesinin camları: Noroi'nin yansıması ve camda kalanlar.
## Camlar arka plan resmine gömülü olduğundan her cam bir çokgendir (doku pikseli). Yansıma, oyuncunun
## o anki karesiyle camın kesişimi olarak çizilir; SubViewport ya da shader yoktur, camın dışına taşamaz.
## Kullanım: MirrorGlass.attach(oda). Yeni oda için LAYOUTS'a cam listesi, GROUPS'a camdakiler eklenir.

const SELF_PATH := "res://scripts/world/mirror_glass.gd"
const NODE_NAME := "MirrorGlass"
const Dwellers := preload("res://scripts/world/mirror_dwellers.gd")
const Talk := preload("res://scripts/world/mirror_talk.gd")

## Yansıma eşiğin üstünde silinir, RETURN altına inince döner (aradaki boşluk titremeyi önler).
const VANISH_CURSE := 50.0
const RETURN_CURSE := 45.0
const FREEZE_TIME := 0.6
const FADE_TIME := 1.1
const RETURN_TIME := 1.2
const DELAY_MIN := 0.07
const DELAY_MAX := 0.38
const TINT := Color(0.88, 0.86, 1.0)
const DWELLER_TINT := Color(0.62, 0.74, 1.0)
const REFLECTION_ALPHA := 0.85
## Karakter karelerinde ayak tabanı 128 satırın 122.sinde.
const FOOT_RATIO := 122.0 / 128.0
const FLOOR_Y := 288.0
const TILE_W := 640.0

const DWELLER_ALPHA := 0.5
const DWELLER_ALPHA_CURSED := 0.68
const APPEAR_TIME := 2.6
const WITHDRAW_TIME := 0.7
const COOLDOWN := 5.0
const APPROACH_LIMIT := 26.0
const STILL_TIME := 2.2
const AWAY_TIME := 0.9
const TALK_STILL_TIME := 1.4

## far_alt.png: üç kemerli duvar aynası. Alt köşelerdeki çiçekler camın önünde kalsın diye çokgen dışıdır.
const ARCHES: Array = [
	{"layer": "ParallaxFar", "foot": 208.0, "scale": 0.92, "follow": 1.0, "glass": [
		Vector2(58, 156), Vector2(58, 97), Vector2(60, 86), Vector2(66, 75), Vector2(77, 67), Vector2(93, 62),
		Vector2(109, 67), Vector2(121, 75), Vector2(127, 86), Vector2(129, 97), Vector2(129, 202), Vector2(74, 202), Vector2(73, 178)]},
	{"layer": "ParallaxFar", "foot": 208.0, "scale": 0.92, "follow": 1.0, "glass": [
		Vector2(259, 202), Vector2(259, 84), Vector2(262, 68), Vector2(271, 52), Vector2(285, 40), Vector2(302, 32), Vector2(320, 28),
		Vector2(338, 32), Vector2(355, 40), Vector2(369, 52), Vector2(378, 68), Vector2(382, 84), Vector2(382, 202)]},
	{"layer": "ParallaxFar", "foot": 208.0, "scale": 0.92, "follow": 1.0, "glass": [
		Vector2(512, 202), Vector2(512, 97), Vector2(514, 86), Vector2(520, 75), Vector2(531, 67), Vector2(547, 62),
		Vector2(563, 67), Vector2(575, 75), Vector2(581, 86), Vector2(583, 97), Vector2(583, 156), Vector2(568, 172), Vector2(568, 202)]},
]
## far.png: salondaki büyük cam kırıkları. Eğik durdukları için yansıma tam karşıdan değil, kısmen izler.
const SHARDS: Array = [
	{"layer": "ParallaxFar", "foot": 188.0, "scale": 0.92, "follow": 0.35, "glass": [
		Vector2(212, 91), Vector2(244, 118), Vector2(253, 180), Vector2(229, 160)]},
	{"layer": "ParallaxFar", "foot": 128.0, "scale": 0.92, "follow": 0.4, "glass": [
		Vector2(320, 25), Vector2(345, 56), Vector2(344, 80), Vector2(350, 117), Vector2(320, 92), Vector2(290, 122), Vector2(292, 56)]},
	{"layer": "ParallaxFar", "foot": 188.0, "scale": 0.92, "follow": 0.35, "glass": [
		Vector2(429, 97), Vector2(414, 160), Vector2(388, 184), Vector2(398, 123)]},
]
## Her aynalar odasında bulunan yakın kırıklar (front.png sol yarı, mid.png sağ yarı).
const NEAR_SHARDS: Array = [
	{"layer": "ParallaxFront", "foot": 266.0, "scale": 0.96, "follow": 0.55, "glass": [
		Vector2(98, 178), Vector2(75, 193), Vector2(54, 229), Vector2(61, 254), Vector2(90, 231)]},
	{"layer": "ParallaxMid", "foot": 208.0, "scale": 0.92, "follow": 0.45, "glass": [
		Vector2(551, 118), Vector2(526, 133), Vector2(506, 169), Vector2(513, 194), Vector2(541, 172), Vector2(546, 159)]},
]

const LAYOUTS := {
	&"mirrors_reverse": [SHARDS, NEAR_SHARDS],
	&"mirrors_gallery": [SHARDS, NEAR_SHARDS],
	&"mirrors_unbroken": [ARCHES, NEAR_SHARDS],
	&"mirrors_labyrinth": [SHARDS, NEAR_SHARDS],
	&"mirrors_shrine": [ARCHES, NEAR_SHARDS],
	&"mirrors_1927": [ARCHES, NEAR_SHARDS],
}

## Camda kalanlar. rule: "still" (kıpırdamadan bekle), "away" (sırtını dön), "edge" (uzaktan, göz ucuyla).
## wait: "still" için bekleme süresi. near/far: oyuncunun kümeye yatay uzaklığı. members: [cam no, cam ortasından kayma, siluet, ölçek].
const GROUPS := {
	&"mirrors_reverse": [
		{"rule": "edge", "near": 120.0, "far": 300.0, "members": [[2, -2.0, &"subject_back", 0.95]]},
	],
	&"mirrors_gallery": [
		{"rule": "still", "near": 40.0, "far": 260.0, "members": [[0, 0.0, &"subject_bob", 1.0]]},
	],
	&"mirrors_unbroken": [
		{"rule": "away", "near": 50.0, "far": 320.0, "members": [[2, -14.0, &"subject_bowed", 0.95], [2, 12.0, &"subject_bob", 0.9]]},
	],
	&"mirrors_labyrinth": [
		{"rule": "still", "near": 0.0, "far": 320.0, "members": [[1, -2.0, &"subject_12", 0.95]]},
		{"rule": "edge", "near": 130.0, "far": 320.0, "members": [[0, 2.0, &"later_visitor", 0.95]]},
	],
	&"mirrors_shrine": [
		{"rule": "away", "near": 50.0, "far": 320.0, "members": [[1, -34.0, &"later_visitor", 0.95], [1, 30.0, &"subject_back", 0.95]]},
	],
	## 17 Haziran 1927: içeride kalan dokuz kişi. Orta camda bir yer boş.
	&"mirrors_1927": [
		{"rule": "still", "wait": 1.0, "near": 0.0, "far": 640.0, "members": [
			[0, -9.0, &"subject_bob", 0.9], [0, 16.0, &"subject_bowed", 0.95],
			[1, -30.0, &"subject_bowed", 0.84], [1, 32.0, &"subject_back", 0.84],
			[1, -48.0, &"subject_12", 0.95], [1, 49.0, &"subject_bob", 0.95],
			[2, 0.0, &"subject_back", 0.84], [2, -20.0, &"subject_bob", 0.95], [2, 16.0, &"subject_bowed", 0.92]]},
	],
}

enum Phase { PRESENT, FROZEN, FADING, ABSENT, RETURNING }

## Odalar arası ortak: eşik bandında oda değiştirmek yansımayı açıp kapatmasın.
static var _absent: bool = false

var room_id: StringName = &""
var phase: Phase = Phase.PRESENT
var strength: float = 1.0

var _phase_time: float = 0.0
var _panes: Array[Dictionary] = []
var _canvases: Dictionary = {} ## katman adı -> Node2D
var _groups: Array[Dictionary] = []
var _history: Array[Dictionary] = []
var _shown: Dictionary = {}
var _clock: float = 0.0
var _still: float = 0.0
var _last_x: float = NAN
var _glass_time: float = 0.0
var _saw_vanish: bool = false


## Odaya bir kez cam düğümü ekler; camı olmayan odada hiçbir şey yapmaz.
static func attach(room: Node) -> Node2D:
	if room == null or not "room_id" in room:
		return null
	var id := StringName(String(room.get("room_id")))
	if not LAYOUTS.has(id):
		return null
	var existing := room.get_node_or_null(NODE_NAME) as Node2D
	if existing:
		return existing
	var node := (load(SELF_PATH) as GDScript).new() as Node2D
	node.name = NODE_NAME
	node.set("room_id", id)
	room.add_child(node)
	return node


## Noroi'nin yansıması yok mu? Diyaloglar da bu tek kuralı kullanır.
static func is_reflection_absent() -> bool:
	if _absent:
		_absent = CurseManager.curse >= RETURN_CURSE
	else:
		_absent = CurseManager.curse > VANISH_CURSE
	return _absent


static func reset_state() -> void:
	_absent = false


func _ready() -> void:
	process_priority = 100 ## Kamera ve parallax yerleştikten sonra oku.
	if room_id == &"" and get_parent() and "room_id" in get_parent():
		room_id = StringName(String(get_parent().get("room_id")))
	for set_data in LAYOUTS.get(room_id, []):
		for data in set_data:
			var pane: Dictionary = (data as Dictionary).duplicate()
			var poly := PackedVector2Array(pane["glass"])
			pane["poly"] = poly
			var box := Rect2(poly[0], Vector2.ZERO)
			for p in poly:
				box = box.expand(p)
			pane["center"] = box.get_center().x
			_panes.append(pane)
	for g in GROUPS.get(room_id, []):
		var group: Dictionary = (g as Dictionary).duplicate()
		group.merge({"alpha": 0.0, "x": NAN, "armed": 0.0, "approach": 0.0, "cooldown": 0.0, "leaving": false, "seen": 0.0})
		_groups.append(group)
	_snap_phase()
	visibility_changed.connect(_on_visibility_changed)


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		_history.clear()
		_last_x = NAN
		_still = 0.0
		_glass_time = 0.0
		_snap_phase()
		for g in _groups:
			g["alpha"] = 0.0
			g["leaving"] = false
			g["cooldown"] = 0.0
			g["approach"] = 0.0
			g["armed"] = 0.0


## Odaya girişte geçiş oynatılmaz; yansıma ya vardır ya yoktur.
func _snap_phase() -> void:
	var gone := is_reflection_absent()
	phase = Phase.ABSENT if gone else Phase.PRESENT
	strength = 0.0 if gone else 1.0
	_phase_time = 0.0
	_saw_vanish = false


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	_clock += delta
	_advance_phase(delta)
	_record(player)
	_track_stillness(player, delta)
	for g in _groups:
		_update_group(g, player, delta)
	for pane in _panes:
		_canvas(String(pane["layer"])).queue_redraw()
	_maybe_speak(player, delta)


func _advance_phase(delta: float) -> void:
	var gone := is_reflection_absent()
	_phase_time += delta
	match phase:
		Phase.PRESENT:
			strength = 1.0
			if gone:
				_saw_vanish = is_reflection_on_glass()
				_set_phase(Phase.FROZEN)
		Phase.FROZEN:
			if _phase_time >= FREEZE_TIME:
				_set_phase(Phase.FADING)
		Phase.FADING:
			strength = maxf(0.0, strength - delta / FADE_TIME)
			if strength <= 0.0:
				_set_phase(Phase.ABSENT)
		Phase.ABSENT:
			strength = 0.0
			if not gone:
				_history.clear()
				_set_phase(Phase.RETURNING)
		Phase.RETURNING:
			strength = minf(1.0, strength + delta / RETURN_TIME)
			if gone:
				_set_phase(Phase.FROZEN)
			elif strength >= 1.0:
				_set_phase(Phase.PRESENT)


func _set_phase(p: Phase) -> void:
	phase = p
	_phase_time = 0.0


## Lanet arttıkça yansıma daha geç gelir.
func reflection_delay() -> float:
	return lerpf(DELAY_MIN, DELAY_MAX, clampf(CurseManager.curse / VANISH_CURSE, 0.0, 1.0))


func _record(player: Node2D) -> void:
	if phase in [Phase.FROZEN, Phase.FADING, Phase.ABSENT]:
		return ## Son kare camda donar.
	var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite and sprite.sprite_frames and player.visible and sprite.visible \
			and sprite.sprite_frames.has_animation(sprite.animation):
		var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if tex:
			_history.append({"t": _clock, "pos": to_local(player.global_position), "flip": sprite.flip_h, "tex": tex, "a": sprite.modulate.a * player.modulate.a})
	elif not _history.is_empty():
		_history.clear()
	if _history.is_empty():
		_shown = {}
		return
	var wanted := _clock - reflection_delay()
	while _history.size() > 1 and float(_history[1]["t"]) <= wanted:
		_history.pop_front()
	_shown = _history[0]


func _track_stillness(player: Node2D, delta: float) -> void:
	var x := player.global_position.x
	if is_nan(_last_x) or UiGate.current_layer() != UiGate.Layer.NONE:
		_still = 0.0
	elif absf(x - _last_x) > 0.4:
		_still = 0.0
	else:
		_still += delta


## --- Yerleşim ---

func _canvas(layer_name: String) -> Node2D:
	if _canvases.has(layer_name):
		return _canvases[layer_name]
	var c := Node2D.new()
	c.name = "Glass" + layer_name
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var layer := get_parent().get_node_or_null(layer_name) as CanvasItem
	c.z_index = layer.z_index if layer else -7 ## Aynı derinlik, ağaçta sonra: resmin üstünde, öndeki her şeyin altında.
	add_child(c)
	c.draw.connect(_draw_layer.bind(layer_name, c))
	_canvases[layer_name] = c
	return c


func view_rect() -> Rect2:
	var inv := get_viewport().get_canvas_transform().affine_inverse()
	return inv * get_viewport().get_visible_rect()


## Camın görünen kopyalarının sol üst köşeleri (parallax 640 pikselde bir tekrarlar).
func pane_origins(pane: Dictionary) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var layer := get_parent().get_node_or_null(String(pane["layer"])) as CanvasItem
	if layer == null or not layer.visible:
		return out
	var base := Vector2.ZERO
	for child in layer.get_children():
		if child is Sprite2D:
			if not (child as Sprite2D).visible:
				return out
			base = (child as Sprite2D).global_position
			break
	var view := view_rect()
	var first := floorf((view.position.x - base.x) / TILE_W) - 1.0
	for k in 4:
		var origin := base + Vector2((first + k) * TILE_W, 0)
		var cx := origin.x + float(pane["center"])
		if cx > view.position.x - 80.0 and cx < view.end.x + 80.0:
			out.append(origin)
	return out


func _reflection_quad(pane: Dictionary, origin: Vector2) -> Rect2:
	var tex := _shown["tex"] as Texture2D
	var size := tex.get_size() * float(pane["scale"])
	var pos: Vector2 = _shown["pos"]
	var cx := origin.x + float(pane["center"])
	var x := cx + (pos.x - cx) * float(pane["follow"])
	var foot := origin.y + float(pane["foot"]) + minf(0.0, pos.y - FLOOR_Y) * float(pane["scale"])
	return Rect2(Vector2(x - size.x * 0.5, foot - size.y * FOOT_RATIO), size)


## Çizilen her parça: camla kesilmiş çokgenler. Denetim de bunu okur.
func clip_to_glass(pane: Dictionary, origin: Vector2, quad: Rect2) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var glass := PackedVector2Array()
	for p in pane["poly"] as PackedVector2Array:
		glass.append(p + origin)
	var box := PackedVector2Array([quad.position, Vector2(quad.end.x, quad.position.y), quad.end, Vector2(quad.position.x, quad.end.y)])
	for part in Geometry2D.intersect_polygons(box, glass):
		if part.size() >= 3 and _area(part) > 2.0:
			out.append(part)
	return out


static func _area(poly: PackedVector2Array) -> float:
	var sum := 0.0
	for i in poly.size():
		sum += poly[i].cross(poly[(i + 1) % poly.size()])
	return absf(sum) * 0.5


## Yansımanın gövdesi (karenin orta şeridi) şu an bir camda mı?
func is_reflection_on_glass() -> bool:
	if _shown.is_empty():
		return false
	for pane in _panes:
		for origin in pane_origins(pane):
			var q := _reflection_quad(pane, origin)
			var body := Rect2(q.position.x + q.size.x * 0.38, q.position.y + q.size.y * 0.4, q.size.x * 0.24, q.size.y * 0.5)
			for part in clip_to_glass(pane, origin, body):
				if _area(part) > body.get_area() * 0.45:
					return true
	return false


func _draw_layer(layer_name: String, canvas: Node2D) -> void:
	for i in _panes.size():
		var pane: Dictionary = _panes[i]
		if String(pane["layer"]) != layer_name:
			continue
		for origin in pane_origins(pane):
			_draw_dwellers(i, pane, origin, canvas)
			if strength > 0.0 and not _shown.is_empty():
				var tint := TINT
				tint.a = REFLECTION_ALPHA * strength * float(_shown["a"])
				_draw_clipped(canvas, pane, origin, _shown["tex"], _reflection_quad(pane, origin), bool(_shown["flip"]), tint)


func _draw_clipped(canvas: Node2D, pane: Dictionary, origin: Vector2, tex: Texture2D, quad: Rect2, flip: bool, tint: Color) -> void:
	for part in clip_to_glass(pane, origin, quad):
		var uvs := PackedVector2Array()
		for p in part:
			var uv := (p - quad.position) / quad.size
			uvs.append(Vector2(1.0 - uv.x if flip else uv.x, uv.y))
		canvas.draw_polygon(part, PackedColorArray([tint]), uvs, tex)


## --- Camda kalanlar ---

func _member_x(member: Array, origin: Vector2) -> float:
	return origin.x + float(_panes[int(member[0])]["center"]) + float(member[1])


func _draw_dwellers(index: int, pane: Dictionary, origin: Vector2, canvas: Node2D) -> void:
	for g in _groups:
		var alpha := float(g["alpha"])
		if alpha <= 0.0:
			continue
		## Kümenin üyeleri aynı katmandadır; yalnız kümenin durduğu 640'lık kopyada çizilir.
		if not is_equal_approx(_anchor_near(g, float(g["x"])), _member_x(g["members"][0], origin)):
			continue
		for m in g["members"]:
			if int(m[0]) != index:
				continue
			var tex := Dwellers.texture(m[2])
			## Çekilirken bir adım geriler: küçülür ve silinir.
			var s := float(m[3]) * (lerpf(0.88, 1.0, alpha) if bool(g["leaving"]) else 1.0)
			var size := tex.get_size() * s
			var foot := origin.y + float(pane["foot"]) - (float(m[3]) - s) * 30.0
			var x := _member_x(m, origin)
			var tint := DWELLER_TINT
			tint.a = alpha * (DWELLER_ALPHA_CURSED if _absent else DWELLER_ALPHA)
			_draw_clipped(canvas, pane, origin, tex, Rect2(Vector2(x - size.x * 0.5, foot - size.y), size), false, tint)


## Kümenin `x`e en yakın kopyasının güncel konumu; görünürde yoksa NAN.
func _anchor_near(g: Dictionary, x: float) -> float:
	var member: Array = g["members"][0]
	var best := NAN
	for origin in pane_origins(_panes[int(member[0])]):
		var mx := _member_x(member, origin)
		if is_nan(best) or absf(mx - x) < absf(best - x):
			best = mx
	return best


func _update_group(g: Dictionary, player: Node2D, delta: float) -> void:
	var px := player.global_position.x
	var alpha := float(g["alpha"])
	g["cooldown"] = maxf(0.0, float(g["cooldown"]) - delta)
	g["x"] = _anchor_near(g, px if alpha <= 0.0 or is_nan(float(g["x"])) else float(g["x"]))
	if is_nan(float(g["x"])):
		g["alpha"] = 0.0
		g["armed"] = 0.0
		return
	var offset := float(g["x"]) - px
	var facing := float(player.call("get_facing")) if player.has_method("get_facing") else 1.0
	var moved := 0.0 if is_nan(_last_x) else px - _last_x
	var looking := signf(facing) == signf(offset)
	var in_band := absf(offset) >= float(g["near"]) and absf(offset) <= float(g["far"])
	## Kendisine doğru yürünürse çekilir; uzaklaşmak sayacı sıfırlar.
	if moved * signf(offset) > 0.0:
		g["approach"] = float(g["approach"]) + absf(moved)
	elif absf(moved) > 0.0:
		g["approach"] = 0.0
	var rule_ok := false
	match String(g["rule"]):
		"still":
			rule_ok = _still >= float(g.get("wait", STILL_TIME)) or (alpha > 0.0 and float(g["approach"]) < APPROACH_LIMIT)
		"away":
			g["armed"] = float(g["armed"]) + delta if not looking else maxf(0.0, minf(float(g["armed"]), AWAY_TIME * 2.0) - delta)
			rule_ok = float(g["armed"]) >= AWAY_TIME
		"edge":
			rule_ok = true
	if not in_band or float(g["approach"]) >= APPROACH_LIMIT:
		rule_ok = false
	if rule_ok and not bool(g["leaving"]) and float(g["cooldown"]) <= 0.0:
		g["alpha"] = minf(1.0, alpha + delta / APPEAR_TIME)
	elif alpha > 0.0:
		g["leaving"] = true
		g["alpha"] = maxf(0.0, alpha - delta / WITHDRAW_TIME)
		if float(g["alpha"]) <= 0.0:
			g["leaving"] = false
			g["cooldown"] = COOLDOWN
			g["approach"] = 0.0
			g["armed"] = 0.0
	elif float(g["cooldown"]) <= 0.0 and moved == 0.0:
		g["approach"] = 0.0
	if float(g["alpha"]) > 0.6:
		g["seen"] = float(g["seen"]) + delta
		if float(g["seen"]) > 0.8:
			GameState.player_progress_knowledge[Talk.SEEN_DWELLER] = true


## --- Söz ---

func _maybe_speak(player: Node2D, delta: float) -> void:
	_last_x = player.global_position.x
	if UiGate.current_layer() != UiGate.Layer.NONE or DialogueManager.is_open or CurseManager.possessing:
		_glass_time = 0.0
		return
	if RoomManager.get_active_room_id() != room_id:
		return
	if player.has_method("is_airborne") and player.is_airborne():
		return
	var know := GameState.player_progress_knowledge
	_glass_time = _glass_time + delta if is_reflection_on_glass() or (phase == Phase.ABSENT and _faces_glass(player)) else 0.0
	if phase == Phase.ABSENT and not bool(know.get("mirror_vanish_seen", false)):
		if _saw_vanish and _phase_time > 0.3:
			know["mirror_vanish_seen"] = true
			DialogueManager.whisper("Noroi", "Camdaki yansımam durdu, sonra silinip gitti.")
			return
		## Silinmeyi izleyen oyuncuda _glass_time çoktan dolmuştur; bu cümle yalnız sonradan gelene.
		if not _saw_vanish and _glass_time > 1.2:
			know["mirror_vanish_seen"] = true
			DialogueManager.whisper("Noroi", "Camın önündeyim ama yansımam yok.")
			return
	if phase == Phase.PRESENT and _glass_time > 0.4 and bool(know.get("mirror_vanish_seen", false)) and not bool(know.get("mirror_return_seen", false)):
		know["mirror_return_seen"] = true
		DialogueManager.whisper("Noroi", "Yansımam geri geldi.")
		return
	if room_id not in Talk.GLASS_ROOMS or Talk.is_said(String(room_id)) or _still < TALK_STILL_TIME:
		return
	## 1927'de söz, dokuz kişi camda belirince başlar; öbür odalarda cam önünde beklemek yeter.
	if room_id == &"mirrors_1927":
		if _groups.is_empty() or float(_groups[0]["alpha"]) < 0.85:
			return
	elif _glass_time < 0.6:
		return
	Talk.play(String(room_id), is_reflection_absent())


## Yansıma yokken de "cam önünde" sayılacak yer: gövde bir camın hizasında.
func _faces_glass(player: Node2D) -> bool:
	for pane in _panes:
		for origin in pane_origins(pane):
			var half := 30.0 / float(pane["follow"]) if float(pane["follow"]) < 1.0 else 45.0
			if absf(origin.x + float(pane["center"]) - player.global_position.x) < half:
				return true
	return false
