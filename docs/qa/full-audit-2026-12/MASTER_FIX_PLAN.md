# THE ROOM REMEMBERS — Master Fix & Polish Plan (103 Audit Findings → Micro-Sharded Specialist Plan)

Tarih: 2026-12-13 · Temel sürüm: `v1.20.9` · Godot `4.7.2.stable` (`~/.local/bin/godot`) · Orkestratör: `antigravity_4` (Carbon)

## CEO Tasarım Kararları (Kilitlendi)
1. **Uyanış Balkon/Mahzen Akışı (`FA1-001`, `FA1-002`) — Zorunlu Keşif (A+):**
   - Fiziksel kapı grafiği ve `ROOM_ORDER` korunur.
   - Çift `3-1-4` kodu ayrılır: `awakening_passage` halkaları `3-1-4` (yarık yankısından); `awakening_seal` mührü `725` (`7-2-5`) kodunu alır (`awakening_balcony` teleskop yankısı `7`, `awakening_crypt` `PagesShrine` tableti `2`, `BedPlate` anısı `5`). `awakening_seal_echo_recall.gd` haneleri Balkon ve Mahzen'e yönlendirir.
2. **Mühür Parçaları (`FA1-003`):**
   - `library_forbidden_wing` çıkış kapısı `seal_shard_1` ister; `mirrors_shrine` çıkış kapısı `seal_shard_2` ister; Çekirdek girişi eksik parça varsa oda adıyla uyararak sert engel koyar.
3. **Hikâye & Diyalog (`FA3-001..034`) — Tam Kanon Omurgası + AI-Slop Temizliği:**
   - Tek kronoloji: **Ekim 1921 – Bahar 1927** (13 kayıtlı denek), **17 Haziran 1927 Gecesi** tek Çekirdek kırılması ve X'in cam ardındaki kilidi, **1995** dış klinikten Denek 14 (Noroi) transferi.
   - `mirrors_1927` X replikleri tek yönlü 1927 ses kaydına dönüşür; final sürprizi ve erken bilgi kapıları (`shilda_past_discovered`, `game_completed`) korunur; %91 iki-cümle Shilda ritmi ve 4. duvar talimatları temizlenir.
4. **HUD Hedefleri (`FA1-004`, `FA3-019`):**
   - `CampaignObjectives` yalnızca yön/hedef bildirir (≤70 karakter, cevapsız); açık çözüm yalnız 3 başarısız deneme/ölüm sonrası `PuzzleManager.HINTS` kademe 3'te açılır.
5. **UI & Sanat Kapsamı (`FA4-001..024`):**
   - Merkezi `torimon_ui.tres` + 9-dilim `GothicModalPanel`, `EchoTrial` HUD şeridi, `PageOrderPuzzle` (`480×308`), `SealCode` modal + Geri tuşu, `Journal`/`SessionMenu`/`TitleScreen` düzeni, tek üst bildirim kuyruğu ve piksel dokunmatik düğmeler baştan kurulur.
   - Shilda `keeper_sheet.png` beyaz saça çekilir + insan final karesi; Kurucu X (`x_sheet.png` + `portrait_x.png`) pikselli üretilir; portre dikiş/siluet/tint uyumu ve `npc_actor.gd` `-36` zemin hizası düzeltilir; Noroi'nin onaylı silueti korunarak `attack/01..03` yüz/kesik kılıç ve eksik animasyonlar (`soul_cast`, `interact`, `push`, `carry`) eklenir; tehlike/mekanik propları `Palette` kilitli piksel sanata çevrilir, 10 boş oda dekorlanır, 4 klon yan oda ayrıştırılır, 34 ölü karakter dosyası `assets/_src/legacy/` altına alınır.

---

## Mikro-Bölünmüş Dalga Haritası ve Dosya Sahipliği (Her Ajan Küçük ve Odaklı İş Alır)

### Batch 1 (Çalışıyor — Tamamlanmak Üzere)
- **`W0` (`codex/gpt-6.3-astra` xhigh):** Save/Load yaşam döngüsü (`FA2-001..004, 021, 024`, `FA5-001`, `FA1-009`).
- **`W1b` (`codex/gpt-6.3-astra` xhigh):** UI tema, modal, kitap & HUD (`FA4-001..004, 011..014, 018, 021, 023, 024`, `FA2-019, 027`).
- **`W4` (`codex/gpt-6.3-astra` high):** Test koşucuları, Linux betiği & bayat matris (`FA5-002 test, 004, 005, 007`, `FA1-010`).
- **`W2a` (`claudeAgent/claude-opus-5-5` xhigh):** `docs/specs/CANON_SPINE_2026.md` hikâye omurgası.

### Batch 2 — 5 Küçük, Çakışmasız Görev (`codex` limiti 16:28'e kadar dolu → `antigravity_2`/`antigravity_3` devri)
- **`W1-PlayerCam` (`antigravity_2/gemini-4-neon` high — 5 dosya):** `scripts/player/player_controller.gd`, `scripts/camera/follow_camera.gd`, `scripts/world/{memory_shade_walking,weight_stone,soul_spark}.gd` (`FA2-006, 007, 008, 016, 023, 027`, `FA5-002` ölü stagger temizliği).
- **`W1-KeeperCorpseGate` (`antigravity_3/claude-opus-5-5` high — 7 dosya):** `scripts/keeper/keeper_controller.gd`, `scripts/autoload/{corpse_manager,death_manager,room_manager,ending_manager,ui_gate}.gd`, `scripts/world/corpse.gd` (`FA2-005, 007, 010, 012, 013, 017, 020, 025, 027`, `FA3-005`, `FA1-007`).
- **`W1-WorldPuzzles` (`antigravity_3/gemini-4-neon` medium — 13 dosya; `an2` 3. parti Claude kotası dolu olduğu için future `an2` yalnız `gemini-4-neon` kullanır):** `scripts/world/{memory_seal_point,room_transition,echo_altar,clarity_spark,curse_barrier,core_defense,dial_puzzle,blood_thorn,code_seal_base}.gd`, `scripts/story/page_order_puzzle.gd`, `scripts/ui/hud_controller.gd`, `scripts/dev/{memory_seal_audit,m2_seal_audit}.gd` (`FA2-009, 010, 014, 015, 017, 018, 022, 025, 028`, `FA4-017, 020`, `FA5-003, 006`).
- **`W1-MicroCleanup` (`antigravity_3/gemini-4-neon` medium — basit etiket/tween/varlık temizliği):** `scripts/world/{npc_actor,interact_glow,pressure_plate,echo_trial,memory_hazard}.gd` + 4 ölü betik & 34 ölü karakter dosyasını `assets/_src/legacy/` altına taşıma (`FA4-010, 017, 020, 021 plaka, 022`, `FA2-011, 026, 027`, `FA5-003`).
- **`W1b-Verify` (`antigravity_2/gemini-4-neon` high — salt görsel doğrulama):** 16:9 ve 20:9 canlı UI ekran görüntüsü kontrolü.

### Batch 3 — 4 Küçük Uzman Görev (Akış vs Oda Dekor vs Tehlike Propları vs Karakter/Portre)
- **`W2b-FlowGates` (`antigravity_2/gemini-4-neon` veya `codex` açılırsa `gpt-6.2-sol` high):** Uyanış `725` kodu + Mühür Parçası kapıları + kayıp köşe yönlendirmeleri + `BÖLÜM I SONU ✓` (`FA1-001, 002, 003, 005, 006`).
- **`W3-RoomDecor` (`antigravity_3/gemini-4-neon` medium):** 1× prop ölçekleri, 10 boş odanın dekoru, 4 klon yan odanın ayrıştırılması & `01A`/`02A`/`02`/`07A` arka planları (`FA4-016, 019`).
- **`W3-HazardProps` (`antigravity_2/claude-opus-5-5` veya `antigravity_3/gemini-4-neon` medium):** 6 piksel tehlike/mekanik dokusu ve world renderer güncellemesi (`FA4-015`).
- **`W3-CharPortraits` (`claudeAgent/claude-opus-5-5` high):** Shilda beyaz saçlı sprite + insan karesi, Kurucu X sprite/portre, portre temizliği & Noroi cerrahi kare/FPS/yeni animasyonlar (`FA4-005..009`).

### Batch 4 — 3 Parçalı Hikâye Yazımı + 1 Çapraz Doğrulayıcı
- **`W2-Story-Act12` (`claudeAgent/claude-opus-5-5` high):** `awakening*`, `decay*`, `library*` JSON + `.tscn` metinleri, `memory_shrine.gd`, `nook_record.gd`.
- **`W2-Story-Act34Finale` (`antigravity_3/claude-opus-5-5` veya `claudeAgent/claude-opus-5-5` high):** `experiment*`, `mirrors*`, `core*` JSON + `.tscn` metinleri, `final_sequence.gd`, `story_beat.gd`, `keeper_controller.gd`, `ordered_relic.gd`.
- **`W2-ObjectivesHints` (`antigravity_2/gemini-4-neon` medium):** `campaign_objectives.gd` (47 oda ≤70 krk cevapsız hedef), `puzzle_manager.gd` (`HINTS`), `README.md` (`FA3-016`), `lore_canon_audit.gd`, `dialogue_lint_audit.gd`.
- **`W2-Verify` (`antigravity_3/gemini-4-neon` high):** AI-slop, zaman çizelgesi ve reveal-gate çapraz doğrulaması.

### Batch 3b — Astra Genel Backend, Ses, Animasyon & Arkaplan Debug
- **`W-Astra-BackendAudioDebug` (`codex/gpt-6.3-astra` high — salt rapor):** `docs/qa/full-audit-2026-12/astra_backend_audio_anim_audit.md` — `AudioManager`/`.ogg` uyumu, `.tres`/`.play()` animasyon tutarlılığı, 47 odada `bg_region`/`ALT_FAR_ROOMS`/`ext_resource`/katman uyumu, autoload sinyal/sızıntı taraması (bulunan gerçek hatalar Batch 4 öncesi/sırasında giderilir).

### Batch 5 — Bağımsız Son Doğrulama & Dokümantasyon
- **`V-Code` (`codex/gpt-6.2-sol` xhigh):** Tam diff/durum incelemesi + `godot --headless --path . --import` + `bash docs/gelistirme/run_audit.sh --full` (`76+` denetim `0` hata).
- **`V-Visual` (`antigravity_2` / `claudeAgent` yüksek görsel doğrulama):** Tüm yeni karakter, tehlike, oda ve UI ekran görüntülerinin görsel onayı.

### Batch 6 — `v1.21.0` Sürüm Çıkışı & GitHub Release (Kullanıcı Onaylı: `full herşey bitince hataları çöz release çıkar githuba`)
- `project.godot` `config/version` (`1.21.0`) + `export_presets.cfg` `version/code` (`71`) & `version/name` (`1.21.0`) artışı.
- `PROGRESS.md` + `README.md` final güncelleme → temiz commit.
- Android `arm64` APK derleme (`TheRoomRemembers-1.21.0-android-arm64.apk`) + her iki repoya (`jagwey/THE-ROOM-REMEMBERS-release` ve `jagwey/THE-ROOM-REMEMBERS`) release açma + en yeni 4'ten eski sürümleri silme (`gh release delete --cleanup-tag --yes`).
- `PROGRESS.md` & `README.md` son güncelleme.
