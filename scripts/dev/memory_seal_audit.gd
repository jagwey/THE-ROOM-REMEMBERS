extends SceneTree
## Hafıza Mührü (Sessiz Mühür) — Paket B+ geriye uyumluluk denetimi.
## Arınma mühürleri yalnız decay_shilda_wall ve experiment_circuit odalarında bulunur.
## Emekli mühür odaları ve eski discovered_seals kayıtları yüklenebilmeli.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/memory_seal_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
const SEAL_ROOMS := ["awakening_crypt", "decay_catacombs", "experiment_core_conduit"]
const PURIFICATION_ROOMS := ["decay_shilda_wall", "experiment_circuit"]
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


static func check_purification_rooms(audit: Lib) -> void:
	var found: Array[String] = []
	for rid in audit.active_rooms():
		var room := audit.room_root(rid)
		if room == null:
			audit.check(false, "%s room loaded for seal check" % rid)
			continue
		for n in room.find_children("*", "", true, false):
			var grouped := n.is_in_group(&"memory_seal_point")
			var scripted := audit._script_file(n) == "memory_seal_point.gd"
			if grouped or scripted or n.name.begins_with("MemorySeal") or n.name.begins_with("SealPoint"):
				audit.check(grouped and scripted and n.get("room_id") == rid, "%s/%s seal group, script and room_id" % [rid, room.get_path_to(n)])
				found.append(rid)
	found.sort()
	audit.check(found == PURIFICATION_ROOMS, "one seal in each purification room only, found %s" % str(found))


func _run() -> void:
	lib = Lib.new(self, "SEAL")
	if not lib.is_test_env():
		print("SEAL SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	await lib.boot()
	lib.check_canon_rooms()
	for rid in SEAL_ROOMS:
		await lib.check_retired_room(rid)
	await lib.visit_all_rooms()
	check_purification_rooms(lib)
	lib.check_scene_text_absent("Sessiz Mühür label", ["Sessiz Mühür"])
	var gs: Node = lib.node("GameState")
	for rid in SEAL_ROOMS:
		await lib.check_old_save(rid, [], {}, {})
	var old_seals: Array[StringName] = [&"awakening", &"decay_catacombs", &"awakening_crypt", &"experiment_core_conduit"]
	gs.discovered_seals = old_seals
	var sm: Node = lib.node("SaveManager")
	var data: Dictionary = sm._build_data()
	var ok: bool = sm._apply_data(data, true)
	lib.check(ok, "save with retired discovered_seals round-trips")
	lib.check(gs.discovered_seals is Array and gs.discovered_seals.has(&"awakening"), "discovered_seals keeps awakening after load")
	lib.finish()
