extends Area2D
## Kan Kristali / Lanet Dikeni — bilerek dokunulursa Noroi ölür ve bedeni plakada kalır.
## İlk "ağırlık cesedi" dersi: kapıyı açık tutmak için kendi cesedini bırak.

@export var anchor_x: float = 340.0 ## ölüm anında bedenin düşeceği x (plaka merkezi)
@export var puzzle_hint: StringName = &"awakening_corpse_plate"
## Odaya özgü satırlar (boşsa Uyanış plakası metni).
@export var body_line: String = "Dokunursam ölürüm ama beden plakanın üstünde kalır."
## Bayrak açıldıysa (kapı zaten açık) body_line yerine söylenir.
@export var done_flag: StringName = &""
@export var done_line: String = "Kapı zaten açık. Burada ölmem gerekmiyor."
@export var solved_line: String = "Kristal sustu. Beden plakayı tutuyor."

## >= 0 ise ölüm anında beden bu y'de (zemin üstü) kalır; boşluğun üstüne köprü için.
@export var anchor_y: float = -1.0
## Açıksa beden köprü olarak sabitlenir (alınamaz) ve zaten bir köprü varsa diken yeniden ölümü vermez.
@export var hold_corpse: bool = false
@export var hold_id: StringName = &"corpse_bridge"
## > 0 ise köprü bedeni varken altında bu genişlikte kemik kalas olur (ceset 28 px; telefonda iki yarım zıplama rahat olsun).
@export var bridge_plank_width: float = 0.0
## Dikenin bastığı yüzeyin y'si: oda zemini 288; basamak üstündeki dikende basamağın üst kenarı.
@export var surface_y: float = 288.0
## Doluysa bu dikende bilerek ölmek bu bulmacaları doğrudan çözer (cihazda plaka fiziği
## cesedi kaçırsa bile kapı kalıcı açılır; Sera gibi "doğru dikende öl" odaları).
@export var solve_on_death: PackedStringArray = PackedStringArray()

## Vuruş sahnesi: diken fırlar, kan sıçrar, kısa bir an durur; ancak sonra beden sürüklenir ve ölüm gelir.
const STRIKE_HOLD := 0.36
const DRAG_TIME := 0.24
const BLOOD_GROUP := &"thorn_blood"
## İkinci dokunuş öldürür; bu uyarı kısaltılmaz ve kayda bağlanmaz.
const DEATH_WARNING := "Bir kez daha dokunursam ölürüm, bedenim burada kalır."

## İniş izi, zemin çizgisine göre (x, y, en, boy).
const STAIN_DARK: Array[Rect2] = [Rect2(-15, 1, 9, 1), Rect2(-11, 0, 24, 1), Rect2(-8, 1, 22, 2), Rect2(-4, 3, 13, 1), Rect2(-6, 4, 2, 2), Rect2(5, 4, 2, 4), Rect2(17, 1, 3, 1), Rect2(-20, 2, 2, 1)]
const STAIN_LIGHT: Array[Rect2] = [Rect2(-5, 0, 13, 1), Rect2(-2, 1, 9, 1), Rect2(5, 4, 1, 2)]
const TOOTH_HALF: Array[float] = [0.0, 1.0, 1.0, 2.0, 2.0, 3.0, 2.0, 3.0, 4.0, 4.0, 3.0, 5.0, 5.0, 4.0, 6.0, 6.0, 5.0, 7.0, 7.0, 6.0]
const DROP_STEPS: Array[float] = [13.0, 9.0, 17.0, 11.0, 21.0]

var _armed: bool = false
var _strike: Node2D
var _strike_on: bool = false
var _strike_ext: float = 0.0
var _victim: Node2D
var _dying_walk: bool = false
var _marker: Node2D
var _marker_poll: float = 0.0
var _plank: StaticBody2D


func _ready() -> void:
	add_to_group("blood_thorn")
	if not DeathManager.rebirth_completed.is_connected(_disarm):
		DeathManager.rebirth_completed.connect(_disarm)
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	var spr := get_node_or_null("Sprite2D") as Sprite2D
	if spr == null:
		spr = Sprite2D.new()
		spr.name = "Sprite2D"
		add_child(spr)
	spr.texture = preload("res://assets/props/blood_thorn.png")
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	## Odalarda etkileşim merkezi zeminden 18 px yukarıda da olabilir.
	spr.position = Vector2(0, clampf(surface_y - position.y, -2.0, 18.0) - 20.0)
	var tw := spr.create_tween().set_loops()
	tw.tween_property(spr, "modulate", Color(1.35, 1.15, 1.15), 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(spr, "modulate", Color.WHITE, 0.9).set_trans(Tween.TRANS_SINE)
	_strike = Node2D.new()
	_strike.name = "Strike"
	_strike.z_index = 4
	_strike.draw.connect(_draw_strike)
	add_child(_strike)
	_build_marker()
	if hold_corpse and bridge_plank_width > 0.0:
		_build_plank()
	sync_from_state.call_deferred()


## Köprü bedeninin altındaki diken beşiği: üst yüzü ceset üstüyle aynı (zemin -15), tek yönlü.
func _build_plank() -> void:
	_plank = StaticBody2D.new()
	_plank.name = "BridgePlank"
	_plank.collision_layer = 1
	_plank.collision_mask = 0
	_plank.z_index = 1
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(bridge_plank_width, 10.0)
	cs.shape = rect
	cs.one_way_collision = true
	cs.one_way_collision_margin = 8.0
	_plank.add_child(cs)
	var spr := Sprite2D.new()
	spr.name = "BridgeSprite"
	spr.texture = preload("res://assets/props/corpse_bridge.png")
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.position = Vector2(0, 14)
	_plank.add_child(spr)
	add_child(_plank)
	var fy := anchor_y if anchor_y >= 0.0 else global_position.y
	_plank.global_position = Vector2(anchor_x, fy - 10.0)


func _update_plank() -> void:
	if _plank == null:
		return
	var on := _bridge_exists()
	## Beden ölüm sahnesi sürerken köprüye dönüşmüş görünmez; çarpışma hemen kurulur.
	_plank.visible = on and not DeathManager.is_dying
	var cs := _plank.get_child(0) as CollisionShape2D
	if cs:
		cs.set_deferred("disabled", not on)


## Bedenin düşeceği yer (anchor_x): zeminde kurumuş kan izi, boşlukta ucu kanlı kırık taş diş.
## Dikenden oraya seyrek damlalar gider; altında zemin olmayan damla çizilmez.
func _build_marker() -> void:
	_marker = Node2D.new()
	_marker.name = "LandingMarker"
	_marker.z_index = 2
	_marker.draw.connect(_draw_marker)
	add_child(_marker)
	## Zemin sorgusu ilk fizik karesinden önce boş döner.
	await get_tree().physics_frame
	if is_inside_tree():
		_marker.queue_redraw()


func _has_floor(local_x: float, dy: float) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = global_position + Vector2(local_x, dy + 6.0)
	q.collision_mask = 1
	return not get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()


func _draw_marker() -> void:
	var dx := roundf(anchor_x - global_position.x)
	var floor_y := anchor_y if anchor_y >= 0.0 else surface_y
	var dy := roundf(floor_y - global_position.y)
	if _has_floor(dx, dy):
		for r: Rect2 in STAIN_DARK:
			_marker.draw_rect(Rect2(r.position + Vector2(dx, dy), r.size), Palette.DARK_RED)
		for r: Rect2 in STAIN_LIGHT:
			_marker.draw_rect(Rect2(r.position + Vector2(dx, dy), r.size), Palette.CRIMSON)
	else:
		for row in TOOTH_HALF.size():
			var half: float = TOOTH_HALF[row]
			var y := dy + 14.0 + row * 3.0
			_marker.draw_rect(Rect2(dx - half, y, half * 2.0 + 1.0, 3.0), Palette.DEEP_STONE)
			_marker.draw_rect(Rect2(dx - half, y, maxf(1.0, half), 3.0), Palette.STONE)
			if row < 4:
				_marker.draw_rect(Rect2(dx - minf(half, 1.0), y, 2.0, 3.0), Palette.CRIMSON)
	if absf(dx) <= 40.0:
		return
	var dir := signf(dx)
	var n := 0
	var x := 16.0
	while x < absf(dx) - 26.0:
		if _has_floor(x * dir, dy):
			_marker.draw_rect(Rect2(x * dir, dy + float(n % 3), 2.0 + float(n % 2), 1.0), Palette.CRIMSON if n % 3 == 0 else Palette.DARK_RED)
		x += DROP_STEPS[n % DROP_STEPS.size()]
		n += 1


func is_striking() -> bool:
	return _strike_on and _dying_walk


func _begin_strike(player: Node2D) -> void:
	_strike_on = true
	_victim = player
	_strike_ext = 0.0
	var tw := _strike.create_tween()
	tw.tween_property(self, "_strike_ext", 1.0, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_spawn_blood(player.global_position + Vector2(0, -16))
	AudioManager.play_sfx(&"sword_hit")
	AudioManager.play_sfx(&"hurt")
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.35)


func _end_strike() -> void:
	_strike_on = false
	_victim = null
	_strike_ext = 0.0
	_strike.queue_redraw()


func _spawn_blood(at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.add_to_group(BLOOD_GROUP)
	p.one_shot = true
	p.amount = 26
	p.lifetime = 0.6
	p.explosiveness = 0.95
	p.direction = Vector2(0, -1)
	p.spread = 75.0
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 150.0
	p.gravity = Vector2(0, 420)
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = Color(0.8, 0.12, 0.2, 1.0)
	p.z_index = 5
	get_parent().add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(0.9).timeout.connect(p.queue_free)


## Takip eden kırmızı çizgi ve çıkan üçgen dikenler kaldırıldı; Strike düğümü uyumluluk için kalır.
func _draw_strike() -> void:
	pass


func _draw_spikes(_at: Vector2, _ext: float) -> void:
	pass


func _process(delta: float) -> void:
	if _strike_on:
		if is_striking():
			_strike.queue_redraw()
		else:
			_end_strike()
	_marker_poll += delta
	if _marker_poll < 0.5 or _marker == null:
		return
	_marker_poll = 0.0
	sync_from_state()


func sync_from_state() -> void:
	if _strike_on and not is_striking():
		_end_strike()
	_update_plank()
	var done := _occupied()
	if not done and hold_corpse:
		done = _bridge_exists()
	_marker.visible = not done


## AN2-001: plakalı dikende yalnız plakanın ŞU AN basılı olması (is_live) yeniden ölümü reddeder.
## Ceset sınırı (_trim_excess) plakadaki bedeni başka odada kırparsa bulmaca "çözülü" kalsa da
## oyuncu yeniden ölüp plakayı doldurabilir (EchoTrial hold_live / sarnıç tahliyesi kilitlenmez).
## Köprü (hold_corpse) ve plakasız dikenlerde çözülmüş hal yeterli.
func _occupied() -> bool:
	if puzzle_hint == &"":
		return false
	if PuzzleManager.is_live(puzzle_hint):
		return true
	if not PuzzleManager.is_solved(puzzle_hint):
		## Plakasız diken (lanet bulutu): çözüm kaydı yok, oradaki beden işi görüyor.
		return not hold_corpse and not _has_matching_plate() and _body_at_anchor()
	return hold_corpse or not _has_matching_plate()


func _body_at_anchor() -> bool:
	if not is_inside_tree():
		return false
	for c in get_tree().get_nodes_in_group("corpse"):
		var body := c as Node2D
		if body and body.is_visible_in_tree() and not body.is_queued_for_deletion() and absf(body.global_position.x - anchor_x) <= 48.0:
			return true
	return false


func _has_matching_plate() -> bool:
	if not is_inside_tree():
		return false
	for p in get_tree().get_nodes_in_group("pressure_plate"):
		if "puzzle_id" in p and p.get("puzzle_id") == puzzle_hint:
			return true
	return false


## Yeni hayatta ilk dokunuş yine uyarır.
func _disarm() -> void:
	_armed = false
	if is_instance_valid(_strike):
		_strike.queue_redraw()


func on_interact(by: Node) -> void:
	if DeathManager.is_dying or _dying_walk:
		return
	if _occupied():
		DialogueManager.say("Noroi", solved_line)
		return
	if hold_corpse and _bridge_exists():
		DialogueManager.say("Noroi", solved_line)
		return
	if not _armed:
		_armed = true
		_strike.queue_redraw()
		AudioManager.play_sfx(&"curse_whisper")
		## Ölüm uyarısı HER ilk dokunuşta, her odada söylenir (sebepsiz ölüm olmasın).
		## Yalnız süs cümlesi kayıt başına bir kezdir.
		if DialogueData.death_count() <= 0:
			DialogueManager.say("Noroi", "Diken elime uzandı. " + DEATH_WARNING)
		else:
			if not bool(GameState.player_progress_knowledge.get("blood_thorn_seen", false)):
				GameState.player_progress_knowledge["blood_thorn_seen"] = true
				DialogueManager.say("Noroi", "Kan dikeni. Uçları nabız gibi atıyor.")
			DialogueManager.say("Noroi", done_line if done_flag != &"" and bool(GameState.get_world_flag(done_flag, false)) else body_line)
			DialogueManager.say("Noroi", DEATH_WARNING)
		await DialogueManager.dialogue_finished
		return
	_armed = false
	_dying_walk = true
	var player := by as Node2D
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node2D
	var prev_locked := false
	if player:
		if "_input_locked" in player:
			prev_locked = bool(player.get("_input_locked"))
			player.set("_input_locked", true)
		if "velocity" in player:
			player.set("velocity", Vector2.ZERO)
		_begin_strike(player)
		var tw := player.create_tween()
		tw.tween_interval(STRIKE_HOLD)
		tw.tween_property(player, "global_position:x", anchor_x, DRAG_TIME).set_trans(Tween.TRANS_QUAD)
		await tw.finished
	if not is_inside_tree():
		_end_strike()
		_dying_walk = false
		return
	## Yürüyüş tween'i sırasında başka bir sebeple ölüm/ele geçirilme başladıysa sahte çözüm yazma (FA2-018).
	if DeathManager.is_dying or CurseManager.possessing:
		_end_strike()
		_dying_walk = false
		if player != null and is_instance_valid(player) and "_input_locked" in player:
			player.set("_input_locked", prev_locked)
		return
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.5)
	if player != null and is_instance_valid(player) and player.has_method("note_safe_floor"):
		## Beden her zaman anchor_x'e düşsün (anchor_y yoksa son güvenli zemin yüksekliği).
		var fy := anchor_y
		if fy < 0.0:
			fy = player.get_last_safe_floor_pos().y if player.has_method("get_last_safe_floor_pos") else player.global_position.y
		player.note_safe_floor(Vector2(anchor_x, fy))
	var before := _corpse_ids()
	_end_strike()
	DeathManager.request_death(&"thorn")
	_dying_walk = false
	if not DeathManager.is_dying and player != null and is_instance_valid(player) and "_input_locked" in player:
		player.set("_input_locked", prev_locked)
	if DeathManager.is_dying:
		var changed := false
		for pid in solve_on_death:
			if not PuzzleManager.is_solved(StringName(pid)):
				PuzzleManager.mark_solved(StringName(pid))
				changed = true
		if changed:
			SaveManager.save_game()
	if hold_corpse:
		_hold_new_corpse(before)


## Geçiş bulmacası (puzzle_hint) çözüldüyse köprü kalıcıdır: ceset sınırı başka odadaki köprü
## bedenini kırpsa bile karşı yakadan dönüş yolu kapanmaz (ör. Ayna Labirenti, tapınak tarafı).
func _bridge_exists() -> bool:
	if hold_corpse and bridge_plank_width > 0.0 and puzzle_hint != &"" and PuzzleManager.is_solved(puzzle_hint):
		return true
	var corpses: Array = GameState.world_memory_state.get("corpses", [])
	var room := String(GameState.character_current_life_knowledge.get("room", ""))
	for c in corpses:
		if String((c as Dictionary).get("anchor_plate", "")) == String(hold_id) and String((c as Dictionary).get("room", room)) == room:
			return true
	return false


func _corpse_ids() -> Array:
	var ids: Array = []
	for c in GameState.world_memory_state.get("corpses", []):
		ids.append(String((c as Dictionary).get("id", "")))
	return ids


## Ölümle YENİ kaydedilen bedeni köprü olarak sabitle (alınamaz; anchor_plate boş olmadığı için plaka hesapları dokunmaz).
## Ölüm reddedildiyse (yeni ceset yok) önceki hiçbir ceset sabitlenmez.
func _hold_new_corpse(ids_before: Array) -> bool:
	var corpses: Array = GameState.world_memory_state.get("corpses", [])
	for i in range(corpses.size() - 1, -1, -1):
		var c: Dictionary = corpses[i]
		if ids_before.has(String(c.get("id", ""))):
			continue
		c["anchored"] = true
		c["anchoring"] = true
		c["anchor_plate"] = String(hold_id)
		c["usable_for_puzzle"] = false
		CorpseManager.rebuild_world_corpses()
		_update_plank()
		return true
	return false
