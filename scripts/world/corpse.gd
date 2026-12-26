extends AnimatableBody2D
## Fiziksel ceset — Echo + taşıma/ağırlık bulmacası (mobil: Etkileş).
## Yankıdan sonra Etkileş bedeni kucaklar; tekrar Etkileş yere bırakır (boşluklardan atlayarak taşınır).

@export var corpse_id: String = ""
@export var echo_id: StringName = &""
@export var weight: int = 1
@export var usable_for_puzzle: bool = true
@export var push_step: float = 36.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var flower: Sprite2D = $Flower
@onready var interact: Area2D = $InteractArea

var _data: Dictionary = {}
var _echo_done: bool = false
var _pushing: bool = false
## Taşıyan oyuncu (null = yerde). Taşınırken çarpışma kapalı, ağırlık 0.
var _carrier: Node2D = null
## Taşıyan son kez sağlam zemindeyken bedenin bırakılacağı yer (ölüm/oda değişiminde buraya düşer).
var _last_safe: Vector2 = Vector2.ZERO
const CARRY_OFFSET := Vector2(10, -24)
## Atılırken beden pelerinin içine gömülmesin: biraz daha önde ve alçakta.
const CARRY_DASH_OFFSET := Vector2(14, -14)
## Taşınan beden fildişi pelerinden ayrışsın diye hafif soğuk/koyu ton; bırakınca WHITE.
const CARRY_TINT := Color(0.86, 0.84, 0.90, 1.0)
## body_echo dokusunun zemine oturan ofseti; taşırken koşu adımıyla ±1 px salınır (yalnız görsel).
const SPRITE_OFFSET := Vector2(0, -15)
## carry_run kolları gövdeyle birlikte hücrede geriye alındı (kol merkezi x: carry_idle 48.6 → carry_run 42.6);
## beden aynı kavramada kalsın diye çizimi yüz yönünün tersine 6 px kayar. Çarpışma ve bırakma noktası aynıdır.
const CARRY_RUN_GRIP_X := -6.0
const BODY_ECHO_PATH := "res://assets/props/body_echo.png"
const BODY_CARRIED_PATH := "res://assets/props/body_carried.png"
static var _body_echo_tex: Texture2D = null
static var _body_carried_tex: Texture2D = null
var is_anchored: bool = false
var _stepped: bool = false
var _land_fx_ms: int = -4000


func _ready() -> void:
	add_to_group("corpse")
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = false
	## Yürüyerek içinden geçilir; üstüne basılabilir (geçiş asla tıkanmaz).
	var cs := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs:
		## Fizik flush'ı sırasında (ör. çukur ölümünde) oluşturulabilir: ertelenmiş atama (M-P1-08).
		cs.set_deferred("one_way_collision", true)
		cs.set_deferred("one_way_collision_margin", 8.0)
	if interact:
		interact.collision_layer = 8
		interact.collision_mask = 0
		interact.set_deferred("monitoring", false)
		interact.set_deferred("monitorable", true)
	if not DeathManager.death_started.is_connected(_on_death_started):
		DeathManager.death_started.connect(_on_death_started)
	if not RoomManager.room_changed.is_connected(_on_room_changed):
		RoomManager.room_changed.connect(_on_room_changed)


func setup_from_data(data: Dictionary) -> void:
	_data = data
	corpse_id = String(data.get("id", ""))
	echo_id = StringName(String(data.get("echo_id", "echo_%s" % corpse_id)))
	weight = int(data.get("weight", 1))
	usable_for_puzzle = bool(data.get("usable_for_puzzle", true))
	var raw_pos: Variant = data.get("position", {"x": 0, "y": 0})
	if raw_pos is Vector2:
		global_position = raw_pos
	elif raw_pos is Dictionary:
		global_position = Vector2(float(raw_pos.get("x", 0)), float(raw_pos.get("y", 0)))
	else:
		global_position = Vector2.ZERO
	is_anchored = bool(data.get("anchored", false)) or bool(data.get("anchoring", false))
	_anchor_plate = StringName(String(data.get("anchor_plate", "")))
	var seen: Array = GameState.player_progress_knowledge.get("echoes_seen", [])
	_echo_done = seen.has(String(echo_id))
	if sprite:
		_apply_body_texture(false)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		## Ayak hizası: body_echo dokusu zemine oturur (−20 havada asılı duruyordu).
		sprite.offset = SPRITE_OFFSET
		## Noroi hangi yöne bakarken düştüyse beden de o yöne yatar.
		sprite.flip_h = float(data.get("facing", 1.0)) < 0.0
		sprite.visible = not _is_bridge_plank_held()
	## Köprüye yerleşmiş beden kalasla çizilir; arkasındaki yuvarlak hale Noroi'yi bastırıyordu.
	## Dokunma alanı ve etiket InteractGlow'da aynen kalır.
	set_meta(&"suppress_halo", _is_bridge_plank_held())
	if flower:
		flower.texture = load("res://assets/props/red_flower.png")
		flower.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		flower.position = FLOWER_POS
	refresh_flower()
	_setup_lantern(bool(data.get("has_flower", false)))
	_hold_until_collapse_ends()


## Yeni ölümde ceset kaydı (record_corpse_at) DYING başında yapılır; Noroi'nin çöküş
## animasyonu bitene kadar beden görünmez kalır, yoksa iki Noroi üst üste görünür.
func _hold_until_collapse_ends() -> void:
	if sprite == null:
		return
	if DeathManager == null or int(DeathManager.phase) != int(DeathManager.Phase.DYING):
		return
	if int(_data.get("life_index", -1)) != int(GameState.player_progress_knowledge.get("deaths", -2)):
		return
	sprite.visible = false
	if not DeathManager.phase_changed.is_connected(_on_collapse_phase_changed):
		DeathManager.phase_changed.connect(_on_collapse_phase_changed)


func _on_collapse_phase_changed(p: int) -> void:
	## Oda değişince ceset ağaçtan çıkmış olabilir; sinyal yine de gelirse yalnız bağı kopar.
	if not is_inside_tree():
		if DeathManager.phase_changed.is_connected(_on_collapse_phase_changed):
			DeathManager.phase_changed.disconnect(_on_collapse_phase_changed)
		return
	if p == int(DeathManager.Phase.DYING):
		return
	if DeathManager.phase_changed.is_connected(_on_collapse_phase_changed):
		DeathManager.phase_changed.disconnect(_on_collapse_phase_changed)
	if sprite:
		sprite.visible = not _is_bridge_plank_held()


func refresh_flower() -> void:
	if not flower:
		return
	var lantern := bool(_data.get("has_flower", false))
	flower.visible = lantern or bool(_data.get("mourn_flower", false))
	flower.scale = FLOWER_SCALE if lantern else FLOWER_SCALE * 0.7
	flower.modulate = Color.WHITE if lantern else Color(0.72, 0.58, 0.64, 0.85)


func on_interact(by: Node) -> void:
	if DialogueManager.is_open:
		DialogueManager.advance()
		return
	## Oyunun ilk ceset karşılaşması: Noroi kendi bedenini tanır.
	GameState.set_story_flag(&"first_corpse_discovered")
	if not bool(GameState.player_progress_knowledge.get("first_corpse_line_seen", false)):
		GameState.player_progress_knowledge["first_corpse_line_seen"] = true
		DialogueManager.say("Noroi", "Bu pelerin… bu benim.")
		DialogueManager.say("Noroi", "Hâlâ soğumamış bile.")
	# İlk etkileşim: Echo (oyuncu bilgisi).
	if not _echo_done:
		_echo_done = true
		var eid := _resolve_echo_id()
		_spawn_ghost()
		var ok: bool = await EchoManager.play_echo(eid)
		## İptal / ölüm / ele geçirilme: yankı tamamlanmadı → bir sonraki etkileşimde yeniden oynar (M-P1-13).
		if not ok or not is_inside_tree() or DeathManager.is_dying or CurseManager.possessing:
			_echo_done = false
			return
		## Kalıcılık: bu cesedin yankısı bitti (yükleyince tekrar oynamasın; setup_from_data echoes_seen okur).
		var seen_now: Array = GameState.player_progress_knowledge.get("echoes_seen", [])
		if not seen_now.has(String(echo_id)):
			seen_now.append(String(echo_id))
		DialogueManager.say("Noroi", "Kendi ağırlığım… yine de taşıyabilirim.")
		return
	# Taşınıyorsa: bırak.
	if is_carried():
		drop()
		return
	# Oyuncu: kucakla (atlayarak boşluklardan geçirilebilir).
	if by and by.has_method("set_carrying"):
		pick_up(by as Node2D)
		return
	# Oyuncu olmayan çağıran (test/eski yol): baktığı yöne it.
	var dir := 1.0
	if by and by.has_method("get_facing"):
		dir = float(by.get_facing())
	elif by:
		dir = signf(by.global_position.x - global_position.x) * -1.0
		if dir == 0.0:
			dir = 1.0
	_push(dir, by)


func is_carried() -> bool:
	return _carrier != null and is_instance_valid(_carrier)


func pick_up(by: Node2D) -> void:
	if is_carried() or _pushing:
		return
	if not usable_for_puzzle:
		DialogueManager.say("Noroi", "Bu beden yerinden kalkmıyor.")
		return
	if by.has_method("is_carrying") and by.is_carrying():
		return
	_carrier = by
	_last_safe = global_position
	_ground = null
	_fall_v = 0.0
	collision_layer = 0
	z_index = 3
	_apply_body_texture(true)
	by.set_carrying(self)
	sync_carried_pose()
	_recompute_plates()
	_spawn_dust(1.0)
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"corpse_drag")
	if not bool(GameState.player_progress_knowledge.get("carry_hint_seen", false)):
		GameState.player_progress_knowledge["carry_hint_seen"] = true
		DialogueManager.whisper("Noroi", "Bedeni kucakladım. Zıplayabilirim; Etkileş ile bırakırım.")


## Taşıyanın önündeki zemine bırakır; boşluk varsa ayak altına, o da yoksa son sağlam noktaya.
func drop() -> void:
	if not is_carried():
		return
	var by := _carrier
	var facing := 1.0
	if by.has_method("get_facing"):
		facing = float(by.get_facing())
	var bounds := RoomManager.get_room_bounds(RoomManager.get_active_room_id())
	var spot := _last_safe
	for x: float in [by.global_position.x + facing * 20.0, by.global_position.x]:
		var cx := clampf(x, bounds.position.x + 40.0, bounds.end.x - 40.0) if bounds.size.x > 0.0 else x
		cx = _drop_x_before_wall(by, cx)
		var y = _floor_y_at(cx, by.global_position.y)
		if y != null:
			spot = Vector2(cx, float(y))
			break
	_release(spot)


func _drop_x_before_wall(by: Node2D, drop_x: float) -> float:
	var start := by.global_position + Vector2(0, -14)
	var direction := signf(drop_x - start.x)
	var space := get_world_2d().direct_space_state
	if direction == 0.0 or space == null:
		return drop_x
	var ray := PhysicsRayQueryParameters2D.create(start, Vector2(drop_x, start.y), 1)
	var excluded := _ground_exclude().duplicate()
	if by is CollisionObject2D and not excluded.has(by.get_rid()):
		excluded.append(by.get_rid())
	ray.exclude = excluded
	ray.hit_from_inside = true
	var hit := space.intersect_ray(ray)
	if hit.is_empty():
		return drop_x
	var hit_position: Vector2 = hit["position"]
	var distance := maxf(0.0, absf(hit_position.x - start.x) - 8.0)
	return start.x + direction * distance


func _release(at: Vector2) -> void:
	var by := _carrier
	_carrier = null
	global_position = at
	_fall_v = 0.0
	_airborne = false
	_ground = null
	rotation = 0.0
	if by and is_instance_valid(by) and by.has_method("get_facing"):
		_data["facing"] = float(by.get_facing())
	if sprite:
		_apply_body_texture(false)
		sprite.flip_h = float(_data.get("facing", 1.0)) < 0.0
		sprite.offset = SPRITE_OFFSET
		sprite.self_modulate = Color.WHITE
	collision_layer = 1
	z_index = 0
	if by and is_instance_valid(by) and by.has_method("set_carrying"):
		by.set_carrying(null)
	_spawn_dust(1.0)
	_persist_position()


## Zemin (katman 1, cesetler hariç) yüzeyinin y'si; yoksa null.
func _floor_y_at(x: float, ref_y: float) -> Variant:
	var space := get_world_2d().direct_space_state
	if space == null:
		return null
	var q := PhysicsRayQueryParameters2D.create(Vector2(x, ref_y - 24.0), Vector2(x, ref_y + 40.0), 1)
	var ex: Array[RID] = [get_rid()]
	for c in get_tree().get_nodes_in_group("corpse"):
		if c is CollisionObject2D:
			ex.append((c as CollisionObject2D).get_rid())
	q.exclude = ex
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return null
	return (hit["position"] as Vector2).y


func _physics_process(delta: float) -> void:
	if _carrier == null:
		_apply_gravity(delta)
		_poll_step()
		return
	_stepped = false
	if not is_instance_valid(_carrier):
		_carrier = null
		_release(_last_safe)
		return
	## Yedek: oyuncu kendi move_and_slide'ından sonra zaten eşitler; başka taşıyıcı için burası yeter.
	sync_carried_pose()


## Taşınan bedeni taşıyana kilitler (konum, yön, salınım, ton). Oyuncu bunu kendi hareketinden SONRA
## çağırır; beden bir fizik karesi geriden gelmez. Aynı karede tekrar çağrılması zararsızdır.
func sync_carried_pose() -> void:
	if not is_carried():
		return
	var facing := 1.0
	if _carrier.has_method("get_facing"):
		facing = float(_carrier.get_facing())
	var dashing: bool = _carrier.has_method("is_dashing") and bool(_carrier.is_dashing())
	var off := CARRY_DASH_OFFSET if dashing else CARRY_OFFSET
	global_position = _carrier.global_position + Vector2(off.x * facing, off.y)
	if sprite:
		_apply_body_texture(true)
		sprite.self_modulate = CARRY_TINT
		sprite.flip_h = facing < 0.0
		sprite.offset = SPRITE_OFFSET + Vector2(_carry_grip_x(facing), _carry_bob())
	if _carrier is CharacterBody2D and (_carrier as CharacterBody2D).is_on_floor():
		var fy = _floor_y_at(_carrier.global_position.x, _carrier.global_position.y)
		if fy != null:
			_last_safe = Vector2(_carrier.global_position.x, float(fy))
			_store_position(_last_safe)


## Taşınan bedenin yatay çizim kayması: carry_run kavraması + taşıyanın dönüş yumuşatması (sprite.offset.x).
func _carry_grip_x(facing: float) -> float:
	if not is_instance_valid(_carrier) or not "sprite" in _carrier:
		return 0.0
	var body := _carrier.get("sprite") as AnimatedSprite2D
	if body == null or body.animation != &"carry_run":
		return 0.0
	return CARRY_RUN_GRIP_X * facing + body.offset.x


## Taşıyanın carry_run headY eğrisine (Noroi V3: f0/f4 dip=17/16, f2/f6 tepe=13) 1-kare ağırlık gecikmeli görsel salınım:
## (f1, f5) +1 px, (f3, f7) −1 px; _release() içinde SPRITE_OFFSET (0, -15) değerine sıfırlanır.
## Konum, çarpışma ve bırakma noktası etkilenmez; sprite'ı olmayan taşıyıcıda 0.
func _carry_bob() -> float:
	if not is_instance_valid(_carrier) or not "sprite" in _carrier:
		return 0.0
	var body := _carrier.get("sprite") as AnimatedSprite2D
	if body == null or body.animation != &"carry_run":
		return 0.0
	match body.frame:
		1, 5:
			return 1.0
		3, 7:
			return -1.0
	return 0.0


## --- Yer çekimi + hareketli zemin ---
## Yerdeki beden düşer, bir yüzeye (zemin, platform, sal, taş) oturur; zemin hareket ederse onunla gider.
## Köprü bedeni (diken tutuyor) sabittir. Düşüp kaybolursa son oturduğu yere döner.
const GRAVITY := 980.0
const MAX_FALL_SPEED := 560.0
const PROBE_UP := 20.0
const FOOT_OFFSETS := [-10.0, 0.0, 10.0]
var _fall_v: float = 0.0
var _airborne: bool = false
var _ground: Node2D = null
var _ground_prev: Vector2 = Vector2.ZERO
var _rest_pos: Vector2 = Vector2.ZERO
var _has_rest: bool = false
var _fall_from: Vector2 = Vector2.ZERO
var _exclude: Array[RID] = []
var _exclude_age: int = 999


func _apply_gravity(delta: float) -> void:
	if _pushing or not is_inside_tree() or _is_bridge_held():
		_ground = null
		_fall_v = 0.0
		return
	## 1) Taşıyan zemin hareket ettiyse (sal, taş) onunla birlikte kay.
	if _ground != null:
		if is_instance_valid(_ground) and _ground.is_inside_tree():
			var d := _ground.global_position - _ground_prev
			if d.length_squared() > 0.0001:
				global_position += d
			_ground_prev = _ground.global_position
		else:
			_ground = null
	## 2) Ayak altını yokla.
	var step := maxf(_fall_v * delta, 0.0) + 2.0
	var hit := _probe_ground(global_position, step)
	if not hit.is_empty():
		var gy: float = hit["y"]
		var moved := absf(gy - global_position.y) > 0.25
		global_position.y = gy
		_fall_v = 0.0
		var col: Node2D = hit["collider"] as Node2D
		if col != _ground:
			_ground = col
			_ground_prev = col.global_position if col else Vector2.ZERO
		if _airborne:
			_airborne = false
			_spawn_dust(1.0)
			_persist_position()
		elif moved:
			_store_position(global_position)
		_rest_pos = global_position
		_has_rest = true
		return
	## 3) Boşlukta: düş.
	if not _airborne:
		_airborne = true
		_fall_from = global_position
	_ground = null
	_fall_v = minf(_fall_v + GRAVITY * delta, MAX_FALL_SPEED)
	global_position.y += _fall_v * delta
	var bounds := RoomManager.get_room_bounds(StringName(String(_data.get("room", ""))))
	var floor_limit := (bounds.end.y + 48.0) if bounds.size.y > 0.0 else (_fall_from.y + 900.0)
	if global_position.y > floor_limit:
		_recover_from_fall(bounds)


## Düşüp oda dışına çıkan beden: son oturduğu yere ya da en yakın sağlam zemine döner.
func _recover_from_fall(bounds: Rect2) -> void:
	_fall_v = 0.0
	_airborne = false
	var target := _rest_pos if _has_rest else Vector2.ZERO
	if not _has_rest:
		var top := (bounds.position.y if bounds.size.y > 0.0 else _fall_from.y - 200.0)
		for i in 24:
			var off := floorf((i + 1) / 2.0) * 24.0 * (1.0 if i % 2 == 0 else -1.0)
			var x := _fall_from.x + off
			var y = _surface_between(x, maxf(top, _fall_from.y - 80.0), _fall_from.y + 120.0)
			if y != null:
				target = Vector2(x, float(y))
				break
	if target == Vector2.ZERO:
		target = _fall_from
	global_position = target
	_persist_position()


func _is_bridge_held() -> bool:
	if not is_anchored or _anchor_plate == &"":
		return false
	for t in get_tree().get_nodes_in_group("blood_thorn"):
		if bool(t.get("hold_corpse")) and StringName(String(t.get("hold_id"))) == _anchor_plate:
			return true
	return false


func _is_bridge_plank_held() -> bool:
	if not is_anchored or _anchor_plate == &"":
		return false
	if is_inside_tree():
		var matched := false
		for t in get_tree().get_nodes_in_group("blood_thorn"):
			if bool(t.get("hold_corpse")) and StringName(String(t.get("hold_id"))) == _anchor_plate:
				matched = true
				if float(t.get("bridge_plank_width")) > 0.0:
					return true
		if matched:
			return false
	return _anchor_plate == &"corpse_bridge"


func _ground_exclude() -> Array[RID]:
	_exclude_age += 1
	if _exclude_age < 30 and not _exclude.is_empty():
		return _exclude
	_exclude_age = 0
	_exclude = [get_rid()]
	for c in get_tree().get_nodes_in_group("corpse"):
		if c is CollisionObject2D and c != self:
			_exclude.append((c as CollisionObject2D).get_rid())
	for p in get_tree().get_nodes_in_group("player"):
		if p is CollisionObject2D:
			_exclude.append((p as CollisionObject2D).get_rid())
	return _exclude


## Ayaklar (sol/orta/sağ) altındaki en yüksek yüzey; [y, collider] ya da boş.
func _probe_ground(at: Vector2, down: float) -> Dictionary:
	var space := get_world_2d().direct_space_state
	if space == null:
		return {}
	var best: Dictionary = {}
	for ox: float in FOOT_OFFSETS:
		var q := PhysicsRayQueryParameters2D.create(Vector2(at.x + ox, at.y - PROBE_UP), Vector2(at.x + ox, at.y + down), 1)
		q.exclude = _ground_exclude()
		var hit: Dictionary = space.intersect_ray(q)
		if hit.is_empty():
			continue
		var col: Object = hit.get("collider")
		if col is CharacterBody2D:
			continue
		var y: float = (hit["position"] as Vector2).y
		if best.is_empty() or y < float(best["y"]):
			best = {"y": y, "collider": col}
	return best


func _surface_between(x: float, y0: float, y1: float) -> Variant:
	var space := get_world_2d().direct_space_state
	if space == null:
		return null
	var q := PhysicsRayQueryParameters2D.create(Vector2(x, y0), Vector2(x, y1), 1)
	q.exclude = _ground_exclude()
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty() or hit.get("collider") is CharacterBody2D:
		return null
	return (hit["position"] as Vector2).y


## Ölüm/oda değişimi: beden son sağlam noktaya düşer (boşlukta kaybolmaz).
func _on_death_started(_reason: StringName) -> void:
	if is_carried():
		_release(_last_safe)


func _on_room_changed(_from: StringName, _to: StringName) -> void:
	if _carrier != null:
		var by := _carrier
		_carrier = null
		if sprite:
			_apply_body_texture(false)
			sprite.offset = SPRITE_OFFSET
			sprite.self_modulate = Color.WHITE
		_store_position(_last_safe)
		if is_instance_valid(by) and by.has_method("set_carrying"):
			by.set_carrying(null)


func _apply_body_texture(carried: bool) -> void:
	if sprite == null:
		return
	var tex: Texture2D = null
	if carried and ResourceLoader.exists(BODY_CARRIED_PATH):
		if _body_carried_tex == null:
			_body_carried_tex = load(BODY_CARRIED_PATH) as Texture2D
		tex = _body_carried_tex
	if tex == null:
		if _body_echo_tex == null and ResourceLoader.exists(BODY_ECHO_PATH):
			_body_echo_tex = load(BODY_ECHO_PATH) as Texture2D
		tex = _body_echo_tex
	if tex != null and sprite.texture != tex:
		sprite.texture = tex


func _exit_tree() -> void:
	if DeathManager != null and DeathManager.phase_changed.is_connected(_on_collapse_phase_changed):
		DeathManager.phase_changed.disconnect(_on_collapse_phase_changed)
	if _carrier != null and is_instance_valid(_carrier) and _carrier.has_method("set_carrying"):
		if _carrier.get("_carried") == self:
			_carrier.set_carrying(null)
	_carrier = null


func _push(dir: float, by_node: Node = null) -> void:
	if not usable_for_puzzle or _pushing:
		return
	var bounds: Rect2 = RoomManager.get_active_room_bounds()
	if bounds.size.x <= 0.0 and _data.has("room"):
		bounds = RoomManager.get_room_bounds(StringName(_data.get("room", "")))
	if bounds.size.x <= 0.0:
		bounds = Rect2(0, 0, 640.0, 360.0)
	var min_x: float = bounds.position.x + 32.0
	var max_x: float = bounds.position.x + bounds.size.x - 32.0
	var raw_target_x := clampf(global_position.x + dir * push_step, min_x, max_x)
	if absf(raw_target_x - global_position.x) < 0.5:
		DialogueManager.say("Noroi", "Daha ileri gitmiyor.")
		return

	var space := get_world_2d().direct_space_state
	var target_x: float = raw_target_x

	# 1. Yatay Engel Kontrolü (raycast: Duvarlar, Kapılar, Lanet Bariyerleri, Kırılabilir Duvarlar)
	if space != null:
		var ray_start := global_position + Vector2(0, -10.0)
		var ray_end := ray_start + Vector2(dir * (push_step + 14.0), 0.0)
		var q_wall := PhysicsRayQueryParameters2D.create(ray_start, ray_end, 1 | 16 | 32)
		q_wall.exclude = [get_rid()]
		var wall_hit: Dictionary = space.intersect_ray(q_wall)
		if not wall_hit.is_empty():
			var hit_pos: Vector2 = wall_hit["position"]
			var stop_x: float = hit_pos.x - dir * 14.0
			if (dir > 0.0 and stop_x <= global_position.x + 2.0) or (dir < 0.0 and stop_x >= global_position.x - 2.0):
				DialogueManager.say("Noroi", "Önünde duvar var.")
				return
			target_x = minf(target_x, stop_x) if dir > 0.0 else maxf(target_x, stop_x)

		# 2. Zemin / Çukur Kontrolü (Hedef noktanın altında zemin var mı?)
		var q_floor := PhysicsRayQueryParameters2D.create(
			Vector2(target_x, global_position.y - 4.0),
			Vector2(target_x, global_position.y + 24.0),
			1
		)
		q_floor.exclude = [get_rid()]
		var floor_hit: Dictionary = space.intersect_ray(q_floor)
		if floor_hit.is_empty():
			DialogueManager.say("Noroi", "Uçurumun kenarında durdu.")
			return

	if absf(target_x - global_position.x) < 0.5:
		DialogueManager.say("Noroi", "Daha ileri gitmiyor.")
		return

	_pushing = true
	if by_node and by_node.has_method("note_push"):
		by_node.note_push(self)
	_spawn_dust(dir)
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"corpse_drag")
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", target_x, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	_pushing = false
	_persist_position()


## Ceset kendine özgü yankı oynatır: oda + ölüm nedeni + yaşam sayısı.
## 314 kodunu taşıyan yarık yankısı yalnız yarığın olduğu odada (ODA 03) kalan bedende oynar;
## ODA 01 bedeni onu tüketmez, sayı ODA 03'teki ses izinden de her zaman duyulur.
func _resolve_echo_id() -> StringName:
	var seen: Array = GameState.player_progress_knowledge.get("echoes_seen", [])
	var room := String(_data.get("room", "awakening"))
	if room == "awakening_passage" and not seen.has("awakening_rift_echo"):
		return &"awakening_rift_echo"
	EchoManager.register_echo(String(echo_id), _build_echo_entry())
	return echo_id


func _build_echo_entry() -> Dictionary:
	var room := String(_data.get("room", "awakening"))
	var reason := String(_data.get("reason", "unknown"))
	## Ölüm sayacı beden kaydından önce artar: ilk ölümün bedeni life_index 1 = 1. hayat.
	var life := maxi(1, int(_data.get("life_index", 1)))
	var place: String = ROOM_LINES.get(room.get_slice("_", 0), "Taş zemin soğuktu.")
	var cause: String = REASON_LINES.get(reason, "Sonra her şey sustu.")
	return {
		"evidence_id": "ev_%s" % corpse_id,
		"lines": [
			["Yankı", "%d. hayat. %s" % [life, place]],
			["Yankı", cause],
			["Yankı", LIFE_LINES[life % LIFE_LINES.size()]],
		],
		"journal": {
			"section": "izler",
			"title": "%d. hayatın sonu" % life,
			"body": "%s %s Bu beden hâlâ orada." % [place, cause],
			"kind": "evidence",
		},
		"memory_code": "",
	}


const ROOM_LINES := {
	"awakening": "Yatağın yanındaydım; saat hâlâ tıkırdıyordu.",
	"decay": "Duvarları sarmaşık kaplamıştı.",
	"library": "Raflar fısıldıyordu; sayfalar adımı biliyordu.",
	"experiment": "Hücrelerin camı buğuluydu, koridor sessizdi.",
	"mirrors": "Aynadaki ben, benden önce düştü.",
	"core": "Çekirdeğin nabzı göğsümün içindeydi.",
}
const REASON_LINES := {
	"hearts": "Bir darbe daha geldi, dizlerim boşaldı.",
	"hazard": "Ayağımın altı boşaldı, tutunamadım.",
	"curse": "Lanet damarlarımdan yükseldi; ben değildim artık.",
	"keeper": "Silüetin pençesi vurdu ama eli titriyordu.",
	"mercy": "Silüet fısıldadı: Biraz dinlen.",
	"cloud": "Kırmızı sis nefesimi aldı.",
	"thorn": "Kan dikeni avucumu deldi. Bilerek dokundum.",
}
const LIFE_LINES := [
	"Çiçeği kimin bıraktığını göremedim.",
	"Orada yatan benim, nefesim hâlâ burada.",
	"Bedenim kaldı. Yol hâlâ aklımda.",
	"Bir ses, bir dahaki sefere yavaş yürü, dedi.",
]


func _spawn_ghost() -> void:
	if sprite == null:
		return
	if _replay_trail(_data.get("trail", [])):
		return
	var ghost := Sprite2D.new()
	ghost.texture = sprite.texture
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.offset = sprite.offset
	ghost.modulate = Color(0.85, 0.75, 1.0, 0.0)
	ghost.z_index = 4
	add_child(ghost)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.55, 0.35)
	tw.parallel().tween_property(ghost, "position:y", -28.0, 1.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(ghost, "modulate:a", 0.0, 0.8)
	tw.tween_callback(ghost.queue_free)


const TRAIL_STEP := 0.1
## Ölüm çiçeği: küçük, zarif tomurcuk; ceset silueti tamamen görünür kalır.
const FLOWER_SCALE := Vector2(0.32, 0.32)
const FLOWER_POS := Vector2(6, -11)


## Yankı tekrarı: bu bedenin son ~3 saniyesi soluk mor bir Noroi olarak yeniden oynar,
## cesedin üstünde biter ve söner. İz yoksa (eski kayıt) klasik yükselen hayalet.
func _replay_trail(trail: Variant) -> bool:
	if not (trail is Array) or (trail as Array).size() < 4:
		return false
	var frames := load("res://assets/characters/noroi.tres") as SpriteFrames
	if frames == null:
		return false
	var g := AnimatedSprite2D.new()
	g.name = "EchoReplay"
	g.sprite_frames = frames
	g.top_level = true
	g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	g.offset = Vector2(0, -44)
	g.z_index = 4
	g.modulate = Color(0.72, 0.6, 1.0, 0.0)
	add_child(g)
	var first: Array = trail[0]
	g.global_position = Vector2(float(first[0]), float(first[1]))
	_apply_trail_sample(g, first)
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"echo_playback", -6.0)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.5, 0.25)
	for s in trail:
		if not (s is Array) or (s as Array).size() < 4:
			continue
		tw.tween_callback(_apply_trail_sample.bind(g, s))
		tw.tween_property(g, "global_position", Vector2(float(s[0]), float(s[1])), TRAIL_STEP)
	tw.tween_interval(0.35)
	tw.tween_property(g, "modulate:a", 0.0, 0.6)
	tw.tween_callback(g.queue_free)
	return true


## Örnek: [x, y, anim, flip_h, (frame), (speed_scale)] — eski kayıtlar 4 alanlı.
func _apply_trail_sample(g: AnimatedSprite2D, s: Array) -> void:
	if not is_instance_valid(g):
		return
	var anim := StringName(String(s[2]))
	if g.sprite_frames.has_animation(anim):
		var has_frame := s.size() >= 5
		var frame := int(s[4]) if has_frame else -1
		if s.size() >= 6:
			g.speed_scale = clampf(float(s[5]), 0.1, 3.0)
		else:
			g.speed_scale = 1.0
		## Aynı klip yeniden başladıysa (ardışık saldırılar) kare geri sarar → klibi baştan oynat.
		var prev_frame := int(g.get_meta(&"trail_prev_frame", -1))
		var restarted := has_frame and g.animation == anim and frame < prev_frame
		g.set_meta(&"trail_prev_frame", frame)
		if g.animation != anim or not g.is_playing() or restarted:
			g.play(anim)
			if has_frame:
				g.set_frame_and_progress(clampi(frame, 0, g.sprite_frames.get_frame_count(anim) - 1), 0.0)
	g.flip_h = bool(s[3])


func _spawn_dust(dir: float) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.amount = 14
	p.lifetime = 0.5
	p.explosiveness = 0.85
	p.direction = Vector2(-dir, -0.4)
	p.spread = 35.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 55.0
	p.gravity = Vector2(0, 60)
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.5
	p.color = Color(0.62, 0.55, 0.58, 0.7)
	p.position = Vector2(-dir * 10.0, 0)
	add_child(p)
	p.emitting = true
	get_tree().create_timer(0.9).timeout.connect(p.queue_free)


## Fener Ceset: çiçekli beden karanlık odalarda etrafı aydınlatır ve gizli sembolleri gösterir.
func _setup_lantern(on: bool) -> void:
	var old := get_node_or_null("LanternLight")
	if old:
		old.queue_free()
	if not on:
		remove_from_group("lantern_corpse")
		return
	add_to_group("lantern_corpse")
	var light := PointLight2D.new()
	light.name = "LanternLight"
	light.texture = make_light_texture()
	light.texture_scale = 1.15
	light.color = Color(1.0, 0.6, 0.66, 1.0)
	light.energy = 1.0
	light.position = FLOWER_POS + Vector2(0, -2)
	add_child(light)
	var tw := light.create_tween().set_loops()
	tw.tween_property(light, "energy", 0.7, 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(light, "energy", 1.1, 1.1).set_trans(Tween.TRANS_SINE)


static var _light_tex: Texture2D


static func make_light_texture() -> Texture2D:
	if _light_tex:
		return _light_tex
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	_light_tex = t
	return t


func set_anchored(value: bool) -> void:
	set_anchoring(value, &"")


var _anchor_plate: StringName = &""


func set_anchoring(value: bool, puzzle_id: StringName = &"") -> void:
	## Aynı odada birden çok plaka olabilir: başka plakaya kilitli ceset, diğer plakanın "basılı değil" çağrısıyla serbest kalmaz.
	if not value and puzzle_id != &"" and is_anchored and _anchor_plate != &"" and _anchor_plate != puzzle_id:
		return
	if value and puzzle_id != &"":
		_anchor_plate = puzzle_id
	elif not value:
		_anchor_plate = &""
	var was_anchored := is_anchored
	is_anchored = value
	_store_anchoring(_data, value, puzzle_id)
	for c in GameState.world_memory_state["corpses"]:
		if c is Dictionary and String(c.get("id", "")) == corpse_id:
			if not is_same(c, _data):
				_store_anchoring(c, value, puzzle_id)
			break
	if value and not was_anchored:
		_land_feedback()


func _store_anchoring(data: Dictionary, value: bool, puzzle_id: StringName) -> void:
	data["anchored"] = value
	data["anchoring"] = value
	if value and puzzle_id != &"":
		## Basınç plakası kendi puzzle_id değerini verir. Bulmaca kimliğini ayrı sakla.
		data["anchor_plate"] = String(puzzle_id)
		data["anchor_puzzle_id"] = String(puzzle_id)
	elif not value:
		data.erase("anchor_plate")
		data.erase("anchor_puzzle_id")


func _poll_step() -> void:
	var on := _player_on_top()
	if on and not _stepped:
		_land_feedback()
	_stepped = on


func _player_on_top() -> bool:
	var p := get_tree().get_first_node_in_group("player") as CharacterBody2D
	if p == null or not p.is_on_floor():
		return false
	var top := global_position.y - 15.0
	if absf(p.global_position.y - top) > 12.0:
		return false
	return absf(p.global_position.x - global_position.x) <= 20.0


func _land_feedback() -> void:
	var now := Time.get_ticks_msec()
	if now - _land_fx_ms < 180:
		return
	_land_fx_ms = now
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.16)
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(&"land", -4.0)
	_spawn_dust(1.0)


func _persist_position() -> void:
	for c in GameState.world_memory_state["corpses"]:
		if c is Dictionary and String(c.get("id", "")) == corpse_id:
			c["position"] = {"x": global_position.x, "y": global_position.y}
			c["facing"] = float(_data.get("facing", 1.0))
			break
	_recompute_plates()
	if is_inside_tree():
		get_tree().call_group("vine_gate", "_check_burn")
	SaveManager.save_game()


## Kayıt sözlüğündeki konumu günceller (diske yazmadan): taşınırken oda/ölüm değişse de beden kaybolmaz.
func _store_position(p: Vector2) -> void:
	for c in GameState.world_memory_state["corpses"]:
		if c is Dictionary and String(c.get("id", "")) == corpse_id:
			c["position"] = {"x": p.x, "y": p.y}
			break


func _recompute_plates() -> void:
	if not is_inside_tree():
		return
	for p in get_tree().get_nodes_in_group("pressure_plate"):
		if p.has_method("_recompute"):
			p._recompute()


func get_weight() -> int:
	if is_carried():
		return 0
	return weight if usable_for_puzzle else 0


func get_interact_label() -> String:
	if not _echo_done:
		return "Beden"
	if is_carried():
		return "Bırak"
	return "Taşı" if usable_for_puzzle else "Beden"


func get_glow_kind() -> StringName:
	return &"memory"
