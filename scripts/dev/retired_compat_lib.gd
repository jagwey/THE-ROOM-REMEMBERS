extends RefCounted
## Paket B+ (31 oda) emekli mekanik / emekli oda regresyon yardımcıları.
## Eski tek amaçlı denetimler (ascent, backtrack_nooks, echo_trials, memory_fragments, ...) silinmedi;
## bu kütüphane ile "kaldırılan şey aktif odalarda yok + eski kayıt çökmeden göç eder" denetimine dönüştü.
## Bu dosya *_audit.gd değildir; run_audit.sh onu ayrı bir suite olarak çalıştırmaz.

const ACTIVE_ROOM_COUNT := 31

var tree: SceneTree
var tag: String
var failures := 0


func _init(p_tree: SceneTree, p_tag: String) -> void:
	tree = p_tree
	tag = p_tag


func check(ok: bool, label: String) -> void:
	print(tag, " ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func node(path: String) -> Node:
	return tree.root.get_node(path)


## TORIMON_TEST=1 değilse false (çağıran SKIP basıp çıkar).
func is_test_env() -> bool:
	return "qa/" in String(node("SaveManager").SAVE_PATH)


func boot() -> void:
	tree.change_scene_to_file("res://scenes/main/main.tscn")
	await tree.process_frame
	await tree.create_timer(0.4).timeout
	node("DialogueManager").clear()
	node("UiGate").set_story(false)


func active_rooms() -> Array:
	return Array(node("RoomManager").ROOM_ORDER)


func room_root(rid: Variant) -> Node:
	var e: Dictionary = node("RoomManager")._rooms.get(StringName(String(rid)), {})
	return e.get("root") as Node


func _script_file(n: Node) -> String:
	var s: Script = n.get_script()
	return "" if s == null else String(s.resource_path).get_file()


## Kanon: 31 aktif oda kayıtlı.
func check_canon_rooms() -> void:
	var rm := node("RoomManager")
	check(rm.ROOM_ORDER.size() == ACTIVE_ROOM_COUNT, "canon ROOM_ORDER = %d (%d)" % [ACTIVE_ROOM_COUNT, rm.ROOM_ORDER.size()])


## Emekli oda: aktif bir odaya çözülür, ana sahnede yok, enter_room() güvenle yedek odaya iner.
func check_retired_room(rid: String) -> void:
	var rm := node("RoomManager")
	var to := String(rm.resolve_room_id(StringName(rid)))
	check(rm.is_retired_room(rid), "%s is retired" % rid)
	check(to != rid and active_rooms().has(to), "%s resolves to active %s" % [rid, to])
	check(not rm.has_room(StringName(rid)), "%s not instanced in main.tscn" % rid)
	node("DialogueManager").clear()
	node("UiGate").set_story(false)
	rm.enter_room(StringName(rid), &"default")
	await tree.create_timer(0.3).timeout
	check(String(rm.get_active_room_id()) == to, "enter_room(%s) lands in %s (%s)" % [rid, to, rm.get_active_room_id()])


## Eski kayıt: oda/checkpoint emekli odada + ek eski veri; _apply_data çökmeden yedek odaya göçmeli.
func check_old_save(rid: String, extra_puzzles: Array = [], extra_progress: Dictionary = {}, extra_world: Dictionary = {}) -> void:
	var sm := node("SaveManager")
	var rm := node("RoomManager")
	var gs := node("GameState")
	var data: Dictionary = sm._build_data().duplicate(true)
	var life: Dictionary = data["character_current_life_knowledge"]
	life["room"] = rid
	life["checkpoint_room"] = rid
	life["spawn_id"] = "checkpoint"
	var prog: Dictionary = data["player_progress_knowledge"]
	var visited: Array = prog.get("rooms_visited", []) if prog.get("rooms_visited", []) is Array else []
	visited.append(rid)
	prog["rooms_visited"] = visited
	for k in extra_progress:
		prog[k] = extra_progress[k]
	var world: Dictionary = data["world_memory_state"]
	var pz: Dictionary = world.get("puzzles", {}) if world.get("puzzles", {}) is Dictionary else {}
	for p in extra_puzzles:
		pz[String(p)] = true
	world["puzzles"] = pz
	for k in extra_world:
		world[k] = extra_world[k]
	data["version"] = int(sm.SAVE_VERSION)
	node("DialogueManager").clear()
	var ok: bool = sm._apply_data(data, true)
	## main.gd "Devam Et" yolu: göç edilmiş odayı checkpoint ile kur.
	var start := StringName(String(gs.character_current_life_knowledge.get("room", "awakening")))
	if rm.has_room(start):
		rm.apply_initial_room(start, &"checkpoint", true)
	await tree.create_timer(0.4).timeout
	var to := String(rm.resolve_room_id(StringName(rid)))
	var glife: Dictionary = gs.character_current_life_knowledge
	check(ok, "old save in %s applies" % rid)
	check(String(glife.get("room", "")) == to and String(glife.get("checkpoint_room", "")) == to, "old save %s migrated to %s" % [rid, to])
	check(String(rm.get_active_room_id()) == to, "old save %s active room %s (%s)" % [rid, to, rm.get_active_room_id()])
	var vis: Variant = gs.player_progress_knowledge.get("rooms_visited", [])
	check(vis is Array and not (vis as Array).has(rid), "old save rooms_visited no longer lists %s" % rid)
	var bounds: Rect2 = rm.get_room_bounds(StringName(to))
	var cp: Variant = glife.get("checkpoint", null)
	check(cp is Vector2 and bounds.has_area() and bounds.has_point(cp as Vector2), "old save %s checkpoint inside %s bounds (%s)" % [rid, to, str(cp)])
	var retired_world := false
	for c in gs.world_memory_state.get("corpses", []):
		if c is Dictionary and rm.is_retired_room(str((c as Dictionary).get("room", ""))):
			retired_world = true
	for t in gs.world_memory_state.get("traces", []):
		if t is Dictionary and rm.is_retired_room(str((t as Dictionary).get("room", ""))):
			retired_world = true
	check(not retired_world, "old save %s leaves no retired corpses/traces" % rid)
	node("DialogueManager").clear()
	node("UiGate").set_story(false)


## Gerçek disk JSON committed save + Lanet 100 _reload_committed() göç doğrulaması (M-P2-12).
func check_old_save_disk_possession(rid: String, bad_pos := Vector2(2400.0, 288.0)) -> void:
	var sm := node("SaveManager")
	var rm := node("RoomManager")
	var gs := node("GameState")
	var curse := node("CurseManager")
	var data: Dictionary = sm._build_data().duplicate(true)
	var life: Dictionary = data["character_current_life_knowledge"]
	life["room"] = rid
	life["checkpoint_room"] = rid
	life["checkpoint"] = [bad_pos.x, bad_pos.y]
	life["spawn_id"] = "checkpoint"
	data["version"] = int(sm.SAVE_VERSION)
	var abs_save := ProjectSettings.globalize_path(String(sm.SAVE_PATH))
	DirAccess.make_dir_recursive_absolute(abs_save.get_base_dir())
	var f := FileAccess.open(sm.SAVE_PATH, FileAccess.WRITE)
	check(f != null, "disk committed save open for %s" % rid)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()
	var deaths_before: int = int(gs.player_progress_knowledge.get("deaths", 0))
	curse._reload_committed()
	await tree.physics_frame
	await tree.physics_frame
	var to := String(rm.resolve_room_id(StringName(rid)))
	var player := tree.current_scene.get_node_or_null("Player") as Node2D
	var bounds: Rect2 = rm.get_room_bounds(StringName(to))
	var in_bounds := player != null and bounds.has_area() and bounds.has_point(player.global_position)
	check(String(rm.get_active_room_id()) == to, "disk _reload_committed(%s) -> %s (%s)" % [rid, to, rm.get_active_room_id()])
	check(in_bounds, "disk _reload_committed(%s) player inside %s bounds (%s)" % [rid, to, str(player.global_position if player else Vector2.ZERO)])
	check(int(gs.player_progress_knowledge.get("deaths", 0)) == deaths_before, "disk _reload_committed(%s) causes 0 extra deaths" % rid)


## Aktif 31 odada (çalışma anı düğümleri dahil) grup / betik / ad öneki eşleşen düğüm yok.
func check_absent(label: String, groups: Array = [], scripts: Array = [], name_prefixes: Array = []) -> void:
	var hits: Array = []
	for rid in active_rooms():
		var r := room_root(rid)
		if r == null:
			continue
		for n in r.find_children("*", "", true, false):
			var bad := false
			for g in groups:
				if n.is_in_group(StringName(g)):
					bad = true
			if scripts.has(_script_file(n)):
				bad = true
			for p in name_prefixes:
				if String(n.name).begins_with(String(p)):
					bad = true
			if bad:
				hits.append("%s/%s" % [rid, r.get_path_to(n)])
	check(hits.is_empty(), "%s absent from 31 active rooms %s" % [label, str(hits.slice(0, 6))])


## Aktif oda sahne dosyalarında (metin) yasak dize yok.
func check_scene_text_absent(label: String, needles: Array) -> void:
	var hits: Array = []
	for rid in active_rooms():
		var r := room_root(rid)
		if r == null or r.scene_file_path == "":
			continue
		var t := FileAccess.get_file_as_string(r.scene_file_path)
		for nd in needles:
			if t.contains(String(nd)):
				hits.append("%s:%s" % [rid, nd])
	check(hits.is_empty(), "%s not referenced by active room scenes %s" % [label, str(hits.slice(0, 6))])


## Tüm aktif odalara gir (eski kayıt göçünden sonra kurulumlar çökmesin, çalışma anı düğümleri oluşsun).
func visit_all_rooms() -> void:
	var rm := node("RoomManager")
	for rid in active_rooms():
		node("DialogueManager").clear()
		node("UiGate").set_story(false)
		rm.enter_room(StringName(rid), &"default", false)
		await tree.physics_frame
	await tree.create_timer(0.2).timeout
	node("DialogueManager").clear()


## Bölge (Paket B+): her aktif oda yüklü, ana sahnede, varsayılan doğuş oda içinde; ardışık ana yol
## odaları arasında ileri ve geri kapı var; enter_room() odaya iner.
func check_region(rooms: Array) -> void:
	var rm := node("RoomManager")
	for rid in rooms:
		var r := room_root(rid)
		check(r != null and rm.ROOM_ORDER.has(String(rid)), "%s loaded and in ROOM_ORDER" % rid)
		if r == null:
			continue
		var w: float = float(r.get("room_width")) if r.get("room_width") != null else 0.0
		var sp: Variant = r.get("default_spawn")
		if w > 0.0 and sp is Vector2:
			check((sp as Vector2).x > 0.0 and (sp as Vector2).x < w, "%s default_spawn inside room (%s / %s)" % [rid, sp, w])
		node("DialogueManager").clear()
		node("UiGate").set_story(false)
		rm.enter_room(StringName(String(rid)), &"default", false)
		await tree.physics_frame
		await tree.physics_frame
		check(String(rm.get_active_room_id()) == String(rid), "enter_room(%s) lands (%s)" % [rid, rm.get_active_room_id()])
	var main_path: Array = []
	for rid in rooms:
		if not rm.SIDE_ROOM_HUB.has(String(rid)):
			main_path.append(String(rid))
	for i in range(main_path.size() - 1):
		var a: String = main_path[i]
		var b: String = main_path[i + 1]
		check(_has_door(a, b), "%s -> %s forward door" % [a, b])
		check(_has_door(b, a), "%s -> %s back door" % [b, a])
	for side in rm.SIDE_ROOM_HUB:
		if rooms.has(side):
			var hub := String(rm.SIDE_ROOM_HUB[side])
			check(_has_door(hub, side) and _has_door(side, hub), "side room %s <-> hub %s doors" % [side, hub])
	node("DialogueManager").clear()


func _has_door(from_rid: String, to_rid: String) -> bool:
	var r := room_root(from_rid)
	if r == null:
		return false
	for n in r.find_children("*", "", true, false):
		if n.is_in_group("room_door") and String(n.get("target_room_id")) == to_rid:
			return true
	return false


## Aktif bölge odalarında hiçbir kapı emekli bir odaya gitmiyor.
func check_no_retired_doors(rooms: Array) -> void:
	var rm := node("RoomManager")
	var hits: Array = []
	for rid in rooms:
		var r := room_root(rid)
		if r == null:
			continue
		for n in r.find_children("*", "", true, false):
			if n.is_in_group("room_door"):
				var t := String(n.get("target_room_id"))
				if rm.is_retired_room(t) or not rm.ROOM_ORDER.has(t):
					hits.append("%s->%s" % [rid, t])
	check(hits.is_empty(), "no door to retired/unknown rooms %s" % str(hits))


func finish(extra := "") -> void:
	print("%s DONE failures=%d %s" % [tag, failures, extra])
	tree.quit(1 if failures > 0 else 0)
