# Shilda Sprite Prompt Oylaması — Neon Değerlendirmesi

> **Değerlendiren:** Neon (inceleme alt-ajanı; tarafsız değerlendirme — önerilerden biri kendi önerimdir).
> **Kapsam:** Bu turda **yalnız Shilda** üretilir (`docs/specs/refs/prompts/BRIEF.md` bağlayıcı kullanıcı kararları).
> **İncelenen Kaynaklar:** `docs/specs/refs/prompts/BRIEF.md`, `docs/specs/refs/shilda_design_board.png`, `assets/characters/keeper_sheet.png`, `assets/characters/keeper.tres`, `assets/characters/noroi_motion/idle/00.png`, `docs/specs/refs/prompts/neon.md`, `docs/specs/refs/prompts/opus.md`.

---

## 1. Puan Tablosu (1–10, Yalnız Shilda Odağında)

| Kriter | Neon | Opus | Kısa Gerekçe |
|---|---:|---:|---|
| 1. Panoya ~89 px'de kimlik sadakati | **7** | **8** | Opus kırpılmış/4× referans kiti (`R2`/`R3`/`R4`/`P1`), yüksek siyah dantel yaka, belde 3×3 gümüş yıldız-haç ve 89 px feda hiyerarşisiyle bekçi satırlarında (61/69 kare) daha yüksek sadakat sağlar. Neon diyagonal fildişi-lila fırfırları, sağ baş yanı zambak anatomisini ve `human_idle` pano sadakatini daha doğru yakalar; ancak kırpılmamış 69 karelik `keeper_sheet.png` + bulanık Noroi sprite'ını referans vermesi sadakati zayıflatır. İkisi de asayı kaçırır. |
| 2. Kareler arası tutarlılık stratejisi | **8** | **9** | Opus onaylı tam master şerit `M_shilda`'yı daima 1. referans yapar, sabit sıra + `P1` palet kartı kullanır, 5–6 karelik 16:9 şeritlerde ölçek büyümesini açık direktifle kilitler ve `gflow_character_create` + `±1 px` titreme kapısı ekler. Neon'un 4+4 zincirli bölme yedeği ve komşu animasyon köprüleri (`walk`→`dash`, `grieve`→`flower`) çok değerlidir; fakat illüstratif panoyu 1. referans tutması stil kayması riski taşır. |
| 3. Nano Banana 3 prompt kalitesi | **7** | **9** | Opus gerçek `nano3` kısıtlarına hakim (yerel dosya rotası vs UUID/thinking sınırı, ~1376×768 hücre matematiği), ham hex yığını yerine görsel palet kartı `P1` kullanır ve `"walk in place"`, `"stay INSIDE the frame's own space"`, `"body only goes DOWN"` gibi difüzyon tuzaklarına doğrudan önlem yazar. Neon tüm 10 animasyonda kare kare (`Frame 1..N`) çok daha eksiksiz koreografi kurar ve `grieve`'de mevcut sheet'teki kırmızı çiçeği yakalar; ancak metne 10+ hex kodu gömmesi ve 5–6 kare ölçek-boşluk korumasının olmaması puan kaybettirir. |
| 4. Post-processing hattı sağlamlığı | **8** | **8** | İki hat da `#00FF00` chroma-key, ızgara faz tespiti + mod örnekleme, sert alfa (`semi=0`), dithering'siz palet kilidi ve `thematic_canon_audit.gd` kapısını doğru kurar. Opus `staging/` koruma disiplini, saç/etek salınımından bağımsız göğüs-kalça medyan-x hizası, sağa-bakış/gölge/artık-arkaplan ve `≤%6` ölçek red kapılarıyla öne çıkar; ancak Shilda'da **iki somut hatası** vardır (bkz. §2). Neon bu iki hatadan kaçınır, daha sağlam HSV+despill+flood-fill ve Anchor tabanlı tek `uniform_scale` sunar; ama `staging/` kilidi ve otomatik red kapıları eksiktir. |
| 5. Maliyet / çağrı sayısı (yalnız Shilda) | **8** | **7** | Shilda (10 animasyon) için Neon tabanda **10 çağrı / 11 görsel** (`observe` `count: 2`, kalan 9 şerit `count: 1`) üretir; Opus **10 çağrı / 22 görsel** (`count: 4` + `9 × count: 2`, ayrıca özet satırda `1+9+1=11` olarak 1 çağrı fazla sayılmış) ile tabanda 2× görsel kredisi tüketir. Opus'un 3 ardışık hata durdurma kapısı ve adım adım onay disiplini güçlüdür. |
| 6. Kullanıcı kararlarına uyum (bağlayıcı) | **6** | **3** | İki bağlayıcı Shilda kararından Neon `human_idle`'a **tam uyar** (panodaki gotik siyah-bordo elbise, kırmızı göz, **216 cm / ~89 px**, halesiz) ve Shilda'yı öne koyar; ama asayı ana prompt'tan çıkarır (yalnız `attack` için opsiyonel not var). Opus **iki Shilda kararına da aykırıdır**: asayı sertçe yasaklar (`NO staff, NO weapon`) ve `human_idle`'ı geçersiz eski spec'e göre kurar (1927 tunik, gri-mavi göz, **178 cm / ~73 px**, zambaksız, ayrı tunik paleti). *(Saklanan Noroi lanetli prompt'unda ise Opus mühür halesi yasağına uyarken Neon kompakt hale bırakmıştır.)* |
| **TOPLAM (/60)** | **44** | **44** | **Eşit toplam puanda teknik mimari üstünlüğüyle (Kriter 1–3: 26'ya 22) kazanan: OPUS** |

---

## 2. Tarafsız Karşılaştırma ve Kritik Bulgular

### Opus'un Net Üstünlükleri
1. **Görsel referans mühendisliği (`R2`, `R3`, `R4`, `P1`, `M_shilda`):** `keeper_sheet.png`'yi ham 69 karelik tam sayfa yerine tek satır 4× nearest (`keeper_row0_x4.png`) vermek, baş/zambak kırpımı (`R3`) ve görsel palet kartı (`P1`) hazırlamak ve onaylı master şeridi daima **1. referans** yapmak `nano3` çıktılarında gece-gündüz fark yaratır.
2. **Difüzyon arıza önlemleri:** 5–6 karelik 16:9 şeritlerde karakterin devleşmesini engelleyen `"same small character scale as an 8-frame strip, leave large empty green margins"` kuralı, `"walk in place"` kilidi ve hücre taşma uyarısı doğrudan sahadan gelen doğru önlemlerdir.
3. **Güvenli üretim & QA kapıları:** `staging/shilda/` zorunluluğu (`assets/`'i onaysız ezmeme), saç/etek savrulmasından etkilenmeyen göğüs-kalça medyan-x hizası (`±1 px` titreme kontrolü), otomatik sağa-bakış (aynalama yasağı), zemin gölgesi ve `>%2` arka plan artığı red kapıları ile 3 ardışık başarısızlıkta durma kuralı üretim riskini ciddi biçimde düşürür.

### Opus'ta Tespit Edilen Kritik Hatalar (Üretimden Önce Düzeltilmesi Şart)
1. **Bağlayıcı kullanıcı kararlarıyla çelişki (§0, §2.3, §4.4–4.5):** Asa yasağı (`NO staff, NO weapon`) kaldırılmalı; `SHILDA HUMAN IDENTITY BLOCK` (1927 tunik, gri-mavi göz, 73 px, omuz-sırt saç, zambaksız) tamamen silinmelidir.
2. **Kırpılmış yan referans (`R2`) yön tuzağı:** `shilda_design_board.png`'deki *Turnaround & Views → Side* figürü **SOLA** bakmaktadır. `R2` yatay aynalanmadan (veya yönü belirtilmeden) referans verilirse `nano3`'ü sola bakan kareler üretmeye çekebilir.
3. **Post-process Hatası A (§4.6a — Kızıl hale & tozların siyaha boyanması):** *"Silüetin 4-komşu dış kenarındaki her opak piksel `#221B27` çekilir"* kuralı körlemesine uygulanırsa Shilda'nın 1 px kızıl dikenli halesi, `attack` kızıl parçacıkları ve `disappear` fildişi/lila tozları tamamen koyu siyah `#221B27` olur.
4. **Post-process Hatası B (§4.7 — `disappear` taban hizası):** *"Shilda'nın tüm animasyonlarında en alt opak satır `y=122`"* kuralı, alttan yukarı çözülen `disappear` kare 2–5'te Shilda'nın üst gövdesini ve yükselen tozlarını yere yapıştırır.
5. **Eksik kare koreografileri:** `observe` ve `walk` kare kare numaralanmamış; `grieve`'de mevcut `keeper_sheet.png` satır 3'te (kare 5–8) bulunan kırmızı çiçek bırakma detayı atlanmış.

### Neon'un Net Üstünlükleri ve Kendi Zayıf Noktaları
- **Üstünlükleri:** `human_idle` kararlarına tam uyum (216 cm gotik elbise + kırmızı göz + halesiz), 10 animasyonun tamamında kare kare (`Frame 1..N`) eksiksiz koreografi (`grieve` çiçeği dahil), 8 karelik şeritlerde (özellikle **asa eklenince** kritikleşecek) **4+4 Zincirli Şerit** yedeği, komşu animasyon köprüleri (`walk`→`dash`, `grieve`→`flower`), yarı yarıya daha ekonomik `count` politikası, HSV+despill+flood-fill keying, Anchor `uniform_scale` ve yukarıdaki iki post-process hatasından muafiyetler.
- **Zayıf noktaları:** Asayı ana prompt'ta dışlaması (`hands empty/free (no staff)`), yüksek siyah dantel yakayı ve beldeki gümüş yıldız-haç süsünü atlaması, `observe` referansına tam 69 karelik `keeper_sheet.png` ve **kendi tespit ettiği 1.153 renkli bulanık `noroi_motion/idle/00.png`** karesini sokması (kendi içinde çelişki), prompt metnine 10+ ham hex kodu doldurması, 5–6 karelik 16:9 şeritlerde ölçek korumasının olmaması ve `staging/` + gövde medyan-x + otomatik QA kapılarının eksikliği.

---

## 3. Kazanan (SHILDA) ve Gerekçe

**Kazanan: `opus.md` (Opus)** — *44–44 eşit puanda teknik tie-break ile.*

**Neden Opus?**
İki öneri de bağlayıcı **asa** kararı nedeniyle üretime girmeden önce Shilda kimlik bloğu ve animasyon koreografilerinde zorunlu revizyon gerektiriyor. Bu revizyon zaten yapılırken:
- Opus'un kullanıcı kararlarından sapan parçalarını düzeltmek (`NO staff` → asa bloğu, `SHILDA HUMAN IDENTITY BLOCK` silinip Guardian bloğunun halesiz 89 px versiyonuna bağlanması) **hızlı ve lokal bir düzenlemedir**.
- Buna karşılık Opus'un `nano3` referans mimarisini (`R2`/`R3`/`R4`/`P1` + `M_shilda` 1. referans), 5–6 kare ölçek-boşluk korumasını, `"walk in place"` kurallarını, `staging/` disiplinini ve göğüs-kalça medyan-x + otomatik QA kapılarını Neon'un üzerine sonradan giydirmek çok daha kapsamlı yapısal yeniden yazım gerektirir.

Dolayısıyla **üretim omurgası Opus**, ancak aşağıda listelenen Neon bileşenleri ve bağlayıcı kullanıcı yamaları **zorunlu olarak birleştirilerek** çalıştırılmalıdır.

---

## 4. Kaybedenden (Neon) Birleştirilecek Somut Bileşenler + Zorunlu Yamalar

### A. Bağlayıcı Kullanıcı Yamaları (Üretim Öncesi Zorunlu)
1. **Shilda Asası (Guardian Staff):** Opus'un `SHILDA GUARDIAN IDENTITY BLOCK` içindeki `NO staff, NO weapon` ifadesi kaldırılıp panodaki **ince koyu gümüş-demir gövdeli, üstte yıldız-halka + koyu kızıl kristal çekirdek + iki sarkık kızıl damlalı Guardian Staff** eklenmeli; `observe`, `walk`, `attack`, `warn`, `dash`, `talk` pozları asayı elde taşıyacak/kullanacak şekilde güncellenmeli (`grieve` ve `flower` çömelme/çiçek bırakma karelerinde asa yanına/dik şekilde yerleştirilebilir, `human_idle` için asa durumu kullanıcıya tek satırda teyit edilebilir).
2. **Sadece Shilda Üretim Sırası:** Opus §5'teki Noroi adımları (3, 6-Noroi, 7) bu turdan tamamen çıkarılır; önce yalnızca Shilda `observe` master üretilip `preview.tscn` üzerinde doğrulanır.

### B. `neon.md`'den Opus Omurgasına Birleştirilecek 7 Somut Öğe
1. **`human_idle` Kimlik & Boy Kuralı (`neon.md` §2.2, §3.2 #10):** Opus'un 1927 tunik / gri-mavi göz / 73 px bloğu silinir; yerine Neon'un **216 cm (~89 px), panodaki siyah-bordo-fildişi gotik elbise, kırmızı göz, kırmızı örümcek zambağı ve uzun kül-beyaz saç — yalnızca baş arkası halesi tamamen kaldırılmış** sakin insan duruşu alınır.
2. **4+4 Zincirli Şerit Yedeği (`neon.md` §3.1 #3):** Asa eklendiğinde Shilda'nın yatay silueti genişleyeceği için 8 karelik şeritler (`observe`, `walk`, `attack`, `grieve`, `human_idle`) 16:9 tek satırda sıkışır veya yüz ezilirse Neon'un *Part A (1–4) → Part B (5–8 + Part A & Anchor referansı)* kurtarma kuralı devreye alınır.
3. **Kare Kare (`Frame 1..N`) Koreografi & `grieve` Çiçeği (`neon.md` §3.2):** Opus'un özet bıraktığı `observe` ve `walk` animasyonlarına Neon'un 1..8 numaralı kare listesi aktarılır; `grieve` kare 4–8'e `keeper_sheet.png` satır 3 ile birebir uyumlu küçük kırmızı örümcek zambağını yere bırakma detayı eklenir. (Ayrıca elbisenin omuz/kol/etek üzerindeki **diyagonal fildişi-lila fırfırlı dış katman** tanımı ve sağ baş yanı zambak yerleşimi de Neon'dan alınır.)
4. **Komşu Animasyon Köprüleri (`neon.md` §3.1 #2):** `dash` üretiminde `walk`, `flower` üretiminde `grieve` onaylı karesi yardımcı referans olarak eklenir.
5. **Daha Ekonomik `count` Politikası (`neon.md` §2.1):** Master `observe` için `count: 2` (en fazla `3`), onaylı master sonrası kalan 9 şerit için `count: 1` kullanılır; taban görsel maliyeti 22'den ~11–12 görsele düşer (Opus'un 3 ardışık başarısızlık durdurma kapısı korunur).
6. **Post-Process Hata Düzeltmeleri (`neon.md` §4 Adım 0, 1, 5, 6):**
   - **Chroma-key & Despill:** Opus'un sabit RGB<90 eşiği yerine Neon'un HSV yeşil bandı + `G > max(R,B)+40` + yumuşak kenar despill + iç boşluk flood-fill kombinasyonu alınır.
   - **Anchor Tabanlı Tek `uniform_scale`:** `grieve`/`flower`/`dash` çömelme şeritlerinin büyümemesi için ölçek faktörü her şeritte Master `observe` ayakta gövde boyundan (`89.0 / H_raw`) kilitlenir.
   - **Dış Kontur Muafiyeti (§4.6a düzeltmesi):** `#221B27` dış kenar onarımı 1 px kızıl hale, `attack` kızıl parçacıkları, parlak saç uçları ve `disappear` tozlarına uygulanmaz.
   - **`disappear` Taban Muafiyeti (§4.7 düzeltmesi):** `disappear` kare 2–5'te en alt opak piksel `y=122`'ye çekilmez; kare 1'in ofseti korunarak alttan yukarı çözülme sağlanır.
7. **Ek Referans Düzeltmesi (Her İki Öneri İçin):** Opus'un `R2` (`shilda_board_side.png`) kırpımı panoda sola baktığı için sağa çevrilip (veya yalnızca elbise katmanı notuyla) kullanılmalı; asalı ön tam-boy figür kırpımı (`R_staff`) ayrı bir referans olarak sete eklenmelidir.
