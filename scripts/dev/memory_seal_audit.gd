extends SceneTree
## Hafıza Mührü (Sessiz Mühür) — Paket B+ geriye uyumluluk denetimi.
## Paket B memory_seal_point katmanını kesti (12 mühür; kalanlar yalnız emekli odalarda). Denetim: aktif 31 odada
## mühür düğümü/betiği yok; mühür taşıyan emekli odalar aktif odaya çözülür; eski kayıt (discovered_seals emekli
## odalarla dolu) çökmeden yüklenir ve seal listesi temiz kalır; oyuncu metninde "Sessiz Mühür" yok.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/memory_seal_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
const SEAL_ROOMS := ["awakening_crypt", "decay_catacombs", "experiment_core_conduit"]
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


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
	lib.check_absent("memory seal points", ["memory_seal_point"], ["memory_seal_point.gd"], ["MemorySeal", "SealPoint"])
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
