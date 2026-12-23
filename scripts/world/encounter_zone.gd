extends Area2D
## Shilda karşılaşması tetikleyicisi. Oyuncu girince (çözülmemişse) kısa konuşma + keeper.start_encounter.
## Bağlı CrackedWall yıkılınca karşılaşma biter, bulmaca çözülür ve güven artar.

@export var encounter_id: StringName = &"shilda_wall"
@export var puzzle_id: StringName = &"decay_shilda_wall_broken"
@export var wall_path: NodePath
@export var zone_size: Vector2 = Vector2(80, 120)

var _running: bool = false
var _pending: bool = false ## oyuncu bölgeye konuşma/menü açıkken girdi; kapı açılınca yeniden dene


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = zone_size
	cs.shape = rect
	cs.position = Vector2(0, -zone_size.y * 0.5)
	add_child(cs)
	body_entered.connect(_on_enter)
	var wall := get_node_or_null(wall_path)
	if wall and wall.has_signal("broken"):
		wall.broken.connect(_on_wall_broken)
	DeathManager.death_started.connect(_on_chase_death)
	RoomManager.room_changed.connect(_on_room_changed)
	CurseManager.possession_started.connect(_on_possession_started)


func _on_chase_death(reason: StringName) -> void:
	var was_running := _running
	_running = false
	## Yalnız kovalamaca ölümleri sayılır; bulut için bilerek ölmek yardım kapısını açmasın.
	if not was_running or reason == &"thorn":
		return
	if RoomManager.get_active_room_id() != &"decay_shilda_wall" or PuzzleManager.is_solved(puzzle_id):
		return
	var n := int(GameState.player_progress_knowledge.get("wall_chase_deaths", 0)) + 1
	GameState.player_progress_knowledge["wall_chase_deaths"] = n


func _on_room_changed(_from_room: StringName, new_room: StringName) -> void:
	if new_room != &"decay_shilda_wall" and _running:
		_running = false
		var keeper := get_tree().get_first_node_in_group("keeper")
		if keeper and keeper.has_method("end_encounter"):
			keeper.end_encounter(false)


## Ele geçirilen oyuncu aynı odadaki kayda dönebilir; o zaman oda değişmez. Karşılaşma yeniden kurulmalı.
func _on_possession_started() -> void:
	_pending = false
	if not _running:
		return
	_running = false
	var keeper := get_tree().get_first_node_in_group("keeper")
	if keeper and keeper.has_method("end_encounter"):
		keeper.end_encounter(false)


func _physics_process(_delta: float) -> void:
	if not _pending or UiGate.pauses_world_threats() or DeathManager.is_dying:
		return
	_pending = false
	for body in get_overlapping_bodies():
		_on_enter(body)


func _on_enter(body: Node) -> void:
	if _running or not body.is_in_group("player") or PuzzleManager.is_solved(puzzle_id):
		return
	if UiGate.pauses_world_threats() or DeathManager.is_dying:
		_pending = true
		return
	var keeper := get_tree().get_first_node_in_group("keeper")
	if keeper == null or not keeper.has_method("start_encounter"):
		return
	_running = true
	var first := not bool(GameState.player_progress_knowledge.get("encounter_%s_seen" % String(encounter_id), false))
	GameState.player_progress_knowledge["encounter_%s_seen" % String(encounter_id)] = true
	var fails := int(GameState.player_progress_knowledge.get("wall_chase_deaths", 0))
	if first:
		## Taktik "neden" satırları decay_shilda_wall.json wall_marks'ta; burada yalnız uyarı + toast (CANON §3.4.4).
		DialogueManager.say("Shilda", "Geri çekil. Mühür beni yine çekiyor; ellerim artık benim değil.")
		_toast("Gözler kızarınca atılma gelir. Son anda kenara çekil.")
	else:
		DialogueManager.say("Shilda", "Yine mi? Atıl.")
	if fails >= 3:
		DialogueManager.say("Shilda", "Duvar iyice çatladı. Bir çarpma daha yeter, kenara çekil.")
	elif fails == 2:
		DialogueManager.say("Shilda", "Boş yana atıl. İkinci çarpma taşı indirir.")
	elif fails == 1:
		DialogueManager.say("Shilda", "Gözler kızarınca son adımda kenara çekil.")
	var ok: bool = await DialogueManager.dialogue_finished
	## Diyalog sürerken oda değişmiş ya da Shilda silinmiş olabilir.
	if not ok or DeathManager.is_dying or CurseManager.possessing \
			or not is_inside_tree() or not is_visible_in_tree() or not is_instance_valid(keeper):
		_running = false
		return
	keeper.start_encounter(encounter_id)


func _on_wall_broken(_id: StringName) -> void:
	var keeper := get_tree().get_first_node_in_group("keeper")
	if keeper and keeper.has_method("end_encounter"):
		keeper.end_encounter(true)
	_running = false
	PuzzleManager.mark_solved(puzzle_id)
	GameState.player_progress_knowledge["shilda_wall_trust"] = true
	DialogueManager.say("Shilda", "…Mühür gevşedi. Sana zarar vermedim, değil mi?")
	DialogueManager.say("Noroi", "Vermedin. Ama denedin.")
	SaveManager.save_game()


func _toast(text: String) -> void:
	var hud := get_tree().get_first_node_in_group(&"hud")
	if hud != null and hud.has_method("queue_toast"):
		hud.queue_toast(text)
