# v1.23 Sinematik Denetimi, Storyboard ve Üretim Planı (Görev R3 & A6)

> **Hazırlayan:** Tasarım alt ajanı (`v7`) · **Tarih:** 2026-12-22
> **Kapsam:** R3 (ODA 04 `awakening_vigil` ara sahnesi) + A6 (ODA 30 `core` Final sinematikleri)
> **Kanon Kaynakları:** `docs/qa/v123/BRIEF.md`, `docs/specs/ENEMY_LORE_ART_BIBLE.md`, `docs/specs/CANON_SPINE_2026.md`, `docs/specs/refs/prompts/final.md`
> **Kural:** Bu belge yalnızca denetim, storyboard ve üretim planıdır; hiçbir oyun dosyası değiştirilmemiş, kredi harcayan üretim yapılmamıştır.

---

## 1. Mevcut Ara Sahnelerin Dürüst Denetimi (`assets/cinematics/*.ogv`)

### 1.1 Oynatıcı ve Tetik Haritası (`scripts/ui/cinematic_overlay.gd`)

Mevcut oynatıcı (`CinematicOverlay`, katman `35`), `VideoStreamTheora` (`.ogv`) oynatır; `.ogv` yüklenemezse aynı adlı `.png` üstünde 5 sn'lik Ken Burns zoom/pan yedeğine düşer.

| ID | Süre | Boyut / Bitrate | Çözünürlük & FPS | Tetiklendiği Oda ve Çağırıcı | Yazılan Bayrak(lar) |
|---|---|---|---|---|---|
| `cs01_awakening_rift` | 5.00 sn | 855 KB · 1368 kbps | 640×360 (kodlu 640×368) · 24 fps | **ODA 04 (`awakening_vigil`)** · `scripts/keeper/keeper_controller.gd:897` (`_vigil_try_finish()`) | `cs_seen_cs01_awakening_rift` (world flag); sahne tamamlanınca `vigil_parted = true` + `SaveManager.save_game()` |
| `cs02_shilda_garden` | 5.00 sn | 2.47 MB · 3959 kbps | 640×360 · 24 fps | **ODA 09 (`decay_garden`)** · `scripts/story/shilda_garden_trust.gd:53,77` | `cs_seen_cs02_shilda_garden` + `shilda_garden_beat = true` |
| `cs03_subject_14` | 4.42 sn | 983 KB · 1780 kbps | 640×360 · 24 fps | **ODA 16 (`experiment_intake`)** · `scenes/rooms/experiment_intake.tscn:28` (`CoatCinematicScript`) | `cs_seen_cs03_subject_14` |
| `cs04_night_1927` | 3.96 sn | 1.23 MB · 2479 kbps | 640×360 · 24 fps | **ODA 25 (`mirrors_1927`)** · `scenes/rooms/mirrors_1927.tscn:30` (`NightEchoScript`) | `cs_seen_cs04_night_1927` |

**ODA 04 (`awakening_vigil`) Tetik Koşulu (Doğrulandı):**
`keeper_controller.gd:878–905`: Oyuncu siluetle konuşmayı bitirip (`vigil_talk_done` veya `awakening_vigil` çözülmüş) **ve** iz bulmacasını tamamladığında (`PuzzleManager.is_solved(&"awakening_vigil_trace")`), `awakening_vigil` çözülür, `seen_keeper = true` yazılır ve `CinematicOverlay.play_once(get_tree(), "cs01_awakening_rift")` çağrılır. Yalnızca sahne gerçekten bitince/atlanınca (`cs_seen_cs01_awakening_rift == true`) `vigil_parted = true` yazılıp Shilda `play_disappear()` ile kaybolur; ölüm/ele geçirilme/sahne çıkışı keserse bir sonraki denemede yeniden oynar.

**Oynatıcıda Tespit Edilen Yapısal Kısıtlar (Uygulama Ajanına Notlar):**
1. **2 Altyazı Limiti:** `cinematic_overlay.gd:268` yalnızca 2 satırı `_elapsed >= _duration * 0.5` noktasında değiştiriyor. 15–20 sn'lik 4–6 planlı ara sahnede zaman damgalı altyazı dizisi (`[{t, text}, ...]`) şart.
2. **Süre Üst Sınırı:** `cinematic_overlay.gd:486` `stream_len > 1.0 and stream_len < 30.0` kontrolü yapıyor. 18 sn `cs01` mevcut sınıra sığar; ancak ileride >30 sn klip gerekirse tavan `60.0` yapılmalı.
3. **Tamamen Sessiz Video:** `VideoStreamPlayer.volume_db = -80.0` ve `AudioManager.set_cinematic_duck(true)` müziği/ortam sesini susturuyor (`audio_manager.gd:865`). Yani ara sahne sırasında oyun neredeyse dilsiz kalıyor. Çözüm: `set_cinematic_duck` müziği tamamen kesmek yerine **-6 dB** alt yatakta tutmalı + `CinematicOverlay` plan zamanlarına bağlı `AudioManager.play_sfx(...)` tetiklemeli (veya `.ogv` içinde Vorbis ses açılmalı).
4. **Denetim Kilidi (`paket_b_canon_audit.gd:282`):** `CUTSCENES.size() == 4` sabit olarak denetleniyor. Final sinematikleri `CUTSCENES` sözlüğünü şişirmek yerine `FinalSequence` içinden ayrı bir oynatıcı çağrısıyla (`play_clip(tree, path, cues)`) açılırsa mevcut Paket B denetimi bozulmaz.

---

### 1.2 Kliplerin Saniye Bazlı Dürüst İncelemesi

Tüm mevcut klipler `omni_1_2_flash` (5 sn I2V) ile üretilmiş; hepsinde ortak temel sorun **oyunun sert 1927 gotik piksel sanatından kopuk pürüzsüz modern anime illüstrasyon stili** ve **AI videoya yakın/orta planda el, yüz, parmak ve mekanik obje hareketi yüklenmesi**dir.

#### `cs01_awakening_rift.ogv` (ODA 04 · 5.00 sn · 855 KB) — **EN ZAYIF / KÖKTEN YENİLENMELİ (R3)**
- **0.0–5.0 sn (Mekân ve Kanon Kopuşu):** ODA 04 mor-arduvaz sütunlu, kırmızı örümcek zambaklı, şamdanlı bir nöbet koridorudur (`~/.cache/trr_qa/base/04_awakening_vigil.png`). Klipte ise demir karyolalı bir yatak odası vardır. Ön plandaki pirinç cep saati Noroi'nin gövdesi kadar dev (perspektif hatası) ve ibreleri **~3:10 / 2:15** civarında (03:14 değil; üstelik kanonda tesis saatleri 03:14'te, Noroi'nin cep saati 6'da durur).
- **0.0–5.0 sn (Karakter Kanon Hatası):** Sağdaki taş kemerde duran kadın figürü **siyah saçlı** gölgedir — Shilda'nın en temel kimlik işareti olan **kül-beyazı uzun saç** ve **216 cm** boy yok edilmiştir. Yatağın üstünde süzülen yarı saydam pembe-kızıl figür ise "bedenin geride kalması" yerine ucuz bir anime hayalet/familiar gibi durmaktadır.
- **0.0–1.5 sn:** Noroi karton maket gibi tamamen donuk; göz kırpma, nefes, baş hareketi yok; yalnızca yapay mikro-sallantı var.
- **1.5–3.5 sn (Erime):** Yatağın üstündeki pembe figürün kolları ve başı anatomisizce eriyip biçim değiştiriyor; Noroi'nin battaniye üstündeki sağ el parmakları yumuşayıp kaynıyor.
- **2.5–5.0 sn (Clipping & Tempo):** Saçılan kırmızı yapraklar sağdaki figürün gövdesinin içinden geçiyor, figürün etek/bacak hattı bulanıklaşıyor. Tek statik plan 5 sn sürdüğü için hiçbir dramatik ritim yok.

#### `cs02_shilda_garden.ogv` (ODA 09 · 5.00 sn · 2.47 MB)
- **Boyut Şişmesi:** 5 sn için **2.47 MB (3959 kbps)** — dönen yaprak gürültüsü Theora sıkıştırmasını patlatmış.
- **0.0–4.5 sn (Çiçek & El Erimesi):** Noroi'nin göğsündeki çiçek `0.0–0.5 sn`'de parlayan kızıl yıldız efekti, `1.0–2.5 sn`'de mutasyona uğramış zambak, `3.0–4.5 sn`'de tekrar kızıl ışık topu oluyor. Shilda'nın çiçek üstündeki sağ el parmakları `1.5–4.5 sn`'de titreyip eriyor; Noroi'nin göğsündeki sol el parmakları ve palto düğmeleri kaynıyor.
- **2.0–4.5 sn (Asa & Yüz Kayması):** Shilda'nın sol elindeki asanın üst halkası ve 4 kollu yıldızı hafifçe bükülüp asimetrikleşiyor; kamera yakınlaşırken çene/dudak hattı yumuşuyor, saç telleri koldan doğup kayboluyor. Diz çöktüğü için 216 cm boy hissi de silinmiş.

#### `cs03_subject_14.ogv` (ODA 16 · 4.42 sn · 983 KB)
- **0.5–2.5 sn (Ucuz Glow & El Erimesi):** Göğüsteki kızıl kıymık ışığı `1.5–2.5 sn`'de parmakları yutan devasa dairesel/kalp benzeri parlak kırmızı bir halkaya (AI slop glow) dönüşüyor; Noroi'nin sol el parmakları ışığın içinde eriyor.
- **1.5–3.5 sn (Yüz Kayması):** Göz kapakları asimetrik kapanıp açılıyor (`2.0–2.5 sn` göz biçimi yamuluyor), dudak yapay kasılıyor.
- **0.0–4.4 sn (Arka Plan & Göz Yönü):** Arkadaki aynada gerçek yansıma yok (koyu bulanık leke); masa üstündeki yırtık fotoğraf perspektifi kayıyor.

#### `cs04_night_1927.ogv` (ODA 25 · 3.96 sn · 1.23 MB)
- **0.5–3.5 sn (EN AĞIR HAREKET BOZULMASI — Vana & El):** X'in sağ eli demir vana tekerleğini tutuyor ama tekerlek **dönmüyor**; `1.5–2.5 sn`'de parmaklar tekerlek kollarından ayrılıp boşlukta kayıyor; `3.0–3.5 sn`'de X kolunu aniden aşağı çekerken eli siyah pelerinin içinde eriyip yok oluyor.
- **1.0–3.5 sn (Shilda Elleri & Yüz Morfu):** Camdaki iki elde `2.0–3.0 sn`'de parmak uzaması, başparmak bükülmesi ve `3.5 sn`'de pozisyon atlaması var. Yüz ifadesi `0.0 sn` (endişeli) → `1.5–2.5 sn` (çenesi yamulan açık ağız) → `3.5 sn` (aniden donuk bakış) şeklinde tutarsız morfluyor.
- **Kanon Çelişkisi:** `CANON_SPINE_2026.md` K-03/§1.1'e göre 17 Haziran 1927 03:14'te kör edici **ışık** yüzünden Shilda camın ardındakinin yüzünü göremez, kilit sesini duyar ve bayılır. Klipte ise ateş/duman arkasından fantezi kapüşonlu bir figürün denizaltı vanası çevirişini izliyor; kapalı odada saçı rüzgârla savruluyor.

> **KRİTİK KANON & REFERANS UYARISI (Noroi'nin Kırmızı Gözü — Sağ / Sol Kilidi):**
> `docs/qa/v123/BRIEF.md` ve görev kuralı açıkça **"Noroi'nin sağ irisi her formda kırmızı"** der. Oysa mevcut `assets/portraits/portrait_noroi.png`, `portrait_noroi_sad.png`, `docs/specs/refs/noroi_design_board.png` (*Bust Front*) ve eski `cs01`/`cs03`'te kırmızı iris **izleyiciye göre sağda (= Noroi'nin anatomik SOL gözü)** çizilmiştir (yalnız `noroi_design_board.png` *Bust Three-Quarter*'da anatomik sağ gözün altında kızıl iz vardır).
> **KARAR (ana thread, 2026-12-22):** Onaylı portre ve pano esas alınır: kırmızı iris **izleyicinin SAĞINDAKİ** göz, diğeri gri. Portreler aynalanmaz. Promptlar buna göre düzeltildi.

---

## 2. Finalin Mevcut Akışı (`final_sequence.gd` & `final_x_actor.gd`)

Mevcut final (`scripts/story/final_sequence.gd`, 873 satır) baştan sona ODA 30 (`core`, `~/.cache/trr_qa/base/31_core.png`) içinde tek kamerada, yer tutucu radyal daire (`_make_glow`) ve `Line2D` efektleriyle oynar. `FinalXActor` (`scripts/story/final_x_actor.gd`) 104×128 piksel `assets/characters/x_sheet.png` (4 animasyon: `idle`, `walk`, `reach`, `vanish`, `HEIGHT = 86`, arkasında `_draw()` ile 5 iç içe soğuk mavi-gri daire) kullanır.

| Sıra | Kod Aşaması (`final_sequence.gd`) | Mevcut Görsel Uygulama | Mevcut Zayıflık | Yeni Tasarımda Rol |
|---|---|---|---|---|
| 1 | `_place_actors()` (s. 299) | Shilda, Noroi +70 px yanına koyulur (`OBSERVE`). | — | **Oyun İçi** (kurulum + `soul_slash` hamlesi) |
| 2 | `_seal_break()` (s. 308) | Kristal üstünde **4 adet 3 px kırmızı `Line2D`**, `soul_slash_wave.gd`, `0.5s` flaş, çizgiler 2.2× büyüyüp silinir. | **A5/A6:** 4 düz çizgi + tek flaş = final doruğu için çok cılız. | **Tam Ekran Sinematik (`fin01`, Plan F1)** — A5 oda içi kırılma flaşından match-cut |
| 3 | `_shilda_human()` (s. 360) | 54 px krem radyal daire + sprite 1.18× `modulate` darbesi + `set_human_form(true)`. | 68 yıllık bağın çözülüşü neredeyse görünmüyor. | **Tam Ekran Sinematik (`fin01`, Plan F2–F3)** → oyun içi `human_idle` + `"Ellerim…"` |
| 4 | Diyalog 1 + `_souls_verdict()` (s. 147–161, 273) | 5 satır (`together`/`apart` dalı) + 3 olasılıklı nötr ruh hükmü (`SoulManager`). | Oyuncu hızında okuma & dinamik dal gerektiriyor. | **Oyun İçi** (değişmez; `final_sequence_audit.gd` uyumu) |
| 5 | `_exit_door_opens()` (s. 342) + Gizli Ses (s. 166) | `x=880` konumunda 80 px beyaz radyal ışık açılır; `UNKNOWN_VOICE ("???")`: *"Demek sonunda başardınız."* → Shilda: *"Bu ses…"* | Güçlü bir gerilim kurulumu, giriş öncesi mükemmel köprü. | **Oyun İçi** → kapı ışığına match-cut |
| 6 | `_x_enters()` (s. 394) | `FinalXActor` +190 px sağda `alpha 0→1` belirir (`x_revealed`). | Büyük kötü (Kurucu X) ilk kez görünüyor ama sadece fade-in oluyor. | **Tam Ekran Sinematik (`fin02a`, Plan F4–F5)** → oyun içi `FinalXActor` |
| 7 | Yüzleşme Diyaloğu (s. 172–198) | 18 satır X–Shilda–Noroi yüzleşmesi (*"Bırakmadım, izledim."*, *"Bu bir deneydi."*). | Uzun okuma; videoda dondurulmamalı. | **Oyun İçi** (mevcut portre + diyalog kutusu) |
| 8 | `_domain_screens()` (s. 414) | 2×2 `GridContainer` içinde 4 statik piksel monitör (`assets/trr_refresh/screens/domain_01..04.png`, `BOYUT 01–04`). | İkonik piksel monitörler zaten iyi; kredi harcamaya değmez. | **Oyun İçi** (CRT tarama çizgisi + `seal_key` tıklamasıyla cilalanır; `domains == 4` denetimi korunur) |
| 9 | `_shard_pull()` (s. 459) | Göğüste 26 px kırmızı daire → `x.play_reach()` → **10 px kırmızı yuvarlak nokta** 0.9 sn düz kayar → `player.hold_pose(&"land", 1)`. | **A6'NIN EN BÜYÜK SORUNU:** Oyunun en sarsıcı anı 10 px'lik kırmızı bir dairenin kaymasıyla geçiştiriliyor; X'in kırmızı nesnesi hiç yok! | **Tam Ekran Sinematik (`fin02b`, Plan F6–F9)** → oyun içi `hold_pose(&"land", 1)` + `"Noroi!"` |
| 10 | Kıymık Sonrası Diyalog (s. 206–218) | 9 satır (*"Göğsündeki kıymığı söktünüz…"*, *"Diğer kapılar siz olmadan açılmıyor."*). | Okuma temposu oyuncuda olmalı. | **Oyun İçi** |
| 11 | `_portal_leave()` (s. 506) | X yanında 44 px mor radyal daire + X'in son repliği + `play_vanish()` (5 kare). | Ucuz mor daire fantezi portalı gibi duruyor. | Replik oyun içi → **Tam Ekran Sinematik (`fin03`, Plan F10–F11)** → oyun içi (X yok) |
| 12 | Kapanış (`together` / `apart`) + `_title_card()` + `_part_two_teaser()` + `_credits()` | `together` (8 satır) veya `apart` (`_shilda_departs()` + 3 satır) → `THE ROOM REMEMBERS / BÖLÜM I SONU` → `BÖLÜM II · Yakında` → Jenerik → `game_completed`. | `final_sequence_audit.gd` bu düğümleri (`PartOneCard`, `PartTwoTeaser`, `FinalCredits`) ve iki dalı doğrudan doğruluyor. | **Oyun İçi** (0 kredi, 0 MB, keskin tipografi, %100 audit uyumu) |

---

## 3. Tek Sanat Dili, Üretim Stratejisi ve Geçiş Kuralları

### 3.1 Stil Kilidi ("AI Slop" ve Stil Kopuşu Nasıl Engellenir?)
- **Tek Görsel Dil:** Oyun içi piksel arka planlar (`04_awakening_vigil.png`, `31_core.png`) ile diyalog portreleri (`assets/portraits/portrait_*.png`) arasında köprü kuran **koyu 1927 gotik mürekkep/oyma illüstrasyon + ince film/piksel dokusu** (yüksek kontrastlı arduvaz-obsidyen gölgeler, sert kenar hatları, kısıtlı resmi palet: `#221B27`, `#322A39`, `#493F51`, `#AB98A9`, `#E1D3D1`, `#7E2D3A`, `#521D29`).
- **On-Twos (12 fps etkili hareket):** 24 fps akıcı gacha-anime yerine 12 fps'e yakın ağır, dingin tempo; 640×360 piksel sprite'lardan tam ekran sinematiğe geçişte "farklı bir oyunun videosu girdi" şokunu kırar.
- **Yüz / El / Yakın Plan Yasağı (I2V için):** AI video (`omni_1_2_flash`) **yalnızca** atmosfer, duman, parçacık, ışık kırılması, uzak/geniş plan siluet ve yüzsüz figür hareketinde kullanılır. Yakın plan el (`F3`), mekanik nesne (`F6`), yüz/göz (`P4`), 3 karakterli kompozisyon (`F5`, `F9`) ve donmuş saat (`P1`) **%100 durağan yüksek çözünürlüklü kare + RGBA katman parallax / FFmpeg-Godot 2D animasyonu** ile üretilir (0 Veo kredisi, sıfır erime!).

### 3.2 Oyun İçi ↔ Tam Ekran Kesintisiz Geçiş Protokolü
1. **Optik Match-Cut:** Her giriş-çıkış ortak görsel çapa taşır (örn. `soul_slash` flaşı → `fin01` açılış flaşı; `ExitDoorLight` soğuk ışığı → `fin02a` ters ışığı; `fin02b` Noroi çöküş darbesi → oyun içi `hold_pose(&"land", 1)`).
2. **Mekân Palet Devamlılığı:** ODA 04 sinematiği (`cs01`) mutlaka ODA 04'ün soğuk mor-arduvaz sütun, yüksek sivri pencere, şamdan ve koyu kırmızı örümcek zambak atmosferini (`04_awakening_vigil.png`) taşır. Final sinematikleri (`fin01`–`fin03`) mutlaka ODA 30'un siyah tutulma halkası, karanlık ufuk ve kırık obsidyen kristal atmosferini (`31_core.png`) taşır.
3. **Ses Köprüsü (J-Cut / L-Cut):** `awakening.ogg` / `finale.ogg` sinematiğe girerken kesilmez, `-6 dB`'ye yumuşakça iner; kesme noktasından `0.25 sn` önce tetiklenen `SoundBank` SFX'i (örn. `clock_tick`, `soul_slash`, `wall_break`) geçiş dikişini gizler.

### 3.3 Ortak Sabit Stil Bloğu ve Evrensel Negatif Liste (Tüm İngilizce Promptlar İçin)

Her üretim promptunun başına `[STYLE_LOCK]` ve negatif listesine `[NEG_LOCK]` eklenir:

```text
[STYLE_LOCK]
Dark 1927 gothic visual-novel illustration in muted ink-and-cel style matching a 16-bit dark gothic pixel-art game. Strict restrained palette: deep void obsidian (#221B27), dark slate stone (#322A39), weathered charcoal (#493F51), pale lilac cold rim-light (#AB98A9), muted ivory (#E1D3D1), deep dried crimson (#7E2D3A, #521D29). Heavy architectural stone, rusted iron and aged brass, cold damp mist, sharp clean linework, subtle fine grain, theatrical chiaroscuro lighting. 16:9 widescreen cinematic framing.
```

```text
[NEG_LOCK]
neon glow, oversaturated red or pink aura, giant glowing energy orb, heart-shaped glow, halo, angel wings, horns, medieval plate knight armor, fantasy wizard effects, sci-fi laser beam, modern clothing, glossy 3D CGI, chibi proportions, generic bright anime sparkles, melting fingers, extra fingers, distorted eyes, warping staff, text, subtitles, watermark, UI elements, logos, letterbox bars baked into art
```

---

## 4. Storyboard I — ODA 04 Ara Sahnesi (`cs01_awakening_rift` · R3)

- **Hedef Süre:** **18.0 sn** · **Plan Sayısı:** **5 plan** (P1–P5)
- **Tetik:** ODA 04 (`awakening_vigil`), `keeper_controller.gd:897`, bayrak `cs_seen_cs01_awakening_rift` → `vigil_parted = true`
- **Bilgi Kapısı Kilidi (`CANON_SPINE_2026.md` §3.2):** Yalnız R0 (ölünce beden kalır), R1 (uzakta `???`), R2 (siluetle yüz yüze). **YASAK:** "Shilda" adı, "1927/1921" yazılı tarih açıklaması, "X", "kıymık", "68 yıl".
- **Müzik Yatağı:** `assets/audio/music/awakening.ogg` (`-6 dB` kesintisiz devam)

### Plan Tablosu (ODA 04 · 18.0 sn)

| Plan | Süre (Zaman) | Kadraj & Kamera | Kim Nerede | Işık | Tek Cümlelik Eylem | Ses Anı (`SoundBank`) | Replik / Altyazı (Mevcut Metin Genişletilmiş) | Geçiş | Üretim Yöntemi & Model |
|---|---|---|---|---|---|---|---|---|---|
| **P1** | 3.5 sn (0.0–3.5) | Yakın plan nesne detayı · Yavaş 1.0→1.06× itme | ODA 04'ün gölgeli taş sütununda asılı çatlak pirinç tesis saati (insan yok) | Pencereden sızan soğuk soluk lila (`#AB98A9`) eğik ışık şeridi, derin `#221B27` gölge | Akrep 3'ü az geçmiş, yelkovan tam **14**'te donmuş dururken sarkaç kıpırdamaz, yalnız toz zerrecikleri süzülür. | `0.0s`: `clock_tick` (tek ağır tık, sonra donuk sessizlik) | *"Saat 03:14'te durmuş."* (`0.3–3.3s`) | 0.25 sn sert karartmalı kesme | **Katmanlı Durağan Kare + Parallax** (`nano3` + `gflow image layers` + FFmpeg toz/itme) · **0 Veo kr** |
| **P2** | 4.0 sn (3.5–7.5) | Geniş plan (düşük açı) · Yavaş sağa yatay kaydırma | Sol-orta taş zeminde Noroi'nin koyu 1995 paltolu hareketsiz düşmüş bedeni (yüz görünmez, katı beden); sağ-orta zeminde dar koyu-kızıl yarık | Soğuk ay-lila pencere ışıkları, yarıktan sızan kısıtlı koyu kızıl (`#7E2D3A`) alt yansıma | Yarıktan ince koyu-kızıl duman ve birkaç kül zerreciği yavaşça yükselirken düşmüş beden taş zeminde kıpırdamadan kalır. | `3.6s`: `death_chord` (çok kısık, -12 dB) + rüzgâr/duman fısıltısı | *"Düştüğün yerde bedenin kalıyor."* (`3.8–7.2s`) | 0.2 sn düz kesme (aynı koridor ekseni) | **Google Flow I2V** (`nano3` başlangıç karesi → `omni_1_2_flash`, 4s) · **4–10 kr** |
| **P3** | 3.5 sn (7.5–11.0) | Orta-geniş plan (ters ışık) · 3 katmanlı yavaş yatay parallax | Uzak taş kemerin altında, 216 cm boyuyla sütunlara denk yükselen uzun kül-beyazı saçlı figür (`???`), yüz gölgede, sağ elinde sade yıldız-halkalı asa; ön planda koyu sütun ve şamdan | Arkadaki uzun gotik pencereden soğuk fildişi-lila ters ışık; saç kenarı gümüş parlar, yüz tamamen gölgede | Fiziksel, hareketsiz siluet koridorun ucundan izler; yalnızca uzun kül-beyazı saçının uçları ve elbise eteği hafifçe kıpırdar. | `7.6s`: `curse_whisper` (-10 dB) + `breath` | *"Koridorun ucunda biri duruyor; her uyanışını izliyor."* (`7.8–10.8s`) | Düz kesme (karşı açı) | **Katmanlı Durağan Kare + 3 Katman Parallax** (`nano3` + `gflow image layers` + FFmpeg) · **0 Veo kr** |
| **P4** | 4.0 sn (11.0–15.0) | Omuz üstü 3/4 yakın-orta plan · Çok yavaş 1.0→1.04× yakınlaşma | Sol ön planda Noroi (179 cm, kül-beyazı dağınık saç, koyu 1995 palto) koridorun derinliğine dönüp bakar; sağ arka planda bulanık kemer | Soldan gelen soğuk pencere kenar ışığı; gölgedeki yüzünde **izleyicinin sağındaki irisi** keskin koyu kızıl (`#7E2D3A`) parlar | Noroi sessizce nefes alır, bir kez yavaşça göz kırpar ve bakışını koridorun ucuna kilitler. | `11.2s`: `breath` (-6 dB) + `footstep` (uzak yankı) | *"Kimsin sen?"* (Noroi — `awakening_vigil.json` yankısı, `11.6–14.6s`) | 0.2 sn kesme | **Katmanlı Durağan Kare + 2 Kare Göz Kırpma/Saç** (`nano3` açık/kapalı göz 2 varyant + parallax) · **0 Veo kr** |
| **P5** | 3.0 sn (15.0–18.0) | Orta-geniş plan · Sabit kamera, hafif geri çekilme | Siluetin az önce durduğu sağ taş zeminde tek bir koyu kırmızı örümcek zambak; kemer altı artık boş | Şamdanın soluk sıcak fildişi ışığı + soğuk lila taş gölgesi | Boşalan noktadan yükselen soluk lila/fildişi kül zerrecikleri sağdaki çıkış kapısına doğru sürüklenir; yerde yalnız kırmızı zambak kalır. | `15.1s`: `echo_playback` (-8 dB) → `17.6s`: `door_open` ipucu (J-cut) | *"Sağdaki kapıya kadar izimi sür."* (`awakening_vigil.json`, `15.2–17.7s`) | 0.22 sn yumuşak kararma → ODA 04 `keeper.play_disappear()` | **Google Flow I2V** (`nano3` başlangıç karesi → `omni_1_2_flash`, 4s → 3.0s trim) · **4–10 kr** |

### ODA 04 Referans ve İngilizce Üretim Promptları

- **P1 (Donmuş 03:14 Saati · Katmanlı Kare):**
  - *Referanslar:* `~/.cache/trr_qa/base/04_awakening_vigil.png` (mimari/palet referansı).
  - *Görsel Prompt (`nano3`, 16:9):* `[STYLE_LOCK] Close-up of a weathered 1920s aged-brass and dark-iron institutional wall clock mounted on a damp gothic stone pillar inside a dim arched corridor. The cracked glass face clearly shows Roman numerals with the short hour hand just past III and the long minute hand frozen precisely at 14 minutes past three (03:14). Heavy stationary pendulum underneath, faint cobwebs, diagonal shafts of cold pale-lilac light (#AB98A9) with floating dust motes. Deep obsidian shadows (#221B27). No characters, no hands, no modern clock design.`
- **P2 (Geride Kalan Beden & Kırmızı Yarık · I2V):**
  - *Referanslar:* `docs/specs/refs/noroi_design_board.png` (palto rengi/silueti), `~/.cache/trr_qa/base/04_awakening_vigil.png`.
  - *Başlangıç Karesi Prompt (`nano3`, 16:9):* `[STYLE_LOCK] Wide low-angle shot down a ruined 1927 gothic stone hall with tall pointed arched windows, stone pillars, and a wrought-iron candlestick. On the left stone floor lies the solid, motionless body of a slender young man (179 cm, ash-white messy hair turned away, dark weathered charcoal 1995 trench coat and scarf), completely physical and solid, NOT a ghost. To the right, a jagged narrow floor fissure glows softly with restrained deep dried-crimson (#7E2D3A) light, emitting thin wisps of dark crimson dust. Cold lilac moonlight from tall arches.`
  - *Video Prompt (`omni_1_2_flash`, 4s, `i2v`):* `Very slow subtle camera pan right across the dark gothic stone hall. The fallen figure in the dark coat remains completely motionless on the floor. Thin wisps of dark crimson dust and cold mist rise gently from the narrow floor fissure. Subtle flickering dust in the cold moonlight beams. Still, solemn 12fps-style restrained animation, zero face or hand movement, zero warping.`
- **P3 (216 cm Siluet · Katmanlı Parallax):**
  - *Referanslar:* `docs/specs/refs/shilda_canonical_sheet.png`, `assets/portraits/portrait_shilda.png`, `~/.cache/trr_qa/base/04_awakening_vigil.png`.
  - *Görsel Prompt (`nano3`, 16:9):* `[STYLE_LOCK] Medium-wide backlit silhouette shot inside a tall gothic stone corridor. Standing beneath a distant pointed stone archway is Shilda: an extraordinarily tall, slender physical woman (216 cm, towering beside the stone pillar), with extremely long ash-white hair (#E1D3D1, #AB98A9) cascading nearly to the floor, a small dark-crimson spider lily ornament tucked in her hair, wearing a floor-length black-and-burgundy gothic gown. Her face is entirely veiled in deep shadow, only cold pale-lilac rim light outlines her hair, shoulders, and the slender dark-silver staff with a small star-cross ring planted upright in her right hand (no glow, no halo). Foreground dark pillar and unlit iron candelabra frame the left edge for parallax depth.`
- **P4 (Noroi'nin Bakışı · Katmanlı + 2 Kare Göz Kırpma):**
  - *Referanslar:* `docs/specs/refs/noroi_design_board.png`, `assets/portraits/portrait_noroi.png` (göz yönü bu portredeki gibi: kırmızı iris izleyicinin SAĞINDA).
  - *Görsel Prompt (`nano3`, 16:9):* `[STYLE_LOCK] Over-the-shoulder three-quarter medium close-up of Noroi (slender pale young man, 179 cm, tousled ash-white hair, dark charcoal 1995 coat with high collar and muted maroon scarf accent) turning his head toward a dim stone archway on the right. Crisp facial lighting from cold pale-lilac window rays: the eye on the RIGHT SIDE OF THE IMAGE (viewer's right, exactly as in the attached portrait) has a sharp, unmistakable deep crimson-red iris (#7E2D3A), while the eye on the LEFT SIDE OF THE IMAGE is pale ash-grey. Calm, weary, questioning expression. Dark blurred gothic arches behind him.`
  - *İkinci Kare (`nano3` `i2i`, `--ref P4`):* `Exact same frame, composition, lighting, and clothing; only Noroi's eyelids are softly closed mid-blink.` (FFmpeg ile `0.15 sn` göz kırpma + 1.04× yumuşak itme.)
- **P5 (Kırmızı Zambak & Dağılan İz · I2V):**
  - *Referanslar:* `docs/specs/refs/shilda_canonical_sheet.png` (örümcek zambak detayı), `~/.cache/trr_qa/base/04_awakening_vigil.png`.
  - *Başlangıç Karesi Prompt (`nano3`, 16:9):* `[STYLE_LOCK] Medium-wide shot of an empty dark gothic stone corridor floor beneath a tall arched doorway leading right. Where a tall figure stood moments ago, only a single fresh deep-crimson red spider lily rests upright on the cold slate stones, beside a wrought-iron candlestick. Sparse pale-lilac and ivory dust motes hang in the air leading toward the heavy dark doorway on the right. Melancholic cold stone lighting.`
  - *Video Prompt (`omni_1_2_flash`, 4s, `i2v`):* `Gentle slow pull-back camera. The single red spider lily remains completely still on the stone floor. Sparse pale-lilac and ivory ash motes drift slowly upward and glide rightward toward the dark arched doorway, fading out gently. Subtle candle flicker. Calm, restrained dark gothic animation, no morphing, no bright glow.`

---

## 5. Storyboard II — Final Sekansı (ODA 30 `core` · A6)

- **Toplam Tam Ekran Sinematik:** **4 klip, 11 plan, 38.0 sn** (`fin01`: 11.0 sn · `fin02a`: 6.5 sn · `fin02b`: 13.5 sn · `fin03`: 7.0 sn)
- **Oyun İçi Sprite Blokları:** 5 blok (Kurulum, Ruh Hükmü + Çıkış Işığı, Yüzleşme + `BOYUT 01–04`, Kıymık Sonrası Diyalog, `together`/`apart` Kapanış + `BÖLÜM I SONU` Kartı + Jenerik)
- **Müzik Yatağı:** `assets/audio/music/finale.ogg` (`-5 dB` kesintisiz; `fin02b` F8 kopuş anında 0.5 sn sessizlik vurgusu → sonra geri yükseliş!)

### 5.1 Klip `fin01_seal_and_shilda` (11.0 sn · 3 Plan — Mühür Kırılması & Shilda'nın Dönüşümü)
- **Giriş Köprüsü:** Oyun içinde Noroi `soul_slash_wave` atar, A5 oda içi kristal çatlama flaşı zirve yaptığında (`#E1D3D1`, `0.12 sn`) doğrudan F1'e kesilir.
- **Çıkış Köprüsü:** F3 sonunda fildişi gün ışığı açılırken oyun içine dönülür → `keeper.set_human_form(true)` aktif, Shilda ilk repliğini söyler: *"Ellerim…"*

| Plan | Süre (Zaman) | Kadraj & Kamera | Kim Nerede | Işık | Tek Cümlelik Eylem | Ses Anı | Replik | Geçiş | Üretim Yöntemi & Model |
|---|---|---|---|---|---|---|---|---|---|
| **F1** | 4.0 sn (0.0–4.0) | Geniş plan · Hızlı sarsıntılı geri çekilme | ODA 30 Çekirdek merkezinde dev obsidyen-kızıl kristal, arkasında siyah tutulma halkası (`31_core.png`); solda küçük siluet olarak Noroi, sağda Shilda | Kristal çatlaklarından fışkıran keskin fildişi ve koyu kızıl ışık, tutulma arkası derin `#221B27` | Kristali saran dört kalın koyu-kızıl mühür bağı çatlayıp cam kırıkları gibi parçalanır; taş zemine kırık kıvılcımlar saçılır. | `0.0s`: `soul_slash` → `1.4s`: `wall_crack` → `2.2s`: `wall_break` + `seal_open` | *(yok — saf aksiyon)* | `3.8s`: kısa fildişi ışık patlaması → F2 | **Google Flow I2V** (`nano3` baş+son kare → `omni_1_2_flash`, 4s) · **4–10 kr** |
| **F2** | 3.5 sn (4.0–7.5) | Orta-geniş 3/4 yan plan · Yavaş dikey yukarı-aşağı süzülüş | Merkezde 216 cm Shilda (kül-beyazı uzun saç, siyah-bordo gotik elbise, sağ elinde yere dikili asa — hale YOK); arka planda kırık kristal ve sakinleşen tutulma | Çevresindeki koyu kızıl mühür parçacıkları soğuk fildişi gün ışığına çözülür | Mühür bağının ince kızıl kıvılcımları Shilda'nın omuzlarından dökülüp söner; gergin duruşu gevşer, uzun beyaz saçı dinginleşir. | `4.2s`: `rebirth_chord` (-6 dB) + ince cam tınısı | *(yok)* | 0.2 sn kesme | **Google Flow I2V** (`nano3` baş+son kare kilidi → `omni_1_2_flash`, 4s → 3.5s trim) · **4–10 kr** |
| **F3** | 3.5 sn (7.5–11.0) | Yakın plan el detayı (yüz kadraj dışı) · Çok yavaş 1.0→1.05× yakınlaşma | Çerçeve ortasında Shilda'nın göğüs hizasında açık tuttuğu solgun iki eli (siyah dantel manşetli); arka planda yumuşak fildişi kapı ışığı | Üstten gelen ılık fildişi-gümüş ışık | Avuçlarından son soluk lila mühür tozları yükselip dağılır; elleri ilk kez özgür ve fiziksel dinginlikte kalır. | `8.0s`: `breath` (-8 dB) + yumuşak yaylı sönüş | *"Ellerim…"* (oyun içi ilk replikle L-cut köprü) | 0.25 sn fildişi flaş → oyun içi `human_idle` | **Katmanlı Durağan Kare + Parçacık** (`nano3` + FFmpeg/Godot süzülen toz) · **0 Veo kr** |

### 5.2 Oyun İçi Blok F-01 (`final_sequence.gd:147–170`)
- Diyalog 1 (`"Ellerim…"` … `"Kapının ardında gün ışığı var."`) → `_souls_verdict()` (3 dal) → `_exit_door_opens()` (`x=880` gün ışığı) → `UNKNOWN_VOICE ("???")`: *"Demek sonunda başardınız."* → Shilda: *"Bu ses…"*
- **Gerekçe:** Oyuncunun ruh sayısına ve `together`/`apart` kararına göre dallanır; diyalog okuma hızı oyuncudadır.

### 5.3 Klip `fin02a_x_enters` (6.5 sn · 2 Plan — Kurucu X'in Girişi)
- **Giriş Köprüsü:** Shilda *"Bu ses…"* dediğinde açık kapının beyaz ışığı büyürken doğrudan F4'e kesilir.
- **Çıkış Köprüsü:** F5 tablosundan 0.15 sn kesmeyle oyun içine dönülür; `FinalXActor` tam o sağ konumda (`x_revealed = true`) hazırdır.

| Plan | Süre (Zaman) | Kadraj & Kamera | Kim Nerede | Işık | Tek Cümlelik Eylem | Ses Anı | Replik | Geçiş | Üretim Yöntemi & Model |
|---|---|---|---|---|---|---|---|---|---|
| **F4** | 3.5 sn (0.0–3.5) | Geniş düşük açı (kapı eşiği) · Çok yavaş ileri itme | Sağ-orta kapı eşiğinde uzun koyu 1920'ler paltolu, derin kapüşonlu, **yüzsüz** Kurucu X (`portrait_x.png` / `x_sheet.png`) | Arkadan kör edici soğuk fildişi-buz mavisi ters ışık; yüz boşluğu zifiri `#221B27`, omuzlarda keskin gümüş kenar ışığı | X soğuk ters ışıktan sakin ve ölçülü iki adım öne çıkar; uzun paltosunun etekleri ağırça dalgalanır, başını hafifçe sola çevirir. | `0.4s` & `1.9s`: ağır taş üstü `footstep` (yankılı, düşük perde) | *"Merhaba, Shilda."* (opsiyonel ses anı veya oyun içine bırakılır — **öneri: repliksiz, sessiz tehdit**) | Düz kesme | **Google Flow I2V** (`nano3` başlangıç karesi → `omni_1_2_flash`, 4s → 3.5s trim) · **4–10 kr** |
| **F5** | 3.0 sn (3.5–6.5) | Geniş yan tablo · 3 katmanlı yavaş yatay kayma | Solda 179 cm Noroi (önde) ve 216 cm Shilda (hemen arkasında, belirgin biçimde uzun, asası dik); sağda uzak eşikte hareketsiz X; ortada dumanı tüten kırık kristal | Solda sönük kızıl-lila oda ışığı, sağda X'in arkasından sızan keskin soğuk beyaz ışık (iki dünya çarpışması) | Üç figür sessizce karşı karşıya donar; kırık kristalin ince dumanı aralarından yükselir. | `3.6s`: düşük bas drone (`death_chord` yavaş/kısık) | *(yok — hemen oyun içi `"Kurucu…?"`)* | 0.15 sn doğrudan kesme → oyun içi `FinalXActor` | **Katmanlı Durağan Kare + 3 Katman Parallax** (`nano3` + `gflow image layers`) · **0 Veo kr** |

### 5.4 Oyun İçi Blok F-02 (`final_sequence.gd:172–204`)
- 18 satırlık yüzleşme diyaloğu (`"Kurucu…?"` → `"Bırakmadım, izledim. Kayıt böyle daha temiz."` → `"Bu bir deneydi."` → `"Şimdiye kadarki en başarılı deneklerim sizsiniz."`) → `_domain_screens()` (`BOYUT 01–04`, 4 piksel CRT monitör) → X: *"İlk boyuttan çıkmanız beklediğimden uzun sürdü."*
- **Gerekçe:** En yoğun hikâye ifşası burada; oyuncunun metni kendi hızında okuması zorunlu. `domain_01..04.png` zaten oyunun piksel estetiğiyle uyumlu ve `domains == 4` denetimine bağlı.

### 5.5 Klip `fin02b_shard_pull` (13.5 sn · 4 Plan — Kırmızı Nesne ile Çekirdek Kıymığının Sökülmesi · A6 DORUK)
- **Giriş Köprüsü:** X *"İlk boyuttan çıkmanız beklediğimden uzun sürdü."* satırını kapattığı anda `seal_key` mekanik tık sesiyle (J-cut) F6'ya sert kesme.
- **Çıkış Köprüsü:** F9'daki kamera sarsıntısı + kızıl flaş sönüşü doğrudan oyun içi `player.hold_pose(&"land", 1)` + Shilda'nın *"Noroi!"* çığlığına bağlanır.

| Plan | Süre (Zaman) | Kadraj & Kamera | Kim Nerede | Işık | Tek Cümlelik Eylem | Ses Anı | Replik | Geçiş | Üretim Yöntemi & Model |
|---|---|---|---|---|---|---|---|---|---|
| **F6** | 3.0 sn (0.0–3.0) | Yakın plan nesne detayı · Yavaş 1.0→1.07× itme | X'in koyu deri eldivenli eli, 1927 yapımı **pirinç-obsidyen kafesli, ortasında koyu kızıl kristal mercek taşıyan silindirik çekim cihazını ("kırmızı nesne")** kaldırır (yüz kadraj dışı) | Derin `#221B27` zemin; pirinç diyafram yaprakları açılırken merceğin içinden soğuk çekirdekli koyu kızıl (`#7E2D3A`) ışık uyanır | Pirinç diyafram tık sesiyle açılır; içindeki kızıl mercek nabız gibi iki kez atıp odaklanır. | `0.3s`: `seal_key` (metalik klik) · `1.5s`: alçak rezonans uğultusu | *(yok)* | Sert kesme | **Katmanlı Durağan Kare + Diyafram/Işık Katmanı** (`nano3` kapalı/açık 2 kare + FFmpeg/Godot kızıl nabız) · **0 Veo kr** |
| **F7** | 3.5 sn (3.0–6.5) | Geniş yan profil plan · Hafif sarsıntılı yavaş yakınlaşma | Sağda X kırmızı nesneyi yatay uzatmış; solda 179 cm Noroi geriye sendeleyip sol göğsünü kavramış; hemen arkasında 216 cm Shilda öne atılırken donakalır | Kırmızı nesneden Noroi'nin sol göğsüne uzanan ince, gergin koyu-kızıl kıvılcım/mürekkep-kor hattı (lazer değil!) tüm odayı keser | Kızıl çekim hattı gerilip titreşirken Noroi'nin paltosu ve saçı sağa doğru çekilir; kıvılcımlar X'e doğru akar. | `3.1s`: `keeper_charge` + gergin tel/akım titreşimi (`curse_whisper` katmanı) | *(yok)* | Hızlı 0.1 sn kesme (aksiyon devamlılığı) | **Google Flow I2V** (`nano3` başlangıç karesi → `omni_1_2_flash`, 4s → 3.5s trim) · **4–10 kr** |
| **F8** | 3.5 sn (6.5–10.0) | Orta-yakın göğüs planı (yüz ve eller kadraj dışı!) · Hızlı sarsıntılı takip | Sol çerçevede Noroi'nin koyu 1995 paltosunun sol göğüs kısmı; sağa doğru boş karanlık alan | Palto kumaşının sol göğsünden yırtılarak çıkan küçük, sivri, koyu kızıl **Çekirdek kıymığı** (`#7E2D3A` + fildişi keskin kenar; dev halo YOK!) | Keskin, cam kırığı boyutundaki kızıl kıymık sol göğüsten duman iziyle kopup hızla sağa, kadraj dışındaki kırmızı nesneye doğru çekilir; palto kumaşı gerilir. | `7.2s`: 0.4 sn müzik kesintisi + keskin cam/kemik kopuşu (`wall_crack` + `hurt`) | *(yok)* | `9.8s`: kısa koyu kızıl darbe flaşı → F9 | **Google Flow I2V** (`nano3` baş+son kare kilidi → `omni_1_2_flash`, 4s → 3.5s trim) · **4–10 kr** |
| **F9** | 3.5 sn (10.0–13.5) | Orta-geniş derinlikli plan · Kamera düşüş darbesi + yavaş sabitlenme | Sağ ön planda bulanık siluet olarak X'in elinde kıymığı yutup kapanan kırmızı nesne; sol arka planda Noroi taş zemine tek dizinin üstüne çökmüş (başı eğik, kül-beyazı saç altından **izleyicinin sağındaki kırmızı irisi** hâlâ sönük parlar); yanında 216 cm Shilda ona uzanır | Kızıl çekim ışığı sönerek soğuk `#322A39`–`#AB98A9` karanlığına döner | Noroi'nin çöküş sarsıntısı durulur; ön plandaki kırmızı nesnenin merceği tık sesiyle kapanıp kararır. | `10.0s`: `land` (ağır çöküş) + `seal_key` (kapanma tıkı) | *"Noroi!"* (oyun içi ilk satıra L-cut) | 0.15 sn kesme → oyun içi `hold_pose(&"land", 1)` | **Katmanlı Durağan Kare + 2 Katman Parallax + Kamera Sarsıntısı** (`nano3` + `gflow image layers`) · **0 Veo kr** |

### 5.6 Oyun İçi Blok F-03 (`final_sequence.gd:206–218, 520`)
- 9 satır kıymık sonrası diyalog (`"Noroi!"` → `"Göğsündeki kıymığı söktünüz…"` → `"Sana yerleştirdiğim Çekirdek kıymığı olmasaydı ilk ölümünde silinirdin."` → `"Diğer kapılar siz olmadan açılmıyor."`) + X'in ayrılış öncesi son satırı: *"Kayıtlar beklentinin üzerinde çıktı."*

### 5.7 Klip `fin03_portal_leave` (7.0 sn · 2 Plan — X'in Ayrılışı)
- **Giriş Köprüsü:** X *"Kayıtlar beklentinin üzerinde çıktı."* dedikten sonra oyun içi `FinalPortal` yuvarlağı yerine doğrudan F10'a kesilir.
- **Çıkış Köprüsü:** F11'de yarık çizgisi sönüp oda sessizleşince oyun içine dönülür (X artık sahneden kalkmıştır).

| Plan | Süre (Zaman) | Kadraj & Kamera | Kim Nerede | Işık | Tek Cümlelik Eylem | Ses Anı | Replik | Geçiş | Üretim Yöntemi & Model |
|---|---|---|---|---|---|---|---|---|---|
| **F10** | 4.0 sn (0.0–4.0) | Geniş plan · Yavaş sağa takip | Çekirdek salonunun sağ karanlığında, havada çatlayarak açılan dikey, keskin kenarlı obsidyen-fildişi bir **boyut kapı yarığı** (yuvarlak büyü portalı DEĞİL, mimari eşik çatlağı); X yarık eşiğinde | Yarığın içinden sızan soğuk soluk lila-beyaz çizgi ışığı; oda tarafı karanlık `#221B27` | X arkasına bakmadan ağır adımla dikey yarıktan içeri yürür; paltosunun etekleri soğuk hava akımında arkaya savrulup karanlıkta kaybolur. | `0.2s`: `seal_open` (ters yankılı ağır çatlama) · `2.0s`: `footstep` (sönük) | *(yok)* | 0.2 sn kesme | **Google Flow I2V** (`nano3` başlangıç karesi → `omni_1_2_flash`, 4s) · **4–10 kr** |
| **F11** | 3.0 sn (4.0–7.0) | Geniş tablo · Sabit kamera, çok hafif geri çekilme | Sağda kapanan dikey çizgi; sol-ortada taş zeminde çökmüş Noroi ve başında duran 216 cm Shilda | Yarık ince bir fildişi-kızıl çizgiye daralıp söner; yalnız uzak çıkış kapısından gelen soğuk gün ışığı kalır | Boyut yarığı tek bir ince çizgiye daralıp tamamen kapanır; boşalan devasa Çekirdek salonunda ikisi baş başa kalır. | `4.5s`: keskin vakum kapanış sesi (`door_open` kısık/alçak) → sessizlik | *(yok — hemen oyun içi kapanış diyaloğu)* | 0.25 sn yumuşak geçiş → oyun içi (X yok) | **Katmanlı Durağan Kare + Çizgi Kapanma Katmanı** (`nano3` + FFmpeg/Godot maske daralması) · **0 Veo kr** |

### 5.8 Oyun İçi Blok F-04 (`final_sequence.gd:221–267, 540–660`)
- **`together` dalı:** 8 satır diyalog (`"Noroi… beni duyuyor musun?"` … `"Bu kez yanında yürüyorum."`) + `final_together = true`.
- **`apart` dalı:** `_shilda_departs()` (Shilda çıkış ışığına yürüyüp kaybolur) + 3 satır Noroi monoloğu.
- **Final Kartı & Jenerik:** `_title_card()` (`THE ROOM REMEMBERS` / `BÖLÜM I SONU`) → `_part_two_teaser()` (`"Diğer kapılar hâlâ kilitli."` / `BÖLÜM II · Yakında`) → `_credits()` → `game_completed`, `SaveManager.commit_save(&"final")`.
- **Gerekçe:** `BÖLÜM I SONU` kartının oyun içi kalması hem keskin piksel tipografisi, hem 0 kredi / 0 MB maliyeti, hem de `scripts/dev/final_sequence_audit.gd` uyumluluğu için zorunludur. (Opsiyonel cila: `_title_card()` siyah örtüsü üstüne `%12` opaklıkta F11'in renksiz taş/ışık arka planı yerleştirilebilir.)

---

### 5.9 Final Referans ve İngilizce Üretim Promptları

- **F1 (Mühür Kırılması · I2V):**
  - *Referanslar:* `~/.cache/trr_qa/base/31_core.png`, `docs/specs/refs/noroi_design_board.png`, `docs/specs/refs/shilda_canonical_sheet.png`.
  - *Başlangıç Karesi (`nano3`, 16:9):* `[STYLE_LOCK] Wide dramatic shot of the Core Chamber under a vast ruined dark sky with a giant thin crimson-rimmed black eclipse circle on the horizon. In the center rises a massive jagged obsidian-and-crimson crystal bound tightly by four thick taut crimson-iron ritual seal bands radiating cracks of pale ivory light. Far to the left stands Noroi as a small silhouette (179 cm, ash-white hair, dark coat), to the right stands Shilda (216 cm, tall silhouette, long ash-white hair, staff planted). Deep gothic stone floor strewn with dark red spider lilies.`
  - *Bitiş Karesi (`nano3` `i2i`, `--ref F1_start`):* `Exact same wide chamber, eclipse, and distant silhouettes, but the four crimson seal bands have violently shattered into sharp floating glass-like obsidian and dark-crimson shards, with bright pale-ivory fractures bursting from the central crystal.`
  - *Video Prompt (`omni_1_2_flash`, 4s, `i2v`, baş+son kare):* `Dramatic camera pull-back with subtle impact shake. The four taut crimson seal bands around the giant obsidian crystal snap and shatter outward into crisp tumbling crystalline shards and ash dust as pale ivory light bursts from the core fractures. Distant figures remain small solid silhouettes. Restrained 12fps gothic ink animation, sharp edges, no neon bloom.`
- **F2 (Shilda'nın Dönüşümü · I2V):**
  - *Referanslar:* `docs/specs/refs/shilda_canonical_sheet.png`, `assets/portraits/portrait_shilda.png`, `~/.cache/trr_qa/base/31_core.png`.
  - *Başlangıç Karesi (`nano3`, 16:9):* `[STYLE_LOCK] Medium-wide three-quarter profile shot of Shilda standing in the ruined Core Chamber, 216 cm tall slender physical young woman, long flowing ash-white hair (#E1D3D1, #AB98A9) with a dark red spider lily ornament on the side of her head, black-and-burgundy gothic gown with sheer pale-lilac lace outer sleeves, holding her slender dark-silver star-cross ring staff planted firmly upright on the stone floor in her right hand (no glow on staff, no halo). Faint jagged dark-crimson seal threads curl closely around her shoulders, tense upright posture, broken crystal behind her.`
  - *Bitiş Karesi (`nano3` `i2i`, `--ref F2_start`):* `Exact same framing, same Shilda, same 216 cm height, same black-and-burgundy gown and upright staff, but the crimson threads have dissolved into tiny rising ivory-lilac dust motes; her shoulders are softly lowered in quiet relief, hair hangs calmly, bathed in gentle cold daylight from the right.`
  - *Video Prompt (`omni_1_2_flash`, 4s, `i2v`, baş+son kare):* `Slow solemn subtle vertical camera tilt. Thin dark-crimson seal threads around the tall white-haired woman crumble into sparse ivory and pale-lilac dust motes drifting upward. Her posture softens slightly as her long white hair settles calmly. The slender silver staff remains rock-steady and rigid planted on the stone floor. No face morphing, no halo, restrained dark gothic animation.`
- **F3 ("Ellerim…" El Yakın Planı · Katmanlı Kare):**
  - *Referanslar:* `docs/specs/refs/shilda_canonical_sheet.png` (manşet/kol detayı).
  - *Görsel Prompt (`nano3`, 16:9):* `[STYLE_LOCK] Poetic close-up of Shilda's pale slender hands (face completely out of frame) gently held open palms-up at chest height, black gothic lace cuffs and pale-lilac ruffled sleeve edges visible at the wrists. Soft cold ivory daylight illuminates the hands from above against a dark out-of-focus obsidian stone background. Tiny sparse fading pale-lilac dust motes lift off her fingertips. Anatomically accurate five fingers on each hand, clean sharp ink linework.`
- **F4 (X'in Girişi · I2V):**
  - *Referanslar:* `assets/portraits/portrait_x.png`, `~/.cache/trr_qa/base/31_core.png`.
  - *Başlangıç Karesi (`nano3`, 16:9):* `[STYLE_LOCK] Wide low-angle shot of a tall gothic arched stone doorway flooded from behind with blinding cold ivory-white daylight. Silhouetted in the center threshold stands Founder X: an imposing, rigid, faceless figure in a heavy dark 1920s charcoal-obsidian long trench coat and deep pointed hood, a small dark crimson brooch at the collar, complete void pitch-black darkness inside the hood (#221B27), sharp cold silver-lilac rim light tracing the hood and coat edges. Cold mist curls along the stone floor. No face, no glowing eyes, no halo.`
  - *Video Prompt (`omni_1_2_flash`, 4s, `i2v`):* `Slow tense push-in. The tall faceless hooded figure in the heavy dark coat takes two calm, unhurried steps forward out of the blinding cold white doorway light into the shadowed hall. The heavy coat hem shifts naturally with each step while cold mist eddies around his boots. Hood interior stays completely pitch black and faceless. Solemn, eerie restraint.`
- **F5 (Üçlü Karşılaşma Tablosu · Katmanlı Parallax):**
  - *Referanslar:* `docs/specs/refs/noroi_design_board.png`, `docs/specs/refs/shilda_canonical_sheet.png`, `assets/portraits/portrait_x.png`, `~/.cache/trr_qa/base/31_core.png`.
  - *Görsel Prompt (`nano3`, 16:9):* `[STYLE_LOCK] Wide theatrical side-view confrontation tableau in the ruined Core Chamber under a black crimson-rimmed eclipse. On the left stand Noroi (179 cm, tousled ash-white hair, dark 1995 coat, facing right) and slightly behind him Shilda (216 cm, clearly towering more than a head taller than Noroi, long ash-white hair, red spider lily, black-and-burgundy gown, upright silver staff). In the center lie shattered obsidian crystal ruins emitting thin smoke. Far on the right, framed by a cold white doorway light, stands the faceless dark-hooded Founder X motionless. Stark contrast between cold white light on the right and muted crimson-slate dusk on the left.`
- **F6 (Kırmızı Nesne — 1927 Rezonatör · Katmanlı Kare):**
  - *Referanslar:* `assets/portraits/portrait_x.png`.
  - *Görsel Prompt — Kapalı/Açık (`nano3`, 16:9):* `[STYLE_LOCK] Tight moody close-up of Founder X's dark leather-gloved right hand emerging from a dark charcoal 1920s wool coat sleeve, holding up an antique 1927 cylindrical occult-scientific extraction instrument crafted from tarnished brass and riveted dark obsidian iron. At the front of the cylinder, an iris-like brass aperture opens to reveal a faceted deep dried-crimson crystal lens (#7E2D3A with a restrained ivory glint at the core). Pitch-dark background (#221B27) with faint cold lilac edge light on the metal. No sci-fi glow, no neon, authentic 1920s brass optical apparatus.`
  - *İkinci Kare (`nano3` `i2i`, `--ref F6_open`):* `Exact same frame and gloved hand holding the exact same 1927 brass-and-iron instrument, but the brass aperture blades are tightly shut.`
- **F7 (Kıymık Çekim Hattı · I2V):**
  - *Referanslar:* `docs/specs/refs/noroi_design_board.png`, `docs/specs/refs/shilda_canonical_sheet.png`, `assets/portraits/portrait_x.png`, `F6` (kırmızı nesne).
  - *Başlangıç Karesi (`nano3`, 16:9):* `[STYLE_LOCK] Wide side-view dramatic shot of the Core Chamber. On the far right, faceless dark-hooded Founder X extends his arm holding the dark brass 1927 crimson-lens apparatus aimed left. On the left, Noroi (179 cm, ash-white hair, dark 1995 coat) staggers backward clutching his left chest; behind him, Shilda (216 cm, towering visibly taller, long white hair, black-and-burgundy gown) lunges forward in alarm. Stretching tautly from the brass apparatus to Noroi's left chest is a razor-thin, jagged thread of dark dried-crimson embers and ink-like energy (#7E2D3A, NOT a thick sci-fi laser beam).`
  - *Video Prompt (`omni_1_2_flash`, 4s, `i2v`):* `Subtle tense handheld camera tremor and slow zoom. The thin jagged thread of dark crimson embers tautly vibrates as tiny crimson sparks stream rapidly from the left chest of the staggered young man rightward into the dark brass instrument held by the hooded silhouette. Coats and long white hair flutter sharply rightward from the pull. Distant silhouettes stay solid and consistent, zero face distortion, no bright neon bloom.`
- **F8 (Çekirdek Kıymığının Göğüsten Sökülüşü · I2V — Baş+Son Kare Kilitli):**
  - *Referanslar:* `docs/specs/refs/noroi_design_board.png` (palto yakası/göğüs kumaşı).
  - *Başlangıç Karesi (`nano3`, 16:9):* `[STYLE_LOCK] Dramatic medium close-up cropped strictly from chin to waist (face and hands completely out of frame) on Noroi's dark charcoal 1995 coat torso on the left side of the frame. Emerging sharply out of the left chest fabric is a small, jagged, faceted deep-crimson crystal splinter (size of a sharp glass shard, #7E2D3A with crisp ivory edge highlights, NO giant circular halo), pulling the dark coat cloth forward with fine crimson embers and cold smoke wisps trailing to the right into deep #221B27 darkness.`
  - *Bitiş Karesi (`nano3` `i2i`, `--ref F8_start`):* `Exact same framing and dark coat torso on the left, now slightly recoiled backward with a faint smoking scorch over the left chest; the small sharp jagged crimson crystal splinter has torn free and is streaking rightward across the right half of the frame leaving a crisp thin trail of dark crimson embers and grey smoke.`
  - *Video Prompt (`omni_1_2_flash`, 4s, `i2v`, baş+son kare):* `Sharp tense camera jolt. The small jagged dark-crimson crystal splinter tears cleanly out of the left side of the dark coat and accelerates swiftly rightward across the dark air, trailing fine embers and thin smoke while the dark wool coat fabric recoils backward. Strict crisp ink-and-cel style, no face or hands in frame, no giant glowing orb.`
- **F9 (Diz Çöküş & Kapanan Kırmızı Nesne · Katmanlı Parallax):**
  - *Referanslar:* `docs/specs/refs/noroi_design_board.png`, `docs/specs/refs/shilda_canonical_sheet.png`, `F6` (kırmızı nesne).
  - *Görsel Prompt (`nano3`, 16:9):* `[STYLE_LOCK] Dramatic deep-focus composition inside the shadowed Core Chamber. In the extreme right foreground (slightly out of focus), Founder X's dark-gloved hand closes the 1927 brass-and-iron instrument whose crimson lens dims to a dying ember. In the left midground, Noroi (179 cm, dark 1995 coat) has collapsed onto one knee on the stone floor, head bowed, clutching his chest; beneath his tousled ash-white bangs the eye on the viewer's RIGHT (as in the attached portrait) still shows its unmistakable deep crimson iris (#7E2D3A), the other eye is pale grey. Beside him, tall 216 cm Shilda kneels down reaching toward his shoulder, sorrowful and alarmed. Cold slate-lilac moonlight, crimson tension extinguished.`
- **F10 (Boyut Yarığı & X'in Ayrılışı · I2V):**
  - *Referanslar:* `assets/portraits/portrait_x.png`, `~/.cache/trr_qa/base/31_core.png`.
  - *Başlangıç Karesi (`nano3`, 16:9):* `[STYLE_LOCK] Wide atmospheric shot of the right edge of the dark Core Chamber. Floating just above the stone floor is a tall, razor-sharp vertical architectural tear in reality — a narrow doorway-shaped fissure of deep obsidian-violet void rimmed with crisp cold ivory and pale-lilac light (NOT a round fantasy portal swirl). Faceless dark-hooded Founder X stands turned away in three-quarter back view stepping calmly into the vertical slit, his long dark 1920s coat trailing behind.`
  - *Video Prompt (`omni_1_2_flash`, 4s, `i2v`):* `Slow dignified tracking shot rightward. The faceless dark-hooded figure steps smoothly forward into the sharp vertical fissure of dark void without looking back; his long dark coat hem billows backward in a cold draft as his silhouette disappears cleanly inside the narrow vertical slit. Sparse pale-lilac dust motes are pulled inward. Restrained dark gothic tone, zero morphing.`
- **F11 (Kapanan Çizgi & Kalan İki Siluet · Katmanlı Kare):**
  - *Referanslar:* `docs/specs/refs/noroi_design_board.png`, `docs/specs/refs/shilda_canonical_sheet.png`, `~/.cache/trr_qa/base/31_core.png`.
  - *Görsel Prompt (`nano3`, 16:9):* `[STYLE_LOCK] Wide quiet concluding tableau of the vast ruined Core Chamber under a dimming eclipse. On the far right, the vertical dimensional tear has narrowed to a single hair-thin fading ivory-and-crimson line hanging in the empty air. On the left midground, Noroi (179 cm) kneels weary on the stone floor while Shilda (216 cm, towering white-haired silhouette with upright staff) stands beside him, looking toward the pale cold daylight streaming from the open exit archway. Deep contemplative silence, muted slate, obsidian, and pale lilac palette.`

---

## 6. Model Seçimi ve Google Flow Kredi Bütçesi

### 6.1 `gflow models list --json` Bulguları (Canlı Sorgu: 2026-12-22, 0 Kredi)

- **Emekli / Kullanılmayacak Video Modelleri (`retires_on: 2026-12-07`):** `omni_flash`, `veo_3_1_fast`, `veo_3_1_quality` — **kesinlikle kullanılmaz!**
- **Aktif Video Modelleri (`retires_on: null`):**
  - **`omni_1_2_flash`** (`omni-1.2` / `omni-1.2-flash`): `durations: 3..15 sn`, `ref_cap: 7`, `16:9` destekli. Depodaki önceki `cs01`–`cs04` klipleri bu modelle üretildi. **Ana I2V modeli.**
  - **`veo_3_1_lite`** (`veo-lite`) / **`veo_3_1_lite_lower_priority`** (`veo-lite-lp`): `durations: 4, 6, 8 sn`, `ref_cap: 3`. `omni_1_2_flash` belirli bir planda stil kayması yaparsa yedek seçenek.
- **Aktif Görsel Modelleri (0 Veo Kredisi — Ayrı Günlük Görsel Kotası):**
  - **`BELUGA_THINKING_MED`** (`nano3`, `ref_cap: 14`) — bu repodaki onaylı üretim standardı (`docs/specs/refs/prompts/final.md`).
  - `gflow image upscale --scale 2k` = **0 Flow kredisi** · `gflow image layers` (parallax RGBA katman ayrıştırma) = **0 Flow kredisi** · `gflow video upscale --scale 1080p` = **0 Flow kredisi** (4K **50 kredi**, kullanılmaz!).

### 6.2 Kredi Bütçesi (Mevcut Bakiye: 607 · Üst Tavan: ≤ 350 Kredi)

`gflow credits list` ile doğrulanan canlı bakiye: **607 kredi** (`jagweyy`).
`gflow` canlı doğrulama kayıtlarına göre (`live-verification-v0.105.0` & `v0.111.0`) `omni_1_2_flash` 4 sn klip ölçümü **4 kredi** (~1 kr/sn). Ancak Flow hesap/çözünürlük katmanına göre I2V teklifi değişebileceğinden aşağıda hem **ölçülen baz maliyet (4 kr/klip)** hem de **muhafazakâr üst sınır (10 kr/klip)** hesaplanmıştır.

> **Zorunlu Üretim Öncesi Kural:** İlk video üretilmeden önce 1 kez `--max-credits 0` ile ücretsiz teklif sorgusu yapılır (`CreditCapExceededError` → `quoted: N`, `charged: "no"`, 0 kredi harcar); tüm toplu üretim `--max-credits <quoted>` ile kilitlenir.

| Kalem | Adet | İlk Geçiş | Planlanan Deneme (Retake) | Baz Maliyet (4 kr/klip) | Üst Sınır Maliyet (10 kr/klip) |
|---|---|---|---|---|---|
| Tüm ana kareler + F1/F2/F8 bitiş kareleri + P4/F6 varyantları (`nano3` + `2k` + `layers`) | 21 ana kare (~45 çağrı) | 0 kr | 0 kr (günlük görsel kotası) | **0 kr** | **0 kr** |
| **ODA 04 I2V:** P2 (4s), P5 (4s→3s) | 2 klip | 2 | 2 + 2 + 2 = 6 deneme | **24 kr** | **60 kr** |
| **Final I2V (Düşük-Orta Risk):** F1 (4s), F4 (4s→3.5s), F10 (4s) | 3 klip | 3 | 3 × 3 = 9 deneme | **36 kr** | **90 kr** |
| **Final I2V (Yüksek Risk):** F2 (4s→3.5s), F7 (4s→3.5s), F8 (4s→3.5s) | 3 klip | 3 | 4 + 4 + 5 = 13 deneme | **52 kr** | **130 kr** |
| Beklenmedik / güvenlik tamponu (~%20) | — | — | +5 klip tampon | **20 kr** | **50 kr** |
| **TOPLAM (8 I2V + 8 Katmanlı Kare = 16 Plan)** | **16 plan** | **8 I2V** | **28 (+5 tampon) I2V** | **132 kr** (%21.7) | **330 kr** (%54.4) |
| **Tavan (350 kr) Altında Kalan Pay / Kasa Kalanı** | — | — | — | **218 kr pay** (kasa: ~475) | **20 kr pay** (kasa: ~277) |

**Sonuç:** En muhafazakâr senaryoda bile (**330 kredi**) 350 tavanının altında kalınır; gerçek ölçülen `omni_1_2_flash` baz fiyatında (**~112–132 kredi**) kasanın ~%78'i (475+ kredi) gelecekte `cs02`/`cs03`/`cs04` yenilemesi için korunur.

---

## 7. Çıkış Biçimi, Çözünürlük ve APK Boyutu Ölçümü (`.ogv` Theora)

### 7.1 Mevcut Durum ve FFmpeg Ampirik Ölçümü

- **Mevcut APK (`v1.22.1`, `TheRoomRemembers-1.22.1-android-arm64.apk`):** **117.56 MB** (`117,558,943 byte`).
- **Mevcut `assets/cinematics/*.ogv` (4 dosya, 18.4 sn):** **5.54 MB** (`cs01` 0.85 MB + `cs02` 2.47 MB + `cs03` 0.98 MB + `cs04` 1.23 MB).
- **Godot Ekran Yapısı (`project.godot`):** `viewport = 640×360`, `stretch/mode = "canvas_items"`, `stretch/aspect = "expand"`, masaüstü pencere `1280×720`, Android telefonlar tipik `1080×2400` (16:9 alanı ~`1920×1080`). `canvas_items` modunda `VideoStreamPlayer` yüksek çözünürlüklü videoyu fiziksel ekran pikselleriyle keskin çizer; yani `640×360` video telefonda 3× büyütülüp bulanıklaşır.

**Gerçek FFmpeg (`libtheora`, 24 fps, sessiz) Ölçüm Tablosu (Repo Varlıklarından Ölçüldü):**

| İçerik Tipi | `640×360` (q=6) | `854×480` (q=6) | **`960×540` (q=6) ★** | `1280×720` (q=6) | `960×540` (q=5) |
|---|---|---|---|---|---|
| Katmanlı Durağan Kare + Parallax (`still_pan`) | 70.6 KB/s | 100.7 KB/s | **116.9 KB/s** | 167.5 KB/s | ~85 KB/s |
| Düşük-Orta Hareket I2V (`cs01` bazlı) | 116.0 KB/s | 143.8 KB/s | **168.0 KB/s** | 230.8 KB/s | 123.3 KB/s |
| Yoğun Yaprak/Parçacık I2V (`cs02` en kötü durum) | 332.3 KB/s | 396.8 KB/s | **453.7 KB/s** | 614.7 KB/s | 300.9 KB/s |

### 7.2 Önerilen Teknik Çıkış Standardı

- **Çözünürlük:** **`960×540`** (qHD, tam 16:9 — `640×360`'a göre **2.25× piksel**, 1080p telefonda sadece 2× tam sayı ölçekleme ile çok net; `1280×720`'ye göre ~%27–30 daha küçük ve eski/orta Android telefonlarda Theora yazılım çözücüsünde kare düşürme riski düşük).
  - *Not:* Theora 16×16 makro-blok hizalaması `540` yüksekliği `coded_height = 544` yapar (mevcut `640×360` kliplerde de `coded_height = 368` olduğu `ffprobe` ile doğrulandı; Godot display crop'u sorunsuz okur).
- **Kodlama Komutu (Önerilen):**
  ```bash
  ffmpeg -y -i input_master.mp4 \
    -vf "scale=960:540:flags=lanczos,fps=24" \
    -c:v libtheora -q:v 6 -pix_fmt yuv420p -an \
    output.ogv
  ```
  - Parçacık yoğunluğu yüksek planlarda (F1, F7) bitrate tavanı aşılırsa yalnız o klipte `-q:v 5` kullanılır.
  - **Ses:** Video dosyası `-an` (sessiz) tutularak APK'dan ~12 KB/s tasarruf edilir; tüm ses efektleri zaman damgalı cue tablosuyla oyunun mevcut `AudioManager.play_sfx(...)` + `-6 dB` müzik yatağından çalınır (0 ek ses dosyası, dil/ses ayarı slider'larına %100 uyumlu!).
- **Öngörülen APK Boyut Etkisi (56.0 sn Toplam Yeni Sinematik):**
  - 28.0 sn katmanlı durağan/parallax (`~117 KB/s`) ≈ **3.2 MB**
  - 28.0 sn orta hareketli I2V (`~168–210 KB/s`) ≈ **5.2–5.8 MB**
  - **Toplam 5 yeni `.ogv` (cs01 + fin01/02a/02b/03):** **~8.4–9.0 MB** (eski `cs01` 0.85 MB düşülünce **net +7.6–8.2 MB**).
  - **Yeni Tahmini APK Boyutu:** `117.6 MB + ~8.0 MB` ≈ **`~125.6 MB`** (150 MB hedefin rahatça altında; `640×360` kalsaydı ~123.0 MB olurdu — yalnızca **+2.6 MB** farkla **2.25× çözünürlük** kazanılıyor!).

---

## 8. Risk Analizi — En Riskli 3 Plan ve Azaltma Önlemleri

1. **F8 — Çekirdek Kıymığının Göğüsten Sökülüşü (Flow I2V):**
   - *Risk:* AI video küçük keskin bir kıymık yerine eski `cs03`'teki gibi ucuz devasa kırmızı ışık topu/kalp veya kan efekti üretebilir; palto kumaşı eriyebilir.
   - *Önlem:* Yüz ve eller tamamen kadraj dışı; hem başlangıç (`F8_start`) hem bitiş (`F8_end`) kareleri `nano3` ile kilitlenip `i2v` iki kare arasında koşturulur; 5 deneme bütçesi ayrılır. İkincil B-planı: 3 katmanlı durağan palto + ayrı PNG kıymık sprite'ı + FFmpeg parçacık animasyonu (0 ek kredi).
2. **F2 — Shilda'nın Dönüşümü (Flow I2V):**
   - *Risk:* 216 cm boy, uzun beyaz saç, siyah-bordo dantel elbise, kırmızı örümcek zambak ve yıldız-halkalı asa aynı anda hareket edince eski `cs02`'deki gibi asa bükülebilir veya yüz kayabilir.
   - *Önlem:* Orta-geniş 3/4 yan profil, asa yere sabit dikili, `F2_start` ve `F2_end` çift kare kilidi; hareket yalnızca dökülen mühür tozları ve hafif omuz gevşemesiyle sınırlı tutulur (4 deneme bütçesi).
3. **F7 — Kırmızı Nesneyle Kıymık Çekim Hattı (Flow I2V):**
   - *Risk:* Aynı kadrajda 3 farklı karakter (X + 179 cm Noroi + 216 cm Shilda) + enerji hattı var; AI video Shilda/Noroi boy oranını eşitleyebilir veya kızıl kıvılcım hattını kalın bilimkurgu lazerine çevirebilir.
   - *Önlem:* Geniş yan profil siluet kompozisyonu; başlangıç karesi `nano3`'te boy oranları ve ince kor-kıvılcım hattı kesin onaylandıktan sonra yalnızca ince kıvılcım akışı ve palto/saç dalgalanması için düşük hareketli I2V verilir (4 deneme bütçesi).

---

## 9. Uygulama Ajanları İçin Kısa Teslim Notları (Oyun Dosyasına Dokunulmadı)

1. **`scripts/ui/cinematic_overlay.gd`:** Çoklu zaman damgalı altyazı cue'ları (`[{t, text, sfx}]`), `AudioManager` duck seviyesini `-80 dB` yerine `-6 dB` yapan hafif mod, ve `CUTSCENES` (4 adet) denetimini bozmadan final kliplerini oynatacak `play_clip(tree, ogv_path, poster_path, cues)` yardımcı metodu eklenmeli.
2. **`scripts/story/final_sequence.gd`:** Mevcut `_seal_break`, `_shilda_human`, `_x_enters`, `_shard_pull`, `_portal_leave` aşamaları headless/test (`fast == true` veya `is_headless_or_test()`) modunda bugünkü gibi anında tüm `last_run` bayraklarını yazmaya devam etmeli (`final_sequence_audit.gd` %100 yeşil kalır); canlı oynanışta ilgili noktalarda `fin01`, `fin02a`, `fin02b`, `fin03` kliplerini oynatmalı.
3. **Göz yönü:** karara bağlandı, kırmızı iris izleyicinin sağında (`portrait_noroi.png` ile aynı).
