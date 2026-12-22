# D4b Bağımsız Oyun Testi 3 — Görseller, Odalar, Aynalar, FX & Sinematikler (`pt_neon2`)

**Özet:** `P0: 0 · P1: 0 · P2: 3`  
**Tarih:** 2026-12-22 · **Ortam:** İzole kopya (`trr pt_neon2`), Godot `4.7.2`, headless + off-screen `gamescope` (`1280x720`)  
**Kapsam Dışı Tutulanlar (kullanıcı kararları):** Tüm karakter/portre sprite'ları (`A1/A2`, `assets/characters/`, `assets/portraits/`) ve `U1` HUD yerleşimi (V2 HUD korunuyor).

---

## 1. Otomatik Denetim Sonuçları (`trr pt_neon2 test`)

| Denetim Betiği | Sonuç | Detay |
|---|---:|---|
| `v123_rooms_audit.gd` | **GEÇTİ** | `passes=145 failures=0` (canlı `--shots` koşusunda `passes=153 failures=0`); 14 oda görselinin tamamı `semi_alpha=0`, `neon_px=0`, 1:1 çarpışma hizalı |
| `v123_fx_audit.gd` | **GEÇTİ** | `135 PASS / 0 FAIL`; A3/A4/A5 dokuları, 0 yarı-saydam piksel, canlı dalga/mühür/gölge yaşam döngüleri, `f0..f7` kristal kırılımı, `<=50 ms` flaş (`34 ms`), `shake_enabled=false` kapısı, hitstop sonrası `time_scale=1.0`, kayıt/yükleme `f7` kalıcılığı |
| `v123_mirror_audit.gd` | **GEÇTİ** | `checks=148 failures=0`; 6 ayna odasında 0 taşma (`spill=0`), %50 lanet kuralı (donma → silinme → %45 histerezis dönüş), camda kalanlar (`still`/`away`/`edge`) + yaklaşmada çekilme, tek seferlik diyaloglar, maliyet `~0.041 ms/kare` |
| `thematic_canon_audit.gd` | **GEÇTİ** | `150 PASS / 0 FAIL`; `ENEMY_LORE_ART_BIBLE.md` kilitleri, 3 düşman türü (7 ruh), `0` yarı-saydam piksel, `0.0000` neon oranı, `x_sheet.png` doğrulaması |

---

## 2. Kapsam İçi Madde Değerlendirmesi

| Madde | Durum | Kanıt & Gözlem |
|---|---|---|
| **R1** (ODA 02 pencere arkası & köprü görseli) | **GEÇTİ** | `02_awakening_balcony.png` (`~/.cache/trr_qa/base/02_awakening_balcony.png` ile karşılaştırıldı): boş siyah/mor pencere arkası kalkmış, yerine `balcony_arch.png` ile gotik kemerler, havada asılı yıkıntılar ve 03:14 saat kulesi gelmiş. `oda02_balcony_bridge_active.png` canlı görüntüsünde `balcony_gap_ruin.png` ve `corpse_bridge.png` (diken beşiği üzerinde beden, çift beden çizimi kapalı) temiz hizalı. *(Bkz. P2-3)* |
| **R2** (ODA 03 basamak/halka görselleri) | **GEÇTİ** | `03_awakening_passage.png`, `oda03_passage_mid_ring_hazard.png`, `oda03_passage_right_steps.png`: eski parlak beyaz `Ses İzi` halesi ve nokta dizili kaideler kalkmış; yerine 4 kare animasyonlu `rift_echo_stele.png`, çentikli taş kaideler (`ring_pedestal_1/3/4` + `_lit`), zeminden temiz çıkan `memory_rift_ring.png` (`z_index=1 < terrain 2`) ve 1:1 hizalı `passage_mass.png` / `passage_steps.png` gelmiş (eski düz poligonlar silinmiş). |
| **R3** (ODA 04 ara sahne kalitesi & süresi) | **GEÇTİ** | `assets/cinematics/cs01_awakening_rift.ogv`: `18.00s`, `960x540` Theora (`24 fps`), 5 zaman damgalı altyazı (`0.3–17.7s`) ve 5 zaman damgalı SFX (`scripts/ui/cinematic_overlay.gd:73-91`). Çok planlı (03:14 saat, yerde Noroi + kızıl yarık, sütunlu salonda Bekçi Shilda, yakın plan Noroi, higanbana + kapı), yüksek tutarlılıkta. |
| **R4** (ODA 27 arka plan slop temizliği) | **GEÇTİ** | `28_core_seal_chamber.png` + `oda28_core_memory_vault.png` (`~/.cache/trr_qa/base/28_core_seal_chamber.png` ile karşılaştırıldı): eski düz pembe-neon geometrik üçgen arka plan tamamen kalkmış; `assets/backgrounds/core/far_alt.png` gotik demir kasa kapısı, borular/megafon, kızıl sarmaşık ve kemerli pencerelerle tek sanat dilinde. |
| **A3** (ODA 14 Ruh Kesimi ikon + animasyon) | **GEÇTİ** | `15_library_forbidden_wing.png`, `04_soul_cut_wave_fly.png`, `05_soul_cut_hit_and_seal_break.png`: 4 kare `slash_icon_sheet.png` sunak ikonu, prosedürel `Polygon2D` yerine 4 kare uçuş + 3 kare çarpma `soul_slash_wave_sheet.png`/`_hit.png` ve 4 kare `soul_seal_break_sheet.png` büyük balmumu mühür kırılımı (`scale=1.0`, `semi_alpha=0`). |
| **A4** (Yol gösteren siluet) | **GEÇTİ** | `04_awakening_vigil.png`, `26_mirrors_1927.png`, `01_vigil_guide_and_fake.png`, `02_unbroken_mirror_guide.png`: `memory_echo.png` kaldırılmış; 96×96 kapüşonlu gölge varlık (`guide_shadow.tres`: `glide_walk` 6f, `wait_beckon` 4f, `dissolve` 5f) tam sayı ölçekle zemine basıyor (`y=288`, hata `<=4 px`). ODA 04 sahte gölgeleri (`#9BB0A2`, işaret vermiyor, `shake_enabled` kapılı ±2 px titreşim) ve ODA 22 ayna gölgesi (`#9EB0C9`) net ayrışıyor. |
| **A5** (Kristal mühür kırılması) | **GEÇTİ** | `31_core.png`, `06_core_crystal_bound.png`, `07_core_seal_shatter.png`, `08_core_crystal_broken_f7.png`: `Line2D` kırmızı çubuklar kaldırılmış; 8 kare `core_crystal_break_sheet.png` + 6 kare `seal_chains_break_sheet.png` + 3 katman parçacık (`crystal_shards.png` + koyu/fildişi piksel) + 2 px şok halkası + çift hitstop + `34 ms` (`<=50 ms`) tek flaş (`shake_enabled=false` iken `0.0`). Kırık taban (`f7`) kayıt/yükleme ve yeniden girişte korunuyor (`~2.13s`). |
| **A6** (Final sahneleri — kıymık çekimi & ufuk) | **GEÇTİ** | `scripts/story/final_sequence.gd:297,909` bağlantılı: `fin02b_shard_pull.ogv` (`13.50s`, `960x540`, 6 zaman damgalı SFX) X'in pirinç objektifli aparatıyla Noroi'nin göğsünden kızıl ruh bağını ve kıymığı çekmesini çok planlı sinematikle veriyor; devamında `together`/`apart` dallarına göre `cs06_new_horizon` veya `cs06_new_horizon_apart` oynuyor. |
| **N2** (Aynalarda Noroi yansıması + >%50 lanet) | **GEÇTİ** | `21_mirrors_reverse.png`, `24_mirrors_labyrinth.png`, `26_mirrors_1927.png`, `02_unbroken_mirror_guide.png` ve `v123_mirror_audit.gd` (148/148): canlı kare/yön çokgen kesimli cam içinde taşmasız (`spill=0`) görünüyor; lanet > %50 olunca donma (`0.6s`) → silinme (`1.1s`) → yok oluş + tek seferlik Noroi tepkisi; %45 altında geri dönüş + tek seferlik tepki; %49–51 bandında titreme `0`. |
| **N3** (Aynalarda kalanlar) | **GEÇTİ** | `v123_mirror_audit.gd` ve `scripts/world/mirror_glass.gd`: 6 ayna odasının tamamında (`mirrors_reverse`, `gallery`, `unbroken`, `labyrinth`, `shrine`, `1927`) `still`/`away`/`edge` kurallarıyla beliriyor ve üstlerine yürünce (`<0.1` alfa) çekiliyor; `mirrors_1927` içinde 9 figür ve ortada boş 1 yer tanımlı ve beklemede diyaloğu başlatıyor; eski tekrarlı *"Aynalara uzun bakma"* satırı kaldırılmış. |
| **`cs01`** (`cs01_awakening_rift.ogv`) | **GEÇTİ** | `18.00s`, `960x540`, 5 kare + `.png` poster incelendi (`frame_MAD: 41–50`). `75%` yakın planında Noroi'nin kırmızı gözü **izleyicinin SAĞINDA** (sol gözü gri). 03:14 saat rakamları temiz, sıfır filigran/AI-slop/bozuk yazı/yarı-saydam artık. |
| **`cs05`** (`cs05_memory_book.ogv`) | **GEÇTİ** | `5.00s`, `640x360`, 5 kare + `.png` poster incelendi (`frame_MAD: 24–28`). Noroi'nin kırmızı gözü **izleyicinin SAĞINDA** (sol gözü gri); sıfır filigran veya bozuk HUD/metin. *(Çözünürlük ve stil/kostüm notları için bkz. P2-1, P2-2)* |
| **`cs06`** (`cs06_new_horizon.ogv` & `_apart.ogv`) | **GEÇTİ** | Her ikisi `6.00s`, `960x540`, canlı hareketli (`frame_MAD: 13–19`), 5'er kare + `.png` poster incelendi. İkisinde de gotik katedral üzerinde **keskin kanlı hilal ay** var (dolunay değil). `cs06_new_horizon` içinde Noroi + Shilda birlikte; `cs06_new_horizon_apart` içinde **Shilda tamamen yok** ve yerinde hiçbir yarı-saydam artık/iz kalmamış. Sıfır filigran/slop. |
| **`fin02b`** (`fin02b_shard_pull.ogv`) | **GEÇTİ** | `13.50s`, `960x540`, 5 kare + `.png` poster incelendi (`frame_MAD: 22–41`). Pirinç aparat yakın planı (`0%`) → geniş plan X'in kızıl bağı çekişi (`25%`) → göğüsten çıkan kırmızı kıymık (`50%`) → diz çöken Noroi & Shilda + aparat POV (`75%`, `100%`). `75%` yüksek çözünürlüklü kontrolde Noroi'nin kırmızı gözü **izleyicinin SAĞINDA** (sol gözü gri). Sıfır AI-slop, filigran, bozuk yazı veya artık. |

---

## 3. Tespit Edilen P2 İyileştirme Notları (Engelleyici Değil)

1. **`P2-1` — `cs05_memory_book.ogv` çözünürlük ve Shilda sunum tonu:** `assets/cinematics/cs05_memory_book.ogv` (ve `.png` posteri) `640x360` çözünürlükte; diğer dört sinematik (`cs01`, `cs06`, `cs06_apart`, `fin02b`) `960x540`. Ayrıca `cs05` içinde Shilda kitabın dumanı üzerinde havada süzülen hayaletimsi bir figür ve iki yarı-saydam siluet eşliğinde görünüyor; *Unutulanların Kitabı*'ndan yükselen anı çağrışımı olarak işlese de `ENEMY_LORE_ART_BIBLE.md` (K-01) "fiziksel Bekçi / hayalet saydamlığından kaçın" notuyla hafif bir görsel ton farkı oluşturuyor.
2. **`P2-2` — Sinematikler arası Noroi pelerin/atkı sürekliliği:** `cs05_memory_book` ve `cs06_new_horizon(_apart)` içinde Noroi yırtık fildişi/beyaz pelerinle (oyun içi sprite'ıyla aynı) görünürken, `cs01_awakening_rift` ve `fin02b_shard_pull` içinde koyu palto + kızıl atkı tasarımında görünüyor. Tek başına kalite sorunu değil, ancak sinematikler arası kostüm sürekliliği için not düşüldü.
3. **`P2-3` — `ODA 02` köprü cesedindeki `InteractGlow` halesi:** `oda02_balcony_bridge_active.png` görüntüsünde `corpse_bridge.png` net ve hizalı; ancak sabitlenmiş köprü cesedinin parlak dairesel `InteractGlow` halesi, köprü üzerinde duran Noroi'nin arkasında oldukça belirgin parlıyor (`ODA 03` kaide/stelinde olduğu gibi `suppress_halo` uygulanmamış). İstenirse dokunma alanı korunarak hafifletilebilir.

---

## 4. Kanıt Dosyaları (`/tmp/trr_pt_neon2/`)

- **10 canlı oda görüntüsü:** `/tmp/trr_pt_neon2/shots/` (`01_awakening.png` … `31_core.png`, `1280x720`)
- **Ek canlı aksiyon görüntüleri:** `/tmp/trr_pt_neon2/shots_rooms/` (8 kare: aktif köprü, dönen halka, basamaklar, ODA 27/28) ve `/tmp/trr_pt_neon2/shots_fx/` (8 kare: gölgeler, Ruh Kesimi dalga/çarpma, Çekirdek Kristali kırılımı)
- **25 sinematik örnek karesi (`0/25/50/75/100%`):** `/tmp/trr_pt_neon2/cin/`
- **Denetim günlükleri:** `/tmp/trr_pt_neon2/logs/` (`shot.log`, `v123_rooms_audit.gd.log`, `v123_fx_audit.gd.log`, `v123_mirror_audit.gd.log`, `thematic_canon_audit.gd.log`)
