extends SceneTree
## Ara sahnelerin oyundaki yeri: önce giriş, sonra sahne, sonra kalan konuşma; yarıda kalan sahne
## odaya dönünce oynar; kaydı atlayan oyuncu kapıda yalnız bir kez uyarılır.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/cinematic_placement_audit.gd
var failures := 0
var passes := 0
var Overlay: GDScript
var gs: Node
var dm: Node
var rm: Node
var pm: Node
var gate: Node
## Sırayla: kapanan her satır ve "SAHNE" (görülme bayrağının yazıldığı an).
var order: Array[String] = []
var _watch := ""
var _last := ""


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	_run.call_deferred()


func check(ok: bool, label: String, detail: Variant = "") -> void:
	if ok:
		passes += 1
	else:
		failures += 1
	print("PLACE ", "PASS " if ok else "FAIL ", label, " ", detail)


func _sample() -> void:
	if _watch != "" and Overlay.has_seen(self, _watch):
		order.append("SAHNE")
		_watch = ""
	if dm.is_open:
		var t := String(dm._full_line)
		if t != "" and t != _last:
			_last = t
			order.append(t)


func _enter(id: StringName) -> Node:
	rm.enter_room(id, &"default", false)
	await create_timer(0.4).timeout
	dm.clear()
	gate.set_story(false)
	order.clear()
	_last = ""
	return (rm._rooms[id] as Dictionary)["root"]


## Konuşma ve sahne bitene kadar satırları geçer.
func _drain(sec: float) -> void:
	var until := Time.get_ticks_msec() + int(sec * 1000.0)
	while Time.get_ticks_msec() < until:
		if dm.is_open:
			dm.advance()
		await process_frame


func _run() -> void:
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("PLACE SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	Overlay = load("res://scripts/ui/cinematic_overlay.gd")
	gs = root.get_node("GameState")
	dm = root.get_node("DialogueManager")
	rm = root.get_node("RoomManager")
	pm = root.get_node("PuzzleManager")
	gate = root.get_node("UiGate")
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await create_timer(0.5).timeout
	process_frame.connect(_sample)
	await _test_relic(&"experiment_intake", "Admission", "cs03_subject_14", "intake_file", 2, 2)
	pm.mark_solved(&"mirrors_1927_walk")
	await _test_relic(&"mirrors_1927", "NightEcho", "cs04_night_1927", "night_1927", 5, 8)
	await _test_door()
	sm.delete_all_save_files()
	print("PLACE DONE passes=", passes, " failures=", failures)
	quit(1 if failures else 0)


func _test_relic(room: StringName, node: String, scene_id: String, relic: String, before: int, after: int) -> void:
	var r := await _enter(room)
	var spot := r.get_node("Interactive/" + node)
	var after_set: StringName = spot.after_set
	var player := current_scene.get_node("Player")
	check(not Overlay.has_seen(self, scene_id), "%s girişte kendiliğinden oynamadı" % scene_id)
	_watch = scene_id
	spot.on_interact(player)
	await _drain(2.0)
	var at := order.find("SAHNE")
	check(at == before, "%s giriş satırlarından sonra" % scene_id, at)
	check(order.size() - at - 1 == after, "%s sonrası satırlar" % scene_id, order.size() - at - 1)
	## İkinci okuma: yalnız kısa tekrar satırı.
	order.clear()
	_last = ""
	spot.on_interact(player)
	await _drain(1.0)
	check(order.size() == 1, "%s ikinci okuma kısa" % scene_id, order.size())
	## Yarıda kalmış sahne: kayıt okundu, bayrak yok, odaya yeniden giriliyor.
	gs.set_world_flag(Overlay.flag_name(scene_id), false)
	check(bool(gs.player_progress_knowledge.get("relics", {}).get(relic, false)), "%s kaydı okunmuş" % relic)
	await _enter(&"mirrors_shrine")
	await _enter(room)
	_watch = scene_id
	await _drain(3.0)
	check(order.count("SAHNE") == 1, "%s odaya dönünce oynadı" % scene_id, order.size())
	## Aynanın kendi konuşması (mirror_talk) bunların arkasına eklenebilir; sıra bozulmamalı.
	var rest: Array = root.get_node("DialogueData").get_set(room, after_set)
	check(order.size() > after and order[0] == "SAHNE" and order[after] == String(rest[after - 1][1]), "%s dönüşte kalan satırlar" % scene_id, order.size())
	## Uygulama kapandı, "Devam et" doğrudan bu odayı açtı (enter_room değil, apply_initial_room).
	await _enter(&"mirrors_shrine")
	gs.set_world_flag(Overlay.flag_name(scene_id), false)
	order.clear()
	_last = ""
	_watch = scene_id
	rm.apply_initial_room(room, &"default")
	await _drain(4.0)
	check(order.count("SAHNE") == 1, "%s kayıttan devamda oynadı" % scene_id, order.size())


func _test_door() -> void:
	var know: Dictionary = gs.player_progress_knowledge
	know["relics"].erase("intake_file")
	pm.mark_solved(&"experiment_intake")
	var r := await _enter(&"experiment_intake")
	var door: Node = null
	for n in r.find_children("*", "Area2D", true, false):
		if String(n.get("missed_relic") if n.get("missed_relic") != null else "") == "intake_file":
			door = n
	check(door != null, "sağ kapı uyarıyı taşıyor")
	if door == null:
		return
	var player := current_scene.get_node("Player")
	door.on_interact(player)
	await _drain(1.0)
	check(order.size() == 1 and rm.get_active_room_id() == &"experiment_intake", "ilk basış uyarır, odada kalır", order)
	door.on_interact(player)
	await _drain(2.5)
	check(rm.get_active_room_id() == &"experiment_circuit", "ikinci basış geçirir", rm.get_active_room_id())
