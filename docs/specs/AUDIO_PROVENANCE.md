# AUDIO PROVENANCE & MASTERING LOG — THE ROOM REMEMBERS

> **Scope:** `assets/audio/music/*.ogg` — v1.21.1'den beri 5 CC0 döngü (title, decay, experiment, mirrors, core) + 4 Flow Music (Google, AI-üretim) parça (awakening, library, finale, combat_layer). Ayrıntı: aşağıdaki **v1.21.1** bölümü.  
> **World / Mood Lock:** 17 Haziran 1927 (03:14) cursed Gothic research-facility / sanatorium / archive Metroidvania (`docs/specs/ENEMY_LORE_ART_BIBLE.md`, `scripts/audio/sound_bank.gd`)  
> **License Gate (v1.21.0 ve öncesi):** 100% **CC0 1.0 Universal** (`"license": "cc0"` explicitly verified in Openverse API v1 responses; zero vocals/speech, zero chiptune/rock/EDM/happy melodies)  
> **Mastering Standard:** `44100 Hz` stereo Ogg Vorbis (`libvorbis -q:a 4`), 2.0s equal-power (`qsin`) sample-continuous loop crossfade splice, two-pass EBU R128 loudness normalization (`I = -18.0 LUFS`, `TP <= -1.5 dBTP`)  
> **Total Footprint (v1.21.1):** **9 files · 4,074,922 bytes (3.89 MB)**

---

## v1.23 D4b — Döngü Dikişi Remaster & `core.ogg` Orta-Alt Denge (2026-12-22)

v1.23 telefon hoparlörü mastering geçişi sonrası döngü sınırında kalan yüksek örnek sıçramaları (`25×–90×`) dairesel eşit-güç (`cos/sin` çeyrek dalga) crossfade, sınır sıfır-geçiş hizalaması (Vorbis MDCT kenar koruması) ve sabit skaler kazanç normalizasyonu (`-18.0 LUFS`, `TP <= -2.0 dBTP`, `0` clipped, 44.1 kHz stereo `libvorbis -q:a 5`) ile giderildi. Yalnız `core.ogg` için `core_memory_vault` (`1600 Hz` LPF) altında telefon hoparlörü gövdesini korumak üzere dairesel-yastıklı `32 Hz` HPF + `550 Hz` peaking EQ (`+2.0 dB`, `Q=0.8`) eklendi. Nihai `.ogg` dosyaları geri çözülerek ölçüldü ve 5 sn dikiş klipleri (`son 2.5 sn + ilk 2.5 sn`) kulakla dinlenerek sıfır tık/kesinti/ritmik takılma doğrulandı.

| File | Süre (Önce → Sonra) | Bindirme | Bytes | LUFS (Önce → Sonra) | TP (dBTP) | Dikiş Oranı L/R (Önce → Sonra) | 300 Hz–4 kHz (Önce → Sonra) |
|---|---:|---:|---:|---:|---:|---:|---:|
| `core.ogg` | 30.04 → **27.64 s** | 2.403 s (2 nabız) | 368,991 | -18.06 → **-18.03** | -2.72 → **-2.53** | 90.43×/56.99× → **1.17×/1.06×** | -25.29 → **-24.62 LUFS** (+0.67 dB; RMS +0.86 dB) |
| `combat_layer.ogg` | 37.49 → **34.29 s** | 2.338 s (3 vuruş, 11 ölçü @ 77 BPM) | 511,597 | -18.01 → **-18.00** | -2.25 → **-2.80** | 33.43×/34.62× → **0.32×/1.52×** | -24.17 → **-23.85 LUFS** (+0.32 dB) |
| `experiment.ogg` | 29.04 → **26.66 s** | 2.380 s | 221,831 | -18.01 → **-18.00** | -3.82 → **-3.80** | 25.02×/3.44× → **0.08×/0.75×** | -22.13 → **-21.79 LUFS** (+0.34 dB) |

---

## v1.23 — Telefon Hoparlörü Mastering & Miks Dengesi (2026-12-22)

Telefonda (<200–350 Hz kesilen hoparlör) bas ağırlıklı 3 parça kayboluyordu; mevcut kaynaklar korunarak (yerel yedek: `~/.cache/trr_qa/audio_v4_backup/`, asıl kaynak: `git show 442813b:assets/audio/music/<ad>.ogg`, yeni müzik üretilmedi) sub-55/75 Hz temizliği + 240–1400 Hz sıcak harmonik/gövde varlığı eklendi ve iki geçişli EBU R128 (`I = -18.0 LUFS`, `TP <= -2.0 dBTP`, 44.1 kHz stereo Vorbis q4) yeniden master'landı. Döngü süreleri ve dikişleri değişmedi; üç parça ve döngü dikişleri dinlenerek doğrulandı.

| File | Süre | Bytes | Full (LUFS) | TP (dBTP) | >200 Hz (Önce → Sonra) | >300 Hz (Önce → Sonra) |
|---|---:|---:|---:|---:|---:|---:|
| `core.ogg` | 30.04 s | 352,168 | -18.06 | -2.72 | -27.48 → **-22.88 LUFS** (+4.60 dB) | -30.39 → **-25.28 LUFS** (+5.11 dB) |
| `experiment.ogg` | 29.04 s | 216,821 | -18.01 | -3.82 | -22.03 → **-19.98 LUFS** (+2.05 dB) | -25.72 (>350) → **-23.26 LUFS** (+2.46 dB) |
| `combat_layer.ogg` | 37.49 s | 498,239 | -18.01 | -2.25 | -23.37 → **-21.70 LUFS** (+1.67 dB) | -27.69 (>350) → **-25.19 LUFS** (+2.50 dB) |

- **Miks dengesi (`scripts/audio/music_map.gd`, `scripts/autoload/audio_manager.gd`):** Müzik hedefleri `-13.5..-17.5 dB` aralığından `-8.0..-12.5 dB` aralığına, prosedürel ortam yatağı `AMB_DB` `-7.0 dB`'den `-11.0 dB`'ye çekildi.
- **Bölge içi ayrışma (`MusicMap.ROOM_MOODS`):** ODA 04, 14, 19, 24, 25, 27, 28 için parça baştan başlatılmadan `MusicBed` düşük geçiren filtre (`AudioEffectLowPassFilter`), hafif perde ve seviye ayrışması eklendi.

---

## v1.21.1 — Flow Music değişimi (2026-12-14)

| File | Slot | Kaynak | Seçim (Neon puanı) | Süre | Bytes | I (LUFS) | TP (dBTP) |
|---|---|---|---|---:|---:|---:|---:|
| `awakening.ogg` | `awakening` | Flow Music (flowmusic.app, Producer, enstrümantal) "TRR Awakening" take A | 8.0 | 44.80 s | 565,966 | -18.01 | -4.85 |
| `library.ogg` | `library` | Flow Music "TRR Library" take A, 3.5–50.6 s kesit | 8.5 | 47.10 s | 641,742 | -18.19 | -2.78 |
| `finale.ogg` | `BÖLÜM I SONU` | Flow Music "TRR Finale" take A | 8.5 | 49.14 s | 721,730 | -18.21 | -2.97 |
| `combat_layer.ogg` | Paralel çatışma katmanı (yeni) | Flow Music "TRR Combat Layer" take A — E pedal ~77 BPM, melodisiz | 8.5 | 37.49 s | 492,293 | -18.33 | -2.24 |

- **Lisans/köken:** Google Flow Music (Lyria tabanlı) ile kullanıcının Google AI Pro aboneliği altında üretildi; **CC0 değildir**, AI-üretimdir ve SynthID filigranı taşır. Ticari kullanım Flow Music/Google şartlarına tabidir.
- **İşleme:** 44.1 kHz Ogg Vorbis q4, 2.5 s eşit-güç döngü dikişi, iki geçişli loudnorm (~-18 LUFS). Tüm dikişler Neon tarafından dinlenip temiz bulundu (`docs/specs/MUSIC_REVIEW_NEON.md` §6).
- **Emekli:** eski CC0 `awakening/library/finale.ogg` ve `combat.ogg` (younoise) → yerel arşiv `assets/audio/music/_candidates/_old/` (git dışı). Aday WAV'lar (a/b) `_candidates/` altında, git dışı.
- **Oyun içi:** combat artık bölge müziğinin yerine geçmez; `combat_layer` Music bus'ında üstüne biner, bölge parçası `MusicBed` alt bus'ında -4 dB (library -7.5 dB) kısılır. Seviyeler `scripts/audio/music_map.gd`.
- Aşağıdaki tablo ve parça notları v1.21.0 CC0 setini belgeler; awakening/library/finale/combat satırları artık **emekli** kayıttır.

---

## Summary Table (Measured Post-Encode via `ffprobe` & `ffmpeg loudnorm`)

| File | Slot / Region | Openverse ID | Creator | License (API) | Duration | Bytes (KB) | Integrated LUFS | True Peak (dBTP) | LRA (LU) |
|---|---|---|---|---|---:|---:|---:|---:|---:|
| `title.ogg` | Title Screen | `dd27c3c5-2ad4-4f1e-8df5-692f6c85d0bc` | `guitarman213` | `cc0` (1.0) | 32.42 s | 325,981 (318.3 KB) | -18.00 | -3.50 | 6.9 |
| `awakening.ogg` | `awakening` | `b6e72dee-a9f5-49b4-811c-17cfd981b373` | `ZHRØ` | `cc0` (1.0) | 34.30 s | 439,140 (428.8 KB) | -18.20 | -2.20 | 9.4 |
| `decay.ogg` | `decay` (`Çürüme Bahçesi`) | `524aeb62-7bd7-43e5-9041-d07c6739d9cf` | `BuytheField` | `cc0` (1.0) | 27.44 s | 387,158 (378.1 KB) | -18.10 | -4.30 | 4.7 |
| `library.ogg` | `library` (`Hafıza Kütüphanesi`) | `f25510eb-0113-421c-b290-2247b98f6ce6` | `Antenalosmusic` | `cc0` (1.0) | 36.00 s | 584,737 (571.0 KB) | -18.00 | -4.30 | 1.7 |
| `experiment.ogg` | `experiment` (`Deney Bölgesi`) | `7abb0eed-3682-48ff-9599-3513d7e384dd` | `Resaural` | `cc0` (1.0) | 29.04 s | 224,029 (218.8 KB) | -18.00 | -4.40 | 2.5 |
| `mirrors.ogg` | `mirrors` (`Ayna Galerisi`) | `620fb599-c8ea-46f4-92c3-70f38a061190` | `be-steele` | `cc0` (1.0) | 31.86 s | 360,576 (352.1 KB) | -18.00 | -5.20 | 2.4 |
| `core.ogg` | `core` (`Çekirdek`) | `b22c3e69-5781-4abd-b2de-4a529b2e6aa2` | `Magmi.Soundtracks` | `cc0` (1.0) | 30.04 s | 355,447 (347.1 KB) | -18.00 | -5.80 | 1.6 |
| `combat.ogg` | Dynamic Combat | `b4260c18-6cc2-49bd-b333-9dd299bed04d` | `younoise` | `cc0` (1.0) | 26.00 s | 375,231 (366.4 KB) | -17.90 | -2.90 | 2.2 |
| `finale.ogg` | `BÖLÜM I SONU` | `cab5c025-c647-497d-a7fd-11ec9a92d2aa` | `Magmi.Soundtracks` | `cc0` (1.0) | 29.50 s | 435,918 (425.7 KB) | -18.00 | -6.60 | 2.9 |

---

## Mastering Pipeline & Seamless Loop Verification

1. **Candidate Curation & Direct Audition:** Queried `https://api.openverse.org/v1/audio/?q=...&license=cc0&page_size=20` across targeted Gothic/chamber/ambient/orchestral searches (314 unique CC0 candidates ≥ 20 s after filtering out vocals, speech, chiptune, rock, EDM, and upbeat tags). Shortlisted 36 candidates across all 9 slots and listened directly to every shortlisted clip before selecting the final 9.
2. **Phrase-Aligned Seamless Loop Splice:** For each chosen track, envelope autocorrelation / pulse-peak detection identified the exact repeating musical cycle (e.g., `36.00 s` `r=0.987` for `library.ogg`, `32.42 s` `r=0.965` for `title.ogg`, `34.24 s` `r=0.958` for `awakening.ogg`, `30.04 s` exact pulse cycle for `core.ogg`). Each source slice (`[start .. start + loop_len + 2.0s]`) was split into `A = [2.0s .. end]` and `B = [0.0s .. 2.0s]` and spliced via `acrossfade=d=2.0:c1=qsin:c2=qsin`, making both the internal crossfade and the wrap-around boundary (`t = end → t = 0`) sample-continuous with zero click or dip.
3. **Loudness & Peak Discipline:** Two-pass linear `loudnorm` (`I=-18.0:TP=-1.5:LRA=11`) encoded to 44.1 kHz stereo Ogg Vorbis (`-q:a 4`). Two QA catches discovered during verification were corrected and re-audited:
   - `awakening.ogg`: High crest-factor sparse solo piano initially peaked at `+0.11 dBTP` under pure linear gain; re-mastered with gentle transparent compression (`acompressor=threshold=-18dB:ratio=2.2:attack=15:release=180:knee=4`) + two-pass loudnorm (`TP=-2.0`), achieving `-18.20 LUFS` / `-2.20 dBTP` with natural piano decay intact.
   - `core.ogg`: Initial `31.16 s` slice exhibited a subtle beat flam across the 2.0 s crossfade during seam listening; re-measured pulse peaks (`63.63 s → 93.66 s`) and re-mastered at `63.00 s` / `30.04 s` loop length, eliminating the flam completely.
4. **Post-Encode Re-Listening:** Every final `.ogg` file AND every 10-second loop-boundary seam clip (`[last 5s] + [first 5s]`) was directly listened to in full after encoding to verify acoustic fidelity, loop invisibility, and clear dynamic contrast between exploration beds and `combat.ogg`.

---

## Per-Track Provenance & Honest Listening Critique

### 1. `assets/audio/music/title.ogg` — Title Screen
- **Openverse ID:** `dd27c3c5-2ad4-4f1e-8df5-692f6c85d0bc`
- **Title:** `Sad Sorrowful Piano`
- **Creator:** `guitarman213` (Freesound)
- **Openverse Audio URL:** `https://cdn.freesound.org/previews/707/707899_15345947-hq.mp3`
- **Source Landing URL:** `https://freesound.org/people/guitarman213/sounds/707899`
- **API Detail URL:** `https://api.openverse.org/v1/audio/dd27c3c5-2ad4-4f1e-8df5-692f6c85d0bc/`
- **License Verification:** `"license": "cc0"`, `"license_version": "1.0"` (`https://creativecommons.org/publicdomain/zero/1.0/`)
- **Source Slice:** `20.00s–54.42s` (2.0s equal-power crossfade → `32.42 s`)
- **Measurements:** `32.42 s` · `325,981 bytes` (318.3 KB) · `44100 Hz` stereo Vorbis · **`-18.00 LUFS`** · **`-3.50 dBTP`** · `LRA 6.9 LU`
- **Listening Critique:** Expressive, weeping solo acoustic piano in a dark minor key with deep octave bass resonance and delicate, fragile upper melody lines. Completely free of noise, vocals, or synth backing. The 32.42 s cycle wraps invisibly at the loop seam with natural sustain decay—sets a dignified, tragic 1927 Gothic tone immediately on the title screen.

### 2. `assets/audio/music/awakening.ogg` — Awakening (`Uyanış`)
- **Openverse ID:** `b6e72dee-a9f5-49b4-811c-17cfd981b373`
- **Title:** `mysterious piano #2.mp3`
- **Creator:** `ZHRØ` (Freesound)
- **Openverse Audio URL:** `https://cdn.freesound.org/previews/608/608399_10859468-hq.mp3`
- **Source Landing URL:** `https://freesound.org/people/ZHR%C3%98/sounds/608399`
- **API Detail URL:** `https://api.openverse.org/v1/audio/b6e72dee-a9f5-49b4-811c-17cfd981b373/`
- **License Verification:** `"license": "cc0"`, `"license_version": "1.0"` (`https://creativecommons.org/publicdomain/zero/1.0/`)
- **Source Slice:** `22.00s–58.24s` (2.0s equal-power crossfade → `34.30 s`)
- **Measurements:** `34.30 s` · `439,140 bytes` (428.8 KB) · `44100 Hz` stereo Vorbis · **`-18.20 LUFS`** · **`-2.20 dBTP`** · `LRA 9.4 LU`
- **Listening Critique:** Stark, antique, sparse solo piano with wide cold pauses and eerie minor/diminished intervals. Clearly distinct from `title.ogg`—far colder, emptier, and more unsettling, matching the frozen 03:14 stone chamber stillness. After gentle peak taming, attacks remain crisp with zero clipping and an invisible seam transition.

### 3. `assets/audio/music/decay.ogg` — Decay Garden (`Çürüme Bahçesi`)
- **Openverse ID:** `524aeb62-7bd7-43e5-9041-d07c6739d9cf`
- **Title:** `Sweeping Sad Strings.wav`
- **Creator:** `BuytheField` (Freesound)
- **Openverse Audio URL:** `https://cdn.freesound.org/previews/414/414442_4438873-hq.mp3`
- **Source Landing URL:** `https://freesound.org/people/BuytheField/sounds/414442`
- **API Detail URL:** `https://api.openverse.org/v1/audio/524aeb62-7bd7-43e5-9041-d07c6739d9cf/`
- **License Verification:** `"license": "cc0"`, `"license_version": "1.0"` (`https://creativecommons.org/publicdomain/zero/1.0/`)
- **Source Slice:** `20.00s–49.44s` (2.0s equal-power crossfade → `27.44 s`)
- **Measurements:** `27.44 s` · `387,158 bytes` (378.1 KB) · `44100 Hz` stereo Vorbis · **`-18.10 LUFS`** · **`-4.30 dBTP`** · `LRA 4.7 LU`
- **Listening Critique:** Slow, mournful, damp low cello and weeping legato string swells with rich acoustic bowing warmth and deep sorrow. Deliberately chosen over rain-layered alternatives so it blends cleanly with the separate `Ambience` bus water-drip layer in `decay`. Seam transition is completely smooth and uninterrupted.

### 4. `assets/audio/music/library.ogg` — Memory Library (`Hafıza Kütüphanesi`)
- **Openverse ID:** `f25510eb-0113-421c-b290-2247b98f6ce6`
- **Title:** `Creepy Halloween`
- **Creator:** `Antenalosmusic` (Freesound)
- **Openverse Audio URL:** `https://cdn.freesound.org/previews/713/713162_15403889-hq.mp3`
- **Source Landing URL:** `https://freesound.org/people/Antenalosmusic/sounds/713162`
- **API Detail URL:** `https://api.openverse.org/v1/audio/f25510eb-0113-421c-b290-2247b98f6ce6/`
- **License Verification:** `"license": "cc0"`, `"license_version": "1.0"` (`https://creativecommons.org/publicdomain/zero/1.0/`)
- **Source Slice:** `28.00s–66.00s` (2.0s equal-power crossfade → `36.00 s`)
- **Measurements:** `36.00 s` · `584,737 bytes` (571.0 KB) · `44100 Hz` stereo Vorbis · **`-18.00 LUFS`** · **`-4.30 dBTP`** · `LRA 1.7 LU`
- **Listening Critique:** Despite the generic source filename, the 28–66 s section contains zero novelty/Halloween tropes—it is hushed, intimate, contemplative Gothic chamber music led by a mournful weeping cello and delicate muted piano arpeggios. Fits the dusty 1927 archive shelves effortlessly, with a textbook `r=0.987` 36.00 s loop cycle and an undetectable seam.

### 5. `assets/audio/music/experiment.ogg` — Experiment Wing (`Deney Bölgesi`)
- **Openverse ID:** `7abb0eed-3682-48ff-9599-3513d7e384dd`
- **Title:** `Ominous and Deep Ambience`
- **Creator:** `Resaural` (Freesound)
- **Openverse Audio URL:** `https://cdn.freesound.org/previews/467/467026_9662992-hq.mp3`
- **Source Landing URL:** `https://freesound.org/people/Resaural/sounds/467026`
- **API Detail URL:** `https://api.openverse.org/v1/audio/7abb0eed-3682-48ff-9599-3513d7e384dd/`
- **License Verification:** `"license": "cc0"`, `"license_version": "1.0"` (`https://creativecommons.org/publicdomain/zero/1.0/`)
- **Source Slice:** `10.00s–41.04s` (2.0s equal-power crossfade → `29.04 s`)
- **Measurements:** `29.04 s` · `224,029 bytes` (218.8 KB) · `44100 Hz` stereo Vorbis · **`-18.00 LUFS`** · **`-4.40 dBTP`** · `LRA 2.5 LU`
- **Listening Critique:** Deep, oppressive, unsettling dark ambient drone with cold resonant metallic overtones and hollow subterranean stillness. Evokes clinical 1927 quarantine vaults and observation glass without straying into sci-fi synth cliches. Seamless crossfade with consistent low-end weight.

### 6. `assets/audio/music/mirrors.ogg` — Mirror Gallery (`Ayna Galerisi`)
- **Openverse ID:** `620fb599-c8ea-46f4-92c3-70f38a061190`
- **Title:** `Glass Aquaphone Drone 1`
- **Creator:** `be-steele` (Freesound)
- **Openverse Audio URL:** `https://cdn.freesound.org/previews/322/322980_589889-hq.mp3`
- **Source Landing URL:** `https://freesound.org/people/be-steele/sounds/322980`
- **API Detail URL:** `https://api.openverse.org/v1/audio/620fb599-c8ea-46f4-92c3-70f38a061190/`
- **License Verification:** `"license": "cc0"`, `"license_version": "1.0"` (`https://creativecommons.org/publicdomain/zero/1.0/`)
- **Source Slice:** `10.00s–43.86s` (2.0s equal-power crossfade → `31.86 s`)
- **Measurements:** `31.86 s` · `360,576 bytes` (352.1 KB) · `44100 Hz` stereo Vorbis · **`-18.00 LUFS`** · **`-5.20 dBTP`** · `LRA 2.4 LU`
- **Listening Critique:** Genuine bowed-glass and aquaphone crystalline resonance hovering over ghostly dark harmonics. Haunting, cold, and reflective without piercing sine harshness. Seam check confirmed completely smooth, hypnotic drift across the loop boundary.

### 7. `assets/audio/music/core.ogg` — The Core (`Çekirdek`)
- **Openverse ID:** `b22c3e69-5781-4abd-b2de-4a529b2e6aa2`
- **Title:** `Suspenseful Strings Music 01`
- **Creator:** `Magmi.Soundtracks` (Freesound)
- **Openverse Audio URL:** `https://cdn.freesound.org/previews/475/475737_6900479-hq.mp3`
- **Source Landing URL:** `https://freesound.org/people/Magmi.Soundtracks/sounds/475737`
- **API Detail URL:** `https://api.openverse.org/v1/audio/b22c3e69-5781-4abd-b2de-4a529b2e6aa2/`
- **License Verification:** `"license": "cc0"`, `"license_version": "1.0"` (`https://creativecommons.org/publicdomain/zero/1.0/`)
- **Source Slice:** `63.00s–95.04s` (2.0s equal-power crossfade → `30.04 s`)
- **Measurements:** `30.04 s` · `355,447 bytes` (347.1 KB) · `44100 Hz` stereo Vorbis · **`-18.00 LUFS`** · **`-5.80 dBTP`** · `LRA 1.6 LU`
- **Listening Critique:** Oppressive, cavernous low double-bass and cello ritual pulses hammering in a slow dread heartbeat—echoes the original procedural `core` heartbeat cadence while elevating it into real dark orchestral weight. After re-aligning the splice to the exact `30.04 s` pulse period (`63.63 s → 93.66 s`), the loop boundary is rock-solid with zero flam or hesitation.

### 8. `assets/audio/music/combat.ogg` — Dynamic Combat Layer
- **Openverse ID:** `b4260c18-6cc2-49bd-b333-9dd299bed04d`
- **Title:** `Desecration Of Hope (Dramatic Strings).wav`
- **Creator:** `younoise` (Freesound)
- **Openverse Audio URL:** `https://cdn.freesound.org/previews/549/549826_2346185-hq.mp3`
- **Source Landing URL:** `https://freesound.org/people/younoise/sounds/549826`
- **API Detail URL:** `https://api.openverse.org/v1/audio/b4260c18-6cc2-49bd-b333-9dd299bed04d/`
- **License Verification:** `"license": "cc0"`, `"license_version": "1.0"` (`https://creativecommons.org/publicdomain/zero/1.0/`)
- **Source Slice:** `10.00s–38.00s` (2.0s equal-power crossfade → `26.00 s`)
- **Measurements:** `26.00 s` · `375,231 bytes` (366.4 KB) · `44100 Hz` stereo Vorbis · **`-17.90 LUFS`** · **`-2.90 dBTP`** · `LRA 2.2 LU`
- **Listening Critique:** Immediate, relentless Gothic orchestral combat tension—driving staccato low strings/cellos locked to pounding orchestral war percussion and tense rising string lines from sample zero (trimmed before the track's late outro drop so urgency never sags). Even at matched `-17.90 LUFS`, its dense transient percussion and rhythmic velocity produce unmistakable, visceral contrast when crossfaded over any exploration bed. Seam wraps cleanly on the beat.

### 9. `assets/audio/music/finale.ogg` — Part I Finale (`BÖLÜM I SONU`)
- **Openverse ID:** `cab5c025-c647-497d-a7fd-11ec9a92d2aa`
- **Title:** `Atmospheric Piano & Violin Music 01`
- **Creator:** `Magmi.Soundtracks` (Freesound)
- **Openverse Audio URL:** `https://cdn.freesound.org/previews/478/478255_6900479-hq.mp3`
- **Source Landing URL:** `https://freesound.org/people/Magmi.Soundtracks/sounds/478255`
- **API Detail URL:** `https://api.openverse.org/v1/audio/cab5c025-c647-497d-a7fd-11ec9a92d2aa/`
- **License Verification:** `"license": "cc0"`, `"license_version": "1.0"` (`https://creativecommons.org/publicdomain/zero/1.0/`)
- **Source Slice:** `64.00s–95.50s` (2.0s equal-power crossfade → `29.50 s`)
- **Measurements:** `29.50 s` · `435,918 bytes` (425.7 KB) · `44100 Hz` stereo Vorbis · **`-18.00 LUFS`** · **`-6.60 dBTP`** · `LRA 2.9 LU`
- **Listening Critique:** Deeply moving, bittersweet resolution combining fragile minor-key acoustic piano arpeggios with soaring mournful violin and warm dark strings. Carries tragic catharsis without turning sentimental or major-key cheesy—an ideal emotional closure for `BÖLÜM I SONU` with a seamless, floating loop transition.
