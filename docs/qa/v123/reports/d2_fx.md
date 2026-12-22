# v1.23 Tasarım & Efekt Raporu — `d2_fx` (Yol Gösteren Gölge, Ruh Kesimi, Mühür Kırılması)

- **Rol:** Çizim Lideri (`d2_fx`)
- **Üretici Akışı:**
  - `guide_shadow` (Tur 1 → Tur 2 revizyon) ve `soul_cut` (Tur 1): `codex` / `gpt-6.3-astra` (`reasoningEffort: high`)
  - `seal_break` (Tur 1): `codex` kullanım limitine ulaştığı için zorunlu kota devri kuralı gereği `claudeAgent` / `claude-opus-5-6` (`effort: high`) ile kayıpsız tamamlandı.
- **Kapsam Kilidi:** `scripts/`, `scenes/`, `assets/` ve `PROGRESS.md` dosyalarına **dokunulmadı**; tüm oyun içi denemeler yalnız `~/.cache/trr_qa/copy/fx` özel kopyasında `trr fx` ile yapıldı. Noroi'nin `soul_cast` kareleri talimat gereği çizilmedi.

---

## 1. Üretilen Varlıklar, Boyut, Kare/FPS ve Piksel Denetimi

Tüm PNG dosyalarında **gerçek 1×1 piksel ızgarası**, **`semi_alpha = 0`** (0 yarı saydam piksel) ve **`neon_ratio = 0.000`** (`HSV s>0.72 && v>0.72` = %0) doğrulandı.

### a) Yol Gösteren Gölge — `docs/specs/refs/staging/v123/guide_shadow/`

| Dosya | Boyut (px) | Kare / FPS / Döngü | Opak px (kareler) | Semi-α | Neon |
|---|---:|---|---|---:|---:|
| `guide_shadow_sheet.png` | `576×288` (6×3 × `96×96`) | Satır 0 `glide_walk`: 6 kare / 9 fps (döngü)<br>Satır 1 `wait_beckon`: 4 kare / 6 fps (döngü)<br>Satır 2 `dissolve`: 5 kare / 10 fps (tek) | `glide_walk`: 1621, 1618, 1635, 1609, 1587, 1607<br>`wait_beckon`: 1364, 1387, 1483, 1418<br>`dissolve`: 1254, 898, 625, 397, 73 | 0 | %0.0 |
| `glide_walk_{1x,4x}.gif`, `wait_beckon_{1x,4x}.gif`, `dissolve_{1x,4x}.gif` | `96×96` / `384×384` | Oyun hızında (`9 / 6 / 10 fps`), ortak palet | — | — | — |
| `compare_awakening_vigil.png` | `1298×394` | Eski (`memory_echo.png`) vs Yeni (`trr fx shot`, ODA 04) | — | — | — |

- **Tur 1 → Tur 2 Düzeltmeleri:** `wait_beckon f2/f3` kol-yen anatomisi (üçgen/tel görünümü giderildi, doğal dökümlü yen + fildişi parmak ucu), daha az küresel gotik başlık silueti, `glide_walk` etek adım/kuyruk dalgası (`max_x`: 68→66→64, `min_x`: 12→10→8) ve `dissolve f4` 7 yükselen kül şeridi (73 px).
- **Okunabilirlik:** Boy `76 px` (`y=13..88`, tabandan 3 px yukarıda kül dişleri, çizme yok), yüzsüz `#17121C` başlık içi, göz/asa/beyaz saç yok; ODA 04'te hem Noroi'den hem Shilda'dan hem de `whisper` düşmanından tek karede ayrılıyor.

### b) ODA 14 Ruh Kesimi — `docs/specs/refs/staging/v123/soul_cut/`

| Dosya | Boyut (px) | Kare / FPS / Döngü | Opak px (kareler) | Semi-α | Neon |
|---|---:|---|---|---:|---:|
| `slash.png` | `48×48` | 1 kare (statik, `slash_icon_sheet f0` ile birebir) | 402 | 0 | %0.0 |
| `slash_icon_sheet.png` | `192×48` (4 × `48×48`) | 4 kare / 8 fps (döngü) | 402, 460, 477, 408 | 0 | %0.0 |
| `soul_slash_wave_sheet.png` | `192×56` (4 × `48×56`) | 4 kare / 16 fps (döngü, sağa `+X`) | 964, 956, 956, 960 | 0 | %0.0 |
| `soul_slash_wave_hit.png` | `144×56` (3 × `48×56`) | 3 kare / 16 fps (tek sefer çarpma) | 537, 384, 92 | 0 | %0.0 |
| `slash_icon_{1x,4x}.gif`, `soul_slash_wave_{1x,4x}.gif`, `soul_slash_wave_hit_{1x,4x}.gif` | 1× / 4× | Oyun hızında (`8 / 16 / 16 fps`) | — | — | — |
| `compare_library_forbidden_wing.png` | `1298×394` | Eski (`slash.png` 698 semi-α + `Polygon2D`) vs Yeni (`trr fx shot`, ODA 14) | — | — | — |

### c) Kristal Mühür Kırılması — `docs/specs/refs/staging/v123/seal_break/`

| Dosya | Boyut (px) | Kare / FPS / Döngü | Opak px (kareler) | Semi-α | Neon |
|---|---:|---|---|---:|---:|
| `core_crystal_break_sheet.png` | `1024×128` (8 × `128×128`) | 8 kare (koreografi tablolu; önizleme 8 fps) | 6593, 6593, 6593, 7022, 7239, 6092, 4270, 2973 | 0 | %0.0 |
| `seal_chains_break_sheet.png` | `960×160` (6 × `160×160`) | 6 kare (koreografi tablolu; önizleme 8 fps) | 4363, 4369, 4181, 3251, 3044, 457 | 0 | %0.0 |
| `crystal_shards.png` | `64×16` (4 × `16×16`) | 4 parçacık varyantı (`CPUParticles2D`) | 60, 76, 71, 34 | 0 | %0.0 |
| `soul_seal_break_sheet.png` | `256×64` (4 × `64×64`) | 4 kare / 10 fps (tek sefer; ODA 14/27 mühürleri) | 1690, 1802, 1792, 631 | 0 | %0.0 |
| `core_crystal_break_{1x,4x}.gif`, `seal_chains_break_{1x,4x}.gif`, `soul_seal_break_{1x,4x}.gif` | 1× / 4× | Sheet önizleme GIF'leri | — | — | — |
| `seal_break_choreo_{1x,2x}.gif` | `320×180` / `640×360` | Tam `1.85 s` koreografi (80 ms + 70 ms hitstop, tek 40 ms parlama, 3 katman parçacık, şok halkası, kalıcı `f7`) | — | — | — |
| `compare_core.png` | `1298×782` | 2×2: Eski ODA 30 vs Yeni Bağlı (`f0+ch0`), Patlama (`f5+ch4`), Kırık Taban (`f7`) | — | — | — |

- **Nesne Kimliği:** `core_crystal_break_sheet f0`, mevcut `assets/layers/core_crystal.png` (6841 yarı saydam px) ile birebir aynı kristal kümesi siluetini ve taban kayalarını (`y=115..123` tüm 8 karede sabit) korur. `soul_seal_break_sheet f0`, mevcut `assets/props/seal.png` (1673 yarı saydam px) balmumu mührünün 0 yarı saydam sürümüdür.

---

## 2. Kod Bağlantı Satırları ve Gereken Kod Değişiklikleri

### a) `guide_shadow` → Hedef: `assets/characters/guide_shadow_sheet.png` + `assets/characters/guide_shadow.tres`
- **`scripts/world/trace_shade.gd:31-75`:**
  - `Sprite2D` yerine `AnimatedSprite2D` (`guide_shadow.tres`, `TEXTURE_FILTER_NEAREST`, `offset = Vector2(0, -45)`) bağla.
  - Yürürken `play(&"glide_walk")` + `flip_h = (to_target.x < 0.0)`; `not _player_near()` ile beklerken `fake == false` ise `play(&"wait_beckon")`, `fake == true` ise `wait_beckon` `f0`/`f1`'de kal (el uzatma).
  - `_process` (satır 31–35): sahte gölgelerde yumuşak `modulate.a` salınımı yerine her `0.45 s`'de 1 karelik `±2 px` yatay piksel sarsıntısı uygula (`GameSettings.shake_enabled()` kapalıysa sarsıntıyı kapat).
  - `_finish()` (satır 65–75): `modulate:a -> 0` tween yerine `play(&"dissolve")` oynatıp `animation_finished` sonunda gizle / `reached` yay.
- **`scripts/world/vigil_shades.gd:29-67` (KRİTİK Y HİZALAMA NOTU):**
  - Satır 29–31'de mevcut waypoint'ler **`y = 252`**'dedir (`memory_echo.png` merkezli olduğu için), oysa `night_walk.gd:6-7` ve `unbroken_confrontation.gd:7-8` zemin hizasında **`y = 288`**'dedir!
  - `guide_shadow` `offset = Vector2(0, -45)` ile zemin `y = 288`'e hizalandığı için **`vigil_shades.gd:29-31` waypoint Y değerleri `252 → 288` yapılmalıdır**; aksi hâlde gölge ODA 04'te 36 px havada uçar.
  - Satır 50–61: `memory_echo.png` `Sprite2D` kaldırılıp `guide_shadow.tres` `AnimatedSprite2D` takılacak (`fake == false`: `Color.WHITE`; `fake == true`: `Color("#9BB0A2")` ve `scale = Vector2(0.92, 0.90)` — aşağıdaki kusur notuna bkz.).
- **`scripts/world/night_walk.gd:33-54` ve `scripts/world/unbroken_confrontation.gd:63-82`:**
  - `memory_echo.png` `Sprite2D` yerine `guide_shadow.tres` `AnimatedSprite2D` (`offset = Vector2(0, -45)`, `z_index = 3`); ODA 22'de soğuk ayna tint `Color("#9EB0C9")`, ODA 25'te `Color.WHITE`; `night_walk.gd:88-93` `modulate:a` yerine `dissolve`.

### b) `soul_cut` → Hedef: `assets/props/{slash.png, slash_icon_sheet.png, soul_slash_wave_sheet.png, soul_slash_wave_hit.png}`
- **`scenes/rooms/library_forbidden_wing.tscn:76-83` + `scripts/world/ability_pickup.gd:26-35` (KRİTİK ÖLÇEK/TINT NOTU):**
  - `trr fx shot` denemesinde `ability_pickup.gd:32` `scale = Vector2(0.7, 0.7)` ve `tint = Color(0.8, 0.6, 1.0, 1.0)` ayarının `48×48` keskin piksel simgeyi tam sayı olmayan `0.7×`'e bozduğu ve fildişi kenarı mora buladığı kanıtlandı.
  - `SoulSlash` için `scale = Vector2(1.0, 1.0)` ve `tint = Color.WHITE` (tercihen `slash_icon_sheet.png` 4 kare @ 8 fps `AnimatedSprite2D`) kullanılmalı.
- **`scripts/player/soul_slash_wave.gd:18-65`:**
  - Satır 19–30'daki prosedürel mor `Polygon2D` yerine `soul_slash_wave_sheet.png` (`48×56`, 4 kare @ `16 fps`, `flip_h = direction < 0.0`, `TEXTURE_FILTER_NEAREST`).
  - Satır 42 (`modulate.a = clampf(life / 0.2, ...)`): alfa solması yerine çarpma (`_touch`, satır 54–65) veya ömür sonu anında hızı kesip `soul_slash_wave_hit.png` (`48×56`, 3 kare @ `16 fps`) oynatıp bitince `queue_free()`.

### c) `seal_break` → Hedef: `assets/props/{core_crystal_break_sheet.png, seal_chains_break_sheet.png, crystal_shards.png, soul_seal_break_sheet.png}`
- **`scripts/world/core_crystal.gd:15-17`:**
  - `Sprite2D` yerine `core_crystal_break_sheet.png` (`128×128`, 8 kare `hframes = 8`); `final_seal_broken` bayrağı yoksa `frame = 0`, varsa kalıcı `frame = 7` (sönük kırık taban).
- **`scripts/story/final_sequence.gd:336-371` (`_seal_break`) ve `801-804` (`_flash_screen`):**
  - Satır 341–351'deki 4 kırmızı `Line2D` yerine `seal_chains_break_sheet.png` (`160×160`, 6 kare `hframes = 6`, `z_index = 4`; zemin hizasına tam oturtmak için `offset = Vector2(0, -10)` önerilir).
  - `seal_break.md §3` koreografisini uygula: `T=0.28` 1. hitstop (`DeathManager.hold_time_scale(0.05, 0.08)`, 80 ms) + `crystal f1, chains f1` + `sword_hit`/`wall_crack`; `T=0.38/0.52/0.66` 3 çatlak vuruşu (`crystal f2→f4`, `chains f1→f3`, `wall_crack` + `seal_key`); `T=0.76` 2. hitstop (`70 ms`); `T=0.83` patlama (`crystal f5→f7`, `chains f4→f5`, `final_seal_broken` bayrağı, 3 katmanlı `CPUParticles2D` + `crystal_shards.png`, 2 px keskin şok halkası, `wall_break` + `seal_open`). `fast = true` test modu korunmalı (`final_sequence_audit.gd`).
- **`scripts/world/soul_seal.gd:35-55, 143-152`:**
  - `seal.png` yerine `soul_seal_break_sheet.png` (`64×64`, `hframes = 4`, `scale = Vector2(0.75, 0.75)`, `Color.WHITE`); `_open(true)` anında düz alfa solması yerine `50 ms` hitstop + `f1 → f2 → f3` (`100 ms/kare`) + 10 adet sert piksel kırık parçacığı.

---

## 3. Tam Ekran Parlama Sınırı (≤ 50 ms) ve Erişilebilirlik Ayarı Uyumu

- **Tek Sefer, En Fazla 50 ms Kuralı:**
  - `final_sequence.gd:358`'deki mevcut `0.5 s` tam ekran lila parlama (`_flash_screen(Color(0.9, 0.8, 1.0, 0.9), 0.5)`) **kaldırılmalıdır**.
  - Yeni koreografide tam ekran parlama **yalnız 1 kez**, `T=0.76 s` (2. hitstop başı) anında **`40–50 ms` (≤ 50 ms)** süren fildişi flaş (`Color("#E1D3D1", 0.65)`) olarak uygulanır (`seal_break_choreo_2x.gif` içinde **40 ms** olarak doğrulandı). İlk vuruşta (`T=0.28 s`) tam ekran parlama yoktur; yalnız kristal üstünde 1–2 karelik yerel aydınlanma vardır.
- **Mevcut Ayar Anahtarı Doğrulandı (`scripts/autoload/game_settings.gd:26, 129-131`):**
  - Oyunda hâlihazırda **`GameSettings.shake_enabled()`** (`screen_shake`, `user://settings.cfg` `[game] screen_shake`) ayarı bulunuyor ve `scripts/world/room_touch.gd:112` ("ani parlama `GameSettings.shake_enabled()` kapalıyken çalışmaz"), `scripts/world/room_polish.gd:61` ve `scripts/camera/follow_camera.gd:96` bu ayara uyuyor.
  - **Zorunlu Kod Kuralı:** `final_sequence.gd:801-804` (`_flash_screen`) içine `if not GameSettings.shake_enabled(): return` kapısı eklenmelidir. Ayar kapalıyken (`screen_shake = false`):
    1. Tam ekran parlama (40–50 ms) ve gölge düşüşü **hiç oynatılmaz**;
    2. Kamera sarsıntısı zaten `follow_camera.gd:96` tarafından bastırılır;
    3. Kristal/zincir sprite kırılması, hitstop ve sert piksel parçacık dağılımı eksiksiz oynar, hikâye akışı ve `final_seal_broken` zamanlaması bozulmaz.

---

## 4. Kalan Kusurlar & Dürüst Gözlemler

1. **`guide_shadow` sahte gölge kontrastı (ODA 04):** `guide_shadow.md §3.3`'te önerilen `Color("#7B8C82")` tinti `trr fx shot` çıktısında (`04_awakening_vigil_new.png`) arka plandaki koyu taş kemer önünde biraz fazla koyulaşıyor. Küçük telefon ekranında sahte gölgenin de rahat okunması için kod entegrasyonunda `Color("#9BB0A2")` (daha açık kül-yeşil) önerilir.
2. **`slash_icon_sheet f3` orta çizgi kalıntısı:** `f2`'deki yatay ayna-parıltı yıldızından `f3`'e sönüm için bırakılan kısa yatay fildişi çizgi (`y=23`), 8 fps hareket hâlinde doğal sönüm hissi veriyor ancak tek kare dondurulunca koyu yarığın ortasını kısa süreliğine yatay bağlıyor.
3. **`soul_slash_wave_sheet` ön kenar konturu:** Ön fildişi kesici ağzın (`#E1D3D1`) sağ dış tarafında karanlık `#221B27` kontur yok; karanlık gotik odalarda jilet parlaklığı veriyor, ancak çok parlak/beyaz bir yüzey önünde kontrastı biraz düşebilir.
4. **`core_crystal_break_sheet` ince farklar:**
   - `f0` alt orta kızıl yarık (`#7E2D3A`) sıfır yarı saydam kısıtı yüzünden orijinal `core_crystal.png`'deki yumuşak kızıl parlama geçişine göre hafifçe daha düz/geniş duruyor (1× oyun içinde iyi okunuyor, ama yakın 4× büyütmede düz piksel blok görünümü belirgin).
   - `f7` kalıcı kırık taban tepesi `y=85`'te başlıyor (briefteki `~82` hedefinden 3 px alçak).
5. **`seal_chains_break_sheet` zemin hizası:** `160×160` zincir sayfası kristal merkezi `(480, 250)` üstüne `offset = Vector2.ZERO` ile konduğunda alt iki zincir ucu zemin çizgisi `y=288`'in ~20 px altına (taş tuğla kenarına) taşıyor (`compare_core.png` sağ üstte görünür). Taş zemine saplanmış gibi dursa da yürüme çizgisine tam oturtmak için kodda `offset = Vector2(0, -10)` verilmesi daha temiz olur.
6. **`crystal_shards` & `soul_seal_break_sheet` küçük sapmalar:** `crystal_shards.png` hücre 0 dikey kıymığı `7×12 px` (briefteki `12×10` yüksekliğinden 2 px uzun). `soul_seal_break_sheet.png` içindeki haç-çember amblemi okunabilir tutmak için `%5.2` `#D95B6E` kullanır (HSV `s=0.58 < 0.72` olduğundan `neon_ratio = %0.0`).
