extends Area2D
## Etkileşimde weight_stone kökünü başlangıca döndürür.

@export var stone_path: NodePath


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true


func _draw() -> void:
	# Kolun ekseni zeminden 10 piksel yukarıda.
	var ink := Color("1d1825")
	var iron := Color("675762")
	var bronze := Color("ac7951")
	var light := Color("f0c883")
	draw_rect(Rect2(-16, 12, 32, 8), ink)
	draw_rect(Rect2(-14, 13, 28, 4), iron)
	draw_rect(Rect2(-13, 13, 26, 1), light)
	draw_rect(Rect2(-8, 6, 16, 10), ink)
	draw_rect(Rect2(-6, 7, 12, 7), bronze)
	for i in 12:
		var step := Vector2(-i - 2, 7 - i * 2)
		draw_rect(Rect2(step, Vector2(6, 3)), ink)
		draw_rect(Rect2(step + Vector2(1, 0), Vector2(3, 2)), iron)
		draw_rect(Rect2(step + Vector2(1, 0), Vector2(1, 2)), light)
	draw_rect(Rect2(-17, -22, 11, 10), ink)
	draw_rect(Rect2(-16, -21, 9, 7), Palette.DARK_RED)
	draw_rect(Rect2(-15, -20, 6, 3), Palette.CRIMSON)
	draw_rect(Rect2(-14, -20, 3, 1), iron)
	draw_rect(Rect2(-4, 6, 8, 8), ink)
	draw_rect(Rect2(-2, 8, 4, 4), light)


func get_glow_kind() -> StringName:
	return &"normal"


func get_interact_label() -> String:
	return "Taşı yerine çek"


func on_interact(_by: Node) -> void:
	var n: Node = get_node_or_null(stone_path)
	if n and n.has_method("reset_to_start"):
		n.call("reset_to_start")
		DialogueManager.say("Noroi", "Taş yerine kaydı.")
	elif n and n.has_method("reset_to_home"):
		n.call("reset_to_home")
		DialogueManager.say("Noroi", "Taş yerine kaydı.")
	else:
		push_warning("reset_lever: invalid stone_path")
