# v1.23 Sanat & Hareket Briefi — Ceset Taşıma (A2)

- **Sahip:** v5 (Sanat Yönetmeni) → **Üretici:** Astra (`gpt-6.3-astra`)
- **Kapsam:** Noroi'nin kendi ölü bedenini sırtında/omuzlarında taşıma animasyonları: `carry_idle` (4 kare), `carry_run` (8 kare), `carry_pickup` (4 kare), `carry_drop` (4 kare).
- **Staging Klasörü:** `docs/specs/refs/staging/v123/noroi_carry_idle/`, `noroi_carry_run/`, `noroi_carry_pickup/`, `noroi_carry_drop/`
- **Tuval & Ölçek:** **`96×96 px`**, taban **`y = 91`**, merkez **`x = 48`** (`104×128` dönüşümü: `+4 X, +31 Y`, taban `y = 122`). **0 yarı saydam piksel.**

---

## 1. Ne Var / Neden Kötü?

1. **Mevcut Sprite'lar Sahte Kopya:** Piksel fark analizine göre:
   - `assets/characters/noroi_motion/carry_idle/00..03.png`, `idle/00..03.png` ile yalnızca **60 piksel** (kutu `38,34..63,43`) farklıdır — yaka arkasına 2 ufak el ucu yapıştırılmış, gövde dimdik, dizler düz.
   - `assets/characters/noroi_motion/carry_run/00..03.png`, `run/00,02,04,06.png` ile yalnızca **55 piksel** farklıdır — aynı çubuk bacaklı dimdik koşu oynar.
2. **Ayrık Havada Yüzen Ceset (`corpse.gd:19`):** `CARRY_OFFSET := Vector2(-3, -50)` yüzünden yerde yatma pozu için çizilmiş `assets/props/body_echo.png` (`64×64`, **894 yarı saydam piksel!**) Noroi'nin kafasının üstünde katı bir tabak gibi havada süzülür; vücut omuza oturmaz, bacakları/kolları sarkmaz, adım darbesiyle salınmaz.
3. **Ağırlık Hissi Sıfır:** Bir insan bedenini (~65–70 kg, kendi öz ağırlığını) sırtında taşıyan karakter dik yürüyemez, dizlerini tam kilitleyemez ve koşuda havaya sıçrayamaz.

---

## 2. Hedef Görüntü & Mimari Karar

- **Duruş (İtfaiyeci / Omuz-Sırt Taşıması — Fireman's / Shoulder Drape):**
  - Ölü Noroi bedeni, canlı Noroi'nin **omuzları ve üst sırtı üzerine enine/çapraz yatırılmış** hâldedir:
    - Ölü bedenin **gövde kütlesi** canlı Noroi'nin sırt-omuz hattına (`y = 33..48`, `x = 34..56`) oturur; canlı Noroi'nin başı (`y = 26..42`, `x = 52..66`) yükün altından hafif öne/aşağı eğilmiş hâlde **net görünür** (bakanın sağındaki kırmızı iris `#C8324A` hâlâ okunur!).
    - Canlı Noroi'nin **iki kolu** göğüs/omuz hizasına kilitlenir (`el x = 60..64, y = 42..47`), ölü bedenin önden sarkan kol/bileğini ve diz arkasını sımsıkı tutar.
    - Ölü bedenin **cansız başı ve sarkan sol/arka kolu** Noroi'nin sırtından aşağı doğru **sarkar** (`x = 24..36, y = 46..68`); bu sarkan kol ve ölü pelerin uçları her adımda **1–2 kare gecikmeli sarkaç salınımı** yapar!
    - Ölü bedenin **dizden bükük cansız bacakları** Noroi'nin sırt-kalça arkasında (`x = 26..40, y = 40..62`) ağırlıkla aşağı sarkarak **tek parça ağır bir kütle** okunurluğu verir.
- **Kod Koordinasyon Notu (Kod Ajanına Raporlanacak):**
  - Ölü beden silueti doğrudan Noroi'nin `carry_*` karelerine gömülür (`0` ayrık kayma, `0` yarı saydam piksel).
  - `scripts/world/corpse.gd`: Taşınma sırasında (`is_carried()`) `corpse.sprite.visible = false` yapılır; eğer taşınan bedende fener çiçeği (`has_flower == true`) varsa yalnız küçük `red_flower.png` + `LanternLight` yükün sırt-omuz çıpasına (`Vector2(-10 * facing, -46)`) hizalanır.
  - `assets/characters/noroi.tres`: `carry_run` 4 kareden **8 kareye** (`11–12 fps`) çıkarılır; `carry_pickup` (4 kare, `loop=false`, `10 fps`) ve `carry_drop` (4 kare, `loop=false`, `10 fps`) eklenir.
  - `player_controller.gd:69,88`: `CARRY_SLOW = 0.9` (`157.5 px/s`) boşluk atlamasını koruduğu için korunabilir veya en fazla `0.75` (`131 px/s`) denenir; ancak görsel olarak **kısa sürüyen adım** (`7 px/kare` → `STRIDE_PX["carry_run"] = 10.5` veya `11.0`, `12 fps`) ile ağır ve zorlu tempo sağlanır (oyun 90 px boşluğu atlamayı kaybetmez).

---

## 3. Anatomik Koordinatlar (`96×96`, Taban `y = 91`, Betikle Doğrulanmış)

Tüm kemikler `walk_run_guide.md` ile birebir aynıdır (`Uyluk=13`, `Baldır=13`, `Gövde=19`, `ÜstKol=11`, `ÖnKol=11`; maks yuvarlama hatası ≤ `0.60 px`).

### 3.1 `carry_run` — 8 Karelik Ağır Yürüyüş (`13 fps`, `77 ms/kare`, döngü `0.62 s` — Yeniden Hesaplandı: `10 px/kare`)
**Kilit Fizik & Kaymasız Hız Kuralları (ANA THREAD DÜZELTMESİ uyumlu):**
- **Basan Ayak Kayması (`10.0 px/kare`):** Yakın ayak bileği `f0 (59,86) → f1 (49,87) → f2 (39,87) → f3 (30,84)` (adım başı **`~40 px`**, tam 8 kare = **`~80 px`**). `13 fps × 10.0 px/kare = 130.0 px/s` (veya `10.3 px/kare → 134 px/s`; `CARRY_SLOW ≈ 0.75–0.82`, 90 px boşluk testi geçtikten sonra kod tarafında güncellenir; `STRIDE_PX["carry_run"] = 10.0`).
- **Dizler Bükülü, Uçuş Karesi YOK:** Destek dizleri Contact/Down/Passing'de **`102.5°–137.4°`** bükülü kalır (`f3` parmak itişinde `161.1°` olurken ön ayak çoktan `(58,85)`'e inmiş, diz `122.5°` bükülüdür — iki ayak asla aynı anda yerden kesilmez!).
- **Gövde Eğimi:** **`24°–30°`** öne kambur (maks IK kemik sapması **`0.45 px`**).
- **Yük & Sarkan Kol Gecikmesi (1 kare faz farkı):** Noroi `f1/f5`'te çöktüğünde (`K y=67`), sırtındaki ceset kütlesi `f2/f6`'da en dip noktasına (`Δy_yük = +2 px`) vurur; arkadan sarkan cansız kolun bileği `f1→f2`'de öne-aşağı, `f3→f0`'da arkaya-yukarı sallanır.

| Kare | Poz | Süre (ms) | `K (x,y)` | Eğim | `O (x,y)` | `YD (x,y)` | `YB (x,y)` | Y.Diz ∠ | `UD (x,y)` | `UB (x,y)` | U.Diz ∠ | `YEl / UEl` (Yükü Tutar) | Ceset Sırt Merkezi & Sarkan Kol Ucu (Gecikmeli) |
|---|---|---:|---|---:|---|---|---|---:|---|---|---:|---|---|
| **f0** | Contact (Ağır) | 77 | `(47,65)` | `26°` | `(55,48)` | `(57,73)` | `(59,86)` | `137.4°` | `(43,77)` | `(32,84)` | `140.9°` | `(62,43)/(63,42)` | Yük `(45,39)` · Sarkan kol ucu `(28,62)` geriye doğru |
| **f1** | Down (Çöküş) | 77 | `(47,67)` | `30°` | `(57,51)` | `(56,76)` | `(49,87)` | `102.5°` | `(46,80)` | `(33,83)` | `107.4°` | `(64,46)/(65,45)` | Yük `(47,41)` (+2 px çöker) · Sarkan kol `(27,60)` `1f` geç yukarıda |
| **f2** | Passing (Ağır) | 77 | `(47,65)` | `27°` | `(57,49)` | `(48,78)` | `(39,87)` | `130.6°` | `(57,73)` | `(48,83)` | `86.7°` | `(63,44)/(64,43)` | Yük `(47,42)` (gecikmeli en dip!) · Sarkan kol `(31,65)` öne-aşağı salınır |
| **f3** | Push (Alçak İtiş) | 77 | `(47,65)` | `24°` | `(55,48)` | `(40,76)` | `(30,84)` | `161.1°` | `(58,72)` | `(58,85)` | `122.5°` | `(61,43)/(62,42)` | Yük `(45,39)` (hafif kalkış, uçuş YOK!) · Sarkan kol `(32,64)` |
| **f4** | Contact (Uzak) | 77 | `(47,65)` | `26°` | `(55,48)` | `(43,77)` | `(32,84)` | `140.9°` | `(57,73)` | `(59,86)` | `137.4°` | `(63,42)/(62,43)` | Yük `(45,39)` · Sarkan kol `(28,62)` |
| **f5** | Down (Çöküş) | 77 | `(47,67)` | `30°` | `(57,51)` | `(46,80)` | `(33,83)` | `107.4°` | `(56,76)` | `(49,87)` | `102.5°` | `(65,45)/(64,46)` | Yük `(47,41)` · Sarkan kol `(27,60)` |
| **f6** | Passing (Ağır) | 77 | `(47,65)` | `27°` | `(57,49)` | `(57,73)` | `(48,83)` | `86.7°` | `(48,78)` | `(39,87)` | `130.6°` | `(64,43)/(63,44)` | Yük `(47,42)` · Sarkan kol `(31,65)` |
| **f7** | Push (Alçak İtiş) | 77 | `(47,65)` | `24°` | `(55,48)` | `(58,72)` | `(58,85)` | `122.5°` | `(40,76)` | `(30,84)` | `161.1°` | `(62,42)/(61,43)` | Yük `(45,39)` · Sarkan kol `(32,64)` |

### 3.2 `carry_idle` — 4 Karelik Ağır Nefes (`6 fps`, `167 ms/kare`, döngü `0.67 s`)
| Kare | Poz | `K (x,y)` | Eğim | `O (x,y)` | `YD / YB` (∠) | `UD / UB` (∠) | `YEl / UEl` | Yük & Sarkan Kol |
|---|---|---|---:|---|---|---|---|---|
| **f0** | Nötr Yük | `(45,67)` | `26°` | `(53,50)` | `(56,75)/(52,87)` `107.6°` | `(49,79)/(39,87)` `110.2°` | `(61,45)/(62,44)` | Yük `(43,41)` · Sarkan kol `(29,65)` |
| **f1** | Derin Nefes | `(45,66)` | `24°` | `(53,49)` | `(55,74)/(52,87)` `115.7°` | `(49,78)/(39,87)` `113.6°` | `(60,44)/(61,43)` | Omuz `1 px` kalkar, yük `(43,40)` |
| **f2** | Ağır Veriş | `(45,68)` | `28°` | `(55,52)` | `(56,75)/(52,87)` `104.0°` | `(50,80)/(39,87)` `99.9°` | `(62,46)/(63,45)` | Dizler `1 px` çöker, yük `(45,43)` · Kol `(28,66)` |
| **f3** | Toparlanma | `(45,67)` | `26°` | `(53,50)` | `(56,75)/(52,87)` `107.6°` | `(49,79)/(39,87)` `110.2°` | `(61,45)/(62,44)` | Yük `(43,41)` · Sarkan kol `(29,65)` |

### 3.3 `carry_pickup` — 4 Karelik Kaldırma (`10 fps`, tek sefer `0.40 s`)
| Kare | Aşama | Süre | `K (x,y)` | Eğim | `O (x,y)` | `YD / YB` (∠) | `UD / UB` (∠) | `YEl / UEl` | Ceset Konumu |
|---|---|---:|---|---:|---|---|---|---|---|
| **f0** | Derin Çöküş & Kavrama | 100 ms | `(43,76)` | `42°` | `(56,62)` | `(56,75)/(52,87)` `67.2°` | `(50,87)/(37,87)` `57.5°` | `(62,80)/(65,78)` | Ceset zeminde (`y=77..91`), Noroi koltuk altından kavrar |
| **f1** | Dize Çekme (Zorlanma) | 100 ms | `(44,73)` | `38°` | `(57,59)` | `(57,75)/(52,87)` `76.1°` | `(51,84)/(38,87)` `70.5°` | `(66,68)/(68,66)` | Ceset yerden `12 px` kopar, bacakları hâlâ yere sürter |
| **f2** | Omuza Savurma | 110 ms | `(45,70)` | `32°` | `(55,54)` | `(57,75)/(52,87)` `90.0°` | `(51,82)/(39,87)` `86.1°` | `(65,51)/(66,49)` | Ceset omuz hizasına yükselir, cansız kollar savrulur |
| **f3** | Oturma (`carry_idle f0`) | 90 ms | `(45,67)` | `26°` | `(53,50)` | `(56,75)/(52,87)` `107.6°` | `(49,79)/(39,87)` `110.2°` | `(61,45)/(62,44)` | Yük omuza tam oturur (`corpse_drag` SFX + küçük toz) |

### 3.4 `carry_drop` — 4 Karelik Bırakma (`10 fps`, tek sefer `0.40 s`)
| Kare | Aşama | Süre | `K (x,y)` | Eğim | `O (x,y)` | `YD / YB` (∠) | `UD / UB` (∠) | `YEl / UEl` | Ceset Konumu |
|---|---|---:|---|---:|---|---|---|---|---|
| **f0** | Öne Devirme | 90 ms | `(45,69)` | `34°` | `(55,53)` | `(57,75)/(53,87)` `98.1°` | `(50,81)/(38,87)` `93.9°` | `(67,56)/(68,54)` | Yük omuzdan öne kayar, kollar ağırlığı frenler |
| **f1** | Kontrollü İndirme | 110 ms | `(44,75)` | `42°` | `(57,61)` | `(57,75)/(53,87)` `71.6°` | `(50,87)/(37,87)` `63.4°` | `(64,76)/(67,74)` | Ceset diz hizasına iner, ayaklar yere değer |
| **f2** | Zemine Bırakma | 100 ms | `(45,73)` | `34°` | `(55,57)` | `(58,75)/(52,87)` `72.2°` | `(51,85)/(38,87)` `72.2°` | `(65,72)/(63,73)` | Ceset zemine oturur (`y=91`), 2–3 px toz parçacığı |
| **f3** | Doğrulma (`idle`'a geçiş) | 100 ms | `(47,63)` | `10°` | `(49,44)` | `(54,74)/(52,87)` `138.8°` | `(49,76)/(42,87)` `138.8°` | `(54,65)/(50,65)` | Omuzlar rahatlar, `idle/00`'a pürüzsüz bağlanır |

---

## 4. Kesin Palet (Hex) — Canlı Noroi vs. Taşınan Beden Ayrımı

İki beden üst üste bindiğinde **siluet karışıklığı olmaması** için taşınan ölü beden Noroi'nin paletinin **1 kademe soğuk/küllü** tonuyla çizilir:

| Rol | Hex | Kullanım |
|---|---|---|
| Ortak Dış Kontur | `#221B27` | 1 px keskin kontur, canlı ve ölü beden ayrım sınırı |
| Canlı Noroi Yakın Bacak/Palto | `#493F51` / `#5E5870` | Okunur canlı hareket katmanı |
| Canlı Noroi Saç / Pelerin | `#C4AEB3` / `#E0C9CC` | Canlı baş öne çıkar |
| Canlı Noroi Kırmızı İris (bakanın sağı) / Atkı | `#C8324A` / `#7E2D3A` | Yalnız canlı Noroi'de kırmızı iris; ölü bedenin gözü kapalı/gölgeli |
| Ölü Beden Palto (Küllü Koyu) | `#2B2433` / `#3B3345` | Canlı omuzdan ton adımıyla ayrılır |
| Ölü Beden Pelerin / Saç (Soluk Gri-Lila) | `#8B7E8E` / `#AB98A9` | Canlı Noroi'nin `#E0C9CC` saçından belirgin biçimde soluk/soğuk |
| Ölü Beden Kuru Atkı İzi | `#521D29` | Koyu kan kurusu, canlı atkıyla yarışmaz |

---

## 5. YASAK Listesi

- `idle` veya `run` karelerini kopyalayıp omuz arkasına el yapıştırmak **KESİNLİKLE YASAK**.
- Dimdik sırt (`eğim < 20°`) veya düz bacak (`diz açısı > 140°`) ile taşıma **YASAK**.
- `carry_run` içinde iki ayağın birden yerden kesilmesi (uçuş karesi) **YASAK**.
- Ölü bedeni kafa üstünde tepsi gibi/iki el yukarıda komik biçimde taşımak **YASAK** (omuz-sırt teması zorunlu).
- Ölü bedende açık/parlayan kırmızı göz **YASAK** (ölü baş eğik ve gölgeli).
- Yarı saydam piksel (`0 < alpha < 255`) ve `body_echo.png`'deki 894 anti-alias pikselinin taşınması **YASAK**.

---

## 6. Kabul Ölçütü

1. `carry_idle` ve `carry_run` tek bir durgun kareye bakıldığında bile ("gölge testi") sırtında ağır bir insan bedeni taşıyan kambur silueti 1 saniyede okunur.
2. Tüm `carry_run` karelerinde her iki diz `86°–134°` arasında bükülü, gövde `24°–30°` öne eğik, sarkan cansız kol ve yük `1` kare gecikmeli salınır.
3. `carry_pickup` → `carry_idle` → `carry_run` → `carry_drop` geçişlerinde canlı Noroi'nin baş/omuz/bot ölçeği ve kemik uzunlukları sabit kalır (`≤ 0.60 px` sapma).
4. `semi_alpha = 0`, neon oranı `≤ %1.5`, taban `y = 91` (`[90..91]`), `thematic_canon_audit.gd failures=0`.


---

## ANA THREAD DÜZELTMESİ (2026-12-22, yukarıdakiyle çelişirse bu geçerli)

- **Adım boyu:** Tablo 7 px/kare çiziyor, oyunda ise hız 157,5 px/s (`SPEED 175 × CARRY_SLOW 0.9`). 12 fps'te 7 px/kare = 84 px/s, yani ayak neredeyse iki kat hızla kayar. `STRIDE_PX` değerini büyütmek bunu gizlemez. `carry_run` tablosu **10–11 px/kare** basan ayak kaymasıyla yeniden hesaplanacak (hedef 13 fps, 130–143 px/s, `CARRY_SLOW` 0,75–0,82). Dizler bükülü, uçuş karesi yok. Kod tarafında 90 px boşluğun bedenle hâlâ atlanabildiği testle gösterilmeden `CARRY_SLOW` düşürülmez.
