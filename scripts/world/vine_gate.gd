extends StaticBody2D
## Sarmaşık geçidi: yakın çiçekli ceset (has_flower) onu yakar; eski kayıt/kol de açar.
## Kılıç artık işe yaramaz: sarmaşık yalnız çiçekle yanar.

## Eski kısayol bulmacası (kol / eski kayıtlar): çözülmüşse geçit açık.
@export var puzzle_id: StringName = &"decay_vine_shortcut"
@export var flag: StringName = &"decay_vine_open"
## Çiçekli cesetle çözülen yeni bulmaca.
@export var burn_puzzle: StringName = &"decay_vines"
## Çiçekli ceset bu yatay mesafe içindeyse sarmaşık yanar.
@export var burn_radius: float = 64.0
@export var room_id: StringName = &"decay_vines"

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D

var _hint_cooldown: float = 0.0
var _burn_mat: ShaderMaterial
var _fade: Tween


const LAYER_BREAKABLE := 32


func _ready() -> void:
	add_to_group("vine_gate")
	collision_layer = 1 | LAYER_BREAKABLE
	collision_mask = 0
	GameState.world_flag_changed.connect(_on_flag)
	PuzzleManager.puzzle_solved.connect(_on_puzzle)
	CorpseManager.corpses_changed.connect(_on_corpses_changed)
	sync_from_state()
	call_deferred("_check_burn")


func sync_from_state() -> void:
	_apply(_is_open(), false)


func _is_open() -> bool:
	return (
		bool(GameState.get_world_flag(flag, false))
		or PuzzleManager.is_solved(puzzle_id)
		or PuzzleManager.is_solved(burn_puzzle)
	)


func _on_flag(f: StringName, value: Variant) -> void:
	if f == flag:
		if bool(value):
			_pulse_open()
		_apply(bool(value) or _is_open())


func _on_puzzle(puzzle: StringName) -> void:
	if puzzle == puzzle_id or puzzle == burn_puzzle:
		_pulse_open()
		_apply(true)


func _on_corpses_changed(_count: int) -> void:
	_check_burn()


## Gate'e ≤ burn_radius yakın, çiçek taşıyan bir ceset var mı?
func _flower_corpse_near() -> bool:
	var corpses: Array = GameState.world_memory_state.get("corpses", [])
	for c in corpses:
		if not (c is Dictionary):
			continue
		if String((c as Dictionary).get("room", "")) != String(room_id):
			continue
		if not bool((c as Dictionary).get("has_flower", false)):
			continue
		var p: Dictionary = (c as Dictionary).get("position", {})
		if absf(float(p.get("x", -9999.0)) - global_position.x) <= burn_radius:
			return true
	return false


func _check_burn() -> void:
	if not is_inside_tree() or PuzzleManager.is_solved(burn_puzzle):
		return
	if _flower_corpse_near():
		PuzzleManager.mark_solved(burn_puzzle)
		GameState.set_world_flag(flag, true)
		GameState.set_world_flag(&"decay_vine_cleared", true)
		SaveManager.save_game()


func _apply(open: bool, animate := true) -> void:
	RoomManager.set_room_layer(self, 0 if open else (1 | LAYER_BREAKABLE))
	if _fade and _fade.is_valid():
		_fade.kill()
	if shape:
		shape.set_deferred("disabled", open)
	if animate and open and is_visible_in_tree() and sprite:
		# Canlı açılış: kök duvarı zeminden tavana düzensiz köz/kül kenarıyla yanıp eksilir; arkasındaki kütükler kalır.
		_enable_burn_edge(true)
		_fade = create_tween()
		_fade.tween_method(_show_height, float(sprite.texture.get_height()), 0.0, 0.7)
		_fade.tween_callback(_finish_burn)
		return
	visible = not open
	if sprite:
		_enable_burn_edge(false)
		_show_height(0.0 if open else float(sprite.texture.get_height()))


func _finish_burn() -> void:
	_enable_burn_edge(false)
	hide()


func _enable_burn_edge(active: bool) -> void:
	if sprite == null:
		return
	if not active:
		sprite.material = null
		return
	if _burn_mat == null:
		var sh := Shader.new()
		sh.code = """shader_type canvas_item;
uniform float burn_h = 288.0;
uniform vec2 tex_size = vec2(72.0, 288.0);
void fragment() {
	vec4 col = texture(TEXTURE, UV);
	if (col.a < 0.5) {
		discard;
	}
	vec2 px = floor(UV * tex_size);
	float band = floor(px.x / 2.0);
	float jag = floor(clamp(1.5 + 1.25 * sin(band * 1.15 + floor(burn_h * 0.12) * 0.65) + 0.85 * cos(px.x * 0.85 + band * 0.4), 0.0, 3.0));
	float cut_y = burn_h + jag;
	if (px.y > cut_y) {
		discard;
	}
	float dist = cut_y - px.y;
	if (burn_h < tex_size.y - 1.0 && dist < 4.0) {
		float spark = fract(sin(px.x * 12.9898 + floor(px.y) * 78.233 + floor(burn_h * 0.25) * 37.719) * 43758.5453);
		if (dist < 1.2) {
			col.rgb = spark > 0.58 ? vec3(0.831, 0.706, 0.651) : vec3(0.620, 0.231, 0.294);
		} else if (dist < 2.4) {
			col.rgb = spark > 0.62 ? vec3(0.427, 0.345, 0.404) : vec3(0.494, 0.176, 0.227);
		} else {
			col.rgb = spark > 0.55 ? vec3(0.169, 0.118, 0.196) : vec3(0.133, 0.106, 0.153);
		}
	}
	COLOR = vec4(col.rgb, 1.0);
}
"""
		_burn_mat = ShaderMaterial.new()
		_burn_mat.shader = sh
	_burn_mat.set_shader_parameter("tex_size", Vector2(sprite.texture.get_width(), sprite.texture.get_height()))
	sprite.material = _burn_mat


## Kök duvarının üstten görünen kısmı (tam piksel; yanarken alt kenarda 1-3 px düzensiz köz/kül).
func _show_height(h: float) -> void:
	var th := float(sprite.texture.get_height())
	var fh := clampf(floorf(h), 0.0, th)
	if sprite.material == _burn_mat and _burn_mat != null:
		_burn_mat.set_shader_parameter("burn_h", fh)
		sprite.region_rect = Rect2(0, 0, sprite.texture.get_width(), clampf(fh + 4.0, 0.0, th))
	else:
		sprite.region_rect = Rect2(0, 0, sprite.texture.get_width(), fh)


func _process(delta: float) -> void:
	_hint_cooldown = maxf(0.0, _hint_cooldown - delta)


## Kılıç sarmaşığı kesmez; çiçek yakar.
func receive_sword_hit(_from: Node, _dir: float, _combo: int) -> void:
	if _is_open() or _hint_cooldown > 0.0:
		return
	_hint_cooldown = 4.0
	DialogueManager.say("Noroi", "Kılıç işlemiyor. Yalnız çiçekli bir beden bu kökü yakar.")


func _pulse_open() -> void:
	if not is_visible_in_tree():
		return
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("focus_pulse"):
		cam.focus_pulse(global_position + Vector2(0, -50))
