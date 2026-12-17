# ENEMY, CHARACTER & VISUAL LORE ART BIBLE — THE ROOM REMEMBERS

> **Durum:** KİLİTLİ GÖRSEL & TEMATİK KANON (Sürekli Denetim Kapısı)  
> **Bağlı Ana Kanon:** `docs/specs/CANON_SPINE_2026.md`  
> **Motor & Piksel Standardı:** Godot 4.7.2 · 640×360 temel çözünürlük · `CanvasItem.TEXTURE_FILTER_NEAREST` · Sert piksel sanatı (`0` yarı saydam piksel)  
> **Otomatik Denetim:** `scripts/dev/thematic_canon_audit.gd` (`THEMATIC_CANON_AUDIT failures=0`)

Bu belge; oyundaki tüm düşmanlar, ana karakterler, yardımcı siluetler, proplar ve oda görselleri için **bağlayıcı görsel-hikâye sözleşmesidir**. Yeni veya revize edilen hiçbir varlık bu belgedeki dünya kuralı, ölçek, palet ve **YASAK / RED** sınırlarını aşamaz.

---

## 1. Temel Dünya Kuralı ve Renk Paleti

### 1.1 Donmuş Zaman & Mekân Kimliği
- **Tek Kırılma Anı:** **17 Haziran 1927, saat 03:14**. Çekirdek eşiği aştığında tesisin içi 03:14'te donmuştur (`CANON_SPINE_2026.md` K-03, K-04).
- **Mekân Estetiği:** Boşlukta asılı, 1921–1927 döneminden kalma **gotik bilinç ve ses araştırma tesisi / sanatoryum / mahzen** ("Ses Arşivi Projesi"; 1995 dış paravanı: "Ses ve Hafıza Kliniği").
- **Görsel Dil:** Ağır taş, paslı demir/pirinç, ıslak mahzen buğusu, 1920'ler araştırma paltoları, mürekkep/kayıt şeritleri, yıpranmış keten ve soğuk ayna yansımaları.

### 1.2 Resmi Palet (`scripts/autoload/palette.gd`)
Tüm varlıklar aşağıdaki kısıtlı gotik palete ve onun tonlamalarına bağlı kalır:

| Rol | Sabit | Hex / RGBA | Kullanım |
|---|---|---|---|
| Boşluk / En koyu kontur | `Palette.VOID` | `#221B27` | Dış kontur, derin gölge, boşluk |
| Derin taş | `Palette.DEEP_STONE` | `#322A39` | Paltolar, taş arka plan, koyu kumaş |
| Taş / Arduvaz | `Palette.STONE` | `#493F51` | Üniforma orta tonları, demir gövde |
| Soluk lila | `Palette.PALE_LILAC` | `#AB98A9` | Soğuk kenar ışığı, yankı izi |
| Fildişi | `Palette.IVORY` | `#E1D3D1` | Yaka, yüz/kemik vurgusu, kağıt |
| Kızıl | `Palette.CRIMSON` / `DARK_RED` | `#7E2D3A` / `#521D29` | Çekirdek/mühür uyarısı, fener koru |
| Mühür buz mavisi | `Palette.SHIELD_BLUE` | `rgba(0.75, 0.85, 1.0, 0.65)` | Bekçi vizör yarığı ve ön mühür kalkanı |
| Kısıtlı göz/rün vurguları | Tür aksanları | `#6EC6DF` (Sürünen), `#A882DD` (Fısıltı) | Yalnız çok küçük göz veya ince rün noktaları |

**Evrensel Görsel YASAK / RED:**
- Aşırı doygun neon/cyberpunk renkler (`HSV s > 0.72 && v > 0.72` toplam opak pikselin `%1.5`'ini aşamaz).
- Yarı saydam kenar, yumuşak fırça glow'u veya anti-aliasing (`0 < alpha < 255` piksel sayısı **kesinlikle `0`** olmalıdır).
- Yüksek fantezi (ortaçağ şövalyesi, elf/ork/iblis, büyücü asası, devasa ışık haleleri) veya bilimkurgu (lazer, mekanik eksoskeleton) öğeleri.

---

## 2. Parçalanmış Ruhlar (Paket B+: 7 isteğe bağlı ruh) — Kanonik Oda Dağılımı (`SoulManager.SOULS`)

Kırılma gecesi (17 Haziran 1927, 03:14) tesis içinde yakalanan **9 kayıtlı deneğin** kırık ruh kalıntılarıdır (`CANON_SPINE_2026.md` K-11). ODA 10'da (`library_hall`) Arşivci tarafından tanıtılır. Oyunda **yalnız 3 tür** (`crawler`, `whisper`, `warden`) ve Paket B+ sonrası **yalnız 3 kanonik oda** vardır (toplam **7 isteğe bağlı ruh**; emekli Üst Raflar'ın 2 ruhu kanondan çıktı, 9 denekten 2'si hikâyede kayıp kalır):

| ODA | `room_id` | Başlık | Ruhlar (`id` · `kind` · `x`) | Adet |
|---|---|---|---|---|
| 10 | `library_hall` | Hafıza Kütüphanesi | `library_hall/crawler` (330), `library_hall/whisper` (800) | 2 |
| 18 | `experiment_authority` | Yetki Odası (emekli Gözlem Camı'nın ruhları; id'ler korunur) | `experiment_observation/crawler` (200), `experiment_observation/whisper` (830) | 2 |
| 19 | `experiment_quarantine` | Karantina Mahzeni | `experiment_quarantine/crawler` (430), `experiment_quarantine/warden` (780), `experiment_quarantine/whisper` (900) | 3 |

> Dağılım kilidi (Paket B+): **3 × Sürünen (`crawler`)**, **3 × Fısıltı (`whisper`)**, **1 × Kopuk Bekçi (`warden`)** = **7 Parçalanmış Ruh**. Toplamak isteğe bağlıdır; HUD sayacı yoktur, finalde nötr yorum.

---

## 3. Düşman Varlıkları — Hikâye, Siluet ve Kilit Kuralları

Referans ölçek: **Noroi (`noroi_motion/idle/00.png`)** 96×96 kare içinde ~**74 px** gövde yüksekliğindedir (`y = 18..91`, ayaklar satır **91**, `offset = Vector2(0, -44)`).

### 3.1 Sürünen (`crawler`)
- **Kanonik Köken:** Karantina hücreleri ve nemli mahzenlerde kırılmaya yakalanmış, karanlık ve rutubet altında bedeni bükülmüş eski deneklerin lanetli kalıntısı.
- **Oda Bölgeleri:** `library_hall`, `library_upper_stacks`, `experiment_quarantine`, `experiment_observation`.
- **Siluet & Duruş:** Alçak, çömelik **dört ayaklı atılma (quadruped lunge)** duruşu; taban yönü **SAĞA** bakar. Ayaklar ve ön pençe teması sabit **91. satırdadır** (`y = 91`).
- **Kostüm & Detay:** Yırtık erik-obsidyen paçavralar (eski denek giysisinin çürümüş artıkları), uzamış titreyen pençeler, gölgeli baş içinde kısık soğuk camgöbeği göz parıltısı (`#6EC6DF`).
- **Noroi'ye Göre Ölçek:** ~**44–47 px** yükseklik (**~0.60× Noroi**); yere yakın, ani sıçrayan tehdit silueti.
- **YASAK / RED:**
  - Böcek, örümcek, kırkayak veya uzaylı anatomisi (ekstra bacak/anten/kabuk).
  - Dik iki ayaklı insan yürüyüşü veya standart zombi pozu.
  - Abartılı kan/gore gölleri, neon yeşil/camgöbeği aura, yarı saydam duman pikselleri.

### 3.2 Fısıltı (`whisper`)
- **Kanonik Köken:** Karanlık okuma rafları, karantina ve gözlem koridorlarında hapsolmuş ölü deneklerin **akustik ve hafıza yankı kalıntısı**.
- **Oda Bölgeleri:** `library_hall`, `experiment_quarantine`, `experiment_observation`.
- **Siluet & Duruş:** Zeminden yumuşakça süzülen (ayak satırı 91'in **7–12 px üstünde**, alt kenar `y = 79..84`), pürüzlü etekli kefen/kapüşon silueti; taban yönü **SAĞA** bakar.
- **Kostüm & Detay:** Yırtık obsidyen-mor kefen ve başlık; boş/oyuk yüz boşluğu içinde kısıtlı lavanta gözler ve ince, küçük rün kıvılcımları (`#A882DD`).
- **Noroi'ye Göre Ölçek:** ~**54–58 px** kefen gövdesi (**~0.76× Noroi**), yerden yüksekte süzüldüğü için göğüs-baş hizasında okunur.
- **YASAK / RED:**
  - **Bloklu veya büyük dairesel ışık haleleri** (çember/ring halo kesinlikle yasak).
  - Çizgi film hayalet çarşafı, komik kafatası veya yere basan bacak/çizme.
  - Aşırı parlak neon mor/pembe patlamalar veya yarı saydam alfa kenarları.

### 3.3 Kopuk Bekçi (`warden`)
- **Kanonik Köken:** 17 Haziran 1927 kırılmasında tesisin demir kilit-mühür ritüeline kaynamış, emir döngüsünde sıkışmış **lanetli 1927 mühür bekçileri / tesis gözcüleri**.
- **Oda Bölgeleri:** `library_upper_stacks`, `experiment_quarantine`.
- **Siluet & Duruş:** Ağır, dik, heybetli gözcü duruşu; taban yönü **SAĞA** bakar; ağır çizmeler sabit **91. satırdadır** (`y = 91`). Ön tarafında soğuk mühür kalkanı (`assets/props/warden_shield.png`, `Palette.SHIELD_BLUE`) taşır.
- **Kostüm & Silah:**
  - Yırtık **1920'ler koyu obsidyen-arduvaz üniforma uzun paltosu** ve yıpranmış yüksek yaka.
  - Çatlak, oksitlenmiş demir/pirinç **ritüel mühür maskesi** ve soğuk buz mavisi vizör yarığı (`Palette.SHIELD_BLUE`).
  - Ağır **demir nöbetçi asası (ward-stave)** ve ucunda soluk kızıl (`#7E2D3A`) ışık veren çatlak pirinç mühür feneri.
- **Noroi'ye Göre Ölçek:** ~**81–86 px** yükseklik (**~1.12× Noroi**); Noroi'den belirgin biçimde uzun ve ağır, ama Shilda'nın Bekçi formunu gölgede bırakmaz.
- **YASAK / RED (KRİTİK):**
  - **Ortaçağ plaka şövalye zırhı (medieval plate knight) KESİNLİKLE RED!**
  - **Dikenli omuzluk (spiked pauldrons) KESİNLİKLE RED!**
  - **Fantastik teber / halberd veya fantastik geniş kılıç (fantasy broadsword) KESİNLİKLE RED!**
  - Haçlı miğferi, katedral şövalye pelerini, altın krallık arması veya bilimkurgu enerji kılıcı.

---

## 4. Ana Karakterler ve Yardımcı Varlıklar (Görsel Kilit Özeti)

Ayrıntılı hikâye ve diyalog kapıları için tek kaynak `docs/specs/CANON_SPINE_2026.md` belgesidir.

| Varlık | Kaynak Varlık | Zorunlu Animasyonlar | Görsel & Hikâye Kilidi | YASAK / RED |
|---|---|---|---|---|
| **Noroi (Denek 14, 1995)** | `assets/characters/noroi.tres` (`noroi_motion/*`) | **14:** `idle`, `run`, `jump`, `fall`, `land`, `attack`, `dash`, `hurt`, `death`, `soul_cast`, `interact`, `push`, `carry_idle`, `carry_run` | 96×96 kare, ~74 px gövde, ayak satırı 91. Sade koyu 1995 paltosu; göğüs solundaki Çekirdek kıymığı gizlidir. | Zırh, fantezi kılıç, parlayan göğüs reaktörü, süper kahraman pelerini. |
| **Shilda (Araştırma Yardımcısı S. / Bekçi)** | `assets/characters/keeper.tres` (`keeper_sheet.png`, 104×128) | **10:** `observe`, `walk`, `attack`, `grieve`, `talk`, `warn`, `dash`, `flower`, `disappear`, `human_idle` | Beyaz/gümüş saçlı, **fiziksel**, mühre bağlı Bekçi (hayalet/lanetli değil — K-01). Finalde insan formunda 1927 araştırma tuniği + fildişi yaka (`shilda_human_asset_spec.md`). | Hayalet saydamlığı, şeytani boynuz/kanat, modern 1990'lar/2000'ler kıyafeti. |
| **Kurucu X** | `scripts/story/final_x_actor.gd` + `assets/characters/x_sheet.png` (104×128) | **4:** `idle`, `walk`, `reach`, `vanish` | Uzun koyu 1920'ler paltosu, yüzsüz kapüşonlu siluet (`HEIGHT=86`, opak taban satır 122), yalnız soğuk arka kenar ışığı. | Yüz detayı, altın/kızıl hale, fantezi büyücü asası, final öncesi canlı sahne varlığı. |
| **Yankı, Anı Gölgeleri & Ruh Propları** | `assets/props/soul_telegraph_rune.png`, `assets/props/warden_shield.png`, `echo*`, `soul_spark.gd` | Prop / parçacık | Soluk lila (`#AB98A9`), fildişi (`#E1D3D1`), kızıl uyarı (`#7E2D3A`) veya buz mavisi (`SHIELD_BLUE`); sert piksel sanatı. | Yumuşak vektör/blur halkaları, neon gökkuşağı parçacıkları, yarı saydam kenarlar. |

---

## 5. Zorunlu 6 Animasyon ve Teknik Sprite Sözleşmesi (`SoulEnemy`)

Her `SoulEnemy` türü (`crawler`, `whisper`, `warden`) aşağıdaki teknik sözleşmeye birebir uymak zorundadır:

1. **6 Zorunlu Animasyon (`.tres`):**
   - `idle` — döngü (`loop = true`), 4 kare (satır 0)
   - `run` — döngü (`loop = true`), 6 kare (satır 1)
   - `telegraph` — tek sefer (`loop = false`), 3 kare (satır 2; saldırı öncesi adil okunabilir hazırlık)
   - `attack` — tek sefer (`loop = false`), 4 kare (satır 3)
   - `hurt` — tek sefer (`loop = false`), 2 kare (satır 4)
   - `death` — tek sefer (`loop = false`), 4 kare (satır 5; ruh çözülüşü)
2. **Kare ve Sheet Geometrisi:**
   - Her kare **96×96 px**, `AtlasTexture` `filter_clip = true`, `AnimatedSprite2D.texture_filter = TEXTURE_FILTER_NEAREST`.
   - Sheet boyutu en az **576×576 px** (6 sütun × 6 satır, 96'nın tam katı).
   - Her animasyon karesi boş olamaz (opak piksel sayısı ≥ `50`).
3. **Sıfır Yarı Saydam Piksel:**
   - Tüm düşman sheet'leri, düşman propları (`soul_telegraph_rune.png`, `warden_shield.png`) ve karakter sheet'lerinde `0 < alpha < 255` olan piksel sayısı **`0`** olmalıdır.
4. **Taban Yönü ve Zemin Hizalaması:**
   - Tüm baz sprite kareleri **SAĞA (`_facing = +1.0`)** bakar; sola dönüş çalışma anında `sprite.flip_h = _facing < 0.0` ile yapılır.
   - Yere basan türler (`crawler`, `warden`): `idle`, `run`, `telegraph`, `attack`, `hurt` karelerinde en alt opak satır **91** (`[89..93]` tolerans bandı, hedef `91`).
   - Süzülen tür (`whisper`): ölüm dışı karelerde en alt opak satır **72..87** aralığında havada kalır.

---

## 6. Sürekli Tema & Hikâye Denetim Kapısı

Her yeni ya da değiştirilen düşman, karakter, prop veya oda görseli için yayın öncesi zorunlu üçlü kapı:
1. **Kanon Eşleştirme:** `docs/specs/CANON_SPINE_2026.md` + `docs/specs/ENEMY_LORE_ART_BIBLE.md` kurallarına tam uyum.
2. **Eleştirel Görsel İnceleme (`canon-art-critic`):** Siluet, dönem tutarlılığı (1927), palet disiplini ve **YASAK / RED** taraması.
3. **Otomatik Headless Denetim:** `TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/thematic_canon_audit.gd` → **`THEMATIC_CANON_AUDIT failures=0`** (exit `0`).
