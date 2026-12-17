class_name CampaignObjectives
extends RefCounted
## HUD hedef metinleri — `GameState.get_current_objective()` ve oda kimliğiyle eşleşir.
## Kaynak: docs/specs/CANON_SPINE_2026.md §4.3 (31 oda — Dalga 2A, ≤70 karakter, cevapsız).
## Kural: kod/sıra/doğru nesne söylenmez; isimden önce Shilda yok; Shilda'ya "Gölge" denmez.

const MAX_LEN := 70
const FALLBACK := "Kayıtları incele; sağdaki geçidi takip et."

## Dinamik dalı olan odalar (awakening, awakening_s_room, core)
## objective_for_room içinde çözülür; buradaki metin onların varsayılan dalıdır.
const _BY_ROOM: Dictionary = {
	"awakening": "Sağdaki kapı kapalı; plakayı tutacak bir ağırlık ara.",
	"awakening_s_room": "Duvardaki izleri oku; raftaki S.'nin defterini aç.",
	"awakening_balcony": "Balkonun ortası çökmüş. Karşıya bir köprü kur.",
	"awakening_passage": "Yarıktaki sesi dinle; halkalar bir sıra bekliyor.",
	"awakening_vigil": "Siluetle konuş, sonra sağdaki geçitten ilerle.",
	"decay_vines": "Sarmaşık kılıçla kesilmiyor. Çiçeğin ne yaktığını öğren.",
	"decay_weight": "Kapı iki ağırlık ister. Taş yetmezse başka ağırlık bul.",
	"decay_greenhouse": "Camdaki notu oku; sera mührü tek bir saksıyı tanır.",
	"decay_shilda_wall": "Bulutu aş; çatlak duvarı kılıç değil başka bir darbe yıkar.",
	"decay_garden": "Kırmızı çiçeğe bak; Shilda ile konuş, arşiv kapısı onda.",
	"library_hall": "Arşivciyi dinle, Kayıt A'yı oku; rafların sırası orada.",
	"library_witness": "Üç tanığı dinle; rakamları anlattıkları sırayla gir.",
	"library_clockroom": "Saatleri ve cep saatini dinle; kadran bir sıra bekliyor.",
	"library_page": "Dağılmış kayıtları olayların gerçekleştiği sıraya koy.",
	"library_forbidden_wing": "Havadaki kesiği al; kanadın mühürlerini aş.",
	"experiment_cells": "Hücre kayıtlarını oku; kapılar bir ağırlık bekliyor.",
	"experiment_intake": "Kabul kaydını oku; terazinin iki kefesini dengele.",
	"experiment_circuit": "Bir anahtarı yankın tutsun, ötekini sen aç.",
	"experiment_authority": "Masadaki yetki dosyasını oku; yetki mührünü aç.",
	"experiment_quarantine": "Sisi bedeninle aş; raftaki raporu al.",
	"mirrors_reverse": "Ayna zemininde yön ters; kırmızıya basmadan sağ uca var.",
	"mirrors_gallery": "Taşı plakalara taşı; aradaki mührü ruhla kes.",
	"mirrors_unbroken": "Yansımanın yolunu izle, sonra Shilda ile yüzleş.",
	"mirrors_labyrinth": "Gerçek taşı sahtesinden ayır; son boşluğu bedeninle kapat.",
	"mirrors_shrine": "Sunaktaki gücü al, perdeleri aş; bir mühür parçası burada.",
	"mirrors_1927": "Silüetin adımlarını takip et ve kaydı izle.",
	"core_threshold": "Bulutu ölümlerinle aş; cesetlerin seni korur.",
	"core_seal_chamber": "Üç bağı Ruh Kesimi'yle kes, sonra kayda dokun.",
	"core_memory_vault": "Sütunları olayların sırasına göre uyandır.",
	"core_bloom_garden": "Perdeyi aş; çiçeklerin arasında Shilda ile yüzleş.",
	"core": "Çekirdek Kristali'ne dokun ve son dalgayı aş.",
}

## Dinamik dal metinleri (§4.3).
const AWAKENING_AFTER_DEATH := "Bedenin hâlâ yerde. Onu kapıyı açmak için kullan."
const S_ROOM_COMPLETED := "Defter seni bekliyor. Bu kez son sayfayı da oku."
## Eski dal (Mühürlü Eşik emekli): yalnız uyumluluk için tutulur, kullanılmaz.
const CRYPT_DIGITS_DONE := "Mahzenin anısı seninle; geçide geri dön."
const CORE_COMPLETED := "Çekirdek sustu. Kalan odalar ve ruhlar hâlâ burada."


static func get_objective(room_id: String) -> String:
	return objective_for_room(room_id)


## Yalnız hedef metni (oda adı öneki yok — oda adı HUD başlığında).
static func objective_for_room(room_id: String) -> String:
	match room_id:
		"awakening":
			if int(GameState.player_progress_knowledge.get("deaths", 0)) >= 1:
				return AWAKENING_AFTER_DEATH
		"awakening_s_room":
			if GameState.has_story_flag(&"game_completed"):
				return S_ROOM_COMPLETED
		"core":
			if GameState.has_story_flag(&"game_completed"):
				return CORE_COMPLETED
	var raw := String(_BY_ROOM.get(room_id, FALLBACK))
	## Güvenlik: isim öğrenilmeden HUD'da Shilda adı görünmez ("Gölge" değil, siluet).
	if not GameState.is_shilda_named() and raw.contains("Shilda"):
		raw = raw.replace("Shilda ile", "siluetle").replace("Shilda", "siluet")
	return raw


## Audit/test yardımcısı: her oda ve her dal metni (36 oda + dinamik dallar).
static func all_objective_texts() -> PackedStringArray:
	var out := PackedStringArray()
	for k in _BY_ROOM:
		out.append(String(_BY_ROOM[k]))
	out.append_array([AWAKENING_AFTER_DEATH, S_ROOM_COMPLETED, CRYPT_DIGITS_DONE, CORE_COMPLETED])
	return out
