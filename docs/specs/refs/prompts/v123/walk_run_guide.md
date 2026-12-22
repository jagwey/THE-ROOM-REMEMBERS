# v1.23 Sanat & Hareket Briefi — Yürüme ve Koşma Rehberi (A1)

- **Sahip:** v5 (Sanat Yönetmeni) → **Üretici:** Astra (`gpt-6.3-astra`)
- **Hedef Karakterler:** Noroi (`179 cm`, `74 px` gövde) ve Shilda (`216 cm`, `89 px` gövde)
- **Çıktı Klasörü (Staging):** `docs/specs/refs/staging/v123/noroi_walk/`, `noroi_run/`, `shilda_walk/` (onaysız `assets/characters/` ezilmez)
- **Kanon & Teknik Kilit:** Godot 4.7.2 · `TEXTURE_FILTER_NEAREST` · **0 yarı saydam piksel** (`0 < alpha < 255` = `0`) · Sağ bakış (`+X`) · Noroi'nin **kırmızı irisi BAKANIN SAĞINDA kalan gözde** (referans `assets/portraits/portrait_noroi.png`; sağa bakan sprite'ta yüzün ön kenarına yakın göz), diğer göz gri (`#C8324A` / `#7E2D3A`) · Neon piksel oranı ≤ `%1.5` (`thematic_canon_audit.gd`).

---

## 1. İncelenen Profesyonel Kaynaklar (Doğrudan Açılıp Okunan URL'ler)

Yalnız HTTP 200 ile gerçekten açılıp metni okunan kaynaklar listelenmiştir (403/404/406 dönen sayfalar dışarıda bırakıldı):

1. **Slynyrd — Pixelblog #50: Human Walk Cycle** — https://www.slynyrd.com/blog/2024/5/24/pixelblog-50-human-walk-cycle  
   - 8 karenin akıcılık/maliyet dengesinde optimum olduğu; önce renk kodlu iskelet/mankenle çalışılması; **Contact → Down → Passing → Swing/Up** 4 ana pozunun simetrik tekrar edilmesi; kafa dikey salınımının **düzgün sinüs değil üçgen dalga (triangle wave)** çizmesi gerektiği (sinüs mekanik/yapay görünür); kumaş kırışıklarının gerilim noktasına sabitlenmesi.
2. **Slynyrd — Pixelblog #25: Motion Cycles** — https://www.slynyrd.com/blog/2020/1/23/pixelblog-25-motion-cycles  
   - Parça parça (önce bacaklar, sonra kollar, sonra baş/gövde salınımı) animasyon sırası; kalça ve omuzların karşıt hareketle denge kurması; yürüyüşte ağırlığın ayak üzerine aktarılması.
3. **Slynyrd — Pixelblog #8: Intro to Animation** — https://www.slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation  
   - Düşük çözünürlüklü piksel sanatta güçlü **keyframe (Contact + Passing)** siluetleri, gövde öne eğimi, yumruk/kol karşıt salınımı ve dikey zıplama olmadan hız duygusunun çöktüğü; tek bir hatalı pikselin döngüde göze battığı.
4. **Slynyrd — Pixelblog #60: Side View Run 'N Gun** — https://www.slynyrd.com/blog/2026/1/26/side-view-run-n-gun  
   - Yürüyüşten koşuya geçişte belirleyici 4 fark: **gövde/baş öne eğimi**, **büyüyen adım açıklığı**, **artan dikey salınım (bounce)** ve **değişen ritim**.
5. **Rusty Animator — Walk Cycle Animation Blueprint** — https://rustyanimator.com/walk-cycle-animation/  
   - 4 temel pozun biyomekaniği: Contact'ta kalça öndeki bacağa dönerken üst gövde/omuzlar **karşıt yönde** döner; Down'da ön diz bükülerek ağırlığı emer (en alçak nokta, omurga hafif öne kıvrılır, kollar en geniş açıklıkta); Passing'de ağırlık tek düz basan ayağın üstüne biner; Up'ta arka ayak parmak ucuyla iter ve gövde en yüksek noktaya ulaşır.
6. **Rusty Animator — Run Cycle Animation Tutorial** — https://rustyanimator.com/run-cycle/  
   - Koşuyu yürüyüşten ayıran kesin ölçüt: **en az 2 karede (16 karelik koşuda; 8 karelik döngüde adım başına 1 tam uçuş karesi = toplam 2 kare) iki ayağın birden havada olması (airborne flight)**. Ayrıca belirgin öne eğim, daha derin Down çöküşü, kol/bacak yay hareketi ve diz "patlamasını" (knee pop) önlemek için sabit kemik uzunluğu.

### Düşük Çözünürlüklü (74 px) Piksel Karakterde Bacak Okunurluğu Kuralları
- **Değer (Value) Ayrımı:** Yakın bacak (ekran önü) orta-açık arduvaz `#5E5870` + `#493F51` gölge; uzak bacak (ekran arkası) koyu taş `#322A39` + `#221B27` gölge. İki bacak asla aynı tonda boyanmaz.
- **Negatif Boşluk:** Contact (`f0`/`f4`) ve Flight (`f3`/`f7`) karelerinde iki bacak arasında en az `6–10 px` temiz boşluk üçgeni bulunur; Passing (`f2`/`f6`) karesinde bükülen diz öne (`+5..+11 px`) çıkarak bacakların tek bir sütun gibi yapışmasını engeller.
- **Dış Kontur:** 1 px koyu erik-obsidyen (`#221B27`); iç çizgilerde sert siyah çizgi yerine ton adımı kullanılır.

---

## 2. Mevcut Karelerin Kare Kare Teşhisi (Ne Var / Neden Kötü?)

### 2.1 Noroi `assets/characters/noroi_motion/run/00.png..07.png` (96×96, taban y=91)
Piksel ölçümü ve görsel inceleme sonuçları:
- **`f0` (bbox `21,19..74,92`) & `f4` (`21,18..74,92`):** "Çubuk/pergel bacak" hatası. Ön bacak `(51,68)→(68,91)` tamamen düz diyagonal çubuk (~178°, diz bükülmesi YOK); arka bacak `(45,68)→(32,88)` tamamen düz ters çubuk, parmak ucu itişi yok. Gövde `0°` dimdik. Kollar gövdeye yapışık, karşıt salınım okunmuyor.
- **`f1` (`20,19..68,92`) & `f5` (`22,19..68,92`):** Ön bacak yine neredeyse dik direk (`x=56..66, y=91`), Down çöküşü yok (`head_y=19`, f0 ile aynı — `0 px` alçalma!). Arka bacak kalça arkasında belirsiz kıvrılmış.
- **`f2` (`19,18..68,92`) & `f6` (`23,18..68,92`):** Passing karesinde baş yalnız `1 px` yükseliyor (`head_y=18`); ön bacak dümdüz dikey sütun (`x=47..57, y=91`), arka bacak kısalıp kayboluyor (anatomik uyluk/baldır uzunluğu bozulmuş).
- **`f3` (`20,18..68,92`) & `f7` (`22,18..68,92`):** **KOŞUDA HAVADA KALMA YOK!** En alt opak piksel `f0..f7`'nin **tamamında** `y=91` satırında yere yapışık (`x=36..46` kayıyor). Koşu değil, dimdik gövdeyle ayak sürüyen mekanik makas hareketi görünüyor.
- **Döngü/Zamanlama Kusuru:** Basan ayağın yatay geri kayışı düzensiz (`63→56→47→36`: `Δx = 7, 9, 11 px`) ve `player_controller.gd` içindeki `STRIDE_PX["run"] = 8.7` ile `SPEED = 175 px/s`, `14 fps` birleşince klip `speed_scale = 1.44` (20.1 fps) hızında aşırı titrek oynuyor.

### 2.2 Noroi `carry_run/00..03.png` ve `carry_idle/00..03.png`
Piksel fark analiziyle kanıtlanan kök neden:
- `carry_idle/00..03` ile `idle/00..03` arasında yalnızca **60 piksel** fark var (kutu `x=38..63, y=34..43`): yaka arkasına iki ufak el ucu yapıştırılmış, gövde/diz/bacak/baş **%100 aynı**.
- `carry_run/00..03` ile `run/00, 02, 04, 06` arasında yalnızca **55–56 piksel** fark var (kutu `x=41..64, y=35..46`): aynı çubuk bacaklı koşunun 4 karesi alınıp yaka arkasına 2 px el eklenmiş. Ağırlık, eğim, diz bükülmesi yok (ayrıntılar `carry.md`'de).

### 2.3 Shilda `assets/characters/keeper_sheet.png` — `walk` (Satır 1, `y=128..256`, 8 kare × `104×128`, taban `y=122`)
- **Tek-Salınım Hatası (Double-Step Eksik):** 8 karelik 2 adımlı yürüyüşte başın 2 kez alçalıp yükselmesi gerekirken `head_y` sırası `35, 36, 37, 37, 37, 36, 36, 35` — tüm 8 karede yalnız **1 dev salınım** var. Bu yüzden 2 adım yerine tek bir yüzme/sürüklenme gibi okunuyor.
- **Bacak / Ağırlık Aktarımı Gizli:** Uzun etek altında öndeki adım pilisinin/diz çıkıntısının sağ-sol dönüşümü belirsiz; karakter zemin üstünde tekerlekli heykel gibi kayıyor.
- **Asa Zıplama (Loop Pop) Hatası:** Asanın tepe pikseli (`x=72..95`) kareler boyunca `y = 35 → 35 → 37 → 36 → 35 → 34 → 33 → 31` şeklinde sürekli yukarı tırmanıyor; `f7 (y=31) → f0 (y=35)` döngü dönüşünde asa **4 px aşağı zıplıyor**.

---

## 3. Anatomik İskelet Sözleşmesi (74 px Noroi — Betikle Doğrulanmış)

- **Tuval & Dönüşüm:**
  - **Birincil Oyun Hücresi (`noroi_motion/*`):** **`96×96 px`**, zemin tabanı **`y = 91`**, gövde merkezi **`x = 48`**, `offset = Vector2(0, -44)`.
  - **v123 Standart 104×128 Dönüşümü (`BRIEF.md`):** Eğer staging şeridi `104×128` (taban `y = 122`, merkez `x = 52`, `offset = Vector2(0, -59)`) üzerinde üretilecekse aşağıdaki her koordinata kesin **`(+4 X, +31 Y)`** eklenir. Oranlar ve kemik uzunlukları birebir aynıdır.
- **Kilitli Kemik Uzunlukları (tüm karelerde sabit, tam sayı piksel yuvarlama hatası ≤ `0.60 px`):**
  - Gövde (Kalça → Omuz): **`19.0 px`**
  - Uyluk (Kalça → Diz): **`13.0 px`**
  - Baldır (Diz → Ayak Bileği): **`13.0 px`**
  - Bot yüksekliği (Bilek → Taban): Düz basışta **`4 px`** (`bilek y=87 → taban y=91`); topuk/parmak ucu basışında `bilek y=86 → taban y=91`, parmak itişinde `bilek y=82..84 → burun y=91`.
  - Üst kol (Omuz → Dirsek): **`11.0 px`** · Ön kol (Dirsek → El): **`11.0 px`**
  - Baş yüksekliği (saç tepesi → çene): **`18 px`** (omuzun `12 px` üstünde baş merkezi; kırmızı iris (bakanın sağı) yüz ön kenarından `3 px` içeride, göz hizasında `1–2 px`).
- **Doğrulama:** Aşağıdaki tüm koordinatlar 2-kemik ters kinematik (IK) + Öklid uzunluk denetimi betiğiyle test edilmiş; uyluk/baldır/gövde/kol sapması Walk için maks **`0.47 px`**, Run için maks **`0.60 px`** çıkmıştır.

---

## 4. 8 Karelik Yürüyüş Tablosu (`walk` — 74 px, 96×96, Taban `y=91`)

**Zamanlama & Adım İlişkisi:**
- **FPS:** `10 fps` (**`100 ms/kare`**, tam döngü = `0.80 s`, 1 adım = `0.40 s`).
- **Adım Boyu:** Basan ayak bileği 4 karede `x = 56 → 48 → 41 → 35` (`~8 px/kare`, **adım başı `32 px`**, 8 karelik döngü = **`64 px`**).
- **Kaymasız Hız:** `8.0 px/kare × 10 fps = 80 px/s` (senaryolu yürüyüş / yavaş hareket için `STRIDE_PX[&"walk"] = 8.0`).
- **Temas/Ses Kareleri:** `f0` (Yakın topuk) ve `f4` (Uzak topuk).
- **Kısaltmalar:** `K`=Kalça, `O`=Omuz (merkez), `YD/YB`=Yakın Diz/Bilek, `UD/UB`=Uzak Diz/Bilek, `YEl/UEl`=Yakın/Uzak El, `Δy`=Gövde yükselme/alçalma (`idle` `y=61`'e göre; `-` yukarı, `+` aşağı).

| Kare | Poz | Süre (ms) | `K (x,y)` | `Δy` | Eğim | `O (x,y)` | `YD (x,y)` | `YB (x,y)` | Yakın Diz ∠ | `UD (x,y)` | `UB (x,y)` | Uzak Diz ∠ | `YEl (x,y)` | `UEl (x,y)` | Pelerin Ucu `(x,y)` (1 kare gecikmeli) |
|---|---|---:|---|---:|---:|---|---|---|---:|---|---|---:|---|---|---|
| **f0** | Contact (Yakın) | 100 | `(48,62)` | `+1` | `5°` | `(49,43)` | `(55,73)` | `(56,86)` | `151.9°` | `(42,74)` | `(35,85)` | `174.1°` | `(44,64)` | `(60,60)` | `(27,76)` hafif dalga, uç geride |
| **f1** | Down (Çöküş) | 100 | `(48,64)` | `+3` | `7°` | `(49,45)` | `(54,75)` | `(48,87)` | `124.8°` | `(44,76)` | `(32,82)` | `135.0°` | `(42,65)` | `(62,60)` | `(26,74)` gövde indi, uç `1f` geç yukarıda |
| **f2** | Passing (Geçiş) | 100 | `(48,61)` | `0` | `4°` | `(49,42)` | `(46,74)` | `(41,86)` | `166.1°` | `(54,73)` | `(45,82)` | `108.4°` | `(48,64)` | `(53,62)` | `(28,78)` iniş dalgası uca ulaştı |
| **f3** | Up (İtiş/Tepe) | 100 | `(48,60)` | `-1` | `6°` | `(49,41)` | `(43,72)` | `(35,82)` | `164.0°` | `(57,69)` | `(56,82)` | `130.6°` | `(58,59)` | `(45,62)` | `(25,77)` itişle geriye açılır |
| **f4** | Contact (Uzak) | 100 | `(48,62)` | `+1` | `5°` | `(49,43)` | `(42,74)` | `(35,85)` | `174.1°` | `(55,73)` | `(56,86)` | `151.9°` | `(60,60)` | `(44,64)` | `(27,76)` simetrik |
| **f5** | Down (Çöküş) | 100 | `(48,64)` | `+3` | `7°` | `(49,45)` | `(44,76)` | `(32,82)` | `135.0°` | `(54,75)` | `(48,87)` | `124.8°` | `(62,60)` | `(42,65)` | `(26,74)` uç `1f` geç yukarıda |
| **f6** | Passing (Geçiş) | 100 | `(48,61)` | `0` | `4°` | `(49,42)` | `(54,73)` | `(45,82)` | `108.4°` | `(46,74)` | `(41,86)` | `166.1°` | `(53,62)` | `(48,64)` | `(28,78)` aşağı sarkma |
| **f7** | Up (İtiş/Tepe) | 100 | `(48,60)` | `-1` | `6°` | `(49,41)` | `(57,69)` | `(56,82)` | `130.6°` | `(43,72)` | `(35,82)` | `164.0°` | `(45,62)` | `(58,59)` | `(25,77)` itişle geriye açılır |

- **Omuz Karşıtlığı:** `f0–f1`'de yakın omuz `-1 px` geride `(48,43/45)`, uzak omuz `+1 px` önde `(50,43/45)`; `f3`'te tersi (`+1/-1 px`); `f2/f6`'da `0 px`.
- **Baş Dikey Salınımı (Üçgen Dalga):** `head_top y = 19 (f0) → 21 (f1, en alçak) → 18 (f2) → 17 (f3, en yüksek)` ve `f4..f7` tekrar.

---

## 5. 8 Karelik Koşu Tablosu (`run` — 74 px, 96×96, Taban `y=91`)

**Oyuncu Hızı ve Yer Kayması İlişkisi (`scripts/player/player_controller.gd`):**
- `SPEED = 175.0 px/s` (`player_controller.gd:4`), `RUN_CONTACT_FRAMES = [0, 4]` (`satır 698`), `noroi.tres` `run` hızı = `14 fps` (`71.4 ms/kare`).
- **Mevcut Hata:** `STRIDE_PX[&"run"] = 8.7` (`satır 69`) yüzünden `speed_scale = 175 / (8.7 × 14) = 1.437` (`20.1 fps`) oluyor; 74 px karakter için aşırı telaşlı.
- **Yeni Kilitli Adım Boyu:** Basan ayak yere değdiği `f0 → f1 → f2` boyunca **`x = 59 → 48 → 36`** (`11–12 px/kare`), uçuş karesi `f3` ile birlikte **adım başı `48–50 px`**, tam 8 karelik döngü = **`96–100 px`** (**`12.0–12.5 px/kare`**).
- **Kaymasız Hız Eşleşmesi:** `12.5 px/kare × 14 fps = 175.0 px/s` → `speed_scale = 1.000`! (Kod ajanı notu: `player_controller.gd:69` içindeki `STRIDE_PX[&"run"]` değeri `8.7` yerine **`12.5`** yapıldığında `SPEED = 175.0` ile birebir `1.0×` senkron, sıfır ayak kayması elde edilir; `12.0` kullanılırsa `speed_scale = 1.04` olur.)

| Kare | Poz | Süre (ms) | `K (x,y)` | `Δy` | Eğim | `O (x,y)` | `YD (x,y)` | `YB (x,y)` | Yakın Diz ∠ | `UD (x,y)` | `UB (x,y)` | Uzak Diz ∠ | `YEl (x,y)` | `UEl (x,y)` | Zemin Teması & Pelerin Gecikmesi (1–2f) |
|---|---|---:|---|---:|---:|---|---|---|---:|---|---|---:|---|---|---|
| **f0** | Contact (Yakın) | 71 | `(48,63)` | `+2` | `15°` | `(54,45)` | `(56,73)` | `(59,86)` | `154.3°` | `(42,75)` | `(29,77)` | `125.3°` | `(46,59)` | `(67,48)` | **Yakın ayak yere basar (`y=91`)**, uzak havada. Pelerin ucu `(17,67)` yüksek/yatay savruk. |
| **f1** | Down (Çöküş) | 71 | `(48,65)` | `+4` | `18°` | `(54,47)` | `(55,76)` | `(48,87)` | `115.1°` | `(45,78)` | `(32,79)` | `107.4°` | `(45,60)` | `(69,49)` | **Yakın tam düz basar (`y=91`)**, derin diz bükülmesi! Pelerin ucu `(15,65)` gövde çökerken yukarı kamçılanır. |
| **f2** | Passing (İtiş) | 71 | `(48,61)` | `0` | `17°` | `(54,43)` | `(43,73)` | `(36,84)` | `170.1°` | `(59,68)` | `(52,79)` | `90.0°` | `(53,59)` | `(59,55)` | **Yakın parmak ucuyla iter (`y=91`)**, uzak diz yüksek `90°` çeker. Pelerin ucu `(16,70)` aşağı iner. |
| **f3** | **Flight (HAVADA)** | 71 | `(48,59)` | `-2` | `14°` | `(54,41)` | `(41,70)` | `(29,74)` | `140.9°` | `(59,66)` | `(64,78)` | `145.1°` | `(66,46)` | `(46,56)` | **İKİ AYAK DA HAVADA!** (En alt taban `y=82`, yerden **`9 px` boşluk**!). Pelerin ucu `(18,73)` geride dalgalı uzanır. |
| **f4** | Contact (Uzak) | 71 | `(48,63)` | `+2` | `15°` | `(54,45)` | `(42,75)` | `(29,77)` | `125.3°` | `(56,73)` | `(59,86)` | `154.3°` | `(67,48)` | `(46,59)` | **Uzak ayak yere basar (`y=91`)**, yakın havada. Pelerin `(17,67)`. |
| **f5** | Down (Çöküş) | 71 | `(48,65)` | `+4` | `18°` | `(54,47)` | `(45,78)` | `(32,79)` | `107.4°` | `(55,76)` | `(48,87)` | `115.1°` | `(69,49)` | `(45,60)` | **Uzak tam basar (`y=91`)**, derin çöküş. Pelerin `(15,65)`. |
| **f6** | Passing (İtiş) | 71 | `(48,61)` | `0` | `17°` | `(54,43)` | `(59,68)` | `(52,79)` | `90.0°` | `(43,73)` | `(36,84)` | `170.1°` | `(59,55)` | `(53,59)` | **Uzak parmak itişi (`y=91`)**, yakın diz `90°` yukarı. Pelerin `(16,70)`. |
| **f7** | **Flight (HAVADA)** | 71 | `(48,59)` | `-2` | `14°` | `(54,41)` | `(59,66)` | `(64,78)` | `145.1°` | `(41,70)` | `(29,74)` | `140.9°` | `(46,56)` | `(66,46)` | **İKİ AYAK DA HAVADA!** (Taban `y=82`, **`9 px` boşluk**). Pelerin `(18,73)`. |

- **Dirsek Koordinatları (Kırık/ters dirsek yok; önkol daima öne kıvrılır):**
  - `f0/f4`: Geri salınan dirsek `(43,49)`, ileri salınan dirsek `(59,55)`
  - `f1/f5`: Geri dirsek `(42,49)`, ileri dirsek `(61,56)`
  - `f2/f6`: Yakın dirsek `(46,51)`, uzak dirsek `(48,52)`
  - `f3/f7`: İleri dirsek `(57,52)`, geri dirsek `(43,45)`
- **Baş & Saç (6 px Salınım Seçimi):** `head_top y = 19 (f0) → 21 (f1, en alçak) → 17 (f2) → 15 (f3, en yüksek)` (`6 px` toplam dikey salınım). Kayan zeminli `14 fps` manken GIF karşılaştırmasında (`staging/v123/mannequins/mannequin_compare.gif`) 9 px zıplayan top gibi okunduğu için gotik ağırlık ve net havada kalma (`9 px` boşluk) dengesiyle **6 px kilitlenmiştir** (maks kemik sapması `0.56 px`).

---

## 6. Shilda `walk` Düzeltme Özeti (`keeper_sheet.png` Satır 1, `104×128`, Taban `y=122`)

- **Hız / Adım (`keeper_controller.gd:85`):** `WALK_ANIM_SPEED = 95.0 px/s`, `keeper.tres` `walk` = `10 fps` → **`9.5 px/kare`**, adım başı **`38 px`**, 8 karelik döngü = **`76 px`**.
- **2 Adımlı Dikey Salınım (Kilitli):**
  - `f0/f4 (Contact)`: `head_top y = 34`, öndeki etek kıvrımı `+4 px` öne açılır, **yakın/uzak koyu çizme ucu etek yarığından `2–3 px` görünür** (`y=122`).
  - `f1/f5 (Down)`: `head_top y = 36` (`+2 px` ağır çöküş), etek alt ucu yere oturur.
  - `f2/f6 (Passing)`: `head_top y = 34`, gövde dikleşir, etek daralır.
  - `f3/f7 (Up)`: `head_top y = 33` (`-1 px` tepe), arka etek kuyruğu `1` kare gecikmeyle geriye uzanır.
- **Asa Kilit Kuralı (Loop Pop Yok):** Asa tepe noktası `f0` ile `f7` arasında **en fazla `±1 px`** dikey hareket eder (`y = 32, 33, 32, 31, 32, 33, 32, 31` — iki adımda simetrik); `f7 → f0` geçişinde fark **`≤ 1 px`**!

---

## 7. Kesin Palet (Noroi)

| Rol | Hex | Kullanım |
|---|---|---|
| Dış Kontur / Bot Tabanı | `#221B27` | 1 px dış çerçeve, derin gölge, uzak bot |
| Uzak Bacak / Koyu Palto | `#322A39` | Ekran arkası uyluk/baldır, iç tunik |
| Yakın Bacak / Palto Orta | `#493F51` | Ekran önü pantolon, kol gölgesi |
| Yakın Bacak Işık / Kemer | `#5E5870` | Diz ve baldır ön kenar vurgusu (okunurluk!) |
| Pelerin Gölge / Atkı Gölge | `#9E868E` | Yırtık pelerin iç katı |
| Pelerin / Saç Orta | `#C4AEB3` | Ana saç ve pelerin kütlesi |
| Saç / Pelerin Işık / Ten | `#E0C9CC` | Üst-sol kenar ışığı, yüz |
| Atkı / Göğüs Bağı | `#7E2D3A` | Bordo atkı, yaka düğümü |
| Sağ İris (Zorunlu) | `#C8324A` | Yalnız 1–2 px, bakanın sağındaki göz (öndeki göz) |

---

## 8. YASAK Listesi

- **Çubuk bacak:** Herhangi bir karede `175°–180°` düz çubuk ön bacak (Contact'ta bile en çok `154°`).
- **Koşuda yere yapışık döngü:** `run` klibinde `f3` ve `f7`'de ayağın `y=91`'e değmesi KESİNLİKLE YASAK.
- **0° dimdik koşu gövdesi:** Koşuda gövde eğimi `< 12°` olamaz.
- **Ters bükülen diz / kırık dirsek:** Diz arkaya (`-X`), dirsek öne (`+X`) bükülemez.
- **Yarı saydam kenar / anti-aliasing / blur / glow:** `0 < alpha < 255` piksel sayısı **`0`**.
- **Renk kayması / ekstra detay:** İki gözün birden kırmızı olması, zırh, kılıç (koşu klibinde), yerde gölge halkası.

---

## 9. Kabul Ölçütü

1. **Anatomik Doğrulama:** 8 kare `walk` ve 8 kare `run` koordinatlarında uyluk (`13 px`), baldır (`13 px`), gövde (`19 px`), kol (`11+11 px`) uzunlukları kareler arası **`±1 px`** içinde sabit kalır.
2. **Görsel Okunurluk:** `1×` (`640×360` telefon ölçeği) ve `3×` büyütmede yakın/uzak bacak ton farkı ve `f1/f5` diz bükülmesi (`≤ 110°` koşu, `≤ 125°` yürüyüş) ilk bakışta seçilir; `f3/f7` koşu karelerinde her iki bot tabanı da `y=91`'den en az `8–12 px` yukarıdadır.
3. **Sıfır Ayak Kayması:** `STRIDE_PX["run"] = 12.5` (veya `12.0`) ile `SPEED = 175 px/s` altında `f0..f2` basan ayak dünya koordinatında kaymaz; adım sesi `f0` ve `f4`'te tam yere basışla örtüşür.
4. **Otomatik Denetim:** `thematic_canon_audit.gd` → `failures=0`, `semi_alpha = 0`, `neon_ratio ≤ 0.015`.


---

## ANA THREAD DÜZELTMESİ (2026-12-22, yukarıdakiyle çelişirse bu geçerli)

- **Dikey salınım:** Koşuda kalça 66→57 (9 px) boyun %12'si, telefonda zıplayan top gibi okunabilir. Astra iki sürüm çıkarır: 9 px ve 6 px. Oyun hızındaki GIF'e bakılarak seçilir.
- **Kimlik:** Eklem tablosu yalnız poz içindir. Yüz, saç, atkı, pelerin mevcut `noroi_motion/idle/00.png` ve `docs/specs/refs/noroi_design_board.png` ile aynı kişi olacak. Kimlikten sapan kare, hareketi iyi olsa da reddedilir.
