# AN2 — Oyun Mantığı, Bulmaca ve Seviye Akışı Denetim Raporu

**Proje:** The Room Remembers (`v1.20.6`, Godot 4.7.2 / GDScript)  
**Denetçi:** AN2 (Oyun Mantığı & Seviye Akışı)  
**Kapsam:** 47 oda grafiği, kritik yol, bulmaca/ipucu çözülebilirliği, ölüm/ceset/lanet/yankı/kayıt durum makineleri, PC & Android dokunmatik kontroller, `scripts/dev/*_audit.gd` kapsama analizi ve `C:/tb/aud` sonuçları.  
**Kısıt:** Yalnızca salt-okunur kod ve sahne analizi yapılmıştır; oyun koduna dokunulmamıştır.

---

## 1. Özet

### Kritik Yol Özeti (`awakening` → `core` / `BÖLÜM I SONU`)
Oyunun ana omurgası **37 ana oda** (`ODA 01`..`ODA 37`) ve **10 çıkmaz/kısayol yan oda** olmak üzere **47 odadan** oluşur (tamamı `main.tscn` içinde yüklü, `awakening` başlangıcından graf olarak %100 erişilebilir, kırık `ext_resource` / kırık `NodePath` / tek yönlü çıkmaz kapı **yoktur**):

1. **Bölge 1 — Uyanış (5 ana + 3 yan):** `awakening` → `awakening_passage` → `awakening_seal` (kod `314` + 2 ceset) → `awakening_vigil` (Shilda tanışma + iz gölgesi). *(Yan: `awakening_balcony`, `awakening_crypt`, `awakening_bellroom`, geç oyun: `awakening_s_room` [8/8 kayıt]).*
2. **Bölge 2 — Çürüme (5 ana + 3 yan):** `decay_vines` → `decay_weight` → `decay_greenhouse` → `decay_shilda_wall` → `decay_garden` (`7-2-9` çiçek sırası). *(Yan: `decay_catacombs`, `decay_cistern`, `decay_rootworks`).*
3. **Bölge 3 — Kütüphane (7 ana + 1 yan):** `library_hall` → `library_witness` (kod `235`) → `library_clockroom` (`3-9-6` kadran) → `library_page` (5 kart sırası) → `library_upper_stacks` → **`library_forbidden_wing` (`Ruh Kesimi` + `1. Mühür Parçası`)** → `library_reading_cell`. *(Yan: `library_archive_vault`).*
4. **Bölge 4 — Deney (7 ana + 1 yan):** `experiment_cells` → `experiment_intake` → `experiment_circuit` → `experiment_authority` (kod `418`) → `experiment_quarantine` → `experiment_core_conduit` → `experiment_observation`. *(Yan: `experiment_twin_lab`).*
5. **Bölge 5 — Aynalar (7 ana + 1 yan):** `mirrors_reverse` (ters yön) → `mirrors_dual` (ayna yankı + ceset) → `mirrors_gallery` → `mirrors_unbroken` (Shilda yüzleşmesi) → `mirrors_labyrinth` → **`mirrors_shrine` (`Gölge Atılması` + `2. Mühür Parçası`)** → `mirrors_1927` (`Gece Yürüyüşü`). *(Yan: `mirrors_inverse_hall`).*
6. **Bölge 6 — Çekirdek (6 ana + 1 yan):** `core_threshold` → `core_ascent` → `core_seal_chamber` → `core_memory_vault` → `core_bloom_garden` → **`core` (`CoreCrystal` + `CoreDefense` → `FinalSequence` → `BÖLÜM I SONU`)**. *(Yan: `core_last_record`).*

### Bulgu Dağılımı

| Önem | Adet | Tanım |
| --- | ---: | --- |
| **P0** | **3** | Kalıcı softlock, ilerleme/mekanik kırılması veya Android kilitli ekran hatası |
| **P1** | **14** | Oyuncuyu şaşırtan, akışı ciddi yavaşlatan, kayıt kaybeden veya yarışı tetikleyen mantık/kontrol/ipucu hatası |
| **P2** | **10** | Kod hijyeni, sinyal sızıntısı, ölü kod/bayrak ve audit kapsam boşluğu |
| **Toplam** | **27** | Tamamı dosya:satır kanıtlı bulgu |

### En Kötü 10 Bulgu

| Sıra | ID | Önem | Tür | Oda / Sistem | Kısa Özet |
| ---: | --- | --- | --- | --- | --- |
| 1 | **AN2-001** | **P0** | `softlock` | `awakening_bellroom` | Ceset sınırı kırpılması sonrası `trial_awakening_bellroom` Yankı Sınavı **kalıcı softlock** (`solve_on_death` dikeni kapatıyor, başka ölüm kaynağı yok; `echo_trials_audit` hile yaparak kaçırıyor). |
| 2 | **AN2-002** | **P0** | `kontrol` | `mirrors_dual` + tüm `echo_altar` | Android dokunmatik "tap-to-interact" `MobileInputManager.interact_pressed` sinyalini hiç yaymıyor → `EchoTwin` dokunmatikte `interact` kaydedemiyor ve `echo_lever` çekemiyor (`mirrors_dual` öğretilen çözümü kırık). |
| 3 | **AN2-003** | **P0** | `kontrol` | `library_page` | Android geri tuşu `PageOrderPuzzle`'ı kapatamıyor (`"page_puzzle"` vs `"library_page_puzzle"` grup uyuşmazlığı + `close_puzzle()` vs `_hide_puzzle()` metot adı uyuşmazlığı). |
| 4 | **AN2-004** | **P1** | `softlock` | `decay_cistern` | `DrainThorn` `solve_on_death` kullandığı için Page 1 alınmadan ceset kırpılırsa diken yalan söyleyip ölümü reddediyor ve `Page1` normal yoldan kilitleniyor. |
| 5 | **AN2-005** | **P1** | `mantık` | 4 ruh odası (`library_hall` vb.) | `RoomManager.apply_initial_room()` `SoulManager.ensure_room()` çağırmıyor; "Devam Et" ile bu 4 odada başlayan oyuncu ruh düşmanlarını hiç göremiyor (çıkıp geri girene dek). |
| 6 | **AN2-006** | **P1** | `kontrol` | `mirrors_reverse`, `mirrors_inverse_hall` | `_on_dash()` ve dokunmatik kaydırma `invert_x`'i yoksayıyor; ters yönlü odalarda ileri yürürken atılmak Noroi'yi geriye (tehlikeye) fırlatıyor. |
| 7 | **AN2-007** | **P1** | `kontrol` | Dokunmatik Ruh Kesimi | Dokunmatikte Kılıç tuşuna basılı tutup Ruh Kesimi yaparken ilk dokunuşta hemen normal kılıç saldırısı çıkıyor (+1.5 lanet cezası, Shilda'ya yanlışlıkla vurma riski, cooldown göstergesi yok). |
| 8 | **AN2-008** | **P1** | `mantık` | `RoomManager` / `CurseManager` / `UiGate` | `CurseManager.possessing` kapı geçişi ve hızlı seyahatle yarışıyor; ref-count'suz `UiGate._cutscene` ele geçirme sekansı sürerken erken sıfırlanabiliyor; `_reload_committed` çift spawn/kayıt yapıyor. |
| 9 | **AN2-009** | **P1** | `mantık` | 6 `SequenceShrine` odası | `evidence_id == ""` olan 6 sıralı sunak (`awakening_crypt`, `awakening_passage`, `decay_garden`, `library_upper_stacks`, `core_memory_vault`, `core_bloom_garden`) çözümde `SaveManager.save_game()` çağırmıyor. |
| 10 | **AN2-010** | **P1** | `mantık` | `decay_vines` | `VineGate` taşınan/itilen çiçekli cesetleri algılamıyor (`corpse._persist_position` sinyal yaymıyor), oysa `VineSign` oyuncuya `"bedeni sarmaşığa taşı"` talimatı veriyor. |

---

## 2. 47 Oda Grafiği ve Kritik Yol

> **Graf Doğrulaması:** 47/47 oda `scenes/main/main.tscn` içinde mevcuttur; `awakening`'den BFS ile 47/47 odaya ulaşılır; 0 eksik hedef oda, 0 eksik spawn noktası, 0 kırık `ext_resource`/`NodePath`, 0 tek yönlü çıkmaz kapı vardır.

### Tüm 47 Odanın Tam Haritası (`RoomManager.PROGRESS_ORDER` Sırasıyla)

| # | Oda ID | Tip | Başlık | Çıkışlar ve Giriş Koşulları | İçindeki Bulmaca / Mekanik | Ödül / Koyduğu Bayrak & Bulmaca ID |
| -: | --- | --- | --- | --- | --- | --- |
| 1 | `awakening` | Ana (01) | Uyanış | `awakening_balcony` (sol), `awakening_passage` (sağ, `GateBlocker`), `awakening_s_room` (kayıt `8/8`) | Taş (`WeightStone` → `awakening_weight`) + Diken/Ceset (`awakening_corpse_plate`), Cep Saati, Hafıza Mührü | `awakening_weight`, `awakening_corpse_plate`, `pocket_watch_seen`, `awakening_mystery_seen` |
| 2 | `awakening_balcony` | Yan (01A) | Gözlem Balkonu | `awakening`, `awakening_crypt` (`awakening_balcony_crossed`) | 2 Diken ceset köprüsü + boşluk geçişi (`crossing_zone`), `NookRecord` (`balcony`, kapısız) | `awakening_balcony_crossed`, `nooks["balcony"]` |
| 3 | `awakening_crypt` | Yan (01B) | İlk Bedenler Mahzeni | `awakening_balcony`, `decay_shilda_wall` (`decay_shilda_wall_broken` kısayol) | Diken/Ceset (`awakening_crypt_bed`) + 3'lü `SequenceShrine` (`awakening_crypt_pages`), Hafıza Mührü, `NookRecord` (`crypt`) | `awakening_crypt_bed`, `awakening_crypt_pages`, `truth_fragment_crypt`, `nooks["crypt"]` |
| 4 | `awakening_passage` | Ana (02) | Kırık Geçit | `awakening`, `awakening_seal` (`awakening_passage_rings`) | Yankı kodu (`314`), Diken + `SequenceShrine` (`awakening_passage_rings`), `MemoryHazard` | `awakening_passage_rings`, `memory_codes["awakening"]="314"` |
| 5 | `awakening_seal` | Ana (03) | Mühürlü Eşik | `awakening_passage`, `awakening_vigil` (`awakening_memory_code`) | 2 ceset plakası (`awakening_seal_weight`, `awakening_seal_second`) → `GateBlocker` + 3 haneli `MemorySeal` (`314`) + yankı hatırlatıcı | `awakening_seal_weight`, `awakening_seal_second`, `awakening_memory_code` |
| 6 | `awakening_vigil` | Ana (04) | Nöbet Odası | `awakening_seal`, `decay_vines` (`awakening_vigil`), `awakening_bellroom` (yan) | Shilda ilk konuşma (3 soru → güven ±1) + İz Gölgesi (`vigil_shades`), Kırık Anı (`uyanis`) | `vigil_talk_done`, `awakening_vigil_trace`, `awakening_vigil`, `vigil_parted`, `memory["uyanis"]` |
| 7 | `awakening_bellroom` | Yan (04A) | Sessiz Çanlar | `awakening_vigil` | Diken/Ceset (`solve_on_death`) + `EchoAltar` + oyuncu plakası → `BellShrine` + **`EchoTrial`** | `awakening_bellroom_*`, `awakening_bellroom`, `trials["trial_awakening_bellroom"]` *(P0 softlock riski)* |
| 8 | `decay_vines` | Ana (05) | Sarmaşık Yolu | `awakening_vigil`, `decay_weight`, `decay_catacombs` (yan) | `FlowerSource` + `MemoryHazard` + `VineGate` + `VinePuzzleLever`, Kırık Anı (`decay`) | Sarmaşık yanması, `memory["decay"]` |
| 9 | `decay_catacombs` | Yan (05A) | Kemik Mahzeni | `decay_vines` | Çiçekli ceset feneri ile 3 `HiddenSymbol` (`5-8-6`) + köprü dikeni → `CodeSeal` (`586`), Hafıza Mührü, `NookRecord` (`catacombs`) | `decay_catacomb_seal`, `truth_fragment_lockdown`, `nooks["catacombs"]` |
| 10 | `decay_weight` | Ana (06) | Ağırlık Salonu | `decay_vines`, `decay_greenhouse`, `decay_cistern` (yan) | `WeightStone` (`decay_weight_latch`) + `ResetLever` + Diken/Ceset (`decay_weight_corpse`) → `GateBlocker` | `decay_weight_latch`, `decay_weight_corpse`, `decay_weight_latched` |
| 11 | `decay_cistern` | Yan (06A) | Sarnıç | `decay_weight` | `WaterLevel` + 3 vana + Diken/Ceset tahliye (`decay_cistern_drain`) + 3 `PagePickup` → `decay_cistern`, `NookRecord` (`cistern`) | `cistern_page_1..3`, `decay_cistern`, `ev_cistern_diary`, `nooks["cistern"]` *(P1 softlock/yalan diken)* |
| 12 | `decay_greenhouse` | Ana (07) | Sera | `decay_weight`, `decay_shilda_wall` (`decay_greenhouse`) | 3 saksı + gölge ipucu (`greenhouse_pots`), doğru saksı dikeni (`decay_greenhouse_pot`), cam yazıt (`7-2-9` ipucu) | `decay_greenhouse_pot`, `decay_greenhouse` |
| 13 | `decay_shilda_wall` | Ana (08) | Çatlak Duvar | `decay_greenhouse`, `awakening_crypt` (`decay_shilda_wall_broken`), `decay_garden` (`decay_shilda_wall_broken`) | Shilda karşılaşma/kırılma duvarı (`cracked_wall`), lanet bulutu + diken | `decay_shilda_wall_broken`, Shilda karşılaşma akışı |
| 14 | `decay_garden` | Ana (09) | Solmuş Bahçe | `decay_shilda_wall`, `library_hall`, `decay_rootworks` (yan) | Çiçekli ceset ışığı (`HiddenSymbol` `2/9/7`) → `SequenceShrine` (`7-2-9`) → `GateBlocker`, Shilda güven sahnesi, Hafıza Mührü | `decay_garden_bloom`, `decay_archive_open`, Shilda güven/delil |
| 15 | `decay_rootworks` | Yan (09A) | Kök Damarları | `decay_garden` | Diken/Ceset + `WeightStone` + su/vana + `RootShrine` + **`EchoTrial`** | `decay_rootworks_*`, `decay_rootworks`, `trials["trial_decay_rootworks"]` |
| 16 | `library_hall` | Ana (10) | Hafıza Kütüphanesi | `decay_garden`, `library_witness` (`library_catalog`) | 2 delil kartı → `SequenceShrine` (`saat-cicek-muhur` → rakam `2`), Parçalanmış Ruhlar, Hafıza Mührü, `NookRecord` (`hall`) | `library_hall_shelves`, `library_catalog`, `ev_hall_shelf_digit`, `nooks["hall"]` |
| 17 | `library_witness` | Ana (11) | Üç Tanık | `library_hall`, `library_clockroom` (`library_witnesses`) | Diken/Ceset + `EchoAltar` + 3 tanık kodu (`235`) → `CodeSeal` | `library_witness_corpse`, `library_witness_echo`, `library_witnesses` |
| 18 | `library_clockroom` | Ana (12) | Saatler Odası | `library_witness`, `library_page` (`library_clockroom`) | 2 sıralı saat (`1927`→3, `1995`→9, cep saati→6) → `DialPuzzle` (`3-9-6`), Kırık Anı (`kutuphane`) | `library_clock_dials`, `library_clockroom`, `memory["kutuphane"]` |
| 19 | `library_page` | Ana (13) | Unutulmuş Sayfa | `library_clockroom`, `library_upper_stacks` (`library_page_order`) | 5 kartlık kronolojik sıralama UI (`PageOrderPuzzle`) | `library_page_order` *(P0 Android geri tuşu bozuk)* |
| 20 | `library_upper_stacks` | Ana (14) | Üst Raflar | `library_page`, `library_forbidden_wing` (`library_shelf_order`), `library_archive_vault` (yan) | `SequenceShrine` (`library_shelf_order`, köprü indirir), Parçalanmış Ruhlar, NPC yankı | `library_shelf_order` |
| 21 | `library_archive_vault` | Yan (14A) | Kayıt Mahzeni | `library_upper_stacks` | Diken/Ceset + `EchoAltar` + `DialPuzzle` + `VaultShrine` + **`EchoTrial`** | `library_archive_vault_*`, `library_archive_vault`, `trials["trial_library_archive_vault"]` |
| 22 | `library_forbidden_wing` | Ana (15) | Yasak Kanat | `library_upper_stacks`, `library_reading_cell` (`soul_seal_forbidden_2`) | **`AbilityPickup` (`Ruh Kesimi`)** + **`1. Mühür Parçası`** + 2 sıralı `SoulSeal`, Hafıza Mührü, `NookRecord` (`forbidden`) | `ability_soul_slash`, `seal_shard_1`, `soul_seal_forbidden`, `soul_seal_forbidden_2`, `truth_fragment_protocol`, `nooks["forbidden"]` |
| 23 | `library_reading_cell` | Ana (16) | Okuma Hücresi | `library_forbidden_wing`, `experiment_cells` (`library_reading_cell`) | `SoulSeal` (`library_reading_cabin`) + `ReadingCellShade` + sıralı kalıntı | `library_reading_cabin`, `library_reading_cell` |
| 24 | `experiment_cells` | Ana (17) | Gözlem Hücreleri | `library_reading_cell`, `experiment_intake` (`experiment_cells_seen`) | 3 hücre (A, B, C) diken/plaka/beat, Hafıza Mührü, tek kapılı `NookRecord` (`cells` + `SoulSeal` `nook_cells_gate`) | `experiment_cell_a/b/c`, `experiment_cells_seen` (A+B ile açılır!), `nooks["cells"]` |
| 25 | `experiment_intake` | Ana (18) | Kabul Odası | `experiment_cells`, `experiment_circuit` (`experiment_intake`) | 2 sıralı kalıntı (`Denek 14`, son hane `8`) + `SoulSeal` + 2 `WeightStone` & 2 plaka → `GateBlocker` | `experiment_intake_seal`, `experiment_intake_corpse`, `experiment_intake_stone`, `experiment_intake` |
| 26 | `experiment_circuit` | Ana (19) | Yankı Devresi | `experiment_intake`, `experiment_authority` (`experiment_circuit`), `experiment_twin_lab` (yan) | `EchoAltar` devresi, Kırık Anı (`deney`) | `experiment_circuit`, `memory["deney"]` |
| 27 | `experiment_twin_lab` | Yan (19A) | İkiz Laboratuvarı | `experiment_circuit` | Diken/Ceset + `EchoAltar` + `SoulSeal` + `TwinShrine` + **`EchoTrial`** | `experiment_twin_lab_*`, `experiment_twin_lab`, `trials["trial_experiment_twin_lab"]` |
| 28 | `experiment_authority` | Ana (20) | Yetki Masası | `experiment_circuit`, `experiment_quarantine` (`experiment_authority`) | 3 haneli yetki mührü (`418`, ipuçları: A=4, B=1, Kabul=8) + Shilda/Yetki beat | `experiment_authority`, hikâye bayrakları |
| 29 | `experiment_quarantine` | Ana (21) | Karantina Mahzeni | `experiment_authority`, `experiment_core_conduit` (`experiment_quarantine_done`) | Lanet bulutları + Parçalanmış Ruhlar (tüm ruhlar temizlenince açılır) | `experiment_quarantine_done`, ruh ilerlemesi |
| 30 | `experiment_core_conduit` | Ana (22) | Ruh Damarları Kanalı | `experiment_quarantine`, `experiment_observation` (`experiment_conduit`) | 3 `SoulSeal` damarı (`experiment_vein_1..3`) + kontrolcü, Hafıza Mührü | `experiment_vein_1..3`, `experiment_conduit`, `truth_fragment_conduit` |
| 31 | `experiment_observation` | Ana (23) | Gözlem Camı | `experiment_core_conduit`, `mirrors_reverse` (`experiment_observation`) | `EchoAltar` + `ObservationEcho` projektörü, Parçalanmış Ruhlar, `NookRecord` (`observation`) | `experiment_observation_projector`, `experiment_observation`, `nooks["observation"]` |
| 32 | `mirrors_reverse` | Ana (24) | Ayna Geçidi | `experiment_observation`, `mirrors_dual` (`mirrors_reverse`) | `ControlInvert` (ters X) + `MemoryHazard` + `ReachMarker`, Hafıza Mührü | `mirrors_reverse_crossed`, `mirrors_reverse` *(P1 dash ters çalışıyor)* |
| 33 | `mirrors_dual` | Ana (25) | İki Yankı | `mirrors_reverse`, `mirrors_gallery` (`mirrors_dual`) | Ayna eksenli `EchoAltar` (`mirror_axis_x=480`, plaka + `echo_lever`) + Diken/Ceset (`mirrors_dual_weight`), Kırık Anı (`aynalar`) | `mirrors_dual_echo`, `mirrors_dual_weight`, `mirrors_dual`, `memory["aynalar"]` *(P0 Android lever yankısı kırık)* |
| 34 | `mirrors_gallery` | Ana (26) | Bedenler Galerisi | `mirrors_dual`, `mirrors_unbroken` (`mirrors_gallery`) | `WeightStone` + 2 mandallı plaka (`plate_1`, `plate_3`) + ortada `SoulSeal` (`plate_2`), ölüm sayacı | `mirrors_gallery_plate_1..3`, `mirrors_gallery` |
| 35 | `mirrors_unbroken` | Ana (27) | Kırılmayan Ayna | `mirrors_gallery`, `mirrors_labyrinth` (`mirrors_unbroken`) | `EchoAltar` + `PathMimic` + Shilda yüzleşmesi (`unbroken_confrontation`) | `mirrors_unbroken_echo`, `mirrors_unbroken_mimic`, `mirrors_unbroken` |
| 36 | `mirrors_labyrinth` | Ana (28) | Yansıma Labirenti | `mirrors_unbroken`, `mirrors_shrine` (`mirrors_labyrinth_crossed`), `mirrors_inverse_hall` (yan) | Tavandaki aynadan gerçek/yalan taşları okuma + köprü dikeni + `ReachMarker` | `mirrors_labyrinth_crossed` |
| 37 | `mirrors_inverse_hall` | Yan (28A) | Ters Salon | `mirrors_labyrinth` | `ControlInvert` + `EchoAltar` + `PathMimic` + oyuncu plakası + `InverseShrine` + **`EchoTrial`** | `mirrors_inverse_hall_*`, `mirrors_inverse_hall`, `trials["trial_mirrors_inverse_hall"]` *(P1 dash ters)* |
| 38 | `mirrors_shrine` | Ana (29) | Ayna Tapınağı | `mirrors_labyrinth`, `mirrors_1927` (`mirrors_shrine_trial`) | **`AbilityPickup` (`Gölge Atılması`)** + 3 `CurseBarrier` + **`2. Mühür Parçası`** + `ReachMarker`, Hafıza Mührü | `ability_shadow_dash`, `seal_shard_2`, `mirrors_shrine_trial` |
| 39 | `mirrors_1927` | Ana (30) | 1927 Gecesi | `mirrors_shrine`, `core_threshold` (`mirrors_1927`) | `NightWalk` + gizli semboller + sıralı kalıntılar (1927 gecesi gerçeği) | `mirrors_1927` |
| 40 | `core_threshold` | Ana (31) | Son Eşik | `mirrors_1927`, `core_ascent` (`core_threshold`) | 2 köprü dikeni + lanet bulutu + `ReachMarker` + Shilda eşik beat'i, Hafıza Mührü | `core_threshold_crossed`, `core_threshold`, `core_access_granted` |
| 41 | `core_ascent` | Ana (32) | Son Merdiven | `core_threshold`, `core_seal_chamber` (`core_ascent`) | 3 sınav: `SoulSeal` (`core_ascent_seal`) + `CurseBarrier` + `EchoAltar` (`core_ascent_echo`) | `core_ascent_seal`, `core_ascent_echo`, `core_ascent` |
| 42 | `core_seal_chamber` | Ana (33) | Mühür Odası | `core_ascent`, `core_memory_vault` (`core_seal`) | 3 bağ mührü (`SoulSeal` `core_seal_bond_1..3`) + Shilda beat'i, Hafıza Mührü | `core_seal_bond_1..3`, `core_seal` |
| 43 | `core_memory_vault` | Ana (34) | Hafıza Kasası | `core_seal_chamber`, `core_bloom_garden` (`core_vault_order`), `core_last_record` (yan) | `SequenceShrine` (`core_vault_order`) + NPC yankı | `core_vault_order`, `truth_seen` |
| 44 | `core_last_record` | Yan (34A) | Son Kayıt | `core_memory_vault` | Diken/Ceset + `EchoAltar` + `SoulSeal` + `CurseBarrier` + `LastShrine` + **`EchoTrial`** | `core_last_record_*`, `core_last_record`, `trials["trial_core_last_record"]` *(P1 görünmez hedef)* |
| 45 | `core_bloom_garden` | Ana (35) | Çiçek Bahçesi | `core_memory_vault`, `core` (`core_bloom_order`) | `DashLine` + `SequenceShrine` (`core_bloom_order`) + ağırlık | `core_bloom_order`, `core_bloom_weight`, `trusted_keeper` |
| 46 | `core` | Ana (36/37) | Çekirdek | `core_bloom_garden` | `EchoAltar` (`core_entry_echo`) + `CoreDefense` dalgası + `CoreCrystal` → **`FinalSequence`** | `core_entry_echo`, `final_seal_broken`, `x_revealed`, `game_completed`, `EndingManager.Ending.PART_ONE` |
| 47 | `awakening_s_room` | Yan (Özel) | S.'nin Odası | `awakening` (giriş koşulu: `nooks = 8/8`) | 4 mekanik kapı (Ceset + Yankı + `SoulSeal` + `CurseBarrier`) → `SRoomShrine` (5 Kırık Anı yıl sırası: `1921→1923→1924→1926→1927`) | `awakening_s_room_*`, `awakening_s_room`, `ev_s_room_epilogue`, `s_room_epilogue` |

*(Not: `RoomManager.PROGRESS_ORDER` toplam 47 oda içerir; `SIDE_ROOM_HUB` 10 çıkmaz yan odayı tanımlarken `awakening_balcony` ana zincirden yan kol gibi açılıp `awakening_crypt` üzerinden `decay_shilda_wall` kısayoluna bağlandığı için kritik yol 36 zorunlu ana oda geçişinden — `awakening`'den `core`'a — oluşur; `awakening_balcony` zorunlu değildir.)*

### Opsiyonel Sistem Dalları
- **6 Yankı Sınavı (`EchoTrial`):** `awakening_bellroom`, `decay_rootworks`, `library_archive_vault`, `experiment_twin_lab`, `mirrors_inverse_hall`, `core_last_record`.
- **8 Kayıt Köşesi (`NookRecord` → `awakening_s_room`):** `awakening_balcony`, `awakening_crypt`, `decay_catacombs`, `decay_cistern`, `library_hall`, `library_forbidden_wing`, `experiment_cells` (tek kapılı olan), `experiment_observation`.
- **5 Kırık Anı (`MemoryShrine`):** `awakening_vigil` (`uyanis`), `decay_vines` (`decay`), `library_clockroom` (`kutuphane`), `experiment_circuit` (`deney`), `mirrors_dual` (`aynalar`).
- **9 Parçalanmış Ruh (`SoulManager`):** `library_hall`, `library_upper_stacks`, `experiment_quarantine`, `experiment_observation`.
- **12 Hafıza Mührü (`MemorySealPoint`):** `awakening`, `awakening_crypt`, `decay_catacombs`, `decay_garden`, `library_hall`, `library_forbidden_wing`, `experiment_cells`, `experiment_core_conduit`, `mirrors_reverse`, `mirrors_shrine`, `core_threshold`, `core_seal_chamber`.

---

## 3. Bulgular

### P0 — Kritik (Softlock / Temel Mekanik veya Kontrol Kırılması)

---

#### AN2-001 · P0 · `softlock`
- **Konum:** `awakening_bellroom` — `scenes/rooms/awakening_bellroom.tscn:50-57,141-150,196-208`, `scripts/world/blood_thorn.gd:152-154,197-198`, `scripts/world/echo_trial.gd:277-280`, `scripts/autoload/corpse_manager.gd:101-126`
- **Kanıt:**
  1. `awakening_bellroom.tscn` içinde `BellThorn` şu özelliklerle tanımlı: `puzzle_hint = &"awakening_bellroom_corpse"`, `solve_on_death = PackedStringArray("awakening_bellroom_corpse")`. Oyuncu ilk çözümde dikende ölünce `blood_thorn.gd:197-198` `PuzzleManager.mark_solved(&"awakening_bellroom_corpse")` çağırır (ayrıca `BellGate.latch_on_live = true` de hepsini çözüldü işaretler).
  2. Oyuncu daha sonra başka odalarda 3+ kez öldüğünde `CorpseManager._trim_excess()` (`corpse_manager.gd:101-126`) aktif olmayan odadaki çözülmüş plaka cesedini kırpıp ize çevirir.
  3. Oyuncu `awakening_bellroom`'a dönüp `EchoTrial` başlattığında, `echo_trial.gd:277-280` her adımda `hold_live = ["awakening_bellroom_corpse"]` için **`PuzzleManager.is_live(&"awakening_bellroom_corpse")`** şartı arar (`is_solved` kabul etmez!).
  4. Plaka `accept_player = false`, `accept_stone = false` olduğu için yalnızca ceset kabul eder. Oyuncu yeni ceset bırakmak için `BellThorn`'a dokunduğunda `blood_thorn.gd:152-154`:
     ```gdscript
     if puzzle_hint != &"" and PuzzleManager.is_solved(puzzle_hint):
         DialogueManager.say("Noroi", solved_line) # "Diken durdu; beden plakayı tutuyor."
         return
     ```
     diyerek ölümü **reddeder**. Odada başka hiçbir çukur (`floor_gaps` boş), düşman veya tehlike yoktur.
- **Neden Sorun:** Normal oyun akışında oyuncu `awakening_bellroom`'u Bölge 1'de çözüp ilerler, sonraki 30 odada kolayca 3+ kez ölür (ceset kırpılır) ve Yankı Sınavı için geri döndüğünde `trial_awakening_bellroom` **%100 kalıcı olarak softlock'a düşer**; üstelik diken `"beden plakayı tutuyor"` diyerek oyuncuya yalan bilgi verir. `scripts/dev/echo_trials_audit.gd:183,245` bu hatayı kaçırır çünkü testi `pm.set_live("awakening_bellroom_corpse", true)` çağırarak hileyle geçer.
- **Önerilen Düzeltme:** `blood_thorn.gd:152` içinde "çözüldü" reddi için yalnızca `PuzzleManager.is_solved(puzzle_hint)` değil, aynı zamanda o plakanın gerçekten canlı (`PuzzleManager.is_live(puzzle_hint)`) olması veya odada aktif bir `EchoTrial`'ın `hold_live` listesinde bulunmaması kontrol edilmeli; ya da `EchoTrial` başladığında `hold_live` plakası boşsa `BloodThorn` yeniden kullanılabilir olmalıdır.
- **Güven:** `yüksek`

---

#### AN2-002 · P0 · `kontrol`
- **Konum:** `mirrors_dual` (kritik yol ODA 25) + tüm `EchoAltar` odaları — `scripts/ui/hud_controller.gd:846,1567,1654`, `scripts/player/player_controller.gd:798-800`, `scripts/world/echo_altar.gd:120-134`, `scripts/world/echo_twin.gd:86-114`, `scenes/rooms/mirrors_dual.tscn:125-140`
- **Kanıt:**
  1. `v1.20.6` dokunmatik kontrol tasarımında etkileşim butonu kaldırılmıştır; nesneye dokunma (`_try_world_tap`), seçici (`chooser`) ve hedef çipi doğrudan `player.interact_with(t)` çağırır (`hud_controller.gd:846,1567,1654`). `MobileInputManager.press_interact()` **hiç çağrılmaz**.
  2. `EchoAltar` kayıt sırasında yalnızca `MobileInputManager.interact_pressed` sinyalini dinler (`echo_altar.gd:120-134`, `_on_rec_interact()`). Bu sinyal Android dokunmatikte hiç tetiklenmediği için `EchoTwin` kaydına hiçbir zaman `"interact"` olayı yazılmaz; dolayısıyla `EchoTwin` hiçbir zaman `echo_lever` çekemez.
  3. Kritik yoldaki `mirrors_dual` odasında `DualBeat` (`mirror_axis_x = 480`), `CampaignObjectives` ve `PuzzleManager.HINTS[&"mirrors_dual_echo"]` oyuncuya açıkça ayna tarafında yürüyüp etkileşime geçerek Yankı'nın hem plakayı (`x=260`) hem kolu (`x=380`) tetiklemesini söyler. Üstelik `x=580` (kolun ayna noktası) boş havadır — dokunmatikte dokunulacak etkileşimli nesne bile yoktur!
- **Neden Sorun:** Oyunun ana yolundaki bir bulmacanın tüm talimatları ve ipuçları Android'de **çalışmayan** bir girdi yoluna dayanmaktadır. *(Not: Matematiksel olarak `lever_hold_seconds = 6.0` olduğu için oyuncu yankıyı yalnız `x=260` plakasında bekletip kendisi `x=380` kolunu çekerek `x=840` kapısına ~3.9 sn'de koşup geçebilir; ancak oyun bu dolaylı çözümü öğretmediği gibi tam tersini söyler.)*
- **Önerilen Düzeltme:** (a) `player.interact_with(t)` başarılı etkileşimde `MobileInputManager.interact_pressed` (veya `EchoAltar`'ın dinlediği özel bir `player_interacted` sinyali) yaymalı; (b) `EchoAltar` kaydı aktifken ve `mirror_axis_x > 0` iken `mirrors_dual` gibi ayna odalarında dokunmatikte geçici bir "Yankı Etkileşimi" dokunma eylemi veya aynadaki kolun konumuna (veya doğrudan kolun kendisine) dokunulduğunda kayıt yapma desteği eklenmelidir.
- **Güven:** `yüksek`

---

#### AN2-003 · P0 · `kontrol`
- **Konum:** `library_page` (kritik yol ODA 13) — `scripts/autoload/mobile_input_manager.gd:212-215`, `scenes/rooms/library_page.tscn:51`, `scripts/story/page_order_puzzle.gd:70`
- **Kanıt:**
  - `scripts/autoload/mobile_input_manager.gd:212-215`:
    ```gdscript
    var page_puzzle := get_tree().get_first_node_in_group("page_puzzle")
    if page_puzzle and page_puzzle.visible and page_puzzle.has_method("close_puzzle"):
        page_puzzle.close_puzzle()
        return
    ```
  - `scenes/rooms/library_page.tscn:51`:
    ```
    [node name="PagePuzzle" type="CanvasLayer" parent="." groups=["library_page_puzzle"]]
    ```
  - `scripts/story/page_order_puzzle.gd:70`: Kapatma metodu `func _hide_puzzle() -> void:` adını taşır; `close_puzzle()` adında hiçbir metot tanımlı değildir ve node `"page_puzzle"` grubuna hiç eklenmez.
- **Neden Sorun:** Çift uyuşmazlık (hem grup adı hem metot adı yanlış) nedeniyle Android donanım/jest geri tuşu `PageOrderPuzzle` ekranını hiç kapatamaz; geri tuşu bir sonraki dala düşüp (`session_menu.handle_back()` veya sessiz red) standart Android geri navigasyonunu bozar.
- **Önerilen Düzeltme:** `page_order_puzzle.gd`'ye `add_to_group("page_puzzle")` (veya `mobile_input_manager.gd`'de `"library_page_puzzle"` kullanılması) ve `_hide_puzzle()`'ı çağıran herkese açık `func close_puzzle() -> void:` metodu eklenmelidir.
- **Güven:** `yüksek`

---

### P1 — Yüksek Öncelik (Mantık, Yarış Durumu, Kayıt Kaybı, Kontrol ve İpucu Sorunları)

---

#### AN2-004 · P1 · `softlock`
- **Konum:** `decay_cistern` — `scenes/rooms/decay_cistern.tscn:40,59-66,131-170`, `scripts/world/blood_thorn.gd:152-154,197-198`, `scripts/world/drain_link.gd:14-16`, `scripts/world/water_level.gd:88-96`, `scripts/world/page_pickup.gd:64-68`
- **Kanıt:**
  - `DrainThorn` (`pos=190`, `anchor_x=300`) `solve_on_death = PackedStringArray("decay_cistern_drain")` ile `decay_cistern_drain` bulmacasını ölüm anında kalıcı `solved` yapar.
  - `Page1` (`pos=640, 322`) yalnızca `Water.level == 0` iken alınabilir (`page_pickup.gd:64-68`), su seviyesi ise yalnızca `DrainPlate` üzerinde canlı ceset varken (`drain_open == true`) 0'a inebilir (`water_level.gd:95`).
  - Oyuncu `DrainThorn`'da öldükten sonra `Page1`'i almadan odadan çıkıp başka odalarda 3+ kez ölürse `decay_cistern` cesedi kırpılır. Dönüşte `DrainPlate` boştur, su 0'a inmez ve `DrainThorn` `"Diken durdu; tahliye plakası bedeni tutuyor."` diyerek ölümü reddeder.
- **Neden Sorun:** Oyuncu açıkça yalan söyleyen bir dikenle karşılaşır ve `Page1`'i normal yolla alamaz. *(Teknik olarak salı seviye 2'ye kaldırıp `560..720` boşluğundan atlayarak çukur kenarından cesedi 240px sola taşıma gibi gizli bir yan yol mevcuttur; bu yüzden P0 yerine P1 sınıflandırılmıştır, ancak oyuncunun bunu tahmin etmesi gerçekçi değildir.)*
- **Önerilen Düzeltme:** `DrainThorn`'da `solve_on_death` kullanılmamalı veya `DrainThorn` yalnızca `PuzzleManager.is_solved(&"decay_cistern")` (tüm 3 sayfa toplandığında) ya da `PuzzleManager.is_live(&"decay_cistern_drain")` iken durmalıdır.
- **Güven:** `yüksek`

---

#### AN2-005 · P1 · `mantık`
- **Konum:** `library_hall`, `library_upper_stacks`, `experiment_quarantine`, `experiment_observation` — `scripts/autoload/room_manager.gd:444,514-558`
- **Kanıt:**
  - `enter_room()` (`room_manager.gd:444`) içinde `SoulManager.ensure_room(room_id, root)` çağrılır.
  - Ancak oyuna "Devam Et" ile girildiğinde çalışan `apply_initial_room()` (`room_manager.gd:514-558`) içinde `SoulManager.ensure_room(...)` **hiç çağrılmaz** (yalnızca `CrackedMirror`, `ShadowTwin`, `Keeper` kurulur).
- **Neden Sorun:** Oyuncu bu 4 odadan birinde (özellikle ruh temizliğiyle kapı açılan `experiment_quarantine`'de!) kaydedip çıkıp "Devam Et" yaptığında odada hiçbir Parçalanmış Ruh düşmanı doğmaz; HUD `Ruhlar X/Y` gösterirken oda boş kalır ve `experiment_quarantine` çıkışı oyuncu odayı terk edip geri dönene kadar açılamaz.
- **Önerilen Düzeltme:** `RoomManager.apply_initial_room()` içine (oda aktif edildikten sonra) `SoulManager.ensure_room(room_id, root)` çağrısı eklenmelidir; `resume_m3_audit.gd` bu 4 odayı kapsayacak şekilde genişletilmelidir.
- **Güven:** `yüksek`

---

#### AN2-006 · P1 · `kontrol`
- **Konum:** `mirrors_reverse`, `mirrors_inverse_hall` — `scripts/player/player_controller.gd:282-283,668`, `scripts/ui/hud_controller.gd:874-875`
- **Kanıt:**
  - Yürüme kodunda (`player_controller.gd:282-283`): `if invert_x: axis.x = -axis.x`.
  - Ancak `_on_dash()` (`player_controller.gd:668`): `var mx := MobileInputManager.get_move_axis().x` doğrudan ham ekseni okur ve **`invert_x` uygulamaz**!
  - Benzer biçimde `hud_controller.gd:874-875` dokunmatik sağ kaydırma ile atılmada `face_direction(signf(d.x))` çağırırken `invert_x`'i yoksayar ve sol joystick hareketliyken (`absf(axis.x) >= 0.1`) kaydırma yönü `_on_dash()` içindeki joystick yönüyle tamamen ezilir.
- **Neden Sorun:** Ters yönlü odalarda (`mirrors_reverse` tehlikelerle dolu, `mirrors_inverse_hall` zamanlı sınavlı) oyuncu ileri doğru yürümek için ters yöne basarken Dash yaptığında Noroi aniden **geriye dönüp kırmızı tehlikenin içine atılır**.
- **Önerilen Düzeltme:** `_on_dash()` içinde `if invert_x: mx = -mx` uygulanmalı ve dokunmatik kaydırma yönü `invert_x` kuralıyla tutarlı (veya açıkça kaydırma yönüne öncelik veren) bir parametreyle `perform_dash(dir)` üzerinden iletilmelidir.
- **Güven:** `yüksek`

---

#### AN2-007 · P1 · `kontrol`
- **Konum:** Tüm Ruh Kesimi odaları (dokunmatik mod) — `scripts/ui/hud_controller.gd:650-655,676-685`, `scripts/player/player_controller.gd:599-600`
- **Kanıt:**
  - `hud_controller.gd:650-655`: `btn_interact` (Kılıç) tuşuna basıldığı anda (350ms dolmadan hemen `button_down`'da) `MobileInputManager.press_attack()` çağrılır; 350ms basılı tutulunca `press_skill()` tetiklenir.
  - `player_controller.gd:599-600`: Cooldown göstergeleri gizli olan `&"dash"` ve `&"skill"` butonlarına itilir; dokunmatikte görünür olan `&"attack"` (`btn_interact`) butonuna hiçbir cooldown geri bildirimi yansıtılmaz.
- **Neden Sorun:**
  1. Dokunmatik oyuncu her Ruh Kesimi yaptığında istemsizce bir normal kılıç saldırısı yaptığı için PC (`Q`: 0 lanet) oyuncusuna kıyasla her atışta fazladan `+1.5` lanet biriktirir.
  2. Shilda'nın yanında bir mührü kesmek isterken yanlışlıkla Shilda'ya kılıç vurabilir (güven kırılması + `+10` lanet) veya kalkanlı gölgeye çarpıp hitstop yiyebilir.
  3. Dokunmatikte hem Dash hem Ruh Kesimi bekleme süresi görünmezdir.
- **Önerilen Düzeltme:** Kısa basışta saldırıyı `button_up` (release) anında (<350ms ise) tetikleyip basılı tutma eşiğinde yalnızca `press_skill()` ateşlemek, ayrıca `&"attack"` butonunda/çevresinde Ruh Kesimi & Dash bekleme halkası göstermek gerekir.
- **Güven:** `yüksek`

---

#### AN2-008 · P1 · `mantık`
- **Konum:** Genel / tüm odalar — `scripts/autoload/room_manager.gd:295,372,402`, `scripts/autoload/ui_gate.gd:83-84,91-99`, `scripts/autoload/curse_manager.gd:189-200`
- **Kanıt:**
  1. `room_manager.gd:295,372,402` geçiş ve hızlı seyahat korumalarında `DeathManager.is_dying` kontrolü yapar ama `CurseManager.possessing` kontrolü yapmaz.
  2. `ui_gate.gd:83-84,91-99` `_cutscene` kilidini sayaç (ref-count) yerine tek bir `bool` olarak tutar; bir geçiş veya `reset_transition_lock()` bitişte `UiGate.set_cutscene(false)` çağırdığında, o sırada oynayan `PossessionOverlay` sekansının kilidini erken kaldırabilir.
  3. `curse_manager.gd:189-200` (`_reload_committed()`): Önce `RoomManager.enter_room(room, &"checkpoint", false)` çağırır (bu çağrı oyuncuyu `LEFT_SPAWN_MIN_X`'e kelepçeler, cesetleri yeniden kurar, deferred kayıt planlar), ardından hemen `player.respawn_at(pos)` ile kelepçesiz koordinata taşır ve ikinci kez `rebuild_world_corpses()` + `SaveManager.save_game()` çağırır.
- **Neden Sorun:** Lanet 100'e ulaştığı anda kapı/hızlı seyahat tetiklenirse ele geçirme sahnesi sırasında kontrol erken açılabilir veya yanlış odaya geçilebilir; `_reload_committed()` gereksiz çift sahne/kayıt yükü ve sol-kenar joystick arkasında doğma riski yaratır.
- **Önerilen Düzeltme:** `RoomManager` geçiş korumalarına `CurseManager.possessing` eklenmeli, `UiGate` cutscene kilidi kaynak anahtarlı/ref-count'lu yapılmalı, `_reload_committed()` spawn pozisyonunu tek geçişte ve `LEFT_SPAWN_MIN_X` sınırıyla uygulamalıdır.
- **Güven:** `yüksek`

---

#### AN2-009 · P1 · `mantık`
- **Konum:** 6 oda (`awakening_crypt`, `awakening_passage`, `decay_garden`, `library_upper_stacks`, `core_memory_vault`, `core_bloom_garden`) — `scripts/world/sequence_shrine.gd:65-74,96-110`
- **Kanıt:**
  - `sequence_shrine.gd:65-74`: Bulmaca çözüldüğünde `PuzzleManager.mark_solved(puzzle_id)` ardından `_add_evidence()` çağrılır.
  - `sequence_shrine.gd:96-110`:
    ```gdscript
    func _add_evidence() -> void:
        if evidence_id == "":
            return
        ...
        SaveManager.save_game()
    ```
  - Yukarıdaki 6 odanın `SequenceShrine` düğümlerinde `evidence_id` boştur (`""`), bu yüzden `SaveManager.save_game()` **hiç çağrılmaz**.
- **Neden Sorun:** Oyuncu bu 6 ana/yan oda bulmacasından birini çözdükten hemen sonra oda değiştirmeden uygulama kapanırsa (Android arka plan öldürmesi veya çökme) çözülmüş bulmaca kaydedilmemiş olur ve baştan çözülmek zorunda kalınır.
- **Önerilen Düzeltme:** `SaveManager.save_game()` çağrısı `_add_evidence()` içinden çıkarılıp `press()` içindeki çözüm bloğuna (`sequence_shrine.gd:66-74`) koşulsuz eklenmelidir.
- **Güven:** `yüksek`

---

#### AN2-010 · P1 · `mantık`
- **Konum:** `decay_vines` — `scripts/world/vine_gate.gd:25,51-79`, `scripts/world/corpse.gd:711-717`, `scenes/rooms/decay_vines.tscn:156`
- **Kanıt:**
  - `scenes/rooms/decay_vines.tscn:156` (`VineSign`): `"Çiçeği al, bedeni sarmaşığa taşı."`
  - `scripts/world/vine_gate.gd:25,51-79`: `_check_burn()` yalnızca `_ready()` ve `CorpseManager.corpses_changed` sinyali geldiğinde çalışır.
  - `scripts/world/corpse.gd:711-717`: Oyuncu bir cesedi taşıyıp bıraktığında veya ittiğinde `_persist_position()` konumu günceller ama `CorpseManager.corpses_changed` sinyalini **yaymaz**.
- **Neden Sorun:** Oyuncu odadaki tabelanın talimatına harfiyen uyup çiçekli cesedi `ShortcutBlock` sarmaşığının yanına taşıyıp bıraktığında sarmaşık **yanmaz**! Sarmaşık yalnızca oyuncu doğrudan `FloorHazard` üzerinde ölürse (`corpses_changed` tetiklendiği için) veya oyuncu odayı terk edip geri dönerse yanar.
- **Önerilen Düzeltme:** `corpse.gd:_persist_position()` (veya bırakma/itme anı) `CorpseManager.corpses_changed.emit()` yaymalı ya da `VineGate` bir `Area2D` ile yanına bırakılan çiçekli cesedi anında algılamalıdır.
- **Güven:** `yüksek`

---

#### AN2-011 · P1 · `mantık`
- **Konum:** `core` (final sekansı) — `scripts/story/final_sequence.gd:67,586-591`, `scripts/autoload/mobile_input_manager.gd:203-236,317`, `scripts/autoload/ui_gate.gd`
- **Kanıt:**
  - `final_sequence.gd:67,586-591`: Final boyunca `UiGate.set_ending(true)` **hiç çağrılmaz**; üstelik her `_say()` sırasında `UiGate.set_cutscene(false)` yapılarak katman `STORY` düzeyine düşürülür.
  - `SkipListener._input()` yalnızca PC `ui_cancel` olayını tüketir; Android `NOTIFICATION_WM_GO_BACK_REQUEST` (`mobile_input_manager.gd:203-236`) yakalanmaz.
  - `mobile_input_manager.gd:317` arka plana geçildiğinde `UiGate.current_layer() == UiGate.Layer.ENDING` kontrolüyle final sırasında autosave'i engellemeye çalışır ama `Layer.ENDING` hiç set edilmediği için koruma devreye girmez.
- **Neden Sorun:** Final sekansı sırasında Android geri tuşu menü/diyalog akışına müdahale edebilir ve uygulama arka plana alınırsa ara final durumunda istenmeyen autosave yazılabilir.
- **Önerilen Düzeltme:** `FinalSequence` başında `UiGate.set_ending(true)`, bitişinde/iptalinde `UiGate.set_ending(false)` çağrılmalı ve `MobileInputManager._on_go_back()` `Layer.ENDING` durumunda geri tuşunu yutmalıdır (veya `SkipListener` ile entegre etmelidir).
- **Güven:** `yüksek`

---

#### AN2-012 · P1 · `ipucu`
- **Konum:** `core_last_record` (`trial_core_last_record`) — `scripts/world/soul_seal.gd:126-133`, `scripts/player/soul_slash_wave.gd:43-48`, `scenes/rooms/core_last_record.tscn`
- **Kanıt:**
  - `core_last_record` Yankı Sınavı 3. adımda `ability_kind = &"soul_slash"`, `ability_at = 3`, `ability_line = "Veda yazılmadan mühür yeniden kesilmeli."` şartı koyar.
  - Ancak oda zaten çözüldüğü için `LastSeal` (`x=700`) `soul_seal.gd:126-133` tarafından `_vis.visible = false` yapılır, çarpışma şekli kapatılır ve yeniden girişte `collision_layer = 0` olur.
  - Sınavda `LastSeal`'ı vurabilmek yalnızca `soul_slash_wave.gd:43-48` içindeki görünmez yakınlık taraması sayesinde tesadüfen mümkündür.
- **Neden Sorun:** Oyuncu zaman baskısı altında `"mühür yeniden kesilmeli"` uyarısı görür ama ekranda **hiçbir mühür yoktur**; boş havada `x=700` koordinatını ezberinden tahmin ederek Ruh Kesimi atması gerekir.
- **Önerilen Düzeltme:** `EchoTrial` `ability_kind == &"soul_slash"` ile başladığında odadaki `SoulSeal` görsel olarak hayalet/yankı halinde yeniden belirmeli (`visible = true`, soluk mor parıltı) ve sınav bitince tekrar gizlenmelidir.
- **Güven:** `yüksek`

---

#### AN2-013 · P1 · `mantık`
- **Konum:** `awakening` / `MemoryHazard` — `scripts/world/memory_hazard.gd:65-69`
- **Kanıt:**
  ```gdscript
  if bool(gs.get("pocket_watch_seen", false)) or bool(gs.get("awakening_mystery_seen", false)):
      return true
  if bool(GameState.get_world_flag(&"intro_completed", false)) or bool(GameState.get_world_flag(&"pocket_watch_seen", false)) or bool(GameState.get_world_flag(&"awakening_mystery_seen", false)):
      return true
  ```
  `intro_completed` bir dünya bayrağı değil **hikâye bayrağıdır** (`GameState.has_story_flag(&"intro_completed")`); `pocket_watch_seen` ve `awakening_mystery_seen` ise hiçbir yerde dünya bayrağı olarak yazılmaz (yalnızca `player_progress_knowledge` anahtarıdır ve 65-66. satırda zaten okunmuştur).
- **Neden Sorun:** 67-69. satırlardaki 3 bayrak kontrolünün tamamı her zaman `false` döner; özellikle `intro_completed` hikâye bayrağıyla koruma amaçlanan durum hiç çalışmaz.
- **Önerilen Düzeltme:** 67-69. satırlar `GameState.has_story_flag(&"intro_completed")` ile değiştirilmeli, var olmayan dünya bayrağı okumaları kaldırılmalıdır.
- **Güven:** `yüksek`

---

#### AN2-014 · P1 · `mantık`
- **Konum:** Tüm `BloodThorn` odaları (25+ diken) — `scripts/world/blood_thorn.gd:165-193`
- **Kanıt:**
  - `blood_thorn.gd:165-193`: Oyuncu dikeni onayladıktan sonra Noroi 0.22 saniyelik bir tween ile `anchor_x` konumuna yürütülür (`await tw.finished`), ardından ölüm tetiklenir.
  - Bu 0.22 saniye boyunca oyuncu hareketi ve etkileşimi kilitlenmez (`UiGate` / oyuncu girişi açık kalır).
- **Neden Sorun:** Oyuncu bu pencerede tekrar etkileşime basarsa `_armed = true` dalına girip ölümle çakışan diyalog açabilir veya ters yöne yürüyüp/zıplayıp tween ile çarpışarak cesedin `anchor_x` dışına kaymasına yol açabilir.
- **Önerilen Düzeltme:** Onay sonrası tween başlamadan önce geçici `_dying_walk = true` bayrağı ve hareket/etkileşim kilidi uygulanmalıdır.
- **Güven:** `yüksek`

---

#### AN2-015 · P1 · `ipucu`
- **Konum:** `session_menu.gd`, `soul_seal.gd`, `PLAY_TR.md`, 5 `NookRecord` odası (`awakening_balcony`, `decay_cistern`, `experiment_observation`, `library_forbidden_wing`, `experiment_cells`)
- **Kanıt:** `v1.20.6` kontrol ve köşe yeniden tasarımından sonra güncellenmemiş 5 farklı metin/yerleşim tutarsızlığı:
  1. `scripts/ui/session_menu.gd:99-100,186-187`: Dokunmatik yardım metinleri kaldırılmış 5 butonlu eski düzeni anlatır: `"Sağda zıplama, etkileşim ve saldırı."` / `"Sağda zıplama, etkileşim, saldırı, atılma ve yankı."` (v1.20.6'da sağda yalnızca Zıplama + Kılıç vardır; etkileşim nesneye dokunarak, atılma kaydırmayla yapılır).
  2. `scripts/world/soul_seal.gd:119`: Kaldırılmış dokunmatik buton adını sabit kodlar: `"Yıldız ya da Q"` (`MobileInputManager.control_name(&"skill")` → `"Kılıcı basılı tutup bırak"` kullanılmamış).
  3. `awakening_balcony.tscn`, `decay_cistern.tscn:219`, `experiment_observation.tscn:101`, `library_forbidden_wing.tscn`: v1.20.6'da kaldırılan dash çizgilerine hâlâ `"Çizginin ardında..."` diyerek var olmayan bir engele atıfta bulunur.
  4. `experiment_cells.tscn`: Tek kapılı nook kaydı olan `NookRecord` (`x=505`, B hücresinde) `"Damarın ardında kâğıt parçası"` der ama `NookVein` (`x=698`, C hücresinde) **193 px sağdadır** — yani kâğıt damarın ardında değil önündedir!
  5. `docs/reference/PLAY_TR.md` Ruh Kesimi tuşunu `C / L` yazar; `project.godot:90-95` ise `Q` (81) ve `C` (67) tanımlar (`L` bağlı değildir).
- **Neden Sorun:** Özellikle yeni Android oyuncusu oyunun kendi "Nasıl oynanır?" sayfasında ve ilk Ruh Mührü ipucunda ekranda **var olmayan** ("Yıldız", "etkileşim", "atılma", "yankı") butonlarını arar; 4 odada var olmayan bir "çizgi"den söz edilir.
- **Önerilen Düzeltme:** `session_menu.gd` ve `soul_seal.gd` `MobileInputManager.control_name()` ve yeni tap/swipe/hold hareketleriyle uyumlu güncellenmeli; 4 kapısız nook metninden `"Çizginin ardında"` ibaresi çıkarılmalı; `experiment_cells`'te `NookRecord` `NookVein`'in sağına taşınmalı (veya metin uyarlanmalı); `PLAY_TR.md` `Q / C` olarak düzeltilmelidir.
- **Güven:** `yüksek`

---

#### AN2-016 · P1 · `ipucu`
- **Konum:** `library_page`, `experiment_cells`, `decay_garden`, `library_upper_stacks`, `library_clockroom`, `scripts/main.gd:186`, `scripts/story/story_beat.gd:193,264`, `scripts/story/campaign_objectives.gd:11,28,38`
- **Kanıt:**
  1. **Yanlış oda yönlendirmesi (`scripts/story/page_order_puzzle.gd:154`):** `"Yetki kaydı sağdaki kapının ardında."` — Sağdaki kapı `library_upper_stacks`'e açılır; `experiment_authority` (Yetki Masası) tam **8 oda** ileridedir!
  2. **Çelişkili çıkış kuralı (`scripts/story/story_beat.gd:193` vs `scripts/autoload/puzzle_manager.gd:708`):** `experiment_cells` çıkışı yalnızca A + B hücreleri okununca açılır, oysa `PuzzleManager.HINTS[&"experiment_cells_seen"]` oyuncudan A, B **ve C** hücrelerinin tamamını okumasını ister.
  3. **Bulmaca cevabını spoiler eden HUD hedefleri (`scripts/story/campaign_objectives.gd:11,28,38`):** Oyuncu odaya girdiği anda üst HUD hedef satırı bulmacanın tam çözümünü doğrudan verir: `(7, 2, 9)` (`decay_garden`), `Ses, mühür, çiçek` (`library_upper_stacks`), `üç, dokuz, altı` (`library_clockroom`).
  4. **Yanlış "Devam Et" diyaloğu (`scripts/main.gd:186`):** Hangi odada kayıt alınıp çıkılmış olursa olsun (`library_hall`, `core` vb.) oyuna devam edildiğinde `"Yine bu yatak. Oda saydı. Sen unuttun."` oynar.
  5. **Sabit kodlu ölüm sayısı (`scripts/story/story_beat.gd:264`):** `"Ben on iki kez öldüm."` satırı gerçek `deaths` sayacı yerine sabit `12` yazar.
- **Neden Sorun:** Oyuncu 3 ana bulmacanın keşif keyfini HUD spoiler'ı yüzünden kaybeder, `library_page` sonunda yanlış kapı beklentisine girer, `core`'da devam ederken yatak repliği duyar.
- **Önerilen Düzeltme:** `campaign_objectives.gd` yalnızca yön/hedef vermeli (cevap ipucu sistemine bırakılmalı); `page_order_puzzle.gd:154` `"Üst rafların ötesinde..."` şeklinde düzeltilmeli; `experiment_cells` ya C hücresini de zorunlu kılmalı ya ipucu A+B ile uyumlu olmalı; `main.gd:186` yalnızca `awakening` odasında devam edilirken yatak repliğini oynatmalıdır.
- **Güven:** `yüksek`

---

#### AN2-017 · P1 · `akış`
- **Konum:** Genel seviye akışı (`awakening_s_room`, doğrusal 36-oda omurga, `core` girişi)
- **Kanıt:**
  1. **Erken açılan ama içeriden kilitli `awakening_s_room`:** v1.20.6'da 7/8 köşe kaydından yetenek kilidi kaldırıldığı için oyuncu `experiment_cells` sonunda (ODA 17, `Ruh Kesimi` ile) **8/8 kayda** ulaşır. `awakening`'deki `S.'nin Odası` kapısı (`req_nooks = 8`) bu noktada açılır ve oyuncu heyecanla hızlı seyahatle geri döner; fakat odanın içindeki 4. engel `CurseBarrier` (`Gölge Atılması` — ODA 29 `mirrors_shrine`'da!) yüzünden yarı yolda durup tekrar geri dönmek zorunda kalır.
  2. **Tekrarlı koridor / mekanik yoğunluğu:** `awakening_bellroom`, `decay_rootworks`, `library_archive_vault`, `experiment_twin_lab`, `core_last_record` ve `awakening_s_room` olmak üzere 6 yan odanın neredeyse tamamı aynı şablonu tekrarlar (*Diken/Ceset Plakası → EchoAltar Plakası → GateBlocker → 3-5'li SequenceShrine*).
  3. **Uzun diyalog kilitleri:** `awakening_vigil`, `mirrors_unbroken` ve `core` girişinde uzun ardışık `DialogueManager` zincirleri oyuncunun kontrolünü uzun süre keser (özellikle tekrar denemelerde).
- **Neden Sorun:** Oyuncuyu 8/8 kayıtla `S.'nin Odası`'na çağırıp içeride 12 oda sonrasının yeteneğiyle geri çevirmek gereksiz gidiş-dönüş (backtrack) ve hayal kırıklığı yaratır.
- **Önerilen Düzeltme:** `awakening_s_room` kapısına `req_nooks = 8` yanında `required_ability = &"ability_shadow_dash"` (veya `nooks` uyarısı: `"Sekiz kayıt tamam; ama içerideki kırmızı çizgi için Gölge Atılması gerekecek."`) eklenmelidir.
- **Güven:** `yüksek`

---

### P2 — Düşük Öncelik (Kod Hijyeni, Sinyal Sızıntısı, Ölü Kod, Kapsam Boşlukları)

---

#### AN2-018 · P2 · `mantık`
- **Konum:** Tüm 6 `EchoTrial` odası — `scripts/world/echo_trial.gd:254-257`
- **Kanıt:**
  ```gdscript
  func _process(delta: float) -> void:
      if DialogueManager.is_open:
          return
      tick(delta)
  ```
- **Neden Sorun:** Duraklatma Menüsü veya Günlük açıldığında (`UiGate.pauses_world_threats() == true`) `EchoTrial` zamanlayıcısı durmaz ve oyuncu menüdeyken sınav süresi dolup `timeout` olur.
- **Önerilen Düzeltme:** `if DialogueManager.is_open or UiGate.pauses_world_threats(): return` yapılmalıdır.
- **Güven:** `yüksek`

---

#### AN2-019 · P2 · `mantık`
- **Konum:** `scripts/world/follow_camera.gd:57-59`, `scripts/keeper/keeper_controller.gd:710`, `scripts/ui/journal_ui.gd:86`, `scripts/world/soul_seal.gd:54`, `scripts/world/dial_puzzle.gd:33`
- **Kanıt:** Bu 5 sahne düğümü autoload sinyallerine (`EchoManager`, `CurseManager`, `PuzzleManager`, `RoomManager`) anonim `func(...)` lambda ile bağlanır ve `_exit_tree()` içinde `disconnect` yapmaz.
- **Neden Sorun:** "Kaydet ve Çık" / "Ana Menüye Dön" / "Yeni Oyun" (`get_tree().reload_current_scene()`) döngüsünde sahne düğümleri serbest bırakılırken autoload'larda ölü/yinelenen callable birikme riski doğar.
- **Önerilen Düzeltme:** Anonim lambda yerine adlandırılmış metot bağlanmalı ve `_exit_tree()`'de `is_connected` kontrolüyle `disconnect` edilmelidir.
- **Güven:** `yüksek`

---

#### AN2-020 · P2 · `mantık`
- **Konum:** `scripts/main.gd:41-60,134`, `scripts/autoload/room_manager.gd:522`, `scripts/player/player_controller.gd:122`
- **Kanıt:**
  1. Yeni oyunda `GameState.mark_room_visited(&"awakening")` üç farklı yerden üst üste çağrılır (`main.gd:134`, `room_manager.gd:522`, `player_controller.gd:122`), bu da `last_visit_was_new`'i anında `false`'a düşürür.
  2. `main.gd` içindeki `ROOM_DEFS` sözlüğünde tanımlı 18 odadan **16'sı** zaten `room_root.gd` script'iyle kendi `_ready()`'sinde `RoomManager`'a kaydolduğu için `main.gd`'deki 16 tanım fiilen ölü/çift tanımdır (yalnız `awakening` ve `core` kullanır).
- **Neden Sorun:** Oda sınır/spawn kaynağı iki ayrı yerde kopyalanmış görünerek bakım hatasına zemin hazırlar; `last_visit_was_new` başlangıçta tutarsızlaşır.
- **Önerilen Düzeltme:** `main.gd` `ROOM_DEFS`'ten self-register olan 16 oda temizlenmeli ve `mark_room_visited` yalnızca `RoomManager` üzerinden tek merkezden çağrılmalıdır.
- **Güven:** `yüksek`

---

#### AN2-021 · P2 · `mantık`
- **Konum:** `scripts/autoload/room_manager.gd:76-88,108-134,664`
- **Kanıt:** `_bootstrap_extra_rooms()` ve `EXTRA_ROOM_SCENE_PATHS` hiç çağrılmaz (47 oda da `main.tscn`'de). Ayrıca satır 664'teki `spawns["from_mirror"]` `StringName` (`&"from_mirror"`) yerine `String` anahtarı kullanır ve `cracked_mirror.gd` artık doğrudan `JournalMap` açtığı için ölüdür.
- **Neden Sorun:** Ölü kod bakım yükü ve kafa karışıklığı oluşturur.
- **Önerilen Düzeltme:** `_bootstrap_extra_rooms()`, `EXTRA_ROOM_SCENE_PATHS` ve ölü `from_mirror` anahtarı kaldırılmalıdır.
- **Güven:** `yüksek`

---

#### AN2-022 · P2 · `mantık`
- **Konum:** `scripts/player/player_controller.gd:132-145,563-579`, `scripts/ui/hud_controller.gd:599-602`
- **Kanıt:**
  - `player_controller.gd:134` (`_on_curse_stagger`) ve `566` (`_apply_curse_drift`) erken `return` sonrası erişilemeyen kod blokları barındırır.
  - `hud_controller.gd:599-602`: `_interact_in_corner` koşulu `btn_interact.visible` ve `btn_jump.visible` aynı ifadeye bağlı olduğundan erişilemezdir.
- **Neden Sorun:** Ölü dallar davranış değişikliği sırasında yanlış okunmaya yol açar.
- **Önerilen Düzeltme:** Kaldırılmış lanet takılma/kayma ve köşe yerleşimi artıkları temizlenmelidir.
- **Güven:** `yüksek`

---

#### AN2-023 · P2 · `mantık`
- **Konum:** `scripts/autoload/game_state.gd` + 7 derin oda sahnesi
- **Kanıt:** Statik çapraz taramada `awakening_trap_sprung`, `core_path_open`, `decay_vine_cleared`, `experiment_unlocked`, `hazard_rift_seen`, `mirrors_unlocked` ve 7 derin odadaki `*_open` kapı bayraklarının (`awakening_bellroom_open`, `awakening_s_room_open`, `core_last_record_open`, `decay_rootworks_open`, `experiment_twin_lab_open`, `library_archive_vault_open`, `mirrors_inverse_hall_open`) üretim kodunda hiç set edilmediği (kapıların `latch_on_live` ile bulmaca ID'sini çözdüğü) saptandı.
- **Neden Sorun:** Okunan ama hiç yazılmayan dünya bayrakları kayıt/göç mantığında gürültü yaratır.
- **Önerilen Düzeltme:** Kullanılmayan bayrak referansları kaldırılmalı veya açıkça tek kaynak (`PuzzleManager`) kullanılmalıdır.
- **Güven:** `yüksek`

---

#### AN2-024 · P2 · `mantık`
- **Konum:** `scripts/autoload/save_manager.gd:318`
- **Kanıt:** `SaveManager.load_committed()` üretim kodunda hiç çağrılmaz (`CurseManager._reload_committed()` kendi `_read_slot` yolunu kullanır); yalnızca 6 test script'i çağırır.
- **Neden Sorun:** Test edilen fonksiyon ile üretimde lanet ele geçirmesinde çalışan yol (`CurseManager._reload_committed`) ayrışmıştır; testler üretimin gerçek yolunu değil yalnız yardımcı metodu doğrulamış olur.
- **Önerilen Düzeltme:** `CurseManager._reload_committed()` doğrudan `SaveManager.load_committed()` üzerinden geçmeli veya ölü metot kaldırılıp testler gerçek üretim yoluna bağlanmalıdır.
- **Güven:** `yüksek`

---

#### AN2-025 · P2 · `kapsama`
- **Konum:** `docs/gelistirme/Run-Audit.ps1:53-64`
- **Kanıt:** `scripts/dev/` altında 73 test/audit dosyası bulunur; `Run-Audit.ps1` bunlardan 53 `$devAudits` + 9 `$legacyDevAudits` + `e2e_runner` (+ `faz67_smoke`) olmak üzere 63 script çalıştırır. Aşağıdaki **10 audit `Run-Audit.ps1` listesinde YOKTUR**:
  - **v1.20.6'da eklenen 5 kritik yeni audit:** `ability_gate_order_audit.gd`, `export_default_audit.gd`, `tap_interact_audit.gd`, `touch_controls_layout_audit.gd`, `traversal_bot_audit.gd`.
  - **5 stres/concurrency audit'i:** `curse_death_concurrency_stress_audit.gd`, `stress_door_layering.gd`, `stress_m1_core.gd`, `stress_save_system.gd`, `stress_weight_stone.gd`.
- **Neden Sorun:** v1.20.6'nın en kritik yeni koruyucu denetimleri (`tap_interact`, `touch_controls_layout`, `ability_gate_order`, `export_default`, `traversal_bot`) standart `Run-Audit.ps1` koşusunda hiç çalışmamaktadır.
- **Önerilen Düzeltme:** Yeni 5 v1.20.6 audit'i ve `curse_death_concurrency_stress_audit` doğrudan `$devAudits` listesine eklenmelidir.
- **Güven:** `yüksek`

---

#### AN2-026 · P2 · `kapsama`
- **Konum:** `scripts/dev/m1_*` (6 dosya), `scripts/dev/m2_*` (3 dosya), `scripts/dev/m3_transition_audit.gd`, `scripts/dev/stress_*` (4 dosya), `scripts/dev/e2e_runner.gd`
- **Kanıt:**
  1. `e2e_runner.gd` hâlâ `v1.3.0` / `30 oda` başlığıyla yazılmıştır; `stress_door_layering.gd` `"Across All 30 Rooms"` der.
  2. `m1_*` (6), `m2_*` (3), `m3_transition_audit.gd` ve `stress_*` (4) — toplam **15 eski/milestone audit** — modern v3 audit'leriyle (`memory_seal_audit`, `save_robustness_audit`, `door_audit`, `push_audit`, `death_loop_audit`) büyük ölçüde örtüşür.
  3. `C:/tb/aud/summary.txt` içinde 4 eski/stres audit (`curse_death_concurrency_stress_audit`, `m1_rebirth_audit`, `m1_stress_audit`, `m2_seal_audit`) `code=0` ile geçmesine rağmen log çıktısındaki `"FAILURES=0"` / `"SAVE FAILURE"` metni kaba grep sayacı tarafından `fails=1` olarak yanlış sayılmıştır.
- **Neden Sorun:** Bayat audit'ler koşu süresini şişirirken sahte-pozitif `fails=1` çıktıları gerçek hataların gözden kaçmasına neden olur.
- **Önerilen Düzeltme:** Örtüşen eski `m1_*`/`m2_*`/`m3_*`/`stress_*` testleri arşivlenmeli veya sadeleştirilmeli; tüm audit'ler tek tip `PASS`/`FAIL` çıktı biçimine standartlaştırılmalıdır.
- **Güven:** `yüksek`

---

#### AN2-027 · P2 · `kapsama`
- **Konum:** `scripts/dev/echo_trials_audit.gd:183,245`, `scripts/dev/tap_interact_audit.gd`, `scripts/dev/resume_m3_audit.gd`, `scripts/dev/controls_audit.gd`
- **Kanıt:** Kritik gerçek oynanış senaryoları hiçbir audit tarafından test edilmemektedir:
  1. `echo_trials_audit.gd` ceset kırpılması sonrası `awakening_bellroom` sınavını gerçek diken etkileşimi yerine `pm.set_live(...)` ile simüle ettiği için **AN2-001 (P0)** softlock'unu kaçırır.
  2. `tap_interact_audit.gd` yalnızca `awakening` odasında çalışır; dokunmatik + `EchoAltar` kaydını (`mirrors_dual`) hiç test etmediği için **AN2-002 (P0)** hatasını kaçırır.
  3. Android `NOTIFICATION_WM_GO_BACK_REQUEST` akışı (`PageOrderPuzzle`, `FinalSequence`) hiçbir audit'te test edilmez (**AN2-003 P0**, **AN2-011 P1**).
  4. `resume_m3_audit.gd` yalnızca `decay_garden`'ı test eder; `SoulManager` odalarında `apply_initial_room()`'u test etmediği için **AN2-005 (P1)** kaçar.
  5. `mirrors_reverse` / `mirrors_inverse_hall` odalarında `invert_x + dash` kombinasyonu hiç test edilmez (**AN2-006 P1**).
  6. `SequenceShrine` çözüldükten hemen sonra oda değiştirmeden save-reload testi yoktur (**AN2-009 P1**).
- **Neden Sorun:** Test sayısı yüksek (73 dosya) olmasına rağmen, 3 P0 ve en ağır P1 hatalarının tamamı testlerin hileli/dar kapsamı yüzünden yeşil geçmektedir.
- **Önerilen Düzeltme:** Yukarıdaki 6 gerçek senaryo için hilesiz (mock'suz `set_live` kullanmayan) regresyon testleri eklenmelidir.
- **Güven:** `yüksek`

---

## 4. Audit Kapsama Tablosu ve `C:/tb/aud` Sonuçları

### A. 47 Oda × Audit Kapsama Matrisi
> **Not:** Tüm odaları döngüyle gezen genel yapısal audit'ler (`room_graph_audit`, `traversal_bot_audit`, `ability_gate_order_audit`, `door_audit`, `release_audit`, `story_fill_audit`, `lore_canon_audit`, `stress_door_layering` vb.) dışında, aşağıda her odanın **açıkça (doğrudan ID ile) kaç audit tarafından hedeflendiği** listelenmiştir.

| Oda ID | Açık Audit Sayısı | Doğrudan Test Eden Audit'ler | Risk / Boşluk Notu |
| --- | ---: | --- | --- |
| `awakening_bellroom` | **2** | `deep_rooms`, `echo_trials` | **Çok zayıf** — P0 softlock (`AN2-001`) `set_live` hilesiyle kaçıyor |
| `core_last_record` | **2** | `deep_rooms`, `echo_trials` | **Çok zayıf** — görünmez `LastSeal` (`AN2-012`) test edilmiyor |
| `experiment_twin_lab` | **2** | `deep_rooms`, `echo_trials` | **Çok zayıf** — yalnız 2 derin oda testi |
| `library_archive_vault` | **2** | `deep_rooms`, `echo_trials` | **Çok zayıf** — yalnız 2 derin oda testi |
| `mirrors_inverse_hall` | **2** | `deep_rooms`, `echo_trials` | **Çok zayıf** — `invert_x + dash` (`AN2-006`) test edilmiyor |
| `decay_rootworks` | **3** | `deep_rooms`, `echo_trials`, `room_graph` | Zayıf |
| `awakening_s_room` | **4** | `deep_rooms`, `e2e_runner`, `room_graph`, `ui_header_portrait` | Erken 8/8 erişim akışı (`AN2-017`) test edilmiyor |
| `core_ascent` | **5** | `ascent`, `phase4_rooms`, `release`, `room_graph`, `story_fill` | Orta |
| `decay_cistern` | **5** | `backtrack_nooks`, `phase2_rooms`, `puzzle_traversal`, `story_fill`, `weak_rooms` | Ceset kırpma sonrası `DrainThorn` (`AN2-004`) test edilmiyor |
| `experiment_core_conduit` | **5** | `m2_seal`, `memory_seal`, `phase3_rooms`, `release`, `room_graph` | Orta |
| `experiment_intake` | **5** | `clue_solvability`, `phase3_rooms`, `release`, `room_graph`, `story_fill` | Orta |
| `library_page` | **5** | `clue_solvability`, `door_controls`, `phase3_rooms`, `release`, `room_graph` | Android geri tuşu (`AN2-003`) test edilmiyor |
| `library_reading_cell` | **5** | `phase3_rooms`, `release`, `room_graph`, `story_fill`, `weak_rooms` | Orta |
| `mirrors_dual` | **5** | `memory_fragments`, `phase4_rooms`, `release`, `room_graph`, `story_fill` | **Kritik boşluk:** dokunmatik `EchoAltar` (`AN2-002`) test edilmiyor |
| `mirrors_gallery` | **5** | `phase4_rooms`, `release`, `room_graph`, `room_polish`, `story_fill` | Orta |
| `core_bloom_garden` | **6** | `clue_solvability`, `phase4_rooms`, `release`, `room_graph`, `room_identity`, `story_fill` | `SequenceShrine` save (`AN2-009`) test edilmiyor |
| `library_clockroom` | **6** | `clue_solvability`, `memory_fragments`, `phase3_rooms`, `release`, `room_graph`, `story_fill` | Orta |
| `library_witness` | **6** | `clue_solvability`, `m1_stress_challenger2`, `phase3_rooms`, `release`, `room_graph`, `story_fill` | Orta |
| `decay_greenhouse` | **7** | `clue_solvability`, `door_controls`, `phase2_rooms`, `release`, `room_graph`, `room_polish`, `story_fill` | İyi |
| `experiment_observation` | **7** | `backtrack_nooks`, `lore_canon`, `phase3_rooms`, `release`, `room_graph`, `soul_e2e`, `story_fill` | `apply_initial_room` (`AN2-005`) test edilmiyor |
| `mirrors_1927` | **7** | `clue_solvability`, `lore_canon`, `phase4_rooms`, `release`, `room_graph`, `room_polish`, `story_fill` | İyi |
| `mirrors_unbroken` | **7** | `door_controls`, `keeper_naming`, `m3_transition`, `phase4_rooms`, `release`, `room_graph`, `story_fill` | İyi |
| `decay_shilda_wall` | **8** | `controls`, `death_loop`, `door_controls`, `m1_stress`, `phase2_rooms`, `release`, `room_graph`, `story_fill` | İyi |
| `experiment_authority` | **8** | `clue_solvability`, `door_controls`, `keeper_naming`, `phase3_rooms`, `release`, `room_graph`, `story_fill`, `story_flags` | İyi |
| `awakening_seal` | **9** | `clue_solvability`, `door`, `door_controls`, `interact`, `phase2_rooms`, `release`, `room_graph`, `story_fill`, `ui_header_portrait` | İyi |
| `core` | **9** | `e2e_runner`, `final_sequence`, `m1_stress_challenger2`, `phase4_rooms`, `release`, `room_graph`, `soul_e2e`, `story_fill`, `weak_rooms` | `Layer.ENDING` + Android geri (`AN2-011`) test edilmiyor |
| `core_seal_chamber` | **9** | `ascent`, `door_controls`, `e2e_runner`, `m2_seal`, `m3_transition`, `memory_seal`, `phase4_rooms`, `release`, `room_graph` | İyi |
| `core_memory_vault` | **10** | `clue_solvability`, `deep_rooms`, `door_controls`, `echo_trials`, `phase4_rooms`, `release`, `room_graph`, `room_identity`, `room_polish`, `story_fill` | `SequenceShrine` save (`AN2-009`) test edilmiyor |
| `core_threshold` | **10** | `ascent`, `m2_challenger1_stress`, `m2_seal`, `m3_transition`, `memory_seal`, `phase4_rooms`, `release`, `room_graph`, `story_fill`, `story_flags` | İyi |
| `decay_weight` | **10** | `controls`, `m1_stress_challenger2`, `phase2_rooms`, `plate_rule`, `push`, `room_graph`, `story_fill`, `stress_m1_core`, `stress_save_system`, `stress_weight_stone` | İyi |
| `experiment_quarantine` | **10** | `controls`, `door_controls`, `feedback`, `phase3_rooms`, `puzzle_traversal`, `release`, `room_graph`, `room_identity`, `soul_e2e`, `story_fill` | `apply_initial_room` (`AN2-005`) test edilmiyor |
| `library_forbidden_wing` | **10** | `ability_gate_order`, `ascent`, `backtrack_nooks`, `e2e_runner`, `m2_seal`, `memory_seal`, `phase3_rooms`, `release`, `room_graph`, `story_fill` | İyi |
| `awakening_crypt` | **11** | `backtrack_nooks`, `clue_solvability`, `door_controls`, `feedback`, `m2_challenger1_stress`, `m2_seal`, `memory_seal`, `phase2_rooms`, `room_graph`, `story_fill`, `ui_header_portrait` | `SequenceShrine` save (`AN2-009`) test edilmiyor |
| `awakening_vigil` | **11** | `deep_rooms`, `dialogue_data`, `door`, `echo_trials`, `lore_canon`, `memory_fragments`, `phase2_rooms`, `release`, `room_graph`, `save_robustness`, `story_fill` | İyi |
| `decay_vines` | **11** | `door_controls`, `m1_challenger2`, `m1_stress_challenger2`, `m3_transition`, `memory_fragments`, `phase2_rooms`, `room_graph`, `story_fill`, `stress_m1_core`, `weak_rooms`, (+ `controls`) | Taşınan çiçekli ceset (`AN2-010`) test edilmiyor |
| `mirrors_labyrinth` | **11** | `deep_rooms`, `door`, `door_controls`, `e2e_runner`, `echo_trials`, `phase4_rooms`, `puzzle_traversal`, `release`, `room_graph`, `room_identity`, `story_fill` | İyi |
| `experiment_circuit` | **12** | `controls`, `deep_rooms`, `e2e_runner`, `echo_trials`, `m1_challenger1`, `m1_stress`, `memory_fragments`, `phase3_rooms`, `release`, `room_graph`, `story_fill`, `stress_m1_core` | İyi |
| `decay_catacombs` | **13** | `backtrack_nooks`, `clue_solvability`, `door_controls`, `m1_*` (3), `m2_*` (2), `memory_seal`, `phase2_rooms`, `puzzle_traversal`, `softlock_phase0`, `story_fill` | İyi |
| `experiment_cells` | **13** | `backtrack_nooks`, `clue_solvability`, `e2e_runner`, `m2_*` (3), `memory_seal`, `phase3_rooms`, `release`, `room_graph`, `story_fill`, `stress_m1_core`, `weak_rooms` | A+B vs C ipucu çelişkisi (`AN2-016`) kaçıyor |
| `library_upper_stacks` | **13** | `clue_solvability`, `deep_rooms`, `door_controls`, `e2e_runner`, `echo_trials`, `phase3_rooms`, `puzzle_traversal`, `release`, `room_graph`, `room_identity`, `soul_combat`, `soul_e2e`, `story_fill` | `apply_initial_room` (`AN2-005`) + `SequenceShrine` save (`AN2-009`) kaçıyor |
| `mirrors_reverse` | **13** | `e2e_runner`, `m1_*` (2), `m2_*` (3), `m3_transition`, `memory_seal`, `phase3/4_rooms`, `release`, `room_graph`, `weak_rooms` | `invert_x + dash` (`AN2-006`) test edilmiyor |
| `mirrors_shrine` | **13** | `ability_gate_order`, `ascent`, `controls`, `door`, `m1_stress`, `m2_seal`, `memory_seal`, `phase4_rooms`, `puzzle_traversal`, `release`, `room_graph`, `room_polish`, `story_fill` | İyi |
| `awakening_passage` | **14** | `clue_solvability`, `door`, `door_controls`, `e2e_runner`, `fast_travel`, `keeper_naming`, `m1_stress_challenger2`, `phase2_rooms`, `release`, `room_graph`, `story_fill`, `story_flags`, `ui_header_portrait`, `weak_rooms` | `SequenceShrine` save (`AN2-009`) kaçıyor |
| `awakening_balcony` | **15** | `backtrack_nooks`, `clue_solvability`, `controls`, `door`, `door_controls`, `fast_travel`, `feedback`, `mobile_layout`, `phase2_rooms`, `puzzle_traversal`, `release`, `room_identity`, `room_polish`, `story_fill`, `ui_header_portrait` | İyi |
| `library_hall` | **16** | `backtrack_nooks`, `clue_solvability`, `curse_*` (2), `e2e_runner`, `m1_*` (3), `m2_*` (2), `memory_seal`, `phase3_rooms`, `release`, `room_graph`, `soul_combat`, `soul_e2e` | `apply_initial_room` (`AN2-005`) test edilmiyor |
| `decay_garden` | **21** | `clue_solvability`, `curse_*` (2), `death_loop`, `deep_rooms`, `e2e_runner`, `echo_trials`, `keeper_naming`, `m1_*` (4), `m2_*` (2), `memory_seal`, `phase2_rooms`, `resume_m3`, `room_graph`, `room_polish`, `story_fill`, `stress_m1_core` | `SequenceShrine` save (`AN2-009`) kaçıyor |
| `awakening` | **44** | Çoğu temel, UI, kontrol ve kayıt audit'i | En yüksek kapsam |

### B. Bayat / Örtüşen ve `Run-Audit.ps1` Dışı Audit'ler
- **Bayat / Eski Milestone (15 dosya):** `m1_challenger1_audit`, `m1_challenger2_audit`, `m1_forensic_auditor_suite`, `m1_rebirth_audit`, `m1_stress_audit`, `m1_stress_challenger2`, `m2_adversarial_forensic_suite`, `m2_challenger1_stress`, `m2_seal_audit`, `m3_transition_audit`, `stress_door_layering` (30 oda varsayımı), `stress_m1_core`, `stress_save_system`, `stress_weight_stone`, `e2e_runner` (`v1.3.0` / 30 oda etiketli).
- **`Run-Audit.ps1` Dışında Kalanlar (10 dosya):** `ability_gate_order_audit`, `export_default_audit`, `tap_interact_audit`, `touch_controls_layout_audit`, `traversal_bot_audit`, `curse_death_concurrency_stress_audit`, `stress_door_layering`, `stress_m1_core`, `stress_save_system`, `stress_weight_stone`.

### C. `C:/tb/aud/summary.txt` Durumu
- Rapor hazırlanırken `C:/tb/aud/summary.txt` **60 audit** tamamlamıştı (`ALLDONE` henüz yazılmamıştı; `traversal_bot_audit` ve kalan 2-3 script çalışıyordu, yönerge gereği beklenmedi).
- Tamamlanan **60/60 audit `code=0`** ile çıkış yaptı.
- `summary.txt` içinde `fails=1` görünen 4 satır (`curse_death_concurrency_stress_audit`, `m1_rebirth_audit`, `m1_stress_audit`, `m2_seal_audit`) log grep ile doğrulandı: dördünün de gerçek hata sayısı **0**'dır (`FAILURES=0` veya `SAVE FAILURE` başlığı sahte-pozitif eşleşmiştir).
- **Önemli çıkarım:** 60/60 audit `code=0` geçmesine rağmen bu raporda kanıtlanan **3 P0 ve 14 P1** hata tamamen yeşil geçmektedir — bu durum `AN2-027`'deki test kör noktalarını doğrulamaktadır.
