# D1b Derin Denetim Raporu — Akış, 31 Oda Düzeni, Bulmaca Çözülebilirliği & Karmaşıklık

- **Sürüm / Commit:** THE ROOM REMEMBERS `v1.22.0` (`1c34fb2`)
- **Tarih:** 2026-12-18
- **Kapsam:** 31 aktif oda (`ODA 01..30` + `ODA 01A` `awakening_s_room` + Final `core_defense` → `Ending.PART_ONE`), 60 aktif kapı, tüm bulmacalar ve ipucu kademeleri, platform/zıplama geometrisi, ilk 10 dakika onboarding, 16 emekli odaya kalan hayalet referanslar, `/tmp/trr_v122_shots/rooms/` içindeki 31 canlı oda PNG'si.
- **Yöntem:** İzole headless Godot 4.7.2 (`TORIMON_FRESH=1`, `XDG_DATA_HOME`/`XDG_CACHE_HOME` `/tmp/trr_v122_d1b/` altında; `graph.gd`, `gates.gd`, `hintcov.gd`, `hintgap.gd`, `journal_seal.gd`, `deep_d1b_verify.gd`, `neon_full_audit.gd`, `neon_edge_verify.gd`) + kaynak/sahne statik doğrulaması + 31 canlı oda PNG görsel incelemesi. **Salt-analiz:** hiçbir oyun dosyasına dokunulmamıştır.

---

## 1. Yönetici Özeti

| Metrik | Sonuç |
| --- | --- |
| Aktif oda kaydı (`RoomManager.ROOM_ORDER`) | **31 / 31** kayıtlı, sıfır eksik |
| Aktif kapı grafiği (`room_transition.gd`) | **60 / 60** kapı geçerli, **0** emekli hedef, **0** eksik spawn, **0** tek yönlü kırık kapı |
| `RETIRED_ROOM_FALLBACK` kapsamı | **16 / 16** emekli oda aktif odalara doğru eşleniyor |
| 31 oda + Final uçtan uca kapı yürüyüşü | **31 / 31** ulaşılabilir (`can_begin_final=true`, `Ending.PART_ONE` tetikleniyor) |
| Oyuncu fizik kalibrasyonu (canlı ölçüm) | Maks. zıplama yüksekliği **56.24 px** (`48` kare), koşarak yatay atlayış **135.28 px** |
| Toplam Bulgu | **11 bulgu — 1 × P0, 7 × P1, 3 × P2** |

### Genel Değerlendirme
Kapı/spawn omurgası ve 31 odalık ana hat mimarisi sağlamdır: aktif kapıların hiçbiri emekli 16 odaya çıkmaz ve tüm geri dönüş spawn'ları geçerlidir. Ancak **Paket B (47 → 31 oda) sadeleştirmesi** ve **v3 Lanet Ele Geçirilme (`Possession`) değişikliği** sonrasında kritik bir **P0 kampanya softlock'u** (`experiment_quarantine`) ile birlikte, 4 odada yanlış/donuk Günlük ipuçları, haritada emekli odalardan kalan hayalet mühür/köşe/kısayol izleri ve `mirrors_labyrinth` / `library_forbidden_wing` / `library_witness` odalarında ciddi yerleşim sürtünmeleri tespit edilmiştir.

---

## 2. Kanıtlı Bulgular

### `D1b-01` — `experiment_quarantine` (ODA 19): Kalıcı Kampanya Softlock'u ve Lanet Bulutu / v3 Ele Geçirilme Çelişkisi
- **Önem:** `P0`
- **Kategori:** `SOFTLOCK` / `MANTIK`
- **Konum:**
  - `scenes/rooms/experiment_quarantine.tscn:60-80` (`Sign`, `Cloud`, `BodyMark`)
  - `scripts/world/curse_cloud.gd:6-8,51-55`
  - `scripts/autoload/curse_manager.gd:3,21,89-90,123-216`
  - `scripts/autoload/puzzle_manager.gd:510-514`
  - `scripts/autoload/soul_manager.gd:14,22-26`
  - `scripts/story/campaign_objectives.gd:32`
- **Canlı Kanıt:**
  1. `experiment_quarantine`'de `Cloud` (`x=480..840`, genişlik `360 px`, `curse_per_second=50.0`) önünde **hiçbir `BloodThorn` veya ölümcül tuzak yoktur** (`20_experiment_quarantine.png` ve `.tscn` doğrulandı; buna karşılık `ODA 26 · core_threshold`'da `CloudThornA` vardır). Gölge Atılması (`ability_shadow_dash`) ise 5 oda sonra `ODA 24 · mirrors_shrine`'da açılır.
  2. Tabela (`Sign`: *"Bedenini kalkan yap"*), HUD (*"Sisi bedeninle aş; raftaki raporu al."*) ve 3/3 Günlük çözümü (*"Sise gir, lanetten öl; cesedin yanından geçip rafa zıpla."*) oyuncuya siste ölmesini söyler. Ancak `deep_d1b_verify.gd` (TEST 4A) canlı çıktısı:
     ```
     QUARANTINE_4A_STAND_IN_CLOUD: corpses_after=0 curse_after_possession=50.0 room_after_possession=experiment_quarantine
     ```
     `CurseManager` v3, `curse >= 100` olunca **ölüm değil Ele Geçirilme (`_begin_possession`)** başlatır: **0 ceset bırakır** ve laneti `POSSESSION_SAFE_CURSE = 50.0` seviyesine çeker.
  3. `neon_edge_verify.gd` (Bölüm A) ile 3 opsiyonel ruh toplandıktan sonra yapılan **16 kombinasyonluk canlı fizik koşusu** (`start_curse ∈ {0, 15, 30, 50}`, `max_dash ∈ {0, 1, 2, 3}`): **16/16 deneme başarısız (`crossed=false, poss=true`)**:
     ```
     QUAR start=0  max_dash=0 -> crossed=false max_x=780.6 end_curse=100.0 poss=true
     QUAR start=0  max_dash=3 -> crossed=false max_x=844.0 end_curse=100.0 poss=true
     QUAR start=50 max_dash=2 -> crossed=false max_x=668.7 end_curse=100.0 poss=true
     ```
  4. `SoulManager` ruhları isteğe bağlı ilan eder (`soul_manager.gd:14`), ancak bu odada düşmanlar dışında ölünebilecek hiçbir kaynak yoktur. Oyuncu 3 opsiyonel ruhu topladığı an düşmanlar kalıcı olarak silinir ve **oyun ODA 19'da %100 geri dönüşsüz softlock olur**.
- **Düzeltme Tarifi:** `core_threshold.tscn:137-149` (`CloudThornA`) desenini aynen `experiment_quarantine.tscn` içine uygula: bulutun sol kenarına (`x=440`, `anchor_x=660.0`, `anchor_y=288.0`, `hold_corpse=true`, `hold_id=&"quarantine_cloud_corpse"`) bir `BloodThorn` ekle, `Cloud.safe_radius`'u `185.0` yap (360 px bulutu tek cesetle temiz geçilsin) ve `HINTS[&"experiment_quarantine_done"]` metnini *"Bulutun başındaki kan dikenine iki kez dokun; cesedin sisi emer, yanından geçip rafa zıpla."* olarak güncelle.

---

### `D1b-02` — `awakening_memory_code` (7-2-5): Emekli Odalardan Kalan Hayalet Mühür (`Mühür: ?-?-?`) ve Haritada Asla Dolmayan Uyanış Mührü
- **Önem:** `P1`
- **Kategori:** `HAYALET-ODA` / `AKIŞ`
- **Konum:**
  - `scripts/ui/journal_ui.gd:489-493`
  - `scripts/ui/journal_map.gd:13,412-414`
  - `scripts/autoload/puzzle_manager.gd:57-64,325-329`
  - `scripts/autoload/game_state.gd:14`
  - `scenes/rooms/awakening_balcony.tscn:33-44`
- **Canlı Kanıt:**
  - `journal_seal.gd` & `deep_d1b_verify.gd` (TEST 1): Yeni oyun açıldığı andan itibaren Günlükte `"Mühür: ?-?-? | İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` görünür.
  - `neon_full_audit.gd` (Bölüm 7): 31 aktif odanın tamamı çözülüp bitirilince dahi `POST_31_AWAKENING_REGION_SEAL (awakening_memory_code): solved=false`.
  - Sebep: 7-2-5 kod mührü emekli `awakening_seal` odasında, 2 ve 5 haneleri emekli `awakening_crypt` ("mahzen") odasındaydı; `awakening_balcony`'deki `Telescope` bile `lore_id=&"balcony_view"` olduğu için `learn_seal_digit("7")` tetiklemiyor. Sonuçta Günlükteki `Mühür: ?-?-?` satırı tüm oyun boyunca çözülemiyor ve `JournalMap`'teki Uyanış bölge mührü elması (`REGIONS[0]`) asla dolmuyor.
- **Düzeltme Tarifi:** `journal_ui.gd:489-493` bloğunu yalnızca eski kayıtlarda (`seal_solved` veya herhangi bir hane öğrenilmişse) gösterilecek şekilde sınırla veya kaldır; `journal_map.gd:13`'ü `{"id": "awakening", "seal": &"awakening_vigil", "seal_alt": &"awakening_memory_code"}` yap; `puzzle_manager.gd:325-329` yetim ipucunu temizle.

---

### `D1b-03` — `mirrors_gallery` (ODA 21): Olmayan `mirrors_gallery_plate_1` Yüzünden Günlük İpucunun Yanlış Yöne Kilitlemesi
- **Önem:** `P1`
- **Kategori:** `KARMAŞIKLIK` / `MANTIK`
- **Konum:**
  - `scripts/autoload/puzzle_manager.gd:395-409,590`
  - `scenes/rooms/mirrors_gallery.tscn:118-157`
  - `scripts/story/campaign_objectives.gd:34`
- **Canlı Kanıt:**
  - `deep_d1b_verify.gd` (TEST 3):
    ```
    MIRRORS_GALLERY initial active_hint_id=mirrors_gallery_plate_1 tier3=Galerideki taşı soldaki ilk plakaya it.
    MIRRORS_GALLERY after cutting seal (plate_2): active_hint_id=mirrors_gallery_plate_1 tier3=Galerideki taşı soldaki ilk plakaya it.
    ```
  - `mirrors_gallery.tscn` içinde **sol plaka (`Plate1`) yoktur** — yalnızca ortadaki `GallerySeal` (`mirrors_gallery_plate_2`, `x=600`) ve sağdaki `Plate3` (`mirrors_gallery_plate_3`, `x=890`) vardır; `mirrors_gallery_plate_1` ancak `PathGate` açılınca `also_solve` ile işaretlenir. Oyuncu taşı sola itmeye çalışarak olmayan plakayı arar; üstelik `22_mirrors_gallery.png` HUD hedefi de çoğul *"Taşı plakalara taşı"* diyerek bu yanılsamayı pekiştirir.
- **Düzeltme Tarifi:** `puzzle_manager.gd:590`'ı `"mirrors_gallery": [&"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"]` yap, `HINTS[&"mirrors_gallery_plate_1"]` girişini kaldır ve `campaign_objectives.gd:34` metnini `"Ortadaki mührü ruhla kes, taşı sağdaki plakaya it."` olarak düzelt.

---

### `D1b-04` — `decay_weight` (ODA 06): Taş Plakaya İtildikten Sonra `decay_weight_corpse` İpucuna Asla Geçilememesi
- **Önem:** `P1`
- **Kategori:** `MANTIK` / `KARMAŞIKLIK`
- **Konum:**
  - `scripts/autoload/puzzle_manager.gd:239-248,575,607`
  - `scripts/ui/journal_ui.gd:246-259`
  - `scenes/rooms/decay_weight.tscn:145-196`
- **Canlı Kanıt:**
  - `deep_d1b_verify.gd` (TEST 2): `WeightStone` doğrudan `PressurePlate` (`x=470`) üstüne itildiğinde canlı çıktı:
    ```
    DECAY_WEIGHT stone_on_plate: plate_pressed=true latch_live=true latch_solved=false gate_open=false active_hint_id=decay_weight_latch tier3_hint=Taşı plakaya it; kapı ağırlık durdukça açık kalır.
    ```
  - `PressurePlate.latch_on_press = false` olduğu için taş plakada durdukça `decay_weight_latch` yalnız `live` olur, `solved` olmaz (kalıcı çözüm `PathGate`'ten geçince yazılır). `JournalUI._active_room_puzzle_id()` ise yalnızca `is_solved()` baktığından, taş zaten plakadayken bile Günlük oyuncuya *"Taşı plakaya it"* demeye devam eder ve `decay_weight_corpse` (diken + ikinci plaka) ipucunu **hiç göstermez**. Öte yandan `LEGACY_ROOM_DONE["decay_weight"] = [&"decay_weight_latch"]` olduğu için `decay_weight_latch` çözülse bile tüm oda bitmiş sayılır ve `decay_weight_corpse` yine atlanır.
- **Düzeltme Tarifi:** `PuzzleManager._active_unsolved_puzzle_for_room()` ve `JournalUI._active_room_puzzle_id()` içinde canlı durumdaki plakaları atla (`if not is_solved(pid) and not is_live(pid): return pid`) ve `LEGACY_ROOM_DONE["decay_weight"]` girdisini kaldır (veya `decay_weight_corpse` çözümünü şart koş).

---

### `D1b-05` — 4 Çok-Adımlı Odada Kapı Hâlâ Kilitliyken Günlüğün "Bu Odadaki Düzenekler Tamamlandı" Demesi
- **Önem:** `P1`
- **Kategori:** `AKIŞ` / `KARMAŞIKLIK`
- **Konum:**
  - `scripts/autoload/puzzle_manager.gd:573,591,594,598`
  - `scripts/ui/journal_ui.gd:276-284`
  - `scenes/rooms/awakening_vigil.tscn:24`, `scenes/rooms/mirrors_unbroken.tscn:117`, `scenes/rooms/mirrors_1927.tscn:17`, `scenes/rooms/core_seal_chamber.tscn:144`
- **Canlı Kanıt:**
  - `hintgap.gd` ve `neon_edge_verify.gd` (Bölüm F):
    ```
    HINT_VS_DOOR room=awakening_vigil    after=awakening_vigil_trace   door_locked=true journal_has_puzzle=false journal_body=Bu odadaki düzenekler tamamlandı...
    HINT_VS_DOOR room=mirrors_unbroken   after=mirrors_unbroken_mimic  door_locked=true journal_has_puzzle=false journal_body=Bu odadaki düzenekler tamamlandı...
    HINT_VS_DOOR room=mirrors_1927       after=mirrors_1927_walk       door_locked=true journal_has_puzzle=false journal_body=Bu odadaki düzenekler tamamlandı...
    HINT_VS_DOOR room=core_seal_chamber  after=core_seal_bond_3        door_locked=true journal_has_puzzle=false journal_body=Bu odadaki düzenekler tamamlandı...
    ```
  - Özellikle `mirrors_unbroken` (plaka sonrası `UnbrokenBeat` yüzleşmesi gerekli) ve `mirrors_1927` (yürüyüş sonrası `NightEcho` etkileşimi gerekli) odalarında 1. adım bitip kapı hâlâ kilitliyken Günlük *"Bu odadaki düzenekler tamamlandı. İlerleyebilir..."* diyerek oyuncuyu yanıltıyor.
- **Düzeltme Tarifi:** `ROOM_PUZZLES` listelerine 2. adım kapı kimliklerini ekle (`awakening_vigil`, `mirrors_unbroken`, `mirrors_1927`, `core_seal`) ve `HINTS` tablosunda eksik olan `awakening_vigil`, `mirrors_unbroken`, `mirrors_1927` için kısa 2. adım yönlendirme ipuçları tanımla.

---

### `D1b-06` — Haritada Var Olmayan 4 "Köşe Kaydı" Elması (`◇`) ve 2 Sahte Altın Kısayol Çizgisi
- **Önem:** `P1`
- **Kategori:** `HAYALET-ODA` / `GÖRSEL-UI`
- **Konum:**
  - `scripts/world/nook_record.gd:5-11`
  - `scripts/ui/journal_map.gd:24-27,280-289,481,512-516`
  - `scripts/world/room_transition.gd:22-31`
  - `scripts/world/cracked_wall.gd:9,72` + `scenes/rooms/decay_shilda_wall.tscn:35`
  - `scenes/rooms/decay_vines.tscn:181-190` + `scripts/world/vine_puzzle_lever.gd:4,27-38`
- **Canlı Kanıt:**
  1. `deep_d1b_verify.gd` (TEST 1): `MAP_GHOST_NOOK_DIAMONDS: ["nook:awakening_balcony", "nook:library_hall", "nook:library_forbidden_wing", "nook:experiment_cells"]`. 31 aktif `.tscn` sahnesinin **hiçbirinde** `nook_record.gd` düğümü bulunmamasına rağmen harita bu 4 aktif odada asla toplanamayacak altın elmas (`◇`) çiziyor; `nook_record.gd:6-9` ve `room_transition.gd:24-30` ayrıca 4 emekli odayı (`awakening_crypt`, `decay_catacombs`, `decay_cistern`, `experiment_observation`) listelemeye devam ediyor.
  2. `neon_edge_verify.gd` (Bölüm C): `decay_shilda_wall`'da duvar yıkılınca `shortcut_decay_crypt=true` yazılıyor → `JournalMap`, Çürüme ↔ Uyanış arasında **olmayan** bir kısayol çizgisi çiziyor (eski emekli `awakening_crypt` bağlantısı).
  3. `decay_vines`'ta sarmaşık zaten yakılıp `decay_vine_open=true` olduktan sonra arkasındaki `VineLever` (`x=776`) hâlâ etkileşilebilir duruyor; çekildiğinde `decay_vine_shortcut` çözülüyor ve `JournalMap` Çürüme ↔ Kütüphane arasında **olmayan** ikinci bir altın kısayol çizgisi çiziyor.
- **Düzeltme Tarifi:** `nook_record.gd:ROOM_NOOKS` ve `room_transition.gd:NOOK_ROOMS` içinden sahnede karşılığı olmayan tüm girdileri temizle; `journal_map.gd:SHORTCUT_LINKS` tablosundan gerçek kapısı olmayan sahte kısayolları kaldır; `vine_puzzle_lever.gd`'de `decay_vines` çözülüyse kolu pasifleştir/gizle.

---

### `D1b-07` — `mirrors_labyrinth` (ODA 23): Tavan Yansımalarının Üst HUD Altında Kalması ve Boşlukta Havada Duran `BridgeThorn`
- **Önem:** `P1`
- **Kategori:** `AKIŞ` / `GÖRSEL-UI`
- **Konum:**
  - `scenes/rooms/mirrors_labyrinth.tscn:29-32,102-113`
  - `scripts/world/built_room.gd:195-239`
- **Canlı Kanıt:**
  1. `neon_edge_verify.gd` (Bölüm B) ve `24_mirrors_labyrinth.png` gözlemi:
     ```
     LAB_PLAT_0 real_x=[290..400] real_y=250 -> refl_y=56..70 (HUD top banner ~0..64)
     LAB_PLAT_4 real_x=[810..900] real_y=250 -> refl_y=56..70 (HUD top banner ~0..64)
     LAB_PLAT_5 real_x=[830..900] real_y=270 -> refl_y=36..50 (HUD top banner ~0..64)
     ```
     `24_mirrors_labyrinth.png`'de `Hidden0` yansıması doğrudan üst-sol hedef metninin (`"Gerçek taşı sahtesinden ayır..."`) altında kalıyor; `Hidden5` (`refl_y=36..50`) ise tamamen `ODA 23 · Yansıma Labirenti` başlık şeridinin arkasında gizleniyor.
  2. `neon_full_audit.gd` (Bölüm 4): `BridgeThorn` `(940, 270)` noktasında, yani son platform kenarından (`x=900`) `40 px` ötede doğrudan ölümcül uçurumun (`300..1080`) üstünde havada duruyor. Üst basamaktan (`Hidden4`, `y=250`) etkileşim **tutmuyor** (`LAB_THORN_AT_(895,250): cands=[]`); oyuncu yansıması HUD altında gizlenen alt görünmez basamağa (`Hidden5`, `y=270`) inmeden köprü kuramıyor (`LAB_THORN_AT_(895,270): cands=[&"BridgeThorn"]`).
- **Düzeltme Tarifi:** `mirrors_labyrinth.tscn`'de `mirror_line = 182.0` yaparak tüm tavan yansımalarını HUD bandının altına (`y >= 80`) indir; `Hidden5`'i `x=830..955` olarak genişlet veya `BridgeThorn`'u `(890, 250)` üzerine alarak hem sağlam zemine oturt hem `Hidden4`'ten doğrudan erişilebilir kıl.

---

### `D1b-08` — `library_forbidden_wing` (ODA 14) ve `library_witness` (ODA 11): Keeper (Shilda) Doğuş Çakışmaları
- **Önem:** `P1`
- **Kategori:** `GÖRSEL-UI` / `AKIŞ`
- **Konum:**
  - `scenes/rooms/library_forbidden_wing.tscn:25-26,40-41`
  - `scenes/rooms/library_witness.tscn:39-40,154-155`
  - `scenes/rooms/awakening_passage.tscn:250-255`, `scenes/rooms/experiment_intake.tscn:44-45,129-130`, `scenes/rooms/mirrors_shrine.tscn:43-44,125-126`
- **Canlı Kanıt:**
  - `neon_full_audit.gd` (Bölüm 6) + PNG gözlemi:
    - `library_forbidden_wing`: `keeper=(150.0, 288.0) player=(150.0, 288.0) dist=0.0` → `15_library_forbidden_wing.png`'de Shilda ile Noroi birebir üst üste doğuyor.
    - `library_witness`: `keeper=(540.0, 288.0) SealEcho@(580.0, 270.0) dist=43.9` → `12_library_witness.png`'de Shilda doğrudan 3. tanık kırmızı balmumu mührünün üstünü örtüyor.
    - İkincil yakınlıklar: `awakening_passage` (`keeper=(1150,280)` ↔ `StepThorn@(1130,290)`, `22.4 px`), `experiment_intake` (`keeper=(680,288)` ↔ `ScaleStone@(640,289.5)`, `40.0 px`), `mirrors_shrine` (`keeper=(980,288)` ↔ `Shard2@(930,288)`, `50.0 px`).
- **Düzeltme Tarifi:** `keeper_observe` marker'larını oyuncu doğuşu ve etkileşim nesnelerinden en az `90 px` uzağa çek (`library_forbidden_wing`: `(820, 288)`, `library_witness`: `(855, 288)`, `experiment_intake`: `(980, 288)`).

---

### `D1b-09` — İlk 10 Dakika Onboarding (`ODA 01–03`) Sürtünmeleri: Zıplama Tuşu Eksikliği, Yanlış Prop Etiketleri ve `LessonStepHigh` İpucu Boşluğu
- **Önem:** `P2`
- **Kategori:** `KARMAŞIKLIK` / `AKIŞ`
- **Konum:**
  - `scripts/ui/hud_controller.gd:375`
  - `scenes/rooms/awakening_balcony.tscn:23,41`
  - `scenes/rooms/awakening_passage.tscn:153-159,250-255,315-346` + `scripts/autoload/puzzle_manager.gd:572`
  - `scenes/rooms/decay_vines.tscn:124-129,159-166,210-228` + `scripts/world/lore_point.gd:103-137`
- **Canlı Kanıt:**
  1. `01_awakening.png` ve `hud_controller.gd:375`: İlk kontrol satırı `"WASD yürü · Z saldır · X atıl · E etkileş · I günlüğü aç"` — **zıplama tuşu (`Space`/`W`) yazmıyor**; oysa 1 oda sonra (`ODA 02`) köprü/uçurum atlayışı gerekiyor.
  2. `02_awakening_balcony.png`: `Telescope` üstündeki etkileşim etiketi `"Gözlem Balkonu"` (odanın kendi adı!) çıkıyor (`lore_point.gd:104` `evidence_title`'ı aynen etikete bastığı için). Ayrıca sağ kapı başlığı `"Ses Geçidi"` derken `ROOM_TITLES_TR` ODA 03'ü `"Kırık Geçit"` adlandırıyor.
  3. `ODA 03 · awakening_passage`: `LessonStepHigh` (`64 px`) oyuncunun maksimum zıplama yüksekliğinden (`56.24 px`) yüksektir ve `LessonMass`'tan zıpla+atıl ile de ulaşılamaz (`PASSAGE_JUMP_DASH_MASS_TO_HIGH: reached=false`), yani ceset basamağı dersi amaçlandığı gibi çalışır; ancak `awakening_passage_rings` (3-1-4) çözülünce `ROOM_PUZZLES["awakening_passage"]` boşaldığı için (`PASSAGE_HINT_AFTER_RINGS_SOLVED: {}`) `LessonStepHigh` önünde takılan oyuncu Günlükten hiç ipucu alamıyor (`StepThorn.puzzle_hint=&"passage_step_high"` `HINTS` içinde yok!). Ayrıca `03_awakening_passage.png`'de `Decor/Candlestick (520,270)` doğrudan `Ring1 (520,288)` üstüne biniyor.
  4. `06_decay_vines.png`: `VineSign` etiketi `"Lanet İzi"` çıkıyor (`curse.png` yedeği), `FloorHazard (x=590)` ise `Decor/Rubble (x=520)` arkasında güçlükle seçiliyor.
- **Düzeltme Tarifi:** `hud_controller.gd:375`'e `Space zıpla` ekle; `lore_point.gd`'ye `interact_label` alanı ekleyip `Telescope`→`"Kırık Dürbün"`, `VineSign`→`"Sarmaşık İzi"` yap; `awakening_balcony.tscn:23` kapı başlığını `"Kırık Geçit"` yap; `awakening_passage`'ta `Candlestick`'i `x=450`'ye kaydır ve `passage_step_high` için Günlük ipucu ekle.

---

### `D1b-10` — Eksik/Yanlış Prop Görselleri, Eski Çoğul Metin Artıkları ve Düşük Bulmaca Sürtünmesi
- **Önem:** `P2`
- **Kategori:** `GÖRSEL-UI` / `AI-SLOP`
- **Konum:**
  - `scripts/world/reset_lever.gd:7-20` (`07_decay_weight.png`)
  - `scenes/rooms/decay_garden.tscn:173-176` (`10_decay_garden.png`) & `scenes/rooms/experiment_intake.tscn:64-78` (`17_experiment_intake.png`)
  - `scenes/rooms/experiment_cells.tscn:138-165` (`16_experiment_cells.png`)
  - `scripts/story/campaign_objectives.gd:28-29` & `scripts/autoload/puzzle_manager.gd:500-504`
  - `scripts/autoload/soul_manager.gd:18-21` (`11_library_hall.png`)
  - `scenes/rooms/library_hall.tscn:193-203` & `scenes/rooms/core_memory_vault.tscn:548-558`
- **Canlı Kanıt:**
  1. `07_decay_weight.png`: `ResetLever ("Taşı Sıfırla")` hiçbir sprite çizmiyor, boş havada sarı etkileşim halkası olarak duruyor.
  2. `10_decay_garden.png` & `17_experiment_intake.png`: `GardenBench` (taş bank) ve `Coat` (`Askıdaki Palto`) ikisi de yerde duran `photograph.png` (fotoğraf çerçevesi) sprite'ını kullanıyor.
  3. `16_experiment_cells.png`: `CellThorn (330,290)` doğrudan `CellPlate (330,300)` üstünü kapatıyor. HUD hedefi eski 3-hücre düzeninden kalma çoğul `"kapılar"` (`campaign_objectives.gd:28`), `experiment_intake` HUD hedefi ise tek kefe varken `"terazinin iki kefesini dengele"` (`campaign_objectives.gd:29`) diyor; `HINTS[&"experiment_authority"]` de hâlâ ayrı ayrı `"Hücre A, Hücre B, Kabul Kaydı"` eski tarifini kullanıyor.
  4. `11_library_hall.png`: `Soul_library_hall_crawler (x=330)` dost NPC `Arşivci (x=240)`'nin `90 px` yanında doğarak ilk diyalog/okuma akışını bölüyor.
  5. `library_hall` (`BookSaat=420, BookCicek=590, BookMuhur=760`) ve `core_memory_vault` (`Year1927=280, Year1995=440, YearSon=600`): Sıra bulmacası nesneleri zaten tam doğru soldan-sağa `1-2-3` sırasıyla dizili — oyuncu kafa yormadan düz yürüyüp `E` basarak çözüyor.
- **Düzeltme Tarifi:** `reset_lever.gd`'ye kol/ikon sprite'ı ekle; `GardenBench` ve `Coat` görsellerini uygun varlıkla değiştir; `experiment_cells`/`experiment_intake` HUD metinlerini tekil düzeneğe göre sadeleştir; `library_hall` crawler spawn X'ini `500+` yap; `library_hall` ve `core_memory_vault` sıra nesnelerinin X konumlarını karıştır.

---

### `D1b-11` — Aktif Kodda Kalan Emekli Oda Artıkları, 12 Yetim İpucu, `memory_seal_point` Yokluğu ve `core_entry_echo` Soğuk-Yükleme Riski
- **Önem:** `P2`
- **Kategori:** `HAYALET-ODA` / `MANTIK`
- **Konum:**
  - `scripts/autoload/puzzle_manager.gd:299-565` (`hintcov.gd`)
  - `scripts/autoload/game_state.gd:532`, `scripts/camera/follow_camera.gd:20`, `scripts/world/room_atmosphere.gd:28-62,77,297`
  - `scripts/world/memory_seal_point.gd` (yalnız 3 emekli `.tscn` içinde)
  - `scripts/world/core_crystal.gd:26-29` + `scripts/autoload/puzzle_manager.gd:600`
- **Canlı Kanıt:**
  1. `hintcov.gd` canlı çıktısı: `HINTS` içinde `ROOM_PUZZLES`'da hiç kullanılmayan **12 yetim ipucu** (`awakening_weight`, `awakening_memory_code`, `decay_greenhouse_pot`, `decay_archive_key`, `library_shelf_order`, `memory_*` ×5, `experiment_cell_b/c`).
  2. `memory_seal_point.gd` (lanet temizleyen mühür sunağı) 31 aktif odanın **hiçbirinde** yok (yalnız emekli `awakening_crypt`, `decay_catacombs`, `experiment_core_conduit` sahnelerinde kalmış). Oyuncu ele geçirilme sonrası `50.0` lanette kaldığında bilinçli bir arınma sunağı bulamıyor.
  3. `core_crystal.gd:26-29`: `ROOM_PUZZLES["core"]` ilk elemanı olan `core_entry_echo` yalnızca `RoomManager.room_changed` sinyalinde çözülüyor. Oyuncu doğrudan `core` içinden soğuk kayıt yüklerse (`apply_initial_room` sinyal yaymaz) ve `core_entry_echo` henüz kaydedilmediyse, final odasının Günlük ipucu olmayan bir Yankı Sunağı'ndan (*"Sunağa dokun, plakaya yürü"*) söz eder.
- **Düzeltme Tarifi:** `core_entry_echo`'yu `ROOM_PUZZLES["core"]`'dan çıkar (veya `core_crystal.gd:_ready()` içinde de işaretle); emekli oda dallarını (`game_state.gd:532`, `follow_camera.gd:20`) ve 12 yetim `HINTS` girişini temizle.

---

## 3. 31 Aktif Odanın Tam Özet Akış / Bulmaca / Karmaşıklık Tablosu

| Kod | Oda (`room_id`) | Durum | Kapı / Spawn | Bulmaca & İpucu | Karmaşıklık / Sürtünme |
| --- | --- | --- | --- | --- | --- |
| ODA 01 | `awakening` (Uyanış) | **İYİ** (P2) | `ExitPassage`→`awakening_balcony` · `Side_awakening_s_room` (gizli, `shadow_dash`) — OK | `CorpsePlate` + `AwakeningThorn` → `DoorGate`. Canlı basınca tek satır yön ipucu OK. | HUD'da zıplama tuşu eksik (`D1b-09`); `ForbiddenCrystal (x=340)` etkileşimsiz ama etkileşimli gibi parlıyor; Günlükte kalıcı hayalet `Mühür: ?-?-?` (`D1b-02`). |
| ODA 02 | `awakening_balcony` (Gözlem Balkonu) | **ORTA** (P1) | `awakening` ↔ `awakening_passage` — OK (`gap 580..800`) | `BridgeThorn` + `BridgePlank` (`80 px`) → `CrossedZone` çözülebilir. | `Telescope` etiketi `"Gözlem Balkonu"`, sağ kapı başlığı `"Ses Geçidi"` (`D1b-09`); Haritada hayalet `nook:awakening_balcony` (`D1b-06`); `Telescope` `7` hanesini öğretmiyor (`D1b-02`). |
| ODA 03 | `awakening_passage` (Kırık Geçit) | **ORTA** (P2) | `awakening_balcony` ↔ `awakening_vigil` (`req: awakening_passage_rings`) — OK | `RiftEchoStone` + `RingShrine` (`3-1-4`) + `LessonStepHigh (64 px)` + `StepThorn`. | `Ring1` üstünde `Candlestick` çakışıyor; halkalar çözülünce `StepThorn` (`passage_step_high`) için Günlük ipucu boş kalıyor (`D1b-09`); Keeper `StepThorn`'a `22.4 px` yakın. |
| ODA 04 | `awakening_vigil` (Nöbet Odası) | **ORTA** (P1) | `awakening_passage` ↔ `decay_vines` (`req: awakening_vigil`) — OK | Shilda tanışma + `VigilShades` (`awakening_vigil_trace`) + `SDiary1`. | `awakening_vigil_trace` bitip konuşma/veda tamamlanmadan `Door_decay_vines` kilitliyken Günlük "tamamlandı" diyor (`D1b-05`). |
| ODA 01A | `awakening_s_room` (S.'nin Odası) | **TEMİZ** | `awakening` (`Side_awakening_s_room`, `shadow_dash` gerekir) — OK | `WallNooks1` + `SDiaryShelf` (kilit/sıra yok, okuma epilogu). | Backtracking opsiyonel (Harita hızlı seyahatiyle kolay); `WallNooks1` yerde fotoğraf çerçevesi. |
| ODA 05 | `decay_vines` (Sarmaşık Yolu) | **ORTA** (P1) | `awakening_vigil` ↔ `decay_weight` — OK | `FlowerSource` + `FloorHazard` → çiçekli ceset `ShortcutBlock`'u yakar + `SDiary2`. | Sarmaşık yandıktan sonra `VineLever` çalışıp haritada sahte `decay↔library` kısayolu açıyor (`D1b-06`); `VineSign` etiketi `"Lanet İzi"`, `FloorHazard` enkaz arkasında (`D1b-09`). |
| ODA 06 | `decay_weight` (Ağırlık Salonu) | **SORUNLU** (P1) | `decay_vines` ↔ `decay_greenhouse` — OK | `WeightStone`→`PressurePlate` + `BloodThorn`→`CorpsePlate` → `PathGate`. | Taş plakaya itilince Günlük `decay_weight_latch`'te takılıp `decay_weight_corpse` ipucunu hiç göstermiyor (`D1b-04`); `ResetLever` spritesiz (`D1b-10`). |
| ODA 07 | `decay_greenhouse` (Sera) | **TEMİZ** | `decay_weight` ↔ `decay_shilda_wall` (`req: decay_greenhouse`) — OK | `GlassNote` + `PotShades` + `ThornB` (`solve_on_death`) → `ExitGate`. | İpucu (`shared_seal` JSON + gölge animasyonu) net ve doğrudan çözülebilir. |
| ODA 08 | `decay_shilda_wall` (Çatlak Duvar) | **ORTA** (P1) | `decay_greenhouse` ↔ `decay_garden` (`req: decay_shilda_wall_broken`) — OK | `WallThorn` (ceset bulutu emer) + Shilda hücumuyla `CrackedWall` yıkma (2 darbe, 3 ölümde 1 darbe). | Duvar yıkılınca `shortcut_decay_crypt` bayrağı haritada sahte `decay↔awakening` kısayolu çiziyor (`D1b-06`); Keeper `WallMarks`'a `40.8 px`. |
| ODA 09 | `decay_garden` (Solmuş Bahçe) | **İYİ** (P2) | `decay_shilda_wall` ↔ `library_hall` — OK | `FlowerInspect` + `ShildaGarden` → `ArchiveDoor`. | `GardenBench` yerde fotoğraf çerçevesi sprite'ı kullanıyor (`D1b-10`); `FlowerInspect` görseli çok silik. |
| ODA 10 | `library_hall` (Hafıza Kütüphanesi) | **ORTA** (P1) | `decay_garden` ↔ `library_witness` (`req: library_catalog`) — OK | `HallBeat` + `HallShrine` (`saat`, `cicek`, `muhur` → `also_solve: library_catalog`). | Haritada hayalet `nook:library_hall` (`D1b-06`); `Soul_crawler (x=330)` NPC `Arşivci`'nin hemen yanında (`D1b-10`); kitaplar zaten soldan-sağa 1-2-3 dizili. |
| ODA 11 | `library_witness` (Üç Tanık) | **ORTA** (P1) | `library_hall` ↔ `library_clockroom` (`req: library_witnesses`) — OK | `ClockEcho` + `FlowerEcho` + `SealEcho` → `WitnessSeal` (`251`). | Shilda (`x=540`) doğrudan `SealEcho (x=580)` üstünü örtüyor (`dist=43.9`, `12_library_witness.png`, `D1b-08`). |
| ODA 12 | `library_clockroom` (Saatler Odası) | **TEMİZ** | `library_witness` ↔ `library_page` (`req: library_clockroom`) — OK | `Clock1927` (`3`) + `Clock1995` (`9`) + cep saati (`6`) → `ClockDials` (`3-9-6`, canlı doğrulandı). | Diyaloglar (`library_clockroom.json`) her 3 rakamı açıkça veriyor; kadranlarda `✓` hizalanma geri bildirimi net. |
| ODA 13 | `library_page` (Unutulmuş Sayfa) | **TEMİZ** | `library_clockroom` ↔ `library_forbidden_wing` (`req: library_page_order`) — OK | `PageBeat` → `PageOrderPuzzle` (`experiment_started → door_closed → seal_engaged`) + `SDiary3`. | Modal üstünde sıra ipucu açık ve akış temiz. |
| ODA 14 | `library_forbidden_wing` (Yasak Kanat) | **SORUNLU** (P1) | `library_page` ↔ `experiment_cells` (`req: soul_seal_forbidden_2` + `seal_shard_1`) — OK | `SoulSlash` + `ProtocolSeal` + `Shard1` + `ProtocolSeal2` + `NotchWall`. | Shilda ile Noroi birebir `(150, 288)` noktasında üst üste doğuyor (`dist=0.0`, `15_library_forbidden_wing.png`, `D1b-08`); haritada hayalet `nook:library_forbidden_wing` (`D1b-06`). |
| ODA 15 | `experiment_cells` (Gözlem Hücreleri) | **ORTA** (P1) | `library_forbidden_wing` ↔ `experiment_intake` (`req: experiment_cells_seen`) — OK | `CellThorn` → `CellPlate` → `CellGate` → `Subject14Record` (`A:4, B:1`). | Haritada hayalet `nook:experiment_cells` (`D1b-06`); `CellThorn` doğrudan `CellPlate` üstünü kapatıyor ve HUD metni eski çoğul `"kapılar"` (`D1b-10`). |
| ODA 16 | `experiment_intake` (Kabul Odası) | **İYİ** (P2) | `experiment_cells` ↔ `experiment_circuit` (`req: experiment_intake`) — OK | `Admission` (`8`) + `Coat` + `ScaleStone`→`StonePlate`→`ScaleGate` + `SDiary4`. | `Coat` yerde fotoğraf çerçevesi; HUD `"iki kefe"` diyor oysa tek kefe var (`D1b-10`); Keeper `ScaleStone`'a `40 px` yakın. |
| ODA 17 | `experiment_circuit` (Yankı Devresi) | **TEMİZ** | `experiment_intake` ↔ `experiment_authority` (`req: experiment_circuit`) — OK | `CircuitBeat` (`EchoAltar`, `8 sn`) + `plate (270)` + `lever (750)` (`hold=1.6s`). | `18_experiment_circuit.png` çok temiz; ufak not: 3/3 ipucu *"kristale koş"* diyor ama sağdaki anahtar `Yankı Kolu` (`lever`). |
| ODA 18 | `experiment_authority` (Yetki Masası) | **İYİ** (P2) | `experiment_circuit` ↔ `experiment_quarantine` (`req: experiment_authority`) — OK | `AuthBeat` (`4-1-8` özetini doğrudan verir) + `AuthoritySeal` (`418`). | Tam çözülebilir; Günlük ipucu hâlâ eski 3-oda tarifini (*"Hücre A, Hücre B, Kabul Kaydı"*) söylüyor (`D1b-10`). |
| ODA 19 | `experiment_quarantine` (Karantina Mahzeni) | **KRİTİK (P0)** | `experiment_authority` ↔ `mirrors_reverse` (`req: experiment_quarantine_done`) — OK (`gap 1040..1160`, raf `960..1160 y=248`) | `Sign` + `Cloud (360 px)` + `Cassette` (`1060, 248`, rafa zıplama canlı doğrulandı). | **P0 HARD-SOFTLOCK:** `BloodThorn` yok, `Cloud` 16/16 denemede geçilemiyor, v3 Ele Geçirilme ceset bırakmıyor ve laneti `50`'ye sabitliyor; 3 opsiyonel ruh toplanınca oyun kalıcı kilitleniyor (`D1b-01`). |
| ODA 20 | `mirrors_reverse` (Ayna Geçidi) | **TEMİZ** | `experiment_quarantine` ↔ `mirrors_gallery` (`req: mirrors_reverse`) — OK | `InvertZone (320..680)` + `HazardA/B` + `ShieldedShade (670)` + `CrossedMarker` (`also_solve: mirrors_reverse`). | Ters yön uyarısı net; geçişte `also_solve` kapıyı sorunsuz açıyor. |
| ODA 21 | `mirrors_gallery` (Bedenler Galerisi) | **SORUNLU** (P1) | `mirrors_reverse` ↔ `mirrors_unbroken` (`req: mirrors_gallery`) — OK | `GallerySeal` (`plate_2`) + `GalleryStone`→`Plate3` (`plate_3`) → `PathGate` + `SDiary5`. | Olmayan `mirrors_gallery_plate_1` yüzünden Günlük tüm oda boyunca *"Taşı sola it"* diyerek yanlış yönlendiriyor (`D1b-03`). |
| ODA 22 | `mirrors_unbroken` (Kırılmayan Ayna) | **ORTA** (P1) | `mirrors_gallery` ↔ `mirrors_labyrinth` (`req: mirrors_unbroken`) — OK | `EchoAltar`→`EchoPlate` (`mirrors_unbroken_mimic`) → `UnbrokenBeat` (`mirrors_unbroken`). | Yankı plakası sonrası `ForwardLabyrinth` hâlâ kilitliyken Günlük *"tamamlandı"* diyor (`D1b-05`). |
| ODA 23 | `mirrors_labyrinth` (Yansıma Labirenti) | **SORUNLU** (P1) | `mirrors_unbroken` ↔ `mirrors_shrine` (`req: mirrors_labyrinth_crossed`) — OK (`gap 300..1080`) | `Hidden0..5` + `Platform0` + `FalseReflection` + `BridgeThorn (940,270)` + `Crossed`. | `Hidden0/2/4/5` tavan yansımaları üst HUD/başlık şeridi altında kalıyor; `BridgeThorn` boşluk üstünde havada ve `Hidden4`'ten erişilemiyor (`D1b-07`). |
| ODA 24 | `mirrors_shrine` (Ayna Tapınağı) | **TEMİZ** | `mirrors_labyrinth` ↔ `mirrors_1927` (`req: mirrors_shrine_trial` + `seal_shard_2`) — OK (`gap 780..860`) | `ShrineEcho` + `ShadowDash` + `Barrier1..3` + `Trial` + `Shard2`. | Akış ve `25_mirrors_shrine.png` görseli net; `gap=80 px` normal zıplama (`135 px`) + dash ile rahat geçiliyor. Keeper `Shard2`'ye `50 px`. |
| ODA 25 | `mirrors_1927` (1927 Gecesi) | **ORTA** (P1) | `mirrors_shrine` ↔ `core_threshold` (`req: mirrors_1927`) — OK (`platform 380..500 y=250`) | `NightWalk` (`mirrors_1927_walk`) → `NightEcho` (`mirrors_1927`) + `DateBrick`. | Yürüyüş bitip `NightEcho` okunmadan önce `Door_core_threshold` kilitliyken Günlük *"tamamlandı"* diyor (`D1b-05`); `NightShade` küçük mor kapsül görseliyle gözden kaçabiliyor (`26_mirrors_1927.png`). |
| ODA 26 | `core_threshold` (Son Eşik) | **TEMİZ** | `mirrors_1927` ↔ `core_seal_chamber` (`req: core_threshold`) — OK | `ThreshBeat` + `CloudThornA` (`anchor_x=560`, `hold_corpse=true`) + `Cloud (240 px, safe=135)` + `Crossed`. | Bulut-ceset mekaniği burada tam olması gerektiği gibi çalışıyor (`27_core_threshold.png` tertemiz). |
| ODA 27 | `core_seal_chamber` (Mühür Odası) | **ORTA** (P1) | `core_threshold` ↔ `core_memory_vault` (`req: core_seal`) — OK | `Bond1..3` (soldan sağa Ruh Kesimi) → `AutoSealBeatScript` (`core_seal`). | 3. bağ sonrası diyalog iptal edilirse kapı kilitliyken Günlük *"tamamlandı"* diyor (`D1b-05`). |
| ODA 28 | `core_memory_vault` (Hafıza Kasası) | **İYİ** (P2) | `core_seal_chamber` ↔ `core_bloom_garden` (`req: core_vault_order`) — OK | `VaultShrine` (`1927`, `1995`, `son`, canlı doğrulandı) + `Vault`. | Sorunsuz çözülebilir; ancak sütunlar zaten soldan-sağa `1927 → 1995 → Son` dizili olduğundan bulmaca sürtünmesi düşük (`D1b-10`). |
| ODA 29 | `core_bloom_garden` (Çiçek Bahçesi) | **TEMİZ** | `core_memory_vault` ↔ `core` (`req: core_bloom_order`) — OK | `BloomVeil` (`Gölge Atılması` → `core_bloom_weight`) + `Reconcile` (Shilda final seçimi → `core_bloom_order`). | Akış, seçim diyalogu ve `30_core_bloom_garden.png` görsel atmosferi çok güçlü. |
| ODA 30 | `core` (Çekirdek) | **İYİ** (P2) | `core_bloom_garden` ← `BackGarden` — OK | `CoreCrystal` → `CoreDefense` (1 dalga, 4 gölge, kristal 3 can) → kesintisiz `Ending.PART_ONE`. | Normal girişte `core_entry_echo` oto-çözülüyor; soğuk kayıt yüklemesinde `room_changed` yayınlanmadığı için hayalet sunak ipucu riski var (`D1b-11`). |

---

## 4. İlk 10 Dakika Onboarding, Platform Geometrisi ve Emekli Oda Özeti

- **İlk 10 Dakika (`ODA 01 → ODA 04`):** Genel ritim (ceset plakası → ceset köprüsü → ses halkaları + ceset basamağı → Shilda ile tanışma) temiz ve tutarlı bir öğrenme eğrisi kuruyor. En belirgin sürtünmeler: HUD başlangıç kontrol satırında **zıplama tuşunun unutulması**, `Telescope`'un `"Gözlem Balkonu"` etiketi basması, `ODA 03`'te halkalar sonrası 64 px basamak için Günlük ipucunun susması (`D1b-09`) ve Günlükte en baştan çözülemez `Mühür: ?-?-?` girdisinin görünmesi (`D1b-02`).
- **Platform & Boşluk Geometrisi:** Oyuncu canlı ölçümde **56.24 px** zıplama yüksekliğine ve **135.28 px** koşu-zıplama yatay menziline sahip. `awakening_balcony` (`220 px` boşluk → ceset + `80 px` kalasla `70+70 px`), `mirrors_shrine` (`80 px` boşluk) ve `experiment_quarantine` (`y=248` raf → `40 px` dikey) fiziksel olarak rahat aşılıyor. Tek gerçek platform/navigasyon sürtünmesi `mirrors_labyrinth`'te (`D1b-07`) ve `awakening_passage` `LessonStepHigh` ipucu boşluğundadır (`D1b-09`).
- **Backtracking:** Ana akış neredeyse tamamen lineer (`ODA 01 → ODA 30`) ve Harita üzerinden hızlı seyahat (`JournalMap`) destekli; tek isteğe bağlı geri dönüş `ODA 01A · awakening_s_room` içindir (`ability_shadow_dash` sonrası).
- **Emekli 16 Oda Denetimi:** Aktif 60 kapının hiçbiri emekli 16 odaya yönlenmiyor ve `RETIRED_ROOM_FALLBACK` 16/16 tam kapsıyor. Ancak emekli odaların izleri hâlâ **oyuncuya görünür 4 aktif yüzeyde** hayalet oluşturuyor: (1) Günlük `Mühür: ?-?-?` + Uyanış harita mührü (`D1b-02`), (2) Harita `nook:*` elmasları (`D1b-06`), (3) Harita `shortcut_decay_crypt` / `decay_vine_shortcut` sahte kısayolları (`D1b-06`), (4) `memory_seal_point` arınma sunaklarının tümünün emekli odalarda kalması (`D1b-11`).
