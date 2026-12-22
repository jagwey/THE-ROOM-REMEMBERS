# V1 · Mekanik düzeltmeleri (M1–M5)

Test: `scripts/dev/v123_mechanics_audit.gd` (`m1 m2 m3 m4 m5`, ayrıca `capture <klasör>`). "Önce" ve "sonra" aynı denetimle ölçüldü. Düzeltme sonrası denetime birkaç ek kontrol girdi (giriş satırı, çerçeve geometrisi, ruhlar toplanırken dokunuş). M3'teki "x=780'de yürür" kontrolü de önce açık giriş satırını kapatacak şekilde düzeltildi.

| | Önce | Sonra (birleşik ağaç) |
|---|---|---|
| M1 | 16 PASS, 0 FAIL | 0 FAIL |
| M2 | 65 PASS, 20 FAIL | 85 PASS, 0 FAIL |
| M3 | 4 PASS, 8 FAIL | 0 FAIL |
| M4 | 15 PASS, 4 FAIL | 0 FAIL |
| M5 | final kendiliğinden başladı (FAIL) | 0 FAIL |

## M1 · Atılma
Oyuncu tarafında hata **yok**: klavye, düğme sinyali, iki yöne kaydırma, arayüz kilidi sonrası, yüksek lanet, beden taşırken, ters kontrol, ölüm/doğuş ve oda geçişi sonrası atılıyor; kalıcı kilit bulunmadı. `player_controller.gd` değişmedi. Neden, `hud_controller.gd` içinde Gölge Atılışı'na bağlı gizlenen dokunmatik düğmeydi (V2 düzeltti).

## M2 · Nedeni görünmeyen ölüm (Kan Dikeni)
- **Kök neden:** ikinci dokunuşta oyuncu hemen kaydırılıp öldürülüyordu; dikenin vurduğunu gösteren hiçbir şey yoktu (10 odanın 10'unda). "Diken görünmüyor" iddiası doğrulanmadı: yakından görünüyordu, zor seçilen şey bedenin düşeceği yerin işaretiydi.
- **Düzeltme:** `scripts/world/blood_thorn.gd:152-235, 281-355`. İlk dokunuş: kısa dikenler, ses ve açık uyarı ("Bir kez daha dokunursam ölürüm, bedenim burada kalır."). İkinci dokunuş: dikenler fırlar, kan, 0,36 sn duraklama, kök bedeni 0,24 sn'de yerine sürükler, sonra ölüm. İniş işareti belirginleşti. Çözüm aynı.
- Kan Dikeni kullanan 10 odanın hepsinde (ODA 02 dahil) uyarı, ölüm, beden yeri ve doğuş sınandı.

## M3 · ODA 20 ters kontrol
- **Kök neden:** terslik 360 px'lik bir alana bağlıydı (63 noktanın 43'ünde yoktu) ve `respawn_at()` bayrağı siliyordu.
- **Düzeltme:** `scripts/world/control_invert.gd:65-98, 138-180`, `scenes/rooms/mirrors_reverse.tscn` (InvertZone). Kaynak artık etkin oda: girişten çıkışa sabit, çıkınca kesin biter. İşaretler: dört kenarda soluk ayna parıltısı, giriş sesi, tek satır ("Bu odada sağla sol yer değiştirmiş. Çıkana kadar adımlarım ters."). Hedef satırı bununla uyumlu.

## M4 · ODA 23 basamaklar
- **Kök neden:** gizli iki basamak görünür ikisiyle iç içeydi.
- **Düzeltme:** yalnız `scenes/rooms/mirrors_labyrinth.tscn` verisi. 7 basamak yerine 5 ayrı basamak; iki yönde zıplamalar ve bedenle son boşluğu kapatma geçiyor. `built_room.gd` için istek yok.

## M5 · Finalin erken başlaması
- **Kök neden:** `core_defense.gd` dalga bitince `_chain_ending()` ile finali kendisi başlatıyordu.
- **Düzeltme:** dalga biter → ruhlar arınıp kristale akar → kristal ışıldar, etiketi "Son Dokunuş" olur → oyuncu dokunur → final. Toplanma sürerken dokunuş finali başlatmaz. Hazır olma durumu kayıttan türetilir; dalgadan sonra kaydedip çıkmak kilit yaratmaz.
- `scripts/world/core_defense.gd:188-300`, `scripts/world/core_crystal.gd:26-100`, `scripts/story/campaign_objectives.gd:49,73`, `scripts/autoload/puzzle_manager.gd:252,470` (hedef satırı ve günlük ipucu).
- `scripts/dev/v122_regression_audit.gd` 4a kapısı bilerek değişti: eski kendiliğinden final yerine yeni akışı sınar.

## Mevcut denetimler (birleşik ağaçta, hepsi 0 hata)
final_sequence, controls, death_loop, e2e_runner (55/55), ascent, plate_rule, curse_death_concurrency_stress (53/53), v122_regression, weak_rooms, thematic_canon, softlock_phase0, fix1_p0, curse_reload, m3_transition, clue_solvability, room_identity.
Yalnız kendi değişikliklerimle, son görsel rötuştan önce: save_quit, ability_gate_order, phase4_rooms, traversal_bot (0 hata).

## Kalan / şüpheli
- ODA 30'da hedef satırı, ruhlar toplanırken (yaklaşık 2 sn) "son kez dokun" diyor; o anda dokunan oyuncu "Ruhlar hâlâ kristale akıyor." yanıtını alır.
- ODA 23'te diken görselinin alt ucu basamağın altından biraz taşıyor (eski kusur, dokunulmadı).
- Android cihazda denenmedi; tempo (0,6 sn vuruş) gerçek oyunda bir kez izlenmeli.
- `~/.cache/trr_qa/copy/` altında paralel test için `v1b` ve `v1c` kopyaları açıldı; silinebilir.

Görüntüler: [vuruş](v1_shots/m2_strike.png) · [sürükleme](v1_shots/m2_drag.png) · [ODA 20](v1_shots/m3_entry.png) · [ruhlar](v1_shots/m5_souls.png) · [son dokunuş](v1_shots/m5_ready.png)
