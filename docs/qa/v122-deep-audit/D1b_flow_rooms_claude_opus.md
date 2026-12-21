# D1b — Akış, 31 Oda Düzeni, Bulmaca Çözülebilirliği ve Karmaşıklık Testi

- **Hedef:** THE ROOM REMEMBERS v1.22.0 · commit `1c34fb2`
- **Ajan:** claudeAgent · `claude-opus-5-5` (salt-analiz; oyun dosyalarına dokunulmadı)
- **Kapsam:** `ROOM_ORDER` içindeki 31 aktif oda. 16 emekli oda yalnız canlı oyunda kalan hayalet referanslar açısından incelendi.
- **Sonuç özeti:** P0 = **0** · P1 = **3** · P2 = **7**
  - Softlock bulunamadı.
  - Her aktif bulmaca, oyuncuya verilen ipuçlarıyla çözülebiliyor.
  - Sorunlar üç yerde toplanıyor: emekli odalardan kalan **ölü ilerleme bağımlılıkları** (günlük, bekçi güveni), **ipucu sistemi boşlukları** ve **görsel/akış sürtünmesi**.

---

## 1. Yöntem ve Kanıt Kaynakları

Tüm Godot koşuları izole ortamda yapıldı: `XDG_DATA_HOME/XDG_CACHE_HOME=/tmp/trr_v122_d1b/...`, `--headless --path . -s <betik>`, `TORIMON_TEST=1 TORIMON_FRESH=1 TORIMON_NO_AUTO_DIALOGUE=1`. `--import` ve `--editor` hiç çalıştırılmadı. Her koşu `rc=0` döndü, `SCRIPT ERROR` görülmedi.

> Not: `/tmp/trr_v122_d1b/` (geçici betikler ve loglar) ile `/tmp/trr_v122_shots/` sistem tarafından temizlenmiş durumda. Aşağıdaki çıktılar koşu sırasında kaydedilen canlı değerlerdir. Betikler kısa olduğu için ilgili bölümlerde mantıkları özetlendi ve yeniden üretilebilir.

| # | Kontrol | Tür | Sonuç |
|---|---|---|---|
| 1 | `scripts/dev/room_graph_audit.gd` | mevcut audit | PASS, failures=0. Güvenli spawn, ana yol yürünebilir, bahçe kovalamaca bitene kadar kilitli, emekli oda kaydı (150,288) noktasına iniyor |
| 2 | `puzzle_traversal_audit.gd` | mevcut audit | 12 PASS |
| 3 | `clue_solvability_audit.gd` | mevcut audit | pass=65 fail=0 |
| 4 | `softlock_phase0_audit.gd` | mevcut audit | 16 PASS |
| 5 | `traversal_bot_audit.gd` | mevcut audit | failures=0. Balkonda 2 erişilebilirlik boşluğu var (bkz. tablo); ikisi de softlock değil |
| 6 | `graph.gd` (kendi) | RoomManager `_rooms` + bütün kapılar | 31 oda kayıtlı, tüm kapı hedefleri aktif odada |
| 7 | `gates.gd` (kendi) | 60 kapı spawn çözümü + ileri kapı kilit testi | 60/60 gerçek spawn (CHECKPOINT_FALLBACK=0). Dönüş kapısına uzaklık 40–120 px, hiçbiri tetikleyici içinde değil |
| 8 | `hintgap.gd` (kendi) | ROOM_PUZZLES çözülü, kapı kimliği çözülmemiş → ipucu? | 8 odada `hint=EMPTY tier=0`, ileri kapı `locked=true` (D1b-03) |
| 9 | `hintcov.gd` (kendi) | HINTS ↔ ROOM_PUZZLES kapsama | Her aktif id'nin ipucu var. 13 yetim ipucu var (D1b-05) |
| 10 | `prep.gd` (kendi) | Tüm aktif bulmacalar çözülünce `EndingManager.prep_status` | `weight=false code=false` (D1b-02) |
| 11 | `journal_seal.gd` (kendi) | Günlük `_append_world_traces` çıktısı | `Mühür: 7-?-?` takılı kalıyor (D1b-01) |
| 12 | 31 oda PNG'si (8 kontak sayfası) | görsel inceleme | D1b-07/08/09 |

---

## 2. Bulgular

### D1b-01 · P1 · HAYALET-ODA / AKIŞ — Günlükteki "Mühür: ?-?-?" kaydı asla tamamlanamıyor ve emekli mahzene yönlendiriyor

- **Yer:**
  - `scripts/ui/journal_ui.gd:487-493` (`_append_world_traces`)
  - `scripts/autoload/game_state.gd:14` (`SEAL_CODE := "725"`)
  - `scripts/autoload/echo_manager.gd:61-76` (`balcony_telescope` → `seal_digit "7"`)
  - `scripts/autoload/puzzle_manager.gd:55-65` (eski mahzen hane mantığı)
- **Kanıt (canlı, `journal_seal.gd`):**
  - Yeni oyunda kayıt: `Mühür: ?-?-? | İzler balkondaki mercekte, mahzendeki tablette ve yatakta.`
  - Balkon teleskobu okunduktan **ve 31 odanın bütün ROOM_PUZZLES kimlikleri çözüldükten sonra**: `Mühür: 7-?-? | …`
  - "2" ve "5" hanelerini veren kaynak yalnız emekli `awakening_crypt` (`crypt_first_bodies`, echo_manager.gd:77+) ve eski yatak etkileşimiydi. v1.22'de bu hanelere ulaşmanın yolu yok.
  - `clue_solvability_audit` de 725'in hiçbir aktif mühürde kullanılmadığını doğruluyor.
- **Etki:**
  - Oyuncu günlüğün kalıcı "İzler" bölümünde çözülemez bir kod görüyor.
  - Var olmayan bir odayı ("mahzendeki tablet") aramaya yönlendiriliyor.
  - Kayıp oyuncu riski yüksek, çünkü günlük takıldığında oyuncunun ilk baktığı yer.
- **Düzeltme:**
  - `_append_world_traces` içindeki Mühür bloğunu kaldırın ya da `RoomManager.ROOM_ORDER.has("awakening_crypt")` ile koşullandırın.
  - Balkon teleskobunun `seal_digit` alanını silin veya teleskobu aktif bir bulmacaya bağlayın (ör. `awakening_passage` halkaları 3-1-4).
  - `SEAL_CODE` / `learn_seal_digit` yalnız eski kayıt göçü için tutulsun.

### D1b-02 · P1 · MANTIK — Bekçinin "Bana güvenebilir misin?" teklifi yeni v1.22 oyununda erişilemez

- **Yer:**
  - `scripts/autoload/ending_manager.gd:31-41` (`prep_status`: `"weight": is_solved(&"awakening_weight")`, `"code": is_solved(&"awakening_memory_code")`)
  - `scripts/keeper/keeper_controller.gd:748-760` (koşul: `active_room.begins_with("core") and has_both_shards() and st["weight"] and st["code"] and st["echo"] and not st["trusted"]`)
- **Kanıt:**
  - `awakening_weight` ve `awakening_memory_code` hiçbir aktif odanın ROOM_PUZZLES listesinde yok (puzzle_manager.gd:569-603). Yalnız şu yollarla işaretleniyor:
    - `_sync_legacy_flags_into_puzzles` (puzzle_manager.gd:27-31), `awakening_door_opened` / `awakening_crystal_cracked` bayraklarından
    - `gate_blocker` `legacy_puzzle` alanı
  - İki bayrağın da aktif kodda setter'ı yok (game_state.gd:59, 61).
  - `scenes/rooms/awakening.tscn:208-214` DoorGate `open_flag` varsayılan `awakening_door_opened` değerinde kalmış. gate_blocker bu bayrağı yalnız okuyor, hiç yazmıyor.
  - **Canlı (`prep.gd`):** bütün aktif ROOM_PUZZLES, 8 kapı kimliği ve `seal_shard_1/2` işaretlendi, ardından `sync_from_world` çağrıldı. Sonuç: `prep_status → weight=false code=false shards=true`, bayraklar `awakening_door_opened=false`, `awakening_crystal_cracked=false`.
  - Yan etki: günlükteki "Ağırlık" izi (journal_ui.gd:484, `awakening_door_opened`'a bağlı) da hiç görünmüyor.
- **Etki:**
  - Bekçiyle samimiyet/güven sahnesi (`add_vigil_trust`, `Mode.INTIMACY`, `keeper_trust_offered`) ölü içerik.
  - `core_crystal.gd:67` da aynı `prep_status`'u kullandığı için çekirdekteki hazırlık göstergesi hiçbir zaman tamamlanmıyor.
  - Softlock değil, ama hikâyenin bir duygusal düğümü sessizce kaybolmuş.
- **Düzeltme:**
  - `prep_status` anahtarlarını v1.22 karşılıklarına eşleyin: `weight → awakening_corpse_plate`, `code → awakening_passage_rings`.
  - Ya da plaka/halka `mark_solved` olaylarında `awakening_weight` / `awakening_memory_code` id'lerini `also_solve` ile işaretleyin.
  - `awakening.tscn` DoorGate'e de `open_flag` set edecek bir yol ekleyin.
  - Regresyon testi: tüm aktif bulmacalar çözüldüğünde `prep_status.weight == true`.

### D1b-03 · P1 · MANTIK — 8 odada kapı kimliği ROOM_PUZZLES'ta yok; ileri kapı kilitliyken ipucu sistemi boş kalıyor

- **Yer:**
  - `scripts/autoload/puzzle_manager.gd:569-603` (ROOM_PUZZLES)
  - `:239-247` (`_active_unsolved_puzzle_for_room` → `journal_hint_for_room`, `get_hint_tier_for_room`, `reveal_next_hint_tier`, ölüm-ipucu sayaçları)
- **Etkilenen odalar ve kapı kimlikleri:**
  - `awakening_vigil` (vigil kapısı)
  - `library_catalog` (library_hall)
  - `mirrors_reverse`
  - `mirrors_gallery`
  - `mirrors_unbroken`
  - `mirrors_1927`
  - `core_threshold`
  - `core_seal` (core_seal_chamber çıkışı)
- **Kanıt (canlı, `hintgap.gd`):**
  - Her oda için ROOM_PUZZLES kimlikleri çözüldü, kapı kimliği çözülmeden bırakıldı. 8 odanın hepsinde `hint=EMPTY tier=0`, ileri kapı `locked=true`.
  - Normal akışta mekanizmalar (also_solve / solve_puzzle / beat / keeper) kapı kimliğini işaretlediği için softlock yok (`gates.gd` doğruladı).
  - **Gerçekçi tetik:** `story_beat.gd:311-335` (`_core_seal_chamber`) `core_seal`'ı yalnız `ok` (diyalog iptal edilmedi) ise işaretliyor. `DialogueManager._finish(false)` ölümde, menüde, yüklemede ve oda değişiminde çağrılıyor.
  - Bu durumda oyuncu 3 bağı kesmiş, `core_seal` çözülmemiş, kapı kilitli kalıyor. İpucu tier'ı 0, ölüm sayacı ipucu açmıyor.
  - Kurtarma yalnız SealBeat'e (640,268) yeniden dokunmak. Hedef metni ("…sonra kayda dokun") yardımcı oluyor, ama HINTS bunu desteklemiyor.
- **Düzeltme:**
  - Her kapı kimliğini ilgili odanın ROOM_PUZZLES listesine **son eleman** olarak ekleyin: `"core_seal_chamber": [bond_1, bond_2, bond_3, core_seal]`, `"awakening_vigil": [vigil_trace, awakening_vigil]` vb.
  - HINTS'teki kapı ipuçlarını odaya özgü yazın (bkz. D1b-04).
  - Regresyon: `hintgap.gd` mantığıyla her aktif odada "ileri kapı kilitli ⇒ `journal_hint_for_room != ""`" doğrulayan bir audit.

### D1b-04 · P2 · MANTIK / AI-SLOP — `core_seal` yanlış odada; seal ipucu odanın mekaniğiyle çelişiyor; kapı ipuçları jenerik

- **Yer:**
  - `scripts/autoload/puzzle_manager.gd:600` (`"core": [core_entry_echo, core_seal, core_defense]`)
  - `:445` (HINTS `core_seal` = "Çekirdeğin merkezine yaklaş, Ruh Kesimi ile mührü kır.")
- **Kanıt:**
  - `core_seal`, `core_seal_chamber` odasında `story_beat` ile çözülüyor, ama ROOM_PUZZLES'ta `core` altında listeleniyor.
  - Seal chamber'ın hedef metni (PNG, campaign_objectives.gd:40) doğru: "Üç bağı Ruh Kesimi'yle kes, sonra kayda dokun." HINTS ise "çekirdeğin merkezine yaklaş" diyor; bu, mühür odasında yanlış yönlendirme.
  - D1b-03'teki 7 kapı kimliğinin HINTS hedefi aynı jenerik cümle: "Odadaki izleri ve mekanizmaları incele." Bu bilgi taşımayan, şablon ipucu.
- **Düzeltme:**
  - `core_seal`'ı `core_seal_chamber` listesine taşıyın.
  - 445'i şöyle yazın: "Üç bağ kesildi; mühür kaydına dokun."
  - Her kapı kimliğine somut, oda içi nesneye işaret eden bir ipucu yazın. Örnek, mirrors_1927 için: "Silüetin adımları ayna zeminde iz bırakıyor."

### D1b-05 · P2 · HAYALET-ODA — Emekli odalara ait ölü kod/veri kalıntıları

- **Yer ve kanıt:**
  - `puzzle_manager.gd:55-65` (eski mahzen haneleri 7/2/5) ve `:325` HINTS `awakening_memory_code` ("mahzen 7-2-5").
  - **13 yetim HINTS** (`hintcov.gd` canlı), hiçbir aktif ROOM_PUZZLES'ta yok:
    - `awakening_weight`, `awakening_memory_code`
    - `decay_greenhouse_pot`, `decay_archive_key`
    - `library_shelf_order`
    - `memory_uyanis`, `memory_decay`, `memory_kutuphane`, `memory_deney`, `memory_aynalar`
    - `experiment_cell_b`, `experiment_cell_c`
  - `campaign_objectives.gd:50` `CRYPT_DIGITS_DONE := "Mahzenin anısı seninle; geçide geri dön."` yalnız :82'deki listede geçiyor, hiç gösterilmiyor. `:78` yorumu hâlâ "36 oda" diyor.
  - `room_transition.gd:22-31` NOOK_ROOMS haritası emekli odaları (crypt, catacombs, cistern, observation…) içeriyor, ama tüm kapılarda `required_nooks=0` (main.gd:94 yalnız "nooks" anahtarından okuyor). Yani tamamen ölü kod.
  - `echo_manager.gd:77+` `crypt_first_bodies` yankısı tetiklenemez.
  - `save_manager.gd:585-615` `_LATE_ROOM_SOLVED` ve `:830-848` yalnız göç için meşru. Ama yorumsuz oldukları için D1b-02 tipi hataları gizliyorlar.
- **Etki:** Doğrudan oyuncu hatası yok. Ancak D1b-01 ve D1b-02 bu ölü katmandan doğdu; bakım tuzağı.
- **Düzeltme:**
  - Göç kodunu `# LEGACY MIGRATION ONLY` blokları altında toplayın.
  - Yetim HINTS'leri, NOOK_ROOMS'u, CRYPT_DIGITS_DONE'u ve "36 oda" yorumunu silin.
  - `hintcov` mantığıyla "yetim ipucu = 0" audit'i ekleyin.

### D1b-06 · P2 · HAYALET-ODA — Eski kapı düğüm adları ve emekli spawn işaretçileri

- **Kanıt (`gates.gd`: 60/60 spawn çözülüyor, yani işlevsel):**
  - Yanıltıcı kapı düğüm adları:
    - `awakening_passage.tscn:190` `ExitToSeal` → vigil
    - `decay_vines.tscn:133` `ExitToSeal` → vigil
    - `decay_weight.tscn:132` `ExitToGarden` → greenhouse
    - `decay_garden.tscn:126` `ExitToWeight` → shilda_wall
    - `library_page.tscn:96` `BackWitness` → clockroom
  - Eski spawn id'leri:
    - `library_forbidden_wing.tscn:76` `from_reading` (→cells)
    - `experiment_quarantine.tscn:25` `from_observation` (→mirrors_reverse)
    - `experiment_intake.tscn:40` `from_circuit` (→cells)
    - `core_threshold.tscn:114` `from_threshold`
  - `library_clockroom.tscn:17`: witness'a giden kapı `from_page`, page'e giden kapı `from_witness` kullanıyor. İsimler ters görünüyor; şu an doğru noktaya iniyor, ama ilk düzenlemede kırılır.
  - Kalan emekli spawn Marker'ları:
    - `library_forbidden_wing.tscn:31` `from_library_upper_stacks`, `:34` `from_library_reading_cell`
    - `mirrors_reverse.tscn:40` `from_mirrors_dual`, `:55` `from_dual`
    - `mirrors_unbroken.tscn:54` `from_dual`
    - `core_threshold.tscn:43` ve `core_seal_chamber.tscn:72` `from_core_ascent`
  - `traversal_bot_audit` forbidden_wing'de emekli spawn adlarıyla test yapıyor, yani audit de eskimiş isimlere bağlı.
- **Düzeltme:**
  - Düğüm ve spawn adlarını hedef odaya göre yeniden adlandırın (`ExitToVigil`, `from_cells`…). Kapı `spawn` alanlarını da aynı commit'te güncelleyin.
  - Emekli Marker'ları silin.
  - `room_graph_audit`'e "spawn adı `from_<kaynak_oda>` ile eşleşmeli" kontrolü ekleyin.

### D1b-07 · P2 · AKIŞ — "Siluet" hedef metni ile ekranda tam çizili Shilda çelişiyor; yazım tutarsız

- **Yer:** `campaign_objectives.gd:17` ("Siluetle konuş…"), `:22`, `:38` ("Silüetin adımlarını…"), `:71-73` (Shilda adı öğrenilene kadar "siluet" maskesi).
- **Kanıt (vigil ve decay_garden PNG'leri):**
  - Hedef "Siluetle konuş" diyor.
  - Sağda tam renkli, detaylı çizilmiş bir Shilda NPC'si duruyor; siluet olarak okunmuyor.
  - Aynı oyunda hem "Siluet" hem "Silüet" yazımı kullanılıyor.
- **Etki:** İlk karşılaşmada oyuncu "hangi siluet?" diye arayabilir. Maskeleme niyeti anlatı açısından doğru, ama görselle desteklenmiyor.
- **Düzeltme:**
  - Ya NPC'yi isim öğrenilene kadar gerçekten silüet/karanlık shader'la gösterin,
  - ya da metni görünene uygun yazın: "Bekleyen kadınla konuş".
  - Yazımı tek forma ("Silüet", TDK) sabitleyin.

### D1b-08 · P2 · GÖRSEL-UI / KARMAŞIKLIK — Arka plan tekrarı odaları ayırt edilemez kılıyor (geri dönüşte kaybolma)

- **Kanıt (31 PNG):**
  - Kütüphane: hall, clockroom, page ve forbidden_wing aynı arka planı kullanıyor.
  - Deney: intake, circuit ve authority aynı laboratuvar; cells ile quarantine de birbirinin aynısı.
  - Aynalar: reverse, gallery ve labyrinth aynı kristal salon; unbroken, shrine ve 1927 aynı pencereli salon.
  - Çekirdek: threshold, bloom_garden ve core aynı; seal_chamber ile memory_vault aynı.
  - Odalar yalnız üst banner'dan ayırt ediliyor, banner da birkaç saniyede soluyor (D1b-09).
- **Etki:**
  - Geri dönüş gerektiren anlarda (bahçe ↔ shilda_wall, clockroom ↔ page/witness) oyuncu hangi odada olduğunu kestiremiyor.
  - Harita/oda adı kalıcı gösterilmiyor; "kayıp oyuncu" riski artıyor.
- **Düzeltme:**
  - Her odaya en az bir benzersiz silüet/landmark prop'u ekleyin (saat, kafes, ayna kırığı) ya da renk tonu varyasyonu verin.
  - Duraklat menüsüne veya günlüğe kalıcı oda adı koyun.
  - Değişiklikler yine `ENEMY_LORE_ART_BIBLE` + `thematic_canon_audit` kapısından geçmeli.

### D1b-09 · P2 · GÖRSEL-UI — Banner/hedef çakışmaları, taşan satırlar, havada kalan "Beden: 0" sayacı, spawn'a yakın düşmanlar

- **Kanıt (PNG):**
  - Bölge banner'ı ("UYANIŞ ODASI · İlk Anı" vb.) üst-orta alanı şu odalarda tam örtüyor: passage, vigil, decay_weight, library_hall, witness, experiment_cells, intake, mirrors_reverse, gallery, core_threshold, seal_chamber.
  - Soluk banner kalıntıları şu odalarda: balcony, s_room, greenhouse, clockroom, circuit, unbroken, memory_vault.
  - Hedef metni kötü kırılıyor:
    - `mirrors_reverse`: "…sağ uca / var." şeklinde tek kelime alt satıra düşüyor (campaign_objectives.gd:33)
    - `mirrors_labyrinth`: benzer kırılma (:37)
  - `mirrors_gallery`: duvar üzerinde bağlamsız, yüzen bir "Beden: 0" sayacı var.
  - Düşmanlar spawn'a yakın duruyor: greenhouse, decay_garden, forbidden_wing, authority, quarantine. Bunlar `room_graph_audit`'in "güvenli spawn" eşiğinin içinde kalıyor, ama ilk karede düşman görmek, özellikle mobilde, ani hasar algısı yaratıyor.
- **Düzeltme:**
  - Banner'ı hedef satırının üstüne ya da ekranın alt üçte birine alın, süre ≤2 sn.
  - Hedef satırına `autowrap` + min. 2 kelime orphan kontrolü ekleyin.
  - "Beden" sayacını HUD köşesine ikonla sabitleyin.
  - Düşman başlangıç x'ini spawn'dan ≥160 px uzağa alın.

### D1b-10 · P2 · KARMAŞIKLIK — İlk 10 dakika: ilk sinematikten önce 4 farklı mekanik ve 1-2 zorunlu ölüm

- **Akış (canlı traversal + sahne okuması):**
  1. **awakening:** ceset plakası. Taş ya da kendi cesedin; ölüm dalı hedefi var.
  2. **awakening_balcony:** dikenlerde bilinçli ölüm → beden köprü olur (`BridgeThorn`, `awakening_balcony.tscn:56-64`).
  3. **awakening_passage:** yankıdan 3-1-4 halka kodu.
  4. **awakening_vigil:** bekçi konuşması, 3 soru (yalnız güven ±1, kapı açmıyor), gölge takibi, cs01.
- **Gözlem:**
  - Balkonda `traversal_bot` iki boşluk buldu:
    - `spawn=default`: geçit kapısı erişilemez (pitfall=86)
    - `spawn=from_awakening_passage`: 4 hedef erişilemez
  - İkisi de softlock değil: köprü `awakening_balcony_crossed` sonrası kalıcı (`blood_thorn.gd:245-247`), ve geçitten köprüsüz gelinmiyor.
  - Ancak köprü yokken balkon "boşluğa düş" denemeleriyle dolu. "Ölümü araç olarak kullan" fikri ilk 3 dakikada iki kez farklı biçimde öğretiliyor (plaka + köprü).
- **Etki:** Erken bırakma riski. Mekanik zengin, ama ilk sinematiğe kadar ödül geç geliyor.
- **Düzeltme:**
  - Plaka bulmacasında yalnız taş yolunu zorunlu, ceset yolunu opsiyonel bırakın. "Ölüm = araç" ilk kez balkonda, tek ve net bir anla öğretilsin.
  - Balkon BridgeThorn'un üstüne, ilk düşüşten sonra beliren tek satırlık bir yankı ekleyin.
  - Vigil'deki 3 soruyu 1'e indirin ya da cs01'den sonraya taşıyın.

---

## 3. 31 Oda Tablosu

Kısaltmalar:
- **OK:** sorun yok
- **İzle:** P2 sürtünme var
- **Risk:** bir P1 bulgusuna bağlı

Kapı/Spawn sütununun tamamı `gates.gd` ve `room_graph_audit` canlı sonuçlarına dayanıyor: 60/60 spawn gerçek noktaya iniyor, hedeflerin hepsi aktif oda.

| # | Oda | Durum | Kapı/Spawn | Bulmaca & İpucu | Karmaşıklık/Sürtünme |
|---|---|---|---|---|---|
| 01 | awakening | Risk (D1b-02) | → balcony. DoorGate `open_flag=awakening_door_opened` hiç set edilmiyor, ama `puzzle_listen_all [awakening_corpse_plate]` ile açılıyor | `awakening_corpse_plate`: taş veya ceset; hedef metni ölüm dalını anlatıyor. Eski `awakening_weight` ilerleme/güven için ölü | Orta. İlk ekranda ölüm mekaniği |
| 02 | awakening_balcony | İzle (D1b-10, D1b-01) | Bot: default'tan geçit kapısı, köprü yokken erişilemez (pitfall=86). from_passage'dan 4 hedef erişilemez. Softlock değil (köprü kalıcı) | `awakening_balcony_crossed` (BridgeThorn ipucu açık). Teleskop hane "7" günlükte bitmeyen koda bağlı | Yüksek: bilinçli ölüm + uçurum; soluk banner kalıntısı |
| 03 | awakening_passage | İzle (D1b-06, D1b-09) | `ExitToSeal` → vigil (yanıltıcı ad) | `awakening_passage_rings` 3-1-4 = yankı "Üç çatlak, bir nefes, dört kalp atışı" ✔. LEGACY `awakening_memory_code` | Düşük-orta; banner çakışması |
| 04 | awakening_vigil | Risk (D1b-03, D1b-07) | → s_room / decay_vines; spawn mesafeleri OK | `awakening_vigil_trace` + kapı `awakening_vigil` ROOM_PUZZLES'ta yok → kapı kilitliyken ipucu boş. 3 soru kapı açmıyor | Orta-yüksek: konuşma + gölge takibi + cs01; "Siluet" vs görünen Shilda; banner çakışması |
| 05 | awakening_s_room | OK | Tek giriş/çıkış, güvenli spawn | `awakening_s_room` ipucu var (S.'nin defteri) | Düşük; soluk banner kalıntısı |
| 06 | decay_vines | İzle (D1b-06) | `ExitToSeal` → vigil (yanıltıcı ad) | `decay_vines` (+LEGACY `decay_vine_shortcut`) | Düşük |
| 07 | decay_weight | İzle (D1b-06, D1b-09) | `ExitToGarden` → greenhouse (yanıltıcı). gate_blocker `decay_weight_latched` / [latch, corpse] | `decay_weight_latch` + `decay_weight_corpse`, ipuçları var | Orta; banner çakışması |
| 08 | decay_greenhouse | İzle (D1b-09) | Güvenli spawn | `decay_greenhouse` (`decay_greenhouse_pot` ipucu yetim) | Düşük; spawn yakınında düşman |
| 09 | decay_shilda_wall | OK | → garden; güvenli | `decay_shilda_wall_broken` | Orta (bulut + özel darbe) |
| 10 | decay_garden | İzle (D1b-06, D1b-07, D1b-09) | `ExitToWeight` → shilda_wall (yanıltıcı). ArchiveDoor gate_blocker (`decay_archive_open`, [decay_garden_trust], also_solve `decay_archive_key`) kilitsiz ExitToLibrary'yi fiziksel olarak kapatıyor; kovalamaca bitene kadar kilitli (room_graph_audit ✔) | `decay_garden_trust` ("Shilda ile konuş", ad öğrenilene kadar "siluet") | Orta-yüksek: kovalamaca + güven; spawn yakınında düşman |
| 11 | library_hall | Risk (D1b-03) | default spawn dönüş kapısına 110 px | `library_hall_shelves` "Kayıt A" ✔. Kapı `library_catalog` ROOM_PUZZLES'ta yok → ipucu boşluğu | Orta; banner çakışması; arka plan clockroom/page/forbidden ile aynı |
| 12 | library_witness | İzle (D1b-09) | → clockroom/forbidden; güvenli | `library_witnesses` mühür 251 ✔ | Orta; banner çakışması |
| 13 | library_clockroom | İzle (D1b-06, D1b-08) | `from_page` / `from_witness` ters adlandırılmış (şu an doğru iniyor) | `library_clockroom` kadranlar 3-9-6 ✔ | Orta; arka plan tekrarı; soluk banner |
| 14 | library_page | İzle (D1b-06, D1b-08) | `BackWitness` → clockroom (yanıltıcı) | `library_page_order`: deney, kapı, mühür ✔ | Orta; arka plan tekrarı |
| 15 | library_forbidden_wing | İzle (D1b-06, D1b-09) | `from_reading` → cells; emekli Marker'lar `from_library_upper_stacks`/`from_library_reading_cell` | `soul_seal_forbidden` + `_2` | Orta; spawn yakınında düşman; arka plan tekrarı |
| 16 | experiment_cells | İzle (D1b-06, D1b-09) | `from_circuit` (intake tarafı) eski ad | `experiment_cell_a` + `experiment_cells_seen` (cell_b/c ipuçları yetim) | Orta; banner çakışması; arka plan quarantine ile aynı |
| 17 | experiment_intake | İzle (D1b-06, D1b-09) | `from_circuit` → cells | `experiment_intake` (terazi) | Düşük-orta; banner çakışması |
| 18 | experiment_circuit | İzle (D1b-08) | Güvenli spawn | `experiment_circuit` (yankı + anahtar) | Orta; arka plan intake/authority ile aynı; soluk banner |
| 19 | experiment_authority | İzle (D1b-09) | Güvenli spawn | `experiment_authority` 418 ✔ | Orta; spawn yakınında düşman |
| 20 | experiment_quarantine | İzle (D1b-06, D1b-09) | `from_observation` → mirrors_reverse. Bot: from_mirrors_reverse pitfall=32 | `experiment_quarantine_done` (sis + beden kalkanı) | Orta; spawn yakınında düşman |
| 21 | mirrors_reverse | Risk (D1b-03, D1b-09) | Emekli Marker'lar `from_mirrors_dual`, `from_dual` | `mirrors_reverse_crossed` + kapı `mirrors_reverse` ROOM_PUZZLES'ta yok → ipucu boşluğu | Orta; hedef metni "…sağ uca / var." kırılıyor; banner çakışması |
| 22 | mirrors_gallery | Risk (D1b-03, D1b-09) | Güvenli | 3 plaka + kapı `mirrors_gallery` ROOM_PUZZLES'ta yok → ipucu boşluğu | Orta; yüzen "Beden: 0" sayacı; banner çakışması |
| 23 | mirrors_unbroken | Risk (D1b-03) | Emekli Marker `from_dual` | `mirrors_unbroken_mimic` + kapı `mirrors_unbroken` yok → ipucu boşluğu | Orta; arka plan shrine/1927 ile aynı; soluk banner |
| 24 | mirrors_labyrinth | İzle (D1b-09) | Bot pitfall 180/300 (görünmez platform tasarımı). Mavi kesikli çizgiler platform görseli, debug değil | `mirrors_labyrinth_crossed` | **Yüksek**: görünmez platformlar + çok düşüş; hedef metni kırılıyor |
| 25 | mirrors_shrine | İzle (D1b-08) | Bot pitfall 125/41 | `mirrors_shrine_trial` (+ mühür parçası) | Orta-yüksek; arka plan tekrarı |
| 26 | mirrors_1927 | Risk (D1b-03, D1b-07) | Güvenli | `mirrors_1927_walk` + kapı `mirrors_1927` yok → ipucu boşluğu. "Silüet" yazımı | Orta; arka plan tekrarı |
| 27 | core_threshold | Risk (D1b-03, D1b-06) | `from_threshold` eski ad; emekli Marker `from_core_ascent` | `core_threshold_crossed` + kapı `core_threshold` yok → ipucu boşluğu | Orta; banner çakışması; arka plan bloom/core ile aynı |
| 28 | core_seal_chamber | Risk (D1b-03, D1b-04) | Emekli Marker `from_core_ascent` | 3 bağ ✔. `core_seal` yalnız diyalog `ok` ise işaretleniyor; iptalde kapı kilitli + ipucu boş. HINT 445 yanlış yönlendiriyor | Orta; hedef metni doğru ("sonra kayda dokun"); banner çakışması |
| 29 | core_memory_vault | OK | Güvenli | `core_vault_order` 1927, 1995, Son ✔ | Orta; arka plan seal_chamber ile aynı; soluk banner |
| 30 | core_bloom_garden | OK | bloom→core dönüş kapısı 120 px | `core_bloom_weight` + `core_bloom_order`; seçim `final_choice_together` yazıyor ✔ | Orta |
| 31 | core | Risk (D1b-02, D1b-04) | Güvenli; final odası | `core_entry_echo`, `core_seal` (yanlış oda), `core_defense`. Bekçi güven teklifi erişilemez; `core_crystal` prep göstergesi hiç tamamlanmıyor | Orta-yüksek: savunma + final |
---

## 4. Emekli Oda Hayalet Referansları — Özet

| Emekli oda | Canlı oyunda kalan iz | Bulgu |
|---|---|---|
| awakening_crypt | Günlük "Mühür" kaydı, `crypt_first_bodies` yankısı, HINTS "mahzen 7-2-5", CRYPT_DIGITS_DONE, NOOK_ROOMS | D1b-01, D1b-05 |
| awakening_seal / awakening_bellroom | `ExitToSeal` düğüm adları, `awakening_door_opened` / `awakening_crystal_cracked` bayrakları → prep_status | D1b-02, D1b-06 |
| decay_catacombs / decay_cistern | NOOK_ROOMS | D1b-05 |
| library_upper_stacks / library_reading_cell | forbidden_wing Marker'ları, `from_reading` | D1b-06 |
| experiment_observation | NOOK_ROOMS, `from_observation` | D1b-05, D1b-06 |
| mirrors_dual | `from_mirrors_dual` / `from_dual` Marker'ları | D1b-06 |
| core_ascent | `from_core_ascent` Marker'ları | D1b-06 |
| Diğerleri (rootworks, archive_vault, twin_lab, core_conduit, inverse_hall, last_record) | Yalnız `save_manager` göç tablosu (meşru); emekli kayıt (150,288) noktasına iniyor (room_graph_audit ✔) | — |

## 5. Olumlu Doğrulamalar

- 31/31 oda kayıtlı. Tüm kapı hedefleri aktif. 60/60 spawn gerçek noktaya iniyor, hiçbiri tetikleyici içinde değil.
- Softlock yok:
  - softlock_phase0 16/16
  - traversal_bot failures=0
  - Mekanizmalar 8 kapı kimliğini de işaretliyor
- İpucundan çözülebilirlik: 65/65. Hint metinlerinde rakam sızıntısı yok; 725/586 aktif mühürlerde kullanılmıyor.
- Vigil'deki 3 soru yanlış cevapta ilerlemeyi kilitlemiyor (yalnız güven ±1).
