# D3b Kör Denetim Raporu — Hikâye, Diyalog, Lore, İpuçları, Zaman Çizelgesi & Metin AI-Slop

- **Sürüm / Commit:** THE ROOM REMEMBERS `v1.22.0` (`1c34fb2`)
- **Denetim Kapsamı:** 101 dosya / 23.825 satır (21 `data/dialogue/*.json`, 31 aktif `scenes/rooms/*.tscn` + 10 gömülü GDScript bloğu, 10 `scripts/story/*.gd`, 39 ilgili `scripts/autoload/*`, `scripts/ui/*`, `scripts/keeper/*`, `scripts/world/*` ve `scripts/main.gd`)
- **Yöntem:** Salt-okuma bağımsız statik kaynak denetimi; tüm bulgular doğrudan `dosya:satır` ve birebir alıntılarla kanıtlanmıştır.

## Özet Dağılım

| Önem | Adet | Bulgular |
|---|---:|---|
| **P0 (Kritik)** | **7** | `D3b-01` .. `D3b-07` |
| **P1 (Yüksek)** | **8** | `D3b-08` .. `D3b-15` |
| **P2 (Orta / Cila)** | **3** | `D3b-16` .. `D3b-18` |
| **Toplam** | **18** | |

### Doğrulanan Temiz Alanlar (Yanlış Alarm Yok)
- **7 İsteğe Bağlı Ruh Sayısı Uyumu:** `scripts/autoload/soul_manager.gd:17-33` içinde toplam **7 ruh** (`library_hall`: 2, `experiment_quarantine`: 3, `experiment_authority`: 2) tanımlıdır; `journal_ui.gd:501-505` ve `final_sequence.gd:159-168` dinamik sayaç (`SoulManager.total_count()`, `collected_count()`, `all_collected()`) kullandığı için oyuncu tarafında sayı çelişkisi yoktur (`soul_manager.gd:30-31`'deki `experiment_observation/*` ID'leri eski kayıt uyumluluğu içindir ve kullanıcıya gösterilmez; yalnızca `soul_manager.gd:96` kod yorumunda eski `3/9` ifadesi kalmıştır).
- **`s_diary_1..5` Toplanabilirliği & Sırası:** 5 sayfanın tamamı aktif ana yol odalarında sırayla toplanabilmektedir (`s_diary_1`: `awakening_vigil.tscn:11`, `s_diary_2`: `decay_vines.tscn:38`, `s_diary_3`: `library_page.tscn:15`, `s_diary_4`: `experiment_intake.tscn:30`, `s_diary_5`: `mirrors_gallery.tscn:24`) ve `GameState.S_DIARY_TOTAL == 5` ile `MemoryShrine.TOTAL == 5` uyumludur. *(Ancak ipucu metinleri ve iç kronolojileri hatalıdır; bkz. `D3b-09`, `D3b-13`.)*
- **`awakening_s_room` Giriş Kapısı Kilidi:** `scripts/main.gd:57,139-140` kapıyı `ability_shadow_dash` (Ayna Tapınağı) şartına bağladığından `s_room_shrine.gd` içindeki S. = Shilda özeti erken ifşa oluşturmaz.

---

## P0 Bulgular (Kritik)

### D3b-01 — Her Oyuncunun Günlüğünde Sabit Hayalet Görev: Emekli Mühür (7-2-5) ve Emekli Mahzen Atfı
- **Önem:** `P0` | **Kategori:** `HAYALET-ODA`
- **Konum:** `scripts/ui/journal_ui.gd:489-493` (ilgili kalıntılar: `scripts/autoload/puzzle_manager.gd:325-329`, `scripts/autoload/game_state.gd:14,33,334-356`)
- **Mevcut Hatalı Metin:**
  ```gdscript
  # scripts/ui/journal_ui.gd:489-493
  var seal_solved := PuzzleManager.is_solved(&"awakening_memory_code")
  var digits := PackedStringArray()
  for digit in GameState.SEAL_CODE:
      digits.append(digit if seal_solved or GameState.has_seal_digit(digit) else "?")
  notes.append({"title": "Mühür: " + "-".join(digits), "body": "İzler balkondaki mercekte, mahzendeki tablette ve yatakta."})
  ```
- **Sorun:** `awakening_seal` (7-2-5 mührü) ve `awakening_crypt` (mahzen — tablet ve yatak) emekli edilen 16 oda arasındadır. Buna rağmen `journal_ui.gd` Günlük açıldığında **her oyuncuya koşulsuz olarak** `"Mühür: ?-?-?"` başlığıyla `"İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` girdisini ekler. Aktif 31 odada ne mahzen, ne tablet, ne yatak hanesi, ne de 7-2-5 mühür kilidi bulunduğu için oyuncu var olmayan bir odayı arar ve kayıt oyun boyunca çözümsüz kalır.
- **Somut Düzeltme Önerisi:** `journal_ui.gd:489-493` bloğunu yalnızca eski kayıtlarda `seal_solved == true` ise gösterilecek şekilde koşullandır veya tamamen kaldır; yeni oyunlarda yalnızca aktif 31 odadaki mühür/geçit kayıtları (ör. `awakening_passage` 3-1-4 ve iki Çekirdek mühür parçası) listelensin.

---

### D3b-02 — Zaman Çizelgesi Kilitli (Keşfedilmemiş) Dönemlerin Tüm Spoiler Metinlerini Oyunun Başında Gösteriyor (+ Emekli Oda Kilidi)
- **Önem:** `P0` | **Kategori:** `MANTIK` / `HAYALET-ODA`
- **Konum:** `scripts/ui/journal_ui.gd:355-356`, `scripts/autoload/game_state.gd:516-545`
- **Mevcut Hatalı Metin:**
  ```gdscript
  # scripts/ui/journal_ui.gd:355-356
  if not unlocked:
      blocks.append("[b]%s[/b]\n%s" % [head if head != "" else "???", txt if txt != "" else "Henüz açılmadı."])
  ```
  ```gdscript
  # scripts/autoload/game_state.gd:529-545
  "year": "1921", "title": "Araştırma Başlangıcı",
  "body": "Tesis kuruldu. Genç bir araştırmacı, S., ilk notlarını tuttu: hafıza bir odaya kaydedilebilir mi?",
  "unlocked": diary > 0 or has_story_flag(&"shilda_past_discovered") or _visited("library_reading_cell"),
  ...
  "year": "1995", "title": "Denek 14: Noroi",
  "body": "Yeni bir denek kayda geçti. Göğsüne bir kıymık yerleştirildi; ölüm onu her seferinde geri getirecekti.",
  "unlocked": _visited("experiment_cells") or _visited("experiment_intake") or has_story_flag(&"dimension_origin_discovered"),
  ```
- **Sorun:**
  1. `game_state.gd:517-552` tüm dönemlerin tam `body` metnini doldurup `"unlocked": false` döndürüyor; `journal_ui.gd:355-356` ise `if not unlocked:` dalında **`txt if txt != ""`** yazdığı için kilitli olduğu halde **1921, 1927 ve 1995 başlık ve gövdelerini tamamen açık gösteriyor**. Oyuncu daha Oda 01 (Uyanış)'te Günlüğü açar açmaz `"1995 · Denek 14: Noroi — Göğsüne bir kıymık yerleştirildi"` ve `"1921 · S."` büyük hikâye sürprizlerini okuyor.
  2. `game_state.gd:532`'de 1921 kilidi emekli oda `_visited("library_reading_cell")` koşuluna başvuruyor (ölü/hayalet oda atfı).
  3. 1995 gövdesi `experiment_cells`'e girer girmez açılsa bile (`_visited("experiment_cells")`), göğüsteki kıymık bilgisi henüz `experiment_intake`'te bile yeni öğreniliyor ve asıl önemi finalde açıklanıyor.
- **Somut Düzeltme Önerisi:**
  - `journal_ui.gd:355-356`'da kilitli girdiler için `txt` ve `ttl` gizlenmeli: `blocks.append("[b]%s · ???[/b]\nHenüz açılmadı." % (yr if yr != "" else "???"))`.
  - `game_state.gd:532`'den `_visited("library_reading_cell")` kaldırılmalı (yerine `_visited("library_forbidden_wing")` veya yalnız `diary > 0 or has_story_flag(&"shilda_past_discovered")` kullanılmalı).
  - 1995 kaydının kilidi `_visited("experiment_intake")` (veya `ev_intake_file`) olmalı ve kıymığın "ölümden geri getirme" mekaniği final öncesinde açık edilmemeli.

---

### D3b-03 — X Kimliğinin Erken İfşası, `cs04_night_1927` Sıralama Kırığı ve Finalde "Kaza mıydı?" Çelişkisi
- **Önem:** `P0` | **Kategori:** `MANTIK` / `AKIŞ`
- **Konum:** `data/dialogue/experiment_intake.json:14`, `scenes/rooms/experiment_intake.tscn:71`, `scripts/ui/cinematic_overlay.gd:47-50`, `scenes/rooms/mirrors_1927.tscn:23`, `data/dialogue/mirrors_1927.json:11-17`, `scripts/story/final_sequence.gd:96-112`
- **Mevcut Hatalı Metinler:**
  - Oda 17 (`data/dialogue/experiment_intake.json:14`):
    `{"s": "Noroi", "t": "X onu bana geri vereceği vaadiyle bu belgeyi imzalattı."}`
  - Oda 17 Kanıtı (`scenes/rooms/experiment_intake.tscn:71`):
    `evidence_body = "Yırtık fotoğraftaki kayıp ses dışarıda yitirdiğim yakınıma aitti; X onu geri vereceğini vaat edince belgeyi imzaladım."`
  - Oda 26 Sinematik — diyalogdan ÖNCE (`scenes/rooms/mirrors_1927.tscn:23` → `scripts/ui/cinematic_overlay.gd:48-49`):
    `"17 Haziran 1927, 03:14. Bu bir kaza değildi."`
    `"Kurucu X kapıyı dışarıdan kilitledi — ve arkasına bakmadan yürüdü."`
  - Oda 26 Diyaloğu — sinematikten HEMEN SONRA (`data/dialogue/mirrors_1927.json:12,15-17`):
    `{"s": "Noroi", "t": "X. Yetki kaydındaki kazınmış imza da bu muydu?"}`
    `{"s": "@shilda", "t": "Beni çıkarmaya geldi sandım. Altmış sekiz yıl bunu düşündüm."}`
    `{"s": "Noroi", "t": "Kapıyı dışarıdan kilitleyen kurtarmaya gelmez, Shilda."}`
    `{"s": "@shilda", "t": "…Biliyorum. Şimdi biliyorum."}`
  - Oda 31 Final (`scripts/story/final_sequence.gd:107-112`):
    `["Shilda", "O gün bir kaza değil miydi?"]`
    `["X", "Hayır, Shilda."]` / `["X", "Bu bir deneydi."]`
- **Sorun:** Üç katmanlı ağır kanon çelişkisi:
  1. Noroi, **Oda 17** (`experiment_intake`)'de `"X"` adını zaten biliyormuş gibi söylüyor; oysa **9 oda sonra Oda 26** (`mirrors_1927.json:12`)'da X harfini ilk kez görüyormuş gibi `"X. Yetki kaydındaki kazınmış imza da bu muydu?"` diye soruyor.
  2. `mirrors_1927.tscn:23` `cs04_night_1927` sinematiğini `super.on_interact(by)` diyalogundan **önce** oynatıyor; sinematik `"Bu bir kaza değildi. Kurucu X kapıyı dışarıdan kilitledi"` diyerek hemen ardından gelen diyalogdaki keşif anını boşa düşürüyor.
  3. Hem `mirrors_1927.json:16-17`'de Shilda `"…Biliyorum. Şimdi biliyorum."` diyerek kapının kasten dışarıdan kilitlendiğini kabullendiği, hem de `cs04_night_1927` `"Bu bir kaza değildi"` dediği halde, **finalde (`final_sequence.gd:107`) Shilda hiçbir şey bilmiyormuş gibi `"O gün bir kaza değil miydi?"` diye soruyor**.
- **Somut Düzeltme Önerisi:**
  - `experiment_intake.json:14` ve `experiment_intake.tscn:71`'de `"X"` yerine `"Kurucu"` veya `"imzasını kazıyan kişi"` kullanılmalı (X harfi finalden önce ya hiç geçmemeli ya da ilk kez yalnızca `mirrors_1927` kaydında isimsiz imza olarak görünmeli).
  - `mirrors_1927.tscn:23-25`'te `cs04_night_1927`, `await super.on_interact(by)` diyalogundan **sonra** oynatılmalı ve altyazısı final sürprizini patlatmadan `"17 Haziran 1927, 03:14. Saatler durdu. / Kapı dışarıdan kilitlendi; camın ardındaki siluet arkasına bakmadan yürüdü."` şeklinde yeniden yazılmalı.
  - Finalde (`final_sequence.gd:107`) Shilda'nın sorusu `"O gün bir kaza değil miydi?"` yerine `"Bizi içeride kasten mi bıraktınız? Kurtarmaya gelmediniz mi?"` yapılarak `mirrors_1927` ile tutarlı hâle getirilmeli.

---

### D3b-04 — `final_choice_together = false` ("Tek Başıma Çıkacağım") Seçimi ile `final_sequence.gd` Kapanışının ve Sahnenin Çelişmesi
- **Önem:** `P0` | **Kategori:** `MANTIK` / `AKIŞ`
- **Konum:** `scenes/rooms/core_bloom_garden.tscn:60-62,130-134` vs `scripts/story/final_sequence.gd:83-89,146-152,181-187,391-426`
- **Mevcut Hatalı Metinler:**
  - Bahçe Seçimi (`scenes/rooms/core_bloom_garden.tscn:61-62,131-134`):
    `const OPT_ALONE := "Buradan tek başıma çıkacağım."`
    `DialogueManager.say(speaker, "Anladım. Yine de yolun açık olsun.")`
    `LorePointScript.record_evidence("ev_bloom_reconcile", "Bahçedeki Ayrılış", "Çekirdeğe tek başıma yürümeyi seçtim. Shilda yolu açtı.", "notlar")`
  - Final Açılışı — seçimden bağımsız (`scripts/story/final_sequence.gd:83-89`):
    `["Noroi", "Shilda?"]`, `["Noroi", "Gidelim."]`
  - Final `apart` Kapanışı (`scripts/story/final_sequence.gd:148-152`):
    `["Noroi", "Göğsümdeki sıcaklık gitti. Bir daha düşersem kalkamayabilirim."]`
    `["Noroi", "Shilda öte yanda kaldı. Kapılar açılmadan ona ulaşamam."]`
    `["Noroi", "Kalkıyorum. Onu bulacağım."]`
- **Sorun:**
  1. Oyuncu bahçede açıkça `"Buradan tek başıma çıkacağım."` seçeneğini işaretleyip Shilda ile ayrıldığı halde, final açılışında Noroi `"Gidelim."` diyor ve `apart` kapanışında sanki Shilda bir engelin ardında mahsur kalmış da Noroi onu kurtarmak istiyormuş gibi `"Shilda öte yanda kaldı. Kapılar açılmadan ona ulaşamam. Kalkıyorum. Onu bulacağım."` diyor.
  2. Sahne kurgusunda Shilda'nın "öte yanda kaldığını" gösteren **hiçbir görsel olay yoktur**: `_place_actors()` (satır 187) Shilda'yı Noroi'nin 70 px yanına koyar, `_portal_leave()` (satır 391-426) yalnızca X'i portala sokup siler; Shilda ekranın ortasında Noroi'nin yanında durmaya devam ederken Noroi onun "öte yanda kaldığını" söyler.
- **Somut Düzeltme Önerisi:** `apart` varyantında ya (a) `_portal_leave()` öncesinde/sonrasında Shilda'nın çıkış kapısının ötesine geçip kapının kapandığı veya X ile çekildiği görsel sahne eklenmeli, ya da (b) `OPT_ALONE` seçimine sadık kalarak Shilda'nın bahçedeki sözünü tutup uzaklaştığı gösterilmeli ve `apart` replikleri `"Ayrı yollardan çıkacağız dedim. Göğsümdeki kıymık gitti; bundan sonrası tek başıma. Yine de bu kapıların ardında olanı bulacağım."` şeklinde seçime uyumlu hâle getirilmeli.

---

### D3b-05 — `mirrors_gallery` Odasında Olmayan 1. Plaka (`mirrors_gallery_plate_1`) Yüzünden Günlük İpucunun Kilitlenmesi
- **Önem:** `P0` | **Kategori:** `HAYALET-ODA` / `AKIŞ`
- **Konum:** `scripts/autoload/puzzle_manager.gd:395-399,590` vs `scenes/rooms/mirrors_gallery.tscn:100-170`
- **Mevcut Hatalı Metin:**
  ```gdscript
  # scripts/autoload/puzzle_manager.gd:590
  "mirrors_gallery": [&"mirrors_gallery_plate_1", &"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"],
  # scripts/autoload/puzzle_manager.gd:395-399
  &"mirrors_gallery_plate_1": {
      "goal": "Galerideki ilk plaka bir ağırlık bekliyor.",
      "orientation": "Taşı sola it; plaka ağırlığı duyunca kalıcı kilitlenir.",
      "explicit": "Galerideki taşı soldaki ilk plakaya it."
  },
  ```
- **Sorun:** `scenes/rooms/mirrors_gallery.tscn` içinde yalnızca `GallerySeal` (`mirrors_gallery_plate_2`) ve `Plate3` (`mirrors_gallery_plate_3`) vardır; **`Plate1` düğümü sahnede hiç yoktur** (`mirrors_gallery_plate_1` yalnızca oda tamamen bittiğinde `PathGate.also_solve` ile çözülü işaretlenir — `mirrors_gallery.tscn:154`). Sonuç olarak oyuncu Bedenler Galerisi'nde ne zaman Günlük ipucunu açsa, **olmayan bir sol plakayı araması söylenir** ve gerçek bulmaca ipuçları (`mirrors_gallery_plate_2` ve `plate_3`) oda boyunca hiç görünmez.
- **Somut Düzeltme Önerisi:** `puzzle_manager.gd:590`'ı `"mirrors_gallery": [&"mirrors_gallery_plate_2", &"mirrors_gallery_plate_3"]` yap ve `HINTS["mirrors_gallery_plate_1"]` girdisini kaldır.

---

### D3b-06 — `decay_weight` Odasında `LEGACY_ROOM_DONE` Yüzünden 2. Bulmaca (Ceset Plakası) İpucunun Silinmesi
- **Önem:** `P0` | **Kategori:** `MANTIK` / `AKIŞ`
- **Konum:** `scripts/autoload/puzzle_manager.gd:575,607`, `scripts/ui/journal_ui.gd:248-252`
- **Mevcut Hatalı Metin:**
  ```gdscript
  # scripts/autoload/puzzle_manager.gd:575,607
  "decay_weight": [&"decay_weight_latch", &"decay_weight_corpse"],
  ...
  const LEGACY_ROOM_DONE: Dictionary = {
      "decay_vines": [&"decay_vine_shortcut"],
      "decay_weight": [&"decay_weight_latch"],
  ```
- **Sorun:** `decay_weight` odasında iki bulmaca vardır: taş plakası (`decay_weight_latch`) ve ceset plakası (`decay_weight_corpse`). Ancak `LEGACY_ROOM_DONE["decay_weight"]` içinde ilk plaka olan `decay_weight_latch` yer aldığı için, oyuncu taşı 1. plakaya ittiğinde `PuzzleManager._active_unsolved_puzzle_for_room()` (satır 241-243) ve `journal_ui.gd:248-252` odayı "tamamlandı" sayıp `decay_weight_corpse` ipucunu tamamen gizler (`"Bu odadaki düzenekler tamamlandı."`).
- **Somut Düzeltme Önerisi:** `LEGACY_ROOM_DONE`'dan `"decay_weight": [&"decay_weight_latch"]` girdisini kaldır (aynı şekilde `decay_weight.tscn:195`'teki `legacy_puzzle = &"decay_weight_latch"` da iki plaka kuralını bozuyorsa temizlenmeli).

---

### D3b-07 — Haritada Hayalet Mühür, 4 Aktif Odada Hayalet Gizli Kayıt Elması (`◇`) ve Ulaşılamaz Çekirdek Güven Diyaloğu
- **Önem:** `P0` | **Kategori:** `HAYALET-ODA` / `GÖRSEL-UI`
- **Konum:** `scripts/ui/journal_map.gd:13,25,481,512-516`, `scripts/world/nook_record.gd:5-11`, `scripts/world/room_transition.gd:22-31`, `scripts/keeper/keeper_controller.gd:748-760`
- **Mevcut Hatalı Kod:**
  ```gdscript
  # scripts/ui/journal_map.gd:13,25
  {"id": "awakening", "seal": &"awakening_memory_code"},
  "shortcut_decay_crypt": ["decay", "awakening"],
  ```
  ```gdscript
  # scripts/world/nook_record.gd:5-10
  const ROOM_NOOKS := {
      "awakening_balcony": "balcony", "awakening_crypt": "crypt",
      "decay_catacombs": "catacombs", "decay_cistern": "cistern",
      "library_hall": "hall", "library_forbidden_wing": "forbidden",
      "experiment_cells": "cells", "experiment_observation": "observation",
  }
  ```
  ```gdscript
  # scripts/keeper/keeper_controller.gd:748-751
  var st: Dictionary = EndingManager.prep_status()
  if active_room.begins_with("core") and EndingManager.has_both_shards() \
          and st["weight"] and st["code"] and st["echo"] and not st["trusted"] \
  ```
- **Sorun:**
  1. `journal_map.gd:13` Uyanış bölge mührünü emekli `&"awakening_memory_code"` bulmacasına bağladığı için, yeni bir oyuncu 31 aktif odanın tamamını bitirse bile Harita'daki **Uyanış bölge mührü elması asla dolmaz**.
  2. Aktif 31 odanın **hiçbirinde** `nook_record.gd` düğümü kalmamış olmasına rağmen `NookRecord.ROOM_NOOKS` (4'ü emekli oda, 4'ü aktif oda) hâlâ dolu olduğundan, `journal_map.gd:481,512-516` 4 aktif odanın (`awakening_balcony`, `library_hall`, `library_forbidden_wing`, `experiment_cells`) üzerine sonsuza dek toplanamayan **hayalet altın elmas (`◇`)** çizer.
  3. `keeper_controller.gd:749-751` Çekirdek bölgesindeki Shilda güven teklifini (`"Bana… güvenebilir misin?"`) `st["weight"]` (`awakening_weight`) ve `st["code"]` (`awakening_memory_code` — emekli oda!) şartlarına bağladığından bu hikâye sahnesi yeni oyunlarda **hiç tetiklenemez**.
- **Somut Düzeltme Önerisi:**
  - `journal_map.gd:13` Uyanış mührünü aktif `&"awakening_vigil"` (veya `&"awakening_passage_rings"`) ile değiştir; `shortcut_decay_crypt` kalıntısını kaldır.
  - `nook_record.gd:5-11` `ROOM_NOOKS` tablosunu boşalt (veya `journal_map.gd:481,512-516` elmas çizimini kaldır).
  - `keeper_controller.gd:749-751`'deki `st["weight"] and st["code"]` şartını aktif bulmacalara (`awakening_corpse_plate` + `awakening_vigil`) veya yalnız `EndingManager.has_both_shards()` + `PuzzleManager.is_solved(&"core_seal")` koşuluna geçir.

---

## P1 Bulgular (Yüksek)

### D3b-08 — Shilda İsim Erken İfşası (`curse_manager.gd`, `puzzle_manager.gd`, `decay_flower_evidence.gd`) ve Küçük Harf Bozulması
- **Önem:** `P1` | **Kategori:** `MANTIK`
- **Konum:** `scripts/autoload/curse_manager.gd:64-70`, `scripts/autoload/puzzle_manager.gd:362-363,366-368`, `scripts/ui/journal_ui.gd:438`, `scripts/story/decay_flower_evidence.gd:27-34`
- **Mevcut Hatalı Metinler:**
  - `scripts/autoload/curse_manager.gd:68,70`:
    `curse_whisper.emit("Shilda'ya vurdum. Lanet bunu sevdi; o sevmedi.")`
    `curse_whisper.emit("Yine vurdum. Shilda'nın güveni sarsılıyor; bahçede onunla konuşmalıyım.")`
  - `scripts/autoload/puzzle_manager.gd:362-363`:
    `"orientation": "Shilda kırmızı çiçeği tanıyor. Onunla konuş."`
    `"explicit": "Shilda ile konuş; konuşma bitince sağ kapı açılır."`
  - `scripts/story/decay_flower_evidence.gd:27-33`:
    `if not GameState.is_shilda_named(): ... await keeper._run_naming_scene()`
    `DialogueManager.say("Noroi", "Bunu buraya biri bırakıyor. Shilda bilir.")`
- **Sorun:**
  1. `awakening_vigil` odasında (`is_shilda_named() == false`) oyuncu Shilda'ya kılıçla vurursa `awakening_mystery_seen` zaten açılışta `true` (`main.gd:267`) olduğundan `CurseManager._note_keeper_strike()` doğrudan `"Shilda'ya vurdum..."` diye adını ifşa eder; ayrıca henüz ulaşılmamış "bahçede onunla konuşmalıyım" der.
  2. `decay_garden` odasına girildiğinde isim henüz öğrenilmemişken `puzzle_manager.gd:363` `"Shilda ile konuş..."` metnini döndürür; `journal_ui.gd:438` `.replace("Shilda ile", "gölge ile")` uyguladığı için cümle başında küçük harfle **`"gölge ile konuş; konuşma bitince sağ kapı açılır."`** yazılır (hem yazım hatası hem "Gölge" yasağı ihlali).
  3. `decay_flower_evidence.gd:33`'te `_run_naming_scene()` yarıda iptal edilirse (`is_shilda_named()` hâlâ `false` kalırsa) Noroi yine `"Shilda bilir."` der.
- **Somut Düzeltme Önerisi:**
  - `curse_manager.gd:68-70`'te `GameState.is_shilda_named()` kontrolü ekle; isim öncesi `"Ona vurdum. Lanet bunu sevdi; o sevmedi."` / `"Yine vurdum. Aramızdaki güven sarsılıyor."` kullan.
  - `puzzle_manager.gd:362-368`'de isim öncesi `CampaignObjectives` gibi `"siluet"` kullan veya `is_shilda_named()` kontrolü ekle.
  - `decay_flower_evidence.gd:33`'te `"Shilda bilir."` yerine `("%s bilir." % GameState.keeper_speaker_name())` veya isim öncesi `"O siluet bilir."` kullan.

---

### D3b-09 — İki Kronoloji Çelişkisi: İlk Çiçek 1923 mü 1927 mi? Mühür Gecesi Nisan 1927 mi 17 Haziran 1927 mi?
- **Önem:** `P1` | **Kategori:** `MANTIK`
- **Konum:**
  - Çiçek çelişkisi: `scenes/rooms/awakening_s_room.tscn:83` vs `scenes/rooms/decay_vines.tscn:38` & `scripts/world/s_room_shrine.gd:17`
  - Mühür gecesi çelişkisi: `scenes/rooms/library_forbidden_wing.tscn:121-125` vs `data/dialogue/mirrors_1927.json:10-11`, `scripts/ui/cinematic_overlay.gd:48`, `scripts/autoload/game_state.gd:536`, `scripts/world/s_room_shrine.gd:20`
- **Mevcut Hatalı Metinler:**
  - `scenes/rooms/awakening_s_room.tscn:83`: `"Kayıt|Sera: “Pazartesi, 1927. S. ilk çiçeği buldu.”"`
  - `scenes/rooms/decay_vines.tscn:38`: `"Mart 1923. Seradaki ilk kırmızı çiçeği ben buldum."`
  - `scripts/world/s_room_shrine.gd:17` *(aynı S.'nin Odası'nda!)*: `"Bahar 1923. Seradaki çürüme benim notlarımda başladı. Sera kapatıldı; çiçeği ben buldum."`
  - `scenes/rooms/library_forbidden_wing.tscn:121-122`: `"Kayıt|Nisan 1927: Kurucu koruma bahanesiyle mühürledi."` / `"Shilda|Kurucu kapıyı koruma bahanesiyle mühürlediğinde içeride yalnız kaldım."`
  - `data/dialogue/mirrors_1927.json:10-11`: `"17 Haziran 1927, 03:14. Çekirdek eşiği aştı. Araştırma Yardımcısı S. içeride. Çıkış dışarıdan mühürlendi."`
- **Sorun:**
  1. S.'nin Odası'nda duvar notu (`WallNooks1`) S.'nin ilk çiçeği **1927**'de bulduğunu söylerken, aynı odanın 3 adım ötesindeki `S.'nin Defteri` ve `S.'nin Günlüğü II` ilk çiçeğin **Mart/Bahar 1923**'te bulunduğunu söyler (4 yıllık tutarsızlık).
  2. Büyük mühürlenme ve Shilda'nın içeride kilitli kalması tüm ana kaynaklarda **17 Haziran 1927, 03:14** iken, `library_forbidden_wing.tscn:121-125` bunu **Nisan 1927** olarak verir (2 aylık tutarsızlık).
- **Somut Düzeltme Önerisi:**
  - `awakening_s_room.tscn:83`'te `"Pazartesi, 1927."` → `"Mart 1923."` olarak düzelt (ayrıca aynı satırdaki `"Balkon: “Anne, burada gökyüzü yok.”"` ifadesi yetişkin araştırmacı S.'nin karakteriyle uyumsuz; `"Balkon: “Burada gökyüzü yok, yalnız boşluk.”"` yapılabilir).
  - `library_forbidden_wing.tscn:121-125`'te `"Nisan 1927: Kurucu koruma bahanesiyle mühürledi."` ifadesini ya `"Nisan 1927: Kurucu yasak kanadı koruma bahanesiyle kilitledi."` (yalnızca kanat kilidi, ana mühür değil) ya da `"Haziran 1927"` yap.

---

### D3b-10 — Yırtık Fotoğraf Zaman Paradoksu (1927 S. İmzalı Fotoğrafta 1995 Deneği Noroi + El Yazısı Çelişkisi)
- **Önem:** `P1` | **Kategori:** `MANTIK`
- **Konum:** `scenes/rooms/awakening_balcony.tscn:51-53` vs `data/dialogue/experiment_intake.json:12-13` & `data/dialogue/core_memory_vault.json:11`
- **Mevcut Hatalı Metinler:**
  - `scenes/rooms/awakening_balcony.tscn:51`:
    `"Noroi|Yırtık bir fotoğraf: iki kişi, biri ben, ötekinin yüzü silinmiş."`
    `"Noroi|Arkasında: “1927. Sayım bitmedi. Sesini kaybetmeyeceğim.” İmza tek harf: S."`
  - `data/dialogue/experiment_intake.json:12-13`:
    `{"s": "Noroi", "t": "Askıdaki paltonun iç cebinde saatimin kayışı ve yırtık fotoğrafın diğer parçası duruyor."}`
    `{"s": "Noroi", "t": "Yırtık fotoğraftaki kayıp ses dışarıda yitirdiğim yakınıma aitti."}`
  - `data/dialogue/core_memory_vault.json:11` *(yetim set `vault_dust`)*:
    `{"s": "Noroi", "t": "Fotoğrafın arkasında benim yazım var: «Sesini kaybetmeyeceğim.»"}`
- **Sorun:** Noroi tesise **1995**'te giren Denek 14'tür. `awakening_balcony.tscn:51`'deki fotoğrafta iki kişiden birinin **Noroi** olması ve arkasına **1927** tarihi ile **S.** (Shilda) imzasının atılmış olması imkânsız bir zaman paradoksu yaratır. Üstelik `experiment_intake.json:12-13` aynı yırtık fotoğrafı Noroi'nin **1995'te yanında getirdiği, dışarıda yitirdiği yakınının fotoğrafı** olarak tanımlar (imzası S. değildir, tarihi 1927 değildir).
- **Somut Düzeltme Önerisi:** `awakening_balcony.tscn:51-53` fotoğrafını Noroi'nin kendi 1995 fotoğrafıyla uyumlu hâle getir (`1927` ve `İmza: S.` bilgisini çıkar): `"Yırtık bir fotoğraf: iki kişi, biri ben, ötekinin yüzü silinmiş. Arkasında kendi el yazım: 'Sesini kaybetmeyeceğim.' Tarih yırtılmış."`

---

### D3b-11 — Saatler Odası'nda "03:14 → İbre Altıda" Fiziksel Saat Mantığı Çelişkisi
- **Önem:** `P1` | **Kategori:** `MANTIK` / `KARMAŞIKLIK`
- **Konum:** `data/dialogue/library_clockroom.json:6,15`, `scenes/rooms/library_clockroom.tscn:33,48` vs `scripts/story/pocket_watch_inspect.gd:31`
- **Mevcut Hatalı Metinler:**
  - `data/dialogue/library_clockroom.json:6`:
    `{"s": "Noroi", "t": "Cebimdeki saat burada 03:14'e kilitli — ibresi altıda duruyor."}`
  - `scenes/rooms/library_clockroom.tscn:33`:
    `evidence_body = "İlk saatin akrebi üçte durmuş (1927 → 3). Cep saatim 03:14'te altıyı gösteriyor (03:14 → 6)."`
- **Sorun:** Analog bir saatte **03:14** gösterilirken akrep 3'ün üzerinde, yelkovan ise 14. dakikada (3'ün hemen solunda) durur; hiçbir ana ibre **6'da** değildir. Oyuncu `"Saat üçü on dört geçe donmuş"` (`pocket_watch_inspect.gd:31`) bilgisinden sonra `"03:14'te ibresi altıda duruyor"` cümlesiyle çelişki yaşar.
- **Somut Düzeltme Önerisi:** 6 rakamının kaynağı açıkça **saniye ibresi** (03:14:30) olarak belirtilmeli: `"Cebimdeki saat 03:14'te donmuş; küçük saniye ibresi altıda duruyor."` (ve `library_clockroom.tscn:33` aynı şekilde güncellenmeli).

---

### D3b-12 — `cs02_shilda_garden` Çift İsim Tanıtımı ve `cs03_subject_14` / `experiment_intake` Kıymık İfşasının Finalle Çelişmesi
- **Önem:** `P1` | **Kategori:** `AKIŞ` / `MANTIK`
- **Konum:** `scripts/story/shilda_garden_trust.gd:31-35,65`, `scripts/ui/cinematic_overlay.gd:39-46`, `data/dialogue/experiment_intake.json:7,16`, `scripts/story/final_sequence.gd:122-127`
- **Mevcut Hatalı Akış & Metinler:**
  1. `shilda_garden_trust.gd:31-34` önce `keeper._run_naming_scene()` oynatır (`"Sana ne diyorlar?" → "Shilda." → "Ben Noroi."`). Hemen arkasından güven konuşması geçer. Hemen ardından satır 65'te `cs02_shilda_garden` oynar: `"Adım Shilda. Mühür beni sana saldırtıyor..."` — Shilda 20 saniye içinde adını ikinci kez ilk kez söylüyormuş gibi tanıtır.
  2. `experiment_intake.json:16`: `{"s": "@shilda", "t": "Sahte bir vaatle seni içeri alıp kıymığı taktılar."}` ve `cinematic_overlay.gd:45` (`cs03_subject_14`): `"Göğsündeki kıymık seni ölümden geri çekiyor — ama her seferinde unutturarak."` — Shilda kıymığı zaten bildiği halde finalde (`final_sequence.gd:124-126`) X kıymığı çekince `"Ona ne yaptınız?"` diye şaşırır ve X kıymığın işlevini baştan açıklar.
- **Somut Düzeltme Önerisi:**
  - `cs02_shilda_garden` altyazısı `"Adım Shilda."` tekrarını çıkarıp bahçedeki itirafı derinleştirmeli: `"Mühür beni sana saldırtıyor... / Ama her düştüğünde o kırmızı çiçeği bırakan da bendim."`
  - Finalde (`final_sequence.gd:124-126`) Shilda `"Ona ne yaptınız?"` yerine `"Göğsündeki kıymığı aldınız… Onu canlı tutan oydu!"` diyerek önceki odalarda öğrendiği bilgiyle tutarlı tepki vermeli.

---

### D3b-13 — Oda Gerçekliğiyle Çelişen HUD Hedefleri, 3-Kademeli İpuçları ve Yanlış Yetenek Öğreticisi
- **Önem:** `P1` | **Kategori:** `KARMAŞIKLIK` / `MANTIK`
- **Konum:**
  - `scenes/rooms/library_forbidden_wing.tscn:89` vs `scripts/world/vine_gate.gd:114-118` & `scripts/player/soul_slash_wave.gd:60-63`
  - `scripts/story/campaign_objectives.gd:28,29,34`
  - `scripts/autoload/puzzle_manager.gd:325-329,525-539,545-559`
  - `scenes/rooms/experiment_intake.tscn:30`
- **Mevcut Hatalı Metinler:**
  1. `library_forbidden_wing.tscn:89`: `tutorial = "%SKILL%: Ruh Kesimi. Mor mühürleri ve sarmaşıkları açar."` — `vine_gate.gd`'de `receive_soul_slash` yoktur; `soul_slash_wave.gd:62-63` kılıç darbesine düşer ve `vine_gate.gd:118` `"Kılıç işlemiyor. Yalnız çiçekli bir beden bu kökü yakar."` der.
  2. `campaign_objectives.gd:28` (`experiment_cells`): `"Hücre kayıtlarını oku; kapılar bir ağırlık bekliyor."` ve `puzzle_manager.gd:545-559` (`experiment_cell_a/b/c`: `"İlk dikene..."`, `"İkinci dikene..."`, `"Üçüncü dikene... C hücresindeki kaydı oku"`) — aktif `experiment_cells.tscn` tek hücre (`CellGate`), tek plaka (`CellPlate`), tek diken (`CellThorn`) ve tek dosyadan (`Subject14Record`) oluşur.
  3. `campaign_objectives.gd:29` (`experiment_intake`): `"Kabul kaydını oku; terazinin iki kefesini dengele."` — `experiment_intake.tscn`'de yalnızca **1 ağırlık taşı ve 1 plaka** (`StonePlate`) vardır.
  4. `campaign_objectives.gd:34` (`mirrors_gallery`): `"Taşı plakalara taşı; aradaki mührü ruhla kes."` — `mirrors_gallery.tscn`'de yalnızca **1 plaka** (`Plate3`) vardır.
  5. `puzzle_manager.gd:525-539` (`memory_kutuphane`, `memory_deney`, `memory_aynalar`): Eski 3-parçalı `MemoryShrine` sıralama bulmacalarının ve yanlış/eski odaların ipuçlarını tutar (`"Saat odasında kırık bir anı dağınık duruyor"`, `"Devre odasında..."`, `"Aynalı odada..."`). Gerçek `s_diary_3..5` sırasıyla `library_page`, `experiment_intake`, `mirrors_gallery` odalarında tek dokunuşluk defterdir. Ayrıca `experiment_intake.tscn:30` (`s_diary_4`) metni `"Gözlem odasında defter tutarken..."` diyerek emekli odaya (`experiment_observation`) atıfta bulunur.
- **Somut Düzeltme Önerisi:**
  - `library_forbidden_wing.tscn:89` → `"%SKILL%: Ruh Kesimi. Mor mühürleri ve gölge kalkanlarını kırar."`
  - `campaign_objectives.gd:28,29,34` → tekil/gerçekçi ifadeler (`"Hücre kapısını beden ağırlığınla aç; Denek 14 dosyasını oku."`, `"Kabul kayıtlarını oku; ağırlık taşını plakanın üstüne it."`, `"Mührü Ruh Kesimi'yle kes, taşı sağdaki plakaya it."`).
  - `puzzle_manager.gd:325-329,525-559` eski/hayalet bulmaca girdilerini (`awakening_memory_code`, `experiment_cell_b/c`, eski 3-parçalı `memory_*` ipuçları) temizle veya güncel defter konumlarına güncelle.

---

### D3b-14 — Kanon "Shilda'ya Gölge Denmez" Yasağının 7 Aktif Noktada İhlali ve 4 Farklı Varlığa "Gölge" Denmesi
- **Önem:** `P1` | **Kategori:** `KARMAŞIKLIK` / `MANTIK`
- **Konum:**
  - Kural kaynağı: `scripts/story/campaign_objectives.gd:5,71-73` (`Shilda'ya "Gölge" denmez`, `"Gölge" değil, siluet`)
  - İhlaller: `scripts/ui/journal_ui.gd:435-440`, `scripts/keeper/keeper_controller.gd:866`, `scenes/rooms/decay_shilda_wall.tscn:20`, `scripts/world/cracked_wall.gd:88`, `scenes/rooms/decay_greenhouse.tscn:55,75`, `data/dialogue/decay_greenhouse.json:7`, `scripts/world/corpse.gd:556-557`, `scripts/world/echo_altar.gd:240`
- **Mevcut Hatalı Metinler:**
  - `journal_ui.gd:435-440`: `.replace("Shilda'yı", "gölgeyi") ... .replace("Shilda", "Gölge")`
  - `keeper_controller.gd:866`: `"Nöbet odasında bir gölge yolu gösterdi ve gitti. Adını söylemedi."`
  - `decay_shilda_wall.tscn:20`: `"Koridor kapalı. Çatlak duvarı gölgenin darbesiyle yıkmalıyım."`
  - `cracked_wall.gd:88`: `"Bunu gölgenin hücumu yıkar; son anda kenara çekilmeliyim."`
  - `decay_greenhouse.tscn:55,75`: `"Serada kara bir gölge üç saksıdan birinin başında diz çöküyor."` / `"Gölge tam bu saksının başında diz çöktü."`
  - `corpse.gd:556-557`: `"Gölgenin pençesi vurdu ama eli titriyordu."` / `"Gölge fısıldadı: Uyu ve unut."`
  - `echo_altar.gd:240`: `"8 sn hareketin kaydediliyor — süre bitince gölgen tekrarlar."` *(Yankı ikizine "gölgen" deniyor!)*
- **Sorun:** Oyunda "gölge" kelimesi aynı anda (1) saldıran düşmanlar (`memory_shade_*`), (2) Shilda, (3) Noroi'nin Yankı Sunağı kaydı (`echo_altar.gd:240`) ve (4) Nöbet Odası'ndaki yol gösteren izler (`vigil_shades.gd:33`) için kullanılıyor. Özellikle `decay_greenhouse` ve `decay_shilda_wall` gibi isim öncesi odalarda Shilda'ya "gölge" denmesi, oyuncunun onu düşman gölgelerle karıştırmasına yol açıyor.
- **Somut Düzeltme Önerisi:**
  - Shilda için isim öncesi tek terim **"Siluet"** (isim sonrası **"Shilda"**) olsun (`journal_ui.gd:435-440`, `keeper_controller.gd:866`, `decay_shilda_wall.tscn:20`, `cracked_wall.gd:88`, `decay_greenhouse.tscn:55,75`, `decay_greenhouse.json:7`, `corpse.gd:556-557`).
  - `echo_altar.gd:240`'ta `"gölgen tekrarlar"` → `"yankın tekrarlar"` yapılsın.
  - **"Gölge"** yalnızca düşmanlar (`Hafıza Gölgesi`) ve `Gölge Atılması` yeteneği için ayrılsın.

---

### D3b-15 — Hayalet/Yetim Diyalog JSON'ları, Kapı Adı Uyuşmazlığı (`Ses Geçidi` vs `Kırık Geçit`) ve Kopuk Yetim Setler
- **Önem:** `P1` | **Kategori:** `HAYALET-ODA` / `AKIŞ`
- **Konum:**
  - `scenes/rooms/awakening_balcony.tscn:23` vs `scripts/autoload/room_manager.gd:62`
  - `data/dialogue/{core_ascent,decay_cistern,experiment_observation,library_reading_cell,library_upper_stacks}.json`
  - `data/dialogue/core_memory_vault.json:5-14` (`vault_dust`), `data/dialogue/experiment_cells.json:5` (`cells_glimpse`), `data/dialogue/mirrors_gallery.json:16-17` (`gallery_cracks`) vs `scripts/story/story_beat.gd:254-255`
- **Mevcut Hatalı Metinler:**
  - `awakening_balcony.tscn:23`: `{"x": 920.0, "to": "awakening_passage", "spawn": "from_awakening_balcony", "title": "Ses Geçidi"}` — oysa `room_manager.gd:62` odanın HUD/Harita başlığını **`"Kırık Geçit"`** olarak tanımlar.
  - `data/dialogue/` altında 5 emekli odaya ait JSON dosyası durmakta ve aktif odalara ait 18 diyalog seti (`balcony_rail`, `vigil_log`, `bloom_facing`, `vault_dust`, `threshold_stone`, `greenhouse_roots`, `greenhouse_glass`, `vine_hold`, `cells_glimpse`, `intake_ledger`, `intake_slip`, `clock_pendulum`, `clock_photo`, `forbidden_shelf`, `night_pen`, `reflections`, `gallery_cracks`, `shrine_bowl`) hiçbir aktif sahneden çağrılmamaktadır.
  - Çağrılmayan ama aktif oda dosyalarında duran bu setlerin içinde de ciddi tutarsızlıklar vardır: `core_memory_vault.json:8-11` (`vault_dust`) demir el izinden birdenbire bağlamsız bir kayıt ve yırtık fotoğrafa atlar; `experiment_cells.json:5` (`cells_glimpse`) odada 1 hücre varken `"Üç hücre, üç kayıt"` der; `awakening_vigil.json:17` (`vigil_log`) `"Nem bodrumdan çıkar"` der; `mirrors_gallery.json:17` (`gallery_cracks`) Shilda'nın aynalarda görünmediğini `mirrors_unbroken`'dan (`story_beat.gd:254-255`) 1 oda önce ifşa eder.
- **Somut Düzeltme Önerisi:**
  - `awakening_balcony.tscn:23`'te `"title": "Ses Geçidi"` → `"title": "Kırık Geçit"` (veya `title` anahtarını silerek `RoomManager.ROOM_TITLES_TR`'den otomatik çekilmesini sağla).
  - 5 emekli oda JSON'ını arşivle/kaldır; aktif JSON'lardaki ölü 18 seti ya temizle ya da sahneye geri bağlanacaklarsa yukarıdaki kanon/akış çelişkilerini gider.

---

## P2 Bulgular (Orta / Cila)

### D3b-16 — Tutarsız Terim Kullanımı (`Yankı` / `Ses İzi` / `Anı Kaydı` / `Anı İzi` / `Kayıt`) ve Yanlış Kod Tepkisi
- **Önem:** `P2` | **Kategori:** `KARMAŞIKLIK`
- **Konum:** `scripts/world/interact_glow.gd:45-58,210-229`, `scripts/ui/hud_controller.gd:1912-1932`, `scripts/world/lore_point.gd:112,132,137`, `scripts/world/ordered_relic.gd:61,81-82`, `scripts/world/echo_point.gd:27`, `scripts/autoload/echo_manager.gd:16-82`, `scripts/world/code_seal_base.gd:95`
- **Mevcut Hatalı Metinler:**
  - `echo_point.gd:27` ve `interact_glow.gd:46` etkileşim etiketinde **`"Ses İzi"`** derken, tıklanınca açılan diyalog konuşmacısı (`echo_manager.gd:16,31,46,64,80`) **`"Yankı"`** ve HUD/Sunak (`echo_altar.gd`, `interact_glow.gd:47`) oyuncunun zaman-kopyasına da **`"Yankı"`** (`Yankı Sunağı`, `Yankı Kolu`) der.
  - Aynı tip yazılı/anı nesnelerine etkileşimde 5 farklı etiket çıkar: `"Anı Kaydı"` (`lore_point.gd:112`, `ordered_relic.gd:81`), `"Anı İzi"` (`lore_point.gd:132`, `ordered_relic.gd:82`), `"Eski Kayıt"` (`lore_point.gd:137`, `ordered_relic.gd:61`), `"Kayıt"` (`interact_glow.gd:52`), `"Anı"` (`interact_glow.gd:51`).
  - `code_seal_base.gd:95`: `DialogueManager.say("Noroi", "Yankıdaki sayı buydu: %s." % _spaced(entered))` — `experiment_authority` (4-1-8) kodu bir yankıdan değil yazılı dosyalardan öğrenildiği halde bu satır söylenir.
- **Somut Düzeltme Önerisi:** Net 3 terimli sözlük benimse: (1) geçmişten gelen sesler = **`Ses İzi`** (konuşmacı da `Ses İzi` veya `Kayıt`), (2) oyuncunun zaman-kopyası mekaniği = **`Yankı`** (`Yankı Sunağı`), (3) yazılı/görsel belgeler = **`Kayıt`**. `code_seal_base.gd:95`'i genel bir satıra çevir (`"Doğru sayı buydu: %s."`).

---

### D3b-17 — Metin AI-Slop: Uzun Tire (`—`) İstila Kalıbı, Tekrarlı "Oda Hatırlıyor" Formülü, Tırnak ve `Siluet`/`Silüet` Tutarsızlığı
- **Önem:** `P2` | **Kategori:** `AI-SLOP`
- **Konum:**
  - Uzun tire (`—`) ve çeviri/LLM ritmi: `scripts/ui/cinematic_overlay.gd:45,49`, `scenes/rooms/experiment_cells.tscn:17`, `scenes/rooms/experiment_authority.tscn:12,136`, `scenes/rooms/core_memory_vault.tscn:78`, `scripts/story/awakening_room.gd:5`, `data/dialogue/library_clockroom.json:6`, `scripts/world/unbroken_confrontation.gd:60`, `scripts/world/echo_altar.gd:240`
  - Tekrarlı formül: `scripts/main.gd:261,270`, `scripts/autoload/echo_manager.gd:50,191`, `scripts/ui/journal_ui.gd:483,498`, `scripts/world/corpse.gd:564`, `scripts/autoload/game_state.gd:522`
  - Yazım & tırnak tutarsızlığı: `scripts/story/campaign_objectives.gd:38` (`Silüetin`) vs `campaign_objectives.gd:17,73` (`Siluetle`/`siluet`); `scripts/ui/journal_ui.gd:36` (`Silüet İzi`) vs `scenes/rooms/awakening_vigil.tscn:24` (`silueti`); tırnaklar `«...»` (8 satır) vs `“...”` (4 satır).
- **Mevcut Hatalı Metin Örnekleri:**
  - `cinematic_overlay.gd:45`: `"Göğsündeki kıymık seni ölümden geri çekiyor — ama her seferinde unutturarak."` *(İngilizce `"pulls you back — only to make you forget"` çeviri kalıbı + em-dash)*
  - `cinematic_overlay.gd:49`: `"Kurucu X kapıyı dışarıdan kilitledi — ve arkasına bakmadan yürüdü."` *(em-dash + klişe dramatik bitiş)*
  - `experiment_cells.tscn:17`: `"Ben kurucu değilim — buraya denek olarak getirildim."`
  - `core_memory_vault.tscn:78`: `"Denek 14 dosyası açık. Kapanış koşulu belirtilmemiş — kapanışı ben yazacağım."`
  - `echo_manager.gd:191` / `journal_ui.gd:483,498` / `corpse.gd:564` / `main.gd:270`: `"oda hatırlıyor, ben unutmuşum"`, `"Oda bunu hatırlıyor"`, `"Oda unutmaz"`, `"Yine unuttum ama oda unutmadı"`, `"Oda saydı, sen unuttun"` — aynı tema satırının 8+ yerde neredeyse aynı kalıpla ("somut gözlem + felsefi özet") tekrarı.
- **Somut Düzeltme Önerisi:**
  - Konuşma ve altyazılardaki uzun tireleri (`—`) doğal Türkçe noktalama (virgül, noktalı virgül, iki nokta veya iki kısa cümle) ile değiştir (ör. `cinematic_overlay.gd:45` → `"Göğsündeki kıymık seni ölümden geri çekiyor, ama her seferinde unutturarak."`).
  - Tüm aktif metinlerde TDK yazımı **`silüet`** (veya proje standardı olarak tek biçim) ve tek tırnak standardı (`"..."` veya `«...»`) sabitle.
  - Günlük notlarında ve ceset satırlarında `"Oda unutmaz / Oda bunu hatırlıyor"` tekrarlarını somut gözlemlerle değiştir (`journal_ui.gd:498`: `"Fazla cesetten kalan iz. Yerde hâlâ taze."`).

---

### D3b-18 — Kendi Bulmacasını Açık Eden UI/Giriş Metinleri ve Kriptik "Tuğla" İpucu
- **Önem:** `P2` | **Kategori:** `KARMAŞIKLIK` / `AKIŞ`
- **Konum:** `scripts/story/page_order_puzzle.gd:28,86-93`, `scenes/rooms/experiment_authority.tscn:136,139`, `data/dialogue/library_clockroom.json:9,15`, `scenes/rooms/mirrors_labyrinth.tscn:97`
- **Mevcut Hatalı Metinler:**
  - `page_order_puzzle.gd:28`: `panel.add_label("Önce deney, sonra kapı, sonda mühür. Kartları böyle diz.", UiTheme.HINT)` + kartlarda `Kayıt I`, `Kayıt II`, `Kayıt III` numaraları.
  - `experiment_authority.tscn:136`: `intro_line = "Yetki mührü üç hane istiyor — masadaki dosya özeti: 4-1-8."` (oysa `puzzle_manager.gd:501` `"Mührün üç hanesi başka odalardaki kayıtlarda."` der).
  - `mirrors_labyrinth.tscn:97`: `"Noroi|Cam kenarına bir not kazınmış: tuğla, gecenin odasında kapıya en yakın duvarda."`
- **Sorun:**
  1. `page_order_puzzle.gd` ve `experiment_authority.tscn` bulmacanın tam çözümünü daha 1. ekranda açıkça yazıyor (`experiment_authority` bu yüzden kendi Günlük ipucuyla da çelişiyor).
  2. `mirrors_labyrinth.tscn:97`'deki `"tuğla, gecenin odasında kapıya en yakın duvarda"` notu, `mirrors_1927.tscn`'deki gizli `DateBrick` (`17 Haziran 1927`) nesnesini işaret ediyor; ancak `core_memory_vault.tscn`'de `1927` sütunu zaten açık etiketli olduğundan oyuncu bu kriptik "tuğla" notunun neye yaradığını anlamakta zorlanıyor.
- **Somut Düzeltme Önerisi:**
  - `page_order_puzzle.gd:28`'de `"Olayları gerçekleştiği sıraya koy."` yaz ve kartlardan `Kayıt I / II / III` rakamlarını kaldır.
  - `experiment_authority.tscn:136` giriş satırından `4-1-8` cevabını çıkar (`"Yetki mührü üç hane istiyor; haneler Hücre A, Hücre B ve Kabul kaydında."`), `puzzle_manager.gd:501-503` ile tutarlı olsun.
  - `mirrors_labyrinth.tscn:97` notunu daha anlaşılır yap: `"Cam kenarına kazınmış: 1927 gecesinin tarihi, o odada kapıya en yakın taşta saklı."`
