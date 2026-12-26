# İnsan Shilda · Gerçek Sprite Baş Oranı Testi (v1.24.0)

[Godot karşılaştırmasını 1× aç](shilda_real.png)

Bu test, [godot_olcek.md](../godot_olcek.md) içindeki şematik alt sırayı gerçek `assets/characters/keeper.tres` → `human_idle` (`kare 00`, `104 × 128`) sprite’ı ile Godot 4.7.2 `Sprite2D` üzerinde tamamlar. **Başlangıç adayı olarak `7,5 baş` (`~87 px` anatomik) korunabilir; `7 baş` yüz/saç geçişinde daha güvenli, `8 baş` ise `640 × 360`’ta sol gözü kaybettiği için zayıf kalır.** Hiçbir oran için optimum kilidi ilan edilmez; kesin seçim yeniden çizim ve hareket testine bağlıdır.

## 1. Anatomik Ölçümler ve Aynı Zemin Ölçeği

- **Noroi N2 (`7 baş` adayı):** `229 × 229` tuvalde saçsız kafatası `y ≈ 51`, çene `y ≈ 73`, taban `y = 220`, boyun pivotu `(115, 75)`, baş çarpanı `145/130 ≈ 1,1154` (`+%11,5`). Saçsız mantıksal boy: `(169 + 24 × 0,1154) × 96 / 229 = 72,01 px` (`≈ 72 px`), baş `≈ 10,3 px`.
- **İnsan Shilda (`keeper.tres` `human_idle` kare 0, `Rect2(0, 1024, 104, 128)`):**
  - Asa ucu `y = 35`, saç tepesi `y = 36`, **saç hariç kafatası tepesi `y ≈ 38`** (`~2 px` üst saç kalınlığı), göz çizgisi `y = 45–46`, **çene altı `y ≈ 51`** (`h₀ ≈ 13 px`), boyun pivotu `(58,5, 52)`.
  - **Taban `y = 123`** (oyun zemin çizgisi `64 + 59`; en alt piksel `y = 122` sol etek ucunda, gövde altı ana etek kenarı `y = 121` → taban `122`).
  - **Özgün (`1×`) oran:** `123 − 38 = 85 px` saçsız boy (`y = 122` alınırsa `84 px`), yani **`~6,5 baş`** (`85 / 13 ≈ 6,54`).
- **Aynı zemin hedefi (`216 / 179 ≈ 1,2067`):** `72,01 × 216 / 179 = 86,89 px` (`≈ 87 px` anatomik). Karşılaştırmada `Özgün 1×` ham (`85 px`) bırakıldı; `7 / 7,5 / 8 baş` sütunlarında toplam saçsız boy `86,89 px`’te sabitlenip baş boyun pivotunda ölçeklendi:

| Sütun | Gövde ölçeği (`b`) | Baş ölçeği (`s`) | Gövdeye göre baş | Baş (`h`) | Saçsız boy |
| --- | --- | --- | --- | --- | --- |
| **Özgün `1×` (`~6,5 baş`)** | `1,000` | `1,000` | `%0,0` | `13,0 px` | `85,0 px` |
| **`7 baş`** | `1,036` | `0,955` | `-%7,8` | `12,4 px` | `86,9 px` |
| **`7,5 baş`** | `1,048` | `0,891` | `-%15,0` | `11,6 px` | `86,9 px` |
| **`8 baş`** | `1,059` | `0,836` | `-%21,1` | `10,9 px` | `86,9 px` |

## 2. Gözlem: Saç, Asa ve Kırmızı Göz

- **Asa karışma riski:** Göz hizasında (`y = 45`) sağ saç ucu `x = 65`, asa sol ucu `x = 69`; arada yalnızca **`3 px`** boşluk var (`x = 66–68` boş). `x < 67` kesimi olmadan asa başı baş maskesine girip gövdeden kopar. `x < 67` ile baş küçüldükçe boşluk açılır (`1×`’ta `3 → 4 / 5 / 6 px`), çarpışma oluşmaz; ancak başı büyüten bir denemede bu `3 px` aralık hızla kapanır.
- **Saç ve gül sürekliliği:** Uzun saç kütlesi sol taraftaki kırmızı gülün (`x = 43–53, y = 37–50`) altından omuza kesintisiz iner; sağ yanakta da `y = 44–58` arası ince bir saç tutamı bulunur. Baş boyun pivotunda küçültüldüğünde gül altı saç birleşiminde **`7 baş`ta `~1 px`**, **`7,5 baş`ta `~2 px`**, **`8 baş`ta `~3 px`** içe basamak oluşur. Bu nedenle üretimde başı çalışma zamanında ölçeklemek yerine saç ve gül kütlesiyle birlikte yeniden çizim gerekir.
- **Kırmızı göz okunurluğu (`640 × 360` `1×` ve `0,9×`):** Gerçek `human_idle` sprite’ında gözler parlak kırmızı değil, `1–2 px` koyu bordo/kızıldır (sol göz `x = 58, y = 45` `#562130`; sağ göz `x = 62, y = 46` `#873549`).
  - **`1×` (`640 × 360`, alt sıra `1× → 5×`):** Özgün, `7 baş` ve `7,5 baş`ta her iki göz pikseli de korunur. **`8 baş`ta sol göz (`#562130`) örneklemede tamamen kaybolur**; yüz tek gözlü soluk bir lekeye döner.
  - **`0,9×` (geniş salon):** Kesirli küçültmede `1 px` koyu göz faz bağımlıdır (`8 baş`ta sol göz yine kayıp, `7 baş`ta bu fazda her iki göz de düşebilir). Yeniden çizimde göz kontrastı `1–2 px` korunarak netleştirilmelidir.

## 3. Tekrar ve Sınırlar

- Godot 4.7.2, GL Compatibility, `TEXTURE_FILTER_NEAREST`, piksel hizalama (`snap_2d_transforms_to_pixel`). Geçici proje: `bash /tmp/trr_shilda_real/run.sh`.
- Kaynaklar: `assets/characters/keeper.tres` (`Atlas_70`), `assets/characters/keeper_sheet.png` ve N2 `idle/00.png` (`docs/qa/v124/proportions/noroi/rapor.md` yolu). Kaynak varlıklar ve oyun dosyaları değiştirilmedi.
- Sınırlar: `104 × 128` çözünürlükte kafatası/çene tahmininde `±1 px` fark özgün oranı `~0,5` baş kaydırır (`12 px` alınırsa `~7,0 baş`). `b = 1,036–1,059` kesirli gövde ölçeği yalnız statik boy sabitleme içindir; animasyon, oda ışığı ve fiziksel telefon ekranı denenmemiştir.
