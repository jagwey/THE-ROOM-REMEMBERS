extends SceneTree
## Paket B+ kanon regresyon denetimi (31 oda: 30 ana yol + awakening_s_room).
## 1) ROOM_ORDER / PROGRESS_ORDER = 31; 16 emekli oda resolve_room_id() ile aktif odaya yönlenir.
## 2) awakening → core erişilebilir, awakening_s_room kapısı var, her kapı hedef oda + hedef spawn geçerli.
## 3) Kapı dışı etkileşim ≤ 5 (ClockDials tek grup), zemin etkileşimleri arası ≥ 140 px,
##    doğuş noktasında seçici çakışması 0, ham "İncele / konuş" etiketi 0.
## 4) Aktif odalarda emekli düğüm 0 (CrackedMirror, Nook*, EchoTrial*, SoulEnemy, SoulSpark, PathMimic).
## 5) s_diary_1..5 + 4 CinematicOverlay ara sahnesi (CUTSCENES, oyun çağrısı, video/poster varlığı).
## Çalıştır: TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/paket_b_canon_audit.gd

const ACTIVE_ROOMS: PackedStringArray = [
	"awakening", "awakening_balcony", "awakening_passage", "awakening_vigil", "awakening_s_room",
	"decay_vines", "decay_weight", "decay_greenhouse", "decay_shilda_wall", "decay_garden",
	"library_hall", "library_witness", "library_clockroom", "library_page", "library_forbidden_wing",
	"experiment_cells", "experiment_intake", "experiment_circuit", "experiment_authority", "experiment_quarantine",
	"mirrors_reverse", "mirrors_gallery", "mirrors_unbroken", "mirrors_labyrinth", "mirrors_shrine", "mirrors_1927",
	"core_threshold", "core_seal_chamber", "core_memory_vault", "core_bloom_garden", "core",
]
const RETIRED_ROOMS: PackedStringArray = [
	"awakening_seal", "awakening_bellroom", "awakening_crypt", "decay_catacombs", "decay_cistern",
	"decay_rootworks", "library_upper_stacks", "library_archive_vault", "library_reading_cell",
	"experiment_twin_lab", "experiment_core_conduit", "experiment_observation", "mirrors_dual",
	"mirrors_inverse_hall", "core_ascent", "core_last_record",
]
const FORBIDDEN_NAME_PREFIXES: PackedStringArray = ["CrackedMirror", "Nook", "EchoTrial", "SoulEnemy", "SoulSpark", "PathMimic"]
const FORBIDDEN_SCRIPTS: PackedStringArray = [
	"cracked_mirror.gd", "nook_record.gd", "echo_trial.gd", "soul_enemy.gd", "soul_spark.gd", "path_mimic.gd",
]
## İstisna: SoulManager.SOULS defterindeki 7 isteğe bağlı ruhun çalışma anı düşmanı/kıvılcımı (Soul_*) kanondur;
## sahneye elle yerleştirilmiş SoulEnemy/SoulSpark ya da defter dışı ruh düşmanı yasaktır.
const MANAGED_SOUL_SCRIPTS: PackedStringArray = ["soul_enemy.gd", "soul_spark.gd"]
const OPTIONAL_SOUL_TOTAL := 7
const CUTSCENE_IDS: PackedStringArray = ["cs01_awakening_rift", "cs02_shilda_garden", "cs03_subject_14", "cs04_night_1927"]
const MAX_NON_DOOR := 5
const MIN_FLOOR_GAP := 140.0
## Birden çok parçalı tek bulmaca: aynı ebeveyn altındaki parçalar tek etkileşim sayılır.
const GROUPED_PARENTS: PackedStringArray = ["ClockDials"]
## Kasıtlı yakınlık istisnaları: "oda|DüğümA|DüğümB" (şimdilik yok).
const GAP_EXCEPTIONS: PackedStringArray = []
const RAW_LABEL := "İncele / konuş"

var failures := 0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("PAKETB ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _script_file(n: Node) -> String:
	var s: Script = n.get_script()
	if s == null:
		return ""
	return String(s.resource_path).get_file()


func _is_door(n: Node) -> bool:
	return n.is_in_group("room_door") or "target_room_id" in n


func _room_root(rm: Node, id: String) -> Node2D:
	var e: Dictionary = rm._rooms.get(StringName(id), {})
	return e.get("root") as Node2D


func _doors(root: Node) -> Array:
	var out: Array = []
	for n in root.find_children("*", "", true, false):
		if n.has_method("on_interact") and _is_door(n):
			out.append(n)
	return out


func _non_door_interactables(root: Node) -> Array:
	var out: Array = []
	for n in root.find_children("*", "", true, false):
		if n is Node2D and n.has_method("on_interact") and not _is_door(n):
			out.append(n)
	return out


func _run() -> void:
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("PAKETB SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	root.get_node("GameState").player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.5).timeout
	var rm := root.get_node("RoomManager")
	var dm := root.get_node("DialogueManager")
	var gate := root.get_node("UiGate")
	var glow = load("res://scripts/world/interact_glow.gd")

	## ---- 1) Oda listeleri + emekli yönlendirme ----
	check(rm.ROOM_ORDER.size() == 31, "ROOM_ORDER = 31 (%d)" % rm.ROOM_ORDER.size())
	check(rm.PROGRESS_ORDER.size() == 31, "PROGRESS_ORDER = 31 (%d)" % rm.PROGRESS_ORDER.size())
	check(Array(rm.ROOM_ORDER) == Array(ACTIVE_ROOMS), "ROOM_ORDER matches Paket B+ canon order")
	check(Array(rm.PROGRESS_ORDER) == Array(ACTIVE_ROOMS), "PROGRESS_ORDER matches Paket B+ canon order")
	check(rm.RETIRED_ROOM_FALLBACK.size() == 16, "RETIRED_ROOM_FALLBACK = 16 (%d)" % rm.RETIRED_ROOM_FALLBACK.size())
	check(not ("RETIRED_DOOR_BRIDGE" in rm), "temporary RETIRED_DOOR_BRIDGE removed")
	for rid in RETIRED_ROOMS:
		var to := String(rm.resolve_room_id(StringName(rid)))
		check(rm.is_retired_room(rid) and ACTIVE_ROOMS.has(to) and rm.has_room(StringName(to)),
			"retired %s -> %s (active, registered)" % [rid, to])
		check(not rm.has_room(StringName(rid)), "retired %s not instanced in main" % rid)
	for id in ACTIVE_ROOMS:
		check(rm.has_room(StringName(id)), "active room registered: %s" % id)
		check(not rm.is_retired_room(id), "active room not marked retired: %s" % id)

	## ---- 2) Kapı grafiği + erişilebilirlik ----
	var graph := {}
	var s_room_door := false
	for id in ACTIVE_ROOMS:
		var r := _room_root(rm, id)
		if r == null:
			continue
		var targets: Array = []
		var spawns: Dictionary = (rm._rooms[StringName(id)] as Dictionary).get("spawns", {})
		check(spawns.has(&"default"), "%s has default spawn" % id)
		for d in _doors(r):
			var to := String(d.target_room_id)
			var sp := StringName(d.target_spawn_id)
			check(ACTIVE_ROOMS.has(to), "%s/%s targets active room (%s)" % [id, d.name, to])
			check(not RETIRED_ROOMS.has(to), "%s/%s does not target retired room" % [id, d.name])
			var tsp: Dictionary = (rm._rooms.get(StringName(to), {}) as Dictionary).get("spawns", {})
			check(sp == &"default" or tsp.has(sp), "%s/%s spawn %s exists in %s" % [id, d.name, sp, to])
			targets.append(to)
			if id == "awakening" and to == "awakening_s_room":
				s_room_door = true
		graph[id] = targets
	check(s_room_door, "awakening has awakening_s_room door")
	var seen := {"awakening": true}
	var queue: Array = ["awakening"]
	while not queue.is_empty():
		var cur: String = queue.pop_front()
		for nx in graph.get(cur, []):
			if not seen.has(nx):
				seen[nx] = true
				queue.append(nx)
	check(seen.has("core"), "awakening -> core reachable")
	var unreachable: Array = []
	for id in ACTIVE_ROOMS:
		if not seen.has(id):
			unreachable.append(id)
	check(unreachable.is_empty(), "all 31 rooms reachable from awakening %s" % str(unreachable))
	## Ana yol sırası: her ana oda bir sonrakine kapı veriyor ve geri dönüş kapısı var.
	var main_path: Array = []
	for id in ACTIVE_ROOMS:
		if not rm.is_side_room(id):
			main_path.append(id)
	check(main_path.size() == 30, "main path = 30 rooms (%d)" % main_path.size())
	for i in main_path.size() - 1:
		var a: String = main_path[i]
		var b: String = main_path[i + 1]
		check((graph.get(a, []) as Array).has(b), "forward door %s -> %s" % [a, b])
		check((graph.get(b, []) as Array).has(a), "back door %s -> %s" % [b, a])

	## ---- 3) Etkileşim yoğunluğu, aralık, etiket ----
	var raw_labels := 0
	for id in ACTIVE_ROOMS:
		var r := _room_root(rm, id)
		if r == null:
			continue
		var items := _non_door_interactables(r)
		var groups := {}
		for n in items:
			var key := String(n.get_parent().name) if GROUPED_PARENTS.has(String(n.get_parent().name)) else String(r.get_path_to(n))
			groups[key] = true
		check(groups.size() <= MAX_NON_DOOR, "%s non-door interactions %d <= %d" % [id, groups.size(), MAX_NON_DOOR])
		for n in items + _doors(r):
			var lbl := String(glow.label_for(n))
			if lbl.strip_edges() == RAW_LABEL or lbl.strip_edges().is_empty():
				raw_labels += 1
				check(false, "%s/%s raw/empty label '%s'" % [id, n.name, lbl])
		## Zemin etkileşimleri: itilebilir taş/ceset hariç, aynı kattakiler (|dy| < 40).
		var floor_items: Array = []
		for n in items:
			if n.has_method("apply_push") or _script_file(n) == "weight_stone.gd":
				continue
			floor_items.append(n)
		var min_gap := INF
		for i in floor_items.size():
			for j in range(i + 1, floor_items.size()):
				var a: Node2D = floor_items[i]
				var b: Node2D = floor_items[j]
				if absf(a.global_position.y - b.global_position.y) >= 40.0:
					continue
				if GAP_EXCEPTIONS.has("%s|%s|%s" % [id, a.name, b.name]) or GAP_EXCEPTIONS.has("%s|%s|%s" % [id, b.name, a.name]):
					continue
				var gap := absf(a.global_position.x - b.global_position.x)
				min_gap = minf(min_gap, gap)
				if gap < MIN_FLOOR_GAP:
					check(false, "%s floor gap %s<->%s %.0f < %.0f" % [id, a.name, b.name, gap, MIN_FLOOR_GAP])
		print("PAKETB INFO %s non_door=%d min_floor_gap=%s" % [id, groups.size(), "-" if min_gap == INF else "%.0f" % min_gap])
	check(raw_labels == 0, "raw '%s' labels = 0 (%d)" % [RAW_LABEL, raw_labels])

	## Doğuş noktası seçici çakışması: her oyuncu spawn'ında menzilde ≤ 1 aday (HUD seçicisi açılmaz).
	var player: CharacterBody2D = current_scene.get_node("Player")
	var spawn_conflicts := 0
	for id in ACTIVE_ROOMS:
		var e: Dictionary = rm._rooms.get(StringName(id), {})
		var spawns: Dictionary = e.get("spawns", {})
		for sp in spawns.keys():
			## keeper_* işaretleri Bekçi'nin durduğu yerdir, oyuncu oraya doğmaz.
			if String(sp).begins_with("keeper_"):
				continue
			dm.clear()
			gate.set_story(false)
			rm.enter_room(StringName(id), StringName(sp), false)
			var pos: Variant = spawns[sp]
			if pos is Vector2:
				player.global_position = pos
			await physics_frame
			await physics_frame
			await physics_frame
			var cands: Array = player.get_interaction_candidates()
			## Gelinen kapının önünde doğmak tek aday = seçici açılmaz; ≥ 2 aday = seçici çakışması.
			if cands.size() > 1:
				spawn_conflicts += 1
				var names: Array = []
				for c in cands:
					names.append(String(c.name))
				check(false, "%s spawn %s picker conflict %s" % [id, sp, str(names)])
	dm.clear()
	check(spawn_conflicts == 0, "spawn picker conflicts = 0 (%d)" % spawn_conflicts)

	## ---- 4) Emekli düğümler ----
	var souls := root.get_node("SoulManager")
	var managed_ids := {}
	for rid in souls.SOULS.keys():
		check(ACTIVE_ROOMS.has(String(rid)), "soul room %s is active (no unreachable souls)" % rid)
		for e in souls.SOULS[rid]:
			managed_ids[String(e["id"])] = String(rid)
	check(int(souls.total_count()) == OPTIONAL_SOUL_TOTAL, "optional souls = %d (%d)" % [OPTIONAL_SOUL_TOTAL, souls.total_count()])
	var forbidden := 0
	for id in ACTIVE_ROOMS:
		var r := _room_root(rm, id)
		if r == null:
			continue
		for n in r.find_children("*", "", true, false):
			var nm := String(n.name)
			var sf := _script_file(n)
			var bad := FORBIDDEN_SCRIPTS.has(sf)
			for p in FORBIDDEN_NAME_PREFIXES:
				if nm.begins_with(p):
					bad = true
			if MANAGED_SOUL_SCRIPTS.has(sf) and nm.begins_with("Soul_") and managed_ids.get(String(n.get("soul_id")), "") == id:
				bad = false
			if bad:
				forbidden += 1
				check(false, "%s retired node %s [%s]" % [id, r.get_path_to(n), _script_file(n)])
	check(forbidden == 0, "retired nodes in active rooms = 0 (%d)" % forbidden)

	## ---- 5) S.'nin Günlüğü + ara sahneler ----
	var gs := root.get_node("GameState")
	check(int(gs.S_DIARY_TOTAL) == 5, "S_DIARY_TOTAL = 5")
	var room_text := {}
	for id in ACTIVE_ROOMS:
		var r := _room_root(rm, id)
		if r and r.scene_file_path != "":
			room_text[id] = FileAccess.get_file_as_string(r.scene_file_path)
	for i in range(1, 6):
		var pid := "s_diary_%d" % i
		var hosts: Array = []
		for id in room_text:
			if (room_text[id] as String).contains("\"%s\"" % pid) or (room_text[id] as String).contains("\\\"%s\\\"" % pid):
				hosts.append(id)
		check(hosts.size() == 1, "%s placed in exactly one active room %s" % [pid, str(hosts)])
	var co = load("res://scripts/ui/cinematic_overlay.gd")
	check(co != null, "cinematic_overlay.gd loads")
	if co:
		var cut: Dictionary = co.CUTSCENES
		check(cut.size() >= CUTSCENE_IDS.size(), "CUTSCENES >= 4 (%d)" % cut.size())
		var callers := _collect_text(["res://scripts", "res://scenes"])
		for cid in CUTSCENE_IDS:
			check(cut.has(cid) and (cut[cid] as Array).size() >= 1, "CUTSCENES has %s with subtitles" % cid)
			var shots: Array = co.Shots.shots(cid)
			check(shots.size() >= 2, "%s has at least 2 shots (%d)" % [cid, shots.size()])
			for i in shots.size():
				var pic: String = co.Shots.picture_path(cid, i)
				check(ResourceLoader.exists(pic), "picture %s" % pic)
			var called := false
			for path in callers:
				var t: String = callers[path]
				if (t.contains("play_once") and t.contains(cid)) or t.contains("cutscene_id = \"%s\"" % cid):
					called = true
					break
			check(called, "%s has a gameplay play_once caller" % cid)

	## ---- 6) M-P2-12: Hayalet preload, emekli dosya & hayalet UI korumaları ----
	var jm_src := FileAccess.get_file_as_string("res://scripts/ui/journal_map.gd")
	var ju_src := FileAccess.get_file_as_string("res://scripts/ui/journal_ui.gd")
	check(not jm_src.contains("memory_shrine.gd") and not ju_src.contains("memory_shrine.gd"), "journal_map/journal_ui have 0 memory_shrine.gd preloads")
	check(not jm_src.contains("nook_record.gd") and not ju_src.contains("nook_record.gd"), "journal_map/journal_ui have 0 nook_record.gd preloads")
	var nr_script = load("res://scripts/world/nook_record.gd")
	check(nr_script != null and (nr_script.ROOM_NOOKS as Dictionary).is_empty(), "NookRecord.ROOM_NOOKS is empty (0 ghost diamonds)")
	var jm_script = load("res://scripts/ui/journal_map.gd")
	check(jm_script != null and (jm_script.SHORTCUT_LINKS as Dictionary).is_empty(), "JournalMap.SHORTCUT_LINKS is empty (0 fake shortcuts)")
	var retired_tscn_on_disk: Array = []
	for rid in RETIRED_ROOMS:
		if FileAccess.file_exists("res://scenes/rooms/%s.tscn" % rid):
			retired_tscn_on_disk.append(rid)
	check(retired_tscn_on_disk.is_empty(), "0 retired room .tscn files remain on disk %s" % str(retired_tscn_on_disk))

	print("PAKETB failures=%d" % failures)
	quit(1 if failures > 0 else 0)


## Oyun kodundaki (dev araçları ve oynatıcının kendisi hariç) .gd/.tscn metinleri.
func _collect_text(dirs: Array) -> Dictionary:
	var out := {}
	var stack: Array = dirs.duplicate()
	while not stack.is_empty():
		var dir: String = stack.pop_back()
		if dir.begins_with("res://scripts/dev"):
			continue
		var da := DirAccess.open(dir)
		if da == null:
			continue
		for sub in da.get_directories():
			stack.append(dir.path_join(sub))
		for f in da.get_files():
			if not (f.ends_with(".gd") or f.ends_with(".tscn")) or f in ["cinematic_overlay.gd", "cinematic_shots.gd"]:
				continue
			var p := dir.path_join(f)
			out[p] = FileAccess.get_file_as_string(p)
	return out
