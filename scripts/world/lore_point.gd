extends Area2D
## Genel hikâye/kanıt noktası: satırlar oynatır, günlüğe kanıt yazar, bayrak/bulmaca işaretler.
## lines: ["Konuşmacı|Metin", ...]. repeat_lines tekrar etkileşimde söylenir.

@export var interact_label: String = ""
@export var lore_id: StringName = &"lore"
@export var texture_path: String = "res://assets/props/photograph.png"
@export var sprite_scale: float = 0.6
## Duvara asılı nesne: zemin çizgisinden bu kadar px yukarıda durur.
@export var sprite_lift: float = 0.0
@export var lines: PackedStringArray = PackedStringArray()
## Inline overrides also take precedence over a configured JSON set.
@export var pre_death_lines: PackedStringArray = PackedStringArray()
@export var post_past_lines: PackedStringArray = PackedStringArray()
@export var post_complete_lines: PackedStringArray = PackedStringArray()
@export var dialogue_room: StringName = &""
@export var dialogue_set: StringName = &""
@export var repeat_line: String = ""
## Bu bulmaca çözüldüyse repeat_line yerine söylenir (eskimiş ipucu tekrarlanmasın).
@export var solved_puzzle: StringName = &""
@export var solved_repeat_line: String = ""
@export var evidence_title: String = ""
@export_multiline var evidence_body: String = ""
@export var evidence_section: String = "notlar"
@export var set_flag: StringName = &""
@export var solve_puzzle: StringName = &""
@export var set_progress_key: String = "" ## player_progress_knowledge[key] = true
@export var focus_zoom: bool = false
@export var story_flag_ids: PackedStringArray = PackedStringArray() ## okununca GameState.set_story_flag
## Çözülmeden satırlar, kanıt ve bayrak verilmez.
@export var requires_puzzle: StringName = &""
@export var locked_lines: PackedStringArray = PackedStringArray()
## Açıksa satırlar ve set_progress_key yalnız GameState.is_shilda_trusted() iken işler; değilse untrusted_lines söylenir, bayrak yazılmaz.
@export var trust_gate: bool = false
@export var untrusted_lines: PackedStringArray = PackedStringArray()

var _busy: bool = false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	if get_node_or_null("CollisionShape2D") == null:
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(40, 48)
		cs.shape = rect
		cs.position = Vector2(0, -8)
		add_child(cs)
	if texture_path != "":
		var spr := Sprite2D.new()
		spr.texture = load(texture_path)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(sprite_scale, sprite_scale)
		spr.position = Vector2(0, -12)
		var _ur := spr.texture.get_image().get_used_rect() if spr.texture else Rect2i()
		if _ur.size.y > 0 and not texture_path.ends_with("photograph.png"):
			spr.position = Vector2(0, -(float(_ur.end.y) - spr.texture.get_height() * 0.5) * sprite_scale - sprite_lift)
		elif _ur.size.y > 0:
			spr.position = Vector2(0, -22)
		var base_mod := Color.WHITE
		if texture_path.ends_with("photograph.png"):
			## Beyaz kutu yerine koyu, yaşlanmış parşömen çerçeve.
			base_mod = Color(0.74, 0.62, 0.5, 1.0)
			_add_parchment_frame(spr)
		spr.modulate = base_mod
		if texture_path.ends_with("memory_echo.png"):
			## Opsiyonel anı kaydı: kör edici toplamsal hale yerine küçük, sakin lila-gümüş parıltı.
			var halo := Sprite2D.new()
			halo.texture = spr.texture
			halo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			halo.position = spr.position
			halo.scale = spr.scale * 1.12
			halo.modulate = Color(0.75, 0.72, 0.85, 0.22)
			add_child(halo)
			var htw := halo.create_tween().set_loops()
			htw.tween_property(halo, "modulate:a", 0.12, 1.4).set_trans(Tween.TRANS_SINE)
			htw.tween_property(halo, "modulate:a", 0.26, 1.4).set_trans(Tween.TRANS_SINE)
		add_child(spr)
		if not _done():
			var peak := Color(minf(base_mod.r * 1.08, 1.0), minf(base_mod.g * 1.06, 1.0), minf(base_mod.b * 1.08, 1.0), 1.0)
			var tw := spr.create_tween().set_loops()
			tw.tween_property(spr, "modulate", peak, 0.9).set_trans(Tween.TRANS_SINE)
			tw.tween_property(spr, "modulate", base_mod, 0.9).set_trans(Tween.TRANS_SINE)


## Fotografin arkasina ince, parlayan anı çerçevesi (sprite'ın altında).
func _add_parchment_frame(spr: Sprite2D) -> void:
	if spr.texture == null:
		return
	var fr := Sprite2D.new()
	fr.name = "MemoryFrame"
	fr.texture = load("res://assets/props/memory_frame.png")
	fr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fr.position = spr.position
	fr.scale = Vector2.ONE * (spr.texture.get_width() * spr.scale.x / 56.0 * 1.1)
	add_child(fr)
	var tw := fr.create_tween().set_loops()
	tw.tween_property(fr, "modulate:a", 0.42, 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(fr, "modulate:a", 0.65, 1.2).set_trans(Tween.TRANS_SINE)


func get_glow_kind() -> StringName:
	return &"normal" if solve_puzzle != &"" else &"memory"


func get_interact_label() -> String:
	var custom := interact_label.strip_edges()
	if not custom.is_empty():
		return custom
	var raw_title := evidence_title.strip_edges()
	if not raw_title.is_empty():
		var et := format_text(raw_title).strip_edges()
		if not et.is_empty():
			return et if et.length() <= 24 else et.substr(0, 23).strip_edges() + "…"
	var tp := texture_path.get_file().get_basename()
	match tp:
		"memory_echo":
			return "Ses İzi"
		"red_flower", "flowers":
			return "Kırmızı Çiçek"
		"books", "bookshelf":
			return "Eski Günlük"
		"mirror":
			return "Ayna"
		"mirror_shards":
			return "Ayna Kırığı"
		"candles":
			return "Mumlar"
		"candlestick":
			return "Şamdan"
		"key":
			return "Anahtar"
		"seal":
			return "Mühür"
		"curse":
			return "Lanet İzi"
		"body_echo":
			return "Yankı"
		"core_crystal":
			return "Çekirdek Kristali"
		"photograph":
			return "Eski Fotoğraf"
	return "Kayıt"


func _done() -> bool:
	var seen: Array = GameState.player_progress_knowledge.get("lore_seen", [])
	return seen.has(String(lore_id))


func _branch_lines() -> PackedStringArray:
	if not post_complete_lines.is_empty() and GameState.has_story_flag(&"game_completed"):
		return post_complete_lines
	if not post_past_lines.is_empty() and GameState.has_story_flag(&"shilda_past_discovered"):
		return post_past_lines
	if not pre_death_lines.is_empty() and DialogueData.death_count() <= 0:
		return pre_death_lines
	return PackedStringArray()


## Sonradan açılan konuşma (geçmiş / bitiş) lore_seen'de ayrı anahtarla tutulur; böylece repeat_line onu yutmaz.
func _branch_key() -> String:
	if not post_complete_lines.is_empty() and GameState.has_story_flag(&"game_completed"):
		return "%s#complete" % String(lore_id)
	if not post_past_lines.is_empty() and GameState.has_story_flag(&"shilda_past_discovered"):
		return "%s#past" % String(lore_id)
	return ""


func on_interact(_by: Node) -> void:
	if _busy:
		return
	if requires_puzzle != &"" and not PuzzleManager.is_solved(requires_puzzle):
		_busy = true
		if locked_lines.is_empty():
			DialogueManager.say("Noroi", "Henüz değil.")
		else:
			for l in locked_lines:
				_say(l)
		await DialogueManager.dialogue_finished
		_busy = false
		return
	if trust_gate and not GameState.is_shilda_trusted():
		_busy = true
		if untrusted_lines.is_empty():
			DialogueManager.say("Noroi", "Henüz değil.")
		else:
			for l in untrusted_lines:
				_say(l)
		await DialogueManager.dialogue_finished
		_busy = false
		return
	var branch_key := _branch_key()
	var heard: Array = GameState.player_progress_knowledge.get("lore_seen", [])
	if _done() and repeat_line != "" and (branch_key == "" or heard.has(branch_key)):
		var solved := solved_repeat_line != "" and PuzzleManager.is_solved(solved_puzzle)
		_say(solved_repeat_line if solved else repeat_line)
		return
	_busy = true
	if focus_zoom:
		var cam := get_tree().get_first_node_in_group("follow_camera")
		if cam and cam.has_method("zoom_to"):
			cam.zoom_to(1.22, 2.5)
	var branch := _branch_lines()
	if not branch.is_empty():
		for line in branch:
			_say(line)
	elif dialogue_set != &"":
		var spoken: Array = DialogueData.get_set(dialogue_room if dialogue_room != &"" else RoomManager.get_active_room_id(), dialogue_set)
		for line in spoken:
			DialogueManager.say(String(line[0]), String(line[1]))
	else:
		for l in lines:
			_say(l)
	var ok: bool = await DialogueManager.dialogue_finished
	_busy = false
	if not ok:
		return
	var seen: Array = GameState.player_progress_knowledge.get("lore_seen", [])
	if not seen.has(String(lore_id)):
		seen.append(String(lore_id))
	if branch_key != "" and not seen.has(branch_key):
		seen.append(branch_key)
	GameState.player_progress_knowledge["lore_seen"] = seen
	if evidence_title != "":
		record_evidence("ev_%s" % String(lore_id), format_text(evidence_title), format_text(evidence_body), evidence_section)
	if set_flag != &"":
		GameState.set_world_flag(set_flag, true)
	for sf in story_flag_ids:
		GameState.set_story_flag(StringName(sf), true)
	if String(RoomManager.get_active_room_id()).begins_with("library"):
		GameState.set_story_flag(&"first_archive_record_read", true)
	if solve_puzzle != &"":
		PuzzleManager.mark_solved(solve_puzzle)
	if set_progress_key != "":
		GameState.player_progress_knowledge[set_progress_key] = true
	SaveManager.save_game()


## Shilda adı verildi mi? Tek kaynak: GameState.is_shilda_named().
static func shilda_is_named() -> bool:
	return GameState.is_shilda_named()


static func format_text(text: String) -> String:
	return DialogueData.format_text(text)


func _say(entry: String) -> void:
	say_inline(entry)


static func say_inline(entry: String, default_speaker: String = "Noroi") -> void:
	entry = format_text(entry)
	var parts := entry.split("|", true, 1)
	if parts.size() == 2:
		var speaker := parts[0]
		if speaker == "Shilda" or speaker == "@shilda":
			speaker = GameState.keeper_speaker_name()
		DialogueManager.say(speaker, parts[1])
	else:
		DialogueManager.say(default_speaker, entry)


static func record_evidence(eid: String, title: String, body: String, section: String = "notlar", kind: String = "evidence") -> void:
	if not GameState.player_progress_knowledge.has("evidence"):
		GameState.player_progress_knowledge["evidence"] = {}
	var ev: Dictionary = GameState.player_progress_knowledge["evidence"]
	if ev.has(eid):
		return
	ev[eid] = {"id": eid, "discovered": true, "kind": kind, "title": title, "body": body, "section": section}
	var notes: Array = GameState.player_progress_knowledge.get("journal_notes", [])
	notes.append({"evidence_id": eid, "section": section, "title": title, "body": body, "kind": kind})
	GameState.player_progress_knowledge["journal_notes"] = notes
	GameState.player_progress_knowledge["journal_unlocked"] = true
	EchoManager.journal_updated.emit()
	learn_authority_code_if_ready()


## Hücre A, hücre B ve kabul kaydı okununca yetki mührü kodu (418) öğrenilir. İdempotent.
static func learn_authority_code_if_ready() -> void:
	var ev: Dictionary = GameState.player_progress_knowledge.get("evidence", {})
	if ev.has("ev_cell_a") and ev.has("ev_cell_b") and ev.has("ev_intake_file"):
		var codes: Dictionary = GameState.player_progress_knowledge.get("memory_codes", {})
		if String(codes.get("experiment_authority", "")) != "418":
			GameState.learn_memory_code("experiment_authority", "418")
