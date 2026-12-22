extends Area2D

const LorePointScript := preload("res://scripts/world/lore_point.gd")
## Sıralı iz: needs anahtarı yoksa kilitli satır, varsa diyalog seti ve isteğe bağlı bulmaca.

@export var relic_id: String = ""
@export var needs: String = ""
@export var dialogue_room: StringName = &""
@export var dialogue_set: StringName = &""
@export var solve_puzzle: StringName = &""
## Doluysa: bu bulmaca çözülmeden iz tamamen sessizdir (diyalog yok, kayıt yok).
@export var requires_puzzle: StringName = &""
@export var locked_line: String = "Önce öteki iz."
@export var count_line: bool = false
@export var need_soul: bool = false
@export var need_dash: bool = false
## Boşsa varsayılan satır. Yeteneğin alındığı odanın adını içerebilir.
@export var soul_refusal_line: String = ""
@export var dash_refusal_line: String = ""
@export var evidence_title: String = ""
@export_multiline var evidence_body: String = ""
## Doluysa: iz bir kez tam okunduktan sonra yalnız bu kısa satır söylenir ("Konuşan|metin").
@export var repeat_line: String = ""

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
		add_child(cs)


func get_glow_kind() -> StringName:
	return &"normal" if solve_puzzle != &"" else &"memory"


func get_interact_label() -> String:
	var raw_title := evidence_title.strip_edges()
	if not raw_title.is_empty():
		var et := LorePointScript.format_text(raw_title).strip_edges()
		if not et.is_empty():
			return et if et.length() <= 24 else et.substr(0, 23).strip_edges() + "…"
	var key := (relic_id + " " + String(name)).to_lower()
	if "clock" in key or "watch" in key or "saat" in key:
		return "Durmuş Saat"
	if "mirror" in key or "ayna" in key:
		return "Ayna İzi"
	if "wall" in key or "duvar" in key:
		return "Duvar Yazısı"
	if "flower" in key or "cicek" in key or "bloom" in key:
		return "Kırmızı Çiçek"
	if "bed" in key or "yatak" in key:
		return "Eski Yatak"
	if "book" in key or "page" in key or "shelf" in key or "scroll" in key or "ledger" in key:
		return "Eski Kayıt"
	if "desk" in key or "table" in key or "masa" in key:
		return "Çalışma Masası"
	if "cell" in key or "hucre" in key:
		return "Hücre Kaydı"
	if "witness" in key or "tanik" in key:
		return "Tanık İzi"
	if "seal" in key or "muhur" in key:
		return "Mühür İzi"
	if "corpse" in key or "body" in key or "beden" in key:
		return "Beden İzi"
	if "step" in key or "stair" in key or "basamak" in key:
		return "Taş Basamak"
	if "key" in key or "anahtar" in key:
		return "Eski Anahtar"
	if "date" in key or "tarih" in key or "1927" in key or "1995" in key:
		return "Kazınmış Tarih"
	if "photo" in key or "foto" in key:
		return "Eski Fotoğraf"
	if "note" in key or "record" in key or "kayit" in key:
		return "Anı Kaydı"
	return "Anı İzi"


func on_interact(_by: Node) -> void:
	if _busy:
		return
	if requires_puzzle != &"" and not PuzzleManager.is_solved(requires_puzzle):
		return
	_busy = true
	if need_soul and not bool(GameState.player_progress_knowledge.get("ability_soul_slash", false)):
		DialogueManager.say("Noroi", soul_refusal_line if soul_refusal_line != "" else "Son basamak Ruh Kesimi istiyor.")
		await DialogueManager.dialogue_finished
		_busy = false
		return
	if need_dash and not bool(GameState.player_progress_knowledge.get("ability_shadow_dash", false)):
		DialogueManager.say("Noroi", dash_refusal_line if dash_refusal_line != "" else "Bu aralık Gölge Atılması istiyor.")
		await DialogueManager.dialogue_finished
		_busy = false
		return
	var seen: Dictionary = GameState.player_progress_knowledge.get("relics", {})
	if needs != "" and not bool(seen.get(needs, false)):
		DialogueManager.say("Noroi", locked_line)
		await DialogueManager.dialogue_finished
		_busy = false
		return
	var repeating := repeat_line != "" and bool(seen.get(relic_id, false))
	if repeating:
		LorePointScript.say_inline(repeat_line)
	elif dialogue_set != &"":
		var lines: Array = DialogueData.get_set(dialogue_room, dialogue_set)
		for line in lines:
			DialogueManager.say(String(line[0]), String(line[1]))
	if count_line and not repeating:
		var body_count := CorpseManager.get_corpses().size()
		if body_count <= 0:
			body_count = int(GameState.player_progress_knowledge.get("deaths", 0))
		if body_count <= 1:
			DialogueManager.say("Noroi", "Duvar tek bir beden sayıyor. Benim.")
		else:
			DialogueManager.say("Noroi", "Duvar %d beden sayıyor. Hepsi benim." % body_count)
	## Boş diyalog setinde (hiç satır açılmadıysa) sonsuza dek beklenmez (M-P1-12).
	var ok: bool = (await DialogueManager.dialogue_finished) if DialogueManager.is_open else true
	## Kalıntı ancak diyalog tamamlanınca "görüldü" sayılır; iptalde cs03 vb. tetiklenmez.
	if ok and is_inside_tree():
		seen[relic_id] = true
		GameState.player_progress_knowledge["relics"] = seen
		if evidence_title != "":
			LorePointScript.record_evidence("ev_%s" % relic_id, evidence_title, evidence_body, "izler")
		if solve_puzzle != &"":
			PuzzleManager.mark_solved(solve_puzzle)
		SaveManager.save_game()
	_busy = false
