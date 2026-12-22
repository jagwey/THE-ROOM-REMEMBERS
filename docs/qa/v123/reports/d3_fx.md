# v1.23 FX Entegrasyon Raporu — `d3_fx` (A4 Yol Gösteren Gölge, A3 Ruh Kesimi, A5 Mühür Kırılması + M5)

- **Kapsam:** Onaylı `docs/specs/refs/staging/v123/{guide_shadow,soul_cut,seal_break}/` varlıklarının `assets/` altına kopyalanması, `guide_shadow.tres` oluşturulması ve ilgili 9 betik + `library_forbidden_wing.tscn` bağlantısı.
- **Korunan değişiklikler:** `final_sequence.gd` (satır 222 diyalog), `core_crystal.gd` (M5 `ReadyHalo` + `Son Dokunuş`), `ability_pickup.gd` (`seal.png` `bob_lift`), `unbroken_confrontation.gd` (`MirrorGlass.attach`), `library_forbidden_wing.tscn` (`NotchWall`) üzerindeki mevcut çalışma ağacı düzenlemeleri korundu; yasaklı/kilitli dosyalara dokunulmadı.

---

## 1. Kopyalanan Varlıklar ve Piksel Doğrulaması

Tüm 9 PNG dosyası `semi_alpha = 0` ve `neon_ratio = 0.000` (`≤ 0.015`) olarak `v123_fx_audit.gd` ile doğrulandı; `.png.import` yan dosyaları `/tmp/trr_d3a_fo/proj` izole `--import` çıktısından yalnız bu 9 görsel için eklendi:

- `assets/characters/guide_shadow_sheet.png` (`576×288`) + `assets/characters/guide_shadow.tres` (`glide_walk` 6f/9fps döngü, `wait_beckon` 4f/6fps döngü, `dissolve` 5f/10fps tek; tümü `96×96` `AtlasTexture` + `filter_clip=true`)
- `assets/props/slash.png` (`48×48`), `assets/props/slash_icon_sheet.png` (`192×48`), `assets/props/soul_slash_wave_sheet.png` (`192×56`), `assets/props/soul_slash_wave_hit.png` (`144×56`)
- `assets/props/core_crystal_break_sheet.png` (`1024×128`), `assets/props/seal_chains_break_sheet.png` (`960×160`), `assets/props/crystal_shards.png` (`64×16`), `assets/props/soul_seal_break_sheet.png` (`256×64`)

---

## 2. Değişen Dosya ve Satır Özeti

### a) A4 — Yol Gösteren Gölge (`guide_shadow`)
- **`scripts/world/trace_shade.gd:14-149`:** `setup_guide_sprite()` ile `guide_shadow.tres` `AnimatedSprite2D` (`TEXTURE_FILTER_NEAREST`, `offset=(0,-45)`, tam sayı `scale=Vector2.ONE`) bağlandı. Hareket ederken `glide_walk` + `flip_h`, beklerken `wait_beckon` oynar; sahte gölge (`fake=true`) `wait_beckon` klibinde `frame <= 1`'de kalır (el uzatmaz), yumuşak alfa solması yerine `GameSettings.shake_enabled()` açıksa `0.45 s` aralıkla 1 kare `±2 px` yatay piksel sarsıntısı yapar ve `_finish()` / `play_dissolve()` ile `dissolve` klibini oynatıp gizlenir/temizlenir.
- **`scripts/world/vigil_shades.gd:10-93`:** 3 gölgenin tüm waypoint Y değerleri `252 → 288` zemin hizasına alındı. Tam sayı piksel ölçeği (`1.0`, `0.92` kullanılmadı) korundu; gerçek gölge `Color.WHITE`, sahte gölgeler `Color("#9BB0A2")` tintiyle ayrılır. `_on_reached()` çözümü anında işaretleyip kalan gölgeleri `dissolve` ile temizler.
- **`scripts/world/night_walk.gd:43-92`:** `memory_echo.png` kaldırılıp `guide_shadow.tres` (`Color.WHITE`, `1.0`) bağlandı; `_on_reached()` `modulate:a` yerine `play_dissolve(queue_free)` kullanır.
- **`scripts/world/unbroken_confrontation.gd:11-97`:** `MirrorGlass.attach` korundu; `Reflection` `guide_shadow.tres` (`Color("#9EB0C9")`, `1.0`) kullanır ve canlı çözümde `play_dissolve` ile dağılır.

### b) A3 — ODA 14 Ruh Kesimi (`soul_cut`)
- **`scripts/world/ability_pickup.gd:8-82`:** `seal.png` (`is_seal_shard`) mantığı korunarak `anim_sheet_path`/`anim_frames`/`anim_fps` desteği eklendi; `slash.png` ve animasyonlu sunaklar tam sayı `scale=Vector2.ONE` + `TEXTURE_FILTER_NEAREST` ile kurulur.
- **`scenes/rooms/library_forbidden_wing.tscn:82-94`:** `SoulSlash` düğümüne `anim_sheet_path="res://assets/props/slash_icon_sheet.png"`, `anim_frames=4`, `anim_fps=8.0`, `tint=Color(1, 1, 1, 1)` eklendi.
- **`scripts/player/soul_slash_wave.gd:1-130`:** Prosedürel `Polygon2D` ve `modulate.a` solması kaldırıldı; önbellekli `SpriteFrames` (`fly` 4f + `hit` 3f @ `16 fps`, `scale=Vector2.ONE`, `flip_h`) ve çarpma/ömür sonu `trigger_hit()` eklendi. Ara sahnede (`ignore_gate=true`) `UiGate.pauses_world_threats()` nedeniyle dalganın donması engellendi.

### c) A5 + M5 — Kristal Mühür Kırılması (`seal_break`)
- **`scripts/world/core_crystal.gd:5-85`:** `core_crystal_break_sheet.png` (`hframes=8`, `scale=Vector2.ONE`, `TEXTURE_FILTER_NEAREST`) bağlandı; `set_break_frame()` ve `sync_from_state()` eklendi (`final_seal_broken` / `game_completed` sonrası kalıcı kırık kaide `f7`). M5 `ReadyHalo` + `is_ready_for_final()` korundu ve `_sprite.frame > 0` / `final_seal_broken` durumlarında halenin kırık kristal üstünde görünmemesi sağlandı.
- **`scripts/world/soul_seal.gd:20-200`:** `seal.png` yerine `soul_seal_break_sheet.png` (`hframes=4`, `scale=Vector2.ONE`, `Color.WHITE`, `TEXTURE_FILTER_NEAREST`) takıldı. `_open(true)` anında `50 ms` hitstop + `wall_crack` + `f1→f2→f3` kareleri + 10 kırık piksel parçacığı + 6 yükselen kül parçacığı oynayıp tüm geçici düğümleri sızıntısız temizler. ODA 14 görsel kontrolünde `1.0` ölçekte kapı/prop çakışması görülmediği için tam sayı `1.0` ölçek korundu.
- **`scripts/story/final_sequence.gd:18-24, 99-115, 349-650, 1085-1155`:** Yalnız `_seal_break()` ve `_flash_screen()` çevresi minimal ve temiz tutuldu (yaklaşan final yenilemesine hazır). 4 kırmızı `Line2D` çubuk yerine `seal_chains_break_sheet.png` (`hframes=6`, `offset=(0,-10)`, `scale=1.0`), `crystal f0→f7` adımlaması, `80 ms` + `70 ms` hitstop, 3 ritimli çatlak vuruşu, **tek seferlik `40 ms` (`≤ 50 ms`, `set_ignore_time_scale(true)`) fildişi flaş** + `20 ms` obsidyen gölge düşüşü, 3 katman sert piksel parçacık (`crystal_shards.png` + demir kırığı + yükselen ruh külü), `ShockRing` (2 px anti-alias'sız şok halkası) ve SFX senkronu (`soul_slash`, `sword_hit`, `wall_crack`, `seal_key`, `wall_break`, `seal_open`) bağlandı. `_flash_screen()` içine `if not GameSettings.shake_enabled(): return` erişilebilirlik kapısı eklendi.

---

## 3. İzole Test Sonuçları (`/tmp/trr_d3a_fo/proj`, Godot 4.7.2)

Tüm denetimler `TORIMON_TEST=1`, `XDG_DATA_HOME=/tmp/trr_d3a_fo/xdg` ile izole kopyada `--import` sonrasında koşuldu:

| Denetim Betiği | Sonuç | Detay |
|---|---|---|
| `scripts/dev/v123_fx_audit.gd` | **PASS (0 FAIL)** | `112 PASS, 0 FAIL` (`V123_FX_AUDIT failures=0`, exit `0`) |
| `scripts/dev/final_sequence_audit.gd` | **PASS (0 FAIL)** | `42 PASS, 0 FAIL` (`FINAL DONE failures=0`, exit `0`) |
| `scripts/dev/soul_combat_audit.gd` | **PASS (0 FAIL)** | `82 PASS, 0 FAIL` (exit `0`) |
| `scripts/dev/phase3_rooms_audit.gd` | **PASS (0 FAIL)** | `86 PASS, 0 FAIL` (`PHASE3 DONE failures=0`, exit `0`) |
| `scripts/dev/phase4_rooms_audit.gd` | **PASS (0 FAIL)** | `73 PASS, 0 FAIL` (`PHASE4 DONE failures=0`, exit `0`) |
| `scripts/dev/thematic_canon_audit.gd` | **PASS (0 FAIL)** | `150 PASS, 0 FAIL` (`THEMATIC_CANON_AUDIT failures=0`, exit `0`) |

- **`git diff --check`** (tüm kapsam dosyaları): **exit `0`** (sıfır boşluk/çakışma hatası).

---

## 4. Görsel İnceleme (`docs/qa/v123/reports/d3_shots/`)

`gamescope --backend headless` (`1280×720`) ile yakalanan 8 canlı kare `read_file` ile tek tek incelendi:

1. `d3_shots/01_vigil_guide_and_fake.png`: ODA 04'te 3 başlıklı gölge `y=288` zemin çizgisine oturuyor; gerçek gölge (orta-sağ, `wait_beckon f2` davet pozu) ile `#9BB0A2` tintli sahte gölgeler net ayrılıyor, Shilda ile karışmıyor.
2. `d3_shots/02_unbroken_mirror_guide.png`: ODA 22'de `#9EB0C9` ayna-arduvaz tintli gölge Yankı Sunağı önünde `1.0` ölçekle keskin görünüyor.
3. `d3_shots/03_soul_cut_pickup_and_seal.png`: ODA 14'te `SoulSlash` mekânsal yarığı (`1.0` ölçek, beyaz tint) ve `ProtocolSeal` (`soul_seal_break_sheet f0`, `1.0` ölçek) kapı/şamdan/kitaplarla çakışmadan okunuyor.
4. `d3_shots/04_soul_cut_wave_fly.png`: Canlı `soul_slash_wave_sheet` (`1.0` ölçek) jilet fildişi ön kenar + obsidyen yarık + kızıl-lila dişli kuyrukla keskin uçuyor.
5. `d3_shots/05_soul_cut_hit_and_seal_break.png`: `soul_slash_wave_hit` çarpma kıymıkları ve `soul_seal_break_sheet f2` çapraz kırılma + piksel kırık parçacıkları net görünüyor.
6. `d3_shots/06_core_crystal_bound.png`: ODA 30'da sağlam `core_crystal_break_sheet f0` ve `seal_chains_break_sheet f0` (`offset=(0,-10)`) taş zemin çizgisine düzgün oturuyor; M5 hazır halesi sağlam kristal arkasında okunuyor.
7. `d3_shots/07_core_seal_shatter.png`: Patlama karesi (`crystal f5`, `chains f4`, `crystal_shards.png`, ruh külü ve keskin 2 px şok halkası) M5 halesi temizlenmiş hâlde net görünüyor.
8. `d3_shots/08_core_crystal_broken_f7.png`: `final_seal_broken` sonrası sönük kırık kaide (`f7`) sunak önünde halesiz ve kalıcı duruyor.

---

## 5. Kapsam Dışı Bulgular

- **Paralel oda-sanatı kaynakları:** `gamescope` yakalama günlüğünde kapsam dışındaki `awakening_balcony.tscn` / `awakening_passage.tscn` için `balcony_gap_ruin.png`, `rift_echo_stele.png`, `ring_pedestal_{1,3,4}.png`, `memory_rift_ring.png` eksik/içe aktarılmamış kaynak uyarısı görüldü (bu dosyalara dokunulmadı).
- **Mühür parçaları (`Shard1` / `Shard2`):** ODA 14 ve ODA 24'teki `seal_shard_1/2` sunakları hâlen eski `assets/props/seal.png` (yarı saydam piksel içeriyor) dosyasını kullanıyor; bu görev yalnızca `soul_seal.gd` kırılma sheet'i kapsamındaydı, istenirse ayrı turda `seal.png` de `soul_seal_break_sheet f0` ile güncellenebilir.
