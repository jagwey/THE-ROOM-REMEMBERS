# D4a — Görsel AI-Slop, 31 Canlı Oda Ekran Görüntüsü, Portreler, 4 Sinematik & UI/HUD/Mobil Derin Denetim Raporu

- **Sürüm / Commit:** THE ROOM REMEMBERS `v1.22.0` (`1c34fb2`)
- **Denetim Kapsamı:** 31 canlı oda PNG'si (`/tmp/trr_v122_shots/rooms/01_awakening.png`–`31_core.png`), 7 portre (`assets/portraits/portrait_*.png`), 4 sinematik karesi (`assets/cinematics/cs01..cs04.png`), 4 yardımcı HUD/prop PNG'si (`dash.png`, `clock_1927.png`, `clock_1995.png`, `curse_cloud_puff.png`) + 9 UI/HUD/mobil/dünya betiği ve ilgili sahneler (`16:9` `640×360` ve `20:9` `800×360` `stretch/aspect="expand"` doğrulaması)
- **İncelenen Görsel Sayısı:** **42 hedef görsel** (31 oda + 7 portre + 4 sinematik) + **4 doğrulama PNG'si** = **46 PNG**
- **Bulgu Özeti:** **3 P0** · **9 P1** · **4 P2** (Toplam **16 bulgu**)

---

## 1. Öncelikli Bulgular (`D4a-01` – `D4a-16`)

### `D4a-01` — Haritada asla dolmayan "Uyanış" bölge mührü, Günlükte emekli `awakening_crypt` yönlendirmesi ve 4 emekli Nook hayalet kaydı
- **Önem:** `P0`
- **Kategori:** `HAYALET-ODA`
- **Konum:**
  - `scripts/ui/journal_map.gd:13, 25`
  - `scripts/ui/journal_ui.gd:410, 489-493`
  - `scripts/world/nook_record.gd:5-11`
  - `scripts/world/room_transition.gd:22-31`
- **Somut Kanıt:**
  1. `journal_map.gd:13` Uyanış bölgesinin mührünü `{"id": "awakening", "seal": &"awakening_memory_code"}` olarak tanımlar. Proje taramasında `awakening_memory_code` / `memory_seal.gd` yalnızca **emekli** `scenes/rooms/awakening_seal.tscn` içinde bulunur; 31 aktif odanın hiçbirinde bu bulmacayı çözen düğüm yoktur. Yeni bir oyunda Haritadaki Uyanış mühür elması (`_draw_region`, `journal_map.gd:412`) kalıcı olarak sönük kalır.
  2. `journal_ui.gd:489-493` Günlüğe her zaman `"Mühür: ?-?-?"` girdisini ekler ve gövdede `"İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` yazar — oyuncu erişilemeyen **emekli** `awakening_crypt` odasına ("mahzendeki tablette ve yatakta") yönlendirilir.
  3. `journal_map.gd:25` `"shortcut_decay_crypt": ["decay", "awakening"]` emekli `awakening_crypt` kısayolunu taşır.
  4. `nook_record.gd:5-11` (`ROOM_NOOKS`, `TOTAL := 8`) ve `room_transition.gd:22-31` (`NOOK_ROOMS`) içinde 8 kaydın 4'ü emekli odalara (`awakening_crypt`, `decay_catacombs`, `decay_cistern`, `experiment_observation`) bağlıdır. Aktif 31 odada en fazla 4 Nook alınabileceğinden `TOTAL = 8` (ve `Kayıtlar %d/8`) ulaşılamazdır.
- **Düzeltme Önerisi:**
  - `journal_map.gd:13` Uyanış mührünü aktif bir bulmacaya (`&"awakening_passage_rings"` veya `&"awakening_weight"`) bağla; `journal_map.gd:25`'ten `"shortcut_decay_crypt"` hayalet kısayolunu kaldır.
  - `journal_ui.gd:489-493`'teki eski `SEAL_CODE` / mahzen ipucu bloğunu yalnızca eski kayıtlarda (`awakening_memory_code` çözülmüş veya rakam toplanmışsa) göster ya da kaldır.
  - `nook_record.gd` ve `room_transition.gd`'den 4 emekli odayı temizleyip `TOTAL` değerini aktif Nook sayısına (`4`) eşitle.

---

### `D4a-02` — 16/31 aktif odada `ParallaxFront` enkaz ve kitap yığınlarının zeminden ~33 px havada asılı durması
- **Önem:** `P0`
- **Kategori:** `GÖRSEL-UI`
- **Konum:**
  - `scripts/world/room_atmosphere.gd:24-25, 123`
  - `assets/backgrounds/library/front.png`, `assets/backgrounds/experiment/front.png`, `assets/backgrounds/mirrors/front.png`
  - Canlı PNG kanıtları: `11_library_hall.png`–`15_library_forbidden_wing.png`, `16_experiment_cells.png`–`20_experiment_quarantine.png`, `21_mirrors_reverse.png`–`26_mirrors_1927.png`
- **Somut Kanıt:**
  - PNG alfa sınır ölçümü (`640×360` dokuların sol ve sağ yarısı):
    - `library/front.png`: sol yarı (dev kitap yığını) `y = 201..266`, sağ yarı (şamdan) `y = 173..295`
    - `experiment/front.png`: sol yarı (haçlı taş enkaz) `y = 201..266`, sağ yarı (şamdan) `y = 173..295`
    - `mirrors/front.png`: sol yarı (ayna kırıkları) `y = 173..295`, sağ yarı (haçlı taş enkaz) `y = 201..266`
  - `room_atmosphere.gd:25, 123` bu üç bölge için `FRONT_BOTTOM_ROW = 295.0` değerini kullanarak tüm `ParallaxFront` katmanını `284.0 - 295.0 = -11.0 px` yukarı kaydırır. Sonuç olarak `y = 266`'da biten taş enkaz ve kitap yığını `y = 255`'te (yürünebilir zemin çizgisi `y = 288`'den **33 px havada**) asılı kalır.
  - `24_mirrors_labyrinth.png`'de bu havada asılı taş enkaz uçurum boşluğunun üstüne taşar; `26_mirrors_1927.png`'de bankın sağ ucunun üstünde yarısı havada durur.
- **Düzeltme Önerisi:**
  - `library/front.png`, `experiment/front.png` ve `mirrors/front.png` içinde her iki yarının tabanını aynı zemin satırına (`y = 295` veya `y = 284`) hizala (sol/sağ öğeleri aynı tabana oturt), böylece tek `FRONT_BOTTOM_ROW` ofseti tüm ön plan öğelerini zemine tam oturtur.

---

### `D4a-03` — Mobilde çoklu etkileşim seçicisi (`_chooser`) ve uzun hedef çipi (`_hint_chip`) `btn_interact` (Kılıç) düğmesiyle çakışıyor
- **Önem:** `P0`
- **Kategori:** `GÖRSEL-UI`
- **Konum:**
  - `scripts/ui/hud_controller.gd:1304-1315, 1604-1616, 1793-1823`
  - `scenes/ui/hud.tscn:167-180, 231-241`
- **Somut Kanıt:**
  - `16:9` (`640×360`) varsayılan görünümde `_chooser` `PRESET_CENTER_BOTTOM` ve `offset_left = -150`, `offset_right = 150` ile yatayda **`x = 170..470`** (3 satırda `y ≈ 276..346`) kaplar.
  - Aynı anda `buttons_root` (`offset_left = -278`, yani `x = 362`) içindeki `btn_interact` (`offset_left = 104, offset_right = 176, offset_top = 134, offset_bottom = 206`):
    - `%100` buton ölçeğinde **`x = 466..538, y = 270..342`** → `_chooser`'ın sağ kenarı (`470`) ile **4 px çakışır**.
    - `%120` buton ölçeğinde (`apply_button_scale`) `btn_interact.left` **`x = 434`** olur → `_chooser` ile **36 px doğrudan çakışır**.
    - Çentikli mobil `safe_area` (`ml = 32, mr = 32`, genişlik `576`) durumunda `%100` ölçekte dahi `btn_interact.left = 402` vs `_chooser.right = 438` (**36 px çakışma**).
  - Benzer şekilde `_hint_chip` (`26 px` el simgesi + `"1. Mühür Parçası"` / `"Siluet ile konuş"` gibi uzun metinler ≈ `220–245 px`) `16:9` + `%120` ölçekte (`x = 200..445`) `btn_interact`'ın sol kenarına (`x = 434`) biner.
- **Düzeltme Önerisi:**
  - `_chooser` ve `_hint_chip` genişliğini görünür joystick sağ kenarı ile `btn_interact` sol kenarı (`get_touch_button_screen_rects()`) arasındaki net boşluğa dinamik olarak sınırla (veya dokunmatikte `btn_interact`'ın üst bandına / ekran ortasının güvenli genişliğine kelepçele).

---

### `D4a-04` — Saatler Odası (`ODA 12`) duvar saatleri kadranı tamamen boş (bulmaca metniyle çelişiyor), bulanık (`LINEAR`) ve diz hizasında havada
- **Önem:** `P1`
- **Kategori:** `AI-SLOP`
- **Konum:**
  - `assets/trr_refresh/library/clock_1927.png`, `assets/trr_refresh/library/clock_1995.png`
  - `scenes/rooms/library_clockroom.tscn:32-54`
  - Canlı PNG kanıtı: `13_library_clockroom.png`
- **Somut Kanıt:**
  - `library_clockroom.tscn:33` *"İlk saatin akrebi üçte durmuş (1927 → 3)"* ve `:48` *"İkinci saatin akrebi dokuzda durmuş (1995 → 9)"* derken her iki PNG'nin doğrudan görsel incelemesinde saat yüzlerinin **akrep ve yelkovansız, tamamen boş krem daire** olduğu görüldü (AI-üretimi kadran detayı eksikliği).
  - `library_clockroom.tscn:36, 51` `texture_filter = 1` (`TEXTURE_FILTER_LINEAR`) tanımlı; pikselli odada iki saat bariz biçimde yumuşak/bulanık görünüyor.
  - Duvar saati formundaki (altında sivri sarkıt finial bulunan) iki saat `position = Vector2(0, -37)` ile duvara asılı değil, zemin çizgisinin ~4–6 px üstünde havada duruyor.
- **Düzeltme Önerisi:**
  - `clock_1927.png` kadranına 3'ü, `clock_1995.png` kadranına 9'u gösteren net piksel sanat akrep/yelkovan ekle; `texture_filter = 0` (`NEAREST`) yap; duvar saatlerini duvar bandına (`y ≈ -75..-90`) taşı veya ayaklı sarkaçlı saat (grandfather clock) tabanı ekle.

---

### `D4a-05` — Üç Tanık (`ODA 11`) cep saati ve kırmızı çiçeği zeminin içine ~14–16 px gömülü
- **Önem:** `P1`
- **Kategori:** `GÖRSEL-UI`
- **Konum:**
  - `scenes/rooms/library_witness.tscn:120-153`
  - `assets/props/pocket_watch.png` (`64×64`)
  - Canlı PNG kanıtı: `12_library_witness.png`
- **Somut Kanıt:**
  - `ClockEcho` `position = Vector2(230, 270)`, `Sprite2D` `centered = true` ve varsayılan `scale = Vector2(1, 1)` (`64×64` doku → `y = 238..302`). `WalkableTerrain` üst yüzeyi `y = 288` (`z_index = 2`) olduğundan cep saatinin alt **14 px'lik (~%22) kısmı** doğrudan taş zeminin içine gömülü ve kesilmiş durumda.
  - Aynı sahnede `FlowerEcho` (`y = 272`, `scale = 1, 1`) de aşırı büyük ve alt sap kısmı zemine gömülü (`y = 304`'e kadar iniyor).
- **Düzeltme Önerisi:**
  - `ClockEcho` `Sprite2D` ölçeğini `0.55–0.65` aralığına çekip `position.y` değerini tabanı tam `y = 288`'e oturacak biçimde ayarla (`ClockEcho.y = 288`, `Sprite2D.position.y = -height * scale * 0.5`); `FlowerEcho` için aynı taban hizalamasını uygula.

---

### `D4a-06` — Lanet Bulutu (`curse_cloud.gd`) piksel sanatı bozan tekrarlı "kırmızı baloncuk ızgarası" oluşturuyor ve zemin yüzeyinin altına taşıyor
- **Önem:** `P1`
- **Kategori:** `AI-SLOP`
- **Konum:**
  - `scripts/world/curse_cloud.gd:35-38, 76-87`
  - `assets/props/curse_cloud_puff.png` (`16×16`)
  - Canlı PNG kanıtları: `09_decay_shilda_wall.png`, `20_experiment_quarantine.png`, `27_core_threshold.png`
- **Somut Kanıt:**
  - `curse_cloud_puff.png` yumuşak kenarlı 16×16 kırmızı bir nokta; `curse_cloud.gd:35-37` bunu `10×12 px` aralıkla tekrarlayarak piksel sanat mimarisinin üstünde göze batan bir kırmızı benek/baloncuk ızgarası oluşturuyor.
  - `y` döngüsü `8`'den (`p.y = -8`) başlıyor, `cos(phase) * 4.0` salınımı ile `-4`'e iniyor ve `16×16` doku `pos - Vector2(8, 8)` ile çizildiğinde alt kenar `y = +4..+8 px` **zemin üst çizgisinin altına**, tuğla duvar cephesinin üstüne (`z_index = 4 > WalkableTerrain z_index = 2`) taşıyor.
- **Düzeltme Önerisi:**
  - `curse_cloud.gd:35` `y` başlangıcını en az `14` yap ve `pos.y` üst sınırını `-8.0` ile kelepçele (veya zemin maskesi uygula); ayrıca tekdüze ızgara yerine farklı boyutlu pikselli duman şeritleri / dithered shader kullanarak piksel sanat tutarlılığı sağla.

---

### `D4a-07` — `interact_glow.gd` 2 kademeli parıltıda sınıflandırılmamış etkileşimler uzaktan tamamen görünmez (`alpha = 0`), zorunlu tanık/saat ipuçları ise "opsiyonel" sayılıp siliniyor
- **Önem:** `P1`
- **Kategori:** `GÖRSEL-UI`
- **Konum:**
  - `scripts/world/interact_glow.gd:21-42, 144-173, 438-456`
  - Canlı PNG kanıtları: `03_awakening_passage.png`, `06_decay_vines.png`, `07_decay_weight.png`, `12_library_witness.png`, `13_library_clockroom.png`
- **Somut Kanıt:**
  1. `interact_glow.gd:438-455`: `if _optional_lore:` dışındaki `else` dalında yalnızca `if _is_target or _in_range:` ve `elif _mandatory_puzzle and not spent:` dalları var. `MANDATORY_PUZZLE_SCRIPTS` listesinde olmayan tüm `on_interact` hedefleri (`cracked_mirror.gd`, `s_room_shrine.gd`, `flower_source.gd`, `page_pickup.gd`, `keeper_controller.gd`, `memory_seal_point.gd`, `corpse.gd`) oyuncu yaklaşana kadar `final_a = 0.0` ile **hiç parlamıyor** (ör. `06_decay_vines.png`'de kırmızı çiçek ve `13_library_clockroom.png`'de `ordered_relic` saatleri sıfır parıltılı).
  2. `12_library_witness.png` (`echo_interactable.gd`) ve `03_awakening_passage.png` (`echo_point.gd`) odanın **zorunlu ana bulmaca ipucu** olduğu halde `OPTIONAL_LORE_SCRIPTS` içinde `scale * 0.42`, `BLEND_MODE_MIX` ve `0.06..0.10` alfa ile uzaktan neredeyse seçilemiyor.
  3. Tersine `07_decay_weight.png`'de ikincil yardımcı olan `reset_lever.gd` ("Taşı Sıfırla") zorunlu kademede dev altın güneş halkasıyla Noroi'nin üstüne biniyor.
  4. `interact_glow.gd:24, 37, 46` emekli `awakening_seal_echo_recall.gd` betiğini hâlâ listeliyor.
- **Düzeltme Önerisi:**
  - `else` dalına düşük yoğunluklu bir varsayılan uzak parıltı (`0.14 + 0.08 * pulse`) ekle; `cracked_mirror.gd`, `flower_source.gd`, `page_pickup.gd`, `s_room_shrine.gd` ve `ordered_relic.gd` (bulmaca ipucu olanlar) için 1. kademe desteği ver; `reset_lever.gd` ölçeğini küçült (`_subtle_prop`); `awakening_seal_echo_recall.gd` ölü referansını sil.

---

### `D4a-08` — Oda içi prop ve NPC çakışmaları (`ODA 14 Yasak Kanat`, `ODA 28 Hafıza Kasası`, `ODA 03 Kırık Geçit`, `ODA 11 Üç Tanık`)
- **Önem:** `P1`
- **Kategori:** `GÖRSEL-UI`
- **Konum:**
  - `scenes/rooms/library_forbidden_wing.tscn:40-90` (`15_library_forbidden_wing.png`)
  - `scenes/rooms/core_memory_vault.tscn:38-108` (`29_core_memory_vault.png`)
  - `03_awakening_passage.png`, `12_library_witness.png`
- **Somut Kanıt:**
  - **`15_library_forbidden_wing.png`:** `keeper_observe` (`Vector2(150, 288)`) Noroi'nin doğuş koordinatıyla birebir aynı → karanlık gölge Noroi'nin sırtına yapışık görünüyor. `Shard1` (`x = 495, y = 288`, büyük kırmızı balmumu mühür) ile `WingCandlestick` (`x = 480, y = 251`) yalnızca `15 px` aralıklı → dev mühür şamdanın yanan mumlarının üstüne saplanıyor. `SoulSlash` (`x = 260`) ile `WingBooks` (`x = 290`) halesi çakışıyor.
  - **`29_core_memory_vault.png`:** Dekoratif `VaultCrystal` (`x = 440, y = 258`) ile etkileşimli `Year1995` (`x = 440, y = 288`) aynı `x = 440`'ta iki `core_crystal.png` olarak üst üste biniyor. `VaultPillarL` (`x = 130, y = 236`) sol mum sunağının ortasından geçiyor; `VaultCandles` (`x = 570`) `YearSon` (`x = 600`) kristalinin kenarına giriyor. Ayrıca üst hedef *"Sütunları olayların sırasına göre uyandır"* derken yerdeki nesneler sütun değil kristal.
  - **`03_awakening_passage.png`:** Sağ tarafta mavi anı sütunu, şamdan ve mezar enkazı tek noktada üst üste yığılmış.
  - **`12_library_witness.png`:** Shilda sağ tarafta şamdanın hemen önünde üst üste binmiş ve kırmızı balmumu mührü eteğinin/ayağının dibinde duruyor.
- **Düzeltme Önerisi:**
  - `library_forbidden_wing.tscn`'de `keeper_observe`'u `x = 220..240` veya sağ tarafa çek, `WingCandlestick`'i `Shard1`'den en az `65 px` uzaklaştır. `core_memory_vault.tscn`'de `x = 440`'taki fazlalık dekoratif `VaultCrystal`'ı kaldır, `VaultPillarL`'yi sol sunak dışına (`x ≈ 200`) ve `VaultCandles`'ı `x = 520`'ye al.

---

### `D4a-09` — Portre & Sinematiklerde karakter sürekliliği ve stil tutarsızlığı (`portrait_unknown.png`, `portrait_x.png`, `cs01–cs04`)
- **Önem:** `P1`
- **Kategori:** `AI-SLOP`
- **Konum:**
  - `assets/portraits/portrait_unknown.png` vs `portrait_shilda.png`
  - `assets/portraits/portrait_x.png`
  - `assets/cinematics/cs01_awakening_rift.png`, `cs02_shilda_garden.png`, `cs03_subject_14.png`, `cs04_night_1927.png`
- **Somut Kanıt:**
  1. **`portrait_unknown.png` (Eski Shilda silueti + hale artığı):** Yeni asil Shilda (`portrait_shilda{,_sad,_stern}.png`) sağa/yukarı bakan, ayrık kâküllü ve kırmızı zambak + kurdeleleri **sol tarafta** (sağ şakağında) olan bir tasarımken; `portrait_unknown.png` öne bakan, düz kâküllü, çiçeği **sağ tarafta** (sol şakağında) ve dantel yakalı **eski Shilda tasarımından** türetilmiş. Ayrıca dış kenarında (özellikle sağdaki çiçek yaprakları ve sol saç tutamında) pürüzlü parlak lila hale artığı var.
  2. **`portrait_x.png` (Stil çatışması):** Kalın siyah konturlu, taramalı (cross-hatching) Batı çizgi roman estetiği kullanıyor; yarı-gerçekçi boyalı anime `portrait_shilda*.png` ve ince çizgili anime `portrait_noroi*.png` ile aynı diyalog sisteminde 3 farklı illüstrasyon dili çatışıyor.
  3. **Sinematik çiçek yönü çelişkisi:** `cs01_awakening_rift.png` ve `cs02_shilda_garden.png`'de Shilda'nın kırmızı çiçeği **sol şakağında** (izleyiciye göre sağda), `cs04_night_1927.png` ve `portrait_shilda*.png`'de **sağ şakağında** (izleyiciye göre solda).
  4. **AI mekanik & çizim artıkları:** `cs04_night_1927.png`'de Kurucu X'in sağ eli vana tekerleğinin kolları/kasnağı yerine doğrudan merkez göbeğini tutuyor ve vana çarkı kapı kilidi/menteşe braketinin üstüne binmiş. `cs03_subject_14.png`'de Noroi'nin pelerininin sağ alt yakasında (serçe parmağının altında) başıboş beyaz "A" benzeri çizgi artığı bulunuyor ve arkadaki ayna Noroi'yi yansıtmıyor. `cs01_awakening_rift.png`'deki ön plan cep saatinin kadranında rakamlar yok (yalnızca çizgiler) ve perspektif olarak yatak gövdesine kıyasla aşırı büyük.
- **Düzeltme Önerisi:**
  - `portrait_unknown.png`'yi doğrudan yeni `portrait_shilda.png` siluetinden (temiz anti-aliased kenarlı, hale artıksız) yeniden üret.
  - `portrait_x.png`'yi `portrait_shilda*.png` / `portrait_noroi*.png` ile uyumlu yumuşak gölgeli anime portre stiline çek.
  - `cs03` pelerin artığını ve `cs04` vana tutuşunu rötuşla; mümkünse `cs02` çiçek yönünü yeni Shilda kanonuyla (sağ şakak / kurdeleli zambak) eşitle.

---

### `D4a-10` — Başlık ekranı (`title_screen.gd`) mobilde güncelleme düğmesiyle 360 px yüksekliği aşıyor; başlık & sinematik katmanlarında çentik (`safe_area`) koruması eksik
- **Önem:** `P1`
- **Kategori:** `GÖRSEL-UI`
- **Konum:**
  - `scripts/ui/title_screen.gd:139-201, 216, 240-254`
  - `scripts/ui/cinematic_overlay.gd:30, 311-367, 381-384`
  - `assets/cinematics/cs01..cs04.png` (`640×360`)
- **Somut Kanıt:**
  1. `title_screen.gd:216, 240-254`: Mobil dokunmatik modda (`custom_minimum_size.y = 34.0`, `separation = 6`) yeni sürüm bulunduğunda `_update_button` görünür olur ve sol sütunda 6 düğme (`6×34 + 5×6 = 234 px`) oluşur. Üst/alt marjin (`32 px`), 30 pt başlık (`~38 px`), alt başlık (`~18 px`), çizgi (`2 px`), boşluk (`8 px`), alt bilgi (`~18 px`) ve VBox aralıkları (`20 px`) ile toplam yükseklik **`370 px > 360 px`** olur; alt bilgi (`v1.22.0`) ekran dışına taşar. Ayrıca `title_screen.gd`'de `DisplayServer.get_display_safe_area()` uygulanmamış (20:9 yatay çentikte kenar `28 px` yetersiz kalabilir).
  2. `cinematic_overlay.gd:352-367`: `DisplayServer.get_display_safe_area()` yok; 20:9 Android cihazlarda sağ üst `"Geç"` düğmesi (`offset_right = -16, offset_top = 12`) yuvarlak köşe / kamera çentiği alanına girebilir.
  3. `cinematic_overlay.gd:311-322, 381-384`: `_scrim_band` `offset_top = -72, offset_bottom = -10` (`62 px` yükseklik, `48 px` iç alan) ve `grow_vertical` varsayılan `GROW_DIRECTION_END`. Büyük metin ayarında (`font_size = 19`) 77 karakterlik `cs03` 2. satırı 3 satıra sarılırsa alt kenardan taşar. Ayrıca `cs01..cs04.png` kaynakları `640×360` (360p) olduğundan `1080p`/`1440p` ekranlarda 3×–4× büyütülerek yumuşuyor.
- **Düzeltme Önerisi:**
  - `title_screen.gd`'de güncelleme düğmesini kayıt kartı veya üst-sağ rozet alanına taşı (ya da 6 düğmede `custom_minimum_size.y = 28..30` / `separation = 4` yap) ve `safe_area` inset'i uygula.
  - `cinematic_overlay.gd`'de `DisplayServer.get_display_safe_area()` uygula, `_scrim_band.grow_vertical = Control.GROW_DIRECTION_BEGIN` yap ve `offset_bottom = -14` ile alttan nefes payı bırak.

---

### `D4a-11` — Üst-sol HUD hedef/ipucu kontrast kaybı, `UYANIŞ ODASI` kartı üst çizgisine temas ve 2 satıra saran hedefin kapı etiketine sıkışması
- **Önem:** `P1`
- **Kategori:** `GÖRSEL-UI`
- **Konum:**
  - `scripts/ui/hud_controller.gd:184-185, 1440-1448, 1572-1588`
  - `scripts/ui/region_title_card.gd:157-168`
  - Canlı PNG kanıtları: `02_awakening_balcony.png`, `03_awakening_passage.png`, `06_decay_vines.png`, `08_decay_greenhouse.png`, `21_mirrors_reverse.png`, `24_mirrors_labyrinth.png`
- **Somut Kanıt:**
  - `02_awakening_balcony.png`: `hint_label` (`WASD yürü · Z saldır · X atıl · E etkileş · I günlüğü aç`) `outline_size = 5` (`hud_controller.gd:185`) ile çizilirken `notification_top()` (`hud_controller.gd:1577`) yalnızca `bottom + 5.0` ekler; outline taşması nedeniyle metnin alt kenarı `UYANIŞ ODASI` kartının üst yatay çizgisine temas eder.
  - `03`, `04`, `06`, `07`, `08`, `10`, `21`, `22`, `24`: `_objective` çıplak `Label` olarak çizildiğinden parlak gotik vitray pencereler ve ayna parlamaları üstünde okunabilirlik düşer.
  - `24_mirrors_labyrinth.png`: Hedef metni 2 satıra sarılınca (`"...son boşluğu bedeninle\nkapat."`), `label_dy = -28.0` (`mirrors_labyrinth.tscn:28`) ile yukarı alınmış `"Kırılmayan Ayna\n[E] Geç"` kapı etiketiyle dikeyde neredeyse çarpışır.
- **Düzeltme Önerisi:**
  - `notification_top()` boşluğunu `bottom + 10.0` yap (outline payını dahil et); `_objective` arkasına düşük opaklıklı gotik yarı-saydam scrim (`Color(Palette.VOID, 0.45)`) ekle; `mirrors_labyrinth.tscn` sol kapı `label_dy` değerini `-10.0`'a indir.

---

### `D4a-12` — Mobil `Atıl` düğmesi varken `MobileInputManager` hâlâ `"Sağda yana kaydır"` metni veriyor; `DashCaption` ikonu örtüyor ve `SoulChargeRing` HDR/cooldown çakışması yapıyor
- **Önem:** `P1`
- **Kategori:** `AKIŞ`
- **Konum:**
  - `scripts/autoload/mobile_input_manager.gd:75-76`
  - `scripts/ui/hud_controller.gd:625, 785-817, 853-854`
  - `scripts/ui/hud_touch_button.gd:72-92`
  - `assets/hud/dash.png` (`64×64`)
- **Somut Kanıt:**
  1. `hud_controller.gd:625, 785-796` artık `ability_shadow_dash` açıldığında sağda özel `Atıl` (`btn_dash`) düğmesi gösterirken `mobile_input_manager.gd:75-76` hâlâ `return "Sağda yana kaydır" if touch else "X"` döndürüyor; mobil öğretici metinleri yeni düğmeyle çelişiyor.
  2. `DashCaption` (`"Atıl"`, `offset_top = -15.0..-1.0`) doğrudan `64×64` `dash.png` çerçevesinin alt kenarındaki piksel elmas süsünün üstüne biniyor; ayrıca `btn_jump` ve `btn_interact` üzerinde benzer alt metin etiketi olmadığından görsel dil tutarsız.
  3. `hud_controller.gd:806-816` `SoulChargeRing` yayını `r = minf(sz.x, sz.y) * 0.5 - 2.0` yarıçapında çizerken `hud_touch_button.gd:90-92` cooldown yayını da **birebir aynı `r - 2.0`** yarıçapında çiziyor; üst üste biniyorlar. Ayrıca `hud_controller.gd:854` `btn_interact.modulate = Color(SOUL_CHARGE_TINT, ...)` (`Palette.PALE_LILAC * 2.0`, HDR `> 1.0`) ataması çocuk düğüm `SoulChargeRing`'i de modüle edip `Palette.ATTENTION` ve `Palette.IVORY` halka renklerini aşırı doygun beyaza patlatıyor.
- **Düzeltme Önerisi:**
  - `mobile_input_manager.gd:76` dönüşünü `"Atıl"` (veya `"Atıl (veya yana kaydır)"`) yap.
  - `DashCaption` etiketini butonun dışına/altına (`offset_top = 0, offset_bottom = 14`, butonun altına) al veya tüm eylem butonlarına tutarlı küçük altyazı ver.
  - `hud_controller.gd:854`'te `btn_interact.modulate` yerine `btn_interact.self_modulate` kullan ve `SoulChargeRing` yarıçapını `r + 2.0` dış halkaya al.

---

### `D4a-13` — Prosedürel düşük-detaylı oda çizimleri piksel sanat estetiğiyle çatışıyor (`ODA 02`, `ODA 21`, `ODA 23`, `ODA 27/28`, `ODA 29`)
- **Önem:** `P2`
- **Kategori:** `AI-SLOP`
- **Konum:**
  - `scripts/world/room_backdrop.gd` (`02_awakening_balcony.png`)
  - `scripts/world/room_polish.gd:109-141` (`22_mirrors_gallery.png`)
  - `scripts/world/built_room.gd:192-239` & `scenes/rooms/mirrors_labyrinth.tscn:54-58` (`24_mirrors_labyrinth.png`, `25_mirrors_shrine.png`)
  - `28_core_seal_chamber.png`, `29_core_memory_vault.png`
  - `scripts/world/dash_line.gd:49-56` (`30_core_bloom_garden.png`)
- **Somut Kanıt:**
  - **`02_awakening_balcony.png`:** Diğer 30 odanın detaylı piksel sanat arka planlarının yanında tamamen düz prosedürel mor tuğla kemerler ve 2 adet ince `Y`-biçimli çizgi direk belirgin kalite düşüşü yaratıyor.
  - **`22_mirrors_gallery.png`:** `room_polish.gd:109-141` (`_build_glass`) sağ arka planda (`x ≈ %75`) görünür bir yarı-saydam gri dikdörtgen dikişi ve `UiTheme.apply_outlined` uygulanmamış, çerçevesiz çıplak `"Beden: 0"` yazısı çiziyor.
  - **`24_mirrors_labyrinth.png`:** `built_room.gd:195-205` ekranı boydan boya kesen 2 px camgöbeği çizgi ve kesikli dikey wireframe kutular çiziyor; ayrıca `HangingShardsA` (`y = 31`) ve `25_mirrors_shrine.png`'deki tavan cam kırığı üst-orta `ODA 23` / `ODA 24` başlığının arkasına girip başlık okunabilirliğini bozuyor.
  - **`28_core_seal_chamber.png` & `29_core_memory_vault.png`:** `core/far_alt.png` diğer Çekirdek odalarındaki (`27`, `30`, `31`) güneş tutulmalı piksel sanata kıyasla çok daha basit vektörel/düz kemer görünümünde; `28_core_seal_chamber.png`'de 3 mor sarmaşık perdesi tavana bağlanmadan `y ≈ %50` hizasında havada başlıyor.
  - **`30_core_bloom_garden.png`:** `dash_line.gd:56` havada üst bağlantısı olmayan 3–7 adet ince `draw_line` kırmızı çizgi çiziyor.
- **Düzeltme Önerisi:**
  - `room_polish.gd:135-140` `"Beden: N"` etiketine `UiTheme.apply_outlined` + ince gotik çerçeve ekle ve arka plandaki sert dikdörtgen yerine yumuşak kenarlı ayna çerçevesi kullan.
  - `mirrors_labyrinth.tscn` `HangingShardsA/B` öğelerini `y` veya `x` olarak üst başlık bandından (`x = 200..440` dışı) çıkar.
  - `dash_line.gd` ve `soul_seal.gd` perdelerine üst/alt ankraj veya piksel sanat duman/diken başlığı ekle.

---

### `D4a-14` — Dünya içi etkileşim etiketleri (`InteractNameLabel`) Noroi ile çakışıyor ve kapı/NPC/sunak etiket stilleri tutarsız
- **Önem:** `P2`
- **Kategori:** `GÖRSEL-UI`
- **Konum:**
  - `scripts/world/interact_glow.gd:304-335, 464-487`
  - `scripts/world/room_transition.gd:84-103`
  - Canlı PNG kanıtları: `02_awakening_balcony.png`, `06_decay_vines.png`, `07_decay_weight.png`, `09_decay_shilda_wall.png`, `11_library_hall.png`, `18_experiment_circuit.png`, `23_mirrors_unbroken.png`
- **Somut Kanıt:**
  - `02` (`Gözlem Balkonu`), `06` (`Lanet İzi`), `07` (`Taşı Sıfırla`), `09` (`Kan Dikeni`) ve `23` (`Yankı Sunağı · E: kaydet`) görsellerinde etkileşim kutusu doğrudan Noroi'nin başı/omzu/yüzü üzerine biniyor; `18_experiment_circuit.png`'de `Yankı Sunağı · E: kaydet` kutusu oyuncu odanın sol ucundayken bile uzaktan sürekli açık ve şamdan mumlarının üstünü kapatıyor.
  - `interact_glow.gd` koyu arka planlı, 1 px renkli kenarlıklı kutu kullanırken; kapılar (`[E] Geç`) ve `11_library_hall.png`'deki `"Arşivci"` etiketi çerçevesiz ham metin kullanıyor.
- **Düzeltme Önerisi:**
  - `interact_glow.gd:_fit_name_label()` içinde etiket dikdörtgeni oyuncunun baş kutusuyla kesişiyorsa etiketi oyuncunun üstüne veya karşı yana `12–16 px` kaydır; `echo_altar.gd` etiketini yalnızca yaklaşma menzilinde göster.

---

### `D4a-15` — Miksel (piksel yoğunluğu) farkları, fotoğraf çerçevesi tutarsızlığı ve yoğun arka plan tekrarı
- **Önem:** `P2`
- **Kategori:** `GÖRSEL-UI`
- **Konum:**
  - `scripts/world/lore_point.gd:58-61`
  - `scripts/world/room_atmosphere.gd:40-63`
  - Canlı PNG kanıtları: `02`, `05`, `08`, `10`, `11`–`15`, `17`–`19`, `22`, `30`
- **Somut Kanıt:**
  - `08_decay_greenhouse.png` ve `30_core_bloom_garden.png`'deki tel ayaklı kırmızı çiçek saksıları ile `22_mirrors_gallery.png`'deki küçük ayna (`scale 0.3`), kalın pikselli Noroi ve zemin karolarına göre çok daha ince piksel yoğunluğuna sahip (mixel).
  - `02`, `05`, `10` odalarındaki `photograph.png` `lore_point.gd:58-61` nedeniyle etrafında prosedürel dikdörtgen kutu çerçeveyle yerde dik dururken, `17_experiment_intake.png`'deki polaroid çerçevesiz ve eğik duruyor.
  - `decay/far.png` 5 odada (`03`, `04`, `06`, `07`, `10` + `08_decay_greenhouse` da cam sera değil aynı yıkık gotik salon), `library/far.png` 4 odada (`11`, `13`, `14`, `15`), `experiment/far.png` 3 odada (`17`, `18`, `19`) tekrar ediyor.
- **Düzeltme Önerisi:**
  - `17_experiment_intake` polaroidini diğer fotoğraf proplarıyla aynı çerçeve/ölçek sistemine al; saksı ve küçük ayna sprite'larını oyun piksel ızgarasına uyarla.

---

### `D4a-16` — `portrait_noroi_sad.png` ifadesinin nötr okunması, portre kırpma farkı, sinematik altyazı hızı / yanlışlıkla atlama ve `mobile_input_manager` geri-ipucu fontu
- **Önem:** `P2`
- **Kategori:** `AKIŞ`
- **Konum:**
  - `assets/portraits/portrait_noroi_sad.png` vs `portrait_noroi.png`, `portrait_shilda*.png`
  - `scripts/ui/cinematic_overlay.gd:26, 184, 220-227`
  - `scripts/autoload/mobile_input_manager.gd:276-285`
- **Somut Kanıt:**
  - `portrait_noroi_sad.png` yalnızca daha soğuk/soluk tonlu ve ağzı kapalı bir kopya; kaş eğimi `portrait_noroi.png` ile neredeyse aynı olduğundan "üzgün" duygusu `portrait_shilda_sad.png` kadar net okunmuyor. Ayrıca `portrait_noroi*.png` saç tepesinden sıkı kırpılmışken `portrait_shilda*.png` ve `portrait_x.png` tam baş + omuz içeriyor (`portrait_medallion.gd` dairesel maskesinde oran farkı yaratıyor).
  - `cinematic_overlay.gd:26, 184, 220-227`: 5 sn'lik sinematikte ~75 karakterlik her altyazı ~2.1 sn (fade hariç) ekranda kalıyor; ayrıca `SKIP_GRACE_SEC = 0.18` sonrası "Geç" düğmesi dışında ekranın herhangi bir yerine tek dokunuş tüm sinematiği anında kapatıyor.
  - `mobile_input_manager.gd:276-285`: `_show_back_hint()` etiketi `UiTheme.apply_outlined` çağırmadığı için Pixeloid yerine Godot varsayılan fontuyla çiziliyor.
- **Düzeltme Önerisi:**
  - `portrait_noroi_sad.png` kaşlarını hafifçe içe/yukarı eğerek hüzün ifadesini belirginleştir; `cinematic_overlay.gd`'de `SKIP_GRACE_SEC`'i `0.6–0.8 sn` yap (veya mobilde tek dokunuşta önce "Geç" düğmesini vurgula, ikinci dokunuşta atla); `_show_back_hint()` etiketine `UiTheme.apply_outlined` uygula.

---

## 2. 31/31 Canlı Oda Görsel Kontrol Tablosu (`/tmp/trr_v122_shots/rooms/`)

| # | Dosya | HUD Başlığı | Durum | Somut Görsel Gözlemler |
|---|---|---|---|---|
| 01 | `01_awakening.png` | `ODA 01 · Uyanış` | **Temiz / Minör** | Zengin piksel sanat, temiz zemin hizası; üst-sol hedef/ipucu scrimsiz. |
| 02 | `02_awakening_balcony.png` | `ODA 02 · Gözlem Balkonu` | **Sorunlu** | Prosedürel düz kemer+direk arka plan (`D4a-13`); `WASD...` ipucu `UYANIŞ ODASI` çizgisine değiyor (`D4a-11`); `Gözlem Balkonu` etiketi Noroi'nin başına biniyor (`D4a-14`); kutu çerçeveli fotoğraf (`D4a-15`). |
| 03 | `03_awakening_passage.png` | `ODA 03 · Kırık Geçit` | **Sorunlu** | Sağda mavi sütun + şamdan + enkaz yığılmış (`D4a-08`); `Ses İzi` parıltısı aşırı sönük (`D4a-07`); parlak pencere üstünde beyaz hedef metni kontrastı düşük (`D4a-11`). |
| 04 | `04_awakening_vigil.png` | `ODA 04 · Nöbet Odası` | **Minör** | `decay/far.png` tekrarı (`D4a-15`); parlak pencere üstünde beyaz hedef metni (`D4a-11`); sağ kenarda Shilda kamera başlangıcında yarım görünüyor. |
| 05 | `05_awakening_s_room.png` | `ODA 01A · S.'nin Odası` | **Minör** | Kutu çerçeveli fotoğraf yerde dik (`D4a-15`); sağ kitaplık üstünde küçük teleskop; sol kapı `[E] Geç` ham metin (`D4a-14`). |
| 06 | `06_decay_vines.png` | `ODA 05 · Sarmaşık Yolu` | **Sorunlu** | `Lanet İzi` etiketi Noroi omzuna biniyor (`D4a-14`); ortadaki kırmızı çiçek sıfır parıltılı (`D4a-07`); `decay/far.png` tekrarı; hedef metni kontrastı düşük (`D4a-11`). |
| 07 | `07_decay_weight.png` | `ODA 06 · Ağırlık Salonu` | **Sorunlu** | `Taşı Sıfırla` etiketi Noroi'nin başına/omzuna, dev altın halkası pelerinine biniyor (`D4a-07`, `D4a-14`); iki plaka arası enkaz sol plakaya hafifçe değiyor; `decay/far.png` tekrarı. |
| 08 | `08_decay_greenhouse.png` | `ODA 07 · Sera` | **Sorunlu** | Arka plan cam sera değil yıkık gotik salon (`D4a-15`); saksı ayakları ince piksel/mixel (`D4a-15`); gölge düşman koyu şeritte çok düşük kontrastlı; ortada havada asılı balmumu mühür. |
| 09 | `09_decay_shilda_wall.png` | `ODA 08 · Çatlak Duvar` | **Sorunlu** | Lanet bulutu tekrarlı bulanık kırmızı baloncuk ızgarası + zemin altına taşıyor (`D4a-06`); `Kan Dikeni` etiketi Noroi göğsüne biniyor (`D4a-14`). |
| 10 | `10_decay_garden.png` | `ODA 09 · Solmuş Bahçe` | **Minör** | Kutu çerçeveli fotoğraf yerde dik (`D4a-15`); 5. kez aynı `decay/far.png` arka planı; parlak pencere üstünde hedef metni (`D4a-11`). |
| 11 | `11_library_hall.png` | `ODA 10 · Hafıza Kütüphanesi` | **P0 Sorunlu** | Sol dev kitap yığını `ParallaxFront` yüzünden **33 px havada** (`D4a-02`); `Arşivci` etiketi çerçevesiz ham metin (`D4a-14`); sağdaki kitap ve çiçek halesi havada. |
| 12 | `12_library_witness.png` | `ODA 11 · Üç Tanık` | **P0/P1 Sorunlu** | Sol dev kitap yığını **havada** (`D4a-02`); cep saati zemine **~14 px gömülü** (`D4a-05`); zorunlu tanıklar parıltısız (`D4a-07`); Shilda şamdan + mühürle sıkışık (`D4a-08`). |
| 13 | `13_library_clockroom.png` | `ODA 12 · Saatler Odası` | **P0/P1 Sorunlu** | Sol kitap yığını **havada** (`D4a-02`); iki duvar saatinin kadranı **tamamen boş**, `LINEAR` bulanık ve diz hizasında havada (`D4a-04`); saatler parıltısız (`D4a-07`); sağ kenarda karanlık Shilda hayaleti düşük kontrastlı. |
| 14 | `14_library_page.png` | `ODA 13 · Unutulmuş Sayfa` | **P0 Sorunlu** | Sol dev kitap yığını **havada** (`D4a-02`); `library/far.png` arka plan tekrarı (`D4a-15`). |
| 15 | `15_library_forbidden_wing.png` | `ODA 14 · Yasak Kanat` | **P0/P1 Sorunlu** | Sol kitap yığını **havada** (`D4a-02`); `keeper_observe` gölgesi Noroi'ye yapışık, dev kırmızı mühür şamdan mumlarına saplanmış, `SoulSlash` kitap yığınıyla çakışıyor (`D4a-08`). |
| 16 | `16_experiment_cells.png` | `ODA 15 · Gözlem Hücreleri` | **P0 Sorunlu** | Sol taş haç/enkaz **33 px havada** (`D4a-02`); sağ üstteki kırmızı tüp günlük simgesinin hemen altında kalabalık yaratıyor. |
| 17 | `17_experiment_intake.png` | `ODA 16 · Kabul Odası` | **P0 Sorunlu** | Sol taş enkaz **havada** (`D4a-02`); polaroid diğer odalardaki gibi çerçeveli değil (`D4a-15`); açık defter zeminde çok küçük. |
| 18 | `18_experiment_circuit.png` | `ODA 17 · Yankı Devresi` | **P0 Sorunlu** | Sol taş enkaz **havada** (`D4a-02`); `Yankı Sunağı · E: kaydet` etiketi oyuncu uzaktayken bile şamdan mumlarının üstünde açık (`D4a-14`). |
| 19 | `19_experiment_authority.png` | `ODA 18 · Yetki Masası` | **P0 Sorunlu** | Sol taş enkaz **havada** (`D4a-02`); sağdaki yaratık şamdan tabanıyla çakışıyor; `experiment/far.png` tekrarı. |
| 20 | `20_experiment_quarantine.png` | `ODA 19 · Karantina Mahzeni` | **P0/P1 Sorunlu** | Sol taş enkaz **havada** (`D4a-02`); sağdaki lanet bulutu tekrarlı baloncuk ızgarası + zemin altına taşıyor (`D4a-06`); pano zeminde dik duruyor. |
| 21 | `21_mirrors_reverse.png` | `ODA 20 · Ayna Geçidi` | **P0 Sorunlu** | Sağ taş enkaz **33 px havada** (`D4a-02`); hedef 2 satıra sarılıp kontrast kaybediyor (`D4a-11`); yerdeki kırmızı diken tuzakları çok silik/düşük kontrastlı. |
| 22 | `22_mirrors_gallery.png` | `ODA 21 · Bedenler Galerisi` | **P0/P2 Sorunlu** | Sağ taş enkaz **havada** (`D4a-02`); çerçevesiz çıplak `"Beden: 0"` ve saydam gri dikdörtgen dikişi (`D4a-13`); minik ayna miksel (`D4a-15`); mor sarmaşık enkazla çakışıyor. |
| 23 | `23_mirrors_unbroken.png` | `ODA 22 · Kırılmayan Ayna` | **P0/P2 Sorunlu** | Sağ taş enkaz Shilda'nın asasının arkasında **havada** (`D4a-02`); `Yankı Sunağı · E: kaydet` kutusu Noroi'nin yüzüne değiyor (`D4a-14`). |
| 24 | `24_mirrors_labyrinth.png` | `ODA 23 · Yansıma Labirenti` | **P0/P1/P2 Sorunlu** | Sağ taş enkaz uçurum üstünde **havada** (`D4a-02`); 2 satıra saran hedef `"Kırılmayan Ayna [E] Geç"` etiketine sıkışıyor (`D4a-11`); ekranı kesen ham camgöbeği çizgi + kesikli kutular + `ODA 23` başlığına giren cam kırığı (`D4a-13`). |
| 25 | `25_mirrors_shrine.png` | `ODA 24 · Ayna Tapınağı` | **P0/P2 Sorunlu** | Sağ taş enkaz **havada** ve kırmızı diken sütunu içinden geçiyor (`D4a-02`); üst-orta cam kırığı `ODA 24 · Ayna Tapınağı` başlığının arkasına giriyor (`D4a-13`). |
| 26 | `26_mirrors_1927.png` | `ODA 25 · 1927 Gecesi` | **P0 Sorunlu** | Sağ taş enkaz bankın köşesine çarpıp yarısı **havada** (`D4a-02`); sol mavi anı sütunu Noroi'nin ayağına değiyor ve alt kenarı zemin bordürünün altına hafifçe taşıyor. |
| 27 | `27_core_threshold.png` | `ODA 26 · Son Eşik` | **P1 Sorunlu** | Etkileyici tutulma arka planı; ancak sağdaki lanet bulutu tekrarlı bulanık kırmızı baloncuklar halinde zemin altına taşıyor (`D4a-06`). |
| 28 | `28_core_seal_chamber.png` | `ODA 27 · Mühür Odası` | **P2 Sorunlu** | Düz prosedürel/vektör arka plan (`D4a-13`); 3 mor sarmaşık perdesi tavana bağlanmadan `y ≈ %50`'de havada başlıyor ve arka plan çiçekleriyle karışıyor; sağ kenarda mavi sütun yarım kesik. |
| 29 | `29_core_memory_vault.png` | `ODA 28 · Hafıza Kasası` | **P1 Sorunlu** | `x = 440`'ta dekoratif + etkileşimli iki kristal üst üste (`D4a-08`); sol sütun sunak mumlarından geçiyor; sağ şamdan kristale giriyor; hedef "Sütun" derken nesneler kristal. |
| 30 | `30_core_bloom_garden.png` | `ODA 29 · Çiçek Bahçesi` | **P2 Sorunlu** | Ortada üst bağlantısız 3 ince kırmızı çizgi (`dash_line.gd`, `D4a-13`); solda miksel tel saksı sunakla sıkışık (`D4a-15`). |
| 31 | `31_core.png` | `ODA 30 · Çekirdek` | **Temiz** | En güçlü görsel kompozisyon; net tutulma arka planı, temiz zemin hizası, net ön plan Çekirdek Kristali. |

---

## 3. Portreler (`7/7`) ve Sinematikler (`4/4`) Görsel Kontrol Tablosu

### Portreler (`assets/portraits/`, `512×512`)
| Dosya | Anatomi / AI-Slop | Stil & Tutarlılık | Durum & Notlar |
|---|---|---|---|
| `portrait_shilda.png` | Temiz (göz, kulak, küpe, zambak, kurdele kusursuz) | Yarı-gerçekçi boyalı anime (yeni asil kanon, çiçek sol kenarda / sağ şakakta) | **Temiz** — Referans kalitede. |
| `portrait_shilda_sad.png` | Temiz (gözyaşları ve kaş bükümü çok doğal) | `portrait_shilda.png` ile birebir tutarlı | **Temiz** — Çok güçlü ifade varyantı. |
| `portrait_shilda_stern.png` | Temiz (çatık kaş, sert bakış, gergin dudak) | `portrait_shilda.png` ile birebir tutarlı | **Temiz** — Çok güçlü ifade varyantı. |
| `portrait_noroi.png` | Temiz (5 parmak yok, kızıl nişangâh sol göz keskin) | İnce çizgili anime; saç tepesinden sıkı kırpılmış (`D4a-16`) | **Minör** — Kırpma oranı Shilda/X'ten daha yakın. |
| `portrait_noroi_sad.png` | Temiz | Kaş eğimi nötr kalmış, sadece renk soluk + ağız kapalı (`D4a-16`) | **P2** — Hüzün ifadesi zayıf okunuyor. |
| `portrait_unknown.png` | Kenarlarda pürüzlü lila hale artığı (`halo artığı`) | **Eski Shilda silueti** (öne bakan, çiçek karşı tarafta, dantel yaka) — yeni `portrait_shilda.png` ile **uyuşmuyor** (`D4a-09`) | **P1** — Yeni Shilda siluetinden temiz yeniden üretilmeli. |
| `portrait_x.png` | Anatomi temiz (koyu kapüşon + yakut broş) | **Kalın mürekkepli Batı çizgi roman / cross-hatching** — Shilda/Noroi anime stiliyle çatışıyor (`D4a-09`) | **P1** — Anime portre stiline uyarlanmalı. |

### 4 Sinematik (`assets/cinematics/`, `640×360`)
| Dosya | Anatomi / AI-Slop Gözlemi | Süreklilik & Teknik Not | Durum |
|---|---|---|---|
| `cs01_awakening_rift.png` | Noroi'nin sol eli 5 parmak temiz; cep saati kadranında rakam yok ve yatakla kıyasla aşırı büyük perspektif; kırmızı ruh figürü jenerik | Shilda siluetinde çiçek **sol şakakta** (yeni portrede sağ şakakta); `640×360` (360p) düşük çözünürlük | **P2** |
| `cs02_shilda_garden.png` | Shilda'nın sağ/sol eli ve Noroi'nin eli/çizmeleri temiz; asa simetrik ve oyundaki sprite ile uyumlu | Shilda'nın çiçeği **sol şakakta** (yeni `portrait_shilda` ve `cs04` ile ters yön, `D4a-09`); `640×360` | **P1** |
| `cs03_subject_14.png` | Göğüsteki el 5 parmak temiz; **ancak** pelerinin sağ alt yakasında beyaz "A" benzeri başıboş AI çizgi artığı + ayna Noroi'yi yansıtmıyor | Masadaki çiçek kalın gelincik türü (diğer sahnelerdeki örümcek zambak/kırmızı zambaktan farklı); `640×360` | **P1** |
| `cs04_night_1927.png` | Shilda'nın camdaki iki eli 5'er parmak temiz; **ancak** Kurucu X'in sağ eli vana kolları yerine merkez göbeği tutuyor ve vana çarkı kapı menteşe/kilidine binmiş (`D4a-09`) | Shilda'nın çiçek yönü ve elbisesi yeni `portrait_shilda.png` ile **uyumlu**; X'in yakut broşu `portrait_x.png` ile uyumlu; `640×360` | **P1** |
