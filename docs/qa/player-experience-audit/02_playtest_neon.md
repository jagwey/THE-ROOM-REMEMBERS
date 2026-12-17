# THE ROOM REMEMBERS — Kör Oyuncu Deneyimi & Sadeleştirme Raporu

> **Test Profili:** İlk kez indirip açan, sabrı sınırlı gerçek oyuncu gözü (sıfır doküman okuma — kör test)  
> **Test Kapsamı:** Godot 4.7.2 canlı oturum (`TORIMON_FRESH=1`), Başlık Ekranı → Göz Açma İntrosu → 6 Bölge / **47/47 Oda** (37 ana yol + 10 yan oda) → Final Sekansı (`FinalSequence`) + 20 canlı oda ekran görüntüsü görsel incelemesi  
> **Gözlem Tarihi:** 2026-12-16 · **Sürüm:** `v1.20.9`

---

## 1. Yönetici Özeti & Oyuncu Kararı

| Değerlendirme Ekseni | Puan (10 üzerinden) | Tek Satırlık Oyuncu Hükmü |
| :--- | :---: | :--- |
| **Genel Anlaşılırlık** | **3.5 / 10** | Aynı kelime ("Yankı", "Mühür") 7–8 farklı mekaniği anlatıyor; zorunlu bulmaca ile opsiyonel lore aynı parlıyor. |
| **İlk 10 Dakika (Onboarding)** | **3.0 / 10** | 1. odada intihar etmen bekleniyor, 2. ve 3. odada ekranda 11–14 nesne üst üste biniyor; ilk rage-quit 5. dakikada geliyor. |
| **Etkileşim Yoğunluğu** | **2.5 / 10** | 47 odada **402 etkileşim noktası** (308 nesne + 94 kapı). Dar 960px odalarda eşyalar bit pazarı gibi yan yana dizili. |
| **Mekanik Tutarlılığı** | **4.0 / 10** | Harika bir çekirdek fikir (kendi cesedinle bulmaca çözmek) 15+ yan mekaniğin ve kopyala-yapıştır yan odaların altında boğulmuş. |
| **Hikâye Akışı & Anlaşılırlık** | **5.0 / 10** | Finaldeki Noroi–Shilda–X çatışması güçlü ama ona giden yol 100+ parçalanmış, soyut, şiirsel kâğıt kırıntısına gömülü. |
| **Mobil / Görsel Temizlik** | **4.5 / 10** | Piksel sanatı ve gotik atmosfer **olağanüstü (8.5/10)**; ancak dev siyah çerçeveli fotoğraf ikonları, mor mezar taşı aynalar ve 2–3 satırlık alt seçici kutuları ekranı boğuyor. |

### Neden gerçek oyuncu *"oyun çok karmaşık, hiçbir şey anlamadım"* diyor?
Çünkü *THE ROOM REMEMBERS*, aslında çok güçlü ve şiirsel bir **tek çekirdekli bulmaca-macera oyunu** (kendi ölü bedenini kullanarak hafızasını yitirmiş bir tesisten kaçmak) olmasına rağmen, üzerine katman katman yığılmış **30+ farklı etkileşim sınıfı, 7–8 ayrı mekaniğe verilmiş "Yankı" ve "Mühür" adları, 402 parlayan düğüm, 6 ayrı toplanabilir sayaç** (`Kanıt`, `Kısayol`, `Kayıt 0/8`, `Sınav 0/6`, `Anı 0/5`, `Ruhlar 0/9`, `Mühür 0/2`) ve **daha 2. odada oyuncunun suratına 11 etkileşim + 2 satırlık çakışma seçicisi fırlatan bir açılış** taşıyor. Oyuncu daha *"Ben kimim, ne yapıyorum?"* demeye kalmadan, neyin hikâye, neyin bulmaca, neyin kayıt noktası, neyin hızlı seyahat, neyin sonradan açılacak Metroidvania köşesi olduğunu ayırt edemez hale geliyor ve zihinsel yük patlamasıyla oyunu kapatıyor.

---

## 2. İlk 10 Dakika & Onboarding Şoku

Başlık ekranından (`title_screen.gd`) 1. Bölge sonuna (`ODA 05 · Nöbet Odası` + `ODA 05A · Sessiz Çanlar`) kadar gerçek bir oyuncunun saniye saniye yaşadığı şok dalgası:

1. **Başlık Ekranı & Göz Açma İntrosu (`title_screen.gd`, `eye_open_intro.gd`, `main.gd`):**
   - Başlık ekranı atmosferik ve sade; sağdaki kartta *"Hiçbir şey hatırlamıyorsun. Oda ise her şeyi hatırlıyor. Saatine bak, plakaya bas, ilerle."* yazıyor.
   - Göz açma animasyonu (gerçek cihazda 2.2 sn, headless/test modunda 0.05 sn kısaltmalı) çok şık. Ardından 3 satırlık gizemli açılış geliyor (*"Gözlerin açılıyor; saat durmuş... Bu oda seni tanıyor... Burası neresi, neden uyanamıyorum?"*). **Buraya kadar her şey 9/10!**

2. **Dakika 1 — `ODA 01 · Uyanış` (İlk Duvar ve İlk Şok):**
   - Oyuncu uyanır uyanmaz üstte 3 kalp, oda başlığı, hedef (*"Durmuş saati incele; sağdaki geçidi açmanın yolunu ara."*), masaüstünde `WASD · Z · X · E · I` şeridi (**mobilde bu kontrol şeridi tamamen gizli!** — `hud_controller.gd:1493`), sağ üstte rozetli Günlük kitabı belirir.
   - Odada tek bir yürüyüş hattında **9 etkileşimli düğüm (6 nesne + 3 kapı) + 2 basınç plakası + 1 kilitli geçit** vardır:
     - `Cep Saati` → 03:14'te durmuş, Günlük'e ilk kanıtı yazar.
     - `Mumlar` (`ClockHint`) → Dekoratif şamdanlarla aynı görünür, ama etkileşimli bir lore noktasıdır!
     - `Sessiz Mühür` (`memory_seal_point.gd`) → **KIRMIZI (`cursed`) parlar**, tıklayınca *"HAFIZA MÜHÜRLENDİ"* der. Oyun zaten her odada otomatik kaydediyor; oyuncu bunun ne işe yaradığını ve neden kırmızı/tehlikeli parladığını anlamaz.
     - `Kırmızı Çiçek` (`FreshFlower`) → Lore.
     - `Gözlem Balkonu` kapısı (`x=672`) → **Daha ilk odanın bulmacasını çözmeden açık duran bir yan/ileri kapı!**
     - `S.'nin Odası` kapısı (`x=980`) → Oyuna başlayalı 90 saniye olmuş oyuncuya *"8 kayıt + Gölge Atılması"* kilidi gösterir.
     - `Kefaret Taşı` (`x=800`) + `PressurePlate` (`x=880`) + `CorpsePlate` (`x=720`) + `Kan Dikeni` (`x=769`).
   - **RAGE-QUIT NOKTASI #1 (Dakika 2–3): İntihar Etmeyi Öğretmeyen İlk Bulmaca!**  
     Oyuncu taşı plakaya iter, kapı açılmaz (ikinci plaka boş). Yanındaki kırmızı kristale (`Kan Dikeni`) dokunur. Noroi şu uyarıyla oyuncuyu **vazgeçirir** (`blood_thorn.gd:189`): *"Kırmızı dikenler soğuk ama nabız gibi atıyor. Dokunmak tehlikeli. Bir daha uzanırsam elim dikene değecek."*  
     Hiçbir oyuncu, 3 kalpli bir 2D oyunun ilk 2 dakikasında *"demek ki bilerek intihar etmem ve cesedimin orada kalması gerekiyormuş"* diye düşünmez; aksine *"burası tuzakmış, başka taş arayayım"* deyip `Gözlem Balkonu` kapısından kaçar!

3. **Dakika 3–5 — `ODA 02 · Gözlem Balkonu` & `ODA 02A · İlk Bedenler Mahzeni` (Bilişsel Çöküş!):**
   - Oyuncu `Gözlem Balkonu`na girer girmez canlı ekran görüntüsünde (`02_awakening_balcony.png`) olan şey: **Noroi tam `Çatlak Ayna`nın üstünde doğar, 10 piksel yanında `Kaşkol Notu` (`Eski Fotoğraf` çerçevesi) vardır, alt ekranda anında 2 satırlık `▸ E · Çatlak Ayna / Kaydı dinle` seçicisi patlar!**
   - Tek bir 640px ekranda soldan sağa **8 farklı parlayan nesne**: `Çatlak Ayna` (hızlı seyahat — ama zaten Günlük'te Harita var!), `Kaşkol Notu` (nook parçası), `Gözlem Balkonu` (dürbün), `BalconyTelescope` (dev mor yıldız yankısı), `Silinmiş Yüz` (ikinci aynı fotoğraf çerçevesi!), `Balkon Mektubu` (kilitli nook kaydı — *"Ruh Kesimi lazım"* diyip reddeder!), 2 adet `Kan Dikeni`.
   - **RAGE-QUIT NOKTASI #2 (Dakika 4–6):** Oyuncu *"Çatlak Ayna ne? Kaydı dinle niye reddetti? Ruh Kesimi ne? Niye 2 ayrı fotoğraf çerçevesi var? Niye dürbünle yankı yıldızı ayrı nesne?"* derken `ODA 02A · İlk Bedenler Mahzeni`ne geçer. Orada **960px içinde 14 etkileşim noktası (12 nesne + 2 kapı)** karşılar! Üstelik sağdaki kapı (`Çatlak Duvar`) 9. odaya kadar kilitli bir çıkmazdır; oyuncu 2 saat sonra değil, **şimdi** 3 sayfa sırası + yatağa ceset bırakma bulmacasını çözmek zorundadır (çünkü `ODA 04`ün şifresinin `2` ve `5` haneleri bu "YAN" etiketli odada saklıdır!).

4. **Dakika 7–10 — `ODA 03 · Kırık Geçit` → `ODA 04 · Mühürlü Eşik` → `ODA 05 · Nöbet Odası` → `ODA 05A · Sessiz Çanlar`:**
   - `ODA 03`: `Yankı Taşı` (`3-1-4` fısıldar) → 3 çentikli halka sırası → yerdeki kırmızı tehlike şeridi (`MemoryStrip`) → boşluk köprüsü için yine `Kan Dikeni` intiharı!
   - `ODA 04`: **İki ayrı `Kan Dikeni` ile 2 kez arka arkaya intihar** + **3 haneli şifre (`7-2-5`)**. Eğer oyuncu başta Balkon/Mahzen'e girmediyse `ODA 04`te tıkanır ve 3 oda geriye yürümek zorunda kalır (`ODA 04 → 03 → 01 → 02 → 02A → 02 → 01 → 03 → 04`).
   - `ODA 05`: Tam Shilda ile ilk yüzleşme yaşanacakken girişte yere atılmış 3 `Kırık Anı Parçası` kitabı (`memory_uyanis`) oyuncunun ayağına dolanır. Üstelik ortadaki kapı (`ODA 05A · Sessiz Çanlar`) oyuncuyu **10 etkileşim + Yankı Sunağı + Yankı Anahtarı + Yankı Sınavı (75 sn zamanlı challenge!) + 3 plaka + 3 çan sırası** içeren dev bir kopyala-yapıştır bulmaca odasına çeker!
   - **RAGE-QUIT NOKTASI #3 (Dakika 8–10):** İlk 10 dakika dolmadan oyuncunun önüne yığılan kavram sayısı **18+**:
     1. Kalpler / Hasar
     2. Cep Saati / Kanıt (`Notlar`)
     3. Sessiz Mühür (`Hafıza Mührü` = kayıt/lanet temizleme)
     4. Kefaret Taşı + Basınç Plakası
     5. Kan Dikeni ile gönüllü intihar + Ceset ağırlığı / Ceset köprüsü + Maksimum 3 ceset limiti
     6. Çatlak Ayna (Hızlı seyahat çapası)
     7. Geri-Dönüş Köşesi (`NookRecord` 0/8 — parça + yetenek kilidi)
     8. Yankı Noktası (`echo_point` — hikâye flashback'i)
     9. Yankı Taşı (`echo_interactable` — kod fısıltısı)
     10. Sıra Tapınağı (`sequence_shrine` — tarih/halka sırası)
     11. Sayısal Tuş Takımlı Anı Mührü (`7-2-5`)
     12. Yankı Nişi (`awakening_seal_echo_recall`)
     13. Kırık Anı Parçaları (`memory_shrine` 0/5 — önce 3'ünü oku, sonra tekrar 3'ünü sırayla tıkla!)
     14. İz Gölgesi takibi (`vigil_shades` — sahte/gerçek gölge)
     15. Yankı Sunağı (`echo_altar` — 8 sn hareket kaydı + mor zaman ikizi!)
     16. Yankı Sınavı (`echo_trial` 0/6 — 75 sn zamanlı ters sıra!)
     17. 5 sekmeli Günlük + Harita + 6 sayaç
     18. Mobilde gizli jestler (nesneye dokun, kılıcı 350ms basılı tut = Ruh Kesimi, sağda kaydır = Atıl)

**Hiçbir oyuncu ilk 10–15 dakikada 18 farklı sistem kavramını sindiremez.**

---

## 3. 6 Bölge · 47 Oda Tam Oynanış Günlüğü & Karar Tablosu

### Bölge Bazlı Kısa Oynanış Deneyimi
1. **Bölge 1 — Uyanış (`ODA 01..05` + `02A`, `05A`, `01A`):** Oyunun en kritik vitrini ama en kaotik bölümü. `01 → 02 → 02A` hattı bir "yan dal" gibi sunulup zorunlu `7-2-5` kodunu içine gizlediği için ilk izlenim kopuk ve kalabalık. `03`, `04`, `05` akışı aslında çok daha temiz. `05A` (Sessiz Çanlar) ve `01A` (S.'nin Odası) aşırı şişirilmiş yan odalar.
2. **Bölge 2 — Çürüme / Bahçe (`ODA 06..10` + `06A`, `07A`, `10A`):** "Çiçekli ceset sarmaşığı yakar / karanlıkta ışık verir" fikri **oyunun en yaratıcı bulmaca mekaniği!** Ancak `ODA 06A` (Kemik Mahzeni — 10 nesne + 2 yürüyen gölge + 3 diken + 3 gizli sembol + kod kilidi), `ODA 07A` (Sarnıç — 11 nesne + 3 vana + su + 3 sayfa + tahliye cesedi) ve `ODA 10A` (Kök Damarları — 12 nesne + vana + taş + ceset + sıra + Yankı Sınavı!) tek bölgede 3 dev yan odayla tempoyu parçalamış. `ODA 10 · Solmuş Bahçe`de ise Shilda isim sahnesi çok duygusal ama 13 etkileşim + yürüyen düşman + mor ayna taşı sahneyi mahvediyor.
3. **Bölge 3 — Hafıza Kütüphanesi (`ODA 11..17` + `15A`):** Atmosfer harika ama **etkileşim enflasyonu tavan yapıyor**. `ODA 11`de kapıdan girer girmez düşman + 11 nesne + yeni `Ruhlar 0/2 (0/9)` sayacı patlıyor. `ODA 12 · Üç Tanık` tek odada 3 tanık yankısı + ceset plakası + Yankı Sunağı + kod mührünü (`2-5-1`) birleştiriyor. `ODA 13 · Saatler Odası` 10 etkileşimle saat + kadran + Kırık Anı'yı karıştırıyor. `ODA 14 · Unutulmuş Sayfa` (sadece 1 etkileşim + temiz modal kart bulmacası) nefes aldırıyor! `ODA 16 · Yasak Kanat`ta `Ruh Kesimi` ve `1. Mühür Parçası` geliyor — oyunun en net güçlenme anı.
4. **Bölge 4 — Kara Deney Mahzeni (`ODA 18..24` + `20A`):** En boğucu bölge. `ODA 18 · Gözlem Hücreleri` (960px'te 14 etkileşim + 9 mekanik = **23 düğüm!**) oyunun görsel olarak en okunmaz odası. `ODA 21 · Yetki Masası`, `ODA 18` ve `ODA 19`da okunan rakamları (`4-1-8`) istiyor. `ODA 22 · Karantina Mahzeni` sis içinde lanetle ölüp cesetle kalkan yapma fikri hoş ama 3 ruh düşmanı dikkati dağıtıyor. `ODA 24 · Gözlem Camı` hem hikâye olarak çok güçlü hem de projektör yankısı akılda kalıcı, ama 2 düşman + 2 nook kaydıyla gereksiz doldurulmuş.
5. **Bölge 5 — Aynalar Salonu (`ODA 25..31` + `29A`):** `ODA 25 · Ayna Geçidi` (ters yön) kısa ve net. `ODA 26 · İki Yankı` (ters yürüyen yankı ikizi + gizli `Yansıma Kolu` + ceset plakası + 3 Kırık Anı kitabı) **oyunun zihinsel olarak en yorucu ve en kafa karıştırıcı bulmacası!** `ODA 28 · Kırılmayan Ayna`da `path_mimic` (yalnız yankı gövdesinin soluk halkalardan geçmesi) oyuncuya hiç iyi anlatılmıyor. `ODA 30 · Ayna Tapınağı` (`Gölge Atılması` + `2. Mühür Parçası`) ve `ODA 31 · 1927 Gecesi` (müdahale edilemeyen yürüyüş kaydı) ise **oyunun en temiz ve en vurucu anlarından!**
6. **Bölge 6 — Hafıza Çekirdeği & Final (`ODA 32..37` + `35A`):** `ODA 32..37` hattı görece daha derli toplu ve duygusal tempo sonunda yükseliyor (özellikle `ODA 32`, `34`, `36`, `37` görsel olarak nefes kesici). Ancak `ODA 35A · Son Kayıt` yine 10 etkileşimlik kopyala-yapıştır yan oda. `ODA 37 · Çekirdek`te son kristale gelmeden önce son bir Yankı Sunağı + 3 dalga savunma savaşı (`core_defense`) + Final Sekansı oynanıyor. **Final Sekansı (Shilda'nın insanlaşması, X'in "Bu bir deneydi" ifşası, 4 Boyut ekranı, göğüsteki kıymığın sökülmesi) çok iyi yazılmış** — keşke oraya giden 46 oda da bu kadar odaklı olsaydı!

### 47/47 Oda Tam Karar Tablosu

> **Sütun Açıklaması:** `Etkileşim` sütunu **kapılar hariç** canlı `on_interact` nesnelerini gösterir: `Toplam (Bulmaca-Zorunlu / Lore-Opsiyonel-Araç) [+Kapı]`.

| # | Oda | Ana/Yan | Etkileşim (Zor / Ops) | Mekanikler | Anlaş. (1–5) | Sürtünme / Neden Karmaşık? | Öneri |
| :-: | :--- | :---: | :---: | :--- | :-: | :--- | :---: |
| 01 | `ODA 01 · Uyanış` (`awakening`) | ANA | 6 (3 / 3) +3 kapı | Saat, taş+plaka, diken+ceset plakası, Sessiz Mühür, S.'nin Odası kilidi | 2 | İlk 2 dk'da gönüllü intihar bekleniyor; 3 kapı + Sessiz Mühür kafa karıştırıyor. | **SADELEŞTİR** |
| 02 | `ODA 02 · Gözlem Balkonu` (`awakening_balcony`) | ANA | 9 (3 / 6) +2 kapı | Çatlak Ayna, 2 Nook, dürbün+yankı, 2 diken köprüsü | 1 | 960px'te 11 etkileşim! Doğuşta 2'li seçici açılıyor; zorunlu 7 hanesi gürültüde kayıp. | **SADELEŞTİR** |
| 03 | `ODA 02A · İlk Bedenler Mahzeni` (`awakening_crypt`) | YAN* | 12 (5 / 7) +2 kapı | 3 sayfa sırası, yatak cesedi, 2 Nook, Sessiz Mühür, yankı, kilitli kısayol | 1 | "YAN" etiketli ama 2 ve 5 haneleri için **zorunlu**! 960px'te 14 etkileşim = kaos. | **SADELEŞTİR** |
| 04 | `ODA 03 · Kırık Geçit` (`awakening_passage`) | ANA | 6 (5 / 1) +2 kapı | Yankı Taşı (3-1-4), 3 halka sırası, tehlike şeridi, diken köprüsü | 4 | Görsel olarak temiz; ama halka sırası + diken köprüsü tek odada iki ayrı bulmaca. | **KORU** |
| 05 | `ODA 04 · Mühürlü Eşik` (`awakening_seal`) | ANA | 4 (4 / 0) +2 kapı | 2 diken + 2 ceset plakası, 7-2-5 sayısal mühür, Yankı Nişi | 3 | İki kez intihar + önceki yan odalardan 3 hane backtracking zorunluluğu yoruyor. | **SADELEŞTİR** |
| 06 | `ODA 05 · Nöbet Odası` (`awakening_vigil`) | ANA | 5 (0 / 5) +3 kapı | Shilda tanışma, iz gölgesi takibi, 3 Kırık Anı kitabı, yan oda kapısı | 3 | Hikâye anının ortasına 3 Kırık Anı kitabı + 3 sahte gölge + yan kapı yığılmış. | **SADELEŞTİR** |
| 07 | `ODA 05A · Sessiz Çanlar` (`awakening_bellroom`) | YAN | 10 (6 / 4) +1 kapı | Ceset+Yankı Sunağı+oyuncu 3 plaka, 3 çan sırası, Yankı Sınavı | 2 | Kopyala-yapıştır 1280px yan oda şablonu; 1. bölgede erken Yankı Sunağı+Sınavı şoku. | **KES** |
| 08 | `ODA 06 · Sarmaşık Yolu` (`decay_vines`) | ANA | 7 (2 / 5) +3 kapı | Çiçek+tehlike = çiçekli cesetle sarmaşık yakma, kol, 3 Kırık Anı kitabı | 3 | Çiçekli ceset fikri harika ama 3 Kırık Anı kitabı + yan kapı oda odağını bölüyor. | **SADELEŞTİR** |
| 09 | `ODA 06A · Kemik Mahzeni` (`decay_catacombs`) | YAN | 10 (5 / 5) +1 kapı | Karanlık, çiçekli cesetle 3 sembol aydınlat (5-8-6), 2 yürüyen gölge, 2 Nook | 2 | 3 kez çiçek taşı+öl + düşman kaç + 2 Nook + Sessiz Mühür aşırı uzun. | **SADELEŞTİR** |
| 10 | `ODA 07 · Ağırlık Salonu` (`decay_weight`) | ANA | 3 (3 / 0) +3 kapı | Taş + diken cesedi = 2 plaka, sıfırlama kolu | 5 | Temiz, sade, ne yapacağını anında anlıyorsun! Örnek oda. | **KORU** |
| 11 | `ODA 07A · Sarnıç` (`decay_cistern`) | YAN | 11 (7 / 4) +1 kapı | 3 vana + su seviyesi + tahliye cesedi + 3 ıslak sayfa + 2 Nook | 2 | Tek yan oda için çok ağır (12 etkileşim); su+vana mekaniği başka ana odada yok. | **KES** |
| 12 | `ODA 08 · Sera` (`decay_greenhouse`) | ANA | 7 (3 / 4) +2 kapı | 3 saksı dikeni, siluet ipucu, 4 lore noktası | 4 | Fikir güzel ve atmosferik; 4 lore noktası 2'ye inerse çok temiz olur. | **KORU** |
| 13 | `ODA 09 · Çatlak Duvar` (`decay_shilda_wall`) | ANA | 4 (2 / 2) +3 kapı | Lanet bulutu + ceset kalkanı, Shilda çarpışma duvar kırma, yankı | 3 | Bulutu cesetle geçmek güzel ama Shilda'nın duvarı kırması için "kenara çekil" zamanlaması belirsiz. | **SADELEŞTİR** |
| 14 | `ODA 10 · Solmuş Bahçe` (`decay_garden`) | ANA | 10 (7 / 3) +3 kapı | Shilda isim sahnesi, çiçekli ceset + 3 taç sırası, Sessiz Mühür, Çatlak Ayna, düşman | 2 | Oyunun en duygusal sahnesinde 13 etkileşim + yürüyen düşman + dev fotoğraf çerçevesi! | **SADELEŞTİR** |
| 15 | `ODA 10A · Kök Damarları` (`decay_rootworks`) | YAN | 12 (8 / 4) +1 kapı | Ceset+taş+3 vana+su üstü plaka + 3 sıra + Yankı Sınavı | 1 | 13 etkileşim + 7 mekanik! Kopyala-yapıştır fabrika yan odası; doğuşta seçici patlıyor. | **KES** |
| 16 | `ODA 11 · Hafıza Kütüphanesi` (`library_hall`) | ANA | 11 (6 / 5) +2 kapı | 2 Ruh düşmanı, Arşivci, 2 kanıt kartı, 3 kitap sırası, 2 Nook, Ayna, Sessiz Mühür | 1 | **En kaotik ana odalardan!** Girişte düşman + ayna + fotoğraf + kitap + seçici üst üste. | **SADELEŞTİR** |
| 17 | `ODA 12 · Üç Tanık` (`library_witness`) | ANA | 8 (8 / 0) +2 kapı | 3 tanık yankısı (2-5-1), diken cesedi, Yankı Sunağı+Anahtarı, sayısal mühür | 2 | Tek 960px odada 4 ayrı mekanik birden (yankı dinle + öl + ikiz kaydet + şifre gir)! | **SADELEŞTİR** |
| 18 | `ODA 13 · Saatler Odası` (`library_clockroom`) | ANA | 10 (5 / 5) +2 kapı | 2 saat, 3 kadran (3-9-6), 3 Kırık Anı kitabı, 2 lore | 3 | Saat+kadran fikri harika ama 3 Kırık Anı kitabı + 2 lore odağını dağıtıyor. | **SADELEŞTİR** |
| 19 | `ODA 14 · Unutulmuş Sayfa` (`library_page`) | ANA | 1 (1 / 0) +2 kapı | 3 kart sıralama modal bulmacası (`page_order_puzzle`) | 5 | Ferah, net, hikâye odaklı! | **BİRLEŞTİR** (13 veya 15 ile) |
| 20 | `ODA 15 · Üst Raflar` (`library_upper_stacks`) | ANA | 6 (3 / 3) +3 kapı | 2 Ruh düşmanı, Kütüphaneci NPC, 3 kitap sırası, 2 lore, yan kapı | 3 | 11. odadaki "3 kitap çek" bulmacasının neredeyse aynısı + 2 düşman. | **SADELEŞTİR** |
| 21 | `ODA 15A · Kayıt Mahzeni` (`library_archive_vault`) | YAN | 13 (9 / 4) +1 kapı | Ceset+Yankı Sunağı+3 kadran+3 raf sırası+Yankı Sınavı | 1 | **Oyunun en kalabalık odası (13 nesne)!** Kopyala-yapıştır fabrika şablonu. | **KES** |
| 22 | `ODA 16 · Yasak Kanat` (`library_forbidden_wing`) | ANA | 7 (2 / 5) +2 kapı | Ruh Kesimi + 1. Mühür Parçası, 2 Ruh Mührü, 2 Nook, Sessiz Mühür | 4 | Güç kazanım odası olarak çok iyi; 2 Nook çıkarılırsa tertemiz olur. | **KORU** |
| 23 | `ODA 17 · Okuma Hücresi` (`library_reading_cell`) | ANA | 5 (1 / 4) +2 kapı | Ruh Mührü kes, duvar çentikleri (S.), 4 lore | 4 | Hikâye ritmi ve Shilda ("S.") ipucu güçlü; gereksiz 2 lore sadeleştirilebilir. | **KORU** |
| 24 | `ODA 18 · Gözlem Hücreleri` (`experiment_cells`) | ANA | 12 (6 / 6) +2 kapı | 3 hücre (3 diken+3 plaka+3 kapı+3 anı), 2 düşman, 2 Nook, Ayna, Sessiz Mühür, Ruh Mührü | 1 | **Görsel çorba (23 düğüm/960px)!** Fotoğraflar kapıların üstüne biniyor; 3 kez aynı intihar tekrarı. | **SADELEŞTİR** |
| 25 | `ODA 19 · Kabul Odası` (`experiment_intake`) | ANA | 6 (4 / 2) +2 kapı | Ruh Mührü kes + 2 Kefaret Taşı terazi, Kabul 1995 (Denek 14) + Palto | 4 | Hikâye zirvesi (Noroi = Denek 14!) ve makul taş bulmacası. | **KORU** |
| 26 | `ODA 20 · Yankı Devresi` (`experiment_circuit`) | ANA | 6 (3 / 3) +3 kapı | Yankı Sunağı + 2 Yankı Anahtarı, Kalkanlı Gölge, 3 Kırık Anı kitabı, yan kapı | 2 | Kalkanlı düşman + 3 Kırık Anı kitabı + 8 sn yankı kaydı aynı 960px odada çarpışıyor. | **SADELEŞTİR** |
| 27 | `ODA 20A · İkiz Laboratuvarı` (`experiment_twin_lab`) | YAN | 10 (6 / 4) +1 kapı | Ceset+Yankı Sunağı+Ruh Mührü+3 masa sırası+Yankı Sınavı | 1 | Birebir fabrika yan oda şablonu (10 nesne + zamanlı sınav). | **KES** |
| 28 | `ODA 21 · Yetki Masası` (`experiment_authority`) | ANA | 2 (2 / 0) +2 kapı | Hikâye anı + 4-1-8 yetki mührü | 3 | Temiz oda ama 4-1-8 haneleri 3 oda öncesindeki hücre/kabul notlarına dağılmış (unutuluyor). | **BİRLEŞTİR** (19 ile) |
| 29 | `ODA 22 · Karantina Mahzeni` (`experiment_quarantine`) | ANA | 3 (0 / 3) +2 kapı | Lanet bulutu + 3 Ruh düşmanı + yüksek rafta rapor | 3 | Lanetten ölüp cesetle sis geçme iyi; ama 3 Ruh düşmanı sisle birlikte aşırı karmaşa yaratıyor. | **SADELEŞTİR** |
| 30 | `ODA 23 · Ruh Damarları Kanalı` (`experiment_core_conduit`) | ANA | 2 (0 / 2) +2 kapı | 3 Ruh Mührü (orta-sol-sağ sırayla kes), Sessiz Mühür | 4 | Çok sade ve temiz! Ruh Kesimi için iyi bir tempo odası. | **KORU** |
| 31 | `ODA 24 · Gözlem Camı` (`experiment_observation`) | ANA | 7 (3 / 4) +2 kapı | Yankı Sunağı+2 anahtar → cam arkasında Shilda yürüyüşü, 2 Ruh düşmanı, 2 Nook | 3 | Cam arkası sahnesi harika ama 2 düşman + 2 Nook gereksiz gürültü. | **SADELEŞTİR** |
| 32 | `ODA 25 · Ayna Geçidi` (`mirrors_reverse`) | ANA | 2 (0 / 2) +2 kapı | Kontrol tersleme bölgesi + 2 kırmızı şerit + Kalkanlı Gölge + Ayna + Sessiz Mühür | 4 | Görsel olarak şahane; Ayna+Mühür ikilisi girişten kalksa çok temiz. | **KORU** |
| 33 | `ODA 26 · İki Yankı` (`mirrors_dual`) | ANA | 8 (5 / 3) +2 kapı | Aynalı (ters) Yankı Sunağı + Yansıma Kolu + diken cesedi + 3 Kırık Anı | 1 | **En kafa karıştırıcı bulmaca!** Ters yankı + gizli Yansıma Kolu + ceset plakası + 3 Kırık Anı = zihinsel kilitlenme. | **SADELEŞTİR** |
| 34 | `ODA 27 · Bedenler Galerisi` (`mirrors_gallery`) | ANA | 4 (2 / 2) +2 kapı | Taş → plaka 1 → Ruh Mührü kes → plaka 3 + Bedenler Duvarı | 4 | Temiz, anlaşılır, güçlü görsel metafor. | **KORU** |
| 35 | `ODA 28 · Kırılmayan Ayna` (`mirrors_unbroken`) | ANA | 2 (2 / 0) +2 kapı | Yankı Sunağı + `path_mimic` (yalnız ikiz halkalardan geçer) + Shilda yüzleşmesi | 2 | Soluk halkalardan **senin değil ikizinin** geçmesi gerektiği hiç belli olmuyor. | **SADELEŞTİR** |
| 36 | `ODA 29 · Yansıma Labirenti` (`mirrors_labyrinth`) | ANA | 4 (1 / 3) +3 kapı | Tavandaki aynada mavi/kırmızı taş ayrımı + son boşlukta diken köprüsü | 4 | Zekice ve sade! Yan kapı (`29A`) gereksiz dikkat dağıtıcı. | **KORU** |
| 37 | `ODA 29A · Ters Salon` (`mirrors_inverse_hall`) | YAN | 8 (4 / 4) +1 kapı | Ters yön + `path_mimic` + plaka + 3 ayna sırası + Yankı Sınavı | 1 | Fabrika yan oda şablonunun ters-kontrol versiyonu; sinir bozucu. | **KES** |
| 38 | `ODA 30 · Ayna Tapınağı` (`mirrors_shrine`) | ANA | 5 (2 / 3) +2 kapı | Gölge Atılması + 3 lanet perdesi + 2. Mühür Parçası | 4 | Net güç kazanımı ve anında deneme alanı. | **KORU** |
| 39 | `ODA 31 · 1927 Gecesi` (`mirrors_1927`) | ANA | 3 (1 / 2) +2 kapı | Otomatik yürüyen 1927 gecesi + gizli tarih tuğlası + X ifşası | 5 | **Oyunun en güçlü hikâye odası!** Sade, dokunaklı, sıfır kalabalık. | **KORU** |
| 40 | `ODA 32 · Son Eşik` (`core_threshold`) | ANA | 5 (3 / 2) +2 kapı | Lanet bulutu + 2 diken ceset kalkanı + Shilda diyaloğu | 4 | Görsel (kızıl tutulma) büyüleyici; yalnız Sessiz Mühür Shilda'nın üstüne biniyor. | **KORU** |
| 41 | `ODA 33 · Son Merdiven` (`core_ascent`) | ANA | 4 (3 / 1) +2 kapı | Ruh Mührü kes → Gölge Atılması → Yankı Sunağı plakası | 4 | Tüm çekirdek yeteneklerin temiz final provası. | **KORU** |
| 42 | `ODA 34 · Mühür Odası` (`core_seal_chamber`) | ANA | 3 (1 / 2) +2 kapı | 3 ardışık Ruh Mührü bağı + hikâye anı | 5 | Temiz, dramatik, okunaklı. | **KORU** |
| 43 | `ODA 35 · Hafıza Kasası` (`core_memory_vault`) | ANA | 6 (3 / 3) +3 kapı | 1927 → 1995 → Son kayıt sütun sırası + yan kapı | 4 | Hikâye özetleyen güzel bir final öncesi oda. | **KORU** |
| 44 | `ODA 35A · Son Kayıt` (`core_last_record`) | YAN | 10 (6 / 4) +1 kapı | Ceset+Yankı Sunağı+Ruh Mührü+Gölge Atılması+3 sayfa+Yankı Sınavı | 1 | Finalden 2 oda önce 10 etkileşimlik kopyala-yapıştır fabrika yan odası — tempoyu öldürüyor. | **KES** |
| 45 | `ODA 36 · Çiçek Bahçesi` (`core_bloom_garden`) | ANA | 6 (3 / 3) +2 kapı | Gölge Atılması perdesi + 3 taç sırası (4-1-2) + barışma anı | 4 | Duygusal olarak güzel; ancak 3 `Kırmızı Çiçek` lore noktası 1'e inebilir. | **SADELEŞTİR** |
| 46 | `ODA 37 · Çekirdek` (`core`) | ANA | 2 (2 / 0) +1 kapı | Yankı Sunağı plakası + 3 dalga savunma (`core_defense`) + Çekirdek Kristali + Final | 4 | Güçlü kapanış; ama kristal öncesi Yankı Sunağı kapısı gereksiz bir ekstra adım. | **KORU** |
| 47 | `ODA 01A · S.'nin Odası` (`awakening_s_room`) | YAN | 11 (8 / 3) +1 kapı | 8 Nook + Gölge Atılması kilidi; 4 mekanik kilidi + 5 yıl sayfası | 2 | 8 Nook'u toplamak için eski odaları tek tek taramak yorucu; içeride yine aynı 4'lü fabrika kilidi var. | **SADELEŞTİR** |

### Oyuncuyu Kaybeden Geri-Dönüş (Backtracking) & Şifre Zincirleri
1. **Zorunlu "Yan Oda" Tuzağı (`ODA 04` için `7-2-5`):** Oyuncu ana yoldan `ODA 01 → 03 → 04` giderse kilitli kalır; geri dönüp `ODA 01 → 02 → 02A` (YAN etiketli!) gitmek, orada 2 ayrı bulmaca çözmek, sonra tekrar `02 → 01 → 03 → 04` yürümek zorundadır. Üstelik bunu ilk 10 dakikada yaşar!
2. **Unutulan Yetki Kodu (`ODA 21` için `4-1-8`):** Haneler `ODA 18` (Hücre A=4, Hücre B=1) ve `ODA 19` (Kabul=8) diyaloglarının içine gömülü. Oyuncu `ODA 20`de Yankı Devresi ile boğuşurken rakamları unutur, Günlük'te hangi sekmede olduğunu (`Günlük` mü, `Notlar` mı, `İzler` mi?) bulmakta zorlanır.
3. **8 Nook Kaydı Avı (`S.'nin Odası`):** 8 farklı eski odaya dağılmış **16 düğüm** (`NookFrag` + `NookRecord` çiftleri!). Oyuncu daha `ODA 02`de kırmızı/mor kilitli `Kaydı dinle` nesnesiyle karşılaşıp reddedilir, 20 oda sonra yetenek alınca geriye dönmesi beklenir — ama ödül odasında bile yine aynı `Kan Dikeni + Yankı Sunağı + Ruh Mührü + Perde` engeli çıkar.
4. **İki Mühür Parçası (`ODA 16` & `ODA 30`) vs `ODA 37`:** İkisi de ana yol üzerinde alınabildiği için iyi tasarlanmış, ancak oyuncuya haritada ve HUD'da neyin ana görev, neyin yan koleksiyon olduğu ayrılmadığı için `Mühür 2/2` ile `Kayıt 8/8`, `Sınav 6/6`, `Anı 5/5`, `Ruhlar 9/9` birbirine karışır.

---

## 4. "Çok Fazla Etkileşim Şeyi Var" Kalabalık & Gürültü Envanteri

Canlı oyun taramasından elde edilen **47 odalık tam etkileşim envanteri (Toplam 402 `on_interact` düğümü: 308 nesne + 94 kapı)**:

| Etkileşim Sınıfı (Script) | Adet | Parlama Türü | Oyuncu Algısı / Sorun |
| :--- | :-: | :---: | :--- |
| `room_transition.gd` / `gated_room_transition.gd` | **94** | normal / cursed | Normal kapılar + kilitli kapılar + yan kapılar |
| `lore_point.gd` | **82** | `memory` (lila) | **En büyük gürültü kaynağı!** Zorunlu ipucu ile boş atmosfer cümlesi tamamen aynı parlıyor; çoğu çirkin siyah çerçeveli `photograph.png` ikonunu kullanıyor! |
| `sequence_step.gd` | **59** | `memory` (lila) | 15'i opsiyonel `Kırık Anı` kitabı, 44'ü oda sırası adımı. |
| `blood_thorn.gd` | **31** | `cursed` (kırmızı) | İntihar/ceset kristali. Tek odada 3 tane olunca (Hücreler, Mahzen, Sera) tekrar hissi veriyor. |
| `nook_record.gd` | **16** | `normal` (krem) | 8 parça + 8 kilitli kayıt; erken odalarda oyuncuyu reddederek kafa karıştırıyor. |
| `echo_altar.gd` | **13** | `memory` (lila) | 8 sn zaman ikizi kaydedici; üstünde devasa yüzen yazı taşır. |
| `echo_switch.gd` | **12** | `memory` (lila) | Plaka ve 1.6 sn kristal kolun ikisi de `"Yankı Anahtarı"` etiketli. |
| `memory_seal_point.gd` | **12** | `cursed` (kırmızı) | "Sessiz Mühür" — oyun zaten otomatik kaydederken kırmızı parlayan kayıt sunağı. |
| `story_beat.gd` | **10** | `memory` (lila) | Anı tetikleyici (`Anı` etiketi). |
| `ordered_relic.gd` | **9** | `normal` (krem) | Saat, çentik duvarı, kabul kaydı vb. |
| Satır-içi (`Dial0..2`, `MirrorLever`) | **7** | `normal` / `memory` | 6 kadran + 1 gizli Yansıma Kolu. |
| `echo_trial.gd` | **6** | `memory` (lila) | Zamanlı 75 sn yan oda sınavları (tamamen gereksiz ikinci katman). |
| `valve.gd` | **6** | `normal` (krem) | Sadece 2 yan odada (`07A`, `10A`) kullanılan su vanaları. |
| `weight_stone.gd` | **6** | `normal` (krem) | İtilen Kefaret Taşları — temiz ve anlaşılır. |
| `cracked_mirror.gd` | **5** | `normal` (krem) | Mor mezar taşı gibi duran gereksiz hızlı seyahat çapası (Harita zaten var!). |
| `ability_pickup.gd` | **4** | `normal` (krem) | 2 Yetenek + 2 Mühür Parçası — harika ve net! |
| `echo_interactable.gd` + `echo_point.gd` | **7** | `memory` (lila) | Lore/ipucu yankı oynatıcıları (`Yankı` / `Yankı Taşı`). |
| `npc_actor.gd` | **4** | `normal` (krem) | Kütüphaneci + 3 `"Yankıyı dinle"` hayaleti. |
| `flower_source.gd` + `decay_flower_evidence.gd` | **4** | `normal` / `cursed` | Çiçek alma / inceleme. |
| `page_pickup.gd` | **3** | `normal` (krem) | Sadece `07A · Sarnıç`ta. |
| Diğer tekil sınıflar (`code_seal_base`, `memory_seal`, `experiment_authority_seal`, `evidence_card`, `core_crystal`, `pocket_watch_inspect`, `shilda_garden_trust`, `awakening_seal_echo_recall`, `reset_lever`, `vine_puzzle_lever`) | **12** | karışık | Kod mühürleri, kanıt kartları, kristal vb. |

### En Boğucu İlk 10 Oda (Canlı Sayılar + Ekran Görüntüsü Gözlemi + Budama)

1. **`ODA 18 · Gözlem Hücreleri` (14 etkileşim + 9 mekanik = 23 düğüm / 960px — `21_experiment_cells.png`):** Ekran görüntüsünde siyah çerçeveli fotoğraf (`NookFrag`) doğrudan `CellAGate`in üstüne biniyor; 3 hücre kapısı, 3 diken, 3 plaka, 3 anı, 2 düşman, `Sessiz Mühür`, `Çatlak Ayna`, `Ruh Mührü` tek dar şeritte. **Budama:** 3 hücreyi 2'ye indir, `Nook` çiftini + `Çatlak Ayna`yı + 2 düşmandan en az 1'ini kaldır (12 → 5 nesne).
2. **`ODA 15A · Kayıt Mahzeni` (14 etkileşim + 4 mekanik / 1280px — `43_library_archive_vault.png`):** Doğuşta `Eski Fotoğraf` + `Kan Dikeni` çakışıp 2'li seçici açıyor; 3 dev polaroid fotoğraf, diken, yankı sunağı, 3 kadran, 3 raf, yankı sınavı. **Budama:** Odayı tamamen **KES** (veya sadece kadran+kasa olarak 4 nesneye indir).
3. **`ODA 02A · İlk Bedenler Mahzeni` (14 etkileşim + 2 mekanik / 960px — `03_awakening_crypt.png`):** 3. odada 14 etkileşim! Doğuşta `Sayfa: 2 Aralık 1927` + `Kaydı dinle` çakışıyor; soldan sağa 9 nesne omuz omuza. **Budama:** 2 Nook'u, `Sessiz Mühür`ü ve 4 `lore_point`in 3'ünü kaldır; sadece 3 sayfa + yatak dikeni + 1 yankı kalsın (12 → 5 nesne).
4. **`ODA 10A · Kök Damarları` (13 etkileşim + 7 mekanik / 1280px — `42_decay_rootworks.png`):** Doğuşta 2'li seçici; ceset + taş + 3 vana + su + 3 sıra + 3 polaroid + Yankı Sınavı. **Budama:** Odayı tamamen **KES**.
5. **`ODA 11 · Hafıza Kütüphanesi` (13 etkileşim + 3 mekanik / 960px — `14_library_hall.png`):** Ekran görüntüsünde kapının dibinde kitap + saat + mor mezar taşı ayna + **10 piksel ötede canavar (`crawler`)** + fotoğraf çerçevesi + Arşivci + şamdan + kırmızı mühür! **Budama:** `Çatlak Ayna`, 2 `Nook`, 2 `soul_enemy` ve `Kayıt B` kaldırılsın; sadece Arşivci + Kayıt A + 3 kitap kalsın (11 → 5 nesne).
6. **`ODA 10 · Solmuş Bahçe` (13 etkileşim + 6 mekanik / 960px — `11_decay_garden.png`):** Shilda isim sahnesinin ortasında taş bank için dev polaroid fotoğraf, mor ayna taşı, yürüyen gölge düşmanı ve yan oda kapısı! **Budama:** `Çatlak Ayna`, `GardenBench` fotoğrafı, yürüyen düşman ve `Kök Damarları` kapısı kalksın (10 → 5 nesne).
7. **`ODA 01A · S.'nin Odası` (12 etkileşim + 6 mekanik / 1280px — `47_awakening_s_room.png`):** Doğuşta 2'li seçici (`Kan Dikeni` / `Eski Fotoğraf`); büyük gizli ödül odasında oyuncuya yine 4 kilitli engel parkuru + 5 sayfa dayatılıyor. **Budama:** 4 kilitli parkuru tamamen kaldır; ödül odası zaten zor açılıyor, içi sakin bir anı/defter odası olsun (11 → 3 nesne).
8. **`ODA 07A · Sarnıç` (12 etkileşim + 4 mekanik / 1120px):** 3 vana + 3 sayfa + 2 Nook + 2 lore + diken. **Budama:** Odayı tamamen **KES** (tek seferlik su/vana mekaniğini sadeleştir).
9. **`ODA 13 · Saatler Odası` (12 etkileşim + 2 mekanik / 1280px — `16_library_clockroom.png`):** Saat + 3 kadran zaten çok iyi; ama yere atılmış 3 `Kırık Anı` kitabı + 2 lore odağını bozuyor. **Budama:** 3 `Kırık Anı` kitabını ve 1 lore'u kaldır (10 → 5 nesne).
10. **`ODA 02 · Gözlem Balkonu` (11 etkileşim + 1 mekanik / 960px — `02_awakening_balcony.png`):** Oyunun **2. odası!** Doğuşta `Çatlak Ayna` + `Kaydı dinle` çakışıyor, 8 nesne bit pazarı gibi dizili. **Budama:** `Çatlak Ayna`, 2 `Nook`, `BalconyRail` ve ayrı `Telescope` lore'unu kaldır (dürbün tek nesne olsun, hem bakıp hem 7 hanesini versin) (9 → 3 nesne!).

### `InteractGlow` & "Hepsi Aynı Parlıyor" Psikolojisi
`InteractGlow` (`interact_glow.gd`) otomatik olarak `on_interact` sahibi her düğüme takılıyor ve 308 nesnenin **194'ü (%63) aynı lila-mavi (`#9EB0C9`), 67'si krem, 47'si kırmızı** parlıyor:
- **Sıfır öncelik hiyerarşisi:** Zorunlu kapı şifresi ipucu, isteğe bağlı 1 cümlelik atmosfer notu (`Mumlar`), 8 saniyelik zaman ikizi sunağı, 75 saniyelik zamanlı sınav ve Kırık Anı kitabı **tıpatıp aynı lila-mavi haleyle** parlıyor.
- **Kırmızı renk çelişkisi:** `Sessiz Mühür` (güvenli kayıt + lanet temizleyici!) ile `Kan Dikeni` (seni öldüren kristal!) **aynı kırmızı (`cursed`) renkte parlıyor!**
- **Gürültülü görsel tekrar:** `lore_point.gd` ve `nook_record.gd` birçok odada ne olduğunu hiç yansıtmayan dev siyah çerçeveli tek bir `photograph.png` görselini (`Eski Fotoğraf`) kullanıyor (bahçe bankı, sera defteri, duvar notu bile aynı polaroid fotoğraf!).
- **Çakışma seçicisi (`_chooser`):** Nesneler o kadar sıkışık ki oyuncu 47 odanın birçoğunda adım atar atmaz alt ortada 2–3 satırlık seçim menüsü (`▸ E · Eski Fotoğraf / Kan Dikeni`) ile karşılaşıyor. Bu, keşif akıcılığını yerle bir ediyor.

---

## 5. Mekanik Enflasyonu & "Yankı vs." Karmaşası

### Mekanik Bazlı Acımasız Değerlendirme

1. **Ölüm & Ceset (`DeathManager`, `CorpseManager`, `blood_thorn.gd`) — ÇEKİRDEK YILDIZ (8/10, ama onboarding 2/10):**
   - Kendi cesedini basamak, ağırlık plakası, lanet kalkanı ve çiçekli meşale olarak kullanmak **harika ve benzersiz**.
   - **Sorun:** İlk odada `Kan Dikeni` oyuncuyu korkutup vazgeçiriyor; 3 ceset limiti (`MAX_CORPSES = 3`) ve fazla cesedin "İz"e (`flower/silhouette/stain`) dönüşmesi oyuncuya hiç öğretilmiyor, aniden *"En eski bedenin toprağa karıştı"* toast'ı çıkıyor.

2. **Lanet Sistemi (`CurseManager`, `curse_cloud.gd`, `curse_barrier.gd`, `memory_seal_point.gd`) — TUTARSIZ (4/10):**
   - 0–100 gizli sayaç (50'de görünür oluyor), 100'de "ele geçirilme" sekansı ile son kayıtlı mühre dönüş — oysa normal ölüm seni aynı odada bırakıp ceset oluşturuyor! Oyuncu *"Normal ölünce ceset kalıyor da lanet 100 olunca niye başka odaya atıldım?"* diye şaşırıyor.
   - `Sessiz Mühür` (12 adet) her yerde kırmızı parlayıp kafa karıştırıyor; oysa lanet bulutu oyunda sadece 3 odada (`09`, `22`, `32`) var!

3. **"YANKI" AİLESİ KARMAŞASI — OYUNUN EN BÜYÜK TERMİNOLOJİ KRİZİ (2/10):**  
   Aynı **"Yankı"** kelimesi oyunda **8 apayrı mekaniği** ifade ediyor:
   - `echo_point.gd` / `echo_interactable.gd` (*"Yankı" / "Yankı Taşı"*): Basit hikâye/kod diyaloğu oynatır.
   - `echo_altar.gd` + `echo_twin.gd` (*"Yankı Sunağı"*): 8 saniyelik hareketini kaydedip mor bir zaman ikizi oynatır.
   - `echo_altar.gd` (`mirror_axis_x`) + `MirrorLever` (*"Yansıma Kolu"*): Yatayda ters yürüyen zaman ikizi + kayıt sırasında beliren gizli kol.
   - `echo_switch.gd` (*"Yankı Anahtarı"*): Hem yerdeki basınç plakası hem 1.6 sn'lik kristal kol!
   - `echo_trial.gd` (*"Yankı Sınavı"*): 6 yan odada bulmacayı çözdükten sonra açılan 75 sn'lik zamanlı, ters sıralı, ceza mekanikli ekstra challenge!
   - `awakening_seal_echo_recall.gd` (*"Yankı Nişi"*): Sadece `ODA 04`te tek seferlik kod hatırlatıcısı.
   - `observation_echo.gd` (`ODA 24`): Camın arkasında yürüyen senaryolu Shilda hayaleti.
   - `path_mimic.gd` (`ODA 28`, `29A`): Yalnız ikizin (sen değil!) basabileceği görünmez/soluk kontrol halkaları.
   - Üstüne `npc_actor.gd` (3 oda) ve `lore_point.gd` de `"Yankıyı dinle"` / `"Anı Yankısı"` etiketini kullanıyor!  
   **Oyuncu gözü:** *"Yankı bazen anı okutuyor, bazen beni 8 saniye kaydediyor, bazen ters yürüyor, bazen 75 saniyelik yarış başlatıyor — ne bu?!"*

4. **"MÜHÜR" AİLESİ KARMAŞASI (2.5/10):**  
   Aynı kelime 7 farklı şeye yapıştırılmış: `Sessiz Mühür` (kayıt/lanet temizleme), `Anı Mührü` (3 haneli şifre), `Ruh Mührü` (mor kılıç bariyeri), `1./2. Mühür Parçası` (anahtar eşya), `Mühürlü` (kilitli kapı), `Çekirdek Mührü` (final), `Harita & Mühürler` (bölge ilerlemesi).

5. **Dövüş, Ruh Kesimi & Parçalanmış Ruhlar (`soul_enemy.gd`, `SoulManager`, `memory_shade_*`, `keeper_controller.gd`) — EKLENTİ HİSSİ (4/10):**
   - İlk 10 odada neredeyse hiç dövüş yokken `ODA 11`de bir anda `Ruhlar 0/2 (0/9)` sayacı ve 3 düşman tipi (`crawler`, `warden`, `whisper`) + 5 saniyede alınmazsa düşmanı yeniden doğuran kıvılcım mekaniği çıkıyor — üstelik oyunun tamamında sadece 4 odada (`11`, `15`, `22`, `24`) varlar! Finalde sadece 1 satır diyalog değiştiriyorlar (`_souls_verdict`).
   - Bunun yanında bambaşka 2 düşman daha var: `memory_shade_walking` ve `memory_shade_shielded` (vurma!).
   - **`Ruh Kesimi`** ve **`Gölge Atılması`** yetenekleri kendi başlarına harika ve tatmin edici — keşke dövüş yerine sadece bulmaca/geçiş + finalde kullanılsalardı.

6. **Bulmaca Türü Enflasyonu (10+ farklı alt sistem!):**
   - Ağırlık plakası (taş/ceset/yankı), Sayısal şifre (`7-2-5`, `5-8-6`, `2-5-1`, `4-1-8`), Kadran çevirme (12'li saat/ay), Kart sıralama modalı (`page_order_puzzle`), Sıra Tapınağı (`sequence_shrine` — 14+ odada!), Kırık Anı (`memory_shrine` — 5 odada, önce 3 oku sonra 3 bas), Su seviyesi + 3 Vana (`07A`, `10A`), Kontrol tersleme (`25`, `29A`), Yol taklidi (`path_mimic`), Çiçekli ceset yakma/aydınlatma, Zamanlı Yankı Sınavı (`echo_trial`).
   - Çok fazla tek seferlik bulmaca kuralı, oyuncunun bir odada öğrendiğini sonraki odada taşıyamamasına yol açıyor.

7. **UI, Günlük, Harita, İpuçları & Mobil Kontroller (3.5/10):**
   - **3 kademeli ipucu sistemi (`PuzzleManager`) oyuncu için GİZLİ ve KISMEN BOZUK:** HUD'da "İpucu" düğmesi yok; oyuncu Günlük → `Günlük` sekmesi → `Bu oda` satırını bulmak zorunda. Üstelik 3. kademe (açık çözüm) `explicit_unlocked()` kapısına takılı; `_on_death_started()` yalnızca `_live` içindeki (aktif plaka) bulmacaların ölüm sayacını artırıyor (`puzzle_manager.gd:229`). Plakası olmayan veya henüz tetiklenmemiş bulmacalarda oyuncu 10 kez ölse bile 3. kademe ipucu **asla açılmıyor**!
   - **Mobil kontroller (`hud_controller.gd` v1.20.6):** Ekranda sadece Joystick + Zıpla + Kılıç görünüyor. **Atıl = sağ yarıda yatay kaydırma**, **Ruh Kesimi = kılıca 350ms basılı tutup bırakma**, **Etkileşim = dünyadaki nesneye doğrudan dokunma** — ve mobil modda kontrol ipucu şeridi (`hint_label`) tamamen gizli! Yeni bir mobil oyuncu kaydırarak atılabileceğini veya kılıca basılı tutunca Ruh Kesimi atacağını nereden bilecek?!
   - **Harita (`journal_map.gd`):** Hızlı seyahat harika bir kolaylık ama tek başına yeterli; `Çatlak Ayna` prop'u bunu gereksizce kopyalıyor. Haritada da `Mühür 0/2`, `Kanıt`, `Kısayol`, `Kayıt 0/8`, `Sınav 0/6`, `Anı 0/5` — tam **6 ayrı sayaç** üst üste yığılı.

### Bu Oyunun Gerçek Çekirdek Döngüsü Ne Olmalı?
**Tek, kristal netliğinde çekirdek döngü:**
> **Keşfet → Kendi Ölümünü / Zaman İkizini Kullanarak Engeli Aş → Hafıza Parçasını Aç → Shilda ile Gerçeğe Yaklaş.**
- **Birleştirilecekler:** `echo_point` + `echo_interactable` + `story_beat` + `lore_point` → tek tip **"Anı İzi"** (ve zorunlu ipucu ise farklı altın/kehribar renkte parlasın). `echo_altar` → adı **"Zaman Aynası"** veya **"Gölge Kaydı"** olsun (hikâye "Yankı"sından ayrışsın!). `Sessiz Mühür` + `Çatlak Ayna` → ikisi de kaldırılsın (otomatik kayıt + Günlük Haritası zaten var; lanet temizleme sadece lanet bulutu olan 3 odanın çıkışına konulsun).
- **Tamamen Atılacaklar:** `echo_trial` (6 zamanlı sınav), `nook_record` (16 geri-dönüş köşesi düğümü), `memory_shrine` (ana odaların ortasına dökülen 15 Kırık Anı kitabı), `SoulManager` / `soul_enemy` (9 parçalanmış ruh avı), `valve` / `water_level` (2 yan odalık su mekaniği), `path_mimic` (görünmez halka taklidi), `cracked_mirror` (gereksiz hızlı seyahat taşı) ve 6 kopyala-yapıştır fabrika yan odası (`05A`, `07A`, `10A`, `15A`, `20A`, `29A`, `35A`).

---

## 6. Kör Hikâye Anlaşılırlık Testi (Doküman Okumadan!)

### Oyunu Bitirdim: Hikâyeden NE Anladım? (Saf Oyuncu Özeti)
1. **Bu mekân ne?** "Ses Arşivi Projesi" / "Ses ve Hafıza Kliniği" adlı, karanlık bir boşlukta asılı duran, zamanın durduğu bir deney tesisi (veya ilk "boyut"). İnsanlar kaybettikleri birinin sesini geri alabileceklerine inandırılarak buraya "gönüllü" diye alınıp hafızaları siliniyor.
2. **Noroi kim?** 1995'te içeri alınan **Denek 14**. Cebinde durmuş bir cep saati (03:14) ve yüzü yırtılmış bir fotoğraf (*"Sesini kaybetmeyeceğim"*) var. Önceki 13 denek bir kez ölüp kaybolmuş; Noroi'nin ise göğsünün soluna gizlice bir **Çekirdek kıymığı** yerleştirildiği için öldükçe yeniden uyanıyor (ama her uyanışta o hayatı unutuyor, geriye cesedi kalıyor).
3. **Shilda kim?** 1921'de tesiste "Araştırma Yardımcısı S." olarak çalışmaya başlayan bir insan. 17 Haziran 1927 gecesi saat 03:14'te Çekirdek eşiği aşınca içeride kalmış, çıkış kapısı dışarıdan kilitlenmiş ve 68 yıl boyunca (1927 → 1995) gölgeleşerek/hapsolarak Kurucu'nun kendisini kurtarmaya gelmesini beklemiş. Her ölümünde Noroi'nin cesedine kırmızı çiçek bırakıp çentik tutan da o.
4. **1927 ve 1995 ne?** 1927, Shilda'nın içeride mühürlendiği ilk olay gecesi; 1995 ise Noroi'nin (Denek 14) tesise kabul edilip hafızasının silindiği yıl. İki tarih arasında 68 yıl var.
5. **X kim?** Tüm kayıtların altından imzası kazınmış "Kurucu". 1927'de kapıyı dışarıdan bilerek kilitleyen, 68 yıl boyunca kimseyi kurtarmayıp her şeyi camın ardından "veri" olarak izleyen kişi.
6. **Finalde ne oldu?** Noroi ve Shilda iki mühür parçasını birleştirip Ruh Kesimi ile Çekirdek mührünü kırdı; Shilda insan formuna döndü ve çıkış ışığı açıldı. O an X ortaya çıkıp her şeyin bir deney olduğunu söyledi, **4 farklı Boyut ekranını (`BOYUT 01–04`)** gösterdi, Noroi'nin göğsündeki ölümsüzlük kıymığını çekip aldı ve diğer kapıların onlarsız açılmayacağını söyleyerek portaldan gitti. (Güven yüksekse Noroi ve Shilda birlikte öteki kapılara yürümeye karar veriyor; güven düşükse ayrı kalıyorlar — *Bölüm I Sonu*.)

### NEYİ Anlamadım / Nerede Koptum?
1. **Noroi'nin kimi aradığı havada kalıyor:** Fotoğraftaki yüzü yırtılmış kişi (*"Sesini kaybetmeyeceğim"*) kim? Noroi'nin kardeşi mi, sevgilisi mi, annesi mi? Oyun boyu 3–4 yerde geçip hiçbir yere bağlanmıyor — oyuncu *"Ben bir detayı mı kaçırdım?"* diye boşluğa düşüyor.
2. **Shilda neden başlarda düşman gibi saldırıp duvar kırıyor, sonra bir anda dost oluyor?** `ODA 09 · Çatlak Duvar`da Shilda *"mühür beni zorluyor, vuran ben değilim"* diyor ama ilk karşılaşmalarda (`ODA 05`te sessiz, `09`da saldırgan, `10`da çiçek toplayan, `11–24` arası her objeye yorum yapan bir yoldaş) geçiş çok ani; üstelik **Shilda'nın güven puanı (`is_shilda_trusted`)** görünmez ve şeffaf değil — oyuncu neden finalde Shilda ile ayrı kaldığını (`apart` varyantı) hiç anlamaz!
3. **1927–1995 zaman çizelgesi aşırı dağınık ve yan odalara gömülü:** Shilda'nın insan geçmişinin en kritik parçaları (`1921 İlk Gün`, `1923 Sera`, `1924 Yasak Raf`, `1926 Yanlış Sayı`, `1927 Geç Yansıma`) ana odaların ortasına atılmış opsiyonel `Kırık Anı` kitapçıklarına, `Balkon Mektubu` gibi Nook kayıtlarına ve `S.'nin Odası`na parçalanmış. Oyuncu bunları rastgele sırayla bulunca *"1927'de miyiz, 1995'te miyiz, Noroi 68 yıldır mı burada?"* karmaşası yaşıyor.
4. **Soyut / aşırı şiirsel tekrarlar:** 82 `lore_point`in yarısı aynı cümlenin varyasyonları (*"Oda hatırlıyor, sen unutuyorsun", "Saat durmuş, mürekkep ıslak", "Taş soğuk, elin sıcak"*). İlk 15 dakikada atmosfer yaratıyor ama 30. odada oyuncu artık okumayı bırakıp hızla tıklayıp geçmeye başlıyor — bu yüzden **asıl kritik hikâye satırlarını da gözden kaçırıyor!**
5. **Parçalanmış 9 Ruh ve "İlk Boyut" kavramı:** `BOYUT 01–04` finalde bir anda çıkıp güzel bir cliffhanger veriyor, ama oyun boyu 4 odada gezen 9 ruh düşmanının hikâyedeki yeri (önceki denekler mi?) neredeyse hiç kurulmadığı için finaldeki *"Hepsini getirmedin"* cümlesi havada kalıyor.

### Hikâyeyi İlk Oynayışta Vurucu ve Net Kılacak Öneriler
- **Ana hikâyeyi 6 net bölüm taşına oturt (bölge başına 1 unutulmaz sahne):**
  - Bölge 1 (Uyanış): *"Ölünce geri dönüyorum, geride bedenim kalıyor."*
  - Bölge 2 (Bahçe): *"Buradaki siluetin adı Shilda; o da burada sıkışmış ve ölümlerimi çiçekle sayıyor."*
  - Bölge 3 (Kütüphane): *"Burası 1927'de mühürlenmiş bir Ses Arşivi; Shilda o gece içeride kalmış."*
  - Bölge 4 (Deney): *"Ben 1995'te alınan Denek 14'üm; göğsümde geri dönmemi sağlayan bir şey var."*
  - Bölge 5 (Aynalar): *"1927 gecesi kaza değildi — X kapıyı dışarıdan kilitledi."*
  - Bölge 6 (Çekirdek): *"Mührü kırdık, X kıymığı aldı, diğer boyutlar açıldı."*
- **82 `lore_point`in en az %60'ını kes:** Az ama her biri yeni bilgi veren 25–30 vurucu nesne, 82 tekrarcı nesneden 5 kat daha iyi hikâye anlatır.
- **Günlük'te tek bir "Zaman Çizelgesi / Bildiklerim" sayfası aç:** 3 sekme (`Günlük / Notlar / İzler`) yerine tek kronolojik hikâye özeti (`1921 → 1927 → 1995 → Şimdi`) + tek `İpuçları` + tek `Harita`.

---

## 7. Acımasız Sadeleştirme Reçetesi (Net Öneriler)

### Asla Dokunulmayacak Çekirdek Ruh (4 Madde)
1. **Gotik piksel sanatı, kızıl çiçek/tutulma paleti ve Göz Açma İntrosu:** Oyunun görsel kimliği (`01`, `04`, `25`, `31`, `32`, `37`) gerçekten çarpıcı ve profesyonel.
2. **"Kendi cesedinle bulmaca çöz" çekirdek mekaniği:** Ağırlık plakasına beden bırakmak, uçuruma beden köprüsü kurmak, çiçekli cesetle sarmaşık yakmak / karanlığı aydınlatmak, lanet bulutunda cesetle kalkan oluşturmak — **bu oyunu eşsiz yapan şey budur!**
3. **Noroi & Shilda ilişkisi ve `ODA 31 · 1927 Gecesi` + Final Sekansı:** İkilinin soğukluktan güvene evrilen dinamiği ve X'in son ifşası güçlü bir duygusal omurga.
4. **Ruh Kesimi (`ODA 16`) & Gölge Atılması (`ODA 30`) güçlenme anları:** Oyuncuya net yeni hareket/kırıcı araç veren bu iki durak çok iyi hissettiriyor.

### En Yüksek Etkili İlk 10 Sadeleştirme Hamlesi

| Öncelik | Hamle | Somut Dosya / Oda / Mekanik | Beklenen Etki |
| :---: | :--- | :--- | :--- |
| **P0** | **1. İlk 3 odayı temizle & ilk ölümü doğal öğret** | `awakening.tscn`, `awakening_balcony.tscn`, `awakening_crypt.tscn`, `blood_thorn.gd` | `ODA 01`de `S.'nin Odası` kilidi ve `Sessiz Mühür`ü kaldır; ilk ölüm için zoraki "dikene 2 kez bas" yerine kırılan zemin/tek açık ders kur. `ODA 02`yi 9→3, `ODA 02A`yı 12→5 nesneye indir. |
| **P0** | **2. "Yankı" ve "Mühür" adlarını ayır** | `interact_glow.gd`, `echo_altar.gd`, `echo_switch.gd`, `memory_seal_point.gd`, `code_seal_base.gd` | Hikâye anısı = **"Anı İzi"**; 8 sn ikiz kaydı = **"Zaman İkizi Sunağı"**; şifreli kapı = **"Şifreli Kilit"**; mor kılıç bariyeri = **"Ruh Bağı"**; kayıt sunağı = kaldır veya **"Kayıt Taşı"** yap. |
| **P0** | **3. 7 kopyala-yapıştır yan odayı ve 6 `Yankı Sınavı`nı kes** | `05A`, `07A`, `10A`, `15A`, `20A`, `29A`, `35A` + `echo_trial.gd` | **~80 gereksiz etkileşim** ve tüm fabrika tekrarı tek hamlede yok olur; tempo ve kalite anında ikiye katlanır. |
| **P0** | **4. `InteractGlow` renk/öncelik hiyerarşisi + Polaroid spam'ini bitir** | `interact_glow.gd`, `lore_point.gd`, `nook_record.gd` | Zorunlu bulmaca nesneleri belirgin **altın/krem**, opsiyonel lore sadece çok yaklaşınca soluk fildişi parlasın. `photograph.png` siyah çerçeve spam'i yerine odaya uygun prop veya direkt kaldırım. |
| **P1** | **5. Gereksiz yan sistemleri buda (`Nook`, `CrackedMirror`, `MemoryShrine`, `SoulManager`)** | `nook_record.gd` (16), `cracked_mirror.gd` (5), `memory_shrine.gd` (15), `soul_manager.gd` (9 düşman) | Harita zaten hızlı seyahat yapıyor → `Çatlak Ayna` silinsin. 16 `Nook` + 15 `Kırık Anı` kitabı silinsin (en iyi 5 hikâye notu ana odalardaki 1'er temiz objeye taşınsın). `Ruhlar 0/9` sayacı kaldırılsın. |
| **P1** | **6. En boğucu 4 ana odayı ferahlat (`ODA 10, 11, 18, 26`)** | `decay_garden`, `library_hall`, `experiment_cells`, `mirrors_dual` | `ODA 18` 23→9 düğüme, `ODA 11` 13→5'e, `ODA 10` 13→5'e insin. `ODA 26`daki "ters yankı + gizli Yansıma Kolu" düzeltilip sade tek ters-ikiz plakasına insin. |
| **P1** | **7. `ODA 04` zorunlu yan-oda backtracking'ini düzelt** | `awakening_balcony`, `awakening_crypt`, `awakening_seal` | `ODA 01 → 02 (Balkon) → 03 (Mahzen) → 04 (Geçit) → 05 (Mühür)` tek düz hat olsun; `7-2-5` için geri dönüp çıkmaz odaya girme zorunluluğu kalksın. |
| **P1** | **8. İpucu sistemini görünür yap & bozuk ölüm sayacını düzelt** | `hud_controller.gd`, `puzzle_manager.gd:229` | HUD'da (veya Günlük'ün en üstünde) açık bir **"İpucu"** düğmesi olsun; `_on_death_started` yalnız `_live` bulmacaları değil aktif odadaki sıradaki çözülmemiş bulmacayı saysın. |
| **P1** | **9. Mobil kontrol keşfedilebilirliğini düzelt** | `hud_controller.gd`, `mobile_input_manager.gd` | Mobil ilk açılışta (ve yetenek kazanıldığında) 1 kez kısa görsel gösterge çıksın: *"Nesneye dokun = İncele · Sağda kaydır = Atıl · Kılıca basılı tut = Ruh Kesimi"*; ya da isteğe bağlı küçük `Atıl` düğmesi seçeneği sunulsun. |
| **P2** | **10. Günlük UI'ını 5 sekmeden 3 sekmeye indir** | `journal_ui.gd`, `journal_map.gd` | `Günlük + Notlar + İzler` birleşip tek **"Hikâye & İpucu"** sekmesi olsun; yanına **"Harita"** ve **"Menü"**. Haritadaki 6 sayaç → sadece **"Keşif X/Y Oda · Mühür X/2"** kalsın. |

### Hedef Bütçe Önerisi

| Kalem | Mevcut Durum | Önerilen Hedef Bütçe |
| :--- | :---: | :---: |
| **Toplam Oda Sayısı** | 47 oda (37 ana + 10 yan) | **30–32 oda** (28–30 sıkı ana yol + en fazla 2–3 gerçekten benzersiz opsiyonel oda: `06A Kemik Mahzeni`, `01A S.'nin Odası`) |
| **Toplam Etkileşim (kapılar hariç)** | **308 nesne** (+94 kapı = 402) | **110–130 nesne** (yaklaşık **%60 budama**) |
| **Oda Başına Maksimum Etkileşim** | 12–14 nesne (960px'te!) | **Ana odada en fazla 4–5 nesne**; **sıfır doğuş çakışması** (oyuncu doğduğu karede asla 2'li seçici açılmamalı) |
| **Çekirdek Mekanik Sayısı** | 15+ (yankı/mühür/vana/sınav/ruh/nook vb.) | **5 net çekirdek mekanik:** (1) Ceset (ağırlık/köprü/çiçek/kalkan), (2) Zaman İkizi (düz kayıt — aynalı kol ve `path_mimic` yok), (3) Ruh Kesimi, (4) Gölge Atılması, (5) Basit Kod/Sıra bulmacaları |
| **Toplanabilir Sayaç Sayısı** | 6 ayrı sayaç (`Kanıt`, `Kısayol`, `Kayıt 0/8`, `Sınav 0/6`, `Anı 0/5`, `Ruh 0/9`, `Mühür 0/2`) | **1 ana sayaç:** `Mühür Parçası 0/2` (+ opsiyonel `Keşif X/32 Oda`) |

### İlk 15 Dakikanın Önerilen Yeni Onboarding Akışı (1 Oda = 1 Ders)
- **Dakika 0–2 (`ODA 01 · Uyanış`, 3 nesne):** Göz açma → `Cep Saati` (hikâye kancası) → `Taş + Plaka` (fiziksel ağırlık dersi) → Sağ kapı açılır. **Henüz ölüm yok, kilitli yan kapı yok, Sessiz Mühür yok!**
- **Dakika 2–5 (`ODA 02 · Kırık Geçit`, 3 nesne):** Zemin kırılır / ilk ölüm doğal olarak yaşanır → Noroi geri uyanır ve **kendi cesedini görür** → *"Bedenim hâlâ orada!"* → Cesedini/ikinci ağırlığı kullanarak geçidi açar. (Oyunun tüm ruhu 5. dakikada tek seferde ve unutulmaz şekilde öğrenilir!)
- **Dakika 5–9 (`ODA 03 · Gözlem Balkonu & Mahzen`, 4 nesne):** Cesetle uçurum köprüsü kurma + dürbünden dışarısının olmadığını görme + ilk Shilda fısıltısı (`7-2-5` gibi 3 odaya dağılmış geri-dönüş olmadan, tek odada çözülen ilk kısa şifre/sayfa).
- **Dakika 9–13 (`ODA 04 · Nöbet Odası`, 2 nesne):** Shilda ile yüz yüze ilk sahne (etrafında Kırık Anı kitabı ve yan kapı kalabalığı olmadan!) + izini takip edip Bahçe'ye geçiş.
- **Dakika 13–15 (`ODA 05 · Sarmaşık Yolu`, 3 nesne):** Çiçek + ceset birleşimi ile sarmaşığı yakma → Oyuncu 15. dakikada *"Vay be, bu oyun gerçekten zekice ve akıcıymış!"* diyerek 2. Bölge'ye kilitlenir.
