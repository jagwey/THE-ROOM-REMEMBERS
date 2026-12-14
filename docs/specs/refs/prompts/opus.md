# Opus önerisi — Shilda & Noroi sprite şeritleri (Nano Banana 3 / gflow)

> Yazar: Opus (tasarım alt-ajanı). Kaynak: `BRIEF.md`. Bu belge **görsel üretmez, kredi harcamaz**; `assets/`'e dokunmaz.
> Açıklamalar Türkçe, prompt'lar İngilizce. Hedef model: gflow `nano3` (Nano Banana 3). Yedek: PixelLab `image_to_pixelart` (yalnız son çare).

Ölçülen gerçek değerler (oyun dosyalarından):

| | Kare (frame) | Gövde yüksekliği | Ayak satırı | Bakış | Not |
|---|---|---|---|---|---|
| Noroi | 96×96 | ≈74 px (y 18→91) | **y=91** | sağa | `noroi_motion/<anim>/NN.png`, alpha yalnız 0/255, şu an **1153 renk** (palet kilidi yok) |
| Shilda (keeper) | 104×128 | ≈89 px (hale hariç) | **y=122** | sağa | `keeper_sheet.png` 832×1152, 9 satır, **28 renk** |

Boy oranı 216/179 = **1.207** → 74 × 1.207 ≈ **89 px**. Tutarlı.

---

## 0. Önce kullanıcının karar vermesi gereken 4 çelişki

Görselleri ve kanonu yan yana koyunca dört çelişki çıktı. Prompt'ları **önerdiğim varsayılanla** yazdım, ama üretime geçmeden önce onay şart:

1. **Shilda insan formu boyu.** Shilda panosu "Human Form ≈178 cm" diyor; `shilda_human_asset_spec.md` de "insan formunda Noroi boyuna iner" diyor. Ama oyundaki `human_idle` satırı ≈87 px (yani hâlâ 216 cm).
   → **Önerim:** `human_idle` = **≈73 px** (178/179 × 74). Bekçi satırları = 89 px. Final sahnesinde "küçülme" anlatısını ancak bu fark taşır.
2. **İnsan formu kıyafeti ve gözü.** Pano, insan formunu gotik elbise + kırmızı gözle çiziyor. Spec ve bible ise 1927 koyu araştırma tuniği, fildişi yaka ve **ölümlü arduvaz-mavi göz** istiyor.
   → **Önerim:** `human_idle` için spec'e uy: tunik + fildişi yaka + yakada soluk kırmızı kurdele + gri-mavi göz. Pano yalnız saç, yüz ve silüet kaynağı olur. Bekçi satırları panodaki elbiseyi kullanır.
3. **Asa (staff).** Panoda gümüş halka-yıldız asa var. Bible "büyücü asası" YASAK diyor, mevcut sheet'te de asa yok.
   → **Önerim:** şeritlerde **asa yok**. Saldırı ve uyarı açık avuçla yapılır (mevcut sheet de böyle).
4. **Noroi lanetli formdaki dev mühür halesi.** Panodaki crosshair mühür halesi ve kırmızı dokunaçlar bible'daki "devasa ışık haleleri" yasağına giriyor; ayrıca 96×96 kareye sığmaz.
   → **Önerim:** sprite'ta yok. Gerekirse Godot'ta ayrı VFX olarak eklenir. Pelerin üstündeki crimson sigiller, yüz çatlakları ve el damarları kalır.

Shilda bekçi formundaki **ince dikenli kırmızı halka hale** oyunda zaten var ve küçük. Onu koruyorum (ama "giant/glowing" değil, tek pikselli halka olarak).

---

## 1. Panoların görsel analizi — 74/89 px'te mutlaka yaşaması gerekenler

### 1.1 Shilda (`shilda_design_board.png`)

Panoda gördüklerim:
- **Saç:** dize kadar inen, akan kül-beyaz saç.
- **Süs:** başın sol yanında kırmızı örümcek zambağı (spider lily), altından sarkan kırmızı kristal püsküller.
- **Göz:** kırmızı.
- **Elbise:**
  - omuz açık siyah gotik elbise, önünde bordo/crimson dikey paneller;
  - şeffaf kirli-beyaz dantel katmanlı kollar ve üst etek, gümüş nakışlı;
  - siyah dantel dik yaka;
  - belde gümüş yıldız/haç süsü ve zincirler.
- **Palet:** Obsidian, Charcoal, Stone Gray, Burgundy, Crimson, Off-White.
- **Motifler:** yıldız, zambak, koruyucu haç.

**89 px'te hayatta kalması zorunlu olanlar** (öncelik sırasıyla; alttakiler sığmazsa ilk feda edilir):

1. **Silüet:** uzun, ince, dikey gövde. Ayakları örten yere kadar etek. Arkaya (sola) akan **büyük beyaz saç kütlesi** — oyunda Shilda'yı en hızlı tanıtan şey bu.
2. **Renk blokları:**
   - siyah elbise gövdesi;
   - önde **2–3 px genişliğinde tek crimson/bordo dikey şerit**;
   - kenarlarda kirli-beyaz dantel katman (1–2 px açık kenar).
3. **Başta kırmızı zambak lekesi:** 3–4 px kırmızı küme, altında 1 px sarkan 2–3 piksellik püskül.
4. **Göz:** 1 px kırmızı (bekçi formu). Yüz soluk ten rengi, 1 px ağız.
5. **Belde gümüş nokta:** yıldız/haç = 3×3 px açık gri artı işareti.
6. **Bekçi halesi:** başın arkasında ince (1 px) dikenli crimson halka, ~20 px çap. **Parlama/glow yok.**
7. *Feda edilebilir:* dantel nakış detayı, zincirler, dik yaka dokusu (tek siyah blok olur).

### 1.2 Noroi (`noroi_design_board.png`)

**NORMAL formda panoda gördüklerim:**
- dağınık, dikenli kül-beyaz saç + ahoge (tepede kalkık tutam); soluk ten;
- koyu kömür rengi katmanlı palto, eteği yırtık ve açık gri panelli;
- soluk bordo atkı;
- çok sayıda koyu kahve deri kemer ve kayış, eskimiş gümüş tokalar;
- sarkan künye/haç kolye; belde kırmızı püskül;
- uzun, bağcıklı koyu çizmeler.

**LANETLİ formda panoda gördüklerim:**
- yıpranmış soluk gri yırtık pelerin ve atkı, üstünde crimson crosshair sigiller;
- yüzde kırmızı çatlak ve damarlar;
- elde parlayan kırmızı damarlar;
- arkada dev mühür halesi (bkz. §0/4).

Büstte kırmızı göz **izleyicinin sağında**.

**74 px'te hayatta kalması zorunlu olanlar:**

1. **Silüet:**
   - dikenli beyaz saç, tepede 2–3 px ahoge;
   - diz altına inen, eteği **yırtık dişli** palto (arkada 3–4 diş);
   - ince bacak, belirgin çizme.
2. **Bordo atkı:** boyunda 3–4 px bordo bant, koşuda arkaya uçan 1 uç. Normal formun en güçlü renk imzası bu.
3. **Kemerler:** gövde ortasında 1 px koyu kahve yatay çizgiler (2 adet), üzerinde 1 px gümüş toka.
4. **Belde 2–3 px kırmızı püskül.**
5. **Göz kuralı (hafıza notu, kesin):**
   - sağ iris kırmızı, sol iris gri; her formda aynı;
   - lanetsiz formda yalnız mühür/damar/sigil silinir, göz kırmızı kalır.
   - Sağa bakan yan görünüşte görünen tek göz pikseli **kırmızı** olur. Mevcut sprite'ta (54,31) zaten böyle; bunu koruyorum.
   - Prompt'ta "only one eye visible, it is crimson" diye kilitlenir.
6. **Lanetli formda değişenler** (sadece bunlar):
   - palto rengi soluk gri olur;
   - pelerin üstünde 2–3 küçük crimson crosshair sigil (her biri 3×3 px artı işareti);
   - yüzde 1–2 px kırmızı çatlak;
   - açık elde 1 px kırmızı damar.
   - Göğüste kırmızı haç: oyundaki mevcut lanetli görünüşte var, korunur.
7. *Feda edilebilir:* künye/haç kolye detayı, çizme bağcıkları (1 px açık çizgi olarak ima edilir), toka sayısı.

**Önemli gözlem.** Oyundaki *mevcut* Noroi (gri pelerin, göğüste kırmızı haç) aslında panodaki **lanetli** kıyafete yakın. Yani "normal" şerit oyunda yeni bir görünüm olacak. Hangi formun hangi oyun durumunda kullanılacağı kod tarafında ayrıca karara bağlanmalı. Bu belge yalnız iki şeridi üretir.

---

## 2. Usta (master) prompt'lar — kimlik anahtar şeritleri

### 2.1 Genel ayarlar (bütün üretimler)

| Ayar | Değer | Neden |
|---|---|---|
| Model | `nano3` | brief |
| Aspect | **16:9** (her şerit) | En geniş yatay alan. Tek oran = tek ölçek, ölçek kayması olmaz. |
| Count | **2** (master için 4) | Seçenek olsun, israf olmasın. |
| Arka plan | **düz #00FF00** | Paletin hiçbir rengi yeşile yakın değil. Magenta kullanma: pale_lilac ve crimson'a çok yakın, keying'de kıyafeti yer. |
| Referanslar | yerel dosya (`reference_images`), **her seferinde aynı sırayla** | Sıra değişince model "ana referansı" farklı seçiyor. |
| thinking_level | varsayılan (verme) | UUID referans + thinking kombinasyonu nano3'te desteklenmiyor. Yerel dosya yolu güvenli. |

> UUID media referansı nano3'te yalnız 1 adet, 9:16 ve count=1 ile çalışıyor. Bu yüzden **yerel dosya referansı** kullan (Flow UI rotası). En fazla 14 referans; ben her çağrıda **5–7** öneriyorum.

### 2.2 Referans seti (üretimden ÖNCE hazırlanır; şimdi oluşturulmadı)

Hepsi `docs/specs/refs/staging/refs/` altına, **nearest-neighbour** büyütmeyle hazırlanır:

| Kod | Dosya | İçerik |
|---|---|---|
| R1 | `shilda_board.png` | Tam pano (kopya) |
| R2 | `shilda_board_side.png` | Panodaki yan/turnaround figürünün kırpımı |
| R3 | `shilda_board_head.png` | Yüz + zambak süsü + saç kırpımı |
| R4 | `keeper_row0_x4.png` | `keeper_sheet.png` satır 0, 4× nearest (stil, yoğunluk, hale ölçeği) |
| R5 | `keeper_row8_x4.png` | Satır 8 (`human_idle`), 4× nearest |
| N1 | `noroi_board.png` | Tam pano |
| N2 | `noroi_board_normal.png` | Normal tam-boy figür kırpımı |
| N3 | `noroi_board_cursed.png` | Lanetli figür kırpımı, **mühür halesi boyanmış/kırpılmış** |
| N4 | `noroi_idle_x4.png` | `noroi_motion/idle/00.png`, 4× nearest (piksel yoğunluğu ve oran çapası) |
| P1 | `palette_shilda.png` | Renk kutuları: sheet'in 28 rengi + 7 kanon renk |
| P2 | `palette_noroi.png` | Noroi'nin ~28 renklik kilit paleti (§4.5) |
| M | `master_<char>.png` | **Onaylanan master şerit** (adım 2'den sonra) |

Kırpma ve büyütme komutu (ileride çalıştırılır; koordinatlar panoya bakılarak doldurulur):

```bash
python3 - <<'EOF'
from PIL import Image
S = "docs/specs/refs/staging/refs/"
def x4(src, box, dst, k=4):
    im = Image.open(src).convert("RGBA")
    if box: im = im.crop(box)
    im.resize((im.width*k, im.height*k), Image.NEAREST).save(S+dst)
x4("assets/characters/keeper_sheet.png", (0,0,832,128), "keeper_row0_x4.png")
x4("assets/characters/keeper_sheet.png", (0,1024,832,1152), "keeper_row8_x4.png")
x4("assets/characters/noroi_motion/idle/00.png", None, "noroi_idle_x4.png", 6)
EOF
```

### 2.3 Sabit KİMLİK BLOKLARI (her prompt'a kelimesi kelimesine eklenir)

**STYLE BLOCK (iki karakter için ortak):**
```
STYLE: authentic 16-bit era side-scroller pixel art sprite sheet. Chunky, clearly visible square pixels on a perfectly uniform grid; every art-pixel is the same size. Limited palette (max ~28 colours), flat cel shading with 2-3 tone ramps, hard 1-pixel dark outline (#221B27) around the whole silhouette. NO anti-aliasing, NO blur, NO gradients, NO soft glow, NO semi-transparent pixels, NO dithering noise, NO painterly texture. Muted gothic 1927 palette: obsidian, charcoal, stone grey, pale lilac, ivory, burgundy and a restrained crimson accent. Orthographic pure side view, character faces RIGHT.
LAYOUT: a single horizontal row of {N} equally spaced frames, left to right in animation order, on a perfectly flat solid pure green (#00FF00) background. Every frame is the same character at exactly the same scale, standing on the same invisible ground line (feet bottoms aligned on one horizontal line across all frames), with generous empty green space between frames so no hair, cloth or effect touches a neighbouring frame. Nothing else in the image: no ground, no floor line, no cast shadow, no reflection, no border, no frame boxes, no text, no numbers, no labels, no watermark, no UI.
```

**SHILDA GUARDIAN IDENTITY BLOCK:**
```
CHARACTER — SHILDA, GUARDIAN FORM (same person as the reference board and the reference sprite row): a tall, slender, very pale young woman, about 1.2x taller than an average man. Extremely long ash-white hair flowing behind her (to the left) down to her knees as one big white mass with lilac-grey shading. A small red spider lily ornament on the side of her head with 2-3 tiny dangling red crystal tassels. Crimson eyes (one visible eye, one crimson pixel). Black off-shoulder gothic gown with a black lace high collar; one narrow burgundy-crimson vertical panel down the front; layered off-white sheer lace outer skirt and sleeve edges (read as pale ivory edge bands); a tiny silver star-cross ornament at the waist. The floor-length gown hides her feet completely. Behind her head: a thin, 1-pixel, thorny crimson ring halo, small (about one head-width wider than her head), flat colour, NOT glowing. She is a physical, solid person: not a ghost, not transparent. NO staff, NO weapon, NO wings, NO horns, NO armour, NO crown.
```

**SHILDA HUMAN IDENTITY BLOCK (yalnız `human_idle`; §0/1-2 onayına bağlı):**
```
CHARACTER — SHILDA, HUMAN FORM (same face and same ash-white hair as the references, but now an ordinary mortal woman of average height, the same height as the young man Noroi): long ash-white hair (now ending at mid-back), a modest dark charcoal 1927 research-assistant tunic coat with an aged-ivory collar and ivory cuffs, dark trousers or long dark skirt, simple dark boots, a faded crimson ribbon at the collar. Calm grey-blue human eyes (one visible eye). NO halo, NO spider lily ornament, NO gown, NO glow.
```

**NOROI NORMAL IDENTITY BLOCK:**
```
CHARACTER — NOROI, NORMAL FORM (same young man as the reference board and the reference sprite): slim 179 cm young man, messy spiky ash-white hair with one upright ahoge strand, pale skin. Knee-length dark charcoal layered coat with a tattered jagged hem (lighter grey torn panels at the back hem), a muted maroon scarf wrapped at the neck, two thin dark-brown leather belts across the torso and waist with tiny aged-silver buckles, a small red tassel hanging at the waist, dark trousers, tall dark lace-up boots. Exactly ONE eye is visible in this side view and it is CRIMSON RED (one crimson pixel) — never grey, never two eyes. NO armour, NO fantasy sword, NO cape, NO glowing chest, NO halo, NO hat.
```

**NOROI CURSED — DELTA BLOCK (normal şerit üstüne i2i düzenleme):**
```
EDIT ONLY THE COSTUME, keep every pose, every pixel position, the silhouette, the scale, the hair and the frame spacing IDENTICAL to the input strip: the dark coat becomes a weathered pale stone-grey torn cloak, the scarf becomes pale grey; add 2-3 tiny crimson crosshair sigils (3x3 pixel plus shapes) on the cloak and a small crimson cross on the chest; add 1-2 pixel thin crimson crack lines on the visible cheek and thin crimson vein lines on the visible hand. The visible eye stays crimson. NO halo, NO seal circle behind him, NO tendrils, NO glow, NO aura.
```

### 2.4 Master prompt'lar (adım 1: kimlik çapası)

Her karakter için önce **idle şeridi** üretilir. Sonra bir **tek kare ölçek kontrolü** yapılır. Onaylanan şerit **M** referansı olur.

**Shilda master** — `observe`, 8 kare
- refs: R2, R3, R4, P1, R1
- 16:9, count 4
```
{STYLE BLOCK with N=8}
{SHILDA GUARDIAN IDENTITY BLOCK}
ANIMATION: "observe" idle loop, 8 frames. She stands upright and still, hands loosely folded at her waist, gaze forward. Frame-to-frame changes are tiny: a gentle 1-pixel breathing rise on frames 3-4 and 7-8, the ends of her long hair and the lace hem drift slightly back and forth like a slow underwater sway, the halo stays fixed. Frame 8 must flow seamlessly back into frame 1.
Use reference 1 (board side view) and reference 2 (head ornament close-up) for the design, reference 3 (in-game sprite row) for the pixel density, proportions and scale: the character should be about 89 art-pixels tall from crown to hem, and the sprite style must match reference 3 exactly. Reference 4 is the only allowed colour palette.
```

**Noroi master (normal)** — `idle`, 4 kare
- refs: N2, N4, P2, N1
- 16:9, count 4
```
{STYLE BLOCK with N=4}
{NOROI NORMAL IDENTITY BLOCK}
ANIMATION: "idle" loop, 4 frames. Relaxed standing pose, weight on both feet, arms down, slight forward lean. Frame 1 neutral, frame 2 chest rises 1 pixel and scarf end lifts, frame 3 neutral, frame 4 the coat hem sways 1 pixel back. Seamless loop.
Use reference 1 (board normal figure) for the costume and reference 2 (in-game sprite) for the exact pixel density, proportions and scale: about 74 art-pixels tall from hair tip to boot sole, standing like reference 2. Reference 3 is the only allowed colour palette.
```
*(**Sıra sabit:** 1 board-crop, 2 in-game sprite, 3 palette, 4 full board. Shilda master: R2=1, R3=2, R4=3, P1=4, R1=5.)*

**Noroi master (lanetli)**
- Girdi: onaylı normal `idle` şeridi (i2i base).
- refs: [normal_idle_strip, N3, N4, P2]
- count 2
```
{NOROI CURSED DELTA BLOCK}
{STYLE BLOCK with N=4}
```

**Shilda human master** — `human_idle`, 8 kare
- refs: R3, R5, P1, M(Shilda)
- Not: R5 yalnız stil ve yoğunluk çapası. Boy hedefi ≈73 px; onaylanmazsa 89 px.
```
{STYLE BLOCK with N=8}
{SHILDA HUMAN IDENTITY BLOCK}
ANIMATION: "human_idle" loop, 8 frames. She stands quietly, slightly hunched with a tired, relieved posture, looking down at her own open hands held at chest height, then slowly lowering them; tiny 1-pixel breathing and hair sway. Seamless loop.
Same face, same hair colour and same pixel density as the in-game sprite in reference 2 (reference 4 is the approved guardian master: same face), but noticeably shorter: the same height as an average young man (about 73 art-pixels tall).
```

### 2.5 Ölçek kilidi (piksel boyutu matematiği)

nano3 16:9 çıktısı ~1376×768 civarında (kesin değer ilk üretimde ölçülür).

| Şerit | Hücre genişliği | Karakter boyu (2× blokla) |
|---|---|---|
| 8 kare | ≈172 px | Shilda 89×2 = 178 px; 768'e rahat sığar |
| 4–6 kare | 230–344 px | Model genelde ölçeği büyütür. Bunu önlemek için prompt'a "**same small character scale as an 8-frame strip, leave large empty green margins**" eklenir. |

Kesin piksel bloğunu modele **bırakmıyoruz** — modeller tam sayı blok tutturamaz. Ölçek post-process'te (§4.3) ızgara tespitiyle **ana çözünürlüğe** indirilir. Hedef boy da orada kilitlenir.

---

## 3. Animasyon başına şerit prompt'ları

### 3.1 Tutarlılık yöntemi (ayrı üretimler arasında)

1. **Sabit referans sırası.**
   - Shilda: `[M_shilda, R2, R4, P1]`
   - Noroi: `[M_noroi, N2, N4, P2]`
   - M her zaman **1. referans**. Prompt'ta "Reference 1 is the approved master sprite: copy its exact design, colours, pixel density and scale" cümlesi sabit.
2. **Sabit kimlik bloğu** (§2.3) + **sabit STYLE bloğu**. Yalnız `ANIMATION:` paragrafı değişir.
3. **Kare kare poz listesi.** Model "8 kare koşu" dediğinde 6 veya 10 çizebilir. Her kare numarasıyla tarif edilince sayı tutar.
4. **Bir şerit = bir animasyon.** Tüm animasyonlar ≤8 kare, tek satıra sığar.
5. **Lanetli Noroi = onaylı normal şeridin i2i düzenlemesi.** Pozlar birebir aynı kalır, yalnız kıyafet değişir. 14 animasyonun lanetli hâli, normal hâlinden türetilir; böylece iki form asla kayıp gitmez.
6. **İsteğe bağlı:** `gflow_character_create --image M_<char>.png --body-image <board crop>` ile kayıtlı karakter (Shilda/Noroi) oluşturulur. Bu yapısal bir işlemdir, üretim değildir. Prompt'ta `@Shilda` / `@Noroi` kullanılır ve kimlik kayması daha da azalır. Önce yerel referansla A/B denenmeli.
7. **Kabul kontrolü** (her şerit, post-process'ten sonra otomatik): kare sayısı, boy ±2 px, renk sayısı ≤ palet, palet dışı piksel = 0. Tutmazsa **yeniden üret**; düzeltmeye uğraşma.

### 3.2 Shilda — `keeper.tres` satırları

Hepsi `{STYLE BLOCK N}` + `{SHILDA GUARDIAN IDENTITY BLOCK}` + aşağıdaki ANIMATION. `human_idle` için HUMAN bloğu kullanılır.

| Anim | Kare | Sheet yeri | Loop / FPS |
|---|---|---|---|
| observe | 8 | satır 0 | loop / 7 |
| walk | 8 | satır 1 | loop / 10 |
| attack | 8 | satır 2 | – / 16 |
| grieve | 8 | satır 3 | – / 6 |
| talk | 6 | satır 4, kol 0–5 | loop / 8 |
| warn | 6 | satır 5, kol 0–5 | – / 8 |
| dash | 6 | satır 6, kol 0–5 | – / 12 |
| disappear | 5 | satır 7, kol 0–4 | – / 8 |
| flower | 6 | satır 4/5/6'nın kol 6–7'si (Atlas_64…69) | – / 6 |
| human_idle | 8 | satır 8 | loop / 7 |

**observe (8):** §2.4 master.

**walk (8):**
```
ANIMATION: "walk" loop, 8 frames, slow solemn gliding walk to the RIGHT. The floor-length gown hides the feet; motion reads through the gown hem swinging forward and back, a 1-pixel body bob (down on frames 1 and 5, up on frames 3 and 7), hands folded at the waist, long hair trailing behind and swaying opposite to the hem. Frames 1-4 = one step, frames 5-8 = the mirrored step. Character stays at the same horizontal position in each cell (walk in place).
```

**attack (8):**
```
ANIMATION: "attack", 8 frames, an open-palm warding strike, no weapon. 1: guard stance. 2: right hand draws back to the shoulder. 3: wind-up, body leans back slightly, hair lifts. 4: arm thrusts forward fully extended with open palm. 5: a small solid crimson thorn-burst appears just in front of the palm (no larger than her head, flat pixels, no glow). 6: burst breaks into 3-4 solid crimson pixel shards. 7: arm recoils halfway. 8: back to guard stance, same as frame 1.
```

**grieve (8):**
```
ANIMATION: "grieve", 8 frames, non-looping. 1: standing, head bowed. 2: both hands rise to her chest. 3: shoulders hunch. 4: knees begin to bend, gown pools. 5: half kneeling. 6: kneeling on the ground. 7: kneeling, head bowed low, hair spilling forward over the shoulder onto the floor. 8: same pose held, still. The feet/hem stay on the same ground line throughout; the body only goes DOWN.
```

**talk (6):**
```
ANIMATION: "talk" loop, 6 frames. Standing upright; the near hand makes a small gentle gesture at chest height (1: hand low, 2: rising, 3: open palm up, 4: holding, 5: lowering, 6: hand low). The head tilts 1 pixel on frames 3-4, the mouth alternates closed/open by a single pixel. Halo fixed.
```

**warn (6):**
```
ANIMATION: "warn", 6 frames, non-looping. 1: standing. 2: steps her weight back. 3: raises an open palm straight forward in a firm "stop" gesture. 4: palm fully extended, hair and lace lift slightly as if by a gust, eye narrowed. 5: holds, a thin crimson rim appears on the halo thorns (flat colour). 6: holds the stop pose.
```

**dash (6):**
```
ANIMATION: "dash", 6 frames, non-looping fast low glide to the RIGHT. 1: slight crouch, leaning forward. 2: body leans forward about 30 degrees, gown and hair stream far behind horizontally. 3: full glide, most stretched pose. 4: still gliding, hair at maximum streaming. 5: braking, body upright again, hair swinging forward. 6: recovered standing pose. Optional: 1-2 flat stone-grey speed lines behind her on frames 2-4 (solid pixels, no transparency). Hair and gown must stay INSIDE the frame's own space, never touching the previous frame.
```

**disappear (5):**
```
ANIMATION: "disappear", 5 frames, non-looping. 1: standing, calm. 2: the edges of her silhouette (hair tips, hem) break into small square solid pixel motes. 3: the lower half of the body has turned into rising square motes, the upper body is intact. 4: only head and shoulders remain, many motes rising. 5: no body, only a sparse cluster of 8-12 rising square motes in ivory and pale lilac. Motes are fully opaque single colours, never transparent, never glowing.
```

**flower (6):**
```
ANIMATION: "flower", 6 frames, non-looping. She holds ONE small red spider lily. 1: standing, flower held at her chest with both hands. 2: begins to bend forward. 3: crouching/kneeling, flower lowered. 4: places the flower on the ground in front of her. 5: hand withdraws, the flower stands alone upright on the ground line. 6: still kneeling, looking at the flower. The flower is small (about 6 pixels tall).
```

**human_idle (8):** §2.4 Shilda human master.

### 3.3 Noroi — `noroi_motion/` 14 animasyon

Hepsi `{STYLE BLOCK N}` + `{NOROI NORMAL IDENTITY BLOCK}` + ANIMATION. Lanetli hâl = aynı şeridin DELTA i2i'si.

| Anim | Kare | Loop / FPS |
|---|---|---|
| idle | 4 | loop / 8 |
| run | 8 | loop / 14 |
| jump | 3 | – / 12 |
| fall | 3 | – / 12 |
| land | 3 | – / 12 |
| attack | 6 | – / 16 |
| dash | 3 | – / 16 |
| hurt | 2 | – / 10 |
| death | 5 | – / 10 |
| soul_cast | 4 | – / 12 |
| interact | 4 | – / 12 |
| push | 4 | loop / 8 |
| carry_idle | 4 | loop / 8 |
| carry_run | 4 | loop / 10 |

Toplam **61 kare** normal + 61 lanetli = **28 şerit** (14 + 14 i2i).

**idle (4):** §2.4 master.

**run (8):**
```
ANIMATION: "run" loop, 8 frames, fast run to the RIGHT, in place. Classic 8-frame run cycle: 1 contact (right foot forward), 2 down (lowest body, knee bent), 3 passing, 4 up (highest body, both feet off ground), 5 contact (left foot forward), 6 down, 7 passing, 8 up. Arms swing opposite to legs, torso leans forward 10 degrees, coat hem and scarf end flutter behind. Body bob 1-2 pixels.
```

**jump (3):**
```
ANIMATION: "jump" take-off, 3 frames. 1: deep crouch, knees bent, arms back. 2: launching upward, body stretched, one knee raised, arms swinging up. 3: rising in the air, both knees tucked slightly, coat hem trailing downward. Draw all three at the SAME vertical position in their cells (do not move the body up the image); the game moves the character.
```

**fall (3):**
```
ANIMATION: "fall", 3 frames, airborne descending. 1: apex, body relaxed, legs slightly apart. 2: falling, arms raised slightly for balance, coat hem and scarf lifted upward by the air. 3: falling faster, legs extending down to prepare landing, hair and coat flowing upward. Same vertical position in every cell.
```

**land (3):**
```
ANIMATION: "land", 3 frames. 1: feet touch the ground, knees start to bend. 2: deepest squash, crouched low, coat hem spreading. 3: rising back to standing (same as idle frame 1). Feet always exactly on the ground line.
```

**attack (6):**
```
ANIMATION: "attack", 6 frames, quick one-handed slash with a SHORT thin pale-steel knife-like blade (no bigger than his forearm, no fantasy sword). 1: ready stance. 2: blade arm pulls back over the shoulder. 3: start of the forward swing. 4: full extension, a crisp solid crimson slash arc in front of him (flat 1-2 pixel thick crescent, no glow). 5: follow-through, arc fading into 2-3 solid crimson pixel fragments. 6: recovery to ready stance.
```

**dash (3):**
```
ANIMATION: "dash", 3 frames, explosive horizontal burst to the RIGHT. 1: low forward lean, back foot pushing. 2: body almost horizontal, coat and scarf streaming straight back, 2-3 solid crimson-and-charcoal afterimage stripes behind him (opaque flat pixels, no transparency). 3: braking, body upright again, coat swinging forward.
```

**hurt (2):**
```
ANIMATION: "hurt", 2 frames. 1: knocked back, torso bent backward, head snapped back, arms flung out, one foot lifting. 2: recoiling, hunched forward, near hand clutching the chest. Feet stay on the ground line.
```

**death (5):**
```
ANIMATION: "death", 5 frames, non-looping collapse. 1: staggering, hand on chest. 2: knees buckle, falling to his knees. 3: kneeling, torso tipping forward. 4: falling onto his side. 5: lying flat on the ground on his side, still, coat spread. The body must stay within its own cell width even when lying flat; the lowest pixels touch the ground line.
```

**soul_cast (4):**
```
ANIMATION: "soul_cast", 4 frames. 1: draws the near hand back to his chest, a tiny crimson spark forms in the palm. 2: thrusts the arm forward, palm open. 3: a small solid crimson orb (about 6 pixels) leaves the palm, 1-pixel crimson veins visible on the hand. 4: arm still extended, the orb gone (the game spawns the projectile), small 2-pixel crimson sparks at the palm. Flat colours, no glow halo.
```

**interact (4):**
```
ANIMATION: "interact", 4 frames. 1: standing, looking at something at waist height in front of him. 2: leans forward slightly and reaches out with the near hand. 3: hand fully extended, fingers touching an invisible object (draw NO object). 4: withdraws the hand halfway back. Nothing is drawn in front of him.
```

**push (4):**
```
ANIMATION: "push" loop, 4 frames, pushing an invisible heavy block to the RIGHT (draw NO block). Body leaning forward about 30 degrees, both arms straight out at chest height with palms flat against an invisible surface, legs in a long straining stride. 1: right leg forward, 2: pushing, back leg extending, 3: left leg forward, 4: pushing. Hands stay at the same x position in every frame.
```

**carry_idle (4):**
```
ANIMATION: "carry_idle" loop, 4 frames. Standing, both arms raised with elbows bent so the hands are held together just above the head, as if holding an invisible object overhead (draw NO object). Tiny 1-pixel breathing bob, coat hem sway. The hands stay at the same position every frame.
```

**carry_run (4):**
```
ANIMATION: "carry_run" loop, 4 frames, running to the RIGHT while holding an invisible object overhead (draw NO object): both hands stay locked together just above the head, the legs run (1 contact, 2 down, 3 contact other foot, 4 up), coat and scarf flutter behind. Hands keep the same height relative to the head.
```

> **Uyarı:** carry ve push animasyonlarında taşınan nesne oyunda ayrı bir `Node2D`. Bu yüzden prompt'lara "draw NO object/block" ekledim. Kemer/toka dışında elde hiçbir şey olmamalı.

---

## 4. Post-process hattı (somut adımlar)

Tüm çıktı `docs/specs/refs/staging/{shilda,noroi}/` altına gider. **`assets/` kullanıcı onayı olmadan ezilmez** (önceki ajan Shilda sheet'ini bu yüzden bozdu). Tek script önerisi: `scripts/dev/strip_to_frames.py` (ileride; şimdi yazılmadı).

1. **Chroma key (sert eşik).**
   - RGB uzayında #00FF00'a uzaklık < 90 olan pikseller → alpha 0. Kalan her şey → alpha 255. Ara alpha **yok**.
   - Kenardaki yeşil saçılma (spill): `g > max(r,b)+40` olan opak pikseller de silinir. Paletimizde yeşil olmadığı için palet kilidi kalanı zaten temizler.
2. **Kare kesme.**
   - Opak piksellerin sütun projeksiyonu alınır, boş sütun aralıklarına göre bölünür.
   - Beklenen kare sayısı (N) bulunamazsa önce **bağlı bileşen** analizi denenir (kopmuş efekt parçaları en yakın gövdeye eklenir), sonra eşit genişlikli N hücreye düşülür.
   - Sayı yine tutmazsa → **red, yeniden üret**.
3. **Piksel ızgarası tespiti ve ana çözünürlüğe indirme.**
   - Yatay/dikey renk değişim konumlarının histogramından blok boyutu (k, örn. 2.0–2.4) ve faz bulunur.
   - Her k×k blok için **mod (en sık renk)** örneklemesi yapılır.
   - Düz nearest **yapılmaz**: ızgara kayıksa çift piksel ve yırtık üretir.
4. **Boy kilidi.**
   - Gövde boyu (saç tepesi → taban; hale ve uçuşan saç hariç) ölçülür.
   - Hedefler: Noroi **74**, Shilda bekçi **89**, Shilda insan **73** (onaya bağlı).
   - **±2 px** tolerans. Sapma ≤%6 ise ana çözünürlükte tek seferlik nearest yeniden boyutlandırma. Daha fazlaysa **yeniden üret** (çift ölçekleme piksel sanatını bozar).
   - Aynı animasyonun bütün karelerine **aynı** ölçek faktörü uygulanır; kare başına ayrı ölçek yok.
5. **Palet kilidi (dithering yok, en yakın renk — CIEDE2000 veya ağırlıklı RGB).**
   - **Shilda:** `keeper_sheet.png`'nin 28 rengi + kanon 7 (void #221B27, deep_stone #322A39, stone #493F51, pale_lilac #AB98A9, ivory #E1D3D1, crimson #7E2D3A, dark_red #521D29). İnsan formuna spec renkleri eklenir (#EDE8DD, #C7C1B4, #4E495D, #35323F, #222028, #15141A, #8B2533, ten ramp'i, göz #5B6676/#3A414D).
   - **Noroi:** kanon 7 + elle seçilmiş ~22 renk:
     - saç: #F3EEF2 #D2CBD6 #9F96A8
     - ten: #EADBD6 #C9AFAA #8E7470
     - palto: #2B2530 #3C3442 #5A5160 #8A8290
     - bordo atkı: #5E2631 #7E3442
     - deri: #3B2A24 #5A4034
     - gümüş: #9C9AA0 #C9C6CC
     - göz/kırmızı: #B3243B (doygunluk sınırı altında), #7E2D3A
     - lanetli gri pelerin: #A8A0A6 #C8C0C4 #6E6670
   - **Kontrol:** HSV s>0.72 ve v>0.72 olan pikseller ≤ opak piksellerin **%1.5**'i (bible kuralı). Kırmızılar bilerek v≤0.72 seçildi.
6. **Kontur temizliği.**
   - (a) Dış kontur: silüetin 4-komşu dış kenarındaki her opak piksel en koyu kontur rengine (#221B27) çekilir; 1 px kalınlık.
   - (b) Çift konturda (2 px kalın) içteki koyu piksel, iç komşusunun rengine çevrilir.
   - (c) Yetim pikseller: 8 komşusunun hepsi şeffaf olan tek opak piksel silinir (efekt kareleri — slash, mote, kıvılcım — hariç tutulur).
   - (d) Tek pikselli "çentik" (L-jaggy) ayıklaması.
7. **Taban hizası (baseline).**
   - **Yatay çapa:** gövde satırlarının (göğüs–kalça aralığı) opak piksel **medyan x'i**. Bounding box kullanılmaz: saç ve pelerin onu kaydırır.
   - Hücre merkezleri: Noroi x≈48 (mevcut idle'da gövde merkezi ≈47–48), Shilda x≈52.
   - **Yerdeki animasyonlar** (idle, run, land, attack, hurt, death, push, carry_*, interact, soul_cast; Shilda'nın tümü): her karede en alt opak satır → Noroi **y=91**, Shilda **y=122**.
   - **Havadaki animasyonlar** (jump, fall, dash): kare başına hizalama **yapılmaz**. Şeridin ortak yer çizgisi (tüm karelerin en alt piksellerinin şerit genelindeki maksimumu) y=91'e oturtulur ve bütün kareler aynı ofsetle kaydırılır; böylece göreli yükseklik hareketi korunur.
   - Ayrıca run/walk için gövde medyanı kare-kare ±1 px içinde tutulur (titreme kontrolü).
8. **Paketleme.**
   - Noroi: `staging/noroi/{normal,cursed}/<anim>/NN.png`, 96×96 RGBA, `noroi_motion` ile aynı adlandırma (00.png…).
   - Shilda: 832×1152 tek sheet. `keeper.tres` bölgeleriyle birebir:
     - satır r = r×128, kolon c = c×104;
     - talk/warn/dash satır 4/5/6 kol 0–5;
     - disappear satır 7 kol 0–4;
     - **flower kareleri satır 4–6'nın kol 6–7'sine** sırayla: (4,6),(4,7),(5,6),(5,7),(6,6),(6,7) — paketlemeden önce `keeper.tres` Atlas_64…69 sırası tekrar doğrulanmalı.
   - Böylece `.tres` dosyasına dokunmadan sheet değiştirilebilir.
9. **Doğrulama.**
   - (a) Otomatik kontroller: alpha 0/255, palet dışı = 0, boy ±2, kare sayısı.
   - (b) Yan yana karşılaştırma görüntüsü: eski ve yeni sprite, 4× nearest.
   - (c) `TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/thematic_canon_audit.gd` → **failures=0**.
   - (d) `canon-art-critic` incelemesi.
   - (e) Kullanıcı onayı → ancak ondan sonra `assets/`'e kopyalanır.

---

## 5. Riskler ve prompt'un bunları nasıl önlediği

| Risk | Belirti | Önlem (prompt / pipeline) |
|---|---|---|
| Sahte piksel sanatı (AA, blur, düzensiz ızgara) | Yumuşak kenar, ara alpha, farklı boyda "pikseller" | STYLE bloğunda "uniform grid, NO anti-aliasing/blur/gradient/semi-transparent". Pipeline'da ızgara tespiti + mod örnekleme + sert alpha + palet kilidi. Izgara bulunamazsa red. |
| Yanlış kare sayısı / kaynaşmış kareler | 8 yerine 7 veya 10 kare, iç içe pozlar | Kare kare numaralı poz listesi; "generous empty green space between frames". Kesimde sayı tutmazsa yeniden üretim. |
| Şeritler arası karakter kayması | Saç rengi, atkı, oran değişir | Onaylı master her zaman 1. referans; sabit kimlik bloğu; sabit referans sırası; isteğe bağlı gflow Character (@Noroi). |
| Ölçek kayması (4 karelik şerit dev çizilir) | Boy 74 yerine 110 | "same small character scale as an 8-frame strip" cümlesi; in-game sprite referansı. Pipeline'da boy kilidi; >%6 sapmada yeniden üretim. |
| Gölge / zemin / yansıma | Ayak altında koyu leke | "NO ground, NO cast shadow, NO reflection"; yeşil düz zemin. Chroma key, yeşil olmayan zemin artığını yakalamaz; bu yüzden alt satır kontrolü yapılır (en alt satır genişliği > ayak genişliği ise uyarı). |
| Yanlış yöne bakma | Bazı kareler sola bakar | "faces RIGHT" iki kez. Pipeline'da yüz pikseli (ten rengi kümesi) gövde medyanının sağında mı kontrolü; değilse yeniden üretim. Ayna çevirme **yapılmaz**: asimetrik detaylar (zambak, göz, atkı ucu) bozulur. |
| Göz yanlış (gri veya iki göz) | Kanon ihlali | "Exactly ONE eye visible… CRIMSON… never grey, never two eyes". Pipeline'da göz bölgesinde ≥1 kırmızı piksel kontrolü. |
| Saç/pelerin komşu kareye taşar | Kesimde parçalar karışır | "never touching the previous frame"; geniş boşluk; bağlı bileşen ataması. |
| Bible ihlali (asa, dev hale, glow, ghost) | Canon audit failure | Kimlik bloklarında açık NO listeleri; hale "1-pixel, small, NOT glowing"; mühür halesi yok. Doygunluk kontrolü ≤%1.5. |
| Taşınan nesne / itilen blok çizilir | Kutuyu sprite'a gömer | "draw NO object / NO block" + elin sabit konumu. Kesimde ekstra bağlı bileşen → red. |
| Yeşil saçılma (spill) | Kenarda yeşilimsi piksel | Sert eşik + `g>max(r,b)+40` temizliği + yeşilsiz palet kilidi. |
| Metin, numara, etiket | Kare numaraları, başlık | "no text, no numbers, no labels, no frame boxes". Kesimde küçük bağlı bileşenler (yazı) ayıklanır. |
| Arka plan gradyanı / doku | Keying bozulur | "perfectly flat solid pure green". Keying sonrası kalan opak arka plan oranı >%2 ise red. |
| Havadaki animasyonun yer hizası bozulur | Zıplama yerinde sayar | Jump/fall/dash için şerit-ortak ofset (§4.7); kare-başı snap yok. |
| Lanetli/normal poz uyumsuzluğu | Form değişiminde sıçrama | Lanetli = normal şeridin i2i'si ("keep every pose… IDENTICAL"). Pipeline'da iki formun alpha maskesi IoU ≥0.9 kontrolü. |
| Kredi israfı | Çok deneme | Önce master (count 4), sonra şeritler count 2; kabul kontrolü otomatik; 3 ardışık başarısız üretimde dur ve kullanıcıya sor. PixelLab yalnız nano3 bir animasyonda 3 kez başarısız olursa (günlük ~20 limit). |

### Üretim sırası (önerilen)

Her adımda **kullanıcı onayı** alınır (kredi kuralı):

1. §0'daki 4 karar.
2. Referans setini hazırla (ücretsiz).
3. Noroi normal master (`idle` ×4).
4. Shilda bekçi master (`observe` ×4).
5. Post-process ve oyunda yan yana test (`scenes/dev/preview.tscn`), staging'den.
6. Kalan animasyonlar (Noroi 13, Shilda 9).
7. Lanetli Noroi i2i (14).
8. Canon audit + art critic.
9. Kullanıcı onayı → `assets/`.

**Tahmini üretim çağrısı:** 2 master + 13 + 9 + 1 human + 14 i2i ≈ **39 çağrı** (count 2 ile); yeniden üretim payıyla ~50.
