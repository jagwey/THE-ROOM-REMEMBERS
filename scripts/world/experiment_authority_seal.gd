extends "res://scripts/world/code_seal_base.gd"
## Yetki masası mührü — kod 418 (masadaki yetki dosyası yerel 3 haneyi doğrudan özetler).

const LorePointScript := preload("res://scripts/world/lore_point.gd")


func get_interact_label() -> String:
	return "Yetki Mührü"


func get_glow_kind() -> StringName:
	return &"normal"


## Mühür, masadaki yetki dosyası (AuthBeat) okunmadan açılmaz; okununca 4-1-8 kodu hemen öğrenilir.
func _requirements_met() -> bool:
	var ev: Dictionary = GameState.player_progress_knowledge.get("evidence", {})
	if not ev.has("ev_authority_desk"):
		return false
	var codes: Dictionary = GameState.player_progress_knowledge.get("memory_codes", {})
	if String(codes.get("experiment_authority", "")) != "418":
		GameState.learn_memory_code("experiment_authority", "418")
	return true


func _on_solved() -> void:
	GameState.set_world_flag(&"mirrors_unlocked", true)
	LorePointScript.record_evidence(
		"ev_authority",
		"Yetki Mührü",
		"Yetki mührü 4-1-8 koduyla açıldı. 9 Mart 1927 kapatma reddi ve 1995 transferinin ardındaki imza hâlâ kazınmış.",
		"gunluk"
	)
