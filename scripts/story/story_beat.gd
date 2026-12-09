extends Area2D

## Bölge hikâye etkileşimi — kanıt, bulmaca, diyalog. İptal ödül vermez.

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

		&"library_hall":

			await _library_hall()

		&"library_witness":

			await _library_witness()

		&"library_page":

			await _library_page()

		&"experiment_cell_a", &"experiment_cell_b", &"experiment_cell_c":

			await _cell_record(String(beat_id).right(1))

		&"experiment_circuit":

			await _experiment_circuit()

		&"experiment_authority":

			await _experiment_authority()

		&"mirrors_unbroken":

			await _mirrors_unbroken()

		&"core_threshold":

			await _core_threshold()

		&"core_seal_chamber":

			await _core_seal_chamber()

		_:

			DialogueManager.say("Noroi", "Bir şey hatırlamaya çalışıyor.")

			await DialogueManager.dialogue_finished

	_busy = false

func _library_hall() -> void:
	if CurseManager.curse > 0.0:
		DialogueManager.say("Arşivci", "Lanetin hâlâ sıcak. Raflar seni tanıyor, mühürler de.")
	else:
		DialogueManager.say("Arşivci", "Yine geldin, Noroi. Bu sefer hangi rafa bakacaksın?")

	DialogueManager.say("Arşivci", "Kurucu için iki kayıt var: birinde kurtarıcı, ötekinde kapıyı kilitleyen. İmza kazınmış.")

	DialogueManager.say("Noroi", "Hangisine inanayım?")

	DialogueManager.say("Arşivci", "Kayıtlar ortada. Rafları sırayla çek.")

	var ok: bool = await DialogueManager.dialogue_finished

	if not ok:

		return

	_evidence("ev_catalog_conflict", "Kazınmış imzalar", "Buraya birçok kişi girmiş; hepsinin kaydında imza kazınmış. En sonda bir yıl var: 1995.", "open_question", "notlar")

	SaveManager.save_game()

func _library_witness() -> void:

	if PuzzleManager.is_solved(&"library_witnesses"):

		DialogueManager.say("Noroi", "Üç tanık sustu.")

		return

	DialogueManager.say("Noroi", "Saat, çiçek, mühür: kayıtlarını karşılaştırıyorum.")

	var ok: bool = await DialogueManager.dialogue_finished

	if not ok:

		return

	var ev: Dictionary = GameState.player_progress_knowledge.get("evidence", {})

	if ev.has("ev_witness_clock") and ev.has("ev_witness_flower") and ev.has("ev_witness_seal"):

		DialogueManager.say("Noroi", "Felaketi mühür başlatmamış, içeride tutmuş.")
		var understood: bool = await DialogueManager.dialogue_finished
		if not understood:
			return
		SaveManager.save_game()

	else:

		DialogueManager.say("Noroi", "Önce her tanığı tek tek dinlemeliyim.")

func _library_page() -> void:

	var room := get_tree().get_first_node_in_group("library_page_puzzle")

	if room and room.has_method("open_puzzle"):

		room.open_puzzle()

	else:

		push_warning("story_beat: library_page_puzzle eksik")

func _cell_record(cell: String) -> void:

	match cell:

		"a":

			DialogueManager.say("Kayıt", "Hücre A. Denek girişi, kapı kilidi.")
			DialogueManager.say("Kayıt", "Mühür kodu üç haneli. İlk hane: dört.")
			DialogueManager.say("Noroi", "İlk hane dört, aklımda kalsın.")

		"b":

			DialogueManager.say("Kayıt", "Hücre B. Gözlem kapısı, sessiz oda.")
			DialogueManager.say("Kayıt", "İkinci hane: bir.")
			DialogueManager.say("Shilda", "Duydun mu? Bir.")

		_:

			DialogueManager.say("Kayıt", "Hafıza koruma deneyi. Amaç: kaybedilenlerin seslerini saklamak.")
			DialogueManager.say("Kayıt", "Denek 14: Noroi. Kurucu imza: [kazınmış].")
			DialogueManager.say("Noroi", "Ben denektim, kurucu değilim.")
			DialogueManager.say("Shilda", "Kurucu başlattı. Sen içeride kaldın.")
			DialogueManager.say("Shilda", "Sesler bedenlerinden koptu. Oda onları sakladı.")
			DialogueManager.say("Shilda", "Kimseyi feda etmeyeceğiz.")
			DialogueManager.say("Shilda", "İleride bir devre yankını bekliyor. Bir ucunu o tutar.")
			DialogueManager.say("Shilda", "Ötekini sen açacaksın. Bu sefer tek başına değil.")

	var ok: bool = await DialogueManager.dialogue_finished

	if not ok:

		return

	match cell:

		"a":

			_evidence("ev_cell_a", "Hücre A kaydı", "Mühür kodu üç haneli. İlk hane: dört.", "evidence", "izler")

		"b":

			_evidence("ev_cell_b", "Hücre B kaydı", "İkinci hane: bir.", "evidence", "izler")

		_:

			_evidence("ev_cells_demo", "Hafıza bağı", "İçimdeki lanet bir hafıza deneyinden doğmuş; kapılar kapanınca gelen herkese tutunmuş.", "evidence", "notlar")

	var ev: Dictionary = GameState.player_progress_knowledge.get("evidence", {})

	if ev.has("ev_cell_a") and ev.has("ev_cell_b"):

		PuzzleManager.mark_solved(&"experiment_cells_seen")

	SaveManager.save_game()

func _experiment_circuit() -> void:

	if PuzzleManager.is_solved(&"experiment_circuit"):

		DialogueManager.say("Noroi", "Devre hazır.")

		return

	DialogueManager.say("Shilda", "Yankın bir anahtarı tutarken ötekini sen açacaksın. Sekiz saniyen var.")

	DialogueManager.say("Shilda", "Kaçırırsan baştan al. Sunak yeniden kayıt tutar.")

	var ok: bool = await DialogueManager.dialogue_finished

	if not ok:

		return

func _experiment_authority() -> void:

	DialogueManager.say("Kayıt", "Protokol yetkilisi: [kazınmış]. Araştırma Yardımcısı S.")
	DialogueManager.say("Kayıt", "Acil kapatma talebi reddedildi; mühür kodu üç hane. Haneler kayıtlara dağıtılmış.")
	DialogueManager.say("Kayıt", "Kayıt şeridinde silik bir fısıltı izi kalmış. Sözler seçilmiyor.")

	DialogueManager.say("Noroi", "Biri kimse çıkmasın diye kapıyı kilitlemiş, sesler içeride kalmış.")

	DialogueManager.say("Noroi", "Benden önce kimler vardı?")
	DialogueManager.say("Shilda", "Çok fazla insan. Çoğunun adını oda unuttu.")
	DialogueManager.say("Noroi", "Hepsini tanıyor muydun?")
	DialogueManager.say("Shilda", "Bazılarını tanıyacak kadar zamanım oldu.")
	DialogueManager.say("Shilda", "Dosyanı kazıdılar. Ben satırı ezberledim, söz vermiştim.")
	DialogueManager.say("Shilda", "Altmış sekiz yıl oldu. Kapı 1927'den beri kilitli.")
	DialogueManager.say("Shilda", "Sen 1995'te geldin.")
	DialogueManager.say("Noroi", "Geri dönmeyeceğim. Devam edelim.")

	var ok: bool = await DialogueManager.dialogue_finished

	if not ok:

		return

	GameState.set_story_flag(&"shilda_past_discovered")

	_evidence("ev_authority_desk", "Yetki masası kaydı", "Yetki masasındaki imza kazınmış; kayıtta silik bir fısıltı izi kaldı. Düzeni kimin kurduğu okunmuyor.", "evidence", "gunluk")

	SaveManager.save_game()

func _mirrors_unbroken() -> void:
	if PuzzleManager.is_solved(&"mirrors_unbroken"):
		DialogueManager.say("Noroi", "Yansıma yolunu bitirdi. Geçit açık.")
		return
	if not PuzzleManager.is_solved(&"mirrors_unbroken_mimic"):
		DialogueManager.say("Noroi", "Önce yansımanın yürüdüğü yolu yankımla yürümeliyim.")
		return
	DialogueManager.say("Noroi", "Bu çiçekleri kime bırakıyorsun, Shilda?")
	DialogueManager.say("Shilda", "Çiçekleri boş ver. Sen yürüdün, yansıman da yürüdü.")
	DialogueManager.say("Noroi", "Soruyu değiştirme. Kimi bekliyorsun?")
	DialogueManager.say("Shilda", "Bekleyen ben değilim. Hatırlayan biri olmalı, o kadar.")
	DialogueManager.say("Noroi", "Hatırlamakla saklamak aynı şey değil.")
	DialogueManager.say("Noroi", "Bu aynalarda sen yoksun. Neden hiçbir camda görünmüyorsun?")
	DialogueManager.say("Shilda", "Gölgenin yansıması olmaz. Ayna yalnız seni görür.")
	DialogueManager.say("Noroi", "Cebimdeki çiçek senin elinden. Kabul kaydı bunu söylüyor.")
	DialogueManager.say("Shilda", "Evet. Bir gölgeden ancak bu gelirdi: tek bir çiçek.")
	DialogueManager.say("Noroi", "Beni içeri sen mi çektin? Dürüst ol.")
	DialogueManager.say("Shilda", "Çekmedim. Ama o kapıdan geçtiğini görünce sevindim, inkâr edemem.")
	DialogueManager.say("Noroi", "Sen sevindin. %s" % _deaths_line())
	DialogueManager.say("Shilda", "Biliyorum. Her seferinde saydım, ben unutmayayım diye.")
	if GameState.is_shilda_trusted():
		DialogueManager.say("Noroi", "Seni suçlamıyorum. Ama artık benden bir şey saklama.")
		DialogueManager.say("Shilda", "Artık saklamayacağım. Ne sorarsan söylerim.")
		DialogueManager.say("Noroi", "Çekirdekte ne olursa olsun, ikimiz de aynı şeyi istiyoruz.")
		DialogueManager.say("Shilda", "Bu odadan çıkmak, bunu kimin yaptığını bulmak.")
	else:
		DialogueManager.say("Noroi", "Sana güvenmiyorum ama yarım bırakmayacağım.")
		DialogueManager.say("Shilda", "Güvenmen gerekmiyor. Yine de yürü.")
		DialogueManager.say("Noroi", "Yürüyorum. Çekirdekte hesaplaşırız.")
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

	DialogueManager.say("Noroi", "Buradan birlikte çıkacağız.")
	DialogueManager.say("Shilda", "Bunu söyleyen ilk kişi değilsin.")
	DialogueManager.say("Noroi", "Biliyorum.")
	DialogueManager.say("Shilda", "Hayır. Henüz bilmiyorsun.")
	DialogueManager.say("Shilda", "Önümüzdeki eşik yine bedenini isteyecek. Hazır ol.")
	DialogueManager.say("Noroi", "Bulutun ucundaki kristale dokunacağım. Bedenim geçidi açsın.")

	var ok: bool = await DialogueManager.dialogue_finished

	if not ok:

		return


	SaveManager.save_game()

func _core_seal_chamber() -> void:

	if not PuzzleManager.is_solved(&"core_seal_bond_3"):

		DialogueManager.say("Noroi", "Önce üç bağı Ruh Kesimi ile kesmeliyim.")

		await DialogueManager.dialogue_finished

		return

	DialogueManager.say("Kayıt", "Deney başladı, kapı kapandı. Koruma mührü devreye girdi.")
	DialogueManager.say("Noroi", "Silinen anılar burada tutulmuş. Hiçbiri yok olmamış.")

	DialogueManager.say("Shilda", "Bağlar çekirdeğin başındaydı.")
	DialogueManager.say("Shilda", "Üç bağ da kesildi.")
	DialogueManager.say("Noroi", "Mühür artık kimseyi tutmuyor.")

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
		return "Ben on iki kez öldüm."
	return "Ben %s kez öldüm." % _tr_number(n)


func _tr_number(n: int) -> String:
	var ones: Array[String] = ["", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz"]
	var tens: Array[String] = ["", "on", "yirmi", "otuz", "kırk", "elli", "altmış", "yetmiş", "seksen", "doksan"]
	if n >= 100:
		return str(n)
	var parts: PackedStringArray = []
	if n >= 10:
		parts.append(tens[int(n / 10)])
	if n % 10 > 0:
		parts.append(ones[n % 10])
	return " ".join(parts)
