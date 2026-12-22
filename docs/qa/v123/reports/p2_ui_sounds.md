# v1.23 P2 — `ui_open` / `ui_close` Gotik Yenileme & `core_memory_vault` Kontrolü

**Özet:** `scripts/audio/sound_bank.gd` içindeki parlak `659.25 / 880 Hz` bildirim zili tınılı `ui_open` ve `ui_close` tarifleri, mevcut prosedürel sentez sistemi (`_r` / `_t` / `_n`, ek ses dosyası/lisans gerekmeden) kullanılarak karanlık gotik **eski deri + parşömen + yumuşak ahşap tokluğu + çok alçak sönük bronz çan kuyruğu** çiftiyle değiştirildi. `core_memory_vault` (`scripts/audio/music_map.gd`) telefon hoparlörü simülasyonuyla dinlendi; D4b remaster'ı sonrası gövde yeterli bulunduğu için **değiştirilmedi**.

---

## 1. Kullanım Yerleri (Tam Tarama)

`rg "ui_open|ui_close"` sonucunda iki ses yalnızca 4 noktada (`-6.0 dB`, SFX bus `-3.0 dB` pay ile toplam `-9.0 dB` efektif kazanç) çalınıyor:

| Dosya | Satır | Bağlam | Yeni Ses Uyumu |
|---|---|---|---|
| `scripts/ui/journal_ui.gd` | `146` / `158` | Günlük kitabı ve duraklatma menüsü (`$BookRoot`) açma / kapama | Deri/parşömen açılışı ve ahşap kapak tokluğu fiziksel kitap hissini doğrudan karşılıyor. |
| `scripts/ui/session_menu.gd` | `258` / `748` | Başlık ekranı (`title.ogg` üstünde) açılış / oturuma geçiş | Sönük alçak bronz yankı kuyruğu, başlık piyanosuyla çatışmadan ağırbaşlı gotik giriş/çıkış sağlıyor. |

---

## 2. Adaylar & Dinleme Değerlendirmesi

Tüm adaylar `docs/specs/refs/staging/v123/ui_sounds/` altında WAV olarak üretildi; tam bant, telefon hoparlörü simülasyonu (`4. derece 350 Hz HPF + 6.5 kHz LPF`), 4× hızlı ardışık tekrar (yorgunluk testi) ve `awakening.ogg` (`-10.5 dB`), `library.ogg` (`-11.0 dB`) ile `title.ogg` (`-9.5 dB`) üstüne mikslenmiş halleri doğrudan dinlendi.

| Aday Çifti | Karakter | Kulakla Gözlem | Karar |
|---|---|---|---|
| **Eski (`old_ui_*`)** | 659.25 ↔ 880 Hz parlak çan | Temiz ama neşeli "telefon bildirimi" hissi; gotik atmosferi bozuyor. | Değiştirildi |
| **`cand1_gothic_bronze`** | Deri/parşömen açılımı + yumuşak ahşap kapak tokluğu + çok alçak sönük bronz kuyruk (`E3→A3` / `D3`) | En dengeli gotik çift. Açma/kapama telefon simülasyonunda 1 dB içinde dengeli, `awakening`/`library`/`title` üstünde net ama batmıyor; 4× hızlı tekrarda yorucu değil. | **SEÇİLDİ** (+0.6 dB son tepe ayarıyla `new_ui_*`) |
| **`cand2_leather_folio`** | Saf fiziksel foley (çansız deri/parşömen/maun) | Kitap kapama tokluğu çok ikna edici; ancak açılış parşömen tıslaması (`2770 Hz` centroid) hızlı tekrarda biraz sertleşiyor ve başlık ekranında kuru kalıyor. | Elendi |
| **`cand3_archive_felt`** | Deri/parşömen + ahşap + koyu keçe-piyano beşlisi (`A3→D4` / `A3→E3`) | `library.ogg` ile sıcak uyumlu; ancak hızlı aç/kapa sırasında iki notalı melodik motif hissi veriyor ve kapama telefonda açmaya göre 4.2 dB zayıf kalıyor. | Elendi |
| **`cand4_sanatorium_chime`** | Sıkı 0.30/0.28 s parşömen + koyu minör gölge (`F3/C4` / `F3/C3`) | Koyu ve derli toplu; ancak kapama sesi telefon miksinde (`-28.9 dBFS`) müziğin altında fazla geri düşüyor. | Elendi |

---

## 3. Ölçümler (Godot `SynthJob` Çıktısı & Komşu Karşılaştırması)

| Ses | Süre | Tepe (ham / oyun içi ef.) | RMS | 300 Hz–2 kHz | Telefon (`>350 Hz`) | Centroid | Baş/Son Tık & Kırpılma |
|---|---:|---:|---:|---:|---:|---:|---|
| `old_ui_open` | 0.350 s | -6.94 / -15.94 dBFS | -21.16 dBFS | -21.65 dBFS | -21.19 dBFS | 1960 Hz | `0.00000 / 0.00000`, `0` clip |
| `old_ui_close` | 0.350 s | -6.94 / -15.94 dBFS | -20.87 dBFS | -21.44 dBFS | -20.90 dBFS | 2012 Hz | `0.00000 / 0.00000`, `0` clip |
| `ui_click` (ref) | 0.070 s | -6.94 / -15.94 dBFS | -17.62 dBFS | -17.66 dBFS | -17.64 dBFS | 2712 Hz | `0.00000 / 0.00000`, `0` clip |
| **`new_ui_open`** | **0.340 s** | **-4.15 / -13.15 dBFS** | **-18.92 dBFS** | **-24.01 dBFS** | **-24.34 dBFS** | 2313 Hz | `0.00000 / 0.00000`, `0` clip |
| **`new_ui_close`** | **0.310 s** | **-3.74 / -12.74 dBFS** | **-20.96 dBFS** | **-24.50 dBFS** | **-25.48 dBFS** | 1963 Hz | `0.00000 / 0.00000`, `0` clip |

- **Çift dengesi:** 300 Hz–2 kHz bandında açma/kapama farkı yalnız `0.49 dB`, telefon simülasyonunda `1.14 dB`.
- **Komşu ses uyumu:** Oyun içi efektif tepe `-13.15 / -12.74 dBFS`, RMS `-18.9 / -21.0 dBFS` — `ui_click` (`-17.6 dBFS` RMS) ile uyumlu, `awakening` / `library` telefon yatağının (`-34..-37 dBFS`) üstünde net okunuyor.

---

## 4. `core.ogg` + `core_memory_vault` Telefon Kontrolü

`assets/audio/music/core.ogg` dosyası `scripts/audio/music_map.gd` içindeki mevcut `core_memory_vault` ayarlarıyla (`db=-8.0 + (-0.5) = -8.5 dB`, `lpf_hz=1600.0`, `pitch=1.0`) ve `350 Hz` telefon hoparlörü simülasyonuyla dinlenip ölçüldü:

- **`core_memory_vault` (1600 Hz LPF, -8.5 dB) telefon sim:** `-34.90 LUFS` (`rms -37.29 dBFS`; 0–10 sn `-36.97`, 10–18 sn `-37.72`).
- **Referanslar (aynı telefon sim):** `library.ogg` (`-11.0 dB`) = `-34.70 LUFS`, `awakening.ogg` (`-10.5 dB`) = `-34.10 LUFS`, filtresiz `core.ogg` (`-8.0 dB`) = `-34.30 LUFS`.
- **Dinleme sonucu:** D4b `+2.0 dB @ 550 Hz` dokunuşu sayesinde ritmik çello/kontrbas nabzı ve 0:11'de giren gerilimli yaylılar telefon hoparlöründe dolgun ve okunaklı; kapalı kasa boğukluğu korunurken incelme yok. **`scripts/audio/music_map.gd` değiştirilmedi.**

---

## 5. Godot Ses Denetimleri (`~/.cache/trr_qa/bin/trr p2ui`)

- `trr p2ui test audio_probe.gd`: **GEÇTİ** (`exit=0`, `p2 fails=0`, `ui_open 11.6 ms`, `ui_close 6.7 ms`, `buses=5`, `streams_ready=37`, P2-4 tepe `0.8662–0.9441`, `clipped=0`).
- `trr p2ui test v123_audio_audit.gd`: **GEÇTİ** (`exit=0`, `fails=0 warns=0 elapsed=60.9s`, 31/31 oda, 7 oda-mood LPF/pitch, loop wrap + negatif kontrol, ölüm/doğuş, ducking, çatışma katmanı, arka plan kurtarma, hızlı oda geçişi).
