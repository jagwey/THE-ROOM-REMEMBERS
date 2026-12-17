extends SceneTree
## Plaka canlı kuralı + geçiş kilidi denetimi.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/plate_rule_audit.gd
var failures := 0

## accept_player = true olan plakalar yalnız burada olabilir (oda:Düğüm, gerekçe).
const ACCEPT_PLAYER_WHITELIST := {
	"awakening_crypt:BedPlate": "Faz 2: yalnız-ceset plaka (accept_stone=false, accept_player=false); latch_on_press ile anı kalıcı açılır",
	"mirrors_gallery:Plate1": "Tek taş rölesi (accept_player=false, accept_stone=true); latch_on_press ile ilk kilit basık kalır",
	"mirrors_gallery:Plate3": "Tek taş rölesi (accept_player=false, accept_stone=true); latch_on_press ile son kilit basık kalır",
	"mirrors_unbroken:EchoPlate": "Paket B EchoAltar: yalnız-yankı plaka (accept_player=false, accept_stone=false); latch_on_press ile yankı bir kez basınca kalıcı",
	"decay_rootworks:RootStonePlate": "Yalnız-taş plaka (accept_player=false); latch_on_press: taş bir kez oturunca ölüm/oda yüklemesi taşı geri koysa da kalıcı",
}
const CLEARANCE := 48.0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("PLATE ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _find(room_root: Node, node_name: String) -> Node:
	return room_root.find_child(node_name, true, false)


func _reset_awakening(pm: Node, state: Node) -> void:
	pm.solved.erase("awakening_weight")
	var pz: Dictionary = state.world_memory_state.get("puzzles", {})
	pz.erase("awakening_weight")
	state.set_world_flag(&"awakening_door_opened", false)
	pm.set_live(&"awakening_weight", false)
	## Faz 2: kapı ayrıca ceset plakasını bekler; bu audit yalnız taş plakasını sınar, ceset plakası çözülmüş sayılır.
	pm.solved["awakening_corpse_plate"] = true


func _run() -> void:
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("PLATE SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	_static_scene_checks()
	var state := root.get_node("GameState")
	var gate_ui := root.get_node("UiGate")
	var pm := root.get_node("PuzzleManager")
	var dm := root.get_node("DialogueManager")
	var cm := root.get_node("CorpseManager")
	state.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.3).timeout
	dm.clear()
	gate_ui.set_story(false)
	var rm := root.get_node("RoomManager")
	rm.enter_room(&"awakening", &"default")
	await create_timer(0.3).timeout
	var player: CharacterBody2D = current_scene.get_node("Player")
	var room_root: Node = (rm._rooms[&"awakening"] as Dictionary)["root"]
	## Paket B: uyanış odasında taş plakası (PressurePlate/WeightStone, awakening_weight) emekli;
	## kapıyı yalnız ceset plakası (CorpsePlate → awakening_corpse_plate) açar. Taş-plaka canlı
	## kuralı aşağıda decay_weight üzerinde sınanır.
	var cplate := _find(room_root, "CorpsePlate") as Node2D
	var door := _find(room_root, "DoorGate") as Node2D
	check(cplate != null and door != null, "awakening has CorpsePlate + DoorGate (Paket B)")
	check(_find(room_root, "PressurePlate") == null and _find(room_root, "WeightStone") == null, "awakening: retired WeightStone/PressurePlate absent")
	if cplate != null:
		check(String(cplate.get("puzzle_id")) == "awakening_corpse_plate", "awakening: CorpsePlate puzzle_id awakening_corpse_plate")
		check(not bool(cplate.get("accept_player")), "awakening: CorpsePlate rejects the player alone")
	# anchored corpse on the corpse plate survives trim
	if cplate != null:
		pm.solved.erase("awakening_corpse_plate")
		var fy := cplate.global_position.y - 4.0
		player.global_position = Vector2(cplate.global_position.x - 220.0, fy)
		var cid: String = cm.record_corpse_at(Vector2(cplate.global_position.x, fy), &"audit")
		await create_timer(0.5).timeout
		for i in 3:
			cm.record_corpse_at(Vector2(200.0 + 40.0 * i, fy), &"audit")
			await create_timer(0.1).timeout
		var survived := false
		for c in cm.get_corpses():
			if c is Dictionary and String(c.get("id", "")) == cid:
				survived = true
		check(survived, "anchored_corpse_on_plate_survives_trim")
		pm.solved["awakening_corpse_plate"] = true

	# decay_weight: crossing the live gate solves + sets decay_weight_latched
	rm.enter_room(&"decay_weight", &"default")
	await create_timer(0.4).timeout
	var dw_root: Node = (rm._rooms[&"decay_weight"] as Dictionary)["root"]
	var dplate := _find(dw_root, "PressurePlate") as Node2D
	var dgate := _find(dw_root, "PathGate") as Node2D
	var dstone := _find(dw_root, "WeightStone") as Node2D
	if dplate == null or dgate == null or dstone == null:
		check(false, "decay_weight has PressurePlate, PathGate, WeightStone")
	else:
		var d_home := dstone.global_position
		var d_on := Vector2(dplate.global_position.x, d_home.y)
		pm.solved.erase("decay_weight_latch")
		var dpz: Dictionary = state.world_memory_state.get("puzzles", {})
		dpz.erase("decay_weight_latch")
		state.set_world_flag(&"decay_weight_latched", false)
		pm.set_live(&"decay_weight_latch", false)
		pm.set_live(&"decay_weight_corpse", false)
		pm.solved.erase("decay_weight_corpse")
		dpz.erase("decay_weight_corpse")
		var dplayer: CharacterBody2D = current_scene.get_node("Player")
		dplayer.global_position = Vector2(dgate.global_position.x - 60.0, d_home.y)
		await create_timer(0.3).timeout
		dstone.global_position = d_on
		await create_timer(0.4).timeout
		check(pm.is_live(&"decay_weight_latch") and not pm.is_solved(&"decay_weight_latch"), "decay_weight: live before crossing")
		check(dgate.collision_layer == 1, "decay_weight: latch alone does NOT open the gate")
		pm.set_live(&"decay_weight_corpse", true)
		await create_timer(0.2).timeout
		check(dgate.collision_layer == 0, "decay_weight: latch + corpse plate opens the gate")
		dplayer.global_position = Vector2(dgate.global_position.x - 30.0, d_home.y)
		await create_timer(0.2).timeout
		dplayer.global_position = Vector2(dgate.global_position.x + 30.0, d_home.y)
		await create_timer(0.3).timeout
		check(pm.is_solved(&"decay_weight_latch") and bool(state.get_world_flag(&"decay_weight_latched", false)), "decay_weight_crossing_solves_and_flags")
		dstone.global_position = d_home
		pm.set_live(&"decay_weight_corpse", false)
		pm.solved.erase("decay_weight_corpse")
		dpz.erase("decay_weight_corpse")
		await create_timer(0.2).timeout
		check(dgate.collision_layer == 0, "decay_weight: legacy latch solved keeps gate open")

	print("PLATE_AUDIT failures=", failures)
	sm.delete_all_save_files()
	quit(1 if failures else 0)


## Oda .tscn dosyalarını düz metin olarak tarar: accept_player beyaz listesi + taş kenar boşluğu.
func _static_scene_checks() -> void:
	var dir := DirAccess.open("res://scenes/rooms")
	var files: PackedStringArray = []
	for f in dir.get_files():
		if f.ends_with(".tscn"):
			files.append(f)
	files.sort()
	var accept_bad: PackedStringArray = []
	var clearance_bad: PackedStringArray = []
	var stones := 0
	var door_rx := RegEx.create_from_string("\"x\":\\s*([0-9.]+)")
	var ext_rx := RegEx.create_from_string("\\[ext_resource[^\\]]*path=\"([^\"]+)\"[^\\]]*id=\"([^\"]+)\"")
	var name_rx := RegEx.create_from_string("name=\"([^\"]+)\"")
	for f in files:
		var room := f.get_basename()
		var text := FileAccess.get_file_as_string("res://scenes/rooms/" + f)
		var ext: Dictionary = {}
		for m in ext_rx.search_all(text):
			ext[m.get_string(2)] = m.get_string(1)
		var nodes: Array = []
		var cur: Dictionary = {}
		for raw in text.split("\n"):
			var line := raw.strip_edges()
			if line.begins_with("[node "):
				if not cur.is_empty():
					nodes.append(cur)
				var nm := name_rx.search(line)
				cur = {"name": nm.get_string(1) if nm else "", "props": {}, "doors": []}
			elif line.begins_with("[") and not cur.is_empty():
				nodes.append(cur)
				cur = {}
			elif not cur.is_empty() and " = " in line:
				var kv := line.split(" = ", true, 1)
				cur["props"][kv[0]] = kv[1]
				if kv[0] == "doors":
					for dm in door_rx.search_all(kv[1]):
						cur["doors"].append(float(dm.get_string(1)))
		if not cur.is_empty():
			nodes.append(cur)
		var plate_ids: Array = []
		## Derin odalar (v1.18.4): oyuncu plakası yalnız latch_on_live kapının puzzle_listen_all
		## girdisiyse kabul — kapı canlı açılınca kalıcı çözülür, oyuncu plakadan inince kilitlenme olmaz.
		var latched_listens: Array = []
		for n in nodes:
			var gp: Dictionary = n["props"]
			if String(gp.get("latch_on_live", "false")) == "true" and gp.has("puzzle_listen_all"):
				for lm in RegEx.create_from_string("\"([^\"]+)\"").search_all(String(gp["puzzle_listen_all"])):
					latched_listens.append(lm.get_string(1))
		for n in nodes:
			var pr: Dictionary = n["props"]
			if String(pr.get("script", "")).contains("ExtResource"):
				var sid := String(pr["script"]).get_slice("\"", 1)
				n["script_path"] = String(ext.get(sid, ""))
			if String(n.get("script_path", "")).ends_with("pressure_plate.gd"):
				plate_ids.append(String(pr.get("puzzle_id", "&\"awakening_weight\"")))
				var is_accept := String(pr.get("accept_player", "false")) == "true"
				var is_latch := String(pr.get("latch_on_press", "false")) == "true"
				if is_accept or is_latch:
					var key := "%s:%s" % [room, n["name"]]
					var pid := String(pr.get("puzzle_id", "")).trim_prefix("&").trim_prefix("\"").trim_suffix("\"")
					var gate_latched := is_accept and not is_latch and latched_listens.has(pid)
					if not gate_latched and (not ACCEPT_PLAYER_WHITELIST.has(key) or not is_latch):
						accept_bad.append(key)
		var barriers: Array = []
		for n in nodes:
			var sp := String(n.get("script_path", ""))
			var pr: Dictionary = n["props"]
			if sp.ends_with("room_transition.gd") or sp.ends_with("gated_room_transition.gd"):
				barriers.append(_x_of(pr))
			elif sp.ends_with("gate_blocker.gd"):
				var listen := String(pr.get("puzzle_listen", "&\"awakening_weight\""))
				if not plate_ids.has(listen):
					barriers.append(_x_of(pr))
			for dx in n["doors"]:
				barriers.append(dx)
		for n in nodes:
			var sp := String(n.get("script_path", ""))
			if not sp.ends_with("weight_stone.gd"):
				continue
			stones += 1
			var pr: Dictionary = n["props"]
			var sx := _x_of(pr)
			var lo := float(pr.get("min_x", "40.0"))
			var hi := float(pr.get("max_x", "900.0"))
			var right := INF
			var left := -INF
			for bx in barriers:
				if bx > sx:
					right = minf(right, bx)
				elif bx < sx:
					left = maxf(left, bx)
			if hi > right - CLEARANCE or lo < left + CLEARANCE:
				clearance_bad.append("%s:%s [%.0f..%.0f] barriers L=%.0f R=%.0f" % [room, n["name"], lo, hi, left, right])
	check(accept_bad.is_empty(), "accept_player_whitelist %s" % [accept_bad])
	check(stones > 0 and clearance_bad.is_empty(), "stone_max_x_clearance (%d stones) %s" % [stones, clearance_bad])


func _x_of(pr: Dictionary) -> float:
	var v := String(pr.get("position", "Vector2(0, 0)"))
	var inner := v.get_slice("(", 1).get_slice(")", 0)
	return float(inner.get_slice(",", 0).strip_edges())
