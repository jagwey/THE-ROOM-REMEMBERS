extends Area2D
## Yetenek / mühür parçası sunağı. Etkileşince player_progress_knowledge[grant_key] = true,
## ya da world flag (seal_shard_*) yazar. Bir kez alınır.

@export var grant_key: String = "ability_soul_slash"
@export var grant_world_flag: StringName = &""
@export var title: String = "Ruh Kesimi"
@export var texture_path: String = "res://assets/props/halo.png"
@export var anim_sheet_path: String = ""
@export var anim_frames: int = 1
@export var anim_fps: float = 8.0
@export var tint: Color = Color(0.8, 0.6, 1.0, 1.0)
@export var lines: PackedStringArray = PackedStringArray()
@export var tutorial: String = ""
## Sunak kaidesinin üstünde duran nesne için ek yükseklik (px).
@export var pedestal_lift: float = 0.0

var _spr: Node2D


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 56)
	cs.shape = rect
	cs.position = Vector2(0, -16)
	add_child(cs)
	var is_seal_shard := texture_path == "res://assets/props/seal.png" or texture_path.contains("seal_shard_")
	var is_pixel_native := is_seal_shard or anim_sheet_path != "" or texture_path == "res://assets/props/slash.png" or texture_path == "res://assets/props/shadow_ring.png"
	var bob_lift := (9.0 if is_seal_shard else 0.0) + pedestal_lift
	if anim_sheet_path != "" and anim_frames > 1:
		var anim_spr := AnimatedSprite2D.new()
		anim_spr.name = "PickupAnim"
		var sheet := load(anim_sheet_path) as Texture2D
		var frames := SpriteFrames.new()
		if frames.has_animation(&"default"):
			frames.remove_animation(&"default")
		frames.add_animation(&"idle")
		frames.set_animation_loop(&"idle", true)
		frames.set_animation_speed(&"idle", anim_fps)
		if sheet != null:
			var fw := int(sheet.get_width() / anim_frames)
			var fh := int(sheet.get_height())
			for i in anim_frames:
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(i * fw, 0, fw, fh)
				atlas.filter_clip = true
				frames.add_frame(&"idle", atlas)
		anim_spr.sprite_frames = frames
		anim_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		anim_spr.scale = Vector2.ONE
		anim_spr.modulate = tint
		anim_spr.position = Vector2(0, -28.0 - bob_lift)
		anim_spr.play(&"idle")
		_spr = anim_spr
	else:
		var spr := Sprite2D.new()
		if is_seal_shard:
			spr.name = "SealSigil"
		spr.texture = load(texture_path)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.modulate = tint
		spr.position = Vector2(0, -28.0 - bob_lift)
		if not is_pixel_native:
			spr.scale = Vector2(0.7, 0.7)
		else:
			spr.scale = Vector2.ONE
		_spr = spr
	add_child(_spr)
	var tw := _spr.create_tween().set_loops()
	tw.tween_property(_spr, "position:y", -34.0 - bob_lift, 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_spr, "position:y", -26.0 - bob_lift, 1.1).set_trans(Tween.TRANS_SINE)
	sync_from_state()


func sync_from_state() -> void:
	## Alınmış sunak da tekrar etkileşim repliğini korur.
	var taken := is_taken()
	_spr.modulate = Color(0.4, 0.38, 0.45, 0.5) if taken else tint
	if _spr is AnimatedSprite2D:
		var anim_spr := _spr as AnimatedSprite2D
		if taken:
			anim_spr.stop()
			anim_spr.frame = 0
		else:
			anim_spr.play(&"idle")
	RoomManager.set_room_layer(self, 8)


func is_taken() -> bool:
	if grant_world_flag != &"":
		return bool(GameState.get_world_flag(grant_world_flag, false))
	return bool(GameState.player_progress_knowledge.get(grant_key, false))


func on_interact(_by: Node) -> void:
	if is_taken():
		var shard := String(grant_world_flag).begins_with("seal_shard")
		DialogueManager.say("Noroi", "Mühür parçası artık bende." if shard else "Buradaki ışık artık bende.")
		return
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("zoom_to"):
		cam.zoom_to(1.22, 3.0)
	for l in lines:
		var parts := l.split("|", true, 1)
		if parts.size() == 2:
			DialogueManager.say(parts[0], parts[1])
		else:
			DialogueManager.say("Noroi", l)
	DialogueManager.say("", "%s kazanıldı." % title)
	if tutorial != "":
		var tip := tutorial.replace("%DASH%", MobileInputManager.control_name(&"dash"))
		tip = tip.replace("%SKILL%", MobileInputManager.control_name(&"skill"))
		tip = tip.replace("X / Dash", MobileInputManager.control_name(&"dash"))
		tip = tip.replace("X / Atıl", MobileInputManager.control_name(&"dash"))
		DialogueManager.say("", tip)
	if grant_world_flag != &"":
		GameState.set_world_flag(grant_world_flag, true)
	else:
		GameState.player_progress_knowledge[grant_key] = true
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("stinger"):
		am.stinger(&"discovery")
	sync_from_state()
	SaveManager.save_game()
	## BUG-031: yetenek / mühür parçası kalıcıdır; Ana Menüye Dön resume'u atsa da kaybolmasın.
	SaveManager.commit_save(&"ability_pickup")
	await DialogueManager.dialogue_finished
