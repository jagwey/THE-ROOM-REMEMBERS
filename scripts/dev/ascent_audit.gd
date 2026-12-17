extends SceneTree
## Son Merdiven (core_ascent) — Paket B+ geriye uyumluluk denetimi.
## core_ascent emekli: üç sınav (mühür/atılma/yankı plakası) core_threshold'un yedek kuralına göçtü.
## Denetim: oda ana sahnede yok, core_threshold'a çözülür; eski kayıt (core_ascent* çözülü, oda core_ascent)
## çökmeden core_threshold'a iner; Çekirdek yolu (core_threshold -> core_seal_chamber) kapısı açık kalır.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/ascent_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func _run() -> void:
	lib = Lib.new(self, "ASCENT")
	if not lib.is_test_env():
		print("ASCENT SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	await lib.boot()
	lib.check_canon_rooms()
	await lib.check_retired_room("core_ascent")
	lib.check(not ResourceLoader.exists("res://scenes/rooms/core_ascent.tscn") or not FileAccess.get_file_as_string("res://scenes/main/main.tscn").contains("core_ascent.tscn"), "core_ascent.tscn not instanced by main.tscn")
	lib.check_scene_text_absent("core_ascent puzzle ids", ["core_ascent_echo", "core_ascent_seal", "core_ascent_gap"])
	await lib.check_old_save("core_ascent", ["core_ascent", "core_ascent_seal", "core_ascent_gap", "core_ascent_echo"])
	## Çekirdek eşiğinden ileri yol tek ve geçerli: core_threshold -> core_seal_chamber kapısı var.
	var r: Node = lib.room_root("core_threshold")
	var fwd := false
	for n in r.find_children("*", "", true, false):
		if n.is_in_group("room_door") and String(n.get("target_room_id")) == "core_seal_chamber":
			fwd = true
	lib.check(fwd, "core_threshold forward door -> core_seal_chamber (ascent bypassed)")
	lib.finish()
