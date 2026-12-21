# THE ROOM REMEMBERS · Bir ilk oyuncunun kaybolduğu yerler

**v1.21.2 · Godot 4.7.2 · 6 bölge · 37 ana oda + 10 yan oda · Bölüm I sonu görüldü**

Spoiler içerir. Bu değerlendirme istenen **47 odalı sürüme** ait. Teste ara verildiğinde çalışma alanı v1.22.0’a geçti. Önceki deneyimi onunla karıştırmamak için yeniden ölçümü v1.21.2’nin `fa46ba5` sürümünden geçici klasöre çıkardığım kopyada yaptım. Öneriler yeni sürümde hâlâ aynı sorunların olduğu iddiasını taşımıyor.

## 1. Oyuncu kararı

**Beni tutan şey ilk ölümümün işe yaraması. Beni kaybeden şey, hangi yazıyı atlarsam iki oda sonra kilitleneceğimi bilememem.**

| Başlık | /10 | Puanın nedeni |
|---|---:|---|
| Anlaşılırlık | 4 | Hedefi okuyabiliyorum. Ekrandaki karşılığını seçemiyorum. |
| İlk 10 dakika | 3 | Daha ilk kapıda başlığın tavsiyesi beni yanlış denemeye gönderiyor. |
| Etkileşim yoğunluğunun yönetimi | 2 | İlk üç odada kapılar dışında 27 hedef var. Hangisinin anahtar olduğunu okumadan kestiremiyorum. |
| Mekanik tutarlılığı | 5 | Bedenin kalıcılığı çok iyi. “Yankı” bazen tanık, bazen hareketimi tekrarlayan kopya. |
| Hikâye akışı | 6 | Saat kayışı, çiçekler ve son konuşma aklımda. Aradaki tarihleri dönüp birleştirdim. |
| Mobil ve görsel temizlik | 5 | Büyük siluetler güçlü. Küçük seçimler, üst üste etiketler ve çok işlevli tuşlar hassasiyet istiyor. |

**Oyuncu neden “hiçbir şey anlamadım” diyor?** İlk başta güzel bir fotoğrafı geçersem sadece hikâyeden bir şey kaçıracağımı düşünüyorum. Sonra balkondaki “Yankı”dan ana kapının hanesini öğreniyorum. Artık her fotoğraf, kâğıt ve diken olası bir anahtar. Günlükte cevabı aradığımda başka bir bulmacanın ilk adımını görebiliyorum. Bunun üzerine hepsini toplamaya başlıyorum. Shilda bana bir şey anlattığında artık onu dinlemek yerine cümlesinde sayı arıyorum. Oyunun en büyük kaybı bu.

**İlk düzeltme olarak** 01–05’te saati, bedeni, 314’ü ve silueti bırakırdım. Yan metnin ana kapının cevabını saklayabileceği beklentisini burada kırmak, sonraki odalarda her nesneyi yoklama ihtiyacını da azaltır.

### Ne kadarını gerçekten oynadım?

- Bu bir **yardımlı canlı oynanış testi**. İzole yeni kayıtla ana sahneyi Godot 4.7.2’de `--headless --fixed-fps 30 --path . -s /tmp/trr_playtest_astra/playthrough.gd` ile açtım. `TORIMON_FRESH=1`, `TORIMON_FORCE_TITLE=1` ve `TORIMON_TOUCH_UI=1` açıktı. `TORIMON_TEST` kullanılmadı. Başlığı, yeni oyun seçimini, giriş konuşmasını, 47 odayı ve finali çalıştırdım. Görsel notlar kesintiden önce incelediğim 47 canlı oda karesine dayanıyor. Kare numarası dosya sırası, oda numarası oyundaki kimliktir.
- Dokunmatik hareket girdisiyle x=150’den 225,6’ya yürüdüm. Sonrasında oyuncuyu nesne ve geçitlere konumlandırdım. Yakındaki hedefleri sorguladım, oyuncunun etkileşim yöntemiyle veya gerektiğinde doğrudan nesne üzerinden çalıştırdım. Bazı dizileri, tuş takımı kodlarını ve kadran hedeflerini canlı nesneden aldım. Bulmacaları yardımsız bulma süresini bu yöntemle ölçemem. Kesim ve savunmada doğrudan isabet çağrıları da kullandım. İlk üç konuşma seçiminde ilk yanıtı verdim.
- Kesinti öncesi turda ve son tekrarda ilk doğuş, 57 kapı geçişi ve 5 hızlı seyahatle 63 ziyaret gerçekleşti. Son turda doğrudan oda yükleme veya kilitleri elle “tamamlandı” diye işaretleme gerekmedi. Ön denemelerde 19, 26, 27 ve 34’ü bu yardımla aşmıştım. İlk üçünde açık geçitten adım adım geçmek, 34’te bağları kestikten sonra bekleyip kayda tekrar dokunmak sorunu giderdi. 09’da ikinci çarpışma konum ve zamanlamaya hassastı. 33’te yankı plakayı tuttu, daha sonraki bir örnekte engel kapalı görünüyordu. Konumlandırma engellerin ötesine geçebildiği için bütün geçitlerin elle geçilebilirliği kanıtlanmış sayılmaz.
- Son tekrarda **492 kayıtlı hedef seçimi (tekrarlar dahil), 108 çözüm sinyali, 93 defter örneği**, beş bölge anısı, sekiz köşe kaydı ve altı başarılı yan sınav kaydettim. Dört hedefte yakınlık listesini atlayıp yöntemi doğrudan çağırdım (Page2, Page3, MirrorLever_1, Keeper). İkinci diken dokunuşlarını da doğrudan verdim. Dokuz yankı plakası konumla çalışıyor. Oda ve düğüm adına göre plakalar dışındaki 299 kapı dışı nesnenin hepsini en az bir kez denedim. Bu sayı her birinin ilk seferde istenen sonucu ürettiği anlamına gelmiyor.
- Ana turdaki 57 kapı ucuna ek olarak, ayrı bir yeni kayıtta oda yükleyerek geri kalan 37 ucu denedim. 35’i geçirdi. 02A ↔ 09 kestirmesi duvar yıkılmadan iki yönde de reddedildi. Bir yönde “Taş yığını yolu kapatmış. Öbür taraftan yıkılmalı.”, diğerinde “Mahzen yolu taşla kapalı. Çatlak duvarı yıkmalıyım.” mesajını aldım. Böylece 94 ucun tamamı denendi.
- 29’daki köprü dikeni sırasında fizik sorgusu devam ederken durum değiştirme hataları aldım. Bazı ara denemeler geçici test betiğinde geçersiz nesneye erişim sırasında kesildi. Bunları oyuncuda tekrarlanan kilitlenme olarak sınıflandırmadım. Gerçek telefon, yardım almadan oynama, tüm cevap dalları ve tüm ruhların kurtarıldığı final test edilmedi. Süreler tahmini. Görev tanımı karakter adlarını ve bazı beklentileri zaten verdi. Hikâye notu tasarım, referans, ilerleme veya başka test belgelerine bakmadan çıkarıldı.

## 2. İlk 10 dakika ve Uyanış’ın sonu

**0–1 dk · Başlık.** “Sen unutursun. Oda hatırlar.” yeterli. Beş menü düğmesinin ardından Yeni Oyun’da hareketli çubuk, sabit çubuk veya oklar arasında karar veriyorum. Yukarı iterek zıplama seçeneği, geri ve kaydedip başlama da var. Henüz zıplamanın ne kadar hassas olması gerektiğini bilmiyorum. Varsayılanla başlat, ilk zıplamanın ardından değiştirmeyi teklif et.

“Gözlerin açılıyor; saat durmuş. Biri nefesini tutmuş.” ve “Bu oda seni tanıyor. Sen onu tanımıyorsun.” iyi bir açılış. Ardından “Burası neresi, neden uyanamıyorum?” geliyor. İlk sessizliği uzatır, son açıklamayı keserdim. Normal yeni oyunda göz açışı 2,2 sn, devamda 0,9 sn. Başlık normalde headless veya taze test akışında atlanabildiğinden görünmesini zorladım. `scripts/main.gd` headless, test veya smoke modunda perdeyi yaklaşık 0,05 sn’ye indiriyor. Normal intro temposunu bu hızda ölçmedim.

**1–4 dk · 01.** Başlık “Saatine bak, plakaya bas, ilerle.” diyor. Saat x236’da. Yanında x300’de “Mumlar” diye bir hedef daha saatten bahsediyor. Saat 03.14. İki plaka da canlı oyuncuyu kabul etmiyor. Biri x720’de beden, diğeri x880’de taş bekliyor. Diken x769, taş x800. İlk dokunuş uyarı, ikincisi ölüm. Yeniden kalkınca “Bedenin hâlâ yerde. Onu kapıyı açmak için kullan.” cümlesi ilk kez işime yarıyor. **İlk bırakma noktası**, yönergeye uyup plakada durduğumda sonuç alamamak. “Saati incele” ile başla. Sonra karakterin gölgesi plakada kalsın, gerçek beden gerektiğini bir kez göster.

**4–7 dk · 02.** Çatlak ayna seyahati anlatıyor. Hedefte mercek var. x300’deki Telescope mekânı anlatıyor, x390’daki BalconyTelescope “Yankı” adı altında 7’yi veriyor. x445’te fotoğraf var. Birini okuyunca diğerini tekrar sanıp geçmek doğal. Aynı sırada beden artık basamak. **İkinci bırakma noktası**, dürbünü okuduğumu sanarak balkondan ayrılmak ve sonradan rakam için geri gönderilmek.

**7–10 dk · 02A’ya saparsam.** Soldan sağa Aralık, Mart ve Haziran sayfaları var. Tarih sırası yürüyüş sıramla tutmuyor. Sayfaları dizince 2, yataktan 5 geliyor. x780’deki ses ile x810’daki yatak anısı birbirine çok yakın. Daha görmediğim bir kilide sayı biriktiriyorum. HUD “Mührün hanelerini topladın; Mühürlü Eşik'e dön.” dediğinde henüz 04’e hiç gitmemiştim. **Üçüncü bırakma noktası**, karşımda kilitli kestirme varken “dön” komutunun hangi kapıyı kastettiğini bilememek.

**Bölgenin devamı · 03 → 04 → 05 → 05A.** 02A’dan 02 ve 01 üzerinden geri geldim. Saatin 3–1–4 halkalarına dönüşmesi iyi bir ödül. Sonraki kapı 7–2–5 istiyor. Günlükte ilk yardımın “Kapı bir beden ağırlığı istiyor.” olması beni yanlış işe yönlendiriyor. Kodu girince geçiş açıldı, niş “Mühür zaten açık.” dedi. Çıkış öncesi örnekte hedef hâlâ eski işi gösteriyordu. 05’te gölge, defter, konuşma, üç ikili seçim, üç parçayı önce okuma sonra sıraya koyma ve bir yan kapı var. 05A’yı seçersem hareket kaydını ve çan dizisini de öğreniyorum. **Son bırakma noktası**, daha yeni öğrendiğim çan sırasının yan sınavda değişmesi.

**Yük hesabı.** Mahzene kadar 12 kavram sayıyorum — saat ipucu, çift dokunuşlu diken, yeniden doğuş, kalıcı beden, taş itme, iki tip plaka, beden basamağı, ayna seyahati, yarım kayıt eşleme, üç hane toplama, tarih sıralama ve yatakta beden bırakma. Bu sayım rotaya bağlı. Ayrıca ilk defterde iki sayaç (“Mühür: ?-?-?” ve “Parçalanmış Ruhlar 0/9”), oyunda hareket, zıplama, saldırı, nesneye dokunma ve defter olmak üzere beş temel kontrol, defterde dört sekme var. Bunlar aynı anda görünmüyor. İlk üç odada 34, 05 sonuna dek altı odada 56, çanlarla 67 etkileşim noktası birikiyor. Kapıları çıkarınca 27, 42, 52. Defter 01’de 1/0/2 satırdan 05 sonunda 2/4/18’e geliyor.

## 3. Altı bölge ve 47 oda için karar günlüğü

**Z** odanın amaçlanan yerel çözümünde kullandığım nesneler ve çözümü öğreten ipuçları. **O** isteğe bağlı öykü, koleksiyon, kurtarma, yan sınav, alternatif veya yardımcı işlev. **K** kapı uçları. Örneğin 02A’da beş Z olması, kodu bilen oyuncunun odaya girmesi şart demek değil. Z bir rota sınıflaması. Motorun zorunlu bayrağını veya asgari tuş sayısını ifade etmiyor. Dokunmadan geçilen alanlar ve kesilen bağlar sayının dışında. Netlikte 1 yanlış yola girdim, 3 yardımla anladım, 5 ilk bakışta anladım. KES odayı ayrı sınav olarak kaldırmak anlamında.

### Uyanış

İlk kapı çok pahalı bir ders. Bedenin kaldığını anlayınca oyuna bağlandım. Hemen sonra sıradaki kilit için hangi yazıyı okumam gerektiğini tahmin etmeye başladım.

| Oda | Yol | Toplam · Z / O / K | Mekanik | Netlik /5 | Sürtünme | Karar |
|---|---|---:|---|:---:|---|---|
| 01 Uyanış | Ana | **9** · 3 / 3 / 3 | Saat, beden, taş | 2 | Plakaya basma önerisi çalışmıyor, saatin hemen yanında ikinci bir saat açıklaması var. | SADELEŞTİR — Saati ve tek beden plakasını bırak. Taşı 07’ye taşı. |
| 02 Gözlem Balkonu | Ana | **11** · 3 / 6 / 2 | Basamak, mercek 7 | 2 | “Mercek” ararken “Gözlem Balkonu” ve “Yankı” buldum. Önemli rakam ikincisinde. | SADELEŞTİR — Dürbünü tek hedef yap, 7’yi otomatik işle. |
| 02A İlk Bedenler Mahzeni | Yan | **14** · 5 / 7 / 2 | Tarihler, yatak, 2 ve 5 | 1 | Yan oda iki ana hane veriyor. Yatakta “Yankı” ile “Anı Yankısı” ayrı hedef. | BİRLEŞTİR — Yatağı 02’nin sonuna al, sayfaları tek isteğe bağlı deftere topla. |
| 03 Kırık Geçit | Ana | **8** · 4 / 2 / 2 | 314, basamak | 3 | Saatin dönüşü güzel. Tam öğrendiğim sayı sonraki mühürde geçmiyor. | KORU — Üç halka açılınca saatin üstünü çizerek bu işi kapat. |
| 04 Mühürlü Eşik | Ana | **6** · 1 / 3 / 2 | 725, yan ağırlıklar | 1 | Kapıya kod yeterken Günlük ilk olarak beden ağırlığını anlatıyor. | BİRLEŞTİR — 03’te tek kilit. Nişi otomatik ipucu yap. |
| 05 Nöbet Odası | Ana | **8** · 1 / 4 / 3 | Siluet, iz, anı | 2 | Siluet üstünde Çanlar kapısı, konuşmanın yanında üç fiş var. İzi okumakla izlemek farklı. | SADELEŞTİR — Konuşma sonrası doğru gölgeyi kesintisiz kapıya yürüt. |
| 05A Sessiz Çanlar | Yan | **11** · 6 / 4 / 1 | Üç plaka ve çan | 1 | Gün–Yas–Gece’nin hemen ardından Gece–Gün–Yas isteniyor. | KES — Çanı kısa bir ödül sahnesine çevir. |

### Çürüme Bahçesi

Sera sözsüz bir cevap verdi. Gölge nereye diz çöktüyse oraya baktım. Aynı kırmızının zehir, çözüm ve süs olması Çatlak Duvar’da pahalıya mal oldu.

| Oda | Yol | Toplam · Z / O / K | Mekanik | Netlik /5 | Sürtünme | Karar |
|---|---|---:|---|:---:|---|---|
| 06 Sarmaşık Yolu | Ana | **10** · 2 / 5 / 3 | Çiçek, beden, kol | 2 | Hedef çiçek ve beden derken etiket “Lanet İzi”. Elde çiçek olduğunu takip etmek zor. | SADELEŞTİR — Dikende çiçeği otomatik kullan, kökü yanarken göster. |
| 06A Kemik Mahzeni | Yan | **11** · 5 / 5 / 1 | Işık, üç simge, 586 | 2 | Karanlık, kayıtlar ve kod aynı anda görüş istiyor. | KORU — Bir çiçekle üç işaret yansın. Kodu odada göster. |
| 07 Ağırlık Salonu | Ana | **6** · 2 / 1 / 3 | İki ağırlık, sıfırlama | 4 | Düzen okunuyor. İlk seçilen “Kol”un neyi sıfırladığı belirsiz. | KORU — “Taşı başa al” yaz, ilk taş eğitimini buraya koy. |
| 07A Sarnıç | Yan | **12** · 7 / 4 / 1 | Su, vana, üç sayfa | 2 | Girişte eski fotoğrafla diken seçimi yapıyorum. Vana ve sayfa aynı x’te. | SADELEŞTİR — Bir vana, iki seviye, tek okunur sayfa. |
| 08 Sera | Ana | **9** · 1 / 6 / 2 | Siluet, orta saksı | 4 | Diz çöküşü iyi bir ipucu. İlk bakışta çiçek daha baskın. | KORU — Gölge durunca yalnız seçtiği saksı titreşsin. |
| 09 Çatlak Duvar | Ana | **7** · 1 / 3 / 3 | Bulut, takip, çarpma | 2 | Sis kaçarken okumam gereken kırık duvarı saklıyor. Çıkış ve kestirme aynı olaya bağlı. | SADELEŞTİR — Bir çarpma göster, kovalamacayı sonra başlat. |
| 10 Solmuş Bahçe | Ana | **13** · 5 / 5 / 3 | Çiçek 729, güven | 1 | Konuşmak istediğim kişi, diken ve çiçek aynı bölgede. İsim açıklanırken seçim listesi açılıyor. | SADELEŞTİR — Önce Shilda ile konuş, sonra tek çiçek zinciri. |
| 10A Kök Damarları | Yan | **13** · 8 / 4 / 1 | Su, taş, üç plaka, sıra | 1 | Bir yan odada önceki üç odanın ödevleri tekrar ediliyor. | BİRLEŞTİR — Su–kök–çiçek fikrini 07A’nın ödülü yap. |

### Hafıza Kütüphanesi

Kayıtlar beni gerçeğe yaklaştırdı. Her kaydın ezber sınavına dönüşmesi tempoyu kesti. En iyi bağlantı saatler, en kolay kesinti ikinci raf dizisi.

| Oda | Yol | Toplam · Z / O / K | Mekanik | Netlik /5 | Sürtünme | Karar |
|---|---|---:|---|:---:|---|---|
| 11 Hafıza Kütüphanesi | Ana | **13** · 5 / 6 / 2 | Arşivci, kart, raf | 2 | Girişte kayıt, ruh sayacı, ayna ve raf var. Arşivciyi ararken “Anı” görüyorum. | SADELEŞTİR — Arşivci A’yı versin, tek raf grubu kalsın. |
| 12 Üç Tanık | Ana | **10** · 7 / 1 / 2 | Üç tanık, beden, kayıt, 251 | 1 | Üç sözel tanığı dinledim. Kilit bir de eşzamanlı fiziksel tanık istiyor. | SADELEŞTİR — Burada yalnız üç ses kalsın. |
| 13 Saatler Odası | Ana | **12** · 5 / 5 / 2 | İki yıl, üç kadran 396 | 2 | Saatlerle aynı zeminde üç bağımsız anı daha var. 12’den tek tek çevirmek uzun. | KORU — Yılları kadranların üstüne taşı, iki yönlü seçim ver. |
| 14 Unutulmuş Sayfa | Ana | **3** · 1 / 0 / 2 | Kart sıralama | 4 | Tek odak çok rahat. Talimat yanıtı söylüyor, kartlar da numaralı. | BİRLEŞTİR — 13 sonunda kartlar kendiliğinden tarih sırasına girsin. |
| 15 Üst Raflar | Ana | **9** · 3 / 3 / 3 | Kitaplar, açılan tahta | 3 | Daha yeni benzer rafları başka sırayla kullandım. Arşivci ile Ses aynı seçicide. | BİRLEŞTİR — 11’in üst katı yap, yalnız geçişi bırak. |
| 15A Kayıt Mahzeni | Yan | **14** · 9 / 4 / 1 | Ağırlık, 4/11/7, raf | 1 | Ay sayısı, raf sırası ve süreli yeni sıra birbirine karışıyor. | KES — Kaydı 13’e al, ikinci kadran setini kaldır. |
| 16 Yasak Kanat | Ana | **9** · 2 / 5 / 2 | Ruh Kesimi, iki mühür, parça | 3 | Yeni güç, parça ve dönüşteki ayraç aynı hedef mi bilemedim. | KORU — Bir eğitim mührü, ötesinde net parça ödülü. |
| 17 Okuma Hücresi | Ana | **7** · 1 / 4 / 2 | Kabin ve çentikler | 4 | Küçük ve somut bir hedef. İlk baştaki yığın burada yok. | KORU — Çentiği kesimden hemen sonra okut. |

### Kara Deney Mahzeni

Paltonun cebindeki kayış yüzünden ekrana tekrar baktım. Bu kadar kişisel bir bulgunun hemen ardından ağırlık, kayıt süresi ve kod geliyor.

| Oda | Yol | Toplam · Z / O / K | Mekanik | Netlik /5 | Sürtünme | Karar |
|---|---|---:|---|:---:|---|---|
| 18 Gözlem Hücreleri | Ana | **14** · 4 / 8 / 2 | A/B kapıları, 41, C | 2 | C de zorunlu sanılıyor. Denek kimliğinin en açık kaydı ise C’de. | SADELEŞTİR — A+B tek kapı, C’nin kimlik satırı ana kayda. |
| 19 Kabul Odası | Ana | **8** · 3 / 3 / 2 | Kabul, iki taş, 8 | 3 | Paltodaki kayış benim için teraziden önemli. İki iş birbirini kesiyor. | SADELEŞTİR — Kayıt ve palto birlikte, tartı yan görev. |
| 20 Yankı Devresi | Ana | **9** · 3 / 3 / 3 | Kayıt, plaka, kol | 2 | İlk seçicide iki aynı başlıklı anı var, asıl hareketli kopya geride kalıyor. | KORU — Yalnız sunak, plaka ve kol. İlk oynatmayı risksiz yaptır. |
| 20A İkiz Laboratuvarı | Yan | **11** · 6 / 4 / 1 | Tartı, kesim, sıra | 1 | Tartı ve kayıt tekrar ediyor. İşlem sırası sınavda tekrar değişiyor. | KES — Ek dosyayı Kabul Odası’na bağla. |
| 21 Yetki Masası | Ana | **4** · 2 / 0 / 2 | Masa ve 418 | 3 | İki gerçek odak iyi. Kodun kaynakları arada devreye girince unutuluyor. | KORU — A, B ve kabul şeridini yan yana göster. |
| 22 Karantina Mahzeni | Ana | **5** · 1 / 2 / 2 | Sis ve kaset | 2 | HUD güvenli koridor diyor. Kilit ayrıca raftaki kaseti bekliyor. | BİRLEŞTİR — Sis aşılınca kaset kendiliğinden çalsın. |
| 23 Ruh Damarları Kanalı | Ana | **4** · 1 / 1 / 2 | Üç damarı kes | 3 | Yalın oda. Ama orta–sol–sağ sırasını tutarken diğer mühür cazip. | KORU — Yeni hedefi önceki damar söndüğünde aydınlat. |
| 24 Gözlem Camı | Ana | **9** · 3 / 4 / 2 | Plaka, kol, gözlem | 2 | Kendi kopyamı oynattıktan sonra başka birini izlemeye geçmem gerekiyor. | BİRLEŞTİR — 20’nin açtığı projektör doğrudan oynasın. |

### Aynalar Salonu

Yansımamın ters yürümesi anlamlı. Parmağımın ve kopyanın ters çalışmasını arka arkaya öğrenmek zor. 1927’de dokunamamak ise hikâyeyle uyumlu.

| Oda | Yol | Toplam · Z / O / K | Mekanik | Netlik /5 | Sürtünme | Karar |
|---|---|---:|---|:---:|---|---|
| 25 Ayna Geçidi | Ana | **4** · 0 / 2 / 2 | Yön tersleme, şerit | 3 | Hedef net. Ters yön, önceki odadan taşıdığım hareket alışkanlığını bozuyor. | KORU — İlk tersliği güvenli zeminde kopyada göster. |
| 26 İki Yankı | Ana | **10** · 5 / 3 / 2 | Ters kopya, ağırlık, kol | 1 | Önce kendi yönüm, şimdi kopyanın yönü ters. Kimin hangi kola gideceği belirsiz. | SADELEŞTİR — Oyuncu normal yürüsün, tek aynalı plaka kalsın. |
| 27 Bedenler Galerisi | Ana | **6** · 1 / 3 / 2 | Taş, kesim, beden sayısı | 2 | Kendi ölüm sayımı gördüğüm anda aynı taşı ters tarafa sürmem gerekiyor. | BİRLEŞTİR — Sayacı 28’de yüzleşmenin parçası yap. |
| 28 Kırılmayan Ayna | Ana | **4** · 2 / 0 / 2 | Alçak–yüksek–alçak | 3 | Yolu bir kopyanın geçmesi gerektiği hedefte yok. Konuşma güçlü. | KORU — Üç durağı kopyanın rengiyle işaretle. |
| 29 Yansıma Labirenti | Ana | **7** · 1 / 3 / 3 | Sahte zemin, köprü | 3 | Beden köprüsü iyi bir dönüş. Girişte Shilda, ayna ve yan salon yarışıyor. | KORU — Yan kapıyı geçiş tamamlanana kadar söndür. |
| 29A Ters Salon | Yan | **9** · 4 / 4 / 1 | Ters iz ve ayna sırası | 1 | Aynı yol tersten, üstüne ikinci bir sıra ve süre. | KES — Farklı yansımayı 28’de kısa ek sahne yap. |
| 30 Ayna Tapınağı | Ana | **7** · 2 / 3 / 2 | Atılma, perde, parça | 3 | Mor güçle “Yankıyı dinle” aynı listede. Üç perde ilk denemeyi uzatıyor. | SADELEŞTİR — Bir perde, karşıda ikinci parça. |
| 31 1927 Gecesi | Ana | **5** · 1 / 2 / 2 | 1927’yi izle ve dinle | 3 | “Kendi kendine” deniyor. Yardım ise her durakta yakında bekle diyor. | KORU — Durakları otomatik oynat, sonda tek hatıra bırak. |

### Hafıza Çekirdeği ve final

Üç bağı kesmek ve birlikte çıkmaya çalışmak çok güçlü. Son üç odanın her biri ayrı kapanış gibi. Kristale yeniden dokunma gereği duygusal anı böldü.

| Oda | Yol | Toplam · Z / O / K | Mekanik | Netlik /5 | Sürtünme | Karar |
|---|---|---:|---|:---:|---|---|
| 32 Son Eşik | Ana | **7** · 2 / 3 / 2 | Bulut ve iki beden | 3 | Hedef somut. Yeni bilgi yok, aynı işlemi iki kez yapıyorum. | BİRLEŞTİR — İlk bedeni önceki ölümlerimden hazır getir. |
| 33 Son Merdiven | Ana | **6** · 3 / 1 / 2 | Kesim, atılma, yankı | 2 | İki yetenek ve kayıt art arda. Son basamak ayrıca dinlenmeli. | SADELEŞTİR — Tek birleşik sınama, otomatik son konuşma. |
| 34 Mühür Odası | Ana | **5** · 1 / 2 / 2 | Üç bağ, kayıt | 3 | HUD üç bağ diyor. En yakındaki “Sessiz Mühür” onlara benziyor. | KORU — Üç bağ tek silsile, yardımcı mühür uzakta. |
| 35 Hafıza Kasası | Ana | **9** · 3 / 3 / 3 | Yıllar, son sütun | 4 | Kronoloji ilk kez bir bakışta okunabiliyor. Yan kapı doğuşa çok yakın. | KORU — Yıl çizelgesini 13’ten itibaren göster. |
| 35A Son Kayıt | Yan | **11** · 6 / 4 / 1 | Dört koşul, veda, sınav | 1 | Finalden önce tekrar beden, kesim, atılış, kayıt ve iki ayrı sıra. | KES — Açık dosya satırını 35’e al. |
| 36 Çiçek Bahçesi | Ana | **8** · 3 / 3 / 2 | Perde, çiçek 412 | 2 | Duygusal konuşmanın ortasında yeni bir sayı ezberledim. | BİRLEŞTİR — Çiçekler kendiliğinden Shilda’ya dönsün. |
| 37 Çekirdek | Ana | **3** · 2 / 0 / 1 | Kayıt, savunma, kristal | 2 | Önce plakayı tutuyorum, sonra kristali koruyorum, bir daha dokunmam gerek. | SADELEŞTİR — Tek kısa savunma, sonra otomatik final. |

### Uyanış’a son dönüş

01A’yı başta kilitli gördüm. Dönüşü 36’dan sonra, 37’ye girmeden yaptım. Bu yüzden deneyim günlüğünde en sonda yer alıyor.

| Oda | Yol | Toplam · Z / O / K | Mekanik | Netlik /5 | Sürtünme | Karar |
|---|---|---:|---|:---:|---|---|
| 01A S.'nin Odası | Yan | **12** · 8 / 3 / 1 | 8 kayıt, 4 koşul, 5 sayfa | 1 | En çok araştıran kişiye yine bir giriş sınavı veriliyor. | SADELEŞTİR — Sekizinci kayıtta kapıyı aç, defteri doğrudan okut. |

### Nerede geri dönmek istedim, nerede mecbur hissettim?

- **01 → 02 → 02A → 02 → 01 → 03 → 04.** Oyun 02’yi ana, 02A’yı yan sayıyor. İkisi de aynı sapakta. Mührü kendim çözmek istersem 7 için mercek, 2 için sayfalar, 5 için yatak gerekli. Yardımın üçüncü basamağı 725’i doğrudan söyleyebiliyor. Bu, araştırmayı atlamayı okumaktan daha güvenilir kılıyor. 09’dan 02A’ya kestirme ikinci darbeyle açıldığında o şifreyi çoktan kullanmıştım.
- **11 → 12 → 13 → 14 → 15.** Fiziksel dönüş gerekmese de aynı bilgiyi tekrar aradım. Raf sırası, üç tanığın 251’i, iki yıl ve cep saatinden 396, numaralı kart, tekrar raf sırası. 16’da taşınabilir mühür parçasına gelene kadar hangisinin daha sonra lazım olacağını bilmiyordum. 13’teki saat fikrini saklardım.
- **18 → 19 → 20 → 21.** A’dan 4, B’den 1, kabulden 8. Aralarına terazi ve kayıt bulmacası giriyor. 21’e vardığımda elimde dosyanın adı yerine 418 var. Kod isterken kapının üstüne A, B ve Kabul satırlarını iliştir. 18’de B’yi okuyunca `experiment_cells_seen` geldi. C’ye dönmezsem en önemli kimlik bağlantısı kayboluyor.
- **16 + 30 → 32.** İki mühür parçası iyi bir uzun hedef. İkincisini alırken ilk parçanın simgesi de yarısını doldursun. Yakınlarda gördüğüm Sessiz Mühür, kesilen ruh mührü ve toplanan parçanın aynı işi yaptığını sanıyorum.
- **36 → 11 → 16 → 18 → 01 → 01A → 01 → 36 → 37.** S.’nin odası için yaptığım dönüş. Beş hızlı seyahat, arada iki gerçek kapı, sonra finale giriş. Önceki bir denemede sekiz kayıttan beşi tamdı. 02, 02A, 06A, 07A, 11, 16, 18 ve 24’teki ikişer parçayı birleştirmek ve 30’daki atılmayı edinmek gerekiyor. Sonra içeride beden, mühür, kayıt, geçiş ve beş sayfa daha var. Kapı arkasında Shilda’nın kendi odası olduğunu öğrenmek dönüşe değdi. Defteri açmak için tekrar sınava girmek değmedi. Haritada eksik yarıları göster, sekizinci kayıtta hatıraya doğrudan geçiş aç.

### 37 · Savunmadan sonra

Plakaya kopyamı bıraktım. Kristali etkinleştirince iki yandan üç dalga geldi. Yardım beş darbelik dayanma payı veriyor. `core_entry_echo` ve `core_defense` çözüm sinyallerinin ardından Shilda “Kristal sustu. Şimdi dokun, mührü birlikte kıralım.” dedi. Tekrar dokununca `final_sequence` başladı. Bütün ruhları getirmediğimi duydum. X’in “Sessizlik veriydi. Siz, sonuç.” cümlesi, kıymık ve ayrılık art arda geldi. Noroi’nin “Kalkıyorum. Onu bulacağım.” kararıyla **BÖLÜM I SONU** ekranını gördüm. İlk turdaki jenerik sonrası “Ama oda hâlâ uyanık.” ve Bölüm II duyurusu güzel bir son vuruş. En iyi final eylemi Shilda’yla birlikte mühre uzanmak. Savunmayı kısaltıp o anı tek bir açık “Shilda’nın elini tut” seçimine bağlardım.

## 4. Kalabalık nereden geliyor?

Oda etkinleşince altındaki `on_interact` sunan dünyaya yerleştirilmiş düğümleri saydım. 47 oda için **402 nokta = 154 yerel çözüm + 154 ek hedef + 94 kapı ucu**. 37 ana odada 284 noktanın 201’i kapı dışı. 10 yan odada 118’in 107’si kapı dışı. Bu, ana odada ortalama **5,4**, yan odada **10,7** işaret demek. Biraz hikâye okumaya sapınca neredeyse iki kat iş çıkıyor. Kapılar hariç **308’in 141’i** anlatı noktası veya sıra adımı. Metinle sıra sınavının ortak payı %45,8.

| İşlev | Canlı türler ve adetleri | Toplam |
|---|---|---:|
| Ulaşım | `room_transition` 92, `gated_room_transition` 2 | 94 |
| İnceleme ve anlatı | `lore_point` 82, `story_beat` 10, `npc_actor` 4 | 96 |
| Sıralama | `sequence_step` 59, `ordered_relic` 9 | 68 |
| Beden ve ışık | `blood_thorn` 31, `flower_source` 3 | 34 |
| Kayıt parçaları | `nook_record` 16 (8 çift), `page_pickup` 3, `evidence_card` 2 | 21 |
| Yankı | `echo_altar` 13, `echo_switch` 12 (9 plaka, 3 kol), `echo_trial` 6, `echo_interactable` 4, `echo_point` 3 | 38 |
| Mühür ve kod | `memory_seal_point` 12, `code_seal_base` 2, `memory_seal` 1, `awakening_seal_echo_recall` 1, `experiment_authority_seal` 1 | 17 |
| Fiziksel kumandalar | `weight_stone` 6, `valve` 6, Dial 6, MirrorLever 1, `vine_puzzle_lever` 1, `reset_lever` 1 | 21 |
| Seyahat ve yetenek | `cracked_mirror` 5, `ability_pickup` 4 | 9 |
| Tekil | `pocket_watch_inspect`, `decay_flower_evidence`, `shilda_garden_trust`, `core_crystal` birer tane | 4 |

Sayfa gibi görünenlerin hepsi aynı türde değil. Çan, taç, raf, tarihli kâğıt ve ayna sıraları 59 adımın içinde. Tabloya ikinci kez eklemedim. Sabit ana sahnedeki Keeper, yeni doğan bedenler, düşmanlar ve menü düğmeleri hariç. Görünmeyen yansıma kolu ve ayağımı bekleyen yankı plakaları gibi yöntem sunmasına rağmen doğrudan seçemediğim örnekler dahil. Dolayısıyla **402 ayrı tıklama gerekmiyor**. Bir kadranı ise defalarca seçiyorum.

Ayrıca 34 normal basınç plakası, 21 geçit engeli, 16 kesilebilir ruh mührü, 13 sıra tapınağı, 5 anı tapınağı ve S.’nin 1 özel tapınağı, 7 gizli işaret, 6 lanet bariyeri, 3 bulut, 2 yön tersleme alanı, 2 yol taklitçisi, 2 kadran denetleyicisi, 1 gözlem yankısı saydım. Dört `memory_hazard` bir halka ve üç zemin tehlikesi. Bunlar ayrı bir çevre sayımı. Aynı bulmacanın düğmesini, yöneticisini ve sonucunu toplamak yükü yapay biçimde şişirir.

### En dolu on oda

Toplam uç sayısına göre. Son sırada 02, 05A, 06A, 20A ve 35A on birer hedefle eşit. En erken karşılaşılan 02’yi aldım. Kareler tüm odanın tek seferde görüldüğü panoramalar değil. Aşağıda her satırda o kamera konumunda gözüme ilk ilişen şeyi yazdım.

| Oda · PNG sıra no. | Tümü / kapı dışı | Karede gözümü ne aldı? | İlk budama |
|---|---:|---|---|
| 02A · 03 | 14 / 12 | “Sayfa: 2 Aralık 1927” ve “Kaydı dinle” seçimi. Kitap, fotoğraf, hayalet, kırmızı diken ve mühür bir şerit. | Sayfaları bir defterde aç. Yatağın yanında ikinci ses olmasın. |
| 15A · 43 | 14 / 13 | Sunak ve yine fotoğrafla diken. İçeride sınav ile Dial2 aynı seçime giriyor. | Saat mekanizmasını 13’te bitir. Dosyayı ödül yap. |
| 18 · 21 | 14 / 12 | Kapılar, portre, şişeler, ayna ve parçalar aynı hizada. İlk dikkatimi Sessiz Mühür aldı. | A ve B tek kayıt bankosu, C açık bir anı olsun. |
| 10 · 11 | 13 / 10 | İki kapı adı, mühür, mor ayna, resim, diken ve Shilda. İnsanı arıyorum. | Konuşma bitene dek çevredeki etiketleri kapat. |
| 10A · 42 | 13 / 12 | Fotoğraf ve diken önde. Sağdaki suyla ne yapacağım kadrajın dışında. | 07A’ya tek kök animasyonu olarak kat. |
| 11 · 14 | 13 / 11 | Yerel 0/2, genel 0/9, ayna, kurt, fotoğraf, kişi, mühür ve kitap. | İlk karede Arşivci ve boş rafı bırak. Sayaçlar deftere. |
| 07A · 13 | 12 / 11 | “Kan Dikeni / Eski Fotoğraf” seçimi var. Suyu göremeden karar veriyorum. Vana C (640,288) ve ilk sayfa (640,322) yalnız 34 birim aralıklı. | Suyu ve vanayı aynı kadraja al. Sayfayı vana kapanınca ver. |
| 13 · 16 | 12 / 10 | Parlak saat halkası doğru odağı kuruyor. Ayak hizasındaki küçük taşlar dikkati geri çekiyor. | Anıları saatlerin içine yerleştir, tek panelde göster. |
| 01A · 47 | 12 / 11 | Özel bir karakter odasında yine eski fotoğrafla tehlike arasında seçim var. | İlk dokunuş defteri açsın. Diken ve sınama kalksın. |
| 02 · 02 | 11 / 9 | Çatlak Ayna rozeti karakteri örtüyor. Altta ayna ve kayıt seçimi var. Dürbünün önemi belli olmuyor. | Seyahati geciktir, merceğe tek bir yön oku ver. |

### Işık ve mobil kadraj

`InteractGlow` sayısı aktif oda örneklerinde toplam **394**. Bu sayı aynı anda görünen ışık sayısı değil. Renkler değişse de yerden yükselen parlaklık ve alt seçim etiketi hem vazgeçilebilir yazıya hem çıkış için gereken nesneye aynı soruyu sorduruyor. “Atlayabilir miyim?” sorusunu bir kez yanlış yanıtlarsam her odada soldan sağa taramaya başlıyorum. Sarnıçta suya bakmam gerekirken eski fotoğrafı denemem böyle açıklanıyor.

- **01–06.** İlk karede üç kalp, başlık, defter, iki satır hedef ve ortada sessiz bir karanlık var. Mumlar atmosferi taşıyor. Sonraki girişlerde bölge yazısı oda satırını tekrarlıyor. 04’te boşluk ferah ama yarık sağda kalıyor. 05’te iki satır hedef ve mühür bilgisi yarışıyor. 06’da gölgeye bakmam gerekirken parçanın etiketi ve iki kapı öne çıkıyor.
- **07–23.** 07’de “Lanet İzi” çiçek dersini, 09’da parlak cam yazıyı, 10’da sis zamanlamayı bastırıyor. 12’de karanlıkta seçim listesi baskın. 15’te üç tanıkla sunak aynı yankı ailesi gibi görünüyor. 17’de boş yuva tertemiz bir odak. 19’da yeni kesim kırmızı mühürle yarışıyor. 23’te “Kırık Anı Parçası · oku II/I” ile sunağın “E kaydet”i benden farklı işler bekliyor.
- **28–40.** 28’de yön yazısının gerisindeki parıltı küçük kırmızı tehlikelerden kuvvetli. 29’da sunak, noktalar ve eksen ilişkisi ilk bakışta okunmuyor. 32’de Shilda ve yan geçit, 33’te atılma ile dinleme aynı bakış alanında. 34’ün boşluğu yerinde, açık gri siluet kaybolabiliyor. 35’te ön mühür, Shilda, bulut ve tutulma üst üste. 40’ta tutulma harika. Alttaki kayıt çağrısı hâlâ kristalle yarışıyor. 41–47’de tanıdık fotoğraf ve diken seçimi tekrar ediyor, 46’da kilitli sınavın yazısı da ekleniyor.
- E/WASD yazılı görüntülerden gerçek telefonun okunurluğuna puan biçmek mümkün değil. Dar kadraja küçülttüğümde özellikle ayak hizasındaki işaretleri ayırmak zorlaştı. **Tek parlak ana hedef**, isteğe bağlı nesnede yalnız yaklaşınca ince çerçeve, bitende kalıcı sönme, tehlikede ayrı şekil öneriyorum. Odada görüş dışında kalan hedefe yalnız ekran kenarında bir işaret yeter.

## 5. Mekanikleri oyuncunun fiilleriyle ayırmak

**Odayı gözle → tek bir hareket planla → bedenini veya kaydını geride bırak → değişen odadan geç → bir anıyı anla.** Bir kapıyı açtığımda bir insan hakkında bir şey öğrenmek istiyorum. En iyi örnek, geride bıraktığım bedenleri bir başkasının saydığını fark etmem. En zayıfı, ödül olarak aynı nesneleri farklı sırada seçmemin istenmesi.

### “Yankı” dediğinde benden tam olarak ne istiyorsun?

| Karşılaştığım biçim | Oyuncunun işi | Nerede karıştı? | Karar |
|---|---|---|---|
| `echo_point` | Dur, dinle | 02’de mercekten kod, 02A’da yatak sesi, 09’da başka bir iz. | “Ses kaydı · dinle”. Duyulan rakam otomatik yazılsın. |
| `echo_interactable` | Tanığa dokun | 03’te sayıyı yeniden dinleme, 12’de üç ayrı tanık. Hemen yanlarında gerçek kayıt düzeneği var. | Aynı ses simgesiyle tek dinleme davranışı. |
| `awakening_seal_echo_recall`, “Anı Yankısı” ve parçalar | Eski sözü çağır, sahneyi başlat veya parçayı sırala | 04’te aynı şifrenin tekrarı, 05’te ise ilerleme. | “Şifreyi göster”, “İzi izle”, “Sayfayı oku” olarak doğrudan fiili yaz. |
| `echo_altar` | Hareket kaydet | İlk kez 05A’ya saparsam üç plaka ve çanla öğreniyorum. Atladıysam 12’de tanıkların arasında. | **Yankı** sözcüğünü yalnız kendi hareket kaydıma ayır. İlk seferde tek sunak ve tek hedef. |
| `echo_twin` | Kaydın tekrarını izle, kendin diğer işi yap | Elle yönettiğim kişiyle kimin plakada kalacağını karıştırdım. 26’da ayrıca ters oynuyor. | Ayak izi, geri sarım ve kalan süreyi kopyanın üstünde göster. |
| `echo_switch` | Kopyayı plakaya yolla veya kolu çalıştır | İki hedefe de “Yankı Anahtarı” deniyor. 20’de açık yardım “kristale koş” diyor, sağda kol var. | Plakaya ayak şekli, kola el. Üstüne tutulma süresi çiz. |
| `observation_echo` | Bir başkasını izle | 24’te önce kayıt yapıp kolu çektim, ardından camdaki yürüyüşü bekledim. | “Projektörü aç”. Kilit çözülünce kendisi oynasın. |
| `path_mimic` | Gösterilen alçak–yüksek–alçak yolu kopyaya yürüt | 28’de gösteriyi benim izlememle kopyanın geçmesi ayrı koşullar. 29A’da tekrar. | 28’de tek örnek. Doğru basılan izi kalıcı aydınlat. |
| `echo_trial` | Süre altında farklı bir diziyi tekrar et | Adında yankı var, asıl yük sıralama ve istisnalar. | Altı sınavı ana deneyimden çıkar. İstenirse bitişten sonra “Süreli sınav” menüsüne al. |

20’de sekiz saniyelik kayıt dersi var. Kolun açık kalma süresi 1,6 sn. 24’te kol 7 sn, plakadan ayrılma payı 2 sn. 26’da ikisi de 6 sn ve yansıma ekseni x480. Bu değerleri oyuncuya ezberletmek gereksiz. Aynı görsel sayaç ve aynı toleransla başla. Aynalı odada yalnız kopyanın yönü değişsin.

**Altı sınavın altısını da geçtim.** 05A’da 60 sn içinde Gece–Gün–Yas, 10A’da 90 sn içinde Kök–Su–Çiçek. 15A’da 75 sn, Mart ve Kayıt–Mühür–Kayıt–Son. 20A’da 60 sn, Kesim–Tartı–Dosya, yanlışta 6 sn kayıp. 29A’da 75 sn, Gölge–Yansıma–onay–Ana Ayna. 35A’da 90 sn, Gözlem–Kayıt–Gözlem–kesim–Veda. Bunların eğlencesi ilk çözümden sonra çok hızlı sönüyor.

**29A’daki en somut hata** “Ayna beni sunağa geri çağırıyor.” metni. İkinci adımın ardından takıldım. x210’daki nesnenin ekranda yazan adı “Yankı Sunağı”. Oraya dönmek ilerlemeyi 2’de bıraktı. Tekrar koşusunda x600’de “Yankı Sınavı”na dokununca “Sunak kaydı onayladı.” çıktı. Son adım kabul edildi. Bu sınav kalacaksa “Ortadaki Yankı Sınavı’na tekrar dokun” yaz ve oradaki nesneyi yak. İpucunu harfiyen izleyen oyuncu yanlış nesneye gidiyor.

### Beden, tehlike ve dövüş

- **Ölüm ve ceset** oyunun en kolay anlatılan özgün fikri. İlk seferde tehdit gibi gösterilen dikene ikinci kez dokunmaktan çekinirim. İlk plakanın yanında bir geçmiş bedenin nasıl kaldığını kısa bir örnekle göster. İkinci kullanımda uyarı yerine “Burada beden bırak” yaz. Basamak, ağırlık ve bulut emme aynı kuralı büyütüyor.
- **Lanet bulutu** 09’da görüşü de kapatıyor. 32’de iki bedenin emdiği bölge çok daha anlaşılır. Temizlenen sınır geride kalsın. **Bariyer** 30’da edinilen atılmayı istiyor. Hareket yönünde yarılan bir perde gibi çiz. **Kıvılcım ve zemin** için 03’te halka, 06 ve 25’te zemin tehlikesi gördüm. Ayrı bir “kıvılcım” etkileşimi doğrulamadım. Anlık hasarı ince kesik çizgiyle göster, bulut ve geçilmez perdeyle aynı kırmızı kütleyi kullanma.
- **Ruh Kesimi** 16’da harika bir an. Oyuncu daha önce açamadığı bir bağı koparıyor. 23’te üç damar için sıra da beklenince yeni gücün etkisi azalıyor. Hedefte kendiliğinden beliren tek kesme eylemi yeter. **Dövüş** için normal vuruşu koru ama ayrı bir uzun basma sınavı ekleme. 37’de üç dalgaya geçişten önce en az bir güvenli savunma göster. Doğrudan isabet yardımı nedeniyle düşman zorluğuna puan vermiyorum.
- **Shilda kovalamacası** 09’da kaçtığım kişiyi iki kez aynı duvara yöneltmeyi bekliyor. Bir koşuda ilk darbeden sonra ikinciyi alamadım, geçişi test yardımıyla açtım. Son turda gerçek iki darbeyle geçtim. “Duvar çatladı, bir kez daha!” anlaşılır ama ilk darbeye geç geliyor. İlkini sahne kendi göstersin. `encounter_zone.gd` içindeki “Yine mi? Atıl.” tekrar repliği 30’dan önce bir düğme adı gibi okunuyor. “Duvarın önünden çekil” daha kullanışlı.

### Kilitler ve küçük sınavlar

| Tür | Güçlü örnek ve sorun | Karar |
|---|---|---|
| Kod ve şifre | 03.14 → 314 çevrede gördüğüm şeyi kullanıyor. 725, 586, 729, 251, 396, 418 ve 412 farklı yerlerde tekrar sayı aratıyor. Bazıları tuş takımı, bazıları nesne sırası. | Bölge başına en fazla bir sayı ilişkisi. İkinci örneği otomatik doldur. |
| Kadran | 13’te 12’den tek yönde 3, 9, 6 için 18 ilerletme. 15A’da 4, 11, 7 için 22 ilerletme. | İki yön ve doğrudan saate dokunma. Tarihleri saatin altına yaz. |
| Sayfa sırası ve kanıt | 02A’da tarih iyi bir kural. 14’te kartlardaki numaralar cevabı veriyor. Beş anı grubunda önce üç parçayı okuyup sonra tekrar dokunuyorum. | Okunanı defter otomatik yerleştirsin. Yalnız bir yerde oyuncuya iki farklı sebep arasından seçim ver. |
| Ağırlık | 07’de taş ve plaka görsel olarak eşleşiyor. 19 ve 27’de taşın hangi tarafına geçeceğimi hesaplamak anlatıyı kesiyor. | Canlı, beden, taş ve kopya plakasını şekille ayır. Doğru konuma yaklaşınca yerine oturt. |
| Vana | 07A’da suyu değiştirmekle belirli sayfaya erişmek aynı kadrajda anlaşılmıyor. | Bir vana, dolu ve boş. Önce değişen suyu göster. |
| Kontrol tersleme | 25’te parmağımın alıştığı yön değişiyor. 26’da aynı kavram bu kez kopyaya uygulanıyor. | Yön değişimini yalnız yansımaya ver. |
| Sıra tapınağı | 13 düzenek birbirinden farklı süslerle aynı hatırlama işini yüklüyor. Yan sınav bazen az önce öğrendiğim sırayı cezalandırıyor. | Başarıdan sonra sıra değiştirmeyi kes. Yanlışta yalnız son adımı söndür. |

### HUD, Günlük, Harita ve parmaklar

- **Hedef** her zaman ilk yapacağım işi ve nesnenin görünen adını versin. 04’te HUD kod, ilk yardım beden diyor. 20’de “anahtar”, “kristal” ve kol aynı işe aday. 31’in ilk yardımında “Gece kendiliğinden ilerliyor”, üçüncüde “Siluetin peşinden sağ uca yürü, sonra yankıya dokun.” Hangi adımın otomatik olduğu yazmalı.
- **Günlük** son ölçümde Çekirdek’e girerken 5 Günlük, 28 Notlar, 103 İzler satırı gösterdi. Geçici “Bu oda” satırı dahil. “Hangi kapı açıktı?” sorusuyla girip arşivde kayboluyorum. İlk görünümde şimdiki iş, son öğrendiğim gerçek ve sonraki kapı kalsın. Arşive isteyerek gireyim.
- **Üç kademeli ipucu** iyi bir araç. Odaya bağlı ilk kayıt, hâlâ eksik olan işlemle eşleşmediğinde üçüncü kademeye kadar yanlış nesnenin tarifini alabiliyorum. 04’te ilk yardım doğrudan `awakening_memory_code` olmalı. Yardımın ilk satırı hedefi, ikinci satırı doğru nesneyi, son satırı gerekirse çözümü göstersin. Ek B’de 93 dizinin tümü yer alıyor.
- **Harita ve hızlı seyahat.** Harita sekmesi altı bölgeyi gösteriyor. Ziyaret edilmiş odayı seçip aynı yere tekrar dokunma davranışını çatlak ayna dersinden ayrı hatırlamak gerekiyor. Harita seçiminde görünür bir “Buraya dön” ve “Yarım kayıt 1/2” yeterli. Kilitliyken eksik olanı yaz. Hızlı seyahati ilk gerçek dönüşte öğret.
- **Mobil.** `scripts/ui/hud_controller.gd` ve `scripts/autoload/mobile_input_manager.gd` akışında hareket çubuğu, zıplama, kılıç, nesneye doğrudan dokunma ve konuşmayı dokunup ilerletme birlikte. Çubuk tabanı 100×100, eylem alanları yaklaşık 72×72 ve 76×76 arayüz birimi. Kılıca kısa basış saldırı, 350 ms tutup bırakma Ruh Kesimi, taşıma durumunda bırakma. Sağ yarıda 350 ms içinde 42 birim yatay kaydırma atılma. Okumak için kaldırdığım parmakla dövüş komutu vermek istemem. Yalnız bağ yakınında “Kes” göster, atılma açıldığında ayrı ve isteğe bağlı düğme ver.
- **Seçici.** 10’da bir canlı sorgunun sırası ShildaGarden, Keeper, Corpse, Bloom2. Liste en çok üç öneri gösterebiliyor. Yaklaşınca sıralama değişiyor. Bu, dördüncü nesnenin hiç kullanılamadığı anlamına gelmiyor. 15A’da Dial2 ile sınav, 20’de I ve II diye ayrışan aynı adlı anılar aynı sorunu çoğaltıyor. Masaüstündeki Tab işini telefonda konumla yapmaya zorlama. Yakında tek ana eylem, altında ayrı “Diğerleri” yeterli.

## 6. Kör hikâye testi

**İlk izlenimim.** Başlıktaki vaadi ve durmuş saati anladım. Neye basacağımı kestiremedim. Balkondaki fotoğrafı atlayabilirdim ama dürbünün yedisini de kaçırırdım. O andan itibaren hiçbir metni rahatça geçemedim. Bana en çok dokunan şey, saydığımı sanırken Shilda’nın benim yerime ölümlerimi saydığını öğrenmek. En az anladığım şey, onunla ilk kez ne zaman tanıştığım ve bir “yankı” gördüğümde dinlemem mi, kaydetmem mi, izlemem mi gerektiği.

### Oyunu kapatınca bir arkadaşıma böyle anlatırdım

Noroi olarak hafızasız uyandım, öldükçe geri geldim ve geride bıraktığım bedenleri kullandım. 1995 kabul defteri ve paltodaki saat kayışı beni Denek 14’e bağladı, kaybettiğim bir sesi arıyordum. Burasını insan anılarının tutulduğu, dışarıdan kopmuş bir araştırma tesisi olarak anladım. Sanırım ölümlerimi sayıp çiçek bırakan Shilda, Kurucu’yla çalışan ve 1927 gecesi içeride kalan S. adlı araştırma yardımcısıydı. Birlikte mührü kırınca çıkacağımızı sandım. X, yani Kurucu, 68 yılın bir kaza olmadığını, bizi izlediğini ve yeniden kalkmamı sağlayan kıymığı geri aldığını söyledi. Shilda öte tarafta kaldı, şimdi tekrar kalkabileceğimden bile emin olmadan onu bulmam gerekiyor.

### Nerede koptum?

1. **İlk insan ilişkisi çok geç netleşti.** 02A’da “4. ölüm. Yine unuttu, yine çiçek bıraktım.” yazıyor. Bu satırı, 05’teki “Okuma. Sana yazılmadı.” ve 10’daki tanışmayla ilişkilendirmek için yan mahzeni okumam gerekti. Beni tanıyan ama henüz adını söylemeyen birinin varlığını ilk ölümde yerdeki aynı çiçekle kur. 05’te aynı el yazısını göster. Adını 10’da duymak o zaman bir ödül.
2. **Kimin hangi yıl burada olduğunu karıştırdım.** 1924–25, 1926 ve 1927’deki parçaları dizerken kimin anısını okuduğumu tarihten çıkaramıyorum. Bunların üstüne 13’te aynı yılları kadran değerlerine çevirmem isteniyor. 31’de nihayet “17 Haziran 1927, 03:14. Çekirdek eşiği aştı.” ve “Araştırma Yardımcısı S. içeride. Çıkış dışarıdan mühürlendi. — X” geldi. O anda açılış saatinin anlamı yerine oturdu. 1995’e kadarki 68 yılın içeride nasıl geçtiği hâlâ muğlak. Her kartta tarih, anlatan ve olay görünsün. Defter aynı çizgide 1927 kapanışı ile 1995 kabulünü yan yana getirsin.
3. **Benim sebebim en sonda geldi.** 18’de C’nin “Denek 14: Noroi.” kaydı isteğe bağlı. 19’daki “Kabul 1995, Denek 14” ve kayış iyi kanıt. 21’de transfer belgesi kimliği yine doğruluyor. Fakat “Denek 14, kaybettiği bir sesi geri alabileceğine inanarak imzaladı.” cümlesini 35’e kadar bekledim. Sesi aradığımı 19’da söyle, kimin sesi olduğunu saklayabilirsin. 35’te gönüllülüğümün bedelini öğreneyim.
4. **S. ile Shilda’yı birleştirecek en sıcak cümle uzakta.** 21’de “Bendim. Kurucu'nun yardımcısıydım; kapatmak istedim, izin vermedi.” açık. Ama “İnsanken burası benim odamdı.” ve “Bu defteri bitirmeden Çekirdek'e gitmeyelim.” sekiz kayıt arkasında. Bu son cümle bir yan işi zorunlu sandırıyor. İlkini ana yola taşı. Özel oda neden çiçek bıraktığını daha derinden anlatsın. Neden bir keresinde kovalayıp bir başkasında bana yardım ettiğini bir cümleyle bağla.
5. **Finalde hangi kaybın benim seçimim olduğunu çıkaramadım.** “Hepsini getirmedin” eksik ruhlara işaret ediyor. Hemen sonra X’in boyutları, verisi, kıymığı ve kapanan kapılar geliyor. Shilda’yı eksik topladığım için kaybetmiş olabileceğimi düşündüm. Tüm ruhlarla ikinci bir son denemedim. Kurtardığım ruhların sonucunu kristale dokunmadan göster. X’in yaptığını önce göğsümde sönen ışıkla, ardından kapanan kapıyla anlat. “Sessizlik veriydi. Siz, sonuç.” gibi kısa, sert bir satırı o zaman taşıyabilirim.

Şiirsel cümlelerin en iyisi “Sen unutursun. Oda hatırlar.” çünkü ilk bedenim bunu gerçekten yapıyor. “Son basamak”, “iz”, “yankı” ve “mühür” bir nesneye işaret ederken aynı kapalılığı taşımıyor. Karakterler şiirsel konuşabilir. Hedefte “Sağdaki kolu çek” yazması dünyanın gizemini bozmaz.

## 7. Acımasız sadeleştirme reçetesi

### Asla dokunmayacağım dört şey

- İlk ölümden sonra aynı yerde duran beden ve onun sayesinde mümkün olan geçiş.
- 03.14’te durmuş cep saatiyle 1927 gecesinin birbirini tamamlaması.
- Shilda’nın çentikleri ve her ölüme bıraktığı çiçek. Oyunun sayaçları ilk kez birinin duygusuna dönüşüyor.
- Kendi hareketimi başka bir anda yanımda görmek ve son kapıda ikimizin ayrılması.

### Öncelik sırasıyla ilk on değişiklik

| No. | Öncelik | Nerede | Ne değişecek? | Başarılı olduğunu nasıl anlarım? |
|---:|:---:|---|---|---|
| 1 | P0 | 01, `scripts/ui/title_screen.gd`, `scenes/rooms/awakening.tscn` | “Plakaya bas”ı kaldır. Bir saat, bir diken, tek beden plakası. | Yeni oyuncu ilk açılan kapının sebebini yardım açmadan söyleyebiliyor. |
| 2 | P0 | 02–04, `scripts/autoload/puzzle_manager.gd` | 725’i ve gizli hane turunu çıkar. 314 ana kilit, dürbün 1927’yi gösteren ödül olsun. | Mahzene girmeyen de ilk bölgeyi anlayıp bitiriyor. |
| 3 | P0 | `scripts/ui/hud_controller.gd`, `scripts/ui/journal_ui.gd` | Hedef, ilk yardım ve nesne etiketini aynı eksik adıma bağla. Kapı açılınca üçünü birlikte güncelle. | 04, 20, 29A ve 31’de hedefin söylediği nesneye dokunmak ilerletiyor. |
| 4 | P0 | `scripts/world/interact_glow.gd`, 10, 11, 18 | Ana nesne parlasın. Okunanlar sönsün. Konuşurken çevre seçenekleri kapansın. | Shilda’yı seçmek için bedeni veya çiçeği geçmek gerekmiyor. |
| 5 | P0 | `scripts/world/echo_altar.gd`, `echo_trial.gd`, `echo_point.gd`, 12, 20 | Ses kaydı, gösteri ve hareket kaydını ayır. “Yankı” yalnız oyuncunun kopyası. | İlk kaydın sonunda oyuncu kopyanın neyi tutacağını önceden söyleyebiliyor. |
| 6 | P1 | 05A, 10A, 15A, 20A, 29A, 35A | Altı süreli tekrarı öyküden çıkar. İyi kayıtları en yakın ana sahneye taşı. | Aynı odada başarıdan sonra ezberlenen sıra değişmiyor. |
| 7 | P1 | 18, 19, 21, 31, 35 ve 01A | Kabul, kimlik, ses ve S. bağlantısını ana sahnelere dağıt. Yılları tek çizgide tut. | Yan odaları atlayan oyuncu 1927 ve 1995’te kimin içeride olduğunu açıklayabiliyor. |
| 8 | P1 | `scripts/ui/journal_map.gd`, 01A | Yarım kayıtları oda üzerinde göster. Sekizinci kayıt doğrudan S.’nin defterini açsın. | Son bahçeden ödüle dönmek tek açık seyahat kararı gerektiriyor. |
| 9 | P1 | `scripts/autoload/mobile_input_manager.gd`, 09, 16, 25–26, 30 | İlk çarpmayı göster. Kesimi hedefe bağla. Yalnız kopya ters yürüsün. Atılmayı kazanmadan isteme. | Sağ yön oyuncuyu hep sağa götürüyor. Bir eylem için aynı anda iki olası komut görünmüyor. |
| 10 | P2 | 34–37, `core_defense`, `final_sequence` | Çiçek şifresini çıkar. Kısa savunmadan sonra tek ortak eylem. Ruh sonucunu X’ten ayır. | Oyuncu X’in neyi aldığını, Shilda’nın nerede kaldığını ve sıradaki amacını söyleyebiliyor. |

### Hedef bütçe

**47 → 32 oda.** 37 ana odadan 04, 14, 15, 22, 24, 27, 32 ve 36’yı komşu sahnelere dağıtınca 29 kalıyor. On yan odadan 02A ve 10A’yı birleştir, 05A, 15A, 20A, 29A ve 35A’yı bağımsız oda olarak kes. 06A, 07A ve 01A üç gerçek isteğe bağlı keşif olsun. Karar tablosunun toplamı 16 KORU, 16 SADELEŞTİR, 10 BİRLEŞTİR, 5 KES. Birleştirmede sahnenin duygusunu taşı, tüm düğmelerini taşıma.

**Üç çekirdek mekanik.** Beden bırak, hareketi kaydet, anıları bağla. Kesme ve atılma duruma bağlı hareketler. Oda başına kapılar hariç **en fazla dört** seçilebilir hedef. İkisi ana çözüm, biri isteğe bağlı anlatı, biri gerektiğinde araç. Tek baskın ışık, tek yeni kural, tek satır hedef. Bir sıra grubunu dört bağımsız seçimle şişirmek yerine tek panelde sun. Kapıların üstünde yalnız bir sonraki yerin adı görünsün.

| Yeni ilk 15 dakika | Oyuncunun yaptığı | Henüz öğretme |
|---|---|---|
| 0–2 | Yeni Oyun, göz açılışı, yürüyüş, durmuş saati inceleme. | Kontrol tercihi ekranı, ruh sayaçları, harita. |
| 2–5 | İlk bedeni bırakma, yeniden doğma, açılan kapıdan geçme. | Taş, çift plaka, seçenek listesi. |
| 5–8 | Balkonda aynı beden kuralını basamak olarak kullanma, çiçeği görme. | Seyahat, yarım kayıt ve 725. |
| 8–11 | Kırık Geçit’te saati hatırlama ve tek 314 kilidini açma. | İkinci şifre, yan kapı koşulları. |
| 11–15 | Siluetle tanışma, ilk çentiği ve kendi bedenini ilişkilendirme, açılan yoldan bahçeye geçme. | Süreli sınav, savaş, hareket kaydı. |

İlk uygulama için yalnız 01–05’i bu şekilde denemek yeterli. Beş yeni oyuncuya önce hiçbir şey anlatmadan ilk kapıyı ve silueti buldururdum. Sonra “Beden neden kaldı?”, “Şu an kimin peşindesin?” ve “Hangi yazıyı okumadan devam edebilirsin?” diye sorardım. En az dördü üçünü de yanıtlayabiliyorsa ilk on dakikadaki tasarım amacına yaklaşmışız demektir. Bunlar önerilen kabul ölçütleri. Bu yardımlı testten kullanıcı yüzdesi çıkarmıyorum.

---

### Ek A · Canlı oda fişleri

Oda kimlikleri oyun sırasıyla. Girişteki HUD, nesne adı, etiket ve yuvarlanmış dünya koordinatları (x,y) için ayrıca her odayı çözülmeden etkinleştirdiğim ayrı bir ölçüm aldım. Ana turda farklıysa son hedefi okla ekledim. Işıma sayısı sahnedeki `InteractGlow` sayısı. ¹ girişte görünmez. Dinamik alan adlarını EchoSwitch diye gösterdim. Z, O ve K bölüm 3’teki sınıflar. K’da köşeli parantezler kapı nesnesinin bildirdiği koşullar. Yol üzerindeki fiziksel engeller tabloda ayrıca anlatılıyor.

Defter sayıları **Günlük / Notlar / İzler** satırları, ilk ziyaretin başı → sonu. Harita her sorguda altı bölge grubuyla açıldı. 37’de son sahne devreye girdiği için yalnız giriş örneği var. Çözüm sinyalleri o ziyaretler ve kapı geçişi sırasında kaydedilen adlar. Konuşma örneği o odada duyduğum bir satır. Tam döküm ve tüm yanıt dalları anlamına gelmiyor.

#### 01 Uyanış · `awakening`

- **HUD** — Durmuş saati incele; sağdaki geçidi açmanın yolunu ara. → Bedenin hâlâ yerde. Onu kapıyı açmak için kullan.
- **Defter** — 1/0/2 → 1/1/3. **Işıma** — 9. **İlk ipucu** — `awakening_weight`.
- **Z** — PocketWatchInspect (236,300) “Cep Saati”, AwakeningThorn (769,290) “Kan Dikeni”, WeightStone (800,289) “Ağırlığı it”.
- **O** — ClockHint (300,288) “Mumlar”, MemorySeal (380,288) “Sessiz Mühür”, FreshFlower (520,288) “Kırmızı Çiçek”.
- **K** — Side_awakening_balcony → 02 (672,288), Side_awakening_s_room → 01A (980,288) [ability_shadow_dash, 8 kayıt], ExitPassage → 03 (1220,288).
- **Çözüm sinyalleri** — awakening_corpse_plate.
- **Duyduğum bir satır** — Noroi — Saat üçü on dört geçe donmuş.

#### 02 Gözlem Balkonu · `awakening_balcony`

- **HUD** — Uçurumun karşısına geçmenin yolunu bul; merceğe bak.
- **Defter** — 1/1/3 → 1/2/7. **Işıma** — 11. **İlk ipucu** — `awakening_balcony_crossed`.
- **Z** — BalconyTelescope (390,268) “Yankı”, StepThornNear (600,290) “Kan Dikeni”, StepThornFar (820,290) “Kan Dikeni”.
- **O** — CrackedMirror (140,288) “Çatlak Ayna”, NookFrag (200,288) “Kaydı dinle”, Telescope (300,288) “Gözlem Balkonu”, Photo (445,288) “Eski Fotoğraf”, NookRecord (545,288) “Kaydı dinle”, BalconyRail (770,288) “Eski Fotoğraf”.
- **K** — Door_awakening → 01 (40,288), Door_awakening_crypt → 02A (920,288).
- **Çözüm sinyalleri** — awakening_balcony_crossed.
- **Duyduğum bir satır** — Noroi — Merceğe yedi çentik kazınmış.

#### 02A İlk Bedenler Mahzeni · `awakening_crypt`

- **HUD** — Dağınık sayfaları düzene sok; yataktaki anıyı dinle. → Mührün hanelerini topladın; Mühürlü Eşik'e dön.
- **Defter** — 2/2/7 → 1/3/13. **Işıma** — 14. **İlk ipucu** — `awakening_crypt_pages`.
- **Z** — PageDec (150,288) “Sayfa: 2 Aralık 1927”, CryptThorn (335,290) “Kan Dikeni”, PageMar (385,288) “Sayfa: 9 Mart 1927”, PageJun (555,288) “Sayfa: 17 Haziran 1927”, BedMemory (810,288) “Anı Yankısı”.
- **O** — NookFrag (215,288) “Kaydı dinle”, Beds (280,288) “Anı İzi”, MemorySeal (470,288) “Sessiz Mühür”, Ledger (610,288) “Bekçinin Defteri”, NookRecord (655,288) “Kaydı dinle”, RingTablet (700,288) “Açık Halkalar”, CryptEcho (780,268) “Yankı”.
- **K** — Door_awakening_balcony → 02 (40,288), Door_decay_shilda_wall → 09 (920,288) [decay_shilda_wall_broken].
- **Çözüm sinyalleri** — awakening_crypt_bed, awakening_crypt_pages.
- **Duyduğum bir satır** — Noroi — Defterdeki el yazısı: “4. ölüm. Yine unuttu, yine çiçek bıraktım.”

#### 03 Kırık Geçit · `awakening_passage`

- **HUD** — Yarıktaki sesi dinle; halkalar bir sıra bekliyor.
- **Defter** — 2/3/13 → 1/3/15. **Işıma** — 8. **İlk ipucu** — `awakening_passage_rings`.
- **Z** — Ring4 (500,288) “Halka: dört çentik”, Ring1 (575,288) “Halka: bir çentik”, Ring3 (650,288) “Halka: üç çentik”, StepThorn (1130,290) “Kan Dikeni”.
- **O** — RingSign (340,288) “Lanet İzi”, RiftEchoStone (420,272) “Yankı Taşı”.
- **K** — ExitToAwakening → 01 (36,288), ExitToSeal → 04 (1450,288) [awakening_passage_rings].
- **Çözüm sinyalleri** — awakening_passage_rings.
- **Duyduğum bir satır** — Yankı — Sayı: üç, bir, dört.

#### 04 Mühürlü Eşik · `awakening_seal`

- **HUD** — Kapıyı aç; mühür üç hane ister. Haneler balkonda ve mahzende.
- **Defter** — 2/3/15 → 1/3/17. **Işıma** — 6. **İlk ipucu** — `awakening_seal_weight`.
- **Z** — MemorySeal (200,268) “Mührü incele”.
- **O** — BloodThorn (370,290) “Kan Dikeni”, BloodThorn2 (500,290) “Kan Dikeni”, EchoAlcove (700,268) “Yankı Nişi”.
- **K** — ExitToPassage → 03 (40,288), ExitToDecay → 05 (900,288) [awakening_memory_code].
- **Çözüm sinyalleri** — awakening_memory_code.
- **Duyduğum bir satır** — Noroi — Yankıdaki sayı buydu: 7 2 5.

#### 05 Nöbet Odası · `awakening_vigil`

- **HUD** — Siluetle konuş, sonra yerdeki izi takip et.
- **Defter** — 2/3/17 → 2/4/18. **Işıma** — 8. **İlk ipucu** — `awakening_vigil_trace`.
- **Z** — VigilTrace (480,288) “Anı Yankısı”.
- **O** — Step_c (190,288) “Kırık Anı Parçası · oku”, Step_a (260,288) “Kırık Anı Parçası · oku”, Step_b (330,288) “Kırık Anı Parçası · oku”, VigilLog (900,288) “Eski Kayıt”.
- **K** — Door_awakening_seal → 04 (40,288), Side_awakening_bellroom → 05A (700,288), Door_decay_vines → 06 (1240,288) [awakening_vigil].
- **Çözüm sinyalleri** — memory_uyanis, awakening_vigil_trace, awakening_vigil.
- **Duyduğum bir satır** — ??? — Okuma. Sana yazılmadı.

#### 05A Sessiz Çanlar · `awakening_bellroom`

- **HUD** — Sessiz çanları uyandır; plakalar tek başına tutulmaz.
- **Defter** — 2/4/18 → 1/5/23. **Işıma** — 11. **İlk ipucu** — `awakening_bellroom_corpse`.
- **Z** — BellThorn (230,290) “Kan Dikeni”, BellEcho (540,268) “Yankı Sunağı”, EchoSwitch (690,300) “Yankı Anahtarı”, Step_gun (960,288) “Gün Çanı”, Step_yas (1060,288) “Yas Çanı”, Step_gece (1160,288) “Gece Çanı”.
- **O** — RecordDay (150,288) “Eski Fotoğraf”, RecordGrief (430,288) “Eski Fotoğraf”, RecordTower (620,288) “Eski Fotoğraf”, EchoTrial (815,268) “Yankı Sınavı”.
- **K** — Door_awakening_vigil → 05 (40,288).
- **Çözüm sinyalleri** — awakening_bellroom_corpse, awakening_bellroom_echo, awakening_bellroom_stand, awakening_bellroom.
- **Duyduğum bir satır** — Kayıt — Gün çanı her sabah ilk çalardı. Denekler onu duymadan gözlerini açmazdı.

#### 06 Sarmaşık Yolu · `decay_vines`

- **HUD** — Sarmaşık kılıçla kesilmiyor. Çiçek ile bedenin bağını çöz.
- **Defter** — 2/5/24 → 1/6/24. **Işıma** — 10. **İlk ipucu** — `decay_vines`.
- **Z** — FlowerSource (300,288) “Çiçeği incele”, VineLever (776,268) “Kol”.
- **O** — VineSign (180,288) “Lanet İzi”, VineHold (480,288) “Kırmızı Çiçek”, Step_b (1020,288) “Kırık Anı Parçası · oku”, Step_c (1060,288) “Kırık Anı Parçası · oku”, Step_a (1100,288) “Kırık Anı Parçası · oku”.
- **K** — ExitToSeal → 05 (40,288), Side_decay_catacombs → 06A (896,288), ExitToWeight → 07 (1240,288).
- **Çözüm sinyalleri** — decay_vine_shortcut, memory_decay.
- **Duyduğum bir satır** — Noroi — Duvar boyu sarmaşık. Kılıç işlemez, dallar çiçek kokusuna doğru uzanıyor.

#### 06A Kemik Mahzeni · `decay_catacombs`

- **HUD** — Mahzen karanlık; sembolleri okuyup mührü aç.
- **Defter** — 2/6/24 → 1/6/30. **Işıma** — 11. **İlk ipucu** — `decay_catacomb_seal`.
- **Z** — FlowerSource (150,288) “Çiçeği incele”, ThornLeft (374,290) “Kan Dikeni”, ThornMid (568,290) “Kan Dikeni”, Thorn (725,290) “Kan Dikeni”, CatacombSeal (1130,268) “Mühür”.
- **O** — Warning (200,288) “Mumlar”, NookFrag (300,288) “Kaydı dinle”, MemorySeal (480,288) “Sessiz Mühür”, NookRecord (1050,288) “Kaydı dinle”, BoneRecord (1360,288) “Anı Yankısı”.
- **K** — Door_decay_vines → 06 (40,288).
- **Çözüm sinyalleri** — decay_catacomb_seal.
- **Duyduğum bir satır** — ??? — Çiçekli bir beden fener gibi yanar.

#### 07 Ağırlık Salonu · `decay_weight`

- **HUD** — İki plaka iki ağırlık ister. Taş yetmezse başka ağırlık bul.
- **Defter** — 2/6/30 → 2/6/31. **Işıma** — 6. **İlk ipucu** — `decay_weight_latch`.
- **Z** — WeightStone (240,295) “Ağırlığı it”, BloodThorn (385,290) “Kan Dikeni”.
- **O** — ResetLever (160,268) “Kol”.
- **K** — ExitToVines → 06 (44,288), Side_decay_cistern → 07A (720,288), ExitToGarden → 08 (910,288).
- **Çözüm sinyalleri** — decay_weight_corpse.
- **Duyduğum bir satır** — Noroi — Taş yerine kaydı.

#### 07A Sarnıç · `decay_cistern`

- **HUD** — Su seviyesini vanalarla değiştir; üç ıslak sayfayı topla.
- **Defter** — 2/6/31 → 1/6/35. **Işıma** — 11. **İlk ipucu** — `decay_cistern`.
- **Z** — DrainThorn (190,290) “Kan Dikeni”, Page3 (510,116) “Sayfa”, ValveA (584,288) “Vana ↑”, ValveC (640,288) “Vana ↓”, Page1 (640,322) “Sayfa”, ValveB (696,288) “Vana ↑”, Page2 (810,196) “Sayfa”.
- **O** — GoalSign (137,288) “Eski Fotoğraf”, CisternEdge (420,288) “Eski Kayıt”, NookFrag (900,288) “Kaydı dinle”, NookRecord (1030,288) “Kaydı dinle”.
- **K** — Door_decay_weight → 07 (40,288).
- **Çözüm sinyalleri** — decay_cistern.
- **Duyduğum bir satır** — Noroi — Sarnıç dolu. Üç ıslak sayfa var: biri dipte, ikisi yukarıda.

#### 08 Sera · `decay_greenhouse`

- **HUD** — Doğru saksıyı bul; camdaki yazı neden orası olduğunu söyler.
- **Defter** — 2/6/35 → 1/6/40. **Işıma** — 7. **İlk ipucu** — `decay_greenhouse`.
- **Z** — ThornB (644,290) “Kan Dikeni”.
- **O** — GreenhouseRoots (184,288) “Kırmızı Çiçek”, WallInscription (260,288) “Cam Yazıt”, GlassNote (400,288) “Mühür”, ThornA (484,290) “Kan Dikeni”, ThornC (804,290) “Kan Dikeni”, GreenhouseGlass (940,288) “Eski Kayıt”.
- **K** — Door_decay_weight → 07 (85,288), Door_decay_shilda_wall → 09 (1080,288) [decay_greenhouse].
- **Çözüm sinyalleri** — decay_greenhouse_pot, decay_greenhouse.
- **Duyduğum bir satır** — Noroi — Saksıların dibi çatlamış. Kökler camdan dışarı sızmış.

#### 09 Çatlak Duvar · `decay_shilda_wall`

- **HUD** — Bulutu aş, duvarın ardına geç; siluetin hamlesine dikkat et.
- **Defter** — 2/6/40 → 1/6/42. **Işıma** — 7. **İlk ipucu** — `decay_shilda_wall_broken`.
- **Z** — WallThorn (170,290) “Kan Dikeni”.
- **O** — WallMarks (660,288) “Eski Fotoğraf”, FlowerRoom (840,288) “Yankı”, DeathFlowers (1260,288) “Kırmızı Çiçek”.
- **K** — Door_decay_greenhouse → 08 (40,288), Door_awakening_crypt → 02A (1120,288) [decay_shilda_wall_broken], Door_decay_garden → 10 (1400,288) [decay_shilda_wall_broken].
- **Çözüm sinyalleri** — decay_shilda_wall_broken.
- **Duyduğum bir satır** — Noroi — Duvar çatladı, bir kez daha!

#### 10 Solmuş Bahçe · `decay_garden`

- **HUD** — Bahçeyi uyandır; çiçekler camdaki sırayı bekliyor.
- **Defter** — 2/6/42 → 1/6/43. **Işıma** — 13. **İlk ipucu** — `decay_garden_bloom`.
- **Z** — GardenFlower (240,288) “Çiçeği incele”, BloomThorn (560,290) “Kan Dikeni”, Bloom2 (676,288) “Çiçek”, Bloom9 (720,288) “Çiçek”, Bloom7 (764,288) “Çiçek”.
- **O** — MemorySeal (158,288) “Sessiz Mühür”, GardenBench (280,288) “Eski Fotoğraf”, FlowerInspect (320,276) “Kırmızı Çiçek”, CrackedMirror (362,288) “Çatlak Ayna”, ShildaGarden (615,268) “???”.
- **K** — ExitToWeight → 09 (44,288), Side_decay_rootworks → 10A (460,288), ExitToLibrary → 11 (930,288).
- **Çözüm sinyalleri** — decay_garden_bloom, decay_archive_key.
- **Duyduğum bir satır** — ??? — Buraya geldiğinden beri.

#### 10A Kök Damarları · `decay_rootworks`

- **HUD** — Üç plakayı aynı anda tut; kökler defterdeki sırayı izler.
- **Defter** — 2/6/43 → 1/7/48. **Işıma** — 12. **İlk ipucu** — `decay_rootworks_corpse`.
- **Z** — RootThorn (210,290) “Kan Dikeni”, RootStone (400,295) “Ağırlığı it”, Valve0 (644,288) “Vana ↑”, Valve1 (700,288) “Vana ↓”, Valve2 (756,288) “Vana ↑”, Step_su (1040,288) “Su”, Step_kok (1110,288) “Kök”, Step_cicek (1180,288) “Çiçek”.
- **O** — RecordRoot1 (140,288) “Eski Fotoğraf”, RecordRoot2 (580,288) “Eski Fotoğraf”, RecordRoot3 (830,288) “Eski Fotoğraf”, EchoTrial (1236,268) “Yankı Sınavı”.
- **K** — Door_decay_garden → 10 (40,288).
- **Çözüm sinyalleri** — decay_rootworks_corpse, decay_rootworks_stone, decay_rootworks_water, decay_rootworks.
- **Duyduğum bir satır** — Kayıt — Sera defteri, 1923. Önce su verilir; kuru köke dokunulmaz.

#### 11 Hafıza Kütüphanesi · `library_hall`

- **HUD** — Arşivciyi dinle, Kayıt A'yı oku; rafların sırası orada.
- **Defter** — 2/7/48 → 1/12/50. **Işıma** — 13. **İlk ipucu** — `library_hall_shelves`.
- **Z** — BookSaat (210,272) “Saat”, CardLeft (300,272) “Kayıt A”, BookCicek (400,272) “Çiçek”, HallBeat (480,268) “Anı”, BookMuhur (780,272) “Mühür”.
- **O** — NookRecord (140,288) “Kaydı dinle”, CrackedMirror (255,288) “Çatlak Ayna”, NookFrag (351,288) “Kaydı dinle”, SoulsNotice (440,288) “Eski Kayıt”, MemorySeal (570,288) “Sessiz Mühür”, CardRight (660,272) “Kayıt B”.
- **K** — BackGarden → 10 (40,288), ForwardWitness → 12 (920,288) [library_catalog].
- **Çözüm sinyalleri** — library_hall_shelves, library_catalog.
- **Duyduğum bir satır** — Noroi — Önce saat konuştu, sonra çiçek, en son mühür.

#### 12 Üç Tanık · `library_witness`

- **HUD** — Üç tanığı dinle; rakamları anlattıkları sırayla gir.
- **Defter** — 2/12/50 → 1/12/54. **Işıma** — 10. **İlk ipucu** — `library_witnesses`.
- **Z** — ClockEcho (140,270) “Yankı”, FlowerEcho (240,272) “Yankı”, SealEcho (340,270) “Yankı”, EchoSwitch (370,300) “Yankı Anahtarı”, WitnessAltar (430,268) “Yankı Sunağı”, WitnessThorn (570,290) “Kan Dikeni”, WitnessSeal (824,268) “Mühür”.
- **O** — WitnessBeat (530,238) “Anı”.
- **K** — BackHall → 11 (40,288), ForwardClock → 13 (920,288) [library_witnesses].
- **Çözüm sinyalleri** — library_witness_corpse, library_witnesses.
- **Duyduğum bir satır** — Shilda — Ben sadece izlerim. Tanık olan sensin.

#### 13 Saatler Odası · `library_clockroom`

- **HUD** — Saatleri ve cep saatini dinle; kadran bir sıra bekliyor.
- **Defter** — 2/12/54 → 1/13/56. **Işıma** — 12. **İlk ipucu** — `library_clockroom`.
- **Z** — Clock1927 (200,288) “Saati incele”, Clock1995 (400,288) “Saati incele”, Dial0 (710,280) “1927 (12)”, Dial1 (860,280) “1995 (12)”, Dial2 (1010,280) “BUGÜN (12)”.
- **O** — Step_c (460,288) “Kırık Anı Parçası · oku”, Step_b (505,288) “Kırık Anı Parçası · oku”, Step_a (550,288) “Kırık Anı Parçası · oku”, ClockPendulum (620,288) “Eski Kayıt”, ClockPhoto (1060,288) “Eski Fotoğraf”.
- **K** — Door_library_witness → 12 (40,288), Door_library_page → 14 (1240,288) [library_clockroom].
- **Çözüm sinyalleri** — library_clock_dials, library_clockroom, memory_kutuphane.
- **Duyduğum bir satır** — Noroi — Bu saat 1927'de durmuş. Akrep üçte kalmış.

#### 14 Unutulmuş Sayfa · `library_page`

- **HUD** — Dağılmış kayıtları olayların gerçekleştiği sıraya koy.
- **Defter** — 2/13/56 → 2/13/56. **Işıma** — 3. **İlk ipucu** — `library_page_order`.
- **Z** — PageBeat (480,268) “Anı”.
- **K** — BackWitness → 13 (40,288), ForwardStacks → 15 (920,288) [library_page_order].
- **Çözüm sinyalleri** — library_page_order.
- **Duyduğum bir satır** — Noroi — Kaydı sen mi sildin?

#### 15 Üst Raflar · `library_upper_stacks`

- **HUD** — Rafları ipucundaki sırayla seç; tahta inince tırman.
- **Defter** — 3/13/56 → 2/14/56. **Işıma** — 8. **İlk ipucu** — `library_shelf_order`.
- **Z** — BookSes (190,248) “Ses”, BookMuhur (400,208) “Mühür”, BookCicek (510,168) “Çiçek”.
- **O** — Librarian (153,288) “İncele / konuş”, FallenBooks (280,288) “Eski Günlük”, StacksNote (800,288) “Eski Fotoğraf”.
- **K** — Door_library_page → 14 (40,288), Side_library_archive_vault → 15A (680,288), Door_library_forbidden_wing → 16 (1200,128) [library_shelf_order].
- **Çözüm sinyalleri** — library_shelf_order.
- **Duyduğum bir satır** — Arşivci — Yine mi sen? Üst raflara kadar çıkmışsın.

#### 15A Kayıt Mahzeni · `library_archive_vault`

- **HUD** — Kasayı aç; raflar ve kadranlar tarih bekliyor.
- **Defter** — 3/14/56 → 2/15/61. **Işıma** — 14. **İlk ipucu** — `library_archive_vault_corpse`.
- **Z** — VaultThorn (200,290) “Kan Dikeni”, VaultEcho (460,268) “Yankı Sunağı”, EchoSwitch (610,300) “Yankı Anahtarı”, Dial0 (790,280) “Mühür (12)”, Dial1 (880,280) “Kayıt (12)”, Dial2 (970,280) “Son (12)”, Step_muhur (1090,288) “Mühür Rafı”, Step_kayit (1150,288) “Kayıt Rafı”, Step_son (1210,288) “Son Raf”.
- **O** — RecordV1 (140,288) “Eski Fotoğraf”, RecordV2 (360,288) “Eski Fotoğraf”, RecordV3 (700,288) “Eski Fotoğraf”, EchoTrial (965,268) “Yankı Sınavı”.
- **K** — Door_library_upper_stacks → 15 (40,288).
- **Çözüm sinyalleri** — library_archive_vault_corpse, library_archive_vault_dials, library_archive_vault_echo, library_archive_vault.
- **Duyduğum bir satır** — Kayıt — Nisan 1927: Kurucu Çekirdek'i mühürledi. Bize «koruma» dedi; inandım. — S.

#### 16 Yasak Kanat · `library_forbidden_wing`

- **HUD** — Havadaki kesiği al; kanadın mühürlerini aş.
- **Defter** — 3/15/61 → 2/15/63. **Işıma** — 9. **İlk ipucu** — `soul_seal_forbidden`.
- **Z** — SoulSlash (240,288) “Ruh Kesimi”, Shard1 (440,288) “1. Mühür Parçası”.
- **O** — ForbiddenShelf (140,288) “Eski Kayıt”, MemorySeal (340,288) “Sessiz Mühür”, Protocol (600,288) “Eski Günlük”, NookFrag (755,288) “Kaydı dinle”, NookRecord (815,288) “Kaydı dinle”.
- **K** — Door_library_upper_stacks → 15 (40,288), Door_library_reading_cell → 17 (912,288) [soul_seal_forbidden_2, seal_shard_1].
- **Çözüm sinyalleri** — soul_seal_forbidden, soul_seal_forbidden_2.
- **Duyduğum bir satır** — Shilda — Yasak olan kitap değildi, kimin okuduğuydu.

#### 17 Okuma Hücresi · `library_reading_cell`

- **HUD** — Kabin mührünü aç; duvardaki çentiklere bak.
- **Defter** — 3/15/63 → 2/17/64. **Işıma** — 7. **İlk ipucu** — `library_reading_cabin`.
- **Z** — Notches (700,288) “İncele / konuş”.
- **O** — CellCandle (250,288) “Mumlar”, CellNote (340,288) “Eski Kayıt”, DriedFlower (440,288) “Kırmızı Çiçek”, InitialNotch (800,288) “Eski Fotoğraf”.
- **K** — Door_library_forbidden_wing → 16 (40,288), Door_experiment_cells → 18 (912,288) [library_reading_cell].
- **Çözüm sinyalleri** — library_reading_cell, library_reading_cabin.
- **Duyduğum bir satır** — Noroi — Çentikleri mum ışığında atmış. Karanlıkta bile saymayı bırakmamış.

#### 18 Gözlem Hücreleri · `experiment_cells`

- **HUD** — Hücre kayıtlarını oku; kapılar bir ağırlık bekliyor.
- **Defter** — 3/17/64 → 3/19/71. **Işıma** — 14. **İlk ipucu** — `experiment_cell_a`.
- **Z** — CellAThorn (242,290) “Kan Dikeni”, CellARecord (362,268) “Anı”, CellBThorn (442,290) “Kan Dikeni”, CellBRecord (560,268) “Anı”.
- **O** — MemorySeal (156,288) “Sessiz Mühür”, NookFrag (308,288) “Kaydı dinle”, WallNotches (402,288) “Eski Fotoğraf”, NookRecord (505,288) “Kaydı dinle”, CrackedMirror (598,288) “Çatlak Ayna”, CellCThorn (636,290) “Kan Dikeni”, CellCRecord (752,268) “Anı”, CellsGlimpse (822,288) “Eski Kayıt”.
- **K** — BackReading → 17 (40,288), ForwardIntake → 19 (920,288) [experiment_cells_seen].
- **Çözüm sinyalleri** — experiment_cell_a, experiment_cells_seen, nook_cells_gate.
- **Duyduğum bir satır** — Kayıt — Denek 14: Noroi. Kurucu imza: [kazınmış].

#### 19 Kabul Odası · `experiment_intake`

- **HUD** — Kabul kaydını oku; terazinin iki kefesini dengele.
- **Defter** — 3/19/71 → 2/19/73. **Işıma** — 8. **İlk ipucu** — `experiment_intake`.
- **Z** — Admission (280,288) “İncele / konuş”, ScaleStone (560,295) “Ağırlığı it”, CounterStone (980,295) “Ağırlığı it”.
- **O** — IntakeSlip (160,288) “Eski Fotoğraf”, Coat (440,288) “İncele / konuş”, IntakeLedger (1130,288) “Eski Kayıt”.
- **K** — Door_experiment_cells → 18 (40,288), Door_experiment_circuit → 20 (1240,288) [experiment_intake].
- **Çözüm sinyalleri** — experiment_intake_seal, experiment_intake_corpse, experiment_intake_stone, experiment_intake.
- **Duyduğum bir satır** — Noroi — Terminal şeridi: Kabul 1995, Denek 14. Kaynak: Ses ve Hafıza Kliniği.

#### 20 Yankı Devresi · `experiment_circuit`

- **HUD** — Bir anahtarı yankın tutsun, ötekini sen aç.
- **Defter** — 3/19/73 → 2/20/73. **Işıma** — 9. **İlk ipucu** — `experiment_circuit`.
- **Z** — EchoSwitch (300,300) “Yankı Anahtarı”, CircuitBeat (480,268) “Yankı Sunağı”, EchoSwitch (800,268) “Yankı Anahtarı”.
- **O** — Step_b (170,288) “Kırık Anı Parçası · oku”, Step_a (215,288) “Kırık Anı Parçası · oku”, Step_c (255,288) “Kırık Anı Parçası · oku”.
- **K** — BackIntake → 19 (40,288), Side_experiment_twin_lab → 20A (680,288), ForwardAuth → 21 (920,288) [experiment_circuit].
- **Çözüm sinyalleri** — experiment_circuit, memory_deney.
- **Duyduğum bir satır** — Noroi — İki devre birleşti; yetki odasının kapısı açıldı.

#### 20A İkiz Laboratuvarı · `experiment_twin_lab`

- **HUD** — İkiz kayıtları karşılaştır; föydeki sıra kapıyı açar.
- **Defter** — 3/20/73 → 2/21/78. **Işıma** — 11. **İlk ipucu** — `experiment_twin_lab_corpse`.
- **Z** — TwinThorn (200,290) “Kan Dikeni”, TwinEcho (480,268) “Yankı Sunağı”, EchoSwitch (630,300) “Yankı Anahtarı”, Step_dosya (1000,288) “Dosya Masası”, Step_tarti (1090,288) “Tartı”, Step_kesim (1180,288) “Kesim Masası”.
- **O** — RecordT1 (140,288) “Eski Fotoğraf”, RecordT2 (380,288) “Eski Fotoğraf”, RecordT3 (720,288) “Eski Fotoğraf”, EchoTrial (1245,268) “Yankı Sınavı”.
- **K** — Door_experiment_circuit → 20 (40,288).
- **Çözüm sinyalleri** — experiment_twin_lab_corpse, experiment_twin_lab_seal, experiment_twin_lab_echo, experiment_twin_lab.
- **Duyduğum bir satır** — Kayıt — Tartı: Denek 14 iki kez tartıldı. İkincisinde hafifti; fark bir sesti.

#### 21 Yetki Masası · `experiment_authority`

- **HUD** — Yetki mührünün hanelerini hücre ve kabul kayıtlarında ara.
- **Defter** — 3/21/78 → 4/21/78. **Işıma** — 4. **İlk ipucu** — `experiment_authority`.
- **Z** — AuthBeat (480,268) “Anı”, AuthoritySeal (660,268) “Mührü incele”.
- **K** — BackCircuit → 20 (40,288), ForwardQuarantine → 22 (920,288) [experiment_authority].
- **Çözüm sinyalleri** — experiment_authority.
- **Duyduğum bir satır** — Shilda — Bendim. Kurucu'nun yardımcısıydım; kapatmak istedim, izin vermedi.

#### 22 Karantina Mahzeni · `experiment_quarantine`

- **HUD** — Sisi aş; güvenli koridor bir bedenle açılır.
- **Defter** — 5/21/78 → 4/22/78. **Işıma** — 5. **İlk ipucu** — `experiment_quarantine_done`.
- **Z** — Cassette (1080,248) “Anı Yankısı”.
- **O** — Sign (260,288) “Lanet İzi”, Photo (940,288) “Eski Fotoğraf”.
- **K** — Door_experiment_authority → 21 (40,288), Door_experiment_core_conduit → 23 (1240,288) [experiment_quarantine_done].
- **Çözüm sinyalleri** — experiment_quarantine_done.
- **Duyduğum bir satır** — Kayıt — Denek 12 laneti emdi ve öldü. Ölü bedenler lanete kalkan olarak kullanılacak.

#### 23 Ruh Damarları Kanalı · `experiment_core_conduit`

- **HUD** — Damarları kayıttaki sırayla kes.
- **Defter** — 5/22/78 → 4/22/79. **Işıma** — 4. **İlk ipucu** — `experiment_conduit`.
- **Z** — ConduitLog (200,288) “Anı Yankısı”.
- **O** — MemorySeal (810,288) “Sessiz Mühür”.
- **K** — Door_experiment_quarantine → 22 (40,288), Door_experiment_observation → 24 (1240,288) [experiment_conduit].
- **Çözüm sinyalleri** — experiment_vein_1, experiment_vein_2, experiment_vein_3, experiment_conduit.
- **Duyduğum bir satır** — Noroi — “Denekler yakıt olarak yeterli. Kayıp kabul edilebilir. — [kazınmış]”

#### 24 Gözlem Camı · `experiment_observation`

- **HUD** — Projektörü çalıştır ve camın ardını izle.
- **Defter** — 5/22/79 → 4/22/83. **Işıma** — 9. **İlk ipucu** — `experiment_observation`.
- **Z** — ProjectorAltar (160,268) “Yankı Sunağı”, EchoSwitch (235,300) “Yankı Anahtarı”, EchoSwitch (310,268) “Yankı Anahtarı”.
- **O** — NookFrag (390,288) “Kaydı dinle”, ObsStand (520,288) “Eski Kayıt”, NookRecord (680,288) “Kaydı dinle”, ObsFile (780,288) “Eski Fotoğraf”.
- **K** — Door_experiment_core_conduit → 23 (40,288), Door_mirrors_reverse → 25 (912,288) [experiment_observation].
- **Çözüm sinyalleri** — experiment_observation.
- **Duyduğum bir satır** — Shilda — Oturmak yasaktı; notlar ayakta tutulurdu, dizlerim akşama doğru sızlardı.

#### 25 Ayna Geçidi · `mirrors_reverse`

- **HUD** — Ayna zemininde yön ters; kırmızıya basmadan sağ uca var.
- **Defter** — 5/22/83 → 4/22/83. **Işıma** — 4. **İlk ipucu** — `mirrors_reverse_crossed`.
- **O** — MemorySeal (195,288) “Sessiz Mühür”, CrackedMirror (280,288) “Çatlak Ayna”.
- **K** — BackObservation → 24 (40,288), ForwardDual → 26 (920,288) [mirrors_reverse].
- **Çözüm sinyalleri** — mirrors_reverse_crossed, mirrors_reverse.
- **Duyduğum bir satır** — Noroi — Burada sağ sola dönüyor, adımlarımı ters atmalıyım.

#### 26 İki Yankı · `mirrors_dual`

- **HUD** — Yankın ters yürür; plakayı o tutsun, kapıyı sen aç.
- **Defter** — 5/22/83 → 4/23/84. **Işıma** — 10. **İlk ipucu** — `mirrors_dual_echo`.
- **Z** — DualBeat (160,268) “Yankı Sunağı”, EchoSwitch (260,300) “Yankı Anahtarı”, EchoSwitch (380,268) “Yankı Anahtarı”, MirrorLever_1 (580,268) “Yansıma Kolu”¹, BloodThorn (675,290) “Kan Dikeni”.
- **O** — Step_c (440,288) “Kırık Anı Parçası · oku”, Step_a (490,288) “Kırık Anı Parçası · oku”, Step_b (540,288) “Kırık Anı Parçası · oku”.
- **K** — BackReverse → 25 (40,288), ForwardGallery → 27 (920,288) [mirrors_dual].
- **Çözüm sinyalleri** — mirrors_dual_weight, mirrors_dual_echo, mirrors_dual, memory_aynalar.
- **Duyduğum bir satır** — Shilda — Yankın aynadaki gibi ters yürür: sen sağa, o sola. Plakayı ve kolu o tetiklesin.

#### 27 Bedenler Galerisi · `mirrors_gallery`

- **HUD** — Taşı plakalara taşı; aradaki mührü ruhla kes.
- **Defter** — 5/23/84 → 4/23/85. **Işıma** — 6. **İlk ipucu** — `mirrors_gallery_plate_1`.
- **Z** — GalleryStone (460,295) “Ağırlığı it”.
- **O** — GalleryCracks (200,288) “Eski Kayıt”, MirrorWall (560,288) “Aynaya bak”, GalleryCount (760,288) “Eski Kayıt”.
- **K** — Door_mirrors_dual → 26 (40,288), Door_mirrors_unbroken → 28 (1240,288) [mirrors_gallery].
- **Çözüm sinyalleri** — mirrors_gallery_plate_2, mirrors_gallery_plate_1, mirrors_gallery_plate_3, mirrors_gallery.
- **Duyduğum bir satır** — Shilda — Bakma. Aynalar beni çoktan göstermiyor; o yüzü bu camda unuttum.

#### 28 Kırılmayan Ayna · `mirrors_unbroken`

- **HUD** — Yansımanın yolunu izle, sonra Shilda ile yüzleş.
- **Defter** — 5/23/85 → 4/23/85. **Işıma** — 4. **İlk ipucu** — `mirrors_unbroken_mimic`.
- **Z** — EchoAltar (160,268) “Yankı Sunağı”, UnbrokenBeat (780,268) “Anı”.
- **K** — BackGallery → 27 (40,288), ForwardLabyrinth → 29 (920,288) [mirrors_unbroken].
- **Çözüm sinyalleri** — mirrors_unbroken_mimic, mirrors_unbroken.
- **Duyduğum bir satır** — Noroi — Bu çiçekleri kime bırakıyorsun, Shilda?

#### 29 Yansıma Labirenti · `mirrors_labyrinth`

- **HUD** — Gerçek taşı sahtesinden ayır; son boşluğu bedeninle kapat.
- **Defter** — 5/23/85 → 4/23/88. **Işıma** — 6. **İlk ipucu** — `mirrors_labyrinth_crossed`.
- **Z** — BridgeThorn (940,270) “Kan Dikeni”.
- **O** — Hint (195,288) “Ayna”, RegretEcho (240,288) “Yankıyı dinle”, Shard (1130,288) “Ayna Kırığı”.
- **K** — Door_mirrors_unbroken → 28 (40,288), Side_mirrors_inverse_hall → 29A (600,250), Door_mirrors_shrine → 30 (1240,288) [mirrors_labyrinth_crossed].
- **Çözüm sinyalleri** — mirrors_labyrinth_crossed.
- **Duyduğum bir satır** — Yansıma — Ben bir önceki döngüdeki sendim. Buraya kadar geldim, sonra yine uyandım.

#### 29A Ters Salon · `mirrors_inverse_hall`

- **HUD** — Aynaları notlardaki sırayla yak.
- **Defter** — 5/23/88 → 4/24/91. **Işıma** — 9. **İlk ipucu** — `mirrors_inverse_hall_mimic`.
- **Z** — InverseEcho (210,268) “Yankı Sunağı”, Step_golge (1050,288) “Gölge Aynası”, Step_yansima (1130,288) “Yansıma Aynası”, Step_ayna (1210,288) “Ana Ayna”.
- **O** — RecordI1 (140,288) “Eski Fotoğraf”, EchoTrial (600,268) “Yankı Sınavı”, RecordI2 (740,288) “Eski Fotoğraf”, RecordI3 (930,288) “Eski Fotoğraf”.
- **K** — Door_mirrors_labyrinth → 29 (40,288).
- **Çözüm sinyalleri** — mirrors_inverse_hall_mimic, mirrors_inverse_hall_cross, mirrors_inverse_hall.
- **Duyduğum bir satır** — Noroi — Aynalar sırayla ışıdı. Bu salon S.'nin yansımasını göstermiyor.

#### 30 Ayna Tapınağı · `mirrors_shrine`

- **HUD** — Sunaktaki gücü al, perdeleri aş; bir mühür parçası burada.
- **Defter** — 5/24/91 → 4/24/91. **Işıma** — 6. **İlk ipucu** — `mirrors_shrine_trial`.
- **Z** — ShadowDash (220,288) “Gölge Atılması”, Shard2 (800,288) “2. Mühür Parçası”.
- **O** — ShrineEcho (160,288) “Yankıyı dinle”, MemorySeal (330,288) “Sessiz Mühür”, ShrineBowl (470,288) “Mumlar”.
- **K** — Door_mirrors_labyrinth → 29 (40,288), Door_mirrors_1927 → 31 (920,288) [mirrors_shrine_trial, seal_shard_2].
- **Çözüm sinyalleri** — mirrors_shrine_trial.
- **Duyduğum bir satır** — Yansıma — Her döngüde buraya kadar geldin. Her seferinde Shilda'dan kaçtın.

#### 31 1927 Gecesi · `mirrors_1927`

- **HUD** — Gece kendi kendine oynuyor. Kaydı sonuna kadar izle.
- **Defter** — 4/24/91 → 4/24/92. **Işıma** — 5. **İlk ipucu** — `mirrors_1927_walk`.
- **Z** — NightEcho (700,288) “Yankıyı dinle”.
- **O** — NightWindow (300,288) “Eski Kayıt”, NightPen (520,288) “Eski Kayıt”.
- **K** — Door_mirrors_shrine → 30 (40,288), Door_core_threshold → 32 (920,288) [mirrors_1927].
- **Çözüm sinyalleri** — mirrors_1927_walk, mirrors_1927.
- **Duyduğum bir satır** — Kayıt — Araştırma Yardımcısı S. içeride. Çıkış dışarıdan mühürlendi. — X

#### 32 Son Eşik · `core_threshold`

- **HUD** — Bulutu ölümlerinle aş; cesetlerin seni korur.
- **Defter** — 5/24/92 → 4/24/94. **Işıma** — 7. **İlk ipucu** — `core_threshold_crossed`.
- **Z** — CloudThornA (370,270) “Kan Dikeni”, CloudThornB (500,270) “Kan Dikeni”.
- **O** — MemorySeal (200,288) “Sessiz Mühür”, ThreshBeat (280,268) “Anı”, ThresholdStone (740,288) “Eski Kayıt”.
- **K** — BackNight → 31 (40,288), ForwardSeal → 33 (920,288) [core_threshold].
- **Çözüm sinyalleri** — core_threshold_crossed, core_threshold.
- **Duyduğum bir satır** — Noroi — Buradan birlikte çıkacağız.

#### 33 Son Merdiven · `core_ascent`

- **HUD** — Mührü kes, perdeyi aş; kapı bir yankı bekliyor.
- **Defter** — 5/24/94 → 4/24/96. **Işıma** — 6. **İlk ipucu** — `core_ascent`.
- **Z** — EchoStep (720,288) “Yankıyı dinle”, EchoAltar (810,288) “Yankı Sunağı”, LastStep (1120,288) “İncele / konuş”.
- **O** — AscentStairs (440,288) “Mumlar”.
- **K** — Door_core_threshold → 32 (40,288), Door_core_seal_chamber → 34 (1240,288) [core_ascent].
- **Çözüm sinyalleri** — core_ascent, core_ascent_seal, core_ascent_gap, core_ascent_echo.
- **Duyduğum bir satır** — Shilda — Ben de. Altmış sekiz yıldır ilk kez korkuyorum.

#### 34 Mühür Odası · `core_seal_chamber`

- **HUD** — Üç bağı Ruh Kesimi'yle kes, sonra kayda dokun.
- **Defter** — 5/24/96 → 4/24/97. **Işıma** — 5. **İlk ipucu** — `core_seal_bond_1`.
- **Z** — SealBeat (780,268) “Anı”.
- **O** — MemorySeal (160,288) “Sessiz Mühür”, CoreShardLog (385,288) “Eski Kayıt”.
- **K** — BackThresh → 33 (40,288), ForwardVault → 35 (920,288) [core_seal].
- **Çözüm sinyalleri** — core_seal_bond_1, core_seal_bond_2, core_seal_bond_3, core_seal.
- **Duyduğum bir satır** — Kayıt — Çekirdekten bir parça eksik. Örnek dışarıda.

#### 35 Hafıza Kasası · `core_memory_vault`

- **HUD** — Sütunları olayların sırasına göre uyandır.
- **Defter** — 5/24/97 → 4/24/97. **Işıma** — 8. **İlk ipucu** — `core_vault_order`.
- **Z** — Year1927 (360,288) “1927”, Year1995 (500,288) “1995”, YearSon (640,288) “Son kayıt”.
- **O** — VaultEcho (240,288) “Yankıyı dinle”, VaultDust (710,288) “Eski Kayıt”, Vault (780,288) “Çekirdek Kristali”.
- **K** — Door_core_seal_chamber → 34 (40,288), Side_core_last_record → 35A (140,288), Door_core_bloom_garden → 36 (920,288) [core_vault_order].
- **Çözüm sinyalleri** — core_vault_order.
- **Duyduğum bir satır** — Kayıt — Denek 14, kaybettiği bir sesi geri alabileceğine inanarak imzaladı.

#### 35A Son Kayıt · `core_last_record`

- **HUD** — Kasayı dört yetinle aç; sayfalar bir veda sırası saklar.
- **Defter** — 5/24/97 → 4/25/102. **Işıma** — 11. **İlk ipucu** — `core_last_record_corpse`.
- **Z** — LastThorn (180,290) “Kan Dikeni”, LastEcho (430,268) “Yankı Sunağı”, EchoSwitch (580,300) “Yankı Anahtarı”, Step_veda (1060,288) “Veda Sayfası”, Step_gozlem (1140,288) “Gözlem Sayfası”, Step_kayit (1215,288) “Kayıt Sayfası”.
- **O** — RecordL1 (140,288) “Eski Fotoğraf”, RecordL2 (340,288) “Eski Fotoğraf”, EchoTrial (565,268) “Yankı Sınavı”, RecordL3 (760,288) “Eski Fotoğraf”.
- **K** — Door_core_memory_vault → 35 (40,288).
- **Çözüm sinyalleri** — core_last_record_corpse, core_last_record_seal, core_last_record_echo, core_last_record_cross, core_last_record.
- **Duyduğum bir satır** — Kayıt — Denek 14 dosyası: açık. Kapanış koşulu: belirtilmemiş.

#### 36 Çiçek Bahçesi · `core_bloom_garden`

- **HUD** — Perdeyi aş; taçları say ve taşları uyandır.
- **Defter** — 5/25/102 → 4/27/102. **Işıma** — 8. **İlk ipucu** — `core_bloom_weight`.
- **Z** — Step4 (400,246) “Dört taç”, Step1 (520,246) “Tek taç”, Step2 (660,246) “İki taç”.
- **O** — Memory (200,288) “Kırmızı Çiçek”, BloomFacing (540,288) “Kırmızı Çiçek”, Reconcile (790,288) “Kırmızı Çiçek”.
- **K** — Door_core_memory_vault → 35 (40,288), Door_core → 37 (920,288) [core_bloom_order].
- **Çözüm sinyalleri** — core_bloom_weight, core_bloom_order.
- **Duyduğum bir satır** — Shilda — Her ölümüne bir çiçek. Taçları say.

#### 37 Çekirdek · `core`

- **HUD** — Yankını plakaya bırak, dalgaları yen; kristal seni bekliyor.
- **Defter** — 5/28/103. **Işıma** — 3. **İlk ipucu** — `core_entry_echo`.
- **Z** — EchoAltar (210,288) “Yankı Sunağı”, CoreCrystal (480,250) “Çekirdek Kristali”.
- **K** — BackGarden → 36 (40,288).
- **Çözüm sinyalleri** — core_entry_echo, core_defense.
- **Duyduğum bir satır** — X — Sessizlik veriydi. Siz, sonuç.

#### 01A S.'nin Odası · `awakening_s_room`

- **HUD** — Kilitleri aç; duvardaki yıllar sayfaların sırasını saklar.
- **Defter** — 5/27/102 → 4/28/103. **Işıma** — 12. **İlk ipucu** — `awakening_s_room_corpse`.
- **Z** — SThorn (180,290) “Kan Dikeni”, SEcho (430,268) “Yankı Sunağı”, EchoSwitch (580,300) “Yankı Anahtarı”, Step_deney (1050,288) “Yanlış Sayı Sayfası”, Step_uyanis (1095,288) “İlk Gün Sayfası”, Step_aynalar (1140,288) “Geç Yansıma Sayfası”, Step_kutuphane (1185,288) “Yasak Raf Sayfası”, Step_decay (1230,288) “Sera Sayfası”.
- **O** — WallNooks1 (140,288) “Eski Fotoğraf”, WallNooks2 (340,288) “Eski Fotoğraf”, WallMemories (760,288) “Eski Fotoğraf”.
- **K** — Door_awakening → 01 (40,288).
- **Çözüm sinyalleri** — awakening_s_room_corpse, awakening_s_room_seal, awakening_s_room_echo, awakening_s_room_cross, awakening_s_room.
- **Duyduğum bir satır** — Shilda — İnsanken burası benim odamdı. Defterimi burada tutardım.

### Ek B · Üç kademeli yardım

İlk satır her oda için girişteki “Bu oda” ve yön yardımıyla eşleşen dizi. Sonraki satırlar o odanın ek bulmacaları. 31’de yürüyüş başlamadan önceki metni aldım. Bunlar çalışma anında sorgulanan yardım metinleri. Üçü birden ekranda görünmüyor. Her odaya dönen genel varsayılan yardımı dışarıda bıraktım.

| Oda · bulmaca | 1 · Amaç | 2 · Yön | 3 · Açık yardım |
|---|---|---|---|
| 01 · `awakening_weight` | Kapı açık kalsın diye bir ağırlık lazım. | Taşı itebilirsin. Plakanın üstüne bırakırsan bir ağırlık tamamlanır. | Taşı sağdaki plakaya it. Kapı ikinci bir ağırlık da istiyor. |
| 01 · `awakening_corpse_plate` | Kapı iki ağırlık istiyor: biri taş, biri beden. | Kırmızı kristal bedeni plakada bırakır. Taş da öbür plakada durur. | Taşı sağdaki plakaya it, kristale iki kez dokun. |
| 02 · `awakening_balcony_crossed` | Kapı boşluğun karşı tarafında. | Sütunlar fazla yüksek; basamak olacak bir şey lazım. | Kristale iki kez dokun, bedenin basamak olsun; sütunlardan geç. |
| 02A · `awakening_crypt_pages` | Defter sayfaları karışık duruyor. | Her sayfanın üstünde bir tarih yazıyor. | Sayfalara en eski tarihten en yeniye doğru sırayla dokun. |
| 02A · `awakening_crypt_bed` | Yatak boş; üstüne bir beden gerek. | Kırmızı kristal bedeni yatağın üstünde bırakır. | Kristale iki kez dokun; bedenin yatağa uzanınca anı açılır. |
| 03 · `awakening_passage_rings` | Halkalar belli bir sırayla dokunulmayı bekliyor. | Yarıktaki ses üç sayı fısıldıyor; saat de aynı anda durmuş. | Halkalara 3, 1, 4 sırasıyla dokun. |
| 04 · `awakening_seal_weight` | Kapı bir beden ağırlığı istiyor. | Kırmızı kristal bedeni ilk plakada bırakır. | İlk kristale iki kez dokun, beden plakada kalsın. |
| 04 · `awakening_seal_second` | İkinci plaka da boş kalmamalı. | Her plaka ayrı bir beden ister. Bir beden iki plakaya yetmez. | İkinci kristale iki kez dokun, bedenin ikinci plakada kalsın. |
| 04 · `awakening_memory_code` | Taş mühür üç haneli bir sayı bekliyor. | Hanelerden biri balkonda, ikisi mahzende saklı. | Mercek yedi, tablet iki, yatak beş: 7-2-5. |
| 05 · `awakening_vigil_trace` | Nöbet odasında gölgeler yürüyor. | Kapıyı gösteren gölge, ötekiler gibi yarı yolda silinmez. | Sağdaki kapıya kadar yürüyen gölgeyi takip et. |
| 05 · `memory_uyanis` | Nöbet odasında kırık bir anı parçalanmış. | Parçaları oku; tarihler ve neden-sonuç sırayı verir. | Önce kayıt defteri, sonra anahtar akşamı, sonra ertesi sabah. |
| 05A · `awakening_bellroom_corpse` | Üç plaka aynı anda tutulmalı; ilki beden ister. | Dikene dokun, bedenin plakada kalsın. | Dikende öl; bedenin ilk plakayı tutsun. |
| 05A · `awakening_bellroom_echo` | Yankı ikinci plakayı tutmalı. | Sunağa dokun, plakaya yürü ve orada bekle. | Sunakta kaydet, orta plakada sekiz saniye dur; yankı orada kalır. |
| 05A · `awakening_bellroom_stand` | Üçüncü plakaya sen bas. | Yankı yürürken öteki plakada dur. | Yankıyı başlat, sonra sağdaki plakada dur; üçü birlikte kapıyı açar. |
| 05A · `awakening_bellroom` | Çanlar defterdeki sırayla çalar. | Bir sayfa ilk ve son çanı, öteki ortadakini söyler. | Gün çanı, sonra Yas çanı, en son Gece çanı. |
| 06 · `decay_vines` | Sarmaşık yolu kapatmış; kılıç işe yaramıyor. | Çiçek yakar. Çiçekli bir beden sarmaşığı yakıp kül eder. | Çiçeği al, kırık camda öl; çiçekli ceset sarmaşığı yakar. |
| 06 · `memory_decay` | Sarmaşığın yanında kırık bir anı dağınık duruyor. | Parçaları oku; tarihler ve neden-sonuç sırayı verir. | Mart, Nisan, Mayıs 1923 sırasıyla dokun. |
| 06A · `decay_catacomb_seal` | Karanlıkta çiçekli ceset ışık verir. | Üç kristal, üç çiçekli ceset; her biri bir sembolün yanında kalmalı. | Çiçekle her kristalde öl: sol, orta, köprü. 5-8-6'yı mühre gir. |
| 07 · `decay_weight_latch` | Sürgülü kapı kilitli. | Yerdeki plaka ağırlıkla çalışır; mekanizma sürgüyü tutar. | Taşı plakaya it; kapı ağırlık durdukça açık kalır. |
| 07 · `decay_weight_corpse` | Kapı hem taşı hem bedeni bekliyor. | Taş sürgüyü tutar. Dikenli plaka ise bir beden ister. | Taşı plakaya it; dikene iki kez dokunup bedenini diğer plakada bırak. |
| 07A · `decay_cistern` | Üç ıslak sayfa sarnıcın farklı yerlerinde. | Vanalarla su seviyesini değiştir; tahliyeyi bedenle açık tut. | Sayfalar dipte, sağ rafta, sol rafta. Dibe inmek için suyu boşalt. |
| 08 · `decay_greenhouse` | Sera mührü tek bir saksıya bağlı. | Siluet bir saksının başında diz çöker; camdaki yazı nedenini söyler. | Siluetin diz çöktüğü orta saksıda öl; bedenin mührü açar. |
| 08 · `decay_greenhouse_pot` | Sera mührü yalnızca doğru saksıyı tanır. | Siluet bir saksının başında diz çöker. Yanlış saksı mührü açmaz. | Siluetin diz çöktüğü orta saksının dikenine iki kez dokun. |
| 09 · `decay_shilda_wall_broken` | Çatlak duvar kılıçla yıkılmaz. Bulutu cesedinle geç. | Cesedini buluta bırak, geç. Gözler kızarınca kenara çekil. | İki çarpma duvarı yıkar. Üç kez öldüysen tek çarpma yeter. |
| 10 · `decay_garden_bloom` | Çiçeklerin açılış sırası kapıyı açıyor. | Yaprakları bedenin ışığında say; sıra seradaki camda yazıyordu. | Çiçeği al, dikende öl; yaprakları oku, taçları sırayla aç. |
| 10A · `decay_rootworks_corpse` | Üç ağırlık gerekir; ilki beden. | Dikene dokun; bedenin soldaki plakada kalsın. | Dikende öl; bedenin ilk plakayı tutsun. |
| 10A · `decay_rootworks` | Defter üç adımın sırasını söyler. | Defteri oku; bir bitkinin büyüme adımları sırayı verir. | Su, Kök, Çiçek sırasıyla dokun. |
| 10A · `decay_rootworks_stone` | İkinci ağırlık taş. | Taşı plakaya doğru it; yürüyerek ya da dokunarak olur. | Taşı sağdaki plakaya it; orada kalsın. |
| 10A · `decay_rootworks_water` | Üçüncü ağırlığı yukarıdaki levha verir. | Salın vanası suyu yükseltir; ikinci seviyede yan çıkıntıya atla. | Vanaya dokun; sal yükselince sağ çıkıntıdaki levhaya çıkıp dur. |
| 11 · `library_hall_shelves` | Raflardaki üç kitap sırayla çekilmeli. | Kayıt A sırayı söylüyor. Kitapları o sırayla çek. | Önce saat, sonra çiçek, en son mühür kitabını çek. |
| 12 · `library_witnesses` | Üç tanık aynı anda mührün yanında olmalı. | Beden bir plakada, yankı öbüründe, sen mühürde dur. | Dikende öl, sunağı aç, plakaya bas, mühre koş: saat, çiçek, mühür. |
| 13 · `library_clockroom` | Kadran üç akrebin sırasını bekliyor. | En eski saatten başla; cep saati en son. | 1927'de üç, 1995'te dokuz, cep saati altı: 3-9-6. |
| 13 · `memory_kutuphane` | Saat odasında kırık bir anı dağınık duruyor. | Parçaları oku; tarihler ve neden-sonuç sırayı verir. | Eylül 1924, Şubat 1925, Haziran 1925 sırasıyla dokun. |
| 14 · `library_page_order` | Dağınık sayfaları doğru sıraya diz. | Kayıtları oku; her olay bir öncekinin sonucu. | Önce deney, sonra kapı, en son mühür; olayları bu sırayla diz. |
| 15 · `library_shelf_order` | Yasak kanada giden tahta henüz inmedi. | Yere düşen kitaptaki notu oku, sırayı bul. | Ses, mühür, çiçek. Bu sıra tahtayı indirir. |
| 15A · `library_archive_vault_corpse` | Kasa üç şey ister; ilki beden. | Dikene dokun; bedenin soldaki plakada kalsın. | Dikende öl; bedenin ilk plakayı tutsun. |
| 15A · `library_archive_vault` | Raflar tarih sırasıyla açılır. | Kadranlardaki ayları hatırla; her ay bir rafa karşılık gelir. | Mühür Rafı, Son Raf, Kayıt Rafı. |
| 15A · `library_archive_vault_echo` | İkinci ağırlık yankıdan gelir. | Sunağa dokun, plakaya yürü ve orada bekle. | Sunakta kaydet, sağ plakada sekiz saniye dur; yankı orada kalır. |
| 15A · `library_archive_vault_dials` | Kadranlar ay numarası ister. | Defterin sayfaları Mühür, Kayıt ve Son için birer ay söyler. | Mühür 4, Kayıt 11, Son 7. |
| 16 · `soul_seal_forbidden` | Yasak kanatta iki mor mühür yolu kesiyor. | Havadaki kesik sana Ruh Kesimi'ni verir. Mühürler o güçle kırılır. | Ruh Kesimi ile önce yakındaki mührü kes. |
| 16 · `soul_seal_forbidden_2` | İlk mühür kesildi, ikincisi hâlâ yolu kapatıyor. | İkinci mühür, ilki kesilmeden sana açılmaz. | Ruh Kesimi ile ikinci mührü de kes. |
| 17 · `library_reading_cabin` | Hücrenin kabini mor mührün ardında kapalı. | Mor mührü kes, kabine gir. | Ruh Kesimi ile kabin mührünü kes. |
| 17 · `library_reading_cell` | Kabin açıldı, duvardaki çentikler seni bekliyor. | Çentikler günü gününe sayılmış. | Kabinin içindeki çentik duvarını oku. |
| 18 · `experiment_cell_a` | A hücresinin kapısı kapalı; içeride bir kayıt var. | Kapının önündeki plaka yalnız beden ağırlığıyla açılır. | İlk dikene iki kez dokun; bedenin plakada kalınca kapı açılır. |
| 18 · `experiment_cells_seen` | Hücre A ve B kayıtları okunmadan sağ kapı açılmaz. | Her hücrenin kapısını plakadaki bedenle açıp kaydı oku. | A ve B hücrelerindeki kayıtları oku; sağ kapı açılır. |
| 18 · `experiment_cell_b` | B hücresinin kapısı kapalı; ikinci kayıt içeride. | Orta plaka da beden ağırlığı bekliyor. | İkinci dikene iki kez dokun; kapı açılınca kaydı oku. |
| 18 · `experiment_cell_c` | C hücresinin kapısı kapalı; son kayıt içeride. | Son plaka için de bir beden bırakmalısın. | Üçüncü dikene iki kez dokun; C hücresindeki kaydı oku. |
| 19 · `experiment_intake` | Terazinin iki kefesi de dolmalı. | Önce ruh mührünü kes; sonra iki taşı iki kefeye it. | Mührü Ruh Kesimi'yle aç; sol ve sağ taşı iki kefeye it. |
| 20 · `experiment_circuit` | Yankın plakada kalırken sen kristale koş. | Sunağa dokun, plakaya yürü, kayıt bitene dek bekle. | Plakada sekiz saniye dur, sonra kristale koş; yankı plakada kalır. |
| 20 · `memory_deney` | Devre odasında kırık bir anı dağınık duruyor. | Parçaları oku; tarihler ve neden-sonuç sırayı verir. | Ocak, Ağustos, Aralık 1926 sırasıyla dokun. |
| 20A · `experiment_twin_lab_corpse` | Tartı iki ağırlık ister; ilki beden. | Dikene dokun; bedenin soldaki kefede kalsın. | Dikende öl; bedenin ilk kefeyi tutsun. |
| 20A · `experiment_twin_lab` | İşlem föydeki sırayla ilerler. | Föydeki işlem adımlarını oku; masalar o sırayı bekler. | Tartı, Kesim Masası, Dosya Masası. |
| 20A · `experiment_twin_lab_echo` | İkinci ağırlık yankıdan gelir. | Sunağa dokun, kefeye yürü ve orada bekle. | Sunakta kaydet, sağ kefede sekiz saniye dur; yankı orada kalır. |
| 20A · `experiment_twin_lab_seal` | Mühür yalnız bir kesimle çözülür. | Tartı açıkken mührü Ruh Kesimi'yle kır. | Beden ve yankı kefedeyken mührün önünde Ruh Kesimi'ni kullan. |
| 21 · `experiment_authority` | Mührün üç hanesi başka odalardaki kayıtlarda. | Hücre A, Hücre B, Kabul Kaydı: sırayla birer hane. | Kod 418: Hücre A dört, Hücre B bir, Kabul sekiz; mühre gir. |
| 22 · `experiment_quarantine_done` | Kırmızı sis canlıyı yer. Rapor sisin ötesinde, yüksek rafta. | Sis lanet biriktirir: içinde kalırsan ölürsün, ceset laneti emer. | Sise gir, lanetten öl; cesedin yanından geçip rafa zıpla. |
| 23 · `experiment_conduit` | Üç damar kesilmeden enerji akmıyor. | Kayıttaki sırayı oku; damarlar o sırayla kesilir. | Önce ortadaki, sonra soldaki, en son sağdaki damarı kes. |
| 24 · `experiment_observation` | Camın ardındaki yankı yürümeden not okunmaz. | Projektör iki anahtar ister: plakayı yankın tutsun, sen kolu çek. | Sunağa dokun, plakada bekle; yankı plakadayken kolu çek, camı izle. |
| 25 · `mirrors_reverse_crossed` | Aynalı zeminde sağ ile sol yer değiştiriyor. | Zeminde kırmızı şeritler var. Yönler ters; atlayarak geç. | Yönler ters; kırmızı şeritlerden atla, kalkanlı gölgeye vurma. |
| 26 · `mirrors_dual_echo` | Yankı aynadaki gibi ters gider: sen sağa gidersen o sola gider. | Plaka ve kol solda; yankın ulaşsın diye sen sağa yürü. | Dikende öl, sunakta kaydet, sağa yürü; yankı plakayı ve kolu tutar. |
| 26 · `mirrors_dual_weight` | Dikenli plakaya sürekli bir beden basmalı. | Dikene değ, bedenin plakanın üstünde kalsın. | Dikene iki kez dokun; beden plakayı tutarken kapı açık kalır. |
| 26 · `memory_aynalar` | Aynalı odada kırık bir anı dağınık duruyor. | Parçaları oku; tarihler ve neden-sonuç sırayı verir. | Mart, Mayıs, Haziran 1927 sırasıyla dokun. |
| 27 · `mirrors_gallery_plate_1` | Galerideki ilk plaka bir ağırlık bekliyor. | Taşı sola it; plaka ağırlığı duyunca kalıcı kilitlenir. | Galerideki taşı soldaki ilk plakaya it. |
| 27 · `mirrors_gallery_plate_2` | Ortadaki mor ruh mührü yolu ve taşı kesiyor. | Ruh Kesimi mührü kırar ve galerinin öbür yarısını açar. | Ortadaki mor mührü Ruh Kesimi ile kes. |
| 27 · `mirrors_gallery_plate_3` | Son plaka galerinin sağ ucunda boş duruyor. | Mühür kırılınca aynı taşı sağdaki son plakaya itebilirsin. | Taşı kırılan mühürden geçirip sağdaki son plakaya it. |
| 28 · `mirrors_unbroken_mimic` | Yansıma bir yol izliyor; yankın da aynı yolu izlemeli. | Yansımanın yürüyüşünü izle; yankın aynı noktalardan geçmeli. | Sunakta kaydet; yankı alçak, yüksek, alçak noktadan sırayla geçsin. |
| 29 · `mirrors_labyrinth_crossed` | Uçurumun karşısı tavandaki aynada görünüyor. | Mavi yansıma gerçek taş. Soluk kırmızı olan sahte. | Mavi taşlardan git; son boşlukta kristalde öl, bedenin köprü olur. |
| 29A · `mirrors_inverse_hall_mimic` | Yansımanın yolu yankıyla yürünür. | Sunağa dokun; yankın yansımanın geçtiği noktalardan geçsin. | Sunakta kaydet; ters yönde sağa yürü, orta platforma çık ve in. |
| 29A · `mirrors_inverse_hall` | Aynalar notlardaki sırayla yanar. | Notlardaki aynaları oku; yanma sırası orada yazılı. | Önce Ana Ayna, sonra Yansıma, en son Gölge Aynası. |
| 29A · `mirrors_inverse_hall_cross` | Salonun sonunda bir taş plaka var. | Salonun en sağına yürü; plaka ayak bekler. | Salonun en sağındaki taş plakaya bas. |
| 30 · `mirrors_shrine_trial` | Tapınağın sonundaki geçit kırmızı perdelerle kapalı. | Sunaktaki Gölge Atılması seni perdelerden geçirir. | Sunağa dokun, üç perdeden ve boşluktan atılarak geç. |
| 31 · `mirrors_1927_walk` | Gece kendiliğinden ilerliyor; siluet yol gösteriyor. | Siluet yürüyor; her durağında yanında bekle. | Siluetin peşinden sağ uca yürü, sonra yankıya dokun. |
| 32 · `core_threshold_crossed` | Kırmızı bulut canlıyı yer; geçit bulutun ötesinde. | Ölü beden laneti emer. Buluttaki kırmızı kristallerle iki beden bırak. | Soldaki kristalde öl, sonraki kristalde de aynısını yap ve geç. |
| 33 · `core_ascent` | Son merdiven iki yetenek ve bir yankı istiyor. | Mührü Ruh Kesimi'yle, perdeyi Gölge Atılması'yla geç. | Mührü kes, perdeden atıl; yankın plakada, sen kapıda. |
| 34 · `core_seal_bond_1` | Mührün üç bağı var; hepsi Ruh Kesimi ile kesilir. | Bağlar birbirine bağlı; biri kesilmeden öteki gevşemez. | Ruh Kesimi ile en soldaki bağı kes. |
| 34 · `core_seal` | Çekirdeğin ana mührü kırılmalı, çıkış açılmalı. | İki mühür parçası da birleşmeden çekirdeğin savunması gevşemez. | Çekirdeğin merkezine yaklaş, Ruh Kesimi ile mührü kır. |
| 34 · `core_seal_bond_2` | İlk bağ kesildi, ikincisi hâlâ tutuyor. | İkinci bağ ancak birincisinden sonra gevşer. | Ruh Kesimi ile ortadaki bağı kes. |
| 34 · `core_seal_bond_3` | İki bağ kesildi, sonuncusu hâlâ tutuyor. | Son bağ ikincisinden sonra gevşer. | Ruh Kesimi ile en sağdaki bağı kes. |
| 35 · `core_vault_order` | Hafıza kasası karanlık. Üç sütun bir tarih sırası istiyor. | Topladığın tarihleri hatırla; sütunlar zamanın akışını ister. | 1927, sonra 1995, sonra Son. Kasa ancak o zaman açılır. |
| 35A · `core_last_record_corpse` | Kasa dört şey ister; ilki beden. | Dikene dokun; bedenin soldaki plakada kalsın. | Dikende öl; bedenin ilk plakayı tutsun. |
| 35A · `core_last_record` | Sayfalar kayıtların sırasıyla çevrilir. | Sayfa başlıklarını oku; kayıtlar yaşandıkları sırayla dizilir. | Gözlem Sayfası, Kayıt Sayfası, Veda Sayfası. |
| 35A · `core_last_record_echo` | İkinci ağırlık yankıdan gelir. | Sunağa dokun, plakaya yürü ve orada bekle. | Sunakta kaydı başlat, sağdaki plakada sekiz saniye dur. |
| 35A · `core_last_record_seal` | Mühür yalnız bir kesimle çözülür. | Beden ve yankı plakadayken mührü Ruh Kesimi'yle kır. | Mührün önünde Ruh Kesimi'ni kullan. |
| 35A · `core_last_record_cross` | Kırmızı çizginin ötesinde bir plaka var. | Gölge Atılması çizgiden geçer; Ayna Tapınağı'nda öğrenilir. | Çizgiye Gölge Atılması ile dal ve ötedeki plakaya bas. |
| 36 · `core_bloom_weight` | Taşlar uyanmadan önce kırmızı perde aşılmalı. | Perde yürüyerek geçilmez; Gölge Atılması gerekir. | Kırmızı perdeden Gölge Atılması ile geç, sonra taçlara dokun. |
| 36 · `core_bloom_order` | Üç taş uyanmadan çiçek konuşmaz. | Taçlardaki noktaları say; taşların sırası o sayılarda saklı. | Perdeyi Gölge Atılması ile aş; sıra dört, bir, iki. |
| 37 · `core_entry_echo` | Kristale giden yolu bir kapı kesiyor. | Sunak yankını kaydeder; kapı bir plakanın ağırlığına bağlı. | Sunağa dokun, plakaya yürü, yankın plakadayken kapıdan geç. |
| 37 · `core_defense` | Çekirdek kristali dalga dalga gölge çağırıyor. | Gölgeler iki uçtan kristale yürür. Kristalin başında dur, onları kes. | Kristale dokun, üç dalgayı kes. Kristal beş darbe taşır. |
| 01A · `awakening_s_room_corpse` | Raf dört şey ister; ilki beden. | Dikene dokun; bedenin soldaki plakada kalsın. | Dikende öl; bedenin ilk plakayı tutsun. |
| 01A · `awakening_s_room_echo` | İkinci ağırlık yankıdan gelir. | Sunağa dokun, plakaya yürü ve orada bekle. | Sunakta kaydı başlat, plakada sekiz saniye dur. |
| 01A · `awakening_s_room_seal` | Mühür yalnız bir kesimle çözülür. | Beden ve yankı plakadayken mührü Ruh Kesimi'yle kır. | Mührün önünde Ruh Kesimi'ni kullan. |
| 01A · `awakening_s_room_cross` | Kırmızı çizginin ötesinde bir plaka var. | Gölge Atılması çizgiden geçer; Ayna Tapınağı'nda öğrenilir. | Çizgiye Gölge Atılması ile dal, ötedeki plakada dur. |
| 01A · `awakening_s_room` | Beş sayfa yıl sırasıyla çevrilir. | Duvardaki başlıkların yanında yıllar yazılı; onlara bak. | İlk Gün, Sera, Yasak Raf, Yanlış Sayı, Geç Yansıma. |
