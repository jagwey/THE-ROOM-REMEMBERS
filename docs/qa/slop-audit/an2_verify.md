# AN2 Doğrulama Raporu (V2)

Denetlenen rapor: `docs/qa/slop-audit/an2_logic.md` (AN2, 27 bulgu).
Doğrulama tabanı: **HEAD `f5bf517`**. Headless testler `C:/tb/qa_verify` kopyasında koştu (kopya HEAD ile birebir aynı, `diff --strip-trailing-cr` ile kontrol edildi).
Not: Doğrulama sırasında çalışma ağacında başka bir ajanın commit edilmemiş düzeltmeleri vardı (echo_altar, blood_thorn, page_order_puzzle, mobile_input_manager vb.). Bu rapor **HEAD'i** değerlendiriyor, o düzeltmeleri değil.

Test script'leri (yalnızca kopyada, `C:/tb/qa_verify/scripts/dev/`): `v2_p0_verify.gd`, `v2_plate_walk.gd`, `v2_soul_resume.gd`, `v2_vine_carry.gd`, `v2_signal_leak.gd`.
Çalıştırma: `TORIMON_TEST=1 godot --headless --path C:/tb/qa_verify -s res://scripts/dev/<script>.gd`

## Özet tablo

| ID | AN2 | Karar | Düzeltilmiş | Gerekçe |
|---|---|---|---|---|
| AN2-001 | P0 | GERÇEK | P0 | Headless: başka odada 3 ölüm bellroom plaka cesedini kırpıyor; diken artık öldürmüyor, sınav adımı reddediliyor. Kalıcı kilit. |
| AN2-002 | P0 | KISMEN | P2 | Tap `interact_with` kayda olay yazmıyor (koşuldu), ama hiçbir oda yankının kol çekmesini zorunlu kılmıyor. Asıl engel V2-001. |
| AN2-003 | P0 | KISMEN | P2 | Grup/metot uyuşmazlığı gerçek, geri tuşu hiçbir şey yapmıyor (koşuldu); ancak panelde "Kapat" düğmesi var, kilit yok. |
| AN2-004 | P1 | GERÇEK | P1 | AN2-001 ile aynı kök neden (`solve_on_death` + kırpma). DrainPlate yalnızca ceset kabul ediyor; kırpılınca diken ölümü reddediyor. Ceset taşıma yan yolu var, o yüzden P0 değil. |
| AN2-005 | P1 | KISMEN | P2 | Devam Et'te ruh düşmanı doğmuyor (koşuldu: 0 ↔ 3). Ama karantina çıkışı ruhlara değil kasete bağlı; kilit iddiası yanlış, ruhlar opsiyonel. Odadan çıkıp girince düzeliyor. |
| AN2-006 | P1 | GERÇEK | P1 | `_on_dash` ham ekseni okuyor, `invert_x` uygulanmıyor; ters bölgede ileri yürürken dash geriye atıyor. Kaydırma kısmı abartılı (joystick boştayken kaydırma yönü tutarlı). |
| AN2-007 | P1 | GERÇEK | P2 | Dokunmatikte her Ruh Kesimi'nden önce bir kılıç vuruşu çıkıyor (+1.5 lanet), dash/skill bekleme süresi görünmez butonlara yazılıyor. Ancak basışta vuruş bilinçli tasarım; kilit ya da kayıp yok. |
| AN2-008 | P1 | KISMEN | P2 | Tek bool cutscene kilidi gerçek: kapı geçişi sürerken lanet 100 olursa geçiş sonu kilidi overlay sırasında açar. Pencere dar, etkisi geçici (zaten checkpoint'e yeniden yükleniyor). Çift kayıt/rebuild yalnızca israf. |
| AN2-009 | P1 | KISMEN | P2 | `evidence_id` boşken çözümde save yok (doğru). Ama Android arka plana geçişte (PAUSED/FOCUS_OUT) autosave var; kayıp yalnızca çökme ya da ani öldürmede, sonraki oda geçişine kadar. |
| AN2-010 | P1 | KISMEN | P2 | Koşuldu: çiçekli ceset taşınıp sarmaşığın yanına (x=630) bırakılınca yanmıyor; AN2'nin dediği gibi oda yeniden girişi de düzeltmiyor. Ama tasarım yolu (camda ölmek) ve odada herhangi bir yeni ölüm yakıyor; kilit yok. |
| AN2-011 | P1 | KISMEN | P2 | `set_ending(true)` gerçekten hiç çağrılmıyor; ama geri tuşu CUTSCENE/STORY katmanında menü açmıyor. Ara autosave olabilir, kristal yalnız `game_completed` ile kilitlendiği için final baştan yeniden oynar — softlock yok |
| AN2-012 | P1 | GERÇEK | P2 | Mühür görseli gizli ama kök düğüm görünür; dalga yedek taraması onu yakalar, `note_ability` çalışır. Hedef görünmez ama ulaşılabilir; sınav opsiyonel ve intro metni yeri söylüyor |
| AN2-013 | P1 | KISMEN | P2 | 3 world-flag okuması gerçekten ölü; ama `main.gd:182-183` `intro_completed` ile aynı anda `awakening_mystery_seen` yazıyor → koruma `pk` üzerinden çalışıyor. Hijyen |
| AN2-014 | P1 | KISMEN | P2 | 0.22 sn kilitsiz; ama ceset `note_safe_floor(anchor)` + `death_pos=safe` ile hep anchor'a düşer, çift ölüm `is_dying` ile engelli. Kalan: 3. dokunuş `_armed=true` bırakır |
| AN2-015 | P1 | GERÇEK | P1 | 5 alt iddianın 5'i de HEAD'de doğru. Dokunmatik yardım ve mühür ipucu ("Yıldız") Android oyuncusuna var olmayan düğmeyi anlatıyor; düzeltme yalnız metin |
| AN2-016 | P1 | GERÇEK | P2 | 5 olgu doğru; hiçbiri ilerlemeyi engellemiyor. HUD'da cevap verme (7,2,9 / üç,dokuz,altı) hata değil tasarım kararı → kullanıcıya sorulmalı |
| AN2-017 | P1 | YANLIŞ ALARM | — | Kapı zaten `"ability": "ability_shadow_dash"` istiyor (`main.gd:62`, `room_transition.gd:259,340`). Kalan 2 madde tasarım görüşü |
| AN2-018 | P2 | GERÇEK | P2 | Menü/Günlük ağacı duraklatmıyor (`paused` yok); sınav süresi menüde akar. Süre dolumu cezasız |
| AN2-019 | P2 | YANLIŞ ALARM | — | Headless: 3× `reload_current_scene` sonrası bağlantı sayıları sabit (pm.puzzle_solved=55, em.journal_updated=1). Godot 4 lambda bağlantısını sahibi silinince koparıyor |
| AN2-020 | P2 | GERÇEK | P2 | `mark_room_visited(&"awakening")` 3 yerden; `room_ambient` ilk-ziyaret dalını kaçırabilir. ROOM_DEFS çiftliği bakım riski (16 sayısı doğrulanmadı) |
| AN2-021 | P2 | GERÇEK | P2 | `_bootstrap_extra_rooms` çağıranı yok; `from_mirror` hiçbir yerde okunmuyor. Ölü kod |
| AN2-022 | P2 | GERÇEK | P2 | `return` sonrası ölü bloklar; HUD `corner` hep false (596-597 aynı ifade). Ölü kod |
| AN2-023 | P2 | KISMEN | P2 | 6 dünya bayrağı **yazılıyor** (iddia yanlış; bazıları yalnız yazılıp okunmuyor). 7 `*_open` `open_flag` gerçekten hiç yazılmıyor |
| AN2-024 | P2 | GERÇEK | P2 | `load_committed` üretimde çağrılmıyor (yalnız 10 dev script); `CurseManager._reload_committed` ayrı yol |
| AN2-025 | P2 | GERÇEK | P2 | 10 audit'in hiçbiri HEAD `Run-Audit.ps1`'de geçmiyor |
| AN2-026 | P2 | GERÇEK | P2 | `e2e_runner` v1.3.0 başlığı, "30 Rooms", summary'de 4 audit `code=0 fails=1` sahte-pozitif |
| AN2-027 | P2 | GERÇEK | P2 | Kapsam boşlukları doğru; ama "3 P0 kaçtı" çerçevesi şişkin: doğrulanan tek P0 AN2-001 |
<!--ROWS-->

### Sayım

| Karar | Adet | Bulgular |
|---|---|---|
| GERÇEK | 15 | 001, 004, 006, 007, 012, 015, 016, 018, 020, 021, 022, 024, 025, 026, 027 |
| KISMEN | 10 | 002, 003, 005, 008, 009, 010, 011, 013, 014, 023 |
| YANLIŞ ALARM | 2 | 017, 019 |

AN2 ağırlıkları: 3 P0 / 14 P1 / 10 P2 → düzeltilmiş: **1 P0 / 3 P1 / 21 P2 / 2 düşürüldü**. Ayrıca AN2'nin kaçırdığı **V2-001 (P1, P0 adayı)**.

### Düzeltilecek onaylı P0/P1 listesi (öncelik sırasıyla)

1. **AN2-001 · P0** · bellroom diken + ceset kırpma softlock'u.
2. **V2-001 · P1 (P0 adayı)** · `echo_switch` plaka şekli oyuncu/ikizi 0.006 px ile kaçırıyor → `cs.position = Vector2(0, -14)`.
3. **AN2-004 · P1** · `decay_cistern` DrainThorn `solve_on_death` → tscn'den satırı kaldır.
4. **AN2-006 · P1** · `player_controller.gd:668` `_on_dash` `invert_x` uygulamıyor → tek satır.
5. **AN2-015 · P1** · Dokunmatik yardım metni ve `soul_seal.gd:119` "Yıldız ya da Q" → `control_name()` ile metin düzeltmesi (+ 4 nook metni, PLAY_TR `Q / C`).

Kullanıcı kararı gereken: AN2-016/3 (HUD hedefinde bulmaca cevabı: hata mı, erişilebilirlik tercihi mi?).


---

## AN2-001 · bellroom softlock · GERÇEK · P0

**Kod:**
- `corpse_manager.gd:94-149` `_trim_excess`: ilk döngü, aktif oda dışındaki `anchored/anchoring` cesedi **çözülü olup olmamasına bakmadan** önce kırpar.
- `blood_thorn.gd` `on_interact`: `if PuzzleManager.is_solved(puzzle_hint) or PuzzleManager.is_live(puzzle_hint): say(solved_line); return`. `solve_on_death` ile `awakening_bellroom_corpse` kalıcı çözülü olduğu için diken bir daha öldürmez.
- `echo_trial.gd` `handle_step`: `hold_live` içindeki id `is_live` değilse `_flash(hold_line)` yapar ve adımı reddeder.
- Bellroom'da başka ölüm kaynağı yok: çukur yok, MemoryHazard yok, keeper yok, hazard yok. Tek kapı x=40.

**Çalıştırma (`v2_p0_verify.gd`):**
```
after corpse on plate: corpses=1 live(bell_corpse)=true solved(bell_corpse)=true
corpse0 anchored=true anchoring=true plate=awakening_bellroom_corpse room=awakening_bellroom
after 3 deaths elsewhere: corpses=["awakening_vigil", "awakening_vigil", "awakening_vigil"]
bellroom corpse survives=false
back in bellroom: live(bell_corpse)=false solved(bell_corpse)=true
thorn x2: is_dying=false armed=false deaths_delta=0
trial begin=true progress_after_correct_step=0 active=true
```
Ana oda bulmacası çözülü kalıyor, yani ana ilerleme kilitlenmiyor. **Kilitlenen yalnızca bellroom Yankı Sınavı (6 sınavdan biri) ve sınav sayacı.** "Tüm sınavlar" hedefi olduğu için P0 kalıyor; ana hikâye açısından ise P1 sayılabilir. Kayıt/yükleme sonrası da kalıcı (corpses ve solved kaydediliyor).

Ek gözlem: `echo_trials_audit.gd:~183/~245` hold'u `pm.set_live(hold, true)` ile elle yakıyor. Audit gerçek ceset akışını hiç sınamıyor. AN2'nin "audit hile yapıyor" iddiası doğru.

**Düzeltme önerisi (AN2'den daha küçük):**
1. `blood_thorn.gd` ret koşulu: `hold_corpse` olmayan dikenlerde `is_solved` yerine yalnızca `is_live(puzzle_hint)` kontrol edilmeli. Böylece plaka boşsa diken yeniden öldürebilir. Tek satırlık değişiklik. `solve_on_death` ana bulmacayı yine çözülü tutar.
2. Ya da `_trim_excess` ilk döngüsü, `anchor_plate` bir `echo_trial.hold_live` listesinde olan cesetleri atlamalı. Daha karmaşık, sınav listesini CorpseManager'a sızdırır.
→ Öneri: (1). AN2-004 ile aynı kök neden (decay_cistern), aynı düzeltme ikisini de kapatır. Regresyon testi gerçek akışla yapılmalı: `record_corpse_at` → başka odada 3 ölüm → dikenle yeniden öl → `is_live` true.

---

## AN2-002 · dokunmatik interact EchoAltar'a kaydedilmiyor · KISMEN · P0 → P2

**Kod:** `player_controller.gd:798` `interact_with(target)` yalnızca `_chosen_target` atayıp `_on_interact()` çağırır, `MobileInputManager.interact_pressed` yaymaz. `echo_altar.gd` `_start_recording` yalnızca bu sinyali dinler (`_on_rec_interact`). Dokunmatikte HUD kılıç düğmesi `press_interact` yalnızca ceset bırakma modunda (`_action_drop`) çağrılır; dünyaya dokunma `_resolve_world_tap` → `interact_with` yolunu kullanır.

**Çalıştırma (mirrors_dual, oyuncu kolun yanında, kayıt açık):**
```
tap interact_with(lever): rec=true events 0->0 lever_active=true
keyboard press_interact: rec=true events 0->1
```
Bulgu gerçek: dokunmatikte yankı hiçbir zaman kol çekmez.

**Neden P0 değil:**
- Yankı kolu (`"echo_lever"`) gereken odalar experiment_circuit, experiment_observation ve mirrors_dual. Her birinde kolu oyuncu kendisi çekebiliyor (`echo_switch.on_interact` → `_pull`). Tasarım da yankının plakada beklemesi, oyuncunun kolu çekmesi şeklinde (circuit intro: "Yankın orada kalır; sen kristale koş").
- mirrors_dual: kol 6 sn aktif kalıyor. Plaka gereksinimi ceset ile de sağlanabiliyor (aşağıdaki V2-001'e bakın).
- Gerçek engel bu değil, **V2-001**: yankı plakaları oyuncuyu ve ikizi hiç algılamıyor.

**Düzeltme önerisi:** `interact_with` içinde `_on_interact()` sonrasında kayıt dinleyicilerine haber vermek gerekiyor. En küçük çözüm: `echo_altar` grubunda kayıt yapan sunağa `notify_player_interact()` çağırmak. Sinyali yaymak ise önerilmez, çünkü player da `interact_pressed`'i dinlediği için çift etkileşim olur. Çalışma ağacındaki başka ajan zaten `notify_player_interact` + kare tekrarı koruması eklemiş; yön doğru.

---

## AN2-003 · Android geri tuşu PageOrderPuzzle'ı kapatmıyor · KISMEN · P0 → P2

**Kod:** `mobile_input_manager.gd:212-214` `"page_puzzle"` grubunu ve `close_puzzle()` metodunu arıyor. Sahnede ise `library_page.tscn:51` grubu `"library_page_puzzle"`, kapatma metodu `page_order_puzzle.gd:70` `_hide_puzzle()`. Panel açıkken `UiGate` STORY katmanında; `_is_gameplay_back` false döner, `session_menu.handle_back()` hiçbir dala girmez. Sonuç: geri tuşu hiçbir şey yapmaz. `quit_on_go_back=false`, yani uygulama da kapanmaz.

**Çalıştırma (library_page):**
```
puzzle=true in_group_page_puzzle=false has_close_puzzle=false
opened: visible=true layer=1
after back #1: visible=true layer=1
after back #2: visible=true layer=1 menu_open=false
after Kapat: visible=false layer=0
```
**Neden P0 değil:** `page_order_puzzle.gd:39` panelde dokunulabilir bir "Kapat" düğmesi var (`_btn(..., "Kapat", _hide_puzzle)`) ve test bu yolun katmanı NONE'a döndürdüğünü gösteriyor. Softlock yok; Android geri tuşu sözleşmesi bozuk (UX).

**Düzeltme önerisi:** İki satır. `"page_puzzle"` → `"library_page_puzzle"` ve `close_puzzle` → `_hide_puzzle`. Ya da `page_order_puzzle.gd`'ye `func close_puzzle(): _hide_puzzle()` eklenip grup adı düzeltilir. `_verifying` sırasında kapatma engellenmeli.


---

## AN2-004 · decay_cistern DrainThorn kırpma sonrası ölümü reddediyor · GERÇEK · P1

**Kod zinciri (HEAD):**
- `decay_cistern.tscn:148-155` DrainThorn: `puzzle_hint=decay_cistern_drain`, `solve_on_death=["decay_cistern_drain"]`, `hold_corpse` yok.
- `blood_thorn.gd:152` `is_solved(puzzle_hint) or is_live(puzzle_hint)` ise "Diken durdu; tahliye plakası bedeni tutuyor." deyip döner. `blood_thorn.gd:186-193` ölümde `mark_solved` + save.
- `decay_cistern.tscn:131-135` DrainPlate `accept_player=false`, `accept_stone=false` (yalnızca ceset). `drain_link.gd:14-16` plaka → `water.set_drain`. `water_level.gd:94-95` seviye 0 yalnızca `drain_open` iken. `page_pickup.gd:64-68` Page1 `need_level=0`.
- `CorpseManager._trim_excess` aktif oda dışındaki cesedi önce kırpar (AN2-001'de headless kanıtlandı: `survives=false`).

**İzleme:** Diken → ölüm → `decay_cistern_drain` kalıcı solved. Page1 alınmadan çıkış + başka odada 3 ölüm → plaka cesedi kırpılır → dönüşte plaka boş, `is_live=false` ama `is_solved=true` → diken reddeder. Bu, AN2-001'de koşturulan kod yolunun birebir aynısı (aynı `on_interact` dalı); ayrıca koşturmadım.

**Yan yol:** Oyuncu odada başka bir ölümle (ör. 560-720 çukuru) ceset bırakıp `corpse.gd:124 pick_up` ile plakaya taşıyabilir. Var ama sezgisel değil. AN2'nin P1 sınıflaması doğru.

**Ek tespit:** `decay_cistern_drain` solved durumunu diken dışında hiçbir şey okumuyor (grep: yalnızca tscn ve `phase2_rooms_audit.gd`). Yani `solve_on_death` burada yalnızca ret kilidi üretiyor, başka işe yaramıyor.

**Düzeltme önerisi:** En küçük ve güvenli çözüm sahne değişikliği: DrainThorn'dan `solve_on_death` satırını kaldırmak. Bu durumda diken yalnızca `is_live` iken (plaka basılıyken, `pressure_plate.gd:129` `set_live`) reddeder. `phase2_rooms_audit.gd:1948-1950` bu kurulumu kontrol ediyorsa audit de güncellenmeli. Genel çözüm (AN2-001 ile ortak): `blood_thorn` ret koşulunda `hold_corpse` olmayan dikenler için `is_solved` yerine yalnızca `is_live` kullanmak.

---

## AN2-005 · `apply_initial_room` ruh düşmanlarını kurmuyor · KISMEN · P1 → P2

**Kod:** `room_manager.gd:444` `enter_room` içinde `SoulManager.ensure_room` var. `room_manager.gd:514-558` `apply_initial_room` içinde yok. `soul_manager.gd` başka bir sinyale bağlanmıyor (grep: tek çağıran `room_manager.gd:444`). `main.gd:144` Devam Et yolu `apply_initial_room` kullanıyor.

**Çalıştırma (`C:/tb/qa_verify/scripts/dev/v2_soul_resume.gd`):**
```
V2 resume experiment_quarantine enemies=0
V2 enter experiment_quarantine enemies=3
V2 resume library_hall enemies=0
V2 enter library_hall enemies=2
```
Hata gerçek.

**Abartılan kısım:** "experiment_quarantine çıkışı açılamaz" iddiası yanlış. `experiment_quarantine.tscn:20` çıkış kapısı `req: experiment_quarantine_done` istiyor; bu da kasetteki kaydı dinleyince açılıyor (`experiment_quarantine.tscn:54 solve_puzzle`). Ruhlarla ilgisi yok. Ruhlar opsiyonel; yalnızca `final_sequence.gd:149-151` `souls_all` dalını etkiliyor. Odadan çıkıp geri girince düşmanlar doğuyor. Kalıcı kayıp ya da kilit yok, kafa karışıklığı var.

**Düzeltme önerisi:** AN2'nin önerisi doğru ve güvenli. `apply_initial_room` içinde `_setup_m3_mechanics` satırının yanına `SoulManager.ensure_room(room_id, root)` eklenmeli. `ensure_room` idempotent (`_find_enemy` / `_find_spark` kontrolü), çift doğurma riski yok.

---

## AN2-006 · Dash `invert_x`'i yok sayıyor · GERÇEK · P1

**Kod:** `player_controller.gd:281-283` yürüyüşte `if invert_x: axis.x = -axis.x`. `player_controller.gd:668` `_dash_dir`, `MobileInputManager.get_move_axis().x`'i ham okuyor. `get_move_axis` dosyada yalnızca bu iki yerde okunuyor. `invert_x`'i yalnızca `control_invert.gd:38` açıyor; bu düğüm yalnızca `mirrors_reverse` ve `mirrors_inverse_hall` sahnelerinde var.

**İzleme:** Ters bölgede oyuncu sağa gitmek için sola basar (ham -1). Yürüyüş +1, yüz sağa. Dash: `signf(-1) = -1`, sonra `face_direction(-1)`. Noroi sola, yani geriye atılır. Statik olarak kesin, koşturmaya gerek görmedim.

**Kaydırma kısmı (`hud_controller.gd:874-876`):** Joystick boştayken kaydırma yönüne dönüp dash atıyor; bu tutarlı, ekrandaki yönle eşleşiyor. Joystick basılıyken kaydırma yönü yok sayılıyor ve ham eksen kullanılıyor. Sorun yine yukarıdaki ham eksen hatası, kaydırmaya özgü değil.

**Ağırlık:** Sonuç ölüm (yeniden doğuş), kilit ya da kayıt kaybı değil. Yalnızca 2 odada görülüyor. P1 sınırda, P2'ye de inebilir; kontrol güveni kırdığı için P1'de bıraktım.

**Düzeltme önerisi:** Tek satır: `var mx := MobileInputManager.get_move_axis().x` ardından `if invert_x: mx = -mx`, `_dash_dir` bunu kullansın. Kaydırma tarafına dokunmaya gerek yok.

---

## AN2-007 · Dokunmatik kılıç basışta vuruyor, bekleme süresi görünmüyor · GERÇEK · P1 → P2

**Kod:**
- `hud_controller.gd:648-653` basışta `press_attack()`. `hud_controller.gd:676-680` bırakışta, şarj dolmuşsa `press_skill()`. Yani her dokunmatik Ruh Kesimi = 1 vuruş + 1 kesim.
- `player_controller.gd:652` vuruş başına `CURSE_PER_SWING = 1.5`. `_on_skill` (`player_controller.gd:544-557`) lanet eklemiyor. PC'de `Q` ile kesim 0 lanet, dokunmatikte 1.5. Asimetri gerçek.
- `player_controller.gd:599-600` bekleme süresini `&"dash"` ve `&"skill"` düğmelerine yazıyor. `hud_controller.gd:593-595` dokunmatikte bu düğmeler gizli. `&"attack"` için `set_button_cooldown` çağrısı hiç yok (grep). Bekleme halkası dokunmatikte görünmüyor.

**Abartılan kısım:** `hud_controller.gd:649` yorum satırı: "Basışta hemen vuruş (gecikmesiz)". Bu bilinçli bir tepki hızı kararı. Shilda'ya yanlışlıkla vurma senaryosu mümkün ama oyuncu konumuna bağlı; tetikleyici kısa bir vuruş. Sonuç lanet artışı, kilit ya da kayıt kaybı değil. P2 yeterli.

**Düzeltme önerisi:** AN2'nin "vuruşu bırakışa taşı" önerisi her normal vuruşa gecikme ekler ve bilinçli tasarımı bozar, önermiyorum. Daha küçük çözüm iki parçalı:
1. Şarj eşiği aşılırsa ilk vuruşun lanetini ekleme. Ör. vuruş lanetini `_attack_timer` sonunda ekle ve `release_attack` şarjlı kesime dönüştüyse atla. Ya da HUD şarja geçince `player.cancel_swing_curse()` çağırsın.
2. `_push_hud_cooldowns` dokunmatik modda skill oranını `&"attack"` anahtarına da yazsın. `set_button_cooldown` zaten `btn_interact.cooldown`'a aktarıyor (`hud_controller.gd:900-903`).

---

## AN2-008 · Ele geçirme ve geçiş yarışı, tek bool cutscene kilidi · KISMEN · P1 → P2

**Kod:**
- `ui_gate.gd:83-99` `set_cutscene` tek anahtar (`_pause_refs[&"cutscene"]`), sayaç değil.
- Yazanlar (grep): `curse_manager.gd:124/142/211`, `room_transition.gd:385/425` ve `reset_transition_lock` (`:51`), `room_manager.gd:387/419`, `final_sequence.gd`, `save_manager.gd:59`, `session_menu.gd:455`, `eye_open_intro.gd`.
- Kapı yalnızca `on_interact` ile başlıyor (`room_transition.gd:325-326`). Ele geçirme sırasında katman CUTSCENE olduğundan yeni geçiş başlatılamıyor. AN2'nin "ele geçirme sırasında kapı tetiklenir" yolu kapalı.

**Gerçek kalan yol:** Geçiş önce başlar (cutscene=true), fade sırasında lanet 100'e ulaşır. Örneğin `add_curse` sis/alan kaynaklı; geçiş sırasında engellenmiyor (`curse_manager.gd:50`, yalnızca `possessing`/`is_dying` kontrolü var). `_begin_possession` cutscene=true der (zaten true, etkisiz). Geçiş biter, `set_cutscene(false)` der, overlay oynarken girdi açılır. `overlay.play` bitince `_reload_committed` oyuncuyu checkpoint'e taşır, sonra `set_cutscene(false)`. Sonuç: birkaç saniyelik kontrol sızıntısı. Kalıcı yanlış oda, kayıt bozulması ya da kilit yok. Yanlış oda iddiası da zayıf: `_reload_committed` geçişten sonra çalışıp checkpoint odasına götürüyor.

**3. madde (`_reload_committed`):** `enter_room(room, &"checkpoint", false)` ardından `respawn_at(pos)`. Gereksiz tekrar (çift `rebuild_world_corpses` + `save_game`) gerçek, ama bir hata değil. `respawn_at(pos)` `_clear_of_joystick` sınırını atlıyor; ancak `pos` checkpoint'in kendisi ve checkpoint'ler oynanış sırasında zaten güvenli zeminde alınıyor. Risk düşük.

**Koşturmadım:** Zamanlama penceresi dar ve sis zamanlaması gerektiriyor; statik izleme yeterli.

**Düzeltme önerisi:** Ref-count'a geçmek geniş bir değişiklik. En küçük çözüm: `room_transition.gd` geçiş sonu ve `reset_transition_lock`, `room_manager.gd:419` için `if not CurseManager.possessing: UiGate.set_cutscene(false)`. Ele geçirme kendi sonunda zaten false yapıyor. İsteğe bağlı: `add_curse` geçiş sırasında (`is_transitioning()`) erteleme. `_reload_committed` sadeleştirmesi P3/temizlik.

---

## AN2-009 · SequenceShrine çözümü hemen kaydetmiyor · KISMEN · P1 → P2

**Kod:** `sequence_shrine.gd:65-74` çözümde `mark_solved` + `_add_evidence()`. `sequence_shrine.gd:96-98` `evidence_id == ""` ise erken dönüyor, `save_game()` çağrılmıyor. `PuzzleManager.mark_solved` (`puzzle_manager.gd:56-66`) yalnızca belleği güncelliyor. `puzzle_solved` dinleyicilerinde save yok (grep). Altı odanın tscn'sinde `evidence_id` 0 kez geçiyor. İddia doğru.

**Abartılan kısım:** "Android arka plan öldürmesi" senaryosu büyük ölçüde korunuyor. `mobile_input_manager.gd:178-181` `NOTIFICATION_APPLICATION_PAUSED` → `_autosave_and_pause`, `FOCUS_OUT` → `_autosave_only`, ikisi de `_try_autosave` → save. Uygulama arka plana atılınca önce kayıt yazılıyor. Kayıp yalnızca gerçek çökme ya da bildirim gelmeden süreç öldürülürse oluşuyor; o da bir sonraki kapı/checkpoint kaydına kadarki ilerleme. Kısa bir sıralı bulmacayı yeniden çözmek gerekir. Rahatsız edici ama P2.

**Düzeltme önerisi:** AN2'nin önerisi doğru ve güvenli: çözüm bloğunda (`sequence_shrine.gd:66-74`) koşulsuz `SaveManager.save_game()`. `_add_evidence` içindeki save kalabilir (ikinci save'i önlemek için `_add_evidence` sonundaki çağrı kaldırılıp çözüm bloğuna taşınabilir, `_repeat_clue` yolu için de bir save gerekir).

---

## AN2-010 · Taşınıp bırakılan çiçekli ceset sarmaşığı yakmıyor · KISMEN · P1 → P2

**Kod:** `vine_gate.gd:25,51` `_check_burn` yalnızca `_ready` (deferred) ve `CorpseManager.corpses_changed` ile çalışıyor. `corpses_changed` tek bir yerde yayılıyor: `corpse_manager.gd:58` (yeni ceset kaydı). `corpse.gd:711-717 _persist_position` sinyal yaymıyor. `mark_flower_on_corpse` (`corpse_manager.gd:176`, keeper'dan) da yaymıyor.

**Çalıştırma (`C:/tb/qa_verify/scripts/dev/v2_vine_carry.gd`):** decay_vines'te `flower_in_hand=true` ile x=200'de ceset kaydı. `pick_up` ile alıp sarmaşığın (x=650, `burn_radius=64`) yanına bırakma. Sonra decay_garden'a gidip geri dönme. FloorHazard testte kapatıldı; ilk denemede oyuncu cama değip öldü ve o ölüm sarmaşığı yaktı, bu da aşağıdaki kurtarma yolunu kanıtlıyor.
```
V2 after_record_far solved=false
V2 after_drop corpse_x=630 solved=false deaths_delta=0
V2 after_reenter solved=false
```
**Düzeltme notu (AN2'nin hatası):** "Odayı terk edip geri dönerse yanar" iddiası yanlış. Oda düğümleri kalıcı; yeniden girişte `_ready` tekrar çalışmıyor. Yalnızca oyun yeniden yüklenince yanar.

**Neden P1 değil:**
- Tasarım yolu çalışıyor: `campaign_objectives.gd:9` "Çiçeği al, kırık camda öl; çiçekli cesedin sarmaşığı yakar." FloorHazard (590) `CorpseDrop` +32 → ceset x≈622, yarıçap içinde. Ölüm `corpses_changed` yayar ve yanar.
- Çiçekli cesedi uzağa düşürmenin pratik yolu az: odadaki tek ölümcül tehlike sarmaşığın dibinde.
- Taşıma yolunda bile oyuncu odada herhangi bir şekilde bir kez daha ölürse (ör. cama basarsa) yeni kayıt sinyali bırakılmış cesedi görüp yakıyor (ilk koşuda kanıtlandı).

Yine de tabela (`decay_vines.tscn:156` "Çiçeği al, bedeni sarmaşığa taşı.") tam bu yolu öğretiyor ve sessizce başarısız oluyor. P2.

**Düzeltme önerisi:** `corpses_changed`'i `_persist_position`'dan yaymak geniş etki yaratır (HUD, diğer dinleyiciler, sık save sırasında). Daha küçük ve yerel çözüm: `vine_gate.gd`'nin zaten var olan `_process`'inde, çözülmemişken ~0.5 sn aralıkla `_check_burn()`. Alternatif olarak CorpseManager'a ayrı bir `corpse_moved` sinyali eklenip yalnızca `vine_gate` bağlanabilir.

---

## AN2-011 · Final sırasında `UiGate.set_ending(true)` yok · KISMEN · P2

**Kanıt (HEAD f5bf517):**
- `set_ending(true)` repo'da hiç çağrılmıyor; yalnız `false` çağrıları var (`ending_manager.gd:52,70`, `save_manager.gd:44`). İddianın bu kısmı doğru.
- Final, `core_crystal.gd:32` → `EndingManager.trigger` → `FinalSequence.play` ile oynuyor; `final_sequence.gd:67` `set_cutscene(true)`, `_say` STORY katmanını açıp kapıyor, `_finish` (`:480-483`) `game_completed` + `commit_save(&"final")` + `set_cutscene(false)`.
- **Geri tuşu:** CUTSCENE/STORY katmanında `session_menu.handle_back` hiçbir dala girmez; `open_menu` yalnız NONE/JOURNAL'da açılır. AN2'nin "oyuncu finalde menü açıp müdahale edebilir" iddiası **yanlış**.
- **Autosave:** `_try_autosave` (`mobile_input_manager.gd:311-331`) yalnız `is_dying`, ENDING katmanı ve possessing/transition'a bakar. Finalde uygulama arka plana atılırsa ara durum (`final_seal_broken`, `x_revealed`, `final_together`) kaydedilir. Bu gerçek.
- **Sonucu:** `core_crystal.on_interact` yalnız `game_completed` ile kapanıyor (`:19`), `final_seal_broken`/`x_revealed` tetiklemeyi engellemiyor. Ara kayıttan Devam Et → kristale dokununca final baştan yeniden oynar. Softlock ya da kayıp yok; en kötü ihtimal final sahnesinin tekrar izlenmesi.

**Karar:** KISMEN. Eksik kilit gerçek, etkisi kozmetik → P2.

**Düzeltme (küçük ve güvenli):** `ending_manager.trigger` içinde `FinalSequence.play` öncesi `UiGate.set_ending(true)` (bitiş satırı zaten `false` yapıyor). Böylece `_try_autosave` ENDING katmanında atlar. Geri tuşu için ek bir şey gerekmez. Dikkat: `set_ending(true)` öncesi `_say`'in STORY katmanı ile çakışıp çakışmadığını (UiGate öncelik sırası) bir smoke ile doğrulayın.

---

## AN2-012 · core_last_record sınavında mühür görünmez · GERÇEK · P2

**Kanıt:**
- `soul_seal.gd:126-133` `_open` yalnız `_vis` (görsel çocuk) gizler ve şekli kapatır; `LastSeal` kökü (`StaticBody2D`, `core_last_record.tscn:116`, x=700) görünür kalır.
- `soul_slash_wave.gd:43-48` yedek tarama `t.is_visible_in_tree()` ile kökü kontrol eder → kök görünür olduğundan |dx|<24 içinden geçen dalga `receive_soul_slash` çağırır → `soul_seal.gd:85-89` çözülmüş olsa da önce `note_ability(&"soul_slash")` bildirir. Yani adım **tamamlanabilir**, "tesadüf" değil tasarlanmış yedek yol.
- Sınav (`EchoTrial`, `tscn:211-224`) bir Yankı Sınavı ödülü; ilerleme kapısı değil (`RoomManager` kritik yol `trial_core_last_record` istemiyor).
- `intro_line` "Veda'dan önce mührü yeniden kesmeliyim" diyor ve oyuncu mührü aynı odada az önce kesmişti; konum tahmin edilebilir.

**Karar:** GERÇEK (ekranda hedef yok, 90 sn baskı altında belirsiz), ama opsiyonel içerik ve çözülebilir → P2.

**Düzeltme (daha küçük):** `_open(false)` yolunda `_vis.visible=false` yerine sınav aktifken soluk iz bırakmak: `EchoTrial` başlarken `ability_kind==&"soul_slash"` ise gruptaki çözülmüş `soul_seal`'larda `_vis.visible=true; _vis.modulate.a=0.25`, bitişte geri. AN2 önerisiyle aynı yön; ek çarpışma açmaya gerek yok (yedek tarama zaten yakalıyor).

---

## AN2-013 · memory_hazard world/story flag karışıklığı · KISMEN · P2

**Kanıt:**
- `memory_hazard.gd:63-69`: `pk.awakening_mystery_seen`, `pk.pocket_watch_seen` + 3 `get_world_flag` okuması. `intro_completed` gerçekten story flag (`main.gd:182`); `pocket_watch_seen`/`awakening_mystery_seen` hiçbir yerde world flag olarak yazılmıyor → 3 world-flag okuması ölü. Bu kısım doğru.
- Ancak `main.gd:182-183` `intro_completed` story flag'ini **aynı blokta** `player_progress_knowledge["awakening_mystery_seen"]=true` ile yazıyor; `main.gd:237` ve `keeper_controller.gd:761` de aynı anahtarı yazıyor. `save_manager.gd:630-637` de türetmeyi pk'dan yapıyor.
- Dolayısıyla "intro tamamlandı" durumunda `mystery_ok` her zaman pk üzerinden `true` olur. AN2'nin "koruma hiç çalışmaz" sonucu **yanlış**.

**Karar:** KISMEN. Ölü kod gerçek, davranış hatası yok → P2 (hijyen).

**Düzeltme:** 67-69. satırları silmek ya da tek `GameState.has_story_flag(&"intro_completed")` ile değiştirmek. Davranışı değiştirmez.

---

## AN2-014 · BloodThorn 0.22 sn tween kilitsiz · KISMEN · P2

**Kanıt (`blood_thorn.gd:148-185`):**
- Onaydan sonra `_armed=false`, 0.22 sn x-tween, `await`; bu arada giriş açık. Doğru.
- **Ceset kayması iddiası yanlış:** tween sonrası `note_safe_floor(Vector2(anchor_x, fy))` çağrılıyor ve `death_manager.gd:133-135` `thorn` nedeninde `death_pos = get_last_safe_floor_pos()` kullanıyor → oyuncu zıplasa/ters yürüse de beden anchor'a düşer.
- **Çift ölüm yok:** `request_death` `is_dying` ile korunuyor (`death_manager.gd:119`).
- **Kalan gerçek kenar durumlar:** (a) 0.22 sn içinde 3. dokunuş `_armed` dalına girer, uyarı diyaloğunu ölümün üstüne kuyruğa atar ve `_armed=true` kalır (sonraki doğuşta tek dokunuş uyarısız öldürür); (b) yürüyüş sırasında başka bir hazard/pit ölümü olursa `if DeathManager.is_dying:` yine `true` olur ve `solve_on_death` diken ölümü olmadan işaretlenir (AN2-004 ile aynı alan).

**Karar:** KISMEN, P2.

**Düzeltme (daha küçük):** `var _walking := false`; `on_interact` başında `if _walking: return`; tween öncesi `true`, `request_death` sonrası `false`. (b) için `solve_on_death` bloğunu `DeathManager.last_reason == &"thorn"` (varsa) ya da `request_death` dönüşünden önce/sonra `is_dying` farkı ile koşullamak. Hareket kilidi gerekmiyor.

---

## AN2-015 · v1.20.6 sonrası bayat metinler · GERÇEK · P1

**Kanıt (HEAD):**
1. `session_menu.gd:99-100` "Sağda zıplama, etkileşim ve saldırı." ve `:186-187` "Sağda zıplama, etkileşim, saldırı, atılma ve yankı." Dokunmatik hâlinde gösteriliyor; v1.20.6'da etkileşim dokunma, atılma kaydırma (`mobile_input_manager.gd:76` "Sağda yana kaydır"). Doğru.
2. `soul_seal.gd:119` "Yıldız ya da Q"; `control_name(&"skill")` dokunmatikte "Kılıcı basılı tutup bırak" döndürüyor (`mobile_input_manager.gd:79-80`). Doğru, ve bu satır tam da oyuncu Ruh Kesimi'ni bilmeden mühre kılıç vurduğunda çıkıyor.
3. `awakening_balcony.tscn:168`, `decay_cistern.tscn:219`, `experiment_observation.tscn:101`, `library_forbidden_wing.tscn:121` "Çizginin ardında…"; 4 odada da `curse_barrier` düğümü yok. Doğru.
4. `experiment_cells.tscn:551-552` `NookRecord` x=505, `:544-545` `NookVein` x=698; metin "Damarın ardında" (`:563`). Konum olgusu doğru; "ardında"nın hangi yönden okunduğu tartışılabilir, en zayıf alt madde.
5. `docs/reference/PLAY_TR.md:20` `C` / `L`; `project.godot` `skill` = Q(81) + C(67). Doğru.

**Karar:** GERÇEK. 1 ve 2 birincil platformda (Android) çekirdek yetenek için yanlış talimat → P1 kalabilir; 3-5 tek başına P2.

**Düzeltme:** AN2 önerisi uygun ve yalnız metin. Küçük not: `soul_seal.gd:119`'u `"…ruh istiyor: %s." % MobileInputManager.control_name(&"skill")` yapmak, menü yardım metinlerini de `control_name` ile kurmak gelecekteki kaymayı önler.

---

## AN2-016 · Yanlış yönlendirme / spoiler / sabit metinler · GERÇEK · P2

**Kanıt:**
1. `page_order_puzzle.gd:154` "Yetki kaydı sağdaki kapının ardında."; `library_page` sonrası `library_upper_stacks` geliyor (`room_manager.gd:15`). Yanıltıcı. Doğru.
2. `story_beat.gd:193` A+B ile `experiment_cells_seen` çözülüyor; `puzzle_manager.gd:708` explicit ipucu "A, B ve C". Fazla talimat; oyuncuyu kilitlemez, yalnız gereksiz iş yaptırır.
3. `campaign_objectives.gd:11,28,38` HUD hedefi cevabı (7,2,9 · Ses/mühür/çiçek · üç/dokuz/altı) odaya girer girmez veriyor. Olgu doğru, ama bu bir hata değil **tasarım kararı** (erişilebilirlik vs keşif). Kullanıcıya sorulmalı.
4. `main.gd:186` "Yine bu yatak…" `_continued` olan her Devam Et'te, oda fark etmeksizin (`main.gd:155-160` `_play_intro` her durumda çağrılıyor). Doğru, kozmetik.
5. `story_beat.gd:264` "Ben on iki kez öldüm." sabit. Doğru, kozmetik (anlatı tercihi de olabilir).

**Karar:** GERÇEK, ama hiçbiri ilerlemeyi engellemiyor → P2.

**Düzeltme:** 1, 2, 4 tek satırlık metin/koşul (`main.gd:186` için `if RoomManager.current_room == &"awakening"`). 5 için `"Ben %d kez öldüm." % deaths` ya da bilinçli bırakmak. 3 için önce kullanıcı kararı.

---

## AN2-017 · S.'nin Odası 8/8 kayıtla açılıp içeride Gölge Atılması istiyor · YANLIŞ ALARM · —

**Kanıt:**
- `main.gd:62` kapı tanımı: `{"x": 980.0, "to": "awakening_s_room", "nooks": 8, "ability": "ability_shadow_dash"}`; `main.gd:100-101` bunu `required_ability`'e yazıyor.
- `room_transition.gd:250-259` `is_locked()` = `_ability_blocked() or _nooks_missing() …`; `:340` kilitli kapıda yetenek eksikliği dalı var.
- Yani kapı Gölge Atılması olmadan **açılmıyor**; AN2'nin önerdiği düzeltme kodda zaten mevcut.
- 2. madde (6 yan odada şablon tekrarı) ve 3. madde (uzun diyalog zincirleri) ölçülebilir hata değil, tasarım görüşü.

**Karar:** YANLIŞ ALARM. Düzeltme gerekmez; tekrar/diyalog uzunluğu ayrı bir tasarım incelemesi konusu.

---

## AN2-018 · EchoTrial zamanlayıcısı menüde durmuyor · GERÇEK · P2

**Kanıt:** `echo_trial.gd:254-257` yalnız `DialogueManager.is_open` bakıyor. `session_menu.gd:60` ve `journal_ui.gd:45` `PROCESS_MODE_ALWAYS`, ama ağacı duraklatan `get_tree().paused = true` üretim kodunda yok → menü açıkken `EchoTrial._process` çalışır. `UiGate.pauses_world_threats()` (`ui_gate.gd:120-122`) zaten her modal katmanda `true` döner.

**Karar:** GERÇEK. Süre dolumu cezasız ("dolunca cezasız biter"), sınav opsiyonel → P2.

**Düzeltme:** AN2 önerisi doğru ve tek satır: `if DialogueManager.is_open or UiGate.pauses_world_threats(): return`.

---

## AN2-019 · Anonim lambda sinyal sızıntısı · YANLIŞ ALARM · —

**Kanıt (headless, `v2_signal_leak.gd`, kopyada):** main yüklendikten sonra ve 3 kez `reload_current_scene` sonrası:
```
V2 load1   pm.solved=55 em.journal=1 rm.room_changed=120
V2 reload1 pm.solved=55 em.journal=1 rm.room_changed=110
V2 reload2 pm.solved=55 em.journal=1 rm.room_changed=110
V2 reload3 pm.solved=55 em.journal=1 rm.room_changed=110
```
Birikme yok. Godot 4'te lambda, onu oluşturan nesneye bağlıdır; nesne serbest kalınca bağlantı otomatik kopar.

**Yan not (yeni hata değil):** Test `RoomManager.reset_registry()` çağırmadan yeniden yüklediği için `room_manager.gd:505,524`, `main.gd:80`, `keeper_controller.gd:241`'de "previously freed instance" hataları çıktı. Üretim yolları (`save_manager.gd:61`, `session_menu.gd:457`) önce `reset_registry()` çağırıyor. Yalnız `final_sequence.gd:500` yedek yolu (session_menu bulunamazsa) çağırmıyor. Üretimde session_menu hep var, pratikte erişilmez; temizlikte `reset_registry()` eklenmesi önerilir.

**Karar:** YANLIŞ ALARM.

---

## AN2-020 · `mark_room_visited` üçlü çağrı + ROOM_DEFS çiftliği · GERÇEK · P2

**Kanıt:** `main.gd:134`, `room_manager.gd:522`, `player_controller.gd:122` yeni oyunda `awakening` için ayrı ayrı çağırıyor; `game_state.gd:234` her çağrıda `last_visit_was_new`'i yeniden hesaplıyor → ilk çağrıdan sonra `false`. Tüketici `room_ambient.gd:35` (yalnız `_revisit_streak` sayacı). Etki kozmetik. ROOM_DEFS'in `main.gd:195` ile kaydedildiği doğru; "16'sı ölü" sayısını tek tek doğrulamadım.

**Karar:** GERÇEK, P2. **Düzeltme:** `player_controller.gd:122` ve `main.gd:134`'ü kaldırmak (RoomManager tek kaynak). ROOM_DEFS temizliği ayrı ve dikkatli bir iş (kayıt sırası).

---

## AN2-021 · `_bootstrap_extra_rooms` / `from_mirror` ölü kod · GERÇEK · P2

**Kanıt:** `room_manager.gd:108` tanımlı, çağıranı yok; `EXTRA_ROOM_SCENE_PATHS` yalnız onun içinde. `spawns["from_mirror"]` (`:664`) başka hiçbir yerde okunmuyor.

**Karar:** GERÇEK, P2 hijyen. **Düzeltme:** AN2 önerisi.

---

## AN2-022 · Erişilemez kod blokları · GERÇEK · P2

**Kanıt:** `player_controller.gd:132-134` `_on_curse_stagger` ilk satırda `return`; `:563-566` `_apply_curse_drift` `return clampf(...)` sonrası blok. `hud_controller.gd:596-599` `btn_jump.visible` ve `btn_interact.visible` aynı ifade → `corner` hep `false`.

**Karar:** GERÇEK, P2. **Düzeltme:** ölü blokları silmek. Not: HUD'daki `corner` mantığı "diyalogda Zıpla gizli" varsayımına dayanıyor; silmeden önce bu davranışın v1.20.6'da isteyerek mi kaldırıldığını kontrol edin.

---

## AN2-023 · Hiç yazılmayan dünya bayrakları · KISMEN · P2

**Kanıt:**
- İddia edilen 6 bayrak **yazılıyor:** `awakening_trap_sprung` (`memory_hazard.gd:104`), `core_path_open` (`story_beat.gd:279`), `decay_vine_cleared` (3 yazım), `experiment_unlocked` (`page_order_puzzle.gd:158`), `hazard_rift_seen` (`memory_hazard.gd:74`), `mirrors_unlocked` (`experiment_authority_seal.gd:14`). Sorunları tersi: bir kısmı yazılıp hiç okunmuyor.
- 7 `*_open` `open_flag` (ör. `awakening_bellroom.tscn:146`) `gate_blocker.gd:96`/`latch_gate.gd:23`/`room_manager.gd:616`'da okunuyor, hiç yazılmıyor. Bu kısım doğru; kapılar bulmaca ID'si ile açıldığı için zararsız.

**Karar:** KISMEN, P2 hijyen.

---

## AN2-024 · `load_committed` üretimde kullanılmıyor · GERÇEK · P2

**Kanıt:** `save_manager.gd:318` tanımlı; üretimde çağıran yok, 10 dev script çağırıyor. `curse_manager.gd:138,162` kendi `_reload_committed` yolunu (`_read_with_fallback` + resume yedeği) kullanıyor. Testler üretim yolunu doğrulamıyor.

**Karar:** GERÇEK, P2. **Düzeltme:** testleri `CurseManager._reload_committed` üzerinden koşturmak (davranış değiştirmeden). Ölü metodu silmek 10 testi kırar.

---

## AN2-025 · 10 audit `Run-Audit.ps1` dışında · GERÇEK · P2

**Kanıt:** 10 dosyanın hepsi `scripts/dev/`'de var; HEAD `docs/gelistirme/Run-Audit.ps1` içinde her biri için eşleşme 0.

**Karar:** GERÇEK, P2. **Düzeltme:** AN2 önerisi; önce her birinin yeşil geçtiği tek tek doğrulanmalı, yoksa koşu kırmızıya döner.

---

## AN2-026 · Bayat/örtüşen audit'ler ve sahte `fails=1` · GERÇEK · P2

**Kanıt:** `e2e_runner.gd:3,79` "v1.3.0"; `stress_door_layering.gd:2` "Across All 30 Rooms"; `C:/tb/aud/summary.txt`'te 4 audit `code=0 fails=1`. Örtüşme değerlendirmesi görüş, ölçülmedi.

**Karar:** GERÇEK, P2. **Düzeltme:** önce sayaç regex'ini (`FAILURES=0` / `SAVE FAILURE` metni) düzeltmek. Arşivleme ayrı karar.

---

## AN2-027 · Kritik senaryolar testsiz · GERÇEK · P2

**Kanıt:** `echo_trials_audit.gd:183,245` `pm.set_live(...)` ile simüle ediyor; `tap_interact_audit.gd:67` yalnız `awakening`; `resume_m3_audit.gd:44,47` yalnız m3 odaları. Kapsam boşlukları doğru.

**Düzeltme notu:** AN2 bunları "3 P0 ve en ağır P1'leri kaçırdı" diye sunuyor; bu doğrulamada P0 olarak kalan yalnız AN2-001 (AN2-002/003 → P2, AN2-011 → P2). Regresyon testi önceliği: AN2-001, V2-001, AN2-006, AN2-004.
<!--FINDINGS-->

---

## AN2'nin kaçırdıkları

| ID | Ağırlık | Özet |
|---|---|---|
| V2-001 | P1 (P0 adayı) | Yankı sunağı plakaları (`echo_switch` kind=plate) oyuncuyu da yankı ikizini de hiç algılamıyor; yalnızca ceset/taş algılıyor. |
<!--MISSED_ROWS-->

### V2-001 · Yankı plakası oyuncu/ikiz algılamıyor · GERÇEK · P1 (P0 adayı)

**Kod:** `echo_switch.gd:25-30`: plaka `RectangleShape2D(48,24)`, `CollisionShape2D` ofseti yok. Sunak `y=268` + `switch_positions.y=32` → alan merkezi y=300, **üst kenar y=288**. Oyuncu şekli `player.tscn`: `size (18,36)`, `position (0,-18)` → alt kenar = oyuncu orijini. Zeminde dinlenme y'si **287.994** (CharacterBody safe margin). İkiz gövdesi `echo_twin.gd:39-44` `(16,40)` `position (0,-20)` → alt kenar = kaydedilen oyuncu y'si (287.994). Arada 0.006 px boşluk var, örtüşme yok.

**Çalıştırma (`v2_plate_walk.gd`, gerçek fizik: plakanın üstünden yürüme + 112 px yükseklikten düşüş):**
```
mirrors_dual          plate@(260,300) activations=0 max_player_y=287.994 plate_top=288.0
awakening_bellroom    plate@(690,300) activations=0 max_player_y=287.994 plate_top=288.0
experiment_circuit    plate@(300,300) activations=0 max_player_y=287.994 plate_top=288.0
experiment_observation plate@(235,300) activations=0 max_player_y=287.994 plate_top=288.0
```
Gerçek yankı kaydı (mirrors_dual, oyuncu 1.5 sn plakada): `twin_y=287.9939 plate_active=false`. Kontrol olarak ceset plakaya bırakıldığında: `plate_active=true overlaps=[Floor, Corpse]`.

**Etki:** Plakalı 8 yankı sunağı etkileniyor: bellroom, s_room, core_last_record, twin_lab, archive_vault, circuit, observation, mirrors_dual. Oda metinlerinin anlattığı mekanik ("plakada bekle, yankın orada kalır") hiç çalışmıyor. Tek yol ceset taşıyıp plakaya bırakmak (`corpse.gd:124 pick_up`); bu yüzden kesin softlock değil, ama oyuncuya hiç söylenmiyor ve MAX_CORPSES=3 ile diğer ceset plakalarıyla çakışıyor. Audit'ler plakayı fizikle değil `pull_by_echo`/`_set_active`/`set_live` ile sınadığı için yakalanmamış (`phase3_rooms_audit.gd:117-130`).

**Düzeltme önerisi:** `echo_switch.gd` plaka dalında `cs.position = Vector2(0, -14)`. Alan y 274-298 aralığına çıkar; ayak hizası (288) ve cesetler kapsanır. Tek satır. Ardından fiziksel bir regresyon testi eklenmeli: oyuncu plakada → `active`; yankı kaydı plakada → ikiz oynarken `active`.
<!--MISSED-->
