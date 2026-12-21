class_name CampaignObjectives
extends RefCounted
## HUD hedef metinleri — `GameState.get_current_objective()` ve oda kimliğiyle eşleşir.
## Kaynak: docs/specs/CANON_SPINE_2026.md §4.3 (31 oda — Dalga 2A, ≤70 karakter, cevapsız).
## Kural: kod/sıra/doğru nesne söylenmez; isimden önce Shilda yok; Shilda'ya "Gölge" denmez.

const MAX_LEN := 70
const FALLBACK := "Çevredeki kayıtları incele, sağdaki geçitten ilerle."

## Dinamik dalı olan odalar (awakening, awakening_s_room, core)
## objective_for_room içinde çözülür; buradaki metin onların varsayılan dalıdır.
const _BY_ROOM: Dictionary = {
	"awakening": "Sağdaki kapı kilitli. Yerdeki plakaya bir ağırlık bul.",
	"awakening_s_room": "Duvardaki izlere bak; raftaki S.'nin defterini aç.",
	"awakening_balcony": "Balkon ortadan çökmüş. Karşıya geçecek bir köprü kur.",
	"awakening_passage": "Yarıktaki sesi dinle; halkalar belli bir sıra istiyor.",
	"awakening_vigil": "Silüetle konuş, ardından sağdaki geçitten ilerle.",
	"decay_vines": "Sarmaşık kılıçla kesilmiyor. Çiçeğin ne yaktığına bak.",
	"decay_weight": "Kapı iki ağırlık istiyor. Taş yetmezse başka bir yol bul.",
	"decay_greenhouse": "Camdaki notu oku; sera mührü tek bir saksıya bağlı.",
	"decay_shilda_wall": "Bulutu aş; çatlak duvarı yıkacak daha sert bir darbe gerek.",
	"decay_garden": "Kırmızı çiçeğe bak ve Shilda ile konuş; arşiv kapısı onda.",
	"library_hall": "Arşivciyi dinle; rafları söylediği sırayla çek.",
	"library_witness": "Üç tanığı dinle; rakamları verdikleri sırayla gir.",
	"library_clockroom": "Duvar saatlerine bak; kadranları doğru sıraya ayarla.",
	"library_page": "Dağılmış kayıtları olayların oluş sırasına diz.",
	"library_forbidden_wing": "Havadaki kesiği al ve kanadın mühürlerini aç.",
	"experiment_cells": "Hücre kapısını ağırlıkla aç; içerideki dosyayı oku.",
	"experiment_intake": "Kabul kaydını oku; ağırlık taşını terazi plakasına it.",
	"experiment_circuit": "Plakayı yankına bırak; sen sağdaki Yankı Kolu'nu çek.",
	"experiment_authority": "Masadaki yetki dosyasını oku; yetki mührünü aç.",
	"experiment_quarantine": "Kırmızı sisi bedeninle aş; raftaki raporu al.",
	"mirrors_reverse": "Aynada yönler ters. Kırmızı şeritlere basmadan sağa ulaş.",
	"mirrors_gallery": "Ortadaki mührü kes; taşı sağdaki plakaya it.",
	"mirrors_unbroken": "Yansımanın yolundan git, sonra Shilda ile yüzleş.",
	"mirrors_labyrinth": "Sağlam taşı sahtesinden ayır; son boşluğu bedeninle kapat.",
	"mirrors_shrine": "Sunaktaki gücü al, perdeleri geç; mühür parçası içeride.",
	"mirrors_1927": "Silüetin peşinden yürü ve sondaki kaydı izle.",
	"core_threshold": "Bulutu cesetlerinle aş; düşüşlerin seni korur.",
	"core_seal_chamber": "Üç bağı Ruh Kesimi ile kes.",
	"core_memory_vault": "Kristalleri olayların sırasına göre uyandır.",
	"core_bloom_garden": "Perdeyi geç; çiçeklerin arasında Shilda ile konuş.",
	"core": "Çekirdek Kristali'ne dokun ve son dalgayı durdur.",
}

## Dinamik dal metinleri (§4.3).
const AWAKENING_AFTER_DEATH := "Bedenin hâlâ yerde. Onu kapıyı açmak için kullan."
const S_ROOM_COMPLETED := "Defter seni bekliyor. Bu kez son sayfayı da oku."
const CORE_COMPLETED := "Çekirdek sustu. Kalan odalar ve ruhlar hâlâ yerinde."


static func get_objective(room_id: String) -> String:
	return objective_for_room(room_id)


## Yalnız hedef metni (oda adı öneki yok — oda adı HUD başlığında).
static func objective_for_room(room_id: String) -> String:
	match room_id:
		"awakening":
			var pz: Variant = GameState.world_memory_state.get("puzzles", {})
			if (pz is Dictionary and (bool((pz as Dictionary).get("awakening_corpse_plate", false)) or bool((pz as Dictionary).get("awakening_weight", false)))) \
					or bool(GameState.get_world_flag(&"awakening_door_opened", false)):
				return ""
			if int(GameState.player_progress_knowledge.get("deaths", 0)) >= 1:
				return AWAKENING_AFTER_DEATH
		"awakening_s_room":
			if GameState.has_story_flag(&"game_completed"):
				return S_ROOM_COMPLETED
		"core":
			if GameState.has_story_flag(&"game_completed"):
				return CORE_COMPLETED
	var raw := String(_BY_ROOM.get(room_id, FALLBACK))
	## Güvenlik: isim öğrenilmeden HUD'da Shilda adı görünmez ("Gölge" değil, silüet).
	if not GameState.is_shilda_named() and raw.contains("Shilda"):
		raw = raw.replace("Shilda ile", "silüetle").replace("Shilda", "silüet")
	return raw


## Audit/test yardımcısı: her oda ve her dal metni (31 oda + dinamik dallar).
static func all_objective_texts() -> PackedStringArray:
	var out := PackedStringArray()
	for k in _BY_ROOM:
		out.append(String(_BY_ROOM[k]))
	out.append_array([AWAKENING_AFTER_DEATH, S_ROOM_COMPLETED, CORE_COMPLETED])
	return out
