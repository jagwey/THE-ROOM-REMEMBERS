# v1.24.0 Oyun Testi Raporu — `t_a3` (Görüntü, Ses ve Ara Sahneler)

## Kapsam, Oynananlar ve Komutlar
- **Oynanan / İncelenen:**
  - **31/31 oda** (`RoomManager.PROGRESS_ORDER`) ekran dışı görüntü yakalama (`1280×720`, geniş odalarda Sol/Orta/Sağ dahil toplam 75 oda karesi + başlık, uzun diyalog ve günlük ekranları) ve **her oda görüntüsünün tek tek görsel incelenmesi** + programatik doku/etiket/taşma/zemin taraması.
  - **8/8 ara sahne + Göz Açma Girişi (`EyeOpenIntro`):** `cs01_awakening_rift`, `cs02_shilda_garden`, `cs03_subject_14`, `cs04_night_1927`, `cs05_memory_book`, `cs06_new_horizon`, `cs06_new_horizon_apart`, `fin02b_shard_pull`. Her biri gerçek `.ogv` oynatımı, altyazı zamanlaması/yerleşimi, `0.55 sn` koruma süresi (grace), gerçek girdiyle atlama (`Space`, `Esc`, `SkipButton` dokunuşu, `go_back_requested`), `UiGate` kilidi, ses kısma (ducking) ve oyuna dönüş sonrası gerçek yürüyüş girdisiyle test edildi; `TestMode.play_clip` bayrak izolasyonu doğrulandı.
  - **31/31 oda ses ve müzik denetimi:** Başlık ekranı + 31 oda boyunca aktif müzik kanalı (`MusicBed`), ortam kanalı (`Ambience`), `AudioEffectCapture` ile gerçek Master çıkış RMS/tepe ölçümü, 7 oda atmosferi (`ROOM_MOODS`) ve sıfırlanması, özel oda rotaları (`awakening_s_room`, `core_bloom_garden`), ölüm/yeniden doğuş kurtarması, 29 SFX + 2 stinger üretimi ve kod içi SFX kimlik eşleşmesi.
- **Çalıştırılan komutlar (`~/.cache/trr_qa/copy/t_a3` kopyasında):**
  - `~/.cache/trr_qa/bin/trr t_a3 sync`
  - `~/.cache/trr_qa/bin/trr t_a3 import`
  - `~/.cache/trr_qa/bin/trr t_a3 shot t_a3_rooms_visual.gd`
  - `~/.cache/trr_qa/bin/trr t_a3 shot t_a3_cutscenes.gd`
  - `~/.cache/trr_qa/bin/trr t_a3 test t_a3_audio_audit.gd`
  - `~/.cache/trr_qa/bin/trr t_a3 test t_a3_verify.gd` (ikinci doğrulama)
  - `ffprobe` (8 `.ogv` ve 9 `.ogg` medya süre/çözünürlük doğrulaması)
- **Denenmeyenler:**
  - Gerçek Android hoparlör/kulaklık çıkışı (sürücü `Dummy` ile `AudioEffectCapture` üzerinden ölçüldü; fiziksel telefon testi yok).
  - 20:9 mobil en-boy oranında canlı ekran görüntüsü yakalama (tüm görüntüler `1280×720` 16:9 alındı).
  - Final sekansının baştan sona canlı etkileşimli oynanışı (`fin02b_shard_pull` ve `cs06_new_horizon{,_apart}` kliplerinin kendileri ve `TestMode.play_clip` oynatıldı, tam `FinalSequence.play()` akışı baştan oynanmadı).
  - Kapsam dışı bırakılanlar: karakter/portre çizimleri, Shilda'nın insan hâli, HUD yerleşimi (`U1`).

---

## Bulgular

### 1. Ortam Fısıltı Bildirimi (Toast) Oda Değişiminde Temizlenmiyor, Kapı Etiketlerini Gizliyor ve Arka Plan Şeridi Yok
- **ÖNEM:** orta
- **Oda:** `awakening_vigil` (ODA 04), `decay_shilda_wall` (ODA 08), `library_page` (ODA 13), `experiment_circuit` (ODA 17), `experiment_authority` (ODA 18), `experiment_quarantine` (ODA 19) ve bunlardan hemen sonra girilen odalar
- **Yeniden üretme adımları:**
  1. Yukarıdaki odalardan birinde (örn. `ODA 04 · Nöbet Odası` veya `ODA 08 · Çatlak Duvar`) yürüyerek oda ortasını geç; `RoomAmbient` fısıltısı (`"Nöbet bitmedi. Biri sayıyor."`, `"Çatlaktan bir fısıltı sızıyor."` vb.) ekranda belirsin.
  2. Bildirim süresi (`2.20 sn`) dolmadan başka bir odaya geç (hızlı geçiş, atılma veya hızlı seyahat).
- **Beklenen / Olan:**
  - **Beklenen:** Odaya özel ortam fısıltısı arka plan şeridiyle okunaklı görünmeli, kapı etiketlerini gizlememeli ve oda değişince temizlenmeli.
  - **Olan:**
    1. `_toast_label` arka plan kutusu (scrim) olmadan çıplak yazı olarak çizildiği için (`has_scrim=false`) parlak vitray/ayna arka planlarında okunaklılığı düşüyor.
    2. Varsayılan süreli bildirim `RegionTitleCard` kuyruğuna eklendiğinden, gösterildiği `2.20 sn` boyunca `RegionTitleCard.is_showing()` `true` dönüyor ve odadaki **tüm `DoorLabel` kapı etiketleri görünmez oluyor** (`modulate.a = 0.0`).
    3. `RegionTitleCard._on_room_changed` yalnız bölge kartını (`_container`) temizlediği için, önceki odanın fısıltısı yeni odaya taşınıyor (örn. ODA 08 fısıltısı ODA 09 ve ODA 10'da görünmeye devam ediyor) ve yeni odanın kapı etiketlerini de gizliyor.
- **Dosya:satır:** `scripts/ui/hud_controller.gd:2225-2235`, `scripts/ui/region_title_card.gd:85-97`, `scripts/world/room_transition.gd:172-173`, `scripts/world/room_ambient.gd:74`
- **Kanıt:**
  - `~/.cache/trr_qa/data/t_a3/godot/app_userdata/The Room Remembers/qa/t_a3_shots/rooms/04_awakening_vigil_R.png` (parlak pencerede okunması zor fısıltı + sağ kapı etiketi yok)
  - `~/.cache/trr_qa/data/t_a3/godot/app_userdata/The Room Remembers/qa/t_a3_shots/rooms/05_awakening_s_room_L.png` ve `10_decay_garden_L.png` (önceki odanın fısıltısı yeni odada + kapı etiketleri gizli)
  - `VER1_BEFORE_DOOR|...|has_scrim=false` (ikinci doğrulama: `t_a3_verify.gd`)

### 2. Shilda'nın `"..."` İpucu Kutusu Sabit Genişlik Yüzünden Sağ Kapı Etiketiyle Üst Üste Biniyor
- **ÖNEM:** orta
- **Oda:** `core_seal_chamber` (ODA 27 · Mühür Odası)
- **Yeniden üretme adımları:**
  1. `ODA 27 · Mühür Odası`'na gir ve sağ tarafta duran Shilda'ya (`x=700`) yaklaş.
  2. Shilda'nın üstünde `"..."` ipucu kutusu belirdiğinde sağdaki `Hafıza Kasası / Mühürlü` kapı etiketine bak.
- **Beklenen / Olan:**
  - **Beklenen:** İpucu kutusu metnine göre dar olmalı ve sağ kapının `DoorLabel` etiketiyle çakışmamalı.
  - **Olan:** `keeper_controller.gd:728` satırı kutu genişliğini `maxf(hint.size.x, 168.0)` ile sabitlediği için 3 noktalık `"..."` yazısı 168 px genişliğinde bir kutuya açılıyor ve sağ kenarı `Hafıza Kasası / Mühürlü` kapı etiketinin üstüne biniyor.
- **Dosya:satır:** `scripts/keeper/keeper_controller.gd:65,728-729`, `scenes/rooms/core_seal_chamber.tscn:136`
- **Kanıt:**
  - `~/.cache/trr_qa/data/t_a3/godot/app_userdata/The Room Remembers/qa/t_a3_shots/rooms/28_core_seal_chamber_R.png` (`"..."` kutusu sağda `"Hafıza Kasası"` etiketinin sol kenarına biniyor)

### 3. `Subject14Record` Kitabı Zeminin 17 px Üstünde Havada Duruyor
- **ÖNEM:** küçük
- **Oda:** `experiment_cells` (ODA 15 · Gözlem Hücreleri)
- **Yeniden üretme adımları:**
  1. `ODA 15 · Gözlem Hücreleri`'ne gir ve hücre kapısının sağındaki (`x=680`) açık kitaba bak.
- **Beklenen / Olan:**
  - **Beklenen:** Kitap görseli diğer odalardaki gibi (`library_page`, `experiment_intake`) `y=288` taş zeminine oturmalı.
  - **Olan:** `Subject14Record` düğümü `y=268` konumunda iken iç betiği `Sprite2D.position = Vector2(0, -18)` uyguladığı için kitap tabanı `y=270.8`'de kalıyor ve zeminin `17.2 px` üstünde havada asılı duruyor.
- **Dosya:satır:** `scenes/rooms/experiment_cells.tscn:16,188`
- **Kanıt:**
  - `~/.cache/trr_qa/data/t_a3/godot/app_userdata/The Room Remembers/qa/t_a3_shots/rooms/16_experiment_cells_R.png`
  - `VER2_FLOATING_BOOK|node_y=268.0|sprite_pos=(0.0, -18.0)|tex_h=41.6|bottom_y=270.8|floor_y=288.0|gap=17.2`

### 4. 3. Kadranın Değer Etiketi Oyuncunun Arkasında Kalıp Kesiliyor ve Etkileşim Etiketi Sağ Kapı Etiketine Dayanıyor
- **ÖNEM:** küçük
- **Oda:** `library_clockroom` (ODA 12 · Saatler Odası)
- **Yeniden üretme adımları:**
  1. `ODA 12 · Saatler Odası`'nda sağdaki 3. kadrana (`Dial2`, `x=1115`) yürü ve önünde dur.
- **Beklenen / Olan:**
  - **Beklenen:** `Cep Saati · 12` değer etiketi oyuncu önünden geçerken okunaklı kalmalı; `Cep Saati (12)` etkileşim etiketi sağ kapının `Unutulmuş Sayfa / Mühürlü` etiketiyle çakışmamalı.
  - **Olan:** `DialValue` etiketinin `z_index = 0` değeri oyuncuyla aynı olduğundan ağaç sırası gereği Noroi'nin başı etiketin ortasını kapatıyor (`"Cep Sa [baş] · 12"`). Üstündeki `Cep Saati (12)` kutusu da sağ kapı etiketinin alt kenarına tam değiyor.
- **Dosya:satır:** `scripts/world/dial_puzzle.gd:95-118`, `scenes/rooms/library_clockroom.tscn:18,73-76`
- **Kanıt:**
  - `~/.cache/trr_qa/data/t_a3/godot/app_userdata/The Room Remembers/qa/t_a3_shots/rooms/13_library_clockroom_R.png`
  - `VER4_CLOCK_DIAL|dial_val_z=0|player_z=0|...`

### 5. Shilda ile `Eski Fotoğraf` Etkileşim Nesnesi Üst Üste Biniyor
- **ÖNEM:** küçük
- **Oda:** `decay_shilda_wall` (ODA 08 · Çatlak Duvar)
- **Yeniden üretme adımları:**
  1. `ODA 08 · Çatlak Duvar`'da oda ortasına (`x=720..760`) yürü.
- **Beklenen / Olan:**
  - **Beklenen:** Shilda ile yerdeki `Eski Fotoğraf` arasında görsel ve etkileşim alanı ayrımı olmalı.
  - **Olan:** `WallMarks` (`Eski Fotoğraf`, `x=720`) ile Shilda (`x=760`) arası yalnızca `40 px`; Shilda sprite'ı fotoğraf çerçevesinin üstüne biniyor ve oyuncunun önünde iki hedef üst üste çakışıp çoklu seçici açıyor.
- **Dosya:satır:** `scenes/rooms/decay_shilda_wall.tscn:57`, `scripts/keeper/keeper_controller.gd:57`
- **Kanıt:**
  - `~/.cache/trr_qa/data/t_a3/godot/app_userdata/The Room Remembers/qa/t_a3_shots/rooms/09_decay_shilda_wall_M.png`
  - `VER5_SHILDA_PHOTO|keeper_pos=(760.0, 280.0)|photo_name=WallMarks|photo_pos=(720.0, 288.0)|dx=40.0`

### 6. Tavan Cam Kırıkları Sağ Üstteki `Lanet %` Yazısının Doğrudan Arkasına Geliyor
- **ÖNEM:** küçük
- **Oda:** `mirrors_labyrinth` (ODA 23 · Yansıma Labirenti), `mirrors_shrine` (ODA 24 · Ayna Tapınağı)
- **Yeniden üretme adımları:**
  1. Lanet değeri > %0 iken `ODA 23` veya `ODA 24`'e gir ve sağ üstteki `Lanet %` göstergesine bak.
- **Beklenen / Olan:**
  - **Beklenen:** Dekor cam kırıkları `Lanet %` yazısının okunaklılığını bozmamalı.
  - **Olan:** `y=31`'e yerleştirilen parlak beyaz `HangingShardsA/B` (`x=515, 1145`) ve `ShrineShardsA/B` (`x=515, 990`) sprite'ları sağ üstteki `Lanet %` yazısının doğrudan arkasına binerek okunaklılığı düşürüyor.
- **Dosya:satır:** `scenes/rooms/mirrors_labyrinth.tscn:49-59`, `scenes/rooms/mirrors_shrine.tscn:49-65`
- **Kanıt:**
  - `~/.cache/trr_qa/data/t_a3/godot/app_userdata/The Room Remembers/qa/t_a3_shots/rooms/24_mirrors_labyrinth_L.png`, `24_mirrors_labyrinth_R.png`, `25_mirrors_shrine_L.png`, `25_mirrors_shrine_R.png`

### 7. `cs04_night_1927` Ara Sahnesinde 2. Altyazı Video Bitip Kare Karardıktan Sonra Geliyor
- **ÖNEM:** küçük
- **Oda:** `mirrors_1927` (ODA 25 · 1927 Gecesi — `cs04_night_1927`)
- **Yeniden üretme adımları:**
  1. `cs04_night_1927` ara sahnesini atlamadan sonuna kadar izle.
- **Beklenen / Olan:**
  - **Beklenen:** 2. altyazı video akarken veya net görünür bir kare üzerinde okunmalı.
  - **Olan:** `cs04_night_1927.ogv` `3.96 sn` sonunda kararmaya yaklaşan karanlık bir karede biterken `_min_subtitle_duration()` toplam süreyi `7.75 sn`'ye uzatıyor; 2. altyazı ancak `t=4.01 sn`'de (video bittikten sonra) beliriyor ve `3.79 sn` boyunca kararmış donuk son kare üstünde kalıyor. (Benzer biçimde `cs03_subject_14` `3.73 sn`, `cs05_memory_book` `3.57 sn` son karede bekliyor ancak son kareleri aydınlık.)
- **Dosya:satır:** `scripts/ui/cinematic_overlay.gd:48-51,484-508,782-785`, `assets/cinematics/cs04_night_1927.ogv`
- **Kanıt:**
  - `CS_META|cs04_night_1927|using_video=true|stream_len=3.958|duration=7.750|min_sub=7.750`
  - `CS_VID_END|cs04_night_1927|elapsed=3.96|max_spos=3.93|duration=7.75|vp_playing=false`
  - `CS_DONE|cs04_night_1927|by=natural|wall=7.98s|...|switches=t=0.07:'...' ; t=4.01:'Kapılar dışarıdan kilitlendi. Camın arkasında biri durup içeriyi izledi.'`
  - `~/.cache/trr_qa/data/t_a3/godot/app_userdata/The Room Remembers/qa/t_a3_shots/cutscenes/cs04_night_1927_sub2.png`

---

## Temiz Çıkan Alanlar (Hata Bulunmadı)
- **Müzik ve Ses Atamaları (31/31 oda):** Hata bulunmadı. 31 odanın hiçbirinde sessiz kalan müzik veya ortam katmanı yok (`no_silent_music_rooms`, `no_silent_amb_rooms`, `no_silent_master_rooms` PASS; Master RMS `0.0191–0.1014`, tepe `0.0660–0.4313`). Başlık müziği (`peak=0.2532`), özel oda rotaları (`awakening_s_room` → `title_echo`, `core_bloom_garden` → `decay_bloom`), 7 oda atmosferinin (`ROOM_MOODS`) uygulanıp sıfırlanması, ölüm/yeniden doğuş kurtarması ve 29 SFX + 2 stinger üretimi 0 hata verdi. Kodda tanımsız SFX kimliği yok.
- **Ara Sahne Oynatma, Atlama ve Oyuna Dönüş (8/8 klip + `EyeOpenIntro`):** Hata bulunmadı. 8 klibin tamamı gerçek `.ogv` ile başladı (`using_video=true`), `cs01` 5 zamanlı altyazıyı tam zamanında gösterdi (`18.00 sn`), `fin02b_shard_pull` kesilmeden tam `13.50 sn` oynadı, `0.55 sn` grace süresinde `Space`/dokunuş/geri engellendi, grace sonrası `SkipButton` dokunuşu/`Esc`/`Space`/Android geri temizce atladı, `UiGate` (`6→0`) ve `MusicBed` ducking (`-6 dB→0.0 dB`) eksiksiz geri döndü, çıkışta oyuncu gerçek girdiyle anında hareket etti (`dx=48.5`), `TestMode.play_clip` görülme bayrağı sızdırmadı.
- **Eksik Doku / Kırık Sprite (31/31 oda):** Hata bulunmadı (`awakening_passage` içindeki 4 `InteractGlow` `texture=null` kaydı `ring_pedestal_` için kasıtlı `suppress_halo` ayarıdır). Başlık, uzun diyalog ve günlük ekranlarında taşan/kesilen metin görülmedi.
