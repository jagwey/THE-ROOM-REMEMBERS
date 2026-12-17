extends SceneTree
## Derin bulmaca odaları — Paket B+ geriye uyumluluk denetimi.
## Paket B ile 6 derin yan oda emekli oldu (bellroom, archive_vault, twin_lab, inverse_hall, last_record, rootworks);
## yalnız awakening_s_room (S.'nin Odası, huzurlu ödül odası) aktif kaldı.
## Denetim: emekli odalar ana sahnede yok, aktif odaya çözülür, eski kayıt çökmeden göçer;
## S.'nin Odası yüklenir, ROOM_ORDER'da, awakening'den kapısı var.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/deep_rooms_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
const RETIRED := {
	"awakening_bellroom": ["awakening_bellroom", "awakening_bellroom_corpse", "awakening_bellroom_echo"],
	"library_archive_vault": ["library_archive_vault", "library_archive_vault_dials"],
	"experiment_twin_lab": ["experiment_twin_lab", "experiment_twin_lab_seal"],
	"mirrors_inverse_hall": ["mirrors_inverse_hall", "mirrors_inverse_hall_mimic"],
	"core_last_record": ["core_last_record", "core_last_record_seal"],
	"decay_rootworks": ["decay_rootworks", "decay_rootworks_water"],
}
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func _run() -> void:
	lib = Lib.new(self, "DR")
	if not lib.is_test_env():
		print("DR SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	await lib.boot()
	lib.check_canon_rooms()
	for rid in RETIRED:
		await lib.check_retired_room(rid)
	## Bir emekli oda kaydı: çözülü derin bulmacalar + oda emekli.
	await lib.check_old_save("library_archive_vault", RETIRED["library_archive_vault"] + RETIRED["awakening_bellroom"])
	## Aktif ödül odası.
	var rm: Node = lib.node("/root/RoomManager")
	lib.check(rm.has_room(&"awakening_s_room"), "awakening_s_room loads")
	lib.check(rm.ROOM_ORDER.has(&"awakening_s_room"), "awakening_s_room in ROOM_ORDER")
	var host: Node = lib.room_root("awakening")
	var door := false
	for n in host.find_children("*", "", true, false):
		if n.is_in_group("room_door") and String(n.get("target_room_id")) == "awakening_s_room":
			door = true
	lib.check(door, "awakening -> awakening_s_room host door present")
	lib.finish()
