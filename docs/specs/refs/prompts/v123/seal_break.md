# v1.23 Efekt & Koreografi Briefi — Kristal Mühür Kırılması (A5)

- **Sahip:** v5 (Sanat Yönetmeni) → **Üretici:** Astra (`gpt-6.3-astra`) + Kod Uygulaması (ilgili kod ajanı)
- **Referans Görüntüler (Mevcut):** `~/.cache/trr_qa/base/31_core.png`, `assets/layers/core_crystal.png` (`128×128`, **6841 yarı saydam piksel!**), `assets/props/seal.png` (`64×64`, **1673 yarı saydam piksel!**)
- **İlgili Betikler:** `scripts/story/final_sequence.gd:336-371` (`_seal_break`), `scripts/world/soul_seal.gd:143-152` (`_open`), `scripts/world/core_crystal.gd`, `scripts/audio/sound_bank.gd` (mevcut SFX ID'leri: `soul_slash`, `sword_hit`, `wall_crack`, `wall_break`, `seal_key`, `seal_open`, `discovery`).

---

## 1. Ne Var / Neden Kötü?

1. **Ana Çekirdek Mührü (`final_sequence.gd:_seal_break`):**
   - Kristalin etrafına **4 adet düz kırmızı `Line2D` çubuğu** (`width=3.0`, `len=70 px`) koyuyor; prosedürel mor `Polygon2D` dalgası fırlatıp `0.5 s` bekliyor; ekranı düz lila `ColorRect` ile yakıp 4 çubuğu `scale = 2.2` büyütüp alfa ile kaybediyor.
   - **Eksikler:** Hitstop YOK, kristalin kırılma kareleri YOK (`core_crystal.png` dokunulmamış duruyor!), fırlayan kristal/zincir parçacıkları YOK, ışık darbesi YOK, ses senkronu YOK (sessiz patlama!).
2. **Ara Ruh Mühürleri (`soul_seal.gd:_open`, ODA 14 & ODA 27):**
   - Ruh Kesimi vurduğunda `vines.png` + `seal.png` sadece `0.6 s` boyunca `modulate:a = 0`'a sönüyor; kırılma/çatlama/parçacık vuruşu yok.
3. **Piksel Disiplini İhlali:** `core_crystal.png` içinde **6841**, `seal.png` içinde **1673** yarı saydam piksel var.

---

## 2. Hedef Görüntü & Gerekli Sprite Varlıkları (0 Yarı Saydam Piksel)

| Varlık (Staging → Hedef) | Boyut (px) | Kare / Yapı | Görsel İçerik |
|---|---:|---|---|
| `core_crystal_break_sheet.png` | **`1024×128`** | 8 kare × `128×128` | `f0`: sağlam koyu obsidyen kristal (sert piksel, `0` semi-alpha, alt çekirdekte `#7E2D3A` damar). `f1`: ortadan ilk keskin fildişi-kızıl çatlak. `f2`: 3 dallı çatlak ağı, içten `#E1D3D1` ışık sızar. `f3`: kabuk parçaları `2–3 px` dışa ayrılır. `f4`: kritik doygunluk — tüm yüzey beyaz-lila ağla çatlar. `f5`: **patlama karesi** — üst kütle 7 keskin obsidyen parçaya yarılır, merkezde `#E1D3D1` dikey ışık yarığı. `f6`: parçalar kenarlara dağılır, tabanda oyuk taş. `f7`: **kırık kalıcı taban** — sönmüş koyu taş/obsidyen kaide (`#322A39`), kırmızı nabız tamamen bitmiş. |
| `seal_chains_break_sheet.png` | **`960×160`** | 6 kare × `160×160` | 4 adet `Line2D` kırmızı çubuğun yerine geçer! Kristali çapraz saran **4 ağır 1927 demir-kızıl mühür bağı ve ortada mühür halkası**: `f0` gergin bağlı → `f1` sol-üst bağ kopar → `f2` sağ-alt bağ kopar → `f3` kalan iki bağ fildişi kıvılcımla patlar → `f4` kırık halkalar dışa savrulur → `f5` boş/son kıymıklar. |
| `crystal_shards.png` | **`64×16`** | 4 varyant × `16×16` | CPUParticles2D için 4 farklı sert-piksel kristal/demir kırığı (`#221B27` kontur, `#493F51` taş yüz, `#E1D3D1` keskin kenar, `#7E2D3A` iç yüz; `4×4`..`12×10` px). |
| `soul_seal_break_sheet.png` *(ODA 14/27 ara mühürler için)* | **`256×64`** | 4 kare × `64×64` | `seal.png`'in sert piksel revizyonu + 3 kırılma karesi: `f0` sağlam koyu kızıl balmumu/demir mühür → `f1` çapraz fildişi yarık → `f2` 4 parçaya ayrılma → `f3` 6 küçük kıymık. |

---

## 3. Ana Çekirdek Mührü Kırılması — Kare Kare Zamanlama & Koreografi (`1.85 s`, 60 fps)

*(Kod ajanı için tam uygulanabilir zaman çizelgesi; `fast = true` test modunda tüm beklemeler mevcut `0.05 s` kısalmasına uyar.)*

| Zaman (`s`) | 60fps Kare | Aşama & Sprite Karesi | Hitstop / Kamera | Parçacık (Sert Piksel) | Işık & Ekran | Ses (`SoundBank`) |
|---|---|---|---|---|---|---|
| `0.00–0.28` | `0–16` | **Gerilim & Salınım:** `crystal f0`, `chains f0` (`±1 px` titreşim). Noroi `soul_cast` oynar (`f2`'de dalga çıkar ve kristale uçar). | Kamera yavaşça kristale yaklaşır (`zoom 1.00 → 1.04`), `trauma = 0.15`. | Kristal tabanından 6 adet `2×2` koyu kızıl kıvılcım aşağı dökülür. | `PointLight2D` (kızıl `#7E2D3A`) `energy 0.9 → 1.3`. | `T=0.05`: `soul_slash` (`0 dB`). |
| **`0.28–0.36`** | **`17–21`** | **İLK VURUŞ — HITSTOP (`80 ms`):** Dalga kristale çarpar. `crystal → f1` (ilk fildişi çatlak), `chains → f1` (1. bağ kopar). | **`DeathManager.hold_time_scale(0.05, 0.08)`** (`80 ms` gerçek zaman dondurma!). Kamera darbesi `zoom 1.06`, `trauma = 0.45`. | Darbe noktasında `8` adet `#E1D3D1` keskin kıvılcım (`2×2 px`, hız `90–160 px/s`). | **2 kare (33 ms) sert kontrast darbesi:** kristal üstünde `1` kare fildişi flaş (`Color(1.3, 1.25, 1.2)`), tam ekran beyaz yıkama YOK! | `T=0.28`: `sword_hit` (`pitch 0.78`, `0 dB`) + `wall_crack` (`-2 dB`). |
| `0.36–0.76` | `22–45` | **Örümcek Ağı Çatlaması (3 Ritimli Vuruş):** `T=0.38` → `crystal f2, chains f1`; `T=0.52` → `crystal f3, chains f2`; `T=0.66` → `crystal f4, chains f3`. | Her vuruşta mikro sarsıntı (`trauma +0.22`), `zoom 1.06 → 1.10` (gerilim zirvesi). | Her bağ kopuşunda `6` koyu kızıl-demir zincir kırığı (`gravity 340`, hız `70–130 px/s`). | `PointLight2D` rengi `#7E2D3A → #E1D3D1` (soğuk fildişi-lila), `energy 1.3 → 2.6` (çatlaklardan taşan ışık). | `T=0.38`: `wall_crack` (`pitch 0.95`) + `seal_key` (`pitch 0.85`). `T=0.52`: `wall_crack` (`pitch 1.15`) + `seal_key` (`pitch 1.0`). `T=0.66`: `wall_crack` (`pitch 1.35`) + `seal_key` (`pitch 1.2`). |
| **`0.76–0.83`** | **`46–50`** | **KRİTİK KOPUŞ — 2. HITSTOP (`70 ms`):** `crystal f4` zirvede donar, tüm çatlaklar fildişiyle dolar. | **`hold_time_scale(0.05, 0.07)`** (`70 ms` nefes tutma!). | Tüm parçacıklar 70 ms havada donar (vurucu sinematik etki!). | `T=0.76` (50 ms): **1 kare tam fildişi flaş** (`#E1D3D1`, alfa `0.65`) → `T=0.81` (20 ms): **1 kare derin obsidyen gölge düşüşü** (`#221B27`, alfa `0.45`). | **30 ms ses vakumu** (müzik `-6 dB` duck — patlama öncesi tam sessizlik). |
| `0.83–1.45` | `51–87` | **PATLAMA & ÇÖZÜLÜŞ:** `T=0.83` → `crystal f5, chains f4`; `T=0.95` → `crystal f6, chains f5`; `T=1.10` → `crystal f7` (kalıcı kırık taban). `final_seal_broken` bayrağı `T=0.83`'te yazılır. | Kamera geriye açılır (`zoom 1.10 → 0.98 → 1.00`, `0.35 s`), büyük darbe `trauma = 0.85`. | **3 Katman Parçacık:**<br>1) **20 ağır kristal kırığı** (`crystal_shards.png`, hız `110–260`, `gravity 380`, yukarı `-0.35` açılı, zeminde `y=288` durur).<br>2) **12 demir zincir parçası** (`#221B27`/`#521D29`, hız `140–220`).<br>3) **32 yükselen ruh külü** (`2×2`/`3×3` px `#E1D3D1` & `#AB98A9`, `gravity -35`, ömür `1.2 s` — 68 yıllık mührün serbest kalışı!).<br>4) **1 keskin piksel şok halkası** (`r = 14 → 112 px`, `0.26 s`, `2 px` kalın `#E1D3D1 → #AB98A9`, blur YOK). | `PointLight2D` `T=0.83`'te **`energy = 3.2`** (`#E1D3D1`, yarıçap `220 px`) zirve yapar, `T=1.45`'e dek `0.5`'e sönümlenir. | `T=0.83`: `wall_break` (`0 dB`, `pitch 0.85`). `T=0.89` (`+60 ms`): `seal_open` (`+1 dB` — çan akoru kırılmayı taçlandırır). `T=1.18`: hafif kristal yankısı (`seal_key`, `-10 dB`, `pitch 0.7`). |
| `1.45–1.85` | `88–111` | **Sessiz Kalıntı:** `crystal f7` (sönmüş kırık kaide), son fildişi tozlar tavana yükselir. `_shilda_human()` sahnesine pürüzsüz bağlanır. | Kamera sabit `zoom 1.00`, `trauma = 0`. | Kalan 6–8 yükselen toz söner. | Ortam ışığı nötre oturur. | Bölge müziği yavaşça geri gelir. |

### 3.1 Kompakt Ara Mühür Kırılması (`soul_seal.gd` — ODA 14 & ODA 27, `0.55 s`)
- `T=0.00`: Ruh Kesimi vurur → **`50 ms` hitstop** (`hold_time_scale(0.05, 0.05)`), `soul_seal_break_sheet f1`, `trauma = 0.25`, `wall_crack`.
- `T=0.05–0.25`: `f2 → f3` (`100 ms/kare`), `10` adet sert-piksel `#7E2D3A` / `#AB98A9` kırık parçası fırlatılır (`gravity 280`), `seal_open` (`-3 dB`).
- `T=0.25–0.55`: `6` küçük `#AB98A9` toz parçacığı yukarı yükselir, sarmaşık/mühür gizlenir (düz alfa solması YOK).

---

## 4. Kesin Palet (Hex)

| Rol | Hex | Kullanım |
|---|---|---|
| Obsidyen Gövde / Kontur | `#221B27` | Kristal dış kontur, demir zincir, gölge flaşı |
| Koyu Taş / Kırık Taban | `#322A39` / `#493F51` | Kristal yüzey fasetleri, sönmüş `f7` tabanı |
| Mühür Kızıılı | `#521D29` / `#7E2D3A` | Zincir bağları, sağlam kristal iç damarı |
| Kritik Çatlak Kızıılı | `#D95B6E` | Yalnız `f1–f3` çatlak kenarı (≤ `%1.5` neon sınırı) |
| Serbest Kalan Işık / Kül | `#AB98A9` / `#E1D3D1` | Patlama flaşı, şok halkası, yükselen ruh tozları |

---

## 5. Dosya Adları & Staging

- Staging: `docs/specs/refs/staging/v123/seal_break/`
  - `core_crystal_break_sheet.png` (`1024×128`)
  - `seal_chains_break_sheet.png` (`960×160`)
  - `crystal_shards.png` (`64×16`)
  - `soul_seal_break_sheet.png` (`256×64`)
- Hedef (onay sonrası): `assets/props/` (veya `assets/layers/core_crystal_break_sheet.png`).

---

## 6. YASAK Listesi

- 4 adet düz vektör `Line2D` kırmızı çubuğunun ölçeklenip solması **KESİNLİKLE YASAK**.
- Hitstop olmadan ve kristal görseli kırılmadan tek bir beyaz `ColorRect` flaşıyla geçiş **YASAK**.
- `core_crystal.png`'deki 6841 yarı saydam pikselin veya `seal.png`'deki 1673 yarı saydam pikselin yeni varlıklara taşınması **YASAK** (`semi_alpha = 0`).
- Yumuşak daire/halo bulanıklığı, gökkuşağı/neon mor-pembe parçacık patlaması **YASAK**.
- `final_sequence_audit.gd` bayrak sırasının (`final_seal_broken`) veya `fast = true` modunun bozulması **YASAK**.

---

## 7. Kabul Ölçütü

1. `core_crystal_break_sheet.png`, `seal_chains_break_sheet.png`, `crystal_shards.png` ve `soul_seal_break_sheet.png` dosyalarının tamamında **`semi_alpha = 0`** ve **neon oranı ≤ `%1.5`**.
2. Ana mühür kırılışında iki belirgin hitstop (`80 ms` darbe + `70 ms` kopuş), 3 ritimli çatlak sesi, 3 katmanlı sert piksel parçacık dağılımı ve `f7` kalıcı kırık taban durumu net okunur.
3. Kırılma sonrası kristal tabanı (`f7`) sönmüş, çatlak ve sessiz kalır; `final_sequence_audit.gd` ve `thematic_canon_audit.gd` sıfır hatayla geçer.
