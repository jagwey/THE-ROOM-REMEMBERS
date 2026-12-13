# FA-2: Mekanik ve Kod Mantığı Hata Denetimi (`v1.20.9`)

**Tarih:** 2026-12-13\
**Kapsam:** `scripts/player/`, `scripts/keeper/`, `scripts/autoload/`, `scripts/world/`, `scripts/story/`, `scripts/camera/`, ilgili UI köprüleri (`hud_controller.gd`, `session_menu.gd`, `curse_vfx.gd`, `possession_overlay.gd`).\
**Yöntem:** Tüm mekanik betiklerinin satır satır statik incelemesi + izole geçici kopyada Godot 4.7.1 headless çalışma zamanı doğrulaması (`TORIMON_TEST=1`).

---

## Kısa Özet

Kullanıcının bildirdiği *"acayip mantık hataları, saçma şeyler, ufak tefek hatalar"* hissinin arkasında tek tek dağınık bug'lardan çok **3 kök mimari kusur** yatıyor:

1. **Kayıt yükleme yaşam döngüsü tersine çalışıyor (En ağır kök neden):** `main.tscn` içindeki 47 odanın tamamı `_ready()` metodunu `main.gd:129` `SaveManager.load_game(false)` çağırmadan **önce** çalıştırıyor. Tüm kod tabanında yalnızca 3 betik (`hud_controller.gd`, `echo_trial.gd`, `gate_blocker.gd`) `SaveManager.game_loaded` sinyalini dinliyor. Sonuç: "Devam Et" ile oyuna dönen oyuncuda **2 adet ana-yol P0 ilerleme kilidi** (`ShelfBridge` kaybı, `VigilShades` donması) ve **12+ odada görsel/durum bozulması** oluşuyor; `CrackedWall` 3-ölüm merhamet mekaniği ise tamamen ölü kod hâline geliyor.
2. **Durum ve kilit kaynakları parçalı:** `SaveManager._deserialize_world()` bellek içi kirli `GameState` üstüne birleştirme yapıyor; `RoomTransition.reset_transition_lock()` ele geçirilme ara sahnesinin kilidini bozuyor; `EchoAltar`, `KeeperController`, `PageOrderPuzzle` ve `CoreDefense` `await`/timer sonlarında iptal ve oda değişimi kontrolünü unutuyor.
3. **Kendi kendini baltalayan oyun mekanikleri:** Shilda'nın her ölümde cesede çiçek koyması (`mourn_corpse`) `FlowerSource` bulmaca mekaniğini tümden baypas ediyor; `MemorySealPoint` lanet `0` iken kayıt almayı reddederek barışçıl oyuncuyu 10–25 oda geri atıyor; `FollowCamera` oyuncu dururken +131 px ileri kayıyor; yerde Dash sırasında zıplama girdisi sessizce yutuluyor.

### Bulgu Dağılımı

| Seviye | Adet | Kapsam |
|---|---:|---|
| **P0** (Çökme / İlerleme Kilidi / Veri Bozulması) | **3** | FA2-001 – FA2-003 |
| **P1** (Oynanışı Bozan) | **15** | FA2-004 – FA2-018 |
| **P2** (Küçük / Ölü Kod / Önceki Denetimden Kalan) | **10** | FA2-019 – FA2-028 |
| **Toplam** | **28** | 13 bulgu headless Godot'ta birebir yeniden üretildi |

### Önceki Denetimlerin (`AN2`, `V2`, `06_BUG_REGISTER`) Doğrulama Durumu

- **Gerçekten düzeltilmiş (raporda tekrar edilmedi):** `AN2-001` (çan odası yankı kilidi), `AN2-003` (`PageOrderPuzzle` geri tuşu), `AN2-004` (`DrainThorn`), `AN2-005` (`SoulManager` resume), `AN2-006` (Dash `invert_x`), `AN2-010` (`VineGate` drop yakma), `AN2-018` (`EchoTrial` timer duraklatma), `V2-001` (`EchoSwitch` plaka konumu).
- **"Düzeltildi" denip hâlâ bozuk / eksik kalanlar:**
  - `AN2-008` → `RoomTransition.reset_transition_lock()` hâlâ koşulsuz `UiGate.set_cutscene(false)` çağırıp `CurseManager.possessing` ara sahnesini açıyor (**FA2-010**).
  - `AN2-012` → `EchoTrial` yanlış adımda `_ability_done = false` yapıyor ama hayalet `SoulSeal`'i geri görünür kılmıyor (**FA2-011**).
  - `AN2-015` → `session_menu.gd:104, 196` yardım metninde hâlâ *"Sağda Zıpla, Dokun, Kılıç"* yazıyor (**FA2-027**).
- **Hiç dokunulmadan açık kalanlar:** `AN2-007` (**FA2-019**), `AN2-011` (**FA2-020**), `AN2-013/020/021/022/024` (**FA2-027**).

---

## P0 — Kritik Bulgular (İlerleme Kilidi / Veri Bozulması)

### FA2-001 [P0] "Devam Et" sonrası `library_upper_stacks` içindeki `ShelfBridge` kalıcı olarak yok oluyor (Ana yol kilidi)
- **Kategori:** kayıt / bulmaca / durum
- **Konum:** `scripts/main.gd:129`, `scripts/world/sequence_shrine.gd:31-36`, `scripts/world/sequence_shrine.gd:50-52`, `scenes/rooms/library_upper_stacks.tscn:16-17, 47`
- **Sorun:** `main.tscn` içindeki tüm 47 oda düğümünün `_ready()` fonksiyonu, `main.gd:129`'daki `SaveManager.load_game(false)` çağrısından **önce** çalışır. `SequenceShrine` yalnızca `_ready()` içinde `PuzzleManager.is_solved(puzzle_id)` doğruysa `_spawn_bridge()` çağırır ve `SaveManager.game_loaded` sinyalini dinlemez. "Devam Et" ile oyun açıldığında `_ready()` anında `library_shelf_order` henüz `false` olduğu için `ShelfBridge` (`Vector3(560, 168, 280)`) hiç oluşmaz. Yükleme bitince `library_shelf_order` `true` olur; oyuncu kitaplara tekrar dokunsa bile `press()` başındaki `if PuzzleManager.is_solved(puzzle_id): _repeat_clue(); return` erken dönüşü yüzünden köprü bir daha asla yaratılmaz.
- **Oyuncuya etkisi:** Kütüphane Üst Raflar bulmacasını çözüp Yasak Kanat'a (`Door_library_forbidden_wing`, `x=1200, y=128`) geçmeden oyunu kapatan veya ele geçirilip bu odaya dönen oyuncunun 250 px'lik (`x=570` → `x=820`) uçurumu aşması imkânsız hâle gelir; kayıt dosyası kalıcı olarak kilitlenir (Noroi'nin yatay zıplama+dash erişimi bu boşluğu köprüsüz geçmeye yetmez ve bulmaca tekrar çözülemez).
- **Kanıt:**
  ```gdscript
  # scripts/world/sequence_shrine.gd:31-36
  if PuzzleManager.is_solved(puzzle_id):
      if bridge.z > 0.0:
          _spawn_bridge()
      return
  ```
  ```gdscript
  # scripts/world/sequence_shrine.gd:50-52
  if PuzzleManager.is_solved(puzzle_id):
      _repeat_clue()
      return
  ```
  **Headless doğrulama çıktısı (`v1.20.9`):**
  ```text
  T1_SHELF_BRIDGE solved=true bridge_exists=false
  ```
  **Repro:** 1) `library_upper_stacks` odasında kitap dizisini çöz (`library_shelf_order = true`, köprü oluşur). 2) Yasak Kanat'a geçmeden kaydet ve uygulamayı kapat. 3) "Devam Et" ile aç. 4) Köprü yok; kitaplara basınca sadece ipucu tekrarlanır, köprü oluşmaz.
- **Önerilen düzeltme:** **Mimari yeniden yazım (FA2-001 + FA2-002 + FA2-004 tek merkezde).** Kısa vadeli yama `SaveManager.game_loaded` bağlantısı eklemek olsa da 15+ dünya betiği aynı hastalıktan mustarip. `RoomManager` oda girişinde veya `SaveManager.load_game()` sonrasında tüm oda nesnelerinde standart bir `sync_from_state()` (veya `RoomManager.rehydrate_all_rooms()`) yaşam döngüsü kancası çağırmalı; ya da `SaveManager.load_game()` `main.tscn` içindeki odalar sahneye eklenmeden önce (`main.gd` veya `boot` aşamasında) çalıştırılmalıdır.

---

### FA2-002 [P0] "Devam Et" sonrası `awakening_vigil` odasında `VigilShades` kalıcı olarak donuyor (Oda 04 ana yol kilidi)
- **Kategori:** kayıt / bulmaca / durum
- **Konum:** `scripts/world/vigil_shades.gd:13-22`, `scripts/keeper/keeper_controller.gd:680`, `scripts/main.gd:129`
- **Sorun:** `awakening_vigil` odasında Shilda ile konuşma bittiğinde `player_progress_knowledge["vigil_talk_done"] = true` yapılır ve gölgeler (`VigilShades.start_all()`) yürümeye başlar. Ancak oyuncu konuşmadan sonra gölge izini tamamlamadan (`awakening_vigil_trace = false`) oyundan çıkıp (veya Android arka plan otomatik kaydı sonrası) "Devam Et" derse:
  1. `vigil_shades.gd:_ready()` `SaveManager.load_game()`'den önce çalıştığı için `vigil_talk_done` değerini `false` okur ve `start_all()` çağırmaz.
  2. `load_game()` bittikten sonra `vigil_talk_done` artık `true` olduğu için `keeper_controller.gd:680` (`if not bool(GameState.player_progress_knowledge.get("vigil_talk_done", false)):`) Shilda buluşmasını ve `start_all()` çağrısını bir daha çalıştırmaz.
  3. `VigilShades` `SaveManager.game_loaded` veya `RoomManager.room_changed` dinlemez.
- **Oyuncuya etkisi:** Oda 04 (`awakening_vigil`) sağ çıkış kapısı (`decay_vines`) `awakening_vigil` bulmacasına, o da `awakening_vigil_trace` tamamlamasına bağlıdır. Gölgeler asla başlamadığı için oyuncu 4. odada **kalıcı olarak kilitlenir**.
- **Kanıt:**
  ```gdscript
  # scripts/world/vigil_shades.gd:13-22
  func _ready() -> void:
      ...
      if bool(GameState.player_progress_knowledge.get("vigil_talk_done", false)) \
              and not PuzzleManager.is_solved(&"awakening_vigil_trace"):
          start_all()
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T2_VIGIL_SHADES talk_done=true trace_solved=false any_running=false
  ```
  **Repro:** 1) `awakening_vigil` odasına gir, Shilda konuşmasını bitir (`vigil_talk_done = true`). 2) Gölge izini tamamlamadan oyunu kapat (Android'de arka plana atıp kapatmak `save_resume` tetikler). 3) "Devam Et" seç. 4) Gölgeler görünmez/donuk, Shilda bir daha konuşmaz, sağ kapı açılmaz.
- **Önerilen düzeltme:** FA2-001 ile birlikte `sync_from_state()` / `RoomManager.room_changed` üzerine taşınmalı; oda aktifleştiğinde `vigil_talk_done and not is_solved(&"awakening_vigil_trace")` ise `start_all()` idempotent biçimde başlatılmalı.

---

### FA2-003 [P0] `SaveManager._deserialize_world()` kirli RAM durumu üzerine yazıyor + "Ana Menüye Dön (kaydetmeden)" durumu sıfırlamıyor (Kayıt bozulması)
- **Kategori:** kayıt
- **Konum:** `scripts/autoload/save_manager.gd:514-534`, `scripts/ui/session_menu.gd:457-480`, `scripts/main.gd:127-135`
- **Sorun:**
  1. `_deserialize_progress()` temiz başlangıç olarak `_new_progress.duplicate(true)` kullanırken (`save_manager.gd:495`), hemen altındaki `_deserialize_world()` temiz şablon `_new_world` yerine **o an RAM'deki kirli `GameState.world_memory_state.duplicate(true)`** sözlüğünü taban alıyor (`:515`) ve yüklenen dosyanın `flags` / `puzzles` anahtarlarını sadece üzerine ekliyor (`:531-534`).
  2. `session_menu.gd:_main_menu_no_save()` "Ana Menüye Dön (kaydetmeden)" seçeneğinde `SaveManager.discard_resume()` çağırıp `reload_current_scene()` yapıyor ama `GameState` ve `PuzzleManager` bellek içi durumunu sıfırlamıyor.
  3. İkinci senaryo: Oyuncu henüz hiç mühür (committed) kaydı almamışken "Kaydetmeden Ana Menüye Dön" derse `discard_resume()` tek kayıt dosyasını siler; yeniden "Başla" dendiğinde `SaveManager.has_save()` false döner, `load_game()` hiç çalışmaz ve önceki terk edilen oturumun **tüm** `GameState` ve `PuzzleManager` durumu "yeni" oyuna sızar!
- **Oyuncuya etkisi:** Oyuncunun özellikle "kaydetmeden vazgeç" dediği ya da lanet ele geçirilmesiyle geri sarılan bulmacalar, dünya bayrakları, kırılan duvarlar, aynalar ve bölgeler RAM'de yaşamaya devam edip bir sonraki kayıtta kalıcı olarak diskteki save dosyasını bozar. Hiç mühür kaydı yoksa "yeni oyun" bir önceki oturumun yarım hâliyle başlar.
- **Kanıt:**
  ```gdscript
  # scripts/autoload/save_manager.gd:514-534
  func _deserialize_world(d: Dictionary) -> Dictionary:
      var base: Dictionary = GameState.world_memory_state.duplicate(true)  # HATA: _new_world olmalı!
      ...
      if d.has("flags") and d["flags"] is Dictionary:
          for k in d["flags"]:
              base["flags"][k] = d["flags"][k]   # Eski kirli anahtarlar SİLİNMİYOR!
      if d.has("puzzles") and d["puzzles"] is Dictionary:
          for k in d["puzzles"]:
              base["puzzles"][k] = d["puzzles"][k]
      return base
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T3_WORLD_LEAK dirty_flag_survived=true dirty_puzzle_survived=true
  ```
  **Repro:** 1) Mühür kaydı al. 2) Bir bulmaca çöz veya dünya bayrağı tetikle. 3) Duraklatma menüsünden "Ana Menüye Dön" (kaydetmeden) seç, ardından "Devam Et" de. 4) Kaydedilmemiş bulmaca ve dünya bayrağı hâlâ aktif; bir sonraki otomatik kayıtta diske yazılır.
- **Önerilen düzeltme:** **Küçük ama kritik yama:** `_deserialize_world()` içinde tabanı `var base: Dictionary = _new_world.duplicate(true)` yapın (`_deserialize_life` ve `_deserialize_progress` ile aynı). Ayrıca `GameState.reset_to_new_game()` fonksiyonu açıp `session_menu.return_to_title()` ve `SaveManager.new_game()` içinde tüm autoload durumlarını (`GameState`, `PuzzleManager`, `CurseManager`, `CorpseManager`, `SoulManager`, `EchoManager`, `DialogueManager`) sıfırlayın.

---

## P1 — Oynanışı Bozan Bulgular

### FA2-004 [P1] `_ready()`-önce-`load_game()` nedeniyle 12+ oda objesinde "Devam Et" görsel/durum desenkronizasyonu + `CrackedWall` merhamet mekaniğinin tamamen ölü olması
- **Kategori:** kayıt / bulmaca
- **Konum:** `scripts/world/soul_seal.gd:55-56`, `scripts/world/cracked_wall.gd:17-18, 39`, `scripts/world/vine_gate.gd:27`, `scripts/world/latch_gate.gd:13`, `scripts/world/dial_puzzle.gd:29-36`, `scripts/world/hidden_symbol.gd:32-34`, `scripts/world/page_pickup.gd:45`, `scripts/world/memory_shrine.gd:106-111`, `scripts/world/water_level.gd:36-38`, `scripts/world/code_seal_base.gd:31-32`, `scripts/world/ability_pickup.gd:37-38`, `scripts/world/greenhouse_pots.gd:27-28`, `scripts/world/night_walk.gd:16-17`, `scripts/world/unbroken_confrontation.gd:15-16`, `scripts/world/vine_interact.gd:12-13`, `scripts/world/experiment_core_conduit.gd:11-16`, `scripts/world/echo_altar.gd:127`
- **Sorun:** FA2-001 ile aynı yaşam döngüsü hatası yüzünden, yalnızca `_ready()`'de `PuzzleManager.is_solved()` veya `GameState` okuyan 16+ dünya betiği "Devam Et" sonrası eski (çözülmemiş) görsel/dahili durumda kalır:
  - `SoulSeal`, `VineGate`, `LatchGate`, `CrackedWall`: `RoomManager._set_room_physics()` çarpışma katmanlarını sıfırlarken görsellerini gizlemez — oyuncu görsel olarak kapalı mühürlerin/kapıların/duvarların **içinden yürüyüp geçer**.
  - `CrackedWall` merhamet mekaniği (`cracked_wall.gd:17-18`): `wall_chase_deaths >= 3` olduğunda `max_hits = 1` yapması gerekirken bu kontrol **sadece `_ready()`'de** (hem `load_game()` öncesi hem oyun içi ölüm artışından habersiz) çalışır. Dolayısıyla `encounter_zone.gd:66-67` ve `PuzzleManager.HINTS`'te vaat edilen "3 ölümden sonra duvar tek darbede kırılır" merhamet mekaniği **%100 ulaşılamaz ölü koddur**.
  - `HiddenSymbol` (`DateBrick`, `requires_puzzle = &"mirrors_1927_walk"`): Gece yürüyüşü tamamlanıp kayıt alındıktan sonra "Devam Et" yapıldığında `hidden_symbol.gd:32-34` `_ready()`'de `visible = false` yapar; `puzzle_solved` bir daha yayınlanmadığı için 1927 şifre ipucu **kalıcı olarak görünmez** kalır.
  - `DialPuzzle`: `_solved` `false` ve kadranlar `[12, 12, 12]` olarak kalır.
  - `PagePickup` (`decay_cistern`), `AbilityPickup`, `MemoryShrine`, `WaterLevel`, `CodeSealBase`, `GreenhousePots`, `NightWalk`, `UnbrokenConfrontation`, `VineInteract`, `ExperimentCoreConduit`: Hepsi `_ready()`'de bayrak/bulmaca okuyup `game_loaded` dinlemez (ör. alınmış sayfa yerde görünmeye devam eder, su seviyesi eski konumda çizilir).
- **Oyuncuya etkisi:** Oyunu kapatıp açan her oyuncu kapalı görünen duvarların içinden geçer, alınmış sayfaları yerde görür, 1927 ipucunu kaybeder ve `decay_shilda_wall`'da 3 kez ölmesine rağmen duvar hâlâ 2 darbe ister.
- **Kanıt (Headless doğrulama çıktısı):**
  ```text
  T10_SOUL_SEAL solved=true vis_still_visible=true
  T10_CRACKED_WALL broken=true spr_still_visible=true max_hits_with_3deaths=2
  T10_VINE_GATE solved=true still_visible=true
  T10_DIAL_PUZZLE solved_pm=true dial_solved_var=false vals=[12, 12, 12]
  T10_PAGE_PICKUP flag_taken=true still_visible=true
  T14_HIDDEN_SYMBOLS_WITH_REQ=["DateBrick(mirrors_1927_walk)"]
  ```
- **Önerilen düzeltme:** **Mimari yeniden yazım.** `SaveManager.load_game()` oda sahneleri ağaca eklenmeden önce çalışmalı VE/VEYA her dünya objesi `sync_from_state()` metodunu uygulayıp `SaveManager.game_loaded` (ve `CrackedWall` için `DeathManager.player_died` / `room_changed`) ile senkronize olmalıdır.

---

### FA2-005 [P1] Shilda'nın `mourn_corpse()` çağrısı istisnasız HER cesedi çiçekli `lantern_corpse` yapıyor (`FlowerSource` mekaniğini tamamen baypas ediyor)
- **Kategori:** bulmaca / tasarım / ölüm-lanet
- **Konum:** `scripts/keeper/keeper_controller.gd:503-504`, `scripts/autoload/corpse_manager.gd:176-183`, `scripts/world/corpse.gd:76`
- **Sorun:** Oyun tasarımında `FlowerSource` (`decay_vines`, `decay_catacombs`, `decay_garden`) oyuncunun çiçek alıp elinde tutarken ölmesiyle ışıklı/çiçekli ceset (`lantern_corpse`) oluşturması için kurulmuş. Ancak Shilda'nın her ölümde çalışan yas rutini `keeper_controller.gd:503-504` istisnasız her ceset için `CorpseManager.mark_flower_on_corpse(corpse_id)` çağırıyor. Bu fonksiyon `c["has_flower"] = true` yazar (`corpse_manager.gd:180`); `corpse.gd:76` ise `has_flower` doğru olan her cesede `PointLight2D` ekleyip onu `"lantern_corpse"` grubuna alır!
- **Oyuncuya etkisi:**
  - `decay_catacombs` ve `decay_garden`'da `FlowerSource`'a hiç dokunmadan rastgele ölmek bile `HiddenSymbol`'leri aydınlatır.
  - `decay_vines`'da çiçek almadan ölen oyuncunun cesedi de Shilda yas tuttuğu anda `has_flower = true` kazanır; cesedi alıp bırakınca veya oda yeniden yüklenince sarmaşık kapıyı yakabilir.
  - Tüm çiçek toplama bulmacası anlamsızlaşır; oyuncu "neden hiç çiçek almadığım hâlde cesedim parlıyor / gizli yazılar çıkıyor?" diye şaşırır.
- **Kanıt:**
  ```gdscript
  # scripts/keeper/keeper_controller.gd:503-504
  if corpse_id != "":
      CorpseManager.mark_flower_on_corpse(corpse_id)
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T4_AUTO_FLOWER flower_in_hand_was=false corpse_has_flower=true lantern_corpse_group_count=1
  ```
- **Önerilen düzeltme:** **Mekanik ayrıştırması / kısmi yeniden yazım.** Shilda'nın kozmetik yas çiçeği (`mourn_flower: bool`) ile `FlowerSource`'tan elde edilen bulmaca fener çiçeği (`has_lantern_flower: bool`) veri modelinde ve görselde kesin olarak ayrılmalıdır. Sadece `FlowerSource` kaynaklı cesetler `"lantern_corpse"` grubuna girmeli, `PointLight2D` yaymalı ve `VineGate` yakabilmelidir.

---

### FA2-006 [P1] Yerde Dash yaparken basılan Zıplama girdisi tüketilip yok ediliyor
- **Kategori:** fizik / girdi
- **Konum:** `scripts/player/player_controller.gd:260-267`
- **Sorun:** `_physics_process` içindeki zıplama tetikleyicisi `_state != &"attack"` kontrolü yapıyor ancak `_state != &"dash"` kontrolünü unutuyor. Yerde Dash sırasında `_coyote` hâlâ `> 0` olduğundan oyuncu zıplamaya bastığında `_do_jump()` çalışıp `_jump_buffer` ve `_coyote`'yi sıfırlıyor, `velocity.y = -322.0` ayarlıyor ve zıplama sesini çalıyor — hemen 3 satır aşağıda (`:267`) `&"dash"` durumu `velocity.y = 0.0` ile bu zıplamayı ezip yere yapıştırıyor!
- **Oyuncuya etkisi:** Akıcı platform geçişlerinde ("dash → hemen zıpla") zıplama sesi duyulur, animasyon titrer ama Noroi yerden hiç kalkmaz ve tamponlanmış zıplama girdisi tamamen çöpe gider. Oyuncu "zıplama tuşu bazen basmıyor" diye şikâyet eder.
- **Kanıt:**
  ```gdscript
  # scripts/player/player_controller.gd:260-267
  if _jump_buffer > 0.0 and _coyote > 0.0 and _state != &"attack":
      _do_jump()
  ...
  if _state == &"dash":
      velocity.x = _dash_dir * DASH_SPEED
      velocity.y = 0.0  # _do_jump() çıktısını hemen ezer!
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T5_DASH_JUMP_EAT state=dash coyote_before=0.1 jump_buf_after=0.0 coyote_after=0.0 vel_y_after=0.0 air_phase=ground
  ```
- **Önerilen düzeltme:** **Küçük yama (kararlı tasarım tercihiyle).** Ya `:260` koşuluna `and _state != &"dash"` ekleyip `_jump_buffer`'ın Dash bitişinde çalışmasını sağlayın, ya da (daha iyi oyun hissi için) yerde Dash sırasında zıplamaya basıldığında Dash'i iptal edip (`_exit_shadow_dash()`, `_state = &"move"`) zıplamaya izin verin (dash-jump).

---

### FA2-007 [P1] `respawn_at()` ve `RoomManager.enter_room()` `_safe_floor_pos`'u sıfırlamıyor — ceset/ruh oda dışına doğabiliyor
- **Kategori:** fizik / ölüm-lanet
- **Konum:** `scripts/player/player_controller.gd:896-931`, `scripts/autoload/room_manager.gd:459-464, 550-555`
- **Sorun:** `get_last_safe_floor_pos()` metodu `_safe_floor_pos` değişkenine öncelik veriyor (`:904`). Ancak:
  1. `player.respawn_at(pos)` yalnız `_last_safe_floor_pos = pos` yapıyor, `_safe_floor_pos`'u güncellemiyor!
  2. `RoomManager.enter_room()` ve `apply_initial_room()` oyuncuyu yeni odanın spawn noktasına taşırken `player.note_safe_floor(spawn_pos)` çağırmıyor!
  Dolayısıyla oyuncu geniş bir odanın sağından (ör. `awakening_passage`, `x=1400`) daha dar bir odaya (ör. `awakening_seal`, genişlik `960`) geçip yere sağlam basmadan ölürse veya respawn sonrası ölürse `DeathManager` cesedi ve ruhu `(1400, 288)` koordinatına — yani odanın 440 px dışına — yerleştirir.
- **Oyuncuya etkisi:** Bazı erken/hızlı ölümlerde ceset veya geri alınması gereken ruh, duvarın/odanın tamamen dışında erişilemez bir noktada doğar.
- **Kanıt:**
  ```gdscript
  # scripts/player/player_controller.gd:896-905
  func respawn_at(pos: Vector2) -> void:
      ...
      _last_safe_floor_pos = pos   # _safe_floor_pos GÜNCELLENMİYOR!

  func get_last_safe_floor_pos() -> Vector2:
      if _safe_floor_pos != Vector2.ZERO:
          return _safe_floor_pos
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T6_STALE_SAFE_FLOOR after_respawn=(1400.0, 288.0) after_enter_seal_w960=(1400.0, 288.0)
  ```
- **Önerilen düzeltme:** **Küçük yama.** `respawn_at(pos)` içinde `_safe_floor_pos = pos` (ve `_safe_floor_set = true`) güncelleyin; `RoomManager.enter_room()` ve `apply_initial_room()` içinde `player.note_safe_floor(spawn_pos)` çağırın. Ayrıca `DeathManager` güvenli zemin konumunu aktif odanın `RoomManager.get_room_bounds()` dikdörtgenine kırpmalı (`clamp`).

---

### FA2-008 [P1] `FollowCamera` ölü bölge + `_look_offset` pozitif geri besleme kayması (dururken +131 px sürüklenme) ve hedef kamerası kopukluğu
- **Kategori:** fizik / tasarım
- **Konum:** `scripts/camera/follow_camera.gd:181-198, 243-277`
- **Sorun:**
  1. Oyuncu hareket etmeyi bıraktığında (`absf(vx) <= 4.0`), `_look_offset` sıfırlanmıyor veya sönümlenmiyor; son değerinde (ör. `+75.0`) takılı kalıyor.
  2. Hemen ardından `:185-195` `want` değerini mevcut `cam` üzerinden hesaplıyor (oyuncu `±56` ölü bölgesi içindeyken `want = cam`), sonra **koşulsuz olarak `want.x += _look_offset`** ekliyor! Her fizik karesinde `cam` kendi kendine `+75` ileri çekiliyor; oyuncu sol ölü bölge sınırına (`cam.x - 56`) çarpana kadar durmuyor ve nihai denge `cam.x = player.x + 56 + 75 = player.x + 131` px oluyor!
  3. Hedef kamerasında (`_step_goal_pan`, 1.4 sn): Oyuncu girdisi kilitlenmiyor, hedef hareket ederse `_pan_to` bayat kalıyor ve 3. faz bittiğinde kamera hedefe/oyuncuya sert biçimde sıçrıyor.
- **Oyuncuya etkisi:** Oyuncu yürüyüp durduğunda kamera durmak yerine arkasından uzaklaşarak kaymaya devam eder ve Noroi'yi ekranın kenarına iter — son derece rahatsız edici, "sarhoş kamera" hissi verir.
- **Kanıt:**
  ```gdscript
  # scripts/camera/follow_camera.gd:185-197
  var want := cam
  var dx := sp.x - cam.x
  if absf(dx) > dead.x:
      want.x = sp.x - signf(dx) * dead.x
  ...
  want.x += _look_offset   # cam tabanlı want'a her karede tekrar +75 ekleniyor!
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T7_CAM_DRIFT player_x=400.0 cam_x=530.998962402344 offset_ahead=130.998962402344
  ```
- **Önerilen düzeltme:** **Kamera takip matematiği yeniden yazılmalı.** Ölü bölge kontrolü `cam - _look_offset` (taban kamera merkezi) ile `sp` arasında yapılmalı, ardından son hedefe `_look_offset` bir kez eklenmelidir; oyuncu durduğunda `_look_offset` yavaşça `0`'a veya yön bazlı sabit küçük bir bakış payına sönümlenmelidir. `_step_goal_pan` oyuncu hareketi/ölümünde zarifçe iptal edilip yumuşak dönüş yapmalıdır.

---

### FA2-009 [P1] Dokunmatik dünya dokunuşu (`_world_tap_target`) `can_interact()` kontrolünü atlıyor + Yürüyen Joystick ile çakışıyor
- **Kategori:** girdi
- **Konum:** `scripts/ui/hud_controller.gd:787-807`, `scripts/ui/hud_controller.gd:1094-1114`
- **Sorun:**
  1. `_world_tap_target()` `"interact_glow"` grubundaki tüm ebeveyn düğümleri aday havuzuna (`pool`) eklerken `can_interact()` kontrolü yapmıyor. Örneğin `decay_cistern` odasında su seviyesi 0 iken devre dışı olan `ValveC` (`Vana ↓`, `can_interact() == false`) doğrudan `Page1`'in üzerindedir. Oyuncu `Page1`'e dokunduğunda `_world_tap_target()` `ValveC`'yi seçer; `_resolve_world_tap()` ise `player.get_interaction_candidates()` içinde `ValveC` bulamadığı için **"Yaklaşmalıyım"** uyarısı basar! Aynı sorun savaş modundaki Shilda için de geçerlidir.
  2. Yürüyen Joystick (`JOYSTICK_FLOATING`) modunda sol yarıda bir etkileşim objesinin üstüne parmak koyulduğunda olay hem `_world_taps` içine kaydediliyor hem de `_joy_active` başlatılıyor (`:1094-1114`). Kısa hareket dokunuşlarında parmak kalktığında yanlışlıkla dünya objesiyle etkileşim / `"Yaklaşmalıyım"` tetikleniyor.
- **Oyuncuya etkisi:** Android dokunmatik ekranda oyuncu gözünün önündeki sayfalara/objelere dokunmasına rağmen "Yaklaşmalıyım" hatası alır; yürümeye çalışırken kazara etraftaki nesnelere/kapılara basar.
- **Kanıt:**
  ```gdscript
  # scripts/ui/hud_controller.gd:792-797
  for g in get_tree().get_nodes_in_group("interact_glow"):
      var p := g.get_parent()
      if p and p != self and not pool.has(p):
          pool.append(p)   # can_interact() ve aktif oda kontrolü YOK!
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T11_TAP_DISABLED_VALVE valve_can_interact=false tapped_is_disabled_valve=true tapped_name=ValveC
  ```
- **Önerilen düzeltme:** **Küçük yama (girdi ayrıştırması dahil).** `_world_tap_target()` havuzunda `p.has_method("can_interact") and not p.can_interact()` olan düğümleri ve aktif odada olmayanları eleyin. Yürüyen Joystick sol yarıda dokunuşu sahiplendiyse (`_joy_active == true`) o parmak indeksini `_world_taps`'e eklemeyin veya sürükleme eşiği aşılınca iptal edin.

---

### FA2-010 [P1] [AN2-008 REGRESYON / EKSİK DÜZELTME] `RoomTransition.reset_transition_lock()` ve `fast_travel()` ele geçirilme (`CurseManager.possessing`) ara sahne kilidini bozuyor
- **Kategori:** durum / ölüm-lanet
- **Konum:** `scripts/world/room_transition.gd:63, 117, 428-430`, `scripts/autoload/room_manager.gd:295-297, 402-405, 419`
- **Sorun:** Önceki denetimde (`AN2-008`) `room_transition.gd` ve `room_manager.gd` içine ele geçirilme koruması eklenmeye çalışılmış; ancak `RoomTransition.reset_transition_lock()` (`:428-430`) hâlâ **koşulsuz** `UiGate.set_cutscene(false)` çağırıyor. `RoomManager._abort_travel()` tam da `CurseManager.possessing == true` olduğunda (`room_manager.gd:295, 402`) `reset_transition_lock()` çağırdığı için, `PossessionOverlay` oynarken ara sahne kilidini anında açıyor! Aynı koşulsuz `set_cutscene(false)` `room_transition.gd:63`, `:117` ve `room_manager.gd:419` (`fast_travel`) içinde de var.
- **Oyuncuya etkisi:** Kapı geçişi veya hızlı seyahat sırasında lanet %100'e vurduğunda, ele geçirilme ara sahnesi oynarken oyuncu kontrolü ve HUD aniden geri açılır; oyuncu karanlık shader arkasında hareket edebilir veya başka bir kapıyı/ölümü tetikleyebilir.
- **Kanıt:**
  ```gdscript
  # scripts/world/room_transition.gd:428-430
  static func reset_transition_lock() -> void:
      _transitioning = false
      UiGate.set_cutscene(false)  # CurseManager.possessing kontrolü YOK!
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T8_POSSESS_CUTSCENE_UNLOCK possessing=true cutscene_after_reset=false
  ```
- **Önerilen düzeltme:** **Mimari küçük yama (ref-count kilit).** `UiGate.set_cutscene(bool)` yerine kaynak-anahtarlı kilit (`UiGate.push_cutscene(&"room_transition")` / `pop_cutscene(&"room_transition")`, `push_cutscene(&"possession")`) kullanın. Böylece hiçbir alt sistem başka bir sistemin aktif ara sahne kilidini yanlışlıkla düşüremez.

---

### FA2-011 [P1] [AN2-012 REGRESYON / EKSİK DÜZELTME] `EchoTrial` yanlış adımda hayalet `SoulSeal`'i tekrar görünür yapmıyor
- **Kategori:** bulmaca
- **Konum:** `scripts/world/echo_trial.gd:302-316, 339`
- **Sorun:** `AN2-012` düzeltmesiyle `core_last_record` içindeki `EchoTrial` başladığında çözülmüş `SoulSeal` hayalet olarak görünür kılınıyor (`_set_soul_seal_ghosts(true)`), oyuncu Ruh Kesişi vurduğunda ise `_set_soul_seal_ghosts(false)` ile gizleniyor (`:339`). Ancak oyuncu bunun ardından yanlış sıradaki bir basamağa basarsa, `:304` `_ability_done = false` yaparak yeteneği yeniden zorunlu kılıyor fakat **`_set_soul_seal_ghosts(true)` çağırmayı unutuyor**!
- **Oyuncuya etkisi:** Oyuncu `core_last_record` son sınavında bir adım hata yapınca, tekrar kırması gereken ruh mührü görünmez kalır; oyuncu neyi kıramadığını göremeden sınavı sürekli kaybeder.
- **Kanıt:**
  ```gdscript
  # scripts/world/echo_trial.gd:302-311
  if _idx < order.size() and String(order[_idx]) == step_id:
      ...
  else:
      _idx = 0
      _ability_done = (ability_kind == &"")  # Hayalet mühür geri açılmıyor!
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T9_TRIAL_GHOST_BUG start_vis=true after_slash_vis=false after_wrong_ab_done=false after_wrong_vis=false
  ```
- **Önerilen düzeltme:** **Küçük yama.** Yanlış adım bloğunda (`:304` sonrası) `if ability_kind == &"soul_slash": _set_soul_seal_ghosts(true)` ekleyin (ve `echo_trial.gd` içindeki tüm sıfırlama yollarını tek `_reset_trial_progress()` helper'ında toplayın).

---

### FA2-012 [P1] `Corpse.drop()` yatay engel kontrolü yapmadan kapalı `GateBlocker`/duvar arkasına ceset bırakabiliyor
- **Kategori:** fizik / bulmaca
- **Konum:** `scripts/world/corpse.gd:150-165, 187-200`
- **Sorun:** `Corpse.drop(by)` cesedi `by.global_position.x + facing * 20.0` koordinatından yalnızca **dikey** ışınla zemine oturtuyor; oyuncu ile bırakma noktası arasında kapalı bir `GateBlocker` veya ince duvar olup olmadığını yatay raycast ile denetlemiyor.
- **Oyuncuya etkisi:** Oyuncu kapalı bir kapıya/duvara yaslanıp cesedi bıraktığında ceset kapının öteki tarafına (ulaşılamayan tarafa veya duvarın içine) geçebilir; bulmaca cesedini kaybetme ya da tersine kapı arkasındaki basınç plakasını hileyle basma oluşur.
- **Kanıt:**
  ```gdscript
  # scripts/world/corpse.gd:152-155
  var facing: float = float(by.facing) if "facing" in by else 1.0
  var drop_x := by.global_position.x + facing * 20.0
  var ground := _find_ground(Vector2(drop_x, by.global_position.y))
  ```
  *(Not: Headless testte `awakening` odasında `gate_blocker` düğümü `"gate_blocker"` grubunda olmadığı için otomatik konum yakalanamadı; ancak `corpse.gd:152-200` kaynak kodunda hiçbir yatay `intersect_ray` olmadığı doğrudan doğrulandı — kapı kalınlığı ≤16px olan `GateBlocker` sahnelerinde 20px ofset doğrudan öte yana düşer.)*
- **Önerilen düzeltme:** **Küçük yama.** `drop()` içinde `by.global_position + Vector2(0, -14)` noktasından `Vector2(drop_x, by.global_position.y - 14)` noktasına dünya + kapı katmanlarında (`mask = 1`) yatay raycast atın; çarpışma varsa `drop_x`'i çarpışma noktasından `8px` geriye (veya `by.global_position.x` üzerine) çekin.

---

### FA2-013 [P1] `CorpseManager._trim_excess()` başka odadaki plaka-kilidi (`anchored`) bulmaca cesedini serbest çöp cesetlerden ÖNCE siliyor
- **Kategori:** ölüm-lanet / bulmaca
- **Konum:** `scripts/autoload/corpse_manager.gd:94-126`
- **Sorun:** `MAX_CORPSES = 3` sınırı aşıldığında `_trim_excess()` iki döngü çalıştırıyor:
  1. İlk döngü (`:102-107`) özellikle `held0 and room != active_room` olan **plakaya kilitli (anchored) uzak cesetleri** avlıyor.
  2. İkinci döngü (`:111-126`) ancak ilk döngüde uzak kilitli ceset yoksa serbest (`not held`) çöp cesetlere bakıyor!
  Ek olarak `:116` `PuzzleManager.is_solved(StringName(plate))` kontrolünde `anchor_plate` (plaka adı) ile `puzzle_id`'nin aynı string olmasını varsayıyor; farklı oldukları odalarda çözülmüş plaka cesedi hiç serbest bırakılmıyor.
- **Oyuncuya etkisi:** Oyuncu bir odadaki basınç plakasına özenle ceset yerleştirip yan odaya geçer ve orada 3 kez ölürse (rastgele serbest cesetler bırakarak), oyun serbest çöp cesetleri bırakıp **ilk olarak** önceki odada plakayı tutan kilitli cesedi iz'e dönüştürür.
- **Kanıt:**
  ```gdscript
  # scripts/autoload/corpse_manager.gd:102-108
  for i in corpses.size():
      var c0: Dictionary = corpses[i] as Dictionary
      var held0 := bool(c0.get("anchoring", false)) or bool(c0.get("anchored", false))
      if held0 and String(c0.get("room", active_room)) != active_room:
          idx = i
          break
  if idx < 0:
      # Serbest (not held) cesetler ANCAK BURADA aranıyor!
  ```
  **Headless doğrulama çıktısı:**
  ```text
  T12_TRIM_ANCHORED anchored_survived=false junk_remaining=2 total=3
  ```
- **Önerilen düzeltme:** **Küçük yama.** İki döngünün sırasını tersine çevirin: 1) Önce herhangi bir odadaki **serbest (`not held`)** en eski cesedi kırpın; 2) Tüm cesetler kilitliyse ancak o zaman başka odadaki kilitli cesedi kırpın. Ayrıca `anchor_puzzle_id` alanını ceset verisinde saklayıp `:116`'da bunu kontrol edin.

---

### FA2-014 [P1] `ClaritySpark` çatışma ortasında modal diyalog (`DialogueManager.whisper`) açıp oyuncuyu donduruyor
- **Kategori:** durum / tasarım
- **Konum:** `scripts/world/clarity_spark.gd:44-86` (karşılaştırma: `scripts/world/soul_spark.gd:104`)
- **Sorun:** `CoreDefense` dalga savaşında (kristale koşan 9 gölge) her öldürülen gölgeden düşen `ClaritySpark` alındığında `DialogueManager.whisper(...)` çağırıyor (`:84`). `whisper()` `UiGate.Layer.STORY` açarak **modal diyalog kutusu** başlatır ve oyuncunun hareketini/saldırısını dondurur (`soul_spark.gd:104` bu yüzden daha önce uçan etiket / non-modal metne çevrilmiş ama `clarity_spark.gd` unutulmuş). Ayrıca `ClaritySpark._physics_process()` ve `_on_body_entered()` içinde `UiGate.pauses_world_threats()` ve `DeathManager.is_dying` koruması yok.
- **Oyuncuya etkisi:** Oyuncu son savunma savaşında her gölgeyi kestiğinde ve kıvılcım üzerine geldiğinde modal diyalog açılıp aksiyon ritmini keser; oyuncu sürekli ekrana dokunup diyalog kapatmak zorunda kalır.
- **Kanıt:**
  ```gdscript
  # scripts/world/clarity_spark.gd:83-85
  if whisper_text != "":
      DialogueManager.whisper(whisper_text)   # Modal STORY katmanı açar!
  ```
- **Önerilen düzeltme:** **Küçük yama.** `soul_spark.gd:104` gibi non-modal uçan metin (veya `CurseManager.curse_whisper.emit()` ortam fısıltısı) kullanın ve `_physics_process` / `_on_body_entered` başına `UiGate.pauses_world_threats() or DeathManager.is_dying` koruması ekleyin.

---

### FA2-015 [P1] `MemorySealPoint` lanet `0` iken kayıt almayı ve noktayı keşfetmeyi reddediyor (Tasarım tuzağı)
- **Kategori:** tasarım / kayıt / ölüm-lanet
- **Konum:** `scripts/world/memory_seal_point.gd:104-106`
- **Sorun:** Oyunun kalıcı kayıt (commit save + hızlı seyahat keşfi) noktası olan `MemorySealPoint`, `CurseManager.curse <= 0.0` iken etkileşimi tamamen reddediyor (`"Kanımda aktif bir lanet yok — mühürlememe gerek yok."`) ve ne `commit_save` çağırıyor ne de noktayı keşfedilmiş işaretliyor.
- **Oyuncuya etkisi:** Kılıcını az kullanan veya bir tuzakta ölüp laneti `0`'a sıfırlanan oyuncu, geçtiği 5–10 adet Bellek Mührü noktasını **hiç kaydedemeden ve hızlı seyahate açamadan** geçmek zorunda kalır. Saatler sonra bir odada lanet %100'e ulaşırsa `_reload_committed()` oyuncuyu 10–25 oda geriye atar! Oyuncu kayıt alabilmek için boşluğa kılıç sallayıp yapay olarak `+1.5` lanet kasmak zorunda kalır — son derece saçma bir oyun döngüsü.
- **Kanıt:**
  ```gdscript
  # scripts/world/memory_seal_point.gd:104-106
  if CurseManager.curse <= 0.0:
      DialogueManager.say(NO_CURSE_LINE, "Noroi", "noroi_calm")
      return
  ```
- **Önerilen düzeltme:** **Mekanik yeniden tasarımı.** `MemorySealPoint` her zaman (lanet `0` olsa bile) **kaydı mühürlemeli (`commit_save`) ve hızlı seyahat noktasını keşfetmeli**. Lanet `> 0` ise ekstra olarak laneti temizleyip görsel/ses arınma efekti oynatmalı; lanet `0` ise *"Hafızam mühürlendi."* deyip kaydı almalıdır.

---

### FA2-016 [P1] Havada veya `CurseBarrier` içindeyken menü/diyalog açılması momentumu yok ediyor ve bariyer çarpışmasını geri açıyor
- **Kategori:** fizik / durum
- **Konum:** `scripts/player/player_controller.gd:214-226`
- **Sorun:** `UiGate.blocks_movement()` aktif olduğunda `player_controller.gd` koşulsuz olarak `velocity = Vector2.ZERO` yapıyor ve `_state == &"dash"` ise `_exit_shadow_dash()` çağırıp `LAYER_CURSE_BARRIER` çarpışma maskesini geri açıyor.
- **Oyuncuya etkisi:**
  1. Oyuncu bir `CurseBarrier` içinden gölge atılımıyla geçerken duraklatma menüsüne basarsa (veya bir diyalog/ClaritySpark açılırsa), menüden çıktığında gölge atılımı iptal olmuş ve bariyer çarpışması açılmış olur — Noroi bariyerin içinde sıkışır veya geri fırlatılır.
  2. Geniş bir çukurun üstünde zıplarken oyunu duraklatıp devam ettirmek tüm yatay/dikey hızı sıfırlar ve oyuncuyu diklemesine çukura düşürür.
- **Kanıt:**
  ```gdscript
  # scripts/player/player_controller.gd:214-223
  if UiGate.blocks_movement() or DeathManager.is_dying or _external_lock:
      velocity = Vector2.ZERO
      if _state == &"dash":
          _exit_shadow_dash()
          _state = &"move"
  ```
- **Önerilen düzeltme:** **Küçük yama.** `UiGate.is_paused()` (duraklatma) durumunda `velocity` ve aktif `&"dash"` durumu dondurulup saklanmalı, silinmemeli! `STORY` / `CUTSCENE` katmanlarında ise yalnızca `not is_on_floor()` değilse durdurulmalı veya bariyer örtüşmesi bitene kadar `_exit_shadow_dash()` ertelenmelidir.

---

### FA2-017 [P1] `EchoAltar` ve `KeeperController` asenkron / ele geçirilme durum sızıntıları
- **Kategori:** durum / bulmaca
- **Konum:** `scripts/world/echo_altar.gd:74-118, 175-210`, `scripts/keeper/keeper_controller.gd:361-468`
- **Sorun:**
  1. **`EchoAltar` (`echo_altar.gd`):**
     - `CurseManager.possession_started` sinyalini dinlemiyor. Oyuncunun son mühür kaydı **aynı odadaysa** ele geçirilme sonrası `room_changed` yayınlanmaz; aktif yankı kaydı devam eder ve süre dolunca oyuncuyu ele geçirilme öncesi `_start_pos` konumuna ışınlar!
     - `live_only = true` (`experiment_observation`) modunda oyuncu yankı yürürken odadan çıkarsa `PuzzleManager.is_live()` `true` olarak sızar.
     - `_build_switches()` içindeki `MirrorLever` diğer düğmeler gibi fizik askıya almasına tabi tutulmuyor.
  2. **`KeeperController` (`keeper_controller.gd:361-468`):**
     - `_do_warn()` ve `_do_intervene()` `await` sonrasında `_beat_gen` veya aktif oda kontrolü yapmıyor; oyuncu uyarı sırasında odayı terk ederse Shilda'nın görünmez çarpışma blokörü (`_set_blocker(true)`) **yeni girilen odada** aktif kalıyor!
     - `:436-437`'de `var side: float = -1.0 if kind == &"exit" else 1.0` hesaplanıp hemen alt satırda `px + 40.0` (sabit `+`) yazılarak `side` değişkeni hiç kullanılmıyor — `exit` uyarısında Shilda oyuncunun yanlış tarafında beliriyor.
- **Oyuncuya etkisi:** Yankı sunağında ele geçirilme yaşanırsa karakter rastgele ışınlanır; Shilda uyarısı sırasında odadan çıkılırsa yeni odada görünmez bir duvara çarpılır.
- **Kanıt:**
  ```gdscript
  # scripts/keeper/keeper_controller.gd:436-438
  var side: float = -1.0 if kind == &"exit" else 1.0
  var target_x: float = clampf(px + 40.0, _room_left + 24.0, _room_right - 24.0)  # side kullanılmıyor!
  ```
- **Önerilen düzeltme:** **Küçük yama.** `EchoAltar`'a `CurseManager.possession_started.connect(_abort)` bağlayın ve `_abort()` içinde `PuzzleManager.set_live(false)` çağırın. `KeeperController`'da `_do_warn/_do_intervene` her `await` sonrası `_beat_gen != my_gen` ise `_set_blocker(false)` ile erken çıkmalı ve `px + side * 40.0` kullanmalıdır.

---

### FA2-018 [P1] Diyalog / Zamanlayıcı iptal açıkları (`PageOrderPuzzle`, `CoreDefense`, `BloodThorn`, `CodeSealBase`)
- **Kategori:** durum / bulmaca
- **Konum:** `scripts/story/page_order_puzzle.gd:142-149`, `scripts/world/core_defense.gd:137-145`, `scripts/world/blood_thorn.gd:232-243`, `scripts/world/code_seal_base.gd:63-88`
- **Sorun:**
  1. **`PageOrderPuzzle` (`:142-149`):** Yanlış sayfa diziliminde modal gizlenip hata diyaloğu oynatılıyor ve `await DialogueManager.dialogue_finished` bekleniyor — ancak `completed` parametresi kontrol edilmiyor! Diyalog ölüm, ele geçirilme veya ana menüye dönüş yüzünden iptal edilse bile (`completed == false`), `visible = true` ve `UiGate.set_story(true)` çalışıp bulmaca penceresini ölüm/menü ekranının üstüne açıyor.
  2. **`CoreDefense._fail()` (`:137-145`):** Yenilgi diyaloğunun bitmesini beklemeden ham `get_tree().create_timer(1.5)` kullanıyor; oyuncu menüde duraklatsa veya diyalog okusa bile 1.5 saniye sonra 1. dalga gölgeleri üstüne yağıyor. Ayrıca `CurseManager.possession_started` dinlemediği için ele geçirilme sırasında dalgalar arka planda sürebiliyor.
  3. **`BloodThorn` (`:232-243`):** Diken yürüyüş tween'i (0.22 sn) sırasında oyuncu başka bir sebeple (ör. düşman/lanet) ölürse `DeathManager.request_death(&"thorn")` no-op olur, ancak alt satırdaki `if DeathManager.is_dying:` hâlâ `true` olduğundan `solve_on_death` bulmacası yanlış ölümle çözülmüş sayılır.
  4. **`CodeSealBase` (`:63-88`):** Tuş takımı ölüm/ele geçirilmeyle iptal edilirse `"Vazgeçtim."` diyaloğu kuyruğa eklenir; doğru şifrede ise `PuzzleManager.mark_solved()` kutlama diyaloğu **bittikten sonra** çağrılır (oyuncu o arada çıkarsa çözülmüş şifre kaybolur).
- **Oyuncuya etkisi:** Ölüm veya duraklatma esnasında ekrana kilitli bulmaca pencereleri fırlar; `CoreDefense`'te diyalog okurken gölgeler kristali yok eder; doğru girilen şifre erken çıkışta sayılmaz.
- **Kanıt:**
  ```gdscript
  # scripts/story/page_order_puzzle.gd:142-149
  visible = false
  UiGate.set_story(false)
  DialogueManager.say(WRONG_ORDER_LINE, "Noroi", "noroi_sad")
  await DialogueManager.dialogue_finished   # completed: bool kontrol edilmiyor!
  visible = true
  UiGate.set_story(true)
  ```
- **Önerilen düzeltme:** **Küçük yama.** `PageOrderPuzzle`'da `var ok: bool = await DialogueManager.dialogue_finished; if not ok or DeathManager.is_dying or CurseManager.possessing: return`. `CoreDefense._fail()` içinde önce diyalog bitimini ve `not UiGate.pauses_world_threats()` süresini bekleyin, `possession_started` ile iptal edin. `BloodThorn`'da `request_death` öncesi `if DeathManager.is_dying: return` kontrolü yapın. `CodeSealBase`'de `mark_solved()`'ı kutlama diyaloğundan önce çağırın.

---

## P2 — Küçük Bulgular, Eksik Kayıtlar ve Ölü Kod

### FA2-019 [P2] [AN2-007 HÂLÂ AÇIK] Dokunmatik Kılıç-basılı-tutma (+1.5 fazladan lanet) ve görünmez Dash bekleme süresi
- **Kategori:** girdi
- **Konum:** `scripts/ui/hud_controller.gd:915-922, 1344-1370`
- **Sorun:** `AN2-007` kapsamında beceri bekleme süresi `btn_interact`'a bağlanmış ancak iki sorun hâlâ açık: (1) Dokunmatikte Kılıç butonuna basılı tutarak Ruh Kesişi yapmak isteyen oyuncu `button_down` anında normal kılıç saldırısı tetikler (+1.5 lanet alır ve saldırı animasyonuna girer), ardından parmağı kaldırınca Ruh Kesişi (+4 lanet) çalışır. (2) Dash bekleme göstergesi hâlâ görünmez/gizli `&"dash"` butonuna yazılıyor (`:917`), dokunmatik oyuncu Dash'in ne zaman dolduğunu göremiyor.
- **Oyuncuya etkisi:** Mobil oyuncular her Ruh Kesişi denemesinde gereksiz yere +1.5 fazladan lanet biriktirir ve Dash hazır mı anlayamaz.
- **Kanıt:** `hud_controller.gd:1344-1370` (`button_down` doğrudan `press_attack()`, `button_up` eşik ≥0.32s ise `press_soul_slash()`) ve `:917` (`_set_btn_cooldown(&"dash", ...)`).
- **Önerilen düzeltme:** **Dokunmatik saldırı kontrolü yeniden düzenlenmeli.** Ruh Kesişi açıldığında kısa bas-çek (<0.22 sn) normal saldırı, basılı tutma (0.22 sn dolunca anında tetiklenerek) Ruh Kesişi yapmalı veya ayrı küçük bir Ruh Kesişi düğmesi sunulmalıdır.

---

### FA2-020 [P2] [AN2-011 HÂLÂ AÇIK] `UiGate.set_ending(true)` hiç çağrılmıyor + `FinalSequence` satır arası HUD parlaması
- **Kategori:** durum
- **Konum:** `scripts/autoload/ui_gate.gd`, `scripts/autoload/mobile_input_manager.gd:361`, `scripts/story/final_sequence.gd:589-594`
- **Sorun:** `UiGate.Layer.ENDING` tanımlı ama oyunun hiçbir yerinde `UiGate.set_ending(true)` çağrılmıyor. `mobile_input_manager.gd:361` `_run_pending_save()` bu ölü katmanı kontrol ediyor (gerçek bitiş durumunu `EndingManager` üzerinden denetlemiyor). Ayrıca `final_sequence.gd:589-594` içindeki `_say()` her satır başında `UiGate.set_cutscene(false)` yapıp sonra `DialogueManager.say()` çağırıyor; bu aradaki karede `UiGate` geçici olarak `Layer.NONE` olup HUD'un kısa süre görünmesine yol açabiliyor.
- **Oyuncuya etkisi:** Final sekansında satır geçişlerinde anlık HUD titremesi ve uygulama arka plana alınırsa final ortasında istenmeyen otomatik kayıt riski.
- **Kanıt:** `grep -rn "set_ending" scripts/` yalnızca `ui_gate.gd` tanımını döndürür; `final_sequence.gd:590` `UiGate.set_cutscene(false)`.
- **Önerilen düzeltme:** **Küçük yama.** `FinalSequence` başlangıcında `UiGate.set_ending(true)` (veya `EndingManager` tetiklemesinde) ayarlayın; `_say()` içinde `set_cutscene(false)` yapmak yerine `DialogueManager.say()`'in `CUTSCENE` üstünde çalışmasına izin verin.

---

### FA2-021 [P2] Durum değiştiren 4 etkileşimde `SaveManager.save_game()` eksik + `DeathManager` erken kayıt zamanlaması
- **Kategori:** kayıt
- **Konum:** `scripts/world/soul_spark.gd:98`, `scripts/world/crossing_zone.gd:21`, `scripts/world/reach_marker.gd:30`, `scripts/world/npc_actor.gd:72`, `scripts/autoload/death_manager.gd:156, 561`
- **Sorun:**
  1. `SoulSpark` toplama, `CrossingZone` geçişi, `ReachMarker` ulaşımı ve `NpcActor` etkileşim bayrakları `GameState` değiştirdikten sonra `SaveManager.save_game()` çağırmıyor.
  2. `DeathManager` (`:156`) ölüm kaydını ölüm sekansının başında — `CurseManager.restore_curse(0.0)` (`:561`) ve Shilda `mourn_corpse` çalışmadan **önce** — diske yazıyor. Ölüm animasyonu bitmeden uygulama kapanırsa oyuncu eski yüksek lanetle yeniden başlar.
- **Oyuncuya etkisi:** Oyuncu bu etkileşimlerden hemen sonra oyundan çıkarsa ilerlemesi kaybolabilir; ölüm ortasında çıkınca laneti sıfırlanmamış hâlde döner.
- **Kanıt:** `death_manager.gd:156` `SaveManager.save_game()`, `death_manager.gd:561` `CurseManager.restore_curse(0.0)`.
- **Önerilen düzeltme:** **Küçük yama.** Eksik 4 noktaya `SaveManager.save_game()` ekleyin; `DeathManager` respawn tamamlandığında (`restore_curse(0.0)` sonrası) ikinci bir `save_game()` alsın.

---

### FA2-022 [P2] `DialPuzzle` kullanılabilirlik ve durum kusurları
- **Kategori:** tasarım / bulmaca
- **Konum:** `scripts/world/dial_puzzle.gd:85-160`
- **Sorun:** Saat kadranları 1–12 döngüsünde yalnızca `+1` ileri dönüyor (geri alma yok) ve her dokunuşta 250 ms bekleme kilidi var — hedef sayıyı 1 tık kaçıran oyuncu tam 11 kez tekrar dokunmak zorunda kalıyor. Ayrıca `Dial` iç sınıfında `get_interact_label()` yok ve `EchoTrial` sırasında çözülmüş kadran yeşil kalarak aktif bulmaca gibi görünmüyor.
- **Oyuncuya etkisi:** `library_clockroom` ve `EchoTrial` zamanlayıcısı altında tek yönlü kadran çevirmek gereksiz stres ve zaman kaybı yaratır.
- **Kanıt:** `dial_puzzle.gd:127-148` (yalnızca `(v % 12) + 1`, `get_interact_label` tanımsız).
- **Önerilen düzeltme:** **Mekanik iyileştirmesi / küçük yeniden yazım.** Saat bulmacasını ya hızlı çevirmeli küçük bir kadran arayüzüne (yukarı/aşağı oklar) taşıyın ya da 250 ms kilidini 100 ms'ye indirip hedefe yaklaşınca geri alma imkânı ekleyin; `get_interact_label()` ile mevcut saati (`"Kadran I (04)"`) gösterin.

---

### FA2-023 [P2] Fizik ve düşman kenar durumları (`MemoryShadeWalking`, `WeightStone`, `SoulSpark`)
- **Kategori:** fizik / duraklatma
- **Konum:** `scripts/world/memory_shade_walking.gd:30-75`, `scripts/world/weight_stone.gd:43-46, 85-87`, `scripts/world/soul_spark.gd:89-91`
- **Sorun:**
  1. `MemoryShadeWalking`: `MemoryShadeShielded` ve `SoulEnemy`'nin aksine uçurum algılaması ve `y > 900` düşme emniyeti yok — bir platformdan düşerse sonsuza dek boşluğa düşüp geri dönemez.
  2. `WeightStone.reset_to_start()` (`:85-87`): Devam eden `step_push()` tween'ini (`_push_tween`) iptal etmeden pozisyonu sıfırlıyor; eski tween bir sonraki karede taşı tekrar eski yönüne kaydırabilir. Ayrıca itme tween'i `UiGate.pauses_world_threats()` sırasında durmuyor.
  3. `SoulSpark._on_body_entered()` (`:89-91`): `UiGate.pauses_world_threats()` ve `DeathManager.is_dying` kontrolü olmadan ölüm/diyalog sırasında toplanabiliyor.
- **Oyuncuya etkisi:** Yürüyen gölgeler uçurumdan düşüp kaybolabilir; sıfırlanan ağırlık taşı kendi kendine kayabilir.
- **Kanıt:** `memory_shade_walking.gd:30-75` (raycast/y-sınırı yok); `weight_stone.gd:85-87` (`global_position = _start_pos` öncesi `tween.kill()` yok).
- **Önerilen düzeltme:** **Küçük yama.** `MemoryShadeWalking`'e zemin-kenar kontrolü ve `y > 900` başlangıca dönüş ekleyin; `WeightStone` içinde `_push_tween` saklayıp reset'te `kill()` yapın; `SoulSpark` girişine `UiGate`/`is_dying` koruması ekleyin.

---

### FA2-024 [P2] `FollowCamera.focus_pulse()` oda geçişinde sahnede kalıyor + `CurseVfx._shown` "Devam Et" sonrası 10+ saniye gecikiyor
- **Kategori:** durum / görsel
- **Konum:** `scripts/camera/follow_camera.gd:104-136`, `scripts/ui/curse_vfx.gd:96, 104-106`
- **Sorun:**
  1. `FollowCamera.focus_pulse()` geçici vurgu halkasını aktif odanın içine değil kameranın ebeveynine (`Main`) ekliyor (`:121`); oyuncu vurgu bitmeden kapıdan çıkarsa halka yeni odada havada asılı kalıyor.
  2. `CurseVfx._ready()` `_shown = CurseManager.curse` (`0.0`) alıyor; `load_game()` laneti örneğin `75.0` yapınca `_shown` saniyede `6.0` hızla çıktığı için ekranın gerçek lanet tehlikesini göstermesi **12.5 saniye** sürüyor.
- **Oyuncuya etkisi:** Yeni odada ilgisiz parlayan halka görünür; yüksek lanetli bir kayda "Devam Et" diyen oyuncu ilk 10 saniye boyunca lanetinin kritik seviyede olduğunu ekrandan anlayamaz.
- **Kanıt:** `follow_camera.gd:121` (`get_parent().add_child(m)`), `curse_vfx.gd:104-106` (`rate = 6.0 * delta`).
- **Önerilen düzeltme:** **Küçük yama.** `focus_pulse` işaretçisini `RoomManager.room_changed` sinyaliyle temizleyin (veya aktif oda köküne ekleyin); `CurseVfx` içinde `SaveManager.game_loaded` sinyalinde `_shown = CurseManager.curse` eşitleyin.

---

### FA2-025 [P2] `RoomManager._set_room_physics()` aşırı geniş çarpışma sıfırlama + `HUD._release_touch_index()` çift çağrı
- **Kategori:** fizik / girdi
- **Konum:** `scripts/autoload/room_manager.gd:615-621`, `scripts/ui/hud_controller.gd:932-935, 988-989`
- **Sorun:**
  1. `RoomManager._set_room_physics()` bir odadaki **herhangi bir** `PhysicsBody2D` düğümünde `puzzle_id` özelliği varsa ve çözülmüşse `collision_layer = 0` yapıyor. Bu kural şu an kapılar/mühürler için tesadüfen çalışsa da, gelecekte çözüldüğünde **katı kalması gereken** bir köprü, ağırlık taşı veya platforma `puzzle_id` verilirse sessizce içinden düşülür!
  2. `hud_controller.gd:932-935` parmak bırakıldığında `_release_touch_index(idx)` çağırıp fonksiyonu bitirmiyor (`return` yok); akış `:988-989`'a düşüp `_release_touch_index(idx)`'i ikinci kez çağırıyor.
- **Oyuncuya etkisi:** Şimdilik düşük, ancak yeni içerik eklenirken gizli platform düşme bug'larına kapı açar; dokunmatik bırakma yolu gereksiz çift iş yapar.
- **Kanıt:** `room_manager.gd:615-621`; `hud_controller.gd:932-935` ve `:988-989`.
- **Önerilen düzeltme:** **Küçük yama.** Çarpışma yönetimini her düğümün kendi `sync_from_state()` metoduna bırakın (`RoomManager` sadece aktif/pasif oda katmanı yönetmeli); `hud_controller.gd:935` sonrasına `return` ekleyin.

---

### FA2-026 [P2] Kopya ve kullanılmayan dünya/UI betikleri (3× `awakening_room.gd`, sahte yorumlu `code_seal_base.gd`, `pushable_stone.gd`)
- **Kategori:** ölü kod
- **Konum:** `scripts/rooms/awakening_room.gd`, `scripts/world/awakening_room.gd`, `scripts/story/awakening_room.gd`, `scripts/ui/code_seal_base.gd`, `scripts/world/pushable_stone.gd`
- **Sorun:**
  - `awakening_room.gd` dosyasının 3 farklı dizinde birebir kopyası duruyor (`scenes/rooms/awakening.tscn` yalnızca `scripts/story/awakening_room.gd`'yi kullanıyor).
  - `scripts/ui/code_seal_base.gd` hiçbir sahnede kullanılmayan 5 satırlık ölü bir dosya ve içinde eski otomatik denetim kontrolünü geçmek için bırakılmış sahte anahtar-kelime yorumları barındırıyor.
  - `scripts/world/pushable_stone.gd` hiçbir `.tscn` dosyasında kullanılmıyor ve hatalı biçimde kendini `"corpse"` grubuna ekliyor (`add_to_group("corpse")`).
- **Oyuncuya etkisi:** Doğrudan yok; ancak bakım yapan geliştiricilerin/ajanların yanlış dosyayı düzenlemesine ve arama sonuçlarının kirlenmesine yol açıyor.
- **Kanıt:** `grep -rn "pushable_stone\|ui/code_seal_base\|awakening_room" scenes/` yalnız `scripts/story/awakening_room.gd` eşleşmesi veriyor.
- **Önerilen düzeltme:** **Küçük yama.** Kullanılmayan 4 dosyayı silin (`scripts/rooms/awakening_room.gd`, `scripts/world/awakening_room.gd`, `scripts/ui/code_seal_base.gd`, `scripts/world/pushable_stone.gd`).

---

### FA2-027 [P2] [AN2-013 / 015 / 020 / 021 / 022 / 024 HÂLÂ AÇIK] Önceki denetimlerden kalan ölü kod, çift çağrılar ve hatalı yardım metni
- **Kategori:** ölü kod
- **Konum:** `scripts/ui/session_menu.gd:104, 196`, `scripts/world/memory_hazard.gd:68-69`, `scripts/player/player_controller.gd:123, 136-145, 568-580`, `scripts/main.gd:134`, `scripts/autoload/room_manager.gd:522` + `_bootstrap_extra_rooms` / `EXTRA_ROOM_SCENE_PATHS` / `from_mirror`, `scripts/ui/hud_controller.gd:612-615`, `scripts/autoload/save_manager.gd` (`load_committed`)
- **Sorun:** Önceki `an2_logic.md` denetiminde raporlanan bir dizi P2 sorun `v1.20.9`'da hâlâ temizlenmemiş:
  - `session_menu.gd:104, 196` yardım ekranında sağda olmayan bir tuştan bahsediyor: *"Sağda Zıpla, Dokun, Kılıç"*.
  - `player_controller.gd:136-145` ve `568-580` `return` sonrası erişilemez ölü kod blokları duruyor.
  - `mark_room_visited(&"awakening")` açılışta 3 ayrı yerden çağrılıyor (`main.gd:134`, `room_manager.gd:522`, `player_controller.gd:123`).
  - `memory_hazard.gd:68-69` hiç set edilmeyen 2 eski bayrağı kontrol ediyor.
  - `room_manager.gd` içindeki `_bootstrap_extra_rooms`, `EXTRA_ROOM_SCENE_PATHS` ve `from_mirror` kullanılmıyor; `hud_controller.gd:612-615` `corner` her zaman `false`; `SaveManager.load_committed()` üretimde hiç çağrılmıyor.
- **Oyuncuya etkisi:** Yardım metni yeni mobil oyuncuyu şaşırtır; ölü kod bakım maliyetini artırır.
- **Önerilen düzeltme:** **Küçük yama.** Yardım metnini güncel HUD düzenine göre düzeltin ve listelenen ölü kod parçalarını temizleyin.

---

### FA2-028 [P2] `EchoTrial` içindeki `shadow_dash` yetenek kancası hiçbir engel/bariyer tarafından tetiklenmiyor
- **Kategori:** ölü kod / bulmaca
- **Konum:** `scripts/world/echo_trial.gd:333`, `scripts/world/curse_barrier.gd`, `scripts/world/dash_line.gd`
- **Sorun:** `echo_trial.gd:333` yorumu `curse_barrier`'ın `note_ability(&"shadow_dash")` bildirdiğini yazıyor; ancak ne `curse_barrier.gd` ne de `dash_line.gd` `note_ability` çağırıyor. Şu an sahnelerde yalnız `core_last_record` (`ability_kind = &"soul_slash"`) kullanıldığı için aktif bir softlock üretmiyor, ancak bir sahneye `ability_kind = &"shadow_dash"` atanırsa sınav çözülemez olur.
- **Oyuncuya etkisi:** Şu anki 47 odada aktif değil (gizli tuzak).
- **Kanıt:** `grep -rn "note_ability" scripts/` yalnızca `soul_seal.gd` ve `echo_trial.gd` eşleşmesi verir.
- **Önerilen düzeltme:** **Küçük yama.** `curse_barrier.gd` gölge atılımıyla geçildiğinde `EchoTrial.note_ability(&"shadow_dash", self)` çağırın veya kullanılmayacaksa bu dalı kaldırın.

---

## Baştan Yazılması Önerilen Mekanikler

Aşağıdaki 6 sistem küçük yamalarla "yama üstüne yama" biriktirmek yerine, temel varsayımları düzeltilerek yeniden tasarlanmalı/yazılmalıdır:

1. **Oda Yaşam Döngüsü ve Kayıt Senkronizasyonu (`main.gd` + `SaveManager` + `RoomManager` + 16 dünya betiği — FA2-001, FA2-002, FA2-004, FA2-025):**
   - **Neden baştan yazılmalı:** 47 odayı tek `main.tscn`'de peşinen kurup ardından `SaveManager.load_game()` çağırmak her yeni bulmaca/kapı/görsel eklendiğinde aynı "Devam Et bozulması"nı yeniden üretiyor.
   - **Hedef mimari:** `SaveManager.load_game()` oda sahneleri ağaca eklenmeden **önce** (boot/autoload katmanında) çalışmalı; ayrıca her kalıcı durumlu dünya objesi standart `sync_from_state()` metodunu uygulamalı ve `SaveManager.game_loaded` sonrası `RoomManager.sync_all_rooms()` tek merkezden hepsini güncellemelidir. `RoomManager._set_room_physics()` içindeki genel `puzzle_id → collision_layer=0` kestirmesi kaldırılmalıdır.

2. **`FlowerSource` Çiçek Mekaniği vs. Shilda Yas Çiçeği (`keeper_controller.gd` + `corpse_manager.gd` + `corpse.gd` — FA2-005):**
   - **Neden baştan yazılmalı:** Anlatısal bir jest (Shilda'nın her cesede kırmızı çiçek bırakması) ile bulmaca mekaniği (`FlowerSource` → `lantern_corpse` ışık/yakma) aynı `has_flower` boolean'ını paylaşıyor ve anlatı, bulmacayı tamamen öldürüyor.
   - **Hedef mimari:** İki kavram kesin olarak ayrılmalı: `mourned: bool` (yalnızca Shilda'nın bıraktığı küçük sönük çiçek sprite'ı) ve `lantern_flower: bool` (yalnızca `FlowerSource` eldeyken ölünce kazanılan parlak fener çiçeği, `PointLight2D` ve `VineGate` yakma yetkisi).

3. **`MemorySealPoint` Kayıt ve Lanet Temizleme Mekaniği (`memory_seal_point.gd` — FA2-015):**
   - **Neden baştan yazılmalı:** Oyuncunun en temel güvenlik ağı olan kayıt noktasını `curse > 0` koşuluna bağlamak, oyunu dikkatli oynayan oyuncuyu cezalandırıp boşluğa kılıç sallatarak lanet kasmaya zorluyor.
   - **Hedef mimari:** Mühür noktasına dokunmak her durumda (lanet 0 bile olsa) kaydı mühürlemeli ve hızlı seyahati açmalıdır; eğer `curse > 0` ise ek olarak kanı arındırma ritüeli ve görsel temizlenme oynatılmalıdır.

4. **`FollowCamera` Bakış-Önü (Look-Ahead) ve Hedef Kamerası (`follow_camera.gd` — FA2-008, FA2-024):**
   - **Neden baştan yazılmalı:** Mevcut ölü bölge hesabı ile `_look_offset` toplama sırası matematiksel olarak geri besleme döngüsü yaratıyor (dururken +131 px kayma). Ayrıca hedef panı (`_step_goal_pan`) kontrol kilidi ve iptal mekanizmasından yoksun.
   - **Hedef mimari:** Taban takip noktası (`_anchor_pos`) ölü bölge içinde oyuncuyu takip eder; kameranın nihai hedefi `clamp(_anchor_pos + _look_offset, room_bounds)` olur; oyuncu durduğunda `_look_offset` 0'a (veya yön bazlı küçük sabit ofsete) sönümlenir. Hedef panı oyuncu hareket/ölümünde yumuşakça iptal edilir.

5. **Dokunmatik Kontroller: Yürüyen Joystick / Dünya Dokunuşu ve Kılıç-Ruh Kesişi Ayrımı (`hud_controller.gd` — FA2-009, FA2-019):**
   - **Neden baştan yazılmalı:** Sol yarıda joystick ile dünya dokunuşunun aynı parmağı paylaşması, `can_interact()` denetimsiz hedef seçimi ve Kılıç basılı tutarken önce normal saldırı patlatıp +1.5 lanet eklemesi mobil oynanış hissini doğrudan bozuyor.
   - **Hedef mimari:** Parmak sahipliği (pointer ownership) kesin olarak tek tüketiciye atanmalı (joystick vs dünya dokunuşu vs buton); dünya dokunuşu yalnız `can_interact()` doğru olan ve aktif odadaki nesneleri seçmeli; Ruh Kesişi ya kılıçtan ayrı bir beceri düğmesine ya da `button_down` yerine kısa-bırakma / basılı-dolma ayırıcısına bağlanmalı; Dash bekleme göstergesi görünür bir mobil öğeye taşınmalıdır.

6. **Merkezi Ara Sahne / Kilit Yönetimi (`UiGate` — FA2-010, FA2-016, FA2-018, FA2-020):**
   - **Neden baştan yazılmalı:** Tekil `set_cutscene(bool)` bayrağını kapılar, ele geçirilme, final sekansı ve Shilda aynı anda açıp kapatıyor — biri bitince diğerinin aktif kilidini düşürüyor (`AN2-008` bu yüzden tekrar bozuldu). Ayrıca `Layer.ENDING` hiç kullanılmıyor.
   - **Hedef mimari:** `UiGate` üzerinde etiketli/ref-sayımlı kilitler (`acquire_lock(Layer, &"source_id")` / `release_lock(Layer, &"source_id")`) kullanılmalı; duraklatma sırasında oyuncu fiziği silinmek yerine dondurulmalıdır.
