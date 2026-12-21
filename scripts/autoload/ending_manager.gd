extends Node
## Tek final: BÖLÜM I SONU. Mühür kırılır, Shilda insan formuna döner, X belirir (FinalSequence).
## Seçim/ölüm finali yok; Shilda öldürülemez. Dizi bitince giriş kilidi kalmaz.

signal ending_reached(ending_id: StringName)

enum Ending { NONE, PART_ONE }

var current: Ending = Ending.NONE
## Son tetiklenen final — dizi sonrası current sıfırlansa da smoke/UI doğrulayabilsin.
var last_ending: Ending = Ending.NONE
var _locked: bool = false
var _generation := 0


## Final için: çekirdek mührü çözülmüş, iki mühür parçası toplanmış, Ruh Kesimi açık.
func can_begin_final() -> bool:
	return PuzzleManager.is_solved(&"core_seal") and has_both_shards() and has_soul_slash()


## Ruh Kesimi (mührü kıran güç). Oyuncu henüz yoksa world flag'e bakılır.
func has_soul_slash() -> bool:
	return bool(GameState.player_progress_knowledge.get("ability_soul_slash", false))


## İki mühür parçası (Yasak Kanat + Ayna Tapınağı) çekirdek mührü için gerekir.
func has_both_shards() -> bool:
	return bool(GameState.get_world_flag(&"seal_shard_1", false)) and bool(GameState.get_world_flag(&"seal_shard_2", false))


func prep_status() -> Dictionary:
	return {
		"weight": PuzzleManager.is_solved(&"awakening_corpse_plate") or PuzzleManager.is_solved(&"awakening_weight"),
		"code": PuzzleManager.is_solved(&"awakening_passage_rings") or PuzzleManager.is_solved(&"awakening_memory_code"),
		"echo": bool(GameState.player_progress_knowledge.get("echoes_seen", []).size() > 0),
		"trusted": bool(GameState.player_progress_knowledge.get("trusted_keeper", false)),
		"truth": bool(GameState.player_progress_knowledge.get("truth_seen", false)),
		"shards": has_both_shards(),
		"slash": has_soul_slash(),
		"choice": explicit_final_choice(),
		"keeper_strikes": int(GameState.get_world_flag(&"keeper_strikes", 0)),
	}


## Bahçedeki açık seçim (core_bloom_garden) yazıldı mı? null = seçim yapılmadı.
func explicit_final_choice() -> Variant:
	var v: Variant = GameState.get_world_flag(&"final_choice_together", null)
	return v if v is bool else null


## Final kapanış varyantı. Önce oyuncunun bahçedeki açık seçimi (final_choice_together) okunur;
## yoksa eski kural: Shilda'ya güven ve gerçeği görme ikisi de varsa birlikte, yoksa ayrı.
## Yanlışlıkla vuruş açık seçimi silmez (geri bildirim CurseManager fısıltısıyla verilir).
func final_variant() -> StringName:
	var choice: Variant = explicit_final_choice()
	if choice != null:
		return &"together" if bool(choice) else &"apart"
	var st: Dictionary = prep_status()
	return &"together" if bool(st["trusted"]) and bool(st["truth"]) else &"apart"


func reset_for_smoke() -> void:
	_generation += 1
	_locked = false
	current = Ending.NONE
	last_ending = Ending.NONE
	UiGate.set_ending(false)
	## M-P0-04: yarım kalan FinalSequence coroutine'i iptal (freed sahneye add_child yok).
	FinalSequence.abort_active()


## Tek final. FinalSequence sahneyi oynatır; bitince kilit açılır (return_to_title sahneyi zaten yeniler).
func trigger(ending: Ending, fast: bool = false) -> void:
	## M-P0-04: ölüm animasyonu veya ele geçirme sırasında final başlamaz.
	if _locked or ending == Ending.NONE or DeathManager.is_dying or CurseManager.possessing:
		return
	var generation := _generation
	_locked = true
	current = ending
	last_ending = ending
	## Final diyalogları arasında oynanış girdisini ve HUD'u kapalı tut.
	UiGate.set_ending(true)
	var id: StringName = &"part_one"
	var seen: Array = GameState.player_progress_knowledge["endings_seen"]
	if not seen.has(String(id)):
		seen.append(String(id))
	ending_reached.emit(id)
	if generation != _generation:
		return
	await FinalSequence.new().play(get_tree(), fast)
	if generation != _generation:
		return
	_locked = false
	current = Ending.NONE
	UiGate.set_ending(false)
