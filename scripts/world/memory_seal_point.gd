extends Area2D
## Hafıza Mührü: kayıt noktası ve lanet mühürleme. Her zaman kayıt alır ve mührü keşfeder;
## lanet etkisindeyken (curse > 0) ayrıca laneti temizler.
## Etkileşim: SaveManager.commit_save(&"memory_seal", spawn, oda) (+ varsa CurseManager.clear_curse).
## Tehlikede (ölüm/diyalog/yakın düşman) tepki vermez.

const ENEMY_RANGE := 120.0
const SEAL_GROUP := &"memory_seal_point"
const SealBanner := preload("res://scripts/ui/seal_banner.gd")
## Keeper.Mode değerleri (keeper_controller.gd): INTERVENE=2, COMBAT=5. Bu modlarda Shilda tehlikedir.
const KEEPER_DANGER_MODES := [2, 5]
const KEEPER_RANGE := 320.0

@export var room_id: StringName = &""

var _pedestal: Sprite2D
var _t: float = 0.0
var _glow: float = 0.0


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	add_to_group(SEAL_GROUP)
	_pedestal = Sprite2D.new()
	_pedestal.texture = preload("res://assets/props/memory_seal_pedestal.png")
	_pedestal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pedestal.position.y = -29
	add_child(_pedestal)
	if get_node_or_null("CollisionShape2D") == null:
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(44, 56)
		cs.shape = rect
		cs.position = Vector2(0, -26)
		add_child(cs)
	if room_id == &"":
		room_id = RoomManager.get_active_room_id()


func get_interact_label() -> String:
	if CurseManager == null or CurseManager.curse <= 0.0:
		return "Arınma Mührü"
	return "Laneti Mühürle (%%%d)" % int(round(CurseManager.curse))


func get_glow_kind() -> StringName:
	return &"seal"


func _process(delta: float) -> void:
	_t += delta
	_glow = maxf(0.0, _glow - delta * 0.8)
	var pulse := 0.5 + 0.5 * sin(_t * 2.0)
	_pedestal.modulate = Color(1.0 + 0.12 * pulse + _glow * 0.55, 1.0 + 0.12 * pulse + _glow * 0.55, 1.0 + 0.15 * pulse + _glow * 0.65)


func _is_danger() -> bool:
	if DeathManager.is_dying or DialogueManager.is_open:
		return true
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return false
	for e in get_tree().get_nodes_in_group("enemy"):
		var en := e as Node2D
		if en and is_instance_valid(en) and en.is_visible_in_tree() \
				and en.global_position.distance_to(player.global_position) <= ENEMY_RANGE:
			return true
	for k in get_tree().get_nodes_in_group("keeper"):
		var kn := k as Node2D
		if kn and is_instance_valid(kn) and kn.is_visible_in_tree() and int(kn.get("mode")) in KEEPER_DANGER_MODES 				and kn.global_position.distance_to(player.global_position) <= KEEPER_RANGE:
			return true
	return false


func _spawn_position() -> Vector2:
	## Kayıt konumu = mührün zemindeki konumu (seal_<oda> işaretçisiyle aynı nokta).
	return global_position


func on_interact(_by: Node = null) -> void:
	if _is_danger():
		DialogueManager.say("Noroi", "Tehlike varken mühür tepki vermiyor.")
		return
	var was_known := GameState.discovered_seals.has(room_id)
	var absorbed: float = CurseManager.curse if CurseManager != null else 0.0
	var had_curse := absorbed > 0.0
	if had_curse:
		CurseManager.clear_curse(absorbed)
	GameState.discover_seal(room_id)
	var spawn := _spawn_position()
	var ok := SaveManager.commit_save(&"memory_seal", spawn, room_id)
	if not ok:
		if had_curse:
			CurseManager.set_curse(absorbed)
		if not was_known:
			GameState.discovered_seals.erase(room_id)
		SealBanner.show_banner("MÜHÜR YAZILAMADI", "Kayıt yapılamadı, tekrar dene.")
		return
	GameState.set_checkpoint(spawn, room_id)
	_glow = 1.0
	AudioManager.play_sfx(&"seal_open")
	if had_curse:
		SealBanner.show_banner("LANET MÜHÜRLENDİ", "Lanet etkisi temizlendi (%%%d) ve mühre kazındı." % int(round(absorbed)))
	else:
		SealBanner.show_banner("HAFIZA MÜHÜRLENDİ", "Bu anı artık benden alınamaz.")
