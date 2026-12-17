extends SceneTree
## Yankı Sınavı — Paket B+ geriye uyumluluk denetimi.
## Paket B zamanlı Yankı Sınavı katmanını kesti (6 sınav odası emekli; tek anlamlı Yankı Sunağı ODA 20'de kaldı).
## Denetim: aktif 31 odada echo_trial düğümü/betiği yok; sınav odaları emekli ve aktif odaya çözülür;
## eski kayıt (trial_<oda> bayrakları + çözülü sınavlar) çökmeden göçer; HUD sınav sayacı gizli.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/echo_trials_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
const TRIAL_ROOMS := [
	"awakening_bellroom", "decay_rootworks", "library_archive_vault",
	"experiment_twin_lab", "mirrors_inverse_hall", "core_last_record",
]
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func _run() -> void:
	lib = Lib.new(self, "TRIAL")
	if not lib.is_test_env():
		print("TRIAL SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	await lib.boot()
	lib.check_canon_rooms()
	for rid in TRIAL_ROOMS:
		await lib.check_retired_room(rid)
	await lib.visit_all_rooms()
	lib.check_absent("echo trials", ["echo_trial"], ["echo_trial.gd"], ["EchoTrial"])
	## Tek Yankı Sunağı aktif odada (experiment_circuit) duruyor.
	var circ: Node = lib.room_root("experiment_circuit")
	var altar := false
	for n in circ.find_children("*", "", true, false):
		if n.is_in_group("echo_altar"):
			altar = true
	lib.check(altar, "experiment_circuit keeps the single Echo Altar")
	## Eski kayıt: 6 sınav bayrağı + çözülü sınavlar.
	var flags := {}
	for rid in TRIAL_ROOMS:
		flags["trial_%s" % rid] = true
	await lib.check_old_save("experiment_twin_lab", TRIAL_ROOMS.map(func(r): return "trial_%s" % r), {}, {"flags": flags})
	lib.finish()
