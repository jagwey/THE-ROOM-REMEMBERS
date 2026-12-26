# Odalar, arayüz ve metin denetimi (Visual QA Critic)

**Karar: OVERALL REMAINING**: 11 engel, 14 düzeltilmeli, 11 isteğe bağlı.

- Denetlenen: gece başındaki çalışma ağacının kopyası (`~/.cache/trr_qa/copy/n_rooms`). Rapor yazılırken `decay_weight`, `experiment_intake`, `mirrors_gallery` sahneleri ile `interact_glow.gd`, `hud_controller.gd`, `weight_stone.gd`, `final_sequence.gd` gerçek projede değişmişti; bu dosyalardaki satır numaraları kayabilir.
- Görseller: `~/.cache/trr_qa/rooms_audit/`. Kısaltmalar: `zoom/` kırpma, `r720/` 1280x720 kare, `phone/` 2712x1220 kare, `ui/`, `journal/`.
- Koordinatlar 1280x720 karededir; mantıksal değer için ikiye böl. `08_*_2` = `r720/08_decay_greenhouse_2.png`.
- Oda numarası ekranda yazan numaradır. Dosya numarası: 01-04 aynı, 05 = ODA 01A, 06 ve sonrası bir eksiği (`09_*` = ODA 08).
- Önem: **Engel** = yayından önce düzelmeli (`REMAINING`). **Düzeltilmeli** ve **isteğe bağlı** = `PASS (minor)`.
- "Ölçüm" sayılabilen ya da koddan okunan şeydir; "Yargı" karelere bakarak verilen görsel karardır.

## 1. Engeller (REMAINING)

### E1. Kırmızı sis tekrar eden bulanık bir dikdörtgen: ODA 08, 19, 26
- **Yer:** `scripts/world/curse_cloud.gd:36-39` (ızgara), `:40` (`z_index = 4`), `:44-58` (leke dokusu), `:97-110` (çizim). Düğümler: `decay_shilda_wall.tscn:38`, `experiment_quarantine.tscn:87`, `core_threshold.tscn`.
- **Ölçüm:** aynı 24x16 leke yatayda 12, dikeyde 9 piksel arayla diziliyor; alfa 0,48 ± 0,36. Kapladığı alan ODA 08'de x 385-975, y 280-590; ODA 26'da x 235-735, y 255-575.
- **Yargı:** dört kenarı düz kesiliyor, desen tekrarı seçiliyor, arkadaki propları örtüyor. Sanat kitabının yarı saydam kenar ve yumuşak parıltı yasağına aykırı. Oyundaki en belirgin kusur.
- **Kanıt:** `zoom/sis_oda08.png`, `zoom/sis_oda26.png`, `phone/09_*`, `phone/20_*`, `phone/27_*`.
- **Düzeltme (kod):** ızgara yerine kümeli dağılım; zeminde yoğun, yukarıda seyrek; yan ve üst kenarda düzensiz seyrelme; tam opak piksel kümeleri; CRIMSON `#7E2D3A` / `#521D29`; propların arkasında ve önünde iki katman. Yetmezse 3-4 karelik yeni sis çizimi. Çarpışma alanı değişmesin.

### E2. Sera arka planı sert dikey kesimle düz duvara geçiyor: ODA 07
- **Yer:** `decay_greenhouse.tscn:30` `RoomArchitecture` (`gatehouse` dokusu, z -2).
- **Ölçüm:** kesimler `08_*_2` x~748, `_1` x~360, `_3` x~621 ve ~1013. Düğümde `texture_filter = 1` (linear); taranan diğer oda çizimleri 0 (nearest).
- **Yargı:** camlı sera bir piksel sütununda bitip gri tuğla başlıyor; aynı küçük pencere yineleniyor, sağ taraf boş.
- **Kanıt:** `zoom/sera_kesim.png`, `phone/08_*`.
- **Düzeltme:** hemen `texture_filter = 0` (kod). Kesime sütun ya da yıkık duvar bitişi, boş duvara sera öğesi (yeni çizim).

### E3. Labirentte ekran boyu mavi bant ve düz çizgi: ODA 23
- **Yer:** `scripts/world/built_room.gd:194-207` `_build_invisible_platforms`.
- **Ölçüm:** `Color(0.55,0.7,0.85,0.16)` bant kare y 40-352; altında 2 mantıksal piksellik `Color(0.8,0.9,1.0,0.5)` çizgi, y 352, tam genişlik.
- **Yargı:** ayna yüzeyi gibi değil, hata ayıklama çizgisi gibi okunuyor; telefonda daha belirgin.
- **Kanıt:** `zoom/cizgi_oda23.png`, `phone/24_*`.
- **Düzeltme (kod):** bandı ve çizgiyi kaldır; aynı yüksekliğe kesikli kırık cam parçaları koy (mevcut sprite'lar yeter).

### E4. Aynı kırık ayna kümesi havada ve kapı arkasında tekrar ediyor: ODA 21, 22, 23, 24, 25
- **Yer:** `mirrors_labyrinth.tscn:49,55,61,68` (`fractured_glass_cluster.png` 0,6 ve 0,45; `mirror_shards.png` 0,5). Diğer odalardaki yerleşim düğümü tek tek doğrulanmadı.
- **Ölçüm:** oda başına 2-3 aynı sprite. Sol küme x 135-270, y 345-525'te kapı kemerinin arkasından kesik çıkıyor.
- **Yargı:** zemine ya da duvara bağlı değil. ODA 25'te Shilda silüetiyle çakışıyor (`26_*_2` x 700-960). Kesirli ölçek piksel yoğunluğunu bozuyor.
- **Kanıt:** `zoom/ayna_oda25.png`, `phone/22_*`, `phone/24_*`, `phone/26_*`.
- **Düzeltme:** kapı ve Shilda çevresindekileri kaldır, ölçeği 1 yap (kod). Duvara oturan çerçeveli kırık ayna ve yerde duran küme olarak 2-3 farklı çizim (yeni çizim).

### E5. Mühürler duvara bağlı değil, "bağ" gibi okunmuyor: ODA 27, 14, 21, 07
- **Yer:** `core_seal_chamber.tscn:346,353,361` `Bond1-3`; `library_forbidden_wing.tscn:95,111`.
- **Ölçüm:** ODA 27'de üç özdeş mor mühür: x 400-485, 680-765, 960-1045; y 400-510. ODA 21'de aynı prop x 1155-1240. ODA 07'de kırmızı mühür x~518, y~510.
- **Yargı:** hedef metni "bağ" diyor, ekranda havada asılı mühür var. Mor, palete göre fazla doygun.
- **Kanıt:** `zoom/muhur_oda27.png`, `r720/15_*_2`, `phone/22_*`, `phone/08_*`.
- **Düzeltme (yeni çizim):** ODA 27 için zeminden tavana giden zincir ya da damar, üstünde mühür; diğerlerine zincir, çivi ya da sütun bağlantısı. Rengi PALE_LILAC / STONE'a çek (kod).

### E6. X mühürlü iç kapı duvarsız, tek başına duruyor: ODA 06, 09, 15, 16, 21
- **Yer:** `door_closed.png`; `decay_garden.tscn:169,184`, ayrıca `decay_weight`, `experiment_cells`, `experiment_intake`, `mirrors_gallery` sahneleri.
- **Ölçüm:** ODA 06 x 785-900, y 390-575; ODA 15 x 900-1015, arkasındaki kazan kapının üstünden taşıyor.
- **Yargı:** iki yanında duvar yok; oyuncu üstünden atlanabilir sanır. Üç sahnede engelin çarpışması bu gece 88'den 312 piksele yükseltilmiş: görünmez duvar artık görünen kapıdan çok daha yüksek, uyumsuzluk büyüdü.
- **Kanıt:** `zoom/x_kapi_oda06.png`, `zoom/kapi_hayalet_oda09.png` (dosya adı eski bir varsayımdan; kapı opak).
- **Düzeltme (yeni çizim):** kapının üstünden tavana çıkan dar duvar ya da demir parmaklık; çarpışma yüksekliğiyle aynı boyda.

### E7. Çukurlar yan yüzü olmayan siyah dikdörtgen: ODA 19, 23, 24
- **Yer:** `scripts/world/built_room.gd:132-147`: çukur yalnız `Area2D`, çizimi yok.
- **Ölçüm:** ODA 19 `20_*_2` x 928-1167, y 575-720; ODA 24 `25_*_2` x 600-760.
- **Yargı:** ODA 02 balkonunda kırık, köklü kenar var; burada zemin eksik yüklenmiş gibi görünüyor.
- **Kanıt:** `zoom/cukur_oda19.png`, `zoom/cukur_oda24.png`, `phone/24_*`.
- **Düzeltme:** sol ve sağ kırık kenar sprite'ı, içeriye 2-3 ton koyulaşan taş yüz. ODA 02 çizimi uyarlanabilir.

### E8. Çiğ ya da palet dışı proplar: ODA 14, 18, 09
- **Yer ve ölçüm:**
  - ODA 14 "S" tableti, `library_forbidden_wing.tscn:119`, `15_*_2` x 782-880, y 418-575: düz gri, kitap yığınıyla çakışıyor.
  - ODA 18 masası, `experiment_authority.tscn:115/126`, `authority_desk.png` (72x56, 17 renk), `19_*_1` x 672-808: düz doygun kırmızı bloklar.
  - ODA 09 bankı, `decay_garden.tscn:396`, `10_*_1` x 733-866: düz gri ve palette olmayan yeşil.
- **Yargı:** çevredeki dokulu çizimlerin yanında yer tutucu gibi duruyorlar.
- **Kanıt:** `zoom/S_tableti_oda14.png`, `zoom/masa_oda18.png`, `zoom/bank_oda09.png`.
- **Düzeltme (yeni çizim):** aynı boyutta, palet içinde, taş/ahşap dokulu üç prop. Tableti kitaplardan ayır (kod).

### E9. Çatlak duvar düz bir sütun: ODA 08
- **Yer:** `decay_shilda_wall.tscn:32` `CrackedWall`.
- **Ölçüm:** `09_*_3` x 355-445; kenarları düz, tek ince çatlak.
- **Yargı:** odanın ana nesnesi, ama çevredeki kemere bağlanmayan tekrar eden tuğla şeridi gibi duruyor.
- **Kanıt:** `zoom/duvar_oda08.png`.
- **Düzeltme (yeni çizim):** düzensiz kenar, eksik tuğlalar, dipte moloz, kemerle birleşen üst bitiş.

### E10. Saatler, kâğıtlar ve anı nesneleri mekâna oturmuyor: ODA 12, 01A, 11
- **Yer:** `library_clockroom.tscn:27,43,59`; `awakening_s_room.tscn` not kümesi; `library_witness.tscn:120,156` ve cep saati/çiçek/mühür sprite'ları.
- **Ölçüm:** ODA 12 saatleri x 470-535 ve 855-910, y 400-545'te boşlukta. ODA 01A kâğıtları x 463-580, y 405-508'de parmaklık ile lambrinin üstüne taşıyor. ODA 11 nesneleri 90-110 px, Noroi'nin yaklaşık dörtte üçü.
- **Yargı:** saatler asılı değil ve biri sıcak altın; metin "duvara iğnelenmiş" derken kâğıtlar havada; ODA 11'de zeminde dev simgeler var.
- **Kanıt:** `zoom/saat_oda12.png`, `r720/05_*_1`, `r720/12_*_1`.
- **Düzeltme:** saatlere duvar rafı/niş, kâğıtlara mantar pano, ODA 11'e küçük kaideler (yeni çizim). Nesneleri kesirli ölçekle değil, küçük boyda yeniden çizerek küçült.

### E11. Hikâye tarihi çelişiyor
- **Yer:** `scripts/world/mirror_talk.gd:62` ile `scripts/world/s_room_shrine.gd:20`.
- **Kanıt:** "Mart 1927'de geç kalmaya başladı. Haziranda hiç gelmedi." / "Haziran 1927. Galerideki yansımam benden geç kaldı."
- **Düzeltme (metin):** sunak satırını "Haziran 1927. Galerideki yansımam bu kez hiç gelmedi. Bu satırı bitiremeden saat durdu." yap. Ayna satırı kalabilir.

## 2. Düzeltilmeli (PASS minor)

| No | Yer | Sorun ve kanıt | Öneri | Tür |
|---|---|---|---|---|
| D1 | ODA 26-30, giriş | Sol sunak kapı kemerinin arkasında kesik, bayrağı kenardan çıkıyor (x 155-285, y 420-570). `zoom/sunak_kesik_oda26.png` | Sunağı en az 70 mantıksal piksel sağa al ya da girişten kaldır. Yerleştiren satır bulunamadı | Kod |
| D2 | ODA 30, `core.tscn:95` `LightBeam` | Kaynaksız, kafes desenli huzme (`31_*_1` x 880-1075, y 215-440). `zoom/huzme_oda30.png` | Kaldır ya da pencereden başlayan basamaklı piksel ışık yap | Kod |
| D3 | ODA 24 | Hedef metni sunaktan söz ediyor, yerinde havada halka var (`25_*_2` x~820, y~510); perde şeritleri y~336'da boşlukta başlıyor | Halkanın altına sunak kaidesi, şeritlere korniş | Çizim |
| D4 | ODA 29, `core_bloom_garden.tscn:230` | Metin "kırmızı perde" diyor; görünen tek ince şerit (`30_*_1` x 590-615, y 340-575) | Kapı genişliğinde kumaş perde | Çizim |
| D5 | ODA 20, `control_invert.gd:19-20,143-157` | Ters yön işareti olan mavi-gri çerçeve yumuşak degrade (`EDGE_SIDE = 74`). `zoom/cerceve_oda20.png` | İşlevi kalsın; degrade yerine köşelerde ayna kırığı çerçevesi | Kod, istenirse çizim |
| D6 | ODA 19, `experiment_quarantine.tscn:93` `BodyMark` | Yarı saydam düz baklava, alfa 0,45 | Piksel leke sprite'ı | Çizim |
| D7 | ODA 19, `:34` pano ve raf | Pano duvara bağlı değil (x~360, y~540); raf ayakları y~567'de bitiyor, zemin ~575 | Panoya çivi/raf; ayakları zemine indir | Kod |
| D8 | Zincir ve askılar: `built_room.gd:228-240`, `platform_dress.gd:102-126` | `draw_rect` kareleri kaba (ODA 19 x~788 ve ~1147, ODA 23) | 1 piksel yoğunluklu halka sprite'ı | Çizim |
| D9 | Kol: `reset_lever.gd:20-35` | Parlak `f26458` topuz oyuncak gibi (`r720/07_*_0hud`) | CRIMSON + demir tonları | Kod |
| D10 | ODA 02 | Boşlukta kırmızı elips, X ve kesikli çizgi oyun dışı işaret gibi (`02_*_2` x 700-780, y 568-588) | Kırık taş ucu ya da soluk iz | Kod/çizim |
| D11 | Silüetler, ODA 02, 03, 07, 12, 16, 25, 28 | Silüet zeminle aynı parlaklıkta. `phone/08_*`, `17_*_2` | 1 piksel PALE_LILAC kenar ışığı; Shilda çizimi değişmez | Shader |
| D12 | ODA 22 | "Yankı Sunağı" etiketi heykelin başını örtüyor (`23_*_1` x 665-715, y 470-565) | Etiketi sprite üst kenarının 8 piksel üstüne al (`echo_altar.gd`) | Kod |
| D13 | Yazı boyutu ayarı | Koda göre başlık, ayarlar, harita lejantı, kapı ve prop etiketleri ölçeklenmiyor (`UiTheme.scaled` yok) | Aynı ölçek yolunu kullan | Kod |
| D14 | Kesirli ölçekli defterler, `ledger.png` 0,45-0,65 | Komşu proplardan farklı piksel yoğunluğu | 1:1 küçük defter sprite'ı | Çizim |

## 3. İsteğe bağlı (PASS minor)

| No | Yer | Gözlem | Öneri |
|---|---|---|---|
| İ1 | `built_room.gd:109-131` | Zemin altı 40 piksel düz koyu bant, ekranın %11'i | Seyrek taş/kök dokusu |
| İ2 | ODA 13 | 1240 piksellik odanın ortası boş; tek belirgin nesne küçük parlak kaset | İki orta boy kütüphane propu |
| İ3 | ODA 12/13, 16/17 | Aynı arka plan art arda kullanılıyor | Bir odada ön katmanı değiştir |
| İ4 | ODA 01A | Soğuk gri kitaplık sıcak arka planla uyumsuz | Kitaplığı sıcak tona çek |
| İ5 | Kasetler, ODA 13, 19, 26 | Mor-mavi parlak gövde palete göre soğuk | PALE_LILAC / STONE |
| İ6 | ODA 06, 28, 04 | Moloz; plaka, sunak önü ve küçük şamdanla çakışıyor | Birkaç piksel kaydır |
| İ7 | Telefonda ODA 08 | "Kan Dikeni" hem etikette hem alttaki istemde yazıyor (`phone/09_*`) | Alttaki istem fiil olsun |
| İ8 | "Nasıl oynanır?" | Altta yarım satır görünüyor | Kaydırma alanını satır yüksekliğine hizala |
| İ9 | `journal_map.gd:229-248` | Lejant 11 piksel, sütunlar düzensiz | 14 piksel, sabit iki sütun |
| İ10 | HUD "Atıl" | Yalnız bu düğmede yazı var ve çok küçük | Kaldır ya da hepsine ekle |
| İ11 | ODA 25 | Kapüşonlu figür zeminden ~38 kare pikseli yukarıda; hayalet olduğu için kasıtlı olabilir | Kasıtlı değilse zemine indir |

## 4. Metin düzeltmeleri (hepsi düzeltilmeli, yalnız metin)

| Yer | Şimdi | Öneri |
|---|---|---|
| `mirrors_1927.tscn:41` | "o siluetin" | "o silüetin" |
| `memory_seal_point.gd:46,106` | `(%d%%)` → "(50%)" | `(%%%d)` → "(%50)" |
| `memory_seal_point.gd:108` | "HAFIZA MÜHÜRLENDİ" / "Hafızam mühürlendi." | Alt satır: "Bu anı artık benden alınamaz." |
| `reset_lever.gd:43`, `interact_glow.gd:51,231`, `hud_controller.gd:2159` | "Taşı Sıfırla" | "Taşı yerine çek" |
| `echo_altar.gd:77` / `echo_switch.gd:82` | "Yansıma Kolu" / "Yankı Kolu" | Aynı nesneyse ikisi de "Yankı Kolu" |
| `echo_altar.gd:369` | "● Kayıt Süresi 3.4" | "Yankı dinliyor · 3,4" |
| `echo_altar.gd:261` | "8 sn hareketin kaydediliyor — süre bitince yankın tekrarlar." | "Sekiz saniye boyunca yankın seni izler, sonra aynısını yapar." |
| `room_polish.gd:172` | "Beden: 0" (ODA 21) | Sıfırken gizle; sonra "1 beden" |
| `journal_ui.gd:345` | "Henüz Kilitli… 3 kez takılırsan acil bir ipucu belirir." | "Sayfalar henüz boş. Unutulanların Kitabı bulununca dolacak." |
| `journal_ui.gd:658` | "Zemin çöküktü." | "Zemin çökmüştü." |
| `session_menu.gd:229` | "ruh gücü" | "Ruh Kesimi" |
| `possession_overlay.gd:14` | "Bilincin karanlığın içinde kayboldu." | "Beden senin değil artık. Son kayıttan uyanacaksın." |
| `weight_stone.gd:73` | "Kefaret Taşı"; başka yerde "ağırlık taşı" | Tek ad seç |
| `blood_thorn.gd:292`, `puzzle_manager.gd:334,349,365,464,554` | "kırmızı kristal", "diken", "kanlı diken", "Kan Dikeni" | İlk karşılaşmadan sonra hep "Kan Dikeni" |
| `awakening_s_room.tscn:84`, `experiment_quarantine.tscn:67` | “ ” ile « » karışık | Tek tırnak biçimi |
| `campaign_objectives.gd:32` | Hedef "raftaki raporu al", nesne kaset | "raftaki kaydı al" |

Temiz çıkanlar: oyuncu metninde "Shiren" yok, İngilizce kalıntı görülmedi, okunan diyaloglarda Türkçe doğal ve karakter sesleri tutarlı.

## 5. Oda puanları (görsel yargı, 10 üzerinden)

| Oda | Puan | Oda | Puan | Oda | Puan |
|---|---|---|---|---|---|
| 01 Uyanış | 8 | 10 | 8 | 21 Bedenler Galerisi | 5 |
| 02 Gözlem Balkonu | 7 | 11 | 6 | 22 Kırılmayan Ayna | 6 |
| 03 Kırık Geçit | 8 | 12 | 5 | 23 Yansıma Labirenti | 3 |
| 04 Nöbet Odası | 8 | 13 | 6 | 24 Ayna Tapınağı | 4 |
| 01A S.'nin Odası | 6 | 14 | 5 | 25 1927 Gecesi | 5 |
| 05 Sarmaşık Yolu | 8 | 15 | 6 | 26 Son Eşik | 4 |
| 06 Ağırlık Salonu | 6 | 16 | 6 | 27 | 5 |
| 07 Sera | 3 | 17 | 7 | 28 | 7 |
| 08 Çatlak Duvar | 3 | 18 Yetki Masası | 5 | 29 Çiçek Bahçesi | 6 |
| 09 | 5 | 19 Karantina Mahzeni | 3 | 30 Çekirdek | 6 |
| | | 20 Ayna Geçidi | 6 | | |

## 6. Geçen denetimler
- Headless, kopyada, hepsi çıkış 0: `thematic_canon` (failures=0), `dialogue_lint`, `dialogue_data`, `lore_canon`, `keeper_naming`, `mobile_layout` (4151 kontrol), `touch_controls_layout` (2580), `journal_layout` (51654), `room_header_fit`, `room_polish`, `v123_ui`, `font_check`. Bunlar yukarıdaki görsel kusurları ölçmüyor.
- Neon oranı (HSV s > 0,72 ve v > 0,72; sınır %1,5), 9 karede: en yüksek %0,61 (ODA 26). Sis bu sınırı aşmıyor; E1'in gerekçesi tekrar, düz kenar ve saydamlıktır.
- Çekilen ekranlarda taşma yok: başlık, ayarlar, duraklatma, defter, harita, diyalog.

## 7. Elenenler
- **ODA 09 "yarı saydam hayalet kapı":** büyütmede kapı opak. `gate_blocker.gd:185-194` açık kapıyı tamamen gizliyor; hayalet yalnız 0,28 saniyelik açılış geçişi. Kapının solundaki soluk halka etkileşim parıltısı.
- **"E · Etkileş" boşta görünüyor:** çekimde oyuncu sabit, kamera kaydırılmıştı.
- **Ayna konuşmasında satır örtüşmesi** (`mirror_talk.gd:41-48`): dallı metin, kusur değil.
- `CODE_REVIEW.md` içindeki kod davranışı bulguları tekrar yazılmadı.

## Sınırlar
- **Denetlenmedi:** lanet kademeleri ve ölüm göstergeleri, savaş anları, bulmacaların çözülmüş durumları, hareket hâlinde titreme, gerçek telefon. Kapsam dışı: ara sahneler, jenerik, Noroi ve Shilda çizimleri.
- 31 odanın hepsi 720p'de (105 kare) çekilip incelendi. Telefon oranında 31 kare çekildi; tam boy bakılan 8 tanesi: ODA 07, 08, 19, 21, 23, 25, 26, 30.
- Çok uzun sahne metinlerinin bir kısmı 1500 karakterden sonra okunmadı.
- **Doğrulanmadı:** yazı boyutu ayarının diyalog gövdesine etkisi (kod ölçekliyor, karede fark görülmedi); başlıkta "Devam Et" seçiliyken "YENİ UYANIŞ" yazması; D1'deki sunağı yerleştiren kod.
- Kaynaklar: `docs/specs/ENEMY_LORE_ART_BIBLE.md`, sahne ve betik dosyaları, yukarıdaki kareler.
