extends CharacterBody2D
## Side-view Noroi: yürü, zıpla, saldır (kombo), dash (afterimage), ruh kesimi, etkileş.

const InteractGlowLib := preload("res://scripts/world/interact_glow.gd")

const SPEED := 175.0
const ACCELERATION := 1150.0
const FRICTION := 1350.0
## Yerde ters yön freni ve duruş eşikleri (yalnız zemin; hava kontrolü değişmez).
const TURN_BRAKE_MULT := 1.85
const TURN_SPEED := 35.0
const STOP_SPEED := 25.0
## Bu eşiğin altındaki yatay girdi yön sayılmaz.
const MOVE_DEADZONE := 0.1
const DASH_SPEED := 340.0
const DASH_TIME := 0.18
const DASH_COOLDOWN := 0.45
## Saldırı klibi (noroi.tres attack: 6 kare @16 fps = 0.375 sn). Vuruş penceresi kareye bağlı:
## f0-f1 hazırlık (vuruş YOK) · f2-f4 aktif (tepe f3 = 0.1875 sn) · f5 toparlanma.
const ATTACK_TIME := 0.375
const ATTACK_FPS := 16.0
const ATTACK_FRAME_COUNT := 6
const ATTACK_ACTIVE_FIRST := 2
const ATTACK_ACTIVE_LAST := 4
## Kombo tamponu: basış saklanır, sonraki vuruş en erken bu karede başlar (salınım ortası iptal yok).
const CANCEL_FRAME := 5
## 8-karelik attack3 (göreli sürelerle [1,1,0.5,1.25,1.25,1.25,0.625,0.625] @16 fps = 468.75 ms).
const ATTACK3_ACTIVE_FIRST := 3
const ATTACK3_ACTIVE_LAST := 5
const ATTACK3_CANCEL_FRAME := 6
const COMBO_WINDOW := 0.38
const GRAVITY := 900.0
const JUMP_VELOCITY := -322.0
const JUMP_CUT := 0.45
const COYOTE_TIME := 0.10
const JUMP_BUFFER := 0.12
## Tepe noktası: tuş basılıyken ve dikey hız küçükken yer çekimi yumuşar (kısa süzülme).
const APEX_SPEED := 60.0
const APEX_GRAVITY_MULT := 0.55
const LAND_SFX_SPEED := 160.0
const MAX_FALL := 520.0
const HITSTOP := 0.06 ## ~60 ms
const SKILL_COOLDOWN := 0.8
## Fizik katmanları: 1 dünya · 2 oyuncu · 4 tehlike · 8 etkileşim · 16 lanet bariyeri · 32 kırılabilir
const LAYER_CURSE_BARRIER := 16
const LAYER_BREAKABLE := 32

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_area: Area2D = $AttackArea
@onready var interact_area: Area2D = $InteractArea

var _state: StringName = &"idle"
var _dash_timer: float = 0.0
var _attack_timer: float = 0.0
var _facing: float = 1.0
## Yankı tekrarı: son ~3 sn konum/animasyon halkası (ölümde cesede yazılır).
const TRAIL_STEP := 0.1
const TRAIL_MAX := 30
var _trail: Array = []
var _trail_t: float = 0.0
var _dash_dir: float = 1.0
var _stagger_timer: float = 0.0
var _input_locked: bool = false
var _hurt_cooldown: float = 0.0
var _coyote: float = 0.0
var _jump_buffer: float = 0.0
var _jump_held: bool = false
## Hava fazı: jump_start · rising · apex · falling · landing · ground (animasyon/ses/test için).
var air_phase: StringName = &"ground"
var _phase_timer: float = 0.0
var _last_land_ms: int = -10000
var _dash_cd: float = 0.0
var _skill_cd: float = 0.0
var _combo: int = 0
var _combo_timer: float = 0.0
var _hit_this_swing: Array = []
## Saldırı klip zamanı (sn, klip hızında): kare penceresi bundan türetilir (gecikmeli karede bile atlanmaz).
var _attack_clip_t: float = 0.0
var _attack_rate: float = 1.0
var _attack_anim: StringName = &"attack"
var _attack_frame_starts: Array[float] = []
var _attack_frame_ends: Array[float] = []
var _attack_duration: float = ATTACK_TIME
var _attack_active_first: int = ATTACK_ACTIVE_FIRST
var _attack_active_last: int = ATTACK_ACTIVE_LAST
var _attack_cancel_frame: int = CANCEL_FRAME
var _attack_window_done: bool = false
var _attack_buffered: bool = false
## Ruh Kesimi: dalga salınım karesinde (soul_cast f2) çıkar, t=0'da değil.
const SOUL_CAST_RELEASE_FRAME := 2
var _pending_wave_t: float = -1.0
## i-frame: opak palet yanıp sönmesi (alfa ile kaybolma yok).
var _hurt_flash: bool = false
const HURT_FLASH_TINT := Color("#D95B6E")
const AFTERIMAGE_TINT := Color("#9EB0C9")
## Ayak kayması: klip başına adım uzunluğu (px/kare). speed_scale = |vx| / (stride × fps).
const STRIDE_PX := {&"push": 6.69}
## Mesafe-kilitli yürüyüş/koşu sınırları (px, son eleman tam çevrim). Noroi V4 yürüyüşü destek-botu merkezleri:
## f0→f4 sağ destek 60.5→57.5→53.5→50.0→46.5 (3.0, 4.0, 3.5, 3.5), f4→f0 sol destek 61.0→57.5→53.5→50.0→46.5 (3.5, 4.0, 3.5, 3.5).
## Kare içindeki kalan kayma (±yarım adım) `walk_foot_lock.gdshader` ile yalnız baldır-bot satırlarında giderilir.
const WALK_BOUNDARIES := [0.0, 3.0, 7.0, 10.5, 14.0, 17.5, 21.5, 25.0, 28.5]
## Basan botun topuk pikseli destek evresi (f0–f3, f4–f7) boyunca 57→54→50→46; evre başına göre tam piksel geri kayması.
const WALK_SOLE_BACK := [0.0, 3.0, 7.0, 11.0, 0.0, 3.0, 7.0, 11.0]
## Evre çapası: kare ortalarında kayma en çok 0,75 px (yuvarlama öncesi) kalır; .25/.75 kesirleri yuvarlama sınırından uzaktır.
const WALK_SUPPORT_MID := 1.75
const WALK_FOOT_LOCK := preload("res://assets/shaders/walk_foot_lock.gdshader")
## Noroi V3 koşusu: yer adımları destek-botu merkezinden (f0→f1 12, f1→f2 15.5, f4→f5 10, f5→f6 14 = 51.5 px);
## f2→f4 ve f6→f0 uçuşunda ayak yerde değil, yer adımlarının ortalaması (13 px) kullanılır.
const RUN_BOUNDARIES := [0.0, 12.0, 27.5, 40.5, 53.5, 63.5, 77.5, 90.5, 103.5]
## carry_run bacakları run ile aynı karelerdir; tablo da aynıdır.
const CARRY_RUN_BOUNDARIES := [0.0, 12.0, 27.5, 40.5, 53.5, 63.5, 77.5, 90.5, 103.5]
## Noroi V4 push: gerçek 8-kare dönüşümlü itme adımı destek-botu merkezleri:
## f0→f4 sağ destek 54.5→47.0→41.0→34.0→28.5 (7.5, 6.0, 7.0, 5.5), f4→f0 sol destek 55.0→48.0→41.0→34.0→27.5 (7.0, 7.0, 7.0, 6.5).
const PUSH_BOUNDARIES := [0.0, 7.5, 13.5, 20.5, 26.0, 33.0, 40.0, 47.0, 53.5]
## Gövde dokusunun zemine oturan ofseti (96×96, taban satırı 91).
const SPRITE_OFFSET := Vector2(0, -44)
## Koşuda baş hücre merkezinin ~3 px önündedir; yön dönünce ayna ~6 px sıçratır. Dönüş karesinde gövde eski baş
## yerine yakın çizilir ve TURN_EASE_TICKS fizik adımında (≈2 video karesi) tam piksellerle yerine oturur. Yalnız görsel.
const TURN_EASE_PX := 6.0
const TURN_EASE_TICKS := 4
var _turn_ticks: int = 0
var _turn_dir: float = 1.0
var _walk_mat: ShaderMaterial = null
var _gait_anim: StringName = &""
var _gait_distance: float = 0.0
var _gait_total: float = 0.0
var _gait_left: bool = false
var _walk_x: float = 0.0
## Bu hızın üstünde inişte "land" atlanır, koşu temas karesine (f0) geçilir.
const LAND_RUN_SPEED := 40.0
## Kılıç kutusu gövdeye doğru uzar: Noroi'nin üstüne binmiş düşman da vurulur (uç menzil aynı kalır).
const SWORD_BACK_REACH := 20.0
## Hasar geri savurması: ilk hız ve sönüm (px/sn, px/sn²).
const KNOCKBACK_SPEED := 150.0
const KNOCKBACK_DECAY := 620.0
## Ruh dalgası avuçtan çıkar; çarpışma kutusu alçak hedefler için yerinde kalır.
const SOUL_HAND_Y := -40.0
var _death_fall_v: float = 0.0
var _trail_timer: float = 0.0
var _curse_jitter: float = 0.0
## Uyanış sırasındaki kısa esneme.
var _squash: Vector2 = Vector2.ONE
## Kapıya yürüme gibi senaryolu hareketlerde (girdi kilitliyken) yürüyüş animasyonu oynasın (ayak kaymasın).
var scripted_walk: bool = false:
	set(value):
		if value and not scripted_walk:
			_walk_x = global_position.x
		elif not value and scripted_walk:
			_reset_gait()
		scripted_walk = value
var _last_interact_target: Node = null
var _last_interact_ms: int = -10000
var _chosen_target: Node2D = null
var _last_safe_floor_pos: Vector2 = Vector2.ZERO
var _safe_floor_pos: Vector2 = Vector2.ZERO
var _queued_swipe_dir: float = 0.0
## Giriş yönü (çarpışma sonrası hız değil): taşlar omuz itişi için bunu okur.
var input_x: float = 0.0
## control_invert bölgesi: yatay eksen ters. Oda çıkışı/ölüm/yeniden doğuşta sıfırlanır.
var invert_x: bool = false
## v1.19.5 lanet ekonomisi: ölünce sıfırlanır, savaş/yetenek kullanımıyla artar.
const CURSE_PER_SWING := 1.5
const CURSE_PER_DASH := 3.0
const CURSE_PER_SHADOW_DASH := 4.0
var _push_node: Node2D = null
var _push_ms: int = -10000
## Yerinden oynamayan taşa dayanma: taş her fizik karesinde yeniden bildirir.
var _push_block_frame: int = -10
var _push_block_dir: float = 0.0
const PUSH_STICKY_MS := 1200
const PUSH_STICKY_RANGE := 64.0
const PUSH_SLOW := 0.6
## Beden sırtta: ağırlık hissi (~136.5 px/s, ~1.38 çevrim/s; 90 px boşluklar hâlâ atlanır).
const CARRY_SLOW := 0.78
## Sırtlanan beden (corpse.gd); null = elleri boş.
var _carried: Node2D = null
## Önkol kavrama katmanı (z_index=4, taşınan bedenin z=3 önünde).
const CARRY_ARM_FRAMES_PATH := "res://assets/characters/noroi_carry_arm.tres"
var _carry_arm: AnimatedSprite2D = null
## FA4-007: kısa eylem pozu (soul_cast / interact); yerde idle/run iken süre boyunca öncelikli.
var _action_anim: StringName = &""
var _action_t: float = 0.0
const SOUL_CAST_POSE_SEC := 0.33
const INTERACT_POSE_SEC := 0.3


func _ready() -> void:
	add_to_group("player")
	sprite.sprite_frames = load("res://assets/characters/noroi.tres")
	sprite.play("idle")
	sprite.offset = SPRITE_OFFSET
	_walk_mat = ShaderMaterial.new()
	_walk_mat.shader = WALK_FOOT_LOCK
	sprite.animation_changed.connect(func():
		sprite.flip_h = _facing < 0.0
		## Koşu/yürüyüş görsel telafileri başka klibe taşmaz (ölüm, hasar, saldırı dahil).
		if sprite.animation != &"run" and sprite.animation != &"carry_run":
			_clear_turn_ease()
		if sprite.animation != &"walk":
			sprite.material = null
	)
	if ResourceLoader.exists(CARRY_ARM_FRAMES_PATH):
		var arm_sf := load(CARRY_ARM_FRAMES_PATH) as SpriteFrames
		if arm_sf != null:
			reload_carry_arm_frames(arm_sf)
	attack_area.monitoring = false
	attack_area.position.y = -20.0
	interact_area.position.y = -18.0
	var interact_shape := interact_area.get_node("CollisionShape2D") as CollisionShape2D
	var reach := RectangleShape2D.new()
	reach.size = Vector2(64, 56)
	interact_shape.shape = reach
	attack_area.collision_mask = 4 | 8 | LAYER_BREAKABLE
	collision_mask = 1 | LAYER_CURSE_BARRIER
	MobileInputManager.jump_pressed.connect(_on_jump)
	MobileInputManager.jump_released.connect(_on_jump_released)
	MobileInputManager.skill_pressed.connect(_on_skill)
	MobileInputManager.attack_pressed.connect(_on_attack)
	MobileInputManager.dash_pressed.connect(_on_dash)
	MobileInputManager.interact_pressed.connect(_on_interact)
	_last_safe_floor_pos = global_position
	_safe_floor_pos = global_position
	call_deferred("_apply_initial_checkpoint_if_new_game")
	var vfx := get_tree().get_first_node_in_group("curse_vfx")
	if vfx and vfx.has_signal("stagger_pulse"):
		vfx.stagger_pulse.connect(_on_curse_stagger)
	call_deferred("_bind_curse_vfx")
	DeathManager.death_started.connect(_on_death_started)
	DeathManager.rebirth_completed.connect(_on_rebirth_completed)


func _apply_initial_checkpoint_if_new_game() -> void:
	if GameState.session_loaded_from_save:
		return
	GameState.set_checkpoint(global_position, &"awakening")


func _bind_curse_vfx() -> void:
	var vfx := get_tree().get_first_node_in_group("curse_vfx")
	if vfx and vfx.has_signal("stagger_pulse") and not vfx.stagger_pulse.is_connected(_on_curse_stagger):
		vfx.stagger_pulse.connect(_on_curse_stagger)


func _on_curse_stagger() -> void:
	## v1.19.5: lanet artık yürüyüşü bozmaz (takılma/yavaşlama yok), yalnız görsel uyarı.
	return


func _near_hazard() -> bool:
	for grp in [&"curse_cloud", &"blood_thorn"]:
		for n in get_tree().get_nodes_in_group(grp):
			## Gizli odaların tehlikeleri (odalar aynı koordinatta üst üste) sayılmaz.
			if n is Node2D and (n as Node2D).is_visible_in_tree() and (n as Node2D).global_position.distance_to(global_position) < 96.0:
				return true
	for n in get_tree().get_nodes_in_group(&"pit"):
		if n is Node2D and (n as Node2D).is_visible_in_tree() and _near_pit(n as Node2D):
			return true
	var keeper := get_tree().get_first_node_in_group("keeper")
	if keeper != null and "mode" in keeper and int(keeper.mode) in [keeper.Mode.COMBAT, keeper.Mode.INTERVENE]:
		return true
	return false


## Boşluğun (pit) merkezi değil gerçek genişliği: kenarlardan 96 px içinde (yatay), dikeyde 192 px içinde.
func _near_pit(pit: Node2D) -> bool:
	var half_w := 0.0
	for c in pit.get_children():
		var cs := c as CollisionShape2D
		if cs and cs.shape is RectangleShape2D:
			half_w = maxf(half_w, (cs.shape as RectangleShape2D).size.x * 0.5)
	return absf(pit.global_position.x - global_position.x) < half_w + 96.0 			and absf(pit.global_position.y - global_position.y) < 192.0


func _on_death_started(_reason: StringName) -> void:
	_input_locked = true
	MobileInputManager.clear_held_inputs()
	_death_fall_v = maxf(0.0, velocity.y)
	velocity = Vector2.ZERO
	_exit_shadow_dash()
	attack_area.monitoring = false


## Havada ölen beden boşlukta asılı kalmaz: altında zemin varsa düşer. Çukurda (zemin yok) yerinde kalır.
func _fall_while_dying(delta: float) -> void:
	if move_and_collide(Vector2(0, 160), true) == null:
		return
	_death_fall_v = minf(_death_fall_v + GRAVITY * delta, MAX_FALL)
	move_and_collide(Vector2(0, _death_fall_v * delta))


func _on_rebirth_completed() -> void:
	_input_locked = false
	MobileInputManager.clear_held_inputs()


## İtilen nesne (ceset/taş) bildirir: etkileşim hedefi kısa süre ona yapışık kalır, oyuncu yavaşlar.
func note_push(n: Node2D) -> void:
	_push_node = n
	_push_ms = Time.get_ticks_msec()


## Taş bu yöne gidemiyor (sınır/duvar): oyuncu içinden yürümez, yanında durur.
func note_push_blocked(dir: float) -> void:
	_push_block_dir = dir
	_push_block_frame = Engine.get_physics_frames()


## Bildirim bir kare yaşar: taş oyuncudan sonra işlenir, yön değişince ya da zıplayınca hemen düşer.
func _is_push_blocked(dir: float) -> bool:
	return dir != 0.0 and dir == _push_block_dir and Engine.get_physics_frames() - _push_block_frame <= 1


func is_pushing() -> bool:
	if _is_push_blocked(_push_block_dir):
		return false
	return Time.get_ticks_msec() - _push_ms < 150


func set_carrying(n: Node2D) -> void:
	_carried = n
	_sync_carry_arm()


func reload_carry_arm_frames(sf: SpriteFrames) -> void:
	if sf == null:
		if _carry_arm != null:
			_carry_arm.sprite_frames = null
			_carry_arm.visible = false
		return
	if _carry_arm == null:
		_carry_arm = AnimatedSprite2D.new()
		_carry_arm.name = "CarryArm"
		_carry_arm.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_carry_arm.centered = true
		_carry_arm.z_index = 4
		_carry_arm.visible = false
		add_child(_carry_arm)
	_carry_arm.sprite_frames = sf
	_sync_carry_arm()


func _resolve_carry_arm_anim(body_anim: StringName) -> StringName:
	match body_anim:
		## Dik gövdeli kareler: kol bedene yakın durur (koşu kolu öne eğik gövde için çizildi).
		&"carry_idle", &"hurt", &"soul_cast", &"walk", &"interact":
			return &"idle"
		&"carry_run":
			return &"run"
		&"carry_dash", &"dash":
			return &"dash"
		_:
			return &"air"


func _sync_carry_arm() -> void:
	if _carry_arm == null:
		return
	if not is_carrying() or _carry_arm.sprite_frames == null or DeathManager.is_dying or _held_pose != &"":
		_carry_arm.visible = false
		return
	var sf := _carry_arm.sprite_frames
	var arm_anim := _resolve_carry_arm_anim(sprite.animation)
	if not sf.has_animation(arm_anim):
		_carry_arm.visible = false
		return
	var fc := sf.get_frame_count(arm_anim)
	if fc <= 0:
		_carry_arm.visible = false
		return
	if _carry_arm.animation != arm_anim:
		_carry_arm.play(arm_anim)
	_carry_arm.pause()
	_carry_arm.flip_h = sprite.flip_h
	_carry_arm.offset = sprite.offset
	_carry_arm.scale = sprite.scale
	_carry_arm.position = sprite.position
	_carry_arm.frame = clampi(sprite.frame, 0, fc - 1)
	_carry_arm.visible = true


func is_carrying() -> bool:
	return _carried != null and is_instance_valid(_carried) and _carried.is_inside_tree()


## Kucaktaki beden Noroi'nin KENDİ hareketinden sonra eşitlenir; bir fizik karesi geriden gelmez.
func _sync_carried() -> void:
	if is_carrying() and _carried.has_method("sync_carried_pose"):
		_carried.sync_carried_pose()


func _physics_process(delta: float) -> void:
	input_x = 0.0
	if UiGate.current_layer() == UiGate.Layer.PAUSE_MENU:
		return
	if _state != &"dash" and not (collision_mask & LAYER_CURSE_BARRIER):
		_restore_barrier_if_clear()
	if EndingManager.current != EndingManager.Ending.NONE:
		velocity = Vector2.ZERO
		return
	_hurt_cooldown = maxf(0.0, _hurt_cooldown - delta)
	if not (_input_locked or UiGate.blocks_movement()):
		_sample_trail(delta)

	# Ölüm / modal: hareket yok; animasyon idle'da kalabilir (görsel devam).
	if _input_locked or UiGate.blocks_movement():
		_action_t = maxf(0.0, _action_t - delta)
		## Dünya donar. Doğuş noktası zeminin birkaç piksel üstündeyse yere oturt
		## (kontrol verilince düşüş karesi "koşuyor" gibi görünmesin).
		velocity = Vector2.ZERO
		if not is_on_floor():
			if DeathManager.is_dying:
				_fall_while_dying(delta)
			else:
				var col := move_and_collide(Vector2(0, 24), true)
				if col:
					global_position += col.get_travel()
		if _state == &"dash":
			_exit_shadow_dash(true)
		if _state == &"attack":
			_reset_attack()
		_pending_wave_t = -1.0
		_state = &"run" if scripted_walk else (&"idle" if _state == &"run" else _state)
		if not _input_locked or scripted_walk:
			_update_anim()
		_sync_carried()
		return
	if TestMode.noclip_step(self, delta): return

	_dash_cd = maxf(0.0, _dash_cd - delta)
	_skill_cd = maxf(0.0, _skill_cd - delta)
	_action_t = maxf(0.0, _action_t - delta)
	_tick_soul_release(delta)
	_tick_hurt_flash()
	# Yerdeki atılım, zıplama tamponundan daha uzun sürebilir.
	if _state != &"dash" or not is_on_floor():
		_jump_buffer = maxf(0.0, _jump_buffer - delta)
	_combo_timer = maxf(0.0, _combo_timer - delta)
	if _combo_timer <= 0.0:
		_combo = 0
	_push_hud_cooldowns()

	var on_floor := is_on_floor()
	if on_floor:
		_coyote = COYOTE_TIME
		if velocity.y > 0.0:
			velocity.y = 0.0
	else:
		_coyote = maxf(0.0, _coyote - delta)
		if _state != &"dash":
			var g := GRAVITY
			if _jump_held and absf(velocity.y) < APEX_SPEED:
				g *= APEX_GRAVITY_MULT
			velocity.y = minf(velocity.y + g * delta, MAX_FALL)

	if _stagger_timer > 0.0:
		if _state == &"attack":
			_reset_attack()
		_stagger_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, KNOCKBACK_DECAY * delta)
		move_and_slide()
		_sync_carried()
		_sync_carry_arm()
		return

	# Tamponlanmış zıplama: yere değdiği / coyote süresi içinde tetikle.
	if _jump_buffer > 0.0 and _coyote > 0.0 and _state != &"attack" and _state != &"dash":
		_do_jump()

	match _state:
		&"dash":
			_dash_timer -= delta
			velocity.x = _dash_dir * DASH_SPEED
			velocity.y = 0.0
			_trail_timer -= delta
			if _trail_timer <= 0.0:
				_trail_timer = 0.035
				_spawn_afterimage()
			if _dash_timer <= 0.0:
				_end_dash()
				_keep_run_pose(on_floor)
		&"attack":
			## Havadaki salınım atlayışın yatay hızını kesmez.
			if on_floor:
				velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
			_tick_attack(delta)
			_keep_run_pose(on_floor)
		&"idle", &"run":
			var move_dir := _wanted_dir()
			input_x = move_dir
			var blocked := on_floor and _is_push_blocked(move_dir)
			## Sol ve sağ aynı büyüklük: geri yürüme cezası ve yönlü hız çarpanı yok.
			var target := move_dir * SPEED * TestMode.speed_factor()
			if is_pushing() and move_dir == _facing:
				target *= PUSH_SLOW
			elif is_carrying():
				target *= CARRY_SLOW
			## Yerde ters yöne basınca önce sert fren: hız TURN_SPEED'e inene dek yüz kayma yönünde kalır.
			var reversing := on_floor and move_dir != 0.0 and absf(velocity.x) > TURN_SPEED \
					and move_dir != signf(velocity.x)
			var rate := ACCELERATION if move_dir != 0.0 else FRICTION
			if reversing:
				rate = FRICTION * TURN_BRAKE_MULT
			if not on_floor:
				rate *= 0.7
			velocity.x = move_toward(velocity.x, target, rate * delta)
			if reversing:
				face_direction(-move_dir)
				_state = &"run"
			elif blocked:
				## Taş gitmiyor: yerinde koşma, taşa dönük dur (input_x taşı dinletmeye devam eder).
				velocity.x = 0.0
				face_direction(move_dir)
				_state = &"idle"
			elif move_dir != 0.0:
				face_direction(move_dir)
				_state = &"run"
			elif on_floor and absf(velocity.x) > STOP_SPEED:
				## Yavaşlarken adım sürer; duruş pozuyla kayma olmaz.
				_state = &"run"
			else:
				if on_floor:
					velocity.x = 0.0
				_state = &"idle"
		_:
			_state = &"idle"

	var was_air := not on_floor
	var fall_speed := velocity.y
	move_and_slide()
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider and collider.has_method("apply_push"):
			var normal := col.get_normal()
			if absf(normal.x) > 0.5 and signf(-normal.x) == _facing:
				collider.apply_push(_facing)
	if is_on_floor() and not is_dashing() and global_position.y < 320.0:
		_last_safe_floor_pos = global_position
		_safe_floor_pos = global_position
	if was_air and is_on_floor() and fall_speed > 90.0:
		var k := clampf(fall_speed / 520.0, 0.0, 1.0)
		if fall_speed > 240.0:
			_camera_trauma(0.18)
		if fall_speed > 140.0:
			_spawn_dust(global_position + Vector2(0.0, -2.0), k)
		## İniş sesi: orta düşüşte de çalar, aynı inişte iki kez çalmaz.
		var now := Time.get_ticks_msec()
		if fall_speed > LAND_SFX_SPEED and now - _last_land_ms > 180:
			_last_land_ms = now
			_play_sfx(&"land")
		## Hareketliyken iniş: "land" yok, koşu temas karesinden (f0) devam (ayak kayması olmaz).
		## Duruyorken: "land" klibinin tamamı oynar.
		if absf(velocity.x) > LAND_RUN_SPEED:
			air_phase = &"ground"
			_phase_timer = 0.0
		else:
			air_phase = &"landing"
			_phase_timer = _clip_len(&"land", 0.25)
	_update_air_phase(delta)
	_update_anim()
	_sync_carried()
	attack_area.position = Vector2(28.0 * _facing, -20.0)
	interact_area.position.x = 20.0 * _facing
	## Boşluğa düşme emniyeti: çukur Area2D'si kaçırılsa bile sonsuz düşüş/softlock olmaz.
	if global_position.y > 420.0 and not DeathManager.is_dying:
		DeathManager.request_death(&"hazard")


# --- Zıplama -----------------------------------------------------------------

func _on_jump() -> void:
	if _input_locked or UiGate.blocks_movement():
		return
	_jump_buffer = JUMP_BUFFER
	_jump_held = true


func _on_jump_released() -> void:
	_jump_held = false
	if UiGate.current_layer() == UiGate.Layer.PAUSE_MENU:
		return
	if velocity.y < 0.0 and _state != &"dash":
		velocity.y *= JUMP_CUT


func _do_jump() -> void:
	_jump_buffer = 0.0
	_coyote = 0.0
	velocity.y = JUMP_VELOCITY
	air_phase = &"jump_start"
	_phase_timer = 0.08
	if _state == &"attack":
		return
	_play_sfx(&"jump")


func is_airborne() -> bool:
	return not is_on_floor()


func _update_air_phase(delta: float) -> void:
	_phase_timer = maxf(0.0, _phase_timer - delta)
	if is_on_floor():
		if air_phase != &"landing" or _phase_timer <= 0.0:
			air_phase = &"ground"
		return
	if air_phase == &"jump_start" and _phase_timer > 0.0:
		return
	if absf(velocity.y) < APEX_SPEED:
		air_phase = &"apex"
	elif velocity.y < 0.0:
		air_phase = &"rising"
	else:
		air_phase = &"falling"


# --- Dash / Gölge Atılması -----------------------------------------------------

func has_shadow_dash() -> bool:
	return bool(GameState.player_progress_knowledge.get("ability_shadow_dash", false))


func _restore_barrier_if_clear() -> void:
	var body_shape := $CollisionShape2D as CollisionShape2D
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = body_shape.shape
	query.transform = body_shape.global_transform
	query.collision_mask = LAYER_CURSE_BARRIER
	if get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
		collision_mask |= LAYER_CURSE_BARRIER


func _exit_shadow_dash(check_overlap: bool = false) -> void:
	if check_overlap and not (collision_mask & LAYER_CURSE_BARRIER):
		_restore_barrier_if_clear()
	else:
		collision_mask = 1 | LAYER_CURSE_BARRIER
	if _state == &"dash":
		_state = &"idle"


## Atılma/saldırı bittiği tick'te koşu sürüyorsa araya tek karelik duruş pozu girmesin.
func _keep_run_pose(on_floor: bool) -> void:
	if _state != &"idle" or not on_floor:
		return
	var move_dir := _wanted_dir()
	if move_dir != 0.0:
		if not _is_push_blocked(move_dir):
			_state = &"run"
	elif absf(velocity.x) > STOP_SPEED:
		_state = &"run"


func _end_dash() -> void:
	_dash_cd = DASH_COOLDOWN
	_exit_shadow_dash(true)
	velocity.x = _dash_dir * SPEED * 0.6


func is_shadow_dashing() -> bool:
	return _state == &"dash" and has_shadow_dash()


func _spawn_afterimage() -> void:
	var frames := sprite.sprite_frames
	if frames == null:
		return
	var tex := frames.get_frame_texture(sprite.animation, sprite.frame)
	if tex == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = tex
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.flip_h = sprite.flip_h
	ghost.offset = sprite.offset
	ghost.global_position = global_position
	ghost.z_index = z_index - 1
	ghost.modulate = Color(AFTERIMAGE_TINT, 0.55 if has_shadow_dash() else 0.45)
	get_parent().add_child(ghost)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.28)
	tw.tween_callback(ghost.queue_free)


# --- Kılıç: kombo, hitstop, kıvılcım -----------------------------------------------

func _resolve_attack_anim(combo_idx: int) -> StringName:
	var sf := sprite.sprite_frames if sprite else null
	if sf:
		if combo_idx == 1 and sf.has_animation(&"attack2"):
			return &"attack2"
		if combo_idx == 2 and sf.has_animation(&"attack3"):
			return &"attack3"
	return &"attack"


func _resolve_dash_anim() -> StringName:
	if is_carrying() and sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(&"carry_dash"):
		return &"carry_dash"
	return &"dash"


func _resolve_air_anim(base: StringName) -> StringName:
	if is_carrying() and sprite and sprite.sprite_frames:
		var sf := sprite.sprite_frames
		var carry_anim: StringName = base
		match base:
			&"jump":
				carry_anim = &"carry_jump"
			&"fall":
				carry_anim = &"carry_fall"
			&"land":
				carry_anim = &"carry_land"
		if carry_anim != base and sf.has_animation(carry_anim):
			return carry_anim
	return base


func _build_attack_timing(anim: StringName, combo_idx: int) -> void:
	_attack_frame_starts.clear()
	_attack_frame_ends.clear()
	var sf := sprite.sprite_frames if sprite else null
	var has_clip := sf != null and sf.has_animation(anim) and sf.get_frame_count(anim) > 0
	var fc := sf.get_frame_count(anim) if has_clip else ATTACK_FRAME_COUNT
	var fps := maxf(sf.get_animation_speed(anim), 1.0) if has_clip else ATTACK_FPS
	var t := 0.0
	for i in fc:
		var dur_units := sf.get_frame_duration(anim, i) if has_clip else 1.0
		_attack_frame_starts.append(t)
		t += maxf(dur_units, 0.0) / fps
		_attack_frame_ends.append(t)
	_attack_duration = maxf(t, 0.001)
	if anim == &"attack3" and fc >= 8:
		_attack_active_first = ATTACK3_ACTIVE_FIRST
		_attack_active_last = ATTACK3_ACTIVE_LAST
		_attack_cancel_frame = ATTACK3_CANCEL_FRAME
		_attack_rate = 1.0
	else:
		_attack_active_first = ATTACK_ACTIVE_FIRST
		_attack_active_last = ATTACK_ACTIVE_LAST
		_attack_cancel_frame = CANCEL_FRAME
		_attack_rate = 0.8 if combo_idx == 2 else 1.0


## Saldırı klibinin mantıksal karesi (kümülatif kare sürelerinden; görsel kare buna eşitlenir).
func _attack_frame() -> int:
	if _attack_frame_ends.is_empty():
		_build_attack_timing(_attack_anim, _combo)
	var eps := 0.0001 / ATTACK_FPS
	for i in _attack_frame_ends.size():
		if _attack_clip_t + eps < _attack_frame_ends[i]:
			return i
	return maxi(_attack_frame_ends.size() - 1, 0)


func is_attack_active() -> bool:
	if _state != &"attack":
		return false
	var f := _attack_frame()
	return f >= _attack_active_first and f <= _attack_active_last


## Her fizik adımı: aktif kare aralığındaysa vuruş sorgusu. Uzun/gecikmeli bir adım pencereyi
## tamamen atladıysa yine bir kez sorgulanır (vuruş kaybolmaz). f0'da asla vuruş yok.
func _tick_attack(delta: float) -> void:
	if _attack_frame_ends.is_empty():
		_build_attack_timing(_attack_anim, _combo)
	_attack_clip_t += delta * _attack_rate
	_attack_timer = maxf(0.0, _attack_duration - _attack_clip_t) / _attack_rate
	var f := _attack_frame()
	if sprite.animation == _attack_anim and sprite.frame != f:
		sprite.frame = f
	var active := f >= _attack_active_first and f <= _attack_active_last
	var window_start := _attack_frame_starts[_attack_active_first] if _attack_active_first < _attack_frame_starts.size() else _attack_duration
	if active or (not _attack_window_done and _attack_clip_t >= window_start):
		attack_area.monitoring = active
		_process_sword_hits()
		_attack_window_done = true
	else:
		attack_area.monitoring = false
	if _state != &"attack":
		return ## vuruş onayı (hitstop vb.) durumu değiştirdiyse
	if _attack_buffered and f >= _attack_cancel_frame:
		_start_swing()
		return
	if _attack_clip_t >= _attack_duration:
		if _attack_buffered:
			_start_swing()
		else:
			_reset_attack()


func _reset_attack() -> void:
	_attack_buffered = false
	_attack_clip_t = 0.0
	_attack_timer = 0.0
	_attack_window_done = false
	_attack_anim = &"attack"
	_attack_frame_starts.clear()
	_attack_frame_ends.clear()
	_attack_duration = ATTACK_TIME
	_attack_active_first = ATTACK_ACTIVE_FIRST
	_attack_active_last = ATTACK_ACTIVE_LAST
	_attack_cancel_frame = CANCEL_FRAME
	_attack_rate = 1.0
	attack_area.monitoring = false
	if _state == &"attack":
		_state = &"idle"


func _add_sword_target(targets: Array, n: Object) -> void:
	if n == null or not (n is Node) or targets.has(n):
		return
	targets.append(n)
	if n is Area2D and (n as Node).get_parent() and not targets.has((n as Node).get_parent()):
		targets.append((n as Node).get_parent())


## Doğrudan şekil sorgusu: Area2D monitoring bir fizik adımı gecikir; temas karesi ilk adımda kaçmasın.
func _sword_targets() -> Array:
	var targets: Array = []
	attack_area.position = Vector2(28.0 * _facing, -20.0)
	var cs := attack_area.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs and cs.shape and is_inside_tree():
		attack_area.force_update_transform()
		cs.force_update_transform()
		var reach := RectangleShape2D.new()
		reach.size = cs.shape.get_rect().size + Vector2(SWORD_BACK_REACH, 0.0)
		var q := PhysicsShapeQueryParameters2D.new()
		q.shape = reach
		q.transform = cs.global_transform.translated(Vector2(-SWORD_BACK_REACH * 0.5 * _facing, 0.0))
		q.collision_mask = attack_area.collision_mask
		q.collide_with_areas = true
		q.collide_with_bodies = true
		q.exclude = [get_rid()]
		for r in get_world_2d().direct_space_state.intersect_shape(q, 32):
			_add_sword_target(targets, r.get("collider"))
	if attack_area.monitoring:
		for body in attack_area.get_overlapping_bodies():
			_add_sword_target(targets, body)
		for area in attack_area.get_overlapping_areas():
			_add_sword_target(targets, area)
	return targets


func _process_sword_hits() -> void:
	if _state != &"attack":
		return
	var targets := _sword_targets()
	for t in targets:
		if t == self or _hit_this_swing.has(t):
			continue
		if t.is_in_group("keeper") and t.has_method("receive_player_strike"):
			_hit_this_swing.append(t)
			t.receive_player_strike()
			_on_hit_confirm(t, 0.35)
			attack_area.monitoring = false
			return
		if t.has_method("receive_sword_hit"):
			_hit_this_swing.append(t)
			t.receive_sword_hit(self, _facing, _combo)
			_on_hit_confirm(t, 0.22 + 0.08 * float(_combo))


func _hit_keeper_if_any() -> void:
	_process_sword_hits()


func _on_hit_confirm(target: Node, trauma: float) -> void:
	_camera_trauma(trauma)
	_play_sfx(&"sword_hit")
	MobileInputManager.vibrate(18)
	var at := global_position + Vector2(26.0 * _facing, -22.0)
	if target is Node2D:
		at = ((target as Node2D).global_position + at) * 0.5
	_spawn_sparks(at)
	_hitstop(HITSTOP)


func _hitstop(duration: float) -> void:
	await DeathManager.hold_time_scale(0.05, duration)


func _spawn_dust(at: Vector2, k: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.amount = 6 + int(6.0 * k)
	p.lifetime = 0.35
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 85.0
	p.initial_velocity_min = 18.0
	p.initial_velocity_max = 55.0
	p.gravity = Vector2(0, 90)
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = Color(0.62, 0.56, 0.58, 0.7)
	p.global_position = at
	p.z_index = 5
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.8).timeout.connect(p.queue_free)


func _spawn_sparks(at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.amount = 12
	p.lifetime = 0.28
	p.explosiveness = 1.0
	p.spread = 70.0
	p.direction = Vector2(_facing, -0.3)
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 150.0
	p.gravity = Vector2(0, 260)
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	p.color = Color(1.0, 0.82, 0.78, 1.0)
	p.global_position = at
	p.z_index = 6
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.6).timeout.connect(p.queue_free)
	## Taş/yaprak kırıntıları (ucuz, 5 parçacık).
	var c := CPUParticles2D.new()
	c.one_shot = true
	c.amount = 5
	c.lifetime = 0.45
	c.explosiveness = 1.0
	c.spread = 100.0
	c.direction = Vector2(_facing, -0.6)
	c.initial_velocity_min = 40.0
	c.initial_velocity_max = 110.0
	c.gravity = Vector2(0, 420)
	c.scale_amount_min = 1.5
	c.scale_amount_max = 2.5
	c.color = Color(0.45, 0.4, 0.42, 1.0)
	c.global_position = at
	c.z_index = 5
	get_parent().add_child(c)
	c.emitting = true
	get_tree().create_timer(0.8).timeout.connect(c.queue_free)


# --- Ruh Kesimi (Soul Slash) ---------------------------------------------------------

func has_soul_slash() -> bool:
	return bool(GameState.player_progress_knowledge.get("ability_soul_slash", false))


func _on_skill() -> void:
	if _input_locked or UiGate.blocks_combat() or _skill_cd > 0.0:
		return
	if not has_soul_slash():
		## Diyalog dünyayı dondurur: havadayken açılırsa Noroi boşlukta asılı kalır.
		if not is_on_floor():
			return
		DialogueManager.whisper("Noroi", "İçimde bir şey kıpırdıyor, ama henüz uyanmadı.")
		return
	_skill_cd = SKILL_COOLDOWN
	_start_action_pose(&"soul_cast", maxf(SOUL_CAST_POSE_SEC, _clip_len(&"soul_cast", SOUL_CAST_POSE_SEC)))
	_play_sfx(&"soul_slash")
	## Dalga salınım karesinde (f2 @12 fps ≈ 0.167 sn) çıkar.
	var fps := 12.0
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(&"soul_cast"):
		fps = maxf(sprite.sprite_frames.get_animation_speed(&"soul_cast"), 1.0)
	_pending_wave_t = float(SOUL_CAST_RELEASE_FRAME) / fps


func _tick_soul_release(delta: float) -> void:
	if _pending_wave_t < 0.0:
		return
	_pending_wave_t -= delta
	if _pending_wave_t > 0.0:
		return
	_pending_wave_t = -1.0
	_spawn_soul_wave()


func _spawn_soul_wave() -> void:
	if get_parent() == null:
		return
	_camera_trauma(0.15)
	var wave := Area2D.new()
	wave.set_script(load("res://scripts/player/soul_slash_wave.gd"))
	wave.global_position = global_position + Vector2(24.0 * _facing, -24.0)
	wave.set("direction", _facing)
	wave.set("visual_dy", SOUL_HAND_Y + 24.0)
	get_parent().add_child(wave)


## Basılı yön (−1/0/1): klavye ve dokunma aynı yoldan, ters eksen uygulanmış.
func _wanted_dir() -> float:
	var x := MobileInputManager.get_move_axis().x
	if invert_x:
		x = -x
	x = _apply_curse_drift(x, 0.0)
	return signf(x) if absf(x) > MOVE_DEADZONE else 0.0


func _apply_curse_drift(axis_x: float, _delta: float) -> float:
	## v1.19.5: lanet hareketi etkilemez.
	return clampf(axis_x, -1.0, 1.0)


# --- Yardımcılar -----------------------------------------------------------------

func _camera_trauma(amount: float) -> void:
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(amount)


func _play_sfx(id: StringName) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(id)


func _push_hud_cooldowns() -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("set_button_cooldown"):
		hud.set_button_cooldown(&"dash", _dash_cd / DASH_COOLDOWN)
		hud.set_button_cooldown(&"skill", _skill_cd / SKILL_COOLDOWN)


## Yürüyüş/koşu döngülerinde ayak yere değme kareleri (0 ve 4: bacaklar açık) → adım sesi görüntüyle senkron.
const WALK_CONTACT_FRAMES := [0, 4]
const RUN_CONTACT_FRAMES := [0, 4]
const CARRY_RUN_CONTACT_FRAMES := [0, 4]
const PUSH_CONTACT_FRAMES := [0, 4]


func _reset_gait() -> void:
	_gait_anim = &""
	_gait_distance = 0.0
	_gait_total = 0.0


func _clear_turn_ease() -> void:
	_turn_ticks = 0
	sprite.offset = SPRITE_OFFSET


## Koşu dönüşünün ilk TURN_EASE_TICKS adımında gövdeyi eski yöne doğru azalan tam piksellerle kaydırır.
func _step_turn_ease() -> void:
	if _turn_ticks <= 0:
		sprite.offset = SPRITE_OFFSET
		return
	var px := roundf(TURN_EASE_PX * float(_turn_ticks) / float(TURN_EASE_TICKS))
	sprite.offset = SPRITE_OFFSET - Vector2(_turn_dir * px, 0.0)
	_turn_ticks -= 1


## Yürüyüşte basan botu bütün destek evresi (4 kare) boyunca tek dünya pikselinde tutar.
func _update_walk_foot_lock(walking: bool, frame: int) -> void:
	if not walking:
		sprite.material = null
		return
	## Çapa evre başına bir kez yuvarlanır, kareler arası fark kaynak botun tam piksel adımıdır; her kareyi ayrı
	## yuvarlamak f5→f6'da botu 1 px kaydırıyordu. Gövde ekranın fiziksel pikseline oturur (2×'te 0,5 birim);
	## fark aynı adımla alınmazsa bot yarım piksel titrer.
	var facing := -1.0 if _gait_left else 1.0
	var px := 1.0 / maxf(sprite.get_viewport_transform().get_scale().x, 1.0)
	var into_support := _gait_distance - float(WALK_BOUNDARIES[4 if frame >= 4 else 0])
	var anchor := roundf(global_position.x + facing * (WALK_SUPPORT_MID - into_support)) + facing * float(WALK_SOLE_BACK[frame])
	_walk_mat.set_shader_parameter(&"px_step", px)
	_walk_mat.set_shader_parameter(&"foot_shift", facing * (anchor - roundf(global_position.x / px) * px))
	sprite.material = _walk_mat


func _select_free_gait() -> StringName:
	if scripted_walk:
		return &"walk"
	return &"run"


func _advance_gait(anim: StringName, boundaries: Array, contact_frames: Array, allow_footstep: bool) -> void:
	var dx := global_position.x - _walk_x if scripted_walk else get_position_delta().x
	_walk_x = global_position.x
	var left := (dx < 0.0 if not is_zero_approx(dx) else _facing < 0.0) if scripted_walk else (_facing < 0.0)
	var next_total: float = float(boundaries[-1])
	var same_dir := (left == _gait_left)
	var is_walk_run_swap := same_dir and _gait_total > 0.0 and (
		(_gait_anim == &"walk" and anim == &"run") or (_gait_anim == &"run" and anim == &"walk")
	)
	var previous := sprite.frame
	var restart := (not is_walk_run_swap) and (sprite.animation != anim or _gait_anim != anim or not same_dir)
	if is_walk_run_swap:
		_gait_distance = (_gait_distance / _gait_total) * next_total
		sprite.play(anim)
	elif restart:
		_gait_distance = 0.0
		sprite.play(anim)
	if not same_dir and _gait_total > 0.0 and _gait_anim == anim and (anim == &"run" or anim == &"carry_run"):
		_turn_ticks = TURN_EASE_TICKS
		_turn_dir = -1.0 if left else 1.0
	_gait_anim = anim
	_gait_total = next_total
	_gait_left = left
	## Animasyonu yalnız fizik adımında ilerlet. Yankı/afterimage için eşdeğer hızı sakla.
	sprite.pause()
	sprite.flip_h = left
	_gait_distance = fposmod(_gait_distance + absf(dx), next_total)
	var frame := clampi(boundaries.bsearch(_gait_distance, false) - 1, 0, boundaries.size() - 2)
	var span: float = float(boundaries[frame + 1]) - float(boundaries[frame])
	sprite.set_frame_and_progress(frame, (_gait_distance - float(boundaries[frame])) / maxf(span, 0.001))
	_step_turn_ease()
	_update_walk_foot_lock(anim == &"walk", frame)
	var dt := maxf(get_physics_process_delta_time(), 0.0001)
	var speed := absf(dx) / dt
	var anim_fps := 10.0
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim):
		anim_fps = maxf(sprite.sprite_frames.get_animation_speed(anim), 1.0)
	sprite.speed_scale = speed / maxf(span * anim_fps, 0.001)
	if allow_footstep and (restart or previous != frame) and frame in contact_frames and speed > 40.0 \
			and is_on_floor() and not scripted_walk and not UiGate.blocks_movement() \
			and not DeathManager.is_dying and Time.get_ticks_msec() - _last_land_ms > 100:
		var am := get_node_or_null("/root/AudioManager")
		if am and am.has_method("footstep_from_anim"):
			am.footstep_from_anim()


func _start_action_pose(anim: StringName, sec: float) -> void:
	_action_anim = anim
	_action_t = sec
	if sprite.animation == anim:
		sprite.speed_scale = 1.0
		sprite.play(anim)
		sprite.set_frame_and_progress(0, 0.0)


## Yerde idle/run iken bağlama göre poz: eylem (soul_cast/interact) > taşıma > itme > walk/run.
func _ground_pose(base: StringName) -> StringName:
	if _has_action_pose():
		return _action_anim
	if is_carrying():
		return &"carry_run" if base == &"run" else &"carry_idle"
	if base == &"run" and is_pushing():
		return &"push"
	if base == &"run":
		return _select_free_gait()
	return base


## Klip süresi (sn): kare süreleri toplamı / fps.
func _clip_len(anim: StringName, fallback: float = 0.25) -> float:
	var sf := sprite.sprite_frames
	if sf == null or not sf.has_animation(anim):
		return fallback
	var fps := sf.get_animation_speed(anim)
	if fps <= 0.0:
		return fallback
	var units := 0.0
	for i in sf.get_frame_count(anim):
		units += sf.get_frame_duration(anim, i)
	return units / fps


func _has_action_pose() -> bool:
	return _action_t > 0.0 and _action_anim != &"" and sprite.sprite_frames != null \
		and sprite.sprite_frames.has_animation(_action_anim)


## Sinematik poz tutma (ör. final: diz çökme = land f1). release_held_pose() ile bırakılır.
var _held_pose: StringName = &""
var _held_frame: int = 0


func hold_pose(anim: StringName, frame: int) -> void:
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(anim):
		return
	_held_pose = anim
	_held_frame = clampi(frame, 0, sprite.sprite_frames.get_frame_count(anim) - 1)
	_apply_held_pose()


func release_held_pose() -> void:
	if _held_pose == &"":
		return
	_held_pose = &""
	sprite.speed_scale = 1.0
	sprite.play(sprite.animation)


func is_holding_pose() -> bool:
	return _held_pose != &""


func _apply_held_pose() -> void:
	if sprite.animation != _held_pose:
		sprite.play(_held_pose)
	sprite.pause()
	sprite.speed_scale = 1.0
	if sprite.frame != _held_frame:
		sprite.frame = _held_frame


func _update_anim() -> void:
	if _held_pose != &"":
		_apply_held_pose()
		_sync_carry_arm()
		return
	var want := _state
	if want == &"attack":
		want = _attack_anim
	elif want == &"dash":
		want = _resolve_dash_anim()
	elif want == &"idle" or want == &"run":
		if scripted_walk:
			want = _select_free_gait()
		elif not UiGate.blocks_movement() and not is_on_floor():
			## Havada eylem pozu (soul_cast / interact) jump/fall'u ezer.
			want = _action_anim if _has_action_pose() else _resolve_air_anim(&"jump" if velocity.y < 0.0 else &"fall")
		elif air_phase == &"landing" and absf(velocity.x) <= LAND_RUN_SPEED and not _has_action_pose() \
				and not UiGate.blocks_movement():
			want = _resolve_air_anim(&"land")
		elif not UiGate.blocks_movement():
			want = _ground_pose(want)
			## Duvara dayanınca yerinde koşma/yürüme.
			if is_on_wall() and absf(get_real_velocity().x) < 8.0:
				want = {&"walk": &"idle", &"run": &"idle", &"carry_run": &"carry_idle"}.get(want, want)
	var push_is_gait := (want == &"push" and sprite.sprite_frames != null
		and sprite.sprite_frames.has_animation(&"push")
		and sprite.sprite_frames.get_frame_count(&"push") >= 8)
	if want == &"walk" or want == &"run" or want == &"carry_run" or push_is_gait:
		var boundaries: Array = RUN_BOUNDARIES
		var contacts: Array = RUN_CONTACT_FRAMES
		if want == &"walk":
			boundaries = WALK_BOUNDARIES
			contacts = WALK_CONTACT_FRAMES
		elif want == &"carry_run":
			boundaries = CARRY_RUN_BOUNDARIES
			contacts = CARRY_RUN_CONTACT_FRAMES
		elif want == &"push":
			boundaries = PUSH_BOUNDARIES
			contacts = PUSH_CONTACT_FRAMES
		_advance_gait(want, boundaries, contacts, not scripted_walk)
	else:
		_reset_gait()
		_clear_turn_ease()
		if sprite.animation != want:
			sprite.play(want)
			if _state == &"attack" and want == _attack_anim:
				sprite.set_frame_and_progress(_attack_frame(), 0.0)
				sprite.pause()
		if STRIDE_PX.has(want):
			## Ayak kayması yok: oynatma hızı gerçek yatay hıza bağlı (adım px × fps).
			var fps := sprite.sprite_frames.get_animation_speed(want) if sprite.sprite_frames else 14.0
			var stride: float = STRIDE_PX[want]
			sprite.speed_scale = clampf(absf(velocity.x) / maxf(stride * fps, 1.0), 0.25, 1.6)
		elif _state == &"attack" and want == _attack_anim:
			sprite.speed_scale = _attack_rate
		else:
			sprite.speed_scale = 1.0
	_squash = _squash.lerp(Vector2.ONE, clampf(get_physics_process_delta_time() * 11.0, 0.0, 1.0))
	sprite.scale = _squash
	_sync_carry_arm()


func _on_attack() -> void:
	if _input_locked or UiGate.blocks_combat():
		return
	## Kucağında beden varken kılıç çekilmez.
	if is_carrying():
		return
	if _state == &"dash":
		return
	if _state == &"attack":
		## Kombo tamponu: salınım kesilmez; sonraki vuruş CANCEL_FRAME'de (toparlanma) başlar.
		_attack_buffered = true
		return
	_start_swing()


## Gerçekten başlayan her salınım: lanet bir kez, vuruş listesi sıfır, hitbox KAPALI (f0 temas değil).
func _start_swing() -> void:
	_combo = (_combo + 1) % 3 if _combo_timer > 0.0 else 0
	_attack_anim = _resolve_attack_anim(_combo)
	_build_attack_timing(_attack_anim, _combo)
	_combo_timer = COMBO_WINDOW + (_attack_duration / _attack_rate)
	_state = &"attack"
	_attack_clip_t = 0.0
	_attack_timer = _attack_duration / _attack_rate
	_attack_window_done = false
	_attack_buffered = false
	_hit_this_swing.clear()
	attack_area.monitoring = false
	## Fren sırasında yüz hâlâ kayma yönündedir; salınım basılan yöne başlar ve bitene dek dönmez.
	var aim := _wanted_dir()
	if aim != 0.0:
		face_direction(aim)
	if is_on_floor():
		velocity.x = _facing * (40.0 + 25.0 * float(_combo))
	sprite.speed_scale = _attack_rate
	sprite.play(_attack_anim)
	sprite.set_frame_and_progress(0, 0.0)
	sprite.pause() ## kare _tick_attack ile mantıksal saate kilitli
	_play_sfx(&"sword_swing")
	## v1.19.5: savaş laneti besler (salınım başına bir kez).
	CurseManager.add_curse(CURSE_PER_SWING)


func set_swipe_dash_dir(screen_dir: float) -> void:
	_queued_swipe_dir = signf(screen_dir)


func _on_dash() -> void:
	if _input_locked or UiGate.blocks_combat():
		_queued_swipe_dir = 0.0
		return
	if _state == &"dash" or _state == &"attack" or _dash_cd > 0.0:
		_queued_swipe_dir = 0.0
		return
	_state = &"dash"
	_dash_timer = DASH_TIME
	_trail_timer = 0.0
	if has_shadow_dash():
		collision_mask = 1 ## lanet bariyerlerinin içinden geç
	_play_sfx(&"dash")
	## v1.19.5: yetenek kullanımı laneti besler.
	CurseManager.add_curse(CURSE_PER_SHADOW_DASH if has_shadow_dash() else CURSE_PER_DASH)
	if _queued_swipe_dir != 0.0:
		_dash_dir = -_queued_swipe_dir if invert_x else _queued_swipe_dir
		_queued_swipe_dir = 0.0
	else:
		_dash_dir = _wanted_dir()
	if _dash_dir == 0.0:
		_dash_dir = _facing
	face_direction(_dash_dir)
	sprite.speed_scale = 1.0
	sprite.play(_resolve_dash_anim())
	_sync_carried() ## girdi karesi: beden ilk fizik adımını beklemeden yeni yöne geçer
	_sync_carry_arm()


func _on_interact() -> void:
	if _input_locked:
		## Ölüm sahnesinde yalnız diyalog ilerletilebilir (yas satırları kilitlenmesin).
		if DeathManager.is_dying and DialogueManager.is_open:
			DialogueManager.advance()
		return
	if UiGate.current_layer() == UiGate.Layer.JOURNAL:
		return
	if UiGate.current_layer() == UiGate.Layer.ENDING:
		return
	## Mühürler arası geçiş açıkken E, yakındaki başka etkileşimi tetiklemesin.
	if get_tree().get_first_node_in_group("seal_travel_modal") != null:
		return
	if DialogueManager.is_open:
		DialogueManager.advance()
		return
	var journal := get_tree().get_first_node_in_group("journal_ui")
	if journal and journal.visible:
		return
	## Beden sırttayken Etkileş önce onu bırakır (kapı/mühür için önce bedeni indir).
	if is_carrying():
		_carried.on_interact(self)
		return
	var target := get_interaction_target()
	if target:
		## Tekrar tetiklenme koruması: aynı hedefe kısa süre içinde ikinci kez basılmaz.
		## Varsayılan 250 ms; hedef get_interact_cooldown_ms() verirse onu kullanır (DialPuzzle: 100 ms).
		var now := Time.get_ticks_msec()
		var cd_ms := 250
		if target.has_method("get_interact_cooldown_ms"):
			cd_ms = int(target.get_interact_cooldown_ms())
		if target == _last_interact_target and now - _last_interact_ms < cd_ms:
			return
		_last_interact_target = target
		_last_interact_ms = now
		if not target.is_in_group("echo_altar"):
			get_tree().call_group("echo_altar", "notify_player_interact")
		if not target.has_method("apply_push") and not target.has_method("step_push"):
			_start_action_pose(&"interact", INTERACT_POSE_SEC)
		if target.has_method("on_interact"):
			target.on_interact(self)
		elif target.has_method("apply_push"):
			target.apply_push(_facing)


func get_interaction_target() -> Node2D:
	## Beden sırttayken tek hedef odur (etiket "Bırak").
	if is_carrying():
		return _carried
	var candidates := get_interaction_candidates()
	if candidates.is_empty():
		return null
	## Kapı önündeyken yapışık itiş kapıyı engellemesin: 44px içinde kapı varsa itiş önceliğini baypas et.
	var has_nearby_door := false
	for c in candidates:
		if c.is_in_group("room_door") and absf(c.global_position.x - global_position.x) <= 44.0:
			has_nearby_door = true
			break
	## Oyuncu seçiciden bir hedef seçtiyse ve hâlâ menzildeyse o kazanır.
	if is_instance_valid(_chosen_target) and candidates.has(_chosen_target):
		return _chosen_target
	_chosen_target = null
	## Yapışık itiş hedefi: son 1.2 sn içinde itilen ceset/taş hâlâ önümüzdeyse ona öncelik.
	if not has_nearby_door and is_instance_valid(_push_node) and Time.get_ticks_msec() - _push_ms < PUSH_STICKY_MS 			and _push_node.is_visible_in_tree() and _push_node.has_method("on_interact"):
		var pdx := _push_node.global_position.x - global_position.x
		if absf(pdx) <= PUSH_STICKY_RANGE and absf(_push_node.global_position.y - global_position.y) <= 48.0 				and (pdx * _facing > -4.0):
			return _push_node
	return candidates[0]


## Shilda savaşında (COMBAT/INTERVENE) isteğe bağlı kayıtlar hedef olmaz. İpucu, E ve dokunma bu kuralı paylaşır.
func is_interaction_suppressed(target: Node) -> bool:
	var keeper := get_tree().get_first_node_in_group("keeper")
	if keeper == null or keeper.mode not in [keeper.Mode.COMBAT, keeper.Mode.INTERVENE]:
		return false
	return InteractGlowLib.is_combat_suppressed_target(target)


## Menzildeki etkileşilebilir nesneler, yön ağırlıklı mesafeye göre sıralı (en iyi ilk).
## HUD seçicisi (üst üste binen nesneler) bu listeyi gösterir.
func get_interaction_candidates() -> Array[Node2D]:
	var candidates: Array[Node2D] = []
	if is_carrying():
		return candidates
	# Disabled rooms retain Area2D overlaps for a physics frame. Never interact with them.
	var overlaps: Array = interact_area.get_overlapping_bodies()
	overlaps.append_array(interact_area.get_overlapping_areas())
	for collider in overlaps:
		var target: Node = collider
		if not target.has_method("on_interact") and not target.has_method("apply_push"):
			target = target.get_parent()
		if not (target is Node2D) or not target.can_process():
			continue
		if not target.is_visible_in_tree():
			continue
		if not target.has_method("on_interact") and not target.has_method("apply_push"):
			continue
		## Ortak kural: nesne o an etkileşime kapalıysa (ör. Shilda öfkeli) hedef olmaz.
		if target.has_method("can_interact") and not target.can_interact():
			continue
		if is_interaction_suppressed(target):
			continue
		if not candidates.has(target):
			candidates.append(target)
	## Yön ağırlıklı: arkadaki adayın mesafesi cezalı (yüz yönündekiler öne çıkar).
	var me := global_position
	var fac := _facing
	candidates.sort_custom(func(a: Node2D, b: Node2D): return _interact_score(a, me, fac) < _interact_score(b, me, fac))
	return candidates


## Nesne etkileşim menzilinde mi (parıltı "yakın" vurgusu için). Aday listesi kare başına bir kez hesaplanır.
var _range_cache: Array[Node2D] = []
var _range_frame: int = -1


func is_in_interact_range(n: Node) -> bool:
	var f := Engine.get_process_frames()
	if f != _range_frame:
		_range_frame = f
		_range_cache = get_interaction_candidates()
	return _range_cache.has(n)


## Seçici: hedefi işaretle (nesneye dokunuş / seçici bunu kullanır). null = otomatik seçime dön.
func choose_interaction(target: Node2D) -> void:
	_chosen_target = target


## Seçici: sıradaki adaya geç (klavyede Tab).
func cycle_interaction() -> void:
	var list := get_interaction_candidates()
	if list.size() < 2:
		return
	var cur := get_interaction_target()
	var i := list.find(cur)
	_chosen_target = list[(i + 1) % list.size()]


## Seçiciye dokunuş: o hedefi seç ve hemen kullan.
func interact_with(target: Node2D) -> void:
	_chosen_target = target
	_on_interact()


static func _interact_score(n: Node2D, from: Vector2, facing: float) -> float:
	var d := from.distance_to(n.global_position)
	var dx := n.global_position.x - from.x
	if dx * facing < -6.0:
		d += 28.0
	## Kapı yalnız önündeyken hafif öncelik alır. Arkadaki yan kapı, ayakucundaki
	## nesneyi (saat, taş, sayaç) yutmasın. Yapışık itiş ayrıca 44px kapıda baypas edilir.
	elif n.is_in_group("room_door") and absf(dx) <= 44.0:
		d -= 16.0
	return d


func is_dashing() -> bool:
	return _state == &"dash"


func receive_hazard_hit(from_x: float) -> bool:
	if TestMode.is_invulnerable(): return false
	if _hurt_cooldown > 0.0 or is_dashing() or _input_locked or UiGate.pauses_world_threats():
		return false
	_camera_trauma(0.4)
	_play_sfx(&"hurt")
	_hurt_cooldown = 2.0
	# A mistake costs a heart and clearly pushes away; one contact cannot consume all hearts.
	velocity.x = -KNOCKBACK_SPEED if global_position.x < from_x else KNOCKBACK_SPEED
	_stagger_timer = 0.25
	## Sendeleme salınımı iptal eder: hitbox hemen kapanır, tampon silinir.
	_reset_attack()
	_pending_wave_t = -1.0
	GameState.damage(1)
	if not DeathManager.is_dying:
		sprite.speed_scale = 1.0
		sprite.play("hurt")
		sprite.set_frame_and_progress(0, 0.0)
		## i-frame (2.0 sn) görünür kalır: opak palet yanıp sönmesi (alfa ile kaybolma yok).
		_hurt_flash = true
		_tick_hurt_flash()
	return true


func _tick_hurt_flash() -> void:
	if not _hurt_flash:
		return
	if _hurt_cooldown <= 0.0 or DeathManager.is_dying:
		_hurt_flash = false
		sprite.modulate = Color.WHITE
		return
	var on := int(floorf(_hurt_cooldown * 12.0)) % 2 == 0
	sprite.modulate = HURT_FLASH_TINT if on else Color.WHITE


func get_facing() -> float:
	return _facing


func face_direction(direction: float) -> void:
	_facing = signf(direction)
	sprite.flip_h = _facing < 0.0
	_sync_carry_arm()


func play_death() -> void:
	_exit_shadow_dash()
	velocity = Vector2.ZERO
	_input_locked = true
	if sprite.sprite_frames and sprite.sprite_frames.has_animation("death"):
		sprite.speed_scale = 1.0
		sprite.play("death")


## Yatakta uyanış: ruh renginden bedene döner, kısa esneme.
func play_wake(duration: float = 0.6) -> void:
	visible = true
	sprite.modulate = Color(0.85, 0.78, 1.0, 0.0)
	_squash = Vector2(1.22, 0.78)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color.WHITE, maxf(duration, 0.01))


func _sample_trail(delta: float) -> void:
	_trail_t -= delta
	if _trail_t > 0.0:
		return
	_trail_t = TRAIL_STEP
	## [x, y, anim, flip_h, frame, speed_scale]: yankı tekrarı aynı kareden ve aynı hızla oynar.
	_trail.append([roundf(global_position.x), roundf(global_position.y), String(sprite.animation), sprite.flip_h,
		sprite.frame, snappedf(sprite.speed_scale, 0.01)])
	if _trail.size() > TRAIL_MAX:
		_trail.pop_front()


func get_trail() -> Array:
	return _trail.duplicate(true)


func respawn_at(pos: Vector2) -> void:
	invert_x = false
	_exit_shadow_dash()
	note_safe_floor(pos)
	_trail.clear()
	_hurt_cooldown = 3.0
	_dash_timer = 0.0
	_attack_timer = 0.0
	_stagger_timer = 0.0
	_jump_buffer = 0.0
	_jump_held = false
	air_phase = &"ground"
	_combo = 0
	_reset_attack()
	_pending_wave_t = -1.0
	_hurt_flash = false
	_held_pose = &""
	_reset_gait()
	_gait_left = false
	attack_area.monitoring = false
	MobileInputManager.clear_held_inputs()
	sprite.modulate = Color.WHITE
	global_position = pos
	force_update_transform()
	PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, global_transform)
	velocity = Vector2.ZERO
	_state = &"idle"
	modulate = Color.WHITE
	visible = true
	sprite.play("idle")
	_sync_carried()
	# Kilit rebirth_completed ile kalkar; erken açılma olmasın.


func note_safe_floor(p: Vector2) -> void:
	_last_safe_floor_pos = p
	_safe_floor_pos = p


func get_last_safe_floor_pos() -> Vector2:
	if _safe_floor_pos != Vector2.ZERO:
		return _safe_floor_pos
	if _last_safe_floor_pos != Vector2.ZERO:
		return _last_safe_floor_pos
	return global_position
