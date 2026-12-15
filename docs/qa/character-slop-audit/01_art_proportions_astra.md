# Noroi ve Shilda · Sanat yönetimi, piksel işçiliği ve oranlar

15 Aralık 2026 · v1.21.1 · 640×360 · Statik görsel inceleme

## Yönetici özeti

**İki karakteri aynı oyuna taşıyacak ilk karar, 74 ve 89 px boyları koruyup başları 14 ve 15 px olarak yeniden kurmak.** Noroi'nin saçı omuzlarından geniş, yüzü ve pelerini birbirine yakın sıcak ara tonlarda eriyor. Shilda'nın saçında büyük, soğuk renk blokları var, fakat gövdesi koyu bir lekeye dönüşüyor. Aynı zeminde biri küçük bir figür, diğeri çok daha uzaktan çizilmiş bir yetişkin gibi okunuyor. Shilda'yı küçültmek bu farkı büyütür.

**Mevcut iki ana kareyi yeni animasyonlara kaynak olarak onaylamıyorum.** Önce Shilda için A'nın giysi ve asasını, B'nin saç kütlelerini ve çiçeğini birleştiren tek pozu bitirin. Noroi'nin yeni oranı sonraki onay için öneridir. [14 Aralık kararı](../../specs/refs/prompts/BRIEF.md) bu turda yalnız Shilda üretimine izin veriyor.

### Öncelikli bulgular

P0 ana kare onayını durdurur. P1 animasyon seti tesliminden önce çözülür. P2 son temizlikte kontrol edilir. Kareler sıfırdan başlar. `N/` = `assets/characters/noroi_motion/`, `K` = [assets/characters/keeper_sheet.png](../../../assets/characters/keeper_sheet.png). Koordinatlar kare içinde, sınırlar dahil.

| Öncelik | Dosya ve kare | Kanıt | Karar |
|---|---|---|---|
| P0 | [N/idle/00.png](../../../assets/characters/noroi_motion/idle/00.png) | 1.415 opak pikselde 1.153 RGB, 1.026 renk yalnız bir kez kullanılıyor. 236 sınır pikselinde 225 renk var. | Konturu ve ışık düzlemlerini elle yeniden kur. Palete indirgemek tek başına yeterli olmaz. |
| P0 | K · `observe/00`, `human_idle/00` | 59×98 ve 59×87 px. İkisinde de asa yok. İlkinde dikenli yay başı çevreliyor, ikincisinde 144 piksel silinmiş. | İki formda da 89 px beden ve elde haçlı halka. Baş arkasındaki halkayı kaldır. |
| P0 | K · `human_idle/02` · atlas başlangıcı (208,1024) | JSON'da 0 tekil piksel. Buna rağmen baş arkasında (39,39)–(41,44), saçta (25,60)–(34,65) sınırlarında iki kopuk 16 px küme var. | Başın ve saçın dış çizgisini yeniden çiz. İnsan pozunu yalnız silgiyle türetme. |
| P1 | N/idle/00.png ve K · `observe/00` | Noroi'de y=28 boyunca 23 px saç genişliğine karşı y=44'te 18 px omuz/giysi genişliği. Shilda'da halenin tepesi y=25, açık saç tepesi yaklaşık y=36. | Oranı saç tepesi–çene ve saç tepesi–zemin üzerinden denetle. Aksesuarı ölçüden çıkar. |
| P1 | N/idle/00.png, N/soul_cast/01–02.png | İlkinde (54,31) kızıl. Diğer ikisinde aynı kırmızı yalnız x=85–91 aralığındaki efektte. `flip_h` tek profili aynalıyor. | Sağ irisi her görünür pozda, iki yönde yüz bölgesinden denetle. |
| P1 | K · `observe/00`, `talk/03`, `warn/02` | İlkinde 27 renk, saçın açık grisi y=99'da bitiyor, etek y=122'de. El açılınca bile kol ile gövde aynı koyu alanda birleşiyor. | Zemine uzanan iki saç tutamı, açık lila dış kat ve içi bordo çan kol çiz. |
| P2 | N/run/00,02,04,06.png · K `dash/00` | Koşunun bu dört karesinde birer tekil piksel, Shilda'da üç tane. | Normal hareketlerde bağlantısız artıkları temizle. |
| P2 | K · `disappear/00–04` | Tekil piksel dizisi 0 → 5 → 41 → 91 → 110. Son karede 226 opak pikselin %48,7'si yalnız. | Çözülmeyi ayrı değerlendir. Rastgele parazit yerine yönü izlenen kümelerle bitir. |

## Noroi · Saçın altında kaybolan silüet

[Panodaki normal formda](../../specs/refs/noroi_design_board.png) ince, uzun bacaklar, yüksek yaka, çapraz bordo atkı ve arkasından yırtılarak sarkan koyu kumaş var. Açık renkli büyük kumaş yüzeyi lanetli forma ait. [Mevcut karelerde](evidence/noroi_all_frames.png) her iki omuzdan aşağı tek açık kama iniyor. `idle/00`'da kolu örtüyor, `run/00` ve `run/02`'de aynı sivri uçlar geriye uzuyor. Hız okunuyor ama kumaşın ağırlığı ve dirseğin yeri kayboluyor. Koyu ana kütleyi geri getir. Yırtıkları iki eşitsiz uç ve arada 1–2 px boşlukla tanımla. Koşuda uçlardan biri omzu bir kare gecikmeyle izlesin.

**Yüz ve göz.** Saçın pudra pembesiyle `#DCB4A0` ten (12 px) ve `#A67678` gölge (7 px) yüzü bronz gösteriyor. Kül beyazı saçın altına soğuk gölge, soluk tene tek açık yüzey, çenenin altına koyu yaka yerleştir. Bordoyu göğüsteki ince dikey şeritten boyunda 3–4 px kalınlıkta çapraz atkıya taşı. Kemer tokası ve zincir bu ölçekte ikinci planda kalmalı.

`idle/00`'da `#C8324A` iris ve yanındaki `#FFF4F5` ışık noktası var. Bu ayrıntı korunmalı. [face_direction](../../../scripts/player/player_controller.gd#L885) tüm yüzü çeviriyor. Böylece aynı kızıl nokta ters profilde diğer gözü temsil ediyor. **Anatomik sağ iris her formda kırmızı.** Sağa bakan açık profilde 1 px kırmızı ve koyu üst kapak kullan. Sola bakarken görünen sol iris nötr kalsın, sağ göz gizliyse kırmızıyı sola taşıma. Yön başına küçük yüz varyantı yeterli. `attack/04` ve `soul_cast/01–02`'de perçem gözü örtüyor. Kapalı/gizli gözü açık iris hatası sayma. Lanet mührünü beden grafiğine gömme.

**Bulanıklığın kaynağı.** [Metriklerde](evidence/palette_metrics.json) 57 Noroi ve 69 Shilda karesinin tamamında yarı saydam piksel sayısı sıfır. Noroi'nin bulanıklığı opak RGB geçişlerinde. `idle/00`'da pelerinin y=55, x=42–47 şeridi altı pikselde altı yakın renk taşıyor. `#CDBBBC`, `#CDBABC`, `#CCBABC` gibi farklar kıvrım tarif etmiyor. Saç kubbesi ve pantolonun ortası açık, çevresi giderek koyu. Bu yastık gölgelemesi ışığın yönünü siliyor. Sınırda da benzer ara renkler sahte kenar yumuşatma etkisi veriyor. Bu izler yumuşak küçültmeyle uyumlu. Kaynak PNG üretim aracını kanıtlamıyor.

En sık 20 renk Noroi'de yalnız 155/1.415 pikseli (%11,0), Shilda `observe/00`'da 3.481/3.574 pikseli (%97,4) kapsıyor. Noroi'nin 14 animasyonunda kare başına 748–1.791 renk var (`fall/02`–`attack/03`). İlk düzeltme saç, yüz ve ceket için açık–orta–koyu alanları yeniden çizmek. Kontur boyasıyla çevrelemek içteki bulanıklığı bırakır.

## Shilda · Halenin örttüğü tasarım sorunu

[Panoda](../../specs/refs/shilda_design_board.png) kimliği kuran üç biçim şakaktaki açık kızıl zambak, yere kıvrılan gümüş saç ve öndeki tören asası. [Mevcut sette](evidence/shilda_all_frames.png) baş arkasındaki dikenli yay ilk bakışta okunuyor. Şakaktaki dar çizgiler bu yayın devamı gibi. Yüzün ışığı saçla birleşiyor, gözün kırmızısı kayboluyor. `observe/00`'da `#8E869B` %17,3, `#C5BED0` %12,6, `#E8E4EC` %7,8. Bu üç tonun en alt satırları sırasıyla 108, 99 ve 89. Yerde kalan koyu kuyruk elbise gibi okunuyor. Yere kadar uzanan açık saç kıvrımı yok.

Eteğin `#352532` ve `#432F3D` tonları tek başına karenin %26,9'unu kaplıyor. Omuz, kol, bel ve eteği ayırması gereken değişimler küçük bordo beneklere dağılmış. `talk/03` ile `warn/02`'de elin altında genişleyen açık bir çan ve koyu kırmızı astar hareketi okunur kılar. Eteğin siyah merkezini koru, üstüne üç büyük çapraz soluk lila panel bindir. Tül hissini örtüşmede bir ton koyulaştırarak ver.

**İnsan formu.** Sekiz `observe`–`human_idle` çifti aynı koordinatlarda karşılaştırıldığında toplam 1.162 opak piksel eksiliyor. Eklenen piksel ve kalan piksellerde renk değişimi sıfır. `02`'deki kopuk yay bu yüzden kalıyor. `human_idle` için omzu 1 px indir, dirseği gevşet, başı sakinleştir. Zambak, kırmızı göz, fiziksel beden, asa ve elbise iki formda da kalmalı. Bekçi'nin dik duruşu ve sıkı kavrayışı ayrımı taşıyabilir.

### İki denemenin kararı

| 104×128 aday | Doğrulanan ölçü | Alınacak ve düzeltilecek öğeler |
|---|---|---|
| [A](../../specs/refs/staging/shilda_astra/shilda_observe_a.png) | 15 renk, 3.516 opak px, x=12–85, y=27–122. Asa dahil 96 px, beden 89 px. | Ana poz, etek, çan kol ve açık halka güçlü. Saçla etek arasında zeminde x=20–21 boş. Saçın orta bölümündeki parçalı parlamaları birleştir. Halka başla yarışıyor. |
| [B](../../specs/refs/staging/shilda_astra/shilda_observe_b.png) | 15 renk, 3.206 opak px, x=10–75, y=34–122. Asa tepesi y=38. | Zambak ve beyaz yüzeyler 1×'te daha net. Saç tek zikzak şeride dönüyor. Etek düz bantlar halinde. Asa tepesi saçtan 4 px aşağıda, halka içi dar. |

İki adayın da alfası yalnız 0/255. [Astra notundaki](../../specs/refs/prompts/astra_shilda.md) A tabanını korurdum. B'den beyaz alanları ve açık çiçeği alıp A'nın iki ayrı saç kıvrımına uygularım. Çiçeğe yaklaşık 10×11 px ve yaprak aralarına 1 px çentik ayır. Asayı x=73'te tut. 15 px dış çaplı açık gümüş çemberi iki yanda 2 px taşan haç, ortada kızıl dört uçlu yıldız ve iki damlayla tamamla. Sap ile etek arasında en az 2 px boşluk bırak. Bu halka iki formda da asanın parçası. Başta ikinci bir hale kullanma.

## 640×360 oyun içi okuma

1920×1080 görüntülerin her 3×3 bloğunun merkezini örnekledim. Ayak eksenleri Noroi (150,288), Shilda (250,288). Karşılaştırma sağa bakan Noroi ve sola çevrilmiş Shilda'nın opak RGB değerleri üzerinden yapıldı.

- [Kütüphane](evidence/live_library_pair.png) · Shilda `observe/05` ile 3.559/3.559 piksel eşleşiyor. Noroi `idle/00`'da 190 piksel farklı. Farkın tamamı x=37–59, y=44–57 bölgesinde, “Kaydı dinle” yazısının altında. Bu karede göğüs ayrıntısını çoğaltmak boşa gider. Yaka, baş ve dış hat önem kazanıyor.
- [Aynalar](evidence/live_mirrors_pair.png) · Noroi `idle/00` tam eşleşiyor (1.415/1.415). Shilda `observe/01` eşleşmesi 3.454/3.533. Noroi'nin pelerini saçla aynı açıklıkta, ayakkabıları karanlık tabana gömülüyor. Shilda'nın yayını arka planın kırıkları kesiyor. “Eski Kayıt” yazısı iki karakter arasına giriyor. Yeni asanın bu konumda okunması ayrıca sınanmalı.
- [Çekirdek ek kontrolü](evidence/live_core_human_pair.png) · Dosya adına karşın `observe/00`'dan `human_idle/00`'a geçerken silinen 144 pikselin 142'si görüntüde birebir mevcut. Bu kare insan formunu doğrulamıyor. Nedenini belirlemek için sahne durumunun ayrıca incelenmesi gerekir.

## Görsel stil ve anatomi kılavuzu

[Noroi panosu](../../specs/refs/noroi_design_board.png) 179 ve 216 cm verir. Shilda panosunun insan boyu etiketi yaklaşık 178 cm. [BRIEF](../../specs/refs/prompts/BRIEF.md) iki formu da 216 cm olarak sabitliyor ve [eski rehberin](../../specs/ENEMY_LORE_ART_BIBLE.md) tunik ve asa kısıtlarını geçersiz kılıyor. Dönem, mat malzemeler, palet ve sert alfa kuralları korunuyor.

**Ölçek hesabı** · 216/179 = 1,2067. 74 × 216/179 = 89,296 px. 89/74 = 1,2027, yuvarlama farkı %0,33. 98/74 = 1,3243 halenin de ölçüye girmesinden kaynaklanıyor. `human_idle/00` 87 px, döngü 86–88 px. 98 px grafiği bütünüyle 89'a sıkıştırmak 87 px'lik gövdeyi yaklaşık 79 px'e düşürür.

**Baş oranı** · “1:3,5 ve 1:6” görsel izlenimi tarif ediyor. [Yan yana büyütmede](evidence/scale_and_palette_compare.png) Noroi'nin en üst tutamından çene çizgisine y≈18–36 yaklaşık 19 px (3,9 baş), Shilda'nın açık saçından çenesine y≈36–54 yaklaşık 19 px (4,6 baş). Çene ve saç sınırı yoruma açık. Noroi'yi çocuksu gösteren baş genişliği ve boynu örten açık yaka da hesaba katılmalı. **Önerim ince gotik oranlara geçmek.** Aşağıdaki ölçüler yeni nötr poz hedefleri.

| Ölçü | Noroi | Shilda · iki form |
|---|---|---|
| Kare ve dik beden | 96×96, y=18–91, 74 px (%20,6 ekran) | 104×128, y=34–122, 89 px (%24,7 ekran) |
| Saç tepesi–çene | 14 px, y=18–31, 1:5,29 | 15 px, y=34–48, 1:5,93 |
| Yapı | Baş genişliği 14–16 px, omuz 18–20 px, kemer y≈50, diz y≈71 | Eksen x≈52, omuz y≈53, bel y≈68, etek üçgeni yere kadar |
| Zemin ve fizik | Ofset (0,−44), [gövde](../../../scenes/player/player.tscn) 18×36, merkez (0,−18) | Ofset (0,−59), [gövde](../../../scenes/keeper/keeper.tscn) 28×56, merkez (0,−28), ayrı engel 36×64 |

[Noroi](../../../scripts/player/player_controller.gd#L97) ve [Shilda](../../../scripts/keeper/keeper_controller.gd#L108) için son opak satırın alt kenarı sırasıyla 91+1−48−44 = 0 ve 122+1−64−59 = 0. Çarpışma kutuları bedenlerden zaten 38 ve 33 px kısa. Baş küçülünce açılan alanı boyun, gövde ve bacağa dağıt. Ayak eksenini, ofseti ve kutuları sabit tut. Saç, asa veya pelerin kutuyu büyütmemeli. Alçak geçit, duvar kenarı ve dönüşte görsel taşmayı ayrıca denetle.

### Teslim ölçütleri

1. **Palet** · Karakter başına animasyonların tamamında ortak 16 renk hedefi, 20 kesin üst sınır. Daha azı uygundur. Sayım opak RGB üzerinden yapılır. Malzeme başına 2–3 düz ton, üst soldan tek ışık. Koyu kumaş `#221B27 → #322A39 → #493F51`, açık kumaş `#8E8196 → #AB98A9 → #E1D3D1`, bordo `#521D29 → #7E2D3A → #A73651`. `#E8E4EC` saç, `#C8324A` sağ iris vurgusu. HSV doygunluk ve değer birlikte 0,72'yi aşan alan en fazla %1,5.
2. **Kenar** · 1 px erik siyahı `#221B27` dış çizgi. Koyu zeminde kaybolan bot ve etekte ışık alan kısa bölümü `#493F51` ile değiştir. İkinci bir çevre çizgisi ekleme. Alfa 0/255, nearest, gölgede renk serpme yok.
3. **Silüet** · Noroi'de atkı–çene, kol–pelerin ve iki bot ayrılmalı. Shilda'da saç–etek, çan kol–gövde, asa–etek ve halkanın dört iç boşluğu 1×'te seçilmeli. Zincir, dantel ve tek tek saç telleri ilk elenecek ayrıntılar.
4. **Hareket** · Nötr ana kareyi iki odada, iki yönde onayladıktan sonra `observe` için 8 kare/7 fps ve 07→00 geçişini kontrol et. Baş ve omuz nefesi en fazla 1 px, sap ve zemin sabit. [keeper.tres](../../../assets/characters/keeper.tres) 9 atlas satırına 10 animasyon yerleştiriyor. `flower` farklı satırların son iki sütununu kullanıyor. Denetimi animasyonun gerçek dikdörtgenlerinde yap.
5. **Piksel kontrolü** · Efektsiz pozlarda gerekçesiz kopuk küme sayısı sıfır. Sekiz komşulukla tüm bileşenleri say. Sadece tek pikselleri aramak `human_idle/02`'yi kaçırır. Sınır rengi ölçümünde ise dört yönden en az biri saydam olan opak pikseller sayıldı.

**Kapsam** · [JSON](evidence/palette_metrics.json) içindeki 126 kareyi kaynak PNG'lerle sınır kutusu, opak piksel, renk, ara alfa ve tekil piksel sayıları bakımından karşılaştırdım. Sayılar eşleşti. Oyun içi değerlendirme mevcut kayıtlara dayanıyor. Yeni pozlar ve çarpışma davranışı motorda sınanmadı.
