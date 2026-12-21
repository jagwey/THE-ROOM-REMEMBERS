# E3 — 3. Göz: Emekli-Oda Artıkları, Akış & Audit Kör Noktaları (Opus 5.5, an3)

- Hedef: THE ROOM REMEMBERS **v1.22.0** (`1c34fb2`), salt-analiz (oyun dosyalarına dokunulmadı).
- Yöntem: grep + kaynak okuma + (gerekirse) `/tmp/trr_v122_e3/` izole headless betikler.
- Yazım: artımlı (kota korumalı). Bulgular doğrulandıkça eklenir.
- Önem: **P0** = softlock/çökme/ilerleme kırığı · **P1** = oyuncuya görünen kırık/yanlış yönlendirme, ölü içerik · **P2** = kozmetik/teknik borç/riskli ölü kod.

## Bağlam (doğrulandı)
- `scenes/main/main.tscn` tam olarak 31 aktif oda instance ediyor (`ROOM_ORDER` = `PROGRESS_ORDER`, 30 ana + `awakening_s_room` yan oda).
- 16 emekli oda `RoomManager.RETIRED_ROOM_FALLBACK` ile yönlendiriliyor; `enter_room` / `fast_travel` / `apply_initial_room` / `progress_index` çözümlüyor.
- 16 emekli `.tscn` dosyası hâlâ `scenes/rooms/` altında duruyor (main.tscn'e bağlı değil).

---

## Bulgular

### E3-F01 · P1 · Bedenler Galerisi ipucu/ölüm-yardımı var olmayan "ilk plakayı" gösteriyor (`mirrors_gallery_plate_1` hayaleti)
- **Kanıt:** [puzzle_manager.gd:590](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/puzzle_manager.gd:590) `ROOM_PUZZLES["mirrors_gallery"] = [plate_1, plate_2, plate_3]`; [puzzle_manager.gd:395](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/puzzle_manager.gd:395) HINTS plate_1 = "Galerideki taşı **soldaki ilk plakaya** it."
- [mirrors_gallery.tscn](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/mirrors_gallery.tscn:118) içinde yalnız `GallerySeal` (plate_2, satır 121) ve `Plate3` (satır 134) var; **plate_1 düğümü yok**. plate_1 yalnızca `PathGate.also_solve` (satır 154) ile, yani kapıdan geçildikten **sonra** çözülüyor.
- **Etki:** `_active_unsolved_puzzle_for_room` sırayla ilk çözülmemişi döndürdüğü için oda boyunca Günlük "Bu oda" ipucu, `reveal_next_hint_tier`, `helper_hint_for_room` (ölüm döngüsü yardımı) ve `hint_deaths` sayacı hep plate_1'e bağlanıyor → oyuncuya **olmayan bir plakayı** işaret ediyor; gerçek adım (mor mührü Ruh Kesimi ile kes → taşı sağdaki plakaya it) hiç gösterilmiyor. Kademe-3 açık cevap da plate_1'in ölüm sayacına bağlı.
- **Öneri:** ROOM_PUZZLES'tan plate_1'i çıkar (ya da sırayı `[plate_2, plate_3]` yap); HINTS plate_1 girdisini sil/emekli et.

### E3-F02 · P1 · Günlük "İzler" sekmesinde çözülemeyen kalıcı "Mühür: ?-?-?" notu (emekli Mahzen + yerleşmemiş yankı)
- **Kanıt:** [journal_ui.gd:489-494](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/journal_ui.gd:489) her açılışta koşulsuz `Mühür: ?-?-?` + gövde "İzler balkondaki mercekte, **mahzendeki tablette ve yatakta**." ekler. Rakamlar `GameState.SEAL_CODE = "725"` ([game_state.gd:14](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/game_state.gd:14)).
- Rakam kaynakları: "7" yalnız `balcony_telescope` yankısı ([echo_manager.gd:61-75](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/echo_manager.gd:61)); "2"/"5" yalnız `awakening_crypt_pages` / `awakening_crypt_bed` göçü ([puzzle_manager.gd:61-64](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/puzzle_manager.gd:61)). **Hiçbir aktif sahne `balcony_telescope` yankısını yerleştirmiyor**, `awakening_crypt` emekli; `awakening_seal_echo_recall.gd` yalnız emekli `awakening_seal.tscn`'de.
- **Etki:** Her yeni oyuncu oyun boyunca asla dolmayan bir şifre bulmacası + var olmayan "mahzen"e yönlendiren metin görür (31 odada mahzen yok). Klasik "yarım kalmış bulmaca" hissi; ipucu güvenini zedeler.
- **Öneri:** Notu `has_seal_digit` herhangi biri true veya `awakening_memory_code` çözülmüşse göster; aksi halde hiç ekleme. Gövde metnini 31-oda kanonuna göre güncelle ya da tamamen emekli et.

### E3-F03 · P1 · `prep_status().weight/code` yeni oyunda asla true olmaz → Bekçi'nin çekirdekteki "güven teklifi" dalı ölü
- **Kanıt:** [ending_manager.gd:33-34](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/ending_manager.gd:33) `weight = is_solved("awakening_weight")`, `code = is_solved("awakening_memory_code")`.
  - `awakening_weight` yalnız `mark_solved` ile → `awakening_door_opened` bayrağı; aktif `awakening.tscn:214` onu yalnız `legacy_puzzle` olarak **okuyor**; [gate_blocker.gd:136-140](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/gate_blocker.gd:136) `_latch_solve` legacy'yi işaretlemiyor (yalnız listen + also_solve). Yeni oyunda kapı `awakening_corpse_plate` ile açılır; `awakening_weight` hiç çözülmez.
  - `awakening_memory_code`: hiçbir aktif odada `code_seal_base` yok (yalnız emekli `decay_catacombs.tscn` ve aktif `library_witness.tscn` başka id ile). `memory_seal.gd` hiçbir aktif sahnede yok.
- [keeper_controller.gd:748-760](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/keeper/keeper_controller.gd:748) güven teklifi `st["weight"] and st["code"]` ister → **yeni oyuncu için erişilemez** (diyalog, `add_vigil_trust(1)`, `Mode.INTIMACY` geçişi). Sadece v5 öncesi göç edilmiş eski kayıtlarda tetiklenir → eski/yeni oyuncu arasında anlatı farkı.
- **Ek sızıntı:** [journal_map.gd:13](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/journal_map.gd:13) Uyanış bölge mührü = `awakening_memory_code` → Harita'da Uyanış bölgesi mührü **yeni oyunda hiçbir zaman "kırıldı" görünmez** (diğer 5 bölge kırılabilir). [journal_ui.gd:484](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/journal_ui.gd:484) "Ağırlık" izi de `awakening_door_opened`'a bağlı → yeni oyunda asla görünmez.
- **Öneri:** `prep_status` koşullarını 31-oda eşdeğerlerine bağla (`awakening_corpse_plate`, `awakening_passage_rings`) veya dalı yeniden tasarla; Uyanış bölge mührünü `awakening_passage_rings`/`awakening_s_room` gibi erişilebilir bir id'ye taşı.

