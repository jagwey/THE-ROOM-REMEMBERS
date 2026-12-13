# FA-5 — Runtime Denetimi (THE ROOM REMEMBERS v1.20.9)

Tarih: 2026-12-13 · Ajan: FA-5 (runtime) · Kapsam: headless audit betikleri, sahne yükleme taraması, eski P0/P1 bulgu doğrulaması, otomatik akış.
Çalışma ortamı: geçici kopyalar (`scratchpad/trr*`, `.git`/apk hariç). Ana klasörde oyun kodu/sahne/veri **değiştirilmedi**, ana `.godot/` önbelleğine dokunulmadı.

## Özet

- **Godot sürümü:** yerelde `4.7.1.stable.fedora`, proje 4.7.2 bekliyor. Sonuçlar 4.7.1 ile alındı (ortam farkı; F32 kontrolü `android/.build_version == 4.7.2.stable` dosyadan okunduğu için etkilenmedi).
- **76 koşu** (75 `scripts/dev/*.gd` + faz67 smoke): **74 rc=0**, 2 rc≠0:
  - `e2e_runner`: ilk koşuda F32 FAIL — kopyalarken `android/build` dışlanmıştı (ortam hatası). `android/build` eklenip yeniden koşuldu → **55/55 PASS, rc=0**.
  - `stress_m1_core` (Run-Audit'te **yok**): 2 FAIL — v1.19.5'te bilerek kapatılan "curse stagger" davranışını test eden bayat test (FA5-002).
- Loglardaki toplam PASS satırı ≈ **6259**. faz67 smoke: `FAZ67_SMOKE ok variant=true curse_possession=true curse50=true world=true bad=true good=true rooms=true indicator=true`.
- **Sahne taraması:** 60 `.tscn` (preview hariç) load+instantiate → **59 OK / 0 fail / 0 orphan / 0 hata**. Ağaç içinde `_ready` + 10 kare (main/dev hariç) → **58 OK / 0 hata / orphan=0**.
- **Gerçek runtime hata:** yalnız bir tane — `gate_blocker.gd` `_spawn_open_ghost` ebeveynin `_ready`'si sırasında `add_child` yapıyor → `Parent node is busy setting up children` (phase3'te 8×; gerçek main açılışında 2× + 2 orphan node, kapı zaten açıkken). Bkz. FA5-001.
- **Tam akış:** e2e T4-08 "Main path 01->40 reaches core via unlocked doors: unreached=[]" PASS; T4-08b S odası 7 nook'la kilitli, 8'le açık PASS; `final_sequence` 36, `soul_e2e` 150, `start_flow` 44, `puzzle_traversal` 17 PASS. Otomatik akış **hiçbir yerde takılmadı**. `traversal_bot_audit` 203 oda×spawn kombinasyonunda `failures=0`; 13 kombinasyonda "ulaşılamayan hedef" notu var (FA5-007, büyük olasılıkla bulmaca/engel kapılı).
- **Yeni bulgu:** 0 P0, 0 P1, 7 P2. Eski P0'lar (AN2-001, AN3-003) kodda düzeltilmiş.

## Audit betiği sonuç tablosu

Komut (her betik ayrı `config/name` → ayrı `app_userdata`):
`TORIMON_TEST=1 godot --headless --path <kopya> --script res://scripts/dev/<X>.gd` (start_flow: `+TORIMON_FORCE_TITLE=1`; faz67: `TORIMON_SMOKE=1`).
`err/warn` = log'daki `ERROR:`/`WARNING:` satırları (kasıtlı hata enjeksiyonları dahil — aşağıda ayrıştırıldı). `t` = saniye. "PASS" sütunu betiğin PASS/OK satır sayısıdır; 0 görünenler kendi özet formatını basar (ör. `failures=0`).

| audit | Run-Audit'te? | rc | sonuç | pass | fail | err | warn | t |
|---|---|---|---|---|---|---|---|---|
| `ability_gate_order_audit` | **hayır** | 0 | PASS | 0 | 0 | 0 | 0 | 0 |
| `ascent_audit` | evet | 0 | PASS | 25 | 0 | 0 | 0 | 4 |
| `backtrack_nooks_audit` | evet | 0 | PASS | 62 | 0 | 0 | 0 | 69 |
| `clue_solvability_audit` | evet | 0 | PASS | 91 | 0 | 0 | 0 | 2 |
| `controls_audit` | evet | 0 | PASS | 32 | 0 | 0 | 0 | 10 |
| `curse_death_concurrency_stress_audit` | **hayır** | 0 | PASS | 53 | 0 | 0 | 0 | 11 |
| `curse_reload_audit` | evet | 0 | PASS | 92 | 0 | 0 | 0 | 14 |
| `death_loop_audit` | evet | 0 | PASS | 113 | 0 | 0 | 0 | 16 |
| `deep_rooms_audit` | evet | 0 | PASS | 141 | 0 | 0 | 0 | 32 |
| `dialogue_data_audit` | evet | 0 | PASS | 345 | 0 | 2 | 0 | 0 |
| `dialogue_lint_audit` | evet | 0 | PASS | 8 | 0 | 0 | 0 | 1 |
| `door_audit` | evet | 0 | PASS | 39 | 0 | 0 | 0 | 21 |
| `door_controls_audit` | evet | 0 | PASS | 106 | 0 | 0 | 0 | 16 |
| `e2e_runner` | evet | 1→0 | PASS* | 55 | 0 | 0 | 1 | 9 |
| `echo_trials_audit` | evet | 0 | PASS | 265 | 0 | 0 | 0 | 12 |
| `export_default_audit` | **hayır** | 0 | PASS | 0 | 0 | 0 | 0 | 1 |
| `eye_intro_audit` | evet | 0 | PASS | 11 | 0 | 0 | 0 | 5 |
| `fast_travel_audit` | evet | 0 | PASS | 33 | 0 | 0 | 0 | 6 |
| `faz67_smoke` | evet | 0 | PASS | 0 | 0 | 0 | 1 | 11 |
| `feedback_audit` | evet | 0 | PASS | 59 | 0 | 0 | 0 | 1 |
| `final_sequence_audit` | evet | 0 | PASS | 36 | 0 | 0 | 0 | 6 |
| `fix1_p0_audit` | evet | 0 | PASS | 35 | 0 | 0 | 0 | 9 |
| `interact_audit` | evet | 0 | PASS | 23 | 0 | 0 | 0 | 4 |
| `journal_layout_audit` | evet | 0 | PASS | 6 | 0 | 0 | 0 | 2 |
| `jump_audit` | evet | 0 | PASS | 14 | 0 | 0 | 0 | 14 |
| `keeper_naming_audit` | evet | 0 | PASS | 20 | 0 | 0 | 0 | 11 |
| `lore_canon_audit` | evet | 0 | PASS | 49 | 0 | 0 | 0 | 0 |
| `m1_challenger1_audit` | evet | 0 | PASS | 92 | 0 | 0 | 0 | 11 |
| `m1_challenger2_audit` | evet | 0 | PASS | 24 | 0 | 0 | 0 | 13 |
| `m1_forensic_auditor_suite` | evet | 0 | PASS | 37 | 0 | 0 | 0 | 10 |
| `m1_rebirth_audit` | evet | 0 | PASS | 29 | 0 | 0 | 0 | 9 |
| `m1_stress_audit` | evet | 0 | PASS | 63 | 0 | 0 | 0 | 12 |
| `m1_stress_challenger2` | evet | 0 | PASS | 100 | 0 | 0 | 0 | 14 |
| `m2_adversarial_forensic_suite` | evet | 0 | PASS | 42 | 0 | 0 | 0 | 7 |
| `m2_challenger1_stress` | evet | 0 | PASS | 247 | 0 | 0 | 0 | 6 |
| `m2_seal_audit` | evet | 0 | PASS | 101 | 0 | 0 | 1 | 4 |
| `m3_transition_audit` | evet | 0 | PASS | 80 | 0 | 0 | 0 | 2 |
| `memory_fragments_audit` | evet | 0 | PASS | 77 | 0 | 0 | 0 | 5 |
| `memory_seal_audit` | evet | 0 | PASS | 100 | 0 | 0 | 0 | 5 |
| `mobile_layout_audit` | evet | 0 | PASS | 32 | 0 | 0 | 0 | 9 |
| `move_time_audit` | evet | 0 | PASS | 28 | 0 | 0 | 0 | 12 |
| `phase2_rooms_audit` | evet | 0 | PASS | 416 | 0 | 0 | 2 | 80 |
| `phase3_rooms_audit` | evet | 0 | PASS | 391 | 0 | 12 | 2 | 52 |
| `phase4_rooms_audit` | evet | 0 | PASS | 482 | 0 | 0 | 0 | 36 |
| `plate_rule_audit` | evet | 0 | PASS | 20 | 0 | 0 | 0 | 13 |
| `playtime_measure` | **hayır** | 0 | PASS | 0 | 0 | 0 | 0 | 1 |
| `push_audit` | evet | 0 | PASS | 17 | 0 | 0 | 0 | 8 |
| `puzzle_traversal_audit` | evet | 0 | PASS | 17 | 0 | 0 | 0 | 16 |
| `release_audit` | evet | 0 | PASS | 162 | 0 | 0 | 0 | 16 |
| `resume_m3_audit` | evet | 0 | PASS | 4 | 0 | 0 | 0 | 2 |
| `room_graph_audit` | evet | 0 | PASS | 74 | 0 | 0 | 0 | 6 |
| `room_header_fit_audit` | evet | 0 | PASS | 48 | 0 | 0 | 0 | 1 |
| `room_identity_audit` | evet | 0 | PASS | 21 | 0 | 0 | 0 | 2 |
| `room_polish_audit` | evet | 0 | PASS | 24 | 0 | 0 | 0 | 13 |
| `save_quit_audit` | evet | 0 | PASS | 44 | 0 | 0 | 1 | 5 |
| `save_robust_audit` | evet | 0 | PASS | 7 | 0 | 3 | 1 | 0 |
| `save_robustness_audit` | evet | 0 | PASS | 38 | 0 | 10 | 8 | 1 |
| `save_split_audit` | evet | 0 | PASS | 32 | 0 | 13 | 4 | 0 |
| `settings_audit` | evet | 0 | PASS | 52 | 0 | 0 | 0 | 2 |
| `softlock_phase0_audit` | evet | 0 | PASS | 13 | 0 | 0 | 0 | 3 |
| `softlock_reset_audit` | evet | 0 | PASS | 68 | 0 | 0 | 0 | 34 |
| `soul_combat_audit` | evet | 0 | PASS | 88 | 0 | 0 | 0 | 7 |
| `soul_e2e_audit` | evet | 0 | PASS | 150 | 0 | 0 | 0 | 163 |
| `start_flow_audit` | evet | 0 | PASS | 44 | 0 | 0 | 0 | 25 |
| `story_fill_audit` | evet | 0 | PASS | 5 | 0 | 0 | 0 | 0 |
| `story_flags_audit` | evet | 0 | PASS | 36 | 0 | 1 | 1 | 1 |
| `stress_door_layering` | **hayır** | 0 | PASS | 1018 | 0 | 0 | 0 | 2 |
| `stress_m1_core` | **hayır** | 1 | **FAIL** | 33 | 2 | 0 | 0 | 4 |
| `stress_save_system` | **hayır** | 0 | PASS | 24 | 0 | 5 | 2 | 1 |
| `stress_weight_stone` | **hayır** | 0 | PASS | 24 | 0 | 0 | 0 | 7 |
| `tap_interact_audit` | **hayır** | 0 | PASS | 34 | 0 | 0 | 0 | 8 |
| `touch_controls_layout_audit` | **hayır** | 0 | PASS | 0 | 0 | 0 | 0 | 9 |
| `traversal_bot_audit` | **hayır** | 0 | PASS | 0 | 0 | 0 | 0 | 140 |
| `ui_header_portrait_audit` | evet | 0 | PASS | 55 | 0 | 0 | 0 | 2 |
| `update_check_audit` | evet | 0 | PASS | 8 | 0 | 0 | 0 | 0 |
| `weak_rooms_audit` | evet | 0 | PASS | 46 | 0 | 0 | 0 | 2 |

\* `e2e_runner`: ilk koşu rc=1 (F32, kopyada `android/build` yok — ortam hatası), yeniden koşu `trr4` (android/build eklenmiş) **55/55 PASS rc=0**.

Özet-format betikleri: `touch_controls_layout_audit` → `TC DONE failures=0 checks=1960`; `ability_gate_order_audit` → `rooms=47 failures=0`; `export_default_audit` → `failures=0`; `traversal_bot_audit` → `TRAV done failures=0` (203 kombinasyon); `playtime_measure` → `total_all_min=189.7` (hedef 165–195 içinde).

## Runtime hata/uyarı listesi

### Gerçek hatalar

| dosya:satır | mesaj | tekrar | not |
|---|---|---|---|
| `scripts/world/gate_blocker.gd:210` (`par.add_child(ghost)`) ← `_apply`:195 ← `_ready`:50 | `ERROR: Parent node is busy setting up children, add_child() failed. Consider using add_child.call_deferred(child) instead.` | phase3_rooms 4×; main boot repro 1× | FA5-001 |
| `scripts/world/gate_blocker.gd:229` (`par.add_child(puff)`) | aynı | phase3_rooms 4×; main boot repro 1× | FA5-001 |
| phase3_rooms çıkışı | `8 RIDs of type "CanvasItem" were leaked`, `14 ObjectDB instances leaked`, dummy mesh/texture RID sızıntısı | 1× (çıkışta) | Eklenemeyen ghost/puff node'ları sahipsiz kalıyor; FA5-001 ile ilişkili |

Repro (`trr4/fa5_gate_resume.gd`, geçici): `PuzzleManager.solved` içine `awakening_weight` + `awakening_corpse_plate` yazılıp `change_scene_to_file("res://scenes/main/main.tscn")` → **2 ERROR (210, 229), `orphans_delta=2`**. Yani Awakening kapısı açık bir kayıtla her açılış/yeniden yüklemede 2 hata + 2 sızan node; açılma "hayalet/toz" efekti de kayboluyor.

### Kasıtlı hata enjeksiyonu / test artefaktı (bug değil)

| kaynak | mesaj | tekrar |
|---|---|---|
| save_robustness / save_split / stress_save_system / save_robust | JSON parse error (bozuk kayıt testi) | 7 / 11+2 / 5 / 3 |
| `save_manager.gd:146` `force_fail_for_test` | `Kayıt yazılamadı: test` | save_quit, m2_seal, save_robustness |
| `curse_manager.gd:166` | `Kayıt bozuk — önceki yedek yüklendi`, `Committed kayıt okunamadı` (WARNING) | birçok betik + faz67 smoke + e2e |
| dialogue_data_audit | 2× push_error (`yok_boyle_set`, `yok_boyle_oda.json` negatif test) | 2 |
| story_flags_audit | `Bilinmeyen hikâye bayrağı: made_up_flag` | 1 |
| story_flags / save_robustness | `Parameter "current_scene" is null` (scene_tree.cpp:1749, headless `reload_current_scene`) | 1 / 2 |
| phase2_audit | `water_level 'p2s': level_y has 2 entries (need 4)`, `trace_shade 's_empty': waypoints empty` (test fixture) | 1 / 1 |
| ilk import (temiz kopya) | font import hataları — ikinci import'ta temiz | ortam |

## Eski bulgu doğrulama tablosu

Kaynaklar: `docs/qa/slop-audit/an2_logic.md`, `an2_verify.md`, `an3_ui.md`, `an3_verify.md`, `docs/qa/release-readiness/06_BUG_REGISTER.md` (P0/P1 odaklı).

| ID | önceki önem | durum | kanıt |
|---|---|---|---|
| AN2-001 | P0 | **DÜZELDİ** | `blood_thorn.gd:167-178` `_occupied()` kontrolü; death_loop/curse audit'leri PASS |
| V2-001 | P1 | **DÜZELDİ** | `echo_switch.gd:36` `cs.position = Vector2(0,-14)` |
| AN2-004 | P1 | **DÜZELDİ** | `decay_cistern.tscn` DrainThorn'da `solve_on_death` yok |
| AN2-006 | P1 | **DÜZELDİ** | `player_controller.gd:660-680` `_on_dash` `invert_x` uyguluyor; AN2-006 regresyon kontrolleri PASS |
| AN2-015 | P1 | **DÜZELDİ** | `soul_seal.gd:119` `MobileInputManager.control_name(&"skill")`; scripts/data/scenes'te "Yıldız"/sabit Q-C yok; PLAY_TR.md:20 güncel |
| AN2-002 / AN2-003 | P1→P2'ye düşürülmüş | doğrulanmadı | verify'da P2'ye indirilmiş; runtime'da belirti yok |
| AN2-025 | P2 | **AÇIK** | Run-Audit.ps1'de 11 betik yok (FA5-004) |
| AN2-026 | P2 | **AÇIK** | `e2e_runner.gd:3` ve `:79` hâlâ "v1.3.0" başlığı |
| AN3-003 | P0 | **DÜZELDİ (kod)** | `interact_glow.gd:190` echo_altar/echo_trial etiket atlıyor; `echo_trial.gd:119-130`, `echo_altar.gd:122` `UiTheme.compensate_dark_room.call_deferred(_label)`; `echo_altar.gd:361` genişlik. Ekran görüntüsüyle teyit edilmedi |
| AN3-001 | P1 | **DÜZELDİ** | `hud_controller.gd:506/553` `GothicModalPanel.style_button` |
| AN3-002 | P1 | **DÜZELDİ** | `title_screen.gd:285-322` ayarlar önce, how_to_play sonda; `session_menu.gd:104/196` dokunmatik yardım control name'den |
| AN3-004 | P1 | **KISMEN** | `room_transition.gd:72-92` DoorLabel yalnız `LIGHT_MODE_UNSHADED`; `compensate_dark_room` çağrısı yok — `ui_theme.gd:103-104` yorumu UNSHADED'ın CanvasModulate'tan kaçmadığını kendisi söylüyor (FA5-003) |
| AN3-006 | P1 | **DÜZELDİ** | `hud_controller.gd:1425-1426` `_chooser` offset ±150 |
| AN3-008 | P1 | **DÜZELDİ** | `portrait_medallion.gd:70` `shilda_unknown` dalı |
| AN3-010 | P1 | **DÜZELDİ** | `curse_vfx.gd:77` PRESET_TOP_RIGHT, `:88` whisper `offset_top 44` |
| AN3-011 | P1 | **DÜZELDİ** | curse_cloud eşmerkezli düşük alfa daireler; curse_barrier CRIMSON genişlik 3 |
| AN3-012 | P1 | **DÜZELDİ** | 4 odada (awakening_s_room, library_archive_vault, experiment_twin_lab, core_last_record) `Decor` node'u var |
| AN3-013 | P1 | **DÜZELDİ** | `hud_controller.gd` `OCCLUDED_ALPHA = 0.45` |
| AN3-017 | P1 | **DÜZELDİ** | `blood_thorn.gd:85/88` `draw_colored_polygon` DARK_RED/CRIMSON |
| V3-002 | P2 | **KISMEN** | MirrorLever artık crystal.png kullanmıyor; ama `echo_altar.gd:108` `Color(0.8,0.7,1.0)` palet dışı (Palette.PALE_LILAC `#AB98A9`) (FA5-006) |
| BUG-001 | P0 | **DÜZELDİ** | register + ilgili audit'ler PASS |
| BUG-002 | P0/P1 | **KISMEN** | azaltılmış; runtime'da reprodüksiyon yok |
| BUG-003/004/005 | P1 | **DÜZELDİ** | metin düzeltmeleri yerinde |
| BUG-006 | P1 | **AÇIK (kullanıcı işi)** | `export_presets.cfg` `gradle_build/export_format=0` (APK, AAB değil) — yalnız Play Store için gerekli |
| BUG-007 | P1 | **AÇIK (kullanıcı işi)** | release keystore alanları cfg'de yok (bkz. imza anahtarı notu; sır dosyaya yazılmadı) |
| BUG-008 | P1 | **DÜZELDİ** | `UpdateChecker.is_disabled_build` kodlandı; update_check_audit PASS |
| BUG P2/P3 (033-036, 038-042, 044, 047, 050-052) | P2/P3 | register'da açık bırakılmış | bu denetimde runtime belirtisi görülmedi |

## Yeni bulgular

### FA5-001 [P2] gate_blocker açık kapıyı `_ready` sırasında hayalet efektle kuruyor → ERROR + sızan node
- **Konum:** `scripts/world/gate_blocker.gd:50` (`_ready` → `_apply(_is_open())`), `_apply` ~184-198, `_spawn_open_ghost` ~200-235 (`par.add_child(ghost)` :210, `par.add_child(puff)` :229).
- **Sorun:** Kayıtta kapı zaten açıksa, oda sahnesi kurulurken `_apply(true)` çağrılıyor ve "açılma" efekti üretmeye çalışıyor. Ebeveyn hâlâ çocuklarını kurduğu için `add_child` başarısız; ghost/puff node'ları ağaca girmeden sahipsiz kalıyor.
- **Kanıt:** phase3_rooms log'u `ERROR: Parent node is busy setting up children, add_child() failed` 8× + çıkışta `8 RIDs CanvasItem leaked`, `14 ObjectDB instances leaked`. Gerçek açılış repro'su (`awakening_weight` + `awakening_corpse_plate` çözülü → `main.tscn`): 2 ERROR (210, 229), `orphans_delta=2`.
- **Etki:** Oyuncu tarafında görünür kırılma yok (kapı açık görünüyor), ama her yüklemede log kirliliği + küçük bellek sızıntısı; Android logcat'te hata.
- **Önerilen düzeltme:** İlk `_apply`'da animasyonu kapat: `_apply(open: bool, animate := true)` ve `_ready`'de `_apply(_is_open(), false)`; ya da `_spawn_open_ghost` içinde `par.add_child.call_deferred(ghost)` / `puff`. Ayrıca `is_node_ready()` kontrolü yeterli.

### FA5-002 [P2] `stress_m1_core` bayat test + `player_controller` ölü kod
- **Konum:** `scripts/dev/stress_m1_core.gd` [04]/[05]; `scripts/player/player_controller.gd:133-145`.
- **Sorun:** `_on_curse_stagger()` v1.19.5'ten beri hemen `return` ediyor ("lanet artık yürüyüşü bozmaz"); arkasındaki kod ölü. Test hâlâ stagger'ın dash'ı kesip `collision_mask=17`'ye döndürmesini bekliyor.
- **Kanıt:** `FAIL [04] Curse stagger interruption restores collision_mask to 17 :: actual: 1`, `FAIL [05] State reset from dash after curse stagger`; rc=1. Betik Run-Audit'te olmadığı için kimse görmüyor.
- **Önerilen düzeltme:** [04]/[05]'i "stagger no-op, dash bitince mask 17" şeklinde güncelle ya da kaldır; `_on_curse_stagger` içindeki ölü kodu sil (veya bayrakla aç/kapa yap).

### FA5-003 [P2] Kapı etiketi karanlık odada telafi edilmiyor (AN3-004 kısmen)
- **Konum:** `scripts/world/room_transition.gd:72-92` (DoorLabel).
- **Sorun:** Etikete yalnız `CanvasItemMaterial.LIGHT_MODE_UNSHADED` veriliyor; `ui_theme.gd:103-104` yorumu bunun CanvasModulate'tan kaçmadığını belirtiyor. Diğer etiketler (echo_altar/echo_trial) `compensate_dark_room` kullanıyor, kapı etiketi kullanmıyor.
- **Kanıt:** kod okuması; grep `compensate_dark_room` room_transition.gd'de 0 eşleşme.
- **Önerilen düzeltme:** label oluşturulduktan sonra `UiTheme.compensate_dark_room.call_deferred(_label)`. Karanlık bir odada (ör. decay_catacombs) ekran görüntüsüyle teyit et.

### FA5-004 [P2] Run-Audit.ps1 11 betiği koşmuyor (AN2-025)
- **Konum:** `docs/gelistirme/Run-Audit.ps1`.
- **Sorun:** Run-Audit'te olmayanlar: `ability_gate_order_audit`, `curse_death_concurrency_stress_audit`, `export_default_audit`, `playtime_measure`, `stress_door_layering`, `stress_m1_core`, `stress_save_system`, `stress_weight_stone`, `tap_interact_audit`, `touch_controls_layout_audit`, `traversal_bot_audit`. FA5-002 gibi kırıklar bu yüzden fark edilmiyor.
- **Kanıt:** Run-Audit listesi ile `scripts/dev/*.gd` farkı; `stress_m1_core` rc=1 yalnız bu denetimde görüldü.
- **Önerilen düzeltme:** Hızlı olanları (export_default, ability_gate_order, tap_interact, touch_controls_layout, stress_*) Run-Audit'e ekle; yavaşları (`playtime_measure`, `traversal_bot_audit`) `-Full` bayrağına koy. Bash eşdeğeri de eklenebilir (Linux'ta PowerShell yok).

### FA5-005 [P2] e2e F32 `android/build`'e bağımlı, başlık bayat (AN2-026)
- **Konum:** `scripts/dev/e2e_runner.gd:392-407` (F32), `:3` ve `:79` ("v1.3.0").
- **Sorun:** `android/build` olmayan bir checkout'ta (CI, temiz klon, `build` dışlanan kopya) F32 yanlış FAIL veriyor ve tüm e2e rc=1 dönüyor; neden mesajı yanıltıcı. Başlık sürümü 1.3.0'da kalmış.
- **Kanıt:** ilk koşu F32 FAIL → `android/build` eklenince 55/55 PASS.
- **Önerilen düzeltme:** `android/build` yoksa F32'yi `SKIP (android build template yok)` yap; başlığı `ProjectSettings.get_setting("application/config/version")`'dan oku.

### FA5-006 [P2] echo_altar palet dışı tint (V3-002 kısmen)
- **Konum:** `scripts/world/echo_altar.gd:108` `spr.modulate = Color(0.8, 0.7, 1.0, 1.0)`.
- **Sorun:** Proje paleti (`Palette.PALE_LILAC = #AB98A9`, `palette.gd:7`) dışında doygun mor bir ton.
- **Kanıt:** kod okuması.
- **Önerilen düzeltme:** `Palette.PALE_LILAC` (veya palet tabanlı lerp) kullan.

### FA5-007 [P2] traversal_bot bazı spawn'lardan hedeflere ulaşamıyor (elle kontrol gerekli)
- **Konum:** `scripts/dev/traversal_bot_audit.gd` (unreach'i yalnız not olarak yazıyor, `failures`'a saymıyor).
- **Sorun:** 203 kombinasyonda SPAWN_BAD/VOID/NOFLOOR yok, ama 13 kombinasyonda ulaşılamayan hedef var (dash/`shadow` ile yeniden koşuda aynı):
  - `awakening_balcony` — `keeper_observe` ve `from_awakening_crypt` spawn'ları (x≈760/872): Telescope, Photo, BalconyTelescope, StepThornNear, NookFrag, NookRecord, Door… (7 hedef). `default`/`from_awakening`: StepThornFar, BalconyRail, Door_awakening_crypt (kilitli).
  - `decay_catacombs` — 3 spawn'da: CatacombSeal (1130,268), BoneRecord (1360), NookRecord (1050); arada pitfall (x≈190).
  - `decay_cistern` — Page2 (810,196), Page3 (510,116) (muhtemelen su bulmacası gerekli).
  - `library_upper_stacks` — Door_library_forbidden_wing (kilitli, beklenen).
  - `mirrors_labyrinth` — `from_mirrors_shrine` spawn'ı: Hint, RegretEcho, BridgeThorn, Door_mirrors_unbroken, Side_mirrors_inverse_hall.
- **Kanıt:** `TRAV ... unreach=[...]` satırları; e2e T4-08 tüm odalara ulaştığı için büyük ihtimalle bulmaca/engel kapılı, gerçek softlock değil.
- **Önerilen düzeltme:** En riskli ikisini elle/ekran görüntüsüyle kontrol et: `awakening_balcony` (crypt'ten dönüşte balkon sol tarafına geçiş var mı?) ve `mirrors_labyrinth` `from_mirrors_shrine` (shrine'dan dönen oyuncu labirentte mahsur kalıyor mu?). Bot'a "beklenen kapılı hedef" beyaz listesi ekleyip beklenmeyen unreach'i FAIL yap.

## Ek notlar
- Geçici debug betikleri (`fa5_scene_scan.gd`, `fa5_scene_ready.gd`, `fa5_gate_resume.gd`) yalnız scratch kopyada; repoya eklenmedi.
- Bu denetimde yazılan tek repo dosyası bu rapordur.
