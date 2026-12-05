# AN1 · Anlatı / Diyalog Slop Denetimi

> Kapsam: `data/dialogue/*.json` (21 dosya, 287 replik), `scripts/**/*.gd` (dev hariç) Türkçe string'ler, `scenes/**/*.tscn` gömülü `text=`/ipucu değerleri, `README.md`.
> Yöntem: Metinler satır numarasıyla döküldü, her bulgu gerçek alıntıya dayanır. Oyun metni DEĞİŞTİRİLMEDİ, yalnız raporlandı.
> Kategori no: 1 süslü klişe · 2 tire/üç nokta/ünlem · 3 üçlü sıralama/sıfat yığını · 4 aynı ses · 5 bilgi boşaltma · 6 tekrar eden kalıp · 7 çeviri Türkçesi · 8 boş derinlik · 9 anlaşılmazlık (oyuncu ne yapacağını anlamıyor) · 10 çelişki · 11 yazım/dilbilgisi/İngilizce artığı.
> Ağırlık: P0 oyuncuyu kilitler / hikâyeyi bozar · P1 kafa karıştırır / AI kokusu belirgin · P2 cila.

## Özet

**Toplam bulgu: 134** · P0: 1 · P1: 42 · P2: 91
Bölüm dağılımı: A diyalog JSON 44 · B script (.gd) 52 · C sahne (.tscn) 33 · D README 5.

**Kategori dağılımı** (bir bulgu birden fazla kategoriye girebilir): 1 süslü klişe 26 · 2 tire/üç nokta/ünlem 6 · 3 üçlü/sıfat yığını 4 · 4 aynı ses 3 · 5 bilgi boşaltma 7 · 6 tekrar eden kalıp 16 · 7 çeviri Türkçesi 7 · 8 boş derinlik 27 · 9 anlaşılmazlık 42 · 10 çelişki 37 · 11 yazım/dilbilgisi 7.

**Ana teşhis:** Açık klişe kelimeleri az ("adeta", "kadim", "derinlik" 0; "sanki" 4). AI kokusu kelime seçiminden değil cümle şablonundan geliyor: "kısa gözlem + ikinci cümlede ders/duygu". Shilda'nın JSON satırlarının %84'ü bu iki cümlelik kalıpta. Asıl risk ise anlatı tutarlılığı: zaman çizelgesi, denek sayısı, Shilda'nın rolü ve "mühürle/kır" hedefi farklı dosyalarda çelişiyor.

**En kötü 10**
1. **AN1-001 · P0** `experiment_intake.json:19-21`: Shilda 1995'te insan gibi palto katlıyor; 1927'den beri gölge olduğu kanonuyla doğrudan çelişiyor. Ana zaman çizelgesini kırıyor.
2. **AN1-062 / AN1-097 · P1**: `keeper_controller.gd:610` "Birlikte mühürleyelim" ve `mirrors_shrine.tscn:75,84` "mühürlersiniz / kapatırız". Final mührü kırıyor; oyuncu ters hedefe yönlendiriliyor. Yansıma ayrıca kaldırılmış bir seçim (core_choice) vaat ediyor.
3. **AN1-067 · P1** `campaign_objectives.gd:15`: Hedef yalnız A ve B hücresini söylüyor, kapı C'yi de istiyor. Oyuncu takılır.
4. **AN1-068 · P1** `puzzle_manager.gd:411-413`: İpucu "taşlardaki noktaları" saydırıyor, sahne "taçlardaki çiçekleri". Yanlış sayıma götürür.
5. **AN1-098 · P1**: Shilda'nın rolü üç kaynakta üç farklı ("unutturan bekçi" / "unutmayı yasaklayan" / "tesisi kilitleyen"). 1927 belgesi ayrıca onu "Bekçi Shilda" diye anıyor.
6. **AN1-045 / AN1-099 · P1**: Denek sayısı kesin (13 + Noroi), ama başka yerlerde "sayısız" ve "otuzuncu sen" deniyor.
7. **AN1-056 / AN1-057 · P1** `final_sequence.gd:94,113,121`: İnsana dönen Shilda'nın "ölenler arasında ben de varım" demesi, kurulmamış "boyut" kavramı ve karakter ağzından "Bölüm iki" meta repliği. Final sahnesi bulanıklaşıyor.
8. **AN1-080 · P1** `region_title_card.gd:9,12`: Seçim olmayan bölgeye "Son Karar" başlığı; hiç kurulmamış "Yazılı Günahlar" teması.
9. **AN1-106 · P1** `library_archive_vault.tscn:123`: "raflar … çalınır" yanlış fiil; oyuncu rafla ne yapacağını anlamaz.
10. **AN1-100 / AN1-101 / AN1-102 · P1**: Kalıp tekrarları. Dört kasa ödülü "biri hatırlasın" ile bitiyor; altı S. notu aynı şablonda Shilda tepkisiyle kapanıyor; dekor incelemeleri bilgece son cümleyle bitiyor. En yaygın AI kokusu kaynağı bunlar.

**Hızlı kazanımlar:** AN1-111 sahne yönergesi "(uzaktan)", AN1-106 "çalınır", AN1-103 yanlış kanıt özeti, AN1-117 erken bilgi veren kanıt ve AN1-112 sabit "on iki ölüm" tek satırlık düzeltmeler.

---

## Bölüm A · Diyalog JSON (`data/dialogue/`)

Not: Konuşmacı sözleşmesi (PROGRESS §Sözleşme): `@shilda` isim öğrenilene kadar `???`, sonra `Shilda`; `""`/`Sistem`/`Kayıt` anlatıcı. Ayrı "Bekçi" konuşmacısı yok; Bekçi = Shilda. Bu yüzden ses analizi Noroi / Shilda / X / anlatıcı üzerinden yapıldı.

### AN1-001 · P0 · 10 · `data/dialogue/experiment_intake.json:19-21`
- Alıntı: `@shilda: Kabul günü ben katlamıştım. Üşümezsin diye.` → `Noroi: Gölgeler palto katlamaz.` → `@shilda: Gölge olmadan önce katlamıştım.`
- Neden sorun: Kabul günü 1995 (`experiment_intake.json:5` «yıl 1995»). Shilda 1927 gecesinde "çıkış yapmadı" ve 68 yıldır gölge (`mirrors_1927.json:34`, `core_ascent.json:24`). 1995'te gölge olmadan önce palto katlamış olamaz. Ana zaman çizelgesini kıran tek satır.
- Öneri: `@shilda: Gölgeyken de katlanır. Uzun sürer, o kadar.` (ya da replik çiftini tamamen çıkar).
- Güven: yüksek

### AN1-002 · P1 · 10 · `data/dialogue/library_clockroom.json:33-37` ↔ `data/dialogue/experiment_observation.json:8-10`
- Alıntı: Kütüphane: `Noroi: Bu sensin.` / `@shilda: Bir zamanlar. Daha fazlasını sorma, yakında kendin göreceksin.` (fotoğraf: «Araştırma Yardımcısı S.»). Sonra deneyde: `Noroi: Bunları sen de okumuşsun. Kimdin sen burada?` / `@shilda: Ben de insandım. Bu camın ardında çalışırdım.` / `Noroi: İnsandın demek.`
- Neden sorun: Noroi Shilda'nın insan araştırma yardımcısı olduğunu kütüphanede zaten öğrendi (ayrıca `experiment_intake.json:21` "Gölge olmadan önce"). Deneyde aynı bilgiye yeniden şaşırıyor. Açıklama sırası iki kez "ifşa" ediliyor; canon kararı `shilda_human_late` ile de çelişiyor.
- Öneri: Gözlemde: `Noroi: Fotoğraftaki S. sendin. Burada mı çalışıyordun?` / `@shilda: Bu camın ardında. Her gün.` (Noroi'nin "İnsandın demek" satırı silinsin.)
- Güven: yüksek

### AN1-003 · P1 · 10 · `data/dialogue/experiment_observation.json:18` ↔ `:24`
- Alıntı: `Noroi: Masada biri oturmuş gibi bir iz var. Yüzü yok.` ↔ `@shilda: Oturmak yasaktı. Notlar ayakta tutulurdu.` (ayrıca `:23` "Oturan değil, bekleyen.")
- Neden sorun: Aynı odada iki set birbirini yalanlıyor: biri masada oturma izi görüyor, diğeri oturmanın yasak olduğunu söylüyor.
- Öneri: `:18` → `Noroi: Masanın önünde biri dikilmiş gibi bir iz var. Yüzü yok.`
- Güven: yüksek

### AN1-004 · P1 · 10 · `data/dialogue/mirrors_1927.json:6` ↔ `:28`
- Alıntı: `Noroi: Bir kadın bağırıyor, ses kesiliyor, saat duruyor.` ↔ `@shilda: Bana sayılırdı. Evrak sessizdi, ben de.`
- Neden sorun: Aynı gecede Shilda hem bağırıyor hem "sessizdim" diyor; `night_window` ayrıca "Işık önce geldi, çığlık sonra" diyor.
- Öneri: `@shilda: Bana sayılırdı. O gece benimle kalan tek şey onlardı.`
- Güven: orta

### AN1-005 · P1 · 10 · `data/dialogue/mirrors_shrine.json:10` ↔ `data/dialogue/experiment_observation.json:35`
- Alıntı: `@shilda: Ederim. Bu kez sen sormadan anlatırım.` / önceki söz: `@shilda: Henüz değil, ama söyleyeceğim. Söz.` (Noroi'nin neden gönüllü olduğu)
- Neden sorun: İki ayrı "anlatacağım" sözü veriliyor; JSON setlerinin hiçbirinde Noroi'nin gönüllü olma sebebi söylenmiyor (vault, garden, threshold, ascent setlerinde yok). Script ve sahne metinlerinde de sebep söylenmiyor; `scenes/rooms/experiment_observation.tscn:74` yalnızca `«Denek 14 gönüllüdür.»` diyerek soruyu tekrar açıyor. Açık kalan söz oyuncuda "atlanan sahne" hissi yaratır.
- Öneri: Ya sebebi core setlerinden birinde tek satırla söylet (`@shilda: Beni çıkarmak için gönüllü oldun. Ben söylemiştim, sen geldin.`) ya da sözü kaldır: `@shilda: Bilmiyorum. Bilseydim söylerdim.`
- Güven: orta

### AN1-006 · P1 · 9/8 · `data/dialogue/experiment_cells.json:6-8`
- Alıntı: `@shilda: Burası kaçanların değil, kalamayanların hücreleriydi.` / `Noroi: Fark yok sanki. Kalamayan da kaçamıyor.` / `@shilda: Fark var: kaçamayan hâlâ uğraşıyor, sen de uğraşmayı bırakmadın.`
- Neden sorun: "kalamayan / kaçamayan / kaçan" üçlüsü karışıyor; Shilda'nın cevabı Noroi'nin ifadesindeki kelimeyi değiştiriyor (kalamayan → kaçamayan). Okunduğunda mantık kurulmuyor; derin görünen ama boş bir kelime oyunu.
- Öneri: `@shilda: Bunlar ölenlerin hücreleri. Kaçan olmadı.` / `Noroi: Ben de kaçamadım.` / `@shilda: Ama hâlâ deniyorsun. Onlar bırakmıştı.`
- Güven: yüksek

### AN1-007 · P2 · 10/9 · `data/dialogue/library_clockroom.json:6`
- Alıntı: `Noroi: Cebimdeki saat burada altıya kaymış; bugünün saati altı.`
- Neden sorun: "Bugünün saati altı" belirsiz (saat 6 mı, gün mü?). Aynı set `:20` "Üç kadran: 1927, 1995, bugün" diyerek bulmacanın üçüncü değerini bu cümleye bağlıyor; oyuncu "altı"nın kadran değeri olduğunu çıkaramayabilir. Ayrıca cep saati daha önce 3:14'te durmuştu (PLAY_TR); "kaymış" açıklanmıyor.
- Not (doğrulama): Rakamlar başka yerde açıkça veriliyor: `scripts/story/campaign_objectives.gd:38` ("akrepler sırayla üç, dokuz, altı der"), `scripts/autoload/puzzle_manager.gd:322-323` ve `scenes/rooms/library_clockroom.tscn:47` ("Kadranlar sırayla üç, dokuz, altı."). Yani oyuncu kilitlenmez; sorun yalnız bu satırın belirsiz ifadesi ve açıklanmayan "kayma".
- Öneri: `Noroi: Cep saatim burada yeniden yürümüş. Şimdi altıyı gösteriyor.`
- Güven: orta

### AN1-008 · P2 · 10 · `data/dialogue/decay_cistern.json:8` ↔ `data/dialogue/library_clockroom.json:20` ↔ `scripts/world/page_pickup.gd:9`
- Alıntı: `@shilda: Altmış sekiz yıl önce yazılmış.` ↔ `@shilda: Üç kadran: 1927, 1995, bugün.`
- Neden sorun: 1927 + 68 = 1995. "Altmış sekiz yıl önce" demek şimdinin 1995 olduğunu söyler; kadran ise "bugün"ü 1995'ten ayrı bir zaman olarak sayıyor. Asıl sorun Kanon B sızıntısı: sarnıç decay bölgesinde ve `page_pickup.gd:9` de aynı bölgede "altmış sekiz yıl önce" diyor; oyuncu 1995'i burada hesaplayabiliyor. `puzzle_manager.gd:322` "1927, 1995, bugün" ile "bugün"ün hangi yıl olduğu da belirsiz kalıyor.
- Öneri: Sarnıçta: `@shilda: Çok eski. Mürekkep hâlâ silinmemiş.` `core_ascent.json:24` "Altmış sekiz yıldır" → `Çok uzun zamandır ilk kez korkuyorum.` (ya da kadranı "1927, 1995, şimdi" yerine tutarlı bir yılla değiştir).
- Güven: orta

### AN1-009 · P1 · 10 · `data/dialogue/core_threshold.json:8`
- Alıntı: `@shilda: Bizi birbirimize bağlıyor. Kırarsak ikimiz de dağılırız.`
- Neden sorun: Final akışında (PLAY_TR §6) Ruh Kesimi ile ana mühür kırılıyor ve Shilda insan formuna dönüyor; "kırarsak dağılırız" uyarısı ödenmiyor ya da finali yanlış beklentiye sokuyor. "Bir yolu vardır / Yan yana yürürsek" ile çözülmesi de mekanikle bağlı değil.
- Öneri: `@shilda: Bu taş değil, asıl mühür önemli. Onu birlikte kıracağız.` / Noroi: `Tamam. Önce eşiği geçelim.`
- Güven: orta

### AN1-010 · P1 · 5 · `data/dialogue/core_ascent.json:7`
- Alıntı: `Noroi: Ruh Kesimi mührü açar. Gölge Atılması perdeden geçirir.`
- Neden sorun: Karakter ağzından kullanım kılavuzu; oyuncuya kontrol hatırlatması diyalog kılığında. Ardından gelen `@shilda: İkisi de sende kalsın. Son mührü ben tutarım.` cevabı bağlamsız.
- Öneri: Bilgi gerekiyorsa HUD ipucuna taşı; replik: `Noroi: Elimde ne varsa yanımda.` / `@shilda: Yeter. Son mührü ben tutarım.`
- Güven: yüksek

### AN1-011 · P2 · 9 · `data/dialogue/core_ascent.json:6`
- Alıntı: `@shilda: Sayma artık. Yankı burada: saat, çiçek, mühür, hepsi aynı basamakta.`
- Neden sorun: "saat, çiçek, mühür" kütüphane sıra bulmacasının cevabı; burada ne yapılacağını söylemiyor, üçlü sıralama da (kat. 3) eski bir bulmacayı rastgele tekrar ediyor.
- Öneri: `@shilda: Sayma artık. Yukarı bak, yankı orada.`
- Güven: orta

### AN1-012 · P1 · 6 · `data/dialogue/core_ascent.json:5` ↔ `:20`
- Alıntı: `Noroi: Her basamak bir ölümümü sayıyor sanki.` ↔ `@shilda: Her basamak bir unutuşa denk geliyor.`
- Neden sorun: Aynı dosyada aynı "Her basamak bir X" kalıbı iki karakterin ağzından. Ayrıca "sanki" (kat. 1).
- Öneri: `:20` → `@shilda: Çekirdeğe yaklaştık. Ses bu yüzden değişiyor.`
- Güven: yüksek

### AN1-013 · P1 · 1/8 · `data/dialogue/core_ascent.json:22`
- Alıntı: `@shilda: O zaman konuş. Ben sana tutunurum, sen de sözlere.`
- Neden sorun: Şiirsel ama anlamsız simetri; Shilda'nın kısa, kuru sesine uymuyor.
- Öneri: `@shilda: O zaman konuş. Sesini duyduğum sürece buradasın.`
- Güven: orta

### AN1-014 · P1 · 1/6 · `data/dialogue/core_bloom_garden.json:8-9`
- Alıntı: `@shilda: Sen onları fark edince ben de ilk kez fark edildim.` / `Noroi: Demek ikimiz de buradayız. Artık yalnız değiliz.`
- Neden sorun: "Artık yalnız değiliz" doğrudan klişe listesinde ("yalnız değilsin"). Aynı tema `decay_greenhouse.json:31` ("Yalnız hissetmediğimi söylemek istedim"), `mirrors_1927.json:11` ("ilk kez yalnız izlemiyorum") ve `forbidden_wing:10` ("Bunu söyleyen ilk kişi sensin") ile 4 kez tekrarlanıyor.
- Öneri: `Noroi: Çiçekler de yorulmuş olmalı. Hep aynı yöne bakmaktan.` / Shilda: `Belki. Ben yoruldum.`
- Güven: yüksek

### AN1-015 · P1 · 1/6 · `data/dialogue/core_memory_vault.json:9-10`
- Alıntı: `Noroi: O yüzü birlikte bulacağız.` / `@shilda: Bulacağız. Bu kelimeyi söylemeyi özlemişim.`
- Neden sorun: Duygusal kapanış klişesi; "birlikte" kelimesi core dosyalarında 4 kez (ascent:16, threshold:9-10 "yan yana", vault:9, ascent:25). Kasadaki asıl ipucu (yıl sırası) ile ilgisiz.
- Öneri: `Noroi: Belki kasada yazıyordur.` / `@shilda: Yazmaz. Kendini hiç yazmadı.`
- Güven: orta

### AN1-016 · P2 · 8 · `data/dialogue/core_threshold.json:6,9-10`
- Alıntı: `@shilda: Sıcak olan sensin. Soğuk olan ben.` … `Noroi: O zaman kırmadan geçeriz. Bir yolu vardır.` / `@shilda: Vardır. Yan yana yürürsek.`
- Neden sorun: Simgesel ikilik + "bir yolu vardır" boş teselli; oyuncuya eşiği nasıl geçeceğini söylemiyor (eşikte lanet bulutu + ceset kalkanı var, PROGRESS Faz 4 T5).
- Öneri: `@shilda: Bulutun içinden yalnız geçemezsin. Bedenin kalkan olsun.` (mekaniğe bağla)
- Güven: orta

### AN1-017 · P1 · 6 · `decay_cistern.json:19` ↔ `experiment_intake.json:31`
- Alıntı: `@shilda: Sen hep soruyorsun. Bu huyun mu, yoksa lanet mi?` ↔ `Noroi: Bu iltifat mı, yoksa lanet mi?`
- Neden sorun: Aynı "X mı, yoksa lanet mi?" kalıbı iki karakterde; `awakening_vigil.json:18` "Buranın mısın, yoksa…", `experiment_observation.json:16` "Duymamak mı, yoksa…" ile birlikte "mı, yoksa" soru kalıbı 4 kez.
- Öneri: intake → `Noroi: Bunu övgü diye mi söylüyorsun?` / `@shilda: Hayır. Öyle olduğu için.`
- Güven: yüksek

### AN1-018 · P1 · 6 · "iltifat" tekrarı: `decay_garden.json:10`, `experiment_cells.json:9`, `experiment_intake.json:31`
- Alıntı: `Yeter. Daha fazla iltifat kaldıramam.` / `Bunu iltifat sayıyorum.` / `Bu iltifat mı, yoksa lanet mi?`
- Neden sorun: Üç bölgede aynı espri kalıbı; yazarın tek numarası gibi okunuyor.
- Öneri: cells:9 → `Noroi: Bunu teselli diye mi söyledin?` ; intake:31 AN1-017'deki gibi.
- Güven: yüksek

### AN1-019 · P1 · 6/8 · "Silinmeyen tek şey" tekrarı: `decay_cistern.json:21`, `library_clockroom.json:35`
- Alıntı: `Aramak seni hâlâ sen yapıyor. Silinmeyen tek şey bu.` / `Silinmeyen tek şey o defter. Hep yazardı.`
- Neden sorun: Boş derinlik + kalıp tekrarı.
- Öneri: cistern:21 → `@shilda: Sorman iyi. Unutanlar sormaz.`
- Güven: yüksek

### AN1-020 · P1 · 8 · `data/dialogue/decay_greenhouse.json:20,22`
- Alıntı: `@shilda: Işığa girersem sönerim. Bana kalan tek yer kenar.` / `@shilda: Biri bana sulamayı öğretmişti. Sonra bırakmayı da öğretti.`
- Neden sorun: Aforizma zinciri; Bölge II "Mesafeli" evresinde (PROGRESS bölge-evre: 1 Mesafeli uyanış/çürüme) Shilda fazla açık ve şiirsel konuşuyor.
- Öneri: `@shilda: Işık bana iyi gelmiyor.` / `@shilda: Biri öğretti. Sorma.`
- Güven: orta

### AN1-021 · P1 · 10 · `data/dialogue/decay_greenhouse.json:29-32` (ton/evre çelişkisi)
- Alıntı: `Noroi: Ölsem de buraya dönüyorum. Seni bulmak için mi?` / `@shilda: Yolun buraya çıkıyor çünkü ben buradayım.` / `Noroi: Yalnız hissetmediğimi söylemek istedim.` / `@shilda: Bunu bana söyleme. Alışırım.`
- Neden sorun: Hemen ardından gelen Shilda duvarı (`decay_shilda_wall.json`) bir dövüş: "Öyleyse darbeme dayan." Seradaki yakınlık, duvardaki düşmanlığı ve "Mesafeli" evreyi bozuyor. Oyuncu ilişkinin yönünü kaybediyor.
- Öneri: Bu çifti core bölgesine taşı veya sadeleştir: `Noroi: Hep buraya dönüyorum.` / `@shilda: Yol buraya çıkıyor. Benim suçum değil.`
- Güven: orta

### AN1-022 · P1 · 9 · `data/dialogue/decay_greenhouse.json:12`
- Alıntı: `@shilda: Duvarın ötesinde benden kaçacaksın. Şimdilik değil.`
- Neden sorun: Hangi duvar, neden kaçacak? Sonraki odadaki Shilda duvarı dövüşüne gönderme ama "kaçacaksın" dövüşü değil kaçışı anlatıyor; oyuncuya yanlış talimat.
- Öneri: `@shilda: Duvarın ötesinde beni geçmen gerekecek. Hazır ol.`
- Güven: orta

### AN1-023 · P1 · 9 · `data/dialogue/decay_shilda_wall.json:5-6`
- Alıntı: `Noroi: Duvarda tırnak izleri var. Hepsi aynı yüksekliğe uzanmış.` / `@shilda: Beni gözlüyorsun. Bu duvarı aşmak kolay olmayacak.`
- Neden sorun: Cevap repliğe bağlı değil (Noroi duvarı inceliyor, Shilda "beni gözlüyorsun" diyor). Tırnak izleri ipucu da hiçbir yere gitmiyor.
- Öneri: `@shilda: O izler benim. Buradan geçmene izin vermem.`
- Güven: yüksek

### AN1-024 · P1 · 9 · `data/dialogue/awakening_balcony.json:7-8`
- Alıntı: `Noroi: Sanki bir şey söylemek istiyorsun ama söylemiyorsun.` / `@shilda: Yanlış anladın. Burada seslenecek kimse yok.`
- Neden sorun: "sanki", "bir şey" (kat. 1); Shilda'nın cevabı soruyla ilişkisiz ("seslenecek kimse yok"?). Oyunun ilk odalarından biri, ton burada kuruluyor.
- Öneri: `Noroi: Bir şey diyecek gibisin.` / `@shilda: Demeyeceğim. Aşağıya bakma.`
- Güven: yüksek

### AN1-025 · P2 · 9 · `data/dialogue/awakening_vigil.json:13`
- Alıntı: `@shilda: Gideceksin. Ben iz bırakırım.`
- Neden sorun: "İz bırakırım" ne demek belirsiz (oyuncu iz mi arayacak?). İlk talimat dizisinin (sağda kapı, kırmızı yarık) sonunda kafa karıştırıyor.
- Öneri: `@shilda: Git. Ben arkandayım.`
- Güven: orta

### AN1-026 · P2 · 6/7 · `data/dialogue/awakening_vigil.json:6,10,18`
- Alıntı: `Noroi: Sen kimsin?` (first_meeting) … `Noroi: Sen kimsin? Buranın mısın, yoksa benim gibi sonradan gelen mi?` (vigil_log)
- Neden sorun: Aynı odada "Sen kimsin?" iki sette tekrar; "Buranın mısın" kulağa çeviri gibi geliyor.
- Öneri: `Noroi: Burada mı yaşıyorsun, yoksa sen de mi kapana kısıldın?`
- Güven: orta

### AN1-027 · P2 · 5 · `data/dialogue/awakening_vigil.json:21`
- Alıntı: `@shilda: Koruyorum. Kovmak değil bu, ama sana öyle görünebilir.`
- Neden sorun: Karakterin kendi niyetini açıklaması (anlatıcı sesi). Shilda'nın kısa sesine uymuyor.
- Öneri: `@shilda: Korumak bu. Fark etmez, git.`
- Güven: orta

### AN1-028 · P1 · 8 · `data/dialogue/decay_vines.json:6-9`
- Alıntı: `@shilda: Tutmakla boğmak arasındaki fark ince.` / `Noroi: Bunu bilen biri gibi konuşuyorsun.` / `@shilda: Bildiğimden değil, gördüğümden.` / `Noroi: Görmek de bir şey.`
- Neden sorun: Set tamamen aforizma ping-pongu; "Görmek de bir şey" (kat. 1 "bir şey"). Odadaki görev (çiçekli cesedi yakma) ile bağ yok.
- Öneri: `@shilda: Sarmaşık çiçeği bırakmaz. Yakman gerekecek.` / `Noroi: Neyle?` / `@shilda: Kendinle.` (mekaniğe bağla)
- Güven: orta

### AN1-029 · P2 · 1/8 · `data/dialogue/decay_garden.json:9`
- Alıntı: `Noroi: Bu bahçe sana benziyor. Sessiz ama dikenli.`
- Neden sorun: Hazır benzetme; Noroi'yi flörtöz anlatıcıya çeviriyor.
- Öneri: `Noroi: Tek kişilik. Kimse eşlik etmemiş.`
- Güven: düşük

### AN1-030 · P2 · 5/9 · `data/dialogue/decay_cistern.json:11`
- Alıntı: `Noroi: Sayfayı göğsüme koyuyorum. Gerisini su tutsun, ben yeterince unuttum.`
- Neden sorun: Karakter kendi eylemini sahne yönergesi gibi anlatıyor; "sayfayı aldım" mı (envanter/günlük) belirsiz.
- Öneri: `Noroi: Bu sayfayı alıyorum. Gerisi suda kalsın.`
- Güven: orta

### AN1-031 · P2 · 10 · `data/dialogue/decay_cistern.json:17` ↔ `experiment_observation.json:9`
- Alıntı: `@shilda: Hayır. Buraya yürüyerek geldim, birinden kaçıyordum.` ↔ `@shilda: Ben de insandım. Bu camın ardında çalışırdım.`
- Neden sorun: "Biri"nden kaçarak sarnıca gelmek ile tesiste çalışan araştırma yardımcısı olmak bağlanmıyor; "kimden" sorusu hiç cevaplanmıyor (X olduğu ima edilebilir ama metinde yok).
- Öneri: Sonradan ödenecekse mirrors_1927'de tek satır: `@shilda: O gece ondan kaçtım. Sarnıca kadar.`
- Güven: düşük

### AN1-032 · P2 · 1 · `data/dialogue/experiment_observation.json:15,17`
- Alıntı: `@shilda: Hep. Her ölümünde adını fısıldadım, sen duymadın.` / `@shilda: Ağlayamıyorum bile. Gölgenin gözü olmaz.`
- Neden sorun: "fısıldadım" klişe listesinde. "Gölgenin gözü olmaz" ise `decay_greenhouse.json:18` ("Bakmayı hiç bırakmadım") ve `mirrors_gallery.json:19-21` ("görmek istemiyorum", "Ben görmemiş olurum") ile çelişiyor.
- Öneri: `@shilda: Hep. Her seferinde adını söyledim.` / `@shilda: Ağlayamıyorum bile. Gölge ağlamaz.`
- Güven: orta

### AN1-033 · P2 · 9 · `data/dialogue/experiment_observation.json:7`
- Alıntı: `Noroi: «Saymayı bırakmıyorum, o bırakıyor.» Altındaki imza kazınmış.`
- Neden sorun: Not kime ait, "o" kim? Okuma hücresindeki "saymaya devam ettim" ile bağlantı kurulmaya çalışılmış ama anlam çıkmıyor.
- Öneri: `«Ben saymaya devam ediyorum. Denek her seferinde sıfırdan başlıyor.»`
- Güven: orta

### AN1-034 · P1 · 5/1/8 · `data/dialogue/library_reading_cell.json:5-12,15-18,21-23`
- Alıntı: `Noroi: Bekleyen biriydi sanki. Kimin geleceğini bilmeden saymış.` / `Noroi: Gizlice mum getiren, biraz da umut getirmiş olmalı.` / `Noroi: Kimin yazdığını bilmiyorum. Ama saymak onun için dua gibi olmuş.`
- Neden sorun: 15 satırlık Noroi monoloğu (dosyada başka konuşmacı yok). Her set sonu bir aforizmayla kapanıyor ("umut getirmiş", "dua gibi"). `:8` "Son çentik 1927 gecesine ait" — Noroi bir çentiğin tarihini nasıl biliyor? (kat. 10)
- Öneri: Setleri 3-4 satıra indir; `:8` → `Noroi: Son çentiğin yanına bir yıl kazınmış: 1927.`; `:18` sil; `:23` → `Noroi: Kim yazdıysa, biri gelsin istemiş.`
- Güven: yüksek

### AN1-035 · P2 · 8 · `data/dialogue/library_upper_stacks.json:10`
- Alıntı: `@shilda: Korkunun yarısı akıldır, ondan vazgeçme.`
- Neden sorun: Atasözü taklidi, bağlamsız öğüt.
- Öneri: `@shilda: Kork. Korkan dikkat eder.`
- Güven: orta

### AN1-036 · P2 · 8/1 · `data/dialogue/library_forbidden_wing.json:8-10`
- Alıntı: `@shilda: Ben de bir zamanlar bir satırdım.` / `Noroi: Şimdi buradasın. Satırdan fazlasısın.` / `@shilda: Bunu söyleyen ilk kişi sensin.`
- Neden sorun: Romantik klişe kapanışı ("bunu söyleyen ilk kişi sensin").
- Öneri: `@shilda: Benim de bir satırım vardı. Okuyan olmadı.`
- Güven: orta

### AN1-037 · P2 · 8 · `data/dialogue/library_clockroom.json:26-27`
- Alıntı: `Noroi: Sen ise hâlâ yürüyorsun. Ya da süzülüyorsun.` / `@shilda: Dışarıda sayılmam, içeride de. Arada bir yerdeyim.`
- Neden sorun: "Arada bir yerdeyim" boş derinlik; "Sen ise" yapısı çeviri kokulu.
- Öneri: `Noroi: Senin saatin durmamış ama.` / `@shilda: Benim saatim yok.`
- Güven: orta

### AN1-038 · P2 · 10 · `data/dialogue/library_clockroom.json:18`
- Alıntı: `@shilda: İki gece. İkisini de bu saatler saklıyor.`
- Neden sorun: 1995 bir "gece" olarak hiç tanımlanmadı (kabul günü, `experiment_intake.json:19` "Kabul günü"). İki olay "gece" diye eşitleniyor.
- Öneri: `@shilda: İki gün. İkisini de bu saatler saklıyor.`
- Güven: düşük

### AN1-039 · P1 · 5 · `data/dialogue/mirrors_1927.json:16-20` (X sesi)
- Alıntı: `X: Geri dönün. Sizi izlemeye devam edeceğim.` / `X: Kayıt tutan görünmemeli. İmzamı bile kazıttım.` / `X: Evet, yetki kaydındaki imza benim. Bana X deyin.`
- Neden sorun: Gizemli karakter kendini maddeler hâlinde açıklıyor (imza → yetki kaydı → ad). "Geri dönün" belirsiz (nereye? oyuncuya talimat mı?). Ölçülü kalması gereken ifşa bir soru-cevapla bitiriliyor.
- Öneri: `X: Not: denek geceyi izledi.` / `Noroi: Kimsin sen?` / `X: Kayıt tutan görünmez.` / `Noroi: O kazınmış imza senin.` / `X: X yeter.`
- Güven: orta

### AN1-040 · P2 · 1/8 · `data/dialogue/mirrors_1927.json:23`
- Alıntı: `Noroi: Pencerede ay yok, ama oda aydınlık. Gece kendi ışığını taşıyor.`
- Neden sorun: Süslü imge, bilgi taşımıyor.
- Öneri: `Noroi: Ay yok ama oda aydınlık. Işık nereden geliyor?`
- Güven: orta

### AN1-041 · P2 · 1/8 · `data/dialogue/mirrors_gallery.json:12-14`
- Alıntı: `@shilda: Beni değil. Yalnız seni, daha az acı çek diye.` / `Noroi: Acıyı benim yerime kimse seçemez.` / `@shilda: Biliyorum. Bu yüzden artık seçmiyorum, sana bırakıyorum.`
- Neden sorun: Terapi dili; "daha az acı çek diye" bozuk sözdizimi (kat. 11: "acı çekesin diye" olmalı).
- Öneri: `@shilda: Seni. Az bil, az acı çek diye.` / `Noroi: Bunu ben seçerim.` / `@shilda: Haklısın. Sor.`
- Güven: yüksek

### AN1-042 · P2 · 3 · `data/dialogue/mirrors_gallery.json:27,31`
- Alıntı: `@shilda: On iki ölüm. Her biri bir cam, her camda sen.` / `@shilda: «Üzgünüm.» On iki kez; ne fazla, ne eksik.`
- Neden sorun: Ritim kalıbı ("her biri…, her…"; "ne fazla, ne eksik"). Not: "on iki ölüm" = "on iki uyanış" (`experiment_observation.json:6,13`); tutarlı.
- Öneri: `@shilda: On iki. Hepsini izledim.` / `@shilda: Üzgünüm. On iki kez.`
- Güven: orta

### AN1-043 · P2 · 9 · `data/dialogue/mirrors_shrine.json:7-8`
- Alıntı: `Noroi: Ben de gölge bırakacağım. Ama geri alacağım.` / `@shilda: Geri almak istemezsin. Yine de niyetini anlıyorum.`
- Neden sorun: "Gölge bırakmak" tapınak mekaniği (Gölge Atılması sınavı) ile ilişkisi belirsiz; oyuncu ne bırakacağını anlamıyor.
- Öneri: `@shilda: Sunağa dokun. Gölge Atılması seni perdelerden geçirir.` (ipucuysa açık söyle)
- Güven: orta

### AN1-044 · P2 · 6 · `@shilda` set kapanışları: `library_forbidden_wing.json:10`, `core_memory_vault.json:10`, `decay_greenhouse.json:32`, `decay_garden.json:10`
- Alıntı: `Bunu söyleyen ilk kişi sensin.` / `Bu kelimeyi söylemeyi özlemişim.` / `Bunu bana söyleme. Alışırım.` / `Daha fazla iltifat kaldıramam.`
- Neden sorun: Her set Noroi'nin sıcak bir sözüne Shilda'nın duygusal "kapanış vuruşu" ile bitiyor; şablon hissi.
- Öneri: Setlerin yarısında son sözü Noroi'ye bırak veya Shilda'yı konuyu değiştirerek bitir (`Yürü.`, `Kapı orada.`).
- Güven: orta


---

## Bölüm B · Script metinleri (.gd)

### AN1-045 · P1 · 10 · `scripts/story/story_beat.gd:98`, `:226` ↔ `data/dialogue/experiment_intake.json:26-27`
- Alıntı: `Sayısız kişi bu yere girmiş.` / `Shilda: Çok fazla insan. Çoğunun adını oda unuttu.` / (final) `Bunca insan…` ↔ `Kabul defterinde on üç satır dolu. On dördüncüsü benim.`
- Neden sorun: Deney bölgesi denek sayısını kesin veriyor (13 + Noroi). Kütüphane ve final "sayısız/çok fazla" diyor. Oyuncu iki sayıyı yan yana koyunca çelişki görür.
- Öneri: Ya sayıyı koru (`On üç kişi. Hepsinin imzası kazınmış.` / `On üç ad. Oda hepsini unuttu.`) ya da intake'i "bu defterde on üç satır; başka defterler de var" diye genişlet.
- Güven: yüksek

### AN1-046 · P1 · 9 · `scripts/story/story_beat.gd:82-86`
- Alıntı: `Arşivci: Bir kayda göre kurtarıcı, ötekine göre kapıyı kilitleyen. İmza kazınmış.`
- Neden sorun: "Arşivci" daha önce tanıtılmamış bir konuşmacı; cümlenin öznesi de yok (kim kurtarıcı?). Oyuncu kimin kimden bahsettiğini çıkaramıyor.
- Öneri: Konuşmacıyı `Kayıt` yap, özneyi aç: `Kayıt: Kurucu için iki kayıt var. Birinde kurtarıcı, ötekinde kapıyı kilitleyen. İmzası kazınmış.`
- Güven: yüksek

### AN1-047 · P2 · 10 · `scripts/story/story_beat.gd:219`
- Alıntı: `Kayıt: Protokol yetkilisi: [kazınmış]. Araştırma Yardımcısı S.`
- Neden sorun: Tek satırda iki unvan; "S." yetkili mi, yardımcı mı belirsiz. Canon'a göre S. yetkili değil, yardımcı.
- Öneri: İki satıra böl: `Protokol yetkilisi: [kazınmış].` / `Yardımcı: Araştırma Yardımcısı S.`
- Güven: orta

### AN1-048 · P2 · 1/8 · `scripts/story/story_beat.gd:229`
- Alıntı: `Shilda: Seni unutturmak istediler. Ben hatırlamayı seçtim.`
- Neden sorun: Simetrik "onlar X, ben Y" kalıbı; AI repliği gibi. (Söz zemini aslında kurulmuş: `scripts/autoload/echo_manager.gd:80` ve `scenes/rooms/awakening_crypt.tscn:152` "Sen unutursan ben hatırlarım. Söz." Sorun ilişki değil, kalıbın kendisi.)
- Öneri: `Senin dosyanı da kazıdılar. Ben satırı ezberledim. Söz vermiştim.`
- Güven: orta

### AN1-049 · P2 · 10 · `scripts/story/story_beat.gd:232`, `:272`
- Alıntı: `Noroi: Bu kez kaçmayacağım, devam edelim.` / `Kızgınım, evet. Ama kaçmayacağım.`
- Neden sorun: Noroi oyun içinde hiç kaçmadı; "bu kez" geçmişte kaçtığını ima ediyor ve karşılığı yok. İki ayrı yerde aynı söz.
- Öneri: `:232` → `Devam edelim.` ; `:272` → `Kızgınım. Yine de buradayım.`
- Güven: orta

### AN1-050 · P1 · 9 · `scripts/story/story_beat.gd:253-254`
- Alıntı: `Noroi: Bu çiçekleri kime bırakıyorsun, Shilda?` / `Shilda: Bahçe işini bilir. Sen yürüdün, yansıman da yürüdü.`
- Neden sorun: Soru-cevap bağlantısız (çiçek ↔ yansıma). Aynalar bölgesinde çiçeğin yeri kurulmamış.
- Öneri: `Noroi: Bu çiçekler senin mi?` / `Shilda: Bahçeden taşıdım. Aynalar ışığı sever.` (ya da soruyu çıkar)
- Güven: orta

### AN1-051 · P2 · 10 · `scripts/story/story_beat.gd:259` ↔ `data/dialogue/mirrors_gallery.json`
- Alıntı: `Shilda: Gölgenin yansıması olmaz. Ayna yalnız seni görür.`
- Neden sorun: Galeride Shilda kendi yüzünü camda gördüğünü/unuttuğunu söylüyor. "Gölgenin yansıması olmaz" bununla çatışıyor.
- Öneri: `Bende yansıma yok artık. Ayna yalnız seni görür.` + galeri repliğini geçmiş zamana bağla ("Yüzümü en son bu camda gördüm").
- Güven: orta

### AN1-052 · P2 · 10/6 · `scripts/story/story_beat.gd:300` ↔ `data/dialogue/library_forbidden_wing.json:10`
- Alıntı: `Bunu söyleyen ilk kişi değilsin.` ↔ `Bunu söyleyen ilk kişi sensin.`
- Neden sorun: Aynı kalıp iki bölgede ters anlamla; ikinci duyulduğunda oyuncu "hangisi doğru" der, ya da şablon fark eder.
- Öneri: Birini değiştir: `:300` → `Bunu bana daha önce biri söyledi. Gitmedi.`
- Güven: yüksek

### AN1-053 · P2 · 8 · `scripts/story/story_beat.gd:326`
- Alıntı: `Noroi: Silinen hafızalar burada kaldı, hiçbiri kayıp değil artık.`
- Neden sorun: Teselli cümlesi; neye dayandığı belli değil, olay sonucu bildirmiyor.
- Öneri: `Kazınan adlar burada. Okunabiliyorlar.`
- Güven: orta

### AN1-054 · P2 · 9 · `scripts/story/story_beat.gd:74`
- Alıntı: `Noroi: Bir şey hatırlamaya çalışıyor.`
- Neden sorun: Varsayılan replik; özne yok (oda mı, gölge mi?). "Bir şey" de kategori 1.
- Öneri: `Oda bir şey hatırlıyor.` ya da bağlama göre özneyi yaz.
- Güven: orta

### AN1-055 · P2 · 9 · `scripts/story/story_beat.gd:167`
- Alıntı: `Shilda: Kimseyi feda etmeyeceğiz.`
- Neden sorun: Öncesinde fedakârlık gerektiren bir seçim gösterilmiyor; repliğin karşılığı yok.
- Öneri: Bağlam yoksa çıkar, varsa öncesinde seçimi göster (`Bir yankı burada kalmalı.` → `Kimseyi bırakmayacağız.`).
- Güven: düşük

### AN1-056 · P1 · 10/9 · `scripts/story/final_sequence.gd:94`
- Alıntı: `Shilda: Yıllarca sizi aradım; ölenler arasında ben de varım.`
- Neden sorun: Shilda o anda insana dönüşmüş; "ölenler arasında ben de varım" hem çelişik hem anlamsız. "Sizi aradım" X'e mi hitap? Hitap da karışık.
- Öneri: `Altmış sekiz yıl sizi aradım. Kayıtta ben de ölüyüm.`
- Güven: yüksek

### AN1-057 · P1 · 9 · `scripts/story/final_sequence.gd:113`, `:121-122`
- Alıntı: `X: İlk boyuttan çıkmanız beklediğimden uzun sürdü.` / `Noroi: Biz sadece insanız; ne işimiz kalır?` / `X: Bölüm iki sizsiz açılmaz.`
- Neden sorun: "Boyut" kavramı oyunda hiç kurulmadı. "Bölüm iki" karakter ağzından dördüncü duvarı kırıyor (meta). Noroi'nin sorusu çeviri kokulu.
- Öneri: `X: İlk kattan çıkmanız uzun sürdü.` / `Noroi: Artık gölge değiliz. Bizden ne istiyorsun?` / `X: Aşağıdaki kapı sizsiz açılmaz.`
- Güven: yüksek

### AN1-058 · P2 · 8 · `scripts/story/final_sequence.gd:106`
- Alıntı: `X: Sessizlik veriydi. Siz, sonuç.`
- Neden sorun: Kulağa havalı gelen, içi boş aforizma. X'in klinik sesine uyuyor ama ne demek istediği belirsiz.
- Öneri: `X: Sessiz kaldığınız her gece bir satırdı. Defter doldu.`
- Güven: orta

### AN1-059 · P2 · 10 · `scripts/story/final_sequence.gd:100`
- Alıntı: `Shilda: O gün bir kaza değil miydi?`
- Neden sorun: "Kaza" fikri yalnızca deney bölgesindeki bir patlama notuyla (story_beat ~:189) zayıf biçimde kurulu; oyuncunun çoğu bağlamı kaçırır.
- Öneri: `Patlama kaza değil miydi?` (somut olayı adlandır)
- Güven: orta

### AN1-060 · P2 · 1 · `scripts/story/final_sequence.gd:154`
- Alıntı: `Shilda: Hepsini getirmedin. Kalanlar bu odalarda sonsuza dek dolaşacak.`
- Neden sorun: "Sonsuza dek dolaşacak" klişe.
- Öneri: `Hepsini getirmedin. Kalanlar odalarda bekliyor.`
- Güven: orta

### AN1-061 · P2 · 2/11 · `scripts/story/final_sequence.gd:438`
- Alıntı: `BÖLÜM II — yakında`
- Neden sorun: Em dash + büyük/küçük harf karışımı. `BÖLÜM I SONU` ile tutarsız.
- Öneri: `BÖLÜM II · YAKINDA`
- Güven: yüksek

### AN1-062 · P1 · 10/9 · `scripts/keeper/keeper_controller.gd:608-610`
- Alıntı: `Bana… güvenebilir misin?` / `O zaman Çekirdek'e git. Birlikte mühürleyelim.`
- Neden sorun: Finalde ana mühür **kırılıyor** (Soul Slash). "Mühürleyelim" oyuncuyu ters hedefe yönlendiriyor.
- Öneri: `O zaman Çekirdek'e git. Mührü birlikte kıralım.`
- Güven: yüksek

### AN1-063 · P1 · 1 · `scripts/keeper/keeper_controller.gd:653`
- Alıntı: `Shilda: Evet. Ama bu sefer yalnız değilim.`
- Neden sorun: Brief'teki yasak klişe ("yalnız değilsin") varyantı.
- Öneri: `Evet. Bu sefer biri yanımda.` ya da `Evet. Bu sefer sen varsın.`
- Güven: yüksek

### AN1-064 · P2 · 2 · `scripts/keeper/keeper_controller.gd:573`, `:608`, `:836` (+ diğer keeper satırları)
- Alıntı: `…Acıdı. Ama affettim. Yanımda dur.` / `Bana… güvenebilir misin?` / `…Beni durduramazsın. Ben de seni durdurmayacağım.`
- Neden sorun: Shilda'nın keeper satırlarında başta/ortada "…" kullanımı sık; her duygusal anı aynı duraksamayla işaretlemek şablon gibi.
- Öneri: Üç nokta sadece gerçekten kesilen cümlede kalsın: `Acıdı. Affettim. Yanımda dur.` / `Bana güvenir misin?` / `Beni durduramazsın. Ben de seni durdurmam.`
- Güven: orta

### AN1-065 · P2 · 8/9 · `scripts/keeper/keeper_controller.gd:779`, `:896`
- Alıntı: `Şimdi değil. Oda senden önce konuşur.` / `Sen unuttun. Ben unutmadım.`
- Neden sorun: Belirsiz aforizmalar; oyuncuya bilgi ya da yön vermiyor. ":896" yine "onlar/ben" simetrisi (bkz. AN1-048).
- Öneri: `Şimdi değil. Önce odayı dinle.` / `Sen unuttun. Ben her gece saydım.`
- Güven: orta

### AN1-066 · P2 · 9 · `scripts/keeper/keeper_controller.gd:86`, `:657`
- Alıntı: `Orası güvenli değil.` / `Çünkü orası güvenli değil.`
- Neden sorun: Neden güvenli olmadığı söylenmiyor; ipucu işlevi yok.
- Öneri: `Orada zemin çöküyor.` / `Kırmızı ışık orada.` (somut tehlike)
- Güven: orta

### AN1-067 · P1 · 9/10 · `scripts/story/campaign_objectives.gd:15` ↔ `scripts/autoload/puzzle_manager.gd:700-708`
- Alıntı: `Hücre A ve B kayıtlarını oku, kapıları ceset plakasıyla aç.` ↔ `A, B ve C hücrelerindeki üç kaydı da oku; sağ kapı açılır.`
- Neden sorun: Odada üç hücre var (`experiment_cells.tscn` `CellCPlate/CellCGate`) ve çıkış üçünü de istiyor; hedef yalnız A ve B diyor. A ve B'yi okuyan oyuncu kapının neden açılmadığını anlamaz.
- Öneri: `Üç hücrenin kaydını oku; kapıları dikende ölüp bedenini plakada bırakarak aç.`
- Güven: yüksek

### AN1-068 · P1 · 9/10 · `scripts/autoload/puzzle_manager.gd:411-413` ↔ `scenes/rooms/core_bloom_garden.tscn:27-29` ↔ `campaign_objectives.gd:34`
- Alıntı: `Taşlardaki noktaları say: önce en çok, sonra en az, sonra kalan.` ↔ sahne: `Taçları say.` / `Taşlar taçlardaki çiçek sayısına göre uyanıyor` ↔ hedef: `taçları sayıp taşları uyandır`
- Neden sorun: İpucu "taşlardaki noktaları" saydırıyor, sahne ve hedef "taçlardaki çiçekleri". taç/taş yazımı da birbirine çok yakın; oyuncu neyi sayacağını karıştırır.
- Öneri: `:412` → `Taçlardaki çiçekleri say: önce en çok, sonra en az, sonra kalan.`
- Güven: yüksek

### AN1-069 · P2 · 9/10 · `scripts/autoload/puzzle_manager.gd:402`
- Alıntı: `İki mühür parçası da birleşmeden çekirdeğin savunması gevşemez.`
- Neden sorun: "Mühür parçası" kavramı var (`scripts/world/core_crystal.gd:41-43`, `scenes/rooms/library_forbidden_wing.tscn:46` "1. Mühür Parçası", `scenes/rooms/mirrors_shrine.tscn:72` "2. Mühür Parçası"), ama parçaların neye yaradığı hiçbir yerde tek cümleyle söylenmiyor. Final mührü **kırmak** olduğu halde "birleşmeden" demek, parçaların mührü onarmak için toplandığı izlenimini veriyor.
- Öneri: `İki mühür parçası olmadan çekirdeğin savunması gevşemez. Parçalar Yasak Kanat'ta ve Ayna Tapınağı'nda.`
- Güven: orta

### AN1-070 · P2 · 9 · `scripts/autoload/puzzle_manager.gd:271-273` ↔ `campaign_objectives.gd:8`
- Alıntı: `Taş mühür üç haneli bir sayı bekliyor.` / `Yarıktaki fısıltıyı dinle; duyduğun üç sembolü sırayla gir.` ↔ `Kapı açılınca sayıyı mühre yaz.`
- Neden sorun: Aynı kod için "sayı", "hane" ve "sembol" kelimeleri karışık. Hedef "sayıyı" diyor ama hangi sayı olduğunu (yarıktaki yankı) söylemiyor. "yankılanıyor", "fısıltı" kategori 1 klişeleri.
- Öneri: Hedef: `İki plakaya beden bırak. Yarıktaki sesin söylediği üç rakamı mühre gir.` İpucu: `Yarıktaki sesi dinle; duyduğun üç rakamı sırayla gir.`
- Güven: orta

### AN1-071 · P2 · 11/9 · `scripts/story/campaign_objectives.gd:46`
- Alıntı: `Beden, taş ve salla üç plakayı tut; defterdeki sırayı izle.`
- Neden sorun: "salla" (sal + -la) ilk okumada "salla!" (sallamak) diye okunur. Sal odada ancak ipucu katmanında (`puzzle_manager.gd:517`) tanıtılıyor.
- Öneri: `Üç plakayı tut: bedenle, taşla ve sal üstündeki levhayla.`
- Güven: yüksek

### AN1-072 · P2 · 11 · `scripts/story/campaign_objectives.gd:9`
- Alıntı: `Çiçeği al, kırık camda öl; çiçekli cesedin sarmaşığı yakar.`
- Neden sorun: "cesedin sarmaşığı" tamlama gibi okunuyor ("cesedin sarmaşığı"). İpucu satırı (`puzzle_manager.gd:278`) doğru: `çiçekli ceset sarmaşığı yakar`.
- Öneri: `Çiçeği al, kırık camda öl; çiçekli ceset sarmaşığı yakar.`
- Güven: yüksek

### AN1-073 · P2 · 9/11 · `scripts/autoload/puzzle_manager.gd:423`, `:537-543`
- Alıntı: `1927, sonra 1995, sonra Son.` / `Mühür, Kayıt ve Son için birer ay söyler.` / `Mühür Rafı, Son Raf, Kayıt Rafı.`
- Neden sorun: "Son" özel ad (raf/sütun etiketi) olarak kullanılıyor ama cümle içinde "son/en son" anlamıyla çakışıyor. "Son Raf" = son raf mı, "Son" adlı raf mı belirsiz.
- Öneri: Etiketi değiştir: `Veda` ya da `Son Kayıt` → `Mühür Rafı, Veda Rafı, Kayıt Rafı.` / `1927, sonra 1995, sonra son kayıt.`
- Güven: orta

### AN1-074 · P2 · 4 · `scripts/autoload/puzzle_manager.gd:706`
- Alıntı: `Üç hücrenin kayıtlarını incelemeden ilerleyemem.`
- Neden sorun: Diğer tüm ipucu `goal` satırları üçüncü şahıs/emir kipinde; bu satır Noroi'nin ağzından (1. tekil). İpucu panelinde ses kayıyor.
- Öneri: `Üç hücrenin kaydı okunmadan sağ kapı açılmaz.`
- Güven: yüksek

### AN1-075 · P2 · 3 · `scripts/story/campaign_objectives.gd:8`, `:45`, `:47`, `:50`
- Alıntı: `İki kristal, iki beden, iki plaka.` / `Üç plakayı beden, yankı ve kendinle tut` / `Kasayı beden, yankı ve kadranla aç` / `Kasayı beden, yankı, kesim ve atılışla aç`
- Neden sorun: Hedef satırları üçlü/dörtlü listelerle sıkıştırılmış; HUD'da tek satırda okunması zor, hepsi aynı ritimde.
- Öneri: İlk adımı ver, kalanı ipucuya bırak: `Kasa dört kilitli. Önce dikende öl, bedenin soldaki plakada kalsın.`
- Güven: orta

### AN1-076 · P2 · 7/11 · `scripts/story/campaign_objectives.gd:48`, `puzzle_manager.gd:561`
- Alıntı: `föydeki sırayı izle` / `İşlem föydeki sırayla ilerler.`
- Neden sorun: "Föy" az bilinen, okul/teknik bir kelime; oyuncu odadaki hangi nesne olduğunu bağlayamayabilir.
- Öneri: `deney kağıdındaki sırayı izle` (ya da nesnenin oyundaki adını kullan)
- Güven: orta

### AN1-077 · P2 · 9 · `scripts/story/campaign_objectives.gd:42` ↔ `puzzle_manager.gd:361`
- Alıntı: `Gece kendi kendine oynuyor. Gölgenin peşinden git, yankıyı dinle.`
- Neden sorun: "Gece kendi kendine oynuyor" garip; ipucundaki `Gece kendiliğinden ilerliyor` daha açık.
- Öneri: `1927 gecesi kendiliğinden oynuyor. Gölgenin peşinden git, sonunda yankıya dokun.`
- Güven: orta

### AN1-078 · P2 · 9 · `scripts/story/campaign_objectives.gd:105` ↔ `docs/reference/PLAY_TR.md:31`
- Alıntı: `Kırık Geçit açık. Kırmızı yarıklara basma.`
- Neden sorun: PLAY_TR çözümü "yarıklardan Dash ile atla". "Basma" yasak bildiriyor ama nasıl geçileceğini söylemiyor.
- Öneri: `Kırık Geçit açık. Kırmızı yarıkların üstünden atıl.`
- Güven: orta

### AN1-079 · P2 · 1 · `scripts/autoload/puzzle_manager.gd:221`
- Alıntı: `Karanlıkta yolu ölülerin ışığı gösterir.`
- Neden sorun: Diğer ipuçları somutken bu satır süslü bir özdeyiş.
- Öneri: `Karanlıkta çiçekli ceset ışık verir.`
- Güven: orta

### AN1-080 · P1 · 10 · `scripts/ui/region_title_card.gd:9`, `:12`
- Alıntı: `HAFIZA KÜTÜPHANESİ · Yazılı Günahlar` / `HAFIZA ÇEKİRDEĞİ · Son Karar`
- Neden sorun: v0.10.1'de `core_choice` kaldırıldı; Çekirdek'te oyuncunun verdiği bir karar yok. "Son Karar" var olmayan bir seçim vaat ediyor. "Günah" teması da oyunun hiçbir yerinde kurulmuyor (kütüphane kazınmış kayıtlar/silme emri üzerine).
- Öneri: `Son Mühür` / `Kazınmış Kayıtlar`
- Güven: yüksek

### AN1-081 · P2 · 1/8 · `scripts/ui/region_title_card.gd:8`, `:10`
- Alıntı: `Zamanın Çürüttüğü Kökler` / `Ruhun Parçalandığı Yer`
- Neden sorun: Genel "dark fantasy" alt başlıkları; bölgeye özgü bir şey söylemiyor, AI kokulu. Diğerleri (`İlk Anı`, `Ters Yansımalar`) somut.
- Öneri: `Kapatılan Sera` / `On Dört Denek`
- Güven: orta

### AN1-082 · P1 · 6/2 · `scripts/world/awakening_seal_echo_recall.gd:21-22`, `scripts/autoload/echo_manager.gd:55`, `scripts/world/code_seal_base.gd:80`, `:83`
- Alıntı: `3 — 1 — 4. Bunu hiç duymadım, ama ellerim biliyor.` / `Rüyamda gördüm: 3 — 1 — 4. Aklım bilmiyor ama ellerim biliyor.` / `Ellerim bu şifreyi nereden biliyor?!` / `Zihnimde başka biri var. Parmaklarımı kim yönetiyor?!`
- Neden sorun: "Ellerim biliyor" kalıbı üç yerde tekrar; em dash'li rakamlar ve `?!` abartısı. "Zihnimde başka biri var" ele geçirilme ima ediyor ama sonradan karşılığı yok. Ayrıca aynı kod için "duymadım" / "rüyamda gördüm" / "yankıda duydum" (`:18`, `:28`) birbiriyle çelişen üç kaynak veriyor.
- Öneri: Tek kaynak seç (yarıktaki yankı): `Yarıktaki ses üç, bir, dört dedi.` ; günlük: `Yarığın sayısı: 3-1-4. Bir önceki ölümümden kalmış.` ; `:83` satırını sil.
- Güven: yüksek

### AN1-083 · P2 · 9/10 · `scripts/main.gd:176-178`
- Alıntı: `Gözlerin açılıyor. Saat durmuş. Biri nefesini tutmuş.` / `Bu oda seni tanıyor. Sen onu tanımıyorsun.` / `Noroi: Burası neresi, neden uyanamıyorum?`
- Neden sorun: Anlatıcı "gözlerin açılıyor" diyor, Noroi hemen ardından "uyanamıyorum" diyor; oyuncu uyanık mı rüyada mı karışıyor. "Biri nefesini tutmuş" kim olduğu belirsiz (Shilda'ya ima ise iyi, ama sonra bağlanmıyor).
- Öneri: `Noroi: Burası neresi? Nasıl geldim?`
- Güven: orta

### AN1-084 · P2 · 6/1 · `scripts/main.gd:186-187`, `scripts/world/corpse.gd:508`, `scripts/autoload/echo_manager.gd:50`, `:186`
- Alıntı: `Yine bu yatak. Oda saydı. Sen unuttun.` / `Bir şey eksik. Duvarlar hatırlıyor.` / `Yine unuttum ama oda unutmadı.` / `Unutmuşum ama oda unutmamış.` / ` — oda hatırlıyor, ben unutmuşum.`
- Neden sorun: Oyunun adı olan motif ("oda hatırlar, sen unutursun") beş+ yerde neredeyse aynı cümleyle tekrar ediyor; slogan etkisini yitiriyor. `:186` em dash ile başlıyor.
- Öneri: Motifi başlık/jenerik ve bir-iki kilit anla sınırla; ötekileri somutlaştır: `Yine bu yatak. Duvardaki çentikler arttı.`
- Güven: yüksek

### AN1-085 · P1 · 1 · `scripts/story/shilda_garden_trust.gd:26`, `:42`
- Alıntı: `Burada güvendesin. Çiçekler fısıldıyor.` / `Acele ediyorsun. Burada güven adım adım kazanılır.`
- Neden sorun: "fısıldıyor" yasak klişe; "güven adım adım kazanılır" kişisel gelişim kitabı cümlesi. Shilda bu aşamada (stage 1 Mesafeli) bu kadar teselli edici konuşmamalı.
- Öneri: `Burada kök tutmaz. Durabilirsin.` / `Acele ediyorsun. Kökler acele edeni çeker.`
- Güven: yüksek

### AN1-086 · P2 · 7 · `scripts/story/shilda_garden_trust.gd:37-38`
- Alıntı: `Noroi: Seni dinliyorum. Çiçeklere zarar vermedim.` / `Fark ettim, aceleci değilsin. Sana inanmak istiyorum.`
- Neden sorun: "Sana inanmak istiyorum" çeviri kokulu (I want to believe you). Noroi'nin savunması bağlamsız (kimse suçlamadı).
- Öneri: `Noroi: Çiçeklere dokunmadım.` / `Gördüm. Yavaş yürüyorsun. İyi.`
- Güven: orta

### AN1-087 · P2 · 7/5 · `scripts/world/s_room_shrine.gd:8`, `:12-13`
- Alıntı: `Bu oda benim insan zamanımdı.` / `Ortak bir işimiz var: bu odayı unutuluştan çıkarmak.` / `Birlikte. Bölüm bitmedi; kapılar hâlâ bizi bekliyor.`
- Neden sorun: "İnsan zamanımdı" çeviri kokulu. "Ortak bir işimiz var" yazı ekibinin aşama adını (Ortak amaç) karaktere söyletiyor. "Bölüm bitmedi" meta (bkz. AN1-057).
- Öneri: `İnsanken burada otururdum.` / `Bu odayı kimse hatırlamıyor. Biz hatırlayalım.` / `Kapılar daha bitmedi.`
- Güven: orta

### AN1-088 · P2 · 8/1 · `scripts/world/encounter_zone.gd:61-62`, `:87`
- Alıntı: `Dur. Duvarın ardında unutmaman gereken bir şey var.` / `Ama önce göster bana: benden kaçabilir misin?` / `Bazen gerçeğe giden yol duvardan geçer.`
- Neden sorun: Boss klişesi ("göster bana"), "bir şey" belirsizliği ve son satırda boş özdeyiş.
- Öneri: `Dur. Duvarın ardında senin kaydın var.` / `Ben duvarı yıkarım. Sen yolumdan çekil.` ; `:87` sil ya da `Duvar yıkıldı. Kaydın orada.`
- Güven: orta

### AN1-089 · P2 · 1/8 · `scripts/world/corpse.gd:491`, `:500-501`
- Alıntı: `Raflar fısıldıyordu; sayfalar adımı biliyordu.` / `Gölgenin pençesi vurdu ama gözleri ağlıyordu.` / `Gölge fısıldadı: Uyu ve unut.`
- Neden sorun: Ölüm anısı satırlarının çoğu somut (`Taş zemin soğuktu.`, `Kırmızı sis nefesimi aldı.`); bu üçü klişe ("fısıldıyordu", "gözleri ağlıyordu").
- Öneri: `Raflar devrildi; bir sayfada adım yazıyordu.` / `Gölgenin pençesi vurdu. Yüzü ıslaktı.` / `Gölge "uyu" dedi.`
- Güven: orta

### AN1-090 · P2 · 9 · `scripts/world/corpse.gd:509`
- Alıntı: `Bir ses, bir dahaki sefere sağa bakma, dedi.`
- Neden sorun: Rastgele ölüm anısı yön tavsiyesi veriyor; oyuncu bunu ipucu sanıp oda çıkışının (hep sağda) tersine yönelebilir.
- Öneri: `Bir ses, bir dahaki sefere yavaş yürü, dedi.`
- Güven: orta

### AN1-091 · P2 · 10 · `scripts/world/memory_shrine.gd:31`, `:55`, `:58`
- Alıntı: `Müdür serayı kapattı.` / `Sayıyı müdüre gösterdim; susturdu, odayı kilitledi.`
- Neden sorun: "Müdür" yalnız bu dosyada geçiyor. Oyunun geri kalanında otorite "Kurucu" / "X" / "Protokol yetkilisi". Oyuncu müdürün X olup olmadığını bilemiyor.
- Öneri: Kurucu ise `Kurucu` yaz; ayrı biriyse bir kez tanıt (`Müdür, Kurucu'nun adamı`).
- Güven: orta

### AN1-092 · P2 · 9 · `scripts/story/page_order_puzzle.gd:150-153`
- Alıntı: `Kaydı sen mi sildin?` / `Hayır. Kazıyan ben değilim, kopyasını sakladım.` / `O zaman neden sakladın?` / `Biri gelip soracak diye.`
- Neden sorun: "O zaman neden sakladın?" mantık bağı yanlış ("sen silmediysen neden sakladın" sorusu bir öncekinden çıkmıyor).
- Öneri: `Neden kopyasını tuttun?` / `Biri gelip soracak diye.`
- Güven: orta

### AN1-093 · P2 · 9 · `scripts/world/vine_interact.gd:21`
- Alıntı: `Kesersem yol kalır, kol da aynı düğümü çözer.`
- Neden sorun: "yol kalır" anlaşılmıyor (açılır mı, kapalı mı kalır?). İki çözüm yolu olduğu net değil.
- Öneri: `Keserek de açılır, koldan da çözülür.`
- Güven: orta

### AN1-094 · P2 · 1 · "bir şey" / "fısıl-" yoğunluğu (çoklu dosya)
- Alıntı (örnekler): `İçimde bir şey büyüyor.` (`curse_manager.gd:105`) / `İçimde bir şey kıpırdıyor, ama henüz uyanmadı.` (`player_controller.gd:548`) / `Bir şeyi unuttum.` (`death_manager.gd:544`) / `Bir şey açıldı.` (`hud_controller.gd:1371`) / `Bir şey bu kapıyı içeriden tutuyor.` (`room_transition.gd:24`)
- Neden sorun: Çıkarılan metinde "bir şey" ~32 kez (dlg 9, gd 14, tscn 9), "fısıl-" 14 kez geçiyor. Tek tek kabul edilebilir; birikince belirsiz, yer tutucu dil hissi veriyor. `Bir şey açıldı.` HUD bildirimi olarak neyin açıldığını söylemiyor.
- Öneri: HUD: `Kapı açıldı.` / `Geçit açıldı.` (nesne adıyla); lanet: `Damarlarım yanıyor.`; ötekilerde somut nesne adı.
- Güven: orta

### AN1-095 · P2 · 1/9 · `scripts/ui/possession_overlay.gd:14`
- Alıntı: `Bilincin karanlığın içinde kayboldu.\nSon kayıt noktasından yeniden başlayacaksın.`
- Neden sorun: İlk cümle klişe. İkinci cümle oyunun "ölüm son değil, beden odada kalır" kuralıyla karışabilir: ele geçirilmede cesedin kalıp kalmadığını söylemiyor.
- Öneri: `Lanet bedenini aldı.\nSon mühürden yeniden başlıyorsun.`
- Güven: orta

### AN1-096 · P2 · 9 · `scripts/ui/journal_ui.gd:330` ↔ `scripts/autoload/soul_manager.gd:99,109`
- Alıntı: `Parçalanmış Ruhlar %d/%d` ↔ `Ruhlar %d/%d` / `hepsi özgür`
- Neden sorun: Günlükte "Parçalanmış Ruhlar" sayacı var ama bu kavram diyalogda hiç tanıtılmıyor; oyuncu neyi topladığını bilmiyor. Finaldeki `Hepsini getirmedin` (AN1-060) bu sayaca bağlı ise bağlantı kurulmuyor.
- Öneri: İlk ruh bulunduğunda tek satır: `Noroi: Bu bir denek. Ruhu burada takılmış.` ; sayaç: `Kayıp Denekler %d/%d`
- Güven: orta

## Bölüm C · Sahne metinleri (.tscn)

### AN1-097 · P1 · 10 · `scenes/rooms/mirrors_shrine.tscn:84` ↔ `scenes/rooms/mirrors_shrine.tscn:75`
- Alıntı: `Ona güvenirsen birlikte mühürlersiniz. Bağı koparırsan onu burada bırakırsın.` / `İki ad, bir mühür; Çekirdek'i ancak birlikte kapatırız.`
- Neden sorun: Final mührü kırıyor (core_defense.gd:14 "mührü birlikte kıralım", Soul Slash ana mührü kırar). Burada iki kez "mühürlemek/kapatmak" deniyor. Ayrıca "Bağı koparırsan onu burada bırakırsın" bir seçim vaat ediyor, ama core_choice v0.10.1'de kaldırıldı. Oyuncu olmayan bir dalı bekler. AN1-062 ile aynı aile.
- Öneri: `Yansıma|Ona güvenirsen mührü birlikte kırarsınız. Kılıç kaldırırsan yine buraya dönersin.` ; `Noroi|İki ad, bir mühür. Çekirdeği ancak birlikte kırarız.`
- Güven: yüksek

### AN1-098 · P1 · 10 · `scenes/rooms/library_forbidden_wing.tscn:71` ↔ `scenes/rooms/core_memory_vault.tscn:34` ↔ `scenes/rooms/decay_catacombs.tscn:190`
- Alıntı: `Ek not: Deney başarısız olursa Bekçi Shilda denekleri unutturacak, kayıtları tutacak.` / `Unutmayı yasaklayan kişi, tesisi kendi seçimiyle içeriden kilitledi.` / `Tesisi içeriden kilitleyeceğim. Kimse çıkmayacak. Ben de.`
- Neden sorun: Üç kaynak Shilda'nın rolünü üç farklı biçimde anlatıyor. Biri "unutturan bekçi", biri "unutmayı yasaklayan kişi", biri de kim olduğu söylenmeyen bir "kilitleyen". Ayrıca 1927 tarihli bir deney belgesi onu "Bekçi Shilda" diye adıyla ve unvanıyla anıyor. Oysa her yerde "Araştırma Yardımcısı S." deniyor, "Bekçi" unvanı da gölge dönemine ait. Oyuncu "tesisi kim kilitledi, Shilda mı X mi" sorusunu çözemiyor.
- Öneri: forbidden_wing: `Ek not: Deney başarısız olursa Araştırma Yardımcısı S. kayıtları tutacak.` ; memory_vault: `Ses|Tesisi içeriden kilitleyen kişi bir daha çıkmadı.` (konuşanın kim olduğu bir yerde kesinleşmeli)
- Güven: orta

### AN1-099 · P1 · 10 · `scenes/rooms/mirrors_labyrinth.tscn:49` ↔ `scenes/rooms/experiment_intake.tscn:171`
- Alıntı: `Ben otuzuncu sendim. Mühürlerin kapandığı günü hatırlıyorum.` ↔ `On üç satır çizik. On dördüncüsü hâlâ açık.`
- Neden sorun: Noroi 14. denek, kabul defterinde on üç satır var. Yansımanın "otuzuncu sen" demesi döngü sayısı mı, denek sayısı mı, belirsiz. AN1-045'teki denek sayısı çelişkisini büyütüyor. "Mühürlerin kapandığı gün" 1927'yi kastediyorsa, Noroi'nin bir kopyası 1995'ten önceki olayı nasıl hatırlıyor?
- Öneri: `Yansıma|Ben bir önceki döngüdeki sendim. Buraya kadar geldim, sonra yine uyandım.`
- Güven: orta

### AN1-100 · P1 · 6/8 · Kanıt ödülü kalıbı: `scenes/rooms/core_last_record.tscn:180`, `experiment_twin_lab.tscn:158`, `library_archive_vault.tscn:161`, `library_forbidden_wing.tscn:121`
- Alıntı: `kayıt açık kalsın, biri hatırlasın.` / `kayıt silinmeyecek, biri hatırlamak zorunda.` / `kütüphane unutmaz, ben de unutmayacağım.` / `Bir gün biri okuyacak. O gün yalnız kalmam.`
- Neden sorun: Dört ayrı bölgenin kasa ödülü aynı ahlak cümlesiyle bitiyor: "biri hatırlasın". Oyuncu üçüncüde artık okumuyor. Ödül yeni bir olgu vermeden temayı tekrar söylüyor (kat. 8). "Oda hatırlar" motifiyle birleşince (AN1-084) yorucu oluyor.
- Öneri: Her ödüle yeni bir somut olgu ver. Örnek: core_last_record `Son satır: “Denek 14'ün adı kazınmadı. Ben kazımadım.”` ; twin_lab `Altta el yazısı: “Tartı 14'te iki kez ölçtü. İkincisi doğruydu.”`
- Güven: yüksek

### AN1-101 · P1 · 6 · Shilda'nın not tepki kalıbı: `decay_catacombs.tscn:231`, `decay_cistern.tscn:219`, `experiment_cells.tscn:563`, `experiment_observation.tscn:101`, `library_hall.tscn:429`, `library_forbidden_wing.tscn:121`
- Alıntı: `Yarım kalanları bitirmeyi severim. Bunu da bitirelim.` / `İzlemek de bir ortaklık. Bunu iyi bilirim.` / `Kimse sormadı mı? Sorarsan belki cevap veririm.` / `Su çekilsin… Çocukken de böyle şeyler dilerdim galiba.` / `Biri okuyacak diye yazmış. Ben okudum; yeter mi bilmem.`
- Neden sorun: Altı "S. notu" çiftinin hepsi aynı şablonla kurulmuş. Önce Noroi notu okuyor, ardından "Devamı X'te olmalı" geliyor, sonra need_line "Y; ama önce Z okumalıyım", en sonda da Shilda'nın kendine dönük tek bir iç görüsü. Tepkilerin hepsi iki kısa cümle ve aynı ritimde. Şablon görünür olunca keşif hissi kayboluyor.
- Öneri: Tepkilerin yarısını kaldır veya Noroi'ye ver; kalanları çeşitlendir. Örnek cells: `Shilda|…Bu benim el yazım.` ; observation: tepkiyi sil, sessizlik bırak.
- Güven: yüksek

### AN1-102 · P1 · 6/8 · `repeat_line` aforizmaları: `decay_greenhouse.tscn:166,176`, `decay_vines.tscn:461`, `mirrors_gallery.tscn:145`, `library_reading_cell.tscn:50`, `library_upper_stacks.tscn:84`
- Alıntı: `Burası bekleyerek büyümüş.` / `Camın öbür tarafı daha canlı görünüyor. Hep öyle olur.` / `Boğmuyor, tutuyor.` / `Üzgün, ama güzel.` / `Biri buraya sevgiyle gelmiş.` / `Çok yazılmış, az doğru.`
- Neden sorun: Dekor incelemelerinin çoğu "gözlem + kısa bilgece yorum" kalıbında. Tipik AI kalıbı bu: her nesneye duygusal bir son cümle ekleniyor. "Boğmuyor, tutuyor." Shilda'nın "Tutmakla boğmak arasındaki fark ince." satırının yankısı (kat. 6). İyi örnekler ("Demirde iki el izi. Biri küçük, biri büyük.", "Duvarda aynı boyda parmak izleri. Hepsi yukarı uzanıyor.") yorumsuz, somut ayrıntıyla çalışıyor.
- Öneri: Yorum cümlesini at, somut ayrıntıyı tut. `Kökler camı çatlatmış.` ; `Sarmaşık çiçeğin sapına dolanmış.` ; `Çatlaklar bir yüz oluşturuyor.` ; `Kuru çiçek. Sapı bir iple bağlanmış.`
- Güven: yüksek

### AN1-103 · P2 · 10 · `scenes/rooms/experiment_observation.tscn:101` ↔ `:103`
- Alıntı: `Bugün biri cama el koydu. Ben değildim.` / `Ama izledim. Hâlâ izliyorum. S.` ↔ kanıt: `Cam notunda S., kimsenin camı bırakmadığını yazmış: izlemiş ve hâlâ izliyor.`
- Neden sorun: Kanıt özeti, notun söylemediği bir şeyi söylüyor ("kimsenin camı bırakmadığı"). Not "biri cama el koydu" diyor. Günlük kanıtı yanlış özetliyor.
- Öneri: kanıt: `Cam notunda S., birinin cama el koyduğunu yazmış; kendisi değil, ama izlemiş.`
- Güven: yüksek

### AN1-104 · P2 · 10 · `scenes/rooms/experiment_cells.tscn:140` ↔ `:143`
- Alıntı: `Çizgilerin sonunda taze bir iz var: «14».` ↔ `Altında silik bir iz: Denek 14.`
- Neden sorun: Aynı iz diyalogda "taze", kanıtta "silik". Ayrıca "Biri benden önce bu sırayla geçmiş" cümlesi, izin Noroi'nin kendisi olduğu (Denek 14) çıkarımıyla çelişiyor. Bilinçli bir ipucuysa çok örtük.
- Öneri: diyalog: `Çizgilerin sonunda bir iz: «14». Benden önce biri bu sırayla geçmiş… ya da ben.` ; kanıt: `Altında bir iz: 14.`
- Güven: orta

### AN1-105 · P2 · 9 · `scenes/rooms/experiment_cells.tscn:528`
- Alıntı: `Üç kayıt, üç boş hücre. Biri kalmamış.`
- Neden sorun: Hücreler boşsa "biri kalmamış" ne demek? Hiçbiri kalmamış mı, bir kaydın eksik olduğu mu (C silinmiş)? Belirsiz.
- Öneri: `Üç hücre, iki kayıt. C'nin kaydı silinmiş.`
- Güven: orta

### AN1-106 · P1 · 11/9 · `scenes/rooms/library_archive_vault.tscn:123` ve `:91`
- Alıntı: `raflar tarih sırasıyla çalınır.` / `Kayıt Kasım'da kapatıldı, Son iş Temmuz'da düzeltildi.`
- Neden sorun: "Raflar çalınır" yanlış fiil: "çalınmak" hırsızlık ya da çalgı anlamına gelir. Oyuncu rafla ne yapacağını anlamaz; diyalog ve fail_line "Yanlış raf" diyor, doğrusu "çekilir". İkinci alıntıda virgülden sonra "Son" büyük harfle yazılmış. Bunun kadran adı olduğu anlaşılmıyor, yazım hatası gibi duruyor.
- Öneri: `Kadranlar bu sırayla ay ister; raflar tarih sırasıyla çekilir.` ; `Kayıt Kasım'da kapatıldı; “Son” işi Temmuz'da düzeltildi.`
- Güven: yüksek

### AN1-107 · P2 · 9 · `scenes/rooms/library_archive_vault.tscn:46` ↔ `:202-204`
- Alıntı: `Mühür 1927 Nisan'ında vuruldu.` ↔ `Kasa bu kez Mühür kadranını Mart'a çevirtiyor.`
- Neden sorun: "Mühür vurulmak" Türkçede belgeye damga basmak demek; ama oyunda "mühür" bir kilit/büyü nesnesi, karışıklık yaratıyor. Yankı Sınavı'nda kadranın kayıttaki Nisan değil Mart istemesine dair hiçbir gerekçe yok. Oyuncu bunu kayıtla çelişki olarak okur.
- Öneri: `Mühür 1927 Nisan'ında basıldı.` ; sınav: `Kasa bu kez bir ay geriden istiyor: Mühür kadranı Mart.`
- Güven: orta

### AN1-108 · P2 · 9 · `scenes/rooms/library_hall.tscn:172` ↔ `scenes/rooms/library_witness.tscn:246`
- Alıntı: `Raflar Kayıt A'da. Kartlar: önce deney, sonra kapı, en son mühür.` / `Mühürde üç boşluk var: saat, çiçek, mühür.`
- Neden sorun: "Raflar Kayıt A'da" çevrilmiş not gibi duruyor (anlamı: raf sırası A kaydında yazılı). İkinci satırda da mührün üçüncü boşluğunun adı "mühür"; döngüsel ve kafa karıştırıcı.
- Öneri: `Raf sırası A kaydında. Kart sırası: önce deney, sonra kapı, en son mühür.` ; `Mühürde üç boşluk var: saat, çiçek ve damga.`
- Güven: orta

### AN1-109 · P2 · 10 · `scenes/rooms/library_upper_stacks.tscn:36-38` ↔ `scenes/rooms/library_forbidden_wing.tscn:71`
- Alıntı: `Ses Arşivi Projesi — kayıp bir sesi sonsuza dek saklamak.` / kanıt: `Çekirdek deneyi kayıp bir sesi saklamak için başlamış.` ↔ `Hafıza Çekirdeği Deneyi — başlatıldı.`
- Neden sorun: Aynı deneyin iki ayrı adı ve amacı var (ses arşivi ile hafıza çekirdeği). Bunu birleştiren bir satır yok. "Sonsuza dek" kat. 1.
- Öneri: `Ses Arşivi Projesi: kayıp bir sesi saklamak. Sonraki sayfada yeni ad: Hafıza Çekirdeği.`
- Güven: orta

### AN1-110 · P2 · 4/1 · `scenes/rooms/library_upper_stacks.tscn:28`
- Alıntı: `Ciltlediğim kitaplar senin elinden geçti, gezgin.` / `Kılıç bedenleri keser; mühürleri ancak ruh keser.`
- Neden sorun: "Gezgin" hitabı jenerik fantastik RPG kalıbı; oyunun tesis/arşiv dünyasında yabancı kalıyor. İkinci satır, simetrik aforizmayla verilmiş bir mekanik tutorial (kat. 3).
- Öneri: `Ciltlediğim kitaplar senin elinden geçti, on dört.` ; `Bu mühürler kılıçla açılmaz. Yasak kanatta başka bir şey var.`
- Güven: orta

### AN1-111 · P2 · 11/4 · `scenes/rooms/library_forbidden_wing.tscn:49`
- Alıntı: `Shilda|(uzaktan) Diğer yarısı aynaların ardında.`
- Neden sorun: Sahne yönergesi "(uzaktan)" oyuncu metninin içinde kalmış. Diyalog kutusunda parantezli not, senaryo artığı gibi görünüyor.
- Öneri: `Shilda|Diğer yarısı aynaların ardında.` (uzaklık sesle ya da efektle verilsin)
- Güven: yüksek

### AN1-112 · P2 · 10 · `scenes/rooms/mirrors_gallery.tscn:155` ↔ `:51`
- Alıntı: `On iki ölüm, her cama bir tane. Hepsini o sayıyormuş.` ↔ `duvar, hatırladığımdan fazla beden sayıyor.`
- Neden sorun: Sabit "on iki" sayısı, oyuncunun gerçek ölüm sayısıyla çelişiyor (decay_shilda_wall.tscn:75'te `{deaths}` değişkeni kullanılıyor). Aynı odada kanıt "hatırladığımdan fazla" diyor.
- Öneri: `Her cama bir ölüm. Hepsini o saymış.` (sayı yoksa çelişki de olmaz) ya da `{deaths}` kullan.
- Güven: yüksek

### AN1-113 · P2 · 1 · `scenes/rooms/core_last_record.tscn:224`, `scenes/rooms/awakening_passage.tscn:223`
- Alıntı: `Yankı, bu sayfayı kimsenin silmediğini fısıldadı.` / `Yankı taşı sırayı fısıldıyor.`
- Neden sorun: "Fısıldamak" kat. 1 kalıbı (toplam sayım için bkz. AN1-094). İkinci satırda ipucunun nasıl duyulacağı belirsiz: taşla etkileşince mi, yakınında mı?
- Öneri: `Bu sayfayı kimse silmemiş.` ; `Yankı taşına dokununca sıra duyuluyor.`
- Güven: yüksek

### AN1-114 · P2 · 6/8 · Yankı Sınavı ödül gövdeleri: `experiment_twin_lab.tscn:199`, `decay_rootworks.tscn:341`, `mirrors_inverse_hall.tscn:193`, `library_archive_vault.tscn:206`
- Alıntı: `Terazi bu kez hatayı affetmedi ama doğruyu iki kez tarttı. İkiz deney sonunda tek ses oldu.` / `bahçıvanın defteri sana güvendi.` / `Ayna sırayı tersten okudu ve seni tanıdı.`
- Neden sorun: Bütün ödüller nesneyi kişileştiriyor (terazi affetmedi, defter güvendi, ayna tanıdı). "İkiz deney sonunda tek ses oldu" bir anlam taşımıyor. Archive_vault'taki ödül ("önemli kayıt iki kez mühürlenirdi") ise somut ve iyi.
- Öneri: twin_lab: `Terazi iki kez tarttı; ikisi de aynı çıktı.` ; rootworks: `Taş yerinde kaldı, kökler sırasız da uyandı.` ; inverse_hall: `Ayna sırayı tersten okudu. Yansıma bu kez arkanda kaldı.`
- Güven: orta

### AN1-115 · P2 · 9 · `scenes/rooms/decay_greenhouse.tscn:52`
- Alıntı: `Altında dokuz damla. Sayı değil, sıra: yedi, iki, dokuz.`
- Neden sorun: "Sayı değil, sıra" deyip ardından sayı sıralamak çelişkili duruyor. Kastedilen "toplama değil, sırayla gir".
- Öneri: `Altında dokuz damla. Bunlar toplanmaz, sırayla girilir: yedi, iki, dokuz.`
- Güven: orta

### AN1-116 · P2 · 9 · `scenes/rooms/decay_cistern.tscn:219`
- Alıntı: `Altında bir dilek: “S. uyanınca su çekilsin.”`
- Neden sorun: 1927'de S.'nin uyuduğuna ya da baygın olduğuna dair bir bağlam yok; bu notu kim, kime yazmış? Oyuncu "S. uyanınca" kısmını çözemez.
- Öneri: `Altında başka bir el: “S. dönene kadar su çekilmesin.”` (ya da S.'nin hastalığı bir başka notta kurulsun)
- Güven: düşük

### AN1-117 · P2 · 10 · `scenes/rooms/decay_rootworks.tscn:151-153`
- Alıntı: diyalog `Kapı üç ağırlık ister: beden, taş ve yukarıdaki levha.` ↔ kanıt `Su, kök, çiçek. Taş, beden ve yukarıdaki levha kapıyı birlikte tutar.`
- Neden sorun: İkinci sayfanın kanıtı, ancak üçüncü sayfada okunan "su, kök, çiçek" sırasını şimdiden yazıyor. Günlük, oyuncunun henüz bulmadığı bilgiyi veriyor.
- Öneri: kanıt: `Taş, beden ve yukarıdaki levha kapıyı birlikte tutar. Levhaya su yükselince çıkılır.`
- Güven: yüksek

### AN1-118 · P2 · 6/10 · `scenes/rooms/experiment_intake.tscn:58` ↔ `scenes/rooms/core_memory_vault.tscn:79-81`
- Alıntı: `Denek 14 benim.` ↔ `Noroi|O gece beni unutmayan tek kişi Shilda'ydı.` / `O denek bendim.`
- Neden sorun: "Denek 14 = Noroi" açıklaması experiment bölgesinde düz bir cümleyle veriliyor, Çekirdek'teki Hafıza Kasası ise bunu doruk noktası gibi yeniden açıklıyor. İkinci açıklama yeni bir şey söylemiyor, gerilim de kayboluyor.
- Öneri: intake: `Askıdaki paltonun cebinde bir saat kayışı. Benimkine benziyor.` (şüphe bırak) ; kasa doruk olarak kalsın.
- Güven: orta

### AN1-119 · P2 · 1/8 · `scenes/rooms/mirrors_labyrinth.tscn:66`, `scenes/rooms/mirrors_inverse_hall.tscn:150`
- Alıntı: `Bu yerde zaman benim bildiğim gibi akmıyor.` / `Aynada gördüğün sen değilsin; odanın hatırladığı biri.`
- Neden sorun: Birincisi hazır bir klişe. İkincisi kanıt metninde ikinci tekil şahsa geçiyor; diğer kanıtlar birinci tekil ya da nesnel anlatımda. "Odanın hatırladığı" ayrıca AN1-084'teki motifin tekrarı.
- Öneri: `Aynadaki yüz benden yaşlı.` ; `Aynadaki yüz benim değil. Ters dönen yalnız yön, kayıt değil.`
- Güven: orta

### AN1-120 · P2 · 5 · `scenes/rooms/decay_catacombs.tscn:75`
- Alıntı: `Shilda|Burada yolu ölülerin ışığı gösterir.` / `Çiçekli bir beden fener gibi yanar.` / `Çiçek kaynağı tükenmez; ölünce yine alırsın.` / `Uçurumda beden köprü olur; dönüşte de orada durur.`
- Neden sorun: Shilda dört ardışık satırda üç ayrı mekaniği anlatıyor; ışık, çiçek kaynağı ve köprü bir arada bilgi dökümü (kat. 5). "Çiçek kaynağı" oyun terimi gibi duruyor. Köprü bilgisi bu odada gerekmiyorsa ötelenebilir.
- Öneri: `Shilda|Çiçekle ölürsen bedenin yanar. Karanlıkta fener olur.` ; `Shilda|Çiçek bitmez. Ölünce yine alırsın.` (köprü satırını uçurumun önüne taşı)
- Güven: orta

### AN1-121 · P2 · 9 · `scenes/rooms/awakening_crypt.tscn:39-41`
- Alıntı: `Bu yataklar beni doğurmuyor; her ölümde başa sarıyor.` / `Beni geri saran düzen, onları geri sarmamış.`
- Neden sorun: "Doğurmak" ve "başa sarmak" metaforları üst üste binmiş. Açılış odasındaki ölüm/dirilme mekaniği bu yüzden net anlaşılmıyor. İkinci cümlede "onlar" kim, belirsiz (diğer denekler?).
- Öneri: `Her ölümde bu yataklardan birinde uyanıyorum.` ; `Ötekiler uyanmamış.`
- Güven: orta

### AN1-122 · P2 · 10 · `scenes/rooms/awakening_crypt.tscn:53`
- Alıntı: kanıt başlığı `Bekçinin Defteri`
- Neden sorun: Oyunun ilk odasında "Bekçi" adı tanıtılmadan kullanılıyor. Oyuncu bunun kim olduğunu bilmiyor; ileride Bekçi = Shilda açıklaması da öne alınmış oluyor (bkz. AN1-098).
- Öneri: `Nöbet Defteri`
- Güven: orta

### AN1-123 · P2 · 1/2 · `scenes/rooms/awakening_balcony.tscn:168`, `:47`
- Alıntı: `Anne… Bu kelime içimde bir yere çarptı, sonra sustu.` / `Gözümde bir şimşek çaktı`
- Neden sorun: "İçimde bir yere çarptı" ve "gözümde şimşek çaktı" hazır duygusal kalıplar; üç nokta da şişkin. Shilda'nın tek kelimelik bir hatırlayışı sade kaldığında daha etkili.
- Öneri: `Anne. …Bu kelimeyi tanıyorum.` ; `Bir an bir yüz gördüm.`
- Güven: orta

### AN1-124 · P2 · 8 · `scenes/rooms/awakening_bellroom.tscn:208`
- Alıntı: `Nöbet, sıraya değil dinleyene bağlıymış.`
- Neden sorun: İçi boş, simetrik bir aforizma; bulmacanın çözümünü açıklamıyor, tersine karartıyor.
- Öneri: Bulmaca çözüldüyse: `Çanlar sustu. Kapı açık.`
- Güven: orta

### AN1-125 · P2 · 9 · `scenes/rooms/core_ascent.tscn:57`, `:120`
- Alıntı: `gölgenin tuttuğu mührü` / `gölge son mührü tuttu`
- Neden sorun: "Gölgenin mührü tutması" bulmacada ne yapıldığını anlatmıyor: plaka mı tutuyor, kilit mi? Oyuncu gölgeyi (Shilda'yı) mi, Gölge Atılması'nı mı düşünmeli? Belirsiz.
- Öneri: `Shilda'nın gölgesi son mührü açık tutuyor. Şimdi geçmeliyim.` (ya da işlev neyse onu söyleyin)
- Güven: düşük

### AN1-126 · P2 · 1/2 · `scenes/rooms/core_bloom_garden.tscn:84`
- Alıntı: `Sana güveniyorum. Sen de yanımda kal.` / `Hatırlamıyorum ama özür dilerim.` / `…Bu yeter. Yanındayım.`
- Neden sorun: Güven anı hazır kalıplarla kurulmuş ("yanımda kal", "yanındayım"). Üç nokta ve "Bu yeter." de klişe. AN1-085'teki bahçe güveni sorunuyla birlikte duygusal doruk jenerik kalıyor.
- Öneri: `Noroi|Neyi unuttuğumu bilmiyorum. Ama özür dilerim.` / `Shilda|Bunu daha önce kimse söylemedi.`
- Güven: orta

### AN1-127 · P2 · 7 · `scenes/rooms/awakening_vigil.tscn:31`, `:47`
- Alıntı: `Sağda bir kapı var, dedi.` / `Yine okumayacağım.`
- Neden sorun: Noroi Shilda'nın sözünü dolaylı aktarıyor; oysa Shilda konuşmacı olarak var. Bu, sesin neden doğrudan duyulmadığı sorusunu doğuruyor. "Yine okumayacağım" bağlamsız; neyi, neden?
- Öneri: `Shilda|Sağda bir kapı var.` ; `Bunu okumak istemiyorum. Henüz değil.`
- Güven: düşük

### AN1-128 · P2 · 7 · `scenes/rooms/mirrors_reverse.tscn:322`
- Alıntı: `Yansıma bıraktı beni. Ayaklarım yine bana ait.`
- Neden sorun: Devrik "bıraktı beni" ve "ayaklarım bana ait" çeviri kokuyor.
- Öneri: `Yön yerine oturdu.` (inverse_hall:57 ile aynı, tutarlı)
- Güven: orta

### AN1-129 · P2 · 9 · `scenes/rooms/core_memory_vault.tscn:34`
- Alıntı: `Ses|Duyan var mı? Ben de buraya girdim, benden öncekiler gibi.`
- Neden sorun: "Ses" kimin sesi? Bir denek mi, X mi, Shilda mı? Aynı kümede "Shilda'yı dinle" de diyor. Konuşanı tanımlanmamış satırlar kasa doruğunu bulanıklaştırıyor.
- Öneri: Konuşmacıyı `Denek` ya da `Eski bir ses` yap; `Denek|Duyan var mı? Ben de senden önce buraya girdim.`
- Güven: orta

## Bölüm D · README.md (vitrin metni)

### AN1-130 · P1 · 8/3 · `README.md:41`
- Alıntı: `ölümün bir ceza değil, **dünyayı değiştiren bir bulmaca aracına** dönüştüğü karanlık gotik bir 2D aksiyon-gizem oyunudur.`
- Neden sorun: "X bir ceza değil, Y'dir" kalıbı vitrin metinlerindeki en bariz AI imzalarından biri. "Karanlık gotik 2D aksiyon-gizem" de üst üste dizilmiş etiketler (kat. 3). Okur ilk paragrafta jenerik bir tanıtım metni görüyor.
- Öneri: `THE ROOM REMEMBERS, ölüp geride bıraktığın bedenlerle bulmaca çözdüğün 2D bir aksiyon-gizem oyunu.`
- Güven: yüksek

### AN1-131 · P2 · 10/7 · `README.md:37`, `:39`, `:92`
- Alıntı: `Uyanıyorsun. Adın Yok. Duvarlar Seni Tanıyor.` / `Her ölümde hafızan silinir` / `Her uyanışta hafızası sıfırlanan`
- Neden sorun: "Adın yok" deniyor ama aynı sayfada (:90) ve oyunun ilk dakikasından itibaren karakter Noroi adını taşıyor. "Her ölümde hafızan silinir" oyunla da uyuşmuyor: günlük, notlar ve Shilda'nın ölüm sayacı (decay_shilda_wall.tscn:75) ölümden sonra korunuyor; Noroi ölümleri hatırlıyor. Başlıkta her kelimenin büyük harfle başlaması İngilizce başlık geleneği; Türkçede yalnız ilk kelime büyük yazılır (kat. 7).
- Öneri: `Uyanıyorsun. Saat durmuş. Duvarlar seni tanıyor.` ; `Her ölümde başa dönersin; ama bedenin, notların ve oda seninle kalır.`
- Güven: orta

### AN1-132 · P2 · 2/3 · `README.md:39`, `:43`
- Alıntı: `"Soğuk taş zemin, durmuş bir saat, karanlıkta parlayan kızıl çiçekler… Her ölümde hafızan silinir; ama **oda hiçbir şeyi unutmaz**."` / `Kendini zamandan kopmuş, dışarıya açılan hiçbir kapısı olmayan devasa bir yeraltı tesisinde bulursun.`
- Neden sorun: Üçlü liste artı üç nokta artı "; ama" kalıbı (kat. 2/3). İkinci cümlede "zamandan kopmuş", "kapısı olmayan" ve "devasa" diye üç niteleme üst üste binmiş. Ayrıca "47 bağlantılı oda" gibi sabit sayılar sürümle bayatlıyor.
- Öneri: `"Taş zemin. Durmuş bir saat. Kızıl çiçekler." Her ölümde başa dönersin; oda unutmaz.` ; `Dışarı açılan kapısı olmayan bir yeraltı tesisinde uyanırsın.`
- Güven: orta

### AN1-133 · P2 · 10 · `README.md:55`
- Alıntı: `Yankı Mekaniği: Birkaç saniyelik hareketini kaydet; kendi gölgenle eşzamanlı hareket ederek…`
- Neden sorun: Oyunda bu mekaniğin adı "yankı". "Gölge" ise hem Gölge Atılması yeteneğini hem Shilda'yı anlatan bir kelime. README yankıya "gölge" deyince üç kavram birbirine karışıyor. Ayrıca kayıt eşzamanlı oynamıyor, oyuncudan sonra tekrar ediyor (intro_text: "Yankın plakadayken kapıdan geç").
- Öneri: `Yankı: Birkaç saniyelik hareketini kaydet; yankın onu tekrarlarken sen başka bir plakaya koş.`
- Güven: orta

### AN1-134 · P2 · 1/8 · `README.md:56`, `:101`
- Alıntı: `Her hamle bir bedel taşır. Lanet yükselirken kontrolü kaybetmeden mühür noktalarında nefes al.` / `Dost mu, yoksa bir gardiyan mı?`
- Neden sorun: "Her hamle bir bedel taşır" somut bir mekanik anlatmıyor; laneti neyin yükselttiği ve "mühür noktası"nın ne olduğu (kayıt noktası mı?) belirsiz. Retorik soru da vitrin klişesi.
- Öneri: `Lanet: Ölüm ve kırmızı sis laneti yükseltir; mühür noktalarında dinlenince düşer.` (mekanik neyse ona göre) ; `Yardım mı ediyor, seni mi bekliyor?`
- Güven: düşük

## Karakter sesi analizi

Ölçüm (yalnız `data/dialogue/*.json`; satır = bir `t` alanı): Noroi 161 satır, ortalama 6,1 kelime, satırların %45'i tam iki cümle, %21'i soru. Shilda (`@shilda`) 122 satır, ortalama 6,6 kelime, **%84'ü tam iki cümle**, %1'i soru. X 4 satır, %75'i iki cümle. Sahne dosyalarında ek olarak Noroi ~189, Shilda 33, Kayıt 17, Yansıma 7, Arşivci 6, Ses 5 satır var.

### Noroi
- Tipik satırlar: `Görmek de bir şey.` (decay_vines.json:9) · `Acıyı benim yerime kimse seçemez.` (mirrors_gallery.json:13) · `Gizlice mum getiren, biraz da umut getirmiş olmalı.` (library_reading_cell.json:18)
- Ses: Kısa, gözlemci, sorgulayan. Merak aşamasında soru sorması (%21) karaktere uyuyor. Ama gözlem satırlarının sonuna sıklıkla bir bilgelik cümlesi ekleniyor (AN1-102). Bu, hafızasız bir adamın sesinden çok anlatıcının sesi.
- Ayırt edilebilirlik: Orta. Soru soran ve somut nesne tarif eden satırlarda ayrışıyor. Aforizma kuran satırlarda Shilda'dan ayırt edilemiyor; yukarıdaki üç satır isim gizlense Shilda'ya da atfedilebilir.

### Shilda
- Tipik satırlar: `Korkunun yarısı akıldır, ondan vazgeçme.` (library_upper_stacks.json:10) · `Tutmakla boğmak arasındaki fark ince.` (decay_vines.json:6) · `Bunu söyleyen ilk kişi sensin.` (library_forbidden_wing.json:10)
- Ses: Bilge-hüzünlü rehber. Satırlarının %84'ü aynı kalıpta: iki kısa cümle, ikincisi ders ya da duygu. Neredeyse hiç soru sormuyor (%1). 68 yıllık, hafızası parçalı, 1920'lerden bir araştırma yardımcısı olmasına rağmen dönem dili, meslek dili (deney, kayıt, protokol) ya da kırık hafızaya özgü bir duraksama yok.
- Ayırt edilebilirlik: Düşük. Ritmi Noroi'nin aforizma satırlarıyla aynı. Aşamalar (Mesafeli → Merak → Güven → Acı → Ortak amaç) cümle yapısına yansımıyor; Mesafeli aşamadaki satırla Güven aşamasındaki satır aynı uzunlukta ve aynı tonda. Öneri: Mesafeli dönemde tek kelimelik/emir cümleleri ("Sağ. Şimdi."), Merak döneminde sorular, Güven döneminde daha uzun ve dönem kelimeleri içeren cümleler.

### X (Kurucu)
- Tipik satırlar: `Bırakmadım. İzledim. Kayıt böyle daha temiz.` (final_sequence.gd:99) · `Sessizlik veriydi. Siz, sonuç.` (final_sequence.gd:106) · `Merhaba, Shilda.` (final_sequence.gd:91)
- Ses: Klinik, duygusuz, insanları veri olarak gören bilim insanı. Oyundaki en net ayrışan ses.
- Ayırt edilebilirlik: Yüksek. Tek risk, "Bırakmadım, izledim" kalıbının S.'nin notlarında da geçmesi (core_last_record.tscn:180 "bırakmadım, izledim"). Kasıtlıysa (X ↔ S. yazıları) güçlü bir ipucu; değilse ses sızıntısı.

### Anlatıcı / Kayıt / Ses
- Tipik satırlar: `Gözlerin açılıyor. Saat durmuş. Biri nefesini tutmuş.` (main.gd:176) · `Kayıt|Genç bir erkek. Uyanmadı, yatağa yatırıldı, eşyaları sayıldı.` (core_memory_vault.tscn:79) · `Ses|Duyan var mı? Ben de buraya girdim, benden öncekiler gibi.` (core_memory_vault.tscn:34)
- Ses: "Kayıt" iyi; edilgen, tutanak dili ("yatırıldı, sayıldı"). Açılış anlatıcısı ikinci tekil şahısta, sonra hiç dönmüyor. "Ses" kimliği belirsiz (AN1-129).
- Ayırt edilebilirlik: Kayıt yüksek, Ses düşük.

### Arşivci / Yansıma
- Tipik satırlar: `Arşivci|Kitapların bir sırası var. Sırayı raf bilir, ben değil.` · `Arşivci|Ciltlediğim kitaplar senin elinden geçti, gezgin.` · `Yansıma|İçeride kalanların bağırışını sen hatırlamıyorsun. Şanslısın.`
- Ses: Arşivci huysuz kütüphaneci olarak tasarlanmış ama satırları yine iki cümle ve aforizma ("Kılıç bedenleri keser; mühürleri ancak ruh keser."). Yansıma acı, alaycı; "Şanslısın." gibi kısa iğnelemeler iyi çalışıyor.
- Ayırt edilebilirlik: Yansıma orta-yüksek, Arşivci düşük (tanıtılmamış; AN1-046, AN1-110).

### Genel not
Oyunun ana sorunu tek bir "yazar sesi": hemen her karakter, her not ve her dekor incelemesi "kısa gözlem + ikinci cümlede ders" kalıbında. Bu kalıp ayrı ayrı bakıldığında iyi duruyor ama toplamda AI kokusunun ana kaynağı. "Sanki", "adeta", "kadim" gibi açık klişeler neredeyse yok (adeta/kadim/derinlik: 0). Koku kelime seçiminden değil, cümle şablonundan geliyor.
