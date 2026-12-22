# v1.23 Oda & Prop Briefi — ODA 02: Gözlem Balkonu (`awakening_balcony`) (R1)

- **Sahip:** v5 (Sanat Yönetmeni) → **Üretici:** Astra (`gpt-6.3-astra`)
- **Referans Görüntü (Mevcut):** `~/.cache/trr_qa/base/02_awakening_balcony.png`
- **Ölçü Alınacak İyi Komşu Odalar:** `~/.cache/trr_qa/base/01_awakening.png` (`assets/backgrounds/awakening/far.png`), `03_awakening_passage.png` (`decay/far.png`), `21_mirrors_reverse.png` (`mirrors/far.png`)
- **İlgili Sahne / Betikler:** `scenes/rooms/awakening_balcony.tscn` (`room_width=960`, `floor_gaps=(580, 800)`), `scripts/world/room_backdrop.gd` (`_draw_balcony`), `scripts/world/blood_thorn.gd` (`_draw_plank`, `bridge_plank_width=80`), `scripts/world/room_atmosphere.gd:94-108`

---

## 1. Ne Var / Neden Kötü?

1. **Pencere Arkaları Boş ve Prosedürel Slop (`02_awakening_balcony.png`):**
   - `room_atmosphere.gd:94` balkonda boyalı `ParallaxFar/Mid/Front` katmanlarını kapatıp yalnızca `room_backdrop.gd:_draw_balcony()` içindeki vektörel çizimi gösteriyor.
   - Sonuç: 3 adet düz renk kemer, üstlerinde çubuk-daire şeklinde kaba prosedürel gül-pencere çizgisi (`draw_arc` + `draw_line`), kemerlerin ardında ise **hiçbir mimari/hikâye içeriği olmayan dümdüz siyah boşluk** ve 5 adet yatay yarı saydam dikdörtgen sis bandı. `01_awakening.png` ve `03_awakening_passage.png`'deki zengin piksel taş işçiliğiyle hiç örtüşmüyor.
2. **Bedenin Köprü Olması Görseli Saçma (`blood_thorn.gd:_draw_plank`):**
   - `x = 580..800` arasındaki **220 px boşlukta**, ölünce `anchor_x = 690, anchor_y = 288` noktasına konan `body_echo.png` (`64×64`, 894 yarı saydam piksel) altında `_draw_plank()` ile çizilmiş **80 px genişliğinde çizgi-film köpek kemiği** (iki ucunda `draw_circle` yumruları olan bej dikdörtgen!) havada asılı duruyor.
   - Hem fiziksel olarak boşluğun ortasında destek olmadan havada duran bir kemik kalas saçma görünüyor, hem de karanlık psikolojik trajediyi komikleştiriyor.

---

## 2. Hikâye Bağlamı (17 Haziran 1927, 03:14 — Donmuş Boşluk)

`CANON_SPINE_2026.md` K-03, K-04 ve §1.2 gereği:
- Tesis **yeraltında değil, boşlukta asılıdır**; dışarıda **gökyüzü, ay, yıldız, şehir veya bulut YOKTUR**.
- Kırılma anı olan **17 Haziran 1927, saat 03:14**'te Çekirdek eşiği aştığında tesisin dışı kopmuş ve zaman donmuştur.
- Balkon dürbünü (`awakening_balcony.tscn:36-47`): *"Merceğin ötesinde zemin yok. Bina bir boşluğun ortasında duruyor."* · Balkon mektubu: *"Burada gökyüzü yok ama tavan ışıkları gece gibi parlıyor."*

### Pencere Ardında Ne Görünüyor?
Üç büyük sivri gotik kemerin ardındaki uçsuz bucaksız mor-siyah boşlukta **03:14 kırılmasında kopup havada donmuş kalmış tesisin diğer kanatları** görünür:
- **Sol Kemer (`x=40..280`):** Boşlukta asılı kalmış, alt yarısı kopmuş eski bir **1927 taş destek payandası ve kırık demir yürüyüş köprüsü**; köprüden kopan 5–6 keskin taş bloğu ve cam kırığı **havada tamamen hareketsiz donmuş**.
- **Orta Kemer (`x=360..600`):** Çok uzakta, boşluğun ortasında asılı duran **tesis gövdesinin silueti** — dev kırık bir saat/gözlem kulesinin karanlık kemeri ve aşağı doğru dipsiz boşluğa sarkan 3 ince **demir çapa zinciri**; üst sol boşluktan süzülen çok kısık, soğuk lila-kül kırılma pususu (`#35263B` → `#17121C`, ay/yıldız değil!).
- **Sağ Kemer (`x=680..920`, boşluk/uçurumun arkası):** Çökmüş balkon kenarıyla uyumlu olarak aşağıya doğru kırılmış taş kemer ayağı, karanlık boşluğa uzanan kopuk demir korkuluklar ve dipten yükselen ağır soğuk sis katmanı (sert piksel dither / kademeli bantlar, yumuşak blur yok).

---

## 3. "Bedenin Köprü Olması" — İnandırıcı ve Ağırbaşlı Tasarım

`x = 580..800` arasındaki `220 px` boşluk artık boş bir delikte yüzen kemik kalas olmayacak; **iki aşamalı mimari + organik-lanet köprü** olacak:

1. **Boşluk Kenarları — Yıkılmış Demir-Taş Balkon Kalıntısı (Kalıcı Oda Katmanı):**
   - Sol uçurum (`x = 580..648`) ve sağ uçurum (`x = 732..800`) kenarlarından boşluğa doğru **çökmüş taş kiriş çıkıntıları ve bükülmüş paslı demir korkuluk çubukları** uzanır (görsel olarak kırık balkonun devamı — **çarpışma boşluğu yine `580..800` korunur**, yalnız ortadaki `84 px`'lik ana kopukluk açıkça "tek bedenin kapatabileceği aralık" olarak okunur).
2. **Ölüm Sonrası Beden Köprüsü (`corpse_bridge.png`, `96×44 px`, `anchor_x=690, anchor_y=288`):**
   - Noroi `BridgeThorn`'a dokunup öldüğünde, dipten yükselen **koyu demir-kızıl lanet dikenleri/kökleri** (`#221B27`, `#521D29`, `#7E2D3A`) boşluğun iki kırık demir ucu arasında gergin bir **beşik/ağ kemeri** örer.
   - Noroi'nin ölü bedeni bu koyu diken kemerinin üstüne **yatay ve ağırbaşlı biçimde** uzanır (sırt üstü değil, hafif yan-yüzükoyun; soluk kül-beyazı yırtık pelerini `#AB98A9` / `#8B7E8E` köprünün altından aşağı doğru 12–16 px sarkar, başı dingin biçimde eğik, çizmeleri ve omuzları kırık taş/diken beşiğiyle kenetlenir).
   - Üst yürünebilir hat (`y = 273`, mevcut `fy - 15` ile birebir uyumlu, `84 px` genişlik) pelerinin ve koyu paltonun düzleşmiş sırt/kiriş hattıyla doğal bir geçit oluşturur; 2–3 ufak koyu kırmızı zambak yaprağı (`#7E2D3A`) diken düğümünden çıkar.
   - **Karşılaştırma:** Oyuncu kendi bedeninin üstünden geçerken komik bir kemik değil, *kendi fedakârlığının sessiz, ağır, kutsal bir izini* görür.

---

## 4. Kesin Palet (Hex) — `01_awakening.png` ile Tek Sanat Dili

| Rol | Hex | Kullanım |
|---|---|---|
| Dipsiz Boşluk / Kontur | `#17121C` / `#221B27` | Arka boşluk tabanı, kemer gölgesi, 1 px piksel kontur |
| Uzak Tesis Silueti | `#241B2B` / `#35263B` | 03:14'te donmuş uzak kule, köprü, havada asılı taşlar |
| Arka Boşluk Pusu | `#47334B` | Çok kısık soğuk mor-lila atmosfer ayrımı (uzak silueti ayırır) |
| Balkon Taş Gövde | `#322A39` / `#493F51` | Ön kemer ayakları, taş örgüsü, korkuluk balusterleri |
| Taş Kenar Işığı | `#81677B` / `#AB98A9` | Üst-sol kemer yontusu, aşınmış küpeşte, donmuş cam parıltısı |
| Paslı Demir / Diken Köprü | `#2A1A22` / `#521D29` | Çökmüş balkon demiri, alttan yükselen diken beşiği |
| Lanet / Zambak Vurgusu | `#7E2D3A` / `#9E3B4B` | Diken damarları, tek tük kırık zambak taç yaprağı |
| Köprü Beden Pelerini | `#8B7E8E` / `#C4AEB3` | Aşağı sarkan soluk kumaş (canlı Noroi'den 1 ton soluk) |

---

## 5. Boyut, Katman ve Dosya Adları

| Dosya Adı | Boyut (px) | Katman / `z_index` | Not |
|---|---:|---:|---|
| `assets/backgrounds/awakening/balcony_arch.png` | **`960×360`** | `RoomArchitecture` (`z = -6`) | Tam oda genişliği boyalı taş kemer + 03:14 donmuş boşluk manzarası + kırık taş korkuluk (prosedürel `_draw_balcony()` yerine) |
| `assets/backgrounds/awakening/balcony_void_far.png` *(opsiyonel parallax)* | **`640×360`** | `ParallaxFar` (`z = -7`, `scroll_scale=0.15`) | Eğer derinlik parallax'ı istenirse uzak donmuş tesis + asılı parçalar ayrı katman |
| `assets/props/balcony_gap_ruin.png` | **`240×72`** | `Decor` (`z = 1`), `pos=(690, 316)` | `x=580..800` boşluğunun iki kırık taş-demir çıkıntısı (ortada 84 px açık boşluk) |
| `assets/props/corpse_bridge.png` | **`96×44`** | `BridgePlank` (`z = 1`), `pos=(690, 280)` | Diken-demir beşiği + yatay uzanmış ağırbaşlı Noroi bedeni (karikatür kemik `_draw_plank()` ve ayrı `body_echo.png` üst üste binmesini kaldırır) |

- **Kod Ajanına Not:** `awakening_balcony.tscn` içine `RoomArchitecture` (veya `room_backdrop.gd` yerine doku) bağlanacak; `blood_thorn.gd` `bridge_plank_width > 0` iken `_draw_plank()` yerine `corpse_bridge.png` `Sprite2D` çizecek ve köprü sabitlendiğinde çakışan `body_echo.png` gizlenecek.

---

## 6. YASAK Listesi

- Pencere ardında **ay, yıldız, bulut, gökyüzü, modern şehir, orman veya gün ışığı** KESİNLİKLE YASAK (kanon: tesis boşlukta asılı).
- Prosedürel vektör `draw_arc` gül-pencere ve düz siyah boşluk **YASAK**.
- Karikatür **köpek kemiği kalas** (`_draw_plank`) veya havada desteksiz yüzen tahta **YASAK**.
- Abartılı kan gölü, parçalanmış gore ceset **YASAK** (ağırbaşlı, bütün, pelerinli trajik siluet).
- Yarı saydam piksel (`0 < alpha < 255`) ve yumuşak airbrush sis **YASAK** (sis sert piksel bant/dither ile yapılır).

---

## 7. Kabul Ölçütü

1. `02_awakening_balcony.png` ile `01_awakening.png` yan yana konduğunda aynı sanatçının elinden çıkmış tek gotik taş işçiliği ve piksel yoğunluğu görülür.
2. Pencere ardında 17 Haziran 1927 03:14 kırılmasında kopmuş tesis parçalarının boşlukta donmuş olduğu tek bakışta anlaşılır; gökyüzü/yıldız/şehir yoktur.
3. Köprü kurulduğunda (`x=580..800`) Noroi'nin bedeni iki kırık balkon kenarı arasında diken-demir beşiğiyle fiziksel olarak desteklenmiş, ağırbaşlı ve üstünden yürünebilir görünür; çarpışma (`y=273`, genişlik `80–84 px`) dokunun üst hattıyla birebir örtüşür.
4. Tüm yeni PNG'lerde `semi_alpha = 0`, neon oranı `≤ %1.5`.


---

## ANA THREAD DÜZELTMESİ (2026-12-22, yukarıdakiyle çelişirse bu geçerli)

- **Yanlış basamak yasağı:** Zemin çarpışması 580..800 arasında YOK. Kırık balkon çıkıntıları basılabilir görünmeyecek: üst kenarları yürüme hattının en az 18 px altında, aşağı doğru dik kırılmış, üstleri sivri demir ve moloz. Oyuncu çıkıntıya basmayı deneyip düşerse bu çizim hatasıdır. Yürünebilir görünen tek şey beden köprüsü olur ve çizilen üst hattı çarpışma genişliğiyle birebir aynıdır.
