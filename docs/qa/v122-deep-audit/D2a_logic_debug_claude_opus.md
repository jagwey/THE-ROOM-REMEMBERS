# D2a — Kod Mantığı, Mekanikler, 47→31 Kayıt Göçü, Sinematik & Derin Runtime Debug

- **Sürüm / commit:** v1.22.0 · `1c34fb2`
- **Ajan:** claudeAgent · claude-opus-5-5 (salt-analiz; oyun dosyalarına dokunulmadı)
- **Godot:** 4.7.2 headless, izolasyon: `XDG_DATA_HOME=/tmp/trr_v122_d2a/xdg XDG_CACHE_HOME=/tmp/trr_v122_d2a/cache`, `TORIMON_TEST=1`
- **Geçici betikler:** `/tmp/trr_v122_d2a/{migrate_retired,cinematic_stress,mech_stress}.gd`. Not: makine yeniden başlatıldığı için `/tmp` temizlendi; betik ve log dosyaları artık diskte yok. Aşağıdaki çıktılar koşu anında alınıp buraya aynen kopyalandı. Her bulgunun altında yeniden üretme adımı var.

## Özet

| Önem | Sayı |
|---|---|
| P0 | 0 |
| P1 | 1 |
| P2 | 8 |

Bütün P0 adayları (input softlock, kalıcı UiGate kilidi, çökme) canlı testte elendi. Sinematik overlay normal bitişte, skip spam'inde, ölümle ve possession ile çakışmada gate'i her seferinde serbest bırakıyor. Kayıt göçü 16 emekli odanın hepsinde doğru aktif odaya ve sınır içine iniyor. Asıl risk, **possession (Lanet %100) sırasında committed kaydın yeniden okunması**. Bu yol göç katmanını atlıyor (D2a-01).

---

## Koşulan stres senaryoları

### S1 — 16 emekli oda için eski kayıt yükleme (`migrate_retired.gd`, D2A_MODE=load)
Sahte bir v6 kaydı yazıldı. İçeriği:
- `room` ve `checkpoint_room` emekli id'de, checkpoint x=2400, resume de emekli odada.
- Emekli odada 1 ceset ve 1 iz.
- 8 ruh id'si: 7 güncel + `library_upper_stacks/crawler`.
- `s_diary_1..5`, `shilda_named`.
- `discovered_seals=[awakening_seal, decay_catacombs, awakening]`.

Kayıt yazıldıktan sonra `main.tscn` yüklendi. 16/16 odanın sonucu:
- `active == fallback`, `cp_room == fallback`.
- Konum sınırlar içinde. awakening_seal→awakening_passage için (600,288). Diğerlerinde joystick itmesi nedeniyle (150,287.98).
- `diary=5`, `souls=7/7`.
- `seals → ["awakening","awakening_passage","decay_vines"]`.
- `on_floor=false`: Başlık/intro sırasında fizik adımı yok, bu bir ölçüm artefaktı. y değeri zemin seviyesinde. Betik bu yüzden "FAIL" bastı ama oyun hatası değil.
- **Gerçek sorunlar:** `corpses_room`/`traces_room` emekli id'de kaldı ve `visible_corpse_nodes=0` (D2a-02). Sahne kurulumunda keeper coroutine hataları çıktı (D2a-04).

### S2 — Emekli committed kayıt + possession (`D2A_MODE=possess`, 4 oda × CPX 2400/700)
awakening_seal, library_upper_stacks, core_ascent ve mirrors_dual için 4/4 FAIL (D2a-01).

### S3 — Sinematik overlay stres (`cinematic_stress.gd`, overlay doğrudan instance edildi)
| Test | Sonuç |
|---|---|
| T1 normal bitiş (cs01) | `using_video=true duration=5.0`, oynarken `cutscene=true blocks_move=true`. 5201 ms'de bitti, `finished=1`, ardından `cutscene_after=false` ✅ |
| T2 grace içi ESC | `elapsed=0.0208 closing=false`, yani yok sayıldı ✅ |
| T2 skip spam (ESC/SPACE/E ×6) | `finished=1`, kapanış 89 ms, `cutscene_after=false` ✅ |
| T3 iki overlay aynı anda | Önce `cutscene=true`. A kapanınca **B hâlâ oynarken `cutscene=false`** ❌ (D2a-05) |
| T4 overlay sırasında ölüm | `is_dying=true layer=5(DEATH)`. 4788 ms sonra `dying=false finished=1 cutscene=false layer=0` ✅ |
| T5 overlay sırasında possession (curse 100) | `possessing=true`. 4588 ms sonra `possessing=false finished=1 cutscene=false layer=0` ✅ |
| T6 overlay sırasında `reload_current_scene` | `finished=0`, **`waiter_resumed=false`**, `cutscene=false`, statik `_active_overlay` geçersiz ❌ (D2a-06) |
| Ses bus'ları | Önce ve sonra `Master=0.0` aynı. Overlay hiçbir bus'a dokunmuyor ✅ |

### S4 — Mekanik çakışmalar (`mech_stress.gd`)
| Test | Sonuç |
|---|---|
| M1 kapı geçişinin 0.25. sn'sinde ölüm (awakening→awakening_balcony) | Geçiş iptal edildi. `active=awakening lock=false modulate=1 scripted_walk=false layer=0 fades=0` ✅ |
| M2 art arda 3× `SaveManager.new_game()` | `active=awakening player_ok=true pos=(150,288) lock=false layer=0`, hata yok ✅ |
| M3 kapı geçişi sürerken `new_game()` | Yeni oyun **`active=awakening_balcony`** ile başladı. Ayrıca `ERROR: Error calling method from CallbackTweener: 'GDScript::_end_walk': Cannot convert argument 1 from Object to Object.` ❌ (D2a-07) |

### S5 — ObjectDB sızıntısı
S3 ve S4 loglarında `leaked` veya `ObjectDB instances leaked` satırı **yok** (0 eşleşme). T6'da askıda kalan coroutine'ler (D2a-06) çıkışta sızıntı uyarısı üretmedi.

---

## Bulgular

### D2a-01 · P1 · HAYALET-ODA / SOFTLOCK-benzeri ilerleme gerilemesi
**Possession sonrası `_reload_committed` emekli oda id'sini çözmüyor. Oyuncu `awakening`'e atılıyor ya da boşluğa düşüp ölüyor.**

- **Dosya:** `scripts/autoload/curse_manager.gd:188-210` (`_reload_committed`). Ham committed JSON'dan `checkpoint_room` okunuyor (188). Sonra `if not RoomManager.has_room(room) … room = &"awakening"` (190). Konum olarak eski checkpoint'in ham koordinatı alınıyor (193 `read_coord`). Ardından `enter_room` (206) ve `respawn_at` (209). `RoomManager.resolve_room_id` hiç çağrılmıyor. Emekli odalar `main.tscn`'de instance edilmediği için `has_room(retired)` false döner ve oda awakening'e düşer, ama koordinat geç oyun odasının koordinatı olarak kalır.
- **Neden kalıcı:** `SaveManager._migrate_retired_rooms` (save_manager.gd:535-562) yalnız bellekteki durumu göç ettiriyor. Committed dosya bir sonraki `commit_save`'e (mühür veya Kaydet-Çık) kadar emekli id'yi tutmaya devam ediyor. Arada gelen her possession aynı şeyi tekrarlar.
- **Canlı çıktı (S2, 4/4 oda, CPX=2400):**
  ```
  active=awakening pos=(2400.0, 428.25) bounds=[P:(0,0),S:(1280,360)] in_bounds=false
  +1s: deaths 12→13, respawn awakening (120,288); cp_room/life_room=awakening; save_game resume=awakening
  ```
  **CPX=700:** `active=awakening pos=(700,288)`. Oyuncu sınır içinde ve zeminde ama yanlış odada: geç oyun oyuncusu başlangıç odasına atılıyor. Günlükten hızlı yolculukla kurtarılabildiği için P0 değil.
- **Düzeltme:**
  1. `_reload_committed` içinde oda okunduktan hemen sonra `var was_retired := RoomManager.is_retired_room(room); room = RoomManager.resolve_room_id(room)` uygula.
  2. `was_retired` ise ya da `cp` `RoomManager.get_room_bounds(room)` dışında kalıyorsa `pos = RoomManager.get_room_default_checkpoint(room)` kullan. Joystick için `_clear_of_joystick` ile aynı x≥150 kuralını uygula.
  3. Kalıcı çözüm: `load_game` içinde göç gerçekleştiyse (`retired_room_migrated`) committed dosyayı bir kez yeniden yaz: `commit_save(&"retired_migration")`.
  4. `curse_reload_audit.gd`'ye bir "emekli committed + possession" senaryosu ekle.

### D2a-02 · P2 · HAYALET-ODA
**Ceset ve iz kayıtlarının `room` alanı göç ettirilmiyor. Bu kayıtlar kalıcı olarak görünmez kalıyor ve MAX_CORPSES slotunu işgal ediyor.**
- **Dosya:** `scripts/autoload/save_manager.gd:535-562`. Göç yalnız `life.room`, `life.checkpoint_room`, `resume`, `rooms_visited` ve `discovered_seals` alanlarını kapsıyor. `corpses[].room`, `traces[].room` ve `echo_sites`/`puzzles` içindeki oda anahtarları dokunulmadan kalıyor. `scripts/autoload/corpse_manager.gd` (ceset `room` String olarak saklanır, satır 42) ve `rebuild_world_corpses` aktif oda string'ine göre süzüyor. Emekli id hiçbir zaman aktif olmadığı için bu kayıtlar sahneye çizilmiyor.
- **Canlı çıktı (S1, 16/16):** `corpses_room=<emekli id> traces_room=<emekli id> visible_corpse_nodes=0`. `_trim_excess` (MAX_CORPSES=3) sonrasında oluşan izler de emekli id'yi devralıyor.
- **Etki:** Eski kayıttaki ceset (taşınacak bulmaca aracı) ve iz kayboluyor. 3 slottan biri ölü bir kayıt tarafından tutuluyor.
- **Düzeltme:** `_migrate_retired_rooms` içine `CorpseManager` verisi için bir döngü ekle. `room = resolve_room_id(room)` uygula ve konumu hedef odanın `get_room_default_checkpoint` değerine (ya da bounds içine clamp edilmiş haline) çek. Bağlı plaka (anchor) bilgisini sıfırla. Aynısını `traces` için yap. Alternatif olarak emekli odadaki ceset/izleri silip `corpse_count` değerini düzelt.

### D2a-03 · P2 · HAYALET-ODA
**`discovered_seals` göçü, emekli odanın mühürünü fallback odanın mühürü olarak "bilinen" sayıyor.**
- **Dosya:** `scripts/autoload/save_manager.gd:557-562` (`seals.append(resolve_room_id(id))`). Bu dizi yalnız `scripts/world/memory_seal_point.gd:87-99` içinde (`was_known`) kullanılıyor.
- **Canlı çıktı (S1):** `[awakening_seal, decay_catacombs, awakening]` → `["awakening","awakening_passage","decay_vines"]`. Oyuncu `awakening_passage` ve `decay_vines` mühürlerine hiç ulaşmamış olsa da bunlar keşfedilmiş sayılıyor ve ilk keşif sunumu atlanıyor.
- **Düzeltme:** Emekli id'leri fallback'e çevirmek yerine diziden düşür: `if RoomManager.is_retired_room(id): continue`. Ya da mühür kimliğini oda id'sinden ayır.

### D2a-04 · P2 · DEBUG
**Keeper beat coroutine'leri sahne değişiminde ağaçtan düşüyor ve null tree hatası basıyor.**
- **Dosya:** `scripts/keeper/keeper_controller.gd:234-236` (`_run_auto_naming_scene`: `await get_tree().create_timer` ve döngüde `await get_tree().process_frame`) ile `:249-251` (`_run_shadow_beat`: `get_tree().get_first_node_in_group`). `_beat_gen` koruması var, `is_inside_tree()` koruması yok.
- **Canlı çıktı (S1 yükleme ve Yeni Oyun reload'u sırasında):**
  ```
  ERROR: Parameter "data.tree" is null ... _run_shadow_beat (keeper_controller.gd:251)
  SCRIPT ERROR: Cannot call method 'get_first_node_in_group' on a null value.
  ERROR: ... _run_auto_naming_scene (keeper_controller.gd:236)
  SCRIPT ERROR: Invalid access to property or key 'process_frame' on a base object of type 'null instance'.
  ```
- **Etki:** Oynanışa etkisi yok, çünkü düğüm zaten siliniyor. Ancak loglara SCRIPT ERROR düşüyor ve audit'lerin "0 error" kapısını kirletiyor.
- **Düzeltme:** Her `await` sonrasında ve döngü koşulunda `if not is_inside_tree(): return` kontrolü ekle. Döngüyü `while is_inside_tree() and gen == _beat_gen and …` haline getir. `_exit_tree()` içinde `_beat_gen += 1` yap.

### D2a-05 · P2 · MANTIK
**Bütün overlay'ler aynı UiGate kaynak anahtarını paylaşıyor. Biri kapandığında diğeri hâlâ oynarken gate açılıyor.**
- **Dosya:** `scripts/ui/cinematic_overlay.gd:9` (`GATE_SOURCE := &"cinematic_overlay"`), `:560-583` (`_lock_gate`/`_release_gate`), `scripts/autoload/ui_gate.gd:112-126` (`push_cutscene` aynı anahtar zaten varsa no-op).
- **Kuyruk yarışı:** `play_once` (cinematic_overlay.gd:102-110) içinde birden fazla çağıran aynı `_active_overlay.finished` sinyalini bekliyorsa, sinyal yayıldığı karede hepsi uyanıyor ve aynı anda overlay kuruyor.
- **Canlı çıktı (S3-T3):** `T3 both alive cutscene=true`, ardından `T3 A freed; B alive=true B closing=false cutscene=false`. B oynarken CUTSCENE katmanı düştü. Gerçek oynanışta katman NONE'a iner ve oyuncu sinematiğin altında hareket edebilir.
- **Etki:** Mevcut 4 tetik farklı odalarda olduğu için bugün pratikte tetiklenmiyor. Yeni bir cs eklendiğinde ya da `force=true` kullanıldığında devreye girer.
- **Düzeltme:** Kaynağı overlay başına benzersiz yap: `StringName("cinematic_overlay_%d" % get_instance_id())`. `play_once` içinde bekleyişi bir döngüye çevir: `while is_instance_valid(_active_overlay) and not _active_overlay.is_queued_for_deletion(): await _active_overlay.finished`. `_active_overlay = overlay` atamasını aynı karede yap.

### D2a-06 · P2 · AKIŞ
**Overlay sahne reload'unda serbest kalırsa `finished` hiç yayılmıyor ve `await play_once(...)` bekleyenleri sonsuza kadar asılı kalıyor.**
- **Dosya:** `scripts/ui/cinematic_overlay.gd:174-178` (`_exit_tree` gate'i bırakıyor ama `finished.emit()` yok), `:535-558` (`_finish`, `await tw.finished`). Etkilenen çağıranlar: `keeper_controller.gd:871`, `scripts/story/shilda_garden_trust.gd:65` (sonrasında `_open_way()` ve `_busy=false`).
- **Canlı çıktı (S3-T6):** `post-reload overlay_alive=false finished=0 waiter_resumed=false cutscene=false layer=0`
- **Etki:** Gate doğru serbest kalıyor, yani softlock yok. Askıda kalan coroutine'ler (ve `_busy=true`) eski düğümlerle birlikte siliniyor. Bugün oyuncu bunu tetikleyemiyor çünkü CUTSCENE katmanında menü açılmıyor (`session_menu.gd:303`, `:730`). Risk gelecekteki çağıranlarda, örneğin autoload'dan `await play_once` kullanılırsa.
- **Düzeltme:** `_exit_tree` içinde `if not _closing: _closing = true; finished.emit()` ekle (tek seferlik bayrakla). `_finish` içinde de `await tw.finished` yerine ağaçtan çıkışa dayanıklı bir yol kullan: tween'i `process_mode=ALWAYS` olan overlay'e bağla ve `is_inside_tree` kontrolü yap.

### D2a-07 · P2 · AKIŞ
**Kapı geçişi coroutine'i sahne reload'undan sağ çıkıyor. Yeni oyun, eski kapının hedef odasında başlıyor.**
- **Dosya:** `scripts/autoload/room_manager.gd:303-312`. `await tw.finished` sonrasında yalnız `is_instance_valid(tree)` kontrol ediliyor; sahne kimliği ya da reload sayacı kontrol edilmiyor. Ardından `enter_room(target_room, target_spawn)` yeni sahnede çalışıyor. Ek olarak `room_transition.gd:455` `_end_walk.bind(player)` freed oyuncuyla çağrılıyor.
- **Canlı çıktı (S4-M3):**
  ```
  M3 new_game mid-door: lock=false active=awakening_balcony ...
  ERROR: Error calling method from CallbackTweener: 'GDScript::_end_walk': Cannot convert argument 1 from Object to Object.
  ```
  Karşılaştırma için M2'de (geçiş yokken) `new_game` sonrası oda `awakening`.
- **Etki:** Geçiş sırasında `UiGate.set_cutscene(true)` olduğu için (room_transition.gd:430) oyuncu pause menüsünü açamıyor. Bugün yalnız programatik bir reload ile, ya da geçiş ~0.5 sn içinde dışarıdan bir reload gelirse tetiklenir. Gizli bir tuzak.
- **Düzeltme:** RoomManager'a `var _travel_epoch: int` ekle ve `reset_registry()` içinde artır. `_run_door_travel` başında değeri yakala; her `await` sonrasında `if epoch != _travel_epoch: DoorScript.reset_transition_lock(); return`. `_end_walk` callback'ini `tw.tween_callback(func(): DoorScript._end_walk(player) if is_instance_valid(player) else null)` biçiminde guard'la.

### D2a-08 · P2 · MANTIK
**cs01/cs02, uygulama sinematik sırasında öldürülürse bir daha oynamıyor.**
- **Dosya:** `scripts/keeper/keeper_controller.gd:869-871`. Önce `vigil_parted=true` ve `SaveManager.save_game()`, sonra `play_once`. `scripts/story/shilda_garden_trust.gd:62-65`. Önce `BEAT_KEY=true` ve `save_game()`, sonra `play_once`. `scripts/ui/cinematic_overlay.gd:96`: `mark_seen` bellekte yazılıyor ama diske bir sonraki save'de iniyor.
- **Kanıt (kod izi; Android'de app-kill testi yapılmadı):** Yeniden açılışta resume kaydında tetik bayrağı true. `_vigil_try_finish` satır ~860'taki `vigil_parted` erken dönüşüyle, shilda_garden_trust da 38-46'daki BEAT_KEY dalıyla sinematiği atlıyor. Sinematik kaybolur ama ilerleme kaybolmaz (shilda dalında `_open_way()` çalışıyor).
- **Düzeltme:** Tetik bayrağını sinematik bittikten sonra kaydet. Ya da tetik dalında `if not CinematicOverlay.has_seen(...)` ise `play_once(force=true)` çağır ve `mark_seen`'i `finished` sonrasına taşı.

### D2a-09 · P2 · DEBUG (audit kör noktaları)
- `scripts/ui/cinematic_overlay.gd:98-100`: `is_headless_or_test()` true iken (headless veya TORIMON_TEST/SMOKE) overlay hiç kurulmuyor. Bu yüzden skip, grace, gate, fade ve `finished` mantığını hiçbir `scripts/dev/*_audit.gd` sınamıyor. `grep cinematic_overlay scripts/dev` yalnız `dialogue_lint_audit.gd` ve `paket_b_canon_audit.gd` döndürüyor, ikisi de metin/kanon kontrolü yapıyor. D2a-05 ve D2a-06 bu boşluk yüzünden yakalanmadı.
- `scripts/dev/retired_compat_lib.gd` ve onu kullanan 10 audit "emekli kayıt çökmeden göç eder" kontrolünü yapıyor, ama ceset/iz `room` alanına (D2a-02), possession ile committed reload'a (D2a-01) ve `discovered_seals` anlamına (D2a-03) bakmıyor. `curse_reload_audit.gd` emekli oda id'si içeren bir committed kayıt senaryosu içermiyor.
- **Düzeltme:** `cinematic_overlay_audit.gd` ekle. Overlay'i `CO.new(); _configure(id); add_child` ile doğrudan kursun ve T1-T6 senaryolarını assert etsin (bu rapordaki S3). `retired_compat_lib` içine `check_corpses_migrated()` ve `check_possession_reload_retired()` yardımcılarını ekle.

---

## Bulgu çıkmayan alanlar (canlı doğrulandı)
- **Ses/müzik bus restorasyonu:** Overlay AudioServer'a dokunmuyor. Video `volume_db=-80`. `AudioManager._on_gate_changed` (audio_manager.gd:775-777) yalnız başlık modunu yönetiyor. Bus snapshot'ları önce ve sonra aynı (S3). Restorasyon riski yok. Not: sinematik sırasında bölge müziği kısılmadan çalmaya devam ediyor; bu bir tasarım tercihi.
- **Geri tuşu:** Overlay `_input` KEY_BACK'i skip olarak tüketiyor. `WM_GO_BACK_REQUEST` yolunda `_on_go_back` → `handle_back` CUTSCENE katmanında menü açmıyor (`session_menu.gd:303`, `mobile_input_manager.gd:253-262`). Android cihazda ayrıca doğrulanmadı.
- **Ölüm ve possession ile çakışma, skip spam, grace:** S3 T2, T4 ve T5 temiz.
- **Kapı geçişinde ölüm, art arda Yeni Oyun:** S4 M1 ve M2 temiz.
- **7 ruh:** Emekli `library_upper_stacks/*` id'leri sayılmıyor, `souls=7/7` (S1).

## Kapsam sınırı (canlı test edilmedi)
`dial_puzzle.gd`, `ordered_relic.gd` (cs03 inline alt sınıfı `experiment_intake.tscn:27`), `s_room_shrine.gd` ve `core_defense.gd` (son dalga, dalga sırasında ölüm/possession) bu oturumda yalnız yüzeysel okundu ve stres testine alınmadı. `core_defense.gd:251-258` oda değişiminde ve possession başlangıcında `_cancel` çağırıyor; bunun ötesinde bir iddiada bulunulmuyor.

## Yeniden üretme (özet)
1. İzolasyon export'larını yap. Ardından `TORIMON_TEST=1 TORIMON_FRESH=1 godot --headless --path . -s <betik>` ile koş.
2. **S3:** `main.tscn`'i yükle. `var o = load("res://scripts/ui/cinematic_overlay.gd").new(); o._configure("cs01_awakening_rift"); current_scene.add_child(o)`. Ardından `Input.parse_input_event(ESC)`, ikinci bir overlay, `DeathManager.request_death(&"hazard")`, `CurseManager.set_curse(100)` ve `reload_current_scene()` senaryolarını uygula.
3. **S4:** Aktif odada `room_transition.gd` script'li ilk kilitsiz kapı için `door._travel(player)` çağır. 0.2-0.25 sn sonra `request_death` ya da `SaveManager.new_game()` çağır.
4. **S1/S2:** `user://qa/torimon_save.json` dosyasına emekli id'li bir v6 kaydı yaz. `main.tscn`'i yükle. S2 için ek olarak `set_curse(100)` çağır ve possession bitene kadar bekle.
