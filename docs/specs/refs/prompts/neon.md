# Nano Banana 3 Sprite Üretim Önerisi — Shilda & Noroi (Neon)

> **Hedef Motor:** Godot 4.7.2 · 640×360 temel çözünürlük · `TEXTURE_FILTER_NEAREST` · Sert piksel sanatı (`0` yarı saydam piksel)  
> **Birincil Üretici:** Nano Banana 3 (`gflow_generate_image`, `model: "nano3"`)  
> **Yedek (Fallback):** PixelLab (`image_to_pixelart` / `image_to_pixelart_pro`, yalnızca fazla "boyanmış/painterly" gelen tekil kareleri kurtarmak için)  
> **Kanon & Denetim Kapısı:** `docs/specs/ENEMY_LORE_ART_BIBLE.md` + `scripts/dev/thematic_canon_audit.gd` (`failures=0`, `semi=0`, `neon_ratio <= 0.015`)

---

## 1. Tasarım Panoları ve Mevcut Sprite Görsel Analizi

İki resmi tasarım panosu (`docs/specs/refs/shilda_design_board.png`, `docs/specs/refs/noroi_design_board.png`) ile mevcut oyun içi sprite'lar (`assets/characters/noroi_motion/idle/00.png`, `attack/02.png`, `soul_cast/02.png`, `assets/characters/keeper_sheet.png`) bizzat incelenmiş ve aşağıdaki teknik tespitler çıkarılmıştır.

### 1.1 Mevcut Varlıklardaki Kritik Bulgular (Hat Tasarımını Etkileyenler)
1. **Gerçek Kare Sayıları vs `animations.json`:** `data/meta/animations.json` dosyası `noroi` için `interact: 3` ve `carry_idle: 2` yazsa da gerçek kaynak (`assets/characters/noroi.tres` ve `assets/characters/noroi_motion/`) her ikisinde de **4'er kare** barındırır (**toplam 14 animasyon, 57 kare**). `keeper.tres` ise 9 satırlık `832×1152` sheet üzerinde **10 animasyon, 69 kare** barındırır (`flower`, satır 4–6'nın 6. ve 7. sütunlarına paketlidir).
2. **Mevcut `noroi_motion/idle/00.png` Palet Kirliliği:** İncelemede mevcut Noroi karesinin **1.153 farklı opak renk** içerdiği (yumuşak/bulanık indirgeme izi) görülmüştür. Buna karşın `keeper_sheet.png` ilk hücresi yalnızca **27 temiz renk** içerir. Yeni üretim hattı her iki karakteri de **20–28 renkli kilitli gotik palet** standardına sabitleyecektir.
3. **Kesin Piksel Ölçekleri ve Taban Satırları:**
   - **Noroi (179 cm):** `96×96` hücre · görünür ayakta gövde boyu **`~74 px`** (`y = 18..91`) · ayak tabanı **`y = 91`** · `sprite_offset = (0, -44)`.
   - **Shilda (216 cm, oran `1.207`):** `104×128` hücre · görünür ayakta gövde boyu **`~89 px`** (`y = 34..122`; baş üstü halesi dahil `y = 20..122`, toplam `~98–103 px`) · etek/ayak tabanı **`y = 122`** · `sprite_offset = (0, -59)`.

---

### 1.2 Shilda Analizi (`shilda_design_board.png` + `keeper_sheet.png`)

**~89 px'de mutlaka yaşaması gereken kimlik unsurları:**
- **Uzun, hacimli kül-beyazı / soluk gümüş saç perdesi (`#E8E4EC` / `#C5BED0` / `#8E869B`):** Belin altına, neredeyse diz hizasına inen dalgalı katmanlı saç kütlesi. Yan profilde arkaya doğru akan bu açık renkli kütle, Shilda'nın bir numaralı siluet imzasıdır.
- **Koyu kızıl zambak (spider-lily) saç tokası (`#7E2D3A` / `#B85863`):** Sağ profile dönükken kameraya bakan baş yanında yer alan koyu kırmızı çiçek kümesi ve ince sarkan kızıl damlalar. 89 px'de gümüş saçın üzerinde net `4×5 px` kızıl odak olarak okunmalıdır.
- **Üç katmanlı gotik elbise kontrastı (yeni panonun en büyük yükseltmesi):** Eski `keeper_sheet.png` neredeyse düz koyu bir elbise sunarken, yeni pano üç net renk katmanı verir: (1) obsidyen/kömür iç gövde (`#221B27` / `#322A39`), (2) derin bordo/kızıl iç astar ve dikey yırtmaç vurguları (`#521D29` / `#7E2D3A`), (3) omuzlardan ve kol yenlerinden aşağı diyagonal sarkan **soluk fildişi-lila fırfırlı dış katmanlar** (`#AB98A9` / `#E1D3D1`). 89 px'de bu açık-koyu diyagonal şeritler kalın 2–3 px bloklar halinde korunmalıdır.
- **Bekçi Halesi (Satır 0–7) vs İnsan Formu (Satır 8):**
  - *Pano–Kanon Notu:* `shilda_design_board.png` metin kutusunda *"Human Form / ≈178 cm"* yazsa da `noroi_design_board.png` üzerindeki dünya ölçek grafiği (`Shilda Guardian Form: 216 cm`) ve `BRIEF.md` oyun içi boyu **216 cm (~89 px)** olarak kilitler.
  - Mevcut `keeper_sheet.png` satır 0–7 ve Noroi panosundaki ölçek silueti uyarınca **Bekçi animasyonlarında (`observe`, `walk`, `attack`, `grieve`, `talk`, `warn`, `dash`, `flower`, `disappear`) baş arkasında ince kızıl dikenli/yıldızlı hale korunur**; **`human_idle` (satır 8) ise halesizdir**.
  - *Asa (Guardian Staff) Kararı:* Panodaki yıldız-kristal asanın tüm animasyonlara zorlanması `grieve`, `flower`, `talk` ve `warn` el koreografilerini bozar ve 104 px genişlikte taşma yaratır. Bu nedenle temel sheet **elleri serbest** (mevcut `keeper.tres` koreografisiyle birebir uyumlu) kurgulanır; istenirse yalnızca `attack` / `warn` için opsiyonel asa varyantı tek cümleyle açılabilir.
- **Yüz ve Göz:** Soluk porselen ten (`#E1D3D1`), yan profilde `2–3 px` keskin koyu kızıl göz (`#7E2D3A` / `#B85863`), sakin/melankolik duruş.

**~89 px'de sadeleştirilmesi (elenmesi) gereken mikro detaylar:**
- Etek ucundaki 1 px'lik gümüş sarmaşık nakışları, ince bel zincirleri ve dantel gözenekleri downscale sırasında çamur/karıncalanma üretir → yerini temiz 1–2 px `#AB98A9` etek/kol şeritleri ve 2–3 px'lik kızıl haç/mücevher odak noktaları almalıdır.

---

### 1.3 Noroi Analizi (`noroi_design_board.png` + `noroi_motion/`)

**~74 px'de mutlaka yaşaması gereken kimlik unsurları:**
- **Dağınık, dikenli kül-beyazı saç (`#E1D3D1` / `#C5BED0` / `#8E869B`):** Kısa, kabarık, ense ve alın çevresine savrulan keskin üçgen tutamlar; üst göz kapağını hafifçe gölgeleyen kâkül.
- **KALICI KURAL — Sağ İris Her Formda Kırmızı (`#9E2B3B` / `#C8324A`):**
  - *Kritik Pano Tuzağı:* `noroi_design_board.png` ön büstte kırmızı göz izleyiciye göre sağda, 3/4 büstte ise sol yanakta/gözde kızıl mühürle görünür. **Sağa bakan yan profilde kameraya dönük olan tek göz Noroi'nin anatomik SAĞ gözüdür.** Dolayısıyla hem **Normal** hem **Cursed** tüm sağa bakan sprite'larda görünür gözün **kesinlikle kızıl-kırmızı** olduğu prompt'ta açıkça emredilmelidir.
- **Normal Form (Keşif / Temel):**
  - **Bordo / soluk kızıl boyun atkısı (`#7E2D3A` / `#521D29`):** Yeni panonun eski `noroi_motion` sprite'larından (gri atkı) ayrılan en belirgin renk imzası; koyu yakanın üzerine dolanır ve omuz arkasına kısa uç bırakır.
  - **Yıpranmış koyu kömür-obsidyen pelerin-palto (`#221B27` / `#322A39` / `#493F51`):** Alt etekleri testere/paçavra biçiminde yırtık, alt kenarlarında soluk kül-gri aşınma (`#AB98A9`) izleri taşıyan uzun ceket-pelerin; omuzda minik soluk bez yaması, göğüste koyu kahverengi deri çapraz kemer (`#4A3533`) + pirinç/gümüş toka ve bel çantası.
  - **Dar koyu pantolon + yüksek bağcıklı koyu deri çizmeler (`#322429` / `#221B27`):** 74 px'de tokalı ağır çizme silueti ve ayak tabanı `y = 91` kilidi.
  - **Saldırı bıçağı (`attack` / `soul_cast`):** Mevcut in-game referans (`attack/02.png`, `soul_cast/02.png`) ile uyumlu ince, hafif kıvrık kül-gümüş kısa bıçak/ritüel kılıcı (fantastik geniş kılıç kesinlikle yasak).
- **Cursed Form (Yükselmiş Lanet / Kritik Durumlar):**
  - **Ağarmış, parçalanmış kül-beyazı dış pelerin ve atkı (`#E1D3D1` / `#AB98A9`):** Normal formdaki koyu paltonun basitçe kırmızıya boyanması (palette-swap) **DEĞİLDİR** — dış pelerin ve atkı dramatik biçimde yırtık, soluk kül-beyazı/yıpranmış gri paçavralara dönüşür; omuz sargısında koyu kızıl nişangâh/haç mührü bulunur. İç tunik ve pantolon obsidyen-kömür (`#221B27`) kalır.
  - **Baş Üstü Kırık Kızıl Nişangâh Halesi:** `noroi_design_board.png` kanonuna uygun, başın hemen arkasında/üstünde süzülen kırık kızıl nişangâh/çember halkası (96×96 hücre içinde `y = 4..18` bandına sığacak kadar kompakt; neon değil koyu kızıl `#7E2D3A` / `#B53042`).
  - **Göz Altı Kızıl Mühür + Kızıl Lanetli Sağ El + İnce 1 px Kızıl Enerji İplikleri:** Sağ göz altında `2×3 px` koyu kızıl mühür, sağ elde koyu kızıl damarlı parıltı ve pelerin etrafında çok ince, **sert kenarlı opak** 1 px kızıl iplikler (yumuşak sis/glow kesinlikle yok; `neon_ratio <= 0.015` kuralına tam uyum).

**~74 px'de sadeleştirilmesi gereken mikro detaylar:**
- Çizme bağcık delikleri, ince metal zincirler, ceket düğmeleri, tılsım kartındaki yazılar → yerini sade 1–2 px pirinç toka noktaları, tek parçalı deri kemer bandı ve net yırtık etek dişleri almalıdır.

---

## 2. Ana Nano Banana 3 Prompt'ları, Referans Görseller ve Aspect Ratio

### 2.1 Ortak Teknik Kurallar (`gflow_generate_image` — `model: "nano3"`)
- **Arka Plan Rengi (`#00FF00` saf düz yeşil):** Magenta (`#FF00FF`) **kullanılmayacaktır**; çünkü her iki karakterde bordo, kızıl ve lila tonları baskındır ve magenta kenar sızıntısı (spill) kıyafet/göz/saç pikselleriyle karışır. Oyun paletinde sıfır yeşil bulunduğu için **düz mat `#00FF00` chroma-key yeşil** en temiz kesimi verir.
- **Aspect Ratio Seçimi:**
  - **4–8 karelik yatay şeritler:** `aspect: "16:9"` (tek satır yatay sprite strip).
  - **2–3 karelik kısa şeritler** (Noroi `hurt`, `jump`, `fall`, `land`, `dash`): `aspect: "4:3"` (16:9'da kalan aşırı yatay boşluk modelin fazladan hayalet kare üretmesine yol açar; 4:3 her kareye doğal 1:1.5 dikey çerçeve sunar).
- **Üretim Adedi (`count`):** Kritik Anchor şeritlerde (`observe`, `idle`) `count: 2` (en temiz ızgaralı çıktı seçilir); takip eden şeritlerde `count: 1`.
- **Ortak Stil Kilidi Bloğu (`[STYLE_LOCK]`):** Aşağıdaki teknik blok, tüm şerit prompt'larının sonunda birebir korunur:

```text
[STYLE_LOCK]
Strict 2D side-view gothic pixel art sprite strip for a retro dark-fantasy game, rendered in crisp chunky pixel blocks with a 1-pixel dark void (#221B27) outer outline, flat stepped cel-pixel shading, limited muted gothic color palette (no neon colors, no high-saturation glow), strictly zero anti-aliasing, zero blur, zero painterly brush strokes, zero gradients, zero semi-transparent mist or soft alpha glow. Solid flat uniform pure chroma-key green (#00FF00) background with NO floor line, NO ground shadow, NO cast shadow, NO grid lines, NO borders, NO labels, NO UI text, NO frame numbers. All sprites face strictly RIGHT, arranged in ONE single horizontal row with generous equal horizontal spacing so no limbs, hair, or capes touch between adjacent frames. Identical character scale, identical head-to-body ratio, and identical invisible horizontal foot baseline across every frame.
```

---

### 2.2 Shilda — Master Sprite Strip Prompt (Guardian Form + `human_idle` Farkı)

- **Model:** `nano3` (`gflow_generate_image`)
- **Aspect:** `16:9`
- **Referans Görseller (`reference_images`) — İlk Üretim (`observe` Anchor Şeridi):**
  1. `docs/specs/refs/shilda_design_board.png` *(resmi kostüm, yüz, saç, zambak toka ve renk kanonu)*
  2. `assets/characters/keeper_sheet.png` *(oyun içi piksel yoğunluğu, 104×128 oran, kızıl dikenli hale silueti ve yan-profil okunabilirliği)*
  3. `assets/characters/noroi_motion/idle/00.png` *(oyunun mevcut piksel ölçeği ve koyu kontur stili için yardımcı stil referansı — prompt'ta sadece stil/çizim yoğunluğu için kullanıldığı belirtilir)*
- **Sonraki Shilda Şeritleri (`walk`..`human_idle`):** `reference_images` listesinin 2. sırasına **onaylı 4× nearest Shilda Anchor Frame 00** görseli (`staging/shilda_anchor_4x.png`) yerleştirilir (bkz. Bölüm 3.1).

**Master Base Prompt (Guardian Form — English):**
```text
Create a single-row horizontal 2D pixel art sprite strip of {N} distinct animation frames showing the tall gothic guardian woman Shilda (from Image 1, matching the exact pixel-art density, side-view proportions, and spiky crimson head halo style of the sprite sheet in Image 2).

Character identity lock (must stay 100% consistent in every frame):
- Tall, slender, regal 216 cm silhouette (tall elongated graceful proportions, NOT chibi, NOT short), facing strictly RIGHT in true 2D side profile.
- Long voluminous flowing ash-white / pale silver-lavender hair (#E8E4EC, #C5BED0, #8E869B) cascading past her waist behind her back.
- Dark crimson lily hair ornament (#7E2D3A, #B85863) pinned on the right side of her head facing the viewer, with small crimson drop accents.
- Pale porcelain face (#E1D3D1) with a sharp 2-pixel dark crimson eye, calm melancholic expression.
- Floor-length multi-layered gothic gown faithful to Image 1 but simplified cleanly for ~89 px pixel art: obsidian-charcoal core dress (#221B27, #322A39), deep burgundy inner vertical panels (#521D29, #7E2D3A), and bold diagonal cascading pale off-white/lilac ruffled outer sleeves and overskirt drapes (#AB98A9, #E1D3D1). NO noisy micro-lace or tiny thin chains; keep trim as clean 1-2 pixel light bands and subtle crimson cross focal dots.
- Floating thin spiky dark-crimson ritual star-halo ring hovering directly behind and slightly above her head (matching Image 2), hands empty/free (no staff).

Animation sequence (left to right, {N} frames, evenly spaced in one horizontal row, aligned on one flat invisible floor line):
{ANIMATION_BEATS}

[STYLE_LOCK]
```

> **`human_idle` Varyant Farkı:** Yukarıdaki bloktan *"Floating thin spiky dark-crimson ritual star-halo..."* satırı çıkarılır ve yerine şu satır konur:
> `NO floating halo above or behind her head (mortal human state — the halo is completely gone), hands empty and relaxed at her sides, hair resting calmly and slightly heavier down her back.`
> *(Not: `shilda_human_asset_spec.md`'deki 1927 tuniği yerine kullanıcı onaylı `shilda_design_board.png` "Human Form" elbisesi esas alınmıştır; istenirse ayrı bir final sahne sheet'i için tunik varyantı üretilebilir.)*

---

### 2.3 Noroi — Normal Form Master Sprite Strip Prompt

- **Model:** `nano3` (`gflow_generate_image`)
- **Aspect:** `16:9` (4–8 kare) veya `4:3` (2–3 kare)
- **Referans Görseller (`reference_images`) — İlk Üretim (`idle` Anchor Şeridi):**
  1. `docs/specs/refs/noroi_design_board.png` *(yalnız sol taraftaki **NOROI — NORMAL** tam boy tasarım + 3/4 büst)*
  2. `assets/characters/noroi_motion/idle/00.png` *(mevcut oyun içi 96×96 karedeki ~74 px gövde oranları, yan-profil duruşu ve bıçak/piksel yoğunluğu referansı; gri atkı yerine panodaki bordo atkının kullanılacağı prompt'ta açıkça vurgulanır)*
- **Sonraki Noroi Normal Şeritleri:** 2. sıraya **onaylı 4× nearest Noroi Normal Anchor Frame 00** (`staging/noroi_normal_anchor_4x.png`) eklenir.

**Master Base Prompt (Noroi — Normal — English):**
```text
Create a single-row horizontal 2D pixel art sprite strip of {N} distinct animation frames showing the male protagonist Noroi in his NORMAL (Base / Exploration) form from the left side of Image 1, matching the ~74 px side-view pixel-art proportions and chunky sprite readability of Image 2.

Character identity lock (must stay 100% consistent in every frame):
- Lean, agile 179 cm young wanderer build, facing strictly RIGHT in true 2D side profile.
- Messy, spiky, layered ash-white / pale silver-gray short hair (#E1D3D1, #C5BED0, #8E869B) with bangs slightly shadowing the brow.
- CRITICAL EYE RULE: Because he faces right, his visible anatomical RIGHT eye MUST be a sharp crimson-red iris (#9E2B3B / #C8324A) in every single frame (never gray or hidden unless eyes close in death).
- Muted dark maroon / burgundy scarf (#7E2D3A, #521D29) wrapped around his high dark collar (strictly maroon as in Image 1 Left, NOT gray).
- Weathered tattered dark charcoal/obsidian long coat-cloak (#221B27, #322A39, #493F51) with jagged frayed hems and pale weathered-gray bottom edge wear (#AB98A9), a small pale cloth cross patch on the right shoulder sleeve, dark brown leather cross-chest belt straps with aged bronze/silver buckle (#4A3533, #8A7668) and small waist pouch.
- Dark charcoal fitted trousers tucked into tall dark laced combat boots with subtle buckle straps.
- NO floating halo, NO red curse tendrils, NO glowing red hand, NO white cloak (strictly the dark NORMAL exploration form).

Animation sequence (left to right, {N} frames, evenly spaced in one horizontal row, aligned on one flat invisible floor line):
{ANIMATION_BEATS}

[STYLE_LOCK]
```

---

### 2.4 Noroi — Cursed Form Master Sprite Strip Prompt

- **Model:** `nano3` (`gflow_generate_image`)
- **Aspect:** `16:9` (4–8 kare) veya `4:3` (2–3 kare)
- **Referans Görseller (`reference_images`) — İlk Üretim (`idle` Cursed Anchor):**
  1. `docs/specs/refs/noroi_design_board.png` *(orta kısımdaki **NOROI — CURSED** tam boy tasarım + ön/3/4 büst)*
  2. `staging/noroi_normal_anchor_4x.png` *(Normal formun kilitli siluet, boy, kafa/gövde oranı ve çizme hizası — böylece Normal ↔ Cursed geçişinde karakterin boyu/kafası 1 px bile zıplamaz!)*
  3. `assets/characters/noroi_motion/idle/00.png` *(oyun içi piksel yoğunluğu)*

**Master Base Prompt (Noroi — Cursed — English):**
```text
Create a single-row horizontal 2D pixel art sprite strip of {N} distinct animation frames showing the male protagonist Noroi in his CURSED (Heightened Curse) form from the center of Image 1, keeping the EXACT same body height, head ratio, boot placement, and pixel-art density as the locked Normal sprite in Image 2.

Character identity lock (must stay 100% consistent in every frame):
- Exact same lean 179 cm silhouette and spiky ash-white hair (#E1D3D1, #C5BED0, #8E869B) as Image 2, facing strictly RIGHT in true 2D side profile.
- CRITICAL EYE & SIGIL RULE: Visible anatomical RIGHT eye is sharp glowing crimson-red (#B83244) with a tiny crisp 2-pixel dark crimson crosshair sigil mark right beneath the right eye on his pale cheek.
- TRANSFORMED CLOAK (NOT a recolor): Heavily shredded, bleached ash-white / pale weathered-gray tattered cloak and neck scarf (#E1D3D1, #C5BED0, #AB98A9) with ragged fluttering tails and a small dark crimson crosshair sigil stamped on the shoulder wrap.
- Inner tunic and trousers remain obsidian-charcoal (#221B27, #322A39) with dark brown leather waist belt, pouch, metal buckles, and tall dark laced boots matching Image 2.
- Compact broken dark-crimson ritual crosshair-halo ring (#7E2D3A, #B53042) hovering tightly just above and behind his head (compact enough to stay close to his hair, never towering off-frame).
- Right hand shows subtle dark-crimson curse veins, with 2-3 very thin 1-pixel crisp hard-edged dark-crimson energy wisps curving tightly near his shoulders/cloak (strictly opaque solid pixels, NO soft airbrush glow, NO neon bright red, NO blurred aura).

Animation sequence (left to right, {N} frames, evenly spaced in one horizontal row, aligned on one flat invisible floor line):
{ANIMATION_BEATS}

[STYLE_LOCK]
```

---

## 3. Animasyon Bazlı Şerit Prompt'ları ve Tutarlılık Mimarisi

### 3.1 Ayrı Üretimler Arasında Kare Tutarlılığı Stratejisi ("Golden Anchor Chain")

Ayrı `gflow_generate_image` çağrılarında karakterin saç hacmi, elbise fırfırları, pelerin yırtıkları ve kafa/vücut oranı sürüklenmeye (drift) eğilimlidir. Bunu engellemek için **3 kademeli kilit zinciri** uygulanır:

1. **Faz 0 — Golden Anchor Kilidi:**
   - Önce yalnızca **Shilda `observe`** ve **Noroi Normal `idle`** üretilir (`count: 2`).
   - En temiz tek bir kare (Frame 00) post-process hattından geçirilir, `96×96` (Noroi) / `104×128` (Shilda) hedefte elle onaylanır ve **`4×` nearest-neighbour** büyütülerek (`384×384` / `416×512`) düz `#00FF00` zemin üstüne kaydedilir:
     - `staging/shilda_anchor_4x.png`
     - `staging/noroi_normal_anchor_4x.png`
     - `staging/noroi_cursed_anchor_4x.png` *(Normal Anchor referans alınarak üretilir → birebir aynı iskelet/boy!)*
2. **Faz 1 — Zincirli Referans Bağlama (Her Yeni Şeritte):**
   - `reference_images` sırası daima sabittir:
     1. **Design Board** (yüksek çözünürlüklü tasarım gerçeği)
     2. **4× Golden Anchor Frame 00** (kilitli piksel yoğunluğu, palet, oran, yüz/göz/toka yerleşimi)
     3. **Komşu Animasyon Köprüsü** *(varsa)*: İlişkili animasyonların geçişi kopmasın diye bir önceki zincirin bitiş/duruş karesi eklenir:
        - Noroi: `jump` → `fall` → `land`; `attack` → `soul_cast`; `carry_idle` → `carry_run`; `idle` → `push` / `interact`.
        - Shilda: `observe` → `walk` / `talk` / `warn`; `grieve` → `flower`; `observe` → `disappear` / `human_idle`.
     4. **Mevcut Oyun İçi Duruş Şablonu** *(gerektiğinde, örn. Noroi `attack/02.png` veya `soul_cast/02.png` bıçak açısı ve Shilda `keeper_sheet.png` satır referansı)*.
3. **8 Karelik Uzun Şeritlerde Sıkışma Koruması (16:9 Tek Satır + 4+4 Kurtarma Kuralı):**
   - Birincil üretim daima **tek satır 16:9 yatay şerit** olarak denenir (`BRIEF.md` kuralı).
   - Eğer 8 karelik bir şeritte (`run`, `observe`, `walk`, `attack`, `grieve`, `human_idle`) karakterler 16:9 genişlikte birbirine dokunur veya yüz/göz detayı ezilirse, prompt değiştirilmeden **4+4 Zincirli Şerit** kuralına geçilir:
     - *Part A (16:9, 4 kare):* Kare 1–4 üretilir.
     - *Part B (16:9, 4 kare):* `reference_images` içine Part A şeridi + Anchor eklenerek Kare 5–8 (Kare 4'ün doğrudan devamı ve Kare 1'e döngü kapanışı olarak) üretilir.

---

### 3.2 Shilda — Tüm 10 Animasyon (`assets/characters/keeper.tres`, 69 Kare)

> **Sheet Yerleşimi (`keeper_sheet.png`, `832×1152`, hücre `104×128`):** Satır 0–3 (`8` kare), Satır 4–6 sütun 0–5 (`talk`/`warn`/`dash` `6` kare), **Satır 4–6 sütun 6–7 (`flower` `6` kare)**, Satır 7 sütun 0–4 (`disappear` `5` kare), Satır 8 (`human_idle` `8` kare).

Her animasyon, **Bölüm 2.2 Shilda Master Prompt** içindeki `{N}` ve `{ANIMATION_BEATS}` yer tutucularına aşağıdaki bloklar yerleştirilerek üretilir:

| # | Animasyon | Kare / FPS / Loop | Sheet Konumu | Aspect | Ek Referans Köprüsü |
|---|---|---|---|---|---|
| 1 | `observe` | 8 · 7 fps · loop | Satır 0 (0–7) | `16:9` | *(İlk Golden Anchor)* |
| 2 | `walk` | 8 · 10 fps · loop | Satır 1 (0–7) | `16:9` | `shilda_anchor_4x` |
| 3 | `attack` | 8 · 16 fps · oneshot | Satır 2 (0–7) | `16:9` | `shilda_anchor_4x` |
| 4 | `grieve` | 8 · 6 fps · oneshot | Satır 3 (0–7) | `16:9` | `shilda_anchor_4x` |
| 5 | `talk` | 6 · 8 fps · loop | Satır 4 (0–5) | `16:9` | `shilda_anchor_4x` |
| 6 | `warn` | 6 · 8 fps · oneshot | Satır 5 (0–5) | `16:9` | `shilda_anchor_4x` |
| 7 | `dash` | 6 · 12 fps · oneshot | Satır 6 (0–5) | `16:9` | `shilda_anchor_4x` + `walk` |
| 8 | `flower` | 6 · 6 fps · oneshot | Satır 4–6 (6–7) | `16:9` | `shilda_anchor_4x` + `grieve` |
| 9 | `disappear` | 5 · 8 fps · oneshot | Satır 7 (0–4) | `16:9` | `shilda_anchor_4x` |
| 10 | `human_idle` | 8 · 7 fps · loop | Satır 8 (0–7) | `16:9` | `shilda_anchor_4x` *(HALO YOK)* |

**1. `observe` (8 frames, seamless loop, Guardian Form):**
```text
8 frames of a serene, eerie idle breathing loop (frame 8 seamlessly cycles back to frame 1):
Frame 1: Upright dignified stance, hands resting gracefully by dress folds, silver hair hanging naturally, halo centered.
Frame 2: Subtle inhale, chest rises 1 pixel, lower hair locks begin drifting slightly left in a cold draft.
Frame 3: Peak inhale, silver hair tendrils billow gently back, pale overskirt ruffle shifts lightly, halo rises 1 pixel.
Frame 4: Soft suspension at top of breath, hair tips curl gently backward.
Frame 5: Slow exhale begins, shoulders relax downward, hair wave starts returning forward.
Frame 6: Mid-exhale, dress hem settles calmly, halo returns to neutral height.
Frame 7: Near-rest posture, subtle secondary sway in lower hair tips.
Frame 8: Almost identical to Frame 1, ready to loop seamlessly.
```

**2. `walk` (8 frames, seamless loop, Guardian Form):**
```text
8 frames of a smooth, regal gliding walk cycle moving RIGHT (frame 8 loops into frame 1):
Frame 1: Right foot steps forward beneath gown hem, torso tall and poised, long hair trailing smoothly left.
Frame 2: Passing stride, dress hem lifts slightly in front and sweeps back, hair flows horizontally in a gentle wave.
Frame 3: Push-off pose, torso rises 1 pixel smoothly, pale ruffled outer sleeves trail behind.
Frame 4: Mid-stride glide, gown layers ripple back in diagonal folds.
Frame 5: Left foot steps forward beneath hem, subtle shoulder counter-turn, hair maintains flowing arc.
Frame 6: Passing stride second half, skirt bottom skims floor baseline cleanly.
Frame 7: Push-off second half, torso rises 1 pixel, layered burgundy-and-silver folds stream softly backward.
Frame 8: Gliding transition back into Frame 1 contact pose.
```

**3. `attack` (8 frames, one-shot, Guardian Form):**
```text
8 frames of a commanding gothic ward-strike lash directed RIGHT (hands-free ceremonial sleeve-and-seal sweep):
Frame 1: Calm alert stance, right hand begins drawing back near chest.
Frame 2: Anticipation wind-up, torso turns slightly back, right arm pulled back, hair whips behind, halo flares subtly sharper.
Frame 3: Deep coiled wind-up, pale ruffled sleeve pulled tight, dark-crimson spark forming at fingertips (crisp opaque pixels, no soft glow).
Frame 4: Explosive forward slash/thrust RIGHT, right arm fully extended forward, wide pale-lilac and crimson sleeve arc sweeping right, hair whipping violently behind.
Frame 5: Peak impact extension, hand open outward projecting a compact sharp 3-pixel crimson ward flash at fingertips, skirt flared backward.
Frame 6: Follow-through, arm sweeps slightly downward right, fabric and hair trailing forward momentum.
Frame 7: Controlled recoil, torso straightening back to upright guardian stance.
Frame 8: Settled recovery back into poised neutral observe posture.
```
*(Opsiyonel Asa Varyantı: Eğer `attack`'ta Guardian Staff istenirse Frame 1–8'e `"holding her slender dark-silver Guardian Staff with small crimson star-ring tip"` eklenip tüm diğer animasyonlar eller serbest bırakılabilir; ancak görsel süreklilik için eller serbest tasarım önerilir.)*

**4. `grieve` (8 frames, one-shot, Guardian Form):**
```text
8 frames of Shilda slowly sinking to her knees facing RIGHT in quiet sorrow and placing a tiny red spider-lily flower on the floor:
Frame 1: Standing upright, head beginning to bow gently, hands lowering toward chest.
Frame 2: Knees bending, torso descending smoothly, silver hair spilling forward past her shoulders.
Frame 3: Halfway down, gown pooling gracefully onto the invisible floor baseline, head bowed mournfully.
Frame 4: Kneeling low on the floor baseline, leaning gently forward, right hand holding a tiny crisp dark-crimson flower (4-5 pixels).
Frame 5: Extending right hand down near the floor to set the tiny red flower gently in front of her knees.
Frame 6: Fingers releasing the tiny red flower on the floor baseline, hair cascading like a curtain over her back.
Frame 7: Hand withdrawing gently to her lap while kneeling, head deeply bowed in grief, halo tilted slightly forward.
Frame 8: Still kneeling quietly beside the tiny red flower on the floor, motionless mourning pose.
```

**5. `talk` (6 frames, seamless loop, Guardian Form):**
```text
6 frames of a calm, solemn speaking gesture loop while standing upright facing RIGHT:
Frame 1: Poised standing stance, both hands resting near waist folds.
Frame 2: Right hand lifts gently forward at chest level, palm open and welcoming, chin lifts 1 pixel.
Frame 3: Speaking emphasis peak, right hand extended gracefully forward with pale ruffled sleeve draping below, subtle hair sway.
Frame 4: Soft gesture pause, hand shifts slightly downward in measured cadence.
Frame 5: Secondary gentle emphasis tilt of hand and head, serene melancholic expression.
Frame 6: Right hand smoothly lowering back toward Frame 1 neutral resting position.
```

**6. `warn` (6 frames, one-shot, Guardian Form):**
```text
6 frames of a stern protective halt/warning gesture facing RIGHT:
Frame 1: Upright stance, head snaps slightly sharper forward, right hand rising from waist.
Frame 2: Right arm lifts firmly upward and forward, sleeve sweeping outward, hair lifting back with sudden authority.
Frame 3: Peak warning pose — right arm raised high and extended forward with open palm halting an intruder, halo sharp and steady, skirt flared subtly behind.
Frame 4: Held authoritative warning pose, slight upward tension in hair tips and pale sleeve ruffles.
Frame 5: Controlled lowering of the right arm back toward chest height.
Frame 6: Settling back into stern upright guardian stance.
```

**7. `dash` (6 frames, one-shot, Guardian Form):**
```text
6 frames of a rapid, spectral-fast horizontal forward glide/dash to the RIGHT (feet staying near the same floor baseline):
Frame 1: Low crouch-lean anticipation, torso angled forward 20 degrees, hair gathering behind.
Frame 2: Explosive forward lunge glide, torso angled sharply forward 35 degrees, long silver hair and layered black-burgundy-ivory gown streaming almost horizontally straight back to the left.
Frame 3: Maximum speed horizontal rush pose, sleek aerodynamic silhouette, gown hem skimming the floor line, trailing silver hair locks stretched back in crisp pixel ribbons.
Frame 4: Sustained high-speed forward glide with slight cloth ripple along trailing skirt hem.
Frame 5: Deceleration brake pose, torso pulling back upright, gown hem sweeping forward beneath her, hair whipping back downward.
Frame 6: Upright recovered landing stance matching neutral height.
```

**8. `flower` (6 frames, one-shot, Guardian Form):**
```text
6 frames of Shilda tenderly holding, presenting, and kneeling to offer a small dark-crimson spider-lily flower facing RIGHT:
Frame 1: Standing upright, right hand raising a small crisp dark-crimson flower (5 pixels, stem + red blossom) at chest height.
Frame 2: Gently holding the red flower slightly forward in both hands with quiet reverence, head tilted softly down toward it.
Frame 3: Extending right hand further forward presenting the red flower gently at mid-chest height.
Frame 4: Beginning to lower smoothly toward a kneel while keeping the red flower cradled gently forward.
Frame 5: Kneeling low on the floor baseline, extending the tiny crimson flower down toward the ground.
Frame 6: Kneeling tenderly with the red flower placed on the floor baseline in front of her, hand resting softly.
```

**9. `disappear` (5 frames, one-shot, Guardian Form — SERT PİKSEL ÇÖZÜLÜŞÜ):**
```text
5 frames of Shilda dissolving cleanly from bottom to top into crisp opaque pixel dust motes (STRICTLY hard solid 1x1 and 2x2 opaque pixels of #221B27, #493F51, #AB98A9, #7E2D3A — ABSOLUTELY NO semi-transparent fade, NO alpha transparency gradient, NO blurry smoke):
Frame 1: Full intact standing guardian silhouette matching Anchor pose, tiny 1-pixel ash flecks starting to break off the very bottom dress hem.
Frame 2: Lower third of gown breaks apart into scattered crisp dark-violet and crimson pixel dust specks rising slightly; upper body and head still solid.
Frame 3: Entire lower torso and dress dissolved into rising crisp pixel scatter; only shoulders, silver hair crown, and halo remain solid.
Frame 4: Hair and head crumbling into a loose cloud of crisp 1-pixel lilac, charcoal, and crimson motes; broken pixel fragments of halo barely visible.
Frame 5: Sparse final cluster of 20-30 crisp floating 1-pixel and 2-pixel ash-lilac and dark-crimson dust specks drifting upward in empty green space (never completely blank).
```

**10. `human_idle` (8 frames, seamless loop, Human Form — HALESİZ):**
```text
8 frames of a calm, mortal human idle breathing loop (NO halo above or behind head — completely removed; frame 8 seamlessly loops into frame 1):
Frame 1: Relaxed grounded standing stance facing RIGHT, no halo, shoulders softer and slightly less rigid than guardian form, hands resting gently by sides, long silver hair hanging calmly.
Frame 2: Gentle mortal inhale, chest rises 1 pixel, hair rests softly with minimal sway.
Frame 3: Peak gentle breath, chin lifts subtly in quiet relief, pale sleeve ruffles shift 1 pixel.
Frame 4: Soft pause, calm gentle expression.
Frame 5: Slow peaceful exhale, shoulders drop 1 pixel naturally.
Frame 6: Mid-exhale, hair locks settle quietly down her back.
Frame 7: Soft resting posture, minimal skirt movement grounded firmly on baseline.
Frame 8: Seamless transition back to Frame 1.
```

---

### 3.3 Noroi — Tüm 14 Animasyon (`assets/characters/noroi_motion/`, 57 Kare — Normal + Cursed)

> **Kaynak Doğrulaması:** `assets/characters/noroi.tres` ve `assets/characters/noroi_motion/*` dizinleri birebir doğrulanmıştır (**57 kare**). `animations.json`'daki eski `interact: 3` ve `carry_idle: 2` yerine gerçek **`interact: 4`** ve **`carry_idle: 4`** kullanılır.

Her animasyon **Normal** için Bölüm 2.3 Master Prompt'uyla, **Cursed** için Bölüm 2.4 Master Prompt'uyla üretilir. Aşağıdaki tabloda Cursed varyantın her animasyondaki ek davranış farkı da (sadece palet değil, hareket/mühür/hale tepkisi) verilmiştir:

| # | Animasyon | Kare / FPS / Loop | Aspect | Referans Köprüsü | Cursed Varyant Ek Direktifi (`CURSED_ADDON`) |
|---|---|---|---|---|---|
| 1 | `idle` | 4 · 8 fps · loop | `16:9` | *(İlk Golden Anchor)* | Hale 1 px yavaş nabız, omuzlarda 2 ince 1 px kızıl iplik salınımı. |
| 2 | `run` | 8 · 14 fps · loop | `16:9` | `anchor` *(gerekirse 4+4)* | Ağarmış yırtık pelerin şiddetle geri savrulur, hale hafif geri yatar. |
| 3 | `jump` | 3 · 12 fps · oneshot | `4:3` | `anchor` | Sıçrayışta kızıl iplikler yukarı-geriye uzar, hale başa yakın kalır. |
| 4 | `fall` | 3 · 12 fps · oneshot | `4:3` | `anchor` + `jump` | Yırtık beyaz pelerin yukarı doğru kabarır, kızıl iplikler yukarı süzülür. |
| 5 | `land` | 3 · 12 fps · oneshot | `4:3` | `anchor` + `fall` | Çömelmede hale 1 px aşağı iner, pelerin etekleri zemine doğru çırpılır. |
| 6 | `attack` | 6 · 16 fps · oneshot | `16:9` | `anchor` + `attack/02.png` | Bıçak kenarında ince 1 px koyu kızıl lanet izi + sağ el kızıl damarlı. |
| 7 | `dash` | 3 · 16 fps · oneshot | `4:3` | `anchor` + `run` | Yırtık beyaz pelerin yatay ok gibi geriye uzar, arkasında 2 sert kızıl piksel çizgisi. |
| 8 | `hurt` | 2 · 10 fps · oneshot | `4:3` | `anchor` | Kırık kızıl hale darbede hafif çarpılır/titreşir. |
| 9 | `death` | 5 · 10 fps · oneshot | `16:9` | `anchor` + `hurt` | Kare 4–5'te kızıl hale 2–3 kırık piksel parçasına ayrılıp söner. |
| 10 | `soul_cast` | 4 · 12 fps · oneshot | `16:9` | `anchor` + `soul_cast/02.png` | Sağ el ve bıçak ucunda keskin koyu kızıl nişangâh/mühür patlaması (opak piksel). |
| 11 | `interact` | 4 · 12 fps · oneshot | `16:9` | `anchor` | Uzanan sağ elde ince kızıl lanet damarları belirgin. |
| 12 | `push` | 4 · 8 fps · loop | `16:9` | `anchor` | Omuz yüklenirken beyaz pelerin geri toplanır, hale öne hafif eğilir. |
| 13 | `carry_idle` | 4 · 8 fps · loop | `16:9` | `anchor` | İki kol önde taşırken kızıl iplikler omuz gerisinde sakin kalır. |
| 14 | `carry_run` | 4 · 10 fps · loop | `16:9` | `anchor` + `carry_idle` | Ağır koşuda yırtık beyaz pelerin arkaya ritmik savrulur. |

**1. `idle` (4 frames, seamless loop, `16:9`):**
```text
4 frames of a tense, alert gothic idle breathing loop facing RIGHT (frame 4 loops smoothly into frame 1):
Frame 1: Balanced upright standing pose, feet planted shoulder-width on baseline, arms relaxed near coat sides, tattered cloak hanging naturally.
Frame 2: Subtle inhale, chest and shoulders rise 1 pixel, scarf and tattered cloak tail sway 1 pixel backward.
Frame 3: Exhale settling, torso returns to neutral height, lower ragged cloak hem ripples gently.
Frame 4: Slight quiet recovery matching Frame 1, ready for seamless loop.
```

**2. `run` (8 frames, seamless loop, `16:9` — sıkışırsa 4+4 zincirli):**
```text
8 frames of an agile, forward-leaning side-scroller run cycle moving RIGHT (frame 8 loops smoothly into frame 1):
Frame 1: Right leg extended forward striking ground (contact), left leg pushed back, torso leaning slightly forward, tattered cloak streaming back.
Frame 2: Right knee absorbing weight (down pose, head 2 pixels lower), arms pumping tightly, cloak billowing behind.
Frame 3: Passing pose on right leg, left knee driving forward, torso rising smoothly.
Frame 4: Push-off drive (high pose, head 1 pixel higher), right toe pushing off ground, left leg swinging forward, spiky hair and cloak flying back.
Frame 5: Left leg extended forward striking ground (contact mirror), right leg trailing back.
Frame 6: Left knee absorbing weight (down pose, head 2 pixels lower), tattered coat tails whipping cleanly behind.
Frame 7: Passing pose on left leg, right knee driving forward.
Frame 8: Push-off drive (high pose), left toe pushing off ground, right leg swinging forward into Frame 1.
```

**3. `jump` (3 frames, one-shot, `4:3`):**
```text
3 frames of an athletic upward jump takeoff facing RIGHT (frames 2-3 airborne slightly higher off the invisible baseline):
Frame 1: Quick crouch-spring launch on toes, knees bent, arms driving upward, cloak tucked back.
Frame 2: Rising airborne ascent, front knee tucked high, back leg extended downward, tattered cloak streaming downward-left.
Frame 3: Approaching jump apex, body compact and poised mid-air, spiky hair lifted slightly, cloak billowing behind.
```

**4. `fall` (3 frames, one-shot, `4:3`):**
```text
3 frames of a controlled mid-air downward fall facing RIGHT (all 3 frames airborne with boots hanging slightly above bottom):
Frame 1: Beginning descent from apex, legs extending slightly downward, arms raised slightly for balance, cloak beginning to billow upward.
Frame 2: Mid-fall descent, ragged tattered cloak and scarf fluttering noticeably upward behind shoulders, hair tips blown up.
Frame 3: Preparing for impact, boots angled down toward ground, cloak streaming steeply upward behind him.
```

**5. `land` (3 frames, one-shot, `4:3`):**
```text
3 frames of landing impact and recovery facing RIGHT (boots firmly planted on the invisible floor baseline in all 3 frames):
Frame 1: Heavy landing squash crouch, knees bent deeply, torso leaning forward, cloak flaring outward and settling around boots.
Frame 2: Rising halfway back up from crouch, weight shifting upright, tattered cloak dropping down cleanly.
Frame 3: Fully recovered upright standing stance matching idle Anchor height.
```

**6. `attack` (6 frames, one-shot, `16:9` — `noroi_motion/attack/02.png` bıçak formu referans):**
```text
6 frames of a fast, sharp melee slash facing RIGHT using his slender curved dark-silver short ritual blade (matching the slim blade proportions of the reference, NOT a bulky broadsword):
Frame 1: Quick combat crouch wind-up, right hand drawing the slim curved blade high back behind his shoulder, left foot braced forward.
Frame 2: Peak overhead-back wind-up, torso coiled tight, blade raised behind head, tattered cloak flaring left.
Frame 3: Explosive downward-forward diagonal slash RIGHT, arm snapping forward with a crisp 2-pixel ivory-and-crimson pixel slash arc along the blade edge (strictly opaque pixels, no soft blur).
Frame 4: Full forward lunge extension, blade tip cutting low-right in front of knees, cloak whipping sharply behind.
Frame 5: Slash follow-through, blade slowing down at lower right, weight stabilizing on front boot.
Frame 6: Crisp recovery sheathing/lowering blade back toward guarded upright stance.
```

**7. `dash` (3 frames, one-shot, `4:3`):**
```text
3 frames of a low, high-speed evasive burst dash to the RIGHT (boots skimming floor baseline):
Frame 1: Sharp forward-leaning sprint burst launch, torso angled 40 degrees right, head low, cloak snapping straight back.
Frame 2: Full horizontal aerodynamic dash stretch, back leg extended far left, front knee driving right, tattered cloak and scarf stretched out horizontally behind him like sharp pixel ribbons.
Frame 3: Quick braking skid recovery, front boot planting firmly on baseline, torso pulling upright as cloak whips forward.
```

**8. `hurt` (2 frames, one-shot, `4:3`):**
```text
2 frames of a sharp knockback flinch facing RIGHT (receiving damage from the right):
Frame 1: Sudden recoil impact — head snapped slightly back-left, torso arched back, arms thrown slightly outward, tattered cloak flaring forward-left.
Frame 2: Bracing stagger recovery — feet planted wide on baseline, torso hunched slightly forward guarding ribs, glaring right with sharp crimson eye.
```

**9. `death` (5 frames, one-shot, `16:9`):**
```text
5 frames of a dramatic grounded collapse facing RIGHT (staying on the exact same floor baseline):
Frame 1: Staggering back weakly, hand clutching chest, knees starting to buckle.
Frame 2: Dropping hard onto both knees on the floor baseline, torso pitching forward, head hanging down.
Frame 3: Pitching forward-down onto hands and knees, tattered cloak draping heavily over his back.
Frame 4: Collapsing flat onto his side/front along the floor baseline, head lowering to the ground, crimson eye closing.
Frame 5: Still, motionless fallen silhouette lying flat along the floor baseline, tattered cloak draped over body, boots resting at the left end.
```

**10. `soul_cast` (4 frames, one-shot, `16:9` — `noroi_motion/soul_cast/02.png` referans):**
```text
4 frames of a focused Soul-Seal thrust/cast facing RIGHT (channeling memory curse through his slim blade/right hand, strictly crisp opaque pixel effects, NO soft alpha glow):
Frame 1: Low braced lunge stance, pulling right hand and slim blade back near hip, small 3-pixel ivory-and-crimson seal spark gathering at the tip.
Frame 2: Sharp forward thrust RIGHT, arm extended horizontally forward, compact sharp 7-pixel crimson-and-ivory star-seal burst snapping open at the blade tip (pure opaque pixel clusters, zero blur).
Frame 3: Peak cast discharge, torso braced against recoil, cloak whipping straight back from the shockwave, star-seal fragmenting into 4-5 crisp 1-pixel crimson sparks.
Frame 4: Controlled exhale recovery, arm lowering back toward neutral combat stance.
```

**11. `interact` (4 frames, one-shot, `16:9`):**
```text
4 frames of an investigative reach-and-touch interaction facing RIGHT (inspecting a relic, door, or memory object at chest height):
Frame 1: Standing upright facing right, shifting weight slightly forward onto right boot.
Frame 2: Extending right arm forward at chest level with open hand reaching out carefully.
Frame 3: Full gentle contact reach, fingers touching an invisible switch/object directly ahead, subtle lean forward, cloak resting calmly.
Frame 4: Withdrawing right hand smoothly back to side, returning to neutral upright stance.
```

**12. `push` (4 frames, seamless loop, `16:9`):**
```text
4 frames of a heavy, effortful pushing cycle against an invisible tall wall/block to the RIGHT (frame 4 loops smoothly into frame 1):
Frame 1: Deep forward lean (30 degrees right), both palms pressed flat forward at shoulder height, right boot planted forward, left leg braced far back.
Frame 2: Straining forward heave, shoulders hunched, left boot driving forward taking a heavy step while hands stay locked flat ahead.
Frame 3: Weight transfer mid-push, head lowered slightly under strain, tattered cloak hanging taut behind back.
Frame 4: Right boot sliding forward to re-brace while palms stay firmly pressed forward, looping seamlessly into Frame 1.
```

**13. `carry_idle` (4 frames, seamless loop, `16:9`):**
```text
4 frames of a weighted standing idle loop facing RIGHT while cradling/holding an invisible heavy object (corpse/stone) in both arms in front of his torso (frame 4 loops into frame 1):
Frame 1: Grounded wide stance, knees slightly bent under weight, both arms bent forward at waist/chest height cradling an invisible load (empty green background between hands — do NOT draw any object or box in his hands).
Frame 2: Heavy slow inhale, shoulders tense and lift 1 pixel, coat hem still.
Frame 3: Weighted exhale, knees settle 1 pixel lower under the invisible load.
Frame 4: Steady recovery matching Frame 1, arms remaining in carrying cradle position throughout.
```

**14. `carry_run` (4 frames, seamless loop, `16:9`):**
```text
4 frames of a heavy, burdened jog/run cycle moving RIGHT while holding an invisible load in both bent arms in front of his chest (do NOT draw any carried object; frame 4 loops into frame 1):
Frame 1: Heavy right-foot plant, torso slightly hunched forward under weight, both arms locked forward in carrying cradle, cloak swinging back.
Frame 2: Passing stride on right leg, head bobs 2 pixels down under weight, left knee pulling through.
Frame 3: Heavy left-foot plant, sturdy shorter stride than normal run, arms staying steady in front carrying posture.
Frame 4: Passing stride on left leg, cloak bouncing rhythmically behind, transitioning smoothly into Frame 1.
```

---

## 4. Somut Post-Processing Hattı (Nano Banana Çıktısı → Godot Sprite)

Nano Banana 3 yüksek çözünürlüklü, sahte bloklu bir PNG üretir; ham çıktı doğrudan oyuna konamaz. Aşağıdaki **7 adımlı deterministik Python/Pillow hattı** her şeridi denetimden geçer hale getirir:

### Adım 0 — Chroma-Key Arka Plan Sökümü ve Despill (`#00FF00` → Şeffaf)
1. Görüntüyü RGBA ve HSV uzayına çevir.
2. **Yeşil arka plan maskesi:** `Hue ∈ [85°, 155°]`, `Sat > 0.35`, `Val > 0.35` veya `G > max(R, B) + 40` piksellerini `alpha = 0` yap.
3. **Kenar Despill (Yeşil Halo Temizliği):** Şeffaf komşusu olan opak sınır piksellerinde `G > max(R, B)` ise `G = min(G, (R + B) // 2)` uygula ve aşırı parlak yeşil-kirli dış saçak (`G - max(R, B) > 25`) piksellerini sil.
4. Sadece kenarlara bağlı en büyük arka plan alanını flood-fill ile doğrulayarak karakter içindeki tesadüfi kapalı boşlukları da (kol/bacak araları) temizle.

### Adım 1 — Otomatik Kare Dilimleme (Slice & Crop) ve Sabit Ölçek Kilitlenmesi
1. Dikey alfa projeksiyonu (`col_sum = alpha.sum(axis=0)`) + bağlı bileşen analizi (connected components) ile `N` kareyi soldan sağa ayır; birbirine yakın küçük kopuk parçaları (havadaki kıvılcım/hale/saç ucu) yatay merkez mesafesine göre ait olduğu kareye bağla.
2. **KRİTİK — Tek Sabit Ölçek Faktörü (`uniform_scale`):** Her kareyi kendi `bbox` yüksekliğine göre ayrı ayrı ölçekleme! Aksi halde çömelme (`land`, `grieve`), zıplama (`jump`) veya yere yatma (`death`) kareleri büyür/küçülür.
   - Anchor şeridindeki (`idle` / `observe`) ayakta gövde yüksekliğini `H_raw` (Shilda'da halesiz baş tepesi → taban, Noroi'de saç tepesi → çizme tabanı) ölç.
   - Sabit ölçek faktörünü hesapla:
     - **Noroi:** `scale = 74.0 / H_raw_noroi`
     - **Shilda:** `scale = 89.0 / H_raw_shilda_body` *(hale dahil toplam yüksekliğin `≤ 105 px` kaldığını doğrula)*
   - Şeritteki tüm kareler **aynı `scale`** ile indirilir.

### Adım 2 — Faz-Hizalı Grid-Snapped Downscale (Bulanık Filtre Yok!)
1. Doğrudan körlemesine `NEAREST` yapmak yerine, önce görseldeki yatay/dikey kenar gradyan otokorelasyonu ile yapay piksel blok boyutunu (`block_px`, örn. 8–14 px) tespit et; `scale` ile eşleşen örnekleme ızgarasında her hedef piksel hücresi içindeki **baskın renk (mode/majority voting, alfa dışlanarak)** veya merkez-fazlı `Image.NEAREST` örneklemesi uygula.
2. `BILINEAR`, `BICUBIC` ve `LANCZOS` **kesinlikle yasaktır**.

### Adım 3 — Sert Alfa İkileme (0 Yarı Saydam Piksel Garantisi)
1. Tüm piksellerde: `alpha = 255 if alpha >= 128 else 0`.
2. Doğrulama assertion'ı: `count(0 < alpha < 255) == 0` (`thematic_canon_audit.gd` zorunlu kapısı).

### Adım 4 — Sabit Palet Kilidi (CIELAB Kuantizasyon + Neon Sınırı)
1. Her opak pikseli RGB→**CIELAB (ΔE)** uzayında karaktere özel kilitli master palete eşle (dithering **KAPALI** — düz, temiz piksel blokları korunur):
   - **Ortak Çekirdek (`palette.json`):** `#221B27` (VOID kontur), `#322A39` (DEEP_STONE), `#493F51` (STONE), `#AB98A9` (PALE_LILAC), `#E1D3D1` (IVORY), `#7E2D3A` (CRIMSON), `#521D29` (DARK_RED).
   - **Shilda Kilitli Paleti (24 renk):** Çekirdek 7 renk + saç rampası (`#FFFFFF`, `#E8E4EC`, `#C5BED0`, `#8E869B`, `#5E5870`), ten rampası (`#F4EBE6`, `#DFCDC5`, `#B89E94`), elbise/bordo/hale rampası (`#261A25`, `#352532`, `#432F3D`, `#622F3B`, `#843D4A`, `#9E4653`, `#B85863`, `#D6B2C0`, `#EBC5CD`).
   - **Noroi Normal Kilitli Paleti (20 renk):** Çekirdek 7 renk + saç/pelerin aşınma (`#E8E4EC`, `#C5BED0`, `#8E869B`, `#625A6D`), ten (`#DFCDC5`, `#C7A99B`, `#9A7A70`), deri/çizme/toka (`#4A3533`, `#362629`, `#6B534B`, `#9C8678`), göz/atkı kızılı (`#9E2B3B`, `#B83848`).
   - **Noroi Cursed Kilitli Paleti (22 renk):** Normal 20 renk + kırık pelerin parlak vurgusu (`#F0E8E8`) + kontrollü koyu-parlak kızıl mühür vurgusu (`#C8324A` — `HSV s=0.75` ise toplam piksellerin `< %0.8`'inde kalacak şekilde sınırlandırılır).
2. **Neon Denetim Kilidi:** `HSV s > 0.72 && v > 0.72` piksel oranı `%1.5` eşiğine yaklaşırsa (`> %1.0`), eşiği aşan pikseller otomatik olarak `#9E2B3B` veya `#7E2D3A` tonuna indirgenir.

### Adım 5 — 1 px Kontur Onarımı, Yetim Piksel Temizliği ve Göz Kilidi
1. **Yetim (Orphan) Piksel Silme:** `disappear` animasyonu hariç, 8-komşuluğunda `< 2` opak piksel bulunan yalnız 1–2 px gürültü adacıklarını temizle.
2. **Dış Kontur Onarımı:** Şeffaf arka plana 4-komşu olan dış kenar piksellerinden açık renkli/kopuk kalanlara (saç ucu ve kızıl hale hariç, gövde/kıyafet çevresi) 1 px `Palette.VOID (#221B27)` dış kontur çek; 2+ px kalınlaşmış çift konturları incelt.
3. **Noroi Sağ Göz Kırmızı Kontrolü:** `death` kare 4–5 hariç her Noroi karesinde baş bölgesinin sağ yarısında en az `2 px` kızıl (`#9E2B3B`/`#B83848`/`#C8324A`) bulunduğunu script ile doğrula; eksik/gri ise işaretle.

### Adım 6 — Sabit Tuval, Baseline Hizalama ve Paketleme
- **Noroi (`96×96` ayrı PNG'ler → `assets/characters/noroi_motion/<anim>/<NN>.png`):**
  - Yere basan tüm animasyonlar (`idle`, `run`, `land`, `attack`, `dash`, `hurt`, `death`, `soul_cast`, `interact`, `push`, `carry_idle`, `carry_run`): en alt opak piksel satırı **kesinlikle `y = 91`** (`run` uçuş karesi 3/7 hariç en fazla `y = 90`), yatay gövde ağırlık merkezi **`x = 48`**.
  - Havada animasyonlar: `jump` (`bottom_y = 82..86`), `fall` (`bottom_y = 76..80`).
- **Shilda (`104×128` hücre → `assets/characters/keeper_sheet.png`, `832×1152`):**
  - Tüm animasyonlarda (`disappear` kare 2–4 hariç) ayak/etek tabanı **kesinlikle `y = 122`**, yatay gövde ağırlık merkezi **`x = 50`**.
  - `keeper.tres` koordinat haritasına göre 9 satıra + `flower` için satır 4–6 sütun 6–7'ye (`x = 624, 728`) paketle.

### Adım 7 — Otomatik Doğrulama ve PixelLab Fallback Kapısı
1. **Godot Headless Kanon Denetimi:**
   ```bash
   TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/thematic_canon_audit.gd
   ```
   → **`THEMATIC_CANON_AUDIT failures=0`** zorunlu.
2. **Ölçek & Hareket Kontrolü:** `Noroi idle/00` (74 px) ve `Shilda observe/00` (89 px gövde) yan yana tek kareye yerleştirilip `89 / 74 ≈ 1.203` (hedef `1.207`) oranı + GIF döngü akıcılığı gözle kontrol edilir.
3. **PixelLab Yedek (Fallback) Koşulu:** Yalnızca Nano Banana çıktısının belirli bir animasyonda aşırı boyamsı/gradyanlı gelip Adım 2+4 sonrası yüz/saç okunabilirliğini kaybetmesi halinde, dilimlenmiş tek kare (veya 4 karelik şerit) PixelLab `image_to_pixelart` / `image_to_pixelart_pro` aracıyla düşük kredi maliyetinde temiz piksel ızgarasına çevrilir.

---

## 5. Riskler ve Prompt / Hat Tarafından Önlenme Mekanizmaları

| # | Risk | Neden Oluşur? | Prompt & Hat Koruması |
|---|---|---|---|
| 1 | **Bulanık / "painterly" çıktı ve yarı saydam alfa kenarları** | Nano Banana 3 varsayılan olarak illüstratif/anti-aliased render üretir; `thematic_canon_audit.gd` `semi > 0` olursa doğrudan `FAIL` verir. | `[STYLE_LOCK]` içinde *"crisp chunky pixel blocks, zero anti-aliasing, zero painterly strokes, zero soft glow"* + Adım 2 faz-hizalı örnekleme + Adım 3 sert alfa ikileme (`semi == 0`). |
| 2 | **Magenta chroma-key renk sızıntısı (spill)** | Pembe/magenta arka plan seçilirse Shilda'nın lila/kızıl elbisesi ve Noroi'nin bordo atkısıyla karışır. | Arka plan oyun paletinde hiç bulunmayan düz `#00FF00` saf yeşil olarak kilitlendi + Adım 0 kenar despill. |
| 3 | **Noroi'nin sağ göz kırmızılığının kaybolması veya gri çıkması** | `noroi_design_board.png`'deki ön ve 3/4 büst arasındaki ayna yönü modeli şaşırtabilir. | Prompt'ta *"CRITICAL EYE RULE: visible anatomical RIGHT eye MUST be crimson-red in every frame"* emri + Adım 5 otomatik kırmızı piksel doğrulaması. |
| 4 | **Shilda boyunun 178 cm panoya göre kısa çıkması** | `shilda_design_board.png` üzerinde *"≈178 cm"* yazdığı için model Shilda'yı Noroi ile aynı boy/chibi oranda çizebilir. | Prompt'ta *"tall elongated 216 cm silhouette, NOT chibi, NOT short"* + `keeper_sheet.png` referansı + Adım 1'de `89 px` sabit gövde ölçeği kilidi. |
| 5 | **Ayrı animasyon üretimlerinde kıyafet/saç sürüklenmesi (drift)** | Her `gflow_generate_image` çağrısı bağımsızdır; atkı rengi, pelerin yırtığı veya elbise fırfırı değişebilir. | **Golden Anchor Chain:** İlk onaylanan Frame 00'ın `4×` nearest görüntüsü + komşu animasyon köprüsü her sonraki çağrıda `reference_images` olarak zorunlu bağlanır. |
| 6 | **8 karelik şeritlerde karelerin birbirine değmesi veya yüz ezilmesi** | `16:9` genişlikte 8 dinamik poz (`run`, `attack`, `grieve`) yatayda sıkışabilir. | Prompt'ta *"generous equal horizontal spacing, no touching limbs/capes"* + sıkışma gözlenirse otomatik **4+4 Zincirli Şerit** yedek kuralı (Part A → Part B). |
| 7 | **2–3 karelik şeritlerde modelin fazladan hayalet kare üretmesi** | `16:9` tuvalde 2–3 kare çok boşluk bırakır; model boşluğu 4.–5. kareyle doldurmaya çalışır. | `hurt`, `jump`, `fall`, `land`, `dash` için `aspect: "4:3"` seçilerek doğal slot oranı kilitlenir. |
| 8 | **Noroi Cursed'da neon kırmızı patlaması (Audit `FAIL`)** | "Glowing crimson halo/tendrils" ifadesi modeli neon `#FF0033` ve yumuşak bloom üretmeye iter (`neon_ratio > 0.015`). | Prompt'ta *"muted dark crimson (#7E2D3A, #B53042), strictly opaque solid pixels, NO neon, NO blurred aura"* + Adım 4 otomatik neon oranı sınırlayıcı. |
| 9 | **Noroi `carry_idle` / `carry_run` içinde modelin rastgele kutu/ceset çizmesi** | "Carrying" kelimesi modelin ellere sandık veya nesne çizmesine yol açar; oyunda taşınan nesne ayrı düğümdür. | Prompt'ta açıkça *"empty green background between hands — do NOT draw any object or box in his hands"* kısıtı. |
| 10 | **Zıplama/çömelme karelerinde boy zıplaması ve zemin kayması** | Model çömelmiş kareyi çerçeveyi dolduracak şekilde büyütebilir veya zemini eğik çizebilir. | Prompt'ta *"identical character scale and identical invisible horizontal foot baseline"* + Adım 1'de kare-bazlı değil **Anchor-tabanlı tek `uniform_scale`** + Adım 6'da `y = 91` / `y = 122` taban kilidi. |
| 11 | **Shilda `disappear` animasyonunda yarı saydam solma (alpha fade)** | "Disappear" komutu modelleri karakteri saydamlaştırmaya iter; oyunda yarı saydam piksel yasaktır. | Prompt'ta *"opaque 1x1 and 2x2 pixel dust motes, ABSOLUTELY NO transparency fade"* + Adım 3 sert alfa ikileme. |
| 12 | **`gflow` `nano3` referans/echo teknik hatası** | Aşırı veya çakışan referanslarda `echoed_reference` / `aspect_mismatch` uyarısı alınabilir. | Her çağrıda en fazla **3–4 net rol atanmış yerel dosya** (`reference_images`) verilir, prompt'ta her görselin rolü (`Image 1`, `Image 2`, `Image 3`) açıkça ayrıştırılır. |
