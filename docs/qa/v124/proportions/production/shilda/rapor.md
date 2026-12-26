# İnsan Shilda · Üretim `human_idle` Bağlama ve QA Raporu (v1.24.0)

**İptal edilen deneme.** Yüz ifadesi değiştiği için bu çizim geri alındı. Oyunda v1.24.0 atlası korunuyor.

- [Tek parça karşılaştırma panosu (Noroi N2 ile aynı zemin, 2× / 1× / 0,9× / 4× göz)](shilda_production_compare.png)
- [8 karelik hareket şeridi (f0..f7 @ 7 fps, 2× / 1× / 5× / 0,9×→5×)](shilda_production_motion_8f.png)
- [Canlı oyun içi görünüm (ODA 30 · Çekirdek, `1280×720`, yeni Noroi + üretim İnsan Shilda)](shilda_ingame_core_1280x720.png)

## 1. Özet ve Oyun İçi Bağlama

- **Değiştirilen oyun varlığı:** Yalnız [`assets/characters/keeper_sheet.png`](../../../../../assets/characters/keeper_sheet.png) satır 8 (`y = 1024..1152`, `8 × 104×128`, `keeper.tres` → `Atlas_70..Atlas_77` / `human_idle`, `7.0 fps`, `loop = true`).
- **Diğer formlar ve mekanikler korundu:**
  - `keeper_sheet.png` satır `0..7` (`observe`, `walk`, `attack`, `grieve`, `talk`, `warn`, `dash`, `flower`, `disappear`) **bit-birebir (`0` piksel fark)** korundu.
  - `assets/characters/keeper.tres` (tam `10` kanonik klip) ve `scripts/keeper/keeper_controller.gd` (`sprite.offset = Vector2(0, -59)`, `sprite.scale = Vector2(1, 1)`) ek görsel hile veya çalışma zamanı ölçekleme gerekmeden doğrudan yeni tek-parça üretim karelerini oynatır.
  - **Dinamik baş ölçekleme veya shader kesimi yoktur:** Tüm `8` `human_idle` karesi tek parça (`104×128` RGBA) olarak pişirilmiştir.

## 2. Anatomik Oranlar ve Aynı Zemin Doğrulaması

| Ölçüt | Önceki `human_idle` (`observe` kopyası) | Üretim `human_idle` (f0 nötr) | Hedef (`docs/qa/v124/proportions/shilda/real/rapor.md`) |
| --- | --- | --- | --- |
| **Taban (`feet_row`)** | `122` (`f2`’de `121` kopma) | **`122`** (8/8 karede sabit, taban kenarı `123`) | `122` (oyun zemin çizgisi `64 + 59`) |
| **Saçsız kafatası tepesi** | `y ≈ 38` (`+` hale artığı) | **`y = 36`** (hale artığı `0`, saç tepesi `y = 34`) | `y = 36` |
| **Saçsız anatomik boy** | `85 px` | **`87 px`** (`123 − 36 = 87,0 px`) | **`87 px`** (`72,01 × 216 / 179 = 86,89 px`) |
| **Noroi N2 (`72 px / 179 cm`) oranı** | `1,180` | **`1,208`** | **`1,207`** (`216 / 179`) |
| **Baş yüksekliği (çene `y = 47,5`)** | `13,0 px` (`~6,5` baş) | **`11,6 px`** (**`~7,5` baş**, `87 / 11,6 = 7,50`) | **`~7,5` baş** |
| **Saç–asa hava boşluğu (göz hizası)** | `3 px` | **`≥ 6 px`** (`x = 63..68` tam saydam) | Ayrık asa |
| **Kare içi baş tutarlılığı (`K1`)** | `9..16 px` (dalgalı) | **`15 px` (8/8 karede sabit)** | Tüm karelerde sabit |

## 3. Sanat, Animasyon ve Piksel Kalitesi İyileştirmeleri

1. **Beğenilen gerçek `human_idle` çizimine sadakat:** `addons/trr_shilda_white/spritesheets/shilda_idle.png` (`224×224 × 8`) kaynağından yeniden kurulup `keeper_sheet.png`’nin mevcut `56` renkli gotik paleti korundu (`56 → 56` renk, palet şişmesi `0`, `0` yarı saydam piksel, `0,0000` neon oranı).
2. **Hale kalıntılarının tamamen temizlenmesi:** Üst taç çıkıntıları ve sol gül arkasındaki yay parçası `f0..f7` tüm karelerden sıfırlandı (`above = 0`).
3. **Saç–gül geçişi yeniden işlendi:** Çalışma zamanı kesiminde oluşan `~2 px` içe basamak yerine, yüksek çözünürlükte sürekli `C¹` koordinat geçişi ve gül altı gümüş saç tutamlarıyla gül–omuz–uzun saç akışı kesintisiz birleştirildi.
4. **İki kırmızı göz belirginliği (`2×`, `1×`, `0,9×`):** Gerçek `3/4` yüz açısı korunarak her iki göz de koyu mürdüm-bordo kirpik (`#351A27` / `#562130`) ve parlak yakut-kızıl iris (`#AD2B4B` / `#87253A` — neon eşiği altında) + `3 px` porselen burun köprüsüyle netleştirildi.
   - Gerçek Godot `SubViewport` piksel denetimi:
     - `1×` (`640×360`): önceki `1 px` / tek küme (`two_distinct=False`) → üretim **`4 px` / `2` ayrık küme `[[19, 20], [24, 25]]` (`two_distinct=True`)**.
     - `0,9×` stres: **8/8 karede `4 px` / `2` ayrık küme `[[14, 15], [18, 19]]` (`two_distinct=True`)**.
5. **Ayrık gotik asa ve kurdele akışı:** Asa halkası kırık pikselsiz, 8-bağlantılı simetrik daire + yakut kristal + kesintisiz gövde sapı olarak yeniden işlendi; altındaki kırmızı kurdeleler 8 karelik döngüde sinüzoidal salınır.
6. **Doğal nefes, akıcı uzun saç ve etek:** Yatay gövde çapası kilitlendi (`torso_jitter = 0,0`), nefes döngüsü `f0..f7` üzerinde yumuşak göğüs yükselmesi + tamsayı baş hareketi (`[0, 0, -1, -1, -1, 0, 0, 0]`) + `1` kare gecikmeli asa takibi (`[0, 0, 0, -1, -1, -1, 0, 0]`) ile sıfır yüz titremesi sağlandı; uzun saç ve etek kıvrımları taban (`y = 122`) sabit kalacak şekilde akıcı dalgalanır.
7. **Piksel temizliği (`character_slop_linter.py`):** `G1-ALPHA` `8/8 PASS` (`semi = 0`), `G4-NEON` `8/8 PASS` (`0,0000`), `G5-STRAY` `8/8 PASS` (`stray = 0`), `G7-FEET` `8/8 PASS` (`feet = 122`), `G9-CANON` `8/8 PASS` (`jitter = 0,0`, `above = 0`); iç beneklenme (`speckle`) `0,325 → 0,029` (`-%91`) düşürüldü.

## 4. İzole Godot 4.7.2 Oyun Denetimleri (`/tmp/trr_shilda_audit_copy`)

Tüm denetimler ana deponun `.godot/` önbelleğine dokunmadan izole `/tmp/trr_shilda_audit_copy` üzerinde (`godot --headless --import --quit` sonrası) çalıştırıldı:

| Denetim | Sonuç | Not |
| --- | --- | --- |
| `thematic_canon_audit.gd` | **PASS (`0` hata)** | `keeper.tres` 10/10 kanonik klip, `keeper_sheet.png` `0` yarı saydam |
| `keeper_anim_audit.gd` | **PASS (`FAILURES=0`)** | `human_idle` konuşma/uyarı/ayrılış isteklerinde korunur; tüm diğer formlar sağlam |
| `final_sequence_audit.gd` | **PASS (`0` hata)** | Final dönüşümü `set_human_form(true)` + `human_idle` etkin |
| `ui_header_portrait_audit.gd` | **PASS (`0` hata)** | `640×360`, `1280×720`, `2400×1080` düzenleri temiz |
| `v124_regression_audit.gd` | **PASS (`0` hata)** | Regresyon yok |
| `audio_probe.gd` (Keeper P2-7) | **Keeper 3/3 PASS** | `keeper` 10 klip, `832×1152`, `104×128` tam uyumlu *(tek başarısızlık paralel ajanın `noroi.tres` `idle` 12→16 kare değişikliğidir, Shilda dışı)* |

> **Birleştirme notu:** Ana depoda paralel ajanların işini korumak için `PROGRESS.md` ve ana `.godot/imported/` değiştirilmedi. Dalga sonunda ana depoda `godot --headless --import --quit` çalıştırılarak `keeper_sheet.png` `.ctex` önbelleği yenilenmeli ve bu rapor `PROGRESS.md` ortak kaydına eklenmelidir.
