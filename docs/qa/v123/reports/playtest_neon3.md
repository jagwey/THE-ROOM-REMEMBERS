# D4b Bağımsız Oyun Testi 4 — Multimodal Ses/Müzik & Dokunmatik Kontroller (`pt_neon3`)

**P0: 0 · P1: 1 · P2: 3**

> Kapsam dışı (değerlendirilmedi): karakter/portre sprite'ları (`A1/A2`, `assets/characters/`, `assets/portraits/`) ve `U1` HUD yerleşim mockup seçimi.

---

## Madde Özeti

| Madde | Sonuç | Kanıt Özeti |
|---|---|---|
| **S1** (Müzik sürekliliği, sessiz oda yok) | **GEÇTİ** | `v123_audio_audit.gd` 31/31 oda `playing=true`, `adv=true`, `loop=true`, aynı bölge geçişinde baştan başlatma yok; −6 dB sinematik ducking ve arka plan→ön plan kurtarma `0` hata ile geçti. |
| **Müzik döngü dikişleri** (`core`, `combat_layer`, `experiment`) | **KALDI** (P1) | Doğrudan dinleme + dikiş analizi: `core.ogg` (`108.2×` örnek sıçraması) ve `combat_layer.ogg` (`46.5×`) dikişinde belirgin tık/kesinti, `experiment.ogg` (`40.4×`, sol kanal) dikişinde hafif tık var. `awakening`, `library`, `finale` pürüzsüz (`0.4×–1.3×`). |
| **`ui_open/close` SFX** | **NOT** (P2) | `assets/audio/` altında dosya yok; `scripts/audio/sound_bank.gd:158-161` prosedürel çan (`659.25 ↔ 880 Hz`, `-15.9 dBFS` efektif tepe). Kırpılma yok, telefonda net duyuluyor; ancak parlak "bildirim zili" tınısı karanlık gotik atmosfere göre neşeli kalıyor. |
| **M1** (Dokunmatik atılma düğmesi) | **GEÇTİ** | ODA 01'den itibaren görünür ("Atıl" → `ability_shadow_dash` ile `#e3bdff` "Gölge Atılışı"), sürükleyip bırakmada takılmıyor, sağ-ekran kaydırma ve klavye yolu korunmuş (`v123_ui_audit.gd`, `touch_controls_layout_audit.gd` 2580/2580). |
| **U2** (Dinamik konuşma balonu) | **GEÇTİ** | Kısa `(272×108)`, uzun `(498×142)`, portresiz not `(487×142)` boyutları sayfa metnine göre değişiyor; yazım sırasında zıplama yok, güvenli alan içinde ve yüksekteki oyuncudan kaçıyor (`16:9` & `20:9`). |
| **U3** (Shilda ölüm sözü okunabilirliği) | **GEÇTİ** | `MourningHintLayer` (`layer=11`, `font=20`, dış çizgili + `#19141f` zemin, `#e1d3d1` metin) kontrast **12.44:1** (`>= 4.5:1`); tekrarlı fısıltı `1427–1429 ms` okunabilir süre + dokunuşla atlama; ilk ölüm sayfa aralıkları `[626–628, 4417] ms`. |
| **U4** (Yankı mühürleri boyutu) | **GEÇTİ** | Tam sayı piksel sanatı (`scale=(1,1)`, `TEXTURE_FILTER_NEAREST`), görünür amblem `46×58` mantıksal (`92×116` çıkış px), dokunma alanı `69×121` (`>= 48 px`); 9 odada tüm mühür varyantları görünür ve tıklanabilir. |
| **`16:9`** (`1280×720`, `1920×1080`) | **GEÇTİ** | `v123_ui_audit.gd` (`after` + `r2_after`, `0` hata), `touch_controls_layout_audit.gd`, `mobile_layout_audit.gd` ve ekran dışı PNG incelemesi temiz. |
| **`20:9`** (`1600×720`, `2400×1080`, `2712×1220`) | **GEÇTİ** | `v123_ui_audit.gd` (`after` + `r2_after`, `0` hata), `touch_controls_layout_audit.gd`, `mobile_layout_audit.gd` (80–120% buton, normal+büyük yazı, 80 px çentik) ve ekran dışı PNG incelemesi temiz. |

---

## 1. Gerçek Multimodal Ses/Müzik Dinleme & Ölçüm

Tüm müzik dosyaları (`assets/audio/music/*.ogg`) doğrudan dinlendi; ayrıca son 2.5 sn + ilk 2.5 sn dikiş klipleri oluşturularak döngü geçişi kulakla ve örnek sıçramasıyla (`jump_L/R`, komşu örnek ortalamasına oran) denetlendi.

| Dosya | Süre | Integrated / TP | Kırpılma | Telefon Bandı (`300–4k Hz` farkı) | Dikiş Sıçraması (`L/R`, oran) | Dinleme Değerlendirmesi |
|---|---|---|---|---|---|---|
| `core.ogg` | 30.0 sn | `-18.0 LUFS` / `-2.7 dBFS` | 0 | `-27.6 dBFS` (`-8.3 dB`) | `0.144 / 0.184` (**108.2×**) | Derin çello/kontrbas nabzı + 0:11'de giren gerilimli üst yaylılar. **P1:** 30.0 sn dikişinde belirgin çıt/tık ve üst yaylıların ani kesilmesi duyuluyor. **P2:** Enerji 300 Hz altında yoğun (`-8.3 dB` bant kaybı). |
| `experiment.ogg` | 29.0 sn | `-17.8 LUFS` / `-3.8 dBFS` | 0 | `-24.2 dBFS` (`-4.8 dB`) | `0.090 / 0.011` (**40.4×**) | Klinik/endüstriyel karanlık drone ve metalik harmonik şişmeler; ton uyumu çok iyi. **P1 (hafif):** Dikişte sol kanalda hafif ama duyulabilir düşük frekans tıkı/faz sıçraması var. |
| `combat_layer.ogg` | 37.5 sn | `-18.0 LUFS` / `-2.2 dBFS` | 0 | `-26.5 dBFS` (`-6.7 dB`) | `0.107 / 0.109` (**46.5×**) | Sert spiccato/marcato yaylı ostinato; telefonda ritmik atakla iyi sıyrılıyor. **P1:** Dikişte duyulabilir çıt + tutulan notadan girişe ritmik takılma var. |
| `awakening.ogg` | 44.8 sn | `-18.2 LUFS` / `-4.8 dBFS` | 0 | `-25.6 dBFS` (`-5.4 dB`) | `0.004 / 0.006` (1.3×) | Melankolik solo çello ve seyrek piyano; telefonda melodi net, dikiş tamamen pürüzsüz, gotik tona tam uyumlu. |
| `library.ogg` | 47.1 sn | `-18.2 LUFS` / `-2.8 dBFS` | 0 | `-23.2 dBFS` (`-2.4 dB`) | `0.001 / 0.009` (0.5×) | Piyano arpej + 0:14'te giren ağlayan yaylı; telefon orta bandında çok net (`-2.4 dB`), dikiş pürüzsüz. |
| `finale.ogg` | 49.1 sn | `-18.1 LUFS` / `-3.0 dBFS` | 0 | `-22.9 dBFS` (`-2.2 dB`) | `0.002 / 0.003` (0.4×) | Duygusal solo keman + piyano + yaylı; en berrak telefon uyumu (`-2.2 dB`), dikiş pürüzsüz, final tonuna tam uyumlu. |
| `ui_open` / `ui_close` (prosedürel) | 0.35 sn | Tepe `-6.9 dBFS` (efektif `-15.9 dBFS`) | 0 | 659–880 Hz + çan armonikleri | Tek atım (döngüsüz) | `SynthJob` ile `/tmp/trr_pt_neon3/sfx/` altında üretilip dinlendi. Net ve temiz; ancak yükselen/inen parlak çan tınısı gotik taş/kitap estetiğine göre biraz neşeli. |

### Mimari & Yaşam Döngüsü (`music_map.gd`, `audio_manager.gd`)
- **Kırpılma koruması:** `SFX` veriyolu `-3.0 dB` pay + `Master` üzerinde `AudioEffectHardLimiter` (`ceiling_db=-0.5`). `audio_probe.gd` eşzamanlı `hurt + death_chord + sword_hit` tepe ölçümü `0.8901–0.9441 < 1.0`, `clipped=0`.
- **Sinematik −6 dB ducking:** `cinematic_overlay.gd:928-945` ve `final_sequence.gd:100-101, 705-706` üzerinden `AudioManager.set_cinematic_duck()` simetrik çağrılıyor (`MusicBed` `-6.0 dB`, lanet katmanı `-80 dB`, çıkışta/iptalde `0.0 dB`). `v123_audio_audit.gd` Section 7 geçti (`bed_db=-6.00 -> 0.00`).
- **Arka plandan dönüş:** `audio_manager.gd:1000-1051` `FOCUS_OUT`/`PAUSED` konum kaydedip duraklatıyor, `RESUMED`/`FOCUS_IN` `music` ve `amb` kanallarını kaldığı konumdan `0.35 sn` yumuşak geçişle kurtarıyor (`v123_audio_audit.gd` Section 9 PASS).

---

## 2. Koşulan Testler & Çıktılar

Tüm koşular `trr pt_neon3 sync` + `trr pt_neon3 import` sonrası izole kopyada yapıldı:

| Betik / Komut | Sonuç | Önemli Metrikler |
|---|---|---|
| `trr pt_neon3 test v123_audio_audit.gd` | **GEÇTİ** (`exit=0`) | `fails=0 warns=0 elapsed=60.9s` — 31/31 oda, 7 oda-mood LPF/pitch, loop wrap + negatif kontrol, ölüm/doğuş, −6 dB ducking, çatışma katmanı, arka plan→ön plan, hızlı oda geçişi. |
| `trr pt_neon3 test audio_probe.gd` | **GEÇTİ** (`exit=0`) | `p2 fails=0`, `buses=5`, `streams_ready=37`, tüm 9 müzik dosyası mevcut, eşzamanlı SFX tepe `0.8901–0.9441` (`clipped=0`), bellek/ObjectDB sızıntısı yok. |
| `trr pt_neon3 test v123_ui_audit.gd` | **GEÇTİ** (`exit=0`) | `V2 failures=0` (`640×360` & `800×360` M1/U2/U4). |
| `trr pt_neon3 shot v123_ui_audit.gd ... after 16x9` & `20x9` | **GEÇTİ** (`exit=0`) | `V2 failures=0` — U3 tekrarlı yas `1429 ms` (`16:9`) / `1427 ms` (`20:9`), dokunuşla atlama PASS, ilk ölüm `[626, 4417]` / `[628, 4417]` ms. |
| `trr pt_neon3 shot v123_ui_audit.gd ... r2_after 16x9` & `20x9` | **GEÇTİ** (`exit=0`) | `V2 R2 failures=0` — 9 odada tüm mühürler `scale=(1,1)`, `>=48 px` tap; U3 kontrast `12.44:1` (`#e1d3d1` / `#19141f`), `layer=11`, `font=20`. |
| `trr pt_neon3 test touch_controls_layout_audit.gd` | **GEÇTİ** (`exit=0`) | `failures=0 checks=2580` (`2712×1220`, `2400×1080`, `1280×720`, `1024×768`; `%80–%120`; Sabit/Yüzer Joystick + Yön tuşları; yalnız `Dash+Jump+Interact` görünür, `>= 9 mm`). |
| `trr pt_neon3 test mobile_layout_audit.gd` | **GEÇTİ** (`exit=0`) | `failures=0 checks=4087` (8 çözünürlük, normal+büyük yazı, `%80/%100/%120`, 80 px çentik, kapı etiketi kaçınması, diyalog seçimleri, kitap/menü sekmesi, UX ayar kalıcılığı). |

---

## 3. Bulgular (Öncelik Sırasıyla)

### P1 — Düzeltilmesi Önerilen
1. **Döngü dikişi tıklaması/kesilmesi (`assets/audio/music/core.ogg`, `combat_layer.ogg`, hafifçe `experiment.ogg`):**
   - `core.ogg` (`jump_L=0.1442, jump_R=0.1835`, `108.2×`) her 30 sn'de belirgin çıt/pop ve üst yaylıların ani kesilmesine yol açıyor; `combat_layer.ogg` (`0.107/0.109`, `46.5×`) ve `experiment.ogg` (`0.090/0.011`, `40.4×`) dikişlerinde de duyulabilir tık/sıçrama var.
   - **Öneri:** Bu üç `.ogg` parçasının son 1–2 saniyesini başlangıca çapraz bindirerek (equal-power loop crossfade) ve sıfır geçişte keserek yeniden dışa aktarın.

### P2 — İyileştirme / Kenar Durum Notları
1. **`ui_open` / `ui_close` tını uyumu (`scripts/audio/sound_bank.gd:158-161`):**
   - Dosya tabanlı ses yok; prosedürel 659→880 Hz inarmonik çan teknik olarak temiz ve telefonda duyulabilir olsa da karanlık psikolojik gotik tonla karşılaştırıldığında fazla parlak/bildirim zili hissi veriyor. Daha koyu parşömen/ahşap/alçak çan tınısı atmosfere daha iyi oturur.
2. **`core.ogg` telefon hoparlörü orta-bandı + oda LPF etkileşimi (`scripts/audio/music_map.gd:56-59`):**
   - `core.ogg` 300 Hz–4 kHz bandında `-8.3 dB` enerji düşüşüne sahip; `core_memory_vault` (`db_offset=-0.5`, `lpf_hz=1600`) birleşiminde küçük telefon hoparlöründe gövde zayıflayabilir. `core.ogg` orta-alt (300–900 Hz) harmonik dolgunluğu hafifçe desteklenebilir veya `core_memory_vault` LPF'i `1800–2000 Hz` civarında tutulabilir.
3. **Arka plandan dönüşte duran `_combat_player` kurtarması (`scripts/autoload/audio_manager.gd:381, 1037-1051`):**
   - Android ses odağı kaybında `_combat_player` sistem tarafından durdurulursa (`playing == false`), `_recover_beds_if_stopped()` yalnızca `music` ve `amb` kanallarını toparlar; `_combat_music` hâlâ `true` kaldığından `_update_combat_music()` içindeki `if not _combat_music` çatışma parçasını yeniden başlatmaz ve `MusicBed` çatışma bitene kadar `-4 dB` kısık kalır. `_recover_beds_if_stopped()` içine `_combat_music and not _combat_player.playing` kurtarması eklenmesi güvenliği tamamlar.
