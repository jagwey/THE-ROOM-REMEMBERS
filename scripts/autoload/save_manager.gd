extends Node
signal game_loaded
## Kayıt — iki dosya: COMMITTED (SAVE_PATH; yalnız commit_save: mühür, Kaydet ve Çık, yeni oyun, final)
## ve RESUME (SAVE_PATH + "_resume.json"; save_game / save_resume_point; çıkışta ilerleme kaybolmasın).
## Devam Et ikisinden save_serial'ı büyük olanı yükler; lanet yeniden yüklemesi yalnız committed'ı yükler.

var SAVE_PATH: String = "user://qa/torimon_save.json" if OS.get_environment("TORIMON_TEST") == "1" else "user://torimon_save.json"
const SAVE_VERSION := 6
## Yalnız test: yazma hatasını taklit eder (Kaydet ve Çık hata diyaloğu).
var force_fail_for_test: bool = false

## Her yazımda artan sayaç; iki dosyada da "save_serial" olarak durur.
var _save_serial: int = 0
## start_new_game -> sahne yeniden yüklenince main.gd "Devam" yerine taze girişi (uzun göz, açılış diyaloğu) oynar.
var fresh_start_pending: bool = false
var _fell_back: bool = false
var applying_save := false
var _pending_resume := false
var _pending_retired_commit_sync := false

var _new_progress: Dictionary
var _new_world: Dictionary
var _new_life: Dictionary

func _ready() -> void:
	DeathManager.release_time_scale()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_PATH.get_base_dir()))
	_new_progress = GameState.player_progress_knowledge.duplicate(true)
	_new_world = GameState.world_memory_state.duplicate(true)
	_new_life = GameState.character_current_life_knowledge.duplicate(true)
	_save_serial = _max_serial_on_disk()

	game_loaded.connect(RoomManager.sync_all_rooms)
	SoulManager.souls_changed.connect(_on_souls_changed)
	PuzzleManager.puzzle_solved.connect(_on_puzzle_solved)
	DialogueManager.dialogue_closed.connect(_on_dialogue_closed)
	DeathManager.rebirth_completed.connect(request_resume_save)


## Etkileşimin bütün sonuçlarını (ek bulmacalar, lanet indirimi, konuşma
## sayacı) aynı kare sonunda tek resume kaydına al. Yükleme/iptal bunu düşürür.
func request_resume_save() -> void:
	if applying_save or _pending_resume:
		return
	_pending_resume = true
	_flush_resume.call_deferred()


func _flush_resume() -> void:
	if _pending_resume:
		save_game()


func _on_souls_changed() -> void:
	if not GameState.world_memory_state["souls"]["collected"].is_empty():
		request_resume_save()


func _on_puzzle_solved(id: StringName) -> void:
	for marker in get_tree().get_nodes_in_group("autosave_marker"):
		if marker.puzzle_id == id:
			request_resume_save()
			return


func _on_dialogue_closed() -> void:
	## dialogue_closed, NPC'nin sayacı artırdığı dialogue_finished'dan önce gelir.
	for npc in get_tree().get_nodes_in_group("npc"):
		if "_talking" in npc and npc._talking:
			request_resume_save()
			return


func resume_path() -> String:
	return SAVE_PATH.get_basename() + "_resume.json"


func reset_all_runtime_state() -> void:
	fresh_start_pending = false
	_pending_retired_commit_sync = false
	RoomManager.cancel_travel()
	EchoManager._play_gen += 1
	EchoManager.active_echo = &""
	DialogueManager.clear()
	UiGate.set_story(false)
	UiGate.set_journal(false)
	UiGate.set_seal(false)
	UiGate.set_ending(false)
	MobileInputManager.clear_held_inputs()
	MobileInputManager.cancel_pending_autosave()
	GameState.player_progress_knowledge = _new_progress.duplicate(true)
	GameState.world_memory_state = _new_world.duplicate(true)
	GameState.character_current_life_knowledge = _new_life.duplicate(true)
	GameState.clear_story_flags()
	GameState.reset_discovered_seals()
	GameState.journal_seen_init(true)
	GameState.possession_count = 0
	GameState.session_loaded_from_save = false
	GameState.last_visit_was_new = true
	GameState.hearts = GameState.max_hearts
	GameState.hearts_changed.emit(GameState.hearts, GameState.max_hearts)
	CorpseManager.rebuild_world_corpses()
	SoulManager.reset_ledger()
	PuzzleManager.reset_live_for_load()
	PuzzleManager.sync_from_world()
	EndingManager.reset_for_smoke()
	DeathManager.reset_state()
	CurseManager.reset_for_new_life()
	UiGate.clear_all_cutscenes()
	sync_curse_feedback()
	_pending_resume = false


## Yeni oyun (P1-2): taze durum ayrı bir sözlükte hazırlanır ve önce o yazılır. Yazım doğrulanana kadar
## devam dosyası, canlı durum ve oda sicili KORUNUR; başarısızlıkta false döner (çağıran tekrar dener).
## Başarıdan sonra eski oyunun yedekleri + devam dosyası silinir, durum sıfırlanır, sahne yenilenir.
func start_new_game() -> bool:
	return new_game()


func new_game() -> bool:
	if not _write_atomic(SAVE_PATH, _build_fresh_commit_data()):
		push_warning("Yeni oyun kaydı yazılamadı — önceki ilerleme (kalıcı + devam) korundu")
		return false
	## Başarılı yeni oyun: eski oyunun .prev/.bak kopyaları ve devam dosyası yeni oyunu ezmesin.
	for suffix in [".prev", ".bak"]:
		if FileAccess.file_exists(SAVE_PATH + suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH + suffix))
	_delete_resume_files()
	reset_all_runtime_state()
	RoomManager.reset_registry()
	fresh_start_pending = true
	if get_tree().current_scene:
		get_tree().reload_current_scene()
	return true


## Canlı durumu değiştirmeden taze oyunun committed kaydını üretir (reset_all_runtime_state + commit_save karşılığı).
func _build_fresh_commit_data() -> Dictionary:
	var progress: Dictionary = _new_progress.duplicate(true)
	progress["migrated_v118"] = true
	var life: Dictionary = _new_life.duplicate(true)
	life.erase("resume")
	var cp: Vector2 = GameState.DEFAULT_CHECKPOINT
	life["checkpoint"] = {"x": cp.x, "y": cp.y}
	life["checkpoint_room"] = "awakening"
	life["room"] = "awakening"
	life["spawn_id"] = "checkpoint"
	life["curse"] = 0.0
	life["curse_visible"] = bool(progress.get("curse_indicator_seen", false))
	return {
		"version": SAVE_VERSION,
		"player_progress_knowledge": progress,
		"world_memory_state": _serialize_world(_new_world),
		"character_current_life_knowledge": life,
		"story_flags": {},
		"discovered_seals": ["awakening"],
		"possession_count": 0,
		"hearts": GameState.max_hearts,
		"curse": 0.0,
		"commit_reason": "new_game",
	}


## Devam Et açık mı (P1-1): yükleyiciyle aynı yan etkisiz seçim; okunamayan dosya tek başına yetmez.
## Diskte kayıt dosyası var ama hiçbiri okunamıyor (başlık ekranı oyuncuya söyler).
func has_unreadable_save() -> bool:
	if has_save():
		return false
	for base in [SAVE_PATH, resume_path()]:
		for suffix in ["", ".bak", ".prev"]:
			if FileAccess.file_exists(base + suffix):
				return true
	return false


func has_save() -> bool:
	return not select_save_candidate().is_empty()


## Yan etkisiz aday seçimi (P1-1). Committed ve resume için ayrı ayrı ana → .bak → .prev sırasıyla ilk
## okunabilir dosya alınır; iki grubun geçerli sonuçlarından save_serial'ı büyük olan seçilir (eşitse committed).
## Dönüş: {} ya da {"data", "path", "kind" ("committed"/"resume"), "fell_back"}.
func select_save_candidate() -> Dictionary:
	var committed := _first_valid(SAVE_PATH)
	var resume := _first_valid(resume_path())
	if committed.is_empty():
		return resume
	if resume.is_empty():
		return committed
	return resume if _serial_of(resume["data"]) > _serial_of(committed["data"]) else committed


func _first_valid(base: String) -> Dictionary:
	for suffix in ["", ".bak", ".prev"]:
		var parsed: Variant = _read_save(base + suffix)
		if parsed != null:
			return {"data": parsed, "path": base + suffix, "kind": "committed" if base == SAVE_PATH else "resume",
				"fell_back": suffix != ""}
	return {}


## Diskteki tüm okunabilir kayıt/yedeklerin en büyük save_serial'ı (sayaç asla geri gitmesin).
func _max_serial_on_disk() -> int:
	var best := 0
	for base in [SAVE_PATH, resume_path()]:
		for suffix in ["", ".bak", ".prev"]:
			best = maxi(best, _serial_of(_read_save(base + suffix)))
	return best


## Ortak koordinat okuyucu (P1-5): {"x","y"} sözlüğü ya da Vector2; ikisi de sonlu sayı olmalı. Değilse null.
func read_coord(raw: Variant) -> Variant:
	if raw is Vector2:
		return raw if (raw as Vector2).is_finite() else null
	if not raw is Dictionary:
		return null
	var d: Dictionary = raw
	var x: Variant = d.get("x", null)
	var y: Variant = d.get("y", null)
	if not (typeof(x) in [TYPE_INT, TYPE_FLOAT] and typeof(y) in [TYPE_INT, TYPE_FLOAT]):
		return null
	var v := Vector2(float(x), float(y))
	return v if v.is_finite() else null


## Bozuk kayıtta dizi olmayan / metin olmayan bölge listeleri (P1-5): her zaman String dizisi.
static func string_array(raw: Variant) -> Array:
	var out: Array = []
	if not raw is Array:
		return out
	for v in raw:
		if (v is String or v is StringName) and not out.has(String(v)):
			out.append(String(v))
	return out


## Kaydet ve Çık / arka plan: oyuncunun tam konumunu "resume" olarak yazar ve kaydeder.
## Devam et bu konumdan başlar; ölüm yine yatak (checkpoint) noktasına döner. true = kayıt doğrulandı.
func save_resume_point() -> bool:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var room := RoomManager.get_active_room_id()
	if player and room != &"" and not DeathManager.is_dying:
		GameState.character_current_life_knowledge["resume"] = {
			"room": String(room), "x": player.global_position.x, "y": player.global_position.y,
		}
	return save_game()


## Devam et: geçerli resume noktası (oda eşleşmeli). Tek kullanımlık — tüketilince silinir.
func take_resume_point(room_id: StringName) -> Variant:
	var r: Variant = GameState.character_current_life_knowledge.get("resume", null)
	GameState.character_current_life_knowledge.erase("resume")
	if typeof(r) != TYPE_DICTIONARY or StringName(str(r.get("room", ""))) != room_id:
		return null
	return read_coord(r) ## geçersiz/sonsuz koordinat: devam konumu atılır (null)


## Resume noktası: mevcut tam durumu ayrı dosyaya yazar (oda girişi, hikâye, bulmaca, uygulama kapanışı).
## Committed kaydı DEĞİŞTİRMEZ; lanet geri yüklemesi o kayda döner.
func save_game() -> bool:
	_pending_resume = false
	return _write_atomic(resume_path(), _build_data())


## Committed kayıt: Memory Seal, Kaydet ve Çık, yeni oyun, final. Güvenli konum (mühür/yatak) saklanır,
## oyuncunun ham konumu değil. safe_room boşsa mevcut checkpoint odası kullanılır.
## Kaydet ve Çık: önce commit_save, sonra save_resume_point (resume daha yeni serial alır, tam konumdan devam).
func commit_save(reason: StringName = &"commit", safe_position: Vector2 = Vector2.INF, safe_room: StringName = &"") -> bool:
	var pos := safe_position if safe_position.is_finite() else GameState.get_checkpoint()
	var room := safe_room
	if room == &"":
		room = StringName(str(GameState.character_current_life_knowledge.get("checkpoint_room", &"awakening")))
	var data := _build_data()
	data["commit_reason"] = String(reason)
	var life: Dictionary = data["character_current_life_knowledge"]
	life.erase("resume")
	life["checkpoint"] = {"x": pos.x, "y": pos.y}
	life["checkpoint_room"] = String(room)
	life["room"] = String(room)
	life["spawn_id"] = "checkpoint"
	return _write_atomic(SAVE_PATH, data)


func _build_data() -> Dictionary:
	## v1.18 göçü tek seferlik: bu kodla yazılan her kayıt işaretli (eski dosyalarda yok).
	GameState.player_progress_knowledge["migrated_v118"] = true
	return {
		"version": SAVE_VERSION,
		"player_progress_knowledge": GameState.player_progress_knowledge.duplicate(true),
		"world_memory_state": _serialize_world(GameState.world_memory_state),
		"character_current_life_knowledge": _serialize_life(GameState.character_current_life_knowledge),
		"story_flags": _serialize_story_flags(GameState.story_flags),
		"discovered_seals": _serialize_seals(GameState.discovered_seals),
		"possession_count": GameState.possession_count,
		"hearts": GameState.hearts,
		"curse": CurseManager.curse if CurseManager else 0.0,
	}


func _write_atomic(path: String, data: Dictionary, preserve_serial: bool = false) -> bool:
	if TestMode.blocks_write(path): return false
	if preserve_serial:
		data["save_serial"] = _serial_of(data)
	else:
		_save_serial += 1
		data["save_serial"] = _save_serial
	var temp_path := path + ".tmp"
	var f := FileAccess.open(temp_path, FileAccess.WRITE)
	if f == null or force_fail_for_test:
		push_warning("Kayıt yazılamadı: " + (str(FileAccess.get_open_error()) if f == null else "test"))
		return false
	var stored: Variant = f.store_string(JSON.stringify(data))
	var write_err := f.get_error()
	f.close()
	## Yazma sonucu denetlenir (disk dolu / G-Ç hatası): geçici dosya doğrulanmadan hedefe dokunulmaz.
	if (stored is bool and not stored) or write_err != OK or not _temp_matches(temp_path, int(data["save_serial"])):
		push_warning("Kayıt geçici dosyaya yazılamadı/doğrulanamadı — eski kayıt korundu")
		if FileAccess.file_exists(temp_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		return false

	var g_target := ProjectSettings.globalize_path(path)
	var g_temp := ProjectSettings.globalize_path(temp_path)
	var g_bak := ProjectSettings.globalize_path(path + ".bak")
	var g_prev := ProjectSettings.globalize_path(path + ".prev")

	## Son sağlam kaydı yedekle: yazma yarıda kalırsa (pil/çökme) bir önceki yüklenir.
	var target_valid := FileAccess.file_exists(path) and _read_save(path) != null
	if target_valid and DirAccess.copy_absolute(g_target, g_prev) != OK:
		push_warning("Kayıt .prev yedeği kopyalanamadı: " + path)

	## Windows'ta hedef dosya varsa rename ERR_ALREADY_EXISTS (32) verir.
	## Bu yüzden mevcut dosyayı geçici olarak .bak'a taşıyoruz.
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(g_bak)
		var bak_err := DirAccess.rename_absolute(g_target, g_bak)
		if bak_err != OK:
			## P2-1: kopya başarılı ve (hedef sağlamsa) okunabilir olmadan hedef silinmez.
			var copy_err := DirAccess.copy_absolute(g_target, g_bak)
			if copy_err != OK or (target_valid and _read_save(path + ".bak") == null):
				push_error("Kayıt yedeği oluşturulamadı (taşıma %d, kopya %d) — eski kayıt korundu, yazım iptal" % [bak_err, copy_err])
				if FileAccess.file_exists(temp_path):
					DirAccess.remove_absolute(g_temp)
				return false
			var rm_err := DirAccess.remove_absolute(g_target)
			if rm_err != OK and FileAccess.file_exists(path):
				push_error("Eski kayıt kaldırılamadı (%d) — yazım iptal" % rm_err)
				if FileAccess.file_exists(temp_path):
					DirAccess.remove_absolute(g_temp)
				return false

	var error := DirAccess.rename_absolute(g_temp, g_target)
	if error != OK:
		push_warning("Kayıt tamamlanamadı: " + str(error))
		## Geri alma: geçici dosya taşınamadıysa .bak'ı geri yükle
		if FileAccess.file_exists(path + ".bak") and not FileAccess.file_exists(path):
			var restore_err := DirAccess.rename_absolute(g_bak, g_target)
			if restore_err != OK:
				push_error("Kayıt yedeği geri yüklenemedi (%d): %s" % [restore_err, path + ".bak"])
		if FileAccess.file_exists(temp_path):
			DirAccess.remove_absolute(g_temp)
		return false

	## Doğrula: yazılan dosya geri okunabiliyor mu
	var verify: Variant = _read_save(path)
	if verify == null:
		push_warning("Kayıt doğrulanamadı — geri alınıyor")
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(g_target)
			DirAccess.rename_absolute(g_bak, g_target)
		return false

	## Başarılı doğrulama sonrası geçici .bak yedeğini temizle
	if FileAccess.file_exists(path + ".bak"):
		DirAccess.remove_absolute(g_bak)

	return true


## Geçici dosya geri okunur ve beklenen save_serial'ı taşıyorsa true.
func _temp_matches(temp_path: String, serial: int) -> bool:
	var parsed: Variant = _read_save(temp_path)
	return parsed is Dictionary and _serial_of(parsed) == serial


## Test/temizlik: committed + resume ve hepsinin .prev/.bak/.tmp dosyaları.
func delete_all_save_files() -> void:
	for base in [SAVE_PATH, resume_path()]:
		for suffix in ["", ".bak", ".prev", ".tmp"]:
			if FileAccess.file_exists(base + suffix):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))


func consume_fresh_start() -> bool:
	var v := fresh_start_pending
	fresh_start_pending = false
	return v


## Ana Menüye Dön: kaydedilmemiş ilerleme (resume) atılır; Devam Et committed kaydı yükler.
func discard_resume() -> void:
	reset_all_runtime_state()
	_delete_resume_files()


func _delete_resume_files() -> void:
	var rp := resume_path()
	for suffix in ["", ".bak", ".prev", ".tmp"]:
		if FileAccess.file_exists(rp + suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(rp + suffix))


func _serial_of(data: Variant) -> int:
	return _int_of((data as Dictionary).get("save_serial", 0)) if data is Dictionary else 0


## Elle düzenlenmiş/bozuk kayıtta beklenmeyen tip (dizi, sözlük, null) çökme yerine varsayılana düşer.
func _int_of(v: Variant, fallback: int = 0) -> int:
	match typeof(v):
		TYPE_INT:
			return v
		TYPE_BOOL:
			return int(v)
		TYPE_FLOAT:
			return int(v) if is_finite(v) else fallback
		TYPE_STRING:
			return int(float(v)) if (v as String).is_valid_float() else fallback
	return fallback


func _float_of(v: Variant, fallback: float = 0.0) -> float:
	match typeof(v):
		TYPE_INT, TYPE_BOOL:
			return float(v)
		TYPE_FLOAT:
			return v if is_finite(v) else fallback
		TYPE_STRING:
			return float(v) if (v as String).is_valid_float() else fallback
	return fallback


## d[key] varsa ve beklenen kapsayıcı tipinde değilse boş kapsayıcıyla değiştirir.
func _coerce_container(d: Dictionary, key: String, want_array: bool) -> void:
	if not d.has(key):
		return
	if want_array and not d[key] is Array:
		d[key] = []
	elif not want_array and not d[key] is Dictionary:
		d[key] = {}


## Ana dosya bozuksa .bak, sonra .prev denenir. Hiçbiri yoksa null.
func _read_with_fallback(path: String) -> Variant:
	var parsed: Variant = _read_save(path)
	if parsed != null:
		return parsed
	if not (FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak") or FileAccess.file_exists(path + ".prev")):
		return null
	parsed = _read_save(path + ".bak")
	if parsed == null:
		parsed = _read_save(path + ".prev")
	if parsed != null:
		_fell_back = true
	return parsed


## Okunamayan/bozuk dosyada null döner.
func _read_save(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		return null
	var parsed: Variant = json.data
	if typeof(parsed) != TYPE_DICTIONARY or not (parsed as Dictionary).has("player_progress_knowledge"):
		return null
	return parsed


## Devam Et: has_save ile aynı seçici (select_save_candidate) — committed/resume ve yedekleri arasından en yüksek serial.
func load_game(apply_room: bool = true) -> bool:
	var pick := select_save_candidate()
	if pick.is_empty():
		return false
	_fell_back = bool(pick["fell_back"])
	_warn_if_fell_back()
	return _apply_data(pick["data"], apply_room, pick["kind"] == "resume")


## Lanet geri yüklemesi: yalnız committed kaydı yükler; resume dosyası silinir (Devam Et eski durumu diriltmesin).
func load_committed(apply_room: bool = true) -> bool:
	_fell_back = false
	var parsed: Variant = _read_with_fallback(SAVE_PATH)
	if parsed == null:
		return false
	_warn_if_fell_back()
	_delete_resume_files()
	return _apply_data(parsed, apply_room)


func _warn_if_fell_back() -> void:
	if _fell_back:
		push_warning("Kayıt bozuk — önceki yedek yüklendi")
		_fell_back = false


func _apply_data(data: Dictionary, apply_room: bool, from_resume: bool = false) -> bool:
	## Devam dosyası göçmüş olsa bile eski mühür hâlâ emekli odada olabilir.
	_pending_retired_commit_sync = from_resume
	_pending_resume = false
	applying_save = true
	GameState.player_progress_knowledge = _deserialize_progress(data.get("player_progress_knowledge", null))
	GameState.world_memory_state = _deserialize_world(data.get("world_memory_state", {}))
	GameState.character_current_life_knowledge = _deserialize_life(data.get("character_current_life_knowledge", {}))
	GameState.session_loaded_from_save = true
	GameState.story_flags = _deserialize_story_flags(data.get("story_flags", {}))
	GameState.discovered_seals = _deserialize_seals(data.get("discovered_seals", null))
	## Sayaç yalnız artar: load_committed (lanet geri yüklemesi) eski dosyadaki düşük değerle sıfırlamasın.
	GameState.possession_count = maxi(GameState.possession_count, _int_of(data.get("possession_count", 0)))
	var ver := _int_of(data.get("version", 0))
	if ver > 0 and ver < SAVE_VERSION:
		if ver < 5:
			_migrate_to_v5_puzzles()
		if ver < 6:
			_migrate_to_v6_story_flags()
	elif ver > SAVE_VERSION:
		push_warning("Save version newer than game (%d > %d) — loading best-effort" % [ver, SAVE_VERSION])
	GameState.hearts = clampi(_int_of(data.get("hearts", GameState.max_hearts), GameState.max_hearts), 1, GameState.max_hearts)
	GameState.hearts_changed.emit(GameState.hearts, GameState.max_hearts)
	_restore_curse(data)
	_migrate_retired_rooms()
	_migrate_soul_slash_for_late_rooms()
	_migrate_shelf_order_for_late_rooms()
	_migrate_side_room_puzzles_for_late_rooms()
	_migrate_shadow_dash_for_late_rooms()
	_migrate_trust_flags_v118()
	PuzzleManager.reset_live_for_load()
	PuzzleManager.sync_from_world()
	if RoomManager.has_room(&"awakening"):
		sync_retired_commit()
	game_loaded.emit()
	applying_save = false
	if apply_room:
		CorpseManager.rebuild_world_corpses()
	GameState.knowledge_changed.emit(&"world")
	return true


## Paket B göçü (47 → 36 oda): emekli oda id'leri sessizce yerine geçen odaya yönlenir
## (RoomManager.RETIRED_ROOM_FALLBACK). Konum/checkpoint, oda kurulunca yeni odanın varsayılanına çekilir.
## Idempotent: emekli id kalmayınca hiçbir şey değiştirmez.
func _migrate_retired_rooms() -> void:
	var life := GameState.character_current_life_knowledge
	var raw_room := StringName(str(life.get("room", "")))
	var raw_cp := StringName(str(life.get("checkpoint_room", "")))
	var raw_visited: Variant = GameState.player_progress_knowledge.get("rooms_visited", null)
	var came_from_cistern := raw_room == &"decay_cistern" or raw_cp == &"decay_cistern" \
		or (raw_visited is Array and ((raw_visited as Array).has("decay_cistern") or (raw_visited as Array).has(&"decay_cistern")))
	var room_retired := RoomManager.is_retired_room(raw_room)
	var cp_rid := raw_cp
	var cp_retired := cp_rid != &"" and RoomManager.is_retired_room(cp_rid)
	if room_retired:
		life["room"] = RoomManager.resolve_room_id(raw_room)
	if cp_retired:
		life["checkpoint_room"] = RoomManager.resolve_room_id(cp_rid)
	if came_from_cistern:
		var pz: Variant = GameState.world_memory_state.get("puzzles", null)
		if pz is Dictionary:
			(pz as Dictionary)["decay_weight_latch"] = true
			(pz as Dictionary)["decay_weight_corpse"] = true
	if room_retired or cp_retired:
		## Diskteki eski mühür hâlâ emekli odayı gösteriyor (W1B committed-sync).
		_pending_retired_commit_sync = true
	if room_retired:
		## Konum emekli odaya aitti: oda kurulunca hedefin varsayılanına çekilir (RoomManager.apply_initial_room).
		life["spawn_id"] = &"default"
		life["retired_room_migrated"] = true
	elif cp_retired:
		## Karma kayıt (aktif oda + emekli checkpoint): oyuncu konumu/spawn korunur; yalnız checkpoint
		## koordinatı hedef aktif odanın varsayılanına çekilir. apply_initial_room checkpoint_room'u ezmesin.
		life["retired_checkpoint_migrated"] = true
		_apply_retired_checkpoint_default()
	_migrate_retired_world_memory()
	var resume: Variant = life.get("resume", null)
	if resume is Dictionary and RoomManager.is_retired_room(str((resume as Dictionary).get("room", ""))):
		life.erase("resume")
	var visited: Variant = GameState.player_progress_knowledge.get("rooms_visited", null)
	if visited is Array:
		var out: Array = []
		for v in string_array(visited):
			var r := String(RoomManager.resolve_room_id(StringName(String(v))))
			if not out.has(r):
				out.append(r)
		GameState.player_progress_knowledge["rooms_visited"] = out
	var seals: Array[StringName] = [&"awakening"]
	for id in GameState.discovered_seals:
		if RoomManager.is_retired_room(id):
			continue
		if RoomManager.ROOM_ORDER.has(String(id)) and not seals.has(id):
			seals.append(id)
	GameState.discovered_seals = seals


## Karma kayıt: checkpoint koordinatını hedef aktif odanın varsayılanına çeker. Oda henüz kayıtlı
## değilse bayrak kalır; RoomManager.apply_initial_room → sync_retired_commit tekrar dener. Idempotent.
func _apply_retired_checkpoint_default() -> void:
	var life := GameState.character_current_life_knowledge
	if not bool(life.get("retired_checkpoint_migrated", false)):
		return
	var room := RoomManager.resolve_room_id(StringName(str(life.get("checkpoint_room", ""))))
	if not RoomManager.has_room(room):
		return
	life.erase("retired_checkpoint_migrated")
	life["checkpoint_room"] = room
	life["checkpoint"] = RoomManager.get_room_default_checkpoint(room)


## Emekli odalarda kalan cesetler izlere dönüşür (MAX_CORPSES yuvasını kilitlemesinler);
## emekli odadaki izler hedef aktif odaya taşınır. Eski koordinat anlamsız: hedefin checkpoint'i
## çevresine dizilir (oda henüz kayıtlı değilse varsayılan checkpoint). Idempotent.
func _migrate_retired_world_memory() -> void:
	var world := GameState.world_memory_state
	var corpses: Variant = world.get("corpses", [])
	var traces: Variant = world.get("traces", [])
	if not corpses is Array or not traces is Array:
		return
	var kept: Array = []
	var per_room: Dictionary = {}
	var changed := false
	for t in traces:
		if t is Dictionary and RoomManager.is_retired_room(str((t as Dictionary).get("room", ""))):
			var target := RoomManager.resolve_room_id(StringName(str(t.get("room", ""))))
			t["room"] = String(target)
			t["position"] = _retired_trace_pos(target, per_room)
			changed = true
	for c in corpses:
		if not (c is Dictionary) or not RoomManager.is_retired_room(str((c as Dictionary).get("room", ""))):
			kept.append(c)
			continue
		var target := RoomManager.resolve_room_id(StringName(str(c.get("room", ""))))
		var n: int = (traces as Array).size() % 3
		var kind := "flower" if n == 0 else ("silhouette" if n == 1 else "stain")
		(traces as Array).append({
			"kind": kind,
			"from_corpse": c.get("id", ""),
			"position": _retired_trace_pos(target, per_room),
			"room": String(target),
			"migrated_from_retired": true,
		})
		changed = true
	if changed:
		corpses.clear()
		corpses.append_array(kept)


func _retired_trace_pos(target: StringName, per_room: Dictionary) -> Dictionary:
	var i := int(per_room.get(target, 0))
	per_room[target] = i + 1
	var cp := RoomManager.get_room_default_checkpoint(target)
	var dx := 28.0 + 22.0 * float(i)
	return {"x": cp.x + (dx if i % 2 == 0 else -dx), "y": cp.y}


## İlk açılışta odalar yüklemeden sonra kaydolur. Yalnız eski mührün konumunu
## düzelt; daha yeni devam dosyasını mühürleme veya sıralamasını değiştirme.
func sync_retired_commit(force_check: bool = false) -> void:
	_apply_retired_checkpoint_default()
	if not _pending_retired_commit_sync and not force_check:
		return
	_pending_retired_commit_sync = false
	var data: Variant = _read_save(SAVE_PATH)
	if not data is Dictionary or force_fail_for_test:
		return
	var life: Variant = data.get("character_current_life_knowledge")
	if not life is Dictionary:
		return
	var room := StringName(str(life.get("checkpoint_room", life.get("room", ""))))
	if not RoomManager.is_retired_room(room) and not RoomManager.is_retired_room(str(life.get("room", ""))):
		return
	room = RoomManager.resolve_room_id(room)
	if not RoomManager.has_room(room):
		return
	## Salt okunur bir mührü, dizine yazma izni olsa bile yeniden adlandırıp değiştirme.
	var writable := FileAccess.open(SAVE_PATH, FileAccess.READ_WRITE)
	if writable == null:
		return
	writable.close()
	var cp := RoomManager.get_room_default_checkpoint(room)
	life["room"] = String(room)
	life["checkpoint_room"] = String(room)
	life["checkpoint"] = {"x": cp.x, "y": cp.y}
	life["spawn_id"] = "checkpoint"
	life.erase("resume")
	life.erase("retired_room_migrated")
	_write_atomic(SAVE_PATH, data, true)


## Kaydın ulaştığı en ileri derinlik: şimdiki oda ve ziyaret edilmiş odalar. İleri gidip geri yürüyen eski
## kayıt da göç alsın diye yalnız bulunulan odaya bakılmaz. Bilinmeyen oda -1 sayılır.
func _deepest_progress() -> int:
	var life := GameState.character_current_life_knowledge
	var deepest := RoomManager.progress_depth(str(life.get("room", life.get("checkpoint_room", ""))))
	for v in string_array(GameState.player_progress_knowledge.get("rooms_visited", null)):
		deepest = maxi(deepest, RoomManager.progress_depth(String(v)))
	return deepest


## Faz 3 göçü: Ruh Kesimi artık deney hücrelerinden önce verilir. Eski kayıt library_forbidden_wing'den
## sonraki bir odadaysa ve yetenek yoksa ver (yoksa kilitlenirdi).
func _migrate_soul_slash_for_late_rooms() -> void:
	if bool(GameState.player_progress_knowledge.get("ability_soul_slash", false)):
		return
	if _deepest_progress() > RoomManager.progress_depth("library_forbidden_wing"):
		GameState.player_progress_knowledge["ability_soul_slash"] = true


## Faz 3 göçü: Yasak Kanat kapısı artık library_shelf_order ister (eskiden library_page_order). Eski kayıt
## üst raflardan sonraki bir odadaysa ve raf sırası kayıtlı değilse çözülmüş say (yoksa geri dönüşte kapı kilitli kalırdı).
func _migrate_shelf_order_for_late_rooms() -> void:
	var puzzles: Variant = GameState.world_memory_state.get("puzzles", null)
	if not (puzzles is Dictionary) or bool((puzzles as Dictionary).get("library_shelf_order", false)):
		return
	if _deepest_progress() > RoomManager.progress_depth("library_page"):
		(puzzles as Dictionary)["library_shelf_order"] = true


## Faz 3 göçü (v1.16 kayıtları): Yasak Kanat, Okuma Hücresi, Karantina, Ruh Damarları ve Gözlem Camı
## eskiden çıkmaz yan odaydı; artık ana yolda ve ileri kapıları kilitli. Kayıt bu odaların ilerisindeyse
## kapı bulmacalarını çözülmüş say (geri dönüşte kapı kilitli kalmasın). Yalnız eksikleri ekler (idempotent).
const _LATE_ROOM_SOLVED: Array = [
	["library_forbidden_wing", ["soul_seal_forbidden", "soul_seal_forbidden_2"]],
	["experiment_cells", ["experiment_cell_a", "experiment_cells_seen"]],
	["experiment_quarantine", ["experiment_quarantine_done"]],
	## Faz 4 (v1.17 kayıtları): labirent/tapınak/1927/kasa/bahçe eskiden yan odaydı, artık ana yolda.
	["mirrors_labyrinth", ["mirrors_labyrinth_crossed"]],
	["mirrors_shrine", ["mirrors_shrine_trial"]],
	["mirrors_1927", ["mirrors_1927_walk", "mirrors_1927"]],
	["core_memory_vault", ["core_vault_order"]],
	["core_bloom_garden", ["core_bloom_order"]],
	## W2B (M-P1-04): decay_cistern → decay_weight göçü / seradan geri dönüş: PathGate kapalı kalmasın.
	["decay_weight", ["decay_weight_latch", "decay_weight_corpse"]],
]


func _migrate_side_room_puzzles_for_late_rooms() -> void:
	var puzzles: Variant = GameState.world_memory_state.get("puzzles", null)
	if not (puzzles is Dictionary):
		return
	var here := _deepest_progress()
	if here < 0:
		return
	for entry in _LATE_ROOM_SOLVED:
		var depth := RoomManager.progress_depth(String(entry[0]))
		if depth >= 0 and here > depth:
			for id in entry[1]:
				(puzzles as Dictionary)[String(id)] = true


## Faz 4 göçü: Gölge Atılması artık Yansıma Tapınağı'nda (ODA 38) verilir. Kayıt bu odanın ötesine bir kez
## geçtiyse (şimdi geri yürümüş olsa da) ve yetenek yoksa ver, yoksa ilerideki perdeler kilitli kalır. Idempotent.
func _migrate_shadow_dash_for_late_rooms() -> void:
	if bool(GameState.player_progress_knowledge.get("ability_shadow_dash", false)):
		return
	if _deepest_progress() > RoomManager.progress_depth("mirrors_shrine"):
		GameState.player_progress_knowledge["ability_shadow_dash"] = true


## Faz 4 göçü: güven (trusted_keeper) yalnız bahçedeki Uzlaşma'da, truth_seen yalnız kasada yazılır.
## Yalnız `migrated_v118` işaretsiz (eski) kayıtta, bir kez çalışır; sonra geri yürüyüş bayrakları silmez.
func _migrate_trust_flags_v118() -> void:
	var prog := GameState.player_progress_knowledge
	if bool(prog.get("migrated_v118", false)):
		return
	var life := GameState.character_current_life_knowledge
	var room_id := str(life.get("room", life.get("checkpoint_room", "")))
	var here := RoomManager.progress_depth(room_id)
	prog["migrated_v118"] = true
	if here < 0:
		return
	if here < RoomManager.progress_depth("core_bloom_garden") and bool(prog.get("trusted_keeper", false)):
		prog["trusted_keeper"] = false
		GameState.get_shilda_trust_state()["reconciled"] = true
	if here < RoomManager.progress_depth("core_memory_vault"):
		prog["truth_seen"] = false


func _serialize_seals(seals: Array[StringName]) -> Array:
	var out: Array = []
	for id in seals:
		out.append(String(id))
	return out


## Eksik/bozuk alan: yalnız Uyanış mührü açık. Uyanış mührü her zaman listede.
func _deserialize_seals(raw: Variant) -> Array[StringName]:
	var out: Array[StringName] = [&"awakening"]
	if raw is Array:
		for v in raw:
			var id := StringName(String(v))
			if id != &"" and not out.has(id):
				out.append(id)
	return out


func _serialize_story_flags(flags: Dictionary) -> Dictionary:
	var out := {}
	for k in flags.keys():
		out[String(k)] = bool(flags[k])
	return out


func _deserialize_story_flags(raw: Variant) -> Dictionary:
	var out := {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	for k in (raw as Dictionary).keys():
		out[StringName(str(k))] = bool(raw[k])
	return out


## Varsayılan ilerleme + dosyadaki değerler; bozuk tipli kapsayıcılar boşaltılır (BUG-011).
func _deserialize_progress(raw: Variant) -> Dictionary:
	var base: Dictionary = _new_progress.duplicate(true)
	if typeof(raw) == TYPE_DICTIONARY:
		for k in (raw as Dictionary).keys():
			base[k] = raw[k]
	for key in ["rooms_visited", "journal_notes", "echoes_seen", "endings_seen", "lore_seen", "s_diary_pages"]:
		_coerce_container(base, key, true)
	for key in ["memory_codes", "memory_code_life", "shilda_trust", "partial_puzzles", "relics", "evidence", "memories", "nooks", "hint_visits"]:
		_coerce_container(base, key, false)
	if base.has("journal_seen") and not (base["journal_seen"] is Dictionary):
		base.erase("journal_seen") ## bozuksa yeniden "görüldü" olarak başlatılır
	if not (base.get("play_time_sec", 0.0) is float or base.get("play_time_sec", 0.0) is int):
		base["play_time_sec"] = 0.0
	## P1-5: bölge listesi her zaman String dizisi (diğer/bilinmeyen anahtarlar olduğu gibi korunur).
	if base.has("discovered_regions"):
		base["discovered_regions"] = string_array(base["discovered_regions"])
	return base


func _serialize_world(w: Dictionary) -> Dictionary:
	return w.duplicate(true)


func _deserialize_world(raw: Variant) -> Dictionary:
	var base: Dictionary = _new_world.duplicate(true)
	if typeof(raw) != TYPE_DICTIONARY:
		return base
	var w: Dictionary = raw
	for k in w.keys():
		if k == "flags":
			if w["flags"] is Dictionary:
				var flags: Dictionary = base.get("flags", {})
				flags.merge(w["flags"], true)
				base["flags"] = flags
		elif k == "puzzles":
			if w["puzzles"] is Dictionary:
				var pz: Dictionary = base.get("puzzles", {})
				if not pz is Dictionary:
					pz = {}
				for pk in w["puzzles"].keys():
					pz[String(pk)] = w["puzzles"][pk]
				base["puzzles"] = pz
		else:
			base[k] = w[k]
	if not base.has("traces"):
		base["traces"] = []
	if not base.has("flags"):
		base["flags"] = {}
	if not base.has("puzzles"):
		base["puzzles"] = {}
	## Eski kayıt göçü: ruh defteri yoksa boş başlar.
	if not base.get("souls", null) is Dictionary:
		base["souls"] = {"collected": []}
	if not (base["souls"] as Dictionary).get("collected", null) is Array:
		base["souls"]["collected"] = []
	else:
		var clean_souls: Array = []
		for sid in base["souls"]["collected"]:
			if sid is String and not (sid in clean_souls):
				clean_souls.append(sid)
		base["souls"]["collected"] = clean_souls
	## Tip korumaları (BUG-012): bozuk alanlar çökme yerine güvenli varsayılana düşer.
	for key in ["corpses", "traces", "echo_sites", "forbidden_touched"]:
		_coerce_container(base, key, true)
	_coerce_container(base, "flags", false)
	_coerce_container(base, "puzzles", false)
	var clean_corpses: Array = []
	for c in base["corpses"]:
		if c is Dictionary:
			clean_corpses.append(c)
	base["corpses"] = clean_corpses
	base["flowers_left"] = _int_of(base.get("flowers_left", 0))
	## P1-5: bölge listesi her zaman String dizisi.
	if base.has("regions_visited"):
		base["regions_visited"] = string_array(base["regions_visited"])
	return base


func _serialize_life(life: Dictionary) -> Dictionary:
	var out := life.duplicate(true)
	var cp: Variant = out.get("checkpoint", GameState.DEFAULT_CHECKPOINT)
	if cp is Vector2:
		out["checkpoint"] = {"x": cp.x, "y": cp.y}
	out["curse"] = CurseManager.curse
	out["curse_visible"] = CurseManager.visible_meter
	return out


func _deserialize_life(raw: Variant) -> Dictionary:
	var base: Dictionary = {
		"room": &"awakening",
		"checkpoint": GameState.DEFAULT_CHECKPOINT,
		"checkpoint_room": &"awakening",
		"spawn_id": &"default",
		"interacted": [],
		"dialogue_flags": {},
		"warned_hazard": false,
		"flower_in_hand": false,
	}
	if typeof(raw) != TYPE_DICTIONARY:
		return base
	var life: Dictionary = raw
	for k in life.keys():
		base[k] = life[k]
	_coerce_container(base, "interacted", true)
	_coerce_container(base, "dialogue_flags", false)
	var cp: Variant = base.get("checkpoint", GameState.DEFAULT_CHECKPOINT)
	if cp is Dictionary:
		base["checkpoint"] = Vector2(_float_of(cp.get("x", 120), 120.0), _float_of(cp.get("y", 288), 288.0))
	elif not (cp is Vector2):
		base["checkpoint"] = GameState.DEFAULT_CHECKPOINT
	## Bozuk kayıt: sonsuz/oda dışı konum oyuncuyu boşluğa doğurmasın.
	var pos: Vector2 = base["checkpoint"]
	if not pos.is_finite() or pos.x < -200.0 or pos.x > 6000.0 or pos.y < -400.0 or pos.y > 1000.0:
		base["checkpoint"] = GameState.DEFAULT_CHECKPOINT
	for key in {"room": &"awakening", "checkpoint_room": &"awakening", "spawn_id": &"default"}:
		var v: Variant = base.get(key)
		var text := String(v) if v is String or v is StringName else ""
		if text == "":
			text = "default" if key == "spawn_id" else "awakening"
		base[key] = StringName(text)
	return base


func _restore_curse(data: Dictionary) -> void:
	var life := GameState.character_current_life_knowledge
	var value := _float_of(data.get("curse", life.get("curse", 0.0)))
	var shown: Variant = life.get("curse_visible", GameState.player_progress_knowledge.get("curse_indicator_seen", false))
	CurseManager.visible_meter = (shown is bool and shown) or value > 0.0
	CurseManager.restore_curse(value)
	sync_curse_feedback()


## Normal oyun içindeki yumuşak geçiş yüklemede eski kaydı göstermesin.
## İlk açılışta CurseVfx ancak Main'in çocukları kurulduğunda mevcut.
func sync_curse_feedback() -> void:
	for vfx in get_tree().get_nodes_in_group("curse_vfx"):
		vfx._shown = CurseManager.curse
		vfx._vig_smooth = vfx._band_intensity(CurseManager.curse)
		vfx.seal.visible = CurseManager.visible_meter
	if AudioManager._enabled:
		AudioManager._curse_db = AudioManager._curse_target_db
		AudioManager._update_curse_layer(0.0)


func _migrate_to_v5_puzzles() -> void:
	var pz: Dictionary = GameState.world_memory_state.get("puzzles", {})
	if not pz is Dictionary:
		pz = {}
		GameState.world_memory_state["puzzles"] = pz
	if bool(GameState.get_world_flag(&"awakening_door_opened", false)):
		pz["awakening_weight"] = true
	if bool(GameState.get_world_flag(&"awakening_crystal_cracked", false)):
		pz["awakening_memory_code"] = true


## v6: hikâye bayrakları eski durumdan en iyi çabayla türetilir; kaynak yoksa bayrak kurulmaz.
func _migrate_to_v6_story_flags() -> void:
	var pk: Dictionary = GameState.player_progress_knowledge
	var visited: Array = pk.get("rooms_visited", [])
	var corpses: Variant = GameState.world_memory_state.get("corpses", [])
	if GameState.is_shilda_named():
		_derive_flag(&"shilda_name_known")
	if int(pk.get("deaths", 0)) > 0 or (corpses is Array and not (corpses as Array).is_empty()):
		_derive_flag(&"first_death_completed")
	if visited.has("core_threshold"):
		_derive_flag(&"core_access_granted")
	var pz: Variant = GameState.world_memory_state.get("puzzles", {})
	if pz is Dictionary and (bool(pz.get("awakening_weight", false)) or bool(pz.get("awakening_memory_code", false))):
		_derive_flag(&"intro_completed")
	## Uyanış ve Kırık Geçit'in ötesine geçmiş eski kayıt: giriş + gölge/uyarı sahneleri yaşanmış sayılır.
	var past_start := false
	for rid in visited:
		if String(rid) != "awakening" and String(rid) != "awakening_passage":
			past_start = true
	if past_start or bool(pk.get("awakening_mystery_seen", false)) or bool(pk.get("pocket_watch_seen", false)):
		_derive_flag(&"intro_completed")
	if past_start:
		_derive_flag(&"first_shadow_seen")
		_derive_flag(&"first_warning_heard")
	if bool(pk.get("first_corpse_line_seen", false)):
		_derive_flag(&"first_corpse_discovered")
	var seen: Array = pk.get("lore_seen", [])
	if seen.has("crypt_ledger"):
		_derive_flag(&"dimension_origin_discovered")
	## Shilda'nın "hatırlamayı seçtim" itirafı experiment_authority sahnesinde yaşanır (crypt_ledger tek başına yetmez).
	if pz is Dictionary and bool(pz.get("experiment_authority", false)):
		_derive_flag(&"shilda_past_discovered")


func _derive_flag(id: StringName) -> void:
	if not GameState.story_flags.has(id):
		GameState.story_flags[id] = true
