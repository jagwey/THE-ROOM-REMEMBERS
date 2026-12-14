# Müzik inceleme raporu (Astra) — THE ROOM REMEMBERS

**v1.21.1 · 14 Aralık 2026 · Bağımsız ikinci dinleme**

Önce işitsel erişimi rastgele seçilen iki tonun çıkış sırasıyla doğruladım. Ardından [müzik klasöründeki](../../assets/audio/music/) dokuz OGG dosyasını baştan sona dinledim. Her biri için son 5 saniyeyi ilk 5 saniyeye doğrudan ekleyip birleşimi ayrıca dinledim. Aşağıdaki zamanlar dağıtımdaki OGG dosyalarına aittir.

Dinleme kopyaları 16 kHz mono, ölçümler 44,1 kHz stereo kaynak üzerindedir. Bindirmeleri bellekte hazırladım. Stereo yerleşimi, 8 kHz üstünü, gerçek telefon hoparlörünü veya Godot içinde efekt ve diyaloglarla son miksi değerlendirmedim.

## 1. Yönetici özeti

| Karar | Adet | Parçalar |
|---|---:|---|
| **Koru** | 8 | `title`, `awakening`, `decay`, `experiment`, `mirrors`, `core`, `combat_layer`, `finale` |
| **Yeniden miksle** | 1 | `library` · ilk çello girişini ve onu izleyen cümleyi hafifçe geri al |
| **Yeniden üret / başka bölgeye taşı** | 0 | Mevcut dokuz kayıt görevini karşılıyor. |

### Temel bulgular

- **En belirgin seviye sorunu kütüphanede.** 14. saniyeye kadar duyulan yumuşak piyano okuma için yer bırakıyor. Çellonun girişi dikkati metinden alabilecek kadar belirgin. §5’teki yerel düzeltme, piyanonun sesini koruyor.
- **Çatışma katmanını koru.** Deney bölgesinde nabız doğal biçimde yerleşiyor. Kütüphanede iki yaylı çizgisi kısa süreliğine yarışıyor. Katmanın tamamını kısmak bu sorunu iki bölgede birden iyileştirmedi.
- **Dokuz birleşimde de belirgin tık veya boşluk duymadım.** En kolay fark ettiğim dönüşler Çekirdek’te ritmin sadeleşmesi ve finalde yaylının yeniden yukarı çıkması. Kaynaklarda kırpılma belirtisi yok.
- [Kaynak kaydı](AUDIO_PROVENANCE.md) ile [Neon’un raporunun](MUSIC_REVIEW_NEON.md) §6’sı aynı dört yeni kaydı gösteriyor. Bunlar `awakening`, `library`, `finale` ve `combat_layer`. Başlık ve Çürüme önceki setten kalmış. Karşılaştırmada beş eski kayıt için Neon §2’yi, dört yeni kayıt için §6’yı esas aldım. Emekli kayıtları ve elenen adayları puanlamadım.

## 2. Parça bazlı ayrıntılı dinleme raporu

### 2.1 `title.ogg` — Başlık ekranı

- **Ton ve hareket** — Tok bir bas akorunu tek tek yüksek piyano notaları yanıtlıyor. Özellikle 21–26 sn arasındaki uzun sönüm, menüde beklerken bile birinin yanıtını bekliyormuş hissi veriyor.
- **Döngü ve seviye** — Dönüşte alt notalar kısa süre üst üste geliyor. Pedal izi gibi duyuluyor, tık yok. İlk akorların ağırlığı başlığa uygun. S.’nin Odası’ndaki 4 dB daha düşük dönüşü korurdum.
- **Neon ile aynı fikirdeyim · 8/10 · KORU.** Piyano teması tek başına tanınabiliyor. Odaya dönüşünde ek bir düzenleme gerekmiyor.

### 2.2 `awakening.ogg` — Uyanış

- **Ton ve hareket** — Başlangıçta pes, sürtünmeli bir yay sesi neredeyse konuşur gibi kıvrılıyor. Piyano araya seyrek giriyor. 22–24 sn civarında akorun arkasından alt sesin tekrar büyümesi taş odanın derinliğini hissettiriyor.
- **Döngü ve seviye** — Son yay hareketi ilkine akıyor. Kısa bir nefes var, kesinti duymadım. 10–18 sn arasında çello dikkati çekiyor. Mevcut −16 dB yeterli.
- **Neon §6 ile büyük ölçüde aynı fikirdeyim · 8/10 · KORU.** Çello bana daha baskın geliyor. Açılışa insani bir ses veriyor ama finaldeki kadar açık bir ağıda dönüşmüyor.

### 2.3 `decay.ogg` — Çürüme Bahçesi

- **Ton ve hareket** — Koyu, sürekli bir yaylı dokusu. 10–16 sn arasındaki ince, uzun yükseliş ardından yerini daha pes bir dalgaya bırakıyor. Solmuş bahçe duygusu yerinde. 27,44 sn’lik kısa çevrimi en çok bu yükseliş ele veriyor.
- **Döngü ve seviye** — Alttaki ses sınır boyunca sürüyor. Tık veya ani atak yok. Mono toplamda gövde hafifliyor (§4.1). Yükseliş hâlâ anlaşılır olduğu için genel kazancı artırmazdım.
- **Neon ile aynı fikirdeyim · 8/10 · KORU.** `core_bloom_garden` içinde Çekirdek’in düzenli vuruşlarına ara vermesi de değerli.

### 2.4 `library.ogg` — Hafıza Kütüphanesi

- **Ton ve hareket** — İlk birkaç piyano cümlesi arasında sayfa çevirmeye yetecek boşluk var. 12–14 sn’de ince bir hışırtı, ardından çok yakın duyulan, yukarı kıvrılan bir çello geliyor. 25–28 sn’de tekrar güçleniyor. 30 sn civarında nefes alıyor.
- **Döngü ve seviye** — Son çello notasının piyanoya çözülmesi temiz. 11,3–14,3 sn ile 15,6–18,6 sn arasındaki stereo RMS farkı **9,3 dB**. Burada dikkat çeken şey çellonun ani yakınlığı. Parçanın tümünü kısmak ilk cümleleri de zayıflatır.
- **Neon §6’ya kısmen katılıyorum · 7,5/10 · YENİDEN MİKSLE.** Arşivin mahremiyetini piyano çok iyi taşıyor. Çellonun okuma boyunca arkada kaldığı görüşüne katılmıyorum. §5’te dinlediğim düzeltmeyi öneriyorum.

### 2.5 `experiment.ogg` — Deney Bölgesi

- **Ton ve hareket** — Sürekli bir dip uğultusunun içinden 2–5 ve 19–24 sn civarında metalik, eğilip bükülen sesler çıkıyor. Düzenli bir vuruşun olmaması kapalı tesisin gerilimini koruyor.
- **Döngü ve seviye** — Alt ses kesilmeden dönüyor. Basın duyulmadığı küçük hoparlörlerde yalnız metalik çıkıntılar kalabilir. Cihazda doğrulamadan bası artırmazdım.
- **Neon ile aynı fikirdeyim · 8,5/10 · KORU.** Çatışma başladığında bu boşluğa nabız rahatça yerleşiyor. −16,5 dB ve mevcut kısma uygun.

### 2.6 `mirrors.ogg` — Ayna Galerisi

- **Ton ve hareket** — Birbirine çok yakın iki ince ses kayarken altta daha koyu bir uğultu beliriyor. 7–10 sn’de yükselen camımsı titreşim, görüntünün ikinci bir kopyası hareket ediyormuş hissi veriyor.
- **Döngü ve seviye** — Dönüşte ince sesin rengi açılıyor, keskin bir kenar duymadım. Uzun süre aynı odada kalındığında sürekli ince ses yorabilir. −17 dB’yi korurdum.
- **Neon ile aynı fikirdeyim · 9/10 · KORU.** Bölgeyi tek başına tanıtan en güçlü tını. Kaydı dinleyerek hangi fiziksel çalgının kullanıldığını kesinleştiremiyorum.

### 2.7 `core.ogg` — Çekirdek

- **Ton ve hareket** — Ağır, düzenli ana darbelerin arasına yaklaşık 11 sn’den sonra kısa, boğuk yanıtlar giriyor. Tekrarlanan hareket donmuş zaman fikrine uyuyor.
- **Döngü ve seviye** — Ana vuruş yerini koruyor. Aradaki kısa yanıtların kaybolması yeni turu belli ediyor. Çift vuruş veya boşluk duymadım. 1,6 LU ile setin en dar dinamik aralığı burada.
- **Neon’un kararına katılıyorum · 7,5/10 · KORU.** Tekrarı Neon’dan daha belirgin buldum. Metinli odalarda seviyeyi −16 dB’nin üzerine çıkarmam.

### 2.8 `combat_layer.ogg` — Dinamik çatışma

- **Ton ve hareket** — Boğuk nabız, kuru tahta benzeri tek vuruşlar ve eğilip dönen pes yay sesi var. 4–6 sn’de ince bir ses yukarı süzülüyor. Yaklaşık 29–34 sn’de doku yeniden genişliyor.
- **Döngü ve seviye** — Birleşimde kısa bir hafifleme var. Nabız aksamıyor, çift darbe duymadım. −2,24 dBTP ile kaynaklar arasında tavana en yakın dosya. Kazanç artışı gerekmiyor.
- **Neon §6’ya kısmen katılıyorum · 8/10 · KORU.** Paralel kullanım doğru. “Melodisiz” tanımı fazla kesin. Pes yaylının tekrarlayan, mırıldanılabilir bir şekli var. Kütüphanedeki rekabeti yalnız bas notalarıyla açıklamak eksik kalıyor.

### 2.9 `finale.ogg` — Bölüm I Sonu

- **Ton ve hareket** — Piyano ile çello birbirlerinin cümlesini tamamlıyor. 13–17 sn’deki yükseliş sıcak, 24–26 sn’deki duraklama kırılgan. Son 10 saniyede çellonun aşağı inmesi kapanışı ağırlaştırıyor.
- **Döngü ve seviye** — Son pes sesin üstüne başlangıçtaki yüksek çizgi geri geliyor. Dikiş temiz ama kart uzun süre açık kalırsa müzikal dönüş fark ediliyor. −13,5 dB başlıkla dengeli.
- **Neon §6 ile aynı fikirdeyim · 8,5/10 · KORU.** Yer yer romantik bir sıcaklık var. Son cümle kesin bir rahatlama sunmadığı için Bölüm I’in bedeli hissediliyor.

## 3. Mimari karar — Paralel çatışma katmanını koru

[MusicMap](../../scripts/audio/music_map.gd) ve [AudioManager](../../scripts/autoload/audio_manager.gd) üzerinden kontrol ettim. Bölge müziği `MusicBed` üzerinde kısılıyor. `combat_layer` ayrı oynatıcıdan `Music` üzerine geliyor. İkisi aynı anda çalarken bölgenin cümlesi ilerlemeyi sürdürüyor.

Neon §6.3’teki aday testinde çatışma sesi tabanın 5 dB gerisindeydi. Güncel ayarlarda kısma tamamlandığında katmanın kazancı kütüphane tabanından **8,5 dB**, deney tabanından **5 dB** yüksek. Bunlar oynatıcı kazanç farklarıdır. O an hangi çalgının baskın duyulduğu cümleye göre değişiyor. §6’daki karşılaştırmada güncel değerleri kullandım.

## 4. Eşleme, ses seviyeleri ve geçişler

### 4.1 Seviye kalibrasyonu

Kaynakların tümü −18,33 ile −18,01 LUFS arasında. Genel normalizasyonu tekrarlamaya gerek görmüyorum. Basit mono toplamın `(L+R)/2` RMS seviyesi, iki kanalın ortalama enerjisine göre `decay` için 3,5 dB, `mirrors` için 2,9 dB daha düşük. Bu fark geniş stereo kayıtlarda görülebilir. Telefonda aynı miktarda ses kaybı olacağı sonucunu çıkarmıyorum.

### 4.2 Önerilen eşleme

Mevcut yönlendirmeler ve kazançlar korunsun. Kütüphane düzeltmesi kaydın içinde yapılabilir.

| Rota | Dosya kimliği | Kazanç (dB) | Geçiş (sn) |
|---|---|---:|---:|
| Başlık | `title` | −13,5 | 1,8 |
| `awakening_s_room` | `title_echo` → `title` | −17,5 | 2,5 |
| Uyanış | `awakening` | −16 | 2,5 |
| Çürüme | `decay` | −15,5 | 2,4 |
| `core_bloom_garden` | `decay_bloom` → `decay` | −16,5 | 3,0 |
| Kütüphane | `library` | −16,5 | 2,4 |
| Deney | `experiment` | −16,5 | 2,2 |
| Aynalar | `mirrors` | −17 | 2,4 |
| Çekirdek | `core` | −16 | 2,2 |
| Çatışma | `combat_layer` | −15,5 | 0,8 giriş / 3 bekleme / 2,5 çıkış |
| Bölüm sonu | `finale` | −13,5 | 3,0 |

## 5. Yeniden üretim ve miks önerisi

**P2 · `library.ogg` için yerel seviye düzeltmesi.** Yeni beste gerekmiyor. Dinlediğim denemede tüm stereo kayda aşağıdaki kazanç eğrisini uyguladım. Zamanlar OGG başlangıcına göre. Bu işlem oyun dosyalarına yazılmadı.

| Zaman (sn) | Ek kazanç |
|---|---|
| 0–13,6 | 0 dB |
| 13,6–14,9 | Doğrusal olarak −2,5 dB’ye in |
| 14,9–26,5 | −2,5 dB’de kal |
| 26,5–29,0 | Doğrusal olarak 0 dB’ye dön |
| 29,0–47,1 | 0 dB |

İlk piyano ve son dönüş aynı kaldı. Çello hâlâ duyuluyor, ilk çıkışı daha az baskın. Uygulanırsa kayıpsız kaynaktan tek kez kodlayıp ilk piyano cümlesini aynı seviyede karşılaştırın. Dinleme ölçütü, 14. saniyedeki girişi duyarken okuma ritmini kaybetmemek ve çatışma bittiğinde piyanoya dönüşte ani bir sıçrama hissetmemek.

## 6. v1.21.1 kayıtlarının karşılaştırması ve doğrulama

### 6.1 Seçim özeti

Neon’un dört A seçimini de mevcut görevlerinde tutardım. §2’deki puanlar nihai döngülerin bölge uyumunu anlatıyor. Ham A/B adayları bu incelemenin dışında.

### 6.2 Dört yeni kaydın birlikte değerlendirilmesi

Uyanış’ta pes ve kesik, finalde uzun ve şarkı söyler gibi duyulan çello iki sahneyi birbirine bağlıyor. Kütüphanedeki ilk yükseliş bu duygusal doruğu erkenden çağrıştırıyor. §5’teki düzeltmenin ikinci faydası, en açık ağıdı finale saklaması. Çatışmada ise kuru vuruşlar aynı yaylı rengini koruyarak sahnenin işlevini değiştiriyor.

### 6.3 Çatışma bindirmeleri

20 saniyelik denemelerde katmanı 3. saniyede −60 dB’den başlattım. Giriş 0,8 sn, son temas 10. saniye, çıkış 13–15,5 sn. Bölge kısmasını aynı sürelerde uyguladım. Dinleme için toplamı ortak 12 dB yükselttim. Ortam ve efekt eklemedim.

| Tabanın başlangıcı | Güncel seviyelerde duyduğum | Karşılaştırma |
|---|---|---|
| `library` 0 sn | Piyano geriye gidiyor. Katman çekilirken ilk çello tam öne çıkıyor. | Katmanı −17,5 dB’ye almak dönüşü yumuşatmadı. §5’teki eğri daha iyi sonuç verdi. |
| `library` 13 sn | Çatışma, çellonun kuvvetli cümlesine denk geliyor. İki yaylı kısa süre ayrı yönlere çekiyor. | −17,5 dB’de de sürtünme kaldı. §5’teki eğriyle nabız daha rahat seçiliyor. Toplam −7,5 dB taban kısmasını koru. |
| `experiment` 12 sn | Uğultu ile ritim birbirine oturuyor. Metalik kabarma sırasında da vuruşlar seçiliyor. | −17,5 dB’de ilk işaret zayıflıyor. −15,5 dB katmanı ve −4 dB taban kısmasını koru. |

### 6.4 Teknik ölçümler ve döngü kontrolü

`ffmpeg loudnorm` giriş ölçümleri ve çözülen stereo PCM üzerinden iki kanaldaki en büyük son–ilk örnek farkı (Δ). Δ tek başına duyulur bir kusur ölçütü sayılmaz. Her birleşimi 10 saniyelik klibin ortasında ayrıca dinledim.

| Parça | Süre (sn) | LUFS-I | dBTP | LRA (LU) | Δ | Birleşimde duyulan |
|---|---:|---:|---:|---:|---:|---|
| `title` | 32,42 | −18,01 | −3,54 | 6,9 | 0,02303 | Bas akorunda kısa örtüşme |
| `awakening` | 44,80 | −18,01 | −4,85 | 4,9 | 0,00562 | Yayın doğal nefesi |
| `decay` | 27,44 | −18,06 | −4,26 | 4,7 | 0,00397 | Kesintisiz alt ses |
| `library` | 47,10 | −18,19 | −2,78 | 6,7 | 0,00845 | Yumuşak piyano dönüşü |
| `experiment` | 29,04 | −18,01 | −4,41 | 2,5 | 0,00911 | Uğultu sürüyor |
| `mirrors` | 31,86 | −18,01 | −5,24 | 2,4 | 0,01239 | İnce tını açılıyor |
| `core` | 30,04 | −18,02 | −5,80 | 1,6 | 0,00663 | Ara vuruşlar çekiliyor |
| `combat_layer` | 37,488 | −18,33 | −2,24 | 3,1 | 0,02010 | Nabız yerinde |
| `finale` | 49,14 | −18,21 | −2,97 | 5,7 | 0,00315 | Üst ses geri geliyor |
