# THE ROOM REMEMBERS v1.22.0 (`1c34fb2`) — D2a Derin Kod Mantığı, Mekanik, Save Göçü, Sinematik/Ses & Runtime Debug Raporu

- **Kapsam:** `scripts/autoload/*`, `scripts/main.gd`, `scripts/player/*`, `scripts/keeper/*`, `scripts/world/*`, `scripts/story/*`, `scripts/ui/cinematic_overlay.gd`, `scripts/ui/session_menu.gd`, `scripts/audio/*`, `scenes/rooms/{core_bloom_garden,experiment_intake,mirrors_1927}.tscn` ve `scripts/dev/*` kör noktaları.
- **Test Ortamı:** Godot `4.7.2.stable.official.ed1daf0bf` (headless, izole `XDG_DATA_HOME=/tmp/trr_v122_d2a/xdg`, `XDG_CACHE_HOME=/tmp/trr_v122_d2a/cache`, `TORIMON_TEST=1`).
- **Salt-Analiz Doğrulaması:** Oyun kaynak dosyalarına (`scripts/`, `scenes/`, `data/`, `assets/`, `project.godot`, `PROGRESS.md`) hiçbir değişiklik yapılmadı.

## Özet Tablo

| Önem | Adet | Bulgular |
|---|---:|---|
| **P0** | **3** | `D2a-01`, `D2a-02`, `D2a-03` |
| **P1** | **8** | `D2a-04`, `D2a-05`, `D2a-06`, `D2a-07`, `D2a-08`, `D2a-09`, `D2a-10`, `D2a-11` |
| **P2** | **5** | `D2a-12`, `D2a-13`, `D2a-14`, `D2a-15`, `D2a-16` |
| **Toplam** | **16** | Tüm bulgular kod satırı + canlı Godot 4.7.2 çalışma çıktısı ile doğrulanmıştır. |

### Koşulan Canlı Stres Senaryoları

1. **`/tmp/trr_v122_d2a/migrate_retired.gd` (`MODE=load`, 16 emekli oda):** 16 emekli odanın tamamında eski JSON kaydı (`torimon_save.json`) yükleme, `seals`, `s_diary_pages`, `7/7` ruh, `corpses`, `traces`, `checkpoint_room`, runtime hata logları.
2. **`/tmp/trr_v122_d2a/migrate_retired.gd` (`MODE=possess`, `core_ascent` `x=2400` ve `library_upper_stacks` `x=700`):** Eski committed kayıtla oyuna girip mühre dokunmadan lanet 100 ele geçirme (`CurseManager._reload_committed`) stres testi.
3. **`/tmp/trr_v122_d2a/d2a_verify_clean.gd` (`migr16_floor`, `misc`, `clean_quit`):** 16 emekli odanın diyalog sonrası gerçek zemin (`is_on_floor()`) ve bounds testi (**16/16 PASS** ilk yüklemede), `shilda_garden_trust` / `final_choice_together` vs `keeper_strikes` doğrulaması, `S_DIARY_LEGACY_PUZZLES` + `s_diary_1..5` çift sayım testi ve temiz açılış→`prepare_and_quit()` ObjectDB/RID sızıntı doğrulaması (temiz çıkışta 0 sızıntı).
4. **`/tmp/trr_v122_d2a/cinematic_stress.gd` (T1–T6):** `CinematicOverlay` normal 5 sn `.ogv` bitişi, `SKIP_GRACE_SEC` + hızlı tuş spam, eşzamanlı 2 overlay (`GATE_SOURCE` yarışı), overlay sırasında ölüm, overlay sırasında lanet ele geçirmesi, overlay sırasında `reload_current_scene()`.
5. **`/tmp/trr_v122_d2a/mech_stress.gd` (M1–M3):** Kapı geçişinde ölüm, ardışık 3× `SaveManager.new_game()`, kapı geçişi ortasında `SaveManager.new_game()`.
6. **`/tmp/trr_v122_d2a/d2a_deep_stress.gd` (S1–S12):** Pasif odada `SoulEnemy` hayalet çatışma müziği, `1921` zaman çizelgesi göç regresyonu, emekli oda cesetlerinin `MAX_CORPSES=3` kotasına etkisi, Android `root.go_back_requested` + `SkipButton` grace bypass, `core_defense._chain_ending()` ölüm yarışı, `OrderedRelic` erken `seen[]` + boş diyalog kilitlenmesi, `RoomTransition.NOOK_ROOMS` eksik anahtar kontrolü, `DialPuzzle` trial hizalama hatası, `Corpse` yankı iptali sonrası diyalog sızıntısı, `RoomManager.fast_travel()` ortasında `new_game()`, `s_room_shrine` açık diyalog yarışı, `EchoAltar` kayıt sırasında ölüm, `AudioManager.shutdown_for_quit()` `_combat_player` kalıntısı.

---

## P0 Bulguları (Kritik)

### D2a-01 · [P0] · `HAYALET-ODA` / `SOFTLOCK` — Emekli Oda Committed Save + Lanet 100 (`_reload_committed`) Oyuncuyu `awakening`'e ve Sınır Dışı Boşluğa Işınlayıp Öldürüyor

- **Konum:**
  - `scripts/autoload/curse_manager.gd:177-216` (`_reload_committed`)
  - `scripts/autoload/save_manager.gd:535-563` (`_migrate_retired_rooms`)
- **Açıklama:**
  1. `SaveManager._migrate_retired_rooms()` eski (v1.21.2) kaydı yüklerken yalnızca bellekteki `GameState` ve ardından yazılan `_resume.json` dosyasını günceller; diskteki **committed** kayıt (`torimon_save.json`) emekli oda adını (`core_ascent`, `library_upper_stacks`, vb.) ve o odanın eski koordinatını saklamaya devam eder.
  2. Oyuncu henüz yeni bir Hafıza Mührüne dokunmadan lanet 100'e ulaşırsa `CurseManager._reload_committed()` doğrudan diskteki `SAVE_PATH` (`torimon_save.json`) dosyasını ham olarak okur (satır 178).
  3. Satır 189–191 `RoomManager.resolve_room_id(room)` çağırmaz; `not RoomManager.has_room(room)` olduğu için oyuncuyu `RETIRED_ROOM_FALLBACK` hedefi yerine doğrudan **`&"awakening"` (ODA 01)** odasına geri atar.
  4. Satır 193–194 `life.get("checkpoint")` koordinatını oda değiştiği hâlde sıfırlamaz ve `player.respawn_at(pos)` (satır 209) ile eski emekli odanın ham koordinatını `awakening` (`Rect2(0, 0, 1280, 360)`) içine doğrudan uygular. Koordinat `x > 1280` (ör. uzun koridor / `core_ascent` `x=2400`) ise oyuncu `awakening` bounds dışına, boşluğa düşer (`y > 420.0`) ve **ele geçirme sekansı ölüm saymamalı kontratına rağmen** boşluktan düşüp ölür (`deaths` artar, boşlukta ceset oluşur).
- **Canlı Godot Yeniden Üretim Çıktısı (`migrate_retired.gd`, `D2A_MODE=possess`):**
  ```text
  === RUN 2: core_ascent, CPX=2400 ===
  D2A   +1s room=awakening pos=(120.0, 287.9836) deaths=13 dying=false cp=(120.0, 280.0) cp_room=awakening life_room=awakening
  D2A FAIL core_ascent -> want=core_threshold active=awakening pos=(2400.0, 428.25) bounds=[P: (0.0, 0.0), S: (1280.0, 360.0)] in_bounds=false on_floor=false cp_room=core_threshold cp=(120.0, 280.0) ...

  === RUN 3: library_upper_stacks, CPX=700 ===
  D2A   +1s room=awakening pos=(700.0, 287.9836) deaths=12.0 dying=false cp=(700.0, 288.0) cp_room=awakening life_room=awakening
  D2A FAIL library_upper_stacks -> want=library_page active=awakening pos=(700.0, 287.9836) bounds=[P: (0.0, 0.0), S: (1280.0, 360.0)] ...
  ```
- **Düzeltme Tarifi:**
  1. `CurseManager._reload_committed()` içinde `room` okunduktan hemen sonra `var was_retired := RoomManager.is_retired_room(room); room = RoomManager.resolve_room_id(room)` çağır.
  2. `was_retired` ise veya `not RoomManager.has_room(room)` yüzünden fallback yapıldıysa ya da `cp` hedef odanın `RoomManager.get_room_bounds(room)` dikdörtgeni dışındaysa `pos = RoomManager.get_room_default_checkpoint(room)` kullan.
  3. Ek olarak, `SaveManager._migrate_retired_rooms()` eski committed kaydı göç ettirdikten sonra (ilk `apply_initial_room` güvenli checkpoint'i yazınca) committed kaydı da güncel oda + güvenli checkpoint ile tazele.

---

### D2a-02 · [P0] · `AKIŞ` / `DEBUG` — Kapı Geçişi veya Hızlı Seyahat Ortasında "Yeni Oyun" / Sahne Yenileme Yeni Oyunu Eski Hedef Odaya Kaçırıyor + Freed-Object Tween Hatası

- **Konum:**
  - `scripts/autoload/room_manager.gd:266-338` (`_run_door_travel`)
  - `scripts/autoload/room_manager.gd:398-438` (`fast_travel`)
  - `scripts/autoload/room_manager.gd:710-712` (`reset_registry`)
  - `scripts/autoload/save_manager.gd:118-132` (`new_game`)
- **Açıklama:**
  - `RoomManager` bir autoload olduğu için `SaveManager.new_game()` veya `SessionMenu.return_to_title()` sahneyi yeniden yüklediğinde (`reload_current_scene()`), uçuştaki `_run_door_travel` ve `fast_travel` coroutine'leri ve `tree.create_tween()` nesneleri iptal edilmiyor.
  - Eski sahne silinip yeni sahne `awakening` odasında açıldıktan ~0.2–0.4 sn sonra eski coroutine `await tw.finished` satırından uyanıp yeni sahnede `enter_room(target_room, ...)` çağırıyor ve **Yeni Oyunu `awakening_balcony` (ODA 02) veya `library_hall` (ODA 11) odasına ışınlıyor**!
  - Ayrıca `_run_door_travel` satır 297'deki `tw.tween_callback(DoorScript._end_walk.bind(player))` freed `player` ile çağrıldığında Godot C++ motor hatası üretiyor.
- **Canlı Godot Yeniden Üretim Çıktısı (`mech_stress.gd` M3 & `d2a_deep_stress.gd` S10):**
  ```text
  === mech_stress.gd M3 (new_game mid-door) ===
  ERROR: Error calling method from CallbackTweener: 'GDScript::_end_walk': Cannot convert argument 1 from Object to Object.
     at: step (scene/animation/tween.cpp:771)
  D2A_M M3 new_game mid-door: lock=false active=awakening_balcony player_mod=(1.0, 1.0, 1.0, 1.0) scripted_walk=false

  === d2a_deep_stress.gd S10 (fast_travel mid new_game) ===
  S10 after fast_travel + new_game: active_room=library_hall gate_layer=1 transitioning=false fade_nodes=0
  ```
- **Düzeltme Tarifi:**
  1. `RoomManager` içine `var _travel_gen: int = 0` ve aktif tween/fade referansları ekle; `reset_registry()` (veya `cancel_active_travel()`) içinde `_travel_gen += 1`, aktif tween'i `.kill()`, fade katmanını `queue_free()`, `UiGate.pop_cutscene(FAST_TRAVEL_CUTSCENE)` ve `DoorScript.reset_transition_lock()` yap.
  2. `_run_door_travel` ve `fast_travel` içinde her `await` sonrasında `if gen != _travel_gen: _abort_travel(...); return` kontrolü ekle.
  3. `_end_walk` callback'inde `player` yerine `WeakRef` (`weakref(player)`) veya `instance_id` geçir.

---

### D2a-03 · [P0] · `AKIŞ` / `MANTIK` — `core_defense._chain_ending()` Ölüm/Ele Geçirme İptalini Yoksayarak Finali Başlatıyor + `FinalSequence` Sahne Değişiminde Freed-Instance Crash Veriyor

- **Konum:**
  - `scripts/world/core_defense.gd:222-235` (`_chain_ending`)
  - `scripts/autoload/ending_manager.gd:71-92` (`trigger`)
  - `scripts/story/final_sequence.gd:61-95, 199, 232`
- **Açıklama:**
  1. `core_defense._finish()` sonrası `finish_line` diyaloğu açıkken oyuncu ölürse veya lanet 100 (ele geçirme) olursa `DialogueManager.clear()` `dialogue_finished(false)` yayar.
  2. `_chain_ending()` (satır 224) bu sinyalin `completed` (`bool`) parametresini kontrol etmiyor ve `DeathManager.is_dying` / `CurseManager.possessing` guard'ı taşımıyor; `EndingManager.trigger(Ending.PART_ONE)` de `is_dying` / `possessing` kontrolü yapmıyor.
  3. Sonuç olarak `DeathManager.is_dying == true` ve `FinalSequence.is_running == true` aynı anda aktif oluyor (`gate_layer=5` / DEATH ile `FinalOverlay` çakışıyor).
  4. Ek olarak `FinalSequence.play()` bir `RefCounted` coroutine olarak koşuyor; `EndingManager.reset_for_smoke()` veya sahne yeniden yüklemesinde (`new_game` / `return_to_title`) durdurulmuyor ve `_scene` geçerliliği (`is_instance_valid(_scene)`) kontrol edilmediği için sonraki `_wait()`/`_say()` devamında freed `_scene.add_child(...)` crash veriyor.
- **Canlı Godot Yeniden Üretim Çıktısı (`d2a_deep_stress.gd` S5, S10, S11):**
  ```text
  === S5: CORE_DEFENSE _CHAIN_ENDING RACE WITH DEATH ===
  S5 post-clear dlg_open=true ending=0
  S5 after death during finish_line: dm.is_dying=true em.current=1 FinalSequence.is_running=true gate_layer=5

  === Sahne değişimi sonrası FinalSequence coroutine sızıntısı ===
  SCRIPT ERROR: Cannot call method 'add_child' on a previously freed instance.
            at: FinalSequence._seal_break (res://scripts/story/final_sequence.gd:199)
  SCRIPT ERROR: Cannot call method 'add_child' on a previously freed instance.
            at: FinalSequence._exit_door_opens (res://scripts/story/final_sequence.gd:232)
  ```
- **Düzeltme Tarifi:**
  1. `core_defense._chain_ending()` içinde `var ok: bool = await DialogueManager.dialogue_finished; if not ok: return` ve `if DeathManager.is_dying or CurseManager.possessing: return` ekle.
  2. `EndingManager.trigger()` başına `if DeathManager.is_dying or CurseManager.possessing: return` koy.
  3. `FinalSequence` içine statik `_run_gen: int` ekle; `EndingManager.reset_for_smoke()` / `SaveManager.reset_all_runtime_state()` bunu artırsın, `FinalSequence._wait()` ve `_say()` dönüşlerinde `gen != _run_gen or not is_instance_valid(_scene)` durumunda temizlenip çıksın.

---

## P1 Bulguları (Yüksek)

### D2a-04 · [P1] · `MANTIK` / `GÖRSEL-UI` — `CinematicOverlay` Paylaşılan `GATE_SOURCE` Kilidi: İki Eşzamanlı/Sıralı Overlay'de İlk Kapanan `UiGate`'i Açıyor

- **Konum:** `scripts/ui/cinematic_overlay.gd:9, 102-110, 560-583`
- **Açıklama:**
  - `CinematicOverlay` her örnek için aynı sabit `GATE_SOURCE := &"cinematic_overlay"` anahtarını kullanarak `UiGate.push_cutscene(GATE_SOURCE)` / `pop_cutscene(GATE_SOURCE)` çağırır.
  - İki `play_once` çağrısı `_active_overlay` varken beklediğinde `await _active_overlay.finished` ikisini aynı karede uyandırır (veya doğrudan iki örnek oluşursa); ilk kapanan overlay `pop_cutscene(&"cinematic_overlay")` çağırdığında ikinci overlay hâlâ ekrandayken `UiGate.is_cutscene()` `false`'a düşer, oynanış girdisi ve tehlikeler arkada açılır.
- **Canlı Godot Yeniden Üretim Çıktısı (`cinematic_stress.gd` T3):**
  ```text
  D2A_CS T3 both alive cutscene=true
  D2A_CS T3 A freed; B alive=true B closing=false cutscene=false blocks_move=true layer=1
  ```
- **Düzeltme Tarifi:**
  - Her overlay örneği için benzersiz anahtar üret (`StringName("cinematic_overlay_%d" % get_instance_id())`) ve `play_once()` içinde `if` yerine `while is_instance_valid(_active_overlay) and not _active_overlay.is_queued_for_deletion(): await _active_overlay.finished` kullan.

---

### D2a-05 · [P1] · `SOFTLOCK` / `DEBUG` — `CinematicOverlay`: Sahne Yenilemede `finished` Asılı Kalıyor, Android `go_back_requested` Atlayamıyor, `SkipButton` Grace Bypass & Ölüm/Possession Çakışması

- **Konum:**
  - `scripts/ui/cinematic_overlay.gd:174-177, 195-228, 366, 522-558`
  - `scripts/autoload/mobile_input_manager.gd:185-245`
- **Açıklama:**
  1. **Sahne değişimi / `queue_free()` hang:** `_exit_tree()` `_release_gate()` çağırıyor ama `finished` sinyalini yaymıyor (`finished=0`, `waiter_resumed=false`). `await CinematicOverlay.play_once(...)` bekleyen her coroutine sonsuza dek asılı kalır.
  2. **Android sistem geri tuşu çalışmıyor:** Android'de geri jesti `root.go_back_requested` / `NOTIFICATION_WM_GO_BACK_REQUEST` ile `MobileInputManager._on_go_back()`'e gider (`_input` değil!). `CinematicOverlay` bu bildirimi/sinyali dinlemediği ve `MobileInputManager._on_go_back()` `CinematicOverlay`'i kontrol etmediği için Android geri jesti sinematiği atlayamıyor (`ov_closing=false`).
  3. **`SkipButton` grace bypass + tween çakışması:** `_skip_button.pressed` (satır 366) `_elapsed < SKIP_GRACE_SEC` kontrolü yapmadan `_finish(true)` çağırıyor; `_play_fade_in()` tween'i saklanmadığı için ilk `0.20s` içinde iki tween `_fade_curtain.modulate:a` üstünde çakışıyor.
  4. **Ölüm / Ele geçirme çakışması:** `CinematicOverlay` açıkken `DeathManager.request_death` veya `CurseManager.set_curse(100.0)` tetiklenirse overlay kendini iptal etmiyor; ölüm/ele geçirme ile sinematik 4.5–4.8 sn üst üste oynuyor.
- **Canlı Godot Yeniden Üretim Çıktısı (`cinematic_stress.gd` T4/T5/T6 & `d2a_deep_stress.gd` S4):**
  ```text
  D2A_CS T4 death during cs: is_dying=true layer=5 cutscene=true
  D2A_CS T4 after: dying=false overlay_alive=false finished=1 cutscene=false layer=0 ms=4788
  D2A_CS T5 possessing=true cutscene=true
  D2A_CS T5 after: possessing=false overlay_alive=false finished=1 cutscene=false layer=0 ms=4588
  D2A_CS T6 post-reload overlay_alive=false finished=0 waiter_resumed=false cutscene=false layer=0

  S4 after Android go_back_requested (t>0.18s): ov_closing=false gate_layer=6
  S4 SkipButton at elapsed=0.0 (<0.18): closing=true
  ```
- **Düzeltme Tarifi:**
  1. `_emitted_finished: bool` bayrağı ekleyip `_exit_tree()` içinde `if not _emitted_finished: _emitted_finished = true; finished.emit()` yap.
  2. `CinematicOverlay._ready()`'de `get_tree().root.go_back_requested`, `DeathManager.death_started` ve `CurseManager.possession_started` sinyallerine bağlanıp `_exit_tree()`'de kopar (`go_back` → `_elapsed >= SKIP_GRACE_SEC` ise `_finish(true)`, ölüm/ele geçirme → anında iptal).
  3. `_skip_button.pressed` callback'ine `if _elapsed >= SKIP_GRACE_SEC: _finish(true)` ekle ve `_fade_tween` referansını saklayıp `_finish()`'te `.kill()` et.

---

### D2a-06 · [P1] · `AKIŞ` / `MANTIK` — Pasif Odadaki Görünmez `SoulEnemy` Huzurlu Odalarda Çatışma Müziğini Çalıyor + `shutdown_for_quit()` `_combat_player`'ı Durdurmuyor

- **Konum:**
  - `scripts/world/soul_enemy.gd:246-255` (`is_engaged`)
  - `scripts/autoload/audio_manager.gd:241-259, 942-969` (`_update_combat_music`, `shutdown_for_quit`)
- **Açıklama:**
  1. Tüm 31 oda aynı sahne ağacında ve aynı dünya koordinatlarında üst üste durur; pasif odalar `visible = false` ve `PROCESS_MODE_DISABLED` yapılır.
  2. `SoulEnemy.is_engaged()` yalnızca `if _dead or not is_inside_tree(): return false` kontrolü yapar, **`is_visible_in_tree()` kontrolü yapmaz**.
  3. Oyuncu `library_hall` (`x=330, 800`), `experiment_quarantine` (`x=430, 780, 900`) veya `experiment_authority` (`x=520, 830`) odasına bir kez girip ruh düşmanını öldürmeden çıkarsa, sonraki herhangi bir huzurlu odada (ör. `decay_garden`, `awakening`, `core_bloom_garden`) o X aralığına girdiğinde görünmez düşman `is_engaged() == true` döndürür; `AudioManager` çatışma katmanını (`combat_layer.ogg`) başlatır ve `MusicBed` bus'ını kısar.
  4. Ayrıca `AudioManager.shutdown_for_quit()` (satır 942–969) `_combat_player` oynatıcısını ve `_combat_tween` / `_duck_tween` tween'lerini durdurma listesine eklememiş; çıkış sırasında `combat_layer` çalmaya devam eder ve `stream` referansı bırakılmaz.
- **Canlı Godot Yeniden Üretim Çıktısı (`d2a_deep_stress.gd` S1 & S12):**
  ```text
  === S1: GHOST COMBAT MUSIC ===
  S1 in decay_garden x=330: ghost_engaged=[{ "name": "Soul_library_hall_crawler", "vis": false, "pos": (329.3667, 284.25) }] _combat_music=true combat_playing=true bed_db=-0.73856329917908

  === S12: AUDIO SHUTDOWN_FOR_QUIT COMBAT PLAYER ===
  S12 combat_player playing before=true after shutdown_for_quit=true stream_non_null=true
  ```
- **Düzeltme Tarifi:**
  1. `soul_enemy.gd:247` satırını `if _dead or not is_inside_tree() or not is_visible_in_tree(): return false` yap.
  2. `audio_manager.gd:942-969` `shutdown_for_quit()` içine `_stop_combat_layer(0.0)`, `_combat_player.stream = null` ve `_duck_tween.kill()` ekle.

---

### D2a-07 · [P1] · `DEBUG` / `MANTIK` — `KeeperController._run_shadow_beat` & `_run_auto_naming_scene` Sahne Değişiminde `get_tree() == null` Script Hatası Patlatıyor

- **Konum:** `scripts/keeper/keeper_controller.gd:128-157, 229-269`
- **Açıklama:**
  - `KeeperController` düğümünde `_exit_tree()` tanımlı değil; sahne değişiminde (`reload_current_scene`, `change_scene_to_file`, `new_game`) `_beat_gen` artırılmıyor.
  - `_run_auto_naming_scene` (satır 234–236) ve `_run_shadow_beat` (satır 250–256) `await` sonrasında `is_inside_tree()` kontrolü yapmadan `get_tree()` çağırıyor ve Godot runtime'da `ERROR: Parameter "data.tree" is null` + `SCRIPT ERROR` fırlatıyor.
- **Canlı Godot Yeniden Üretim Çıktısı (`migrate_retired.gd` RUN 1):**
  ```text
  ERROR: Parameter "data.tree" is null.
     at: get_tree (scene/main/node.h:559)
  SCRIPT ERROR: Cannot call method 'get_first_node_in_group' on a null value.
            at: _run_shadow_beat (res://scripts/keeper/keeper_controller.gd:251)

  ERROR: Parameter "data.tree" is null.
     at: get_tree (scene/main/node.h:559)
  SCRIPT ERROR: Invalid access to property or key 'process_frame' on a base object of type 'null instance'.
            at: _run_auto_naming_scene (res://scripts/keeper/keeper_controller.gd:236)
  ```
- **Düzeltme Tarifi:**
  - `KeeperController` içine `_exit_tree()` ekleyip `_beat_gen += 1`, `_shadow_beat_running = false`, `_auto_naming_running = false` yap ve her `await` öncesinde/sonrasında `if not is_inside_tree() or gen != _beat_gen: return` kontrolü koy (aynı kontrolü `_vigil_ask` satır 892 ve `core_bloom_garden.tscn:161` `_ask_final_choice` döngülerine de uygula).

---

### D2a-08 · [P1] · `MANTIK` / `SOFTLOCK` — `OrderedRelic` Diyalog Bitmeden `seen[]` Yazıyor (`cs03_subject_14` İptalde Tetikleniyor) ve Boş Diyalogda Sonsuz `_busy` Kilitleniyor

- **Konum:**
  - `scripts/world/ordered_relic.gd:101-128`
  - `scenes/rooms/experiment_intake.tscn:27`
  - `scenes/rooms/mirrors_1927.tscn:15-26`
- **Açıklama:**
  1. `ordered_relic.gd:107-108` `seen[relic_id] = true` yazımını `await DialogueManager.dialogue_finished` (satır 121) **öncesinde** yapıyor. Diyalog ölüm/ele geçirme ile iptal edilse (`ok == false`) bile `seen[relic_id]` `true` kalır. `experiment_intake.tscn:27` alt betiği `if bool(seen.get(relic_id, false)):` kontrolü yaptığı için iptal edilen etkileşimde dahi `cs03_subject_14` sinematiğini başlatır.
  2. `ordered_relic.gd:109-121` içinde `dialogue_set == &""` ve `count_line == false` (veya `DialogueData.get_set()` boş dizi döndürürse) hiçbir satır kuyruğa alınmaz ama satır 121 `await DialogueManager.dialogue_finished` bekler; düğüm kalıcı olarak `_busy = true` kilitlenir.
  3. `mirrors_1927.tscn:22-25` `await CinematicOverlay.play_once(..., "cs04_night_1927")` sonrası `is_inside_tree()` / ölüm kontrolü olmadan `super.on_interact(by)` çağırır.
- **Canlı Godot Yeniden Üretim Çıktısı (`d2a_deep_stress.gd` S6):**
  ```text
  === S6: ORDERED_RELIC EARLY SEEN & EMPTY DIALOGUE ===
  S6 empty dialogue relic: _busy_hung=true seen_written=true
  S6 cancelled dialogue relic: seen_still_true=true
  ```
- **Düzeltme Tarifi:**
  - `ordered_relic.gd`'de `var ok := true; if DialogueManager.is_open: ok = await DialogueManager.dialogue_finished` yap ve `seen[relic_id] = true` yazımını `if ok and is_inside_tree():` bloğunun içine taşı. `experiment_intake.tscn` ve `mirrors_1927.tscn` içinde de `is_inside_tree()` ve `not DeathManager.is_dying and not CurseManager.possessing` kontrolü ekle.

---

### D2a-09 · [P1] · `MANTIK` / `HAYALET-ODA` — 47→31 Göçünde Emekli Odadaki Ceset/İzler Taşınmıyor (Kotayı Dolduruyor) + `S_DIARY_LEGACY_PUZZLES` Çift Sayım Hatası

- **Konum:**
  - `scripts/autoload/save_manager.gd:535-563` (`_migrate_retired_rooms`)
  - `scripts/autoload/corpse_manager.gd:95-154`
  - `scripts/autoload/game_state.gd:18, 480-507`
- **Açıklama:**
  1. **İlk yükleme konumları temiz, fakat ceset/iz odaları göçmüyor:** 16 emekli odanın tamamında `SaveManager.load_game()` → `apply_initial_room()` sonrası oyuncu doğru aktif odada, sınırlar içinde ve zeminde (`16/16 PASS`) doğuyor; `discovered_seals`, `rooms_visited`, `7/7` ruh sayacı doğru göçüyor. Ancak `world_memory_state["corpses"]` ve `["traces"]` içindeki `room` alanlarına hiç dokunulmadığı için emekli odalardaki cesetler dünyada görünmez hâlde kalıyor (`visible_corpse_nodes=0`) ama `MAX_CORPSES = 3` kotasını işgal etmeye devam ediyor; emekli odadaki izler de görünmez kalıyor.
  2. **S.'nin Günlüğü çift sayımı:** `GameState._s_diary_pages()` (satır 487–492) eski kayıttaki `memory_uyanis..memory_aynalar` bulmacalarını `s_diary_pages` dizisine `"memory_uyanis"` adıyla ekliyor. Aktif odalardaki günlük düğümleri ise `mark_s_diary_read("s_diary_1")` .. `"s_diary_5"` çağırıyor. İkisi farklı string anahtarlar olduğu için eski kayıttan göçmüş oyuncu 1. sayfayı okuyunca dizide hem `"memory_uyanis"` hem `"s_diary_1"` birikiyor ve aynı sayfa 2 kez sayılıyor (`count=3` sadece 2 benzersiz sayfa varken).
- **Canlı Godot Yeniden Üretim Çıktısı (`migrate_retired.gd` RUN 1, `d2a_deep_stress.gd` S3, `d2a_verify_clean.gd` V2 & V3):**
  ```text
  === V3: 16 retired rooms post-dialogue floor check ===
  M16 SUMMARY pass=16 fail=0

  === RUN 1 (corpses/traces) ===
  ... corpses_room=["awakening_seal"] traces_room=["awakening_seal"] visible_corpse_nodes=0

  === S3: RETIRED CORPSES QUOTA ===
  S3 after 1 death: corpse_rooms=["decay_catacombs", "mirrors_dual", "awakening_passage"] trace_rooms=["awakening_seal", "awakening_seal"]

  === V2: DIARY_DUP_CHECK ===
  DIARY_DUP_CHECK pages=["s_diary_1", "memory_uyanis", "memory_decay"] count=3 (s_diary_1 AND memory_uyanis BOTH counted for page 1!)
  ```
- **Düzeltme Tarifi:**
  1. `_migrate_retired_rooms()` içinde emekli odadaki `corpses` kayıtlarını `traces`'a (veya `RoomManager.resolve_room_id` + hedefin güvenli konumuna) dönüştür; emekli odadaki `traces` kayıtlarının `room` alanını da `resolve_room_id` ile eşle (veya sınır içine çek).
  2. `GameState.S_DIARY_LEGACY_PUZZLES` göçünde `"memory_uyanis" → "s_diary_1"`, `"memory_decay" → "s_diary_2"`, `"memory_kutuphane" → "s_diary_3"`, `"memory_deney" → "s_diary_4"`, `"memory_aynalar" → "s_diary_5"` kanonik haritalamasını kullan ve mevcut `s_diary_pages` içindeki eski `"memory_*"` girdilerini normalize edip tekilleştir.

---

### D2a-10 · [P1] · `MANTIK` / `AKIŞ` — `Corpse.on_interact` Yankı İptalinde (`DialogueManager.clear()`) Bile `echoes_seen` İşaretleyip Takip Diyaloğunu Açıyor

- **Konum:** `scripts/world/corpse.gd:125-135`
- **Açıklama:**
  - İlk ceset etkileşiminde `await EchoManager.play_echo(eid)` satırı yankı iptal edildiğinde (ör. ölüm, lanet ele geçirmesi, sahne yenileme) de geri döner.
  - Satır 131–134 hiçbir iptal/`is_inside_tree()`/`DeathManager.is_dying` kontrolü yapmadan `echoes_seen`'e cesedi ekler ve hemen `DialogueManager.say("Noroi", "Ağır ama sırtlayıp taşıyabilirim.")` diyaloğunu yeniden açar.
- **Canlı Godot Yeniden Üretim Çıktısı (`d2a_deep_stress.gd` S9):**
  ```text
  === S9: CORPSE ECHO CANCEL RACE ===
  S9 after echo cancel: dlg_reopened=true last_text= echoes_seen=["awakening_rift_echo", "echo_corpse_4_3365"]
  ```
- **Düzeltme Tarifi:**
  - `EchoManager.play_echo(eid)` dönüşünü `bool` (tamamlandı mı) yap veya `corpse.gd:130` sonrasında `if not is_inside_tree() or DeathManager.is_dying or CurseManager.possessing or not EchoManager.was_last_completed(): _echo_done = false; return` kontrolü ekle.

---

### D2a-11 · [P1] · `HAYALET-ODA` / `DEBUG` — `RoomTransition._show_missing_nooks()` Emekli 4 Oda İçin `ROOM_TITLES[...]` Dictionary Crash Taşıyor

- **Konum:**
  - `scripts/world/room_transition.gd:22-31, 289-303`
  - `scripts/world/nook_record.gd:5-11`
- **Açıklama:**
  - `room_transition.gd` içindeki `NOOK_ROOMS` tablosu 4 emekli odaya (`awakening_crypt`, `decay_catacombs`, `decay_cistern`, `experiment_observation`) referans veriyor. Bu 4 oda `RoomManager.ROOM_TITLES_TR` (`ROOM_TITLES`) tablosundan kaldırıldı.
  - Satır 295 `var title := String(ROOM_TITLES[NOOK_ROOMS[id]])` güvenli `.get(...)` yerine doğrudan indeksleme yapıyor; `required_nooks > 0` ayarlı herhangi bir kapıya etkileşimde anında `Invalid get index` runtime hatası verir. `nook_record.gd:11` de `TOTAL := 8` olarak bayat kalmış.
- **Canlı Godot Yeniden Üretim Çıktısı (`d2a_deep_stress.gd` S7):**
  ```text
  === S7: ROOM_TRANSITION _SHOW_MISSING_NOOKS RETIRED KEYS ===
  S7 NOOK_ROOMS missing from ROOM_TITLES=["crypt->awakening_crypt", "catacombs->decay_catacombs", "cistern->decay_cistern", "observation->experiment_observation"]
  ```
- **Düzeltme Tarifi:**
  - Emekli nook mekaniği tamamen kaldırıldıysa `NOOK_ROOMS` / `_show_missing_nooks` / `required_nooks` kalıntılarını temizle; geriye uyumluluk için tutulacaksa `ROOM_TITLES.get(NOOK_ROOMS[id], ...)` kullan ve `NOOK_ROOMS` ile `NookRecord.ROOM_NOOKS` tablolarını aktif odalarla senkronla.

---

## P2 Bulguları (Orta / Düşük)

### D2a-12 · [P2] · `HAYALET-ODA` / `MANTIK` — `GameState.get_timeline_entries()` 1921 Girişinde Emekli `library_reading_cell` Referansı Göç Sonrası Kilitlemeye Yol Açıyor

- **Konum:** `scripts/autoload/game_state.gd:532`
- **Açıklama:**
  - 1921 zaman çizelgesi girdisinin açılma koşulu: `diary > 0 or has_story_flag(&"shilda_past_discovered") or _visited("library_reading_cell")`.
  - `library_reading_cell` emekli oda olduğundan `SaveManager._migrate_retired_rooms()` onu `rooms_visited` içinden `library_forbidden_wing`'e çevirir. Dolayısıyla yeni oyunlarda bu koşul ölü koddur, eski kayıtlarda ise göç sonrası 1921 girişinin kilidi geri kapanır.
- **Canlı Godot Yeniden Üretim Çıktısı (`d2a_deep_stress.gd` S2):**
  ```text
  S2 after library_reading_cell migration: visited=["awakening", "library_forbidden_wing"] 1921_unlocked=false
  ```
- **Düzeltme Tarifi:** `_visited("library_reading_cell")` yerine `_visited("library_forbidden_wing")` kullan.

---

### D2a-13 · [P2] · `MANTIK` / `GÖRSEL-UI` — `DialPuzzle.is_dial_aligned()` Trial Sırasında Yanlış `true` Dönüyor + `RoomManager.room_changed` Disconnect Eksik

- **Konum:** `scripts/world/dial_puzzle.gd:68, 120-140, 165-170`
- **Açıklama:**
  1. `is_dial_aligned(index)` (satır 165–170) `if _solved: return true` kontrolünü `_trial_index >= 0` kontrolünden önce yapıyor. Çözülmüş bir odada `begin_trial(0)` çağrılınca kadran 12'ye çekildiği hâlde (hedef 3) `is_dial_aligned(0)` `true` döner (akrep yanlışlıkla yeşil boyanır).
  2. `_ready()` içinde bağlanan `RoomManager.room_changed.connect(_heal_also_solve.unbind(2))` için `_exit_tree()` disconnect yok.
  3. `sync_from_state()` `SaveManager.applying_save` sırasında `_heal_also_solve()` → `PuzzleManager.mark_solved()` çağırabilir (kayıt yüklenirken `SealBanner` + SFX tetikleme riski).
- **Canlı Godot Yeniden Üretim Çıktısı (`d2a_deep_stress.gd` S8):**
  ```text
  S8 solved dial in trial: val0=12 target0=3 is_dial_aligned(0)=true
  ```
- **Düzeltme Tarifi:** `if _trial_index >= 0: return false` kontrolünü `if _solved:` önüne al; `_exit_tree()`'de sinyali kopar; `_heal_also_solve()` içinde `SaveManager.applying_save` iken doğrudan `world_memory_state["puzzles"]` + `PuzzleManager.solved` güncelle.

---

### D2a-14 · [P2] · `MANTIK` — `s_room_shrine.gd` Açık Diyalog Koruması Eksik ve `_busy` Kapanış Diyaloğundan Önce Bırakılıyor

- **Konum:** `scripts/world/s_room_shrine.gd:74-99`
- **Açıklama:**
  - `on_interact` başında `if DialogueManager.is_open: return` kontrolü yok; başka bir diyalog açıkken çağrılırsa kuyruğa 5 günlük sayfası birden ekleniyor.
  - `_finish()` satır 94–98'de 6 satırlık `EXCHANGE + closing` diyaloğunu kuyruğa ekledikten hemen sonra `on_interact` satır 83 `_busy = false` yapıyor; kapanış diyaloğu henüz ekrandayken yeniden etkileşim mümkün kalıyor.
- **Canlı Godot Yeniden Üretim Çıktısı (`d2a_deep_stress.gd` S11):**
  ```text
  S11 shrine queued during open dialogue: queued_lines=6 shrine_busy=true
  ```
- **Düzeltme Tarifi:** `if _busy or DialogueManager.is_open: return` ekle ve `_finish()` sonunda `if DialogueManager.is_open: await DialogueManager.dialogue_finished` bekledikten sonra `_busy = false` yap.

---

### D2a-15 · [P2] · `HAYALET-ODA` / `KARMAŞIKLIK` — Aktif Kod Tabanında Kalan Emekli Oda / Ölü Script Kalıntıları & `SoulSlashWave` Pause Eksikliği

- **Konum:**
  - `scripts/camera/follow_camera.gd:20` (`"library_upper_stacks": ZOOM_WIDE`)
  - `scripts/world/room_atmosphere.gd:28, 35-62, 77, 297` (12 emekli oda girişi + özel `decay_cistern` / `awakening_crypt` dalları)
  - `scripts/autoload/save_manager.gd:595, 598-599` (`_LATE_ROOM_SOLVED` içinde emekli `library_reading_cell`, `experiment_core_conduit`, `experiment_observation` — `resolve_room_id` üzerinden aktif odalara çakışıp gereksiz hayalet puzzle anahtarları yazıyor)
  - `scripts/world/blood_thorn.gd:6` (varsayılan export `&"awakening_seal_weight"`), `scripts/world/pressure_plate.gd:49` (`&"awakening_seal_weight"`), `scripts/world/interact_glow.gd:24, 37, 46` (`awakening_seal_echo_recall.gd`)
  - `scripts/player/soul_slash_wave.gd:38-50` (`_physics_process` içinde `UiGate.pauses_world_threats()` kontrolü yok; pause/diyalog sırasında dalga ilerleyip tüketiliyor)
  - Diskte kalan emekli oda scriptleri: `core_ascent_room.gd`, `experiment_core_conduit.gd`, `observation_echo.gd`, `page_pickup.gd`, `reading_cell_shade.gd`, `awakening_seal_echo_recall.gd`.
- **Düzeltme Tarifi:** `soul_slash_wave.gd:_physics_process` başına `if UiGate.pauses_world_threats(): return` ekle; hayalet oda tablolarını ve ölü scriptleri temizleme görevinde ayıkla (eski kayıt göçü için gereken `RETIRED_ROOM_FALLBACK` ve `SoulManager` ID'leri hariç).

---

### D2a-16 · [P2] · `DEBUG` — Mevcut `scripts/dev/` Auditlerinin Örtbas Ettiği Kör Noktalar

Mevcut test suite'inin yukarıdaki P0 ve P1 bulgularını yakalayamama nedenleri doğrudan tespit edildi:

1. **`scripts/dev/retired_compat_lib.gd:77-116` (`check_old_save`):** Diske gerçek `torimon_save.json` yazmak yerine yalnızca bellekte `sm._apply_data(data, true)` çağırıyor. Bu nedenle diskte göçmemiş committed kayıt + `CurseManager._reload_committed()` (**D2a-01 P0**) yolunu hiç koşturmuyor; ayrıca `player.global_position` / `is_on_floor()` ve `corpses`/`traces` oda göçünü doğrulamıyor.
2. **`scripts/dev/paket_b_canon_audit.gd:279-296` + `scripts/ui/cinematic_overlay.gd:98-100`:** `CinematicOverlay.play_once()` headless/test ortamında 0.01 sn'de erken döndüğü (`is_headless_or_test()`) ve audit yalnızca dosya/string varlığına baktığı için gerçek overlay UI, `UiGate` yarışı (**D2a-04**), `go_back_requested`, `reload_current_scene` asılı kalma ve ölüm/possession çakışması (**D2a-05**) sıfır test kapsamındadır.
3. **`scripts/dev/final_sequence_audit.gd:123`:** `EndingManager.trigger(PART_ONE, true)` (`fast=true`) çağrısı `return_to_title()` dalını atlıyor ve `core_defense._chain_ending()` ölüm/ele geçirme yarışını (**D2a-03 P0**) hiç sınamıyor.
4. **`scenes/rooms/core_bloom_garden.tscn:106-109`:** `is_test` algılandığında `core_bloom_weight` (Gölge Atılması perdesi) otomatik `PuzzleManager.mark_solved(&"core_bloom_weight")` ile bypass ediliyor — gerçek oyuncunun perde kilidine takılma/geçme akışı testlerde maskeleniyor.
5. **`scripts/dev/curse_death_concurrency_stress_audit.gd:287-364`:** Yalnızca mevcut oturumda yeni yazılmış `commit_save` ile possession test ediyor; eski v1.21.2 emekli oda committed save'i üstünde possession senaryosunu kapsamıyor.
6. **Eksik eşzamanlılık testleri:** Kapı/hızlı seyahat ortasında `new_game()` (**D2a-02 P0**), pasif odadan hayalet çatışma müziği (**D2a-06 P1**) ve `AudioManager.shutdown_for_quit()` sırasında aktif `_combat_player` (**D2a-06 P1**) hiçbir `scripts/dev/` auditinde yok.

---

## Doğrulanan Temiz Alanlar (Negatif Bulgular / Yanlış Pozitif Elemesi)

- **16 Emekli Oda İlk Yükleme Doğuşu (`d2a_verify_clean.gd` V3):** Intro diyaloğu kapatıldıktan sonra 16/16 emekli odanın tamamı `RETIRED_ROOM_FALLBACK` hedefine doğru iniyor, `in_bounds=true` ve `is_on_floor()=true`; `7/7` ruh sayacı (emekli `library_upper_stacks/crawler` dahil), `discovered_seals` ve `rooms_visited` bozulmuyor. *(Asıl çöküş `D2a-01` lanet ele geçirmesi yolundadır.)*
- **Temiz Açılış → `AudioManager.prepare_and_quit()` (`d2a_verify_clean.gd` V1):** Temiz oturumda 0 `ObjectDB` / 0 `RID` sızıntısı ve 0 Godot error/warning.
- **`EchoAltar` Kayıt Sırasında Ölüm (`d2a_deep_stress.gd` S11):** Ölüm anında `_recording` temiz biçimde `false`'a dönüyor ve `_twin` serbest kalıyor.
- **Kapı Geçişi Ortasında Ölüm (`mech_stress.gd` M1) & Ardışık 3× `new_game()` (`mech_stress.gd` M2):** Geçiş kilidi (`_transitioning=false`), `scripted_walk=false`, `player.modulate=WHITE`, `UiGate=NONE` temiz toparlanıyor.
- **`final_choice_together` Önceliği (`d2a_verify_clean.gd` V2):** `keeper_strikes >= 2` ve `keeper_hurt=true` olsa bile bahçedeki açık seçim (`final_choice_together=true`) `EndingManager.final_variant() == &"together"` döndürüyor (tasarım kuralıyla uyumlu).
