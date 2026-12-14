# FINAL — Shilda sprite şeritleri (Nano Banana 3 / gflow `nano3`)

Tarih: 2026-12-14 · Uygulayan: claudeAgent / claude-opus-5-5 · Çıktılar: `docs/specs/refs/staging/shilda/` (assets/ dokunulmaz)

## 0. Hakem kararı (birleştirme)
- Oylama berabere (her oylayan karşı öneriyi seçti). **TABAN = Opus mimarisi:** sabit prompt blokları, önce onaylanan master şerit, master sonraki her şeritte **referans #1**, sabit referans sırası, Opus post-process planı.
- **Neon'dan alınanlar:** #00FF00 chroma key, 8 karelik şeritlerde gerekirse 4+4 zincir (Part A → Part B), CIELAB palet kilidi + dış çizgi `#221B27`, `human_idle` ele alışı, maliyet disiplini (master count 2, diğerleri count 1, şerit başına en fazla 2 yeniden üretim).
- **Her iki öneriyi ezen bağlayıcı düzeltmeler:**
  1. Shilda **her zaman panodaki asayı taşır**; asa her animasyonda koreografiye edilir (§4).
  2. İnsan formu = panodaki gotik siyah/bordo elbise, **kızıl göz, 216 cm**. Eski tunik / gri-mavi göz / 178 cm GEÇERSİZ. Panodaki "≈178 cm" yazısı yok sayılır.
  3. **Hale gömülmez** — hiçbir satırda (guardian dahil). Panoda hale yok; motif görevi asanın yüzük başlığına geçer. (Mevcut sheet'teki kızıl dikenli hale ve vote_opus'taki "hale yalnız guardian satırlarında" fikri bilinçli olarak bırakıldı.)
- Grieve'de çiçek YOK (çiçek yalnız `flower`).

## 1. Hedef ölçüler (keeper.tres değişmeden çalışsın)
- Hücre 104×128, sheet 832×1152 (8 sütun × 9 satır), taban çizgisi **y=122**, yatay çapa x≈52 (gövde göğüs–kalça medyanı, asa hariç).
- Görünür boy **89 ±2 px** (Noroi 74 px × 216/179). Tek şerit = tek ölçek; ölçek master'ın ayakta boyundan kilitlenir (çömelen şeritler büyümez).
- Asa yüzüğü dahil genişlik ≤104, en üst piksel y ≥ 20.
- Paketleme: satır 0–3 = observe/walk/attack/grieve (8'er); 4/5/6 = talk/warn/dash sütun 0–5; çiçek = (4,6),(4,7),(5,6),(5,7),(6,6),(6,7); 7 = disappear sütun 0–4; 8 = human_idle.

## 2. Referans seti (sabit sıra)
`docs/specs/refs/staging/shilda/refs/` altında, nearest büyütme:
1. **M** — onaylanmış master şerit (master üretiminde yok)
2. **R2** — panodaki yan görünüş kırpması, **yatay çevrilmiş** (panoda SOLA bakıyor → sağa bakmalı)
3. **R3** — baş + zambak yakın plan
4. **R_staff** — asa aksesuar kırpması
5. **R4** — mevcut keeper_sheet satır 0 ×4 (yalnız ölçek/çerçeve/piksel yoğunluğu için; görünüşü DEĞİL)
6. **P1** — palet kartı
7. **R1** — tüm pano (her zaman son)
Köprüler: `dash` + walk şeridi, `flower` + grieve şeridi; 4+4 zincirinde Part B'ye Part A eklenir.

## 3. Sabit prompt blokları (İngilizce, kelimesi kelimesine)

**STYLE + LAYOUT BLOCK (N = kare sayısı):**
```
STYLE: authentic 16-bit era side-scroller pixel art sprite sheet. Chunky, clearly visible square pixels on a perfectly uniform grid; every art-pixel is the same size. Limited palette (max ~28 colours), flat cel shading with 2-3 tone ramps, hard 1-pixel dark outline (#221B27) around the whole silhouette. NO anti-aliasing, NO blur, NO gradients, NO soft glow, NO semi-transparent pixels, NO dithering noise, NO painterly texture. Muted gothic 1927 palette: obsidian, charcoal, stone grey, pale lilac, ivory, burgundy and a restrained crimson accent. Orthographic pure side view, character faces RIGHT.
LAYOUT: a single horizontal row of {N} equally spaced frames, left to right in animation order, on a perfectly flat solid pure green (#00FF00) background. Every frame is the same character at exactly the same scale, standing on the same invisible ground line (feet bottoms aligned on one horizontal line across all frames), with generous empty green space between frames so no hair, cloth, staff or effect touches a neighbouring frame. Nothing else in the image: no ground, no floor line, no cast shadow, no reflection, no border, no frame boxes, no text, no numbers, no labels, no watermark, no UI.
```
5–6 karelik şeritlere eklenir: `Same small character scale as an 8-frame strip, leave large empty green margins.`

**SHILDA GUARDIAN IDENTITY BLOCK:**
```
CHARACTER — SHILDA (exactly the woman on the reference design board; the board is the authority for her look): a very tall, slender, very pale young woman, 216 cm, clearly taller than an average man, adult proportions, NOT chibi, small head. Extremely long ash-white hair (#E8E4EC, #C5BED0, #8E869B) flowing behind her (to the left) almost down to the floor as one big white mass with lilac-grey shading. A red spider lily ornament on the side of her head facing the viewer, with 2-3 tiny dangling red crystal tassels. Crimson-red eyes (one visible eye). Black off-shoulder gothic gown with a high black lace collar; burgundy-crimson vertical panels down the front; layered sheer ivory/pale-lilac diagonal ruffled outer drapes and sleeves; a small silver star-cross ornament with tiny chains at the waist. The floor-length gown hides her feet.
STAFF: She ALWAYS carries her Guardian Staff in her near (right) hand: a slender 1-2 pixel dark-silver shaft as tall as her, topped just above her head by a small silver ring with a four-pointed star-cross and a tiny crimson crystal at its centre, 2 tiny crimson drop tassels hanging from the ring. Flat colours, NOT glowing. The staff never leaves her cell.
She is a physical, solid person: not a ghost, not transparent. NO halo, NO wings, NO horns, NO armour, NO crown, NO glow.
```

**SHILDA HUMAN IDENTITY BLOCK (`human_idle`):** Guardian bloğunun aynısı, başına şu eklenir:
```
HUMAN FORM: the same Shilda, same gothic black-and-burgundy gown, same crimson eyes, same 216 cm height, same staff — only her bearing differs: softer, tired, relieved, shoulders slightly lowered, the hair falls more calmly. Not a different outfit, not grey or blue eyes, not shorter.
```

## 4. ANIMATION paragrafları (asa koreografisiyle)
- **observe (8, loop):** Upright and still, staff planted upright on the ground beside her front foot, held in the near hand at chest height; the far hand rests at her waist. Tiny changes only: 1-pixel breathing rise on frames 3-4 and 7-8, hair ends and lace hem drift slightly like a slow underwater sway, staff and its tassels stay fixed (tassels may swing 1 pixel). Frame 8 flows seamlessly into frame 1.
- **walk (8, loop):** slow solemn walk to the RIGHT, in place. Staff used like a walking cane: planted forward on frames 1 and 5, body passes it on 2-3 and 6-7. Gown hem swings, 1-pixel bob (down 1/5, up 3/7), hair trails behind swaying opposite the hem. Frames 5-8 mirror the step.
- **attack (8, one-shot):** staff strike. 1 guard stance, staff upright. 2 staff drawn back at shoulder height, both hands. 3 wind-up, body leans back, hair lifts. 4 staff thrust forward, ring leading, arm extended. 5 a small solid crimson thorn-burst right in front of the ring (opaque flat pixels, no larger than her head). 6 burst breaks into 3-4 solid crimson pixel shards. 7 staff recoils halfway. 8 back to frame 1 guard stance.
- **grieve (8, one-shot):** 1 standing, head bowed, staff upright. 2 staff leaned against her shoulder, far hand to chest. 3 shoulders hunch. 4 knees bend, gown pools, staff tilts. 5 half kneeling. 6 kneeling, staff laid down on the ground beside her. 7 head bowed low, hair spilling forward to the floor. 8 held still. Body only goes DOWN; hem stays on the ground line. NO flower.
- **talk (6, loop):** standing, staff upright planted in the near hand; the FAR hand makes a small gesture at chest height (1 low, 2 rising, 3 open palm up, 4 hold, 5 lowering, 6 low); head tilts 1 pixel on 3-4, mouth 1 pixel open/closed.
- **warn (6, one-shot):** 1 standing. 2 weight steps back. 3 staff tilts forward, ring pointing toward the enemy at head height; far hand raised in a "stop" palm. 4 fully extended, hair and lace lift as if by a gust, eye narrowed. 5 hold, the crystal in the ring shows a 1-pixel brighter crimson (flat). 6 hold.
- **dash (6, one-shot):** fast low glide to the RIGHT. 1 slight crouch, lean forward. 2 body ~30° forward, staff held horizontal trailing behind, gown and hair streaming back. 3 most stretched. 4 hair at maximum. 5 braking, upright, hair swings forward, staff coming back to vertical. 6 recovered standing pose with staff upright. Everything stays inside its own cell.
- **flower (6, one-shot):** staff stays upright in the near hand the whole time; the FAR hand holds ONE small red spider lily (~6 px tall). 1 standing, lily at chest. 2 bends forward. 3 kneeling on one knee, lily lowered. 4 places the lily on the ground in front of her. 5 hand withdraws, the lily stands alone upright on the ground line. 6 still kneeling, looking at the lily.
- **disappear (5, one-shot):** 1 standing calm, staff upright. 2 hair tips, hem and staff tip break into small square solid pixel motes. 3 lower body and lower staff have become rising square motes. 4 only head, shoulders and the staff ring remain, many motes rising. 5 no body, only 8-12 sparse rising square motes in ivory, pale lilac and one crimson. Motes are fully opaque, never transparent, never glowing; dissolve goes bottom to top.
- **human_idle (8, loop):** HUMAN block. Stands quietly, slightly hunched, tired and relieved; staff planted upright in the near hand, the far hand rises to chest height, opens, looks down at it, then slowly lowers it; 1-pixel breathing and hair sway. Seamless loop.

## 5. Post-process (sabit hat)
1. Chroma: RGB mesafesi #00FF00'a <90 → şeffaf; despill g > max(r,b)+40 → g = max(r,b). Alfa yalnız 0/255.
2. Dilimleme: opak sütun projeksiyonu, gerekirse bağlantılı bileşen; kare sayısı ≠ N → RED, yeniden üret.
3. Grid tespiti: renk değişim konumlarından blok boyu k + faz; her blok MOD rengiyle örneklenir.
4. Boy kilidi: master ayakta boyu 89 px'e tek düzgün ölçek; şerit içi tek ölçek; master'a göre sapma >%6 → RED.
5. Palet kilidi (CIELAB en yakın, dithering yok): keeper_sheet 28 renk + kanon (`#221B27 #322A39 #493F51 #AB98A9 #E1D3D1 #7E2D3A #521D29`) + asa gümüşü (`#9C9AA0 #C9C6CC`) + saç (`#E8E4EC #C5BED0 #8E869B`). Neon kuralı: s>0.72 ve v>0.72 pikseller ≤ %1.5.
6. Dış çizgi: 4-komşu dış kenar `#221B27`, 1 px; muaf: kızıl efekt, asa kristali, disappear motları, parlak saç uçları. Çift çizgi ve yetim piksel temizliği (efekt kareleri muaf).
7. Yerleşim: taban y=122, x çapası gövde medyanı → 52. Disappear 2–5 taban-snap edilmez (kare 1 ofsetini korur). Yüz sağa; aynalama YASAK.

## 6. Kabul kapıları
Siluet master ile aynı kişi; asa her karede (disappear 5 hariç); hale yok; kızıl göz; boy 89±2; genişlik ≤104; alfa 0/255; neon ≤%1.5; kare sayısı tam. Tutmazsa şerit başına en fazla 2 yeniden üretim.

## 7. Maliyet planı
Master observe count 2 (1 çağrı) + 9 şerit × 1 = ~10 çağrı; yeniden üretim/4+4 tamponu ile hedef 12–20, tavan ~50.
