extends SceneTree
## TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/keeper_anim_audit.gd

var failures := 0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("KEEPANIM ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _run() -> void:
	if OS.get_environment("TORIMON_TEST") != "1":
		print("KEEPANIM SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	var frames: SpriteFrames = load("res://assets/characters/keeper.tres")
	var clips := [&"observe", &"walk", &"attack", &"grieve", &"talk", &"warn", &"dash", &"flower", &"disappear", &"human_idle"]
	var names_match := frames.get_animation_names().size() == clips.size()
	for clip in clips:
		names_match = names_match and frames.has_animation(clip)
	check(names_match, "keeper sprite frames contain all ten clips")
	if not names_match:
		quit(1)
		return
	var gs := root.get_node("GameState")
	var dm := root.get_node("DialogueManager")
	var rm := root.get_node("RoomManager")
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await create_timer(0.5).timeout
	var keeper := get_first_node_in_group("keeper")
	check(keeper != null, "keeper node found")
	if keeper == null:
		quit(1)
		return
	var sprite: AnimatedSprite2D = keeper.sprite
	dm.clear()
	gs.set_shilda_named(false)
	rm.enter_room(&"decay_garden", &"default")
	await process_frame
	await process_frame
	dm.clear()
	check(keeper.is_present(), "keeper is present in the garden")

	for speaker in ["@shilda", "Shilda", "Siluet", "???", "@shilda:stern"]:
		dm.say(speaker, "Buradayım.")
		check(sprite.animation == &"talk" and sprite.is_playing(), "talk for " + speaker)
		dm.clear()
		check(sprite.animation == &"observe", "dialogue cancellation restores idle")
	gs.set_shilda_named(true)
	dm.say("Shilda", "Bekle.")
	dm.say("Noroi", "Dinliyorum.")
	if dm.is_typing():
		dm.advance()
	dm.advance()
	check(sprite.animation == &"observe", "switch to Noroi restores idle")
	dm.clear()
	dm.say("X?", "Ses.")
	check(sprite.animation == &"observe", "X's hidden voice never starts talk")
	dm.clear()

	keeper.on_trigger_zone(&"forbidden", null)
	check(sprite.animation == &"warn" and sprite.is_playing(), "zone warning takes priority over Shilda's line")
	await create_timer(0.2).timeout
	check(sprite.animation == &"warn" and sprite.frame > 0, "physics idle allows the warning to advance")
	await create_timer(0.65).timeout
	check(sprite.animation == &"talk", "warning completes into the active Shilda line")
	for _step in range(6):
		dm.advance()
	check(not dm.is_open and sprite.animation == &"observe", "completed dialogue restores idle")
	await create_timer(0.4).timeout
	keeper.set_mode(keeper.Mode.WARN)
	await create_timer(0.85).timeout
	check(sprite.animation == &"observe", "standalone warning completes into idle")
	keeper.set_mode(keeper.Mode.OBSERVE)

	keeper.set_human_form(true)
	keeper.set_mode(keeper.Mode.WARN)
	dm.say("Shilda", "Buradayım.")
	check(sprite.animation == &"human_idle" and not keeper.play_disappear(), "human idle survives talk, warn and departure requests")
	dm.clear()
	keeper.set_human_form(false)
	keeper.set_mode(keeper.Mode.MOURNING)
	dm.say("Shilda", "Uyan.")
	check(sprite.animation == &"grieve", "mourning keeps grieve during Shilda dialogue")
	sprite.play(&"flower")
	dm.clear()
	dm.say("Shilda", "Uyan.")
	keeper._face_idle()
	check(sprite.animation == &"flower" and sprite.is_playing(), "dialogue and idle preserve the flower one-shot")
	dm.clear()
	await create_timer(1.1).timeout
	check(sprite.animation == &"grieve", "flower completes into mourning idle")
	keeper.set_mode(keeper.Mode.OBSERVE)

	_check_combat(keeper, sprite, dm)
	await create_timer(0.6).timeout

	rm.enter_room(&"awakening_vigil", &"default")
	await process_frame
	await process_frame
	dm.clear()
	gs.player_progress_knowledge["vigil_talk_done"] = true
	root.get_node("PuzzleManager").mark_solved(&"awakening_vigil_trace")
	## CS01 siyaha indiğinde Shilda perde arkasında gizlenir; sahnede ayrılış klibi oynamaz.
	var t0 := Time.get_ticks_msec()
	while keeper.visible and Time.get_ticks_msec() - t0 < 20000:
		await process_frame
		if dm.is_open:
			dm.clear()
	check(not keeper.visible and not keeper.is_present(), "vigil scene hides keeper behind the curtain")
	check(keeper.presence == "hidden" and keeper.collision_layer == 0, "vigil departure clears gameplay presence and collision")
	check(sprite.animation != &"disappear", "no departure clip after the vigil scene")
	check(bool(gs.player_progress_knowledge.get("vigil_parted", false)), "vigil departure is recorded")

	rm.enter_room(&"decay_garden", &"default")
	await process_frame
	await process_frame
	check(keeper.play_disappear() and sprite.animation == &"disappear" and keeper.visible and not keeper.can_interact(), "departure plays on stage and disables interaction")
	keeper._face_idle()
	dm.say("Shilda", "Gidiyorum.")
	check(sprite.animation == &"disappear" and sprite.is_playing(), "idle and dialogue leave disappearance playing")
	dm.clear()
	await create_timer(0.75).timeout
	check(not keeper.visible, "disappear hides keeper when the clip ends")

	rm.enter_room(&"library_witness", &"default")
	await process_frame
	await process_frame
	rm.enter_room(&"decay_garden", &"default")
	await process_frame
	await process_frame
	check(keeper.play_disappear() and keeper.visible, "manual departure starts while visible")
	rm.enter_room(&"library_witness", &"default")
	await create_timer(0.75).timeout
	check(keeper.is_present() and sprite.animation == &"observe", "changing rooms cancels departure without hiding the new placement")
	print("KEEPANIM FAILURES=", failures)
	quit(1 if failures else 0)


func _check_combat(keeper: Node, sprite: AnimatedSprite2D, dm: Node) -> void:
	var target := Node2D.new()
	root.add_child(target)
	target.global_position = keeper.global_position + Vector2(200.0, -80.0)
	keeper.set_physics_process(false)
	keeper._player = target
	keeper.start_encounter(&"keeper_anim_audit")
	keeper.collision_mask = 0
	keeper._process_combat(0.01)
	check(sprite.animation == &"walk", "ordinary combat movement uses walk")
	dm.say("Shilda", "Dur.")
	check(sprite.animation == &"walk", "combat dialogue leaves the movement clip active")
	dm.clear()
	keeper._process_combat(1.0)
	keeper._process_combat(keeper.CHARGE_WINDUP)
	check(keeper._combat_phase == &"charge" and sprite.animation == &"dash", "charge windup transitions to dash")
	keeper._process_combat(0.01)
	keeper._face_idle()
	check(is_equal_approx(absf(keeper.velocity.x), keeper.CHARGE_SPEED) and sprite.animation == &"dash", "charge moves at combat speed and keeps dash")
	target.global_position.x = keeper.global_position.x + 50.0
	keeper._combat_phase = &"idle"
	keeper._combat_timer = 0.0
	keeper._process_combat(0.01)
	keeper._process_combat(keeper.CLAW_WINDUP)
	keeper._process_combat(0.01)
	keeper._face_idle()
	check(sprite.animation == &"attack" and sprite.is_playing(), "claw recovery and idle preserve the attack one-shot")
	keeper.end_encounter(false)
	keeper.set_physics_process(true)
	target.free()
