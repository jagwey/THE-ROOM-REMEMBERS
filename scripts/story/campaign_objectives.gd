class_name CampaignObjectives
extends RefCounted
## HUD hedef metinleri — `GameState.get_current_objective()` ve oda kimliğiyle eşleşir.
## Kaynak: docs/specs/CANON_SPINE_2026.md §4.3 (47 oda, ≤70 karakter, cevapsız).
## Kural: kod/sıra/doğru nesne söylenmez; isimden önce Shilda yok; Shilda'ya "Gölge" denmez.

const MAX_LEN := 70
const FALLBACK := "Kayıtları incele; sağdaki geçidi takip et."

## Dinamik dalı olan odalar (awakening, awakening_s_room, awakening_crypt, core)
## objective_for_room içinde çözülür; buradaki metin onların varsayılan dalıdır.
const _BY_ROOM: Dictionary = {
	"awakening": "Durmuş saati incele; sağdaki geçidi açmanın yolunu ara.",
	"awakening_s_room": "Kilitleri aç; duvardaki yıllar sayfaların sırasını saklar.",
	"awakening_balcony": "Uçurumun karşısına geçmenin yolunu bul; merceğe bak.",
	"awakening_crypt": "Dağınık sayfaları düzene sok; yataktaki anıyı dinle.",
	"awakening_passage": "Yarıktaki sesi dinle; halkalar bir sıra bekliyor.",
	"awakening_seal": "Kapıyı aç; mühür üç hane ister. Haneler balkonda ve mahzende.",
	"awakening_vigil": "Siluetle konuş, sonra yerdeki izi takip et.",
	"awakening_bellroom": "Sessiz çanları uyandır; plakalar tek başına tutulmaz.",
	"decay_vines": "Sarmaşık kılıçla kesilmiyor. Çiçek ile bedenin bağını çöz.",
	"decay_catacombs": "Mahzen karanlık; sembolleri okuyup mührü aç.",
	"decay_weight": "İki plaka iki ağırlık ister. Taş yetmezse başka ağırlık bul.",
	"decay_cistern": "Su seviyesini vanalarla değiştir; üç ıslak sayfayı topla.",
	"decay_greenhouse": "Doğru saksıyı bul; camdaki yazı neden orası olduğunu söyler.",
	"decay_shilda_wall": "Bulutu aş, duvarın ardına geç; siluetin hamlesine dikkat et.",
	"decay_garden": "Bahçeyi uyandır; çiçekler camdaki sırayı bekliyor.",
	"decay_rootworks": "Üç plakayı aynı anda tut; kökler defterdeki sırayı izler.",
	"library_hall": "Arşivciyi dinle, Kayıt A'yı oku; rafların sırası orada.",
	"library_witness": "Üç tanığı dinle; rakamları anlattıkları sırayla gir.",
	"library_clockroom": "Saatleri ve cep saatini dinle; kadran bir sıra bekliyor.",
	"library_page": "Dağılmış kayıtları olayların gerçekleştiği sıraya koy.",
	"library_upper_stacks": "Rafları ipucundaki sırayla seç; tahta inince tırman.",
	"library_archive_vault": "Kasayı aç; raflar ve kadranlar tarih bekliyor.",
	"library_forbidden_wing": "Havadaki kesiği al; kanadın mühürlerini aş.",
	"library_reading_cell": "Kabin mührünü aç; duvardaki çentiklere bak.",
	"experiment_cells": "Hücre kayıtlarını oku; kapılar bir ağırlık bekliyor.",
	"experiment_intake": "Kabul kaydını oku; terazinin iki kefesini dengele.",
	"experiment_circuit": "Bir anahtarı yankın tutsun, ötekini sen aç.",
	"experiment_twin_lab": "İkiz kayıtları karşılaştır; föydeki sıra kapıyı açar.",
	"experiment_authority": "Yetki mührünün hanelerini hücre ve kabul kayıtlarında ara.",
	"experiment_quarantine": "Sisi aş; güvenli koridor bir bedenle açılır.",
	"experiment_core_conduit": "Damarları kayıttaki sırayla kes.",
	"experiment_observation": "Projektörü çalıştır ve camın ardını izle.",
	"mirrors_reverse": "Ayna zemininde yön ters; kırmızıya basmadan sağ uca var.",
	"mirrors_dual": "Yankın ters yürür; plakayı o tutsun, kapıyı sen aç.",
	"mirrors_gallery": "Taşı plakalara taşı; aradaki mührü ruhla kes.",
	"mirrors_unbroken": "Yansımanın yolunu izle, sonra Shilda ile yüzleş.",
	"mirrors_labyrinth": "Gerçek taşı sahtesinden ayır; son boşluğu bedeninle kapat.",
	"mirrors_inverse_hall": "Aynaları notlardaki sırayla yak.",
	"mirrors_shrine": "Sunaktaki gücü al, perdeleri aş; bir mühür parçası burada.",
	"mirrors_1927": "Gece kendi kendine oynuyor. Kaydı sonuna kadar izle.",
	"core_threshold": "Bulutu ölümlerinle aş; cesetlerin seni korur.",
	"core_ascent": "Mührü kes, perdeyi aş; kapı bir yankı bekliyor.",
	"core_seal_chamber": "Üç bağı Ruh Kesimi'yle kes, sonra kayda dokun.",
	"core_memory_vault": "Sütunları olayların sırasına göre uyandır.",
	"core_last_record": "Kasayı dört yetinle aç; sayfalar bir veda sırası saklar.",
	"core_bloom_garden": "Perdeyi aş; taçları say ve taşları uyandır.",
	"core": "Yankını plakaya bırak, dalgaları yen; kristal seni bekliyor.",
}

## Dinamik dal metinleri (§4.3).
const AWAKENING_AFTER_DEATH := "Bedenin hâlâ yerde. Onu kapıyı açmak için kullan."
const S_ROOM_COMPLETED := "Defter seni bekliyor. Bu kez son sayfayı da oku."
const CRYPT_DIGITS_DONE := "Mührün hanelerini topladın; Mühürlü Eşik'e dön."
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
		"awakening_crypt":
			if GameState.all_seal_digits_found():
				return CRYPT_DIGITS_DONE
		"core":
			if GameState.has_story_flag(&"game_completed"):
				return CORE_COMPLETED
	var raw := String(_BY_ROOM.get(room_id, FALLBACK))
	## Güvenlik: isim öğrenilmeden HUD'da Shilda adı görünmez ("Gölge" değil, siluet).
	if not GameState.is_shilda_named() and raw.contains("Shilda"):
		raw = raw.replace("Shilda ile", "siluetle").replace("Shilda", "siluet")
	return raw


## Audit/test yardımcısı: her oda ve her dal metni (§4.3'ün 47 satırı).
static func all_objective_texts() -> PackedStringArray:
	var out := PackedStringArray()
	for k in _BY_ROOM:
		out.append(String(_BY_ROOM[k]))
	out.append_array([AWAKENING_AFTER_DEATH, S_ROOM_COMPLETED, CRYPT_DIGITS_DONE, CORE_COMPLETED])
	return out
