# v1.24 Kod Denetimi (`w3_code_review`)

- Kapsam: `main` üzerindeki commit edilmemiş v1.24.0 değişiklikleri (`57` değişen dosya + yeni `.gd`/`.tscn`/`.json` dosyaları).
- Yöntem: Statik kod incelemesi + `coderev` izole kopyasında (`~/.cache/trr_qa/copy/coderev`) Godot 4.7.2 headless repro betikleri.
- Paralel ajan notu: `scripts/ui/cinematic_overlay.gd`, `scripts/ui/cinematic_shots.gd`, `scripts/ui/cinematic_shot_view.gd`, `scripts/story/final_sequence.gd` kaynaklı bulgular `"değişebilir"` olarak işaretlenmiştir.

---

## P0

Doğrulanmış P0 (kalıcı softlock, kayıt bozulması veya kesin çökme) bulunmadı.

---

## P1

### P1-1 — Yarım kalan ara sahne başlık ekranında (`TITLE`) ve Günlük/Menü (`JOURNAL`/`PAUSE_MENU`) açıkken otomatik tetikleniyor
- **Dosya:** `scripts/world/cinematic_relic.gd:62-75` (`_resume_scene`), `scripts/keeper/keeper_controller.gd:955-967` (`_vigil_resume`)
- **Tetikleyen adımlar:**
  1. **Senaryo A (`Devam Et` / `apply_initial_room`):** Oyuncu `experiment_intake` (`intake_file` okunmuş, `cs03_subject_14` görülmemiş) veya `mirrors_1927` (`night_1927` okunmuş, `cs04_night_1927` görülmemiş) ya da `awakening_vigil` (`vigil_talk_done` + `awakening_vigil_trace` çözülmüş, `vigil_parted=false`) odasında uygulamayı kapatıp tekrar açar.
     - `main._ready()` başlık ekranı açıkken `RoomManager.apply_initial_room()` ve `keeper.place_for_room()` çağırır.
     - Oda `visible = true` olunca `cinematic_relic.visibility_changed` -> `_resume_scene()`, `keeper_controller` -> `_vigil_resume()` hemen başlar.
     - Her iki fonksiyon da yalnızca `UiGate.is_cutscene()` bekler; `UiGate.current_layer() != UiGate.Layer.NONE` (`TITLE`, `PAUSE_MENU`, `JOURNAL`, `SEAL`) beklemez.
     - `1.0` sn sonra oyuncu hâlâ başlık ekranındayken `CinematicOverlay.play_once()` sahneye eklenir ve `UiGate.push_cutscene(...)` kilidini alır. Oyuncu "Devam Et"e bastığında askıdaki `CinematicOverlay` anında uyanır ve `main._play_intro()` (`EyeOpenIntro` + `"Bir an dalmışım. Nerede kalmıştım?"` diyaloğu) ile üst üste biner.
  2. **Senaryo B (Oyun içi Günlük açıkken):** Oyuncu yarım kalmış ara sahneli odaya girer ve `1.0` sn içinde Günlüğü (`JournalUI`) açar (`Layer.JOURNAL`).
     - `_resume_scene()` Günlüğü beklemediği için `CinematicOverlay` (`layer = 35`) Günlüğün (`layer = 20`) üstüne açılır. Sinematik bitince `after_set` diyaloğu Günlüğün arkasında açılır ve `UiGate.blocks_dialogue_advance() == true` olduğundan Günlük kapatılana kadar ilerletilemez.
- **Repro kanıtı (`coderev` Godot 4.7.2 headless, `CinematicOverlay.debug_force_play = true`):**
  - Senaryo A (`experiment_intake`, `TORIMON_FORCE_TITLE`):
    - Başlıkta `1.3s` sonra: `title_open=true layer=7 cin_playing=true ov=true ov_suspended=true gate_cutscene=true`
    - "Devam Et" (`+5f`): `layer=6 cin_playing=true ov_phase=1 eyes=true dlg_open=false` (`EyeOpenIntro` ile eşzamanlı)
    - "Devam Et" (`+0.6s`): `layer=6 cin_playing=true ov_phase=2 dlg_open=true` (ara sahne oynarken arkada `"Bir an dalmışım"` diyaloğu açık)
  - Senaryo A (`awakening_vigil`, `TORIMON_FORCE_TITLE`):
    - Başlıkta `1.3s` sonra: `title_open=true layer=7 cin_playing=true ov_id=cs01_awakening_rift gate_cutscene=true`
  - Senaryo B (`mirrors_1927` + `journal.open_journal()`):
    - `t=0.2s`: `journal_vis=true layer=2`
    - `t=1.7s`: `journal_vis=true layer=6 cin_playing=true ov_suspended=false ov_phase=2`
    - Sinematik bitişi: `journal_vis=true layer=2 dlg_open=true blocks_dlg_adv=true`
- **Önerilen en küçük düzeltme:**
  - `cinematic_relic.gd::_resume_scene()` ve `keeper_controller.gd::_vigil_resume()` içinde yalnızca `UiGate.is_cutscene()` değil, tüm modallar/diyaloglar kapanana kadar (`UiGate.current_layer() != UiGate.Layer.NONE or DialogueManager.is_open`) bekle; `RESUME_DELAY_SEC` beklemesinden **sonra** da `UiGate.current_layer() != UiGate.Layer.NONE` ise tekrar bekle (veya iptal edip `UiGate.gate_changed` ile `Layer.NONE` olunca yeniden dene).

### P1-2 — `AFTER_GAP_SEC` açık girdi penceresinde oda değişince `after_set` diyaloğu yeni odada patlıyor
- **Dosya:** `scripts/world/cinematic_relic.gd:46-57` (benzer durum: `scripts/story/shilda_garden_trust.gd:78-82`)
- **Tetikleyen adımlar:**
  1. Oyuncu `experiment_intake` (`Admission` -> `cs03_subject_14`) veya `mirrors_1927` (`NightEcho` -> `cs04_night_1927`) ara sahnesini bitirir/geçer.
  2. `CinematicOverlay._finish()` `REVEAL_SEC` (0.45 sn) sonunda `_open_gate()` ile oyuncuya kontrolü geri verir, ardından `AFTER_GAP_SEC` (0.40 sn) bekleyip `finished` yayar.
  3. Oyuncu bu `0.40` sn içinde kapıdan başka odaya geçerse (`RoomManager.enter_room`), eski odanın düğümü sahne ağacında kalmaya devam ettiği için `is_inside_tree()` hâlâ `true` döner; `cinematic_relic._play_scene()` aktif oda kontrolü yapmadığından `after_set` (`file_after` / `echo_after`) yeni odada başlar.
- **Repro kanıtı (`coderev` Godot 4.7.2 headless):**
  - `during AFTER_GAP_SEC: room=experiment_intake blocks=false cin_playing=true lines_so_far=[]`
  - `rm.enter_room(&"experiment_cells", &"default")` ardından `+0.6s`:
  - `after room switch +0.6s: room=experiment_cells lines_seen=["???: Çiçek listede yok...", ..., "Noroi: «Kendi isteğiyle» yazmışlar. Köşede bir not: son hane sekiz."]`
- **Önerilen en küçük düzeltme:**
  - `cinematic_relic.gd:51` koşuluna `and RoomManager.get_active_room_id() == dialogue_room and UiGate.current_layer() == UiGate.Layer.NONE` ekle (`shilda_garden_trust.gd:78` için `and RoomManager.get_active_room_id() == &"decay_garden"`).

### P1-3 — (`değişebilir`) `CinematicOverlay._finish()` içinde `HANDOVER_AT_BLACK` dalında `return` ve `queue_free()` eksik
- **Dosya:** `scripts/ui/cinematic_overlay.gd:1013-1025`
- **Tetikleyen adımlar:**
  1. `cs06_new_horizon` veya `cs06_new_horizon_apart` ara sahnesi tamamlanır veya geçilir.
  2. `if _cutscene_id in HANDOVER_AT_BLACK:` bloğu `_open_gate()` ve `_emit_finished_once()` çağırır, ancak `queue_free()` ve `return` etmeden aşağıdaki normal açılma bloğuna düşer.
  3. `finished` yayıldığı hâlde overlay `REVEAL_SEC + AFTER_GAP_SEC` (`0.85` sn) boyunca sahnede kalır, siyah perdeyi (`_fade_curtain`) `1.0 -> 0.0` söndürür ve `_open_gate()` çağrısını ikinci kez çalıştırır. (`FinalSequence._overlay` `layer = 95` olduğundan final başlık kartını kapatmaz; ancak `TestMode.play_clip` veya hemen ardından açılan başka bir sinematikle üst üste biner.)
- **Repro kanıtı (`coderev` Godot 4.7.2 headless):**
  - `cs06_new_horizon` için `ov._finish(true)` sonrası `+0.2s`: `done=true ov_valid=true in_tree=true qfree=false curtain_a=0.93 tween_run=true`
  - `+0.55s`: `ov_valid=true in_tree=true curtain_a=0.01`
  - `+1.10s`: `ov_valid=false`
- **Önerilen en küçük düzeltme:**
  - `cinematic_overlay.gd:1013-1017` içinde `_open_gate()` ardından `_end_scene()` çağırıp `return` et.

### P1-4 — (`değişebilir`) `CinematicOverlay._is_suspended()` `Layer.JOURNAL` ve `Layer.SEAL` katmanlarını askıya almıyor
- **Dosya:** `scripts/ui/cinematic_overlay.gd:612-620`
- **Tetikleyen adımlar:**
  1. Günlük (`Layer.JOURNAL`, `layer = 20`) veya Mühür kodu (`Layer.SEAL`) açıkken bir ara sahne başlar (ör. P1-1 yoluyla).
  2. `_is_suspended()` yalnızca `Layer.PAUSE_MENU` ve `Layer.TITLE` kontrol eder; `CinematicOverlay` (`layer = 35`) Günlük üstünde çalışır.
- **Repro kanıtı:** P1-1 Senaryo B çıktısı (`journal_vis=true layer=6 cin_playing=true ov_suspended=false ov_phase=2`).
- **Önerilen en küçük düzeltme:**
  - `_is_suspended()` kontrolüne `Layer.JOURNAL` ve `Layer.SEAL`'ı da ekle (veya `_wait_for_turn()` içinde `UiGate.current_layer() != UiGate.Layer.NONE` iken yeni ara sahne başlatma).

---

## P2

### P2-1 — (`olası`) `TestMode.enable()` kopyalama hatasında `_switching = false` erken kaldırılıyor
- **Dosya:** `scripts/autoload/test_mode.gd:214-219`
- **Tetikleyen adımlar:** `enable()` içinde `_begin_switch()` çalışma zamanı durumunu sıfırladıktan sonra `_copy_real_set()` başarısız olursa (ör. depolama dolu / G-Ç hatası), satır `216`'da `_switching = false` yapılıyor ve ardından `await _reload_title()` çağrılıyor (`_reload_title()` zaten sonunda `_switching = false` yapar). Sahne yeniden yüklenene kadar geçen sürede `blocks_write()` devre dışı kalır; o pencerede tetiklenecek bir kayıt çağrısı sıfırlanmış belleği gerçek kayda yazabilir.
- **Repro kanıtı:** `olası` (G-Ç hatası + eşzamanlı kayıt zamanlaması yarış durumu; kod yolundan doğrulandı).
- **Önerilen en küçük düzeltme:** `test_mode.gd:216`'daki erken `_switching = false` satırını kaldır (`_reload_title()` yeni sahne yüklendikten sonra kaldırır).

### P2-2 — `ARROWS` düzeninde ikinci parmak ok dışına sürüklenince basılı ilk parmak varken hareket duruyor
- **Dosya:** `scripts/ui/hud_controller.gd:1346-1356`
- **Tetikleyen adımlar:**
  1. Dokunmatik düzen `ARROWS` seçiliyken parmak `0` ile sol oka basılır (`move_vector.x = -1.0`).
  2. Parmak `0` bırakılmadan parmak `1` ile sağ oka basılır (`_joy_touch_index = 1`, `move_vector.x = 1.0`).
  3. Parmak `1` kaldırılmadan okun dışına sürüklenir; `_handle_drag` `_direction_at(event.position) == 0` döndürüp `_set_arrow_direction(0)` çağırır ve parmak `0` hâlâ sol oka basılı olmasına rağmen hareket durur.
- **Repro kanıtı (`coderev` Godot 4.7.2 headless):**
  - `arrows multi-touch: left=-1.0 both=1.0 drag_out=0.0 release_second=-1.0`
- **Önerilen en küçük düzeltme:** `_handle_drag`'da `ARROWS` için `_direction_at(event.position) == 0` ise `_arrow_touches` içindeki diğer parmakların yönüne düş (en son basılı geçerli ok yönü).

### P2-3 — (`olası`) `encounter_zone._on_enter` içinde `await DialogueManager.dialogue_finished` sonrası geçerlilik/oda kontrolü eksik
- **Dosya:** `scripts/world/encounter_zone.gd:94-98`
- **Tetikleyen adımlar:** Karşılaşma giriş diyaloğu sürerken dış bir akış odayı değiştirirse veya `keeper` düğümü geçersizleşirse, `dialogue_finished(true)` dönüşünde `is_inside_tree()`, `is_instance_valid(keeper)` ve `RoomManager.get_active_room_id() == &"decay_shilda_wall"` kontrolü yapılmadan `keeper.start_encounter(encounter_id)` çağrılır.
- **Repro kanıtı:** `olası` (normal akışta diyalog `Layer.STORY` ile kapıyı kilitler ve `DialogueManager.clear()` `ok=false` döner; yalnız dış oda geçişinde oluşur).
- **Önerilen en küçük düzeltme:** Satır `95` koşuluna `or not is_inside_tree() or not is_instance_valid(keeper) or RoomManager.get_active_room_id() != &"decay_shilda_wall"` ekle.

### P2-4 — (`olası`) `weight_stone._rests_on_plate()` pasif odadaki plakaları filtrelemiyor
- **Dosya:** `scripts/world/weight_stone.gd:169-177`
- **Tetikleyen adımlar:** `_rests_on_plate()` `get_tree().get_nodes_in_group("pressure_plate")` üzerinde dönerken `p.is_visible_in_tree()` kontrolü yapmaz. Oda değişiminin hemen ilk fizik adımında önceki odadaki bir plaka henüz `body_exited` almadan `is_pressed() == true` kalmışsa ve koordinat çakışırsa omuz itişini engelleyebilir.
- **Repro kanıtı:** `olası` (statik inceleme; normalde oda çıkışında `collision_mask = 0` sonrası `body_exited` tetiklenir).
- **Önerilen en küçük düzeltme:** `weight_stone.gd:171` koşuluna `or not p.is_visible_in_tree()` ekle.

### P2-5 — (`değişebilir`, `olası`) `CinematicOverlay._apply_safe_area()` yeniden boyutlandırmaya bağlı değil ve bağıl ofset kullanıyor
- **Dosya:** `scripts/ui/cinematic_overlay.gd:592-608`
- **Tetikleyen adımlar:** `_apply_safe_area()` yalnızca `_ready()` içinde bir kez çağrılır ve `_skip_button.offset_left -= ins.z` gibi bağıl çıkarma yapar. Ekran dönüşü/pencere boyutu değişiminde güvenli alan güncellenmez; ileride `resized` sinyaline bağlanırsa her çağrıda düğme içeri doğru kayar.
- **Repro kanıtı:** `olası` (statik inceleme).
- **Önerilen en küçük düzeltme:** `_skip_button` ofsetlerini sabit taban değerlerden (`-136.0 - ins.z`, `-16.0 - ins.z`, `10.0 + ins.y`, `54.0 + ins.y`) mutlak hesapla ve `get_viewport().size_changed`'a bağla.

### P2-6 — (`değişebilir`) Ara sahne görselleri 1920×1080 `vram_texture: false` (doku başına ~8.3 MB GPU belleği)
- **Dosya:** `assets/cinematics/shots/*.webp.import`, `scripts/ui/cinematic_overlay.gd:633-649`
- **Tetikleyen adımlar:** `25` shot görselinin tamamı `1920×1080` ve `compress/mode=1` (`vram_texture: false`) olarak içe aktarılmış. GPU'da sıkıştırılmamış RGBA8 (~8.29 MB/doku) yer kaplar; `MAX_STACKED_VIEWS = 3` + `blink` + `_preload_shot(index + 1)` ile hızlı dokunmada tek sahnede ~33–45 MB anlık VRAM tepe noktası oluşur (`640×360` mantıksal oyunda 3× çözünürlük).
- **Repro kanıtı:** Dosya boyutları ve `.import` üstverisi (`1920x1080`, `vram_texture: false`) doğrulandı; gerçek düşük-RAM Android cihazda OOM test edilmedi (`olası` bellek baskısı).
- **Önerilen en küçük düzeltme:** Android hedefi için shot dokularını VRAM sıkıştırmalı (`compress/mode=2`, ETC2/ASTC) veya en fazla `1280×720` olarak içe aktar.

---

## Gizli Test Modu Kontrol Özeti (`test_mode.gd`, `test_panel.gd`, `test_overlay.gd`)

- **Normal oyuncunun kaydına ve ayarlarına etkisi:**
  - Aktifken `SaveManager.SAVE_PATH` ayrı `admin/` klasörüne yönlenir; `SaveManager._write_atomic` içindeki `TestMode.blocks_write(path)` koruması gerçek kayıt yoluna yazımı engeller.
  - `final_sequence.gd::mark_final_seen()`, `mobile_input_manager.gd::_show_back_hint()` ve `room_ambient.gd::_maybe_fast_travel_hint()` içindeki `if TestMode.active: return` korumaları ortak `settings.cfg` dosyasına yazımı engeller.
  - `coderev` kopyasında doğrulandı: `enable` → kayıt/commit/final bayrağı/geri ipucu → `disable` sonrasında gerçek kayıt ve `settings.cfg` bayt bayt değişmedi (`real_identical=true`, `settings_identical=true`, `admin_dir_exists=false`).
  - Tek kenar risk: P2-1 (`enable()` kopyalama hatasında `_switching = false` erken kalkıyor).
- **Kapalıyken yan etki:**
  - Düğüm/katman üretmez, `set_physics_process(false)` kalır; tüm kancalar (`blocks_write`, `is_invulnerable`, `curse_frozen`, `speed_factor`, `absorbs_death`, `noclip_step`, `owns_touch`) etkisizdir.
  - `_input()` olayı tüketmez; başlık ekranı dışında erken döner.
- **Arayüz & geri tuşu:** `TestPanel` `page_puzzle` grubu üzerinden Android geri tuşuyla kapanır ve `UiGate` `Layer.PAUSE_MENU -> Layer.NONE` temiz döner (`coderev` repro ile doğrulandı). `TestOverlay.hud_rects()` içinde erişilen tüm HUD alanları `hud_controller.gd`'de mevcuttur.

---

## Doğrulanmayan / Kapsam Dışı

- Fiziksel Android cihazda VRAM/GPU performansı, gerçek çoklu dokunuş sürücüsü ve ekran dönüşü test edilmedi (yalnızca Linux headless Godot 4.7.2 ile doğrulandı).
- `scripts/dev/*` audit betikleri üretim kodu olmadığından hata kapsamına alınmadı.
- Mevcut tüm `.json` diyalog dosyalarının sözdizimi ve `after_set` (`file_after`, `echo_after`) ile `assets/cinematics/shots/` / `fx/` dosya varlıkları doğrulandı; eksik anahtar/dosya bulunmadı.
