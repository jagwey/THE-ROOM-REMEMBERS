# v1.24 `w3_retouch_staging` — Yerel Piksel/Parlaklık Rötuşları & `nb_r5` `1920×1080` Staging Raporu

**Tarih:** 2026-12-23  
**Staging Çıktı Dizini:** `docs/qa/v124/staging/shots/r5_ready/` (`14` adet `1920×1080` WebP, `quality=92`, `method=6`)  
**Kısıt Uyumu:** `assets/` dizinine sıfır yazma; Godot çalıştırılmadı; commit/push/release yapılmadı; `gflow` / `codex` / `claudeAgent` kullanılmadı.  
**Büyütme Motoru:** `realesrgan-ncnn-vulkan` (`realesrgan-x4plus-anime`, 4× `5376×3024`, NVIDIA RTX 3060 Vulkan GPU) + `PIL.Image.LANCZOS` (`1920×1080`) + ince L-kanalı keskinleştirme.

---

## Özet Ölçüm Tablosu (`1920×1080` WebP, `q=92`)

> **Hedefler:** Tüm kare ortalama gri parlaklık (`ALL_L`) `0.21–0.32`, alt `%28` (`y: 778–1080`) ortalama (`BOT28_L`) `>= 0.14`, siyah alt bant yok, kıyafet kuralı (göğüste elmas boşluk yok, çıplak omuz/sırt derisinde metalik zincir/askı yok).

| # | Hedef Dosya (`r5_ready/`) | Kaynak | Boyut (Önce → Sonra) | `ALL_L` (Önce → Sonra) | `BOT28_L` (Önce → Sonra) | Alt `%28` Siyah `<10/255` | Dosya Boyutu | Sonuç |
|---:|---|---|---|---|---|---|---:|---|
| 1 | `cs03_subject_14_s2.webp` | `assets/cinematics/shots/cs03_subject_14_s2.webp` | `1920×1080` → `1920×1080` | `0.7049` → **`0.2660`** | `0.7283` → **`0.2633`** | `%0.5` → `%4.3` | 352 KB | **GEÇTİ** |
| 2 | `cs02_shilda_garden_s2.webp` | `assets/cinematics/shots/cs02_shilda_garden_s2.webp` | `1920×1080` → `1920×1080` | `0.3604` → **`0.2921`** | `0.3096` → **`0.2507`** | `%2.2` → `%3.1` | 471 KB | **GEÇTİ** |
| 3 | `fin02b_shard_pull_s1.webp` | `assets/cinematics/shots/fin02b_shard_pull_s1.webp` | `1920×1080` → `1920×1080` | `0.3217` → **`0.2793`** | `0.2979` → **`0.2605`** | `%0.5` → `%1.0` | 514 KB | **GEÇTİ** |
| 4 | `cs03_subject_14_s1.webp` | `assets/cinematics/shots/cs03_subject_14_s1.webp` *(10:18 sürümü)* | `1920×1080` → `1920×1080` | `0.3039` → **`0.3088`** | `0.1577` → **`0.1749`** | `%4.1` → `%1.5` | 651 KB | **GEÇTİ** |
| 5 | `cs05_memory_book_s2.webp` | `assets/cinematics/shots/cs05_memory_book_s2.webp` | `1920×1080` → `1920×1080` | `0.2384` → **`0.2533`** | `0.1192` → **`0.1632`** | `%9.0` → `%1.7` | 418 KB | **GEÇTİ** |
| 6 | `cs04_night_1927_s1.webp` | `assets/cinematics/shots/cs04_night_1927_s1.webp` | `1920×1080` → `1920×1080` | `0.2715` → **`0.2716`** | `0.2643` → **`0.2643`** | `%2.1` → `%2.1` | 494 KB | **GEÇTİ** |
| 7 | `cs03_subject_14_s3.webp` | `assets/cinematics/shots/cs03_subject_14_s3.webp` | `1920×1080` → `1920×1080` | `0.2268` → **`0.2346`** | `0.1498` → **`0.1656`** | `%27.7` → `%2.8` | 220 KB | **GEÇTİ** |
| 8 | `cs02_shilda_garden_s1.webp` | `docs/qa/v124/staging/shots/cs02_shilda_garden_s1_r4.png` | `1920×1080` → `1920×1080` | `0.2586` → **`0.2592`** | `0.1912` → **`0.1914`** | `%0.9` → `%1.0` | 454 KB | **GEÇTİ** |
| 9 | `cs04_night_1927_s3.webp` | `docs/qa/v124/staging/shots/cs04_night_1927_s3_r4.png` | `1920×1080` → `1920×1080` | `0.2868` → **`0.2875`** | `0.2547` → **`0.2550`** | `%0.0` → `%0.0` | 446 KB | **GEÇTİ** |
| 10 | `fin02b_shard_pull_s3.webp` | `docs/qa/v124/staging/shots/nb_r5/fin02b_shard_pull_s3_nb.jpg` | `1344×756` → `1920×1080` | `0.2881` → **`0.2801`** | `0.2934` → **`0.2859`** | `%3.1` → `%5.5` | 454 KB | **GEÇTİ** |
| 11 | `fin02b_shard_pull_s4.webp` | `docs/qa/v124/staging/shots/nb_r5/fin02b_shard_pull_s4_nb.jpg` | `1344×756` → `1920×1080` | `0.2733` → **`0.2635`** | `0.2633` → **`0.2527`** | `%6.8` → `%10.8` | 460 KB | **GEÇTİ** |
| 12a | `cs06_new_horizon_s1.webp` | `docs/qa/v124/staging/shots/nb_r5/cs06_new_horizon_s1_nb.jpg` | `1344×756` → `1920×1080` | `0.1986` → **`0.2397`** | `0.2048` → **`0.2445`** | `%4.3` → `%6.7` | 372 KB | **GEÇTİ** |
| 12b | `cs06_new_horizon_s2.webp` | `docs/qa/v124/staging/shots/nb_r5/cs06_new_horizon_s1_nb.jpg` *(4× sağ ufuk)* | `1344×756` → `1920×1080` | `0.1986` → **`0.2350`** | `0.2048` → **`0.3283`** | `%4.3` → `%1.9` | 114 KB | **GEÇTİ** |
| 12c | `cs06_new_horizon_apart_s2.webp` | `docs/qa/v124/staging/shots/nb_r5/cs06_new_horizon_s1_nb.jpg` *(4× sağ ufuk)* | `1344×756` → `1920×1080` | `0.1986` → **`0.2350`** | `0.2048` → **`0.3283`** | `%4.3` → `%1.9` | 114 KB | **GEÇTİ** |

---

## Kare Bazlı İşlem ve `%200` Yakınlaştırma Kontrol Sonuçları

### 1. `cs03_subject_14_s2.webp`
- **Kaynak → Hedef:** `assets/cinematics/shots/cs03_subject_14_s2.webp` → `docs/qa/v124/staging/shots/r5_ready/cs03_subject_14_s2.webp`
- **Ölçüm:** `1920×1080`, `ALL_L: 0.7049 → 0.2660`, `BOT28_L: 0.7283 → 0.2633` (`BLK: %0.5 → %4.3`).
- **Yapılan Rötuş:** Doğrusal ışık uzayında (`gamma 2.2`) pozlama düşüşü + yüz merkezli `(960, 415)` soğuk ameliyat lambası radyal ışık düşümü + soğuk klinik floresan ton dengesi + ince S-eğrisi ve L-kanalı lokal kontrast. Bakana göre sağdaki kırmızı iris maskelenerek tek kızıl odak canlı bırakıldı.
- **`%200` Görsel Kontrol:** Yüz, saç telleri, göz altı taramaları, kulaklık ve fayans derzleri jilet gibi net; gri çamurlaşma veya şeritlenme (banding) yok; kırmızı iris temiz parlıyor. *(Not: `w3_art_critic` P2 bulgusu olan sol/sağ kulaklık kablosu tip farkına dokunulmadı; görev kapsamı pozlama rötuşuydu.)*

### 2. `cs02_shilda_garden_s2.webp`
- **Kaynak → Hedef:** `assets/cinematics/shots/cs02_shilda_garden_s2.webp` → `docs/qa/v124/staging/shots/r5_ready/cs02_shilda_garden_s2.webp`
- **Ölçüm:** `1920×1080`, `ALL_L: 0.3604 → 0.2921`, `BOT28_L: 0.3096 → 0.2507`.
- **Yapılan Rötuş:** Doğrusal uzayda gece serası pozlama dengelemesi (~-0.55 EV) ve hafif soğuk taş/el tonlaması; kırmızı örümcek zambağı kroma maskesiyle korunup canlı tutuldu.
- **`%200` Görsel Kontrol:** İki elin çizgileri, dantel manşet ve çiçeğin ince taç yaprak/polen çizgileri tertemiz; yapay leke veya hale yok.

### 3. `fin02b_shard_pull_s1.webp`
- **Kaynak → Hedef:** `assets/cinematics/shots/fin02b_shard_pull_s1.webp` → `docs/qa/v124/staging/shots/r5_ready/fin02b_shard_pull_s1.webp`
- **Ölçüm:** `1920×1080`, `ALL_L: 0.3217 → 0.2793`, `BOT28_L: 0.2979 → 0.2605`.
- **Yapılan Rötuş:** Parlak kapı arkası bulutlu gökyüzünü hafifçe bastıran yumuşak highlight sıkıştırması + genel pozlama çekimi; yakadaki kızıl broş ve sarmaşık yaprakları korundu.
- **`%200` Görsel Kontrol:** Eldivenli 5 parmak, kumaş taraması ve kızıl broş jilet gibi; siyah ezilme yok.

### 4. `cs03_subject_14_s1.webp`
- **Kaynak → Hedef:** `assets/cinematics/shots/cs03_subject_14_s1.webp` → `docs/qa/v124/staging/shots/r5_ready/cs03_subject_14_s1.webp`
- **Ölçüm:** `1920×1080`, `ALL_L: 0.3039 → 0.3088`, `BOT28_L: 0.1577 → 0.1749` (`BLK: %4.1 → %1.5`). *(Not: `w3_art_critic.md` raporundaki `0.1197` ölçümü sonrası kaynak dosya 10:18'de kısmen açılmış durumdaydı; buna ek olarak alt ön masa kenarındaki son siyah kümeler yumuşak gölge eğrisiyle açıldı.)*
- **Yapılan Rötuş:** Yalnız `y > 680` ve karanlık piksel (`L < 0.32`) maskesi içinde doğal gamma gölge açma + ince sıcak ahşap ortam tabanı; üst masa lambası ve kâğıt parıltılarına hiç dokunulmadı.
- **`%200` Görsel Kontrol:** Alt kenardaki ahşap doku ve palto kolunun tarama çizgileri temiz okunuyor; siyah alt bant yok; üst lamba patlaması yok.

### 5. `cs05_memory_book_s2.webp`
- **Kaynak → Hedef:** `assets/cinematics/shots/cs05_memory_book_s2.webp` → `docs/qa/v124/staging/shots/r5_ready/cs05_memory_book_s2.webp`
- **Ölçüm:** `1920×1080`, `ALL_L: 0.2384 → 0.2533`, `BOT28_L: 0.1192 → 0.1632` (`BLK: %9.0 → %1.7`).
- **Yapılan Rötuş:** Yalnız `y > 560` karanlık palto ve kürsü oymalarına (`L < 0.38`) yumuşak kosinüs geçişli gölge açma + kitaptan yansıyan çok hafif sıcak kızıl ortam ışığı; açık kitap sayfalarındaki kızıl ışık ve çizimler tamamen korundu.
- **`%200` Görsel Kontrol:** Noroi'nin yırtık paltosu, bordo atkı uçları ve ahşap kürsü kıvrımları tertemiz; yapay gürültü veya solgun gri sislenme yok.

### 6. `cs04_night_1927_s1.webp`
- **Kaynak → Hedef:** `assets/cinematics/shots/cs04_night_1927_s1.webp` → `docs/qa/v124/staging/shots/r5_ready/cs04_night_1927_s1.webp`
- **Ölçüm:** `1920×1080`, `ALL_L: 0.2715 → 0.2716`, `BOT28_L: 0.2643 → 0.2643`.
- **Yapılan Rötuş:** 3. duvar saatinde (`(680, 330)–(800, 465)`) merkezden yatay uzanıp kasaya taşan fazladan 3. orta ibre (`x: 749–791, y: 401–406`) tamamen silindi; kadran içi üst/alt parşömen ortalaması ve ince gren ile dolduruldu, `3` çentiği saat 9 çentiğine eş incelikte geri konuldu ve `x: 778–791` bronz kasa dikey devamlılığı onarıldı.
- **`%200` / `%400` Görsel Kontrol:** 3. saatte yalnızca `03:14` gösteren iki net ibre (üst yelkovan + alt kısa akrep) kaldı; parşömen tonu ve kasa halkası kusursuz; leke/bulanıklık yok.

### 7. `cs03_subject_14_s3.webp`
- **Kaynak → Hedef:** `assets/cinematics/shots/cs03_subject_14_s3.webp` → `docs/qa/v124/staging/shots/r5_ready/cs03_subject_14_s3.webp`
- **Ölçüm:** `1920×1080`, `ALL_L: 0.2268 → 0.2346`, `BOT28_L: 0.1498 → 0.1656` (`BLK: %27.7 → %2.8`).
- **Yapılan Rötuş:**
  1. `w3_art_critic.md` ayna fiziği bulgusu doğrulandı: kamera Noroi'nin sol omzunun arkasından aynaya bakarken kırmızı sol gözü, sol köprücük kemiğindeki dikişli yara izi ve yakayı açan eli aynada ekranın sağında ters kalmıştı. Ahşap ayna çerçevesinin tam iç sınırları (`x: 478–1448`) yatay çevrilerek yansıma fiziksel olarak düzeltildi (kırmızı iris, sol göğüs izi ve yakayı tutan el artık ayna içinde solda).
  2. Ön plandaki sol omuz sıkı maskeyle aynanın önüne temizce geri yerleştirildi; çevirme sonucu ayna sağ-alt köşesinde (`x: 1279–1447, y: 747–1079`) oluşan omuz boşluğu duvar fayans periyodu (`103 px`), süpürgelik eğimi ve zemin dokusuyla dolduruldu.
  3. Sol ön omuzdaki düz siyah kütle (`%27.7` siyah piksel) doğal kömür palto kıvrımı + soğuk klinik pencere kenar ışığıyla hafifçe açıldı (`BLK: %2.8`).
- **`%200` Görsel Kontrol:** Yüz, kırmızı sol göz, sol göğüs yara izi, yakayı tutan 5 parmaklı el ve ahşap ayna çerçevesi tamamen kusursuz. **Dürüst not:** Ayna içindeki sağ-alt köşede (`x: 1320–1447, y: 850–1080`) normal boyutta fark edilmese de `%200` yakınlaştırmada onarılan zemin/süpürgelik ek yerinde hafif bir parlaklık/doku geçişi seçilebilmektedir.

### 8. `cs02_shilda_garden_s1.webp`
- **Kaynak → Hedef:** `docs/qa/v124/staging/shots/cs02_shilda_garden_s1_r4.png` → `docs/qa/v124/staging/shots/r5_ready/cs02_shilda_garden_s1.webp`
- **Ölçüm:** `1920×1080`, `ALL_L: 0.2586 → 0.2592`, `BOT28_L: 0.1912 → 0.1914`.
- **Yapılan Rötuş:**
  1. Her iki çıplak omuz derisindeki ince siyah spagetti askılar (`(1110–1154, 475–518)` ve `(1382–1412, 454–522)`) karma Dirichlet (yalnız sıcak ten) + Neumann (saç/dantel sınırı) Laplace PDE çözücüyle tamamen temizlendi; gümüş saç telleri ve omuz/elbise konturları korundu.
  2. Asadaki fazladan orta 3. kristal sarkaç (`x: 352–394, y: 353–476`) sağ-bitişik temiz sera camı ve kavisli demir kiriş dokusundan `cv2.seamlessClone` ile silindi; panodaki simetrik **2 yan sarkaç** kaldı.
  3. Görünen iç bileğe (`(695, 488)`, para büyüklüğünde `~25 px` çap) panodaki yıldız motifine uyumlu, koyu kızıl (`#6c1220`), deriye oturmuş zarif mühür izi eklendi (bileği sarmaz, kola uzamaz, çizgi/zincir/neon yoktur).
- **`%200` Görsel Kontrol:** Her iki omuz derisi tertemiz (sıfır askı, sıfır leke); bilekteki kızıl mühür izi tamamen deriye gömülü doğal görünümde; orta sarkaç tamamen temizlenmiş durumda *(yalnız `%200` yakınlaştırmada alt ucun hemen altındaki kavisli arka plan demir kirişinde çok hafif 2 px'lik doku birleşimi seçilebilir)*. **Kıyafet kuralı:** Omuz/sırt derisi temiz, göğüste elmas boşluk yok.

### 9. `cs04_night_1927_s3.webp`
- **Kaynak → Hedef:** `docs/qa/v124/staging/shots/cs04_night_1927_s3_r4.png` → `docs/qa/v124/staging/shots/r5_ready/cs04_night_1927_s3.webp`
- **Ölçüm:** `1920×1080`, `ALL_L: 0.2868 → 0.2875`, `BOT28_L: 0.2547 → 0.2550`.
- **Yapılan Rötuş:** Çıplak omuz ve üst sırt derisinden geçen yasak metalik zincir (`(592–656, 551–636)`) ve çapraz koyu sırt kayışı (`(527–600, 590–648)`) karma Dirichlet-Neumann Laplace PDE ile (gümüş saç ve siyah dantel yaka/korsaj kenarları korunarak) tamamen kaldırıldı; omuz üst konturu ve dantel kenarları bozulmadan korundu.
- **`%200` Görsel Kontrol:** Açık omuz ve sırt derisi tamamen pürüzsüz ve cel-shaded geçişle tek parça; zincir/askıdan sıfır iz; saç telleri ve dantel boyunluk jilet gibi. **Kıyafet kuralı:** Tam uyumlu.

### 10. `fin02b_shard_pull_s3.webp`
- **Kaynak → Hedef:** `docs/qa/v124/staging/shots/nb_r5/fin02b_shard_pull_s3_nb.jpg` → `docs/qa/v124/staging/shots/r5_ready/fin02b_shard_pull_s3.webp`
- **Ölçüm:** `1344×756` → `1920×1080`, `ALL_L: 0.2881 → 0.2801`, `BOT28_L: 0.2934 → 0.2859`.
- **Yapılan İşlem:** `realesrgan-x4plus-anime` 4× (`5376×3024`) → `Lanczos` `1920×1080` + hafif L-kanalı keskinleştirme (`0.16`, `sigma=0.9`).
- **`%200` Görsel Kontrol:** Shilda (temiz omuzlar, panodaki elbise, kızıl zambak, elmas boşluk/omuz zinciri yok), Noroi (bordo atkı, fildişi yaka, el 5 parmak), havadaki kıymık ve X (1920'ler paltosu, eldiven, kızıl broş) jilet gibi net; yapay hale/bulanıklık yok.

### 11. `fin02b_shard_pull_s4.webp`
- **Kaynak → Hedef:** `docs/qa/v124/staging/shots/nb_r5/fin02b_shard_pull_s4_nb.jpg` → `docs/qa/v124/staging/shots/r5_ready/fin02b_shard_pull_s4.webp`
- **Ölçüm:** `1344×756` → `1920×1080`, `ALL_L: 0.2733 → 0.2635`, `BOT28_L: 0.2633 → 0.2527`.
- **Yapılan İşlem:** `realesrgan-x4plus-anime` 4× (`5376×3024`) → `Lanczos` `1920×1080` + hafif L-kanalı keskinleştirme (`0.16`, `sigma=0.9`).
- **`%200` Görsel Kontrol:** Shilda'nın yüzü panoya tam uyumlu, çıplak omuzlar temiz (zincirsiz/askısız), göğüste elmas boşluk yok; Noroi'nin kırmızı sağ / gri sol gözü, bordo atkısı, fildişi yakası ve X'in kapanan eldivenli yumruğu jilet gibi net.

### 12. `cs06_new_horizon_s1.webp`, `cs06_new_horizon_s2.webp` & `cs06_new_horizon_apart_s2.webp`
- **Kaynak → Hedef:** `docs/qa/v124/staging/shots/nb_r5/cs06_new_horizon_s1_nb.jpg` (`1344×756`) →
  - `docs/qa/v124/staging/shots/r5_ready/cs06_new_horizon_s1.webp` (`1920×1080`, `ALL_L: 0.1986 → 0.2397`, `BOT28_L: 0.2048 → 0.2445`)
  - `docs/qa/v124/staging/shots/r5_ready/cs06_new_horizon_s2.webp` (`1920×1080`, `ALL_L: 0.1986 → 0.2350`, `BOT28_L: 0.2048 → 0.3283`)
  - `docs/qa/v124/staging/shots/r5_ready/cs06_new_horizon_apart_s2.webp` *(spec gereği `s2` ile özdeş figürsüz ufuk)*
- **Yapılan İşlem:**
  - `s1`: `realesrgan-x4plus-anime` 4× (`5376×3024`) → `Lanczos` `1920×1080` + gölge/orta ton pozlama açma (`0.1986 → 0.2397`) + kanlı hilal ve zambak kızılı koruma.
  - `s2` & `_apart_s2`: 4× ESRGAN ana karesinin figürsüz sağ yarısından (`x: 2795–5376, y: 180–1632`, `2581×1452` — `1920×1080` için `1.34×` süper-örneklemeli!) temiz `16:9` kırpım + `Lanczos` `1920×1080` + yüksek kontrastlı pozlama dengesi (`0.2350`).
- **`%200` Görsel Kontrol:** `s1`'de Noroi'nin kömür paltosu/bordo atkısı ile Shilda'nın temiz açık omuzlu elbisesi ve zambak tokası tertemiz; `s2`'de devasa kanlı hilal ay, gotik katedral kuleleri ve kızıl bulutlar eski `0.16` bulanık yer tutucusunun aksine jilet gibi keskin ve figürsüz.
- **Dürüst Kapsam Notu:** `docs/qa/v124/staging/shots/nb_r5/` içinde `cs06_new_horizon_apart_s1` için ayrı bir tek-figürlü (`yalnız Noroi`) yeni çizim kaynağı bulunmadığından `cs06_new_horizon_apart_s1.webp` üretilmedi; yalnızca her iki dalda ortak kullanılan figürsüz ufuk karesi (`cs06_new_horizon_apart_s2.webp`) staging'e eklendi.

---

## Ek Rötuşlar & Işık Merkezi Ölçümleri (2026-12-23)

> **Kısıt Uyumu:** Yalnız `docs/qa/v124/staging/shots/r5_ready/`, `docs/qa/v124/staging/shots/r5_ready_qa/` ve bu rapor güncellendi; `assets/` salt-okuma kaldı; Godot, `gflow`, `codex`, `claudeAgent`, commit/push/release kullanılmadı.

### Yeni / Yenilenen 2 Kare Ölçüm ve `%200` Görsel Kontrol Tablosu (`1920×1080` WebP, `q=92, m=6`)

| Hedef Dosya (`r5_ready/`) | `ALL_L` | `BOT28_L` | Alt `%28` Siyah (`<10/255`) | Boyut | `%200` QA Kanıtı (`r5_ready_qa/`) | `%200` Görsel Kontrol |
|---|---:|---:|---:|---:|---|---|
| `cs03_subject_14_s3.webp` | **`0.2355`** *(hedef 0.23–0.25)* | **`0.1685`** *(hedef ≥ 0.16)* | **`%2.84`** | 216.2 KB | `cs03_s3_corner_200.png` | **GEÇTİ** — Sağ-alt ayna köşesindeki (`x: 1270..1447, y: 740..1080`) eski çapraz yama sınırı ve düz gri dolgu tamamen kaldırıldı. Duvar fayans kolonları ve yatay derzler tek kaçış noktası (`(644.5, 487.1)`) perspektifinde 4 sıra yukarıdaki lekesiz fayanslardan devam ettirildi; koyu süpürgelik aynı perspektif eğiminde (`x: 1328..1446`) kesintisiz uzatıldı; zemin gerçek koridor fayans derzleri (`y = 872, 904, 942, 984, 1039`) ve Noroi'nin sağ kol/palto yumuşak gölgesiyle onarıldı. Ahşap ayna çerçevesi (`x >= 1448`) ve palto bozulmadı; `%200` yakınlaştırmada **0 çapraz dikiş/yama izi**. |
| `cs06_new_horizon_apart_s1.webp` | **`0.2465`** *(hedef 0.22–0.28)* | **`0.2705`** *(hedef ≥ 0.16)* | **`%6.15`** | 327.3 KB | `cs06_apart_s1_200.png` | **GEÇTİ** — `r5_ready/cs06_new_horizon_s1.webp` taban alındı (doğru kömür palto + bordo atkılı Noroi korundu). Shilda'nın kapladığı bölge ve uçurum gölgesi, piksel-hizalı (`(0, 0)`) `assets/cinematics/shots/cs06_new_horizon_apart_s1.webp` içindeki Shilda'sız uçurum taşı, sisli vadi ve gece gökyüzüyle (129-kantil RGB ton eşleştirme + ince L-keskinleştirme + değişken genişlikli yumuşak maske) tamamen temizlendi. Noroi'nin sağ omuz pelerin ucuna değen tek gümüş saç teli Dirichlet/Neumann Laplace PDE ile silindi; Shilda elbisesinin örttüğü sağ çizme burnu aynı konumdaki çizme ucuyla eksiksiz geri getirildi. `%200` / `%400` incelemede **0 Shilda izi, 0 beyaz pelerin, 0 birleşim dikişi**. |

### `scripts/ui/cinematic_shots.gd` Işık Merkezleri Kesin Ölçüm Tablosu (`1920×1080` Normalize)

> **Shader Referansı (`scripts/ui/cinematic_shot_view.gd`):** `d = (uv - at) * vec2(1.7778, 1.0)`, `fall = exp(-dot(d, d) / (r * r) * 2.5)` (`r`, görüntü yüksekliği `1080 px` biriminde `%8.2` sönüm yarıçapıdır; `%50` yarı-maksimum yarıçapı `0.526 * r`).

| Çekim (`r5_ready/`) | Mevcut `cinematic_shots.gd` | Ölçülen Piksel Merkezi (`x, y`) | Önerilen `Vector2(x, y)` | Önerilen `r` | Eskiye Göre Fark (`Δx, Δy` / px) | Not |
|---|---|---|---|---:|---|---|
| `fin02b_shard_pull_s3.webp` | `Vector2(0.50, 0.47)`, `r: 0.16` | `(1071.1, 457.6)` | **`Vector2(0.558, 0.424)`** | **`0.15`** *(0.16 da temiz)* | `+0.058, -0.046` (`+111.1, -50.0 px`) | Havadaki kızıl kristal kıymık (`74×150 px`, `p95=0.060 H`); eski merkez kıymığın solunda boş koridora düşüyordu. |
| `fin02b_shard_pull_s4.webp` | `Vector2(0.82, 0.45)`, `r: 0.16` | `(1355.4, 517.3)` | **`Vector2(0.706, 0.479)`** | **`0.16`** | `-0.114, +0.029` (`-219.0, +31.3 px`) | X'in sıkılmış eldivenli yumruğundaki 3 kızıl parmak aralığı (`167×164 px`, `p95=0.089 H`); eski merkez siyah bilek üstünde kalıyordu. |
| `cs06_new_horizon_s1.webp` | `Vector2(0.78, 0.30)`, `r: 0.34` | `(1448.8, 345.4)` | **`Vector2(0.755, 0.320)`** | **`0.32`** *(veya `0.34`)* | `-0.025, +0.020` (`-48.8, +21.4 px`) | Kızıl hilal parlaklık ağırlık merkezi (`p95=0.201 H`, `max=0.251 H`); tam ay diski geometrik merkezi `(0.709, 0.247)`, `R=0.187 H`. |
| `cs06_new_horizon_apart_s1.webp` | `Vector2(0.78, 0.30)`, `r: 0.34` | `(1448.8, 345.2)` | **`Vector2(0.755, 0.320)`** | **`0.32`** *(veya `0.34`)* | `-0.025, +0.020` (`-48.8, +21.2 px`) | `cs06_new_horizon_s1.webp` ile birebir özdeş (`<0.2 px` fark); aynı `Vector2(0.755, 0.320)` kullanılır. |
| `cs06_new_horizon_s2.webp` *(ve `_apart_s2`)* | `Vector2(0.46, 0.50)`, `r: 0.50` | `(937.5, 582.4)` | **`Vector2(0.488, 0.539)`** | **`0.50`** | `+0.028, +0.039` (`+54.3, +42.4 px`) | Dev kızıl hilal parlaklık ağırlık merkezi (`p95=0.421 H`, `max=0.527 H`); tam ay diski geometrik merkezi `(0.395, 0.388)`, `R=0.393 H`. |
