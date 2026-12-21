# THE ROOM REMEMBERS `v1.22.0 → v1.22.1` — Tam Debug, Sadeleştirme & Cila Yol Haritası

## Hedef & Kapsam
`v1.22.0` (`1c34fb2`) üzerinde 11 bağımsız test ajanı + 1 tekil Antigravity baş birleştirici tarafından çapraz doğrulanan **`51` net eyleme geçirilebilir bulgunun (`7 P0 · 26 P1 · 18 P2`)** tamamını kapatmak; **47→31** daraltmasından kalan tüm hayalet oda artıklarını, kalıcı softlock/yarış/crash hatalarını, anlatı/spoiler çelişkilerini, **21/31** odadaki havada asılı `ParallaxFront` dekorlarını, `cs03` `"|A"` AI imzasını ve Türkçe AI-slop izlerini **3 dosya-çakışmasız paralel dalga (`13` paket)** hâlinde çözüp yeni regresyon zırhıyla (`scripts/dev/v122_regression_audit.gd`) doğrulamak.

- **Ana Kaynak Rapor:** [00_MASTER_AUDIT_AND_FIX_PLAN.md](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/qa/v122-deep-audit/00_MASTER_AUDIT_AND_FIX_PLAN.md)
- **Çalışma Dalı & Baz Commit:** `main` · `1c34fb2` (`v1.22.0`, `versionCode 74`)
- **Kilitli 4 Tasarım Kararı (`1A · 2A · 3A · 4A`):**
  - **1A (`M-P0-01`):** `ODA 19 · experiment_quarantine` bulutunun soluna `BloodThorn` (`hold_corpse = true`) + `Cloud.safe_radius = 185.0` (`core_threshold` deseni).
  - **2A (`M-P2-04`):** Diskteki `16` emekli `.tscn`, `5` emekli `.json` ve `7` emekli `.gd` dosyasını sil (`git` geçmişinde korunur; `RETIRED_ROOM_FALLBACK` ve `SaveManager` v1.21.2 göçü korunur).
  - **3A (`M-P1-21`):** `room_atmosphere.gd` içinde `front.png` sol (`0..320`) ve sağ (`320..640`) yarılarını `region_enabled = true` iki ayrı `Sprite2D` olarak gerçek tabanlarına (`y = 284`) oturt + `core/mid.png` kuralı ekle.
  - **4A (`M-P0-06`, `M-P1-19`):** `X` / `cs04_night_1927` / Final sırasını düzelt; `18` yetim JSON setinden yalnız **4 kanon omurga setini** (`clock_photo`, `intake_ledger`, `threshold_stone`, `vault_dust`) aktif odalara bağla, kalan `14` ölü seti sil.

---

## Planlamada Yakalanan 4 Kritik Mimari Tuzak (Önlem Planı)

> [!CAUTION]
> Kod taramasında ana rapordaki listeye ek olarak **4 gizli bağımlılık tuzağı** saptandı; bu yol haritası dördünü de dalga kapılarına baştan kilitleyerek sıfır kırılma garantiler:

1. **`memory_shrine.gd` Preload Bağımlılığı (`2A` Tuzağı):**
   - [journal_map.gd:4](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/journal_map.gd#L4) ve [journal_ui.gd:8](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/journal_ui.gd#L8) hâlâ `const MemoryShrineScript := preload("res://scripts/world/memory_shrine.gd")` kullanıyor (`journal_map.gd:207,209` ve `journal_ui.gd:367,368,410`).
   - **Önlem:** `W2A` (Dalga 2) önce bu iki dosyadaki tüm `MemoryShrineScript` / `NookRecordScript` / `EchoTrialScript` preload'larını kaldırıp `GameState` (`get_s_diary_count()`, `S_DIARY_TOTAL = 5`, hikâye bayrakları) üzerine alır; `memory_shrine.gd` ancak **Dalga 3 (`W3C`)** içinde silinir.
2. **4 Dev Audit Betiğinin Emekli Dosyaları Doğrudan Okuması (`2A` Tuzağı):**
   - [e2e_runner.gd:273](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/e2e_runner.gd#L273) (`experiment_core_conduit.gd`), [story_fill_audit.gd:194-206](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/story_fill_audit.gd#L194-L206) (`library_archive_vault.tscn`, `awakening_crypt.tscn`, `memory_shrine.gd`, `decay_cistern.json`), [stress_door_layering.gd:11-34](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/stress_door_layering.gd#L11-L34) (`6` emekli `.tscn`) ve [lore_canon_audit.gd:374](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/lore_canon_audit.gd#L374) (`awakening_seal_echo_recall.gd`).
   - **Önlem:** `W3D` (Dalga 3) bu 4 betiği aktif 31 oda / aktif betik hedeflerine günceller; `W3C` emekli dosyaları sildiğinde `run_audit.sh --full` tek bir eksik dosya hatası vermez.
3. **`core_memory_vault.tscn` & Oda Etkileşim Bütçesi (`4A` ve `M-P2-06` Tuzağı):**
   - [paket_b_canon_audit.gd:34-35](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/paket_b_canon_audit.gd#L34-L35) aktif odalarda `MAX_NON_DOOR <= 5` ve zemin etkileşimleri arası `MIN_FLOOR_GAP >= 140.0 px` zorunlu kılar.
   - [core_memory_vault.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/core_memory_vault.tscn) (`room_width = 960.0`) içinde `Year1927 (280)`, `Year1995 (440)`, `YearSon (600)`, `Vault (760)` dizilidir; 5. düğüm için `140 px` boşluk kalmaz.
   - **Önlem:** `vault_dust` ayrı 5. düğüm yerine doğrudan `Vault (x=760)` `lore_point` etkileşimine bağlanır. Diğer 3 omurga seti (`library_clockroom` → `ClockPhoto x=640`, `experiment_intake` → `IntakeLedger x=620` veya bütçe kontrolü sonrası `Admission` katmanlı okuma, `core_threshold` → `ThresholdStone x=740`) ve `M-P2-06` `memory_seal_point` eklemeleri yalnız `≤ 5` etkileşim & `≥ 140 px` kuralını sağlayan ara odalara (`experiment_circuit x=250`, `decay_shilda_wall`, `mirrors_reverse`) konur.
4. **`cs03_subject_14.ogv` Video Karelerindeki `"|A"` İmzası (`M-P1-26` Tuzağı):**
   - `"|A"` imzası (`x≈380..398, y≈306..328`) yalnızca poster `cs03_subject_14.png`'de değil, `4.42 sn` (`24 fps`, `640×360`) `cs03_subject_14.ogv` video akışında da yer alabilir.
   - **Önlem:** `W3A` hem `cs03_subject_14.png`'yi hem `cs03_subject_14.ogv` karelerini yerel piksel/FFmpeg ile temizleyip `libtheora` (`640×360`, `24 fps`) olarak yeniden kodlar (0 GFlow kredisi, çıkarılan karelerle piksel doğrulamalı).

---

## Genel Mimari & Yürütme Akışı

```mermaid
flowchart TD
    D1["Dalga 1: P0 Acil Debug & Hikaye Kiriklari (4 paralel paket: W1A..W1D)"]
    G1{"Kapi 1: paket_b + curse_death + final_sequence + verify_runtime (0 FAIL)"}
    D2["Dalga 2: P1 Hayalet-Oda, Mantik, Kanon, Sahne & UI/Parallax (5 paralel paket: W2A..W2E)"]
    G2{"Kapi 2: room_graph + mobile_layout + story_flags + door_controls + 31 canli PNG"}
    D3["Dalga 3: Gorsel/Asset Rotuslari, AI-Slop, 2A Emekli Temizlik & Regresyon Zirhi (4 paralel paket: W3A..W3D)"]
    G3{"Kapi 3: run_audit.sh --full + v122_regression_audit --verbose (0 FAIL, 0 leak) + 31/31 PNG"}
    DOC["Kapanis: PROGRESS.md & Rapor Ozeti (Commit/APK/Release yalniz kullanici isteyince)"]

    D1 --> G1 --> D2 --> G2 --> D3 --> G3 --> DOC
```

### Orkestrasyon & Sağlayıcı Politikası
- **Model Politikası:** Yalnızca **`gemini-4-neon`** (`thought_level: high`) kullanılır (`AN1: antigravity`, `AN2: antigravity_2`, `AN3: antigravity_3` arasında dengeli dağıtım; `AN4` 47h kotası / `claudeAgent` 19 Aralık limiti / `codex` 20 Aralık limiti açılana kadar kullanılmaz, açılırsa havuza katılır; Sonnet/Haiku yasak).
- **İzolasyon & Kayıpsız Devir:** Her paket `/tmp/trr_w<dalga>_<paket>/{xdg,cache}` içinde `--headless` Godot testi koşar (`--import`/`--editor` yasak). Kota dolarsa mevcut dosya değişiklikleri korunarak sıradaki sağlıklı `AN` örneğine devredilir.
- **Sıfır Çakışma:** Her dalga içindeki tüm paketler birebir ayrık dosyalara dokunur; dalga kapısı geçilmeden sonraki dalgaya geçilmez.

---

## Dalga 1 — `P0` Acil Debug & Hikâye Kırıkları (`7 P0` · 4 Paralel Paket)

### `W1A` — `ODA 19 · experiment_quarantine` Softlock Çözümü (`M-P0-01`, Karar `1A`)
#### [MODIFY] [experiment_quarantine.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_quarantine.tscn)
- `core_threshold.tscn:137-149` desenini uygula: bulutun soluna (`position = Vector2(440, 290)`, `anchor_x = 660.0`, `anchor_y = 288.0`, `hold_corpse = true`, `hold_id = &"quarantine_cloud_corpse"`) `BloodThorn` (`CloudThorn`) düğümü ekle (`Sign` `x=250` ile `190 px ≥ 140 px` aralıklı).
- `Cloud.safe_radius` değerini `185.0` yap (360 px bulut tek cesetle temiz geçilsin).
- `Sign` metnini diken + ceset kalkanını net anlatacak şekilde güncelle.
#### [MODIFY] [puzzle_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/puzzle_manager.gd) *(yalnız `experiment_quarantine_done` bloğu)*
- `experiment_quarantine_done` 3. kademe ipucunu (`:510-514`): `"Bulutun başındaki kan dikenine iki kez dokun; cesedin sisi emer, yanından geçip rafa zıpla."` olarak güncelle.

---

### `W1B` — Emekli Kayıt Göçü, `UiGate` & Geçiş Coroutine Yarışları (`M-P0-02`, `M-P0-03`)
#### [MODIFY] [curse_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/curse_manager.gd)
- `_reload_committed()` (`:177-216`): `var was_retired := RoomManager.is_retired_room(room)`, ardından `room = RoomManager.resolve_room_id(room)`. `not RoomManager.has_room(room)` ise `&"awakening"` + fallback işaretle; `was_retired` / fallback veya `cp` hedef `get_room_bounds(room).grow(-16.0)` dışındaysa `RoomManager.get_room_default_checkpoint(room)` kullan.
#### [MODIFY] [save_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/save_manager.gd)
- `reset_all_runtime_state()` (`:105`): `UiGate.set_cutscene(false)` yerine `UiGate.clear_all_cutscenes()` çağır.
- `_migrate_retired_rooms()` göç uyguladıysa ilk güvenli oda yüklemesi sonrası committed `torimon_save.json` dosyasını güncel `room` / `checkpoint` ile senkronize et.
#### [MODIFY] [ui_gate.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/ui_gate.gd)
- `func clear_all_cutscenes() -> void: _cutscene_sources.clear(); _emit()` ekle.
#### [MODIFY] [room_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/room_manager.gd)
- `_travel_gen: int = 0` nesil sayacı ve aktif yürüyüş tween / `FastTravelFade` / `DoorFade` referansları ekle.
- `reset_registry()` içinde `_travel_gen += 1`, aktif tween `.kill()`, fade overlay `queue_free()`, `UiGate.pop_cutscene(FAST_TRAVEL_CUTSCENE)` ve `DoorScript.reset_transition_lock()` çalıştır.
- `_run_door_travel()` ve `fast_travel()` içinde her `await` sonrası `if gen != _travel_gen: return` kontrolü yap; `DeathManager.death_started` / `CurseManager.possession_started` geldiğinde yürüyüş tween'ini kes; `_end_walk` callback'ini `WeakRef` ile koru; sinematik aktifken kapı geçişini engelle.

---

### `W1C` — `CoreDefense` & `FinalSequence` Crash/Yarış + `"Tek Başıma"` (`apart`) Finali (`M-P0-04`, `M-P0-07`, `M-P0-06` final)
#### [MODIFY] [core_defense.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/core_defense.gd)
- `_chain_ending()` (`:222-235`): `var ok: bool = await DialogueManager.dialogue_finished`; `if not ok or not is_inside_tree() or DeathManager.is_dying or CurseManager.possessing: return`.
#### [MODIFY] [ending_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/ending_manager.gd)
- `trigger()` (`:71-75`): `if _locked or ending == Ending.NONE or DeathManager.is_dying or CurseManager.possessing: return`.
- `reset_for_smoke()` içinde `FinalSequence.abort_active()` çağır.
#### [MODIFY] [final_sequence.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/story/final_sequence.gd)
- Statik `_run_gen: int` + `abort_active()` ekle; her `await` dönüşünde ve `_seal_break` / `_exit_door_opens` / `_x_enters` başında `_aborted(gen)` kontrolüyle freed `_scene.add_child` crash'ini ve `CanvasItem` RID / `ObjectDB` sızıntısını sıfırla.
- `M-P0-06`: `:107` → `"Bizi içeride kasten mi bıraktınız? Kurtarmaya hiç gelmediniz mi?"`, `:124` → `"Göğsündeki kıymığı aldınız… Onu ayakta tutan oydu!"`.
- `M-P0-07` (`apart` dalı): açılış `:87` → `"Kapı açıldı."`; `_portal_leave()` sonrası Shilda'yı sağ çıkış ışığına yürütüp sahneden uzaklaştır; `:149-151` repliklerini `"Ayrı yürümeyi ben seçtim; Shilda açık kapıdan çıkıp gitti."` ile hizala.
#### [MODIFY] [core_bloom_garden.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/core_bloom_garden.tscn)
- `final_choice_together` seçimiyle `FinalSequence` geçiş verilerini sabitle.

---

### `W1D` — Zaman Çizelgesi 1. Dakika Spoiler Kapatma & `X` / `1927` Sıra Düzeltmesi (`M-P0-05`, `M-P0-06`)
#### [MODIFY] [journal_ui.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/journal_ui.gd) *(yalnız Zaman Çizelgesi render dalı `:351-356`)*
- `if not unlocked:` dalında `ttl` ve `txt` kesinlikle basılmasın → `"[b]%s · ???[/b]\nHenüz açılmadı." % (yr if yr != "" else "???")`.
#### [MODIFY] [game_state.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/game_state.gd) *(yalnız `get_timeline_entries()` `:527-545`)*
- `1921`: `_visited("library_reading_cell")` yerine `_visited("library_forbidden_wing")` (veya `diary > 0 or has_story_flag(&"shilda_past_discovered")`).
- `1927`: `pocket_watch_seen` kaldırılsın (`_visited("library_clockroom") or _visited("mirrors_1927")`).
- `1995`: `_visited("experiment_intake")` ile açılsın ve final öncesi kıymık işlevi aşırı ifşa edilmesin.
#### [MODIFY] [experiment_intake.json](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/experiment_intake.json) & [experiment_intake.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_intake.tscn)
- `:14` ve `.tscn:71` içindeki erken `"X"` → `"Kurucu"`; `:7` `"Ek işlem: göğüs, sol"`; `:16` erken kıymık bilgisini kaldır.
#### [MODIFY] [mirrors_1927.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/mirrors_1927.tscn), [mirrors_1927.json](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/mirrors_1927.json), [cinematic_overlay.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/cinematic_overlay.gd) *(yalnız `cs04` altyazısı)*
- `mirrors_1927.tscn:22-25`: `cs04_night_1927` sinematiğini `await super.on_interact(by)` **sonrasına** taşı (`is_inside_tree()` + ölüm/ele geçirme guard ile).
- `cinematic_overlay.gd:48-49`: `"17 Haziran 1927, 03:14. Saatler durdu."` / `"Kapı dışarıdan kilitlendi; camın ardındaki siluet arkasına bakmadan yürüdü."`

> [!IMPORTANT]
> **Dalga 1 Doğrulama Kapısı (Dalga 2 öncesi ZORUNLU):**
> `paket_b_canon_audit.gd`, `curse_death_concurrency_stress_audit.gd`, `final_sequence_audit.gd` ve `/tmp/trr_v122_consolidator/verify_runtime.gd` çalıştırılır (`0 FAIL`, `experiment_quarantine` tek cesetle geçiş PASS, `UiGate` reset `is_cutscene=false`, 16 emekli oda committed save + Lanet 100 PASS, Zaman Çizelgesi 0 spoiler).

---

## Dalga 2 — `P1` Hayalet-Oda, Mantık/Debug, Kanon Akışı & Görsel-UI (`25 P1` · 5 Paralel Paket)

### `W2A` — Hayalet Oda Temizliği, Preload Ayrıştırma & Kilitlenen İpuçları (`M-P1-01/02/03/09/10/15/18` + Tuzak 1)
- **[MODIFY]** [journal_map.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/journal_map.gd), [journal_ui.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/journal_ui.gd), [nook_record.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/nook_record.gd), [room_transition.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/room_transition.gd), [vine_puzzle_lever.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/vine_puzzle_lever.gd), [puzzle_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/puzzle_manager.gd), [campaign_objectives.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/story/campaign_objectives.gd), [ending_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/ending_manager.gd), [decay_shilda_wall.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/decay_shilda_wall.tscn), [decay_weight.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/decay_weight.tscn), [mirrors_gallery.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/mirrors_gallery.tscn).
- **Özet:** `MemoryShrineScript`/`NookRecordScript`/`EchoTrialScript` preload'larını `journal_map.gd` ve `journal_ui.gd`'den tamamen sök (**Tuzak 1**); emekli `Mühür: ?-?-?`, `0/8 Kayıtlar`, 4 hayalet `◇` Nook elması, 2 sahte kısayol (`shortcut_decay_crypt`, `decay_vine_shortcut`) ve `room_transition.gd:295` `KeyError` riskini kaldır; Uyanış harita mührü (`awakening_vigil`) ve `EndingManager.prep_status()` (`awakening_corpse_plate` + `awakening_passage_rings`) bağla; `mirrors_gallery_plate_1`, `decay_weight` kilitlenen ipucu ve 4 çok-adımlı oda 2. adım ipuçlarını düzelt; `campaign_objectives.gd` hedeflerini 31 odaya ve `journal_ui.gd:435-440`'ı büyük/küçük harf duyarlı `"Silüet"`/`"silüet"` kuralına oturt.

### `W2B` — Göç Açıkları, Sinematik/Ses/Fizik Yarışları & `Keeper`/`OrderedRelic`/`Corpse` Güvenliği (`M-P1-04/05/06/08/11/12/13/16/18`)
- **[MODIFY]** [save_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/save_manager.gd), [game_state.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/game_state.gd), [audio_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/audio_manager.gd), [death_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/death_manager.gd), [soul_enemy.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/soul_enemy.gd), [built_room.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/built_room.gd), [corpse.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/corpse.gd), [ordered_relic.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/ordered_relic.gd), [keeper_controller.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/keeper/keeper_controller.gd), [cinematic_overlay.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/cinematic_overlay.gd).
- **Özet:** Emekli cesetleri izlere çevir (`MAX_CORPSES=3`), `s_diary_1..5` tekilleştir, `decay_weight` göç çözümü ve karma `checkpoint_room` göçü ekle; `CinematicOverlay` benzersiz gate + `while` + `_exit_tree` `finished` + Android `go_back` + grace girdi yutma + `safe_area` + `cs02` `"Adım Shilda."` tekrarı temizliği; `SoulEnemy.is_visible_in_tree()` + `AudioManager.shutdown_for_quit()` `_combat_player` kapatma (`0 ObjectDB leak`); `built_room.gd:147` + `death_manager.gd` `call_deferred`/`is_in_physics_frame()` (0 fizik flushing hatası); `KeeperController._exit_tree()` + `_beat_gen` + 3. vuruş metni; `OrderedRelic` ve `Corpse` diyalog/yankı iptal korumaları.

### `W2C` — `ODA 01` Plaka Onboarding, Kanon Kronoloji, Cevap Sızıntıları & 4 Omurga JSON Metni (`M-P1-07/14/16/17/18/19`, Karar `4A` metin)
- **[MODIFY]** [awakening_room.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/story/awakening_room.gd), [page_order_puzzle.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/story/page_order_puzzle.gd), [decay_flower_evidence.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/story/decay_flower_evidence.gd), [story_beat.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/story/story_beat.gd), [s_room_shrine.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/s_room_shrine.gd), [cracked_wall.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/cracked_wall.gd), [echo_altar.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/echo_altar.gd), [curse_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/curse_manager.gd), [awakening_balcony.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/awakening_balcony.tscn), [awakening_s_room.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/awakening_s_room.tscn), [decay_vines.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/decay_vines.tscn), [decay_greenhouse.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/decay_greenhouse.tscn), [experiment_cells.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_cells.tscn), [experiment_authority.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_authority.tscn), `data/dialogue/{decay_greenhouse,library_clockroom,experiment_intake,core_threshold,core_memory_vault}.json`.
- **Özet:** `awakening_room.gd` `plate.collision_mask |= 2`; 6 kanon kronoloji çelişkisi; `library_clockroom` `03:14:30` saniye ibresi ve açık cevap temizliği; `page_order_puzzle.gd` & `experiment_authority.tscn` (`4-1-8`) & `decay_greenhouse.json:8` sızıntı temizliği; `curse_manager.gd` `is_shilda_named()` + tüm `"silüet"` / `"yankın tekrarlar"` düzeltmeleri; 4 omurga JSON setinin (`clock_photo`, `intake_ledger`, `threshold_stone`, `vault_dust`) metin cilası.

### `W2D` — Sahne Yerleşimi, `mirrors_labyrinth`, NPC/Prop Çakışmaları & 4 Omurga Bağlantısı (`M-P1-14/15/19/20/22` + Tuzak 3)
- **[MODIFY]** [mirrors_labyrinth.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/mirrors_labyrinth.tscn), [mirrors_shrine.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/mirrors_shrine.tscn), [library_forbidden_wing.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/library_forbidden_wing.tscn), [library_witness.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/library_witness.tscn), [library_clockroom.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/library_clockroom.tscn), [library_hall.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/library_hall.tscn), [experiment_intake.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_intake.tscn), [core_threshold.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/core_threshold.tscn), [core_memory_vault.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/core_memory_vault.tscn), [core.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/core.tscn), [awakening_passage.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/awakening_passage.tscn), [library_page.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/library_page.tscn), [mirrors_unbroken.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/mirrors_unbroken.tscn), [mirrors_1927.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/mirrors_1927.tscn), [soul_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/soul_manager.gd).
- **Özet:** `mirrors_labyrinth` `BridgeThorn` güvenli konuma + `mirror_line = 182.0`; 8 odada NPC/prop/zemin çarpışmaları (`library_forbidden_wing`, `library_witness`, `library_hall/crawler`, `core.tscn` gökyüzü zincirleri, `awakening_passage` vb.); **Tuzak 3 korumalı 4A bağlantısı:** `clock_photo` (`library_clockroom x=640`), `intake_ledger` (`experiment_intake x=620` veya bütçe/boşluk kuralı için `Admission` ile katmanlı okuma), `threshold_stone` (`core_threshold x=740`), `vault_dust` (`core_memory_vault` mevcut `Vault x=760` düğümüne bağlanır).

### `W2E` — 21/31 Oda `ParallaxFront` Hizası, `InteractGlow` & Mobil/HUD/Başlık Düzeni (`M-P1-21/24/25`, Karar `3A`)
- **[MODIFY]** [room_atmosphere.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/room_atmosphere.gd), [interact_glow.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/interact_glow.gd), [hud_controller.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/hud_controller.gd), [hud_touch_button.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/hud_touch_button.gd), [title_screen.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/title_screen.gd), [mobile_input_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/mobile_input_manager.gd), [hud.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/ui/hud.tscn).
- **Özet:** `room_atmosphere.gd` (**Karar 3A**) ile 21/31 odada `ParallaxFront` yarılarını gerçek tabanlarına oturt + `core/mid.png` dalı ekle; `interact_glow.gd` Noroi baş kaçınması + sınıflandırılmamış hedefler için uzak parıltı + doğru katman sınıflandırması; mobilde `_chooser`/`_hint_chip` × `btn_interact` `0 px` çakışma, `SaveCard` + `safe_area`, `Atıl` etiketi ve `RoomHeader` scrim.

> [!IMPORTANT]
> **Dalga 2 Doğrulama Kapısı (Dalga 3 öncesi ZORUNLU):**
> `room_graph_audit.gd`, `mobile_layout_audit.gd`, `story_flags_audit.gd`, `door_controls_audit.gd`, `paket_b_canon_audit.gd`, `verify_runtime.gd` (`0 FAIL`, 0 fizik flushing hatası, 0 hayalet çatışma müziği, 0 ObjectDB sızıntısı) + `31/31` canlı PNG yeniden çekilip `02, 07, 11, 12, 13, 15, 16, 24, 28, 29, 31` görsel olarak incelenir.

---

## Dalga 3 — Görsel Rötuşlar, AI-Slop, 2A Emekli Temizlik & Regresyon Zırhı (`1 P1 + 18 P2` · 4 Paralel Paket)

### `W3A` — Sinematik/Portre/Saat/Bulut Görsel Rötuşları (`M-P1-26`, `M-P1-23`, `M-P2-02/16/17` + Tuzak 4)
- **[MODIFY]** `assets/cinematics/cs01..cs04.{png,ogv}`, `assets/portraits/portrait_{unknown,x,noroi_sad,shilda*}.png`, `assets/trr_refresh/library/clock_{1927,1995}.png`, [curse_cloud.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/curse_cloud.gd), [dash_line.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/dash_line.gd), [room_polish.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/room_polish.gd), [reset_lever.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/reset_lever.gd), [lore_point.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/lore_point.gd).
- **Özet:** `cs03_subject_14.png` **ve** `cs03_subject_14.ogv` video akışından `"|A"` imzasını kaldır (**Tuzak 4**); `cs01/02/04` süreklilik rötuşları; `portrait_unknown.png` yeni Shilda siluetinden halesiz; `portrait_x` & `portrait_noroi_sad` & `portrait_shilda*` düzeltmeleri; `clock_1927/1995` akrep/yelkovan + `NEAREST`; `curse_cloud` zemin kelepçesi + dithered sis; `dash_line` / `reset_lever` / `lore_point` etiket & `room_polish` `"Beden: N"` çerçevesi.

### `W3B` — Kalan `P2` Kod, Mekanik, Ses & Savunmacı UI Sertleştirmeleri (`M-P2-01/03/05/06/07/08/09/10/11/17/18`)
- **[MODIFY]** [vine_gate.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/vine_gate.gd), [dial_puzzle.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/dial_puzzle.gd), [core_crystal.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/core_crystal.gd), [code_seal_base.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/code_seal_base.gd), [blood_thorn.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/blood_thorn.gd), [pressure_plate.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/pressure_plate.gd), [shilda_garden_trust.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/story/shilda_garden_trust.gd), [soul_slash_wave.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/player/soul_slash_wave.gd), [follow_camera.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/camera/follow_camera.gd), [hud_controller.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/hud_controller.gd), [audio_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/audio_manager.gd), [save_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/save_manager.gd), [mobile_input_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/mobile_input_manager.gd), [cinematic_overlay.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/ui/cinematic_overlay.gd), [experiment_circuit.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_circuit.tscn), [decay_shilda_wall.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/decay_shilda_wall.tscn), [experiment_quarantine.tscn](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_quarantine.tscn).
- **Özet:** `VineGate` `LAYER_BREAKABLE`, `core_entry_echo` temizliği, ilk kontrol ipucuna `Space zıpla`, bütçe/aralık garantili ara odalara arınma `memory_seal_point` (`experiment_circuit x=250` + `decay_shilda_wall`), `DialPuzzle` / `shilda_garden_trust` / `EchoAltar` / `SaveManager._deserialize_progress`, sinematikte `MusicBed` `-6 dB` ducking, `SKIP_GRACE_SEC = 0.55`, `_place_choice_box` alt kelepçe, `soul_slash_wave` pause guard.

### `W3C` — Karar `2A` Emekli Dosya Silme, 14 Yetim JSON Temizliği & Türkçe AI-Slop Cilası (`M-P2-04/13/14/15`, Karar `2A` & `4A`)
- **[DELETE]** `16` emekli `scenes/rooms/{awakening_bellroom,awakening_crypt,awakening_seal,core_ascent,core_last_record,decay_catacombs,decay_cistern,decay_rootworks,experiment_core_conduit,experiment_observation,experiment_twin_lab,library_archive_vault,library_reading_cell,library_upper_stacks,mirrors_dual,mirrors_inverse_hall}.tscn` (+ `.uid` varsa).
- **[DELETE]** `7` emekli `scripts/world/{core_ascent_room,experiment_core_conduit,observation_echo,page_pickup,reading_cell_shade,awakening_seal_echo_recall,memory_shrine}.gd` (+ `.uid`).
- **[DELETE]** `5` emekli `data/dialogue/{core_ascent,decay_cistern,experiment_observation,library_reading_cell,library_upper_stacks}.json` + 4 omurga seti dışında tamamen yetim kalan aktif JSON dosyaları/setleri.
- **[MODIFY]** Aktif `data/dialogue/*.json` (AI-slop, uzun tire `—`, `"Oda hatırlıyor"` tekrarı, `"Müdür"`→`"Kurucu"`, `mirrors_gallery.json:24` `deaths == 0`), [main.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/main.gd), [echo_manager.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/echo_manager.gd), [unbroken_confrontation.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/unbroken_confrontation.gd), [echo_point.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/echo_point.gd), [echo_interactable.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/echo_interactable.gd).

### `W3D` — Audit Kör Noktaları, 4 Dev Betiği Güncellemesi & `v122_regression_audit.gd` (`M-P2-12` + Tuzak 2)
- **[MODIFY]** [e2e_runner.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/e2e_runner.gd), [story_fill_audit.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/story_fill_audit.gd), [stress_door_layering.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/stress_door_layering.gd), [lore_canon_audit.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/lore_canon_audit.gd), [retired_compat_lib.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/retired_compat_lib.gd), [paket_b_canon_audit.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/paket_b_canon_audit.gd), [curse_reload_audit.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/curse_reload_audit.gd), [release_audit.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/release_audit.gd), [run_audit.sh](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/gelistirme/run_audit.sh).
- **[NEW]** [v122_regression_audit.gd](file:///home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/dev/v122_regression_audit.gd) — 7 yeni otomatik regresyon kapısı (`test_quarantine_thorn_and_cloud`, `test_retired_16_committed_possession`, `test_travel_and_uigate_reset_races`, `test_core_defense_and_final_teardown`, `test_ghost_ui_and_timeline_spoilers`, `test_audio_ghost_combat_and_quit_leak`, `test_pit_death_zero_flush_errors` + onboarding + çok-adımlı ipuçları).

---

## Doğrulama Planı

### Otomatik Testler (Dalga 3 Sonu — Tam Kapı)
```bash
mkdir -p /tmp/trr_v1221_verify/xdg /tmp/trr_v1221_verify/cache
export PATH="$HOME/.local/bin:$PATH" XDG_DATA_HOME="/tmp/trr_v1221_verify/xdg" XDG_CACHE_HOME="/tmp/trr_v1221_verify/cache"
TORIMON_TEST=1 TORIMON_FRESH=1 godot --headless --path . -s res://scripts/dev/v122_regression_audit.gd --verbose
TORIMON_TEST=1 bash docs/gelistirme/run_audit.sh --full
```
- **Kabul Kriteri:** `v122_regression_audit.gd` **0 FAIL / 0 ObjectDB leak / 0 RID leak**, `run_audit.sh --full` **%100 PASS (`0 FAIL`)**, `paket_b_canon_audit.gd` **0 FAIL**, `e2e_runner.gd` **0 FAIL**, `release_audit.gd` **0 FAIL**.

### Görsel & Kapanış Doğrulaması
- `room_visual_capture_all.gd` ile **31/31 aktif odanın** canlı ekran görüntüsünü yeniden yakala; özellikle `02, 07, 11, 12, 13, 15, 16, 24, 28, 29, 30, 31` karelerinde `ParallaxFront` zemin hizasını, `InteractNameLabel` baş kaçınmasını, `library_clockroom` saat ibrelerini ve `core` tavan temizliğini görsel olarak onayla.
- `cs03_subject_14.ogv`'den kare çıkarıp `"|A"` imzasının hem `.png` hem `.ogv` içinde **0 piksel** kaldığını doğrula.
- **Kapanış & Sürüm Politikası:** Tüm testler geçince `PROGRESS.md` ve doğrulama raporu güncellenir; `v1.22.1` (`versionCode 75`) commit, APK derleme ve GitHub Release (`latest + 3` temizliği) **yalnızca kullanıcı ayrıca isteyince** çalıştırılır.
