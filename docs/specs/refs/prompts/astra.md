# Astra 6.3 · Shilda ve Noroi için sprite önerisi

14 Aralık 2026 · [Görev notu](BRIEF.md) uyarınca bu turun adayı **yalnız Shilda**. İlk değerlendirme için sekiz karelik `observe` şeridini öneriyorum. Durağan gövdede bile yüz, zambak, saç ve asa okunuyorsa aynı tasarımı diğer hareketlere taşımak kolaylaşır. Ana yöntem Flow / Nano Banana 3. Noroi ve PixelLab karakter üretimi bölümleri ileride gerekirse kullanılacak tariflerdir. Burada üretim yapılmadı.

## 1 · Küçük ölçekte karakteri ne tanıtıyor?

**[Shilda panosu](../shilda_design_board.png) · 216 cm → 89 px.** Yandan bakınca yüzü çerçeveleyen kısa açık tutam, kulaktaki koyu kırmızı zambak ve arkaya dökülen çok uzun gümüş saç bir arada okunmalı. Çene hafif yukarıda, bakış sakin ve koruyucu. Siyah yüksek yaka, dar bel, geniş çan kol ve yere açılan siyah eteğin arasından görünen bordo iç katman gövdeyi tanımlıyor. Danteli iki kırık gri kenara, zincirleri tek soluk metal bel işaretine indirgerim. Asanın tepesindeki dört uçlu açık halkanın merkezinde kırmızı bir baklava var. Halkanın içinden fon görünmeli. Eski [oyun atlasındaki](../../../../assets/characters/keeper_sheet.png) baş halesini de eklemek iki rakip odak yaratır. Önerim tek halkayı asada tutmak. Panodaki eski 178 cm etiketi geçersiz. İnsan hâlinde de boy, kırmızı göz, elbise ve asa korunur. Farkı omuzların gevşemesi ve nefes verir.

**[Noroi panosu](../noroi_design_board.png) · 179 cm → 74 px.** Tepede tek kıvrık perçem, kısa kül beyazı saç, çeneyi saran atkı, arkaya kırık uçlarla uzanan kumaş ve ayrı okunan iki koyu bot. Normal hâlde bordo atkı, kömür rengi palto, açık yırtık astar ve çapraz askı üzerindeki dikdörtgen etiket öne çıkıyor. Lanetli hâlde omuz örtüsü açılıp daha soluk ve parçalı bir dış kontur oluşturuyor. Yanak izi ve omuz mührü küçücük kalmalı. İki formda da **anatomik sağ iris kırmızı**, sol iris sönük gri. Dev mühür ve havadaki şeritler ayrı efekt için saklanır. [Mevcut karede](../../../../assets/characters/noroi_motion/idle/00.png) saçın açık lekesi ve bacaklar arasındaki boşluk çok net. Bu ayrımı iki formda da korurum.

**Ölçü.** Sıfır tabanlı, uçlar dahil. Noroi örneğinin dolu alanı x=31–63, y=18–91. Shilda'nın eski `observe/0` alanı x=17–75, y=25–122 ve üst sınırı hale belirliyor. Yeni dik duruşta saç tepesi y=34, etek tabanı y=122. Böylece 74 × 216 / 179 ≈ 89 px. Asa yüksekliği bu hesaba girmez. Shilda için merkez x=52, Noroi için x=48. Önerilen küçük ayrıntılar Shilda'da 5×5 px zambak, yaklaşık 13 px çaplı halka, 2×3 px taş ve iki karakterde 1–2 px iris. Koyu dış çizgi 1 px. Bunlar son ölçekte elle kontrol hedefleri.

## 2 · Ana yöntem · tek hareket, tek yatay şerit

`gflow_generate_image` için `model="nano3"`, `aspect="16:9"`, `count=1`. Shilda referans sırası [Shilda panosu](../shilda_design_board.png), [keeper_sheet.png](../../../../assets/characters/keeper_sheet.png), [Noroi idle/00](../../../../assets/characters/noroi_motion/idle/00.png). Noroi ileride açılırsa ilk referans [Noroi panosu](../noroi_design_board.png), ikinci kendi idle karesi, üçüncü keeper atlası. İki panoyu aynı istekte karıştırma. İlk şerit onaylandıktan sonra aynı formun onaylı tek karesi dördüncü referans olabilir.

**Tam istemin kurulumu** aşağıdaki şerit metni + bir kimlik bloğu + tablodan tek İngilizce hareket + ortak dışlamalar + o kimliğin dışlamaları. Blokları satır sonuyla birleştir. `{N}` yerine tablodaki kare adedini yaz. Örneğin ilk aday `8` + `S` + `observe` + `X` + `XS`. Dışlamalar da aynı `prompt` alanına gider. Hareketler soldan sağa zamanda ilerler.

### Şerit metni

```text
Draw exactly {N} consecutive animation frames of ONE identical character in ONE horizontal row, read left to right. Divide the full width into {N} equal invisible slots. Center the body root in each slot, leave clear green gaps between silhouettes, and keep every extremity inside its slot. Use blank space above and below the row as needed. Never stretch the figure to fill the canvas. Use reference 1 only for the specified character design. Use references 2 and 3 only for sprite proportions, pixel density and edge treatment. If supplied, reference 4 locks this character's exact model and colors. Ignore reference layouts, lettering, measurements, scenery and other figures.
Locked orthographic side-scroller camera at torso level. Strict right-facing profile, nose to screen right, anatomical right side visible, one eye. Same lens, anatomy, costume, lighting, palette and scale throughout. Animate in place on one invisible baseline. Preserve the same ground anchor even when bending or airborne. Distinct successive poses, no duplicate closing frame in loops.
Gothic facility frozen at 03:14 on 17 June 1927. Convey mood through posture and costume alone. Crisp hand-placed square pixel clusters, one dark plum pixel around the outer contour at game scale, restrained internal lines, two or three flat values per material, muted light from upper left, at most 16 character colors. Solid uniform chroma green #00FF00 everywhere outside the sprite, including enclosed holes. Only the background may contain green.
```

### S · Shilda, iki hâl için ortak

```text
Shilda, a very tall, slender, physically present adult guardian, 216 cm, about six and a half heads tall. Quiet protective gaze, chin slightly raised, pale face, tiny clear crimson iris. A deep red lily above the visible ear anchors two broad flowing masses of silver-white hair reaching the calves, swept back to screen left. A short pale forelock frames the face without covering the eye. High black lace collar, fitted obsidian bodice, narrow waist with one pale metal clasp, draped bell sleeves with ash-grey edges, floor-length black Gothic gown opening onto a deep wine-red pleat, short trailing train. Keep the hair lighter than the sleeve and the sleeve lighter than the skirt.
Her right hand holds one slender upright ceremonial staff ahead of her on screen right. Its continuous dark shaft ends in a small open silver ring with four compass points and a crimson diamond suspended at its center. Leave daylight between ring and face. Keep the same hand, shaft length and ring geometry in every pose. The free left hand performs gestures. In a neutral stance the body from crown to hem is 89 pixels tall in a 104 by 128 game cell, excluding the staff finial.
```

### N · Noroi normal, arşiv

```text
Noroi in his NORMAL exploration form, 179 cm, slim young man, about five and a half heads tall, tired but alert. Short tousled ash-white hair with a single hooked cowlick, pale face, ONE crimson anatomical RIGHT iris, muted grey left iris. Keep the visible right eye clear beneath the fringe. High charcoal collar, folded muted maroon scarf, dark weathered charcoal travel coat with a torn pale lining trailing behind the knees, narrow brown diagonal satchel strap with a small rectangular worn tag, belted dark trousers and two clearly separated strapped black boots. Relaxed shoulders, slightly forward head. In a neutral stance the body from cowlick to soles is 74 pixels tall in a 96 by 96 game cell.
```

### C · Noroi lanetli, arşiv

```text
Noroi in his CURSED form, the same 179 cm slim young man with the same face, short tousled ash-white hair, single hooked cowlick, body proportions, belt, brown strap, dark trousers and strapped boots as his normal form. ONE crimson anatomical RIGHT iris, muted grey left iris. One short branching crimson mark descends from the right eye. Replace the compact outer coat silhouette with a pale weathered stone-grey shoulder wrap split into three broad uneven torn tails lifting behind him, exposing the dark inner tunic. One tiny broken crimson circle on the near shoulder, a narrow wine fold at the collar. Tension in the shoulders and fingers. Keep the face readable. In a neutral stance the body from cowlick to soles is 74 pixels tall in a 96 by 96 game cell.
```

### Dışlamalar · X + XS veya X + XN

**X**

```text
Avoid front or three-quarter poses, top-down perspective, chibi proportions, camera motion, scale changes, recentering on cloth, clipped tips, touching frames, duplicate actors inside a slot, extra limbs, costume drift, painterly rendering, blur, antialiasing, gradients, bloom, dithering, stray speckles, ground shadows, floor lines, scenery, grids, borders, labels, watermarks and checkerboards.
```

**XS**

```text
No head halo, crown, wings, horns, floating ghost body, lab tunic, blue eyes, cropped hair, bright white dress, second staff, detached ring, bent shaft, hand switching, repeated jewelry or lace noise. Keep the temple lily in place even during the flower gesture.
```

**XN** · N ve C için

```text
No red left iris, paired glowing eyes, red eye socket, giant seal, floating halo, energy ribbons, luminous chest core, plate armor, oversized cape, long silver hair, flower ornament or staff. Do not combine both costumes or show a transformation sequence.
```

## 3 · Shilda hareketleri

[keeper.tres](../../../../assets/characters/keeper.tres) içinde **10 klip, 9 fiziksel satır** var. Hücreler 104×128. Konumlar sıfır tabanlı satır/sütun. Her hareket tek şerit olur. `flower` ancak yerleştirme sırasında üçe ayrılır. `observe` Bekçi'nin idle'ı, `dash` hızlı geçişidir. Yeni bir `run` klibi gerekmez.

| Klip | Kare / fps | Oynatma | Satır / sütun | Motion prompt |
|---|---:|---|---|---|
| `observe` | 8 / 7 | Döngü | 0 / 0–7 | Stand watch. Rest, inhale, lift shoulders one pixel, hold, exhale, soften the eyelid, reopen, settle just short of rest. Let the rear hair tips follow one beat late. Lock the staff foot and hem. |
| `walk` | 8 / 10 | Döngü | 1 / 0–7 | Walk in place with measured weight. Near heel contact, down, passing, rise, far heel contact, down, passing, rise. Alternate the leading fold under the hem. Lift the staff tip slightly, advance and plant once per stride. Delay the train by one beat. |
| `attack` | 8 / 16 | Tek | 2 / 0–7 | Brace, draw the free hand inward, gather the sleeve, lean forward, extend an open palm sharply, hold the command, retract, settle. Keep the staff upright and the palm readable beyond the sleeve. No projectile. |
| `grieve` | 8 / 6 | Tek | 3 / 0–7 | Look down, lower chin, fold shoulders, bend knees, sink to one knee, bow deeply, let the hair settle, hold the bowed pose. Slide the gripping hand down the planted shaft. Keep the free hand empty. |
| `talk` | 6 / 8 | Döngü | 4 / 0–5 | Speak softly. Lips closed, small opening, half close, open again with a slight palm turn, close, ease the wrist back. Change only a tiny mouth cluster. Keep the eye, crown and staff steady. |
| `warn` | 6 / 8 | Tek | 5 / 0–5 | Focus the gaze, raise the free elbow, unfold the forearm, turn the palm outward, spread the hand into a clear stop silhouette, hold firmly at shoulder height. No forward lunge. |
| `dash` | 6 / 12 | Tek | 6 / 0–5 | Compress, tip forward, drive low, reach maximum lean with hair streaming left, brake, recover upright. Lift the staff tip just clear of the baseline and carry the rigid staff close. Keep the entire train inside the slot. |
| `flower` | 6 / 6 | Tek | 4/6–7 → 5/6–7 → 6/6–7 | Cup a separate small red blossom, show it against the dark sleeve, kneel, reach down, open the fingers at ground level, pause with the empty hand low. Leave the permanent hair lily untouched. No persistent flower on the floor. |
| `disappear` | 5 / 8 | Tek | 7 / 0–4 | Start fully solid. Erase the lower hem and staff foot, then everything below the waist, then leave only head and ring fragments, finally leave one tiny dark cluster. Use crisp green cutouts rising from below, no translucent fade. Keep surviving shapes at their original coordinates. |
| `human_idle` | 8 / 7 | Döngü | 8 / 0–7 | Same tall woman, gown, lily, red iris and staff. Relax the shoulders, breathe in gently, lift the chest, soften the gaze, dip the chin, exhale, release the fingers slightly, ease back. Keep both feet grounded and the staff planted. |

## 4 · Noroi hareket arşivi

[noroi.tres](../../../../assets/characters/noroi.tres) ve [noroi_motion](../../../../assets/characters/noroi_motion/) altındaki 14 hareket iki form için de aynı zamanlamayı kullanır. N veya C seçilir. `carry_*` karelerinde yük karaktere çizilmez. `walk` ve `talk` Noroi kaynağında yok.

| Klip | Kare / fps | Oynatma | Motion prompt |
|---|---:|---|---|
| `idle` | 4 / 8 | Döngü | Rest, inhale with a one-pixel chest lift, exhale, let the scarf settle a beat late. Keep boots fixed and the right iris visible. |
| `run` | 8 / 14 | Döngü | Run in place. Near foot contact, compression, passing, flight, far foot contact, compression, passing, flight. Oppose arms and legs. Separate the boots and let the rear cloth lag behind the hips. |
| `jump` | 3 / 12 | Tek | Bend knees, extend through the toes, tuck the knees with coat tails hanging down. Keep the takeoff anchor fixed. The game supplies upward travel. |
| `fall` | 3 / 12 | Tek | Uncurl from the apex, spread forearms for balance, reach the boots down as the loose cloth lifts. Hold the last airborne silhouette. No landing. |
| `land` | 3 / 12 | Tek | Touch down on both boots, compress into bent knees as the scarf drops, rise toward neutral. Hold the soles on the baseline. |
| `attack` | 6 / 16 | Tek | Shift weight back, pull the near arm in, step into a low reach, snap the arm straight with a short thin crimson crescent at the fingertips, retract, regain balance. Keep the full gesture inside the cell. |
| `dash` | 3 / 16 | Tek | Load low, pitch almost horizontal with the loose fabric streaming behind, catch the weight on the forward foot. Keep a single clean silhouette without a trail. |
| `hurt` | 2 / 10 | Tek | Flinch back with shoulders raised, then fold slightly forward with knees bent. Keep the head facing right and both feet beneath the body. |
| `death` | 5 / 10 | Tek | Lose balance, buckle at the knees, drop to one knee, tip forward onto the forearms, finish still on the ground with the head to screen right. Keep the whole body in frame. |
| `soul_cast` | 4 / 12 | Tek | Gather the hand near the chest, unfold the elbow, present one tiny crimson point at the fingertips, release and lower the wrist. No large aura or detached projectile. |
| `interact` | 4 / 12 | Tek | Notice something at chest height, extend a relaxed hand, make a small fingertip contact, withdraw. Leave clear empty space ahead of the fingers. |
| `push` | 4 / 8 | Döngü | Brace both palms against one invisible vertical plane, load the rear knee, drive through the legs, switch the supporting foot. Keep the palms at a constant horizontal position. |
| `carry_idle` | 4 / 8 | Döngü | Brace under an unseen load, breathe in, settle the shoulders, let the cloth relax. Keep both forearms steady and leave the load area empty. |
| `carry_run` | 4 / 10 | Döngü | Take short weighted running steps in place. Near foot contact, passing, far foot contact, passing. Keep the forearms braced, limit torso bounce and leave the carried object out. |

## 5 · PixelLab yedeği

**Güncel plandaki dönüşüm seçeneği.** Gerekirse tek bir temizlenmiş, oranı korunmuş ve hedef hücre oranına boşlukla oturtulmuş kare için `image_to_pixelart` kullanılabilir. `image_url` o kareyi gösterir. Shilda için `output_width=104, output_height=128`, Noroi için `output_width=96, output_height=96`. İkisinde de `faithful=true, init_image_strength=200`. Bu dönüştürücü metin istemi almaz. Her kareyi bağımsız yeniden çizdirmek titreşim riski taşır.

**İlk talepteki doğrudan karakter tarifleri, arşiv.** Aşağıdaki `create_character` reçeteleri alternatif yöntem içindir. Her satır ayrı bir kimliktir. `description` için işaret edilen İngilizce blokları aynen, birer boşlukla birleştir. `P` aşağıda. Şerit metnini burada kullanma. Araçta bağımsız `negative_prompt` alanı yok, bu yüzden X ve XS/XN metinleri açıklamaya eklenir.

| name | size | description | Seçilecek yön | Nihai hücre |
|---|---:|---|---|---|
| `Shilda` | 128 | S + P + X + XS | `east` | 104×128 |
| `Noroi_Normal` | 96 | N + P + X + XN | `east` | 96×96 |
| `Noroi_Cursed` | 96 | C + P + X + XN | `east` | 96×96 |

**P**

```text
Full-body side-scrolling pixel art character. For the east view, face screen right in exact profile, showing the anatomical right eye. Upright neutral stance, readable silhouette, generous breathing room around the feet and hair. One-pixel dark plum contour, medium detail in compact clusters, basic hard-edged shading with two or three values per material, muted highlights from upper left, transparent background.
```

Üçü için ortak parametreler

```json
{
  "mode": "v3",
  "body_type": "humanoid",
  "view": "side",
  "n_directions": 8,
  "outline": "single color outline",
  "shading": "basic shading",
  "detail": "medium detail"
}
```

Metinden v3 sekiz yön üretir. `size` kare tuval değeridir, görünen boyu garanti etmez. `outline` ve `detail` yönlendiricidir. v3 `shading` parametresini yok saydığı için gölgelendirmeyi P içinde de yazdım.

**Hareket uyarlaması.** `animate_character` için ilgili `character_id`, `mode="v3"`, `directions=["east"]`, `animation_name` olarak klip adı, `keep_first_frame=false`. `action_description` alanına aşağıdaki cümle ve ilgili tablonun İngilizce hareketi gelir. `disappear` için “green cutouts” yerine “transparent cutouts” kullanılır.

```text
Keep the original east-facing profile, proportions, colors and costume throughout. Animate in place without camera movement, background, ground shadow or duplicate end pose.
```

v3 çift sayıda 4–16 kare alır. 4, 6, 8 kareli kliplerde `frame_count` doğrudan tablodaki sayıdır. 2 ve 3 kare için 4, 5 kare için 6 istenir. Fazladan ara poz için hareket metnine “Interpolate one extra in-between before the final pose.” eklenir. İki karelik `hurt` için bunun yerine “Interpolate two in-betweens between the two key poses.” kullanılır. Sonra ana pozlar seçilir, ilk ve son korunur. Kaynak klip süreleri ve kare sayıları değişmez.

## 6 · Kabul ölçütleri ve riskler

- **Geniş şerit ve yanlış ölçek.** 16:9 oranlı sekizli şeritte her bölme dar kalır. Üst ve alttaki boşluğu koru. Tam bölmeyi 104×128'e esnetme. Eksik, birleşmiş veya ikinci satıra taşmış kare kabul edilmez. Bir dik duruştan belirlenen tek ölçeği bütün klibe uygula. Eğilme, ölüm ve kaybolmada her pozu kendi sınır kutusuna göre büyütmek hareketi bozar.
- **Zemin kayması ve titreşim.** Fonu ayır, aynı kök noktasını ve tabanı hizala, nearest-neighbour ile ölçekle, form başına sabit palete indir. Taşın, gözün ve zambağın rengini palette koru. Bir piksellik kontur kesiklerini ve yeşil saçakları elle temizle. Sonucu önce gerçek boyda, sonra büyüterek ve döngü hâlinde kontrol et.
- **Asa ve saçın birleşmesi.** Göz, zambak ve asa taşı ayrı üç kırmızı leke olarak okunmalı. Halka yüzü örtmemeli. `dash` sırasında saç ve asa uçları hücreye sığmıyorsa hareket açıklığını daralt. Gövdeyi küçültme. `flower` sırasında saçtaki zambak kaybolmamalı.
- **Ters göz.** [Oyuncu denetleyicisi](../../../../scripts/player/player_controller.gd) sola bakarken `flip_h` kullanıyor. Sağ profilin düz aynası kırmızıyı sol göze taşır. Noroi ileride ele alındığında sol profil için ayrı göz düzeltmesi veya yön bazlı yüz katmanı gerekir. İstemin tek başına çözemediği bir uygulama sınırı.
- **Formların karışması.** Lanetli Noroi'yi yalnızca renklendirmek, paçavraların dış çizgisini ve omuz işaretini kaybettirir. İki formu ayrı silüetlerle karşılaştır. Shilda'nın insan hâlinde ise aynı silüeti koru. Eski atlas yalnızca piksel dili ve hareket ritmi için referanstır.
