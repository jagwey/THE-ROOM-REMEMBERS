# Noroi N2 · Üretim ve Oyun Entegrasyonu QA Raporu (v1.24.0)

**Göz düzeltmesi** · Noroi'nin özgün iris gölgesi korunur. 3×3 parlak kırmızı yama kaldırıldı. Önceki 77 kareyle karşılaştırmada 75 karede yalnızca yamanın kapladığı alan değişti. İki kare aynı kaldı. Aşağıdaki görseller ve 75/75 ekran örnekleme ölçümleri yama kaldırılmadan önceki sürüme aittir. Yeni karelerde her ölçekte parlak kırmızı piksel aranmaz.

Görselleri `%100` ölçekte incele:
- [Özet karşılaştırma (2×, 1×, 0,9× + body_echo)](noroi_prod_overview_2x.png)
- [Gerçek Godot 1× & 0,9× piksel çıktısı (5× yakınlaştırma)](noroi_prod_1x_09x_zoom5x.png)
- [G5/G7 Önce/Sonra Gerçek Godot 4.7.2 Karşılaştırması (1×, 0,9×, 2×)](noroi_prod_g5_g7_compare.png)
- [Tüm 14 animasyon (77 kare) — Gerçek Godot 2×](noroi_prod_all14_2x.png)
- Tekrarlanabilir derleme betiği: [bake_noroi_n2.py](bake_noroi_n2.py) · Ölçüm verisi: [metrics.json](metrics.json)

---

## 1. Özet Sonuç

Noroi N2 kaynak dizisi (`assets/_src/noroi_n2`) üzerinden **14 animasyonun tamamı (77 kare)** ve ilgili **`body_echo.png`** tutarlı biçimde işlendi, tek parça (`229×229`) kayıpsız WebP `.ctex` (mantıksal `96×96`) olarak oyun varlıklarına entegre edildi ve izole Godot 4.7.2 (`GL Compatibility`, `TEXTURE_FILTER_NEAREST`, `snap_2d_transforms_to_pixel=true`) altında doğrulandı.

**Linter gerileme giderimi (v1.24 cila):** [linter.md](../linter.md) bulgularındaki iki yeni gerileme (`G5-STRAY` 52/77 ince hat kopması ve `G7-FEET` 3 `dash` tabanı) hiçbir kriter gevşetilmeden, renkler toplu değiştirilmeden, yüz/göz/yaka ve büyü efektleri (`soul_cast[01]`) bozulmadan doğrudan `bake_noroi_n2.py` doku derleyicisinde giderildi.

| Ölçüt | Önce (İlk `.ctex` Derleme) | Sonra (Cila Sonrası `.ctex`) | Durum |
| --- | --- | --- | --- |
| **Baş oranı (nötr `idle 00`)** | `7,00` baş (`171,77 / 24,54 px`) | **`7,00` baş** (`171,77 / 24,54 px`, değişmedi) | PASS |
| **Saçsız nötr boy** | `72,01` mantıksal px | **`72,01` mantıksal px** (gövde `1,000×`) | PASS |
| **Ayak pivotu (`48, 92`)** | Sabit (`y_bot = 219` / `0 px` kayma) | **Sabit (`y_bot = 219` / `0 px` kayma)** | PASS |
| **Linter `G5-STRAY` (`77` `.ctex`)** | `25/77` PASS (`32,5%`, `52` FAIL) | **`76/77` PASS (`98,7%`, `1` FAIL: `soul_cast[01]` büyü kıvılcımları)** | **+51 PASS** |
| **Gerçek Godot 4.7.2 `1×` kopuk kare** | `52/77` kopuk | **`1/77` kopuk (yalnız `soul_cast[01]` 3 efekt kıvılcımı)** | **PASS** |
| **Dış tekil benek (`exterior_orphans`)** | `73` piksel | **`1` piksel** (yalnız `soul_cast[01]` büyü kıvılcımı) | **-72** |
| **Linter `G7-FEET` (`77` `.ctex`)** | `68/77` PASS (`88,3%`, `dash 00..02 = 90`) | **`71/77` PASS (`92,2%`, `dash 00..02 = 91`)** | **+3 PASS** |
| **Gerçek Godot `1×` `dash` ön/arka bot** | Ön `94`, arka `95` (`1 px` havada) | **Ön `95`, arka `95` (`0 px` kayma)** | **PASS** |
| **`run 07` `1×` boyun boşluğu** | `0` boşluk | **`0` boşluk (`0/77` karede `1×` ve `0,9×`)** | PASS |
| **Kırmızı göz (`1×` ve `0,9×`)** | `75/75` (`%100`) | **`75/75` (`%100`)** | PASS |
| **Yüz / baş bölgesi eklenen piksel** | — | **`0` piksel** (özgün yüz/göz/yaka %100 korundu) | PASS |
| **Yarı saydam piksel (`G1-ALPHA`)** | `0` (`77/77` PASS) | **`0` (`77/77` PASS)** | PASS |
| **Gövde titremesi (`G9-CANON`)** | `77/77` PASS | **`77/77` PASS** (`max jitter = 1,00`) | PASS |

---

## 2. `96×96` Nearest İnce Hat Koruma & `dash` Taban Düzeltmesi

### 2.1 `G5-STRAY` (`25/77 → 76/77` PASS) — Minimal `0-1 BFS` İnce Hat Köprüsü
- **Kök neden:** `229×229` kaynakta `76/77` kare tek parça bağlıdır (`src_det=0`, yalnız `soul_cast[01]` karesinde el önünde 5 bağımsız kırmızı büyü kıvılcımı vardır). Ancak `229 → 96` (`2,385×` adım) `NEAREST` örneklemesi (hem `character_slop_linter.py` hem de gerçek Godot `1×` `640×360` `GL_NEAREST`) 1–2 px inceliğindeki saç tutamı (`idle 10` ahoge), pelerin yırtık uçları (`idle 08`, `carry_run 00`) ve kılıç kesik izinin (`attack 02`) orta piksellerini atlayarak `51` karede gerçek bağlı uçları 1–2 px koparıyordu.
- **Düzeltme (`preserve_nearest_thin_lines`):**
  1. Yalnızca `229×229` ana gövde bileşenine (`main229`) zaten 8-komşulukla bağlı olup `96×96` nearest kafesinde kopan bileşenleri hedefler; `229×229`'da gerçek bağımsız olan büyü efektlerine (`soul_cast[01]`) **hiç dokunmaz**.
  2. Mantıksal `96×96` kafesinde, yalnızca gerçek `229×229` ince hattın geçtiği hücrelerle kısıtlı **minimal `0-1 BFS`** çalıştırarak en az sayıda eksik örnek merkezini (`S[gy], S[gx]`) belirler.
  3. `229/96 < 3` olduğundan her hedef örnek merkezi gerçek ince hatta Chebyshev mesafesi `≤ 1` (doğrudan 8-komşu) uzaklıktadır; doğrudan komşu hat piksellerinin medyan parlaklıktaki mevcut rengini kopyalar (**sıfır yeni renk**, `max ΔE` `43,3802 → 43,3802` sabit).
  4. `S[gy] ≤ orig_ymax` korumasıyla taban çizgisi asla aşağı kaymaz; yüz/baş bölgesine **`0`** piksel eklenmiştir.
  5. Tüm `77` karede toplam yalnızca **`96` piksel** (kare başı ortalama `1,25` px; en fazla `attack[02]` `8` px) desteklendi; `2×` (`229×229`) detay ve silüet görsel olarak korunmuştur.

### 2.2 `G7-FEET` (`68/77 → 71/77` PASS) — `dash[00..02]` Ön Bot Tabanı Doğrulaması ve Düzeltmesi
- **Doğrulama:** `dash[00..02]` karelerinde arka bot `y229 = 219` (`y96 = 91`, `x96 = 21..25`) zemin çizgisine tam basarken, öne uzanan atılma (lunge) botunun düz tabanı `y229 = 217`'de duruyordu — yani `y96 = 91` örnek satırından (`y229 = 218`) tam `1` kaynak piksel yukarıdaydı. Bu nedenle gerçek Godot `1×` ve linter `96×96` çıktısında ön bot `y = 90`'da (`1` mantıksal px) havada kalıyordu (eski `HEAD` `dash[00..02]` `feet_row = 91`, `attack[00..01]` ön bot `y229 = 218`).
- **Düzeltme (`ground_dash_front_boot`):** `dash[00..02]` ön botunun düz dikey konç kesitinden (`y = 206..218`, `x = 155..179`) alt bot kısmı tam **`1` kaynak piksel** aşağı kaydırılarak ön taban `y229 = 218` (`y96 = 91`) hattına oturtuldu. Botun topuk/kemer/taban kalınlığı ve arka bot (`y = 219`) ile `1 px` 3/4 derinlik farkı birebir korundu; gerçek Godot `1×` ön/arka bot `95/95` hizasına geldi ve `dash[00..02]` tamamı `G7-FEET PASS` oldu (`run[03,07]`, `carry_run[03,06,07]` havada koşu adımları ve `death[03]` yüzüstü kare baseline'dan gelen değişmemiş mevcut kayıtlardır).

---

## 3. Gate A (`character_slop_linter.py`) Önce / Sonra Karşılaştırması (Noroi · 77 `.ctex`)

| Gate | Eski 73 PNG Baseline | Önce (İlk 77 `.ctex`) | Sonra (Cila Sonrası 77 `.ctex`) | Δ (Önce → Sonra) |
| --- | ---: | ---: | ---: | ---: |
| `G1-ALPHA` | `73/73` (`100,0%`) | `77/77` (`100,0%`) | **`77/77` (`100,0%`)** | `0` |
| `G2-COLORS` | `0/73` (`0,0%`) | `2/77` (`2,6%`) | **`2/77` (`2,6%`)** | `0` |
| `G3-DELTAE` | `0/73` (`0,0%`) | `0/77` (`0,0%`) | **`0/77` (`0,0%`)** | `0` (`max ΔE 43,38` sabit) |
| `G4-NEON` | `72/73` (`98,6%`) | `75/77` (`97,4%`) | **`75/77` (`97,4%`)** | `0` (`soul_cast[01,02]` VFX korundu) |
| `G5-STRAY` | `67/73` (`91,8%`) | `25/77` (`32,5%`) | **`76/77` (`98,7%`)** | **`+51`** *(yalnız `soul_cast[01]` VFX)* |
| `G6-ORPHAN` | `0/73` (`0,0%`) | `0/77` (`0,0%`) | **`0/77` (`0,0%`)** | `0` *(dış benek `73 → 1`, iç benek `0,2619 → 0,2617`)* |
| `G7-FEET` | `67/73` (`91,8%`) | `68/77` (`88,3%`) | **`71/77` (`92,2%`)** | **`+3`** *(`dash[00..02]` `90 → 91`)* |
| `G8-SCALE` | `41/73` (`56,2%`) | `32/77` (`41,6%`) | **`32/77` (`41,6%`)** | `0` |
| `G9-CANON` | `73/73` (`100,0%`) | `77/77` (`100,0%`) | **`77/77` (`100,0%`)** | `0` |

---

## 4. Tüm 14 Animasyon Ölçüm Tablosu (Gerçek `noroi.tres` → Godot 4.7.2)

| Klip | Kare / FPS | Köprü px (`229`) | Kaynak `y` (`229`) | `1×` Göz | `0,9×` Göz | `1×` Boyun Boşluğu | `1×` `y_bot` | `1×` `sum\|dy\|` / `max\|dy\|` | `0,9×` `sum\|dy\|` / `max\|dy\|` |
| --- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `idle` | 16 / 9.0 | `24` | `38..219` | **16/16** | **16/16** | **0** | `95..95` | `2` / `1` | `2` / `1` |
| `run` | 8 / 14.0 | `6` | `38..219` | **8/8** | **8/8** | **0** | `88..95` | `8` / `2` | `7` / `2` |
| `jump` | 3 / 12.0 | `2` | `42..219` | **3/3** | **3/3** | **0** | `82..95` | `9` / `7` | `7` / `6` |
| `fall` | 3 / 12.0 | `2` | `38..217` | **3/3** | **3/3** | **0** | `81..94` | `6` / `5` | `5` / `4` |
| `land` | 3 / 12.0 | `2` | `50..219` | **3/3** | **3/3** | **0** | `95..95` | `31` / `16` | `27` / `14` |
| `attack` | 6 / 16.0 | `15` | `33..219` | **6/6** | **6/6** | **0** | `95..95` | `23` / `13` | `20` / `12` |
| `dash` | 3 / 16.0 | `3` | `97..219` | **3/3** | **3/3** | **0** | `95..95` *(ön=95)* | `1` / `1` | `1` / `1` |
| `hurt` | 2 / 10.0 | `4` | `41..219` | **2/2** | **2/2** | **0** | `95..95` | `1` / `1` | `0` / `0` |
| `death` | 5 / 10.0 | `4` | `40..219` | **3/3** *(2 yüzüstü)* | **3/3** | **0** | `95..95` | `53` / `23` | `49` / `21` |
| `soul_cast` | 4 / 12.0 | `3` | `41..219` | **4/4** | **4/4** | **0** | `95..95` | `2` / `1` | `2` / `1` |
| `interact` | 4 / 12.0 | `3` | `40..219` | **4/4** | **4/4** | **0** | `95..95` | `1` / `1` | `1` / `1` |
| `push` | 4 / 8.0 | `4` | `56..219` | **4/4** | **4/4** | **0** | `95..95` | `0` / `0` | `0` / `0` |
| `carry_idle` | 8 / 10.0 | `9` | `46..219` | **8/8** | **8/8** | **0** | `95..95` | `4` / `1` | `2` / `1` |
| `carry_run` | 8 / 12.0 | `15` | `43..219` | **8/8** | **8/8** | **0** | `91..95` | `8` / `2` | `7` / `2` |
| **Toplam** | **77 kare** | **`96` px** | `0` yarı-saydam | **75/75 (%100)** | **75/75 (%100)** | **0/77** | **0 px kayma** | — | — |

---

## 5. Güncellenen Dosyalar ve Doğrulama Sonuçları

- **Güncellenen üretim dosyaları:**
  - `assets/characters/noroi_motion/<klip>/<NN>.ctex` (77 kayıpsız WebP `.ctex`, `229×229` → `96×96` mantıksal; toplam `409.058` bayt)
  - `assets/characters/noroi_motion/idle/00.png` ve `assets/props/body_echo.png` piksel-birebir korundu (`0` değişiklik)
  - `docs/qa/v124/proportions/production/noroi/` (`bake_noroi_n2.py`, `metrics.json`, `rapor.md`, 4 QA PNG)
- **Doğrulama komutları (izole `/tmp/trr_*`, Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `python3 -m unittest scripts/dev/test_character_slop_linter.py -v` → **9/9 OK**
  - `python3 scripts/dev/character_slop_linter.py --character noroi --json` → `77` `.ctex` kare, **`G5-STRAY=76/77`**, **`G7-FEET=71/77`**, **`G1-ALPHA=77/77`**, **`G9-CANON=77/77`**
  - İzole `godot --headless --import` → `exit 0`
  - İzole `audio_probe.gd` → `p2 fails=0` (`exit 0`)
  - İzole `door_audit.gd` → `failures=0` (`exit 0`)
  - İzole `thematic_canon_audit.gd` → `failures=0` (`exit 0`)
  - İzole Android `--export-pack "Android"` (`.pck` + `.zip`):
    - `GDPC v4` (`1442` girdi): **`77/77` Noroi `.ctex`**, `missing=0`, `extra=0`, **`hash_mismatch=0`** (SHA-256 birebir)
    - `.zip` (`1442` girdi): **`77/77` Noroi `.ctex`** (`409.058` bayt), `idle/00.ctex` `GST2 v1` `96×96`, `noroi.tres.remap` / `idle/00.png.import` / `body_echo.png.import` mevcut, `hash_mismatch=0`
  - Oyun içi çekim: `bash docs/qa/v124/proportions/production/capture/run_capture.sh /tmp/trr_noroi_polished`
