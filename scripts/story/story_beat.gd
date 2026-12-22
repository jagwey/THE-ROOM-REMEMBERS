extends Area2D

## Bölge hikâye etkileşimi — kanıt, bulmaca, diyalog. İptal ödül vermez.

const MirrorGlass := preload("res://scripts/world/mirror_glass.gd")

@export var beat_id: StringName = &"library_hall"

var _busy: bool = false

func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	if has_node("Sprite2D"):
		$Sprite2D.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if $Sprite2D.texture == null:
			$Sprite2D.texture = load("res://assets/props/memory_echo.png")
			$Sprite2D.scale = Vector2(0.5, 0.5)


func on_interact(_by: Node) -> void:
	if _busy:
		return
	_busy = true
	match beat_id:
		&"library_page":
			await _library_page()
		&"mirrors_unbroken":
			await _mirrors_unbroken()
		&"core_threshold":
			await _core_threshold()
		&"core_seal_chamber":
			await _core_seal_chamber()
		_:
			DialogueManager.say("Noroi", "Aklıma gelmiyor, bir kopukluk var.")
			await DialogueManager.dialogue_finished
	_busy = false


func _library_page() -> void:
	var room := get_tree().get_first_node_in_group("library_page_puzzle")
	if room and room.has_method("open_puzzle"):
		room.open_puzzle()
	else:
		push_warning("story_beat: library_page_puzzle eksik")


## Eski/denetim uyumluluğu (story_flags_audit): aktif sahne experiment_authority.tscn satır içi betiği kullanır.
func _experiment_authority() -> void:
	GameState.set_story_flag(&"shilda_past_discovered")
	_evidence("ev_authority_desk", "Yetki masası kaydı", "9 Mart 1927 kapatma talebi, Araştırma Yardımcısı S.: reddedildi.", "evidence", "gunluk")
	SaveManager.save_game()

func _mirrors_unbroken() -> void:
	if PuzzleManager.is_solved(&"mirrors_unbroken"):
		DialogueManager.say("Noroi", "Yansıma yolunu tamamladı. Geçit açıldı.")
		return
	if not PuzzleManager.is_solved(&"mirrors_unbroken_mimic"):
		DialogueManager.say("Noroi", "Önce yansımanın gittiği yolu yankımla geçmeliyim.")
		return
	DialogueManager.say("Noroi", "Her düştüğümde o kırmızı çiçeği koyuyorsun. Benden ne bekliyorsun, Shilda?")
	DialogueManager.say("Shilda", "Çiçekleri geç. Sen yürüdün, yansıman da peşinden geldi.")
	DialogueManager.say("Noroi", "Konuyu değiştirme. Kimi bekliyorsun burada?")
	DialogueManager.say("Shilda", "Kimseyi beklemiyorum. Sadece birinin hatırlaması lazım.")
	DialogueManager.say("Noroi", "O zaman benden ne saklıyorsun?")
	if MirrorGlass.is_reflection_absent():
		DialogueManager.say("Noroi", "Camda sen yoksun. Şimdi ben de yokum.")
		DialogueManager.say("Shilda", "Mühür beni tuttuğundan beri yansımam çıkmıyor. Seninki lanetin azalınca geri gelir.")
	else:
		DialogueManager.say("Noroi", "Camda ben varım ama sen yoksun. Neden?")
		DialogueManager.say("Shilda", "Mühür beni tuttuğundan beri yansımam çıkmıyor.")
	DialogueManager.say("Noroi", "Cebimdeki çiçek, duvardaki çentikler; hepsi beni buraya çekmek içindi.")
	DialogueManager.say("Shilda", "Elimden başka bir şey gelmedi. Bir çiçek bırakmak, bir de beklemek.")
	DialogueManager.say("Noroi", "Beni bu yere sen mi getirdin? Doğruyu söyle.")
	DialogueManager.say("Shilda", "Hayır. Ama kapıdan girdiğini görünce umutlandım, bunu gizlemeyeceğim.")
	DialogueManager.say("Noroi", "Sen umutlandın. %s" % _deaths_line())
	DialogueManager.say("Shilda", "Biliyorum. Hepsini tek tek saydım, ben de unutmayayım diye.")
	if GameState.is_shilda_trusted():
		DialogueManager.say("Noroi", "Seni suçlamıyorum. Ama bundan sonra benden bir şey gizleme.")
		DialogueManager.say("Shilda", "Gizlemeyeceğim. Ne sorarsan açıkça söylerim.")
		DialogueManager.say("Noroi", "Çekirdekte ne çıkarsa çıksın, aynı şeyin peşindeyiz.")
		DialogueManager.say("Shilda", "Buradan çıkmak ve bunu kimin kurduğunu görmek.")
	else:
		DialogueManager.say("Noroi", "Sana güvenmiyorum, ama başladığım işi yarım bırakmam.")
		DialogueManager.say("Shilda", "Bana güvenmen şart değil. Yeter ki devam et.")
		DialogueManager.say("Noroi", "Ediyorum. Hesabı çekirdekte görürüz.")
	var ok: bool = await DialogueManager.dialogue_finished
	if not ok:
		return
	PuzzleManager.mark_solved(&"mirrors_unbroken")
	GameState.set_world_flag(&"core_path_open", true)

	var cam := get_tree().get_first_node_in_group("follow_camera")
	var door_fx: Node2D = null
	for n in get_tree().get_nodes_in_group("room_door"):
		if n is Node2D and String((n as Node).get("target_room_id") if "target_room_id" in n else "") == "mirrors_labyrinth":
			door_fx = n as Node2D
			break
	if door_fx == null:
		door_fx = get_parent() as Node2D
	if cam and cam.has_method("focus_pulse") and door_fx:
		cam.focus_pulse(door_fx.global_position + Vector2(0, -40))
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(&"seal_open")

	SaveManager.save_game()

func _core_threshold() -> void:

	if bool(GameState.player_progress_knowledge.get("core_threshold_talk", false)):

		DialogueManager.say("Noroi", "Eşik bir beden istiyor. Kristale yürürüm.")

		await DialogueManager.dialogue_finished

		return

	DialogueManager.say("Noroi", "Buradan ikimiz de çıkacağız.")
	DialogueManager.say("Shilda", "Bunu söyleyen ilk kişi sen değilsin.")
	DialogueManager.say("Noroi", "Farkındayım.")
	DialogueManager.say("Shilda", "Sanmam. İçeride neyle karşılaşacağını bilmiyorsun.")
	DialogueManager.say("Shilda", "İlerideki eşik yine bir beden isteyecek. Kendini hazırla.")
	DialogueManager.say("Noroi", "Bulutun ucundaki kristale yürürüm. Bedenim geçidi tutsun.")

	var ok: bool = await DialogueManager.dialogue_finished

	if not ok:

		return


	GameState.player_progress_knowledge["core_threshold_talk"] = true
	SaveManager.save_game()

func _core_seal_chamber() -> void:

	if PuzzleManager.is_solved(&"core_seal"):

		DialogueManager.say("Noroi", "Üç bağ da koptu.")

		await DialogueManager.dialogue_finished

		return

	if not PuzzleManager.is_solved(&"core_seal_bond_3"):

		DialogueManager.say("Noroi", "Önce üç bağı Ruh Kesimi ile koparmalıyım.")

		await DialogueManager.dialogue_finished

		return

	DialogueManager.say("Kayıt", "Deney başlatıldı, kapı dışarıdan kapatıldı. Koruma mührü devrede.")
	DialogueManager.say("Noroi", "Silindi sandığım her şey burada toplanmış. Hiçbiri kaybolmamış.")

	DialogueManager.say("Shilda", "Bağlar çekirdeği kilitliyordu.")
	DialogueManager.say("Shilda", "Üçü de koptu.")
	DialogueManager.say("Noroi", "Artık bu mühür kimseyi tutamaz.")

	var ok: bool = await DialogueManager.dialogue_finished

	if not ok:

		return

	PuzzleManager.mark_solved(&"core_seal")
	SaveManager.save_game()

func _evidence(eid: String, title: String, body: String, kind: String, section: String) -> void:

	if not GameState.player_progress_knowledge.has("evidence"):

		GameState.player_progress_knowledge["evidence"] = {}

	var ev: Dictionary = GameState.player_progress_knowledge["evidence"]

	if ev.has(eid):

		return

	ev[eid] = {"id": eid, "discovered": true, "kind": kind, "title": title, "body": body, "section": section}

	var notes: Array = GameState.player_progress_knowledge.get("journal_notes", [])

	notes.append({

		"evidence_id": eid,

		"section": section,

		"title": title,

		"body": body,

		"kind": kind,

	})

	GameState.player_progress_knowledge["journal_notes"] = notes
	GameState.player_progress_knowledge["journal_unlocked"] = true

	EchoManager.journal_updated.emit()

	preload("res://scripts/world/lore_point.gd").learn_authority_code_if_ready()

## Noroi'nin gerçek ölüm sayısı ("Ben dört kez öldüm."); sayı yoksa sabit anlatı satırı.
func _deaths_line() -> String:
	var n := int(GameState.player_progress_knowledge.get("deaths", 0))
	if n <= 0:
		return "Ben daha bir kez bile düşmedim."
	return "Ben %s kez öldüm." % _tr_number(n)


func _tr_number(n: int) -> String:
	var ones: Array[String] = ["", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz"]
	var tens: Array[String] = ["", "on", "yirmi", "otuz", "kırk", "elli", "altmış", "yetmiş", "seksen", "doksan"]
	if n >= 100:
		return str(n)
	var parts := PackedStringArray()
	if n >= 10:
		parts.append(tens[int(n / 10)])
	if n % 10 > 0:
		parts.append(ones[n % 10])
	return " ".join(parts)
