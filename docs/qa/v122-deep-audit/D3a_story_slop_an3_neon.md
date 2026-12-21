# THE ROOM REMEMBERS v1.22.0 (`1c34fb2`) — D3a Hikâye, Diyalog, Lore, İpuçları, Zaman Çizelgesi & Metin AI-Slop Denetim Raporu

**Kapsam & Yöntem:** Yalnız salt-okunur analiz (oyun dosyalarına dokunulmadı). `RoomManager.ROOM_ORDER` içindeki **31 aktif oda** temel alındı; kaldırılan **16 emekli oda** aktif içeriklerden ayrıştırılarak aktif metin/UI/ipucu/günlük/harita içindeki **hayalet atıflar** tespit edildi.

| Kapsam Grubu | Dosya Sayısı | Satır Sayısı |
|---|---:|---:|
| `data/dialogue/*.json` (16 aktif + 5 emekli oda JSON'u) | 21 | 455 |
| `scenes/rooms/*.tscn` (31 aktif oda sahnesi) | 31 | 8.019 |
| `scripts/story/*.gd` | 10 | 1.739 |
| `scripts/autoload/*.gd` (temel hikâye/durum/bulmaca/ruh/lanet yöneticileri) | 9 | 3.256 |
| `scripts/ui/*.gd` (günlük, harita, sinematik, HUD, başlık, jenerik vb.) | 9 | 4.769 |
| `scripts/keeper/keeper_controller.gd` & `scripts/main.gd` | 2 | 1.729 |
| `scripts/world/*.gd` (etkileşim, bulmaca, kapı, lore, yankı, ceset betikleri) | 84 | 12.285 |
| **Toplam Taranan** | **166** | **32.252** |

## Özet Tablo

| Önem | Adet | Bulgular |
|---|---:|---|
| **P0** | **6** | `D3a-01`, `D3a-02`, `D3a-03`, `D3a-04`, `D3a-05`, `D3a-06` |
| **P1** | **12** | `D3a-07` .. `D3a-18` |
| **P2** | **6** | `D3a-19` .. `D3a-24` |
| **Toplam** | **24** | — |

---

## P0 — Kritik Bulgular

### `D3a-01` · `[P0]` · `HAYALET-ODA` · Her Oyuncunun Günlüğünde Kalıcı Emekli Mahzen Kaydı (`7-2-5`) ve Çözülemez Uyanış Harita Mührü
- **Konum:**
  - `scripts/ui/journal_ui.gd:489-493`
  - `scripts/autoload/puzzle_manager.gd:325-329`
  - `scripts/ui/journal_map.gd:13`
  - `scripts/autoload/ending_manager.gd:33-34`
  - `scripts/keeper/keeper_controller.gd:749-760`
- **Mevcut Hatalı Metin / Kod:**
  > `scripts/ui/journal_ui.gd:489-493`:
  > `var seal_solved := PuzzleManager.is_solved(&"awakening_memory_code")`
  > `notes.append({"title": "Mühür: " + "-".join(digits), "body": "İzler balkondaki mercekte, mahzendeki tablette ve yatakta."})`
  >
  > `scripts/autoload/puzzle_manager.gd:327-328`:
  > `"orientation": "Hanelerden biri balkonda, ikisi mahzende saklı."`
  > `"explicit": "Mercek yedi, tablet iki, yatak beş: 7-2-5."`
  >
  > `scripts/ui/journal_map.gd:13`:
  > `{"id": "awakening", "seal": &"awakening_memory_code"},`
  >
  > `scripts/autoload/ending_manager.gd:33-34`:
  > `"weight": PuzzleManager.is_solved(&"awakening_weight"),`
  > `"code": PuzzleManager.is_solved(&"awakening_memory_code"),`
- **Etki:** `awakening_crypt` (Mahzen) ve `awakening_seal` (Mühürlü Eşik) emekli edilmiştir; 31 aktif odanın hiçbirinde `awakening_memory_code` veya `awakening_weight` çözümlenmemektedir. Buna rağmen:
  1. `journal_ui.gd:493`, **hiçbir koşul kontrolü olmadan** her yeni oyuncunun Günlüğüne `"Mühür: ?-?-? — İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` notunu ekler; oyuncu oyunda var olmayan mahzeni, tableti ve yatağı arar.
  2. `journal_map.gd:13`, Uyanış bölgesinin harita mührünü `awakening_memory_code` bulmacasına bağladığı için Uyanış bölge elması yeni oyunlarda **asla dolmaz**.
  3. `keeper_controller.gd:749-760`'daki Çekirdek güven teklifi sahnesi (`st["weight"] and st["code"]`) yeni oyunlarda **ölü koda** düşer ve asla tetiklenmez.
- **Düzeltme Önerisi:**
  1. `journal_ui.gd:489-493` bloğunu yalnızca eski kayıtlarda (`seal_solved or GameState.has_seal_digit("7") or GameState.has_seal_digit("2") or GameState.has_seal_digit("5")`) gösterilecek biçimde koşullandır ya da tamamen kaldır.
  2. `journal_map.gd:13`'teki Uyanış bölge mührünü aktif son Uyanış bulmacasına (`&"awakening_vigil"`, `seal_alt: &"awakening_memory_code"`) bağla.
  3. `ending_manager.gd:33-34` içinde `weight` için `awakening_corpse_plate or awakening_weight`, `code` için `awakening_passage_rings or awakening_memory_code` kontrolü yap.

---

### `D3a-02` · `[P0]` · `MANTIK` · Günlük Zaman Çizelgesi Kilitli Dönemlerin (`1921`, `1927`, `1995`) Tüm Spoiler Metinlerini Oyunun Başında Gösteriyor
- **Konum:**
  - `scripts/ui/journal_ui.gd:351-356`
  - `scripts/autoload/game_state.gd:527-545`
- **Mevcut Hatalı Metin / Kod:**
  > `scripts/ui/journal_ui.gd:355-356`:
  > `if not unlocked:`
  > `    blocks.append("[b]%s[/b]\n%s" % [head if head != "" else "???", txt if txt != "" else "Henüz açılmadı."])`
  >
  > `scripts/autoload/game_state.gd:531-532`:
  > `"body": "Tesis kuruldu. Genç bir araştırmacı, S., ilk notlarını tuttu: hafıza bir odaya kaydedilebilir mi?",`
  > `"unlocked": diary > 0 or has_story_flag(&"shilda_past_discovered") or _visited("library_reading_cell"),`
  >
  > `scripts/autoload/game_state.gd:541-544`:
  > `"year": "1995", "title": "Denek 14: Noroi",`
  > `"body": "Yeni bir denek kayda geçti. Göğsüne bir kıymık yerleştirildi; ölüm onu her seferinde geri getirecekti.",`
- **Etki:** `GameState.get_timeline_entries()` kilitli girişlerin `body` metnini dolu döndürür (`## Kilitli girişlerin gövdesi UI'da gizlenebilir.`). Ancak `journal_ui.gd:356`, `not unlocked` durumunda `txt if txt != "" else "Henüz açılmadı."` yazdığı için `txt` hiç boş kalmaz ve **oyunun ilk dakikasında** Günlük açıldığında `1921` (S.), `1927` (17 Haziran 03:14 Mühür Gecesi) ve `1995` (Denek 14: Noroi, göğsündeki kıymık!) tüm ana hikâye sürprizleri doğrudan ekrana basılır. Ayrıca `game_state.gd:532` hâlâ emekli oda `_visited("library_reading_cell")` kontrolünü taşımaktadır.
- **Düzeltme Önerisi:**
  1. `journal_ui.gd:355-356` içinde `not unlocked` iken `head` yerine yalnız yılı (`yr if yr != "" else "???"`) ve gövde yerine sabit `"Henüz açılmadı."` göster (`txt`'yi basma).
  2. `game_state.gd:532` içindeki emekli `_visited("library_reading_cell")` koşulunu kaldır.

---

### `D3a-03` · `[P0]` · `MANTIK` · Kurucu `X` Kimliğinin ODA 17'de (`experiment_intake`) 9 Oda Erken İfşası ve ODA 26 (`mirrors_1927`) ile Çelişki
- **Konum:**
  - `data/dialogue/experiment_intake.json:14`
  - `scenes/rooms/experiment_intake.tscn:71`
  - Karşılaştırma: `scenes/rooms/experiment_authority.tscn:12` (ODA 19), `data/dialogue/mirrors_1927.json:11-13` (ODA 26)
- **Mevcut Hatalı Metin:**
  > `data/dialogue/experiment_intake.json:14` (ODA 17):
  > `{"s": "Noroi", "t": "X onu bana geri vereceği vaadiyle bu belgeyi imzalattı."}`
  >
  > `scenes/rooms/experiment_intake.tscn:71` (ODA 17, `Coat.evidence_body`):
  > `evidence_body = "Yırtık fotoğraftaki kayıp ses dışarıda yitirdiğim yakınıma aitti; X onu geri vereceğini vaat edince belgeyi imzaladım."`
  >
  > `data/dialogue/mirrors_1927.json:11-13` (ODA 26):
  > `{"s": "Kayıt", "t": "Araştırma Yardımcısı S. içeride. Çıkış dışarıdan mühürlendi. — X"}`
  > `{"s": "Noroi", "t": "X. Yetki kaydındaki kazınmış imza da bu muydu?"}`
  > `{"s": "@shilda", "t": "Kurucu'nun harfi. Bütün defterlerin altında aynı harf vardı."}`
- **Etki:** Noroi henüz `X` harfini hiçbir yerde görmeden (imza ODA 16 ve ODA 19'da hâlâ `[kazınmış]` olarak geçer) ODA 17'de `"X onu bana geri vereceği vaadiyle bu belgeyi imzalattı."` der. 9 oda sonra ODA 26'da (`mirrors_1927`) aynı Noroi, `"— X"` imzasını ilk kez görüyormuş gibi `"X. Yetki kaydındaki kazınmış imza da bu muydu?"` diye sorar.
- **Düzeltme Önerisi:** `experiment_intake.json:14` ve `experiment_intake.tscn:71` içinde `"X"` yerine `"Kurucu"` veya `"İmzası kazınan adam"` kullan (ör. `"Kurucu onu bana geri vereceği vaadiyle bu belgeyi imzalattı."`).

---

### `D3a-04` · `[P0]` · `MANTIK` · `cs04_night_1927` Sinematiğinin Diyalogdan Önce "Kurucu X" ve "Kaza Değildi" Gerçeğini Yakması + Final (`final_sequence.gd`) Çelişkisi
- **Konum:**
  - `scenes/rooms/mirrors_1927.tscn:22-25`
  - `scripts/ui/cinematic_overlay.gd:47-50`
  - `data/dialogue/mirrors_1927.json:10-17`
  - `scripts/story/final_sequence.gd:93-112`
- **Mevcut Hatalı Metin:**
  > `scripts/ui/cinematic_overlay.gd:48-49` (`cs04_night_1927`, ODA 26'da diyalogdan ÖNCE oynar):
  > `"17 Haziran 1927, 03:14. Bu bir kaza değildi."`
  > `"Kurucu X kapıyı dışarıdan kilitledi — ve arkasına bakmadan yürüdü."`
  >
  > `data/dialogue/mirrors_1927.json:12-17` (sinematikten 1 sn SONRA):
  > `{"s": "Noroi", "t": "X. Yetki kaydındaki kazınmış imza da bu muydu?"}`
  > `{"s": "@shilda", "t": "Beni çıkarmaya geldi sandım. Altmış sekiz yıl bunu düşündüm."}`
  > `{"s": "Noroi", "t": "Kapıyı dışarıdan kilitleyen kurtarmaya gelmez, Shilda."}`
  > `{"s": "@shilda", "t": "…Biliyorum. Şimdi biliyorum."}`
  >
  > `scripts/story/final_sequence.gd:107-112` (5 oda sonra Final):
  > `["Shilda", "O gün bir kaza değil miydi?"],`
  > `["X", "Hayır, Shilda."],`
  > `["X", "Bu bir deneydi."],`
- **Etki:** Üçlü anlatı çelişkisi oluşur:
  1. `mirrors_1927.tscn:23-25`, `cs04_night_1927` sinematiğini `super.on_interact(by)` (`echo` diyaloğu) öncesinde çalıştırır; sinematik `"Kurucu X"` ve `"Bu bir kaza değildi"` diyerek her şeyi açığa çıkardıktan hemen sonra diyalog aynı kaydı ilk kez öğreniyormuş gibi oynar.
  2. Sinematik `Kurucu X` adını finaldeki `UNKNOWN_VOICE ("X?")` ve `_flag(&"x_revealed")` girişinden 5 oda önce tüketir.
  3. Hem `cs04_night_1927` hem `mirrors_1927.json:16-17` kapının kasten dışarıdan kilitlendiğini kanıtlamışken, Final'de (`final_sequence.gd:107`) Shilda X'e hâlâ `"O gün bir kaza değil miydi?"` diye sorar.
- **Düzeltme Önerisi:**
  1. `mirrors_1927.tscn:22-25` içinde `cs04_night_1927` sinematiğini `await super.on_interact(by)` SONRASINA taşı.
  2. `cs04_night_1927` altyazısında `"Kurucu X"` yerine `"Camın ardındaki siluet"` / `"Kurucu"` kullan; `X` kimliğinin yüzleşmesini finale sakla (ya da `mirrors_1927` yalnızca kazınmamış tek `"— X"` imzasını bırakıp Final'deki satır 107'yi `"Kapıyı dışarıdan kilitlediniz. Neden — bir deney için mi?"` şeklinde güncelle).

---

### `D3a-05` · `[P0]` · `AKIŞ` · `mirrors_gallery` Odasında Olmayan "Soldaki İlk Plaka" İpucunun Tüm Oda Boyunca Takılı Kalması
- **Konum:**
  - `scripts/autoload/puzzle_manager.gd:395-399, 590`
  - `scenes/rooms/mirrors_gallery.tscn:118-155`
  - `scripts/story/campaign_objectives.gd:34`
- **Mevcut Hatalı Metin / Kod:**
  > `scripts/autoload/puzzle_manager.gd:590`:
  > `"mirrors_gallery": [&"mirrors_gallery_plate_1", &"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"],`
  >
  > `scripts/autoload/puzzle_manager.gd:395-399`:
  > `&"mirrors_gallery_plate_1": {"goal": "Galerideki ilk plaka bir ağırlık bekliyor.", "orientation": "Taşı sola it; plaka ağırlığı duyunca kalıcı kilitlenir.", "explicit": "Galerideki taşı soldaki ilk plakaya it."}`
  >
  > `scripts/story/campaign_objectives.gd:34`:
  > `"mirrors_gallery": "Taşı plakalara taşı; aradaki mührü ruhla kes.",`
- **Etki:** `mirrors_gallery.tscn` sahnesinde sol tarafta bir `Plate1` (`mirrors_gallery_plate_1`) **yoktur**; odada yalnızca ortada `GallerySeal` (`mirrors_gallery_plate_2`) ve sağda tek `Plate3` (`mirrors_gallery_plate_3`) vardır (`mirrors_gallery_plate_1` ancak odanın sonundaki `PathGate` açılınca `also_solve` ile işaretlenir). `ROOM_PUZZLES["mirrors_gallery"]` ilk sırada `mirrors_gallery_plate_1`'i listelediği için oyuncu Günlük İpucunu ve ölüm-yardım ipucunu her açtığında **var olmayan sol plakaya taşı itmesi** söylenir; `plate_2` ve `plate_3` ipuçları pratikte hiç görünmez.
- **Düzeltme Önerisi:** `puzzle_manager.gd:590` satırını `"mirrors_gallery": [&"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"]` yap ve `campaign_objectives.gd:34` metnini `"Ortadaki mührü ruhla kes, taşı sağdaki plakaya it."` şeklinde tek plakaya uyarla.

---

### `D3a-06` · `[P0]` · `MANTIK` · `final_choice_together = false` ("Tek Başıma Çıkacağım") Seçimi ile `final_sequence.gd` Sahnesi ve "Ayrı" Kapanış Repliklerinin Çelişmesi
- **Konum:**
  - `scenes/rooms/core_bloom_garden.tscn:61-62, 131-134`
  - `scripts/story/final_sequence.gd:83-133, 146-152, 181-188`
  - `scripts/world/core_crystal.gd:57` & `scripts/world/core_defense.gd:217`
- **Mevcut Hatalı Metin / Kod:**
  > `scenes/rooms/core_bloom_garden.tscn:62, 131-133`:
  > `const OPT_ALONE := "Buradan tek başıma çıkacağım."`
  > `DialogueManager.say(speaker, "Anladım. Yine de yolun açık olsun.")`
  >
  > `scripts/story/final_sequence.gd:148-152` (`variant == "apart"`):
  > `["Noroi", "Göğsümdeki sıcaklık gitti. Bir daha düşersem kalkamayabilirim."],`
  > `["Noroi", "Shilda öte yanda kaldı. Kapılar açılmadan ona ulaşamam."],`
  > `["Noroi", "Kalkıyorum. Onu bulacağım."],`
- **Etki:** Oyuncu bahçede `"Buradan tek başıma çıkacağım."` (`final_choice_together = false`) seçmesine rağmen:
  1. `core` odasında Shilda hâlâ yanındadır, savunma boyunca konuşur (`core_crystal.gd:57`, `core_defense.gd:217`).
  2. `final_sequence.gd:187` (`_place_actors()`) Shilda'yı Noroi'nin **70 px yanına** yerleştirir; satır 83–132 arasındaki bütün diyalog (`"Gidelim."`, `"Mührü kırdık."`) birlikte geçer.
  3. `_portal_leave()` yalnızca X'i portala sokup siler — Shilda ekranda hâlâ Noroi'nin 70 px yanında dururken Noroi satır 150'de birden `"Shilda öte yanda kaldı. Kapılar açılmadan ona ulaşamam."` der. Ne Shilda bir geçide girdi ne de aralarında bir kapı kapandı.
- **Düzeltme Önerisi:** `"apart"` varyantında ya `_portal_leave()` sonrası Shilda'yı açık çıkış kapısına doğru yürütüp uzaklaştır (`play_disappear()` / çıkış ışığında kayboluş) ve Noroi'nin satırını `"Shilda kapıdan çıkıp gitti. Aramızdaki mesafeyi ben seçtim."` ya da `"X'in ardındaki geçit kapandı; Shilda öte yanda kaldı."` olay örgüsüne uygun görsel/metin bağıyla senkronize et.

---

## P1 — Önemli Bulgular

### `D3a-07` · `[P1]` · `MANTIK` · Yırtık Fotoğrafın Tarihi (`1927` vs `1995`) ve Yazarı (`S.` vs `Noroi`) Çelişkisi
- **Konum:**
  - `scenes/rooms/awakening_balcony.tscn:51-53`
  - `data/dialogue/experiment_intake.json:6, 12-13`
  - `data/dialogue/core_memory_vault.json:11-13`
- **Mevcut Hatalı Metin:**
  > `scenes/rooms/awakening_balcony.tscn:51`:
  > `"Noroi|Yırtık bir fotoğraf: iki kişi, biri ben, ötekinin yüzü silinmiş."`
  > `"Noroi|Arkasında: “1927. Sayım bitmedi. Sesini kaybetmeyeceğim.” İmza tek harf: S."`
  >
  > `data/dialogue/experiment_intake.json:12-13`:
  > `{"s": "Noroi", "t": "Askıdaki paltonun iç cebinde saatimin kayışı ve yırtık fotoğrafın diğer parçası duruyor."}`
  > `{"s": "Noroi", "t": "Yırtık fotoğraftaki kayıp ses dışarıda yitirdiğim yakınıma aitti."}`
  >
  > `data/dialogue/core_memory_vault.json:11`:
  > `{"s": "Noroi", "t": "Fotoğrafın arkasında benim yazım var: «Sesini kaybetmeyeceğim.»"}`
- **Etki:** 1995'te gelen Denek 14 (Noroi), `awakening_balcony.tscn:51`'de **1927** tarihli ve **S.** imzalı bir fotoğrafta `"biri ben"` diye görünmektedir; üstelik aynı `"Sesini kaybetmeyeceğim."` notu Balkon'da **S.** imzalı, Hafıza Kasası'nda ise **Noroi'nin kendi el yazısı** olarak anlatılır.
- **Düzeltme Önerisi:** Balkon fotoğrafından `"1927"` ve `"İmza tek harf: S."` ifadelerini çıkarıp Noroi'nin 1995 fotoğrafıyla tutarlı kıl (ör. `"Arkasında tanıdık bir el yazısı: 'Sesini kaybetmeyeceğim.' Tarih silinmiş."`) ya da Balkon'daki fotoğrafı açıkça **S.'ye ait ayrı bir 1927 fotoğrafı** yapıp `"biri ben"` ifadesini kaldır.

---

### `D3a-08` · `[P1]` · `MANTIK` · İlk Kırmızı Çiçeğin Bulunma Yılı Çelişkisi (`1927` vs `1923`) — Aynı Oda İçinde
- **Konum:**
  - `scenes/rooms/awakening_s_room.tscn:83`
  - `scripts/world/s_room_shrine.gd:17`
  - `scenes/rooms/decay_vines.tscn:38`
- **Mevcut Hatalı Metin:**
  > `scenes/rooms/awakening_s_room.tscn:83` (`WallNooks1`):
  > `"Kayıt|Sera: “Pazartesi, 1927. S. ilk çiçeği buldu.”"`
  >
  > `scripts/world/s_room_shrine.gd:17` (aynı odadaki `SDiaryShelf`):
  > `"Bahar 1923. Seradaki çürüme benim notlarımda başladı. Sera kapatıldı; çiçeği ben buldum."`
  >
  > `scenes/rooms/decay_vines.tscn:38` (`SDiary2`):
  > `"Mart 1923. Seradaki ilk kırmızı çiçeği ben buldum."`
- **Etki:** Aynı odada (`awakening_s_room`) duvardaki not ilk çiçeği **1927**, hemen yanındaki raftaki S.'nin Defteri ve `SDiary2` ise **Mart/Bahar 1923** olarak verir (4 yıllık doğrudan kanon çelişkisi).
- **Düzeltme Önerisi:** `scenes/rooms/awakening_s_room.tscn:83` içindeki yılı `"Pazartesi, Mart 1923. S. ilk çiçeği buldu."` olarak düzelt.

---

### `D3a-09` · `[P1]` · `MANTIK` · Shilda İsim (`is_shilda_named`) ve `S. = Shilda` Kimlik İfşa Sırasının Birden Fazla Yerde Delinmesi
- **Konum:**
  - `scripts/autoload/curse_manager.gd:68, 70`
  - `scenes/rooms/library_page.tscn:15` (`SDiary3`, ODA 14)
  - `scenes/rooms/experiment_intake.tscn:30` (`SDiary4`, ODA 17)
  - `scripts/story/decay_flower_evidence.gd:27-34` & `scripts/story/shilda_garden_trust.gd:31-65` & `scripts/ui/cinematic_overlay.gd:40-41`
  - `scripts/story/story_beat.gd:249, 256` (`mirrors_unbroken`, ODA 23)
- **Mevcut Hatalı Metin:**
  > `scripts/autoload/curse_manager.gd:68, 70` (`is_shilda_named()` kontrolü YOK):
  > `curse_whisper.emit("Shilda'ya vurdum. Lanet bunu sevdi; o sevmedi.")`
  > `curse_whisper.emit("Yine vurdum. Shilda'nın güveni sarsılıyor; bahçede onunla konuşmalıyım.")`
  >
  > `scenes/rooms/library_page.tscn:15` (`SDiary3`, ODA 14 — `S. = Shilda` ifşası olan ODA 19'dan 5 oda önce!):
  > `DialogueManager.say(GameState.keeper_speaker_name(), "O raf kilitliydi. Anahtar bende kalmıştı; şimdi hatırlıyorum.")`
  >
  > `scenes/rooms/experiment_intake.tscn:30` (`SDiary4`, ODA 17 — ODA 19'dan 2 oda önce!):
  > `DialogueManager.say(GameState.keeper_speaker_name(), "Sayının yanlış olduğunu biliyordum. Susmayı o odada öğrendim.")`
  >
  > `scripts/ui/cinematic_overlay.gd:40-41` (`cs02_shilda_garden`, `_run_naming_scene()`'den hemen sonra):
  > `"Adım Shilda. Mühür beni sana saldırtıyor..."`
  > `"Ama her düştüğünde o kırmızı çiçeği bırakan da bendim."`
  >
  > `scripts/story/story_beat.gd:249, 256` (ODA 23 — CS02'den 13 oda sonra):
  > `DialogueManager.say("Noroi", "Bu çiçekleri kime bırakıyorsun, Shilda?")`
  > `DialogueManager.say("Noroi", "Cebimdeki çiçek senin elinden. Kabul kaydı bunu söylüyor.")`
- **Etki:**
  1. Oyuncu ODA 04 (`awakening_vigil`) veya ODA 09 (`decay_shilda_wall`)'da Shilda'ya vurursa adını öğrenmeden ekranda `"Shilda'ya vurdum"` ve henüz görmediği `"bahçede"` ifadesi çıkar.
  2. `SDiary3` (ODA 14) ve `SDiary4` (ODA 17) okunurken Shilda `"Anahtar bende kalmıştı"`, `"Susmayı o odada öğrendim"` diyerek S. olduğunu açıkça söyler; bu yüzden ODA 19'daki (`experiment_authority.tscn:12`) büyük `"S. … 1927'de kapatma talebini yazan sendin."` sürprizi önceden bozulur.
  3. `decay_garden`'da (ODA 10) oyuncu çiçeğe veya Shilda'ya dokununca önce `_run_naming_scene()` oynayıp adını söyler (`"Shilda."`), ardından hemen `cs02_shilda_garden` tekrar `"Adım Shilda."` der; üstelik CS02'de kırmızı çiçeği bırakanın Shilda olduğu açıklanmasına rağmen ODA 23 (`mirrors_unbroken`)'te Noroi çiçeği hâlâ yeni çözülmüş bir sır gibi sorar.
- **Düzeltme Önerisi:**
  1. `curse_manager.gd:68,70` içinde `GameState.is_shilda_named()` kontrolü ekle (isim yoksa `"Ona vurdum. Lanet bunu sevdi; o sevmedi."` / `"Yine vurdum. Aramızdaki bağ sarsılıyor."`).
  2. `SDiary3` ve `SDiary4` içindeki Shilda tepkilerini `shilda_past_discovered` öncesi belirsiz bırak (ör. `"O kilitli rafı hatırlıyorum... ama anahtar kimdeydi, bulanık."` / `"O yanlış sayıyı biri saklamıştı. Adını hatırlamıyorum."`).
  3. `cs02_shilda_garden` ilk satırını `"Adım Shilda."` tekrarı yerine `"Mühür beni sana saldırtıyor — elimde değil..."` yap; `decay_flower_evidence.gd:27-30`'da çiçeğe dokununca pat diye `_run_naming_scene()` başlatma (`GameState.keeper_speaker_name()` kullan).

---

### `D3a-10` · `[P1]` · `HAYALET-ODA` · Çatlak Duvarın Haritada Olmayan `Çürüme ↔ Uyanış` Kısayolu Çizmesi (`shortcut_decay_crypt`) ve Emekli Nook Tabloları
- **Konum:**
  - `scenes/rooms/decay_shilda_wall.tscn:35`
  - `scripts/world/cracked_wall.gd:9, 72`
  - `scripts/ui/journal_map.gd:24-27`
  - `scripts/world/nook_record.gd:5-11`
  - `scripts/world/room_transition.gd:22-31, 295`
- **Mevcut Hatalı Metin / Kod:**
  > `scenes/rooms/decay_shilda_wall.tscn:35`: `shortcut_flag = &"shortcut_decay_crypt"`
  > `scripts/ui/journal_map.gd:24-26`: `"shortcut_decay_crypt": ["decay", "awakening"],`
  > `scripts/world/nook_record.gd:5-11`:
  > `const ROOM_NOOKS := { "awakening_balcony": "balcony", "awakening_crypt": "crypt", "decay_catacombs": "catacombs", "decay_cistern": "cistern", "library_hall": "hall", "library_forbidden_wing": "forbidden", "experiment_cells": "cells", "experiment_observation": "observation" }`
  > `const TOTAL := 8`
  > `scripts/world/room_transition.gd:295`: `var title := String(ROOM_TITLES[NOOK_ROOMS[id]])`
- **Etki:**
  1. `decay_shilda_wall` artık emekli `awakening_crypt` kısayoluna değil, doğrudan ana yoldaki `decay_garden`'a açılır. Ancak duvar yıkılınca `shortcut_decay_crypt` bayrağı yazılır ve Harita'da **gerçekte var olmayan `Çürüme Bahçesi ↔ Uyanış Odası` altın kısayol çizgisi** belirir.
  2. `nook_record.gd` ve `room_transition.gd:22-31` içindeki 8 nook'tan 4'ü emekli odalardadır (`awakening_crypt`, `decay_catacombs`, `decay_cistern`, `experiment_observation`). Üstelik `room_transition.gd:295`, `ROOM_TITLES` içinde olmayan emekli anahtara `[]` ile eriştiği için `required_nooks > 0` kullanıldığında çalışma zamanı hatası üretir.
- **Düzeltme Önerisi:** `decay_shilda_wall.tscn:35` ve `journal_map.gd:25`'teki `shortcut_decay_crypt` bağını kaldır; `nook_record.gd` ve `room_transition.gd` listelerini aktif odalarla sınırla (ve `ROOM_TITLES.get(...)` güvenli okuma kullan).

---

### `D3a-11` · `[P1]` · `MANTIK` · Saatler Odası Fiziksel Saat Çelişkisi (`03:14` → `6`) ve Cevabı Doğrudan Veren Bulmaca Panelleri
- **Konum:**
  - `data/dialogue/library_clockroom.json:6, 9, 15`
  - `scenes/rooms/library_clockroom.tscn:33, 48`
  - `scripts/story/page_order_puzzle.gd:28, 85-93`
  - `scenes/rooms/experiment_authority.tscn:12, 136`
- **Mevcut Hatalı Metin:**
  > `data/dialogue/library_clockroom.json:6`:
  > `{"s": "Noroi", "t": "Cebimdeki saat burada 03:14'e kilitli — ibresi altıda duruyor."}`
  >
  > `scripts/story/page_order_puzzle.gd:28`:
  > `panel.add_label("Önce deney, sonra kapı, sonda mühür. Kartları böyle diz.", UiTheme.HINT)`
  >
  > `scenes/rooms/experiment_authority.tscn:136`:
  > `intro_line = "Yetki mührü üç hane istiyor — masadaki dosya özeti: 4-1-8."`
- **Etki:**
  1. Analog saatte **03:14**'te akrep 3'te, yelkovan ~3'tedir; 6 (30) ibresi mantıksızdır (üstelik `library_clockroom.json:15` tüm cevabı `"1927 için üç, 1995 için dokuz, 03:14 için altı"` diyerek verir).
  2. `page_order_puzzle.gd:28`, sıralama bulmacasının üst başlığında tam çözümü söyler; kartlar zaten `"Kayıt I"`, `"Kayıt II"`, `"Kayıt III"` diye numaralıdır — bulmaca işlevsiz kalır.
  3. `experiment_authority.tscn:136`, kilidin kendi giriş repliğinde `"4-1-8"` şifresini yazar; `puzzle_manager.gd:501` ise `"Mührün üç hanesi başka odalardaki kayıtlarda."` diyerek oyuncuyu başka odalara aramaya yönlendirir.
- **Düzeltme Önerisi:**
  1. `library_clockroom` için 3. kadranı `03:14` cep saatinin gerçek göstergesiyle tutarlı yap (örn. `"Saniye ibresi altıda donmuş"` veya 3. saat için `"06:00 — nöbet değişimi"` etiketi).
  2. `page_order_puzzle.gd:28` yönergesini `"Kayıtları olayların gerçekleştiği sıraya diz."` yap ve kartlardan `Kayıt I/II/III` numaralarını kaldır.
  3. `experiment_authority.tscn:136` `intro_line` metninden `"4-1-8"` cevabını kaldır (`"Yetki mührü üç hane istiyor: Hücre A, Hücre B ve Kabul kaydı."`).

---

### `D3a-12` · `[P1]` · `KARMAŞIKLIK` · `campaign_objectives.gd` Hedef Metinleri ve Kapı Başlıklarının Gerçek Odalarla Uyuşmaması
- **Konum:**
  - `scenes/rooms/awakening_balcony.tscn:23` vs `scripts/autoload/room_manager.gd:62`
  - `scripts/story/campaign_objectives.gd:23, 25, 28, 29, 30`
  - `scenes/rooms/experiment_circuit.tscn:119` & `scripts/autoload/puzzle_manager.gd:506, 508` vs `scripts/world/echo_switch.gd:82`
- **Mevcut Hatalı Metin:**
  > `scenes/rooms/awakening_balcony.tscn:23`: `{"x": 920.0, "to": "awakening_passage", ..., "title": "Ses Geçidi"}` (HUD başlığı: `"ODA 03 · Kırık Geçit"`).
  > `scripts/story/campaign_objectives.gd:23` (`library_hall`): `"Arşivciyi dinle, Kayıt A'yı oku; rafların sırası orada."` (Odada ayrı bir `"Kayıt A"` nesnesi yok; sırayı doğrudan Arşivci söyler).
  > `scripts/story/campaign_objectives.gd:25` (`library_clockroom`): `"Saatleri ve cep saatini dinle; kadran bir sıra bekliyor."` (Odada ayrı bir cep saati etkileşimi yok).
  > `scripts/story/campaign_objectives.gd:28` (`experiment_cells`): `"Hücre kayıtlarını oku; kapılar bir ağırlık bekliyor."` (Odada tek hücre, tek kapı ve tek dosya var).
  > `scripts/story/campaign_objectives.gd:29` (`experiment_intake`): `"Kabul kaydını oku; terazinin iki kefesini dengele."` (Odada tek plaka `StonePlate` ve tek taş `ScaleStone` var).
  > `scripts/story/campaign_objectives.gd:30` (`experiment_circuit`): `"Bir anahtarı yankın tutsun, ötekini sen aç."` — buna karşın `experiment_circuit.tscn:119` ve `puzzle_manager.gd:506,508` `"kristale koş"` der, gerçek düğüm etiketi ise `echo_switch.gd:82`'de `"Yankı Kolu"`dur!
- **Etki:** Oyuncu HUD hedefinde geçen ama odada bulunmayan nesneleri ("Kayıt A", "cep saati", "iki kefe", çoğul "kapılar", "anahtar" / "kristal") arayıp gereksiz kafa karışıklığı yaşar; `"Ses Geçidi"` kapısından geçince `"Kırık Geçit"` odasına düşer.
- **Düzeltme Önerisi:**
  - `awakening_balcony.tscn:23` kapı başlığını `"Kırık Geçit"` yap.
  - `campaign_objectives.gd` satırlarını gerçek oda nesneleriyle hizala: `library_hall` → `"Arşivciyi dinle; rafların sırası onun sözünde."`, `library_clockroom` → `"İki duvar saatine bak; kadranlar üç saat bekliyor."`, `experiment_cells` → `"Hücre kapısını bedeninle aç; Denek 14 dosyasını oku."`, `experiment_intake` → `"Kabul kaydını oku; terazinin kefesini taşla dengele."`, `experiment_circuit` → `"Yankın plakayı tutsun, sen Yankı Kolu'nu çek."` (ve `experiment_circuit.tscn:119` + `puzzle_manager.gd:506,508` içindeki `"kristale koş"` ifadelerini `"Yankı Kolu'na koş"` yap).

---

### `D3a-13` · `[P1]` · `KARMAŞIKLIK` · Kanon Kuralına (`Shilda'ya "Gölge" denmez`) Aykırı 7+ Aktif Metin ve "Gölge" Kelimesinin 4 Farklı Kavramda Kullanımı
- **Konum:**
  - `scripts/ui/journal_ui.gd:434-440`
  - `scripts/keeper/keeper_controller.gd:866`
  - `scenes/rooms/decay_greenhouse.tscn:55, 75` & `data/dialogue/decay_greenhouse.json:7`
  - `scenes/rooms/decay_shilda_wall.tscn:20` & `scripts/world/cracked_wall.gd:88`
  - `scripts/world/corpse.gd:556-557`
  - `scripts/world/echo_altar.gd:240`
- **Mevcut Hatalı Metin:**
  > `scripts/ui/journal_ui.gd:435-440`:
  > `.replace("Shilda'yı", "gölgeyi").replace("Shilda'nın", "gölgenin").replace("Shilda'ya", "gölgeye").replace("Shilda ile", "gölge ile").replace("Shilda", "Gölge")`
  >
  > `scripts/keeper/keeper_controller.gd:866`: `"Nöbet odasında bir gölge yolu gösterdi ve gitti. Adını söylemedi."`
  > `scenes/rooms/decay_greenhouse.tscn:55, 75`: `"Serada kara bir gölge üç saksıdan birinin başında diz çöküyor."` / `"Gölge tam bu saksının başında diz çöktü."`
  > `scenes/rooms/decay_shilda_wall.tscn:20`: `"Koridor kapalı. Çatlak duvarı gölgenin darbesiyle yıkmalıyım."`
  > `scripts/world/cracked_wall.gd:88`: `"Kılıcım taşı çizmiyor. Bunu gölgenin hücumu yıkar; son anda kenara çekilmeliyim."`
  > `scripts/world/corpse.gd:556-557`: `"Gölgenin pençesi vurdu ama eli titriyordu."` / `"Gölge fısıldadı: Uyu ve unut."`
  > `scripts/world/echo_altar.gd:240`: `"8 sn hareketin kaydediliyor — süre bitince gölgen tekrarlar."`
- **Etki:** `campaign_objectives.gd:5,71` kuralı (`Shilda'ya "Gölge" denmez; "Gölge" değil, siluet`) açıkça ihlal edilmektedir. Oyunda "Gölge" aynı anda (1) düşman yaratıklar (`core_defense.gd:16`), (2) Shilda, (3) oyuncunun yankı ikizi (`echo_altar.gd:240`), (4) Nöbet Odası'nın yürüyen izleri (`puzzle_manager.gd:321`) için kullanıldığı için oyuncu kimin kim olduğunu karıştırır.
- **Düzeltme Önerisi:** İsim öncesi Shilda için tüm dosyalarda standart **`siluet`** (başta büyük harfle `Siluet`) kullan (`journal_ui.gd:435-440` dahil); oyuncunun yankı ikizi için `echo_altar.gd:240`'da **`yankın tekrarlar`** de; `"gölge"` yalnız düşman gölgeler ve `Gölge Atılması` yeteneği için kalsın.

---

### `D3a-14` · `[P1]` · `AKIŞ` · Aktif `data/dialogue/*.json` Setlerinin %58'inin Yetim (Çağrılmayan) Olması ve 5 Emekli JSON Dosyasının Diskte Kalması
- **Konum:**
  - Tamamı yetim 8 aktif oda JSON dosyası: `data/dialogue/awakening_balcony.json` (`balcony_rail`), `core_bloom_garden.json` (`bloom_facing`), `core_memory_vault.json` (`vault_dust`), `core_threshold.json` (`threshold_stone`), `decay_vines.json` (`vine_hold`), `experiment_cells.json` (`cells_glimpse`), `library_forbidden_wing.json` (`forbidden_shelf`), `mirrors_shrine.json` (`shrine_bowl`).
  - Kısmen yetim setler: `awakening_vigil.json::vigil_log`, `decay_greenhouse.json::{greenhouse_roots, greenhouse_glass}`, `experiment_intake.json::{intake_ledger, intake_slip}`, `library_clockroom.json::{clock_pendulum, clock_photo}`, `mirrors_1927.json::night_pen`, `mirrors_gallery.json::{reflections, gallery_cracks}`.
  - Emekli oda JSON dosyaları: `data/dialogue/{core_ascent, decay_cistern, experiment_observation, library_reading_cell, library_upper_stacks}.json`.
- **Mevcut Durum:** 16 aktif oda JSON dosyasındaki 31 diyalog setinin **18'i hiçbir aktif `.tscn` veya `.gd` dosyasından çağrılmamaktadır**. Özellikle `data/dialogue/core_memory_vault.json:8-13` (`vault_dust`) içindeki Shilda'nın `"Altı yıl Kurucu'nun yanında çalıştım."` (1921→1927) ve Noroi'nin `"Fotoğrafın arkasında benim yazım var: «Sesini kaybetmeyeceğim.»"` satırları oyunda hiç görülememektedir. Ayrıca `data/dialogue/experiment_cells.json:5` (`"Üç hücre, üç kayıt"`) tek hücreli güncel odayla çelişen eski içerik taşımaktadır.
- **Düzeltme Önerisi:** Kritik lore taşıyan `core_memory_vault.json::vault_dust` ve `mirrors_gallery.json::reflections` gibi setleri sahnelere bağla (ya da içeriklerini aktif düğümlere taşı); kullanılmayan yetim setleri ve 5 emekli oda JSON dosyasını arşivle/temizle.

---

### `D3a-15` · `[P1]` · `MANTIK` · ODA 01'deki `S.'nin Odası` Kapısının Erken Meta-Bilgi Spoilerı Vermesi ("Ayna Tapınağı'ndan Gölge Atılması")
- **Konum:**
  - `scripts/main.gd:57, 139-140`
  - `scripts/world/room_transition.gd:393-394`
- **Mevcut Hatalı Metin / Kod:**
  > `scripts/main.gd:57, 140`:
  > `"awakening": [{"x": 980.0, "to": "awakening_s_room", "title": "S.'nin Odası", "ability": "ability_shadow_dash"}]`
  > `return GameState.is_shilda_named() or GameState.has_ability(&"ability_shadow_dash") or GameState.get_s_diary_count() > 0`
  >
  > `scripts/world/room_transition.gd:394`:
  > `msg = "Ardında kırmızı perde var; Ayna Tapınağı'ndan Gölge Atılması'nı alınca dönerim."`
- **Etki:** Oyuncu ODA 04'te (`awakening_vigil`) `S.'nin Günlüğü I`'i okuduğu anda `awakening` (ODA 01) içindeki `S.'nin Odası` kapısı görünür olur. Oyuncu Uyanış'a dönüp kapıya dokunduğunda, daha 25. odaya (Ayna Tapınağı) ve Gölge Atılması yeteneğine 21 oda varken Noroi ikisinin de adını ve tam yerini biliyormuş gibi konuşur.
- **Düzeltme Önerisi:** `room_transition.gd:394` mesajını bölge/yetenek adı vermeyen organik bir cümleyle değiştir (ör. `"Ardında yoğun bir kırmızı perde var; içinden süzülecek bir güç olmadan geçemem."`).

---

### `D3a-16` · `[P1]` · `MANTIK` · `S.'nin Günlüğü` (`s_diary_1..5`) Göçte Çift Sayım Hatası ve `S.'nin Defteri` Okununca Mantık Çelişkisi
- **Konum:**
  - `scripts/autoload/game_state.gd:481-507`
  - `scripts/world/s_room_shrine.gd:30, 74-99`
- **Mevcut Hatalı Metin / Kod:**
  > `scripts/autoload/game_state.gd:18, 490-492`:
  > `const S_DIARY_LEGACY_PUZZLES := ["memory_uyanis", "memory_decay", "memory_kutuphane", "memory_deney", "memory_aynalar"]`
  >
  > `scenes/rooms/awakening_vigil.tscn:11`: `GameState.mark_s_diary_read("s_diary_1")`
  >
  > `scripts/world/s_room_shrine.gd:30, 78-98`:
  > `for page in PAGES: DialogueManager.say("S.'nin Defteri", String(page))`
  > `const BEFORE_END := [["Shilda", "Bu defteri bitirmeden Çekirdek'e gitmeyelim."], ...]`
- **Etki:**
  1. Eski kayıtta `memory_uyanis` çözülü ise göç `s_diary_pages` içine `"memory_uyanis"` yazar; oyuncu `SDiary1`'e tekrar dokununca `"s_diary_1"` de eklenir ve tek günlük **2/5** sayılır (`get_s_diary_count()` dizi boyutunu sayar).
  2. `s_room_shrine.gd` (`S.'nin Odası`) 5 sayfanın tamamını tek etkileşimde okutur, fakat hemen ardından Shilda `"Bu defteri bitirmeden Çekirdek'e gitmeyelim."` der (defter az önce bitmiştir!). Ayrıca `s_room_shrine.gd` hiç `mark_s_diary_read` çağırmadığı için oyuncu 5 sayfanın tamamını bu odada okumuş olsa bile Harita `"S.'nin Günlüğü 0/5"` gösterebilir.
- **Düzeltme Önerisi:**
  1. `game_state.gd:490-492` göçünde `"memory_uyanis"` → `"s_diary_1"` ... `"memory_aynalar"` → `"s_diary_5"` kanonik kimliklerine eşle.
  2. `s_room_shrine.gd:30` metnini `"Artık defterin tamamını biliyorsun. Çekirdek'e gidelim."` olarak güncelle.

---

### `D3a-17` · `[P1]` · `MANTIK` · Shilda'ya 3. Vuruşta "İkinci Kez Değdi" Yazması + `SDiary2` Odasında Görünmeyen Shilda'nın Konuşması
- **Konum:**
  - `scripts/keeper/keeper_controller.gd:966, 978, 1320-1322`
  - `scenes/rooms/decay_vines.tscn:38` vs `scripts/keeper/keeper_controller.gd:42-66`
- **Mevcut Hatalı Metin:**
  > `scripts/keeper/keeper_controller.gd:1320-1322` (hem `_strikes == 2` hem `_strikes >= 3` için çağrılır):
  > `DialogueManager.say("Noroi", "Kılıcım ona ikinci kez değdi. Bana duyduğu güven kırıldı.")`
  > `DialogueManager.say("Noroi", "Kılıcım ona ikinci kez değdi. Aramızdaki güven artık kurulamayacak kadar zedelendi.")`
  >
  > `scenes/rooms/decay_vines.tscn:38` (`SDiary2Script`):
  > `DialogueManager.say(GameState.keeper_speaker_name(), "Bu el yazısı… bir yerden tanıyorum. Nereden, hatırlamıyorum.")`
- **Etki:**
  1. Shilda'ya **3. kez** vurulduğunda `_warn_trust_lost` yeniden çağrılır ve Noroi `"Kılıcım ona ikinci kez değdi."` der. Ayrıca `"kurulamayacak kadar zedelendi"` ifadesi, `keeper_controller.gd:706-717`'deki tek etkileşimlik barışma/onarım mekaniğiyle çelişir.
  2. `decay_vines` odası `ROOM_PRESENCE` içinde olmadığı için Shilda odada tamamen görünmezdir (`hidden`), fakat `SDiary2` okununca odada varmış gibi konuşur (`library_page` ve `experiment_cells`'teki `Subject14Record` da benzer biçimde Shilda `hidden` iken konuşur).
- **Düzeltme Önerisi:** `_warn_trust_lost` içine vuruş sayısını parametre geçir (3. vuruşta `"Kılıcım ona bir kez daha değdi. Geri çekildi; özür dilemeden yaklaşmayacak."`); Shilda'nın `hidden` olduğu odalarda konuşması gerekiyorsa `DialogueManager.whisper(...)` kullan veya `ROOM_PRESENCE`'a `"silhouette"` olarak ekle.

---

### `D3a-18` · `[P1]` · `HAYALET-ODA` · `puzzle_manager.gd` ve `campaign_objectives.gd` İçindeki Bayat / Emekli İpucu ve Hedef Sabitleri
- **Konum:**
  - `scripts/autoload/puzzle_manager.gd:525-539, 545-559`
  - `scripts/story/campaign_objectives.gd:50, 77, 82`
- **Mevcut Hatalı Metin:**
  > `scripts/autoload/puzzle_manager.gd:526-538`:
  > `&"memory_kutuphane": { "goal": "Saat odasında kırık bir anı dağınık duruyor.", "explicit": "Eylül 1924, Şubat 1925, Haziran 1925 sırasıyla dokun." }`
  > `&"memory_deney": { "goal": "Devre odasında kırık bir anı dağınık duruyor.", "explicit": "Ocak, Ağustos, Aralık 1926 sırasıyla dokun." }`
  > `&"memory_aynalar": { "goal": "Aynalı odada kırık bir anı dağınık duruyor.", "explicit": "Mart, Mayıs, Haziran 1927 sırasıyla dokun." }`
  >
  > `scripts/autoload/puzzle_manager.gd:546-559`:
  > `&"experiment_cell_a": { "goal": "A hücresinin kapısı kapalı...", "explicit": "İlk dikene iki kez dokun..." }`
  > `&"experiment_cell_b": ...` / `&"experiment_cell_c": ...`
  >
  > `scripts/story/campaign_objectives.gd:50, 82`:
  > `const CRYPT_DIGITS_DONE := "Mahzenin anısı seninle; geçide geri dön."`
- **Etki:** `memory_kutuphane/deney/aynalar` artık 3 parçalı sıralama değil, sırasıyla `library_page`, `experiment_intake` ve `mirrors_gallery` odalarındaki tek dokunuşluk `SDiary3/4/5` günlükleridir. `experiment_cells` tek hücreye indirilmiştir (`experiment_cell_a` aktif ipucu hâlâ `"A hücresinin kapısı kapalı... İlk dikene iki kez dokun"` der). `CRYPT_DIGITS_DONE` emekli mahzen metni `all_objective_texts()` çıktısında hâlâ yer alır.
- **Düzeltme Önerisi:** `experiment_cell_a` ipucunu tek hücreye göre sadeleştir (`"Hücre kapısı kapalı; içeride Denek 14 dosyası var."` / `"Dikene iki kez dokun; bedenin plakada kalınca hücre açılır."`), kullanılmayan `experiment_cell_b/c` ve bayat `memory_*` ipuçlarını güncel `SDiary` konumlarına uyarla, `CRYPT_DIGITS_DONE` sabitini `all_objective_texts()` içinden çıkar.

---

## P2 — Orta / Cila, AI-Slop & Terminoloji Bulguları

### `D3a-19` · `[P2]` · `AI-SLOP` · Diyaloglarda Tekrarlı "Duyusal Detay + Aforizma" Şablonu ve Aşırı Tekrarlanan Klişeler
- **Konum:**
  - `"buz gibi"` / soğukluk şablonu: `data/dialogue/awakening_balcony.json:5`, `core_memory_vault.json:6`, `library_clockroom.json:18`, `core_threshold.json:5`, `decay_garden.json:10`, `mirrors_gallery.json:21`
  - Zorlama fiziksel/duyusal detay & aforizma: `data/dialogue/mirrors_shrine.json:10`, `mirrors_gallery.json:6, 28`, `awakening_vigil.json:17`, `library_forbidden_wing.json:6`, `decay_garden.json:8`
  - `"Oda hatırlıyor / sen unuttun"` aşırı tekrarı: `scripts/main.gd:261, 270, 271, 273`, `scripts/autoload/echo_manager.gd:50, 191`, `scripts/world/corpse.gd:564`, `scripts/ui/journal_ui.gd:483, 498`, `scripts/keeper/keeper_controller.gd:1052`, `scripts/ui/title_screen.gd:158, 371`
- **Mevcut Hatalı Metin Örnekleri:**
  > `data/dialogue/mirrors_shrine.json:10`: `"Buradayım. Fitilin isi parmaklarıma bulaştı, ama bildiğim kadarını anlatırım."` (Aynada yansıması olmayan, mühre bağlı yarı-bedensiz varlık için zorlama duyusal dolgu).
  > `data/dialogue/mirrors_gallery.json:28`: `"Çentiği tırnağımla atarım; cam ince ince gıcırdar, sayı eksik kalmaz."`
  > `data/dialogue/awakening_balcony.json:5`: `"Korkuluk buz gibi; parmaklarımın altında pas tozu ufalanıyor."`
  > `data/dialogue/core_memory_vault.json:6`: `"Küçük olan benim. Demir o gün de buz gibiydi, avucum yapışmıştı."`
  > `data/dialogue/decay_garden.json:8, 10`: `"Çiçekler için. Yalnızlık sonradan geldi."` / `"Uğruyorum; taşın soğuğu bana hâlâ nerede durduğumu söylüyor."`
  > `data/dialogue/library_forbidden_wing.json:6`: `"Yasak olan kitap değildi, kimin okuduğuydu."`
- **Etki:** Birçok diyalog seti aynı mekanik ritmi (Noroi kısa gözlem → Shilda soğukluk/mürekkep/nem/is detayı + kısa aforizma) izlediği için yapay ve şablon kokusu veriyor; oyunun ana mottosu (`"Sen unuttun, oda hatırlıyor"`) 10+ noktada neredeyse aynı kelimelerle tekrarlanarak ağırlığını kaybediyor.
- **Düzeltme Önerisi:** Aktif kullanılan diyalog setlerinde zorlama duyusal eklemeleri (`"fitilin isi parmaklarıma bulaştı"`, `"taşın soğuğu bana hâlâ..."`, `"buz gibi"` tekrarları) buda; `"Oda hatırlıyor"` mottosunu yalnızca 3–4 kilit anla (başlık ekranı, ilk uyanış, ilk ölüm yankısı, final) sınırla.

---

### `D3a-20` · `[P2]` · `KARMAŞIKLIK` · Anı/Yankı Terminolojisinin 6 Parçaya Bölünmesi, `Siluet/Silüet` ve `Kurucu/Müdür` İkiliği
- **Konum:**
  - `scripts/world/echo_interactable.gd:26`, `scripts/world/echo_point.gd:27`, `scripts/ui/hud_controller.gd:1914` (`"Ses İzi"`)
  - `scripts/autoload/echo_manager.gd:16, 31, 46` & `scripts/story/library_witness_room.gd:12` (`"Yankı"`)
  - `scripts/world/lore_point.gd:112, 132, 137` (`"Anı Kaydı"`, `"Anı İzi"`, `"Eski Kayıt"`)
  - `scripts/world/code_seal_base.gd:95` (`"Yankıdaki sayı buydu: %s."` — yazılı dosyadan öğrenilen `418` için de söyleniyor!)
  - `scripts/story/campaign_objectives.gd:17` (`"Siluetle"`) vs `38` (`"Silüetin"`) & `scripts/ui/journal_ui.gd:36` (`"Silüet İzi"`)
  - `scripts/story/story_beat.gd:86, 224` (`"Kurucu"`) vs `scripts/world/s_room_shrine.gd:19` & `scenes/rooms/experiment_intake.tscn:30` (`"Müdür"` / `"müdür"`)
- **Mevcut Hatalı Metin:**
  > `scripts/world/code_seal_base.gd:95`: `DialogueManager.say("Noroi", "Yankıdaki sayı buydu: %s." % _spaced(entered))`
  > `scripts/story/campaign_objectives.gd:17, 38`: `"Siluetle konuş..."` vs `"Silüetin adımlarını takip et..."`
  > `scripts/world/s_room_shrine.gd:19`: `"1926. Gözlem kayıtlarında yanlış bir sayı buldum. Müdür onu kilit altına aldı."`
- **Etki:** Etkileşim etiketi `"Ses İzi"` iken konuşmacı `"Yankı"`, başka bir yerde `"Anı Kaydı"` / `"Anı İzi"` / `"Eski Kayıt"` oluyor; Yetki Masası'ndaki yazılı dosya koduna (`418`) `"Yankıdaki sayı buydu"` deniyor; `"Müdür"` ile `"Kurucu"`nun aynı kişi olup olmadığı açık değil; TDK yazımı (`silüet`) ile `siluet` karışık kullanılıyor.
- **Düzeltme Önerisi:** Tek bir sözlük belirle: (a) ses/geçmiş anı düğümleri için hep **`Yankı`** (veya hep **`Ses İzi`**), yazılı belgeler için **`Kayıt`**; (b) `code_seal_base.gd:95` metnini `"Kayıttaki sayı buydu: %s."` yap veya `learned_line` export et; (c) tüm metinlerde TDK **`silüet`** yazımını birleştir; (d) `s_room_shrine.gd:19` ve `SDiary4` içinde `"Müdür"` yerine `"Kurucu"` (veya `"Tesis müdürü — Kurucu"`) kullan.

---

### `D3a-21` · `[P2]` · `AKIŞ` · Koşulsuz `{deaths}` / Mühür Parçası Varsayan Diyalog Satırları
- **Konum:**
  - `data/dialogue/mirrors_gallery.json:24`
  - `data/dialogue/core_threshold.json:13`
- **Mevcut Hatalı Metin:**
  > `data/dialogue/mirrors_gallery.json:24`: `{"s": "Noroi", "t": "Camlara çentik atılmış. Saydım: {deaths}."}`
  > `data/dialogue/core_threshold.json:13`: `{"s": "Noroi", "t": "İki mühür parçası da bizde. Deneyeceğiz."}`
- **Etki:** `mirrors_gallery.json:24` `deaths == 0` kenar durumunda (test/hızlı atlama/eski kayıt) `"Saydım: 0."` üretir (oysa `story_beat.gd:377` bunu `if n <= 0` ile korumuştur). `core_threshold.json:13` yetim olsa da ileride bağlanırsa iki mühür parçasını doğrulamadan var sayar.
- **Düzeltme Önerisi:** `mirrors_gallery.json:24` için `when: {"min_deaths": 1}` varyantı ve `0` için yedek satır ekle; `core_threshold.json:13` yeniden bağlanacaksa mühür parçası bayraklarını kontrol et.

---

### `D3a-22` · `[P2]` · `AKIŞ` · `core_seal_chamber` Otomatik Tetiklenme Hedef Uyuşmazlığı ve `page_order_puzzle.gd` Önkoşul Mesajı
- **Konum:**
  - `scripts/story/campaign_objectives.gd:40` vs `scenes/rooms/core_seal_chamber.tscn:38-55`
  - `scripts/story/page_order_puzzle.gd:62-64`
- **Mevcut Hatalı Metin:**
  > `scripts/story/campaign_objectives.gd:40`: `"core_seal_chamber": "Üç bağı Ruh Kesimi'yle kes, sonra kayda dokun.",`
  > `scripts/story/page_order_puzzle.gd:62-64`:
  > `if not (PuzzleManager.is_solved(&"library_clockroom") or PuzzleManager.is_solved(&"library_witnesses")):`
  > `    DialogueManager.say("Noroi", "Önce kadranları doğru saate getirmeliyim.")`
- **Etki:** `core_seal_chamber`'da 3. bağ kesilince `AutoSealBeatScript` kaydı otomatik oynatır, oyuncunun ayrıca dokunmasına gerek kalmaz. `page_order_puzzle.gd:62-64`'te koşul `library_witnesses`'ı da kabul ederken hata mesajı yalnız kadranlardan söz eder.
- **Düzeltme Önerisi:** `campaign_objectives.gd:40` metnini `"Mührün üç bağını Ruh Kesimi'yle sırayla kes."` yap; `page_order_puzzle.gd:62` koşulunu yalnızca `library_clockroom` (veya mesajı iki odayı kapsayacak biçimde) hizala.

---

### `D3a-23` · `[P2]` · `AI-SLOP` · `mirrors_unbroken` Yüzleşmesinde Soyut Ping-Pong ve Shilda'nın Kendisine "Gölge" Demesi
- **Konum:** `scripts/story/story_beat.gd:252-257`
- **Mevcut Hatalı Metin:**
  > `DialogueManager.say("Shilda", "Bekleyen ben değilim. Hatırlayan biri olmalı, o kadar.")`
  > `DialogueManager.say("Noroi", "Hatırlamakla saklamak aynı şey değil.")`
  > ...
  > `DialogueManager.say("Shilda", "Evet. Bir gölgeden ancak bu gelirdi: tek bir çiçek.")`
- **Etki:** İlk iki satır duygu taşımayan soyut felsefi karşılıklı atışma hissi verir; satır 257'de ise Shilda (`experiment_observation.json:15`'te bile `"Bana Gölge diyen sensin"` diyen karakter) kendisine `"Bir gölgeden ancak bu gelirdi"` der.
- **Düzeltme Önerisi:** Satır 257'yi `"Evet. Elimden ancak bu geliyordu: tek bir çiçek."` yap; 252–253'ü somutlaştır (`"Birinin burada kalanları hatırlaması gerekiyordu."` / `"Benden saklayarak değil, Shilda."`).

---

### `D3a-24` · `[P2]` · `DEBUG` · `story_beat.gd` İçindeki Ölü Eski Diyalog Blokları ve `soul_manager.gd` Bayat Yorumu
- **Konum:**
  - `scripts/story/story_beat.gd:80-100, 144-197, 218-240`
  - `scripts/autoload/soul_manager.gd:96`
- **Mevcut Hatalı Metin / Kod:**
  > `scripts/story/story_beat.gd:168`: `DialogueManager.say("Shilda", "İleride bir devre yankını bekliyor. Bir ucunu o tutar.")` (Artık `experiment_cells` sonrası arada `experiment_intake` var; ayrıca sahne `Subject14Script` kullanıyor, `story_beat.gd` çağrılmıyor).
  > `scripts/autoload/soul_manager.gd:96`: `## HUD: "Ruhlar 1/2 (3/9)" — oda ve toplam.` (Güncel toplam 7 ruhtur).
- **Etki:** Aktif odalar inline `SubResource` / `lore_point` betiklerine geçtikten sonra `story_beat.gd`'deki eski metinler ölü kod olarak kalmış; ileride bakım veya arama sırasında yanlış kaynak olma riski taşır.
- **Düzeltme Önerisi:** `story_beat.gd`'de artık hiçbir aktif sahne tarafından çağrılmayan `_library_hall`, `_cell_record`, `_experiment_authority` bloklarını temizle (veya eski kayıt uyumluluğu gerekmiyorsa kaldır); `soul_manager.gd:96` yorumunu `(3/7)` olarak güncelle.

---

## Temiz / Doğrulanan Kontroller (Sorun Bulunmayan Alanlar)
- **7 İsteğe Bağlı Ruh Uyumu (`SoulManager`):** `SOULS` tablosunda tam **7 ruh** vardır (`library_hall`: 2, `experiment_quarantine`: 3, `experiment_authority`: 2). `HUD`, `JournalUI` ve `FinalSequence._souls_verdict()` dinamik `SoulManager.total_count()` / `all_collected()` kullandığından oyuncu ekranında sayı tutarsızlığı yoktur.
- **`s_diary_1..5` Fiziksel Toplanabilirlik & Sıra:** 5 günlük sayfasının tamamı 31 aktif oda içinde kronolojik ana yol sırasıyla mevcuttur: `SDiary1` (`awakening_vigil`, ODA 04) → `SDiary2` (`decay_vines`, ODA 06) → `SDiary3` (`library_page`, ODA 14) → `SDiary4` (`experiment_intake`, ODA 17) → `SDiary5` (`mirrors_gallery`, ODA 22).
- **`1927 → 1995 = 68 Yıl` Hesabı:** `experiment_authority.tscn:12`, `mirrors_1927.json:15`, `core_threshold.json:12` ve `final_sequence.gd:101` boyunca tutarlıdır.
- **`cs01_awakening_rift` ve `cs03_subject_14` Altyazıları:** Kendi tetiklenme noktalarıyla (`awakening_vigil` ve `experiment_intake`) olay örgüsü açısından uyumludur (X erken ifşası `cs03`'ün kendisinde değil, onu tetikleyen `experiment_intake.json:14` `coat` diyaloğundadır).
