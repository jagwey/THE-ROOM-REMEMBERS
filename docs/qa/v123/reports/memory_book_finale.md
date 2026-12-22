# v1.23 — Unutulanların Kitabı (K-09 v2), Shilda İnsan Formu Öngörüsü & Kızıl Ay Finali Raporu

**Tarih:** 2026-12-22  
**Motor:** Godot `4.7.2.stable.official.ed1daf0bf` (izole doğrulama: `/tmp/trr_membook_fin/proj`, `TORIMON_TEST=1`)

## Özet
1. **K-09 v2 Kanonu (`Unutulanların Kitabı`):**
   - `docs/specs/CANON_SPINE_2026.md` K-09 v2, §3.4.10 ve §3.5 ile güncellendi: Çekirdek kıymığı Noroi'yi ölümde geri döndürür ama her ölüm hafızasını gerçekten aşındırmaya çalışır; önceki unutulmuş döngülerde Noroi unuturken Oda ve Shilda her şeyi hatırlamıştır.
   - **ODA 13 (`scripts/story/page_order_puzzle.gd`):** Mevcut tüm satırlar ve kilit açmalar (`library_page_order`, `experiment_unlocked`, `ev_own_seal`, kapı `focus_pulse`, kayıt) korunarak hemen ardından sayfanın altından **`Unutulanların Kitabı`** ortaya çıkar: keşif diyaloğu → `CinematicOverlay.play_once(..., "cs05_memory_book")` → `GameState.set_story_flag(&"memory_book_taken", true)` + `ev_memory_book` kanıtı/günlük notu + `HUD.flash_memory_book("Unutulanların Kitabı alındı")` → 2 kapanış satırı.
   - **HUD & Harita (`scripts/ui/hud_controller.gd`, `scripts/ui/journal_map.gd`):** `memory_book_taken` bayrağı açılınca günlük düğmesi ipucu ve harita başlığı **`Unutulanların Kitabı`** olarak güncellenir; `flash_memory_book(toast_text)` kısa kızıl-altın düğme parıltısı (≤1.32 parlaklık sınırı) ve toast üretir.
   - **Yeniden Doğuş (`scripts/autoload/death_manager.gd`):** Tüm N1 düzenlemeleri ve ilk ölüm replikleri (`"Öldüm… ama geri geldim."` / `"Bedenim hâlâ orada duruyor."`) birebir korundu. ODA 13 öncesi ilk olmayan ölümlerde döngü başına tek, spam yapmayan hafıza aşınması bildirimi (`"Anıların kenarları silikleşiyor…"`), ODA 13 sonrasında ise her yeniden doğuşta bloklamayan `HUD.flash_memory_book("Unutulanların Kitabı anıları geri getirdi")` tetiklenir.
   - **Aktif Diyaloglar:** `data/dialogue/experiment_intake.json`, `data/dialogue/mirrors_gallery.json` ve `data/dialogue/core_memory_vault.json` önceki unutulmuş döngüler, ölüm sonrası hafıza aşınması ve kitap çapasıyla hizalandı.

2. **`CinematicOverlay` (`scripts/ui/cinematic_overlay.gd`):**
   - `CUTSCENES` tablosuna `"cs05_memory_book"`, `"cs06_new_horizon"` ve `"cs06_new_horizon_apart"` (≤90 karakter, `…` kullanan, yasak köksüz Türkçe altyazılarla) eklendi.
   - `resolve_video_path()` / `resolve_poster_path()` ile `"cs06_new_horizon_apart"` ayrı dosyası yoksa `"cs06_new_horizon"` medyasını kullanır; Flow `.ogv`/`.png` varlıkları henüz `assets/cinematics/` içine taşınmadan önce temiz gotik gradyan + Ken Burns yedeğiyle hem canlı hem headless ortamda hatasız çalışır, varlıklar eklendiğinde otomatik gerçek medyayı oynatır.

3. **Shilda İnsan Formu Öngörüsü + Kaçış & Kızıl Ay Finali (`data/dialogue/core_threshold.json`, `scripts/story/final_sequence.gd`):**
   - `core_threshold.json` içine mühür kırılmadan önce Shilda'nın bekçi bağının kopup ölümlü insan formuna döneceğini açıklayan 2 net öngörü satırı eklendi.
   - `final_sequence.gd` içindeki tüm D3a `_seal_break()` ve `_flash_screen()` düzenlemeleri ile tüm mevcut `last_run` anahtarları birebir korundu.
   - `_shilda_human()` sonrası dönüşüm tepkisi netleştirildi (`set_human_form(true)`, `human=true`, `human_idle=true`).
   - `_portal_leave()` sonrasında oda sarsılır, Noroi dizlerinden doğrulur (`release_held_pose()`), *Unutulanların Kitabı* karşılığı söylenir (`"Kitaba bakmama gerek yok. Bu kez gerçekten unutmadım, adın aklımda."`), yeni **`_escape_through_gate(together)`** aşamasıyla parlayan çıkış kapısından geçilir (`escaped_gate=true`), ardından `cs06_new_horizon` / `cs06_new_horizon_apart` (gizemli **Kızıl Ay** Bölüm II kancası — Bölüm I için uydurma Ay lore'u yok) oynatılıp `_title_card()` / `_credits()` / `_finish()` akışına geçilir.

4. **Denetim Senkronizasyonu:**
   - `scripts/dev/final_sequence_audit.gd`, `scripts/dev/v123_narrative_audit.gd`, `scripts/dev/lore_canon_audit.gd` yeni akış ve kanon kontrolleriyle genişletildi.
   - `scripts/dev/paket_b_canon_audit.gd` satır 283'te `CUTSCENES` boyut denetimi `== 4` yerine `>= 4` yapılarak 4 temel Paket B ara sahnesinin zorunluluğu korunurken yeni `cs05`/`cs06` girdileriyle uyumlu hale getirildi.

## Doğrulama Sonuçları (İzole `/tmp/trr_membook_fin/proj`, Godot 4.7.2)

| Denetim | Çıkış Kodu | SCRIPT ERROR | Durum |
|---|---:|---:|---|
| `dialogue_lint_audit.gd` | 0 | 0 | PASS (10/10 kural = 0 hata) |
| `dialogue_data_audit.gd` | 0 | 0 | PASS |
| `story_fill_audit.gd` | 0 | 0 | PASS |
| `lore_canon_audit.gd` | 0 | 0 | PASS (0 FAIL, 0 WARN) |
| `story_flags_audit.gd` | 0 | 0 | PASS |
| `clue_solvability_audit.gd` | 0 | 0 | PASS |
| `v123_narrative_audit.gd` | 0 | 0 | PASS (255/255) |
| `final_sequence_audit.gd` | 0 | 0 | PASS (`together`, `escaped_gate`, `cs06_new_horizon`) |
| `v123_fx_audit.gd` | 0 | 0 | PASS (D3a `_seal_break` / `_flash_screen` korundu) |
| `death_loop_audit.gd` | 0 | 0 | PASS (N1 + K-09 v2 korundu) |
| `keeper_anim_audit.gd` | 0 | 0 | PASS (N1 korundu) |
| `paket_b_canon_audit.gd` | 0 | 0 | PASS |
| `phase3_rooms_audit.gd` | 0 | 0 | PASS |
| `phase4_rooms_audit.gd` | 0 | 0 | PASS |
| `thematic_canon_audit.gd` | 0 | 0 | PASS |
| `apart_smoke.gd` (izole `/tmp`) | 0 | 0 | PASS (`apart`, `shilda_departed`, `escaped_gate`, `cs06_new_horizon_apart`) |

- `git diff --check` tüm dokunulan dosyalarda temiz (`0` beyaz boşluk / çatışma hatası).
- Yasaklı hiçbir dosya (`awakening_balcony.tscn`, `awakening_passage.tscn`, `blood_thorn.gd`, `corpse.gd`, `sequence_step.gd`, `echo_interactable.gd`, `interact_glow.gd`, `memory_hazard.gd`, `assets/characters/`, `assets/cinematics/`, `docs/specs/refs/staging/`, `PROGRESS.md`, `README.md`) değiştirilmedi.
