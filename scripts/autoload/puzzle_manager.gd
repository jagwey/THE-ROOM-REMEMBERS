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
	SealBanner.show_banner("HATIRLANDI", "Oda bunu hatırlayacak." if puzzle_id in NO_LOCK_SOLVES else "Bir kilit daha açıldı.")


## Kapı/kilit açmayan çözümler: afiş olmayan bir kilitten söz etmesin.
const NO_LOCK_SOLVES: Array[StringName] = [&"passage_step_high", &"decay_vines", &"decay_weight_latch",
	&"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3", &"core_bloom_weight"]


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
## Canlı (live) ama henüz çözülmemiş plaka atlanır; tümü canlıysa son adaya düşülür.
func _active_unsolved_puzzle_for_room(room_id: StringName) -> StringName:
	var room := String(RoomManager.resolve_room_id(room_id))
	for legacy in LEGACY_ROOM_DONE.get(room, []):
		if is_solved(StringName(String(legacy))):
			return &""
	var live_fallback := &""
	for candidate in ROOM_PUZZLES.get(room, []):
		var id := StringName(String(candidate))
		if not is_solved(id):
			if not is_live(id):
				return id
			live_fallback = id
	## Son dalga bitti ama final görülmedi: odanın kalan tek adımı kristale son dokunuş.
	if live_fallback == &"" and room == "core" and is_solved(&"core_defense") and not GameState.has_story_flag(&"game_completed"):
		return &"core_last_touch"
	return live_fallback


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


const EARLY_HINT_STUCK_THRESHOLD := 3


func is_journal_hint_fully_unlocked() -> bool:
	return GameState.has_story_flag(&"memory_book_taken")


func puzzle_stuck_count(pid: StringName) -> int:
	if pid == &"":
		return 0
	var key := String(pid)
	var deaths: Variant = GameState.world_memory_state.get("hint_deaths")
	var fails: Variant = GameState.world_memory_state.get("hint_fails")
	var d := int((deaths as Dictionary).get(key, 0)) if deaths is Dictionary else 0
	var f := int((fails as Dictionary).get(key, 0)) if fails is Dictionary else 0
	return d + f


func is_emergency_hint_unlocked(pid: StringName) -> bool:
	return not is_journal_hint_fully_unlocked() and puzzle_stuck_count(pid) >= EARLY_HINT_STUCK_THRESHOLD


## Ölüm kapısı (§4.4): explicit kademe bu kadar oda-içi ölümle açılır (varsayılan 1).
## HINTS dışında tutulur ki her HINTS girdisi yalnız metin kademeleri içersin.
const HINT_DEATH_UNLOCK: Dictionary = {
	&"awakening_corpse_plate": 2,
	&"awakening_balcony_crossed": 2,
	&"passage_step_high": 2,
	&"decay_vines": 2,
	&"decay_weight_corpse": 2,
	&"decay_greenhouse": 2,
	&"decay_shilda_wall_broken": 2,
	&"library_witnesses": 2,
	&"core_threshold_crossed": 2,
	&"mirrors_labyrinth_crossed": 2,
	&"experiment_quarantine_done": 2,
	&"experiment_cell_a": 2,
	&"experiment_cells_seen": 2,
}


const HINTS: Dictionary = {
	&"awakening_corpse_plate": {
		"goal": "Kapı, plakanın üstünde bir ağırlık istiyor.",
		"orientation": "Kan dikenine iki kez dokunursan bedenin plakanın üstünde kalır.",
		"explicit": "Plakanın yanındaki kan dikenine iki kez dokun; bedenin kapıyı açık tutar."
	},
	&"awakening_balcony_crossed": {
		"goal": "Balkonun ortası çökmüş; kapı uçurumun öbür tarafında.",
		"orientation": "Zıplayarak yetişilmiyor. Boşluğu kapatacak bir köprü gerek.",
		"explicit": "Uçurumun başındaki kan dikenine iki kez dokun; bedenin köprü olur."
	},
	&"awakening_passage_rings": {
		"goal": "Halkalara belirli bir sırayla dokunmak gerekiyor.",
		"orientation": "Yarıktan gelen ses üç sayı fısıldıyor; durmuş saat de aynı ipucunu veriyor.",
		"explicit": "Halkalara sırayla 3, 1, 4 şeklinde dokun."
	},
	&"passage_step_high": {
		"goal": "Yüksek basamağa zıplayarak çıkılmıyor; çıkış onun ardında.",
		"orientation": "Basamağın önündeki kan dikeni bedenini yüksek bir basamağa çevirir.",
		"explicit": "Basamağın solundaki kan dikenine iki kez dokun; cesedinin üstünden zıpla."
	},
	&"awakening_vigil_trace": {
		"goal": "Nöbet odasında birden fazla gölge dolaşıyor.",
		"orientation": "Doğru yolu gösteren gölge yarı yolda kaybolmaz.",
		"explicit": "Sağdaki kapıya kadar yürüyen gölgeyi izle."
	},
	&"awakening_vigil": {
		"goal": "Sağdaki geçit mühürlü; odanın ucunda biri bekliyor.",
		"orientation": "Gölgeler dağıldı. Sağda duran silüetin yanına git.",
		"explicit": "Silüetle konuşmayı bitir; sağdaki geçit açılır."
	},
	&"decay_vines": {
		"goal": "Sarmaşık yolu kapatıyor; kılıç kesmiyor.",
		"orientation": "Kırmızı çiçek yakar. Çiçek taşıyan bir beden sarmaşığı kül eder.",
		"explicit": "Çiçeği al, kırık camda öl; çiçekli ceset sarmaşığı yakar."
	},
	&"decay_weight_latch": {
		"goal": "Sürgülü kapı kapalı.",
		"orientation": "Yerdeki plaka ağırlıkla iner; mekanizma sürgüyü tutar.",
		"explicit": "Taşı plakaya it; ağırlık durdukça kapı açık kalır."
	},
	&"decay_weight_corpse": {
		"goal": "Kapı iki ayrı ağırlık istiyor.",
		"orientation": "Taş sürgüyü tutar. Dikenli plaka ise bir beden ister.",
		"explicit": "Taşı plakaya it; kan dikenine iki kez dokunup bedenini öteki plakada bırak."
	},
	&"decay_greenhouse": {
		"goal": "Sera mührü tek bir saksıya bağlı.",
		"orientation": "Camdaki not belirli bir saksıyı işaret ediyor; dikeni orada.",
		"explicit": "Silüetin diz çöktüğü orta saksıda öl; bedenin mührü açar."
	},
	&"decay_shilda_wall_broken": {
		"goal": "Çatlak duvar kılıçla yıkılmıyor; arada kırmızı bulut var.",
		"orientation": "Bulutu cesedinle aş. Gözler kızardığında kenara çekil.",
		"explicit": "Duvar iki çarpmada yıkılır; üç kez öldüysen tek çarpma yeter."
	},
	&"decay_garden_trust": {
		"goal": "Arşiv kapısı kapalı; bahçede seni bekleyen biri var.",
		"orientation": "Shilda kırmızı çiçeği tanıyor. Yanına gidip konuş.",
		"explicit": "Shilda ile konuş; sohbet bitince sağ kapı açılır."
	},
	&"library_hall_shelves": {
		"goal": "Raflardaki üç kitap doğru sırayla çekilmeli.",
		"orientation": "Arşivci rafların sırasını söylüyor. Kitapları o sırayla çek.",
		"explicit": "Önce saat, sonra çiçek, en son mühür kitabını çek."
	},
	&"library_catalog": {
		"goal": "Tanık Odası'na açılan sağ kapı hâlâ mühürlü.",
		"orientation": "Raflar doğru sırayla çekilince sağdaki geçit açılır.",
		"explicit": "Saat, çiçek ve mühür raflarını sırayla çek; sağ kapı açılır."
	},
	&"library_witnesses": {
		"goal": "Üç tanığı dinle; mühür üç haneli bir kod istiyor.",
		"orientation": "Her tanık bir rakam verir; sıralama saat, çiçek, mühür.",
		"explicit": "Üç tanığı dinle, mühre 2-5-1 gir."
	},
	&"library_clockroom": {
		"goal": "Kadran üç saatin durduğu rakamları bekliyor.",
		"orientation": "En eski yıldan başla; cep saati en sona gelir.",
		"explicit": "1927'de üç, 1995'te dokuz, cep saati altı: 3-9-6."
	},
	&"library_page_order": {
		"goal": "Dağınık sayfaları olayların akışına göre diz.",
		"orientation": "Kayıtları oku; her adım bir öncekinin sonucu.",
		"explicit": "Önce deney, sonra kapı, en son mühür; kayıtları bu sırayla diz."
	},
	&"mirrors_reverse_crossed": {
		"goal": "Aynalı zeminde sağ ile sol ters çalışıyor.",
		"orientation": "Zemindeki kırmızı şeritlere basma; ters yönlerle atlayarak geç.",
		"explicit": "Yönler ters; kırmızı şeritlerden atla, kalkanlı gölgeye vurma."
	},
	&"mirrors_reverse": {
		"goal": "Aynalı salonun sağındaki galeri kapısı kilitli.",
		"orientation": "Ters yönlerle kırmızı şeritleri aş, sağ uca kadar yürü.",
		"explicit": "Ters yönlerle sağ uca ulaş; galeri kapısı açılır."
	},
	&"mirrors_gallery_plate_2": {
		"goal": "Ortadaki mor mühür yolu ve taşı kesiyor.",
		"orientation": "Ruh Kesimi mührü kırar, galerinin öbür yarısını açar.",
		"explicit": "Ortadaki mor mührü Ruh Kesimi ile kes."
	},
	&"mirrors_gallery_plate_3": {
		"goal": "Galerinin sağ ucundaki son plaka boş duruyor.",
		"orientation": "Mühür kırılınca taşı sağdaki son plakaya kadar itebilirsin.",
		"explicit": "Taşı kırılan mühürden geçirip sağdaki son plakaya it."
	},
	&"mirrors_gallery": {
		"goal": "Galerinin sonundaki kapı henüz açılmadı.",
		"orientation": "Ortadaki mühür kesilip taş sağdaki plakaya yerleşmeli.",
		"explicit": "Mührü kes, taşı sağdaki plakaya it ve sürgüden geç."
	},
	&"mirrors_1927_walk": {
		"goal": "Kayıt kendiliğinden akıyor; öndeki silüet yol gösteriyor.",
		"orientation": "Silüet yürüyor; durduğu her noktada yanında bekle.",
		"explicit": "Silüetin peşinden sağ uca yürü, sonra yankıya dokun."
	},
	&"mirrors_1927": {
		"goal": "Kayıt bitti ama sağdaki eşik kapısı hâlâ kapalı.",
		"orientation": "Silüet durduğunda sağdaki kırık cam yankısına dokun.",
		"explicit": "Sağdaki cam yankısına dokunup gecenin tanıklığını dinle."
	},
	&"mirrors_unbroken_mimic": {
		"goal": "Kırılmayan ayna kapalı; yankı plakası ağırlık bekliyor.",
		"orientation": "Yankı Sunağı'na dokun; yankın yürüdüğün yolu tekrarlar.",
		"explicit": "Sunağa dokun, yankı plakasına yürü; yankın basınca ayna açılır."
	},
	&"mirrors_unbroken": {
		"goal": "Kırılmayan ayna açıldı ama sağdaki geçit hâlâ kilitli.",
		"orientation": "Yankın plakayı tuttu. Sağdaki aynanın önünde yüzleşme bekliyor.",
		"explicit": "Sağdaki aynada Shilda ile yüzleş; labirent kapısı açılır."
	},
	&"core_threshold_crossed": {
		"goal": "Kırmızı bulut canlıyı yakıyor; geçit bulutun ötesinde.",
		"orientation": "Ölü beden laneti emer. Bulutun kenarındaki kan dikeni yol açar.",
		"explicit": "Bulutun kenarındaki kan dikeninde öl; bedenin sisin ortasını açar, geç."
	},
	&"core_threshold": {
		"goal": "Mühür Odası'na açılan sağ kapı hâlâ kilitli.",
		"orientation": "Bulutu aşıp sağ uca ulaşmadan kapı açılmaz.",
		"explicit": "Cesedinle bulutu aş ve sağ uca yürü; kapı açılır."
	},
	&"core_seal_bond_1": {
		"goal": "Mührü tutan üç bağ var; hepsi kesilmeyi bekliyor.",
		"orientation": "Bağlar sırayla çözülür; biri kopmadan diğeri gevşemez.",
		"explicit": "Ruh Kesimi ile en soldaki bağı kes."
	},
	&"core_seal_bond_2": {
		"goal": "İlk bağ koptu, ikincisi hâlâ tutuyor.",
		"orientation": "İkinci bağ ancak birincisi kopunca gevşer.",
		"explicit": "Ruh Kesimi ile ortadaki bağı kes."
	},
	&"core_seal_bond_3": {
		"goal": "İki bağ koptu, sonuncusu hâlâ tutuyor.",
		"orientation": "Son bağ ikincisi kopunca gevşer.",
		"explicit": "Ruh Kesimi ile en sağdaki bağı kes."
	},
	&"core_seal": {
		"goal": "Üç bağ da koptu ama Mühür Odası çıkışı hâlâ kilitli.",
		"orientation": "Bağlar düştü. Ortadaki mühür kaydı son dokunuşu bekliyor.",
		"explicit": "Ortadaki mühür kaydına dokun; çıkış kapısı açılır."
	},
	&"core_defense": {
		"goal": "Çekirdek kristali son gölge dalgasını çekiyor.",
		"orientation": "Gölgeler iki uçtan kristale yürür. Kristalin başında dur, onları kes.",
		"explicit": "Kristale dokun, gelen dört gölgeyi kes; kristal üç darbe dayanır."
	},
	&"core_last_touch": {
		"goal": "Ruhlar arındı ve kristal hazır. Mühür hâlâ kapalı.",
		"orientation": "Işığı yükselen kristal son bir dokunuş bekliyor.",
		"explicit": "Kristale son kez dokun; mühür kırılır."
	},
	&"core_bloom_order": {
		"goal": "Perdeyi aşınca bahçenin ortasındaki kırmızı çiçeğe yürü.",
		"orientation": "Shilda çiçeğin başında bekliyor; onunla konuş.",
		"explicit": "Kırmızı çiçekte Shilda ile konuşup kararını ver; çekirdek kapısı açılır."
	},
	&"core_bloom_weight": {
		"goal": "Kırmızı perde yolu kesiyor.",
		"orientation": "Perde yürüyerek aşılmıyor; Gölge Atılması gerek.",
		"explicit": "Perdeye doğru koş ve Gölge Atılması ile içinden geç."
	},
	&"core_vault_order": {
		"goal": "Hafıza kasası karanlık. Üç tarih kristali doğru sıra bekliyor.",
		"orientation": "Topladığın yılları hatırla; sütunlar kronolojik sıra ister.",
		"explicit": "1927, sonra 1995, sonra Son. Kasa ancak bu sırayla açılır."
	},
	&"soul_seal_forbidden": {
		"goal": "Yasak kanatta iki mor mühür yolu kesiyor.",
		"orientation": "Havadaki kesik sana Ruh Kesimi'ni verir. Mühürler onunla kırılır.",
		"explicit": "Ruh Kesimi ile önce yakındaki mührü kes."
	},
	&"soul_seal_forbidden_2": {
		"goal": "İlk mühür kırıldı, ikincisi hâlâ yolu kapatıyor.",
		"orientation": "İkinci mühür, ilki kesilmeden açılmaz.",
		"explicit": "Ruh Kesimi ile ikinci mührü de kes."
	},
	&"mirrors_labyrinth_crossed": {
		"goal": "Uçurumun karşısındaki yol tavandaki aynada görünüyor.",
		"orientation": "Mavi yansıma sağlam taş, soluk kırmızı olanı sahte.",
		"explicit": "Mavi taşlardan yürü; son boşlukta kan dikeninde öl, bedenin köprü olur."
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
		"goal": "Yetki mührünün üç hanesi önceki kayıtlara dağıtılmış.",
		"orientation": "Hücre A, Hücre B ve Kabul Kaydı sırayla birer hane verir.",
		"explicit": "Kod 418: Hücre A dört, Hücre B bir, Kabul sekiz; mühre gir."
	},
	&"experiment_circuit": {
		"goal": "Kapıyı açmak için plaka basılıyken sağdaki kol çekilmeli.",
		"orientation": "Sunağa dokun, plakaya yürü ve kayıt bitene dek orada bekle.",
		"explicit": "Plakada sekiz saniye bekle, sonra sağdaki Yankı Kolu'na koş."
	},
	&"experiment_quarantine_done": {
		"goal": "Kırmızı sis yolu kapatıyor. Kayıt sisin ötesindeki yüksek rafta.",
		"orientation": "Sise canlı girersen lanet seni ele geçirir; bulutun başındaki kan dikeninde bırakacağın ceset sisi emer.",
		"explicit": "Bulutun başındaki kan dikenine iki kez dokun; cesedin sisi emer, yanından geçip rafa zıpla."
	},
	&"awakening_s_room": {
		"goal": "Rafta S.'nin defteri duruyor.",
		"orientation": "Duvardaki izler rafa çıkıyor; defteri incele.",
		"explicit": "Raftaki S.'nin defterini baştan sona oku."
	},
	&"experiment_cell_a": {
		"goal": "Hücre kapısı kilitli; içeride bir dosya var.",
		"orientation": "Kapının önündeki plaka ancak bir beden ağırlığıyla iner.",
		"explicit": "Kan dikenine iki kez dokun; bedenin plakada kalınca hücre kapısı açılır."
	},
	&"experiment_cells_seen": {
		"goal": "İçerideki dosyayı okumadan sağ kapı açılmaz.",
		"orientation": "Hücre kapısını plakadaki bedenle açıp dosyayı oku.",
		"explicit": "Hücreyi açıp Denek 14 dosyasını oku; sağ kapı açılır."
	}
}


## Oda -> sırayla bakılacak çözülmemiş bulmaca. Günlük ipucu bunu kullanır.
const ROOM_PUZZLES: Dictionary = {
	"awakening": [&"awakening_corpse_plate"],
	"awakening_balcony": [&"awakening_balcony_crossed"],
	"awakening_passage": [&"awakening_passage_rings", &"passage_step_high"],
	"awakening_vigil": [&"awakening_vigil_trace", &"awakening_vigil"],
	"decay_vines": [&"decay_vines"],
	"decay_weight": [&"decay_weight_latch", &"decay_weight_corpse"],
	"decay_greenhouse": [&"decay_greenhouse"],
	"decay_shilda_wall": [&"decay_shilda_wall_broken"],
	"decay_garden": [&"decay_garden_trust"],
	"library_hall": [&"library_hall_shelves", &"library_catalog"],
	"library_witness": [&"library_witnesses"],
	"library_clockroom": [&"library_clockroom"],
	"library_page": [&"library_page_order"],
	"library_forbidden_wing": [&"soul_seal_forbidden", &"soul_seal_forbidden_2"],
	"experiment_cells": [&"experiment_cell_a", &"experiment_cells_seen"],
	"experiment_authority": [&"experiment_authority"],
	"experiment_intake": [&"experiment_intake"],
	"experiment_circuit": [&"experiment_circuit"],
	"experiment_quarantine": [&"experiment_quarantine_done"],
	"mirrors_reverse": [&"mirrors_reverse_crossed", &"mirrors_reverse"],
	"mirrors_gallery": [&"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3", &"mirrors_gallery"],
	"mirrors_unbroken": [&"mirrors_unbroken_mimic", &"mirrors_unbroken"],
	"mirrors_labyrinth": [&"mirrors_labyrinth_crossed"],
	"mirrors_shrine": [&"mirrors_shrine_trial"],
	"mirrors_1927": [&"mirrors_1927_walk", &"mirrors_1927"],
	"core_bloom_garden": [&"core_bloom_weight", &"core_bloom_order"],
	"core_memory_vault": [&"core_vault_order"],
	"core_threshold": [&"core_threshold_crossed", &"core_threshold"],
	"core_seal_chamber": [&"core_seal_bond_1", &"core_seal_bond_2", &"core_seal_bond_3", &"core_seal"],
	"awakening_s_room": [&"awakening_s_room"],
	"core": [&"core_defense"],
}


## Eski kayıt: bu id çözülmüşse oda zaten geçilmiş sayılır, yeni bulmaca ipucu gösterilmez.
const LEGACY_ROOM_DONE: Dictionary = {
	"decay_vines": [&"decay_vine_shortcut"],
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
	var room := String(RoomManager.resolve_room_id(room_id))
	var list: Array = ROOM_PUZZLES.get(room, [])
	for legacy in LEGACY_ROOM_DONE.get(room, []):
		if is_solved(StringName(String(legacy))):
			return ""
	var live_fallback := &""
	for candidate in list:
		var id := StringName(String(candidate))
		if is_solved(id) or not HINTS.has(id):
			continue
		if not is_live(id):
			if explicit_unlocked(id):
				return get_current_hint(id, 3)
			return String(get_hints(id).get("orientation", ""))
		live_fallback = id
	if live_fallback != &"":
		if explicit_unlocked(live_fallback):
			return get_current_hint(live_fallback, 3)
		return String(get_hints(live_fallback).get("orientation", ""))
	return ""


func get_hints(puzzle_id: StringName) -> Dictionary:
	if puzzle_id == &"core_last_touch" and is_inside_tree() and is_solved(&"core_defense"):
		var crystal := get_tree().get_first_node_in_group("core_crystal")
		if crystal != null and crystal.has_method("is_ready_for_final") and not crystal.is_ready_for_final():
			var hint := "Ruhlar kristale akıyor. Akış bitene kadar bekle."
			return {"goal": hint, "orientation": hint, "explicit": hint}
	return HINTS.get(puzzle_id, {
		"goal": "Odadaki izleri ve düzenekleri incele.",
		"orientation": "Çevredeki yankılar ve nesneler yön gösterir.",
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
