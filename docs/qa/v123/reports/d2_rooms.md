# v1.23 Oda Görselleri Tasarım & QA Raporu — D2 (`room27`, `room02`, `room03`)

- **Rol:** Çizim Lideri (D2)
- **Kapsam:** ODA 27 (`core_seal_chamber` + ortak arka planı kullanan ODA 28 `core_memory_vault`), ODA 02 (`awakening_balcony`), ODA 03 (`awakening_passage`)
- **Teslim Klasörleri:**
  - `docs/specs/refs/staging/v123/room27/` (`1` görsel + `compare.png`)
  - `docs/specs/refs/staging/v123/room02/` (`3` görsel + `compare.png`)
  - `docs/specs/refs/staging/v123/room03/` (`10` görsel + `compare.png`)
- **Ana Repo Koruması:** Ana çalışma dizinindeki `assets/`, `scripts/`, `scenes/` ve `PROGRESS.md` dosyalarına **dokunulmadı**. Tüm oyun içi denemeler ve ekran görüntüleri yalnız izole `~/.cache/trr_qa/copy/rooms/` kopyasında `trr rooms` ile alındı.
- **Sağlayıcı / Kota Devri Kaydı:**
  1. ODA 27 1. tur: `codex / gpt-6.3-astra` (`reasoningEffort=high`) → başarılı; 2. tur çağrısında kullanım limitine takıldı.
  2. ODA 27 2. tur ve ODA 02 1. tur: kayıpsız devirle `claudeAgent / claude-opus-5-6` (`effort=high`) → başarılı; ODA 02 2. turda 5 saatlik limite takıldı.
  3. ODA 02 2. tur ve ODA 03 1.–2. turlar: kayıpsız devirle `antigravity_2 / gemini-4-neon` (`thought_level=high`) → başarılı.

---

## 1. Toplu Piksel & Teknik Denetim Özeti

Tüm `14` üretim PNG'si gerçek 1:1 piksel ızgarasında üretildi; hiçbirinde büyük görsel küçültme, yumuşak blur/airbrush, yarı saydam piksel veya neon taşması yok.

| Oda | Staging Dosyası | Boyut (px) | Mod | `semi_alpha` | Renk | `neon%` | Hedef Yol (`assets/`) |
|---|---|---:|---|---:|---:|---:|---|
| 27/28 | `room27/core_far_alt.png` | `640×360` | RGB | `0` | `32` | `0.00%` | `assets/backgrounds/core/far_alt.png` |
| 02 | `room02/balcony_arch.png` | `960×360` | RGB | `0` | `26` | `0.00%` | `assets/backgrounds/awakening/balcony_arch.png` |
| 02 | `room02/balcony_gap_ruin.png` | `240×72` | RGBA | `0` | `16` | `0.00%` | `assets/props/balcony_gap_ruin.png` |
| 02 | `room02/corpse_bridge.png` | `96×44` | RGBA | `0` | `19` | `0.00%` | `assets/props/corpse_bridge.png` |
| 03 | `room03/ring_pedestal_1.png` | `40×56` | RGBA | `0` | `12` | `0.00%` | `assets/props/ring_pedestal_1.png` |
| 03 | `room03/ring_pedestal_3.png` | `40×56` | RGBA | `0` | `12` | `0.00%` | `assets/props/ring_pedestal_3.png` |
| 03 | `room03/ring_pedestal_4.png` | `40×56` | RGBA | `0` | `12` | `0.00%` | `assets/props/ring_pedestal_4.png` |
| 03 | `room03/ring_pedestal_1_lit.png` | `40×56` | RGBA | `0` | `14` | `0.00%` | `assets/props/ring_pedestal_1_lit.png` |
| 03 | `room03/ring_pedestal_3_lit.png` | `40×56` | RGBA | `0` | `14` | `0.00%` | `assets/props/ring_pedestal_3_lit.png` |
| 03 | `room03/ring_pedestal_4_lit.png` | `40×56` | RGBA | `0` | `14` | `0.00%` | `assets/props/ring_pedestal_4_lit.png` |
| 03 | `room03/rift_echo_stele.png` | `192×56` (4×`48×56`) | RGBA | `0` | `15` | `0.00%` | `assets/props/rift_echo_stele.png` |
| 03 | `room03/memory_rift_ring.png` | `116×116` | RGBA | `0` | `9` | `0.00%` | `assets/props/memory_rift_ring.png` |
| 03 | `room03/passage_mass.png` | `180×42` | RGBA | `0` | `15` | `0.00%` | `assets/props/passage_mass.png` |
| 03 | `room03/passage_steps.png` | `160×66` | RGBA | `0` | `17` | `0.00%` | `assets/props/passage_steps.png` |

---

## 2. ODA 27 — Mühür Odası (`core_seal_chamber`) ve ODA 28 (`core_memory_vault`)

- **Staging:** `docs/specs/refs/staging/v123/room27/core_far_alt.png` (`640×360`, yatay dikişsiz `seam_diff = 0`, `y=250..359` düz `#17111B` okunurluk tabanı)
- **Karşılaştırma:** `docs/specs/refs/staging/v123/room27/compare.png` (üstte ODA 27 eski/yeni, altta ODA 28 eski/yeni)
- **Bağlanacağı Kod Satırı:**
  - `scripts/world/room_atmosphere.gd:67-69`: `&"core_seal_chamber"`, `&"core_memory_vault"` ve `&"core_last_record"` doğrudan `"res://assets/backgrounds/core/far_alt.png"` dosyasını yükler. Ek kod değişikliği gerekmez; yalnızca `assets/backgrounds/core/far_alt.png` dosyasının yerine konması yeterlidir.
- **1. Tur → 2. Tur Slop & Kanon Düzeltmeleri:**
  1. Kilit taşında (`x=310..332, y=14..36`) `"14"`/`"|K"` benzeri sahte/anakronik yazı izi kaldırılıp yontma taş pah ve kılcal çatlağa çevrildi.
  2. İki yan sivri pencerede (`x=95..160` ve `x=485..545`) aynalanmış şehir/kule siluetleri kaldırıldı; sol pencerede yarı yıkık tesis kemeri ve kırık sütun, sağ pencerede kırık tonoz kaburgası ve kopuk zincir silueti ile asimetrik boşluk sisi işlendi; üst okülüs dairelerinin parlak beyaz tonu yumuşatıldı.
  3. Merkez kilit çarkının üstündeki kırmızı dikey yarık (`x=319..321, y=88..112` ve `y=201..221`) boruların üstüne yapışmış tüylü çizgiden gerçek gömme demir kapı derzine alındı; keskin piksel adımlı koyu kızıl ışık yalnız derz içinde kaldı.
  4. Sol niş çıkıntısındaki (`x=122..144, y=190..212`) anlamsız beyaz şemsiye/mantar lekesi kaldırılıp koyu moloz ve sarmaşık kümesiyle değiştirildi.
- **Kalan Kusurlar / Notlar:**
  - `core_last_record` Paket B+ 31-oda listesinde emeklidir (`scripts/autoload/room_manager.gd:57` → `"core_last_record": "core_memory_vault"` yönlendirmesi var ve `scenes/rooms/core_last_record.tscn` mevcut değil). Bu nedenle oyun içi `trr` doğrulaması aktif iki oda olan `core_seal_chamber` (ODA 27) ve `core_memory_vault` (ODA 28) üzerinde yapıldı.
  - `core_seal_chamber` içindeki `Bond1/2/3` sarmaşıkları ve `core_memory_vault` içindeki 3 kristal koyu `#17111B` alt bant önünde yüksek okunurlukla ayrışıyor; belirgin çakışma yok.

---

## 3. ODA 02 — Gözlem Balkonu (`awakening_balcony`)

- **Staging:**
  - `docs/specs/refs/staging/v123/room02/balcony_arch.png` (`960×360`)
  - `docs/specs/refs/staging/v123/room02/balcony_gap_ruin.png` (`240×72`)
  - `docs/specs/refs/staging/v123/room02/corpse_bridge.png` (`96×44`)
- **Karşılaştırma:** `docs/specs/refs/staging/v123/room02/compare.png` (eski giriş, yeni giriş/pencereler, yeni uçurum+köprü aktif ve `y=288`/`y=273` çarpışma hizalı tam oda)
- **Çarpışma & `ANA THREAD DÜZELTMESİ` Doğrulaması:**
  - `balcony_arch.png`: 3 kemer ardında gökyüzü/ay/yıldız/şehir YOK; 17 Haziran 1927 03:14 kırılmasında boşlukta donmuş tesis kanatları (solda kırık köprü + donmuş taş blokları, ortada 03:14 saat kulesi + 3 çapa zinciri, sağda uçuruma çökmüş kemer) yer alır. `x=580..800` arasında korkuluk ve zemin tamamen açık boşluktur.
  - `balcony_gap_ruin.png` (`pos=(690, 316)` → dünya `x=570..810, y=280..352`): Çarpışmasız boşluk içinde (`cols 10..229` = `x=580..799`) **`rows 0..25` (`y=280..305`) arasında `0` opak piksel** vardır; kırık moloz ve bükülmüş paslı demirler yürüme hattının (`y=288`) en az `18 px` altında (`y >= 306`) başlar ve dik açıyla aşağı kırılır (en geniş üst yatay yüzey `≤ 4 px`; basılabilir çıkıntı yanılgısı yok).
  - `corpse_bridge.png` (`BridgePlank` altında lokal `pos=(0, 14)` → dünya merkez `(690, 292)`, kapsama `x=642..738, y=270..314`): Üst yürünebilir hat **`row 3..4` (`y=273..274`) üzerinde tam `cols 8..87` (`80 px`, dünya `x=650..730`)** olarak `BridgePlank` (`RectangleShape2D(80, 10)`, üst `y=273`) çarpışmasıyla birebir örtüşür. Yanlardaki diken kıvrımları yalnız `row >= 14` altındadır.
- **1. Tur → 2. Tur Slop Düzeltmeleri:**
  1. `corpse_bridge.png`: 1. turdaki kutu/masa örtüsü görünümlü dikdörtgen üst hat ve alt kenardaki `rows 40..43` 50/50 dama kesintisi giderildi; Noroi'nin eğik başı, kapalı gözleri, çapraz pelerin kıvrımları, `body_echo.png` uyumlu küçük kızıl Çekirdek izi ve sivri uçlu diken beşiği işlendi.
  2. `balcony_gap_ruin.png`: Ortada boşlukta hiçbir yere bağlanmayan 2 havada zincir parçası (`cols 95..98`, `140..143`) tamamen silindi (`cols 63..177 = 0` opak piksel) ve alt kenardaki 50/50 dama erimesi kaldırıldı.
  3. `balcony_arch.png`: Orta saat kulesi altındaki kesikli çizgi gibi duran zincirler sürekli 2 px koyu demir zincir hattına çevrildi; sağ üst kırık kemerdeki başıboş ince çizgi parçası temizlendi.
- **Bağlanacağı Kod & Sahne Satırları (Ana Repo İçin):**
  1. `scenes/rooms/awakening_balcony.tscn:19-28` (`Spawns` öncesi):
     - `RoomArchitecture` (`Sprite2D`, `z_index = -6`, `texture_filter = 0`, `centered = false`, `texture = res://assets/backgrounds/awakening/balcony_arch.png`). Not: `RoomArchitecture` düğümü eklendiğinde `scripts/world/room_atmosphere.gd:79-83` otomatik olarak `Parallax*` katmanlarını ve prosedürel `_draw_balcony()` çizimini kapatır; `scripts/world/built_room.gd:139` ise düz siyah `abyss` çokgenini atlar.
     - `BalconyGapRuin` (`Sprite2D`, `z_index = 1`, `texture_filter = 0`, `position = Vector2(690, 316)`, `texture = res://assets/props/balcony_gap_ruin.png`).
  2. `scripts/world/blood_thorn.gd:70-104` (`_build_plank` ve `_draw_plank`):
     - `_plank.draw.connect(_draw_plank)` kaldırılıp `_plank` altına `Sprite2D` (`texture = preload("res://assets/props/corpse_bridge.png")`, `texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST`, `position = Vector2(0, 14)`) eklenmeli; `_draw_plank()` köpek kemiği çizimi kaldırılmalı.
  3. `scripts/world/corpse.gd:68` / `scripts/world/corpse.gd:377`:
     - `hold_corpse == true` ve `bridge_plank_width > 0.0` ile köprü olarak sabitlenmiş cesette (`anchor_plate == &"corpse_bridge"`), `corpse_bridge.png` ile çakışan `body_echo.png` sprite'ı gizlenmeli (`sprite.visible = false`), böylece çift beden üst üste binmez.
- **Kalan Kusurlar / Notlar:**
  - `BridgePlank` çarpışması `80 px` (`x=650..730`), uçurum ise `220 px` (`x=580..800`) olduğundan köprü ile uçurum kenarları arasında iki yanda `70 px` hava boşluğu bulunur. `ANA THREAD DÜZELTMESİ` (yanlış basamak yasağı) gereği köprüden uçurum duvarlarına yatay kök köprüsü uzatılmadı; bu yüzden köprü kendi diken beşiğinde boşluğun ortasında durur. İstenirse sonraki bir geçişte derin boşluktan (`y >= 318`) beşiğe çıkan ince, açıkça basılamaz koyu arka kökler eklenebilir.
  - `trr` kopyasında köprü görseli `_plank.visible = true` ile doğrudan test edildi; ana entegrasyonda gerçek diken ölümü + `corpse.gd` `body_echo.png` gizleme senaryosu ayrıca doğrulanmalıdır.

---

## 4. ODA 03 — Kırık Geçit (`awakening_passage`)

- **Staging (10 dosya):**
  - Halka kaideleri: `ring_pedestal_{1,3,4}.png` + `ring_pedestal_{1,3,4}_lit.png` (`40×56`)
  - Ses İzi dikilitaşı: `rift_echo_stele.png` (`192×56`, 4 kare × `48×56`, `6 fps`)
  - Dönen lanet halkası: `memory_rift_ring.png` (`116×116`)
  - Basamak bloğu & 3 basamaklı merdiven: `passage_mass.png` (`180×42`), `passage_steps.png` (`160×66`)
- **Karşılaştırma:** `docs/specs/refs/staging/v123/room03/compare.png` (eski sol, yeni sol, yeni orta — `Ring1` etkin + dönen halka, yeni sağ — taş blok + 3 basamaklı merdiven)
- **Renk İpucu & `ANA THREAD DÜZELTMESİ` Taraması:**
  - `scripts/autoload/echo_manager.gd:43-59`, `scripts/autoload/puzzle_manager.gd:315-319`, `scenes/rooms/awakening_passage.tscn:217-253` tarandı: ODA 03 halkaları için **hiçbir renk ipucu yoktur**; tüm ipuçları sayısaldır (`"Sayı: üç, bir, dört"`, `"Halka: bir/üç/dört çentik"`).
  - `SEQUENCE_TINTS` renk boyaması tamamen kaldırıldı; 3 kaide aynı koyu taş + oksitli bronz paleti paylaşır. Her çentik **`3 px` genişliğinde, `14 px` yüksekliğinde** ve çentikler arası **`3 px` koyu taş boşluklu** (1280×720 telefonda `6 px` genişlik / `6 px` aralık) oyulduğu için tek bakışta sayılır; üst bronz halkada da `1/3/4` küçük çivi çıkıntısı bulunur.
- **Çarpışma Doğrulaması:**
  - `memory_rift_ring.png`: Merkez `(58, 58)`, iç delik `r < 25` tamamen boş (`0` opak px), gövde `r = 26..52` (dış diken uçları `≤ 55.6 px`), dolu yay tam `130°` (`115.2°..244.8°`, `180°` sola ortalı). `memory_hazard.gd` içinde `sprite.rotation = _spin` verildiğinde `blocks_point()` (`ring_radius=52, ring_hole=26, ring_gap_deg=230`) ile `0°` açı hatasıyla örtüşür.
  - `passage_mass.png` (`pos=(910, 246)`, `centered=false`): `rows 0..1 = 0` opak px; yürünebilir taş tablası tam `row 2` (`y=248`, `180/180` dolu), `LessonMass` (`y=248..288, x=910..1090`) ile birebir örtüşür.
  - `passage_steps.png` (`pos=(1220, 222)`, `centered=false`): 3 basamağın üst boşlukları (`0/0/0` opak px) temiz; yürünebilir yüzeyler `High` (`cols 0..59, row 2` = `y=224`), `Mid` (`cols 60..109, row 26` = `y=248`), `Low` (`cols 110..159, row 44` = `y=266`) olarak `LessonStepHigh/Mid/Low` ile 1:1 örtüşür.
- **1. Tur → 2. Tur Slop Düzeltmeleri:**
  - `passage_mass.png` ve `passage_steps.png`: 1. turdaki köşegen iki-tonlu prosedürel tuğla dolgusu, 3 kopyalanmış kiraz benzeri kırmızı dal ve merdivendeki parlak tel-çerçeve kör kemer çizgisi kaldırıldı; `tile_00.png` ile birebir aynı soluk lila aşınmış kapak taşı, yuvarlatılmış/kırık köşeli pütürlü gotik taş örgüsü, asimetrik sarmaşık/moloz ve paslı demir parmaklıklı derin taş kemer nişi işlendi.
- **Bağlanacağı Kod & Sahne Satırları (Ana Repo İçin):**
  1. `scenes/rooms/awakening_passage.tscn:224-253` (`Ring4`, `Ring1`, `Ring3`):
     - `texture_path` → `"res://assets/props/ring_pedestal_{4,1,3}.png"`, `sprite_scale = 1.0`, `pips = 0`.
  2. `scripts/world/sequence_step.gd:29-33` ve `48-51`:
     - `texture_path.contains("ring_pedestal_")` durumunda `_sprite.position = Vector2(0, -28)` (taban `y=288`), `_apply_distinct_tint()` atlanarak `tint = Color.WHITE`, `set_lit(on)` içinde `_lit.png` / `.png` doku değişimi (`modulate = Color.WHITE`).
  3. `scripts/world/echo_interactable.gd:18-23`:
     - `echo_id == &"awakening_rift_echo"` için kör edici `Color(1.55, 1.2, 1.7)` tween kaldırılıp `rift_echo_stele.png` 4 karelik `AnimatedSprite2D` (`48×56`, `6 fps`, `position = Vector2(0, -12)`) eklenmeli ve `set_meta(&"suppress_halo", true)` işaretlenmeli.
  4. `scripts/world/interact_glow.gd:247`:
     - Üst düğüm `suppress_halo` meta'sı taşıyorsa veya `str(par.get("texture_path")).contains("ring_pedestal_")` ise `texture = null` bırakılarak bulanık `halo.png` gizlenmeli (etiket ve `interact_glow` grubu korunur).
  5. `scripts/world/memory_hazard.gd:48-58`, `73-75`, `100-121`:
     - `ring_radius > 0.0` iken `Sprite2D` gizlenmek yerine `memory_rift_ring.png` (`texture_filter = TEXTURE_FILTER_NEAREST`, `position = Vector2.ZERO`, `modulate = Color.WHITE`, `rotation = _spin`) yüklenmeli; `_process` içinde `rotation = _spin` güncellenmeli ve `_draw()` `ring_radius > 0.0` için erken dönmeli.
  6. `scenes/rooms/awakening_passage.tscn:594-609` (`WalkableTerrain` altındaki `LessonFill`, `LessonFillSteps`, `LessonLip`, `LessonLipSteps`):
     - 4 düz `Polygon2D` kaldırılıp `PassageMass` (`Sprite2D`, `position = Vector2(910, 246)`, `centered = false`, `texture = res://assets/props/passage_mass.png`) ve `PassageSteps` (`Sprite2D`, `position = Vector2(1220, 222)`, `centered = false`, `texture = res://assets/props/passage_steps.png`) eklenmeli.
- **Kalan Kusurlar / Notlar:**
  - `MemoryStrip` (`position = (760, 270)`, `ring_radius = 52`, `z_index = 6`) dönerken halkanın alt ucu zemin üst şeridini geçip `y=322`'ye kadar iner; bu önceki prosedürel `draw_arc` ile birebir aynı yerleşimdir, ancak zemin altında görünmesini istemiyorsanız ana entegrasyonda `z_index = 1` veya `CanvasGroup`/maske ile kırpma düşünülebilir.
  - `interact_glow.gd:247` içinde `texture = null` bırakıldığında mobil dokunma isabet testinin (`interact_audit.gd`, `mobile_layout_audit.gd`) etkilenmediği ana entegrasyonda doğrulanmalıdır.
  - `PassageSteps` orta basamağının hemen arkasında `ParallaxFront` (`decay/front.png`) içindeki kırık kemer molozu görülür (`compare.png` sağ alt); arka plan katmanıyla doğal duruyor ama tam düz arka plan istenirse `decay/front.png` yerleşimi gözden geçirilebilir.
  - Tüm 14 PNG ana `assets/` altına taşındıktan sonra `trr <ajan> test thematic_canon_audit.gd` (`THEMATIC_CANON_AUDIT failures=0`) kapısı çalıştırılmalıdır.
