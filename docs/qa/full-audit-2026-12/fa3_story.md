# FA-3 · Hikâye, Diyalog, Lore, Karakter Tutarlılığı ve AI Slop Denetimi

- **Proje:** THE ROOM REMEMBERS (`Godot 4.7.2`, sürüm `v1.20.9`)
- **Denetim kapsamı:** `data/dialogue/*.json` (21 dosya), `scenes/rooms/*.tscn` (47 oda metinleri ve kapı bağlantıları), `scripts/story/*.gd`, `scripts/keeper/keeper_controller.gd`, `scripts/autoload/{room_manager,puzzle_manager,echo_manager,ending_manager,game_state,death_manager,curse_manager,soul_manager}.gd`, `scripts/world/*.gd`, `scripts/ui/{journal_ui,credits_data,region_title_card,possession_overlay,title_screen}.gd`, `scripts/main.gd`, `README.md`, `docs/superpowers/specs/{torimon-v3-spec,2026-11-11-uc-saatlik-hikaye-design}.md`.
- **Önceki turlar dikkate alındı:** `docs/qa/slop-audit/{an1_dialogue,an1_verify,dialogue_changes,neon_dialogue_changes}.md` satır düzeyinde 150+ doğallaştırma/yazım düzeltmesi yapmıştır. Bu rapor o düzeltmeleri tekrar etmez; **hâlâ açık kalan yapısal olay örgüsü deliklerine, zaman çizelgesi ve karakter tutarsızlıklarına, tempo/final sorunlarına ve önceki yamalardan doğan yeni çelişkilere** odaklanır.
- **Özet dağılım:** **34 bulgu** — **9 P0** (olay örgüsü/kanon çöküşü), **15 P1** (ciddi yapısal/karakter/tempo/slop sorunu), **10 P2** (küçük satır düzeyi kusur).

---

## 1) Mevcut Hikâyenin Oyun Sırasıyla Özeti (Gerçek Kapı Akışı)

Oyun `RoomManager.PROGRESS_ORDER` ve sahne kapı bağlantılarına göre **37 ana yol odası + 10 çıkmaz yan oda = 47 oda** üzerinden ilerler. Bir oyuncunun baştan sona gördüğü hikâye sırasıyla şöyledir:

1. **ODA 01 · Uyanış (`awakening`):** Noroi eski bir yatakta uyanır, nerede olduğunu bilmez. Durmuş cep saatini (3:14) ve taze bir kırmızı çiçeği görür. Henüz hiç ölmemiş olmasına rağmen bir notta *"Kristale dokunursam ölürüm. Bedenim plakayı tutar."* der; taşı ve kendi cesedini plakalara bırakıp sağ kapıyı açar. *(Not: Sol-ortadaki yan kapıdan `awakening_balcony` hemen açıktır; `awakening_s_room` 8 köşe + Gölge Atılması ister.)*
2. **ODA 02 · Gözlem Balkonu (`awakening_balcony`) ve ODA 02A · İlk Bedenler Mahzeni (`awakening_crypt`):** Dürbün tesisin boşlukta asılı olduğunu ve *"dışarısı yok"* gerçeğini gösterir; beyaz önlüklü, yüzü kazınmış bir figür belirir. Yırtık fotoğrafta Noroi'nin yanında yüzü silinmiş biri ve *"Sesini kaybetmeyeceğim"* notu vardır. Yetenek kilitleri `v1.20.6`'da kaldırıldığı için oyuncu hemen burada S.'nin annesine yazdığı *"buradan gökyüzü görünüyor"* mektubunu ve gölgenin *"Anne… Bir an tanıdık geldi"* tepkisini okur. Mahzende başka insanların yataklardaki cesetleri, 1927 kapaklı bekçi defteri ve 3-1-4 halkanın 2. ve 3. haneleri bulunur.
3. **ODA 03 · Kırık Geçit (`awakening_passage`):** Uzak bir siluet (`???`) ilk kez uyarır (*"Dur. Oraya yaklaşma."*). Yarıktan Noroi'nin önceki ölümüne ait kendi sesi gelir ve **3-1-4** sayısını doğrudan verir; halkalar bu sırayla açılır.
4. **ODA 04 · Mühürlü Eşik (`awakening_seal`):** Noroi iki kristalden iki ceset bırakıp kapıyı açar, taş mühre 3-1-4 kodunu girer.
5. **ODA 05 · Nöbet Odası (`awakening_vigil`) ve ODA 05A · Sessiz Çanlar (`awakening_bellroom`):** Perde 1 sonunda `???` ile ilk yüz yüze konuşma yapılır; `???` üç soru sorar (güven puanı) ve bir iz gölgesiyle sağ kapıyı açıp ayrılır. Aynı odadaki Kırık Anı (`memory_uyanis`) Ekim 1921'de *"S., yardımcı"* olarak işe başlama gününü anlatır ve `???` *"İlk günümü hatırlıyorum"* der. Yan oda `bellroom`'da üç çan (Gün-Yas-Gece) sıralama bulmacası vardır.
6. **ODA 06 · Sarmaşık Yolu (`decay_vines`) ve ODA 06A · Kemik Mahzeni (`decay_catacombs`):** Çiçekli cesetle sarmaşık yakılır. Kırık Anı (`memory_decay`) 1923'te seranın çürüyüp kapatıldığını anlatır. Kemik Mahzeni'nde (yan oda) bilinmeyen bir ses Çekirdek anıları yutmaya başlayınca tesisi içeriden kilitlediğini söyler; 1927'de S.'nin ilk çiçeği bulduğu notu çıkar.
7. **ODA 07 · Ağırlık Salonu (`decay_weight`) ve ODA 07A · Sarnıç (`decay_cistern`):** Taş + cesetle kapı açılır. Yan oda Sarnıç'ta su vanalarıyla 3 günlük sayfası toplanır; `???` sayfaların *"altmış sekiz yıl önce"* yazıldığını ve buraya *"birinden kaçarken yürüyerek geldiğini"* söyler.
8. **ODA 08 · Sera (`decay_greenhouse`):** `???` cam arkasından ortak mührü tutar, Noroi doğru saksının dikeninde ölür. Camda bahçe sırası (7-2-9) yazılıdır. `???`, seranın *"kendisinden de eski"* olduğunu söyler ve çıkarken *"İlerideki duvarda beni aşman gerekecek"* diye uyarır.
9. **ODA 09 · Çatlak Duvar (`decay_shilda_wall`):** `???` aniden düşmanlaşır (*"Geçmene izin vermem, darbeme dayan"*), ardından kendi saldırı taktiğini tarif edip (*"Gözlerim kızarınca atıl, son adımda kenara çekil"*) Noroi'ye hücum eder. Duvar yıkılınca *"Affet, seni incitmek istemedim"* der. Duvarın arkasında Noroi'nin her ölümü için saklanmış kırmızı çiçekler ve `awakening_crypt` kısayolu vardır.
10. **ODA 10 · Solmuş Bahçe (`decay_garden`) ve ODA 10A · Kök Damarları (`decay_rootworks`):** Çiçek dizisi (7-2-9) ile Arşiv kapısı açılır. Çiçeğe veya `???`'e dokunulursa isim sahnesi oynar ve adının **Shilda** olduğu öğrenilir (ancak bahçe bu sahne tetiklenmeden de geçilebilir). İsimden hemen sonra Shilda'yla tekrar konuşulursa erken bir güven diyaloğu tetiklenip *"O zaman Çekirdek'e git. Mührü birlikte kıralım."* diyebilir. Yan oda `rootworks` Su-Kök-Çiçek sıralama şablonundadır.
11. **ODA 11–13 · Hafıza Kütüphanesi (`library_hall`, `library_witness`, `library_clockroom`):** Arşivci Noroi'yi adıyla tanır, Kurucu hakkında biri kurtarıcı biri kilitleyen iki çelişkili kayıt olduğunu söyler. Üç Tanık'ta saat-çiçek-mühür yankıları (2-5-1) mührü açar. Saatler Odası'nda 1927 (3), 1995 (9) ve bugün (6) kadranları çözülür; yüzü silinmiş grup fotoğrafında *"Araştırma Yardımcısı S."* yazar, Noroi *"Bu kadın kim?"* diye sorar. Kırık Anı (`memory_kutuphane`) 1924–1925'te S.'nin saat odasında eksik deney sayfalarını bulduğunu anlatır.
12. **ODA 14–16 · Unutulmuş Sayfa (`library_page`), Üst Raflar (`library_upper_stacks` + `library_archive_vault`), Yasak Kanat (`library_forbidden_wing`):** Dağınık 3 olay kartı (Deney → Kapı → Mühür) dizilir; Shilda sayfayı kazıyanın kendisi olmadığını, kopyasını sakladığını söyler ve yetki kaydı için deney hücrelerine yollar. Üst Raflar'da Arşivci Noroi'ye *"on dört"* diye seslenir, *"Ses Arşivi Projesi — kayıp bir sesi saklamak"* notu bulunur. Yan oda `archive_vault` Nisan 1927 mühür / Temmuz düzeltme / Kasım kapatma kayıtlarını içerir. Yasak Kanat'ta **Ruh Kesimi** yeteneği ve **1. Mühür Parçası** alınır; deney başarısız olursa S.'nin kayıtları tutacağı protokolü okunur.
13. **ODA 17 · Okuma Hücresi (`library_reading_cell`):** Duvar 1927 gecesine kadar gün çentikleriyle doludur, altında oyuk bir `S.` harfi ve kurumuş çiçek vardır. Shilda *"Böyle döndüm, gölge olarak"* der.
14. **ODA 18–19 · Gözlem Hücreleri (`experiment_cells`) ve Kabul Odası (`experiment_intake`):** A ve B hücreleri yetki kodunun ilk iki hanesini (4, 1) verir; opsiyonel C hücresi *"Denek 14: Noroi"* kaydını açıklar. Kabul Odası'nda 1995 tarihli kabul dosyası (3. hane: 8), Noroi'nin *"kendi isteğiyle"* imzaladığı form, 13 önceki denek satırı ve Shilda'nın *"kabul günü katladığı"* palto bulunur.
15. **ODA 20–21 · Yankı Devresi (`experiment_circuit` + `experiment_twin_lab`) ve Yetki Masası (`experiment_authority`):** Yankı sunağıyla devre tamamlanır; Kırık Anı (`memory_deney`) 1926'da S.'nin yanlış bir sayıyı müdüre gösterdiği için odanın kilitlendiğini anlatır. Yetki Masası'nda 4-1-8 kodu girilir; Shilda 1927'den beri 68 yıl geçtiğini, Noroi'nin 1995'te geldiğini söyler (`shilda_past_discovered`).
16. **ODA 22–24 · Karantina (`experiment_quarantine`), Ruh Damarları (`experiment_core_conduit`), Gözlem Camı (`experiment_observation`):** Karantinada ölü bedenlerin laneti emdiği ("paratoner") raporu okunur. Kanalda Çekirdek'in anıları yakıt gibi çektiği kayıtlıdır. Gözlem Camı'nda projektörle Shilda yankısı oynar; masadaki kurşun kalem notu *"Denek 14 öldü. On ikinci uyanış: hafıza sıfır"* der. Shilda *"Ben de insandım. Bu camın ardında çalışırdım"* itirafını yapar, Noroi şaşırır. Dosyada *"Denek 14 gönüllüdür"* yazar ama nedeni bilinmez.
17. **ODA 25–27 · Ayna Geçidi (`mirrors_reverse`), İki Yankı (`mirrors_dual`), Bedenler Galerisi (`mirrors_gallery`):** Ters kontrollerle geçit aşılır. `memory_aynalar` Mart–Haziran 1927'de S.'nin yansımasının geç kaldığını anlatır. Bedenler Galerisi'nde bir duvar Noroi'nin ölü bedenlerini (*"Her camda başka bir ben var"* + sabit *"Duvar üç beden sayıyor"*) gösterirken, yanındaki nesne camlarda *"senden önce on iki ölüm, on iki kişi"* olduğunu söyler.
18. **ODA 28–30 · Kırılmayan Ayna (`mirrors_unbroken`), Yansıma Labirenti (`mirrors_labyrinth` + `mirrors_inverse_hall`), Ayna Tapınağı (`mirrors_shrine`):** Noroi Shilda'yla yüzleşir (gerçek ölüm sayısını söyler; güven puanına göre barışır ya da mesafeli kalır). Labirentte önceki döngüden Yansıma konuşur, kırık aynada Noroi yüzünü yaşlı görür. Tapınakta **Gölge Atılması** ve **2. Mühür Parçası** alınır.
19. **ODA 31 · 1927 Gecesi (`mirrors_1927` — ana yolda zorunlu):** 1927 gecesi oynar; Shilda çığlık atan kadının kendisi olduğunu, camın ardındakinin yüzünü hiç görmediğini ve kapıyı onun kilitlediğini söyler. Ardından **X canlı olarak** Noroi'ye seslenir (*"Not: denek geceyi izledi"*, *"İzlemeye devam edeceğim"*, *"Belgedeki imzamı bile kazıttım"*, *"X yeter"*).
20. **ODA 32–36 · Çekirdek Bölgesi (`core_threshold`, `core_ascent`, `core_seal_chamber`, `core_memory_vault` + `core_last_record`, `core_bloom_garden`):** Eşik'te Shilda ilişkisi geriye sarar gibi *"Hayır. Henüz bilmiyorsun."* der. Son Merdiven iki yetenek + yankı ile aşılır. Mühür Odası'nda 3 bağ kesilir. Hafıza Kasası'nda (`truth_seen`) 1927–1995–Son sırasıyla Denek 14'ün kabul gecesi *"uyanmadığı, yatağa yatırıldığı, ruhunun emilmediği"* okunur. Yan oda `core_last_record`'da X'in final repliğini aynen tekrar eden *"Son Notu"* yer alır. Çiçek Bahçesi'nde 4-1-2 taç dizisiyle Shilda'yla barışılır (`trusted_keeper`). *(Ayrıca bu noktadan önce 8 köşe toplandıysa `awakening_s_room` "Epilog" odası açılabilmektedir.)*
21. **ODA 37 · Çekirdek (`core`) ve Tek Final (`FinalSequence`):** Noroi kristali 3 dalga düşmandan korur, sonra Ruh Kesimi ile ana mührü kırar. Shilda insan formuna döner, çıkış ışığı açılır. Hemen ardından hiç kurulmamış "Parçalanmış Ruhlar" hükmü okunur. Karanlıktan **X** çıkar; Shilda *"Yaşıyorsunuz… O gün bir kaza değil miydi?"* diye şaşırır. X her şeyin deney olduğunu söyler, `BOYUT 01–04` ekranlarını açar, Noroi'nin göğsünden kırmızı bir çekirdek parçası söküp alır ve karanlık geçitten ayrılır. Noroi ve Shilda *"Geri dönemeyiz / Yine de yürü"* der; **BÖLÜM I SONU** ve **"BÖLÜM II — yakında"** çıkar.

---

## 2) Yapısal Sorunlar (Büyük Resim Analizi)

Önceki satır düzeltme turları (AN1/V1/DLG-1/DLG-2 ve `v1.20.9` Neon turu) tek tek cümlelerdeki terapi dilini ve yazım hatalarını temizlemiş, ancak **oyunun hikâyesini okunaksız ve "saçma" kılan 7 ana yapısal kırık** yerli yerinde kalmıştır (hatta bazı yerel yamalar yeni çelişkiler doğurmuştur):

### 2.1. Üç Farklı Oyunun Birbirine Yamalanmış Zaman Çizelgesi (1921–1927–1995)
Oyunda birbiriyle bağdaşmayan üç ayrı tarih katmanı çarpışıyor:
- **Katman 1 (v3 Kanon / Final):** Boyut **1927**'de kuruldu, aynı yıl büyük deney/felaket oldu, X baygın Shilda'yı içeride bırakıp dışarı kaçtı, tesis 68 yıl terk edilmiş lanetli bir harabeye döndü, **1995**'te Noroi girdi.
- **Katman 2 (Kırık Anılar & Arşiv & Mahzen):** Shilda **Ekim 1921**'de işe girdi, 1923–1926 arası Sera/Kütüphane/Gözlem odasında çalıştı; sonra 1927'nin neredeyse **her ayında** başka bir "kapanış" oluyor: **Nisan 1927** (mühür vuruldu), **Haziran 1927** (son kayıt tarihsiz, elleri titriyordu), **Temmuz 1927** (son iş düzeltildi), **Kasım 1927** (kayıt kapatıldı), **2 Aralık 1927** ve **"1927 kışı"** (sayım bitmedi). Ayrıca Shilda seraya *"Bu sera benden de eski"* diyor. "1927 Gecesi" tam olarak ne zaman oldu, mühür Nisan'da vurulduysa Aralık'ta kim kayıt tutuyordu, belli değil.
- **Katman 3 (Deney Bölgesi — 1995'te İşleyen Bürokrasi):** 1995'te gelen Noroi için resmî **kabul formu**, **"kendi isteğiyle" imza**, 13 kişilik kabul defteri, askıda katlı palto, **kurşun kalemle 12. uyanış gözlem notu** ve *"oturmak yasaktı, notlar ayakta tutulurdu"* kuralı var! X 1927'de kaçtıysa ve tesis 68 yıldır kilitli bir ölüm tuzağıysa, **1995'te Noroi'ye kim kabul formu imzalatıp gözlem masasında kurşun kalemle nöbet tuttu?** `v1.20.9`'daki yama bunu çözmek yerine Shilda'ya *"Gölgeyken de [palto] katlanır. Uzun sürer, o kadar."* dedirterek absürtleştirmiş.

### 2.2. Final Sürprizinin 6 Oda Önceden Öldürülmesi ve Shilda'nın Hafıza Kaybı
`mirrors_1927` artık ana yolda **zorunlu** bir oda. Orada Shilda hem 1927 gecesi kapıyı camın öte yanından X'in kilitlediğini söylüyor, hem de X **canlı olarak** Noroi'yle konuşup *"İzlemeye devam edeceğim, imzamı bile kazıttım, X yeter"* diyor. Üstelik Shilda hem burada hem `core_memory_vault`'ta *"Yüzünü hiç görmedim"* diyor — 6 yıl araştırma yardımcılığını yaptığı adam hakkında! Sonra 6 oda ilerideki finalde X karanlıktan çıkınca Shilda sanki hiçbirini duymamış gibi *"Yaşıyorsunuz… O gün bir kaza değil miydi? Bizi neden kurtarmadınız?"* diye hayrete düşüyor. Finalin tek büyük dramatik dönüm noktası kendi ana yolu tarafından imha edilmiş durumda.

### 2.3. "Reveal-Gate" (Bilgi Sırası) Çöküşü ve Erken İfşalar
`v1.20.6`'da erken odalardaki yetenek kilitleri (`NookLine`, `NookVein`) kaldırıldı, ancak bu köşelere yazılmış **geç oyun ifşa metinleri** olduğu gibi bırakıldı. Sonuç:
- Oyuncu **ODA 02 (`awakening_balcony`)**'de — yani oyunun ilk 5 dakikasında — *"1927"*, *"Araştırma Yardımcısı S."* ve `???`'in annesini hatırlayan eski bir insan olduğunu okuyor.
- **ODA 05 (`awakening_vigil`)** ve **ODA 06 (`decay_vines`)** Kırık Anılarında `???` kendi 1921/1923 insan anılarını doğrudan sahipleniyor.
- **ODA 07A (`decay_cistern`)**'da `???` *"Altmış sekiz yıl önce"* bilgisini veriyor.
- **ODA 10 (`decay_garden`)** veya **ODA 12**'de Shilda'ya ikinci kez dokunulunca (`keeper_controller.gd:607`) *"O zaman Çekirdek'e git. Mührü birlikte kıralım."* repliği **25 oda erken** ateşleniyor.
- **ODA 15 (`library_upper_stacks`)**'te Arşivci Noroi'ye *"on dört"* diyor.
- Buna karşın **ODA 13 (`library_clockroom`)** ve **ODA 24 (`experiment_observation`)**'te Noroi hâlâ *"Bu kadın kim?"*, *"Kimdin sen burada? İnsandın demek."* diye şaşırıyor; oyuncu 20 odadır bildiği şeyi karakterin yeni anlamasını izliyor.

### 2.4. Ana Slogan ("Sen Unutursun. Oda Hatırlar.") ve Ölüm Sayılarının Çöküşü
- **Hafıza sıfırlanmıyor:** Noroi her ölümde yatakta *"Neredeyim? Bir şeyi unuttum."* diyor ama 5 saniye sonra önceki yaşamında gördüğü Shilda'nın adını, kabul kaydındaki çiçeği, yetki masasındaki kazınmış imzayı ve kaç kez öldüğünü kesintisiz hatırlıyor. Oyun boyunca hafıza sıfırlanması yalnızca 314 kodu ve cep saatinde işliyor; geri kalan 45 odada Noroi sıradan bir dedektif gibi ilerliyor.
- **Sayılar birbirini yalanlıyor:** Noroi'den önce kaç kişi öldü? `experiment_intake` **13** diyor, `mirrors_gallery` **12** diyor, `experiment_authority` **çok fazla / sayısız** diyor. "12" kimin sayısı? `experiment_observation` **Noroi'nin 12. uyanışı** diyor, `mirrors_gallery:gallery_count` **Noroi'den önceki 12 kişi** diyor, aynı odadaki `MirrorWall` ise sabit **"Duvar üç beden sayıyor"** diyor, duvar etiketi ise canlı ceset sayısını (`0..3`) gösteriyor!

### 2.5. Karakter Yayları: Sebepsiz Çatışmalar ve Kimliksiz Kahraman
- **Noroi:** Eski (pre-v3) hikâyedeki "kayıp bir sesi saklamak isteyen kurucu" kimliği silinmiş ama artıkları (`awakening_balcony` yırtık fotoğraf: *"Sesini kaybetmeyeceğim"*, *"Ses Arşivi Projesi"*) temizlenmemiş. Yeni hikâyede ise 1995'te neden *"kendi isteğiyle"* geldiği 3 kez sorulup hiç cevaplanmıyor. İlk odada hiç ölmeden intihar etmeyi olağan karşılıyor; oyun boyunca kişisel bir arzusu, korkusu veya karakter sesi yok.
- **Shilda:** Fiziksel mi yoksa hayalet/gölge mi olduğu belirsiz (*"gölgenin yansıması olmaz, gölge ağlamaz, gölgeyken palto katlanır"* ↔ *"ellerim, tırnak izlerim, sargım, vurduğun yer sızlıyor"*). Duygusal yayı da zikzak çiziyor: Oda 08'de yardım edip *"ilerideki duvarda beni aşman gerekecek"* diyor, Oda 09'da sebepsiz yere saldırıp kendi saldırısını nasıl atlatacağımızı anlatıyor, Oda 10'da ilk kez tanışıyormuş gibi davranıyor, Oda 28'de barışıp Oda 32'de tekrar *"Hayır. Henüz bilmiyorsun."* diyerek soğuyor.

### 2.6. Tempo Yorgunluğu ve "Klonlanan" 6 Derin Yan Oda
47 odaya çıkılırken eklenen 6 derin yan oda (`bellroom`, `rootworks`, `archive_vault`, `twin_lab`, `inverse_hall`, `last_record`) tamamen aynı bulmaca-kâğıt şablonunu kopyalıyor: 3 adet sırf mekanik sıra tarif eden sahte belge + 3'lü ağırlık kapısı + 3 adımlı sıra sunağı + süreli `EchoTrial`. Bu odalar anlatıya derinlik katmak yerine oyuncuya "oyun tasarımcısının bulmaca kılavuzunu belge kılığında okuma" yorgunluğu veriyor.

### 2.7. Finalin Kurulumsuz (Unearned) Dönüm Noktaları
- **Çekirdek Parçası:** Finalde X'in Noroi'nin göğsünden söküp aldığı kırmızı parça, önceki 46 odanın hiçbirinde kurulmamış (spec'teki "ruh sabitleme deneyleri" kayıtları yazılmamış).
- **Parçalanmış Ruhlar Yargısı:** Oyunda hiçbir diyalogda anlatılmayan 9 düşman kıvılcımı, finalin en duygusal anında Shilda'nın *"Hepsini getirmedin. Kalanlar sonsuza dek dolaşacak."* suçlamasıyla sahneyi kesiyor.
- **Kapanış belirsizliği:** X parçayı alıp gittikten sonra ne çıkış kapısının akıbeti ne Noroi'nin artık ölümlü hâle gelmesi konuşuluyor; sahne boşlukta bitiyor.

### 2.8. Yapısal AI Slop: "Metronom İkili Cümle" ve "Tutorial Ağız"
Önceki turlar bariz terapi dilini temizlemiş olsa da, **metnin iskeletindeki yapaylık** sürüyor:
- `data/dialogue/*.json` içinde Shilda'nın **122 repliğinin 111'i (%91,0)** birebir `[Kısa cümle 1]. [Kısa cümle 2].` ritminde! Neredeyse her etkileşim nesnesi aynı 6 satırlık şablonla ("Noroi nesneyi betimler → Shilda 2 cümlelik kuru aforizma atar → Noroi soru sorar → Shilda konuyu kapatır") yazılmış.
- Karakterler onlarca yerde 4. duvarı kırıp mekanik kılavuz okuyor (*"Çiçek kaynağı tükenmez; ölünce yine alırsın"*, *"Dar olanın üstünden atıl (X)"*, *"Gördüğüm her odaya haritadan geçebilirim"*, *"Gözlerim kızarınca atıl"*, *"+%10 Berraklık"*).

---

## 3) Bulgu Listesi (Yapısal ve Satır Düzeyi)

### FA3-001 [P0] `mirrors_1927` canlı X diyaloğu ve "yüzünü hiç görmedim" çelişkisi final sürprizini yok ediyor
- **Kategori:** olay örgüsü / tutarlılık
- **Konum:** `data/dialogue/mirrors_1927.json` (`echo[7-15]`, `night_window[2-5]`), `data/dialogue/core_memory_vault.json` (`vault_dust[1-3]`), `scenes/rooms/core_last_record.tscn:208` ↔ `scripts/story/final_sequence.gd:88-124`
- **Mevcut metin:**
  - `mirrors_1927.json` (`echo[8-15]`): `@shilda: "Yüzünü hiç görmedim. Sadece sesini duydum."` → `X: "Not: denek geceyi izledi, müdahale etmedi."` → `Noroi: "Seni duyuyorum, kimsin sen?"` → `X: "İzlemeye devam edeceğim."` → `X: "Belgedeki imzamı bile kazıttım."` → `X: "Adım gerekmez. X yeter."`
  - `mirrors_1927.json` (`night_window[3-5]`): `@shilda: "İki. Ben ve camın ardındaki."` → `@shilda: "Kilit sesi camın öte yanından geldi. Sonra ışık söndü."`
  - `core_last_record.tscn:208`: `"Her şeyi kaydettim; bırakmadım, izledim."`
  - `final_sequence.gd:92-103`: `Shilda: "Kurucu…?"` → `"Yaşıyorsunuz…"` → `"Yıllarca sizi aradım."` → `"O gün bir kaza değil miydi?"`
- **Sorun:** (1) `mirrors_1927` ana yolda zorunlu bir odadır. Shilda burada X'in kapıyı camın öte yanından kilitlediğini zaten söylüyor ve X'in canlı biçimde Noroi'yle konuşup *"İzlemeye devam edeceğim"* demesine bizzat tanık oluyor. 6 oda sonra finalde *"Yaşıyorsunuz… O gün bir kaza değil miydi?"* demesi tam bir mantık çöküşüdür. (2) Shilda 1921–1927 arası 6 yıl Kurucu/Müdür'ün yardımcısı olarak çalışmışken (`memory_shrine.gd:55` *"Sayıyı müdüre gösterdim"*), *"Yüzünü hiç görmedim"* ve `vault_dust`'ta *"yüzünü hiç göstermedi"* demesi hem geçmişiyle hem finalde X'i tanımasıyla çelişir. (3) `mirrors_1927` bir 1927 yankısıdır; X'in 1995'te izleyen Noroi'ye canlı cevap vermesi yankı kuralını kırar ve final twist'ini bozar. (4) `core_last_record` X'in finaldeki vurucu repliğini (`"Bırakmadım, izledim."`) 2 oda önce tüketir.
- **Önerilen yeni metin veya yapısal çözüm:** `mirrors_1927.json:echo` tamamen **1927'de kaydedilmiş tek yönlü ses yankısına** çevrilmeli: X Noroi'yle konuşmamalı, 1927'deki deney kaydını okurken duyulmalı (*"Kayıt: Çekirdek eşiği aştı. Araştırma Yardımcısı S. içeride. Çıkış mühürlendi — X."*). Shilda *"Yüzünü hiç görmedim"* yerine **o gece camın buğulu/karanlık olduğunu** söylemeli (*"Camın ardında biri vardı, ışık yüzünü kapattı. Kurucu sandım — beni çıkarmaya geldi sandım."*). Böylece Shilda'nın finalde *"O gün bir kaza değil miydi?"* yıkımı tamamen hak edilmiş olur. `core_last_record.tscn:208` de X'in final repliğini spoiler etmeden *"Denek 14 döngüden çıkmadan protokol kapanmaz."* şeklinde sadeleştirilmeli.

---

### FA3-002 [P0] 1921–1927–1995 zaman çizelgesi kırılması: terk edilmiş tesiste 1995'te işleyen bürokrasi
- **Kategori:** tutarlılık / olay örgüsü
- **Konum:** `data/dialogue/experiment_intake.json` (`file`, `coat`, `intake_slip`), `data/dialogue/experiment_observation.json` (`notes`, `obs_stand`, `obs_file`), `scenes/rooms/core_memory_vault.tscn:79`, `scripts/world/memory_shrine.gd:13-72`, `scenes/rooms/library_archive_vault.tscn:73,116`, `scenes/rooms/awakening_crypt.tscn:113-122,184`, `data/dialogue/decay_greenhouse.json` (`greenhouse_roots[1]`)
- **Mevcut metin:**
  - `experiment_intake.json`: `"Kabul kaydı: yıl 1995, numara Denek 14… Kayıtta «kendi isteğiyle» yazıyor, imzalı."` / `@shilda: "Kabul günü ben katlamıştım."` / `@shilda: "Ön yüz kayıt içindi. Arkaya ben çizdim."`
  - `experiment_observation.json`: `"«Denek 14 öldü. On ikinci uyanış: hafıza sıfır.»"` / `@shilda: "Oturmak yasaktı. Notlar ayakta tutulurdu."`
  - `core_memory_vault.tscn:79`: `"Denek 14, kabul gecesi. Kapı içeriden kapandı. Genç bir erkek. Uyanmadı, yatağa yatırıldı, eşyaları sayıldı."`
  - `library_archive_vault.tscn:73,116`: `"Mühür 1927 Nisan'ında vuruldu."` / `"Kayıt Kasım'da kapatıldı. Son iş Temmuz'da düzeltildi."`
  - `awakening_crypt.tscn:113,184`: `"Sayfa: 2 Aralık 1927"` / `"1927 kışı, sayım bitmedi."`
  - `decay_greenhouse.json:greenhouse_roots[1]`: `@shilda: "Bu sera benden de eski."`
- **Sorun:** (1) Kanona göre tesis **1927**'de felaketle kapanmış ve X kaçmıştır. Buna rağmen **1995**'te Noroi'nin resmî kabul formu, imzalı gönüllülük beyanı, katlanan paltosu ve masasında kurşun kalemle 12. uyanışını sayan gözlem notu var — üstelik `core_memory_vault` aynı gece için *"Uyanmadı, yatağa yatırıldı"* diyerek *"kendi isteğiyle imzalı"* kabulle çelişiyor. (2) 1927 içinde dört ayrı kapanış tarihi çakışıyor: Nisan'da mühür vurulup Haziran'da son kayıt yarıda kesildiyse Temmuz/Kasım/2 Aralık/1927 kışı kayıtlarını kim yazdı? (3) 1921'de yetişkin çalışan olan Shilda için 1920'lerde kurulan sera nasıl *"benden de eski"* olabilir?
- **Önerilen yeni metin veya yapısal çözüm:** Tek bir kanonik kronoloji sabitlenmeli:
  - **1921–1927 (Haziran):** Tesis normal dünyada ya da ilk deney aşamasında işler; S. asistan olarak çalışır. **17 Haziran 1927 Gecesi** Çekirdek felaketi ve mühürlenme gerçekleşir (tüm 1927 tarihleri Haziran öncesi ve sonrası olarak hizalanmalı; Nisan/Temmuz/Kasım/Aralık 1927 kayıtları 1925–1927 baharına veya Shilda'nın kilitlendikten sonraki yalnız kayıtlarına bağlanmalı).
  - **1995 (Noroi'nin girişi):** 1995'te içeride "bürokratik kabul ekibi" yoktur; X, Noroi'yi **dış dünyadaki kabul kliniğinde/geçit girişinde** imzalatıp boyuta göndermiştir (veya tesisin otomatik Çekirdek terminali yeni girenleri numaralandırıyordur). Gözlem masası kurşun kalem notları da ya Shilda'nın eski 1926 gözlemlerinden kalma ya da X'in dış gözlem terminalinden düşen **otomatik çıktı** olarak çerçevelenmeli. `greenhouse_roots[1]` *"Bu sera ilk günden beri burada."* yapılmalı.

---

### FA3-003 [P0] "12 / 13 / 3 / sayısız" sayı karmaşası — `mirrors_gallery` tek odada 4 çelişkili sayı üretiyor
- **Kategori:** tutarlılık / olay örgüsü
- **Konum:** `data/dialogue/mirrors_gallery.json` (`reflections[0]`, `gallery_count[0-5]`), `scenes/rooms/mirrors_gallery.tscn:49,51,155`, `scripts/world/ordered_relic.gd:68`, `scripts/world/room_polish.gd:151`, `data/dialogue/experiment_observation.json` (`notes[1,8]`), `data/dialogue/experiment_intake.json` (`intake_ledger[0]`), `scripts/story/story_beat.gd:264`
- **Mevcut metin:**
  - `experiment_intake.json`: `"Bu kabul defterinde on üç satır dolu. On dördüncüsü benim."` (**13** önceki denek)
  - `experiment_observation.json`: `"«Denek 14 öldü. On ikinci uyanış: hafıza sıfır.»"` / `@shilda: "On iki kez. On ikisinde de camın bu yanındaydım."` (**12** = Noroi'nin uyanışları)
  - `mirrors_gallery.json` (`reflections[0]`): `Noroi: "Her camda başka bir ben var. Hepsi ölmüş."` (Camlar = **Noroi'nin bedenleri**)
  - `ordered_relic.gd:68` (`mirrors_gallery.tscn:49 count_line = true`): `Noroi: "Duvar üç beden sayıyor. Üçü de benim."` (Sabit **3** — oysa `room_polish.gd:151` duvarda canlı `Beden: %d` [0..3] gösteriyor!)
  - `mirrors_gallery.json` (`gallery_count[1,5]`): `@shilda: "Senden önce on iki ölüm. Her biri bir camda kaldı… On iki kişi."` (Camlar = **Noroi'den önceki 12 kişi**!)
  - `story_beat.gd:264`: `Noroi: "Sen sevindin. Ben %s kez öldüm."` (Gerçek ölüm sayacı — örn. 18!)
- **Sorun:** Önceki `v1.20.9` düzeltmesinde `gallery_count` *"12 önceki kişi"*ye çevrilirken aynı odadaki `reflections` (*"Her camda başka bir ben var"*), `ordered_relic.gd:68` (*"Duvar üç beden sayıyor"*), `experiment_observation` (*"Denek 14… On ikinci uyanış"*) ve `experiment_intake` (*"on üç satır dolu"*) unutulmuş. Sonuç: Oyuncu Bedenler Galerisi'ne girince hem 3, hem 12 başka kişi, hem "her camda ben", hem gerçek ölüm sayısıyla yüzleşiyor; hiçbir sayı tutmuyor.
- **Önerilen yeni metin veya yapısal çözüm:** Tek bir matematik kuralı belirlenmeli:
  1. **Önceki denekler:** Kabul defterinde **13** kayıtlı denek vardır (68 yılda kayıtsız girenlerle birlikte "çok fazla insan"). `gallery_count`'ta "12 kişi" kaldırılmalı.
  2. **Noroi'nin ölümleri:** Sabit `"on iki"` her yerden kaldırılıp **oyuncunun gerçek `{deaths}` sayısına** (veya *"onlarca kez"* / *"saymayı bıraktım"* gibi belirsiz ifadeye) bağlanmalı.
  3. **`ordered_relic.gd:68`:** Sabit `"Duvar üç beden sayıyor"` yerine aktif ceset sayısını (`CorpseManager`) ya da toplam ölüm sayısını (`deaths`) dinamik okumalı (ceset 0 ise *"Duvar soğuk ama izler duruyor."*).

---

### FA3-004 [P0] ODA 02 ve ODA 05'te tüm Shilda/1927/S. gizeminin erken patlaması (reveal-gate çöküşü)
- **Kategori:** ipucu sırası / olay örgüsü
- **Konum:** `scenes/rooms/awakening_balcony.tscn:160-169`, `scenes/rooms/awakening_crypt.tscn:168-186`, `scenes/rooms/awakening_vigil.tscn:221`, `scripts/world/memory_shrine.gd:13-36`, `data/dialogue/decay_cistern.json` (`diary[3]`) ↔ `data/dialogue/library_clockroom.json` (`clock_photo`), `data/dialogue/experiment_observation.json` (`notes[3-5]`)
- **Mevcut metin:**
  - `awakening_balcony.tscn:168` (ODA 02, kilitsiz!): `"Altında: “Burası bana ev gibi. İmza: Araştırma Yardımcısı S.”"` → `Shilda (???): "Anne… Bir an tanıdık geldi, sonra dağıldı."`
  - `memory_shrine.gd:17,23` (ODA 05, kilitsiz!): `"Ekim 1921. Kapıdaki görevli adımı deftere yazdı: S., yardımcı."` → `???: "İlk günümü hatırlıyorum. Anahtarı kaybettim; defteri değil."`
  - `decay_cistern.json:diary[3]` (ODA 07A, kilitsiz!): `@shilda: "Altmış sekiz yıl önce yazılmış."`
  - 22 oda sonra `experiment_observation.json:notes[3-5]` (ODA 24): `Noroi: "Kimdin sen burada?"` → `@shilda: "Ben de insandım."` → `Noroi: "İnsandın demek."`
- **Sorun:** `v1.20.6`'da yetenek kilitleri erken odalardan silindiği için oyuncu **oyunun 2. odasında** (daha gölgeyle yüz yüze bile gelmeden, adını bilmeden) `???`'in 1927'den kalma, annesi olan "Araştırma Yardımcısı S." adlı bir insan olduğunu öğreniyor. ODA 05 ve ODA 06'da Kırık Anılar bu ifşayı iyice açık ediyor. Ardından ODA 13'te Noroi'nin *"Bu kadın kim?"*, ODA 24'te *"İnsandın demek"* diye şaşırması tamamen saçma ve kopuk duruyor.
- **Önerilen yeni metin veya yapısal çözüm:** Erken odalardaki (`awakening_balcony`, `awakening_crypt`, `decay_catacombs`, `decay_cistern`, `awakening_vigil`, `decay_vines`) köşe kayıtları ve Kırık Anılar ya:
  - **(A) Yapısal çözüm (önerilen):** Kırık Anılar ve `NookRecord` Shilda tepkileri `GameState.has_story_flag(&"shilda_past_discovered")` öncesi **yansız/imâlı** versiyonunu oynatmalı (örn. *"Anne…"* yerine sessizlik veya sadece Noroi'nin okuması; `memory_shrine.gd` Shilda repliği sadece `shilda_past_discovered` sonrası ya da imâlı verilmeli),
  - **(B)** ya da `NookRecord` erken odalarda `Araştırma Yardımcısı S.` ile gölge arasındaki bağı **doğrudan gölge tepkisiyle birleştirmemeli** (gölge o satırda konuşmamalı). `decay_cistern`'deki *"Altmış sekiz yıl önce"* repliği de *"Çok eski. Mürekkep yine de silinmemiş."* şeklinde zamansızlaştırılmalı.

---

### FA3-005 [P0] Shilda'nın Perde 2/3'te (25 oda erken!) "O zaman Çekirdek'e git" demesi
- **Kategori:** tutarlılık / ipucu sırası
- **Konum:** `scripts/keeper/keeper_controller.gd:606-619` ↔ `scripts/autoload/ending_manager.gd:30-39`
- **Mevcut metin:**
  - `keeper_controller.gd:607-610`: `if st["weight"] and st["code"] and st["echo"] and not st["trusted"] and not keeper_trust_offered:` → `"Bana… güvenebilir misin?"` → `"…Güveniyorum."` → `"O zaman Çekirdek'e git. Mührü birlikte kıralım."`
  - `keeper_controller.gd:617-618`: `if st["trusted"]: DialogueManager.say(..., "Çekirdek seni bekliyor.")`
- **Sorun:** `EndingManager.prep_status()` içindeki `weight` (`awakening_weight`, ODA 01), `code` (`awakening_memory_code`, ODA 04) ve `echo` (`echoes_seen > 0`, ODA 03) **daha Perde 1'de tamamlanıyor!** Bu yüzden oyuncu ODA 10 (`decay_garden`)'da Shilda'nın adını öğrendikten sonra ona bir kez daha dokunduğunda (veya ODA 12 `library_witness`'ta), henüz Kütüphane, Deney ve Aynalar bölgelerinin hiçbirini görmemiş ve "Çekirdek" adını bile duymamışken Shilda birden bire *"Bana güvenebilir misin? … O zaman Çekirdek'e git. Mührü birlikte kıralım."* diyor! Ayrıca `core` odasının içindeyken bile `trusted` true ise *"Çekirdek seni bekliyor."* diye saçma bir replik veriyor.
- **Önerilen yeni metin veya yapısal çözüm:** `keeper_controller.gd:607` koşulu mutlaka bölge/ilerleme kapısına (`active_room.begins_with("core")` veya `EndingManager.has_both_shards()`) bağlanmalı; bu eski 3-odalı prototipten kalma güven teklifi `core_bloom_garden`'daki asıl uzlaşma sahnesiyle zaten çakıştığı için tamamen kaldırılmalı veya yalnız `core_threshold`/`core_seal_chamber`'da çalışmalı. `core` odasındayken *"Çekirdek seni bekliyor."* yerine *"Kristal burada. Hazırsan yaklaş."* denmeli.

---

### FA3-006 [P0] Shilda isim öğrenme sahnesinin bağlam kopukluğu, kırık Türkçesi ve sessizce atlanabilmesi
- **Kategori:** karakter / olay örgüsü / dil
- **Konum:** `scripts/keeper/keeper_controller.gd:148-154, 767-779`
- **Mevcut metin:**
  - `keeper_controller.gd:768-779`:
    `Noroi: "Ne zamandır orada duruyorsun?"`
    `???: "Buraya geldiğinden beri."`
    `Noroi: "Neden bana?"`
    `???: "Daha önce de birilerinin geldiğini gördüm."`
    `…`
    `Shilda: "Şimdi değil. Oda senden önce konuşur."`
  - `keeper_controller.gd:153-154`: `if late_room and not GameState.is_shilda_named() and String(def["mode"]) == "hidden": GameState.set_shilda_named(true)`
- **Sorun:** (1) Bu sahne aslında oyunun **ilk karşılaşması** için yazılmıştı (`torimon-v3-spec.md §17`). ODA 10 (`decay_garden`)'a taşınınca tamamen koptu: Noroi onunla ODA 05'te 3 soruluk sohbet etti, ODA 08'de birlikte mühür açtı, ODA 09'da duvarı yıkıp dövüştü — sonra ODA 10'da sanki onu uzakta ilk kez görmüş gibi *"Ne zamandır orada duruyorsun?"* diye soruyor! (2) `"Neden bana?"` Türkçede dilbilgisel olarak bozuk/anlamsız (önceki satırda *"izliyorsun"* fiili silinince *"bana"* açıkta kalmış). (3) Oyuncu `decay_garden`'da çiçeğe veya Shilda'ya tıklamadan çiçek dizisini çözüp kapıdan geçebilir; `experiment_cells`'e girince `keeper_controller.gd:154` (çünkü `experiment_cells`'de Shilda `hidden`) **hiçbir sahne oynatmadan** adını sessizce "Shilda" yapar — oyuncu adını nereden öğrendiğini bile anlamaz!
- **Önerilen yeni metin veya yapısal çözüm:** İsim sahnesi `decay_garden`'da arşiv kapısı açıldığında veya odadan çıkmadan önce **otomatik/zorunlu bir durak** olarak tetiklenmeli (sessiz fallback kaldırılmalı). Diyalog da ODA 09 duvar yıkımının **doğrudan devamı** olacak şekilde yeniden yazılmalı:
  - Noroi: *"Duvarı neden geçmemi istemedin?"*
  - `???`: *"Arkasında kalanları görsen bile unutacaksın. Daha önce gelenler de göremedi."*
  - Noroi: *"Sen kaç yıldır buradasın? Bir adın var mı?"*
  - `???`: *"Shilda."*
  - Noroi: *"Ben Noroi."*
  - Shilda: *"Biliyorum."*
  - Noroi: *"Nereden?"*
  - Shilda: *"Bunu sonra anlatırım. Önce kütüphaneye geç."*

---

### FA3-007 [P0] ODA 01'de henüz hiç ölmemiş Noroi'nin ölümsüzlüğünü bilmesi ve yanlış nesne görseli
- **Kategori:** olay örgüsü / tutarlılık
- **Konum:** `scenes/rooms/awakening.tscn:253-259` (`ClockHint`)
- **Mevcut metin:**
  - `texture_path = "res://assets/props/candles.png"`
  - `lines`: `"Noroi|Saat durmuş; çarkların arasında kuru bir leke var."`, `"Noroi|Kristale dokunursam ölürüm. Bedenim plakayı tutar."`
- **Sorun:** (1) Oyunun **birinci odasında**, daha ilk 2 dakikada, henüz tek bir kez bile ölmemiş ve bu boyutun yeniden doğma kuralını bilmeyen bir insan nasıl durup dururken *"Kristale dokunursam ölürüm. Bedenim plakayı tutar."* diyerek bilerek intihar edip dirileceğini varsayabiliyor?! Bu satır oyunun tüm "ilk ölüm şoku" keşfini (spec §16) boşa düşürüyor. (2) Üstelik bu `LorePoint` sahnede **mum** (`candles.png`) görseliyle duruyor ama Noroi *"Saat durmuş; çarkların arasında kuru bir leke var."* diyor (cep saati başka bir düğüm!).
- **Önerilen yeni metin veya yapısal çözüm:** ODA 01'de Noroi bilerek ölmeyi akıl etmemeli; ya ilk ölüm kazara/merakla olmalı (kristalin uyarısı: *"Kırmızı dikenler soğuk ama nabız gibi atıyor. Dokunmak tehlikeli."* — ölünce ve yatakta uyanıp cesedini plakada görünce şaşırmalı: *"Ben… öldüm. Ama bedenim hâlâ orada, plakayı basılı tutuyor!"*), ya da `ClockHint` kaldırılıp mumlar için gerçek bir atmosfer notu yazılmalı.

---

### FA3-008 [P0] Eski pre-v3 hikâyeden kalma havada asılı ana gizem: Yırtık Fotoğraf ve "Sesini kaybetmeyeceğim"
- **Kategori:** olay örgüsü / tutarlılık
- **Konum:** `scenes/rooms/awakening_balcony.tscn:36-41` (`Photo`), `scenes/rooms/library_upper_stacks.tscn:36-38` (`FallenBooks`), `scripts/story/story_beat.gd:162`
- **Mevcut metin:**
  - `awakening_balcony.tscn:38`: `"Noroi|Yırtık bir fotoğraf: iki kişi, biri ben, ötekinin yüzü silinmiş."`, `"Noroi|Arkasında bir not var: “Sesini kaybetmeyeceğim.”"`
  - `library_upper_stacks.tscn:36-38`: `"Noroi|“Ses Arşivi Projesi — kayıp bir sesi sonsuza dek saklamak.”"` / `evidence_body`: `"Çekirdek deneyi kayıp bir sesi saklamak için başlamış."`
  - `story_beat.gd:162`: `"Kayıt|Hafıza koruma deneyi. Amaç: kaybedilenlerin seslerini saklamak."`
- **Sorun:** Eski (pre-v3) senaryoda Noroi kurucuydu ve sevdiği birinin sesini saklamak için deneyi başlatmıştı. v3 kanonunda bu tamamen iptal edilip Noroi "1995'te gelen Denek 14" yapıldı; ancak ODA 02'deki bu çok güçlü kanca (*"fotoğrafta yanımdaki yüzü silinmiş kişi — Sesini kaybetmeyeceğim"*) olduğu gibi bırakıldı! Oyuncu 3 saat boyunca Noroi'nin yanındaki o kişinin kim olduğunu ve sesinin neden kaybedildiğini merak ediyor ama **oyun boyunca bir daha tek kelime bile edilmiyor.** Üstelik `library_upper_stacks.tscn:38`'de `FallenBooks` metninde hiç "Çekirdek" geçmediği hâlde günlük özeti aniden *"Çekirdek deneyi kayıp bir sesi saklamak için başlamış"* diyor.
- **Önerilen yeni metin veya yapısal çözüm:** İki temiz seçenekten biri seçilmeli:
  - **(A) Kanona bağla (önerilen):** Fotoğraftaki yüzü silinmiş kişi, Noroi'nin 1995'te **kendi isteğiyle bu boyuta girmesinin sebebi** yapılsın (ör. kaybettiği kız kardeşi/yakını; X'in dış dünyadaki "kayıp anıları/sesleri geri getirme" vaadine kanıp gönüllü oldu). Böylece hem fotoğraf hem *"Denek 14 gönüllüdür"* gizemi aynı anda mantıklı bir motivasyona kavuşur!
  - **(B) Kesin temizle:** Eğer bu bağ kurulmayacaksa fotoğraftaki *"biri ben"* ve *"Sesini kaybetmeyeceğim"* metni tamamen değiştirilip 1927 tesis personelinin yüzü silinmiş fotoğrafına dönüştürülmeli.

---

### FA3-009 [P0] Finaldeki iki kritik sahnenin (Çekirdek Parçası + Parçalanmış Ruhlar) sıfır kurulumla düşmesi
- **Kategori:** olay örgüsü / tempo
- **Konum:** `scripts/story/final_sequence.gd:85, 116-125, 150-157` ↔ `scripts/autoload/soul_manager.gd`
- **Mevcut metin:**
  - `final_sequence.gd:153-156` (`_souls_verdict`): `Shilda: "Hepsini getirmedin. Kalanlar bu odalarda sonsuza dek dolaşacak."` (veya `"Hepsini getirdin. Senden önce gelenler artık gidebilir."`)
  - `final_sequence.gd:116-120` (`_shard_pull` + diyalog): X Noroi'nin göğsünden kırmızı bir parça söker → `Shilda: "Ona ne yaptınız?"` → `X: "İhtiyacım olan şeyi aldım."`
- **Sorun:** (1) **Çekirdek Parçası:** Spec §6'da *"İlerleyen bölümlerde ruh sabitleme deneyleriyle ilgili kayıtlar bulunur. Finalde Noroi'nin içinde Çekirdek'e bağlı özel bir parça olduğu öğrenilir"* der. Ancak 47 odanın **hiçbirinde** ruh sabitleme deneyinden veya Noroi'nin bedenine yerleştirilen bir parçadan tek satır söz edilmez (yalnız `core_memory_vault`'ta *"Ruhu emilmedi"* yazar). X'in finalde Noroi'nin göğsünden kırmızı ışık söküp alması tamamen havadan inen bir *deus ex machina* oluyor. (2) **Parçalanmış Ruhlar:** Oyun boyunca hiçbir karakter, not veya kayıt "4 odadaki 9 parçalanmış ruhu toplayıp bana getir" demez. Oyuncu düşmanlardan düşen kıvılcımın hikâye anlamını bilmeden finale gelir ve tam "kurtulduk!" anının ortasında *"Hepsini getirmedin, sonsuza dek dolaşacaklar"* diye suçlanıp sahnenin duygusal ritmi kırılır.
- **Önerilen yeni metin veya yapısal çözüm:** (1) Deney bölgesine (`experiment_cells` C hücresi, `experiment_core_conduit` veya `core_memory_vault`) **ruh sabitleme / göğüsteki çekirdek kıymığı** üzerine en az 2 net ipucu eklenmeli; finalde de X *"Sana yerleştirdiğim çekirdek kıymığı olmasaydı ilk ölümünde silinirdin. Şimdi görevi bitti."* diyerek oyuncuya "haaa, bu yüzden yeniden doğuyormuşum!" aydınlanması yaşatmalı. (2) Parçalanmış Ruhlar ya Kütüphane girişinde (`library_hall`) Arşivci/Shilda tarafından kısaca tanıtılmalı (*"Karanlıkta dolaşanlar senden öncekilerin kopmuş parçaları; kıvılcımlarını tutarsan dağılıp kurtulurlar."*), ya da finalin tam çıkış duygusu ortasından alınıp jenerik/sonrası bir değerlendirme satırına taşınmalı.

---

### FA3-010 [P1] `decay_greenhouse` → `decay_shilda_wall` → `decay_garden` hattında Shilda'nın sebepsiz saldırısı ve kendi taktiğini öğretmesi
- **Kategori:** karakter / olay örgüsü / slop
- **Konum:** `data/dialogue/decay_greenhouse.json` (`shared_seal[7]`), `data/dialogue/decay_shilda_wall.json` (`wall_marks[1-5]`), `scripts/world/encounter_zone.gd:60-87`
- **Mevcut metin:**
  - `decay_greenhouse.json`: `@shilda: "Bir beden yeter. Bu serayı birlikte açarız… İlerideki duvarda beni aşman gerekecek. Şimdilik yürü."`
  - `decay_shilda_wall.json`: `@shilda: "Buradan geçmene izin vermem… Öyleyse darbeme dayan. Taş kırılmadan geçemezsin."`
  - `encounter_zone.gd:61-63`: `Shilda: "Dur. Duvarın ardında unutmaman gereken bir şey var. Ama önce göster bana: benden kaçabilir misin? Gözlerim kızarınca atıl. Son adımda kenara çekil."`
  - `encounter_zone.gd:86`: `Shilda: "…Affet. Seni incitmek istemedim."`
- **Sorun:** Bir önceki odada Noroi'ye yardım eden Shilda, neden birden bire *"ilerideki duvarda beni aşman gerekecek"* diyor? Neden ODA 09'da *"geçmene izin vermem"* diye pençe atıp hemen aynı nefeste bir eğitim videosu gibi *"Gözlerim kızarınca atıl. Son adımda kenara çekil."* diye kendini nasıl duvara çarptıracağımızı öğretiyor? Ve duvar yıkılınca *"Affet, incitmek istemedim"* diyerek kendi tehdidini iptal ediyor! Spec §7'ye göre Shilda sebepsiz saldırmaz.
- **Önerilen yeni metin veya yapısal çözüm:** Bu sahneye **mantıklı bir hikâye gerekçesi** verilmeli: Duvarın arkasındaki lanet/kırmızı çiçek odası yaklaşınca **Shilda'nın koruyucu mühür protokolü** (X'in 1927'de bedenine bağladığı koruma refleksi) istemsizce devreye giriyor olsun!
  - `decay_greenhouse`: `"İlerideki koridorda mühür beni zorluyor. Yaklaşırsan kendimi tutamam."`
  - `encounter_zone.gd`: `"Dur… Arşiv kapısına yaklaştın, mühür beni itiyor! Gözlerim kızardığında önümden çekil — yoksa seni ezeceğim!"`
  - Duvar kırılınca: `"…Mühür gevşedi. Zarar vermedim, değil mi?"`
  Bu tek değişiklik hem Shilda'nın karakterini hem duvar kırma mekaniğini hem de *"Affet"* repliğini kusursuzca tutarlı kılar!

---

### FA3-011 [P1] Shilda'nın fiziksel doğası tutarsız: "gölge" mi, "deneyle değişmiş fiziksel Bekçi" mi?
- **Kategori:** tutarlılık / karakter
- **Konum:** `data/dialogue/experiment_intake.json` (`coat[4-5]`), `scripts/story/story_beat.gd:258-261`, `scenes/rooms/library_reading_cell.tscn:49`, `data/dialogue/experiment_observation.json` (`notes[12]`), `data/dialogue/decay_shilda_wall.json` (`wall_marks[1]`), `scripts/keeper/keeper_controller.gd:255-268, 895-896`
- **Mevcut metin:**
  - `experiment_intake.json`: `Noroi: "Gölgeler palto katlamaz."` → `@shilda: "Gölgeyken de katlanır. Uzun sürer, o kadar."`
  - `story_beat.gd:259`: `Shilda: "Gölgenin yansıması olmaz. Ayna yalnız seni görür."`
  - `library_reading_cell.tscn:49`: `Shilda: "Böyle döndüm, gölge olarak."`
  - `experiment_observation.json`: `@shilda: "Gölge ağlamaz. Sadece sesim kısılıyor."`
  - Buna karşılık: duvarda **tırnak izleri** (`wall_marks`), **sargı bezi** ve *"Vurduğun yer hâlâ sızlıyor"* (`keeper_controller.gd:895`), finalde *"Ellerim…"* deyip insan boyuna küçülmesi (`final_sequence.gd:79`).
- **Sorun:** `torimon-v3-spec.md §3` çok net: *"Shilda lanetli değildir, hayalet/gölge değildir; X'in deneyleriyle boyu uzamış, yaşlanması durmuş, mühürlere bağlı fiziksel bir insansı Bekçi'dir."* Oysa oyun içi diyalogların yarısı Shilda'yı kelimenin tam anlamıyla somut olmayan bir "gölge" gibi yazıyor (özellikle `"Gölgeyken de katlanır. Uzun sürer, o kadar."` repliği istemsiz komediye dönüşüyor).
- **Önerilen yeni metin veya yapısal çözüm:** "Gölge" kelimesi yalnız **isim bilinmeden önceki lakap** (Perde 1–2) olarak kalmalı; Shilda asla kendine *"gölgeyim, gölge ağlamaz, gölgeyken palto katlanır"* dememeli. Bunun yerine *"Mühre bağlandığımdan beri…"* / *"Bekçi olduğumdan beri…"* çerçevesi kullanılmalı:
  - `experiment_intake.json:coat[4-5]`: Noroi: *"Bunu ne zaman yaptın?"* → Shilda: *"Seni odaya taşıdıktan sonra. Eski alışkanlık."*
  - `story_beat.gd:259`: *"Aynalar beni göstermiyor. Mühre bağlandığım geceden beri."*
  - `experiment_observation.json:notes[12]`: *"Yıllardır ağlamadım. Sadece sesim kısılıyor."*

---

### FA3-012 [P1] "Sen unutursun. Oda hatırlar." temel kuralının oyunun %90'ında unutulması
- **Kategori:** olay örgüsü / tutarlılık
- **Konum:** `scripts/autoload/death_manager.gd:543-544` ↔ `scripts/story/story_beat.gd:260-264`, `data/dialogue/mirrors_1927.json` (`echo[14]`), `scenes/rooms/` geneli
- **Mevcut metin:**
  - `death_manager.gd:543-544`: `Noroi: "Neredeyim? Bir şeyi unuttum."`
  - `story_beat.gd:260, 264`: `Noroi: "Cebimdeki çiçek senin elinden. Kabul kaydı bunu söylüyor."` / `"Ben sekiz kez öldüm."`
  - `mirrors_1927.json:echo[14]`: `Noroi: "Yetki kaydındaki kazınmış imza… seninmiş."`
- **Sorun:** Oyun oyuncuya her ölümde Noroi'nin hafızasının sıfırlandığını söylüyor ama pratikte Noroi **hiç unutmuyor**: 15 oda önce (ve 8 ölüm önce!) okuduğu yetki kaydını, kabul kaydındaki çiçeği, Shilda'nın adını ve kaç kez öldüğünü kusursuz hatırlıyor. Bir oyuncu *"Hani her ölümde unutuyordu, nasıl 6 oda önceki kabul kaydını ve 8 kez öldüğünü hatırlıyor?"* diye haklı olarak soruyor.
- **Önerilen yeni metin veya yapısal çözüm:** Günlük mekaniği hikâyeye **bilinçli bir köprü** olarak bağlanmalı (tıpkı *Memento* gibi): Noroi her yeniden doğuşta cebindeki **Günlük'ü okuyarak** önceki yaşamların izini sürüyor olsun! (İlk ölüm sonrası bir satır: *"Defter cebimde. El yazısı benim ama bunları ne zaman yazdığımı hatırlamıyorum."*) İlerideki referanslarda da *"Defterde yazıyor…"* / *"Kayıt bunu söylüyor…"* tonuna geçilirse hem ölümde unutma kuralı hem kesintisiz dedektiflik aynı anda %100 mantıklı olur.

---

### FA3-013 [P1] Shilda'nın JSON repliklerinin %91'i aynı "2 kısa cümle" AI metronom şablonunda
- **Kategori:** slop / karakter
- **Konum:** `data/dialogue/*.json` (21 dosyanın tamamı; özellikle `awakening_balcony`, `decay_greenhouse`, `decay_cistern`, `experiment_intake`, `mirrors_gallery`, `core_ascent`)
- **Mevcut metin:**
  - `awakening_balcony.json`: `"Düşme. Seni tutacak halim yok."` / `"Demeyeceğim. Aşağıya bakma."`
  - `decay_greenhouse.json`: `"Dışarıdan her şey canlı görünür. İçeri girince anlarsın."` / `"Senin için ilk değil. Benim için de."` / `"Yol buraya çıkıyor. Benim suçum değil."` / `"Alışma. İleride işin zorlaşacak."`
  - `experiment_intake.json`: `"Ön yüz kayıt içindi. Arkaya ben çizdim."` / `"Eski alışkanlık. Burada her şey kayıt altındaydı."` / `"Teşekküre gerek yok. Yeter ki bu sefer unutma."`
- **Sorun:** Otomatik tarama sonucu Shilda'nın JSON'daki **122 satırından 111'i (%91,0)** tıpatıp `[Cümle 1]. [Cümle 2].` biçiminde. Ayrıca neredeyse her yan nesne diyalogu aynı 6 satırlık LLM şablonunu (Noroi betimler → Shilda 2 cümle yargı → Noroi soru → Shilda 2 cümle kaçamak → Noroi çıkarım → Shilda "Yürü") tekrar ediyor. Tek tek bakıldığında "temiz" görünen cümleler, oyun boyunca art arda gelince **yapay zekâ ritmi** (metronom monotonluğu) yaratıyor ve Noroi ile Shilda aynı sesle konuşuyormuş hissi veriyor.
- **Önerilen yeni metin veya yapısal çözüm:** (1) Her odadaki gereksiz 6–8 satırlık nesne gevezelikleri 2–3 vurucu satıra indirilmeli. (2) İki karakterin ritmi ayrıştırılmalı: **Shilda** tek kelimelik/yarım kesik yanıtlar, suskunluklar ve somut anı kırıntıları kullansın (*"…Bilmiyorum."*, *"Dokunma."*, *"Haziran'dı, hava boğucuydu."*). **Noroi** ise bazen akıcı, tepkisel, tek uzun cümleli veya tereddütlü sorular sorsun; her nesneyi 2 cümlelik belgesel anlatıcısı gibi tarif etmesin.

---

### FA3-014 [P1] 6 derin yan odanın klon şablonu (sıfır hikâye, saf bulmaca talimatı) + kopyala-yapıştır "tartı" hatası
- **Kategori:** tempo / slop / tutarlılık
- **Konum:** `scenes/rooms/awakening_bellroom.tscn`, `decay_rootworks.tscn`, `library_archive_vault.tscn:129`, `experiment_twin_lab.tscn`, `mirrors_inverse_hall.tscn`, `core_last_record.tscn`
- **Mevcut metin:**
  - `awakening_bellroom.tscn:242,254`: `"Gün çanı ilk çalar… Gece çanı her zaman sonuncudur."` / `"Yas çanı ortadadır… Üç plaka birlikte basılmadan kapı açılmaz."`
  - `decay_rootworks.tscn:596,608,624`: `"Çiçek her zaman en son açar."` / `"Kapı üç ağırlık ister: beden, taş ve yukarıdaki levha."` / `"Önce su verilir, sonra kök salınır, çiçek ardından açar."`
  - `library_archive_vault.tscn:129`: `intro_text = "Sunağa dokun, plakada bekle. Yankın tartıyı tutsun."` *(Bu odada tartı yok, kasa plakası var — `experiment_twin_lab`'dan kopyala-yapıştır hatası!)*
  - `core_last_record.tscn:75,118,156`: `"Önce izledim… Kasa beden, yankı, kesim ve atılış ister."` / `"Kayıt gözlemden sonra gelir. Mühür ruhla, çizgi gölgeyle geçilir."` / `"En son vedalaştım."`
- **Sorun:** Bu 6 yan odadaki 18 "belge" (`Record1/2/3`), kurgusal bir dünyanın insanları tarafından yazılmış notlar gibi değil, doğrudan bir oyun tasarımcısının bulmaca çözüm kılavuzunu 3 parçaya bölüp parşömene basması gibi duruyor (*"Kasa beden, yankı, kesim ve atılış ister"*, *"Üç plaka birlikte basılmadan kapı açılmaz"* — 1927'de hangi memur kendi defterine "bedeninle dikende öl, yankınla plakayı tut, Ruh Kesimi yap" yazar?!). Üstelik `library_archive_vault.tscn:129`'da kopyala-yapıştır kalıntısı `"tartıyı"` duruyor.
- **Önerilen yeni metin veya yapısal çözüm:** (1) `library_archive_vault.tscn:129`: `"Yankın tartıyı tutsun."` → `"Yankın plakayı tutsun."` (2) Bu 6 odadaki 3'lü notlar, oyun mekaniğini (ceset/yankı/kesim) **kesinlikle tarif etmemeli**; yalnız o bölgenin dünyasına ait kısa bir insan hikâyesi/olay örgüsü verip sıralamayı doğal hikâye içinden sezdirmeli (mekanik zaten odada görsel olarak belli ve HUD/Günlük ipucunda var).

---

### FA3-015 [P1] Gizli oda `awakening_s_room` ("Epilog") finalden önce açılıyor ve final sonrası gibi konuşuyor
- **Kategori:** ipucu sırası / tutarlılık
- **Konum:** `scripts/main.gd:62`, `scenes/rooms/awakening_s_room.tscn:1794-1795`, `scripts/world/s_room_shrine.gd:7-14`
- **Mevcut metin:**
  - `awakening_s_room.tscn:1794`: `evidence_title = "Epilog: S.'nin Defteri"`
  - `s_room_shrine.gd:12-13`: `Shilda: "Bu kez unutmadan çıkarız. Her satırı yanımıza alırız."` → `Noroi: "Birlikte. Kapılar hâlâ önümüzde; işimiz bitmedi."`
- **Sorun:** `awakening_s_room` kapısı (`main.gd:62`) yalnızca `nooks: 8` + `ability_shadow_dash` istiyor; yani oyuncu ODA 30 (`mirrors_shrine`)'ta Gölge Atılması'nı alır almaz — **daha Çekirdek'e hiç girmeden ve finali görmeden** — Uyanış odasına dönüp "Epilog: S.'nin Defteri"ni açabiliyor! Üstelik X'in "diğer kapılar" finalinden önce `"Kapılar hâlâ önümüzde; işimiz bitmedi."` diyor.
- **Önerilen yeni metin veya yapısal çözüm:** Başlık `"Epilog: S.'nin Defteri"` yerine `"S.'nin Defteri (1921–1927)"` yapılmalı ve `s_room_shrine.gd:13` finalden önce oynanabilecek şekilde *"Çekirdek bizi bekliyor; bu kez yarım bırakmayacağız."* biçiminde güncellenmeli (ya da oda `game_completed` bayrağına bağlanmalı).

---

### FA3-016 [P1] Aynı odada "Dışarısı yok" ↔ "Buradan gökyüzü görünüyor" ve `README.md` "yeraltı tesisi" çelişkisi
- **Kategori:** tutarlılık
- **Konum:** `scenes/rooms/awakening_balcony.tscn:47, 168`, `data/dialogue/mirrors_1927.json` (`night_window[0]`), `README.md:43`
- **Mevcut metin:**
  - `awakening_balcony.tscn:47`: `"Noroi|Tesis karanlık bir boşlukta asılı duruyor. Dışarısı yok."` / `"Shilda|Orası dışarı değil. Burayı tutan boşluk bu."`
  - `awakening_balcony.tscn:168`: `"Noroi|Balkon kenarında kısa bir mektup: “Anne, buradan gökyüzü görünüyor.”"`
  - `mirrors_1927.json` (`night_window[0]`): `Noroi: "Ay yok ama oda aydınlık. Işık nereden geliyor?"`
  - `README.md:43`: `"Kendini zamandan kopmuş, dışarıya açılan hiçbir kapısı olmayan devasa bir yeraltı tesisinde bulursun."`
- **Sorun:** Tesisin ne olduğu konusunda üç farklı dünya resmi çiziliyor: (1) karanlık boşlukta asılı boyut (`awakening_balcony:Telescope` + spec §2), (2) gökyüzünün göründüğü normal bir bina (`awakening_balcony:NookRecord` + `mirrors_1927` "Ay yok" şaşkınlığı), (3) **yeraltı tesisi** (`README.md:43`). Özellikle aynı odada 200 piksel arayla "Dışarısı yok" ve "Buradan gökyüzü görünüyor" okumak doğrudan çelişiyor.
- **Önerilen yeni metin veya yapısal çözüm:** (1) `awakening_balcony.tscn:168` mektubuna 1927 öncesi/boyut kırılması bağı eklenmeli: *“Anne, burada gökyüzü yok ama tavan ışıkları gece gibi parlıyor.”* veya *"1927'den önce dışarısı vardı, sonra boşluk yuttu"* açıklaması netleştirilmeli (kanona göre boyut en baştan dış dünyadan ayrı yaratıldı, dolayısıyla gökyüzü hiç olmamalı). (2) `mirrors_1927.json:night_window[0]`: `"Pencerenin ardı boş ama oda aydınlık. Işık nereden geliyor?"` (3) `README.md:43`: `"yeraltı tesisinde"` → `"kapalı bir araştırma tesisinde"` (spoiler vermeden kanona sadık).

---

### FA3-017 [P1] Shilda'nın `decay_cistern`'de "birinden kaçarken yürüyerek geldim" demesi kanonla çelişiyor
- **Kategori:** karakter / tutarlılık
- **Konum:** `data/dialogue/decay_cistern.json` (`cistern_edge[2-5]`)
- **Mevcut metin:**
  - `Noroi: "Sen düştün mü?"`
  - `@shilda: "Hayır. Buraya yürüyerek geldim, birinden kaçıyordum."`
  - `Noroi: "Kimden?"`
  - `@shilda: "Sen hep soruyorsun. Bu huyun mu, yoksa lanet mi?"`
- **Sorun:** Shilda 1921'den beri bu tesiste çalışan araştırma yardımcısıdır; birinden kaçarak bu boyuta veya sarnıca düşmüş değildir! *"Kimden?"* sorusunun oyunda hiçbir karşılığı yoktur (asla açıklanmaz, sadece gizemli görünmek için atılmış bir AI repliğidir).
- **Önerilen yeni metin veya yapısal çözüm:** `"Hayır. Pompayı kapatmak için aşağı inmiştim, sonra kapı kapandı."` → `Noroi: "O günden beri mi buradasın?"` → `@shilda: "Sarnıçta değil. Ama bu duvarların içinde, evet."`

---

### FA3-018 [P1] Karakter ağzından 4. duvarı kıran mekanik/UI talimatları (spec §18 ihlali)
- **Kategori:** slop / dil
- **Konum:** `scenes/rooms/decay_catacombs.tscn:340`, `scripts/world/memory_hazard.gd:183`, `scripts/story/story_beat.gd:207-209`, `scripts/world/cracked_mirror.gd:88`, `scripts/world/soul_seal.gd:119`, `scripts/world/clarity_spark.gd:84`, `scripts/world/blood_thorn.gd:203`
- **Mevcut metin:**
  - `decay_catacombs.tscn:340`: `Shilda: "Çiçek kaynağı tükenmez; ölünce yine alırsın. Uçurumda beden köprü olur; dönüşte de orada durur."`
  - `memory_hazard.gd:183`: `Shilda: "Geri çekil, bu şerit anını yer. Dar olanın üstünden atıl (%s)."`
  - `story_beat.gd:207-209`: `Shilda: "Yankın bir anahtarı tutarken ötekini sen açacaksın. Sekiz saniyen var. Kaçırırsan baştan al. Sunak yeniden kayıt tutar."`
  - `cracked_mirror.gd:88`: `Noroi: "Çatlak yüzey titredi. Gördüğüm her odaya haritadan geçebilirim."`
  - `clarity_spark.gd:84`: `DialogueManager.whisper("Noroi", "+%10 Berraklık")`
  - `blood_thorn.gd:203`: `DialogueManager.say("Noroi", "(Yine dokunursan bilerek ölürsün.)")`
- **Sorun:** Karakterler bir atmosferik gizem oyununun insanları gibi değil, oyun içi yardım metni gibi konuşuyor. Özellikle Noroi'nin `"+%10 Berraklık"` fısıldaması, kendi kendine parantez içinde `"(Yine dokunursan bilerek ölürsün.)"` demesi ve Shilda'nın klavye tuşu (`X` / `Sağda yana kaydır`) söyleyip *"çiçek kaynağı tükenmez"* diye respawn kuralı anlatması atmosferi anında kırıyor.
- **Önerilen yeni metin veya yapısal çözüm:** Tuş/UI/istatistik bilgileri (`(Yine dokunursan…)`, `+%10 Berraklık`, `%s` tuş adları, `haritadan geçebilirim`, `çiçek kaynağı tükenmez`) **karakter konuşmacı etiketi olmadan** (`""` anlatıcı/sistem toast'u veya HUD ipucu olarak) gösterilmeli; karakter replikleri yalnız dünya içi kısa tepki olmalı (`decay_catacombs`: `Shilda: "Karanlıkta yalnız çiçekli bir beden yol gösterir."`; `memory_hazard`: `Shilda: "Geri çekil, kırmızı şerit anını çeker."`).

---

### FA3-019 [P1] Cevabı yüzüne söyleyen bulmaca arayüzü ve boşa düşen çift ipucu zincirleri
- **Kategori:** ipucu sırası / tempo
- **Konum:** `scripts/story/page_order_puzzle.gd:26, 84-92`, `scenes/rooms/awakening_balcony.tscn:63` + `awakening_crypt.tscn:139,152` ↔ `scripts/autoload/echo_manager.gd:48`, `scenes/rooms/library_hall.tscn:676` ↔ `scripts/story/library_witness_room.gd:12`
- **Mevcut metin:**
  - `page_order_puzzle.gd:26`: `"Önce deney, sonra kapı, sonda mühür. Kartları böyle diz."` — Kartların adı ise zaten `"Kayıt I — Deney başlatıldı"`, `"Kayıt II — Kapı kapatıldı"`, `"Kayıt III — Mühür devreye girdi"`!
  - `awakening_crypt.tscn:139`: `"Noroi|Üç, bir… Halkanın ilk iki hanesi bu."` (Balkona bakmamış oyuncuya "üç" nereden geldiği belirsiz; üstelik ana yoldaki `awakening_passage` `RiftEchoStone` zaten `"Sayı: üç, bir, dört."` diyerek tamamını tek seferde veriyor!)
  - `library_hall.tscn:676`: `success_line = "Raf bir rakam bıraktı: iki."` — Ama sonraki oda `library_witness`'ta `ClockEcho` zaten `"Gece iki kez vurup durdum."` diyerek "iki"yi baştan veriyor.
- **Sorun:** (1) `page_order_puzzle` hem Romen rakamı (I, II, III) hem tepe yazısında birebir cevabı vererek bulmacayı anlamsız bir tıklama işine çeviriyor. (2) Balkon+Mahzen'de zahmetle toplanan 3-1-4 haneleri ana yolda tek tıkla bedavadan verildiği için keşif ödülü boşa düşüyor; ayrıca Balkon dürbünü atlanıp Mahzen'e geçilirse Noroi görmediği "3"ü sayıyor. (3) `library_hall`'ın verdiği "iki" rakamı `library_witness`'ta hiçbir işe yaramıyor.
- **Önerilen yeni metin veya yapısal çözüm:** (1) `page_order_puzzle.gd`: Kartlardan `Kayıt I / II / III` önekleri ve tepe yazısındaki cevap silinmeli; yönerge *"Dağılmış üç kayıt. Olayları gerçekleşme sırasına diz."* olmalı. (2) `awakening_crypt.tscn:139`: *"Taşın kenarında bir rakam belirdi: bir."* (`"Üç, bir…"` varsayımı silinmeli); Balkon+Mahzen'deki 3-1-4 ödülü ya farklı bir yan sırra (ör. `awakening_crypt` içi sandık/defter) bağlanmalı ya da `awakening_passage` yankısı yalnız iki haneyi verip üçüncüyü sezdirmeli. (3) `library_hall.tscn:676`: `"Raf bir rakam bıraktı: iki."` yerine `"Raflar açıldı; gerideki geçidin kilidi düştü."` olmalı.

---

### FA3-020 [P1] Eski 30-odalı haritadan kalan bayat yönlendirmeler ve Arşivci tutarsızlıkları
- **Kategori:** ipucu sırası / tutarlılık
- **Konum:** `scenes/rooms/library_upper_stacks.tscn:28`, `scripts/story/page_order_puzzle.gd:161`, `scripts/story/story_beat.gd:84, 168, 193-195`
- **Mevcut metin:**
  - `story_beat.gd:84` (`library_hall`, ODA 11): `Arşivci: "Yine geldin, Noroi. Bu sefer hangi rafa bakacaksın?"`
  - `library_upper_stacks.tscn:28` (`Librarian`, ODA 15): `Arşivci: "Yine mi sen?"` → `Noroi: "Beni tanıyor musun?"` → `Arşivci: "Ciltlediğim kitaplar senin elinden geçti, on dört."`
  - `page_order_puzzle.gd:161` (`library_page`, ODA 14): `Shilda: "Yetki kaydı kütüphanede değil. Deney hücrelerini geçince bulursun."` (Önünde daha 3 kütüphane odası var!)
  - `story_beat.gd:168` (`experiment_cells` C hücresi, ODA 18): `Shilda: "İleride bir devre yankını bekliyor."` (Bir sonraki oda artık `experiment_intake`, devre değil! Üstelik C hücresi kapı için zorunlu değil, oyuncu `Denek 14: Noroi` ifşasını tamamen atlayabiliyor.)
- **Sorun:** (1) Noroi ODA 11'de Arşivci'yle uzun uzun konuştuğu hâlde ODA 15'te tekrar *"Beni tanıyor musun?"* diyor; Arşivci de ODA 15'te **"on dört"** diyerek ODA 18–19'daki "Denek 14" ifşasını erken sızdırıyor (ve Noroi buna hiç tepki vermiyor). (2) `library_page` ve `experiment_cells` yönlendirmeleri eski oda sırasına göre yazıldığı için araya eklenen 4 odayı yok sayıyor.
- **Önerilen yeni metin veya yapısal çözüm:** (1) `library_upper_stacks.tscn:28`: `"Yine mi sen? Üst raflara kadar çıkmışsın."` → `"Burası yasak kanada mı çıkıyor?"` → `"Evet. Eski kayıtların yarısı orada kilitli."` (`"on dört"` ve `"Beni tanıyor musun?"` kalkar.) (2) `page_order_puzzle.gd:161`: `"Yetki kaydı kütüphanede değil. Üst raflardan geçip deney alanına inmelisin."` (3) `story_beat.gd:168`: `"Önce kabul odasına geç. Devre onun ilerisinde."` ve `experiment_cells_seen` C hücresini de kapsayacak veya C hücresi metni `experiment_intake` ile çakışmayacak biçimde hizalanmalı.

---

### FA3-021 [P1] Perde 6 `core_threshold`'da ilişki yayının geri sarması ve final `together`/`apart` kırılganlığı
- **Kategori:** karakter / olay örgüsü
- **Konum:** `scripts/story/story_beat.gd:299-302`, `scripts/story/final_sequence.gd:127-143`, `scripts/autoload/ending_manager.gd:43-45`
- **Mevcut metin:**
  - `story_beat.gd:299-302` (`core_threshold`, ODA 32): `Noroi: "Buradan birlikte çıkacağız."` → `Shilda: "Bunu söyleyen ilk kişi değilsin."` → `Noroi: "Biliyorum."` → `Shilda: "Hayır. Henüz bilmiyorsun."`
  - `final_sequence.gd:136-138`: `apart_line = "Duyuyorum. Sana güveniyorum ama her şeyi hâlâ bilmiyorum."`
- **Sorun:** (1) `torimon-v3-spec.md §19`'dan kelimesi kelimesine kopyalanan bu 4 satır, ODA 32'de tamamen havada kalıyor: Noroi 68 yılı, önceki kurbanları, 1927 gecesini ve X'i çoktan gördü — Shilda'nın *"Hayır. Henüz bilmiyorsun."* dediği ve sakladığı ne kaldı? (Az önce ODA 28 `mirrors_unbroken`'da *"Artık saklamayacağım. Ne sorarsan söylerim."* diye söz vermişti!) (2) Finalde `together` varyantı hem `trusted_keeper` hem `truth_seen` istiyor; oyuncu `core_memory_vault` bulmacasını çözüp kasa açıldıktan sonra `Vault` nesnesine bir kez daha tıklamayı unutursa (`truth_seen = false`), Shilda'ya tam güvenmesine rağmen kırık `apart` kapanışı oynuyor.
- **Önerilen yeni metin veya yapısal çözüm:** (1) `story_beat.gd:299-304` Perde 6'nın "Ortak Amaç" aşamasına uygun yeniden yazılmalı: `Noroi: "Çekirdek burada. Hazır mısın?"` → `Shilda: "Altmış sekiz yıldır bu kapıyı açabilen olmadı."` → `Noroi: "İki mühür parçası da bizde. Deneyeceğiz."` → `Shilda: "Önümüzdeki bulut canlıyı yer; dikkatli geç."` (2) `core_memory_vault` kapısı (`Forward` → `core_bloom_garden`) açılırken `Vault` kaydının okunmuş olması zorunlu yapılmalı (veya kasa açılınca kayıt otomatik oynayıp `truth_seen` yazmalı).

---

### FA3-022 [P1] Noroi'nin 1995'te "gönüllü" geliş motivasyonunun 3 kez sorulup cevapsız bırakılması
- **Kategori:** karakter / olay örgüsü
- **Konum:** `data/dialogue/experiment_intake.json` (`file[3-5]`), `data/dialogue/experiment_observation.json` (`obs_file[0-5]`), `scenes/rooms/core_memory_vault.tscn:79`
- **Mevcut metin:**
  - `experiment_intake.json`: `"Kayıtta «kendi isteğiyle» yazıyor, imzalı. Bunu neden yaptım?"` → `@shilda: "Bilmiyorum."`
  - `experiment_observation.json`: `"«Denek 14 gönüllüdür.»… Kimse beni zorla getirmemiş."` → `@shilda: "Geldin. Nedenini bana hiç söylemedin."`
- **Sorun:** Bir hikâyede kahramanın temel motivasyonu ("Ben buraya neden gönüllü girdim?") iki ayrı büyük odada vurgulanıyorsa, oyuncu Bölüm I bitmeden bunun en azından bir parçasını (ör. kimi aradığını veya X'in ne vaat ettiğini) öğrenmek ister. Oyun soruyu tekrarlayıp *"Bilmiyorum / Sen de bilmiyorsun"* diye havada bırakıyor; bu da Noroi'yi pasif bir kuklaya çeviriyor.
- **Önerilen yeni metin veya yapısal çözüm:** FA3-008'deki fotoğraf ipucuyla birleştirilerek `core_memory_vault` kaydına tek bir somut cümle eklenmeli (ör. *"Denek 14, kaybettiği bir sesi geri alabileceğine inanarak imzaladı. Kapı arkasından kapandı."*). Böylece Noroi'nin motivasyonu, fotoğraf notu ve X'in istismarı tek potada erir; Bölüm II için asıl gizem ("o kişi kimdi ve diğer boyutlarda mı?") güçlü bir kanca olarak kalır.

---

### FA3-023 [P1] `library_reading_cell.json`'da 15 satırlık monoton Noroi monoloğu + ölü `first_meeting` ve klişe tekrarları
- **Kategori:** slop / tempo
- **Konum:** `data/dialogue/library_reading_cell.json` (`notches`, `cell_candle`, `cell_note`), `data/dialogue/awakening_vigil.json` (`first_meeting`, `meeting`), `scenes/rooms/awakening_vigil.tscn:211`
- **Mevcut metin:**
  - `library_reading_cell.json` (`notches[0-7]`): Noroi art arda 8 kez 2'şer cümlelik tekdüze iç monolog okur (*"Biri burada her gün bir çentik atmış. Çentikler yan yana, düzgün. Sayan kişi acele etmemiş. Her yedincisi biraz daha derin…"*), ardından `cell_candle` (4 satır) ve `cell_note` (3 satır) aynı tekdüze tonda devam eder.
  - `awakening_vigil.json`: `first_meeting` seti hiçbir oyuniçi düğümde kullanılmıyor (ölü veri); kullanılan `meeting` seti ile aynı odadaki `VigilTrace` (`awakening_vigil.tscn:211`) birebir aynı 3 cümleyi (*"Sağda bir kapı var. Kırmızı yarığa basma. İz bırakırım."*) iki kez tekrarlıyor.
  - Ayrıca *"Sen kimsin / Kim var orada / Kimdin sen"* sorusu 7 ayrı odada, *"İmza kazınmış"* ifadesi 12+ ayrı kayıtta neredeyse aynı sözcüklerle tekrarlanıyor.
- **Sorun:** Okuma Hücresi'nde 15 satır boyunca aynı şeyi ("biri burada bekleyerek gün saymış") döndürüp durmak oyuncuyu boğuyor. Nöbet Odası'nda ise gölgeyle az önce konuştuktan hemen sonra aynı cümlelerin tekrar özetlenmesi gereksiz şişkinlik.
- **Önerilen yeni metin veya yapısal çözüm:** `library_reading_cell.json` toplamda 6–7 keskin satıra indirilmeli (3 nesne = 2'şer somut satır, tekrar sıfır). `awakening_vigil.tscn:211` (`VigilTrace`), az önceki diyaloğu tekrarlamak yerine fiziksel bir ipucu vermeli (*"Yerde taze bir ayak izi sağ kapıya uzanıyor; kırmızı yarığın etrafından dolaşmış."*). *"İmza kazınmış"* tekrarlarının yarısı somut varyasyonlara (*"sayfanın alt köşesi yırtık"*, *"mühür damgası eritilmiş"*, *"yalnız boş bir çizgi"*) çevrilmeli.

---

### FA3-024 [P1] Final kapanışında yön ve bedel eksikliği
- **Kategori:** olay örgüsü / tempo
- **Konum:** `scripts/story/final_sequence.gd:116-144`
- **Mevcut metin:**
  - `X: "Diğer kapılar sizsiz açılmaz."` → X geçitten çıkar → `Shilda: "Noroi… beni duyuyor musun?"` → `Noroi: "Duyuyorum; bu sefer adın aklımda kalacak."` → `Shilda: "O zaman yürü. Geri dönemeyiz. Bu kez yanında yürüyorum."` → **BÖLÜM I SONU**.
- **Sorun:** Az önce Noroi'nin göğsünden çekirdek parçası söküldü ve diz çöktü. Bu olayın **sonucu** ne oldu? Noroi artık ölürse geri dönemeyecek mi (ölümlü mü oldu)? X karanlık geçitten kaçtı, peki biraz önce açılan beyaz çıkış kapısı ne oldu — oradan mı çıkıyorlar yoksa X'in peşinden mi gidiyorlar? Oyuncu finali izlediğinde "İyi de ne oldu şimdi, parça gidince ne değişti?" duygusuyla kalıyor.
- **Önerilen yeni metin veya yapısal çözüm:** X gittikten sonraki 4 satırlık kapanışa hem **bedel** hem **yön** eklenmeli:
  - `Shilda: "Noroi… göğsündeki parça gitti. Bir daha ölürsen geri dönemezsin."`
  - `Noroi: "Biliyorum. Ama bu sefer unutmuyorum."`
  - `Shilda: "Çıkış hâlâ açık — ama diğer boyutlarda da insanlar var."`
  - `Noroi: "Kalkıyorum. Onu bulacağız."` → **BÖLÜM I SONU**.

---

### FA3-025 [P2] Açılış repliğindeki mantık aksaması ("Gözlerin açılıyor" → "neden uyanamıyorum?")
- **Kategori:** dil / tutarlılık
- **Konum:** `scripts/main.gd:176-178`
- **Mevcut metin:** `"" : "Gözlerin açılıyor; saat durmuş. Biri nefesini tutmuş."` → `Noroi: "Burası neresi, neden uyanamıyorum?"`
- **Sorun:** İki satır önce gözleri açılmış bir karakterin durup dururken *"neden uyanamıyorum?"* demesi (rüyada olduğunu sandığına dair hiçbir ima olmadan) ilk saniyede "saçma" hissi veriyor.
- **Önerilen yeni metin veya yapısal çözüm:** `Noroi: "Burası neresi… Başım dönüyor, buraya nasıl geldim?"`

---

### FA3-026 [P2] `decay_vines.json:vine_hold` soruda cevapsız pat diye bitiyor
- **Kategori:** dil / tempo
- **Konum:** `data/dialogue/decay_vines.json` (`vine_hold[4]`)
- **Mevcut metin:** `@shilda: "Hayır. Kendiliğinden büyüdüler."` → `Noroi: "Çiçekler de mi?"` *(Diyalog biter.)*
- **Sorun:** Önceki DLG-1 düzeltmesinde 5. satır soruya çevrilmiş ama sonuna cevap eklenmemiş; diyalog havada kesiliyor.
- **Önerilen yeni metin veya yapısal çözüm:** Sonuna 1 satır eklenmeli: `@shilda: "Onları ben bıraktım."` (veya `vine_hold[4]` ifade cümlesi yapılmalı: `Noroi: "Yine de biri onlara dokunmuş gibi."`).

---

### FA3-027 [P2] 3. tekil şahıs yedek replik ve kaldırılmış sonun artığı ("Kimseyi feda etmeyeceğiz")
- **Kategori:** dil / tutarlılık
- **Konum:** `scripts/story/story_beat.gd:74, 167`
- **Mevcut metin:**
  - `story_beat.gd:74`: `DialogueManager.say("Noroi", "Bir şey hatırlamaya çalışıyor.")`
  - `story_beat.gd:167`: `DialogueManager.say("Shilda", "Kimseyi feda etmeyeceğiz.")`
- **Sorun:** (1) 74. satırda Noroi kendisinden 3. tekil şahıs gibi bahsediyor. (2) 167. satırda C hücresinde hiç fedakârlık konusu açılmamışken Shilda aniden *"Kimseyi feda etmeyeceğiz."* diyor (kaldırılan çoklu-son taslağının artığı).
- **Önerilen yeni metin veya yapısal çözüm:** Satır 74: `"Bir şey hatırlamaya çalışıyorum."` Satır 167: silinmeli veya `"Seni burada bırakmayacağım."` yapılmalı.

---

### FA3-028 [P2] İşaret zamiri hatası ("Buradan" → "orası") ve boş gizemli AI satırı ("Oda senden önce konuşur")
- **Kategori:** dil / slop
- **Konum:** `scripts/keeper/keeper_controller.gd:655-657, 779`
- **Mevcut metin:**
  - `keeper_controller.gd:655-657`: `Shilda: "Buradan uzak dur."` → `Noroi: "Neden?"` → `Shilda: "Çünkü orası güvenli değil."`
  - `keeper_controller.gd:779`: `Shilda: "Şimdi değil. Oda senden önce konuşur."`
- **Sorun:** İlkinde *"buradan"* (yakın) deyip bir satır sonra *"orası"* (uzak) deniyor. İkincisinde *"Oda senden önce konuşur."* anlamsız, derin görünümlü AI slop örneği.
- **Önerilen yeni metin veya yapısal çözüm:** 657: `"Çünkü burası güvenli değil."` (veya 655: `"İleriden uzak dur."`). 779: `"Bunu sonra anlatırım."`

---

### FA3-029 [P2] Günlüğü aynı kalıp satırla dolduran otomatik "Yankı notu" kuyruğu
- **Kategori:** slop / tempo
- **Konum:** `scripts/autoload/echo_manager.gd:181-189`
- **Mevcut metin:** `notes.append({"title": "Yankı notu", "body": String(note.get("title", "")) + " — oda hatırlıyor, ben unutmuşum."})`
- **Sorun:** Her yankı dinlendiğinde Günlük sekmesine otomatik olarak başlığı *"Yankı notu"* ve metni *"[Başlık] — oda hatırlıyor, ben unutmuşum."* olan birbirinin aynısı girdiler ekleniyor. Günlüğü açan oyuncu 10 tane aynı robotik satır görüyor.
- **Önerilen yeni metin veya yapısal çözüm:** Bu otomatik kopya blok kaldırılmalı (asıl yankı kaydı zaten kendi sekmesine yazılıyor) ya da yalnız ilk yankıda tek seferlik bir günlük notu eklenmeli.

---

### FA3-030 [P2] Oyuncu 0 kez ölmüşken `awakening_crypt` defterinin "1. ölüm" yazması
- **Kategori:** tutarlılık
- **Konum:** `scenes/rooms/awakening_crypt.tscn:52`, `scripts/world/lore_point.gd:174`
- **Mevcut metin:** `lore_point.gd:174`: `var deaths: int = maxi(1, int(GameState.player_progress_knowledge.get("deaths", 0)))` → `awakening_crypt.tscn:52`: `“{deaths}. ölüm. Yine unuttu, yine çiçek bıraktım.”`
- **Sorun:** Balkondan ceset basamağıyla geçildiği için pratikte ≥1 ölüm olur ama ölüm sayacı 0 olan bir durumda (ör. hızlı geçiş veya test/kayıt) `maxi(1, 0)` yüzünden oyuncu hiç ölmeden *"1. ölüm"* okur; ayrıca `decay_shilda_wall.tscn:535` aynı `maxi(1, ...)` kuralını kullanır.
- **Önerilen yeni metin veya yapısal çözüm:** `deaths <= 0` ise `"{deaths}. ölüm"` yerine `"İlk uyanış. Henüz düşmedi."` gibi koşullu bir satır gösterilmeli.

---

### FA3-031 [P2] `mirrors_labyrinth` → `mirrors_1927` → `core_memory_vault` "Tuğlayı hatırla (1927)" sahte gizemi
- **Kategori:** ipucu sırası / tempo
- **Konum:** `scenes/rooms/mirrors_labyrinth.tscn:64`, `scenes/rooms/mirrors_1927.tscn:49`, `scenes/rooms/core_memory_vault.tscn:34`
- **Mevcut metin:**
  - `mirrors_labyrinth.tscn:64`: `"Cam kenarına bir not kazınmış: tuğla, gecenin odasında kapıya en yakın duvarda."`
  - `core_memory_vault.tscn:34`: `Ses: "Tarihleri sen topladın. Tuğlayı hatırla."`
- **Sorun:** Oyuncuya büyük bir gizli şifre gibi yönlendirilen tuğlada sadece **"1927"** yazıyor — oysa oyuncu 1927 yılını 2. odadan beri onlarca kez okudu ve `core_memory_vault`'taki üç sütunun üstünde zaten açıkça `1927`, `1995`, `Son kayıt` yazıyor! İpucu tamamen gereksiz ve şaşırtıcı derecede boş.
- **Önerilen yeni metin veya yapısal çözüm:** Tuğlada 1927 yerine **olay sırasının bir anahtarı** (ör. `"1927 · 1995 · SON"`) veya gerçek bir lore detayı (ör. 1927 felaketinin kesin tarihi `"17.06.1927"`) yer almalı; `VaultEcho` da *"Önce kuruluş, sonra senin gelişin, en son kapanış."* diye doğal ipucu vermeli.

---

### FA3-032 [P2] Anakronik "paratoner" terimi ve olmayan "içeride ağlayan biri" yankısı
- **Kategori:** dil / tutarlılık
- **Konum:** `scenes/rooms/experiment_quarantine.tscn:50`, `scripts/world/corpse.gd:492`
- **Mevcut metin:**
  - `experiment_quarantine.tscn:50`: `"“Yetkili imza: [kazınmış]. Ölüler paratoner olarak kullanılacak.”"`
  - `corpse.gd:492`: `"experiment": "Hücrelerin camı buğuluydu, içeride biri ağlıyordu."`
- **Sorun:** (1) Gotik karanlık fantezi atmosferinde lanet emen cesetlere "paratoner" (yıldırımsavar) demek tonu kırıyor. (2) Deney hücreleri tamamen boş ve ölü; içeride ağlayan biri hiç yok.
- **Önerilen yeni metin veya yapısal çözüm:** `experiment_quarantine.tscn:50`: `"Ölü bedenler lanet için birer sünger gibi kullanılacak."` (veya `"kalkan olarak"`). `corpse.gd:492`: `"Hücrelerin camı buğuluydu, koridor sessizdi."`

---

### FA3-033 [P2] `decay_vines` içinde iki farklı sarmaşık kuralının birbiriyle çelişmesi
- **Kategori:** tutarlılık / ipucu sırası
- **Konum:** `scenes/rooms/decay_vines.tscn:305` (`VineSign`), `scripts/world/vine_gate.gd:106` ↔ `scripts/world/vine_interact.gd:20-21`
- **Mevcut metin:**
  - `decay_vines.tscn:305`: `"Kılıç işlemez, dallar çiçek kokusuna doğru uzanıyor."`
  - `vine_gate.gd:106`: `"Kılıç işe yaramıyor. Bu sarmaşık çiçekten korkar."`
  - `vine_interact.gd:20-21`: `"Sarmaşık burayı tıkıyor. Kesersem yol kalır, kol da aynı düğümü çözer."`
- **Sorun:** Ana sarmaşıkta "kılıç işlemez, çiçek yakar" denirken hemen aynı konseptteki `vine_interact` "kesersem yol kalır" diyor; ayrıca `"çiçek kokusuna doğru uzanıyor"` (çekim) ile `"çiçekten korkar"` (itme) kendi içinde ters.
- **Önerilen yeni metin veya yapısal çözüm:** `vine_gate.gd:106`: `"Kılıç işlemiyor. Yalnız çiçekli bir beden bu kökü yakar."` `vine_interact.gd:21`: `"Bu ince dallar kılıçla kesilir; kol da aynı düğümü çözer."`

---

### FA3-034 [P2] `mirrors_1927.json:night_pen` 68 yıllık kırık kalemin "mürekkebi taze" olması
- **Kategori:** tutarlılık
- **Konum:** `data/dialogue/mirrors_1927.json` (`night_pen[0]`)
- **Mevcut metin:** `Noroi: "Yerde ezilmiş bir kalem. Ucu kırık, mürekkebi taze."`
- **Sorun:** 1927 gecesinden kalma bir kalemin mürekkebinin 68 yıl sonra hâlâ taze olması hiçbir şekilde açıklanmıyor (zamanın donması kastediliyorsa belirtilmiyor, okuyucuya unutulmuş mantık hatası gibi geliyor).
- **Önerilen yeni metin veya yapısal çözüm:** `"Yerde ezilmiş bir kalem. Ucu kırık, mürekkep parmağıma bulaşacak kadar ıslak — zaman burada gerçekten durmuş."`

---

## 4) Yeniden Yazım Önerisi (Odaklı Yol Haritası)

Oyunun tüm 47 odasını sıfırdan yazmaya gerek yok; çekirdek fikir (*"Sen unutursun, oda hatırlar"*, Shilda'nın 68 yıllık bekçiliği, X'in soğuk deneyi) güçlü. Sorun, **3 farklı geliştirme döneminin (eski Noroi=Kurucu taslağı + v3 tek final + 47 odalık genişleme) dikiş izlerinin açıkta kalması**. Aşağıdaki **5 hedefli yeniden yazım paketi** hikâyeyi baştan sona tutarlı, gerilimli ve doğal kılar:

### Paket 1 — Tek Kanonik Zaman Çizelgesi ve Sayı Sözlüğü (Öncelik: Acil)
Tüm metinler tek bir "anlatı gerçeği" tablosuna kilitlenmeli:
- **1921–Haziran 1927:** X ve Araştırma Yardımcısı S. (Shilda) deney tesisinde çalışır. **17 Haziran 1927 gecesi** Çekirdek patlar/mühürlenir; X baygın Shilda'yı bırakıp çıkar. (Nisan/Temmuz/Kasım/Aralık 1927 tarihleri 1925–1927 baharına çekilir; `greenhouse` "benden eski" kalkar.)
- **1927–1995 (68 yıl):** Tesis terk edilmiştir. Dışarıdan X'in yemlediği veya tesadüfen giren insanlar ölür. **Kabul defterinde 13 kayıtlı denek** vardır; **Denek 14 Noroi'dir.**
- **1995 (Noroi'nin girişi):** Noroi, dış dünyada kaybettiği bir yakınının sesini geri getirme vaadiyle (ODA 02 fotoğrafı: *"Sesini kaybetmeyeceğim"*) X'in **dışarıdaki** kliniğinde gönüllü imza atmış, bayıltılıp boyuta bırakılmıştır. İçerideki kabul kaydı ve gözlem çıktıları 1995'te bir ekip tarafından değil, **X'in dış gözlem sisteminden otomatik** düşmektedir.
- **Sayılar:** Sabit "12 ölüm" ve sabit "3 beden" tamamen silinir; her yerde gerçek `{deaths}` sayacı (veya "onlarca kez") kullanılır.

### Paket 2 — Perde 1–2 Akışı ve Shilda'nın İsim + Duvar Yayının Baştan Yazılması
- **ODA 01 (`awakening`):** Noroi ilk başta ölümsüzlüğünü bilmez (`ClockHint` değişir). İlk ölüm şokunu yaşar, cebinde kendi el yazısıyla dolu Günlük'ü fark ederek *"Unutuyorum ama defter kalıyor"* mekaniğini hikâyeye bağlar.
- **ODA 02–07 (Reveal-gate onarımı):** `awakening_balcony`, `awakening_crypt`, `awakening_vigil`, `decay_vines`, `decay_cistern` metinlerinden `???`'in 1927/S./insan itirafları temizlenir (veya `shilda_past_discovered` sonrasına koşullandırılır). `decay_cistern`'deki *"birinden kaçıyordum"* silinir.
- **ODA 08–10 (`greenhouse` → `shilda_wall` → `garden`):** Shilda'nın saldırısı "mühür protokolünün onu zorlaması"na bağlanır; kendi taktiğini öğretme (4. duvar) kaldırılır. **ODA 10 isim sahnesi** duvar olayının doğrudan devamı olarak yeniden yazılır ve odadan çıkarken atlanamaz yapılır. `keeper_controller.gd:607`'deki erken *"Çekirdek'e git"* bloğu kaldırılır.

### Paket 3 — Perde 4–5: Ruh Sabitleme Kurulumu ve `mirrors_1927` Yeniden Yazımı
- **ODA 18–24 (`experiment_*`):** C hücresi + `experiment_core_conduit` içine **Noroi'nin göğsündeki "ruh sabitleme / çekirdek kıymığı"** ipucu eklenir (*"Denek 14'ün göğsüne çekirdek kıymığı yerleştirildi: beden ölse de bilinç yatağa döner, yalnız anı silinir."*). Böylece finaldeki `_shard_pull` bir şok değil, tatmin edici bir aydınlanma olur.
- **ODA 27 (`mirrors_gallery`):** Dört çelişkili sayı tek anlatıya indirilir (camlar yalnız Noroi'nin önceki ölümlerini yansıtır; duvar canlı sayıyı okur).
- **ODA 31 (`mirrors_1927` — kritik yeniden yazım):** X'in Noroi'yle **canlı sohbeti tamamen kaldırılır**. Sahne saf bir 1927 ses/görüntü yankısı olur: Shilda camın arkasındaki silueti Kurucu sanıp yardım beklerken kapı kilitlenir, ses kesilir, kaydın sonunda yalnız tek bir harf/imza düşer: **X**. Shilda'nın *"Yüzünü hiç görmedim"* satırı silinir; onun yerine *"Cam karardı, o geceden sonra bir daha dönmedi — öldü sandım."* der.

### Paket 4 — Perde 6 ve Finalin Parlatılması (`core_threshold` → `core` → `FinalSequence`)
- **ODA 32 (`core_threshold`):** Geri saran *"Henüz bilmiyorsun"* diyaloğu silinip gerçek "Ortak Amaç" diyaloguna çevrilir.
- **ODA 35A (`core_last_record`):** Final repliğini spoiler eden *"bırakmadım, izledim"* değiştirilir.
- **Final (`final_sequence.gd`):**
  1. **Parçalanmış Ruhlar** sahnesi ya Kütüphane'de önceden kurulur ya da finalin doruk anından çıkarılıp jenerik öncesi tek bir sessiz karta taşınır.
  2. X'in gelişi artık gerçek bir şoktur (Shilda onu 68 yıldır öldü/mahsur kaldı sanıyordu).
  3. X göğüsteki parçayı söktüğünde Noroi'nin artık **ölümlü** olduğu ve **hafızasının bir daha silinmeyeceği** açıkça söylenir; son sahnede diğer boyutlardaki insanları kurtarmak ve X'in peşine düşmek için birlikte yola çıktıkları netleştirilir.

### Paket 5 — AI Slop ve Yan Oda Sıkılaştırması (Üslup Geçişi)
- **Shilda ve Noroi ses ayrımı:** 21 JSON dosyasındaki 111 adet 2-cümlelik metronom Shilda repliğinin en az yarısı ritim çeşitliliğine kavuşturulur (tek cümle, kesik suskunluk, ara sıra 3 kısa vuruş); gereksiz 6–8 satırlık nesne sohbetleri 2–4 satıra budanır.
- **6 derin yan oda (`bellroom`..`last_record`):** 18 adet "bulmaca talimatı" notu, mekanik tariflerinden arındırılıp her bölgeden 1–2 cümlelik gerçek insan/tesis anısına çevrilir; `library_archive_vault` "tartı" hatası düzeltilir.
- **4. duvar temizliği:** Karakterlerin söylediği tüm tuş adları, HUD sayıları (`+%10 Berraklık`), parantezli uyarılar ve harita/respawn açıklamaları sistem/HUD katmanına taşınır.
