# Noroi + İnsan Shilda Oyun İçi Çekim ve Doğrulama Aracı (v1.24 — Wave 3B-Fix / 3A-v2)

**Güncel çekim** — Noroi N2 Wave 3B-Fix seti (15 klip / 85 `.ctex`; yenilenen `carry_idle`/`carry_run`/`fall`/`land/00`, sabit kızıl omuz haçı, temizlenen `fall/01` saç-pelerin kenarı, CoM hizalı `hurt`/`push`, `CARRY_SLOW = 0.78`, dengeli `CARRY_RUN_BOUNDARIES` ve `CARRY_OFFSET = (10, -24)` + ±1 px 1-kare gecikmeli ceset salınımı) ile özgün v1.24.0 İnsan Shilda kullanıldı. Godot 4.7.2 altında **35/35 kontrol geçti (`0` hata)**. Taban farkı **`0.0 px`** (`IDLE`, `WALK`, `RUN` tüm satırlar). [Oyun kaydı (MP4)](loop_1280x720_idle_run.mp4) · [1× GIF](loop_640x360_idle_run.gif) · [Bekleme karesi](still_1280x720_idle.png) · [Yürüyüş karesi](still_1280x720_walk.png) · [Koşu karesi](still_1280x720_run.png) · [Ayak hizası](foot_alignment_zoom.png)

Gerçek `main.tscn`, gerçek `Player` (Noroi), gerçek `Keeper` (İnsan Shilda / `human_idle`), gerçek `Core` odası, taş zemin (`y = 288`) ve gerçek `FollowCamera` üzerinde **640×360 (`1×`)** ve **1280×720 (`2×`)** çözünürlüklerinde tekrarlanabilir çekim, GIF/MP4 döngü üretimi, ayak hizası ölçümü ve tüm animasyon yüklenme denetimi yapan izole Godot 4.7.2 aracı.

---

## Kısa Tekrar Komutu

Yeni Noroi / İnsan Shilda varlıkları repoya yerleştirildikten sonra tek satırla yeniden çalıştır:

```bash
export PATH="$HOME/.local/bin:$PATH"
bash docs/qa/v124/proportions/production/capture/run_capture.sh /tmp/trr_noroi_final_capture
```

- Varsayılan çıktı dizini (argüman verilmezse): `/tmp/trr_prop_capture_out`
- İkinci opsiyonel argüman oda kimliğidir (varsayılan: `core`).
- Tüm geçici Godot kopyası, `.godot` içe aktarımı, `XDG_DATA_HOME` ve ham kare dizileri `/tmp/trr_prop_capture_*` altında çalışır ve bitince otomatik silinir; oyun dosyalarına ve ana `.godot` önbelleğine **hiç dokunulmaz**.

---

## Araç Dosyaları

| Dosya | Görev |
| --- | --- |
| `run_capture.sh` | İzole `/tmp/trr_*` proje kopyası kurar; `*noroi*`, `*keeper*`, `*shilda*`, `[0-9][0-9].png-*` ve `body_echo.png-*` önbelleklerini temizleyip `godot --headless --import` çıkış kodunu doğrular; `gamescope --backend headless` ile ekran dışı gerçek GPU render (`640×360` + `1280×720`) alır ve son işlemeyi çalıştırır. |
| `capture_in_game.gd.txt` | Godot 4.7.2 `SceneTree` betiği. `main.tscn` → `core` odasını açar; HUD/Journal/CurseVFX/SessionMenu ve `HintLabel` katmanlarını gizler; `Player` + `Keeper` (`set_human_form(true)`) ikilisini kızıl tutulma altında temiz ufuk bandına (`x = 580` ve `x = 650`, 70 px aralık, `y = 288`) yerleştirir; önce `idle` (`44` çekim), ardından gerçek `MobileInputManager` hareket girişi ve zemin fiziğiyle `walk_left → run_left → turn → walk_right → run_right → settle` rotasını kaydeder (`160` kare @ `20 fps`). Denetimde `tex.get_image()` ham verisini değiştirmeden kopya üzerinde `tex.get_size()` mantıksal boyutuna (`229×229` → `96×96`, `Image.INTERPOLATE_NEAREST`) örnekleyerek tüm klipleri ve ayak hizasını ölçer. |
| `postprocess.py` | İki geçişli `ffmpeg` (`palettegen` + `paletteuse=dither=none`) ile keskin piksel sanatlı GIF (`640×360`, `1280×720`) ve H.264 MP4 (`1280×720`) üretir; `y = 288` kızıl referans çizgili 3 satırlı yakın çekim (`foot_alignment_zoom.png` — `IDLE`, `WALK`, `RUN`) çıkarır; tüm `15/15` Noroi (`85` kare) ve `10/10` Shilda (`69` kare) kliplerini, ayak hizasını, `flip_h` dönüşünü ve kare-kare piksel hareketini 35 geçit kontrolüyle doğrulayıp `summary.json` yazar. |

---

## Güncel Üretim Varlıklarıyla Çekim Sonuçları (Wave 3B-Fix / 3A-v2 — Godot 4.7.2)

- **Koşulan komut:** `bash docs/qa/v124/proportions/production/capture/run_capture.sh /tmp/trr_noroi_final_capture`
- **Genel sonuç:** **`PASS` (35/35 kontrol geçti, çıkış kodu `0`, Godot betik/çalışma zamanı hatası `0`)**
- **Kullanılan varlıklar:**
  - `assets/characters/noroi.tres` (**SHA-256:** `efe2aa6c953f46196bccfa2f7b8aa071b45281eb4044445944dfb60802b9104b`) + `assets/characters/noroi_motion/*/*.ctex` (`229×229` ham / `96×96` mantıksal, **15 animasyon, 85 kare**, `idle` `16` kare @ `9,0 fps`, `walk` `8` kare @ `10,0 fps`, `run` `8` kare @ `14,0 fps`)
  - `assets/characters/keeper_sheet.png` (**SHA-256:** `d3d2afffbf85c32eb2e522040e0cc34ed4fcbc9e1cd08efaa7a73ed77e7b4a46`, özgün v1.24.0 Shilda; `832×1152`, **10 animasyon, 69 kare**, `human_idle` `8` kare @ `7,0 fps`)

### 1. Repoya Alınan Gerçek Render Çıktıları

| Çıktı | Çözünürlük / Biçim | Boyut | Açıklama |
| --- | --- | --- | --- |
| `still_1280x720_idle.png` | `1280×720` PNG (`2×`) | `431 KB` | Noroi N2 (`idle` k.00) + İnsan Shilda (`human_idle` k.00) yan yana, HUD kapalı |
| `still_1280x720_walk.png` | `1280×720` PNG (`2×`) | `435 KB` | Noroi N2 (`walk`, `idx=130`) + İnsan Shilda (`human_idle`), `y = 288` tam zemin teması |
| `still_1280x720_run.png` | `1280×720` PNG (`2×`) | `432 KB` | Noroi N2 (`run`, `idx=147`) + İnsan Shilda (`human_idle`), çakışmasız kadraj |
| `foot_alignment_zoom.png` | `1704×1326` PNG | `425 KB` | `640×360` (`3×` nearest) ve `1280×720` (`1,5×` nearest) `IDLE` + `WALK` + `RUN` yakın çekim ve `y = 288` kızıl zemin çizgisi (`0.0 px` sapma) |
| `loop_640x360_idle_run.gif` | `640×360` GIF (`20 fps`, 160 kare) | `1,09 MB` | Tam döngü (`idle → walk_left → run_left → turn → walk_right → run_right → settle`) |
| `loop_1280x720_idle_run.mp4` | `1280×720` MP4 (`20 fps`, 160 kare, H.264) | `1,22 MB` | Aynı döngü `2×` keskin video |

### 2. Hareket, Döngü Kapsamı ve Kompozisyon Doğrulaması

| Ölçüt | `640×360` (`1×`) | `1280×720` (`2×`) |
| --- | --- | --- |
| Çıktı çözünürlüğü eşleşmesi | `640×360` (`OK`) | `1280×720` (`OK`) |
| Mantıksal viewport / kamera zoom | `640×360` / `1,0×` | `640×360` / `1,0×` |
| Tüm 160 karede `Player.is_on_floor()` & Y sapması | `true`, sapma `0,0 px` | `true`, sapma `0,0 px` |
| Yakalanan farklı kareler — Noroi `idle` | `16/16` (`[0..15]`, `OK`) | `16/16` (`[0..15]`, `OK`) |
| Yakalanan farklı kareler — Noroi `walk` | `8/8` (`[0..7]`, `OK`) | `8/8` (`[0..7]`, `OK`) |
| Yakalanan farklı kareler — Noroi `run` | `8/8` (`[0..7]`, `OK`) | `8/8` (`[0..7]`, `OK`) |
| `run` çift yönlü `flip_h` (sola/sağa) | `true` (`OK`) | `true` (`OK`) |
| Yakalanan farklı kareler — Shilda `human_idle` (idle / run fazı) | `8/8` (`[0..7]`) / `8/8` | `8/8` (`[0..7]`) / `8/8` |
| Yürüyüş / Koşu referans kareleri (`still_walk_idx` / `still_run_idx`) | `130` / `147` | `130` / `147` |
| Render piksel değişimi — Noroi `idle` | `30/43` çift (maks `4943 px`) | `33/43` çift (maks `12509 px`) |
| Render piksel değişimi — Noroi `walk` | `63/63` çift (maks `6905 px`) | `63/63` çift (maks `27424 px`) |
| Render piksel değişimi — Noroi `run` | `31/31` çift (maks `6763 px`) | `31/31` çift (maks `26992 px`) |
| Render piksel değişimi — Shilda `human_idle` | `34/43` çift (maks `5749 px`) | `43/43` çift (maks `24254 px`) |
| HUD / `HintLabel` (`…`) engeli | Yok | Yok |

### 3. Tüm Animasyonların Yüklenme ve Ayak Hizası Denetimi

Gerçek sahne düğümlerinden okunan çalışma zamanı değerleri:
- **Oda zemini üst yüzü (`Core/Floor`):** `y = 288,0 px`
- **Noroi (`res://assets/characters/noroi.tres`):** `centered = true`, `offset = (0, -44)`, `scale = (1, 1)` — **15/15 animasyon, 85/85 kare yüklendi (`0` hata)**. Her `.ctex` karesi `229×229` ham görüntüden kopya üzerinde `Image.INTERPOLATE_NEAREST` ile `tex.get_size()` = `96×96` mantıksal ölçüye örneklenerek ölçüldü (ham görsel değiştirilmedi).
- **Keeper / Shilda (`res://assets/characters/keeper.tres`):** `centered = true`, `offset = (0, -59)`, `scale = (1, 1)` — **10/10 animasyon, 69/69 kare yüklendi (`0` hata)** (`104×128` mantıksal = `104×128` ham).
- **Yan yana ayak hizası (`idle` k.00 vs `human_idle` k.00):** Noroi `288,0 px` · Shilda `288,0 px` → **fark `0,0 px`**.
- **Tam opak kutu yüksekliği (saç/asa dahil):** Noroi `75,0 px` · İnsan Shilda `88,0 px` (oran `1,1733`).

#### Noroi (`noroi.tres` — 15 klip, 85 kare, `96×96` mantıksal / `229×229` ham `.ctex`)

| Animasyon | Kare | FPS | Mantıksal / Ham Boyut | Opak Yükseklik (`96×96`) | Ayak Hatası `[min, maks]` (`y - 288`) | Jitter | Durum |
| --- | ---: | ---: | --- | --- | --- | ---: | --- |
| `idle` | 16 | 9.0 | `96×96` / `229×229` | `75–76 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `walk` | 8 | 10.0 | `96×96` / `229×229` | `74–76 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `run` | 8 | 14.0 | `96×96` / `229×229` | `70–74 px` | `[-3.0, 0.0] px` *(temas `0.0`, uçuş en fazla `-3.0 px`)* | `3.0 px` | `OK` |
| `jump` | 3 | 12.0 | `96×96` / `229×229` | `61–66 px` | `[-13.0, 0.0] px` *(hava klibi)* | `13.0 px` | `OK` |
| `fall` | 3 | 12.0 | `96×96` / `229×229` | `68–75 px` | `[-6.0, -6.0] px` *(hava klibi, sabit taban)* | `0.0 px` | `OK` |
| `land` | 3 | 12.0 | `96×96` / `229×229` | `55–70 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `attack` | 6 | 16.0 | `96×96` / `229×229` | `65–78 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `dash` | 3 | 16.0 | `96×96` / `229×229` | `50–51 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `hurt` | 2 | 10.0 | `96×96` / `229×229` | `74–75 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `death` | 5 | 10.0 | `96×96` / `229×229` | `22–75 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `soul_cast` | 4 | 12.0 | `96×96` / `229×229` | `74–75 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `interact` | 4 | 12.0 | `96×96` / `229×229` | `74–75 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `push` | 4 | 8.0 | `96×96` / `229×229` | `68–69 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `carry_idle` | 8 | 10.0 | `96×96` / `229×229` | `74–74 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `carry_run` | 8 | 12.0 | `96×96` / `229×229` | `70–73 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |

#### İnsan Shilda / Keeper (`keeper.tres` — 10 klip, 69 kare, `104×128`)

| Animasyon | Kare | FPS | Boyut | Opak Yükseklik | Ayak Hatası `[min, maks]` (`y - 288`) | Jitter | Durum |
| --- | ---: | ---: | --- | --- | --- | ---: | --- |
| `human_idle` | 8 | 7.0 | `104×128` | `88–89 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `observe` | 8 | 7.0 | `104×128` | `88–89 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `walk` | 8 | 10.0 | `104×128` | `86–92 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `attack` | 8 | 16.0 | `104×128` | `88–102 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `grieve` | 8 | 6.0 | `104×128` | `73–90 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `talk` | 6 | 8.0 | `104×128` | `89–91 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `warn` | 6 | 8.0 | `104×128` | `87–89 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `dash` | 6 | 12.0 | `104×128` | `80–90 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `flower` | 6 | 6.0 | `104×128` | `73–90 px` | `[0.0, 0.0] px` | `0.0 px` | `OK` |
| `disappear` | 5 | 8.0 | `104×128` | `65–88 px` | `[-44.0, 0.0] px` *(sönerek yükselme)* | `44.0 px` | `OK` |

---

## Doğrulama ve Tekrar Çalıştırma Notları

- `capture_in_game.gd.txt` tüm animasyonları, kare sayılarını, ham + mantıksal doku boyutlarını ve çalışma zamanı `offset`/`scale` değerlerini dinamik okur; ham görsel boyutu `tex.get_size()` değerinden farklıysa (`229×229` `.ctex` → `96×96` mantıksal) yalnızca kopya üzerinde `Image.INTERPOLATE_NEAREST` uygular.
- `run_capture.sh` izole `/tmp/trr_*` kopyasında `*noroi*`, `*keeper*`, `*shilda*`, `[0-9][0-9].png-*` ve `body_echo.png-*` önbelleklerini temizleyip `godot --headless --import` çıkış kodunu kontrol eder; ana repodaki `.godot/` kirlenmez.
- Geçiş kapısı (`exit 0`, **35/35**): `15/15` Noroi (`85` kare) ve `10/10` Keeper (`69` kare) eksiksiz yüklenmesi, tam `640×360` ve `1280×720` çözünürlük, tüm 160 karede zemin teması (`max_player_y_dev_px = 0,0`), `idle`/`walk`/`human_idle` ayak sapmasının `0,0 px`, `run` temas karelerinin `0,0 px` ve uçuş kalkışının `-3,0 px` (≤ 3 px kuralına uygun), çift ayak farkının `0,0 px`, her iki çözünürlükte tam `16/16` Noroi `idle` + `8/8` Noroi `walk` + `8/8` Noroi `run` (`flip_h` çift yönlü) + `8/8` Shilda `human_idle` döngü kapsamı ve her iki karakterde doğrulanmış kare-kare piksel hareketi.
