# THE ROOM REMEMBERS v1.22.0 (`1c34fb2`) — `D1a` Derin Denetim Raporu
**Kapsam:** Akış, 31 Aktif Oda Düzeni, Kapı/Spawn Grafiği, Bulmaca Çözülebilirliği, Oyuncu Karmaşıklığı & Canlı PNG Görsel Doğrulaması  
**Test Ortamı:** Godot `v4.7.2.stable` (headless, `TORIMON_FRESH=1`, izole `/tmp/trr_v122_d1a`) + `/tmp/trr_v122_shots/rooms/` (31/31 canlı oda PNG)  
**Test Edilen Sürüm:** `1c34fb2` (`config/version="1.22.0"`)

---

## 1. Yönetici Özeti

- **İncelenen aktif oda sayısı:** **31 / 31** (`ODA 01..30` ana yol + `ODA 01A` `awakening_s_room` yan odası) + Final (`CoreDefense` → `Ending.PART_ONE`).
- **Bulgu dağılımı:** **0 P0** · **7 P1** · **4 P2** (Toplam **11** doğrulanmış bulgu).
- **Genel Akış & Çözülebilirlik Kararı:**
  - **Kapı/Spawn Grafiği:** 31 aktif odanın tamamı `RoomManager._rooms` içine eksiksiz kayıtlıdır (`missing=0`, `extra=0`). Tüm kapılar doğrudan aktif 31 odaya bağlanır (`door_issues=0`, `spawn_issues=0`), emekli 16 odaya giden hayalet kapı veya tek yönlü kırık dönüş bulunmamıştır. Tüm spawn noktaları oda sınırları içinde, sağlam zemin üstündedir ve hiçbir tehlike alanıyla çakışmamaktadır.
  - **Bulmaca Çözülebilirliği:** Ana yoldaki tüm zorunlu bulmacalar ve `awakening_s_room` canlı headless Godot koşusunda uçtan uca çözülmüştür; oyun baştan sona yumuşak kilit (softlock) olmadan tamamlanabilmektedir. Zorunlu geri dönüş (backtracking) sıfırdır; tek yan oda (`awakening_s_room`, `ODA 01A`) `ODA 24`'te açılan Gölge Atılması sonrası Günlük Haritası hızlı seyahatiyle 2 dokunuşta erişilebilir.
  - **Kritik Zayıflıklar (P1):** Dalga 1A/2A oda daraltmasından kalan **hayalet bulmaca/oda referansları** (özellikle `mirrors_gallery_plate_1` yanlış yönlendiren ipucu, Günlük `İzler` sekmesindeki kalıcı `Mühür: ?-?-? / Mahzen` satırı, Haritada dolmayan Uyanış bölge mührü ve 4 sahte `◇` köşe işareti), `ODA 01` plaka onboarding ipucunun ölü kod olması, çukur ölümlerinde 8 Godot fizik flushing hatası üretmesi ve `ODA 23 mirrors_labyrinth`'te `BridgeThorn`'un görünmez platformun 40 px dışında uçurum üstünde asılı kalmasıdır.

---

## 2. Doğrulanmış Bulgular (`D1a-01` .. `D1a-11`)

### `D1a-01` — `ODA 21 mirrors_gallery`: Günlük ve Ölüm İpucu Silinmiş `Plate1`'e Yönlendirerek Oyuncuyu Doğrudan Yanıltıyor
- **Önem:** `P1` | **Kategori:** `MANTIK` / `KARMAŞIKLIK`
- **Konum:** `scripts/autoload/puzzle_manager.gd:395-399`, `scripts/autoload/puzzle_manager.gd:590`, `scenes/rooms/mirrors_gallery.tscn:118-167`, `scripts/story/campaign_objectives.gd:34`
- **Kanıt (Canlı Godot & PNG):**
  - `mirrors_gallery.tscn` sahnesinde yalnızca iki engel vardır: `GallerySeal` (`puzzle_id = &"mirrors_gallery_plate_2"`, `x=600`) ve `Plate3` (`puzzle_id = &"mirrors_gallery_plate_3"`, `x=890`). `Plate1` (`mirrors_gallery_plate_1`) sahneden silinmiştir (`PathGate` yalnızca `plate_2` + `plate_3` dinler ve çözülünce `also_solve` ile `plate_1`'i sahte olarak kapatır).
  - Buna karşın `PuzzleManager.ROOM_PUZZLES["mirrors_gallery"]` hâlâ `[&"mirrors_gallery_plate_1", &"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"]` sırasındadır. Canlı Godot çıktısı:
    ```text
    [D1a] mirrors_gallery hint pid=mirrors_gallery_plate_1 | T1='Galerideki ilk plaka bir ağırlık bekliyor.' | T2='Taşı sola it; plaka ağırlığı duyunca kalıcı kilitlenir.' | T3='Galerideki taşı soldaki ilk plakaya it.'
    ```
  - Ayrıca `22_mirrors_gallery.png` üstündeki HUD hedefi `"Taşı plakalara taşı; aradaki mührü ruhla kes."` diyerek çoğul plaka vaat eder. Oyuncu `GalleryStone`'u sola (`x=280 -> 240`) ittiğinde hiçbir plaka bulamaz; çözüm sağdaki mührü kesip taşı sağdaki tek plakaya itmektir.
- **Düzeltme Tarifi:** `puzzle_manager.gd:590` içinden `&"mirrors_gallery_plate_1"` kaldırılsın (`[&"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"]`), `HINTS["mirrors_gallery_plate_1"]` temizlensin; `campaign_objectives.gd:34` `"Aradaki mührü ruhla kes; taşı sağdaki plakaya it."` olarak tekil güncellensin.

---

### `D1a-02` — Emekli `awakening_seal` (725) & `awakening_crypt` (Mahzen) Kalıntıları: Günlük "İzler" ve Harita Uyanış Bölge Mührü Kalıcı Bozuk
- **Önem:** `P1` | **Kategori:** `HAYALET-ODA` / `GÖRSEL-UI`
- **Konum:** `scripts/ui/journal_ui.gd:489-493`, `scripts/ui/journal_map.gd:13`, `scripts/autoload/puzzle_manager.gd:325-329`, `scripts/autoload/ending_manager.gd:33-34`
- **Kanıt (Canlı Godot):**
  - 725 kodunun mührü (`awakening_seal`) ve 2/5 rakamlarının bulunduğu Mahzen (`awakening_crypt`) emekli 16 oda arasındadır. Aktif 31 odada `awakening_memory_code` bulmacasını çözen veya `seal_digits` öğreten hiçbir düğüm kalmamıştır (`awakening_balcony` Dürbün metni yalnızca köprü ipucu verir).
  - Yeni oyunda (`TORIMON_FRESH=1`) Günlük → `İzler` canlı çıktısı:
    ```text
    [D1a] JournalUI _append_world_traces on fresh game: [{ "title": "Mühür: ?-?-?", "body": "İzler balkondaki mercekte, mahzendeki tablette ve yatakta." }, ...]
    ```
    Oyuncuyu oyunda olmayan "Mahzen"e yönlendirir ve oyun bittiğinde bile `Mühür: ?-?-?` olarak kalır.
  - 31 odanın tüm aktif bulmacaları çözüldükten sonra Harita mühür durumu canlı çıktısı:
    ```text
    [MAP_SEAL] region=awakening solved=false (seal=awakening_memory_code alt=)
    [MAP_SEAL] region=decay solved=true ...
    [MAP_SEAL] region=library solved=true ...
    [MAP_SEAL] region=experiment solved=true ...
    [MAP_SEAL] region=mirrors solved=true ...
    [MAP_SEAL] region=core solved=true ...
    ```
    6 bölgeden 5'i dolarken **Uyanış bölge mührü asla tamamlanamıyor**. `EndingManager.prep_status()` de emekli `awakening_weight` ve `awakening_memory_code` okuduğu için `{ "weight": false, "code": false, ... }` döndürüyor.
- **Düzeltme Tarifi:** `journal_ui.gd:489-493` bloğu yalnızca eski kayıt uyumluluğu için (en az bir hane veya `awakening_memory_code` mevcutsa) gösterilsin; `journal_map.gd:13` Uyanış bölge mührü `{"id": "awakening", "seal": &"awakening_vigil", "seal_alt": &"awakening_memory_code"}` yapılsın; `ending_manager.gd:33-34` `awakening_corpse_plate` ve `awakening_vigil` ile güncellensin.

---

### `D1a-03` — Kaldırılmış `NookRecord` Sistemi Haritada 4 Kalıcı Sahte `◇` İşareti Bırakıyor & `room_transition.gd` Emekli Oda KeyError Riski Taşıyor
- **Önem:** `P1` | **Kategori:** `HAYALET-ODA` / `GÖRSEL-UI`
- **Konum:** `scripts/world/nook_record.gd:5-11`, `scripts/ui/journal_map.gd:481,512-516`, `scripts/world/room_transition.gd:22-31,295`
- **Kanıt (Canlı Godot):**
  - 31 aktif odanın tamamının canlı düğüm taraması:
    ```text
    [D1a] NookRecord.TOTAL=8 ROOM_NOOKS={ "awakening_balcony": "balcony", "awakening_crypt": "crypt", "decay_catacombs": "catacombs", "decay_cistern": "cistern", "library_hall": "hall", "library_forbidden_wing": "forbidden", "experiment_cells": "cells", "experiment_observation": "observation" }
    [D1a] Active NookRecord nodes across all 31 rooms: []
    ```
  - Aktif oyunda **0** adet `NookRecord` düğümü olmasına rağmen `JournalMap._draw_region` (satır 481 ve 512) `awakening_balcony`, `library_hall`, `library_forbidden_wing` ve `experiment_cells` düğümlerinin sağ üst köşesine **asla toplanamayan 4 altın `◇` işareti** çizer (oyuncuyu olmayan gizli kayıt aramaya zorlar).
  - Ayrıca `room_transition.gd:22-31` `NOOK_ROOMS` içinde 4 emekli odayı barındırır ve satır 295'teki `ROOM_TITLES[NOOK_ROOMS[id]]` sözlük erişimi (`ROOM_TITLES` yalnızca 31 aktif odayı içerdiğinden) `_show_missing_nooks()` tetiklenirse doğrudan anahtar hatası (KeyError) fırlatır.
- **Düzeltme Tarifi:** `NookRecord` sistemi 31 odalı sürümde kaldırıldıysa `NookRecord.ROOM_NOOKS` boşaltılsın, `journal_map.gd:481,512-516` işaretçi çizimi kaldırılsın ve `room_transition.gd:22-31,295` emekli odalardan arındırılsın (`ROOM_TITLES.get(..., "")`).

---

### `D1a-04` — `ODA 01 awakening`: Dalga 2A Plaka Onboarding İpucu 100% Ölü Kod (`CorpsePlate` Oyuncuyu Algılamıyor)
- **Önem:** `P1` | **Kategori:** `AKIŞ` / `MANTIK`
- **Konum:** `scripts/story/awakening_room.gd:13-32`, `scenes/rooms/awakening.tscn:182-186`, `scripts/world/pressure_plate.gd:24-27`
- **Kanıt (Canlı Godot):**
  - `awakening_room.gd` oyuncuya ilk odada ceset-plaka mekaniğini sezdirmek için `Interactive/CorpsePlate`'in `body_entered` sinyaline bağlanıp `"Ağırlığın çekilince sürgü düşüyor — plakada kalacak bir beden gerek."` repliğini oynatmayı hedefler.
  - Ancak `awakening.tscn:182-186`'da `accept_player` `false` kaldığından `pressure_plate.gd:25` çarpışma maskesini `1 | 64 = 65` yapar (oyuncu katmanı `2` dışarıda kalır). Canlı test çıktısı:
    ```text
    [D1a] CorpsePlate collision_mask=65 accept_player=false (player layer=2)
    [D1a] After stepping on CorpsePlate: dialogue_open=false plate_hint_shown=false
    ```
  - İlk 2 dakikada oyuncunun plakaya basıp hiçbir tepki alamaması onboarding akışını zayıflatır.
- **Düzeltme Tarifi:** `awakening_room.gd:_ready()` içinde `plate.collision_mask |= 2` eklensin (ağırlık hesabı `pressure_plate.gd:114` `accept_player` kontrolünü koruduğu için plaka oyuncuyla açılmaz, ama `body_entered` onboarding ipucu çalışır).

---

### `D1a-05` — Çukur Ölümünde Senkron Fizik Mutasyonu (`built_room.gd:147`): 8 Godot Motor Hatası & Bozuk Ceset Etkileşimi
- **Önem:** `P1` | **Kategori:** `MANTIK` / `DEBUG`
- **Konum:** `scripts/world/built_room.gd:147`, `scripts/keeper/keeper_controller.gd:650`, `scripts/autoload/corpse_manager.gd:249`, `scripts/world/corpse.gd:36,37,42`
- **Kanıt (Canlı Godot):**
  - `built_room.gd:147` çukur (`Pit*`) `body_entered` fizik sinyali sırasında doğrudan `DeathManager.request_death(&"hazard")` çağırır. `ODA 19 experiment_quarantine` `Pit1040` düşüşünde Godot fizik sunucusu 8 hata bastı:
    ```text
    ERROR: Can't change this state while flushing queries. Use call_deferred() or set_deferred() to change monitoring state instead.
       at: body_set_shape_disabled (keeper_controller.gd:650 <- death_manager.gd:127 <- built_room.gd:147)
       at: body_set_shape_as_one_way_collision (corpse.gd:36,37 <- corpse_manager.gd:249 <- built_room.gd:147)
    ERROR: Function blocked during in/out signal. Use set_deferred("monitorable", true/false).
       at: set_monitorable (corpse.gd:42 <- corpse_manager.gd:249 <- built_room.gd:147)
    ```
  - Hata sonucu çukur ölümünden doğan cesedin `one_way_collision` ayarı ve `monitorable = true` etkileşimi reddedilir (ceset taşınamaz / üstüne zıplama bozulur). `awakening_balcony`, `experiment_quarantine`, `mirrors_labyrinth` ve `mirrors_shrine` çukurlarının tamamı etkilenir.
- **Düzeltme Tarifi:** `built_room.gd:147` lambdası `DeathManager.request_death.call_deferred(&"hazard")` yapmalı; `corpse.gd:36,37,42` ve `keeper_controller.gd:650` fizik durum değişikliklerinde `set_deferred` kullanmalı.

---

### `D1a-06` — `ODA 06 decay_weight`: Taş Plakaya İtilince İpucu Hâlâ Taş İtmeyi Söylüyor; `LEGACY_ROOM_DONE` İkinci Aşamayı Boğuyor
- **Önem:** `P1` | **Kategori:** `MANTIK` / `KARMAŞIKLIK`
- **Konum:** `scripts/autoload/puzzle_manager.gd:240-248,575,607`, `scenes/rooms/decay_weight.tscn:191-196`
- **Kanıt (Canlı Godot):**
  - `decay_weight` iki ağırlık ister: `WeightStone` → `PressurePlate` (`decay_weight_latch`) ve `BloodThorn` → `CorpsePlate` (`decay_weight_corpse`). Taş plakaya itildiğinde `decay_weight_latch` yalnızca `live=true` olur (`PathGate` geçilene dek `solved=false` kalır). Canlı test çıktısı:
    ```text
    [D1a] After stone on PressurePlate (live=true, solved=false): active_hint_pid=decay_weight_latch body='Sürgülü kapı kilitli.'
    [D1a] If decay_weight_latch solved (corpse NOT solved): gate_is_open=true journal_hint={  }
    ```
  - Oyuncu taşı zaten itip 2. plaka için ipucu istediğinde (3. kademede bile) sistem hâlâ `"Taşı plakaya it"` der, `decay_weight_corpse` ipucuna geçmez. Üstelik `LEGACY_ROOM_DONE["decay_weight"] = [&"decay_weight_latch"]` ve `PathGate.legacy_puzzle = &"decay_weight_latch"` nedeniyle `decay_weight_latch` çözülü bir kayıtta ikinci plaka atlanır ve ipucu tamamen kaybolur.
- **Düzeltme Tarifi:** `puzzle_manager.gd:244-248` (`_active_unsolved_puzzle_for_room`) hem `is_solved(id)` hem de `is_live(id)` olan adayları atlayarak sıradaki gerçek eksik bulmacaya (`decay_weight_corpse`) geçmeli; `LEGACY_ROOM_DONE["decay_weight"]` eski sürüm göçü haricinde kaldırılmalı.

---

### `D1a-07` — `ODA 23 mirrors_labyrinth`: `BridgeThorn` Görünmez Platformun 40 px Dışında Uçurumun Üstünde Havada Duruyor
- **Önem:** `P1` | **Kategori:** `KARMAŞIKLIK` / `AKIŞ`
- **Konum:** `scenes/rooms/mirrors_labyrinth.tscn:29,32,102-115`
- **Kanıt (Canlı Godot):**
  - `floor_gaps = (300.0, 1080.0)` çukurunun üstündeki son görünmez basamaklar `Hidden4` (`810..900, y=250`) ve `Hidden5` (`830..900, y=270`) **`x=900.0`** noktasında biter. Ancak `BridgeThorn` **`(940.0, 270.0)`** koordinatındadır (zeminsiz boşluğun 40 px içinde havada). Canlı fizik testi:
    ```text
    [D1a] mirrors_labyrinth player@(865,270) on Hidden5[830..900]: on_floor=true overlaps_BridgeThorn=false
    [D1a] mirrors_labyrinth player@(880,270) on Hidden5[830..900]: on_floor=true overlaps_BridgeThorn=true
    ```
  - Oyuncu görünmez bir platformun sol yarısından (`830..872`) dikene etkileşemiyor; kenara yalnızca **20 px** (`880..900`) kala etkileşim menziline giriyor ve birkaç piksel fazla yürürse ölüm çukuruna düşüyor.
- **Düzeltme Tarifi:** `BridgeThorn` `position = Vector2(880.0, 270.0)` (doğrudan `Hidden5` üstüne) alınmalı ve `Hidden5` görünür bir köprü başı basamağı olarak `[810..910]` aralığına genişletilmelidir (`anchor_x = 990.0` korunur).

---

### `D1a-08` — `ODA 05 decay_vines`: `VineGate` Kılıç Vuruşu İpucu Ölü Kod (`collision_layer = 1`) + `FloorHazard` Molozla Kısmen Gizli
- **Önem:** `P2` | **Kategori:** `MANTIK` / `GÖRSEL-UI`
- **Konum:** `scripts/world/vine_gate.gd:24,91,114-118`, `scenes/rooms/decay_vines.tscn`, `/tmp/trr_v122_shots/rooms/06_decay_vines.png`
- **Kanıt (Canlı Godot & PNG):**
  - Canlı çıktı: `VineGate pos=(650.0, 248.0) collision_layer=1 burn_radius=64.0 (player attack_area mask=44)` (`4 | 8 | 32`). `CrackedWall` (`1 | 32`) aksine `VineGate` `LAYER_BREAKABLE (32)` taşımadığı için oyuncu sarmaşığa kılıç salladığında `receive_sword_hit()` (`"Kılıç işlemiyor. Yalnız çiçekli bir beden bu kökü yakar."`) **hiç çağrılmaz**.
  - Ayrıca `06_decay_vines.png` görselinde `FloorHazard` (`x=590`) sağdaki büyük `Rubble` mezar taşı dekorunun dibinde/altında kısmen örtülüdür; `FlowerSource` (`x=330`) ise arka plandaki kırmızı çiçeklerle boyutu nedeniyle kolayca karışır. (Not: Çiçekle `FloorHazard`'a yürüyerek ölüm canlı testte `corpses=[[622.0, true]]` ile `ShortcutBlock`'u başarıyla yakmıştır.)
- **Düzeltme Tarifi:** `vine_gate.gd:24` ve `_apply()` içinde kapalıyken `collision_layer = 1 | 32` yapılsın; `decay_vines.tscn` içinde `Rubble` `FloorHazard`'dan uzağa çekilsin ve `FlowerSource` üstüne belirgin parıltı/ölçek verilsin.

---

### `D1a-09` — Görsel Tıkanıklık, Gömülü Plaka ve Çakışan Etkileşim Noktaları (Canlı 31 PNG İncelemesi)
- **Önem:** `P2` | **Kategori:** `GÖRSEL-UI` / `KARMAŞIKLIK`
- **Konum & PNG Kanıtı:**
  1. **`ODA 03 awakening_passage`** (`03_awakening_passage.png`): Mavi `Ring1` (`x=520`) etkileşim sütunu, dekoratif `Candlestick` + `Rubble` ile bire bir üst üste biniyor; çentik/etkileşim silueti arka dekorla karışıyor.
  2. **`ODA 10 library_hall`** (`11_library_hall.png`, `scripts/autoload/soul_manager.gd:19`): `Soul_library_hall_crawler` (`x=330`) girişteki dost NPC `Arşivci` (`HallBeat`, `x=240`) ile yalnızca **90 px** mesafede doğuyor; oyuncu Arşivci'yi dinlemeye çalışırken hemen yanında agresif düşman beliriyor.
  3. **`ODA 11 library_witness`** (`12_library_witness.png`, `scripts/keeper/keeper_controller.gd:55`): Shilda (`x=540`) üçüncü tanık `SealEcho` (`x=580`) ile neredeyse üst üste duruyor; Shilda'nın pelerini yerdeki kırmızı mührü kısmen örtüyor ve etkileşim odağı çakışıyor.
  4. **`ODA 15 experiment_cells`** (`16_experiment_cells.png`, `scenes/rooms/experiment_cells.tscn:138-157`): `CellPlate` (`x=330, y=300`, `Sprite2D y=304`) ile `CellThorn` (`x=330, y=290`) aynı X'te; plaka görseli zeminin altına gömülüp diken altında tamamen görünmez kalmış.
  5. **`ODA 06 decay_weight`** (`07_decay_weight.png`): `ResetLever` (`x=190`, `"Taşı Sıfırla"`) hiçbir kol/mekanizma görseli olmadan yalnız boş parlayan bir halka olarak görünüyor.
  6. **`ODA 21 mirrors_gallery`** (`22_mirrors_gallery.png`) & **`ODA 14 library_forbidden_wing`** (`15_library_forbidden_wing.png`): `mirrors_gallery` sağındaki `Rubble` yığını ayna zemin çizgisinin üstünde havada duruyor; `library_forbidden_wing`'de `Shard1` şamdanla, `SoulSlash` kitap yığınıyla çakışıyor.
- **Düzeltme Tarifi:** Etkileşim düğümleri ile dekor/NPC/düşman arasında en az `80–120 px` yatay boşluk bırakılsın; `library_hall/crawler` `x=500+` konumuna, `library_witness` Shilda `x=490` veya `x=660` konumuna alınsın; `experiment_cells` `CellPlate` `y=288` üstüne taşınıp `CellThorn`'dan `30 px` ayrılsın; `ResetLever`'a kol sprite'ı eklensin.

---

### `D1a-10` — Güncelliğini Yitirmiş HUD Hedefi, Kaldırılmış Mekanik Kalıntısı ve `experiment_quarantine` Tavan Altı Çukur Sürtünmesi
- **Önem:** `P2` | **Kategori:** `KARMAŞIKLIK` / `AKIŞ`
- **Konum & Kanıt:**
  - **`ODA 16 experiment_intake`** (`scripts/story/campaign_objectives.gd:29`, `17_experiment_intake.png`): HUD `"terazinin iki kefesini dengele"` diyor, fakat sahnede yalnızca **1 kefe (`StonePlate`)** var (`PuzzleManager.HINTS` tek kefeye güncellenmiş). Ayrıca `Coat` (`x=440`) palto değil çerçeveli fotoğraf sprite'ı kullanıyor (`ODA 09 decay_garden` `GardenBench` de taş bank yerine çerçeveli fotoğraf kullanıyor — `10_decay_garden.png`).
  - **`ODA 15 experiment_cells`** (`campaign_objectives.gd:28`, `puzzle_manager.gd:550-559`): HUD `"kapılar bir ağırlık bekliyor"` (çoğul) diyor, oysa oda tek hücreye (`CellGate`) indirilmiş; `HINTS["experiment_cell_b"]` ve `["experiment_cell_c"]` kullanılmayan 3-hücre kalıntısı olarak duruyor.
  - **`ODA 01 awakening`** (`campaign_objectives.gd:61-63`): `deaths >= 1` şartı `awakening_corpse_plate` çözülüp çözülmediğine bakmıyor; oyuncu oyun sonunda `S.'nin Odası` için Uyanış'a döndüğünde HUD hâlâ `"Bedenin hâlâ yerde. Onu kapıyı açmak için kullan."` gösteriyor.
  - **`ODA 30 core`** (`scripts/world/core_crystal.gd:26-29`, `scripts/autoload/puzzle_manager.gd:420-424,600`): Odaya girildiği anda kaldırılmış `core_entry_echo` `mark_solved()` ile otomatik işaretleniyor → oyuncu hiçbir bulmaca çözmeden `"HATIRLANDI — Bir kilit daha açıldı."` afişi ve SFX tetiklenir. Ayrıca eski bir kayıtta doğrudan `core` yüklendiyse (`apply_initial_room` `room_changed` yaymaz) Günlük ipucu var olmayan Yankı Sunağı'nı anlatır.
  - **`ODA 19 experiment_quarantine`** (`scenes/rooms/experiment_quarantine.tscn`): `Platform0` (`x=960..1160, y=248`) doğrudan `floor_gaps (1040..1160)` çukurunun üstündedir (`[PLAY31] fell_in_pit_under_platform=true`). 40 px alçak tavan altında zemin seviyesinde yürüyen oyuncu çukuru geç fark edip düşebilir.
- **Düzeltme Tarifi:** `campaign_objectives.gd` (`awakening` çözüldü dalı, `experiment_intake` tek kefe, `experiment_cells` tek kapı) güncellensin; `ROOM_PUZZLES["core"]` içinden `core_entry_echo` çıkarılıp `core_crystal.gd:26-29` sessiz göç/kaldırma yapılsın; `experiment_quarantine` `Platform0` altındaki gizli çukur kapatılsın veya platform sola/yukarı ayrıştırılsın.

---

### `D1a-11` — Aktif Kodda Emekli 16 Odaya Kalan Ölü Referanslar & İptal Edilmiş `experiment_cells` Gölgeleri
- **Önem:** `P2` | **Kategori:** `HAYALET-ODA` / `DEBUG`
- **Konum & Kanıt:**
  - `scripts/autoload/game_state.gd:532`: Zaman çizelgesi `1921` maddesi hâlâ emekli `_visited("library_reading_cell")` koşulunu taşır.
  - `scripts/autoload/room_manager.gd:725-741` vs `scenes/rooms/experiment_cells.tscn:45`: `RoomManager._setup_m3_mechanics` `experiment_cells` için `WalkingShade (x=422)` ve `ShieldedShade (x=788)` tanımlar, fakat `.tscn` dosyasında `metadata/m3_mechanics_ready = true` sabit olduğundan ikisi de asla doğmaz (`[D1a] experiment_cells has_meta(m3_mechanics_ready)=true shades_spawned=[]`).
  - `scripts/camera/follow_camera.gd:20` (`library_upper_stacks`), `scripts/world/room_atmosphere.gd:28,35-36,41-62,77,297` (12 emekli oda girdisi) ve `scripts/story/campaign_objectives.gd:50` (`CRYPT_DIGITS_DONE`) aktif dosyalarda kullanılmayan emekli oda artıklarıdır. (Not: `RETIRED_ROOM_FALLBACK`, `save_manager.gd` göç tabloları ve `soul_manager.gd:30-31` eski kayıt ID uyumluluğu bilinçli koruma olarak doğru çalışmaktadır.)
- **Düzeltme Tarifi:** Kayıt göçü dışındaki aktif dosyalardan emekli oda anahtarları ve `room_manager.gd:726,738` ölü gölge girdileri temizlensin.

---

## 3. İlk 10 Dakika Onboarding Değerlendirmesi (`ODA 01` → `ODA 04`)

| Adım | Oda | Değerlendirme |
|---|---|---|
| 1 | `ODA 01 awakening` | Açılış diyaloğu kısa, temiz ve atmosferik. Cep saati (`PocketWatchInspect`) ve `AwakeningThorn` → `CorpsePlate` → `DoorGate` öğretisi tek çizgide çalışıyor. **Eksik:** `D1a-04` nedeniyle plakaya canlı basınca çıkması gereken yön ipucu çalışmıyor; ayrıca dekoratif `ForbiddenCrystal` (`01_awakening.png`) etkileşilebilir gibi dikkat çekiyor. |
| 2 | `ODA 02 awakening_balcony` | Çok net (`02_awakening_balcony.png`). Dürbün (`Telescope`) doğrudan "bedenim köprü olursa" ipucunu veriyor, `BridgeThorn` uçurumun başında parlak ve belirgin. `BridgePlank` (`80 px`) zıplamayı rahatlatıyor (iki 70 px aralık, oyuncu max zıplaması ~144 px). **Risk:** Çukura düşülürse `D1a-05` fizik hatası. |
| 3 | `ODA 03 awakening_passage` | `RiftEchoStone` → `3-1-4` → `Ring3, Ring1, Ring4` sıralı bulmacası temiz çözülüyor; `LessonMass` → `LessonStepHigh` (`dy=64 > max jump 59.2 px`) atlanamıyor (`skip_stepthorn_jump_to_high=false`), ceset basamağı dersi sağlam. **Sürtünme:** `Ring1` (`03_awakening_passage.png`) dekoratif şamdan/molozla çakışıyor (`D1a-09`). |
| 4 | `ODA 04 awakening_vigil` | `SDiary1` + Shilda'nın 3 sorulu tanışma sahnesi + doğru iz gölgesi (`vigil_shade_true`) akıcı; `awakening_vigil_trace` ve `awakening_vigil` kapıyı sorunsuz açıyor. `SDiary1` okununca `awakening`'deki gizli `S.'nin Odası` kapısı görünür oluyor (Gölge Atılması kilidiyle erken merak oluşturuyor). |

---

## 4. 31 Aktif Oda Özet Akış & Bulmaca Tablosu

| Oda | Durum | Kapı / Spawn | Bulmaca & İpucu | Karmaşıklık / Sürtünme |
|---|---|---|---|---|
| `ODA 01` `awakening` | **Uyarı (P1)** | `ExitPassage`→`awakening_balcony`, `Side_awakening_s_room` (gizli/dash) · Spawnlar OK | `AwakeningThorn` → `CorpsePlate` → `DoorGate` çözüldü. `D1a-04`: canlı plaka ipucu ölü kod. | `D1a-10`: `deaths>=1` sonrası geri dönüşte HUD hedefi bayat kalıyor; `ForbiddenCrystal` dekoru dikkat dağıtıcı. |
| `ODA 02` `awakening_balcony` | **Uyarı (P1)** | `awakening` ↔ `awakening_passage` · Spawnlar OK | `BridgeThorn` → `BridgePlank` → `CrossedZone` çözüldü; Dürbün ipucu tutarlı. | `D1a-03`: haritada sahte `◇` nook işareti; `D1a-05`: çukur ölümünde fizik flushing hatası. |
| `ODA 03` `awakening_passage` | **Uyarı (P2)** | `awakening_balcony` ↔ `awakening_vigil` (`req: awakening_passage_rings`) · OK | `RiftEchoStone` (`314`) → `Ring3,1,4` çözüldü; `StepThorn` basamak dersi sağlam (`dy=64`). | `D1a-09`: `Ring1` (`x=520`) şamdan ve moloz dekoruyla üst üste (`03_awakening_passage.png`). |
| `ODA 04` `awakening_vigil` | **Temiz** | `awakening_passage` ↔ `decay_vines` (`req: awakening_vigil`) · OK | Keeper 3 soru + `vigil_shade_true` → `awakening_vigil_trace` + `awakening_vigil` çözüldü; `SDiary1` OK. | Sade ve anlaşılır (`04_awakening_vigil.png`). |
| `ODA 01A` `awakening_s_room` | **Temiz** | `awakening` (çift yönlü, `ability_shadow_dash` sonrası) · OK | `WallNooks1` + `SDiaryShelf` → `awakening_s_room` çözüldü. | Temiz yerleşim (`05_awakening_s_room.png`); hızlı seyahatle sürtünmesiz erişim. |
| `ODA 05` `decay_vines` | **Uyarı (P2)** | `awakening_vigil` ↔ `decay_weight` · OK | `FlowerSource` + `FloorHazard` ölümü (`corpse x=622`) → `ShortcutBlock` yandı (`decay_vines` çözüldü); `SDiary2` OK. | `D1a-08`: `VineGate` kılıç ipucu ölü kod (`layer=1`), `FloorHazard` moloz altında (`06_decay_vines.png`). |
| `ODA 06` `decay_weight` | **Uyarı (P1)** | `decay_vines` ↔ `decay_greenhouse` · OK | `WeightStone`→`PressurePlate` + `BloodThorn`→`CorpsePlate` → `PathGate` açıldı (taş ölümde yerini koruyor). | `D1a-06`: taş itilince ipucu 2. plakaya geçmiyor + `LEGACY_ROOM_DONE` hatası; `D1a-09`: `ResetLever` spritesız. |
| `ODA 07` `decay_greenhouse` | **Temiz** | `decay_weight` ↔ `decay_shilda_wall` (`req: decay_greenhouse`) · OK | `GlassNote` + `PotShade` → `ThornB` (`x=644`) → `decay_greenhouse_pot` + `decay_greenhouse` + `ExitGate` çözüldü. | Görsel yönlendirme çok net (`08_decay_greenhouse.png`). |
| `ODA 08` `decay_shilda_wall` | **Temiz** | `decay_greenhouse` ↔ `decay_garden` (`req: decay_shilda_wall_broken`) · OK | `WallThorn`→`CurseCloud` + Shilda hücumu x2 → `CrackedWall` yıkıldı (`decay_shilda_wall_broken`). İsim sızıntısı yok (`DialogueManager` `"???"` maskeler). | 3 ölümde 1 vuruşa düşen merhamet mekaniği sağlıklı (`09_decay_shilda_wall.png`). |
| `ODA 09` `decay_garden` | **Uyarı (P2)** | `decay_shilda_wall` ↔ `library_hall` · OK | `FlowerInspect` + `ShildaGarden` → isim sahnesi + `decay_garden_trust` + `decay_archive_key` → `ArchiveDoor` açıldı. | `D1a-10`: `GardenBench` taş bank yerine çerçeveli fotoğraf görseli kullanıyor (`10_decay_garden.png`). |
| `ODA 10` `library_hall` | **Uyarı (P1)** | `decay_garden` ↔ `library_witness` (`req: library_catalog`) · OK | `HallBeat` (Arşivci: Saat→Çiçek→Mühür) → `HallShrine` → `library_hall_shelves` + `library_catalog` çözüldü. | `D1a-03`: haritada sahte `◇`; `D1a-09`: `crawler` düşmanı Arşivci'nin 90 px dibinde doğuyor (`11_library_hall.png`). |
| `ODA 11` `library_witness` | **Uyarı (P2)** | `library_hall` ↔ `library_clockroom` (`req: library_witnesses`) · OK | 3 tanık (`Clock=2, Flower=5, Seal=1`) → `WitnessSeal` (`story_code="251"`) tutarlı ve çözülebilir. | `D1a-09`: Shilda (`x=540`) `SealEcho` (`x=580`) mührünü kısmen örtüyor (`12_library_witness.png`). |
| `ODA 12` `library_clockroom` | **Temiz** | `library_witness` ↔ `library_page` (`req: library_clockroom`) · OK | `Clock1927` (`3`, cep saati `03:14→6`) + `Clock1995` (`9`) → `ClockDials` (`3-9-6`) → `library_clock_dials` + `library_clockroom` çözüldü. | Kadran etiketleri (`1927`, `1995`, `03:14`) ve `✓` geri bildirimi çok net (`13_library_clockroom.png`). |
| `ODA 13` `library_page` | **Temiz** | `library_clockroom` ↔ `library_forbidden_wing` (`req: library_page_order`) · OK | `PageBeat` → `PageOrderPuzzle` (`experiment_started`→`door_closed`→`seal_engaged`) → `library_page_order` çözüldü; `SDiary3` OK. | Panel talimatı açık, 2 tıkla çözülebiliyor (`14_library_page.png`). |
| `ODA 14` `library_forbidden_wing` | **Uyarı (P1)** | `library_page` ↔ `experiment_cells` (`req: soul_seal_forbidden_2` + `seal_shard_1`) · OK | `SoulSlash` al → `ProtocolSeal` kes → `Shard1` al → `ProtocolSeal2` kes → kapı açıldı. | `D1a-03`: haritada sahte `◇`; `D1a-09`: `Shard1`/`SoulSlash` dekorla hafif çakışık (`15_library_forbidden_wing.png`). |
| `ODA 15` `experiment_cells` | **Uyarı (P1)** | `library_forbidden_wing` ↔ `experiment_intake` (`req: experiment_cells_seen`) · OK | `CellThorn` → `CellPlate` (`experiment_cell_a`) → `CellGate` açıldı → `Subject14Record` (`A=4, B=1`, `experiment_cells_seen`) çözüldü. | `D1a-03`: sahte `◇`; `D1a-09`: `CellPlate` zemin/diken altında görünmez (`16_experiment_cells.png`); `D1a-10/11`: çoğul HUD + ölü gölge tanımı. |
| `ODA 16` `experiment_intake` | **Uyarı (P2)** | `experiment_cells` ↔ `experiment_circuit` (`req: experiment_intake`) · OK | `Admission` (`8` ipucu doğrulandı) + `Coat` + `ScaleStone`→`StonePlate` → `ScaleGate` + `experiment_intake` çözüldü; `SDiary4` OK. | `D1a-10`: HUD `"iki kefe"` diyor (sahnede 1 plaka var); `Coat` fotoğraf sprite'ı kullanıyor (`17_experiment_intake.png`). |
| `ODA 17` `experiment_circuit` | **Temiz** | `experiment_intake` ↔ `experiment_authority` (`req: experiment_circuit`) · OK | `CircuitBeat` (`echo_altar`, 8 sn kayıt; mesafe 480 px ≈ 2.74 sn) + plaka (`270`) + kol (`750`) canlı çözüldü. | Görsel hiyerarşi ve etiket (`Yankı Sunağı · E: kaydet`) çok temiz (`18_experiment_circuit.png`). |
| `ODA 18` `experiment_authority` | **Temiz** | `experiment_circuit` ↔ `experiment_quarantine` (`req: experiment_authority`) · OK | `AuthBeat` (`ev_authority_desk` + `4-1-8` özeti) → `AuthoritySeal` (`story_code="418"`) kilitli→açık doğrulandı. | `AuthBeat` 4-1-8 özetini yerel verdiği için geriye yürüme yok; masa görseli yok, defter yerde (`19_experiment_authority.png`). |
| `ODA 19` `experiment_quarantine` | **Uyarı (P1)** | `experiment_authority` ↔ `mirrors_reverse` (`req: experiment_quarantine_done`) · OK | `Cloud` cesetle aşılır → `Platform0` (`y=248, dy=40`) → `Cassette` (`experiment_quarantine_done`) çözüldü. | `D1a-05`: `Pit1040` düşüşünde 8 fizik hatası; `D1a-10`: `Platform0` altında gizli `1040..1160` çukuru. |
| `ODA 20` `mirrors_reverse` | **Temiz** | `experiment_quarantine` ↔ `mirrors_gallery` (`req: mirrors_reverse`) · OK | `InvertZone` (`invert_x=true`), `HazardA/B` (50 px genişlik, rahat zıplanır) + `CrossedMarker` → `mirrors_reverse_crossed` + `mirrors_reverse` çözüldü. | Zemin şeritleri görünür ve okunaklı (`21_mirrors_reverse.png`). |
| `ODA 21` `mirrors_gallery` | **Uyarı (P1)** | `mirrors_reverse` ↔ `mirrors_unbroken` (`req: mirrors_gallery`) · OK | `GallerySeal` (`plate_2`) + `GalleryStone`→`Plate3` (`plate_3`) → `PathGate` + `mirrors_gallery` çözüldü; `SDiary5` OK. | `D1a-01`: Günlük ipucu silinmiş `plate_1`'e (sola!) yönlendiriyor; `D1a-09`: havada asılı `Rubble` (`22_mirrors_gallery.png`). |
| `ODA 22` `mirrors_unbroken` | **Temiz** | `mirrors_gallery` ↔ `mirrors_labyrinth` (`req: mirrors_unbroken`) · OK | `EchoAltar` (`260`) → `EchoPlate` (`430`) (`mirrors_unbroken_mimic`) → `UnbrokenBeat` (`750`) → `mirrors_unbroken` çözüldü. | Yansıma rehber çizgisi ve Shilda yerleşimi net (`23_mirrors_unbroken.png`). |
| `ODA 23` `mirrors_labyrinth` | **Uyarı (P1)** | `mirrors_unbroken` ↔ `mirrors_shrine` (`req: mirrors_labyrinth_crossed`) · OK | Tavan aynası mavi/kırmızı ayrımı net; `BridgeThorn` köprüsü → `Crossed` çözüldü. | `D1a-07`: `BridgeThorn` (`x=940`) son görünmez basamağın (`900`) 40 px dışında havada; `D1a-05`: çukur fizik hatası. |
| `ODA 24` `mirrors_shrine` | **Uyarı (P1)** | `mirrors_labyrinth` ↔ `mirrors_1927` (`req: mirrors_shrine_trial` + `seal_shard_2`) · OK | `ShadowDash` al → `Barrier1/2/3` + 80 px boşluk aş → `Trial` + `Shard2` → kapı açıldı. | Görsel çok net (`25_mirrors_shrine.png`); `D1a-05`: `Pit780` çukur ölümünde fizik hatası. |
| `ODA 25` `mirrors_1927` | **Temiz** | `mirrors_shrine` ↔ `core_threshold` (`req: mirrors_1927`) · OK | `NightShade` takibi (`mirrors_1927_walk`, takılma korumalı) → `NightEcho` → `mirrors_1927` çözüldü. | Atmosferik ve sürtünmesiz (`26_mirrors_1927.png`). |
| `ODA 26` `core_threshold` | **Temiz** | `mirrors_1927` ↔ `core_seal_chamber` (`req: core_threshold`) · OK | `ThreshBeat` + `CloudThornA` → `Cloud` → `Crossed` → `core_threshold_crossed` + `core_threshold` çözüldü. | Görsel kompozisyon ve okunabilirlik mükemmel (`27_core_threshold.png`). |
| `ODA 27` `core_seal_chamber` | **Temiz** | `core_threshold` ↔ `core_memory_vault` (`req: core_seal`) · OK | `Bond1,2,3` Ruh Kesimi → `SealBeat` → `core_seal` çözüldü. | 3 bağ net ve eşit aralıklı (`28_core_seal_chamber.png`). |
| `ODA 28` `core_memory_vault` | **Temiz** | `core_seal_chamber` ↔ `core_bloom_garden` (`req: core_vault_order`) · OK | `VaultShrine`: `Year1927` (`1927`) → `Year1995` (`1995`) → `YearSon` (`Son kayıt`) çözüldü. | Etiketler açık, renk ayrımı güçlü (`29_core_memory_vault.png`). |
| `ODA 29` `core_bloom_garden` | **Temiz** | `core_memory_vault` ↔ `core` (`req: core_bloom_order`) · OK | `BloomVeil` Gölge Atılması (`core_bloom_weight`) → `Reconcile` seçimi → `core_bloom_order` çözüldü. | `BloomVeil` görseli ince ama görünür; bahçe atmosferi güçlü (`30_core_bloom_garden.png`). |
| `ODA 30` `core` | **Uyarı (P2)** | `core_bloom_garden` (dönüş) · OK | `CoreCrystal` → `CoreDefense` (4 gölge, 3 kristal canı) → `EndingManager.Ending.PART_ONE` zinciri doğrulandı. | `D1a-10`: odaya girer girmez kaldırılmış `core_entry_echo` otomatik çözülüp afiş/SFX tetikliyor (`31_core.png`). |
