extends CharacterBody2D
## İtilebilir taş — plaka bulmacası. Oyuncuyu yatayda engellemez (tek yönlü çarpışma, ceset gibi):
## (a) omuz itişi: oyuncunun GİRİŞ yönü (input_x) taşa doğruysa taş ilerler,
## (b) Etkileş: push_step kadar tween ile adım adım it (duvar/uçurum ışın kontrolü).
## Üstüne çıkılabilir; layer 1 (zemin/plaka algısı) + layer 8 (etkileşim).

@export var min_x: float = 40.0
@export var max_x: float = 900.0
@export var push_step: float = 36.0
@export var half_width: float = 11.0

const GRAVITY := 900.0
const PUSH_SPEED := 180.0 ## apply_push (anlık hız)
const FRICTION := 420.0
const WALK_PUSH_FACTOR := 0.6 ## oyuncu hızının çarpanı (iterken yavaşlar)
const CONTACT_DX := 49.5 ## oyuncu-taş merkez mesafesi üst sınırı (taş yarı genişliği 23.5 px + Noroi V4 push avucu x=75 -> +27.5 px = 51.0 px; itme başlangıcı 1.5 px kayma payıyla 49.5 -> canlı dx ~49.2-51.0 px, 0 px boşluk)
const WALK_PUSH_PROBE := 4.0 ## omuz itişinde öne bakılan yol (px)
const MIN_PUSH_ROOM := 0.5 ## bundan az yol kaldıysa taş dayanmış sayılır
## Basılı plakaya oturan taş hafif koyulaşır (yerine oturdu); serbestken WHITE.
const SETTLED_TINT := Color(0.84, 0.80, 0.86, 1.0)

signal push_finished(completed: bool)

var _push_tween: Tween
var _start_global: Vector2 = Vector2.ZERO
var _stepping: bool = false


func _init() -> void:
	collision_layer = 1 | 8
	collision_mask = 1


func _ready() -> void:
	add_to_group("weight_stone")
	z_index = -1 ## Noroi ve kucağındaki beden taşın önünde çizilir
	collision_layer = 1 | 8  ## Layer 1 (World) + Layer 8 (Interact)
	collision_mask = 1
	_start_global = global_position
	## Oyuncu yatayda içinden geçer, üstüne basabilir (itme girdiden gelir).
	for c in get_children():
		if c is CollisionShape2D:
			var cs := c as CollisionShape2D
			cs.one_way_collision = true
			cs.one_way_collision_margin = 8.0
			if cs.shape is RectangleShape2D:
				half_width = (cs.shape as RectangleShape2D).size.x * 0.5
			break


func reset_to_start() -> void:
	var interrupted := _stepping
	if _push_tween != null:
		_push_tween.kill()
		_push_tween = null
	global_position = _start_global
	velocity = Vector2.ZERO
	_stepping = false
	modulate = Color.WHITE
	if interrupted:
		push_finished.emit(false)


func apply_push(dir: float) -> void:
	velocity.x = signf(dir) * PUSH_SPEED


func get_weight() -> int:
	return 1


func get_interact_label() -> String:
	return "Ağırlık Taşı"


## Etkileş: taşı baktığın yöne bir adım it.
func on_interact(by: Node = null) -> void:
	var dir := 1.0
	if by and by.has_method("get_facing"):
		dir = float(by.get_facing())
	step_push(dir, by)


func step_push(dir: float, by: Node = null) -> bool:
	if _stepping or UiGate.pauses_world_threats():
		return false
	dir = signf(dir) if dir != 0.0 else 1.0
	var dist := _push_room(dir, push_step)
	if dist < 1.0:
		return false
	if by and by.has_method("note_push"):
		by.note_push(self)
	_stepping = true
	velocity.x = 0.0
	var target_x := global_position.x + dir * dist
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(&"corpse_drag")
	_push_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_push_tween.tween_property(self, "global_position:x", target_x, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_push_tween.finished.connect(_finish_push)
	return await push_finished


func _finish_push() -> void:
	_push_tween = null
	_stepping = false
	_refresh_plates()
	push_finished.emit(true)


## Taşın bu yönde gidebileceği yol: duvar/uçurum ve odanın min_x/max_x sınırı birlikte.
func _push_room(dir: float, want: float) -> float:
	var limit := (max_x - global_position.x) if dir > 0.0 else (global_position.x - min_x)
	return minf(_clear_distance(dir, want), limit)


## Verilen yönde en fazla `want` piksel gidilebilir mi (duvar + uçurum). 0 = engelli.
func _clear_distance(dir: float, want: float) -> float:
	var space := get_world_2d().direct_space_state
	if space == null:
		return want
	var allowed := want
	var ray_start := global_position + Vector2(0, -10.0)
	var ray_end := ray_start + Vector2(dir * (half_width + want + 2.0), 0.0)
	var q := PhysicsRayQueryParameters2D.create(ray_start, ray_end, 1 | 16 | 32)
	q.exclude = _body_rids()
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty():
		var hx: float = (hit["position"] as Vector2).x
		allowed = minf(allowed, maxf(0.0, absf(hx - global_position.x) - half_width - 1.0))
	if allowed < 1.0:
		return 0.0
	## Zemin: hedef ayak ucunun altında zemin olmalı (taşın ön kenarı boşlukta kalmasın).
	## Gövde kökeni çarpışma tabanından aşağıda kalabilir (şekil ofseti). Işın zeminin
	## içinden başlarsa Godot çarpışmayı kaçırır ve taş hiç itilemez. Üstten bak.
	var foot_x := global_position.x + dir * (allowed + half_width * 0.5)
	var probe_top := minf(global_position.y - 20.0, 270.0)
	var qf := PhysicsRayQueryParameters2D.create(Vector2(foot_x, probe_top), Vector2(foot_x, global_position.y + 48.0), 1)
	qf.exclude = [get_rid()]
	if space.intersect_ray(qf).is_empty():
		return 0.0
	return allowed


func _body_rids() -> Array[RID]:
	var out: Array[RID] = [get_rid()]
	for g in [&"corpse", &"weight_stone", &"pushable_stone"]:
		for n in get_tree().get_nodes_in_group(g):
			if n is CollisionObject2D and not out.has((n as CollisionObject2D).get_rid()):
				out.append((n as CollisionObject2D).get_rid())
	return out


func _refresh_plates() -> void:
	for p in get_tree().get_nodes_in_group("pressure_plate"):
		if p.has_method("_recompute"):
			p._recompute()


## Omuz itişi: oyuncunun giriş yönü taşa doğru ve yan yana ise taş oyuncuyla aynı hızda ilerler.
func _walk_push_dir() -> float:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not ("input_x" in player):
		return 0.0
	var ix := float(player.get("input_x"))
	if absf(ix) < 0.3:
		return 0.0
	var dx := global_position.x - player.global_position.x
	var dy := player.global_position.y - global_position.y
	if absf(dx) > CONTACT_DX or absf(dx) < 2.0 or signf(dx) != signf(ix):
		return 0.0
	if dy < -10.0 or dy > 28.0: ## üstünde duruyorsa itme
		return 0.0
	return signf(ix)


## Plakaya oturmuş taş yürürken sürüklenmez (yanından geçmek bulmacayı bozmasın). Plakanın ortasına
## doğru omuz itişi serbesttir; ortadan öteye taşımak için Etkileş ya da kol gerekir.
func _rests_on_plate(dir: float) -> bool:
	for p in get_tree().get_nodes_in_group("pressure_plate"):
		if not p.has_method("is_pressed") or not p.is_visible_in_tree() or not p.is_pressed() or not p.accept_stone:
			continue
		var to_center: float = p.global_position.x - global_position.x
		if absf(to_center) <= 24.0 + half_width and absf(p.global_position.y - global_position.y) <= 32.0 \
				and to_center * dir < 3.0:
			return true
	return false


func _update_settled_tint() -> void:
	var settled := not _stepping and absf(velocity.x) < 0.5 and _rests_on_plate(0.0)
	modulate = SETTLED_TINT if settled else Color.WHITE


func _physics_process(delta: float) -> void:
	if UiGate.pauses_world_threats():
		if _push_tween != null and _push_tween.is_running():
			_push_tween.pause()
		velocity = Vector2.ZERO
		return
	if _push_tween != null and not _push_tween.is_running():
		_push_tween.play()
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0
	if _stepping:
		velocity.x = 0.0
		move_and_slide()
		_update_settled_tint()
		return
	var wd := _walk_push_dir()
	if wd != 0.0 and _rests_on_plate(wd):
		wd = 0.0
	if wd != 0.0:
		var player := get_tree().get_first_node_in_group("player")
		var spd := 175.0 * WALK_PUSH_FACTOR
		if "SPEED" in player:
			spd = float(player.SPEED) * WALK_PUSH_FACTOR
		if _push_room(wd, WALK_PUSH_PROBE) > MIN_PUSH_ROOM:
			velocity.x = wd * spd
			if player.has_method("note_push"):
				player.note_push(self)
			if player is CharacterBody2D and player.velocity.x * wd > spd:
				player.velocity.x = wd * spd
		else:
			velocity.x = 0.0
			if player.has_method("note_push_blocked"):
				player.note_push_blocked(wd)
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
	move_and_slide()
	global_position.x = clampf(global_position.x, min_x, max_x)
	if absf(velocity.x) > 0.5:
		_refresh_plates()
	_update_settled_tint()
