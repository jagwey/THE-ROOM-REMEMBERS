extends Node
## Geçmiş Yankısı — rüya gibi kısa sahne. İptal = ödül yok; oturum kimliğiyle bağlanır.

signal echo_started(echo_id: StringName)
signal echo_finished(echo_id: StringName)
signal journal_updated

var active_echo: StringName = &""
var _play_gen: int = 0

## echo_id → rüya satırları (TR) + günlük kaydı (evidence_id)
var _catalog: Dictionary = {
	"default": {
		"evidence_id": "ev_default_fall",
		"lines": [
			["Yankı", "Karanlık. Ayak sesleri."],
			["Yankı", "Biri fısıldadı: Oraya gitme."],
			["Yankı", "Sonra bir düşüş."],
		],
		"journal": {
			"section": "notlar",
			"title": "İlk düşüş",
			"body": "Bir fısıltı: Oraya gitme; sonra boşluk. Beden orada kaldı, ben değil.",
			"kind": "evidence",
		},
		"memory_code": "",
	},
	"shilda_flowers_echo": {
		"evidence_id": "ev_shilda_flowers",
		"lines": [
			["Yankı", "Duvarın ardında sıra sıra kurumuş kırmızı çiçekler."],
			["Yankı", "Her birinin yanına bir sayı kazınmış."],
			["Shilda", "Her ölümünde bir tane. Unutmamak için."],
		],
		"journal": {
			"section": "izler",
			"title": "Ölüm Çiçekleri",
			"body": "Her ölüm için bir çiçek saklanmış. Duvar hepsini sayıyor.",
			"kind": "evidence",
		},
		"memory_code": "",
	},
	"awakening_rift_echo": {
		"evidence_id": "ev_rift_314",
		"lines": [
			["Yankı", "Kırmızı halka. Zemin yalan söylüyor."],
			["Yankı", "Üç çatlak, bir nefes, dört kalp atışı."],
			["Yankı", "Sayı: üç, bir, dört."],
			["Noroi", "Yarıktan gelen ses benim sesim."],
			["Noroi", "Bunu ne zaman söyledim, hatırlamıyorum."],
		],
		## Sonraki dokunuşlar: sayı yeniden duyulur, sahne baştan oynamaz.
		"repeat_lines": [
			["Yankı", "Sayı: üç, bir, dört."],
		],
		"journal": {
			"section": "izler",
			"title": "Yarığın sayısı",
			"body": "Yarıktan gelen ses: 3-1-4. Ses benim ama ne zaman söylediğimi hatırlamıyorum.",
			"kind": "evidence",
		},
		"memory_code": "314",
		"memory_key": "awakening_passage",
	},
	"balcony_telescope": {
		"evidence_id": "ev_balcony_digit_1",
		"lines": [
			["Yankı", "Camın ötesinde bir iz var: eski Noroi bedenini boşluğa bırakmış."],
			["Yankı", "Karşıya o bedenin üstünden geçti. Elinde bir halka vardı."],
			["Noroi", "Merceğe altı çentik kazınmış."],
		],
		"journal": {
			"section": "izler",
			"title": "Mercekteki Çentikler",
			"body": "Merceğe altı çentik kazınmış.",
			"kind": "evidence",
		},
		"memory_code": "",
	},
	"crypt_first_bodies": {
		"evidence_id": "ev_crypt_rebirth",
		"lines": [
			["Yankı", "Yatağın başında bir gölge. Elinde şırınga yok; sadece bir çiçek."],
			["Yankı", "Yüzü kazınmış biri: Hepsini silin. Hatırlayan kalmasın."],
			["Yankı", "Fısıltı: Sen unutursan ben hatırlarım. Söz."],
		],
		"journal": {
			"section": "izler",
			"title": "Silme Emri",
			"body": "Silme emrinin altındaki imza kazınmış. Bir gölge söz vermiş: ben unutursam o hatırlayacak.",
			"kind": "evidence",
		},
		"memory_code": "",
	},
}


func _ready() -> void:
	_ensure_player_journal()


func _ensure_player_journal() -> void:
	if not GameState.player_progress_knowledge.has("journal_notes"):
		GameState.player_progress_knowledge["journal_notes"] = []
	if not GameState.player_progress_knowledge.has("echoes_seen"):
		GameState.player_progress_knowledge["echoes_seen"] = []
	if not GameState.player_progress_knowledge.has("memory_codes"):
		GameState.player_progress_knowledge["memory_codes"] = {}
	if not GameState.player_progress_knowledge.has("evidence"):
		GameState.player_progress_knowledge["evidence"] = {}


## Döner: yankı diyaloğu sonuna kadar oynandıysa true; iptal / başka yankı / bayat nesil ise false.
## (Eski `await play_echo(...)` çağrıları dönüşü yok sayabilir; geriye uyumlu.)
func play_echo(echo_id: StringName) -> bool:
	if active_echo != &"":
		return false
	_ensure_player_journal()
	_play_gen += 1
	var gen := _play_gen
	active_echo = echo_id
	echo_started.emit(echo_id)

	var key := String(echo_id)
	var entry: Dictionary = _catalog.get(key, {})
	if entry.is_empty():
		## Kaydı düşmüş ceset yankısı da buraya gelir; 3-1-4 yankısını asla ödünç almaz.
		entry = _catalog["default"]

	var sites: Array = GameState.world_memory_state["echo_sites"]
	if not sites.has(key):
		sites.append(key)

	var seen: Array = GameState.player_progress_knowledge["echoes_seen"]
	var first_time := not seen.has(key)

	## İlk dinleyişte tam sahne; sonra (varsa) kısa tekrar satırı, göz buğulanması olmadan.
	var spoken: Array = entry.get("lines", [])
	if first_time:
		DialogueManager.say("", "(gözlerin buğulanıyor)")
	elif not (entry.get("repeat_lines", []) as Array).is_empty():
		spoken = entry["repeat_lines"]
	for pair in spoken:
		if pair is Array and pair.size() >= 2:
			DialogueManager.say(String(pair[0]), String(pair[1]))
	var completed: bool = await DialogueManager.dialogue_finished

	if gen != _play_gen:
		active_echo = &""
		return false

	## İptal softlock: uyanış yarığı yankısı kodunu ve günlüğü iptal sonrası da verir.
	var grant_rewards: bool = first_time and (completed or echo_id == &"awakening_rift_echo")
	if grant_rewards:
		var first_echo := seen.is_empty()
		seen.append(key)
		_write_journal(entry.get("journal", {}), String(entry.get("evidence_id", key)), first_echo)
		var code := String(entry.get("memory_code", ""))
		if code != "":
			GameState.learn_memory_code(entry.get("memory_key", "awakening"), code)
		GameState.player_progress_knowledge["journal_unlocked"] = true
		journal_updated.emit()
		SaveManager.save_game()

	active_echo = &""
	echo_finished.emit(echo_id)
	return completed


func _write_journal(note: Dictionary, evidence_id: String, first_echo: bool) -> void:
	if note.is_empty():
		return
	var evidence: Dictionary = GameState.player_progress_knowledge["evidence"]
	if evidence.has(evidence_id):
		return
	evidence[evidence_id] = {
		"id": evidence_id,
		"discovered": true,
		"kind": String(note.get("kind", "evidence")),
		"title": String(note.get("title", "Kayıt")),
		"body": String(note.get("body", "")),
		"section": String(note.get("section", "notlar")),
	}
	var notes: Array = GameState.player_progress_knowledge["journal_notes"]
	notes.append({
		"evidence_id": evidence_id,
		"section": String(note.get("section", "notlar")),
		"title": String(note.get("title", "Kayıt")),
		"body": String(note.get("body", "")),
		"kind": String(note.get("kind", "evidence")),
		"at_death": int(GameState.player_progress_knowledge.get("deaths", 0)),
	})
	if first_echo and String(note.get("section", "")) != "gunluk":
		notes.append({
			"evidence_id": evidence_id + "_log",
			"section": "gunluk",
			"title": "Yankı notu",
			"body": String(note.get("title", "")) + ". Sesi tanıdım ama ne zaman bıraktığımı bilmiyorum.",
			"kind": "inference",
			"at_death": int(GameState.player_progress_knowledge.get("deaths", 0)),
		})


func get_notes_for_section(section: String) -> Array:
	_ensure_player_journal()
	var out: Array = []
	for n in GameState.player_progress_knowledge["journal_notes"]:
		if n is Dictionary and String(n.get("section", "")) == section:
			out.append(n)
	return out


func register_echo(echo_id: String, data: Dictionary) -> void:
	_catalog[echo_id] = data
