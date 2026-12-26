class_name FinalSequence
extends RefCounted
## BÖLÜM I SONU — tek final (spec §8, §31, §32): Ruh Kesimi ile ana mühür kırılır, Shilda insan formuna
## döner, X belirir, ekranlar BOYUT 01-04'ü gösterir, X çekirdek parçasını alır ve geçide girer.
## Sonra THE ROOM REMEMBERS / BÖLÜM I SONU, jenerik, game_completed, commit_save(&"final"), başlık.
##
## YER TUTUCU görseller (sprite yok): Shilda insan formu = soluk/doygunsuz ton + parıltı geçişi,
## X = FinalXActor siluet (uzun, koyu, soğuk beyaz ışık).
## Satırlar normal diyalogla ilerler. Bekleme/efekt anları, final daha önce tam izlendiyse
## (settings'te final_seen) ui_cancel ile hızlandırılabilir; ilk izleme atlanamaz.

const DOMAIN_SCREENS := [
	preload("res://assets/trr_refresh/screens/domain_01.png"),
	preload("res://assets/trr_refresh/screens/domain_02.png"),
	preload("res://assets/trr_refresh/screens/domain_03.png"),
	preload("res://assets/trr_refresh/screens/domain_04.png"),
]
const SEAL_CHAINS_PATH := "res://assets/props/seal_chains_break_sheet.png"
const CRYSTAL_SHARDS_PATH := "res://assets/props/crystal_shards.png"
const SEAL_BREAK_FLASH_SEC := 0.04
const SEAL_BREAK_SHADOW_SEC := 0.02

## Son çalıştırmanın kaydı (denetim için): bayrak sırası ve görülen aşamalar.
static var last_run: Dictionary = {}
static var is_running: bool = false
## M-P0-04: çalıştırma nesli. abort_active() ve her yeni play() artırır; eski coroutine bir sonraki
## await dönüşünde nesil farkını görüp temiz çıkar (freed sahneye add_child yok, RID/ObjectDB sızıntısı yok).
static var _run_gen: int = 0
## En son play() başlatan neslin kimliği: eski bir koşunun temizliği yenisinin kilitlerini bırakmasın.
static var _owner_gen: int = 0
## Final _say() içinde diyalog bitişini bekliyor mu (iptalde bekleyen coroutine'i çözmek için).
static var _saying: bool = false

var fast: bool = false
var _tree: SceneTree
var _scene: Node
var _player: Node2D
var _listener: SkipListener
var _keeper: Node2D
var _crystal: Node2D
var _x: Node2D
var _bonds: Node2D
var _overlay: CanvasLayer
var _final_marked: bool = false
var _retry_box: Control
## Bekleyen final kaydı tekrar denemesi: RefCounted örnek düğme bağlantısı sırasında canlı kalsın.
static var _pending_retry: RefCounted
var _flash: ColorRect
var _flash_tw: Tween
var _fade: ColorRect
var _skip_waits: bool = false
var _was_seen: bool = false
var _skip_pressed: bool = false ## ui_cancel olayı geldi (olay tabanlı; kare kaçırmaz)
var _gen: int = 0
var _abort_done: bool = false
## Sahneye eklenen final düğümleri: iptalde (sahne hâlâ canlıysa) temizlenir.
var _spawned: Array[Node] = []
var _exit_light: Node2D
var _walk_tw: Tween
var _escape_tw: Tween


## Çalışan finali iptal eder (EndingManager.reset_for_smoke, sahne kapanışı). Çalışan yoksa zararsız.
static func abort_active() -> void:
	_run_gen += 1
	var was_running := is_running
	is_running = false
	if was_running and _saying:
		_saying = false
		## _say() içindeki await DialogueManager.dialogue_finished asılı kalmasın.
		DialogueManager.clear()


func _aborted() -> bool:
	return _gen != _run_gen or _scene == null or not is_instance_valid(_scene) or not _scene.is_inside_tree()


## İptal edildiyse temizler ve true döner: çağıran hemen return etmeli.
func _stop() -> bool:
	if not _aborted():
		return false
	_abort_cleanup()
	return true


func _abort_cleanup() -> void:
	if _abort_done:
		return
	_abort_done = true
	_disconnect_scene()
	if _walk_tw != null and _walk_tw.is_valid():
		_walk_tw.kill()
	_walk_tw = null
	if _escape_tw != null and _escape_tw.is_valid():
		_escape_tw.kill()
	_escape_tw = null
	if _flash_tw != null and _flash_tw.is_valid():
		_flash_tw.kill()
	_flash_tw = null
	var am := _tree.root.get_node_or_null("AudioManager") if _tree != null else null
	if am != null and am.has_method("set_cinematic_duck"):
		am.set_cinematic_duck(false)
	var cam := _tree.get_first_node_in_group("follow_camera") if _tree != null else null
	if cam != null and cam.has_method("reset_zoom"):
		cam.reset_zoom()
	if cam != null and cam.has_method("clear_focus"):
		cam.clear_focus()
	for n in _spawned:
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			n.queue_free()
	_spawned.clear()
	_x = null
	_bonds = null
	_exit_light = null
	if _player != null and is_instance_valid(_player):
		_player.modulate.a = 1.0
		if _player.has_method("release_held_pose"):
			_player.release_held_pose()
	if _keeper != null and is_instance_valid(_keeper):
		_keeper.modulate.a = 1.0
	if not last_run.is_empty():
		last_run["aborted"] = true
	if _owner_gen == _gen:
		is_running = false
		_saying = false
		UiGate.set_cutscene(false)


func _on_scene_tree_exiting() -> void:
	if _gen == _run_gen:
		abort_active()


func _disconnect_scene() -> void:
	if _scene != null and is_instance_valid(_scene) and _scene.tree_exiting.is_connected(_on_scene_tree_exiting):
		_scene.tree_exiting.disconnect(_on_scene_tree_exiting)


## Final düğümünü sahneye ekler ve iptal temizliği için kaydeder.
func _spawn(n: Node) -> void:
	_scene.add_child(n)
	_spawned.append(n)


static func _settings_path() -> String:
	return "user://qa/settings.cfg" if OS.get_environment("TORIMON_TEST") == "1" else "user://settings.cfg"


static func final_seen() -> bool:
	var cfg := ConfigFile.new()
	return cfg.load(_settings_path()) == OK and bool(cfg.get_value("progress", "final_seen", false))


static func mark_final_seen() -> void:
	if TestMode.active: return
	var path := _settings_path()
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value("progress", "final_seen", true)
	cfg.save(path)


func play(tree: SceneTree, fast_mode: bool = false) -> void:
	_run_gen += 1 ## önceki (yarım) koşu varsa iptal
	_gen = _run_gen
	_owner_gen = _gen
	_tree = tree
	_scene = tree.current_scene
	if _scene == null or not _scene.is_inside_tree():
		return
	is_running = true
	fast = fast_mode
	_was_seen = final_seen()
	last_run = {"flag_order": [], "stages": [], "end_label": false, "part_label": false, "credits": false,
		"title_requested": false, "x_seen": false, "human": false, "domains": 0,
		"escaped_gate": false,
		"variant": String(EndingManager.final_variant()),
		"explicit_choice": EndingManager.explicit_final_choice() != null}
	var together: bool = last_run["variant"] == "together"
	_scene.tree_exiting.connect(_on_scene_tree_exiting)
	_player = tree.get_first_node_in_group("player") as Node2D
	_keeper = tree.get_first_node_in_group("keeper") as Node2D
	_crystal = tree.get_first_node_in_group("core_crystal") as Node2D
	UiGate.set_cutscene(true)
	DialogueManager.clear()
	MobileInputManager.clear_held_inputs()
	_build_overlay()
	_stage(&"setup")
	_place_actors()
	await _wait(0.6)
	if _stop(): return
	await _seal_break()
	if _stop(): return
	await _shilda_human()
	if _stop(): return
	await _say([
		["Shilda", "Ellerim…"],
		["Noroi", "Shilda?"],
		["Shilda", "Bağ koptu… ellerim ısınıyor, kalbim atıyor."],
		["Shilda", "Yeniden insanım, Noroi. Altmış sekiz yıl sonra… bitti."],
		## M-P0-07: "Tek başıma" seçildiyse Noroi Shilda'yı yanına çağırmaz.
		["Noroi", "Gidelim." if together else "Kapı açıldı."],
		["Shilda", "Kapının ardında gün ışığı var. Gerçekten açıldı."],
	])
	if _stop(): return
	await _souls_verdict()
	if _stop(): return
	await _exit_door_opens()
	if _stop(): return
	await _wait(0.8)
	if _stop(): return
	await _say([[DialogueManager.UNKNOWN_VOICE, "Demek sonunda başardınız."]])
	if _stop(): return
	await _say([["Shilda", "Bu ses…"]])
	if _stop(): return
	await _x_enters()
	if _stop(): return
	await _say([
		["Shilda", "Kurucu…?"],
		["X", "Merhaba, Shilda."],
		["Shilda", "Yaşıyorsunuz…"],
		["X", "Elbette."],
		["Shilda", "Altmış sekiz yıl içeride kaldım. Gelen herkes öldü."],
		["X", "Biliyorum."],
		["Shilda", "Ne?"],
		["X", "Her şeyi kaydettim."],
		["Noroi", "Bizi burada bıraktın."],
		["X", "Bırakmadım, izledim. Kayıt böyle daha temiz."],
		["Shilda", "Kasten mi kapattınız kapıyı? Bizi çıkarmaya hiç niyetiniz olmadı mı?"],
		["X", "Olmadı, Shilda."],
	])
	if _stop(): return
	await _wait(0.8)
	if _stop(): return
	await _say([
		["X", "Bu bir deneydi."],
		["X", "Protokol gereği çıkışları kapattık."],
		["Shilda", "İçeride ölen bunca insan…"],
		["X", "Kayıplar öngörülen sınırlar içindeydi."],
		["X", "Yalnız ikiniz eşiği geçtiniz."],
		["X", "Şimdiye kadarki en başarılı deneklerim sizsiniz."],
	])
	if _stop(): return
	await _domain_screens()
	if _stop(): return
	await _say([["X", "İlk boyuttan çıkmanız beklediğimden uzun sürdü."]])
	if _stop(): return
	await _shard_pull()
	if _stop(): return
	await _say([
		["Shilda", "Noroi!"],
		["Shilda", "Göğsünden ne çıkardınız öyle…?"],
		["X", "İhtiyacım olan şeyi aldım."],
		["X", "Sana yerleştirdiğim Çekirdek kıymığı olmasaydı ilk ölümünde silinirdin."],
		["X", "Artık işlevi kalmadı."],
		["Shilda", "Bizi bunca yıl içeride tutan sizdiniz."],
		["X", "Çünkü henüz işiniz bitmemişti."],
		["Noroi", "Mühür kırıldı. Daha ne istiyorsun?"],
		["X", "Diğer kapılar siz olmadan açılmıyor."],
	])
	if _stop(): return
	await _portal_leave()
	if _stop(): return
	## Geçit kapanınca Çekirdek odası sarsılır; Noroi dizlerinin üstünden doğrulur.
	_camera_trauma(0.55)
	_sfx(&"wall_crack", -2.0, 0.78)
	if _player != null and is_instance_valid(_player) and _player.has_method("release_held_pose"):
		_player.release_held_pose()
	await _wait(0.35)
	if _stop(): return
	if together:
		await _say([
			["Shilda", "Noroi… beni duyuyor musun? Oda çöküyor!"],
			["Noroi", "Kitaba bakmama gerek yok. Bu kez gerçekten unutmadım, adın aklımda."],
			["Shilda", "Bir daha ölürsen geri döner misin, bilmiyorum."],
			["Noroi", "Farkındayım. En azından artık aklım yerinde."],
			["Shilda", "Çıkış açık. Ama öteki kapıların arkasında da kalanlar var."],
			["Noroi", "O zaman onları bulacağız. Birlikte."],
			["Shilda", "Bu kez yanında yürüyorum."],
		])
		if _stop(): return
		GameState.set_story_flag(&"final_together", true)
	else:
		## Ayrı kapanış (M-P0-07, K-18): bahçede "tek başıma" seçildi. Shilda açık çıkış ışığına yürüyüp
		## sahneden çıkar; Noroi ayrılığı kendi seçtiğini bilir. Mutlak "geri dönemezsin" yok.
		await _shilda_departs()
		if _stop(): return
		await _say([["Noroi", "Kitaba bakmama gerek yok. Bu kez gerçekten unutmadım, her şey aklımda."]])
		if _stop(): return
		_noroi_kneel(true)
		await _wait(0.5)
		if _stop(): return
		await _say([
			["Noroi", "Göğsümdeki sıcaklık gitti. Bir daha düşersem kalkamayabilirim."],
			["Noroi", "Ayrı yürümeyi ben seçtim; Shilda açık kapıdan çıkıp gitti."],
		])
		if _stop(): return
		_noroi_kneel(false)
		await _wait(0.35)
		if _stop(): return
		await _say([["Noroi", "Kalkıyorum. Diğer kapıların ardındakini tek başıma da olsa bulacağım."]])
		if _stop(): return
	await _escape_through_gate(together)
	if _stop(): return
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.visible = false
	await CinematicOverlay.play_once(_tree, "cs06_new_horizon" if together else "cs06_new_horizon_apart", true)
	if _stop(): return
	if _overlay != null and is_instance_valid(_overlay):
		if _fade != null and is_instance_valid(_fade):
			_fade.color = Color(0.0, 0.0, 0.0, 1.0)
		_overlay.visible = true
	if _player != null and is_instance_valid(_player):
		_player.modulate.a = 1.0
	if _keeper != null and is_instance_valid(_keeper):
		_keeper.modulate.a = 1.0
	await _title_card()
	if _stop(): return
	await _credits()
	if _stop(): return
	_finish()


## Birlikte kaçışta Shilda önde koşar; Noroi bu kadar geride kalır ki çizimler üst üste binmesin.
const ESCAPE_GAP := 64.0


## Kaçış aşaması: Noroi (birlikte dalda insan formundaki Shilda ile, ayrı dalda tek başına)
## parlayan çıkış kapısına yürür/koşar; kapı ışığı ve sıcak şafak parıltısı sahneyi doldurur.
func _escape_through_gate(together: bool) -> void:
	if _stop(): return
	_stage(&"escape_through_gate")
	var am := _tree.root.get_node_or_null("AudioManager")
	if am != null:
		am.call("start_finale_music")
	var exit_x := 880.0
	if _exit_light != null and is_instance_valid(_exit_light):
		exit_x = _exit_light.global_position.x
	_camera_trauma(0.45)
	_sfx(&"seal_open", -1.0, 1.05)
	var d := 1.45 if not fast else 0.05
	var player_to := exit_x - (ESCAPE_GAP if together else 0.0)
	if _escape_tw != null and _escape_tw.is_valid():
		_escape_tw.kill()
	_escape_tw = _scene.create_tween().set_parallel(true)
	if _player != null and is_instance_valid(_player):
		var pspr := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if pspr != null:
			pspr.flip_h = exit_x < _player.global_position.x
			if pspr.sprite_frames != null and pspr.sprite_frames.has_animation(&"run"):
				pspr.play(&"run")
		_escape_tw.tween_property(_player, "global_position:x", player_to, d).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_escape_tw.tween_property(_player, "modulate:a", 0.0, d * 0.35).set_delay(d * 0.65)
	if together and _keeper != null and is_instance_valid(_keeper):
		if "_facing_locked" in _keeper:
			_keeper.set("_facing_locked", true)
		var kspr := _keeper.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if kspr != null:
			kspr.flip_h = exit_x < _keeper.global_position.x
		_step_bob(_escape_tw, kspr, d)
		_escape_tw.tween_property(_keeper, "global_position:x", exit_x, d).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_escape_tw.tween_property(_keeper, "modulate:a", 0.0, d * 0.35).set_delay(d * 0.65)
	if _exit_light != null and is_instance_valid(_exit_light):
		_escape_tw.tween_property(_exit_light, "scale", Vector2(3.8, 3.2), d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_escape_tw.tween_property(_exit_light, "modulate:a", 1.0, d * 0.6)
	await _wait(d * 0.72)
	if _stop(): return
	_flash_screen(Color(1.0, 0.92, 0.78, 0.92), 0.65)
	await _wait(d * 0.35 + 0.15)
	if _stop(): return
	if _escape_tw != null and _escape_tw.is_valid():
		_escape_tw.kill()
	_escape_tw = null
	last_run["escaped_gate"] = true


## İnsan formunun yürüyüş klibi yok: kaymasın diye 0.3 sn'lik adımlarla 2 px iner kalkar.
func _step_bob(tw: Tween, spr: AnimatedSprite2D, d: float) -> void:
	if spr == null or fast:
		return
	var base_y := spr.position.y
	var steps := maxf(1.0, roundf(d / 0.3))
	tw.tween_method(func(t: float) -> void:
		if is_instance_valid(spr):
			spr.position.y = base_y - roundf(absf(sin(t * PI * steps)) * 2.0), 0.0, 1.0, d)


## Ayrı kapanış: Shilda (insan formu) açık çıkış ışığına doğru yürür, ışıkta söner ve gizlenir.
## İnsan formunda play_disappear() reddedilir; bu yüzden yürüyüş + alfa sönüşü burada yapılır.
func _shilda_departs() -> void:
	_stage(&"shilda_departs")
	if _keeper == null or not is_instance_valid(_keeper):
		last_run["shilda_departed"] = true
		return
	var exit_x := 880.0
	if _exit_light != null and is_instance_valid(_exit_light):
		exit_x = _exit_light.global_position.x
	if "_facing_locked" in _keeper:
		_keeper.set("_facing_locked", true)
	var spr := _keeper.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if spr != null:
		spr.flip_h = exit_x < _keeper.global_position.x ## sheet sağa bakar
	var dist := absf(exit_x - _keeper.global_position.x)
	var d := clampf(dist / 90.0, 0.8, 3.0) if not fast else 0.05
	_walk_tw = _keeper.create_tween()
	_walk_tw.tween_property(_keeper, "global_position:x", exit_x, d)
	_step_bob(_walk_tw.parallel(), spr, d)
	_walk_tw.parallel().tween_property(_keeper, "modulate:a", 0.0, d * 0.45).set_delay(d * 0.55)
	_noroi_follows(exit_x, d)
	await _wait(d + 0.1)
	if _stop(): return
	if _walk_tw != null and _walk_tw.is_valid():
		_walk_tw.kill()
	_walk_tw = null
	_noroi_anim(&"idle")
	_keeper.visible = false
	last_run["shilda_departed"] = true


## Shilda uzaklaşırken Noroi ona döner, arkasından birkaç adım atar ve sunağın önünde durur.
const FOLLOW_PX := 22.0


func _noroi_follows(exit_x: float, d: float) -> void:
	if _player == null or not is_instance_valid(_player) or _walk_tw == null:
		return
	var dir := signf(exit_x - _player.global_position.x)
	var spr := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if spr != null:
		spr.flip_h = dir < 0.0
	_walk_tw.parallel().tween_callback(_noroi_anim.bind(&"walk")).set_delay(d * 0.3)
	_walk_tw.parallel().tween_property(_player, "global_position:x", _player.global_position.x + dir * FOLLOW_PX, d * 0.2).set_delay(d * 0.3)
	_walk_tw.parallel().tween_callback(_noroi_anim.bind(&"idle")).set_delay(d * 0.5)


func _noroi_anim(anim: StringName) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var spr := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if spr != null and spr.sprite_frames != null and spr.sprite_frames.has_animation(anim):
		spr.play(anim)


## Diz çökme (land f1) / ayağa kalkma.
func _noroi_kneel(down: bool) -> void:
	if _player == null or not is_instance_valid(_player) or not _player.has_method("hold_pose"):
		return
	if down:
		_player.hold_pose(&"land", 1)
	else:
		_player.release_held_pose()


## Parçalanmış Ruhlar hükmü (isteğe bağlı yan iş): suçlama yok; toplananlar özgür, kalanlar için kapı aralık.
func _souls_verdict() -> void:
	last_run["souls_all"] = SoulManager.all_collected()
	last_run["souls_collected"] = SoulManager.collected_count()
	if SoulManager.all_collected():
		await _say([["Shilda", "Hepsini getirdin. Senden önce kalanlar artık çıkabilir."]])
	elif SoulManager.collected_count() > 0:
		await _say([["Shilda", "Kurtardığın ruhlar serbest kaldı. Kalanlar için kapı aralık duracak."]])
	else:
		await _say([["Shilda", "Odalar seni unutmuyor, içeride kalan ruhlar da öyle. Onlar için kapı aralık duracak."]])


# --- Aşamalar ---------------------------------------------------------------------------

func _stage(id: StringName) -> void:
	(last_run["stages"] as Array).append(String(id))


func _flag(id: StringName) -> void:
	GameState.set_story_flag(id, true)
	(last_run["flag_order"] as Array).append(String(id))


const NOROI_LEFT_OF_ALTAR := 84.0
const SHILDA_RIGHT_OF_ALTAR := 64.0


func _place_actors() -> void:
	if _player == null or _keeper == null:
		return
	_keeper.visible = true
	if _keeper.has_method("set_mode"):
		_keeper.set_mode(_keeper.Mode.OBSERVE)
	## Sahne yeri sabit: sunak ikisinin arasında kalır, kimse kimsenin üstüne binmez.
	if _crystal != null:
		_player.global_position.x = _crystal.global_position.x - NOROI_LEFT_OF_ALTAR
	_keeper.global_position = Vector2(_player.global_position.x + NOROI_LEFT_OF_ALTAR + SHILDA_RIGHT_OF_ALTAR, _player.global_position.y)


func _seal_break() -> void:
	if _stop(): return
	_stage(&"seal_break")
	var cpos := Vector2(480, 250)
	if _crystal != null:
		cpos = _crystal.global_position
		if _crystal.has_method("set_break_frame"):
			_crystal.set_break_frame(0)
	var fx_list: Array[Node] = []
	## Mühür bağları: 160x160 6 karelik demir-kızıl zincir sayfası (Line2D çubukları yerine).
	_bonds = Node2D.new()
	_bonds.name = "FinalSealBonds"
	_bonds.z_index = 4
	_spawn(_bonds)
	_bonds.global_position = cpos
	var chains := Sprite2D.new()
	chains.name = "SealChains"
	chains.texture = load(SEAL_CHAINS_PATH)
	chains.hframes = 6
	chains.vframes = 1
	chains.frame = 0
	chains.offset = Vector2(0, -10)
	chains.scale = Vector2.ONE
	chains.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bonds.add_child(chains)
	## Yerel ışık darbesi (kızıl -> soğuk fildişi -> patlama -> sönüm).
	var light := _make_seal_light(cpos)
	fx_list.append(light)
	## T=0.00-0.28: gerilim + Ruh Kesimi dalgası kristale uçar.
	_camera_zoom(1.04)
	_camera_trauma(0.15)
	fx_list.append(_spawn_seal_pixels(cpos + Vector2(0, 12), 6, Color("#7E2D3A"), Color("#521D29"), Vector2(0, 140), 20.0, 55.0, 0.35, 2.0))
	var wave: Area2D = null
	if _player != null:
		var start_pos := _player.global_position + Vector2(24.0 * (1.0 if cpos.x >= _player.global_position.x else -1.0), -24.0)
		var dx := cpos.x - start_pos.x
		var dir := 1.0 if dx >= 0.0 else -1.0
		wave = Area2D.new()
		wave.set_script(load("res://scripts/player/soul_slash_wave.gd"))
		wave.set("direction", dir)
		wave.set("ignore_gate", true)
		wave.set("speed", maxf(absf(dx) / 0.26, 220.0))
		wave.set("life", 0.5)
		_spawn(wave)
		wave.global_position = start_pos
		fx_list.append(wave)
		var pspr := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if pspr != null and pspr.sprite_frames != null and pspr.sprite_frames.has_animation(&"soul_cast"):
			pspr.flip_h = dir < 0.0
			pspr.play(&"soul_cast")
	await _wait(0.05)
	if _stop(): return
	_sfx(&"soul_slash", 0.0)
	if light != null and is_instance_valid(light):
		light.energy = 1.3
	if GameSettings.shake_enabled() and not fast:
		chains.position = Vector2(1, 0)
	await _wait(0.11)
	if _stop(): return
	if GameSettings.shake_enabled() and not fast:
		chains.position = Vector2(-1, 0)
	await _wait(0.12)
	if _stop(): return
	chains.position = Vector2.ZERO
	## T=0.28: 1. VURUS + 80 ms hitstop (tam ekran parlama YOK, yalniz yerel kristal darbesi).
	if wave != null and is_instance_valid(wave) and wave.has_method("trigger_hit"):
		wave.global_position = cpos
		wave.trigger_hit()
	_set_crystal_frame(1)
	chains.frame = 1
	_pulse_crystal_local()
	_hitstop(0.05, 0.08)
	_camera_zoom(1.06)
	_camera_trauma(0.45)
	fx_list.append(_spawn_seal_pixels(cpos, 8, Color("#E1D3D1"), Color("#AB98A9"), Vector2(0, 60), 90.0, 160.0, 0.3, 2.0))
	_sfx(&"sword_hit", 0.0, 0.78)
	_sfx(&"wall_crack", -2.0)
	await _wait(0.10)
	if _stop(): return
	## T=0.38: Catlak vurusu 1.
	_set_crystal_frame(2)
	chains.frame = 1
	_camera_zoom(1.07)
	_camera_trauma(0.22)
	if light != null and is_instance_valid(light):
		light.color = Color("#E1D3D1")
		light.energy = 1.7
	fx_list.append(_spawn_seal_pixels(cpos, 6, Color("#521D29"), Color("#221B27"), Vector2(0, 340), 70.0, 130.0, 0.45, 3.0))
	_sfx(&"wall_crack", -1.0, 0.95)
	_sfx(&"seal_key", -2.0, 0.85)
	await _wait(0.14)
	if _stop(): return
	## T=0.52: Catlak vurusu 2.
	_set_crystal_frame(3)
	chains.frame = 2
	_camera_zoom(1.08)
	_camera_trauma(0.22)
	if light != null and is_instance_valid(light):
		light.energy = 2.1
	fx_list.append(_spawn_seal_pixels(cpos, 6, Color("#521D29"), Color("#221B27"), Vector2(0, 340), 70.0, 130.0, 0.45, 3.0))
	_sfx(&"wall_crack", -1.0, 1.15)
	_sfx(&"seal_key", -2.0, 1.0)
	await _wait(0.14)
	if _stop(): return
	## T=0.66: Catlak vurusu 3.
	_set_crystal_frame(4)
	chains.frame = 3
	_camera_zoom(1.10)
	_camera_trauma(0.22)
	if light != null and is_instance_valid(light):
		light.energy = 2.6
	fx_list.append(_spawn_seal_pixels(cpos, 6, Color("#7E2D3A"), Color("#221B27"), Vector2(0, 340), 70.0, 130.0, 0.45, 3.0))
	_sfx(&"wall_crack", 0.0, 1.35)
	_sfx(&"seal_key", -1.0, 1.2)
	await _wait(0.10)
	if _stop(): return
	## T=0.76: 2. Hitstop (70 ms) + TEK 40 ms (<= 50 ms) tam ekran fildisi flasi + 20 ms golge dususu.
	_set_duck(true)
	_hitstop(0.05, 0.07)
	_flash_screen(Color("#E1D3D1", 0.65), SEAL_BREAK_FLASH_SEC)
	await _wait_real(0.05)
	if _stop(): return
	_flash_screen(Color("#221B27", 0.45), SEAL_BREAK_SHADOW_SEC)
	await _wait_real(0.02)
	if _stop(): return
	## T=0.83: PATLAMA & COZULUS (3 katman parcacik + 2 px sok halkasi + final_seal_broken).
	_set_crystal_frame(5)
	chains.frame = 4
	_flag(&"final_seal_broken")
	_camera_zoom(0.98, 0.35)
	_camera_trauma(0.85)
	if light != null and is_instance_valid(light):
		light.energy = 3.2
		var ltw := light.create_tween()
		ltw.tween_property(light, "energy", 0.0, 0.62 if not fast else 0.04)
	fx_list.append(_spawn_crystal_shards(cpos))
	fx_list.append(_spawn_seal_pixels(cpos, 12, Color("#221B27"), Color("#521D29"), Vector2(0, 360), 140.0, 220.0, 0.65, 3.0))
	fx_list.append(_spawn_seal_pixels(cpos, 32, Color("#E1D3D1"), Color("#AB98A9"), Vector2(0, -35), 24.0, 72.0, 1.2, 2.0))
	var ring := ShockRing.new()
	ring.name = "SealShockRing"
	ring.z_index = 7
	ring.duration = 0.26 if not fast else 0.04
	_spawn(ring)
	ring.global_position = cpos
	fx_list.append(ring)
	_sfx(&"wall_break", 0.0, 0.85)
	await _wait(0.06)
	if _stop(): return
	## T=0.89: can akoru.
	_sfx(&"seal_open", 1.0)
	await _wait(0.06)
	if _stop(): return
	## T=0.95: parcalar dagilir, son zincir kiymiklari.
	_set_crystal_frame(6)
	chains.frame = 5
	await _wait(0.15)
	if _stop(): return
	## T=1.10: kalici kirik taban (f7).
	_set_crystal_frame(7)
	if _bonds != null and is_instance_valid(_bonds):
		_bonds.visible = false
	await _wait(0.08)
	if _stop(): return
	_sfx(&"seal_key", -10.0, 0.7)
	await _wait(0.27)
	if _stop(): return
	_set_duck(false)
	_camera_reset_zoom()
	await _wait(0.40)
	if _stop(): return
	last_run["seal_break_fx"] = true
	last_run["seal_break_flash_ms"] = int(round(SEAL_BREAK_FLASH_SEC * 1000.0))
	last_run["crystal_final_frame"] = _crystal.get_break_frame() if (_crystal != null and _crystal.has_method("get_break_frame")) else 7
	for n in fx_list:
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			n.queue_free()
	if _bonds != null and is_instance_valid(_bonds):
		_bonds.queue_free()
	_bonds = null
	_stop()


func _set_crystal_frame(idx: int) -> void:
	if _crystal != null and is_instance_valid(_crystal) and _crystal.has_method("set_break_frame"):
		_crystal.set_break_frame(idx)


func _pulse_crystal_local() -> void:
	if _crystal == null or not is_instance_valid(_crystal) or not GameSettings.shake_enabled():
		return
	var spr := _crystal.get_node_or_null("Sprite2D") as CanvasItem
	if spr == null:
		return
	spr.modulate = Color(1.3, 1.25, 1.2, 1.0)
	var tw := spr.create_tween()
	tw.tween_property(spr, "modulate", Color.WHITE, 0.04 if not fast else 0.01)


func _make_seal_light(pos: Vector2) -> PointLight2D:
	var light := PointLight2D.new()
	light.name = "SealBreakLight"
	light.color = Color("#7E2D3A")
	light.energy = 0.9
	light.texture_scale = 1.8
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 128
	gt.height = 128
	light.texture = gt
	_spawn(light)
	light.global_position = pos
	return light


func _spawn_crystal_shards(pos: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "SealCrystalShards"
	p.z_index = 7
	p.texture = load(CRYSTAL_SHARDS_PATH)
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat := CanvasItemMaterial.new()
	mat.particles_animation = true
	mat.particles_anim_h_frames = 4
	mat.particles_anim_v_frames = 1
	mat.particles_anim_loop = false
	p.material = mat
	p.anim_offset_min = 0.0
	p.anim_offset_max = 1.0
	p.one_shot = true
	p.explosiveness = 1.0
	p.emitting = true
	p.amount = 20
	p.lifetime = 0.85 if not fast else 0.08
	p.direction = Vector2(0, -1)
	p.spread = 115.0
	p.gravity = Vector2(0, 380)
	p.initial_velocity_min = 110.0
	p.initial_velocity_max = 260.0
	p.angular_velocity_min = -240.0
	p.angular_velocity_max = 240.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 1.0
	_spawn(p)
	p.global_position = pos
	return p


func _spawn_seal_pixels(pos: Vector2, count: int, col_a: Color, col_b: Color, grav: Vector2, vel_min: float, vel_max: float, life: float, px_size: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.z_index = 7
	p.one_shot = true
	p.explosiveness = 1.0
	p.emitting = true
	p.amount = count
	p.lifetime = life if not fast else minf(life, 0.08)
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.gravity = grav
	p.initial_velocity_min = vel_min
	p.initial_velocity_max = vel_max
	p.scale_amount_min = px_size
	p.scale_amount_max = px_size
	var grad := Gradient.new()
	grad.set_color(0, col_a)
	grad.set_color(1, col_b)
	p.color_initial_ramp = grad
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_spawn(p)
	p.global_position = pos
	return p


func _sfx(id: StringName, db: float = 0.0, pitch: float = -1.0) -> void:
	var am := _tree.root.get_node_or_null("AudioManager") if _tree != null else null
	if am != null and am.has_method("play_sfx"):
		am.play_sfx(id, db, pitch)


func _set_duck(active: bool) -> void:
	var am := _tree.root.get_node_or_null("AudioManager") if _tree != null else null
	if am != null and am.has_method("set_cinematic_duck"):
		am.set_cinematic_duck(active)


func _hitstop(scale: float, sec: float) -> void:
	if fast:
		return
	var dm := _tree.root.get_node_or_null("DeathManager") if _tree != null else null
	if dm != null and dm.has_method("hold_time_scale"):
		dm.hold_time_scale(scale, sec)


func _camera_zoom(amount: float, hold: float = 0.0) -> void:
	var cam := _tree.get_first_node_in_group("follow_camera") if _tree != null else null
	if cam != null and cam.has_method("zoom_to"):
		cam.zoom_to(amount, hold)


func _camera_reset_zoom() -> void:
	var cam := _tree.get_first_node_in_group("follow_camera") if _tree != null else null
	if cam != null and cam.has_method("reset_zoom"):
		cam.reset_zoom()


## Kamera Noroi ile açılan kapının ortasına kayar; Shilda, X ve kapı aynı karede kalır.
func _camera_frame_exit(exit_x: float) -> void:
	var cam := _tree.get_first_node_in_group("follow_camera") if _tree != null else null
	if cam == null or _player == null or not cam.has_method("set_focus"):
		return
	var mark := Marker2D.new()
	mark.name = "FinalFrame"
	_spawn(mark)
	mark.global_position = Vector2((_player.global_position.x + exit_x) * 0.5, _player.global_position.y)
	cam.set_focus(mark)


## Çıkış: oyundaki büyük kapıyla aynı kemer; açıklığı gün ışığıyla dolar.
func _build_exit_door(x: float, d: float) -> void:
	const DoorArt := preload("res://scripts/world/gothic_door_art.gd")
	var art: Dictionary = DoorArt.get_textures(true)
	var door := Node2D.new()
	door.name = "ExitDoor"
	_spawn(door)
	door.global_position = Vector2(x, 288.0 - (art["size"] as Vector2).y * 0.5)
	for layer: String in ["back", "leaves", "frame"]:
		var s := Sprite2D.new()
		s.name = layer.capitalize()
		s.texture = art[layer]
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		door.add_child(s)
		if layer == "leaves":
			var m: ShaderMaterial = DoorArt.dawn_material()
			s.material = m
			s.create_tween().tween_property(m, "shader_parameter/open", 1.0, d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	door.modulate.a = 0.0
	door.create_tween().tween_property(door, "modulate:a", 1.0, d * 0.35)


func _exit_door_opens() -> void:
	if _stop(): return
	_stage(&"exit_door_opens")
	var d := 0.8 if not fast else 0.05
	_build_exit_door(880.0, d)
	var exit_light := _make_glow(Color(1.0, 0.93, 0.82, 0.95), 80.0)
	exit_light.name = "ExitDoorLight"
	exit_light.z_index = 3
	_spawn(exit_light)
	_exit_light = exit_light
	exit_light.global_position = Vector2(880, 226)
	_camera_frame_exit(880.0)
	exit_light.modulate.a = 0.0
	exit_light.scale = Vector2(0.2, 1.3)
	_camera_trauma(0.4)
	var tw := exit_light.create_tween().set_parallel(true)
	tw.tween_property(exit_light, "scale:x", 0.95, d)
	tw.tween_property(exit_light, "modulate:a", 0.42, d)
	await _wait(0.8)
	_stop()


func _shilda_human() -> void:
	if _stop(): return
	_stage(&"shilda_human")
	if _keeper == null:
		last_run["human"] = true
		return
	var spr := _keeper.get_node_or_null("AnimatedSprite2D") as Node2D
	var glow := _make_glow(Color(1.0, 0.95, 0.85, 1.0), 54.0)
	glow.modulate.a = 0.0
	_spawn(glow)
	glow.global_position = _keeper.global_position + Vector2(0, -34)
	glow.z_index = 7
	var d := 1.4 if not fast else 0.05
	## Parıltı yükselir; dönüşümü ışık taşır. Shilda'nın kalıcı modulate/ölçeği değişmez
	## (HDR 1.35 parlama ve ×0.94 küçültme sprite'ı yıkıyordu — boy farkı sprite'ta çizili).
	var t := glow.create_tween()
	t.tween_property(glow, "modulate:a", 0.9, d * 0.5)
	if spr != null:
		## Yalnız kısa bir aydınlanma darbesi (≤1.32 tavanı), sonra nötre döner.
		var pulse := spr.create_tween()
		pulse.tween_property(spr, "modulate", Color(1.18, 1.14, 1.1, 1.0), d * 0.45)
		pulse.tween_property(spr, "modulate", Color.WHITE, d * 0.55)
	await _wait(d)
	if _stop(): return
	## W3a: insan formu boşta animasyonu (keeper "observe" ile ezmez).
	if _keeper.has_method("set_human_form"):
		_keeper.set_human_form(true)
		last_run["human_idle"] = true
	var t2 := glow.create_tween()
	t2.tween_property(glow, "modulate:a", 0.0, d * 0.6)
	await _wait(d * 0.6 + 0.2)
	if _stop(): return
	glow.queue_free()
	last_run["human"] = true


func _x_enters() -> void:
	if _stop(): return
	_stage(&"x_enters")
	var fx := FinalXActor.new()
	_x = fx
	var base := _keeper.global_position if _keeper != null else Vector2(560, 280)
	var px := _player.global_position.x if _player != null else 480.0
	fx.modulate.a = 0.0
	_spawn(fx)
	fx.global_position = Vector2(clampf(maxf(px, base.x) + 120.0, 120.0, 900.0), base.y)
	## X Noroi'ye dönük durur (sheet sağa bakar; oyuncu soldaysa aynala).
	if fx.sprite != null:
		fx.sprite.flip_h = px < fx.global_position.x
	_flag(&"x_revealed")
	last_run["x_seen"] = true
	var d := 1.6 if not fast else 0.05
	var tw := fx.create_tween().set_parallel(true)
	tw.tween_property(fx, "modulate:a", 1.0, d)
	tw.tween_property(fx, "glow", 1.0, d)
	await _wait(d + 0.4)
	_stop()


func _domain_screens() -> void:
	if _stop(): return
	_stage(&"domain_screens")
	## Eski ekranlar: 01 ile başlar, 02-04 eklenerek ızgara dolar.
	var screens := Control.new()
	screens.name = "DomainScreens"
	screens.set_anchors_preset(Control.PRESET_FULL_RECT)
	screens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(screens)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.03, 0.82)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screens.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screens.add_child(center)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	center.add_child(grid)
	## Dört yuva baştan ayrılır; sonradan eklenen ekran öncekileri zıplatmaz.
	var panels: Array[TextureRect] = []
	for i in DOMAIN_SCREENS.size():
		var panel := TextureRect.new()
		panel.texture = DOMAIN_SCREENS[i]
		panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var label := Label.new()
		label.name = "Domain%d" % (i + 1)
		label.text = "BOYUT %02d" % (i + 1)
		label.position = Vector2(16, 62)
		label.size = Vector2(96, 20)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.apply_outlined(label, UiTheme.HINT, true, Palette.IVORY)
		panel.add_child(label)
		panel.modulate.a = 0.0
		grid.add_child(panel)
		panels.append(panel)
	for panel in panels:
		await _wait(0.5)
		if _stop(): return
		panel.modulate.a = 1.0
		last_run["domains"] = int(last_run["domains"]) + 1
		_flash_screen(Color(0.6, 0.85, 1.0, 0.3), 0.2)
		await _wait(0.8)
		if _stop(): return
	await _wait(1.0)
	if _stop(): return
	screens.queue_free()


func _shard_pull() -> void:
	if _stop(): return
	_stage(&"shard_pull")
	if not fast:
		await _shard_pull_cinematic()
		return
	## Hızlı yol (denetimler): sinematik yerine sprite + parıltı.
	var chest := (_player.global_position if _player != null else Vector2(480, 280)) + Vector2(0, -28)
	var red := _make_glow(Color(1.0, 0.1, 0.12, 1.0), 26.0)
	red.modulate.a = 0.0
	_spawn(red)
	red.global_position = chest
	red.z_index = 8
	var d := 0.7 if not fast else 0.05
	var tw := red.create_tween()
	tw.tween_property(red, "modulate:a", 1.0, d)
	_camera_trauma(0.5)
	await _wait(d + 0.2)
	if _stop(): return
	## Parça X'in uzanan elinin önüne uçar (X'in bakış yönünü izler).
	if _x != null and _x.has_method("play_reach"):
		_x.play_reach()
		last_run["x_reach"] = true
	var target := _x_hand_target() if _x != null else chest + Vector2(180, 0)
	last_run["x_target_offset"] = target - _x.global_position if _x != null else Vector2.ZERO
	var fly := _make_glow(Color(1.0, 0.25, 0.25, 1.0), 10.0)
	_spawn(fly)
	fly.global_position = chest
	fly.z_index = 9
	var tw2 := fly.create_tween()
	tw2.tween_property(fly, "global_position", target, 0.9 if not fast else 0.05)
	await _wait(1.0)
	if _stop(): return
	fly.queue_free()
	var tw3 := red.create_tween()
	tw3.tween_property(red, "modulate:a", 0.0, 0.4 if not fast else 0.05)
	## Noroi diz çöker: iniş çömelme pozu (land f1) tutulur — sprite ezilmez.
	if _player != null and _player.has_method("hold_pose"):
		_player.hold_pose(&"land", 1)
		last_run["kneel_pose"] = true
	await _wait(0.8)
	if _stop(): return
	red.queue_free()


## Tam hızlı yol: X uzanır, A6 sinematiği oynar, perde kapalıyken Noroi diz çökmüş poza geçer.
func _shard_pull_cinematic() -> void:
	if _x != null and _x.has_method("play_reach"):
		_x.play_reach()
		last_run["x_reach"] = true
	last_run["x_target_offset"] = _x_hand_target() - _x.global_position if _x != null else Vector2.ZERO
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.visible = false
	await CinematicOverlay.play_clip(_tree, "fin02b_shard_pull", _after_shard_pull)
	if _stop(): return
	last_run["shard_pull_cinematic"] = true


## Ekran tam siyahken: final katmanı geri gelir, Noroi diz çöker (iniş çömelme pozu land f1; sprite ezilmez).
func _after_shard_pull() -> void:
	if _stop(): return
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.visible = true
	if _player != null and is_instance_valid(_player) and _player.has_method("hold_pose"):
		_player.hold_pose(&"land", 1)
		last_run["kneel_pose"] = true


## X'in uzanan elinin hemen önü (x_sheet "reach" son karesi: el ≈ (+37, -68), sağa bakar).
const X_HAND_FRONT := Vector2(44, -68)


func _x_hand_target() -> Vector2:
	var facing := 1.0
	var xs := _x.get("sprite") as AnimatedSprite2D
	if xs != null and xs.flip_h:
		facing = -1.0
	return _x.global_position + Vector2(X_HAND_FRONT.x * facing, X_HAND_FRONT.y)


func _portal_leave() -> void:
	if _stop(): return
	_stage(&"portal")
	if _x == null:
		return
	var portal := _make_glow(Color(0.12, 0.0, 0.2, 1.0), 44.0)
	portal.name = "FinalPortal"
	portal.modulate.a = 0.0
	_spawn(portal)
	portal.global_position = _x.global_position + Vector2(52, -40)
	portal.scale = Vector2(0.4, 1.0)
	portal.z_index = 4
	var d := 0.9 if not fast else 0.05
	var tw := portal.create_tween()
	tw.tween_property(portal, "modulate:a", 1.0, d)
	await _wait(d)
	if _stop(): return
	await _say([["X", "Kayıtlar beklentinin üzerinde çıktı."]])
	if _stop(): return
	if _x.has_method("play_vanish"):
		var xs := _x.get("sprite") as AnimatedSprite2D
		if xs != null:
			xs.flip_h = portal.global_position.x < _x.global_position.x
		_x.play_vanish()
		last_run["x_vanish"] = true
	## Sönüş vanish karelerinde çizili (5 kare @8fps); ayrıca alfa tween'i çift solma yapıyordu.
	## Kısa adım: portala doğru yolun yarısı, klip süresince.
	var vanish_t := 0.625 if not fast else 0.05
	var step_x := lerpf(_x.global_position.x, portal.global_position.x, 0.5)
	var tw2 := _x.create_tween()
	tw2.tween_property(_x, "global_position:x", step_x, vanish_t)
	await _wait(vanish_t + 0.15)
	if _stop(): return
	_x.visible = false
	var tw3 := portal.create_tween()
	tw3.tween_property(portal, "modulate:a", 0.0, 0.7 if not fast else 0.05)
	await _wait(0.9)
	if _stop(): return
	portal.queue_free()
	_x.queue_free()
	_x = null


func _title_card() -> void:
	if _stop(): return
	_stage(&"title_card")
	## Ara sahne siyahta devrettiyse ekran zaten karanlık; ikinci kez karartıp boş siyahta bekletme.
	var d := 0.05 if fast or _fade.color.a >= 0.99 else 2.0
	var tw := _fade.create_tween()
	tw.tween_property(_fade, "color:a", 1.0, d)
	await _wait(d + 0.15)
	if _stop(): return
	var box := VBoxContainer.new()
	box.name = "PartOneCard"
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 14)
	_overlay.add_child(box)
	var t1 := Label.new()
	t1.name = "TitleLabel"
	t1.text = "THE ROOM REMEMBERS"
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.apply_cinematic_outlined(t1, 30, true, Palette.IVORY, true)
	box.add_child(t1)
	var t2 := Label.new()
	t2.name = "PartLabel"
	t2.text = "BÖLÜM I SONU"
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.apply_cinematic_outlined(t2, 20, true, Palette.CRIMSON.lightened(0.35), true)
	box.add_child(t2)
	last_run["end_label"] = true
	last_run["part_label"] = true
	box.modulate.a = 0.0
	var tw2 := box.create_tween()
	tw2.tween_property(box, "modulate:a", 1.0, 1.2 if not fast else 0.05)
	await _wait(3.5)
	if _stop(): return
	var tw3 := box.create_tween()
	tw3.tween_property(box, "modulate:a", 0.0, 1.0 if not fast else 0.05)
	await _wait(1.2)
	if _stop(): return
	box.queue_free()
	await _part_two_teaser()


## Jenerik öncesi Bölüm II kancası (post-credits hook değil; BÖLÜM I SONU kartından hemen sonra).
func _part_two_teaser() -> void:
	if _stop(): return
	_stage(&"part_two_teaser")
	var box := VBoxContainer.new()
	box.name = "PartTwoTeaser"
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 10)
	_overlay.add_child(box)
	var hook := Label.new()
	hook.name = "TeaserHook"
	hook.text = "Diğer kapılar hâlâ kilitli."
	hook.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.apply_cinematic_outlined(hook, 16, false, Palette.PALE_LILAC, false, true)
	box.add_child(hook)
	var t2 := Label.new()
	t2.name = "TeaserTitle"
	t2.text = "BÖLÜM II · Yakında"
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.apply_cinematic_outlined(t2, 18, true, Palette.IVORY, true)
	box.add_child(t2)
	last_run["part_two_teaser"] = true
	box.modulate.a = 0.0
	var tw := box.create_tween()
	tw.tween_property(box, "modulate:a", 1.0, 0.8 if not fast else 0.05)
	await _wait(2.4 if not fast else 0.1)
	if _stop(): return
	var tw2 := box.create_tween()
	tw2.tween_property(box, "modulate:a", 0.0, 0.7 if not fast else 0.05)
	await _wait(0.9 if not fast else 0.05)
	if _stop(): return
	box.queue_free()


## Basılı tutunca jenerik bu kadar hızlanır; bırakınca normale döner. İlk izlemede tamamen atlanamaz.
const CREDITS_FAST := 5.0


func _credits() -> void:
	if _stop(): return
	_stage(&"credits")
	var holder := MarginContainer.new()
	holder.name = "FinalCredits"
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_theme_constant_override("margin_left", 120)
	holder.add_theme_constant_override("margin_right", 120)
	holder.add_theme_constant_override("margin_top", 30)
	holder.add_theme_constant_override("margin_bottom", 30)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(holder)
	var scroll := CreditsScroll.new()
	holder.add_child(scroll)
	await _tree.process_frame
	if _stop(): return
	last_run["credits"] = true
	var done := [false]
	scroll.finished.connect(func() -> void: done[0] = true)
	scroll.play(0.2 if fast else 26.0, 0.05 if fast else 1.0)
	while not done[0]:
		if _skip_requested():
			break
		scroll.set_speed(CREDITS_FAST if _listener != null and _listener.is_held() else 1.0)
		await _tree.process_frame
		if _stop(): return
	scroll.stop()
	await _wait(0.5)
	if _stop(): return
	holder.queue_free()


func _finish() -> void:
	is_running = false
	_disconnect_scene()
	if _player != null and is_instance_valid(_player) and _player.has_method("release_held_pose"):
		_player.release_held_pose()
	if not _final_marked:
		_final_marked = true
		_stage(&"finish")
		_flag(&"game_completed")
	_commit_final()


## P1-4: final kaydı doğrulanmadan final_seen işaretlenmez ve başlığa dönülmez.
## Başarısızlıkta örtü üstünde "Kaydı Tekrar Dene" düğmesi açılır (veya oturum menüsü onayı).
func _commit_final() -> bool:
	if not SaveManager.commit_save(&"final"):
		last_run["save_failed"] = true
		push_warning("Final kaydı yazılamadı — tekrar deneme bekleniyor")
		_pending_retry = self
		_show_save_retry()
		return false
	last_run["save_failed"] = false
	if _pending_retry == self:
		_pending_retry = null
	if _retry_box != null and is_instance_valid(_retry_box):
		_retry_box.queue_free()
	_retry_box = null
	mark_final_seen()
	UiGate.set_cutscene(false)
	if fast:
		last_run["title_requested"] = true
		if _overlay != null and is_instance_valid(_overlay):
			_overlay.queue_free()
		return true
	var menu := _tree.get_first_node_in_group("session_menu")
	if menu != null and menu.has_method("return_to_title"):
		last_run["title_requested"] = true
		_cover_reload()
		menu.return_to_title()
		return true
	## Başlık yolu yoksa siyah örtü tek başına kalmasın: örtüyü kaldır, sahneyi baştan yükle.
	last_run["title_requested"] = true
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.queue_free()
	_tree.reload_current_scene()
	return true


## Sahne yeniden kurulurken boş kare görünmesin: siyah örtü köke asılır, başlık gelince açılır.
func _cover_reload() -> void:
	var cover := CanvasLayer.new()
	cover.name = "FinalReloadCover"
	cover.layer = 120
	var rect := ColorRect.new()
	rect.color = Color.BLACK
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.add_child(rect)
	_tree.root.add_child(cover)
	var tw := cover.create_tween()
	tw.tween_interval(RELOAD_COVER_SEC)
	tw.tween_property(rect, "color:a", 0.0, 0.4)
	tw.tween_callback(cover.queue_free)


const RELOAD_COVER_SEC := 0.35


## Yalnız kayıt + başlık adımını yeniden çalıştırır (sahneler/bayraklar tekrar oynamaz).
func retry_final_save() -> bool:
	return _commit_final()


func _show_save_retry() -> void:
	if _retry_box != null and is_instance_valid(_retry_box):
		return
	if _overlay == null or not is_instance_valid(_overlay):
		var menu := _tree.get_first_node_in_group("session_menu") if _tree else null
		if menu != null and menu.has_method("_show_confirm"):
			menu._show_confirm("Kayıt başarısız", "Final kaydı yazılamadı. Tekrar denemek ister misin?",
				"Kaydı Tekrar Dene", retry_final_save)
		return
	var box := VBoxContainer.new()
	box.name = "FinalSaveRetry"
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	var label := Label.new()
	label.text = "Kayıt yazılamadı. İlerlemen henüz kaydedilmedi."
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	var button := Button.new()
	button.text = "Kaydı Tekrar Dene"
	button.pressed.connect(retry_final_save)
	box.add_child(button)
	_overlay.add_child(box)
	_retry_box = box
	button.call_deferred("grab_focus")


# --- Yardımcılar -------------------------------------------------------------------------

func _build_overlay() -> void:
	_overlay = CanvasLayer.new()
	_overlay.layer = 95
	_overlay.name = "FinalOverlay"
	_spawn(_overlay)
	_listener = SkipListener.new()
	_listener.on_skip = func() -> void: _skip_pressed = true
	_overlay.add_child(_listener)
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_flash)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_fade)


func _flash_screen(c: Color, d: float) -> void:
	if not GameSettings.shake_enabled():
		return
	if _flash == null or not is_instance_valid(_flash):
		return
	if _flash_tw != null and _flash_tw.is_valid():
		_flash_tw.kill()
	_flash.color = c
	_flash_tw = _flash.create_tween()
	_flash_tw.set_ignore_time_scale(true)
	_flash_tw.tween_property(_flash, "color:a", 0.0, d if not fast else minf(d, 0.02))


func _wait_real(sec: float) -> void:
	var left := sec if not fast else minf(sec, 0.02)
	if left <= 0.0 or _skip_waits or _aborted():
		return
	await _tree.create_timer(left, true, false, true).timeout


func _camera_trauma(v: float) -> void:
	var cam := _tree.get_first_node_in_group("follow_camera")
	if cam != null and cam.has_method("add_trauma"):
		cam.add_trauma(v)


func _make_glow(c: Color, radius: float) -> Sprite2D:
	var g := Gradient.new()
	g.set_color(0, Color(c.r, c.g, c.b, 1.0))
	g.set_color(1, Color(c.r, c.g, c.b, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 128
	gt.height = 128
	var s := Sprite2D.new()
	s.texture = gt
	s.scale = Vector2.ONE * (radius * 2.0 / 128.0)
	return s


func _skip_allowed() -> bool:
	return _was_seen and not fast


## Atlama isteği (olay tabanlı). Yalnız izin varsa tüketilir.
func _skip_requested() -> bool:
	return _skip_allowed() and _skip_pressed


## ui_cancel basışını olay olarak yakalar; polling'in kare arasında kaçırdığı basışları da görür.
class SkipListener extends Node:
	var on_skip: Callable
	var _held := {}

	func is_held() -> bool:
		return not _held.is_empty()

	func _notification(what: int) -> void:
		## Odak gidince bırakma olayı gelmeyebilir; basılı kalmış sayma.
		if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			_held.clear()

	func _track_hold(event: InputEvent) -> void:
		var id := ""
		if event is InputEventScreenTouch:
			id = "t%d" % event.index
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			id = "m"
		elif event is InputEventKey:
			id = "k%d" % event.physical_keycode
		elif event is InputEventJoypadButton:
			id = "j%d" % event.button_index
		if id == "":
			return
		if event.is_pressed():
			_held[id] = true
		else:
			_held.erase(id)

	func _input(event: InputEvent) -> void:
		_track_hold(event)
		if CinematicOverlay.is_playing():
			return
		if event.is_action_pressed("ui_cancel") and on_skip.is_valid():
			on_skip.call()
			get_viewport().set_input_as_handled() ## Esc duraklatma menüsünü de açmasın


## Keskin 2 px piksel şok halkası (blur/anti-alias yok).
class ShockRing extends Node2D:
	var duration: float = 0.26
	var _t: float = 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		_t += delta
		if _t >= duration:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var k := clampf(_t / maxf(duration, 0.001), 0.0, 1.0)
		var r := lerpf(14.0, 112.0, k)
		var col := Color("#E1D3D1").lerp(Color("#AB98A9"), k)
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, col, 2.0, false)


## Zaman beklemesi; final daha önce tam izlendiyse ui_cancel ile hızlanır, ilk izleme atlanamaz.
func _wait(sec: float) -> void:
	var left := sec if not fast else minf(sec, 0.05)
	while left > 0.0 and not _skip_waits:
		if _aborted():
			return
		if _skip_requested():
			_skip_waits = true
			break
		var step := minf(left, 0.05)
		await _tree.create_timer(step).timeout
		left -= step


## Diyalog satırları. Gate'i diyalog süresince açar (CUTSCENE ilerlemeyi engeller), sonra kilitler.
func _say(lines: Array) -> void:
	if _stop(): return
	UiGate.set_cutscene(false)
	for l in lines:
		DialogueManager.say(String(l[0]), String(l[1]))
	_saying = true
	await DialogueManager.dialogue_finished
	_saying = false
	if _stop(): return
	UiGate.set_cutscene(true)
