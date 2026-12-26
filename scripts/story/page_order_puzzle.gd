extends CanvasLayer
## Unutulmuş sayfa — sıra: experiment_started → door_closed → seal_engaged

const ORDER: Array[String] = ["experiment_started", "door_closed", "seal_engaged"]

var _labels: Array[Label] = []
var _first_move: Button
var _slots: Array[String] = ["seal_engaged", "experiment_started", "door_closed"]
var _verifying: bool = false


func _ready() -> void:
	add_to_group("page_puzzle")
	add_to_group("page_order_puzzle")
	layer = 25
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not has_node("Panel"):
		_build_ui()


func _build_ui() -> void:
	var panel := GothicModalPanel.new()
	panel.name = "Panel"
	panel.setup("Unutulmuş sayfa", Vector2(480, 308))
	panel.on_close = close_puzzle
	add_child(panel)
	panel.add_label("Kayıtları olayların gerçekleştiği sıraya diz.", UiTheme.HINT)
	for i in ORDER.size():
		var card := PanelContainer.new()
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		panel.body.add_child(card)
		var row := HBoxContainer.new()
		card.add_child(row)
		var lab := Label.new()
		lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiTheme.apply_label(lab, 13)
		UiTheme.track(lab, 13)
		lab.add_theme_color_override("font_color", Palette.IVORY)
		row.add_child(lab)
		_labels.append(lab)
		for direction in [-1, 1]:
			var arrow := panel.add_button("▲" if direction < 0 else "▼", _move.bind(i, direction), row)
			arrow.custom_minimum_size = Vector2(48, 38)
			arrow.disabled = i + direction < 0 or i + direction >= ORDER.size()
			if i == 0 and direction == 1:
				_first_move = arrow
	var actions := HBoxContainer.new()
	panel.body.add_child(actions)
	panel.add_button("Doğrula", _on_verify, actions).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_button("Kapat", close_puzzle, actions).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sync_labels()


func open_puzzle() -> void:
	if PuzzleManager.is_solved(&"library_page_order"):
		if not GameState.has_story_flag(&"memory_book_taken") and not _verifying:
			_verifying = true
			await _reveal_memory_book()
			_verifying = false
			return
		DialogueManager.say("Noroi", "Sayfa yerinde.")
		return
	if not has_node("Panel"):
		_build_ui()
	if not PuzzleManager.is_solved(&"library_clockroom"):
		DialogueManager.say("Noroi", "Önce Saatler Odası'ndaki kadranları çözmem lazım.")
		return
	visible = true
	UiGate.set_story(true)
	_sync_labels()
	if not MobileInputManager.is_touch_ui():
		_first_move.grab_focus()


func close_puzzle() -> void:
	if _verifying:
		return
	_hide_puzzle()


func _hide_puzzle() -> void:
	visible = false
	UiGate.set_story(false)


func _label_for(id: String) -> String:
	match id:
		"experiment_started":
			return "Deney başlatıldı\nİlk denek hücreye alındı."
		"door_closed":
			return "Kapı kapatıldı\nÇıkış dışarıdan kilitlendi; içeridekiler kaldı."
		"seal_engaged":
			return "Mühür devreye girdi\nKapı artık kimseye açılmıyor."
		_:
			return id


func _sync_labels() -> void:
	for i in mini(_labels.size(), _slots.size()):
		_labels[i].text = _label_for(_slots[i])


func _move(index: int, direction: int) -> void:
	var target := index + direction
	if _verifying or target < 0 or target >= _slots.size():
		return
	var previous := _slots[index]
	_slots[index] = _slots[target]
	_slots[target] = previous
	_sync_labels()
	AudioManager.play_sfx(&"ui_click")


func _on_verify() -> void:
	if _verifying:
		return
	_verifying = true
	var ok := true
	for i in ORDER.size():
		if _slots[i] != ORDER[i]:
			ok = false
			break
	if not ok:
		PuzzleManager.register_fail(&"library_page_order")
		visible = false
		UiGate.set_story(false)
		DialogueManager.say("", "Sıra tutmuyor.")
		var heard_wrong: bool = await DialogueManager.dialogue_finished
		_verifying = false
		if not heard_wrong or DeathManager.is_dying or CurseManager.possessing or not is_inside_tree():
			return
		open_puzzle()
		return
	await _success_flow()
	_verifying = false


func _success_flow() -> void:
	visible = false
	UiGate.set_story(false)
	DialogueManager.say("Noroi", "Kaydı sen mi sildin?")
	DialogueManager.say(GameState.keeper_speaker_name(), "Hayır. Ben sadece kopyasını sakladım.")
	DialogueManager.say("Noroi", "Neden?")
	DialogueManager.say(GameState.keeper_speaker_name(), "Biri gelip soracak diye.")
	DialogueManager.say(GameState.keeper_speaker_name(), "Yetki kaydını arıyorsan deney hücrelerinin ötesinde.")
	var heard: bool = await DialogueManager.dialogue_finished
	if heard:
		PuzzleManager.mark_solved(&"library_page_order")
		GameState.set_world_flag(&"experiment_unlocked", true)
		_evidence_own_seal()
		SaveManager.save_game()
		await _reveal_memory_book()
		if not is_inside_tree():
			_hide_puzzle()
			return
		var cam := get_tree().get_first_node_in_group("follow_camera")
		var door: Node2D = null
		# Bu bulmacanın açtığı kapı (required_puzzle); yoksa pulse yapılmaz.
		for n in get_tree().get_nodes_in_group("room_door"):
			if n is Node2D and "required_puzzle" in n and StringName(n.get("required_puzzle")) == &"library_page_order":
				door = n as Node2D
				break
		if cam and cam.has_method("focus_pulse") and door:
			cam.focus_pulse(door.global_position + Vector2(0, -40))
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx(&"seal_open")
	_hide_puzzle()


func _reveal_memory_book() -> void:
	if GameState.has_story_flag(&"memory_book_taken") or not is_inside_tree():
		return
	DialogueManager.say("Noroi", "Sayfanın altında kızıl ciltli bir kitap duruyor.")
	DialogueManager.say(GameState.keeper_speaker_name(), "Onu senin için sakladım. Aç, kendin gör.")
	var seen_intro: bool = await DialogueManager.dialogue_finished
	if not seen_intro or not is_inside_tree():
		return
	await CinematicOverlay.play_once(get_tree(), "cs05_memory_book")
	if not is_inside_tree():
		return
	GameState.set_story_flag(&"memory_book_taken", true)
	_evidence_memory_book()
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("flash_memory_book"):
		hud.flash_memory_book("Unutulanların Kitabı alındı")
	SaveManager.save_game()
	DialogueManager.say("Noroi", "Burada daha önce de öldüm… ve seni hatırlamadım.")
	DialogueManager.say(GameState.keeper_speaker_name(), "Kitabı yanında taşı. Bir daha düşersen anıların sayfalarından geri gelir.")
	await DialogueManager.dialogue_finished


func _evidence_memory_book() -> void:
	if not GameState.player_progress_knowledge.has("evidence"):
		GameState.player_progress_knowledge["evidence"] = {}
	var ev: Dictionary = GameState.player_progress_knowledge["evidence"]
	var eid := "ev_memory_book"
	if ev.has(eid):
		return
	var title := "Unutulanların Kitabı"
	var body := "Kızıl ciltli kitap. Geçmiş döngülerin yazılı; düştüğünde anılarını geri getirir."
	ev[eid] = {
		"id": eid,
		"discovered": true,
		"kind": "artifact",
		"title": title,
		"body": body,
		"section": "gunluk",
	}
	var notes: Array = GameState.player_progress_knowledge.get("journal_notes", [])
	notes.append({
		"evidence_id": eid,
		"section": "gunluk",
		"title": title,
		"body": body,
		"kind": "artifact",
	})
	GameState.player_progress_knowledge["journal_notes"] = notes
	EchoManager.journal_updated.emit()


func _evidence_own_seal() -> void:
	if not GameState.player_progress_knowledge.has("evidence"):
		GameState.player_progress_knowledge["evidence"] = {}
	var ev: Dictionary = GameState.player_progress_knowledge["evidence"]
	var eid := "ev_own_seal"
	if ev.has(eid):
		return
	ev[eid] = {
		"id": eid,
		"discovered": true,
		"kind": "inference",
		"title": "Silinmiş sayfa",
		"body": "Sayfayı biri kazımış. Shilda bir kopyasını saklamış.",
		"section": "gunluk",
	}
	var notes: Array = GameState.player_progress_knowledge.get("journal_notes", [])
	notes.append({
		"evidence_id": eid,
		"section": "gunluk",
		"title": "Silinmiş sayfa",
		"body": "Sayfayı biri kazımış. Shilda bir kopyasını saklamış.",
		"kind": "inference",
	})
	GameState.player_progress_knowledge["journal_notes"] = notes
	EchoManager.journal_updated.emit()
