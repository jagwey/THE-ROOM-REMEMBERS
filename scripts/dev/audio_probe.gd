extends SceneTree
## Ses probu: prosedürel ses üretim süreleri + P2-2..P2-7 denetimleri.
## Pencereli:  godot --path . --audio-driver Dummy -s res://scripts/dev/audio_probe.gd
## Başsız:     godot --headless --path . --audio-driver Dummy -s res://scripts/dev/audio_probe.gd
## (başsızda AudioManager kapalı açılır; debug_force_enable() gerçek veriyollarını kurar.)
## Çıkış AudioManager.prepare_and_quit() ile — stderr'de "ObjectDB instances leaked" olmamalı (P2-5).

var _fails := 0


func check(ok: bool, msg: String) -> void:
	print("AUDIO_PROBE %s %s" % ["PASS" if ok else "FAIL", msg])
	if not ok:
		_fails += 1


func _initialize() -> void:
	await process_frame
	await process_frame
	var am: Node = root.get_node_or_null("AudioManager")
	if am == null:
		print("AUDIO_PROBE no AudioManager")
		quit(1)
		return
	if not bool(am.get("_enabled")):
		am.debug_force_enable()
	var t0 := Time.get_ticks_usec()
	var res: Dictionary = am.debug_generate_all()
	var total := Time.get_ticks_usec() - t0
	var sfx_total := 0
	var beds_total := 0
	for k in res:
		if String(k).contains(":"):
			beds_total += int(res[k])
		else:
			sfx_total += int(res[k])
		print("AUDIO_PROBE %s %.1f ms" % [k, float(res[k]) / 1000.0])
	print("AUDIO_PROBE sfx_total=%.0f ms beds_total=%.0f ms all=%.0f ms" % [sfx_total / 1000.0, beds_total / 1000.0, total / 1000.0])
	# exercise runtime API
	am.set_region(&"decay")
	am.play_sfx(&"seal_open")
	am.stinger(&"discovery")
	am.play_sfx(&"nope_unknown")
	am.set_master_volume(0.8)
	am.set_music_enabled(true)
	for i in 400:
		await process_frame
	print("AUDIO_PROBE runtime ok buses=%d streams_ready=%d" % [AudioServer.bus_count, (am.get("_streams") as Dictionary).size()])

	_check_p2_6(am)
	_check_p2_4_setup(am)
	await _check_p2_3(am)
	await _check_p2_2(am)
	await _check_p2_4_peak(am)
	_check_p2_7()
	print("AUDIO_PROBE p2 fails=%d" % _fails)
	am.prepare_and_quit(0 if _fails == 0 else 1)


# --- P2-6: müzik aç/kapa sıfır seviyede susturmayı bozmaz ----------------
func _check_p2_6(am: Node) -> void:
	var mi := AudioServer.get_bus_index("Music")
	am.set_music_volume(0.0)
	am.set_music_enabled(false)
	am.set_music_enabled(true)
	check(AudioServer.is_bus_mute(mi), "P2-6 volume(0)->off->on keeps Music muted")
	am.set_music_volume(0.8)
	am.set_music_enabled(false)
	am.set_music_volume(0.0)
	am.set_music_enabled(true)
	check(AudioServer.is_bus_mute(mi), "P2-6 off->volume(0)->on keeps Music muted")
	am.set_music_volume(0.7)
	am.set_music_enabled(false)
	check(AudioServer.is_bus_mute(mi), "P2-6 volume(0.7)->off mutes")
	am.set_music_enabled(true)
	check(not AudioServer.is_bus_mute(mi), "P2-6 volume(0.7)->on unmutes")
	am.set_music_volume(1.0)


# --- P2-4: SFX payı + Master sınırlayıcı kurulumu -------------------------
func _check_p2_4_setup(am: Node) -> void:
	var si := AudioServer.get_bus_index("SFX")
	var want: float = linear_to_db(float(am.get("_sfx_linear"))) + float(am.get("SFX_HEADROOM_DB"))
	check(absf(AudioServer.get_bus_volume_db(si) - want) < 0.01, "P2-4 SFX bus headroom %.1f dB" % AudioServer.get_bus_volume_db(si))
	var lim := false
	for k in AudioServer.get_bus_effect_count(0):
		var e := AudioServer.get_bus_effect(0, k)
		if e is AudioEffectHardLimiter or e is AudioEffectLimiter:
			lim = true
	check(lim, "P2-4 Master limiter present")


# --- P2-3: kısa müzik tek kanaldan, 120 ms içinde tek kez ------------------
func _check_p2_3(am: Node) -> void:
	await create_timer(0.2).timeout ## önceki stinger dedupe penceresinin dışına çık
	var before: int = int(am.get("debug_stinger_plays"))
	## library_shelf_order: puzzle_solved -> stinger(discovery) + _celebrate_solve -> play_sfx(discovery,-8)
	am.stinger(&"discovery")
	am.play_sfx(&"discovery", -8.0)
	await process_frame
	var plays: int = int(am.get("debug_stinger_plays")) - before
	check(plays == 1, "P2-3 discovery played once (plays=%d)" % plays)
	var on_sfx := false
	var disc: AudioStream = (am.get("_streams") as Dictionary).get("discovery")
	for p in (am.get("_sfx_players") as Array):
		if p.playing and p.stream == disc:
			on_sfx = true
	check(not on_sfx, "P2-3 discovery not on SFX bus")
	var sp: AudioStreamPlayer = am.get("_stinger_player")
	check(sp.playing and sp.bus == &"Music", "P2-3 discovery on stinger player (Music bus)")


# --- P2-2: başlıkta lanet katmanı sessiz; Devam Et odadan kurar ------------
func _check_p2_2(am: Node) -> void:
	root.get_node("CurseManager").set_curse(65.0)
	am.enter_title_mode()
	for i in 10:
		await process_frame
	var cp: AudioStreamPlayer = am.get("_curse_player")
	check(not cp.playing, "P2-2 title: curse layer silent")
	check(am.get("_region") == &"awakening", "P2-2 title: awakening bed")
	check(String(am.get("_music_track")) == "file:title", "MUSIC title: title.ogg cue (%s)" % am.get("_music_track"))
	am.play_sfx(&"curse_whisper", -4.0)
	var whisper: AudioStream = (am.get("_streams") as Dictionary).get("curse_whisper")
	var w_on := false
	for p in (am.get("_sfx_players") as Array):
		if p.playing and whisper != null and p.stream == whisper:
			w_on = true
	check(not w_on, "P2-2 title: in-game SFX blocked")
	am.resume_session(&"decay_garden")
	check(am.get("_region") == &"decay", "P2-2 resume: decay region from active room")
	check(String(am.get("_music_track")) == "file:decay", "MUSIC resume: decay.ogg region track (%s)" % am.get("_music_track"))
	var mch: Dictionary = (am.get("_chan") as Dictionary)[&"music"]
	var mp: AudioStreamPlayer = (mch["players"] as Array)[int(mch["cur"])]
	check(mp.playing and mp.bus == &"MusicBed" and mp.stream is AudioStreamOggVorbis, "MUSIC resume: ogg on MusicBed bus")
	check(AudioServer.get_bus_send(AudioServer.get_bus_index("MusicBed")) == &"Music", "MUSIC MusicBed -> Music send")
	am.call("_on_room_changed", &"decay_hall")
	check(String(am.get("_music_track")) == "file:decay", "MUSIC same region: no restart (%s)" % am.get("_music_track"))
	var mm: GDScript = load("res://scripts/audio/music_map.gd")
	var missing: Array = []
	for tid in (mm.get("TRACKS") as Dictionary):
		if not bool(mm.call("has_track", tid)):
			missing.append(tid)
	check(missing.is_empty(), "MUSIC map: all tracks present %s" % [missing])
	## Çatışma: "soul_enemy" grubunda is_engaged()=true düğüm -> combat_layer bölgenin ÜSTÜNE biner,
	## bölge parçası değişmez ve kısılır; temas bitince katman söner, kısma kalkar.
	var fake_src := GDScript.new()
	fake_src.source_code = "extends Node\nvar on := true\nfunc is_engaged() -> bool:\n\treturn on\n"
	fake_src.reload()
	var fake: Node = fake_src.new()
	fake.add_to_group("soul_enemy")
	root.add_child(fake)
	am.call("_update_combat_music", 1.0)
	var cpl: AudioStreamPlayer = am.get("_combat_player")
	check(bool(am.get("_combat_music")) and cpl.playing and cpl.bus == &"Music", "MUSIC combat: engaged -> combat_layer playing on Music")
	check(String(am.get("_music_track")) == "file:decay", "MUSIC combat: region track kept under layer (%s)" % am.get("_music_track"))
	am.call("_set_bed_duck", -4.0, 0.0)
	check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("MusicBed")), -4.0), "MUSIC combat: MusicBed ducked")
	fake.set("on", false)
	am.set("_combat_last_ms", Time.get_ticks_msec() - 60000)
	am.call("_update_combat_music", 1.0)
	check(not bool(am.get("_combat_music")), "MUSIC combat: disengaged -> layer released")
	check(String(am.get("_music_track")) == "file:decay", "MUSIC combat: disengaged -> region (%s)" % am.get("_music_track"))
	am.call("_on_room_changed", &"core_bloom_garden")
	check(String(am.get("_music_track")) == "file:decay_bloom", "MUSIC room route: core_bloom_garden -> decay_bloom (%s)" % am.get("_music_track"))
	fake.queue_free()
	var t := Time.get_ticks_msec()
	while not cp.playing and Time.get_ticks_msec() - t < 8000:
		await process_frame
	check(cp.playing, "P2-2 resume: curse bed playing at curse 65")
	root.get_node("CurseManager").set_curse(0.0)


# --- P2-4: eşzamanlı hurt + death_chord + sword_hit tepe < 1.0 -------------
func _check_p2_4_peak(am: Node) -> void:
	am.set_master_volume(1.0)
	am.set_sfx_volume(1.0)
	var cap := AudioEffectCapture.new()
	cap.buffer_length = 2.0
	AudioServer.add_bus_effect(0, cap) ## Master sonunda (sınırlayıcıdan sonra)
	for id in [&"hurt", &"death_chord", &"sword_hit"]:
		am.call("_get_sound", id)
	for trial in 3:
		await create_timer(0.1).timeout
		cap.clear_buffer()
		am.play_sfx(&"hurt")
		am.play_sfx(&"death_chord")
		am.play_sfx(&"sword_hit")
		var peak := 0.0
		var clipped := 0
		var samples := 0
		var t := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t < 1800:
			await process_frame
			var n := cap.get_frames_available()
			if n > 0:
				for v in cap.get_buffer(n):
					var m := maxf(absf(v.x), absf(v.y))
					peak = maxf(peak, m)
					if m >= 1.0:
						clipped += 1
				samples += n
		check(samples > 0 and peak < 1.0 and clipped == 0, "P2-4 trial %d peak=%.4f clipped=%d frames=%d" % [trial + 1, peak, clipped, samples])
	for k in range(AudioServer.get_bus_effect_count(0) - 1, -1, -1):
		if AudioServer.get_bus_effect(0, k) == cap:
			AudioServer.remove_bus_effect(0, k)


# --- P2-7: animations.json == çalışma zamanı SpriteFrames -------------------
func _check_p2_7() -> void:
	var f := FileAccess.open("res://data/meta/animations.json", FileAccess.READ)
	var doc: Dictionary = JSON.parse_string(f.get_as_text())
	var sets := {
		"noroi": load("res://assets/characters/noroi.tres"),
		"keeper": load("res://assets/characters/keeper.tres"),
		"x": load("res://scripts/story/final_x_actor.gd")._build_frames(),
	}
	for key in sets:
		var sf: SpriteFrames = sets[key]
		var anims: Dictionary = doc[key]["animations"]
		_compare(key, sf, anims, func(e: Variant) -> Array: return [int(e["frames"]), float(e["fps"]), bool(e["loop"])])
		if doc[key].has("sheet") and doc[key].has("sheet_size"):
			var sheet := load(String(doc[key]["sheet"])) as Texture2D
			var sz: Array = doc[key]["sheet_size"]
			check(sheet != null and int(sheet.get_width()) == int(sz[0]) and int(sheet.get_height()) == int(sz[1]),
				"P2-7 %s sheet_size %s" % [key, sz])
		if doc[key].has("cell"):
			var cell: Array = doc[key]["cell"]
			var ok_cell := true
			for anim in sf.get_animation_names():
				for fi in sf.get_frame_count(anim):
					var tex := sf.get_frame_texture(anim, fi)
					if tex == null or int(tex.get_width()) != int(cell[0]) or int(tex.get_height()) != int(cell[1]):
						ok_cell = false
						break
					if key == "x" and tex is AtlasTexture:
						var want_y := int(anims[String(anim)]["row"]) * int(cell[1])
						if int((tex as AtlasTexture).region.position.y) != want_y:
							ok_cell = false
							break
			check(ok_cell, "P2-7 %s cell/row parity %s" % [key, cell])
	_compare("npc", load("res://assets/characters/npc.tres"), doc["npc"],
		func(e: Variant) -> Array: return [(e[0] as Array).size(), float(e[1]), bool(e[2])])


func _compare(tag: String, sf: SpriteFrames, anims: Dictionary, spec: Callable) -> void:
	var runtime := sf.get_animation_names()
	var bad: Array[String] = []
	for n in runtime:
		if not anims.has(String(n)):
			bad.append("%s missing in json" % n)
			continue
		var want: Array = spec.call(anims[String(n)])
		var got := [sf.get_frame_count(n), sf.get_animation_speed(n), sf.get_animation_loop(n)]
		if want[0] != got[0] or not is_equal_approx(want[1], got[1]) or want[2] != got[2]:
			bad.append("%s json=%s runtime=%s" % [n, want, got])
	for n in anims:
		if not runtime.has(StringName(n)):
			bad.append("%s not in runtime" % n)
	check(bad.is_empty(), "P2-7 %s animations parity (%d) %s" % [tag, runtime.size(), ", ".join(bad)])
