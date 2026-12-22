# v1.23 — Görev S1 Ses & Müzik Denetim Raporu (`v4`)

## 1. Kök Nedenler (Kanıtlı)

"Bazı odalarda müzik yok" şikâyetinin tek bir sebebi yoktu; hem **akustik/telefon hoparlörü** hem **kod/yaşam döngüsü** tarafında 5 somut kök neden kanıtlandı:

### A. Telefon Hoparlörü Kaybı + Aşırı Kısık Miks (Birincil Neden)
- Tüm `.ogg` müzikler `-18.0 LUFS` master'lı, üstüne `music_map.gd` bunları `-15.5..-17.5 dB` daha kısıyordu (**etkin tam bant `-33.5..-35.5 LUFS`**). Prosedürel ortam yatağı (`AMB_DB = -7.0 dB`) müzikten **10–15 dB daha yüksek** çalıp müziği bastırıyordu.
- Telefon hoparlöründe (<200–350 Hz kesilir) bas ağırlıklı parçalar neredeyse tamamen yok oluyordu (doğrudan dinlendi + `ffmpeg highpass=f=200:p=2` / `350` + `loudnorm` ile ölçüldü):
  - **`core.ogg` (ODA 26, 27, 28, 30):** Tam bant `-18.02 LUFS`, **>200 Hz `-27.48 LUFS` (-9.46 dB)**, **>350 Hz `-31.55 LUFS` (-13.53 dB)**. Eski `-16.0 dB` ile telefonda **`-43.5..-47.5 LUFS`** → duyulmuyor.
  - **`experiment.ogg` (ODA 15..19):** Tam bant `-18.01 LUFS`, **>200 Hz `-22.03 LUFS` (-4.02 dB)**, **>350 Hz `-25.72 LUFS` (-7.71 dB)**. Melodisiz alt bas drone olduğu için `-16.5 dB` ile (`-38.5..-42.2 LUFS`) `amb:experiment` (50 Hz uğultu, `-7 dB`) altında kayboluyor.
  - **`combat_layer.ogg`:** Tam bant `-18.33 LUFS`, **>200 Hz `-23.37 LUFS` (-5.04 dB)**, **>350 Hz `-27.69 LUFS` (-9.36 dB)**. Çatışmada bölge parçasını `-4..-7.5 dB` kısarken kendisi telefonda zayıf kalıyordu.
  - **`mirrors.ogg` (ODA 20..25):** En kısık hedef (`-17.0 dB`) + ODA 19'dan sızan çatışma kısması (`-4.0 dB`) ile `-21.0 dB`'ye (`-40.5..-43.0 LUFS`) düşüyordu.
  - **`title_echo` (ODA 01A):** `-17.5 dB`; `title.ogg`'nin sakin ölçülerinde (`-28.9 dB` >200 Hz) telefonda `-46.4 dBFS`'ye iniyordu.
- **Döngü dikişi ve sessizlik taraması (9 parça):** 9 parçanın tamamında `-35 dB / ≥0.4 s` sessizlik yok (`silencedetect=[]`), 4+4 sn dikiş klipleri dinlendi — tamamı kliksiz ve temiz. (`library.ogg` ilk 2 sn `-26.3 dB` ile yumuşak girer, sessiz değildir.)

### B. Yaşam Döngüsü ve Geçiş Hataları (Headless Audit ile Yeniden Üretildi — İlk Koşu `fails=12`)
1. **Android arka plan → ön plan kurtarması yok (`background_resume_recovers_music` FAIL):** `audio_manager.gd` içinde `_notification()` hiç yoktu. Mobil OS ses odağı kaybında oynatıcıyı durdurduğunda (`playing=false`), uygulamaya dönülünce müzik bir daha başlamıyordu.
2. **Aynı bölgede durmuş oynatıcı hiç toparlanmıyor (`stopped_player_recovers_on_same_region_room` FAIL):** `_play_music_file()` yalnız `_music_track == key` kontrolü yapıyor, aktif `AudioStreamPlayer.playing` durumuna bakmıyordu. Oynatıcı bir kez durdu mu aynı bölgedeki tüm odalarda sessiz kalıyordu.
3. **Çatışma katmanı oda değişiminde yeni bölgeye sızıyor (`room_19..25` FAIL):** ODA 19 (`experiment_quarantine`) ruh düşmanı çatışmayı açınca, oyuncu ODA 20–25'e geçse bile `combat_layer` ve `MusicBed -4.0 dB` kısması 5.5 sn boyunca yeni bölgeye taşınıyordu.
4. **Ara sahne ducking sızıntısı (`cutscene_duck_cleared_on_resume`, `combat_enter` FAIL):** `_cinematic_duck == true` iken `resume_session()` çağrıldığında duck sıfırlanmıyor, `MusicBed` kalıcı `-6.0 dB`'de kilitleniyor ve `_update_combat_music()` kalıcı bloklanıyordu.

---

## 2. Parça Akustik Ölçüm Tablosu (Önce → Sonra)

Yedekler: `~/.cache/trr_qa/audio_v4_backup/*.ogg` (asıl kaynak: `git show 442813b:assets/audio/music/<ad>.ogg`). Yalnız bas kaybı yaşayan 3 parça (`core.ogg`, `experiment.ogg`, `combat_layer.ogg`) mevcut kaynaktan yeniden master'landı (sub-55/75 Hz temizliği + 240–1400 Hz sıcak harmonik/gövde varlığı + iki geçişli `-18 LUFS` loudnorm); yeni müzik üretilmedi.

| Parça | Süre | Full LUFS | >200 Hz LUFS (Önce → Sonra) | >350 Hz LUFS (Önce → Sonra) | `music_map` dB (Önce → Sonra) | Etkin >200 Hz (Önce → Sonra) | Dikiş |
|---|---:|---:|---:|---:|---:|---:|---|
| `title.ogg` | 32.42 s | -18.01 | -20.85 (değişmedi) | -23.49 | -13.5 → **-9.5** | -34.4 → **-30.4** | Temiz |
| `awakening.ogg` | 44.80 s | -18.01 | -21.18 (değişmedi) | -24.03 | -16.0 → **-10.5** | -37.2 → **-31.7** | Temiz |
| `decay.ogg` | 27.44 s | -18.06 | -19.23 (değişmedi) | -20.60 | -15.5 → **-10.5** | -34.7 → **-29.7** | Temiz |
| `library.ogg` | 47.10 s | -18.19 | -19.11 (değişmedi) | -21.04 | -16.5 → **-11.0** | -35.6 → **-30.1** | Temiz |
| `experiment.ogg` | 29.04 s | -18.01 | -22.03 → **-19.98** (+2.05) | -25.72 → **-23.26** (+2.46) | -16.5 → **-10.0** | -38.5 → **-30.0** (+8.5 dB) | Temiz |
| `mirrors.ogg` | 31.86 s | -18.01 | -19.50 (değişmedi) | -21.97 | -17.0 → **-11.0** | -36.5 → **-30.5** | Temiz |
| `core.ogg` | 30.04 s | -18.06 | -27.48 → **-22.88** (+4.60) | -31.55 → **-26.37** (+5.18) | -16.0 → **-8.0** | -43.5 → **-30.9** (+12.6 dB) | Temiz |
| `combat_layer.ogg` | 37.49 s | -18.01 | -23.37 → **-21.70** (+1.67) | -27.69 → **-25.19** (+2.50) | -15.5 → **-10.0** | -38.9 → **-31.7** (+7.2 dB) | Temiz |
| `finale.ogg` | 49.14 s | -18.21 | -18.99 (değişmedi) | -20.67 | -13.5 → **-9.0** | -32.5 → **-28.0** | Temiz |

---

## 3. Oda Oda Tablo (31 Oda, `PROGRESS_ORDER` — Önce / Sonra)

Tüm odalarda `playing=true`, `loop=true`, `other_stop=true`, konum ilerliyor (`adv=true`), aynı parça süren odalarda yeniden başlamıyor (süreklilik `PASS`).

| Kod | Oda ID | Bölge | Parça | Önce (dB / Bed / Durum) | Sonra (dB / Bed / LPF / Perde / Durum) |
|---|---|---|---|---|---|
| 01 | `awakening` | awakening | `awakening` | -16.0 dB / 0.0 / PASS (telefonda kısık) | **-10.5 dB** / 0.0 / 20.5 kHz / 1.00 / PASS |
| 02 | `awakening_balcony` | awakening | `awakening` | -16.0 dB / 0.0 / süreklilik OK | **-10.5 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 03 | `awakening_passage` | awakening | `awakening` | -16.0 dB / 0.0 / süreklilik OK | **-10.5 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 04 | `awakening_vigil` | awakening | `awakening` | -16.0 dB / 0.0 / tek düze | **-11.0 dB** / 0.0 / **2800 Hz** / **0.98** / ayrışma + süreklilik PASS |
| 01A | `awakening_s_room` | awakening | `title_echo` | -17.5 dB / 0.0 / sakin ölçüler kayıp | **-12.5 dB** / 0.0 / 20.5 kHz / 1.00 / PASS |
| 05 | `decay_vines` | decay | `decay` | -15.5 dB / 0.0 / PASS | **-10.5 dB** / 0.0 / 20.5 kHz / 1.00 / PASS |
| 06 | `decay_weight` | decay | `decay` | -15.5 dB / 0.0 / süreklilik OK | **-10.5 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 07 | `decay_greenhouse` | decay | `decay` | -15.5 dB / 0.0 / süreklilik OK | **-10.5 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 08 | `decay_shilda_wall` | decay | `decay` | -15.5 dB / 0.0 / süreklilik OK | **-10.5 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 09 | `decay_garden` | decay | `decay` | -15.5 dB / 0.0 / süreklilik OK | **-10.5 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 10 | `library_hall` | library | `library` | -16.5 dB / 0.0 / PASS | **-11.0 dB** / 0.0 / 20.5 kHz / 1.00 / PASS |
| 11 | `library_witness` | library | `library` | -16.5 dB / 0.0 / süreklilik OK | **-11.0 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 12 | `library_clockroom` | library | `library` | -16.5 dB / 0.0 / süreklilik OK | **-11.0 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 13 | `library_page` | library | `library` | -16.5 dB / 0.0 / süreklilik OK | **-11.0 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 14 | `library_forbidden_wing` | library | `library` | -16.5 dB / 0.0 / tek düze | **-12.0 dB** / 0.0 / **1350 Hz** / **0.96** / ayrışma + süreklilik PASS |
| 15 | `experiment_cells` | experiment | `experiment` | -16.5 dB / 0.0 / telefonda kayıp (-38.5 LUFS) | **-10.0 dB** / 0.0 / 20.5 kHz / 1.00 / remaster + PASS (-30.0 LUFS) |
| 16 | `experiment_intake` | experiment | `experiment` | -16.5 dB / 0.0 / telefonda kayıp | **-10.0 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 17 | `experiment_circuit` | experiment | `experiment` | -16.5 dB / 0.0 / telefonda kayıp | **-10.0 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 18 | `experiment_authority` | experiment | `experiment` | -16.5 dB / 0.0 / telefonda kayıp | **-10.0 dB** / 0.0 / 20.5 kHz / 1.00 / süreklilik PASS |
| 19 | `experiment_quarantine` | experiment | `experiment` | -16.5 dB / -0.3 / **FAIL** (çatışma başladı) | **-9.5 dB** / -4.0 (aktif düşman) / **1150 Hz** / **0.95** / PASS |
| 20 | `mirrors_reverse` | mirrors | `mirrors` | -17.0 dB / **-4.0** / **FAIL** (ODA 19 çatışma sızıntısı) | **-11.0 dB** / **0.0** / 20.5 kHz / 1.00 / **PASS** (sızıntı temizlendi) |
| 21 | `mirrors_gallery` | mirrors | `mirrors` | -17.0 dB / **-4.0** / **FAIL** | **-11.0 dB** / **0.0** / 20.5 kHz / 1.00 / **PASS** |
| 22 | `mirrors_unbroken` | mirrors | `mirrors` | -17.0 dB / **-3.9** / **FAIL** | **-11.0 dB** / **0.0** / 20.5 kHz / 1.00 / **PASS** |
| 23 | `mirrors_labyrinth` | mirrors | `mirrors` | -17.0 dB / **-3.7** / **FAIL** | **-11.0 dB** / **0.0** / 20.5 kHz / 1.00 / **PASS** |
| 24 | `mirrors_shrine` | mirrors | `mirrors` | -17.0 dB / **-3.4** / **FAIL** + tek düze | **-10.0 dB** / **0.0** / **2600 Hz** / **1.04** / ayrışma + **PASS** |
| 25 | `mirrors_1927` | mirrors | `mirrors` | -17.0 dB / **-3.2** / **FAIL** + tek düze | **-12.5 dB** / **0.0** / **950 Hz** / **0.94** / ayrışma + **PASS** |
| 26 | `core_threshold` | core | `core` | -16.0 dB / 0.0 / telefonda yok (-43.5 LUFS) | **-8.0 dB** / 0.0 / 20.5 kHz / 1.00 / remaster + PASS (>300 Hz **-33.3 LUFS**) |
| 27 | `core_seal_chamber` | core | `core` | -16.0 dB / 0.0 / telefonda yok + tek düze | **-7.5 dB** / 0.0 / **2200 Hz** / **0.95** / ayrışma + süreklilik PASS (>300 Hz **-32.8 LUFS**) |
| 28 | `core_memory_vault` | core | `core` | -16.0 dB / 0.0 / telefonda yok + tek düze | **-8.5 dB** / 0.0 / **1600 Hz** / **1.00** / ayrışma + süreklilik PASS (>300 Hz **-33.9 LUFS**) |
| 29 | `core_bloom_garden` | core | `decay_bloom` | -16.5 dB / 0.0 / PASS | **-11.0 dB** / 0.0 / 20.5 kHz / 1.00 / PASS (>300 Hz **-31.2 LUFS**) |
| 30 | `core` | core | `core` | -16.0 dB / 0.0 / telefonda yok | **-8.0 dB** / 0.0 / 20.5 kHz / 1.00 / remaster + PASS (>300 Hz **-33.3 LUFS**) |

---

## 4. Değişen Dosyalar (`dosya:satır`)

- `scripts/audio/music_map.gd:15-120` — telefon hoparlörü için seviye dengesi (`-9.0..-12.5 dB`), `ROOM_MOODS` tablosu (ODA 04, 14, 19, 24, 25, 27, 28) ve `mood_for_room()` / `effective_db_for()` yardımcıları.
- `scripts/autoload/audio_manager.gd:20-36` — `AMB_DB` (`-7.0 → -11.0`), `COMBAT_ROOM_EXIT_FADE_SEC`, `SFX_COOLDOWN_MS`, `MUSIC_WATCHDOG_SEC`.
- `scripts/autoload/audio_manager.gd:142-151` — `_exit_tree()` içinde `MUSIC_BED_BUS` LPF efekti temizliği (sızıntı yok).
- `scripts/autoload/audio_manager.gd:185-190` — `play_sfx()` tür bazlı minimum bekleme (üst üste binme engeli).
- `scripts/autoload/audio_manager.gd:234-322` — `_play_music_file()` sağlık denetimi + durmuş oynatıcıyı son konumdan toparlama, `_is_channel_healthy()`, `_apply_room_mood()` / `_apply_bed_lpf()` / `_apply_music_pitch()`.
- `scripts/autoload/audio_manager.gd:336-352` — `_has_engaged_soul_enemy()`.
- `scripts/autoload/audio_manager.gd:483-501` — `resume_session()` içinde `_cinematic_duck` ve eski çatışma katmanı temizliği.
- `scripts/autoload/audio_manager.gd:655-680` — `_setup_buses()` + `_ensure_bed_lpf()`.
- `scripts/autoload/audio_manager.gd:727-731` — ölümde aktif çatışma katmanını yumuşak kapatma.
- `scripts/autoload/audio_manager.gd:868-928` — `_crossfade()` `seek_pos` + `sec <= 0` güvenli yolu; `_on_room_changed()` sakin odaya geçince çatışma katmanını 0.8 sn'de kapatır.
- `scripts/autoload/audio_manager.gd:967-1055` — `_notification()` (Android `PAUSED`/`RESUMED`/`FOCUS_OUT`/`FOCUS_IN` konum koruma + yeniden başlatma) ve 1 sn müzik bekçisi (`_update_music_watchdog`).
- `scripts/autoload/audio_manager.gd:1145-1155` — `shutdown_for_quit()` içinde `_mood_tween` iptali.
- `assets/audio/music/{core,experiment,combat_layer}.ogg` — telefon hoparlörü mastering (yerel yedek `~/.cache/trr_qa/audio_v4_backup/`, asıl kaynak `git show 442813b:assets/audio/music/<ad>.ogg`; kayıtlar `docs/specs/AUDIO_PROVENANCE.md` içine işlendi).
- `docs/specs/AUDIO_PROVENANCE.md:10-25` — v1.23 mastering ve miks kaydı.
- `scripts/dev/v123_audio_audit.gd` — 31 oda + 10 yaşam döngüsü denetim betiği.

---

## 5. Efekt Sesleri (SFX) Tetikleyici Taraması

- **Bilinmeyen/kırık SFX ID çağrısı:** Yok (tüm `play_sfx` / `stinger` çağrıları `SoundBank.SFX_IDS` / `STINGER_IDS` içinde mevcut).
- **Var olmayan dosya yolları (sessiz synth yedeğine düşer):**
  - `scripts/autoload/audio_manager.gd:215`: `res://assets/audio/ambient/%s.ogg` (`assets/audio/ambient/` klasörü yok → prosedürel ortam yatağı çalar).
  - `scripts/autoload/audio_manager.gd:556` ve `560`: `res://assets/audio/stingers/death.ogg` ve `wake.ogg` (`assets/audio/stingers/` klasörü yok → `death_chord` / `rebirth_chord` çalar).
- **Hiç tetiklenmeyen SoundBank efektleri (dokunulmayan dosyalardaki eksik tetikleyiciler):**
  - `ui_open` ve `ui_close` hiçbir yerde çağrılmıyor. Önerilen ekleme noktaları:
    - `scripts/ui/journal_ui.gd:136` (`open_journal` → `AudioManager.play_sfx(&"ui_open", -6.0)`) ve `scripts/ui/journal_ui.gd:151` (`close_journal` → `AudioManager.play_sfx(&"ui_close", -6.0)`).
    - `scripts/ui/session_menu.gd:729` (`open_menu` → `ui_open`) ve `scripts/ui/session_menu.gd:737` (`close_menu` → `ui_close`).
  - `typewriter` yalnız `scripts/world/room_ambient.gd:15` (`library_page`) ortam anında çağrılıyor; diyalog yazımı `_play_blip()` kullanıyor (yine de `audio_manager.gd` boot `hot` listesinde kalıyor, zararsız).
- **Üst üste binme / çift tetikleme:**
  - `corpse_drag`, `seal_open`, `curse_whisper`, `clock_tick`, `plate_press`, `wall_crack`, `wall_break` hızlı tekrarlarda metalik flanging yapabiliyordu → `audio_manager.gd` içinde `SFX_COOLDOWN_MS` ile önlendi.
  - `scenes/rooms/decay_garden.tscn:422-424`: `room_touch` `solve_sfx = &"discovery"`, `solve_pitch = 1.4` — `AudioManager.play_sfx(&"discovery")` stinger yoluna yönlenip `PuzzleManager.puzzle_solved` sinyaliyle 120 ms penceresinde tekilleştirildiği için `solve_pitch = 1.4` sessizce yok sayılıyor (istersen `solve_sfx = &"seal_open"` yapılabilir).
  - `scenes/rooms/experiment_cells.tscn:17`: `PuzzleManager.mark_solved` hemen ardından gereksiz ikinci `stinger(&"discovery")` çağırıyor (dedupe yutuyor, zararsız).

---

## 6. Bölge İçi Ayrışma & Gelecekte Yeni Müzik İhtiyacı

- **Uygulanan (yeni müzik üretmeden):** `MusicMap.ROOM_MOODS` + `MusicBed` üzerinde `AudioEffectLowPassFilter` ile ODA 04, 14, 19, 24, 25, 27 ve 28 odalarında parça baştan başlamadan tını, perde ve seviye ayrışması sağlandı.
- **İleride yeni parça üretilecekse gerçek ihtiyaç (yalnız 2 slot öncelikli):**
  1. **Deney Bölgesi (`experiment.ogg`, ODA 15..19):** Mevcut CC0 parça saf drone; remaster ile duyulur hale geldi ama 5 oda boyunca melodik/ritmik motif yok. Soğuk klinik piyano / yaylı nabızlı (250–1200 Hz belirgin) ~40 sn gotik bir tema bölgeyi ciddi yükseltir.
  2. **Ayna Tapınağı / 1927 Gecesi (`mirrors_shrine` & `mirrors_1927`, ODA 24–25):** `mirrors.ogg` 6 oda boyunca tek cam drone taşıyor; ODA 24–25 için tiz cam + hafif müzik kutusu/keman motifli 30–40 sn ikinci bir ayna teması final öncesi doruğu belirginleştirir.

---

## 7. Doğrulama Test Çıktıları

Koşulan komutlar (`trr v4` özel kopyasında):
1. **Düzeltme öncesi baseline (`trr v4 test v123_audio_audit.gd`):** `V123_AUDIO SUMMARY fails=12 warns=0` (ODA 19–25 çatışma sızıntısı 7 FAIL, `cutscene_duck_cleared_on_resume` FAIL, `combat_enter`/`combat_exit` FAIL, `background_resume_recovers_music` FAIL, `stopped_player_recovers_on_same_region_room` FAIL).
2. **Düzeltme sonrası (`trr v4 sync && trr v4 import _ && trr v4 test v123_audio_audit.gd`):**
   - `V123_AUDIO SUMMARY fails=0 warns=0 elapsed=77.3s` (31 oda, OGG loop wrap, Title→Devam Et, Ölüm+Doğuş, Ara Sahne duck, Çatışma giriş/çıkış + oda temizliği, Arka plan→Ön plan kurtarma, Hızlı oda geçişleri, Durmuş oynatıcı kurtarma, Final→Başlık→Devam Et hepsi `PASS`).
3. **Mevcut ses probu (`trr v4 test audio_probe.gd`):**
   - `AUDIO_PROBE p2 fails=0` (P2-2..P2-7 tüm kontroller + peak `< 1.0`, `clipped=0`, 0 ObjectDB sızıntısı).
4. **v1.22 regresyon kapısı (`trr v4 test v122_regression_audit.gd`):**
   - `V122 SUMMARY pass=66 failures=0` (Gate 6 `test_audio_ghost_combat_and_quit_leak` dahil tüm 7 kapı `PASS`).

### Kalan / Şüpheli Notlar
- Headless test `Dummy` ses sürücüsüyle koşar; Android AAudio/OpenSL ES üzerinde gerçek telefon hoparlörü ses dengesinin bir kez cihazda kulakla doğrulanması önerilir (özellikle `core` ve `experiment` + `AMB_DB = -11 dB` dengesi).
- `trr v4 import x` komutu `trr` betiğinin 15. satırında (`set -u`, `S=$1`) argümansız çağrıda hata veriyor; bu yüzden `trr v4 import x` ile çalıştırıldı.

---

## İkinci tur

### 1. `scripts/dev/v123_audio_audit.gd` kararsızlığı — doğrulama ve düzeltme
- **Kök neden doğrulandı:** Godot `Dummy` ses sürücüsü karışımı `4096 / 44100 ≈ 92.9 ms` adımlarla yapıyor. Eski `_sample_advance(p, 0.09)` (90 ms) penceresi tek karışım adımından kısaydı; 3 koşuda alınan 120 örnekte **5 örnek 94–97 ms** (`[97, 94, 97, 97, 97] ms`) sürdü, bu yüzden paralel yükte sabit 90 ms pencere yalancı `adv=false` veriyordu.
- **Düzeltme (`scripts/dev/v123_audio_audit.gd:74-92`):** `_sample_advance(p, max_wait_sec = 1.0)` konum ilerleyene dek kare kare bekleyip ilerlediği anda hemen döner (`min=6ms`, `max=97ms`). Bölüm sırası gereksiz kurulum crossfade'lerini azaltacak şekilde düzenlendi (hiçbir kontrol silinmedi/gevşetilmedi); süre **77.3 sn → 60.6 sn**'ye indi.
- **Negatif kontrol (`paused_player_caught_as_stalled`, satır 225-232):** `p.stream_paused = true` yapılınca `_sample_advance` bunu `adv=false` olarak anında yakaladı (`PASS`), `stream_paused = false` sonrası tekrar `adv=true` doğrulandı (`wait=89..97ms`).
- **Kabul koşulu (3/3 ardışık `fails=0`, biri paralel Godot ile):**
  - Koşu 1 (tekil): `V123_AUDIO SUMMARY fails=0 warns=0 elapsed=60.8s`
  - Koşu 2 (`audio_probe.gd` ile eşzamanlı): `V123_AUDIO SUMMARY fails=0 warns=0 elapsed=60.6s` · paralel `audio_probe.gd`: `exit=0`, `AUDIO_PROBE p2 fails=0`
  - Koşu 3 (tekil): `V123_AUDIO SUMMARY fails=0 warns=0 elapsed=60.6s`

### 2. Çekirdek bölgesi (>300 Hz) telefon duyulabilirliği
- `git show 442813b:assets/audio/music/core.ogg` (`~/.cache/trr_qa/audio_v4_backup/core.ogg`) kaynağından iki aday üretilip dinlendi:
  - **Aday A (seçilen):** `highpass=75 Hz`, `340/750/1300 Hz` geniş EQ + hafif paralel 240–1400 Hz sıcak harmonik (`tanh`), iki geçişli `loudnorm I=-18.0 TP=-2.2`. Doğrudan dinlendi: kontrbas/çello gövdesi koyu, akustik ve doğal; ucuz sentez veya burunsu/tiz sertleşme yok; süre `30.04 s` ve dikiş temiz.
  - **Aday B (elendi):** >300 Hz `-24.43 LUFS` ile 0.85 dB daha yüksekti ama yay ataklarında hafif metalik/doygun kenar başlıyordu — atmosferi korumak için Aday A seçildi.
- `core.ogg` ölçümleri (`352,168 bayt`, `30.04 s`):
  - Full: `-18.06 LUFS` · True Peak: **`-2.72 dBTP`** (`<= -2.0 dBFS`)
  - >200 Hz: `-27.48 → -23.76 (tur 1) →` **`-22.88 LUFS`**
  - >300 Hz: `-30.39 → -26.62 (tur 1) →` **`-25.28 LUFS`**
- `scripts/audio/music_map.gd` ayarı (`core` taban `-9.5 → -8.0 dB`, `core_seal_chamber` `+0.5 dB / LPF 2200 Hz`, `core_memory_vault` `-0.5 dB / LPF 1600 Hz`) ile oda bazlı ölçülen **>300 Hz etkin seviye (parça + LPF + oda dB)**:
  - **ODA 26 `core_threshold`:** `-33.28 LUFS`
  - **ODA 27 `core_seal_chamber`:** `-35.2 →` **`-32.82 LUFS`** (+2.4 dB)
  - **ODA 28 `core_memory_vault`:** `-37.3 →` **`-33.89 LUFS`** (+3.4 dB; kasa boğukluğu korunurken telefon alt sınırının üstünde)
  - **ODA 29 `core_bloom_garden` (`decay_bloom`):** **`-31.16 LUFS`**
  - **ODA 30 `core`:** **`-33.28 LUFS`**

### 3. Yedek yolu güncellemesi
- `docs/qa/v123/reports/v4_audio.md` ve `docs/specs/AUDIO_PROVENANCE.md` içinde yerel yedek yolu `~/.cache/trr_qa/audio_v4_backup/` ve asıl kaynak `git show 442813b:assets/audio/music/<ad>.ogg` olarak güncellendi.

