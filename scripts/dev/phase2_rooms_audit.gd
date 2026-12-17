extends SceneTree
## Faz 2 odaları — Paket B+ (31 oda) bölge regresyon / uyumluluk denetimi.
## Eski sürüm oda 1-13 (uyanış + çürüme); 47 odalık düzenin oda-oda geometri denetimiydi. Paket B ile awakening_seal/crypt/bellroom ve decay_catacombs/cistern/rootworks emekli,
## sera ThornA/C, kripta kapıları, bahçe bloom tapınağı ve 7-2-5 kodu kaldırıldı.
## Bu dosya silinmedi; aynı bölgenin kanon denetimine dönüştü:
##  - bölgedeki her aktif oda yüklü, giriş güvenli, ardışık odalar arasında ileri/geri kapı var;
##  - hiçbir kapı emekli odaya gitmiyor;
##  - emekli odalar aktif odaya çözülür, eski kayıt (emekli odada) çökmeden göçer;
##  - kaldırılan mekanikler aktif odalarda yok.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/phase2_rooms_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
const REGION: Array = ["awakening", "awakening_balcony", "awakening_passage", "awakening_vigil", "awakening_s_room",
	"decay_vines", "decay_weight", "decay_greenhouse", "decay_shilda_wall", "decay_garden"]
const RETIRED: Dictionary = {
	"awakening_seal": ["awakening_memory_code", "awakening_seal"],
	"awakening_crypt": ["awakening_crypt"],
	"decay_catacombs": ["decay_vine_shortcut"],
	"decay_cistern": ["decay_weight_latch"],
}
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func _run() -> void:
	lib = Lib.new(self, "PHASE2")
	if not lib.is_test_env():
		print("PHASE2 SKIP (run with TORIMON_TEST=1)")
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
	## Eski kayıt uyumluluğu için from_<emekli> doğuş işaretleri kalabilir; yalnız kapı hedefi / düğüm adı yasak.
	lib.check_scene_text_absent("greenhouse ThornA/ThornC + crypt doors", ["name=\"ThornA\"", "name=\"ThornC\"", "\"to\": \"awakening_crypt\"", "\"to\": \"decay_catacombs\"", "\"to\": \"decay_cistern\""])
	lib.check_absent("cracked mirror / echo trial", ["cracked_mirror", "echo_trial"], ["cracked_mirror.gd", "echo_trial.gd"])
	lib.finish()
