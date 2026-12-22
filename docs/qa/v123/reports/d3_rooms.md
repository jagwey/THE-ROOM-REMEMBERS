# v1.23 Oda Görselleri Entegrasyon & QA Raporu — D3b (`room27`, `room02`, `room03`)

- **Rol:** Uygulama Alt Ajanı (D3b)
- **Referans Tasarım Raporu:** `docs/qa/v123/reports/d2_rooms.md`
- **İzole Test Ortamı:** `/tmp/trr_d3b_rooms/proj` + `XDG_DATA_HOME=/tmp/trr_d3b_rooms/xdg` (ana repoda `godot --import` çalıştırılmadı)
- **Ekran Görüntüsü Klasörü:** `docs/qa/v123/reports/d3_rooms_shots/` (`8` adet 1280×720 canlı oyun içi görüntü)
- **Denetim Betiği:** `scripts/dev/v123_rooms_audit.gd`

---

## 1. Entegre Edilen 14 Onaylı Varlık

`docs/specs/refs/staging/v123/{room27,room02,room03}/` altındaki tüm 14 onaylı PNG ana `assets/` dizinine kopyalandı ve piksel/boyut/alfa/neon sözleşmesi doğrulandı (`semi_alpha = 0`, `neon = 0.00%`):

| # | Oda | Kaynak (`docs/specs/refs/staging/v123/`) | Hedef (`assets/`) | Boyut |
|---:|---|---|---|---:|
| 1 | 27/28 | `room27/core_far_alt.png` | `assets/backgrounds/core/far_alt.png` | `640×360` |
| 2 | 02 | `room02/balcony_arch.png` | `assets/backgrounds/awakening/balcony_arch.png` | `960×360` |
| 3 | 02 | `room02/balcony_gap_ruin.png` | `assets/props/balcony_gap_ruin.png` | `240×72` |
| 4 | 02 | `room02/corpse_bridge.png` | `assets/props/corpse_bridge.png` | `96×44` |
| 5 | 03 | `room03/ring_pedestal_1.png` | `assets/props/ring_pedestal_1.png` | `40×56` |
| 6 | 03 | `room03/ring_pedestal_3.png` | `assets/props/ring_pedestal_3.png` | `40×56` |
| 7 | 03 | `room03/ring_pedestal_4.png` | `assets/props/ring_pedestal_4.png` | `40×56` |
| 8 | 03 | `room03/ring_pedestal_1_lit.png` | `assets/props/ring_pedestal_1_lit.png` | `40×56` |
| 9 | 03 | `room03/ring_pedestal_3_lit.png` | `assets/props/ring_pedestal_3_lit.png` | `40×56` |
| 10 | 03 | `room03/ring_pedestal_4_lit.png` | `assets/props/ring_pedestal_4_lit.png` | `40×56` |
| 11 | 03 | `room03/rift_echo_stele.png` | `assets/props/rift_echo_stele.png` | `192×56` |
| 12 | 03 | `room03/memory_rift_ring.png` | `assets/props/memory_rift_ring.png` | `116×116` |
| 13 | 03 | `room03/passage_mass.png` | `assets/props/passage_mass.png` | `180×42` |
| 14 | 03 | `room03/passage_steps.png` | `assets/props/passage_steps.png` | `160×66` |

---

## 2. Sahne ve Betik Bağlantıları

### ODA 27/28 (`core_seal_chamber`, `core_memory_vault`)
- `assets/backgrounds/core/far_alt.png` güncellendi; `scripts/world/room_atmosphere.gd` doğrudan yeni arka planı her iki odada da yükler. Ek kod değişikliği gerekmedi.

### ODA 02 (`awakening_balcony`)
- `scenes/rooms/awakening_balcony.tscn`: `Spawns` düğümünün hemen önüne `RoomArchitecture` (`Sprite2D`, `z_index = -6`, `texture_filter = 0`, `centered = false`, `balcony_arch.png`) ve `BalconyGapRuin` (`Sprite2D`, `z_index = 1`, `texture_filter = 0`, `position = Vector2(690, 316)`, `balcony_gap_ruin.png`) eklendi. `RoomArchitecture` varlığıyla `Parallax*` katmanları ve düz siyah `abyss` çokgeni otomatik gizlenir.
- `scripts/world/blood_thorn.gd`: `_draw_plank()` prosedürel kemik çizimi kaldırıldı; `_build_plank()` içine `BridgeSprite` (`Sprite2D`, `corpse_bridge.png`, `TEXTURE_FILTER_NEAREST`, `position = Vector2(0, 14)`) bağlandı. Mevcut tüm N1 `DEATH_WARNING`, `blood_thorn_seen` ve `Strike` / `_draw_strike()` düzenlemeleri eksiksiz korundu.
- `scripts/world/corpse.gd`: Köprü kalası taşıyan (`hold_corpse == true` ve `bridge_plank_width > 0.0`, veya yedek olarak `anchor_plate == &"corpse_bridge"`) sabitlenmiş cesetlerde `body_echo.png` sprite'ı (`sprite.visible = false`) gizlendi; `_on_collapse_phase_changed()` içinde çöküş sonrası yanlışlıkla tekrar açılması engellendi. Kalas olmayan `hold_corpse` odalarında (`experiment_quarantine`, `core_threshold`) `body_echo.png` görünür kalmaya devam eder.

### ODA 03 (`awakening_passage`)
- `scenes/rooms/awakening_passage.tscn`:
  - `Ring4`, `Ring1`, `Ring3` kaideleri `res://assets/props/ring_pedestal_{4,1,3}.png`, `sprite_scale = 1.0`, `pips = 0` değerlerine bağlandı.
  - `WalkableTerrain` altındaki 4 düz çokgen (`LessonFill`, `LessonFillSteps`, `LessonLip`, `LessonLipSteps`) kaldırılıp `PassageMass` (`position = Vector2(910, 246)`, `centered = false`, `passage_mass.png`) ve `PassageSteps` (`position = Vector2(1220, 222)`, `centered = false`, `passage_steps.png`) eklendi.
- `scripts/world/sequence_step.gd`: `texture_path` içinde `"ring_pedestal_"` geçen kaidelerde `_sprite.position = Vector2(0, -28)` (taban `y=288`), `_apply_distinct_tint()` atlanarak `tint = Color.WHITE`, `set_lit(on)` çağrısında `_lit.png` / `.png` doku geçişi (`modulate = Color.WHITE`) eklendi.
- `scripts/world/echo_interactable.gd`: `echo_id == &"awakening_rift_echo"` için kör edici `modulate` tween'i kaldırıldı; `rift_echo_stele.png` 4 karelik `AnimatedSprite2D` (`SteleSprite`, `48×56`, `6 fps`, `position = Vector2(0, -12)`) ve `set_meta(&"suppress_halo", true)` eklendi.
- `scripts/world/interact_glow.gd`: Üst düğüm `suppress_halo` meta'sı taşıyorsa veya `texture_path` `"ring_pedestal_"` içeriyorsa `texture = null` bırakılarak bulanık `halo.png` bastırıldı; `interact_glow` grubu, `InteractNameLabel` ve dokunmatik isabet alanı (`hud._world_tap_target`) tam korundu.
- `scripts/world/memory_hazard.gd`: `ring_radius > 0.0` için `memory_rift_ring.png` (`TEXTURE_FILTER_NEAREST`, `position = Vector2.ZERO`, `modulate = Color.WHITE`, `rotation = _spin`) yüklendi; `_draw()` bu durumda atlanır, `set_ring_phase()` sprite rotasyonunu da günceller ve `z_index = 1` (`WalkableTerrain.z_index = 2`'nin hemen altı) ile dönen halkanın alt yayı zemin taşının üstüne taşmadan temizce zeminden yükselir.

---

## 3. Otomatik Denetim Sonuçları (`TORIMON_TEST=1`, Godot 4.7.2)

| Denetim Betiği | Durum | Geçen / Kalan | Not |
|---|---:|---|---|
| `v123_rooms_audit.gd` (headless) | **PASS** (`rc=0`) | `passes=145`, `failures=0` | 14 PNG, piksel/çarpışma hizası, gerçek diken ölümü köprüsü, `body_echo` gizleme, halo baskılama + dokunma isabeti |
| `v123_rooms_audit.gd --shots` (gamescope 1280×720) | **PASS** (`rc=0`) | `passes=153`, `failures=0` | Tüm 145 kontrol + 8 canlı ekran görüntüsü kaydı |
| `v123_narrative_audit.gd` | **PASS** (`rc=0`) | `passes=237`, `failures=0` | N1 kanon / diken uyarısı / ODA 03 `RiftEchoStone` korunmuş |
| `thematic_canon_audit.gd` | **PASS** (`rc=0`) | `150 PASS`, `failures=0` | Tema & kanon kapısı temiz |
| `phase2_rooms_audit.gd` | **PASS** (`rc=0`) | `86 PASS`, `failures=0` | |
| `phase3_rooms_audit.gd` | **PASS** (`rc=0`) | `86 PASS`, `failures=0` | |
| `phase4_rooms_audit.gd` | **PASS** (`rc=0`) | `73 PASS`, `failures=0` | |
| `tap_interact_audit.gd` | **PASS** (`rc=0`) | `34 PASS`, `failures=0` | |
| `interact_audit.gd` | **PASS** (`rc=0`) | `23 PASS`, `failures=0` | |
| `death_loop_audit.gd` | **PASS** (`rc=0`) | `112 PASS`, `failures=0` | |
| `clue_solvability_audit.gd` | **PASS** (`rc=0`) | `pass=67`, `fail=0` | |
| `traversal_bot_audit.gd` | **PASS** (`rc=0`) | `1 PASS`, `failures=0` | |
| `touch_controls_layout_audit.gd` | **OUT-OF-SCOPE FAIL** (`rc=1`) | `checks=2580`, `failures=60` | Kapsam dışı not (aşağıya bakınız) |

---

## 4. Canlı Ekran Görüntüsü Görsel İncelemesi (`docs/qa/v123/reports/d3_rooms_shots/`)

Tüm 8 görüntü yüksek çözünürlükte (`read_file`, `MediaResolution: "high"`) incelendi:

1. **`oda27_core_seal_chamber.png`**: Yeni `core/far_alt.png` üç balmumu mühür bağının arkasında temiz okunurluk sağlıyor; dikiş izi, sahte yazı veya çakışma yok.
2. **`oda28_core_memory_vault.png`**: Aynı `core/far_alt.png` üç hafıza kristaliyle uyumlu koyu alt bant ve net siluet veriyor.
3. **`oda02_balcony_left_arches.png`**: 3 gotik kemer, kırık köprü, 03:14 saat kulesi, kırık dürbün ve silinmiş fotoğraf temiz; gökyüzü/şehir kaçağı yok.
4. **`oda02_balcony_gap_before_bridge.png`**: `BalconyGapRuin` boşluğun iki kenarında yürüme hattının (`y=288`) altında kalıyor; basılabilir çıkıntı yanılgısı yok.
5. **`oda02_balcony_bridge_active.png`**: Gerçek diken ölümü ve yeniden doğuş sonrası `corpse_bridge.png` boşlukta etkin, Noroi köprü üstünde (`y=273`) sorunsuz duruyor ve `body_echo.png` çift render olmadan gizlenmiş durumda.
6. **`oda03_passage_left_stele_pedestals.png`**: `RiftEchoStone` (4 karelik dikilitaş), `Ring4` (4 çentik), `Ring1` (yakılmış `_lit.png` hali) ve `Ring3` (3 çentik) bulanık `halo.png` olmadan ve renk boyamasız net görünüyor; isim etiketi (`Halka: dört çentik`) korunmuş.
7. **`oda03_passage_mid_ring_hazard.png`**: Dönen `memory_rift_ring.png` (`z_index = 1`) zemin taşlarının (`WalkableTerrain`, `z_index = 2`) arkasından temizce yükseliyor; zemin altına taşan yapay çizim yok.
8. **`oda03_passage_right_steps.png`**: Düz mor çokgenlerin yerini alan `PassageMass` ve `PassageSteps` `tile_00.png` zemin taşıyla uyumlu; Noroi en yüksek basamakta (`y=224`) tam hizalı duruyor.

---

## 5. Kapsam Dışı Notlar & Temizlik Doğrulaması

- **`touch_controls_layout_audit.gd` (`failures=60 / checks=2580`):** Tüm 60 hata yalnızca `touch_controls_layout_audit.gd:83` kontrolünden kaynaklanır (`only Jump+Sword visible (got ["Dash", "Jump", "Interact"])`). Çalışma alanında başka bir görev tarafından değiştirilmiş olan kapsam dışı `scripts/ui/hud_controller.gd` / `scenes/ui/hud.tscn` artık `Dash` düğmesini görünür kıldığı için eski denetim beklentisiyle uyumsuzdur; diğer 2520 yerleşim/çakışma/boyut kontrolünün tamamı geçmiştir. D3b kapsamında bu dosyalara dokunulmadı.
- **Yasaklı Dosyalar:** `final_sequence.gd`, `trace_shade.gd`, `vigil_shades.gd`, `night_walk.gd`, `unbroken_confrontation.gd`, `ability_pickup.gd`, `soul_seal.gd`, `core_crystal.gd`, `soul_slash_wave.gd`, `library_forbidden_wing.tscn`, `keeper_controller.gd`, `death_manager.gd`, `story_beat.gd`, `assets/characters/`, `PROGRESS.md` ve `README.md` dosyalarının hiçbirine dokunulmadı.
- **`git diff --check`:** D3b kapsamındaki tüm değiştirilen/eklenen dosyalar için hatasız (`GIT_DIFF_CHECK_OK`).
