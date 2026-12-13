# FA-1 — Akış, Oda Sırası ve İlerleme Denetimi (v1.20.9)

Tarih: 2026-12-13 · Kapsam: akış / ilerleme / oda sırası (mekanik-kod FA-2, hikâye FA-3, UI FA-4, runtime FA-5'te).
Yöntem: salt okuma kod/sahne incelemesi + geçici kopyada headless Godot (`room_graph_audit.gd` + bu denetime özel kapı/spawn sondası). Ana repoda hiçbir dosya değiştirilmedi.

## Özet (10 satır)

1. **P0 yok.** Ana yol baştan `core`'a kadar kapıdan kapıya yürünebiliyor: `room_graph_audit` 74 PASS / 0 FAIL, kapı sondası 94 kenar, 0 spawn uyuşmazlığı.
2. Önceki AN2/V2 bulgularından AN2-001, -003, -005, -006, V2-001 ve AN2-016 madde 1-2 kodda **gerçekten düzelmiş**. Bunlar yeniden yazılmamalı.
3. **En büyük akış sorunu Uyanış bölgesi:** isteğe bağlı Balkon/Mahzen kolu ana yol gibi numaralanıyor (ODA 02 / 02A), Mahzen ilk girişte çıkmaz.
4. Aynı **3-1-4** kodu iki ayrı bulmacada (geçit halkaları + mühür kodu) kullanılıyor ve oyuncuya **4 kez** veriliyor. Balkon/Mahzen'deki "hane avı", zaten kullanılmış bir kodu ödül olarak veriyor (ipucu bulmacadan sonra geliyor).
5. **Mühür parçaları** (Shard1/Shard2) hiçbir kapıyı kilitlemeyen, kolayca kaçırılan etkileşimler. Kaçıran oyuncu Çekirdek'e kadar gidiyor, bir uyarıdan sonra içeri alınıyor, sonra kristal onu iki bölge geri yolluyor.
6. **8 "geri dönüş köşesi"** (nook) erken odalarda ama Ruh Kesimi (ODA 16) ve Gölge Atılması (ODA 30) gerektiriyor. Kilit mesajı eksiklerin hangi odada olduğunu söylemiyor. Yan içerik, yine de büyük geri dönüş.
7. HUD hedef metinleri birçok bulmacada cevabı doğrudan veriyor (AN2-016 madde 3). Kullanıcı kararı bekliyor, hâlâ açık.
8. Oyun sonu: final → jenerik → başlık doğru çalışıyor. Ama final sonrası "Devam" ile dönüldüğünde hedef hâlâ "kristale yeniden dokun" diyor, kristal ise "sustu" diyor (bayat hedef).
9. Ölü bayrak/kod: `UiGate.set_ending(true)` hiç çağrılmıyor (AN2-011 açık), `from_mirror` spawn'ı ölü (AN2-021 açık). Kapı ve spawn adları yanıltıcı.
10. **Sayım:** P0 = 0 · P1 = 3 · P2 = 7. Radikal yeniden yapı gerekmiyor. Uyanış bölgesi için küçük bir sıra/kod revizyonu öneriliyor (son bölüm).

## Oda akışı

### Ana yol (HUD numarası = `PROGRESS_ORDER` içinde yan odalar çıkarılınca)

| ODA | Oda kimliği | Bölge | Kilit / ilerleme koşulu (özet) | Yan kapı |
|---|---|---|---|---|
| 01 | awakening | Uyanış | ağırlık bulmacası (adım adım dinamik hedef) | → balcony (x672), → s_room (x980, 8 nook + atılış) |
| 02 | awakening_balcony | Uyanış | **isteğe bağlı**; ceset-basamak, teleskop yankısı "ilk hane 3" | → crypt |
| 03 | awakening_passage | Uyanış | SequenceShrine 3-1-4 (ipucu aynı odadaki yarık yankısı) | |
| 04 | awakening_seal | Uyanış | kod mührü **314** (yankı tekrar 3-1-4 verir) | |
| 05 | awakening_vigil | Uyanış | | → bellroom |
| 06 | decay_vines | Çürüme | sarmaşık kısayolu | → catacombs |
| 07 | decay_weight | Çürüme | taş-plaka mandalı + ceset plakası → PathGate x560 | → cistern |
| 08 | decay_greenhouse | Çürüme | gate x1000 | |
| 09 | decay_shilda_wall | Çürüme | duvar kırılır (Mahzen'e kısayol açılır) | |
| 10 | decay_garden | Çürüme | çiçek sırası; kovalamaca bitene kadar kapı kilitli | → rootworks |
| 11 | library_hall | Kütüphane | | |
| 12 | library_witness | Kütüphane | üç tanık (beden/yankı/sen) | |
| 13 | library_clockroom | Kütüphane | kadranlar 3-9-6 | |
| 14 | library_page | Kütüphane | sayfa sırası → `experiment_unlocked` | |
| 15 | library_upper_stacks | Kütüphane | raf sırası | → archive_vault |
| 16 | library_forbidden_wing | Kütüphane | **Ruh Kesimi** x240, Shard1 x440 (isteğe bağlı görünür), 2 mor mühür | |
| 17 | library_reading_cell | Kütüphane | | |
| 18 | experiment_cells | Deney | Hücre A + B kayıtları | |
| 19 | experiment_intake | Deney | kodun 3. hanesi (8) | |
| 20 | experiment_circuit | Deney | | → twin_lab |
| 21 | experiment_authority | Deney | kod **418** | |
| 22 | experiment_quarantine | Deney | | |
| 23 | experiment_core_conduit | Deney | | |
| 24 | experiment_observation | Deney | | |
| 25 | mirrors_reverse | Aynalar | | |
| 26 | mirrors_dual | Aynalar | | |
| 27 | mirrors_gallery | Aynalar | | |
| 28 | mirrors_unbroken | Aynalar | Shilda yüzleşmesi | |
| 29 | mirrors_labyrinth | Aynalar | | → inverse_hall |
| 30 | mirrors_shrine | Aynalar | **Gölge Atılması** x220, bariyerler, Shard2 x800 (isteğe bağlı görünür) | |
| 31 | mirrors_1927 | Aynalar | | |
| 32 | core_threshold | Çekirdek | | |
| 33 | core_ascent | Çekirdek | kesim + atılış + yankı plakası | |
| 34 | core_seal_chamber | Çekirdek | `core_seal` | |
| 35 | core_memory_vault | Çekirdek | | → last_record |
| 36 | core_bloom_garden | Çekirdek | atılış gerekir (ODA 30'da alındı ✓) | |
| 37 | core | Çekirdek | kristal: `core_seal` + 2 parça + Ruh Kesimi → dalga savunması → FINAL | |

### Yan odalar (`SIDE_ROOM_HUB`, merkez kodlu "NNA")

crypt→balcony · bellroom→vigil · s_room→awakening · catacombs→vines · cistern→weight · rootworks→garden · archive_vault→upper_stacks · twin_lab→circuit · inverse_hall→labyrinth · last_record→memory_vault.

### Grafik (özet)

```
awakening ─┬─► passage ► seal ► vigil ─► vines ► weight ► greenhouse ► shilda_wall ► garden ► library_hall ► … ► core
           ├─► balcony ─► crypt ══(kapalı; duvar Çürüme tarafından kırılınca açılır)══► shilda_wall
           └─► s_room (8 nook + atılış; oyun sonuna yakın açılır)
vigil─►bellroom · vines─►catacombs · weight─►cistern · garden─►rootworks · upper_stacks─►archive_vault
circuit─►twin_lab · labyrinth─►inverse_hall · memory_vault─►last_record
```

---

## Bulgular

### FA1-001 [P1] Balkon/Mahzen isteğe bağlı ama ana yol gibi numaralanıyor; Mahzen ilk girişte çıkmaz

- **Kategori:** sıra / akış
- **Konum:** `scripts/autoload/room_manager.gd:30-37` (`PROGRESS_ORDER`: `"awakening", "awakening_balcony", "awakening_crypt", "awakening_passage"…`), `room_manager.gd:40-45` (`SIDE_ROOM_HUB` yalnız `crypt→balcony` içeriyor, balcony yok), `scripts/main.gd:62` (`awakening` yan kapısı x672 → balcony)
- **Sorun:** Balkona Uyanış'taki bir **yan kapıdan** giriliyor ve ileri ilerleme için gerekmiyor. Yine de `SIDE_ROOM_HUB`'da olmadığı için ana yol sayılıyor ve HUD'da "ODA 02" görünüyor. Gerçek ana yolun bir sonraki odası `awakening_passage` ise "ODA 03" oluyor. Mahzen'in (02A) ileri çıkışı `decay_shilda_wall`'a gidiyor ama duvar yalnızca Çürüme tarafından kırılınca açılıyor.
- **Oyuncuya etkisi:**
  - "ODA 02" etiketi ve parlayan yan kapı işareti oyuncuyu önce Balkon → Mahzen'e yönlendiriyor.
  - Mahzen'in sonunda kapı açılmıyor, oyuncu iki oda geri yürüyor.
  - Bu kol oyuncuya ne kod ne yetenek veriyor (bkz. FA1-002). Bu yüzden oyunun ilk 5 dakikası "boşa gittim" hissi ve "ana yol ODA 02'den nereye?" kafa karışıklığı yaratıyor.
  - Kullanıcının "oda sıralamaları saçma" şikâyetine en doğrudan karşılık gelen nokta bu.
- **Kanıt:**
  1. Yeni oyun → Uyanış.
  2. x672'deki işaretli kapı → Balkon (HUD: ODA 02).
  3. Balkon → Mahzen (ODA 02A); hane notlarını topla, sağ çıkışa git: kapı açılmıyor (duvar kırılmamış).
  4. Geri Balkon → Uyanış → sağ ana kapı → Geçit (HUD: ODA 03).

  `room_graph_audit` "main path continuous 01..37" PASS veriyor, çünkü Balkonu ana yol kabul ediyor. Denetim tasarım hatasını sabitlemiş.
- **Önerilen düzeltme (küçük, ~10 satır):**
  - `awakening_balcony`'yi `SIDE_ROOM_HUB`'a ekle (`"awakening_balcony": "awakening"`). Böylece Balkon "01A", Mahzen "01B" olur ve ana yol `awakening→passage` "01→02" olarak sürekli kalır. `room_graph_audit` beklentisi buna göre güncellenmeli.
  - Mahzen'in Çürüme çıkışına, kapalıyken söylenen net bir satır ekle ("Duvar öbür taraftan örülü; buraya Çürüme'den döneceğim.") ve kapı işaretini kısayol olarak göster.
  - Yeniden yazım gerekmez.

### FA1-002 [P1] Aynı 3-1-4 kodu iki bulmacada; ipucu 4 kez veriliyor, Mahzen'deki "hane avı" zaten kullanılmış kodu ödüllendiriyor

- **Kategori:** akış / sıra (ipucu bulmacadan sonra)
- **Konum:**
  - `scripts/autoload/echo_manager.gd:43-70` (yarık yankısı "Sayı: üç, bir, dört", balkon teleskobu "Halkanın ilk hanesi: üç. Gerisini ileride aramalıyım.")
  - `awakening_passage` SequenceShrine `awakening_passage_rings` (3,1,4)
  - `awakening_seal` kod mührü 314 (`awakening_memory_code`) + `awakening_seal_echo_recall.gd` (kodu tekrar söyler)
  - `scenes/rooms/awakening_crypt.tscn` (sayfa: "Halkanın İkinci Hanesi … 1", yatak: "üçüncü hanesi 4", hedef: "Halkanın hanelerini topladın. Defteri oku.")
- **Sorun:**
  - Geçit halkaları ve mühür kodu aynı sayı. Bu sayı: (a) geçitteki yarık yankısında, (b) mühür odasındaki hatırlama yankısında, (c-d) Balkon + Mahzen'de parça parça veriliyor.
  - Balkon teleskobu "gerisini ileride aramalıyım" diyerek oyuncuyu bir avın başlangıcına sokuyor. Ama av bittiğinde kod hiçbir kilidi açmıyor; ya zaten çözülmüş, ya da geçitteki yankı kodu doğrudan vermiş.
  - Oyuncu Balkon kolunu sonradan yaparsa ipucu bulmacadan sonra gelmiş oluyor. Önce yaparsa bile geçit yankısı kodu yine söylediği için emek boşa gidiyor.
- **Oyuncuya etkisi:**
  - İkinci bulmaca (mühür kodu) bulmaca değil, tekrar oluyor.
  - "Haneleri topladın, defteri oku" görevi bir şey açmıyor; oyuncu "bu ne işe yaradı?" diye kalıyor.
  - Yarım kalmış bir yan görev hissi bırakıyor.
- **Kanıt (adım adım):**
  1. Uyanış → Geçit: yarık yankısı "üç, bir, dört" → halkaları 3-1-4 çevir → geçildi.
  2. Mühür: yankı yeniden 3-1-4 hatırlatır → 314 gir → geçildi.
  3. Geri dönüp Balkon (hane 3) → Mahzen (hane 1, hane 4): hedef "Defteri oku". Kilitli bir şey yok.
- **Önerilen düzeltme:**
  - (a) **Küçük:** mühür kodunu farklı bir sayı yap (ör. Balkon+Mahzen hanelerinden çıkan yeni 3 hane) ve geçit yankısı sadece geçidi çözsün. Mühür hatırlatma yankısı (`awakening_seal_echo_recall`) yalnızca "haneler Balkon ve Mahzen'de" diye yönlendirsin.
  - Böylece Balkon/Mahzen kolu ana yolun **zorunlu ve anlamlı** parçası olur, FA1-001'deki "boşa gitme" de çözülür. Ama bu durumda kol yan oda olmaz; SIDE_ROOM_HUB kararı FA1-001 ile birlikte verilmeli (bkz. Yeniden tasarım).
  - (b) **Alternatif:** Balkon/Mahzen hane avını tamamen kaldır, oraya lore + nook bırak.
  - Kullanıcı kararı gerekiyor: kol zorunlu mu, isteğe bağlı mı?

### FA1-003 [P1] Mühür parçaları kaçırılabilir; oyuncu Çekirdek'e kadar gidip iki bölge geri yollanıyor

- **Kategori:** akış / softlock benzeri geri dönüş
- **Konum:**
  - `scenes/rooms/library_forbidden_wing.tscn` (Shard1 x440, `grant_world_flag = &"seal_shard_1"`, sadece etkileşimle alınıyor)
  - `scenes/rooms/mirrors_shrine.tscn` (Shard2 x800)
  - `scripts/world/room_transition.gd:363-367` (çekirdek kapısı uyarısı)
  - `scripts/autoload/ending_manager.gd:16-17` (`can_begin_final` parça ister)
  - `scripts/world/core_crystal.gd` (eksik listesi)
- **Sorun:**
  - Parçalar hiçbir kapıyı kilitlemiyor. Oyuncu ODA 16 ve 30'dan parçayı almadan geçebiliyor; ikisinde de dikkat yetenek pikabına ve mühür/bariyerlere odaklı.
  - Çekirdek kapısı yalnızca **ilk denemede** "Mühür parçaların eksik. Böyle girersen geri döneceksin." diyor ve `return` ediyor. İkinci denemede içeri alıyor (`warned_core_shards` her can için bir kez).
  - Kristal sonra eksikleri sayıyor; oyuncu ODA 16'ya (Kütüphane) ve/veya ODA 30'a (Aynalar) dönmek zorunda kalıyor.
- **Oyuncuya etkisi:**
  - Oyunun en son anında 20+ oda geri gitmek, finalin hemen önünde akışı kırıyor.
  - Hızlı seyahat (günlük haritası) yumuşatıyor ama oyuncunun nereye gideceğini bilmesi gerekiyor.
  - "Geri döneceksin" uyarısından sonra içeri almak da çelişkili.
- **Kanıt:**
  1. ODA 16'da Ruh Kesimi'ni al, Shard1'e dokunmadan mühürleri kes ve geç.
  2. ODA 30'da atılışı al, bariyerlerden geç, Shard2'yi alma.
  3. ODA 37 kapısı: uyarı. Tekrar bas: giriş.
  4. Kristal: eksik parçalar listesi, final başlamıyor.
- **Önerilen düzeltme (küçük):**
  - (a) Parçayı yetenek pikabıyla aynı etkileşimde ver (SoulSlash alınınca `seal_shard_1` de set edilsin; ShadowDash ile `seal_shard_2`). Ya da
  - (b) parçayı odanın çıkış kapısına `required` yap ("Kırık mühür yarısı hâlâ burada; onu almadan gitmem").
  - Ek olarak kristalin eksik mesajı "Yasak Kanat (Kütüphane)" / "Ayna Tapınağı" adını versin ve günlük haritasında o oda işaretlensin.
  - (b) en az kod değişikliğiyle en net çözüm.

### FA1-004 [P2] HUD hedefleri bulmaca cevaplarını doğrudan veriyor (AN2-016 madde 3, hâlâ açık)

- **Kategori:** hedef
- **Konum:**
  - `scripts/story/campaign_objectives.gd` `_BY_ROOM`. Örnekler: `library_witness` "rakamları saat, çiçek, mühür sırasıyla gir", `decay_garden` "Çiçekleri camda okuduğun sırayla aç", `experiment_cells` "Hücre A ve B kayıtlarını oku…".
  - `scripts/autoload/puzzle_manager.gd` `explicit` ipuçları, ör. `library_shelf_order` "Ses, mühür, çiçek. Bu sıra tahtayı indirir.", `library_clockroom` "üç, dokuz ve altı".
- **Sorun:** Kademeli ipucu sistemi (goal → orientation → explicit) var. Ama HUD hedefi bazı odalarda zaten "explicit" seviyesinde. Oyuncu ipucu istemeden çözüm sırasını görüyor.
- **Oyuncuya etkisi:** Bulmaca hissi azalıyor ("acayip kolay"). Ters yönde, hedef ile ipucu sistemi farklı şey söylediğinde kafa karışıyor.
- **Kanıt:** `library_witness` odasına gir; HUD hedefi tam sırayı yazıyor, ipucu düğmesine basmaya gerek yok.
- **Önerilen düzeltme:** HUD hedefi her zaman `goal` seviyesinde kalsın, sıra ve rakamlar yalnızca ipucu kademesinde açılsın. Bu kullanıcı kararı (AN2-016 madde 3). Teknik iş küçük, metin işi orta.
- **Not:** AN2-016 madde 2 ("A, B ve C") **düzelmiş**: artık "A ve B" (`puzzle_manager.gd:706-708`, `campaign_objectives.gd:15`).

### FA1-005 [P2] 8 nook erken odalarda ama geç yetenek gerektiriyor; S.'nin Odası kilidi eksikleri söylemiyor

- **Kategori:** akış / geri dönüş
- **Konum:**
  - `scripts/world/nook_record.gd:5` (`TOTAL := 8`)
  - nook odaları: balcony, crypt, decay_catacombs, decay_cistern, library_hall, experiment_cells, experiment_observation, library_forbidden_wing
  - `scripts/main.gd:62` (s_room kapısı `nooks: 8, ability: ability_shadow_dash`)
  - `scripts/world/room_transition.gd:344` (`"Kayıtlar %d/%d. Geri dönüş köşelerinde eksik kayıtlar var."`)
- **Sorun:** Nook'ların çoğu ODA 02-24 arasında ama Ruh Kesimi (ODA 16) veya Gölge Atılması (ODA 30) gerektiriyor. Tamamlamak için Aynalar'dan Uyanış'a kadar geri dönmek gerekiyor. Kapı mesajı yalnız sayıyı veriyor, hangi odada eksik olduğunu söylemiyor.
- **Oyuncuya etkisi:** İsteğe bağlı içerik; ana yolu bloklamıyor. Ama tamamlayıcı oyuncu 8 bölgeyi tek tek gezip arıyor. "Hangisi eksik?" sorusunun cevabı oyunda yok.
- **Kanıt:** 7/8 nook ile Uyanış x980 kapısı → "Kayıtlar 7/8. Geri dönüş köşelerinde eksik kayıtlar var." Oda adı yok.
- **Önerilen düzeltme (küçük):**
  - Kilit mesajına ve günlük haritasına eksik nook'ların oda adlarını ekle (`nook_flags()` zaten oda bazlı).
  - Nook'ların bulunduğu odaları haritada "◇" ile işaretle.
  - Radikal değişiklik gerekmiyor; geri dönüş metroidvania tasarımının parçası, yeter ki yönlendirme olsun.

### FA1-006 [P2] Final sonrası "Devam": bayat hedef + kristal "sustu" çelişkisi; Yeni Oyun yönlendirmesi yok

- **Kategori:** hedef / kayıt
- **Konum:**
  - `scripts/story/final_sequence.gd:480-497` (`_flag(&"game_completed")`, `commit_save(&"final")`, başlığa dönüş)
  - `scripts/story/campaign_objectives.gd:23` (`"core": "Yankını plakaya bırak; dalgaları yen, sonra kristale yeniden dokun."`)
  - `scripts/world/core_crystal.gd:18-21` ("Kristal sustu…")
- **Sorun:** `campaign_objectives.gd` içinde `game_completed` için bir durum yok (grep: bayrak yalnızca main.gd, game_state.gd, final_sequence.gd ve core_crystal.gd'de geçiyor). Final sonrası kayıt yüklendiğinde HUD ve başlık kartındaki "Hedef:" satırı hâlâ kristale dokunmayı söylüyor.
- **Oyuncuya etkisi:** Oyunu bitiren oyuncu "Devam"a basınca bitmemiş gibi bir hedef görüyor, kristal konuşmuyor. "Bölüm I bitti, Bölüm II bekleniyor" bilgisi yok.
- **Kanıt:** Final → başlık → kart "Hedef: Yankını plakaya bırak…" (başlık `title_screen.gd:451-453` `get_current_objective` gösteriyor). Final sonrası devam noktasının tam olarak hangi oda olduğu **DOĞRULANMADI** (commit_save(&"final") konumu).
- **Önerilen düzeltme (küçük):** `get_current_objective` başında `game_completed` ise "Bölüm I tamamlandı. Kalan kayıtlar ve S.'nin Odası seni bekliyor." gibi bir satır dön. Başlık kartında "BÖLÜM I SONU ✓" göster.

### FA1-007 [P2] `UiGate.set_ending(true)` hiç çağrılmıyor (AN2-011 hâlâ açık)

- **Kategori:** bayrak
- **Konum:** `scripts/autoload/ui_gate.gd:69`. Çağrılar yalnızca `set_ending(false)`: `ending_manager.gd:52`, `ending_manager.gd:70`, `save_manager.gd:44`.
- **Sorun:** ENDING katmanı hiçbir zaman aktif olmuyor. `mobile_input_manager.gd:206` `_is_ending_active()` bunu `EndingManager.current` ve `FinalSequence.is_running` ile telafi ediyor; final sırasında `set_cutscene(true)` da var. Şu an kullanıcıya görünen bir hata yok.
- **Oyuncuya etkisi:** Yok (gizli). Sadece ileride UiGate'e güvenen yeni kodda risk var.
- **Önerilen düzeltme:** `EndingManager.trigger` başında `UiGate.set_ending(true)`. Ya da ENDING katmanını tamamen kaldırıp tek kaynağı `EndingManager.current` yap. 1 satır.

### FA1-008 [P2] Kapı/spawn adları yanıltıcı (bakım riski, akış testlerini zorlaştırıyor)

- **Kategori:** akış (bakım)
- **Konum:**
  - `decay_vines.tscn:123-131` (`ExitToSeal` → aslında `awakening_vigil`)
  - `decay_garden` `ExitToWeight` → `decay_shilda_wall`
  - `decay_weight` spawn `from_garden`
  - `library_witness` spawn `from_page`
  - `library_page` `BackWitness`
  - `awakening_seal` spawn `from_decay`
- **Sorun:** Oda sırası revizyonlardan sonra düğüm adları eski sıraya göre kalmış. Sonda: 94 kenarın hepsi doğru karşı kapıya iniyor, yani **işlevsel hata yok**.
- **Oyuncuya etkisi:** Yok. Geliştirici ve ajanlar için yanlış oda grafiği çıkarma riski var (01_ROOM_MATRIX gibi bayat belgeler bundan doğmuş).
- **Önerilen düzeltme:** Toplu yeniden adlandırma, target_spawn_id referanslarıyla birlikte. Düşük öncelik.

### FA1-009 [P2] `from_mirror` spawn'ı ölü kod (AN2-021 hâlâ açık)

- **Kategori:** bayrak / akış
- **Konum:** `scripts/autoload/room_manager.gd:665` (`_setup_m3_mechanics` içinde `from_mirror`)
- **Sorun:** Hiçbir kapı bu spawn'a gitmiyor (kapı sondası: 0 eşleşme).
- **Öneri:** Kaldır. 1-3 satır.

### FA1-010 [P2] Bayat akış belgesi: `docs/qa/release-readiness/01_ROOM_MATRIX.md`

- **Kategori:** hedef (dokümantasyon)
- **Konum:** `docs/qa/release-readiness/01_ROOM_MATRIX.md` (v1.12.2, 40 oda, eski graf)
- **Sorun:** 47 odalı güncel graf yerine eski sırayı anlatıyor. Ajanlar ve QA buna bakarak yanlış "sıra hatası" raporlayabilir.
- **Öneri:** Başına "BAYAT (v1.12.2) — güncel tablo: docs/qa/full-audit-2026-12/fa1_flow.md" notu ekle, ya da tabloyu bu rapordaki tabloyla değiştir.

---

## Önceki denetimlerin doğrulaması

| Bulgu | Durum (v1.20.9 kodu) | Kanıt |
|---|---|---|
| AN2-001 (P0, diken yeniden ölüm) | **Düzelmiş** | `blood_thorn.gd:167-178` plakalı dikende yalnız `is_live` reddediyor |
| AN2-003 (sayfa bulmacası geri tuşu) | **Düzelmiş** | `page_order_puzzle` grubu + `close_puzzle()`; `mobile_input_manager.gd:221-223` |
| AN2-004 (sarnıç DrainThorn) | **Düzelmiş** | `decay_cistern.tscn:147-153` `solve_on_death` yok, `puzzle_hint` var |
| AN2-005 (Devam'da ruh odası) | **Düzelmiş** | `room_manager.gd:531` `SoulManager.ensure_room` |
| AN2-006 (ters kontrol + atılış) | **Düzelmiş** | `player_controller.gd:676/680` invert_x |
| V2-001 (yankı anahtarı çarpışma) | **Düzelmiş** | `echo_switch.gd` `cs.position = Vector2(0, -14)` |
| AN2-016 m.1 (yetki kaydı yönlendirmesi) | **Düzelmiş** | `page_order_puzzle.gd` "…Deney hücrelerini geçince bulursun." |
| AN2-016 m.2 ("A, B ve C") | **Düzelmiş** | `puzzle_manager.gd:706-708` |
| AN2-016 m.3 (HUD cevap veriyor) | **Açık** (kullanıcı kararı) | → FA1-004 |
| AN2-011 (set_ending) | **Açık** (zararsız) | → FA1-007 |
| AN2-021 (from_mirror) | **Açık** | → FA1-009 |
| AN2-017, AN2-019 | Yanlış alarm (an2_verify ile aynı görüş) | s_room yetenek kontrolü doğru |
| AN2-023 (yazılmayan `*_open` bayrakları) | Kısmen | Yazılan: yalnız `decay_vine_open`, `decay_archive_open` (`puzzle_manager.gd:72-75`). Okunanların tümü **DOĞRULANMADI**. Kapılar `required_puzzle` ile çalıştığı için akışı bloklamıyor (graf denetimi PASS) |

## Kontrol edilen ve sorun bulunmayan alanlar

- **Softlock:** Her yan oda ana yola dönüyor. Her kapının hedef odası ve spawn'ı var. Kapılar arası mesafe ≥ 96 px. Her odada güvenli spawn var (`room_graph_audit`).
- **Yetenek sırası:** ODA 14-27 arasında atılış gerektiren kapı yok. Atılış gerektiren ilk engel ODA 30'dan (Ayna Tapınağı, yeteneğin alındığı oda) sonra. Ruh Kesimi mühürleri de alındığı odada (ODA 16).
- **Hızlı seyahat:** Geçiş, ölüm, sahiplenme ve çekirdek savunması sırasında engelli. Örneklenen odalarda `default` spawn sol kenarda (x≈120-140), kapılar ve gate'ler sağda. Kapı atlatma yok (tüm odalar için **DOĞRULANMADI**: awk örneklemi eksik kaldı).
- **Kaydet/yükle:** `enter_room` her girişte checkpoint + `save_game`. Devam (`apply_initial_room`) resume noktası ve ruh odası doğru. v1.9.0 eski kayıtları yükleniyor (audit PASS).
- **Bahçe kovalamacası:** Kapı kovalamaca bitene kadar kilitli, iki vuruşta bitiyor (audit PASS).
- **Final:** `core_crystal` eksikleri listeliyor → savunma → `EndingManager.trigger` → `FinalSequence` → jenerik → `game_completed` + `commit_save(&"final")` → başlık. Final tekrar tetiklenemiyor (`core_crystal.gd:18`).

---

## Yeniden tasarım önerileri

Radikal bir oda sırası değişikliği **gerekmiyor**: Çürüme → Kütüphane → Deney → Aynalar → Çekirdek omurgası mantıklı ve yetenek sırası doğru. Sorunlar Uyanış'ın ilk 6 odasında ve finalin hemen önünde yoğunlaşıyor.

### Öneri A — Uyanış bölgesi (FA1-001 + FA1-002 birlikte), önerilen

Balkon/Mahzen kolunu **anlamlı ve zorunlu** yapıp kodu ayır:

```
01 awakening ──► 02 awakening_passage (halkalar 3-1-4, ipucu yarık yankısı)
                     │
                     ▼
03 awakening_balcony (teleskop: yeni kodun 1. hanesi)
                     │
04 awakening_crypt (2. ve 3. hane; çıkış = mühür odasına iç kapı, Çürüme duvarı kısayolu ayrı kalır)
                     │
05 awakening_seal (YENİ kod, ör. 7-2-5 — yalnız Balkon+Mahzen hanelerinden)
06 awakening_vigil ─► bellroom (yan)
07 decay_vines …
```

- Geçit ve mühür farklı kodlar. Her ipucu tam bir kez veriliyor.
- `awakening_seal_echo_recall` kodu söylemek yerine "haneler balkonda ve mahzende" diye yönlendirir.
- Mahzen artık çıkmaz değil (mühür odasına bağlanır). Çürüme duvarı kısayolu ileride ikinci bir bağlantı olarak kalır.
- Maliyet: 2 kapı hedefi, 1 kod, 3-4 metin, `PROGRESS_ORDER` sırası, `room_graph_audit` beklentisi. Orta-küçük iş.

### Öneri B — En az değişiklik

Kolu isteğe bağlı bırak:
- `awakening_balcony`'yi `SIDE_ROOM_HUB`'a ekle (01A/01B).
- Hane avını kaldırıp yerine lore + nook koy.
- Mahzen çıkışına "öbür taraftan örülü" satırını ekle.
- Kod tekrarı (3-1-4 iki bulmaca) kalır ama artık "boşa av" yok.

Kullanıcı A ile B arasında seçim yapmalı: **ilk bölge kısa ve doğrusal mı olsun, yoksa küçük bir keşif bulmacası mı içersin?** Benim önerim A, çünkü Uyanış'taki tek gerçek "bulmaca keşfi" anı bu kol.

### Öneri C — Final hazırlığı (FA1-003)

- Mühür parçası = odanın çıkış kapısında `required`, ya da yetenek pikabıyla birlikte otomatik verilir.
- Çekirdek kapısı uyarıyı verdikten sonra **içeri almasın** ("geri döneceksin" ile tutarlı). Uyarı da eksik parçanın odasını söylesin.

### Öneri D — Geri dönüş içeriği (FA1-005, FA1-006)

- Günlük haritasında eksik nook'ları göster. Kilit mesajında oda adı ver.
- Final sonrası hedef: "Bölüm I tamamlandı — kalan kayıtlar: X/8".
