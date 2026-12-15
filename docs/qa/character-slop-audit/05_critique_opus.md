# 05 — Şeytanın Avukatı Çapraz İncelemesi (Critic 1 · Opus)

> **Konsey:** Noroi & Shilda Anti-Slop Consensus Council · **Tarih:** 2026-12-15
> **Girdiler:**
> - Raporlar: `01_art_proportions_astra.md`, `02_color_bubbles_neon.md`, `03_animations_code_opus.md`, `04_pipeline_testlab_carbon.md`.
> - Kanıt görselleri: `scale_and_palette_compare.png`, `live_awakening_noroi_dlg.png`, `live_awakening_shilda_dlg.png`.
> - Kanon ve kod: `docs/specs/refs/prompts/BRIEF.md`, iki tasarım panosu (Noroi ve Shilda), ilgili kod dosyaları (grep ile doğrulandı).
>
> **Kapsam:** Salt okuma.
> - `assets/`, `scenes/` ve `scripts/` dokunulmadı.
> - PixelLab/gflow kredisi harcanmadı (0).
> - Commit yok.
> - Yazılan tek dosya bu.

---

## 0. Hüküm

Dört rapor tek tek güçlü, ama birlikte tutarsız. Aynı soruya verdikleri cevaplar uyuşmuyor:

- **Kafa boyu:** üç farklı ölçüm protokolü ve üç farklı hedef var (14 / 17–20 / 20–22 px).
- **Renk tavanı:** dört farklı tavan var (16/20, ≤18, ≤24–28, ≤32).
- **Hale:** üç ayrı cevap var.
- **Palet:** iki ayrı "kanon" palet var.

Bunlardan en tehlikeli dördü şunlar:

1. **Neon `§5.1`, kanon hex değerlerini sessizce değiştiriyor.** Değişen sabitler: `VOID #221B27→#1C1624`, `IVORY #E1D3D1→#EAE2E4`, `PALE_LILAC #AB98A9→#B4A3BC`, `CRIMSON #7E2D3A→#8A2B3C`, `DARK_RED #521D29→#4E1B28`. Buna ek olarak, Astra ve Carbon'un `#221B27` outline'ına rakip bir `ABYSS_OUTLINE #15101A` öneriyor. Bu, kanon kaymasıdır ve kabul edilemez.
2. **Carbon'un hibrit akışı, 42 dinamik kareyi 7–9 AI anahtar pozla çözmeyi vaat ediyor.** Bu, kaçmaya çalıştığımız puppet-rig slop'un ta kendisi. "≤11–15 kredi, tek gün" iddiası, eş zamanlılık 1'i, retry'ları ve insan onay kapılarını yok sayıyor.
3. **Astra'nın 14/15 px kafası panoya sadakat değil.** 74 px'lik figürde yüz bütçesini iflas ettiren bir uzlaşma bu. Astra'nın kendi A/B staging'i de kendi spec'ini tutturamadı: kafalar ~8–10 px çıktı.
4. **Neon'un GOLD → ROSE_BRONZE global alias'ı denetimleri kırmıyor (grep ile doğrulandı), ama oynanışı kırıyor.** `dial_puzzle.gd:194` aktif kadran ipucu soluklaşıyor. Neon'un listesinde `title_screen.gd` hiç yok. `interact_glow.gd:12` literal olduğu için alias oraya ulaşamıyor.

**Konsey önerimin özü:**

| Konu | Öneri |
|---|---|
| Noroi | Bu tur dokunulmaz (BRIEF). Stilize kafa korunur. |
| Shilda | 89 px, kafa 17–18 px, sprite'a gömülü hale yok, halka asada. |
| Portre | Option A, ama 60×60 ve texel-snapped shader ile. |
| GOLD | Kapsamlı göç; global alias yok. |
| Üretim | P0 kod ve Lab önce gelir; sonra Shilda master; sonra dalgalı genişleme. |

---

## 1. Raporlar Arası Çelişkiler ve Stres Testleri

### 1.1 Kafa boyu: üç ölçü, üç hedef, sıfır protokol

| Kaynak | Noroi kafa | Noroi oranı | Shilda kafa | Shilda oranı | Not |
|---|---|---|---|---|---|
| Mevcut sprite (`01` Astra, head–chin) | ~19 px | ~1:3.9 | ~19 px | ~1:4.7 | Shilda bugün 98 px yüksek (hale dahil), 89 px bütçeyi 9 px aşıyor |
| Mevcut sprite (`04` Carbon) | ~22 px | ~1:3.4 | — | — | **Aynı kare, 3 px fark** |
| `01` Astra hedefi | 14 px | 1:5.29 | 15 px | 1:5.93 | — |
| `04` Carbon G8-SCALE | 20–22 px | 1:3.3–3.7 | 17–20 px | 1:4.4–5.2 | Carbon chibi'yi koruyor |
| Astra A/B staging (gerçekleşen) | — | — | ~8–10 px | ~1:9–10 | Prompt: "head about one seventh of body height" |
| Tasarım panoları | ~9–10 px (74 px'e ölçeklenince) | ~1:7.5–8 | ~10 px (89 px'e ölçeklenince) | ~1:8–9 | Moda illüstrasyonu oranı |

**Bulgu 1 — Panoya sadakat kafa oranından gelmez.**
- Panoların 7.5–9 kafa oranı 74 px'te ~9–10 px kafa demek. Bu, Astra A/B'de gördüğümüz "toplu iğne başı" hatasının ta kendisi.
- Astra'nın 5.29/5.93 oranı zaten panodan uzaklaşan bir uzlaşma. Yani "pano-sadık oran" iddiası her durumda yanlış.
- Sadakat **kostüm, siluet ve paletten** gelmeli:
  - Noroi: kömür rengi yırtık ceket, bordo atkı, kemerler.
  - Shilda: gotik siyah-bordo elbise, halka-haç-kristal asa.

**Bulgu 2 — 14 px kafada yüz bütçesi iflas eder.**
- 14 px kafada yüz (kaştan çeneye) ~8 px kalır. Göz satırı 1–2 px olur, kırmızı iris 1 tek piksele düşer.
- Astra aynı raporda, `player_controller.gd:885`'teki `face_direction` tam-flip hatası için yöne göre yüz varyantı (iris anatomik sağda kalsın) istiyor. 1 px'lik iriste yöne göre varyant okunmaz. **Astra'nın iki önerisi birbirini iptal ediyor.**
- 17–18 px kafada yüz ~10–11 px, göz 2–3 px olur; 2×2 kırmızı iris mümkündür.

**Bulgu 3 — Astra'nın staging'i kendi spec'ini çürütüyor.**
- "Başın boyu gövdenin yedide biri" promptu, 89 px'te ~13 px kafa ister.
- Model 8–10 px üretti. Bu sapma, AI'ın "elegant / tall" kelimelerini moda oranı olarak okuduğunu gösteriyor.
- Prompt-tabanlı oran kontrolü güvenilmez. Oran **linter ile ölçülmeli**, prompt ile değil.

**Bulgu 4 — Ölçüm protokolü yok; G8 kapısı bu haliyle kullanılamaz.**
- Astra 19 px, Carbon 22 px ölçüyor. Muhtemel fark, saçın/tepe tutamının dahil edilip edilmemesi.
- G8, protokol yazılmadan bağlayıcı olamaz. Bağlayıcı protokol (bkz. §4 K1):
  - kafa = tepe kafatası pikselinden çene alt pikseline (saç tutamı, şapka, hale ve asa hariç);
  - ölçüm `idle[0]` / `observe[0]` üzerinde, 8× büyütülmüş kırpımda yapılır;
  - değer `data/meta/character_palettes.json` içine (ya da G8 tanımına) yazılır.

**Hitbox ve oda stres testi:**
- **Boylar sabit** (Noroi 74±1, Shilda 89±2). Oda propları ve kapılar bu boylara göre çizildiği için kafa oranı tartışması oda oranlarını **etkilemez**; yalnız sprite içi bütçeyi etkiler.
- Noroi `18×36` gövde kutusu figürün ~%49'u. Kafa küçülseydi gövde ve bacaklar uzar, `18×36` dışında "görsel olarak vurulan ama hitbox dışı" alan oluşurdu. Noroi bu tur dokunulmadığı için şimdilik konu dışı.
- Shilda `28×56` gövde ve `36×64` blocker ölçüleri, 19→17–18 px kafa değişiminden pratikte etkilenmez.
- **Asıl oda riski genişlik:**
  - Astra A'da asa kolu öne uzanıyor (h=96, öne taşan kol). Bu silüet, Carbon'un "genişlik ≤92 px" kuralını ve `36×64` blocker ile görsel uyumu zorlar.
  - Asa **gövdeye dikey** taşınmalı; asa tepesi y 22–31 aralığında ve `crown_y`'nin üstünde kalmalı (Carbon G8 kuralı; korunuyor).

### 1.2 Hale: dört kaynak, üç cevap

| Kaynak | Human form | Guardian form |
|---|---|---|
| `01` Astra | Hale yok | Hale yok, halka asaya taşınıyor |
| `02` Neon §3.3 | Hale yok | **Hale var** |
| Shilda panosu (yalnız Human) | **Hale yok**; halka asada | — |
| Noroi panosundaki boy paneli | — | "Shilda (Guardian Form) 216 cm" silüetinde **güneş/hale halkası** var |
| `BRIEF.md` | Panoya uyulacak | Açık yasak yok. Ama Cursed Noroi mühür halesinin **sprite'a gömülmemesi** ilkesi var. |

**Hüküm: Sprite'a gömülü hale yok, hiçbir formda.** Gerekçeler:

1. **Bütçe.** Mevcut `observe#0` 98 px (y=25..122), `human_idle#0` 87 px. Aradaki 11 px'in tamamına yakını hale. Hale, 89±2 bütçesini tek başına patlatıyor.
2. **Rig gerçeği.** `keeper.tres` tek bir SpriteFrames: 10 animasyon, 9 atlas satırı. Form değişimi (form swap) sistemi yok. Guardian halesi gömülürse ya her klip iki kez çizilir, ya da Human anında hale görünür. İkisi de kabul edilemez.
3. **Slop kaynağı.** `disappear`'da havada asılı kalan hale, portrelerdeki dikenli hale ve canlı ekrandaki dikenli silüet, mevcut slop izlenimine en çok katkı yapan tek öğe.
4. **Tutarlılık.** BRIEF Noroi'nin mühür halesini "ayrı efekt, sonra" diye ayırdı. Aynı ilke Shilda'ya da uygulanmalı.

**Guardian halesi istenirse** ayrı bir runtime aura node'u olur: Noroi mühürüyle aynı sistem, ayrı ışık katmanı, palet-kilitli ve kare-hizalı. Bu bir **kullanıcı kararı**dır (bkz. §4 S1). Neon §3.3 bu haliyle reddedilir.

### 1.3 Portre: Option A (64×64 piksel) mi, Option B (yüksek çözünürlüklü, panoya uygun) mu?

**Aperture gerçeği (kodla doğrulandı):**
- `portrait_medallion.gd` 68×68 boyutunda ve portre `TextureRect` her kenardan 4 px içeride. Yani **açıklık 60×60 mantıksal = 180×180 fiziksel**.
- `STRETCH_KEEP_ASPECT_COVERED` ve `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` kullanılıyor; `dialogue_portraits.gd:44,55` mipmap üretiyor (kaynak 256×256).

**Neon'un Option A'sı yazıldığı haliyle iki yerden çöker.**

1. **Boy tamsayıya oturmaz.**
   - 64→60 = 0.9375×, 72→60 = 0.833×. `KEEP_ASPECT_COVERED` hem kırpar hem tamsayı olmayan bir oranda yeniden örnekler. Sonuç: düzensiz piksel ızgarası (pixel-art katliamı).
   - **Doğru boy tam 60×60**: 1:1, fiziksel 3×. Ya da inset değiştirilmeli; ama inset'i değiştirmek `ui_header_portrait_audit.gd:48-63` ve `211-235` medalyon sığma kontrollerine dokunur.
2. **Filtre uyumsuzluğu yalnız texture filtresiyle çözülmez.**
   - `NEAREST` ve mipmap'siz yükleme şart, ama yetmez. Medalyon shader'ı şunları yapıyor:
     `c.rgb *= 1.0 - smoothstep(0.5,1.0,r)*vignette; c.a *= 1.0 - smoothstep(0.95,1.0,r);`
   - `canvas_items` stretch altında bu ifadeler **fiziksel fragment başına** hesaplanır. Yumuşak gradyan 3×3 texel'in içinden geçer ve kenarda/vinyette mixel üretir.
   - Neon §5.6 `vignette = 0.25`'i **koruyor**. Yani Option A, kendi "temiz piksel" vaadini kendi shader'ıyla bozuyor.
   - Gerekli düzeltmeler:
     - texel'e kilitli UV: `vec2 uv = (floor(UV * 60.0) + 0.5) / 60.0;` ve `r` bundan hesaplanır;
     - alpha için `step` (yumuşak geçiş yok);
     - `vignette = 0.0` (ya da 60 texel'e kuantize edilmiş, palet-içi bir koyulaştırma);
     - `draw_arc(..., true)` antialias'lı iki halka (`PALE_LILAC` 1.5 px, `GOLD_DIM` 1.0 px) kaldırılmalı, yerine piksel çizimli çerçeve texture'ı gelmeli.

**Option A ifade kaybeder mi?** Sanıldığı kadar değil:
- 60 px'lik büstte yüz ~28–32 px, göz 3–4 px, kırmızı iris 2×2 olur. Nötr/hüzünlü/öfkeli farkı kaş ve ağız ile okunur.
- Bugünkü "detay" zaten yanılsama. 256 px kaynak 180 fiziksel px'e `LINEAR` ve mipmap ile iniyor (0.70×). Canlı ekran görüntülerinde portreler bulanık, mor-gri (Noroi) ve pembe (Shilda) lekeler olarak okunuyor.
- **B'nin detay avantajı bu medalyonda büyük ölçüde hayali.** B ayrıca karma çözünürlük sorununu kalıcı kılar: 3× tıknaz pikseller ile pürüzsüz illüstrasyon aynı karede kalır.

**Yıkıcı tint:**
- Noroi `Vector3(0.9,0.94,1.05)`, Shilda `Vector3(1.05,0.94,0.9)`. Tint `Vector3.ONE` olmalı (sıfır yıkıcı tint).
- Konuşmacı vurgusu tintle değil, çerçeve parlaklığı veya 1 px'lik vurgu halkasıyla yapılmalı.
- Neon'un opak zemin fikri doğru. Ama zemin rengi yeni bir token olarak eklenmeli; `VOID` yeniden tanımlanmamalı.

### 1.4 GOLD / GOLD_DIM kaldırma: denetim kırılmıyor, oynanış kırılıyor

**Öncül YANLIŞ: denetimler kırılmıyor.**
- `ui_header_portrait_audit.gd`, `thematic_canon_audit.gd` ve `keeper_anim_audit.gd` içinde `GOLD`, `GOLD_DIM`, `#C79E4C`, `TargetChip` ya da rozet referansı yok (grep ile doğrulandı).
- Renkle ilgili tek satır `ui_header_portrait_audit.gd:152`: `img.get_pixel(x, y).a > 0.1`. Bu bir alpha kontrolü.
- GOLD'u kaldırmak hiçbir denetimi kırmaz.

**Asıl risk, Neon'un kapsamının eksik olması.**
- `Palette.GOLD` 6 dev-dışı script'te 33 kez geçiyor: `hud_controller.gd`, `hud_touch_button.gd`, `dial_puzzle.gd`, `interact_glow.gd`, `portrait_medallion.gd`, `title_screen.gd`.
- Neon **`dial_puzzle.gd` ve `title_screen.gd`'yi hiç denetlememiş**.

**Oynanış regresyonları:**
- **`dial_puzzle.gd:194` — aktif kadran ipucu:**
  - Kod: `if _trial_index == i: modulate = Palette.GOLD; elif _solved: SOLVED_GREEN; else Color(1,1,1,1)`.
  - `modulate` çarpımsaldır. GOLD `(1.0,0.82,0.5)` beyaz kadranı belirgin sarıya boyar. ROSE_BRONZE `(0.83,0.71,0.65)` ise beyaz kadranı **hafif bej bir kararmaya** çevirir; yanındaki beyaz kadranlardan zor ayrılır.
  - Bu, bulmaca okunurluğunda gerçek bir regresyon.
- **Diğer yerler:**
  - `dial_puzzle.gd:34` — stand dikdörtgeni.
  - `title_screen.gd:249` — Güncelle düğmesi fontu.
  - `title_screen.gd:377` — "BÖLÜM I SONU ✓".
  - `title_screen.gd:380` — oda adı kartı.
  - `title_screen.gd:452` — sıcak toz partikülleri.
  - Bu yerlerin hiçbiri karanlık modda test edilmedi.
- **`interact_glow.gd:12`:** `&"normal": Color(1.0, 0.82, 0.5)` literal (sabit bağlamı). `const GOLD := ROSE_BRONZE` alias'ı buraya **ulaşmaz**. Sonuç: yarım göç; aynı ekranda iki farklı "vurgu" tonu.

**Kanon hex yeniden değerlemesi (en ağır bulgu):**
- `thematic_canon_audit.gd:74-80`, bible metninde `"#221B27"`, `"#7E2D3A"` ve `"#E1D3D1"` dizgilerini arıyor.
- Neon'un önerdiği gibi `palette.gd` değerleri değişir ama bible değişmezse, denetim **geçer** ama kod ile kanon ayrışır.
- Denetim `palette.gd`'yi değil bible metnini okuyor. Yani bu kayma sessizdir; yakalanmaz. Kırılan bir denetimden daha kötüdür.
- **Kural:** kanon token'lar (`VOID`, `DEEP_STONE`, `STONE`, `PALE_LILAC`, `IVORY`, `CRIMSON`, `DARK_RED`) değer değiştirmez. Yeni token'lar (`ROSE_BRONZE`, `SPECTRAL_SLATE`, `ROSE_BRONZE_DIM`, zemin token'ı) **eklenir**.
- `ABYSS_OUTLINE #15101A` reddedilir; outline `#221B27` olarak kalır. Ancak Lab'da kanıtlanmış bir okunurluk kaybı olursa yeniden açılabilir.

**TargetChip kontrastı (hesaplandı, WCAG bağıl parlaklık):**

| Çift | Kontrast | Not |
|---|---|---|
| ROSE_BRONZE `#D4B4A6` / VOID `#221B27` | ~8.7:1 | Neon'un `0.85` alfasıyla ~6.6:1. Yeterli. |
| GOLD `#FFD180` / VOID | ~11.7:1 | Bugünkü değer. |
| ROSE_BRONZE / IVORY `#E1D3D1` | **~1.33:1** | GOLD'u IVORY metinden ayıran şey parlaklık değil kroma (sarı ton). ROSE_BRONZE düşük kromalı; IVORY metne bitişik çerçeve metinden **ayrışmaz**. |

TargetChip için sonuç: ya 2 px çerçeve ile ağırlık farkı, ya ROSE_BRONZE dolgu üzerinde VOID metin, ya da hedef vurgusu için `CRIMSON` ailesi. Lab karanlık modunda doğrulanmalı.

**Neon'un doğru bulduğu ve korunan kararlar:**
- Etkileşim etiketi scrim'i `Color("#19141F",0.84)`. Canlı ekran görüntülerinde beyaz "Kırık Anı Parçası · oku" yazısı iki karakterin üstüne biniyor; bu bulgu doğrulandı.
- `Dialogue/Continue` için `texture_filter=5→0`.
- HUD flaş tavanı (`*1.75/1.9` → `Color(1.22,1.12,1.15,1.0)`).
- Keeper flaşları ≤1.32.

### 1.5 Carbon'un hibrit ≤11–15 kredi akışı: gerçekçi mi?

**Statik döngüler, 0 kredi, alt-parça kaydırma** (`observe` 8, `human_idle` 8, `talk` 6, `disappear` 5):
- `observe`, `human_idle` ve `talk` için **kabul**. Nefes, etek salınımı ve göz kırpma alt-parça kaydırmaya uygundur.
- **`disappear` için RED.** `03`'te `disappear`'ın gürültü olduğunu (P0) bulmuştum. Alt-parça kaydırmayla yapılan bir çözülme ya yine gürültü olur ya da parçalar halinde kayan bir kukla.
  - Doğru yol: onaylı master'dan **deterministik dither-dissolve**. Bayer eşiği ile kare kare piksel silinir; 0 kredi, palet-kilitli.
  - `keeper_anim_audit.gd`'nin `disappear < 0.75 s` kuralı korunur.

**Dinamik klipler** (`walk` 8, `attack` 8, `grieve` 8, `warn` 6, `dash` 6, `flower` 6 = 42 kare), 7–9 AI anahtar poz ile:
- Bu, AI anahtar başına **4.7–6 kare** demek. Ara karelerin ~%80'i sentezlenmiş olur.
- Sentezlenen ara kare = puppet-rig slop. Uzuvlar katı parçalar halinde kayar, etek ve pelerinde ikincil hareket olmaz, ağırlık aktarımı olmaz.
- Asgari dürüst anahtar sayıları:

| Klip | Asgari anahtar | Hangileri |
|---|---|---|
| `walk` | 4 | contact-L, passing, contact-R, passing |
| `attack` | 4 | anticipation, extreme, contact, recover |
| `grieve` | 3 | — |
| `warn` | 2 | — |
| `dash` | 2 | — |
| `flower` | 3 | — |
| **Toplam** | **18** | — |

- `walk` için **mirror yasak**. Shilda asimetrik: asa tek elde, kırmızı göz tek tarafta. Mirror ile walk'u 2 anahtara indirmek kanonu kırar.
- Gerçekçi toplam bütçe:
  - master: 1–3 iş;
  - dinamik anahtarlar: 18 iş;
  - %25–30 retry: ~5 iş;
  - **toplam: ≈24–26 iş**. Carbon'un ≤15'inin neredeyse iki katı.
- Dikkat: bu sayı Carbon'un kendi Path B tahminine (Shilda için 18–26 iş) yakınsıyor. **Hibritin tasarrufu, ara karelerin slop olmasına razı olunduğu ölçüde var.**

**"Tek gün" iddiası:**
- Deneme planının günlük tavanı 20 iş, eş zamanlılık 1.
- 24–26 iş fiziksel olarak en az 2 gün sürer. Üstüne her dalgada Gate B insan onayı gelir.
- Gerçekçi süre: **3–4 iş günü**.

**Kısıtlar:**

| # | Kısıt |
|---|---|
| H1 | Klip başına ayrı dalga; dalga başına kredi tavanı (§4 K7). Tavan aşılırsa dur, kullanıcıya sor. |
| H2 | İki AI anahtar arasında **en fazla 1** sentezlenmiş ara kare. Daha fazlası gerekiyorsa ya yeni AI anahtar alınır ya da el çizimi yapılır. |
| H3 | Ağırlık aktarımı olan klipler (`walk`, `attack`, `dash`, `grieve`) alt-parça kaydırma ile üretilemez. |
| H4 | Her klip Lab GIF'i ile onaylanır. G9 gövde medyan-x titremesi ≤1 px, G7 ayak kayması 0 (foot-skate yok), göz kilidi (iris anatomik sağda). |
| H5 | `keeper.tres` kare sayıları, FPS ve döngü bayrakları değişmez. `keeper_anim_audit.gd` `failures=0`. |

**Noroi requantize ("<5 dk, 0 kredi"):**
- 1.153 renkten ≤24'e en yakın renk eşlemesi şu sorunları doğurur:
  - kırmızı iris komşu bordoya kayar;
  - AA'lı kenarlar outline'a ya da gövdeye yanlış çöker;
  - 57 karede kare kare göz ve outline kontrolü gerekir.
- Script 5 dakika sürer, **doğrulama 1–2 saat**.
- BRIEF "Noroi bu tur dokunulmaz" diyor. Requantize bile **kullanıcı onayı** gerektirir.

### 1.6 Palet tavanı çatışması

| Kaynak | Kare başına | Sheet başına |
|---|---|---|
| `01` Astra | 16 | tavan 20 |
| `02` Neon | ≤18 (Noroi) | — |
| `04` Carbon | Shilda ≤24 | Shilda ≤28; Noroi Normal ≤24; Cursed ≤26 |
| `03` (ben) | ≤32 | — |

- **16 renk çok dar.** 104×128 hücrede şunlar gerekir: ten rampası (3), saç (3), elbise siyah-bordo (4–5), asa metali (2–3), kristal/kırmızı göz (2–3), outline (1). Bu 16'yı aşar. Sonuç: renkler birbirine ezilir, ton bantlaşır.
- **32 renk çok gevşek.** AI çıktısının yarı-saydam ve neredeyse aynı tonlu renklerine kapı açar (slop kapısı).
- **Bağlayıcı karar:**
  - kare başına ≤24, sheet başına ≤28;
  - `data/meta/character_palettes.json`'a karşı ΔE = 0;
  - palet `palette.gd`'nin **kanon** hex değerlerinden türetilir.

---

## 2. Kendi Raporuma (`03`) Öz-Eleştiri

1. **Oranı sorgulamadan varsaydım.** `03`'teki her anahtar poz tarifi chibi oranına göre yazıldı. Oran değişirse anticipation ve extreme tarifleri yeniden yazılmalı.
2. **"Requantize en son" kuralım yanlış sıralı.** Yeni sanat çizilecekse palet ilk günden kilitli olmalı. Carbon'un Stage 0 "palette lock" kuralı doğru, benimki yanlış. "En son requantize" yalnız **mevcut** Noroi kareleri için geçerli.
3. **≤32 renk tavanım gevşekti.** ≤24/28'e çekiyorum (§1.6).
4. **Sabitler mevcut sanata gömülü.** Bunları bulgu olarak listeledim ama parametreleştirilmesini şart koşmadım. Sprite ölçüsüne bağlı sabitler:
   - `STRIDE_PX` (koşu ayak kayması);
   - `CARRY_OFFSET (-3,-50)`;
   - `corpse.gd:66-69` `body_echo` 5 px yüzme ofseti;
   - `corpse.gd:566-610` yankı izi;
   - saldırı hitbox erimi (28×24);
   - `soul_slash_wave.gd` doğma yüksekliği.

   Hepsi sprite ölçüsünden türetilmeli ve `data/meta/animations.json` (ya da karakter JSON'u) üzerinden okunmalı. Aksi halde her sanat değişikliği sessiz bir oynanış regresyonu olur.
5. **Oran değişikliği stres testi (Noroi 1:5.29 senaryosu):**

   | Bileşen | Etki |
   |---|---|
   | 14 klip, 57 kare (`attack` 6, `carry_idle` 4, `carry_run` 4, `dash` 3, `death` 5, `fall` 3, `hurt` 2, `idle` 4, `interact` 4, `jump` 3, `land` 3, `push` 4, `run` 8, `soul_cast` 4) | Tamamı baştan çizilir |
   | `player_controller.gd:885` `face_direction` tam-flip | Yöne göre yüz varyantı gerekir. 14 px kafada iris 1 px olur ve varyant okunmaz. |
   | `18×36` gövde kutusu | Kalabilir. Ama kafa-tepe taşması ve bacak boyu değişir; Lab'da hitbox overlay ile yeniden doğrulanmalı. |
   | `CARRY_OFFSET`, `body_echo` ofseti, saldırı erimi, `soul_slash_wave.gd` doğma yüksekliği | Hepsi yeniden ölçülmeli |
   | `thematic_canon_audit.gd:29` `NOROI_ANIMS` | Klip eklenir/çıkarılırsa güncellenmeli |

   **Sonuç:** Noroi'yi bu tur yeniden oranlamak 0 krediyle değil, tam bir sprite ve gameplay-sabit dalgasıyla olur. BRIEF'in "Noroi dokunulmaz" kararı teknik olarak da doğru.
6. **Değişmeyen P0 kararları.** P0 zamanlama hataları sanattan bağımsız ve **ilk sırada** kalıyor:
   - `player_controller.gd:666` — saldırı hitbox'ı kare 0'dan itibaren aktif;
   - `keeper_controller.gd:1051-1060` — pençe, oynadığı tick'te isabet ediyor;
   - charge anticipation ters oynuyor;
   - `run` 1.45× hızla kayıyor (foot-skate).
7. **Açık yazmadığım bir oy.** `03`'te "yeni kafa oranı kararı yok" dedim, ama bunu açık bir oy olarak yazmadım. Burada §3 Oy 1'de yazıyorum.

---

## 3. Bağlayıcı Oy Tablosu

### Oy 1 — Noroi

| Alt eksen | Oyum | Reddedilen |
|---|---|---|
| Oran | **Stilize kafa korunur:** ~19–20 px (tepe→çene, saç hariç), ≈3.7–3.9 kafa. **Bu tur dokunulmaz** (BRIEF). İleride bir Noroi dalgasında yalnız gövde/bacak inceltmesi (≈4.0–4.2 kafa, kafa ≥18 px) yapılabilir. | 5.2–5.5 kafaya yeniden çizim |
| Normal / Cursed paleti | **Normal:** koyu kömür yırtık ceket ve bordo atkı. **Cursed:** soluk yıpranmış gri yırtık pelerin, kırmızı sigiller, yüz yarası. | Soluk Normal formu |
| Cursed yöntemi | **Ayrı sprite varyantı.** Aynı rig, aynı kare zamanlaması; bölge maskesiyle palet takası ve sigil katmanı ile üretilir. Mühür halesi **ayrı aura node**'u (BRIEF). | Runtime shader tint |

Gerekçe:
- **5.2–5.5 rebuild neden reddedildi:**
  - 74 px'te kafa 14 px'e iner ve iris tek piksel olur;
  - 57 karenin tamamı yeniden çizilir;
  - `face_direction` yeniden yazılır;
  - altı sabit yeniden ölçülür (§2.5);
  - bu tur BRIEF'e aykırı.
- **Cursed neden shader tint değil:**
  - Shader tint, koyu bir ceketi soluk bir pelerine çeviremez; bölgesel değer ters çevirme gerekir ve palet bozulur.
  - LUT ile palet takası rengi kusursuz değiştirir, ama panodaki Cursed farkı **silüet**tir (yırtık pelerin uçları) ve **işaret**tir (sigiller, yüz yarası). Silüet shader'la gelmez.
  - LUT shader yalnız lanetin bulaştığı **geçiş anının** efekti olarak eklenebilir.

### Oy 2 — Shilda

| Alt eksen | Oyum | Reddedilen |
|---|---|---|
| Form ve hale | **Tek form, sprite'a gömülü hale yok, halka asada.** 216 cm = **89±2 px**. Asa tepesi y 22–31 aralığında ve `crown_y`'nin üstünde; genişlik ≤92 px; asa gövdeye dikey. | Guardian'a gömülü hale + Human'da hale yok (Neon §3.3) |
| Kafa | **17–18 px hedef, 19 px üst sınır** (≈5.0–5.2 kafa) | 15 px (Astra) ve 20 px |

Gerekçe:
- **Hale (bkz. §1.2):**
  - hale bugün tek başına +9–11 px taşma yaratıyor;
  - `keeper.tres` tek sheet ve form takası yok;
  - hale en güçlü slop öğesi.
- **Kafa:**
  - 15 px, Carbon'un G8 tabanının altında. Yüz ~8–9 px kalır; kırmızı göz ve yöne göre yüz varyantı okunmaz.
  - 15 px, Noroi'nin 19–20 px kafasının yanında 0.75 oranı verir: aynı karede iki ayrı çizim stili gibi okunur (slop sinyali).
  - 17–18 px, 0.85–0.9 oranı verir: zarif ama aynı dünyadan.
- **Kalan risk:** iki karakterin farklı stilizasyonu. Lab'da yan yana 17 ve 19 px A/B'si zorunlu; karar kullanıcının.

### Oy 3 — Portreler

| Oyum | Reddedilen |
|---|---|
| **Option A, koşullu.** Tam **60×60**; `NEAREST`; mipmap yok; texel-kilitli shader (`floor(UV*60.0)+0.5`, `step` alpha); `vignette = 0`; antialias'lı `draw_arc` yerine piksel çerçeve; tint `Vector3.ONE`. AI ile üretilen 60×60 portreler de aynı linter'dan geçer. | Option B ve Neon'un 64/72 px Option A'sı |

Gerekçe:
- 64/72 px tamsayı olmayan oranda yeniden örnekler (§1.3).
- B, karma çözünürlük sorununu kalıcı kılar. 180 fiziksel px'lik açıklıkta detay avantajı hayali.
- B ancak Lab'da 60 px'lik ifadeler okunmazsa **ve** medalyon büyütülürse yeniden açılır.

### Oy 4 — Yürütme sırası

| Sıra | İş | Kredi |
|---|---|---|
| 1 | **P0 kod zamanlama düzeltmeleri** (`03`). Bu adımda sprite-bağımlı sabitler parametreleştirilir (§2.4). | 0 |
| 1′ | **Character Lab, linter (`scripts/dev/character_slop_linter.py`), `data/meta/character_palettes.json` ve diyalog/renk düzeltmeleri.** Diyalog/renk tarafı: medalyon shader'ı, scrim, kapsamlı GOLD göçü. 1 ile **paralel** yürüyebilir; dosyalar ayrık. | 0 |
| 2 | **Shilda master karesi**, ardından **kullanıcı onayı** (Gate B) | ≤3 |
| 3 | **Dalgalı genişleme** (§1.5, H1–H5) | Dalga başına tavan |
| 4 | **Noroi requantize**: yalnız kullanıcı onayıyla, kare kare göz ve outline kontrolüyle | 0 |

Dalgalı genişlemenin içeriği:

| Dalga | Klipler | Tavan |
|---|---|---|
| D1 | `observe`, `human_idle`, `talk` (alt-parça) ve `disappear` (dither) | 0 kredi |
| D2 | `walk`, `warn` | ≤8 |
| D3 | `attack`, `dash` | ≤8 |
| D4 | `grieve`, `flower` | ≤8 |

**Reddedilen: ücretli PixelLab aboneliğini beklemek.**
- Abonelik engel değil. İlk üç adım 0–3 krediyle yürür.
- Abonelik sorusu ancak D2'den sonra, deneme tavanı takvimi gerçekten tıkarsa açılır.
- Beklemek, kredi gerektirmeyen P0 oynanış hatalarını ve Lab'ı da durdurur; savunulamaz.

### Oy 5 — GOLD / GOLD_DIM göçü

| Oyum | Reddedilen |
|---|---|
| **Kapsamlı ve açık göç; global alias yok.** Yeni token'lar **eklenir**; kanon hex'ler **değişmez**. | `const GOLD := ROSE_BRONZE` global alias ve Neon §5.1'in kanon yeniden değerlemesi |

Kapsam:
- **ROSE_BRONZE ailesine açıkça taşınacaklar:**
  - medalyon iç halkası;
  - diyalog çerçevesi;
  - `hud.tscn` LineTop ve LineBottom;
  - rozetler (`CRIMSON_BRIGHT`);
  - TargetChip (2 px çerçeve ya da dolgu üzerine VOID metin);
  - HUD flaş tavanı.
- **Oynanış dikkat ipuçları ayrı bir `ATTENTION` token'ı alır:** `dial_puzzle.gd:194`, `dial_puzzle.gd:34` ve `title_screen.gd:249/377/380/452`. `ATTENTION` ya GOLD olarak kalır ya da Lab karanlık modunda doğrulanmış yeni bir değer alır.
- **`interact_glow.gd:12` literal'i:** göç sırasında açıkça güncellenir ve bir yorumla işaretlenir.

Gerekçe:
- Global alias aktif kadran ipucunu soluklaştırır.
- Başlık ekranı Neon'un listesinde yok.
- Literal'e alias ulaşmaz.
- Kanon yeniden değerlemesi, bible denetimini **sessizce** atlatır (§1.4).

### Oy 6 — Klipler

| Alt eksen | Oyum | Reddedilen |
|---|---|---|
| Shilda `flower` | **Korunur ve yeniden çizilir.** Bugünkü hali diğer satırların son sütunlarından derlenmiş bir kompozit; bunun yerine **kendi atlas satırı** olur. 6 kare / 6 fps = 1.0 s, yani `keeper_anim_audit.gd` sınırı olan 1.10 s'nin altında. Sonu `grieve`'e bağlanır. | Kesmek; genel bir "kneel" ile değiştirmek |
| Noroi final diz çökmesi | **Şimdilik `land` çömelme karesi tutulur.** 0 kredi, BRIEF'e uygun. Ayrı bir `kneel` klibi ileride, bir Noroi dalgasında yapılır. | Bu tur yeni klip |

Gerekçe — `flower`:
- Kesmek `keeper_anim_audit.gd` değişmezlerini kırar.
- Hikâye kancalarını da kırar: `corpse_manager.gd:120` (`kind = "flower"`), `keeper_controller.gd:334` (kilitleyen anim listesi) ve `:591-592` (`sprite.play("flower")`).
- Yas ritmi, çiçek bırakma anlamını taşıyor. Genel bir diz çökme bu anlamı siler.

Gerekçe — Noroi diz çökmesi:
- `03`'te `land`'in kesildiğini (P1) bulmuştum. En derin çömelme karesi **önce** düzeltilmeli; yoksa diz çökmesi yerine havada ezilme gibi okunur.
- Kare, `final_sequence.gd` içinde `sprite.frame` ve `stop()` ile tutulmalı. Sprite ölçeğini tween'leyerek sahte çömelme yapmak yasak.
- Yeni `kneel` klibi eklendiğinde `thematic_canon_audit.gd:29` `NOROI_ANIMS` ve `data/meta/animations.json` güncellenmeli.

---

## 4. Bağlayıcı Kısıtlar, Kabul Kapıları ve Açık Sorular

### 4.1 Kısıtlar ve kapılar

| # | Kural | Doğrulama |
|---|---|---|
| K1 | **Kafa ölçüm protokolü:** tepe kafatası → çene alt pikseli; saç tutamı, şapka, hale ve asa hariç; `idle[0]` / `observe[0]`; 8× kırpım. | Linter; değer JSON'a yazılır |
| K2 | **Boy ve kafa:** Noroi 74±1 / 19–20 px (değişmez). Shilda 89±2 / 17–19 px; asa tepesi y 22–31 ve `crown_y` üstünde; genişlik ≤92 px. | G8-SCALE (protokolle) |
| K3 | **Palet:** kare başına ≤24, sheet başına ≤28; `data/meta/character_palettes.json`'a karşı ΔE 0; outline `#221B27`; kanon hex'ler (`#221B27`, `#7E2D3A`, `#E1D3D1`, …) değişmez. | Linter G2/G3; `thematic_canon_audit.gd` `failures=0` |
| K4 | **Hale:** `crown_y`'nin üstünde, asa maskesi dışında opak piksel = 0. | Linter |
| K5 | **Portre:** 60×60; `NEAREST`; mipmap yok; texel-kilitli `step` maske; `vignette 0`; tint `Vector3.ONE`; piksel çerçeve. | 640×360, 1280×720 ve 2400×1080'de `ui_header_portrait_audit.gd` |
| K6 | **Animasyon:** AI anahtarlar arasında ≤1 sentez ara kare; G9 titreme ≤1 px; G7 ayak kayması 0; asimetrik karakterde mirror yok; `.tres` kare sayısı, FPS ve döngü bayrakları değişmez. | `keeper_anim_audit.gd`; Lab GIF; insan onayı |
| K7 | **Kredi:** master ≤3; D1 0; D2/D3/D4 dalga başına ≤8; **Shilda toplam tavanı 26 iş.** Aşılırsa dur, kullanıcıya sor. | Ajan defteri |
| K8 | **Sabitler:** `STRIDE_PX`, `CARRY_OFFSET`, `body_echo` ofseti, saldırı erimi ve `soul_slash_wave.gd` doğma yüksekliği sprite ölçüsünden türetilir ve veri dosyasından okunur. | Kod incelemesi; Lab hitbox overlay |
| K9 | **GOLD göçü:** global alias yok; `dial_puzzle.gd`, `title_screen.gd` ve `interact_glow.gd:12` açıkça ele alınır; aktif kadran ipucu Lab karanlık modunda ayırt edilebilir. | Lab ekran görüntüsü; grep `Palette.GOLD` |
| K10 | **Yayın kapısı (CLAUDE.md):** her yeni görsel `ENEMY_LORE_ART_BIBLE.md` ile doğrulanır ve `canon-art-critic` incelemesinden geçer. `TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/thematic_canon_audit.gd` → `failures=0`. | Denetim çıktısı |

### 4.2 Kullanıcıya açık sorular

1. **S1 — Guardian halesi:** Shilda'da hiç hale olmasın mı (önerim), yoksa ayrı bir runtime aura node'u mu olsun (Noroi mühürüyle aynı sistem, sprite'a gömülmez)?
2. **S2 — Shilda kafası:** Lab'da Noroi'nin yanında 17 ve 19 px A/B'si: hangisi "aynı dünya" gibi okunuyor?
3. **S3 — Gerçekçi bütçe:** Hibrit akışın dürüst tavanı ~24–26 iş ve 3–4 iş günü (Carbon'un ≤15 / tek gün tahmini değil). Bu kabul mü, yoksa D2'den sonra ücretli plan mı değerlendirilsin?
4. **S4 — Noroi requantize:** BRIEF "Noroi bu tur dokunulmaz" diyor. 0 kredili ≤24 renk requantize'ına (kare kare göz ve outline kontrolüyle) bu tur izin var mı, yoksa Noroi dalgasına mı ertelensin?
