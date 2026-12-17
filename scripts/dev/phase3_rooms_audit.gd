extends SceneTree
## Faz 3 odaları — Paket B+ (31 oda) bölge regresyon / uyumluluk denetimi.
## Eski sürüm oda 14-27 (kütüphane + deney); 47 odalık düzenin oda-oda geometri denetimiydi. Paket B ile library_upper_stacks/reading_cell/archive_vault ve
## experiment_core_conduit/observation/twin_lab emekli; gözlem ruhları experiment_authority'ye taşındı.
## Bu dosya silinmedi; aynı bölgenin kanon denetimine dönüştü:
##  - bölgedeki her aktif oda yüklü, giriş güvenli, ardışık odalar arasında ileri/geri kapı var;
##  - hiçbir kapı emekli odaya gitmiyor;
##  - emekli odalar aktif odaya çözülür, eski kayıt (emekli odada) çökmeden göçer;
##  - kaldırılan mekanikler aktif odalarda yok.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/phase3_rooms_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
const REGION: Array = ["library_hall", "library_witness", "library_clockroom", "library_page", "library_forbidden_wing",
	"experiment_cells", "experiment_intake", "experiment_circuit", "experiment_authority", "experiment_quarantine"]
const RETIRED: Dictionary = {
	"library_upper_stacks": ["library_upper_stacks"],
	"library_reading_cell": ["library_reading_cell"],
	"experiment_core_conduit": ["experiment_core_conduit"],
	"experiment_observation": ["experiment_observation"],
}
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func _run() -> void:
	lib = Lib.new(self, "PHASE3")
	if not lib.is_test_env():
		print("PHASE3 SKIP (run with TORIMON_TEST=1)")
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
	## Kanon ruh dağılımı: bu bölgede 3 oda, 7 ruh (hall 2, authority 2, quarantine 3).
	var souls: Dictionary = root.get_node("SoulManager").SOULS
	var counts := {}
	for k in souls:
		counts[String(k)] = (souls[k] as Array).size() if souls[k] is Array else -1
	lib.check(counts.get("library_hall", 0) == 2 and counts.get("experiment_authority", 0) == 2 and counts.get("experiment_quarantine", 0) == 3, "soul rooms hall 2 / authority 2 / quarantine 3 %s" % str(counts))
	## Eski kayıt uyumluluğu için from_<emekli> doğuş işaretleri kalabilir; yalnız kapı hedefi / düğüm adı yasak.
	lib.check_scene_text_absent("retired library/experiment rooms", ["\"to\": \"library_upper_stacks\"", "\"to\": \"library_reading_cell\"", "\"to\": \"experiment_core_conduit\"", "\"to\": \"experiment_observation\""])
	lib.finish()
