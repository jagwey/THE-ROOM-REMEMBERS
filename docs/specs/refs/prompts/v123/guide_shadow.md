# v1.23 Karakter & Efekt Briefi — Yol Gösteren Siluet / İz Gölgesi (A4)

- **Sahip:** v5 (Sanat Yönetmeni) → **Üretici:** Astra (`gpt-6.3-astra`)
- **Referans Görüntü (Mevcut):** `assets/props/memory_echo.png` (`64×64`, 514 yarı saydam piksel — şu an `vigil_shades.gd`, `night_walk.gd` ve `unbroken_confrontation.gd` içinde `scale=0.6` ile sürükleniyor!), `~/.cache/trr_qa/base/04_awakening_vigil.png`
- **İlgili Betikler:** `scripts/world/trace_shade.gd`, `scripts/world/vigil_shades.gd` (ODA 04 Nöbet Odası), `scripts/world/night_walk.gd` (ODA 25 1927 Gecesi), `scripts/world/unbroken_confrontation.gd` (ODA 22 Kırılmayan Ayna).

---

## 1. Ne Var / Neden Kötü?

- Oyunda oyuncuya yol gösteren 3 kritik sahnede (`awakening_vigil`, `mirrors_1927`, `mirrors_unbroken`), `trace_shade.gd` görsel olarak **`assets/props/memory_echo.png`** dosyasını (`scale = 0.6`, mor veya yeşilimsi alfa tint) kullanıyor.
- `memory_echo.png` bir insan ya da gizemli gölge varlık değil; **parlayan mor bir pil/cam tüp**! Bu tüpün animasyonsuz, bacak/baş/kumaş hareketi olmadan yatay kayması sahnenin tüm gizemini ve dramatik ağırlığını yok ediyor.

---

## 2. Hikâye Bağlantısı — Siluet Kimdir? (`CANON_SPINE_2026.md` Kilidi)

`CANON_SPINE_2026.md` K-01, K-02 ve §3.4.3 kurallarına %100 bağlı kalınır (**Shilda fiziksel bir bekçidir, hayalet değildir**; bu nedenle yol gösteren gölge Shilda'nın kendisi değil, **mühür bağının ve donmuş 03:14 gecesinin duvarlara bıraktığı hareketli hafıza izidir**):

1. **ODA 04 (`awakening_vigil` — `vigil_shades.gd`):**
   - `???` (adını henüz bilmediğimiz Shilda) Noroi'ye: *"Sağdaki kapıya giden izi bırakacağım, sen yalnız onu izle."*
   - **Gerçek Yol Gösteren Gölge (`vigil_shade_true`, `fake = false`):** Shilda'nın mühür yankısından bıraktığı **sakin, uzun, pelerinli-başlıklı obsidyen-lila hafıza izi** (`~76 px` boy — Noroi'den hafif uzun, fiziksel Shilda `89 px`'ten belirgin kısa ve yüzsüz/asız). Sakin yürür, durduğunda başını arkaya çevirip Noroi'yi bekler.
   - **Sahte Gölgeler (`vigil_shade_left`, `vigil_shade_near`, `fake = true`):** 1927–1995 arasında bu odalarda kaybolmuş eski deneklerin **bozulmuş, kararsız iz kalıntıları** (`~66 px`, hafif kambur, küllü-yeşilimsi gri `#4D5954` tonlu, yürürken yatay `1–2 px` piksel yırtılması/paraziti yaşar ve yarı yolda küle dağılır).
2. **ODA 25 (`mirrors_1927` — `night_walk.gd`):**
   - **17 Haziran 1927, 03:14 gecesinde S.'nin (genç Shilda'nın) koridorda pencereye doğru yürüyen sessiz anı izi.** Aynı `guide_shadow` rigini sakin fildişi-lila kenar ışığıyla kullanır (`fake = false`).
3. **ODA 22 (`mirrors_unbroken` — `unbroken_confrontation.gd`):**
   - Noroi'nin aynadan kopmuş yürüyen yansıma izi (aynı `guide_shadow` sheet'i soğuk ayna-arduvaz `#9EB0C9` modülasyonuyla kullanabilir).

---

## 3. Siluet Tasarımı, Hareket Dili ve Yol Gösterme Koreografisi

### 3.1 Siluet & Oranlar (`96×96 px` hücre, sağa `+X` bakar, 0 yarı saydam piksel)
- **Boy:** **`76 px`** (`y = 13..88`; alt etek uçları yerden **`3 px` yukarıda** `y = 88`'de keskin dikey kül-duman dişlerine çözünür — yere ağır çizme basmaz, böylece hem düşmanlardan hem fiziksel Shilda'dan anında ayrılır!).
- **Biçim:**
  - **Başlık / Kukuleta (Hood/Veil):** Yüz tamamen koyu obsidyen boşluk (`#18121D` / `#221B27`). Yüz detayı, ağız, burun, kırmızı göz **YOK**! Yalnız başını geri çevirdiği `wait_beckon` karesinde başlık kenarında **1–2 px soluk lila kenar parıltısı** (`#AB98A9`) belirir.
  - **Omuz & Uzun 1927 Paltosu:** Dar, zarif omuzlar, yere doğru açılan yırtık etekli koyu pelerin-palto; sırt hattında **ince 1 px soluk lila arka kenar ışığı** (`#AB98A9` → `#E1D3D1` en üst omuzda).
  - **Bacak / Etek Altı:** Yürürken etek yarığından koyu gölge adım ritmi seçilir ama tam ayak çizilmez — etek ucu geriye doğru **3–4 adet 1–2 px dikey yükselen mürekkep-kül parçacığı** bırakır.
  - **Eller:** Yalnız `wait_beckon` durumunda koyu uzun yenin içinden ince, soluk-lila kenarlı bir el (`#7D6E85` / `#AB98A9`) çıkarak sıradaki hedef yönünü gösterir.

### 3.2 Zorunlu 3 Animasyon (Tek Sheet: `assets/characters/guide_shadow_sheet.png`, `576×288 px` = 6 sütun × 3 satır, her kare `96×96`)

| Satır | Klip | Kare / FPS | Döngü | Hareket & Yol Gösterme Ayrıntısı |
|---:|---|---:|---|---|
| **0** | `glide_walk` | **6 kare / 9 fps** | Evet | Ölçülü, dingin, hafif öne eğik (`7°`) süzülen yürüyüş. `f0/f3`: öndeki etek kıvrımı `+4 px` öne açılır, baş `y=14`. `f1/f4`: hafif alçalma `y=15`, arka kül kuyruğu `1f` geç yukarıda. `f2/f5`: süzülme tepesi `y=13`, arka etek ucu `2` küçük `#AB98A9` kül kıymığı bırakır. Sağa doğru `speed = 70–82 px/s` ile kaymasız ritim. |
| **1** | `wait_beckon` | **4 kare / 6 fps** | Evet | `trace_shade.gd` oyuncuyu `wait_radius` dışında beklerken oynar! `f0`: durur, gövde dik (`2°`). `f1`: **başını omzu üzerinden Noroi'ye doğru hafif çevirir**, başlık içi `2 px` soluk lila parıltı belirir. `f2`: uzun yenli kolunu sıradaki waypoint yönüne (`+X`) bel-göğüs hizasında **`10 px` uzatır** (sessiz, ağırbaşlı davet — el sallama DEĞİL!). `f3`: kolu yavaşça indirir, beklemeye döner. |
| **2** | `dissolve` | **5 kare / 10 fps** | Hayır | Hedefe ulaşınca (`reached`) veya sahte gölge yarıda sönünce oynar (yumuşak alfa solması yerine!). `f0`: etek altından ilk `14 px` keskin piksellerle çözünür. `f1`: diz-bel altı kül kıymıklarına dağılır. `f2`: yalnız omuz ve başlık silueti + `8` yükselen `#AB98A9` piksel kalır. `f3`: başlık 3 parçaya ayrılır. `f4`: `3` adet `1×2 px` soluk lila kıymık yukarı kaybolur. |

### 3.3 Sahte Gölge Farkı (`fake = true` — ODA 04 İki Yanlış İz)
- Ayrı sheet gerekmez (veya opsiyonel `guide_shadow_fake_sheet.png`):
  - **Renk Modülasyonu:** Soğuk küllü-yeşil (`Color("#7B8C82")` tint), gerçek gölgedeki dingin lila kenar ışığı yok.
  - **Görsel İpucu (Oyuncunun Adil Okuyabilmesi İçin):** `wait_beckon` klibinde **elini uzatmaz** (başını eğik tutar) ve `glide_walk` sırasında her `0.45 s`'de bir `1` karelik `±2 px` yatay keskin titreşim yaşar (alfa yanıp sönmesi yerine keskin piksel sarsıntısı).

---

## 4. Kesin Palet (Hex)

| Rol | Hex | Kullanım |
|---|---|---|
| Çekirdek Boşluk / Yüz İçi | `#17121C` / `#221B27` | Siluet ana gövdesi, başlık içi karanlık |
| Koyu Gölge Kumaş | `#322A39` | Palto kıvrımları, katman ayrımı |
| Orta Yankı Arduvazı | `#493F51` | Ön kol/etek kıvrım ayrımı |
| Arka Kenar Işığı (Gerçek İz) | `#AB98A9` | Sırt, başlık kenarı, süzülen kül kıymıkları |
| En İnce Odak Kenarı | `#E1D3D1` | Yalnız 1 px omuz tepe çizgisi ve işaret eden parmak ucu |
| Sahte İz Soğuk Kül Tonu | `#59665E` | `fake = true` varyantı kenar ışığı (lila yerine soluk kül-yeşil) |

---

## 5. Boyut, Katman, Dosya Adı & Kod Kancası

- **Dosyalar:**
  - Staging: `docs/specs/refs/staging/v123/guide_shadow/guide_shadow_sheet.png` (`576×288 px`)
  - Hedef (onay sonrası): `assets/characters/guide_shadow_sheet.png` + `assets/characters/guide_shadow.tres` (`SpriteFrames`: `glide_walk`, `wait_beckon`, `dissolve`)
- **Yerleşim:** `z_index = 3`, `AnimatedSprite2D.offset = Vector2(0, -45)`, `flip_h = (to_target.x < 0)`.
- **Kod Ajanına Not (`trace_shade.gd`, `vigil_shades.gd`, `night_walk.gd`, `unbroken_confrontation.gd`):** `memory_echo.png` `Sprite2D` yerine `guide_shadow.tres` `AnimatedSprite2D` takılacak; hareket ederken `glide_walk`, `not _player_near()` beklerken `wait_beckon`, `_finish()` anında `dissolve` oynayıp bitince gizlenecek.

---

## 6. YASAK Listesi

- `memory_echo.png` pil/kapsül dokusunun kullanılması **KESİNLİKLE YASAK**.
- Yarı saydam hayalet çarşafı, beyaz klasik "Casper" hayaleti, kafatası, parlak neon mavi/mor aura **YASAK**.
- Yüz detayı, gülümseme, kırmızı iris (Noroi/Shilda ile karışır!) veya Shilda'nın asası/zambağı **YASAK**.
- Yumuşak alfa solmasıyla kaybolma veya yarı saydam pikseller (`0 < alpha < 255`) **YASAK** (`semi_alpha = 0` zorunlu).

---

## 7. Kabul Ölçütü

1. ODA 04, ODA 22 ve ODA 25'te yol gösteren gölge ilk bakışta **gizemli, insansı, başlıklı bir hafıza silueti** olarak okunur.
2. Oyuncu geride kaldığında siluetin durup başını çevirerek ileri yönü işaret etmesi (`wait_beckon`) diyalog metnine gerek kalmadan "beni izle" mesajını verir.
3. ODA 04'teki gerçek gölge (sakin lila kenarlı, davet eden) ile 2 sahte gölge (küllü-yeşil, titrek, davet etmeyen) arasındaki fark gözlemci oyuncu için adil biçimde okunur.
4. `576×288` sheet içinde her kare dolu (`≥ 50` opak px), `semi_alpha = 0`, neon oranı `≤ %1.5`.
