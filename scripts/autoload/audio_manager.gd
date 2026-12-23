extends Node
## Procedural audio (no files): SFX pool, region ambience/music beds, curse hiss, stingers.
## Synthesis runs on one low-priority worker thread (scripts/audio/synth_job.gd), so boot never
## stalls; sounds requested before they are ready are rendered synchronously. No-op in headless/test.

const SynthJob := preload("res://scripts/audio/synth_job.gd")
const SoundBank := preload("res://scripts/audio/sound_bank.gd")
## Dosya müziği eşlemesi (bölge/oda/durum -> parça + dB): scripts/audio/music_map.gd.
const MusicMap := preload("res://scripts/audio/music_map.gd")

const VOICES := 8
const XFADE_SEC := 1.5
## Bölge müziği bu alt veri yolunda çalar (-> Music); çatışma katmanı doğrudan Music'te, böylece
## yalnız bölge parçası kısılır (duck), katman kısılmaz. Müzik sürgüsü/sessiz Music'te ikisine birden etki eder.
const MUSIC_BED_BUS := "MusicBed"
const MUSIC_DB := -9.0
const CINEMATIC_DUCK_DB := -6.0
const CINEMATIC_AMB_DUCK_DB := -9.0
const CINEMATIC_DUCK_IN_SEC := 0.40
const CINEMATIC_DUCK_OUT_SEC := 0.45
const COMBAT_POLL_SEC := 0.4
const COMBAT_ROOM_EXIT_FADE_SEC := 0.8
const AMB_DB := -11.0
const FOOT_INTERVAL := 0.28
const TYPE_INTERVAL := 0.045
## Uzun / ağır SFX'lerin aynı anda üst üste binip metalik flanging yapmaması için tür bazlı bekleme (ms).
const SFX_COOLDOWN_MS := {
	&"corpse_drag": 160,
	&"seal_open": 200,
	&"curse_whisper": 450,
	&"clock_tick": 120,
	&"plate_press": 90,
	&"wall_crack": 90,
	&"wall_break": 180,
}
const MUSIC_WATCHDOG_SEC := 1.0
## P2-4: yoğun efekt yığınları için SFX kanalında ~3 dB pay; Master sonunda sınırlayıcı.
const SFX_HEADROOM_DB := -3.0
const LIMITER_CEILING_DB := -0.5
const LIMITER_THRESHOLD_DB := -1.5
## P2-3: aynı kısa müziğin (ör. discovery) bu pencerede ikinci kez tetiklenmesi yutulur.
const STINGER_DEDUPE_MS := 120
## P2-5: çıkışta ses sürücüsünün durdurulan oynatıcıları boşaltması için gereken karışım (mix) adımı
## sayısı; üst sınır yalnız sürücü takılırsa çıkışı kilitlememek için emniyettir (gecikme değil).
const QUIT_DRAIN_MIXES := 2
const QUIT_DRAIN_MAX_FRAMES := 90

var _enabled: bool = false
var _streams: Dictionary = {}
var _queue: Array = [] ## of [key: String, kind: StringName, id: StringName]; guarded by _mutex
var _done: Array = [] ## of [key, stream, usec]; guarded by _mutex
var _mutex: Mutex = Mutex.new()
var _sem: Semaphore = Semaphore.new()
var _thread: Thread
var _exit: bool = false
var _busy_key: String = ""
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_next: int = 0
var _last_play_ms: Dictionary = {}
var _stinger_player: AudioStreamPlayer
var _region: StringName = &""
var _chan: Dictionary = {} ## "music"/"amb" -> {players, cur, tween}
var _curse_player: AudioStreamPlayer
var _curse_db: float = -80.0
var _curse_target_db: float = -80.0
var _curse_value: float = 0.0
var _master_linear: float = 1.0
var _music_on: bool = true
var _music_linear: float = 1.0 ## Müzik ses seviyesi (Music bus)
var _sfx_linear: float = 1.0 ## Efekt ses seviyesi (SFX bus)
var _boot_delay: int = 3
var _player_node: CharacterBody2D
var _player_poll: float = 0.0
var _foot_t: float = 0.0
var _foot_alt: bool = false
var _anim_step_ms: int = -10000 ## Son animasyon-senkron adım; varken zamanlayıcı susar (çift ses yok).
var _typing: bool = false
var _type_t: float = 0.0
var _type_age: float = 0.0
var _type_speaker: String = ""
var _blips: Dictionary = {} ## speaker key -> AudioStreamWAV (prosedürel diyalog blip'i)
var _gen_log: Dictionary = {} ## key -> usec (debug)
## P2-2: başlık açıkken lanet katmanı ve oyun içi kısa sesler susar; çıkış resume_session() ile.
var _title_mode: bool = false
## P2-3: son kısa müzik (stinger) kimliği + zamanı (çift kanal / çift tetik engeli).
var _last_stinger_id: StringName = &""
var _last_stinger_ms: int = -100000
## P2-5: çıkış başladı; yeni ses isteği kabul edilmez.
var _shutting_down: bool = false
var _quit_requested: bool = false
var _master_limiter: AudioEffect
## Test sayacı: gerçekten başlatılan kısa müzik sayısı (P2-3 tek-çalma doğrulaması).
var debug_stinger_plays: int = 0
## Dosya müziği (assets/audio/music, CC0): çalan parça anahtarı ("file:<id>" veya "music:<bölge>").
var _music_track: String = ""
var _room_id: StringName = &""
var _combat_music: bool = false
var _finale_music: bool = false
var _combat_poll: float = 0.0
var _combat_last_ms: int = -100000
## Paralel çatışma katmanı (MusicMap CUES["combat"]); bölge parçasının yerine geçmez, üstüne biner.
var _combat_player: AudioStreamPlayer
var _combat_tween: Tween
var _duck_tween: Tween
var _stinger_tween: Tween
var _bed_duck_db: float = 0.0
var _amb_duck_db: float = 0.0
var _cinematic_duck: bool = false
## v1.23: bölge içi oda atmosfer ayrışması (LPF + perde + dB, parça baştan başlamaz) ve mobil kurtarma.
var _bed_lpf: AudioEffectLowPassFilter
var _bed_lpf_idx: int = -1
var _bed_lpf_hz: float = MusicMap.DEFAULT_LPF_HZ
var _mood_pitch: float = 1.0
var _mood_tween: Tween
var _app_paused: bool = false
var _saved_music_pos: float = 0.0
var _saved_amb_pos: float = 0.0
var _music_watchdog_t: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_enabled = not _is_headless_or_test()
	if not _enabled:
		set_process(false)
		return
	_setup_buses()
	_setup_players()
	_connect_hooks()
	_enqueue_boot()
	_thread = Thread.new()
	_thread.start(_worker, Thread.PRIORITY_LOW)


## Yalnız test/araç: başsız (headless) / TORIMON_TEST çalıştırmada kapalı olan ses sistemini
## gerçek veriyolları + oynatıcılar + sentez iş parçacığıyla açar (Dummy sürücüyle ölçüm için).
func debug_force_enable() -> void:
	if _enabled:
		return
	_enabled = true
	_setup_buses()
	_setup_players()
	_connect_hooks()
	_enqueue_boot()
	_thread = Thread.new()
	_thread.start(_worker, Thread.PRIORITY_LOW)
	set_process(true)


func _exit_tree() -> void:
	if _enabled:
		for c in get_children():
			if c is AudioStreamPlayer:
				(c as AudioStreamPlayer).stop()
				(c as AudioStreamPlayer).stream = null
		_streams.clear()
		for bname in ["Music", "SFX", "Ambience", MUSIC_BED_BUS]:
			var bi := AudioServer.get_bus_index(bname)
			while bi >= 0 and AudioServer.get_bus_effect_count(bi) > 0:
				AudioServer.remove_bus_effect(bi, 0)
		_bed_lpf = null
		_bed_lpf_idx = -1
		_remove_master_limiter()
	if _thread != null and _thread.is_started():
		_mutex.lock()
		_exit = true
		_mutex.unlock()
		_sem.post()
		_thread.wait_to_finish()


func _is_headless_or_test() -> bool:
	if DisplayServer.get_name() == "headless":
		return true
	if OS.get_environment("TORIMON_SMOKE") == "1" or OS.get_environment("TORIMON_TEST") == "1":
		return true
	return false


# --- public API ----------------------------------------------------------

func play_sfx(id: StringName, volume_db: float = 0.0, pitch: float = -1.0) -> void:
	if not _enabled or _shutting_down:
		return
	## P2-3: kısa müzikler (discovery, ending_good) her zaman tek kanaldan — stinger yolundan — çalar.
	if SoundBank.STINGER_IDS.has(id):
		stinger(id)
		return
	## P2-2: başlıkta yalnız arayüz sesleri; oyun içi kısa sesler (fısıltı, adım...) susar.
	if _title_mode and not String(id).begins_with("ui_"):
		return
	var s := _get_sound(id)
	if s == null:
		return
	var now := Time.get_ticks_msec()
	var cooldown: int = int(SFX_COOLDOWN_MS.get(id, 25))
	if now - int(_last_play_ms.get(id, -1000)) < cooldown:
		return
	_last_play_ms[id] = now
	var p := _free_sfx_player()
	p.stream = s
	var pitch_base := pitch if pitch > 0.0 else 1.0
	var vol := volume_db
	if id == &"footstep" or id == &"land" or id == &"sword_hit":
		pitch_base *= randf_range(0.92, 1.08)
		vol = linear_to_db(maxf(db_to_linear(volume_db) * randf_range(0.92, 1.08), 0.0001))
	elif id == &"page_turn":
		pitch_base *= randf_range(0.95, 1.05)
		vol = linear_to_db(maxf(db_to_linear(volume_db) * randf_range(0.93, 1.07), 0.0001))
	elif pitch <= 0.0:
		pitch_base = randf_range(0.95, 1.05)
	p.volume_db = vol
	p.pitch_scale = pitch_base
	p.play()


func set_region(region: StringName) -> void:
	if not _enabled or _shutting_down or region == _region or not SoundBank.is_region(region):
		return
	_region = region
	if not _finale_music and not _title_mode:
		_play_region_music(region)
	var amb_file := _load_ogg("res://assets/audio/ambient/%s.ogg" % String(region), true)
	if amb_file != null:
		_crossfade(&"amb", amb_file)
	else:
		var amb_key := "amb:%s" % String(region)
		if _streams.has(amb_key):
			_crossfade(&"amb", _streams[amb_key])
		else:
			_prioritize(amb_key, &"amb", region)


## Bölge müziği: önce MusicMap'teki dosya parçası (oda istisnası > bölge), yoksa synth "music:<bölge>".
func _play_region_music(region: StringName) -> void:
	if _play_music_file(MusicMap.track_for_room(String(_room_id), String(region))):
		return
	var music_key := "music:%s" % String(region)
	if _music_track == music_key:
		return
	if _streams.has(music_key):
		_set_music_track(music_key)
		_crossfade(&"music", _streams[music_key])
	else:
		_set_music_track("")
		_prioritize(music_key, &"music", region)


## MusicMap parçasını döngülü çalar; aynı parça sağlıklı biçimde zaten çalıyorsa baştan başlatmaz,
## yalnız oda atmosferini (filtre/perde/seviye) yumuşakça günceller. Oynatıcı beklenmedik biçimde
## durduysa (ör. Android ses odağı kaybı) son konumdan yumuşakça toparlar.
func _play_music_file(track_id: String, resume_pos: float = -1.0, fade_override: float = -1.0) -> bool:
	if track_id == "" or not MusicMap.TRACKS.has(track_id):
		return false
	var key := "file:%s" % track_id
	var mood_room := "" if (_title_mode or _finale_music) else String(_room_id)
	var target_db := MusicMap.effective_db_for(track_id, mood_room)
	if _music_track == key:
		if _is_channel_healthy(&"music"):
			_apply_room_mood(StringName(mood_room), target_db)
			return true
		## Aynı parça beklenmedik biçimde durmuş: kaldığı yerden hızlı ve yumuşak toparla.
		var recover_stream := _load_ogg(MusicMap.file_of(track_id), true)
		if recover_stream == null:
			return false
		var pos := resume_pos if resume_pos >= 0.0 else _saved_music_pos
		_crossfade(&"music", recover_stream, target_db, fade_override if fade_override >= 0.0 else 0.35, pos)
		_apply_room_mood(StringName(mood_room), target_db, 0.25)
		return true
	var stream := _load_ogg(MusicMap.file_of(track_id), true)
	if stream == null:
		return false
	_set_music_track(key)
	var xfade := fade_override if fade_override >= 0.0 else MusicMap.xfade_of(track_id)
	_crossfade(&"music", stream, target_db, xfade, resume_pos)
	_apply_room_mood(StringName(mood_room), target_db, xfade)
	return true


func _is_channel_healthy(kind: StringName) -> bool:
	if not _chan.has(kind):
		return false
	var ch: Dictionary = _chan[kind]
	var cur: int = int(ch["cur"])
	var ps: Array = ch["players"]
	if cur < 0 or cur >= ps.size():
		return false
	var p := ps[cur] as AudioStreamPlayer
	return is_instance_valid(p) and p.stream != null and p.playing and not p.stream_paused


func _apply_room_mood(room_id: StringName, target_db: float = NAN, fade_override: float = -1.0) -> void:
	if not _enabled or _shutting_down:
		return
	var mood := MusicMap.mood_for_room(String(room_id))
	var want_lpf: float = float(mood["lpf_hz"])
	var want_pitch: float = float(mood["pitch"])
	var fade_sec: float = fade_override if fade_override >= 0.0 else float(mood["fade"])
	if _mood_tween != null and _mood_tween.is_valid():
		_mood_tween.kill()
	var active_p: AudioStreamPlayer = null
	var xfade_running := false
	if _chan.has(&"music"):
		var ch: Dictionary = _chan[&"music"]
		var cur: int = int(ch["cur"])
		var ps: Array = ch["players"]
		if cur >= 0 and cur < ps.size():
			active_p = ps[cur] as AudioStreamPlayer
		var tw: Tween = ch.get("tween")
		xfade_running = tw != null and tw.is_valid() and tw.is_running()
	if fade_sec <= 0.0:
		_apply_bed_lpf(want_lpf)
		_mood_pitch = want_pitch
		if active_p != null:
			active_p.pitch_scale = want_pitch
			if not is_nan(target_db) and not xfade_running:
				active_p.volume_db = target_db
		return
	_mood_tween = create_tween().set_parallel(true)
	_mood_tween.tween_method(_apply_bed_lpf, _bed_lpf_hz, want_lpf, fade_sec)
	_mood_tween.tween_method(_apply_music_pitch, _mood_pitch, want_pitch, fade_sec)
	if active_p != null and not is_nan(target_db) and not xfade_running:
		_mood_tween.tween_property(active_p, "volume_db", target_db, fade_sec)


func _apply_bed_lpf(hz: float) -> void:
	_bed_lpf_hz = clampf(hz, 200.0, MusicMap.DEFAULT_LPF_HZ)
	var bi := AudioServer.get_bus_index(MUSIC_BED_BUS)
	if bi < 0 or _bed_lpf == null or _bed_lpf_idx < 0 or _bed_lpf_idx >= AudioServer.get_bus_effect_count(bi):
		return
	_bed_lpf.cutoff_hz = _bed_lpf_hz
	AudioServer.set_bus_effect_enabled(bi, _bed_lpf_idx, _bed_lpf_hz < 19500.0)


func _apply_music_pitch(p: float) -> void:
	_mood_pitch = clampf(p, 0.5, 2.0)
	if not _chan.has(&"music"):
		return
	var ch: Dictionary = _chan[&"music"]
	var cur: int = int(ch["cur"])
	var ps: Array = ch["players"]
	if cur >= 0 and cur < ps.size():
		var pl := ps[cur] as AudioStreamPlayer
		if is_instance_valid(pl):
			pl.pitch_scale = _mood_pitch


## Bölgenin (oda istisnası olmadan) dosya parçası var mı — varsa synth müziği hiç üretilmez.
func _has_music_file(region: String) -> bool:
	return MusicMap.has_track(MusicMap.track_for_room("", region))


func _set_music_track(key: String) -> void:
	_music_track = key


## Çatışma katmanı: SoulManager düşmanlarından biri oyuncuyla çatışınca combat_layer.ogg bölge
## parçasının ÜSTÜNE biner (COMBAT_IN_SEC) ve bölge parçası COMBAT_DUCK_DB kısılır; son temastan
## COMBAT_HOLD_SEC sonra katman COMBAT_OUT_SEC içinde söner (kısa kopmalarda gidip gelmez).
func _update_combat_music(delta: float) -> void:
	_combat_poll -= delta
	if _combat_poll > 0.0:
		return
	_combat_poll = COMBAT_POLL_SEC
	if _title_mode or _finale_music or _cinematic_duck or _region == &"":
		return
	var engaged := _has_engaged_soul_enemy()
	var now := Time.get_ticks_msec()
	if engaged:
		_combat_last_ms = now
		if not _combat_music and _start_combat_layer():
			_combat_music = true
	elif _combat_music and now - _combat_last_ms > int(MusicMap.COMBAT_HOLD_SEC * 1000.0):
		_stop_combat_layer(MusicMap.COMBAT_OUT_SEC)


func _has_engaged_soul_enemy() -> bool:
	for e in get_tree().get_nodes_in_group("soul_enemy"):
		if is_instance_valid(e) and e.has_method("is_engaged") and bool(e.call("is_engaged")):
			return true
	return false


func _start_combat_layer() -> bool:
	var tid := MusicMap.track_for_cue("combat")
	if tid == "" or not MusicMap.TRACKS.has(tid) or _combat_player == null:
		return false
	if _combat_player.stream == null:
		_combat_player.stream = _load_ogg(MusicMap.file_of(tid), true)
	if _combat_player.stream == null:
		return false
	if _combat_tween != null and _combat_tween.is_valid():
		_combat_tween.kill()
	if not _combat_player.playing:
		_combat_player.volume_db = -60.0
		_combat_player.play()
	_combat_tween = create_tween()
	_combat_tween.tween_property(_combat_player, "volume_db", MusicMap.db_of(tid), MusicMap.COMBAT_IN_SEC)
	_set_bed_duck(MusicMap.combat_duck_db(String(_region)), MusicMap.COMBAT_IN_SEC)
	return true


func _stop_combat_layer(fade_sec: float) -> void:
	_combat_music = false
	if _combat_player == null:
		return
	if _combat_tween != null and _combat_tween.is_valid():
		_combat_tween.kill()
	if _combat_player.playing and fade_sec > 0.0 and not _shutting_down:
		_combat_tween = create_tween()
		_combat_tween.tween_property(_combat_player, "volume_db", -60.0, fade_sec)
		_combat_tween.tween_callback(_combat_player.stop)
	else:
		_combat_player.stop()
		_combat_player.volume_db = -80.0
	_set_bed_duck(_target_bed_duck_db(), fade_sec)


func _target_bed_duck_db() -> float:
	if _cinematic_duck:
		return CINEMATIC_DUCK_DB
	if _combat_music:
		return MusicMap.combat_duck_db(String(_region))
	return 0.0


## Sinematik ducking (M-P2-11, v1.24): MusicBed'i -6 dB, Ambience veri yolunu -9 dB yumuşakça kıs,
## çatışma/lanet katmanlarını ve sarkan kısa müzikleri (discovery) söndür; bitişte eski seviyeye dön.
func set_cinematic_duck(active: bool) -> void:
	if _cinematic_duck == active:
		return
	_cinematic_duck = active
	if not _enabled or _shutting_down:
		return
	if active:
		_fade_out_stinger(CINEMATIC_DUCK_IN_SEC)
		if _combat_music:
			_stop_combat_layer(CINEMATIC_DUCK_IN_SEC)
		else:
			_set_bed_duck(CINEMATIC_DUCK_DB, CINEMATIC_DUCK_IN_SEC)
	else:
		_set_bed_duck(_target_bed_duck_db(), CINEMATIC_DUCK_OUT_SEC)


func is_cinematic_ducked() -> bool:
	return _cinematic_duck


func _target_amb_duck_db() -> float:
	return CINEMATIC_AMB_DUCK_DB if _cinematic_duck else 0.0


## Bölge müziği alt veri yolunu (MusicBed) ve ortam veri yolunu (Ambience) yumuşakça kısar/açar;
## çapraz geçiş tween'leriyle çakışmaz.
func _set_bed_duck(target_db: float, sec: float) -> void:
	var target_amb := _target_amb_duck_db()
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	if sec <= 0.0 or _shutting_down:
		_apply_bed_duck(target_db)
		_apply_amb_duck(target_amb)
		return
	_duck_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_duck_tween.tween_method(_apply_bed_duck, _bed_duck_db, target_db, sec)
	_duck_tween.tween_method(_apply_amb_duck, _amb_duck_db, target_amb, sec)


func _apply_bed_duck(db: float) -> void:
	_bed_duck_db = db
	var idx := AudioServer.get_bus_index(MUSIC_BED_BUS)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, db)


func _apply_amb_duck(db: float) -> void:
	_amb_duck_db = db
	var idx := AudioServer.get_bus_index("Ambience")
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, db)


func _fade_out_stinger(sec: float) -> void:
	if _stinger_tween != null and _stinger_tween.is_valid():
		_stinger_tween.kill()
	_stinger_tween = null
	if not is_instance_valid(_stinger_player) or not _stinger_player.playing:
		return
	if sec <= 0.0 or _shutting_down:
		_stinger_player.stop()
		return
	_stinger_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_stinger_tween.tween_property(_stinger_player, "volume_db", -60.0, sec)
	_stinger_tween.tween_callback(_stinger_player.stop)


## Bölge ortamı: önce assets/audio/ambient/<bölge>.ogg, yoksa synth.
func play_region_ambient(region: StringName) -> void:
	set_region(region)


func play_ambient(region: StringName) -> void:
	play_region_ambient(region)


func start_ambient(region: StringName = &"awakening") -> void:
	play_region_ambient(region)


## Başlık ekranı açıldı (P2-2): Uyanış yatağı + lanet katmanı ve oyun içi kısa sesler susar.
## Çıkış yalnız resume_session() ile (Devam Et / yeni sahne) — tek nokta.
func play_title_ambience() -> void:
	enter_title_mode()


func enter_title_mode() -> void:
	if not _enabled or _shutting_down:
		return
	_title_mode = true
	_cinematic_duck = false
	_typing = false
	_stop_short_sounds()
	_apply_amb_duck(0.0)
	_curse_db = -80.0
	_update_curse_layer(0.0)
	_stop_combat_layer(0.0)
	_finale_music = false
	start_ambient(&"awakening")
	_play_music_file(MusicMap.track_for_cue("title"))


func is_title_mode() -> bool:
	return _title_mode


## Oda kimliğinden ses bölgesi ("decay_garden" -> "decay").
static func region_for_room(room_id: StringName) -> StringName:
	var s := String(room_id)
	var cut := s.find("_")
	return StringName(s if cut < 0 else s.substr(0, cut))


## P2-2: oyun oturumu sesini etkin odadan yeniden kurar — başlık kapanınca (Devam Et) ve başlıksız
## açılışta. Bölge müziği/ortamı odadan seçilir, lanet katmanı CurseManager'ın güncel değerinden.
func resume_session(room_id: StringName) -> void:
	_title_mode = false
	_cinematic_duck = false
	if not _enabled or _shutting_down:
		return
	_finale_music = false
	_stop_combat_layer(0.0)
	_set_bed_duck(0.0, 0.2)
	if room_id != &"":
		_room_id = room_id
		var region := region_for_room(room_id)
		set_region(region)
		## Başlıktan dönüşte bölge aynı kalmış olabilir: başlık parçasını bölge müziğiyle değiştir.
		if _region == region:
			_play_region_music(region)
	_on_curse_changed(CurseManager.curse)


func _stop_short_sounds() -> void:
	for p in _sfx_players:
		if is_instance_valid(p):
			p.stop()
	if is_instance_valid(_stinger_player):
		_stinger_player.stop()


func set_master_volume(linear: float) -> void:
	_master_linear = clampf(linear, 0.0, 1.0)
	if not _enabled:
		return
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(_master_linear, 0.0001)))
	AudioServer.set_bus_mute(0, _master_linear <= 0.0001)


func set_music_volume(linear: float) -> void:
	_music_linear = clampf(linear, 0.0, 1.0)
	_apply_bus_volume("Music", _music_linear)


func set_sfx_volume(linear: float) -> void:
	_sfx_linear = clampf(linear, 0.0, 1.0)
	_apply_bus_volume("SFX", _sfx_linear)


func get_music_volume() -> float:
	return _music_linear


func get_sfx_volume() -> float:
	return _sfx_linear


func _apply_bus_volume(bus_name: String, linear: float) -> void:
	if not _enabled:
		return
	var i := AudioServer.get_bus_index(bus_name)
	if i >= 0:
		var db := linear_to_db(maxf(linear, 0.0001))
		if bus_name == "SFX":
			db += SFX_HEADROOM_DB ## P2-4: yoğun efekt yığınları için pay
		AudioServer.set_bus_volume_db(i, db)
		AudioServer.set_bus_mute(i, linear <= 0.0001 or (bus_name == "Music" and not _music_on))


## P2-6: susturma bayrağı tek yerden (_apply_bus_volume) türetilir; sıfır seviyede müziği açmak
## kanalın susturmasını kaldırmaz (ayarların uygulanma sırası sonucu değiştirmez).
func set_music_enabled(enabled: bool) -> void:
	_music_on = enabled
	_apply_bus_volume("Music", _music_linear)


## Ölüm/uyanış: önce ogg, yoksa synth akoru.
func play_death_stinger() -> void:
	_play_file_or_sfx("res://assets/audio/stingers/death.ogg", &"death_chord")


func play_wake_stinger() -> void:
	_play_file_or_sfx("res://assets/audio/stingers/wake.ogg", &"rebirth_chord")


func _load_ogg(path: String, looped: bool) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var loaded: Variant = load(path)
	if not (loaded is AudioStream):
		return null
	var stream := (loaded as AudioStream).duplicate() as AudioStream
	if looped and stream != null and "loop" in stream:
		stream.set("loop", true)
	return stream


func _play_file_or_sfx(path: String, fallback: StringName) -> void:
	if not _enabled or _shutting_down or _title_mode:
		return
	var stream := _load_ogg(path, false)
	if stream == null:
		play_sfx(fallback)
		return
	if _stinger_tween != null and _stinger_tween.is_valid():
		_stinger_tween.kill()
	_stinger_tween = null
	_stinger_player.stream = stream
	_stinger_player.volume_db = -2.0
	_stinger_player.pitch_scale = 1.0
	_stinger_player.play()


## Kısa müzik: tek oynatıcı, tek kanal (Music). P2-3: aynı kimlik STINGER_DEDUPE_MS içinde
## yeniden istenirse (genel puzzle_solved + bulmacaya özel ödül) yalnız bir kez çalar.
func stinger(id: StringName) -> void:
	if not _enabled or _shutting_down or _title_mode or not SoundBank.STINGER_IDS.has(id):
		return
	var now := Time.get_ticks_msec()
	if id == _last_stinger_id and now - _last_stinger_ms < STINGER_DEDUPE_MS:
		return
	var s := _get_sound(id)
	if s == null:
		return
	_last_stinger_id = id
	_last_stinger_ms = now
	if _stinger_tween != null and _stinger_tween.is_valid():
		_stinger_tween.kill()
	_stinger_tween = null
	_stinger_player.stream = s
	_stinger_player.volume_db = -2.0
	_stinger_player.pitch_scale = 1.0
	_stinger_player.play()
	debug_stinger_plays += 1


## Debug: synchronously render every SFX/stinger/bed; returns {key: usec}.
func debug_generate_all() -> Dictionary:
	var out := {}
	var ids: Array = []
	ids.append_array(SoundBank.SFX_IDS)
	ids.append_array(SoundBank.STINGER_IDS)
	for id in ids:
		var t0 := Time.get_ticks_usec()
		var j := SynthJob.new()
		j.setup(id, SoundBank.recipe(id))
		j.step(1 << 40)
		out[String(id)] = Time.get_ticks_usec() - t0
	for r in SoundBank.REGIONS:
		for kind in [&"music", &"amb"]:
			var t1 := Time.get_ticks_usec()
			var j2 := SynthJob.new()
			j2.setup(r, SoundBank.bed_recipe(r, kind))
			j2.step(1 << 40)
			out["%s:%s" % [kind, r]] = Time.get_ticks_usec() - t1
	var t2 := Time.get_ticks_usec()
	var j3 := SynthJob.new()
	j3.setup(&"curse", SoundBank.curse_bed_recipe())
	j3.step(1 << 40)
	out["curse_bed"] = Time.get_ticks_usec() - t2
	return out


# --- setup ---------------------------------------------------------------

func _setup_buses() -> void:
	for bname in ["Music", "SFX", "Ambience", MUSIC_BED_BUS]:
		if AudioServer.get_bus_index(bname) < 0:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bname)
			AudioServer.set_bus_send(idx, "Music" if bname == MUSIC_BED_BUS else "Master")
			# Consolidate reverb: attach reverb only to Ambience bus to reduce processing overhead
			if bname == "Ambience":
				var rv := AudioEffectReverb.new()
				rv.room_size = 0.75
				rv.damping = 0.6
				rv.wet = 0.25
				rv.dry = 1.0
				AudioServer.add_bus_effect(idx, rv)
			elif bname == MUSIC_BED_BUS:
				_ensure_bed_lpf(idx)
	var bed_idx := AudioServer.get_bus_index(MUSIC_BED_BUS)
	if bed_idx >= 0 and _bed_lpf == null:
		_ensure_bed_lpf(bed_idx)
	_ensure_master_limiter()
	set_music_enabled(_music_on)
	set_sfx_volume(_sfx_linear)
	set_master_volume(_master_linear)


func _ensure_bed_lpf(bus_idx: int) -> void:
	if _bed_lpf != null:
		return
	_bed_lpf = AudioEffectLowPassFilter.new()
	_bed_lpf.cutoff_hz = MusicMap.DEFAULT_LPF_HZ
	_bed_lpf.resonance = 0.5
	AudioServer.add_bus_effect(bus_idx, _bed_lpf)
	_bed_lpf_idx = AudioServer.get_bus_effect_count(bus_idx) - 1
	AudioServer.set_bus_effect_enabled(bus_idx, _bed_lpf_idx, false)


## P2-4: Master sonunda sınırlayıcı — eşzamanlı efektlerde tepe tam ölçeği (1.0) aşmasın.
## 4.3+ AudioEffectHardLimiter (ileri bakışlı, tavanı garanti eder); yoksa eski AudioEffectLimiter.
func _ensure_master_limiter() -> void:
	if _master_limiter != null:
		return
	if ClassDB.class_exists(&"AudioEffectHardLimiter"):
		_master_limiter = ClassDB.instantiate(&"AudioEffectHardLimiter") as AudioEffect
		_master_limiter.set("ceiling_db", LIMITER_CEILING_DB)
		_master_limiter.set("pre_gain_db", 0.0)
	else:
		_master_limiter = ClassDB.instantiate(&"AudioEffectLimiter") as AudioEffect
		_master_limiter.set("ceiling_db", LIMITER_CEILING_DB)
		_master_limiter.set("threshold_db", LIMITER_THRESHOLD_DB)
		_master_limiter.set("soft_clip_db", 1.0)
	AudioServer.add_bus_effect(0, _master_limiter)


func _remove_master_limiter() -> void:
	if _master_limiter == null:
		return
	for k in range(AudioServer.get_bus_effect_count(0) - 1, -1, -1):
		if AudioServer.get_bus_effect(0, k) == _master_limiter:
			AudioServer.remove_bus_effect(0, k)
	_master_limiter = null


func _setup_players() -> void:
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_players.append(p)
	_stinger_player = AudioStreamPlayer.new()
	_stinger_player.bus = "Music"
	add_child(_stinger_player)
	for kind in [&"music", &"amb"]:
		var ps: Array[AudioStreamPlayer] = []
		for i in 2:
			var p2 := AudioStreamPlayer.new()
			p2.bus = MUSIC_BED_BUS if kind == &"music" else "Ambience"
			p2.volume_db = -80.0
			add_child(p2)
			ps.append(p2)
		_chan[kind] = {"players": ps, "cur": -1, "tween": null}
	_combat_player = AudioStreamPlayer.new()
	_combat_player.bus = "Music"
	_combat_player.volume_db = -80.0
	add_child(_combat_player)
	_curse_player = AudioStreamPlayer.new()
	_curse_player.bus = "Ambience"
	_curse_player.volume_db = -80.0
	add_child(_curse_player)


func _connect_hooks() -> void:
	GameState.room_changed.connect(_on_room_changed)
	DialogueManager.page_shown.connect(_on_page_shown)
	DialogueManager.typing_finished.connect(_on_typing_finished)
	DeathManager.death_started.connect(func(_r: StringName) -> void:
		if _combat_music:
			_stop_combat_layer(0.6)
		play_death_stinger())
	DeathManager.rebirth_completed.connect(func() -> void: play_wake_stinger())
	CurseManager.curse_whisper.connect(func(_t: String) -> void: play_sfx(&"curse_whisper", -4.0))
	CurseManager.curse_changed.connect(_on_curse_changed)
	EndingManager.ending_reached.connect(_on_ending)
	PuzzleManager.puzzle_solved.connect(func(_p: StringName) -> void: stinger(&"discovery"))
	UiGate.gate_changed.connect(_on_gate_changed)


func _enqueue_boot() -> void:
	# Hot SFX first, then the rest, stingers, then idle pre-warm of other region beds.
	var hot: Array[StringName] = [&"footstep", &"ui_click", &"page_turn", &"jump", &"land", &"sword_swing", &"sword_hit", &"typewriter"]
	for id in hot:
		_queue.append([String(id), &"sfx", id])
	for r in [&"awakening"]:
		_queue.push_front(["amb:%s" % r, &"amb", r])
		if not _has_music_file(String(r)):
			_queue.push_front(["music:%s" % r, &"music", r])
	for id in SoundBank.SFX_IDS:
		if not hot.has(id):
			_queue.append([String(id), &"sfx", id])
	for id in SoundBank.STINGER_IDS:
		_queue.append([String(id), &"sfx", id])
	for r in SoundBank.REGIONS:
		if r != &"awakening":
			if not _has_music_file(String(r)):
				_queue.append(["music:%s" % r, &"music", r])
			_queue.append(["amb:%s" % r, &"amb", r])
	_sem.post()


# --- synthesis scheduling ------------------------------------------------

func _recipe_for(entry: Array) -> Dictionary:
	var kind: StringName = entry[1]
	if kind == &"sfx":
		return SoundBank.recipe(entry[2])
	if kind == &"curse":
		return SoundBank.curse_bed_recipe()
	return SoundBank.bed_recipe(entry[2], kind)


func _worker() -> void:
	while true:
		_sem.wait()
		while true:
			_mutex.lock()
			if _exit:
				_mutex.unlock()
				return
			if _queue.is_empty():
				_busy_key = ""
				_mutex.unlock()
				break
			var e: Array = _queue.pop_front()
			_busy_key = e[0]
			_mutex.unlock()
			var recipe := _recipe_for(e)
			if recipe.is_empty():
				continue
			var j := SynthJob.new()
			j.setup(StringName(e[0]), recipe)
			j.step(1 << 40)
			_mutex.lock()
			_done.append([e[0], j.stream, j.total_usec()])
			_mutex.unlock()


func _prioritize(key: String, kind: StringName, id: StringName) -> void:
	_mutex.lock()
	var found := false
	for i in _queue.size():
		if _queue[i][0] == key:
			var e: Array = _queue[i]
			_queue.remove_at(i)
			_queue.push_front(e)
			found = true
			break
	if not found and _busy_key != key and not _streams.has(key):
		_queue.push_front([key, kind, id])
	_mutex.unlock()
	_sem.post()


func _get_sound(id: StringName) -> AudioStream:
	var key := String(id)
	if _streams.has(key):
		return _streams[key]
	if not SoundBank.has_sound(id):
		return null
	# Synchronous fallback (requested before the worker got to it).
	_mutex.lock()
	for i in _queue.size():
		if _queue[i][0] == key:
			_queue.remove_at(i)
			break
	_mutex.unlock()
	var j := SynthJob.new()
	j.setup(id, SoundBank.recipe(id))
	j.step(1 << 40)
	_streams[key] = j.stream
	_gen_log[key] = j.total_usec()
	return j.stream


func _collect_done() -> void:
	_mutex.lock()
	var batch := _done
	_done = []
	_mutex.unlock()
	for r in batch:
		var key: String = r[0]
		if _streams.has(key):
			continue
		_streams[key] = r[1]
		_gen_log[key] = r[2]
		if key.begins_with("music:") or key.begins_with("amb:"):
			var kind: StringName = &"music" if key.begins_with("music:") else &"amb"
			if key == "%s:%s" % [kind, _region]:
				## Müzikte dosya parçası (ogg) çalıyorsa synth sonradan gelince onu ezmesin.
				if kind == &"music" and (_music_track.begins_with("file:") or _title_mode):
					continue
				if kind == &"music":
					_set_music_track(key)
				_crossfade(kind, _streams[key])


# --- playback helpers ----------------------------------------------------

func _free_sfx_player() -> AudioStreamPlayer:
	for i in VOICES:
		var p := _sfx_players[(_sfx_next + i) % VOICES]
		if not p.playing:
			_sfx_next = (_sfx_next + i + 1) % VOICES
			return p
	var q := _sfx_players[_sfx_next]
	_sfx_next = (_sfx_next + 1) % VOICES
	return q


func _crossfade(kind: StringName, stream: AudioStream, target_db: float = NAN, sec: float = XFADE_SEC, seek_pos: float = -1.0) -> void:
	if _shutting_down:
		return
	var ch: Dictionary = _chan[kind]
	var ps: Array = ch["players"]
	var cur: int = ch["cur"]
	var nxt := 0 if cur != 0 else 1
	var tw: Tween = ch["tween"]
	if tw != null and tw.is_valid():
		tw.kill()
	var newp: AudioStreamPlayer = ps[nxt]
	newp.stop()
	newp.stream_paused = false
	newp.stream = stream
	newp.pitch_scale = _mood_pitch if kind == &"music" else 1.0
	var target := MUSIC_DB if kind == &"music" else AMB_DB
	if not is_nan(target_db):
		target = target_db
	var start_at := 0.0
	if seek_pos > 0.0 and stream != null:
		var slen := stream.get_length()
		if slen > 0.2:
			start_at = clampf(fmod(seek_pos, slen), 0.0, slen - 0.1)
	if sec <= 0.0:
		if cur >= 0:
			var oldp_imm: AudioStreamPlayer = ps[cur]
			oldp_imm.stop()
			oldp_imm.volume_db = -80.0
		newp.volume_db = target
		newp.play(start_at)
		ch["cur"] = nxt
		ch["tween"] = null
		return
	newp.volume_db = -60.0
	newp.play(start_at)
	tw = create_tween().set_parallel(true)
	tw.tween_property(newp, "volume_db", target, sec)
	if cur >= 0:
		var oldp: AudioStreamPlayer = ps[cur]
		tw.tween_property(oldp, "volume_db", -60.0, sec)
		tw.chain().tween_callback(oldp.stop)
	ch["cur"] = nxt
	ch["tween"] = tw


# --- signal hooks --------------------------------------------------------

func _on_room_changed(room_id: StringName) -> void:
	## Başlık açıkken (kayıt yükleme / oda kurulumu) bölge değişmez; resume_session odadan seçer.
	if _title_mode:
		return
	_room_id = room_id
	## Yeni odada çatışan ruh yoksa önceki odanın çatışma katmanı yeni bölgeye sızmasın.
	if _combat_music and not _has_engaged_soul_enemy():
		_stop_combat_layer(COMBAT_ROOM_EXIT_FADE_SEC)
	var region := region_for_room(room_id)
	set_region(region)
	## Aynı bölgede oda istisnası (MusicMap.ROOM_ROUTES) veya oda atmosferi (ROOM_MOODS) varsa uygula;
	## parça aynıysa baştan başlatmaz.
	if _enabled and not _shutting_down and _region == region and not _finale_music:
		_play_region_music(region)


## Başlık bayrağı yükselince (session_menu._open_title, main._ready'den önce) başlık kipine geç;
## böylece kayıttan oda kurulumu eski oturumun bölge müziğini kısa süreliğine başlatmaz.
func _on_gate_changed(_layer: int) -> void:
	if not _title_mode and bool(UiGate.get("_title")):
		enter_title_mode()


func _on_page_shown(speaker: String, _text: String, _i: int, _n: int) -> void:
	_type_speaker = speaker
	if not _typing:
		_typing = true
		_type_t = 0.0
		_type_age = 0.0


func _on_typing_finished() -> void:
	_typing = false


func _on_curse_changed(value: float) -> void:
	_curse_value = value
	if value < 40.0:
		_curse_target_db = -80.0
	else:
		_curse_target_db = lerpf(-30.0, -11.0, clampf((value - 40.0) / 60.0, 0.0, 1.0))
	if value >= 30.0 and not _streams.has("curse"):
		_prioritize("curse", &"curse", &"curse")


func _on_ending(_ending_id: StringName) -> void:
	## Tek final (BÖLÜM I SONU): iyi son damgası + final döngüsü.
	stinger(&"ending_good")
	## Final sahnesi oynuyorsa çekirdek müziği kaçışa kadar sürer; döngüyü FinalSequence başlatır.
	if EndingManager.current == EndingManager.Ending.NONE:
		start_finale_music()


func start_finale_music() -> void:
	if _enabled and not _shutting_down and _play_music_file(MusicMap.track_for_cue("finale")):
		_finale_music = true
		_stop_combat_layer(MusicMap.COMBAT_OUT_SEC)

func _notification(what: int) -> void:
	if not _enabled or _shutting_down:
		return
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			_snapshot_playback_positions()
		NOTIFICATION_APPLICATION_PAUSED:
			_app_paused = true
			_snapshot_playback_positions()
			_set_beds_stream_paused(true)
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			_app_paused = false
			_set_beds_stream_paused(false)
			_recover_beds_if_stopped()
			_apply_bed_duck(_target_bed_duck_db())
			_apply_amb_duck(_target_amb_duck_db())


func _snapshot_playback_positions() -> void:
	if _chan.has(&"music"):
		var ch: Dictionary = _chan[&"music"]
		var cur: int = int(ch["cur"])
		var ps: Array = ch["players"]
		if cur >= 0 and cur < ps.size():
			var p := ps[cur] as AudioStreamPlayer
			if is_instance_valid(p) and p.playing:
				_saved_music_pos = p.get_playback_position()
	if _chan.has(&"amb"):
		var cha: Dictionary = _chan[&"amb"]
		var cura: int = int(cha["cur"])
		var psa: Array = cha["players"]
		if cura >= 0 and cura < psa.size():
			var pa := psa[cura] as AudioStreamPlayer
			if is_instance_valid(pa) and pa.playing:
				_saved_amb_pos = pa.get_playback_position()


func _set_beds_stream_paused(paused: bool) -> void:
	for kind in [&"music", &"amb"]:
		if not _chan.has(kind):
			continue
		for p in (_chan[kind]["players"] as Array):
			if is_instance_valid(p):
				(p as AudioStreamPlayer).stream_paused = paused
	if is_instance_valid(_combat_player):
		_combat_player.stream_paused = paused
	if is_instance_valid(_curse_player):
		_curse_player.stream_paused = paused


func _recover_beds_if_stopped() -> void:
	if not _enabled or _shutting_down or _app_paused:
		return
	if not _is_channel_healthy(&"music"):
		if _title_mode:
			_play_music_file(MusicMap.track_for_cue("title"), _saved_music_pos, 0.35)
		elif _finale_music:
			_play_music_file(MusicMap.track_for_cue("finale"), _saved_music_pos, 0.35)
		elif _music_track.begins_with("file:"):
			_play_music_file(_music_track.substr(5), _saved_music_pos, 0.35)
		elif _region != &"":
			_play_region_music(_region)
	if not _is_channel_healthy(&"amb") and _region != &"":
		var amb_key := "amb:%s" % String(_region)
		if _streams.has(amb_key):
			_crossfade(&"amb", _streams[amb_key], AMB_DB, 0.35, _saved_amb_pos)
	## Çatışma katmanı odak kaybında durduysa geri getir; yoksa MusicBed boşuna kısık kalır.
	if _combat_music and is_instance_valid(_combat_player) and not _combat_player.playing and _combat_player.stream != null:
		if _combat_tween != null and _combat_tween.is_valid():
			_combat_tween.kill()
		_combat_player.volume_db = -40.0
		_combat_player.play()
		_combat_tween = create_tween()
		_combat_tween.tween_property(_combat_player, "volume_db", MusicMap.db_of(MusicMap.track_for_cue("combat")), 0.35)


# --- per-frame -----------------------------------------------------------

func _process(delta: float) -> void:
	if _shutting_down:
		return
	if _boot_delay > 0:
		_boot_delay -= 1
		return
	_collect_done()
	_update_music_watchdog(delta)
	_update_combat_music(delta)
	_update_curse_layer(delta)
	_update_typing(delta)
	_update_footsteps(delta)


func _update_music_watchdog(delta: float) -> void:
	if _app_paused or _music_track == "":
		return
	_music_watchdog_t += delta
	if _music_watchdog_t < MUSIC_WATCHDOG_SEC:
		return
	_music_watchdog_t = 0.0
	if _is_channel_healthy(&"music"):
		_snapshot_playback_positions()
		return
	_recover_beds_if_stopped()


func _update_curse_layer(delta: float) -> void:
	if _title_mode or _shutting_down:
		## P2-2: başlıkta lanet katmanı susar; değer korunur, resume_session yeniden uygular.
		_curse_db = -80.0
		if _curse_player != null and _curse_player.playing:
			_curse_player.stop()
		return
	var effective_target := -80.0 if _cinematic_duck else _curse_target_db
	_curse_db = move_toward(_curse_db, effective_target, 40.0 * delta)
	if _curse_db > -70.0 and _streams.has("curse"):
		if not _curse_player.playing:
			_curse_player.stream = _streams["curse"]
			_curse_player.play()
		_curse_player.volume_db = _curse_db
	elif _curse_player.playing:
		_curse_player.stop()


func _update_typing(delta: float) -> void:
	if not _typing:
		return
	_type_age += delta
	if _type_age > 8.0 or not DialogueManager.is_open:
		_typing = false
		return
	_type_t -= delta
	if _type_t <= 0.0:
		_type_t = TYPE_INTERVAL
		_play_blip(_type_speaker)


## Konuşmacıya göre kısa, yumuşak, düşük sesli harf blip'i (prosedürel; dosya yok).
func _blip_profile(speaker: String) -> Array:
	## [taban Hz, harmonik oranı, süre sn, glide]
	match speaker.strip_edges().to_lower():
		"noroi":
			return [520.0, 0.25, 0.045, 0.0]
		"shilda", "???":
			return [340.0, 0.5, 0.06, -0.08]
		"arşivci", "arsivci":
			return [230.0, 0.15, 0.07, 0.0]
		_:
			return [400.0, 0.0, 0.035, 0.0] ## sistem / anlatıcı


func _make_blip(speaker: String) -> AudioStreamWAV:
	var prof := _blip_profile(speaker)
	var rate := 22050
	var n := int(float(prof[2]) * rate)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / float(rate)
		var k := float(i) / float(n)
		var f: float = float(prof[0]) * (1.0 + float(prof[3]) * k)
		var env := minf(k * 12.0, 1.0) * pow(1.0 - k, 1.6)
		var v := sin(TAU * f * t) + float(prof[1]) * sin(TAU * f * 2.0 * t)
		data.encode_s16(i * 2, int(clampf(v * env * 0.45, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w


func _play_blip(speaker: String) -> void:
	if not _enabled or _shutting_down or _title_mode:
		return
	var key := speaker.strip_edges().to_lower()
	if not _blips.has(key):
		_blips[key] = _make_blip(speaker)
	var p := _free_sfx_player()
	p.stream = _blips[key]
	p.volume_db = -19.0
	p.pitch_scale = randf_range(0.94, 1.08)
	p.play()


## Koşu animasyonunun ayak-yere-değme karesinden çağrılır (görüntüyle senkron adım sesi).
func footstep_from_anim() -> void:
	if UiGate.blocks_movement() or DeathManager.is_dying:
		return
	_anim_step_ms = Time.get_ticks_msec()
	_foot_alt = not _foot_alt
	var base := 0.96 if _foot_alt else 1.0
	play_sfx(&"footstep", -8.0, base)


func _update_footsteps(delta: float) -> void:
	_player_poll -= delta
	if _player_poll <= 0.0 or not is_instance_valid(_player_node):
		_player_poll = 0.5
		_player_node = get_tree().get_first_node_in_group("player") as CharacterBody2D
	var p := _player_node
	if p == null or not is_instance_valid(p) or not p.is_inside_tree() or not p.is_visible_in_tree():
		return
	## Kitap/diyalog/ölüm sırasında adım sesi yok.
	if UiGate.blocks_movement() or DeathManager.is_dying:
		_foot_t = minf(_foot_t, 0.06)
		return
	if Time.get_ticks_msec() - _anim_step_ms < 600:
		return ## Koşu animasyonu adımları kendisi tetikliyor.
	if absf(p.velocity.x) > 40.0 and p.is_on_floor():
		_foot_t -= delta
		if _foot_t <= 0.0:
			## Yumuşak taş: her adımda farklı perde/şiddet, sağ-sol adım hafif farklı.
			_foot_t = FOOT_INTERVAL * randf_range(0.92, 1.08)
			_foot_alt = not _foot_alt
			var base := 0.96 if _foot_alt else 1.0
			play_sfx(&"footstep", -8.0, base)
	else:
		_foot_t = minf(_foot_t, 0.06)


# --- quit (P2-5) ---------------------------------------------------------

## Çıkışa hazırlık (eşzamanlı): yeni ses isteklerini engeller, geçiş tween'lerini iptal eder, tüm
## oynatıcıları durdurup akışlarını bırakır. Ses sürücüsünün boşaltması için prepare_and_quit kullanın.
func shutdown_for_quit() -> void:
	if _shutting_down:
		return
	_shutting_down = true
	_typing = false
	_curse_target_db = -80.0
	_curse_db = -80.0
	_combat_music = false
	_cinematic_duck = false
	if not _enabled:
		return
	## Çatışma katmanı ve ducking tween'leri de durmalı (çıkışta combat_layer sızıntısı, M-P1-06).
	if _combat_tween != null and _combat_tween.is_valid():
		_combat_tween.kill()
	_combat_tween = null
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	_duck_tween = null
	if _stinger_tween != null and _stinger_tween.is_valid():
		_stinger_tween.kill()
	_stinger_tween = null
	if _mood_tween != null and _mood_tween.is_valid():
		_mood_tween.kill()
	_mood_tween = null
	for kind in _chan:
		var ch: Dictionary = _chan[kind]
		var tw: Tween = ch.get("tween")
		if tw != null and tw.is_valid():
			tw.kill()
		ch["tween"] = null
		ch["cur"] = -1
	var players: Array[AudioStreamPlayer] = []
	players.append_array(_sfx_players)
	players.append(_stinger_player)
	players.append(_curse_player)
	players.append(_combat_player)
	for kind in _chan:
		for p in (_chan[kind]["players"] as Array):
			players.append(p)
	for p in players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null


## Uygulamadan güvenli çıkış: shutdown_for_quit + ses karışımının durdurulan oynatmaları bırakmasını
## bekler (ana iş parçacığı kilitlenmez; sabit süre yok — gerçek mix adımı sayılır), sonra quit().
func prepare_and_quit(exit_code: int = 0) -> void:
	if _quit_requested:
		return
	_quit_requested = true
	shutdown_for_quit()
	if _enabled:
		await _await_mixer_drain()
	get_tree().quit(exit_code)


## Durdurmadan sonra en az QUIT_DRAIN_MIXES ses karışımı tamamlanana kadar kare bekler; ardından bir
## kare daha (AudioServer ana iş parçacığında silinen oynatmaları temizler).
func _await_mixer_drain() -> void:
	var stop_us := Time.get_ticks_usec()
	var seen_mix_us := stop_us
	var mixes := 0
	var frames := 0
	while mixes < QUIT_DRAIN_MIXES and frames < QUIT_DRAIN_MAX_FRAMES:
		await get_tree().process_frame
		frames += 1
		var mix_us := Time.get_ticks_usec() - int(AudioServer.get_time_since_last_mix() * 1000000.0)
		if mix_us > seen_mix_us + 500:
			seen_mix_us = mix_us
			mixes += 1
	await get_tree().process_frame
