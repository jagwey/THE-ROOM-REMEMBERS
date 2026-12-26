# Ara sahne denetimi — 24 Aralık 2026

Denetçi: Visual QA Critic (salt okunur). Kaynak: `1225b5e` üstündeki kaydedilmemiş çalışma kopyası, denetim başında alınan kopya.
Çözünürlükler: 2712×1220 (telefon) ve 1280×720. Oyun kodu, sahne ve görsel değiştirilmedi.

## Sonuç

**OVERALL REMAINING.** Akış sağlam: sahneler takılmıyor, kontrol geri geliyor, tekrar izleme kaydı bozmuyor, Türkçe metinler temiz. Engel olan şey görüntü tarafında: dokuz `REMAINING` bulgu var. En ağırı finalde Shilda'nın "Yeniden insanım" dedikten sonra hiç değişmemesi.

## Puanlar

| Sahne | Puan | Kısa gerekçe |
|---|---|---|
| Açılış (göz aralanması) | 6 | Metin yerde uyanmayı anlatıyor, Noroi ayakta |
| İlk ölüm | 7,5 | İyi okunuyor; Shilda ruh ve cesedin üstüne biniyor |
| cs01 | 8,5 | En güçlü resimler; akrep açısı hâlâ hafif yanlış |
| cs02 | 7,5 | s3'te çiçekler cetvelle dizilmiş gibi |
| cs03 | 7,5 | s2'de kulaklık kablosu solda düz, sağda spiral |
| cs04 | 7 | s3'te zincir süsü ve büyüyen pencere |
| cs05 | 5,5 | s2'de uçan sayfalar kitabı örtüyor; s1 yumuşak ve metinle uyuşmuyor |
| Parça çekilişi (fin02b) | 6,5 | s1 iyi; s3–s4 kristal boyu ve kıyafet sürekliliği bozuk |
| cs06 | 6 | s1 8,5; s2 4 (bulanık büyütme) |
| Final, oyun içi bölümler | 5 | Shilda dönüşmüyor, karakterler üst üste |
| Bölüm kartı ve jenerik | 6 | Karttan önce yaklaşık 3 sn boş siyah; jenerik hızlanmıyor |
| Aynalar | 8 | Yansımalar yerinde, belirgin kusur yok |

## Bulgular (önem sırasıyla)

Kare numaraları denetim yakalamasına aittir (yaklaşık 5 kare/sn). Koordinatlar aksi yazılmadıkça 1280×720 içindir.

### 1. Final: Shilda insana dönüşmüyor — `REMAINING` · yeniden çizim
- **An:** "Yeniden insanım, Noroi" repliği ve sonrası, kaçış dahil (kare 100 ve 380).
- **Görünen:** Asa, elbise ve boy aynı kalıyor; yalnız bir parıltı geçiyor. Hemen ardından gelen resimlerde ise asa yok.
- **Kök neden:** `keeper_sheet.png` içinde `human_idle` satırı (y=1024), `observe` satırının (y=0) birebir kopyası: farklı piksel sayısı 0. Kod doğru klibi çağırıyor (`scripts/keeper/keeper_controller.gd:418`).
- **Gerileme:** v1.21.0'da (`a133849`) bu satırda asasız, ayrı bir Shilda vardı. v1.21.2 (`fa46ba5`) üzerine Bekçi'yi kopyalamış.
- **Düzeltme:** `human_idle` satırını güncel Shilda tasarımıyla asasız çiz. Kod değişmez. Eski satır geri alınabilir ama saç rengi ve çizim dili bugünkü Shilda'ya uymuyor; yalnız geçici çözüm olur.
- **Kanıt:** `cine/03_final_shilda_insan_formu.jpg`, `cine/11_shilda_sprite_satirlari.png`, `cine/final_kacis_kart_1x.mp4`

### 2. cs05 s2: uçan sayfalar kitabın üstünden geçiyor — `REMAINING` · kod
- **An:** kare 28–37, "Her düşüşte unuttuğun ne varsa burada."
- **Görünen:** Küçük sayfalar açık kitabın çizimlerini ve yazılarını örtüyor. Oyuncunun bakması gereken yer tam orası.
- **Neden:** Sayfalar (0.60, 0.36) noktasından, yani kitabın içinden çıkıyor. Kod yalnız karenin soluna düşenleri gizliyor.
- **Düzeltme:** `scripts/ui/cinematic_shots.gd:161` satırını kaldır. Sahne tarifinde de bu çekim için uçan sayfa yok.
- **Kanıt:** `cine/02_cs05_s2_sayfalar.jpg`, `cine/cs05_1x.mp4`

### 3. Son resim ile bölüm kartı arasında boş siyah — `REMAINING` · kod
- **An:** birlikte kaçışta 3,0 sn (kare 411–426), ayrı dalda 2,8 sn (kare 408–422). Diğer kart geçişleri 0,6 sn.
- **Neden sorun:** Telefonda oyun donmuş gibi duruyor, üstelik finalin en önemli anında.
- **Neden:** `_title_card`, zaten siyah olan ekranı 2 sn boyunca yeniden karartıyor.
- **Düzeltme:** `scripts/story/final_sequence.gd:1045`: ekran zaten siyahsa `d` değerini 0,2–0,3 yap.
- **Kanıt:** `cine/05_bos_siyah.jpg`, `cine/final_kacis_kart_1x.mp4`

### 4. Açılış: metin yerde uyanıyor, Noroi ayakta — `REMAINING` · kod
- **An:** kare 9–30, "Gözlerin aralanıyor. Taş zemin soğuk…"
- **Görünen:** Noroi kılıcıyla dik duruyor. İkinci replik yataktan söz ediyor, odada seçilebilen bir yatak yok.
- **Düzeltme:** `scripts/main.gd:252-275`: replikler bitene kadar eldeki diz çökme ya da ölüm klibinin yerdeki karesini göster, sonra kaldır. Daha ucuzu: metni ayakta duruşa ve görünen eşyaya uydur.
- **Kanıt:** `cine/06_acilis.jpg`, `cine/acilis_1x.mp4`

### 5. cs06 s2: finalin son resmi bulanık — `REMAINING` · yeniden çizim (önceden biliniyor, hâlâ açık)
- **Ölçüm:** keskinlik 4,50; aynı sahnenin s1 resmi 13,3. İki dalın dosyası birebir aynı.
- **Görünen:** s1'in büyütülmüş parçası gibi duruyor. Metin ayın yükseldiğini söylüyor, ay zaten tepede.
- **Düzeltme:** 1920×1080 yeni çizim: dev hilal, sis denizi, kulelerin birinde tek ışık.
- **Kanıt:** `cine/04_cs06_s1_s2.jpg`

### 6. Parça çekilişi s3–s4: kristal ve kıyafet sürekliliği — `REMAINING` · yeniden çizim
- **Kristal:** s3'te yaklaşık 65 px, karenin yaklaşık %8'i ve Noroi'nin başının üçte ikisi. Tarif parmak boyu diyor.
- **s3:** Shilda arkada küçük bir silüet olması gerekirken büyük ve ayrıntılı.
- **s4:** Noroi'ye eldiven ve çapraz kayış eklenmiş, Shilda'nın kolluğu beyaz tülden gri dantele dönmüş. Shilda X'e değil izleyiciye bakıyor.
- **Mekân:** Resimler gotik salonda, oyun içi sahne kızıl halkalı açık harabede geçiyor.
- **Düzeltme:** s4'ü s3'ün kıyafetiyle yeniden çiz; s3'te kristali küçült, Shilda'yı geriye al.
- **Kanıt:** `cine/07_fin02b_s1_s4.jpg`

### 7. cs04 s3: zincir süsü ve pencere — `REMAINING` · rötuş (önceden biliniyor, hâlâ açık)
- **Görünen:** Dikenli gümüş zincir elbisenin dantel kenarında, kol kumaşında ve sırtta duruyor (yaklaşık x 330–560, y 420–580). Çıplak omuz temiz. Pencere s2'dekinden büyük.
- **Neden sorun:** Tarif Shilda'nın çıplak kolunda ve omzunda zincir yasaklıyor. Bu hâli sınırda, ama aynı izlenimi veriyor.
- **Düzeltme:** Zinciri dantel kumaşa çevir; pencereyi s2 ölçüsüne getir.
- **Kanıt:** `cine/01_cs04_s3_zincir.jpg`

### 8. cs05 s1: metin resimde olmayan şeyi söylüyor — `REMAINING` · kod
- **Görünen:** "Kızıl cildin üstünde kendi adın yazıyor." derken kitap açık; kapak ve ad görünmüyor.
- **Düzeltme:** `scripts/ui/cinematic_shots.gd:145` ilk repliği açık kitaba uydur. Örnek: "Kızıl ciltli kitap kendi adınla açılıyor."
- **Ek, `PASS (minor)`:** Resim videodan alındığı için yumuşak (keskinlik 4,93). Sol iris hafif soğuk gri; kırmızı iris doğru tarafta.
- **Kanıt:** `cine/08_cs05_s1.jpg`

### 9. cs05 s2: altı çizim aynı oda — `REMAINING` · yeniden çizim (önceden biliniyor, hâlâ açık)
- Kitaptaki altı küçük çizim aynı odanın tekrarı. "Unuttuğun ne varsa" için altı farklı oda gerekiyor.
- **Kanıt:** `cine/02_cs05_s2_sayfalar.jpg`

### Küçük kusurlar — `PASS (minor)`

| Sahne | Kusur | Düzeltme türü |
|---|---|---|
| Final | Noroi, sunak ve Shilda üst üste (kare 100, 380) | Kod: aralarını aç |
| Final, ayrı dal | Shilda gittikten sonra Noroi yaklaşık 5,4 sn hareketsiz (kare 347–374) | Kod: süre ya da poz |
| Jenerik | İlk izlemede dokunarak hızlandırılamıyor; yaklaşık 28 sn | Kod |
| Jenerik | Satırlar kenarda kesiliyor; sonda 0,2 sn düz mor kare (kare 612–617) | Kod |
| İlk ölüm | Shilda, ruh ve cesedin üstüne biniyor (kare 57–84) | Kod: konum |
| cs01 s1 | Akrep 112,6°, olması gereken 97° (biliniyor, açık) | Rötuş |
| cs01 s4 | Telefonda saç tepesi üst kenara değiyor | Kod: kadraj |
| cs02 s2 | El ten rengi ve çizim dili farklı; solda siyah kenar | Rötuş |
| cs02 s3 | Çiçekler cetvel gibi sıralı (biliniyor, açık) | Yeniden çizim |
| cs03 s1 | Belgede anlamsız karalama, iç içe eller | Rötuş |
| cs03 s2 | Kablo solda düz, sağda spiral (biliniyor, açık) | Rötuş |
| fin02b s2 | Yüz üstten kırpık, tek el görünüyor (biliniyor, açık) | Yeniden çizim |
| Ayna, Oda 25 | "Kayıt" etiketi yansımanın ayaklarını kesiyor | Kod |
| Ayna, Oda 23 | Uzun hedef metni iki satıra taşıyor | Metin |

cs02 ve cs03 kanıtı: `cine/09_cs02s3_cs03s2.jpg`. İlk ölüm: `cine/10_ilk_olum.jpg` ve `cine/ilk_olum_1x.mp4`.

### Önceki rapordan düzelmiş olanlar
cs03 s1 karanlığı, cs03 s3 aynası, cs04 s1 saati, cs06 s1. cs02 s2, cs03 s2 ve fin02b s1 parlaklığı. fin02b s3 ve s4 yeniden çizilmiş, ama 6. bulgu yeni hâllerine ait.

## Kanıt

| Kontrol | Sonuç |
|---|---|
| `cinematic_shots_audit.gd` | 230 geçti, 0 hata |
| `cinematic_breath_audit.gd` (konuşma sonrası bekleme) | 101 geçti, 0 hata |
| `v123_mirror_audit.gd` | 148 geçti, 0 hata |
| `eye_intro_audit.gd`, `final_sequence_audit.gd`, `v124_regression_audit.gd` | hata 0 |
| Final, birlikte kaçış, 1280×720, baştan sona | 17 geçti, 0 hata, 124,8 sn |
| Final, ayrı dal, 2712×1220, baştan sona | 17 geçti, 0 hata, 122,3 sn |
| Bütün resimli çekimler | iki çözünürlükte 50 ekran görüntüsü |
| Aynalar | 1280×720, 19 ekran görüntüsü |

- **Akış:** Siyah bant yok, metin yüz kapatmıyor, dokunma ve atlama çalışıyor. Final sonunda kontrol kilidi takılı kalmıyor.
- **Müzik:** Finalde parça sırası çekirdek → final → başlık olarak doğru değişiyor (kod ve kayıt üzerinden).
- **Kayıt:** Tekrar izleme hiçbir hikâye bayrağını değiştirmiyor.
- **Doku eşitliği:** 33 kaynak resmin hiçbiri içe aktarılan dokuyla birebir aynı değil. Fark kayıplı sıkıştırma düzeyinde (kanal başına en çok 20/255, ortalama en çok 1,77/255). Boyutlar aynı; yanlış ya da eski doku yok.
- **Hareket:** Açılış, ilk ölüm, cs05 ve final kaçışı için `cine/` içinde 1× ve 2× videolar var.

## Sınırlar

- Gerçek telefonda denenmedi; 2712×1220 bilgisayarda çizdirildi.
- Ses kulakla dinlenmedi. Geçişlerin yumuşaklığı ve ses seviyesi doğrulanmadı.
- Videolar yaklaşık 5 kare/sn yakalamadan üretildi. Kare atlaması ve ince titreme bu videolardan değerlendirilemez.
- Finalin her dalı yalnız bir çözünürlükte baştan sona oynatıldı.
- cs01–cs04 gerçek hızda izlenmedi; ekran görüntüsü ve testlerle değerlendirildi.
- Aynalar yalnız 1280×720'de görüntülendi.
- Sahne ortasında uygulamayı kapatma denenmedi. Koda göre sahne ancak bitince ya da atlanınca "görüldü" sayılıyor.
- Çalışma kopyası sonradan değiştiyse bu rapor o değişiklikleri kapsamaz.

## Karar kaynakları ve elenen seçenekler

- **Ölçütler:** `docs/specs/CINEMATIC_SHOTS.md`, `docs/specs/ENEMY_LORE_ART_BIBLE.md`, `docs/qa/v124/reports/w3_art_critic.md`.
- **Shilda için eski satırı aynen geri almak:** elendi; saç, elbise ve çizim dili güncel tasarımdan farklı.
- **Shilda için asayı kodla gizlemek:** elendi; asa ve onu tutan el aynı karede çizili.
- **cs05 s2'de sayfaları kitabın çevresine yönlendirmek:** mümkün ama gereksiz; tek satırı kaldırmak yetiyor.
- **cs06 s2'yi keskinleştirmek:** elendi; kaynakta ayrıntı yok.
- **Shilda'nın koluna iz eklemek:** önerilmedi; kullanıcı kararıyla iptal.

## Değişen dosyalar

Yalnız `docs/qa/night_2026-12-24/CINEMATICS.md` ve `docs/qa/night_2026-12-24/cine/`.

## Riskler

- 1, 5, 6 ve 9 yeniden çizim istiyor; yeni çizimler kimlik ve kıyafet sürekliliğini yeniden bozabilir. Göz rengi, kıyafet ve kristal boyu her çizimde kontrol edilmeli.
- 4 için poz değişirse açılıştaki kontrol kilidinin bırakılması yeniden test edilmeli.

## ONAY GEREKİR

- Yeniden çizimler (kredi harcanabilir).
- 4. bulgu için seçim: yerde uyanma pozu mu, metin değişikliği mi. Önerim poz.

## Sonraki adım

Önce kodla düzelen 2, 3, 4 ve 8; ardından Shilda'nın asasız satırı; sonra cs06 s2 ve fin02b s3–s4 çizimleri. Bitince aynı sahneler iki çözünürlükte yeniden çekilmeli.

**OVERALL REMAINING**
