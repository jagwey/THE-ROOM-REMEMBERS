extends Node
## Fiziksel cesetler — max 3. Fazlası çiçek/leke/silüete dönüşür.
## Kullanım kancaları: ağırlık (weight), Echo, hikâye.

signal corpses_changed(count: int)
signal trace_added(trace: Dictionary)
## Sınır (MAX_CORPSES) yüzünden eski bir beden izlere dönüştü (yükleme/yeniden kurulumda yayılmaz).
signal corpse_lost_to_limit(trace: Dictionary)

const MAX_CORPSES := 3
const CORPSE_SCENE := preload("res://scenes/world/corpse.tscn")

var _spawned: Array[Node] = []


func _ready() -> void:
	call_deferred("rebuild_world_corpses")


func record_corpse_at(pos: Vector2, reason: StringName = &"unknown") -> String:
	var room: StringName = GameState.character_current_life_knowledge.get("room", &"awakening")
	var corpses: Array = GameState.world_memory_state["corpses"]
	var id := "corpse_%d_%d" % [int(GameState.player_progress_knowledge["deaths"]), Time.get_ticks_msec()]
	pos = _snap_to_ground(pos)
	pos = _spread_from_others(pos, room, reason)
	var facing := 1.0
	var trail: Array = []
	var pl := get_tree().get_first_node_in_group("player")
	if pl and pl.has_method("get_facing"):
		facing = float(pl.get_facing())
	if pl and pl.has_method("get_trail"):
		var bounds: Rect2 = RoomManager.get_room_bounds(room)
		for s in pl.get_trail():
			if s is Array and s.size() >= 4 and (bounds.size.x <= 0.0 or bounds.grow(8.0).has_point(Vector2(float(s[0]), float(s[1])))):
				trail.append(s)
	var has_flower := bool(GameState.character_current_life_knowledge.get("flower_in_hand", false))
	if has_flower:
		GameState.character_current_life_knowledge["flower_in_hand"] = false
		GameState.world_memory_state["flowers_left"] = int(GameState.world_memory_state["flowers_left"]) + 1
	var entry := {
		"id": id,
		"position": {"x": pos.x, "y": pos.y},
		"room": String(room),
		"life_index": int(GameState.player_progress_knowledge["deaths"]),
		"has_flower": has_flower,
		"mourn_flower": false,
		"echo_id": "echo_%s" % id,
		"weight": 1,
		"usable_for_puzzle": true,
		"reason": String(reason),
		"anchored": false,
		"anchoring": false,
		"facing": facing,
		"curse": CurseManager.curse,
		"time_unix": int(Time.get_unix_time_from_system()),
		"trail": trail,
	}
	corpses.append(entry)
	_trim_excess()
	corpses_changed.emit(corpses.size())
	rebuild_world_corpses()
	return id


## Ceset havada/duvarda kalmasın: aşağı ışın (dünya katmanı), cesetler ve oyuncu hariç.
func _snap_to_ground(pos: Vector2) -> Vector2:
	var vp := get_viewport()
	if vp == null or vp.world_2d == null:
		return pos
	var space := vp.world_2d.direct_space_state
	if space == null:
		return pos
	var q := PhysicsRayQueryParameters2D.create(pos + Vector2(0, -6), pos + Vector2(0, 160), 1)
	var ex: Array[RID] = []
	for n in get_tree().get_nodes_in_group("corpse"):
		if n is CollisionObject2D:
			ex.append((n as CollisionObject2D).get_rid())
	var pl := get_tree().get_first_node_in_group("player")
	if pl is CollisionObject2D:
		ex.append((pl as CollisionObject2D).get_rid())
	q.exclude = ex
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return pos
	return Vector2(pos.x, (hit["position"] as Vector2).y)


const STACK_GAP := 18.0


## Aynı yerde ölen bedenler tam üst üste binmesin; kenarda ölen yarı boşlukta kalmasın.
## Diken ve plaka yakınında konum bulmacanın parçasıdır, dokunulmaz.
func _spread_from_others(pos: Vector2, room: StringName, reason: StringName) -> Vector2:
	if reason == &"thorn":
		return pos
	for group_name in [&"blood_thorn", &"pressure_plate"]:
		for n in get_tree().get_nodes_in_group(group_name):
			if n is Node2D and (n as Node2D).is_visible_in_tree() and absf((n as Node2D).global_position.x - pos.x) < 72.0:
				return pos
	for off in [0.0, STACK_GAP, -STACK_GAP, STACK_GAP * 2.0, -STACK_GAP * 2.0]:
		var spot := pos + Vector2(off, 0.0)
		if _body_near(spot, room):
			continue
		if _floor_under(spot + Vector2(-14.0, 0.0)) and _floor_under(spot + Vector2(14.0, 0.0)):
			return spot
	return pos


func _body_near(spot: Vector2, room: StringName) -> bool:
	for c in GameState.world_memory_state["corpses"]:
		if not (c is Dictionary) or String(c.get("room", "")) != String(room):
			continue
		var p: Dictionary = c.get("position", {})
		if absf(float(p.get("x", 0.0)) - spot.x) < STACK_GAP - 2.0 and absf(float(p.get("y", 0.0)) - spot.y) < 12.0:
			return true
	return false


func _floor_under(spot: Vector2) -> bool:
	return absf(_snap_to_ground(spot).y - spot.y) < 3.0 and _snap_to_ground(spot + Vector2(0.0, -4.0)).y > spot.y - 3.0


func record_corpse_at_player() -> String:
	var player := get_tree().get_first_node_in_group("player")
	var pos := Vector2.ZERO
	if player:
		pos = player.global_position
	return record_corpse_at(pos)


const MAX_TRACES_PER_ROOM := 4


func _trim_excess() -> void:
	var corpses: Array = GameState.world_memory_state["corpses"]
	var traces: Array = GameState.world_memory_state["traces"]
	while corpses.size() > MAX_CORPSES:
		var idx := -1
		var active_room := String(RoomManager.get_active_room_id())
		## Yeni bedenin plaka hesabı henüz yapılmadı; yalnız eski bedenlerden yer aç.
		## Lanet bulutunda güvenli yol açan beden, başka seçenek varken silinmez.
		for keep_cloud in [true, false]:
			for i in corpses.size() - 1:
				if not _holds_anchor(corpses, i) and not (keep_cloud and _serves_cloud(corpses[i])):
					idx = i
					break
			if idx >= 0:
				break
		if idx < 0:
			## Tüm eski bedenler bağlıysa önce başka odadaki bir bağlantıdan vazgeç.
			for i in corpses.size() - 1:
				var c: Dictionary = corpses[i]
				if String(c.get("room", active_room)) != active_room:
					idx = i
					break
		if idx < 0:
			# Tüm cesetler plakalarda kilitli/anchored; bulmacayı bozmamak için hepsi korunur
			break
		var old: Dictionary = corpses.pop_at(idx)
		## Sıra son izden ilerler (çiçek → siluet → leke); eski izler silinse de sıra takılmaz.
		var last_kind := String((traces.back() as Dictionary).get("kind", "")) if not traces.is_empty() and traces.back() is Dictionary else ""
		var kind: String = {"flower": "silhouette", "silhouette": "stain"}.get(last_kind, "flower")
		var trace := {
			"kind": kind,
			"from_corpse": old.get("id", ""),
			"position": old.get("position", {"x": 0, "y": 0}),
			"room": old.get("room", "awakening"),
		}
		traces.append(trace)
		_trim_room_traces(traces, String(trace["room"]))
		if kind == "flower" and not (bool(old.get("has_flower", false)) or bool(old.get("mourn_flower", false))):
			GameState.world_memory_state["flowers_left"] = int(GameState.world_memory_state["flowers_left"]) + 1
		trace_added.emit(trace)
		corpse_lost_to_limit.emit(trace)


## Aynı odada izler sınırsız birikip zemini kaplamasın: en eskisi silinir.
func _trim_room_traces(traces: Array, room: String) -> void:
	var mine: Array[int] = []
	for i in traces.size():
		if traces[i] is Dictionary and String((traces[i] as Dictionary).get("room", "")) == room:
			mine.append(i)
	while mine.size() > MAX_TRACES_PER_ROOM:
		traces.remove_at(mine.pop_front())
		for i in mine.size():
			mine[i] -= 1


## Yalnız etkin odadaki bulutlar bilinir; oyuncunun o an kurduğu yol korunur.
func _serves_cloud(corpse: Dictionary) -> bool:
	if String(corpse.get("room", "")) != String(RoomManager.get_active_room_id()):
		return false
	var p: Dictionary = corpse.get("position", {})
	var root := RoomManager.get_active_room_root()
	for cloud in get_tree().get_nodes_in_group("curse_cloud"):
		if not (cloud is Node2D) or (root != null and not root.is_ancestor_of(cloud)):
			continue
		var half := float((cloud.get("size") as Vector2).x) * 0.5
		if absf(float(p.get("x", 0.0)) - (cloud as Node2D).global_position.x) <= half:
			return true
	return false


func _holds_anchor(corpses: Array, index: int) -> bool:
	var corpse: Dictionary = corpses[index]
	if not (bool(corpse.get("anchoring", false)) or bool(corpse.get("anchored", false))):
		return false
	var plate := String(corpse.get("anchor_plate", ""))
	## Eski plaka kayıtlarında puzzle_id, anchor_plate alanına yazılıyordu.
	var legacy_id := plate if bool(corpse.get("usable_for_puzzle", true)) else ""
	var puzzle_id := StringName(String(corpse.get("anchor_puzzle_id", legacy_id)))
	if puzzle_id != &"" and PuzzleManager.is_solved(puzzle_id):
		return false
	if plate != "":
		for j in range(index + 1, corpses.size()):
			var newer: Dictionary = corpses[j]
			if newer.get("room", "") == corpse.get("room", "") and String(newer.get("anchor_plate", "")) == plate \
					and (bool(newer.get("anchoring", false)) or bool(newer.get("anchored", false))):
				return false
	return true


func get_corpses() -> Array:
	return GameState.world_memory_state["corpses"]


func get_traces() -> Array:
	return GameState.world_memory_state["traces"]


func set_corpse_anchored(corpse_id: String, anchored: bool = true) -> void:
	for c in GameState.world_memory_state["corpses"]:
		if c is Dictionary and String(c.get("id", "")) == corpse_id:
			c["anchored"] = anchored
			c["anchoring"] = anchored
			if not anchored:
				c.erase("anchor_plate")
				c.erase("anchor_puzzle_id")
			break
	for node in _spawned:
		if is_instance_valid(node) and "corpse_id" in node and String(node.corpse_id) == corpse_id:
			if node.has_method("set_anchored"):
				node.set_anchored(anchored)
			elif node.has_method("set_anchoring"):
				node.set_anchoring(anchored)
			elif "is_anchored" in node:
				node.is_anchored = anchored


func mark_mourn_flower(corpse_id: String) -> void:
	for c in GameState.world_memory_state["corpses"]:
		if c is Dictionary and String(c.get("id", "")) == corpse_id:
			if not (bool(c.get("has_flower", false)) or bool(c.get("mourn_flower", false))):
				GameState.world_memory_state["flowers_left"] = int(GameState.world_memory_state["flowers_left"]) + 1
			c["mourn_flower"] = true
			break
	for node in _spawned:
		if is_instance_valid(node) and "corpse_id" in node and node.corpse_id == corpse_id:
			node.refresh_flower()
			break


func _find_active_corpses_root() -> Node:
	## Aktif odanın corpses_root'unu seç — gruptaki ilk (çoğunlukla Uyanış) değil.
	var active_id := RoomManager.get_active_room_id()
	var room := String(active_id) if active_id != &"" else String(GameState.character_current_life_knowledge.get("room", &"awakening"))
	var fallback: Node = null
	for n in get_tree().get_nodes_in_group("corpses_root"):
		var room_node := _find_room_ancestor(n)
		if room_node == null:
			## Odaya bağlı olmayan kök (test/ana sahne) yalnız son çare.
			if fallback == null:
				fallback = n
			continue
		var rid: StringName = room_node.get("room_id") if "room_id" in room_node else &""
		if String(rid) == room:
			# Görünmez/disabled odaya ekleme
			if room_node is CanvasItem and not (room_node as CanvasItem).visible:
				continue
			if room_node.process_mode == Node.PROCESS_MODE_DISABLED:
				continue
			return n
	return fallback


func _find_room_ancestor(n: Node) -> Node:
	var p: Node = n
	while p:
		if p.get_script() != null and p.get("room_id") != null:
			return p
		p = p.get_parent()
	return null


func rebuild_world_corpses() -> void:
	for n in _spawned:
		if is_instance_valid(n):
			## Aynı karede yeniden sayılmasın diye önce ağaçtan ayır.
			if n.get_parent():
				n.get_parent().remove_child(n)
			n.queue_free()
	_spawned.clear()

	var root := _find_active_corpses_root()
	if root == null:
		return
	var active_id := RoomManager.get_active_room_id()
	var room := String(active_id) if active_id != &"" else String(GameState.character_current_life_knowledge.get("room", &"awakening"))
	for c in GameState.world_memory_state["corpses"]:
		if not (c is Dictionary):
			continue
		if String(c.get("room", "")) != room:
			continue
		var node: Node = CORPSE_SCENE.instantiate()
		root.add_child(node)
		if node.has_method("setup_from_data"):
			node.setup_from_data(c)
		_spawned.append(node)
	_spawn_traces(root, room)
	for p in get_tree().get_nodes_in_group("pressure_plate"):
		if p.has_method("_recompute"):
			p._recompute()


func _spawn_traces(root: Node, room: String) -> void:
	var script: Script = load("res://scripts/world/trace_marker.gd")
	for t in GameState.world_memory_state["traces"]:
		if not (t is Dictionary):
			continue
		if String(t.get("room", "")) != room:
			continue
		var marker := Area2D.new()
		marker.set_script(script)
		root.add_child(marker)
		if marker.has_method("setup"):
			marker.setup(t)
		_spawned.append(marker)
