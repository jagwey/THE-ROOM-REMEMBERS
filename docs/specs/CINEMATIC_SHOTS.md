# Ara Sahne Çekim Listesi (canlı resimler)

Ara sahneler video değildir: her sahne 2–5 resimden oluşur, oyuncu dokundukça ilerler. Bu belge resim üretimi ve kod (`scripts/ui/cinematic_shots.gd`) için ortak sözleşmedir. Metin değişirse önce tablo, sonra bu belge güncellenir.

## 0. Ortak resim kuralları

- **Dosya:** `assets/cinematics/shots/<id>_s<N>.webp`, 1920×1080, 16:9, tek parça resim, yazısız, çerçevesiz, filigransız.
- **Derinlik (isteğe bağlı):** `<id>_s<N>_depth.webp`, gri, 960×540 yeterli, **beyaz = yakın**, siyah = uzak. Yumuşak geçişli olsun; sert kenar resmi yırtar.
- **Yazı yeri:** yazı ekranın altında, resmin üstüne biner. **Yüz, el, ana nesne resmin y %8–%62 aralığında** kalsın. **Çizim alt kenara kadar sürer:** altı boş bırakma, karartma, siyaha geçirme; yazıyı oyun kendi konturu ve hafif gölgesiyle okutur.
- **Kenar payı:** 20:9 telefonda üstten yaklaşık %5, alttan %15 kırpılır; kamera da yavaşça gezer. Kenarlardaki %6'ya önemli bir şey koyma.
- **Üslup:** cs01 resimleriyle aynı el: koyu çini çizgili anime, tarama dokusu, dar palet (obsidyen, mor-gri, bordo, fildişi). **Karede tek kızıl odak.** Genel "mor sis + parlayan her şey" görünümünden kaçın: ışığın tek bir kaynağı ve yönü olsun, dokular okunsun, boş alan bırak.
- **Efektler resme çizilmez:** uçuşan toz, yaprak, kor, sis ve sayfa parıltısı oyunda canlı eklenir. Resim sakin ve net kalsın.
- **YASAK:** lazer/ışın, büyü halkası, parlayan göğüs reaktörü, bilimkurgu aleti, dürbün/tüp, fantezi zırhı, X'in yüzü, neon. **Shilda'nın çıplak kolunda ya da omzunda zincir, ip, kayış, damar ya da çizgi** (deri tertemiz kalır).

### Karakter kilitleri

| Kim | Nasıl | Referans |
|---|---|---|
| **Noroi** | Kül beyazı dağınık saç, tepede tek kıvrık tutam. **Bakana göre sağdaki iris her zaman kırmızı, soldaki gri.** Kömür rengi yırtık palto, fildişi yaka, bordo atkı, deri kayışlar. 179 cm. | `refs/noroi_design_board.png`, `refs/noroi_master_canon_v2.png` |
| **Shilda, Bekçi formu** (cs01, cs02) | 216 cm, Noroi'den bir baş uzun. Çok uzun gümüş saç, solgun kızıl göz, bakana göre solda kızıl zambak toka. **Panodaki kıyafet birebir** (`docs/specs/refs/shilda_design_board.png`): açık omuzlar, siyah dantel boyunluk + yıldız broş, panodaki kadar küçük yaka açıklığı, kollar üst koldan başlar; ne daha açık ne daha kapalı. Siyah-bordo katmanlı uzun elbise, dantelli gri tül kollar. **Kolun ya da omzun açıkta kalan derisi temizdir: üzerinde zincir, çizgi, dövme yok.** Halkalı asa. | `refs/shilda_design_board.png` |
| **Shilda, insan formu** (cs04, fin02b) | Normal insan boyu, aynı yüz ve saç. **Pano esas: aynı zarif elbise, çıplak omuz, dantel boyunluk, kızıl zambak.** Asa ve taç yok. (Eski tunik kuralı 2026-12-23'te iptal.) | `refs/shilda_design_board.png` |
| **X** | Uzun koyu 1920'ler paltosu, kapüşon, içi tamamen karanlık, eldiven, yakada küçük koyu kızıl broş. Yalnız soğuk arka kenar ışığı. | `assets/portraits/portrait_x.png` |

### Üretim önceliği

| Öncelik | Resimler |
|---|---|
| **1 · yeniden çizilecek** | cs02 s1–s3 · cs03 s1–s3 · fin02b s1–s4 |
| **2 · yeni gerekli** | cs04 s1–s3 (eski karede Shilda yanlış giyimli, içeride alev var; kanonda alev değil ışık) · cs05 s2 |
| **3 · hazır, kalır** | cs01 s1–s5 · cs05 s1 · cs06 s1 (iki dal) |
| **4 · olursa iyi** | cs06 s2 (iki dal; şimdilik s1'in kırpımı) |

### Konuşmadan sahneye geçiş

Son diyalog kapanınca oyun sahnesi yaklaşık 1,2 sn görünür kalır (`CinematicOverlay.DIALOGUE_BREATH_SEC`), oyuncu kilitlidir; sonra ekran yumuşakça kararır ve ilk resim açılır. Önünde konuşma olmayan sahnede bekleme yoktur; tek istisna cs01, çağıran en az 1,2 sn ister. Sahne bitince siyahtan 0,45 sn'de açılır ve sonraki konuşmadan önce 0,4 sn boşluk kalır (cs06 siyahta biter, başlık kartına bağlanır). "Geç" iki basış ister: ilki "Geçilsin mi?" diye sorar, 2,5 sn içinde ikincisi gelmezse eski hâline döner; geri tuşu da aynıdır. "Devam etmek için dokun" ipucu yalnız ilk ara sahnede bir kez çıkar. İlk resim bu yüzden sakin bir kadrajla başlamalı.

### Sesler

Sesler çekime ve satıra bağlıdır; tek kaynak `cinematic_shots.gd` içindeki `sfx` alanıdır. Tariflerde yazmayanlar: cs02 s2 ikinci satır `echo_playback` · cs03 s1 ikinci satır `page_turn`, s2 `breath` · cs04 s1 `clock_tick`, s2 `iron_lock` · cs05 s1 ve s2 `book_pages` · cs06 s1 (iki dal) `breath` · fin02b s3 `echo_playback`. Final müziği kıymık sahnesinde değil, kaçışla başlar.

---

## 1. cs02_shilda_garden · "Çiçeği bırakan bendim" · YENİ 3 RESİM

Konuşan: **Shilda**. Duygu: itiraf. Shilda'nın bedeni ona ait değil; ona ait olan tek şey bıraktığı çiçek.

### s1 · `cs02_shilda_garden_s1` — *Vuran el kendisinin değil*
- **Ne oluyor:** Shilda asayı indirmek üzere, ama öteki eliyle kendi bileğini tutup durdurmaya çalışıyor.
- **Kadraj:** Yerden yukarı, Noroi'nin gözünden. Shilda belden yukarı, gövdesi hafif sağda; asa çapraz, halkası sol üstte. Başını yana çevirmiş, gözleri kapalıya yakın, dişleri sıkılı. Öfke yok, utanç var.
- **Güçlü fikir:** iki el birbirine karşı. **Kolda ve bilekte iz, çizgi, mühür YOK; ten temiz** (kullanıcı kararı, 2026-12-23; geri ekleme).
- **Işık:** arkasında seranın kırık cam tavanı ve soluk gece ışığı; yüz yarı gölgede. Kızıl odak asanın taşı.
- **Yazı:** 1) "Sana el kaldırdığımda o eli mühür kaldırıyor." 2) "İstesem de duramıyorum."
- **Kamera:** çok yavaş yaklaşma, hafif titrek. **Efekt:** cam tozu, asa taşında kızıl nabız.

### s2 · `cs02_shilda_garden_s2` — *Çiçek*
- **Ne oluyor:** Dövüş bitmiş. Shilda, yerde yatan Noroi'nin açık avucunun yanına tek bir kızıl çiçek bırakıyor.
- **Kadraj:** Yere yakın, yalnız eller. Solda Noroi'nin hareketsiz eli ve yırtık kolu; sağdan Shilda'nın dantelli bileği ve uzun parmakları. Çiçek tam ortada, y %45. Yüz görünmez; arkada bulanık sera taşları.
- **Güçlü fikir:** iki el neredeyse değecek, değmiyor.
- **Işık:** soldan alçak soğuk ışık. Tek kızıl odak çiçek (cs01 s5'teki çiçeğin aynısı).
- **Yazı:** 1) "Her düştüğünde yanına geldim." 2) "O kırmızı çiçeği bırakan bendim."
- **Kamera:** sağdan sola çok yavaş kayma. **Efekt:** birkaç düşen taç yaprağı, çiçekte yumuşak parıltı.

### s3 · `cs02_shilda_garden_s3` — *Hepsini hatırlayan*
- **Ne oluyor:** Shilda serada tek başına ayakta; önünde yere dizilmiş, solmamış onlarca kızıl çiçek. Her biri bir ölüm.
- **Kadraj:** Geniş plan, arkadan üç çeyrek. Shilda sağ üçte birde, küçük; çiçek sırası sol öne doğru uzayıp kadrajdan çıkıyor. Yüzü profilden az görünür.
- **Güçlü fikir:** çiçeklerin sayısı. Yazı söylemez, göz sayar.
- **Işık:** cam tavandan tek geniş huzme çiçeklerin üstüne; Shilda huzmenin dışında.
- **Yazı:** 1) "Kaç kez olduğunu ben hiç unutmadım." (unutan tarafı ilk kez cs05 söyler)
- **Kamera:** yavaş geri açılma. **Efekt:** huzmede toz, yerde ince sis.
- **Yer tutucu:** elde uygun kare yok; Shilda'yı ortalamayan boş sera kırpımı kullanılır.

---

## 2. cs03_subject_14 · "İmza, silinme, iz" · YENİ 3 RESİM

Anlatıcı, ikinci tekil kişi. Duygu: soğuk, kurumsal, ürkütücü derecede sakin. Mekân **1995 kliniği**: dönem telefonu, floresan, fayans; gotik değil. X/Kurucu burada anılmaz ve görünmez.

### s1 · `cs03_subject_14_s1` — *Kendi elinle*
- **Ne oluyor:** Noroi belgeyi imzalıyor.
- **Kadraj:** Tam tepeden masa üstü. Ortada form, sağ alttan giren Noroi'nin eli ve dolma kalem, imza yarıda. Solda **yüzü yırtılmış eski bir fotoğraf** ve küçük bir makaralı ses kayıt cihazı. Üst kenarda karşı tarafın düğümlenmiş, eldivensiz elleri; kim olduğu görünmez. Formdaki yazılar okunmaz çizgiler.
- **Güçlü fikir:** el kâğıtta, ama öteki elin başparmağı fotoğrafı bırakmıyor.
- **Işık:** tek masa lambası, sert daire; dışı karanlık. Tek kızıl odak formun köşesindeki mum damga.
- **Yazı:** 1) "1995. Ses ve Hafıza Kliniği." 2) "Belgeyi kendi elinle imzaladın."
- **Kamera:** tepeden çok yavaş yaklaşma. **Efekt:** lamba huzmesinde toz, hafif ışık titremesi.

### s2 · `cs03_subject_14_s2` — *O gece*
- **Ne oluyor:** Noroi sedyede yatıyor; hafızası siliniyor.
- **Kadraj:** Tepeden, baş ve omuzlar; yüz ortada, y %40. Gözleri açık, bakışı boş. Kulaklarında 1990'ların büyük kulaklığı, kablosu kadraj dışına gidiyor. Saçı ıslak ve dağınık; üstünde sade hastane önlüğü. **Yüzünün etrafındaki fayanslara dağılmış fotoğraflar bembeyaz, içleri boşalmış.**
- **Güçlü fikir:** boş fotoğraflar. Beyin, tel, elektrik, ekran yok.
- **Işık:** yukarıdan soğuk ameliyat lambası, neredeyse gölgesiz. Tek kızıl odak bakana göre sağdaki iris.
- **Yazı:** 1) "O gece hafızanı sildiler." 2) "Neden geldiğini bile unuttun."
- **Kamera:** neredeyse sabit, çok yavaş dönme hissi. **Efekt:** floresan nabzı, beyaz pus.

### s3 · `cs03_subject_14_s3` — *İz*
- **Ne oluyor:** Bugün. Noroi kabul odasındaki eski boy aynasının önünde yakasını aralıyor.
- **Kadraj:** Omuz üstünden aynaya. Yansıma ortada, belden yukarı; parmakları gömlek yakasını sola çekmiş, köprücük kemiğinin altında **ince, dikişli, soluk bir yara izi**. İfadesi korku değil, tanıyamama. Ayna lekeli, bir köşesi çatlak.
- **Güçlü fikir:** iz çok küçük ve çok düzgün. **Parlamaz.**
- **Işık:** yandan tek pencere; oda yeşilimsi koyu. Tek kızıl odak atkı ve iris.
- **Yazı:** 1) "Göğsünün solunda ince bir iz kaldı." 2) "Oraya ne koyduklarını kayda geçmediler."
- **Kamera:** ize doğru yavaş yaklaşma. **Efekt:** toz, ayna yüzeyinde gezen soluk ışık.

---

## 3. fin02b_shard_pull · "Kıymığın çekilişi" · YENİ 4 RESİM

Final, Çekirdek odası. Anlatıcı, kısa satırlar. **Shilda burada insan formundadır** (eski karelerde Bekçi formundaydı, süreklilik hatası). X alet kullanmaz: yalnız elini uzatır. Işın yok. Kıymığın ne işe yaradığını sahneden hemen sonra X söyler; yazı bunu önceden açık etmez.

### s1 · `fin02b_shard_pull_s1` — *Uzanan el*
- **Ne oluyor:** X, acele etmeden elini Noroi'ye uzatıyor.
- **Kadraj:** Noroi'nin gözünden, hafif alttan. Eldivenli açık avuç önde, büyük, y %50; arkasında X belden yukarı, kapüşonun içi dümdüz karanlık.
- **Güçlü fikir:** jest nazik, neredeyse yardım eder gibi.
- **Işık:** X'in arkasındaki açık çıkış kapısından soğuk gün ışığı; X silüet. Tek kızıl odak yakadaki broş.
- **Yazı:** 1) "X elini uzatıyor." 2) "Göğsünün solunda bir şey kıpırdıyor."
- **Kamera:** ele doğru yavaş yaklaşma. **Efekt:** arka ışıkta toz. **Ses:** `seal_key`, `keeper_charge`.

### s2 · `fin02b_shard_pull_s2` — *İçeriden*
- **Ne oluyor:** Noroi göğsünü tutuyor; ışık parmaklarının arasından dışarı sızıyor.
- **Kadraj:** Yakın, çeneden göğse; yüzün yalnız alt yarısı, sıkılmış dişler üstte. İki eli göğsün solunda üst üste, y %50. Kumaş dışa doğru gerilmiş ama yırtık küçük. Kan yok.
- **Güçlü fikir:** tutmaya çalışıyor. Bedeni geriye değil, kıymığa doğru öne çekiliyor.
- **Işık:** sahnenin tek ışığı parmak aralarındaki kızıl; yüzü alttan aydınlatıyor.
- **Yazı:** 1) "İçinde taşıdığın şey yerinden sökülüyor."
- **Kamera:** kısa, sıkı yaklaşma; giriş anında tek sarsıntı. **Efekt:** kızıl nabız, birkaç kor. **Ses:** `wall_crack`, `hurt`.

### s3 · `fin02b_shard_pull_s3` — *Kıymık*
- **Ne oluyor:** Kıymık havada, ikisinin tam ortasında. Zaman durmuş gibi.
- **Kadraj:** Yandan geniş plan. Solda öne eğilmiş Noroi, sağda dimdik X, ikisi de neredeyse siyah silüet. **Ortada, y %40'ta, parmak boyunda tek kristal.** Çevresi bomboş karanlık. Noroi'nin arkasında, uçuşan elbisesiyle Shilda ona doğru koşuyor, küçük.
- **Güçlü fikir:** boşluk. Bu kadar küçük bir şeyin bütün kareyi taşıması.
- **Işık:** kristal kendi çevresinde küçük bir ışık alanı yapar; ışın, iz, halka yok.
- **Yazı:** 1) "Küçük, keskin, kıpkırmızı bir kıymık." 2) "Baştan beri göğsündeymiş."
- **Kamera:** neredeyse hareketsiz, kristale milim milim. **Efekt:** kristalde yavaş nabız, asılı tozlar.

### s4 · `fin02b_shard_pull_s4` — *Kapanan avuç*
- **Ne oluyor:** X avucunu kapatıyor. Noroi dizlerinin üstünde, Shilda onu tutuyor.
- **Kadraj:** Önde sağda X'in kapanan yumruğu, büyük, hafif netsiz, y %45; parmak aralarından son kızıl. Arkada solda, net: Noroi diz çökmüş, bir eli yerde; Shilda (panodaki zarif elbise (çıplak omuz, dantel boyunluk, işlemeli kat kat etek), kızıl zambak) yanında çömelmiş, omuzlarından tutuyor, **X'e bakıyor**.
- **Güçlü fikir:** ışık onlardan çıkmış, ötekinin avucuna geçmiş; Noroi'nin tarafı renksiz.
- **Işık:** Noroi ile Shilda soğuk gri; tek kızıl yumruğun içinde.
- **Yazı:** 1) "X avucunu kapatıyor." 2) "Göğsündeki sıcaklık sönüyor."
- **Kamera:** yavaş geri açılma. **Efekt:** yumrukta sönen parıltı, alçak sis. **Ses:** `land`, `seal_key`.

---

## 4. cs04_night_1927 · YENİ 3 RESİM

Anlatıcı. İçeride **alev yok**: önce ışık gelir. X adı söylenmez, "biri" denir. Shilda insan formunda.

| Resim | Kim, açı, kadraj, duygu | Yazı | Kamera · efekt |
|---|---|---|---|
| `cs04_night_1927_s1` **yeni** | Uzun tesis koridoru, tek kaçış noktası. Duvarda art arda beş saat, hepsi **03:14**. Yerde düşmüş dosyalar, kimse yok. Koridorun ucundan beyaz-kızıl bir ışık geliyor. *Yer tutucu: cs01 saat resminin kırpımı.* | "17 Haziran 1927, saat 03:14." / "Tesisteki bütün saatler aynı anda durdu." | yavaş ilerleme · toz, uçtaki ışıkta nabız |
| `cs04_night_1927_s2` **yeni** | Dışarısı. Demir kapının volan kilidini çeviren eldivenli iki el, yakın plan, y %45; paltonun kolu, yüz yok. Kapının dar camından sızan sert ışık parmakları çiziyor. *Yer tutucu: eski videonun sağ yarısı.* | "Kapılar dışarıdan kilitlendi." | kilide yaklaşma · camda ışık titremesi |
| `cs04_night_1927_s3` **yeni** | İçerisi. S.'nin omzunun üstünden: iki avucu cama dayalı, arkası ve az profili görünür, **panodaki zarif elbise (çıplak omuz, dantel boyunluk, işlemeli kat kat etek), kızıl zambak**. Camın ötesinde kıpırtısız kapüşonlu silüet; ışık yüzünden seçilmiyor. *Yer tutucu: eski videonun orta karesi.* | "Camın arkasında biri duruyordu." / "İçeriyi izledi. Kapıyı açmadı." | silüete çok yavaş yaklaşma · camda kayan ışık, sis |

## 5. cs05_memory_book · kullanıcının favorisi, görünüşü korunur

| Resim | Kim, açı, kadraj, duygu | Yazı | Kamera · efekt |
|---|---|---|---|
| `cs05_memory_book_s1` **hazır** (videodan; istenirse aynı kompozisyonla 1920×1080 temiz çizim) | Mumlu gotik kütüphane. Noroi solda, kürsüde açık kızıl ciltli kitap, sağa savrulan resimli sayfalar. | "Kızıl ciltli kitap kendi adınla açılıyor." / "Sayfalar eski ölümlerinle dolu." | soldan kitaba yavaş kayma · **uçan sayfalar**, kitaptan yükselen kızıl parıltı, kor, mum ışığı |
| `cs05_memory_book_s2` **yeni** | Aynı an, Noroi'nin omzunun üstünden kitabın içine. İki açık sayfada kurşun kalem çizimler: yerde yatan aynı genç, farklı odalarda, her birinin yanında aynı çiçek. Noroi'nin parmakları sayfanın kenarında. Kızıl ışık sayfalardan yukarı vuruyor. Sayfalarda okunur yazı yok. *Yer tutucu: s1'in kitap ve sayfalara yakın kadrajı.* | "Her düşüşte unuttuğun ne varsa burada." / "Unutulanların Kitabı hepsini senin için saklamış." | sayfalara yaklaşma · uçan sayfalar, güçlü parıltı, kor |

## 6. cs01_awakening_rift · resimler hazır, değişmez

| Resim | İçerik | Yazı | Kamera · efekt · ses |
|---|---|---|---|
| `_s1` | Duran saat, 03:14 | "Saat 03:14'te durmuş." | kadrana yaklaşma · toz · `clock_tick` |
| `_s2` | Yerde yatan Noroi, kızıl çatlak | "Burada düşen, düştüğü yerde kalıyor." | yere yakın kadrajda bedenden çatlağa kayma · çatlakta nabız, toz · `death_chord` |
| `_s3` | Koridor ucunda Shilda'nın silüeti | "Koridorun ucunda durdu." / "Her uyanışını oradan izlemiş." | silüete yaklaşma · sis, toz · `curse_whisper` |
| `_s4` | Noroi yakın plan (göz kırpma karesi `_s4_blink`) | "Adını söylemedi." | hafif yaklaşma · göz kırpma, toz · `breath` |
| `_s5` | Boş taş, mum, tek kızıl zambak | "Gitmiş." / "Geriye bir zambak kalmış." | çiçeğe inme · mum ışığı, toz · `echo_playback` |

## 7. cs06_new_horizon ve cs06_new_horizon_apart

| Resim | İçerik | Yazı (birlikte) | Yazı (ayrı) | Kamera · efekt |
|---|---|---|---|---|
| `_s1` **hazır** | Yıkık kemer, uçurum, kızıl hilal, uzakta katedral. Birlikte: Noroi ve insan formunda Shilda. Ayrı: yalnız Noroi. | "Gerçek rüzgâr yüzünüze vuruyor." / "İkiniz de dışarıdasınız." | "Gerçek rüzgâr yüzüne vuruyor." / "Eşik geride kaldı." | figürlerden göğe kayma · rüzgârda toz ve yaprak, sis |
| `_s2` **olursa iyi** | Aynı yerden yalnız ufuk: devasa kızıl hilal, sis denizi, sivri kuleler; kulelerden birinde tek ışık yanıyor. Figür yok. *Yer tutucu: s1'in sağ yarısı.* | "Gökte devasa bir Kızıl Ay yükseliyor." / "X'in izi bu yeni dünyanın ötesine uzanıyor." | aynı | aya doğru yavaş yükselme · sis, ayda nabız |
