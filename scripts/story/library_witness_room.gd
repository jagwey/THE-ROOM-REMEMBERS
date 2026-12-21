extends Node
## Tanık odası — 3 tanık Ses İzi (Saat=2, Çiçek=5, Mühür=1) ve doğrudan Mühür Kilidi (2-5-1).
## Erken EchoAltar veya BloodThorn zorunluluğu yok; sıfır HUD/Günlük çelişkisi.


func _ready() -> void:
	if not EchoManager.echo_finished.is_connected(_on_echo_finished):
		EchoManager.echo_finished.connect(_on_echo_finished)
	EchoManager.register_echo("witness_clock", {
		"evidence_id": "ev_witness_clock",
		"lines": [
			["Yankı", "Gece iki kez çaldım, sonra sustum."],
		],
		"journal": {
			"section": "izler",
			"title": "Tanık: Saat",
			"body": "Saat yankısı: gece iki kez çalıp susmuş (2).",
			"kind": "evidence",
		},
		"memory_code": "",
	})
	EchoManager.register_echo("witness_flower", {
		"evidence_id": "ev_witness_flower",
		"lines": [
			["Yankı", "Beş yaprağım kaldı, gerisi döküldü."],
		],
		"journal": {
			"section": "izler",
			"title": "Tanık: Çiçek",
			"body": "Çiçek yankısı: beş yaprağı kalmış (5).",
			"kind": "evidence",
		},
		"memory_code": "",
	})
	EchoManager.register_echo("witness_seal", {
		"evidence_id": "ev_witness_seal",
		"lines": [
			["Yankı", "Kapanırken tek bir kez vurdum."],
		],
		"journal": {
			"section": "izler",
			"title": "Tanık: Mühür",
			"body": "Mühür yankısı: kapanırken bir kez vurmuş (1).",
			"kind": "evidence",
		},
		"memory_code": "",
	})


## Üç tanık da dinlenince kod "öğrenilmiş" sayılır; doğru giriş yabancı anı tepkisi vermez.
func _on_echo_finished(_echo_id: StringName) -> void:
	var ev: Dictionary = GameState.player_progress_knowledge.get("evidence", {})
	if ev.has("ev_witness_clock") and ev.has("ev_witness_flower") and ev.has("ev_witness_seal"):
		GameState.learn_memory_code("library_witness", "2" + "5" + "1")
