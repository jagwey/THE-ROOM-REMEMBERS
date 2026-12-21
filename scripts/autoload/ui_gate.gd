extends Node
## Modal öncelik: final > mühür paneli > günlük > hikâye > normal.
## Oynanış mantığı durur; görsel animasyonlar sürmeli (tree.paused KULLANMA).

enum Layer { NONE = 0, STORY = 1, JOURNAL = 2, SEAL = 3, ENDING = 4, DEATH = 5, CUTSCENE = 6, TITLE = 7, PAUSE_MENU = 8 }

signal gate_changed(layer: Layer)

var _story: bool = false
var _journal: bool = false
var _seal: bool = false
var _ending: bool = false
var _title: bool = false
var _pause_menu: bool = false
## Referans sayacı — iç içe kaynaklar birbirinin kilidini düşürmesin.
var _pause_refs: Dictionary = {} # StringName -> bool
## Kaynak anahtarlı ara sahne kilitleri (push_cutscene / pop_cutscene). Eski set_cutscene(bool)
## yalnız "legacy" anahtarını yönetir; başka bir kaynağın kilidini asla düşüremez (FA2-010).
var _cutscene_sources: Dictionary = {} # StringName -> true
const LEGACY_CUTSCENE := &"legacy"
## Son yayılan katman: türetilmiş kilitler (ele geçirilme, final) değişince sinyal kaçmasın.
var _last_layer: int = -1


func _ready() -> void:
	## Ölüm katmanı DeathManager.is_dying'den okunur; bayrak değişince de sinyal ver.
	## Yoksa HUD ölümde gizlediği dokunmatik düğmeleri dirilişte geri açmıyordu.
	_connect_death.call_deferred()


func _process(_delta: float) -> void:
	## Türetilmiş kilitler (CurseManager.possessing, FinalSequence.is_running) sessizce değişebilir
	## (ör. reset_for_new_life). Katman değiştiyse dinleyiciler bayat kalmasın.
	if int(current_layer()) != _last_layer:
		_emit()


func _connect_death() -> void:
	if not DeathManager.phase_changed.is_connected(_on_death_phase):
		DeathManager.phase_changed.connect(_on_death_phase)
	if not CurseManager.possession_started.is_connected(_emit):
		CurseManager.possession_started.connect(_emit)
	if not CurseManager.possession_finished.is_connected(_emit):
		CurseManager.possession_finished.connect(_emit)


func _on_death_phase(_p: int) -> void:
	if DeathManager.is_dying:
		MobileInputManager.clear_held_inputs()
	_emit()


func current_layer() -> Layer:
	if DeathManager.is_dying:
		return Layer.DEATH
	if _title:
		return Layer.TITLE
	if _pause_menu:
		return Layer.PAUSE_MENU
	if _cutscene_active():
		return Layer.CUTSCENE
	if _ending_active():
		## Final satırları (DialogueManager.say → STORY) ilerletilebilir kalsın; satır arası
		## boşlukta ENDING girdiyi/HUD'u kapalı tutar (FA2-020 HUD parlaması).
		return Layer.STORY if _story else Layer.ENDING
	if _seal:
		return Layer.SEAL
	if _journal:
		return Layer.JOURNAL
	if _story:
		return Layer.STORY
	return Layer.NONE


func set_story(active: bool) -> void:
	_set_flag(&"story", active, func(v): _story = v)


func set_journal(active: bool) -> void:
	_set_flag(&"journal", active, func(v): _journal = v)


func set_seal(active: bool) -> void:
	_set_flag(&"seal", active, func(v): _seal = v)


func set_ending(active: bool) -> void:
	_set_flag(&"ending", active, func(v): _ending = v)


func set_title(active: bool) -> void:
	_set_flag(&"title", active, func(v): _title = v)


func set_pause_menu(active: bool) -> void:
	_set_flag(&"pause_menu", active, func(v): _pause_menu = v)
	DeathManager.release_time_scale()


## Göz açma vb. kısa sinematik: girdi, HUD ve diyalog ilerletme kapalı.
## Geriye uyumlu: yalnız "legacy" kaynağını açar/kapatır. Ele geçirilme sürerken
## (CurseManager.possessing) ara sahne kilidi türetilmiş olarak açık kalır; kapı/hızlı seyahat
## set_cutscene(false) çağrısı onu düşüremez (FA2-010).
func set_cutscene(active: bool) -> void:
	if active:
		push_cutscene(LEGACY_CUTSCENE)
	else:
		pop_cutscene(LEGACY_CUTSCENE)


## Kaynak anahtarlı ara sahne kilidi: her kaynak yalnız kendi kilidini kaldırır.
func push_cutscene(source: StringName) -> void:
	if _cutscene_sources.has(source):
		return
	var was_locked := not _cutscene_sources.is_empty()
	_cutscene_sources[source] = true
	if not was_locked:
		MobileInputManager.clear_held_inputs()
	_emit()


func pop_cutscene(source: StringName) -> void:
	if not _cutscene_sources.has(source):
		return
	_cutscene_sources.erase(source)
	_emit()


## Yalnız oturum sıfırlanırken bütün kaynakları birlikte bırak.
func clear_all_cutscenes() -> void:
	_cutscene_sources.clear()
	_emit()


func has_cutscene_source(source: StringName) -> bool:
	return _cutscene_sources.has(source)


func has_other_cutscene(source: StringName) -> bool:
	return CurseManager.possessing or _cutscene_sources.size() > int(has_cutscene_source(source))


func is_cutscene() -> bool:
	return _cutscene_active()


## Ele geçirilme sekansı kendi başına ara sahne kilidi sayılır (kaynak: CurseManager.possessing).
func _cutscene_active() -> bool:
	return not _cutscene_sources.is_empty() or CurseManager.possessing


## Final: EndingManager bayrağı ya da FinalSequence koşuyor.
func _ending_active() -> bool:
	return _ending or FinalSequence.is_running


func is_ending() -> bool:
	return _ending_active()


func _set_flag(key: StringName, active: bool, apply: Callable) -> void:
	var was := bool(_pause_refs.get(key, false))
	if was == active:
		return
	_pause_refs[key] = active
	apply.call(active)
	if active:
		MobileInputManager.clear_held_inputs()
	_emit()


func blocks_gameplay_input() -> bool:
	return current_layer() != Layer.NONE


func blocks_movement() -> bool:
	return blocks_gameplay_input()


func blocks_combat() -> bool:
	return blocks_gameplay_input()


func blocks_dialogue_advance() -> bool:
	## Günlük / mühür / final açıkken alttaki hikâye diyaloğu ilerletilmez.
	var layer := current_layer()
	return layer == Layer.JOURNAL or layer == Layer.SEAL or layer == Layer.ENDING or layer == Layer.CUTSCENE or layer == Layer.TITLE or layer == Layer.PAUSE_MENU


func pauses_world_threats() -> bool:
	## Hikâye dahil tüm modallarda tehlike/timer/düşman mantığı dursun.
	return current_layer() != Layer.NONE


func allows_story_continue() -> bool:
	return current_layer() == Layer.STORY


func _emit() -> void:
	var layer := current_layer()
	_last_layer = int(layer)
	gate_changed.emit(layer)
