# W3 Final Doğrulama Raporu (v1.24 — R5 Sinematik Kare Terfisi)

**Tarih:** 2026-12-23  
**Kapsam:** 15 onaylı R5 sinematik karenin `assets/cinematics/shots/` altına terfisi, `scripts/ui/cinematic_shots.gd` ışık merkezi güncellemeleri, `.gitignore` koruması, `adminp` senkron + import + tam denetim (`run_audit.sh --full`) ve canlı 16:9 (`1280×720`) / 20:9 (`1600×720`) görsel doğrulama.

---

## 1. 15/15 Kare Terfisi ve SHA-256 Birebir Eşleşme Teyidi

Kaynak: `docs/qa/v124/staging/shots/r5_ready/` → Hedef: `assets/cinematics/shots/`  
Sonuç: **15 / 15 birebir eşleşme (`sha256sum`)**

| # | Dosya | SHA-256 (Kaynak = Hedef) | Durum |
|---|---|---|---|
| 1 | `cs02_shilda_garden_s1.webp` | `7c46d4656135c8dd4bd13d42a4ff54dffacabf64a7efe5969c18ad2d2beb1936` | OK |
| 2 | `cs02_shilda_garden_s2.webp` | `627b987cff150c91c8242a3649306746405174660458c53d97647b3e83ba0fe8` | OK |
| 3 | `cs03_subject_14_s1.webp` | `c987e7816f4c5717adbc692f3b96c8d92391f11b221d5ed71a1e728219eed70c` | OK |
| 4 | `cs03_subject_14_s2.webp` | `76dff116d90ef66189b3cdedfbe5635fd5e9bd24035e302be13e9253bde3f647` | OK |
| 5 | `cs03_subject_14_s3.webp` | `85b9a08551366b4f83a4e04534605cc5b594d8db237d45ca926d464cbd6ce804` | OK |
| 6 | `cs04_night_1927_s1.webp` | `6f4139958c21c78bb5f80599452a8f873e2378cbe6dd1a19c9e391081daaa4e6` | OK |
| 7 | `cs04_night_1927_s3.webp` | `98364e1cfcc63bfd43d9b84287be887d69a0e460cb3c54bec1f604ccd443979c` | OK |
| 8 | `cs05_memory_book_s2.webp` | `c75a7fbb35e0ae106f5423a5173c7dcc507e29ee0f867b530acbb1385d8bc72f` | OK |
| 9 | `cs06_new_horizon_s1.webp` | `5ba08ee3f622edc553a167b06cfb8b404393c30fee548fd2a4b9edbbb8d774f7` | OK |
| 10 | `cs06_new_horizon_s2.webp` | `368db80eaf636a4be03f4860ae5f41160db93d78e32e37d7626b2fdc288a4b8b` | OK |
| 11 | `cs06_new_horizon_apart_s1.webp` | `1e2d835389443e36965003c3d6d5e31688a1789346f2d6d5bfa581e18936a698` | OK |
| 12 | `cs06_new_horizon_apart_s2.webp` | `368db80eaf636a4be03f4860ae5f41160db93d78e32e37d7626b2fdc288a4b8b` | OK |
| 13 | `fin02b_shard_pull_s1.webp` | `b73c99d18052e5ce3028a4cf68f148ee9e90986d7b6cd185e6c4ac5896c052e1` | OK |
| 14 | `fin02b_shard_pull_s3.webp` | `3f70ce4770bda100e5cbce9fc2ea575405c6ee26f7e7876258036fdad002805c` | OK |
| 15 | `fin02b_shard_pull_s4.webp` | `f37a6ea2408bbeb08dfb2438be79c4afe5e37b52cb3db0e7782105c008870152` | OK |

---

## 2. `scripts/ui/cinematic_shots.gd` Işık Merkezi Güncellemeleri (Diff Özeti)

Yalnızca aşağıdaki 6 ışık satırındaki `at` / `r` değerleri güncellendi; başka satıra dokunulmadı:

| Satır | Sahne / Çekim | Eski Değer | Yeni Değer |
|---|---|---|---|
| L171 | `cs06_new_horizon` s1 | `"at": Vector2(0.78, 0.30), "r": 0.34` | `"at": Vector2(0.755, 0.320), "r": 0.32` |
| L180 | `cs06_new_horizon` s2 | `"at": Vector2(0.46, 0.50), "r": 0.50` | `"at": Vector2(0.488, 0.539), "r": 0.50` |
| L190 | `cs06_new_horizon_apart` s1 | `"at": Vector2(0.78, 0.30), "r": 0.34` | `"at": Vector2(0.755, 0.320), "r": 0.32` |
| L199 | `cs06_new_horizon_apart` s2 | `"at": Vector2(0.46, 0.50), "r": 0.50` | `"at": Vector2(0.488, 0.539), "r": 0.50` |
| L227 | `fin02b_shard_pull` s3 | `"at": Vector2(0.50, 0.47), "r": 0.16` | `"at": Vector2(0.558, 0.424), "r": 0.15` |
| L236 | `fin02b_shard_pull` s4 | `"at": Vector2(0.82, 0.45), "r": 0.16` | `"at": Vector2(0.706, 0.479), "r": 0.16` |

---

## 3. `.gitignore` Güncellemesi

`.gitignore` son satırında `docs/qa/v124/**/*.png` hemen altına `docs/qa/v124/staging/` eklendi:

```diff
 docs/qa/v123/**/*.png
 docs/qa/v124/**/*.png
+docs/qa/v124/staging/
```

---

## 4. `adminp` Senkron, Import ve Tam Denetim (`run_audit.sh --full`)

- **Senkron & Import:** `~/.cache/trr_qa/bin/trr adminp sync && ~/.cache/trr_qa/bin/trr adminp import` temiz tamamlandı; 15 `.webp` dosyası yeniden içe aktarıldı (`[ DONE ] reimport`).
- **Tam Denetim Özeti (`/tmp/trr_audit_logs/summary.txt`):**
  - **PASS: `96` / FAIL: `0` / TOTAL: `96`**
  - Başarısız (`FAIL`) suite: **0 (yok)**
- **Öne Çıkan Sinematik Denetim Detayları:**
  - `cinematic_shots_audit`: `PASS` (`passes=230, failures=0`) — alt gölge yarı saydam (`0.64`, ≤ %70), koyu kontur doğrulandı, tüm 8 sahnenin görsel/yazı/bayrak/kilit akışları temiz.
  - `cinematic_breath_audit`: `PASS` (`passes=101, failures=0`).
  - `cinematic_placement_audit`: `PASS` (`passes=19, failures=0`).
- **`v122_regression_audit.log` ObjectDB / RID Sızıntı Durumu:**
  - Sonuç: **PASS** (`V122 SUMMARY pass=71 failures=0`; 7/7 gate `PASS`).
  - Sızıntı kontrolleri:
    - `retired corpses converted to traces across all 16 rooms :: leaks=0`
    - `shutdown_for_quit() stops _combat_player and releases its stream (0 leak)`
    - Çıkışta hiçbir `ObjectDB`, `RID`, `orphan` veya `leak` uyarısı / hatası görülmedi (**0 ObjectDB/RID sızıntısı**).

---

## 5. Canlı 16:9 (`1280×720`) ve 20:9 (`1600×720`) Ekran Görüntüsü Doğrulaması

`trr adminp shot cinematic_shots_capture.gd cs02 cs03 cs04 cs05 cs06 fin02b` komutu hem `1280×720` hem `1600×720` çözünürlükte sıralı çalıştırıldı. Üretilen toplam **38 PNG** (19 çekim × 2 en-boy oranı) `docs/qa/v124/staging/final_shots/` altına kopyalandı.

### Öncelikli 10 Çekimin Canlı İncelemesi (16:9 ve 20:9)

| Çekim | 16:9 (`1280×720`) & 20:9 (`1600×720`) Görsel İnceleme | Durum |
|---|---|---|
| `cs02_shilda_garden_s1` | Asadaki kızıl yıldız üstündeki nabız ışığı (`0.145, 0.175`) tam merkezli; Shilda'nın omuzları, kolları ve saç aksesuarı tertemiz, artefakt yok. Altyazı (`???` / `Sana el kaldırdığımda o eli mühür kaldırıyor.`) net, alt perde hafif ve görseli boğmuyor. | **PASS** |
| `cs03_subject_14_s2` | Noroi'nin heterokromi gözleri, kulaklık ve polaroidler keskin; altyazı (`Neden geldiğini bile unuttun.`) yüzün altında rahat okunuyor, alt perde dengeli. | **PASS** |
| `cs03_subject_14_s3` | Ayna köşeleri temiz (yalnızca üst-sol camda ince doğal çatlak/ağ dokusu; yabancı yansıma/artefakt yok). Göğüsteki sol yara izi ve aynada ters dönen heterokromi tutarlı; altyazı net. | **PASS** |
| `cs04_night_1927_s1` | Duvar saatlerindeki akrep ve yelkovan tüm saatlerde tutarlı biçimde **03:14**'ü gösteriyor (kısa akrep 3'ü hafif geçmiş, uzun yelkovan 14. dakika hizasında). Işık huzmeleri üstünde altyazı yüksek kontrastla okunuyor. | **PASS** |
| `cs04_night_1927_s3` | Shilda'nın sırt/omuz hattı ve elbise askıları temiz; cam üstündeki iki el anatomik olarak düzgün (5'er parmak), kapüşonlu siluet net, altyazı okunaklı. | **PASS** |
| `fin02b_shard_pull_s3` | Güncellenen nabız ışığı (`0.558, 0.424`, `r=0.15`) havada süzülen kızıl kıymığın tam merkezine oturuyor. Üç karakter (Shilda, Noroi, X) net; altyazı rahat okunuyor. | **PASS** |
| `fin02b_shard_pull_s4` | Güncellenen sönen kızıl ışık (`0.706, 0.479`, `r=0.16`, `fade`) X'in sıkılı eldivenli yumruğunun parmak aralarına tam oturuyor. Sol tarafta Noroi ve Shilda net; altyazı engel oluşturmuyor. | **PASS** |
| `cs06_new_horizon_s1` | Noroi ve Shilda yan yana; güncellenen Kızıl Ay ışığı (`0.755, 0.320`, `r=0.32`) katedral kulesi arkasındaki hilal üzerinde merkezli. Altyazı ve alt perde temiz. | **PASS** |
| `cs06_new_horizon_apart_s1` | **Beyaz pelerinsiz tek Noroi** doğrulandı: Shilda'dan veya beyaz pelerinden en ufak iz/artefakt yok, arka plan dağ/kemer dokusu temiz doldurulmuş, Kızıl Ay ışığı (`0.755, 0.320`) uyumlu. | **PASS** |
| `cs06_new_horizon_s2` | Güncellenen Kızıl Ay ışığı (`0.488, 0.539`, `r=0.50`) devasa kızıl hilal ve ana kule merkezini yumuşak biçimde sarıyor. Altyazı kule tabanı üstünde net okunuyor. | **PASS** |

### Ek Spot-Check (Diğer 5 Terfi Edilen Kare — 16:9)
- `cs02_shilda_garden_s2`, `cs03_subject_14_s1`, `cs05_memory_book_s2`, `fin02b_shard_pull_s1`, `cs06_new_horizon_apart_s2`: Tamamı temiz, altyazı okunurluğu ve alt perde hafifliği tüm karelerde tutarlı.

### Kalan Pürüzler / Küçük Notlar (Bloklayıcı Değil)
1. **20:9 (`1600×720`) dikey kadraj sıkışıklığı (`cs02_shilda_garden_s1`):** Ultra geniş 20:9 kırpmada asanın en üst ucu ve saç tepesi üst çerçeveye teğet geçiyor; yüz, gözler ve asadaki kızıl yıldız tamamen kadrajda kaldığı için oynanış/anlatı kalitesini bozmuyor.
2. **`cs02_shilda_garden_s2` ışık merkezi (bilgi notu):** Bu görevde değiştirilmemesi istenen `cs02 s2` ışığı (`0.62, 0.58`) kızıl çiçeğin yapraklarından hafif sağda, sap ile Shilda'nın parmak uçları arasına düşüyor; yumuşak kırmızı parıltı olarak doğal duruyor ve engel teşkil etmiyor.

---

## 6. Kısıt Uyumu
- `assets/characters/`, `assets/portraits/` ve `PROGRESS.md` dosyalarına dokunulmadı.
- Kök dizine yeni dosya bırakılmadı; APK derleme, `adb`, `commit`/`push`/`release` çalıştırılmadı.
- Godot yalnızca `adminp` üzerinden başsız (`headless` / `gamescope headless`) ve sıralı çalıştırıldı.
