extends StaticBody2D
## Çatlak Duvar — kılıç yetmez; Shilda'nın atılma saldırısı çarparsa çatlar, ikinci çarpmada yıkılır.
## Hasar world_memory_state["walls"] içinde ölümler arası kalıcıdır. Yıkılınca gizli geçit açılır.

signal broken(wall_id: StringName)

@export var wall_id: StringName = &"decay_shilda_wall"
@export var max_hits: int = 2
@export var shortcut_flag: StringName = &"shortcut_decay_crypt"

var _sprite: Sprite2D
var _shape: CollisionShape2D
var _sword_hint_done: bool = false
var _normal_hits: int
var _hit_tween: Tween


func _ready() -> void:
	_normal_hits = max_hits
	## EncounterZone aynı sinyalde sayacı artırır; bağlantı sırasına bağlı kalma.
	DeathManager.death_started.connect(sync_from_state.unbind(1), CONNECT_DEFERRED)
	add_to_group("cracked_wall")
	collision_layer = 1 | 32
	collision_mask = 0
	_shape = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _shape == null:
		_shape = CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(40, 320)
		_shape.shape = rect
		_shape.position = Vector2(0, -160)
		add_child(_shape)
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		add_child(_sprite)
	_sprite.texture = load("res://assets/trr_refresh/decay/cracked_wall.png")
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.centered = false
	_sprite.offset = Vector2(-48, -320)
	sync_from_state()


func sync_from_state() -> void:
	max_hits = 1 if int(GameState.player_progress_knowledge.get("wall_chase_deaths", 0)) >= 3 else _normal_hits
	_apply_state(false)


func hits() -> int:
	var walls: Dictionary = GameState.world_memory_state.get("walls", {})
	return int(walls.get(String(wall_id), 0))


func is_broken() -> bool:
	## Üçüncü ölümden önceki tek çatlak geçidi kendiliğinden açmasın.
	return hits() >= _normal_hits or bool(GameState.get_world_flag(shortcut_flag, false)) or PuzzleManager.is_solved(StringName(String(wall_id) + "_broken"))


func receive_keeper_charge(_keeper: Node) -> void:
	if is_broken():
		return
	var walls: Dictionary = GameState.world_memory_state.get("walls", {})
	var next := hits() + 1
	walls[String(wall_id)] = _normal_hits if next >= max_hits else next
	GameState.world_memory_state["walls"] = walls
	_debris(18 if is_broken() else 9)
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"wall_break" if is_broken() else &"wall_crack")
	_apply_state(true)
	if is_broken():
		GameState.set_world_flag(shortcut_flag, true)
		var cam := get_tree().get_first_node_in_group("follow_camera")
		if cam and cam.has_method("focus_pulse"):
			cam.focus_pulse(global_position + Vector2(0, -70))
		broken.emit(wall_id)
		DialogueManager.say("Noroi", "Duvar yıkıldı. Arkasında bir geçit var.")
	else:
		DialogueManager.whisper("Noroi", "Duvar çatladı, bir kez daha!")
	SaveManager.save_game()


func receive_sword_hit(_from: Node, _dir: float, _combo: int) -> void:
	if is_broken():
		return
	if not _sword_hint_done:
		_sword_hint_done = true
		DialogueManager.whisper("Noroi", "Kılıcım taşı çizmiyor. Bunu silüetin hücumu yıkar; son anda kenara çekilmeliyim.")


func _apply_state(animate: bool) -> void:
	if _hit_tween and _hit_tween.is_valid():
		_hit_tween.kill()
	var h := hits()
	var opened := is_broken()
	RoomManager.set_room_layer(self, 0 if opened else (1 | 32))
	_shape.disabled = opened
	_sprite.position = Vector2.ZERO
	_sprite.rotation = 0.008 if h > 0 else 0.0
	_sprite.visible = not opened or animate
	if opened:
		if animate:
			_hit_tween = create_tween()
			_hit_tween.tween_property(_sprite, "modulate:a", 0.0, 0.5)
			_hit_tween.parallel().tween_property(_sprite, "position:y", 30.0, 0.5)
			_hit_tween.tween_callback(_sprite.hide)
		return
	_sprite.modulate = Color(0.85, 0.78, 0.82, 1.0).lerp(Color(0.55, 0.42, 0.45, 1.0), float(h) / float(max_hits))
	if animate:
		_hit_tween = create_tween()
		_hit_tween.tween_property(_sprite, "position:x", 4.0, 0.05)
		_hit_tween.tween_property(_sprite, "position:x", -4.0, 0.05)
		_hit_tween.tween_property(_sprite, "position:x", 0.0, 0.05)


func _debris(n: int) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.amount = n
	p.lifetime = 0.8
	p.explosiveness = 0.9
	p.direction = Vector2(0, -1)
	p.spread = 80.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 130.0
	p.gravity = Vector2(0, 400)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = Color(0.5, 0.45, 0.48, 1.0)
	p.position = Vector2(0, -60)
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)
