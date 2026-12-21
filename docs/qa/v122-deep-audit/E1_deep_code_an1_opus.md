# E1 — 3. Göz: Derin Kod, Save Göçü & Sinematik Debug (v1.22.0 · `1c34fb2`)

- **Denetçi:** E1 (Opus 5.5) · salt-analiz (oyun dosyalarına dokunulmadı)
- **Kapsam:** `save_manager.gd`, `room_manager.gd`, `cinematic_overlay.gd`, `built_room.gd`, `death_manager.gd`, `curse_manager.gd`, `echo_manager.gd`, `soul_manager.gd`, `ending_manager.gd`, `keeper_controller.gd`, `player_controller.gd`, `main.gd`
- **Ortam:** Godot 4.7.2.stable headless, `XDG_DATA_HOME=/tmp/trr_v122_e1/xdg`, `TORIMON_TEST=1`; test betikleri `/tmp/trr_v122_e1/*.gd`, loglar `/tmp/trr_v122_e1/*.log`
- **Durum:** ARTIMLI YAZIM — rapor inceleme ilerledikçe güncelleniyor.

| ID | Önem | Başlık | Kanıt |
|---|---|---|---|
| E1-01 | **P1** | Ele geçirme (lanet 100) v1.21 committed kaydındaki emekli odayı çözmüyor → oyuncu ODA 01 Uyanış'a, yabancı koordinata atılıyor | headless T2 (3/3 emekli oda) |
| E1-02 | P2 | Çukur ölümü fizik flush içinde senkron çalışıyor → 9 motor hatası, ceset one-way + Bekçi Blocker sunucu durumu geçici bozuk | headless T1/T1c |

---

## E1-01 · P1 · Ele geçirme geri yüklemesi emekli odayı çözmüyor (save göçü deliği)

**Dosya:satır:** [curse_manager.gd:177-206](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/curse_manager.gd:177) (`_reload_committed`), özellikle satır 188-194.

**Sorun:** `_reload_committed()` committed kaydı diskten **ham** okuyor (`SaveManager._read_with_fallback`) ve `checkpoint_room`'u `RoomManager.resolve_room_id()` ile çözmüyor. Göç (`SaveManager._migrate_retired_rooms`, [save_manager.gd:535](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/save_manager.gd:535)) yalnız **bellekteki** durumu düzeltir; committed dosya bir sonraki `commit_save`'e (mühür / Kaydet ve Çık) kadar v1.21 verisiyle kalır. Emekli 16 oda `main.tscn`'de instance edilmediği için `RoomManager.has_room(<emekli>) == false` → satır 190-191 odayı **`awakening`**'e düşürür, fakat satır 193-194 konum olarak **eski emekli odanın** checkpoint koordinatını kullanır (oda varsayılanı değil).

**Senaryo:** v1.21 oyuncusu `library_reading_cell` / `core_ascent` / `experiment_core_conduit` gibi emekli bir odadaki mühürde kaydetmiş → v1.22'ye güncelliyor → Devam Et (doğru şekilde `library_forbidden_wing` vb.'ye göçüyor) → mühre uğramadan lanet 100'e çıkıyor → ele geçirme sonrası **ODA 01 Uyanış**'ta, x=700'de (Uyanış odasının kendi checkpoint'i değil) uyanıyor. Oyuncu 15–27 oda geriye atılmış oluyor (hızlı seyahatle kurtulabilir ama bunu bilmeyen oyuncu için ilerleme kaybı hissi + resume da `save_game()` ile Uyanış'a yazılıyor, satır 216).

**Headless kanıt** (`/tmp/trr_v122_e1/t2_retired_possession.gd`, loglar `t2_<oda>.log`):
```
E1T2 legacy committed room=library_reading_cell resolves_to=library_forbidden_wing
E1T2 after_continue active=library_forbidden_wing pos=(150.0, 287.98) ...
E1T2 committed_on_disk_has_legacy_room=true
E1T2 after_possession active=awakening pos=(700.0, 287.98) life.room=awakening
--- core_ascent            -> after_continue core_threshold      -> after_possession awakening (700,288)
--- experiment_core_conduit-> after_continue experiment_quarantine -> after_possession awakening (700,288)
```

**Öneri:** `_reload_committed` içinde `room = RoomManager.resolve_room_id(room)`; oda emekliyse (veya çözüm sonrası değiştiyse) `pos = RoomManager.get_room_default_checkpoint(room)` kullan. Alternatif/ek: `load_game()` bir göç uyguladığında (`retired_room_migrated`) committed dosyayı da hemen `commit_save(&"migration", …)` ile yeniden yaz. Regresyon testi: yukarıdaki T2 betiği.

---

## E1-02 · P2 · Çukur ölümü fizik callback'inde senkron — "flushing queries" hataları ve geçici fizik desync'i

**Dosya:satır:** [built_room.gd:147](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/built_room.gd:147) (`pit.body_entered` lambda → `DeathManager.request_death` doğrudan). Zincir: [death_manager.gd:127](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/death_manager.gd:127) `death_started.emit` → [keeper_controller.gd:1038](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/keeper/keeper_controller.gd:1038) `_set_blocker(false)` → [keeper_controller.gd:650](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/keeper/keeper_controller.gd:650); ve [death_manager.gd:152](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/death_manager.gd:152) → [corpse_manager.gd:60](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/corpse_manager.gd:60) `rebuild_world_corpses` → [corpse_manager.gd:249](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/corpse_manager.gd:249) `add_child(corpse)` → [corpse.gd:36-42](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/corpse.gd:36).

**Sorun:** `body_entered` fizik sorgu flush'ı sırasında yayılır; `request_death` aynı çağrıda CollisionObject ekleyip şekil durumlarını değiştiriyor. Godot bu çağrıları **reddediyor** (durum düğümde yazılı ama fizik sunucusunda uygulanmıyor):
- ceset `CollisionShape2D.one_way_collision = true` sunucuya gitmiyor → ceset ölüm sekansı boyunca **iki yönlü katı** gövde (yorum "geçiş asla tıkanmaz" ihlali);
- Bekçi `blocker_shape.disabled = true` sunucuya gitmiyor → Blocker görünmez ama **katı** kalıyor (`shape.disabled=true`, `server_solid=true`);
- `interact.monitorable` "Function blocked during in/out signal".

İki desync de doğuşta `CorpseManager.rebuild_world_corpses()` ([death_manager.gd:561](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/death_manager.gd:561), normal karede) ve sonraki blocker döngüsüyle kendiliğinden düzeliyor; bu yüzden P2 (oyun kırıcı değil, ama log kirliliği + gelecekte kalıcı desync riski; aynı desen `memory_hazard.gd:91`, `blood_thorn.gd:227`, `player_controller.gd:368`, `GameState.damage` → `request_death` için de geçerli olabilir).

**Headless kanıt** (`/tmp/trr_v122_e1/t1_pit_flush.gd` → `t1.log`; `t1c.gd` → `t1c.log`):
```
E1T1 death_started reason=hazard in_physics_frame=true
ERROR: Can't change this state while flushing queries ... at: body_set_shape_disabled  [_set_blocker keeper_controller.gd:650 <- built_room.gd:147]
ERROR: ... body_set_shape_as_one_way_collision            [corpse.gd:36/37 <- corpse_manager.gd:249 <- death_manager.gd:152 <- built_room.gd:147]
ERROR: ... area_set_shape_disabled                        [corpse_manager.gd:249]
ERROR: Function blocked during in/out signal. Use set_deferred("monitorable", ...)  [corpse.gd:42]
(toplam 9 hata)
E1T1b before: _block_enabled=true server_solid=true
E1T1b just_after_death: shape.disabled=true server_solid=true     <- desync
E1T1b +20f: phase=0 server_solid=false                            <- doğuşta düzeldi
```

**Öneri:** `built_room.gd:147` lambda'sında `DeathManager.request_death.call_deferred(&"hazard")` (veya `request_death` başında `if Engine.is_in_physics_frame(): call_deferred(...)`); tek giriş noktasında düzeltmek tüm tehlike yollarını kapsar.

---
