# v1.23 · V2 arayüz

## M1 · Dokunmatik atılma

Temel atılma ODA 01’de çalışıyordu, ancak düğmenin görünürlüğü ODA 24’te açılan Gölge Atılışı’na bağlıydı. Mevcut düğme yuvasında **Atıl** oyun başında görünür. Yetenek açılınca aynı simge mor vurguyla ve **Gölge Atılışı** etiketiyle görünür. Dokunmatik yardım metni düğmeyi ve sağ yarıda kaydırmayı tarif ediyor. Audit, ODA 01’de düğmeden gerçek atılmayı, sürükleyerek bırakılan düğmenin yalnızca bir kez tetiklemesini, kaydırmayı ve klavye yolunu doğruladı. [HUD](../../../../scripts/ui/hud_controller.gd#L714) · [Yardım](../../../../scripts/ui/session_menu.gd#L19)

## U2 · Konuşma balonu

Bir sayfanın tüm metni ve konuşmacı adı yazı akmadan ölçülüyor. Alt genişlik 184 birim, portreyle 272 birim. Üst sınır 512 birim ve güvenli alanın iki kenarında en az 12 birim boşluk var. Yüksekliği satır sayısı, başlık ve portre belirliyor. Oyuncu balonla kesişirse panel, güvenli alan içinde sığdığı boş bir konuma taşınıyor. Yüksekteki Noroi için bu yer değiştirme ayrıca test edildi. [HUD yerleşimi](../../../../scripts/ui/hud_controller.gd#L391) · [Sayfalama](../../../../scripts/autoload/dialogue_manager.gd#L161) · [HUD sahnesi](../../../../scenes/ui/hud.tscn#L303)

| Gerçek replik | Önce, iki oran | Sonra 16:9 | Sonra 20:9 |
|---|---:|---:|---:|
| “Neden?” · 6 karakter, Noroi | [540×165](v2_shots/before_16x9_short.png) | [272×108](v2_shots/after_16x9_short.png) | [272×108](v2_shots/after_20x9_short.png) |
| “Askıdaki paltonun…” · 87 karakter, Noroi | [540×165](v2_shots/before_16x9_long.png) | [498×142](v2_shots/after_16x9_long.png) | [498×142](v2_shots/after_20x9_long.png) |
| “Mart 1923’te…” · 110 karakter, S.’nin Günlüğü | — | [487×142](v2_shots/after_16x9_long_note.png) | [487×142](v2_shots/after_20x9_long_note.png) |

Ölçüler 640×360 ve 800×360 mantıksal görünüm alanlarından. 110 karakterlik örnek, oda verileri, satır içi oda betikleri ve doğrudan diyalog çağrıları taramasında bulunan en uzun replikti. Üç örnekte de yazı akarken panel sabit kaldı. Birden çok sayfaya yayılan hikâye metninde sabit genişlik kullandım. Böylece okuma sütunu sayfa değişiminde yerinden oynamıyor. [Kısa replik](../../../../scripts/story/page_order_puzzle.gd#L140) · [Uzun Noroi repliği](../../../../data/dialogue/experiment_intake.json#L12) · [Günlük repliği](../../../../scenes/rooms/decay_vines.tscn#L38)

## U3 · Shilda’nın ölüm sözü

Tekrarlanan “Yine unuttun.” fısıltısı sabit bir saniye bekliyordu ve dokunma onu geçemiyordu. Okuma süresi artık **0,5 saniye + karakter sayısı / 13**. İlk ölümde süre, sayfanın yazısı tamamlanınca başlıyor. Tekrarlanan fısıltı iki ekran oranında yaklaşık 0,92 saniyeden 1,51 saniyeye çıktı ve dokunuşla 100 ms içinde kapandı. [Ölüm yöneticisi](../../../../scripts/autoload/death_manager.gd#L344) · [Shilda’nın fısıltısı](../../../../scripts/keeper/keeper_controller.gd#L662) · [Çekim](v2_shots/after_16x9_mourning.png)

## U4 · Üç Tanık’ın kırmızı yankı mührü

ODA 11 çekimlerinde tarif edilen nesnenin Noroi’nin yanındaki `SealEcho` olduğu görüldü. 64×64 kaynak doku 0,4 ölçekten 1:1’e alındı ve en yakın komşu örnekleme kullanıldı. Mührün görünür kısmı 18,4×23,2’den 46×58’e çıktı. Yerleştirildiği yüzeyle teması korumak için 14 birim yukarı alındı. Etiketiyle ölçülen dokunma sınırı 69×124 mantıksal birimdi. Sprite tek başına 1× kamerada 64×64, 0,75× yakınlaştırmada 48×48 birim sağlıyor. HUD ayrıca her kenara 360 birimlik görünümde yaklaşık 16 birim dokunma payı uyguluyor. Büyütülen kenara dokunma gerçek yankıyı açtı. Android’de fiziksel dp ölçümü yapılmadı. [Mühür](../../../../scripts/world/echo_interactable.gd#L14) · [Önce](v2_shots/before_16x9_seal.png) · [Sonra](v2_shots/after_16x9_seal.png)

## Doğrulama

- `v123_ui_audit.gd` iki ekran oranında önce 8, sonra 0 başarısız kontrol bildirdi. Son sürüm klavye, kaydırma, portre, yüksekteki oyuncu ve doğrudan dokunma kontrollerini de içeriyor. [Audit](../../../../scripts/dev/v123_ui_audit.gd)
- `mobile_layout` 4.070 kontrolde 0 hata. `controls`, `death_loop`, `room_header_fit`, `ui_header_portrait` ve ek `tap_interact` geçti. Ölüm audit’i altı ardışık yeniden doğuşu doğruladı.
- `dialogue_lint` 385 `three_dots` hatası bildirdi. Hepsi `mirror_dwellers.gd` içindeki piksel çizimi satırlarından. Ek `touch_controls_layout` 2.580 kontrolde 60 hata bildirdi. Bu kontroller eski “only Jump+Sword visible” düğme kümesini bekliyor.
- Çekimler zorlanmış dokunmatik modda 1280×720 ve 1600×720. Açık diyalog ve ölüm sırasında oyun normal giriş kısıtlarını uyguluyor. [16:9 önce](v2_shots/before_16x9_dash.png) · [16:9 sonra](v2_shots/after_16x9_dash.png) · [20:9 önce](v2_shots/before_20x9_dash.png) · [20:9 sonra](v2_shots/after_20x9_dash.png) · [Gölge Atılışı](v2_shots/after_20x9_shadow_dash.png)

## İkinci tur

### U4 · Mühürler ve Üç Tanık

ODA 11’de saat, çiçek ve mühür aynı görsel ağırlığa geldi. Saydam kenarlar çıkarılınca mevcut çizimler 44–46 piksel genişliğinde. Bu genişlik hedef aralığa sığdığı için üçünü de 1:1 ölçekte, en yakın komşu örneklemeyle kullandım ve yeni çizim gerekmedi. Saatin ve çiçeğin alt kenarları önceki yüksekliklerinde. Sağdaki ayrı `WitnessSeal` de ortak kod mührü betiği üzerinden büyüdü. [ODA 11 sahnesi](../../../../scenes/rooms/library_witness.tscn#L132) · [Ortak mühür](../../../../scripts/world/code_seal_base.gd#L22)

Tablo 1× oyun kamerasında saydam kenarlar dışarıda bırakılarak ölçülen genişlik × yükseklik değerlerini gösteriyor. İki ekran oranının mantıksal piksel ölçüleri aynı. 1280×720 ve 1600×720 PNG çıktılarında her ölçü iki katı.

| Oda ve nesne | Önce · 16:9 / 20:9 | Sonra · 16:9 / 20:9 |
|---|---:|---:|
| 11 · Saat (`ClockEcho`) | 27×34,8 | 45×58 |
| 11 · Çiçek (`FlowerEcho`) | 26,4×34,8 | 44×58 |
| 11 · Yankı mührü (`SealEcho`) | 46×58 | 46×58 |
| 11 · Sağdaki alıcı (`WitnessSeal`) | 18,4×23,2 | 46×58 |
| 05 · Sarmaşık kolu (`VineLever`) | 20,7×26,1 | 46×58 |
| 07 · Ortak Mühür notu (`GlassNote`) | 23×29 | 46×58 |
| 18 · Yetki mührü (`AuthoritySeal`) | 46×58 | 46×58 |
| 14 · `ProtocolSeal`, `ProtocolSeal2` | her biri 23×29 | her biri 46×58 |
| 21 · `GallerySeal` | 23×29 | 46×58 |
| 27 · `Bond1`, `Bond2`, `Bond3` | her biri 23×29 | her biri 46×58 |
| 14 · `Shard1` | 32,2×40,6 | 46×58 |
| 24 · `Shard2` | 32,2×40,6 | 46×58 |
| 20 · Hafıza Gölgesi kalkan halesi | 30×42 | 30×42 |

Altı Ruh Mührü’nün amblemi Ruh Kesimi hedefini gösteriyor. Efekt çalışması bunları daha sonra bir animasyon şeridine taşıdı. Şeridin ilk karesi aynı 46×58 görünür alana ve 1:1 ölçeğe sahip. Dokunarak kullanılan dokuz nesnenin sprite tabanlı hedefi 1× kamerada en az 64×64 mantıksal piksel. Android’de fiziksel dp ölçülmedi. [Ruh mührü](../../../../scripts/world/soul_seal.gd#L52) · [Mühür parçası](../../../../scripts/world/ability_pickup.gd#L25)

ODA 20’de ölçülen 30×42 kalkan görseli `halo.png`. Kalkanın yönünü ve durumunu gösteren bu savaş efekti etkileşim hedefi olmadığı için mevcut boyutunda kaldı. `seal.png` yalnızca hale dokusu yüklenemezse kullanılan yedek ve o yolun 23×40,6 ölçüsü doku sınırından hesaplandı. Menü fonundaki üç dekoratif amblem de 24×24 çizim alanında yaklaşık 17,3×21,8 boyutunda kaldı. Ortak ölçeği devralan eski `memory_seal.gd` sınıfının aktif oda örneği bulunmadığı için bağımsız ekran ölçümü yok. [Kalkan betiği](../../../../scripts/world/memory_shade_shielded.gd#L56) · [Kalkan 16:9](v2_shots/r2_after_16x9_mirrors_reverse.png) · [Kalkan 20:9](v2_shots/r2_after_20x9_mirrors_reverse.png) · [Menü dekoru](../../../../scripts/ui/title_screen.gd#L543)

| Gerçek oda çekimi | 16:9 önce → sonra | 20:9 önce → sonra |
|---|---|---|
| Üç Tanık ve sağdaki mühür | [Önce](v2_shots/r2_before_16x9_library_witness.png) · [Sonra](v2_shots/r2_after_16x9_library_witness.png) | [Önce](v2_shots/r2_before_20x9_library_witness.png) · [Sonra](v2_shots/r2_after_20x9_library_witness.png) |
| Sağdaki mühre yaklaşınca | [Sonra](v2_shots/r2_after_16x9_witness_receiver.png) | [Sonra](v2_shots/r2_after_20x9_witness_receiver.png) |
| Ortak Mühür notu | [Önce](v2_shots/r2_before_16x9_decay_greenhouse.png) · [Sonra](v2_shots/r2_after_16x9_decay_greenhouse.png) | [Önce](v2_shots/r2_before_20x9_decay_greenhouse.png) · [Sonra](v2_shots/r2_after_20x9_decay_greenhouse.png) |
| Yasak Kanat, iki Ruh Mührü ve bir parça | [Önce](v2_shots/r2_before_16x9_library_forbidden_wing.png) · [Sonra](v2_shots/r2_after_16x9_library_forbidden_wing.png) | [Önce](v2_shots/r2_before_20x9_library_forbidden_wing.png) · [Sonra](v2_shots/r2_after_20x9_library_forbidden_wing.png) |

Pembe görüntü `SealEcho` dokunulduğunda çalışan renk animasyonunda oluşuyordu. İlk turdaki ölüm çekimi, yankı testinin hemen ardından bu vurguyu yakalamış. İkinci turda aynı vurgu tepeye yakınken mavi çarpanı 1,68–1,69 ölçüldü. Yeni ayar kırmızıyı kısa süre yükseltip yeşil ve maviyi hafifçe bastırıyor. [Animasyon](../../../../scripts/world/echo_interactable.gd#L42) · [Pembe çekim](v2_shots/after_16x9_mourning.png) · [Kırmızı vurgu 16:9](v2_shots/r2_after_16x9_mourning_pulse.png) · [Kırmızı vurgu 20:9](v2_shots/r2_after_20x9_mourning_pulse.png)

### U3 · Tam opak fısıltı

Yas fısıltısı Shilda’nın soluk belirme animasyonunun dışında çiziliyor. 20 px fildişi yazı, koyu kontur ve opak zemin HUD’un üstündeki güvenli alana yerleşiyor. Okuma sayacı ilk çizim fırsatından sonra başlıyor ve dokunuş fısıltıyı geçiyor. [Etiket](../../../../scripts/keeper/keeper_controller.gd#L680) · [Sayaç](../../../../scripts/autoload/death_manager.gd#L354)

| Tam opak kare, yazı boyutu ve kontrast | 16:9 | 20:9 |
|---|---|---|
| Önce | [14 px · 12,02:1](v2_shots/r2_before_16x9_mourning_clear.png) | [14 px · 12,63:1](v2_shots/r2_before_20x9_mourning_clear.png) |
| Sonra | [20 px · 12,44:1](v2_shots/r2_after_16x9_mourning_clear.png) | [20 px · 12,44:1](v2_shots/r2_after_20x9_mourning_clear.png) |

Yeni oran PNG’deki `#e1d3d1` yazı ve `#19141f` zemin örneklerinden hesaplandı. Eski etiket de tam opakken 4,5:1 eşiğini karşılıyordu. Okunurluk kazanımı yazının büyümesinden, HUD’un üstünde kalmasından ve Shilda belirirken bile ilk kareden tam opak çizilmesinden geliyor. İlk çekim “Yine unuttun.” repliğini, son çekimler anlatı güncellemesindeki “Yine düştün.” repliğini gösteriyor. [Yeni stil ve ilk replik](v2_shots/r2_after_16x9_mourning_unuttun.png)

### Diyalog denetimi

`dialogue_lint` yalnızca `mirror_dwellers.gd` içindeki `ROWS` piksel tablosunun 34 hücreli çizim dizelerini atlıyor. Regresyon örneği `..........kmmdk..kmmdk............` satırını atlıyor ve aynı kaynakta `Bu iz...` repliği için tek bir `three_dots` bildiriyor. [Lint kapsamı](../../../../scripts/dev/dialogue_lint_audit.gd#L357) · [Regresyon örneği](../../../../scripts/dev/dialogue_lint_audit.gd#L417)

### İkinci tur testleri

- `v123_ui_audit.gd r2_after` · 16:9 ve 20:9’da **62/62** kontrol geçti. Mühürler ve kalkan oyun içi kamerada ölçüldü. Fısıltının HUD üstündeki katmanı, ekran sınırı, renk kontrastı ve dokunuşla kapanması doğrulandı. [Audit](../../../../scripts/dev/v123_ui_audit.gd#L181)
- `dialogue_lint_audit.gd` · Tam taramada **0 hata**. `pixel_grid_self_test` örneğindeki tek `three_dots` kasıtlı ve test geçti.
- `death_loop_audit.gd` · **112/112** kontrol geçti. Altı yeniden doğuşta fazlar ve kontrolün geri dönmesi doğrulandı.
- `v123_ui_audit.gd` · Başsız genel arayüz denetiminde **49/49** kontrol geçti. Temel atılma, Gölge Atılışı, diyalog yerleşimi ve yankı mührünün kenarından dokunma doğrulandı.
- `v123_ui_audit.gd timing` · Çizim açıkken **0 hata**. Güncel fısıltı yaklaşık **1,44 sn** sonra kendiliğinden kapandı. Gerçek dokunma olayı da fısıltıyı kapattı. İlk ölümün ilk iki sayfa geçişi yaklaşık 0,63 ve 4,42 sn sürdü.
