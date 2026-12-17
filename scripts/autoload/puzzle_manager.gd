extends Node
## Bulmaca durumu — world_memory_state.puzzles + bayrak migrasyonu.

const SealBanner := preload("res://scripts/ui/seal_banner.gd")

signal puzzle_solved(puzzle_id: StringName)
## Plaka bulmacaları: ağırlık durdukça canlı (yalnız bellekte, kaydedilmez).
signal live_changed(puzzle_id: StringName, live: bool)
## Oyuncu eyleminden doğan canlı açılış/kapanış geri bildirimi (yükleme sonrası ilk anlarda yayılmaz).
signal live_feedback(puzzle_id: StringName, live: bool)

var solved: Dictionary = {}
var _live: Dictionary = {}


func _ready() -> void:
	DeathManager.death_started.connect(_on_death_started)
	sync_from_world()


func _sync_legacy_flags_into_puzzles() -> void:
	var pz: Dictionary = GameState.world_memory_state.get("puzzles", {})
	if not pz is Dictionary:
		pz = {}
		GameState.world_memory_state["puzzles"] = pz
	var changed := false
	if bool(GameState.get_world_flag(&"awakening_door_opened", false)) and not bool(pz.get("awakening_weight", false)):
		pz["awakening_weight"] = true
		changed = true
	if bool(GameState.get_world_flag(&"awakening_crystal_cracked", false)) and not bool(pz.get("awakening_memory_code", false)):
		pz["awakening_memory_code"] = true
		changed = true
	## Eski kayıt: Ruh Kesimi mührü kırılmışsa balkon boşluğu aşılmış sayılır.
	if bool(pz.get("soul_seal_balcony", false)) and not bool(pz.get("awakening_balcony_crossed", false)):
		pz["awakening_balcony_crossed"] = true
		changed = true
	## Eski kayıt: geçit halkaları yoktu; mühür odası bulmacası çözülmüşse geçit zaten aşılmış sayılır.
	if (bool(pz.get("awakening_seal_weight", false)) or bool(pz.get("awakening_memory_code", false))) and not bool(pz.get("awakening_passage_rings", false)):
		pz["awakening_passage_rings"] = true
		changed = true
	_migrate_awakening_clues(pz)
	if changed:
		GameState.knowledge_changed.emit(&"world")


func _migrate_awakening_clues(puzzles: Dictionary) -> void:
	var progress := GameState.player_progress_knowledge
	var codes: Dictionary = progress.get("memory_codes", {})
	if codes.get("awakening") == "314":
		var lives: Dictionary = progress.get("memory_code_life", {})
		if not codes.has("awakening_passage"):
			codes["awakening_passage"] = "314"
			if lives.has("awakening"):
				lives["awakening_passage"] = lives["awakening"]
		codes.erase("awakening")
		lives.erase("awakening")
	if bool(puzzles.get("awakening_memory_code", false)):
		return
	if progress.get("echoes_seen", []).has("balcony_telescope"):
		GameState.learn_seal_digit("7")
	if bool(puzzles.get("awakening_crypt_pages", false)):
		GameState.learn_seal_digit("2")
	if bool(puzzles.get("awakening_crypt_bed", false)):
		GameState.learn_seal_digit("5")


func sync_from_world() -> void:
	_sync_legacy_flags_into_puzzles()
	solved.clear()
	var pz: Dictionary = GameState.world_memory_state.get("puzzles", {})
	if not pz is Dictionary:
		pz = {}
		GameState.world_memory_state["puzzles"] = pz
	for k in pz.keys():
		if bool(pz[k]):
			solved[String(k)] = true


func mark_solved(puzzle_id: StringName) -> void:
	var key := String(puzzle_id)
	if solved.get(key, false):
		return
	solved[key] = true
	_partial_dict().erase(key)
	var pz: Dictionary = GameState.world_memory_state.get("puzzles", {})
	if not pz is Dictionary:
		pz = {}
		GameState.world_memory_state["puzzles"] = pz
	pz[key] = true
	match puzzle_id:
		&"awakening_weight":
			GameState.set_world_flag(&"awakening_door_opened", true)
		&"awakening_memory_code":
			GameState.set_world_flag(&"awakening_crystal_cracked", true)
		&"decay_vine_shortcut", &"decay_vines":
			GameState.set_world_flag(&"decay_vine_open", true)
		&"decay_archive_key":
			GameState.set_world_flag(&"decay_archive_open", true)
		&"decay_weight_latch":
			GameState.set_world_flag(&"decay_weight_latched", true)
		&"core_bloom_order", &"core_vault_order", &"library_shelf_order", &"mirrors_labyrinth_crossed":
			var cm := get_node_or_null("/root/CurseManager")
			if cm and cm.has_method("clear_curse"):
				cm.clear_curse(8.0)
		_:
			pass
	puzzle_solved.emit(puzzle_id)
	MobileInputManager.haptic(&"solve")
	_celebrate_solve(puzzle_id)


## Bulmaca türüne göre mevcut SFX (bağ/kilit/plaka/yankı... her çözülüş farklı duyulur).
const SOLVE_SFX := [
	["bond", &"echo_playback", -7.0],
	["seal", &"seal_key", -6.0],
	["lock", &"seal_key", -6.0],
	["latch", &"seal_key", -6.0],
	["key", &"seal_key", -6.0],
	["weight", &"plate_press", -4.0],
	["plate", &"plate_press", -4.0],
	["stand", &"plate_press", -4.0],
	["echo", &"echo_record", -6.0],
	["corpse", &"corpse_drag", -8.0],
	["dials", &"clock_tick", -4.0],
	["code", &"clock_tick", -4.0],
	["circuit", &"clock_tick", -4.0],
	["cross", &"door_open", -8.0],
	["walk", &"door_open", -8.0],
	["order", &"discovery", -8.0],
	["shelves", &"discovery", -8.0],
	["bloom", &"discovery", -8.0],
	["bellroom", &"discovery", -8.0],
	["shrine", &"discovery", -8.0],
]


static func solve_sfx_for(puzzle_id: StringName) -> Array:
	var id := String(puzzle_id)
	for e in SOLVE_SFX:
		if id.contains(String(e[0])):
			return [e[1], e[2]]
	return [&"seal_open", -8.0]


## İlk çözümde kısa bir ödül: ses + afiş. Testler afişi beklemesin diye başlıksız kalır.
func _celebrate_solve(puzzle_id: StringName = &"") -> void:
	if is_inside_tree():
		var am := get_node_or_null("/root/AudioManager")
		if am and am.has_method("play_sfx"):
			var pick := solve_sfx_for(puzzle_id)
			am.play_sfx(pick[0], pick[1])
	if OS.get_environment("TORIMON_TEST") == "1":
		return
	SealBanner.show_banner("HATIRLANDI", "Bir kilit daha açıldı.")


func is_solved(puzzle_id: StringName) -> bool:
	return bool(solved.get(String(puzzle_id), false))


## Plaka canlı durumu: ağırlık varken true. Kaydedilmez; oda değişince plakalar yeniden yazar.
func set_live(puzzle_id: StringName, live: bool) -> void:
	var key := String(puzzle_id)
	if _live.has(key) == live:
		return
	if live:
		var room := RoomManager.get_active_room_id()
		if room == &"":
			room = StringName(GameState.character_current_life_knowledge.get("room", ""))
		_live[key] = room
		_note_partial(key, room)
	else:
		_live.erase(key)
		_partial_dict().erase(key)
	live_changed.emit(puzzle_id, live)


## Kayıtta kalan "kısmi ilerleme" işareti: çözülmemiş bulmaca canlıyken yazılır (bulmaca id -> oda id),
## canlı kapanınca ya da çözülünce silinir. Yükleme canlı durumu silerse işaret kalır -> "sıfırlandı" notu.
func _partial_dict() -> Dictionary:
	var pk: Dictionary = GameState.player_progress_knowledge
	if not (pk.get("partial_puzzles") is Dictionary):
		pk["partial_puzzles"] = {}
	return pk["partial_puzzles"]


func _note_partial(key: String, room: StringName) -> void:
	if solved.get(key, false):
		return
	_partial_dict()[key] = String(room)


## Kayıt yükleme: canlı durum bellekte tutulur, kayıtta yok -> sıfırlanır (kısmi işaretleri kalır).
func reset_live_for_load() -> void:
	_live.clear()


## Odaya girişte: bu odada kısmi ilerleme kaybolmuş (çözülmemiş + canlı değil) bulmaca varsa true döner
## ve işaretleri temizler (bildirim bir kez gösterilir).
func take_reset_notice(room_id: StringName) -> bool:
	var d := _partial_dict()
	var hit := false
	for key in d.keys():
		if String(d[key]) != String(room_id):
			continue
		if solved.get(String(key), false) or _live.has(String(key)):
			d.erase(key)
			continue
		d.erase(key)
		hit = true
	return hit


func is_live(puzzle_id: StringName) -> bool:
	return _live.has(String(puzzle_id))


func register_fail(puzzle_id: StringName) -> void:
	if puzzle_id == &"" or is_solved(puzzle_id):
		return
	_increment_hint_counter("hint_fails", String(puzzle_id))
	SaveManager.request_resume_save()


func _on_death_started(_reason: StringName) -> void:
	var room := RoomManager.get_active_room_id()
	var counted: Array = []
	for key in _live:
		if _live[key] == room:
			_increment_hint_counter("hint_deaths", key)
			counted.append(String(key))
	## Canlı plakası olmayan bulmacalarda da ölüm sayılsın: odanın çözülmemiş ilk bulmacası.
	var active := String(_active_unsolved_puzzle_for_room(room))
	if active != "" and not counted.has(active):
		_increment_hint_counter("hint_deaths", active)


## Odanın çözülmemiş ilk bulmacası (sıra ROOM_PUZZLES). Oda bitmiş / bulmacasız ise &"".
func _active_unsolved_puzzle_for_room(room_id: StringName) -> StringName:
	var room := String(RoomManager.resolve_room_id(room_id))
	for legacy in LEGACY_ROOM_DONE.get(room, []):
		if is_solved(StringName(String(legacy))):
			return &""
	for candidate in ROOM_PUZZLES.get(room, []):
		var id := StringName(String(candidate))
		if not is_solved(id):
			return id
	return &""


func _increment_hint_counter(counter: String, id: String) -> void:
	var stored: Variant = GameState.world_memory_state.get(counter)
	var counts: Dictionary = stored if stored is Dictionary else {}
	counts[id] = int(counts.get(id, 0)) + 1
	GameState.world_memory_state[counter] = counts


func explicit_unlocked(id: StringName) -> bool:
	var fails: Variant = GameState.world_memory_state.get("hint_fails")
	var deaths: Variant = GameState.world_memory_state.get("hint_deaths")
	var key := String(id)
	return (fails is Dictionary and int(fails.get(key, 0)) >= 3) \
		or (deaths is Dictionary and int(deaths.get(key, 0)) >= int(HINT_DEATH_UNLOCK.get(id, 1)))


## Çoklu plaka kapısı: eski kayıt (legacy_id çözülmüş) VEYA listedeki her ID çözülmüş/canlı.
func gate_open(all_ids: PackedStringArray, legacy_id: StringName = &"") -> bool:
	if legacy_id != &"" and is_solved(legacy_id):
		return true
	if all_ids.is_empty():
		return false
	for id in all_ids:
		if not (is_solved(StringName(id)) or is_live(StringName(id))):
			return false
	return true


## Ölüm kapısı (§4.4): explicit kademe bu kadar oda-içi ölümle açılır (varsayılan 1).
## HINTS dışında tutulur ki her HINTS girdisi yalnız metin kademeleri içersin.
const HINT_DEATH_UNLOCK: Dictionary = {
	&"awakening_corpse_plate": 2,
	&"awakening_balcony_crossed": 2,
	&"decay_vines": 2,
	&"decay_weight_corpse": 2,
	&"decay_greenhouse_pot": 2,
	&"decay_greenhouse": 2,
	&"decay_shilda_wall_broken": 2,
	&"library_witnesses": 2,
	&"core_threshold_crossed": 2,
	&"mirrors_labyrinth_crossed": 2,
	&"experiment_quarantine_done": 2,
	&"experiment_cell_a": 2,
	&"experiment_cell_b": 2,
	&"experiment_cell_c": 2,
	&"experiment_cells_seen": 2,
}


const HINTS: Dictionary = {
	&"awakening_weight": {
		"goal": "Kapının önündeki plakaya bir ağırlık gerek.",
		"orientation": "Taşı itebilirsin; ölünce kalan bedenin de ağırlık sayılır.",
		"explicit": "Taşı plakaya it ya da plakanın üstünde ölüp bedenini orada bırak."
	},
	&"awakening_corpse_plate": {
		"goal": "Kapı, plakanın üstünde bir beden ister.",
		"orientation": "Kanlı dikene iki kez dokun: ölürsün, bedenin plakaya düşer.",
		"explicit": "Plakanın yanındaki dikene iki kez dokun; bedenin kapıyı açık tutar."
	},
	&"awakening_balcony_crossed": {
		"goal": "Balkonun ortası çökmüş; kapı uçurumun karşısında.",
		"orientation": "Atlayarak geçilmez. Boşluğa köprü olacak bir şey lazım.",
		"explicit": "Uçurumun başındaki dikene iki kez dokun; bedenin köprü olur."
	},
	&"awakening_passage_rings": {
		"goal": "Halkalar belli bir sırayla dokunulmayı bekliyor.",
		"orientation": "Yarıktaki ses üç sayı fısıldıyor; saat de aynı anda durmuş.",
		"explicit": "Halkalara 3, 1, 4 sırasıyla dokun."
	},
	&"awakening_vigil_trace": {
		"goal": "Nöbet odasında gölgeler yürüyor.",
		"orientation": "Kapıyı gösteren gölge, ötekiler gibi yarı yolda silinmez.",
		"explicit": "Sağdaki kapıya kadar yürüyen gölgeyi takip et."
	},
	&"awakening_memory_code": {
		"goal": "Taş mühür üç haneli bir sayı bekliyor.",
		"orientation": "Hanelerden biri balkonda, ikisi mahzende saklı.",
		"explicit": "Mercek yedi, tablet iki, yatak beş: 7-2-5."
	},
	&"decay_vines": {
		"goal": "Sarmaşık yolu kapatmış; kılıç işe yaramıyor.",
		"orientation": "Çiçek yakar. Çiçekli bir beden sarmaşığı yakıp kül eder.",
		"explicit": "Çiçeği al, kırık camda öl; çiçekli ceset sarmaşığı yakar."
	},
	&"decay_weight_latch": {
		"goal": "Sürgülü kapı kilitli.",
		"orientation": "Yerdeki plaka ağırlıkla çalışır; mekanizma sürgüyü tutar.",
		"explicit": "Taşı plakaya it; kapı ağırlık durdukça açık kalır."
	},
	&"decay_weight_corpse": {
		"goal": "Kapı hem taşı hem bedeni bekliyor.",
		"orientation": "Taş sürgüyü tutar. Dikenli plaka ise bir beden ister.",
		"explicit": "Taşı plakaya it; dikene iki kez dokunup bedenini diğer plakada bırak."
	},
	&"decay_greenhouse_pot": {
		"goal": "Sera mührü yalnızca doğru saksıyı tanır.",
		"orientation": "Camdaki not ortadaki saksıyı anlatıyor; dikeni orada.",
		"explicit": "Siluetin diz çöktüğü orta saksının dikenine iki kez dokun."
	},
	&"decay_greenhouse": {
		"goal": "Sera mührü tek bir saksıya bağlı.",
		"orientation": "Camdaki not bir saksıdan söz ediyor; dikeni orada.",
		"explicit": "Siluetin diz çöktüğü orta saksıda öl; bedenin mührü açar."
	},
	&"decay_shilda_wall_broken": {
		"goal": "Çatlak duvar kılıçla yıkılmaz. Bulutu cesedinle geç.",
		"orientation": "Cesedini buluta bırak, geç. Gözler kızarınca kenara çekil.",
		"explicit": "İki çarpma duvarı yıkar. Üç kez öldüysen tek çarpma yeter."
	},
	&"decay_garden_trust": {
		"goal": "Arşiv kapısı kapalı; bahçede biri bekliyor.",
		"orientation": "Shilda kırmızı çiçeği tanıyor. Onunla konuş.",
		"explicit": "Shilda ile konuş; konuşma bitince sağ kapı açılır."
	},
	&"decay_archive_key": {
		"goal": "Arşiv kapısı mühürlü; anahtarı Shilda'da.",
		"orientation": "Bahçede Shilda bekliyor; onunla konuş.",
		"explicit": "Taş bankın yanındaki Shilda ile konuş; kapıyı o açar."
	},
	&"library_hall_shelves": {
		"goal": "Raflardaki üç kitap sırayla çekilmeli.",
		"orientation": "Kayıt A sırayı söylüyor. Kitapları o sırayla çek.",
		"explicit": "Önce saat, sonra çiçek, en son mühür kitabını çek."
	},
	&"library_witnesses": {
		"goal": "Üç tanığı dinle: saat, çiçek, mühür.",
		"orientation": "Her tanık bir rakam söyler; sıra saat, çiçek, mühür.",
		"explicit": "Üç tanığı dinle, mühre 2-5-1 gir."
	},
	&"library_clockroom": {
		"goal": "Kadran üç akrebin sırasını bekliyor.",
		"orientation": "En eski saatten başla; cep saati en son.",
		"explicit": "1927'de üç, 1995'te dokuz, cep saati altı: 3-9-6."
	},
	&"library_page_order": {
		"goal": "Dağınık sayfaları doğru sıraya diz.",
		"orientation": "Kayıtları oku; her olay bir öncekinin sonucu.",
		"explicit": "Önce deney, sonra kapı, en son mühür; olayları bu sırayla diz."
	},
	&"mirrors_reverse_crossed": {
		"goal": "Aynalı zeminde sağ ile sol yer değiştiriyor.",
		"orientation": "Zeminde kırmızı şeritler var. Yönler ters; atlayarak geç.",
		"explicit": "Yönler ters; kırmızı şeritlerden atla, kalkanlı gölgeye vurma."
	},
	&"mirrors_gallery_plate_1": {
		"goal": "Galerideki ilk plaka bir ağırlık bekliyor.",
		"orientation": "Taşı sola it; plaka ağırlığı duyunca kalıcı kilitlenir.",
		"explicit": "Galerideki taşı soldaki ilk plakaya it."
	},
	&"mirrors_gallery_plate_2": {
		"goal": "Ortadaki mor ruh mührü yolu ve taşı kesiyor.",
		"orientation": "Ruh Kesimi mührü kırar ve galerinin öbür yarısını açar.",
		"explicit": "Ortadaki mor mührü Ruh Kesimi ile kes."
	},
	&"mirrors_gallery_plate_3": {
		"goal": "Son plaka galerinin sağ ucunda boş duruyor.",
		"orientation": "Mühür kırılınca aynı taşı sağdaki son plakaya itebilirsin.",
		"explicit": "Taşı kırılan mühürden geçirip sağdaki son plakaya it."
	},
	&"mirrors_1927_walk": {
		"goal": "Gece kendiliğinden ilerliyor; siluet yol gösteriyor.",
		"orientation": "Siluet yürüyor; her durağında yanında bekle.",
		"explicit": "Siluetin peşinden sağ uca yürü, sonra yankıya dokun."
	},
	&"mirrors_unbroken_mimic": {
		"goal": "Kırılmayan ayna kapalı; yankı plakası bir ağırlık bekliyor.",
		"orientation": "Yankı Sunağı'na dokun; yankın senin yürüdüğün yolu tekrarlar.",
		"explicit": "Sunağa dokun, yankı plakasına yürü; yankın plakaya basınca ayna açılır."
	},
	&"core_entry_echo": {
		"goal": "Kristale giden yolu bir kapı kesiyor.",
		"orientation": "Sunak yankını kaydeder; kapı bir plakanın ağırlığına bağlı.",
		"explicit": "Sunağa dokun, plakaya yürü, yankın plakadayken kapıdan geç."
	},
	&"core_threshold_crossed": {
		"goal": "Kırmızı bulut canlıyı yer; geçit bulutun ötesinde.",
		"orientation": "Ölü beden laneti emer. Bulutun kenarındaki kırmızı kristal yol açar.",
		"explicit": "Bulutun kenarındaki kristalde öl; bedenin sisin ortasını açar, geç."
	},
	&"core_seal_bond_1": {
		"goal": "Mührün üç bağı var; hepsi Ruh Kesimi ile kesilir.",
		"orientation": "Bağlar birbirine bağlı; biri kesilmeden öteki gevşemez.",
		"explicit": "Ruh Kesimi ile en soldaki bağı kes."
	},
	&"core_seal_bond_2": {
		"goal": "İlk bağ kesildi, ikincisi hâlâ tutuyor.",
		"orientation": "İkinci bağ ancak birincisinden sonra gevşer.",
		"explicit": "Ruh Kesimi ile ortadaki bağı kes."
	},
	&"core_seal_bond_3": {
		"goal": "İki bağ kesildi, sonuncusu hâlâ tutuyor.",
		"orientation": "Son bağ ikincisinden sonra gevşer.",
		"explicit": "Ruh Kesimi ile en sağdaki bağı kes."
	},
	&"core_seal": {
		"goal": "Çekirdeğin ana mührü kırılmalı, çıkış açılmalı.",
		"orientation": "İki mühür parçası da birleşmeden çekirdeğin savunması gevşemez.",
		"explicit": "Çekirdeğin merkezine yaklaş, Ruh Kesimi ile mührü kır."
	},
	&"core_defense": {
		"goal": "Çekirdek kristali son gölge dalgasını çağırıyor.",
		"orientation": "Gölgeler iki uçtan kristale yürür. Kristalin başında dur, onları kes.",
		"explicit": "Kristale dokun, gelen dört gölgeyi kes; kristal üç darbe taşır."
	},
	&"core_bloom_order": {
		"goal": "Perdeyi aşınca bahçenin ortasındaki kırmızı çiçeğe git.",
		"orientation": "Shilda çiçeğin yanında bekliyor; onunla yüzleş.",
		"explicit": "Kırmızı çiçekte Shilda ile yüzleş ve kararını söyle; çekirdek kapısı açılır."
	},
	&"core_bloom_weight": {
		"goal": "Önce kırmızı perdeyi aş.",
		"orientation": "Perde yürüyerek geçilmez; Gölge Atılması gerekir.",
		"explicit": "Perdeye koş ve Gölge Atılması ile içinden geç."
	},
	&"core_vault_order": {
		"goal": "Hafıza kasası karanlık. Üç sütun bir tarih sırası istiyor.",
		"orientation": "Topladığın tarihleri hatırla; sütunlar zamanın akışını ister.",
		"explicit": "1927, sonra 1995, sonra Son. Kasa ancak o zaman açılır."
	},
	&"library_shelf_order": {
		"goal": "Yasak kanada giden tahta henüz inmedi.",
		"orientation": "Yere düşen kitaptaki notu oku, sırayı bul.",
		"explicit": "Ses, mühür, çiçek. Bu sıra tahtayı indirir."
	},
	&"soul_seal_forbidden": {
		"goal": "Yasak kanatta iki mor mühür yolu kesiyor.",
		"orientation": "Havadaki kesik sana Ruh Kesimi'ni verir. Mühürler o güçle kırılır.",
		"explicit": "Ruh Kesimi ile önce yakındaki mührü kes."
	},
	&"soul_seal_forbidden_2": {
		"goal": "İlk mühür kesildi, ikincisi hâlâ yolu kapatıyor.",
		"orientation": "İkinci mühür, ilki kesilmeden sana açılmaz.",
		"explicit": "Ruh Kesimi ile ikinci mührü de kes."
	},
	&"mirrors_labyrinth_crossed": {
		"goal": "Uçurumun karşısı tavandaki aynada görünüyor.",
		"orientation": "Mavi yansıma gerçek taş. Soluk kırmızı olan sahte.",
		"explicit": "Mavi taşlardan git; son boşlukta kristalde öl, bedenin köprü olur."
	},
	&"mirrors_shrine_trial": {
		"goal": "Tapınağın sonundaki geçit kırmızı perdelerle kapalı.",
		"orientation": "Sunaktaki Gölge Atılması seni perdelerden geçirir.",
		"explicit": "Sunağa dokun, üç perdeden ve boşluktan atılarak geç."
	},
	&"experiment_intake": {
		"goal": "Terazi kapısı kapalı; kefeye bir ağırlık gerek.",
		"orientation": "Ağırlık taşını sağdaki terazinin plakasına it.",
		"explicit": "Ağırlık taşını sağdaki plakaya it; terazi kapısı açılır."
	},
	&"experiment_authority": {
		"goal": "Mührün üç hanesi başka odalardaki kayıtlarda.",
		"orientation": "Hücre A, Hücre B, Kabul Kaydı: sırayla birer hane.",
		"explicit": "Kod 418: Hücre A dört, Hücre B bir, Kabul sekiz; mühre gir."
	},
	&"experiment_circuit": {
		"goal": "Yankın plakada kalırken sen kristale koş.",
		"orientation": "Sunağa dokun, plakaya yürü, kayıt bitene dek bekle.",
		"explicit": "Plakada sekiz saniye dur, sonra kristale koş; yankı plakada kalır."
	},
	&"experiment_quarantine_done": {
		"goal": "Kırmızı sis canlıyı yer. Rapor sisin ötesinde, yüksek rafta.",
		"orientation": "Sis lanet biriktirir: içinde kalırsan ölürsün, ceset laneti emer.",
		"explicit": "Sise gir, lanetten öl; cesedin yanından geçip rafa zıpla."
	},
	&"memory_uyanis": {
		"goal": "Nöbet odasında S.'nin günlüğünden bir sayfa var.",
		"orientation": "Mor ışıklı defteri bul ve oku.",
		"explicit": "Nöbet odasının solundaki günlük sayfasını oku."
	},
	&"memory_decay": {
		"goal": "Sarmaşık koridorunda S.'nin günlüğünden bir sayfa var.",
		"orientation": "Mor ışıklı defteri bul ve oku.",
		"explicit": "Sarmaşık kapısının sağındaki günlük sayfasını oku."
	},
	&"memory_kutuphane": {
		"goal": "Saat odasında kırık bir anı dağınık duruyor.",
		"orientation": "Parçaları oku; tarihler ve neden-sonuç sırayı verir.",
		"explicit": "Eylül 1924, Şubat 1925, Haziran 1925 sırasıyla dokun."
	},
	&"memory_deney": {
		"goal": "Devre odasında kırık bir anı dağınık duruyor.",
		"orientation": "Parçaları oku; tarihler ve neden-sonuç sırayı verir.",
		"explicit": "Ocak, Ağustos, Aralık 1926 sırasıyla dokun."
	},
	&"memory_aynalar": {
		"goal": "Aynalı odada kırık bir anı dağınık duruyor.",
		"orientation": "Parçaları oku; tarihler ve neden-sonuç sırayı verir.",
		"explicit": "Mart, Mayıs, Haziran 1927 sırasıyla dokun."
	},
	&"awakening_s_room": {
		"goal": "Rafta S.'nin defteri duruyor.",
		"orientation": "Duvardaki izler deftere çıkıyor; rafa git.",
		"explicit": "Raftaki S.'nin defterini baştan sona oku."
	},
	&"experiment_cell_a": {
		"goal": "A hücresinin kapısı kapalı; içeride bir kayıt var.",
		"orientation": "Kapının önündeki plaka yalnız beden ağırlığıyla açılır.",
		"explicit": "İlk dikene iki kez dokun; bedenin plakada kalınca kapı açılır."
	},
	&"experiment_cell_b": {
		"goal": "B hücresinin kapısı kapalı; ikinci kayıt içeride.",
		"orientation": "Orta plaka da beden ağırlığı bekliyor.",
		"explicit": "İkinci dikene iki kez dokun; kapı açılınca kaydı oku."
	},
	&"experiment_cell_c": {
		"goal": "C hücresinin kapısı kapalı; son kayıt içeride.",
		"orientation": "Son plaka için de bir beden bırakmalısın.",
		"explicit": "Üçüncü dikene iki kez dokun; C hücresindeki kaydı oku."
	},
	&"experiment_cells_seen": {
		"goal": "Deneğin dosyasını okumadan sağ kapı açılmaz.",
		"orientation": "Hücre kapısını plakadaki bedenle açıp dosyayı oku.",
		"explicit": "Hücreyi açıp Denek 14 dosyasını oku; sağ kapı açılır."
	}
}


## Oda -> sırayla bakılacak çözülmemiş bulmaca. Günlük ipucu bunu kullanır.
const ROOM_PUZZLES: Dictionary = {
	"awakening": [&"awakening_corpse_plate"],
	"awakening_balcony": [&"awakening_balcony_crossed"],
	"awakening_passage": [&"awakening_passage_rings"],
	"awakening_vigil": [&"awakening_vigil_trace"],
	"decay_vines": [&"decay_vines"],
	"decay_weight": [&"decay_weight_latch", &"decay_weight_corpse"],
	"decay_greenhouse": [&"decay_greenhouse"],
	"decay_shilda_wall": [&"decay_shilda_wall_broken"],
	"decay_garden": [&"decay_garden_trust"],
	"library_hall": [&"library_hall_shelves"],
	"library_witness": [&"library_witnesses"],
	"library_clockroom": [&"library_clockroom"],
	"library_page": [&"library_page_order"],
	"library_forbidden_wing": [&"soul_seal_forbidden", &"soul_seal_forbidden_2"],
	"experiment_cells": [&"experiment_cell_a", &"experiment_cells_seen"],
	"experiment_authority": [&"experiment_authority"],
	"experiment_intake": [&"experiment_intake"],
	"experiment_circuit": [&"experiment_circuit"],
	"experiment_quarantine": [&"experiment_quarantine_done"],
	"mirrors_reverse": [&"mirrors_reverse_crossed"],
	"mirrors_gallery": [&"mirrors_gallery_plate_1", &"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"],
	"mirrors_unbroken": [&"mirrors_unbroken_mimic"],
	"mirrors_labyrinth": [&"mirrors_labyrinth_crossed"],
	"mirrors_shrine": [&"mirrors_shrine_trial"],
	"mirrors_1927": [&"mirrors_1927_walk"],
	"core_bloom_garden": [&"core_bloom_weight", &"core_bloom_order"],
	"core_memory_vault": [&"core_vault_order"],
	"core_threshold": [&"core_threshold_crossed"],
	"core_seal_chamber": [&"core_seal_bond_1", &"core_seal_bond_2", &"core_seal_bond_3"],
	"awakening_s_room": [&"awakening_s_room"],
	"core": [&"core_entry_echo", &"core_seal", &"core_defense"],
}


## Eski kayıt: bu id çözülmüşse oda zaten geçilmiş sayılır, yeni bulmaca ipucu gösterilmez.
const LEGACY_ROOM_DONE: Dictionary = {
	"decay_vines": [&"decay_vine_shortcut"],
	"decay_weight": [&"decay_weight_latch"],
	"decay_greenhouse": [&"decay_greenhouse"],
	"decay_garden": [&"decay_archive_key"],
	"awakening_passage": [&"awakening_memory_code"],
}


## Günlük açılınca kademe artar: 1 hedef, 2 yön, 3 açık cevap. Üçten sonra artmaz.
## Oyuncunun elle açtığı kademe (reveal_next_hint_tier) bundan düşükse onu geçer.
func journal_hint_for_active_room() -> Dictionary:
	var room := String(RoomManager.get_active_room_id())
	var pid := _active_unsolved_puzzle_for_room(StringName(room))
	if pid == &"":
		return {}
	var visits: Dictionary = GameState.player_progress_knowledge.get("hint_visits", {})
	var n := mini(int(visits.get(room, 0)) + 1, 3)
	visits[room] = n
	GameState.player_progress_knowledge["hint_visits"] = visits
	var manual := _manual_tier(pid)
	if manual >= n:
		return journal_hint_for_room(StringName(room))
	return {"title": "Bu oda", "body": get_current_hint(pid, n)}


# --- Elle açılan ipucu kademeleri (world_memory_state["hint_manual"]: puzzle id -> 1..3) ---

func _manual_dict() -> Dictionary:
	var d: Variant = GameState.world_memory_state.get("hint_manual", null)
	if not d is Dictionary:
		d = {}
		GameState.world_memory_state["hint_manual"] = d
	return d


func _manual_tier(pid: StringName) -> int:
	return clampi(int(_manual_dict().get(String(pid), 1)), 1, 3)


## Odanın şu anki ipucu kademesi: 1 hedef, 2 yön, 3 açık cevap; bulmaca yoksa / oda bittiyse 0.
## Ayar (GameSettings.max_hint_tier) üst sınırdır.
func get_hint_tier_for_room(room_id: StringName) -> int:
	var pid := _active_unsolved_puzzle_for_room(room_id)
	if pid == &"":
		return 0
	return mini(_manual_tier(pid), maxi(1, GameSettings.max_hint_tier()))


## Oyuncu "bir ipucu daha" istedi: kademe 1→2→3 (ayarın izin verdiği kadar), kalıcı saklanır.
## Elle istenen 3. kademe ölüm/hata kapısını beklemez (oyuncunun açık isteği).
func reveal_next_hint_tier(room_id: StringName) -> Dictionary:
	var pid := _active_unsolved_puzzle_for_room(room_id)
	if pid == &"":
		return {}
	var cap := clampi(GameSettings.max_hint_tier(), 1, 3)
	var next := mini(_manual_tier(pid) + 1, cap)
	_manual_dict()[String(pid)] = next
	GameState.knowledge_changed.emit(&"world")
	SaveManager.request_resume_save()
	return journal_hint_for_room(room_id)


## Oda ipucu (sayaç artırmadan): {title, body, tier, max_tier, puzzle_id, room_id}. Bulmaca yoksa {}.
func journal_hint_for_room(room_id: StringName) -> Dictionary:
	var room := RoomManager.resolve_room_id(room_id)
	var pid := _active_unsolved_puzzle_for_room(room)
	if pid == &"":
		return {}
	var tier := get_hint_tier_for_room(room)
	var h := get_hints(pid)
	var key: String = ["goal", "goal", "orientation", "explicit"][clampi(tier, 1, 3)]
	return {
		"title": "Bu oda",
		"body": String(h.get(key, "")),
		"tier": tier,
		"max_tier": clampi(GameSettings.max_hint_tier(), 1, 3),
		"puzzle_id": pid,
		"room_id": room,
	}


## Ölüm döngüsü yardımı: odanın çözülmemiş ilk bulmacası için yön veya açılmış çözüm.
## Odaya özel ipucu yoksa boş döner.
func helper_hint_for_room(room_id: StringName) -> String:
	var room := String(room_id)
	var list: Array = ROOM_PUZZLES.get(room, [])
	for legacy in LEGACY_ROOM_DONE.get(room, []):
		if is_solved(StringName(String(legacy))):
			return ""
	for candidate in list:
		var id := StringName(String(candidate))
		if is_solved(id) or not HINTS.has(id):
			continue
		if explicit_unlocked(id):
			return get_current_hint(id, 3)
		return String(get_hints(id).get("orientation", ""))
	return ""


func get_hints(puzzle_id: StringName) -> Dictionary:
	return HINTS.get(puzzle_id, {
		"goal": "Odadaki izleri ve mekanizmaları incele.",
		"orientation": "Çevredeki yankılar ve nesneler yol gösterir.",
		"explicit": "Bulmacanın parçalarını sırayla birleştir."
	})


func get_current_hint(puzzle_id: StringName, tier: int = 1) -> String:
	var h := get_hints(puzzle_id)
	tier = mini(tier, GameSettings.max_hint_tier()) ## İpucu seviyesi ayarı
	if tier == 3 and not explicit_unlocked(puzzle_id):
		tier = 2
	match tier:
		1:
			return String(h.get("goal", ""))
		2:
			return String(h.get("orientation", ""))
		3:
			return String(h.get("explicit", ""))
		_:
			return String(h.get("goal", ""))
