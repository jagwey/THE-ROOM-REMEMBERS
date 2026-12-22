extends SceneTree
## v1.23 S1 Ses Denetimi — 31 oda (PROGRESS_ORDER) + tüm yaşam döngüsü geçişleri (headless, Dummy sürücü).
## Kullanım: ~/.cache/trr_qa/bin/trr v4 test v123_audio_audit.gd

const MusicMap := preload("res://scripts/audio/music_map.gd")

var _fails: int = 0
var _warns: int = 0
var _am: Node
var _rm: Node
var _gs: Node
var _dm: Node
var _main: Node


func _check(ok: bool, tag: String, detail: String = "") -> void:
	var line := "V123_AUDIO %s %s%s" % ["PASS" if ok else "FAIL", tag, (" | " + detail) if detail != "" else ""]
	print(line)
	if not ok:
		_fails += 1


func _music_players() -> Array:
	var ch: Dictionary = (_am.get("_chan") as Dictionary)[&"music"]
	return ch["players"] as Array


func _music_cur() -> int:
	var ch: Dictionary = (_am.get("_chan") as Dictionary)[&"music"]
	return int(ch["cur"])


func _active_music_player() -> AudioStreamPlayer:
	var cur := _music_cur()
	var ps := _music_players()
	if cur < 0 or cur >= ps.size():
		return null
	return ps[cur] as AudioStreamPlayer


func _other_music_player() -> AudioStreamPlayer:
	var cur := _music_cur()
	var ps := _music_players()
	if cur < 0 or ps.size() < 2:
		return null
	return ps[1 - cur] as AudioStreamPlayer


func _wait_real(sec: float) -> void:
	var t0 := Time.get_ticks_msec()
	var target := int(sec * 1000.0)
	while Time.get_ticks_msec() - t0 < target:
		await process_frame


func _wait_tweens_done(max_sec: float = 3.5) -> void:
	var t0 := Time.get_ticks_msec()
	var cap := int(max_sec * 1000.0)
	while Time.get_ticks_msec() - t0 < cap:
		var mch: Dictionary = (_am.get("_chan") as Dictionary)[&"music"]
		var tw_m: Tween = mch.get("tween")
		var tw_mood: Tween = _am.get("_mood_tween")
		var tw_duck: Tween = _am.get("_duck_tween")
		var tw_cb: Tween = _am.get("_combat_tween")
		var busy := (tw_m != null and tw_m.is_valid() and tw_m.is_running()) \
			or (tw_mood != null and tw_mood.is_valid() and tw_mood.is_running()) \
			or (tw_duck != null and tw_duck.is_valid() and tw_duck.is_running()) \
			or (tw_cb != null and tw_cb.is_valid() and tw_cb.is_running())
		if not busy:
			break
		await process_frame
	await process_frame


## Dummy ses sürücüsü karışım adımı ~93 ms (4096/44100 sn) ve paralel CPU yükünde uzayabilir.
## Sabit 0.09 sn beklemek yerine konum ilerleyene dek en çok max_wait_sec (varsayılan 1.0 sn) bekler,
## ilerlediği karede hemen döner; gerçekten durmuş/askıya alınmış oynatıcıyı yakalar.
func _sample_advance(p: AudioStreamPlayer, max_wait_sec: float = 1.0) -> Array:
	if p == null or not p.playing:
		return [0.0, 0.0, false, 0]
	var p0 := p.get_playback_position()
	var slen := p.stream.get_length() if p.stream != null else 0.0
	var t0 := Time.get_ticks_msec()
	var cap := int(max_wait_sec * 1000.0)
	var p1 := p0
	while Time.get_ticks_msec() - t0 < cap:
		await process_frame
		if not p.playing:
			return [p0, -1.0, false, Time.get_ticks_msec() - t0]
		p1 = p.get_playback_position()
		var advanced := (p1 > p0 + 0.005) or (slen > 0.0 and p0 > slen - 0.5 and p1 >= 0.0 and p1 < 0.5)
		if advanced:
			return [p0, p1, true, Time.get_ticks_msec() - t0]
	return [p0, p1, false, Time.get_ticks_msec() - t0]


func _bus_state() -> Dictionary:
	var mi := AudioServer.get_bus_index("Music")
	var bi := AudioServer.get_bus_index("MusicBed")
	var ai := AudioServer.get_bus_index("Ambience")
	return {
		"music_db": AudioServer.get_bus_volume_db(mi) if mi >= 0 else -999.0,
		"music_mute": AudioServer.is_bus_mute(mi) if mi >= 0 else true,
		"bed_db": AudioServer.get_bus_volume_db(bi) if bi >= 0 else -999.0,
		"amb_db": AudioServer.get_bus_volume_db(ai) if ai >= 0 else -999.0,
		"lpf_hz": float(_am.get("_bed_lpf_hz")),
	}


func _initialize() -> void:
	var t_start := Time.get_ticks_msec()
	await process_frame
	await process_frame
	_am = root.get_node_or_null("AudioManager")
	_rm = root.get_node_or_null("RoomManager")
	_gs = root.get_node_or_null("GameState")
	_dm = root.get_node_or_null("DeathManager")
	if _am == null or _rm == null:
		print("V123_AUDIO FAIL missing autoloads")
		quit(1)
		return

	if not bool(_am.get("_enabled")):
		_am.debug_force_enable()

	var packed := load("res://scenes/main/main.tscn") as PackedScene
	_main = packed.instantiate()
	root.add_child(_main)
	current_scene = _main
	for _i in 6:
		await process_frame
	var dlg := root.get_node_or_null("DialogueManager")
	if dlg != null and bool(dlg.get("is_open")):
		dlg.call("clear")

	await _audit_all_31_rooms()
	await _audit_ogg_loop_and_stalled_neg_control()
	await _audit_stopped_player_same_region()
	await _audit_ending_and_return()
	await _audit_title_continue()
	await _audit_death_respawn()
	await _audit_cutscene_duck()
	await _audit_combat_layer()
	await _audit_background_resume()
	await _audit_rapid_room_switches()

	var elapsed := float(Time.get_ticks_msec() - t_start) / 1000.0
	print("V123_AUDIO SUMMARY fails=%d warns=%d elapsed=%.1fs" % [_fails, _warns, elapsed])
	_am.prepare_and_quit(0 if _fails == 0 else 1)


func _audit_all_31_rooms() -> void:
	print("=== SECTION 1: 31 ROOMS (PROGRESS_ORDER) ===")
	var order: PackedStringArray = _rm.get("PROGRESS_ORDER")
	_check(order.size() == 31, "room_count_31", "size=%d" % order.size())

	var prev_track := ""
	var prev_cur := -1
	var prev_pos := 0.0
	for idx in order.size():
		var rid := StringName(order[idx])
		var code: String = String(_rm.call("get_room_code", rid))
		var region: String = String(_am.call("region_for_room", rid))
		var want_tid := MusicMap.track_for_room(String(rid), region)
		var want_key := "file:%s" % want_tid
		var want_db := MusicMap.effective_db_for(want_tid, String(rid))
		var mood := MusicMap.mood_for_room(String(rid))
		var want_lpf: float = float(mood["lpf_hz"])
		var want_pitch: float = float(mood["pitch"])

		_rm.call("enter_room", rid, &"default", false)
		await process_frame
		await process_frame

		var track_changed := (want_key != prev_track)
		var p_imm := _active_music_player()
		var imm_pos := p_imm.get_playback_position() if (p_imm != null and p_imm.playing) else -1.0
		var imm_cur := _music_cur()

		if not track_changed and prev_cur >= 0:
			var same_player := (imm_cur == prev_cur)
			var no_restart := (imm_pos >= prev_pos - 0.05) or (imm_pos < 1.0 and prev_pos > 20.0)
			_check(same_player and no_restart, "continuity_%s" % String(rid),
				"cur=%d->%d pos=%.2f->%.2f" % [prev_cur, imm_cur, prev_pos, imm_pos])

		if track_changed or MusicMap.ROOM_MOODS.has(String(rid)) or absf(float(_am.get("_bed_lpf_hz")) - want_lpf) > 10.0:
			await _wait_tweens_done(3.5)

		var got_key := String(_am.get("_music_track"))
		var p := _active_music_player()
		var other := _other_music_player()
		var adv := await _sample_advance(p, 1.0)
		var bs := _bus_state()
		var loop_flag := false
		var slen := 0.0
		if p != null and p.stream != null:
			slen = p.stream.get_length()
			if "loop" in p.stream:
				loop_flag = bool(p.stream.get("loop"))

		var actual_db := p.volume_db if p != null else -999.0
		var actual_pitch := p.pitch_scale if p != null else -1.0
		var playing := p != null and p.playing
		var other_stopped := (other == null) or (not other.playing)
		var db_ok := absf(actual_db - want_db) <= 0.6
		var pitch_ok := absf(actual_pitch - want_pitch) <= 0.02
		var lpf_ok := absf(float(bs["lpf_hz"]) - want_lpf) <= 50.0
		var combat_in_room := bool(_am.call("_has_engaged_soul_enemy"))
		var bed_ok := combat_in_room or absf(float(bs["bed_db"])) < 0.3
		var ok := (got_key == want_key) and playing and bool(adv[2]) and db_ok and pitch_ok and lpf_ok and other_stopped and (not bool(bs["music_mute"])) and bed_ok and loop_flag

		print("ROOM_ROW|%s|%s|%s|%s|%s|playing=%s|other_stop=%s|loop=%s|target_db=%.1f|actual_db=%.1f|bed_db=%.1f|lpf=%.0f|pitch=%.2f|pos=%.2f->%.2f(%dms)|adv=%s|len=%.2f" % [
			code, String(rid), region, want_tid, got_key, str(playing), str(other_stopped), str(loop_flag),
			want_db, actual_db, float(bs["bed_db"]), float(bs["lpf_hz"]), actual_pitch,
			float(adv[0]), float(adv[1]), int(adv[3]), str(adv[2]), slen
		])
		if not ok:
			_check(false, "room_%s_%s" % [code, String(rid)],
				"got=%s want=%s play=%s other_stop=%s loop=%s db=%.1f/%.1f pitch=%.2f/%.2f lpf=%.0f/%.0f bed=%.1f adv=%s" % [
					got_key, want_key, str(playing), str(other_stopped), str(loop_flag),
					actual_db, want_db, actual_pitch, want_pitch, float(bs["lpf_hz"]), want_lpf,
					float(bs["bed_db"]), str(adv[2])])

		prev_track = got_key
		prev_cur = _music_cur()
		prev_pos = float(adv[1])


## Section 1 sonu zaten ODA 30 (core) üzerinde: ek crossfade beklemeden loop wrap + negatif kontrol.
func _audit_ogg_loop_and_stalled_neg_control() -> void:
	print("=== SECTION 2: OGG LOOP WRAP-AROUND & STALLED NEGATIVE CONTROL ===")
	var p := _active_music_player()
	if p == null or p.stream == null:
		_check(false, "ogg_loop_wrap", "no active player/stream")
		return
	## Negatif kontrol: stream_paused=true yapılmış oynatıcı _sample_advance tarafından FAIL (adv=false) yakalanmalı.
	p.stream_paused = true
	var paused_adv := await _sample_advance(p, 0.25)
	_check(not bool(paused_adv[2]), "paused_player_caught_as_stalled",
		"pos=%.2f->%.2f wait=%dms adv=%s" % [float(paused_adv[0]), float(paused_adv[1]), int(paused_adv[3]), str(paused_adv[2])])
	p.stream_paused = false
	var resumed_adv := await _sample_advance(p, 1.0)
	_check(bool(resumed_adv[2]), "unpaused_player_advances_again",
		"pos=%.2f->%.2f wait=%dms adv=%s" % [float(resumed_adv[0]), float(resumed_adv[1]), int(resumed_adv[3]), str(resumed_adv[2])])

	var slen := p.stream.get_length()
	var loop_prop := bool(p.stream.get("loop")) if ("loop" in p.stream) else false
	p.seek(maxf(slen - 0.15, 0.0))
	await _wait_real(0.35)
	var still_playing := p.playing
	var pos_after := p.get_playback_position()
	_check(still_playing and pos_after < 2.0, "ogg_loop_wrap",
		"stream_loop=%s len=%.2f playing_after_end=%s pos=%.2f" % [str(loop_prop), slen, str(still_playing), pos_after])


## Zaten core bölgesindeyiz (ODA 30) -> durdurup ODA 27'ye geçerek aynı bölgede kurtarmayı test et.
func _audit_stopped_player_same_region() -> void:
	print("=== SECTION 3: STOPPED PLAYER RECOVERY IN SAME REGION ===")
	var p := _active_music_player()
	if p != null:
		p.stop()
	_rm.call("enter_room", &"core_seal_chamber", &"default", false)
	await _wait_tweens_done(1.8)
	var p2 := _active_music_player()
	var adv := await _sample_advance(p2, 1.0)
	_check(
		p2 != null and p2.playing and bool(adv[2]),
		"stopped_player_recovers_on_same_region_room",
		"track=%s play=%s db=%.1f pos=%.2f->%.2f(%dms)" % [
			String(_am.get("_music_track")), str(p2 != null and p2.playing),
			p2.volume_db if p2 else -999.0, float(adv[0]), float(adv[1]), int(adv[3])]
	)


func _audit_ending_and_return() -> void:
	print("=== SECTION 4: ENDING -> TITLE -> RESUME ===")
	_am.call("_on_ending", &"part_one")
	await _wait_real(0.1)
	_check(String(_am.get("_music_track")) == "file:finale", "ending_starts_finale", "track=%s" % String(_am.get("_music_track")))
	_am.call("enter_title_mode")
	await _wait_real(0.1)
	_am.call("resume_session", &"awakening")
	await _wait_tweens_done(3.0)
	var p := _active_music_player()
	var adv := await _sample_advance(p, 1.0)
	_check(
		String(_am.get("_music_track")) == "file:awakening" and p != null and p.playing and bool(adv[2]),
		"ending_return_recovers_awakening",
		"track=%s play=%s pos=%.2f->%.2f(%dms)" % [String(_am.get("_music_track")), str(p != null and p.playing), float(adv[0]), float(adv[1]), int(adv[3])]
	)


func _audit_title_continue() -> void:
	print("=== SECTION 5: TITLE -> CONTINUE ===")
	## awakening zaten Section 4'te doğrulandı; burada özel oda rotası (awakening_s_room) + farklı bölge (library_hall) test edilir.
	for target_room in [&"awakening_s_room", &"library_hall"]:
		_am.call("enter_title_mode")
		await _wait_real(0.1)
		_check(String(_am.get("_music_track")) == "file:title", "title_enter_%s" % String(target_room),
			"track=%s" % String(_am.get("_music_track")))
		_am.call("resume_session", target_room)
		await _wait_tweens_done(3.2)
		var region := String(_am.call("region_for_room", target_room))
		var want_tid := MusicMap.track_for_room(String(target_room), region)
		var p := _active_music_player()
		var adv := await _sample_advance(p, 1.0)
		var want_db := MusicMap.effective_db_for(want_tid, String(target_room))
		_check(
			String(_am.get("_music_track")) == "file:%s" % want_tid and p != null and p.playing and bool(adv[2]) and absf(p.volume_db - want_db) <= 0.6,
			"title_resume_%s" % String(target_room),
			"track=%s play=%s db=%.1f/%.1f pos=%.2f->%.2f(%dms)" % [
				String(_am.get("_music_track")), str(p != null and p.playing),
				p.volume_db if p else -999.0, want_db, float(adv[0]), float(adv[1]), int(adv[3])]
		)


func _audit_death_respawn() -> void:
	print("=== SECTION 6: DEATH + RESPAWN ===")
	## library_hall zaten açık -> önce orada ölüm+doğuş, sonra awakening'de ölüm+doğuş.
	for rid in [&"library_hall", &"awakening"]:
		if _rm.call("get_active_room_id") != rid:
			_rm.call("enter_room", rid, &"default", false)
			await _wait_tweens_done(3.0)
		var before_track := String(_am.get("_music_track"))
		_dm.call("request_death", &"hazard")
		var t0 := Time.get_ticks_msec()
		while bool(_dm.get("is_dying")) and Time.get_ticks_msec() - t0 < 8000:
			await process_frame
		await _wait_real(0.1)
		var p := _active_music_player()
		var adv := await _sample_advance(p, 1.0)
		var bs := _bus_state()
		_check(
			String(_am.get("_music_track")) == before_track and p != null and p.playing and bool(adv[2]) and absf(float(bs["bed_db"])) < 0.2,
			"death_respawn_%s" % String(rid),
			"track=%s/%s play=%s db=%.1f bed=%.1f pos=%.2f->%.2f(%dms)" % [
				String(_am.get("_music_track")), before_track, str(p != null and p.playing),
				p.volume_db if p else -999.0, float(bs["bed_db"]), float(adv[0]), float(adv[1]), int(adv[3])]
		)


func _audit_cutscene_duck() -> void:
	print("=== SECTION 7: CUTSCENE DUCK & RECOVERY ===")
	## Zaten awakening aktif — doğrudan ducking + resume temizliği test edilir.
	_am.call("set_cinematic_duck", true)
	await _wait_tweens_done(0.6)
	var bs_in := _bus_state()
	_check(absf(float(bs_in["bed_db"]) - (-6.0)) < 0.5, "cutscene_duck_in", "bed_db=%.2f" % float(bs_in["bed_db"]))
	_am.call("set_cinematic_duck", false)
	await _wait_tweens_done(0.6)
	var bs_out := _bus_state()
	var p := _active_music_player()
	var adv := await _sample_advance(p, 1.0)
	_check(absf(float(bs_out["bed_db"])) < 0.3 and p != null and p.playing and bool(adv[2]), "cutscene_duck_out",
		"bed_db=%.2f play=%s adv=%s" % [float(bs_out["bed_db"]), str(p != null and p.playing), str(adv[2])])

	_am.call("set_cinematic_duck", true)
	await _wait_tweens_done(0.5)
	_am.call("resume_session", &"awakening")
	await _wait_tweens_done(0.5)
	var bs_leak := _bus_state()
	_check(not bool(_am.call("is_cinematic_ducked")) and absf(float(bs_leak["bed_db"])) < 0.3,
		"cutscene_duck_cleared_on_resume", "ducked=%s bed_db=%.2f" % [str(_am.call("is_cinematic_ducked")), float(bs_leak["bed_db"])])


func _audit_combat_layer() -> void:
	print("=== SECTION 8: COMBAT LAYER ENTER/EXIT ===")
	var fake_src := GDScript.new()
	fake_src.source_code = "extends Node\nvar on := true\nfunc is_engaged() -> bool:\n\treturn on\n"
	fake_src.reload()
	var fake: Node = fake_src.new()
	fake.add_to_group("soul_enemy")
	root.add_child(fake)

	_am.call("_update_combat_music", 1.0)
	await _wait_tweens_done(1.2)
	var cp: AudioStreamPlayer = _am.get("_combat_player")
	var bs_in := _bus_state()
	_check(bool(_am.get("_combat_music")) and cp.playing and float(bs_in["bed_db"]) < -3.0,
		"combat_enter", "combat_play=%s combat_db=%.1f bed_db=%.1f" % [str(cp.playing), cp.volume_db, float(bs_in["bed_db"])])

	## Çatışma aktifken sakin odaya (mirrors_reverse) geç -> çatışma hemen sönmeli
	fake.set("on", false)
	_rm.call("enter_room", &"mirrors_reverse", &"default", false)
	await _wait_tweens_done(3.0)
	var bs_room := _bus_state()
	_check(not bool(_am.get("_combat_music")) and not cp.playing and absf(float(bs_room["bed_db"])) < 0.3,
		"combat_clears_on_peaceful_room_change",
		"combat_play=%s bed_db=%.2f" % [str(cp.playing), float(bs_room["bed_db"])])

	## Normal çatışma giriş + bitiş döngüsü (mirrors_reverse üstünde)
	fake.set("on", true)
	_am.call("_update_combat_music", 1.0)
	await _wait_tweens_done(1.2)
	fake.set("on", false)
	_am.set("_combat_last_ms", Time.get_ticks_msec() - 60000)
	_am.call("_update_combat_music", 1.0)
	await _wait_tweens_done(MusicMap.COMBAT_OUT_SEC + 0.5)
	var bs_out := _bus_state()
	var p := _active_music_player()
	var adv := await _sample_advance(p, 1.0)
	_check(not bool(_am.get("_combat_music")) and not cp.playing and absf(float(bs_out["bed_db"])) < 0.3 and p != null and p.playing and bool(adv[2]),
		"combat_exit", "combat_play=%s bed_db=%.2f bed_play=%s adv=%s" % [str(cp.playing), float(bs_out["bed_db"]), str(p != null and p.playing), str(adv[2])])
	fake.queue_free()


## Zaten mirrors_reverse üstündeyiz -> ek crossfade beklemeden arka plan kurtarma testi.
func _audit_background_resume() -> void:
	print("=== SECTION 9: APP BACKGROUND -> FOREGROUND ===")
	var p_before := _active_music_player()
	var track_before := String(_am.get("_music_track"))
	root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	root.propagate_notification(NOTIFICATION_APPLICATION_PAUSED)
	await _wait_real(0.1)
	if p_before != null:
		p_before.stop()
	await _wait_real(0.08)
	root.propagate_notification(NOTIFICATION_APPLICATION_RESUMED)
	root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await _wait_tweens_done(0.8)
	var p_after := _active_music_player()
	var adv := await _sample_advance(p_after, 1.0)
	_check(
		String(_am.get("_music_track")) == track_before and p_after != null and p_after.playing and bool(adv[2]),
		"background_resume_recovers_music",
		"track=%s play=%s db=%.1f pos=%.2f->%.2f(%dms)" % [
			String(_am.get("_music_track")), str(p_after != null and p_after.playing),
			p_after.volume_db if p_after else -999.0, float(adv[0]), float(adv[1]), int(adv[3])]
	)


func _audit_rapid_room_switches() -> void:
	print("=== SECTION 10: RAPID BACK-AND-FORTH ROOM SWITCHES ===")
	var seq: Array[StringName] = [
		&"awakening", &"awakening_s_room", &"awakening",
		&"decay_vines", &"awakening", &"decay_vines",
		&"library_hall", &"decay_vines",
	]
	for rid in seq:
		_rm.call("enter_room", rid, &"default", false)
		await _wait_real(0.06)
	await _wait_tweens_done(3.0)
	var ps := _music_players()
	var playing_count := 0
	for pl in ps:
		if (pl as AudioStreamPlayer).playing:
			playing_count += 1
	var p := _active_music_player()
	var other := _other_music_player()
	var adv := await _sample_advance(p, 1.0)
	var want_db := MusicMap.effective_db_for("decay", "decay_vines")
	_check(
		String(_am.get("_music_track")) == "file:decay" and playing_count == 1 and p != null and p.playing and (other == null or not other.playing) and absf(p.volume_db - want_db) <= 0.6 and bool(adv[2]),
		"rapid_switches_clean_single_player",
		"track=%s playing_count=%d cur_db=%.1f/%.1f other_play=%s pos=%.2f->%.2f(%dms)" % [
			String(_am.get("_music_track")), playing_count, p.volume_db if p else -999.0, want_db,
			str(other != null and other.playing), float(adv[0]), float(adv[1]), int(adv[3])]
	)
