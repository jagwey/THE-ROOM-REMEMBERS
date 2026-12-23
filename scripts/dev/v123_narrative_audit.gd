extends SceneTree
## v1.23 anlatı denetimi:
## 1) Kanonla çelişen eski metinler oyunda yok, yerine geçenler var (bütün betik, sahne ve konuşma dosyaları).
## 2) Uzun konuşma ilk dokunuşta tam, ikinci dokunuşta kısa.
## 3) 3-1-4: ODA 01 bedeni yankıyı tüketmez; ODA 03 ses izinden her zaman öğrenilir, iptalde ve tekrarda da.
## 4) Yeni "duyuldu" bayrakları kaydet/yükle sonrası durur; eski (bayraksız) kayıt sorunsuz açılır.
## 5) İkinci tur: kan dikeni uyarısı her ilk dokunuşta; ters oda her girişte belli; bölge konuşmaları bir kez.
## 6) ODA 30: ruhlar akarken ayrı hedef; ODA 29'da "tek başıma" diyene güven teklifi yok, ötekinde var.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/v123_narrative_audit.gd

var failures := 0
var passes := 0
var heard: Array[String] = []
var sm: Node
var rm: Node
var gs: Node
var dm: Node
var gate: Node
var echo: Node


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func check(ok: bool, label: String, detail: Variant = "") -> void:
	print("V123N %s %s%s" % ["PASS" if ok else "FAIL", label, "" if str(detail) == "" else " :: %s" % str(detail)])
	if ok:
		passes += 1
	else:
		failures += 1


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _run() -> void:
	sm = root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("V123N SKIP (run with TORIMON_TEST=1)")
		quit(1)
		return
	rm = root.get_node("RoomManager")
	gs = root.get_node("GameState")
	dm = root.get_node("DialogueManager")
	gate = root.get_node("UiGate")
	echo = root.get_node("EchoManager")
	dm.line_shown.connect(func(who: String, text: String): heard.append("%s|%s" % [who, text.replace("\n", " ")]))
	test_texts()
	await test_repeats()
	await test_past_branch()
	await test_rift_code()
	await test_thorn_warning()
	await test_second_round_repeats()
	await test_invert_room()
	await test_souls_objective()
	await test_final_choice()
	await test_memory_book_and_horizon()
	await test_saved_flags()
	print("V123N DONE passes=%d failures=%d" % [passes, failures])
	sm.delete_all_save_files()
	quit(1 if failures > 0 else 0)


func _boot() -> void:
	dm.clear()
	gate.clear_all_cutscenes()
	gate.set_story(false)
	sm.reset_all_runtime_state()
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.35)
	dm.clear()
	gate.set_story(false)


func _player() -> CharacterBody2D:
	return current_scene.get_node_or_null("Player") as CharacterBody2D


func _enter(room: StringName) -> Node:
	rm.enter_room(room, &"default", false)
	await _wait(0.2)
	dm.clear()
	gate.clear_all_cutscenes()
	gate.set_story(false)
	return rm.get_active_room_root()


func _node(room: Node, node_name: String) -> Node:
	return room.find_child(node_name, true, false) if room != null else null


## Konuşmayı sonuna kadar ilerletir; duyulan satırları döndürür.
func _drain() -> Array[String]:
	var quiet := 0
	var guard := 0
	while quiet < 8 and guard < 1500:
		guard += 1
		if dm.is_open:
			quiet = 0
			gate.clear_all_cutscenes()
			dm.advance()
		else:
			quiet += 1
		await process_frame
	return heard.duplicate()


func _touch(node: Node) -> Array[String]:
	heard.clear()
	node.on_interact(_player())
	await _drain()
	## Okuma sonrası ara sahne vb. bitmeden nesne ikinci dokunuşu yok sayar.
	var guard := 0
	while node.get("_busy") == true and guard < 300:
		guard += 1
		await process_frame
	return heard.duplicate()


func _size(said: Array[String]) -> int:
	var total := 0
	for line in said:
		total += line.length()
	return total


func _check_shorter(label: String, first: Array[String], second: Array[String]) -> void:
	check(first.size() >= 1 and second.size() == 1 and _size(second) < _size(first), "%s: second touch is one shorter line" % label,
		"%d -> %d %s" % [first.size(), second.size(), str(second)])


func _files(dir: String, ext: String, out: Array[String]) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ext):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		if d != "dev":
			_files(dir.path_join(d), ext, out)


func test_texts() -> void:
	var paths: Array[String] = []
	_files("res://scripts", ".gd", paths)
	_files("res://scenes", ".tscn", paths)
	_files("res://data/dialogue", ".json", paths)
	var all := ""
	for p in paths:
		all += FileAccess.get_file_as_string(p) + "\n"
	check(paths.size() > 100, "text scan covers the project", paths.size())
	for old in [
		"O sesi bir daha duymak için imza attın", "bedeli her seferinde unutmak", "Onu hayatta tutan oydu",
		"Klinikteki tüm saatler", "Bunu kim bıraktı?", "Yine unuttum.", "Uyu ve unut", "Çiçeği bırakanı hatırlamıyorum",
		"yedi çentik", "Yine geldin, Noroi", "O yarığa her düşüşünü saydım", "Seni daha önce de yuttu",
		"Bu sayfayı hatırlıyorum", "17 Haziran’da kapılar kilitlenince", "Her uyandığımda seni yeniden yabancı sandım",
		"Lanet bu defterin yarım kaldığı", "Klinik Kuruluşu", "bir öncekinden", "camın ardından hâlâ tıkırtı",
		"unutmamaya çalış", "Yine unuttun", "\"Neredeyim?\"", "Bir şeyi unuttum", "çok daha yaşlı",
	]:
		check(not all.contains(old), "old text gone: %s" % old)
	for now in [
		"O gece hafızanı sildiler", "Oraya ne koyduklarını kayda geçmediler", "Göğsünden ne çıkardınız öyle",
		"göğsümün solundan geliyor", "Bu tesiste yedi ses dolaşıyor", "Tesiste yedi ses dolaşıyor",
		"önce Saat, sonra Çiçek, en son Mühür", "altı çentik", "2 Aralık 1927",
		"Kalk artık. Daha bitmedi.", "Yine düştün.", "Az önce oradaydım… hâlâ nefes alıyorum.", "Ve yerdeki… benim.",
		"Gözlerim yorgun, sanki bu yolu defalarca yürümüşüm.",
	]:
		check(all.contains(now), "text present: %s" % now)
	## "Yedi ses" gerçek ruh sayısıdır; ikisi kütüphanede.
	var souls := root.get_node("SoulManager")
	check(souls.total_count() == 7 and souls.room_total("library_hall") == 2, "seven souls exist, two of them in the library")
	var hall := FileAccess.get_file_as_string("res://scenes/rooms/library_hall.tscn")
	var beat := hall.substr(hall.find("Yavaş bas."), 700)
	check(beat.substr(0, beat.find(")\n")).count("|") <= 7, "library_hall scene has at most 7 lines")


## Aynı nesne iki kez okunur: önce tam, sonra kısa.
func test_repeats() -> void:
	await _boot()
	root.get_node("PuzzleManager").mark_solved(&"mirrors_1927_walk")
	for entry in [
		[&"awakening_balcony", "Telescope"], [&"awakening_balcony", "Photo"], [&"awakening_s_room", "WallNooks1"],
		[&"decay_greenhouse", "GlassNote"], [&"library_clockroom", "Clock1927"], [&"library_clockroom", "Clock1995"],
		[&"mirrors_1927", "NightEcho"],
	]:
		var node := _node(await _enter(entry[0]), entry[1])
		if node == null:
			check(false, "%s/%s exists" % entry)
			continue
		_check_shorter("%s/%s" % entry, await _touch(node), await _touch(node))
	var intake := await _enter(&"experiment_intake")
	for relic in ["intake_file", "intake_coat"]:
		for n in intake.find_children("*", "Area2D", true, false):
			if str(n.get("relic_id")) == relic:
				_check_shorter("experiment_intake/%s" % relic, await _touch(n), await _touch(n))
	## Yetki kodunun son hanesi kısa satırda da duyulur.
	check(FileAccess.get_file_as_string("res://scenes/rooms/experiment_intake.tscn").contains("repeat_line = \"Noroi|Kabul kaydım. Köşedeki not: son hane sekiz.\""), "intake repeat keeps the digit clue")
	for spec in [[&"awakening", "pocket_watch_inspect.gd"], [&"decay_garden", "decay_flower_evidence.gd"], [&"awakening_s_room", "s_room_shrine.gd"]]:
		var found: Node = null
		for n in (await _enter(spec[0])).find_children("*", "Area2D", true, false):
			var s: Script = n.get_script()
			if s != null and s.resource_path.get_file() == spec[1]:
				found = n
		check(found != null, "%s has %s" % spec)
		if found != null:
			_check_shorter(spec[1], await _touch(found), await _touch(found))
	## Plaka ipucu: oda yeniden ziyaret edilince kısa hâli.
	var awake := await _enter(&"awakening")
	heard.clear()
	awake._plate_hint_shown = false
	awake._on_plate_body_entered(_player())
	var plate_a := await _drain()
	heard.clear()
	awake._plate_hint_shown = false
	awake._on_plate_body_entered(_player())
	_check_shorter("awakening plate hint", plate_a, await _drain())
	## Kırmızı çizgi: yetenekli ve yeteneksiz satırlar ayrı ayrı bir kez.
	await _enter(&"core_bloom_garden")
	var line: Node = get_first_node_in_group("dash_line")
	for n in get_nodes_in_group("dash_line"):
		if rm.get_active_room_root().is_ancestor_of(n):
			line = n
	check(line != null, "dash line exists")
	if line != null:
		for has_dash in [false, true]:
			gs.player_progress_knowledge["ability_shadow_dash"] = has_dash
			var takes: Array = []
			for i in 2:
				heard.clear()
				line._warned = false
				line._on_enter(_player())
				takes.append(await _drain())
			_check_shorter("dash line (dash=%s)" % has_dash, takes[0], takes[1])


## Kısa satır, sonradan açılan Shilda konuşmasını yutmaz.
func test_past_branch() -> void:
	await _boot()
	var scope := _node(await _enter(&"awakening_balcony"), "Telescope")
	await _touch(scope)
	await _touch(scope)
	gs.set_story_flag(&"shilda_past_discovered")
	var past := await _touch(scope)
	check("\n".join(past).contains("senden mi kalma?"), "Telescope: past talk still plays after the short line", past)
	_check_shorter("Telescope past talk", past, await _touch(scope))


func test_rift_code() -> void:
	await _boot()
	## ODA 01'de ölmüş oyuncu: bedenin yankısı 3-1-4'ü tüketmemeli.
	var corpse: Node = load("res://scenes/world/corpse.tscn").instantiate() if ResourceLoader.exists("res://scenes/world/corpse.tscn") else null
	check(corpse != null, "corpse scene loads")
	if corpse != null:
		gs.player_progress_knowledge["first_death_seen"] = true
		gs.player_progress_knowledge["deaths"] = 1
		var awake := await _enter(&"awakening")
		awake.add_child(corpse)
		corpse.setup_from_data({"id": "n1_c1", "room": "awakening", "position": {"x": 300, "y": 288}, "echo_id": "corpse_n1_c1", "life_index": 1})
		var said := "\n".join(await _touch(corpse))
		check(said != "" and not said.contains("üç, bir, dört"), "ODA 01 corpse does not speak 3-1-4", said.left(160))
		check(not gs.player_progress_knowledge.get("echoes_seen", []).has("awakening_rift_echo"), "ODA 01 corpse does not consume the rift echo")
		corpse.queue_free()
	var stone := _node(await _enter(&"awakening_passage"), "RiftEchoStone")
	check(stone != null, "ODA 03 has RiftEchoStone")
	if stone == null:
		return
	var first := await _touch(stone)
	check("\n".join(first).contains("üç, bir, dört"), "ODA 03 stone speaks 3-1-4 after an ODA 01 death")
	check(String(gs.player_progress_knowledge.get("memory_codes", {}).get("awakening_passage", "")) == "314", "code 314 is learned")
	check(gs.player_progress_knowledge.get("evidence", {}).has("ev_rift_314"), "3-1-4 is in the journal")
	var again := await _touch(stone)
	_check_shorter("RiftEchoStone", first, again)
	check("\n".join(again).contains("üç, bir, dört"), "short repeat still carries the number")
	## İptal edilirse de kod verilir (softlock yok).
	await _boot()
	stone = _node(await _enter(&"awakening_passage"), "RiftEchoStone")
	stone.on_interact(_player())
	await process_frame
	dm.clear()
	await _wait(0.2)
	check(String(gs.player_progress_knowledge.get("memory_codes", {}).get("awakening_passage", "")) == "314", "cancelled echo still teaches 314")
	## Eski kayıt: yankıyı ODA 01 bedeni tüketmiş. Taş yine sayıyı söyler.
	check("\n".join(await _touch(stone)).contains("üç, bir, dört"), "already-seen echo still speaks the number")


const THORN_ROOMS := [&"awakening", &"awakening_balcony", &"awakening_passage", &"decay_weight", &"decay_greenhouse",
	&"decay_shilda_wall", &"experiment_cells", &"experiment_quarantine", &"mirrors_labyrinth", &"core_threshold"]
const DEATH_WARNING := "Bir kez daha dokunursam ölürüm, bedenim burada kalır."
const THORN_ORNAMENT := "Dikenleri nabız gibi atıyor."


func _thorns(room: Node) -> Array[Node]:
	var out: Array[Node] = []
	for n in room.find_children("*", "Area2D", true, false):
		var s: Script = n.get_script()
		if s != null and s.resource_path.get_file() == "blood_thorn.gd":
			out.append(n)
	return out


## Sebepsiz ölüm olmasın: uyarı her odada, her ilk dokunuşta. Süs cümlesi kayıt başına bir kez.
func test_thorn_warning() -> void:
	await _boot()
	var ornaments := 0
	for deaths in [0, 1]:
		gs.player_progress_knowledge["deaths"] = deaths
		for room_id in THORN_ROOMS:
			var found := _thorns(await _enter(room_id))
			check(not found.is_empty(), "%s has a blood thorn" % room_id)
			for thorn in found:
				for round in 2:
					thorn._armed = false
					var said := "\n".join(await _touch(thorn))
					check(said.contains(DEATH_WARNING) and not root.get_node("DeathManager").is_dying,
						"%s/%s first touch %d (deaths=%d) warns, does not kill" % [room_id, thorn.name, round + 1, deaths], said)
					check(deaths == 0 or said.contains(thorn.body_line), "%s/%s keeps its own line" % [room_id, thorn.name])
					ornaments += said.count(THORN_ORNAMENT)
	check(ornaments == 1, "thorn ornament line plays once per save", ornaments)


func _beat(room: Node, beat: StringName) -> Node:
	for n in room.find_children("*", "", true, false):
		if n.get("beat_id") == beat:
			return n
	return null


func test_second_round_repeats() -> void:
	await _boot()
	var pm := root.get_node("PuzzleManager")
	gs.set_shilda_named(true)
	pm.mark_solved(&"mirrors_labyrinth_crossed")
	var maze := await _enter(&"mirrors_labyrinth")
	for item in ["Hint", "Shard"]:
		_check_shorter("mirrors_labyrinth/%s" % item, await _touch(_node(maze, item)), await _touch(_node(maze, item)))
	var gate_beat := _beat(await _enter(&"core_threshold"), &"core_threshold")
	check(gate_beat != null, "core_threshold beat exists")
	if gate_beat != null:
		_check_shorter("core_threshold talk", await _touch(gate_beat), await _touch(gate_beat))
	for i in 3:
		pm.mark_solved(StringName("core_seal_bond_%d" % (i + 1)))
	var seal := _beat(await _enter(&"core_seal_chamber"), &"core_seal_chamber")
	check(seal != null, "core_seal_chamber beat exists")
	if seal != null:
		var first := await _touch(seal)
		check(pm.is_solved(&"core_seal"), "seal beat still solves core_seal")
		_check_shorter("core_seal_chamber talk", first, await _touch(seal))
	var keeper := get_first_node_in_group("keeper")
	for rooms in [["library_hall", "library_page"], ["experiment_intake", "experiment_cells"], ["core", "core_threshold"]]:
		var takes: Array = []
		for room_id in rooms:
			heard.clear()
			keeper._queue_stage_talk(room_id)
			takes.append(await _drain())
		_check_shorter("stage talk %s" % rooms[0], takes[0], takes[1])
	heard.clear()
	keeper._queue_stage_talk("library_witness")
	check("\n".join(await _drain()).contains("Üçü de konuşuyor"), "library_witness keeps its own line")


## Ters odada bir ziyaret: girişten çıkışa duyulanlar ve `invert_x`in sabitliği.
func _visit_reverse() -> Dictionary:
	heard.clear()
	rm.enter_room(&"mirrors_reverse", &"default", false)
	await physics_frame
	await physics_frame
	var steady := true
	var framed := true
	var invert: Node = null
	for n in rm.get_active_room_root().find_children("*", "Area2D", true, false):
		if n.is_in_group("control_invert"):
			invert = n
	for i in 150:
		await physics_frame
		steady = steady and _player().invert_x
		framed = framed and invert != null and invert._frame.visible
		if dm.is_open and i % 10 == 0:
			dm.advance()
	await _drain()
	var inside := "\n".join(heard)
	heard.clear()
	rm.enter_room(&"mirrors_1927", &"default", false)
	await physics_frame
	await physics_frame
	var off: bool = not _player().invert_x
	var leaving := "\n".join(await _drain())
	return {"in": inside, "out": leaving, "steady": steady, "frame": framed, "off": off}


func test_invert_room() -> void:
	await _boot()
	var long_line := "Bu odada sağla sol yer değiştirmiş."
	var exit_line := "Yeniden düzgün yürüyebiliyorum."
	var visits: Array[Dictionary] = [await _visit_reverse(), await _visit_reverse()]
	check(sm.save_game(), "reverse room: save")
	OS.set_environment("TORIMON_FRESH", "0")
	sm.reset_all_runtime_state()
	check(sm.load_game(false), "reverse room: load")
	OS.set_environment("TORIMON_FRESH", "1")
	await _boot_loaded()
	visits.append(await _visit_reverse())
	for i in visits.size():
		var v := visits[i]
		var first := i == 0
		check(v["in"].count(long_line) == (1 if first else 0), "reverse visit %d: long line only on the first" % (i + 1), v["in"])
		check(v["in"].count("Yine ters.") == (0 if first else 1), "reverse visit %d: short line on every later entry" % (i + 1), v["in"])
		check(v["out"].count(exit_line) == (1 if first else 0), "reverse visit %d: exit line once per save" % (i + 1), v["out"])
		check(v["steady"] and v["frame"], "reverse visit %d: inversion and glow never drop" % (i + 1))
		check(v["off"], "reverse visit %d: controls normal outside" % (i + 1))


func _hud_objective() -> String:
	for n in current_scene.find_children("*", "", true, false):
		if n.get("_objective") is Label:
			return n.get("_objective").text
	return "<no hud>"


func _prep_final() -> void:
	var pm := root.get_node("PuzzleManager")
	root.get_node("EndingManager").reset_for_smoke()
	for id in [&"core_seal", &"awakening_corpse_plate", &"awakening_passage_rings"]:
		pm.mark_solved(id)
	gs.set_world_flag(&"seal_shard_1", true)
	gs.set_world_flag(&"seal_shard_2", true)
	gs.player_progress_knowledge["ability_soul_slash"] = true
	gs.player_progress_knowledge["echoes_seen"] = ["awakening_rift_echo"]
	gs.set_shilda_named(true)


func test_souls_objective() -> void:
	await _boot()
	_prep_final()
	await _enter(&"core")
	var flowing := "Ruhlar kristale akıyor."
	var ready := "Ruhlar arındı. Mührü kırmak için kristale son kez dokun."
	var defense := get_first_node_in_group("core_defense")
	var crystal := get_first_node_in_group("core_crystal")
	defense.start()
	await _wait(0.3)
	var guard := 0
	while defense.is_active() and guard < 40:
		guard += 1
		defense.debug_clear_wave()
		await process_frame
	check(defense.is_collecting(), "ODA 30: souls are flowing")
	var early := 0
	var frames := 0
	while defense.is_collecting() and frames < 1200:
		frames += 1
		if _hud_objective() != flowing or crystal.is_ready_for_final():
			early += 1
		await process_frame
	check(frames > 5 and early == 0, "ODA 30: HUD says the souls are flowing until the crystal is ready", "%d frames, %d wrong" % [frames, early])
	await process_frame
	await process_frame
	check(crystal.is_ready_for_final() and _hud_objective() == ready, "ODA 30: HUD switches to the last touch by itself", _hud_objective())
	await _drain()
	check(sm.save_game(), "ODA 30: save")
	OS.set_environment("TORIMON_FRESH", "0")
	sm.reset_all_runtime_state()
	check(sm.load_game(false), "ODA 30: load")
	OS.set_environment("TORIMON_FRESH", "1")
	await _boot_loaded()
	await _enter(&"core")
	check(_hud_objective() == ready and get_first_node_in_group("core_crystal").is_ready_for_final(), "ODA 30: after load the last touch is open", _hud_objective())


## Bahçedeki gerçek seçim konuşmasını sürer. pick < 0: bahçeye hiç uğranmaz.
func _choose_in_garden(pick: int) -> void:
	var garden := await _enter(&"core_bloom_garden")
	## Perde geçişi ayrı denetlenir (v123_p2_audit p2); burada yalnız konuşma sürülür.
	root.get_node("PuzzleManager").mark_solved(&"core_bloom_weight")
	for n in garden.find_children("*", "Area2D", true, false):
		if n.has_method("_ask_final_choice"):
			n.on_interact(_player())
			var guard := 0
			while n._busy and guard < 900:
				guard += 1
				if dm.has_choices():
					dm.choose_now(pick)
				elif dm.is_open:
					dm.advance()
				await process_frame
			await _drain()
			return
	check(false, "garden choice node exists")


func test_final_choice() -> void:
	var offer := "Bana… güvenebilir misin?"
	## [ad, bahçe seçimi, beklenen satır, teklif çıkar mı]
	for c in [["alone", 1, "Kristal orada. Yolunu kesmeyeceğim.", false], ["together", 0, "Kristal önümüzde. Hazırsan yaklaş.", false],
			["no choice", -1, offer, true], ["together, trust not recorded", -2, offer, true]]:
		await _boot()
		_prep_final()
		if c[1] >= 0:
			await _choose_in_garden(c[1])
			check(gs.get_world_flag(&"final_choice_together", null) == (c[1] == 0), "ODA 29 %s: choice is recorded" % c[0])
		elif c[1] == -2:
			gs.set_world_flag(&"final_choice_together", true)
		await _enter(&"core")
		var keeper := get_first_node_in_group("keeper")
		for round in 2:
			var said := "\n".join(await _touch(keeper))
			if round == 0 or not c[3]:
				check(said.contains(c[2]) and said.contains(offer) == c[3], "ODA 30 after '%s' (touch %d)" % [c[0], round + 1], said)
			else:
				check(said != "" and not said.contains(offer), "ODA 30 after '%s': offer plays once" % c[0], said)


func test_memory_book_and_horizon() -> void:
	## 1) CinematicOverlay cs05 + cs06 kayitlari ve fallback cozumu.
	var co = load("res://scripts/ui/cinematic_overlay.gd")
	check(co != null, "CinematicOverlay loads")
	if co != null:
		var cut: Dictionary = co.CUTSCENES
		for cid in ["cs05_memory_book", "cs06_new_horizon", "cs06_new_horizon_apart"]:
			check(cut.has(cid) and (cut[cid] as Array).size() >= 2, "CUTSCENES has %s" % cid)
		for i in co.Shots.shots("cs06_new_horizon_apart").size():
			var pic := String(co.resolve_picture_path("cs06_new_horizon_apart", i))
			check(pic.contains("/shots/cs06_new_horizon") and ResourceLoader.exists(pic),
				"cs06_new_horizon_apart resolves picture %d cleanly" % (i + 1), pic)
		var cs06_sub := " ".join(cut.get("cs06_new_horizon", []))
		check(cs06_sub.contains("Kızıl Ay"), "cs06_new_horizon mentions Kızıl Ay hook")

	## 2) Shilda insan formu ongorusu (core_threshold.json).
	var ct_raw := FileAccess.get_file_as_string("res://data/dialogue/core_threshold.json")
	check(ct_raw.contains("yeniden insan formuna döneceğim") and ct_raw.contains("ilk kez özgür olacağım"),
		"core_threshold.json foreshadows Shilda returning to mortal human form")

	## 3) ODA 13 Unutulanlarin Kitabi akisi + HUD tooltip/flash + DeathManager tepkisi.
	await _boot()
	var pm := root.get_node("PuzzleManager")
	var death := root.get_node("DeathManager")
	var hud := get_first_node_in_group("hud")
	check(hud != null and hud.has_method("flash_memory_book"), "HUD exposes flash_memory_book")
	## ODA 13 oncesi: ilk olmayan donuste tek non-spammy erozyon toasti.
	death.cinematic = false
	death.reset_death_loop()
	var toast_before: int = (hud.get("_toast_shown_log") as Array).size() if hud else 0
	death._notify_respawn_memory()
	death._notify_respawn_memory() ## ikinci cagri ayni dongude spam yapmamali
	var queue_now: Array = hud.get("_toast_queue") if hud else []
	var shown_now: Array = hud.get("_toast_shown_log") if hud else []
	var combined_pre := "\n".join(queue_now) + "\n" + "\n".join(shown_now.slice(toast_before))
	check(combined_pre.contains("silikleşiyor"), "pre-book non-first respawn queues subtle erosion toast", combined_pre)
	check(combined_pre.count("silikleşiyor") == 1, "pre-book erosion toast does not spam in same loop", combined_pre)

	## ODA 13 bulmacasi: sayfa sirasi dogrulaninca Unutulanlarin Kitabi acilir.
	pm.mark_solved(&"library_clockroom")
	await _enter(&"library_page")
	var puzzle := get_first_node_in_group("page_order_puzzle")
	check(puzzle != null, "library_page has page_order_puzzle")
	if puzzle != null:
		puzzle.set("_slots", Array(puzzle.ORDER).duplicate())
		puzzle.call("_on_verify")
		var guard := 0
		while (bool(puzzle.get("_verifying")) or dm.is_open) and guard < 1200:
			guard += 1
			if dm.is_open:
				gate.clear_all_cutscenes()
				dm.advance()
			await process_frame
		await _wait(0.05)
	check(pm.is_solved(&"library_page_order"), "ODA 13: library_page_order solved")
	check(bool(gs.get_world_flag(&"experiment_unlocked", false)), "ODA 13: experiment_unlocked set")
	check(gs.has_story_flag(&"memory_book_taken"), "ODA 13: memory_book_taken story flag set")
	check(gs.player_progress_knowledge.get("evidence", {}).has("ev_memory_book"), "ODA 13: ev_memory_book added")
	check(CinematicOverlay.has_seen(self, "cs05_memory_book"), "ODA 13: cs05_memory_book marked seen")
	if hud != null:
		check(String(hud.btn_journal.tooltip_text) == "Unutulanların Kitabı", "HUD journal tooltip switches to Unutulanların Kitabı", hud.btn_journal.tooltip_text)
		## ODA 13 sonrasi yeniden dogusta kitap parilti + toast tetikler.
		var before_restore: int = (hud.get("_toast_shown_log") as Array).size()
		death._notify_respawn_memory()
		var after_restore := "\n".join(hud.get("_toast_queue")) + "\n" + "\n".join((hud.get("_toast_shown_log") as Array).slice(before_restore))
		check(after_restore.contains("Unutulanların Kitabı anıları geri getirdi"), "post-book respawn triggers memory book restore toast", after_restore)


func test_saved_flags() -> void:
	await _boot()
	var keys := ["garden_flower_seen", "awakening_plate_hint_seen", "dash_line_n1_dash", "pocket_watch_seen",
		"blood_thorn_seen", "core_threshold_talk", "stage_talk_library", "stage_talk_experiment", "stage_talk_core",
		"invert_spoke_mirrors_reverse", "invert_exit_mirrors_reverse"]
	for k in keys:
		gs.player_progress_knowledge[k] = true
	gs.player_progress_knowledge["lore_seen"] = ["balcony_view", "balcony_view#past"]
	gs.player_progress_knowledge["relics"] = {"clock_1927": true}
	check(sm.save_game(), "save_game succeeds")
	sm.reset_all_runtime_state()
	check(not bool(gs.player_progress_knowledge.get(keys[0], false)), "new game clears the flags")
	check(sm.load_game(false), "load_game succeeds")
	for k in keys:
		check(bool(gs.player_progress_knowledge.get(k, false)), "flag survives save/load: %s" % k)
	check(gs.player_progress_knowledge.get("lore_seen", []).has("balcony_view#past"), "branch key survives save/load")
	check(bool(gs.player_progress_knowledge.get("relics", {}).get("clock_1927", false)), "relic flag survives save/load")
	## Eski kayıt: yeni anahtarlar yok.
	for k in keys:
		gs.player_progress_knowledge.erase(k)
	gs.player_progress_knowledge["lore_seen"] = ["balcony_view"]
	check(sm.save_game() and sm.load_game(false), "old save without the new flags loads")
	await _boot_loaded()
	var scope := _node(await _enter(&"awakening_balcony"), "Telescope")
	check(scope != null and (await _touch(scope)).size() >= 1, "old save: telescope still answers")


func _boot_loaded() -> void:
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.35)
	dm.clear()
	gate.set_story(false)
