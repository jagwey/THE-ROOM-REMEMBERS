# 04 — Ara Sahne & Shilda Portre Görsel Denetimi (Anti-Slop)

- **Tarih:** 2026-12-16
- **Denetçi:** bağımsız inceleme alt ajanı (Opus 5.5) — salt-okuma; oyun dosyalarına dokunulmadı.
- **Kapsam:** `assets/cinematics/cs01..cs04.{png,ogv}` (640×360, Theora, 24 fps, 5.0 sn) + `assets/portraits/portrait_shilda{,_sad,_stern}.png` (512×512, opak RGBA) + `scripts/ui/cinematic_overlay.gd` altyazıları.
- **Referanslar:** `docs/specs/refs/shilda_canonical_sheet.png`, `assets/portraits/portrait_noroi.png`, `assets/portraits/portrait_x.png`.
- **Yöntem:** Her klipten t = 0.2 / 1.2 / 2.5 / 3.8 / 4.8 sn kareleri (`/tmp/trr_visual_critic/frames/`) ve 5'li şeritler (`/tmp/trr_visual_critic/<id>_strip.png`) çıkarıldı. Yüz, el, saat ve X'in pelerini ayrıca kırpılıp büyütülerek incelendi. Posterler tek tek incelendi.

> Yön notu: "sağ göz" ifadesi bu raporda kanonik `portrait_noroi.png`deki konuma göre kullanılıyor. Nişangâhlı kızıl iris **izleyicinin sağında**, yani Noroi'nin sol gözünde. Klipler de bunu tutarlı uyguluyor.

## Özet karar tablosu

| Öğe | (1) Kıyafet | (2) Kişilik | (3) Hareket/Anatomi | (4) Slop/Stil | (5) Hikâye | **Karar** |
|---|---|---|---|---|---|---|
| `portrait_shilda*` | ✅ | ✅ | ✅ (statik) | ✅ küçük yumuşaklık | ✅ | **PASS** |
| `cs01_awakening_rift` | ⚠️ | ✅ | ✅ | ⚠️ | ⚠️ | **KOŞULLU PASS** |
| `cs02_shilda_garden` | ⚠️ | ✅ | ❌ | ⚠️ | ❌ | **REDO** |
| `cs03_subject_14` | ✅ | ✅ | ⚠️ | ✅ | ✅ | **KOŞULLU PASS** |
| `cs04_night_1927` | ✅/⚠️ | ✅ | ⚠️ | ✅ | ⚠️ | **KOŞULLU PASS** |

Bulunan altyazı dilbilgisi hatası ve bağlanmamış klip, klip kararından bağımsız olarak **kod tarafında düzeltilmeli** (bkz. §7).

---

## 1. Shilda portre seti — **PASS**

**(1) Kıyafet sadakati:** Kanonik sayfayla birebir uyuşuyor. Uzun gümüş-beyaz saç, kızıl yıldız-zambak toka sol üstte (izleyici solu, sayfayla aynı taraf), sarkan bordo kurdele/püskül, kızıl damla küpe, siyah dantel yüksek yaka ve kızıl taşlı göğüs süsü var. Hale **yok**. Omuz açık, ince zincir askılar da sayfadaki tasarımla uyumlu.
**(2) Kişilik:** Calm, sad ve stern ifadeleri asil, melankolik ve olgun. Çocuksulaştırma yok. Sad pozundaki gözyaşı abartısız, stern pozundaki kaş da sert ama soğukkanlı.
**(3) Tutarlılık:** Üç pozda kompozisyon, saç, toka ve kıyafet piksel düzeyinde aynı. Değişim yalnız yüz bölgesinde (fark kutusu y = 63–469 içinde, ağırlıkla gözler, kaşlar ve ağız). Diyalogda poz geçişlerinde "zıplama" olmaz.
**(4) Slop:** Bozuk yazı, filigran ya da fazla parmak yok. Saç uçlarında hafif upscale/sıkıştırma yumuşaklığı var. 512 px diyalog kutusunda göze batmaz.
**(5) Oyun uyumu:** Noroi ve X portreleriyle aynı 2D gotik anime dilinde. Arka plan düz koyu mor ve tutarlı.

**Küçük not (engel değil):** İleride 1024 px kaynak gerekirse aynı çerçeveden yeniden upscale yapılmalı. Yeni üretimle değiştirilmemeli, çünkü bu set kanona en sadık Shilda görseli.

---

## 2. `cs01_awakening_rift` — **KOŞULLU PASS**

Sahne: gotik taş oda. Noroi demir yatakta, önde kırık bir cep saati var, kızıl bir hayalet silüet taç yapraklarına dağılıyor, Shilda kemerli kapıda duruyor.

- **(1) Kıyafet:**
  - Noroi: dağınık beyaz-gümüş saç ve koyu yüksek yakalı palto doğru. 640×360'ta kızıl iris ve nişangâh **okunmuyor**; 4.8 sn'de gözleri kapalı.
  - Shilda: saç, zambak ve omzu açık siyah elbise doğru. **Asa yok**, kurdele/püskül yok. Dış kollar şeffaf beyaz-gümüş dantel yerine koyu.
  - Shilda kadrajın küçük bir kısmında olduğu için tolere edilebilir.
- **(2) Kişilik:** Shilda ellerini kavuşturmuş, sakin ve uzaktan izleyen bir duruşta. Koruyucu ve gizemli karaktere uygun.
- **(3) Hareket:**
  - Kamera sabit, yüz erimesi ya da kıyafet morph'u yok.
  - Hayalet silüet 0.2 → 3.8 sn arasında tutarlı biçimde taç yaprağı ve partiküle dönüşüyor. Bu kasıtlı bir efekt, slop değil.
  - 4.8 sn'de bir taç yaprağı Noroi'nin yüzünün yarısını kapatıyor. Son kare için talihsiz bir an.
- **(4) Slop:**
  - Saatte rakam yok; bozuk yazı riski böylece önlenmiş.
  - **Akrep ve yelkovan 03:14'ü göstermiyor.** Kanonik saat 03:14 ve altyazı tam da "Saat 03:14'te durmuş" diyor; görselde ~01:15 ya da belirsiz bir açı var.
  - Cam kırığı akrebi andıran siyah bir üçgen oluşturuyor; büyütünce "üçüncü ibre" gibi okunuyor.
- **(5) Hikâye:**
  - Klip `keeper_controller.gd:867`'de nöbet izi çözülünce oynuyor. Bu, yerleşim olarak doğru.
  - Altyazı 2. satırı *"gölgedeki biri her düşüşünü sessizce sayar"* diyor, oysa Shilda ay ışığıyla aydınlanan kapıda açıkça görünüyor. Bu "gölgedeki biri" ile çelişiyor.
  - Yan etkisi de var: Shilda'nın kimliği cs02'deki "Adım Shilda" anından önce görsel olarak ifşa oluyor. Nöbet kanıtında "Adını söylemedi" yazdığı için yüzün tam görünmesi gerilimi azaltıyor.

**Koşullar (REDO gerekmez; poster/ikinci üretimde düzeltilmeli):**
1. Saat ibreleri 03:14'e ayarlanmalı: akrep 3'ün hemen üstünde, yelkovan 14 dakikada (3'e çok yakın). Alternatif olarak altyazıdaki "03:14" kaldırılabilir. Tercih ibreleri düzeltmek.
2. Shilda kapı gölgesinde, yüzü yarı karanlıkta olmalı; yalnız gümüş saç ve kızıl zambak parlamalı. Böylece altyazı ve kimlik gizemi korunur.
3. Video sonunda 4.8 sn'deki yüzü kapatan yaprak kesilmeli (son kareyi ~4.5 sn'de dondurmak yeterli).

---

## 3. `cs02_shilda_garden` — **REDO (YENİDEN ÜRET)**

Sahne: kırık camlı gotik limonluk, kızıl örümcek zambakları. Shilda diz çökmüş, Noroi yerde yatıyor.

- **(1) Kıyafet:**
  - Shilda'nın saçı, zambağı ve siyah-bordo astarlı elbisesi doğru.
  - **Asa kanona aykırı:** ince siyah bir mızrak/çubuk ve küçük bir süs var. Kanonik Muhafız Asası'ndaki **çember içinde kızıl yıldız-kristal ve sarkan kızıl damlalar yok**. Asanın göründüğü tek klip bu olduğu için bu hata kritik.
  - Kurdele/püskül yok. Dış kollar şeffaf beyaz-gümüş dantel değil, siyah tül.
- **(2) Kişilik:** Gözlerini kapatıp elini göğsüne koyması (2.5 sn) asil ve hüzünlü bir koruyucu ifadesi veriyor. Doğru ton.
- **(3) Anatomi ve mantık (kritik):**
  - **Noroi'nin başı kadrajın solunda, botları Shilda'nın sağında (4.8 sn karesinde net) görünüyor.** Yani Shilda, Noroi'nin gövdesinin **üstünde** diz çökmüş. Gövde etekle örtülü olduğu için ilk bakışta "kopuk bir baş" gibi okunuyor. Oyuncu gözüyle en rahatsız edici kare bu.
  - Asa tutuşu kareler arasında tutarsız: 0.2 sn'de sağ elde çapraz duruyor, 2.5 sn'de iki el göğüste ve asa omza yaslanmış gibi desteksiz kalıyor, 4.8 sn'de yeniden elde. Hafif yüzen asa hissi veriyor.
- **(4) Slop:** Yazı ya da filigran yok. Arka plan ve çiçekler iyi.
- **(5) Hikâye ve oyun mantığı:**
  - **Klip hiçbir yere bağlı değil.** `cs02_shilda_garden` yalnız `cinematic_overlay.gd:39`'daki altyazı sözlüğünde geçiyor; hiçbir `.gd`, `.tscn` ya da `.json` `play_once(..., "cs02_shilda_garden")` çağırmıyor. Oyuncu bu sahneyi **hiç görmez**.
  - **Altyazı dilbilgisi hatası:** *"Mühür bana saldırtıyor..."* anlamsız. "Saldırtmak" ettirgen fiil olduğu için cümle "mühür (birini) bana saldırtıyor" anlamına geliyor. Kastedilen anlam: **"Mühür beni sana saldırtıyor..."**
  - Görselle altyazının uyumu ise iyi: "kırmızı çiçeği bırakan da bendim" satırı Shilda'nın Noroi'nin yanında parlayan kızıl zambağı tuttuğu 0.2 sn karesiyle birebir örtüşüyor.

**GFlow düzeltme talimatı:**
- **Referans girdileri (i2v / i2i):** `docs/specs/refs/shilda_canonical_sheet.png` (özellikle sol tam boy figür ve "Accessories & Motifs → Guardian Staff" kutusu) ve `assets/portraits/portrait_noroi.png`.
- **Kompozisyon:**
  - Noroi sırtüstü, **kadraja paralel ve tamamen görünür** yatmalı: baş solda, gövde ve bacaklar sağa uzansın.
  - Shilda onun **baş ucunda, yanında** diz çöksün; Noroi'nin gövdesi eteğinin altında kalmasın.
  - Shilda'nın sol eli Noroi'nin göğsünün sol tarafındaki (kıymık) bölgenin üstünde, kızıl zambağı bırakmalı.
- **Asa:**
  - Uzun siyah sap ve tepede **gümüş çember içinde dört köşeli kızıl yıldız-kristal** olmalı, çemberden **sarkan kızıl damla kristaller** inmeli.
  - Asa sağ elde dik tutulmalı ya da yere dayalı olmalı, ve **5 sn boyunca elden çıkmamalı**.
- **Kıyafet:** Sol şakakta kızıl zambak ve **sarkan bordo kurdele/püskül** olmalı. Dış kollar **şeffaf beyaz-gümüş dantel** olmalı, siyah tül olmamalı. Siyah-bordo katmanlı etek korunmalı.
- **Negatif prompt:** `halo, extra fingers, floating staff, character sitting on another character, severed head look, 3D render, glossy plastic, text, watermark`.
- **Kamera:** Sabit ya da çok yavaş push-in; yaprak partikülleri korunabilir.

---

## 4. `cs03_subject_14` — **KOŞULLU PASS**

Sahne: 1995 deney kabul odası. Pencere ızgarası, borular, ayna, askıda palto. Masada yırtık fotoğraf ve kızıl çiçek var. Noroi göğsünü tutuyor, kıymık kızıl ışıkla parlıyor.

- **(1) Kıyafet:**
  - Noroi'nin saçı, yüz hatları ve **izleyici sağındaki kızıl iris** portreyle tutarlı.
  - Palto yüksek yakalı ama kapüşonlu pelerin-ceket; portredeki "yırtık gotik palto"dan daha temiz bir üniforma gibi. Deney kabulü bağlamında mantıklı, kabul edilebilir.
  - İriste nişangâh motifi yok. 360p'de zaten okunmazdı.
- **(2) Kişilik:** Yorgun, şaşkın ve acı çeken genç adam. Doğru ton.
- **(3) Hareket ve anatomi:**
  - El 4 parmak + başparmak, doğru. Yüz ve kıyafet 5 kare boyunca sabit.
  - **Göz rengi kayması var:** 0.2 sn'de **iki göz de pembe-kızıl**, 2.5–4.8 sn'de yalnız izleyici sağındaki göz kızıl. Klip başında asimetri bozuluyor (bkz. bellek kuralı: kızıl iris yalnız tek gözde).
  - Saç 2.5 ve 4.8 sn'de belirgin biçimde kabarıp hacim değiştiriyor. Hafif AI "nefes alma" etkisi; kabul sınırında.
- **(4) Slop:** Fotoğraftaki figür bulanık siluet, bozuk yüz ya da yazı yok. Aynada Noroi değil koyu bir siluet görünüyor. Açı olarak tartışmalı ama "oda hatırlıyor" teması için ürkütücü ve kabul edilebilir.
- **(5) Hikâye:**
  - `experiment_intake.json` ile örtüşüyor: "eşyalar: cep saati, yırtık fotoğraf, bir defter… göğüs **sol** kıymık". El Noroi'nin **sol** göğsünde.
  - Klip `experiment_intake.tscn` CoatCinematicScript'te palto rölikine bağlı; askıdaki palto da sahnede var.
  - Altyazı "1995... Denek 14" doğal ve erken spoiler değil, çünkü oyuncu aynı odada terminalden zaten okuyor.

**Koşullar:**
1. İlk ~0.5 sn kırpılmalı ya da sol göz griye renk düzeltmesiyle çekilmeli. Aksi halde klip ilk karede tek göz kuralını çiğniyor.
2. Opsiyonel: yeniden üretilecekse `portrait_noroi.png` referansıyla `only right-of-frame iris red with crosshair reticle, other eye grey` kısıtı eklenmeli.

---

## 5. `cs04_night_1927` — **KOŞULLU PASS** (en güçlü klip)

Sahne: kızıl yangın ışığıyla dolu odada Shilda çatlak camın ardında elleriyle cama dayanıyor. Kukuletalı X demir kapının çark kilidini çeviriyor ve uzaklaşıyor.

- **(1) Kıyafet:**
  - X: yüzü tamamen karanlık, uzun kukuletalı gotik pelerin, göğüste kızıl taşlı broş. `portrait_x.png` ile birebir.
  - Shilda: zambak, **kurdele/püskül (yalnız bu klipte var)**, siyah dantel yaka ve omzu açık elbise doğru. Dış kollar yine siyah tül, beyaz-gümüş dantel değil.
  - Asa yok. 1927'de Shilda henüz Muhafız değil, insan kurban olduğu için **bu doğru bir tercih**.
- **(2) Kişilik:**
  - Shilda'nın dehşeti ve çaresizliği güçlü ama asaletini kaybetmiyor.
  - X soğuk ve acele etmeden uzaklaşıyor. Kurucu figürüne uygun.
- **(3) Hareket ve anatomi:**
  - Shilda'nın iki elinde de 5 parmak var, 5 kare boyunca yüz stabil.
  - **X'in broşu 4.8 sn'de pelerinin sırtına taşınıyor:** X arkasını dönünce kızıl taş sırtın ortasında görünüyor. Klasik AI morph artefaktı; dikkatli oyuncu fark eder.
  - X'in 2.5 → 3.8 sn arasındaki dönüşü hızlı ama kesintisiz; sıçrama yok.
- **(4) Slop:** Yazı ya da filigran yok. Kıvılcım ve kor partikülleri iyi. 2D gotik anime dili tutarlı.
- **(5) Hikâye:**
  - `mirrors_1927.tscn`'de bağlı. "17 Haziran 1927, 03:14" ENEMY_LORE_ART_BIBLE ile uyumlu.
  - "68 yıl" doğru: 1927 → 1995.
  - **Altyazı ile görsel çelişiyor:** *"…ve 68 yıl boyunca camın ardından izledi"* diyor, ama görselde camın ardında olan **Shilda**, X ise arkasını dönüp **gidiyor**.

**Koşullar:**
1. Videoyu ~3.6 sn'de (X dönmeden önce) kesmek ya da son 1 saniyede X'i kadraj dışına çıkarmak broş morph'unu ortadan kaldırır.
2. Altyazı 2. satırı görsele uydurulmalı. Örnek: *"Kurucu X kapıyı dışarıdan kilitledi — ve arkasına bakmadan yürüdü."* Alternatif olarak "izleme" motifi korunacaksa X camın önünde durup izlemeli; bu da yeniden üretim gerektirir.

---

## 6. Klipler arası tutarlılık

| Detay | Kanon | cs01 | cs02 | cs04 |
|---|---|---|---|---|
| Kızıl zambak | ✅ | ✅ | ✅ | ✅ |
| Kurdele/püskül | ✅ | ❌ | ❌ | ✅ |
| Beyaz-gümüş dantel dış kol | ✅ | ❌ | ❌ | ❌ |
| Muhafız Asası (çember + yıldız-kristal) | ✅ | — | ❌ yanlış tasarım | — (bilinçli) |
| Hale yok | ✅ | ✅ | ✅ | ✅ |

**Sistematik sapma:** Üç klipte de Shilda'nın şeffaf beyaz-gümüş dantel dış kolları siyah tüle dönüşmüş. Siluet ve palet kanona yakın kaldığı için tek başına REDO sebebi değil. Ama cs02 yeniden üretilirken bu da düzeltilmeli ve gelecekteki tüm Shilda üretimlerinde prompt'a **`sheer white-silver lace outer sleeves over black-burgundy layered ceremonial gown`** sabit olarak eklenmeli.

---

## 7. Kod ve metin bulguları (`scripts/ui/cinematic_overlay.gd`)

| # | Satır | Bulgu | Öneri |
|---|---|---|---|
| T1 | 40 | "Mühür **bana saldırtıyor**" — ettirgen fiil yanlış, cümle anlamsız | "Mühür **beni sana saldırtıyor**..." |
| T2 | 37 | "gölgedeki biri" ↔ cs01'de Shilda aydınlıkta görünüyor | Görsel düzeltilmeli (§2 koşul 2) ya da metin "kapının eşiğindeki biri" yapılmalı |
| T3 | 49 | "camın ardından izledi" ↔ cs04'te X uzaklaşıyor | §5 koşul 2 |
| T4 | 36 | "03:14" ↔ cs01'deki saat ibreleri 03:14 göstermiyor | §2 koşul 1 |
| W1 | — | **`cs02_shilda_garden` hiçbir yerde `play_once` ile çağrılmıyor**; yalnız sözlükte var | REDO sonrası uygun ilk Shilda tanışma anına bağlanmalı (ör. Shilda'nın ilk kez adını söylediği diyalog sonu) |
| S1 | 29 | Altyazı fontu `PixeloidSans` (piksel font), yumuşak 2D anime videonun üstünde stil kontrastı yaratıyor | Düşük öncelik; mevcut UI diliyle tutarlılık için kabul edilebilir |

Erken spoiler kontrolü: cs01 ve cs03 metinleri, bulundukları odada oyuncunun zaten edindiği bilgiyi aşmıyor. cs04'teki "Bu bir kaza değildi / Kurucu X" ifşası `mirrors_1927` (geç bölge) için uygun. cs02'deki "Adım Shilda" ifşası, bağlanacağı yere göre yeniden değerlendirilmeli.

---

## 8. Öncelik sırası

1. **cs02 REDO:** Noroi'nin üstüne oturma ve kopuk baş görüntüsü, kanona aykırı asa → GFlow ile §3 talimatlarına göre yeniden üretilmeli. Ardından oyuna bağlanmalı (W1).
2. **T1 dilbilgisi düzeltmesi:** Tek satır, hemen yapılabilir.
3. **cs03 ilk 0.5 sn kırpma:** Çift kızıl göz sorununu çözer.
4. **cs04 ~3.6 sn kesim + altyazı uyumu:** Broş morph'u ve metin-görsel çelişkisi.
5. **cs01 saat ibreleri ve Shilda'nın gölgede kalması:** Bir sonraki üretim turunda.
6. Shilda portre seti dokunulmadan korunmalı. Gelecekteki tüm Shilda üretimleri için birincil yüz referansı `portrait_shilda.png` olmalı.

---

## 9. Düzeltme Sonrası Bağımsız Yeniden Denetim

- **Tarih:** 2026-12-16
- **Denetçi:** bağımsız yeniden denetim alt ajanı (Gemini 4 Neon) — yalnızca bu bölüm eklendi; hiçbir oyun dosyasına, görsele, videoya veya `PROGRESS.md` dosyasına dokunulmadı.
- **Yöntem:** `ffprobe` ile 4 `.ogv` klibinin güncel süreleri ölçüldü (tümü 640×360, Theora, 24 fps). Her klipten başlangıç (`0.10 sn`), çeyrek, orta, üç-çeyrek ve bitiş (`süre - 0.10 sn`) olmak üzere 5'er zaman karesi (toplam 20 kare) `/tmp/trr_visual_recheck/<id>/` altına çıkarıldı; ayrıca 4 `.png` poster, `cs03` 0.00 sn göz kırpımı, `cs04` 3.20–3.92 sn kuyruk kareleri ve `cs01`/`cs02` detay kırpımları tek tek görsel olarak incelendi. Altyazılar `scripts/ui/cinematic_overlay.gd` (satır 33–52) üzerinden doğrulandı.

### Yeniden Denetim Karar Tablosu

| Klip | Süre | İncelenen Kareler (sn) | Önceki Kritik Bulgular | **Karar** |
|---|---|---|---|---|
| `cs01_awakening_rift` | `5.00 sn` | `0.10 / 1.25 / 2.50 / 3.75 / 4.90` + poster | Saat 2 ibre + rakamsız/kırıksız, Shilda yüzü tam gölgede, son karede yaprak engeli yok | **PASS** |
| `cs02_shilda_garden` | `5.00 sn` | `0.10 / 1.25 / 2.50 / 3.75 / 4.90` + poster | Noroi baş–bot tam görünür, kanonik Muhafız Asası sabit, şeffaf beyaz-gümüş dantel kollar, T1/W1 giderildi | **PASS** |
| `cs03_subject_14` | `4.42 sn` | `0.00 / 0.10 / 1.10 / 2.21 / 3.31 / 4.32` + poster | Başlangıç ~0.58 sn kırpılmış; tüm karelerde yalnız izleyici-sağ göz kızıl | **PASS** |
| `cs04_night_1927` | `3.96 sn` | `0.10 / 0.99 / 1.98 / 2.97 / 3.20–3.92` + poster | ~3.96 sn kırpım + kararma ile sırta broş sıçraması yok; T3 altyazısı görselle %100 uyumlu | **PASS** |

### Klip Bazlı Bulgular

1. **`cs01_awakening_rift` — PASS (`5.00 sn`)**
   - **Cep saati:** Kadran tamamen rakamsız/yazısız ve önceki denetimdeki "3. ibre" hissi veren siyah cam kırığı tamamen temizlenmiş. Yalnızca 2 net ibre var ve ikisi de 03:14 bölgesinde (yatay/ekran eksenine göre akrep 3'te, yelkovan ~10–14 dk aralığında; eğik kurma kolu eksenine göre yelkovan ~14. dakikada).
   - **Shilda silüeti:** Sağ arka kemerdeki figürün yüzü baştan sona tamamen gölgede kalıyor; erken yüz ifşası yok, hale yok, kol manşetlerinde şeffaf beyaz-gümüş dantel kenar ipucu seçiliyor. `"Ve gölgedeki biri, her düşüşünü sessizce sayar."` altyazısıyla tam uyumlu.
   - **Noroi ve son kare:** Noroi'nin izleyici-sağ gözü kızıl, sol gözü gri olarak net okunuyor; battaniye üstündeki el 5 parmak ve temiz. Kızıl taç yaprakları hayaletten sağa (Shilda'ya doğru) sürükleniyor; `4.90 sn` dâhil hiçbir karede Noroi'nin yüzünü kapatan yaprak yok.
   - *Engel olmayan küçük notlar:* Saat kurma kolu ~25° sola eğik olduğundan, akrep eğik 12 eksenine göre 3 çizgisinin hafif (~15°) altında duruyor; 360p 5 sn oynatımda 03:14 hissini bozmuyor. Shilda'nın saçındaki küçük kızıl zambak silüette izleyici-sağda (kanonda izleyici-sol).

2. **`cs02_shilda_garden` — PASS (`5.00 sn`)**
   - **Kompozisyon ve anatomi:** Önceki `REDO` sebebi tamamen çözülmüş. Noroi zeminde soldan sağa sırtüstü yatıyor; başı, gövdesi, kolu ve her iki botu eksiksiz görünür. Shilda onun gövdesinin üstüne oturmuyor, yanında/arkasında diz çöküyor — kopuk baş hissi sıfır.
   - **Muhafız Asası:** Kanonik `shilda_canonical_sheet.png` tasarımıyla birebir: uzun siyah sap, tepede gümüş çember + 4 köşeli haç/yıldız uzantıları + merkezde 4 köşeli kızıl yıldız-kristal + iki yandan sarkan kızıl damla kristaller. Asa `0.10–4.90 sn` boyunca Shilda'nın sol elinde sıkıca kavranmış ve dip ucu yere dayalı; havada yüzme veya morph yok.
   - **Kıyafet, eller ve ifade:** Her iki kolda **şeffaf beyaz-gümüş dantel dış kollar** net biçimde mevcut; siyah-bordo katmanlı elbise, zincir omuz askıları, siyah dantel yüksek yaka doğru ve **hale yok**. Sağ el 5 parmakla parlayan kızıl örümcek zambağını Noroi'nin sol göğsüne bırakıyor; yüz ifadesi `2.50 sn`'de göz kırpıp melankolik tonda sabit kalıyor.
   - **Altyazı ve bağlantı:** `cinematic_overlay.gd:40` `"Adım Shilda. Mühür beni sana saldırtıyor..."` olarak düzeltilmiş (T1 kapalı); `scripts/story/shilda_garden_trust.gd:65` üzerinden oyuna bağlanmış (W1 kapalı).
   - *Engel olmayan küçük notlar:* Shilda'nın saç zambağı bu klipte izleyici-sağ şakakta (kanon/portrelerde izleyici-sol) ve zambağın altındaki bordo kurdele/püskül belirgin değil (yalnızca ince sarkıt izi seçiliyor). Sahne bütünlüğü ve asa/dantel sadakati çok yüksek olduğu için `PASS` kararını değiştirmiyor.

3. **`cs03_subject_14` — PASS (`4.42 sn`)**
   - **Tek kızıl göz kuralı:** Klip başından ~0.58 sn kırpılarak `4.42 sn`'ye indirilmiş. Hem posterde hem `0.00 sn` (ilk kare yakınlaştırma) hem `0.10 / 1.10 / 2.21 / 3.31 / 4.32 sn` karelerinde **yalnızca izleyici-sağ göz kızıl**, izleyici-sol göz gri. Çift kızıl göz hatası tamamen giderilmiş.
   - **Anatomi ve tutarlılık:** Sol göğüsteki kızıl kıymık parıltısı `1.10–2.21 sn`'de temiz nabız atıp `3.31–4.32 sn`'de duruluyor. Göğüsteki el 5 parmak ve sabit; palto, masa üstündeki çiçek/fotoğraf ve askıdaki palto tutarlı.

4. **`cs04_night_1927` — PASS (`3.96 sn`)**
   - **Broş morph kontrolü:** Klip `3.96 sn`'ye kırpılıp son karelerde yumuşak kararma ile bitirilmiş. `3.20 → 3.40 → 3.60 → 3.80 → 3.86 → 3.92 sn` adım adım incelendi: Kurucu X çarkı bırakıp sağa dönerken `3.80 sn`'de pelerin sırtı tamamen düz koyu kumaş (göğüs broşu yalnız ön yaka kenarında milimetrik seçiliyor); `3.86 sn` (`süre - 0.10 sn`) ve `3.92 sn`'de sırta sıçrayan/morph olan hiçbir kırmızı taş yok.
   - **Shilda ve altyazı uyumu:** Shilda'da kızıl zambak + bordo kurdele/püskül (kanonik tarafta), siyah dantel yaka, hale yokluğu ve iki elde 5'er parmak hatasız. `cinematic_overlay.gd:49` `"Kurucu X kapıyı dışarıdan kilitledi — ve arkasına bakmadan yürüdü."` satırı görselle %100 örtüşüyor.
   - *Taşınan küçük not:* `cs04` yeniden üretilmeden kırpıldığı için Shilda'nın dış kolları önceki raporda (§5/§6) belirtildiği gibi siyah tül kalmış; 1927 sahnesi tutarlılığı içinde kabul edilebilir.

### Genel Sonuç
Önceki denetimdeki 6 kritik bulgunun (cs01 saat & gölge & yaprak, cs02 kompozisyon/asa/dantel/T1/W1, cs03 ilk kare çift kızıl göz, cs04 broş morph & T3 altyazı) tamamı giderildi. **4/4 ara sahne klibi `PASS` aldı**; ek yeniden üretim (`REDO`) gerekmiyor.
