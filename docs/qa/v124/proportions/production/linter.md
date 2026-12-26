# Character Slop Linter (Gate A) · `.ctex` Desteği ve Önce/Sonra Karşılaştırması (v1.24)

## 1. Özet

Noroi üretim varlıklarının `229×229` kayıpsız WebP → mantıksal `96×96` `.ctex` (`CompressedTexture2D` / `GST2`) biçimine geçmesiyle [scripts/dev/character_slop_linter.py](../../../../../scripts/dev/character_slop_linter.py) yalnızca uyumluluk/galeri dosyası olan `assets/characters/noroi_motion/idle/00.png` (1 kare) dosyasını tarayabilir durumdaydı.

Araç ve doğrulama testleri güncellendi; **hiçbir Gate A kuralı veya eşiği gevşetilmedi** (`data/meta/character_palettes.json` değişmedi):

- **Kanıtlı 77 Noroi `.ctex` karesi:** Varsayılan `--character all` ve `--character noroi` çalıştırmaları `assets/characters/noroi.tres` (`SpriteFrames`) üzerinden 14 animasyonun tamamını (**77 `.ctex` karesi**, `idle=16`) okur; `GST2` başlığını ve gömülü WebP/PNG yükünü doğrulayıp `Image.NEAREST` ile mantıksal `96×96` çözünürlüğe örnekler.
- **Galeri PNG çift sayımı yok:** `assets/characters/noroi_motion/idle/00.png` varsayılan `noroi.tres` akışında ve `--input assets/characters/noroi_motion` dizin taramasında atlanır (`.ctex` bulunan klip klasörlerinde yalnızca `.ctex` okunur); Noroi toplamı tam **77** karedir.
- **Kaynak PNG aday desteği korundu:** Tekil `96×96` / `104×128` PNG adayları, yatay PNG şeritleri, `keeper_sheet.png` ve salt-PNG dizin ağaçları (ör. `clean_noroi_sprites.py`) aynı sözleşmeyle çalışmaya devam eder; ayrıca tekil `.ctex` ve `.tres` girdileri de desteklenir.
- **Eksik/bozuk kare reddi (exit `2`):** `noroi.tres` içinde eksik kanonik klip, geçersiz/boş (`null`) doku slotu, diskte eksik `.ctex` (yanında `00.png` dursa dahi), klip dizininde kesintili/eksik kare indeksi veya bozuk `GST2`/WebP/PNG yükü (yanlış magic, sürüm, biçim, kesik/fazla bayt, fiziksel/mantıksal boyut uyumsuzluğu) anında `exit 2` ile reddedilir.

### Değiştirilen / Eklenen Dosyalar

- [scripts/dev/character_slop_linter.py](../../../../../scripts/dev/character_slop_linter.py)
- [scripts/dev/test_character_slop_linter.py](../../../../../scripts/dev/test_character_slop_linter.py) (9 birim testi: **9/9 PASS**)
- [docs/qa/v124/proportions/production/linter.md](linter.md)

---

## 2. Çalıştırma ve Baseline Karşılaştırması

- **Önce (Baseline):** `/tmp/trr_char_baseline_hq5A/before.json` — `142` kare (`69` Shilda PNG + `73` Noroi eski PNG, `idle=12`)
- **Sonra (Güncel):** `python3 scripts/dev/character_slop_linter.py --character all --json` — `146` kare (`69` Shilda PNG + `77` Noroi `.ctex` mantıksal nearest `96×96`, `idle=16`; `exit=1`)

### 2.1 Genel Toplam (Tüm Karakterler · `142 → 146` kare)

| Gate | Önce PASS / FAIL (`142`) | Sonra PASS / FAIL (`146`) | Δ PASS | Δ FAIL |
| --- | ---: | ---: | ---: | ---: |
| `G1-ALPHA` | `142` / `0` (`100,0%`) | `146` / `0` (`100,0%`) | `+4` | `0` |
| `G2-COLORS` | `0` / `142` (`0,0%`) | `2` / `144` (`1,4%`) | `+2` | `+2` |
| `G3-DELTAE` | `0` / `142` (`0,0%`) | `0` / `146` (`0,0%`) | `0` | `+4` |
| `G4-NEON` | `141` / `1` (`99,3%`) | `144` / `2` (`98,6%`) | `+3` | `+1` |
| `G5-STRAY` | `105` / `37` (`73,9%`) | `68` / `78` (`46,6%`) | `-37` | `+41` |
| `G6-ORPHAN` | `0` / `142` (`0,0%`) | `0` / `146` (`0,0%`) | `0` | `+4` |
| `G7-FEET` | `131` / `11` (`92,3%`) | `133` / `13` (`91,1%`) | `+2` | `+2` |
| `G8-SCALE` | `87` / `55` (`61,3%`) | `78` / `68` (`53,4%`) | `-9` | `+13` |
| `G9-CANON` | `140` / `2` (`98,6%`) | `145` / `1` (`99,3%`) | `+5` | `-1` |
| **Kare Özeti** | **`0` PASS / `142` FAIL** | **`0` PASS / `146` FAIL** | **`0`** | **`+4`** |

---

### 2.2 Shilda (`keeper_sheet.png` · `69 → 69` kare)

| Gate | Önce PASS / FAIL | Sonra PASS / FAIL | Δ PASS | Δ FAIL | Not |
| --- | ---: | ---: | ---: | ---: | --- |
| `G1-ALPHA` | `69` / `0` (`100,0%`) | `69` / `0` (`100,0%`) | `0` | `0` | `0` yarı saydam piksel |
| `G2-COLORS` | `0` / `69` (`0,0%`) | `0` / `69` (`0,0%`) | `0` | `0` | Sayfa `56` renk (sınır `28`) |
| `G3-DELTAE` | `0` / `69` (`0,0%`) | `0` / `69` (`0,0%`) | `0` | `0` | `max ΔE = 24,33` |
| `G4-NEON` | `69` / `0` (`100,0%`) | `69` / `0` (`100,0%`) | `0` | `0` | `max neon = 0,0000` |
| `G5-STRAY` | `38` / `31` (`55,1%`) | `43` / `26` (`62,3%`) | **`+5`** | **`-5`** | `human_idle[01, 02, 04, 05, 07]` FAIL → PASS |
| `G6-ORPHAN` | `0` / `69` (`0,0%`) | `0` / `69` (`0,0%`) | `0` | `0` | Ortalama benek `0,2985 → 0,2651` (sınır `0,020`) |
| `G7-FEET` | `64` / `5` (`92,8%`) | `65` / `4` (`94,2%`) | **`+1`** | **`-1`** | `human_idle[02]` FAIL → PASS (`121 → 122`) |
| `G8-SCALE` | `46` / `23` (`66,7%`) | `46` / `23` (`66,7%`) | `0` | `0` | Boy ihlali `7 → 6`; `human_idle` `K1=15` (`[17, 19]` dışında) |
| `G9-CANON` | `67` / `2` (`97,1%`) | `68` / `1` (`98,6%`) | **`+1`** | **`-1`** | `human_idle[04]` FAIL → PASS (`above=0`) |

Shilda tarafında değişen tüm kareler `human_idle` klibindedir (`[01, 02, 04, 05, 07]`); hiçbir gate'te gerileme yoktur.

---

### 2.3 Noroi (`noroi.tres` · `73 PNG → 77 .ctex`, mantıksal nearest `96×96`)

| Gate | Önce PASS / FAIL (`73`) | Sonra PASS / FAIL (`77`) | Δ PASS | Δ FAIL | Temel Neden |
| --- | ---: | ---: | ---: | ---: | --- |
| `G1-ALPHA` | `73` / `0` (`100,0%`) | `77` / `0` (`100,0%`) | **`+4`** | `0` | Tüm 77 `.ctex` karesinde `0` yarı saydam piksel |
| `G2-COLORS` | `0` / `73` (`0,0%`) | `2` / `75` (`2,6%`) | **`+2`** | `+2` | Renk sayısı dramatik düştü (`848–2061` → `20–62`/kare, `2760–9624` → `27–105`/klip); `jump[00, 01]` PASS |
| `G3-DELTAE` | `0` / `73` (`0,0%`) | `0` / `77` (`0,0%`) | `0` | `+4` | `max ΔE = 48,25 → 43,38` (hâlâ kilitli 13-renk palet dışında) |
| `G4-NEON` | `72` / `1` (`98,6%`) | `75` / `2` (`97,4%`) | `+3` | `+1` | `soul_cast[01]` (`0,0198`) ve `soul_cast[02]` (`0,1070`) > `0,015` eşiği |
| `G5-STRAY` | `67` / `6` (`91,8%`) | `25` / `52` (`32,5%`) | **`-42`** | **`+46`** | `229×229` kaynakta yalnızca `1/77` kare kopuk; `229→96` (`2,385×`) `NEAREST` örnekleme ince saç/pelerin uçlarını `52/77` karede 1 px koparıyor |
| `G6-ORPHAN` | `0` / `73` (`0,0%`) | `0` / `77` (`0,0%`) | `0` | `+4` | Ortalama iç benek `0,6214 → 0,2619` (−57,9%), ancak hâlâ `0,020` üzerinde |
| `G7-FEET` | `67` / `6` (`91,8%`) | `68` / `9` (`88,3%`) | `+1` | `+3` | `idle 16/16` tam `feet=91`; yeni `+3` FAIL `dash[00..02]` (`feet=90`, `229→96` nearest yuvarlaması) + mevcut `run[03,07]`, `carry_run[03,06,07]`, `death[03]` |
| `G8-SCALE` | `41` / `32` (`56,2%`) | `32` / `45` (`41,6%`) | `-9` | `+13` | `idle` boyu `78 → 73..75` ile `[72, 76]` içine girdi, genişlik ihlali `1 → 0`; ancak `idle`/`carry_idle` 7-baş `K1` (`9..24`) eski `[19, 20]` aralığının dışında ve `carry_run` (`66..71`) boy alt sınırının (`72`) altında |
| `G9-CANON` | `73` / `0` (`100,0%`) | `77` / `0` (`100,0%`) | **`+4`** | `0` | `idle` ve `carry_idle` yatay gövde titremesi `≤ 1,0` (tam PASS) |

#### Noroi Klip Bazlı Özet (`Önce → Sonra`)

| Klip | Kare (`Ö→S`) | Maks Renk / Klip (`Ö→S`) | Boy (`96`) | `K1` (`96`) | `feet_row` | Gate FAIL Değişimi |
| --- | :---: | :---: | :---: | :---: | :---: | --- |
| `attack` | `6 → 6` | `1596/6398 → 51/88` | `63..72` | `9..26` | `91` | `G5: 2→4` |
| `carry_idle` | `8 → 8` | `1467/7404 → 24/60` | `69..72` | `9..15` | `91` | `G5: 1→7` |
| `carry_run` | `8 → 8` | `1496/7626 → 40/45` | `66..71` | `11..26` | `85, 88, 89, 91` | `G5: 1→5`, `G8: 1→8` |
| `dash` | `3 → 3` | `1287/3231 → 34/36` | `43..43` | `10..11` | `90` | `G5: 1→2`, `G7: 0→3` |
| `death` | `5 → 5` | `1512/4935 → 44/90` | `21..73` | `10..22` | `90, 91` | `G5: 0→3` |
| `fall` | `3 → 3` | `1326/3521 → 60/64` | `55..72` | `9..13` | `77, 82, 90` | `G5: 0→2` |
| `hurt` | `2 → 2` | `1518/2760 → 47/48` | `71..72` | `11..11` | `91` | `G5: 0→2`, `G8: 0→1` |
| `idle` | `12 → 16` | `1467/9624 → 41/42` | `73..75` | `12..24` | `91` | `+4` kare: `G2/G3/G6/G8: 12→16`, `G5: 0→12` |
| `interact` | `4 → 4` | `1584/5012 → 52/81` | `72..73` | `13..14` | `91` | `G5: 0→2`, `G8: 1→0` |
| `jump` | `3 → 3` | `1302/3451 → 25/27` | `56..63` | `13..20` | `76, 85, 91` | `G2: 3→1`, `G5: 0→1` |
| `land` | `3 → 3` | `1449/3691 → 62/64` | `53..68` | `12..24` | `91` | `G5: 0→2` |
| `push` | `4 → 4` | `1388/3742 → 46/81` | `60..62` | `23..25` | `91` | `G5: 0→3` |
| `run` | `8 → 8` | `1493/7778 → 60/105` | `67..74` | `12..24` | `84, 86, 91` | `G5: 0→4`, `G8: 1→3` |
| `soul_cast` | `4 → 4` | `2061/5876 → 41/76` | `72..73` | `9..13` | `91` | `G4: 1→2`, `G5: 1→3` |

---

## 3. Doğrulama Komutları

- `python3 -m unittest scripts/dev/test_character_slop_linter.py -v` → **9/9 OK**
  - Varsayılan `--character all --json`: `69` Shilda + `77` Noroi `.ctex` = `146` kare (`idle/00.png` çift sayılmıyor)
  - `--character noroi --input assets/characters/noroi_motion --json`: varsayılanla birebir aynı `77` kare
  - `decode_ctex(idle/00.ctex)` mantıksal nearest `96×96` çıktısı `idle/00.png` ile piksel-birebir eşit
  - Kaynak PNG adayları (`96×96`, `104×128`, yatay şerit, salt-PNG dizin) ve tekil `.ctex` desteği çalışıyor
  - Eksik `.ctex` (yanında `00.png` varken dahi), kesintili kare indeksi, `null` `.tres` doku slotu, eksik kanonik klip ve 11 farklı bozuk `.ctex`/PNG durumu `exit 2` ile reddediliyor
- `python3 scripts/dev/character_slop_linter.py --character all --json` → `total=146`, `failed=146`, `exit=1`
