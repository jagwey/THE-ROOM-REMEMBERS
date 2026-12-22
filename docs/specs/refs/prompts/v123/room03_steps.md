# v1.23 Oda & Prop Briefi — ODA 03: Kırık Geçit Basamak ve Halka Görselleri (`awakening_passage`) (R2)

- **Sahip:** v5 (Sanat Yönetmeni) → **Üretici:** Astra (`gpt-6.3-astra`)
- **Referans Görüntü (Mevcut):** `~/.cache/trr_qa/base/03_awakening_passage.png`
- **Ölçü Alınacak Arka Plan:** Aynı odanın `assets/backgrounds/decay/far.png` duvarı (zaten oyunun en güçlü gotik piksel arka planlarından biri — ön plan propları bu kaliteye çıkacak).
- **İlgili Sahne / Betikler:** `scenes/rooms/awakening_passage.tscn` (`Ring4/1/3`, `RiftEchoStone`, `MemoryStrip`, `LessonFill`, `LessonFillSteps`, `LessonLip`, `LessonLipSteps`), `scripts/world/sequence_step.gd`, `scripts/world/memory_hazard.gd`, `scripts/world/echo_interactable.gd`.

---

## 1. Ne Var / Neden Kötü?

`03_awakening_passage.png` ve sahne incelemesinde arka plan (`decay/far.png`) çok kaliteli olmasına karşın **4 ön plan öğesi** oyunun karanlık gotik ruhuna tamamen aykırı duruyor:

1. **Halka Sunağı (`Ring4`, `Ring1`, `Ring3` — `sequence_step.gd`):**
   - `assets/props/memory_echo.png` (`64×64`, **514 yarı saydam piksel!**) yükleniyor: mor-beyaz parlayan bir **bilimkurgu enerji kapsülü/pil** gibi görünüyor!
   - Üstüne `Palette.SEQUENCE_TINTS` ile sarı/mavi/yeşil boyanıyor ve başının üstüne Godot vektör `draw_circle(..., 2.4)` ile **pembe yüzen noktalar (4, 1, 3 adet)** çiziliyor. Gotik taş koridorda ucuz mobil UI gibi sırıtıyor.
2. **Ses İzi (`RiftEchoStone` — `x=220, y=272`):**
   - `assets/props/halo.png` (`64×64`, **2892 yarı saydam piksel!**) aşırı parlak beyaz blur halka olarak (`Color(1.55, 1.2, 1.7)`) parlıyor; `03_awakening_passage.png` solunda büyük bulanık beyaz bir nişangâh gibi duvarı yakıyor.
3. **Dönen Diken Halkası (`MemoryStrip` — `x=760, y=270`, `memory_hazard.gd`):**
   - Tamamen Godot prosedürel vektör `draw_arc` + 8 adet düz kırmızı `draw_line` çubuk. Piksel sanatı dünyasında neon-kırmızı vektör "testere/pacman" gibi duruyor.
4. **Basamak Bloğu & Merdiven (`LessonMass` `x=910..1090, y=248..288` ve `LessonStepHigh/Mid/Low` `x=1220..1380, y=224..288`):**
   - `awakening_passage.tscn:594-609` içinde dümdüz, dokusuz iki adet `Polygon2D` (`Color(0.2, 0.16, 0.24)` gövde + `Color(0.4, 0.34, 0.46)` düz üst şerit). Altındaki detaylı `tile_00.png` taş zeminin üstünde gri-mor "graybox placeholder kutusu" gibi kalıyor.

---

## 2. Hedef Görüntü (1927 Gotik Tesis & Akustik Mührü Dili)

Dört öğenin tamamı **1927 Ses Arşivi Projesi'nin oyma taş + oksitli demir/pirinç** diline çevrilir:

### 2.1 Halka Sunağı (`ring_pedestal_1.png`, `ring_pedestal_3.png`, `ring_pedestal_4.png` + `*_lit.png`, `40×56 px`)
- **Form:** `28 px` genişliğinde yontulmuş koyu taş kaide (`#322A39` / `#493F51`) üstünde oturan **1927 demir-pirinç rezonans halkası** (`18×18 px` açık çember; içinden arka plan görünür, içi dolu pil DEĞİL!).
- **Çentikler (Yüzen Pembe Nokta YOK!):** Kaide taşının ön yüzünde **derin oyulmuş 1, 3 veya 4 dikey çentik oluğu** (ve halka çerçevesinde aynı sayıda küçük çıkıntı/çentik).
  - **Sönük durum (`unlit`):** Çentikler koyu bronz-pas (`#9E7F78`) ve taş gölgesi (`#221B27`) ile sade ama uzaktan okunur; 3 sunak arasında neon renk boyaması değil, yalnız **çentik sayısı (1 / 3 / 4) ve hafif halka oyma farkı** ayrım sağlar.
  - **Etkin durum (`lit`, doğru sıraya basılınca):** Çentikler ve halkanın iç kenarı keskin **fildişi-lila** (`#E1D3D1` / `#AB98A9`, 1 px sert piksel) ile aydınlanır.
- **Konum / Ölçek:** `40×56 px`, alt kenar `y = 55` zemine (`y = 288`) tam oturur; `scale = Vector2(1, 1)` (0.5 küçültme yok — 1:1 piksel yoğunluğu!).

### 2.2 Ses İzi Dikilitaşı (`rift_echo_stele.png`, 4 kare × `48×56 px` = `192×56`, `6 fps`)
- **Form:** Devrilmiş taş kemer parçasına yaslı, ortasında ince dikey bir **akustik yarık** bulunan oyma taş kayıt steli (`#322A39` / `#493F51`).
- **Efekt:** Bulanık `halo.png` tamamen kaldırılır. Yarığın içinden 4 kare boyunca yukarı tırmanan **3–4 adet 1×2 px sert piksel soluk-lila ses kıymığı** (`#AB98A9` / `#E1D3D1`, 0 yarı saydam piksel!).

### 2.3 Dönen Lanet Halkası (`memory_rift_ring.png`, `116×116 px`, 0 yarı saydam piksel)
- **Geometri Kilidi (`memory_hazard.gd` hitbox'ı ile birebir):** Dış yarıçap **`52 px`**, iç delik yarıçapı **`26 px`**, açık geçiş sektörü **`230°`** (dolayısıyla çizili tehlike yayı tam **`130°`**, merkez `(58, 58)`).
- **Görsel Dil:** Vektör yay yerine **dikenli kırık demir çember + kurumuş kan kristali kabuğu** (`blood_thorn.png` ile aynı piksel dili!): dış kontur `#221B27`, gövde `#521D29`, jagged taş-diken dişleri `#7E2D3A` (dışa `4–6 px` uzanan düzensiz gotik dikenler, eşit aralıklı vektör çubuk DEĞİL), iç tehlike sınırı `1 px` keskin `#D95B6E` ve açık geçiş ağzının iki ucunda küçük çatlak uçlar. Kod tarafında bu PNG `_spin` açısıyla döndürülür (veya 8 açılı ön-çizim kullanılır).

### 2.4 Basamak Bloğu & Merdiven (`passage_mass.png` & `passage_steps.png`)
Mevcut `CollisionShape2D` ölçüleriyle **piksel piksel örtüşen** el çizimi taş duvar örgüsü:
- **`passage_mass.png` (`180×42 px`, yerleşim `x=910, y=246` — çarpışma üstü `y=248`):**
  - 3 sıra yontma gotik kesme taş blokları (kademeli derz, kırık köşeler), üstte `4 px` çıkıntılı aşınmış kapak taşı (`#81677B` / `#5A3E5A` üst-sol ışık, `#221B27` alt çıkıntı gölgesi), sol/sağ tabanda 2–3 kırık çakıl ve koyu kırmızı sarmaşık filizi (`#521D29` / `#7E2D3A`).
- **`passage_steps.png` (`160×66 px`, yerleşim `x=1220, y=222` — 3 basamak üstü `y=224 [60 px]`, `y=248 [50 px]`, `y=266 [50 px]`):**
  - Yüksek basamak (`64 px`), orta basamak (`40 px`), alçak basamak (`22 px`) tek parça **yıkık taş sunak merdiveni** olarak çizilir: her basamağın üstünde aşınmış taş dudağı (`#81677B` → `#493F51`), yan yüzlerde kesme taş sıraları (`#322A39`, `#241B2B` harç), yüksek basamağın sol yüzünde (Noroi'nin bedenini basamak yapacağı `StepThorn` tarafı) hafif yosunlu çatlak ve tırmanma izi.

---

## 3. Kesin Palet (Hex) — `decay/far.png` & `tile_00.png` Uyumu

| Rol | Hex | Kullanım |
|---|---|---|
| Harç / Dış Kontur / Oyuk | `#18121D` / `#221B27` | 1 px kontur, derin taş derzleri, çentik oyuk içi |
| Koyu Taş Gövde | `#2B1E32` / `#322A39` | Basamak ve kaide ana gölgesi |
| Orta Taş / Arduvaz | `#493F51` / `#5A3E5A` | Kesme taş yüzeyi, demir halka gövdesi |
| Üst Kenar Işığı | `#81677B` / `#A17F98` | Yürünebilir basamak dudakları (oyuncu okunurluğu!) |
| Oksitli Bronz (Sönük Çentik) | `#9E7F78` | Basılmamış halka çentikleri |
| Etkin Mühür / Ses Kıymığı | `#AB98A9` / `#E1D3D1` | Basılmış halka vurgusu, Ses İzi kıymıkları |
| Tehlike / Diken Çekirdeği | `#521D29` / `#7E2D3A` | Dönen halka gövdesi, sarmaşık detayları |
| Tehlike Keskin Kenar | `#D95B6E` | Yalnız 1 px dönen halka tehlike sınırı (`≤ %1.5` neon) |

---

## 4. Dosya Adları ve Boyut Özeti

| Dosya | Boyut (px) | `z_index` | Değiştireceği Mevcut Öğe |
|---|---:|---:|---|
| `assets/props/ring_pedestal_1.png`, `_3.png`, `_4.png` | `40×56` | `1` | `sequence_step.gd` içindeki `memory_echo.png` + `draw_circle` pips |
| `assets/props/ring_pedestal_1_lit.png`, `_3_lit.png`, `_4_lit.png` | `40×56` | `1` | Etkin (basılı) durum dokuları |
| `assets/props/rift_echo_stele.png` | `192×56` (4×`48×56`) | `1` | `RiftEchoStone` üstündeki bulanık `halo.png` |
| `assets/props/memory_rift_ring.png` | `116×116` | `6` | `memory_hazard.gd` prosedürel `_draw()` yay ve çubukları |
| `assets/props/passage_mass.png` | `180×42` | `2` | `LessonFill` + `LessonLip` `Polygon2D` |
| `assets/props/passage_steps.png` | `160×66` | `2` | `LessonFillSteps` + `LessonLipSteps` `Polygon2D` |

---

## 5. YASAK Listesi

- Bilimkurgu silindir/pil (`memory_echo.png`), neon yeşil/mavi/sarı `SEQUENCE_TINTS` boyaması **YASAK**.
- Kaide üstünde havada yüzen pembe/beyaz `draw_circle` noktaları **YASAK** (çentikler taşın içine oyulur).
- Yumuşak blur/glow `halo.png` veya yarı saydam kenar (`0 < alpha < 255`) **YASAK**.
- Düz tek renkli `Polygon2D` basamak kutuları **YASAK**.
- Vektör `draw_arc` + düz çubuk dikenli kırmızı halka **YASAK**.
- Mevcut çarpışma kutularını (`LessonMass`, `LessonStepHigh/Mid/Low`, `ring_radius=52`, `ring_hole=26`, `ring_gap_deg=230`) görsel olarak yanıltan taşma (`> 2 px`) **YASAK**.

---

## 6. Kabul Ölçütü

1. `03_awakening_passage.png` yakalandığında `Ring4/1/3`, `RiftEchoStone`, `MemoryStrip` ve `LessonMass/Steps` öğelerinin tamamı `decay/far.png` ve `tile_00.png` taş işçiliğiyle tek bir elden çıkmış gibi bütünleşir.
2. Oyuncu telefon ekranında (`640×360`) 1, 3 ve 4 çentikli kaideleri birbirinden ilk bakışta (renk körlüğünde bile!) ayırabilir; basıldığında fildişi ışık değişimi net okunur.
3. Dönen lanet halkasında açık geçiş penceresi (`230°`) ve tehlike bandı (`r=26..52`) piksel-keskin sınırla okunur; görsel sınır çarpışma fonksiyonu `blocks_point()` ile `±2 px` içinde örtüşür.
4. Tüm yeni PNG'lerde `semi_alpha = 0`, neon oranı `≤ %1.5`.


---

## ANA THREAD DÜZELTMESİ (2026-12-22, yukarıdakiyle çelişirse bu geçerli)

- Halkaların renk ayrımı kalkıyor. Koddaki ve diyaloglardaki renk ipuçları aranacak; renge dayanan ipucu varsa çentik sayısı onu tam karşılamalı. Çentikler 1280×720 telefonda tek bakışta sayılabilmeli (çentik en az 2 px geniş, aralık en az 2 px).
