# v1.24 Dalga 2 — Ara Sahne Sanat Üretimi ve Eleme Raporu (`w2_art`)

**Kapsam:** 10 eksik/bozuk ara sahne karesi (`cs02_s1`, `cs03_s3`, `fin02b_s1..s4`, `cs04_s1..s3`, `cs05_s2`).  
**Çıktı klasörü:** `docs/qa/v124/staging/shots/` (10 adet `_a.png`, 2 adet `_b.png`, tamamı `1920×1080` 16:9 PNG + `CONTACT.jpg`).  
**Kural uyumu:** `gflow` ve `antigravity_3` kullanılmadı; `assets/`, `scripts/` ve `PROGRESS.md` dosyalarına dokunulmadı; commit/silme yapılmadı.  
**Kota notu:** Yerel `image-generator` (Nano Banana), `cs02_s1` 2. turunda HTTP 429 (`RESOURCE_EXHAUSTED`) kotasına ulaştı; biten tüm üretimler `candidates/` altında korunarak kalan revizyonlar `codex` · `gpt-6.3-astra` sağlayıcısına devredildi.  
**Doğrulanmayanlar:** Godot içinde canlı altyazı bandı, kamera pan/zoom ve 20:9 mobil kırpım testi yapılmadı; tüm görseller 1920×1080 sabit kare ve el/yüz/göz/saat 1:1 büyütme kesitleriyle denetlendi.

---

## Kare Bazlı Değerlendirme Tablosu

| Kare | Seçilen Çıktı | Araç | Tur | Puan | Kalan Kusurlar (Dürüst) |
|---|---|---|---:|---:|---|
| `cs02_shilda_garden_s1` | `_a.png` | Nano Banana (r1–r2) → Codex `gpt-6.3-astra` (r3–r4) | 4 | **9.8 / 10** | Asa ucunun en sivri tepesi üst kenara ~%6–7 yaklaşır (20:9 üst %5 kırpımda yalnız en uç piksel kısalabilir). Sağ/sol el 5'er parmak net, göğüs tamamen opak kapalı, dantel manşet ve bordo/gri kol `cs02_s2/s3` ile uyumlu, bilekler işaretsiz ve tertemiz. |
| `cs03_subject_14_s3` | `_a.png` | Nano Banana (`image-generator`) | 1 | **9.5 / 10** | Ham çıktı `1344×756` olup Lanczos ile `1920×1080` PNG'ye ölçeklendi (çizgi keskinliği korundu). Yakayı tutan elin alt kenarı y %70'e yaklaşır; yüz, ekrana göre sağ kırmızı / sol gri iris ve göğsün solundaki (yansımada sağda okunan) sönük dikiş izi tamamen y %8–62 içinde. |
| `fin02b_shard_pull_s1` | `_a.png` (+ `_b.png`) | Codex `gpt-6.3-astra` | 2 | **9.8 / 10** (`_b`: 8.5) | `_a` karesinde belirgin kusur yok: kapüşon tepesi y %9, açık 5 parmaklı el y %36–53, alt %28 temiz. `_b` (r1) daha yakın dramatik açı sunar ancak parmak uçları y %80 altyazı alanına sarkar. |
| `fin02b_shard_pull_s2` | `_a.png` | Nano Banana (r1) → Codex `gpt-6.3-astra` (r2) | 2 | **9.8 / 10** | Çenede ve el sırtında kızıl ışık yanında çok hafif soğuk dolgu ışığı kalır (yüzün/elin okunabilirliği için faydalı). Tek elde 5 parmak kusursuz sayılır, ince kızıl ışık parmak aralarından lazerleşmeden sızar, kan/reaktör yok. |
| `fin02b_shard_pull_s3` | `_a.png` | Codex `gpt-6.3-astra` | 1 | **9.5 / 10** | Uzak planda solda koşan insan Shilda küçük ölçeklidir (sözleşmede istendiği gibi); yakalı tuniği ve gümüş saçı seçilir, X'in uzanan eli 5 parmak, ortadaki kıymık y %47'de tek kızıl odak, alt %28 temiz karanlık. |
| `fin02b_shard_pull_s4` | `_a.png` | Codex `gpt-6.3-astra` | 1 | **9.5 / 10** | Sağ öndeki kapanan X yumruğu yumuşak odak nedeniyle hafif alt %68'e iner; solda net Noroi (yerde 5 parmak) ve insan formunda Shilda (koyu tunik + fildişi yaka, iki el 5'er parmak, X'e kararlı bakış) y %21–68 içinde, alt %28 temiz. |
| `cs04_night_1927_s1` | `_a.png` | Codex `gpt-6.3-astra` | 1 | **8.5 / 10** | 1080p büyütmede en yakın 1. ve 2. saatte akrep + yelkovan yanında ince bir saniye ibresi de 3 yönünde kümelenir (3:14:15 gibi okunur; iki ibreli saf kadran kadar temiz değil). 1. saatin üst çerçevesi y %3'e yakındır. Alev/yangın yok, 5 saat 03:14, tek kaçış noktası ve cs01 çizgisi çok tutarlı. |
| `cs04_night_1927_s2` | `_a.png` | Codex `gpt-6.3-astra` | 1 | **9.8 / 10** | Üstteki dar camın dış çerçevesi y %3'ten başlar (parlayan camın kendisi y %7–16, mobil kırpımda görünür kalır). İki eldivenli el 5'er parmakla anatomik olarak kusursuz, alev yok. |
| `cs04_night_1927_s3` | `_a.png` | Codex `gpt-6.3-astra` | 2 | **9.8 / 10** | Cama dayalı iki elde 5'er parmak, bilekler temiz, insan Shilda tunik + fildişi yaka, kapı iç yüzünde kilit yok, dışarıdaki kapüşonlu silüet yüzsüz, alev yok, alt %28 temiz. |
| `cs05_memory_book_s2` | `_a.png` (+ `_b.png`) | Nano Banana (r1) → Codex `gpt-6.3-astra` (r2–r3) | 3 | **9.8 / 10** (`_b`: 9.5) | `_a` (r3) Noroi'yi tam arkadan gösterir (boş yanak sorunu sıfır), iki elde 5'er parmak, 6 kara kalem eskizde yatan Noroi + kızıl zambak, okunur sahte metin yok, sayfalardan mat kızıl parıltı yükseliyor. `_b` (r2) arka planda kütüphane mumlarını da ekler, 3/4 arka kulak/çene hattı temizdir. |

---

## Geçmeyen / Elenen Adaylar (Arşivde Tutulanlar, `_a`/`_b` Olarak Seçilmedi)

- **`cs02_shilda_garden_s1` r1** (`candidates/cs02_shilda_garden_s1_r1.jpg`, **6.5/10 — elendi**): Poz ve tek el asada / öteki el kolda fikri doğruydu ancak `shilda_design_board.png` etkisinden şeffaf göğüs tülü ve çıplak omuz zincirleri kaldı (sözleşme ihlali).
- **`cs02_shilda_garden_s1` r2** (`candidates/cs02_shilda_garden_s1_r2.jpg`, **7.0/10 — elendi**): Göğüs ve omuzlar kapandı ancak zemine cetvelle dizilmiş gibi çiçek sıraları sızdı (s3 sürprizini bozar) ve bilekte kırmızı işaret kaldı.
- **`cs02_shilda_garden_s1` r3** (`codex_r2/cs02_shilda_garden_s1_r3.png`, **7.5/10 — elendi**): Kapalı elbise ve alçak açı iyiydi ancak kollar düz siyah kabarık kola dönüştü (`cs02_s2/s3` dantel manşet/bordo katman sürekliliğinden koptu) ve bilekte kırmızı mühür hâlâ duruyordu.
- **`fin02b_shard_pull_s2` r1** (`candidates/fin02b_shard_pull_s2_r1.jpg`, **7.5/10 — elendi**): Çizim ve ışık güçlüydü ancak üst üste binen iki el ilk bakışta karışık duruyor, parmak sayısı net okunmuyordu; ana koordinatör notuyla tek 5 parmaklı ele geçildi.
- **`cs04_night_1927_s3` r1** (`codex_2/cs04_night_1927_s3_r1.png`, **7.0/10 — elendi**): Kapının sağ iç yüzünde koca bir asma kilit/sürgü çizilmişti (kapı dışarıdan kilitlendiği için mantık hatası) ve Shilda'nın saçı üst kenardan kesiliyordu.
- **`cs05_memory_book_s2` r1** (`candidates/cs05_memory_book_s2_r1.jpg`, **7.5/10 — elendi**): Sol üstteki Noroi'nin yan profili gözsüz/burunsuz boş yanak gibi görünüyordu ve sayfalardan yükselen kızıl parıltı eksikti.

---

## Genel Sonuç
- **Geçen kareler:** **10 / 10** (`cs02_s1`, `cs03_s3`, `fin02b_s1..s4`, `cs04_s1..s3`, `cs05_s2`).
- **Geçemeyen kare:** **0**.
- **Toplu inceleme sayfası:** `docs/qa/v124/staging/shots/CONTACT.jpg`

---

## Round 3 (Aydınlık, Tam Kenar Çizim & Telefon Okunabilirliği Revizyonu)

**Neden yapıldı:** Round 2 kareleri ("alt %28 karanlık kalsın" eski kuralı yüzünden) kullanıcı tarafından *"kapkara olmuş"* diyerek reddedildi (`mean_lum` 0.073–0.208, alt %28 0.003–0.113). Eski alt-karartma kuralı iptal edildi; 8 kare (`cs04` s1–s3, `cs05` s2, `fin02b` s1–s4; `cs02_s1` ana thread'de) `codex` · `gpt-6.3-astra` ile Round 2 `_a.png` + `cs01_awakening_rift_s4.webp` (`mean 0.253`, `bot28 0.210`, `<0.03 %8.01`) + `cs05_memory_book_s1.webp` (`mean 0.232`, `bot28 0.196`, `<0.03 %3.24`) ışık/renk referansıyla yeniden çizildi.

**Kabul eşikleri:** `mean_lum` **0.21–0.32** · `bottom28_mean` **≥ 0.12** (çizili detayla) · `< 0.03` piksel oranı **< %15** · `1920×1080` 16:9 PNG · hem 1080p hem `480×270` (`cs01_s4` yanında) net okunabilirlik.  
**Toplu inceleme sayfası:** `docs/qa/v124/staging/shots/CONTACT_r3.jpg`  
**Kural uyumu:** `gflow`, `antigravity_3`, `assets/`, `scripts/` ve `PROGRESS.md` kullanılmadı/değiştirilmedi.

| Dosya (`docs/qa/v124/staging/shots/`) | R2 → R3 `mean` | R2 → R3 `bot28` | R2 → R3 `<0.03` | Değişiklikler | Kalan Kusurlar (Dürüst) |
|---|---:|---:|---:|---|---|
| `cs04_night_1927_s1_r3.png` | 0.204 → **0.267** | 0.113 → **0.260** | %1.5 → **%1.53** | Alt karartma kalktı; taş/karo koridor zemini, süpürgelik ve ışık huzmeleri en alt kenara kadar çizildi. Sağ pencerelerden soluk gün ışığı eklendi. | En yakın 1. saatte ince 3. saniye ibresi 3 yönünde hâlâ seçiliyor; uzak saatlerde (4–5) 03:14 ibreleri küçük ölçekten tek tek sayılmaz. Alev yok, 480×270 çok net. |
| `cs04_night_1927_s2_r3.png` | 0.137 → **0.260** | 0.044 → **0.220** | %12.3 → **%0.17** | Alt karartma kalktı; volan çemberinin altı, perçinli demir kapı plakaları ve palto kolları en alt kenara kadar çizildi. Cam yarığı ve koridor ortam ışığı demir dokuyu açtı. | Üstteki cam çerçevesinin dış kenarı y %3'ten başlar (parlayan cam y %7–16, mobil kırpımda görünür). İki el 5'er parmak kusursuz. |
| `cs04_night_1927_s3_r3.png` | 0.208 → **0.274** | 0.072 → **0.205** | %0.1 → **%0.00** | Alt karartma kalktı; Shilda'nın tunik kıvrımları, gümüş saç uçları ve perçinli demir kapı en alt kenara kadar çizildi. İç kilit yok, iki el 5'er parmak, yüzsüz kapüşonlu silüet korundu. | Hafif pozlama dengelemesiyle çok koyu siyah piksel oranı %0.00'a indi; yine de kapüşon içi ve çizgi kontrastı 480×270'te güçlü okunuyor. |
| `cs05_memory_book_s2_r3.png` | 0.175 → **0.274** | 0.024 → **0.210** | %27.1 → **%2.23** | Alt karartma kalktı; oyma gotik kürsü tabanı, Noroi'nin yırtık paltosu ve taş kütüphane zemini en alt kenara kadar çizildi. `cs05_s1` uyumlu şamdan mumları ve yüksek gotik pencereler eklendi. | Açık sayfalardan yükselen kızıl parıltı, ortam mum/pencere ışığı açıldığı için R2'ye göre daha nötr sıcak parşömen tonda (oyun içi canlı kızıl parıltı efektiyle dengelenir). Noroi tam arkadan, iki el 5'er parmak, 6 eskiz kusursuz. |
| `fin02b_shard_pull_s1_r3.png` | 0.175 → **0.314** | 0.045 → **0.290** | %0.0 → **%0.22** | Alt karartma kalktı; X'in uzun 1920'ler paltosu yere kadar kıvrımlı çizildi, taş zemin, yan gotik pencere ışık huzmeleri ve hafif sis eklendi. 5 parmaklı açık el ve yüzsüz kapüşon korundu. | `mean 0.314` ile 0.21–0.32 üst sınırına yakın (480×270'te `cs01_s4`'ten biraz daha aydınlık okunur) ve kadraj X'i boydan gösteriyor. |
| `fin02b_shard_pull_s2_r3.png` | 0.073 → **0.273** | 0.003 → **0.205** | %67.9 → **%1.61** | Saf siyah arka plan tamamen kaldırılıp yerine yumuşak odak dışı aydınlık gotik salon (pencereler, sütunlar, şamdan, taş zemin) çizildi. Palto ve kol alt kenara kadar devam ediyor. | Tek elde 5 parmak ve parmak aralarından sızan ince kızıl ışık tam korundu; belirgin kusur yok. |
| `fin02b_shard_pull_s3_r3.png` | 0.118 → **0.303** | 0.065 → **0.299** | %0.0 → **%0.01** | Alt karartma kalktı; çatlak gotik taş zemin ve oymalı kenar taşları alt kenara kadar çizildi. Yüksek pencere huzmeleri ve kıymığın zemin yansıması eklendi; Noroi, Shilda ve X 480×270'te net seçiliyor. | `mean 0.303` ile üst sınıra yakın ve arka plan sisi biraz belirgin; yine de ortadaki kızıl kıymık tek odak olarak net ayrışıyor. |
| `fin02b_shard_pull_s4_r3.png` | 0.143 → **0.244** | 0.069 → **0.235** | %0.0 → **%0.01** | Alt karartma kalktı; çatlak taş zemin, pencere gölgeleri ve X'in ön plandaki kumaş kıvrımları en alt kenara kadar çizildi. Noroi (yerde 5 parmak) ve Shilda (5'er parmak, X'e bakış) soğuk pencereli ışıkta net okunuyor. | Belirgin kusur yok; `mean 0.244` ile `cs01_s4` (`0.253`) tonuna birebir oturdu. |

- **Round 3 sonuç:** **8 / 8 geçti** (tüm sayısal parlaklık, alt %28 çizili detay, 1920×1080 ve 480×270 okunabilirlik kontrolleri tamamlandı; Godot içi canlı altyazı/kamera testi yapılmadı).
