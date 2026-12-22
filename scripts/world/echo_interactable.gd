extends Area2D
## Etkileşimde EchoManager.play_echo çağırır (ceset / yarık gerektirmez).

@export var echo_id: StringName = &"awakening_rift_echo"

var _busy: bool = false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	if echo_id == &"witness_seal":
		var seal := get_node_or_null("Sprite2D") as Sprite2D
		if seal:
			seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if echo_id == &"awakening_rift_echo":
		set_meta(&"suppress_halo", true)
		var sheet := load("res://assets/props/rift_echo_stele.png") as Texture2D
		if sheet != null:
			var frames := SpriteFrames.new()
			frames.add_animation(&"idle")
			frames.set_animation_speed(&"idle", 6.0)
			frames.set_animation_loop(&"idle", true)
			for i in 4:
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(i * 48, 0, 48, 56)
				frames.add_frame(&"idle", atlas)
			var anim := AnimatedSprite2D.new()
			anim.name = "SteleSprite"
			anim.sprite_frames = frames
			anim.animation = &"idle"
			anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			anim.position = Vector2(0, -12)
			anim.play(&"idle")
			add_child(anim)


func get_glow_kind() -> StringName:
	return &"memory"


func get_interact_label() -> String:
	return "Ses İzi"


func on_interact(_by: Node) -> void:
	if _busy:
		return
	_busy = true
	_pulse_visual()
	await EchoManager.play_echo(echo_id)
	_busy = false


func _pulse_visual() -> void:
	var base_c := modulate
	var peak := Color(1.18, 0.9, 0.9) if echo_id == &"witness_seal" else (Color(1.18, 1.12, 1.2) if echo_id == &"awakening_rift_echo" else Color(1.55, 1.25, 1.7))
	var tw := create_tween()
	tw.tween_property(self, "modulate", peak, 0.22)
	tw.tween_property(self, "modulate", base_c, 0.35)
