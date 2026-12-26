# Oda, Arayüz ve Metin Düzeltmeleri (Gameplay Engineer)

- **Girdi:** [ROOMS_UI_TEXT.md](/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/qa/night_2026-12-24/ROOMS_UI_TEXT.md) · [ENEMY_LORE_ART_BIBLE.md](/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/specs/ENEMY_LORE_ART_BIBLE.md)
- **Görsel kanıtlar:** Önce `/home/jagwey/.cache/trr_qa/rooms_audit/` · Sonra `/home/jagwey/.cache/trr_qa/rooms_fix/` (`r720/`, `phone/`, `ui/`, `journal/`, `try/`–`try7/`)
- **Denetim logları:** `/home/jagwey/.cache/trr_qa/rooms_fix/audit_logs/`
- **Durum:** TAMAMLANDI (22/22 headless denetim `failures=0`, 1280×720 ve 2712×1220 önce/sonra görsel doğrulama tamamlandı)

---

## 1. Engeller (E1–E4, E7, E11)

| No | Durum | Ne değişti | Dosyalar | Görsel doğrulama |
|---|---|---|---|---|
| **E1** | Yapıldı | Kırmızı sis ızgaralı yarı saydam leke çizimi yerine tek ortak atlas dokulu (`0` yarı saydam piksel), propların arkasında (`z=-2`) ve önünde (`z=4`) iki katmanlı, zeminde yoğun yukarıda seyrek, yan ve üst kenarları düzensiz `CRIMSON`/`DARK_RED` piksel kümelerine geçirildi. Çarpışma kutusu (`size`), `curse_per_second=50`, `safe_radius=120` korundu. | `scripts/world/curse_cloud.gd` | `r720/09_decay_shilda_wall_1`, `r720/20_experiment_quarantine_2`, `r720/27_core_threshold_1`, `phone/09_*`, `phone/20_*`, `phone/27_*` incelendi; düz dikdörtgen ve tekrar kalktı. |
| **E2** | Yapıldı (kod kısmı) | `RoomArchitecture` zaten `texture_filter = 1` (`CanvasItem.TEXTURE_FILTER_NEAREST` = 1; `ROOMS_UI_TEXT.md` raporunda 0/1 enum numarası ters okunmuştu). Kesik sütun/duvar bitişlerini kapatmak için aynı `gatehouse` dokusundan 1:1 `NEAREST` kenar parçaları (`EdgeWallWest`, `EdgeSlabEast`, `EdgeCapitalEast`, `EdgeBaseEast`, `EdgeBaseGate`) eklendi. Boş sağ duvara yeni sera çizimi sanat işi olarak kapsam dışıdır. | `scenes/rooms/decay_greenhouse.tscn` | `r720/08_decay_greenhouse_2` ve `phone/08_decay_greenhouse_0hud` incelendi; sütun kesimleri kapandı, doku `NEAREST` keskin. |
| **E3** | Yapıldı | ODA 23 labirentindeki ekran boyu yarı saydam mavi bant ve yatay çizgi kaldırıldı; doğru ve yalan her yansımanın hizasına `MirrorGlass*` / `LieGlass*` kırık cam işaretçileri yerleştirildi. Gizli basamak çarpışmaları ve yalan basamakların basılmaması korundu. | `scripts/world/built_room.gd`, `scripts/world/platform_dress.gd` | `r720/24_mirrors_labyrinth_2` ve `phone/24_mirrors_labyrinth_0hud` incelendi; mavi bant ve çizgi yok. |
| **E4** | Yapıldı (kod kısmı) | `room_atmosphere.gd` içinde `FRONT_LEFT_HIDDEN := ["mirrors"]`, `FRONTLESS_ROOMS := [&"mirrors_labyrinth"]` ve `mirrors/mid.png` gizlemesiyle havada süzülen / kapı ve Shilda ile çakışan ayna kümeleri kaldırıldı. `mirrors_labyrinth.tscn` ve `mirrors_shrine.tscn` içinde `EntryGlass`/`ExitGlass`/`fractured_glass_cluster.png` temizlendi, tavan kırıkları 1:1 `hanging_mirror_shard.png` yapıldı. Yeni duvar aynası çizimleri ayrı staging işinde. | `scripts/world/room_atmosphere.gd`, `scenes/rooms/mirrors_labyrinth.tscn`, `scenes/rooms/mirrors_shrine.tscn` | `r720/21_*`, `r720/23_*`, `r720/24_*`, `r720/26_*`, `phone/24_*`, `phone/25_*` incelendi; kapı ve Shilda çakışmaları kalktı. |
| **E7** | Yapıldı | `built_room.gd` içindeki çukurlara (`PitArt*`, çarpışmasız) sol/sağ kırık taş kenarları (`EdgeL`/`EdgeR`, `StubL*`/`StubR*`) ve içeriye 3 tonda koyulaşan taş yüzler (`FaceL0..2`/`FaceR0..2`) eklendi. Ölüm alanı (`Pit*`) ve zemin çarpışma genişliği değişmedi. | `scripts/world/built_room.gd` | `r720/20_experiment_quarantine_2`, `r720/24_mirrors_labyrinth_2`, `phone/24_*` incelendi; siyah kesik dikdörtgen yerine kırık taş kenarı görünüyor. |
| **E11** | Yapıldı | `s_room_shrine.gd` Haziran 1927 satırı ayna konuşmasıyla (`mirror_talk.gd:62`) hizalandı: *"Haziran 1927. Galerideki yansımam bu kez hiç gelmedi. Bu satırı bitiremeden saat durdu."* | `scripts/world/s_room_shrine.gd` | Metin + `lore_canon_audit.gd` & `dialogue_lint_audit.gd` PASS. |
| **E5, E6, E8, E9, E10** | Kapsam dışı | Yeni çizim / yeniden boyutlandırılmış sprite gerektiren sanat kalemleri; ayrı staging görevinde ele alınacak, dokunulmadı. | — | — |

---

## 2. Düzeltilmeli (D1–D13)

| No | Durum | Ne değişti | Dosyalar | Görsel doğrulama |
|---|---|---|---|---|
| **D1** | Yapıldı | `room_atmosphere.gd` içinde `FRONT_LEFT_SHIFT := {"core": 90.0}` ve `FRONT_REPEAT := {"core": 1280.0}` ile sol sunak kapı kemerinden 90 mantıksal px sağa alındı ve 960 px odalarda Shilda/çıkış arkasına ikinci tekrar engellendi. | `scripts/world/room_atmosphere.gd` | `r720/27_core_threshold_1`, `r720/31_core_1`, `try6/29_core_memory_vault_1`, `phone/27_*` incelendi; sunak kapı kemerinden tamamen ayrıldı. |
| **D2** | Yapıldı | ODA 30'daki kaynaksız kafes desenli `LightBeam` düğümü ve kullanılmayan `light_beam.png` ext_resource kaldırıldı. | `scenes/rooms/core.tscn` | `r720/31_core_1` incelendi; huzme kalktı. |
| **D5** | Yapıldı | ODA 20 ters yön göstergesi olan yumuşak mavi-gri degrade çerçeve kaldırılıp ekranın 4 köşesinde `NEAREST`, opak piksel sanatı ayna kırığı köşelikleri (`Corner00..11`) yapıldı. `v123_mechanics_audit.gd` M3 çerçeve testi yeni 4 köşe sözleşmesine güncellendi. | `scripts/world/control_invert.gd`, `scripts/dev/v123_mechanics_audit.gd` | `r720/21_mirrors_reverse_1` incelendi; degrade yerine 4 köşede keskin ayna kırıkları görünüyor. |
| **D7** | Yapıldı | ODA 19 panosu (`QuarantineClipboard`) 1:1 ölçekte duvara çekildi ve çivi (`ClipboardNail` / `ClipboardNailLight`) eklendi; `platform_dress.gd` içinde raf ayaklarına taş kaide (`_plinth`) eklenerek süpürgelikte kaybolması giderildi. | `scenes/rooms/experiment_quarantine.tscn`, `scripts/world/platform_dress.gd` | `try5/20_experiment_quarantine_1`, `try5/20_experiment_quarantine_2`, `phone/20_*` incelendi; pano çiviyle duvarda, raf ayakları zemine oturuyor. |
| **D9** | Yapıldı | Sıfırlama kolunun parlak `#f26458` topuzu `Palette.DARK_RED` / `Palette.CRIMSON` ve demir tonlarına çekildi. | `scripts/world/reset_lever.gd` | `r720/07_decay_weight_1` incelendi; kol palete oturdu. |
| **D10** | Yapıldı | Boşluktaki kırmızı elips, X ve kesikli çizgi yerine sade kırık taş ucu çizildi; çarpışma/anchor davranışı korundu. | `scripts/world/blood_thorn.gd` | `try3/02_awakening_balcony_2`, `r720/24_mirrors_labyrinth_2` incelendi; oyun dışı kırmızı X kalktı. |
| **D12** | Yapıldı | `echo_altar.gd` etiketi kaidenin görünen tepesinden (`PEDESTAL_HALF + LABEL_GAP`) yukarı hizalandı ve `UiTheme.font_scale_changed` dinleyicisiyle yeniden ölçüldü. | `scripts/world/echo_altar.gd` | `try5/23_mirrors_unbroken_1` incelendi; etiket heykel/figür başını örtmüyor. |
| **D13** | Yapıldı | `UiTheme` içine `track()`, `track_world()`, `rescale()` ve `font_scale_changed` sinyali eklendi. Başlık (`title_screen.gd`), ayarlar/duraklatma (`session_menu.gd`), modal (`gothic_modal_panel.gd`), günlük/harita (`journal_ui.gd`, `journal_map.gd`), kapı tabelaları (`room_transition.gd`), prop etiketleri (`interact_glow.gd` — dinamik boyut dahil) ve dünya etiketleri (`echo_altar.gd`, `echo_trial.gd`, `dial_puzzle.gd`, `hidden_symbol.gd`, `room_root.gd`, `room_polish.gd`, `core_defense.gd`, `soul_spark.gd`, `clarity_spark.gd`, `curse_vfx.gd`, `page_order_puzzle.gd`) ortak ölçek yoluna bağlandı. | `scripts/autoload/ui_theme.gd` ve yukarıdaki 18 UI/dünya betiği; `mobile_layout_audit.gd`, `journal_layout_audit.gd` | `ui/2712x1220_large_4_journal_map`, `ui/2712x1220_large_6_settings`, `ui/2712x1220_large_7_title`, `ui/2712x1220_large_5_pause` incelendi; büyük yazıda taşma yok. |
| **D3, D4, D6, D8, D14** | Kapsam dışı | Yeni çizim / sprite üretimi gerektiren kalemler; ayrı staging görevinde, dokunulmadı. | — | — |
| **D11** | Kapsam dışı | Silüet kenar ışığı shader işi; talimat gereği kapsam dışı, dokunulmadı. | — | — |

---

## 3. İsteğe Bağlı (İ6–İ10)

| No | Durum | Ne değişti | Dosyalar | Görsel doğrulama |
|---|---|---|---|---|
| **İ6** | Yapıldı | ODA 04 şamdan/mumları (`VigilCandlestick` x 570→462, `VigilCandles` x 760→818), ODA 28 mumları (`VaultCandles` x 520→360) ve ODA 06 molozu (`Rubble` x 780→825, kapı `PathGate` x=740 dibinden ayrıldı) kaydırıldı. (ODA 06 orta plakadaki moloz `decay/front.png` parallax dokusunun parçasıdır, yeni çizim gerektirir.) | `scenes/rooms/awakening_vigil.tscn`, `scenes/rooms/core_memory_vault.tscn`, `scenes/rooms/decay_weight.tscn` | `try6/04_awakening_vigil_1`, `try6/29_core_memory_vault_1`, `r720/07_decay_weight_2` incelendi. |
| **İ7** | Yapıldı | Telefonda üstteki dünya etiketi `"Kan Dikeni"` görünürken alttaki dokunmatik istem (`_hint_chip`) artık `"Dikene dokun"` fiilini gösterir. | `scripts/ui/hud_controller.gd` | `phone/09_decay_shilda_wall_0hud` incelendi; üstte `"Kan Dikeni"`, altta `[el] Dikene dokun`. |
| **İ8** | Yapıldı | `session_menu.gd` içinde `_fit_help_lines()` eklendi; "Nasıl oynanır?" kaydırma alanı sütun/yazı boyu değişiminde tam satır yüksekliğine yuvarlanır. | `scripts/ui/session_menu.gd` | `ui/2712x1220_5_pause` ve `ui/2712x1220_large_5_pause` incelendi; yarım satır yok. |
| **İ9** | Yapıldı | Harita lejantı `UiTheme.scaled(UiTheme.HINT)` (14+ px) ve sabit iki sütun (`Oda \| Yan`, altında `Ceset \| Mühür`) olarak yeniden düzenlendi; üst iki bilgi satırı eşit boyuta kilitlendi. | `scripts/ui/journal_map.gd` | `ui/2712x1220_large_4_journal_map` incelendi; sütunlar hizalı, taşma yok. |
| **İ10** | Kasıtlı korundu | `hud_controller.gd` `DashCaption` (`"Atıl"` / `"Gölge Atıl"`) korundu: `v123_ui_audit.gd:110` bu etiketi Gölge Atılması durum ayrımı için doğruluyor; diğer dokunmatik düğmelerde tek işlevli ikon yeterli olduğundan ek yazı eklemek telefon alanını daraltır (`touch_controls_layout_audit.gd` riski). | `scripts/ui/hud_controller.gd` (değiştirilmedi) | `phone/09_*`, `phone/19_*`, `v123_ui_audit.gd` PASS. |
| **İ1–İ5, İ11** | Kapsam dışı | Yeni çizim/palette/tasarım kararı gerektiren isteğe bağlı maddeler; dokunulmadı. | — | — |

---

## 4. Bölüm 4 Metin Düzeltmeleri (Tümü Tamamlandı)

| Yer | Eski | Yeni | Durum |
|---|---|---|---|
| `scenes/rooms/mirrors_1927.tscn:41` | `"o siluetin"` | `"o silüetin"` | Yapıldı |
| `scripts/world/memory_seal_point.gd:46,106` | `(%d%%)` | `(%%%d)` → `(%50)` | Yapıldı (`m2_adversarial_forensic_suite.gd`, `m2_challenger1_stress.gd` senkron) |
| `scripts/world/memory_seal_point.gd:108` | `"Hafızam mühürlendi."` | `"Bu anı artık benden alınamaz."` | Yapıldı |
| `scripts/world/reset_lever.gd:43`, `scripts/world/interact_glow.gd:51,231`, `scripts/ui/hud_controller.gd:2159` | `"Taşı Sıfırla"` | `"Taşı yerine çek"` | Yapıldı (4 yerin tamamı) |
| `scripts/world/echo_altar.gd:77` (`echo_switch.gd:82` zaten aynı) | `"Yansıma Kolu"` | `"Yankı Kolu"` | Yapıldı |
| `scripts/world/echo_altar.gd:374` | `"● Kayıt Süresi %.1f"` | `"Yankı dinliyor · %.1f"` (virgüllü) | Yapıldı |
| `scripts/world/echo_altar.gd:266` | `"8 sn hareketin kaydediliyor..."` | `"Sekiz saniye boyunca yankın seni izler, sonra aynısını yapar."` | Yapıldı |
| `scripts/world/room_polish.gd:172` | `"Beden: 0"` | Sıfırken gizli, sonra `"%d beden"` | Yapıldı (`room_polish_audit.gd` senkron) |
| `scripts/ui/journal_ui.gd:350` | `"Henüz Kilitli..."` | `"Sayfalar henüz boş. Unutulanların Kitabı bulununca dolacak."` | Yapıldı (`v123_p2_audit.gd` senkron) |
| `scripts/ui/journal_ui.gd:663` | `"Zemin çöküktü."` | `"Zemin çökmüştü."` | Yapıldı |
| `scripts/ui/session_menu.gd:252` | `"ruh gücü"` | `"Ruh Kesimi"` | Yapıldı |
| `scripts/ui/possession_overlay.gd:14` | `"Bilincin karanlığın içinde kayboldu..."` | `"Beden senin değil artık.\nSon kayıttan uyanacaksın."` | Yapıldı |
| `scripts/world/weight_stone.gd:73` | `"Kefaret Taşı"` | `"Ağırlık Taşı"` (tüm oyunla tek ad) | Yapıldı |
| `scripts/world/blood_thorn.gd:308`, `scripts/autoload/puzzle_manager.gd:334-565` | `"kırmızı kristal"`, `"kanlı diken"`, `"dikene"` | İlk karşılaşmadan sonra hep `"Kan dikeni"` / `"kan dikenine"` | Yapıldı (`v123_narrative_audit.gd` senkron) |
| `scenes/rooms/awakening_s_room.tscn:84`, `scenes/rooms/experiment_quarantine.tscn:76` | `“ ”` ile `« »` karışık | Tek tırnak biçimi `« »` | Yapıldı (`room_fix_audit.gd` tüm sahne/betikleri tarar) |
| `scripts/story/campaign_objectives.gd:32`, `scripts/autoload/puzzle_manager.gd:553` | `"raftaki raporu al"` / `"Rapor sisin..."` | `"raftaki kaydı al"` / `"Kayıt sisin..."` | Yapıldı |

---

## 5. `room_fix_audit.gd` Önce-FAIL / Sonra-PASS Kanıtı

- **Eski kod kontrolü** (`curse_cloud_OLD.gd` + `old_src/built_room.gd`, izole `n_rfix` kopyasında geçici olarak denenip geri alındı):
  - `RF DONE failures=16 checks=57` (exit `1`)
  - Görsel kusurlar FAIL verdi (sis öbek/doku/alfa/katman/düzensiz kenar, ODA 23 mavi bant `@Polygon2D a=0.16` ve `@Line2D a=0.50`, çukurlarda kırık taş kenarı ve koyulaşan yüz eksikliği, kırık cam işareti eksikliği).
  - Aynı çalıştırmada tüm oynanış kuralları (çarpışma kutusu, lanet hızı 50/sn, ceset koridoru 120 px, ölüm alanı `Pit*`, zemin genişliği, gizli basamak tek yönlü çarpışması ve yalan basamakların basılmaması) PASS vererek mekaniklerin değişmediğini doğruladı.
- **Yeni kod (final):**
  - `RF DONE failures=0 checks=65` (exit `0`, 0 script error; önceki taslakta `GameSettings` autoload node olarak çağrıldığı için atlanan `_large_text` kontrolü `load("res://scripts/autoload/game_settings.gd")` ile düzeltildi ve Bölüm 4 metin regresyonları eklendi).

---

## 6. Headless Denetim Sonuçları (`trr n_rfix sync && trr n_rfix import` sonrası, 22/22 PASS)

| Denetim | Sonuç | Özet Çıktı |
|---|---|---|
| `room_fix_audit.gd` | **PASS (0)** | `RF DONE failures=0 checks=65` |
| `v124_code_fix_audit.gd` | **PASS (0)** | `V124F DONE failures=0` |
| `thematic_canon_audit.gd` (`TORIMON_TEST=1`) | **PASS (0)** | `THEMATIC_CANON_AUDIT failures=0` |
| `dialogue_lint_audit.gd` | **PASS (0)** | `LINT done failures=0` (tüm kategoriler 0) |
| `dialogue_data_audit.gd` | **PASS (0)** | `DIALOGUE done failures=0` |
| `lore_canon_audit.gd` | **PASS (0)** | `LORE failures=0` |
| `mobile_layout_audit.gd` | **PASS (0)** | `ML UX DONE failures=0`, `ML DONE failures=0 checks=4151` |
| `touch_controls_layout_audit.gd` | **PASS (0)** | `TC DONE failures=0 checks=2580` |
| `journal_layout_audit.gd` | **PASS (0)** | `JL DONE failures=0 checks=51726` |
| `room_header_fit_audit.gd` | **PASS (0)** | `RHFIT done failures=0` |
| `room_polish_audit.gd` | **PASS (0)** | `POLISH failures=0` |
| `puzzle_traversal_audit.gd` | **PASS (0)** | `PTRAV done failures=0` (çukurlar, sis, gizli basamaklar ve Gölge Atılması çözülebilir) |
| `v123_ui_audit.gd` | **PASS (0)** | `V2 failures=0` |
| `v124_regression_audit.gd` | **PASS (0)** | `V124 DONE failures=0` |
| `room_identity_audit.gd` | **PASS (0)** | `ROOMID failures=0` |
| `v123_p2_audit.gd` | **PASS (0)** | `V123P2 DONE passes=125 failures=0` |
| `door_audit.gd` | **PASS (0)** | `DOOR_AUDIT failures=0` |
| `m2_adversarial_forensic_suite.gd` | **PASS (0)** | `Total = 43 \| Failures = 0` |
| `m2_challenger1_stress.gd` | **PASS (0)** | `Total checks = 227 \| Failures = 0` |
| `v123_mechanics_audit.gd` | **PASS (0)** | `V123 DONE failures=0` (D5 yeni 4 köşe çerçevesine güncellendi) |
| `v123_narrative_audit.gd` | **PASS (0)** | `V123N DONE passes=256 failures=0` (Kan Dikeni süs cümlesi güncellendi) |
| `stress_weight_stone.gd` | **PASS (0)** | 24/24 PASS (ağırlık taşı itiş/sıfırlama/kapı mekanikleri bozulmadı) |

---

## 7. Mimari Kararlar, Reddedilen Seçenekler ve Doğrulanamayanlar

- **Kaynaklar:** `docs/qa/night_2026-12-24/ROOMS_UI_TEXT.md`, `docs/specs/ENEMY_LORE_ART_BIBLE.md`, `scripts/autoload/palette.gd`, `scripts/dev/v123_ui_audit.gd`, `scripts/dev/v123_mechanics_audit.gd`.
- **Reddedilen seçenekler:**
  - *İ10 `DashCaption`'ı kaldırmak:* `v123_ui_audit.gd` bu etiketi `"Gölge Atıl"` durum ayrımı için arıyor; kaldırılması oyun içi yetenek geri bildirimini zayıflatır ve testi kırar. Diğer düğmelere yazı eklemek ise mobil dokunmatik alanında taşma riski yaratır.
  - *E2 `decay_greenhouse.tscn` için `texture_filter = 0` yapmak:* Godot 4 `CanvasItem.TextureFilter` enum'unda `0 = INHERIT`, `1 = NEAREST`, `2 = LINEAR`'dır. `RoomArchitecture` zaten `1` (`NEAREST`) idi; `0`'a çekmek ebeveyn bağımlılığı yaratırdı, `1` korundu.
  - *`weight_stone.gd` için "Kefaret Taşı" adını oyunun geri kalanına yaymak:* `puzzle_manager.gd`, `campaign_objectives.gd` ve `experiment_intake.tscn` genelinde tek terim zaten "ağırlık taşı" idi; yalnız `weight_stone.gd:73` eski adı taşıyordu, `"Ağırlık Taşı"` olarak birleştirildi.
- **Doğrulanamayan / kapsam dışı:**
  - Gerçek Android cihazda dokunmatik oynanış (yalnız 2712×1220 `TORIMON_TOUCH_UI=1` off-screen render ve 51k+ headless yerleşim kontrolü ile doğrulandı).
  - Sanat/shader üretimi gerektiren maddeler: E5, E6, E8, E9, E10, D3, D4, D6, D8, D11, D14, İ1–İ5, İ11.
