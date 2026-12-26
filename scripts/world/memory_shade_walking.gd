extends CharacterBody2D
## Yürüyen Hafıza Gölgesi (Walking Memory Shade)
## Oyuncuya doğru yavaşça ilerler, kılıç darbelerinde geri savrulur (knockback).
## 3 vuruşluk kombo bitiricisinde (combo == 2) veya canı bitince ölür ve berraklık kıvılcımı (clarity spark) düşürür.

## Gece zemininde seçilsin diye açık kızıl-leylak.
const SHADE_TINT := Color(0.86, 0.42, 0.62, 0.92)

const SPEED := 45.0
const GRAVITY := 900.0
const AGGRO_RADIUS := 260.0

@export var max_health: int = 3
var health: int = 3
var _facing: float = -1.0
var _hurt_timer: float = 0.0
var _contact_cd: float = 0.0
var _origin: Vector2
var _dead: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var col_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_origin = global_position
	add_to_group("memory_shade")
	add_to_group("enemy")
	collision_layer = 4 ## LAYER_HITBOX
	collision_mask = 1  ## LAYER_WORLD
	health = max_health

	if sprite == null:
		sprite = AnimatedSprite2D.new()
		sprite.name = "AnimatedSprite2D"
		var frames := load("res://assets/characters/noroi.tres") as SpriteFrames
		if frames:
			sprite.sprite_frames = frames
		sprite.offset = Vector2(0, -44)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.modulate = SHADE_TINT
		add_child(sprite)
	else:
		sprite.modulate = SHADE_TINT

	if col_shape == null:
		col_shape = CollisionShape2D.new()
		col_shape.name = "CollisionShape2D"
		var rect := RectangleShape2D.new()
		rect.size = Vector2(18, 36)
		col_shape.shape = rect
		col_shape.position = Vector2(0, -18)
		add_child(col_shape)

	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")


func _physics_process(delta: float) -> void:
	if _dead or UiGate.pauses_world_threats():
		velocity = Vector2.ZERO
		return

	if global_position.y > 900.0:
		global_position = _origin
		velocity = Vector2.ZERO
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if _contact_cd > 0.0:
		_contact_cd -= delta

	if _hurt_timer > 0.0:
		_hurt_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 320.0 * delta)
	elif has_meta("defense"):
		_defense_walk(delta)
	else:
		var player := get_tree().get_first_node_in_group("player") as Node2D
		if player and is_instance_valid(player):
			var dist := global_position.distance_to(player.global_position)
			if dist <= AGGRO_RADIUS:
				_facing = signf(player.global_position.x - global_position.x)
				if _facing == 0.0:
					_facing = 1.0
				if sprite:
					sprite.flip_h = _facing < 0.0
					var walk_anim := _locomotion_anim()
					if walk_anim != &"" and sprite.animation != walk_anim:
						sprite.play(walk_anim)
				velocity.x = _facing * SPEED

				if dist < 22.0 and _contact_cd <= 0.0:
					_contact_cd = 1.5
					if player.has_method("receive_hazard_hit"):
						player.receive_hazard_hit(global_position.x)
			else:
				velocity.x = move_toward(velocity.x, 0.0, 200.0 * delta)
				if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("idle") and sprite.animation != "idle":
					sprite.play("idle")
		else:
			velocity.x = move_toward(velocity.x, 0.0, 200.0 * delta)

	if is_on_floor() and not is_zero_approx(velocity.x):
		var ahead := global_position + Vector2(signf(velocity.x) * 12.0, -6.0)
		var ray := PhysicsRayQueryParameters2D.create(ahead, ahead + Vector2.DOWN * 24.0, collision_mask)
		if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			velocity.x = 0.0
	move_and_slide()
	_match_stride()


func _locomotion_anim() -> StringName:
	if sprite == null or sprite.sprite_frames == null:
		return &""
	if sprite.sprite_frames.has_animation(&"walk"):
		return &"walk"
	if sprite.sprite_frames.has_animation(&"run"):
		return &"run"
	return &""


## Yürüyüş/koşu karesi hızı gerçek yürüyüşe uyar; ayaklar yerde kaymaz.
func _match_stride() -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	var stride := 6.0625 if sprite.animation == &"walk" else (11.9375 if sprite.animation == &"run" else 0.0)
	if stride <= 0.0:
		sprite.speed_scale = 1.0
		return
	var fps := maxf(sprite.sprite_frames.get_animation_speed(sprite.animation), 1.0)
	sprite.speed_scale = clampf(absf(velocity.x) / (stride * fps), 0.0, 2.0)


## Çekirdek savunması: oyuncuya değil kristale yürür; kristale değince savunma can düşürür, gölge söner.
## Oyuncuya hasar vermez (ölüm/ceset yolu tetiklenmez).
func _defense_walk(_delta: float) -> void:
	var d: Object = get_meta("defense") as Object
	if d == null or not is_instance_valid(d) or not d.has_method("crystal_x"):
		queue_free()
		return
	var dx: float = float(d.call("crystal_x")) - global_position.x
	_facing = signf(dx) if absf(dx) > 0.5 else 1.0
	if sprite:
		sprite.flip_h = _facing < 0.0
		var walk_anim := _locomotion_anim()
		if walk_anim != &"" and sprite.animation != walk_anim:
			sprite.play(walk_anim)
	velocity.x = _facing * SPEED
	if absf(dx) < 28.0:
		_dead = true
		d.call("shade_reached", self)


func receive_sword_hit(attacker: Node, dir: float, combo: int) -> void:
	if _dead:
		return
	health -= 1
	_hurt_timer = 0.25
	velocity.x = signf(dir) * 160.0
	velocity.y = -50.0

	if sprite:
		if sprite.sprite_frames and sprite.sprite_frames.has_animation("hurt"):
			sprite.play("hurt")
		var orig := SHADE_TINT
		sprite.modulate = Color(0.9, 0.3, 0.3, 1.0)
		var tw := create_tween()
		tw.tween_property(sprite, "modulate", orig, 0.2)

	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"sword_hit")

	if combo == 2 or health <= 0:
		_die()


func receive_soul_slash(attacker: Node) -> void:
	if _dead:
		return
	health -= 2
	_hurt_timer = 0.35
	var dir := 1.0
	if attacker and "direction" in attacker:
		dir = float(attacker.get("direction"))
	velocity.x = dir * 180.0
	velocity.y = -40.0

	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"sword_hit")

	if health <= 0:
		_die()


func _die() -> void:
	if _dead:
		return
	_dead = true
	collision_layer = 0
	collision_mask = 0

	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"wall_break")

	_spawn_particles()
	_spawn_clarity_spark()

	if sprite:
		var tw := sprite.create_tween()
		tw.tween_property(sprite, "modulate:a", 0.0, 0.25)
		tw.tween_callback(queue_free)
	else:
		queue_free()


func _spawn_particles() -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 16
	p.lifetime = 0.4
	p.direction = Vector2(0, -1)
	p.spread = 60.0
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 70.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = Color(0.35, 0.15, 0.28, 0.85)
	p.global_position = global_position + Vector2(0, -18)
	if get_parent():
		get_parent().add_child(p)
		p.emitting = true
		get_tree().create_timer(0.6).timeout.connect(p.queue_free)


func _spawn_clarity_spark() -> void:
	var ClaritySpark = load("res://scripts/world/clarity_spark.gd")
	if get_parent() and ClaritySpark:
		ClaritySpark.spawn_at(get_parent(), global_position + Vector2(0, -16))
