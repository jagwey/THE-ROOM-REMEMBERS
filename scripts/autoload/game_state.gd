extends Node
## Üç hafıza katmanı — karakter ölünce sıfırlanır; dünya/oyuncu kalır.

const CampaignObjectives := preload("res://scripts/story/campaign_objectives.gd")

signal knowledge_changed(layer: StringName)
signal room_changed(room_id: StringName)
signal hearts_changed(current: int, maximum: int)
signal world_flag_changed(flag: StringName, value: Variant)
signal story_flag_changed(id: StringName, value: bool)

const MAX_HEARTS := 3
const DEFAULT_CHECKPOINT := Vector2(120, 288)
const SEAL_CODE := "725"
## S.'nin günlüğü: toplam sayfa sayısı (S.'nin Odası / zaman çizelgesi).
const S_DIARY_TOTAL := 5
## Eski kayıt göçü: bu hafıza bulmacaları çözülmüşse ilgili günlük sayfası okunmuş sayılır.
const S_DIARY_LEGACY_PUZZLES := ["memory_uyanis", "memory_decay", "memory_kutuphane", "memory_deney", "memory_aynalar"]
## Eski `memory_*` sayfa kimlikleri → kanonik `s_diary_1..5` (aynı sayfa iki kez sayılmasın).
const S_DIARY_LEGACY_MAP := {
	"memory_uyanis": "s_diary_1",
	"memory_decay": "s_diary_2",
	"memory_kutuphane": "s_diary_3",
	"memory_deney": "s_diary_4",
	"memory_aynalar": "s_diary_5",
}

## Oyuncu meta bilgisi (ölümler arası kalır).
var player_progress_knowledge: Dictionary = {
	"deaths": 0,
	"seen_keeper": false,
	"awakening_mystery_seen": false,
	"pocket_watch_seen": false,
	"shilda_named": false,
	"first_death_seen": false,
	"rooms_visited": [],
	"journal_unlocked": false,
	"journal_notes": [],
	"echoes_seen": [],
	"memory_codes": {},
	"seal_digits": {"7": false, "2": false, "5": false},
	"endings_seen": [],
	"play_time_sec": 0.0, ## oyun içi toplam süre (başlık/duraklatma hariç), kayıtla taşınır
}

## Bu hayatın karakter bilgisi (ölümde sıfırlanır).
var character_current_life_knowledge: Dictionary = {
	"room": &"awakening",
	"checkpoint": DEFAULT_CHECKPOINT,
	"checkpoint_room": &"awakening",
	"spawn_id": &"default",
	"interacted": [],
	"dialogue_flags": {},
	"warned_hazard": false,
}

## Dünya hafızası (kalıcı).
var world_memory_state: Dictionary = {
	"corpses": [], ## fiziksel, max 3
	"traces": [], ## çiçek / leke / silüet (fazla ceset dönüşümü)
	"echo_sites": [],
	"keeper_mood": &"observe",
	"flowers_left": 0,
	"forbidden_touched": [],
	## kırık / açık dünya bayrakları
	"flags": {
		"awakening_door_opened": false,
		"awakening_trap_sprung": false,
		"awakening_crystal_cracked": false,
		"hazard_rift_seen": false,
	},
	## Bulmaca çözümleri — string id -> bool (kalıcı).
	"puzzles": {},
	"hint_fails": {},
	"hint_deaths": {},
	## Parçalanmış Ruhlar defteri (kalıcı): toplanan ruh id'leri.
	"souls": {"collected": []},
}

## Hikâye durumu bayrakları (v3, kalıcı): StringName -> bool. Kayıtta String anahtarlı yazılır.
const STORY_FLAGS := [
	&"intro_completed", &"first_shadow_seen", &"first_warning_heard", &"first_death_completed",
	&"first_corpse_discovered", &"shilda_name_known", &"first_archive_record_read",
	&"dimension_origin_discovered", &"shilda_past_discovered", &"core_access_granted",
	&"final_seal_broken", &"x_revealed", &"game_completed", &"final_together",
	&"memory_book_taken",
]
var story_flags: Dictionary = {}
## Etkinleştirilmiş Hafıza Mühürleri (oda id). Uyanış mührü her zaman açıktır.
var discovered_seals: Array[StringName] = [&"awakening"]
## Lanet ele geçirilme sayısı (kalıcı; ilk sekans uzun, tekrarlar kısa). Kayıt yüklemesi onu düşürmez (bkz. SaveManager._apply_data).
var possession_count: int = 0

var hearts: int = MAX_HEARTS
var max_hearts: int = MAX_HEARTS

## Bu oturumda kayıt yüklendiyse Player._ready varsayılan checkpoint yazmasın.
var session_loaded_from_save: bool = false


func _ready() -> void:
	hearts_changed.emit(hearts, max_hearts)


## Toplam oyun süresi: başlık ekranı ve duraklatma menüsü dışında birikir.
func _process(delta: float) -> void:
	var layer := UiGate.current_layer()
	if layer == UiGate.Layer.TITLE or layer == UiGate.Layer.PAUSE_MENU:
		return
	add_play_time(minf(delta, 1.0))


func add_play_time(seconds: float) -> void:
	player_progress_knowledge["play_time_sec"] = get_play_time_sec() + maxf(seconds, 0.0)


func get_play_time_sec() -> float:
	return maxf(float(player_progress_knowledge.get("play_time_sec", 0.0)), 0.0)


## "Xs Ydk" (örn. "2s 15dk"); bir saatin altı "Ydk".
static func format_play_time(seconds: float) -> String:
	var total_min := int(seconds / 60.0)
	var h := total_min / 60
	var m := total_min % 60
	if h <= 0:
		return "%ddk" % m
	return "%ds %ddk" % [h, m]


## --- Günlük "yeni" rozeti: bölüm başına görülen kayıt sayısı (kayıtlı) ---
signal journal_seen_changed
const JOURNAL_SECTIONS := ["gunluk", "notlar", "izler"]


func journal_section_total(section: String) -> int:
	var n := 0
	for note in player_progress_knowledge.get("journal_notes", []):
		if note is Dictionary and String(note.get("section", "")) == section:
			n += 1
	if section == "izler":
		var tr: Variant = world_memory_state.get("traces", [])
		if tr is Array:
			n += (tr as Array).size()
	return n


## Eski kayıt / yeni oyun: anahtar yoksa mevcut sayılar "görüldü" sayılır (sahte rozet yok).
func journal_seen_init(force: bool = false) -> void:
	if not force and player_progress_knowledge.get("journal_seen") is Dictionary:
		return
	var d := {}
	for s in JOURNAL_SECTIONS:
		d[s] = journal_section_total(s)
	player_progress_knowledge["journal_seen"] = d


func journal_unseen(section: String) -> int:
	journal_seen_init()
	var d: Dictionary = player_progress_knowledge["journal_seen"]
	return maxi(journal_section_total(section) - int(d.get(section, 0)), 0)


func journal_any_unseen() -> bool:
	for s in JOURNAL_SECTIONS:
		if journal_unseen(s) > 0:
			return true
	return false


func journal_mark_seen(section: String) -> void:
	journal_seen_init()
	var d: Dictionary = player_progress_knowledge["journal_seen"]
	var total := journal_section_total(section)
	if int(d.get(section, 0)) != total:
		d[section] = total
		journal_seen_changed.emit()


## Son eklenen kayıt başlığı (otomatik "Yankı notu" satırları atlanır); yoksa "".
func last_journal_note_title() -> String:
	var notes: Variant = player_progress_knowledge.get("journal_notes", [])
	if not (notes is Array):
		return ""
	for i in range((notes as Array).size() - 1, -1, -1):
		var n: Variant = notes[i]
		if n is Dictionary:
			var t := String(n.get("title", "")).strip_edges()
			if t != "" and t != "Yankı notu":
				return t
	return ""


## Yeni yaşam: Noroi'nin bu hayata ait geçici bilgisi silinir.
## Normal ölüm oyuncunun bulunduğu odada kalır; dünya hafızası ve oyuncu ilerlemesi korunur.
func reset_character_life(keep_room: StringName = &"", keep_cp: Vector2 = Vector2.ZERO, keep_spawn: StringName = &"") -> void:
	var target_room := keep_room
	if target_room == &"":
		var current_r: Variant = character_current_life_knowledge.get("room", &"")
		if current_r != null and StringName(str(current_r)) != &"":
			target_room = StringName(str(current_r))
		elif is_instance_valid(RoomManager) and RoomManager.get_active_room_id() != &"":
			target_room = RoomManager.get_active_room_id()
		else:
			target_room = &"awakening"

	var target_cp := keep_cp
	if target_cp == Vector2.ZERO:
		if target_room == &"awakening":
			target_cp = DEFAULT_CHECKPOINT
		else:
			target_cp = get_checkpoint()

	var target_spawn := keep_spawn
	if target_spawn == &"":
		if target_room == &"awakening":
			target_spawn = &"rebirth_bed"
		else:
			target_spawn = StringName(str(character_current_life_knowledge.get("spawn_id", &"default")))

	character_current_life_knowledge = {
		"room": target_room,
		"checkpoint": target_cp,
		"checkpoint_room": target_room,
		"spawn_id": target_spawn,
		"interacted": [],
		"dialogue_flags": {},
		"warned_hazard": false,
		"flower_in_hand": false,
	}
	hearts = max_hearts
	hearts_changed.emit(hearts, max_hearts)
	knowledge_changed.emit(&"character")


func get_checkpoint() -> Vector2:
	## P1-5: bozuk kayıtta (x = [], "abc", NaN/INF) çökmeden varsayılana düş.
	## SaveManager.read_coord ile aynı kural; autoload bağımlılığı olmasın diye yerel.
	var cp: Variant = character_current_life_knowledge.get("checkpoint", DEFAULT_CHECKPOINT)
	if cp is Vector2:
		return cp if (cp as Vector2).is_finite() else DEFAULT_CHECKPOINT
	if cp is Dictionary:
		var x: Variant = (cp as Dictionary).get("x", null)
		var y: Variant = (cp as Dictionary).get("y", null)
		if typeof(x) in [TYPE_INT, TYPE_FLOAT] and typeof(y) in [TYPE_INT, TYPE_FLOAT]:
			var v := Vector2(float(x), float(y))
			if v.is_finite():
				return v
	return DEFAULT_CHECKPOINT


var last_visit_was_new: bool = true## son mark_room_visited ilk ziyaret miydi (ipucu/ortam anı için)


func mark_room_visited(room_id: StringName) -> void:
	character_current_life_knowledge["room"] = room_id
	var visited: Array = player_progress_knowledge["rooms_visited"]
	last_visit_was_new = not visited.has(String(room_id))
	if last_visit_was_new:
		visited.append(String(room_id))
	room_changed.emit(room_id)
	knowledge_changed.emit(&"player")


func set_checkpoint(pos: Vector2, room_id: StringName = &"") -> void:
	character_current_life_knowledge["checkpoint"] = pos
	if room_id != &"":
		character_current_life_knowledge["checkpoint_room"] = room_id
	knowledge_changed.emit(&"character")


func set_world_flag(flag: StringName, value: Variant = true) -> void:
	var flags: Dictionary = world_memory_state["flags"]
	flags[String(flag)] = value
	world_flag_changed.emit(flag, value)
	knowledge_changed.emit(&"world")


## Hikâye bayrağı yaz. Bilinmeyen id uyarı verir ama yine saklanır.
func set_story_flag(id: StringName, value: bool = true) -> void:
	if not STORY_FLAGS.has(id):
		push_warning("Bilinmeyen hikâye bayrağı: %s" % String(id))
	var changed := bool(story_flags.get(id, false)) != value or not story_flags.has(id)
	story_flags[id] = value
	if changed:
		story_flag_changed.emit(id, value)


func has_story_flag(id: StringName) -> bool:
	return bool(story_flags.get(id, false))


func reset_discovered_seals() -> void:
	discovered_seals = [&"awakening"]


func discover_seal(room_id: StringName) -> void:
	if not discovered_seals.has(room_id):
		discovered_seals.append(room_id)


func clear_story_flags() -> void:
	var cleared: Array = []
	for k in story_flags.keys():
		if bool(story_flags[k]):
			cleared.append(StringName(String(k)))
	story_flags.clear()
	for id in cleared:
		story_flag_changed.emit(id, false)
	knowledge_changed.emit(&"player")


func get_world_flag(flag: StringName, default: Variant = false) -> Variant:
	var flags: Dictionary = world_memory_state.get("flags", {})
	return flags.get(String(flag), default)


func damage(amount: int = 1) -> void:
	if TestMode.is_invulnerable(): return
	## Ölüm akışında (ruh/yas/doğuş) hasar yok: yenilenen can geri düşmesin.
	if DeathManager.is_dying or CurseManager.possessing:
		return
	hearts = maxi(0, hearts - amount)
	hearts_changed.emit(hearts, max_hearts)
	if hearts <= 0:
		DeathManager.request_death(&"hearts")
	else:
		MobileInputManager.haptic(&"damage")


## Bellek kodu öğren: hangi yaşamda (ölüm sayısı) öğrenildiğini de kaydeder.
func learn_memory_code(key: String, code: String) -> void:
	var codes: Dictionary = player_progress_knowledge.get("memory_codes", {})
	var had := codes.has(key)
	codes[key] = code
	player_progress_knowledge["memory_codes"] = codes
	var lives: Dictionary = player_progress_knowledge.get("memory_code_life", {})
	if not had or not lives.has(key):
		lives[key] = int(player_progress_knowledge.get("deaths", 0))
	player_progress_knowledge["memory_code_life"] = lives
	knowledge_changed.emit(&"player")


func learn_seal_digit(digit: String) -> void:
	if digit.length() != 1 or not SEAL_CODE.contains(digit) or has_seal_digit(digit):
		return
	var stored: Variant = player_progress_knowledge.get("seal_digits")
	var digits: Dictionary = stored if stored is Dictionary else {}
	digits[digit] = true
	player_progress_knowledge["seal_digits"] = digits
	if all_seal_digits_found():
		learn_memory_code("awakening", SEAL_CODE)
	else:
		knowledge_changed.emit(&"player")


func has_seal_digit(digit: String) -> bool:
	var digits: Variant = player_progress_knowledge.get("seal_digits")
	return digits is Dictionary and bool(digits.get(digit, false))


func all_seal_digits_found() -> bool:
	for digit in SEAL_CODE:
		if not has_seal_digit(digit):
			return false
	return true


func missing_seal_shard_message() -> String:
	if not bool(get_world_flag(&"seal_shard_1", false)):
		return "Mühür parçalarından biri eksik: Yasak Kanat'ta kaldı."
	if not bool(get_world_flag(&"seal_shard_2", false)):
		return "Mühür parçalarından biri eksik: Ayna Tapınağı'nda kaldı."
	return ""


## &"same_life" | &"past_life" | &"unknown"
func memory_code_reaction(key: String) -> StringName:
	var codes: Dictionary = player_progress_knowledge.get("memory_codes", {})
	if String(codes.get(key, "")) == "":
		return &"unknown"
	var lives: Dictionary = player_progress_knowledge.get("memory_code_life", {})
	var learned := int(lives.get(key, int(player_progress_knowledge.get("deaths", 0))))
	return &"same_life" if learned >= int(player_progress_knowledge.get("deaths", 0)) else &"past_life"


func get_current_objective() -> String:
	var rid: String = String(character_current_life_knowledge.get("room", &""))
	return CampaignObjectives.objective_for_room(rid)


## Beceri düğmesi: Ruh Kesimi veya Gölge Atılması açıldı mı.
func has_any_ability() -> bool:
	return bool(player_progress_knowledge.get("ability_soul_slash", false)) 		or bool(player_progress_knowledge.get("ability_shadow_dash", false))


## Shilda adını söyledi mi (söylemeden önce konuşmacı kartı "???").
## TEK kaynak: story flag `shilda_name_known`. Eski kayıtlardaki
## player_progress_knowledge["shilda_named"] / "shilda_named_partial" / world flag
## "shilda_named" true ise burada bayrağa göç ettirilir.
func is_shilda_named() -> bool:
	if has_story_flag(&"shilda_name_known"):
		return true
	var legacy: bool = bool(player_progress_knowledge.get("shilda_named", false)) 		or bool(player_progress_knowledge.get("shilda_named_partial", false))
	var flags: Dictionary = world_memory_state.get("flags", {})
	if legacy or bool(flags.get(&"shilda_named", flags.get("shilda_named", false))):
		_clear_legacy_shilda_named()
		set_story_flag(&"shilda_name_known", true)
		return true
	return false


func set_shilda_named(value: bool = true) -> void:
	_clear_legacy_shilda_named()
	set_story_flag(&"shilda_name_known", value)
	knowledge_changed.emit(&"player")


func _clear_legacy_shilda_named() -> void:
	player_progress_knowledge["shilda_named"] = false
	player_progress_knowledge.erase("shilda_named_partial")
	var flags: Dictionary = world_memory_state.get("flags", {})
	flags.erase(&"shilda_named")
	flags.erase("shilda_named")


## Shilda'nın konuşmacı adı: isim öncesi "???", sonrası "Shilda".
func keeper_speaker_name() -> String:
	return "Shilda" if is_shilda_named() else "???"


func get_shilda_trust_state() -> Dictionary:
	if not player_progress_knowledge.has("shilda_trust"):
		player_progress_knowledge["shilda_trust"] = {
			"warnings_heeded": 0,
			"warnings_breached": 0,
			"echoes_completed": 0,
			"echoes_skipped": 0,
			"flowers_respected": true,
			"sanctuary_peace": true,
			"strikes_dealt": 0,
			"reconciled": false,
		}
	player_progress_knowledge["shilda_trust"]["vigil_trust"] = get_vigil_trust() ## yansıtma; kaynak: player_progress_knowledge["vigil_trust"]
	return player_progress_knowledge["shilda_trust"]


func is_shilda_trusted() -> bool:
	if bool(player_progress_knowledge.get("keeper_hurt", false)):
		return false
	if bool(player_progress_knowledge.get("keeper_withdrew", false)):
		return false
	if bool(player_progress_knowledge.get("trusted_keeper", false)):
		return true
	var t: Dictionary = get_shilda_trust_state()
	var score: int = 0
	if int(t.get("warnings_heeded", 0)) >= int(t.get("warnings_breached", 0)):
		score += 1
	if int(t.get("echoes_completed", 0)) >= 1:
		score += 1
	if bool(t.get("flowers_respected", true)):
		score += 1
	if bool(t.get("sanctuary_peace", true)) and int(t.get("strikes_dealt", 0)) == 0:
		score += 1
	if bool(t.get("reconciled", false)):
		score += 1
	score += get_vigil_trust() ## nöbet seçimleri: >0 güven, <0 şüphe
	return score >= 3


## Nöbet odası seçimlerinden biriken güven (negatif = şüphe). Kayıtlı: player_progress_knowledge["vigil_trust"].
func add_vigil_trust(delta: int) -> void:
	player_progress_knowledge["vigil_trust"] = get_vigil_trust() + delta
	if player_progress_knowledge.get("shilda_trust") is Dictionary:
		player_progress_knowledge["shilda_trust"]["vigil_trust"] = get_vigil_trust()
	knowledge_changed.emit(&"player")


func get_vigil_trust() -> int:
	return int(player_progress_knowledge.get("vigil_trust", 0))


## Yetenek açık mı (ör. &"ability_shadow_dash", &"ability_soul_slash").
func has_ability(id: StringName) -> bool:
	return bool(player_progress_knowledge.get(String(id), false))


# --- S.'nin günlüğü --------------------------------------------------------------

## Okunan sayfa id'leri (String). Eski kayıtlar: çözülmüş memory_* bulmacaları sessizce sayfaya çevrilir.
func _s_diary_pages() -> Array:
	var pages: Variant = player_progress_knowledge.get("s_diary_pages", null)
	if not pages is Array:
		pages = []
		player_progress_knowledge["s_diary_pages"] = pages
	var arr: Array = pages
	if not bool(player_progress_knowledge.get("s_diary_migrated", false)):
		player_progress_knowledge["s_diary_migrated"] = true
		var solved: Variant = world_memory_state.get("puzzles", {})
		if solved is Dictionary:
			for pid in S_DIARY_LEGACY_PUZZLES:
				if bool((solved as Dictionary).get(pid, false)) and not arr.has(pid):
					arr.append(pid)
	_canonicalize_s_diary(arr)
	return arr


static func canonical_s_diary_id(page_id: String) -> String:
	return String(S_DIARY_LEGACY_MAP.get(page_id, page_id))


## Yerinde tekilleştirir: `memory_*` → `s_diary_N`, yinelenenler düşer (sıra korunur). Idempotent.
func _canonicalize_s_diary(arr: Array) -> void:
	var out: Array = []
	for raw in arr:
		var id := canonical_s_diary_id(String(raw))
		if id != "" and not out.has(id):
			out.append(id)
	if out != arr:
		arr.clear()
		arr.append_array(out)


func mark_s_diary_read(page_id: String) -> void:
	page_id = canonical_s_diary_id(page_id)
	if page_id == "":
		return
	var arr := _s_diary_pages()
	if arr.has(page_id):
		return
	arr.append(page_id)
	knowledge_changed.emit(&"progress")


func get_s_diary_count() -> int:
	return mini(_s_diary_pages().size(), S_DIARY_TOTAL)


# --- Zaman çizelgesi (günlük) ------------------------------------------------------

func _visited(room_id: String) -> bool:
	return (player_progress_knowledge.get("rooms_visited", []) as Array).has(room_id)


## Dört dönem: {year, title, body, unlocked}. Kilitli girişlerin gövdesi UI'da gizlenebilir.
func get_timeline_entries() -> Array:
	var diary := get_s_diary_count()
	var visited: int = (player_progress_knowledge.get("rooms_visited", []) as Array).size()
	var deaths := int(player_progress_knowledge.get("deaths", 0))
	var total_rooms: int = RoomManager.PROGRESS_ORDER.size()
	var now_body := "%d/%d odayı gezdin. %d kez öldün; oda her birini tutuyor." % [mini(visited, total_rooms), total_rooms, deaths]
	if diary > 0:
		now_body += " S.'nin günlüğünden %d/%d sayfa okudun." % [diary, S_DIARY_TOTAL]
	if has_story_flag(&"game_completed"):
		now_body += " Mühür kırıldı; çıkış açık."
	var relics: Dictionary = player_progress_knowledge.get("relics", {})
	## Odaya adım atmak yetmez: olay/belge okununca açılır.
	var night_known: bool = PuzzleManager.is_solved(&"mirrors_1927") or bool(relics.get("night_1927", false)) or has_story_flag(&"x_revealed")
	var s_role_known: bool = has_story_flag(&"shilda_past_discovered") or _visited("library_clockroom") or _visited("library_forbidden_wing")
	return [
		{
			"year": "1921",
			"title": "İlk Defter",
			"body": "Tesiste deney başladı. Araştırma Yardımcısı S., ilk gözlem defterini tutmaya başladı." if s_role_known else "Tesiste ilk gözlem defterleri tutulmaya başlandı. Satırların altında tek bir harf var: S.",
			"unlocked": diary > 0 or has_story_flag(&"shilda_past_discovered") or _visited("library_forbidden_wing"),
		},
		{
			"year": "1927",
			"title": "17 Haziran, 03:14 · Mühür Gecesi" if night_known else "Duran Saatler",
			"body": "Bütün saatler 03:14'te durdu. Kapılar dışarıdan kilitlendi; içeridekiler o geceden çıkamadı." if night_known else "Duvar saatleri 03:14'te durmuş. O gece ne olduğu kayıtlarda yok.",
			"unlocked": _visited("library_clockroom") or night_known,
		},
		{
			"year": "1995",
			"title": "Denek 14 · Noroi",
			"body": "Kabul formu imzalandı, denek içeri alındı. Dosyada tamamlanmamış bir ek işlem kaydı var.",
			"unlocked": bool(relics.get("intake_file", false)) or PuzzleManager.is_solved(&"experiment_intake"),
		},
		{
			"year": "BUGÜN",
			"title": "Kayıt Devam Ediyor",
			"body": now_body,
			"unlocked": true,
		},
	]
