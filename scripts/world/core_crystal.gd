extends Area2D
## Çekirdek kristal — hazırsa 1 yoğun savunma dalgasını başlatır. Dalga bitip ruhlar toplanınca
## son dokunuşa hazır olur (hale + nabız) ve BÖLÜM I SONU'nu o dokunuş başlatır; hazır değilse eksikleri söyler.

const BREAK_SHEET_PATH := "res://assets/props/core_crystal_break_sheet.png"
const BREAK_FRAMES := 8
const BROKEN_FRAME := 7

var _busy: bool = false
var _halo: Node2D
var _was_ready: bool = false
var _sprite: Sprite2D = null


func _ready() -> void:
	add_to_group("core_crystal")
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	if has_node("Sprite2D"):
		_sprite = $Sprite2D as Sprite2D
		_sprite.texture = load(BREAK_SHEET_PATH)
		_sprite.hframes = BREAK_FRAMES
		_sprite.vframes = 1
		_sprite.frame = 0
		_sprite.scale = Vector2.ONE
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_halo = Node2D.new()
	_halo.name = "ReadyHalo"
	_halo.show_behind_parent = true
	_halo.visible = false
	_halo.draw.connect(_draw_halo)
	add_child(_halo)
	sync_from_state()


func sync_from_state() -> void:
	if _sprite == null or not is_instance_valid(_sprite):
		return
	var broken := GameState.has_story_flag(&"final_seal_broken") or GameState.has_story_flag(&"game_completed")
	_sprite.frame = BROKEN_FRAME if broken else 0
	if broken and _halo != null:
		_halo.visible = false
		_was_ready = false


func set_break_frame(idx: int) -> void:
	if _sprite == null or not is_instance_valid(_sprite):
		return
	var clamped := clampi(idx, 0, BREAK_FRAMES - 1)
	_sprite.frame = clamped
	if clamped > 0 and _halo != null:
		_halo.visible = false
		_was_ready = false


func get_break_frame() -> int:
	if _sprite == null or not is_instance_valid(_sprite):
		return 0
	return _sprite.frame


## Dalga bitti, ruhlar toplandı, final henüz görülmedi. Durum kayıttan türetilir:
## dalgadan sonra kaydedip çıkan oyuncu yüklemede de hazır kristali bulur.
func is_ready_for_final() -> bool:
	if EndingManager.current != EndingManager.Ending.NONE or GameState.has_story_flag(&"game_completed"):
		return false
	## final_seal_broken tek başına engel değil: final yarıda kesildiyse oyuncu yeniden dokunabilmeli.
	var defense := get_tree().get_first_node_in_group("core_defense")
	if defense == null or defense.is_collecting() or not PuzzleManager.is_solved(defense.puzzle_id):
		return false
	return EndingManager.can_begin_final()


func _process(_delta: float) -> void:
	var ready_now := is_ready_for_final()
	if ready_now != _was_ready:
		_was_ready = ready_now
		_halo.visible = ready_now
	if ready_now:
		_halo.queue_redraw()
	if _sprite != null and _sprite.frame == 0 and (GameState.has_story_flag(&"final_seal_broken") or GameState.has_story_flag(&"game_completed")):
		_sprite.frame = BROKEN_FRAME


## Arınmış ruhların ışığı: nabız gibi atan soluk halka ve kristalden yükselen ince ışık.
func _draw_halo() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var pulse := 0.5 + 0.5 * sin(t * 3.0)
	var pale := Color(0.96, 0.88, 0.95)
	for i in 5:
		_halo.draw_circle(Vector2.ZERO, 26.0 + i * 10.0 + pulse * 6.0, Color(pale, 0.09 + 0.04 * pulse))
	## Yukarı doğru sönen ışık (tepesi saydam, küt kenar kalmaz).
	var low := Color(pale, 0.30 + 0.16 * pulse)
	var top := Color(pale, 0.0)
	for w: float in [22.0, 11.0]:
		_halo.draw_polygon(PackedVector2Array([Vector2(-w * 0.6, 0), Vector2(-w, -190), Vector2(w, -190), Vector2(w * 0.6, 0)]), PackedColorArray([low, top, top, low]))
	## Dışa açılan çağrı halkası.
	var ring := fmod(t * 0.7, 1.0)
	_halo.draw_arc(Vector2.ZERO, 30.0 + ring * 44.0, 0.0, TAU, 48, Color(pale, 0.9 * (1.0 - ring)), 2.0)


func get_interact_label() -> String:
	return "Son Dokunuş" if _was_ready else "Çekirdek Kristali"


func get_glow_kind() -> StringName:
	return &"normal"


func on_interact(_by: Node) -> void:
	if _busy or EndingManager.current != EndingManager.Ending.NONE:
		return
	if GameState.has_story_flag(&"game_completed"):
		DialogueManager.say("Noroi", "Kristal sustu, artık söyleyeceği bir şey yok.")
		await DialogueManager.dialogue_finished
		return
	var missing_shard := GameState.missing_seal_shard_message()
	if missing_shard != "":
		DialogueManager.say("", missing_shard)
		return
	if EndingManager.can_begin_final():
		var defense := get_tree().get_first_node_in_group("core_defense")
		if defense != null and not PuzzleManager.is_solved(defense.puzzle_id):
			if defense.is_active():
				return
			_busy = true
			DialogueManager.say(GameState.keeper_speaker_name(), "Son dalga geliyor. Kristali koru!")
			var ok: bool = await DialogueManager.dialogue_finished
			_busy = false
			if not ok or RoomManager.get_active_room_id() != &"core":
				return
			defense.start()
			return
		if defense != null and defense.is_collecting():
			DialogueManager.say("Noroi", "Ruhlar hâlâ kristale akıyor.")
			return
		await EndingManager.trigger(EndingManager.Ending.PART_ONE)
		return
	CurseManager.add_curse(8.0, &"core_adjacent")
	var st: Dictionary = EndingManager.prep_status()
	DialogueManager.say("Noroi", "Çekirdek uğulduyor, mühür hâlâ sağlam.")
	if not PuzzleManager.is_solved(&"core_seal"):
		DialogueManager.say("", "Mühür odasındaki bağlar henüz çözülmedi.")
	if not st["slash"]:
		DialogueManager.say("", "Bağları kesecek güç henüz uyanmadı: Ruh Kesimi.")
	await DialogueManager.dialogue_finished
