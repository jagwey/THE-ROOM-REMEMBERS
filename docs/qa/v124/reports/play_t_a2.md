# v1.24.0 Oyun Testi Raporu — `t_a2`

## Kapsam ve Koşulan Testler
- **Oynanan alan:** 2. yarıdaki 14 ana yol odası (`ODA 17 · experiment_circuit` → `ODA 30 · core`), Çekirdek savunması (`core_defense`), tam final akışı (`together` ve `apart`, hızlı olmayan gerçek zamanlı akış), finalden sonra başlığa dönüş, kayıt dosyası bütünlüğü ve final sonrası `Devam Et` akışı.
- **Giriş yöntemi:** Yalnız kopyadaki (`~/.cache/trr_qa/copy/t_a2/scripts/dev/`) betiklerden `Input.parse_input_event` (`InputEventKey`) ile gerçek yürüme, zıplama, atılma, kılıç kombosu, Ruh Kesimi, etkileşim, tuş takımı ve seçim girişleri; `TORIMON_NO_AUTO_DIALOGUE=1` ile tüm diyaloglar elle ilerletildi. Oda atlaması yalnız başlangıç noktasına geçmek için `TestMode.enable(false)` + `travel(...)` ile yapıldı; final ve kayıt testleri `TestMode` kapalıyken (`TORIMON_FORCE_TITLE=1`) gerçek `SaveManager.commit_save(&"final")` ve `return_to_title()` yolunda koşuldu.
- **Komutlar:**
  - `T=~/.cache/trr_qa/bin/trr`
  - `$T t_a2 sync` ve `$T t_a2 import`
  - `$T t_a2 test play_t_a2_rooms.gd` (ODA 17–22 tam geçti)
  - `$T t_a2 test play_t_a2_rooms_part2.gd` (ODA 23 tam geçti, ODA 24 bariyer+çukur saptandı)
  - `$T t_a2 test play_t_a2_rooms_part3.gd` (ODA 24–25 tam geçti, ODA 26 bulut taşması saptandı)
  - `$T t_a2 test play_t_a2_rooms_part4.gd` (ODA 26 doğrulama + ODA 27–30 + Çekirdek savunması)
  - `$T t_a2 shot play_t_a2_finale.gd -- --shot` (ekran dışı render + tam final `together` ve `apart` + başlık/kayıt/Devam Et + ekran görüntüleri)
- **Ne denenmedi:**
  - `.ogv` ara sahne video çözümü ve gerçek ses çıkışı (`TORIMON_TEST=1` sinematikleri kısaltır, `shot` `--audio-driver Dummy` kullanır).
  - Mobil dokunmatik sanal joystick / buton sürükleme jestleri (`InputEventScreenTouch`).
  - `ODA 01–16` arası odalar, `mirrors_1927` → `mirrors_shrine` geri yürüyüşü, `mirrors_labyrinth` sahte yansıma üstüne bilerek basma ve `core_defense` sırasında lanetin %100'e çıkması (ele geçirilme).

## Sorunsuz Çalışan Kritik Akışlar
- **Ters kontrol (`ODA 20 · mirrors_reverse`):** Girişte `invert_x=true` ve `MirrorFrame` açılıyor; ham `A`/`D` ve `A+X` atılması ters eksende doğru çalışıyor; ölüm+diriliş sonrası terslik korunuyor; geri (`experiment_quarantine`) veya ileri (`mirrors_gallery`) çıkışta anında kapanıyor.
- **Ayna odaları ve mekanikler:** `experiment_circuit` ve `mirrors_unbroken` Yankı Sunağı kayıt+tekrarları, `mirrors_gallery` taş itme + `PathGate`, `mirrors_labyrinth` görünmez platformlar + `BridgeThorn` köprüsü (dönüşte görünür kalıyor), `mirrors_1927` 9 siluet + `NightWalk` + `NightEcho`, `core_memory_vault` sıralı sütunlar, `core_bloom_garden` perde atılışı + seçim sorunsuz.
- **Çekirdek savunması (`ODA 30 · core`):** Odadan çıkınca temiz iptal, yenilgide oyuncu ölmeden/ceset bırakmadan HP 3/3 sıfırlanma, gerçek saldırı/Ruh Kesimi ile zafer, ruh akışı sırasında etkileşim koruması (`"Ruhlar hâlâ kristale akıyor."`), hazır halesi (`"Son Dokunuş"`) ve Shilda'ya 3 vuruşta ölümsüzlük/savuşturma temiz.
- **Final akışı, başlık ve kayıt bütünlüğü:** Hem `together` (73.7 sn, 13 aşama) hem `apart` (50.2 sn, 14 aşama + tekrar izlemede `Esc` ile jenerik atlama) eksiksiz tamamlanıp başlığa döndü (`UiGate=TITLE`, `EndingManager._locked=false`, `FinalSequence.is_running=false`, `Engine.time_scale=1.0`, artık overlay yok). Kayıt JSON'ı sağlam (`commit_reason="final"`, `game_completed=true`, `final_seal_broken=true`, `final_together` seçime uygun, `final_seen=true`), başlık kartında `BÖLÜM I SONU ✓` görünüyor, `Devam Et` sonrası `CoreCrystal` kırık (`frame=7`) kalıyor ve finali yeniden tetiklemiyor.

## Bulunan Hatalar

### 1. Orta · `ODA 19 · experiment_quarantine` (tüm `SoulEnemy` odaları) · Ruh Kesimi ile düşman öldürünce fizik sorgu flush hatası
- **Yeniden üretme adımları:** `ODA 19 · experiment_quarantine` (veya `SoulEnemy` bulunan başka bir oda) içinde bir `warden` veya `whisper` düşmanını kılıç yerine Ruh Kesimi (`Q`) ile öldür.
- **Beklenen / Olan:** `SoulSpark` hatasız doğmalı ve `Area2D` çarpışma/sinyali kurulmalı. Olan: `SoulSlashWave._touch` (`body_entered` fizik sinyali) içinden `SoulSpark.spawn_at` eşzamanlı `parent.add_child(spark)` çağırıyor; Godot her öldürmede 3 motor hatası (`set_monitorable` ve `area_set_shape_disabled` blocked while flushing queries) basıyor. Kıvılcım yine `step()` mesafe kontrolüyle toplanabiliyor ama `Area2D` kurulumu bozuluyor. (`clarity_spark.gd:31` aynı sorunu `call_deferred` ile çözmüş.)
- **Dosya:satır:** `scripts/world/soul_spark.gd:24`, `scripts/world/soul_spark.gd:33`, `scripts/world/soul_spark.gd:51` (çağıran: `scripts/autoload/soul_manager.gd:167` ← `scripts/world/soul_enemy.gd:408` ← `scripts/player/soul_slash_wave.gd:130`).
- **Kanıt:** `play_t_a2_rooms.gd` koşusunda `warden` ve `whisper` öldürmelerinde 2 kez tekrarlandı:
  - `ERROR: Function blocked during in/out signal. Use set_deferred("monitorable", true/false). at: set_monitorable ... [0] _ready (res://scripts/world/soul_spark.gd:33)`
  - `ERROR: Can't change this state while flushing queries. ... [0] _ready (res://scripts/world/soul_spark.gd:51)`

### 2. Orta · `ODA 30 · core` (ve `ODA 29 · core_bloom_garden`) · Final sonrası `Devam Et` yüklemesinde Shilda final öncesi durum ve repliklere dönüyor
- **Yeniden üretme adımları:** Finali (`together` veya `apart`) tamamlayıp başlık ekranına dön → `Devam Et` ile `ODA 30 · core` odasına gir → sağdaki Shilda'nın yanına (`x=760`) yürüyüp `E` ile konuş (isteğe bağlı olarak `core_bloom_garden` odasına dönüp `Reconcile` ile etkileş).
- **Beklenen / Olan:** `game_completed` sonrası kristal kırılmış (`frame=7`, `"Kristal sustu..."`) ve HUD `"Çekirdek sustu..."` derken Shilda final sonrası duruma uygun davranmalı (`apart` yolunda açık kapıdan çıkmıştı; `together` yolunda bağ kopmuştu). Olan: `place_for_room` ve `on_interact` `game_completed` bayrağını kontrol etmiyor; Shilda her iki dalda da `core` içinde `presence='present'`, `human_form=false`, `anim='observe'` olarak beliriyor ve kırık kristalin yanında final öncesi replik söylüyor: `together` dalında `"Kristal önümüzde. Hazırsan yaklaş."`, `apart` dalında `"Kristal orada. Yolunu kesmeyeceğim."`. (`core_bloom_garden`'daki `Reconcile` da `"Çekirdek kapısı açık."` / `"Kapı hemen ileride."` diyor.)
- **Dosya:satır:** `scripts/keeper/keeper_controller.gd:172-240`, `scripts/keeper/keeper_controller.gd:805-811` (ek: `scenes/rooms/core_bloom_garden.tscn:111-116`).
- **Kanıt:** `play_t_a2_finale.gd` ile hem `together` hem `apart` dallarında iki kez doğrulandı:
  - `INFO [FINALE:together:post_shilda] Keeper in core after game_completed: visible=true presence='present' human_form=false anim='observe' pos=(760.0, 288.0)`
  - `INFO [FINALE:together:post_shilda] Keeper interact lines in core after game_completed (together): ["Shilda: Kristal önümüzde. Hazırsan yaklaş."]`
  - `INFO [FINALE:apart:post_shilda] Keeper interact lines in core after game_completed (apart): ["Shilda: Kristal orada. Yolunu kesmeyeceğim."]`
  - Ekran görüntüsü: `~/.cache/trr_qa/data/t_a2/godot/app_userdata/The Room Remembers/qa/shots/t_a2_post_core_together.png` ve `t_a2_post_core_apart.png`

### 3. Küçük · `ODA 26 · core_threshold` · `CloudThornA` konumu lanet bulutu sınırına çok yakın (10 px)
- **Yeniden üretme adımları:** `ODA 26 · core_threshold` odasına gir, bulutun önündeki `CloudThornA` (`x=430`) üstüne yürüyüp etkileşim için dur.
- **Beklenen / Olan:** `ODA 19 · experiment_quarantine` odasındaki gibi (`CloudThorn` `x=440`, bulut sol kenarı `x=480`, 40 px güvenli pay) diken başında dururken buluttan lanet alınmamalı. Olan: `Cloud` merkezi `x=560`, genişliği `240` olduğu için sol kenar `x=440`; oyuncunun çarpışma kutusu yarı genişliği 9 px olduğundan `x >= 431` (dikenin hemen ortası/sağı) buluta temas edip saniyede `+50` lanet yazıyor.
- **Dosya:satır:** `scenes/rooms/core_threshold.tscn:157` (`CloudThornA`), `scenes/rooms/core_threshold.tscn:325-328` (`Cloud`).
- **Kanıt:** İki ayrı koşuda (`part3` ve `part4`) doğrulandı:
  - `BUG [ODA26:core_threshold] Standing at CloudThornA (x=426) takes CurseCloud damage! (12.0 -> 26.2)`
  - `INFO [ODA26:core_threshold] Standing directly on CloudThornA center (x=442.6): curse 0.8 -> 25.8`

### 4. Küçük · `ODA 24 · mirrors_shrine` · 3. bariyer ile çukur arası yalnızca 29 px; alışıldık yer atılması çukura düşürüyor
- **Yeniden üretme adımları:** `ODA 24 · mirrors_shrine` odasında Gölge Atılması'nı al; `Barrier1` (`x=540`) ve `Barrier2` (`x=640`) önünden (~25 px kala) yerden atılarak geç; aynı mesafeden (`x≈714`) `Barrier3` (`x=740`) içinden yerden atıl.
- **Beklenen / Olan:** Oyuncu bariyer sonrası güvenli zemine inip çukuru (`x=780..860`) atlayabilmeli ya da bariyer+çukur geçişi öngörülebilir olmalı. Olan: `Barrier3` (`729..751`) ile çukur (`780`) arasında yalnızca `29 px` zemin var; ~80–90 px taşıyan yer atılması oyuncuyu `x≈805` noktasına (doğrudan çukura) bırakıp öldürüyor. Softlock yok: `x≈686`'dan erken atılarak `x=776.6` kenarına konup geçilebiliyor, ancak 3.4 px pay oldukça dar.
- **Dosya:satır:** `scenes/rooms/mirrors_shrine.tscn:32`, `scenes/rooms/mirrors_shrine.tscn:96-99`.
- **Kanıt:** İki koşuda (`part2` ve `part3`) doğrulandı:
  - `INFO [ODA24:mirrors_shrine] After ground dash from x=714 through Barrier3 (740, pit starts 780): pos=(804.9773, 293.25) on_floor=false dying=false` (ardından çukur ölümü)
  - `INFO [ODA24:mirrors_shrine] After early ground dash from x=686 through Barrier3: pos=(776.5827, 288.0) on_floor=true dying=false`

### 5. Küçük · `ODA 27 · core_seal_chamber` · Delici Ruh Kesimi dalgası diyalog sonrası devam edip sonraki bağı tetikliyor
- **Yeniden üretme adımları:** `ODA 27 · core_seal_chamber` içinde `x≈320`'den sağa doğru `Bond2`'ye (`x=360`) sıra dışı Ruh Kesimi (`Q`) at, çıkan uyarı diyaloğunu kapat ve sola yürümeye başla (veya `x≈178`'den `Bond1`'i kesip diyaloğu kapat).
- **Beklenen / Olan:** Tek yanlış kesim tek uyarı vermeli; her bağ ayrı kesimle çözülmeli. Olan: Bağlarda `blocking=false` olduğu için `SoulSlashWave` kırılmayıp devam ediyor, ilk fısıltıda (`UiGate.pauses_world_threats()`) havada donuyor, oyuncu diyaloğu kapatınca ilerleyip `Bond3`'e çarpıyor ve yürüyüş ortasında aynı `"Bağ direniyor..."` diyaloğunu ikinci kez açıyor. Aynı etkiyle `Bond1` kesiminden kalan dalga diyalog kapandıktan sonra `Bond2`'yi de tek vuruşta kesebiliyor.
- **Dosya:satır:** `scripts/player/soul_slash_wave.gd:85`, `scripts/player/soul_slash_wave.gd:135-145`, `scenes/rooms/core_seal_chamber.tscn:349-369`.
- **Kanıt:** `play_t_a2_rooms_part4.gd` iki koşuda doğrulandı:
  - `INFO [ODA27:core_seal_chamber] Bond2 whisper: 'Bağ direniyor. Soldan başlayıp sırayla kesmek gerek.'`
  - `INFO [ODA27:core_seal_chamber] Delayed Bond3 whisper after Bond2 dismissed: 'Bağ direniyor. Soldan başlayıp sırayla kesmek gerek.'`
  - `OK [ODA27:core_seal_chamber] Severed core_seal_bond_1 (pos=(178.2223, 288.0))` → ardından tek dalga ile `Severed core_seal_bond_2 (pos=(178.2223, 288.0))`

## Şüphe
- Yok (tüm bulgular en az iki kez doğrulandı; betik kaynaklı zamanlama/konum hataları ayıklanıp rapora alınmadı).
