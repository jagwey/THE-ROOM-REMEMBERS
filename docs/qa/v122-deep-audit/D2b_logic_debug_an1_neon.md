# D2b — Kod Mantığı, Mekanikler, 47→31 Save Göçü, Sinematik/Ses & Derin Runtime Debug Raporu

- **Hedef Sürüm:** THE ROOM REMEMBERS `v1.22.0` (`1c34fb2`)
- **Motor:** Godot `4.7.2.stable.official.ed1daf0bf` (headless izole çalışma: `/tmp/trr_v122_d2b/{xdg,cache}`)
- **Kapsam:** `scripts/autoload/*`, `scripts/main.gd`, `scripts/player/*`, `scripts/keeper/*`, `scripts/world/*`, `scripts/story/*`, `scripts/ui/cinematic_overlay.gd`, `scripts/audio/*` (ve etkileşen `scripts/ui/{hud_controller,journal_ui,journal_map,session_menu}.gd`, `scenes/rooms/*.tscn`)
- **Yöntem:** Salt-analiz (oyun dosyalarına dokunulmadı) + 4 bağımsız canlı Godot stres paketi (`test_suite_1_migration.gd`, `test_suite_2_v2.gd`, `test_suite_3_v2.gd`, `test_suite_4_deep_edges.gd`) + `--verbose` ObjectDB/RID sızıntı analizi + mevcut `scripts/dev/paket_b_canon_audit.gd` kör nokta karşılaştırması.

## Özet Tablo

| Önem | Adet | Bulgu Kimlikleri |
| --- | ---: | --- |
| **P0** | 3 | `D2b-01`, `D2b-02`, `D2b-03` |
| **P1** | 10 | `D2b-04`, `D2b-05`, `D2b-06`, `D2b-07`, `D2b-08`, `D2b-09`, `D2b-10`, `D2b-11`, `D2b-12`, `D2b-18` |
| **P2** | 5 | `D2b-13`, `D2b-14`, `D2b-15`, `D2b-16`, `D2b-17` |
| **Toplam** | **18** | — |

### Koşulan Canlı Stres Senaryoları

1. **Suite 1 (`test_suite_1_migration.gd`, `EXIT1=0`):** 16 emekli odanın tamamında v1.21.2 JSON save dosyası yazıp `main.tscn` açılışıyla göç doğrulaması (konum, sınır, zemin, sıkışma, ölüm, diskteki `torimon_save.json` kontrolü); `decay_cistern` → `decay_weight` geri yürüyüş kapı tuzağı; `CurseManager._reload_committed()` göç sonrası regresyonu (`core_ascent` ve `awakening_crypt`); emekli ceset/mühür/7 ruh defteri; `s_diary_1..5` çift sayım testi; aktif oda + emekli `checkpoint_room` karma kayıt testi.
2. **Suite 2 V2 (`test_suite_2_v2.gd`, `EXIT2=0` + `--verbose`):** `CinematicOverlay.play_once()` headless/test kör noktası ve erken `mark_seen`; 4 ara sahnenin (`cs01`..`cs04`) canlı örneklenip `.ogv`/`.png`/`get_stream_length()`/`UiGate`/hızlı atlama doğrulaması; `SkipButton` grace-period bypass; harici `queue_free()` ile `finished` yayım testi; grace-period girdi sızıntısı; `CinematicOverlay` vs `DeathManager.request_death()` ve `SaveManager.reset_all_runtime_state()` çakışması; `experiment_intake` `Coat` diyalog iptaliyle `cs03` tetiklenmesi; `AudioManager.debug_force_enable()` ile sinematik sırasında ses kısma + `shutdown_for_quit()` `_combat_player` ve ObjectDB/RID sızıntı analizi.
3. **Suite 3 V2 (`test_suite_3_v2.gd`, `EXIT3=0`):** %100 tamamlanmış v1.22.0 kaydında `GameState.get_timeline_entries()`, `JournalUI`, `JournalMap`, `EndingManager.prep_status()` hayalet-oda taraması; `RoomManager.fast_travel()` + `SaveManager.reset_all_runtime_state()` yarış durumu; kapı yürüyüşü sırasında `CinematicOverlay` ve ölüm yarışı; `EchoAltar` (`mirrors_unbroken`) `sync_from_state` eksikliği; `DialPuzzle` sinyal temizliği; `SaveManager._deserialize_progress()` tip korumaları; `shilda_garden_trust.gd` iptalde güven puanı çoğalması; `CoreDefense` dalga fail/reset, ele geçirme iptali ve bitiş diyaloğu iptalinde `PART_ONE` yarış durumu + `FinalSequence` sahne sonrası çökme/orphan sızıntısı; `ordered_relic.gd` boş diyalog kilitlenmesi; 31 oda turu orphan düğüm sayımı.
4. **Suite 4 (`test_suite_4_deep_edges.gd`, `EXIT4=0`):** Bozuk JSON kapsayıcı doğrulaması; emekli odalarda kilitli (`anchored`) cesetlerin `MAX_CORPSES` tahliyesinde aktif cesedi silmesi; eşzamanlı iki `CinematicOverlay` ile erken `UiGate` açılması; kapı yürüyüşü tween'inin ölen oyuncuyu `DYING` sırasında sürükleyip ışınlaması; 5 eski `memory_*` günlük göçü ve çift sayım; `KeeperController._vigil_hook` yeniden yükleme bağlantı sayısı; `scripts/dev/paket_b_canon_audit.gd` kör nokta karşılaştırması.

---

## P0 Bulgular (Kritik)

### `D2b-01` [P0 · SOFTLOCK / HAYALET-ODA] `CurseManager._reload_committed()` emekli odalı v1.21.2 committed kaydında `RETIRED_ROOM_FALLBACK`'i yok sayıp oyuncuyu `awakening`'e ham eski koordinatla (oda dışı / kilitli kapı arkası) ışınlıyor

- **Konum:**
  - `scripts/autoload/curse_manager.gd:177-209`
  - `scripts/autoload/save_manager.gd:535-563`
  - `scripts/autoload/room_manager.gd:568-571`
- **Kök Neden:**
  1. v1.21.2'de 16 emekli odadan birinde (ör. `core_ascent`, `awakening_crypt`) committed kayıt (`torimon_save.json`) bırakmış oyuncu v1.22.0'da "Devam Et" dediğinde, `SaveManager._migrate_retired_rooms()` yalnızca **bellekteki** durumu yedek odaya çevirir; diskteki `torimon_save.json` dosyasında `checkpoint_room` hâlâ emekli oda olarak kalır (`disk_cp_room=core_ascent` vb.).
  2. Oyuncu yeni bir Hafıza Mührü yakmadan önce laneti %100'e çıkarırsa `CurseManager._reload_committed()` diskteki `torimon_save.json`'u doğrudan okur (`curse_manager.gd:178`).
  3. Satır `189-191` `RoomManager.resolve_room_id()` çağrısı yapmaz; `not RoomManager.has_room(room)` görünce `room = &"awakening"` yapar (oyuncunun tüm bölge ilerlemesi Uyanış'a atılır).
  4. **Daha tehlikelisi (satır `193-194`):** Oda `&"awakening"` (`bounds = 0..1280`) olarak değiştirilmesine rağmen `pos` hâlâ emekli odanın ham `life["checkpoint"]` koordinatından okunur! Eski oda `awakening`'den genişse (ör. `x=1380.0`) oyuncu doğrudan duvarın/oda sınırının dışına doğar; `x=1180.0` gibi bir koordinatta ise çözülmemiş `DoorGate` (`x=1090.0`) arkasına sıkışır.
- **Canlı Yeniden Üretim Çıktısı (Suite 1):**
  ```text
  MIGRATE_16 room=core_ascent -> active=core_threshold (exp=core_threshold) pos=(150.0,288.0) bounds=(0..960) in_bounds=true on_floor=true stuck=false dying=false disk_cp_room=core_ascent
  --- TEST 2: CurseManager._reload_committed() on migrated v1.21.2 save ---
  BEFORE_POSSESSION room=core_threshold pos=(150.0, 287.9836)
  AFTER_RELOAD_COMMITTED room=awakening pos=(1380.0, 295.0) bounds=[P: (0.0, 0.0), S: (1280.0, 360.0)] out_of_bounds=true
  AFTER_RELOAD_COMMITTED_CRYPT room=awakening pos=(1180.0, 288.0) door_gate_x=1090.0 gate_closed=true spawned_behind_locked_gate=true
  ```
- **Düzeltme Tarifi:**
  1. `curse_manager.gd:188-195` içinde `var was_retired := RoomManager.is_retired_room(room)` kontrolü ekle; `room = RoomManager.resolve_room_id(room)` uygula.
  2. `not RoomManager.has_room(room)` ise `&"awakening"`'e düş ve `room_changed_by_fallback = true` işaretle.
  3. `was_retired` veya `room_changed_by_fallback` true ise (ya da `cp` hedef odanın `bounds.grow(-16.0)` alanı dışındaysa) eski `cp` koordinatını **kesinlikle kullanma**; `pos = RoomManager.get_room_default_checkpoint(room)` ata.
  4. İsteğe bağlı koruma: `SaveManager._migrate_retired_rooms()` emekli oda taşıması yaptıysa, `apply_initial_room` sonrasında committed dosyayı da güvenli yeni `checkpoint`/`checkpoint_room` ile diske senkronize et.

---

### `D2b-02` [P0 · SOFTLOCK / MANTIK] `SaveManager.reset_all_runtime_state()` `UiGate._cutscene_sources` sözlüğünü temizlemiyor; `RoomManager.fast_travel()` sahne sıfırlama/yeni oyun sırasında iptal olmuyor → yeni oyunda kalıcı input softlock + oda kaçırma

- **Konum:**
  - `scripts/autoload/save_manager.gd:77-109` (satır `105`)
  - `scripts/autoload/ui_gate.gd:104-126`
  - `scripts/autoload/room_manager.gd:398-438`
  - `scripts/ui/session_menu.gd:491-502`
- **Kök Neden:**
  1. `SaveManager.reset_all_runtime_state()` satır `105`'te `UiGate.set_cutscene(false)` çağırır. Ancak `UiGate.set_cutscene(false)` (`ui_gate.gd:108`) yalnızca `&"legacy"` anahtarını siler; `_cutscene_sources` içindeki `&"cinematic_overlay"` veya `&"fast_travel"` gibi kaynak anahtarlı kilitleri temizlemez!
  2. `RoomManager.fast_travel()` (`room_manager.gd:398-438`) bir autoload üzerinde çalışır, `FastTravelFade` katmanını `tree.root` altına ekler, `UiGate.push_cutscene(&"fast_travel")` yapar ve `tree.create_tween()` ile `await tw.finished` bekler; hiçbir **nesil sayacı (`_travel_gen`)** veya `reset_registry()` iptal kontrolü yoktur.
  3. Hızlı seyahat kararması sürerken "Yeni Oyun" / "Ana Menüye Dön" (`reset_all_runtime_state()` + `reset_registry()`) tetiklenirse:
     - `UiGate.is_cutscene()` hemen `true` (`{ &"fast_travel": true }`) olarak takılı kalır,
     - `FastTravelFade` `tree.root` üzerinde silinmeden kalır,
     - ~0.36 sn sonra yarım kalan `fast_travel()` coroutine'i uyanıp **taze açılmış yeni oyunda** `enter_room(&"decay_vines")` çağırarak oyuncuyu Uyanış'tan eski hedef odaya ışınlar!
- **Canlı Yeniden Üretim Çıktısı (Suite 2 V2 & Suite 3 V2):**
  ```text
  CS_VS_RESET_RUNTIME ug_is_cutscene_after_reset=true cutscene_sources={ &"cinematic_overlay": true }
  RACE_FAST_TRAVEL_RESET started=true fade_mid=true gate_stuck_after_reset=true sources={ &"fast_travel": true } fade_left=true room_hijacked_to=decay_vines
  ```
- **Düzeltme Tarifi:**
  1. `UiGate`'e `clear_all_cutscenes()` ekle (`_cutscene_sources.clear(); _emit()`) ve `SaveManager.reset_all_runtime_state()` satır `105`'te bunu çağır.
  2. `RoomManager`'a `var _travel_gen: int = 0` ekle; `reset_registry()` içinde `_travel_gen += 1`, `tree.root` altındaki `FastTravelFade` / `DoorFade` düğümlerini temizle ve `RoomTransition.reset_transition_lock()` çağır.
  3. Hem `fast_travel()` hem `_run_door_travel()` her `await` sonrasında `if gen != _travel_gen:` kontrolü yapıp sessizce `_abort_travel(...)` ile çıksın.

---

### `D2b-03` [P0 · DEBUG / MANTIK] `CoreDefense._chain_ending()` iptal edilen diyalog / ele geçirme anında `EndingManager.trigger(PART_ONE)` başlatıyor ve `FinalSequence.play()` sahne kapanınca çöküp düğüm/RID sızdırıyor

- **Konum:**
  - `scripts/world/core_defense.gd:222-235`
  - `scripts/story/final_sequence.gd:61-82,190-200,675-692`
  - `scripts/autoload/ending_manager.gd:62-92`
- **Kök Neden:**
  1. `CoreDefense._chain_ending()` (`core_defense.gd:223-234`), `await DialogueManager.dialogue_finished` dönüş değerini (`completed: bool`) **hiç kontrol etmiyor**, ayrıca `CurseManager.possessing` ve `DeathManager.is_dying` kontrolü de yapmıyor. Son gölgeyi keserken kılıç/atılma laneti %100'e ulaşır ve ele geçirme başlarsa `CurseManager._begin_possession()` `DialogueManager.clear()` çağırır → `dialogue_finished(false)` yayılır → `_chain_ending()` uyanır ve **ele geçirme sekansı üstüne `EndingManager.trigger(PART_ONE)`** başlatır!
  2. `FinalSequence` bir `RefCounted` nesnesidir ve `EndingManager._generation` / `is_instance_valid(_scene)` kontrolü olmadan `await _wait(...)` / `await _say(...)` zinciri yürütür (`final_sequence.gd:80-155`). Sahne yeniden yüklendiğinde veya `EndingManager.reset_for_smoke()` sonrası `FinalSequence` coroutine'i uyanıp `_bonds = Node2D.new()` oluşturur ve serbest bırakılmış `_scene.add_child(_bonds)` çağrısında (`final_sequence.gd:199`) **runtime hatasıyla çöker**, `_bonds` düğümünü sahipsiz (orphan) olarak ObjectDB ve RenderingServer CanvasItem RID havuzunda sızdırır.
- **Canlı Yeniden Üretim Çıktısı (Suite 3 V2):**
  ```text
  CORE_DEFENSE_TEST started1=true shades1=4 after_fail_active=true hp_reset=3 after_possess_active=false shades_after_possess=0 shades2=4 solved=true dm_open=true ending_fired_during_possession=true
  SCRIPT ERROR: Cannot call method 'add_child' on a previously freed instance.
            at: FinalSequence._seal_break (res://scripts/story/final_sequence.gd:199)
            GDScript backtrace (most recent call first):
                [0] _seal_break (res://scripts/story/final_sequence.gd:199)
                [1] play (res://scripts/story/final_sequence.gd:81)
                [2] _wait (res://scripts/story/final_sequence.gd:683)
  ORPHAN_NODES_AFTER_MAIN_TEARDOWN=1
  WARNING: 1 RID of type "CanvasItem" was leaked.
     at: _free_rids (servers/rendering/renderer_canvas_cull.cpp:2733)
  WARNING: 1 ObjectDB instance was leaked at exit (run with `--verbose` for details).
     at: cleanup (core/object/object.cpp:2536)
  ```
- **Düzeltme Tarifi:**
  1. `core_defense.gd:222-234`: `var ok: bool = await DialogueManager.dialogue_finished`; `if not ok or CurseManager.possessing or DeathManager.is_dying: return` ekle.
  2. `final_sequence.gd`: `play()` başında `var gen := EndingManager._generation` (veya `FinalSequence._run_gen += 1`) sakla; yardımcı `func _aborted(gen: int) -> bool: return gen != _run_gen or not is_instance_valid(_scene) or not _scene.is_inside_tree()` tanımla; her `await` dönüşünde ve her aşama (`_seal_break`, `_shilda_human`, `_x_enters`, vb.) başında `_aborted(gen)` ise `is_running = false` yapıp temiz çık.

---

## P1 Bulgular (Yüksek)

### `D2b-04` [P1 · SOFTLOCK / HAYALET-ODA] `decay_cistern` → `decay_weight` geri yürüyüş kapı tuzağı ve aktif oda + emekli `checkpoint_room` karma kaydında sınır dışı checkpoint

- **Konum:**
  - `scripts/autoload/room_manager.gd:47,56,568-571`
  - `scripts/autoload/save_manager.gd:535-545`
  - `scenes/rooms/decay_weight.tscn:60-61,187-197`
- **Kök Neden:**
  1. v1.21.2'de `decay_cistern` (Ağırlık Salonu'ndan sonra) odasındaki kayıt `decay_weight`'e göçer. Eğer kayıt `decay_weight_latch` / `decay_weight_corpse` bulmacalarını (eski şema veya kısayol nedeniyle) çözülmüş taşımıyorsa ve oyuncu `decay_greenhouse`'tan `from_decay_greenhouse` (`x=860.0`) kapısıyla `decay_weight`'e geri dönerse, `PathGate` (`x=740.0`) kapalıdır; hem `WeightStone` (`x=340.0`) hem `BloodThorn` (`x=640.0`) kapının **solunda** kaldığından oyuncu sağ taraftan `decay_weight` bulmacasını çözemez ve sol bölgelere yürüyerek dönemez (yalnızca Harita hızlı seyahati kurtarır).
  2. `SaveManager._migrate_retired_rooms()` (`save_manager.gd:538-545`), `room` aktif (`library_hall`, `0..960`) ama `checkpoint_room` emekli (`library_upper_stacks`, `cp=(1340, 288)`) olan bir kayıtta `checkpoint_room`'u `library_page`'e çevirir ancak `life["checkpoint"]` değerini sıfırlamaz. Üstelik `apply_initial_room(room_id)` `retired_room_migrated` bayrağını gördüğünde `GameState.set_checkpoint(get_room_default_checkpoint(room_id), room_id)` ile `checkpoint_room`'u `library_hall`'a ezer; raw `load_game(false)` yolundaysa `cp_pos=(1340, 288)` her iki odanın sınırlarının (`0..960`) dışında kalır!
  3. Ek olarak `mirrors_inverse_hall` → `mirrors_labyrinth` göçü sırasında `mirrors_labyrinth_crossed` çözülmüş olmadığı için oyuncu labirenti atlamış durumdayken tekrar labirent başına düşer (`MIRRORS_INVERSE_HALL_SEQ`).
- **Canlı Yeniden Üretim Çıktısı (Suite 1):**
  ```text
  DECAY_CISTERN_BACKTRACK weight_solved=false player_x=860.0 path_gate_x=740.0 gate_closed=true stone_x=340.0 thorn_x=640.0 -> TRAPPED_RIGHT_OF_GATE=true
  MIRRORS_INVERSE_HALL_SEQ active=mirrors_labyrinth mirrors_labyrinth_crossed=false (skipped labyrinth!)
  MIXED_BEFORE_APPLY_INITIAL room=library_hall cp_room=library_page cp_pos=(1340.0, 288.0) (bounds of library_page=0..1280, library_hall=0..960!)
  ```
- **Düzeltme Tarifi:**
  1. `SaveManager._migrate_side_room_puzzles_for_late_rooms()` içine `decay_weight` (`["decay_weight_latch", "decay_weight_corpse"]`) ekle: oyuncunun ilerleme derinliği `decay_weight` sonrası bir odadaysa (veya `decay_cistern` / `decay_rootworks`'ten göçtüyse) `PathGate` çözülmüş sayılsın.
  2. `SaveManager._migrate_retired_rooms()` içinde `checkpoint_room` emekli odadan taşındığında `life["checkpoint"]` değerini anında `RoomManager.get_room_default_checkpoint(new_cp_room)` (veya `RoomManager` henüz kayıtlı değilse `retired_checkpoint_migrated = true` ayrı bayrağı) ile sıfırla; aktif `room` ile `checkpoint_room`'u birbirine ezdirme.

---

### `D2b-05` [P1 · HAYALET-ODA / MANTIK] `SaveManager._migrate_retired_rooms()` emekli odalardaki `corpses` ve `traces` kayıtlarını göç ettirmiyor → kilitli hayalet cesetler `MAX_CORPSES = 3` yuvasını kalıcı olarak işgal edip aktif odadaki cesedi siliyor

- **Konum:**
  - `scripts/autoload/save_manager.gd:535-563`
  - `scripts/autoload/corpse_manager.gd:95-155`
- **Kök Neden:**
  - `_migrate_retired_rooms()` yalnızca `room`, `checkpoint_room`, `resume`, `rooms_visited` ve `discovered_seals` alanlarını dönüştürür; `world_memory_state["corpses"]` ve `world_memory_state["traces"]` dizilerine hiç dokunmaz.
  - Emekli odada (ör. `awakening_crypt`, `decay_catacombs`) plakaya kilitlenmiş (`anchored=true`, `anchor_puzzle_id="awakening_crypt_plate"`) cesetler v1.22.0'da çözülemeyecek bulmacalara bağlı kaldığından `CorpseManager._holds_anchor()` (`corpse_manager.gd:138-154`) onlar için sürekli `true` döndürür.
  - Oyuncu aktif bir odada yeni bir ceset bıraktığında `_trim_excess()` satır `102-105` önce kilitli olmayan **aktif odadaki** cesedi (`act_1@awakening`) siler; ulaşılamaz emekli odalardaki 2 hayalet ceset ise `MAX_CORPSES = 3` kontenjanını kalıcı olarak yutar!
- **Canlı Yeniden Üretim Çıktısı (Suite 1 & Suite 4):**
  ```text
  MIGRATED_CORPSES=[{"anchor_for":"","anchored":false,"anchoring":false,"cause":"thorn","room":"awakening_crypt","x":520.0,"y":288.0},{"anchor_for":"","cause":"thorn","room":"decay_catacombs","x":640.0,"y":288.0},{"anchor_for":"","anchored":false,"anchoring":false,"cause":"thorn","room":"awakening","x":200.0,"y":288.0}] count=3 max=3
  RETIRED_ANCHORED_CORPSES retired_after_migrate=2 remaining_after_new_death=["ret_1@awakening_crypt", "ret_2@decay_catacombs", "corpse_0_2047@awakening"]
  ```
- **Düzeltme Tarifi:**
  - `SaveManager._migrate_retired_rooms()` içinde `world_memory_state["corpses"]` dizisini tara: `RoomManager.is_retired_room(c["room"])` olan cesetleri `corpses` listesinden çıkarıp `traces` listesine (`room = resolve_room_id(...)` olacak şekilde) dönüştür (veya doğrudan temizle); `traces` içindeki emekli `room` alanlarını da `resolve_room_id()` ile güncelle.

---

### `D2b-06` [P1 · AKIŞ / MANTIK] `CinematicOverlay` yaşam döngüsü, ölüm çakışması, eşzamanlı çağrı ve girdi sızıntısı kusurları

- **Konum:**
  - `scripts/ui/cinematic_overlay.gd:87-111,174-205,366,522-558`
  - `scripts/autoload/death_manager.gd:119`
  - `scripts/autoload/ui_gate.gd:54-61`
  - `scripts/ui/hud_controller.gd:639`
- **Kök Neden & Kanıtlanmış 5 Kusur:**
  1. **Ölüm Çakışması:** `DeathManager.request_death()` (`death_manager.gd:119`) `UiGate.is_cutscene()` kontrolü yapmaz. Sinematik oynarken ölüm tetiklenirse ölüm akışı arka planda başlar, `UiGate.current_layer()` `Layer.CUTSCENE (6)` yerine `Layer.DEATH (5)` döndürür ve `hud_controller.gd:639` (`safe_area.visible = vis_layer != CUTSCENE ...`) gizli olan HUD'u sinematik altında geri açar (`DeathVignette` katmanı 90 olduğu için sinematik 35'in üstüne kırmızı flaş basar).
  2. **`_exit_tree()` `finished` Yayımlamıyor (Coroutine Hang):** Sahne yeniden yüklenirken veya dışarıdan `queue_free()` yapıldığında `cinematic_overlay.gd:174-177` kilidi bırakır ama `finished.emit()` çağırmaz → `await CinematicOverlay.play_once(...)` bekleyen çağıran sonsuza dek askıda kalır.
  3. **Eşzamanlı `play_once()` Kilidi Erken Açıyor:** `cinematic_overlay.gd:102-103` `if` (döngü değil) kullanır ve tüm overlay örnekleri aynı sabit `GATE_SOURCE := &"cinematic_overlay"` anahtarını kullanır. İki overlay aynı anda açıldığında ilki kapanırken `pop_cutscene(&"cinematic_overlay")` çağırarak ikincisi hâlâ ekrandayken `UiGate` kilidini açar!
  4. **Grace-Period Girdi Sızıntısı:** `_elapsed < SKIP_GRACE_SEC` (0.18 sn) iken `_input()` (`cinematic_overlay.gd:198-199`) `set_input_as_handled()` çağırmadan `return` eder → `Space`/`Escape`/`E`/dokunuş olayları alttaki `_unhandled_input` dinleyicilerine sızar.
  5. **`SkipButton` Grace-Period Bypass + Tween Çatışması:** Satır `366` `_skip_button.pressed.connect(func(): _finish(true))` `SKIP_GRACE_SEC` kontrolü yapmaz; `t=0.007s` iken tıklanınca `_play_fade_in()` tween'i (0.20 sn → `a=0`) ile `_finish()` tween'i (0.12 sn → `a=1`) aynı `_fade_curtain.modulate:a` üstünde çarpışır.
- **Canlı Yeniden Üretim Çıktısı (Suite 2 V2 & Suite 4):**
  ```text
  CS_SKIP_BTN_GRACE_BYPASS elapsed=0.007 grace=0.18 closing=true bypassed=true
  CS_EXTERNAL_FREE finished_emitted=false gate_released=true active_cleared=true
  CS_GRACE_INPUT_LEAK elapsed=0.014 overlay_closing=false leaked_to_unhandled_input=true back_opened_menu=false
  CS_VS_DEATH dying=true overlay_still_playing=true layer_before=6(CUTSCENE=6) layer_during=5(DEATH=5) hud_unhidden=true
  CS_CONCURRENT_RACE gate_both=true ov2_still_playing=true gate_unlocked_while_ov2_open=true
  ```
- **Düzeltme Tarifi:**
  1. `cinematic_overlay.gd:102`: `while is_instance_valid(_active_overlay) and not _active_overlay.is_queued_for_deletion(): await _active_overlay.finished` ve her örneğe benzersiz kaynak anahtarı (`StringName("cinematic_%d" % get_instance_id())`) ver.
  2. `_exit_tree()` içinde `if not _finished_emitted: _finished_emitted = true; finished.emit()` ekle.
  3. `_input()` içinde `_elapsed < SKIP_GRACE_SEC` iken `_is_skip_event(event)` veya klavye/dokunuş olaylarını `set_input_as_handled()` ile yut; `_skip_button.pressed` içinde `if _elapsed >= SKIP_GRACE_SEC: _finish(true)` kontrolü koy ve `_fade_tween` alanını saklayıp `_finish()` başında `.kill()` et.
  4. `DeathManager.request_death()` içine `or UiGate.is_cutscene()` (ya da aktif `CinematicOverlay` varken iptal/erteleme) ekle; `hud_controller.gd:639`'da `UiGate.is_cutscene()` kontrolüyle `DEATH` önceliğinin sinematik üstünde HUD açmasını engelle.

---

### `D2b-07` [P1 · AKIŞ / MANTIK] `ordered_relic.gd` diyalog bitmeden `relics[relic_id] = true` yazıyor → `experiment_intake` `Coat` diyaloğu iptal edilince `cs03_subject_14` iptal anında tetiklenip yanıyor; boş `dialogue_set` ise `_busy`'yi sonsuz kilitliyor

- **Konum:**
  - `scripts/world/ordered_relic.gd:107-128`
  - `scenes/rooms/experiment_intake.tscn:27` (`Coat`)
  - `scenes/rooms/mirrors_1927.tscn:15-26` (`NightEchoScript`)
- **Kök Neden:**
  1. `ordered_relic.gd:107-108` `seen[relic_id] = true` atamasını `var ok: bool = await DialogueManager.dialogue_finished` (satır `121`) **öncesinde** yapıyor.
  2. `experiment_intake.tscn:27` üzerindeki `Coat` alt betiği `await super.on_interact(by)` sonrasında `if bool(seen.get(relic_id, false)): await CinematicOverlay.play_once(..., "cs03_subject_14")` çağırır.
  3. Diyalog ölüm, lanet ele geçirmesi veya `DialogueManager.clear()` ile iptal edildiğinde (`ok == false`), `experiment_intake_done` çözülmez ama `seen["intake_coat"]` zaten `true` yazıldığı için `cs03_subject_14` tam iptal/ölüm anında patlar ve `cs_seen_cs03_subject_14 = true` işaretlenerek oyuncunun tek seferlik sinematiği kalıcı olarak yanar!
  4. Ayrıca `ordered_relic.gd:109-121`: `dialogue_set == &""` ve `count_line == false` ise hiç diyalog açılmaz (`DialogueManager.is_open == false`), ama satır `121` yine de `await DialogueManager.dialogue_finished` bekler → `_busy = true` sonsuza dek asılı kalır.
  5. Benzer biçimde `mirrors_1927.tscn:23-25` (`NightEchoScript`), `await CinematicOverlay.play_once(..., "cs04_night_1927")` döndükten sonra `is_inside_tree()`, `DeathManager.is_dying` veya `CurseManager.possessing` kontrolü yapmadan `await super.on_interact(by)` çağırır.
- **Canlı Yeniden Üretim Çıktısı (Suite 2 V2 & Suite 3 V2):**
  ```text
  COAT_CANCELLED_DIALOGUE dialogue_was_open=true intake_coat_marked_seen=true intake_done_solved=false cs03_triggered_on_cancel=true
  ORDERED_RELIC_EMPTY_HANG busy_stuck_without_dialogue=true
  ```
- **Düzeltme Tarifi:**
  1. `ordered_relic.gd`: `seen[relic_id] = true` yazımını `if ok:` bloğunun (`satır 122`) **içine** taşı.
  2. `ordered_relic.gd:121`: `var ok: bool = (await DialogueManager.dialogue_finished) if DialogueManager.is_open else true` şeklinde koru.
  3. `mirrors_1927.tscn` `NightEchoScript`: `play_once` sonrası `if not is_inside_tree() or DeathManager.is_dying or CurseManager.possessing: return` ekle.

---

### `D2b-08` [P1 · DEBUG / MANTIK] `AudioManager.shutdown_for_quit()` `_combat_player`, `_combat_tween` ve `_duck_tween` temizliğini unutmuş → çıkışta `combat_layer.ogg` çalmaya devam ediyor ve 4 ObjectDB örneği + 1 kaynak sızdırıyor

- **Konum:**
  - `scripts/autoload/audio_manager.gd:942-969` (karşılaştır: `_setup_players()` satır `577-580`, `_stop_combat_layer()` satır `281-294`)
- **Kök Neden:**
  - P2-5 güvenli çıkış temizliği (`shutdown_for_quit()`) `_sfx_players`, `_stinger_player`, `_curse_player` ve `_chan` oynatıcılarını durdurup `stream = null` yapıyor; ancak sonradan eklenen paralel çatışma katmanı `_combat_player` ve iki tween (`_combat_tween`, `_duck_tween`) listeye eklenmemiş.
  - Çatışma katmanı aktifken çıkış yapıldığında `combat_layer.ogg` `_await_mixer_drain()` boyunca çalmaya devam ediyor ve çıkışta 4 ObjectDB örneği ile 1 Ogg kaynağı sızıyor.
- **Canlı Yeniden Üretim Çıktısı (Suite 2 V2 + `--verbose`):**
  ```text
  AUDIO_SHUTDOWN_LEAK combat_playing=(true->true) combat_stream_nonnull=true combat_tween=(true->true) duck_tween=(true->true) music_after_quit=false
  WARNING: 4 ObjectDB instances were leaked at exit (run with `--verbose` for details).
     at: cleanup (core/object/object.cpp:2536)
  ERROR: 1 resources still in use at exit.
     at: clear (core/io/resource.cpp:817)
  Leaked instance: AudioStreamOggVorbis:9223372490795915856 - Reference count: 1
  Leaked instance: OggPacketSequencePlayback:9223372490846247505 - Reference count: 1
  Leaked instance: OggPacketSequence:9223372490712029778 - Reference count: 3
  Leaked instance: AudioStreamPlaybackOggVorbis:9223372490829470291 - Reference count: 1
  Resource still in use: res://assets/audio/music/combat_layer.ogg::OggPacketSequence_nhdrs (OggPacketSequence)
  ```
- **Düzeltme Tarifi:**
  - `audio_manager.gd:950-968` içinde:
    - `_combat_music = false`
    - `_combat_tween` ve `_duck_tween` geçerliyse `.kill()`, `= null`
    - `players.append(_combat_player)` ekle (böylece `stop()` + `stream = null` çalışır).

---

### `D2b-09` [P1 · HAYALET-ODA / MANTIK] `EndingManager.prep_status()` emekli `awakening_weight` ve `awakening_memory_code` bulmacalarını sorguluyor → Shilda'nın Çekirdek güven teklifi tüm yeni v1.22.0 oyunlarında %100 ölü içerik

- **Konum:**
  - `scripts/autoload/ending_manager.gd:31-42` (satır `33-34`)
  - `scripts/keeper/keeper_controller.gd:748-760`
- **Kök Neden:**
  - `EndingManager.prep_status()` hâlâ `"weight": PuzzleManager.is_solved(&"awakening_weight")` ve `"code": PuzzleManager.is_solved(&"awakening_memory_code")` döndürür.
  - v1.22.0'da `awakening.tscn` `awakening_corpse_plate` çözer (`awakening_weight` yalnız eski kayıt uyumluluğunda kalmıştır), `awakening_seal.tscn` (ve `awakening_memory_code`) ise tamamen emekli edilmiştir. 31 aktif odanın hiçbirinde bu iki bulmaca çözülmez.
  - `keeper_controller.gd:749-751` Çekirdek bölgesindeki özel güven diyaloğu (`"Bana… güvenebilir misin?"` + `+1 vigil_trust` + `Mode.INTIMACY`) için `and st["weight"] and st["code"]` şartı aradığından bu sahne yeni v1.22.0 oyunlarında asla tetiklenemez.
- **Canlı Yeniden Üretim Çıktısı (Suite 3 V2 — 31 oda + tüm aktif bulmacalar + 7 ruh çözüldükten sonra):**
  ```text
  GHOST_ENDING_PREP prep_status={"choice":null,"code":false,"echo":false,"keeper_strikes":0,"shards":false,"slash":false,"trusted":false,"truth":false,"weight":false} (weight=false code=false -> keeper core trust offer dead!)
  ```
- **Düzeltme Tarifi:**
  - `ending_manager.gd:33-34` içinde:
    - `"weight": PuzzleManager.is_solved(&"awakening_corpse_plate") or PuzzleManager.is_solved(&"awakening_weight")`
    - `"code": PuzzleManager.is_solved(&"awakening_passage_rings") or PuzzleManager.is_solved(&"awakening_memory_code")`
    şeklinde aktif Uyanış bulmacalarına (ve eski kayıt yedeğine) bağla.

---

### `D2b-10` [P1 · HAYALET-ODA / GÖRSEL-UI] Günlük, Harita ve Zaman Çizelgesinde 4 hayalet-oda kalıntısı (çözülemez `"Mühür: ?-?-?"`, yanmayan Uyanış mührü, toplanamaz `◇` Nook işaretçileri, emekli `library_reading_cell`)

- **Konum:**
  - `scripts/ui/journal_ui.gd:489-493`
  - `scripts/ui/journal_map.gd:13,481,512-516`
  - `scripts/world/nook_record.gd:5-10`
  - `scripts/autoload/game_state.gd:532`
- **Kök Neden:**
  1. `journal_ui.gd:489-493` her oyuncunun Günlüğüne kalıcı olarak `"Mühür: ?-?-?"` / `"İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` yazar; `awakening_crypt` ("mahzen") ve `awakening_seal` (`awakening_memory_code`) emekli edildiği için `2` ve `5` rakamları v1.22.0'da elde edilemez, oyuncu var olmayan bir mahzeni aramaya yönlendirilir.
  2. `journal_map.gd:13` Uyanış bölge mührü olarak `{"id": "awakening", "seal": &"awakening_memory_code"}` kullanır → %100 tamamlanmış oyunda bile Uyanış harita mührü asla dolmaz.
  3. `journal_map.gd:481,512-516` `NookRecord.ROOM_NOOKS` tablosunu okuyup 4 aktif odanın (`awakening_balcony`, `library_hall`, `library_forbidden_wing`, `experiment_cells`) üzerine altın `◇` koleksiyon işareti çizer; oysa `nook_record.gd` Paket B+ ile kaldırılmıştır ve 31 aktif odada `0` adet Nook düğümü vardır — işaretler asla temizlenemez.
  4. `game_state.gd:532` Zaman Çizelgesi `1921` girişinin açılış koşulu olarak `_visited("library_reading_cell")` (emekli oda) sorgular; `library_forbidden_wing` ziyaret edildiğinde bu koşul çalışmaz.
- **Canlı Yeniden Üretim Çıktısı (Suite 3 V2):**
  ```text
  GHOST_TIMELINE_1921 visited_forbidden_wing=true unlocked_without_diary=false (checks retired library_reading_cell)
  GHOST_JOURNAL_SEAL entry title='Mühür: ?-?-?' body='İzler balkondaki mercekte, mahzendeki tablette ve yatakta.'
  GHOST_JOURNAL_SEAL_FOUND=true
  GHOST_MAP awk_seal=awakening_memory_code solved_in_100pct_run=false active_rooms_with_ROOM_NOOKS=["awakening_balcony", "library_hall", "library_forbidden_wing", "experiment_cells"] actual_nook_nodes_in_31_rooms=0
  ```
- **Düzeltme Tarifi:**
  1. `journal_ui.gd:489-493`: `"Mühür: ?-?-?"` satırını yalnızca eski kayıtta `seal_solved` veya `has_seal_digit` zaten varsa göster (yeni v1.22.0 oyunlarında kaldır).
  2. `journal_map.gd:13`: `{"id": "awakening", "seal": &"awakening_vigil", "seal_alt": &"awakening_memory_code"}` yap.
  3. `journal_map.gd:481,512-516`: Emekli `NookRecord` elmas çizimini kaldır (veya yalnızca aktif sahnede karşılığı varsa çiz).
  4. `game_state.gd:532`: `_visited("library_reading_cell")` yerine `_visited("library_forbidden_wing")` kullan.

---

### `D2b-11` [P1 · MANTIK] `GameState._s_diary_pages()` eski `memory_*` bulmacalarını `s_diary_1..5` yerine ham `memory_*` adıyla göç ettiriyor → aynı sayfaları v1.22.0'da okumak sayacı çift sayıyor (2/5 → 4/5)

- **Konum:**
  - `scripts/autoload/game_state.gd:18,481-507`
  - `scenes/rooms/awakening_vigil.tscn:11` (`s_diary_1`), `decay_vines.tscn:38` (`s_diary_2`), `library_page.tscn:15` (`s_diary_3`), `experiment_intake.tscn:30` (`s_diary_4`), `mirrors_gallery.tscn:70` (`s_diary_5`)
- **Kök Neden:**
  - `GameState._s_diary_pages()` (`game_state.gd:487-493`), eski kayıtta `memory_uyanis`, `memory_decay`, `memory_kutuphane`, `memory_deney`, `memory_aynalar` çözülmüşse bunları doğrudan `"memory_uyanis"` vb. olarak `s_diary_pages` dizisine ekler.
  - Ancak v1.22.0'daki `SDiary1..5` düğümleri `GameState.mark_s_diary_read("s_diary_1")` .. `"s_diary_5"` çağırır.
  - Eski kayıtta örneğin ilk 2 sayfa (`memory_uyanis`, `memory_decay`) çözülmüşse, oyuncu aynı 2 günlük sayfasını (`SDiary1`, `SDiary2`) okuduğunda dizi `["memory_uyanis", "memory_decay", "s_diary_1", "s_diary_2"]` olur ve `get_s_diary_count()` **2 yerine 4/5** bildirir!
- **Canlı Yeniden Üretim Çıktısı (Suite 1 & Suite 4):**
  ```text
  DIARY_INITIAL pages=["memory_uyanis", "memory_decay"] count=2
  AFTER_REREAD_SDIARY1 pages=["memory_uyanis", "memory_decay", "s_diary_1"] count=3 (expected 2, actual 3!)
  AFTER_REREAD_SDIARY2 pages=["memory_uyanis", "memory_decay", "s_diary_1", "s_diary_2"] count=4 (expected 2, actual 4!)
  DIARY_MIGRATION legacy5_cnt=5 legacy5_pages=["memory_uyanis", "memory_decay", "memory_kutuphane", "memory_deney", "memory_aynalar"] | legacy2_before=2 after_reread_1_2=4 pages=["memory_uyanis", "memory_decay", "s_diary_1", "s_diary_2"]
  ```
- **Düzeltme Tarifi:**
  - `game_state.gd:18` ve `487-493`: `S_DIARY_LEGACY_MAP := {"memory_uyanis": "s_diary_1", "memory_decay": "s_diary_2", "memory_kutuphane": "s_diary_3", "memory_deney": "s_diary_4", "memory_aynalar": "s_diary_5"}` tanımla; hem göçte hem de zaten göçmüş `s_diary_pages` dizisindeki `"memory_*"` anahtarlarını kanonik `"s_diary_1..5"` kimliklerine normalize edip tekilleştir.

---

### `D2b-12` [P1 · AKIŞ / MANTIK] `RoomManager._run_door_travel()` kapı yürüyüşü/kararması sırasında başlayan ölüm ve `CinematicOverlay` olaylarını kesmiyor → ölen oyuncuyu sürükleyip başka odaya ışınlıyor / ara sahne altında oda değiştiriyor

- **Konum:**
  - `scripts/autoload/room_manager.gd:266-338`
- **Kök Neden:**
  1. `_run_door_travel()` `tw` tween'i boyunca (`WALK_TIME + FADE_OUT = 0.48s`) `DeathManager.death_started` veya `CurseManager.possession_started` dinlemez; `tw` oyuncunun `global_position:x` değerini `door_x` hedefine doğru sürüklemeye devam eder.
  2. Ölüm akışı `tw.finished` öncesinde tamamlanırsa (veya hızlı doğuşta) satır `309`'daki `if DeathManager.is_dying:` artık `false` görür ve yeni doğmuş oyuncuyu hedef odaya ışınlar!
  3. Satır `309` yalnızca `DeathManager.is_dying or CurseManager.possessing or UiGate.is_ending()` kontrol eder; `UiGate._cutscene_sources.has(&"cinematic_overlay")` kontrolü yoktur, bu yüzden ara sahne tam kapı yürüyüşü sırasında başlarsa kapı geçişi ara sahne altında odayı değiştirir.
- **Canlı Yeniden Üretim Çıktısı (Suite 3 V2 & Suite 4):**
  ```text
  RACE_DOOR_VS_CUTSCENE active_room_during_cutscene=decay_vines (door changed room under cutscene!)
  DOOR_TWEEN_DRAGS_DYING x0=150.0 x_1f=150.0 x_at_death=150.0 x_after_100ms=568.2 final_room=decay_vines
  ```
- **Düzeltme Tarifi:**
  - `_run_door_travel()` başında `var deaths_before := int(GameState.player_progress_knowledge.get("deaths", 0))` kaydet; `DeathManager.death_started` / `CurseManager.possession_started` geldiğinde aktif `tw` tween'ini hemen `.kill()` edip `_abort_travel()` çağır.
  - Satır `309` koşuluna `or int(GameState.player_progress_knowledge.get("deaths", 0)) != deaths_before or UiGate._cutscene_sources.has(&"cinematic_overlay")` ekle.

---

### `D2b-18` [P1 · DEBUG] Mevcut `scripts/dev/` denetimlerinin sistematik kör noktaları (tüm P0/P1 bulgular varken `PAKETB failures=0`)

- **Konum:**
  - `scripts/dev/paket_b_canon_audit.gd:111-115,245-262,279-295`
  - `scripts/dev/retired_compat_lib.gd:77-116`
  - `scripts/dev/curse_reload_audit.gd:122-207`
  - `scripts/dev/release_audit.gd:17-69,93-140`
  - `scripts/ui/cinematic_overlay.gd:98-100,125-132`
- **Kör Noktalar:**
  1. **`CinematicOverlay` hiç çalıştırılmıyor:** `cinematic_overlay.gd:98` headless / `TORIMON_TEST=1` / `TORIMON_SMOKE=1` ortamlarında doğrudan erken `return` eder; `paket_b_canon_audit.gd:279-295` yalnızca dosya varlığı ve `"play_once"` metin araması yapar. Dolayısıyla `D2b-02`, `D2b-06`, `D2b-07`, `D2b-15` mevcut hiçbir audit tarafından sınanmamıştır.
  2. **47→31 Göçü disk üzerinden & ele geçirme ile test edilmiyor:** `retired_compat_lib.gd:77-116` bellekteki mevcut kaydı (`awakening` koordinatı `(120, 280)` ile!) `_apply_data()`'ya verir; gerçek v1.21.2 geniş oda koordinatlarıyla `torimon_save.json` yazıp `CurseManager._reload_committed()` çağırmaz. `curse_reload_audit.gd` ise yalnız aktif `library_hall`'da commit eder. Bu nedenle `D2b-01`, `D2b-04`, `D2b-05`, `D2b-11` yakalanmamıştır.
  3. **Hayalet UI / ölü hazırlık kontrolleri atlanmış:** `paket_b_canon_audit.gd:245-262` sahnelerde `nook_record.gd` yokluğunu doğrular ama `JournalMap`, `JournalUI`, `EndingManager.prep_status()` ve `GameState.get_timeline_entries()` içindeki hayalet oda/bulmaca referanslarını (`D2b-09`, `D2b-10`) kontrol etmez.
  4. **`release_audit.gd` statik emekli `PUZZLE_SOURCE` tablosu:** `release_audit.gd:17-69` hâlâ emekli odaları (`awakening_seal`, `core_ascent`, `library_upper_stacks`, `experiment_observation` vb.) bulmaca kaynağı listesinde tutar ve `PathGate` geri yürüyüş tuzaklarını (`decay_weight`) modellemez.
  5. **Ses çıkış testi `_combat_player`'ı kapsamıyor:** `audio_probe.gd` / quit denetimleri çatışma katmanı açıkken `shutdown_for_quit()` + `--verbose` ObjectDB sızıntı kontrolü yapmadığı için `D2b-08` kaçmıştır.
- **Canlı Yeniden Üretim Çıktısı:**
  ```text
  === PAKET B CANON AUDIT (BLIND SPOT VERIFICATION) ===
  PAKETB PASS s_diary_5 placed in exactly one active room ["mirrors_gallery"]
  ...
  PAKETB PASS cs04_night_1927 has a gameplay play_once caller
  PAKETB failures=0
  ```
- **Düzeltme Tarifi:**
  - `scripts/dev/` altına (1) 16 emekli odanın disk JSON + `CurseManager._reload_committed()` + `corpses`/`s_diary` göç denetimi, (2) `CinematicOverlay` canlı örnekleme + skip/death/reset/audio denetimi, (3) `AudioManager.debug_force_enable()` + `_start_combat_layer()` + `shutdown_for_quit()` ObjectDB=0 denetimi ve (4) `JournalUI`/`JournalMap`/`EndingManager.prep_status()` hayalet-referans denetimi eklenmeli.

---

## P2 Bulgular (Orta)

### `D2b-13` [P2 · MANTIK / GÖRSEL-UI] `EchoAltar` `sync_from_state()` uygulamıyor ve `PuzzleManager.puzzle_solved` dinlemiyor → `mirrors_unbroken` sunak etiketi takılı kalıyor

- **Konum:**
  - `scripts/world/echo_altar.gd:94-151,381-405`
  - `scenes/rooms/mirrors_unbroken.tscn:123-155`
- **Kök Neden:**
  - `mirrors_unbroken.tscn`'deki `EchoAltar` düğümünün `switch_kinds` dizisi boştur; bulmacayı ayrı bir `PressurePlate` (`EchoPlate`, `puzzle_id = &"mirrors_unbroken_mimic"`) çözer.
  - `echo_altar.gd` `PuzzleManager.puzzle_solved` sinyaline bağlanmadığı ve `sync_from_state()` metodu tanımlamadığı için (`RoomManager.sync_all_rooms()` tarafından hiç yenilenmez), `mirrors_unbroken_mimic` çözüldüğünde veya kayıt yüklendiğinde sunak etiketi `"Yankın hareket ediyor"` / eski durumunda takılı kalır.
- **Canlı Yeniden Üretim Çıktısı (Suite 3 V2):**
  ```text
  ECHO_ALTAR_UNBROKEN has_sync_from_state=false label_playing='Yankın hareket ediyor' label_after_plate_solve='Yankın hareket ediyor' label_after_sync='Yankın hareket ediyor'
  ```
- **Düzeltme Tarifi:**
  - `echo_altar.gd` içine `sync_from_state()` ekle (çözülmüşse `_abort()`, tüm `_switches` için `set_locked_on()`, `_refresh_label()`) ve `_ready()` / `_exit_tree()` içinde `PuzzleManager.puzzle_solved` bağlantısıyla `id == puzzle_id` olduğunda `sync_from_state()` çağır.

---

### `D2b-14` [P2 · DEBUG / MANTIK] `SaveManager._deserialize_progress()` beş dinamik sözlük alanını (`relics`, `evidence`, `memories`, `nooks`, `hint_visits`) tip doğrulamasından geçirmiyor

- **Konum:**
  - `scripts/autoload/save_manager.gd:695-705`
- **Kök Neden:**
  - Satır `697` yalnızca `["memory_codes", "memory_code_life", "shilda_trust", "partial_puzzles"]` anahtarlarını `_coerce_container(..., false)` ile `Dictionary`'ye zorlar.
  - Oysa `ordered_relic.gd:101` (`relics`), `echo_manager.gd:166` (`evidence`), `SDiary1..5` (`memories`), `nook_record.gd:26` (`nooks`) ve `puzzle_manager.gd:621` (`hint_visits`) bu alanları doğrudan `Dictionary` olarak indeksler/atar; elle bozulmuş/kırık JSON kaydında `Array`/`String`/`int` gelirse çalışma anı tip hatası oluşur.
- **Canlı Yeniden Üretim Çıktısı (Suite 3 V2 & Suite 4):**
  ```text
  DESERIALIZE_CONTAINERS relics=28(DICT=27) evidence=4 memories=2 nooks=4 hint_visits=28
  CORRUPT_DESERIALIZE relics_is_dict=false memories_is_dict=false hint_visits_is_dict=false evidence_is_dict=false
  ```
- **Düzeltme Tarifi:**
  - `save_manager.gd:697` listesini `["memory_codes", "memory_code_life", "shilda_trust", "partial_puzzles", "relics", "evidence", "memories", "nooks", "hint_visits"]` şeklinde genişlet.

---

### `D2b-15` [P2 · AKIŞ / GÖRSEL-UI] `CinematicOverlay` oynarken `AudioManager` bölge/çatışma/lanet seslerini kısmıyor

- **Konum:**
  - `scripts/ui/cinematic_overlay.gd:166-172,276,555`
  - `scripts/autoload/audio_manager.gd:775-777`
- **Kök Neden:**
  - 4 `.ogv` dosyasının (`cs01`..`cs04`) ses akışı yoktur (`ffprobe` doğrulaması: yalnızca Theora 640×360 video; `cs01=5.00s`, `cs02=5.00s`, `cs03=4.42s`, `cs04=3.96s`) ve `_video_player.volume_db = -80.0` ayarlıdır.
  - Ancak `CinematicOverlay` açılırken ne `MusicBed` kısılır ne de `_combat_player` / `_curse_player` bastırılır; örneğin bir ruh düşmanı oyuncuyu kovalarken tetiklenen sinematik boyunca çatışma katmanı ve yüksek lanet tıslaması tam şiddette arka planda çalmaya devam eder.
- **Canlı Yeniden Üretim Çıktısı (Suite 2 V2):**
  ```text
  AUDIO_CHECK combat_started=true music_db=(0.00->0.00) bed_db=(-0.41->-0.45) music_during_cs=true combat_during_cs=true video_bus=Master video_vol=-80.0
  ```
- **Düzeltme Tarifi:**
  - `AudioManager`'a `set_cinematic_duck(active: bool)` (veya `_on_gate_changed` içinde `UiGate._cutscene_sources.has(...)` kontrolü) ekleyip sinematik boyunca `MusicBed`'i ~`-6 dB` kıs ve çatışma/lanet katmanlarını yumuşakça bastır; `_release_gate()` / `_exit_tree()`'de eski haline döndür.

---

### `D2b-16` [P2 · MANTIK] `shilda_garden_trust.gd` diyalog bitmeden `GameState.add_vigil_trust(1)` yazıyor → iptalde güven puanı tekrar tekrar artırılabiliyor

- **Konum:**
  - `scripts/story/shilda_garden_trust.gd:50-68` (satır `54`)
- **Kök Neden:**
  - `GameState.add_vigil_trust(1)` satır `54`'te `var ok: bool = await DialogueManager.dialogue_finished` (satır `60`) öncesinde çağrılıyor. Konuşma iptal edilirse `BEAT_KEY` (`shilda_garden_beat`) yazılmıyor, oyuncu tekrar etkileşip güven puanını sınırsız artırabiliyor.
- **Canlı Yeniden Üretim Çıktısı (Suite 3 V2):**
  ```text
  SHILDA_GARDEN_CANCEL_TRUST before=2 after_cancel1=3 after_cancel2=4 beat_done=false
  ```
- **Düzeltme Tarifi:**
  - `if trusted: GameState.add_vigil_trust(1)` çağrısını `if ok and is_inside_tree():` (`satır 61`) bloğunun içine taşı.

---

### `D2b-17` [P2 · HAYALET-ODA / KARMAŞIKLIK] `SaveManager` ve dünya betiklerinde kalan emekli oda/mühür/bulmaca artıkları

- **Konum:**
  - `scripts/autoload/save_manager.gd:557-562,593-606`
  - `scripts/camera/follow_camera.gd:20` (`"library_upper_stacks": ZOOM_WIDE`)
  - `scripts/world/room_atmosphere.gd:28,35-62,77,297` (13 emekli oda girişi)
  - `scripts/world/room_transition.gd:22-31` (`NOOK_ROOMS` içinde 4 emekli oda)
  - Kullanılmayan emekli oda betikleri: `scripts/world/{core_ascent_room,experiment_core_conduit,observation_echo,page_pickup,reading_cell_shade,awakening_seal_echo_recall}.gd`
- **Gözlem & Canlı Çıktı (Suite 1):**
  - `SaveManager._migrate_retired_rooms()` `discovered_seals` içindeki emekli oda kimliklerini yedek odalara çeviriyor (`MIGRATED_SEALS=[&"awakening", &"awakening_balcony", &"decay_vines", &"library_page", &"experiment_quarantine", &"mirrors_reverse", &"core_threshold"]`) — ancak `awakening_balcony` ve `library_page` gibi odalarda hafıza mührü bulunmuyor.
  - `SaveManager._LATE_ROOM_SOLVED` (`save_manager.gd:595,598-599`) hâlâ `library_reading_cell`, `experiment_core_conduit`, `experiment_observation` girişlerini içeriyor; bunlar `resolve_room_id()` üzerinden aktif odalara çözüldüğünden sonraki odalarda eski emekli bulmaca kimliklerini (`library_reading_cabin`, `experiment_vein_1..3`, `experiment_observation_projector`) gereksiz yere `world_memory_state["puzzles"]` sözlüğüne enjekte ediyor.
- **Düzeltme Tarifi:**
  - `discovered_seals` göçünde yalnızca gerçekten mühür barındıran aktif odaları koru; `_LATE_ROOM_SOLVED` ve `room_atmosphere.gd`/`follow_camera.gd`/`room_transition.gd` içindeki emekli kayıtları temizle.

---

## Doğrulanan ve Temiz Çıkan Alanlar (Yanlış Pozitif Önleme)

Canlı Godot stres testlerinde aşağıdaki kritik noktaların **sağlıklı çalıştığı** doğrulandı:

- **16 Emekli Oda İlk Yükleme (`main.tscn` açılışı):** 16/16 emekli odanın tamamında `apply_initial_room()` doğru `RETIRED_ROOM_FALLBACK` aktif odasına indi; `in_bounds=true`, `on_floor=true`, `stuck=false`, `dying=false` (`Suite 1`). (Kırılma yalnız ilk `commit_save` yapılmadan önce `CurseManager._reload_committed()` çağrılınca — `D2b-01` — veya karma kayıtta — `D2b-04` — oluşuyor.)
- **7 İsteğe Bağlı Ruh Sayacı (`SoulManager`):** Eski kayıtta emekli `library_upper_stacks/*` dâhil 9 ruh kaydı varken bile `collected_count=7`, `total_count=7`, `all_collected=true` doğru hesaplandı (`Suite 1`).
- **4 Ara Sahne Varlıkları (`cs01`..`cs04`):** Dördünün de `.ogv` akışı (`using_vid=true`, gerçek süreler: `5.00s`, `5.00s`, `4.42s`, `3.96s`) ve `.png` posteri sorunsuz yükleniyor; grace-period sonrası art arda 3 skip spam'inde `finish_count=1` tek kez yayılıyor (`Suite 2 V2`).
- **`DialPuzzle` & `KeeperController` Sinyal Temizliği:** `DialPuzzle` serbest bırakılınca `RoomManager.room_changed` bağlantısı `69 → 70 → 69` temizleniyor (`Suite 3 V2`); `main.tscn` serbest bırakılıp yeniden kurulunca `PuzzleManager.puzzle_solved` bağlantıları `23 → 2 → 23` sabit kalıyor (`Suite 4`).
- **31 Oda Turu Orphan Düğüm Kontrolü:** 31 aktif odanın tamamına art arda girilip çıkıldığında `ORPHAN_NODES before_tour=0 after_31_room_tour=0` (`Suite 3 V2`).
- **`mirrors_unbroken` Bölge Mührü:** `story_beat.gd:274` üzerinden `PuzzleManager.mark_solved(&"mirrors_unbroken")` çağrıldığı için Ayna bölgesi harita mührü çözülebilir durumda.
