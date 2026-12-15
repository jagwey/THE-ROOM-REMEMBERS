# Anti-Slop Görsel Denetim — Ajan 2: Renk Uyumu, Portreler, Diyalog Baloncukları ve HUD Bütünlüğü

**Proje:** THE ROOM REMEMBERS (`v1.21.1`, Godot 4.7.2, `640×360` canvas_items → `1920×1080` 3× ölçek)
**Kapsam:** Noroi/Shilda sprite paletleri, portre seti (`assets/portraits/`), diyalog kutuları/baloncukları (`assets/trr_refresh/dialogue/`), madalyon çerçevesi (`portrait_medallion.gd`), HUD vurguları (`palette.gd`, `hud_controller.gd`, `hud.tscn`, `torimon_ui.tres`), dünya etkileşim etiketleri (`interact_glow.gd`, `keeper_controller.gd`) ve oda atmosferleri (`room_atmosphere.gd`, `curse_vfx.gd`).
**Kullanıcı Şikâyeti (Kök Tetikleyici):** *"Karakterlerin baloncuklarla fln renkleri uyumsuz."*

---

## Yönetici Özeti (Kök Neden Teşhisi)

Kullanıcının ilk bakışta hissettiği renk ve stil uyumsuzluğu tek bir hatadan değil, **beş katmanlı bir görsel parçalanmadan** kaynaklanıyor:

1. **Diyalog Baloncukları %96.08 Özdeş ve Gürültülü:** `dialogue_default.png`, `dialogue_memory.png` ve `dialogue_warning.png` dokularının **85.606 / 89.100 pikseli (%96.08) bit-bazında birebir aynıdır**. `Default` ile `Memory` (Noroi) arasındaki maksimum RGB kanal farkı **13/255** (insan gözüyle sıfır ayrım); buna karşın her bir "piksel-art" doku **2.191 benzersiz RGB rengi** (düz koyu dolgunun içinde bile 49 gürültülü `#1D1621..#1F1823` pikseli) barındıran bulanık AI çıktısıdır.
2. **Konuşmacı Kimliği Çöküşü (`hud_controller.gd`):** `Shilda` ve `???` aynı `DIALOGUE_WARNING` dokusunu paylaşır; `Noroi` fark edilemeyen `DIALOGUE_MEMORY` dokusunu alır; `X` / `Anlatıcı` `DIALOGUE_DEFAULT` alır. `dialogue_speaker` etiketi istisnasız **herkes için sabit `Palette.IVORY` (`#E1D3D1`)** kalır; `dialogue_continue` oku/elması sönük gri `#7E7472` olarak sabitlenir; madalyon çerçevesi tüm karakterlerde aynı **soluk lila + hardal sarısı** çift halkasını çizer.
3. **Kanonik Dışı "Sarı Altın" (`Palette.GOLD` / `GOLD_DIM`) Sızıntısı:** Ne kanonik moodboard (`data/meta/palette.json`), ne `shilda_design_board.png`, ne de `noroi_design_board.png` içinde parlak sarı-altın vardır (Noroi tasarım panosundaki metal bile soğuk-gül bronz `#9D6D69`'dur). Buna rağmen `palette.gd` içine sonradan eklenen `GOLD` (`#FFD180`, `%100` doygunluk) ve `GOLD_DIM` (`#C79E4C`, hardal) tüm oyuna yayılmıştır: madalyon iç halkası (**ΔE = 54.2** çatışma), `RoomHeader` (`ODA 11/27/36`), `InteractChooser`, `TargetChip`, seçim butonları ve `InteractGlow`. Hatta `journal_map.gd:11` kendi içinde `const GOLD := Palette.CRIMSON` yazarak bu rengi fiilen reddetmiştir.
4. **Dört Farklı Çözünürlük/Stil Katmanının Tek Kutuda Çarpışması + Yıkıcı Shader Tint:** Tek bir diyalog kutusu içinde (a) 3× büyütülmüş kalın AI-gürültülü piksel-art NinePatch çerçeve, (b) 1080p yerel çözünürlükte yumuşak vektörel `draw_arc` halkası, (c) `LINEAR_WITH_MIPMAPS` yüksek çözünürlüklü anime portreler ve (d) kaba bitmap `Pixeloid Sans` fontu üst üste biner. Üstüne `portrait_medallion.gd` shader'ı Noroi'nin tenini **-62.6° kaydırıp mor-gri ceset rengine (`#AA98B2` / `#8483A1`)**, Shilda'nın buzlu gümüş saçını ise **sıcak somon-pembeye (`#C198A2`)** çevirir.
5. **Noroi vs Shilda Sprite Paleti ve Dünya Okunabilirliği:** Shilda'nın sprite'ı **27 temiz kuantize renkle** buzlu lavanta saç (`#E8E4EC`, `#C5BED0`, `#8E869B`) ve koyu mürdüm elbise (`#261A25`, `#432F3D`, `#622F3B`) taşırken; Noroi'nin sprite'ı **1.415 opak piksel içinde 1.153 benzersiz renk (%81.5 gürültü!)**, tasarım panosuna aykırı sıcak-toprak ten (`#DCB4A0`, Shilda teniyle **ΔE = 18.3** sıcak-soğuk çatışması) ve silikleşmiş/kaybolmuş kızıl vurgu (`#B47B7B`) taşır. Üzerine arka plansız beyaz dünya etkileşim etiketleri (`_color.lerp(Color.WHITE, 0.7)`) doğrudan karakterlerin açık renk saç/atkısının üstüne biner.

---

## 1. Diyalog Baloncuğu ("Baloncuk") vs Karakter Renk & Stil Çatışması

### 1.1. Üç Diyalog Dokusunun Piksel Düzeyinde Denetimi

İncelenen dokular:
- `assets/trr_refresh/dialogue/dialogue_default.png` (`540×165`)
- `assets/trr_refresh/dialogue/dialogue_memory.png` (`540×165`)
- `assets/trr_refresh/dialogue/dialogue_warning.png` (`540×165`)

| Doku | Boyut | Toplam Benzersiz RGB | İç Dolgu Ortalaması (ve Benzersiz Renk) | Üst Kenarlık Parlak Tonu (HSL) | Köşe Kırmızı Piksel Sayısı & Ort. |
|---|---:|---:|---|---|---|
| `dialogue_default.png` | `540×165` | **2.191** | `#1E1621` (`H=281° S=19% L=11%`, 49 gürültülü ton) | `#8D7A88` (`H=316.8° S=7.7% L=51.9%`) | 49 px (`#754A51`) |
| `dialogue_memory.png` | `540×165` | **2.191** | `#1E1621` (birebir aynı 49 ton) | `#847A95` (`H=262.2° S=11.2% L=53.4%`) | 6 px (`#57233A`) |
| `dialogue_warning.png` | `540×165` | **2.191** | `#1E1621` (birebir aynı 49 ton) | `#9F6B81` (`H=335.1° S=21.4% L=52.5%`) | 246 px (`#9B6473`) |

**Piksel Farkı (Diff) Ölçümleri (`89.100` toplam piksel):**
- `default` vs `memory`: Yalnız **3.494 px (%3.92)** değişiyor; **`diff > 15` piksel sayısı = 0 (%0.00)**, maksimum kanal farkı sadece **13/255** (kenarlık ΔE = **8.3**). Oyuncu gözünde `live_awakening_noroi_dlg.png` ile `live_awakening_narrator_dlg.png` arasında **hiçbir görsel fark algılanmıyor**.
- `default` vs `warning`: Aynı **3.494 px (%3.92)** kenarlık şeridinde maksimum fark **18/255** (`#897581` → `#9B667A`, ΔE = **14.4**).
- `memory` vs `warning`: Aynı **3.494 px (%3.92)** şeritte maksimum fark **27/255** (`#80758E` → `#9B667A`).
- **Yapısal Kusur:** Doku içindeki "piksel blokları" `540×165` üzerinde 2–3 px genişliğinde AI-upscale/gürültü katmanlarıdır (ör. `x=270, y=7..15` boyunca `#1F1622 → #1D1520 → #18121C → #8E7B89 → #8E7C89 → #1E1522` geçişi). `hud.tscn` üzerinde `640×360` viewport'ta `540×165` 1:1 yerleştirilip `1920×1080`'de 3× büyütüldüğünde `TEXTURE_FILTER_NEAREST` ile kaba 6–9 px basamaklı köşeler oluştururken içi hâlâ bulanık noise taşır.

### 1.2. Konuşmacı Eşlemesi ve Etiket Monotonluğu (`hud_controller.gd` & `hud.tscn`)

`scripts/ui/hud_controller.gd:197-237` ve `:423-462` incelendiğinde:

| Konuşmacı | Atanan Kutu Dokusu (`_skin_for`) | Konuşmacı Adı Rengi (`dialogue_speaker`) | Metin Rengi (`dialogue_text`) | Devam Oku (`dialogue_continue`) | Madalyon Çerçevesi | Tespit Edilen Sorun |
|---|---|---|---|---|---|---|
| **Noroi** (`noroi` / `noroi_sad`) | `DIALOGUE_MEMORY` | `Palette.IVORY` `#E1D3D1` | `Palette.IVORY` `#E1D3D1` | `#7E7472` / `#504550` | Lila `#AB98A9` + Sarı `#C79E4C` | Kutu Anlatıcı'dan ayırt edilemiyor (Δ≤13); sarı halka soğuk tintli yüzle çatışıyor. |
| **Shilda** (`shilda` / `_sad` / `_stern`) | `DIALOGUE_WARNING` | `Palette.IVORY` `#E1D3D1` | `Palette.IVORY` `#E1D3D1` | `#7E7472` / `#504550` | Lila `#AB98A9` + Sarı `#C79E4C` | `???` ile birebir aynı kutuyu alıyor! Ayrıca `_skin_for()` line 207 `PortraitsLib.key_for(speaker)`'ı `sad/stern` parametresiz çağırdığı için duygusal ton kutuya yansımıyor. |
| **`???`** (`shilda_unknown`) | `DIALOGUE_WARNING` | `Palette.IVORY` `#E1D3D1` | `Palette.IVORY` `#E1D3D1` | `#7E7472` / `#504550` | Lila `#AB98A9` + Sarı `#C79E4C` + 4× Lila Glow | Gizemli/belirsiz varlık olmasına rağmen Shilda'nın pembe-uyarı kutusunu alıyor; içerideki lila parıltı sarı halkaya ve pembe çerçeveye çarpıyor. |
| **`X` / `X?`** (`x_unknown`) | `DIALOGUE_DEFAULT` | `Palette.IVORY` `#E1D3D1` | `Palette.IVORY` `#E1D3D1` | `#7E7472` / `#504550` | Lila `#AB98A9` + Sarı `#C79E4C` | Anlatıcı kutusuna düşüyor; yabancı 3D portre sarı halkayla iyice sırıtarak kopuyor. |
| **Anlatıcı / `""` / `Sistem` / `Kayıt`** | `DIALOGUE_DEFAULT` | Gizli | `Palette.IVORY` `#E1D3D1` | `#7E7472` / `#504550` | Gizli | Karakter diyalogu ile neredeyse aynı gövde; sadece metin ortalanıyor. |

Ek kod kusuru: `hud.tscn:279-291` varsayılan metin rengini `Color(0.882, 0.827, 0.82, 0.95)` verirken `hud_controller.gd:178-179` bunu `UiTheme.apply_outlined(..., Palette.IVORY)` ile ezer; konuşmacı adıyla gövde metni arasında **sıfır renk hiyerarşisi** vardır.

### 1.3. `portrait_medallion.gd` Halkaları, Shader Tint Yıkımı ve Portre Tutarsızlıkları

`scripts/ui/portrait_medallion.gd:5-15` ve `:46-84` satırlarındaki renk matematiği tüm portreleri bozuyor:

1. **Çatışan Çift Vektör Halka (`_draw()`, satır 49–55):**
   - Dış halka: `Color(Palette.PALE_LILAC, 0.9)` (`#AB98A9`, `H=306°` soğuk lila, `1.5px` antialiased vektör).
   - İç halka: `Palette.GOLD_DIM` (`Color(0.78, 0.62, 0.3, 0.75)` → `#C79E4C`, `H=40° S=52%` **sıcak hardal sarısı**, `1.0px` antialiased vektör).
   - **Ölçülen Çatışma:** Dış lila halka ile iç hardal halka arasında **ΔE = 54.2** renk uzaklığı vardır. `live_awakening_noroi_dlg.png`, `live_awakening_shilda_dlg.png` ve `live_awakening_unknown_dlg.png` ekran görüntülerinde bu ince sarı halka kutunun soğuk mürdüm/lila çerçevesinden yabancı bir "ucuz mobil RPG altın çerçeve" gibi fırlar.
2. **Yıkıcı Çarpımsal Shader Tint'leri (`show_key()`, satır 69–83):**
   Portreler zaten boyalı ve kendi renk sıcaklıklarına sahipken, üstüne kaba RGB kanal çarpımı uygulanıyor:

| Portre Bölgesi | Ham Piksel Ort. (HSL) | Uygulanan Shader `tint` | Çıktı Piksel Ort. (HSL) | Ton Sapması & ΔE | Görsel Sonuç |
|---|---|---|---|---|---|
| `portrait_noroi` yanak | `#BDA2A9` (`H=343.9° S=16.8% L=68.9%`) | `vec3(0.9, 0.94, 1.05)` | **`#AA98B2`** (`H=281.3° S=14.2% L=64.9%`) | **-62.6°**, ΔE=**11.8** | Solgun-gül ten, **morarmış gri/lavanta ceset tenine** dönüyor; yanındaki sarı halkayla (H=40°) zıtlaşıyor. |
| `portrait_noroi` saç | `#C2AAB3` (`H=338.5° S=16.4% L=71.7%`) | `vec3(0.9, 0.94, 1.05)` | **`#AFA0BC`** (`H=271.4° S=17.2% L=68.4%`) | **-67.1°** | Kül beyazı saç soğuk eflatuna dönüyor; sprite'taki sıcak `#CBB8BB` saçla tamamen kopuyor. |
| `portrait_noroi_sad` yanak | `#938B9A` (`H=272.6° S=6.6% L=57.7%`) | `vec3(0.9, 0.94, 1.05)` | **`#8483A1`** (`H=242.6° S=14.0% L=57.5%`) | **-30.0°**, ΔE=**9.5** | Zaten renksizleştirilmiş portre **çivit mavisi/ölü yüz** oluyor. |
| `portrait_shilda` yanak | `#C09FA5` (`H=349.9° S=20.9% L=69.1%`) | `vec3(1.05, 0.94, 0.9)` | **`#CA9694`** (`H=1.6° S=33.7% L=68.9%`) | **+11.7°**, ΔE=**9.6** | Porselen ten **güneş yanığı şeftali-somon** tonuna itiliyor (`S: 20.9% → 33.7%`). |
| `portrait_shilda` saç | `#B8A2B4` (`H=310.6° S=13.4% L=67.9%`) | `vec3(1.05, 0.94, 0.9)` | **`#C198A2`** (`H=345.7° S=24.8% L=67.8%`) | **+35.1°**, sprite ile **ΔE=18.0** | İkonik buzlu gümüş-lavanta saç (`#C5BED0`/`#E8E4EC`) **sıcak kirli pembeye** dönüyor; ekranın altındaki Shilda sprite'ıyla renk bağlantısı kopuyor! |

3. **Yedi Portre Arasındaki Tutarsızlıklar (`assets/portraits/` — hepsi `384×384`):**
   - **Arka plan şeffaflık karmaşası:** `portrait_noroi.png` (%100 opak, `#221B27` zemin), `portrait_noroi_sad.png` (%100 opak, `#1A181F` daha koyu zemin) ve `portrait_x.png` (%100 opak, `#131016..#221E28` radyal degrade) opak zemine sahipken; `portrait_shilda*.png` (%39.2 şeffaf) ve `portrait_unknown.png` (%27.6 şeffaf) alfa kesimli gelir.
   - **Shilda alfa kesim kirlenmesi (`portrait_shilda*.png`):** Her üç Shilda portresinde **10.579 – 10.983 yarı-şeffaf piksel** ve koyu saç/yaka/taç kenarlarında açık gri-beyaz kesim halesi (alpha-fringe) görülür; koyu `#221B27` madalyon zemini üstünde yapıştırma sticker gibi durur.
   - **Shilda kanonik tasarım çatışması:** `shilda_design_board.png` (Human Form) ve `keeper_sheet.png`'deki `human_idle` animasyonunda **dikenli metal hale/taç YOKTUR** (yalnızca kızıl zambak saç tokası vardır). Oysa `portrait_shilda.png`, `portrait_shilda_sad.png` ve `portrait_shilda_stern.png`'nin tamamı hâlâ eski Guardian dikenli metal halesini taşır — insan formunda konuşurken bile sprite ile portre birbiriyle çelişir!
   - **`portrait_noroi` vs `portrait_noroi_sad` ton uçurumu:** İkisi aynı karakter olmasına rağmen normal portre ortalama parlaklık `L=64.7%` (`S=14.8%`) iken `_sad` varyantı `L=54.1%` (`S=5.7%`, neredeyse gri-tonlu) — fısıltı/yas anında karakter aniden farklı bir renk filtresine ışınlanmış gibi durur.
   - **`portrait_unknown.png` kontrast ve hale sorunu:** Siluet dolgu ortalaması `#3B3149`, madalyon zemini `#221B27` üzerinde yalnızca **1.37:1** kontrast verir (okunmaz). Bunu kurtarmak için `portrait_medallion.gd:51-53` içine eklenen 4 katmanlı `Palette.PALE_LILAC` daire parıltısı silueti netleştirmek yerine bulanık mor bir sis bulutu oluşturur; bu mor bulut hem iç sarı halkaya hem de kutunun pembe-uyarı çerçevesine çarpar. Ayrıca şeffaf köşelerde kirli `(137, 122, 135, 0)` RGB artığı taşır.
   - **`portrait_x.png` tamamen yabancı 3D stil ("AI slop"):** Noroi ve Shilda 2D anime çizgi-sanatı, `portrait_unknown` düz mor siluet çizimiyken; `portrait_x.png` yumuşak airbrush/3D render kapüşonlu gölge, parlak 3D kırmızı küre ve 5 kırmızı nokta ile **bambaşka bir oyundan alınmış** gibi durur.

### 1.4. Stratejik Tasarım Kararı: Yüksek Çözünürlüklü Anime Portre mi, Piksel-Art Portre mi?

Bu, projenin görsel kimliğini doğrudan belirleyen en kritik mimari karardır. İki yaklaşımı dürüstçe kıyaslayalım:

| Kriter | Seçenek A (ÖNERİLEN): Kilitli Paletli `64×64` / `72×72` Piksel-Art Portreler + Temiz 1× Piksel-Art Baloncuk | Seçenek B (Alternatif / Castlevania Hibriti): Yüksek Çözünürlüklü 2D Anime Portreler + İnce Vektörel/Yüksek-Çöz. Gotik Çerçeve |
|---|---|---|
| **Görsel Tutarlılık ("Zero Mixel")** | **Tam (%100).** Dünya sprite'ları, `Pixeloid Sans` fontu, `heart_full.png`, `modal_frame_9slice.png` ve `640×360` viewport ile birebir aynı piksel ızgarasında yaşar (*Blasphemous*, *Katana ZERO*, *Celeste*, *Signalis* standardı). | **Riskli (Hibrit).** *Castlevania: Order of Ecclesia* bunu başarır AMA yalnızca diyalog çerçevesi ve portre çerçevesi de yüksek çözünürlüklü/temiz vektörel gotik telkâri olduğunda ve font ince/keskin olduğunda. Kaba piksel NinePatch + kalın `Pixeloid Sans` ile yüksek-çöz. anime her zaman yamalı görünür. |
| **Renk Uyumu Garantisi** | **Mutlak.** 64×64 piksel portre, Noroi ve Shilda'nın sprite paletindeki **birebir aynı 16–20 hex rengini** kullanır; shader tint'ine hiç ihtiyaç kalmaz. | **Zorlu.** Yumuşak boyalı degradeler her ifadede kayabilir; 7 portrenin hepsini aynı renk/ışık standardında tutmak yüksek sanat disiplini gerektirir. |
| **Android Arm64 Mobil Okunabilirlik** | **Üstün.** `68×68` mantıksal piksel (`~140–204` fiziksel px) alanda keskin piksel-art portre pırıl pırıl okunur. | **Zayıf.** 384×384 ince saç telleri ve kirpikler küçük telefon ekranında mipmap çamuruna döner. |
| **Mevcut Varlık Maliyeti** | 7 portrenin tümü sıfırdan tek stilde `64×64` piksel-art olarak üretilir + 1 adet temiz piksel-art diyalog şablonu (konuşmacıya göre shader/palet swap veya 5 temiz varyant). | **Sanıldığı kadar ucuz değil!** Zaten 7 portrenin 5'i sorunlu (`shilda*` yanlış dikenli hale + beyaz kesim halesi, `unknown` yanlış hale + 1.37:1 kontrast, `x` 3D slop, `noroi_sad` renk kayması). Yani her hâlükârda portrelerin çoğu yeniden üretilecek + üstüne tüm diyalog çerçevesi yüksek çözünürlüklü telkâriye taşınmak zorunda kalacak. |

> **Net Öneri (Seçenek A — Birincil Tavsiye):**
> **`64×64` (veya `72×72`) keskin piksel-art portrelere (`TEXTURE_FILTER_NEAREST`) ve maksimum 12–16 renkli, AI gürültüsünden arındırılmış gerçek 1× piksel-art gotik diyalog kutusuna + köşeli/sekizgen piksel-art portre çerçevesine geçin.**
> Vektörel dairesel `draw_arc` madalyon yerine, kutunun piksel ızgarasına oturan **köşeleri pahlı (chamfered) gotik piksel çerçeve** kullanmak hem 4-katmanlı çözünürlük çarpışmasını tek hamlede yok eder, hem de Noroi/Shilda sprite renkleriyle diyalog kutusu arasında %100 kusursuz köprü kurar.
>
> *(Not — Kullanıcıya karar sorusu: Eğer ekip tasarım panolarındaki yüksek çözünürlüklü anime portre estetiğini duygusal çekiciliği nedeniyle özellikle korumak istiyorsa, **Seçenek B** yalnızca şu şartla uygulanmalıdır: kaba piksel `dialogue_*.png` tamamen kaldırılıp yerine `noroi_design_board.png` / `shilda_design_board.png` üzerindeki zarif ince-çizgi gotik telkâri çerçeve (`9-slice` yüksek çözünürlüklü veya crisp vector `StyleBox`) getirilmeli, shader RGB tint'leri kaldırılmalı ve 7 portrenin tamamı aynı 2D anime çizgisine ve opak `#181220` stüdyo zeminine sabitlenmelidir.)*

---

## 2. Sprite vs Oda Paleti, Işıklandırma ve HUD Çatışmaları

### 2.1. Noroi Sprite vs Tasarım Panosu vs Shilda Sprite

`palette_metrics.json`, `scale_and_palette_compare.png`, `noroi_design_board.png` ve `shilda_design_board.png` doğrudan karşılaştırıldığında iki ana karakter **farklı iki oyundan gelmiş gibi** duruyor:

| Özellik | `noroi_design_board.png` (Kanonik Hedef) | Mevcut Noroi Sprite (`noroi_motion/idle/00.png`) | `shilda_design_board.png` (Kanonik Hedef) | Mevcut Shilda Sprite (`keeper_sheet.png`) | Çatışma Analizi |
|---|---|---|---|---|---|
| **Benzersiz Renk Sayısı** | 9 temiz palet tonu | **1.153 renk** (`1.415` opak px = **%81.5 gürültü!**) | 6 temiz palet tonu | **27 renk** (temiz piksel-art) | Noroi bulanık AI/bilinear çamuru; Shilda keskin piksel-art. Yan yana durduklarında render kalitesi anında sırıtıyor. |
| **Ten Tonu** | Soft Pale `#D9AFAA` (`H=6.6°`) | Sıcak terracotta-şeftali `#DCB4A0` (`H=20°`) | Alabaster-gül (`#D8C6C7` ailesi) | Soğuk porselen lila-gül `#D6B2C0` (`H=337°`) | Noroi'nin teni Shilda'dan **ΔE = 18.3** daha sıcak/turuncu; portresindeki soğuk-mor tintli `#AA98B2` yüzle ise **tam zıt uçta**. |
| **Saç / Atkı** | Ash White `#D4B7B6`, Weathered Gray `#B28D93` | Kirli bej-gül `#CCB6BA` / `#CBB8BB` (`L=75%`) | Off-White `#D8C6C7` | Buzlu gümüş-lavanta `#E8E4EC` / `#C5BED0` / `#8E869B` (`H=263°–270°`, `L=91%`) | Shilda'nın saçı (`L=91%`) tüm odalarda spot ışığı gibi parlarken Noroi'nin saçı/atkısı soluk, kirli ve donuk kalıyor (**ΔE = 16.0**). |
| **Kızıl / Bordo Vurgu** | Muted Maroon `#6A2C3B`, Crimson Glow `#88212F` (`S=61%`) | **Neredeyse YOK!** Yalnız soluk kahve-pembe `#724C56` / `#A67678` / `#B47B7B` | Burgundy `#562636`, Crimson `#7C263B` | Temiz bordo `#622F3B`, `#6D3A46`, `#905D68` | Noroi'nin imza lanet/atkı kızılı sprite'ta tamamen solmuş; odadaki kızıl zambaklarla ve Shilda'nın bordosuyla bağ kuramıyor. |
| **Kontur / Koyu Giyim** | Charcoal `#382A33`, koyu kenar `#191317` | Açık mor-gri `#312735` (`L=18%`) & `#493B4A` | Obsidian `#1D171B`, Charcoal `#4C3C48` | Koyu mürdüm `#261A25` (`L=13%`), `#352532` | Noroi'nin `#312735` pantolon/bot konturu koyu oda duvarlarıyla (`#201823..#312130`) birleşip eriyor. |

### 2.2. Odalar Arası Okunabilirlik & Atmosfer Çatışması (`Awakening`, `Library`, `Mirrors`, `Core`)

Canlı ekran görüntülerinden ölçülen arka plan medyanları ve karakter/UI çatışmaları:

1. **Awakening (`live_awakening_*_dlg.png`, zemin medyanı `#201823`, ortalama `#312130`):**
   - Koyu mürdüm kemerler + canlı kızıl zambaklar + sol-altta parlak mor-mavi kapsül ışığı.
   - Noroi'nin koyu pantolonu (`#312735`) ve soluk atkısı taş mezar kalıntısının önünde siluet kaybediyor; `"Kırık Anı Parçası · oku"` beyaz dünya etiketi **doğrudan Noroi'nin atkısının ve Shilda'nın elbisesinin üzerine** oturup ikisini de bozuyor.
2. **Hafıza Kütüphanesi (`live_library_pair.png`, zemin medyanı `#291D36`, ortalama `#35253A`):**
   - `room_atmosphere.gd:215` kütüphane toz parçacıklarını sıcak sarı-okra (`Color(0.9, 0.74, 0.48)`) yaparken `ParallaxFar` soğuk mor (`#504862` lerp white), `mid.png` gece mavisi (`Color(0.46, 0.44, 0.72, 0.22)`) taşır.
   - Üstteki `ODA 11 · Hafıza Kütüphanesi` başlığı **parlak sarı altın** (`#FFD180` / `#C79E4C`) çizgiler ve elmaslarla parlıyor; alttaki `InteractChooser`'da seçili `▸ E · Kaydı dinle` satırı koyu bordo (`#521D29`) üstüne **parlak sarı `#FFD180`** yazılıyor; soldaki kitabın arkasında `halo.png`'nin bozuk çarpım rengiyle **turuncu-kırmızı halka** yanıyor; `"Kaydı dinle"` beyaz etiketi doğrudan Noroi'nin gövdesini kesiyor.
3. **Aynalar Salonu (`live_mirrors_pair.png`, zemin medyanı `#3D2B44`, ortalama `#48344A`, kristal parıltılar `#C8B8D8`'e kadar):**
   - **En sert siluet kaybı burada yaşanıyor:** Arka plandaki parlak lavanta-gri ayna kırıkları Shilda'nın buzlu `#E8E4EC`/`#C5BED0` saçı ve Noroi'nin `#CCB6BA` atkısıyla neredeyse aynı parlaklığa ulaşıyor. İki karakterde de derin `#15101A` dış kontur olmadığı için figürler arka plan kristallerine yapışıyor.
   - Ayna nesnesinin etrafındaki `InteractGlow` **neon macenta-pembe** parlıyor (çünkü `halo.png` zaten kırmızı `#A13C4C` iken `memory` lila-mavi `Color(0.66, 0.62, 1.0)` ile çarpılıp `BLEND_MODE_ADD` ekleniyor!).
4. **Hafıza Çekirdeği (`live_core_human_pair.png`, zemin medyanı `#3A2438`, ortalama `#4B2E41`, kızıl tutulma halkası):**
   - Tutulmanın yoğun kızıl-bordo atmosferinde Shilda'nın koyu elbisesi iyi otururken, Noroi'nin sıcak-bej çamurlu paleti yabancı ve soluk kalıyor.
   - `"Kırmızı Çiçek"` beyaz dünya etiketi Noroi'nin yüzü ile Shilda'nın saçının tam arasına saplanıyor; çiçeğin arkasında yine `halo.png` kaynaklı **neon pembe-mor halka** parlıyor; üstteki `ODA 36 · Çiçek Bahçesi` sarı-altın elmasları kızıl tutulma halkasının hemen üstünde renk uyuşmazlığı yaratıyor.

### 2.3. HUD, Dünya Etiketleri ve Kontrolcü `modulate` / VFX Sızıntıları

Kod taramasında yakalanan tüm uyumsuz renk ve modülasyon kaynakları:

- **`scenes/ui/hud.tscn:41-108` (`RoomHeader`):**
  - `LineTop` (`#C79E4C` hardal) ve `RosetteL`/`RosetteR` (`#C79E4C` hardal) ile `LineBottom` (`#AB98A9` soğuk lila) **aynı 32px başlık kutusunda iki farklı metal/renk dili** kullanıyor.
  - `RoomHeaderLabel` sahnede `#EBDCF2` tanımlı ama `hud_controller.gd:1843` runtime'da `Palette.IVORY` ile eziyor; oda değişiminde `hud_controller.gd:1890` kutunun tamamını **`Palette.GOLD * 1.75`** ile aşırı parlak sarıya patlatıyor!
- **`scripts/ui/hud_controller.gd` + `themes/torimon_ui.tres` (Sarı Altın Sızıntısı):**
  - `torimon_ui.tres:120` (`TargetChip` kenarlığı `Color(1, 0.82, 0.5, 0.78)`), `hud_controller.gd:244` (`seal_digits`), `:555` (seçili diyalog şıkkı), `:1273` (`_objective` nabız `GOLD * 1.9`), `:1326` (`_helper_label`), `:1452` (`_trial_timer`), `:1647` (`InteractChooser` seçili satır), `:1714 & 1739` (`TargetChip` yazısı + `GOLD * 1.75` çift parıltı) ve `hud_touch_button.gd:79` (dash barı) → tamamı kanonik moodboard ile **ΔE = 43.4 – 72.1** çatışan `#FFD180` sarısını kullanıyor.
- **`scripts/world/interact_glow.gd` (Çifte Kusur):**
  1. `assets/props/halo.png` dokusu beyaz/gri tonlu olmak yerine **önceden kırmızı boyalı (`#A13C4C`)**! `interact_glow.gd:11-15` bunu `COLORS` ile çarptığı için `&"normal"` (`GOLD`) → paslı turuncu, `&"memory"` (mavi-lila) → **neon macenta**, `&"cursed"` (kırmızı) → koyu boğuk kırmızıya dönüşüyor.
  2. Satır `240`: `_label` rengi `_color.lerp(Color.WHITE, 0.7)` ile neredeyse saf beyaz (`#FFF6E7` / `#EEECFF`) ve **arka plan bandı (scrim pill) yok**; karakterlerin açık gri/beyaz saçlarının üstünde doğrudan okunurluğu yok ediyor.
- **`scripts/keeper/keeper_controller.gd` (Modulate & VFX Kusurları):**
  - Satır `125` (`Color(0.15, 0.12, 0.18, 0.85)`) ve `191` (`Color(0.12, 0.1, 0.16, 0.5)`): siluet modu koyu odalarda (`#201823`) neredeyse kayboluyor; soğuk gece-moru rim yerine düz çamur gri-siyah oluyor.
  - Satır `184` ve `920` (`Color(0.45, 0.4, 0.48, 0.75)`): `keeper_withdrew` durumunda Shilda soluk/plastik gri görünüyor.
  - Satır `274` (`Bandage`): piksel-art karakterin üstüne ham vektör `Line2D` (`width=3.0`, sıcak krem `Color(0.88, 0.82, 0.78, 0.95)`) çiziliyor — stil kırılması.
  - Satır `889` (`Color(1.6, 1.2, 1.2, 1)`), `927` (`Color(1.5, 1.4, 1.6, 1)`), `1049` (`Color(1.8, 0.35, 0.4, 1)`), `1073` (`Color(1.4, 0.75, 0.8, 1)`): GL Compatibility'de `>1.0` HDR modülasyon kanalları kırpılarak neon kırmızı/pembe parlamalar üretiyor; ayrıca `_abort_combat()` satır `961` yalnız `modulate.r > 1.05 or modulate.g < 0.95` kontrolüyle sıfırlamaya çalışıyor (kırılgan).
  - Satır `1142` (`DefensiveShield`): `Color(0.7, 0.85, 1.0, 0.85)` — bilimkurgu/buz mavisi kalkan halkası (tıpkı `Palette.SHIELD_BLUE` gibi), gotik kızıl-gümüş-lila evrenine yabancı.
  - `keeper.tscn:29-30` vs `keeper_controller.gd:111`: sahnede `font_size=10` tanımlı `HintLabel`, kodda `UiTheme.HINT` (`14`) ile eziliyor ve `Palette.IVORY` sabit rengini taşıyor (Shilda'ya özgü soğuk-gül tonu veya arka plan bandı yok).
- **`scripts/player/player_controller.gd` (VFX Tonları):**
  - Satır `438`: gölge atılması afterimage `Color(0.78, 0.55, 1.0, 0.55)` fazla doygun neon elektrik moru (kanonik lila/arduvaz yerine).
  - Satır `527`: kılıç kıvılcımları `Color(1.0, 0.82, 0.78, 1.0)` şeftali-somon; soğuk çelik-fildişi + lanet kızılına çekilmeli.
  - Satır `902`: uyanış `Color(0.85, 0.78, 1.0, 0.0)` kabul edilebilir ama `Palette` sabitine bağlanmalı.

---

## 3. Birleşik Ana Renk Sistemi (Unified Master Color System)

Tüm oyun — karakter sprite'ları, portreler, diyalog baloncukları, madalyon çerçeveleri, HUD ve etkileşim VFX'leri — **tek bir gotik "Kül-Obsidyen, Taş-Lila ve Kan-Kızılı" ana paletine** kilitlenir. **Sarı-altın (`#FFD180` / `#C79E4C`) tamamen emekliye ayrılır**; sıcak vurgu gerektiğinde Noroi tasarım panosundaki kanonik **Eskitilmiş Gül-Bronz / Kalay (`#D4B4A6` / `#A8847D`)** ve **Gümüş Kalay (`#C5B9C9`)** kullanılır.

### 3.1. Paylaşımlı Temel Nötr, Kontur ve Vurgu Rampası (`palette.json` + `palette.gd`)

| Token Adı (`Palette.*`) | Hex | RGB (0–1) | Kullanım Rolü | Kutu `#1C1624` Üstü Kontrast |
|---|---|---|---|---:|
| `ABYSS_OUTLINE` *(yeni)* | `#15101A` | `(0.082, 0.063, 0.102)` | Tüm karakter & prop dış konturu, metin dış çizgisi | — |
| `VOID` *(güncel)* | `#1C1624` | `(0.110, 0.086, 0.141)` | Ana UI/modal zemin, ekran temizleme rengi | 1.00:1 |
| `DEEP_STONE` | `#2B2334` | `(0.169, 0.137, 0.204)` | İkincil panel dolgu, gölge taş, devre dışı buton | 1.24:1 |
| `STONE` | `#443950` | `(0.267, 0.224, 0.314)` | Pasif kenarlık, kaydırma çubuğu oluğu, koyu taş | 1.97:1 |
| `MIST_LILAC` *(eski `PALE_LILAC` alt tonu)* | `#8F809B` | `(0.561, 0.502, 0.608)` | İkincil alt başlık, ikincil çerçeve, sayaç | 4.86:1 |
| `PALE_LILAC` *(rafine)* | `#B4A3BC` | `(0.706, 0.639, 0.737)` | Aktif hover kenarlık, soğuk gümüş süs | 7.62:1 |
| `IVORY` *(rafine)* | `#EAE2E4` | `(0.918, 0.886, 0.894)` | Ana okunabilir gövde metni (WCAG AAA) | **14.08:1** |
| `DARK_RED` | `#4E1B28` | `(0.306, 0.106, 0.157)` | Seçili satır (`Chosen`), basılı buton dolgu | 1.38:1 |
| `CRIMSON` | `#8A2B3C` | `(0.541, 0.169, 0.235)` | Ana gotik kırmızı, lanet çubuğu, mühür | 2.43:1 |
| `CRIMSON_BRIGHT` *(yeni)* | `#D95B6E` | `(0.851, 0.357, 0.431)` | Yüksek öncelikli kırmızı vurgu, tehlike metni | **4.77:1** |
| `ROSE_BRONZE` *(yeni — `GOLD` yerine!)* | `#D4B4A6` | `(0.831, 0.706, 0.651)` | Aktif seçim metni, `TargetChip`, sayaç, başlık vurgusu | **9.14:1** |
| `ROSE_BRONZE_DIM` *(yeni — `GOLD_DIM` yerine!)* | `#9E7F78` | `(0.620, 0.498, 0.471)` | `RoomHeader` çizgi/elmas, eskitilmiş metal detay | **4.98:1** |
| `SPECTRAL_SLATE` *(yeni — `SHIELD_BLUE` yerine!)* | `#9EB0C9` | `(0.620, 0.690, 0.788)` | Noroi ruh/kalkan/anı soğuk vurgusu (sci-fi mavi yok) | **7.99:1** |
| `SOLVED_SAGE` *(rafine `SOLVED_GREEN`)* | `#8FB59B` | `(0.561, 0.710, 0.608)` | Çözülmüş bulmaca (neon yerine soluk adaçayı) | 8.21:1 |

> **Önemli:** `Palette.GOLD` ve `Palette.GOLD_DIM` doğrudan silinmek yerine eski referansların kırılmaması için ilk fazda `ROSE_BRONZE` / `ROSE_BRONZE_DIM` alias'ına yönlendirilebilir, ardından tüm çağrılar temiz token adlarına geçirilir.

### 3.2. Noroi Birleşik Sprite & Portre Paleti (Maks. 18 Kuantize Renk)

`noroi_design_board.png`'ye tam sadık; `1.153` renkli AI gürültüsü ve `#DCB4A0` sıcak-toprak teni kaldırılır. Ortak `#15101A` kontur ve serin-kül alt ton sayesinde Shilda ve odalarla tek evrende birleşir:

| Bölge | Gölge / Kontur | Orta Ton | Parlak / Vurgu | Tasarım Panosu Karşılığı |
|---|---|---|---|---|
| **Ortak Kontur** | `#15101A` *(Abyss)* | `#261E2C` *(İç çizgi)* | — | Koyu gölge (tüm odalarda net siluet) |
| **Saç (Ash White)** | `#7E727D` | `#B7ACB3` | `#DCD4D8` | Hair (`Ash White`) — Shilda'nın `#EAE6F0` buz-beyazından 1 ton daha küllü |
| **Ten (Soft Pale)** | `#9B7E84` | `#C7A9AD` | `#E0C9CC` | Skin (`Soft Pale`) — sıcak turuncu `#DCB4A0` yerine soğuk alabaster-gül |
| **Atkı / Pelerin (Weathered)** | `#685A66` | `#998891` | `#C3B4BA` | Cloak / Scarf (`Weathered Gray`) |
| **Ana Kıyafet & Bot** | `#241D2B` | `#3A3042` | `#584C61` | Primary Charcoal + Stone Gray |
| **Deri Kayış / Kemer** | `#3B262C` | `#593B42` | — | Leather (`Dark Brown` mürdüm alt tonlu) |
| **Atkı Bordo / Lanet Mührü** | `#6B2534` | `#9E3043` | `#D94A5E` *(Göz / Mühür)* | Muted Maroon + Crimson Glow (sprite'a geri kazandırılır!) |
| **Toka / Metal** | `#7A5E5B` | `#B08C85` | — | Aged Silver / Bronze |

### 3.3. Shilda Birleşik Sprite & Portre Paleti (Maks. 20 Kuantize Renk)

`keeper_sheet.png`'nin halihazırda temiz olan 27 rengini koruyup sadeleştirir; `shilda_design_board.png` ile ve Noroi'nin `#15101A` kontur ailesiyle kilitler:

| Bölge | Gölge / Kontur | Orta Ton | Parlak / Vurgu | Not |
|---|---|---|---|---|
| **Ortak Kontur** | `#15101A` *(Abyss)* | `#261A25` *(İç kıvrım)* | — | Aynalar Salonu'nda saç/elbise kopmasını engeller |
| **Saç (Moonlit Silver-Lilac)** | `#6A617A` | `#9A91AA` → `#C8C1D6` | `#EAE6F2` | Sprite'taki buzlu lavanta korunur; portrede sıcak pembe tint kaldırılır! |
| **Ten (Porcelain Rose)** | `#9E7F8E` | `#C9AAB8` | `#E3CFD8` | Noroi teniyle (`#C7A9AD`) aynı soğuk ailede ama 1 adım daha porselen |
| **Elbise (Obsidian Plum)** | `#241824` | `#382736` → `#4E394A` | `#6D5668` | Tasarım panosu Obsidian + Charcoal + Stone Gray |
| **Elbise & Zambak Bordosu** | `#541D2D` | `#7E293B` | `#BD3D54` *(Zambak / Göz)* | Kanonik Burgundy + Crimson |
| **Tül / İşleme Süsü** | `#7F6E7D` | `#B5A6B2` | `#DCD1D6` | Off-White Trim + Aged Silver nakış (sarı altın yok!) |
| **İnsan vs Bekçi Formu Kuralı** | — | — | — | **Human Form (`human_idle` & temel `portrait_shilda`):** Dikenli taç YOK, yalnızca kızıl zambak toka. **Guardian / Combat (`observe` / `portrait_shilda_guardian`):** İnce koyu-gümüş `#7A6A78` + yakut `#9E3043` dikenli hale. |

### 3.4. Diyalog Baloncukları ("Baloncuklar") ve Madalyon Çerçeve Sistemi (5 Konuşmacı Kimliği)

Her konuşmacının baloncuğu **ilk 0.2 saniyede, adı okumadan bile tanınabilir** olmalıdır — ama oyunun karanlık gotik tonunu bozan neon renkler kullanmadan:

| Konuşmacı | Kutu Dolgu (100% temiz tek ton + opsiyonel %4 köşe vinyet) | Kutu Dış Çerçeve (Ana + İç İnce Hat) | Köşe Süsü / Mücevher | Konuşmacı Adı Rengi (`dialogue_speaker`) | Gövde Metni (`dialogue_text`) | Devam İşareti (`dialogue_continue`) | Madalyon Çerçevesi (Dış / İç / Zemin) | Kontrast (Ad / Metin / Çerçeve) |
|---|---|---|---|---|---|---|---|---|
| **Noroi** *(soğuk kül-çelik + ince lanet kıvılcımı)* | `#191522` | `#75849E` / `#3B4354` | `#B8C5D9` gümüş haç + 2px `#B8384D` lanet noktası | **`#C8D4E3`** *(Ash Steel)* | `#EAE2E4` | `#9EB0C9` | Dış `#8E9EB8` / İç `#495469` / Zemin `#15121D` | **11.93:1** / **14.08:1** / **4.74:1** |
| **Shilda** *(kızıl zambak + asil bordo)* | `#20151E` | `#A45063` / `#522332` | `#D4B4A6` gül-gümüş telkâri + `#C9465C` zambak yakutu | **`#E8B4BE`** *(Rose Ivory)* | `#EAE2E4` | `#D95B6E` | Dış `#C9A4AD` / İç `#8A2B3C` / Zemin `#1A1119` | **9.86:1** / **13.89:1** / **3.29:1** |
| **`???`** *(Adsız Shilda — perdeli alacakaranlık)* | `#1A1424` | `#7A6791` / `#3D314F` | `#A593BA` soluk lila düğüm (kırmızı taş yok — kimlik gizli!) | **`#C5B2D6`** *(Veiled Lilac)* | `#E2D9E6` | `#A593BA` | Dış `#9581AD` / İç `#4D3F61` / Zemin `#14101C` | **9.16:1** / **13.02:1** / **3.57:1** |
| **`X` / `X?`** *(Kurucu — soğuk arşiv demiri)* | `#15171E` | `#626D7A` / `#333A42` | `#8F9AA6` soğuk demir köşe + 1px `#8A2B3C` mühür damlası | **`#A8B5C2`** *(Cold Iron)* | `#D8DEE3` | `#8F9AA6` | Dış `#7C8894` / İç `#3A414A` / Zemin `#111318` | **8.57:1** / **12.56:1** / **3.40:1** |
| **Anlatıcı / `""` / `Sistem` / `Kayıt`** *(portresiz)* | `#19141F` | `#6E627A` / `#362E40` | Yalın `#9A8DA6` ince taş köşe (süslü haç yok) | *(gizli)* | `#DDD2D6` *(yumuşak taş-fildişi, ortalı)* | `#9A8DA6` | *(portre yok)* | — / **12.28:1** / **3.15:1** |

**Duygu / Durum Modifikatörleri (Shader RGB çarpması OLMADAN!):**
- `noroi_sad` / fısıltı (`last_was_whisper`): Kutu çerçevesi `#75849E` → `#5E6B82` (hafif soğuk-mat), konuşmacı adı `#B0BECE`, portre doğrudan nötr `tint = Vector3.ONE` ile çizilir.
- `shilda_stern`: Köşe yakutu ve iç madalyon çizgisi `#8A2B3C` → `#C9465C` (keskin kızıl vurgu).
- `shilda_sad`: Çerçeve `#A45063` → `#875567` (soluk gül-lila), konuşmacı adı `#D8B8C2`.
- **Tek Asset / Palet Mimarisi İpucu:** `dialogue_default/memory/warning` için 3 ayrı AI-gürültülü PNG tutmak yerine, **1 adet temiz 1× piksel-art gri-tonlama (grayscale + mask) NinePatch şablonu** (veya 5 adet tertemiz ≤12 renkli elle/kodla kuantize NinePatch PNG: `dialogue_narrator.png`, `dialogue_noroi.png`, `dialogue_shilda.png`, `dialogue_unknown.png`, `dialogue_x.png`) kullanmak sıfır gürültü ve %100 keskinlik garanti eder.

### 3.5. Portre Işıklandırma, Kadraj ve Arka Plan Kuralları

Seçenek A (`64×64` piksel-art) veya Seçenek B (birleşik 2D anime) hangisi seçilirse seçilsin, **7 portrenin tamamında şu 6 kural zorunlu** olmalıdır:

1. **Tek Stüdyo Zemini:** Tüm portreler şeffaf kesim yerine **opak `#16111E` iç zemin** + üst-arkadan yumuşak `#2B2236` vinyetle bitirilir (Shilda'nın 10.900 piksellik beyaz alfa-fringe sorunu kökten yok olur!).
2. **Sıfır Yıkıcı Shader Tint:** `portrait_medallion.gd` içindeki `Vector3(0.9, 0.94, 1.05)` ve `Vector3(1.05, 0.94, 0.9)` çarpımları **tamamen kaldırılır** (`tint = Vector3.ONE`). Renk sıcaklığı portrenin kendi paletinde çözülür.
3. **Eşit Göz Hizası ve Baş Ölçeği:** Göz hattı tüm portrelerde dikey `%46–50` bandında, çene-tepe yüksekliği karenin `%62–68`'inde sabitlenir.
4. **`portrait_noroi` & `portrait_noroi_sad` Ton Eşitlemesi:** İki portre aynı ten/saç parlaklığını (`L≈65%`) korur; hüzün yalnızca kaş/göz/ağız ifadesi ve göz altındaki hafif kızıl lanet gölgesiyle verilir (gri-mavi filtre basılmaz).
5. **`portrait_unknown` Temiz Rim-Lit Siluet:** Arka plan parıltı hack'i (`4× draw_circle`) kaldırılır. Siluet içi `#241C30`, dış kenarı **1–2px temiz `#A593BA` alacakaranlık rim ışığı** (**6.40:1 kontrast!**) ile çizilir; böylece hem keskin okunur hem de gizemi korunur.
6. **`portrait_x` Yeniden Çizimi:** 3D airbrush gölge tamamen silinir; Noroi/Shilda ile birebir aynı çizim stilinde (seçilen piksel-art veya 2D çizgi), koyu `#1F222B` kapüşon, `#7C8894` soğuk-demir kenar ışığı ve göğüste tek 2×2px `#B8384D` mühür iğnesiyle yeniden üretilir.

### 3.6. HUD & Dünya Etiketleri Bütünleştirme Kuralları

- **`RoomHeader` (`hud.tscn` + `hud_controller.gd:1839-1893`):**
  - `LineTop` ve `LineBottom` **aynı renk** olur: `Color(Palette.ROSE_BRONZE_DIM, 0.78)` (`#9E7F78`) — üst sarı / alt lila ikiliği biter.
  - `RosetteL` ve `RosetteR`: `Color(Palette.CRIMSON_BRIGHT, 0.90)` (`#D95B6E`, 1px `#EAE2E4` merkez veya `ROSE_BRONZE` `#D4B4A6`).
  - Giriş parıltısı (`_on_room_header_changed`): `Palette.GOLD * 1.75` yerine `Color(1.18, 1.12, 1.15, 1.0)` (yumuşak fildişi-gül parıltı, kanal patlaması yok).
- **`TargetChip`, `InteractChooser`, Seçim Butonları, `_objective`, `_trial_timer`, `seal_digits`:**
  - Tüm `Palette.GOLD` metin/kenarlıklar **`Palette.ROSE_BRONZE` (`#D4B4A6`)** veya **`Palette.IVORY` (`#EAE2E4`)** + **`Palette.CRIMSON_BRIGHT` (`#D95B6E`)** kenarlığa taşınır.
  - `Chosen` satırı (`torimon_ui.tres:136-147`): `#4E1B28` dolgu + `#C98B96` kenarlık + `#EAE2E4` veya `#D4B4A6` yazı (**10.92:1 / 7.20:1 kontrast**; sarı-bordo çatışması biter).
- **Dünya Etkileşim Etiketleri (`interact_glow.gd` + `keeper_controller.gd`):**
  - `assets/props/halo.png` **nötr beyaz/gri-tonlu** (`#FFFFFF` + yumuşak alfa radyal halka) olarak yenilenir; böylece `COLORS` (`&"normal": #D4B4A6`, `&"memory": #9EB0C9`, `&"cursed": #D95B6E`) gerçek renginde yanar (paslı turuncu ve neon macenta biter).
  - Yüzen `InteractNameLabel` ve `keeper.tscn` `HintLabel` arkasına **koyu yarı-saydam pil/şerit** (`Color(#19141F, 0.82)` dolgu + `1px` tür renginde ince kenarlık, 4px yatay dolgu) eklenir ve karakter başının/saçının içine girmeyecek şekilde `y` ofseti yükseltilir.
- **`keeper_controller.gd` & `player_controller.gd` Modulate/VFX Temizliği:**
  - `keeper` siluet modu: `Color(0.22, 0.17, 0.28, 0.72)` (karanlık odada tamamen kaybolmaz, mor-gece silueti okunur).
  - `keeper` savaş parlamaları: `Color(1.8, 0.35, 0.4, 1)` yerine **kızıl-beyaz kontrollü shader flash** veya maksimum `Color(1.32, 0.72, 0.78, 1.0)` (telegraph) / `Color(1.22, 1.12, 1.18, 1.0)` (hit).
  - `DefensiveShield` (`keeper_controller.gd:1142`): sci-fi cyan `Color(0.7, 0.85, 1.0, 0.85)` → **`Color(Palette.PALE_LILAC, 0.85)` (`#B4A3BC`)** + iç `#D95B6E` ince halka.
  - `Bandage` (`keeper_controller.gd:274`): ham `Line2D` yerine piksel-art 1× sprite katmanı veya en azından `width = 2.0`, `Palette.IVORY.darkened(0.12)` + `1px` `#15101A` kontur.
  - Noroi gölge atılması afterimage (`player_controller.gd:438`): neon mor `Color(0.78, 0.55, 1.0, 0.55)` → `Color(Palette.SPECTRAL_SLATE, 0.50)` (`#9EB0C9`) veya `Color(Palette.PALE_LILAC, 0.48)`; kılıç kıvılcımları (`:527`): şeftali yerine `Palette.IVORY` (`#EAE2E4`) + 2. parçacıkta `Palette.CRIMSON_BRIGHT` (`#D95B6E`).

---

## 4. Önceliklendirilmiş Bulgular Tablosu (P0 / P1 / P2)

| Öncelik | ID | Konum (Dosya / Asset) | Sorun Özeti | Nicel Kanıt | Hedef Çözüm |
|---|---|---|---|---|---|
| **P0** | `CLR-01` | `assets/trr_refresh/dialogue/dialogue_{default,memory,warning}.png` + `scripts/ui/hud_controller.gd:206-237` | 3 baloncuk %96.08 birebir aynı; `Default` vs `Memory` max Δ=13 (görünmez); 2.191 AI noise rengi; `dialogue_speaker` herkes için aynı `#E1D3D1`. | `85.606/89.100 px` özdeş; `diff>15 = 0 px`; `2.191` renk | 5 konuşmacı kimliğine ayrılmış temiz kuantize (≤12 renk) diyalog çerçeveleri + konuşmacıya özel `speaker` ve `continue` renkleri. |
| **P0** | `CLR-02` | `scripts/ui/portrait_medallion.gd:5-15,54-84` | Madalyonda çatışan hardal-sarı iç halka (`GOLD_DIM` `#C79E4C`), yıkıcı shader RGB tint'leri (Noroi ceset-mor `#AA98B2`, Shilda somon `#CA9694` + pembe saç `#C198A2`) ve 4-katmanlı çözünürlük çarpışması. | Halka ΔE=**54.2**; Noroi ten **-62.6°**; Shilda saç sprite ile ΔE=**18.0** | `GOLD_DIM` kaldır; madalyon çerçevesini konuşmacı kimliğine bağla; shader RGB tint'lerini `Vector3.ONE` yap; piksel-art portre/çerçeve (Seçenek A) veya eşleşik telkâri (Seçenek B) uygula. |
| **P0** | `CLR-03` | `assets/characters/noroi_motion/**/*.png` vs `docs/specs/refs/noroi_design_board.png` | Noroi sprite'ında 1.153 gürültülü renk (%81.5 piksel başına benzersiz renk), sıcak terracotta ten (`#DCB4A0`), kayıp kızıl vurgu ve zayıf `#312735` kontur. | `1.153/1.415 px` renk; Shilda teniyle ΔE=**18.3** | Noroi sprite'ını §3.2'deki ≤18 renkli kanonik palete + `#15101A` kontura kuantize et / yeniden boya. |
| **P0** | `CLR-04` | `scripts/autoload/palette.gd:13-14`, `scenes/ui/hud.tscn:50,74,87`, `themes/torimon_ui.tres:120`, `scripts/ui/hud_controller.gd:244,555,1273,1326,1452,1647,1714,1739,1890` | Kanonik moodboard'da olmayan `%100` doygun sarı altın (`#FFD180` / `#C79E4C`) tüm HUD'a sızmış; `RoomHeader` üst çizgi sarı + alt çizgi lila çelişkisi. | Moodboard ile ΔE=**43.4–72.1**; `journal_map.gd:11` bile reddetmiş | `GOLD`/`GOLD_DIM`'i `ROSE_BRONZE` (`#D4B4A6`) & `ROSE_BRONZE_DIM` (`#9E7F78`) ile değiştir; `RoomHeader` çizgilerini eşitle; `* 1.75/1.9` aşırı parlak flash'ları yumuşat. |
| **P1** | `CLR-05` | `assets/portraits/portrait_{shilda*,unknown,x,noroi_sad}.png` | `shilda*` eski dikenli haleyi ve 10.9k piksel beyaz kesim halesini taşıyor; `unknown` 1.37:1 kontrast + 4× mor glow hack'i; `x` tamamen yabancı 3D airbrush; `noroi_sad` fazla karanlık/gri. | `unknown` kontrast **1.37:1**; `shilda` `10.579` yarı-şeffaf px | 7 portreyi tek stil + opak `#16111E` zemin + eşit baş ölçeği + Human/Guardian ayrımı + 6.40:1 rim-lit `unknown` + 2D `x` olarak yenile. |
| **P1** | `CLR-06` | `assets/props/halo.png` + `scripts/world/interact_glow.gd:11-15,240` | `halo.png` ön-boyalı kırmızı (`#A13C4C`) olduğu için `GOLD`→paslı turuncu, `memory`→neon macenta veriyor; yüzen etkileşim etiketleri saf beyaz ve zeminsiz — karakter saçlarının üstünde eriyor. | `halo.png` ort. `#A13C4C` (`H=350°`) | `halo.png`'yi beyaz/gri-tonlu yap; `InteractNameLabel` ve `HintLabel` altına `Color(#19141F, 0.82)` ince çerçeveli scrim pill ekle; dikey boşluğu artır. |
| **P1** | `CLR-07` | `assets/characters/keeper_sheet.png` (Mirrors odası) | Aynalar Salonu'nda `#C8B8D8` parlak kristallerin önünde Shilda'nın `#E8E4EC` saçı dış kontur eksikliğinden arka plana karışıyor. | Mirrors `bg_mean` `#48344A`, kristal tepe `#C8B8D8` | Shilda ve Noroi dış konturunu ortak `#15101A` (Abyss) tonuna kilitle (en az 1px kesintisiz dış hat). |
| **P2** | `CLR-08` | `scripts/keeper/keeper_controller.gd:125,184,191,274,889,927,1049,1073,1142` | Aşırı HDR kırmızı/pembe flash (`1.8, 0.35, 0.4`), sci-fi cyan `DefensiveShield`, karanlıkta kaybolan `0.12` siluet ve ham vektör `Line2D` sargı. | `r=1.8` GL Compat kırpılma; kalkan `H=210°` cyan | Kontrollü tint limitleri (`≤1.32`), `PALE_LILAC` kalkan, okunur `0.22/0.17/0.28` siluet ve piksel uyumlu sargı. |
| **P2** | `CLR-09` | `scripts/player/player_controller.gd:438,527,902` + `scripts/ui/hud_touch_button.gd:79` | Neon elektrik-mor shadow dash afterimage (`0.78, 0.55, 1.0`), şeftali kılıç kıvılcımı, sarı dash cooldown barı. | Sabit ham `Color(...)` literalleri | `Palette.SPECTRAL_SLATE`, `Palette.IVORY`/`CRIMSON_BRIGHT` ve `Palette.ROSE_BRONZE` sabitlerine bağla. |
| **P2** | `CLR-10` | `scripts/ui/dialogue_portraits.gd:25-37` + `scripts/ui/hud_controller.gd:206-215` | `_skin_for(speaker)` yalnızca `key_for(speaker)` çağırır (`sad`/`stern` bilgisini yok sayar) ve `x_unknown` için ayrı skin döndürmez. | `shilda_sad` / `shilda_stern` / `x_unknown` ayrımı eksik | `_skin_for(speaker, sad, stern)` imzasına genişletip 5 kimlik + 2 duygu alt-tonunu (medalyon + speaker + continue + çerçeve) tek sözlükten (`SPEAKER_STYLES`) sür. |

---

## 5. Dosya Bazlı Uygulama Şartnamesi (Gelecek Implementasyon İçin)

*(Bu denetim belgesi salt tasarım spesifikasyonudur; aşağıdaki değişiklikler üretim dosyalarına henüz uygulanmamıştır.)*

### 5.1. Palet & Tema Altyapısı
1. **`data/meta/palette.json`**:
   - Mevcut 7 renge ek olarak kanonik sistem token'larını (`abyss_outline: #15101A`, `void: #1C1624`, `deep_stone: #2B2334`, `stone: #443950`, `mist_lilac: #8F809B`, `pale_lilac: #B4A3BC`, `ivory: #EAE2E4`, `dark_red: #4E1B28`, `crimson: #8A2B3C`, `crimson_bright: #D95B6E`, `rose_bronze: #D4B4A6`, `rose_bronze_dim: #9E7F78`, `spectral_slate: #9EB0C9`, `solved_sage: #8FB59B`) kaydet.
2. **`scripts/autoload/palette.gd`**:
   - §3.1 sabitlerini tanımla.
   - `const GOLD := ROSE_BRONZE` ve `const GOLD_DIM := ROSE_BRONZE_DIM` olarak geçiş alias'ı ver (tüm eski referanslar anında kanonik tona oturur); `SHIELD_BLUE` → `Color(SPECTRAL_SLATE, 0.65)`, `SOLVED_GREEN` → `SOLVED_SAGE`.
   - Konuşmacı renk sözlüğü `SPEAKER_PALETTE` ekle (5 kimlik: `&"noroi"`, `&"shilda"`, `&"shilda_unknown"`, `&"x_unknown"`, `&"narrator"` → `speaker`, `text`, `border`, `inner_ring`, `outer_ring`, `continue_tint`).
3. **`themes/torimon_ui.tres`**:
   - `TargetChip` (`id="TargetChip"`, satır 120): `border_color = Color(0.831, 0.706, 0.651, 0.85)` (`ROSE_BRONZE`), `bg_color = Color(0.110, 0.086, 0.141, 0.94)`.
   - `Chosen` (`id="Chosen"`, satır 141–146): `bg_color = Color(0.306, 0.106, 0.157, 0.94)` (`DARK_RED`), `border_color = Color(0.788, 0.545, 0.588, 1.0)` (gül-kızıl kenarlık).
   - `normal` / `panel` / `SaveCard` / `TrialStrip` / `Chooser`: `VOID` `#1C1624`, `DEEP_STONE` `#2B2334`, `STONE` `#443950` değerlerine güncelle.

### 5.2. Diyalog Baloncuğu, Madalyon ve Portre Sistemi
4. **`assets/trr_refresh/dialogue/`**:
   - 2.191 renkli AI-gürültülü 3 dokuyu emekliye ayır.
   - 1× temiz piksel-art (≤12 renk, düz temiz dolgu, 2px net çift kenarlık, konuşmacıya özgü köşe mücevheri) **5 varyant** üret (`dialogue_narrator.png`, `dialogue_noroi.png`, `dialogue_shilda.png`, `dialogue_unknown.png`, `dialogue_x.png`) — veya tek gri-tonlama + 5 renk tablosu shader'ı kullan.
5. **`assets/portraits/portrait_*.png`**:
   - **Seçenek A (Önerilen):** `64×64` (veya `72×72`) temiz piksel-art portre seti (`noroi`, `noroi_sad`, `shilda`, `shilda_sad`, `shilda_stern`, `shilda_guardian` *(opsiyonel)*, `unknown`, `x`), hepsi opak `#16111E` zeminli, §3.2–3.3 paletine kilitli, `TEXTURE_FILTER_NEAREST`.
   - `scripts/ui/dialogue_portraits.gd`: Seçenek A seçilirse `generate_mipmaps()` bloğunu kaldır ve `TEXTURE_FILTER_NEAREST` kullan; `human_form` durumuna göre `shilda` (zambaklı insan formu) vs `shilda_guardian` (opsiyonel dikenli hale) anahtarını destekle.
6. **`scripts/ui/portrait_medallion.gd`**:
   - Shader'dan `tint` renk çarpımını kaldır (`tint = Vector3.ONE`), yalnızca hafif kenar derinliği (`vignette = 0.25`) bırak.
   - `_draw()`: Sabit `PALE_LILAC` + `GOLD_DIM` vektör çemberlerini kaldır; `show_key()` çağrısında `Palette.SPEAKER_PALETTE[identity]` içinden `outer_ring` ve `inner_ring` renklerini oku. Seçenek A ile uyumlu olarak **pahlı (chamfered) 2px piksel-art çerçeve** çiz (`antialiased = false`, `rect.texture_filter = TEXTURE_FILTER_NEAREST`); `shilda_unknown` için 4× lila daire hack'ini sil.
7. **`scripts/ui/hud_controller.gd`**:
   - Satır `197-237`: `_skin_for(speaker, sad, stern)` olarak güncelle; 5 kimliğin her birine ayrı kutu dokusu + `dialogue_speaker` renk override (`Palette.SPEAKER_PALETTE[id].speaker`) + `dialogue_text` renk override + `dialogue_continue.modulate` uygula.
   - Satır `244, 555, 1326, 1452, 1647, 1714`: `Palette.GOLD` → `Palette.ROSE_BRONZE` (seçili `Chosen` metninde `Palette.IVORY` veya `Palette.ROSE_BRONZE`).
   - Satır `1273, 1739, 1890`: `Palette.GOLD * 1.75 / 1.9` aşırı parlak flash'ları → `Color(1.22, 1.12, 1.15, 1.0)` (kırpılmasız gül-fildişi nabız).
8. **`scenes/ui/hud.tscn`**:
   - `RoomHeader/LineTop` (`:50`) & `LineBottom` (`:63`): ikisini de `Color(0.620, 0.498, 0.471, 0.78)` (`ROSE_BRONZE_DIM`) yap.
   - `RoomHeader/RosetteL` (`:74`) & `RosetteR` (`:87`): `Color(0.851, 0.357, 0.431, 0.92)` (`CRIMSON_BRIGHT`) veya `ROSE_BRONZE`.
   - `RoomHeaderLabel` (`:101`): ölü `#EBDCF2` yerine `Color(0.918, 0.886, 0.894, 1)` (`IVORY`).
   - `Dialogue/Continue` (`:313`): `texture_filter = 5` (sahnede mipmap/anisotropic kalmış, kodda 0'a eziliyor) → sahnede de `0` (`NEAREST`) yap.

### 5.3. Dünya Etkileşimleri, Karakter Sprite & VFX Temizliği
9. **`assets/props/halo.png` + `scripts/world/interact_glow.gd`**:
   - `halo.png` dokusunu nötr beyaz radyal parıltı (`#FFFFFF` RGB + pürüzsüz alfa) olarak yenile.
   - `COLORS`: `&"normal": Palette.ROSE_BRONZE`, `&"memory": Palette.SPECTRAL_SLATE`, `&"cursed": Palette.CRIMSON_BRIGHT`.
   - `InteractNameLabel` (`:234-250`): çıplak `Label` yerine `PanelContainer` (veya `Label` + `StyleBoxFlat` `normal` override: `bg_color = Color("#19141F", 0.84)`, `border_width = 1`, `border_color = Color(_color, 0.65)`, `content_margin = 5/2`) uygula; metin rengi `Palette.IVORY`.
10. **`scripts/keeper/keeper_controller.gd` & `scenes/keeper/keeper.tscn`**:
    - `HintLabel` altına da aynı `Color("#19141F", 0.82)` + Shilda `#A45063` 1px çerçeveli pil stilini ekle; `keeper.tscn:30` `font_size` değerini `14` ile hizala.
    - Siluet modulate (`:125, :191`): `Color(0.22, 0.17, 0.28, 0.72)`.
    - `keeper_withdrew` (`:184, :920`): `Color(0.58, 0.50, 0.62, 0.82)` (soğuk-solgun ama plastik gri değil).
    - Savaş flash'ları (`:889, :927, :1049, :1073`): maksimum `1.32` tavanlı kontrollü kızıl/gümüş tint (`Color(1.32, 0.68, 0.74, 1.0)` telegraph, `Color(1.25, 0.88, 0.92, 1.0)` charge).
    - `DefensiveShield` (`:1142`): `Color(Palette.PALE_LILAC, 0.85)`.
11. **`scripts/player/player_controller.gd` & `scripts/ui/hud_touch_button.gd`**:
    - `player_controller.gd:438`: shadow dash afterimage `Color(Palette.SPECTRAL_SLATE, 0.52)`, normal dash `Color(Palette.IVORY, 0.42)`.
    - `player_controller.gd:527`: kıvılcım `Palette.IVORY`, taş kırıntısı `Palette.STONE`.
    - `hud_touch_button.gd:79`: dash cooldown çubuğu `Palette.ROSE_BRONZE`.
12. **Sprite Palet Kilidi (`assets/characters/noroi_motion/` & `keeper_sheet.png`)**:
    - Noroi'nin tüm animasyon karelerini §3.2'deki ≤18 renkli palete (kızıl atkı/mühür vurgusu + soğuk ten `#C7A9AD` + `#15101A` dış kontur) çek.
    - Shilda'nın `keeper_sheet.png` dış kontur piksellerini `#15101A` ile sabitle (özellikle Aynalar Salonu'nda saç/kristal ayrımı için).
