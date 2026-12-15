# 04 — Karakter Üretim Hattı Post-Mortem, Anti-Slop İş Akışı ve Karakter Test Laboratuvarı Mimarisi

> **Denetim Rolü:** Agent 4 — Pipeline Post-Mortem, Anti-Slop Production Workflow & Character Test Lab Architect (Carbon)  
> **Proje:** THE ROOM REMEMBERS (`Godot 4.7.2`, `640×360` temel çözünürlük, `TEXTURE_FILTER_NEAREST`)  
> **Durum:** Salt-okunur mimari denetim ve şartname (`assets/`, `scenes/`, `scripts/` değiştirilmedi; `gflow` / `PixelLab` kredisi harcanmadı).  
> **Kanıt Kaynakları:** `docs/specs/refs/prompts/{BRIEF,final,astra_shilda,neon,opus,vote_neon,vote_opus}.md`, `docs/specs/refs/{shilda,noroi}_design_board.png`, `docs/specs/refs/staging/**`, `docs/qa/character-slop-audit/evidence/{scale_and_palette_compare.png,palette_metrics.json}`, `scripts/dev/{preview,character_slop_capture,keeper_anim_audit,thematic_canon_audit,ui_header_portrait_audit}.gd`.

---

## Yönetici Özeti (Acı Gerçekler ve Mimari Karar)

Bugüne kadar yapılan karakter üretim denemeleri (**Mevcut Noroi**, **Sol Tunik**, **Nano Banana P3** ve **Astra A/B**) tek bir ortak nedenden dolayı hedefi ıskaladı: **üretim hattı, yüksek çözünürlüklü difüzyon illüstrasyonunu "küçültünce piksel sanatı olur" varsayımıyla doğrudan şerit/kare çıktısına zorladı ve hiçbir adayı gerçek oda ışığı + diyalog arayüzü içinde test etmeden bir sonraki adıma geçti.**

Somut ölçümler tabloyu tartışmasız biçimde ortaya koyuyor:
1. **Mevcut `noroi_motion/idle/00.png` gizli bir "bulanık küçültme (slop)" taşıyor:** Yarı saydam piksel sayısı `0` olduğu için mevcut `thematic_canon_audit.gd` testinden geçiyor; fakat `1.415` opak pikselin içinde tam **`1.153` benzersiz RGB rengi** barındırıyor (`#CBB8BB`, `#CBB9BC`, `#CCBABC`, `#CCBABD` gibi ±1 bitlik enterpolasyon çamuru). Sert alfa eşiği (`a >= 128 -> 255`), bulanık downscale gradyanlarını temizlememiş; yalnızca sert kenarlı bir silüetin içine hapsetmiş.
2. **Saf difüzyon şeritleri (`nano3` 8-kare strip) 74–89 px ölçekte son piksel varlığı üretemez:** Nano Banana 3 tam sayı piksel ızgarasına sahip değildir (~1376×768 tuvalde sözde pikseller `5.2 px` ile `7.1 px` arasında faz kayması yaşar). Küçültme sonrası `1–2 px` kalınlığındaki göz, zambak taç yaprakları ve asa halkası ya baklava lekesine dönüşmekte (**P3**) ya da kopuk yetim pikseller (**P3'te çene ile asa arasında havada asılı kırmızı piksel**) üretmektedir.
3. **Oran ve tür uyumu kilitlenmeden tekil kare üretmek yeni bir uyumsuzluk yarattı:** **Astra A/B**, P3'ün silüet hatalarını düzeltirken `"head about one seventh of body height"` komutuyla **`8–9 px` mikro-kafa (`~1:10` kafa/gövde oranı)** üretti. `640×360` (`1×`) oyun çözünürlüğünde Noroi'nin `~22 px` (`1:3.4`) anime-aksiyon kafasının yanında Astra A/B başka bir oyundan kesilip yapıştırılmış bir moda maketi gibi durmakta ve yüzü `3×4 px` lekede kaybolmaktadır.
4. **`preview.tscn` işlevsiz kaldığı için hiçbir deneme motor içinde görülmedi:** Mevcut `scenes/dev/preview.tscn` yalnızca 4 Shilda klibini yanlış zemin yüksekliğinde (`y=212` vs `y=196`), karanlık oda `CanvasModulate` olmadan ve diyalog kutusu/portre madalyonu açılmadan oynatıyor.

**Çözüm:** Çoklu animasyon şeridi üretimi derhal durdurulmalı; **(1)** tek bir **Master Idle Karesi** üzerinde **Hibrit Üretim + Deterministik CIELAB/Morfoloji Linter Kapısı (`character_slop_linter.py`)**, **(2)** 6 bölge + karanlık mod + canlı diyalog/portre destekli **`character_lab.tscn` Test Laboratuvarı**, ve **(3)** sıfır kredi tüketen **katmanlı alt-parça / iskelet destekli anahtar kare (keyframe) iş akışı** devreye alınmalıdır.

---

## 1. Geçmiş Başarısızlıkların Dürüst Post-Mortem Analizi

Aşağıdaki analiz; **araç sınırlarını**, **prompt hatalarını**, **eksik ızgara/palet/morfoloji kilitlerini** ve **eksik oda/diyalog testlerini** birbirine karıştırmadan ayrıştırır.

### 1.1 Mevcut Noroi Taban Çizgisi (`assets/characters/noroi_motion/`) ve Diyalog Dokusu Kirliliği
- **Ölçülen Kanıt (`palette_metrics.json`):** `noroi_motion/idle/00.png` (`96×96`, görünür boy `74 px`, `y=18..91`) içinde `semi_transparent_pixels = 0`, ancak `opaque_pixels = 1415` iken **`unique_opaque_colors = 1153`** (%81,5 benzersiz renk oranı!). Karşılaştırma için mevcut `keeper_sheet.png` `observe[0]` karesinde `3.497` opak pikselde yalnızca **`27–28` renk** bulunuyor.
- **Nasıl Oluştu?** Yüksek çözünürlüklü anti-aliased kaynak görsel, piksel ızgarası faz hizalaması ve palet kuantizasyonu yapılmadan küçültülmüş; ardından yalnızca alfa kanalı `0/255` ikilenmiştir. Bu işlem `thematic_canon_audit.gd` içindeki `semi == 0` ve `neon_ratio <= 0.015` kontrollerini yanıltmış, fakat pelerin ve saç içinde yüzlerce ara gri/pembe tonluk "pillow-blur" bırakmıştır.
- **Kanon Sapması:** Oyun içi mevcut Noroi soluk gri pelerin ve göğüste kırmızı haç taşımaktadır; bu görünüm `noroi_design_board.png` üzerindeki **NOROI — CURSED** formuna yakındır, oysa keşif tabanı olan **NOROI — NORMAL** (koyu kömür/obsidyen yırtık palto + soluk bordo atkı `#7E2D3A`) oyunda hiç temsil edilmemektedir.
- **Ek Yan Bulgu (UI Nine-Patch Gürültüsü):** `palette_metrics.json` verisine göre `dialogue_default`, `dialogue_memory` ve `dialogue_warning` kutularının iç zeminleri de tek bir temiz `#1F1722` rengi yerine `#1F1722` (%14,2), `#1E1722` (%13,3), `#1E1721` (%9,7), `#1E1621` (%7,3) şeklinde sıkıştırma/gradyan gürültüsü taşımaktadır.

### 1.2 Vaka 1: Sol Tunik Denemesi (`staging/shilda_tunic_human_idle_preview.png`)
- **Prompt & Kanon Hatası (Yanlış Kaynak Belge):** Kullanıcı onaylı `shilda_design_board.png` ("Human Form": 216 cm gotik siyah-bordo-lila katmanlı elbise, kırmızı göz, kırmızı örümcek zambağı, Guardian Staff) yerine geçersiz kılınmış eski `shilda_human_asset_spec.md` (1927 araştırma tuniği, krem yaka/manşet, gri/kehribar göz, asası ve zambağı olmayan kısa form) temel alındı.
- **Silüet ve Anatomi Çöküşü:** Gövde `~18–20 px` genişliğinde dümdüz siyah bir soba borusu/tüp gibi inerken altından kalın, hantal pantolon paçaları ve kaba botlar çıkıyor. Krem rengi yaka ve manşetler 1927 gömlek yakası yerine kışlık kürk/peluş atkı gibi okunuyor; Shilda'nın zarif, uzun, melankolik gotik silüeti tamamen kaybolmuş.
- **Hareket Hatası ("Procedural Hair Boiling"):** 8 kare boyunca gövde, kollar ve bacaklar neredeyse kopyala-yapıştır donuk kalırken, arkadaki gümüş saç kütlesi her karede içinden delikler açılan ("İsviçre peyniri" boşlukları) ve uçları rastgele kopan gürültülü bir dalgalanma yapıyor. Gerçek kumaş/saç fiziği yerine yapay piksel kaynaması üretilmiş.

### 1.3 Vaka 2: Nano Banana 3 / `final.md` P3 (`staging/shilda/scale_compare_4x.png`)
- **Araç Sınırı (`nano3` Tam Sayı Izgara Üretemez):** `gflow` `nano3` difüzyon modeli "chunky square pixels" istendiğinde bile gerçek `k×k` tam sayı ızgarası çizmez; tuval boyunca blok genişliği `5.2 px` ile `7.1 px` arasında kayar. Global periyot tahmini + mod örneklemesi (`mode sampling`) uygulandığında, fazın kaydığı sütunlarda `1 px` kalınlığındaki asa sapı, halka çemberi ve göz konturu parçalanır.
- **Prompt Öz-Sabotajı (`final.md`):**
  1. **Asa Başlığının Ezilmesi:** `"small silver ring... tiny crimson crystal"` ifadesi modeli başlığı küçültmeye itti; `89 px` boya inince açık gümüş çember + taşan haç + 4 uçlu kızıl yıldız tamamen eriyip **koyu çamurlu bir baklava (rhombus) lekesine** dönüştü.
  2. **İstenmeyen Dekolte / Modern Anime Göğüs Vurgusu:** `"black off-shoulder gothic gown"` tanımına `"closed high-neck bodice, zero cleavage"` kilidi eklenmediği için model boyunluğun hemen altına parlak fildişi bir göğüs/dekolte rafı çizdi. Bu parlak leke bakışı yüz ve gözden çalıyor ve 1927 ağırbaşlı gotik tonunu bozuyor.
  3. **Zambak ve Saç-Etek Kaynaşması:** Örümcek zambağı sivri yapraklarını kaybedip `4×4 px` yuvarlak bir kırmızı köfteye dönüştü. Açık kül-beyaz saç kalça hizasında kesildi; belden aşağıda saç ile lila tül etek fırfırları tek piksellik beneklerden oluşan ("AI pixel soup / mixels") okunaksız bir gri çamura karıştı.
- **Eksik Izgara / Morfoloji Kilidi (Havada Asılı Yetim Pikseller):** `scale_compare_4x.png` dikkatle incelendiğinde silüetin **dışında** unutulmuş bariz hatalar görülür:
  - Shilda'nın **çenesi ile asa sapı arasındaki boşlukta havada asılı duran 1 adet kırmızı kare piksel**;
  - Baş arkasındaki zambağın solunda **havada uçan 3 adet kopuk kırmızı/beyaz yetim piksel**;
  - Asa halkasının hemen altında ve sapın en alt ucunda gövdeden kopmuş parlak beyaz gürültü pikselleri.
  Dış bağlantılı bileşen (connected-component) temizliği hiç koşulmadığı için bu kusurlar doğrudan karşılaştırma görseline sızdı.

### 1.4 Vaka 3: Astra A & Astra B (`staging/shilda_astra/shilda_observe_{a,b}.png`)
Astra denemesi önemli bir doğru adım attı (**şerit üretimini durdurup tek kareye odaklandı**, saçın yere kadar akışını ve diyagonal elbise katmanlarını geri kazandırdı); ancak **dört kritik tasarım ve teknik hataya** düştü:
1. **Tür ve Oran Çatışması ("1:10 Pinhead" vs Oyun İçi Sprite Standardı):**
   - `astra_shilda.md` prompt'undaki `"Small adult head, about one seventh of body height"` direktifi, `89 px` gövdede yalnızca **`8–9 px` yüksekliğinde minyatür bir kafa (`~1:10` oran)** üretti (`scale_and_palette_compare.png` sağ üst ve sağ alt `1×` önizleme).
   - Oysa oyundaki `Noroi idle/00` `74 px` boyda **`~22 px` kafaya (`1:3.4`)**, mevcut `Shilda observe[0]` ise `89 px` gövdede **`~19–20 px` baş/yüz kütlesine (`1:4.5`)** sahiptir.
   - `640×360` (`1×`) doğal oyun ekranında Astra A/B'nin yüzü `3×4 px` ten lekesine düşmekte; Noroi'nin yanında aynı evrenin karakteri değil, farklı bir sanat yönetmenliğinden (`PC-98` / gerçekçi moda illüstrasyonu) yapıştırılmış yabancı bir asset gibi durmaktadır.
2. **Astra A — Ham ImageMagick `-sample` Kırıkları ve "Trafik Polisi" Kol Açısı:**
   - Yüksek çözünürlüklü çıktı üzerine yalnızca noktasal nearest-neighbor (`-sample`) basıldığı için diyagonal konturlarda merdiven kırıkları, tül etek içinde koyu tekil gürültü benekleri ve gümüş asa çemberinde kopuk boşluklar oluştu.
   - Toplam yükseklik asa ucuyla `96 px`'e (`y=27..122`) fırladı; sağ kol `90°` dimdik ileri uzanarak asayı `x=73`'e (`74 px` toplam genişlik) itti ve gövde ile asa arasında doğal olmayan dev bir boşluk açtı.
3. **Astra B — Aşırı Düzeltmeyle Oluşan "Cetvelle Çizilmiş Vektör / Vitray" Sertliği:**
   - Gürültüyü temizlemek isterken kumaş kıvrımları yok edildi: üst etek üç adet `45°` cetvelle çizilmiş düz gri üçgen plakaya, saç ise iç dokusu olmayan tek parça beyaz bir diş macunu şeridine dönüştü.
   - Asa halkası fazla küçültülerek `y=38`'e indi (**baş tepesi `y=34`'ün 4 px altına düştü**, panodaki "başın biraz üstünde yükselen başlık" kuralını ihlal etti) ve yeniden sıkışık bir baklava formuna kapandı.
4. **Kanon Dışı Keyfi Palet ve Sıfır Motor/Diyalog Testi:**
   - `palette.gd` soğuk porselen/kül/mürdüm rampası (`#E1D3D1`, `#D6B2C0`, `#7E2D3A`, `#221B27`) yerine sıcak şeftali ten (`#F3CAC0`) ve parlak mercan pembesi (`#E2576A`) içeren 10 yeni renk uyduruldu.
   - Raporun kendisi *"Motor içinde kontrol yapılmadı"* diyerek karanlık oda (`CanvasModulate`), zemin karosu (`y=288`) ve diyalog portresi (`portrait_shilda.png`) uyumunun hiç sınanmadığını doğruluyor.

### 1.5 Kök Neden Ayrıştırma Matrisi

| Deneme | Araç Sınırı (Tool) | Prompt Kusuru | Izgara / Palet / Morfoloji Eksikliği | Oda & Diyalog Testi Eksikliği |
|---|---|---|---|---|
| **Mevcut Noroi (`idle/00`)** | Küçültme öncesi piksel-grid üretmeyen kaynak. | Pano Normal formu (bordo atkı + koyu palto) yerine Cursed benzeri gri pelerin. | **KRİTİK:** Palet kilidi yok → **`1.153` benzersiz renk**; yalnızca alfa `0/255` kesilmiş. | Portre (`portrait_noroi`) ve yeni Shilda panosuyla yan yana palet/kontur uyumu test edilmedi. |
| **Sol Tunik (`human_idle`)** | Kareler arası zamansal (temporal) saç tutarlılığı yok. | **KRİTİK:** Bağlayıcı pano yerine geçersiz 1927 tunik spec'i kullanıldı. | Saç içinde İsviçre peyniri boşlukları, donuk tüp gövde + kalın bacak silüeti. | Final sahnesi (`core_bloom_garden`) atmosferinde ve Shilda portresiyle hiç açılmadı. |
| **Nano Banana P3 (`scale_compare_4x`)** | **KRİTİK:** `nano3` tam sayı ızgara çizmez; `5–7 px` faz kayması 1 px detayları ezer. | `"small ring / tiny crystal"` asayı baklavaya ezdi; `"off-shoulder"` dekolte üretti; saç kısa kaldı. | **KRİTİK:** Çene önünde ve saç arkasında **havada asılı yetim pikseller**; etek-saç benek çamuru. | Yalnız düz `#282C34` gri arka planda `4×` bakıldı; `1×` oyun kamerası ve diyalog kutusu görülmedi. |
| **Astra A & B (`shilda_observe_a/b`)** | Tekil yüksek çözünürlüklü `image_gen` çıktısı ham `-sample` ile pürüzlü iner. | **KRİTİK:** `"1/7 head"` komutu `8–9 px` iğne-kafa üretti; Noroi (`22 px` kafa) ile tür uyumu koptu. | **A:** kırık kontur & benek. **B:** cetvel gibi düz `45°` üçgen plakalar. Keyfi 10 ek renk (`#E2576A`, `#F3CAC0`). | Açıkça *"Motor içinde kontrol yapılmadı"* — karanlık oda ve `DialogueBox` uyumu sıfır. |

---

## 2. Anti-Slop Üretim İş Akışı (Sert Kalite Kapıları ve Gerçek Bütçe Matematiği)

### 2.1 Gerçek Kaynak Kısıtları ve Mimari Gerçekçilik
Tasarımımız varsayımsal sınırsız kredi üzerine değil, eldeki **kesin kısıtlar** üzerine kuruludur:
- **PixelLab MCP (`trial` hesabı):** Plan üretimi = `0`, Günlük bonus = **`20` kredi** (her gece `+5` yenilenir, üst tavan `20`), Eşzamanlı iş sınırı = **`1` (`concurrency = 1`)**.
- **Google Flow (`gflow` `nano3`):** Yüksek çözünürlüklü konsept, portre ve kaba kompozisyon/silüet referansı için güçlü; ancak **tam sayı piksel ızgarası üretmez** ve çok kareli şeritlerde mikro-detay kaynatır.
- **Yerel Deterministik Hat (Python `Pillow`/`NumPy` + ImageMagick + Godot 4.7.2 + hedefli piksel-kümesi düzenleme):** **Sınırsız, 0 kredi, %100 tekrarlanabilir.**

> **Dürüst Mühendislik Uyarısı:** `89 px` boyundaki bir karakterin `observe` (nefes alma), `human_idle` (sakin nefes), `talk` (tek kol küçük jest + 1 px ağız/baş) veya Noroi'nin `idle` ve `carry_idle` animasyonlarını **8 ayrı kare boyunca difüzyon modeline yeniden çizdirmek kredi israfı ve garantili "piksel kaynaması (boiling)" sebebidir.** Gerçek 16-bit piksel sanatında sabit duruş döngüleri, **onaylanmış kusursuz tek bir Master Kare (`00.png`)** üzerinden alt-parça katmanlarıyla (`baş+gövde`, `ön kol+asa`, `arka kol`, `saç uçları`, `etek ucu`) deterministik `1–2 px` faz kaydırma ve elle/betikle 3–4 piksel rötuşuyla üretilir. Böylece asa sapı, yüz, göz ve zambak **%100 sabit** kalır, sıfır kredi harcanır ve sıfır slop oluşur.

### 2.2 Yol A vs Yol B: Karşılaştırmalı Üretim Mimarisi ve Kredi Matematiği

| Boyut | **YOL A (ÖNERİLEN): Düşük/Sıfır Kredili Hibrit Master + Katmanlı/PixelLab-Destekli Anahtar Kare** | **YOL B: PixelLab Günlük Damla Bütçesi (20 + 5/Gece) veya Ücretli Abonelik** |
|---|---|---|
| **Ana Felsefe** | Üretken YZ yalnızca **tekil Master duruş** ve **yüksek hareketli ekstrem anahtar pozların (keyframe)** kaba iskeleti için kullanılır; piksel ızgarası, CIELAB palet, dış kontur ve ince döngüler (`idle`/`observe`/`talk`) yerel deterministik Python + piksel-parça (sub-part) katmanlarıyla üretilir. | Tüm karakter (`create_character` / `animate_with_skeleton_v3` / `edit_animation`) doğrudan PixelLab'in yerel piksel-grid modelleriyle üretilir; ardından aynı yerel CIELAB/Morfoloji linter kapısından geçer. |
| **Shilda Maliyeti (10 anim, 69 kare)** | **Master `observe[0]`:** `1–2` `nano3` aday + `1–2` PixelLab `image_to_pixelart` / yerel faz-örnekleme + deterministik piksel temizliği = **`≤ 3` PixelLab kredisi**.<br>**Sabit Döngüler (`observe` 8, `human_idle` 8, `talk` 6, `disappear` 5 = 27 kare):** Master kareden katmanlı alt-parça + deterministik mote çözülmesi = **`0` kredi**.<br>**Dinamik Klipler (`walk` 8, `attack` 8, `grieve` 8, `warn` 6, `dash` 6, `flower` 6 = 42 kare):** Yalnızca `7–9` ekstrem anahtar poz (`walk` temas/geçiş, `attack` kurma/saplama, `grieve` diz çöküş, `dash` uzanma) için PixelLab `edit_image` / `animate_with_skeleton_v3` + ara kare (in-between) piksel interpolasyonu = **`8–12` PixelLab kredisi**.<br>**Toplam Shilda:** **`11–15` PixelLab kredisi (TEK GÜNDE biter, mevcut 20 bonus içinde kalır!)** | `1` karakter kurulumu + `10` animasyon şeridi (`animate_character` / `animate_with_skeleton_v3`) + ortalama `%40` yeniden deneme (`retry`) payı = **`~18–26` üretim işi**.<br>Deneme hesabında (`20` başlangıç + gecelik `+5` dolum):<br>• **Gün 1:** Master + 5 klip (`16–20` kredi)<br>• **Gün 2 (+5 kredi):** 2 klip<br>• **Gün 3 (+5 kredi):** Kalan 3 klip + rötuş.<br>**Toplam Süre:** Deneme hesabında **2–3 takvim günü** (eşzamanlı `1` iş kuyruğu ile); ücretli abonelikte **1 gün**. |
| **Noroi Maliyeti (14 anim, 57 kare × Normal + Cursed)** | **Mevcut 57 kare zaten doğru silüet/hareket zamanlamasına sahip!**<br>• **Hızlı Anti-Slop Kurtarma (Faz 1):** Mevcut 57 `noroi_motion` karesini `1.153` renkten 22 renkli **Noroi CIELAB Kilitli Palete** + morfolojik küme temizliğine (`bilateral cluster snap` + `#221B27` 1 px kontur + sağ kızıl göz kilidi) sokmak = **`0` kredi, < 5 dakika!**<br>• **Normal/Cursed Pano Yükseltmesi (Faz 2):** Master `idle[0]` dönüşümü (`2` kredi) + dinamik anahtar kare kıyafet/atkı aktarımı (`12–15` kredi) = **`14–17` PixelLab kredisi** (Cursed varyantın baz pelerin/mühür farkı deterministik palet-bölge maskesi + 1 px sigil katmanıyla `0` ek krediyle türetilir). | Sıfırdan Normal (14 klip) + Cursed (14 klip) = `28` animasyon işi + `%35` retry = **`~38–45` PixelLab işi**.<br>Deneme hesabında (`20` + günde `+5`):<br>`20 + 5×5 = 45` kredi → **6 takvim günü** sürer (tavan `20` olduğu için her gün harcanması şarttır, biriktirilemez!). Ücretli PixelLab Pro aboneliği olmadan tam sıfırdan Yol B Noroi için pratik değildir. |
| **Slop / Kaynama Riski** | **Çok Düşük:** Master kare %100 insan + linter onaylıdır; sabit parçalarda (asa, yüz, göz, zambak) piksel kaynaması matematiksel olarak `0`'dır. | **Orta:** PixelLab gerçek piksel ızgarası üretse bile `104×128` asalı gotik elbisede `animate_character` asa sapını eğebilir; her kare yine Linter + el temizliği ister. |

**Net Mimari Öneri:** **Yol A (Hibrit Master + Deterministik CIELAB/Morfoloji + Alt-Parça/Anahtar Kare Hattı)** ana üretim hattı olarak benimsenmelidir. İlk `20` günlük PixelLab bonusu asla çok kareli ham şerit kumarına harcanmamalı; önce **Noroi'nin mevcut 57 karesi `0` krediyle `1.153` renkten `≤ 24` kanon renge temizlenmeli**, paralelinde **Shilda `observe[0]` Master Karesi** `≤ 3` krediyle kilitlenip Test Lab kapısından geçirilmelidir.

---

### 2.3 Tekrarlanabilir 5 Aşamalı Anti-Slop Üretim Hunisi

Hiçbir karakter veya animasyon aşağıdaki sırayı atlayamaz (**"Master Onaylanmadan Şerit Üretmek Yasaktır"** kuralı):

```text
[AŞAMA 0: Kanon & Palet Kilidi (0 Kredi)]
  data/meta/character_palettes.json içinde karakter başına kesin RGB/CIELAB paleti (≤24-28 renk),
  kafa/gövde piksel penceresi ve feet_row sabiti kilitlenir.
        │
        ▼
[AŞAMA 1: TEKİL Master Kare Adayı (staging/<char>/master_00_raw.png)]
  • Yalnızca 1 kare (Shilda observe[0] veya Noroi idle[0]) üretilir/düzenlenir.
  • Kafa/gövde oranı oyun standardına kilitlenir: Shilda gövde 89±2 px, baş/yüz 17-19 px (~1:4.8);
    Noroi gövde 74±1 px, baş/yüz 20-22 px (~1:3.5). "1:10 toplu iğne baş" KESİNLİKLE YASAK.
        │
        ▼
[AŞAMA 2: Deterministik Post-Process & Otomatik Linter Kapısı (Gate A — 0 Kredi)]
  • Faz-hizalı ızgara örnekleme → İkili sert alfa (0/255) → Dithering'siz CIELAB palet kilidi
    → Bağlantılı bileşen (CC) dış yetim piksel süpürücü → 1 px #221B27 dış kontur onarımı
    → feet_row (91 / 122) ve gövde medyan-x (48 / 51) oturtma.
  • character_slop_linter.py ÇALIŞIR → Tek bir metrik bile FAIL ise Aşama 3'e GEÇİLMEZ.
        │
        ▼
[AŞAMA 3: Character Test Lab İnsan Onay Kapısı (Gate B — 1× ve 4×)]
  • scenes/dev/character_lab.tscn içinde aday staging'den canlı yüklenir (assets/ dokunulmaz!).
  • 6 bölge arka planı + Karanlık Oda (CanvasModulate) + Açık Diyalog Kutusu (Noroi/Shilda/???)
    altında 1× (640×360) ve 4× yakınlaştırmada incelenir; otomatik kanıt PNG'si dışa aktarılır.
  • KULLANICI ONAYI ALINMADAN kalan animasyonlara 1 kredi veya 1 dakika bile harcanmaz!
        │
        ▼
[AŞAMA 4: Animasyon Genişletme + Tam Sheet/Klasör Regresyon Kapısı (Gate C)]
  • Statik/ince döngüler (observe, human_idle, talk, disappear, idle, carry_idle): Master kareden
    alt-parça (sub-part) katman kaydırma + deterministik piksel efektiyle (0 kredi, 0 kaynama) üretilir.
  • Dinamik klipler (walk, attack, grieve, warn, dash, flower / run, jump..): Onaylı Master referansıyla
    anahtar pozlar üretilir, her kare Gate A linter'dan geçer, Test Lab'de GIF/contact-sheet kanıtı alınır.
  • Tüm otomatik denetimler (character_slop_linter.py + thematic_canon_audit.gd + keeper_anim_audit.gd
    + ui_header_portrait_audit.gd) 0 hata verdikten ve kullanıcı onayladıktan sonra assets/'e terfi eder.
```

---

### 2.4 Sert Kalite Kapıları (Hard Quality Gates) — `scripts/dev/character_slop_linter.py` Şartnamesi

`docs/specs/refs/staging/` altındaki hiçbir PNG veya spritesheet, aşağıdaki **9 sert kuralın tamamından `PASS`** almadan `assets/characters/` dizinine kopyalanamaz.

#### Fiziksel Ayak Hizası Cebiri (Neden `feet_row` 1 Piksel Bile Kayamaz?)
Kod tabanındaki gerçek düğüm geometrisi (`player_controller.gd:97`, `keeper_controller.gd:108`, `ui_header_portrait_audit.gd:180`) ayak temasını şu cebirsel invaryantla hesaplar (`centered = true` olan `AnimatedSprite2D` için):

$$\text{feet\_local} = \text{position.y} + \text{offset.y} + (\text{feet\_row} + 1) - \frac{\text{tex\_h}}{2}$$

- **Noroi (`96×96`, `tex_h = 96`, `position.y = 0`, `offset.y = -44`):**
  $$\text{feet\_local} = -44 + (\text{feet\_row} + 1) - 48 = \text{feet\_row} - 91 = 0 \iff \mathbf{\text{feet\_row} = 91}$$
- **Shilda (`104×128`, `tex_h = 128`, `position.y = 0`, `offset.y = -59`):**
  $$\text{feet\_local} = -59 + (\text{feet\_row} + 1) - 64 = \text{feet\_row} - 122 = 0 \iff \mathbf{\text{feet\_row} = 122}$$

`ui_header_portrait_audit.gd:203` oyundaki **37+ odanın tüm `keeper_*` spawn noktalarında** `absf(feet_world - floor_top) <= 2.0` kontrolü yapar! `feet_row` `122`'den `119`'a veya `125`'e kaydığı anda tüm oda testleri patlar.

#### Otomatik Linter Kuralları Tablosu (`Gate A`)

| Gate ID | Metrik | Zorunlu Eşik (Hard Threshold) | İstisna / Whitelist (Yalnızca Belirtilen Kareler) | Yakaladığı Slop Türü |
|---|---|---|---|---|
| **G1-ALPHA** | `semi_transparent_pixels` | **`== 0`** (`alpha ∈ {0, 255}`) | İstisna YOK (`disappear` dahil tüm kareler %100 opak). | Yumuşak difüzyon kenarı, anti-aliasing, yarı saydam hayalet sis. |
| **G2-COLORS** | `unique_opaque_colors` | **Shilda:** `<= 28` (tüm sheet) / `<= 24` (kare)<br>**Noroi Normal:** `<= 24`<br>**Noroi Cursed:** `<= 26` | İstisna YOK (Mevcut Noroi `1153` → doğrudan `FAIL`!). | Bulanık downscale, sıkıştırma kirleri, sahte piksel gradyanları. |
| **G3-DELTAE** | `max_cielab_delta_e` (`out_of_palette_px`) | **`== 0.0`** (`out_of_palette_px == 0` kilitli `character_palettes.json` listesine göre) | İstisna YOK (Astra'daki keyfi `#E2576A` / `#F3CAC0` renkleri yakalar). | Model veya ajan tarafından uydurulan sıcak/neon palet sapmaları. |
| **G4-NEON** | `neon_pixel_ratio` (`HSV s>0.72 && v>0.72`) | **`<= 0.015`** (%1,5 tavan; hedef `<= 0.008`) | İstisna YOK (`thematic_canon_audit.gd` ile birebir uyumlu). | Yapay zekâ "glowing crimson" neon kırmızı/pembe patlamaları. |
| **G5-STRAY** | `exterior_stray_components` | **`== 0`** (8-komşuluk bağlantılı bileşen analizinde ana karakter bileşeni dışında `0` kopuk adacık) | **Yalnız kasıtlı parçacık/çiçek kareleri:**<br>• Shilda: `attack[4..5]`, `flower[4..5]`, `disappear[1..4]`<br>• Noroi: `attack[2..4]`, `soul_cast[1..3]`, `dash[1]` | **Nano Banana P3'teki çene önü havada asılı kırmızı piksel** ve saç arkası kopuk toz hataları. |
| **G6-ORPHAN** | `boundary_orphan_1px_count` & `internal_speckle_ratio` | Dış sınırda 8-komşusuz `1px` yetim **`== 0`**;<br>İç tek-piksel benek oranı **`<= 0.020`** | Yukarıdaki parçacık kareleri + kasıtlı `1–2 px` göz irisi / asa yıldız merkezi / kemer tokası ROI maskesi. | AI "pillow-shading" karıncalanması, P3 etek-saç benek çamuru, Astra A tül gürültüsü. |
| **G7-FEET** | `feet_row` (`max_y`) | **Noroi yerde:** `max_y == 91` (`run` uçuş kareleri `90..91`)<br>**Shilda yerde:** `max_y == 122` (`walk` geçiş `121..122`) | **Havada / Çözülme kareleri:**<br>• Noroi `jump[1..2]` (`80..88`), `fall[0..2]` (`74..86`)<br>• Shilda `disappear[1..4]` (`min_y >= 16, max_y <= 122`) | Karakterin havada süzülmesi, toprağa gömülmesi veya `ui_header_portrait_audit` kırılması. |
| **G8-SCALE** | `standing_body_height` & `head_height_ratio` | **Noroi `idle[0]`:** boy `74 ± 1 px` (`y=18..91`), kafa `20..22 px` (`1:3.3–1:3.7`)<br>**Shilda `observe[0]` & `human_idle[0]`:** taç→etek boy `89 ± 2 px` (`crown_y ∈ [32..35]`), baş/yüz `17..20 px` (`1:4.4–1:5.2`), asa tepesi `y ∈ [22..31]` (`>= 20` ve `< crown_y`), genişlik `<= 92 px` | Çömelme/yatma kareleri (`grieve`, `flower`, `death`, `land`, `dash`) boy penceresinden muaftır; ancak **aynı `uniform_scale`** ile üretilmiş olmalıdır. | **Astra A/B `8–9 px` iğne-kafa (pinhead) hatası**, Astra B baş altı kısa asa hatası, 216/179 (`1.207`) boy oranı kayması. |
| **G9-CANON** | `torso_median_x_jitter` & `crimson_eye_check` | Döngü içi gövde medyan-x titremesi **`<= 1.0 px`** (`Noroi x ∈ [46..50]`, `Shilda asa-hariç x ∈ [49..53]`);<br>Baş sağ yarı ROI'sinde `>= 1` kızıl göz pikseli; sağa bakış. | `death[3..4]` ve `disappear[3..4]` göz kontrolünden muaf. | Kareler arası sağa-sola titreme, sola bakan ayna kare, Noroi'nin sağ kızıl gözünün grileşmesi. |

#### CLI Çalıştırma Sözleşmesi (`character_slop_linter.py`)
```bash
# Tekil staging adayı, klasör veya tam spritesheet denetimi (0 kredi, <0.4 sn):
python3 scripts/dev/character_slop_linter.py \
  --character shilda \
  --input docs/specs/refs/staging/shilda/keeper_sheet.png \
  --palette data/meta/character_palettes.json \
  --tres assets/characters/keeper.tres \
  --report-json /tmp/trr_slop_audit/shilda_slop_report.json \
  --diff-heatmap /tmp/trr_slop_audit/shilda_violations_4x.png
# Çıkış kodu: 0 = TÜM KAPILAR PASS, 1 = SLOP TESPİT EDİLDİ (assets/ kopyalaması engellenir)
```

---

## 3. Etkileşimli ve Otomatik Karakter Test Laboratuvarı Mimarisi (`scenes/dev/character_lab.tscn` + `scripts/dev/character_lab.gd`)

### 3.1 Mevcut `preview.tscn` / `preview.gd` Neden Yetersiz?
`scripts/dev/preview.gd` (`110` satır) incelendiğinde yeni karakter üretimini doğrulamak için kullanılamayacağı açıkça görülür:
1. **Eksik Klipler:** Noroi'nin 14 klibinden yalnızca 6'sını (`idle, run, attack, dash, hurt, death`), Shilda'nın 10 klibinden yalnızca 4'ünü (`observe, walk, attack, grieve`) oynatır; `talk`, `warn`, `dash`, `flower`, `disappear` ve kritik `human_idle` hiç yoktur!
2. **Yanlış Zemin ve Offset Matematiği:** Gerçek odalardaki `floor_top = 288` ve `sprite.offset = (0,-44)` / `(0,-59)` yerine Noroi'yi rastgele `(280, 212)`, Shilda'yı `(410, 196)` koordinatına koyar; iki karakterin ayakları aynı zemine bile basmaz!
3. **Karanlık Oda ve Işık Yok:** `BuiltRoom` içindeki `CanvasModulate(0.16, 0.13, 0.2)` ve `PointLight2D` simüle edilmez; açık zeminde iyi görünen koyu konturun karanlık odada çamura gömülüp gömülmediği anlaşılamaz.
4. **Diyalog Kutusu ve Portre Madalyonu Yok:** Sprite'ın `dialogue_warning` / `dialogue_memory` çerçevesi ve `portrait_shilda` / `portrait_noroi` illüstrasyonlarıyla renk sıcaklığı uyumu test edilemez.
5. **Kare Adımlama, Zoom, Izgara ve Staging Hot-Swap Yok:** `assets/` dosyalarını ezmeden `staging/` adaylarını deneme veya tek kare (`<-` / `->`) inceleme imkânı yoktur.

---

### 3.2 Yeni Sahne Ağacı Mimarisi (`scenes/dev/character_lab.tscn`)

`character_lab.tscn`, gerçek oyun sahnelerine (`scenes/rooms/*`, `scenes/main/main.tscn`) hiç dokunmadan **`BuiltRoom` + `Player` + `Keeper` + `HUD/DialogueBox` ortamını birebir aynı piksel koordinatlarıyla (`640×360`, `floor_top_y = 288.0`)** izole biçimde kurar:

```text
CharacterLab (Node2D) [scripts/dev/character_lab.gd, texture_filter = TEXTURE_FILTER_NEAREST]
├── StageBackdrop (Node2D)
│   ├── CheckerVoidBg (ColorRect / ShaderMaterial)      # Saf piksel incelemesi için nötr dama/void modu
│   ├── ParallaxFar (Parallax2D -> Sprite2D)            # res://assets/backgrounds/<region>/far.png
│   ├── ParallaxMid (Parallax2D -> Sprite2D)            # res://assets/backgrounds/<region>/mid.png
│   ├── ParallaxFront (Parallax2D -> Sprite2D)          # res://assets/backgrounds/<region>/front.png
│   └── WalkableTerrain (Node2D, z_index = 2)           # BuiltRoom ile birebir: tile_00.png @ y=288 + #140F1A temel
│
├── LightingRig (Node2D)
│   ├── DarkRoomModulate (CanvasModulate)               # Color(0.16, 0.13, 0.2, 1.0), varsayılan kapalı [D]
│   └── PlayerPointLight (PointLight2D)                 # corpse.gd make_light_texture(), scale=0.7, energy=0.9
│
├── ActorsStage (Node2D, z_index = 3)
│   ├── NoroiOnionPrev (Sprite2D)                       # Mavi yarı-saydam önceki kare hayaleti (debug)
│   ├── NoroiActor (Node2D @ Vector2(256, 288))
│   │   └── AnimatedSprite2D (centered=true, offset=Vector2(0, -44), texture_filter=NEAREST)
│   ├── ShildaOnionPrev (Sprite2D)
│   ├── ShildaActor (Node2D @ Vector2(384, 288))
│   │   └── AnimatedSprite2D (centered=true, offset=Vector2(0, -59), texture_filter=NEAREST)
│   └── GhostCompareActor (Node2D @ Vector2(476, 288))  # İsteğe bağlı Split A/B yan yana staging karşılaştırma
│       └── AnimatedSprite2D
│
├── DebugOverlayDrawer (Node2D, z_index = 10)           # _draw(): 1px grid, y=288 taban, 74/89px cetvel, bbox, hitbox, slop ısı haritası
├── LabCamera (Camera2D @ Vector2(320, 232))            # Tamsayı zoom: 1× (640×360), 2×, 4×, 8× + WASD/orta-tuş pan
│
├── LiveHudHost (Node)                                  # Gerçek scenes/ui/hud.tscn örneği (diyalog & portre testi için)
│   └── HUD (CanvasLayer, layer = 10)                   # Joystick/dokunmatik gizli, yalnız SafeArea/Dialogue + RoomHeader aktif
│
└── LabInspectorLayer (CanvasLayer, layer = 25)         # [H] veya F1 ile gizlenebilir ince geliştirici kontrol çubuğu
    ├── TopBar (PanelContainer)                         # Bölge, Karanlık Mod, Diyalog Konuşmacısı, A/B Kaynak, Zoom, Export düğmeleri
    ├── TransportBar (PanelContainer)                   # Noroi klip (14) + Shilda klip (10), Play/Pause, <- ->, FPS, Loop
    └── TelemetryToast (Label)                          # Canlı kare metrikleri: bbox, feet_row, renk sayısı, semi, ΔE, dosya mtime
```

---

### 3.3 Beş Çekirdek Alt Sistemin Teknik Tasarımı (`scripts/dev/character_lab.gd`)

#### 1) Yan Yana Tam Animasyon Kontrolcüsü ve Tanısal Katmanlar (`DebugOverlayDrawer`)
- **Tam Klip Kapsamı:**
  - **Noroi (`14` klip):** `idle`, `run`, `jump`, `fall`, `land`, `attack`, `dash`, `hurt`, `death`, `soul_cast`, `interact`, `push`, `carry_idle`, `carry_run` + **Form Seçici:** `Production`, `Staging Normal`, `Staging Cursed`.
  - **Shilda (`10` klip):** `observe`, `walk`, `attack`, `grieve`, `talk`, `warn`, `dash`, `flower`, `disappear`, `human_idle`.
  - **Senkron Çift Ön-Ayarları (Pair Presets):** Tek tıkla `1: Idle + Observe`, `2: Run + Walk`, `3: Attack + Attack`, `4: Hurt + Warn`, `5: Idle + Talk (Diyalog)`, `6: Idle + Human_Idle (Final)`.
  - **Yön Kontrolü (`[F]`):** Shilda'yı `flip_h = false` (kanon sağa bakış denetimi) ile `flip_h = true` (odada Noroi ile yüz yüze karşılıklı konuşma sahnesi) arasında anında çevirir.
- **Kare Hassasiyetinde Oynatım (Transport):**
  - `Space`: Oynat / Duraklat (`sprite.pause()`).
  - `Left` (`<`) / `Right` (`>`): Duraklatılmış modda her iki karakteri (veya seçili karakteri) `±1` kare adım ilerletir/geri alır (`frame = posmod(frame ± 1, frame_count)`).
  - `FPS Scrubber`: Klip varsayılan FPS'ini (`keeper.tres` / `noroi.tres`) `0.25×`, `0.5×`, `1.0×`, `2.0×` hız çarpanıyla veya sabit `1..24 FPS` kaydırıcısıyla test eder (saç/etek kaynamasını `2–4 FPS` ağır çekimde anında yakalar).
  - `Zoom (`1`, `2`, `4`, `8` veya Fare Tekerleği)`: `LabCamera.zoom` değerini `Vector2(1,1)`, `Vector2(2,2)`, `Vector2(4,4)`, `Vector2(8,8)` tam sayı çarpanlarına kilitler (kesirli zoom yasak; piksel ızgarası bozulmaz). Odak noktası: `Çift Merkezi`, `Noroi Yüz`, `Shilda Yüz/Asa Başı` veya `Ayak Tabanı (y=288)`.
- **Tanısal Çizim Katmanı (`DebugOverlayDrawer._draw()`):**
  - **Zemin ve Boy Cetvelleri (`[G]`):** `y = 288.0` boyunca `1 px` kırmızı zemin çizgisi; `y = 288 - 74 = 214.0` hizasında camgöbeği Noroi boy hedef çizgisi (`179 cm / 74 px`); `y = 288 - 89 = 199.0` hizasında altın sarısı Shilda taç hedef çizgisi (`216 cm / 89 px`) ve `y = 288 - 102 = 186.0` asa üst güvenlik tavanı (`cell y = 20`).
  - **Hücre, BBox ve Medyan-X Çapası (`[B]`):** `96×96` ve `104×128` tuval sınırları, aktif karenin gerçek opak `Rect2i` kutusu ve göğüs-kalça satırlarından hesaplanan `torso_median_x` dikey eksen çizgisi.
  - **Fizik Hitbox Katmanı (`[C]`):** `player.tscn` (`18×36` gövde, `28×24` saldırı, `64×56` etkileşim) ve `keeper.tscn` (`28×56` gövde, `36×64` engelleyici `Blocker`) kutularını yarı saydam çizerek yeni asanın veya pelerinin fizik kutusuyla görsel ilişkisini doğrular.
  - **Onion-Skin (`[O]`):** Aktif karenin altına `frame - 1` karesini mavi (`Color(0.25, 0.55, 1.0, 0.35)`), üstüne `frame + 1` karesini kızıl (`Color(1.0, 0.25, 0.4, 0.30)`) bindirir; `8→1` döngü sıçramalarını ve asa sapı kaymasını tek bakışta gösterir.
  - **Canlı Slop Isı Haritası (`[V]`):** Aktif kare `Image` verisini bellekte tarar; yarı saydam pikselleri parlak yeşil (`#00FF00`), kilitli palet dışı pikselleri magenta (`#FF00FF`) ve 8-komşusuz dış yetim pikselleri sarı (`#FFFF00`) karelerle sprite üzerinde işaretler.

#### 2) Canlı Oda Atmosferi ve Karanlık Mod Değiştirici
- **6 Kanon Bölge Seçici (`[F2]` / Açılır Menü):** `awakening`, `decay`, `library`, `experiment`, `mirrors`, `core`. Seçildiğinde `res://assets/backgrounds/<region>/{far,mid,front}.png` katmanlarını ve `ODA 01 · Uyanış` .. `ODA 37` başlık bandını canlı günceller.
- **3 Aydınlatma Durumu (`[D]` döngüsü):**
  1. **Normal Oda Işığı:** Bölgenin doğal piksel arka planı + `WalkableTerrain` (`tile_00.png`).
  2. **Karanlık Oda (`BuiltRoom.dark = true`):** `CanvasModulate.color = Color(0.16, 0.13, 0.2, 1.0)` + Noroi merkezli `PointLight2D` (`Color(0.85, 0.8, 1.0, 1.0)`, `energy = 0.9`, `texture_scale = 0.7`) açılır. Koyu elbise ve `#221B27` dış konturun karanlıkta arka plana yapışıp yapışmadığı burada test edilir.
  3. **Shilda Arka Plan Silüet Modu (`[S]`):** `keeper_controller.gd:125` içindeki `modulate = Color(0.15, 0.12, 0.18, 0.85)` çarpanını Shilda'ya uygular; erken odalarda ("uzaktan izleyen silüet") asanın, zambağın ve saç silüetinin okunabilirliğini doğrular.
  4. **Nötr Dama / Saf Void Zemin:** Yalnızca piksel kenarı denetimi için arka planı `#221B27` / `#2E2633` dama tahtasına çevirir.

#### 3) Canlı Diyalog Balonu ve Portre Madalyonu Değiştirici
- `character_lab.gd` başlangıçta `OS.set_environment("TORIMON_TEST", "1")` ve `OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")` bayraklarını kurar (`SaveManager` kayıt dosyalarını kirletmez) ve gerçek `res://scenes/ui/hud.tscn` sahnesini `LiveHudHost` altına bağlar.
- Klavye (`Alt+1` .. `Alt+7`, `Alt+0`) veya üst çubuk düğmeleriyle gerçek `DialogueManager.say(speaker, sample_line)` çağrılır ve yazı daktilosu anında tamamlanır (`DialogueManager.advance()`):

| Tuş | Konuşmacı Çağrısı | Tetiklenen Çerçeve & Portre (`dialogue_portraits.gd`) | Eşzamanlı Karakter Tepkisi | Test Edilen Uyum |
|---|---|---|---|---|
| `Alt+1` | `Noroi` | `dialogue_memory` + `portrait_noroi.png` | Shilda `observe`, Noroi `idle` | Noroi sprite saç/atkı/göz tonu ↔ portre & anı kutusu uyumu |
| `Alt+2` | `Noroi` *(whisper/sad)* | `dialogue_memory` + `portrait_noroi_sad.png` | Noroi `hurt[1]` / `idle` | Hüzünlü portre soğuk gri/kızıl dengesi |
| `Alt+3` | `Shilda` (`named=true`) | `dialogue_warning` + `portrait_shilda.png` | Shilda otomatik **`talk`** klibine geçer | Shilda sprite kül-beyaz saç & zambak ↔ yüksek çözünürlüklü portre uyumu |
| `Alt+4` | `@shilda:stern` | `dialogue_warning` + `portrait_shilda_stern.png` | Shilda **`warn`** → **`talk`** geçişi | Sert ifade portresi + uyarı pozu |
| `Alt+5` | `Shilda` *(whisper/sad)* | `dialogue_warning` + `portrait_shilda_sad.png` | Shilda **`grieve`** / **`human_idle`** | Yas/insan formu duygusal ton uyumu |
| `Alt+6` | `???` (`named=false`) | `dialogue_warning` + `portrait_unknown.png` | Shilda `silhouette` veya `observe` | İsim öncesi gizemli siluet madalyonu ↔ sahne silüeti |
| `Alt+7` | `X` / `X?` | `dialogue_warning` + `portrait_x.png` | Shilda `observe` (konuşmaz!) | Kurucu X portresi + `keeper_anim_audit` kuralı (`X` Shilda'yı konuşturmaz) |
| `Alt+0` | `""` *(Anlatıcı)* / Kapat | `dialogue_default` (portresiz, `TEXT_INSET = 0`) / Gizle | Normal oynatım | Diyalog kapalıyken ve anlatıcı kutusundayken tam ekran kompozisyon |

> **Kritik Yerleşim Özelliği:** Diyalog paneli ekranın üst/alt bölgesinde açıldığında karakterleri kapatıp kapatmadığı ve `640×360`, `1280×720`, `2400×1080` (`20:9` Android arm64 geniş ekran!) en-boy oranlarında portre madalyonunun (`MEDALLION_POS = Vector2(22, 52)`) sprite'larla nasıl dengelendiği tek tuşla görülür.

#### 4) `.tres` Dosyalarına Dokunmadan Canlı A/B Staging Hot-Swapper
`assets/` koruma kuralını delmeden aday görselleri motor içinde denemek için `character_lab.gd` üç farklı staging biçimini **bellek içi (in-memory) `SpriteFrames`** olarak yükler:
1. **Tam Sheet Modu (`docs/specs/refs/staging/shilda/keeper_sheet.png`):**
   - `res://assets/characters/keeper.tres` bellekte `duplicate(true)` ile klonlanır.
   - `Image.load_from_file(abs_staging_sheet_path)` + `ImageTexture.create_from_image(img)` ile yeni doku üretilir (`res://` import önbelleğine ihtiyaç duymaz!).
   - Klonlanan `SpriteFrames` içindeki tüm `AtlasTexture` karelerinin `.atlas` referansı tek döngüde yeni `ImageTexture`'a bağlanır (`region` dikdörtgenleri birebir korunur).
2. **Kare Klasörü Modu (`docs/specs/refs/staging/noroi/{normal,cursed}/<anim>/<NN>.png`):**
   - `noroi.tres` klonlanır; mevcut olan her `<anim>/<NN>.png` dosyası bellekte ilgili karenin yerine takılır. Henüz üretilmemiş animasyonlar otomatik olarak `Production` karesinde kalır (kısmi ilerleme testi!).
3. **Tekil Master Kare Modu (örn. `staging/shilda_astra/shilda_observe_a.png` veya `staging/shilda/master_00.png`):**
   - Henüz yalnız 1 kare (`observe[0]` veya `idle[0]`) üretilmişken bile tek PNG dosyasını `observe` klibinin 1. karesi olarak yükler; böylece **Aşama 3 İnsan Onay Kapısı** tek bir PNG ile tüm 6 odada ve diyalog altında çalışır!
- **Anlık Karşılaştırma Kontrolleri:**
  - `[Tab]`: **0 ms A/B Flip** — aktif animasyon adını ve `frame` indeksini sıfırlamadan `Production (assets/)` ile `Staging (docs/specs/refs/staging/)` arasında anında geçiş yapar. Göz, boy ve palet farkı aynı piksel konumunda yanıp sönerek belli olur.
  - `[Shift+Tab]`: **Yan Yana (Split Ghost) Modu** — `GhostCompareActor` düğümünü açarak `Production` Shilda ile `Staging` Shilda'yı aynı zeminde (`y=288`) yan yana oynatır.
  - `[R]` + **Otomatik Dosya İzleyici (`0.5 sn` `FileAccess.get_modified_time` yoklaması):** Aseprite veya Python post-process betiği staging PNG'sini diske kaydettiği anda Godot penceresi kapatılmadan sprite otomatik yenilenir.

#### 5) Headless & Otomatik Görsel Kanıt Dışa Aktarıcı (Contact Sheet + GIF + Oda Matrisi)
Her PR veya karakter iterasyonunun insan gözüyle incelenebilir standart kanıt üretmesi için iki katmanlı otomatik dışa aktarım kurulur:

> **Godot 4.7.2 Teknik İncelik (Headless Dummy Renderer vs Viewport Capture):**  
> Godot `--headless` bayrağıyla çalıştığında `Dummy` görüntü sürücüsünü açar; bu modda `Image` sınıfı (`load`, `blit_rect`, `get_pixel`, `save_png`) **%100 çalışır**, fakat GPU `Viewport.get_texture().get_image()` boş döner. Bu nedenle dışa aktarıcı iki mod sunar:
> - **Mod 1 — Saf Headless (`--headless`, GPU/ekran gerekmez, CI uyumlu):** `Image` birleştirici (compositor) ile `1×` ve `4×` tam Contact Sheet, taban/boy cetvelleri, palet kutuları, slop ısı haritası ve Python/Pillow (veya `ffmpeg`) üzerinden **gerçek FPS hızında animasyonlu `.gif` / kare dizisi** üretir.
> - **Mod 2 — Tam Sahne / Oda + Diyalog + Işık Yakalayıcı (`xvfb-run -a` veya ekranlı `--quit-after`):** `character_slop_capture.gd` ile aynı şekilde `character_lab.tscn` sahnesini gerçek GPU/Xvfb çerçeve tamponunda açar; 6 bölge × (Normal + Karanlık `CanvasModulate`) × 4 Diyalog konuşmacısı (`Noroi`, `Shilda`, `???`, `Kapalı`) kombinasyonlarını `Viewport` üzerinden PNG olarak kaydeder ve otomatik çıkar (`quit(0)`).

```bash
# 1) Saf Headless Contact Sheet + Animasyonlu GIF + JSON Linter Kanıt Paketi (GPU istemez):
export PATH="$HOME/.local/bin:$PATH"
TORIMON_TEST=1 godot --headless --path . \
  --script res://scripts/dev/character_lab_export.gd -- \
  --staging docs/specs/refs/staging/shilda/keeper_sheet.png \
  --out /tmp/trr_char_proof/iter_01
python3 scripts/dev/character_slop_linter.py \
  --character shilda \
  --input docs/specs/refs/staging/shilda/keeper_sheet.png \
  --export-gifs /tmp/trr_char_proof/iter_01/gifs \
  --report-json /tmp/trr_char_proof/iter_01/slop_report.json

# 2) Gerçek Oda + Karanlık Mod + Diyalog Kutusu Ekran Görüntüsü Matrisi (Xvfb veya Masaüstü):
export PATH="$HOME/.local/bin:$PATH"
TORIMON_TEST=1 xvfb-run -a godot --path . \
  res://scenes/dev/character_lab.tscn -- \
  --auto-capture-matrix \
  --staging-shilda docs/specs/refs/staging/shilda/keeper_sheet.png \
  --out /tmp/trr_char_proof/iter_01/rooms
```

Her çalıştırma aşağıdaki standart kanıt paketini üretir:
- `contact_sheet_4x.png` — Tüm animasyon satırları, kırmızı `feet_row` (`y=91`/`122`), camgöbeği/altın boy hedefleri (`74 px`/`89 px`) ve `Production vs Staging` A/B şeridi.
- `gifs/<char>_<anim>_4x.gif` — `SpriteFrames` içindeki gerçek FPS değerinde (`observe` 7 fps, `walk` 10 fps, `attack` 16 fps...) döngüsel GIF'ler (saç kaynaması ve `8→1` dikiş hatasını gizleyemez).
- `rooms/matrix_6regions_light_dark_dialogue.png` — 6 bölge, karanlık oda ışığı ve açık `DialogueBox` (`Noroi`, `Shilda`, `???`) kompozit kanıt tablosu.
- `slop_report.json` — Gate G1..G9 sayısal sonuçları (`PASS`/`FAIL`).

---

## 4. Test Planı, Regresyon Korumaları ve Kabul Kriterleri

Yeni bir karakter görselinin `staging/`'den `assets/characters/` dizinine terfi edebilmesi için hem **yeni anti-slop kapılarını** hem de **oyunun mevcut 3 kritik headless denetim betiğini** sıfır regresyonla geçmesi zorunludur.

### 4.1 Mevcut Denetim Betiklerinde Kırılmaması Gereken Kritik İnvaryantlar

Kod incelemesinde tespit edilen ve dikkatsiz bir sprite/spec güncellemesinin anında kıracağı **3 gizli kod sözleşmesi**:

1. **`thematic_canon_audit.gd` (`_check_art_bible()` & `_check_core_characters()`):**
   - **Gizli Tuzak (`satır 74–80`):** Betik `docs/specs/ENEMY_LORE_ART_BIBLE.md` içinde `"Sürünen"`, `"Fısıltı"`, `"Kopuk Bekçi"`, `"crawler"`, `"whisper"`, `"warden"`, `"1927"`, `"03:14"`, `"#221B27"`, `"#7E2D3A"`, `"#E1D3D1"`, `"YASAK"`, `"şövalye"`, `"halberd"` dizgelerinin varlığını zorunlu tutar! `BRIEF.md` uyarınca Shilda'nın törensel Guardian Staff istisnası bible'a işlenirken bu 14 anahtar kelimeden hiçbiri silinmemeli; `"YASAK"` başlığı düşmanlar (`şövalye`, `halberd`) için korunurken Shilda'nın törensel asası açıkça istisna olarak yazılmalıdır.
   - **Mevcut Kapsam & Genişletme:** Betik şu an `noroi.tres` (14 klip) ve `keeper.tres` (10 klip) isimlerini ve `keeper_sheet.png` `semi == 0` kuralını kontrol ediyor; ancak **`noroi_motion/**/*.png` için `semi == 0`, `neon_ratio <= 0.015` ve `unique_colors <= 26` kontrolü yapmıyor** (`1.153` rengin içeri sızma sebebi buydu!). `_check_core_characters()` fonksiyonuna hem Noroi hem Shilda için `unique_colors`, `neon_ratio` ve `feet_row` doğrulaması eklenecektir.

2. **`keeper_anim_audit.gd` (Zamanlama ve Durum Makinesi İnvaryantları):**
   - Betik yalnızca klip adlarını değil, **gerçek saniye cinsinden oynatım sürelerini** (`await create_timer(...)`) test eder:
     - `warn` tek-seferlik (one-shot, `loop = false`) olmak ve **`< 0.85 sn`** içinde bitip `talk` veya `observe`'a dönmek zorundadır (`6 kare / 8 fps = 0.75 sn` → `satır 74–82`).
     - `flower` tek-seferlik (`loop = false`) olmak ve **`< 1.10 sn`** içinde bitip `grieve`'e dönmek zorundadır (`6 kare / 6 fps = 1.00 sn` → `satır 98–101`).
     - `disappear` tek-seferlik (`loop = false`) olmak ve **`< 0.75 sn`** içinde bitip `keeper.visible = false` yapmak zorundadır (`5 kare / 8 fps = 0.625 sn` → `satır 119–120`).
     - `human_idle`, `observe`, `walk`, `talk` döngüsel (`loop = true`), `attack`, `grieve`, `dash` tek-seferlik (`loop = false`) kalmalıdır.
   - **Sonuç:** `keeper.tres` kare sayıları, FPS değerleri, `loop` bayrakları ve `AtlasTexture` bölgeleri (`832×1152` üzerinde `104×128` ızgara + `flower` için satır 4–6 sütun 6–7 yerleşimi) **hiç değiştirilmeden** yalnız `keeper_sheet.png` pikselleri güncellendiğinde `keeper_anim_audit.gd` %100 sıfır regresyonla çalışır.

3. **`ui_header_portrait_audit.gd` (`_keeper_spawn_checks()` & `_medallion_checks()`):**
   - **Ayak Satırı Kilidi (`satır 144–208`):** `keeper.tres` alfabetik ilk animasyonunun (`attack` veya ilk tanımlı klip `observe`) `0.` karesinden `_keeper_feet_row(spr)` okunur ve tüm `scenes/rooms/*.tscn` içindeki `keeper_*` noktalarında `absf(feet_world - floor_top) <= 2.0` doğrulanır. `keeper_sheet.png` üzerindeki taban satırı **`y = 122`** olarak kilitlendiğinde `feet_local = 0.0` çıkar ve tüm odalarda sıfır sapma garanti edilir.
   - **Portre ve Konuşmacı Kilidi (`satır 48–63, 211–235`):** `Noroi`, `Shilda`, `???`, `X`, `""` portre eşlemeleri ve `640×360`, `1280×720`, `2400×1080` çözünürlüklerinde `PortraitMedallion`'un diyalog paneli içinde taşmadan kalması otomatik doğrulanır.

---

### 4.2 Uçtan Uca Doğrulama Komut Matrisi (İzole Test Disiplini)

Kullanıcı kayıtlarını (`user://`) kirletmemek için tüm testler `TORIMON_TEST=1` ve `/tmp/trr_*` geçici çıktı dizinleriyle koşulur:

```bash
export PATH="$HOME/.local/bin:$PATH"
mkdir -p /tmp/trr_char_audit

# ADIM 1: Yeni Anti-Slop Piksel/Palet/Morfoloji/Oran Linter Kapısı (Gate A)
python3 scripts/dev/character_slop_linter.py \
  --character shilda \
  --input assets/characters/keeper_sheet.png \
  --palette data/meta/character_palettes.json \
  --tres assets/characters/keeper.tres \
  --report-json /tmp/trr_char_audit/shilda_gate_a.json

python3 scripts/dev/character_slop_linter.py \
  --character noroi \
  --input assets/characters/noroi_motion \
  --palette data/meta/character_palettes.json \
  --tres assets/characters/noroi.tres \
  --report-json /tmp/trr_char_audit/noroi_gate_a.json

# ADIM 2: Tema, Kanon, Yarısaydam Alfa ve Neon Oranı Denetimi
TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/thematic_canon_audit.gd

# ADIM 3: Shilda (Keeper) 10 Animasyon Durum Makinesi, Diyalog ve Savaş Geçiş Denetimi
TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/keeper_anim_audit.gd

# ADIM 4: Tüm Odalarda Ayak-Zemin Hizası (<=2px), Portre Madalyonu ve Konuşmacı Sözleşmesi Denetimi
TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/ui_header_portrait_audit.gd

# ADIM 5: Otomatik Contact Sheet, GIF ve 6-Bölge Canlı Oda/Diyalog Kanıt Paketi
TORIMON_TEST=1 xvfb-run -a godot --path . res://scenes/dev/character_lab.tscn -- \
  --auto-capture-matrix --out /tmp/trr_char_audit/visual_proof
```

---

### 4.3 Nihai Kabul Kriterleri (Definition of Done — `assets/` Terfi Kapısı)

Bir karakter güncellemesi (Shilda veya Noroi) yalnızca aşağıdaki **8 maddenin tamamı** sağlandığında tamamlanmış sayılır:

- [ ] **1. Sıfır Bulanık/Sızan Piksel:** `semi_transparent_pixels == 0` ve kilitli palet dışı renk sayısı `== 0` (`CIELAB ΔE == 0.0`; Noroi `1.153` renkten `≤ 24–26` renge, Shilda `≤ 28` renge kilitli).
- [ ] **2. Sıfır Dış Yetim Piksel ve Gürültü:** İzinli parçacık kareleri haricinde ana silüet dışında `0` kopuk piksel bileşeni (`exterior_stray_components == 0`); P3'teki havada asılı kırmızı/beyaz pikseller ve etek-saç benek çamuru tamamen yok.
- [ ] **3. Kesin Boy ve Kafa Oranı Uyumu:** `Noroi idle[0]` = `74 ± 1 px` (kafa `20..22 px`), `Shilda observe[0]` & `human_idle[0]` = `89 ± 2 px` taç-etek boyu (`216 / 179 ≈ 1.207`), baş/yüz kütlesi `17..20 px` (`1×` `640×360` çözünürlükte yüz, kızıl göz, sivri yapraklı kızıl zambak ve açık çemberli gümüş asa başlığı net okunur; Astra'daki `8–9 px` iğne-kafa yok).
- [ ] **4. Kesin Taban Satırı (`feet_row`) Cebiri:** Yere basan karelerde Noroi `feet_row == 91`, Shilda `feet_row == 122` (`feet_local == 0.0`).
- [ ] **5. Zamansal Tutarlılık (Sıfır Kaynama):** `observe`, `human_idle`, `talk` ve `idle` GIF kanıtlarında asa sapı, asa halkası, yüz ve zambak sabit; saç ve etek salınımı delik açmadan temiz piksel kümeleriyle hareket ediyor (`torso_median_x` titremesi `<= 1.0 px`).
- [ ] **6. Oda Atmosferi ve Diyalog/Portre Uyumu:** `character_lab.tscn` matrisinde tüm 6 bölgede, **Karanlık Oda (`CanvasModulate`)** altında ve `Noroi` / `Shilda` / `???` diyalog kutuları + portre madalyonları açıkken kontrast ve renk sıcaklığı kullanıcı tarafından onaylanmış.
- [ ] **7. Üç Mevcut Godot Denetimi Hatasız:** `thematic_canon_audit.gd` (`failures=0`), `keeper_anim_audit.gd` (`FAILURES=0`) ve `ui_header_portrait_audit.gd` (`failures=0`) eksiksiz geçiyor.
- [ ] **8. Aşamalı Onay Kuralına Uyum:** Master tek kare (`Gate A + Gate B`) kullanıcıdan açık onay almadan çoklu animasyon üretimine geçilmemiş.
