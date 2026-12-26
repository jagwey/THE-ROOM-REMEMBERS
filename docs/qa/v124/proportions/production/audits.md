# Üretim Entegrasyonu Denetim & Android Paketleme Raporu (v1.24.0)

Noroi N2 (`77` kayıpsız WebP `.ctex` karesi, `229×229` ham / `96×96` mantıksal `GST2`) oyun entegrasyonu sonrasında yapılan kod uyarlamaları, izole Godot `4.7.2` başsız denetimleri ve Android `--export-pack` paketleme doğrulamasının sonuçları.

---

## 1. Yapılan Düzeltmeler

| Dosya | Değişiklik | Gerekçe |
| --- | --- | --- |
| `data/meta/animations.json` | `noroi.frames_dir`: `.png` → `.ctex`; `noroi.animations.idle`: `frames: 12 → 16`, `fps: 10.0 → 9.0` | Yeni `assets/characters/noroi.tres` (`14` klip, `77` `.ctex` kare, `idle` `16 @ 9.0 fps`) ve `audio_probe.gd` P2-7 eşlik denetimiyle uyum. |
| `scripts/dev/door_audit.gd` | Görsel boy hesabı `img.get_used_rect().size.y * (float(tex.get_height()) / float(img.get_height())) * absf(ps.scale.y)` olarak güncellendi | `CompressedTexture2D` `.ctex` ham çözünürlüğü (`229 px`) yerine `Texture2D` mantıksal boyutuna (`96 px`) göre görünen oyuncu boyunu (`75 px`) hesaplamak için. |

---

## 2. İzole Godot 4.7.2 Denetim Sonuçları

- **Ortam:** İzole kopya (`/tmp/trr_audits_v124`), `PATH="$HOME/.local/bin:$PATH"`, Godot `4.7.2.stable.official.ed1daf0bf`, `TORIMON_TEST=1`, ön adım `godot --headless --import` (çıkış `0`, `00.png` / `keeper_sheet.png` / `body_echo.png` yeniden içe aktarıldı).
- **Toplam:** `8/8` denetim **PASS** (`0` hata, `0` `ERROR`/`SCRIPT ERROR`, `0` `ObjectDB` sızıntısı).

| # | Denetim | Komut | Kontrol / PASS | FAIL | Süre | Önemli Çıktı |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `audio_probe` | `--headless --audio-driver Dummy -s res://scripts/dev/audio_probe.gd` | `38 PASS` | `0` | `13 sn` | `P2-7 noroi animations parity (14)`, `noroi cell/row parity [96.0, 96.0]`, `keeper/x/npc` eşlik `PASS`, `p2 fails=0`, sızıntı yok |
| 2 | `door_audit` | `TORIMON_TEST=1 --headless -s res://scripts/dev/door_audit.gd` | `40 PASS` | `0` | `16 sn` | `door height 1.54x player (75 px)`, `no_door_labels_overlap []`, `failures=0` *(bilinen bilgi uyarısı: `awakening_s_room<-awakening` runtime spawn)* |
| 3 | `thematic_canon_audit` | `TORIMON_TEST=1 --headless -s res://scripts/dev/thematic_canon_audit.gd` | `150 PASS` | `0` | `2 sn` | `noroi.tres` 14 kanon klip, `keeper.tres` 10 klip + `keeper_sheet.png` 0 yarı-saydam, `x_sheet.png` 0 yarı-saydam, `failures=0` |
| 4 | `keeper_anim_audit` | `TORIMON_TEST=1 --headless -s res://scripts/dev/keeper_anim_audit.gd` | `38 PASS` | `0` | `9 sn` | Tüm gözetmen klip/durum geçişleri `PASS`, `FAILURES=0` |
| 5 | `final_sequence_audit` | `TORIMON_TEST=1 --headless -s res://scripts/dev/final_sequence_audit.gd` | `56 PASS` | `0` | `9 sn` | Tek final akışı, `fin02b_shard_pull` (4 kare), `cs06_new_horizon`, `failures=0` |
| 6 | `v123_mirror_audit` | `TORIMON_TEST=1 --headless -s res://scripts/dev/v123_mirror_audit.gd` | `148 checks` | `0` | `13 sn` | `MIRROR AUDIT checks=148 failures=0` |
| 7 | `death_loop_audit` | `TORIMON_TEST=1 --headless -s res://scripts/dev/death_loop_audit.gd` | `112 PASS` | `0` | `18 sn` | Ölüm → yas → yeniden doğuş döngüsü, ceset/kayıt/ele geçirme bütünlüğü, `failures=0` |
| 8 | `echo_trials_audit` | `TORIMON_TEST=1 --headless -s res://scripts/dev/echo_trials_audit.gd` | `33 PASS` | `0` | `7 sn` | Emekli sınav odaları göçü + Yankı Sunağı (`experiment_circuit`), `failures=0` |

---

## 3. Android `--export-pack` Paketleme Doğrulaması (Yayınlanmadı)

`export_presets.cfg` içindeki `"Android"` ön ayarı (`version/name="1.24.0"`, `version/code=77`, `arm64-v8a`) ile izole geçici dizine hem `.pck` hem `.zip` paketi üretildi (yayınlama/APK paylaşımı yapılmadı, geçici dosyalar doğrulama sonrası temizlendi):

- **PCK (`android_test.pck`, `43 MiB`):**
  - Komut: `godot --headless --path /tmp/trr_audits_v124 --export-pack "Android" /tmp/trr_audits_v124/_out/android_test.pck` → çıkış `0`.
  - Format: `GDPC v4`, Godot `4.7.2`, toplam `1442` girdi.
  - Noroi `.ctex` doğrulaması: **`77/77`** (`missing=0`, `extra=0`, kaynak dosyalarla **`77/77` SHA-256 birebir eşleşme**).
  - Paket içi `idle/00.ctex` başlık kontrolü: `GST2 v1`, mantıksal boyut `96×96`.
- **ZIP (`android_test.zip`, `43 MiB`):**
  - Komut: `godot --headless --path /tmp/trr_audits_v124 --export-pack "Android" /tmp/trr_audits_v124/_out/android_test.zip` → çıkış `0`.
  - Toplam `1442` girdi; Noroi `.ctex` toplam **`77/77`** (`408.962` bayt, `missing=0`, `extra=0`, `hash_mismatch=0`).
  - Klip dağılımı (14 klip = 77 kare):
    - `idle`: 16 · `run`: 8 · `carry_idle`: 8 · `carry_run`: 8 · `attack`: 6 · `death`: 5 · `interact`: 4 · `push`: 4 · `soul_cast`: 4 · `dash`: 3 · `fall`: 3 · `jump`: 3 · `land`: 3 · `hurt`: 2.
  - İlgili tüketici varlıkları da eksiksiz paketlendi:
    - `assets/characters/noroi.tres.remap` → `.godot/exported/133200997/export-c8d87476f2eeef8d8de30db0cba99cdc-noroi.res` (pakette mevcut)
    - `assets/characters/noroi_motion/idle/00.png.import` + `.godot/imported/00.png-dfe822c34470642ddf2cb5f549aeb7df.ctex`
    - `assets/props/body_echo.png.import` + `.godot/imported/body_echo.png-849c6d1762c4ce0800cc06d5a7ca4cb0.ctex`
    - `assets/characters/keeper.tres.remap`, `assets/characters/keeper_sheet.png.import` + `.godot/imported/keeper_sheet.png-216c12e6b802f6b7f801fa70efe7b7d1.ctex`
  - `exclude_filter` kontrolü: `data/meta/*` altında `0` girdi (beklendiği gibi dışlandı).
