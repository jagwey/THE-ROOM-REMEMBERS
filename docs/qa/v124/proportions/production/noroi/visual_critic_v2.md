# Bağımsız Görsel Denetim Raporu v2 — Noroi 2D Animasyonları (15 Klip / 85 Kare)

- **Denetçi Rolü:** Bağımsız Kıdemli 2D Oyun Animatörü (Wave 3B — *Castlevania: SotN* / *Blasphemous* / *Hollow Knight* zanaat çıtası)
- **Hedef:** Noroi (`assets/characters/noroi_motion/`, `229×229` natif → `96×96` mantıksal hücre, `feet_row = 91` / `floor_row = 92`, natif `y = 219`)
- **Ölçüt:** `docs/qa/v124/proportions/2D_ANIMATION_RULES.md` (Bölüm 1–8 tamamı)
- **Doğrudan İncelenen Kanıtlar:**
  - Gerçek Godot 4.7.2 lokomosyon kayıtları: `loop_1280x720_idle_run.mp4` (`20 fps`, `8.0 s`), `loop_640x360_idle_run.gif` (`1×` kare-kare + `3× nearest` büyütme), `foot_alignment_zoom.png`, `still_1280x720_{idle,walk,run}.png`
  - Canlı 18-segment Godot aksiyon kanıtı: `/tmp/trr_noroi_final_capture/all_actions_proof.mp4` (`30 fps`, `14.97 s`, `449` kare — `30 fps` kare şeritlerine çıkarılarak incelendi), `/tmp/trr_noroi_final_capture/noroi_all15_2x.png`
  - İkincil hareket kanıtları: `/tmp/trr_anim_stage/{walk_v2,run_v2,carry_run_v2}.mp4`, `/tmp/trr_anim_stage/w2c_head_sword_proof.png`
  - Doğrudan pişirilmiş `.ctex` ölçümü (`85/85` kare) + salt-okunur `character_slop_linter.py` çıktısı + `data/meta/animations.json` ve `scripts/player/player_controller.gd` parametre çapraz kontrolü

---

## 1. Özet Karar Tablosu (15 Klip + 5 Kritik Geçiş)

### 1.1 Tüm 15 Klip

| # | Klip | Kare / FPS | Alan (vs `idle` / içi) | Zemin (`y=219`) & CoM X | Karar | Kısa Gerekçe |
|---|---|---|---|---|---|---|
| 1 | `idle` | 16f @ 9 fps | referans (`±1.0%`) | `219` (`0.0 px`), ref | **`PASS`** | Ağırbaşlı gotik duruş, nefes salınımı, kusursuz N2 yüz/iris, `0` yarı-alfa, `0` kopuk piksel. |
| 2 | `walk` | 8f @ 10 fps | `+1.0%` (`±2.3%`) | `219` (`0.0 px`), `+0.92 px` | **`PASS (minor)`** | Çok güçlü 8-kare simetrik gotik yürüyüş, canlı pelerin/saç/kılıç sarkacı; minör: bel çantası `f3–f6`'da kayboluyor, natif `229×229` `f4/f5/f7`'de 2–6 px kopuk pelerin ucu, `0.9×` `f5` ahoge ucu `1 px` kopuyor. |
| 3 | `run` | 8f @ 14 fps | `-2.3%` (`±5.8%`) | `219`, `f3/f7=212` (`2.93 px`), `+2.18 px` | **`PASS (minor)`** | Ağır, kanguru zıplamasız gotik koşu (`≤ 3 px` uçuş), `0 px` ayak kayması, canlı pelerin (`78.6%`) & saç (`60.8%`); minör: `2×` yakın çekimde `f2/f3/f6`'da kabza/eldiven kavrayışı hafif gevşek, `0.9×` `f7` ahoge ucu `1 px` kopuyor. |
| 4 | `jump` | 3f @ 12 fps | `-10.0%` (`±0.4%`) | `219→205→188`, `+4.29 px` | **`PASS (minor)`** | Okunur sıçrama yayı ve aşağı-geriye sarkan pelerin; minör: hücre içi `8.8 px` baş / `13 px` ayak yükselişi ve `-10.0%` alan tepe geçişini hafif zıplatıyor. |
| 5 | `fall` | 3f @ 12 fps | **`-15.2%`** (`±6.6%`) | **`192→202→217`** (`10.5 px` içi kayma), `-3.81 px` | **`REDO`** | **3 sert ihlal:** `-15.2%` hacim çöküşü (Kural 4.1), hücre içi `10.5 mantıksal px` dikey düşüş (Kural 4.5), `f1/f2`'de pelerin dik çubuk gövdeye `90°` yatay kanat gibi donuyor. |
| 6 | `land` | 3f @ 12 fps | `-6.7%` (`±7.4%`) | `219` (`0.0 px`), `-1.18 px` | **`PASS (minor)`** | `f2` son karesi `idle`'a yumuşak bağlanıyor; minör (ancak `fall` ile düzeltilmeli): `f0` temas anında diz bükülmeden dimdik duruyor ve pelerin `45°` yukarı sert süpürge gibi dikleşip `f1`'de aniden `-16 px` çöküyor. |
| 7 | `attack` | 6f @ 16 fps | `+5.8%` (`±9.4%`) | `219` (`0.0 px`), `-1.58 px` | **`PASS (minor)`** | Güçlü `f0–f1` hazırlık, çok net `f2` yatay savurma/smear hattı, temiz `f5` dönüş; minör: `f3–f4` ileri saplama kılıç boyu `f0/f5`'e göre kısa, 3-hit kombo tek klibi tekrarlıyor. |
| 8 | `dash` | 3f @ 16 fps | `-7.3%` (`±3.1%`) | `219` (`0.0 px`), `+2.88 px` | **`PASS`** | Yere kilitli alçak atılma, Kural 5.2'ye tam uyan yatay gergin pelerin çizgisi, canlı oyunda art-iz (*afterimage*) ile çok keskin. |
| 9 | `hurt` | 2f @ 10 fps | `-0.1%` (`±3.8%`) | `219` (`0.0 px`), **`-12.2 px`** | **`PASS (minor)`** | Poz, yüz ve hacim temiz; minör: tüm gövde/botlar hücre merkezinden `-12.2 mantıksal px` sola kayık (darbe sonrası `idle`'a dönüşte yatay sıçrama yapar). |
| 10 | `death` | 5f @ 10 fps | `-18.3%` (`±27.4%`) | `219` (`0.0 px`), `-8.8 px` | **`PASS`** | Diz üstü çöküş → öne yığılma → yere serilme (`corpse.tscn` uyumlu) ağır ve tutarlı (hacim/X değişimi yığılma doğası gereği beklenen düzeyde). |
| 11 | `soul_cast` | 4f @ 12 fps | `+20.2%` (VFX) | `219` (`0.0 px`), `+0.3 px` | **`PASS`** | `f1` kızıl kıvılcımları (izinli VFX), `f2` dramatik geri tepmeli pelerin ve hilal patlaması gerçek mermi çıkışıyla tam senkron (`13.40s`). |
| 12 | `interact` | 4f @ 12 fps | `+8.1%` (`±5.8%`) | `219` (`0.0 px`), `+5.1 px` | **`PASS`** | Ağırbaşlı, sakin el uzatma ve dönüş (`14.0s–14.5s`), yüz/kılıç/zemin tamamen sabit. |
| 13 | `push` | 4f @ 8 fps | `+0.3%` (`±2.7%`) | `219` (`0.0 px`), **`+12.72 px`** | **`PASS (minor)`** | İtme silueti güçlü; minör: gövde merkezden `+12.72 px` öne kayık (`12.17s→12.30s` giriş/çıkış pop'u), 4 karede `headY` değişimi `0.00 px` (donuk üst gövde), `PUSH_BOUNDARIES` yerine `STRIDE_PX` kullanılıyor (Kural 3.3 sapması). |
| 14 | `carry_idle` | 8f @ 10 fps | `+5.5%` (`±0.5%`) | `219` (`0.0 px`), `-2.01 px` | **`REDO`** | **Model/yüz ve sahneleme kopması:** Özgün N2 yüzü ve kızıl göz yok (gözsüz gri leke), farklı kostüm (kabarık beyaz kürk omuzluk + sarı göğüs kolyesi), sağ el hâlâ kılıcı aşağı tutuyor — taşıma kolu olmadığı için `05.70s–06.43s`'te ceset havada süzülüyor. |
| 15 | `carry_run` | 8f @ 12 fps | `+6.3%` (`±5.0%`) | `219` (`0.0 px`), `-1.11 px` | **`REDO`** | **5 kritik arıza:** (1) Aynı bozuk gözsüz yüz / yabancı kürk omuzluk / sarı kolye; (2) Kırık 4-kare yalancı döngü (`f0..f3 == f4..f7` dikey faz, `f2/f6` farkı `%32.4`) + tek siyah çubuk kol; (3) **`2.07 çevrim/sn` (`16.6 fps`)** ile boş elle koşmaktan (`1.83 çevrim/sn`) DAHA HIZLI komik ayak çırpması; (4) `CARRY_RUN_BOUNDARIES` **4:1 sarsıntı** (`16 px` vs `4 px`); (5) Kaskatı yatay ceset tahtası. |

### 1.2 Temel Geçişler

| Geçiş | Karar | Görsel & Zaman Damgası Kanıtı |
|---|---|---|
| `idle ↔ walk` | **`PASS`** | `all_actions_proof.mp4` `00.97s–01.03s` (`f030→f031`), `loop_1280x720_idle_run.mp4` `02.2s–02.4s`: CoM X sapması `+0.92 px`, zemin `0.0 px`, sıfır ışınlanma. |
| `walk ↔ run` | **`PASS`** | `all_actions_proof.mp4` `02.07s–02.13s` (`f063→f065`), `loop_1280x720_idle_run.mp4` `03.8s–04.0s`: `RUN_ENTER=125 / RUN_EXIT=95` histerezisi ve faz aktarımı akıcı; adım sıçraması yok. |
| `flip_h` | **`PASS`** | `all_actions_proof.mp4` `03.30s–03.37s` (`f100→f102`), `loop_640x360_idle_run.gif` `04.90s`: Karakter omurga ekseninde (`≤ 2 px`) dönüyor, pelerin temiz çevriliyor, Shilda yanında orantı bozulmuyor. |
| `jump → fall → land` | **`REDO`** | `all_actions_proof.mp4` `09.43s–09.97s` (`f284→f300`): Tepe noktasında `jump f2 → fall f0` dikey atlama, düşüşte yatay L-kanat pelerin (`f290–f294`), temasta diz bükmeden `45°` yukarı fırlayan pelerin (`f296`) ve ardından ani `-16 px` çöküş (`f298`). |
| `carry_idle ↔ carry_run` | **`REDO`** | `all_actions_proof.mp4` `06.43s–06.57s` (`f194→f198`) & `07.53s–07.63s` (`f227→f230`): Dururken elde tutulan kılıç hareket başlayınca bir karede bacak kınına ışınlanıp siyah yatay kol çıkıyor; `flip_h`'de katı ceset plakası yatay fırlıyor. |

---

## 2. Detaylı Bulgular ve Somut Görsel Kanıtlar

### 2.1 Zemin Pivotu, Kütle Merkezi (CoM) ve Hacim Kararlılığı
- **Zemin kilidi (`G7-FEET`):** `foot_alignment_zoom.png` (`1×` ve `2×`) ve doğrudan `.ctex` ölçümleri `idle` (`16/16`), `walk` (`8/8`), `run` temas kareleri (`f0, f1, f2, f4, f5, f6`) ile tüm yer aksiyonlarının (`land`, `attack`, `dash`, `hurt`, `death`, `soul_cast`, `interact`, `push`, `carry_idle`, `carry_run`) natif `y = 219` (`feet_row = 91`) çizgisine **`0.0 px` kaymayla** oturduğunu doğruladı.
- **`run` uçuş sınırı:** `run/03` ve `run/07` natif `y = 212` (`7 natif px = 2.93 mantıksal px`, `1×` linter `feet_row = 88`). Eski `-7 px` kanguru zıplaması tamamen çözülmüş, `≤ 3.0 px` sınırının hemen altında oturaklı bir gotik koşu yakalanmış.
- **Klipler arası hacim & CoM X:** `walk` (`+1.0%`, `+0.92 px`) ve `run` (`-2.3%`, `+2.18 px`) hem `≤ ±8%` hacim hem `≤ ±3 px` CoM X kapısından rahatça geçiyor (eski `-%19` pelerin büzülmesi ve `+15 px` öne fırlama sorunu tamamen giderilmiş).
- **Kalan CoM ihlalleri (aksiyon klipleri):** `hurt` tüm gövde olarak **`-12.2 mantıksal px`** sola (`headX_log = 35.4` vs `idle` `47.6`), `push` ise **`+12.72 mantıksal px`** sağa (`headX_log = 60.3`) kayık (`noroi_all15_2x.png` mavi eksen çizgisi ve `all_actions_proof.mp4` `12.17s→12.30s`).

### 2.2 Çift-Yürüyüş (`walk` & `run`) ve İkincil Hareket Canlılığı (Bölüm 5)
- **Pelerin S-dalgası & kızıl astar:** Hem `walk_v2.mp4` (`10 fps`) hem `run_v2.mp4` (`14 fps`) omuzdan yırtık etek ucuna yaşayan S-eğrisi dalga ve açılıp kapanan kızıl iç astar gösteriyor. Yüz-hizalı ölçümde `walk` `cloak_chg = %78.5`, `run` `cloak_chg = %78.6` (donuk blok yok).
- **Saç & ahoge canlılığı:** Sabit `idle/00` kafası damgalaması tamamen kalkmış. `w2c_head_sword_proof.png`, `walk_v2.mp4` ve `run_v2.mp4`'te özgün N2 yüzü ve koyu kızıl iris piksel-sabit korunurken (lazer `3×3` yama YOK) arka saç tutamları ve üst ahoge 1 kare gecikmeli salınıyor (`walk` `hair_chg = %78.9`, `run` `hair_chg = %60.8`).
- **Kılıç sürekliliği ve bilek ritmi:**
  - `walk`: `f00..f07` ve `f07→f00` sarmasında tam boy kılıç hiç kopmadan gerçek ters-kol sarkacıyla (`f0` geri `~60°` → `f4` ileri `~32°` → `f7` `~48°`) salınıyor. Eski `walk/07` kılıç kaybolması çözülmüş.
  - `run`: Kılıç artık donuk damga değil; `run_v2.mp4` ve `w2c_head_sword_proof.png`'de bilek ritmiyle `±2–3°` / `±1–2 px` oynuyor. **Ancak dürüst yakın çekim uyarısı:** `2×` durdurulmuş karelerde `f2`, `f3` ve `f6`'da sağ eldiven parmakları kabza/balçak birleşiminin 1–2 natif px gerisinde/üstünde kalıyor; sol el ise `f0–f1`'de gövde önünde belirip `f2–f6`'da kayboluyor. Gerçek zamanlı `1×` (`640×360`) ve `2×` (`1280×720`) hızda (`14 fps`, `175 px/s`) akışı bozmuyor; bu nedenle `REDO` değil `PASS (minor)`.
- **`walk` bel çantası tutarsızlığı (minör):** `walk_v2.mp4` `00.000–00.200` (`f0–f2`) ve `00.700` (`f7`) karelerinde sağ uyluk üstünde belirgin taba rengi kare deri çanta görünürken `00.300–00.600` (`f3–f6`) karelerinde tamamen yok oluyor. `2×`'te 4 karelik aksesuar yanıp sönmesi olarak fark ediliyor.

### 2.3 Taşıma Klipleri (`carry_idle`, `carry_run`) — Neden Kesin `REDO`?
1. **Karakter kimliği ve yüz bozulması (`w2c_head_sword_proof.png` alt satır & `carry_run_v2.mp4`):**
   - `idle/walk/run` başlarıyla yan yana konduğunda `carry_idle` ve `carry_run`'daki Noroi başka bir karakter gibi duruyor: özgün N2 çene/yüz hattı ve koyu kızıl göz kaybolmuş, yüz gölgeli/gözsüz gri bir lekeye dönüşmüş (`f2, f3, f6, f7`'de göz tamamen seçilmiyor).
   - Omuzlara diğer 13 klipte hiç bulunmayan kabarık beyaz kürk benzeri bir şal ve göğüs ortasına altın halkalı sarı bir kolye/etiket eklenmiş; kılıç ise ön uyluğun üstüne garip bir açıyla kınlanmış.
2. **`carry_idle`'da süzülen ceset (`all_actions_proof.mp4` `05.70s–06.43s`, `f172–f194`):**
   - `noroi_all15_2x.png` 14. satır (`carry_idle f0..f7`) doğrudan incelendiğinde Noroi'nin sağ elinde hâlâ kılıcını aşağı doğru tuttuğu ve cesedi taşıyan hiçbir uzanmış kolu olmadığı görülüyor. Sonuç: canlı Godot kaydında `corpse.tscn` Noroi'nin karnı önünde havada asılı duruyor; hareket başlayınca (`06.50s`, `f196`) kılıç bir anda kına ışınlanıp siyah düz çubuk kol beliriyor.
3. **Kırık 4-kare simetri & boş elle koşudan daha hızlı çılgın tempo (`carry_run_v2.mp4` + `all_actions_proof.mp4` `06.50s–08.50s`):**
   - Doğrudan `.ctex` ölçümü `carry_run`'da `headY_log = [22.22, 23.06, 20.96, 20.96, 22.22, 23.06, 20.96, 20.96]` ve `f2 vs f6` piksel farkının yalnız `%32.4` olduğunu gösteriyor — iki ayrı simetrik adım yerine 4 karelik tekrarlayan titrek bir sekme gibi okunuyor.
   - `player_controller.gd`'de `SPEED = 175.0`, `CARRY_SLOW = 0.9` → taşıma hızı **`157.5 px/s`**, `CARRY_RUN_BOUNDARIES[-1] = 76.0 px` (`stride_px = 9.5`). Bu, **`157.5 / 76.0 = 2.07 çevrim/sn` (`16.6 fps`)** demek! Oysa boş elle koşuda (`175 / 95.5`) tempo **`1.83 çevrim/sn` (`14.6 fps`)**. Ağır bir ceset taşırken Noroi boş elle koştuğundan daha hızlı bacak çırpıyor!
   - Üstelik `CARRY_RUN_BOUNDARIES = [0.0, 9.0, 25.0, 29.5, 40.0, 44.5, 60.0, 64.0, 76.0]` aralıkları **`[9.0, 16.0, 4.5, 10.5, 4.5, 15.5, 4.0, 12.0]`** — yani `f1`/`f5` `16 px` (`~102 ms`) beklerken `f2`/`f4`/`f6` `4.0–4.5 px` (`~25 ms`) içinde kaybolup geçiyor (**4:1 ritim sarsıntısı**). `all_actions_proof.mp4` `06.5s–08.5s`'te bu durum komik, panik bir paytak sekme olarak net biçimde görülüyor.
   - `corpse.tscn` Noroi'nin kollarında ağır, sarkık bir beden değil, ucunda kılıcı burnun önüne uzanan kaskatı yatay bir tahta gibi duruyor; `±1 px` bob ise Noroi'nin `2.1 px` baş salınımı yanında yapay kalıyor.

### 2.4 Hava & İniş (`jump → fall → land`) — Neden `fall` ve Geçiş `REDO`?
- `all_actions_proof.mp4` `09.10s–10.03s` (`f274–f302`) ve `noroi_all15_2x.png` 4–6. satırlar incelendiğinde:
  - `fall`: `f0→f2` boyunca ayaklar hücre içinde `192 → 202 → 217` (`10.5 mantıksal px`) aşağı kayıyor (Kural 4.5 ihlali), toplam opak alan **`-15.2%`** çöküyor (Kural 4.1 `≤ ±8%` ihlali) ve `f1–f2`'de pelerin dik gövdenin arkasında `90°` yatay sert kanat gibi donuyor.
  - `land`: `f2` son karesi `idle`'a düzgün bağlansa da `f0` (`09.83s`, `f296`) dizler hiç bükülmeden dimdik duruyor ve pelerin `fall f2`'deki yatay konumdan **daha da yukarı (`45°` sert süpürge açısına)** fırlıyor; hemen ertesi karede (`f1`, `09.90s`, `f298`) baş bir anda **`-16 mantıksal px`** (`20.96 → 36.89`) yere çakılıyor. Sonuç: iniş darbesi bir kare gecikmeli ve pelerin fiziği ters yönde tepki veriyor.

### 2.5 `1×` (`640×360`), `2×` (`1280×720`), `0.9×` Okunurluk ve Anti-Slop Kapıları
- **`1×` (`loop_640x360_idle_run.gif`, `3× nearest` yakın inceleme):** Noroi'nin yüzü, koyu kızıl irisi, boyun/yaka birleşimi (`0` boyun boşluğu), pelerin yırtıkları ve kılıcı `640×360`'ta çok net okunuyor. Lazer `3×3` göz yaması kesinlikle yok.
- **Linter özeti (`85` kare):**
  - `G1-ALPHA` (yarı saydam piksel): **`85/85 PASS`** (`0` piksel).
  - `G5-STRAY` (`1×` `96×96`): **`84/85 PASS`** — tek kopuk bileşen `soul_cast[01]` (`3` parça = izinli kızıl kıvılcım VFX).
  - **Natif `229×229` & `0.9×` stres notu:** Natif `229×229` piksel kontrolde `walk/04` (`6 px`, `x=52..54, y=115..117`), `walk/05` (`2 px`, `x=81, y=191..192`) ve `walk/07` (`2 px`, `x=86..87, y=195`) karelerinde minik kopuk pelerin uçları var. `0.9×` (`86×86`) `nearest` stres testinde `walk/05` (`x=46, y=15`) ve `run/07` (`x=46, y=17`) karelerinde `1 px` ahoge ucu kopuyor (ince 1px boyunlu ahoge kökü nedeniyle).
- **Shilda (`v1.24.0`) uyumu:** `still_1280x720_{idle,walk,run}.png` ve `foot_alignment_zoom.png`'de Shilda dokunulmamış, zemin çizgisine tam oturuyor; Noroi (`179 cm`) ile Shilda (`216 cm`) arasındaki boy ve piksel-art stil uyumu eksiksiz.

---

## 3. `REDO` Maddeleri İçin Somut Düzeltme Reçetesi

### REDO #1 — `carry_idle` (8f) & `carry_run` (8f) + Taşıma Fiziği / Sınırları
1. **Model & yüz birliği (zorunlu):**
   - `carry_idle` ve `carry_run` sıfırdan **özgün Noroi N2 başı, koyu kızıl irisi, standart yırtık fildişi-kızıl pelerini ve koyu tuniği** üzerinden kurulmalı. Kabarık beyaz kürk omuzluk, altın/sarı göğüs kolyesi ve uyluğa yapışık kın tamamen kaldırılmalı.
2. **`carry_idle` taşıma kolları:**
   - Sağ eldeki aşağı bakan kılıç kaldırılmalı (sırt/bel kınına veya gizli); iki kol göğüs/bel hizasında cesedi **gerçekten alttan kavrayacak** biçimde çizilmeli, dizlerde hafif yük çöküşü (`1–2 px`) ve sakin nefes bob'u olmalı.
3. **`carry_run` gerçek ağır 8-kare yürüyüş/yüklü koşu + tempo düzeltmesi:**
   - `f0..f3` ve `f4..f7` gerçek ayna ön/arka bacak geçişine sahip olmalı (`f(i)` vs `f(i+4)` farkı `> %65`, tek tip 4-kare sekme yasak), ön/arka kol cesedi desteklemeli (siyah ince çubuk kol yasak).
   - `scripts/player/player_controller.gd` içinde `CARRY_SLOW` değeri **`0.9` → `0.62–0.70`** (`~108–122 px/s`) bandına çekilmeli (veya `carry_run` adım çevrimi `~96–104 px` olarak tasarlanmalı) ki taşıma kadansı **`~1.15–1.35 çevrim/sn`** (`9–11 fps`) aralığında **boş koşudan belirgin biçimde ağır ve yavaş** hissedilsin.
   - `CARRY_RUN_BOUNDARIES` gerçek destek botu merkezlerinden yeniden ölçülmeli; kare başına adım aralıkları **`±%25` bandında dengeli** olmalı (mevcut `16 px` vs `4 px` 4:1 sıçrama kabul edilemez).
4. **Ceset (`corpse.tscn`) bindirmesi:**
   - Ceset yerleştirme yüksekliği ve bob eğrisi Noroi'nin gerçek kol desteği ve `headY` fazıyla birebir senkronlanmalı (`carry_run` `f1/f5` çöküşünde `-2 px`, `f3/f7` yükselişinde `0 px`); mümkünse taşıma sırasında cesedin ucundan dışarı fırlayan katı yatay kılıç ucu gizlenmeli veya kısaltılmalı.

### REDO #2 — `fall` (3f) & `jump → fall → land` Geçişi (ve `land f0`)
1. **`fall` (`f0..f2`):**
   - Tüm 3 karede gövde/kalça pivotu hücre içinde sabit düşey banda kilitlenmeli (`feet_nat` arası iç kayma `≤ 3–4 natif px`, Kural 4.5); dikey düşüşü yalnızca Godot fiziği vermeli.
   - Toplam opak alan `idle`'a göre **`≤ ±8%`** bandına geri getirilmeli (mevcut `-15.2%` çöküşü giderilmeli).
   - `f1–f2`'deki `90°` yatay sert L-kanat pelerin yerine, hava direnciyle omuz üstüne ve arkaya doğru hacimli **yukarı kabaran S-kıvrımlı** 3 karelik dalga çizilmeli (Kural 5.2).
2. **`land` (`f0` düzeltmesi):**
   - `land/00` temas anında dizler hemen bükülmeye başlamalı (`headY` `~26–28 px`) ve pelerin `fall/02`'nin yukarı kabarmış yüksekliğinden gecikmeli süzülerek inmeli (dimdik durup `45°` yukarı sert süpürge gibi dikleşme yasak).
   - `land/01` en derin ağırlık çöküşü + pelerin eteğinin yere doğru gecikmeli inişi, `land/02` (mevcut iyi kare korunarak) `idle`'a yumuşak yükseliş olmalı.

### Önerilen Minör Cilalar (Tek Geçişte Ucuz Düzeltmeler)
- `walk`: `f3–f6` bel çantası tutarlılığı + natif `f4/f5/f7` 2–6 px kopuk pelerin ucu temizliği + `f5` ahoge kökünü 1 px kalınlaştırma (`0.9×` kopması için).
- `run`: `f2/f3/f6` sağ eldiven parmaklarını kabza/balçağa 1–2 px yaklaştırma + `f7` ahoge kökünü 1 px kalınlaştırma.
- `hurt` & `push`: `hurt` karelerini `+26 natif px` sağa, `push` karelerini `-26 natif px` sola merkeze yaklaştırma; `push`'a `1 px` baş/omuz zorlanma salınımı ve `PUSH_BOUNDARIES` ekleme.
- `attack`: `f3–f4` ileri saplama kılıç ucunu `f0/f5` bıçak uzunluğuyla eşitleme.

---

## 4. Nihai Karar

Ana lokomosyon (`idle`, `walk`, `run`, `flip_h`, `idle↔walk↔run`) ve aksiyon kliplerinin çoğu (`dash`, `soul_cast`, `interact`, `death`, `attack`) ciddi bir zanaat sıçramasıyla yayınlanabilir düzeye gelmiş olsa da; **`carry_idle` ve `carry_run`'daki kırık yüz/yabancı kostüm + havada süzülen ceset + boş koşudan hızlı 4:1 seken tempo** ile **`fall` + `jump→fall→land` geçişindeki `-15.2%` hacim çöküşü, `10.5 px` iç kayma ve sert pelerin kırılması** bir stüdyo liderinin bu haliyle gururla yayınlayamayacağı açık kusurlardır. Yalnızca 3 `REDO` klibi (`carry_idle`, `carry_run`, `fall` + `land f0` dokunuşu) yenilenip tekrar canlı Godot videosuyla doğrulandığında set tam `PASS` alacaktır.

**OVERALL REDO**

---

## 5. Onarım Sonrası Bağımsız Yeniden Denetim (v3)

- **Denetim Kapsamı (`Anim-W3B-Recheck`):** v2 raporundaki tüm `REDO` blokajlarının (`carry_idle`, `carry_run`, `carry_idle↔carry_run`, `fall`, `land/00`, `jump→fall→land`) ve minör cilaların (`hurt`/`push` merkezleme, `walk/04,05,07` pelerin uçları, `walk/05` & `run/07` `0.9×` ahoge) taze Godot 4.7.2 kayıtları, kompozit videolar ve 85/85 pişirilmiş `.ctex` karesi üzerinden doğrudan kare-kare yeniden doğrulanması.
- **Doğrudan İncelenen Taze Kanıtlar:**
  - `/tmp/trr_noroi_final_capture/all_actions_proof.mp4` (`14.97 s`, `1280×720`, `30 fps`, `449` kare — `carry`, `jump→fall→land` (`30 fps` ardışık), `push`, lokomosyon ve aksiyon kırpımları kare-kare incelendi)
  - `/tmp/trr_anim_stage/carry_v3_composite.mp4` (`5.20 s`, `640×480`, `30 fps` — gerçek oyun hızı `CARRY_SLOW=0.78`, `body_echo.png` + `±1 px` gecikmeli bob)
  - `/tmp/trr_anim_stage/jump_fall_land_v3.mp4` (`3.67 s`, `576×544`, `12 fps` — `idle → jump → fall → land → idle` tam döngüsü)
  - `/tmp/trr_noroi_final_capture/noroi_all15_2x.png` (`15` klip / `85` `.ctex`) + ham `.ctex` `2×/4×` yakınlaştırmaları
  - `docs/qa/v124/proportions/production/capture/{loop_1280x720_idle_run.mp4,loop_640x360_idle_run.gif,foot_alignment_zoom.png,still_1280x720_{idle,walk,run}.png}`
  - Salt-okunur `character_slop_linter.py --character noroi --json` + `player_controller.gd` / `corpse.gd` / `data/meta/animations.json` çapraz kontrolü

### 5.1 Güncel Karar Tablosu (15 Klip + 5 Kritik Geçiş)

#### Tüm 15 Klip

| # | Klip | Kare / FPS | Alan (vs `idle` / içi) | Zemin (`y=219`) & CoM X | Karar (v3) | v3 Doğrulama Özeti |
|---|---|---|---|---|---|---|
| 1 | `idle` | 16f @ 9 fps | referans (`±1.0%`) | `219` (`0.00 px`), ref | **`PASS`** | Regresyon yok; `0` yarı-alfa, `0` kopuk piksel, N2 yüz/iris kusursuz. |
| 2 | `walk` | 8f @ 10 fps | `+1.0%` (`±2.0%`) | `219` (`0.00 px`), `com +0.83 / head +1.04 px` | **`PASS (minor)`** | `f4/f5/f7` natif kopuk pelerin uçları ve `0.9×` `f5` ahoge kopması **temizlendi** (`0` natif/1× stray); canlı pelerin (`99.1%`) & saç (`99.2%`). Minör: bel çantası `f3–f6` tutarsızlığı hâlâ mevcut. |
| 3 | `run` | 8f @ 14 fps | `-2.3%` (`±4.9%`) | `219`, `f3/f7=212` (`2.93 px`), `com -0.46 / head +2.61 px` | **`PASS (minor)`** | `0.9×` `f7` ahoge kopması **temizlendi**; kangurusuz ağır gotik koşu (`1.832 cyc/s`), `0` natif/1× stray. Minör: `2×` durdurulmuş `f2/f3/f6` eldiven–kabza yakınlığı hafif gevşek (oyun hızında görünmez). |
| 4 | `jump` | 3f @ 12 fps | `-10.0%` (`±0.4%`) | `219→205→188`, `com +0.32 / head +5.63 px` | **`PASS (minor)`** | Regresyon yok; `f2` (`skull_top = 23.48`) artık yeni `fall/00` (`23.06`) ile tepe noktasında kopmasız birleşiyor. Minör: `-10.0%` alan ve `13 px` iç yükseliş korunuyor. |
| 5 | `fall` | 3f @ 12 fps | **`+0.7%` (`±2.8%`)** | **`203→204→204`** (`0.42 px` içi kayma), `com -2.46 px` | **`PASS`** | **Tam onarım:** `-15.2%` çöküş → `+0.7%`; `10.5 px` iç kayma → `0.42 px` (`skull_top: 23.06/22.64/22.64`); `90°` L-kanat gitti, `f0→f2` yukarı kabaran kızıl astarlı S-pelerin dalgası, temiz `f1` saç–pelerin sınırı ve sabit omuz haçı geldi. |
| 6 | `land` | 3f @ 12 fps | `-5.3%` (`±6.5%`) | `219` (`0.00 px`), `com -0.47 / head -0.53 px` | **`PASS`** | **Tam onarım:** `land/00` artık temas anında orta diz bükülmesi (`skull_top 33.12`) ve `fall/02`'yi yumuşak izleyen süzülen pelerinle giriyor (`45°` süpürge ve `-16 px` ani çöküş gitti); `33.12 → 41.50 → 27.25 → idle 21.80` akıcı darbe emilimi. |
| 7 | `attack` | 6f @ 16 fps | `+5.8%` (`±8.4%`) | `219` (`0.00 px`), `com -0.29 / head -2.20 px` | **`PASS (minor)`** | Regresyon yok (`all_actions_proof.mp4` `10.17s–11.20s`). Minör: `f3–f4` ileri saplama kılıç boyu hâlâ `f0/f5`'ten biraz kısa. |
| 8 | `dash` | 3f @ 16 fps | `-7.3%` (`±2.6%`) | `219` (`0.00 px`), `com +6.84 px` | **`PASS`** | Regresyon yok; yere kilitli alçak atılma ve yatay gergin pelerin (`11.60s–11.80s`). |
| 9 | `hurt` | 2f @ 10 fps | `-0.1%` (`±3.8%`) | `219` (`0.00 px`), `head -3.91 px` | **`PASS`** | **Merkezleme onarıldı:** `+24 px` kaydırmayla `-12.2 px` sola kaçış doğal `-3.91 px` darbe gerilemesine çekildi, botlar merkez eksende, `0` natif/1× stray. |
| 10 | `death` | 5f @ 10 fps | `-18.3%` (`±25.9%`) | `219` (`0.00 px`), `com -0.26 px` | **`PASS`** | Regresyon yok; ağır çöküş ve yere serilme silueti temiz. |
| 11 | `soul_cast` | 4f @ 12 fps | `+20.2%` (VFX) | `219` (`0.00 px`), `com -0.91 / head +2.25 px` | **`PASS`** | Regresyon yok (`13.20s–13.60s`); izinli `f1` kızıl kıvılcımlar ve `f2` hilal mermisi tam senkron. |
| 12 | `interact` | 4f @ 12 fps | `+8.1%` (`±4.7%`) | `219` (`0.00 px`), `com +4.46 / head +5.11 px` | **`PASS`** | Regresyon yok (`14.00s–14.50s`); sakin, sabit yüz/kılıç/zemin. |
| 13 | `push` | 4f @ 8 fps | `-0.5%` (`±2.9%`) | `219` (`0.00 px`), `com -3.23 / head +5.49 px` | **`PASS (minor)`** | **Merkezleme & ritim onarıldı:** `-16 px` kaydırmayla `12.13s→13.03s` giriş/çıkış yatay pop'u kalktı; üst gövde `0.83 px` zorlanma salınımı (`28.51→28.93→29.34→28.93`) eklendi. Minör: kodda hâlâ `PUSH_BOUNDARIES` yerine `STRIDE_PX` (`11.0`) kullanılıyor. |
| 14 | `carry_idle` | 8f @ 10 fps | **`+3.7%` (`±2.0%`)** | `219` (`0.00 px`), `com +0.16 / head -0.02 px` | **`PASS`** | **Tam onarım:** Kanonik N2 yüz/kızıl iris, standart yırtık fildişi-kızıl pelerin, 8/8 sabit omuz haçı (kürk şal & sarı kolye **yok**), kılıç gizli, iki eldivenli kol `(10, -24)` konumundaki bedeni alttan kavrıyor; canlı nefes (`0.84 px`), saç (`94.6%`) & pelerin (`90.8%`). |
| 15 | `carry_run` | 8f @ 12 fps | **`+4.4%` (`±3.1%`)** | `219` (`0.00 px`), `com +0.18 / head +0.93 px` | **`PASS`** | **Tam onarım:** Gerçek 8-kare simetrik ağır adım (`f(i)` vs `f(i+4)` alt gövde farkı `[66.8%, 63.1%, 48.5%, 64.9%]`), `CARRY_SLOW=0.78` (`136.5 px/s`) + `99.0 px` döngü → **`1.379 cyc/s` (`11.03 fps`)** (boş `run` `1.832 cyc/s`'ten belirgin ağır), `1.33:1` dengeli aralıklar (4:1 sarsıntı **yok**), kılıç gizli, sabit N2 yüz & haç. |

#### Temel Geçişler (5/5)

| Geçiş | Karar (v3) | Somut Kare & Zaman Damgası Kanıtı |
|---|---|---|
| `idle ↔ walk` | **`PASS`** | `all_actions_proof.mp4` `00.97s–01.03s`, `loop_1280x720_idle_run.mp4` `02.2s–02.5s`, `loop_640x360_idle_run.gif` `f045→f052`: `0.00 px` zemin, `+1.04 px` baş X uyumu, regresyon yok. |
| `walk ↔ run` | **`PASS`** | `all_actions_proof.mp4` `02.07s–02.20s`, `loop_1280x720_idle_run.mp4` `03.75s–04.00s`, `loop_640x360_idle_run.gif` `f076→f086`: akıcı faz aktarımı, adım sıçraması yok. |
| `flip_h` | **`PASS`** | `all_actions_proof.mp4` `03.30s–03.40s` (boş) ve **`07.50s–07.70s` (`f226→f232`, `carry_run` ile cesetli dönüş)**; `loop_640x360_idle_run.gif` `f094→f102`: omurga ekseninde temiz dönüş, ceset `CARRY_OFFSET.x * facing` ile kolların önüne hizalanıyor. |
| `jump → fall → land` | **`PASS`** | `all_actions_proof.mp4` **`09.07s–10.03s` (`f273→f302`, 30 fps ardışık)** & `jump_fall_land_v3.mp4` **`00.333s–01.167s`**: Tepe geçişinde (`f284→f285`, `vy -43.7→+10.2`) sıfır dikey sıçrama (`jump/02 23.48 → fall/00 23.06`), saf yerçekimi düşüşü (`f285–f295`), `f296–f297`'de anında orta diz bükülmesi + akıcı pelerin süzülmesi, `f298–f299` derin emilim ve `f300–f302` yumuşak `idle` çıkışı. |
| `carry_idle ↔ carry_run` | **`PASS`** | `all_actions_proof.mp4` **`06.43s–06.63s` (`f194→f200`)** & `08.50s–08.80s` (`f256→f265`, `carry_drop`); `carry_v3_composite.mp4` **`01.083s→01.167s`** & **`04.333s→04.417s`**: Kılıç iki klipte de gizli olduğu için sıfır kılıç ışınlanması / kol pop'u; `±1 px` gecikmeli ceset bob'u (`-1/0/+1/0`) `2.10 px` baş ritmiyle uyumlu. |

### 5.2 Teknik Kapılar ve Regresyon Kontrolü (`85/85` `.ctex`)
- **Linter (`character_slop_linter.py --character noroi`):** `G1-ALPHA` **`85/85 PASS`** (`0` yarı-alfa), `G9-CANON` **`85/85 PASS`** (`0` boyun boşluğu), `G5-STRAY` **`84/85 PASS`** (yalnız izinli `soul_cast/01` VFX kıvılcımları), `G4-NEON` **`83/85 PASS`** (yalnız `soul_cast/01–02` büyü VFX), `G7-FEET` **`82/85 PASS`** (yalnız izinli `run/03,07` `feet_row=88` ve yatan `death/03`).
- **Natif `229×229` & `0.9×` stres kontrolü:** Tüm `84/85` VFX-dışı karede **`0` natif kopuk piksel** (`walk/04,05,07` pelerin uçları tamamen temiz); `walk/05` (`y=15`) ve `run/07` (`y=17`) `0.9×` ahoge kopmaları **`0` kopma** ile giderilmiş.
- **`1×` (`640×360`), `2×` (`1280×720`) ve Shilda (`v1.24.0`):** `foot_alignment_zoom.png`, `still_1280x720_{idle,walk,run}.png` ve `loop_640x360_idle_run.gif` kare-kare doğrulamasında Shilda dokunulmamış, zemin `y=288` kilidi tam, göz/yaka/siluet okunurluğu keskin.

### 5.3 Dürüst Bloklayıcı Olmayan Minör Notlar (İsteğe Bağlı Gelecek Cilalar)
1. **Taşınan beden prop'u (`assets/props/body_echo.png`):** Noroi'nin `carry_idle`/`carry_run` klipleri artık tam kanonik ve bedeni alttan kavrıyor; ancak taşınan prop yerdeki yatay ceset görselini (`body_echo.png`) paylaştığı için burnun önünden düz uzanan yatay kılıç ucu ve Noroi'nin peleriniyle aynı fildişi tonu `1×` hızda `carry_run f0/f4` anında pelerinle hafifçe kaynaşabiliyor (ileride özel sarkık taşıma prop'u veya hafif koyu kenar kontrastı ile daha da güçlendirilebilir).
2. **`1×` en-yakın komşu alt-piksel kontrastı:** `carry_run/05` karesinde natif `229×229` ve `2×`'te sağlam olan omuz haçı `96×96` (`1×`) tek kare örneklemesinde anlık soluklaşıyor; hareket halinde göze batmıyor.
3. **`hurt/00` `0.9×` ahoge ucu & canlı segment:** `0.9×` (`86×86`) stres testinde `hurt/00` üst `y=15`'te 1 px ahoge ucu `y=16` boşluğuyla ayrılıyor (boyun boşluğu değil); ayrıca `hurt` canlı `all_actions_proof.mp4` akışında ayrı segment yerine `noroi_all15_2x.png` + ham `.ctex` üzerinden doğrulandı.
4. **Değişmeyen eski minörler:** `walk` `f3–f6` bel çantası görünürlüğü, `run` `2×` durgun `f2/f3/f6` kabza kavrayışı, `attack` `f3–f4` bıçak uzunluğu, `jump` `-10.0%` hacim / `13 px` iç yükseliş ve `push`'un `PUSH_BOUNDARIES` yerine `STRIDE_PX` kullanması — hiçbiri canlı oynanışta akışı bozmayan düşük öncelikli cilalardır.

### 5.4 Nihai Karar (v3)

v2'deki tüm `REDO` nedenleri (`carry_idle`, `carry_run`, `carry_idle↔carry_run`, `fall`, `land/00`, `jump→fall→land`) kökten ve zanaat kalitesinde giderilmiş; `hurt`/`push` merkezleme ve `walk`/`run` piksel cilaları eklenmiş; canlı Godot 4.7.2 `1×`/`2×` kayıtlarında ve `85/85` `.ctex` ölçümünde hiçbir bloklayıcı kusur veya regresyon kalmamıştır.

**OVERALL PASS**

---

## 6. v4 Nihai Bağımsız Görsel Denetim (18 Klip / 106 Kare + Biyomekanik + 3'lü Kombo + 3-Katmanlı Taşıma)

**Yöntem ve sınırlar:** 106 kare `noroi_v4_all18_spritesheets.zip` içindeki natif `229×229` hücrelerden ölçüldü; canlı kanıt `all_actions` videosunun kare şeritleridir (`idx` = videodaki kare no). Linter ve Godot bu turda yeniden çalıştırılmadı; zip'in oyunda kurulu `.ctex` ile aynılığı kontrol edilmedi. `hurt`, `death`, `soul_cast`, `interact` v4 videosunda yok; yalnız sprite'tan değerlendirildi (`death/04` ve `soul_cast/03` yalnız ölçüldü). `carry_dash` canlıda yalnız sağa görüldü. Kılıç boyu gözle değerlendirildi, piksel ölçümü yapılmadı.

### 6.1 Klip Kararları (18/18)

| # | Klip | Kare | Karar | Somut gerekçe |
|---|---|---|---|---|
| 1 | `idle` | 16 | **`PASS`** | Alan sapması ±%1.3, zemin `y=219`, siluet temiz. |
| 2 | `walk` | 8 | **`REMAINING`** | **`walk/00`'da iki kılıç var** (öndeki + arka elde ikinci bıçak); canlıda da görünüyor (idx 112, 144, 162). Ayrıca f0/1/2/4/5'te kalça hizasında `y=166`'da 18–34 px düz yatay yama dikişi. Eğim, bob ve bacak ayrımı iyi. |
| 3 | `run` | 8 | **`REMAINING`** | **`run/00` pelerini `x=45`'te dikey bıçak gibi kesik:** `x=45`'te 28 opak px, `x=44`'te 0. Komşu kareler `x=16–18`'e uzanıyor; uç her döngüde 16→45→18 zıplıyor (idx 24, 44, 62). |
| 4 | `jump` | 3 | **`PASS (minor)`** | Okunaklı; alan −%10.5…−%13.6. |
| 5 | `fall` | 3 | **`PASS`** | Pelerin yükselişi doğal. |
| 6 | `land` | 3 | **`PASS (minor)`** | `land/02` gerçek yarım çömelme (kafatası y 89→70→41). Alan −%17.6. |
| 7 | `dash` | 3 | **`PASS (minor)`** | Üç faz ayrık. Çıkışta koşudan önce dik `idle` giriyor (idx 292, 314). |
| 8 | `attack` | 6 | **`PASS (minor)`** | Vuruş okunaklı; iz opak ve sert bantlı. |
| 9 | `attack2` | 6 | **`PASS (minor)`** | Tırpan değil; ama f2–f3 izi `1×`'te bıçağa yapışık yelpaze/balta gibi okunuyor. |
| 10 | `attack3` | 8 | **`REMAINING`** | **Bitiriciyi taşıyan `attack3/04` izi `x=222`'de kesik:** 66 px düz dikey kenar, `x=223`'te 0. Sağda (idx 199) ve solda (idx 237) görünüyor. |
| 11 | `soul_cast` | 4 | **`PASS`** | Büyü eli ve kılıç tutuşu temiz. |
| 12 | `hurt` | 2 | **`PASS`** | Geri savrulma ve yüz temiz. |
| 13 | `interact` | 4 | **`PASS`** | El uzanışı net, kılıç sürekli. |
| 14 | `death` | 5 | **`PASS`** | Çöküş okunaklı, kılıç elde. |
| 15 | `push` | 8 | **`REMAINING`** | **Avuç yan yüzde değil:** el taşın üst kenarının üstünde, boşlukta (idx 336–357). Kemer ve ön diz sol kenara biniyor; 0 px gömülme sağlanmıyor. Gövde dike yakın; üst gövde f0–f3'ü f4–f7'de tekrar ediyor. Bacaklar gerçekten adımlıyor ama düz boru gibi. |
| 16 | `carry_idle` | 8 | **`PASS`** | Kılıç gizli, beden sarkık, ön kol/eldiven görünür. |
| 17 | `carry_run` | 8 | **`PASS (minor)`** | Eğim ve ağır adım var. Kol `1×`'te koyu tonda kayboluyor. |
| 18 | `carry_dash` | 3 | **`REDO`** | Kılıçsız, yüz açık. Ancak alt gövde eklemli manken: tunik/kemer/etek yok, pelerin gövdeden kopuk yatay şerit. Alan −%17.4 / −%25.9 / −%20.4 (sınır ±%8); f0 pelerini hücre kenarında (`x=0`). |

### 6.2 Kritik Geçişler (6/6)

| Geçiş | Karar | Gerekçe |
|---|---|---|
| `idle ↔ walk ↔ run` | **`REMAINING`** | Zemin sabit; fakat `walk/00` ikinci kılıcı ve `run/00` kesik pelerini her döngüde patlıyor. Detaylı bot → düz bacak stil farkı da seçiliyor. |
| `flip_h` | **`PASS (minor)`** | Eksen dengeli; dönüş kesik `run/00` ile başlıyor (idx 62). |
| `jump → fall → land` | **`PASS`** | Boş elle akış ve toparlanma temiz. |
| `attack → attack2 → attack3` | **`REMAINING`** | Bağlantı kareleri birebir aynı, zincir dikişsiz ve üç vuruş ayrık; bitirici izi kesik. |
| `carry_idle ↔ carry_run ↔ carry_dash / hava` | **`REMAINING`** | idle↔run temiz. **Havada kılıç geri geliyor** (idx 510, 527, 529): `carry_jump/fall/land` olmadığı için kılıçlı klipler oynuyor. Dash'te manken gövdeye geçiliyor. |
| `carry → drop` | **`PASS (minor)`** | `body_echo.png` yerde temiz (idx 542, 545); taşınan → yatan poz geçişi ani. |

### 6.3 Diğer Kriterler

- **Biyomekanik:** Süpürge sopası hissi gitti. Eğim, dikey bob ve 1 kare baş gecikmesi görülüyor; yakın/uzak bacak tonu `f4`'te doğru yer değiştiriyor. Üreticinin etiketinde koşu eğimi 20.6–29.6°; bazı kareler 22° üst sınırını aşıyor (minör).
- **Zemin ve alfa:** Yer kliplerinin tabanı `y=219`, `run/03,07` uçuş kareleri `y=216`. 106/106 karede yarı-alfa 0. Dünya uzayında ayak kayması ayrıca ölçülmedi.
- **3 katmanlı taşıma:** Sert levha gitti. CarryArm, JSON'da tüm taşıma karelerinde açık; yakın planda eldiven/ön kol seçiliyor. Taşınan başın yüzsüz soluk top gibi okunması minör.
- **İnsan Shilda (v1.24.0):** Yüz, boy ve zemin teması `foot_alignment_zoom.png` ve canlı karelerde sağlam; görünür regresyon yok.

### 6.4 Kapanış İçin Gerekenler

1. `run/00`: pelerin ucunu `x≈16–18`'e kadar yırtık formda tamamla.
2. `walk/00`: arka eldeki ikinci kılıcı sil; `y=166` yama dikişlerini temizle.
3. `attack3/04`: izi hücre içinde sivrilterek bitir, düz kenar bırakma.
4. `push`: avucu taşın sol yan yüzüne indir, gövdeyi 22–32° eğ, kemer/diz bindirmesini kaldır.
5. `carry_dash` (3 kare): `carry_run` gövdesinden tunik, kemer ve bağlı pelerinle yeniden çiz.
6. Taşırken hava: kılıçsız `carry_jump/fall/land` ekle.

### 6.5 Nihai Karar (v4)

Hareket kalitesi v3'ten belirgin iyi. Ancak ilk üç kusur en sık görülen hareketlerde ve bitiricide canlı hızda görünüyor; `push` teması ile taşıma sürekliliği de istenen kriteri karşılamıyor.

**OVERALL REMAINING**

## 7. v4 Onarım Sonrası Nihai Bağımsız Denetim (21 Klip / 115 Kare)

**Yöntem ve sınırlar:** `noroi_v4_all21_spritesheets.zip` içindeki natif `229×229` hücreler ölçüldü. Dört özet sayfa ile 1280×720 ve 640×360 videoların (505'er kare, 30 fps) seçilmiş geçiş kareleri incelendi; 640×360'ta gözle yalnız `push` bakıldı. `idx` videodaki kare numarasıdır, koordinatlar natif hücre pikselidir. Godot ve linter bu turda yeniden çalıştırılmadı; `summary.json` üreticinin çıktısıdır. Zip ile oyunda kurulu `.ctex` dosyalarının aynılığı kontrol edilmedi. `jump/fall/land`, `dash`, `hurt`, `death`, `soul_cast`, `interact` final videoda yok; yalnız sprite'tan bakıldı.

**Paket:** Zip bozulmamış (`testzip` temiz), 28 girdi: 21 Noroi + 4 CarryArm sayfası, 2 beden görseli, 1 manifest. Noroi toplamı **115 kare**, yarı-alfa 0. `summary.json`: `PASS`, 39/39.

### 7.1 Altı Engelin Kararı

| # | Engel | Karar | Kanıt |
|---|---|---|---|
| 1 | `run/00` `x=45` kesiği | **`PASS`** | Pelerin `x=16`'ya kadar incelerek uzanıyor; `x=45` duvarı yok. Canlıda sağ ve sol temiz (idx 66, 86, 88). |
| 2 | `walk/00` çift kılıç + `y=166` dikişleri | **`PASS (minor)`** | İkinci bıçak gitti, tek kılıç okunuyor (idx 18, 36). Kalça dikişi canlıda seçilmiyor. Kalan: `walk/05`'te pelerinde `y=165/166`, `x=46–65` zayıf ton çizgisi; `walk/01`'de baldır önünde birkaç piksellik gri artık. |
| 3 | `attack3/04` kesiği + `attack2/02–03` kaması | **`PASS (minor)`** | `attack3/04` izi `x=218→220`'de 35→24→15 px daralıp yuvarlak bitiyor; hücre kenarına değmiyor. `attack2` izi ince yaylara ayrıldı. Bıçağa bitişik küçük opak kama iki karede de sürüyor. |
| 4 | `push` avuç/diz teması | **`REMAINING`** | **Temas geometrisi `PASS`, çizim değil.** Avuç `y=119–134`'te taşın sol yan yüzünde; sabit itişte diz taşa girmiyor (idx 205–240). Ancak **`push/05–07`'de uylukta `y=157/158` düz yatay ton kesiği var**, canlıda görünüyor (idx 216, 232). Ayrıntı 7.2'de. |
| 5 | `carry_dash` mankeni / alanı / `x=0` | **`PASS (minor)`** | Tunik ve bağlı pelerin var. Alan `carry_run` ortalamasına göre −%2.1 / +%6.1 / −%2.7 (sınır ±%8). Sol sınır `x=17 / 6 / 6`. Render `carry_run`'dan daha yumuşak ve koyu. |
| 6 | Kılıçsız taşıma-hava klipleri | **`PASS (minor)`** | `carry_jump/fall/land` 3'er kare, canlıda kılıç geri gelmiyor (idx 428–483). `carry_jump/02`'de `y=163`, `x=68–84` düz etek kenarı ve yanında kırıntı pikseller var; aynı kenar kılıçlı `jump/02`'de de bulunuyor. |

### 7.2 Özel Notlar

- **`push/04..07` ↔ `push/00..03` pelerin sürekliliği:** Pelerin formu sürekli, ama malzeme değişiyor. Kırmızı astar, kemer ve kol ayrıntısı f0–f3'te okunuyor, f4–f7'de gövde büyük ölçüde düz koyu siluete dönüyor. Canlı pelerin parlaklığı f0→f7: **121 / 106 / 114 / 111 / 111 / 97 / 94 / 104**; döngü başında 104→121 sıçrıyor. 640×360 değerleri 1–2 birim içinde aynı. Çevrim 16 video karesi (yaklaşık 1.9 Hz). **Hafif bir nabız var.** Salınım `run`'ınkine (122–149) yakın olduğundan parlaklık tek başına engel değil; ayrıntı kaybı minör.
- **`push` uyluk kesiği (engel):** Ton tek satırda değişiyor: `push/06` `x=103–133` parlaklık 102→76; `push/07` `x=106–136` 96→71 ve arka uylukta `x=71–86` 86→71; `push/05` arka uylukta `x=73–86` 95→71. `push/04`'te aynı satırda daha küçük bir iz var (`x=72–85`, 103→82). Bölüm 6'da `walk` için engel sayılan yama dikişiyle aynı kusur sınıfı.
- **`push` bitişi:** Sabit mesafe `dx=41.79 px`; sayfadaki `42.71` etiketi canlı kayıtla uyuşmuyor. Taş plakada yavaşlarken `dx` 36.54'e iniyor ve avuç taşın üstüne yaklaşık 5 px biniyor (idx 244–245). Ardından Noroi koşuya geçip taşın önünden geçiyor. Kod, plakaya oturan taşın yanından geçişi bilerek serbest bırakıyor; bindirme minör.
- **`attack2/02` `2 px` köprü:** İki yay bıçak ucundan çıkan iz olarak okunuyor, kopuk parça gibi durmuyor (idx 141). `PASS (minor)`.
- **`carry_dash` + hava, 3 katman:** Beden, `body_carried` ve CarryArm sağ/sol atılmada ve tüm hava karelerinde birlikte; CarryArm hiçbir taşıma karesinde kapanmıyor. Atılma sonunda koşudan önce 1 kare `carry_idle` giriyor (idx 384, 411; minör). Bırakınca `body_echo` geri geliyor.

### 7.3 21 Klip Hızlı Gerileme Kontrolü

Diğer kliplerde yeni bir engel görülmedi. Yer kliplerinin tabanı `y=219`; `run/03,07` uçuş kareleri `y=216`.

### 7.4 Kapanış İçin Gereken

**Bağlayıcı (tek engel):**
1. `push/05`, `push/06`, `push/07`: `y=157/158` ton kesiğini kaldır. Yukarıdaki `x` aralıklarında üst uyluk tonunu diz/baldır tonuna kademeli ve uzuv yönünü izleyen gölgeyle bağla. `push/04`'teki küçük izi aynı geçişte temizle. Siluete, avuca (`x=160`) ve tabana dokunma.

**Önerilen (engel değil):** f4–f7'ye f0–f3'ün kemer, kırmızı astar ve kol ayrıntısını taşı; f5–f7 pelerinini f2–f4 tonuna yaklaştır; `push/02`'de kaldırılan bacağın köşeli uyluk ucunu yuvarla; `carry_jump/02` etek kırıntılarını temizle.

Yeniden denetim için `push/04–07` ve bir canlı itiş çevrimi yeterli; diğer beş engel kapandı.

### 7.5 Nihai Karar

Altı engelin beşi kapandı ve `push` temas geometrisi düzeldi. Kalan tek engel, `push/05–07` uyluğundaki, canlı itişte her çevrimde görünen düz ton kesiği.

**OVERALL REMAINING**

## 8. Final Onay (push v2 + carry_jump/02)

**Yöntem ve sınırlar:** Repoda kurulu `push/00..07.ctex` ve `carry_jump/02.ctex` çözülüp `noroi_v4_all21_spritesheets.zip` hücreleriyle piksel piksel karşılaştırıldı. Canlı videolardan bir tam itiş çevrimi (idx 9–25) iki çözünürlükte ölçüldü; her sprite karesi (idx 10–24) ve `carry_jump/02` (idx 92) gözle incelendi. 640×360 için kare bazlı telemetri olmadığından 1280×720 zaman çizelgesi kullanıldı; sprite eşleşmesi bunu destekliyor (korelasyon 0.91–0.99). Diğer klipler ve Godot testleri bu turda yeniden denetlenmedi.

### 8.1 Kurulu Dosya Ölçümü

| Kontrol | Sonuç |
|---|---|
| Zip ↔ `.ctex` | 9 karenin hepsinde `diff_px = 0` |
| Yarı-alfa | 9 karenin hepsinde `0` |
| `push` sınırları | 8 karenin hepsinde `x_max = 160`, `y_max = 219` |
| `carry_jump/02` sınırları | `x_max = 152`, `y_max = 194` (hava pozu; `160/219` ölçütü yalnız `push` için geçerli) |

`y=157/158` satır ortalaması parlaklığı, Bölüm 7.2'deki `x` aralıklarında:

| Kare | `x` | Önce | Şimdi | Fark |
|---|---|---|---|---|
| `push/04` | 72–85 | 103→82 | 76.3→77.5 | 1.15 |
| `push/05` | 73–86 | 95→71 | 70.2→67.4 | 2.76 |
| `push/06` | 103–133 | 102→76 | 87.8→86.1 | 1.65 |
| `push/07` ön | 106–136 | 96→71 | 79.0→78.0 | 1.01 |
| `push/07` arka | 71–86 | 86→71 | 65.5→67.8 | 2.32 |

Kesik başka satıra taşınmamış: bu aralıklarda `y=152–163` boyunca ton kademeli değişiyor.

### 8.2 Canlı İtiş

- **Uyluk kesiği: kapandı.** İki çözünürlükte de `push/04..07` uyluğunda düz yatay çizgi görünmüyor. Gölge uzuv yönünü izliyor.
- **Yarım çevrim pelerin nabzı: kapandı.** Pelerin parlaklığı f0→f7:

| Kaynak | f0 | f1 | f2 | f3 | f4 | f5 | f6 | f7 |
|---|---|---|---|---|---|---|---|---|
| Kurulu `.ctex` | 118.0 | 110.5 | 111.1 | 110.0 | 111.6 | 112.5 | 112.0 | 113.4 |
| Canlı 1280×720 | 117.5 | 109.6 | 109.9 | 109.0 | 110.8 | 111.9 | 110.9 | 112.6 |

  Eski f5–f7 çöküşü (97/94/104) yok; f1–f7 aralığı yalnız 3.4 birim. Çevrimde bir kez f0'da yaklaşık 5–8 birimlik hafif bir parlama kalıyor (minör; 640×360'ta da aynı desen).
- **Malzeme sürekliliği:** Kemer, kırmızı astar ve kol hacmi artık f4–f7'de de okunuyor.
- **Temas:** Avuç taşın yan yüzünde; ölçülen çevrimde `dx = 40.50 px` sabit.

### 8.3 Cila Maddeleri

- `push/02`: kaldırılan uyluğun ucu yuvarlatılmış; köşe okunmuyor.
- `carry_jump/02`: `y=163` düz etek kenarı ve kırıntılar temizlenmiş; pelerin sivri uçlarla bitiyor.

**Kalan minörler (engel değil):** `carry_jump/02`'de en alttaki pelerin ucunun sağ kenarı `x≈67`'de düz dikey, oyun ölçeğinde göze batmıyor. `push` bacak tonu kareler arasında hâlâ değişiyor (`push/03` ve `push/04` arka bacağı diğerlerinden açık). `push/01` komşularından daha düz ve astar ayrıntısı az. `push/04–07` kalça arkasında natif büyütmede köşeli koyu bir ton alanı seçiliyor.

### 8.4 Nihai Karar

Bölüm 7'deki tek bağlayıcı engel kurulu dosyalarda ve canlı kayıtta kapandı; bu kapsamda yeni engel bulunmadı. Bölüm 7'de kapanan beş engelle birlikte açık engel kalmadı.

**OVERALL PASS**
