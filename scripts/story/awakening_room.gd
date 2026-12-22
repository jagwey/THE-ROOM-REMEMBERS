extends "res://scripts/world/room_atmosphere.gd"
## Uyanış odası — gotik oda atmosferi (motes, vignetting, ışıklandırma).
## Dalga 2A: canlı oyuncu ceset plakasına basınca tek satırlık yön ipucu (oda ziyareti başına bir kez).

const PLATE_HINT := "İnince sürgü geri düşüyor. Plakada benim yerime bir beden kalmalı."
const PLATE_HINT_AGAIN := "Plaka boş. Üstünde bir beden kalmalı."
const PLATE_HINT_KEY := "awakening_plate_hint_seen"
const PLATE_PUZZLE := &"awakening_corpse_plate"

var _plate_hint_shown := false


func _ready() -> void:
	super._ready()
	var plate := get_node_or_null("Interactive/CorpsePlate") as Area2D
	if plate != null:
		plate.collision_mask |= 2
		if not plate.body_entered.is_connected(_on_plate_body_entered):
			plate.body_entered.connect(_on_plate_body_entered)
	if not GameState.room_changed.is_connected(_on_room_changed):
		GameState.room_changed.connect(_on_room_changed)


func _on_room_changed(_room_id: StringName = &"") -> void:
	_plate_hint_shown = false


func _on_plate_body_entered(body: Node) -> void:
	if _plate_hint_shown or body == null or not body.is_in_group("player"):
		return
	if not is_visible_in_tree() or PuzzleManager.is_solved(PLATE_PUZZLE) or PuzzleManager.is_live(PLATE_PUZZLE):
		return
	if DialogueManager.is_open:
		return
	_plate_hint_shown = true
	## Uzun açıklama kayıt boyunca bir kez; sonraki girişlerde kısa hatırlatma.
	if bool(GameState.player_progress_knowledge.get(PLATE_HINT_KEY, false)):
		DialogueManager.say("Noroi", PLATE_HINT_AGAIN)
		return
	GameState.player_progress_knowledge[PLATE_HINT_KEY] = true
	DialogueManager.say("Noroi", PLATE_HINT)
