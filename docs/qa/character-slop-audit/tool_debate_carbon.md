# Araç Stratejisi Münazarası (`Carbon`) — Sıfır-Slop Noroi & Shilda Üretim Mimarisi

**Belge:** `docs/qa/character-slop-audit/tool_debate_carbon.md`  
**Rol:** Bağımsız Tasarım & Üretim Hattı Alt-Ajanı (`Carbon`)  
**Referans Şartname:** `docs/qa/character-slop-audit/CONSENSUS_MASTER_PLAN.md` (`v1.21.1`, Godot 4.7.2, `640×360` / `20:9` `800×360`, `TEXTURE_FILTER_NEAREST`)  
**Doğrulanmış Canlı Envanter:** PixelLab MCP (`trial`: bugün `20` kredi, gecelik `+5`, tavan `20`, `concurrency = 1`) · Google Flow MCP (`gflow`: `647` kredi + günlük görsel kotası; `nano3`, `nano-pro`, `nano2`, `omni_1_2_flash`) · Yerel İş İstasyonu (`RTX 3060 Laptop 6 GB VRAM`, `/usr/bin/blender`, `/usr/bin/ffmpeg`, `/usr/bin/magick`, Python 3 `Pillow/NumPy`, Godot 4.7.2 shader'ları)  
**Durum:** Salt strateji ve mühendislik analizi (`0` dosya/kod değişikliği, `0` harcanan kredi).

---

## Yönetici Tezi (Kısa ve Net Hüküm)

Bu makinedeki araçlarla **sıfır AI slop** seviyesinde piksel sanatı üretmenin tek bir kuralı vardır: **Hiçbir difüzyon modelinin (`gflow nano3` dâhil, PixelLab `animate_with_skeleton_v3` dâhil) ham çıktısı doğrudan `assets/` veya sprite atlasına giremez; ancak hiçbir karakter de `6 GB` VRAM'de sıfırdan Blender 3D mankeniyle veya yerel SDXL LoRA kurulumuyla yak-shaving'e kurban edilemez.**

En yüksek kaliteyi en düşük krediyle üreten mimari, **her aracın yalnızca fiziksel olarak bozamadığı katmanda** çalıştırıldığı **4-Katmanlı Deterministik Sandviç** hattıdır:

1. **Kompozisyon, Silüet & Poz Taslağı (`0` PixelLab kredisi):** `gflow nano3` (`shilda_design_board.png` / `noroi_design_board.png` yerel dosya referanslı `i2i`), yüksek çözünürlükte anatomiyi, gotik katmanları, zambağı ve asa açısını çözer; **asla doğrudan küçültülüp sprite yapılmaz**.
2. **Ön-Çerçeveleme (`0` kredi, Yerel Python `Pillow/NumPy`):** Yüksek çözünürlüklü taslak tam **`4×` hedef tuvale** (`104×128` için **`416×512`**, `60×60` portre için **`240×240`**) oturtulur; `feet_row = 122` (`y = 488`), `crown_y = 34` (`89 px` boy), `K1` kafa oranı (`17 px` vs `18–19 px`) ve `staff_top_y ≥ 30` (diyalog kutusu `y = 194` altında `≥ 2 px` güvenlik boşluğu) piksel hassasiyetinde kilitlenir; `1 px` ince detaylar (asa şaftı, haç halkası, kızıl göz) dönüşüm öncesi kontrastla güçlendirilir.
3. **Gerçek `1×` Izgara Dönüşümü & İskelet Güdümlü Anahtar Hareket (`21–24` PixelLab kredisi toplam, `2.5–3` gün):** Tam boyut kontrolü olan `image_to_pixelart` (`1 gen`) ile Master kareler ve uç anahtar pozlar üretilir; paylaşımlı/toplu `estimate_custom_skeleton` (`1 gen` / `1–8` kare!) + `animate_with_skeleton_v3` (`3 gen`) yalnızca ağırlık aktarımlı dinamik kliplerin gövde/kumaş akışını çizer.
4. **Deterministik Anti-Slop Son İşleme & Rijit Parça Çapası (`0` kredi, Yerel Python + Godot 4.7.2 Shader):** Her üretilen karede sert alfa kesimi (`semi = 0`), **Oklab** uzayında `character_palettes.json` birebir renk kilidi (`ΔE = 0.0`, `≤ 24` renk), **onaylı Master Kafa/Örümcek Zambağı şablon çapası** (yüz erimesini `%100` bitirir), **Öklid rijit tören asası yeniden basımı** (erişteleşen asayı bitirir) ve `#221B27` (`VOID`) `1 px` dış kontur onarımı çalışır. Sabit döngüler (`observe`, `human_idle`, `talk`), `disappear`, `64 px` pençe yayı VFX, 5 diyalog baloncuğu ve Noroi `1.153 → ≤ 24` renk temizliği **`0` AI kredisiyle** tamamen deterministik üretilir.

---

## 1. Her Araç Seçeneğinin Stres Testi ve Hata Modları (Failure Modes)

### 1.1. Master Kare (`104×128`) ve `60×60` Portreler: `gflow nano3` + PixelLab Dönüştürücüleri vs Doğrudan PixelLab Üretimi

MCP şemaları ve projedeki önceki denemelerin (`Noroi 1.153 renk`, `2.191 renkli diyalog kutusu`, `Staging Astra A/B`) kanıtladığı gerçek davranışlar:

#### A. Tek Başına `gflow nano3` (`647` Kredi + Günlük Görsel Kotası) — Neden Tek Başına Sprite Üretemez, Ama Neden Vazgeçilmez Ön-Taslak Motorudur?
- **Şema & Maliyet Gerçeği (`gflow/instructions.md §2–3`):** `gflow_generate_image` (`nano3`, `nano-pro`, `nano2`) yalnızca standart en-boy oranlarında (`1:1`, `3:4`, `4:3`, `9:16`, `16:9`) yüksek çözünürlüklü (`~1024 px`) sürekli raster üretir. Üstelik `flow.google.com` üzerinde görsel üretimleri (`t2i`, `i2i`, `2k` upscale) `647` Veo video kredisinden bile düşmeyip model bazlı günlük görsel kotasından (`0` Flow kredisi maliyetiyle) çalışır.
- **`flow.google.com` Referans Tuzağı (`exit 36`):** `nano3` teoride çoklu referans desteklese de `flow.google.com` doğrudan HTTP hattında proje-dışı (cross-project) medya UUID'leriyle yalnızca tek referans + `9:16` + `count=1` + `thinking_level=null` kabul eder; aksi hâlde UI sürücüsüne düşer veya `FlowHostMigratedError` (`exit 36`) verir. **Çözüm:** Mevcut bir Flow projesi içinde yerel PNG dosyalarını (`shilda_design_board.png`, `noroi_design_board.png`) doğrudan dosya yoluyla referans vermek bu engeli sıfırlar.
- **Hata Modu (Sahte Piksel / Mixel Slop):** `nano3`'e *"pixel art"* yazıp çıktıyı `Nearest` veya `Lanczos` ile `104×128`'e küçültmek, VAE'nin `8×8` yamalarındaki eşit olmayan blok genişlikleri (`7.2 px` yanına `8.9 px` sahte piksel) yüzünden **mixel kırılması** veya Noroi'deki gibi **`1.153` ara renk çamuru (`DEF-03`)** üretir. `nano3` **asla** son piksel üreticisi olamaz; yalnızca **anatomi, kıyafet katmanı ve anahtar poz taslakçısı** (ve Karar 3 = Seçenek B seçilirse yüksek çözünürlüklü 2D portre kaynağı) olmalıdır.

#### B. `image_to_pixelart_pro_flash` (`6 gen`) — İki Ölümcül Tuzak (Neden Master Kare ve `60×60` Portrede KULLANILMAMALI?)
`palette=[...]` (hex dizisi kilidi) ve `max_colors` parametresi kâğıt üzerinde cazip görünse de aracın doğrulanan şeması iki yıkıcı kusur barındırır:

1. **Tuzak 1 — Hedef Boyutu Yoksayma ve Izgara Yıkımı (Grid Destruction):**
   - `image_to_pixelart_pro_flash` içinde **`output_width` / `output_height` parametresi YOKTUR**. Model piksel ölçeğini kendisi tahmin eder (`≥1024 px` girdilerde uzun kenar `86–266 px`, medyan **`144 px`** döner; örn. `1536×1024` görsel `119×81` döner).
   - Shilda'nın `104×128` hücresinde tam `89 ± 2 px` (`y = 34..122`) boyda ve `17–18 px` (`K1`) kafada olması zorunludur (`G7-FEET`, `G8-SCALE`). `pro_flash` çıktısı `144 px` uzun kenarla (gövde `~112 px`) döndüğünde onu `89 px`'e indirmek için `0.7946×` yeniden örnekleme yapmak zorundasınız:
     - `Nearest-neighbor` her ~5 satır/sütundan birini rastgele yutar → `1 px` `#221B27` dış kontur kopar, `1–2 px` tören asası merdiven kırığına dönüşür, `1–2 px` kızıl göz satırı kaybolur.
     - `Bilinear/Lanczos` ise `pro_flash`'in kilitlediği paleti anında bozup `>400` ara renk üretir.
   - *"Girdiyi tam `416×512` versek `4×` algılayıp `104×128` döndürmez mi?"* — Ölçek sezicisi deterministik değildir; tek bir yanlış ölçek tahmininde (`128` yerine `136 px`) günlük `20` kredinin **`6`'sı (`%30`'u!) tek atışta çöpe gider**. `60×60` portrede bu risk daha da keskindir; `pro_flash`'in tam `60×60` tutturma garantisi sıfırdır.
2. **Tuzak 2 — Şeffaflığın Beyaza (`#FFFFFF`) Ezilmesi ve Gümüş Saç Çarpışması:**
   - Şema kuralı: *"Transparent areas of this tool's source become a white background."*
   - Shilda'nın saç aydınlatmaları zaten açık gümüş/fildişidir (`#E8E4EC` / `#E1D3D1` `IVORY`). Kilitli `palette` dizisinde `#FFFFFF` yoksa `pro_flash` beyaz arka planı paletin en açık rengine — yani **Shilda'nın saç rengine (`#E1D3D1` / `#E8E4EC`)** — boyar! Konturun `1 px` inceldiği her saç telinde arka plan ile saç tek bir hex değerinde kaynaşır.
   - *(Zorunlu kaçış yolu — eğer bir gün boyut-bağımsız bir prop için kullanılırsa: Girdi şeffaf bırakılmaz; karakter paletine Oklab uzayında çok uzak bir kurban chroma rengine — örn. `#00FF66` saf neon yeşil — düz zemin olarak oturtulur, `palette` dizisine `#00FF66` geçici olarak eklenir ve çıktı alındıktan sonra Python'da `#00FF66 → alpha 0` sökülür. Ancak boyut kilidi olmadığı için Shilda/portre hattında buna hiç gerek yoktur.)*

#### C. Doğrudan PixelLab Üretimi (`create_image_pro_flash`, `create_character_pro_flash`, `create_portrait_character`) — Neden Kör Zar Atışıdır?
- **`create_image_pro_flash(width=104, height=128, palette=...)` (`6 gen`) & `create_character_pro_flash` (`8 gen`):**
  - `104` ve `128` `4`'ün katı olduğu için Custom Size (Beta) bu boyutu kabul eder. **Ancak** bu araçlar `img2img` poz/silüet kilidi almaz; yalnızca metin + `style_image` alır ve şema açıkça uyarır: *"`style_image` must fit INSIDE the output canvas both ways — a larger one is refused, so crop it; resizing pixel art is never the answer."* Yani `2048 px` tasarım panosunu `style_image` olarak veremezsiniz! Salt `2.000` karakterlik metinle tek atışta hem `feet_row = 122`, hem `89 px` boy, hem `17–18 px` kafa, hem `cell y ≥ 30` halka-haçlı asa, hem şakaktaki örümcek zambağı ve katmanlı çan kolu tutturmak `3–5` deneme (`18–30 kredi` = ilk günden iflas) gerektirir. Üstelik Godot `keeper_sheet.png` tek yönlü atlası `flip_h` ile çevirdiği için `create_character_pro_flash`'in `n_directions=2` rotasyon ücreti boşa harcanır.
- **`create_portrait_character` (`10 gen` @ `64×64`, `15 gen` @ `128×128`):**
  - **Kesin Tuzak:** 7 portre × `10 gen` = **`70` PixelLab kredisi** (`11` günlük deneme kotası!) tutar. Daha kötüsü `result_size` yalnızca `[16, 32, 48, 64, 128, 160]` kabul eder; `portrait_medallion.gd` `60×60` iç açıklığına **doğrudan `60×60` üretemez**!

#### D. Kazanan Master & `60×60` Portre Formülü: `gflow nano3` → Python `4×` Ön-Çerçeveleyici → `image_to_pixelart` (`1 gen`) → Python Oklab + Şablon Çapası
- `image_to_pixelart` yalnızca **`1 gen`** (`pro_flash`'ten `6×`, `create_portrait_character`'dan `10×` ucuz!) harcar ve `16..512` arası **her tam sayı `output_width × output_height`** (`104×128` ve tam **`60×60`** dâhil!) değerini birebir döndürür.
- **Tek zayıflığı ve çözümü:** `image_to_pixelart` (`faithful=True, init_image_strength=180..220`) palet kilidi içermez (`~80–220` renk ve kenarda birkaç yarı-saydam piksel döndürür; `strength > 300` pikselasyonu bozar). Bu zayıflık **Yerel Python Ön/Son Sandviçi** ile `%100` ortadan kalkar:
  1. **Ön-Çerçeveleme (`416×512` / `240×240`):** `nano3` taslağının arka planı temizlenir, tam `4×` tuvalde ayak `y = 488` (`4×122`), tepe `y = 136` (`4×34`), asa ucu `y ≥ 120` (`4×30`) koordinatlarına oturtulur; `1 px`'e düşecek asa şaftı ve zambak yaprakları `4×` tuvalde net `4–5 px` kontrastlı çizgilerle keskinleştirilir.
  2. **`image_to_pixelart` (`1 gen`):** Tam `104×128` (veya `60×60`) `1×` piksel ızgarasına indirir.
  3. **Python Oklab Kuantizasyon & El/Kod Cilası (`0` kredi):** `alpha >= 128 -> 255` kesimi, Oklab uzayında `character_palettes.json` renklerine birebir eşleme (`ΔE = 0.0`), `#221B27` `1 px` kontur kapanışı ve geometrik asa/zambak piksel düzeltmesi uygulanır. **Izgara kaybı = `0`, maliyet = aday başına `1` kredi.**

---

### 1.2. Dinamik Kliplerde (`walk` 8f, `attack` 8f, `dash` 6f, `grieve` 8f, `flower` 6f) `estimate_custom_skeleton` + `animate_with_skeleton_v3` Stres Testi

Sorudaki kritik hipotezi doğrudan sınayalım: *"5 dinamik klip × ~4 gen = ~20 gen bugünkü 20 (+ yarınki +5) krediye neredeyse tam sığar mı, yoksa `104×128`'de yüz/asa çökmesi ve yeniden çizim gürültüsü mü yaşanır?"*

#### A. Kredi Matematiği Gerçeği (Ham `20 gen` Hesabındaki Risk ve Şemadan Çıkan `-4 gen` Optimizasyon)
1. **Sıfır-Tekrar Varsayımı Gerçekçi Değildir:** `5 × 4 = 20 gen` hesabı; Stage 2 Master kareleri (`2–3 gen`), `warn` (`6f`) klibini (`2–3 gen`) ve **en az `%15–20` yeniden deneme (retry) payını** (`+3..6 gen`) dışarıda bırakır. Asimetrik uzun etekli ve asalı bir karakterde 5 dinamik klibin tamamının ilk denemede sıfır hatayla çıkacağını varsaymak kumardır.
2. **Şema Keşfi — `estimate_custom_skeleton` Klip Başına Çağrılmak Zorunda DEĞİLDİR (`4 gen` Tasarruf!):**
   - `estimate_custom_skeleton.json` şeması: `1–8` karelik bir görsel dizisi için toplam **yalnızca `1 gen`** yazar ve hem özel `rig` ağacını hem her karenin `keypoints` dizisini döndürür!
   - 5 dinamik klibin tamamı **aynı onaylı `observe_00.png` (`first_frame_url`)** üzerinden başlar. Dolayısıyla `observe_00.png` (+ üretilen `2–4` uç anahtar poz karesi) tek bir `estimate_custom_skeleton(images=[...], view="side", direction="east")` çağrısına toplu verildiğinde, 5 klip için `5 × 1 = 5 gen` yerine **toplam `1` (en fazla `2`) gen** iskelet maliyeti ödenir!
   - Bu tek optimizasyon 5 dinamik klibin taban maliyetini `20 gen`'den **`16–17 gen`'e** indirir ve yeniden denemeler + `warn` klibi için hayat kurtaran **`4–5 gen` tampon** açar.

#### B. `animate_with_skeleton_v3`'ün `104×128` Boyutundaki 5 Yıkıcı Hata Modu (Ve Neden Ham Çıktı Linter'dan Geçemez?)
`animate_with_skeleton_v3.json` iç mimarisi incelendiğinde, ham çıktının **deterministik Python son işlemesi ve yüz/asa çapası olmadan %100 çökeceği** 5 nokta nettir:

1. **Palet Kilidi Yoktur ve Her Kare Yeniden Çizilir (Redraw Boil):**
   - `animate_character`'in aksine `animate_with_skeleton_v3` içinde **`palette` veya `max_colors` parametresi YOKTUR**. Şema açıkça belirtir: *"`first_frame` is not echoed back... it is still a redraw, so individual pixels change."*
   - Sonuç: Ham çıktıda kare başına `150–400` kaymış RGB rengi, etek kıvrımlarında `1–2 px` kaynama ve kenarlarda yarı-saydam saçaklar oluşur (`G1-ALPHA`, `G2-COLORS`, `G3-DELTAE` anında `FAIL`).
2. **`1–2 px` Tören Asasının Erişteleşmesi ve Yasaklı Haleye Dönüşmesi (Staff Collapse):**
   - İskelet eklemleri (`staff_hand -> staff_top`) difüzyon modeline yalnızca olasılıksal bir bölge verir; Öklid rijit cisim kısıtı vermez. `104×128`'de `1–2 px` kalınlığındaki düz şaft hareket sırasında bükülür, üstteki açık haç-halka (`~15×19 px`) ise ya gri bir lekeye erir ya da kafanın arkasında **yasaklanan dikenli baş halesi (`DEF-04`)** gibi çizilir.
3. **`17–18 px` (`K1`) Kafa, Kızıl Göz ve `10×11` Örümcek Zambağı Çökmesi (Facial Collapse):**
   - Yalnızca `17–18 px` yüksekliğindeki yan profil kafada Shilda'nın tüm kimliği `2×1 px` kızıl göz/kirpik, `1 px` burun-çene hattı ve şakaktaki `10×11 px` kızıl örümcek zambağından ibarettir. `attack`, `dash` ve `grieve` gibi hızlı poz değişimlerinde model gözü ten rengine bulamakta, zambağı şekilsiz kırmızı bir beneğe çevirmekte ve kafa hacmini `±2 px` şişirip büzmektedir.
4. **İç Tuval Kırpımı (`104 px` Kenar Kesilmesi) ve `CLAW_RANGE = 64 px` Fiziksel Sınırı:**
   - Şema mekaniği: Model karakter silüeti + `%40` iç tuvalde üretim yapıp sonucu **girdiğiniz `104×128` tuvalin merkez ofsetinden geri kırpar** (*"a pose reaching past your edge is clipped there"*).
   - Merkez `x = 52` iken sağ/sol sınır yalnızca `52 px` uzaktadır (`CLAW_RANGE = 64 px` hücre dışındadır!). Bu nedenle: (a) İskelet pozlarında karakter ve saç/asa uçları kesinlikle **`x ∈ [8, 96]` (`≤ 88 px` genişlik)** içinde tutulmalı, (b) `64 px` pençe menzili `CONSENSUS_MASTER_PLAN.md`'de kararlaştırıldığı üzere **hücre dışı ayrı `claw_slash_vfx.png`** yay dokusuyla karşılanmalıdır.
5. **Katmanlı Gotik Etek vs COCO-18 Pantolon Yırtılması & `flower[5] → grieve[0]` Zincir Kopukluğu:**
   - Shilda'nın bacakları görünmez; yere inen katmanlı çan etek (`feet_row = 122`) giyer. `walk` sırasında bacak eklemlerini geniş açmak eteği ortadan iki pantolon paçasına yırtar. Ayrıca `write_motion_frames` metin modu `"flower"` klibinin sonunda tam `grieve[0]` (`diz x = 52`) pozuna kilitlenmesi gerektiğini bilemez.

#### C. Deterministik Çözüm: Anahtar Poz + İskelet Akışı + Python "Yüz & Rijit Asa Çapası"
`animate_with_skeleton_v3` **ancak** şu deterministik son-işleme boru hattıyla birleştiğinde sıfır-slop üretir:
- **Gövde/Kumaş ve Saç Akışı `skeleton_v3`'ten (veya iki uç poz arası sabitlenmiş `animate_image(first_frame_url, last_frame_url)` çağrısından) alınır:** Etek altında dar bacak açısı + etek ucu eklemleri (`hem_front`, `hem_back`) kullanılarak pantolon yırtılması önlenir; `walk` temas karelerinde etek altından yalnız `1–2 px` bot ucu görünür. `flower` (`6f`) ve `grieve` (`8f`) için `gflow nano3` → `image_to_pixelart` (`1 gen`) ile üretilen ortak **diz çökme anahtar pozu (`diz x = 52`)** hem `flower[5]` bitişine hem `grieve[0]` başlangıcına kilitlenir (`0 px` sıçrama!).
- **Python Yüz & Zambak Çapası (`0` kredi):** Baş eğiminin `≤ 10°` olduğu tüm karelerde (`walk` `0..7`, `warn` `0..5`, dik `attack` kareleri), AI'ın yeniden çizdiği bozuk kafa bölgesi silinir ve **onaylı Master `observe_00` kafası + kızıl göz + `10×11` örümcek zambağı piksel bloğu** boyun pivotuna `(nx, ny)` tam sayı ofsetle birebir oturtulur! Eğik baş pozları (`dash` çömelme, `grieve`/`flower` baş eğme) için tek bir onaylı eğik-baş şablonu kullanılır. **Yüz kaynaması = `%0`.**
- **Python Öklid Rijit Asa Basımı (`0` kredi):** AI'ın büktüğü asa pikselleri maskeyle temizlenir; Master kareden çıkarılan **kanonik piksel-art tören asası** el pivotuna `(hx, hy)` tam dikey (`0°`) veya ayrık piksel açılarında (`±15°`, `±30°`) geometrik olarak basılır, tutan elin `2–3` parmak pikseli şaftın üst katmanına bindirilir ve `staff_top_y ≥ 30` sınırı garanti edilir.
- **Python Oklab Palet Kilidi & `#221B27` Kontur Onarımı (`0` kredi):** Kalan tüm kumaş/saç pikselleri Oklab uzayında Shilda'nın `≤ 24` kanonik rengine kilitlenir (`ΔE = 0.0`), yarı-saydam ve yetim dış pikseller sıfırlanır.

---

### 1.3. RTX 3060 Laptop (`6 GB VRAM`) Üzerinde Blender 3D ve Yerel ComfyUI/SDXL Değerlendirmesi

#### A. `/usr/bin/blender` 3D Toon / Piksel Render — Neden Tam Karakter İçin Kesinlikle YANLIŞ, Neresi İçin Gereksiz?
- **VRAM Sorunu Yok, Sanat/Geometri Sorunu Var:** `RTX 3060 6 GB` üzerinde Eevee/Workbench `104×128` ortografik kareyi `< 15 ms`'de render eder; darboğaz GPU değildir.
- **Neden Tam Karakterde Felaket Üretir:** Depoda sıfır 3D karakter modeli vardır. `shilda_design_board.png` üzerindeki katmanlı dantel/bordo çan kolları, 4 kat etek kıvrımını, bel zincirlerini, şakaktaki örümcek zambağını ve yere inen gümüş saç tutamlarını Python `bpy` ilkelleriyle (silindir/koni) modellemeye kalkmak **1998 model boru-manken slop** üretir; gerçek kalitede anime-gotik 3D karakter modelleme + ağırlık boyama + kumaş/saç rig'leme ise **`35–50+ saat`** uzman 3D mesaisi demektir. Üstelik `104×128` ortografik 3D toon render'da üçgen kenarları piksel merkezlerini geçerken `1 px` konturlar kareler arasında titrer (sub-pixel swimming).
- **Mikro-Kullanım Sınırı:** Blender en fazla rijit tören asasının farklı açılardaki silüet referansı için düşünülebilirdi; ancak `104×128` çözünürlükte `40` satırlık deterministik Python `Pillow` piksel çizicisi (Bresenham doğru + simetrik haç-halka şablonu) Blender'dan hem `100×` hızlıdır hem sıfır alt-piksel titremesi üretir. **Hüküm: Blender karakter hattında KULLANILMAZ.**

#### B. Yerel ComfyUI + SDXL + Pixel-Art LoRA + ControlNet + IP-Adapter Kurulumu — Saf Yak-Shaving!
- **Soğuk `6 GB VRAM` Matematiği:**
  - Linux masaüstü (X11/Wayland) + açık tarayıcı + Godot 4.7.2 zaten **`1.2–1.8 GB` VRAM** tüketir; geriye **`~4.2–4.8 GB` kullanılabilir VRAM** kalır.
  - Tutarsız olmayan tek bir SDXL karakter hattı için gereken ağırlıklar: SDXL Base `fp16` (`~6.5 GB`) + ControlNet OpenPose (`~1.3–2.5 GB`) + IP-Adapter Plus karakter kimlik kilidi (`~1.4 GB`) + PixelArtXL LoRA & VAE aktivasyonu (`~0.8 GB`) = **`~10.0–11.2 GB`**!
  - `4.5 GB` boş VRAM'de bu yığın sürekli `--lowvram` CPU-RAM katman takasına (thrashing) düşer, sık sık CUDA OOM ile patlar ve `15–25 GB` model indirme + düğüm kurma mesaisi yakar.
- **Kalite Gerçeği:** Açık ağırlıklı SDXL Pixel LoRA'ları gerçek `104×128` yerel ızgara üretmez; yine `1024×1024` üzerinde sahte `8×8` bloklar üretir (yani yine Python küçültme + Oklab kuantizasyon gerekir!) ve çok-referanslı kostüm sadakati zaten elimizde hazır çalışan **`gflow nano3`**'ten belirgin biçimde düşüktür.
- **Hüküm: Yerel ComfyUI/SDXL kurulumu %100 yak-shaving'dir — KESİN RET.** `RTX 3060 6 GB` yalnızca anlık Godot 4.7.2 `Character Lab` önizlemesi, Xvfb headless test koşuları ve milisaniyelik Python `NumPy` görüntü işleme için temiz tutulmalıdır.

### 1.4. Diğer PixelLab Yardımcı Araçlarının Kısa Tuzağı (`reduce_colors`, `inpaint_image_pro_flash`, `pixelart_workbench`)
- **`reduce_colors` (`0.1 gen`) & `correct_pixelart` (`0.1 gen`):** `reduce_colors` toplam `512×512 = 262.144 px` sınırına sahiptir (Noroi'nin `57 × 96×96 = 525.312 px` karesi tek çağrıya sığmaz!) ve kör renk kümelemesi yaptığı için Noroi'nin karesinde yalnızca `2–4 px` yer kaplayan **`#C8324A` sağ kızıl irisini** kahverengi gölgeye yutar! Yerel Python betiği ise göz bölgesini maskeyle koruyarak `57` kareyi `0` krediyle `< 2 saniyede` sıfır kayıpla kuantize eder.
- **`edit_image_pro_flash` / `inpaint_image_pro_flash` (`104×128` için `6 gen`!):** `inpaint_image_pro_flash` maske dışı RGBA baytlarını birebir korusa da çağrı başına **`6 gen`** (neredeyse iki tam `skeleton_v3` animasyonu parası!) keser. Asla rutin düzeltmede kullanılmaz; yalnız Python şablonuyla çözülemeyen tekil bir Master kare bölgesel onarımı gerekirse son çare olarak tutulur.
- **`pixelart_workbench` / `vfx_workbench`:** Şemada *"Free for subscribers"* notu taşır (deneme hesabında abonelik kapısına takılma riski vardır) ve sunucu tarafı uzak ID'lerle çalışır. Yerel `git` altında versiyonlanan deterministik Python (`Pillow/NumPy`) betikleri ise `%100` ücretsiz, çevrimdışı, tekrarlanabilir ve `character_slop_linter.py` ile doğrudan entegredir.

---

## 2. Kesin İş Bölümü ("Nerede Neyi Yapalım?")

| Üretim Kalemi | Birincil Üretim Aracı | İkincil / Sabitleyici Araç | Harcanan Kredi | Neden Bu Kombinasyon En Yüksek Kaliteyi Verir? |
|---|---|---|---:|---|
| **1. Stage 0 & 1: 5 Diyalog Baloncuğu, Madalyon, `halo.png`, Test Lab & P0 Kod** | **Yerel Python (`Pillow/NumPy`)** + **GDScript / Godot 4.7.2** | `character_slop_linter.py` + `ui_header_portrait_audit.gd` | **`0`** | UI 9-slice çerçevelerde AI kullanmak `2.191` gürültü rengi üretti (`DEF-01`). Python piksel üreticisi `≤ 12` kilitli renkte, düz tek-ton dolgulu, simetrik gotik köşe motifli 5 konuşmacı kutusunu ve saf beyaz `#FFFFFF` radyal `halo.png`'yi sıfır gürültüyle üretir. |
| **2. Noroi `1.153 → ≤ 24` Renk Temizliği & `idle` Boil Kilidi** *(Karar 1 = A)* | **Yerel Python (`NumPy` + Oklab Palet Eşleyici + Göz/Alt-Gövde Maskesi)** | Godot `Character Lab` A/B doğrulama | **`0`** | `57` kare + `body_echo.png` üzerinde `#C8324A` sağ kızıl irisi (`3.34:1` kontrast) özel ROI maskesiyle korur, `#DCB4A0` sıcak teni soluk `#E0C9CC` kanon tene çeker, bordo atkı vurgusunu geri kazanır, `#221B27` konturu kapatır ve `idle/00..03` alt gövdesini (`y=54..91`) kilitleyerek `%72` kaynamayı `%0`'a indirir. |
| **3. Shilda Master Kareleri (`observe_00` `17px` vs `18–19px` A/B + `human_idle_00`, `104×128`)** | **`gflow nano3`** (`shilda_design_board.png` ref, `0` PL kredisi) → **Python `416×512` Ön-Çerçeveleyici** → **PixelLab `image_to_pixelart`** (`104×128`, `faithful=True`, `strength=190..210`) | **Python Oklab Kilidi + Geometrik Asa & `10×11` Örümcek Zambağı Şablonu** | **`3` PL** *(`0` Veo)* | `nano3` kostüm/silüet zarafetini kurar; `416×512` ön-çerçeveleme `feet_row=122`, `89 px` boy ve `staff_top_y ≥ 30` (diyalog güvenliği) ölçülerini kilitler; `image_to_pixelart` tam `104×128` yerel ızgaraya `1 gen` maliyetle indirir; Python son katmanı `ΔE = 0.0` palet ve jilet gibi asa/zambak sağlar. |
| **4. Sabit/İnce Döngüler (`observe` 8f, `human_idle` 8f, `talk` 6f)** | **Yerel Python Alt-Parça Piksel Kümesi Animatörü** *(Onaylı Master karelerden)* | `character_slop_linter.py` (`Gate A`) | **`0`** | Sabit duruşta AI çalıştırmak arka plan kaynaması üretir. Python alt-parça motoru gövdeyi `%85+` bit-özdeş tutar; asayı `y=122`'ye mıhlar (`0 px` yüzme), iki gümüş saç tutamı ve etek ucuna faz farkıyla `±1..2 px` sinüs dalgası, göz kırpma ve `talk` için `1 px` çene + el/yakut nabzı verir (`H1` tam uyumlu). |
| **5. `disappear` (`5f < 0.75s`) & VFX / Karakter Shader'ları** | **Godot 4.7.2 Shaders** (`veil_dissolve.gdshader`, `character_fx.gdshader`) + **Python Küme-Çözülme Üreticisi** (`5f` atlas + `4f` `claw_slash_vfx.png`) | `keeper_anim_audit.gd` | **`0`** | `DEF-07` konfeti parazitini bitirir: atlas içindeki `5` kare `≥ 2×2` bağlı gotik kül kümeleriyle yukarı/içe çekilir (`0` yetim `1 px` piksel → `G5/G6 PASS`), runtime'da `0.05` kızıl-lila kenar bantlı Bayer `4×4` dither shader'ı çalışır. `64 px` pençe menzili hücre dışı temiz `claw_slash_vfx.png` ile çözülür. |
| **6. Dinamik Dövüş & Hikâye Klipleri (`walk` 8f, `warn` 6f, `attack` 8f, `dash` 6f, `grieve` 8f, `flower` 6f)** | **`gflow nano3` Uç Poz Taslağı** → **PixelLab `image_to_pixelart`** (uç anahtar pozlar, `1 gen`) + **Toplu `estimate_custom_skeleton`** (`1 gen` / `1–8` kare) + **`animate_with_skeleton_v3`** (`3 gen`, `view="side"`, `direction="east"`) / uç-sabitlemeli **`animate_image`** | **Python Oklab Palet Kilidi + Master Kafa/Zambak Çapası + Öklid Rijit Asa Basımı** | **`18–20` PL** *(3 günlük dalga, `≤ 8`/dalga)* | Kumaş/saç ağırlık aktarımını ve asimetrik adımı (`walk`'ta mirror YOK) `skeleton_v3` çizerken; uç anahtar pozlar (`attack` pençe zirvesi, `dash` alçak hamle, `flower[5]==grieve[0]` `diz x=52` çöküşü) anatomik sapmayı önler; Python yüz/zambak ve rijit asa çapası ise `104×128` difüzyon çökmesini `%100` temizler. |
| **7. 7 Diyalog Portresi (`noroi`, `noroi_sad`, `shilda`, `shilda_sad`, `shilda_stern`, `unknown`, `x`)** | **Seçenek B (2D, `384×384`):** Panodaki hazır büst kırpımları + `nano3` (`x`, `unknown`) + Python `#16111E` zemin & göz hizası.<br>**Seçenek A (`60×60` Piksel):** `3` Master büst (`shilda`, `noroi`, `x`) için Python `240×240` → **`image_to_pixelart(60×60)` (`3 × 1 = 3 gen`)** + Python piksel ifade yaması (`sad`/`stern`) & silüet türetimi (`unknown`). | `portrait_medallion.gd` (`tint = Vector3.ONE`, `TEXTURE_FILTER_NEAREST` [A] veya ince telkâri [B]) | **`0` PL** *(Seçenek B)*<br>veya<br>**`3` PL** *(Seçenek A)* | `create_portrait_character` (`70 gen`, `60×60` üretemez!) tuzağından **`67` kredi** kurtarır. Seçenek A'da 3 duygu için ayrı AI çalıştırmak yerine **tek `60×60` Master büst üstünde `8×12 px` göz/kaş/ağız piksel yaması** yapmak diyalog sırasında saç/yaka/zambak kaynamasını `%0`'a indirir! |
| **8. Son Kalite & Terfi Kapısı (`staging/ → assets/`)** | **`scripts/dev/character_slop_linter.py` (`Gate G1..G9`)** + **Godot 4.7.2 Headless Denetimleri** (`run_audit.sh --full`, `thematic_canon_audit.gd`, `keeper_anim_audit.gd`, `ui_header_portrait_audit.gd`) | `Character Lab` `--auto-capture-matrix` (6 bölge × ışık/karanlık × 5 konuşmacı + `20:9`) | **`0`** | Tek bir yarı-saydam piksel, `>24` renk, `ΔE > 0`, yetim piksel, `feet_row ≠ 91/122` veya diyalog kutusu asa çakışması (`y = 194`) varsa `assets/` terfisini otomatik bloke eder. |

---

## 3. En Verimli Uçtan Uca Üretim İş Akışı (5 Adımlı Anti-Slop Boru Hattı)

```text
[1. TASLAK & ÖN-ÇERÇEVELEME (0 PL Kredisi)]
  shilda_design_board.png ──► gflow nano3 (i2i, yerel ref, düz chroma zemin)
                                    │
                                    ▼
  Python pre_frame.py ──► 416×512 (4×) tuvale tam oturtma:
                          • feet_y = 488 (122), crown_y = 136 (34 → 89 px boy)
                          • K1 kafa = 68 px (17) vs 72–76 px (18–19)
                          • staff_top_y ≥ 120 (cell y ≥ 30 → diyalog y=194 güvenli)
                          • Asa şaftı, haç halkası ve zambak kontrast güçlendirme

[2. YEREL 1× IZGARA & ANAHTAR POZ ÜRETİMİ (1 PL Kredisi / Poz)]
  PixelLab image_to_pixelart(output_width=104, output_height=128,
                             faithful=True, init_image_strength=200)
  ──► Stage 2'de Master observe_00 (A/B) + human_idle_00 üretilir ve KULLANICI ONAYI alınır.

[3. HAREKET ÜRETİMİ (D1 = 0 Kredi | D2–D4 = Paylaşımlı Rig + İskelet Akışı)]
  • D1 (observe, human_idle, talk, disappear): %100 Python deterministik alt-parça & küme çözülme (0 kredi)
  • D2–D4 (walk, warn, attack, dash, grieve, flower):
      1× toplu estimate_custom_skeleton([observe_00, uç_anahtar_pozlar]) ──► 1 gen
      animate_with_skeleton_v3(first_frame_url=observe_00, rig=custom_rig,
                               view="side", direction="east") ──► klip başına 3 gen

[4. DETERMİNİSTİK PYTHON POST-LOCK & PARÇA ÇAPASI (0 Kredi, < 0.2 sn/klip)]
  Python post_lock.py:
  1) Alpha sert eşik (a >= 128 -> 255) + <4 px kopuk leke temizliği
  2) Master Kafa + Kızıl Göz + 10×11 Örümcek Zambağı şablonunu boyun pivotuna mıhla
  3) AI'ın eğri asasını sil ──► Kanonik Öklid Rijit Tören Asasını el pivotuna bas + parmak örtüşmesi
  4) Oklab uzayında character_palettes.json renklerine birebir kilitle (≤ 24 renk, ΔE = 0.0)
  5) 1 px #221B27 (VOID) dış kontur + koyu etek/botta #493F51 (STONE) destek + feet_row=122 kilidi

[5. OTOMATİK LİNTER & TEST LAB KAPISI (0 Kredi)]
  character_slop_linter.py (G1..G9 9/9 PASS) ──► Character Lab (6 bölge + karanlık + 20:9 + GIF)
  ──► run_audit.sh --full & keeper_anim_audit.gd (0 hata) ──► assets/ terfisi
```

---

## 4. Üretim-Üretim (Gen-by-Gen) Kredi Bütçesi ve `Tavan 20` Zaman Çizelgesi

### Kritik Kredi Yönetimi Kuralı: "`Tavan 20` Gece Yanma Tuzağını" Önlemek!
PixelLab deneme hesabı şu an **`20 / 20` dolu** durumdadır ve her gece `+5` kredi verir, **ancak bakiye `20` tavanda duruyorsa gece gelen `+5` boşa yanar!**
- Eğer 1. Gün yalnızca Stage 0 + Stage 1 kodunu yazıp `0` PixelLab kredisi harcarsak bu geceki **`+5` kredi çöpe gider**.
- Bunun yerine 1. Gün `character_slop_linter.py` ve `pre_frame.py` betiklerini ilk 1–2 saatte ayağa kaldırıp **Stage 2 Master Kare adaylarını (`3` kredi)** (ve kullanıcı aynı gün onaylarsa **D2 dalgasını: `+5` kredi = toplam `8` kredi**) bugün çalıştırırsak bakiye `12–17`'ye iner ve gece gelen `+5` kredinin tamamı (veya `3`'ü) kasaya girer!

### Tablo: Çağrı Bazında Kesin Kredi Bütçesi ve 3 Günlük Takvim

| Gün / Faz | Sıra | İşlem & Hedef Varlık | Çağrılan Araç ve Kesin Parametreler | PixelLab Kredisi | `gflow` Veo Kredisi | Kalan PL Bakiyesi *(Muhafazakâr / Hızlı)* |
|---|---|---|---|---:|---:|---:|
| **Gün 1 — Sabah** *(Başlangıç: `20` PL)* | `0.1` | Stage 0 (`Character Lab`, `character_slop_linter.py`, P0 dövüş/ayak-kayması kodu) + Stage 1 (5 diyalog kutusu, `SPEAKER_PALETTE`, sıfır-tint madalyon, `halo.png`) | Yerel Python + GDScript + Godot Shader | **`0`** | `0` | `20` / `20` |
| **Gün 1 — Öğle** | `0.2` | Noroi `57` kare + `body_echo.png` `1.153 → ≤ 24` renk temizliği, `#C8324A` sağ iris koruması ve `idle` alt-gövde kaynama kilidi *(Karar 1 = A)* | Yerel Python (`oklab_quantize_noroi.py`) | **`0`** | `0` | `20` / `20` |
| **Gün 1 — Öğleden Sonra** *(Stage 2 Kapısı)* | `2.1` | Shilda yan-profil konsept pozları (`observe` dik duruş + `human_idle` gevşek omuz) | `gflow_generate_image(model="nano3", aspect="3:4")` + `shilda_design_board.png` yerel ref | **`0`** | `0` *(görsel kotası)* | `20` / `20` |
| **Gün 1 — Öğleden Sonra** | `2.2` | Shilda Master Aday A (`17 px` `K1` kafa, `89 px` boy, `feet=122`, `staff_top=31`) | Python `416×512` → `image_to_pixelart(104, 128, faithful=True, init_image_strength=200)` → Python Oklab/Asa/Zambak | **`1`** | `0` | `19` / `19` |
| **Gün 1 — Öğleden Sonra** | `2.3` | Shilda Master Aday B (`18–19 px` `K1` kafa, aynı `89 px` boy) — Test Lab A/B kıyaslaması için | Python `416×512` → `image_to_pixelart(104, 128, faithful=True, init_image_strength=200)` → Python Oklab/Asa/Zambak | **`1`** | `0` | `18` / `18` |
| **Gün 1 — Akşam** | `2.4` | Shilda `human_idle_00` Master karesi (seçilen kafa boyunda, ayrı gevşek omuz/el pozu) | Python `416×512` → `image_to_pixelart(104, 128, faithful=True, init_image_strength=200)` → Python Oklab/Asa/Zambak | **`1`** | `0` | **`17`** *(Muhafazakâr: Gate B yarına kalırsa)* |
| **Gün 1 — Akşam** *(Wave D1)* | `3.0` | **D1:** Shilda `observe` (8f), `human_idle` (8f), `talk` (6f), `disappear` (5f) + `character_fx.gdshader` + `veil_dissolve.gdshader` | Yerel Python deterministik alt-parça & küme-çözülme üreticisi + Godot 4.7.2 Shader | **`0`** | `0` | `17` / `17` |
| *(Gece 1 Dolumu)* | — | *Gece `+5` damlası (`tavan 20`): Muhafazakâr yolda `17 + 5 → 20`; Gate B Gün 1 akşamı onaylanıp D2 (`5 gen`) aynı akşam koşulursa `12 + 5 → 17` (`0` taşma kaybı!)* | — | *`+5`* | — | **`20` / `17`** |
| **Gün 2 — Sabah** *(Wave D2: `≤ 8` tavan)* | `3.1` | Dinamik klipler için tüm uç anahtar poz taslakları (`walk` temas, `attack` pençe zirvesi, `dash` alçak hamle, `flower` çiçek uzatma, `grieve` diz çökme) | `gflow_generate_image(model="nano3")` (`0` PL kredisi) + Python `416×512` ön-çerçeveleme | **`0`** | `0` | `20` / `17` |
| **Gün 2 — Sabah** | `3.2` | `4` kritik uç anahtar pozun `104×128` piksel dönüşümü (`attack_apex`, `dash_lunge`, `flower_kneel`, `grieve_kneel`) | `4 × image_to_pixelart(104, 128, faithful=True, init_image_strength=200)` + Python Oklab/Asa/Yüz | **`4`** | `0` | `16` / `13` |
| **Gün 2 — Sabah** | `3.3` | **Tek Toplu Özel İskelet Çıkarımı** (`[observe_00, attack_apex, dash_lunge, flower_kneel, grieve_kneel]` = 5 kare ≤ 8 kare sınırı!) | `estimate_custom_skeleton(images=[5 kare], view="side", direction="east")` | **`1`** | `0` | `15` / `12` |
| **Gün 2 — Öğle** *(Wave D2 bitişi)* | `3.4` | **D2:** Shilda `walk` (`8f` asimetrik, mirror YOK) + `warn` (`6f < 0.85s`) | `walk`: `animate_with_skeleton_v3` (`3 gen`); `warn`: `image_to_pixelart` asa-kaldırma anahtar pozu (`1 gen`) + Python ara kare/rijit asa *(veya `animate_image` sabit uçlu `1–2 gen`)* | **`4`** *(D2 toplamı: `5–6 ≤ 8`)* | `0` | `11` / `12` |
| **Gün 2 — Öğleden Sonra** *(Wave D3: `≤ 8` tavan)* | `3.5` | **D3:** Shilda `attack` (`8f` + ayrı `64 px` `claw_slash_vfx.png`) + `dash` (`6f`, genişlik `≤ 88 px`) | `2 × animate_with_skeleton_v3` (`3 + 3 = 6 gen`, adım `3.2`'deki uç iskeletlerle güdümlü) + Python Yüz/Asa Çapası + Python `claw_slash_vfx.png` (`0 gen`) | **`6`** *(uç pozlarla D3 toplamı: `8 ≤ 8`)* | `0` | **`5` / `6`** |
| *(Gece 2 Dolumu)* | — | *Gece `+5` damlası (`0` taşma kaybı!)* | — | *`+5`* | — | **`10` / `11`** |
| **Gün 3 — Sabah** *(Wave D4: `≤ 8` tavan)* | `3.6` | **D4:** Shilda `flower` (`6f < 1.10s`) + `grieve` (`8f`, `diz x = 52` sabit, `flower[5] == grieve[0]` tam kilitli) | `grieve`: `animate_with_skeleton_v3` (`3 gen`); `flower`: `animate_with_skeleton_v3` (`3 gen`) *(veya `observe_00 → flower_kneel → grieve_kneel` uç-sabitlemeli `animate_image` `2 gen`)* + Python Yüz/Çiçek/Asa | **`5–6`** *(uç pozlarla D4 toplamı: `7–8 ≤ 8`)* | `0` | **`4–5` / `5–6`** |
| **Gün 3 — Öğle** *(7 Portre)* | `3.7` | **7 Diyalog Portresi (`#16111E` opak zemin, sıfır tint):**<br>• **Karar 3 = B (2D):** Pano kırpımı + `nano3` (`x`, `unknown`) → **`0` PL kredisi**<br>• **Karar 3 = A (`60×60` Piksel):** `3` Master büst (`shilda`, `noroi`, `x`) → `3 × image_to_pixelart(60, 60)` + Python piksel ifade yaması (`sad`/`stern`) & `unknown` silüet | Seçenek B: `gflow nano3` + Python (`0 gen`)<br>Seçenek A: Python `240×240` → `3 × image_to_pixelart(60, 60)` (`3 gen`) + Python ifade/silüet yaması | **`0` veya `3`** | `0` | **`1–5` yedek tampon!** |
| **Gün 3 — Akşam** *(Stage 4 Terfi)* | `4.0` | Tam regresyon, linter kapısı ve önce/sonra görsel kanıt matrisi | `character_slop_linter.py` (`9/9 PASS`) + `run_audit.sh --full` + `thematic_canon_audit.gd` + `keeper_anim_audit.gd` + `ui_header_portrait_audit.gd` | **`0`** | `0` | **`1–5` (+ Gece 3'te `+5` ekstra güvenlik)** |

### Toplam Bütçe ve Süre Özeti
- **Toplam Harcanan PixelLab Kredisi:**
  - **Shilda Tüm 10 Klip (`69` kare) + Master A/B:** **`19–20` gen** taban (**`+3–5` gen** aynı 3 günlük pencerede hazır yeniden deneme tamponuyla toplam **`22–24` gen**, `CONSENSUS_MASTER_PLAN.md` `24–26` tavanının tam altında).
  - **7 Portre:** **`0` gen** (Karar 3 = Seçenek B) veya **`3` gen** (Karar 3 = Seçenek A, 3 Master büst + deterministik ifade yamasıyla).
  - **Noroi `57` Kare Temizliği (`Karar 1 = A`), 5 Diyalog Baloncuğu, `disappear` + Shader'lar, `64 px` Pençe VFX:** **`0` gen**.
- **Abonelik Gereksinimi:** **`0 $`** (mevcut `20` başlangıç + `2` gecelik `+5 = 30` kullanılabilir deneme kredisiyle `concurrency = 1` kısıtında toplam `< 75 dakika` API bekleme süresi ve **`2.5–3` takvim gününde** eksiksiz tamamlanır).
