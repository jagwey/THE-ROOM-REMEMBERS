extends CharacterBody2D

const LorePointScript := preload("res://scripts/world/lore_point.gd")
const SealBanner := preload("res://scripts/ui/seal_banner.gd")
const MirrorGlass := preload("res://scripts/world/mirror_glass.gd")
const MirrorTalk := preload("res://scripts/world/mirror_talk.gd")
## Bekçi — senaryolu koruyucu. Klasik düşman değil. Erken oyunda öldürmez.

enum Mode { OBSERVE, WARN, INTERVENE, MOURNING, INTIMACY, COMBAT }

signal mode_changed(new_mode: Mode)

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hint: Label = $HintLabel
@onready var blocker: StaticBody2D = $Blocker
@onready var blocker_shape: CollisionShape2D = $Blocker/CollisionShape2D

@export var home_position: Vector2 = Vector2(480, 280)
@export var silhouette_position: Vector2 = Vector2(580, 280)
@export var approach_speed: float = 95.0

var mode: Mode = Mode.OBSERVE
var _player: Node2D
var _busy: bool = false
var _block_enabled: bool = false
var _approach_target: Vector2 = Vector2.ZERO
var _intervening: bool = false
var _speaking: bool = false
var _departing: bool = false
var _shadow_beat_running: bool = false
## Oda her değiştiğinde artar; bekleyen siluet beat'i / otomatik isim sahnesi eski nesil ise kendini iptal eder.
var _beat_gen: int = 0
var _vigil_finishing: bool = false
var _vigil_resuming: bool = false
var _vigil_resume_gen: int = 0
## Yarıda kalan nöbet sahnesi: oda açıldıktan sonra oyuncunun etrafı görmesi için beklenen süre (sn).
const VIGIL_RESUME_DELAY_SEC := 1.0
var _auto_naming_running: bool = false
## Final: Shilda insan formunda; boşta "observe" yerine "human_idle" oynar.
var human_form: bool = false
## Geç bölgelerde Shilda "present" ise ve ad hâlâ bilinmiyorsa isim sahnesi bir kez otomatik oynar.
## Sahne hiç çalışamıyorsa (ör. doğrudan core_final yüklemesi: Shilda gizli) son çare sessiz isimlendirme.
const NAME_FALLBACK_PREFIXES := ["experiment", "mirrors", "core"]
var _warn_counts: Dictionary = {}
var _strikes: int = 0
const STRIKES_TO_BAD := 3
## Oda başına Shilda varlığı: present (etkileşimli), silhouette (arka planda izler), yoksa gizli.
## Oda sahnesinde Spawns/keeper_observe (veya keeper_intervene / keeper_ambush) Marker2D varsa konum onu kullanır.
const ROOM_PRESENCE := {
	"awakening": {"mode": "hidden", "pos": Vector2(480, 288)},
	"awakening_vigil": {"mode": "present", "pos": Vector2(640, 288)},
	"decay_greenhouse": {"mode": "silhouette", "pos": Vector2(980, 288)},
	"library_clockroom": {"mode": "silhouette", "pos": Vector2(640, 288)},
	"experiment_intake": {"mode": "silhouette", "pos": Vector2(980, 288)},
	"mirrors_labyrinth": {"mode": "present", "pos": Vector2(160, 288)},
	"mirrors_gallery": {"mode": "present", "pos": Vector2(900, 288)},
	"mirrors_1927": {"mode": "silhouette", "pos": Vector2(760, 288)},
	"awakening_passage": {"mode": "silhouette", "pos": Vector2(1150, 288)},
	"awakening_balcony": {"mode": "silhouette", "pos": Vector2(820, 288)},
	"decay_garden": {"mode": "present", "pos": Vector2(700, 288)},
	"decay_shilda_wall": {"mode": "present", "pos": Vector2(760, 288)},
	"library_witness": {"mode": "present", "pos": Vector2(540, 288)},
	"library_forbidden_wing": {"mode": "silhouette", "pos": Vector2(140, 288)},
	"experiment_authority": {"mode": "silhouette", "pos": Vector2(820, 288)},
	"experiment_quarantine": {"mode": "silhouette", "pos": Vector2(860, 288)},
	"mirrors_unbroken": {"mode": "present", "pos": Vector2(700, 288)},
	"mirrors_shrine": {"mode": "silhouette", "pos": Vector2(820, 288)},
	"core_threshold": {"mode": "present", "pos": Vector2(760, 288)},
	"core_seal_chamber": {"mode": "present", "pos": Vector2(700, 288)},
	"core": {"mode": "present", "pos": Vector2(560, 288)},
	"core_memory_vault": {"mode": "silhouette", "pos": Vector2(820, 288)},
	"core_bloom_garden": {"mode": "present", "pos": Vector2(760, 288)},
	## S.'nin günlük sayfalarına Shilda tepki verir: odada görünür silüet olarak durur (M-P1-16).
	"decay_vines": {"mode": "silhouette", "pos": Vector2(900, 288)},
	"library_page": {"mode": "silhouette", "pos": Vector2(900, 288)},
	"experiment_cells": {"mode": "silhouette", "pos": Vector2(900, 288)},
}
var presence: String = "present"
var _saved_layer: int = 8

## --- Savaş (yalnız senaryolu karşılaşmalarda) ---
const CLAW_RANGE := 64.0
const CLAW_WINDUP := 0.45
const CHARGE_WINDUP := 0.6
const CHARGE_SPEED := 320.0
const CHARGE_MAX_DIST := 270.0
const SHILDA_WALL_MIN_X := 500.0
const SHILDA_WALL_IDLE_STOP_DIST := 135.0
const WALL_IMPACT_REBOUND := 76.0
const WALL_REPOSITION_MIN_DIST := 95.0
const WALL_REPOSITION_TARGET_DIST := 125.0
const WALL_REPOSITION_SPEED := 115.0
const WALL_REPOSITION_MAX_SEC := 0.55
const WALL_CONTACT_TOLERANCE := 26.0
const WALL_HALF_SUM := 34.0 ## CrackedWall yarım genişlik (20) + Keeper gövde yarım genişlik (14)
const MOURN_FLOWER_SPEED := 0.40
const MOURN_FLOWER_KNEEL_FRAME := 3
const MOURN_FLOWER_HOLD_SEC := 0.45
## Pençe: "attack" klibi (8 kare @16). Hazırlık f0-f3 CLAW_WINDUP boyunca yavaş oynar; temas yalnız f4-f5.
const CLAW_CONTACT_FIRST := 4
const CLAW_CONTACT_LAST := 5
const CLAW_FPS := 16.0
## Atılma: "dash" klibi (6 kare @12). Hazırlıkta f2 çömelme tutulur, koşuda f3-f4 döngü, f5 yalnız duruş/duvar.
const DASH_CROUCH_FRAME := 2
const DASH_LOOP_FIRST := 3
const DASH_LOOP_LAST := 4
const DASH_STOP_FRAME := 5
## Yön titremesi olmasın: oyuncu bu kadar yatay uzaktaysa döner; saldırı sırasında yön kilitli.
const FLIP_DEADZONE := 12.0
## Yürüme klibi bu hızda (px/sn) ayak kaymasız; speed_scale = hız / WALK_ANIM_SPEED.
const WALK_ANIM_SPEED := 95.0
const COMBAT_WALK_SPEED := 60.0
## HDR parlama tavanı (1.32 üstü kanal yok).
const FLASH_TELEGRAPH := Color(1.32, 0.35, 0.4, 1)
const FLASH_STUN := Color(1.32, 1.1, 1.1, 1)
const FLASH_PARRY := Color(1.24, 1.18, 1.32, 1)
const FLASH_CHARGE := Color(1.32, 0.75, 0.8, 1)
const SILHOUETTE_TINT := Color(0.22, 0.17, 0.28, 0.88)
const HINT_SCRIM := Color("#19141F")
var _combat_phase: StringName = &"idle"
var _combat_timer: float = 0.0
var _facing_locked: bool = false
var _claw_t: float = 0.0
var _claw_contact_started: bool = false
var _claw_checked: bool = false
var _dash_settle_t: float = 0.0
var _charge_dir: float = 1.0
var _charge_travel: float = 0.0
var _charge_stuck_frames: int = 0
var _consecutive_claws: int = 0
var _reposition_dir: float = -1.0
var _reposition_wall_dir: float = 1.0
var _combat_hit_done: bool = false
var _encounter_id: StringName = &""
var _mourning_anim_lock: bool = false
## Oyuncu yeniden doğduktan sonra kısa süre saldırı yok (doğar doğmaz ölmesin).
var _attack_grace: float = 0.0
const REBIRTH_GRACE := 2.0
signal encounter_finished(encounter_id: StringName)
var _zone_lines: Dictionary = {
	&"forbidden": {
		"warn": ["Oraya girme.", "İçerisi tekin değil."],
		"intervene": ["Dur.", "Daha ileri gitme."],
	},
	&"exit": {
		"warn": ["O kapıdan geçme.", "Çıkış sana kapalı."],
		"intervene": ["Geri dön.", "Henüz açılmadı."],
	},
	&"curse": {
		"warn": ["Yaklaşma.", "Kırmızı ışık aklını alır."],
		"intervene": ["Geri çekil.", "Lanet yükseliyor."],
	},
}


func _exit_tree() -> void:
	## Sahne yeniden yüklenince bekleyen beat coroutine'leri bayatlasın (M-P1-11).
	_beat_gen += 1
	_shadow_beat_running = false
	_auto_naming_running = false
	_vigil_finishing = false
	_cancel_vigil_resume()


func _ready() -> void:
	add_to_group("keeper")
	_vigil_hook()
	sprite.sprite_frames = load("res://assets/characters/keeper.tres")
	sprite.offset = Vector2(0, -59) ## ayak alt kenari (opak satir 122, doku 128 yuksek, ortali) node y = zemin ust yuzu (288)
	hint.text = ""
	hint.visible = false
	UiTheme.apply_outlined(hint, UiTheme.HINT)
	_style_hint()
	_set_blocker(false)
	home_position = global_position
	_saved_layer = collision_layer
	GameState.world_memory_state["keeper_mood"] = &"observe"
	if not GameState.room_changed.is_connected(_on_room_changed):
		GameState.room_changed.connect(_on_room_changed)
	DeathManager.death_started.connect(_on_player_death_started)
	DeathManager.rebirth_completed.connect(_on_player_reborn)
	DialogueManager.line_shown.connect(_on_dialogue_line_shown)
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_sprite_frame_changed)
	## Açılışta Shilda odada değil; ad söylenene dek kimliği "???" (GameState.keeper_speaker_name).
	global_position = silhouette_position
	modulate = SILHOUETTE_TINT
	sprite.play("observe")
	set_mode(Mode.OBSERVE)
	presence = "hidden"
	visible = false
	collision_layer = 0
	_draw_behind_player.call_deferred()


## Noroi, Shilda'nın önünden geçerken arkasında kaybolmasın: ağaçta ondan önce çizilir.
func _draw_behind_player() -> void:
	var player := get_tree().get_first_node_in_group("player") if is_inside_tree() else null
	if player == null or player.get_parent() != get_parent() or get_index() < player.get_index():
		return
	get_parent().move_child(self, player.get_index())


func _on_room_changed(room_id: StringName) -> void:
	call_deferred("place_for_room", room_id)


## Shilda'yı aktif odaya yerleştir; senaryosu yoksa gizle veya silüet yap.
func place_for_room(room_id: StringName) -> void:
	_cancel_vigil_resume()
	if EndingManager.current != EndingManager.Ending.NONE:
		return
	if is_defeated():
		_hide_defeated()
		return
	## Oda değişimi: bekleyen siluet beat'i / otomatik isim sahnesi iptal; yerleşimi asla engellemez.
	_beat_gen += 1
	_shadow_beat_running = false
	_auto_naming_running = false
	var rid := String(room_id)
	var def: Dictionary = ROOM_PRESENCE.get(rid, {"mode": "hidden", "pos": Vector2(480, 288)})
	## Uyanış yatağı yalnız iz. Yüz yüze karşılaşma nöbet odasında.
	if rid == "awakening":
		def = {"mode": "hidden", "pos": def["pos"]}
	if rid == "awakening_vigil" and bool(GameState.player_progress_knowledge.get("vigil_parted", false)):
		def = {"mode": "hidden", "pos": def["pos"]}
	## Final oynandı: Shilda açılan kapıdan çıktı, Çekirdek katında artık beklemiyor.
	if rid.begins_with("core") and GameState.has_story_flag(&"game_completed"):
		def = {"mode": "hidden", "pos": def["pos"]}
	var late_room := false
	for pre in NAME_FALLBACK_PREFIXES:
		if rid.begins_with(pre):
			late_room = true
			break
	if late_room and not GameState.is_shilda_named() and String(def["mode"]) == "hidden":
		GameState.set_shilda_named(true) ## son çare: sahne bu odada oynatılamaz
	var pos: Vector2 = def["pos"]
	var marker := _room_marker(room_id)
	if marker:
		pos = marker.global_position
	if mode == Mode.COMBAT:
		end_encounter(false)
	presence = String(def["mode"])
	home_position = pos
	_busy = false
	_intervening = false
	_departing = false
	_mourning_anim_lock = false
	sprite.speed_scale = 1.0
	if sprite.animation in [&"disappear", &"warn"]:
		sprite.stop()
	_set_blocker(false)
	collision_mask = 0
	hint.visible = false
	global_position = pos
	match presence:
		"present":
			visible = true
			z_index = 0
			collision_layer = _saved_layer
			modulate = Color(0.45, 0.4, 0.48, 0.75) if bool(GameState.player_progress_knowledge.get("keeper_withdrew", false)) else Color.WHITE
			call_deferred("_maybe_bandage_line")
		"silhouette":
			visible = true
			z_index = -1
			collision_layer = 0
			modulate = SILHOUETTE_TINT
		_:
			visible = false
			collision_layer = 0
	_face_idle()
	if rid == "awakening_passage" and not GameState.has_story_flag(&"first_shadow_seen"):
		call_deferred("_run_shadow_beat")
	elif late_room and presence == "present" and not GameState.is_shilda_named():
		call_deferred("_run_auto_naming_scene", rid)
	if rid == "awakening_vigil":
		call_deferred("_vigil_resume")


## Geç bölgede ad hâlâ bilinmiyorsa, Shilda ilk kez "present" olduğunda §17 isim sahnesi otomatik (bir kez).
func _run_auto_naming_scene(rid: String) -> void:
	if _auto_naming_running or GameState.is_shilda_named():
		return
	_auto_naming_running = true
	var gen := _beat_gen
	if not is_inside_tree():
		return
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree() or gen != _beat_gen:
		return
	while gen == _beat_gen and (DialogueManager.is_open or _busy or UiGate.blocks_movement() or DeathManager.is_dying):
		await get_tree().process_frame
		if not is_inside_tree():
			return
	if not is_inside_tree() or gen != _beat_gen:
		return ## oda değişti; sahne sonraki "present" odada denenir
	_auto_naming_running = false
	if not GameState.is_shilda_named() and String(RoomManager.get_active_room_id()) == rid and not is_defeated():
		await _run_naming_scene()


## İlk siluet beat'i (Kırık Geçit): oyuncu yaklaşınca "???" uyarır. Kilitlemez; diyalog kendiliğinden ilerler.
func _run_shadow_beat() -> void:
	if _shadow_beat_running or GameState.has_story_flag(&"first_shadow_seen") or is_defeated():
		return
	_shadow_beat_running = true
	var gen := _beat_gen
	while is_inside_tree() and gen == _beat_gen and _in_passage():
		_player = get_tree().get_first_node_in_group("player") as Node2D
		if is_instance_valid(_player) and not DialogueManager.is_open and not UiGate.blocks_movement() \
				and not DeathManager.is_dying \
				and absf(_player.global_position.x - global_position.x) < 560.0:
			break
		await get_tree().process_frame
	if not is_inside_tree() or gen != _beat_gen or not _in_passage():
		return ## oda değişti: place_for_room temizledi, yerleşime dokunma
	visible = true
	GameState.set_story_flag(&"first_shadow_seen")
	DialogueManager.whisper("???", "Dur.")
	DialogueManager.say("Noroi", "Kim var orada?")
	DialogueManager.whisper("???", "Oraya yaklaşma.")
	await _await_dialogue_or_smoke()
	if not is_inside_tree() or gen != _beat_gen:
		return
	GameState.set_story_flag(&"first_warning_heard")
	SaveManager.save_game()
	if gen == _beat_gen:
		_shadow_beat_running = false


func _in_passage() -> bool:
	return RoomManager.get_active_room_id() == &"awakening_passage"


func _room_marker(room_id: StringName) -> Marker2D:
	if not RoomManager.has_room(room_id):
		return null
	var root: Node = RoomManager._rooms[room_id].get("root")
	if root == null:
		return null
	for n in ["Spawns/keeper_observe", "Spawns/keeper_intervene", "Spawns/keeper_ambush"]:
		var m := root.get_node_or_null(n) as Marker2D
		if m:
			return m
	return null


func is_present() -> bool:
	return visible and presence == "present"


func _physics_process(delta: float) -> void:
	if presence != "present" or not visible:
		return
	_attack_grace = maxf(0.0, _attack_grace - delta)
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D
	if not is_instance_valid(_player):
		return
	_update_facing()
	if DialogueManager.is_open and hint.visible:
		hint.visible = false ## diyalog kutusu açıkken baş üstü ipucu gizli
	# Modal: yaklaşma/engel mantığı dursun; idle animasyon sürsün.
	if UiGate.pauses_world_threats():
		_face_idle()
		return

	match mode:
		Mode.OBSERVE:
			_face_idle()
			if not _busy and global_position.distance_to(_player.global_position) < 90.0:
				_show_hint("…")
			elif not _busy:
				hint.visible = false
		Mode.WARN:
			_face_idle()
			_show_hint("Uzak dur.")
		Mode.INTERVENE:
			_process_intervene(delta)
		Mode.MOURNING:
			_face_idle()
			_show_hint("Sessizce bekle.")
		Mode.INTIMACY:
			_face_idle()
		Mode.COMBAT:
			_process_combat(delta)
		_:
			_face_idle()


func _on_dialogue_line_shown(speaker: String, _text: String) -> void:
	_speaking = speaker == GameState.keeper_speaker_name() or speaker in [
		"@shilda", "@shilda:stern", "Shilda", "Shilda:stern", "Siluet", "Silüet", "???",
	]
	if is_present() and mode != Mode.COMBAT:
		_face_idle()


func _on_dialogue_finished(_completed: bool) -> void:
	_speaking = false
	if is_present() and mode != Mode.COMBAT:
		_face_idle()


func _is_playing_one_shot() -> bool:
	return sprite.is_playing() and sprite.animation in [&"warn", &"attack", &"flower", &"grieve", &"disappear"]


func _face_idle() -> void:
	if _intervening or _departing or _mourning_anim_lock or _is_playing_one_shot():
		return
	if mode == Mode.COMBAT and _combat_phase == &"charge" and sprite.animation == &"dash":
		return
	var anim := &"observe"
	if mode == Mode.MOURNING:
		anim = &"grieve"
	elif human_form and sprite.sprite_frames.has_animation(&"human_idle"):
		anim = &"human_idle"
	elif is_present() and _speaking and mode != Mode.COMBAT:
		anim = &"talk"
	if sprite.animation != anim:
		sprite.play(anim)


func _on_animation_finished() -> void:
	if _departing:
		if sprite.animation != &"disappear":
			sprite.play(&"disappear")
			return
		visible = false
		_departing = false
	if mode != Mode.COMBAT:
		_face_idle()


## Sahnedeki bekçi önce etkileşimden çıkar, kaybolma klibi bitince gizlenir.
func play_disappear() -> bool:
	if _departing:
		return true
	if not visible or human_form or mode in [Mode.MOURNING, Mode.COMBAT]:
		return false
	_beat_gen += 1
	_shadow_beat_running = false
	_auto_naming_running = false
	_cancel_vigil_resume()
	_departing = true
	presence = "hidden"
	_busy = false
	_intervening = false
	_set_blocker(false)
	collision_layer = 0
	collision_mask = 0
	hint.visible = false
	if not _is_playing_one_shot():
		sprite.play(&"disappear")
	return true


func _process_intervene(delta: float) -> void:
	if not _intervening:
		return
	var to_target := _approach_target - global_position
	to_target.y = 0.0
	if absf(to_target.x) > 6.0:
		var step := signf(to_target.x) * approach_speed * delta
		global_position.x += step
		var anim := &"dash" if approach_speed >= CHARGE_SPEED else &"walk"
		if sprite.animation != anim and not _is_playing_one_shot():
			sprite.play(anim)
		if sprite.animation == &"walk":
			sprite.speed_scale = clampf(approach_speed / WALK_ANIM_SPEED, 0.25, 1.6)
	else:
		global_position.x = _approach_target.x
		_intervening = false
		sprite.speed_scale = 1.0
		_set_blocker(true)
		_face_idle()
		_show_hint("Dur.")


## Final sahnesi: insan formu boşta animasyonunu açar/kapatır (observe ezmesin).
func set_human_form(on: bool) -> void:
	human_form = on
	if sprite != null and mode != Mode.COMBAT:
		_face_idle()


func set_mode(new_mode: Mode) -> void:
	if mode == new_mode and new_mode != Mode.INTERVENE:
		if new_mode == Mode.WARN:
			_play_warning()
		return
	var previous_mode := mode
	mode = new_mode
	var mood: StringName = &"observe"
	match new_mode:
		Mode.OBSERVE:
			mood = &"observe"
		Mode.WARN:
			mood = &"warn"
			if previous_mode != Mode.MOURNING:
				_play_warning()
		Mode.INTERVENE:
			mood = &"intervene"
		Mode.MOURNING:
			mood = &"mourning"
			_face_idle()
		Mode.INTIMACY:
			mood = &"intimacy"
		_:
			mood = &"observe"
	GameState.world_memory_state["keeper_mood"] = mood
	mode_changed.emit(new_mode)


func _play_warning() -> void:
	if not visible or human_form or _intervening or _departing or _is_playing_one_shot():
		return
	sprite.play(&"warn")


func on_trigger_zone(zone_id: StringName, _body: Node) -> void:
	## Yasak / çıkış / lanet → önce uyar, tekrarında yumuşak engelle. Ölüm yok.
	if _busy or _departing:
		return
	if mode == Mode.MOURNING:
		return
	var key := String(zone_id)
	var count: int = int(_warn_counts.get(key, 0))
	_warn_counts[key] = count + 1

	if zone_id == &"curse":
		CurseManager.add_curse(8.0, zone_id)
		# Lanet yakını: tek fısıltı + hafif lanet; engel yok.
		if count <= 0:
			_busy = true
			set_mode(Mode.WARN)
			DialogueManager.whisper(GameState.keeper_speaker_name(), "Yaklaşma.")
			DialogueManager.whisper(GameState.keeper_speaker_name(), "Kırmızı ışık aklını alır.")
			await DialogueManager.dialogue_finished
			if DeathManager.is_dying:
				return
			set_mode(Mode.OBSERVE)
			_busy = false
		return

	if count <= 0:
		_do_warn(zone_id)
	else:
		_do_intervene(zone_id)


## Yasak bölge uyarısı bölgeye göre kısa varyant alır (aşama tonu: mesafeli -> ortak amaç).
func _warn_lines(zone_id: StringName) -> Array:
	if zone_id == &"forbidden":
		var room := String(RoomManager.get_active_room_id())
		if room.begins_with("library"):
			return ["Oraya girme.", "Sadece bakmakla kalmazsın."]
		if room.begins_with("experiment"):
			return ["O kapı bir daha açılmaz.", "Geri gel."]
		if room.begins_with("mirrors"):
			return ["Tek başına girme.", "Beni bekle."]
		if room.begins_with("core"):
			return ["Birlikte girelim.", "Önce hazır ol."]
	return _zone_lines.get(zone_id, {}).get("warn", ["Yaklaşma."])


func _do_warn(zone_id: StringName) -> void:
	var my_gen := _beat_gen
	_busy = true
	set_mode(Mode.WARN)
	CurseManager.add_curse(6.0, zone_id)
	var lines: Array = _warn_lines(zone_id)
	for line in lines:
		DialogueManager.whisper(GameState.keeper_speaker_name(), String(line))
	_show_hint(String(lines[0]))
	await DialogueManager.dialogue_finished
	if _beat_gen != my_gen or DeathManager.is_dying:
		_set_blocker(false)
		return
	await get_tree().create_timer(0.35).timeout
	if _beat_gen != my_gen or DeathManager.is_dying:
		_set_blocker(false)
		return
	if mode != Mode.INTERVENE:
		set_mode(Mode.OBSERVE)
		hint.visible = false
	_busy = false


func _do_intervene(zone_id: StringName) -> void:
	var my_gen := _beat_gen
	_busy = true
	set_mode(Mode.INTERVENE)
	# Oyuncu ile yasak nokta arasına yumuşak yerleş.
	if _player:
		var px: float = _player.global_position.x
		var side := -1.0 if zone_id == &"exit" else 1.0
		if zone_id == &"exit":
			_approach_target = Vector2(clampf(px + side * 40.0, _room_min_x() + 120.0, _room_max_x() - 20.0), home_position.y)
		else:
			_approach_target = Vector2(clampf(px + 36.0 * side, _room_min_x() + 100.0, _room_max_x() - 40.0), home_position.y)
	else:
		_approach_target = home_position
	_intervening = true
	_set_blocker(false)
	var lines: Array = _zone_lines.get(zone_id, {}).get("intervene", ["Dur."])
	for line in lines:
		DialogueManager.whisper(GameState.keeper_speaker_name(), String(line))
	await DialogueManager.dialogue_finished
	if _beat_gen != my_gen or DeathManager.is_dying:
		_set_blocker(false)
		return
	# Kısa bekle; yaklaşma _physics_process'te biter.
	await get_tree().create_timer(0.8).timeout
	if _beat_gen != my_gen or DeathManager.is_dying:
		_set_blocker(false)
		return
	_intervening = false
	_set_blocker(true)
	_face_idle()
	_show_hint("Dur.")
	await get_tree().create_timer(1.2).timeout
	if _beat_gen != my_gen or DeathManager.is_dying:
		_set_blocker(false)
		return
	# Engeli kaldır, eve dön — öldürme yok.
	_set_blocker(false)
	global_position = home_position
	set_mode(Mode.OBSERVE)
	hint.visible = false
	_busy = false


func _room_min_x() -> float:
	return RoomManager.get_room_bounds(RoomManager.get_active_room_id()).position.x


func _room_max_x() -> float:
	var b := RoomManager.get_room_bounds(RoomManager.get_active_room_id())
	return b.end.x if b.size.x > 0.0 else 640.0


func enter_mourning() -> void:
	await mourn_corpse(home_position, "")


func _mark_mourn_flower(corpse_id: String) -> void:
	if corpse_id != "":
		CorpseManager.mark_mourn_flower(corpse_id)
	else:
		GameState.world_memory_state["flowers_left"] = int(GameState.world_memory_state["flowers_left"]) + 1


## Önce ruhu ve bedeni örtmeyen uzaklıklar; dar odada yakın yerler yedek kalır.
const MOURN_SIDE_OFFSETS: Array[float] = [92.0, -92.0, 108.0, -108.0, 76.0, -76.0, 128.0, -128.0, 150.0, -150.0, 58.0, -58.0, 34.0, -34.0]


## Bedenin yanında, duvarın bu tarafında ve gerçek zemini olan en yakın yer (çukur ve ceset köprüsü sayılmaz).
func _mourn_spot(death_pos: Vector2) -> Vector2:
	var fallback := Vector2(death_pos.x + MOURN_SIDE_OFFSETS[0], home_position.y)
	var space := get_world_2d().direct_space_state if is_inside_tree() else null
	if space == null:
		return fallback
	var skip: Array[RID] = [get_rid()]
	for group_name in [&"player", &"corpse"]:
		for n in get_tree().get_nodes_in_group(group_name):
			if n is CollisionObject2D:
				skip.append((n as CollisionObject2D).get_rid())
	for thorn in get_tree().get_nodes_in_group("blood_thorn"):
		for child in thorn.get_children():
			if child is StaticBody2D:
				skip.append((child as StaticBody2D).get_rid())
	var bounds := RoomManager.get_room_bounds(RoomManager.get_active_room_id())
	var chest_y := home_position.y - 30.0
	for off in MOURN_SIDE_OFFSETS:
		var spot := Vector2(death_pos.x + off, home_position.y)
		if bounds.size.x > 0.0 and (spot.x < bounds.position.x + 24.0 or spot.x > bounds.end.x - 24.0):
			continue
		var wall := PhysicsRayQueryParameters2D.create(Vector2(death_pos.x, chest_y), Vector2(spot.x + signf(off) * 14.0, chest_y), 1, skip)
		if not space.intersect_ray(wall).is_empty():
			continue
		var has_floor := true
		for foot in [-10.0, 10.0]:
			var down := PhysicsRayQueryParameters2D.create(spot + Vector2(foot, -8.0), spot + Vector2(foot, 24.0), 1, skip)
			if space.intersect_ray(down).is_empty():
				has_floor = false
		if has_floor:
			return spot
	return fallback


func mourn_corpse(death_pos: Vector2, corpse_id: String) -> void:
	## Yas — önce observe ile tam görünür, sonra yavaşça diz çöküp çiçek bırakır ve doğrulur.
	if is_defeated():
		return
	_abort_combat()
	_departing = false
	_busy = true
	_set_blocker(false)
	_intervening = false
	var my_gen := _beat_gen
	_mourning_anim_lock = true
	set_mode(Mode.MOURNING)
	## Hangi odada olursa olsun yas için belirir (silüetten).
	visible = true
	z_index = 0
	if death_pos != Vector2.ZERO:
		global_position = _mourn_spot(death_pos)
		## Yanına çöktüğü bedene dönük başlar; yoksa eski yönüyle sırtını dönebiliyor.
		sprite.flip_h = global_position.x > death_pos.x
	var first := DeathManager.cinematic
	var fast := DeathManager._fast_mode()
	sprite.speed_scale = 1.0
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(&"observe"):
		sprite.play(&"observe")
	if fast:
		modulate = Color.WHITE
	else:
		modulate = Color(0.2, 0.16, 0.24, 0.0)
		var fade := create_tween()
		fade.tween_property(self, "modulate", Color.WHITE, 0.7 if first else 0.3)
		await fade.finished
		if not is_inside_tree() or my_gen != _beat_gen or mode != Mode.MOURNING:
			sprite.speed_scale = 1.0
			_mourning_anim_lock = false
			return
	var flower_marked := false
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(&"flower"):
		sprite.speed_scale = MOURN_FLOWER_SPEED
		sprite.play(&"flower")
		sprite.set_frame_and_progress(0, 0.0)
		if fast:
			_mark_mourn_flower(corpse_id)
			flower_marked = true
		else:
			var kneel_deadline := Time.get_ticks_msec() + 2200
			while is_inside_tree() and my_gen == _beat_gen and mode == Mode.MOURNING \
					and sprite.animation == &"flower" and sprite.frame < MOURN_FLOWER_KNEEL_FRAME \
					and Time.get_ticks_msec() < kneel_deadline:
				await get_tree().process_frame
			if not is_inside_tree() or my_gen != _beat_gen or mode != Mode.MOURNING:
				sprite.speed_scale = 1.0
				_mourning_anim_lock = false
				return
			_mark_mourn_flower(corpse_id)
			flower_marked = true
			sprite.pause()
			await DeathManager._wait(MOURN_FLOWER_HOLD_SEC)
			if not is_inside_tree() or my_gen != _beat_gen or mode != Mode.MOURNING:
				sprite.speed_scale = 1.0
				_mourning_anim_lock = false
				return
			sprite.play()
	if not flower_marked:
		_mark_mourn_flower(corpse_id)
	if first:
		## İlk ölüm: Shilda bedenin başında diz çöker, ilk kez konuşur.
		await DeathManager._wait(0.35)
		if not is_inside_tree() or my_gen != _beat_gen or mode != Mode.MOURNING:
			sprite.speed_scale = 1.0
			_mourning_anim_lock = false
			return
		DialogueManager.whisper(GameState.keeper_speaker_name(), "…")
		DialogueManager.whisper(GameState.keeper_speaker_name(), "Sıcaklığın çekiliyor. Burası seni bırakmayacak.")
		DialogueManager.whisper(GameState.keeper_speaker_name(), "Kalk artık. Daha bitmedi.")
		_show_hint("Sessizce bekle.")
		## Dokunuşla geçilir; geçilmezse kendiliğinden ilerler — ölüm akışı asla kilitlenmez.
		await DeathManager.wait_dialogue()
		await DeathManager._wait(0.25)
	else:
		## Sonraki ölümler: diyalog kutusu yok, kısa fısıltı + çiçek.
		var whisper := "Yine düştün."
		_show_hint(whisper)
		await DeathManager.wait_mourning_hint(whisper)
	sprite.speed_scale = 1.0
	_mourning_anim_lock = false
	if not is_inside_tree() or my_gen != _beat_gen:
		return
	set_mode(Mode.OBSERVE)
	hint.visible = false
	_busy = false
	place_for_room(RoomManager.get_active_room_id())


func _set_blocker(enabled: bool) -> void:
	_block_enabled = enabled
	if blocker_shape:
		## Fizik geri çağrısı içinden de çağrılabilir: şekil durumu ertelenerek değişir (M-P1-08).
		blocker_shape.set_deferred("disabled", not enabled)
	if blocker:
		blocker.visible = enabled


func _style_hint() -> void:
	var overlay := CanvasLayer.new()
	overlay.name = "MourningHintLayer"
	overlay.layer = 11
	add_child(overlay)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.apply_outlined(hint, 14)
	var sb := StyleBoxFlat.new()
	sb.bg_color = HINT_SCRIM
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0
	hint.add_theme_stylebox_override("normal", sb)


func _show_hint(text: String) -> void:
	var mourning := mode == Mode.MOURNING and not DeathManager.cinematic
	var host: Node = self
	if mourning:
		host = $MourningHintLayer
	if hint.get_parent() != host:
		hint.reparent(host, false)
	hint.add_theme_font_size_override("font_size", 20 if mourning else 14)
	hint.text = text
	hint.clip_text = false
	## Diyalog açıkken ipucu konuşma kutusuyla yarışmasın.
	hint.visible = not DialogueManager.is_open
	## 104×128 kare, offset (0,-59): etiket karenin hemen üstüne oturur.
	var top := -123.0
	if sprite and sprite.sprite_frames and String(sprite.animation) != "" and sprite.sprite_frames.has_animation(sprite.animation):
		var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if tex:
			top = sprite.position.y + sprite.offset.y * sprite.scale.y - tex.get_height() * absf(sprite.scale.y) * 0.5
	hint.reset_size()
	if mourning:
		var safe := get_viewport_rect()
		var hud := get_tree().get_first_node_in_group("hud")
		var safe_area := hud.get_node_or_null("SafeArea") as Control if hud else null
		if safe_area and safe_area.size.x > 0.0 and safe_area.size.y > 0.0:
			safe = safe.intersection(safe_area.get_global_rect())
		safe = safe.grow(-12.0)
		var anchor := get_global_transform_with_canvas() * Vector2(0.0, top)
		var preferred := anchor - Vector2(hint.size.x * 0.5, hint.size.y + 4.0)
		var minimum := Vector2(safe.position.x, minf(safe.position.y + 46.0, safe.end.y - hint.size.y))
		hint.position = preferred.clamp(minimum, safe.end - hint.size).round()
	else:
		hint.position = Vector2(-hint.size.x * 0.5, top - hint.size.y - 2.0)


## Shilda yalnız sakinken konuşulabilir (savaş modunda etkileşim hedefi olmaz).
func can_interact() -> bool:
	return mode != Mode.COMBAT and not _departing


## Etkileşim etiketi: ad söylenene dek "???", sonra "Shilda".
func get_interact_label() -> String:
	return GameState.keeper_speaker_name()


func on_interact(_by: Node) -> void:
	if EndingManager.current != EndingManager.Ending.NONE:
		return
	if not can_interact():
		return
	if _busy or DialogueManager.is_open:
		DialogueManager.advance()
		return
	# Barışma / Onarım mekaniği (Pillar 5)
	if bool(GameState.player_progress_knowledge.get("keeper_withdrew", false)) or mode == Mode.MOURNING:
		DialogueManager.say("Noroi", "Kusura bakma. Sana vurmak istemedim.")
		DialogueManager.say(GameState.keeper_speaker_name(), "Geçti. Sadece bir daha kılıç çekme.")
		await _await_dialogue_or_smoke()
		GameState.player_progress_knowledge["keeper_withdrew"] = false
		GameState.player_progress_knowledge["keeper_hurt"] = false
		var trust_state := GameState.get_shilda_trust_state()
		trust_state["reconciled"] = true
		modulate = Color.WHITE
		set_mode(Mode.OBSERVE)
		SaveManager.save_game()
		return
	## Ad yalnız bahçede (veya geç bölge yedeğinde) açılır. Nöbet odası yüz yüze ama adsızdır.
	if not GameState.is_shilda_named():
		var rid := String(RoomManager.get_active_room_id())
		if rid == "awakening_vigil" and not bool(GameState.player_progress_knowledge.get("vigil_parted", false)):
			await _run_vigil_meeting()
			return
		var late := false
		for pre in NAME_FALLBACK_PREFIXES:
			if rid.begins_with(pre):
				late = true
				break
		if rid == "decay_garden" or late:
			await _run_naming_scene()
			return
		_queue_stage_talk(rid)
		await _await_dialogue_or_smoke()
		return
	var active_room := String(RoomManager.get_active_room_id())
	## Bahçe (Dalga 2A): Shilda'nın kendisine dokunmak da güven konuşmasını açar; kapı orada açılır.
	if active_room == "decay_garden":
		var garden_root := RoomManager.get_active_room_root()
		var trust_node := garden_root.get_node_or_null("Interactive/ShildaGarden") if garden_root else null
		if trust_node and trust_node.has_method("on_interact"):
			await trust_node.on_interact(_by)
			return
	if active_room == "awakening":
		_queue_stage_talk(active_room)
		await _await_dialogue_or_smoke()
		return
	## Aynalar: her odanın konuşması bir kez, güven/uyarı satırlarından önce.
	if active_room.begins_with("mirrors") and MirrorTalk.play(active_room, MirrorGlass.is_reflection_absent()):
		await _await_dialogue_or_smoke()
		return
	# İyi yol: hazırlık varsa güven teklifi. Bahçede "tek başıma" diyene teklif açılmaz (seçim oyuncunun).
	var st: Dictionary = EndingManager.prep_status()
	var chose: Variant = EndingManager.explicit_final_choice()
	var chose_alone: bool = typeof(chose) == TYPE_BOOL and not chose
	if not chose_alone and active_room.begins_with("core") and EndingManager.has_both_shards() \
			and st["weight"] and st["code"] and st["echo"] and not st["trusted"] \
			and not bool(GameState.player_progress_knowledge.get("keeper_trust_offered", false)):
		DialogueManager.say(GameState.keeper_speaker_name(), "Bana… güvenebilir misin?")
		DialogueManager.say("Noroi", "Güveniyorum.")
		DialogueManager.say(GameState.keeper_speaker_name(), "Öyleyse kristale birlikte gidelim. Mührü ikimiz kırarız.")
		await _await_dialogue_or_smoke()
		GameState.player_progress_knowledge["keeper_trust_offered"] = true
		GameState.add_vigil_trust(1)
		set_mode(Mode.INTIMACY)
		SaveManager.save_game()
		return
	if chose_alone and active_room.begins_with("core"):
		DialogueManager.say(GameState.keeper_speaker_name(), "Kristal orada. Yolunu kesmeyeceğim.")
		await _await_dialogue_or_smoke()
		return
	if st["trusted"]:
		var line := "Kristal önümüzde. Hazırsan yaklaş." if active_room.begins_with("core") else "Çekirdek seni bekliyor."
		DialogueManager.say(GameState.keeper_speaker_name(), line)
		return
	match mode:
		Mode.WARN:
			DialogueManager.say(GameState.keeper_speaker_name(), "Uyardım, yaklaşma.")
		Mode.INTERVENE:
			DialogueManager.say(GameState.keeper_speaker_name(), "Geri çekil.")
		Mode.MOURNING:
			DialogueManager.say(GameState.keeper_speaker_name(), "…")
		Mode.INTIMACY:
			DialogueManager.say(GameState.keeper_speaker_name(), "Yanındayım.")
		_:
			_queue_stage_talk(active_room)


## §19 asama konusmasi: bolgeye gore Shilda sozu (1 Mesafeli, 2 Merak, 3 Guven, 4 Aci, 5 Ortak amac).
## Bölge konuşması kayıt başına bir kez tam çalar (`stage_talk_<bölge>`); sonrası tek kısa satır.
const STAGE_TALK_AGAIN := {
	"library": "Kapıları açmaya devam et.",
	"experiment": "Burada oyalanma.",
	"core": "Yanındayım.",
}


func _queue_stage_talk(room: String) -> void:
	if room == "library_witness":
		DialogueManager.say("Shilda", "Sus biraz. Üçü de konuşuyor.")
		return
	for region in STAGE_TALK_AGAIN:
		if room.begins_with(region):
			var key := "stage_talk_%s" % region
			if bool(GameState.player_progress_knowledge.get(key, false)):
				DialogueManager.say("Shilda", STAGE_TALK_AGAIN[region])
				return
			GameState.player_progress_knowledge[key] = true
	if room.begins_with("library"):
		DialogueManager.say("Noroi", "Peşimden mi geliyorsun?")
		DialogueManager.say("Shilda", "Peşinden gelmiyorum.")
		DialogueManager.say("Noroi", "O zaman her odada karşıma nasıl çıkıyorsun?")
		DialogueManager.say("Shilda", "Ben hep buradaydım. Sen kapıları açıp duruyorsun.")
	elif room.begins_with("experiment"):
		DialogueManager.say("Shilda", "Bu katta kimse uzun dayanmadı.")
		DialogueManager.say("Noroi", "Sen dayandın.")
		DialogueManager.say("Shilda", "Çıkışım yoktu.")
	elif room.begins_with("mirrors"):
		## Asıl konuşmalar mirror_talk.gd'de (oda başına bir kez); burası yalnız ikinci temasın kısa karşılığı.
		DialogueManager.say("Shilda", "Sen devam et, ben de geliyorum.")
	elif room.begins_with("core"):
		DialogueManager.say("Shilda", "Artık sona geldik.")
		DialogueManager.say("Noroi", "Korkuyor musun?")
		DialogueManager.say("Shilda", "Evet. Ama en azından yalnız değilim.")
	else:
		DialogueManager.say("Shilda", "İleri gitme. Orası güvenli değil.")


## Perde 1 sonu: yüz yüze, konuşan ???. Ad söylenmez. Yol açılır, gölge gider.
## Her giriş [[sorucu, soru], [[Noroi, cevap0], [Noroi, cevap1]]]; çiftler dialogue_lint tarafından taranır.
const VIGIL_QUESTIONS: Array = [
	[["@shilda", "Neden buradasın?"],
		[["Noroi", "Buraya nasıl düştüğümü bulmam gerek."], ["Noroi", "Seni ilgilendirmez."]]],
	[["@shilda", "Bana güveniyor musun?"],
		[["Noroi", "Şimdilik dinliyorum."], ["Noroi", "Hayır. Burada kimseye güvenmem."]]],
	[["@shilda", "Yarıktan gelen sesi duydun mu?"],
		[["Noroi", "Duydum. Kendi sesim gibiydi."], ["Noroi", "Hayır, bir şey duymadım."]]],
]
var _vigil_hooked: bool = false


## Nöbet odası: tanışma + 3 soru (güven ±1) + iz gölgesi. `awakening_vigil` yalnız konuşma bitti
## VE iz çözüldüyse işaretlenir. Cevaplar kalıcıdır; yarım kalan konuşma kalan sorularla sürer.
func _run_vigil_meeting() -> void:
	_vigil_hook()
	if _busy:
		return
	var gs := GameState.player_progress_knowledge
	if not bool(gs.get("vigil_talk_done", false)) and not PuzzleManager.is_solved(&"awakening_vigil"):
		_busy = true
		var answers: Array = gs.get("vigil_answers", [])
		if answers.is_empty():
			for line in DialogueData.get_set(&"awakening_vigil", &"meeting"):
				DialogueManager.say(String(line[0]), String(line[1]))
			await _await_dialogue_or_smoke()
		while answers.size() < VIGIL_QUESTIONS.size():
			var q: Array = VIGIL_QUESTIONS[answers.size()]
			var opts: Array = []
			for o in q[1]:
				opts.append(String(o[1]))
			var pick: int = await _vigil_ask(String(q[0][1]), opts)
			if pick < 0:
				_busy = false
				return
			answers.append(pick)
			gs["vigil_answers"] = answers
			GameState.add_vigil_trust(1 if pick == 0 else -1)
		gs["vigil_talk_done"] = true
		_busy = false
		GameState.knowledge_changed.emit(&"player")
		for sh in get_tree().get_nodes_in_group("vigil_shades"):
			sh.start_all()
	_vigil_try_finish()


func _vigil_hook() -> void:
	if _vigil_hooked:
		return
	_vigil_hooked = true
	PuzzleManager.puzzle_solved.connect(func(id: StringName) -> void:
		if id == &"awakening_vigil_trace" and RoomManager.get_active_room_id() == &"awakening_vigil":
			_vigil_try_finish())


## Konuşma bitti (veya eski kayıt çözülmüş) VE iz çözüldüyse nöbeti kapatır. Tekrar çağrılabilir.
func _vigil_try_finish() -> void:
	if _vigil_finishing:
		return
	if PuzzleManager.is_solved(&"awakening_vigil") and bool(GameState.player_progress_knowledge.get("vigil_parted", false)):
		return
	var talk_ok: bool = bool(GameState.player_progress_knowledge.get("vigil_talk_done", false)) or PuzzleManager.is_solved(&"awakening_vigil")
	if not talk_ok or not PuzzleManager.is_solved(&"awakening_vigil_trace"):
		return
	PuzzleManager.mark_solved(&"awakening_vigil")
	LorePointScript.record_evidence("ev_vigil_meeting", "Nöbet", "Nöbet odasında bir silüet yolu gösterdi, sonra kayboldu. Adını söylemedi.", "izler")
	GameState.player_progress_knowledge["seen_keeper"] = true
	## CS01 — Uyanış yarığı: Shilda ile ilk karşılaşma ve iz çözülünce bir kez oynar.
	## `vigil_parted` + kayıt sinematik GERÇEKTEN bittiğinde/atlandığında yazılır; kesilirse
	## (ölüm / ele geçirilme / sahne değişimi) sonraki denemede yeniden oynar (D2a-08).
	var cin := load("res://scripts/ui/cinematic_overlay.gd")
	_cancel_vigil_resume()
	_vigil_finishing = true
	await cin.play_once(get_tree(), "cs01_awakening_rift", false, cin.DIALOGUE_BREATH_SEC, _vigil_part)
	_vigil_finishing = false
	if not cin.has_seen(Engine.get_main_loop() as SceneTree, "cs01_awakening_rift"):
		return
	_vigil_part()


## Nöbet kapanır: sahnenin sonunda ekran siyahken çağrılır, oda açıldığında Shilda çoktan gitmiştir.
func _vigil_part() -> void:
	if bool(GameState.player_progress_knowledge.get("vigil_parted", false)):
		return
	GameState.player_progress_knowledge["vigil_parted"] = true
	SaveManager.save_game()
	if is_inside_tree() and RoomManager.get_active_room_id() == &"awakening_vigil":
		place_for_room(&"awakening_vigil")


func _can_vigil_resume_context() -> bool:
	return is_inside_tree() and is_visible_in_tree() \
			and RoomManager.get_active_room_id() == &"awakening_vigil" \
			and _vigil_scene_pending() \
			and not DeathManager.is_dying and not CurseManager.possessing


func _is_vigil_gameplay_free() -> bool:
	return UiGate.current_layer() == UiGate.Layer.NONE and not DialogueManager.is_open


func _watch_vigil_gate() -> void:
	if not UiGate.gate_changed.is_connected(_on_vigil_gate_changed):
		UiGate.gate_changed.connect(_on_vigil_gate_changed)


func _unwatch_vigil_gate() -> void:
	if UiGate.gate_changed.is_connected(_on_vigil_gate_changed):
		UiGate.gate_changed.disconnect(_on_vigil_gate_changed)


func _cancel_vigil_resume() -> void:
	_vigil_resume_gen += 1
	_vigil_resuming = false
	_unwatch_vigil_gate()


func _on_vigil_gate_changed(layer: UiGate.Layer) -> void:
	if not _can_vigil_resume_context():
		_cancel_vigil_resume()
		return
	if layer == UiGate.Layer.NONE:
		## Başlık kapanışı gibi aynı karede ertelenen katmanların (EyeOpenIntro) önce kilidi almasına izin ver.
		call_deferred("_vigil_resume")
	elif _vigil_resuming:
		## Bekleme sürerken modal/günlük/menü/diyalog açıldı: zamanlayıcıyı iptal et, kapanınca yeniden dene.
		_vigil_resume_gen += 1
		_vigil_resuming = false


## Konuşma ve iz tamam ama ara sahne yarıda kalmış (uygulama kapandı, oda değişti): odaya dönünce oynar.
func _vigil_resume() -> void:
	if _vigil_resuming:
		return
	if not _can_vigil_resume_context():
		_cancel_vigil_resume()
		return
	if not _is_vigil_gameplay_free():
		_watch_vigil_gate()
		return
	_vigil_resuming = true
	_vigil_resume_gen += 1
	var gen := _vigil_resume_gen
	_watch_vigil_gate()
	await get_tree().process_frame
	if gen != _vigil_resume_gen or not _can_vigil_resume_context():
		if gen == _vigil_resume_gen:
			_cancel_vigil_resume()
		return
	if not _is_vigil_gameplay_free():
		_vigil_resuming = false
		return
	await get_tree().create_timer(VIGIL_RESUME_DELAY_SEC).timeout
	if gen != _vigil_resume_gen or not _can_vigil_resume_context():
		if gen == _vigil_resume_gen:
			_cancel_vigil_resume()
		return
	if not _is_vigil_gameplay_free():
		_vigil_resuming = false
		return
	_cancel_vigil_resume()
	_vigil_try_finish()


func _vigil_scene_pending() -> bool:
	var know := GameState.player_progress_knowledge
	return not _vigil_finishing and not bool(know.get("vigil_parted", false)) \
			and (bool(know.get("vigil_talk_done", false)) or PuzzleManager.is_solved(&"awakening_vigil")) \
			and PuzzleManager.is_solved(&"awakening_vigil_trace")


## Seçimli soru; seçilen indeksi döndürür, iptalde -1. Headless/smoke'ta advance() ile seçenek 0 seçilir.
func _vigil_ask(prompt: String, opts: Array) -> int:
	var res := [-2]
	var on_made := func(i: int) -> void: res[0] = i
	var on_cancel := func() -> void: res[0] = -1
	DialogueManager.choice_made.connect(on_made)
	DialogueManager.choice_cancelled.connect(on_cancel)
	DialogueManager.ask(GameState.keeper_speaker_name(), prompt, PackedStringArray(opts))
	var auto := OS.get_environment("TORIMON_SMOKE") == "1" or DisplayServer.get_name() == "headless"
	var frames := 0
	var gen := _beat_gen
	while res[0] == -2 and frames < (900 if auto else 72000):
		frames += 1
		if auto:
			DialogueManager.advance()
		if not is_inside_tree() or gen != _beat_gen:
			break
		await get_tree().process_frame
		if not is_inside_tree() or gen != _beat_gen:
			break
	if DialogueManager.choice_made.is_connected(on_made):
		DialogueManager.choice_made.disconnect(on_made)
	if DialogueManager.choice_cancelled.is_connected(on_cancel):
		DialogueManager.choice_cancelled.disconnect(on_cancel)
	return res[0] if res[0] != -2 else -1


## Isim sahnesi: "???" konusur; "Ben Noroi." satirindan itibaren ad bilinir, kart "Shilda" olur.
func _run_naming_scene() -> void:
	_busy = true
	_queue_naming_lines()
	await _await_dialogue_or_smoke()
	_busy = false
	if not GameState.is_shilda_named():
		## 9. satırdan ("Ben Noroi.") önce iptal edildi/kesildi -> isim öğrenilmedi
		return
	GameState.player_progress_knowledge["shilda_talk_done"] = true
	GameState.player_progress_knowledge["seen_keeper"] = true
	GameState.player_progress_knowledge["awakening_mystery_seen"] = true
	GameState.knowledge_changed.emit(&"player")
	SaveManager.save_game()


## §17 satırları (denetim bunu doğrudan kuyruğa alıp satır satır ilerletir).
func _queue_naming_lines() -> void:
	DialogueManager.say("Noroi", "Ne zamandır orada duruyorsun?")
	DialogueManager.say("???", "Buraya geldiğinden beri.")
	DialogueManager.say("Noroi", "Benden ne istiyorsun?")
	DialogueManager.say("???", "Daha önce de birilerinin geldiğini gördüm.")
	DialogueManager.say("Noroi", "Çıkan oldu mu?")
	DialogueManager.say("???", "Hiçbiri çıkamadı.")
	DialogueManager.say("Noroi", "Adın ne senin?")
	DialogueManager.say("???", "Shilda.")
	DialogueManager.say_with("Noroi", "Ben Noroi.", func(): GameState.set_shilda_named(true))
	DialogueManager.say("Shilda", "Biliyorum.")
	DialogueManager.say("Noroi", "Adımı nereden biliyorsun?")
	DialogueManager.say("Shilda", "Senden önce içeri bir dosya düştü. Adın üstünde yazıyordu.")


func receive_player_strike() -> void:
	## Erken saldırı = ilişki olayı. Kalıcı son yalnız Çekirdek bölgesinde.
	if EndingManager.current != EndingManager.Ending.NONE or _departing:
		return
	## Aynı anda ölüm: önce oyuncunun ölümü çözülür, ölürken vuruş sayılmaz.
	if DeathManager.is_dying:
		return
	GameState.character_current_life_knowledge["struck_keeper"] = true
	_spawn_defensive_shield()
	var trust_state := GameState.get_shilda_trust_state()
	trust_state["strikes_dealt"] = int(trust_state.get("strikes_dealt", 0)) + 1
	if mode == Mode.COMBAT:
		## Karşılaşmada vuruş: geri sendeler, ilişki yine zedelenir ama son tetiklenmez.
		_combat_phase = &"stunned"
		_combat_timer = 0.6
		_flash(FLASH_STUN)
		return
	if not bool(GameState.player_progress_knowledge.get("awakening_mystery_seen", false)):
		DialogueManager.whisper(GameState.keeper_speaker_name(), "Henüz değil.")
		return
	_strikes += 1
	CurseManager.add_curse(10.0, &"strike_keeper")
	if sprite.sprite_frames and sprite.sprite_frames.has_animation("grieve"):
		sprite.play("grieve")
	_show_hint("!")
	var in_core := String(GameState.character_current_life_knowledge.get("room", "")).begins_with("core")
	if _strikes == 1:
		DialogueManager.say(GameState.keeper_speaker_name(), "Dur, yapma.")
		await _await_dialogue_or_smoke()
		return
	if _strikes == 2:
		DialogueManager.say(GameState.keeper_speaker_name(), "Dur artık. Senin düşmanın değilim.")
		await _await_dialogue_or_smoke()
		var was_trusted := bool(GameState.player_progress_knowledge.get("trusted_keeper", false))
		GameState.player_progress_knowledge["trusted_keeper"] = false
		GameState.player_progress_knowledge["keeper_hurt"] = true
		_warn_trust_lost(was_trusted, _strikes)
		return
	if _strikes >= STRIKES_TO_BAD:
		if not in_core:
			## İlk bölgeler: ilişki kırılır; oyun bitmez. Onarım mümkün.
			DialogueManager.say(GameState.keeper_speaker_name(), "Yeter.")
			DialogueManager.say(GameState.keeper_speaker_name(), "Uzak duruyorum. Konuşmaya karar verirsen buradayım.")
			await _await_dialogue_or_smoke()
			var was_trusted_bad := bool(GameState.player_progress_knowledge.get("trusted_keeper", false))
			GameState.player_progress_knowledge["trusted_keeper"] = false
			GameState.player_progress_knowledge["keeper_hurt"] = true
			GameState.player_progress_knowledge["keeper_withdrew"] = true
			_warn_trust_lost(was_trusted_bad, _strikes)
			set_mode(Mode.MOURNING)
			modulate = Color(0.45, 0.4, 0.48, 0.75)
			_strikes = 0 ## onarım için sıfırla
			SaveManager.save_game()
			return
		else:
			## Çekirdekte Shilda düşmez: vuruş savuşturulur (öldürülemez).
			_strikes = 0
			_flash(FLASH_PARRY)
			DialogueManager.say(GameState.keeper_speaker_name(), "Beni durduramazsın. Ben de senin yolunu kesmeyeceğim.")
			await _await_dialogue_or_smoke()


# --- Sargı hafızası ---------------------------------------------------------------

func is_defeated() -> bool:
	## Shilda öldürülemez (v3). Eski çağrılar için sabit false.
	return false


func _hide_defeated() -> void:
	_abort_combat()
	presence = "hidden"
	_busy = false
	_set_blocker(false)
	visible = false
	collision_layer = 0
	collision_mask = 0
	hint.visible = false
	set_mode(Mode.OBSERVE)


## Karşılaşmayı anında kes: hitbox/çarpışma kapanır, atılma rengi ve hızı sıfırlanır.
func _abort_combat() -> void:
	if mode == Mode.COMBAT:
		end_encounter(false)
	_combat_phase = &"idle"
	_combat_timer = 1.0
	_combat_hit_done = false
	_facing_locked = false
	_dash_settle_t = 0.0
	_charge_stuck_frames = 0
	_consecutive_claws = 0
	_mourning_anim_lock = false
	collision_mask = 0
	velocity = Vector2.ZERO
	sprite.speed_scale = 1.0
	if modulate.r > 1.05 or modulate.g < 0.95:
		modulate = Color.WHITE
	hint.visible = false


func _on_player_reborn() -> void:
	_attack_grace = REBIRTH_GRACE
	_player = get_tree().get_first_node_in_group("player") as Node2D
	call_deferred("place_for_room", RoomManager.get_active_room_id())


func _on_player_death_started(_reason: StringName) -> void:
	## Ruh hedef alınmaz: savaş anında durur.
	_abort_combat()
	_intervening = false
	_mourning_anim_lock = false
	sprite.speed_scale = 1.0
	_set_blocker(false)
	_attack_grace = REBIRTH_GRACE
	if bool(GameState.character_current_life_knowledge.get("struck_keeper", false)):
		GameState.world_memory_state["keeper_bandaged"] = true
		GameState.world_memory_state["keeper_bandage_line_pending"] = true


func _maybe_bandage_line() -> void:
	if not bool(GameState.world_memory_state.get("keeper_bandage_line_pending", false)):
		return
	if not is_present() or DialogueManager.is_open:
		return
	GameState.world_memory_state["keeper_bandage_line_pending"] = false
	DialogueManager.say("Shilda", "Vurduğun yer hâlâ ağrıyor.")
	## Kitap alındıktan sonra Noroi ölünce unutmaz; "sen unuttun" yanlış olur.
	if GameState.has_story_flag(&"memory_book_taken"):
		DialogueManager.say("Shilda", "Bunu da kitabına yaz.")
	else:
		DialogueManager.say("Shilda", "Sen unuttun ama ben unutmadım.")


# --- Savaş karşılaşması: pençe + atılma + çatlak duvar ------------------------------------

func start_encounter(encounter_id: StringName) -> void:
	if EndingManager.current != EndingManager.Ending.NONE or is_defeated() or DeathManager.is_dying:
		return
	_encounter_id = encounter_id
	_departing = false
	if sprite.animation == &"disappear":
		sprite.play(&"observe")
	presence = "present"
	visible = true
	z_index = 0
	collision_layer = _saved_layer
	collision_mask = 1
	modulate = Color.WHITE
	_busy = true
	_combat_phase = &"idle"
	_combat_timer = 1.0
	_facing_locked = false
	_consecutive_claws = 0
	_charge_stuck_frames = 0
	_ignore_corpse_collisions()
	set_mode(Mode.COMBAT)


func end_encounter(success: bool) -> void:
	if mode != Mode.COMBAT:
		return
	collision_mask = 0
	_combat_phase = &"idle"
	_facing_locked = false
	_consecutive_claws = 0
	_charge_stuck_frames = 0
	_busy = false
	sprite.speed_scale = 1.0
	modulate = Color.WHITE
	set_mode(Mode.OBSERVE)
	encounter_finished.emit(_encounter_id if success else &"")


func _ignore_corpse_collisions() -> void:
	if not is_inside_tree():
		return
	for c in get_tree().get_nodes_in_group("corpse"):
		if c is PhysicsBody2D and is_instance_valid(c):
			add_collision_exception_with(c)


func _active_cracked_wall() -> Node2D:
	if _encounter_id != &"shilda_wall" or not is_inside_tree():
		return null
	var room_root := RoomManager.get_active_room_root()
	for n in get_tree().get_nodes_in_group("cracked_wall"):
		if n is Node2D and is_instance_valid(n) and (room_root == null or room_root.is_ancestor_of(n)):
			if not n.has_method("is_broken") or not n.is_broken():
				return n as Node2D
	return null


func _near_cracked_wall(wall: Node2D, tol: float) -> bool:
	return absf(wall.global_position.x - global_position.x) - WALL_HALF_SUM <= tol


func _begin_charge_windup(dir: float) -> void:
	_consecutive_claws = 0
	_facing_locked = true
	_combat_phase = &"charge_windup"
	_combat_timer = CHARGE_WINDUP
	_charge_dir = dir if dir != 0.0 else 1.0
	sprite.flip_h = _charge_dir < 0.0
	## Çömelme: dash f2 hazırlık boyunca tutulur.
	sprite.speed_scale = 1.0
	sprite.play(&"dash")
	sprite.pause()
	sprite.frame = DASH_CROUCH_FRAME
	_flash(FLASH_TELEGRAPH)
	_show_hint("!")
	_sfx(&"keeper_telegraph")


func _process_combat(delta: float) -> void:
	if not is_instance_valid(_player) or DeathManager.is_dying:
		return
	_combat_timer -= delta
	if _attack_grace > 0.0 and _combat_phase == &"idle":
		_combat_timer = maxf(_combat_timer, _attack_grace)
	var dx := _player.global_position.x - global_position.x
	match _combat_phase:
		&"idle":
			_facing_locked = false
			_face_player()
			var is_wall_fight := _encounter_id == &"shilda_wall"
			var stop_dist := SHILDA_WALL_IDLE_STOP_DIST if is_wall_fight else CLAW_RANGE * 1.4
			var want_walk := absf(dx) > stop_dist
			if want_walk and is_wall_fight and dx < 0.0 and global_position.x <= SHILDA_WALL_MIN_X + 1.0:
				want_walk = false
			## Yalnız gerçekten yürürken "walk" (ayak kayması ve duvara karşı yerinde deparlanma yok).
			if want_walk:
				_ignore_corpse_collisions()
				var prev_x := global_position.x
				velocity = Vector2(signf(dx) * COMBAT_WALK_SPEED, 0)
				move_and_slide()
				if is_wall_fight and global_position.x < SHILDA_WALL_MIN_X:
					global_position.x = SHILDA_WALL_MIN_X
				var moved := absf(global_position.x - prev_x)
				var blocked := moved < 0.5 and (is_on_wall() or get_slide_collision_count() > 0 or (is_wall_fight and dx < 0.0 and global_position.x <= SHILDA_WALL_MIN_X + 0.5))
				if blocked:
					velocity = Vector2.ZERO
					if sprite.animation != &"observe" and not _is_playing_one_shot():
						sprite.play(&"observe")
					sprite.speed_scale = 1.0
				else:
					if sprite.animation != &"walk":
						sprite.play(&"walk")
					sprite.speed_scale = COMBAT_WALK_SPEED / WALK_ANIM_SPEED
			else:
				velocity = Vector2.ZERO
				if sprite.animation != &"observe" and not _is_playing_one_shot():
					sprite.play(&"observe")
				sprite.speed_scale = 1.0
			if _combat_timer <= 0.0:
				var want_claw := absf(dx) <= CLAW_RANGE * 1.3 and _consecutive_claws < 1
				if want_claw:
					_consecutive_claws += 1
					_facing_locked = true
					_combat_phase = &"claw_windup"
					_combat_timer = CLAW_WINDUP
					_begin_claw()
					_flash(FLASH_TELEGRAPH)
					_show_hint("!")
					_sfx(&"keeper_telegraph")
				else:
					var target_dir := signf(dx) if dx != 0.0 else 1.0
					var wall := _active_cracked_wall()
					if wall != null:
						var to_wall := wall.global_position.x - global_position.x
						if target_dir * to_wall > 0.0 and absf(to_wall) < WALL_REPOSITION_MIN_DIST:
							_consecutive_claws = 0
							_reposition_dir = -signf(to_wall) if to_wall != 0.0 else -1.0
							_reposition_wall_dir = signf(to_wall) if to_wall != 0.0 else 1.0
							_facing_locked = true
							_combat_phase = &"reposition"
							_combat_timer = WALL_REPOSITION_MAX_SEC
							return
					_begin_charge_windup(target_dir)
		&"reposition":
			_ignore_corpse_collisions()
			var prev_x := global_position.x
			velocity = Vector2(_reposition_dir * WALL_REPOSITION_SPEED, 0)
			move_and_slide()
			if _encounter_id == &"shilda_wall" and global_position.x < SHILDA_WALL_MIN_X:
				global_position.x = SHILDA_WALL_MIN_X
			sprite.flip_h = _reposition_dir < 0.0
			var moved := absf(global_position.x - prev_x)
			if moved >= 0.5:
				if sprite.animation != &"walk":
					sprite.play(&"walk")
				sprite.speed_scale = clampf(WALL_REPOSITION_SPEED / WALK_ANIM_SPEED, 0.5, 1.5)
			else:
				if sprite.animation != &"observe" and not _is_playing_one_shot():
					sprite.play(&"observe")
				sprite.speed_scale = 1.0
			var wall := _active_cracked_wall()
			var far_enough := wall == null or absf(wall.global_position.x - global_position.x) >= WALL_REPOSITION_TARGET_DIST
			if far_enough or _combat_timer <= 0.0 or (_encounter_id == &"shilda_wall" and global_position.x <= SHILDA_WALL_MIN_X + 1.0):
				velocity = Vector2.ZERO
				_begin_charge_windup(_reposition_wall_dir)
		&"claw_windup":
			_tick_claw(delta)
		&"charge_windup":
			if sprite.animation == &"dash" and not sprite.is_playing():
				sprite.frame = DASH_CROUCH_FRAME
			if _combat_timer <= 0.0:
				_ignore_corpse_collisions()
				_combat_phase = &"charge"
				_charge_travel = 0.0
				_charge_stuck_frames = 0
				_combat_hit_done = false
				_sfx(&"keeper_charge")
				sprite.flip_h = _charge_dir < 0.0
				sprite.speed_scale = 1.0
				if sprite.animation != &"dash":
					sprite.play(&"dash")
				sprite.frame = DASH_LOOP_FIRST
				sprite.play(&"dash")
				modulate = FLASH_CHARGE
				hint.visible = false
		&"charge":
			_ignore_corpse_collisions()
			var prev_x := global_position.x
			var step := _charge_dir * CHARGE_SPEED * delta
			velocity = Vector2(_charge_dir * CHARGE_SPEED, 0)
			var col := move_and_collide(Vector2(step, 0))
			var moved := absf(global_position.x - prev_x)
			_charge_travel += absf(step)
			if not _combat_hit_done and absf(_player.global_position.x - global_position.x) < 26.0 and absf(_player.global_position.y - global_position.y) < 48.0:
				_combat_hit_done = true
				_hit_player()
			var wall := _active_cracked_wall()
			var toward_wall := wall != null and _charge_dir * (wall.global_position.x - global_position.x) > 0.0
			if col:
				var other := col.get_collider()
				if other and other.has_method("receive_keeper_charge"):
					other.receive_keeper_charge(self)
				elif toward_wall and _near_cracked_wall(wall, WALL_CONTACT_TOLERANCE):
					wall.receive_keeper_charge(self)
				_wall_impact()
			elif toward_wall and _near_cracked_wall(wall, 6.0):
				wall.receive_keeper_charge(self)
				_wall_impact()
			else:
				if moved < 0.5 and absf(step) >= 0.5:
					_charge_stuck_frames += 1
				else:
					_charge_stuck_frames = 0
				var hit_left_clamp := _encounter_id == &"shilda_wall" and _charge_dir < 0.0 and global_position.x <= SHILDA_WALL_MIN_X
				if hit_left_clamp:
					global_position.x = SHILDA_WALL_MIN_X
				var charge_done := hit_left_clamp or _charge_travel >= CHARGE_MAX_DIST or _out_of_room()
				if _charge_stuck_frames >= 3:
					if toward_wall and _near_cracked_wall(wall, WALL_CONTACT_TOLERANCE):
						wall.receive_keeper_charge(self)
					_wall_impact()
				elif charge_done:
					if toward_wall and _near_cracked_wall(wall, WALL_CONTACT_TOLERANCE):
						wall.receive_keeper_charge(self)
						_wall_impact()
					else:
						_combat_phase = &"recover"
						_combat_timer = 0.8
						velocity = Vector2.ZERO
						_dash_stop_pose()
						modulate = Color.WHITE
		&"stunned", &"recover":
			if _dash_settle_t > 0.0:
				## Duruş/duvar karesi (dash f5) kısa süre görünür.
				_dash_settle_t -= delta
			elif sprite.animation != "grieve" and _combat_phase == &"stunned":
				sprite.speed_scale = 1.0
				sprite.play("grieve")
			elif _combat_phase == &"recover" and sprite.animation != "observe" and not _is_playing_one_shot():
				sprite.speed_scale = 1.0
				sprite.play("observe")
			if _combat_timer <= 0.0:
				_combat_phase = &"idle"
				_combat_timer = randf_range(0.6, 1.1)
				_facing_locked = false
				sprite.speed_scale = 1.0
				modulate = Color.WHITE


## Pençe başlangıcı: "attack" hazırlık kareleri (f0-f3) tam CLAW_WINDUP sürede oynar; vuruş yok.
func _begin_claw() -> void:
	_claw_t = 0.0
	_claw_contact_started = false
	_claw_checked = false
	_combat_hit_done = false
	sprite.speed_scale = (float(CLAW_CONTACT_FIRST) / CLAW_FPS) / CLAW_WINDUP
	sprite.play(&"attack")
	sprite.set_frame_and_progress(0, 0.0)


## Pençe saati: temas yalnız f4-f5 (yön + menzil kontrolü). Uzun adım pencereyi atlarsa bir kez yine bakılır.
func _tick_claw(delta: float) -> void:
	_claw_t += delta
	if _claw_t < CLAW_WINDUP:
		return
	if not _claw_contact_started:
		_claw_contact_started = true
		sprite.speed_scale = 1.0
		if sprite.animation != &"attack":
			sprite.play(&"attack")
		if sprite.frame < CLAW_CONTACT_FIRST:
			sprite.set_frame_and_progress(CLAW_CONTACT_FIRST, 0.0)
		_sfx(&"keeper_claw")
		modulate = Color.WHITE
		hint.visible = false
	var f := CLAW_CONTACT_FIRST + int(floorf((_claw_t - CLAW_WINDUP) * CLAW_FPS + 0.0001))
	if not _combat_hit_done and (f <= CLAW_CONTACT_LAST or not _claw_checked):
		_claw_checked = true
		if _claw_overlaps_player():
			_combat_hit_done = true
			_hit_player()
	if f > CLAW_CONTACT_LAST:
		_combat_phase = &"recover"
		_combat_timer = 0.7


func _claw_overlaps_player() -> bool:
	if not is_instance_valid(_player):
		return false
	var dx := _player.global_position.x - global_position.x
	var facing := -1.0 if sprite.flip_h else 1.0
	if dx * facing < -4.0:
		return false ## arkadaki oyuncuya pençe değmez
	return absf(dx) <= CLAW_RANGE and absf(_player.global_position.y - global_position.y) < 48.0


func _dash_stop_pose() -> void:
	sprite.speed_scale = 1.0
	if sprite.animation != &"dash":
		sprite.play(&"dash")
	sprite.pause()
	sprite.frame = DASH_STOP_FRAME
	_dash_settle_t = 1.0 / 12.0


func _on_sprite_frame_changed() -> void:
	## Atılma döngüsü: f3-f4 arası; f5 yalnız duruşta.
	if sprite.animation == &"dash" and mode == Mode.COMBAT and _combat_phase == &"charge" \
			and sprite.frame > DASH_LOOP_LAST:
		sprite.frame = DASH_LOOP_FIRST


func _update_facing() -> void:
	if _facing_locked or not is_instance_valid(_player):
		return
	if mode == Mode.COMBAT and _combat_phase in [&"charge_windup", &"charge"]:
		return
	var dx := _player.global_position.x - global_position.x
	if absf(dx) > FLIP_DEADZONE:
		sprite.flip_h = dx < 0.0


func _wall_impact() -> void:
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.65)
	if mode != Mode.COMBAT:
		return
	_combat_phase = &"stunned"
	_combat_timer = 1.4
	velocity = Vector2.ZERO
	_dash_stop_pose()
	modulate = Color.WHITE
	var b := RoomManager.get_room_bounds(RoomManager.get_active_room_id())
	var min_x := maxf(b.position.x + 24.0, SHILDA_WALL_MIN_X if _encounter_id == &"shilda_wall" else b.position.x + 24.0)
	var max_x := (b.end.x - 24.0) if b.size.x > 0.0 else 1400.0
	global_position.x = clampf(global_position.x - _charge_dir * WALL_IMPACT_REBOUND, min_x, max_x)


func _hit_player() -> void:
	if DeathManager.is_dying or _attack_grace > 0.0 or not is_instance_valid(_player):
		return
	if _player.has_method("receive_hazard_hit"):
		if _player.has_method("is_shadow_dashing") and _player.is_shadow_dashing():
			return
		_player.receive_hazard_hit(global_position.x)


func _out_of_room() -> bool:
	var b := RoomManager.get_room_bounds(RoomManager.get_active_room_id())
	return global_position.x < b.position.x + 20.0 or global_position.x > b.end.x - 20.0


func _face_player() -> void:
	_update_facing()


func _spawn_defensive_shield() -> void:
	var shield := Node2D.new()
	shield.name = "DefensiveShield"
	shield.z_index = 6
	add_child(shield)
	var ring := Line2D.new()
	ring.width = 2.5
	ring.default_color = Color(Palette.PALE_LILAC, 0.85)
	var pts := PackedVector2Array()
	for i in 17:
		var rad := i * TAU / 16.0
		pts.append(Vector2(cos(rad), sin(rad)) * 36.0)
	ring.points = pts
	shield.add_child(ring)
	shield.position = Vector2(0, -28)
	var tw := shield.create_tween().set_parallel(true)
	tw.tween_property(shield, "scale", Vector2(1.3, 1.3), 0.35)
	tw.tween_property(shield, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(shield.queue_free)
	_sfx(&"sword_hit")


## Güven kaybı asla sessiz olmaz: kırmızı parlama + kart + tek satır uyarı (Dalga 2A).
func _warn_trust_lost(was_trusted: bool, hits: int = 2) -> void:
	_flash(FLASH_TELEGRAPH)
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.35)
	SealBanner.show_banner("GÜVEN KIRILDI", "%s artık sana güvenmiyor." % GameState.keeper_speaker_name())
	## Vuruş sayısına göre tutarlı metin; onarım mümkün olduğundan "kurulamaz" denmez (M-P1-16).
	var count_txt := "ikinci kez" if hits <= 2 else "yine"
	if was_trusted:
		DialogueManager.say("Noroi", "Kılıcım ona %s geldi. Aramızdaki güven koptu." % count_txt)
	elif hits <= 2:
		DialogueManager.say("Noroi", "Kılıcım ona %s geldi. Benden iyice uzaklaştı." % count_txt)
	else:
		DialogueManager.say("Noroi", "Ona bir kez daha vurdum. Geri çekildi; gönlünü almak bana kaldı.")


func _flash(c: Color) -> void:
	modulate = c


func _sfx(id: StringName) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(id)


func _await_dialogue_or_smoke() -> void:
	if OS.get_environment("TORIMON_SMOKE") == "1" or DisplayServer.get_name() == "headless":
		var safety := 0
		while DialogueManager.is_open and safety < 100:
			safety += 1
			DialogueManager.advance()
			await get_tree().process_frame
		return
	await DialogueManager.dialogue_finished
