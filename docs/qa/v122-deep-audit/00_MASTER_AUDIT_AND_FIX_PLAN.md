# THE ROOM REMEMBERS v1.22.0 (`1c34fb2`) — Ana Derin Denetim & Dosya-Çakışmasız Düzeltme Planı

- **Belge Rolü:** 11 bağımsız test ajanının (`D1a`, `D1b`, `D2a`, `D2b`, `D3a`, `D3b`, `D4a`, `D4b`, `E1`, `E2`, `E3`) raporlarını birleştiren, çelişkileri gerçek kod / `.tscn` / JSON / PNG / izole headless Godot `4.7.2.stable` testleriyle çözen, yanlış alarmları eleyen tekil baş denetim ve uygulama planı.
- **Hedef Sürüm & Commit:** `THE ROOM REMEMBERS v1.22.0` (`1c34fb2`) · 31 aktif oda (`RoomManager.ROOM_ORDER` = 30 ana yol + `ODA 01A awakening_s_room`) + 16 emekli oda (`RETIRED_ROOM_FALLBACK`).
- **Bağımsız Doğrulama Kanıtları:**
  - İzole headless Godot `4.7.2` betiği (`/tmp/trr_v122_consolidator/verify_runtime.gd`, `TORIMON_TEST=1`, `TORIMON_FRESH=1`)
  - Python piksel/JSON/sahne envanter betikleri (6 bölge `front.png`/`mid.png` alfa taban ölçümleri, 47 `.tscn` & 21 `data/dialogue/*.json` set taraması)
  - Doğrudan görsel inceleme: `assets/cinematics/cs01..cs04.png`, `assets/portraits/portrait_{unknown,x,shilda,noroi_sad}.png` ve kritik canlı oda ekran görüntüleri (`/tmp/trr_v122_shots/rooms/{02,07,11,12,13,15,16,24,28,29,30,31}_*.png`).
- **Salt-Analiz Kısıtı:** Oyun kaynak dosyalarına (`scripts/`, `scenes/`, `data/`, `assets/`, `project.godot`, `PROGRESS.md`) hiçbir değişiklik yapılmamıştır.

---

## 1. Yönetici Özeti & `v1.22.0` Sağlık Karnesi

### 1.1 Genel Sağlık Kararı
- **Kapı/Spawn Omurgası:** **SAĞLAM** — 31/31 aktif oda kayıtlı, 60/60 aktif kapı geçerli aktif odalara bağlanıyor, 0 kırık spawn ve 0 emekli oda kapısı var. 16 emekli odanın ilk `load_game()` yönlendirmesi `16/16` zeminde ve sınır içinde çalışıyor.
- **Yayın Engeli (`P0`) Sayısı:** **7 net doğrulanmış `P0`** — özellikle `ODA 19 · experiment_quarantine` bulmaca/softlock kırığı (`M-P0-01`), emekli oda committed save + Lanet 100 `awakening` boşluk ışınlaması (`M-P0-02`), `UiGate._cutscene_sources` + `fast_travel`/`_run_door_travel` yeni oyun kaçırması (`M-P0-03`), `CoreDefense` + `FinalSequence` yarış/crash (`M-P0-04`), Zaman Çizelgesi 1. dakika tam spoiler sızıntısı (`M-P0-05`), `X` / `1927` üçlü anlatı çelişkisi (`M-P0-06`) ve `"Tek Başıma Çıkacağım"` final çelişkisi (`M-P0-07`).
- **Sistemik Zayıflıklar (`P1`):** Paket B (47→31 oda) daraltmasından kalan **hayalet oda artıkları** (`11/11` ajanın yakaladığı `Mühür: ?-?-?`, yanmayan Uyanış harita mührü, ölü Çekirdek Shilda güven teklifi, toplanamaz 4 hayalet `◇` Nook elması, 2 sahte harita kısayolu, `mirrors_gallery_plate_1` hayalet ipucu), **21/31 odada havada asılı `ParallaxFront` dekorları**, Noroi'nin başını örten `InteractNameLabel` kutuları ve `cs03_subject_14.png` üzerindeki `"|A"` AI imzası.

### 1.2 11 Ajan Raporu Konsolidasyon Karnesi

| Rapor | Ajan / Model | Ham (`P0/P1/P2`) | Toplam Ham | Doğrulanan | Önem Kalibre Edilen | Reddedilen / Ölü-Set | Öne Çıkan Katkı / Düzeltilen Not |
|---|---|---:|---:|---:|---:|---:|---|
| `D1a` | `an1_neon` | `0 / 7 / 4` | 11 | 11 | 0 | 0 | `awakening` `CorpsePlate` ölü kod (`D1a-04`), çukur fizik flushing (`D1a-05`, doğuşta toparlanma nüansı) |
| `D1b` | `an3_neon` | `1 / 7 / 3` | 11 | 11 | 0 | 0 | `experiment_quarantine` `P0` softlock (`D1b-01`), 4 çok-adımlı oda boş ipucu (`D1b-05`), `VineLever`; *not: ODA 01 plaka notu yanlıştı* |
| `D2a` | `an2_neon` | `3 / 8 / 5` | 16 | 16 | 0 | 0 | `_reload_committed` `P0`, pasif oda hayalet çatışma müziği (`D2a-06`), `KeeperController` `get_tree()==null`, `Corpse` yankı iptali, Android `go_back` |
| `D2b` | `an1_neon` | `3 / 10 / 5` | 18 | 18 | 1 (`P1→P2`) | 0 | `UiGate._cutscene_sources` kilidi (`D2b-02`), `decay_weight` geri yürüyüş tuzağı (`D2b-04`), `AudioManager` 4 ObjectDB sızıntısı, 6 audit kör noktası |
| `D3a` | `an3_neon` | `6 / 12 / 6` | 24 | 24 | 2 (`P0→P1`) | 0 | Zaman Çizelgesi spoilerı, `X`/`1927`/Final çelişkisi, `S.'nin Odası` erken meta-spoiler (`D3a-15`), 3. vuruş `"ikinci kez"` (`D3a-17`) |
| `D3b` | `an2_neon` | `7 / 8 / 3` | 18 | 18 | 4 (`P0→P1`) | 0 | `Nisan 1927` vs `17 Haziran 1927` (`D3b-09`), SoulSlash `"sarmaşıkları açar"` yalanı (`D3b-13`), `"gölge ile"` küçük harf hatası |
| `D4a` | `an4_neon` | `3 / 9 / 4` | 16 | 16 | 4 (`3 P0→P1, 1 P2→P1`) | 0 | Mobil `_chooser`×`btn_interact` çakışması (`D4a-03`), boş duvar saatleri (`D4a-04`), `InteractGlow` kör noktası; *not: 4 aktif Nook varsayımı yanlıştı (gerçek=0)* |
| `D4b` | `an1_carbon` | `0 / 10 / 4` | 14 | 14 | 1 (`P1→P2`, sentetik) | 0 | `cs03_subject_14.png` `"|A"` imzası (`D4b-07`), `core/front.png` + `31_core` gökyüzü zincirleri, `SaveCard` 269 px taşması; *not: `7-?-?` yerine `?-?-?`; `D4b-09` sentetik 4 seçenek (`P1→P2`)* |
| `E1` | `an1_opus` | `0 / 1 / 1` | 2 | 2 | 2 (`P1→P0, P2→P1`) | 0 | `_reload_committed` 3 emekli oda doğrulaması; çukur ölümünde doğuş sonrası toparlanma kanıtı (`E1-02`) |
| `E2` | `an2_opus` | `3 / 7 / 11` | 21 | 13 | 3 | **8** | `decay_greenhouse.json:8` erken çözüm sızıntısı (`E2-02`), `experiment_cells.tscn:17` 1927 çelişkisi (`E2-11`); *8 bulgu emekli `memory_shrine.gd` veya çağrılmayan ölü JSON setlerinden* |
| `E3` | `an3_opus` | `0 / 3 / 0` | 3 | 3 | 0 | 0 | `journal_ui.gd:484` ölü `"Ağırlık"` izi (`awakening_door_opened`), `prep_status` ve `mirrors_gallery_plate_1` kesin çapraz teyidi |
| **TOPLAM** | **11 Rapor** | **`26 / 82 / 46`** | **154** | **146** | **17** | **8** | **Birleştirilmiş Net Toplam: `7 P0` · `26 P1` · `18 P2` = `51` eyleme geçirilebilir bulgu (`146 + 8 = 154`)** |

---

## 2. Doğrulanmış `P0` Kritik Hatalar (`M-P0-01` .. `M-P0-07`)

### `M-P0-01` · `[P0]` · `SOFTLOCK` / `MANTIK` — `ODA 19 · experiment_quarantine`: Kırık Bulmaca Mekaniği & Efektif Kampanya Softlock'u
- **Kaynak Ajanlar & Teyit:** `D1b-01` (`1/2` oda ajanı — `D1a` kaçırdı; **baş denetçi canlı Godot fizik testiyle `P0` kesin doğrulandı**)
- **Konum:**
  - `scenes/rooms/experiment_quarantine.tscn:60-80` (`Sign`, `Cloud`, `BodyMark`)
  - `scripts/world/curse_cloud.gd:6-8, 51-55`
  - `scripts/autoload/curse_manager.gd:3, 21, 89-90, 123-216`
  - `scripts/autoload/soul_manager.gd:14, 22-26`
  - `scripts/autoload/puzzle_manager.gd:510-514`
  - `scripts/story/campaign_objectives.gd:32`
- **Kök Neden:**
  1. `experiment_quarantine.tscn` içindeki `Cloud` (`x = 480..840`, genişlik `360 px`, `curse_per_second = 50.0`) önünde **hiçbir `BloodThorn` veya ölümcül tuzak yoktur** (aynı mekaniği kullanan `core_threshold.tscn:137-149`'da `CloudThornA` varken burada unutulmuştur). Gölge Atılması (`ability_shadow_dash`) ise 5 oda sonra `ODA 24 · mirrors_shrine`'da açılır.
  2. Oda tabelası (`"Bedenini kalkan yap"`), HUD hedefi (`"Sisi bedeninle aş; raftaki raporu al."`) ve Günlük 3/3 çözümü (`"Sise gir, lanetten öl; cesedin yanından geçip rafa zıpla."`) oyuncuya siste ölmesini söyler. Ancak `CurseManager` v3 `curse >= 100` olunca **ölüm değil Ele Geçirilme (`_begin_possession`)** başlatır: **0 ceset bırakır** ve laneti `POSSESSION_SAFE_CURSE = 50.0`'a sabitler.
  3. 31 aktif odanın hiçbirinde lanet sıfırlayan `memory_seal_point` yoktur. Oyuncu odadaki 3 opsiyonel ruhu temizlediğinde (`soul_manager.gd:14` isteğe bağlı ilan eder) odada ölebileceği tek kaynak da kalıcı olarak silinir.
- **Bağımsız Canlı Godot Yeniden Üretim Kanıtı (`/tmp/trr_v122_consolidator/verify_runtime.gd`):**
  ```text
  [TEST3_QUAR_NODES] has_thorn=false has_hazard=false cloud_pos=(660.0, 288.0) cloud_size=(360.0, 150.0) cloud_cps=50.0 safe_r=120.0 has_shadow_dash=false
  [TEST3_QUAR_SOULS_CLEARED] remaining_enemies=0
  [TEST3A_CROSS] start_curse=0.0  dash=false dashes_used=0 crossed=false poss=true  max_x=823.5 end_curse=100.0
  [TEST3A_CROSS] start_curse=0.0  dash=true  dashes_used=3 crossed=true  poss=false max_x=857.4 end_curse=96.5
  [TEST3A_CROSS] start_curse=10.0 dash=true  dashes_used=3 crossed=false poss=true  max_x=831.1 end_curse=100.0
  [TEST3A_CROSS] start_curse=50.0 dash=true  dashes_used=2 crossed=false poss=true  max_x=675.3 end_curse=100.0
  [TEST3B_STAND_CLOUD] possessing=true corpses_before=0 corpses_after=0
  ```
  *(Çelişki çözümü: `start_curse = 0.0` ile kare-kusursuz 3× dash `96.5` lanetle 0.07 sn payla kıl payı geçebiliyor; ancak normal koşu `curse = 0`'da bile %100 başarısız, `start_curse >= 4.0` veya tek bir ele geçirilme sonrası `50.0` lanette dash dâhil **%100 başarısız** ve odanın anlatılan mekaniği tamamen çalışmıyor → kesin `P0`.)*
- **Kesin Düzeltme Tarifi:** `core_threshold.tscn:137-149` desenini uygula: `experiment_quarantine.tscn`'de bulutun soluna (`position = Vector2(440, 290)`, `anchor_x = 660.0`, `anchor_y = 288.0`, `hold_corpse = true`, `hold_id = &"quarantine_cloud_corpse"`) bir `BloodThorn` ekle; `Cloud.safe_radius = 185.0` yap (360 px bulutu tek cesetle temiz açılsın); `Sign` ve `puzzle_manager.gd:510-514` (`experiment_quarantine_done`) metnini *"Bulutun başındaki kan dikenine iki kez dokun; cesedin sisi emer, yanından geçip rafa zıpla."* olarak güncelle. *(Bkz. Karar 1.)*

---

### `M-P0-02` · `[P0]` · `HAYALET-ODA` / `SOFTLOCK` — `CurseManager._reload_committed()` Emekli Odalı v1.21.2 Committed Kaydında Oyuncuyu `awakening`'e & Sınır Dışı Boşluğa Atıyor
- **Kaynak Ajanlar & Teyit:** `D2a-01`, `D2b-01`, `E1-01` (**`3/3` bağımsız doğrulama**)
- **Konum:** `scripts/autoload/curse_manager.gd:177-216` (`_reload_committed`), `scripts/autoload/save_manager.gd:535-563` (`_migrate_retired_rooms`)
- **Kök Neden:** `SaveManager._migrate_retired_rooms()` eski v1.21.2 kaydını yalnız bellekte ve `_resume.json`'da göç ettirir; diskteki committed `torimon_save.json` emekli oda adını (`core_ascent`, `awakening_crypt`, `library_reading_cell` vb.) ve ham eski koordinatı korur. Oyuncu yeni bir Hafıza Mührü kaydetmeden lanet 100'e ulaşırsa `_reload_committed()` diski ham okur (satır 178), `RoomManager.resolve_room_id(room)` çağırmaz (satır 189–191 `not has_room(room)` → `&"awakening"`), ancak satır 193–194 eski emekli odanın ham `checkpoint` koordinatını (`x=1380` veya `x=2400`) `awakening` (`0..1280`) içine uygular → oyuncu sınır dışı boşluğa düşüp ölür (`deaths` artar!) veya çözülmemiş `DoorGate (x=1090)` arkasına sıkışır.
- **Yeniden Üretim Kanıtı:**
  - `D2a`: `core_ascent (x=2400)` → `active=awakening pos=(2400.0, 428.25) in_bounds=false deaths=13`
  - `D2b`: `core_ascent (x=1380)` → `active=awakening pos=(1380.0, 295.0) out_of_bounds=true`; `awakening_crypt (x=1180)` → `spawned_behind_locked_gate=true`
  - `E1`: `library_reading_cell` / `core_ascent` / `experiment_core_conduit` `3/3` → `awakening (700, 288)`
- **Kesin Düzeltme Tarifi:**
  1. `curse_manager.gd:189-195`: `var was_retired := RoomManager.is_retired_room(room); room = RoomManager.resolve_room_id(room)`; `not RoomManager.has_room(room)` ise fallback bayrağı yakıp `&"awakening"` seç.
  2. `was_retired` / fallback olduysa veya `cp` hedef odanın `RoomManager.get_room_bounds(room).grow(-16.0)` dışındaysa `pos = RoomManager.get_room_default_checkpoint(room)` kullan.
  3. `save_manager.gd`: `_migrate_retired_rooms()` göç uyguladıysa ilk güvenli `apply_initial_room` sonrasında committed dosyayı da güncel `room`/`checkpoint` ile senkronize et.

---

### `M-P0-03` · `[P0]` · `AKIŞ` / `SOFTLOCK` — `UiGate._cutscene_sources` Sıfırlanmıyor & `RoomManager` Geçiş Coroutine'leri Yeni Oyunu Kaçırıyor / Ölen Oyuncuyu Sürüklüyor
- **Kaynak Ajanlar & Teyit:** `D2a-02`, `D2b-02`, `D2b-12` (**`3/3`**, baş denetçi canlı Godot doğrulaması)
- **Konum:**
  - `scripts/autoload/save_manager.gd:105` (`reset_all_runtime_state`)
  - `scripts/autoload/ui_gate.gd:104-126` (`set_cutscene` vs `_cutscene_sources`)
  - `scripts/autoload/room_manager.gd:266-338` (`_run_door_travel`), `398-438` (`fast_travel`), `710-712` (`reset_registry`)
- **Kök Neden:**
  1. `SaveManager.reset_all_runtime_state()` satır 105'te `UiGate.set_cutscene(false)` çağırır; ancak bu yalnız `&"legacy"` anahtarını siler, `_cutscene_sources` içindeki `&"fast_travel"` ve `&"cinematic_overlay"` kilitlerini bırakır → yeni oyunda kalıcı hareket/input kilidi.
  2. `RoomManager` autoload olduğu için `new_game()` / `return_to_title()` sahneyi yenilediğinde uçuştaki `fast_travel()` ve `_run_door_travel()` coroutine + `tree.create_tween()` nesneleri iptal edilmez; ~0.2–0.4 sn sonra uyanıp yeni oyunu eski hedef odaya (`awakening_balcony`, `decay_vines`, `library_hall`) ışınlar ve freed `player` ile `CallbackTweener: _end_walk` C++ motor hatası fırlatır.
  3. `_run_door_travel()` yürüyüş tween'i sırasında `DeathManager.death_started` / `CurseManager.possession_started` / `cinematic_overlay` dinlemediği için ölen oyuncuyu `DYING` sırasında sürükleyip ışınlayabilir veya sinematik altında oda değiştirebilir.
- **Bağımsız Canlı Kanıt (`/tmp/trr_v122_consolidator/verify_runtime.gd` + `D2a`/`D2b`):**
  ```text
  [TEST7_UIGATE] before reset is_cutscene=true sources={ &"fast_travel": true, &"cinematic_overlay": true }
  [TEST7_UIGATE] after reset  is_cutscene=true sources={ &"fast_travel": true, &"cinematic_overlay": true }
  ```
  - `D2a M3`: `ERROR: Error calling method from CallbackTweener: 'GDScript::_end_walk'` + `active=awakening_balcony`
  - `D2b`: `room_hijacked_to=decay_vines`, `DOOR_TWEEN_DRAGS_DYING x_after_100ms=568.2 final_room=decay_vines`
- **Kesin Düzeltme Tarifi:**
  1. `ui_gate.gd`: `func clear_all_cutscenes() -> void: _cutscene_sources.clear(); _emit()` ekle ve `save_manager.gd:105`'te bunu çağır.
  2. `room_manager.gd`: `var _travel_gen: int = 0` ve aktif tween/fade referansları tut; `reset_registry()` içinde `_travel_gen += 1`, aktif tween `.kill()`, `FastTravelFade`/`DoorFade` `queue_free()`, `UiGate.pop_cutscene(FAST_TRAVEL_CUTSCENE)`, `DoorScript.reset_transition_lock()` yap.
  3. Hem `_run_door_travel()` hem `fast_travel()` içinde her `await` sonrası `if gen != _travel_gen:` kontrolü ekle; `DeathManager.death_started` / `CurseManager.possession_started` geldiğinde aktif tween'i anında kes; `_end_walk` callback'ine `WeakRef` ver; satır 309'a ölüm sayacı değişimi ve `UiGate.is_cutscene()` (yalnız kendi `FAST_TRAVEL_CUTSCENE` hariç) ekle.

---

### `M-P0-04` · `[P0]` · `DEBUG` / `MANTIK` — `CoreDefense._chain_ending()` Ölüm/Ele Geçirme İptalinde Finali Başlatıyor + `FinalSequence` Sahne Kapanınca Crash & RID/ObjectDB Sızıntısı
- **Kaynak Ajanlar & Teyit:** `D2a-03`, `D2b-03` (**`2/2`**, kod doğrudan doğrulandı)
- **Konum:** `scripts/world/core_defense.gd:222-235`, `scripts/autoload/ending_manager.gd:71-92`, `scripts/story/final_sequence.gd:61-95, 199, 232, 675-692`
- **Kök Neden:**
  1. `core_defense.gd:224` `await DialogueManager.dialogue_finished` dönüşünü (`ok: bool`) ve `DeathManager.is_dying` / `CurseManager.possessing` durumlarını kontrol etmez; `EndingManager.trigger()` de bu kontrolleri yapmaz. Son gölge anında ölüm veya Lanet 100 ele geçirme `DialogueManager.clear()` → `dialogue_finished(false)` yaydığında ölüm/ele geçirme üstüne `Ending.PART_ONE` başlar.
  2. `FinalSequence` (`RefCounted`) nesil sayacı veya `is_instance_valid(_scene)` kontrolü taşımadan `await _wait()`/`_say()` yürütür; sahne yeniden yüklendiğinde freed `_scene.add_child(_bonds)` (`final_sequence.gd:199`) ve `_scene.add_child(exit_light)` (`:232`) satırlarında crash verir, 1 `CanvasItem` RID + 1 `ObjectDB` örneği sızdırır.
- **Yeniden Üretim Kanıtı (`D2a` S5 / `D2b` Suite 3):**
  ```text
  SCRIPT ERROR: Cannot call method 'add_child' on a previously freed instance.
            at: FinalSequence._seal_break (res://scripts/story/final_sequence.gd:199)
  WARNING: 1 RID of type "CanvasItem" was leaked.
  WARNING: 1 ObjectDB instance was leaked at exit.
  ```
- **Kesin Düzeltme Tarifi:**
  1. `core_defense.gd:223-234`: `var ok: bool = await DialogueManager.dialogue_finished`; `if not ok or DeathManager.is_dying or CurseManager.possessing: return`.
  2. `ending_manager.gd:72`: `if _locked or ending == Ending.NONE or DeathManager.is_dying or CurseManager.possessing: return`.
  3. `final_sequence.gd`: statik `_run_gen: int` ekle (`EndingManager.reset_for_smoke()` / `SaveManager.reset_all_runtime_state()` artırsın); `_aborted(gen)` yardımcısını her `await` dönüşünde ve `_seal_break` / `_exit_door_opens` / `_x_enters` başında kontrol et; iptalde `is_running = false` yapıp temiz çık.

---

### `M-P0-05` · `[P0]` · `MANTIK` / `HİKÂYE` — Günlük Zaman Çizelgesi Kilitli Tüm Hikâye Spoilerlarını 1. Dakikada Ekrana Basıyor
- **Kaynak Ajanlar & Teyit:** `D3a-02`, `D3b-02`, `D2a-12`, `D2b-10` (**`4/4`**, kod doğrudan doğrulandı)
- **Konum:** `scripts/ui/journal_ui.gd:351-356`, `scripts/autoload/game_state.gd:527-545`
- **Kök Neden:**
  1. `GameState.get_timeline_entries()` kilitli dönemler (`1921`, `1927`, `1995`) için `"unlocked": false` ama dolu `title` ve `body` döndürür (`"Denek 14: Noroi — Göğsüne bir kıymık yerleştirildi; ölüm onu her seferinde geri getirecekti."`).
  2. `journal_ui.gd:355-356` ise `if not unlocked:` dalında `blocks.append("[b]%s[/b]\n%s" % [head if head != "" else "???", txt if txt != "" else "Henüz açılmadı."])` yazar — `txt` hiç boş olmadığı için **ODA 01 Uyanış'ta Günlük açıldığı an oyunun bütün büyük sırları spoiler olur**.
  3. Ek kusurlar: `game_state.gd:532` 1921 kilidi emekli `_visited("library_reading_cell")` kullanır (göç sonrası kilidi kapatır); `:538` 1927 kilidi `pocket_watch_seen` içerdiğinden ODA 01'de saate bakınca `"17 Haziran, 03:14 — Mühür Gecesi"` hemen açılır; `:544` 1995 kilidi kıymık bilgisini finalden önce ifşa eder.
- **Kesin Düzeltme Tarifi:**
  1. `journal_ui.gd:355-356`: `if not unlocked:` dalını `blocks.append("[b]%s · ???[/b]\nHenüz açılmadı." % (yr if yr != "" else "???"))` yap (`ttl` ve `txt` kesinlikle basılmasın).
  2. `game_state.gd:532`: `_visited("library_reading_cell")` → `_visited("library_forbidden_wing")` (veya yalnız `diary > 0 or has_story_flag(&"shilda_past_discovered")`).
  3. `game_state.gd:538,543-544`: 1927 kilidinden `pocket_watch_seen` çıkarılsın (`_visited("library_clockroom") or _visited("mirrors_1927")`); 1995 kilidi `_visited("experiment_intake")` sonrası açılsın ve gövdesindeki kıymık işlevi final öncesi aşırı spoiler vermeden yazılsın.

---

### `M-P0-06` · `[P0]` · `MANTIK` / `HİKÂYE` — Kurucu `X` Erken İfşası, `cs04_night_1927` Sıra Kırığı ve Final (`final_sequence.gd`) Üçlü Anlatı Çelişkisi
- **Kaynak Ajanlar & Teyit:** `D3a-03`, `D3a-04`, `D3b-03`, `D3b-12`, `E2-10` (**`5/5`**, tüm satırlar doğrudan doğrulandı)
- **Konum:**
  - `data/dialogue/experiment_intake.json:7, 13-16` & `scenes/rooms/experiment_intake.tscn:71`
  - `scenes/rooms/mirrors_1927.tscn:22-25` & `scripts/ui/cinematic_overlay.gd:44-50`
  - `data/dialogue/mirrors_1927.json:10-17`
  - `scripts/story/final_sequence.gd:107-112, 124-127`
- **Kök Neden:**
  1. **9 oda erken `X` ifşası:** `experiment_intake.json:14` ve `experiment_intake.tscn:71`'de Noroi hiçbir yerde `X` imzası görmemişken `"X onu bana geri vereceği vaadiyle bu belgeyi imzalattı."` der; 9 oda sonra `mirrors_1927.json:12`'de aynı Noroi `"X. Yetki kaydındaki kazınmış imza da bu muydu?"` diye ilk kez sorar.
  2. **Kıymık çelişkisi:** `experiment_intake.json:16`'da Shilda `"Sahte bir vaatle seni içeri alıp kıymığı taktılar."` (ve `cs03_subject_14`: `"Göğsündeki kıymık seni ölümden geri çekiyor..."`) diyerek kıymığı bildiği hâlde, Finalde (`final_sequence.gd:124`) X kıymığı çekince `"Ona ne yaptınız?"` diye şaşırır.
  3. **`cs04_night_1927` sıra & kaza çelişkisi:** `mirrors_1927.tscn:23-25`, `cs04_night_1927` sinematiğini (`"17 Haziran 1927, 03:14. Bu bir kaza değildi. Kurucu X kapıyı dışarıdan kilitledi"`) diyalogdan **ÖNCE** oynatarak hemen 1 sn sonraki `mirrors_1927.json` keşif anını boşa düşürür; üstelik Shilda `mirrors_1927.json:17`'de `"…Biliyorum. Şimdi biliyorum."` dedikten 5 oda sonra Finalde (`final_sequence.gd:107`) hâlâ `"O gün bir kaza değil miydi?"` diye sorar.
- **Kesin Düzeltme Tarifi:**
  1. `experiment_intake.json:14` ve `experiment_intake.tscn:71`'de `"X"` → `"Kurucu"` (ve `:16` Shilda'nın kıymık bilgisini sil / `:7` `"Ek işlem: göğüs, sol"` yap).
  2. `mirrors_1927.tscn:22-25`: `cs04_night_1927` sinematiğini `await super.on_interact(by)` **SONRASINA** taşı (`is_inside_tree()` ve ölüm/ele geçirme kontrolüyle).
  3. `cinematic_overlay.gd:48-49`: `"17 Haziran 1927, 03:14. Saatler durdu."` / `"Kapı dışarıdan kilitlendi; camın ardındaki siluet arkasına bakmadan yürüdü."`
  4. `final_sequence.gd:107`: `"Bizi içeride kasten mi bıraktınız? Kurtarmaya hiç gelmediniz mi?"` ve `:124`: `"Göğsündeki kıymığı aldınız… Onu ayakta tutan oydu!"` *(Bkz. Karar 4.)*

---

### `M-P0-07` · `[P0]` · `MANTIK` / `AKIŞ` — `"Tek Başıma Çıkacağım"` (`final_choice_together = false`) Seçiminin Final Sahnesi ve `"apart"` Replikleriyle Çelişmesi
- **Kaynak Ajanlar & Teyit:** `D3a-06`, `D3b-04` (**`2/2`**, kod doğrudan doğrulandı)
- **Konum:** `scenes/rooms/core_bloom_garden.tscn:61-62, 131-134`, `scripts/story/final_sequence.gd:83-89, 146-152, 181-188, 391-426`
- **Kök Neden:** Oyuncu bahçede açıkça `"Buradan tek başıma çıkacağım."` (`final_choice_together = false`) seçmesine rağmen `final_sequence.gd:187` Shilda'yı Noroi'nin **70 px yanına** koyar, açılış diyaloğu (`"Gidelim."`) değişmez, `_portal_leave()` yalnız X'i portala sokar; **Shilda hâlâ ekranın ortasında Noroi'nin 70 px yanında dururken** Noroi satır 150'de birden `"Shilda öte yanda kaldı. Kapılar açılmadan ona ulaşamam. Kalkıyorum. Onu bulacağım."` der (ne bir kapı kapandı ne Shilda bir yere gitti, üstelik ayrılmayı Noroi kendi seçti!).
- **Kesin Düzeltme Tarifi:** `last_run["variant"] == "apart"` dalında: (a) açılış satır 87 `"Gidelim."` yerine `"Kapı açıldı."`, (b) `_portal_leave()` sonrası Shilda'yı açık çıkış kapısına doğru yürütüp uzaklaştır (`play_disappear()` veya sağ çıkış ışığına yürüyüş) ve (c) satır 149–151 repliklerini bahçe seçimiyle tutarlı kıl: `"Göğsümdeki sıcaklık gitti. Bir daha düşersem kalkamayabilirim."` / `"Ayrı yürümeyi ben seçtim; Shilda açık kapıdan çıkıp gitti."` / `"Kalkıyorum. Diğer kapıların ardındakini tek başıma da olsa bulacağım."`

---

## 3. Doğrulanmış `P1` Önemli Bulgular (`M-P1-01` .. `M-P1-26`)

### Kategori A — Emekli / Hayalet Oda Artıkları (`HAYALET-ODA`)

#### `M-P1-01` · Emekli `awakening_memory_code` (7-2-5) & `awakening_crypt` ("Mahzen") Kalıntıları: Kalıcı `Mühür: ?-?-?`, Dolmayan Uyanış Harita Mührü, Ölü Çekirdek Güven Teklifi & Ölü `"Ağırlık"` İzi
- **Kaynak & Teyit:** `D1a-02`, `D1b-02`, `D2b-09`, `D2b-10`, `D3a-01`, `D3b-01`, `D3b-07`, `D4a-01`, `D4b-01`, `E3-F02`, `E3-F03` (**`11/11` tam uzlaşı!** + baş denetçi canlı Godot testi)
- **Konum:** `scripts/ui/journal_ui.gd:484-493`, `scripts/ui/journal_map.gd:13`, `scripts/autoload/ending_manager.gd:33-34`, `scripts/keeper/keeper_controller.gd:748-760`, `scripts/autoload/puzzle_manager.gd:325-329`
- **Kök Neden & Kanıt:**
  1. `awakening_seal` (7-2-5 kilidi) ve `awakening_crypt` ("Mahzen") emekli 16 odadır; canlı testimizde `awakening_balcony/Telescope` `lore_id=&"balcony_view"` kullandığı için `"7"` hanesini bile vermez (`has_digit_7_after=false`). Buna karşın `journal_ui.gd:489-493` her yeni oyuncuya koşulsuz `"Mühür: ?-?-? — İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` gösterir.
  2. `journal_ui.gd:484` `"Ağırlık"` izi `awakening_door_opened` (`awakening_weight`) bekler; aktif `awakening.tscn` `awakening_corpse_plate` çözdüğü için yeni oyunda hiç görünmez.
  3. `journal_map.gd:13` Uyanış bölge mührü `&"awakening_memory_code"` bekler → %100 tamamlanmış oyunda 6 bölgeden 5'i dolarken Uyanış mührü kalıcı sönük kalır.
  4. `ending_manager.gd:33-34` `prep_status()` emekli `awakening_weight` + `awakening_memory_code` okur → `keeper_controller.gd:749-760` Çekirdek güven teklifi sahnesi (`"Bana… güvenebilir misin?"` + `+1 vigil_trust` + `Mode.INTIMACY`) tüm yeni v1.22.0 oyunlarında **%100 ölü içeriktir**.
- **Düzeltme Tarifi:** `journal_ui.gd:489-493` yalnız eski göç kayıtlarında (`seal_solved` veya herhangi bir hane kayıtlıysa) gösterilsin; `:484` `awakening_door_opened or PuzzleManager.is_solved(&"awakening_corpse_plate")` olsun; `journal_map.gd:13` `{"id": "awakening", "seal": &"awakening_vigil", "seal_alt": &"awakening_memory_code"}` yapılsın; `ending_manager.gd:33-34` `weight` → `awakening_corpse_plate or awakening_weight`, `code` → `awakening_passage_rings or awakening_memory_code` yapılsın; `puzzle_manager.gd:325-329` yetim ipucu temizlensin.

#### `M-P1-02` · `ODA 21 · mirrors_gallery`: Silinmiş `mirrors_gallery_plate_1` Yüzünden Günlük & Ölüm İpucunun Oyuncuyu Olmayan Sol Plakaya Yönlendirmesi
- **Kaynak & Teyit:** `D1a-01`, `D1b-03`, `D3a-05`, `D3b-05`, `E3-F01` (**`5/5`**)
- **Konum:** `scripts/autoload/puzzle_manager.gd:395-399, 590`, `scenes/rooms/mirrors_gallery.tscn:118-167`, `scripts/story/campaign_objectives.gd:34`
- **Kök Neden:** Sahnede `Plate1` yoktur (yalnız ortada `GallerySeal`/`plate_2` ve sağda `Plate3`/`plate_3` vardır; `plate_1` ancak `PathGate` açılınca `also_solve` ile kapanır). `ROOM_PUZZLES["mirrors_gallery"]` ilk sırada `&"mirrors_gallery_plate_1"` tuttuğu için Günlük ve ölüm yardımı tüm oda boyunca *"Taşı sola it"* diyerek oyuncuyu doğrudan yanıltır; HUD da çoğul *"Taşı plakalara taşı"* der.
- **Düzeltme Tarifi:** `puzzle_manager.gd:590` → `[&"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"]`; `HINTS["mirrors_gallery_plate_1"]` kaldırılsın; `campaign_objectives.gd:34` → `"Ortadaki mührü ruhla kes; taşı sağdaki plakaya it."`

#### `M-P1-03` · Kaldırılmış `NookRecord` Hayalet Elmasları (`◇`), `room_transition.gd` KeyError Riski ve 2 Sahte Altın Harita Kısayolu
- **Kaynak & Teyit:** `D1a-03`, `D1b-06`, `D2a-11`, `D2b-10`, `D3a-10`, `D3b-07`, `D4a-01`, `D4b-02` (**`8/8`**, baş denetçi taraması: 31 aktif odada **`0` `NookRecord` düğümü**)
- **Konum:** `scripts/world/nook_record.gd:5-11`, `scripts/ui/journal_map.gd:24-27, 481, 512-516`, `scripts/ui/journal_ui.gd:410`, `scripts/world/room_transition.gd:22-31, 295`, `scenes/rooms/decay_shilda_wall.tscn:35`, `scripts/world/vine_puzzle_lever.gd:24-39`
- **Kök Neden:**
  1. Aktif 31 odada `0` `NookRecord` düğümü olmasına rağmen `ROOM_NOOKS` (4 emekli + 4 aktif oda) dolu olduğu için Harita `awakening_balcony`, `library_hall`, `library_forbidden_wing`, `experiment_cells` üstüne **asla toplanamayan 4 altın `◇`** çizer ve Günlük `"Kayıtlar 0/8"` gösterir.
  2. `room_transition.gd:295` `ROOM_TITLES[NOOK_ROOMS[id]]` emekli 4 oda anahtarını doğrudan indeksler → `KeyError` crash riski.
  3. `decay_shilda_wall.tscn:35` duvar yıkılınca `shortcut_decay_crypt` yazarak Haritada olmayan `Çürüme ↔ Uyanış` kısayolu çizer; `decay_vines`'ta sarmaşık yandıktan sonra bile `VineLever (x=776)` etkileşilebilir kalarak `decay_vine_shortcut` ile olmayan `Çürüme ↔ Kütüphane` kısayolu çizer.
- **Düzeltme Tarifi:** `NookRecord.ROOM_NOOKS` boşaltılsın, `journal_map.gd:481,512-516` elmas çizimi ve `journal_ui.gd:410` `Kayıtlar 0/8` sayacı kaldırılsın; `room_transition.gd:22-31,295` temizlenip `.get()` ile korunsun; `journal_map.gd:24-27` sahte `SHORTCUT_LINKS` + `decay_shilda_wall.tscn:35` `shortcut_flag` temizlensin; `vine_puzzle_lever.gd` `decay_vines` çözüldüğünde pasifleştirilsin.

#### `M-P1-04` · 47→31 Save Göçü Açıkları: Emekli Cesetlerin `MAX_CORPSES=3` Kotasını Yutması, `S_DIARY` Çift Sayımı, `decay_weight` Geri Yürüyüş Tuzağı & Karma Checkpoint
- **Kaynak & Teyit:** `D2a-09`, `D2b-04`, `D2b-05`, `D2b-11`, `D3a-16` (**`5/5`**, kod doğrudan doğrulandı)
- **Konum:** `scripts/autoload/save_manager.gd:535-563, 593-606`, `scripts/autoload/game_state.gd:18, 481-507`, `scenes/rooms/decay_weight.tscn:187-196`
- **Kök Neden:**
  1. `_migrate_retired_rooms()` emekli odalardaki `world_memory_state["corpses"]` ve `["traces"]` kayıtlarını taşımaz; emekli odada `anchored=true` kalan cesetler `MAX_CORPSES=3` yuvasını kalıcı doldurup aktif odadaki cesedi sildirir.
  2. `GameState._s_diary_pages()` eski `memory_uyanis..memory_aynalar` bulmacalarını ham adıyla `s_diary_pages`'e ekler; aktif `SDiary1..5` düğümleri `"s_diary_1..5"` eklediği için aynı sayfalar 2 kez sayılır (`2/5 → 4/5`).
  3. `decay_cistern` → `decay_weight` göçünde veya `decay_greenhouse`'tan geri dönüşte `decay_weight` çözülü değilse `PathGate (x=740)` kapalıdır, hem taş (`x=340`) hem diken (`x=640`) kapının solunda kaldığı için sağdan gelen oyuncu yürüyerek çıkamaz.
  4. Aktif `room` + emekli `checkpoint_room` karma kaydında `checkpoint` koordinatı sıfırlanmaz ve `apply_initial_room` `checkpoint_room`'u aktif odayla ezer.
- **Düzeltme Tarifi:** `_migrate_retired_rooms()` emekli odadaki cesetleri izlere (`resolve_room_id`) dönüştürsün; `S_DIARY_LEGACY_MAP` ile `memory_*` → kanonik `s_diary_1..5` tekilleştirilsin; `_LATE_ROOM_SOLVED`'a `["decay_weight", ["decay_weight_latch", "decay_weight_corpse"]]` eklensin; `checkpoint_room` göçü için ayrı `retired_checkpoint_migrated` bayrağı ve hedef oda varsayılan checkpoint'i kullanılsın.

---

### Kategori B — Kod, Mekanik, Fizik, Save & Ses (`MANTIK/DEBUG`)

#### `M-P1-05` · `CinematicOverlay` Yaşam Döngüsü, `UiGate` Yarışı, Android Geri Jesti, Grace Sızıntısı ve Ölüm Çakışması
- **Kaynak & Teyit:** `D2a-04`, `D2a-05`, `D2b-06` (**`2/2`**, kod doğrudan doğrulandı)
- **Konum:** `scripts/ui/cinematic_overlay.gd:9, 102-110, 174-205, 366, 522-583`, `scripts/autoload/death_manager.gd:119`, `scripts/ui/hud_controller.gd:639`, `scripts/autoload/mobile_input_manager.gd:185-194`
- **Kök Neden:** (1) Tüm örnekler aynı `GATE_SOURCE := &"cinematic_overlay"` anahtarını kullanır ve `play_once()` `if` (döngü değil) bekler → eşzamanlı 2 overlay'de ilk kapanan `UiGate`'i erken açar; (2) `_exit_tree()` `finished.emit()` yapmaz → sahne değişiminde bekleyen coroutine sonsuz askıda kalır; (3) `root.go_back_requested` dinlenmez → Android geri jesti sinematiği atlayamaz; (4) `_elapsed < SKIP_GRACE_SEC` iken `_input()` olayı tüketmeden döner (altta sızıntı) ve `_skip_button.pressed` grace kontrolünü atlayıp fade-in tween ile çakışır; (5) `DeathManager.request_death()` `UiGate.is_cutscene()` kontrol etmez ve ölüm `Layer.DEATH (5)` döndürdüğü için `hud_controller.gd:639` sinematik altında HUD'u geri açar.
- **Düzeltme Tarifi:** Benzersiz gate anahtarı (`"cinematic_%d" % get_instance_id()`), `play_once` `while` döngüsü, `_exit_tree()` içinde `_emitted_finished` guard'lı `finished.emit()`, `root.go_back_requested` + `DeathManager.death_started` + `CurseManager.possession_started` bağlantıları, grace sırasında `set_input_as_handled()` + `_skip_button` grace kontrolü + `_fade_tween.kill()`, `death_manager.gd:119` ve `hud_controller.gd:639` cutscene koruması.

#### `M-P1-06` · Pasif Odadan Hayalet Çatışma Müziği (`SoulEnemy.is_engaged`) + `AudioManager.shutdown_for_quit()` `_combat_player` Sızıntısı
- **Kaynak & Teyit:** `D2a-06`, `D2b-08` (**`2/2`**, baş denetçi canlı Godot doğrulaması)
- **Konum:** `scripts/world/soul_enemy.gd:246-255`, `scripts/autoload/audio_manager.gd:241-259, 942-969`
- **Kök Neden & Kanıt:**
  1. Tüm 31 oda aynı sahne ağacında üst üste durur; `SoulEnemy.is_engaged()` `is_visible_in_tree()` kontrolü yapmaz. Canlı testimiz: `[TEST5_GHOST_COMBAT] room=decay_garden engaged=[[&"Soul_library_hall_crawler", false, (329.3667, 284.25)]]`. `library_hall` / `experiment_authority` / `experiment_quarantine` düşmanları öldürülmeden çıkılırsa huzurlu odalarda aynı X konumunda çatışma müziği çalar.
  2. `AudioManager.shutdown_for_quit()` `_combat_player`, `_combat_tween` ve `_duck_tween`'i durdurmayı unutmuş → çıkışta `combat_layer.ogg` çalmaya devam eder, **4 ObjectDB örneği + 1 Ogg kaynağı sızar**.
- **Düzeltme Tarifi:** `soul_enemy.gd:247` → `if _dead or not is_inside_tree() or not is_visible_in_tree(): return false`; `audio_manager.gd:950-968` içinde `_combat_music = false`, `_combat_tween`/`_duck_tween` `.kill()`, `players.append(_combat_player)`.

#### `M-P1-07` · `ODA 01 · awakening`: Dalga 2A Canlı Plaka Onboarding İpucu %100 Ölü Kod
- **Kaynak & Teyit:** `D1a-04` (tek ajan `P1` — **baş denetçi canlı Godot testiyle doğrulandı; `D1b` tablo notunu çürüttü**)
- **Konum:** `scripts/story/awakening_room.gd:13-32`, `scenes/rooms/awakening.tscn:182-186`, `scripts/world/pressure_plate.gd:24-27`
- **Kök Neden & Canlı Kanıt:** `CorpsePlate.accept_player == false` olduğundan `pressure_plate.gd:25` `collision_mask = 1 | 64 = 65` yapar (oyuncu katmanı `2` hariç). Canlı çıktı: `[TEST1_AWAKENING_PLATE] mask=65 accept_player=false` → `after_step dialogue_open=false _plate_hint_shown=false`. İlk 2 dakikada plakaya basan oyuncu hiçbir yönlendirme alamaz.
- **Düzeltme Tarifi:** `awakening_room.gd:_ready()` içinde `plate.collision_mask |= 2` ekle (ağırlık hesabı `pressure_plate.gd:114` `accept_player` korumasını sürdürdüğünden plaka canlı oyuncuyla açılmaz, ama onboarding ipucu tetiklenir).

#### `M-P1-08` · Çukur Ölümünde Senkron Fizik Mutasyonu (`built_room.gd:147`): 9 Motor Hatası & Geçici Fizik Sunucu Desync'i
- **Kaynak & Teyit:** `D1a-05` (`P1`), `E1-02` (`P2`) (**`2/2`**, baş denetçi canlı Godot testiyle doğrulandı)
- **Konum:** `scripts/world/built_room.gd:147`, `scripts/keeper/keeper_controller.gd:650`, `scripts/autoload/corpse_manager.gd:249`, `scripts/world/corpse.gd:36, 37, 42`
- **Kök Neden & Canlı Kanıt:** `Pit*` `body_entered` fizik flush sırasında doğrudan `DeathManager.request_death(&"hazard")` çağırır → 4 çukurlu odada (`awakening_balcony`, `experiment_quarantine`, `mirrors_labyrinth`, `mirrors_shrine`) her düşüşte **9 Godot fizik hatası** (`body_set_shape_disabled`, `body_set_shape_as_one_way_collision`, `area_set_shape_disabled`, `set_monitorable`) basılır ve ölüm sekansı boyunca ceset/bekçi sunucu durumu geçici bozulur. *(Not: `E1-02` ve canlı `[TEST4_POST_REBIRTH]` doğrulamamız gereği doğuşta `rebuild_world_corpses()` cesedi normal karede yeniden kurup düzeltir; kalıcı bozulma olmaz ama log fırtınası ve geçici desync nedeniyle `P1` kalır.)*
- **Düzeltme Tarifi:** `built_room.gd:147` lambdası `DeathManager.request_death.call_deferred(&"hazard")` yapsın (ve `death_manager.gd:request_death` başında `if Engine.is_in_physics_frame(): request_death.call_deferred(reason); return` eklenerek tüm tehlike yolları tek noktadan korunsun); `corpse.gd:36,37,42` ve `keeper_controller.gd:650` `set_deferred` kullansın.

#### `M-P1-09` · `ODA 06 · decay_weight`: Taş Plakaya İtilince İpucunun 2. Plakaya Geçememesi & `LEGACY_ROOM_DONE` Çatışması
- **Kaynak & Teyit:** `D1a-06`, `D1b-04`, `D3b-06` (**`3/3`**)
- **Konum:** `scripts/autoload/puzzle_manager.gd:239-248, 575, 607`, `scripts/ui/journal_ui.gd:246-259`, `scenes/rooms/decay_weight.tscn:187-196`
- **Kök Neden:** `PressurePlate` taş üstündeyken `decay_weight_latch`'i yalnız `live=true` yapar (`solved` kapıdan geçince yazılır). `_active_unsolved_puzzle_for_room()` yalnız `is_solved()` baktığı için taş zaten plakadayken bile Günlük 3/3 kademede hâlâ `"Taşı plakaya it"` der, `decay_weight_corpse`'a geçmez. Eski kayıtta `decay_weight_latch` çözülüyse `LEGACY_ROOM_DONE["decay_weight"]` 2. plakayı tamamen gizler.
- **Düzeltme Tarifi:** `puzzle_manager.gd:244-248` ve `journal_ui.gd:246-259` içinde `if not is_solved(id) and not is_live(id): return id` (tümü canlı ama çözülmemişse son adaya düş); `LEGACY_ROOM_DONE["decay_weight"]` girdisini kaldır.

#### `M-P1-10` · 4 Çok-Adımlı Odada Çıkış Kapısı Hâlâ Kilitliyken Günlüğün `"Bu Odadaki Düzenekler Tamamlandı"` Demesi
- **Kaynak & Teyit:** `D1b-05` (tek ajan `P1` — **baş denetçi canlı Godot testiyle 4/4 oda doğrulandı**)
- **Konum:** `scripts/autoload/puzzle_manager.gd:573, 591, 594, 598`
- **Canlı Kanıt (`/tmp/trr_v122_consolidator/verify_runtime.gd`):**
  ```text
  [TEST6_MULTISTEP] room=awakening_vigil   req=awakening_vigil  door_locked=true hint={  }
  [TEST6_MULTISTEP] room=mirrors_unbroken  req=mirrors_unbroken door_locked=true hint={  }
  [TEST6_MULTISTEP] room=mirrors_1927      req=mirrors_1927     door_locked=true hint={  }
  [TEST6_MULTISTEP] room=core_seal_chamber req=core_seal        door_locked=true hint={  }
  ```
- **Düzeltme Tarifi:** `ROOM_PUZZLES` listelerine 2. adım kapı kimliklerini (`&"awakening_vigil"`, `&"mirrors_unbroken"`, `&"mirrors_1927"`, `&"core_seal"`) ekle ve `HINTS` tablosuna ilk 3'ü için kısa 2. adım yönlendirmeleri yaz.

#### `M-P1-11` · `KeeperController._run_shadow_beat` & `_run_auto_naming_scene` Sahne Değişiminde `get_tree() == null` Script Hatası
- **Kaynak & Teyit:** `D2a-07` (tek ajan `P1` — **kod doğrudan doğrulandı**)
- **Konum:** `scripts/keeper/keeper_controller.gd:128-157, 229-269, 888-895`
- **Kök Neden:** `KeeperController`'da `_exit_tree()` yok; sahne yeniden yüklenince `_beat_gen` artmıyor ve `await` dönüşünde `is_inside_tree()` kontrolü yapılmadan `get_tree()` çağrıldığı için `ERROR: Parameter "data.tree" is null` + `SCRIPT ERROR` patlıyor.
- **Düzeltme Tarifi:** `keeper_controller.gd` içine `_exit_tree()` ekleyip `_beat_gen += 1`, `_shadow_beat_running = false`, `_auto_naming_running = false` yap; `_run_auto_naming_scene`, `_run_shadow_beat` ve `_vigil_ask` `await` öncesinde/sonrasında `if not is_inside_tree() or gen != _beat_gen: return` ekle.

#### `M-P1-12` · `OrderedRelic` Diyalog Bitmeden `seen[]` Yazıyor (`cs03` İptalde Tetikleniyor) & Boş Diyalogda Sonsuz `_busy` Kilitlenmesi
- **Kaynak & Teyit:** `D2a-08`, `D2b-07` (**`2/2`**, kod doğrudan doğrulandı)
- **Konum:** `scripts/world/ordered_relic.gd:107-128`, `scenes/rooms/experiment_intake.tscn:27`, `scenes/rooms/mirrors_1927.tscn:15-26`
- **Kök Neden:** `ordered_relic.gd:107` `seen[relic_id] = true` yazımını `await DialogueManager.dialogue_finished` (:121) öncesinde yapar → diyalog iptal edilse bile `experiment_intake.tscn:27` `cs03_subject_14` sinematiğini tetikleyip kalıcı yakar. Ayrıca `dialogue_set == &""` ve `count_line == false` (veya boş set) durumunda `DialogueManager.is_open == false` iken :121 sonsuza dek bekler (`_busy = true`).
- **Düzeltme Tarifi:** `var ok: bool = (await DialogueManager.dialogue_finished) if DialogueManager.is_open else true`; `seen[relic_id] = true` atamasını `if ok and is_inside_tree():` bloğuna taşı; `Coat` ve `NightEcho` alt betiklerine `is_inside_tree()` + `not DeathManager.is_dying and not CurseManager.possessing` koruması ekle.

#### `M-P1-13` · `Corpse.on_interact` Yankı İptalinde Bile `echoes_seen` Yazıp Takip Diyaloğunu Yeniden Açıyor
- **Kaynak & Teyit:** `D2a-10` (tek ajan `P1` — **kod doğrudan doğrulandı**)
- **Konum:** `scripts/world/corpse.gd:125-135`
- **Kök Neden:** `await EchoManager.play_echo(eid)` yankı ölüm/ele geçirme/iptal ile kesildiğinde de döner; satır 131–134 hiçbir kontrol olmadan `echoes_seen` ekler ve `"Ağır ama sırtlayıp taşıyabilirim."` diyaloğunu yeniden açar.
- **Düzeltme Tarifi:** `EchoManager.play_echo()` `bool` (tamamlandı mı) döndürsün; `corpse.gd:130` sonrası `if not ok or not is_inside_tree() or DeathManager.is_dying or CurseManager.possessing: _echo_done = false; return` ekle.

---

### Kategori C — Hikâye, Diyalog, İpucu & Türkçe AI-Slop (`AKIŞ/AI-SLOP`)

#### `M-P1-14` · Aktif Kanon Kronoloji & Sahne İçi Mantık Çelişkileri (6 Nokta)
- **Kaynak & Teyit:** `D3a-07`, `D3a-08`, `D3a-16`, `D3b-09`, `D3b-10`, `E2-01`, `E2-11`, `E2-12` (**`3/3`**, tüm aktif satırlar doğrudan doğrulandı)
- **Konum & Somut Çelişkiler:**
  1. **Yırtık Fotoğraf Zaman Paradoksu (`scenes/rooms/awakening_balcony.tscn:51-53` vs `data/dialogue/experiment_intake.json:12-13`):** 1995 Deneği Noroi, Balkonda **1927** tarihli ve **S.** imzalı fotoğrafta `"iki kişi, biri ben"` diyor; oysa Kabul Odası'nda aynı fotoğraf Noroi'nin dışarıda yitirdiği yakınına ait 1995 fotoğrafı.
  2. **İlk Kırmızı Çiçek Yılı (`scenes/rooms/awakening_s_room.tscn:83` vs `scripts/world/s_room_shrine.gd:17` & `scenes/rooms/decay_vines.tscn:38`):** Aynı S.'nin Odası'nda duvar notu `"Pazartesi, 1927. S. ilk çiçeği buldu."`, 3 adım ötesindeki `SDiaryShelf` ve `SDiary2` ise `"Mart/Bahar 1923"` diyor.
  3. **Mühür Gecesi Ay Çelişkisi (`scenes/rooms/library_forbidden_wing.tscn:121-125` vs `mirrors_1927.json:10-11`):** Büyük mühürlenme tüm ana kaynaklarda **17 Haziran 1927, 03:14** iken `NotchWall` bunu `"Nisan 1927"` olarak veriyor.
  4. **Noroi'yi 1927'ye Yerleştirme (`scenes/rooms/experiment_cells.tscn:17`):** `"Ben kurucu değilim — buraya denek olarak getirildim."` (kimse Kurucu olduğunu ima etmedi) ve Shilda'nın `"Kurucu başlattı, Noroi. Sen içeride kaldın"` satırı 1995 deneğini 1927 kırılmasına koyuyor.
  5. **Gün Sayımı Çelişkisi (`scenes/rooms/experiment_authority.tscn:12`):** `"Senin dosyan masaya düştüğünde günleri saymayı bıraktım."` (Kanon: 1927'de içeride gün geçmediği için bıraktı; 1995 kâğıdı düşünce 68 yılı saydı).
  6. **Biten Defter Çelişkisi (`scripts/world/s_room_shrine.gd:30, 78-98`):** 5 sayfanın tamamı okunduktan hemen sonra Shilda `"Bu defteri bitirmeden Çekirdek'e gitmeyelim."` diyor (ve `mark_s_diary_read` çağırmadığı için Harita `0/5` kalabiliyor).
- **Düzeltme Tarifi:** `awakening_balcony.tscn:51-53`'ten `"1927"` ve `"İmza: S."` çıkarılsın; `awakening_s_room.tscn:83` `"Mart 1923"` (veya `"Haziran 1927 — kapanmış serada yeniden açan çiçek"`) ile birleştirilsin; `library_forbidden_wing.tscn:121-125` `"Nisan 1927: yasak kanadı kilitledi"` veya `"Haziran 1927"` yapılsın; `experiment_cells.tscn:17`, `experiment_authority.tscn:12` ve `s_room_shrine.gd:30` (`"Artık defterin tamamını biliyorsun. Çekirdek'e gidelim."`) hizalansın.

#### `M-P1-15` · Oda Gerçekliğiyle Çelişen HUD Hedefleri, Yanlış Ruh Kesimi Öğreticisi, Kapı Adı ve Bayat İpucu Metinleri
- **Kaynak & Teyit:** `D1a-10`, `D1b-09`, `D1b-10`, `D3a-12`, `D3a-18`, `D3b-13`, `D3b-15` (**`5/5`**, kod doğrudan doğrulandı)
- **Konum & Somut Çelişkiler:**
  1. `scenes/rooms/library_forbidden_wing.tscn:89`: `tutorial = "%SKILL%: Ruh Kesimi. Mor mühürleri ve sarmaşıkları açar."` — **`vine_gate.gd`'de `receive_soul_slash` YOKTUR**; sarmaşık yalnız çiçekli cesetle yanar!
  2. `scenes/rooms/awakening_balcony.tscn:23`: Kapı başlığı `"Ses Geçidi"`, oysa ODA 03'ün gerçek adı **`"Kırık Geçit"`** (`room_manager.gd:62`).
  3. `scripts/story/campaign_objectives.gd`: `:23` `library_hall` (odada olmayan `"Kayıt A"`), `:25` `library_clockroom` (odada olmayan ayrı cep saati etkileşimi), `:28` `experiment_cells` (tek hücre varken çoğul `"kapılar"`), `:29` `experiment_intake` (tek plaka varken `"terazinin iki kefesini dengele"`), `:30` `experiment_circuit` (`"anahtar"` vs `puzzle_manager.gd:506,508` `"kristal"` vs gerçek düğüm `"Yankı Kolu"`), `:41` `core_memory_vault` (`"Sütunları"` — sahnedekiler kristal), `:50,82` emekli `CRYPT_DIGITS_DONE`.
  4. `scripts/autoload/puzzle_manager.gd`: `:525-539` (`memory_kutuphane/deney/aynalar` eski 3-parçalı sıralama ve yanlış odalar), `:545-559` (`experiment_cell_a/b/c` eski 3-hücre tarifleri), `experiment_intake.tscn:30` (`SDiary4` emekli `"Gözlem odasında"` atfı).
- **Düzeltme Tarifi:** `library_forbidden_wing.tscn:89` → `"%SKILL%: Ruh Kesimi. Mor mühürleri ve gölge kalkanlarını kırar."`; `awakening_balcony.tscn:23` `"Kırık Geçit"`; `campaign_objectives.gd` ve `puzzle_manager.gd` satırlarını 31 odanın gerçek düzenekleriyle birebir eşitle.

#### `M-P1-16` · Shilda İsim (`is_shilda_named`), `S. = Shilda`, Erken Meta-Spoiler ve 3. Vuruş Metin Kırıkları
- **Kaynak & Teyit:** `D3a-09`, `D3a-15`, `D3a-17`, `D3b-08`, `D3b-12` (**`2/2`**, kod doğrudan doğrulandı)
- **Konum:** `scripts/autoload/curse_manager.gd:68, 70`, `scripts/autoload/puzzle_manager.gd:362-363`, `scripts/ui/journal_ui.gd:438`, `scripts/story/decay_flower_evidence.gd:27-33`, `scenes/rooms/library_page.tscn:15`, `scenes/rooms/experiment_intake.tscn:30`, `scripts/ui/cinematic_overlay.gd:40-41`, `scripts/story/story_beat.gd:249, 256`, `scripts/world/room_transition.gd:394`, `scripts/keeper/keeper_controller.gd:42-66, 978, 1320-1322`
- **Kök Neden:**
  1. `curse_manager.gd:68,70` `is_shilda_named()` kontrolü olmadan `"Shilda'ya vurdum"` / `"bahçede onunla konuşmalıyım"` fısıldar (ODA 04'te isim + gelecek bölge sızıntısı).
  2. `journal_ui.gd:438` `puzzle_manager.gd:363`'teki `"Shilda ile konuş..."` satırını cümle başında küçük harfle **`"gölge ile konuş..."`** yapar; `decay_flower_evidence.gd:33` isim sahnesi iptal edilse bile `"Shilda bilir."` der.
  3. `SDiary3` (ODA 13) ve `SDiary4` (ODA 16) içinde Shilda `"Anahtar bende kalmıştı"` / `"Susmayı o odada öğrendim"` diyerek `S. = Shilda` sürprizini ODA 18'den 2–5 oda önce yakar.
  4. `shilda_garden_trust.gd` `_run_naming_scene()` oynattıktan 20 sn sonra `cs02_shilda_garden` tekrar `"Adım Shilda."` diye kendini tanıtır ve kırmızı çiçeği itiraf eder; 13 oda sonra `story_beat.gd:249,256` bunu yeni sır gibi tekrar sorar.
  5. `room_transition.gd:394`: ODA 04'te `SDiary1` okununca açılan `S.'nin Odası` kapısına dokunulduğunda 20 oda ötedeki yer+yetenek adını spoiler eder (`"Ayna Tapınağı'ndan Gölge Atılması'nı alınca dönerim."`).
  6. `keeper_controller.gd:978,1320-1322`: 3. vuruşta bile `"Kılıcım ona ikinci kez değdi."` ve `"artık kurulamayacak kadar zedelendi"` (onarım mekaniğiyle çelişir) der; ayrıca `decay_vines`, `library_page`, `experiment_cells` odalarında Shilda `hidden` iken odadaymış gibi konuşur.
- **Düzeltme Tarifi:** `curse_manager.gd:68,70`'e `is_shilda_named()` koruması; `room_transition.gd:394` → `"Ardında yoğun bir kırmızı perde var; içinden süzülecek bir güç olmadan geçemem."`; `SDiary3/4` tepkileri `shilda_past_discovered` öncesi belirsizleştirilsin; `cs02_shilda_garden:40` `"Adım Shilda."` tekrarı çıkarılsın; `_warn_trust_lost` vuruş sayısını parametre alsın; `hidden` odalardaki Shilda satırları `DialogueManager.whisper(...)` veya `ROOM_PRESENCE` `"silhouette"` ile uyumlu hâle getirilsin.

#### `M-P1-17` · Bulmaca Cevap Sızıntıları & Saatler Odası `03:14 → 6` Fiziksel Saat Çelişkisi
- **Kaynak & Teyit:** `D3a-11`, `D3b-11`, `D3b-18`, `E2-02`, `E2-09`, `E2-12` (**`3/3`**, kod ve JSON doğrudan doğrulandı)
- **Konum:** `data/dialogue/library_clockroom.json:6, 9, 15`, `scenes/rooms/library_clockroom.tscn:33`, `scripts/story/page_order_puzzle.gd:28, 85-93`, `scenes/rooms/experiment_authority.tscn:12, 136, 139`, `data/dialogue/decay_greenhouse.json:8`
- **Kök Neden:**
  1. `library_clockroom.json:6`: `"Cebimdeki saat burada 03:14'e kilitli — ibresi altıda duruyor."` (analog saatte 03:14'te hiçbir ana ibre 6'da değildir); üstelik `:9` sırayı, `:15` tam cevabı (`"1927 için üç, 1995 için dokuz, 03:14 için altı"`) ilk temasta vererek HINTS kademesini boşa düşürür.
  2. `page_order_puzzle.gd:28`: Panel başlığı `"Önce deney, sonra kapı, sonda mühür. Kartları böyle diz."` diyerek cevabı veriyor ve kartlar zaten `Kayıt I / II / III` numaralı.
  3. `experiment_authority.tscn:12,136,139`: `4-1-8` kodu dosya özetinde, `intro_line`'da VE `wrong_line`'da 3 kez açıkça yazılı (Hücre A/B + Kabul toplamayı ve `puzzle_manager.gd:501` ipucunu anlamsız kılıyor).
  4. `decay_greenhouse.json:8` (`shared_seal`, aktif): `"Hep ortadaki saksının başında diz çökerim."` diyerek 2. kademe ipucunu ilk temasta sızdırıyor.
- **Düzeltme Tarifi:** `library_clockroom` 6 rakamını küçük saniye ibresine (`03:14:30`) veya durmuş cep saati akrebine bağla ve `:9,15` açık cevabını kaldır; `page_order_puzzle.gd:28`'i `"Kayıtları olayların gerçekleştiği sıraya diz."` yapıp `Kayıt I/II/III` numaralarını çıkar; `experiment_authority.tscn:12,136,139`'dan açık `4-1-8` metinlerini sil; `decay_greenhouse.json:8` → `"Hep aynı saksının başında diz çökerim. Hangisi olduğunu cam söyler."`

#### `M-P1-18` · Kanon `"Shilda'ya Gölge Denmez"` Kuralının 7+ Aktif Noktada İhlali & `"Gölge"` Kelimesinin 4 Farklı Anlamda Kullanımı
- **Kaynak & Teyit:** `D3a-13`, `D3b-14` (**`2/2`**, tüm satırlar doğrudan doğrulandı)
- **Konum:** `scripts/ui/journal_ui.gd:435-440`, `scripts/keeper/keeper_controller.gd:866`, `scenes/rooms/decay_greenhouse.tscn:55, 75`, `data/dialogue/decay_greenhouse.json:7`, `scenes/rooms/decay_shilda_wall.tscn:20`, `scripts/world/cracked_wall.gd:88`, `scripts/world/corpse.gd:556-557`, `scripts/world/echo_altar.gd:240`
- **Kök Neden:** `campaign_objectives.gd:5,71` kuralına aykırı olarak Shilda, düşmanlar, oyuncunun Yankı Sunağı kopyası (`echo_altar.gd:240` `"gölgen tekrarlar"`) ve Nöbet Odası yürüyen izleri dördü birden `"Gölge"` diye adlandırılıyor.
- **Düzeltme Tarifi:** İsim öncesi Shilda için tüm dosyalarda (dahil `journal_ui.gd:435-440`, büyük harf duyarlı) tek standart **`silüet`** / **`Silüet`** kullan; `echo_altar.gd:240` → **`yankın tekrarlar`**; `"Gölge"` yalnız düşmanlar ve `Gölge Atılması` yeteneği için kalsın.

#### `M-P1-19` · Aktif `data/dialogue/*.json` Setlerinin %62'sinin (`18/29`) Yetim Olması & Diskte 5 Emekli Oda JSON'unun Kalması
- **Kaynak & Teyit:** `D3a-14`, `D3b-15`, `E2-17` (**`3/3`**, baş denetçi Python taramasıyla kesin sayı doğrulandı: 16 aktif JSON'da **29 set: 11 aktif, 18 yetim** + **5 emekli JSON**)
- **Konum:**
  - Tamamı yetim 8 aktif JSON dosyası: `awakening_balcony.json`, `core_bloom_garden.json`, `core_memory_vault.json`, `core_threshold.json`, `decay_vines.json`, `experiment_cells.json`, `library_forbidden_wing.json`, `mirrors_shrine.json`
  - Kısmen yetim setler: `vigil_log`, `greenhouse_roots`, `greenhouse_glass`, `intake_ledger`, `intake_slip`, `clock_pendulum`, `clock_photo`, `night_pen`, `reflections`, `gallery_cracks`
  - 5 emekli JSON: `data/dialogue/{core_ascent,decay_cistern,experiment_observation,library_reading_cell,library_upper_stacks}.json`
- **Kök Neden:** Oda sadeleştirmesinde sahne bağlantıları kopmuş; özellikle kanon omurgası olan `clock_photo` (R6: `"Araştırma Yardımcısı S., ön sıra"`), `intake_ledger` (13 önceki denek), `threshold_stone` (kıymık zinciri `"Göğsüm ısınıyor"`) ve `vault_dust` (R11: Noroi'nin motivasyonu) oyunda hiç oynanmıyor.
- **Düzeltme Tarifi:** Kullanıcı onayıyla 4 omurga seti (`clock_photo`, `intake_ledger`, `threshold_stone`, `vault_dust`) ilgili aktif odalara temizlenerek bağla; kalan 14 kullanılmayan set ve 5 emekli JSON dosyasını kaldır/arşivle. *(Bkz. Karar 4.)*

---

### Kategori D — Görsel, Oda Düzeni, UI, Mobil & Sinematik (`GÖRSEL-UI`)

#### `M-P1-20` · `ODA 23 · mirrors_labyrinth` Boşlukta Havada Duran `BridgeThorn`, HUD Altında Kalan Tavan Yansımaları ve `RoomHeader` Üstü Tavan Dekorları
- **Kaynak & Teyit:** `D1a-07`, `D1b-07`, `D4a-11`, `D4b-06` (**`4/4`**, canlı Godot + `24_mirrors_labyrinth.png` doğrulandı)
- **Konum:** `scenes/rooms/mirrors_labyrinth.tscn:28-32, 54-58, 102-115`, `scripts/world/built_room.gd:195-239`, `scenes/ui/hud.tscn:29-108`, `scenes/rooms/{mirrors_shrine,library_forbidden_wing,core_memory_vault}.tscn`
- **Kök Neden & Kanıt:**
  1. `Hidden4 (810..900, y=250)` ve `Hidden5 (830..900, y=270)` **`x = 900.0`**'da biter; `BridgeThorn` ise **`(940, 270)`** koordinatında ölümcül uçurumun (`300..1080`) 40 px içinde havada durur (`Hidden4`'ten erişilmez, `Hidden5`'te son 20 px kenardan zor ulaşılır).
  2. `mirror_line = 160.0` ile `Hidden0/4` (`refl_y = 56..70`) ve `Hidden5` (`refl_y = 36..50`) yansımaları doğrudan üst-sol HUD hedef yazısı ve `ODA 23` başlığının altında kalır; 2 satıra saran hedef sol kapı etiketine (`label_dy = -28`) sıkışır.
  3. `RoomHeader` arkasında scrim olmadığı için `mirrors_labyrinth` / `mirrors_shrine` cam kırıkları ile `library_forbidden_wing` / `core_memory_vault` tavan zincirleri başlık harflerini keser.
- **Düzeltme Tarifi:** `mirrors_labyrinth.tscn`'de `mirror_line = 182.0`, `Hidden5` → `[810..910]` görünür köprü başı + `BridgeThorn` → `(880, 270)` (veya `(890, 250)`), sol kapı `label_dy = -10.0`, `HangingShards` orta başlık bandı (`x=200..440`) dışına; `hud.tscn` `RoomHeader` altına yarı-saydam koyu scrim (`Color("#09060A", 0.62)`) ekle.

#### `M-P1-21` · **21/31 Aktif Odada** `ParallaxFront` (ve 2 Odada `core/mid.png`) Havada Asılı Dekorlar *(Çelişki `D4a-02` vs `D4b-03` Kesin Çözüldü)*
- **Kaynak & Teyit:** `D4a-02` (`16/31`, `~33 px`), `D4b-03` (`20/31`, `60–95 px`) (**`2/2`**, baş denetçi Python piksel ölçümü + PNG incelemesiyle kesin çözüldü!)
- **Konum:** `scripts/world/room_atmosphere.gd:24-25, 121-123, 146-177`, `assets/backgrounds/{library,experiment,mirrors,core}/front.png`, `assets/backgrounds/core/mid.png`
- **Çelişkinin Matematiksel Çözümü & Gerçek Sayı (`21 / 31` oda):**
  - `D4a` oyun mantıksal piksellerinde (`640×360`), `D4b` ise `1920×1080` ekran görüntüsü piksellerinde (`3×` ölçek) ölçüm yapmıştır.
  - Python alfa tarama ölçümü (`y_bottom` vs `FRONT_BASE = 284`, yürünebilir zemin `y = 288`):
    - **`library/front.png` (5 oda):** sol kitap yığını `y_bottom = 265`, sağ şamdan `294`; `offset_y = -11` → sol kitap yığını `y = 254` (**`34` oyun-px / `~102 px @1080p` havada**).
    - **`experiment/front.png` (5 oda):** sol taş haç enkazı `y_bottom = 265`, sağ şamdan `294`; `offset_y = -11` → sol enkaz `y = 254` (**`34` oyun-px / `~102 px @1080p` havada**).
    - **`mirrors/front.png` (6 oda):** sol ayna kırıkları `y_bottom = 294`, sağ taş enkaz `265`; `offset_y = -11` → sağ enkaz `y = 254` (**`34` oyun-px / `~102 px @1080p` havada**; `24_mirrors_labyrinth`'te uçurum üstünde!).
    - **`core/front.png` (5 oda — `core_threshold`, `core_seal_chamber`, `core_memory_vault`, `core_bloom_garden`, `core`):** sol sunak `y_bottom = 274`, sağ zambak tarhı `255`; `offset_y = +10` → sağ zambak tarhı `y = 265` (**`23` oyun-px / `~69 px @1080p` havada**; `28`, `29`, `30`, `31` karelerinde doğrudan gözle doğrulandı).
    - **Ek:** `core/mid.png` için `_curate_middle_plane` dalı eksik olduğundan `28_core_seal_chamber` ve `29_core_memory_vault`'ta 3 zambak kümesi duvar ortasında havada asılı duruyor. *(Not: `awakening` 3 oda ve `decay` 5 odada da sol/sağ 10 oyun-px hafif fark mevcuttur.)*
- **Düzeltme Tarifi:** `room_atmosphere.gd` içinde `front.png`'nin sol (`0..320`) ve sağ (`320..640`) yarılarını `region_enabled = true` ile iki ayrı `Sprite2D` olarak kendi taban satırlarına (`y = 284`) oturt (veya 4 `front.png` dosyasını aynı taban satırına hizala); `_curate_middle_plane()` içine `core/mid.png` dalı ekle. *(Bkz. Karar 3.)*

#### `M-P1-22` · Sahne İçi NPC/Prop Doğuş Çarpışmaları, Zemine Gömülü ve Havada Yüzen Proplar (8 Oda)
- **Kaynak & Teyit:** `D1a-09`, `D1b-08`, `D4a-05`, `D4a-08`, `D4b-05` (**`5/5`**, tüm kritik PNG'ler baş denetçi tarafından doğrulandı)
- **Konum & Doğrulanan Somut Hatalar:**
  1. **`ODA 14 · library_forbidden_wing` (`15_library_forbidden_wing.png`):** `default_spawn (150, 288)` ile `Spawns/keeper_observe (150, 288)` birebir aynı nokta (`dist = 0.0`) → Noroi doğrudan Shilda siluetinin içine doğuyor; `Shard1 (495, 288)` `WingCandlestick (480, 251)` mumlarına saplanıyor; `SoulSlash (260)` `WingBooks (290)` ile çakışıyor.
  2. **`ODA 11 · library_witness` (`12_library_witness.png`):** `ClockEcho (230, 270)` (`64×64`, `scale=1`) ve `FlowerEcho (y=272)` alt **~14–16 oyun-px** kısmı taş zemine gömülü; Shilda (`x=540`) hem arka plan şamdanının önünde (mumlar başından çıkıyor) hem `SealEcho (580, 270)` kırmızı mührünün etek dibinde.
  3. **`ODA 28 · core_memory_vault` (`29_core_memory_vault.png`):** Dekoratif `VaultCrystal (440, 258)` ile etkileşimli `Year1995 (440, 288)` üst üste; `VaultPillarL (130, 236)` sol mum sunağını kesiyor; `VaultCandles (570)` `YearSon (600)` kristaline giriyor.
  4. **`ODA 30 · core` (`31_core.png`):** `ChainsL (360, 180)` ve `ChainsR (600, 180)` açık kızıl güneş tutulması gökyüzünde hiçbir tavana bağlı olmadan boşluktan sarkıyor; `CoreCrystal (480, 250)` arka mum kümesiyle çakışıyor.
  5. **`ODA 10 · library_hall` (`11_library_hall.png`):** `Soul_library_hall_crawler (x=330)` dost NPC `Arşivci (x=240)`'nin **90 px** dibinde doğup okumayı bölüyor; `BookSaat` ve `BookCicek` zeminden ~25 oyun-px havada; `"Arşivci"` yazısı kırmızı fenerle çakışıyor.
  6. **`ODA 15 · experiment_cells` (`16_experiment_cells.png`):** `CellPlate (330, 300)` `CellThorn (330, 290)` ve zemin altında tamamen görünmez; `Tank (480, 227)` hücre kapısının arkasından garip taşıyor.
  7. **`ODA 03 · awakening_passage` (`03_awakening_passage.png`):** `Candlestick (520, 270)` doğrudan `Ring1 (520, 288)` içinden geçiyor; Keeper `StepThorn`'a `22.4 px` yakın.
  8. **`ODA 22/25` (`mirrors_unbroken`, `mirrors_1927`):** Sütun/silindir propları zemin çizgisinin (`y=288`) altına taşıyor.
- **Düzeltme Tarifi:** `keeper_observe` marker'larını oyuncu/şamdan/etkileşimlerden ≥90 px ayır (`library_forbidden_wing`→`820`, `library_witness`→`855`, `experiment_intake`→`980`); `ClockEcho`/`FlowerEcho` ölçeğini `0.6` yapıp tabanlarını `y=288`'e oturt; `core_memory_vault` fazlalık `VaultCrystal`'ı sil; `core.tscn` gökyüzü zincirlerini kaldır/kenara al; `soul_manager.gd:19` `library_hall/crawler` `x=520+`; `experiment_cells` `CellPlate` `y=288` ve `CellThorn`'dan 30 px ayır; `awakening_passage` `Candlestick` `x=450`.

#### `M-P1-23` · `ODA 12 · library_clockroom` Boş Kadranlı/Bulanık/Havada Duvar Saatleri & `CurseCloud` Zemin Altına Taşan Baloncuk Izgarası
- **Kaynak & Teyit:** `D4a-04`, `D4a-06`, `D4b-13`, `D4b-14` (**`2/2`**, `13_library_clockroom.png` + kod doğrulandı)
- **Konum:** `assets/trr_refresh/library/clock_{1927,1995}.png`, `scenes/rooms/library_clockroom.tscn:32-54`, `scripts/world/curse_cloud.gd:35-38, 76-87`
- **Kök Neden & Kanıt:**
  1. İki saat bulmacada akrep/yelkovan tarif edilmesine karşın **tamamen boş beyaz kadranlıdır**, `texture_filter = 1` (`LINEAR`) ile bulanık çizilir ve diz hizasında (`y = -37`) havada durur.
  2. `curse_cloud.gd:35-37` yumuşak 16×16 kırmızı daireyi `10×12 px` ızgarada tekrarlar; `y = 8` + `cos * 4` - `8` ofsetiyle `z_index = 4 > WalkableTerrain (2)` taş zeminin altına taşar (`09`, `20`, `27`).
- **Düzeltme Tarifi:** `clock_1927.png` (3'ü gösteren) ve `clock_1995.png` (9'u gösteren) kadranlara keskin piksel akrep/yelkovan ekle, `texture_filter = 0` (`NEAREST`) yap ve duvara/kaideye oturt; `curse_cloud.gd:35` `y` başlangıcını `>= 14` yapıp `pos.y <= -8.0` kelepçele ve pikselli/dithered sis dokusuna geçir.

#### `M-P1-24` · `InteractGlow` & `InteractNameLabel`: Noroi'nin Başını Örten `z_index=20` Kutular + Sınıflandırılmamış Hedeflerde `alpha=0` Görünmezlik
- **Kaynak & Teyit:** `D4a-07`, `D4a-14`, `D4b-04`, `D4b-11` (**`2/2`**, `02_awakening_balcony.png`, `07_decay_weight.png` + `interact_glow.gd` doğrulandı)
- **Konum:** `scripts/world/interact_glow.gd:21-42, 144-173, 261-290, 313-334, 438-486`
- **Kök Neden & Kanıt:**
  1. `_fit_name_label()` oyuncu sprite kutusundan kaçınmaz → `02_awakening_balcony.png` (`[Gözlem Balkonu]`) ve `07_decay_weight.png` (`[Taşı Sıfırla]`) karelerinde koyu kutu Noroi'nin başını tamamen örterek karakteri **başsız** gösterir (`06`, `09`, `18`, `23` de çakışık; `13` sağ kenardan kesik).
  2. `interact_glow.gd:446-455`: `OPTIONAL_LORE_SCRIPTS` ve `MANDATORY_PUZZLE_SCRIPTS` dışında kalan tüm `on_interact` hedefleri (`flower_source.gd`, `s_room_shrine.gd`, `cracked_mirror.gd`, `keeper_controller.gd`, `corpse.gd`) uzaktan `final_a = 0.0` (sıfır parıltı); tersine zorunlu ipucu olan `echo_interactable.gd` (`12`) ve `echo_point.gd` (`03`) `OPTIONAL` sayılıp söndürülüyor, `pocket_watch_inspect.gd` ise yanlışlıkla 1. kademe toplamsal hale alıyor, `reset_lever.gd` dev sarı halkayla Noroi'ye biniyor.
- **Düzeltme Tarifi:** `_fit_name_label()` içine oyuncu `Rect2` çarpışma kaçınması (etiketi oyuncu başının üstüne veya nesnenin karşı yanına kaydır) ekle; `else` dalına varsayılan düşük uzak parıltı (`0.14 + 0.08 * pulse`) koy; `pocket_watch_inspect.gd` → `OPTIONAL`, `flower_source`/`s_room_shrine`/`cracked_mirror`/bulmaca ipucu `ordered_relic` → uygun kademe, `reset_lever.gd` → `_subtle_prop`.

#### `M-P1-25` · Mobil, HUD, Başlık Ekranı & Sinematik Yerleşim/Kontrol Kusurları
- **Kaynak & Teyit:** `D4a-03`, `D4a-10`, `D4a-11`, `D4a-12`, `D4b-08`, `D4b-10`, `D4b-13` (**`2/2`**, kod + koordinat matematiği doğrulandı)
- **Konum:** `scripts/ui/hud_controller.gd:184-185, 625, 785-817, 853-854, 1304-1315, 1572-1616, 1793-1823`, `scripts/ui/hud_touch_button.gd:72-92`, `scenes/ui/hud.tscn:167-253`, `scripts/autoload/mobile_input_manager.gd:75-76`, `scripts/ui/title_screen.gd:139-254, 362-397`, `scripts/ui/cinematic_overlay.gd:311-368`
- **Kök Neden & Kanıt:**
  1. **Mobil `_chooser` / `_hint_chip` × `btn_interact` çakışması:** `640×360`'ta `_chooser (x=170..470)` `btn_interact (x=466..538)` ile `%100`'de **4 px**, `%120` veya çentikli `safe_area`'da **36 px** çakışıyor; uzun `_hint_chip` de `%120`'de `btn_interact`'a biniyor.
  2. **Başlık Ekranı >360 px Taşması & `safe_area` Eksikliği:** Dolu `SaveCard` (`269 px`) veya mobilde 6 düğme (`_update_button` açıkken toplam `~370–400 px > 360 px`) `v1.22.0` alt bilgisini ekran dışına itiyor; `title_screen.gd` ve `cinematic_overlay.gd` `DisplayServer.get_display_safe_area()` uygulamıyor; `_scrim_band` `GROW_DIRECTION_END` ile büyük fontta 3 satırda alt kenardan taşma riski taşıyor.
  3. **Mobil `Atıl` & `SoulChargeRing`:** `mobile_input_manager.gd:76` özel `Atıl` düğmesi varken hâlâ `"Sağda yana kaydır"` döndürüyor; `DashCaption` `dash.png` alt elmas süsünü örtüyor; `SoulChargeRing` `hud_touch_button.gd` cooldown yayıyla aynı `r - 2.0` yarıçapında üst üste biniyor ve `btn_interact.modulate` HDR (`* 2.0`) çocuk halkayı beyaza patlatıyor; dar `safe_area`'da sabit `540 px` `SafeArea/Dialogue` kenardan taşıyor.
  4. **Üst-Sol HUD Kontrast & Boşluk:** `notification_top()` (`bottom + 5.0`) `outline_size = 5` taşması yüzünden `UYANIŞ ODASI` kart üst çizgisine değiyor (`02_awakening_balcony.png`); `_objective` çıplak `Label` olduğu için parlak vitraylarda kontrast kaybediyor.
- **Düzeltme Tarifi:** `_chooser`/`_hint_chip` genişliğini joystick ve `btn_interact` arasına dinamik kelepçele; `title_screen.gd` `SaveCard` `Hedef:` satırını 2 satırla (`OVERRUN_TRIM_ELLIPSIS`) sınırla, `_update_button`'ı rozet/kompakt yüksekliğe çek ve `safe_area` ekle; `cinematic_overlay.gd`'ye `safe_area` + `_scrim_band.grow_vertical = GROW_DIRECTION_BEGIN`; `mobile_input_manager.gd:76` → `"Atıl"`; `DashCaption` buton dış altına, `btn_interact.self_modulate`, `SoulChargeRing` yarıçap `r + 2.0` + koyu alt halka; `SafeArea/Dialogue` genişliği `min(540, safe_area.size.x - 12)`; `notification_top()` → `bottom + 10.0` ve `_objective` arkasına hafif scrim.

#### `M-P1-26` · Portre & 4 Sinematik Görsel AI-Slop ve Süreklilik Hataları (`cs03` `"|A"` AI İmzası Doğrulandı!)
- **Kaynak & Teyit:** `D4a-09`, `D4b-07`, `D4b-12`, `D4b-13` (**`2/2`**, baş denetçi tüm 8 PNG'yi doğrudan açarak piksel düzeyinde doğruladı)
- **Konum:** `assets/cinematics/cs01..cs04.{png,ogv}`, `assets/portraits/portrait_{unknown,x,shilda}.png`
- **Doğrudan Görsel Doğrulama Kanıtı:**
  1. **`assets/cinematics/cs03_subject_14.png` (`x≈380..398, y≈306..328`):** Noroi'nin siyah pelerininin alt kenarında açık gri çizgilerle yazılmış belirgin **`"|A"` AI sanatçı imzası/monogramı** kesin doğrulandı; arkadaki boy aynası Noroi'yi yansıtmıyor ve saç tepesi `y=0`'da kesik.
  2. **`assets/portraits/portrait_unknown.png`:** Eski Shilda tasarımından (öne bakan, düz kâkül, dantel yaka, çiçek karakterin **sol** şakağında) kalma ve tüm dış konturda pürüzlü beyaz-lila airbrush hale artığı var (yeni `portrait_shilda.png` 3/4 profil + sağ şakak kırmızı zambakla uyuşmuyor).
  3. **`assets/portraits/portrait_x.png`:** Kalın konturlu, taramalı (`cross-hatching`) Batı çizgi roman stili — `portrait_shilda*.png` / `portrait_noroi*.png` anime portreleriyle görsel stil çatışması yaratıyor.
  4. **`cs01`, `cs02`, `cs04` & `360p`:** `cs01` cep saatinde rakam yok ve kapak menteşesiz/perspektifi kayık; `cs01` ve `cs02`'de Shilda'nın çiçeği sol şakakta (`portrait_shilda` ve `cs04`'ün tersi) ve `cs02` elbisesi farklı; `cs04` vana çarkının `saat 1:30` iç jant kolu eksik, `saat 3:00` tutamağı yok ve X merkez göbeği tutuyor; tüm sinematikler `640×360` (`360p`) olduğundan `1080p`'de 3× büyütülüp bulanıklaşıyor.
- **Düzeltme Tarifi:** `cs03` `"|A"` imzasını temizle ve `.ogv`'yi yeniden üret; `portrait_unknown.png`'yi doğrudan yeni `portrait_shilda.png` siluetinden halesiz üret; `portrait_x.png`'yi yumuşak boyalı anime stiline hizala; `cs01` saat kapağı/rakamı, `cs02` çiçek yönü ve `cs04` vana çarkını rötuşla (mümkünse `1280×720` dışa aktar).

---

## 4. Doğrulanmış `P2` Cila & Temizlik Maddeleri (`M-P2-01` .. `M-P2-18`)

| ID | Kaynak | Konum | Özet & Düzeltme Tarifi |
|---|---|---|---|
| **`M-P2-01`** | `D1a-08`, `D1b-09` | `scripts/world/vine_gate.gd:24,91`, `scenes/rooms/decay_vines.tscn` | `VineGate` kapalıyken `collision_layer = 1 \| 32` (`LAYER_BREAKABLE`) yapılsın ki kılıç vuruşu ipucu (`receive_sword_hit`) çalışsın; `FloorHazard` moloz arkasından çıkarılsın. |
| **`M-P2-02`** | `D1a-09/10`, `D1b-10` | `scripts/world/reset_lever.gd`, `decay_garden.tscn`, `experiment_intake.tscn`, `experiment_authority.tscn`, `library_hall.tscn`, `core_memory_vault.tscn` | `ResetLever`'a kol sprite'ı ekle; `GardenBench` ve `Coat` fotoğraf sprite'larını uygun varlıkla değiştir; `experiment_authority`'ye masa dekoru ekle; `library_hall` ve `core_memory_vault` zaten 1-2-3 dizili sıra nesnelerinin X konumlarını karıştır. |
| **`M-P2-03`** | `D1a-10`, `D1b-11` | `scripts/world/core_crystal.gd:26-29`, `scripts/autoload/puzzle_manager.gd:600`, `scripts/story/campaign_objectives.gd:61-63`, `scenes/rooms/experiment_quarantine.tscn:26-27` | `core_entry_echo`'yu `ROOM_PUZZLES["core"]`'dan çıkar (odaya girince sahte "HATIRLANDI" afişi + soğuk kayıtta hayalet Yankı Sunağı ipucunu kes); `awakening` geri dönüş hedefi `awakening_corpse_plate` çözüldüyse temizlensin; `experiment_quarantine` `Platform0` altındaki gizli `1040..1160` çukuru kapatılsın veya belirginleştirilsin. |
| **`M-P2-04`** | `D1a-11`, `D1b-11`, `D2a-15`, `D2b-17`, `D3a-18` | 16 emekli `scenes/rooms/*.tscn`, 6 emekli `scripts/world/*.gd`, `puzzle_manager.gd` (12 yetim `HINTS`), `follow_camera.gd:20`, `room_atmosphere.gd:28-62,77,297`, `room_manager.gd:725-741`, `save_manager.gd:557-562,595-599`, `blood_thorn.gd:6`, `pressure_plate.gd:49`, `interact_glow.gd:24,37,46,247`, `soul_slash_wave.gd:38-50` | **Emekli Dosya Temizlik Stratejisi:** Diskte kalan 16 emekli `.tscn` (`awakening_{bellroom,crypt,seal}`, `core_{ascent,last_record}`, `decay_{catacombs,cistern,rootworks}`, `experiment_{core_conduit,observation,twin_lab}`, `library_{archive_vault,reading_cell,upper_stacks}`, `mirrors_{dual,inverse_hall}`), 6 emekli betik (`core_ascent_room`, `experiment_core_conduit`, `observation_echo`, `page_pickup`, `reading_cell_shade`, `awakening_seal_echo_recall`) ve `memory_shrine.gd` kullanıcı kararına göre silinsin veya `.gdignore` ile arşivlensin *(bkz. Karar 2)*. Aktif koddaki emekli oda dalları, `experiment_cells` ölü gölgeleri, `_LATE_ROOM_SOLVED` emekli bulmaca enjeksiyonu, `discovered_seals` mühürsüz oda göçü ve 12 yetim `HINTS` temizlensin; `soul_slash_wave.gd:_physics_process` başına `if UiGate.pauses_world_threats(): return` eklensin. |
| **`M-P2-05`** | `D1a` §3, `D1b-09` | `scripts/ui/hud_controller.gd:375`, `scripts/world/lore_point.gd:103-137`, `scenes/rooms/awakening_passage.tscn`, `scripts/autoload/puzzle_manager.gd:572` | İlk kontrol ipucuna `Space zıpla` ekle; `lore_point.gd`'ye `interact_label` ekleyip `Telescope`→`"Kırık Dürbün"`, `VineSign`→`"Sarmaşık İzi"` yap; `awakening_passage` `LessonStepHigh` için `passage_step_high` Günlük ipucu ekle; `awakening` `ForbiddenCrystal` parıltısını sakinleştir. |
| **`M-P2-06`** | `D1b-11` | `scripts/world/memory_seal_point.gd` (31 aktif odada `0` örnek) | Ele geçirilme sonrası `50.0` lanette kalan oyuncuya bilinçli arınma sunmak için 2–3 ana ara odaya (ör. `decay_garden`, `experiment_circuit`, `mirrors_shrine`) `memory_seal_point` yerleştir veya arınma mekaniğini sadeleştir. |
| **`M-P2-07`** | `D2a-13` | `scripts/world/dial_puzzle.gd:68, 120-140, 165-170` | `is_dial_aligned()` içinde `if _trial_index >= 0: return false` kontrolünü `if _solved:` önüne al; `_exit_tree()`'de `room_changed` kopar; `SaveManager.applying_save` iken `mark_solved()` yerine sessiz durum eşitle. |
| **`M-P2-08`** | `D2a-14`, `D2b-16` | `scripts/world/s_room_shrine.gd:74-99`, `scripts/story/shilda_garden_trust.gd:50-68` | `s_room_shrine`: `if _busy or DialogueManager.is_open: return` ve kapanış diyaloğu bitmeden `_busy = false` yapma; `shilda_garden_trust.gd:54`: `add_vigil_trust(1)` çağrısını `if ok and is_inside_tree():` içine taşı. |
| **`M-P2-09`** | `D2b-13` | `scripts/world/echo_altar.gd:94-151, 381-405` | `sync_from_state()` ekle ve `PuzzleManager.puzzle_solved` dinleyerek `mirrors_unbroken_mimic` çözülünce sunak etiketini güncelle. |
| **`M-P2-10`** | `D2b-14` | `scripts/autoload/save_manager.gd:695-705` | `_deserialize_progress()` tip zorlama listesine `relics`, `evidence`, `memories`, `nooks`, `hint_visits` ekle. |
| **`M-P2-11`** | `D2b-15` | `scripts/autoload/audio_manager.gd:775-777`, `scripts/ui/cinematic_overlay.gd` | Sinematik oynarken `MusicBed`'i `-6 dB` kıs, çatışma ve lanet katmanlarını yumuşakça bastır; bitiş/`_exit_tree`'de geri aç. |
| **`M-P2-12`** | `D2a-16`, `D2b-18` | `scripts/dev/{retired_compat_lib,paket_b_canon_audit,curse_reload_audit,release_audit,final_sequence_audit}.gd`, `scenes/rooms/core_bloom_garden.tscn:106-109` | **6 Audit Kör Noktasını Kapat:** (1) 16 emekli oda için gerçek disk JSON + `CurseManager._reload_committed()` + ceset/günlük göç testi; (2) `CinematicOverlay` canlı örnekleme + skip/death/reset/`go_back` testi; (3) `AudioManager.debug_force_enable()` + aktif `_combat_player` + `shutdown_for_quit()` `ObjectDB=0` testi; (4) `JournalUI`/`JournalMap`/`EndingManager.prep_status()`/`Timeline` hayalet-oda & spoiler testi; (5) `fast_travel`/`_run_door_travel` + `new_game()` & `CoreDefense` iptal eşzamanlılık testi; (6) `release_audit.gd` statik emekli `PUZZLE_SOURCE` temizliği ve `core_bloom_garden` test bypass'ının ayrılması. |
| **`M-P2-13`** | `D3a-19/23`, `D3b-17`, `E2-04/08/14/19/20/21` | `scripts/ui/cinematic_overlay.gd:45,49`, `data/dialogue/{decay_garden,decay_shilda_wall,library_clockroom,mirrors_gallery,mirrors_1927}.json`, `scripts/story/story_beat.gd:252-257`, `scripts/ui/journal_ui.gd:483,498`, `scripts/world/corpse.gd:564`, `scripts/autoload/echo_manager.gd:191` | Türkçe AI-slop temizliği: uzun tire (`—`) istilasını doğal Türkçe noktalamaya çevir; `"Oda hatırlıyor / Oda unutmaz"` mottosunu 3–4 kilit anla sınırla; aktif diyaloglardaki zorlama duyusal ekleri ve `story_beat.gd:257` `"Bir gölgeden ancak bu gelirdi"` satırını sadeleştir. |
| **`M-P2-14`** | `D3a-20`, `D3b-16/17`, `E2-03` *(aktif karşılık)* | `scripts/world/{echo_point,echo_interactable,lore_point,ordered_relic,interact_glow,code_seal_base,s_room_shrine}.gd`, `scripts/story/campaign_objectives.gd:17,38`, `scenes/rooms/experiment_intake.tscn:30` | 3-terimli sözlük (`Ses İzi` / `Yankı` / `Kayıt`); `code_seal_base.gd:95` → `"Doğru sayı buydu: %s."`; tüm metinlerde tek TDK `silüet` ve tek tırnak standardı; aktif `s_room_shrine.gd:19` ve `experiment_intake.tscn:30`'daki `"Müdür"` → `"Kurucu"`. |
| **`M-P2-15`** | `D3a-21/22/24`, `D3b-18`, `E2-19` | `data/dialogue/mirrors_gallery.json:24`, `scripts/story/{campaign_objectives.gd:40,page_order_puzzle.gd:62-64,story_beat.gd:80-240}`, `scenes/rooms/mirrors_labyrinth.tscn:97`, `scripts/autoload/soul_manager.gd:96` | `mirrors_gallery.json:24` `deaths == 0` koruması (`maxi(1, deaths)` veya yedek satır); `core_seal_chamber` hedefinden `"sonra kayda dokun"` çıkarılsın; `page_order_puzzle.gd:62` koşul/mesaj hizalansın; `mirrors_labyrinth.tscn:97` "tuğla" notu anlaşılır kılınsın; `story_beat.gd` ölü bloklar ve `soul_manager.gd:96` `3/9` yorumu (`3/7`) temizlensin. |
| **`M-P2-16`** | `D4a-13/15`, `D4b-11/14` | `scripts/world/{room_backdrop,room_polish,dash_line,room_transition}.gd`, `scenes/rooms/{awakening_s_room,decay_greenhouse,mirrors_gallery,core_bloom_garden}.tscn` | `room_polish.gd:135` `"Beden: N"` etiketine outline+çerçeve; `dash_line.gd` (`30_core_bloom_garden`) 3 ince çizgi yerine `25_mirrors_shrine` piksel bariyer dokusu; `soul_seal`/gölge düşman kenar kontrastı; kapı `[E] Geç` hafif scrim; `05_awakening_s_room` defteri kitaplıktan boş zemine kaydır; `17_experiment_intake` polaroid çerçeve tutarlılığı. |
| **`M-P2-17`** | `D4a-16`, `D4b-12` | `assets/portraits/portrait_{noroi_sad,shilda*}.png`, `scripts/ui/cinematic_overlay.gd:26`, `scripts/autoload/mobile_input_manager.gd:276-285` | `portrait_noroi_sad.png` sağ kulak kırmızı boya sızıntısı + gri arka plan (`#221B27` yap) + kaş hüzün ifadesi; `portrait_shilda*.png` madalyon sol zambak `%6` padding; `SKIP_GRACE_SEC` `0.18 → 0.55 sn` (mobilde yanlışlıkla tek dokunuş iptalini azalt); `_show_back_hint()` etiketine `UiTheme.apply_outlined`. |
| **`M-P2-18`** | `D4b-09` *(P1→P2)* | `scripts/ui/hud_controller.gd:521-562` | `_place_choice_box()` içine `sa.end.y` alt sınır kelepçesi / daraltma / `ScrollContainer` ekle (v1.22.0'da max 2 seçenek olduğu için şu an taşmıyor, ama 3–4 seçenek veya yüksek mobil `safe_area` için savunmacı koruma). |

---

## 5. Reddedilen Yanlış Alarmlar & Çözülen Çelişkiler Tablosu

### 5.1 Reddedilen Yanlış Alarmlar / Ölü-Set Bulguları (8 Tam Red + 1 Sentetik Önem Düşürme)

| Ajan / ID | İddia Edilen Önem & Konum | Karar | Gerçek Kod / Canlı Ekran Kanıtı |
|---|---|---|---|
| `E2-03` | `P2` · `scripts/world/memory_shrine.gd:36` (`"Müdür"`) | **REDDEDİLDİ (Emekli betik)** | `memory_shrine.gd` yalnızca emekli `mirrors_dual.tscn`'de bağlıdır (31 aktif odada `0` örnek). Aktif oyundaki gerçek `"Müdür"` kaynakları `s_room_shrine.gd:19` ve `experiment_intake.tscn:30` olup `M-P2-14`'e taşındı. |
| `E2-05` | `P2` · `data/dialogue/awakening_vigil.json:18-19` (`vigil_log`) | **REDDEDİLDİ (Ölü JSON seti)** | `vigil_log` hiçbir aktif sahne/betikten çağrılmıyor (`18/29` yetim set). Yalnız yeniden bağlanırsa `M-P1-19` kapsamında düzenlenir. |
| `E2-06` | `P2` · `data/dialogue/decay_greenhouse.json:23,25` (`greenhouse_glass`) | **REDDEDİLDİ (Ölü JSON seti)** | `greenhouse_glass` aktif oyunda hiç çağrılmıyor (yetim set). |
| `E2-07` | `P2` · `data/dialogue/decay_vines.json:5` (`vine_hold`) | **REDDEDİLDİ (Ölü JSON seti)** | `vine_hold` aktif oyunda hiç çağrılmıyor (yetim set). |
| `E2-13` | **`P1`** · `data/dialogue/library_clockroom.json:21-22` (`clock_pendulum`) | **REDDEDİLDİ (Ölü JSON seti)** | Shilda'ya `"süzülüyorsun"` diyen `clock_pendulum` seti hiçbir aktif sahneden çağrılmıyor; aktif `P1` değildir. |
| `E2-15` | `P2` · `data/dialogue/experiment_cells.json:7-9` (`cells_glimpse`) | **REDDEDİLDİ (Ölü JSON seti)** | `cells_glimpse` aktif oyunda hiç çağrılmıyor (yetim set). |
| `E2-16` | `P2` · `data/dialogue/library_forbidden_wing.json:6,8` (`forbidden_shelf`) | **REDDEDİLDİ (Ölü JSON seti)** | `forbidden_shelf` aktif oyunda hiç çağrılmıyor (yetim set). |
| `E2-18` | **`P1`** · `data/dialogue/mirrors_gallery.json:8-13` (`reflections`) | **REDDEDİLDİ (Ölü JSON seti)** | `reflections` seti aktif oyunda hiç çağrılmıyor (raporun kendisi de "(ölü set)" notunu düşmüş); aktif `P1` değildir. |
| `D4b-09` | **`P1`** · `scripts/ui/hud_controller.gd:521-562` (4 seçenek alt taşma) | **DÜŞÜRÜLDÜ (`P1 → P2`, Sentetik)** | Repo genelinde `DialogueManager.ask(` yalnız 2 yerde çağrılır (`keeper_controller.gd:885` ve `core_bloom_garden.tscn:151`) ve **ikisi de 2 seçeneklidir** (`y = 195..279 < 360`, taşma yok). 4 seçenekli sentetik test bulgusu savunmacı `M-P2-18` (`P2`) olarak ayrıldı. |

### 5.2 Çözülen Ajan Çelişkileri & Olgusal Düzeltmeler

| Konu | Çelişen Ajanlar | Bağımsız Doğrulama Sonucu (Kesin Gerçek) |
|---|---|---|
| **1. `experiment_quarantine` `P0` softlock** | `D1b-01` (`P0`, 16/16 fail) vs `D1a` (`P0` saymadı) | **`P0` KESİN DOĞRULANDI (`M-P0-01`).** Sahnede `BloodThorn` yok, `Cloud` 0 ceset bırakıyor ve laneti `50.0` yapıyor. Nüans: yalnız `curse = 0.0` + kare-kusursuz 3× dash `96.5` lanetle kıl payı geçebiliyor (`max_x=857.4`), ama normal koşuda `curse=0`'da bile fail (`max_x=823.5`) ve `curse >= 4.0` veya ele geçirme sonrası `50.0` lanette **%100 softlock** + odanın mekaniği tamamen kırık. |
| **2. `ParallaxFront` havada oda sayısı & piksel** | `D4a-02` (`16/31` oda, `~33 px`) vs `D4b-03` (`20/31` oda, `60–95 px`) | **GERÇEK: `21 / 31` ODA (`M-P1-21`).** Ölçüm birimi farkı (`640×360` oyun-px vs `1920×1080` 3× ekran-px): `library` (5) + `experiment` (5) + `mirrors` (6) = `16` odada **`34` oyun-px (`~102 px @1080p`)**; ayrıca `core` (**5** odanın tamamı) `core/front.png` sağ zambak tarhında **`23` oyun-px (`~69 px @1080p`)** havada (`28`/`29`'da ek olarak `core/mid.png` havada). |
| **3. `ODA 01` `CorpsePlate` onboarding ipucu** | `D1a-04` (`P1`, %100 ölü kod) vs `D1b` tablo s.237 ("yön ipucu OK") | **`D1a-04` DOĞRU (`M-P1-07`).** Canlı test: `mask=65, accept_player=false, dialogue_open=false, _plate_hint_shown=false`. `D1b` yorumu okuyup canlı doğrulamamıştı. |
| **4. `awakening_balcony` Dürbün & `"7"` hanesi** | `D4b-01` (`"7"` öğrenilir → `Mühür: 7-?-?`) vs `D1a/D1b/E3` (`Mühür: ?-?-?`) | **`D1a/D1b/E3` DOĞRU (`M-P1-01`).** Canlı test: `Telescope` `lore_id=&"balcony_view"` kullanır (`balcony_telescope` yankısı hiçbir aktif sahnede yok); `has_digit_7_after=false`, Günlük kalıcı `Mühür: ?-?-?` gösterir. |
| **5. Aktif `NookRecord` sayısı** | `D4a-01` (`TOTAL=4` yap, 4 aktif Nook) vs `D1a/D1b/D4b` (`0` aktif Nook) | **GERÇEK: `0` AKTİF `NookRecord` (`M-P1-03`).** 31 aktif `.tscn` taraması `[]` döndürdü; harita elmasları 4'e düşürülmemeli, tamamen kaldırılmalı. |
| **6. Çukur ölümü fizik flushing etkisi** | `D1a-05` (`P1`, ceset kalıcı taşınamaz) vs `E1-02` (`P2`, doğuşta düzelir) | **KÖK NEDEN AYNI (`M-P1-08`), ETKİ `E1-02` GİBİ:** 9 Godot motor hatası + ölüm sekansı boyunca geçici sunucu desync'i doğrulandı; ancak `[TEST4_POST_REBIRTH]` doğuşta `rebuild_world_corpses()`'ın `one_way` ve `monitorable`'ı düzelttiğini kanıtladı. |
| **7. `31_core.png` görsel durumu** | `D4a` ("Temiz — en güçlü kompozisyon") vs `D4b-05` ("gökyüzü zincirleri + havada zambak") | **`D4b-05` DOĞRU (`M-P1-21`, `M-P1-22`).** `31_core.png` doğrudan açıldı: `ChainsL/R` açık kızıl tutulma gökyüzünden boşlukta sarkıyor ve sağ `core/front.png` zambak tarhı havada. |
| **8. `cs03_subject_14.png` `"|A"` AI imzası** | `D4b-07` (`"|A"` AI imzası) vs `D4a-09` ("beyaz A çizgi artığı") | **İKİSİ DE DOĞRU (`M-P1-26`).** PNG doğrudan açıldı: `x≈385, y≈315` pelerin eteğinde beyaz `"|A"` AI monogramı açıkça duruyor. |
| **9. Yetim aktif JSON diyalog seti sayısı** | `D3a-14` (`18/31 = %58`) vs `E2-17` ("20 set") | **GERÇEK: `18 / 29` SET (`%62,1`) + `5` EMEKLİ JSON (`M-P1-19`).** 16 aktif JSON'da tam 29 set var (11 çağrılan, 18 yetim). |

---

## 6. Mantıklı, Dosya-Çakışmasız Uygulama Planı (`Dalga 1 → Dalga 2 → Dalga 3`)

Her dalga içindeki paketler (`W*`) **%100 dosya-çakışmasız** tasarlanmıştır; bir dalganın tüm paketleri aynı anda paralel alt ajanlara verilebilir. Bir sonraki dalgaya yalnız önceki dalganın doğrulama kapısı geçince başlanır.

### Dalga 1 — `P0` Acil Debug & Hikâye Kırıkları (4 Paralel Paket · Sıfır Dosya Çakışması)

| Paket | Kapsadığı Bulgular | Yalnızca Dokunduğu Dosyalar (Disjoint) |
|---|---|---|
| **`W1A`** | `M-P0-01` (`experiment_quarantine` softlock) | `scenes/rooms/experiment_quarantine.tscn`, `scripts/autoload/puzzle_manager.gd` *(yalnız `experiment_quarantine_done` ipucu)* |
| **`W1B`** | `M-P0-02` (`_reload_committed`) + `M-P0-03` (`UiGate`, `fast_travel`/`_run_door_travel`) | `scripts/autoload/curse_manager.gd`, `scripts/autoload/save_manager.gd`, `scripts/autoload/ui_gate.gd`, `scripts/autoload/room_manager.gd` |
| **`W1C`** | `M-P0-04` (`CoreDefense` + `FinalSequence`) + `M-P0-07` (`apart` final) + `M-P0-06` *(yalnız final replikleri)* | `scripts/world/core_defense.gd`, `scripts/autoload/ending_manager.gd`, `scripts/story/final_sequence.gd`, `scenes/rooms/core_bloom_garden.tscn` |
| **`W1D`** | `M-P0-05` (Zaman Çizelgesi spoiler) + `M-P0-06` (`X` / `cs04_night_1927` sırası) | `scripts/ui/journal_ui.gd`, `scripts/autoload/game_state.gd`, `data/dialogue/experiment_intake.json`, `scenes/rooms/experiment_intake.tscn`, `scenes/rooms/mirrors_1927.tscn`, `data/dialogue/mirrors_1927.json`, `scripts/ui/cinematic_overlay.gd` *(yalnız `cs04` altyazısı)* |

**Dalga 1 Sonu Zorunlu Doğrulama Komutu:**
```bash
mkdir -p /tmp/trr_w1/xdg /tmp/trr_w1/cache && export PATH="$HOME/.local/bin:$PATH" XDG_DATA_HOME="/tmp/trr_w1/xdg" XDG_CACHE_HOME="/tmp/trr_w1/cache" TORIMON_TEST=1 TORIMON_FRESH=1
godot --headless --path . -s res://scripts/dev/paket_b_canon_audit.gd
godot --headless --path . -s res://scripts/dev/curse_death_concurrency_stress_audit.gd
godot --headless --path . -s res://scripts/dev/final_sequence_audit.gd
godot --headless --path . -s /tmp/trr_v122_consolidator/verify_runtime.gd
```
*(Hedef: `failures=0`, `experiment_quarantine` diken+bulut geçişi `PASS`, `TEST7_UIGATE` reset sonrası `is_cutscene=false`, 16 emekli oda committed save + Lanet 100 hepsi doğru hedef odada ve sınır içinde, yeni oyunda Zaman Çizelgesi 1921/1927/1995 kilitli `Henüz açılmadı.`, `FinalSequence` sahne değişiminde 0 error / 0 RID leak.)*

---

### Dalga 2 — `P1` Hayalet-Oda, Mantık/Debug, Kanon Akışı & Görsel-UI (5 Paralel Paket · Sıfır Dosya Çakışması)

| Paket | Kapsadığı Bulgular | Yalnızca Dokunduğu Dosyalar (Disjoint) |
|---|---|---|
| **`W2A`** | `M-P1-01`, `M-P1-02`, `M-P1-03`, `M-P1-09`, `M-P1-10`, `M-P1-15` *(hedef/ipucu)*, `M-P1-18` *(`journal_ui`)* | `scripts/ui/journal_map.gd`, `scripts/ui/journal_ui.gd`, `scripts/world/nook_record.gd`, `scripts/world/room_transition.gd`, `scripts/world/vine_puzzle_lever.gd`, `scripts/autoload/puzzle_manager.gd`, `scripts/story/campaign_objectives.gd`, `scripts/autoload/ending_manager.gd`, `scenes/rooms/decay_shilda_wall.tscn`, `scenes/rooms/decay_weight.tscn`, `scenes/rooms/mirrors_gallery.tscn` |
| **`W2B`** | `M-P1-04`, `M-P1-05`, `M-P1-06`, `M-P1-08`, `M-P1-11`, `M-P1-12`, `M-P1-13`, `M-P1-16`/`18` *(`keeper`/`corpse`)* | `scripts/autoload/save_manager.gd`, `scripts/autoload/game_state.gd`, `scripts/autoload/audio_manager.gd`, `scripts/autoload/death_manager.gd`, `scripts/world/soul_enemy.gd`, `scripts/world/built_room.gd`, `scripts/world/corpse.gd`, `scripts/world/ordered_relic.gd`, `scripts/keeper/keeper_controller.gd`, `scripts/ui/cinematic_overlay.gd` |
| **`W2C`** | `M-P1-07`, `M-P1-14`, `M-P1-16`, `M-P1-17`, `M-P1-18`, `M-P1-19` *(4 omurga JSON metni)* | `scripts/story/awakening_room.gd`, `scripts/story/page_order_puzzle.gd`, `scripts/story/decay_flower_evidence.gd`, `scripts/story/story_beat.gd`, `scripts/world/s_room_shrine.gd`, `scripts/world/cracked_wall.gd`, `scripts/world/echo_altar.gd`, `scripts/autoload/curse_manager.gd`, `scenes/rooms/awakening_balcony.tscn`, `scenes/rooms/awakening_s_room.tscn`, `scenes/rooms/decay_vines.tscn`, `scenes/rooms/decay_greenhouse.tscn`, `scenes/rooms/experiment_cells.tscn`, `scenes/rooms/experiment_authority.tscn`, `data/dialogue/decay_greenhouse.json`, `data/dialogue/library_clockroom.json`, `data/dialogue/experiment_intake.json`, `data/dialogue/core_threshold.json`, `data/dialogue/core_memory_vault.json` |
| **`W2D`** | `M-P1-20`, `M-P1-22`, `M-P1-14`/`15` *(`library_forbidden_wing`)*, `M-P1-19` *(4 omurga `lore_point` sahne bağlantısı)* | `scenes/rooms/mirrors_labyrinth.tscn`, `scenes/rooms/mirrors_shrine.tscn`, `scenes/rooms/library_forbidden_wing.tscn`, `scenes/rooms/library_witness.tscn`, `scenes/rooms/library_clockroom.tscn`, `scenes/rooms/library_hall.tscn`, `scenes/rooms/experiment_intake.tscn`, `scenes/rooms/core_threshold.tscn`, `scenes/rooms/core_memory_vault.tscn`, `scenes/rooms/core.tscn`, `scenes/rooms/awakening_passage.tscn`, `scripts/autoload/soul_manager.gd` |
| **`W2E`** | `M-P1-21` (`ParallaxFront`), `M-P1-24` (`InteractGlow`), `M-P1-25` (HUD/Mobil/Başlık) | `scripts/world/room_atmosphere.gd`, `scripts/world/interact_glow.gd`, `scripts/ui/hud_controller.gd`, `scripts/ui/hud_touch_button.gd`, `scripts/ui/title_screen.gd`, `scripts/autoload/mobile_input_manager.gd`, `scenes/ui/hud.tscn` |

**Dalga 2 Sonu Zorunlu Doğrulama Komutu:**
```bash
mkdir -p /tmp/trr_w2/xdg /tmp/trr_w2/cache && export PATH="$HOME/.local/bin:$PATH" XDG_DATA_HOME="/tmp/trr_w2/xdg" XDG_CACHE_HOME="/tmp/trr_w2/cache" TORIMON_TEST=1 TORIMON_FRESH=1
godot --headless --path . -s res://scripts/dev/room_graph_audit.gd
godot --headless --path . -s res://scripts/dev/mobile_layout_audit.gd
godot --headless --path . -s res://scripts/dev/story_flags_audit.gd
godot --headless --path . -s res://scripts/dev/door_controls_audit.gd
godot --headless --path . -s /tmp/trr_v122_consolidator/verify_runtime.gd
```
*(Hedef: `TEST1_AWAKENING_PLATE` `_plate_hint_shown=true`; `TEST4_PIT_DEATH` **0** Godot flushing hatası; `TEST5_GHOST_COMBAT` `engaged=[]`; `TEST6_MULTISTEP` 4/4 odada dolu 2. adım ipucu; `AudioManager.shutdown_for_quit()` `--verbose` ile 0 ObjectDB / 0 resource leak; 31/31 oda ekran görüntüsü yeniden çekilip `02`, `07`, `11`, `12`, `13`, `15`, `16`, `24`, `28`, `29`, `31` görsel onayı.)*

---

### Dalga 3 — Görsel/Asset Rötuşları, Türkçe AI-Slop, Emekli Temizlik & Regresyon Zırhı (4 Paralel Paket · Sıfır Dosya Çakışması)

| Paket | Kapsadığı Bulgular | Yalnızca Dokunduğu Dosyalar (Disjoint) |
|---|---|---|
| **`W3A`** | `M-P1-26`, `M-P1-23`, `M-P2-02` *(görsel)*, `M-P2-16`, `M-P2-17` *(portre)* | `assets/cinematics/cs01..cs04.{png,ogv}`, `assets/portraits/portrait_{unknown,x,noroi_sad,shilda*}.png`, `assets/trr_refresh/library/clock_{1927,1995}.png`, `scripts/world/curse_cloud.gd`, `scripts/world/dash_line.gd`, `scripts/world/room_polish.gd`, `scripts/world/reset_lever.gd`, `scripts/world/lore_point.gd` |
| **`W3B`** | `M-P2-01`, `M-P2-03`, `M-P2-05`, `M-P2-06`, `M-P2-07`, `M-P2-08`, `M-P2-09`, `M-P2-10`, `M-P2-11`, `M-P2-17` *(kod)*, `M-P2-18` | `scripts/world/vine_gate.gd`, `scripts/world/dial_puzzle.gd`, `scripts/world/core_crystal.gd`, `scripts/world/code_seal_base.gd`, `scripts/world/blood_thorn.gd`, `scripts/world/pressure_plate.gd`, `scripts/story/shilda_garden_trust.gd`, `scripts/player/soul_slash_wave.gd`, `scripts/camera/follow_camera.gd`, `scripts/ui/hud_controller.gd`, `scripts/autoload/audio_manager.gd`, `scripts/autoload/save_manager.gd`, `scripts/autoload/mobile_input_manager.gd`, `scripts/ui/cinematic_overlay.gd` |
| **`W3C`** | `M-P2-04` *(emekli dosyalar)*, `M-P2-13`, `M-P2-14`, `M-P2-15` | `data/dialogue/*.json` *(aktif slop temizliği + 5 emekli JSON temizliği)*, 16 emekli `scenes/rooms/*.tscn` & 6 emekli `scripts/world/*.gd` *(Karar 2'ye göre)*, `scripts/main.gd`, `scripts/autoload/echo_manager.gd`, `scripts/world/unbroken_confrontation.gd` |
| **`W3D`** | `M-P2-12` (Audit Kör Noktaları & Yeni Regresyon Paketi) | `scripts/dev/retired_compat_lib.gd`, `scripts/dev/paket_b_canon_audit.gd`, `scripts/dev/curse_reload_audit.gd`, `scripts/dev/release_audit.gd`, yeni `scripts/dev/v122_regression_audit.gd` |

**Eklenecek Yeni Regresyon Testleri (`scripts/dev/v122_regression_audit.gd` — `W3D`):**
1. `test_quarantine_thorn_and_cloud()`: `experiment_quarantine` 3 ruh silinmiş + `curse = 50.0` iken dikenle ceset bırakıp bulutu geçme ve `Cassette` alma (`M-P0-01`).
2. `test_retired_16_committed_possession()`: 16 emekli odanın tamamı için diskte gerçek `torimon_save.json` yazıp `load_game()` + `CurseManager._reload_committed()` → doğru aktif oda, `in_bounds`, `is_on_floor`, emekli ceset kotası `0`, `s_diary` çift sayım yok (`M-P0-02`, `M-P1-04`).
3. `test_travel_and_uigate_reset_races()`: `fast_travel()` / `_run_door_travel()` ortasında `new_game()` / ölüm / `CinematicOverlay` → 0 oda kaçırma, `UiGate.is_cutscene()==false`, 0 freed-tween hatası (`M-P0-03`, `M-P1-05`).
4. `test_core_defense_and_final_teardown()`: `CoreDefense._finish()` sırasında ölüm/ele geçirme finali başlatmamalı; `FinalSequence` ortasında sahne değişimi 0 crash / 0 RID / 0 ObjectDB (`M-P0-04`).
5. `test_ghost_ui_and_timeline_spoilers()`: Taze oyunda `JournalUI` Zaman Çizelgesi 0 spoiler + `"Mühür: ?-?-?"` yok + Haritada `0` hayalet Nook elması + %100 oyunda Uyanış mührü `true` + `prep_status().weight/code == true` (`M-P0-05`, `M-P1-01/02/03`).
6. `test_audio_ghost_combat_and_quit_leak()`: Pasif odadaki `SoulEnemy.is_engaged() == false`; aktif `_combat_player` ile `shutdown_for_quit()` sonrası `--verbose` `0 ObjectDB` + `0 resource leak` (`M-P1-06`).
7. `test_pit_death_zero_flush_errors()` + `test_awakening_plate_onboarding()` + `test_multistep_hints_when_door_locked()` (`M-P1-07/08/10`).

**Dalga 3 Sonu Tam Sürüm Doğrulama Komutu:**
```bash
mkdir -p /tmp/trr_w3/xdg /tmp/trr_w3/cache && export PATH="$HOME/.local/bin:$PATH" XDG_DATA_HOME="/tmp/trr_w3/xdg" XDG_CACHE_HOME="/tmp/trr_w3/cache" TORIMON_TEST=1 TORIMON_FRESH=1
godot --headless --path . -s res://scripts/dev/v122_regression_audit.gd --verbose
godot --headless --path . -s res://scripts/dev/paket_b_canon_audit.gd
godot --headless --path . -s res://scripts/dev/e2e_runner.gd
godot --headless --path . -s res://scripts/dev/release_audit.gd
```

---

## 7. Kullanıcı Onayı Gereken Kararlar (Somut Seçenekler & Öneri)

Aşağıdaki 4 mimari/tasarım kararında varsayım yapmadan onayınız gerekiyor:

### Karar 1 — `ODA 19 · experiment_quarantine` `P0` Softlock Çözümü (`M-P0-01`)
- **Seçenek A *(Önerilen)*:** `core_threshold.tscn` desenini birebir uygula — bulutun soluna (`x=440`, `anchor_x=660`, `hold_corpse=true`) `BloodThorn` ekle, `Cloud.safe_radius = 185.0` yap (360 px bulutu tek cesetle temiz geçilsin) ve tabela/Günlük ipucunu güncelle.
  - *Artı:* Tüm oyundaki v3 `"100 lanet = ele geçirilme"` kuralını bozmaz, odanın `"bedenini kalkan yap"` anlatısını eksiksiz yaşatır, mobil ve PC'de %100 softlock-safe.
  - *Eksi:* `core_threshold` (ODA 26) ile mekanik olarak benzerleşir (ancak Karantina zaten bu mekaniği ilk öğreten oda olarak tasarlanmıştı).
- **Seçenek B:** `Cloud` genişliğini `360 → 190 px` ve `curse_per_second = 35` yaparak dash/koşma ile cesetsiz geçilebilir yap.
  - *Artı:* Hızlı sahne düzenlemesi.
  - *Eksi:* Odanın tabelası, `BodyMark` işareti ve `Denek 12` kasetinin ("ölü bedenler lanete kalkan") hikâye-mekanik bağını bozar.
- **Seçenek C:** `CurseCloud`'a `lethal_on_max = true` bayrağı ekleyip yalnız bu odada Lanet 100'de ölüm+ceset üret.
  - *Artı:* Mevcut tabela/ipucu metni değişmeden kalır.
  - *Eksi:* Oyunun genel Lanet 100 = Ele Geçirilme kuralıyla çelişir, oyuncuyu şaşırtır.

### Karar 2 — Diskte Kalan 16 Emekli `.tscn`, 5 Emekli JSON ve 6 Emekli Betiğin Akıbeti (`M-P2-04`)
- **Seçenek A *(Önerilen)*:** `git` geçmişinde zaten korundukları için diskten **tamamen sil** (`RETIRED_ROOM_FALLBACK` ve `SaveManager` v1.21.2 göç tabloları korunur).
  - *Artı:* APK/repo temizlenir; gelecekteki ajanların emekli sahneyi/betiği aktif sanma olasılığı sıfırlanır.
  - *Eksi:* Eski sahnelere bakmak gerekirse `git show 1c34fb2:...` gerekir.
- **Seçenek B:** `docs/archive/retired_v121/` altına taşıyıp içine `.gdignore` koy.
  - *Artı:* Diskte kolay başvuru kaynağı kalır, Godot kaynak taramasına girmez.
  - *Eksi:* Repo içinde kullanılmayan dosya kalabalığı sürer.

### Karar 3 — 21/31 Odadaki Havada Asılı `ParallaxFront` Düzeltme Yöntemi (`M-P1-21`)
- **Seçenek A *(Önerilen)*:** `room_atmosphere.gd` içinde `front.png`'nin sol (`0..320`) ve sağ (`320..640`) yarılarını `region_enabled = true` ile iki ayrı `Sprite2D` olarak kendi gerçek taban satırlarına (`y = 284`) oturt + `core/mid.png` için `_curate_middle_plane` dalı ekle.
  - *Artı:* Sıfır raster yeniden çizim riski; 21/31 odanın tamamı tek kod değişikliğiyle piksel-hassas zemine oturur ve geri alınması kolaydır.
  - *Eksi:* Sol kapı (`x=40`) arkasındaki sol yarı dekorlar için X kaydırma/kırpma ayarı gerekebilir.
- **Seçenek B:** 4 (veya 6) `assets/backgrounds/*/front.png` dosyasını Python/piksel düzenleme ile doğrudan sol/sağ aynı `y = 284` tabanına hizalayıp kaydet.
  - *Artı:* Ek düğüm/draw-call maliyeti sıfır; `awakening` ve `decay`'deki 10 px'lik ufak fark da tek seferde biter.
  - *Eksi:* Ham PNG dosyalarını değiştirir; görsel yeniden kontrol gerektirir.

### Karar 4 — Kurucu `X` / `1927` İfşa Sırası & 18 Yetim JSON Diyalog Seti (`M-P0-06`, `M-P1-19`)
- **Seçenek A *(Önerilen)*:** `X` harfini `experiment_intake`'ten çıkarıp `"Kurucu"` yap; `cs04_night_1927`'yi `mirrors_1927` diyalogundan **sonraya** al ve altyazıda `"camın ardındaki siluet"` kullan; Final `final_sequence.gd:107` sorusunu `"Bizi içeride kasten mi bıraktınız?"` yap; 18 yetim JSON setinden yalnız **4 omurga seti** (`clock_photo`, `intake_ledger`, `threshold_stone`, `vault_dust`) temizleyip aktif odalara bağla, kalan 14 gereksiz seti sil.
  - *Artı:* Tüm kanon sürpriz sırası (R6 → R8 → R10 → R11 → R12) tek çizgide oturur, ölü JSON şişkinliği temizlenir.
  - *Eksi:* 4 aktif odaya 4 küçük `lore_point` eklenmesi gerekir.
- **Seçenek B:** Yalnız `X` / `cs04` / Final metin çelişkilerini düzelt, 18 yetim JSON setinin tamamını sil (mevcut sahne içi diyalogları dondur).
  - *Artı:* En küçük değişiklik yüzeyi.
  - *Eksi:* R6 (`clock_photo`), 13 denek (`intake_ledger`) ve kıymık ısınması (`threshold_stone`) oyunda eksik kalır.
