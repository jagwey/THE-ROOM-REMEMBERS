# D4b Bağımsız Oyun Testi 2 — İlk Oyuncu Hikâye, N1 & Yönlendirme (`pt_neon1`)

**P0: 0 · P1: 5 · P2: 6**

> Salt-okunur denetim · Tarih: 2026-12-22 · İzole çalışma alanı: `trr pt_neon1` (`sync` + 5 headless denetim) + ODA 01–30 / 01A / Final tam metin ve akış incelemesi.
> Kapsam dışı (kullanıcı kararı, değerlendirilmedi): tüm karakter/portre sprite'ları (`A1/A2`, `assets/characters/`, `assets/portraits/`) ve `U1` HUD yerleşim seçimi.

---

## 1. Kapsam İçi Maddeler — Özet Durum

| Madde | Durum | Özet Kanıt |
|---|---|---|
| **N1** (süreklilik, erken spoiler, zaman çizelgesi) | **KALDI** | `P1-1` (7 ses vs 9 kişi), `P1-2` (Günlük zaman çizelgesi + ruh listesi erken spoiler), `P1-3` (`cs03` `Coat` üzerinde, `needs` kilitsiz), `P2-2` (opsiyonel fotoğraf varsayımı). 1927 / 1995 / 68 / 13 denek / Denek 14 / `X` kuralı ana diyaloglarda tutarlı (`lore_canon_audit`: 0 fail). |
| **N4** (ayna replikleri) | **GEÇTİ** | Eski 3× tekrarlanan *"Aynalara uzun bakma / İçlerinde kalanlar oldu"* tamamen kaldırılmış. `scripts/world/mirror_talk.gd:19-82` altı oda boyunca doğal, tekil ve kademeli bir anlatı kuruyor (`mirrors_reverse` → `mirrors_1927`); ikinci temas `scripts/keeper/keeper_controller.gd:863-864` ile tek kısa satıra inmiş. (Not: `mirrors_1927` içindeki *"dokuz kişi"* sayısı `N1` / `P1-1` altında raporlandı.) |
| **K-09 v2** (*Unutulanların Kitabı*) | **GEÇTİ** *(NOT)* | ODA 13 `scripts/story/page_order_puzzle.gd:173-222` → `cs05_memory_book` → `memory_book_taken` → `ev_memory_book` → `scripts/autoload/death_manager.gd:25-26,655-667` (öncesi aşınma, sonrası geri getirme toast'u) → `scripts/ui/hud_controller.gd:2288-2303` → `data/dialogue/experiment_intake.json:24-27` → `scripts/story/final_sequence.gd:269,286` (*"Kitaba bakmama gerek yok."*) zinciri eksiksiz bağlanıyor. Kalan küçük pürüzler: `P2-1`, `P2-5`. |
| **cs01–cs06 / fin02b** (altyazı & okunabilirlik) | **KALDI** | `P1-4`: `cs04` (3.96 sn → ~49 kr/sn), `cs03` (4.42 sn → ~42 kr/sn) ve `cs05` (5.00 sn → ~38 kr/sn) altyazıları okunamadan geçiyor. `P1-3`: `cs03` yanlış düğüme bağlı. `P2-3`: `cs01` son iki satırı az önce çözülen bulmacanın komutunu tekrarlıyor. `fin02b_shard_pull` (13.5 sn, `final_sequence.gd:909-917`) bilinçli olarak altyazısız ve öncesi/sonrası diyalogla temiz çerçevelenmiş (**NOT**). |
| **Bulmaca yönlendirmesi** | **GEÇTİ** *(NOT)* | `CampaignObjectives` (31 oda + dinamik dallar) ≤70 kr ve cevapsız; `PuzzleManager.HINTS` `goal`/`orientation` rakam sızdırmıyor; `clue_solvability_audit.gd` **67/67 PASS**; ODA 20 ters yön uyarısı (`control_invert.gd`) ve ODA 30 son dokunuş yönlendirmesi (`campaign_objectives.gd:44-49`, `core_crystal.gd`, `core_defense.gd`) net. Küçük pürüzler: `P2-4`. |
| **U3** (Shilda ölüm sözü & metin akışı) | **KALDI** | Normal akışta ilk ölüm (`death_manager.gd:379-406`, `MOURNING_READ_CPS=13.0 + 0.5 sn`) ve tekrar ölüm (`wait_mourning_hint`, `MourningHintLayer` SafeArea kilidi) rahatça okunuyor. Ancak `P1-5`: açık bir diyalog/fısıltı varken gelen tekrar ölümde `hint.visible = not DialogueManager.is_open` nedeniyle *"Yine düştün."* hiç görünmüyor. |

---

## 2. Koşulan Otomatik Denetimler (`trr pt_neon1`)

Komut dizisi: `trr pt_neon1 sync` → 5 adet `trr pt_neon1 test <betik>` (tam çıktı: `/tmp/trr_pt_neon1/audits.log`).

| Denetim | Sonuç | Özet Çıktı |
|---|---|---|
| `v123_narrative_audit.gd` | **GEÇTİ** (`exit 0`) | `V123N DONE passes=255 failures=0` |
| `clue_solvability_audit.gd` | **GEÇTİ** (`exit 0`) | `CLUE SUMMARY pass=67 fail=0` |
| `lore_canon_audit.gd` | **GEÇTİ** (`exit 0`) | `LORE failures=0` |
| `dialogue_lint_audit.gd` | **GEÇTİ** (`exit 0`) | `LINT done failures=0` · 3 `WARN shilda_rhythm` (`awakening_vigil/meeting`, `decay_garden/garden_bench`, `decay_greenhouse/shared_seal`, her biri `2/3`) |
| `dialogue_data_audit.gd` | **GEÇTİ** (`exit 0`) | `DIALOGUE lines=107 words=759 files=10` · `DIALOGUE done failures=0` |

---

## 3. Bulgular (Kanıta Dayalı)

### P1 — İlk Oyuncu Deneyimini Doğrudan Zedeleyen Bulgular (5)

#### `P1-1` (`N1`) · "Yedi ses" (7 ruh) ile `mirrors_1927` "dokuz kişi" arasındaki sayı kopukluğu
- **Dosya:satır:**
  - `scripts/autoload/soul_manager.gd:16-34` (`SOULS` toplam **7** ruh: `library_hall` 2, `experiment_quarantine` 3, `experiment_authority` 2; HUD `0/7`).
  - `scenes/rooms/library_hall.tscn:138-141` (Arşivci: *"Bu tesiste **yedi ses** dolaşıyor, ikisi bu rafların arasında."* / Kanıt: *"Tesiste **yedi ses** dolaşıyor, kapı açılmadan çıkamıyorlar."*).
  - `scripts/world/mirror_talk.gd:65-67` (Noroi: *"Camda **dokuz kişi** var. Ortalarında bir yer boş."* / Shilda: *"**Dokuzu** da o gece içerideydi. Boş yeri bana ayırdıklarını sanıyordum."*).
  - `scripts/world/mirror_glass.gd:85-90` (`mirrors_1927` grubu 9 siluet çiziyor).
- **İlk oyuncu etkisi:** Oyuncu ODA 10'dan itibaren 7 ruh toplayıp Günlük'te `7/7` görürken, ODA 25 aynasında *"Dokuzu da o gece içerideydi"* repliğiyle karşılaşıyor. 13 denekten 9'unun o gece içeride olması kendi içinde olası olsa da, Dalga 2A'da 9→7 ruh düşüşünden sonra 9 kişi vs 7 ruh farkını açıklayan hiçbir bağ cümlesi kalmamış; sayı çelişkisi gibi okunuyor.
- **Öneri:** Ya `mirrors_1927` aynasındaki grup + `mirror_talk.gd:66-67` *"yedi kişi / yedisi"* olarak `SoulManager` ile hizalanmalı ya da `mirror_talk.gd` içine iki kişinin o geceden sonra dağıldığını/sustuğunu bağlayan yarım cümlelik bir köprü eklenmeli.

#### `P1-2` (`N1`) · Günlük'te erken spoilerlar (ODA 01'de geç oda/ruh listesi + ODA 04/16/25'te erken Zaman Çizelgesi)
- **Dosya:satır:**
  - `scripts/ui/journal_ui.gd:536-542`: `if SoulManager.collected_count() > 0 or SoulManager.total_count() > 0:` — `total_count()` sabit `7` olduğundan **ODA 01'den itibaren** Günlük açan oyuncu, Arşivci'yi (ODA 10) görmeden 9 oda önce *"Parçalanmış Ruhlar 0/7"* başlığı altında `Hafıza Kütüphanesi`, `Karantina Mahzeni`, `Yetki Masası` oda adlarını ve ruh sayımını görüyor.
  - `scripts/autoload/game_state.gd:554-560`: `1921` zaman çizelgesi girdisi `diary > 0` koşuluyla açılıyor → ODA 04'te (`scenes/rooms/awakening_vigil.tscn:11`) `S.'nin Günlüğü I` okunur okunmaz *"Araştırma Yardımcısı S."* unvanı (kanon kapısı R6: ODA 12 `library_clockroom`) 8 oda erken sızıyor.
  - `scripts/autoload/game_state.gd:562-574`: `1927` (`_visited("mirrors_1927")`) ve `1995` (`_visited("experiment_intake")`) girdileri ilgili kayıt/yankı okunmadan, odaya **ayak basıldığı anda** açılıp *"Kapılar dışarıdan kilitlendi"* ve *"Denek 14 · Noroi ... tamamlanmamış bir ek işlem kaydı"* özetini veriyor.
- **Öneri:** Ruh listesi `rooms_visited` içinde `library_hall` (veya `ev_hall_beat` / ilk ruh) görünmeden gizlenmeli; Zaman Çizelgesi kapıları oda ziyareti yerine gerçek kanıt/bulmaca bayraklarına (`ev_clock_photo`/`shilda_past_discovered`, `ev_intake_file`, `mirrors_1927` solved) bağlanmalı.

#### `P1-3` (`N1` & `cs03`) · `cs03_subject_14` sinematiğinin `Admission` yerine isteğe bağlı `Coat`'a bağlı olması
- **Dosya:satır:** `scenes/rooms/experiment_intake.tscn:28,51-74`, `scripts/ui/cinematic_overlay.gd:44-47`.
- **Sorun:** `cs03_subject_14` altyazısı doğrudan kabul belgesini anlatıyor (*"1995, Denek 14. Belgeyi kendin imzaladın; o gece hafızanı sildiler. Göğsünün solunda bir iz kaldı..."*), ancak `CoatCinematicScript` belgede (`Admission`, `x=250`) değil **isteğe bağlı `Coat`** (`x=440`) düğümünde ve `needs = "intake_file"` kilidi yok.
  1. Oyuncu `Admission`'ı atlayıp önce `Coat`'a bakarsa, palto/saat kayışı diyaloğunun hemen ardından belge ve göğüs izi sinematiği bağlamsız ve erken oynar.
  2. Oyuncu HUD hedefini (`scripts/story/campaign_objectives.gd:27`: *"Kabul kaydını oku; ağırlık taşını terazi plakasına it."*) izleyip `Admission`'ı okur ve `Coat`'a dokunmadan kapıyı açarsa, ana hikâyedeki kıymık kurulum sinematiği **tamamen kaçırılır**.
- **Öneri:** `cs03_subject_14` tetiğini `Admission` (`intake_file`) düğümüne taşımak (veya `Coat` üzerinde kalacaksa `needs = "intake_file"` eklemek; birinci seçenek çok daha doğal).

#### `P1-4` (`cs03`/`cs04`/`cs05`) · Altyazı okuma hızı 38–49 karakter/sn seviyesinde (okunamadan geçiyor)
- **Dosya:satır:** `scripts/ui/cinematic_overlay.gd:44-55,412-419,860-873` + `ffprobe` video süreleri (`assets/cinematics/*.ogv`).
- **Ölçüm:**

| Klip | Video Süresi | Altyazı Satırları (Karakter) | 2. Satır Efektif Okuma Süresi* | Hız (kr/sn) | Değerlendirme |
|---|---:|---|---:|---:|---|
| `cs01_awakening_rift.ogv` | 18.00 sn | 5 zamanlı satır (11–54 kr, 2.5–3.4 sn) | 2.50 sn | ~12–18 | Rahat |
| `cs02_shilda_garden.ogv` | 5.00 sn | 60 kr / 55 kr | ~1.96 sn | ~28 | Hızlı ama okunur |
| `cs03_subject_14.ogv` | **4.42 sn** | 67 kr / **70 kr** | **~1.67 sn** | **~42** | **KALDI** |
| `cs04_night_1927.ogv` | **3.96 sn** | 57 kr / **71 kr** | **~1.44 sn** | **~49** | **KALDI** |
| `cs05_memory_book.ogv` | **5.00 sn** | 73 kr / **74 kr** | **~1.96 sn** | **~38** | **KALDI** |
| `cs06_new_horizon(.apart).ogv` | 6.00 sn | 67 kr / 65 kr | ~2.46 sn | ~26 | Kabul edilebilir |

*\*Orta noktada başlayan 0.32 sn altyazı geçişi (`0.14 + 0.18`) ve kapanıştaki `FADE_OUT_SEC = 0.22 sn` düşülmüş tam opak süre.*
- **İlk oyuncu etkisi:** Özellikle mobilde, gözler hem video karesine hem alt banda bakarken `cs04`, `cs03` ve `cs05` ikinci cümleleri bitirilmeden sahne kapanıyor.
- **Öneri:** Bu üç klipte video bitince son karede (veya poster üstünde) altyazı okuma süresini (`~18 kr/sn`, en az +1.5–2.0 sn) tamamlayacak kuyruk tutma süresi eklenmeli ya da satırlar ~40–45 karaktere kısaltılmalı.

#### `P1-5` (`U3`) · Açık diyalog/fısıltı varken gelen tekrar ölümde Shilda'nın yas sözü gizleniyor
- **Dosya:satır:** `scripts/autoload/death_manager.gd:136-226`, `scripts/keeper/keeper_controller.gd:662-664,704`.
- **Kök neden:** `DeathManager.request_death()` içinde `DialogueManager.clear()` yalnızca `mourn_corpse()` **bittikten sonra** (satır 226) çağrılıyor. `keeper_controller.gd:704` ise `hint.visible = not DialogueManager.is_open` koşuluyla baş-üstü fısıltıyı gizliyor. Oyuncu ekranda bir diyalog/fısıltı açıkken (`control_invert.gd`, `mirror_glass.gd`, `awakening_room.gd`, `encounter_zone.gd` vb.) ilk-olmayan bir ölüm yaşarsa, `mourn_corpse()` `wait_mourning_hint("Yine düştün.")` süresini beklerken etiket görünmez kalır; ilk ölümde ise yas satırları eski diyaloğun arkasına kuyruklanıp 15 sn sınırı içinde yarışır.
- **Öneri:** `DeathManager.request_death()` başında (`is_dying = true` anında, `mourn_corpse` öncesi) açık olan oynanış diyaloğunu temizlemek (`if DialogueManager.is_open: DialogueManager.clear()`).

---

### P2 — Küçük Süreklilik, Uyarı ve Cila Bulguları (6)

1. **`P2-1` (`K-09 v2`) · `memory_book_taken` `STORY_FLAGS` listesinde eksik + Günlük sol başlığı güncellenmiyor:**
   - `scripts/autoload/game_state.gd:82-87` içinde `&"memory_book_taken"` tanımlı değil; `scripts/story/page_order_puzzle.gd:184` her çalıştığında `push_warning("Bilinmeyen hikâye bayrağı: memory_book_taken")` üretiyor (`SaveManager` yine de kaydediyor). Ayrıca kitap alındıktan sonra `journal_map.gd:211` ve `hud_controller.gd:2288` *"Unutulanların Kitabı"* başlığına geçerken `scripts/ui/journal_ui.gd:212` sol başlık `"Günlük"` kalıyor.
2. **`P2-2` (`N1`) · ODA 28'de opsiyonel fotoğraf/paltoya koşulsuz atıf:**
   - `data/dialogue/core_memory_vault.json:12` (*"Fotoğrafın iki yarısı da bende. Arkasında benim yazım: «Sesini kaybetmeyeceğim.»"*) ve `scenes/rooms/core_memory_vault.tscn:116` (`repeat_line`) ODA 02 `Photo` (`awakening_balcony.tscn:67`) ve ODA 16 `Coat` (`experiment_intake.tscn:67`) tamamen opsiyonel olmasına rağmen koşulsuz oynuyor; ikisinden biri görülmediyse replik havada kalıyor.
3. **`P2-3` (`cs01`) · `cs01_awakening_rift` son iki satırının tekrar hissi:**
   - `scripts/keeper/keeper_controller.gd:945` ve `scripts/ui/cinematic_overlay.gd:73-80`: `cs01_awakening_rift` (18 sn) oyuncu `awakening_vigil` `meeting` diyaloğunu dinleyip gölgeyi sağ kapıya kadar takip ettikten **sonra** oynuyor; buna rağmen 11.6–17.7 sn altyazıları (*"Kimsin sen?"* / *"Sağdaki kapıya kadar izimi sür."*) konuşmacısız olarak az önce yaşanan konuşmayı ve çözülmüş bulmaca komutunu tekrarlıyor.
   - **NOT (`fin02b_shard_pull`):** `scripts/story/final_sequence.gd:909-917` (13.5 sn) `timed_cues = []` ile bilinçli olarak altyazısız oynuyor; öncesi (`X` kıymık girişi) ve sonrası (`Shilda`: *"Noroi! Göğsünden ne çıkardınız öyle…?"*) ile akış temiz.
4. **`P2-4` (Yönlendirme / K-16) · Kapı kilit repliğinde 4. duvar tuş sızıntısı & Günlük ipucu düğmesi `max_hint_tier` uyumu:**
   - `scripts/world/room_transition.gd:400,405`: `msg = "Mor mühür. Ruh Kesimi'ni kullan (%s)." % MobileInputManager.control_name(&"skill")` metni konuşmacılı `DialogueManager.say("Noroi", msg)` olarak veriliyor (K-16 kuralı: tuş bilgisi toast olmalı; `dialogue_lint_audit.gd` değişken ataması yüzünden atlamış).
   - `scripts/ui/journal_ui.gd:487-498`: Ayarlarda İpucu Seviyesi `max_hint_tier() < 3` iken bile Günlük'teki *"Sonraki İpucu (2/3 → Çözüm)"* düğmesi aktif görünüp tıklamada sessizce etkisiz kalıyor.
5. **`P2-5` (`K-09 v2`) · Shilda sargı repliği kitap sonrası hâlâ "Sen unuttun" diyor:**
   - `scripts/keeper/keeper_controller.gd:1137-1138`: *"Vurduğun yer hâlâ ağrıyor. / Sen unuttun ama ben unutmadım."* repliği `memory_book_taken` sonrası için bir varyant ayırmıyor.
6. **`P2-6` (Üslup / Lint WARN) · Shilda ritim uyarısı (3 JSON seti):**
   - `dialogue_lint_audit.gd` raporu: `data/dialogue/awakening_vigil.json/meeting` (`2/3`), `data/dialogue/decay_garden.json/garden_bench` (`2/3`), `data/dialogue/decay_greenhouse.json/shared_seal` (`2/3`) kısa-kısa iki cümle oranını (%35) aşıyor.

---

## 4. Olumlu Gözlemler (İlk Oyuncu Akışı)
- **Zaman çizelgesi ve X kuralı:** Aktif diyaloglarda 1921 (açılış/sera) → 1923 (sera kapatma) → 1926 (yanlış sayı) → 9 Mart 1927 (reddedilen kapatma) → 17 Haziran 1927 03:14 (tek kırılma, saatlerin durması) → 1995 (Denek 14, Ses ve Hafıza Kliniği, +68 yıl) → Final (kıymık + X + Kızıl Ay) omurgası temiz; `X` harfi `mirrors_1927` öncesinde hiçbir yerde sızmıyor; Shilda adı ODA 09 öncesinde sızmıyor (`DialogueManager.resolve_whisper_speaker` ve `CampaignObjectives` korumaları sağlam).
- **ODA 13 → Final *Unutulanların Kitabı* duygusal yayı:** Ölüm sonrası *"Anıların kenarları silikleşiyor…"* toast'unun ODA 13'ten sonra *"Unutulanların Kitabı anıları geri getirdi"* parıltısına dönmesi ve finalde Noroi'nin *"Kitaba bakmama gerek yok. Bu kez gerçekten unutmadım, adın aklımda."* repliğiyle kapanması ilk oyuncu için çok tatmin edici bir anlatı ödülü kuruyor.
- **Bulmaca yönlendirmesi:** 31 odanın tamamında HUD hedefi yön veriyor, çözüm kod/sırasını sızdırmıyor; ODA 20 ters kontrol hem görsel çerçeve hem diyalogla (`control_invert.gd`) ilk girişte uzun, sonraki girişlerde *"Yine ters."* olarak temiz bildiriliyor; ODA 30 son dokunuşta ruh akışı bitmeden finalin başlamaması net açıklanıyor.
