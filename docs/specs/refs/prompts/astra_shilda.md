# Shilda • Bekçi için tek kare tasarım önerisi

14 Aralık 2026 · v1.21.1 · A-Shilda / Astra · Yalnızca görsel deneme. Oyun dosyaları ve animasyonlar değişmedi.

**Önerim A'yı temel almak.** A'nın etek katları, kolun altındaki bordo astar ve asa başı karakteri tanımlıyor. B'nin şakakta açılan zambağını ve saçtaki geniş açık renk alanlarını A'ya taşırdım. B'de asa ucu saç tepesinin 4 px altında kalıyor ve saç tek kurdele gibi akıyor. İkisi de elle son temizlikten geçecek adaylar.

| [A • katmanlı giysi](../staging/shilda_astra/shilda_observe_a.png) | [B • sade saç](../staging/shilda_astra/shilda_observe_b.png) |
| --- | --- |
| ![A, sağa bakan Shilda, geniş gümüş halkalı asa ve dalgalı saç](../staging/shilda_astra/shilda_observe_a.png) | ![B, sağa bakan Shilda, sade gümüş saç ve dar halkalı asa](../staging/shilda_astra/shilda_observe_b.png) |
| Gövde ve saç y=34–122. Asa tepesi y=27. Tüm çizim x=12–85. | Gövde ve saç y=34–122. Asa tepesi y=38. Tüm çizim x=10–75. |

## Reddedilen karede kimlik nerede kayboldu?

[Karşılaştırmada](../staging/shilda/scale_compare_4x.png) boy farkı doğru yöne gidiyor. Sorun özellikle üç bölgede görülüyor.

1. **Baş ve asa.** [Panoda](../shilda_design_board.png) çiçeğin sivri taç yaprakları beyaz saçın dışına taşıyor. Denemede küçük, yuvarlak bir lekeye dönmüş. Koyu asa başı da baklava gibi okunuyor. [Son prompttaki](final.md) “small silver ring” ve “tiny crimson crystal” ifadeleri bu ayrıntıları küçültüyor. Açık gümüş çemberin içinden geçen haç, ortada kızıl dört uçlu yıldız ve iki ayrı damla için piksel ayırmak gerekiyor.
2. **Omuz ve ağırlık merkezi.** Göğüs çizgisi öne çıkmış, el ile dirsek arasındaki kumaş daralmış. Çeneyi yere paralel, omzu düşük, beli başın altında tut. Elin altından sarkan kumaşı bordo iç yüzü görünen geniş bir çan gibi aç. Kolun dış çizgisiyle asa arasında boşluk bırak. Böylece izleyici önce sakin yüzü ve eli okur.
3. **Saç ve etek.** Reddedilen karede açık renkli saç kalça civarında bitiyor. Aşağıdaki açık çizgi etek fırfırı gibi okunuyor. Saçın son kıvrımı yerde eteğin solundan çıkmalı. Etekte siyah çekirdeği koru, önüne binen üç çapraz kumaş ucunun arasından bordo astarı göster. İnce zincir ve nakış ilk elenecek ayrıntılar.

[Neon](neon.md) ve [Opus](opus.md) önerilerindeki sabit palet ile yakın plan referansları yararlı. [Neon'un oyu](vote_neon.md) ve [Opus'un oyu](vote_opus.md) sonrasında seçilen şerit yöntemini, tek kare okunana kadar ertelerdim. Sekiz kareyi bir arada üretmek, aynı kusuru sekiz kez tekrarlama riski taşıyor.

## Ölçek ve renk

[BRIEF](BRIEF.md) öncelikli. [Noroi panosundaki](../noroi_design_board.png) 179 cm ve oyundaki 74 px, 216 cm için 89,30 px verir. İki form da 89 px. Shilda panosundaki 178 cm etiketi bu ölçüyü değiştirmiyor. Saç tepesi y=34 ve zemindeki son opak satır y=122 dahil. Asa ölçüye girmez. Gövde merkezi yaklaşık x=52. Sağa bakan tek profil, kızıl göz, fiziksel beden, baş arkasında hale yok. `human_idle` aynı giysi ve asayla, yalnızca omuzları daha gevşek. Eski tunik ve asa kısıtı için bu görevdeki istisna [BRIEF](BRIEF.md) içinde kayıtlı.

[Sanat rehberindeki](../../ENEMY_LORE_ART_BIBLE.md) 17 Haziran 1927, 03.14'te donmuş tesise mat metal ve soluk kumaş yakışıyor. İki kareye uygulanan 15 renk aşağıda. Ara tonlar yalnızca bu denemenin paletine ait.

| Bölge | Rehberden | Deneme için ek tonlar |
| --- | --- | --- |
| Kontur, gövde, koyu etek | `#221B27` `#322A39` `#493F51` | `#421D30` |
| Tül, saç, gümüş, ten | `#AB98A9` `#E1D3D1` | `#705E72` `#8E8196` `#C5BED0` `#E8E4EC` `#F3CAC0` |
| Astar, zambak, göz, yıldız | `#521D29` `#7E2D3A` | `#A73651` `#E2576A` |

Tül etkisini örtüşen kumaşlarda bir ton koyulaşma ve kesintili fildişi kenarla ver. Alfa yalnızca 0 veya 255. İki PNG'de de rehberdeki doygunluk ve parlaklık eşiğini birlikte aşan opak piksel yok. Sınır %1,5.

## Üretim ve hareket önerisi

1. **Ana kare.** Yerleşik `image_gen` ile tek poz üretildi. A için Shilda panosu ve yalnızca piksel yoğunluğu için Noroi'nin `idle/00.png` karesi kullanıldı. B, A'nın yüksek çözünürlüklü çıktısı ve Shilda panosundan türetildi. Reddedilen kareyi görünüş referansı olarak verme.
2. **Izgaraya oturtma.** ImageMagick ile en yakın komşu örneklemesi, %50 alfa eşiği ve sabit palet uygulandı. Renk dağıtma kapalı. Örnekleme başlangıcını seçerken göz, halkanın yatay kolu ve kesintisiz asa sapı birlikte kontrol edildi. İki deneme 104×128 RGBA. Noroi ile aynı tabanda 1× ve 4× incelendi. Motor içinde kontrol yapılmadı.
3. **Elle temizlik önerisi.** A'daki saçın orta bölümünde tek piksellik gölge kümelerini birleştir, iki açık tutam ve aralarındaki boşluğu koru. Zambağa yaklaşık 10×11 px ayır, yaprak aralarına 1 px koyu çentik koy. Gözde 1 kızıl pikseli koru. A'da yaklaşık 17 px görünen çemberi 13–15 px çapa indir, haç kollarını çemberin iki yanına 2'şer px taşır. Sapı x=73'te sabitle. Yıldızın dört ucunu ve iki damlayı 1× görünümde sayabilmelisin. Etek ile saç zemine ayrı ayrı değsin.
4. **`observe` deneme döngüsü.** Mevcut `keeper.tres` düzeninde 8 kare, 7 kare/sn. Temizlenen tek kareyi çoğalt. 1–2'de sakin tut, 3–4'te omuz ve yakayı 1 px kaldır, 5–6'da indir, 7–8'de kumaşı dinlendir. Çan kolun en alt kıvrımı bir kare, saçın orta kıvrımı iki kare geciksin. Tutma noktası, çember, etek tabanı ve yerdeki saç ucu sabit kalsın. Göz kırpmayı her 1,14 saniyede tekrarlama.
5. **Kontrol.** Önce 8→1 geçişinde titreme ve boy kayması, ardından 640×360 görünümde Noroi yanında yüz, zambak, asa, kol ve etek ayrımı kontrol edilir. Onay sonrası diğer hareketlere aynı ana kare referans olur. Bu aşama bir öneridir.

## Kullanıma hazır üretim metinleri

İngilizce bloklar iki denemenin üretim metnidir. Ayrı negatif alanı olan araçlarda sondaki yasakları o alana taşı. Aşağıdaki ortak negatif blok yeniden üretim için ek koruma sağlar.

### A • Ana kare

```text
Adapt image 1, Shilda's design board, into ONE tiny full-body pixel-art idle sprite for a gothic 1927 side-view game. Image 2 is only the pixel density and rendering reference, do not draw the boy. True right-facing profile, orthographic. One tall, slender adult woman 216 cm, solemn and protective, one calm crimson eye, relaxed chin and shoulders, upright spine. Small adult head, about one seventh of body height. Black high lace collar and closed bodice.
Preserve these large graphic shapes. One LARGE open crimson lily with visibly separated pointed petals at the near temple. Long silver WHITE hair in broad S-shaped locks flowing LEFT behind her, clearly reaching and curving ON THE FLOOR, separated by open space from the skirt. Elegant black and burgundy triangular floor-length gown with three large overlapping diagonally pointed pale smoky lilac translucent-looking overskirt panels, wine-red lining, silver cross at waist. Fully covered feet. Near arm reaches forward to the right to hold the staff, elbow relaxed. A very large sheer bell sleeve hangs down as a triangular waterfall from the forearm, with a pale scalloped edge and a visible dark red reverse. Simulate sheer material with solid gray-lilac color steps.
Exactly one vertical planted ceremonial staff clearly separated in front of her on the RIGHT, slender dark silver stem. The staff finial is just above her hair: an OPEN CIRCULAR silver ring as large as her head with a silver plus cross projecting beyond the rim, a CRIMSON four-point star at its center, two separate dangling red crystal drops, one on each side. Keep negative spaces within the circle.
Draw as a simple hand-pixelled low-res game sprite only 89 logical pixels from crown to hem, readable at thumbnail size. Bold square pixel clusters, crisp stepped 1px plum-black outlines #221B27, 3 flat shades per material, muted ivory, lilac grey, charcoal, oxblood and crimson. Single full figure centered with clear margins, genuinely transparent background. No other views, sheet, text, props, scenery, shadow or floor. No soft edges, gradient, glow, halo, floating effects, cape, rose, short hair, cleavage, exaggerated anatomy, fashion pose, chibi or complex micro-patterns.
```

### B • A üzerinden sadeleştirme

```text
Create a second clean low-resolution game sprite variant of image 1. Preserve the woman, profile facing RIGHT, tall slender adult proportions, red eye, calm and noble protective standing pose, floor length white hair, layered diagonal gothic gown, dramatic bell sleeve, and vertical silver ceremonial staff in front on the right. Use image 2 for design and material reference only. ONE full body, true transparent background.
At tiny game size the face should draw the eye first. REDUCE diameter of the silver staff ring by a third, keep it a true round open ring with a silver + cross protruding through its edges, little crimson four-pointed star inside and two red crystal drops dangling symmetrically. The ring is only as wide as her face. Leave space between the staff and hem. Staff top just above her hair.
Make clean, bold, flat, uninterrupted shapes like a hand-drawn 16-bit sprite, about 89 pixels tall. Fewer tones, 15 colors. Increase the SILVER WHITE in her hair, like a broad smooth river sweeping down her back in two big curved locks reaching and resting on the ground to the left. Retain the big lily of six distinct pointed crimson petals behind her ear. Her high black lace collar, fully covered torso, relaxed shoulders and straight spine show dignity. Black triangular skirt folded in three clear broad smoky-lilac angular tiers with dark burgundy lining and one tiny silver belt cross. Near arm slightly bent, holding the planted staff at waist level with a long flared sheer-looking pale bell sleeve falling from the forearm, burgundy on its underside. Strong dark plum pixel outline, flat opaque pixel shading, only 2 tones per fabric.
No gradients, realistic rendering, antialiasing, pixel noise, dots, soft shadow, glow, halo, cleavage, chibi, text, board, floor or other elements.
```

### Ortak negatif blok

```text
front view, looking left, three-quarter fashion pose, arched back, low neckline, chest emphasis, childlike proportions, short hair, waist-length hair, hair ending above floor, tiny rose, round rosette, straight tube skirt, single flat dress, tight sleeves, opaque white cape, floating halo, diamond-shaped staff head, solid disk, missing horizontal crossbar, missing red star, missing pendants, extra staff, cropped feet, visible shoes, translucent body, semitransparent edge pixels, bloom, airbrush, gradients, antialiasing, scattered dithering, floor shadow, text, sheet, second character
```
