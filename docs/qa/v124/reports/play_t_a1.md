# v1.24.0 Oyun Testi Raporu — `t_a1` (İlk Yarı: ODA 01–16 & ODA 01A)

## Kapsam ve Komutlar
- **Oynanan odalar (17 oda — ilk yarı 16 oda + ODA 16 giriş/dönüş):**
  `awakening` (01), `awakening_balcony` (02), `awakening_passage` (03), `awakening_vigil` (04), `awakening_s_room` (01A), `decay_vines` (05), `decay_weight` (06), `decay_greenhouse` (07), `decay_shilda_wall` (08), `decay_garden` (09), `library_hall` (10), `library_witness` (11), `library_clockroom` (12), `library_page` (13), `library_forbidden_wing` (14), `experiment_cells` (15), `experiment_intake` (16 giriş + geri dönüş).
- **Kullanılan komutlar (`~/.cache/trr_qa/copy/t_a1` kopyasında, `TORIMON_NO_AUTO_DIALOGUE=1` + gerçek `Input.parse_input_event` klavye & `InputEventScreenTouch`):**
  - `~/.cache/trr_qa/bin/trr t_a1 sync` & `import`
  - `~/.cache/trr_qa/bin/trr t_a1 test play_t_a1.gd` (Yeni oyundan ODA 01–07 tam oynanış, hareket/zıplama/atılma/ölüm/doğma/diyalog)
  - `~/.cache/trr_qa/bin/trr t_a1 test play_t_a1_p2.gd` (ODA 08–15 + ODA 16 giriş/dönüş + ODA 01A tam oynanış, 2/2 ruh düşmanı savaşı, Ruh Kesimi + 1. Mühür Parçası + Unutulanların Kitabı + S.'nin Günlüğü I–III, kayıt/yükleme bütünlüğü, dokunmatik Zıpla/Atıl)
  - `~/.cache/trr_qa/bin/trr t_a1 test play_t_a1_edge.gd` (15/15 ters yön kapı/spawn, `MAX_CORPSES=3` sonrası köprü & basamak koruması, `decay_vines` zıplayarak atlama engeli, `decay_weight` ters sıra & taş sürükleme, ODA 08 `CurseCloud` ele geçirme, `SealCode`/`PagePuzzle` iptal kilitleri)
- **Denenmeyenler:**
  - İkinci yarı odaları (`experiment_intake` içi bulmacadan `core` finaline kadar) — kapsam dışı.
  - Ekran dışı render (`trr shot`) ile görsel inceleme, ses/müzik miksi ve mobil cihazda gerçek çoklu dokunuş / kaydırma (sadece headless `InputEventScreenTouch` ile Zıpla ve Atıl düğmeleri doğrulandı; sanal joystick sürükleme ve dünyaya dokunarak etkileşim ayrıca çalıştırılmadı).
  - Başlık ekranı üzerinden "Kaydet ve Çık" / "Ana Menüye Dön" döngüsü (`SaveManager.save_game`/`load_game` doğrudan doğrulandı).

## Doğrulanan Temiz Alanlar (Hata Bulunmayan)
- **İlerleme ve kilitler:** ODA 01–15 arası tüm ana bulmacalar, kilitli/açık kapılar, yanlış deneme retleri, Shilda çatlak duvar karşılaşması (2 darbe + `MemorySealPoint`), 2/2 ruh düşmanı savaşı, Ruh Kesimi ve 1. Mühür Parçası kilitleri, ODA 01A (`awakening_s_room`) görünürlük/yetenek kilidi/dönüşü takılmadan çalıştı.
- **Yetenek ve eşya kalıcılığı:** Ölüm/yeniden doğma (`experiment_cells` diken ölümü) ve `save_game` → `load_game` sonrasında `ability_soul_slash=true`, `seal_shard_1=true`, `memory_book_taken=true`, `S.'nin Günlüğü 3/5`, `souls=2` eksiksiz korundu.
- **Geri dönüş ve ceset sınırı:** 15/15 geri dönüş kapısı (`experiment_intake` → `awakening`) hedef odanın sağ yarısında güvenli doğdu; `MAX_CORPSES=3` ceset temizliği sonrası `awakening_balcony` köprü kalası (`visible=true enabled=true`) korundu ve `awakening_passage` yüksek basamağında diken tekrar ölümle softlock'u engelledi.
- **Arayüz iptal ve dokunmatik:** `SealCode` "Vazgeç" ve `PagePuzzle` `KEY_BACK` sonrası `UiGate.Layer.NONE` temiz döndü; `InputEventScreenTouch` ile Zıpla (`57.3 px`) ve Atıl (`61.7 px`) çalıştı.

## Bulgular

### 1. `ORTA` · `decay_shilda_wall` (ODA 08) · Yeni Oyun'da ilk lanet bulutunda ele geçirme 7 oda başa atıyor ("Başla" ile tutarsız)
- **Yeniden üretme adımları:**
  1. Başlık ekranından "Yeni Oyun" (`SaveManager.new_game()`) ile başla; bu işlem `SAVE_PATH` (committed kayıt) dosyasına `awakening` `(120, 280)` yazar.
  2. ODA 01–07 boyunca ilerle (bu odalarda `MemorySealPoint` veya otomatik `commit_save()` yok; ilk mühür ODA 08'de çatlak duvarın arkasındaki `x=1180`'de).
  3. ODA 08 (`decay_shilda_wall`) içindeki oyunun ilk `CurseCloud` bölgesine (`x=340`) canlı yürüyüp ~2,2 sn bekle (lanet %100 → ele geçirme).
- **Beklenen / Olan:**
  - *Beklenen:* İlk kez karşılaşılan lanet bulutunda ele geçirme, oyuncuyu son güvenli yakın noktaya (ör. oda girişi ya da tutarlı bir committed noktaya) döndürmeli; "Başla" ile "Yeni Oyun" aynı davranmalı.
  - *Olan:* "Yeni Oyun" kaydında `CurseManager._reload_committed()` oyuncuyu 7 oda geriye, ODA 01 (`awakening`) `(120, 287)` konumuna atar (kalıcı bulmacalar korunur ve Harita hızlı yolculuğuyla dönülebilir, softlock değildir). Buna karşılık kayıtsız ilk açılışta ("Başla" → `session_menu.gd:78` `new_game()` çağırmaz) `SAVE_PATH` hiç oluşmadığından `_reload_committed()` uyarı basıp `resume` kaydına düşer ve oyuncuyu bulunduğu odada tutar.
- **Dosya:satır:** `scripts/autoload/save_manager.gd:121-155`, `scripts/ui/session_menu.gd:78-79`, `scenes/rooms/decay_shilda_wall.tscn:38,66`, `scripts/autoload/curse_manager.gd:186-225`.
- **Kanıt:**
  - `play_t_a1_edge.gd` (Yeni Oyun committed save): `[t_a1_edge] CurseCloud içinde ele geçirme tetiklendi=true (f=87, curse=100.0)` → `[t_a1_edge] ele geçirme sonrası: room=awakening pos=(120.0, 287.0) curse=50.0`
  - `play_t_a1.gd` (kayıtsız "Başla" akışı): `WARNING: Committed kayıt okunamadı — resume/yedek kayda düşülüyor (curse_manager.gd:190)` → `[t_a1] ele geçirme sonrası: room=decay_weight pos=(120.0, 288.0) curse=50.0`

### 2. `KÜÇÜK` · `decay_weight` (ODA 06) · Plakaya oturan taş, sağa yürünürken omuz itişiyle plakadan sürükleniyor
- **Yeniden üretme adımları:**
  1. ODA 06 (`decay_weight`) içinde `WeightStone`'u (`x=340`) sağa yürüyerek `PressurePlate` (`x=470`) üzerine oturt (`decay_weight_latch` canlı olur).
  2. Sağdaki `BloodThorn`'a (`x=640`) veya ölüm sonrası doğuş noktasından (`x=120`) açık `PathGate`'e (`x=740`) doğru taşın üstünden zıplamadan yürüyerek geç.
- **Beklenen / Olan:**
  - *Beklenen:* Taş plakaya oturduktan sonra oyuncu yanından sağa yürüyünce bulmaca bozulmamalı ya da taşın üstünden zıplama ihtiyacı açık olmalı.
  - *Olan:* `WeightStone` tek yönlü çarpışma + omuz itişi (`_walk_push_dir`, `absf(dx) <= 30.0`, `WALK_PUSH_FACTOR = 0.6`) kullandığından, oyuncu sağa yürürken taşı kendisiyle birlikte `x=658–713` konumuna sürükleyip plakadan düşürür ve `PathGate` tekrar kapanır. Taşın üstünden zıplayarak veya `ResetLever` (`x=190`) ile kurtulunabildiği için softlock değildir; ancak oda düzeni (doğuş `120` → taş `470` → diken `640` → kapı `740`) gereği oyuncu bu noktadan iki kez soldan sağa geçmek zorunda kalır.
- **Dosya:satır:** `scripts/world/weight_stone.gd:15,151-193`, `scenes/rooms/decay_weight.tscn:130-190`.
- **Kanıt:**
  - 1. koşu (`play_t_a1.gd`): `[t_a1] stone x=470.5 latch_live=true` → sağa yürüyüş sonrası `stone x=712.9 latch_live=false`
  - 2. koşu (`play_t_a1_edge.gd`): `[t_a1_edge] (a) stone on_plate=467.4 -> yürüyerek geçince=658.4 live=false` (üstünden zıplanınca `stone x=474.8 latch_live=true` ve ters sıra geçişi `x=813.8 latch_solved=true` doğrulandı).

## Şüpheler
- Yok. (İlk koşuda `awakening_s_room` ve `decay_shilda_wall` kaynaklı iki betik hatası ayıklanıp `play_t_a1_p2.gd` ile temiz doğrulandı ve ikisi de oyun hatası çıkmadı.)
