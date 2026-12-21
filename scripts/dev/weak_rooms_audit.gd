extends SceneTree
## Zayıf oda cilası: ipuçları/delil/bulmaca öğeleri sahnede var mı, kilitler çözülebilir mi.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/weak_rooms_audit.gd
var failures := 0


func check(ok: bool, label: String) -> void:
	print("WR ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _initialize() -> void:
	call_deferred("_run")


func _scene(room: String) -> Node:
	var ps := load("res://scenes/rooms/%s.tscn" % room) as PackedScene
	return ps.instantiate() if ps else null


func _src(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _lore(room: Node, lore_id: String) -> Node:
	for n in room.find_children("*", "Area2D", true, false):
		if "lore_id" in n and String(n.get("lore_id")) == lore_id:
			return n
	return null


func _run() -> void:
	var pm := root.get_node("PuzzleManager")

	# core (Paket B+): girişteki eski Yankı Sunağı kaldırıldı; CoreCrystal + CoreDefense + BackGarden doğrudan mevcut.
	var core := _scene("core")
	check(core != null, "core scene loads")
	if core:
		var crystal := core.find_child("CoreCrystal", true, false)
		var defense := core.find_child("CoreDefense", true, false)
		var back := core.find_child("BackGarden", true, false)
		check(crystal != null and defense != null and back != null, "core: crystal+defense+back_door exist")
		check(core.find_child("EchoAltar", true, false) == null and core.find_child("EchoGate", true, false) == null, "core: retired entry altar/gate absent")
		core.free()
	check(pm.get_hints(&"core_defense").has("explicit"), "core: defense hint entry has explicit text")
	check(pm.ROOM_PUZZLES["core"].has(&"core_defense"), "core: ROOM_PUZZLES lists core_defense")

	# decay_vines: giriş tabelası hedefi söyler.
	for pair in [["decay_vines", "decay_vines_sign"]]:
		var r := _scene(pair[0])
		var lp := _lore(r, pair[1]) if r else null
		check(lp != null and lp.lines.size() >= 1, "%s: lore %s present" % [pair[0], pair[1]])
		if lp:
			for l in lp.lines:
				check(String(l).length() <= 120, "%s: line <=120 chars (%d)" % [pair[1], String(l).length()])
		if r:
			r.free()

	# cells (Paket B+): Subject14Record Denek 14 izini taşır.
	var cells := _scene("experiment_cells")
	if cells:
		var rec := cells.find_child("Subject14Record", true, false)
		var cells_txt := _src("res://scenes/rooms/experiment_cells.tscn")
		check(rec != null and cells_txt.contains("Denek 14"), "cells: Subject14Record carries the Denek 14 trace")
		cells.free()

	# library_page: kartlar olay başlığı + cümlesi taşır (numara/cevap sızıntısı yok); library_hall Arşivci raf sırasını verir.
	var po := _src("res://scripts/story/page_order_puzzle.gd")
	check(po.contains("Deney başlatıldı") and po.contains("Kapı kapatıldı") and po.contains("Mühür devreye girdi") and not po.contains("Kayıt I —"), "page order: cards have unnumbered event titles")
	check(po.contains("Kayıtları olayların gerçekleştiği sıraya diz.") and not po.contains("Önce deney, sonra kapı, sonda mühür"), "page order: neutral chronological prompt without answer leak")
	var hall := _src("res://scenes/rooms/library_hall.tscn")
	check(hall.contains("önce Saat, sonra Çiçek, en son Mühür"), "library_hall HallBeat gives shelf order")
	check(not hall.contains('body = "Önce deney, sonra kapı."'), "library_hall: old Kayıt B line gone")
	var q := _src("res://scenes/rooms/experiment_quarantine.tscn")
	check(not q.contains("Sis canlıyı sever.") and q.contains("kalkan"), "quarantine: line matches corpse-shield logic")

	# mirrors_reverse tepkileri + unbroken konuşma uzunluğu.
	var rev := _scene("mirrors_reverse")
	if rev:
		var z := rev.find_child("InvertZone", true, false)
		check(z != null and String(z.enter_line) != "" and String(z.exit_line) != "", "mirrors_reverse: enter+exit reaction lines")
		rev.free()
	var sb := _src("res://scripts/story/story_beat.gd")
	var a := sb.find("func _mirrors_unbroken()")
	var b := sb.find("var ok: bool = await DialogueManager.dialogue_finished", a)
	var seg := sb.substr(a, b - a)
	var n := seg.count("DialogueManager.say(") - 2 # ilk iki koruma satırı hariç
	check(n >= 4 and n <= 24, "mirrors_unbroken: confrontation has 4-24 lines (got %d)" % n)

	print("WR DONE failures=", failures)
	quit(1 if failures > 0 else 0)
