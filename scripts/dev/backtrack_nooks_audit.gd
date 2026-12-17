extends SceneTree
## Geri dönüş köşeleri (NookRecord, 8 kayıt) — Paket B+ geriye uyumluluk denetimi.
## Köşe sistemi kaldırıldı: 31 aktif odada NookRecord/Nook* düğümü yok, hiçbir kapı required_nooks istemez,
## köşe barındıran emekli odalar (crypt/catacombs/cistern/observation) aktif odaya çözülür,
## 8/8 köşe bayraklı eski kayıt çökmeden yüklenir ve S.'nin Odası kapısı köşe sayısından bağımsızdır.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/backtrack_nooks_audit.gd
const Lib := preload("res://scripts/dev/retired_compat_lib.gd")
const RETIRED_NOOK_ROOMS := ["awakening_crypt", "decay_catacombs", "decay_cistern", "experiment_observation"]
const NOOK_KEYS := ["crypt", "catacombs", "hall", "cells", "cistern", "observation", "balcony", "forbidden"]
var lib


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_SMOKE", "")
	call_deferred("_run")


func _run() -> void:
	lib = Lib.new(self, "NOOK")
	if not lib.is_test_env():
		print("NOOK SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	await lib.boot()
	lib.check_canon_rooms()
	for rid in RETIRED_NOOK_ROOMS:
		await lib.check_retired_room(rid)
	await lib.visit_all_rooms()
	lib.check_absent("NookRecord", ["nook_record"], ["nook_record.gd"], ["Nook"])
	lib.check_scene_text_absent("nook_record script", ["nook_record.gd"])
	var gated: Array = []
	for rid in lib.active_rooms():
		for n in lib.room_root(rid).find_children("*", "", true, false):
			if n.is_in_group("room_door") and int(n.get("required_nooks")) > 0:
				gated.append("%s/%s" % [rid, n.name])
	lib.check(gated.is_empty(), "no active door requires nooks %s" % str(gated))
	## Eski kayıt: 8/8 köşe bayrağı + emekli köşe odasında.
	var flags := {}
	for k in NOOK_KEYS:
		flags[k] = true
	await lib.check_old_save("decay_catacombs", [], {"nooks": flags})
	var gs: Node = lib.node("GameState")
	lib.check(gs.player_progress_knowledge.get("nooks", {}) is Dictionary, "legacy nooks flags kept as inert data")
	var Main = load("res://scripts/main.gd")
	gs.player_progress_knowledge["nooks"] = {}
	var before: bool = Main.s_room_door_unlocked()
	gs.player_progress_knowledge["nooks"] = flags
	lib.check(Main.s_room_door_unlocked() == before, "S. room door ignores nook count")
	await lib.visit_all_rooms()
	lib.check(String(lib.node("RoomManager").get_active_room_id()) != "", "all active rooms enterable after legacy nook save")
	lib.finish()
