extends Node
## Merkezi oda geçişi — tek aktif oda (görünür + işlem); kamera sınırı; ceset yenileme.

signal room_changed(from_room: StringName, to_room: StringName)

const InteractGlowScript := preload("res://scripts/world/interact_glow.gd")
const FAST_TRAVEL_CUTSCENE := &"fast_travel"
const AUTOSAVE_MARKERS := [
	preload("res://scripts/world/crossing_zone.gd"),
	preload("res://scripts/world/reach_marker.gd"),
]

## Sol-alt sanal joystick (x 14..114) arkasında doğmamak için sol sınırdan en az bu kadar içeride doğ.
const LEFT_SPAWN_MIN_X := 150.0

## Kalıcı oda sırası (01..N) ve Türkçe başlıklar — HUD oda başlığı bu tablodan okur.
## Paket B (Dalga 1A): 47 → 36 oda; Dalga 2A: 36 → 31 oda (30 ana yol + 1 gizli yan oda).
## Emekli odalar RETIRED_ROOM_FALLBACK ile eski kayıtlarda yönlendirilir.
const ROOM_ORDER: PackedStringArray = [
	"awakening", "awakening_balcony", "awakening_passage", "awakening_vigil", "awakening_s_room",
	"decay_vines", "decay_weight", "decay_greenhouse", "decay_shilda_wall", "decay_garden",
	"library_hall", "library_witness", "library_clockroom", "library_page", "library_forbidden_wing",
	"experiment_cells", "experiment_intake", "experiment_circuit", "experiment_authority", "experiment_quarantine",
	"mirrors_reverse", "mirrors_gallery", "mirrors_unbroken", "mirrors_labyrinth", "mirrors_shrine", "mirrors_1927",
	"core_threshold", "core_seal_chamber", "core_memory_vault", "core_bloom_garden", "core",
]
## Oyun sırası (PROGRESS_ORDER): 30 ana yol odası (ODA 01..30) + 1 gizli yan oda (merkez kodlu: ODA 01A).
const PROGRESS_ORDER: PackedStringArray = [
	"awakening", "awakening_balcony", "awakening_passage", "awakening_vigil", "awakening_s_room",
	"decay_vines", "decay_weight", "decay_greenhouse", "decay_shilda_wall", "decay_garden",
	"library_hall", "library_witness", "library_clockroom", "library_page", "library_forbidden_wing",
	"experiment_cells", "experiment_intake", "experiment_circuit", "experiment_authority", "experiment_quarantine",
	"mirrors_reverse", "mirrors_gallery", "mirrors_unbroken", "mirrors_labyrinth", "mirrors_shrine", "mirrors_1927",
	"core_threshold", "core_seal_chamber", "core_memory_vault", "core_bloom_garden", "core",
]
## Ana yolun dışındaki (çıkmaz) yan odalar → bağlı oldukları ana yol odası. İlerleme derinliği hesabında
## yan oda, merkez odasıyla aynı derinlikte sayılır (yan odada kayıt, ilerideki kapıları çözülmüş saymaz).
const SIDE_ROOM_HUB := {
	"awakening_s_room": "awakening",
}
## Emekli (kaldırılmış) oda → yerine geçen oda. Eski kayıt ve eski kapı hedefleri buraya yönlenir.
const RETIRED_ROOM_FALLBACK := {
	"awakening_seal": "awakening_passage",
	"awakening_bellroom": "awakening_vigil",
	"awakening_crypt": "awakening_balcony",
	"decay_catacombs": "decay_vines",
	"decay_cistern": "decay_weight",
	"decay_rootworks": "decay_garden",
	"library_upper_stacks": "library_page",
	"library_archive_vault": "library_forbidden_wing",
	"library_reading_cell": "library_forbidden_wing",
	"experiment_twin_lab": "experiment_circuit",
	"experiment_core_conduit": "experiment_quarantine",
	"experiment_observation": "experiment_authority",
	"mirrors_dual": "mirrors_reverse",
	"mirrors_inverse_hall": "mirrors_labyrinth",
	"core_last_record": "core_memory_vault",
	"core_ascent": "core_threshold",
}
const ROOM_TITLES_TR := {
	"awakening": "Uyanış", "awakening_balcony": "Gözlem Balkonu",
	"awakening_passage": "Kırık Geçit", "awakening_vigil": "Nöbet Odası", "awakening_s_room": "S.'nin Odası",
	"decay_vines": "Sarmaşık Yolu", "decay_weight": "Ağırlık Salonu", "decay_greenhouse": "Sera", "decay_garden": "Solmuş Bahçe",
	"decay_shilda_wall": "Çatlak Duvar",
	"library_hall": "Hafıza Kütüphanesi", "library_witness": "Üç Tanık", "library_clockroom": "Saatler Odası", "library_page": "Unutulmuş Sayfa",
	"library_forbidden_wing": "Yasak Kanat",
	"experiment_cells": "Gözlem Hücreleri", "experiment_intake": "Kabul Odası", "experiment_circuit": "Yankı Devresi", "experiment_authority": "Yetki Masası",
	"experiment_quarantine": "Karantina Mahzeni",
	"mirrors_reverse": "Ayna Geçidi", "mirrors_gallery": "Bedenler Galerisi", "mirrors_unbroken": "Kırılmayan Ayna",
	"mirrors_labyrinth": "Yansıma Labirenti", "mirrors_shrine": "Ayna Tapınağı", "mirrors_1927": "1927 Gecesi",
	"core_threshold": "Son Eşik", "core_seal_chamber": "Mühür Odası", "core_memory_vault": "Hafıza Kasası",
	"core_bloom_garden": "Çiçek Bahçesi", "core": "Çekirdek",
}

## Oda meta: bounds, isimli spawn, checkpoint (spawn yoksa), atmosfer klasörü, sahne kökü.
var _rooms: Dictionary = {} ## StringName -> { root, bounds, spawns, checkpoint, checkpoint_room, atmosphere_bg }

var _current: StringName = &""
## Kapı ve hızlı seyahat aynı geçiş kilidini, dolayısıyla tek tween ve perdeyi paylaşır.
var _travel_gen: int = 0
var _travel_tween: Tween
var _travel_fade: CanvasLayer
var _travel_door: Node
var _travel_player: WeakRef
var _travel_source: StringName = &""


func _ready() -> void:
	## main.tscn odaları zaten instance eder; çift yükleme yok.
	## Etkileşilebilir her nesneye (sonradan eklenenler dahil) parlayan hale tak.
	get_tree().node_added.connect(_on_node_added)
	_connect_travel_interrupts.call_deferred()


func _connect_travel_interrupts() -> void:
	if not DeathManager.death_started.is_connected(cancel_travel):
		DeathManager.death_started.connect(cancel_travel)
	if not CurseManager.possession_started.is_connected(cancel_travel):
		CurseManager.possession_started.connect(cancel_travel)


func _on_node_added(n: Node) -> void:
	if n.has_method("sync_from_state"):
		n.add_to_group("state_sync")
	if n is Area2D and n.get_script() in AUTOSAVE_MARKERS:
		n.add_to_group("autosave_marker")
	if n is Node2D and n.has_method("on_interact"):
		call_deferred("_attach_glow", n)


## Tipsiz parametre: ertelenmiş çağrıdan önce silinen düğümde motor hatası vermesin.
func _attach_glow(n) -> void:
	if is_instance_valid(n) and n is Node2D:
		InteractGlowScript.attach_to(n as Node2D)


func register_room(
		room_id: StringName,
		root: Node2D,
		bounds: Rect2,
		spawns: Dictionary = {},
		checkpoint: Vector2 = Vector2.ZERO,
		checkpoint_room: StringName = &"",
		atmosphere_bg: String = ""
	) -> void:
	if root == null:
		push_warning("RoomManager.register_room: root null for %s" % String(room_id))
		return
	var cp_room := checkpoint_room if checkpoint_room != &"" else room_id
	var entry := {
		"root": root,
		"bounds": bounds,
		"spawns": spawns,
		"checkpoint": checkpoint,
		"checkpoint_room": cp_room,
		"atmosphere_bg": atmosphere_bg,
	}
	_rooms[room_id] = entry


func has_room(room_id: StringName) -> bool:
	return _rooms.has(room_id)


func get_active_room_id() -> StringName:
	return _current


func get_active_room_root() -> Node2D:
	var entry: Variant = _rooms.get(_current, null)
	if entry == null:
		return null
	return (entry as Dictionary).get("root") as Node2D


func get_active_room_bounds() -> Rect2:
	var b := get_room_bounds(_current)
	if b.size.x <= 0.0 or b.size.y <= 0.0:
		return Rect2(0, 0, 640.0, 360.0)
	return b


## Emekli oda id'sini yerine geçen odaya çevirir (zincirleme güvenli); emekli değilse aynen döner.
func resolve_room_id(room_id: StringName) -> StringName:
	var rid := String(room_id)
	var guard := 0
	while RETIRED_ROOM_FALLBACK.has(rid) and guard < 8:
		rid = String(RETIRED_ROOM_FALLBACK[rid])
		guard += 1
	return StringName(rid)


func is_retired_room(room_id: Variant) -> bool:
	return RETIRED_ROOM_FALLBACK.has(String(room_id))


## Emekli bir odayı hedefleyen geçiş (eski kayıt / eski hızlı yolculuk) için gerçek hedef + spawn:
## RETIRED_ROOM_FALLBACK. Spawn: hedefte "from_<çıkış>" varsa o, yoksa "from_<emekli>", yoksa varsayılan.
## (Dalga 1A geçici RETIRED_DOOR_BRIDGE kaldırıldı: 31 aktif odanın tüm kapıları doğrudan aktif odalara bağlı.)
func _bridge_retired_target(from_room: StringName, target_room: StringName, target_spawn: StringName) -> Array:
	if not RETIRED_ROOM_FALLBACK.has(String(target_room)):
		return [target_room, target_spawn]
	var dest := resolve_room_id(target_room)
	var spawn := &"default"
	var spawns: Dictionary = _rooms.get(dest, {}).get("spawns", {})
	for cand in [StringName("from_%s" % String(from_room)), StringName("from_%s" % String(target_room))]:
		if spawns.has(cand):
			spawn = cand
			break
	return [dest, spawn]


## Oyun sırasındaki konum (0 tabanlı, PROGRESS_ORDER); bilinmeyen oda -1.
func progress_index(room_id: Variant) -> int:
	return PROGRESS_ORDER.find(String(resolve_room_id(StringName(String(room_id)))))


## Ana yol ilerleme derinliği: yan oda merkez odasının derinliğini alır; bilinmeyen oda -1.
func progress_depth(room_id: Variant) -> int:
	var rid := String(resolve_room_id(StringName(String(room_id))))
	return progress_index(String(SIDE_ROOM_HUB.get(rid, rid)))


## Yan oda mı? (SIDE_ROOM_HUB'da kayıtlı çıkmaz yan dallar).
func is_side_room(room_id: Variant) -> bool:
	return SIDE_ROOM_HUB.has(String(room_id))


## Ana yol oda numarası (1..30 — 31 oda eksi 1 yan oda, SIDE_ROOM_HUB dışındakiler); yan oda veya bilinmeyen için 0.
func main_path_number(room_id: Variant) -> int:
	var rid := String(room_id)
	if SIDE_ROOM_HUB.has(rid):
		return 0
	var n := 0
	for p in PROGRESS_ORDER:
		if not SIDE_ROOM_HUB.has(p):
			n += 1
			if p == rid:
				return n
	return 0


## Oyuncuya gösterilen oda kodu: ana yol "01".."30", yan oda "<merkez>A" (ör. "01A"), bilinmeyen "??".
func get_room_code(room_id: Variant) -> String:
	var rid := String(room_id)
	if SIDE_ROOM_HUB.has(rid):
		var hub := String(SIDE_ROOM_HUB[rid])
		var hub_num := main_path_number(hub)
		if hub_num <= 0:
			return "??"
		var branch_idx := 0
		for p in PROGRESS_ORDER:
			if p == rid:
				break
			if String(SIDE_ROOM_HUB.get(p, "")) == hub:
				branch_idx += 1
		return "%02d%s" % [hub_num, char(65 + branch_idx)]
	var num := main_path_number(rid)
	return "??" if num <= 0 else "%02d" % num


## "ODA 01 · Uyanış" (ana yol 01..30) veya "ODA 01A · S.'nin Odası" (yan dal); bilinmeyen "ODA ?? · <id>".
func get_room_number_and_title(room_id: StringName) -> String:
	var code := get_room_code(room_id)
	var title := String(ROOM_TITLES_TR.get(String(room_id), String(room_id).replace("_", " ").capitalize()))
	return "ODA %s · %s" % [code, title]


## Sol joystick arkasında doğmayı önler (yalnız sol sınıra yakın doğuşlar sağa kayar).
func _clear_of_joystick(pos: Vector2, bounds: Rect2) -> Vector2:
	var min_x := bounds.position.x + LEFT_SPAWN_MIN_X
	if pos.x < min_x and bounds.size.x > LEFT_SPAWN_MIN_X * 2.0:
		pos.x = min_x
	return pos


## Odanın varsayılan kontrol noktası (kayıttaki koordinat bozuksa güvenli konum). Oda bilinmiyorsa DEFAULT_CHECKPOINT.
func get_room_default_checkpoint(room_id: StringName) -> Vector2:
	var e: Variant = _rooms.get(room_id, null)
	if e == null:
		return GameState.DEFAULT_CHECKPOINT
	var cp: Variant = e.get("checkpoint", Vector2.ZERO)
	if cp is Vector2 and cp != Vector2.ZERO:
		return cp
	var bounds: Rect2 = e["bounds"] as Rect2
	return Vector2(bounds.position.x + bounds.size.x * 0.5, 288.0)


func get_room_bounds(room_id: StringName) -> Rect2:
	var e: Variant = _rooms.get(room_id, null)
	if e == null:
		return Rect2()
	return e["bounds"] as Rect2


## Kapı geçişini autoload üzerinde yürüt — kaynak odanın PROCESS_MODE_DISABLED oluşu await'i dondurmasın.
func run_door_travel(door: Node, player: Node2D, fade: CanvasLayer, rect: ColorRect) -> void:
	await _run_door_travel(door, player, fade, rect)


func _run_door_travel(door: Node, player: Node2D, fade: CanvasLayer, rect: ColorRect) -> void:
	var DoorScript = load("res://scripts/world/room_transition.gd")
	var tree := get_tree()
	var gen := _travel_gen
	var deaths_before := int(GameState.player_progress_knowledge.get("deaths", 0))
	if _travel_tween != null:
		if is_instance_valid(fade) and fade != _travel_fade:
			if fade.get_parent() != null:
				fade.get_parent().remove_child(fade)
			fade.queue_free()
		return
	## room_transition._travel kapıyı devretmeden önce legacy kilidini kendisi açar.
	var owns_legacy: bool = is_instance_valid(door) and "_in_travel" in door and door._in_travel
	_travel_source = UiGate.LEGACY_CUTSCENE if owns_legacy else &""
	_travel_fade = fade
	_travel_door = door
	_travel_player = weakref(player) if is_instance_valid(player) else null
	if tree == null or not is_instance_valid(door) or not is_instance_valid(rect):
		cancel_travel()
		return
	if not _travel_valid(gen, deaths_before):
		return
	var walk_time: float = float(DoorScript.WALK_TIME)
	var fade_out: float = float(DoorScript.FADE_OUT)
	var fade_in: float = float(DoorScript.FADE_IN)
	var from_room := _current
	var target_room: StringName = door.target_room_id
	var target_spawn: StringName = door.target_spawn_id
	var face_key := from_room
	if is_retired_room(target_room):
		face_key = target_room ## varış odasındaki kapı hâlâ emekli odayı gösteriyor
		var bridged := _bridge_retired_target(from_room, target_room, target_spawn)
		target_room = bridged[0]
		target_spawn = bridged[1]
	var door_x: float = (door as Node2D).global_position.x if door is Node2D else 0.0
	var tw := tree.create_tween()
	_travel_tween = tw
	if is_instance_valid(player):
		if player is CharacterBody2D:
			(player as CharacterBody2D).velocity = Vector2.ZERO
		var walk := absf(door_x - player.global_position.x) > 2.0
		if walk and player.has_method("face_direction"):
			player.face_direction(door_x - player.global_position.x)
		if walk and "scripted_walk" in player:
			player.set("scripted_walk", true)
		tw.tween_method(_walk_step.bind(gen, deaths_before), player.global_position.x, door_x, walk_time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_callback(_end_walk.bind(_travel_player))
		tw.tween_property(player, "modulate", Color(0.35, 0.28, 0.42, 1.0), fade_out)
		if is_instance_valid(rect):
			tw.parallel().tween_property(rect, "color:a", 1.0, fade_out)
	elif is_instance_valid(rect):
		tw.tween_property(rect, "color:a", 1.0, fade_out)
	if not await _wait_travel_tween(gen, deaths_before):
		return
	enter_room(target_room, target_spawn)
	if not _travel_valid(gen, deaths_before):
		return
	if is_instance_valid(player):
		_face_from_arrival_door(player, face_key)
		player.modulate = Color.WHITE
		if player is CharacterBody2D:
			(player as CharacterBody2D).velocity = Vector2.ZERO
	await tree.process_frame
	if not _travel_valid(gen, deaths_before):
		return
	if not is_instance_valid(rect):
		cancel_travel()
		return
	_travel_tween = tree.create_tween()
	_travel_tween.tween_property(rect, "color:a", 0.0, fade_in)
	if not await _wait_travel_tween(gen, deaths_before):
		return
	_finish_travel()


## process_frame sonrası gelen kesinti de aynı karedeki konum yazımını engeller.
func _walk_step(x: float, gen: int, deaths_before: int) -> void:
	if _travel_valid(gen, deaths_before):
		var player: Node2D = _travel_player.get_ref()
		player.global_position.x = x


func _end_walk(player_ref: WeakRef) -> void:
	var player: Node = player_ref.get_ref()
	if is_instance_valid(player) and "scripted_walk" in player:
		player.set("scripted_walk", false)


func _face_from_arrival_door(player: Node2D, from_room: StringName) -> void:
	if not player.has_method("face_direction"):
		return
	# Uzak veya tek yönlü bir bağlantıdaki kapı, doğuş yönünü belirlemesin.
	var nearest_distance := 144.0 * 144.0
	var arrival: Node2D
	for door in get_tree().get_nodes_in_group("room_door"):
		if not door.is_visible_in_tree() or door.target_room_id != from_room:
			continue
		var distance := player.global_position.distance_squared_to(door.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			arrival = door
	if arrival:
		var dx := player.global_position.x - arrival.global_position.x
		if absf(dx) > 2.0:
			player.face_direction(dx)


## kill() finished sinyali yaymaz. Bekleyen çağıran iptalde de dönebilsin;
## her karede, hareketten önce sayaç ve diğer sinematikleri denetle.
func _wait_travel_tween(gen: int, deaths_before: int) -> bool:
	while _travel_tween.is_running():
		await get_tree().process_frame
		if not _travel_valid(gen, deaths_before):
			return false
	return true


func _travel_valid(gen: int, deaths_before: int) -> bool:
	if gen != _travel_gen:
		return false
	if DeathManager.is_dying or CurseManager.possessing or UiGate.is_ending() \
			or int(GameState.player_progress_knowledge.get("deaths", 0)) != deaths_before \
			or UiGate.has_other_cutscene(_travel_source) \
			or (_travel_player != null and not is_instance_valid(_travel_player.get_ref())):
		cancel_travel()
		return false
	return true


func cancel_travel(_reason: StringName = &"", reset: bool = false) -> void:
	var active := _travel_tween != null or _travel_fade != null or _travel_door != null or _travel_source != &""
	if not active and not reset:
		return
	if _travel_player != null:
		var player: Node2D = _travel_player.get_ref()
		if is_instance_valid(player):
			player.modulate = Color.WHITE
			_end_walk(_travel_player)
	if active:
		MobileInputManager.clear_held_inputs()
	_finish_travel(reset)


func _finish_travel(reset: bool = false) -> void:
	_travel_gen += 1
	if _travel_tween != null and _travel_tween.is_valid():
		_travel_tween.kill()
	_travel_tween = null
	if is_instance_valid(_travel_fade):
		if _travel_fade.get_parent() != null:
			_travel_fade.get_parent().remove_child(_travel_fade)
		_travel_fade.queue_free()
	_travel_fade = null
	if is_instance_valid(_travel_door) and _travel_door.has_method("finish_travel_flags"):
		_travel_door.finish_travel_flags()
	_travel_door = null
	_travel_player = null
	var source := _travel_source
	_travel_source = &""
	var DoorScript = load("res://scripts/world/room_transition.gd")
	## Kapı betiği legacy anahtarını da siler. Hızlı seyahatte o anahtar başka bir sahnenindir.
	var keep_legacy := not reset and source == FAST_TRAVEL_CUTSCENE and UiGate.has_cutscene_source(UiGate.LEGACY_CUTSCENE)
	if reset or source != &"" or DoorScript.is_transitioning():
		DoorScript.reset_transition_lock()
	if keep_legacy:
		UiGate.set_cutscene(true)
	if reset or source == FAST_TRAVEL_CUTSCENE:
		UiGate.pop_cutscene(FAST_TRAVEL_CUTSCENE)


## Hızlı seyahat (defter haritası): boş dönerse gidilebilir, değilse oyuncuya gösterilecek neden.
func fast_travel_block_reason(room_id: StringName) -> String:
	room_id = resolve_room_id(room_id)
	if room_id == _current:
		return "Zaten buradasın."
	if not _rooms.has(room_id):
		return "Bu odaya yol yok."
	var visited: Array = GameState.player_progress_knowledge.get("rooms_visited", [])
	if not visited.has(String(room_id)):
		return "Bu odayı henüz görmedin."
	var DoorScript = load("res://scripts/world/room_transition.gd")
	if _travel_tween != null or (DoorScript and DoorScript.is_transitioning()):
		return "Geçiş sürüyor."
	if DeathManager.is_dying or UiGate.is_cutscene() or UiGate.is_ending():
		return "Şimdi olmaz."
	for d in get_tree().get_nodes_in_group("core_defense"):
		if d.has_method("is_active") and d.is_active():
			return "Kristali korurken ayrılamam."
	return ""


## Ziyaret edilmiş bir odaya kararma ile ışınlanır (oda girişinde doğar). Engel varsa false.
func fast_travel(room_id: StringName) -> bool:
	room_id = resolve_room_id(room_id)
	if fast_travel_block_reason(room_id) != "":
		return false
	var DoorScript = load("res://scripts/world/room_transition.gd")
	var tree := get_tree()
	var gen := _travel_gen
	var deaths_before := int(GameState.player_progress_knowledge.get("deaths", 0))
	_travel_source = FAST_TRAVEL_CUTSCENE
	DoorScript.begin_transition_lock()
	UiGate.push_cutscene(FAST_TRAVEL_CUTSCENE)
	if not _travel_valid(gen, deaths_before):
		return false
	AudioManager.play_sfx(&"door_open", -6.0)
	var fade := CanvasLayer.new()
	fade.name = "FastTravelFade"
	fade.layer = 90
	var rect := ColorRect.new()
	rect.color = Color(0.03, 0.02, 0.04, 0.0)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	fade.add_child(rect)
	_travel_fade = fade
	tree.root.add_child(fade)
	_travel_tween = tree.create_tween()
	_travel_tween.tween_property(rect, "color:a", 1.0, float(DoorScript.FADE_OUT) * 1.4)
	if not await _wait_travel_tween(gen, deaths_before):
		return false
	enter_room(room_id, &"default")
	if not _travel_valid(gen, deaths_before):
		return false
	var player := tree.get_first_node_in_group("player") as Node2D
	if is_instance_valid(player):
		player.modulate = Color.WHITE
		if player is CharacterBody2D:
			(player as CharacterBody2D).velocity = Vector2.ZERO
	await tree.process_frame
	if not _travel_valid(gen, deaths_before):
		return false
	if is_instance_valid(rect):
		_travel_tween = tree.create_tween()
		_travel_tween.tween_property(rect, "color:a", 0.0, float(DoorScript.FADE_IN) * 1.4)
		if not await _wait_travel_tween(gen, deaths_before):
			return false
	_finish_travel()
	return true


## Oyun içi yüklemede gizli odalar da değişir. Yeni kurulan köprüler
## bir sonraki oda girişine dek ortak fizik dünyasına katılmamalı.
func sync_all_rooms() -> void:
	get_tree().call_group("state_sync", "sync_from_state")
	for id in _rooms:
		var room: Variant = _rooms[id]["root"]
		if id != _current and is_instance_valid(room) and room.is_inside_tree():
			_set_room_physics(room, false)


func _sync_room(root: Node) -> void:
	for node in get_tree().get_nodes_in_group("state_sync"):
		if root.is_ancestor_of(node):
			node.sync_from_state()


## Askıdaki bir odanın bulmacası değişirse yalnızca dönüşteki katmanı güncelle.
func set_room_layer(body: CollisionObject2D, layer: int) -> void:
	if body.has_meta("room_physics_suspended"):
		body.set_meta("room_saved_layer", layer)
		body.collision_layer = 0
	else:
		body.collision_layer = layer


func enter_room(room_id: StringName, spawn_id: StringName = &"default", apply_room_checkpoint: bool = true) -> void:
	if is_retired_room(room_id):
		var bridged := _bridge_retired_target(_current, room_id, spawn_id)
		room_id = bridged[0]
		spawn_id = bridged[1]
	if not _rooms.has(room_id):
		push_warning("RoomManager.enter_room: unknown room %s" % String(room_id))
		return
	var from_id := _current
	var inv_player := get_tree().get_first_node_in_group("player")
	if inv_player and "invert_x" in inv_player:
		inv_player.set("invert_x", false)
	## Oda değişti: eski "Kaydet ve Çık" konumu artık geçersiz.
	GameState.character_current_life_knowledge.erase("resume")
	_deactivate_all_rooms()
	_current = room_id
	var entry: Dictionary = _rooms[room_id]
	var bounds: Rect2 = entry["bounds"]
	var spawns: Dictionary = entry["spawns"]
	var spawn_pos: Vector2
	if spawn_id == &"checkpoint":
		spawn_pos = GameState.get_checkpoint()
	else:
		spawn_pos = spawns.get(spawn_id, Vector2.ZERO) as Vector2
		if spawn_pos == Vector2.ZERO:
			spawn_pos = entry["checkpoint"] as Vector2
		if spawn_pos == Vector2.ZERO:
			spawn_pos = Vector2(bounds.position.x + bounds.size.x * 0.5, 288.0)
	spawn_pos = _clear_of_joystick(spawn_pos, bounds)
	## Önce oyuncuyu hedef konuma taşı ve fizik sunucusuyla eşitle; sonra yeni odanın
	## Area2D/çarpışmalarını aç ki önceki odadaki X koordinatıyla sahte tetiklenme olmasın.
	_teleport_player_for_room(spawn_pos)

	var root: Node2D = entry["root"]
	if root:
		root.visible = true
		root.process_mode = Node.PROCESS_MODE_INHERIT
		_set_room_physics(root, true)
		_set_room_canvas_layers(root, true)
		_sync_room(root)
		_setup_m3_mechanics(room_id, root)
		SoulManager.ensure_room(room_id, root)

	GameState.character_current_life_knowledge["spawn_id"] = spawn_id
	GameState.mark_room_visited(room_id)
	if room_id == &"core_threshold":
		GameState.set_story_flag(&"core_access_granted")

	# F27: Gothic Region Title Cards & regions_visited
	var region := String(room_id).get_slice("_", 0)
	## P1-5: bozuk kayıtta liste olmayabilir — her zaman String dizisine çevir (çökme yok).
	var visited_regions: Array = SaveManager.string_array(GameState.world_memory_state.get("regions_visited", []))
	if not visited_regions.has(region):
		visited_regions.append(region)
		GameState.world_memory_state["regions_visited"] = visited_regions
		var disc_reg: Array = SaveManager.string_array(GameState.player_progress_knowledge.get("discovered_regions", []))
		if not disc_reg.has(region):
			disc_reg.append(region)
			GameState.player_progress_knowledge["discovered_regions"] = disc_reg
		var card = get_tree().get_first_node_in_group("region_title_card")
		if card and card.has_method("show_region_title"):
			card.show_region_title(region)
		elif ResourceLoader.exists("res://scripts/ui/region_title_card.gd"):
			var card_cls = load("res://scripts/ui/region_title_card.gd")
			if card_cls and card_cls.has_method("show_region_title"):
				card_cls.show_region_title(region)

	if apply_room_checkpoint:
		var cp: Vector2 = entry["checkpoint"] as Vector2
		var cp_room: StringName = entry["checkpoint_room"] as StringName
		if cp != Vector2.ZERO:
			GameState.set_checkpoint(cp, cp_room)

	_apply_camera(bounds)

	CorpseManager.rebuild_world_corpses()
	if from_id != &"" and from_id != room_id:
		room_changed.emit(from_id, room_id)
	SaveManager.request_resume_save()


func _deactivate_all_rooms() -> void:
	for k in _rooms.keys():
		var entry: Dictionary = _rooms[k]
		## Serbest bırakılmış kök (sahne değişimi / test teardown) üzerinde `as` dönüşümü hata verir.
		var raw: Variant = entry.get("root")
		if not is_instance_valid(raw) or not (raw is Node2D):
			continue
		var root: Node2D = raw
		root.visible = false
		root.process_mode = Node.PROCESS_MODE_DISABLED
		_set_room_physics(root, false)
		_set_room_canvas_layers(root, false)


func apply_initial_room(room_id: StringName, spawn_id: StringName = &"default", teleport_to_spawn: bool = true) -> void:
	## İlk yüklemede sinyal dökme — sadece durum kur. Kayıt yüklendiyse teleport false (konum zaten cp).
	room_id = resolve_room_id(room_id)
	if not _rooms.has(room_id):
		push_warning("RoomManager.apply_initial_room: unknown %s" % String(room_id))
		return
	## Eski kayıt emekli bir odadaydı (SaveManager göçü): eski koordinat yeni odada anlamsız -> oda varsayılanı.
	var life: Dictionary = GameState.character_current_life_knowledge
	if bool(life.get("retired_room_migrated", false)):
		life.erase("retired_room_migrated")
		GameState.set_checkpoint(get_room_default_checkpoint(room_id), room_id)
	_deactivate_all_rooms()
	_current = room_id
	GameState.character_current_life_knowledge["room"] = room_id
	var visited: Array = GameState.player_progress_knowledge.get("rooms_visited", [])
	if room_id != &"awakening" or not visited.has("awakening"):
		GameState.mark_room_visited(room_id)
	var entry: Dictionary = _rooms[room_id]
	var bounds: Rect2 = entry["bounds"]
	if teleport_to_spawn:
		var spawns: Dictionary = entry["spawns"]
		var spawn_pos: Vector2
		var resume: Variant = SaveManager.take_resume_point(room_id) if spawn_id == &"checkpoint" else null
		if resume is Vector2 and bounds.grow(8.0).has_point(resume):
			spawn_pos = resume ## Kaydet ve Çık → Devam et: tam kaldığı yer.
		else:
			if spawn_id == &"checkpoint":
				spawn_pos = GameState.get_checkpoint()
			else:
				spawn_pos = spawns.get(spawn_id, Vector2.ZERO) as Vector2
				if spawn_pos == Vector2.ZERO:
					spawn_pos = entry["checkpoint"] as Vector2
				if spawn_pos == Vector2.ZERO:
					spawn_pos = Vector2(bounds.position.x + bounds.size.x * 0.5, 288.0)
			spawn_pos = _clear_of_joystick(spawn_pos, bounds)
		_teleport_player_for_room(spawn_pos)

	var root: Node2D = entry["root"]
	if root:
		root.visible = true
		root.process_mode = Node.PROCESS_MODE_INHERIT
		_set_room_physics(root, true)
		_set_room_canvas_layers(root, true)
		_sync_room(root)
		_setup_m3_mechanics(room_id, root)
		SoulManager.ensure_room(room_id, root)

	_apply_camera(bounds)

	SaveManager.sync_retired_commit()
	CorpseManager.rebuild_world_corpses()


func _teleport_player_for_room(spawn_pos: Vector2) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	player.global_position = spawn_pos
	player.force_update_transform()
	if player is PhysicsBody2D:
		PhysicsServer2D.body_set_state((player as PhysicsBody2D).get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	if player.has_method("note_safe_floor"):
		player.note_safe_floor(spawn_pos)
	if player is CharacterBody2D:
		(player as CharacterBody2D).velocity = Vector2.ZERO


func _apply_camera(bounds: Rect2) -> void:
	var cam := get_tree().get_first_node_in_group("follow_camera") as Camera2D
	if cam == null:
		return
	## focus_pulse işaretçisi Main'e bağlı. Yalnızca bu geçici işaretçiyi
	## kaldır (ona bağlı tween de sonlanır), ör. ölüm ruhunu silme.
	if cam.has_method("clear_focus"):
		var focus: Variant = cam.get("_focus")
		if is_instance_valid(focus) and focus is Marker2D and focus.get_parent() == cam.get_parent() and focus.owner == null:
			var glow := focus.get_child(0) as Sprite2D if focus.get_child_count() else null
			if glow and glow.texture is GradientTexture2D:
				focus.hide()
				focus.queue_free()
		cam.clear_focus()
		cam.set("_trauma", 0.0)
		cam.offset = Vector2.ZERO
	if cam.has_method("set_room_bounds"):
		cam.set_room_bounds(bounds)
	if cam.has_method("snap_to_target"):
		cam.snap_to_target()
	refit_parallax()


## Geniş ekran / zoom-out sonrası parallax katmanlarının tekrar sayısını görünür genişliğe göre ayarla.
func refit_parallax() -> void:
	if not _rooms.has(_current):
		return
	var root: Node2D = _rooms[_current]["root"]
	if root == null:
		return
	var cam := get_tree().get_first_node_in_group("follow_camera") as Camera2D
	var vis := root.get_viewport_rect().size
	if cam:
		vis /= maxf(cam.zoom.x, 0.5)
	var room_w: float = (_rooms[_current]["bounds"] as Rect2).size.x
	for child in root.get_children():
		if child is Parallax2D:
			var px := child as Parallax2D
			var rx := px.repeat_size.x
			if rx <= 0.0:
				continue
			var need := int(ceil((maxf(vis.x, room_w) + vis.x) / rx)) + 1
			px.repeat_times = maxi(px.repeat_times, need)


func _set_room_physics(node: Node, active: bool) -> void:
	# Process mode does not remove static bodies from the physics world.
	# Every room shares coordinates; explicitly isolate inactive geometry/areas.
	if node is CollisionObject2D:
		var object := node as CollisionObject2D
		if not active:
			if not object.has_meta("room_physics_suspended"):
				object.set_meta("room_saved_layer", object.collision_layer)
				object.set_meta("room_saved_mask", object.collision_mask)
				object.set_meta("room_physics_suspended", true)
			object.collision_layer = 0
			object.collision_mask = 0
		elif object.has_meta("room_physics_suspended"):
			var saved_layer: int = int(object.get_meta("room_saved_layer"))
			var saved_mask: int = int(object.get_meta("room_saved_mask"))
			object.collision_layer = saved_layer
			object.collision_mask = saved_mask
			object.remove_meta("room_physics_suspended")
	for child in node.get_children():
		_set_room_physics(child, active)


func _set_room_canvas_layers(node: Node, active: bool) -> void:
	# CanvasLayer is independent of its Node2D parent's visibility/process mode.
	if node is CanvasLayer:
		var canvas := node as CanvasLayer
		if not active:
			if not canvas.has_meta("room_canvas_suspended"):
				canvas.set_meta("room_saved_visible", canvas.visible)
				canvas.set_meta("room_canvas_suspended", true)
			canvas.visible = false
		elif canvas.has_meta("room_canvas_suspended"):
			canvas.visible = bool(canvas.get_meta("room_saved_visible"))
			canvas.remove_meta("room_canvas_suspended")
	for child in node.get_children():
		_set_room_canvas_layers(child, active)


func reset_registry() -> void:
	cancel_travel(&"reset", true)
	_rooms.clear()
	_current = &""


func _setup_m3_mechanics(room_id: StringName, root: Node2D) -> void:
	if root == null or root.has_meta("m3_mechanics_ready"):
		return
	root.set_meta("m3_mechanics_ready", true)

	var rid := String(room_id)

	# 1. Cracked Mirror (F28) Paket B ile kaldırıldı: hızlı seyahat yalnız Günlük -> Harita sekmesinden.

	# 2. Walking Shades setup (F22)
	const WALKING_SHADES := {
		"experiment_cells": [Vector2(422, 288)],
	}
	if WALKING_SHADES.has(rid):
		var walk_scene := load("res://scenes/world/memory_shade_walking.tscn") as PackedScene
		if walk_scene:
			for p in WALKING_SHADES[rid]:
				var shade := walk_scene.instantiate() as CharacterBody2D
				shade.position = p
				root.add_child(shade)

	# 3. Shielded Shades setup (F23)
	const SHIELDED_SHADES := {
		"experiment_cells": [Vector2(788, 288)],
		"experiment_circuit": [Vector2(610, 288)],
		"mirrors_reverse": [Vector2(670, 288)],
	}
	if SHIELDED_SHADES.has(rid):
		var shield_scene := load("res://scenes/world/memory_shade_shielded.tscn") as PackedScene
		if shield_scene:
			for p in SHIELDED_SHADES[rid]:
				var shade := shield_scene.instantiate() as CharacterBody2D
				shade.position = p
				root.add_child(shade)
