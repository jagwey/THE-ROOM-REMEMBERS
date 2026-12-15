# Noroi ve Shilda · Karşı inceleme ve bağlayıcı oylar

15 Aralık 2026 · v1.21.1 · Astra 6.3 · Eleştirmen 2

**[01](01_art_proportions_astra.md) için verdiğim 14/15 px baş önerisini geri çekiyorum.** Yetişkin silüetini omuz, boyun ve bacak oranlarıyla kurmak mümkün. Yüzü daha da küçültmek, en önemli ayrıntıyı bir örnekleme hatasına teslim ediyor. [02](02_color_bubbles_neon.md) renk uyumunu kontrastla karıştırıyor. [03](03_animations_code_opus.md) zamanlama hatasını doğru buluyor, önerdiği geçici menzil değişikliği karşılaşmayı değiştiriyor. [04](04_pipeline_testlab_carbon.md) için en büyük risk, gerçek odada kesilen asanın laboratuvarda onay alması.

## Altı bağlayıcı oy

| Oy | Karar | Gerekçe |
|---|---|---|
| 1 · Noroi | **İnce gotik silüeti yeniden çiz.** 179 cm, 74 px, baş 17×16 px, 4,63 baş. Normal formda koyu yırtık pelerin ve bordo çapraz atkı. Cursed formda uzun, soluk ve parçalı pelerin. | [Noroi panosunda](../../specs/refs/noroi_design_board.png) laneti kumaşın kapladığı alan da anlatıyor. Tek kalıbı boyamak bu ayrımı siliyor. Dev mühür ayrı efekt olarak kalmalı. |
| 2 · Shilda | **Guardian ve Human için 216 cm, 89 px, baş yüksekliği 18 px, 4,94 baş.** İkisinde de hale yok. Açık halkalı, haçlı tören asası var. | [Shilda panosundaki](../../specs/refs/shilda_design_board.png) zambak ve asa zaten iki odak. Üçüncü halka yüzü boğuyor. Guardian dik durup asayı sıkı tutsun. Human omuzlarını indirsin, eli gevşesin, nefesi görülsün. |
| 3 · Portre | **B.** Yedi tutarlı, yüksek çözünürlüklü 2D portre, ince gotik çerçeve, renk çarpanı `Vector3.ONE`. | Mevcut iç alan 60×60. A'nın 64×64 ızgarası ilk gösterimde bozuluyor. Yakın planda ifadeyi korumak daha değerli. |
| 4 · Sıra | **Önce mevcut odada referans kaydı ve P0 zamanlama testleri, ardından P0 düzeltmeleri.** Küçük laboratuvar ile diyalog denemesi paralel. Sonra tek Shilda pozu ve onaylı hibrit deneme. | Ücretli aboneliği beklemem. En fazla 15 PixelLab üretimi ancak ayrı onaylı bir deneme sınırı olabilir. Tam set teslim vaadi çıkarılamaz. |
| 5 · Renk | **Diyalog ve madalyonla sınırla.** `ROSE_BRONZE` ve `SPECTRAL_SLATE` yerel vurgu olsun. Genel `Palette.GOLD` ve `GOLD_DIM` kalsın. | Altını topluca değiştirmek karanlıkta hedef vurgusunu zayıflatıyor. Başlık ve etkileşim farklı işlevler taşıyor. |
| 6 · Anlatı | **`flower` kalsın. Noroi'ye ayrı `kneel` çizilsin.** `grieve`, `human_idle` ve `disappear` korunsun. | Çiçek bırakma bir eylem, yas süren bir durum. `land/01` darbe emiyor. Finalde ağırlığın tek dize geçmesi ve orada kalması gerekiyor. |

[14 Aralık kararı](../../specs/refs/prompts/BRIEF.md#L19) insan formunda da 216 cm, kırmızı göz ve siyah-bordo elbiseyi sabitliyor. Panodaki yaklaşık 178 cm etiketi geçersiz. Guardian halesini kaldırmak benim önerim. Üretim sırası yalnız Shilda'yı kapsıyor. Noroi için verilen oy sonraki karara girdi.

## 1× ve 20:9 altında yüz, asa ve diyalog

[Ölçek karşılaştırmasını](evidence/scale_and_palette_compare.png) ve iki panoyu doğrudan inceledim. [Noroi](evidence/live_awakening_noroi_dlg.png) ve [Shilda](evidence/live_awakening_shilda_dlg.png) kayıtlarında her 3×3 bloğun merkezini okuyarak 1920×1080'den 640×360'a indim. İkisinde de Noroi'nin kızıl gözü `(156,226)` konumunda **tek** `#C8324A` piksel. Yanındaki `#FFF4F5` parıltı daha baskın. Yüz yönü seçiliyor, göz rengi zor seçiliyor.

**01 ile 04 arasındaki gerçek fark.** [Mevcut başın](../../../assets/characters/noroi_motion/idle/00.png) yaklaşık 23 px genişliği 18 px omzu aşıyor. 04 G8, Noroi için 20–22 px yükseklik istiyor. Bu 3,36–3,70 baş eder ve çocuksu oranı pekiştirir. Omuzları 19–20 px'e açıp saçı 17 px'e daraltırım. Shilda'da 01'in 5,93 başı yüzü zambakla yarıştırıyor. 04'ün [A](../../specs/refs/staging/shilda_astra/shilda_observe_a.png) ve [B](../../specs/refs/staging/shilda_astra/shilda_observe_b.png) için verdiği 8–9 px, baş yüksekliğini eksik gösteriyor. Saç tepesinden çene çizgisine A yaklaşık 13, B 15 px. Ölçüye asa, hale ve çiçek girmez.

**Örnekleme deneyi.** `idle/00` içinde `x=40..62, y=18..36` alanını merkezden en yakın komşuyla örnekledim. Her eksende kaynak indis `floor((i+0.5) × kaynak / hedef)`. İris ve parıltı sırasıyla `(54,31)` ve `(55,31)`.

| Hedef genişlik × yükseklik | Kalan ayrıntı |
|---|---|
| 17×14 | 31. satır atlanıyor, ikisi de kayıp |
| 16×16 ve 19×17 | Yalnız parıltı |
| 17×16, 18×16, 17×17 ve 18×17 | İkisi de mevcut |

Bu deney yeni bir 14 px çizimin başarısız olacağını kanıtlamaz. **17×16'da bile gözü elle kur.** Açık yüzde yan yana iki kızıl piksel, koyu üst kapak, çene ile atkı arasında 1 px ayrım dene. `flip_h` anatomiyi ters çeviriyor. Sağa açık profilde sağ iris kızıl, solda yalnız sol iris görünüyorsa nötr olmalı. Önden aynasız bakışta karakterin sağı izleyicinin soludur. Panodaki ön büst ile portredeki sağ ekran vurgusunu kopyalamadan önce yönü düzelt. G9'da yüzün sağ yarısındaki herhangi bir kırmızı, perçem veya çiçekle de geçer. Yöne ve gözün açık olmasına göre iris maskesi kullan.

[`canvas_items` ve `expand`](../../../project.godot#L38) ile tam ekran 20:9'da mantıksal alan **800×360** olur. 1600×720'de başlar 32/36, 2400×1080'de 48/54 ekran pikseli yüksekliğinde. 6,5 inç 20:9 panelde tek mantıksal piksel yaklaşık 0,19 mm. 14, 16 ve 18 px başlar yaklaşık 2,64, 3,01 ve 3,39 mm. Küçültme stresi için 800×360 → 640×288 alan ortalamasında 5×5 hizalamayı hesapladım. En kötü hizalamada en kırmızı örneğin irisle kaplanan alanı 1×1 için %16, 2×1 için %32. Bu son ölçüm küçük önizleme simülasyonu. Fiziksel telefon testi ve yeni çizimlerle kör karşılaştırma yapılmadı.

**A adayı mevcut konumda kesilir.** İki kayıtta da panelin orta bölümünde son kapalı satır `y=194`, zemin `288`. A'nın 96 px yüksekliği `192`'de başlar, üstte 3 satır gizlenir. G8'in önerdiği hücre `y=22..31`, ekranda `288−123+y=187..196` eder. Kayıp 8 satıra çıkabilir. A için panel altını en az 5 px yukarı al veya asa tepesini hücrede `32..33` aralığına getir. Gerçek güvenli alan, `talk` hareketi ve uzun Türkçe satırlarla **en az iki boş piksel** bırak. Bedeni küçültme.

**Etiket iki gövdeyi de kesiyor.** “Kırık Anı Parçası” Noroi kaydında soluk, Shilda'da parlak. [`interact_glow.gd`](../../../scripts/world/interact_glow.gd#L314) hedefi 0,1 sn arayla sorguluyor, `_boost` yaklaşık 0,2 sn'de sönüyor. Tek kare kalıcı bir renk hatasını kanıtlamaz. Diyalog açılır açılmaz dünya etiketini gizle. İlk kareyi ve 0,35 sn sonrasını karşılaştır.

## 02 · Renk ve portre

Opak sRGB renklerini doğrusallaştırıp `(L_açık + 0,05) / (L_koyu + 0,05)` ile tekrar hesapladım. Kamera, saydamlık ve yazı kenarı bu tabloya dahil değil.

| Ön renk | Oda `#19131D` | Mevcut `#221B27` | Önerilen `#1C1624` |
|---|---:|---:|---:|
| `GOLD #FFD180` | 12,74 | 11,71 | 12,34 |
| `ROSE_BRONZE #D4B4A6` | 9,44 | 8,67 | 9,14 |
| `SPECTRAL_SLATE #9EB0C9` | 8,25 | 7,58 | 7,99 |
| `ROSE_BRONZE_DIM #9E7F78` | 5,00 | 4,59 | 4,84 |
| `#EAE2E4` | 14,32 | 13,15 | 13,87 |

02'nin son sütundaki 4,98 ve 14,08 değerleri tutmuyor. `GOLD_DIM #C79E4C` ile aynı 0,75 alfada oda üstünde yaklaşık 4,62 → 3,35 düşüşü var. [`TargetChip`](../../../scripts/ui/hud_controller.gd#L1686) etkileşim hedefini bildiriyor, kendisi `MOUSE_FILTER_IGNORE`. [`RoomHeader`](../../../scripts/ui/hud_controller.gd#L1840) başlık, metni `IVORY`, girişte `GOLD * 1.75` parlıyor. İki kayıtta da bu öğeler görünmüyor. Altın bağımlılığını kanıtlamak için hedef açıkken ve başlık parlaması bittikten sonra ayrı kayıt gerekir. Genel takma ad değişikliğini reddediyorum.

- 1.153 farklı renk / 1.415 piksel oranı gürültü yüzdesini ölçmez. 02'nin Noroi tablosunda 21 renk var, 18 sınırı aşılıyor. `#15101A` kontur odada 1,03:1. Koyu pelerinin omuz ve dış katına kısa `#584C61` kenarlar koy. `#D94A5E` iris ile `#C7A9AD` ten 1,91:1. `#C8324A` ile `#E0C9CC` 3,34:1 veriyor.
- Noroi `#191522` zemin, `#C8D4E3` ad ve `#EAE2E4` metinle 11,93 ve 14,08 alıyor. Shilda `#20151E` üstünde `#E8B4BE` ve aynı metinle 9,86 ve 13,89 alıyor. Bu iki eşleşmeyi tut. Tek çerçeve, farklı köşe motifi ve konuşmacı adı yeterli.
- [Madalyon](../../../scripts/ui/portrait_medallion.gd#L24) 68−2×4 = 60 px. A'nın `nearest` ölçeği 1×'te 0,9375, telefonda 1,875 veya 2,8125. A ancak iç alan 64 px'e alınırsa adil yarışır. B'de mipmap'i koru, sarı iç halkayı kaldır, vinyeti azalt. Shilda'nın sıcak portresini soğuk gümüş saça yaklaştır. Yedi portrede ışığı ve göz hizasını eşleştir, X'i yeniden çiz.
- [`_skin_for`](../../../scripts/ui/hud_controller.gd#L206) ifadeyi atlıyor. `X?` varsayılan kutuya, `???` Shilda uyarı kutusuna gidiyor. `_update_portrait` ile çerçeve aynı [`key_for(speaker, sad, stern)`](../../../scripts/ui/dialogue_portraits.gd#L25) sonucunu kullansın. Görünen ad aynı olsa bile `x_unknown` ile `shilda_unknown` ayrılmalı. Gizli kimliği motifle ele verme.

## 03 · Hareket ve testlerde kırılma noktaları

**N6 · Noroi ve kombo**

[Noroi](../../../scripts/player/player_controller.gd#L654) girişte taramayı açıyor. İlk iki vuruşta kombo 143 ms'de yenilenebilir, görünür f3 ancak 187,5 ms'de gelir. 260 ms eylemi klibin 375 ms süresine uzatmak oyuncuyu 115 ms daha kilitler. Yeni N6'da f2 aralığı 110–150 ms, toplam 300 ms. Son vuruşta `speed_scale=0.8` ayrıca hesaba katılmalı. Fizik adımı etkin aralığı geçtiğinde hedef başına bir kez işle. Yalnız `frame_changed` ve gecikmeli `monitoring` dar pencereyi kaçırabilir. Kombo girdisini sakla, gerçekten başlayan vuruşa bir kez lanet yaz. Sersemlemede erken dönüş taramayı zaten durduruyor. Risk kesinti sonrasında eski saldırının sürmesi.

[`m1_stress_audit.gd`](../../../scripts/dev/m1_stress_audit.gd#L211) 80 ms'de isabet, 120 ms'de duvar tepkisi, 160 ms'de kombo ilerlemesi bekliyor. İki önerilen zamanlama da ilk beklentiyi kırar. Negatif örnekler de 80 ms'de erken geçer. Temas öncesi sıfır, temas sonrası tam bir isabet, arkada ve yüksekte tüm süre boyunca sıfır ölç. [`e2e_runner.gd`](../../../scripts/dev/e2e_runner.gd#L198) `AttackArea` için `y=-20±4` denetliyor. Geçmesi zamanlama kanıtı sağlamaz.

**S3 ve S7 · Shilda ve menzil**

[`CLAW_RANGE`](../../../scripts/keeper/keeper_controller.gd#L1025) **64 px kalsın**. 42'ye indirmek yaklaşma eşiğini 89,6 → 58,8 ve hareket seçimini 83,2 → 54,6 yapıyor. 60 px'te `charge` seçilir, 50 px'te `attack` oynar ama ıskalar. [`keeper_anim_audit.gd`](../../../scripts/dev/keeper_anim_audit.gd#L134) hedefi `dx=50, dy=−80` tutuyor. Düşey koşul zaten sağlanmıyor. `dy=0` ile 42/50/60/64/65 px, arka yön ve `abs(dy)=48` sınırını ayrıca dene.

0,45 sn hazırlıkla görünür teması eşleştir. Şimdiki klibi hazırlık başında oynatmak f4'ü 0,25 sn'ye çeker. Yönü sabitle, hasarda yönü de denetle, 0,7 sn toparlanmayı koru. 104 px hücrede `52+56=108` dışarı taşar. Erişimi ayrı görsel efektle göster. `dash` adını koru. 460/320 ≈ 1,44 sn sürebilen harekette 0,50 sn'lik klibin orta pozunu sürdür, duvar temasında sonlandır.

**N2, N5 ve N10 · Koşu, iniş ve Ruh Kesimi**

167 px/sn dört raporda da önerilmiyor. 03'ün `175/(8,7×14)≈1,44` hesabı görsel oynatma hızı. `SPEED=175` kalsın. 167'de 0,8 sn sabit koşu 6,4 px kısalır. [`phase3_rooms_audit.gd`](../../../scripts/dev/phase3_rooms_audit.gd#L317) sabit 175'e böldüğünden bunu kaçırır. `traversal_bot_audit.gd` ve `puzzle_traversal_audit.gd` ile iki yönde doğrula. N5'te gerçek alan `air_phase`. İnişte ivmeyi yarıya indirme.

N10 ağırlıkları `5,5/12=0,458` sn, f2 çıkışı 0,208 sn. `SOUL_CAST_POSE_SEC=0.33` ve havada `jump/fall` önceliğiyle `soul_cast` kesilebilir. Yerde ve havada birer gerçek kullanımda tek dalga çıkışını ölçen test ekle. [`soul_e2e_audit.gd`](../../../scripts/dev/soul_e2e_audit.gd#L334) 18 ve 14 karelik yakın dövüş kontrolleri içeriyor, menzilli hasarı doğrudan `receive_soul_slash(null)` ile çağırıyor.

**Anlatı için kabul koşulları**

- [`mourn_corpse`](../../../scripts/keeper/keeper_controller.gd#L572) çiçeği başlangıçta kayda geçiriyor. İlk görünürlük geçişi 0,7 sn, sonraki yas 1 sn. Elde görünen çiçeği yere devret, ikinci nesne yaratma. `mourn_flower` ile bulmaca `has_flower` ayrımını koru. 1,10 sn'de `grieve` sürmeli. Gerçek tekrar sahnesini de izle, headless beklemeleri kısalıyor. N9'da görsel geçişi birleştirirken beden kaydını geciktirme.
- `warn` 0,2 sn'de ilerlemeli, 0,85 sn'de uygun poza dönmeli. `human_idle` konuşma, uyarı ve ayrılma isteğinde korunmalı. [Finalde](../../../scripts/story/final_sequence.gd#L239) 0,94 ölçeği ve kalıcı aşırı aydınlatmayı kaldır. [`final_sequence_audit.gd`](../../../scripts/dev/final_sequence_audit.gd#L128) yalnız `human` bayrağına bakıyor. Bu bayrak `_keeper` eksikken bile kuruluyor. Görünür `human_idle` karesini de doğrula.
- Noroi'nin 0,78 dikey sıkıştırmasını `kneel` ile değiştir. [`NOROI_ANIMS`](../../../scripts/dev/thematic_canon_audit.gd#L255) sayısını 14 → 15 ve `data/meta/animations.json` kaydını birlikte güncelle. Shilda'nın on klibini koru.
- S9 için elle çizilmiş 5 kare, 8 fps. `disappear` başında etkileşim ve çarpışma kapanır, 0,75 sn'de karakter görünmez, oda değişimi eski kaybolmayı iptal eder. Önerilen shader `t < progress` piksellerini atınca `progress−0.05 < t < progress` kenarı kalmaz. `progress+0.15` çözülmeyi erkene alır. Kenarı kalan tarafta hesapla, malzemeyi karaktere özel tut ve iptalde sıfırla. Hale parçalama adımını çıkar.

## 04 · Laboratuvarın ve otomasyonun sınırı

**`character_lab.tscn` için ilk sürüm küçük olsun.** Merkezli kamerada `(320,232)` dünya zeminini ekranda `288−232+180=236` yapar. Böyle bir sahne diyalog örtüşmesini yanlış ölçer. 1× için merkez `y=180` olsun. Oyunun gerçek HUD'ı, güvenli alanı ve kontrolcüleriyle bir oda çalıştır. Ayrı `Node2D` kopyalarını yalnız çizim karşılaştırmasında kullan. [`character_slop_capture.gd`](../../../scripts/dev/character_slop_capture.gd#L101) doğrudan klip oynatıyor. İnsan formunu `set_human_form(true)` ve sonraki fizik karelerinde doğrula. G7'nin `max_y` değeri asa ucunu ayak sanabilir. [Mevcut test](../../../scripts/dev/ui_header_portrait_audit.gd#L144) tek başlangıç karesine bakıyor. Yere basan ayak veya etek maskesini her temas karesinde izle.

**Kukla etkisi eklemde başlıyor.** Sabit ayakta saç ucu, kurdele ve etek ucunun 1 px gecikmesi otomasyona uygun. Önkol ve asayı birlikte kaydırmak sapı zeminde yüzdürür. Gövdeyi tek parça oynatmak çan kolun iç kıvrımını dondurur. Yürüme, itme, taşıma, hamle, `flower → grieve` ve `kneel` için ağırlık aktarımı, örtülen el, diz ve kumaş katları yeniden çizilmeli. `human_idle` ayrı ana poz ister. PixelLab yardımcı poz üretebilir. Göz, parmak–sap teması, saç–etek boşluğu ve ara kare temizliği elle bitmeli.

04'teki 11–15 **kredi** Shilda tahmini. Noroi için ayrıca 14–17 yazılmış. İş sayısı, kredi ve yeniden deneme birbirine eşit sayılamaz. [Mevcut üretim kararı](../../specs/refs/prompts/BRIEF.md#L15) `nano3` yatay şerit, PixelLab yedek. Hibrit pilot bu kararı değiştirecekse önce tek Shilda pozunda onay alınmalı.

**İnceleme sınırı.** Görseller, piksel örnekleri, kontrast hesapları ve kaynak kod incelendi. Godot testleri çalıştırılmadı. Üretim dosyaları değiştirilmedi, kredi harcanmadı.
