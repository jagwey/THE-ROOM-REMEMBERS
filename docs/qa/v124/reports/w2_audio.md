# v1.24 Dalga 2 — Ara Sahne Ses Denetimi ve İyileştirme Raporu (`w2_audio`)

**Yöntem:** Tüm ara sahne müzikleri (`assets/audio/music/*.ogg`), döngü dikiş kesitleri (son 3 sn + ilk 3 sn), headless Godot (`trr w2audio`) ile dışa aktarılan sentez efekt/ortam WAV'ları ve oda filtresi + ducking içeren 12 sn canlı-resim miks simülasyonları bizzat **dinlendi** ve `ffmpeg` (`loudnorm`, `astats`, 300–4000 Hz telefon hoparlörü bandı, dikiş örnek sıçrama oranı) ile doğrulandı. Geçici dosyalar `~/.cache/trr_qa/w2_audio/` altında tutuldu.

## 1. Kök Sorunlar (Tüm Sahneleri Etkileyen)

1. **`Ambience` veri yolu ara sahnede kısılmıyordu:** `AudioManager.set_cinematic_duck(true)` yalnız `MusicBed` (-6 dB) ve lanet katmanını kısıyordu; prosedürel bölge ortamları (`AMB_DB = -11 dB`) kısılmadan çaldığı için telefon bandında (300–4000 Hz) `cs01` (+1,5 dB), `cs03` (+1,2 dB) ve `cs04` (+10,0 dB!) sahnelerinde ortam sesi müziği bastırıyordu.
2. **Dört sentez ortam yatağı uzun duruşlarda yorucuydu:** Oyuncu bir resimde 5 sn–2 dk kalınca `amb:mirrors` sert beyaz gürültü tıslamasına, `amb:library` saniyede bir 1900/1350 Hz dijital bip sesine (ve **67,27×** dikiş patlamasına), `amb:decay` aşağı inen retro lazer damlalarına, `amb:experiment` ise -16,65 LUFS trafo uğultusu + çıtırtılara düşüyordu.
3. **Sarkan `discovery` kısa müziği & sert duck geçişi:** `cs01` (`keeper_controller.gd`) ve `cs04` (`mirrors_1927.tscn`) öncesinde `puzzle_solved` ile tetiklenen 2,0 sn'lik `discovery` çanları `cs01/cs04 s1` `clock_tick` üstüne sızıyordu; ayrıca `CINEMATIC_DUCK_IN_SEC = 0.25` doğrusal geçişi `BLACKOUT_SEC = 0.40` kararma eğrisinden kısaydı.
4. **Dokunma / sayfa ilerletme sesi yoktu:** Mevcut `ui_click` 1100 Hz elektronik bip karakterinde olduğu için her satır dokunuşunda yorucu olurdu; yeni, alçak, kâğıt/ahşap karakterli `&"page_turn"` sentezlendi.

## 2. Sahne Sahne Tablo

> Müzik `.ogg` döngü dikişleri (7 parça): `awakening` (1,27×), `decay` (0,71×), `experiment` (0,10×), `mirrors` (2,97×), `library` (0,32×), `core` (1,55×), `finale` (0,42×) — tümünün 6 sn dikiş kesitleri dinlendi; **tıklama, kesinti veya ritmik takılma yok.** (`library.ogg`'de ölçülen 18,5 dB 100 ms sıçraması dikişte değil `t = 14,1 sn` solo çello girişindedir.)

| Sahne (Oda / Müzik) | Ne duydun (önce) | Ölçüm (önce → sonra, 300–4k Hz telefon bandı) | Karar | Yapılan |
|---|---|---|---|---|
| **cs01_awakening_rift** (`awakening_vigil` · `awakening.ogg` + `amb:awakening`) | Gotik çello/piyano çok uyumlu, ama müzik telefon bandında zayıf ve rüzgâr üstüne çıkıyordu. `s1 clock_tick` 1900 Hz bip + telefonda duyulmayan 70/60 Hz bas vuruyordu. `s2 death_chord` telefonda kayboluyordu. `s5 echo_playback` bilimkurgu lazer kayması gibiydi. `s3 curse_whisper` ve `s4 breath` temiz. | Müzik: `-40,22 → -38,72 LUFS` · Ortam: `-38,72 → -44,14 LUFS` · `death_chord` tel RMS: `-29,40 → -27,71 dB` · `echo_playback` tel RMS: `-20,21 dB` | Müzik +1,5 dB, ortam -9 dB duck, `clock_tick` / `death_chord` / `echo_playback` yeniden tasarla, sarkan `discovery` söndür. | `music_map.gd` (`awakening` -9,0 dB), `sound_bank.gd` (1927 ahşap saat tik-tak-duruş, `death_chord` orta armonik, `echo_playback` kırılgan cam/piyano yankısı), `audio_manager.gd` (`Ambience` -9 dB duck + stinger fade-out). |
| **cs02_shilda_garden** (`decay_garden` · `decay.ogg` + `amb:decay`) | Hüzünlü yaylılar Shilda'nın itirafına çok yakışıyor; ancak `amb:decay`'deki aşağı inen 1500→675 Hz sinüs damlaları çizgi film/lazer "pew" sesi gibi atmosferi bozuyordu. Çekimlerde hiç SFX yok. | Müzik: `-36,71 LUFS` · Ortam: `-39,36 → -52,62 LUFS` · Ortam 100 ms sıçrama: `17,6 → 5,3 dB` | `amb:decay` damlalarını fiziksel yukarı çıkan kısa su damlasına çevir, ortamı kıs; s2 için hafif SFX öner. | `sound_bank.gd` (`amb:decay` 3 yumuşak yukarı tınılı damla + sera havası), `audio_manager.gd` (-9 dB `Ambience` duck). |
| **cs03_subject_14** (`experiment_intake` · `experiment.ogg` + `amb:experiment`) | Soğuk/klinik drone 1995 kliniğine uyuyor; ama `amb:experiment` (-16,65 LUFS ham) uğultu ve sert parazit çıtırtılarıyla müziği bastırıyordu. Çekimlerde hiç SFX yok. | Müzik: `-37,79 LUFS` · Ortam: `-36,56 → -50,74 LUFS` · Ortam ham LUFS: `-16,65 → -22,68` | Trafo uğultusunu ve parazit patlamalarını yumuşat, klinik soğukluğu koru; s1/s2 için hafif SFX öner. | `sound_bank.gd` (`amb:experiment` yumuşak 100/200 Hz floresan uğultusu + 2 uzak röle tıkı), `audio_manager.gd` (-9 dB `Ambience` duck). |
| **cs04_night_1927** (`mirrors_1927` · `mirrors.ogg` + `amb:mirrors`) | **En ağır kusur:** `mirrors_1927` 950 Hz LPF + -18,5 dB ile boğulurken kısılmayan `amb:mirrors` beyaz gürültü fırtınası gibi müziği +10 dB bastırıyordu. `s2 seal_key` (80 ms 1500 Hz bip) "kapılar dışarıdan kilitlendi" hissi vermiyordu. | Müzik: `-40,26 → -38,85 LUFS` · Ortam: `-30,28 → -47,95 LUFS` (**+19,1 dB SNR iyileşmesi**) | `mirrors_1927` LPF'ini 1450 Hz'e ve `db_offset`'i -0,5'e çek, `amb:mirrors` beyaz gürültüsünü temizle, ağır demir kilit (`iron_lock`) sentezle. | `music_map.gd` (`mirrors_1927` 1450 Hz / -0,5 dB), `sound_bank.gd` (`amb:mirrors` koyu galeri esintisi + yeni `&"iron_lock"` ve iyileştirilmiş `&"seal_key"`), `audio_manager.gd`. |
| **cs05_memory_book** (`library_page` · `library.ogg` + `amb:library`) | Piyano ve ağlayan çello gotik kütüphane için mükemmel; ancak `amb:library` saniyede bir yüksek 1900/1350 Hz dijital bip ve 12 sn başında **67,27× dikiş tıklaması** yaparak sahneyi mahvediyordu. Çekimlerde sayfa sesi yok. | Müzik: `-37,36 LUFS` · Ortam: `-37,80 → -54,70 LUFS` · Dikiş: `67,27× → 0,31×` · 100 ms sıçrama: `24,8 → 6,9 dB` | Dijital bipleri kaldır, 0,5 sn kaydırılmış sıcak ahşap sarkaç yap, savrulan sayfalar için `book_pages` sentezle. | `sound_bank.gd` (`amb:library` yumuşak ahşap sarkaç, sıfır dikiş + yeni `&"book_pages"`), `audio_manager.gd` (-9 dB `Ambience` duck). |
| **fin02b_shard_pull** (`core_threshold` · **`finale.ogg`** + `amb:core`) | **Duygu uyumsuzluğu:** `EndingManager.trigger()` final dizisinin en başında `ending_reached` yaydığı için kıymık sökülürken umutlu/buruk `finale.ogg` çalıyor (`core.ogg` yerine). `s1 seal_key` elektronik bip, `s2 hurt` 8-bit iniş, `s2 wall_crack` ve `s4 land` telefon bandında çok zayıftı (-30..-32 dB). | Müzik (`finale`): `-35,16 LUFS` · Ortam (`amb:core`): `-39,31 → -46,83 LUFS` · `wall_crack` tel RMS: `-30,25 → -28,43 dB` · `keeper_charge`: `-25,17 → -24,43 dB` | Sentez efektlerini (`seal_key`, `keeper_charge`, `wall_crack`, `hurt`, `land`) güçlendir/olgunlaştır; `finale.ogg` zamanlamasını `final_sequence.gd` / `cinematic_*` önerisi olarak raporla. | `sound_bank.gd` (tüm 5 efekt güncellendi), `audio_manager.gd` (-9 dB `Ambience` duck). |
| **cs06_new_horizon** & **cs06_new_horizon_apart** (`core_threshold` · `finale.ogg` + `amb:core`) | `finale.ogg` (buruk piyano + keman) özgürlük ve Kızıl Ay ufkuna çok yakışıyor; `_escape_through_gate` sonrası `seal_open` (1,6 sn) 1,45 sn sonra sahneye yumuşak bağlanıyor. `amb:core` alçak rüzgârı artık -9 dB kısıldığı için temiz. | Müzik: `-35,16 LUFS` · Ortam: `-39,31 → -46,83 LUFS` (müzikten 11,7 dB altta) | Müzik ve ortam dengesi iyi; `s1` açılışına hafif rüzgâr/nefes dokunuşu öner. | `audio_manager.gd` (-9 dB `Ambience` duck + yumuşak 0,40/0,45 sn `TRANS_SINE` giriş/çıkış). |

## 3. Dokunma / Sayfa İlerletme Sesi (`&"page_turn"`) ve Geçişler

- **`&"page_turn"`** (`scripts/audio/sound_bank.gd`): 85 ms süre, peak `-11,06 dB`, tel bandı RMS `-26,50 dB`, başlangıç/bitiş `0,0000` (sıfır tık). Alçak ahşap dokunuşu (295→175 Hz) + kuru parşömen sürtünmesi (bandpass gürültü). `audio_manager.gd` içinde her basışta ±%5 perde ve ±%7 ses mikro-değişimi + boot `hot` ön yüklemesi eklendi. `library.ogg` üstünde ardışık 5 dokunuş miksi (`after_page_turn_5taps.wav`) dinlendi: yormuyor, mekanikleşmiyor.
- **Konuşma → ~1,2 sn nefes → ara sahne → oyun geçişi:** `CinematicOverlay` `Phase.BREATH` (1,2 sn) bitip `Phase.BLACKOUT` (`0,40 sn`) başlarken `_duck_audio()` çağırıyor. `CINEMATIC_DUCK_IN_SEC = 0.40` (kararmayla tam eşzamanlı) ve `CINEMATIC_DUCK_OUT_SEC = 0.45` (`TRANS_SINE` / `EASE_IN_OUT`) yapılarak hem `MusicBed` (-6 dB) hem `Ambience` (-9 dB) sarsıntısız eğriyle inip çıkıyor; o sırada çalan `discovery` çanı varsa 0,40 sn içinde yumuşakça sönüyor.

## 4. Değişen Dosyalar

- `scripts/audio/sound_bank.gd`: Yeni `&"page_turn"`, `&"iron_lock"`, `&"book_pages"`; yenilenen `clock_tick`, `death_chord`, `echo_playback`, `seal_key`, `wall_crack`, `hurt`, `land`, `keeper_charge`; düzeltilen `amb:decay`, `amb:library` (67,27× dikiş giderildi), `amb:experiment`, `amb:mirrors`.
- `scripts/audio/music_map.gd`: `awakening` `-10.5 → -9.0 dB`; `ROOM_MOODS["mirrors_1927"]` `db_offset: -1.5 → -0.5`, `lpf_hz: 950.0 → 1450.0`, `pitch: 0.94 → 0.95`.
- `scripts/autoload/audio_manager.gd`: `CINEMATIC_AMB_DUCK_DB = -9.0`, `CINEMATIC_DUCK_IN_SEC = 0.40`, `CINEMATIC_DUCK_OUT_SEC = 0.45`, paralel `TRANS_SINE` duck tween'i (`MusicBed` + `Ambience`), sinematik girişte `_fade_out_stinger()`, `&"page_turn"` ön yükleme ve mikro-varyasyon, `enter_title_mode`/`resume_session`/`shutdown_for_quit`/`RESUMED` temizliği.

## 5. `cinematic_*` (ve `final_sequence.gd`) İçin Önerilen Satırlar

*(Bu dosyalar başka ajanda olduğu için değiştirilmedi; tam satır önerileri aşağıdadır.)*

### `scripts/ui/cinematic_overlay.gd`
- **`_advance()` (satır 545–555):** Her satır/çekim ilerletmede yumuşak `&"page_turn"` çal (yazı tamamlama dokunuşunda daha alçak ya da sessiz; ilerletmede `-5.0 dB`):
  ```gdscript
  func _advance() -> void:
  	if _closing or _phase != Phase.PLAYING or _elapsed < SKIP_GRACE_SEC:
  		return
  	if not _line_complete:
  		_complete_line()
  	elif _line_index + 1 < _current_lines().size():
  		_play_ui_sfx(&"page_turn", -5.0)
  		_show_line(_line_index + 1)
  	elif _shot_index + 1 < _shots.size():
  		_play_ui_sfx(&"page_turn", -4.0)
  		_show_shot(_shot_index + 1)
  	else:
  		_play_ui_sfx(&"page_turn", -6.0)
  		_finish(false)
  ```
- Yardımcı metot (`_step_sfx` altına, ~satır 573):
  ```gdscript
  func _play_ui_sfx(id: StringName, db: float) -> void:
  	var am := _get_autoload(get_tree(), "AudioManager")
  	if am != null and am.has_method("play_sfx"):
  		am.call("play_sfx", id, db)
  ```

### `scripts/ui/cinematic_shots.gd`
- **Satır 42 (`cs01_awakening_rift` s2):** `death_chord` telefon bandında duyulsun diye `-12.0 → -8.0`:
  `"sfx": [{"id": &"death_chord", "db": -8.0, "line": 0}],`
- **Satır 84 (`cs02_shilda_garden` s2):** Çiçeğin bırakılışına ince yankı:
  `"sfx": [{"id": &"echo_playback", "db": -11.0, "line": 1}],`
- **Satır 100 (`cs03_subject_14` s1) ve satır 107 (`s2`):** Form imzasına kâğıt sesi, hafıza silinmesine nefes:
  s1: `"sfx": [{"id": &"page_turn", "db": -4.0, "line": 1}],`
  s2: `"sfx": [{"id": &"breath", "db": -9.0, "line": 0}],`
- **Satır 129 (`cs04_night_1927` s2):** `seal_key` yerine ağır 1927 demir kapı kilidi (`iron_lock`):
  `"sfx": [{"id": &"iron_lock", "db": -3.0, "line": 0}],`
- **Satır 149 (`cs05_memory_book` s1) ve satır 157 (`s2`):** Savrulan kitap sayfaları için yeni `book_pages`:
  s1: `"sfx": [{"id": &"book_pages", "db": -4.0, "line": 0}],`
  s2: `"sfx": [{"id": &"book_pages", "db": -5.0, "line": 0}],`
- **Satır 165 (`cs06_new_horizon` s1) ve satır 181 (`cs06_new_horizon_apart` s1):** Rüzgâr/özgürlük nefes dokunuşu:
  `"sfx": [{"id": &"breath", "db": -10.0, "line": 0}],`
- **Satır 213 (`fin02b_shard_pull` s3):** Havada asılı kızıl kıymık anına kırılgan kristal yankısı:
  `"sfx": [{"id": &"echo_playback", "db": -10.0, "line": 0}],`

### `scripts/story/final_sequence.gd` / final müziği notu
- `EndingManager.trigger()` (`ending_manager.gd:85`) `ending_reached` sinyalini `FinalSequence.play()` başlamadan önce yaydığı için `AudioManager._on_ending` hemen `ending_good` + `finale.ogg` başlatıyor; bu yüzden X'in Noroi'nin göğsünden kıymığı söktüğü `fin02b_shard_pull` sahnesinde `core.ogg` yerine umutlu `finale.ogg` çalıyor. (Not: `v123_audio_audit.gd:268` `_on_ending`'in `finale` başlatmasını test ettiği için `audio_manager.gd` davranışı korunmuştur.) `fin02b_shard_pull` bitip kaçış aşamasına (`_escape_through_gate`) geçilirken `finale.ogg`'ye geçilmesi veya `fin02b_shard_pull` süresince geçici `core` yatağı tutulması dramatik gerilimi ciddi biçimde güçlendirir.

## 6. Test Sonuçları (`trr w2audio`)

- `trr w2audio sync` + `trr w2audio import`: başarılı (hata yok).
- `trr w2audio test audio_probe.gd`: **PASS** (`p2 fails=0`, `buses=5`, `streams_ready=40`, `page_turn 1.7 ms`, `iron_lock 19.9 ms`, `book_pages 20.6 ms`, P2-4 3 deneme `peak <= 0.9441`, `clipped=0`).
- `trr w2audio test v123_audio_audit.gd`: **PASS** (`fails=0 warns=0`, 31 oda + dikiş wrap + `mirrors_1927` `lpf=1450 target_db=-11.5` + `awakening` `db=-9.0` + `cutscene_duck_in/out/resume` + çatışma katmanı + arka plan kurtarma + hızlı oda geçişi; `64.5 s`).

## 7. Doğrulayamadıklarım

- **Fiziksel telefon hoparlörü dinlemesi:** Gerçek Android cihaz hoparlöründe oynatılmadı; yerine 300–4000 Hz bant geçiren `ffmpeg` telefon simülasyonu, başsız Godot WAV dışa aktarımı ve doğrudan kulak dinlemesi kullanıldı.
- **Canlı `CinematicOverlay` tetiklemeleri:** `cinematic_overlay.gd`, `cinematic_shots.gd` ve `final_sequence.gd` başka ajanlarda olduğundan önerilen `page_turn`, `iron_lock`, `book_pages` çağrıları oyun içi ara sahne akışında canlı tetiklenerek değil, izole WAV ve 12 sn miks simülasyonlarıyla doğrulandı.
- **Oda içi `Ambience` reverb katmanı:** Godot'un `Ambience` veri yolundaki `AudioEffectReverb` (`wet=0.25`) headless Dummy sürücüde WAV olarak yakalanmadı; miks simülasyonları kuru sentez yatağı üzerinden yapıldı (reverb alt-orta kuyruğu biraz uzatacağından `-9 dB` kısıntı gerçek cihazda da yerindedir).
