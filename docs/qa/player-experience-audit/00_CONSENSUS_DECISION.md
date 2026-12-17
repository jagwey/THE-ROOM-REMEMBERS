# THE ROOM REMEMBERS — 3 Ajanlı Kör Oyuncu Deneyimi Ortak Karar & Sadeleştirme Raporu

- **Tarih & Sürüm:** 2026-12-16 · `v1.21.2` (`fa46ba5`)
- **Kaynak Raporlar (bağımsız, kör, 47/47 oda + Final + canlı ekran görüntüleri):**
  - [01_playtest_carbon.md](01_playtest_carbon.md) — `antigravity_3` / `gemini-4-carbon` (Codex kullanım limitine takılan Astra 6.3'ün `/tmp/trr_playtest_astra` ham canlı verileri korunarak kayıpsız devir)
  - [02_playtest_neon.md](02_playtest_neon.md) — `antigravity_3` / `gemini-4-neon`
  - [03_playtest_opus.md](03_playtest_opus.md) — `claudeAgent` / `claude-opus-5-5`

---

## 1. Üç Ajanın Ortak Puan Tablosu (10 Üzerinden)

| Değerlendirme Ekseni | Carbon (+Astra) | Neon | Opus 5.5 | Ortak Ortalama |
|---|:---:|:---:|:---:|:---:|
| **Genel Anlaşılırlık** | 4.0 | 3.5 | 3.0 | **3.5 / 10** |
| **İlk 10 Dakika (Onboarding)** | 3.0 | 3.0 | 3.0 | **3.0 / 10** |
| **Etkileşim Yoğunluğu** | 2.0 | 2.5 | 2.0 | **2.2 / 10** |
| **Mekanik Tutarlılığı** | 5.0 | 4.0 | 4.0 | **4.3 / 10** |
| **Hikâye Akışı** | 6.0 | 5.0 | 5.0 | **5.3 / 10** |
| **Mobil & Görsel Temizlik** | 4.0 | 4.5 | 5.0 | **4.5 / 10** |

### Tek Cümlede Ortak Teşhis
Oyunun kalbi (**"ölünce bedenin odada kalır ve bulmaca aracın olur" + Shilda ilişkisi + gotik piksel sanat + X finali**) çok güçlü; ancak üzerine yığılmış **402 etkileşim hedefi**, aynı parlayan **394 hale**, **7–10 farklı mekaniğe yapıştırılmış "Yankı" adı**, **6–7 ayrı koleksiyon sayacı** ve **ilk 10 dakikada 16–21 kavram** yüzünden oyuncu *zor* değil **boğucu derecede gürültülü** bir deneyim yaşıyor.

---

## 2. 3/3 Oybirliğiyle Doğrulanmış Kök Sorunlar & Canlı Hatalar

### A. Tasarım ve Kalabalık Sorunları (3/3 Oybirliği)
1. **Etkileşim Seli & "Anahtar Paranoyası":** 47 odada toplam **402 `on_interact` düğümü** (**308 nesne + 94 kapı**). 82 `lore_point` ile zorunlu bulmaca parçaları aynı `InteractGlow` halesiyle parlıyor; `photograph.png` polaroid çerçevesi her tür nesne için tekrarlanıyor. Dar 960 px odalarda nesneler 40–70 px arayla dizildiği için oynanışta **151 kez** alt ekranda çoklu seçim listesi (`▸ E · ...`) açılıyor.
2. **Terminoloji & Mekanik Enflasyonu:**
   - **"Yankı"** kelimesi **7–10 ayrı mekaniğe** verilmiş (`EchoAltar/Twin`, ters aynalı `EchoAltar + MirrorLever`, `EchoSwitch` plaka/kol, 60–90 sn zamanlı `EchoTrial`, `EchoPoint`, `EchoInteractable`, `Yankı Nişi`, `Anı Yankısı`, `ObservationEcho` silüeti, `PathMimic` soluk halkaları).
   - **"Mühür"** kelimesi **7 farklı sisteme** yapıştırılmış (`Sessiz Mühür`, `Laneti Mühürle %`, `Anı Mührü` şifre, `Ruh Mührü` mor bariyer, `1./2. Mühür Parçası`, `Mühürlü Kapı`, `Çekirdek Mührü`).
   - **6–7 paralel koleksiyon sayacı** (`Kayıt 0/8 [16 düğüm]`, `Sınav 0/6`, `Anı 0/5 [15 kitap]`, `Ruhlar 0/9`, `Kanıt`, `Kısayol`, `Mühür 0/2`, `Lanet %`) + **5 sekmeli Günlük** + Harita zaten hızlı seyahat yaparken 5 gereksiz **`Çatlak Ayna`** prop'u.
3. **İlk 10 Dakika Onboarding Şoku:**
   - Başlık ekranı *"plakaya bas, ilerle"* diyor ama ilk odadaki plaka canlı oyuncuyu reddediyor; `Kan Dikeni` ise *"Dokunmak tehlikeli"* diyerek oyuncuyu ilk ölüm mekaniğinden vazgeçiriyor.
   - `ODA 01`'de oyunun sonuna kadar kilitli `S.'nin Odası` kapısı ve kırmızı parlayan `Sessiz Mühür` var.
   - `ODA 02`'de (2. oda!) 11 etkileşim + doğuşta 2'li seçici + çift dürbün tuzağı (`Telescope` vs `Yankı`) bulunuyor.
   - `ODA 02A` ("YAN" harfli oda!) 14 etkileşim içeriyor ve **ana yolun `ODA 04` kapı şifresini (`7-2-5`)** gizlice zorunlu tutuyor; oyuncu henüz `04`'ü görmeden HUD *"Mühürlü Eşik'e dön"* diyor.
4. **Şablon (Fabrika) Yan Odalar (`05A, 10A, 15A, 20A, 29A, 35A`):** Üç ajan da bunların kopyala-yapıştır olduğunu, erken bölgelerde öğretilmemiş `Yankı Sunağı` + 75 sn arcade `Yankı Sınavı` + 4'lü eşzamanlı canlı kilit (`require_live`) dayattığını ve **7 yan odanın 6'sında kapı girişinde `Kan Dikeni` (intihar) ile `Eski Fotoğraf`'ın çakıştığını** doğruladı.
5. **Hikâye Dağınıklığı:** Ana iskelet (1927/1995, Denek 14 = Noroi, S. = Shilda, Kurucu X) güçlü; ancak ilk yarı aşırı soyut/tekrarcı aforizmalar arasında geçiyor, kritik ifşalar (`Denek 14` = `18` C hücresi, `Nisan 1927` = `15A`, S.'nin hayatı = 15 kitap + `01A`) gürültüye/yan odalara gömülü ve yırtık fotoğraftaki kişinin kimliği havada kalıyor.

### B. Oynanışta Yakalanan Somut Kod/UX Hataları (Tasarım Tercihi Değil — Kesin Düzeltilmeli)
1. **`ODA 04` HUD–Günlük Çelişkisi:** HUD *"mühür üç hane ister"* derken Günlük `"Bu oda"` ipucu *"Kapı bir beden ağırlığı istiyor"* diyerek oyuncuyu boşuna iki kez öldürtüyor.
2. **`ODA 12` HUD–Günlük Çelişkisi:** HUD *"rakamları gir"* derken Günlük *"üç tanık aynı anda mührün yanında"* diyor (üstelik `Yankı Sunağı` henüz resmi olarak öğretilmeden!).
3. **Kırık 3. Kademe İpucu Sayacı (`scripts/autoload/puzzle_manager.gd:229`):** `_on_death_started()` yalnız `_live` (aktif plaka) bulmacalarının ölüm sayacını artırıyor; plakasız bulmacalarda 3. kademe çözüm ipucu asla açılmıyor ve ipucu sistemi HUD'da gizli.
4. **5 Eksik Nesne Etiketi (`İncele / konuş`):** `ODA 15, 17, 19 (×2), 33`'te özel etiket tanımlanmadığı için ham yedek metin görünüyor.
5. **Mobil Gizli Kontroller:** Mobil modda kontrol şeridi gizli; `Atıl` butonu yok (sağ yarıda kaydırma), `Ruh Kesimi` göstergesi yok (kılıcı 350 ms basılı tutma), nesneye dokunmada çakışan `Kan Dikeni` ölüm riski var.
6. **Gizli Final Koşulu (`ending_manager.gd`):** `together` vs `apart` sonu oyuncuya hiç gösterilmeyen iki bayrağa (`truth` + `trust`) bağlı; Shilda'ya yanlışlıkla kılıç vurmak güveni sessizce sıfırlıyor.

---

## 3. Dokunulmaz Çekirdek Ruh (3/3 Oybirliği — ASLA BOZMA)
1. **Kalıcı Fiziksel Ceset Mekaniği:** Ağırlık, basamak, köprü, çiçekli fener ve lanet kalkanı — oyunun imzası.
2. **Noroi & Shilda İlişkisi:** Çiçek bırakma, palto, sera silüeti, camdaki ölüm çentikleri, `ODA 31 · 1927 Gecesi`.
3. **Gotik Piksel Sanat, Müzik, Göz Açma İntrosu ve `512×512` Portreler.**
4. **`Ruh Kesimi` (`ODA 16`) ve `Gölge Atılması` (`ODA 30`) güçlenme anları.**
5. **`FinalSequence` (*Bölüm I Sonu*):** Shilda'nın insanlaşması, Kurucu X'in soğukkanlı itirafı, `BOYUT 01–04` ve kıymığın sökülmesi.

---

## 4. Ajanlar Arası Ayrılıklar & Eleştirel Ortak Değerlendirmesi
Üç rapor aynı kök teşhiste birleşse de kesim sertliğinde 3 önemli ayrım var:

1. **Oda Sayısı — 24 mü (Opus) yoksa 30–34 mü (Carbon & Neon)?**
   - *Opus'un riski:* 47'den 24 odaya inmek 23 odayı silmek/birleştirmek demek; bu hem Aynalar Bölgesi'ni (Zone 5) fazlasıyla boşaltır hem de mevcut `SaveManager` + 80 headless audit testinde yüksek kırılma riski doğurur.
   - *Öneri:* Önce 3/3 oybirliğiyle "fabrika şişkinliği" ilan edilen **6–7 yan odayı (`05A, 10A, 15A, 20A, 29A, 35A` + isteğe bağlı `07A`)** kesip ana yol odalarını ferahlatarak **~32–38 temiz oda** bandında kalmak en dengeli oran.
2. **İlk Ölüm Nerede Öğretilmeli (`ODA 01` vs `ODA 02`)?**
   - Carbon `ODA 01`'de tek diken + tek plaka önerirken, Neon ve Opus `ODA 01`'de intihar istemeyi erken buluyor.
   - *Öneri:* `ODA 01`'de oyuncu hareket + Saat (`03:14`) + ilk ölüm dersini **korkutucu "tehlikeli, uzak dur" uyarısı olmadan** (veya `ODA 01` hareket/saat → `ODA 02` ilk doğal ölüm ve *"Bedenin hâlâ yerde!"* keşfiyle) yaşamalı.
3. **Kodlar, Kadranlar ve Dövüş Tamamen Atılsın mı?**
   - Carbon tüm tuş takımı ve 12'lik kadranları kesmeyi önerirken, Neon & Opus `ODA 03` (`3-1-4`) ve `ODA 13` (1927/1995/03:14 kadranları) bulmacalarını beğeniyor; asıl düşmanın **odalar arası geri-dönüş şifre avı** olduğunu söylüyor.
   - *Öneri:* `03` ve `13`'ü koru (kadranlara `◀/▶` ekle), **odalar arası zorunlu kod geri-dönüşlerini** (`02A→04`, `18+19→21`, `08→10`) tamamen kaldır. `Ruhlar 0/9` sayacını ve rastgele `SoulEnemy` kalabalığını temizle; kılıcı bağ kesme (`Ruh Kesimi`) ve final anına odakla.

---

## 5. Karar İçin 3 Somut Uygulama Paketi

| Paket | Kapsam | Oda & Nesne Hedefi | Risk / Efor |
|---|---|---|---|
| **Paket A — Hızlı Ferahlatma (P0)** | Yalnızca gürültü/parlama ayrımı, "Yankı/Mühür" yeniden adlandırma, 6 canlı kod/UI hatasının (ODA 04/12 çelişkisi, kırık 3. ipucu, `İncele / konuş`, mobil Atıl butonu, gizli final bayrağı) düzeltilmesi, ilk 5 oda onboarding temizliği, min. 140 px aralık (`_chooser` = 0). | 47 oda korunur, ~308 → ~170 nesne | Düşük risk, 1 hızlı sprint |
| **Paket B — Dengeli Sadeleştirme *(ÖNERİLEN)*** | **Paket A +** 6 fabrika yan odasını (`05A, 10A, 15A, 20A, 29A, 35A`) ve `EchoTrial`, `CrackedMirror`, `Nook` (16 düğüm), `MemoryShrine` (15 kitap → 5 tekil S. Günlüğü), `Ruhlar 0/9`, `Sessiz Mühür` (12 küre) katmanlarını kes; `82 lore` → ~28 vurucu kayıt; tek anlamlı `Yankı Sunağı` (ilk kez `ODA 20`'de); Günlük 5 → 3 sekme (zaman çizelgeli); 3 büyük ifşa temiz sinematik sahne; `01A` huzurlu ödül odası. | **~32–38 oda**, ~308 → **~100–115 nesne** (oda başı ≤4), 8 → 2 sayaç | Orta risk, kontrollü 2–3 dalga + tam audit güncellemesi |
| **Paket C — Radikal Minimalist Yeniden Kesim** | **Paket B +** ana yoldan ~10–13 odanın daha birleştirilip/kesilmesi (`14+15+17`, `18+19`, `23+34`, `25, 26, 27+29, 33, 06A, 07A, 01A`) ve tüm dövüşün silinmesi. | **~24 oda**, ≤90 nesne | Yüksek risk / kapsamlı sahne & test yeniden yazımı |
