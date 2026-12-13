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
		&"awakening_crypt_pages":
			GameState.learn_seal_digit("2")
		&"awakening_crypt_bed":
			GameState.learn_seal_digit("5")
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
	for key in _live:
		if _live[key] == room:
			_increment_hint_counter("hint_deaths", key)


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
	&"decay_garden_bloom": 2,
	&"decay_cistern": 2,
	&"decay_catacomb_seal": 2,
	&"awakening_corpse_plate": 2,
	&"awakening_balcony_crossed": 2,
	&"awakening_crypt_bed": 2,
	&"awakening_seal_weight": 2,
	&"awakening_seal_second": 2,
	&"decay_vines": 2,
	&"decay_weight_corpse": 2,
	&"decay_greenhouse_pot": 2,
	&"decay_greenhouse": 2,
	&"decay_shilda_wall_broken": 2,
	&"library_witnesses": 2,
	&"mirrors_dual_echo": 2,
	&"mirrors_dual_weight": 2,
	&"core_threshold_crossed": 2,
	&"mirrors_labyrinth_crossed": 2,
	&"experiment_quarantine_done": 2,
	&"awakening_bellroom_corpse": 2,
	&"decay_rootworks_corpse": 2,
	&"library_archive_vault_corpse": 2,
	&"experiment_twin_lab_corpse": 2,
	&"core_last_record_corpse": 2,
	&"awakening_s_room_corpse": 2,
	&"trial_awakening_bellroom": 2,
	&"experiment_cell_a": 2,
	&"experiment_cell_b": 2,
	&"experiment_cell_c": 2,
	&"experiment_cells_seen": 2,
}


const HINTS: Dictionary = {
	&"decay_garden_bloom": {
		"goal": "Çiçeklerin açılış sırası kapıyı açıyor.",
		"orientation": "Yaprakları bedenin ışığında say; sıra seradaki camda yazıyordu.",
		"explicit": "Çiçeği al, dikende öl; yaprakları oku, taçları sırayla aç."
	},
	&"decay_cistern": {
		"goal": "Üç ıslak sayfa sarnıcın farklı yerlerinde.",
		"orientation": "Vanalarla su seviyesini değiştir; tahliyeyi bedenle açık tut.",
		"explicit": "Sayfalar dipte, sağ rafta, sol rafta. Dibe inmek için suyu boşalt."
	},
	&"decay_catacomb_seal": {
		"goal": "Karanlıkta çiçekli ceset ışık verir.",
		"orientation": "Üç kristal, üç çiçekli ceset; her biri bir sembolün yanında kalmalı.",
		"explicit": "Çiçekle her kristalde öl: sol, orta, köprü. 5-8-6'yı mühre gir."
	},
	&"awakening_weight": {
		"goal": "Kapı açık kalsın diye bir ağırlık lazım.",
		"orientation": "Taşı itebilirsin. Plakanın üstüne bırakırsan bir ağırlık tamamlanır.",
		"explicit": "Taşı sağdaki plakaya it. Kapı ikinci bir ağırlık da istiyor."
	},
	&"awakening_corpse_plate": {
		"goal": "Kapı iki ağırlık istiyor: biri taş, biri beden.",
		"orientation": "Kırmızı kristal bedeni plakada bırakır. Taş da öbür plakada durur.",
		"explicit": "Taşı sağdaki plakaya it, kristale iki kez dokun."
	},
	&"awakening_balcony_crossed": {
		"goal": "Kapı boşluğun karşı tarafında.",
		"orientation": "Sütunlar fazla yüksek; basamak olacak bir şey lazım.",
		"explicit": "Kristale iki kez dokun, bedenin basamak olsun; sütunlardan geç."
	},
	&"awakening_crypt_pages": {
		"goal": "Defter sayfaları karışık duruyor.",
		"orientation": "Her sayfanın üstünde bir tarih yazıyor.",
		"explicit": "Sayfalara en eski tarihten en yeniye doğru sırayla dokun."
	},
	&"awakening_crypt_bed": {
		"goal": "Yatak boş; üstüne bir beden gerek.",
		"orientation": "Kırmızı kristal bedeni yatağın üstünde bırakır.",
		"explicit": "Kristale iki kez dokun; bedenin yatağa uzanınca anı açılır."
	},
	&"awakening_passage_rings": {
		"goal": "Halkalar belli bir sırayla dokunulmayı bekliyor.",
		"orientation": "Yarıktaki ses üç sayı fısıldıyor; saat de aynı anda durmuş.",
		"explicit": "Halkalara 3, 1, 4 sırasıyla dokun."
	},
	&"awakening_seal_weight": {
		"goal": "Kapı bir beden ağırlığı istiyor.",
		"orientation": "Kırmızı kristal bedeni ilk plakada bırakır.",
		"explicit": "İlk kristale iki kez dokun, beden plakada kalsın."
	},
	&"awakening_seal_second": {
		"goal": "İkinci plaka da boş kalmamalı.",
		"orientation": "Her plaka ayrı bir beden ister. Bir beden iki plakaya yetmez.",
		"explicit": "İkinci kristale iki kez dokun, bedenin ikinci plakada kalsın."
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
		"orientation": "Siluet bir saksının başında diz çöker. Yanlış saksı mührü açmaz.",
		"explicit": "Siluetin diz çöktüğü orta saksının dikenine iki kez dokun."
	},
	&"decay_greenhouse": {
		"goal": "Sera mührü tek bir saksıya bağlı.",
		"orientation": "Siluet bir saksının başında diz çöker; camdaki yazı nedenini söyler.",
		"explicit": "Siluetin diz çöktüğü orta saksıda öl; bedenin mührü açar."
	},
	&"decay_shilda_wall_broken": {
		"goal": "Çatlak duvar kılıçla yıkılmaz. Bulutu cesedinle geç.",
		"orientation": "Cesedini buluta bırak, geç. Gözler kızarınca kenara çekil.",
		"explicit": "İki çarpma duvarı yıkar. Üç kez öldüysen tek çarpma yeter."
	},
	&"decay_archive_key": {
		"goal": "Arşiv kapısı mühürlü; kilitte çiçek motifi var.",
		"orientation": "Bahçedeki çiçeğin ışığına bak; çiçek anısı kilidi açar.",
		"explicit": "Bahçede çiçeği aç, siluetle konuş; anı günlüğe işlenir."
	},
	&"library_hall_shelves": {
		"goal": "Raflardaki üç kitap sırayla çekilmeli.",
		"orientation": "Kayıt A sırayı söylüyor. Kitapları o sırayla çek.",
		"explicit": "Önce saat, sonra çiçek, en son mühür kitabını çek."
	},
	&"library_witnesses": {
		"goal": "Üç tanık aynı anda mührün yanında olmalı.",
		"orientation": "Beden bir plakada, yankı öbüründe, sen mühürde dur.",
		"explicit": "Dikende öl, sunağı aç, plakaya bas, mühre koş: saat, çiçek, mühür."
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
	&"mirrors_dual_echo": {
		"goal": "Yankı aynadaki gibi ters gider: sen sağa gidersen o sola gider.",
		"orientation": "Plaka ve kol solda; yankın ulaşsın diye sen sağa yürü.",
		"explicit": "Dikende öl, sunakta kaydet, sağa yürü; yankı plakayı ve kolu tutar."
	},
	&"mirrors_dual_weight": {
		"goal": "Dikenli plakaya sürekli bir beden basmalı.",
		"orientation": "Dikene değ, bedenin plakanın üstünde kalsın.",
		"explicit": "Dikene iki kez dokun; beden plakayı tutarken kapı açık kalır."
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
		"goal": "Yansıma bir yol izliyor; yankın da aynı yolu izlemeli.",
		"orientation": "Yansımanın yürüyüşünü izle; yankın aynı noktalardan geçmeli.",
		"explicit": "Sunakta kaydet; yankı alçak, yüksek, alçak noktadan sırayla geçsin."
	},
	&"core_entry_echo": {
		"goal": "Kristale giden yolu bir kapı kesiyor.",
		"orientation": "Sunak yankını kaydeder; kapı bir plakanın ağırlığına bağlı.",
		"explicit": "Sunağa dokun, plakaya yürü, yankın plakadayken kapıdan geç."
	},
	&"core_ascent": {
		"goal": "Son merdiven iki yetenek ve bir yankı istiyor.",
		"orientation": "Mührü Ruh Kesimi'yle, perdeyi Gölge Atılması'yla geç.",
		"explicit": "Mührü kes, perdeden atıl; yankın plakada, sen kapıda."
	},
	&"core_threshold_crossed": {
		"goal": "Kırmızı bulut canlıyı yer; geçit bulutun ötesinde.",
		"orientation": "Ölü beden laneti emer. Buluttaki kırmızı kristallerle iki beden bırak.",
		"explicit": "Soldaki kristalde öl, sonraki kristalde de aynısını yap ve geç."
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
		"goal": "Çekirdek kristali dalga dalga gölge çağırıyor.",
		"orientation": "Gölgeler iki uçtan kristale yürür. Kristalin başında dur, onları kes.",
		"explicit": "Kristale dokun, üç dalgayı kes. Kristal beş darbe taşır."
	},
	&"core_bloom_order": {
		"goal": "Üç taş uyanmadan çiçek konuşmaz.",
		"orientation": "Taçlardaki noktaları say; taşların sırası o sayılarda saklı.",
		"explicit": "Perdeyi Gölge Atılması ile aş; sıra dört, bir, iki."
	},
	&"core_bloom_weight": {
		"goal": "Taşlar uyanmadan önce kırmızı perde aşılmalı.",
		"orientation": "Perde yürüyerek geçilmez; Gölge Atılması gerekir.",
		"explicit": "Kırmızı perdeden Gölge Atılması ile geç, sonra taçlara dokun."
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
	&"library_reading_cabin": {
		"goal": "Hücrenin kabini mor mührün ardında kapalı.",
		"orientation": "Mor mührü kes, kabine gir.",
		"explicit": "Ruh Kesimi ile kabin mührünü kes."
	},
	&"library_reading_cell": {
		"goal": "Kabin açıldı, duvardaki çentikler seni bekliyor.",
		"orientation": "Çentikler günü gününe sayılmış.",
		"explicit": "Kabinin içindeki çentik duvarını oku."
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
		"goal": "Terazinin iki kefesi de dolmalı.",
		"orientation": "Önce ruh mührünü kes; sonra iki taşı iki kefeye it.",
		"explicit": "Mührü Ruh Kesimi'yle aç; sol ve sağ taşı iki kefeye it."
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
	&"experiment_conduit": {
		"goal": "Üç damar kesilmeden enerji akmıyor.",
		"orientation": "Kayıttaki sırayı oku; damarlar o sırayla kesilir.",
		"explicit": "Önce ortadaki, sonra soldaki, en son sağdaki damarı kes."
	},
	&"awakening_bellroom_corpse": {
		"goal": "Üç plaka aynı anda tutulmalı; ilki beden ister.",
		"orientation": "Dikene dokun, bedenin plakada kalsın.",
		"explicit": "Dikende öl; bedenin ilk plakayı tutsun."
	},
	&"awakening_bellroom_echo": {
		"goal": "Yankı ikinci plakayı tutmalı.",
		"orientation": "Sunağa dokun, plakaya yürü ve orada bekle.",
		"explicit": "Sunakta kaydet, orta plakada sekiz saniye dur; yankı orada kalır."
	},
	&"awakening_bellroom_stand": {
		"goal": "Üçüncü plakaya sen bas.",
		"orientation": "Yankı yürürken öteki plakada dur.",
		"explicit": "Yankıyı başlat, sonra sağdaki plakada dur; üçü birlikte kapıyı açar."
	},
	&"awakening_bellroom": {
		"goal": "Çanlar defterdeki sırayla çalar.",
		"orientation": "Bir sayfa ilk ve son çanı, öteki ortadakini söyler.",
		"explicit": "Gün çanı, sonra Yas çanı, en son Gece çanı."
	},
	&"decay_rootworks_corpse": {
		"goal": "Üç ağırlık gerekir; ilki beden.",
		"orientation": "Dikene dokun; bedenin soldaki plakada kalsın.",
		"explicit": "Dikende öl; bedenin ilk plakayı tutsun."
	},
	&"decay_rootworks_stone": {
		"goal": "İkinci ağırlık taş.",
		"orientation": "Taşı plakaya doğru it; yürüyerek ya da dokunarak olur.",
		"explicit": "Taşı sağdaki plakaya it; orada kalsın."
	},
	&"decay_rootworks_water": {
		"goal": "Üçüncü ağırlığı yukarıdaki levha verir.",
		"orientation": "Salın vanası suyu yükseltir; ikinci seviyede yan çıkıntıya atla.",
		"explicit": "Vanaya dokun; sal yükselince sağ çıkıntıdaki levhaya çıkıp dur."
	},
	&"decay_rootworks": {
		"goal": "Defter üç adımın sırasını söyler.",
		"orientation": "Defteri oku; bir bitkinin büyüme adımları sırayı verir.",
		"explicit": "Su, Kök, Çiçek sırasıyla dokun."
	},
	&"library_archive_vault_corpse": {
		"goal": "Kasa üç şey ister; ilki beden.",
		"orientation": "Dikene dokun; bedenin soldaki plakada kalsın.",
		"explicit": "Dikende öl; bedenin ilk plakayı tutsun."
	},
	&"library_archive_vault_echo": {
		"goal": "İkinci ağırlık yankıdan gelir.",
		"orientation": "Sunağa dokun, plakaya yürü ve orada bekle.",
		"explicit": "Sunakta kaydet, sağ plakada sekiz saniye dur; yankı orada kalır."
	},
	&"library_archive_vault_dials": {
		"goal": "Kadranlar ay numarası ister.",
		"orientation": "Defterin sayfaları Mühür, Kayıt ve Son için birer ay söyler.",
		"explicit": "Mühür 4, Kayıt 11, Son 7."
	},
	&"library_archive_vault": {
		"goal": "Raflar tarih sırasıyla açılır.",
		"orientation": "Kadranlardaki ayları hatırla; her ay bir rafa karşılık gelir.",
		"explicit": "Mühür Rafı, Son Raf, Kayıt Rafı."
	},
	&"experiment_twin_lab_corpse": {
		"goal": "Tartı iki ağırlık ister; ilki beden.",
		"orientation": "Dikene dokun; bedenin soldaki kefede kalsın.",
		"explicit": "Dikende öl; bedenin ilk kefeyi tutsun."
	},
	&"experiment_twin_lab_echo": {
		"goal": "İkinci ağırlık yankıdan gelir.",
		"orientation": "Sunağa dokun, kefeye yürü ve orada bekle.",
		"explicit": "Sunakta kaydet, sağ kefede sekiz saniye dur; yankı orada kalır."
	},
	&"experiment_twin_lab_seal": {
		"goal": "Mühür yalnız bir kesimle çözülür.",
		"orientation": "Tartı açıkken mührü Ruh Kesimi'yle kır.",
		"explicit": "Beden ve yankı kefedeyken mührün önünde Ruh Kesimi'ni kullan."
	},
	&"experiment_twin_lab": {
		"goal": "İşlem föydeki sırayla ilerler.",
		"orientation": "Föydeki işlem adımlarını oku; masalar o sırayı bekler.",
		"explicit": "Tartı, Kesim Masası, Dosya Masası."
	},
	&"mirrors_inverse_hall_mimic": {
		"goal": "Yansımanın yolu yankıyla yürünür.",
		"orientation": "Sunağa dokun; yankın yansımanın geçtiği noktalardan geçsin.",
		"explicit": "Sunakta kaydet; ters yönde sağa yürü, orta platforma çık ve in."
	},
	&"mirrors_inverse_hall_cross": {
		"goal": "Salonun sonunda bir taş plaka var.",
		"orientation": "Salonun en sağına yürü; plaka ayak bekler.",
		"explicit": "Salonun en sağındaki taş plakaya bas."
	},
	&"mirrors_inverse_hall": {
		"goal": "Aynalar notlardaki sırayla yanar.",
		"orientation": "Notlardaki aynaları oku; yanma sırası orada yazılı.",
		"explicit": "Önce Ana Ayna, sonra Yansıma, en son Gölge Aynası."
	},
	&"core_last_record_corpse": {
		"goal": "Kasa dört şey ister; ilki beden.",
		"orientation": "Dikene dokun; bedenin soldaki plakada kalsın.",
		"explicit": "Dikende öl; bedenin ilk plakayı tutsun."
	},
	&"core_last_record_echo": {
		"goal": "İkinci ağırlık yankıdan gelir.",
		"orientation": "Sunağa dokun, plakaya yürü ve orada bekle.",
		"explicit": "Sunakta kaydı başlat, sağdaki plakada sekiz saniye dur."
	},
	&"core_last_record_seal": {
		"goal": "Mühür yalnız bir kesimle çözülür.",
		"orientation": "Beden ve yankı plakadayken mührü Ruh Kesimi'yle kır.",
		"explicit": "Mührün önünde Ruh Kesimi'ni kullan."
	},
	&"core_last_record_cross": {
		"goal": "Kırmızı çizginin ötesinde bir plaka var.",
		"orientation": "Gölge Atılması çizgiden geçer; Ayna Tapınağı'nda öğrenilir.",
		"explicit": "Çizgiye Gölge Atılması ile dal ve ötedeki plakaya bas."
	},
	&"core_last_record": {
		"goal": "Sayfalar kayıtların sırasıyla çevrilir.",
		"orientation": "Sayfa başlıklarını oku; kayıtlar yaşandıkları sırayla dizilir.",
		"explicit": "Gözlem Sayfası, Kayıt Sayfası, Veda Sayfası."
	},
	&"memory_uyanis": {
		"goal": "Nöbet odasında kırık bir anı parçalanmış.",
		"orientation": "Parçaları oku; tarihler ve neden-sonuç sırayı verir.",
		"explicit": "Önce kayıt defteri, sonra anahtar akşamı, sonra ertesi sabah."
	},
	&"memory_decay": {
		"goal": "Sarmaşığın yanında kırık bir anı dağınık duruyor.",
		"orientation": "Parçaları oku; tarihler ve neden-sonuç sırayı verir.",
		"explicit": "Mart, Nisan, Mayıs 1923 sırasıyla dokun."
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
	&"awakening_s_room_corpse": {
		"goal": "Raf dört şey ister; ilki beden.",
		"orientation": "Dikene dokun; bedenin soldaki plakada kalsın.",
		"explicit": "Dikende öl; bedenin ilk plakayı tutsun."
	},
	&"awakening_s_room_echo": {
		"goal": "İkinci ağırlık yankıdan gelir.",
		"orientation": "Sunağa dokun, plakaya yürü ve orada bekle.",
		"explicit": "Sunakta kaydı başlat, plakada sekiz saniye dur."
	},
	&"awakening_s_room_seal": {
		"goal": "Mühür yalnız bir kesimle çözülür.",
		"orientation": "Beden ve yankı plakadayken mührü Ruh Kesimi'yle kır.",
		"explicit": "Mührün önünde Ruh Kesimi'ni kullan."
	},
	&"awakening_s_room_cross": {
		"goal": "Kırmızı çizginin ötesinde bir plaka var.",
		"orientation": "Gölge Atılması çizgiden geçer; Ayna Tapınağı'nda öğrenilir.",
		"explicit": "Çizgiye Gölge Atılması ile dal, ötedeki plakada dur."
	},
	&"awakening_s_room": {
		"goal": "Beş sayfa yıl sırasıyla çevrilir.",
		"orientation": "Duvardaki başlıkların yanında yıllar yazılı; onlara bak.",
		"explicit": "İlk Gün, Sera, Yasak Raf, Yanlış Sayı, Geç Yansıma."
	},
	&"trial_awakening_bellroom": {
		"goal": "Çanlar ters çalıyor; çan plakasında bir beden kalmalı.",
		"orientation": "Dikende ölüp bedenini plakada bırak; çanlar bu kez ters çalar.",
		"explicit": "Dikende öl, sunağı aç; sonra Gece, Gün, Yas çanlarına bas."
	},
	&"trial_decay_rootworks": {
		"goal": "Taş plakada kalmalı; köklerin sırası bu kez değişti.",
		"orientation": "Önce taşı plakaya it; sunaktaki kayıt yeni sırayı söyler.",
		"explicit": "Taşı plakaya oturt, sunağa dokun, Kök, Su, Çiçek sırasıyla bas."
	},
	&"trial_library_archive_vault": {
		"goal": "Önce Mühür kadranı kayıtta yazan aya çevrilir; sonra raflar.",
		"orientation": "Sunaktaki kaydı oku; kadranın ayı ve rafların sırası orada.",
		"explicit": "Kadranı 3'e çevir, sunağı aç; Kayıt, Mühür, Kayıt, Son raflarına bas."
	},
	&"trial_experiment_twin_lab": {
		"goal": "Terazi hataları sayıyor; her yanlış dokunuş süreden yiyor.",
		"orientation": "Sunaktaki föyü oku; acele edersen süre erir.",
		"explicit": "Sunağa dokun, sonra Kesim, Tartı, Dosya masalarına sırayla dokun."
	},
	&"trial_mirrors_inverse_hall": {
		"goal": "İkinci adımdan sonra ayna seni sunağa geri çağırıyor.",
		"orientation": "Sunağa dönüş sıranın ortasında; aynaların adı notlarda.",
		"explicit": "Gölge ve Yansıma'ya bas, sunağa dönüp dokun; en son Ana Ayna."
	},
	&"trial_core_last_record": {
		"goal": "Veda sayfasından önce mühür bir kez daha kesilmeli.",
		"orientation": "Sayfaları kayıttaki sırayla çevir; Veda'dan önce mührü kes.",
		"explicit": "Üç sayfadan sonra mühürde Ruh Kesimi yap, sonra Veda sayfasına dokun."
	},
	&"experiment_observation": {
		"goal": "Camın ardındaki yankı yürümeden not okunmaz.",
		"orientation": "Projektör iki anahtar ister: plakayı yankın tutsun, sen kolu çek.",
		"explicit": "Sunağa dokun, plakada bekle; yankı plakadayken kolu çek, camı izle."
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
		"goal": "Hücre A ve B kayıtları okunmadan sağ kapı açılmaz.",
		"orientation": "Her hücrenin kapısını plakadaki bedenle açıp kaydı oku.",
		"explicit": "A ve B hücrelerindeki kayıtları oku; sağ kapı açılır."
	}
}


## Oda -> sırayla bakılacak çözülmemiş bulmaca. Günlük ipucu bunu kullanır.
const ROOM_PUZZLES: Dictionary = {
	"awakening": [&"awakening_weight", &"awakening_corpse_plate"],
	"awakening_balcony": [&"awakening_balcony_crossed"],
	"awakening_crypt": [&"awakening_crypt_pages", &"awakening_crypt_bed"],
	"awakening_passage": [&"awakening_passage_rings"],
	"awakening_seal": [&"awakening_seal_weight", &"awakening_seal_second", &"awakening_memory_code"],
	"awakening_vigil": [&"awakening_vigil_trace", &"memory_uyanis"],
	"decay_vines": [&"decay_vines", &"memory_decay"],
	"decay_weight": [&"decay_weight_latch", &"decay_weight_corpse"],
	"decay_greenhouse": [&"decay_greenhouse"],
	"decay_shilda_wall": [&"decay_shilda_wall_broken"],
	"decay_garden": [&"decay_garden_bloom"],
	"decay_catacombs": [&"decay_catacomb_seal"],
	"decay_cistern": [&"decay_cistern"],
	"library_hall": [&"library_hall_shelves"],
	"library_witness": [&"library_witnesses"],
	"library_clockroom": [&"library_clockroom", &"memory_kutuphane"],
	"library_page": [&"library_page_order"],
	"library_upper_stacks": [&"library_shelf_order"],
	"library_forbidden_wing": [&"soul_seal_forbidden", &"soul_seal_forbidden_2"],
	"library_reading_cell": [&"library_reading_cabin", &"library_reading_cell"],
	"experiment_cells": [&"experiment_cell_a", &"experiment_cell_b", &"experiment_cell_c", &"experiment_cells_seen"],
	"experiment_authority": [&"experiment_authority"],
	"experiment_intake": [&"experiment_intake"],
	"experiment_circuit": [&"experiment_circuit", &"memory_deney"],
	"experiment_quarantine": [&"experiment_quarantine_done"],
	"experiment_core_conduit": [&"experiment_conduit"],
	"experiment_observation": [&"experiment_observation"],
	"mirrors_reverse": [&"mirrors_reverse_crossed"],
	"mirrors_dual": [&"mirrors_dual_echo", &"mirrors_dual_weight", &"memory_aynalar"],
	"mirrors_gallery": [&"mirrors_gallery_plate_1", &"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"],
	"mirrors_unbroken": [&"mirrors_unbroken_mimic"],
	"mirrors_labyrinth": [&"mirrors_labyrinth_crossed"],
	"mirrors_shrine": [&"mirrors_shrine_trial"],
	"mirrors_1927": [&"mirrors_1927_walk"],
	"core_bloom_garden": [&"core_bloom_weight", &"core_bloom_order"],
	"core_memory_vault": [&"core_vault_order"],
	"core_threshold": [&"core_threshold_crossed"],
	"core_ascent": [&"core_ascent"],
	"core_seal_chamber": [&"core_seal_bond_1", &"core_seal_bond_2", &"core_seal_bond_3"],
	"awakening_bellroom": [&"awakening_bellroom_corpse", &"awakening_bellroom_echo", &"awakening_bellroom_stand", &"awakening_bellroom"],
	"decay_rootworks": [&"decay_rootworks_corpse", &"decay_rootworks_stone", &"decay_rootworks_water", &"decay_rootworks"],
	"library_archive_vault": [&"library_archive_vault_corpse", &"library_archive_vault_echo", &"library_archive_vault_dials", &"library_archive_vault"],
	"experiment_twin_lab": [&"experiment_twin_lab_corpse", &"experiment_twin_lab_echo", &"experiment_twin_lab_seal", &"experiment_twin_lab"],
	"mirrors_inverse_hall": [&"mirrors_inverse_hall_mimic", &"mirrors_inverse_hall_cross", &"mirrors_inverse_hall"],
	"core_last_record": [&"core_last_record_corpse", &"core_last_record_echo", &"core_last_record_seal", &"core_last_record_cross", &"core_last_record"],
	"awakening_s_room": [&"awakening_s_room_corpse", &"awakening_s_room_echo", &"awakening_s_room_seal", &"awakening_s_room_cross", &"awakening_s_room"],
	"core": [&"core_entry_echo", &"core_seal", &"core_defense"],
}


## Eski kayıt: bu id çözülmüşse oda zaten geçilmiş sayılır, yeni bulmaca ipucu gösterilmez.
const LEGACY_ROOM_DONE: Dictionary = {
	"decay_vines": [&"decay_vine_shortcut"],
	"decay_weight": [&"decay_weight_latch"],
	"decay_greenhouse": [&"decay_greenhouse"],
	"decay_garden": [&"decay_archive_key"],
	"decay_cistern": [&"decay_cistern"],
	"decay_catacombs": [&"decay_catacomb_seal"],
	"awakening_passage": [&"awakening_memory_code"],
	"awakening_seal": [&"awakening_memory_code"],
}


## Günlük açılınca kademe artar: 1 hedef, 2 yön, 3 açık cevap. Üçten sonra artmaz.
func journal_hint_for_active_room() -> Dictionary:
	var room := String(RoomManager.get_active_room_id())
	var list: Array = ROOM_PUZZLES.get(room, [])
	var pid := &""
	for legacy in LEGACY_ROOM_DONE.get(room, []):
		if is_solved(StringName(String(legacy))):
			return {}
	for candidate in list:
		var id := StringName(String(candidate))
		if not is_solved(id):
			pid = id
			break
	if pid == &"":
		return {}
	var visits: Dictionary = GameState.player_progress_knowledge.get("hint_visits", {})
	var n := mini(int(visits.get(room, 0)) + 1, 3)
	visits[room] = n
	GameState.player_progress_knowledge["hint_visits"] = visits
	return {"title": "Bu oda", "body": get_current_hint(pid, n)}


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
