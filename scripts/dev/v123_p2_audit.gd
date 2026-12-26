extends SceneTree
## v1.23 P2 denetimi: p1 köprü bedeni halesi, p2 bahçe perdesi, p3 yetenek ve raf göçleri, p4 kasa fotoğrafı,
## p5 cs01 altyazıları, p6 sargı repliği, p7 günlük ipucu sınırı, p8 Shilda ritmi, p9 labirent dikeni.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/v123_p2_audit.gd -- [p1 .. p9]
## Görüntü (ekransız gamescope): ... -s res://scripts/dev/v123_p2_audit.gd -- capture <mutlak_klasör>
const GameSettingsScript := preload("res://scripts/autoload/game_settings.gd")
const Overlay := preload("res://scripts/ui/cinematic_overlay.gd")

var failures := 0
var passes := 0
var heard: Array[String] = []
var gs: Node
var gate: Node
var pm: Node
var dm: Node
var rm: Node
var sm: Node
var death: Node
var inp: Node
var player: CharacterBody2D


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	call_deferred("_run")


func check(ok: bool, label: String, detail: Variant = "") -> void:
	print("V123P2 ", "PASS " if ok else "FAIL ", label, " ", detail)
	if ok:
		passes += 1
	else:
		failures += 1


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _run() -> void:
	sm = root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("V123P2 SKIP (run with TORIMON_TEST=1)")
		quit(1)
		return
	gs = root.get_node("GameState")
	gate = root.get_node("UiGate")
	pm = root.get_node("PuzzleManager")
	dm = root.get_node("DialogueManager")
	rm = root.get_node("RoomManager")
	death = root.get_node("DeathManager")
	inp = root.get_node("MobileInputManager")
	dm.line_shown.connect(func(who: String, text: String): heard.append("%s|%s" % [who, text.replace("\n", " ")]))
	var args := OS.get_cmdline_user_args()
	if args.has("capture"):
		await _capture(args[args.size() - 1])
	else:
		for i in range(1, 10):
			var id := "p%d" % i
			if args.is_empty() or args.has(id):
				print("V123P2 --- ", id)
				await call("_test_" + id)
	sm.delete_all_save_files()
	print("V123P2 DONE passes=%d failures=%d" % [passes, failures])
	quit(1 if failures else 0)


func _boot() -> void:
	dm.clear()
	gate.clear_all_cutscenes()
	gate.set_story(false)
	sm.reset_all_runtime_state()
	gs.player_progress_knowledge["awakening_mystery_seen"] = true
	change_scene_to_file("res://scenes/main/main.tscn")
	await process_frame
	await _wait(0.35)
	_quiet()
	player = current_scene.get_node("Player")


func _quiet() -> void:
	dm.clear()
	gate.clear_all_cutscenes()
	gate.set_story(false)


func _enter(id: StringName) -> Node:
	rm.enter_room(id, &"default", false)
	await _wait(0.3)
	_quiet()
	return rm.get_active_room_root()


func _place(pos: Vector2) -> void:
	player.velocity = Vector2.ZERO
	player.global_position = pos
	player.force_update_transform()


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


## Dikene iki kez dokunup gerçek ölümle köprü bedenini kurar.
func _die_on_bridge(room: Node) -> Node2D:
	var thorn := room.find_child("BridgeThorn", true, false) as Node2D
	_place(Vector2(thorn.global_position.x - 20.0, minf(thorn.global_position.y, 288.0)))
	await _wait(0.2)
	for i in 2:
		thorn.on_interact(player)
		await _drain()
	## Önce ölümün başladığını, sonra yeniden doğuşun bittiğini gör (kare hızından bağımsız).
	var saw_dying := false
	var limit := Time.get_ticks_msec() + 25000
	while Time.get_ticks_msec() < limit:
		await process_frame
		if dm.is_open:
			dm.advance()
		if death.is_dying:
			saw_dying = true
		elif saw_dying and not bool(player.get("_input_locked")):
			break
	check(saw_dying and not death.is_dying, "thorn death and rebirth completed")
	return thorn


func _bridge_corpse() -> Node2D:
	for n in get_nodes_in_group("corpse"):
		if String(n.get("_anchor_plate")) == "corpse_bridge" and not n.is_queued_for_deletion():
			return n
	return null


func _hud() -> Node:
	return get_first_node_in_group("hud")


## ---------------------------------------------------------------- p1
func _test_p1() -> void:
	await _boot()
	var room := await _enter(&"awakening_balcony")
	await _die_on_bridge(room)
	room = await _enter(&"awakening_balcony")
	await _check_bridge_corpse("after death")
	## Aynı durum kayıttan yüklenince de kurulmalı.
	root.get_node("CorpseManager").rebuild_world_corpses()
	await _wait(0.3)
	await _check_bridge_corpse("after rebuild")
	## Sıradan beden halesini korur.
	var plain: Dictionary = (gs.world_memory_state["corpses"][0] as Dictionary).duplicate(true)
	plain["id"] = "p2_plain"
	plain["position"] = {"x": 300.0, "y": 288.0}
	for key in ["anchored", "anchoring", "anchor_plate"]:
		plain.erase(key)
	gs.world_memory_state["corpses"].append(plain)
	root.get_node("CorpseManager").rebuild_world_corpses()
	await _wait(0.3)
	var found := false
	for n in get_nodes_in_group("corpse"):
		if String(n.get("corpse_id")) == "p2_plain":
			found = true
			var glow := n.get_node_or_null("InteractGlow") as Sprite2D
			check(glow != null and glow.texture != null, "p1 ordinary corpse keeps its halo")
	check(found, "p1 ordinary corpse spawned")


func _check_bridge_corpse(tag: String) -> void:
	var c := _bridge_corpse()
	check(c != null, "p1 bridge corpse exists (%s)" % tag)
	if c == null:
		return
	var glow := c.get_node_or_null("InteractGlow") as Sprite2D
	check(glow != null and glow.is_in_group(&"interact_glow") and glow.texture == null, "p1 bridge corpse has no halo but stays in the touch group (%s)" % tag)
	check(c.get_node_or_null("InteractNameLabel") is Label, "p1 bridge corpse keeps its label (%s)" % tag)
	_place(Vector2(c.global_position.x - 12.0, c.global_position.y - 2.0))
	await _wait(0.35)
	_quiet()
	var hud := _hud()
	var at: Vector2 = hud.get_viewport().get_canvas_transform() * (c.global_position + Vector2(0, -8))
	var hit: Variant = hud._world_tap_target(at)
	check(hit == c, "p1 bridge corpse is still tappable (%s)" % tag, hit)


## ---------------------------------------------------------------- p2
func _dash_through(x0: float) -> void:
	inp.clear_held_inputs()
	inp.set_move_vector(Vector2.ZERO)
	_place(Vector2(x0, 288))
	player.face_direction(1.0)
	await _wait(0.6)
	_quiet()
	_place(Vector2(x0, 288))
	player.face_direction(1.0)
	player.set("_dash_cd", 0.0)
	inp.press_dash()
	await _wait(0.5)


func _test_p2() -> void:
	await _boot()
	gs.player_progress_knowledge["ability_shadow_dash"] = false
	var room := await _enter(&"core_bloom_garden")
	var veil := room.find_child("BloomVeil", true, false) as Node2D
	var choice := room.find_child("Reconcile", true, false)
	check(veil != null and choice != null, "p2 curtain and flower exist")
	var start := veil.global_position.x - 40.0
	await _dash_through(start)
	## Perde oyuncuyu HOLD_X (22) uzaklıkta tutar: temas var, geçiş yok.
	check(player.global_position.x > veil.global_position.x - 24.0, "p2 normal dash reaches the curtain (precondition)", player.global_position.x)
	check(player.global_position.x < veil.global_position.x, "p2 normal dash is held on its own side", player.global_position.x)
	check(not pm.is_solved(&"core_bloom_weight") and not veil.is_open(), "p2 normal dash does not open the curtain")
	_quiet()
	heard.clear()
	choice.on_interact(player)
	var said := "\n".join(await _drain())
	check(not pm.is_solved(&"core_bloom_weight"), "p2 touching the flower does not solve the curtain, even under test")
	check(said.contains("kırmızı perdeden") and not pm.is_solved(&"core_bloom_order"), "p2 flower sends the player back to the curtain", said)
	gs.player_progress_knowledge["ability_shadow_dash"] = true
	await _dash_through(start)
	check(pm.is_solved(&"core_bloom_weight") and veil.is_open(), "p2 Shadow Dash opens the curtain", player.global_position.x)


## ---------------------------------------------------------------- p3
func _load_with(room: String, visited: Variant, include_visited: bool = true) -> Variant:
	sm.reset_all_runtime_state()
	sm.delete_all_save_files()
	var progress := {"deaths": 1}
	if include_visited:
		progress["rooms_visited"] = visited
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(String(sm.SAVE_PATH).get_base_dir()))
	var f := FileAccess.open(sm.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({
		"version": sm.SAVE_VERSION, "player_progress_knowledge": progress, "world_memory_state": {},
		"character_current_life_knowledge": {"room": room, "checkpoint_room": room},
	}))
	f.close()
	if sm.load_committed(false) != true:
		return "load failed"
	return bool(gs.player_progress_knowledge.get("ability_shadow_dash", false))


func _test_p3() -> void:
	for c in [
		["went past, walked back", "mirrors_gallery", ["mirrors_shrine", "mirrors_1927", "core_threshold"], true],
		["standing past the shrine, no list", "core_threshold", [], true],
		["never got to the shrine", "mirrors_gallery", ["awakening", "mirrors_reverse", "mirrors_gallery"], false],
		["reached the shrine only", "mirrors_shrine", ["mirrors_labyrinth", "mirrors_shrine"], false],
		["retired room past the shrine", "mirrors_gallery", ["core_ascent"], true],
		["retired vault room", "awakening", ["core_last_record"], true],
		["retired rooms before the shrine", "mirrors_gallery", ["mirrors_dual", "mirrors_inverse_hall"], false],
		["unknown ids", "mirrors_gallery", ["no_such_room", ""], false],
		["list is a string", "mirrors_gallery", "core", false],
		["list is null", "mirrors_gallery", null, false],
		["list is a dictionary", "mirrors_gallery", {"core": true}, false],
		["mixed junk, never past", "mirrors_gallery", [null, 5, {"a": 1}, ["core"], "mirrors_shrine"], false],
		["mixed junk, went past", "mirrors_gallery", [null, 5, {"a": 1}, "core_threshold"], true],
	]:
		var got: Variant = _load_with(c[1], c[2])
		check(got is bool and got == c[3], "p3 %s -> %s" % [c[0], c[3]], got)
	var missing: Variant = _load_with("mirrors_gallery", null, false)
	check(missing is bool and missing == false, "p3 rooms_visited missing -> false", missing)
	## Ruh Kesimi ve raf sırası aynı kurala uyar: geçip geri yürüyen kayıt alır, oraya hiç geçmemiş kayıt almaz.
	for c in [
		["walked back past both", "awakening", ["library_page", "library_forbidden_wing", "experiment_cells"], true, true],
		["reached the wing only", "awakening", ["library_page", "library_forbidden_wing"], false, true],
		["reached the shelves only", "awakening", ["library_page"], false, false],
		["fresh save", "awakening", ["awakening"], false, false],
		["standing past both, no list", "experiment_cells", [], true, true],
		["broken list", "awakening", "experiment_cells", false, false],
	]:
		_load_with(c[1], c[2])
		var soul := bool(gs.player_progress_knowledge.get("ability_soul_slash", false))
		var shelf := bool((gs.world_memory_state.get("puzzles", {}) as Dictionary).get("library_shelf_order", false))
		check(soul == c[3] and shelf == c[4], "p3 %s -> soul %s, shelf %s" % [c[0], c[3], c[4]], [soul, shelf])
	## Bellekteki listede StringName de olabilir.
	for c in [[[&"core_threshold"], true], [[&"mirrors_gallery"], false]]:
		sm.reset_all_runtime_state()
		gs.character_current_life_knowledge["room"] = &"mirrors_gallery"
		gs.player_progress_knowledge["rooms_visited"] = c[0]
		sm._migrate_shadow_dash_for_late_rooms()
		check(bool(gs.player_progress_knowledge.get("ability_shadow_dash", false)) == c[1], "p3 StringName list %s -> %s" % c)


## ---------------------------------------------------------------- p4
func _test_p4() -> void:
	sm.reset_all_runtime_state()
	var dd := root.get_node("DialogueData")
	for c in [["both", true, true, "iki yarısı"], ["balcony only", true, false, "Balkondaki yarım"],
			["coat only", false, true, "Paltomdaki yarım"], ["none", false, false, "Belgenin kenarına"]]:
		gs.player_progress_knowledge["lore_seen"] = ["balcony_photo"] if c[1] else []
		gs.player_progress_knowledge["relics"] = {"intake_coat": true} if c[2] else {}
		var text := ""
		var lines: Array = dd.get_set(&"core_memory_vault", &"vault_dust")
		for line in lines:
			text += String(line[1]) + "\n"
		check(lines.size() == 10 and text.contains(c[3]) and text.contains("«Sesini kaybetmeyeceğim.»"), "p4 vault text fits: %s" % c[0])
		if not (c[1] or c[2]):
			check(not text.contains("otoğraf"), "p4 no photo is mentioned when none was seen")
	## Kimlikler gerçek nesnelere bağlı; sabit satırlar isteğe bağlı fotoğrafı varsaymaz.
	check(FileAccess.get_file_as_string("res://scenes/rooms/awakening_balcony.tscn").contains("lore_id = &\"balcony_photo\""), "p4 balcony photo id is real")
	check(FileAccess.get_file_as_string("res://scenes/rooms/experiment_intake.tscn").contains("relic_id = \"intake_coat\""), "p4 coat id is real")
	check(not FileAccess.get_file_as_string("res://scenes/rooms/core_memory_vault.tscn").to_lower().contains("fotoğraf"), "p4 fixed vault lines do not assume a photo")


## ---------------------------------------------------------------- p5
func _test_p5() -> void:
	## Satırlar artık dokunuşla ilerliyor: okuma süresi oyuncunundur, burada satır uzunluğu korunur.
	var lines: Array = Overlay.CUTSCENES["cs01_awakening_rift"]
	var talk := FileAccess.get_file_as_string("res://data/dialogue/awakening_vigil.json")
	check(lines.size() >= 5, "p5 cs01 keeps its lines", lines.size())
	for text: String in lines:
		check(text.length() > 0 and text.length() <= 60, "p5 line is one short thought", text.length())
		check(not talk.contains(text), "p5 subtitle does not repeat the vigil talk", text)
		for banned in ["Shilda", "X'", "kapı", "izimi"]:
			check(not text.contains(banned), "p5 subtitle has no '%s'" % banned)


## ---------------------------------------------------------------- p6
func _test_p6() -> void:
	await _boot()
	await _enter(&"awakening")
	var keeper := get_first_node_in_group("keeper")
	for with_book in [false, true]:
		gs.set_story_flag(&"memory_book_taken", with_book)
		gs.world_memory_state["keeper_bandage_line_pending"] = true
		keeper.visible = true
		keeper.presence = "present"
		_quiet()
		heard.clear()
		keeper._maybe_bandage_line()
		var said := "\n".join(await _drain())
		check(said.contains("Vurduğun yer hâlâ ağrıyor."), "p6 bandage line is spoken (book=%s)" % with_book, said)
		check(said.contains("Sen unuttun") != with_book and said.contains("kitabına yaz") == with_book, "p6 second line fits (book=%s)" % with_book)
		check(gs.world_memory_state["keeper_bandage_line_pending"] == false, "p6 line is spoken once (book=%s)" % with_book)


## ---------------------------------------------------------------- p7
func _test_p7() -> void:
	var saved: int = GameSettingsScript.hint_level
	## 1) Kitap öncesi kilitli hâl (stuck < 3) ve 3 takılmada acil ipucu hâli.
	await _boot()
	await _enter(&"awakening")
	GameSettingsScript.hint_level = 2
	var journal := get_first_node_in_group("journal_ui")
	journal.open_journal()
	await process_frame
	var btn := journal.find_child("NextHintBtn", true, false) as Button
	if btn == null:
		btn = journal.get("_hint_next_btn")
	journal._on_entry_selected(0)
	check(not pm.is_journal_hint_fully_unlocked() and not pm.is_emergency_hint_unlocked(&"awakening_corpse_plate"),
		"p7 pre-book locked before 3 stucks")
	check(String(journal._entries[0].get("body", "")).contains("Sayfalar henüz boş") and btn != null and not btn.visible,
		"p7 pre-book shows locked text and hides NextHintBtn", journal._entries[0].get("body", ""))
	journal.close_journal()
	## 3 kez takılma (2 ölüm + 1 hata) → tek acil ipucu, NextHintBtn hâlâ gizli.
	gs.world_memory_state["hint_deaths"] = {"awakening_corpse_plate": 2}
	gs.world_memory_state["hint_fails"] = {"awakening_corpse_plate": 1}
	check(pm.puzzle_stuck_count(&"awakening_corpse_plate") == 3 and pm.is_emergency_hint_unlocked(&"awakening_corpse_plate"),
		"p7 pre-book 3 stucks unlocks emergency hint")
	journal.open_journal()
	await process_frame
	journal._on_entry_selected(0)
	check(String(journal._entries[0].get("body", "")).contains("Acil İpucu") and not btn.visible,
		"p7 emergency hint shown and NextHintBtn remains hidden", journal._entries[0].get("body", ""))
	journal.close_journal()
	## 2) Kitap alındıktan sonra (memory_book_taken = true): tam 3 kademeli sistem + hint_level sınırı.
	for level in 3:
		await _boot()
		gs.set_story_flag(&"memory_book_taken", true)
		await _enter(&"awakening")
		GameSettingsScript.hint_level = level
		var cap := level + 1
		journal = get_first_node_in_group("journal_ui")
		journal.open_journal()
		await process_frame
		btn = journal.find_child("NextHintBtn", true, false) as Button
		if btn == null:
			btn = journal.get("_hint_next_btn")
		journal._on_entry_selected(0)
		check(btn != null and btn.visible, "p7 level %d: hint button is shown" % level)
		var presses := 0
		while not btn.disabled and presses < 6:
			var before := int(journal._entries[0]["tier"])
			btn.pressed.emit()
			await process_frame
			if before == 2:
				## Tam çözüm onay ister; hemen gelen ikinci dokunuş da onay sayılmaz.
				check(int(journal._entries[0]["tier"]) == 2 and btn.text.contains("Emin misin"), "p7 level %d: solution asks to confirm" % level, btn.text)
				btn.pressed.emit()
				await process_frame
				check(int(journal._entries[0]["tier"]) == 2, "p7 level %d: double tap does not confirm" % level)
				await create_timer(0.6, true, false, true).timeout
				btn.pressed.emit()
				await process_frame
			presses += 1
			await create_timer(0.6, true, false, true).timeout
			check(int(journal._entries[0]["tier"]) == before + 1, "p7 level %d: press %d opens a new tier" % [level, presses])
		check(presses == cap - 1 and int(journal._entries[0]["tier"]) == cap, "p7 level %d: stops at tier %d" % [level, cap], presses)
		check(btn.disabled and btn.text.contains("Ayarlarda") == (cap < 3), "p7 level %d: disabled label tells why" % level, btn.text)
		var font := btn.get_theme_font("font")
		var width := font.get_string_size(btn.text, HORIZONTAL_ALIGNMENT_LEFT, -1, btn.get_theme_font_size("font_size")).x
		check(width <= btn.size.x, "p7 level %d: label fits the button" % level, [width, btn.size.x])
		journal.close_journal()
	GameSettingsScript.hint_level = saved


## ---------------------------------------------------------------- p8
func _test_p8() -> void:
	var re := RegEx.create_from_string("^[^.?!…]{1,30}[.!?] [^.?!…]{1,30}[.!?]$")
	for c in [["awakening_vigil", "meeting"], ["decay_garden", "garden_bench"], ["decay_greenhouse", "shared_seal"]]:
		var sets: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/%s.json" % c[0]))["sets"]
		var total := 0
		var short := 0
		for slot in sets[c[1]]:
			var options: Array = slot["variants"] if slot.has("variants") else [slot]
			if String(options[0]["s"]) != "@shilda":
				continue
			total += 1
			if options.any(func(o): return re.search(String(o["t"])) != null):
				short += 1
		check(total > 0 and float(short) / total <= 0.35, "p8 rhythm %s/%s" % c, "%d/%d" % [short, total])


## ---------------------------------------------------------------- p9
func _test_p9() -> void:
	await _boot()
	var room := await _enter(&"mirrors_labyrinth")
	var thorn := room.find_child("BridgeThorn", true, false) as Node2D
	var spr := thorn.get_node("Sprite2D") as Sprite2D
	var bottom := spr.global_position.y + spr.texture.get_height() * 0.5
	check(is_equal_approx(bottom, 270.0), "p9 thorn sprite stands on the step top", bottom)
	check(spr.global_position == spr.global_position.round(), "p9 thorn sprite is on whole pixels", spr.global_position)
	var cs := thorn.get_node("CollisionShape2D") as CollisionShape2D
	check(thorn.position == Vector2(880, 270) and cs.position == Vector2.ZERO and (cs.shape as RectangleShape2D).size == Vector2(44, 18), "p9 touch area is unchanged")
	## Diğer dikenler oda zeminine basmaya devam eder.
	room = await _enter(&"awakening_balcony")
	thorn = room.find_child("BridgeThorn", true, false) as Node2D
	spr = thorn.get_node("Sprite2D") as Sprite2D
	check(is_equal_approx(spr.global_position.y + spr.texture.get_height() * 0.5, 288.0), "p9 balcony thorn still stands on the floor")


## ---------------------------------------------------------------- Görüntü
func _shot(out: String, label: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out.path_join(label + ".png"))


func _capture(out: String) -> void:
	DirAccess.make_dir_recursive_absolute(out)
	await _boot()
	var room := await _enter(&"mirrors_labyrinth")
	_place(Vector2(820, 268))
	await _wait(1.2)
	_quiet()
	await _shot(out, "p9_labyrinth_thorn")
	room = await _enter(&"awakening_balcony")
	await _die_on_bridge(room)
	room = await _enter(&"awakening_balcony")
	var c := _bridge_corpse()
	for i in 12:
		_place(Vector2(c.global_position.x - 6.0, c.global_position.y - 16.0))
		await _wait(0.3)
		_quiet()
	print("V123P2 capture player=", player.global_position, " corpse=", c.global_position)
	await _shot(out, "p1_bridge_corpse")
	var saved: int = GameSettingsScript.hint_level
	await _boot()
	await _enter(&"awakening")
	## Açılış kayıtlı ayarı yükler; sınır ondan sonra kurulur.
	GameSettingsScript.hint_level = 0
	var journal := get_first_node_in_group("journal_ui")
	journal.open_journal()
	await _wait(0.6)
	journal._on_entry_selected(0)
	await _shot(out, "p7_journal_limit")
	GameSettingsScript.hint_level = saved
