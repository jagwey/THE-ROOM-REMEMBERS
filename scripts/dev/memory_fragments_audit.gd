extends SceneTree
## Kırık Anı → S.'nin Günlüğü — Paket B+ geriye uyumluluk denetimi.
## Paket B 5 Kırık Anı tapınağını (memory_shrine, memory_<bölge> bulmacaları) kesti; yerine 5 günlük sayfası
## (s_diary_1..5) aktif odalara dağıtıldı. Denetim: aktif 31 odada memory_shrine yok; 5 SDiary düğümü beklenen
## odalarda; eski kayıttaki çözülmüş memory_* bulmacaları çökmeden günlük sayfasına göçer; mirrors_dual emekli.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/memory_fragments_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
const DIARY_HOSTS := {
	"SDiary1": "awakening_vigil",
	"SDiary2": "decay_vines",
	"SDiary3": "library_page",
	"SDiary4": "experiment_intake",
	"SDiary5": "mirrors_gallery",
}
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func _run() -> void:
	lib = Lib.new(self, "MF")
	if not lib.is_test_env():
		print("MF SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	await lib.boot()
	lib.check_canon_rooms()
	await lib.check_retired_room("mirrors_dual")
	await lib.visit_all_rooms()
	lib.check_absent("memory shrines", ["memory_shrine"], ["memory_shrine.gd"], ["MemoryShrine"])
	for nm in DIARY_HOSTS:
		var r: Node = lib.room_root(DIARY_HOSTS[nm])
		lib.check(r != null and r.find_child(nm, true, false) != null, "%s lives in %s" % [nm, DIARY_HOSTS[nm]])
	var gs: Node = lib.node("GameState")
	lib.check(int(gs.S_DIARY_TOTAL) == 5, "S_DIARY_TOTAL is 5")
	## Eski kayıt: çözülmüş memory_* bulmacaları sessizce günlük sayfasına çevrilir (çökme yok, 5 üst sınır).
	await lib.check_old_save("mirrors_dual", gs.S_DIARY_LEGACY_PUZZLES, {"s_diary_migrated": false, "s_diary_pages": []})
	lib.check(gs.get_s_diary_count() == 5, "legacy memory_* puzzles migrate to 5 diary pages (%d)" % gs.get_s_diary_count())
	gs.mark_s_diary_read("s_diary_1")
	lib.check(gs.get_s_diary_count() == 5, "diary count stays capped at 5")
	lib.finish()
