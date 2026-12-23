extends SceneTree
## Balon renkleri (ekran dışı): Noroi ve Shilda kırmızı, kalan herkes siyah.
## Çalıştır: trr <ajan> shot dialogue_colour_capture.gd   (çıktı: user://qa/shots/dc_*.png)
const LINES := [
	["noroi", "Noroi", "Burayı hatırlıyorum. Ama nasıl çıkacağımı değil."],
	["shilda", "Shilda", "Hatırlamak istediğin şeyden emin misin?"],
	["unknown", "???", "Geri dön. Burası sana göre değil."],
	["x", "X", "Defter hâlâ sende mi?"],
	["archivist", "Arşivci", "Kayıtlar eksik. Biri sayfaları koparmış."],
	["narrator", "", "Uzakta bir saat duruyor."],
]


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	OS.set_environment("TORIMON_TOUCH_UI", "1")
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://scenes/main/main.tscn")
	await create_timer(1.5).timeout
	var dm := root.get_node("DialogueManager")
	var dir := ProjectSettings.globalize_path("user://qa/shots")
	DirAccess.make_dir_recursive_absolute(dir)
	for row: Array in LINES:
		dm.clear()
		await create_timer(0.2).timeout
		dm.say(row[1], row[2])
		var guard := 80
		while guard > 0 and (dm.is_typing() or guard > 70):
			await create_timer(0.05).timeout
			guard -= 1
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/dc_%s.png" % [dir, row[0]])
	print("CAPTURE DONE")
	quit()
