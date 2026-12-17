extends SceneTree
## Faz 4 odaları — Paket B+ (31 oda) bölge regresyon / uyumluluk denetimi.
## Eski sürüm oda 27-40 (aynalar + çekirdek); 47 odalık düzenin oda-oda geometri denetimiydi. Paket B ile mirrors_dual/inverse_hall ve core_ascent/last_record emekli;
## PathMimic → EchoAltar, çekirdek savunması 3 dalga → 1 dalga, bloom 4-1-2 → Reconcile oldu.
## Bu dosya silinmedi; aynı bölgenin kanon denetimine dönüştü:
##  - bölgedeki her aktif oda yüklü, giriş güvenli, ardışık odalar arasında ileri/geri kapı var;
##  - hiçbir kapı emekli odaya gitmiyor;
##  - emekli odalar aktif odaya çözülür, eski kayıt (emekli odada) çökmeden göçer;
##  - kaldırılan mekanikler aktif odalarda yok.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/phase4_rooms_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
const REGION: Array = ["mirrors_reverse", "mirrors_gallery", "mirrors_unbroken", "mirrors_labyrinth", "mirrors_shrine", "mirrors_1927",
	"core_threshold", "core_seal_chamber", "core_memory_vault", "core_bloom_garden", "core"]
const RETIRED: Dictionary = {
	"mirrors_dual": ["mirrors_dual"],
	"core_ascent": ["core_ascent"],
}
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func _run() -> void:
	lib = Lib.new(self, "PHASE4")
	if not lib.is_test_env():
		print("PHASE4 SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	root.get_node("GameState").player_progress_knowledge["awakening_mystery_seen"] = true
	await lib.boot()
	lib.check_canon_rooms()
	await lib.check_region(REGION)
	lib.check_no_retired_doors(REGION)
	for rid in RETIRED:
		await lib.check_retired_room(rid)
	for rid in RETIRED:
		await lib.check_old_save(rid, RETIRED[rid])
	lib.check_absent("PathMimic", ["path_mimic"], ["path_mimic.gd"], ["PathMimic"])
	## Eski kayıt uyumluluğu için from_<emekli> doğuş işaretleri kalabilir; yalnız kapı hedefi / düğüm adı yasak.
	lib.check_scene_text_absent("retired mirror/core rooms", ["\"to\": \"mirrors_dual\"", "\"to\": \"core_ascent\""])
	lib.check(root.get_node("RoomManager").PROGRESS_ORDER[30] == "core", "core is ODA 30 (last in PROGRESS_ORDER)")
	lib.finish()
