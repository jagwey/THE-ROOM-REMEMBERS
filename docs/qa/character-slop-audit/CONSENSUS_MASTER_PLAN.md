# Noroi & Shilda Anti-Slop Konseyi — Nihai Mutabakat Ana Planı

**Belge:** `docs/qa/character-slop-audit/CONSENSUS_MASTER_PLAN.md`  
**Sentezleyen:** Nihai Mutabakat Sentezleyicisi (`Neon`)  
**Konsey Üyeleri:** `Astra` (`01`, `06`) · `Neon` (`02`, Sentez) · `Opus` (`03`, `05`) · `Carbon` (`04`)  
**Proje Durumu:** THE ROOM REMEMBERS (`v1.21.1`, Godot 4.7.2, `640×360` temel viewport / `20:9` mobilde `800×360`, `TEXTURE_FILTER_NEAREST`)  
**Tarih:** 15 Aralık 2026 · **Kapsam:** Salt tasarım & yürütme şartnamesi (`assets/`, `scenes/`, `scripts/` değiştirilmedi; `0` PixelLab / `gflow` kredisi harcandı).

---

## 1. Yönetici Özeti & Ortak Teşhis (P0 / P1 / P2 + Mutabakat Oranı)

Dört bağımsız Faz-1 denetimi (`01`–`04`) ve iki Şeytanın Avukatı çapraz incelemesi (`05` Opus, `06` Astra) sonucunda, oyundaki karakter/baloncuk "slop" ve uyumsuzluk hissinin tek bir çizim kusurundan değil, **dört ayrı katmanın üst üste binmesinden** doğduğu konusunda tam mutabakata varıldı:

1. **Diyalog Baloncukları, Madalyon ve Renk Parçalanması (Kullanıcının *"karakterlerin baloncuklarla fln renkleri uyumsuz"* teşhisi):** 3 diyalog kutusu `%96.08` bit-bazında aynı ve `2.191` AI gürültü rengi taşıyor; `portrait_medallion.gd` yıkıcı RGB tint çarpmasıyla Noroi'yi mor-gri cesede, Shilda'nın gümüş saçını kirli pembeye çeviriyor; kanon dışı `GOLD_DIM` hardal halka `ΔE = 54.2` çatışma yaratıyor; ön-boyalı kırmızı `halo.png` dünya etkileşimlerini paslı turuncu / neon macentaya bozuyor.
2. **Dövüş & Hareket Zamanlaması (Sanattan Önce Kod Sorunu):** Noroi'nin kılıcı `0.1875 sn` vuruş karesinden önce `t = 0`'da hasar veriyor; Shilda'nın pençesi pençe hareket etmeden `0.25 sn` önce hasar yazıyor; `dash` hamlesi ilk çömelmeyi hareket başladıktan sonra oynatıp ardından `1.44 sn` boyunca dik heykeli kaydırıyor; Noroi `run` (`1.45×`), `push` (`%100`) ve `carry_run` (`%100`) ayak kaydırıyor.
3. **Noroi vs Shilda Render & Kanon Kopukluğu:** Mevcut Noroi `1.415` opak piksel içinde **`1.153` benzersiz RGB rengi** (`idle` kareleri arası ~`%72` piksel kaynaması / boil) taşırken Shilda `27` temiz renkte; Shilda'nın sprite'ında ise panoda olmayan dikenli baş halesi boyu `98 px`'e taşırıyor, asa eksik ve `human_idle` yalnız hale silinmiş kopya (`02`'de iki kopuk `16 px` küme artığı).
4. **Üretim Hattı ve Test Körlüğü:** Geçmiş denemeler (`Sol Tunik`, `Nano Banana P3`, `Astra A/B`) kilitli ölçüm protokolü, otomatik linter kapısı ve gerçek oda/diyalog Test Lab'ı olmadan yürütüldü.

### Çapraz İncelemelerden (`05` & `06`) Gelen 6 Zorunlu Düzeltme (Kabul Edildi)

İlk Faz-1 raporlarındaki çelişkiler `05` ve `06` tarafından yakalanarak bu ana planda **kesin kurala** bağlandı:

- **Kanonik Palet Dokunulmazlığı (`05`):** `data/meta/palette.json` içindeki 7 kanon token (`VOID #221B27`, `DEEP_STONE #322A39`, `STONE #493F51`, `PALE_LILAC #AB98A9`, `IVORY #E1D3D1`, `CRIMSON #7E2D3A`, `DARK_RED #521D29`) **asla sessizce değiştirilmez** (`thematic_canon_audit.gd:74-80` sanat kılavuzu metnini okuduğundan kodda hex değiştirmek sessiz kanon kaymasına yol açar). Yeni UI/diyalog token'ları eklemeli (additive) tanımlanır; sprite ana dış çizgisi `#221B27` kalır.
- **Portre Madalyonu Açıklık Geometrisi (`05`, `06`):** `portrait_medallion.gd:24-36` `68×68` kutu içinde her kenardan `4 px` iç boşlukla **`60×60` iç açıklık** (`180×180` fiziksel px) sunar. Piksel-art portre (Seçenek A) seçilirse `64×64` görsel `60×60` içine `0.9375×` bozuk ölçekle konamaz; ya portreler **tam `60×60`** çizilir ya da madalyon `72×72` (`64×64` açıklık) yapılır, `TEXTURE_FILTER_NEAREST` + mipmapsiz yükleme + texel-kilitli `step()` shader (`vignette = 0`, `tint = Vector3.ONE`) uygulanır.
- **`GOLD` ve `ATTENTION` Ayrımı (`05`, `06`):** Küresel `const GOLD := ROSE_BRONZE` takma adı **reddedildi**. `dial_puzzle.gd:194` (çarpımsal aktif kadran vurgusu), `dial_puzzle.gd:34`, `title_screen.gd:249,377,380,452` ve const-context literali olan `interact_glow.gd:12` çağrı-noktası bazında ayrıştırılır; yüksek kontrastlı oynanış odağı `ATTENTION` token'ında korunur, diyalog/madalyon vurgusu `ROSE_BRONZE` / `SPECTRAL_SLATE` ailesine taşınır.
- **Oynanış Dengesi Koruması (`06`):** Noroi `SPEED = 175 px/s` (`phase3_rooms_audit.gd:317` ve traversal botları) ve Shilda `CLAW_RANGE = 64 px` (`keeper_controller.gd:73,1025` yapay zekâ eşikleri) **korunur**. Ayak kayması görsel `speed_scale` + adım-senkronlu sanatla; Shilda'nın `64 px` erişimi ise hücre dışı ayrı görsel pençe yayı VFX + `0.45 sn` hazırlık / temas senkronuyla çözülür.
- **Birleşik Kafa Ölçüm Protokolü & Oran Uzlaşısı (`05`, `06`):** `Astra` `01`'deki `14/15 px` önerisini `06`'da resmen geri çekti (örnekleme deneyi `14 px`'te Noroi'nin kızıl iris satırını kaybettiğini kanıtladı). Bağlayıcı ölçüm protokolü (`K1`): **`idle[0]` / `observe[0]` üzerinde `8×` kırpımda, kafatası tepesinden çene alt pikseline (saç tutamı, zambak, hale ve asa HARİÇ)**. Shilda hedefi `89 ± 2 px` gövdede **`17–18 px` kafa** (Lab'da `17` vs `18–19 px` A/B); Noroi `74 ± 1 px` gövdede Karar 1'e bağlı stilize (`~19–20 px`) veya ince gotik (`~16 px` [`17×16`]).
- **Gerçekçi Kredi & Zaman Matematiği (`05`, `06`):** Carbon'un (`04`) `11–15 kredi / 1 gün` Shilda tahmini, 42 dinamik karede ~`%80` sentez ara kare (= kukla slop) riski nedeniyle reddedildi. Gerçekçi hibrit Shilda bütçesi **`~24–26` üretim işi / `3–4` günlük dalga (`dalga ≤ 8 kredi`)** olarak sabitlendi. Buna karşılık **Stage 0 (Test Lab + P0 kod düzeltmeleri)** ve **Stage 1 (Diyalog Baloncukları + Renk Uyumu)** **`0` kredi** tutar ve derhal başlayabilir.

---

### Önceliklendirilmiş Ortak Kusur Tablosu (P0 / P1 / P2)

| Önc. | ID | Alan | Konum (`dosya:satır` / varlık) | Ölçülen Kanıt | Mutabakat | Kök Neden |
|---|---|---|---|---|---|---|
| **P0** | `DEF-01` | Diyalog baloncukları & konuşmacı kimliği | `assets/trr_refresh/dialogue/dialogue_{default,memory,warning}.png`, `scripts/ui/hud_controller.gd:178-237` | `85.606 / 89.100 px` (`%96.08`) özdeş; `default`↔`memory` maks Δ=`13/255` (`diff>15 = 0`); `2.191` RGB gürültüsü; `Shilda` & `???` aynı kutu; `X?` default'a düşer; `dialogue_speaker` herkes için sabit `IVORY`; `_skin_for()` `sad`/`stern` atlar. | **4/4 mutabık** | AI-upscale gürültülü tek taban doku + konuşmacı-kimlik sözlüğü eksikliği. |
| **P0** | `DEF-02` | Madalyon shader tint yıkımı & halka çatışması | `scripts/ui/portrait_medallion.gd:5-15,49-84` | `PALE_LILAC` + `GOLD_DIM` halka çatışması `ΔE = 54.2`; Noroi yanak `-62.6°` (`#AA98B2` ceset moru), saç `-67.1°`; Shilda yanak somon (`#CA9694`), saç sprite ile `ΔE = 18.0` pembe; `60×60` açıklıkta `LINEAR` + `smoothstep` vinyet. | **4/4 mutabık** (`05`/`06` açıklık revizyonu) | Çarpımsal RGB shader tint hack'i + `GOLD_DIM` vektör çember + 4 çözünürlük katmanı çarpışması. |
| **P0** | `DEF-03` | Noroi sprite renk kaynaması (boil) & palet kopukluğu | `assets/characters/noroi_motion/**/*.png` (`idle/00.png` vb.) | `1.415` opak px'te **`1.153` RGB** (`fall/02` `748`–`attack/03` `1.791`); `idle` kareler arası ~`1.100 px` (`%72`) değişim; sıcak `#DCB4A0` ten (Shilda ile `ΔE = 18.3`); kayıp bordo atkı/kızıl vurgu; `face_direction` (`player_controller.gd:885`) sağ kızıl irisi aynalıyor. | **4/4 mutabık** (çözüm yolu Karar 1'de bölünmüş) | Palet kuantizasyonu yapılmadan sert alfa kesilmiş yumuşak küçültme + tek-profil `flip_h`. |
| **P0** | `DEF-04` | Shilda dikenli hale, eksik asa & bozuk `human_idle` | `assets/characters/keeper_sheet.png` (`observe`, `human_idle`) | `observe/00` `98 px` (bütçe `89 px`'i `+9 px` aşar), asa yok; `human_idle` `observe`'dan `1.162 px` silgiyle türetilmiş (`0` yeni piksel), `human_idle/02`'de iki kopuk `16 px` yay artığı; koyu etek tek leke (`%26.9`). | **4/4 mutabık** | Eski Guardian halesinin sprite'a gömülmesi + silgiyle sahte insan formu üretimi. |
| **P0** | `DEF-05` | Noroi saldırı zamanlaması & kombo kesilmesi | `scripts/player/player_controller.gd:275-281,654-666` | `attack_area.monitoring = true` `f0`'da açılır; görünür vuruş `f3` (`0.1875 sn`); `ATTACK_TIME = 0.26 sn` `f5` toparlanmasını keser; kombo `0.143 sn`'de (`f3`'ten önce!) yeniden başlar; kök `cx` `4–5 px` sıçrar. | **4/4 mutabık** (`06` `m1_stress_audit` & kilit süresi revizyonu) | Hitbox'ın ve kombo penceresinin animasyon karelerinden kopuk sabit sayaçla sürülmesi. |
| **P0** | `DEF-06` | Shilda pençe & hamle (`charge`) zamanlama/poz hatası | `scripts/keeper/keeper_controller.gd:73,1043-1093` | Pençe hazırlığı `observe` oynar; `_hit_player()` `attack` `f0`'da (`0.25 sn` erken!) çalışır; görsel uzanma `f4–f6` (`~32–34 px`) vs `CLAW_RANGE = 64 px`. `charge` çömelmeyi (`f1–f3`) hareket başladıktan sonra oynar ve `0.5 sn` sonra dik `f5` pozuyla `1.44 sn` kayar. | **4/4 mutabık** (`06` `CLAW_RANGE = 64` koruma revizyonu) | Animasyon karesinden bağımsız anlık hasar çağrısı + döngüsüz `dash` klibinin uzun sürüklenmede tutulması. |
| **P0** | `DEF-07` | Shilda `disappear` parazit çözülmesi | `assets/characters/keeper_sheet.png` (`disappear/00–04`), `keeper_controller.gd:365-383` | Tekil piksel artışı `0 → 5 → 41 → 91 → 110`; `f3`'te beden toz olurken **hale havada sağlam kalır**; `f4`'te `226` pikselin `%48.7`'si yalnız (`156` bileşenin `148`'i `1–2 px`). | **4/4 mutabık** | Rastgele piksel serpme / AI dissolve konfetisi. |
| **P0** | `DEF-08` | Yürüme/koşma ayak kayması (foot-skate) | `scripts/player/player_controller.gd:645` + `run`, `push`, `carry_run` | `run` basılı ayak `8.7 px/kare × 14 fps = 121 px/s` vs `SPEED = 175 px/s` (**`1.45×` kayma**); `0.5` `speed_scale` tabanı ivmelenmede kaydırır; `push` (`105 px/s`) ve `carry_run` (`157.5 px/s`) `0 px` basılı ayak hareketiyle **`%100` kayar**. | **4/4 mutabık** (`SPEED = 175` sabit kalır) | Adım mesafesiyle uyumsuz `speed_scale` formülü + `push`/`carry_run`'da sabit bacak sallanması. |
| **P1** | `DEF-09` | Kanon dışı sarı-altın sızıntısı & `RoomHeader` ikiliği | `scripts/autoload/palette.gd:13-14`, `scenes/ui/hud.tscn:41-108`, `themes/torimon_ui.tres:120`, `hud_controller.gd:244,555,1273,1647,1714,1739,1890`, `hud_touch_button.gd:79` | `GOLD` (`#FFD180`) / `GOLD_DIM` (`#C79E4C`) moodboard ile `ΔE = 43.4–72.1` çatışır; `RoomHeader` üst sarı / alt lila ikiliği; `GOLD * 1.75 / 1.9` kırpılmalı parlama; `dial_puzzle.gd:194` & `title_screen.gd` ayrı değerlendirme gerektirir. | **3/4 + revize** (`05`/`06`: küresel alias yok, `ATTENTION` ayrımı) | Farklı fazlarda eklenen dağınık altın sabitlerinin tek renk sistemine bağlanmaması. |
| **P1** | `DEF-10` | `halo.png` renk bozulması & çıplak dünya etiketleri | `assets/props/halo.png`, `scripts/world/interact_glow.gd:11-15,240,314`, `scenes/keeper/keeper.tscn:29-30` | `halo.png` ön-boyalı kırmızı (`#A13C4C`) → `&"normal"` paslı turuncu, `&"memory"` neon macenta; zeminsiz beyaz `InteractNameLabel` ve `HintLabel` karakter saç/gövdesini keser ve diyalog açıkken kaybolmaz. | **4/4 mutabık** (`06` diyalogda gizleme eki) | Kırmızı taban doku üzerine çarpımsal renk + arka plan şeritsiz (scrim'siz) yüzen etiket. |
| **P1** | `DEF-11` | 7 Portre tutarsızlığı (alfa-fringe, 3D `X`, düşük kontrast `???`, eski hale) | `assets/portraits/portrait_{shilda*,unknown,x,noroi_sad}.png` | `shilda*`: `10.579–10.983` yarı saydam px + beyaz kesim halesi + eski dikenli taç; `unknown`: `1.37:1` kontrast + 4× mor sis; `x`: yabancı 3D airbrush; `noroi_sad`: `L=54.1%` aşırı gri çöküş. | **4/4 mutabık** (stil Seçenek A/B Karar 3'te) | Farklı dönem/araçlarla ayrı zemin ve ışık kurallarında üretilmiş portre seti. |
| **P1** | `DEF-12` | Durum makinesi & hikâye klibi kusurları (`stagger`, `land`, `soul_cast`, `dash`, `corpse`, `final_sequence`, `flower`, `grieve`, `carry`, `echo`) | `player_controller.gd:254,330,424,560,913`, `soul_slash_wave.gd:30`, `corpse.gd:66,245,566`, `keeper_controller.gd:289,572,1035`, `final_sequence.gd:254,256,365,403` | Stagger sırasında saldırı hitbox'ı donar; `land` `0.12 sn`'de kesilip `11 px` zıplar; `soul_cast` `attack` kopyası + vektör hilal; `dash` çift iz; `body_echo.png` `788` renk & `5 px` havada yüzme; finalde kalıcı `1.35` HDR + `×0.94` kesirli ölçek + `scale:y ×0.78` sahte diz çökme; `flower` tamamen kompozit; `grieve` `11 px` sola kayar; Shilda histerezissiz `flip_h` ve yerinde `walk`. | **4/4 mutabık** (`06`: `air_phase`, `mourn_flower` & veri kaydı korumaları) | Yer tutucu (placeholder) tween'ler, klipten kopuk zamanlayıcılar ve tamamlanmamış hikâye animasyonları. |
| **P1** | `DEF-13` | `20:9` / Diyalog kutusu asa taşması & Aynalar kontur kaybı | `scenes/ui/hud.tscn`, `assets/characters/keeper_sheet.png`, `docs/specs/refs/staging/shilda_astra/` | Diyalog kutusu altı `y = 194`, zemin `y = 288` → `cell y = 22..31` asa tepesi ekranda `y = 187..196` olarak **8 satıra kadar kutunun arkasında kesilir**. Aynalar Salonu kristalleri (`#C8B8D8`) Shilda'nın `#E8E4EC` saçını yutar. | **4/4 mutabık** (`06` ölçümüyle kritikleşti) | Asa üst sınırının canlı diyalog paneli alt kenarıyla (`y = 194`) hiç sınanmamış olması. |
| **P2** | `DEF-14` | HDR `>1.0` `modulate`, kesirli squash, sci-fi cyan kalkan & dağınık VFX | `keeper_controller.gd:125,184,274,889,927,1049,1073,1142`, `player_controller.gd:438,527,651,900`, `hud.tscn:313` | GL Compatibility'de `r=1.8` / `1.4` kırpılması; `DefensiveShield` cyan (`H=210°`); ham vektör `Line2D` sargı; neon mor afterimage; görünmez `1.75 sn` i-frame; `Continue` `texture_filter=5`; `run/00` `1 px` topuk yüzmesi; `animations.json` belge kayması. | **4/4 mutabık** | Tek ortak karakter shader'ı (`character_fx.gdshader`) ve merkezi VFX palet sabitlerinin olmaması. |

---

## 2. Renk & Baloncuk Uyum Sistemi (Kesin Çözüm Şartnamesi)

Bu bölüm doğrudan *"karakterlerin baloncuklarla fln renkleri uyumsuz"* sorununu **kanonik paleti bozmadan** ve **oynanış kontrastını düşürmeden** çözer.

### 2.1. Kanonik Palet (Dokunulmaz) + Eklemeli UI/Diyalog Token Tablosu

`data/meta/palette.json` içindeki **7 kanon token birebir korunur** (`scripts/autoload/palette.gd:4-10` değişmez). Yeni UI, diyalog ve odak rolleri **eklemeli (additive)** token olarak `scripts/autoload/palette.gd` içine eklenir:

| Kategori | Token (`Palette.*`) | Hex | RGB (0–1) | Kullanım Rolü | `#221B27` (`VOID`) Üstü Kontrast *(Doğrulanmış)* |
|---|---|---|---|---|---:|
| **Kanonik (SABİT)** | `VOID` | `#221B27` | `(0.133, 0.106, 0.153)` | Ana zemin, modal tabanı, **sprite 1 px ana dış konturu** | `1.00:1` |
| **Kanonik (SABİT)** | `DEEP_STONE` | `#322A39` | `(0.196, 0.165, 0.224)` | İkincil panel dolgu, koyu taş/kumaş orta tonu | `1.29:1` |
| **Kanonik (SABİT)** | `STONE` | `#493F51` | `(0.286, 0.247, 0.318)` | Pasif kenarlık, koyu zeminde bot/etek kısa ışık konturu | `1.95:1` |
| **Kanonik (SABİT)** | `PALE_LILAC` | `#AB98A9` | `(0.671, 0.596, 0.663)` | Soğuk gümüş-lila süs, pasif hover, `DefensiveShield` | `6.14:1` |
| **Kanonik (SABİT)** | `IVORY` | `#E1D3D1` | `(0.882, 0.827, 0.820)` | Ana gövde metni, yüksek okunurluk | `11.35:1` |
| **Kanonik (SABİT)** | `CRIMSON` | `#7E2D3A` | `(0.494, 0.176, 0.227)` | Ana gotik kızıl, lanet çubuğu, mühür | `1.95:1` |
| **Kanonik (SABİT)** | `DARK_RED` | `#521D29` | `(0.322, 0.114, 0.161)` | Seçili satır (`Chosen`), basılı buton tabanı | `1.29:1` |
| **Yeni UI / Diyalog** | `PORTRAIT_BG` | `#16111E` | `(0.086, 0.067, 0.118)` | Tüm portrelerin ortak opak stüdyo zemini + scrim baz | — |
| **Yeni UI / Diyalog** | `ROSE_BRONZE` | `#D4B4A6` | `(0.831, 0.706, 0.651)` | Diyalog/madalyon sıcak metal vurgusu, dash barı, başlık detayı | **`8.67:1`** |
| **Yeni UI / Diyalog** | `ROSE_BRONZE_DIM` | `#9E7F78` | `(0.620, 0.498, 0.471)` | `RoomHeader` üst & alt birleşik çizgileri, eskitilmiş metal | **`4.59:1`** |
| **Yeni UI / Diyalog** | `SPECTRAL_SLATE` | `#9EB0C9` | `(0.620, 0.690, 0.788)` | Noroi ruh/anı/gölge atılması soğuk vurgusu (`SHIELD_BLUE` yerine) | **`7.58:1`** |
| **Yeni UI / Diyalog** | `CRIMSON_BRIGHT` | `#D95B6E` | `(0.851, 0.357, 0.431)` | `RoomHeader` rozetleri, lanetli etkileşim halesi, tehlike vurgusu | **`4.30:1`** |
| **Yeni UI / Diyalog** | `SOLVED_SAGE` | `#8FB59B` | `(0.561, 0.710, 0.608)` | Çözülmüş bulmaca vurgusu (neon yeşil yerine) | `7.38:1` |
| **Yeni Oynanış Odak** | `ATTENTION` | `#FFD180` | `(1.000, 0.820, 0.500)` | Yüksek kroma gerektiren **yalnız oynanış/sistem odakları** (eski `GOLD` değeri korunur; diyalog/madalyona sızmaz) | **`11.71:1`** |

> **Kontrast Notu (`05` & `06` düzeltmesi):** `ROSE_BRONZE` (`#D4B4A6`) ile `IVORY` (`#E1D3D1`) arasındaki kontrast yalnızca **`~1.33:1`**'dir (düşük kroma farkı). Bu yüzden `TargetChip` ve seçili satırlarda yalnız `1 px` `ROSE_BRONZE` kenarlık yanına `IVORY` yazı konmaz; aşağıdaki açık çağrı-noktası kuralı uygulanır.

### 2.2. `Palette.GOLD` / `GOLD_DIM` Çağrı-Noktası Bazlı Göç Matrisi (Küresel Alias YOK)

6 oyun-içi betikteki tüm 33 `GOLD` referansı ve `interact_glow.gd:12` sabiti tek tek sınıflandırılır:

| Dosya & Satır | Mevcut Kullanım | Yeni Token / Kural | Gerekçe |
|---|---|---|---|
| `scripts/ui/portrait_medallion.gd:55` | Madalyon iç halka (`GOLD_DIM`) | **KALDIR** → `SPEAKER_PALETTE[id].inner_ring` | Sarı halka portre/baloncukla `ΔE = 54.2` çatışıyor. |
| `scenes/ui/hud.tscn:50,63,74,87,101` | `RoomHeader` üst sarı / alt lila + rozetler | `LineTop` & `LineBottom` = `ROSE_BRONZE_DIM` (`0.78` alfa); `RosetteL/R` = `CRIMSON_BRIGHT` (`0.90` alfa); `Label` = `IVORY` | Aynı 32 px başlıkta iki ayrı metal dili biter. |
| `scripts/ui/hud_controller.gd:1273,1739,1890` | `GOLD * 1.75 / 1.9` aşırı parlak flash'lar | `Color(1.22, 1.12, 1.15, 1.0)` (tavan kontrollü fildişi-gül nabız) | GL Compat sarı kanal patlamasını durdurur. |
| `scripts/ui/hud_controller.gd:244,555,1326,1452,1647` | `seal_digits`, seçili diyalog şıkkı, `_helper_label`, `_trial_timer`, `InteractChooser` | `Chosen` satırı: `DARK_RED` (`#521D29`) dolgu + `#C98B96` 1 px kenarlık + `IVORY` (`#E1D3D1`) metin; `seal_digits` / `timer`: `ROSE_BRONZE` (`#D4B4A6`) | Sarı-bordo çatışması biter; metin/zemin kontrastı yüksek kalır. |
| `themes/torimon_ui.tres:120` + `hud_controller.gd:1714` | `TargetChip` (karanlık odada aktif etkileşim hedefi) | **`VOID` (`#221B27`, `0.94` alfa) dolgu + `2 px` `CRIMSON_BRIGHT` (`#D95B6E`) veya `ROSE_BRONZE` (`#D4B4A6`) kalın çerçeve + `IVORY` metin** *(alternatif: `ROSE_BRONZE` dolgu üstünde `VOID` metin — Lab karanlık modda A/B doğrulanır)* | `ROSE_BRONZE`/`IVORY` (`1.33:1`) bitişik erimesini önler; karanlık odada hedef net ayrışır. |
| `scripts/ui/hud_touch_button.gd:79` | Mobil dash bekleme çubuğu | `Palette.ROSE_BRONZE` | Mobilde sarı şerit yerine gövdeyle uyumlu metal. |
| `scripts/world/interact_glow.gd:12` | Const literal `&"normal": Color(1.0, 0.82, 0.5)` | `COLORS` açıkça güncellenir: `&"normal": Color("#D4B4A6")` (`ROSE_BRONZE`), `&"memory": Color("#9EB0C9")` (`SPECTRAL_SLATE`), `&"cursed": Color("#D95B6E")` (`CRIMSON_BRIGHT`) + yorum işareti | Literal olduğu için alias ulaşmaz; nötr beyaz `halo.png` ile gerçek renginde yanar. |
| `scripts/world/dial_puzzle.gd:194` & `:34` | Aktif kadran `modulate` (`:194`) ve akrep pikseli (`:34`) | **`Palette.ATTENTION` (`#FFD180`) KORUNUR** *(veya Lab karanlık modunda doğrulanmış yüksek kromalı odak rengi)* | Çarpımsal `ROSE_BRONZE` beyaz kadranı sönük beje karartıp bulmaca okunurluğunu kırar (`05` bulgusu). |
| `scripts/ui/title_screen.gd:249,377,380,452` | Güncelle düğmesi (`:249`), `BÖLÜM I SONU ✓` (`:377`), oda kartı (`:380`), sıcak toz (`:452`) | `:249` Güncelle düğmesi → **`Palette.ATTENTION`** (yüksek görünürlük); `:377` & `:380` → `ROSE_BRONZE` (başlık kartı karanlık moodboard'da doğrulanır); `:452` sıcak toz → `ROSE_BRONZE_DIM` (`0.35–0.70` alfa) | İşlevsel dikkat (update CTA) ile atmosferik gotik metin ayrıştırılır. |

### 2.3. Konuşmacı Bazlı Diyalog Baloncuğu ("Baloncuk") ve Madalyon Şartnamesi (5 Kimlik + Duygu Alt-Tonları)

`scripts/ui/hud_controller.gd:206-237` içindeki `_skin_for()` ve `_apply_dialogue_skin()`, `dialogue_portraits.gd:25` **`PortraitsLib.key_for(speaker, sad, stern)`** ile **tek kaynaktan** beslenir. `2.191` renkli mevcut AI-gürültülü 3 doku emekliye ayrılır; yerine **`≤ 12` temiz kuantize renkli, düz tek-ton iç dolgulu, `1×` gerçek piksel-art** 5 konuşmacı şablonu (veya tek gri-tonlama + 5 renk LUT'lu 9-slice şablon) konur:

| Kimlik (`key_for`) | Baloncuk Dolgu (Temiz Tek Ton) | Dış / İç Kenarlık | Köşe Motifi *(Kimlik İpucu)* | Konuşmacı Adı (`dialogue_speaker`) | Gövde Metni (`dialogue_text`) | Devam İşareti (`dialogue_continue`) | Madalyon Çerçevesi (Dış / İç / Zemin) |
|---|---|---|---|---|---|---|---|
| **Noroi** (`&"noroi"`) | `#191522` | `#75849E` / `#3B4354` | `#B8C5D9` soğuk çelik haç + `2 px` `#C8324A` lanet noktası | **`#C8D4E3`** *(Ash Steel — `11.93:1`)* | `#EAE2E4` (`14.08:1`) | `#9EB0C9` | `#8E9EB8` / `#495469` / `#16111E` |
| **Shilda** (`&"shilda"`) | `#20151E` | `#A45063` / `#522332` | `#D4B4A6` gül-gümüş köşe + `#C9465C` zambak yakutu | **`#E8B4BE`** *(Rose Ivory — `9.86:1`)* | `#EAE2E4` (`13.89:1`) | `#D95B6E` | `#C9A4AD` / `#7E2D3A` / `#16111E` |
| **`???`** (`&"shilda_unknown"`) | `#1A1424` | `#7A6791` / `#3D314F` | `#A593BA` soluk lila düğüm *(kızıl taş YOK — gizli kimliği ele vermez!)* | **`#C5B2D6`** *(Veiled Lilac — `9.16:1`)* | `#E2D9E6` (`13.02:1`) | `#A593BA` | `#9581AD` / `#4D3F61` / `#16111E` |
| **`X` / `X?`** (`&"x_unknown"`) | `#15171E` | `#626D7A` / `#333A42` | `#8F9AA6` soğuk arşiv demiri *(Shilda & Anlatıcı'dan tamamen ayrı)* | **`#A8B5C2`** *(Cold Iron — `8.57:1`)* | `#D8DEE3` (`12.56:1`) | `#8F9AA6` | `#7C8894` / `#3A414A` / `#16111E` |
| **Anlatıcı** (`""`, `Sistem`, `Kayıt`) | `#19141F` | `#6E627A` / `#362E40` | Yalın `#9A8DA6` taş köşe (süssüz) | *(gizli)* | `#E1D3D1` *(ortalı `IVORY`)* | `#9A8DA6` | *(portre yok)* |

- **Duygu Alt-Tonları (Sıfır Shader RGB Çarpmasıyla):**
  - `noroi_sad` / fısıltı: Kenarlık `#75849E → #5E6B82`, ad `#B0BECE`; portre **`tint = Vector3.ONE`**.
  - `shilda_stern`: İç madalyon ve köşe yakutu `#7E2D3A → #C9465C`.
  - `shilda_sad`: Kenarlık `#A45063 → #875567`, ad `#D8B8C2`.
- **`Dialogue/Continue` Düzeltmesi (`scenes/ui/hud.tscn:313`):** Sahnedeki `texture_filter = 5` → `0` (`TEXTURE_FILTER_NEAREST`).

### 2.4. Portre Madalyonu Geometrisi & Sıfır-Tint Shader Şartnamesi

`portrait_medallion.gd:24-36` içindeki `68×68` kutu + `4 px` iç boşluk = **`60×60` iç açıklık** (`180×180` fiziksel px @ `1920×1080`). Her iki stil seçeneğinde de ortak zorunlu kurallar:
1. **Yıkıcı Shader Tint Kaldırılır:** `Vector3(0.9, 0.94, 1.05)` ve `Vector3(1.05, 0.94, 0.9)` silinir; tüm anahtarlarda **`tint = Vector3.ONE`**.
2. **Ortak Opak Zemin:** 7 portrenin tamamı şeffaf kesim yerine opak **`#16111E` (`PORTRAIT_BG`)** zemine oturur (Shilda'nın `10.579–10.983` yarı-saydam alfa-fringe pikseli ve `shilda_unknown` için `portrait_medallion.gd:51-53`'teki 4× bulanık lila daire hack'i tamamen kaldırılır).
3. **Eşit Göz Hizası & Kimlik Doğruluğu:** Göz hattı `%46–50` dikey bandında sabit; `portrait_shilda*` eski dikenli tacı kaldırıp kanon kızıl zambağı taşır; `portrait_noroi_sad` normal portreyle aynı parlaklık (`L ≈ 65%`) korur; `portrait_unknown` `#241C30` siluet + `1–2 px` `#A593BA` rim ışığıyla **`6.40:1`** kontrast verir; `portrait_x` 3D airbrush yerine ortak 2D/piksel stilde yeniden çizilir.

**İki Stil Uygulama Yolu (Kullanıcı Kararı 3'e Bağlı):**
- **Seçenek A (Piksel-Art Portre — `Opus` & `Neon`):**
  - Kaynak boyut **tam `60×60`** (veya madalyon `72×72` büyütülüp `64×64` açıklık + `ui_header_portrait_audit.gd` doğrulaması).
  - `rect.texture_filter = TEXTURE_FILTER_NEAREST`; `dialogue_portraits.gd:55` içindeki `img.generate_mipmaps()` **kaldırılır**.
  - Shader tamamen **texel-kilitli** olur: `vec2 uv = (floor(UV * 60.0) + 0.5) / 60.0;`, kenar maskesi `step()` (sıfır `smoothstep` yarı-saydamlık), **`vignette = 0.0`**, antialias'lı `draw_arc(..., true)` yerine pahlı `1×` piksel çerçeve dokusu.
- **Seçenek B (Tasarım Panosuna Sadık Temiz 2D Portre — `Astra`):**
  - Kaynak `384×384` (veya `256×256`, `dialogue_portraits.gd:44` yorumu güncel tutulur), `LINEAR_WITH_MIPMAPS` yalnız portre `TextureRect`'inde kalır.
  - `tint = Vector3.ONE`, `vignette ≤ 0.15`, `GOLD_DIM` iç halka kaldırılır; diyalog kutusu kaba piksel AI şablon yerine tasarım panolarındaki **ince gotik telkâri çerçeveye** geçirilir.

### 2.5. Dünya Etkileşimleri, `HintLabel` ve `20:9` Mobil Okunabilirlik

- **Nötr `assets/props/halo.png`:** Ön-boyalı kırmızı (`#A13C4C`) doku saf beyaz (`#FFFFFF`) radyal alfaya çevrilir; `interact_glow.gd:12-14` renkleri (`ROSE_BRONZE`, `SPECTRAL_SLATE`, `CRIMSON_BRIGHT`) paslı turuncu / neon macenta bozulması olmadan gerçek renginde yanar.
- **Scrim Pill & Diyalogda Otomatik Gizleme:** `InteractNameLabel` (`interact_glow.gd:234-250`) ve `HintLabel` (`keeper_controller.gd:111`, `keeper.tscn:29-30` `font_size = 14`) altına `Color("#19141F", 0.84)` dolgu + `1 px` tür rengi kenarlıklı `StyleBoxFlat` pil eklenir; metin `Palette.IVORY` olur. **Diyalog açıldığı anda tüm dünya etkileşim etiketleri gizlenir** (`06` bulgusu: etiketler karakter gövdesini kesmez).
- **`20:9` Mobil (`800×360` mantıksal / `2400×1080` fiziksel) ve Diyalog Açıklığı:** Diyalog panelinin alt kenarı (`y = 194`) ile zemin (`y = 288`) arasında Shilda'nın asa tepesi ve `talk` hareketi için **en az `2 px` temiz boşluk** garanti edilir (asa tepesi `cell y = 30..33` ve/veya panel altı `≥ 5 px` yukarı alınır).
- **Sprite Palet Tavanı ve Kontur:** Kare başına **`≤ 24`**, sheet başına **`≤ 28`** renk (hedef `16–20`, `character_palettes.json` karşısında `ΔE = 0.0`). Ana dış kontur **`#221B27` (`VOID`)**; Aynalar Salonu ve koyu zeminlerde ışık alan kısa bot/etek kenarlarında **`#493F51` (`STONE`)** destek pikselleri. Noroi sağ göz irisi **`#C8324A`** (soluk `#E0C9CC` ten üstünde **`3.34:1`** kontrast — `#D94A5E`/`#C7A9AD`'deki `1.91:1` yerine!).

---

## 3. Aşamalı Kurtarma & Test Yol Haritası (Stage 0 → Stage 4)

> **Bağlayıcı İlke:** *Master tek kare Test Lab'da (6 bölge + karanlık mod + diyalog + `20:9`) insan onayı almadan çoklu animasyon üretimine `1` kredi bile harcanmaz.*

### Stage 0 — Test Lab, Otomatik Linter & P0 Kod Zamanlama Düzeltmeleri (**`0` Kredi · Hemen Başlar**)

Hiçbir sanat kredisi beklemeden oyunun en büyük algılanan kalite açığını kapatan saf mühendislik ve altyapı fazı:

1. **Minimal-İlk Karakter Test Laboratuvarı (`scenes/dev/character_lab.tscn` + `scripts/dev/character_lab.gd`):**
   - `640×360` (`1×`) tam sayı zoom (`1×/2×/4×/8×`); **`LabCamera` `1×` merkez noktası `(320, 180)`** (`06` düzeltmesi: `(320, 232)` zemini `y=236`'ya kaydırıp diyalog örtüşmesini yanlış ölçüyordu; `(320, 180)` gerçek oda çerçevesini korur).
   - 6 bölge arka planı (`awakening`, `decay`, `library`, `experiment`, `mirrors`, `core`), karanlık oda (`CanvasModulate(0.16, 0.13, 0.2)` + `PointLight2D`), Shilda siluet modu, gerçek `scenes/ui/hud.tscn` diyalog/portre değiştirici (`Noroi`, `Shilda`, `???`, `X`, `Anlatıcı`), `20:9` (`800×360`) görünüm geçişi, `assets/`'e dokunmadan bellek-içi A/B `staging/` hot-swapper (`[Tab]` / `[Shift+Tab]`), `y=288` zemin + `74/89 px` cetvel + hitbox + onion-skin + slop ısı haritası.
   - Gerçek kontrolcü doğrulaması (`set_human_form(true)` + fizik kareleri) ve headless/Xvfb otomatik matris + GIF dışa aktarıcı.
2. **Otomatik Slop Linter (`scripts/dev/character_slop_linter.py` + `data/meta/character_palettes.json`):**
   - 9 sert kapı (`Gate A`): `G1-ALPHA` (`semi == 0`), `G2-COLORS` (`≤24/kare`, `≤28/sheet`), `G3-DELTAE` (`0.0` kilitli palete göre), `G4-NEON` (`≤0.015`), `G5-STRAY` (`0` izinli parçacık dışı kopuk bileşen — 8-komşuluk), `G6-ORPHAN` (`0` dış 1px yetim, iç benek `≤0.020`), `G7-FEET` (**ayak/etek maskesi** üzerinden `Noroi == 91`, `Shilda == 122` — asa ucunu ayak sanmaz!), `G8-SCALE` (`K1` kafatası→çene ölçümü + diyalog-güvenli asa tepesi + `width ≤ 92 px`), `G9-CANON` (`torso_median_x` titremesi `≤ 1.0 px` + yöne ve açık göze göre iris maskesi + `crown_y` üstünde asa dışı `0` opak piksel).
3. **P0 Kod Zamanlama, Ayak-Kayması, Dövüş Senkronu & Ceset/Final Düzeltmeleri:**
   - **`scripts/player/player_controller.gd`:**
     - Saldırı aktif penceresini kare-tabanlı **fizik-adımı aralık kontrolüyle** kilitle (salt `frame_changed` + `set_deferred` dar pencere kaçırabilir); `f0` anlık `monitoring = true` kaldır; kombo giriş tamponu (`CANCEL_FRAME`) + yalnız başlayan vuruşa bir kez lanet yazımı; `receive_hazard_hit` sersemlemede saldırı durumunu ve `attack_area.monitoring`'i sıfırla; `2.0 sn` i-frame için opak palet-flaş göstergesi.
     - **`SPEED = 175 px/s` sabit kalır.** `run` ayak kayması görsel `speed_scale = clampf(absf(velocity.x) / (STRIDE_PX[anim] * base_fps), 0.25, 1.6)` ile anında `1.44×`'e senkronlanır.
     - `land` (`air_phase`): `absf(velocity.x) > 40.0` iken doğrudan `run` `f0` temas karesine geç (yatay ivmeyi düşürme!); durgun inişte tüm `land` klibini oynat (`11 px` zıplama biter).
     - `soul_cast`: dalga çıkışı salım karesine bağlanır; havada aksiyon pozu `jump/fall`'u bastırır.
     - Echo iz kaydı `[x, y, anim, flip_h, frame, speed_scale]` alanlarını taşır; `corpse.gd:603` tekrar eden saldırıları ve `speed_scale`'i uygular.
   - **`scripts/keeper/keeper_controller.gd`:**
     - **`CLAW_RANGE = 64 px` sabit kalır.** Pençe hazırlığı `attack` klibiyle başlar (`0.45 sn` hazırlık → görünür temas karesi senkronu); `_hit_player()` `f0`'dan kaldırılıp aktif kare + yön + menzil kontrolüne taşınır; `FLIP_DEADZONE = 12.0` ve saldırı boyunca `_facing_locked = true`.
     - `charge`: `charge_windup`'ta `dash` `f2` çömelme tutulur; hareket sırasında `f3–f4` döngülenir; dik `f5` yalnız duruşta / duvar çarpışmasında oynar (mevcut 10 klip sözleşmesi bozulmaz).
     - Savaş `walk` yalnız gerçekten yürürken (`absf(dx) > CLAW_RANGE * 1.4`) oynar, aksi hâlde `observe`; `speed_scale` hıza ölçeklenir.
   - **`scripts/world/corpse.gd` & `scripts/story/final_sequence.gd`:**
     - `body_echo.png` `5 px` yüzme düzeltmesi (`offset = Vector2(0, -15)`, sanat birleşiminden sonra veriden türetilir); `record_corpse_at` zamanlaması korunup yalnız görsel görünürlük `death` son karesiyle hizalanır.
     - `final_sequence.gd`: kalıcı `1.35` HDR `modulate`, kesirli `scale × 0.94`, `scale:y × 0.78` sahte diz çökme ve X'in çift solması kaldırılır (`hold_pose` veya Karar 5'e göre `kneel` ile değişir).
   - **Sanat-Bağımlı Sabitlerin Parametreleştirilmesi (`05` K8):** `STRIDE_PX`, `CARRY_OFFSET`, `body_echo` ofseti, `soul_slash_wave` çıkış yüksekliği ve saldırı erimi veri dosyasına (`data/meta/animations.json` / karakter yapılandırması) bağlanır.
   - **Test Senkronu (`06`):** `scripts/dev/m1_stress_audit.gd:211` (eski `80 ms` isabet beklentisi) yeni temas penceresiyle birlikte güncellenir; temas öncesi `0`, temas sonrası `1`, arkada/üstte `0` isabet ve `keeper` `dy=0` (`42/50/60/64/65 px`) + arka yön kontrolleri eklenir.

### Stage 1 — Diyalog Baloncukları, Madalyon & HUD Renk Uyumu (**`0` Kredi · Stage 0 ile Paralel**)

Kullanıcı şikâyetinin (*"karakterlerin baloncuklarla fln renkleri uyumsuz"*) tamamını sıfır krediyle çözen ve Test Lab'da kanıtlanan faz:

1. `scripts/autoload/palette.gd` içine §2.1 eklemeli token'lar + `SPEAKER_PALETTE` sözlüğü eklenir (**7 kanon token ve `data/meta/palette.json` değişmez**).
2. §2.2 çağrı-noktası matrisi uygulanır (`RoomHeader`, `TargetChip`, `InteractChooser`, `Chosen`, `hud_touch_button.gd`, `dial_puzzle.gd` & `title_screen.gd` `ATTENTION` ayrımı, `interact_glow.gd:12` literal güncellemesi).
3. `assets/trr_refresh/dialogue/` içindeki 3 gürültülü AI doku yerine §2.3'teki 5 temiz konuşmacı baloncuğu (`≤12` renk) + `hud_controller.gd:206-237` birleşik `key_for(speaker, sad, stern)` bağlaması yapılır.
4. `portrait_medallion.gd`: `tint = Vector3.ONE`, `GOLD_DIM` halka & 4× lila bulanık daire kaldırılır, konuşmacıya bağlı çerçeve + Karar 3'e uygun shader (Seçenek A texel-kilitli `60×60` / `64×64` veya Seçenek B ince telkâri) kurulur.
5. `assets/props/halo.png` nötr beyaz yapılır; `InteractNameLabel` ve `HintLabel` altına `Color("#19141F", 0.84)` scrim pil eklenir ve diyalog açılınca gizlenir.
6. `keeper_controller.gd` (`DefensiveShield` → `PALE_LILAC`, siluet `0.22/0.17/0.28`, `Bandage` piksel uyumu, HDR flaş tavanı `≤1.32`) ve `player_controller.gd` (`SPECTRAL_SLATE` afterimage, `IVORY`/`CRIMSON_BRIGHT` kıvılcım) temizlenir.
7. **Çıkış Kapısı:** Test Lab'da 6 bölge × (Normal + Karanlık Mod) × 5 konuşmacı + `20:9` (`2400×1080`) ekran görüntüsü matrisi + `ui_header_portrait_audit.gd` `failures = 0`.

### Stage 2 — Kullanıcı Onay Kapısı: Tekil Master Kareler (**`≤ 3` Kredi · Durdurucu Kapı**)

1. **Shilda Master Karesi (`staging/shilda/observe_00.png`):**
   - `104×128` hücre, `feet_row = 122`, dikey beden `89 ± 2 px` (`crown_y ≈ 34`), **sprite'a gömülü hale YOK**, tasarım panosuna sadık siyah-bordo-lila katmanlı gotik elbise, içi bordo çan kol, yere inen iki gümüş saç tutamı, şakakta `10×11 px` net kırmızı örümcek zambağı, gövdeye dikey açık halkalı/haçlı tören asası (diyalog kutusu `y = 194` ile `≥ 2 px` boşluklu), `≤ 24` kanon renk (`#221B27` kontur).
   - **A/B Kafa Testi:** Test Lab'da Noroi'nin yanında `1×` (`640×360`), `4×` ve `20:9` (`800×360` / `2400×1080`) üzerinde **`17 px` vs `18–19 px`** (kafatası→çene, `K1`) iki aday yan yana kıyaslanır.
   - `human_idle[0]` için ayrı gevşek omuz/el pozu hazırlanır (asla silgi türevi değil!).
2. **Noroi Adayı (Karar 1'e göre):**
   - **Karar 1 = A** ise: `0` krediyle `noroi_motion` kareleri `≤ 24` kanon renge kuantize edilir + kare kare `#C8324A` sağ iris ve `#221B27` kontur kontrolü + `idle` alt-gövde piksel kilidi yapılır (`1–2 saat` doğrulama). (Karar 1 = A0 ise Noroi'ye bu tur dokunulmaz.)
   - **Karar 1 = B** ise: Noroi `idle[0]` (`74 px`, `17×16 px` baş, Normal koyu pelerin + bordo atkı) Master adayı hazırlanıp Shilda ile aynı Test Lab karesinde onaylanır.
3. **Gate A (`character_slop_linter.py` 9/9 PASS) + Gate B (Kullanıcı Açık Onayı):** Bu iki onay alınmadan Stage 3'e geçilmez.

### Stage 3 — Dalgalar Halinde Animasyon Üretimi & Ortak Shader (**`~24–26` Kredi · `3–4` Günlük Dalga**)

Ücretsiz PixelLab deneme hesabı (`20` başlangıç + gecelik `+5`, tavan `20`, `concurrency = 1`) kısıtına tam uyumlu, **dalga başına `≤ 8` kredi tavanlı** (tavan aşılırsa dur ve kullanıcıya sor) ve **anti-kukla (`H1–H5`)** kurallı üretim:

- **Sıkı Anti-Kukla Kuralları (`H1–H5`):**
  - Alt-parça (sub-part) kaydırma **YALNIZCA** sabit duruşlarda saç ucu, kurdele, etek ucu ve `1 px` nefes hareketinde kullanılır (asa sapı zeminde yüzmez, çan kol kıvrımı donmaz).
  - Ağırlık aktarımı olan dinamik klipler (`walk`, `attack`, `dash`, `grieve`, `flower`) **asla** alt-parça kaydırmayla yapılmaz; her klip için gerçek anahtar pozlar çizilir.
  - İki AI anahtar pozu arasında **en fazla `1` sentezlenmiş ara kare**; göz, parmak–sap teması, saç–etek boşluğu ve konturlar elle bitirilir.
  - `walk` için **aynalama (mirror) YASAK** (Shilda asimetrik: asa tek elde, kırmızı göz tek tarafta).
  - `keeper.tres` kare sayıları, FPS ve döngü bayrakları korunur (`keeper_anim_audit.gd` sıfır kırılma).

| Dalga | Kapsam | Yöntem | Kredi Tavanı | Kabul Kapısı |
|---|---|---|---:|---|
| **D1 (Wave 0)** | Shilda `observe` (8f), `human_idle` (8f), `talk` (6f), `disappear` (5f) + **Ortak Shader'lar** (`character_fx.gdshader`, `veil_dissolve.gdshader`) | Onaylı Master karelerden ince nefes/saç/etek alt-parça döngüsü (`0` kaynama) + `disappear` için elle/deterministik 5 kare (`≤ 0.70 sn`) & kalan-tarafta kenar bantlı (`progress <= t < progress + 0.05`) Bayer dither-dissolve shader'ı (hale parçalama yok, oda değişiminde sıfırlanır) + tüm HDR `modulate` & kesirli squash'ı kaldıran `character_fx.gdshader`. | **`0` kredi** | `Gate A` + Lab GIF (`8→1` dikişsiz) + `keeper_anim_audit` |
| **D2 (Wave 1)** | Shilda `walk` (8f — **4 asimetrik anahtar**, mirror yok) + `warn` (6f — 2 anahtar) | PixelLab anahtar poz + max 1 ara kare + el rötuşu + etek altı `1–2 px` adım teması. | **`≤ 8` kredi** | `Gate A` + `G7` ayak kayması `0` + Lab GIF |
| **D3 (Wave 2)** | Shilda `attack` (8f — 4 anahtar + ayrı görsel pençe yayı VFX) + `dash` (6f — 2 anahtar, gövde `≤ 88 px`) | PixelLab anahtar poz + el rötuşu; `CLAW_RANGE = 64 px` görsel yayla eşleşir; `dash` çömelme/hamle/fren net ayrılır. | **`≤ 8` kredi** | `Gate A` + dövüş temas testi + Lab GIF |
| **D4 (Wave 3)** | Shilda `grieve` (8f — 3 anahtar, diz `x = 52` sabit) + `flower` (6f — 3 anahtar, **kendi atlas satırı**, `grieve`'e bağlanır) | PixelLab anahtar poz + el rötuşu; elde görünen kurumuş çiçek yere devredilir (`mourn_flower` ≠ bulmaca `has_flower`). | **`≤ 8` kredi** | `Gate A` + `flower < 1.10s → grieve` + Lab GIF |
| **Portre & Noroi Dalgası** *(Karar 1 & 3'e bağlı)* | 7 tutarlı portre (Seçenek A `60×60`/`64×64` veya Seçenek B 2D) + Karar 1=B seçilirse Noroi klipleri (`run`, `attack`, `soul_cast` + piksel hilal, `push`, `carry_*`, `death=body_echo`, opsiyonel `kneel`) | Ayrı kullanıcı onaylı dalga bütçesiyle (`Shilda` toplam tavanı **`26` iş** içine karıştırılmaz). | **Ayrı bütçe** | `Gate A` + `ui_header_portrait_audit` + tam regresyon |

### Stage 4 — Tam Regresyon & Görsel Kanıt Paketi (`assets/` Terfi Kapısı)

`docs/specs/refs/staging/` altındaki hiçbir varlık aşağıdaki **5 doğrulamanın tamamı `0` hatayla** geçmeden `assets/` dizinine terfi edemez:

1. **Tam Otomatik Test Paketi (`TORIMON_TEST=1`, `/tmp/trr_*` izole):**
   - `docs/gelistirme/run_audit.sh --full` (`e2e_runner.gd`, `m1_stress_audit.gd`, `soul_e2e_audit.gd`, `final_sequence_audit.gd`, `phase3_rooms_audit.gd`, `traversal_bot_audit.gd`, `puzzle_traversal_audit.gd`).
2. **Tema, Kanon & Piksel Kapıları:**
   - `scripts/dev/character_slop_linter.py` (`Gate G1..G9` tümü `PASS`: `semi = 0`, `≤ 24/28` renk, `ΔE = 0`, `neon ≤ 0.015`, `stray = 0`, `feet_row = 91/122`, `K1` baş oranı PASS).
   - `scripts/dev/thematic_canon_audit.gd` (`failures = 0`; `ENEMY_LORE_ART_BIBLE.md` içindeki 14 zorunlu dizge korunur, Shilda törensel asa istisnası eklenir; Noroi `semi/neon/color` kontrolü etkinleştirilir).
3. **Shilda Durum Makinesi & Final Doğrulaması:**
   - `scripts/dev/keeper_anim_audit.gd` (`FAILURES = 0`; `warn < 0.85s`, `flower < 1.10s → grieve`, `disappear < 0.75s`, `human_idle` kalıcılığı ve `final_sequence_audit.gd`'de gerçek görünür `human_idle` karesi).
4. **Oda Ayak Hizası & Mobil Portre Sığma Denetimi:**
   - `scripts/dev/ui_header_portrait_audit.gd` (`failures = 0`; 37+ odada `absf(feet_world - floor_top) <= 2.0` + `640×360`, `1280×720`, `2400×1080` madalyon sığması).
5. **Önce / Sonra Görsel Kanıt & Sanat Eleştirisi:**
   - `scripts/dev/character_slop_capture.gd` + Test Lab `--auto-capture-matrix` çıktıları (6 bölge × ışık/karanlık × 5 konuşmacı + `20:9` + gerçek FPS döngü GIF'leri) ile `before/after` karşılaştırması ve `canon-art-critic` son onayı.

---

## 4. Kullanıcı Onayı Gereken Açık Kararlar (Net Seçenekler + 4 Modelin Oyları)

Aşağıdaki 5 kararda konseyin tüm oyları (çapraz inceleme sonrası revizyonlar dâhil) şeffaf biçimde sunulmuştur. **Stage 0 ve Stage 1 (`0` kredi) tüm seçeneklerden bağımsız olarak hemen başlayabilir; Stage 2–3 için aşağıdaki 5 maddenin yanıtlanması yeterlidir.**

| Karar | Seçenekler | Astra (`01`+`06`) | Neon (`02`+Sentez) | Opus (`03`+`05`) | Carbon (`04`) | Konsey Tavsiyesi |
|---|---|---|---|---|---|---|
| **Karar 1 — Noroi Silüet, Oran & Pelerin** | **A0:** `BRIEF.md` gereği bu tur hiç dokunma (yalnız P0 kod düzeltmesi).<br>**A:** Stilize gövdeyi (`74 px`, `~19–20 px` kafa) koru + **`0` krediyle** palet temizliği (`1153 → ≤24` renk, kare kare `#C8324A` sağ iris & `#221B27` kontur kontrolü) + `idle` boil kilidi + soluk ten düzeltmesi.<br>**B:** Panoya sadık ince-uzun yeniden çizim (`74 px`, `17×16 px` [~16 px] kafa, Normal koyu yırtık pelerin + bordo atkı, ayrı Cursed soluk pelerin + ayrı aura düğümü; tüm 57 kare + 6 sabit yenilenir). | **B** *(Shilda sonrası dalga için)* | **A** *(0 kredi temizlik hemen; B yalnız kullanıcı tam yenileme isterse)* | **A0 / A** *(bu tur BRIEF gereği dokunulmaz; A yalnız kullanıcı onayı + kare kare kontrolle)* | **A** *(0 kredi Faz-1 temizlik hemen; Faz-2 kıyafet sonra)* | **Kısa vadede A** *(3/4 yakın mutabakat: `0` krediyle `1.153` renk çamurunu ve ten/göz sapmasını gidermek Shilda yanındaki kalite uçurumunu anında kapatır; tam yeniden çizim **B** Shilda onayından sonraki ayrı Noroi dalgasına bırakılır).* |
| **Karar 2 — Shilda Formları (Hale vs Asa) & Kafa Boyu** | **Hale — 2a:** Her iki formda da **sprite'a gömülü hale YOK**, açık halkalı/haçlı asa VAR (Koruyucu vs İnsan ayrımı dik duruş/sıkı kavrayış vs gevşek omuz/el ile).<br>**Hale — 2b:** Sprite'ta yine hale YOK, ancak Koruyucu formda Noroi mühürüyle aynı sistemde **sprite dışı ince runtime aura/hale** düğümü ekle.<br>**Kafa Boyu:** `89 ± 2 px` gövdede `K1` (kafatası→çene) protokolüyle Test Lab'da `1×` & `20:9` üzerinde **`17 px` vs `18–19 px`** A/B seçimi. | **2a** + **`18 px`** *(`01`'deki `15 px`'i `06`'da geri çekti)* | **2a veya 2b** *(`02`'deki gömülü haleyi geri çekti)* + **`17–18 px` A/B** | **2a** *(2b yalnız kullanıcı isterse)* + **`17–18 px` (`19` tavan) A/B** | **2a** + **`17–19 px` A/B** | **Sprite'a gömülü hale kesinlikle YOK (`4/4` mutabık).** Varsayılan **2a** (istenirse sonradan 2b runtime aura eklenir). Kafa boyu Stage 2 Test Lab'da **`17 px` vs `18–19 px` A/B** görülerek kilitlenir. |
| **Karar 3 — Diyalog Portre Stili** | **Seçenek A (Piksel-Art):** Tam **`60×60`** (veya `72×72` kutuda `64×64`) kilitli palet piksel-art portre + `TEXTURE_FILTER_NEAREST` + mipmap kapalı + texel-kilitli `step()` shader (`vignette = 0`, `tint = Vector3.ONE`) + piksel çerçeve (sıfır mixel, %100 sprite renk uyumu).<br>**Seçenek B (Yüksek Çöz. 2D):** Tasarım panosuna sadık 7 tutarlı yüksek çözünürlüklü 2D portre (`LINEAR_WITH_MIPMAPS`, opak `#16111E` zemin, `tint = Vector3.ONE`, vinyet `≤ 0.15`) + ince gotik telkâri çerçeve (sarı halka & 4× mor sis yok). | **Seçenek B** *(yakın planda ifade ve pano çekiciliği)* | **Seçenek A** *(`60×60` / `64×64` revizyonuyla sıfır mixel & tam renk köprüsü)* | **Seçenek A** *(koşullu: tam `60×60`, texel-kilitli shader)* | **Tarafsız / Çekimser** *(her ikisi de linter + `20:9` Test Lab kapısından geçmeli)* | **2–1 (+1 tarafsız) hafif ağırlık: Seçenek A (`60×60` tam tamsayı piksel-art).** Ancak ekip tasarım panolarındaki anime illüstrasyon hissini korumak istiyorsa **Seçenek B** de yalnız ince telkâri çerçeve + sıfır tint şartıyla geçerlidir — **doğrudan estetik tercihinize bağlıdır.** |
| **Karar 4 — Üretim Hızı, Bütçe & `BRIEF` Güncellemesi** | **Stage 0 + Stage 1 hemen `0` krediyle başlar (`4/4` mutabık).**<br>**A:** Ücretsiz günlük PixelLab damlası (`20` başlangıç + `+5/gece`, `concurrency = 1`) + hibrit dalgalar (`dalga ≤ 8 kredi`, Shilda toplam tavan **`24–26` iş**, `3–4` takvim günü; D2 sonrası tıkarsa abonelik değerlendirilir). *(Ayrıca `BRIEF.md`'deki `nano3` şerit kararı Tek Master + Hibrit dalgalara güncellenir.)*<br>**B:** Stage 2 Master onayı sonrası ücretli PixelLab aboneliği alınıp Shilda tüm dalgaları tek seferde (`1` günde) üretilir. | **A** *(abonelik bekleme yok; tek poz pilotuyla `BRIEF` onayı)* | **A** *(Stage 0+1 hemen `0` kredi; D2 sonrası hız gerekirse B'ye geçilebilir)* | **A** *(abonelik bekleme reddedildi; `26` tavan + dalga kapısı)* | **A** *(ücretsiz damla + hibrit; revize `24–26` tavan)* | **4/4 Mutabık: Seçenek A.** Stage 0 + Stage 1 bugün `0` krediyle başlar; Stage 2 Master (`≤ 3` kredi) onayından sonra D1 (`0` kredi) + D2–D4 (`≤ 8` kredi/dalga) akar; abonelik yalnız D2 sonunda hız daralması yaşanırsa açılır. |
| **Karar 5 — Klip Kapsamı (`flower` & Final `kneel`)** | **Shilda `flower`:** **`4/4` mutabık — KORUNUYOR** ve kendi atlas satırında yeniden çiziliyor (`6f @ 6 fps = 1.0 sn < 1.10 sn`, elde çiçek → yere devir → `grieve`).<br>**Noroi Final Diz Çökme (`final_sequence.gd:365-371`):**<br>**A:** Kısa vadede düzeltilmiş `land` çömelme karesi (`hold_pose(&"land", 1)`, `0` kredi, `NOROI_ANIMS = 14` sabit) — ayrı `kneel` ilerideki Noroi dalgasında.<br>**B:** Şimdi ayrı `kneel` klibi çizilsin (`NOROI_ANIMS` `14 → 15` + `animations.json` güncellemesi). | **B** *(ayrı `kneel` klibi: ağırlık tek dize oturmalı)* | **A** *(kısa vadede düzeltilmiş `land`, ileride `kneel`)* | **A** *(0 kredi, `BRIEF` uyumlu; `land` önce düzeltilir)* | **A** *(`NOROI_ANIMS` bu tur sabit)* | **`flower`: 4/4 KORUNUR.** **Noroi diz çökme: 3–1 Tavsiye = Seçenek A** (`scale:y × 0.78` sahte sıkıştırması hemen düzeltilmiş `land` pozuyla değiştirilir; Karar 1'de Noroi yeniden çizimi **B** seçilirse `kneel` o dalgaya doğrudan eklenir). |

---

### Hızlı Onay Şablonu (Kullanıcı Yanıtı İçin)

Planı başlatmak için yalnızca şu 5 kodu yanıtlamanız yeterlidir (ör. `1A, 2a + Lab A/B, 3A, 4A, 5A`):

1. **Karar 1 (Noroi):** `A0` (şimdilik dokunma) / `A` (0-kredi `≤24` renk & göz/boil temizliği) / `B` (ince gotik tam yeniden çizim)
2. **Karar 2 (Shilda):** `2a` (tamamen halesiz + asalı) / `2b` (Koruyucu'da ayrı runtime aura) — kafa boyu `17 px` vs `18–19 px` Test Lab'da A/B seçimi
3. **Karar 3 (Portre):** `A` (`60×60` / `64×64` kilitli palet piksel-art) / `B` (temiz yüksek çöz. 2D + ince telkâri çerçeve)
4. **Karar 4 (Üretim & Bütçe):** `A` (Stage 0+1 hemen `0` kredi + ücretsiz PixelLab hibrit dalgalar, tavan `26` iş) / `B` (Master sonrası abonelikle tek seferde)
5. **Karar 5 (Final Noroi Diz Çökme):** `A` (şimdilik düzeltilmiş `land` çömelmesi, `kneel` sonra) / `B` (şimdi ayrı `kneel` klibi)
