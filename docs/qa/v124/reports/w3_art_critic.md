# v1.24 `w3_art_critic` — Ara Sahne Kareleri Görsel Denetim Raporu

**Tarih:** 2026-12-23  
**Kapsam:** `assets/cinematics/shots/*.webp` içindeki 24 ana kare + 1 göz kırpma karesi (`_blink.webp`) = **25 kare** (`_depth.webp` hariç).  
**Yöntem:** Tüm kareler tam boy incelendi; yüz, göz, el, saat, kıyafet, asa ve detay bölgeleri kırpılarak `/tmp/trr_w3_art_critic/crops/` altında büyütüldü; gri ortalama parlaklık (hedef `0.21–0.32`), alt %28 parlaklık (hedef `>= 0.12`) ve `480×270` küçültme okunurluğu (`/tmp/trr_w3_art_critic/contact_480x270_p1.png`, `p2.png`) ölçüldü.  
**Doğrulanmayanlar:** Oyun içi hareketli kamera / shader / canlı efekt katmanı (Godot çalıştırılmadı, statik kare + `scripts/ui/cinematic_shots.gd` verisi üzerinden değerlendirildi).

---

## Öncelik Sıralı Kısa Liste (P0 / P1 / P2)

### P0 — Acil / Engelleyici (Yasak İhlali, Ana Fikir Eksikliği, Patlayan Parlaklık)
1. **`cs02_shilda_garden_s1.webp`** *(güncel `_r4`)* — **5.0/10 · YENİDEN ÇİZ:** Sahnenin temel görsel fikri olan bilekteki kızıl mühür izi hiç yok; tutuş/iki kol anatomisi yapay; asada 2 yerine 3 sarkaç kristal var; alt köşelere fazladan kızıl çiçekler eklenmiş; omuzlarda panoda olmayan spagetti askılar var.
2. **`cs04_night_1927_s3.webp`** *(güncel `_r4`)* — **5.5/10 · YENİDEN ÇİZ:** **YASAK İHLALİ** — Shilda'nın açık sırt/omuz derisinde metalik zincir/kayış askı var; kapı camı `s2`'deki dar yatay yarıktan dev dikdörtgen pencereye büyüyüp mekânı bozuyor; sol kol göğüsten sıkışık çıkıyor ve eller aşırı simetrik/kemikli.
3. **`cs03_subject_14_s2.webp`** — **5.5/10 · RÖTUŞ:** Parlaklık patlaması (`tüm: 0.7049`, `alt %28: 0.7283`) — karanlık üslubu kırıyor ve alt yazıyı boğuyor; kulaklık kablosu solda düz, sağda spiral (tutarsız).
4. **`fin02b_shard_pull_s4.webp`** *(yeniden çizilmekte)* — **4.5/10 · YENİDEN ÇİZ:** Bilinen kıyafet/zambak hatasına ek olarak Shilda'nın yüzü panodaki zarif Shilda'ya benzemiyor (sert/erkeksi), Noroi'de bordo atkı ve fildişi yaka yok.
5. **`fin02b_shard_pull_s3.webp`** *(yeniden çizilmekte)* — **5.5/10 · YENİDEN ÇİZ:** Bilinen Shilda kıyafet/zambak hatasına ek olarak X'in uzanan eli ten rengi gibi görünüyor (eldiven seçilmiyor), X'te yakada broş yok, Noroi'de bordo atkı kayıp.
6. **`cs06_new_horizon_s1.webp` & `cs06_new_horizon_apart_s1.webp`** *(yeniden çizilmekte)* — **6.0/10 · YENİDEN ÇİZ:** Bilinen Shilda tunik hatasına ek olarak **her iki karede de Noroi** kömür palto + bordo atkı yerine **beyaz/açık gri (Lanetli) pelerin** giyiyor ve bordo atkısı yok; `s1`'de Shilda insan formuna göre yarım baş kısa.

### P1 — Yüksek Öncelik (Saat/Ayna Hatası, Siyah Alt Bant, Bulanık Yer Tutucu, Parlaklık Sınırı)
7. **`cs04_night_1927_s1.webp`** — **7.0/10 · RÖTUŞ:** 3. saatte **3 adet ibre** var (AI artefaktı); 1. ve 2. saatlerde akrep ~03:30 konumunda fazla aşağıda.
8. **`cs03_subject_14_s3.webp`** — **6.5/10 · RÖTUŞ:** Ayna yansıması çevrilmemiş — kırmızı iris ve göğsün solundaki yara izi aynada sol tarafta değil sağda duruyor; ön plandaki sol omuz alt %28'de fazla düz siyah (%27.7 siyah piksel).
9. **`cs03_subject_14_s1.webp`** — **7.0/10 · RÖTUŞ:** Alt %28 parlaklık `0.1197` (`< 0.12`) ve %41.3 siyah piksel — masa ön kenarı siyah banda dönüşüyor.
10. **`cs06_new_horizon_s2.webp` & `cs06_new_horizon_apart_s2.webp`** — **5.0/10 · YENİDEN ÇİZ:** `s1`'in sağ üstünün aşırı karanlık (`0.1638` / `0.1610`) ve bulanık (keskinlik `0.58` vs `3.85`) yer tutucu kırpımı; iki dosya neredeyse özdeş; sis denizi ve kuledeki tek ışık yok.
11. **`fin02b_shard_pull_s1.webp`** — **6.5/10 · RÖTUŞ:** X'in cübbesi yere çadır gibi yayılıp figürü kısa gösteriyor (1920'ler paltosu/belden yukarı kadraj bozulmuş); tüm parlaklık `0.3217` (`> 0.32`). *(Not: 2.5× büyütmede X'in uzanan eli **5 parmak** olarak doğrulandı, anatomi temiz.)*
12. **`cs02_shilda_garden_s2.webp`** — **7.5/10 · RÖTUŞ:** Parlaklık hedef aralığın üstünde (`0.3604 > 0.32`), `s1` ve `s3` ile ışık sıçraması yapıyor.

### P2 — Orta / Düşük Öncelik (Cila ve Küçük Notlar)
13. **`cs05_memory_book_s2.webp`** — **7.5/10 · RÖTUŞ:** Alt %28 parlaklık `0.1192` (`< 0.12`, sınırın 0.0008 altında); kitap sayfalarındaki 6 çizimden 5'i neredeyse aynı pozun tekrarı.
14. **`cs02_shilda_garden_s3.webp`** — **7.5/10 · RÖTUŞ:** Yerdeki kızıl çiçekler cetvelle çizilmiş 6 paralel tarla sırası gibi yapay/mekanik duruyor.
15. **`cs01_awakening_rift_s1.webp`** — **8.5/10 · KALIR:** Yelkovan ~12.5–13. dakikada, akrep ~03:25–03:30 konumunda (tam `03:14`'ten ufak sapma); istenirse küçük ibre rötuşu.
16. **`fin02b_shard_pull_s2.webp`** — **8.0/10 · KALIR:** Spec iki el istese de karede tek el var ve pencere ışığı arka planı biraz aydınlatıyor; ancak anatomi ve ifade çok güçlü.
17. **`cs05_memory_book_s1.webp`** — **8.0/10 · KALIR:** Videodan alınma olduğu için keskinliği diğerlerinden hafif düşük, tasarım/kompozisyon güçlü.
18. **`cs01_awakening_rift_s2`, `_s3`, `_s4`, `_s4_blink`, `_s5`, `cs04_night_1927_s2`** — **9.0–9.5/10 · KALIR:** Referans kalitesinde, ek kusur yok.

---

## Parlaklık & Alt Kadraj Ölçüm Tablosu (1920×1080)

> Hedef: Tüm kare gri ortalama **`0.21–0.32`**, alt %28 (`y: 778–1080`) gri ortalama **`>= 0.12`** (ve siyah bant yok).

| Kare | Tüm L | Alt %28 L | Alt %28 Siyah (`<10/255`) | Durum |
|---|---:|---:|---:|---|
| `cs01_awakening_rift_s1.webp` | `0.2415` | `0.2241` | `%4.0` | Uygun |
| `cs01_awakening_rift_s2.webp` | `0.2221` | `0.2167` | `%9.2` | Uygun |
| `cs01_awakening_rift_s3.webp` | `0.2448` | `0.2480` | `%5.3` | Uygun |
| `cs01_awakening_rift_s4.webp` | `0.2589` | `0.2168` | `%9.4` | Uygun |
| `cs01_awakening_rift_s4_blink.webp` | `0.2542` | `0.2105` | `%10.6` | Uygun |
| `cs01_awakening_rift_s5.webp` | `0.2466` | `0.2492` | `%6.4` | Uygun |
| `cs02_shilda_garden_s1.webp` | `0.2589` | `0.1915` | `%0.9` | Uygun |
| `cs02_shilda_garden_s2.webp` | **`0.3604`** | `0.3096` | `%2.2` | **Çok parlak (>0.32)** |
| `cs02_shilda_garden_s3.webp` | `0.2596` | `0.2753` | `%1.4` | Uygun |
| `cs03_subject_14_s1.webp` | `0.2930` | **`0.1197`** | **`%41.3`** | **Alt %28 karanlık/siyah bant** |
| `cs03_subject_14_s2.webp` | **`0.7049`** | **`0.7283`** | `%0.5` | **Aşırı parlak (patlama)** |
| `cs03_subject_14_s3.webp` | `0.2268` | `0.1498` | `%27.7` | Sınırda (sol omuz siyah) |
| `cs04_night_1927_s1.webp` | `0.2715` | `0.2643` | `%2.1` | Uygun |
| `cs04_night_1927_s2.webp` | `0.2672` | `0.2259` | `%0.3` | Uygun |
| `cs04_night_1927_s3.webp` | `0.2871` | `0.2550` | `%0.0` | Uygun |
| `cs05_memory_book_s1.webp` | `0.2348` | `0.1986` | `%5.0` | Uygun |
| `cs05_memory_book_s2.webp` | `0.2384` | **`0.1192`** | `%9.0` | **Alt %28 sınır altı (<0.12)** |
| `cs06_new_horizon_s1.webp` | `0.2177` | `0.2246` | `%1.7` | Uygun |
| `cs06_new_horizon_s2.webp` | **`0.1638`** | `0.2364` | `%0.1` | **Çok karanlık (<0.21)** |
| `cs06_new_horizon_apart_s1.webp` | `0.2164` | `0.2342` | `%1.7` | Uygun |
| `cs06_new_horizon_apart_s2.webp` | **`0.1610`** | `0.2338` | `%0.1` | **Çok karanlık (<0.21)** |
| `fin02b_shard_pull_s1.webp` | **`0.3217`** | `0.2979` | `%0.5` | **Üst sınır aşıldı (>0.32)** |
| `fin02b_shard_pull_s2.webp` | `0.2830` | `0.2131` | `%2.2` | Uygun |
| `fin02b_shard_pull_s3.webp` | `0.3109` | `0.3074` | `%0.1` | Uygun |
| `fin02b_shard_pull_s4.webp` | `0.2504` | `0.2410` | `%0.0` | Uygun |

---

## Kare Bazlı Ayrıntılı Denetim

### 1. `cs01_awakening_rift` (Referans Seti)

#### `cs01_awakening_rift_s1.webp`
- **Puan:** 8.5/10 | **Karar:** `KALIR` *(isteğe bağlı P2 ibre rötuşu)*
- **Parlaklık:** Tüm `0.2415` / Alt %28 `0.2241` | **480×270:** Çok net, odak kusursuz.
- **Kusur ve Konum:**
  - `(880, 260)–(1150, 420)`: Saat tam `03:14` göstermiyor; yelkovan `II` ile `III` arasında `~12.5–13.` dakikada, akrep ise `~03:25–03:30` yönünde biraz fazla aşağıda. *(Romen rakamları tutarlı; `IIII` geleneksel saatçilik yazımıdır, hata değil.)*
- **Düzeltme:** Sahne hazır kabul edilse de kesin `03:14` doğruluğu isteniyorsa yelkovanı `III`'ün 1 dakika üstüne, akrebi de `III`'ün hemen altına küçük bir boyama rötuşuyla taşı.

#### `cs01_awakening_rift_s2.webp`
- **Puan:** 9.0/10 | **Karar:** `KALIR`
- **Parlaklık:** Tüm `0.2221` / Alt %28 `0.2167` | **480×270:** Noroi ve kızıl çatlak net okunuyor.
- **Bulgular:** Yerdeki Noroi'nin eli anatomik olarak temiz (`(960, 790)–(1080, 860)`, 4 parmak görünür, başparmak altta doğal saklı), kıyafet/deri kayış/bordo atkı/saç panoya tam uyumlu.
- **Düzeltme:** Gerekmiyor.

#### `cs01_awakening_rift_s3.webp`
- **Puan:** 9.0/10 | **Karar:** `KALIR`
- **Parlaklık:** Tüm `0.2448` / Alt %28 `0.2480` | **480×270:** Silüet, asa ve ışık huzmeleri çok okunaklı.
- **Bulgular:** Shilda (`(1050, 350)–(1450, 930)`) `shilda_design_board.png` ile birebir uyumlu: açık omuz, siyah dantel boyunluk, kat kat siyah-bordo elbise, solda kızıl zambak toka, düz ve 2 sarkaçlı asa, deride zincir/çizgi yok.
- **Düzeltme:** Gerekmiyor.

#### `cs01_awakening_rift_s4.webp`
- **Puan:** 9.5/10 | **Karar:** `KALIR`
- **Parlaklık:** Tüm `0.2589` / Alt %28 `0.2168` | **480×270:** Kusursuz portre okunurluğu.
- **Bulgular:** Noroi panoya birebir: tepede kıvrık tutamlı kül beyazı dağınık saç, bakana göre sağ iris kırmızı (nişangâh desenli), sol iris gri (`(820, 360)–(1060, 460)`), kömür palto, fildişi yaka, bordo atkı, deri kayış.
- **Düzeltme:** Gerekmiyor.

#### `cs01_awakening_rift_s4_blink.webp`
- **Puan:** 9.5/10 | **Karar:** `KALIR`
- **Parlaklık:** Tüm `0.2542` / Alt %28 `0.2105` | **480×270:** Çifti `s4` ile kusursuz uyumlu.
- **Bulgular:** `s4` ile fark (`>40` yoğunluk) yalnızca `(821, 363)–(1070, 558)` göz bölgesinde; saç, yüz hattı ve arka planda kayma yok.
- **Düzeltme:** Gerekmiyor.

#### `cs01_awakening_rift_s5.webp`
- **Puan:** 9.0/10 | **Karar:** `KALIR`
- **Parlaklık:** Tüm `0.2466` / Alt %28 `0.2492` | **480×270:** Şamdan ve tek kızıl zambak net seçiliyor.
- **Bulgular:** Çiçek formu ve doku `cs01` setiyle uyumlu, tek kızıl odak korunuyor.
- **Düzeltme:** Gerekmiyor.

---

### 2. `cs02_shilda_garden`

#### `cs02_shilda_garden_s1.webp` *(Güncel `_r4` — Sıfırdan Sert Denetim)*
- **Puan:** 5.0/10 | **Karar:** `YENİDEN ÇİZ`
- **Parlaklık:** Tüm `0.2589` / Alt %28 `0.1915` | **480×270:** Yüz ve asa okunaklı, ancak sahnenin asıl dramatik odağı (bilekteki mühür ve kendini durduran mücadele) okunmuyor.
- **Kusurlar ve Piksel Konumları:**
  1. **P0 — Bilekteki kızıl mühür izi tamamen yok:** `(640, 440)–(760, 560)` bilek içi bomboş ten. Spec'te *"yalnız bileğin iç yüzünde, para büyüklüğünde, deriye oturmuş koyu kızıl mühür izi; tek kızıl odak bilekteki iz"* deniyor ve replik *"Sana el kaldırdığımda o eli mühür kaldırıyor"* diyor; mühür olmayınca metin görselle kopuyor.
  2. **P0 — Tutuş ve kol anatomisi yapay:** `(540, 380)–(960, 660)` bölgesinde asayı tutan el 5 parmaklı (sayı doğru), ancak öteki el (`(710, 450)–(890, 620)`) bileği tutup asayı durdurmak yerine önkolun üstüne hafifçe konmuş; ayrıca iki önkol da göğsün sol-altından paralel çıkıyormuş gibi birleşiyor (omuzdan dirseğe uzuv devamlılığı zayıf).
  3. **P1 — Alt köşelerde yasak/erken kızıl çiçekler:** `(0, 860)–(420, 1080)` ve `(1560, 850)–(1920, 1080)` bölgelerine çok sayıda kızıl örümcek zambağı eklenmiş. Bu hem *"tek kızıl odak bilekteki iz"* kuralını bozuyor hem de çiçeklerin sahnede `s2` ve `s3`'te açığa çıkma etkisini erkenden harcıyor.
  4. **P1 — Asa tutarsızlığı:** `(180, 120)–(540, 460)` asanın başında `shilda_design_board.png`'deki simetrik **2** sarkaç yerine asimetrik **3** kırmızı kristal sarkaç var; orta yıldız da 4 uzun kollu haç/yıldız yerine 8 köşeli çizilmiş.
  5. **P2 — Kıyafet & ifade farkları:** Genel elbise, yaka açıklığı, dantel boyunluk ve soldaki zambak toka panoya oldukça yakın (olumlu); ancak her iki çıplak omuz üstüne panoda olmayan ince siyah askılar (`(1050, 470)` ve `(1420, 440)`) eklenmiş. Yüz ifadesi (`(1220, 160)–(1480, 390)`) spec'teki *"başını yana çevirmiş, gözleri kapalıya yakın, dişleri sıkılı utanç"* yerine sakin-hüzünlü 3/4 bakışta.
- **Düzeltme:** Kareyi yeniden çiz: alt köşelerdeki tüm çiçekleri kaldır; sağ el asayı indirirken sol elin sağ bileği gerçekten kavrayıp geriye çektiği anatomik olarak net bir kol duruşu kur; yalnız bileğin iç yüzüne (kola uzamayan, sarmayan) para büyüklüğünde koyu kızıl mühür izi koy; omuzdaki spagetti askıları kaldır, asayı panodaki 2 sarkaçlı forma getir ve yüze gözleri yarı kapalı, dişleri sıkılı utanç ifadesi ver.

#### `cs02_shilda_garden_s2.webp`
- **Puan:** 7.5/10 | **Karar:** `RÖTUŞ`
- **Parlaklık:** Tüm **`0.3604`** (`> 0.32`) / Alt %28 `0.3096` | **480×270:** Kompozisyon ve iki el arası gerilim çok güçlü, ancak `s1` ve `s3`'e göre belirgin şekilde fazla parlak.
- **Kusur ve Konum:**
  - Tüm kare (`(0, 0)–(1920, 1080)`): Ortalama parlaklık `0.3604` ile hedef aralığın (`0.21–0.32`) üzerinde; taş zemin ve iki el soğuk gece ışığından çok gündüz ışığı gibi aydınlık. *(Anatomi doğrulandı: Noroi'nin sol eli 5 parmak, Shilda'nın sağ eli 5 parmak, dantel bilek ve çiçek tutarlı. Ek not: `cinematic_shots.gd` içindeki kırmızı ışık konumu `(0.62, 0.58)` çiçeğin `(0.50, 0.54)` biraz sağında kalıyor.)*
- **Düzeltme:** Çizimi koruyarak genel pozlama/ton eğrisini aşağı çekip tüm kare gri ortalamasını `0.25–0.29` bandına indir; çiçeğin kırmızısını tek canlı odak olarak bırak.

#### `cs02_shilda_garden_s3.webp`
- **Puan:** 7.5/10 | **Karar:** `RÖTUŞ`
- **Parlaklık:** Tüm `0.2596` / Alt %28 `0.2753` | **480×270:** Mimari, ışık huzmesi ve Shilda'nın ölçeği çok iyi, ancak zemindeki tarla düzeni küçük boyutta bile yapay görünüyor.
- **Kusur ve Konum:**
  - `(40, 620)–(1250, 1080)`: Yerdeki kızıl çiçekler cetvelle çekilmiş gibi 6 aşırı düzenli, eşit aralıklı paralel sıra oluşturuyor; bu da "her biri ayrı bir ölüm anısı" duygusunu kırıp tekrarlı AI deseni izlenimi veriyor. *(Shilda'nın arkadan duruşu `(1230, 420)–(1610, 1020)`, zambak toka tarafı, elbise ve temiz omuzu panoya tam uyumlu.)*
- **Düzeltme:** Mimariyi, ışık huzmesini ve Shilda'yı koruyarak zemindeki çiçekleri ızgara sıralardan çıkarıp doğal, düzensiz yoğunluklu (bazı yerlerde öbekleşen, farklı yönlere düşmüş) dağınık bir yayılıma rötuşla.

---

### 3. `cs03_subject_14` (1995 Kliniği)

#### `cs03_subject_14_s1.webp`
- **Puan:** 7.0/10 | **Karar:** `RÖTUŞ`
- **Parlaklık:** Tüm `0.2930` / Alt %28 **`0.1197`** (`< 0.12`, %41.3 siyah) | **480×270:** Masa üstü nesneler çok okunaklı, ancak alt kenar siyah banda kapanıyor.
- **Kusurlar ve Piksel Konumları:**
  1. **P1 — Alt %28 siyah bant:** `(0, 930)–(1920, 1080)` boyunca masa ön kenarı ve kolların altı neredeyse düz siyaha gömülmüş (`BOT28_L = 0.1197`, `%41.3` piksel `<10/255`).
  2. **P2 — Küçük spec farkı:** `(560, 610)–(690, 740)` sol elin başparmağı fotoğrafı tutmak yerine boşta duruyor (işaret ve orta parmak fotoğrafta). *(Not: Tüm 4 eldeki parmak sayıları 5'er parmak olarak doğrulandı; telefon, makaralı ses kayıt cihazı ve okunmaz el yazısı 1995 dönemine tam uyumlu, uydurma harf yok.)*
- **Düzeltme:** Masa ön kenarını ve kolların alt kısmını (`y: 780–1080`) ahşap doku ile ince ortam ışığı görünür olacak şekilde açıp alt %28 ortalamasını `>= 0.15`'e çıkar.

#### `cs03_subject_14_s2.webp`
- **Puan:** 5.5/10 | **Karar:** `RÖTUŞ`
- **Parlaklık:** Tüm **`0.7049`** / Alt %28 **`0.7283`** | **480×270:** Tüm setin yanında parlak beyaz bir kare gibi patlıyor; beyaz altyazı okunurluğu ciddi riskte.
- **Kusurlar ve Piksel Konumları:**
  1. **P0 — Aşırı parlaklık patlaması:** Tüm kare (`(0, 0)–(1920, 1080)`) `0.7049` gri ortalamayla hedefin (`0.21–0.32`) iki katından fazla. Fayanslar, boş polaroidler ve beyaz önlük çok yüksek tonda.
  2. **P2 — Tutarsız kulaklık kablosu:** Sol kulaklıktan (`(720, 560)–(270, 1080)`) düz tek kablo çıkarken sağ kulaklıktan (`(1190, 570)–(1920, 390)`) kalın spiral/helezon kablo çıkıyor; aynı 1990'lar kulaklığında iki farklı tip kablo mantıksız. *(Noroi yüzü, saçı, bakana göre sağ kırmızı / sol gri irisleri ve boş fotoğraflar çok iyi.)*
- **Düzeltme:** Çizimi koruyarak soğuk klinik karanlığı (düşük anahtarlı floresan vinyet + koyu yeşil-gri fayans ve grileşmiş kâğıt tonları) uygulayıp tüm parlaklığı `0.26–0.32` bandına indir; kulaklık kablolarını tek tip (yalnız sol taraftan tek düz ya da tek spiral kablo) olacak şekilde düzelt.

#### `cs03_subject_14_s3.webp`
- **Puan:** 6.5/10 | **Karar:** `RÖTUŞ`
- **Parlaklık:** Tüm `0.2268` / Alt %28 `0.1498` (%27.7 siyah) | **480×270:** Yansıma ve ifade iyi okunuyor, sol alt omuz koyu bir kütle.
- **Kusurlar ve Piksel Konumları:**
  1. **P1 — Ayna yansıması yön hatası:** Kamera Noroi'nin sol omzunun arkasından aynaya bakıyor. Ayna fiziğinde Noroi'nin kendi sol göğsündeki dikişli yara izi (`(980, 560)–(1035, 615)`) ve kırmızı sol gözü (`(1030, 360)`) aynada **ekranın sol tarafında** görünmelidir. Burada her ikisi de ayna çevirmesi unutularak ekranın sağında çizilmiş. *(Emin değilim notu: Spec'te Noroi'nin göz kuralı mutlak olarak "bakana göre sağdaki iris her zaman kırmızı" yazıldığı için göz rengi bilinçli stil tercihi olabilir; ancak göğüs yara izi ve yakayı açan el aynada net biçimde ters tarafta kalıyor.)*
  2. **P2 — Ön planda düz siyah omuz kütlesi:** `(0, 500)–(640, 1080)` bölgesindeki sırt/omuz neredeyse düz siyah; kumaş kıvrımı ve kenar ışığı zayıf. *(Yansımadaki el 5 parmak, temiz; dönem gereği bugünkü yırtık palto/atkı spec'le uyumlu.)*
- **Düzeltme:** Ayna içindeki yansımayı (en azından göğsün solundaki yara izini ve yakayı çeken eli — ekip ayna fiziğini esas alıyorsa gözle birlikte tüm yansımayı) yatay çevirerek düzelt; ön plandaki sol omuza soğuk pencere kenar ışığı ve kumaş dokusu ekle.

---

### 4. `cs04_night_1927` (1927 Gotik Tesis — Alev Yok, Işık Var)

#### `cs04_night_1927_s1.webp`
- **Puan:** 7.0/10 | **Karar:** `RÖTUŞ`
- **Parlaklık:** Tüm `0.2715` / Alt %28 `0.2643` | **480×270:** Tek kaçış noktalı koridor, beş saat ve uçtaki ışık çok güçlü okunuyor.
- **Kusurlar ve Piksel Konumları:**
  1. **P1 — 3. saatte 3 adet ibre (AI artefaktı):** `(680, 330)–(800, 465)` kadranında merkezden çıkan üç ayrı siyah ibre görünüyor (üstte ~14., ortada tam 15., altta ~17. dakika).
  2. **P1 — 1. ve 2. saatlerde yanlış akrep açısı:** 1. saatte (`(260, 210)–(430, 280)`) ve 2. saatte (`(570, 315)–(680, 365)`) yelkovan 14. dakikaya yakın olsa da akrep `~03:30–03:35` konumunda fazla aşağı eğilmiş. *(4. ve 5. saatlerde `(785, 395)–(905, 498)` ibreler küçük ve neredeyse yatay, 03:14 ayrımı zayıf ama uzaklık nedeniyle kabul edilebilir.)*
- **Düzeltme:** 3. saatteki fazla orta ibreyi tamamen sil; 1., 2. ve 3. saatlerde kısa akrebi `3` çentiğinin hemen altına (çeyrek saat aralığı kadar) kaldırarak tüm saatleri kesin `03:14` yap.

#### `cs04_night_1927_s2.webp`
- **Puan:** 9.0/10 | **Karar:** `KALIR`
- **Parlaklık:** Tüm `0.2672` / Alt %28 `0.2259` | **480×270:** Volan kilit, eldivenli eller ve dar camdan sızan ışık mükemmel.
- **Bulgular:** Sol el (`(420, 230)–(850, 630)`) 5 parmak, sağ el (`(1070, 230)–(1500, 630)`) 5 parmak; 1920'ler paltosu, eldiven dikişleri ve alevsiz soğuk-kızıl ışık spec'e tam uyumlu.
- **Düzeltme:** Bu karede değişiklik gerekmiyor; ancak `s3` yeniden çizilirken kapı camı bu karedeki dar yatay yarığa uydurulmalı.

#### `cs04_night_1927_s3.webp` *(Güncel `_r4` — Sıfırdan Sert Denetim)*
- **Puan:** 5.5/10 | **Karar:** `YENİDEN ÇİZ`
- **Parlaklık:** Tüm `0.2871` / Alt %28 `0.2550` | **480×270:** Silüet ve kompozisyon ilk bakışta okunaklı, ancak yakın incelemede yasak ihlali ve sahne içi kopukluklar netleşiyor.
- **Kusurlar ve Piksel Konumları:**
  1. **P0 — YASAK İHLALİ (Deride metalik zincir/kayış/askı):** `(520, 490)–(680, 720)` bölgesinde Shilda'nın açık omuz ve sırt derisinin üstünden geçen metalik zincirli omuz askısı ve çapraz ikinci sırt kayışı çizilmiş. `shilda_design_board.png` (Back / 3/4 Back) ve kesin ölçüt 1 uyarınca açık omuz/sırt derisi tamamen temiz olmalı.
  2. **P1 — `s2` ile kapı camı boyut tutarsızlığı:** `s2`'de kapının penceresi volan üstünde daracık yatay bir yarıkken, burada `(680, 80)–(1500, 650)` devasa kareye yakın bir pencereye dönüşmüş — iki kare aynı kapının iki yüzü gibi durmuyor.
  3. **P1 — Sol kol bağlantısı ve ellerde aşırı simetri/kemiklilik:** Sol el (`(760, 290)–(950, 520)`) ve sağ el (`(1230, 290)–(1430, 540)`) 5'er parmaklı olsa da birbirinin ayna kopyası gibi yelpaze biçiminde sert açılmış, el sırtında aşırı belirgin tendon/damar çizgileri var; sol kol (`(720, 460)–(850, 600)`) gövdenin önünden aşırı sıkışık ve kısa bağlanıyor.
  4. **P2 — Camın arkasındaki silüet fazla net:** Spec *"ışık yüzünden seçilmiyor"* diyor; burada `(920, 210)–(1250, 570)` kapüşonlu silüet parlak hale içinde çok keskin seçiliyor. *(Olumlu: Shilda'nın yüz profili, gümüş saçı ve sağ şakaktaki kızıl zambak toka doğru tarafta ve çok zarif.)*
- **Düzeltme:** Kareyi yeniden çiz (veya geniş alan inpaint ile yeniden kur): açık omuz ve sırt derisindeki tüm metalik zincir/kayış/askıları tamamen kaldırıp `shilda_design_board.png` Back görünümüne uydur; kapı penceresini `s2` ile tutarlı biçimde daha dar yatay bir gözetleme camına indirge; elleri asimetrik, daha zarif/yumuşak (tendon çizgileri abartısız) ve sol kolu doğal uzunlukta çiz; camın arkasındaki silüeti ışık parlaması içinde daha belirsiz bırak.

---

### 5. `cs05_memory_book`

#### `cs05_memory_book_s1.webp`
- **Puan:** 8.0/10 | **Karar:** `KALIR`
- **Parlaklık:** Tüm `0.2348` / Alt %28 `0.1986` | **480×270:** Atmosfer, Noroi ve uçan sayfalar çok iyi okunuyor.
- **Bulgular:** Noroi panoya uyumlu (sağ iris kırmızı, sol gri-mavi, fildişi yaka, bordo atkı, deri kayış, anahtar); kitaptaki elde (`(640, 810)–(830, 960)`) 4 uzun parmak görünür (başparmak altta doğal saklı), uçan sayfalarda uydurma harf yok. Videodan alındığı için diğer `1920×1080` karelere göre çizgi keskinliği biraz daha yumuşak.
- **Düzeltme:** Kullanıcının favorisi olduğundan korunur; ileride istenirse aynı kompozisyonun keskin 1920×1080 temiz çizimi üretilebilir.

#### `cs05_memory_book_s2.webp`
- **Puan:** 7.5/10 | **Karar:** `RÖTUŞ`
- **Parlaklık:** Tüm `0.2384` / Alt %28 **`0.1192`** (`< 0.12`) | **480×270:** Kitap ve eller çok net; alt kenarda Noroi'nin paltosu hafif fazla koyu.
- **Kusurlar ve Piksel Konumları:**
  1. **P2 — Alt %28 parlaklık sınır altında:** `(0, 778)–(1920, 1080)` bölgesi `0.1192` ile `0.12` hedefinin hemen altında (siyah bant değil, paltoda kıvrım çizgileri var ama çok koyu).
  2. **P2 — Sayfa çizimlerinde poz tekrarı:** `(840, 140)–(1450, 500)` arasındaki 6 ölüm eskizinin 5'i neredeyse birebir aynı sola-yönük yüzüstü yatış pozunun tekrarı (yalnız sağ ortadaki ters dönmüş). *(Her iki el 5'er parmak ve anatomik olarak temiz; sayfalarda okunur uydurma yazı yok.)*
- **Düzeltme:** Alt %28'deki paltoda kumaş kıvrımlarına hafif sıcak mum/kızıl kenar yansıması vererek `BOT28_L >= 0.14` yap; mümkünse sayfadaki 2–3 eskizin yatış açısını ve mekânını farklılaştır.

---

### 6. `cs06_new_horizon` ve `cs06_new_horizon_apart`

#### `cs06_new_horizon_s1.webp` *(Yeniden çizilmekte — Ek Kusur Denetimi)*
- **Puan:** 6.0/10 | **Karar:** `YENİDEN ÇİZ` *(kuyrukta)*
- **Parlaklık:** Tüm `0.2177` / Alt %28 `0.2246` | **480×270:** Ufuk, kızıl hilal ve katedral silüeti çok güçlü.
- **Ek Kusurlar (Bilinen Shilda elbise hatası dışında):**
  1. **P0 — Noroi yanlış pelerin/kıyafette:** `(560, 320)–(830, 930)` Noroi normal kömür yırtık palto + bordo atkı yerine **beyaz/açık gri Lanetli pelerin** giyiyor ve bordo atkısı hiç yok.
  2. **P1 — Boy oranı:** `(770, 380)–(980, 960)` insan formundaki Shilda (~178 cm) Noroi'den (179 cm) yaklaşık yarım baş kısa çizilmiş; neredeyse aynı boyda olmalılar. *(Zambak toka arkadan sağda doğru; bilinen kusur olarak Shilda eski bej seyahat pelerini/tuniği giyiyor.)*
- **Düzeltme:** Yeniden çizimde Shilda'yı `shilda_design_board.png` elbisesiyle ve Noroi ile neredeyse eşit boyda yaparken, Noroi'yi de beyaz pelerinden çıkarıp kömür rengi yırtık palto, fildişi yaka ve bordo atkıyla çiz.

#### `cs06_new_horizon_apart_s1.webp` *(Yeniden çizilmekte — Ek Kusur Denetimi)*
- **Puan:** 6.0/10 | **Karar:** `YENİDEN ÇİZ` *(kuyrukta)*
- **Parlaklık:** Tüm `0.2164` / Alt %28 `0.2342` | **480×270:** Kompozisyon ve atmosfer çok iyi.
- **Ek Kusurlar:**
  - **P0 — Noroi yanlış pelerin/kıyafette:** `(560, 320)–(830, 930)` `cs06_s1` ile aynı şekilde Noroi beyaz/açık gri Lanetli pelerin giyiyor, bordo atkısı eksik.
- **Düzeltme:** Yeniden çizimde Noroi'nin pelerinini kömür rengi yırtık palto + fildişi yaka + bordo atkıya çevir.

#### `cs06_new_horizon_s2.webp` ve `cs06_new_horizon_apart_s2.webp`
- **Puan:** 5.0/10 | **Karar:** `YENİDEN ÇİZ` *(her ikisi için aynı)*
- **Parlaklık:** Tüm **`0.1638`** / Alt %28 `0.2364` (`_apart`: Tüm **`0.1610`** / Alt %28 `0.2338`) | **480×270:** Çok karanlık, üst-sol büyük boş siyah gökyüzü, kuleler bulanık.
- **Kusurlar ve Piksel Konumları:**
  1. **P1 — Bulanık yer tutucu kırpımı:** Her iki kare de `s1`'in sağ üstünün büyütülmüş kırpımı (kenar gradyanı `0.58`, `s1`'in `3.85`'inin yedide biri); iki dosya neredeyse özdeş (`ortalama piksel farkı: 1.1`).
  2. **P1 — Aşırı karanlık gökyüzü:** Tüm kare ortalaması `0.16` (`< 0.21`), özellikle `(0, 0)–(900, 600)` neredeyse boş karanlık.
  3. **P2 — Spec eksikleri:** `CINEMATIC_SHOTS.md`'de istenen *"sis denizi"* alttan kırpılmış ve *"kulelerden birinde tek ışık yanıyor"* detayı yok.
- **Düzeltme:** `s1` kırpımı yerine 1920×1080 net yeni bir ufuk karesi çiz: kızıl hilal, bulut dokusu (`ALL_L ~0.22–0.26`), altta sis denizi, sivri kuleler ve kulelerin birinde tek yanan küçük ışık.

---

### 7. `fin02b_shard_pull` (Final — Kıymığın Çekilişi)

#### `fin02b_shard_pull_s1.webp`
- **Puan:** 6.5/10 | **Karar:** `RÖTUŞ`
- **Parlaklık:** Tüm **`0.3217`** (`> 0.32`) / Alt %28 `0.2979` | **480×270:** Uzanan el ve kapı kemeri çok okunaklı, ancak X'in alt silüeti tuhaf bir çadır gibi duruyor.
- **Kusurlar ve Piksel Konumları:**
  1. **P1 — X'in çadır/cüce silüeti:** `(400, 540)–(1450, 1030)` bölgesinde X'in giysisi yere üçgen çadır gibi serilip figürü kısa ve ayaksız gösteriyor; spec *"arkasında X belden yukarı, uzun 1920'ler paltosu"* diyor.
  2. **P1 — Parlaklık üst sınırı aşılmış:** Tüm kare `0.3217` (`> 0.32`); özellikle açık kapı arkasındaki bulutlu gök `(680, 30)–(1250, 420)` fazla parlak.
  3. *(Doğrulandı — kusur yok: `(700, 350)–(1000, 580)` 2.5× büyütmede X'in eldivenli uzanan eli net **5 parmak** — 1 başparmak + 4 parmak; yakadaki kızıl broş ve içi karanlık kapüşon `portrait_x.png` ile uyumlu.)*
- **Düzeltme:** Kamerayı belden yukarı yakınlaştırarak (veya X'in alt yarısını dik inen uzun 1920'ler paltosu silüetine dönüştürerek) çadır görünümünü gider; arka kapı ışığını ve taş zemini hafifçe koyulaştırıp `ALL_L`'yi `0.25–0.29` aralığına çek.

#### `fin02b_shard_pull_s2.webp`
- **Puan:** 8.0/10 | **Karar:** `KALIR`
- **Parlaklık:** Tüm `0.2830` / Alt %28 `0.2131` | **480×270:** Sıkılmış dişler, göğsü kavrayan el ve kızıl sızıntı çok güçlü okunuyor.
- **Bulgular ve Küçük Notlar:**
  - `(920, 310)–(1360, 730)`: El **5 parmak** (temiz anatomi), Noroi'nin kömür paltosu, fildişi yakası, bordo atkısı ve saçı panoya tam uyumlu.
  - Küçük spec sapması (P2): Spec *"iki eli göğsün solunda üst üste"* ve *"sahnenin tek ışığı parmak aralarındaki kızıl"* diyor; burada tek el var ve arka pencereler soğuk ışıkla aydınlık. Buna karşın görsel etki ve tutarlılık çok yüksek.
- **Düzeltme:** Bu hâliyle kalabilir; istenirse arka plan hafif karartılıp parmak arası kızıl kontrastı güçlendirilebilir.

#### `fin02b_shard_pull_s3.webp` *(Yeniden çizilmekte — Ek Kusur Denetimi)*
- **Puan:** 5.5/10 | **Karar:** `YENİDEN ÇİZ` *(kuyrukta)*
- **Parlaklık:** Tüm `0.3109` / Alt %28 `0.3074` | **480×270:** Boşluk, iki silüet ve ortadaki kıymık kompozisyonu güçlü; soldaki Shilda çok küçük ve yanlış giyimli.
- **Ek Kusurlar (Bilinen Shilda elbise/zambak hatası dışında):**
  1. **P0 — X'in eli eldivensiz görünüyor & broş yok:** `(1310, 460)–(1460, 580)` 3× büyütmede X'in uzanan eli 5 parmaklı ancak açık ten renginde (eldiven belli değil), yakasında kızıl broş yok ve giysisi 1920'ler paltosundan çok ortaçağ cübbesi gibi.
  2. **P1 — Noroi'de bordo atkı kayıp:** `(380, 500)–(640, 760)` Noroi'nin yırtık paltosu var ama bordo atkı ve fildişi yaka seçilmiyor.
  3. **P2 — Parlaklık üst sınıra çok yakın:** Tüm kare `0.3109`, alt %28 `0.3074`; spec *"çevresi bomboş karanlık, ikisi de neredeyse siyah silüet"* diyor, arka pencereler ve zemin biraz fazla aydınlık.
- **Düzeltme:** Yeniden çizimde Shilda'yı `shilda_design_board.png` elbisesi + kızıl zambakla çizerken, X'e koyu eldiven, 1920'ler paltosu ve yakada küçük kızıl broş ekle; Noroi'ye bordo atkı/fildişi yaka ipucu ver ve genel pozlamayı `~0.24` civarına çekerek kıymığı daha belirgin kıl.

#### `fin02b_shard_pull_s4.webp` *(Yeniden çizilmekte — Ek Kusur Denetimi)*
- **Puan:** 4.5/10 | **Karar:** `YENİDEN ÇİZ` *(kuyrukta)*
- **Parlaklık:** Tüm `0.2504` / Alt %28 `0.2410` | **480×270:** Ön plandaki yumruk ve arkadaki ikili yerleşimi çok iyi, ancak Shilda tanınmıyor.
- **Ek Kusurlar (Bilinen Shilda siyah tunik + zambak yokluğu dışında):**
  1. **P0 — Shilda yüzü model dışı:** `(410, 220)–(570, 380)` Shilda'nın yüzü sert/erkeksi kaş ve çene yapısında, `shilda_design_board.png`'deki zarif yüzle uyuşmuyor.
  2. **P1 — Noroi kıyafet eksikleri:** `(200, 360)–(460, 780)` Noroi'nin bordo atkısı ve fildişi yakası tamamen kayıp. *(Doğrulandı: Noroi'nin yerdeki sağ eli `(250, 690)–(380, 780)` 5 parmak, X'in ön plandaki yumruğu `(1180, 220)–(1820, 760)` 5 parmak — temiz.)*
  3. **P2 — Shilda elleri:** `(280, 310)–(430, 480)` her iki elde 4 parmak görünüyor (başparmaklar omuz/kol arkasında kalmış olabilir, emin değilim — yeniden çizimde tutuş netleştirilmeli).
- **Düzeltme:** Yeniden çizimde mevcut kamera/kompozisyonu ve X'in ön plandaki yumruğunu koru; Shilda'ya `shilda_design_board.png` yüzü, zarif elbisesi (açık omuz, dantel boyunluk, kat kat etek, deride zincirsiz) ve solda kızıl zambak tokasını ekle; Noroi'ye bordo atkı ve fildişi yaka koy.
