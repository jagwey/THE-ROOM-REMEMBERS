# 03 — Oyuncu Deneyimi Playtest Raporu (Opus · kör test)

> **Test eden:** Opus 5.5 (alt ajan), "ilk kez oynayan, sabırsız oyuncu" rolünde
> **Sürüm:** v1.21.2 (`fa46ba5`)
> **Kapsam:** Başlık → göz açılış introsu → 6 bölge / **47 oda (37 ana + 10 yan)** → `final_sequence` → "BÖLÜM I SONU"
> **Kör test beyanı:** Bu rapor yazılana kadar `docs/specs/*`, `docs/qa/*` (diğer raporlar), `docs/reference/*` ve `PROGRESS.md` **okunmadı**. Hikâye özeti yalnızca oyun içinde görünen metinden çıkarıldı.
> **Yöntem:** (1) Headless Godot oynanışı (`/tmp/trr_playtest_opus/playthrough.gd`): 47 odanın her birine girildi. Her etkileşilebilir nesnede `on_interact` çağrıldı, bütün diyaloglar okundu, bulmacalar çözüldü, kapı koşulları kaydedildi. Çıktı `playthrough.json` (48 kayıt) ve `story.txt` (36 KB oyun metni). (2) 14 odanın gerçek render ekran görüntüleri incelendi (HUD, etiketler, banner, mobil butonlar). (3) UI ve finalin oyuncu tarafında gördüğü kısımları için `hud_controller.gd`, `journal_ui.gd`, `final_sequence.gd` ve `ending_manager.gd` okundu.
> **Sınırlama:** Platform hissi, zamanlama ve dövüş "el hissi" gerçek dokunmatikle ölçülmedi. Sayılar sahnedeki node envanterinden geliyor. "Zorunlu" ile "lore/opsiyonel" ayrımı tür ve etikete göre yapılmış bir sezgisel sınıflandırma, ±1 sapabilir.

---

## 1. Yönetici Özeti

| Eksen | Puan /10 | Tek cümle |
|---|---:|---|
| **Anlaşılırlık** | **3** | Neyin zorunlu, neyin süs olduğunu oyun hiçbir zaman net ayırmıyor. |
| **İlk 10 Dakika** | **3** | İlk 5 odada 11+ yeni kavram geliyor, oyuncuya ise yalnızca "E'ye bas" öğretiliyor. |
| **Etkileşim Yoğunluğu** | **2** | 308 etkileşilebilir nesne ve 94 kapı var, yani ~402 "E" hedefi. Oda başına ortalama 6,6 nesne düşüyor, en yoğun odada 13. |
| **Mekanik Tutarlılığı** | **4** | Ceset/ölüm çekirdeği tutarlı. "Yankı" adı ise 7 farklı mekaniğe verilmiş. |
| **Hikâye Akışı** | **5** | Ana fikir güçlü (deney, Denek 14, S. = Shilda, Kurucu), fakat 80+ kırık kayda dağılmış. |
| **Mobil / Görsel Temizlik** | **5** | Sanat ve atmosfer çok iyi. Ekranda 4 katman metin üst üste biniyor, her şey aynı renkte parlıyor ve 6 dokunmatik buton var. |

### Neden oyuncu "bi skm anlamadım" diyor?

Oyunun çekirdeği tek cümlelik ve güçlü bir fikir: **"Öl, cesedin odada kalsın, cesedini alet olarak kullan."** Bu fikir 47 odanın içinde kayboluyor, çünkü her oda oyuncuya aynı anda üç ayrı iş yüklüyor:

- Çekirdek bulmaca (ceset, ağırlık, kod).
- Paralel bir koleksiyon görevi. Dört ayrı sistem var: 16 Kayıt/nook, 9 Parçalanmış Ruh, 6 Yankı Sınavı, 5 set Kırık Anı Parçası. Bunlara 12 Mühür Noktası ve 31 Kan Dikeni ekleniyor.
- Bir ya da iki lore notu.

Bu üç katmanın hepsi **aynı altın halo ile parlıyor**, hepsi aynı **"E"** tuşuyla açılıyor ve hepsi aynı alt-ekran istemini gösteriyor. Oyuncu hangisinin ilerlemek için şart olduğunu ayırt edemiyor. Bu yüzden ya hepsine basıyor (yoruluyor) ya da hiçbirine basmıyor (takılıyor).

Üstüne "Yankı" kelimesi en az 7 ayrı mekaniğin adı olarak kullanılıyor: sunak, sınav, ikiz, şalter, nokta, gözlem, yol taklidi. Böylece oyuncunun zihninde tek bir "yankı" kuralı oluşmuyor.

Hikâye ise sırları gizlemek yerine **parçalara bölüyor**. 1921, 1927 ve 1995 tarihleri; "S.", "X", "Arşivci", "Kayıt", "???" ve "Yankı" konuşmacıları ayrı ayrı onlarca nota dağılmış. Oyuncu ipi tutamıyor.

Sonuç: oyuncu *zor* bir oyun değil, **gürültülü** bir oyun oynuyor.

---

## 2. İlk 10 Dakika & Onboarding Şoku

### Kronolojik akış (oyuncu gözünden)

| Dk | Ne oluyor | Oyuncunun kafasından geçen |
|---|---|---|
| 0:00 | Başlık ekranı, ardından göz açılış introsu. 03:14, 17 Haziran 1927, donmuş tesis. | "Atmosfer güzel." |
| 0:40 | **ODA 01 — Uyanış.** Ekranın ortasında büyük bölge banner'ı. Hedef satırı. 6 nesne parlıyor: cep saati, 2 lore, **Lanet İzi** (kan dikeni), **Laneti Mühürle (%)**, ağırlık taşı. Alt satırda "WASD yürü · Z saldır · X atıl · E etkileş · I günlüğü aç". Odada bir de **kilitli S-oda kapısı** var: 8 kayıt ve henüz kazanılmamış shadow_dash yeteneği istiyor. | "Lanet ne? Mühür ne? Yüzde ne? Bu kapı neden açılmıyor?" |
| ~2:00 | İlk ölüm, yatakta yeniden doğuş, ceset odada kalıyor, ceset plakaya basıyor. | "Aaa, bu güzel!" Oyunun en iyi anı burası. |
| ~3:00 | **ODA 02 — Balkon.** 9 nesne var, hiçbiri zorunlu değil: 3 lore, yankı noktası, 2 diken, 2 kayıt, **çatlak ayna** ("Kırık aynalar birbirine bağlı"). 25 satır diyalog. | "Burada ne yapmam lazım? Hiçbir şey mi?" |
| ~5:00 | **ODA 02A — Kripta (yan oda).** 12 nesne. Sayfalar ve yatak. **ODA 04'ün mühür kodunun bir hanesi burada.** | Yan oda aslında zorunlu, ama oyuncu bunu bilmiyor. |
| ~6:00 | **ODA 03 — Geçit.** 3 halka 3-1-4. Net ve keyifli. | "Tamam, bunu anladım." |
| ~7:00 | **ODA 04 — Mühür.** 3 haneli kod isteniyor. Haneler balkonda ve kriptada. | **İLK RAGE-QUIT NOKTASI.** Kriptaya girmeyen oyuncu geri dönmek zorunda. |
| ~8:30 | **ODA 05 — Nöbet.** 2 lore ve 3 "Kırık Anı Parçası · oku I/II/III". Çakışan nesnelerde seçici liste açılıyor. | "Anı parçası ne? Toplamam mı lazım? Kaç tane var?" |
| ~9:30 | **ODA 05A — Çan odası (yan).** Ceset, yankı ve "dur" çanları. **Yankı Sınavı** burada. | "Yankı ne? Sınav ne? Neden şimdi?" **İKİNCİ RAGE-QUIT NOKTASI.** |
| ~10+ | Bölge 2 (Çürüme Bahçesi): sarmaşık, ağırlık, sera 7-2-9, Shilda duvarı, lanet bulutu. | Çürüme'nin sonunda oyuncu 20+ kavram görmüş oluyor. |

### Bölge 1 sonuna kadar tanıtılan yeni kavramlar (sayım)

1. Ölüm ve yatakta doğuş
2. Ceset kalıcı (alet)
3. Ağırlık taşı / plaka
4. Cep saati (zaman 03:14)
5. Lore noktası (okuma)
6. Kan Dikeni / "Lanet İzi"
7. Lanet yüzdesi / "Laneti Mühürle (%)"
8. Sessiz Mühür noktası (aynı sistem, farklı ad)
9. Kayıt / nook (8 tane S-oda kapısı için)
10. Yankı Noktası
11. Çatlak ayna (hızlı yolculuk)
12. Sayfa toplama
13. Halka sırası
14. 3 haneli mühür kodu (oda dışı ipucu)
15. Kırık Anı Parçası (5 set × 3)
16. Yankı Sınavı
17. Çan tipi (ceset/yankı/dur)
18. Günlük (3 sekme: Günlük / Notlar / İzler)
19. Harita ve hızlı yolculuk
20. Ruhlar sayacı (HUD'da "Ruhlar 0/2 (0/9)")
21. Ulaşılamaz kapı (S-oda: 8 kayıt + shadow_dash)

**Yaklaşık 21 kavram, ~10 dakikada.** Sağlıklı bir hedef ilk 10 dakikada **4–5** kavramdır.

### Rage-quit noktaları

1. **ODA 04 mühür kodu**, ipucu yan odada (kripta). İlk geri dönüş zorunluluğu oyunun 7. dakikasına denk geliyor.
2. **ODA 05 / 05A:** "Kırık Anı" ve "Yankı Sınavı" açıklanmadan geliyor. Seçici liste ("oku II / oku I") ilk kez burada çıkıyor.
3. **ODA 01'deki S-oda kapısı.** Oyuncunun ilk gördüğü kapılardan biri oyun boyunca açılmıyor. "Bir şeyi kaçırdım" hissini en başta ekiyor.
4. **ODA 02 Balkon:** 9 parlak nesnenin **hiçbiri** zorunlu değil. Oyuncuya "parlayan her şeye bas" alışkanlığını öğretiyor, sonra bunu cezalandırıyor.

---

## 3. Bölge Bölge Oynanış Günlüğü & 47 Oda Tablosu

### Bölge özetleri

- **Bölge 1 · Uyanış (01–05, 02A, 05A, 01A):** Ceset/ölüm tanıtımı güzel. Çevresi lore, diken, mühür, kayıt ve anı parçasıyla dolu. Kod ipucu yan odada saklı.
- **Bölge 2 · Çürüme Bahçesi (06–10, 06A, 07A, 10A):** "Çiçek + ceset → sarmaşık" ve "cesedi ağırlık yap" oyunun en iyi bulmacaları. Sera ve bahçede 7-2-9 iki odaya bölünmüş. Shilda burada adlanıyor ve ilk kez saldırıyor ("mühür bana yaptırıyor"). Bu güçlü bir an, ama lanet bulutu sistemi açıklanmadan geliyor.
- **Bölge 3 · Hafıza Kütüphanesi (11–17, 15A):** Ekranda en kalabalık bölge (canavar, ayna, fotoğraf, Arşivci, kitap, kristal ve Ruhlar sayacı aynı karede). Yeni bir koleksiyon (9 Parçalanmış Ruh) ilk kez burada geliyor. Kadran 1927/1995/BUGÜN zekice. Arşiv kasası (13 nesne) oyunun en yoğun odası.
- **Bölge 4 · Kara Deney Mahzeni (18–24, 20A):** Hikâyenin kalbi. "Denek 14: Noroi" ve "S. = Shilda, 1927→1995, 68 yıl" ifşaları burada. Otorite kodu hücreler ve kabul odasından toplanıyor (geri dönüş zinciri). İkiz laboratuvarı yeni bir "beceri" tuşu getiriyor.
- **Bölge 5 · Aynalar Salonu (25–31, 29A):** Ters kontrol, ters yankı, yol taklidi, gerçek/sahte taş labirenti. **Mekanik enflasyonunun zirvesi.** Her oda yeni bir kural, hiçbiri sonra tekrar kullanılmıyor.
- **Bölge 6 · Hafıza Çekirdeği (32–37, 35A):** Ceset bulutu, Ruh Kesiği ile 3 bağ, sütun sırası (gerçek), taç yaprak sayma (güven), çekirdek. Final koşulu (birlikte/ayrı) **iki gizli bayrağa** bağlı ve bu bayraklar oyuncuya hiç gösterilmiyor.

### 47 oda tablosu

> Etkileşim = Zorunlu / Lore-Opsiyonel (kapılar hariç). Anlaşılırlık: 1 = kayıp, 5 = net.

| Kod | Oda | Ana/Yan | Etk. (Z / L-O) | Mekanikler | Anl. | Sürtünme / Neden karmaşık? | Öneri |
|---|---|---|---|---|---:|---|---|
| 01 | awakening | Ana | 6 (1 / 5) | ölüm-doğuş, ceset plakası, ağırlık taşı, saat | 3 | İlk odada lanet, mühür % ve diken birlikte. S-oda kapısı oyun sonuna kadar kilitli. | **SADELEŞTİR**: yalnız saat + ölüm + ceset plakası |
| 02 | awakening_balcony | Ana | 9 (0 / 9) | lore, yankı noktası, diken, kayıt, ayna | 2 | 9 parlak nesnenin hiçbiri zorunlu değil. 25 satır metin. | **SADELEŞTİR**: 1 lore + 1 ayna |
| 02A | awakening_crypt | Yan | 12 (3 / 9) | sayfalar, yatak, mühür hanesi | 2 | "Yan" oda ama mühür kodunun hanesi burada, yani gizli zorunlu. | **BİRLEŞTİR**: haneyi 04'e taşı, odayı tamamen opsiyonel yap |
| 03 | awakening_passage | Ana | 6 (4 / 2) | 3 halka sırası 3-1-4 | 4 | Net. | **KORU** |
| 04 | awakening_seal | Ana | 4 (2 / 2) | 3 haneli kod | 2 | İpucu 2 ayrı odada, biri yan oda. İlk geri dönüş. | **SADELEŞTİR**: ipucu aynı ya da önceki odada |
| 05 | awakening_vigil | Ana | 5 (0 / 5) | iz, 3 Kırık Anı | 3 | Anı parçası sistemi açıklamasız. Seçici liste çıkıyor. | **KES** anı parçaları |
| 05A | awakening_bellroom | Yan | 10 (5 / 5) | ceset/yankı/dur çanları, Yankı Sınavı | 2 | 2. bölümde 3 çan tipi ve sınav birden. | **SADELEŞTİR** (sınavı kes) |
| 06 | decay_vines | Ana | 7 (2 / 5) | çiçek + ceset → sarmaşık, anı parçaları | 3 | Bulmaca çok iyi, anı parçaları gürültü. | **KORU** bulmacayı, **KES** anıyı |
| 06A | decay_catacombs | Yan | 10 (2 / 8) | karanlık, kod mührü | 2 | Karanlıkta 8 lore. Yeni kod. | **KES** |
| 07 | decay_weight | Ana | 3 (2 / 1) | ceset = ağırlık | 4 | Temiz, çekirdeği öğretiyor. | **KORU** (model oda) |
| 07A | decay_cistern | Yan | 11 (6 / 5) | 3 vana, 3 sayfa | 2 | Vana yalnız bu bölgede. Sayfa toplama tekrarı. | **KES** |
| 08 | decay_greenhouse | Ana | 7 (0 / 7) | saksı kodu 7-2-9 | 3 | 27 satır metin. Kod 10'da kullanılıyor. | **SADELEŞTİR** (kodu 10'a koy) |
| 09 | decay_shilda_wall | Ana | 4 (0 / 4) | lanet bulutu, Shilda saldırısı | 3 | Güçlü sahne, ama bulut kuralı söylenmiyor. | **KORU** + tek satır kural |
| 10 | decay_garden | Ana | 10 (6 / 4) | çiçek 7-2-9, Shilda adlanır | 3 | 10 nesne. Kod önceki odada. | **KORU**, nesneleri ≤4 yap |
| 10A | decay_rootworks | Yan | 12 (7 / 5) | 3 plaka, vana, Yankı Sınavı | 2 | Yan odada 4 bulmaca. | **KES** |
| 11 | library_hall | Ana | 11 (3 / 8) | Arşivci, Kayıt A/B, 9 Ruh tanıtımı | 2 | En kalabalık kare. Yeni koleksiyon ve yeni konuşmacılar birden. | **SADELEŞTİR** |
| 12 | library_witness | Ana | 8 (6 / 2) | 3 yankı tanık, kod | 3 | Yankı yine başka bir anlamda. | **SADELEŞTİR** |
| 13 | library_clockroom | Ana | 10 (5 / 5) | kadran 1927/1995/BUGÜN, 3 Anı | 3 | Kadran zekice, anılar gürültü. | **KORU** kadranı, **KES** anıları |
| 14 | library_page | Ana | 1 (0 / 1) | sayfa sırası | 4 | Tek nesnelik oda. | **BİRLEŞTİR** (15 ile) |
| 15 | library_upper_stacks | Ana | 6 (3 / 3) | raf / kayıt | 3 | Geçiş odası. | **BİRLEŞTİR** (14 + 17 ile) |
| 15A | library_archive_vault | Yan | 13 (8 / 5) | kadran, yankı, Yankı Sınavı | 1 | Oyunun en yoğun odası. | **KES** |
| 16 | library_forbidden_wing | Ana | 7 (2 / 5) | 2 yetenek, Ruh Kesiği, mühür kıymığı 1 | 3 | Tek odada iki yetenek. Kapı kıymık istiyor. | **SADELEŞTİR**: tek yetenek |
| 17 | library_reading_cell | Ana | 5 (1 / 4) | okuma | 3 | Lore odası. | **BİRLEŞTİR** |
| 18 | experiment_cells | Ana | 12 (0 / 12) | 3 kayıt, kod 4-1-?, "Denek 14" | 3 | En önemli ifşa 12 nesnenin arasında kayboluyor. | **SADELEŞTİR**: ifşayı sahne yap |
| 19 | experiment_intake | Ana | 6 (4 / 2) | terazi, kodun son hanesi | 3 | Kod iki odaya bölünmüş. | **BİRLEŞTİR** (18 ile) |
| 20 | experiment_circuit | Ana | 6 (3 / 3) | Yankı Sunağı, 2 şalter, anılar | 2 | "Yankı · E: kaydet" jargonu. | **SADELEŞTİR** |
| 20A | experiment_twin_lab | Yan | 10 (5 / 5) | yankı ikizi, beceri tuşu | 1 | Yeni tuş, yeni kural, yalnız burada. | **KES** |
| 21 | experiment_authority | Ana | 2 (1 / 1) | otorite kodu, "S. = Shilda" | 3 | Kod 18 ve 19'dan, geri dönüş zinciri. İfşa güçlü. | **KORU** ifşayı, kodu yerinde ver |
| 22 | experiment_quarantine | Ana | 3 (0 / 3) | ceset kalkanı | 4 | Çekirdeğe sadık. | **KORU** |
| 23 | experiment_core_conduit | Ana | 2 (0 / 2) | damarları sırayla kes | 3 | Tek seferlik kural. | **BİRLEŞTİR** (34 ile) |
| 24 | experiment_observation | Ana | 7 (3 / 4) | projektör yankısı (gözlem) | 2 | Yankı ailesinin 5. üyesi. | **SADELEŞTİR / BİRLEŞTİR** |
| 25 | mirrors_reverse | Ana | 2 (0 / 2) | ters kontroller | 2 | Mobilde ters joystick sinir bozucu ve hiçbir şey öğretmiyor. | **KES** |
| 26 | mirrors_dual | Ana | 8 (4 / 4) | ters yankı | 1 | Yankı ailesinin 6. üyesi, kuralı belirsiz. | **KES** |
| 27 | mirrors_gallery | Ana | 4 (2 / 2) | 3 plaka | 3 | Plaka zaten bilinen bir mekanik. | **BİRLEŞTİR** |
| 28 | mirrors_unbroken | Ana | 2 (1 / 1) | yol taklidi | 2 | Yankı ailesinin 7. üyesi. | **KES / BİRLEŞTİR** |
| 29 | mirrors_labyrinth | Ana | 4 (0 / 4) | gerçek / sahte taş | 3 | Deneme-yanılma. | **SADELEŞTİR** |
| 29A | mirrors_inverse_hall | Yan | 8 (4 / 4) | ters salon | 1 | Ters kontrolün yan oda versiyonu. | **KES** |
| 30 | mirrors_shrine | Ana | 5 (2 / 3) | yetenek, mühür kıymığı 2 | 3 | İkinci kıymık, sistem tekrarı. | **SADELEŞTİR** |
| 31 | mirrors_1927 | Ana | 3 (1 / 2) | 1927 gecesini izle | 4 | Hikâye anı, net. | **KORU** |
| 32 | core_threshold | Ana | 5 (0 / 5) | cesetle bulutu geç | 3 | Çekirdek mekaniğin finali, iyi. | **KORU** |
| 33 | core_ascent | Ana | 4 (3 / 1) | tırmanış | 4 | Geçiş. | **BİRLEŞTİR** |
| 34 | core_seal_chamber | Ana | 3 (0 / 3) | Ruh Kesiği ile 3 bağ | 4 | Yeteneğin tek anlamlı kullanımı. | **KORU** |
| 35 | core_memory_vault | Ana | 6 (3 / 3) | sütun sırası, gerçek bayrağı | 3 | Final koşulu gizli. | **KORU**, bayrağı görünür yap |
| 35A | core_last_record | Yan | 10 (5 / 5) | 4 yetenek kontrolü | 1 | Bütün yetenekleri test eden bir sınav odası. | **KES** |
| 36 | core_bloom_garden | Ana | 6 (3 / 3) | taç yaprak say, "Uzlaş" = güven | 2 | Finali belirleyen seçim seçim gibi hissettirmiyor. | **SADELEŞTİR**: açık seçim ekranı |
| 37 | core | Ana | 2 (2 / 0) | yankı plakası, dalgalar, kristal | 3 | Final bulmacası, sade. | **KORU** |
| 01A | awakening_s_room | Yan | 11 (7 / 4) | 8 kayıt + 5 yıl sırası | 1 | Oyunun 1. odasında görülen kapı en sonda açılıyor. | **KES** (ya da Bölüm II'ye taşı) |

**Dağılım:** KORU 13 · SADELEŞTİR 15 · BİRLEŞTİR 8 · KES 11 (yan odaların 9'u KES).

### Oyuncuyu kaybettiren geri dönüş ve parça zincirleri

| Zincir | Parçalar | Sorun |
|---|---|---|
| Mühür kodu (04) | balkon (02) + **kripta (02A, yan)** | Yan oda gizlice zorunlu. |
| Çiçek kodu 7-2-9 | sera (08) → bahçe (10) | Kod bir odada, kullanımı diğerinde. |
| Otorite kodu (21) | hücreler (18) 4-1-? + kabul (19) | 3 oda arasında not tutma zorunluluğu. |
| Mühür kıymıkları | kıymık 1 (16) → kıymık 2 (30) | İki ayrı "kıymık" ve bir "çekirdek kıymığı" (finalde) var. Adlar çakışıyor. |
| S-oda (01A) | 8 Kayıt (16 nesne: 8 NookFrag + 8 NookRecord) + shadow_dash | 1. odada görülüyor, sonda açılıyor. |
| Final varyantı | güven (36) + gerçek (35). Shilda'ya vurursan güven sıfırlanıyor. | Hiç gösterilmeyen iki bayrak. |

---

## 4. "Çok Fazla Etkileşim Şeyi Var" Envanteri

### Türlere göre sayım (47 oda toplamı)

| Tür | Adet | Oyuncunun gördüğü etiket | Not |
|---|---:|---|---|
| lore_point | 82 | çeşitli "oku" | Oda başına ~1,7 |
| sequence_step | 59 | halka, sütun, **"Kırık Anı Parçası · oku"** (15) | Bulmaca adımı ile koleksiyon aynı tür |
| blood_thorn | 31 | "Lanet İzi" | |
| nook_record | 16 | Kayıt / parça | S-oda kapısı için |
| echo_altar | 13 | "Yankı Sunağı · E: kaydet" | |
| memory_seal_point | 12 | 9 "Sessiz Mühür" + 3 "Laneti Mühürle (x%)" | **Aynı sistem, iki ad** |
| echo_switch | 12 | yankı şalteri | |
| story_beat | 10 | | |
| ordered_relic | 9 | | |
| kadran | 7 | | |
| weight_stone | 6 | | |
| echo_trial | 6 | "Yankı Sınavı" | Her biri bir yan odada |
| valve | 6 | vana | |
| cracked_mirror | 5 | "Kırık aynalar birbirine bağlı" | Hızlı yolculuk |
| echo_interactable | 4 | | |
| npc_actor | 4 | | |
| ability_pickup | 4 | | |
| echo_point | 3 | | |
| flower_source | 3 | | |
| page_pickup | 3 | | |
| code_seal_base / evidence_card | 2 + 2 | | |
| tekil (saat, mühür, kol, sıfırlama kolu, güven, otorite mührü, çekirdek kristali…) | ~9 | | |
| **Toplam etkileşilebilir** | **308** | | |
| Kapılar ("[E] Geç") | 94 | | |
| **Toplam "E" hedefi** | **~402** | | |

**Paralel koleksiyon sistemleri:** 16 Kayıt · 9 Ruh · 6 Yankı Sınavı · 5×3 Anı Parçası · 12 Mühür Noktası · 31 Lanet İzi · 2 Mühür Kıymığı. Bu **7 ayrı "topla" listesi** demek. Günlükteki istatistik satırı bunların yalnızca üçünü gösteriyor ("Kayıtlar x/16 · Sınavlar x/6 · Anılar x/N"). Ruhlar ayrıca HUD'da gösteriliyor.

### En aşırı yüklü 10 oda ve budama önerisi

| # | Oda | Nesne | Budama |
|---:|---|---:|---|
| 1 | 15A archive_vault | 13 | Odayı kes. Kadranı 13'e kat. |
| 2 | 18 experiment_cells | 12 | 12 → 3: tek kayıt, ifşa sahnesi, kod. 19 ile birleştir. |
| 3 | 02A awakening_crypt | 12 | Haneyi 04'e taşı. Oda opsiyonel ve 4 nesne olsun. |
| 4 | 10A decay_rootworks | 12 | Kes. |
| 5 | 11 library_hall | 11 | Arşivci + 1 kayıt. Ruh tanıtımını kaldır. |
| 6 | 07A decay_cistern | 11 | Kes (vana sistemi de gitsin). |
| 7 | 01A awakening_s_room | 11 | Kes ya da Bölüm II'ye taşı. 01'deki kapıyı kaldır. |
| 8 | 10 decay_garden | 10 | 10 → 4: çiçek, kod, Shilda, kapı. |
| 9 | 13 library_clockroom | 10 | 3 Anı Parçasını kes. Kadranı bırak. |
| 10 | 05A / 06A / 20A / 35A (her biri 10) | 10 | Yan oda başına en fazla 1 ödül. 20A ve 35A'yı kes. |

### "Hepsi aynı parlıyor" psikolojisi

- **Tek görsel dil, üç anlam.** Zorunlu bulmaca parçası, lore notu ve koleksiyon aynı InteractGlow halosunu kullanıyor. Oyuncu beyni "parlıyor = önemli" diye öğreniyor. Balkonda (9 parlak, 0 zorunlu) bu öğrenme cezalandırılıyor. Sonraki odalarda oyuncu artık önemli olanı da görmezden geliyor. Bu **öğrenilmiş çaresizlik**.
- **Seçim yorgunluğu.** Ekranda aynı anda 4 katman metin var: oda başlığı, hedef satırı, havada yüzen etiketler ve alttaki "E · X" istemi (yüzen etiketi tekrarlıyor). Nesneler çakışınca bir de seçici liste açılıyor ("Kaydı dinle / Saat", "oku II / oku I"). Her oda girişinde ekranın ortasına yine büyük bölge banner'ı geliyor ve oyun alanını örtüyor.
- **Tamamlama baskısı.** "x/16", "0/9", "x/6" sayaçları oyuncuyu her nesneye basmaya zorluyor. Oyuncu bunların finale etkisini bilmiyor (Ruhlar yalnızca final metnindeki bir satırı değiştiriyor). "Kaçırırsam kötü son mu alırım?" kaygısı sürekli var.

---

## 5. Mekanik Enflasyonu & "Yankı vs."

### Sistem sistem değerlendirme

| Sistem | Ne yapıyor (oyuncu gözünden) | Hüküm |
|---|---|---|
| **Ölüm / Ceset** | Öl, ceset kalır. Ceset ağırlık, köprü, kalkan ve bulut geçişi oluyor. | **OYUNUN KALBİ. KORU ve büyüt.** 07, 06, 22 ve 32 en net odalar. |
| **Lanet (Lanet İzi / Mühür %)** | Dikenler ve mühür noktaları bir yüzde düşürüyor. Bulut ve Shilda saldırısıyla bağlantılı. | Neyi değiştirdiği belirsiz. "Sessiz Mühür" ile "Laneti Mühürle" aynı şey mi, belli değil. **Tek ada indir ya da kes.** |
| **Yankı Sunağı** (echo_altar, 13) | "E: kaydet": hareketini kaydedip tekrar oynatıyor (?) | Bir yankı mekaniği seçilecekse bu olsun: **"kaydet → yankı tekrar eder"**. |
| **Yankı Sınavı** (echo_trial, 6) | Yan odalarda bir sınav. | Koleksiyon gibi davranıyor. **KES.** |
| **Yankı İkizi** (20A) | Yeni "beceri" tuşu. | **KES.** 6. dokunmatik buton gereksiz. |
| **Yankı Şalteri** (12) | Yankının bastığı şalter. | Sunağın alt kuralı olarak **BİRLEŞTİR**. |
| **Yankı Noktası** (3) | Belirsiz. | **KES.** |
| **Gözlem Yankısı** (24) | Projektörün oynattığı geçmiş. | Hikâye sinematiğine **BİRLEŞTİR** (31 gibi). |
| **Yol Taklidi** (28) | Yolu takip et. | **KES.** |
| **Ters yankı / ters kontrol** (25, 26, 29A) | Kontroller ters. | Mobilde cezalandırıcı. **KES.** |
| **Ruh Kesiği / dövüş / Shilda kovalamaları** | Saldırı tuşu, bağ kesme, Shilda'ya vurma (güveni sıfırlıyor!) | Saldırı tuşu Shilda'ya vurmayı "yanlış" yapıyor ama bunu söylemiyor. Ruh Kesiği'ni **yalnız bağ kesme** aracı yap (34). Kovalamalar sahne olarak kalabilir. |
| **Bulmaca türleri** | halka, kod (×4), kadran, vana, ağırlık, plaka, sayfa sırası, sütun sırası, taç yaprak sayma, gerçek/sahte taş, damar sırası | 12+ tür. **6'ya indir:** ağırlık/plaka, ceset köprü/kalkan, sıra, kod (yalnızca aynı oda), kadran, yankı tekrarı. |
| **UI** | Günlük (3 sekme), Notlar, İzler, Harita ve hızlı yolculuk, aynalar, Ruh sayacı, hedef satırı, 3 kademeli ipucu (3. kademe yalnızca Günlük açılınca) | İpucunun 3. kademesinin Günlük açmaya bağlı olması saklı bir kural. **İpucunu HUD'a taşı, Günlüğü tek sekmeye indir.** |

### Gerçek çekirdek döngü (önerilen)

> **Gir → odaya bak → öl → cesedini konumla → cesetle (ve tek bir yankı kaydıyla) kapıyı aç → bir parça gerçeği öğren → çık.**

Bunun dışındaki her şey ya bu döngüye **hizmet edecek** ya da **kesilecek**.

### Birleştir / kes özeti

- **7 yankı varyantı → 1:** "Yankı Sunağı: hareketini kaydet, yankın tekrar etsin". Şalter bunun alt kuralı olur.
- **7 koleksiyon → 1:** Yalnızca **"Anılar"** kalsın, bölge başına 2–3 tane ve hepsi hikâye taşısın. Kayıt, Ruh, Sınav, Anı Parçası, Lanet İzi ve Mühür Noktası tek listede birleşsin ya da kesilsin.
- **Lanet sistemi:** Ya tek görünür bir göstergeye bağlanıp mekanik anlam kazansın, ya da tamamen hikâyeye (Shilda'nın mührü) indirilsin.
- **2 mühür kıymığı + 1 çekirdek kıymığı:** "kıymık" kelimesi tek nesneye ait olsun.

---

## 6. Kör Hikâye Anlaşılırlık Testi

### Oyuncu olarak anladığım hikâye (kör özet)

Noroi, 17 Haziran 1927 saat 03:14'te donmuş gibi duran bir tesiste uyanıyor. Ölünce yatakta yeniden doğuyor, cesetleri odada kalıyor ve bulmaca aracı oluyor. Onu bir gölge takip ediyor. Bahçede adı **Shilda** olarak beliriyor. Bazen koruyor, bazen saldırıyor ("mühür bana yaptırıyor"). Her yerde "S." imzalı notlar var. Sonunda bunların Shilda'ya ait olduğu anlaşılıyor: Kurucu'nun araştırma asistanı, 9 Mart 1927'de acil kapatma talebi **REDDEDİLMİŞ**, 68 yıldır burada hapis. Noroi ise **"Denek 14"**: 1995'te gönüllü diye kaydedilmiş, kaybettiği sesini geri almak için imza atmış ("Sesini kaybetmeyeceğim"). Tesisin amacı "Hafıza Çekirdeği / Ses Arşivi" deneyi ve Çekirdek anıları yiyor. Finalde imzası kazınmış **Kurucu (X)** canlı çıkıyor: "Bu bir deneydi. Sessizlik veriydi. Siz, sonuç." Noroi'nin göğsündeki Çekirdek kıymığını alıyor ("Diğer kapılar sizsiz açılmaz") ve gidiyor. Shilda ya Noroi'nin yanında yürüyor ya da öte yanda kalıyor. **BÖLÜM I SONU.**

> Değerlendirme: Ana iskelet **iyi ve anlaşılabilir**. Oyuncu ise bunu ancak **her lore'u okursa** kurabiliyor. Ben 82 lore noktasının ve 10 hikâye anının hepsini okudum. Sabırsız gerçek bir oyuncu bunların belki %20'sini okur, ve o durumda elinde "gölge kız, deney, kötü adam" kalır.

### İpin koptuğu noktalar

1. **Konuşmacılar:** "???", "Yankı", "Arşivci", "Kayıt", "Ses", "X", "S.", "Kurucu". Kimin kim olduğu ve kaç farklı kişi olduğu belirsiz. Günlükteki ad maskeleme ("gölge" → "Shilda") iyi bir fikir ama tek başına yetmiyor.
2. **Tarihler:** 1921, 1927 ve 1995 farklı notlara dağılmış. "Zaman donmuş mu, ben 1995'ten mi geldim, BUGÜN ne?" sorusu kadran odasına (13) kadar cevapsız kalıyor.
3. **Kritik ifşalar gürültüye gömülü:** "Denek 14: Noroi" 12 nesneli bir odada (18), "S. = Shilda" ise kod bulmacası olan bir odada (21) veriliyor. Bu ikisi oyunun en büyük iki anı ve **sinematik değil, okuma notu** olarak geçiyor.
4. **Final koşulu gizli:** Birlikte veya ayrı sonu, oyuncunun hiç görmediği iki bayrak belirliyor (35'te gerçek, 36'da güven). Shilda'ya bir kez vurmak güveni sıfırlıyor. "Ayrı" sonu alan oyuncu nedenini bilmiyor.
5. **Final soğuk açılış:** X'in kimliği ve motivasyonu final sahnesinde birkaç satırla geliyor. Domain ekranları (domain_01–04) "Bölüm II" vaadi gibi duruyor, Bölüm I'i kapatmıyor.

### Sadeleştirme önerileri (hikâye)

- **3 sahne = 3 ifşa:** (a) Bahçe: "Shilda" adı. (b) Hücreler: "Denek 14 = sen". (c) Otorite: "S. = Shilda, 68 yıl". Bunlar okunacak not değil, **zorunlu, kısa, portreli sahneler** olsun.
- **Konuşmacıları 4'e indir:** Noroi, Shilda, Kurucu (X) ve Kayıtlar (tek bir ses ve tek bir renk).
- **Tarih çizgisini Günlük'te tek sayfa yap:** 1921 kuruluş → 1927 kapatma reddi → 1995 Denek 14 → BUGÜN (03:14). Her yeni bilgi bu çizgide bir noktayı aydınlatsın.
- **Final seçimini açık yap:** 36'da "Uzlaş / Uzlaşma" seçim ekranı olsun. Gerçek bayrağı da 35'te sahne olarak gösterilsin.

---

## 7. Acımasız Sadeleştirme Reçetesi

### Dokunulmaz çekirdek (3–5)

1. **Ölüm → kalıcı ceset → cesedi alet olarak kullan** (ağırlık, köprü, kalkan, bulut). Oyunun kimliği bu.
2. **Shilda ilişkisi:** takip eden gölge, isim, mühür yüzünden saldırı, final seçimi.
3. **03:14 / donmuş tesis atmosferi** ve mevcut sanat ve müzik.
4. **Tek bir yankı mekaniği:** kaydet → yankın tekrar etsin.
5. **Denek 14 ve S. = Shilda ifşaları** ile Kurucu (X) finali.

### En kritik 10 hamle

| # | Öncelik | Hamle | Somut hedef |
|---:|---|---|---|
| 1 | **P0** | **Zorunlu ve lore için ayrı görsel dil.** Zorunlu nesneler sıcak/altın halo ve "E", lore nesneleri soluk mavi/beyaz, hale yok, yalnızca yakına gelince ikon. | InteractGlow (her `on_interact` node'una eklenen), `hud_controller.gd` istem satırı |
| 2 | **P0** | **Yan odadaki zorunlu ipuçlarını ana yola taşı.** Mühür hanesi 02A'dan 04'e. Otorite kodu tek odaya (18+19 birleşik). 7-2-9'un ipucu ve kullanımı aynı odada. | `awakening_crypt`, `awakening_seal`, `experiment_cells`/`intake`/`authority`, `decay_greenhouse`/`garden`, `PuzzleManager.ROOM_PUZZLES` |
| 3 | **P0** | **İlk 15 dakikayı yeniden kur** (aşağıdaki akış). 01'den lanet ve mühür noktası, dikenler ve S-oda kapısı kaldırılsın. | `awakening`, `awakening_balcony`, `awakening_vigil` |
| 4 | **P0** | **Yankı ailesini 1'e indir.** echo_trial, echo_twin (+ beceri tuşu), echo_point, path_mimic ve ters yankı/ters kontrol kesilsin. echo_switch sunağın alt kuralı olsun. | `mirrors_reverse`, `mirrors_dual`, `mirrors_unbroken`, `mirrors_inverse_hall`, `experiment_twin_lab`, `btn_skill` |
| 5 | **P1** | **Koleksiyonları 1'e indir: "Anılar".** Kayıt/nook (16), Ruhlar (9), Yankı Sınavları (6), Kırık Anı Parçaları (15) ve Lanet İzleri (31) tek sistem olsun, bölge başına 2–3 tane. Günlük istatistik satırı ve HUD Ruh sayacı kaldırılsın. | `journal_ui.gd` istatistik satırı, `hud_controller.gd` Ruhlar sayacı, `SoulManager`, `nook_record`, `blood_thorn` |
| 6 | **P1** | **Oda sayısını 47'den ~24'e indir.** 9 yan oda kesilsin (02A opsiyonel ve küçük kalabilir). Geçiş ve tek-nesne odaları birleşsin: 14+15+17, 18+19, 23+34, 27+29, 33. | `RoomManager.PROGRESS_ORDER`, `SIDE_ROOM_HUB` |
| 7 | **P1** | **HUD katmanını azalt.** Bölge banner'ı yalnızca bölgeye ilk girişte ve üst kenarda gösterilsin. Alttaki "E · X" istemi yüzen etiketle birleşsin. "[E] Geç" kapı etiketleri kalksın (kapı kendini göstersin). Seçici liste nesne aralığı açılarak ortadan kalksın. | `hud_controller.gd`, oda sahnelerinde nesne aralıkları |
| 8 | **P1** | **Üç büyük ifşayı sinematik sahne yap** (bahçe, hücreler, otorite). Konuşmacıları 4'e indir. | `decay_garden`, `experiment_cells`, `experiment_authority`, `data/dialogue/*` |
| 9 | **P2** | **Final koşulunu görünür ve açık yap.** 36'da açık seçim olsun. Shilda'ya vurulunca bir "güven çatladı" geri bildirimi gelsin. Ayrı ve birlikte sonları için Günlük'te ipucu olsun. | `ending_manager.gd` (`final_variant`, prep_status), `keeper_controller.gd` strike, `core_bloom_garden` |
| 10 | **P2** | **Jargonu temizle.** "Sessiz Mühür" ve "Laneti Mühürle (%)" tek ad olsun. "Yankı Sunağı · E: kaydet" yerine "Yankını kaydet". "Kırık Anı Parçası · oku I/II/III" yerine "Anı". Oda kodlarında "02A" yerine bölge adı. Yetenek sayısı 4'ten 2'ye (Ruh Kesiği + atılma). | etiket metinleri, `PuzzleManager.HINTS`, `campaign_objectives.gd` |

### Hedef bütçe

| Ölçüt | Şu an | Hedef |
|---|---:|---:|
| Oda | 47 (37 + 10) | **22–24** (yan oda en fazla 2) |
| Oda başına "E" hedefi (kapı hariç) | ort. 6,6 / en çok 13 | **≤ 4**, bunun en fazla 1'i lore |
| Toplam etkileşilebilir | 308 | **≤ 90** |
| Lore noktası | 82 | **≤ 24** (oda başına 1) |
| Koleksiyon sistemi | 7 | **1** |
| Yankı varyantı | 7 | **1** |
| Bulmaca türü | 12+ | **6** |
| Yetenek | 4 + beceri tuşu | **2** |
| Dokunmatik buton | 6 (saldırı, atıl, etkileş, zıpla, beceri, günlük) | **4** (zıpla, etkileş, atıl, saldırı) + menü |
| İlk 10 dakikada yeni kavram | ~21 | **4–5** |
| Final koşulu | 2 gizli bayrak | **1 açık seçim** |

### Yeni ilk 15 dakika onboarding akışı

| Dk | Oda | Öğretilen (TEK kavram) | Ekranda |
|---|---|---|---|
| 0–1 | Intro | 03:14, donmuş tesis | Saat ve göz açılışı. Banner bir kez. |
| 1–3 | **01 Uyanış** | Yürü, zıpla, **E**. Cep saatine bak. | Tek parlak nesne (saat), tek kapı. |
| 3–5 | **02 Ölüm** | Tuzak → öl → yatakta doğ → **ceset kalır** | Hedef: "Cesedin hâlâ orada." |
| 5–7 | **03 Ceset = ağırlık** (bugünkü 07'nin mantığı) | Cesedi plakaya bırak, kapı açılır. | 2 nesne: plaka, kapı. |
| 7–9 | **04 Halka sırası** (bugünkü 03) | Ortamdaki ipucuyla sıra | İpucu aynı odada. |
| 9–11 | **05 Gölge** | Shilda'nın ilk görünümü. Kısa sahne, etkileşim yok. | Yalnızca sahne. |
| 11–13 | **06 Çiçek + ceset → sarmaşık** (bugünkü 06) | Cesedi çevreyle birleştir. | 3 nesne. |
| 13–15 | **07 İlk Anı + Günlük** | İlk koleksiyon "Anı" bulunur. Günlük ilk kez açılır, tek sekme ve zaman çizgisi var. | Bu ana kadar Günlük, harita, ayna ve lanet **yok**. |

Yankı Sunağı Bölge 2'nin ortasında, Ruh Kesiği Bölge 4'te, harita ve hızlı yolculuk Bölge 3'te gelsin. **Her bölge en fazla bir yeni mekanik getirsin.**

---

### Ek: Ham veri

- Oynanış betiği: `/tmp/trr_playtest_opus/playthrough.gd`
- Oda başına envanter, kapılar ve diyalog: `/tmp/trr_playtest_opus/playthrough.json` (48 kayıt), `/tmp/trr_playtest_opus/run1.log`
- Okunan tüm oyun metni: `/tmp/trr_playtest_opus/story.txt`
- Oyun dosyalarında hiçbir değişiklik yapılmadı. Bu rapor dışında repoya dosya eklenmedi.
