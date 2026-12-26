# Noroi • Kare incelemesi ve Wave 1A/1B canlı doğrulama

24 Aralık 2026 · v1.24.0 · yerel çalışma kopyası, HEAD `1225b5e` · Godot 4.7.2.stable.official.ed1daf0bf

**Görsel kararım REMAINING.** En rahatsız edici hareket, koşarken ikinci botun etek içinde yok olması ve bir kare sonra çok ileride tekrar belirmesi. Yük varken adım daha da açılıyor. Saldırıda bıçak kısalıp aynı doğrultuda duruyor. Taşınan beden ise iki destek elini tamamen örtüyor. Yön senkronu düzeldi. Bu üç çizim sorunu hâlâ hareketin ağırlığını siliyor.

## 1. Canlı sonuçlar

| Madde | Karar | Gözlem |
|---|---|---|
| P1.2 • Bedenin yönü, konumu, atılma | **PASS** | 1× ve 2× ayrı ayrı 240 taşıma örneği. İki yönde dönüş ve iki yönde atılma dahil 480 örnekte 0 yanlış yön, 0 yanlış ofset, 0 yanlış ton. Normal `(±10, −24)`, atılmada `(±14, −14)`. Her yönde, her ölçekte 10 etkin atılma karesi. Yüz f0–2 açık. [Sağa](/tmp/trr_astra63_reverify/main1x/dash1_dash0.png) · [Sola](/tmp/trr_astra63_reverify/main2x/dash-1_dash2.png) |
| P1.1 • Balkon | **PASS** | [“Boşluk geniş. Ortaya düşersem bedenim köprü olur.”](/tmp/trr_astra63_reverify/join/thorn_complete.png) İkinci diken etkileşimi, ölüm ve yeniden doğuştan sonra köprü görünür, sabit ve çarpışması etkin. Üstünde x=690, y=272,99, yerde. [“Beden köprüsü yerinde. Üzerinden karşıya geç.”](/tmp/trr_astra63_reverify/balcony/bridge.png) Bu karar istenen iki metni ve köprü durumunu kapsıyor. Atlayarak geçişin kapatıldığı anlamına gelmiyor. |
| P2.1 • Fren ve duruş | **PASS** | Her ölçekte 80 yön değiştirme karesinde hıza ters yüz 0, 28 duruş karesinde hareketli `idle_0` 0. Sağdan sola hız +175 → +133,38 → +91,75 → +50,13 → +8,50 → −10,67. Yüz son adımda döndü. Tersi simetrik. Dururken 85 → 62,5 → 40 px/sn hâlâ `walk`, 0'da `idle_0`. [1× video](/tmp/trr_astra63_reverify/main1x/motion.mp4) · [2× video](/tmp/trr_astra63_reverify/main2x/motion.mp4) |
| P2.2 • Kefaret Taşı | **REMAINING** | Boyutlar, önünden geçiş ve [“Bir ağırlık daha gerekiyor.”](/tmp/trr_astra63_reverify/main1x/weight_notice.png) doğru. [Üstteki botlar](/tmp/trr_astra63_reverify/main1x/top.png) çizime yaklaşık 11 px gömülüyor. [Avuç](/tmp/trr_astra63_reverify/main1x/push_push0.png) yan kenarı aşıp üst yüzün ortasına geliyor. |
| P2.3 • Kırık Geçit | **PASS** | Gerçek halka etkileşimlerinde 3 ve 1'den sonra eski hedef, 4'ten sonra [“Halkalar açıldı. Yüksek basamağa ulaşmak için bir yol bul.”](/tmp/trr_astra63_reverify/balcony/rings.png) x=1050'de [basamak dibinde](/tmp/trr_astra63_reverify/balcony/step.png) güncel kaldı. |
| P2.4 • Dokunmatik HUD | **REMAINING** | [Gölge Atıl](/tmp/trr_astra63_reverify/hud/caption.png) eksiksiz. Üç odadaki altı kapı etiketinde düğmelerle kesişim 0. [Yankı Sunağı](/tmp/trr_astra63_reverify/altar/256.png) yazısının sağdaki 31×26 px alanı Atıl bölgesinde kalıyor. |
| P2.5 • Eski Fotoğraf | **REMAINING** | [COMBAT](/tmp/trr_astra63_reverify/hud/combat.png) ve yerleşmiş [INTERVENE](/tmp/trr_astra63_reverify/hud/intervene.png) sırasında ikisi de gizli. INTERVENE girişinde dünya etiketi ilk çizimde kapandı, alt düğme bir tekrarda 7 çizim daha kaldı. [İlk kare](/tmp/trr_astra63_reverify/chip/render0.png) · [son görünür](/tmp/trr_astra63_reverify/chip/render6.png) · [gizli](/tmp/trr_astra63_reverify/chip/render7.png) |
| P2.6 • Uyanış ve günlük | **PASS** | [Kristal](/tmp/trr_astra63_reverify/hud/start.png) x=340, ölçek 0,65, alfa 0,48. x=236'daki saat ve etiketi öne çıkıyor. Saati okuyup günlüğü açınca seçili dizin 2, en yeni not 2, [“Durmuş cep saati” ve metni](/tmp/trr_astra63_reverify/hud/journal.png) göründü. |

### Açıkların tam tarifi

- **Taş.** [Sahnedeki](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/decay_weight.tscn:221) değerleri çalışan düğümlerden doğruladım. Zemin y=288. 22×44 tek yönlü kutunun merkezi −22, üstü 244. Noroi y=243,997, `is_on_floor=true`. 96×96 doku 0,5 ölçekte, merkez −31. Görsel çerçeve y=233…281, altta yaklaşık 7 px boşluk var. Fizik doğru yerde duruyor, çizim yukarıda kalıyor. Hareketli itişte 71 örnekte merkez farkı 23,21 px. 48 px taşın yakın yüzü oyuncu merkezinin neredeyse üstünde. İleri parmak ucu yaklaşık +29 px, y≈−55. El üst çizgiye değse bile kuvveti yan yüze aktaramıyor. [Plakada durunca](/tmp/trr_astra63_reverify/main1x/over337.png) taş z=−1, oyuncu z=0. Taş x=480'de kaldı, oyuncu x=602,50'ye geçti.
- **HUD.** 640×360'ta başlık kutusu (554,241), 64×13. Sağda 22 px kalıyor. Yankı Kolu ve Arınma Mührü temiz. Sunağın kendi etiketi x=355…585, y=188…214. Atıl alanı x=554…618, y=176…254. Oyuncu x=120, 256, 270, 320'de çakışma var, [355'te](/tmp/trr_astra63_reverify/altar/355.png) bitiyor. [echo_altar.gd](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/echo_altar.gd:437) metni ortalıyor. [Kapıların](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/room_transition.gd:218) kullandığı `get_touch_button_screen_rects()` denetimini görünürken kamera hareketine de uygula. Bu örnekte 4 px payla 35 px sola veya 42 px yukarı kaydırmak yeterli. [Karantina sağ çıkışı](/tmp/trr_astra63_reverify/hud/experiment_quarantine_Door_mirrors_reverse.png) y=1'e kadar yükseliyor. Etiket kurtulsa da oyuncu ekran x=586'da düğmelerin arkasına giriyor.
- **Shilda.** [OBSERVE](/tmp/trr_astra63_reverify/hud/observe.png) sırasında x=634'te iki gösterge de açık. Müdahaleyi `set_mode(INTERVENE)` ile başlattım. [Çizim sonrası sayaçta](/tmp/trr_astra63_reverify/chip.log) f455–461 arasında alt düğme görünür, f462'de gizli. 60 Hz'de yaklaşık 117 ms. Başka bir geçişte daha erken kayboldu. [HUD](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/hud_controller.gd:1848) hedefi 0,15 sn arayla yeniliyor. `mode_changed` anında bastırılan hedefi ve seçim alanını temizle, yenilemeyi öne al. OBSERVE'a dönüşte geri geldi. COMBAT'ı oda karşılaşması ve diyalogla tetikledim, etkin iki örnekte de fotoğraf gizliydi. Düğmeye geçiş anında basmanın sonucu sınanmadı.

### Kapsam ve kanıt

- X11 `:0`, OpenGL Compatibility, Mesa Intel Iris Xe, 60 Hz sabit adım, sessiz sürücü, dokunmatik arayüz açık. Ana sahne, gerçek oyuncu, çarpışma ve HUD çalıştı. Ayrı proje kopyası ve XDG dizinleri kullandım. Oda girişlerini ve başlangıç konumlarını test betiğiyle belirledim. Hareket, dönüş, atılma ve saldırı girdilerini `MobileInputManager` üzerinden verdim. Taşıma için gerçek `corpse.tscn` örneği ve `pick_up` kullandım. Balkon için önceki ölüm bilgisi hazırlandı, yeni ölüm ve köprü oyunda oluştu. Fiziksel telefon ve ses testi yapmadım.
- [1× olayları](/tmp/trr_astra63_reverify/main1x/events.csv) · [2× olayları](/tmp/trr_astra63_reverify/main2x/events.csv) · [hareket betiği](/tmp/trr_astra63_reverify/phys.gd) · [oda akışı](/tmp/trr_astra63_reverify/story.gd) · [HUD](/tmp/trr_astra63_reverify/ui.gd) · [sunak](/tmp/trr_astra63_reverify/altar.gd) · [müdahale](/tmp/trr_astra63_reverify/chip.gd). Her hareket videosunda 193 çizim var. Bekleme, yürüyüş, koşu, iki dönüş ve duruşu kapsıyor. İki çözünürlükte de değişim çevresindeki kareleri ve CSV'yi kontrol ettim. Erken denemedeki 1280×682 pencereyi ve süre aşımını sonuçlara katmadım. 1280×720 tekrarını tamamladım. Geçici kanıtlar `/tmp` temizlenince silinir.

## 2. Kare okuması

Dört paftayı doğrudan açtım. [01 • bacaklar](/tmp/trr_astra63_frames/01_legs_walk_run_carry.png) · [02 • kılıç](/tmp/trr_astra63_frames/02_sword_attack_walk_run.png) · [03 • bedenli ve bedensiz](/tmp/trr_astra63_frames/03_carry_idle_run_dash.png) · [04 • hava, atılma, itme](/tmp/trr_astra63_frames/04_legs_air_dash_push.png). Altı videoyu FFmpeg ile karelerine ayırıp benzersiz pozları, döngü dönüşünü ve kare sürelerini inceledim. Hız değerlendirmesi bu örnekler ve canlı mantık saati üzerinden yapıldı.

| Video | Kare / hız | Okunma sorunu |
|---|---|---|
| [walk_legs](/tmp/trr_astra63_frames/walk_legs.mp4) | 32 / 10 fps | f7'de iki tabanı ayırmak güç, f4 teması geç geliyor. |
| [run_legs](/tmp/trr_astra63_frames/run_legs.mp4) | 32 / 14 fps | f1–2 ve f5–6'da yaklaşık 143'er ms ikinci çizmenin yönü kayıp. |
| [carry_run_comp](/tmp/trr_astra63_frames/carry_run_comp.mp4) | 32 / 11 fps | Üstte düz bir şerit, altta çok uzun bir makas hareketi. |
| [attack_loop](/tmp/trr_astra63_frames/attack_loop.mp4) | 30 / 16 fps | 125 ms hazırlık, 187,5 ms yatay uzanış, 62,5 ms dönüş. |
| [attack_slow](/tmp/trr_astra63_frames/attack_slow.mp4) | 18 / 6 fps | Aradaki savurma pozunun eksikliği ve ucun sağda sabitlenmesi belirgin. |
| [jump_fall_land_loop](/tmp/trr_astra63_frames/jump_fall_land_loop.mp4) | 33 / 12 fps | Yukarıda katlanan bot, aşağıda değişmeyen ayak ve tek karede doğrulma. |

Ölçüler aksi belirtilmedikçe sağa bakan 96×96 hücrede, sıfır tabanlı. Oyunda yüklenen 229×229 RGBA kareleri alıp piksel merkezinden en yakın komşuyla örnekledim. Paftadaki y=219 ayak çizgisi, mantıksal son opak satır 91, zemin sınırı 92, dünyada y=288. Görünen en alt piksel kimi pozda pelerine ait. Y′ burada 8 bit RGB üstünde 0,2126R + 0,7152G + 0,0722B. #1a1423 için yaklaşık 22. Rakamlar ilgili kesitteki opak piksellerin medyanı. Anatomik eklemler, kabza ve uç yakın okumayla tahmin edildi. [Ölçüm](/tmp/trr_astra63_reverify/metric.py) · [Bacak yakın planı](/tmp/trr_astra63_reverify/legcheck.png) · [Hava ve itme](/tmp/trr_astra63_reverify/aircheck.png)

### A. Bacaklar

**Neden garip geliyor?** Botlar açıldığında bacağın uzunluğu ikna edici. Geçişte etek dizin önünü, kılıç da uyluğun sınırını kapatıyor. Bükülen baldırın kenar değeri yakındaki kumaşla aynı. İzleyici kalçadan çıkan iki femuru takip edemiyor. Sonra birden uzun, çubuk gibi iki çizme görüyor. Dizleri inceltmek veya toplam boyu uzatmak bu geçişi daha da zayıflatır. En büyük kazanç diz, baldır ve tabanın sırayla görünmesinden gelecek.

| Klip | Kareler | Gördüğüm |
|---|---|---|
| `walk` | f0 / f4 | f0'da arka burun x40–43 ve ön topuk x60–61 satır 91'de. f4'te yalnız arka x38–42 orada, ön topuğun altı 90'da. Öndeki ayak f5'te basıyor. Sağ ve sol vurgular eşit değil. |
| | f1 / f5 | f1 öndeki botu açıkça düzlüyor. f5 hâlâ arkada x36'da tek bir destek pikseli tutuyor. Önde bot ile koyu kaval tek kalın çentik gibi. Kılıç f1'de kavalı boydan boya bölüyor. |
| | f2 / f6 | f2, y81'de x44–52 tek bant, Y′≈34. Dizlerin yönü kayboluyor. f6'da aynı sırada x42–47 ve 50–53 ayrılıyor, Y′≈59/34. f6 daha iyi referans. Arka botu yutan etek çentiğini f2'de geri aç. |
| | f3 / f7 | f3'te diz öne çıkar, iki ayak seçilir. f7'de y90 boyunca x42–53 kesintisiz. İki burun, tek uzun tabana dönüşüyor. f7→0'da hangi bacağın ileri çıktığı son anda anlaşılıyor. |
| `run` | f0 / f4 | İleri topuk x61–62 / x62–64 ile yere değer. Arka baldır neredeyse yatay, diz ani bir köşe, çizme pelerine yapışıyor. f4'te öndeki koyu botun kırımı özellikle silik. |
| | f1 / f5 | Kalça düşerken arkadaki bot yatay eteğe karışıyor. f5, y76 x53–58 medyanı 27, zemin fonundan yalnız 5 kademe açık. Uyluk ve diz dolu bir kumaş parçası gibi. |
| | f2 / f6 | **İlk düzeltilecek iki poz.** y76'da x41–50 / x42–51 tek bant, Y′≈41. y81'de sadece x40–44 / x41–44 kalıyor. Serbest dizin altında geri kıvrılan baldırın yönünü veren bir ışık veya boşluk yok. İki karede de destek tabanı x37–45. |
| | f3 / f7 | İki bacak yeniden net açılıyor. En alt satır 88, uçuş 3 px. Bu yükseklik yeterli. Önceki pozdan çıkış çok ani. f6'daki bot f7'ye giden yörüngeyi önceden göstermeli. |
| `carry_run` | f0 / f4 | Yükle ön topuk x68–69 / 67–69. Koşudan 5–7 px ileride. y≥77'de iki botun dıştan dışa kapsadığı alan 55 px. f0 arka bilek y81 x21–23, Y′≈24. Arka ayak fondan 2 kademe ayrılıyor. Ön burun yukarı sert kırılıyor. |
| | f1 / f5 | Arka diz eteğe katlanıp kayboluyor, ön taban birden yatıyor. f5'in ön tabanının y91'deki tonu ≈16. Bu koyu çizgi, karanlık odada güvenilir bir yük işareti olamıyor. |
| | f2 / f6 | y81'de tek küme x47–51 / x44–52. f2'de öndeki koyu yuvarlak çıkıntı ve f6'da alta sarkan ufak uç bir botun tamamını tarif etmiyor. Üst beden zaten uyluğun başladığı yeri örtüyor. |
| | f3 / f7 | Arka burun x31–33 zeminde. Önde f3'te kısa, aşağı bükülmüş bot, f7'de neredeyse düz ileri uzanan taban. f3→4 ve f7→0 eşit yükte hissettirmiyor. Sekiz karede de zemin desteği var, bunu koru. |
| `jump` | f0→1→2 | f0'da son temas x47–48. Alt silüet 91→85→78'e çekiliyor. f1'de iki bilek üst üste, f2'de sarkan uçlardan hangisinin bot olduğu belirsiz. Karakter zaten fiziksel olarak yükseliyor. Bir dizi ileri, diğer botu aşağıda tut. |
| `fall` | f0–2 | Pelerin kalkıyor. İki botun altı üçünde de 85. y≥77'de ardışık alfa farkı yalnız 2 ve 6 piksel. Kılıç öndeki dizin üzerinden geçiyor. İniş için öne çıkan bir ayağa ihtiyaç var. |
| `land` | f0→1→2 | f0 tek ayak yetişiyor, f1 sert çömelme, f2 bir anda dik gövde. Üst silüet y27→37→22. f1 iyi bir baskı pozu ve finalde kullanılan diz çöküş. f2'de diz kısmen bükülü kalmalı, pelerin gecikmeli inmeli. |
| `dash` | f0–2 | Her karede y91'de x21–25 ve 69–73. y≥77'de alfa farkı 3, sonra 0 piksel. Çok kısa kayışta okunur bir kama var, ancak basış, uzama, toplama üç ayrı hareket gibi görünmüyor. |
| `push` | f0–3 | Her karede arka taban x26–32 aynı, öndeki taban y90. y≥77'de değişen alfa 4/3/8 piksel. Pelerin hareket ederken iki bot zeminde birlikte sürükleniyor. Hız çarpanı, eksik adım çizimini gideremez. |
| `attack` | f0–5 | f0 iki taban yerde, f1 ön topuk kalkıyor. f2–3'te yükün düşmesi gereken öndeki x61–69 y90'da kalıyor. Yerde yalnız arkadaki x30–31 var. f4 yine arka x33–35 taşıyor. f5 arka taban x40–45'e sıçrıyor. Hamlenin güçsüzlüğü burada başlıyor. |

Kalça ekseninde büyük bir fiziksel kopma ölçmedim. Görsel sorun kemer ile diz arasındaki bağlantının kesilmesi. f0/4 pozlarını eşlerken ön ve arka bacağın tonunu yer değiştir, kemer merkezini aynalama sırasında oynatma. Canlı dönüşte yanlış yön karesi kalmadı. Frenin son dört fizik adımında aynı `run_4` pozu yaklaşık 4,73 px ilerleyebiliyor. Yön testi geçse de sabit botun dünyada tam kilitli olduğu sonucunu çıkarmıyorum.

### B. Kılıç ve üçlü saldırı

[Altı kare yakın plan](/tmp/trr_astra63_reverify/atkcheck.png) · [oyun f2](/tmp/trr_astra63_reverify/main1x/atk_attack2.png) · [oyun f3](/tmp/trr_astra63_reverify/main1x/atk_attack3.png)

- **f0–1.** Kılıç zaten sol yukarıda. Baş, omuz ve iki el aynı diyagonalde iki kez tutuluyor. Uç yaklaşık (16,34) → (9,33) ham piksel. Sağ ayak açılıyor ama kalça geriye yüklenmiyor. f1 daha sıkışık bir gövde ve göğsün gerisine geçen dirsek istiyor.
- **f2.** Yüz ve omuz aşağı/ileri sıçrıyor, pelerin sırtı bir anda kapatıyor. Ölçülebilir bir gövde dönüşü var, fakat hareketi omuzdan bileğe izleyemiyorum. Arkadan gelip sırttan geçen uzun beyaz yatay iz, ileri saplama veya ışın gibi. Kılıç ucunun yukarıdan aşağıya taradığı yayı göremiyorum. f2'nin kuvveti pelerinden geliyor.
- **f3–4.** İz yok olduğunda kol aynı yükseklikte kilitli. f4'te kabza geriye ve aşağı giderken uç sağ duvara yapışık. f3'ten f4'e görünen pala biraz **uzuyor**. Asıl kısalma f1→2'de. Ön ayağın yere basmaması bu donuşu büyütüyor.
- **f5.** Kılıç aşağıda, gövde bir anda dik. Tek vuruşta omuz ve kalça için toparlanma çok kısa. Tamponlu komboda ilk iki vuruşun f5'i ekrana gelmiyor. Bağlantı pozunu f4'e göre tasarlamak şart.

| Kare | Balçak merkezi → dış uç, yaklaşık 229 px kaynak | Görünen düz uzunluk, kaynak / mantıksal px |
|---|---|---|
| f0 | (51,75) → (16,34) | 54 / 22,6 |
| f1 | (48,71) → (9,33) | 54 / 22,8 |
| f2 | (189,109) → (225,105) | 36 / 15,2 |
| f3 | (190,109) → (225,105) | 35 / 14,8 |
| f4 | (186,115) → (225,111) | 39 / 16,4 |
| f5 | (156,146) → (200,166) | 48 / 20,3 |

Balçağı elle okudum, kaynakta yaklaşık ±2 px belirsizlik var. f2 izinin tamamını bıçak boyuna saymadım. f2–4'te sağ uç x225'te, kenara yalnız 3 piksel kalıyor. Gerçek dosya kırpması kanıtlanamaz. Ekrandaki sonuç, anlaşılır bir perspektif dönüşü olmadan uzunluğun yaklaşık üçte birini kaybetmesi. f3'te aynı elden yatay 54 px çizilirse uç x244 olur. Sorunu sadece ucu uzatarak bu hücrede çözemezsiniz.

**Kombo kararı.** `attack` yeniden çizilsin, `attack2` ve `attack3` ayrı üretilsin. Gerçek üç basışta her iki çözünürlükte sıra `attack f0…4 → attack f0…4 → attack f0…5` oldu. [Başlatıcı](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/player/player_controller.gd:1011) 40/65/90 px/sn ileri başlangıç hızı veriyor. Üçüncü vuruş 0,8 hızda. Aynı kolun aynı başlangıca iki kez sıçraması birikmiş ivmeyi silip bitiriciyi uzatılmış tekrara çeviriyor. f2–4 aktif bayrağını kontrol ettim, bu koşuda düşmana isabet sayısı ölçmedim.

**Elde taşıma.** [Koşu](/tmp/trr_astra63_reverify/runhands.png) f0/4'te çapraz balçak seçiliyor. f1/5'te bilek uyluğun koyu kenarıyla birleşiyor. f2/6'da açık baklava biçimli manşet, karanlık kabza ve etek tek lekeye dönüşüyor. f3'te elden bıçağa geçiş en zayıf, f7'de de benzer. Sapın fiziksel olarak koptuğunu kanıtlayan bir boşluk görmedim. Açık manşet ayrı yüzüyor gibi görünüyor. Parlak ağız çizgisinin yataydan aşağı açısı yaklaşık 26°, 28°, 24°, 22° ve ikinci yarıda aynı ritim. Bıçağın salınımı seçiliyor. [Yürüyüşte](/tmp/trr_astra63_reverify/walkhands.png) f0/1 uyluğu kesen dik açı, f2/3 ileri açılma, f4/5 en yatay konum, f6/7 geri dönüş okunuyor. f7→0'da yaklaşık 42°→59° son sıçramayı böl. `soul_cast` f0 el açma, f1 toplama, f2 ayrı kızıl hilal, f3 boşaltma olarak daha anlaşılır. Normal savuruşta büyünün serbest ilerleyen hilalini kullanmak iki eylemi karıştırır.

### C. Beden taşıma

[Zemindeki kaynak](/home/jagwey/Projects/THE-ROOM-REMEMBERS/assets/props/body_echo.png) · [Taşıyıcı tek başına](/tmp/trr_astra63_reverify/carrycheck.png) · [Bekleme 2×](/tmp/trr_astra63_reverify/main2x/carryidle_carry_idle0.png) · [Koşu f2](/tmp/trr_astra63_reverify/main1x/cr_carry_run2.png) · [f6](/tmp/trr_astra63_reverify/main1x/cr_carry_run6.png)

**Hem taşınan beden hem taşıyıcının kolları değişmeli.** [Üreticide](/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/qa/v124/proportions/production/noroi/bake_noroi_n2.py:763) `death/04` zemin pozu kullanılıyor. 96×64 hücrede opak sınır x7–84, y25–46. Başla ayaklar neredeyse aynı hizada. y43–44'teki kılıç ucu x84'e uzanıp başın altından cetvel gibi çıkıyor. Kolların üstüne sarkan diz, saç ve kumaş olmadığı için sert bir levha etkisi var. İki açık renk pelerin üst üste biniyor.

- **`carry_idle` f0–7.** Solo çizimde eller ileri ve aşağı bakıyor. Uzak elin nereye ağırlık verdiği, yakın dirseğin yükü nereden kavradığı anlaşılmıyor. Kompozitte eldivenler siliniyor. Sağ yönlü 96 px hücrede x≥60 ve y49–62 arasındaki ileri kol/el bölgesinde 8 kare toplamı **283/283** opak pikseli beden maskesi örtüyor.
- **`carry_run` f0–7.** Aynı bölgede **227/227** örtüşme. Bu sayılar seçilen bölgeyi ölçüyor, tüm kolun anatomik yüzdesi değil. [Örtüşme hesabı](/tmp/trr_astra63_reverify/contact.py) ve canlı görüntü aynı sorunu gösteriyor. Omuzlar düz kalırken bacaklar açılıyor. f0/4 beden çizimi −1 px, f1/5 nötr, f2/6 +1 px, f3/7 nötr. Salınım çalışıyor. Bütün yüzey birlikte indiği için sarkma hissi oluşmuyor.
- **Yön ve atılma.** Yükle +136,5 → +94,88 → +53,25 → +11,63 → −7,54 px/sn ve tersi. İki sprite aynı fizik adımında döndü. [Takip](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/corpse.gd:297) tonu `(0.86,0.84,0.90,1)`, bırakınca beyaz ve ofset `(0,−15)`. İlk kaldırma sinyali “Bedeni kucakladım. Zıplayabilirim; Etkileş ile bırakırım.” Atılmadaki +4 px ileri ve 10 px aşağı kayma yüzü kurtarıyor. f0–2'de yük ön dizin üstünden kayıyor gibi. Canlı klip `dash`, geriye kılıç taşıyan aynı kolu kullanıyor. Bedenin altında onu tutan bir el görünmüyor. Daha fazla ofset oynatmak bu anatomiyi çözemez.

## 3. Öncelik sırasıyla çizim ve uygulama planı

Aşağıdaki sayılar ilk çizim için hedef. Yeni varlık üretilmedi. Oyun kodu, sahneler ve kaynak görseller değişmedi.

### 1 • Destek ayağını ve serbest dizi yeniden kur

1. Önce `run` f2/6 ve `carry_run` f2/6'yı çıplak bacak silüetiyle çiz. Her uyluğun kemerden hangi dize ulaştığını ayrı işaretle. Diz kapağında 1–2 px çıkıntı, baldırın üst üçte birinde 4–6 px doluluk, bilekte 3–4 px daralma ve 7–10 px uzunlukta okunur botu dene. Eteği kesişim noktasında 2–3 px yukarı al. Katlanmış botla baldır/etek arasında en az 1 px negatif alanı 3–5 satır sürdür. Tüm bacağı kalınlaştırma.
2. f1/5'te arka topuğu kalçaya yaklaştır, kavalı etekten en az bir açı kırığıyla ayır. f3/7'de diz önce ilerlesin, bot onu takip etsin. `run` uçuşu 1–3 px. `carry_run` f0/4 ön topuğunu başlangıç denemesinde x62–64'e çek, arkayı 3–5 px topla, yük altında dizleri kır. f3/7 arka burun desteğini koru. f0/4 → f1/5 → f2/6 boyunca topuk → tam taban → itişi çiz. Kalçanın yükü basan botun üstünden geçsin.
3. `walk` f4 ön topuğu 1 px indir, f5 arka tek pikseli temizle. f2/6'da diz çizgisini geri getir, f7'de salınan botu 1–2 px kaldır. Diğer bot yerde kalmalı. f0/4'te temas şiddetini eşle, f3/7'yi yeniden karşılaştır. Yürüyüş baş salınımı 1–2 px, uçuş 0.
4. Y′≈22 fonda geniş uzak bacak düzlemlerini önce 38–46, yakın bacağı 58–70 aralığında dene. Bitişik dizler arasında 15–22 kademe farkı hedefle. Çizme burnuna ve dizin ışık alan kenarına 1–2 kısa vurguyu yerleştir. Siyah dış çizgiyi ve koyu örtü gölgelerini koru. Kemer/boyun yatay hareketini merkezden ±3 px içinde tut. Yüz ve boy oranı sabit.

### 2 • Aşağı kesiş, dönüş kesişi ve bitirici

Balçak–uç için ilk hedef 52–55 kaynak px, yani yaklaşık 22–23 mantıksal px. Yakın düzlemde ±1 mantıksal px sapma. f2–4'te balçağı 6–8 mantıksal px gövdeye çek, açıyı değiştir ve yayı ayrı bir efekt katmanına koy. Başlangıç pivotunu ve gerçek menzili koru. Gövde çerçevesine sığmayan görsel için uzatılan katman aynı el pivotunu izlesin. Açıları ekran sağından ölçüyorum, aşağı yön pozitif.

| Klip | Kare planı | Temas ve bağlantı |
|---|---|---|
| `attack` • 6 kare, 16 fps | **f0** arka ayağa yük, bıçak sol üstte. **f1** kalça geri, dirsek yukarı, omuz kapanır. **f2** ön taban kilitlenir, kalça döner, çelik sağ yukarıdan yataya iner, geride incelen 2–4 px gümüş yay. **f3** bilek diz yönüne +30°, omuz ileri. **f4** +50° alçak bitiş, arka topuk kalkık. **f5** dirseği geri al, tek vuruşta güvenli beklemeye dön. | Aktif f2–4, iptal f5. f4'te el ve ön taban ikinci vuruş f0 ile eşleşsin. f2'de sırttan geçen düz beyaz şeridi kaldır. |
| `attack2` • 6 kare, 16 fps | **f0** önceki alçak uç. **f1** dizler sıkışır, bilek içe döner. **f2** kalça yükselir, aşağıdan sağa kesiş. **f3** uç −35°, çapraz ince gümüş iz. **f4** uç −70°, el öndeki omuz üzerinde. **f5** dirsek gövdeye geri döner. | Aktif f2–4, iptal f5. f4'teki yüksek el üçüncü f0'a bağlanır. Yayı aşağıdan yukarı sür. Bekledikten sonra gelen kombo girdisini de test et. |
| `attack3` • 8 kare, 16 fps taban | **f0** yüksek elden devam. **f1** bıçak baş gerisine sarılır. **f2** kısa tutuş, arka baldır gerilir. **f3** öne çıkış ve sert taban, gümüş çekirdekli kızıl yayın başlangıcı. **f4** gövde öne döner, uç +30°, yay en geniş yerinde 4–6 px. **f5** uç +55°, ön diz yükü alır, kıvılcım söner. **f6** alçak fren. **f7** dirsek ve arka ayak toparlar. | Aktif f3–5, sonraki giriş en erken f6. Darbe izi sapın gerisinden geçmesin. Baş ve hedef görünür kalsın. |

**Süreyi koruyan seçenek.** İlk ikisi mevcut 375 ms. Üçüncü vuruş şu anda 6 / (16 × 0,8) = 468,75 ms. Yeni sekiz karede 16 fps, hız 1 ve göreli kare süreleri `[1, 1, 0.5, 1.25, 1.25, 1.25, 0.625, 0.625]` aynı toplamı verir. f3 başlangıcı 156,25 ms, f6 başlangıcı 390,625 ms. Böylece etkin pencere korunur. Yeni sürelerin üstüne eski 0,8 çarpanını tekrar uygulama.

**El ve doğrultu.** `run` f2/3/6 öncelikli, f7 dahil tüm döngüde başparmağı balçağın arkasına sar. Manşet ile koyu sap arasına 1 px eldiven orta tonu ve balçak altında bir kısa gölge koy. Bilek, sap ve balçak tek pivot etrafında ±2–4° ve 1–2 px kol takibi yapsın. `walk` f6→7→0'da yaklaşık 43°→51°→59° geçişini dene. f0/1 bıçak kenarını diz konturundan 1 px uzaklaştır.

**Oyun bağlantısı.** [Oyuncu denetleyicisinde](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/player/player_controller.gd:550) mantıksal durum `attack` kalabilir. `_combo` ile klip seç. `_start_swing`, `_tick_attack` içindeki sabit animasyon karşılaştırması ve `_update_anim` aynı klibi kullanmalı. `_attack_frame` kümülatif kare sürelerinden ilerlesin. `is_attack_active`, tampon, iptal, zaman aşımı, `_combo_timer` ve gecikmede atlanan pencere sorgusu aynı zaman tablosuna bağlansın. Vuruş başına tek lanet artışı ve hedef başına tek isabet korunsun.

[28×24 alan](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/player/player.tscn:8) merkezi (28,−20), dikey aralığı −32…−8. Mevcut f3 bıçak çizgisi yaklaşık −47. Önce yayı etkin karelerde hedef yüksekliğinden geçir. Yakın hedef için geriye uzatılmış sorguyu, kısa ve uzun hedefleri, iki yönü ve isabette duraklamayı dene. Çizim uğruna hasar menzilini sessizce büyütme.

### 3 • Taşınan beden ile iki yük noktasını birlikte çiz

- Yerdeki `body_echo.png` ve köprü, iz, bırakma davranışları korunsun. Yalnız kucaktayken kullanılacak `assets/props/body_carried.png` için 96×64 mantıksal hücreyle başla. Gövde iki destek arasında 2–3 px çöksün. Baş omuzdan 3–5 px aşağı, saç ve gevşek kol aşağı sarksın. Diz altında kıvrım, iki botta 4–7 px farklı düşüş. Sert çıkıntılı kılıcı çıkar. Pelerini önkolların çevresine kıvır. En açık örtü tonunu Noroi'nin fildişinden 15–25 Y′ kademesi aşağıda dene, mevcut ton çarpanıyla birlikte kontrol et.
- `carry_idle` ve `carry_run` f0–7 boyunca bir el kürek kemiğini, diğeri diz arkasını desteklesin. Uzak kol → beden → yakın önkol ve eldiven sırasını kur. Şu anda beden z=3. Ön el için yalnız taşımada etkin, yön ve kareyle eşlenen üst katman gerekli. Her pozda en az 3×2 px eldiven kıvrımını görünür tut. Avuç ile kıvrım arasında 0–1 px boşluk. f0/4 ve f2/6 salınımını temas noktalarıyla birlikte çiz. Saç, bot ve kumaş uçları 1–2 kare gecikebilir.
- `carry_dash` 3 kare, 16 fps, döngüsüz. f0 yükü göğse çek, f1 omzu indirip yükü dirseklerle kilitle, f2 ön diz ve dirseklerle frenle. Yüzün altında en az 2 px ayrım hedefle. Mevcut ±14,−14 konumunu ve 0,18 sn mekaniği koru. [Atılma başlangıcı](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/player/player_controller.gd:1064) ve `_update_anim` aynı taşıma klibini seçsin. Hayalet izlerde ikinci bir kılıç kalmasın.
- [Kaldırma ve bırakma](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/corpse.gd:176) sırasında doku, ön el, ton, yön ve ofseti tek noktadan değiştir. Zorunlu bırakma, ölüm, oda değişimi, köprü ve iz görünümünde yerdeki çizimi geri yükle. `sync_carried_pose` hareket sonrasında çalışmaya devam etsin. Zıplama ve düşüşte ellerin yine kaybolup kaybolmadığını ayrıca kontrol et.

### 4 • İtme, atılma ve iniş

- Taş için ilk tercih mevcut 22×44 fiziği koruyup 48 px hücrede 44 px yüksekliğinde görünen kütleyi y244…288'e oturtmak. 48 px tam dolu taş istenirse merkez −24 ve 48 px yüksek çarpışma ayrı bir oynanış kararıdır. İleri avuç oyuncudan 20–22 px önde ve yaklaşık 34–38 px yukarıda dursun. Görsel yarı genişlik 24 ise yan yüz için merkez farkı 44–46 px gerekir. [Mevcut sınır 25 px](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/weight_stone.gd:15). Çizimle beraber temas eşiğini, yürürken itişi, ters yönü, duvarı, plaka kilidini ve önünden geçişi tekrar sınamadan bu mesafeyi uygulama.
- `push` 4→8 kare. f0/4 karşılıklı ön ayak teması, f1/5 omuz çöküp diz yüklenir, f2/6 kısa ayak geçişi, f3/7 arkada parmak itişi. İki avuç taş yüzüne kilitli, dirsekler 1–2 px esner. `dash` f0 arka itiş, f1 en geniş kama, f2 ön ayakta fren. Zemindeki botu her karede aynı yerde damgalama.
- `jump` f0 teması koru, f1/2'de arka botu etekten ayır. `fall` f0 gevşek, f1 bir diz açılır, f2 öndeki taban 3–4 px aşağı iner. `land` f0 iniş ayağıyla eşleşsin, f1 sinematik diz çöküşünü koru, f2 yarı doğrulma olsun. Hareketli inişin direkt koşu temasına dönüşünü ayrıca izle.

### 5 • Üretim ve kabul

1. [Baker](/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/qa/v124/proportions/production/noroi/bake_noroi_n2.py:43) içinde `CLIPS_META`, `PARAMS`, `LOCKED_NECK_OFFSETS`, göreli kare süreleri ve çıktı listelerini tek kaynağa bağla. Ayrı yürüyüş üretiminin üzerine yazılmasını önle. Mevcut 15 klip / 85 kare, üç yeni klip ve sekiz karelik itişle **18 klip / 106 kare** olur. Önkol katmanı ve gövde görseli bu sayının dışında. `--apply` öncesi tüm mevcut klipleri ve sayıları doğrula.
2. [SpriteFrames](/home/jagwey/Projects/THE-ROOM-REMEMBERS/assets/characters/noroi.tres) çalışma zamanının kaynağı. [animations.json](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/meta/animations.json) dokümantasyon. `animation_count`, yollar, kare sayıları, fps, döngü, `active_frames`, `cancel_frame`, süre ağırlıkları ve adım bilgilerini birlikte üret. `land.hold_frame=1` ve `soul_cast.release_frame=2` korunsun.
3. [Adım kodunda](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/player/player_controller.gd:833) yeni destek botu merkezlerinden `WALK_BOUNDARIES`, `RUN_BOUNDARIES`, `CARRY_RUN_BOUNDARIES`, yeni `PUSH_BOUNDARIES` hesapla. İtişi sabit `STRIDE_PX=11` yolundan çıkar. Mevcut 48,5 / 95,5 / 99 px çevrimlerini yeni çizime zorla dayatma. 136,5 px/sn taşıma şu an ≈11,03 kare/sn, 175 px/sn koşu ≈14,66. Yeni ritmi mesafeyle tekrar dene. Faz aktarımı, hız histerezisi, yalnız f0/4 temas sesi, çift yön ve tam duruş testleri gerekli.
4. [Animasyon kuralları](/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/qa/v124/proportions/2D_ANIMATION_RULES.md) uyarınca yarı saydam piksel 0, efekt dışı kopuk piksel 0, 1× ve 0,9× boyun boşluğu 0, opak alan sapması ±%8, zemin ve destek kayması 0 px. Yüz kilitli, saç ve pelerin farkı pozitif. Kılıç için f7→0 ve vuruş bağlantılarını da ölç. 10/14 fps döngüleri ve Godot 4.7.2'de 640×360 ile 1280×720 bekleme → yürüyüş → koşu → dönüş, üçlü saldırı, yüklü dönüş/atılma ve taş temasını kare kare yeniden incele. **Yeni çizime bağımsız görsel PASS gelmeden oyuna alma.**
