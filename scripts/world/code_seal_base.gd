extends Area2D
## Ortak bellek-kodu mührü. Tuş takımı HER ZAMAN açılır; doğru kodda üç tepki:
## aynı yaşamda öğrenildi / önceki yaşamda öğrenildi (beden hatırlar) / hiç görülmedi (oyuncu hatırlar).
## 3x4 KEYPAD layout & notch-covering fullscreen dim (anchor_right = 1.0, columns = 3, set_anchors_preset).

@export var code_key: String = "awakening"
@export var puzzle_id: StringName = &"awakening_memory_code"
@export var story_code: String = "314"
@export var intro_line: String = "Üzerinde çizikler var. Bir kod mu bu?"
@export var solved_line: String = "Mühür gevşedi."
@export var wrong_line: String = "Yanlış. Mühür kımıldamadı."
## true ise yanlış kod girişi lanete +1 ekler.
@export var penalize_wrong: bool = false
## Doluysa: listedeki her ID canlı veya çözülmüş olmadan tuş takımı açılmaz; require_line söylenir.
@export var require_live: PackedStringArray = PackedStringArray()
@export var require_line: String = ""

var _busy: bool = false
var _session: int = 0


func _ready() -> void:
	add_to_group("memory_seal")
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	var seal := get_node_or_null("Sprite2D") as Sprite2D
	if seal:
		seal.texture = preload("res://assets/props/seal.png")
		seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# Eski ölçeğin alt kenarını koru; zemine basan mühür büyürken yukarı açılır.
		var bottom := seal.texture.get_image().get_used_rect().end.y - seal.texture.get_height() * 0.5
		seal.position.y -= bottom * (1.0 - seal.scale.y)
		seal.position.y = roundf(seal.position.y)
		seal.scale = Vector2.ONE
	sync_from_state()


func sync_from_state() -> void:
	if SaveManager.applying_save and _busy:
		_session += 1
		_busy = false
	modulate = Palette.SOLVED_GREEN if PuzzleManager.is_solved(puzzle_id) else Color.WHITE
	RoomManager.set_room_layer(self, 8)


func on_interact(_by: Node) -> void:
	if _busy:
		return
	if PuzzleManager.is_solved(puzzle_id):
		DialogueManager.say("Noroi", "Mühür zaten açık.")
		return
	if not _requirements_met():
		if require_line != "":
			DialogueManager.say("Noroi", require_line)
		return
	_busy = true
	_session += 1
	var session := _session
	var reaction := GameState.memory_code_reaction(code_key)
	if reaction == &"unknown":
		DialogueManager.say("Noroi", intro_line)
	else:
		DialogueManager.say("Noroi", "Aklıma bir sayı geliyor, denemeliyim.")
	var intro_ok: bool = await DialogueManager.dialogue_finished
	if session != _session or not intro_ok:
		_busy = false
		return

	var hud := get_tree().get_first_node_in_group("hud")
	if hud == null:
		hud = get_tree().root.find_child("HUD", true, false)
	var entered := ""
	if hud and hud.has_method("prompt_seal_code"):
		entered = await hud.prompt_seal_code()
	if session != _session:
		_busy = false
		return
	if entered == "":
		if not DeathManager.is_dying and not CurseManager.possessing:
			DialogueManager.say("Noroi", "Vazgeçtim.")
			await DialogueManager.dialogue_finished
		_busy = false
		return

	if entered == story_code:
		if reaction == &"unknown":
			GameState.player_progress_knowledge["foreign_memory_used"] = true
		GameState.learn_memory_code(code_key, story_code)
		PuzzleManager.mark_solved(puzzle_id)
		_on_solved()
		modulate = Palette.SOLVED_GREEN
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx(&"seal_open")
		SaveManager.save_game()
		_camera_focus()
		match reaction:
			&"same_life":
				DialogueManager.say("Noroi", "Doğru sayı buydu: %s." % _spaced(entered))
			&"past_life":
				DialogueManager.say("Noroi", "Bu sembollerin anlamını bilmiyorum.")
				DialogueManager.say("Noroi", "Bu şifreyi nereden biliyorum?")
			_:
				DialogueManager.say("Noroi", "Bunu hiç görmedim.")
				DialogueManager.say("Noroi", "Parmaklarım kendiliğinden bastı.")
		DialogueManager.say("Noroi", solved_line)
		await DialogueManager.dialogue_finished
	else:
		PuzzleManager.register_fail(puzzle_id)
		_apply_wrong_penalty()
		DialogueManager.say("Noroi", wrong_line)
		if reaction == &"unknown":
			DialogueManager.say("Noroi", "Bir yerde bir yankı bunu söylemiş olmalı.")
		await DialogueManager.dialogue_finished
	_busy = false


func _requirements_met() -> bool:
	for id in require_live:
		var sid := StringName(id)
		if not (PuzzleManager.is_live(sid) or PuzzleManager.is_solved(sid)):
			return false
	return true


## penalize_wrong açıksa yanlış kod lanete +1 yazar.
func _apply_wrong_penalty() -> void:
	if penalize_wrong:
		CurseManager.add_curse(1.0)


## Alt sınıflar dünya bayrağı vb. için override eder.
func _on_solved() -> void:
	pass


func _camera_focus() -> void:
	var cam := get_tree().get_first_node_in_group("follow_camera")
	if cam and cam.has_method("zoom_to"):
		cam.zoom_to(1.22, 1.6)


func _spaced(code: String) -> String:
	var parts: PackedStringArray = []
	for i in code.length():
		parts.append(code.substr(i, 1))
	return " ".join(parts)
