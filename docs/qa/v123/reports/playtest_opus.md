P0: 0 · P1: 0 · P2: 3

# D4b Bağımsız Oyun Testi 1: İlerleme, Softlock, Kayıt/Yükleme, Final

2026-12-22 · `pt_opus` · izole kopya (`scripts/`, `scenes/`, `data/` test sonunda repo ile aynıydı) · başsız Godot 4.7.2

**Sonuç:** Kapsamdaki maddelerde ilerlemeyi durduran hata bulunmadı. Oyun elle baştan sona oynanmadı; kanıt otomatik denetimler, hedefli yoklama ve kod okumasıdır.

## Maddeler

| Madde | Sonuç | Kanıt |
|---|---|---|
| M1 atılma | **GEÇTİ** | Klavye, düğme, kaydırma, yüksek lanet, taşıma, ters yön, ölüm/doğuş ve oda değişimi sonrası çalışıyor (`v123_mechanics_audit`). Yetenek şartı yok: `scripts/player/player_controller.gd:884` |
| M2 ODA 01 ölümü | **GEÇTİ** | İlk temas uyarıyor, ikincisi öldürüyor; diken ve kan ölümden önce görünüyor (`v123_mechanics_audit`) |
| M3 ODA 20 ters yön | **GEÇTİ** | Etki dört kenarda ve iki kapıda sürüyor, çıkınca kalkıyor, hedef metni oyuncuya söylüyor (`v123_mechanics_audit`, `scripts/world/control_invert.gd`) |
| M4 ODA 23 son basamak | **GEÇTİ** | Beş basamak ayrı; zıplamalar iki yönde de yapılabiliyor (`v123_mechanics_audit`) |
| M5 final koşulu | **GEÇTİ** | Ruhlar toplanırken final başlamıyor, kendiliğinden de başlamıyor; son dokunuş başlatıyor. Kayıttan dönünce kristal hazır (`v123_mechanics_audit`, `scripts/world/core_crystal.gd:70`) |
| K-09 v2 kitap | **GEÇTİ** (P2-1 notuyla) | Diyalog iki ayrı noktada kesildi: kilit kalmadı. Kitap alınmadan kesilince ilerleme açık kaldı, yeniden etkileşim kitabı verdi (yoklama) |
| final | **GEÇTİ** | Önkoşullar, bayrak sırası, `together` akışı, `apart` kapanış repliği, jenerik ve girişin geri verilmesi (`final_sequence_audit`). Seçim, iki değerde de kaydet/yükle sonrası korunuyor (yoklama) |
| final videoları | **NOT** | `fin02b_shard_pull` ve `cs06_new_horizon{,_apart}` dosyaları var, kod yolu okundu (`scripts/story/final_sequence.gd:297`, `:909`). Başsız koşu videoyu gerçekten oynatmıyor; cihazda izlenmeli |
| save/load | **GEÇTİ** | Yedekten dönüş, yarıda kalan yazma, final kaydı hatası ve yeniden deneme (`save_robustness_audit`); ölüm/doğuş kalıcılığı (`fa2_lifecycle_audit`) |
| ODA 01→30 zinciri | **GEÇTİ** | `e2e_runner` 55/55, `traversal_bot_audit` 0 hata. Kod okumasında tek yönlü tuzak bulunmadı. ODA 29 perdesi için P2-2'ye bakın |

## Bulgular (hepsi P2)

**P2-1 · `memory_book_taken` kayıtlı bayrak listesinde yok.**
`scripts/story/page_order_puzzle.gd:184` bayrağı yazıyor, ama `scripts/autoload/game_state.gd:81` `STORY_FLAGS` içinde bulunmuyor. Kitap her ilk alındığında şu uyarı düşüyor: `Bilinmeyen hikâye bayrağı: memory_book_taken`. Oyuncuya etkisi yok: bayrak yine saklanıyor ve kayıt kodu bilinmeyen bayrakları da yazıp okuyor (`save_manager.gd:803-816`).
Öneri: listeye ekle; `scripts/dev/story_flags_audit.gd:33` 14 bayrak beklediği için onu da 15 yap.

**P2-2 · Otomatik testler ODA 29 perdesini atlıyor.**
`scenes/rooms/core_bloom_garden.tscn:106-109` test ortamında `core_bloom_weight` bulmacasını kendisi çözüyor. Perde bozulsa bu etkileşimi kullanan denetimler fark etmez. Şu an perde çalışıyor: yoklamada normal atılma açmadı, Gölge Atılması açtı.
Öneri: bu iki kontrolü kalıcı bir denetime ekle.

**P2-3 · Eski kayıt göçü yalnız bulunulan odaya bakıyor.**
`_migrate_shadow_dash_for_late_rooms` (`scripts/autoload/save_manager.gd`, ~756), tapınağı geçip sonra geri yürümüş eski bir kayda Gölge Atılması vermez. Softlock değil: yetenek ODA 24'ten alınabilir. Kod okumasıyla bulundu, eski kayıtla denenmedi.
Öneri: `rooms_visited` listesine de bak.

## Çalıştırılan testler

| Test | rc | Çıktı |
|---|---|---|
| `v123_mechanics_audit` | 0 | `failures=0` |
| `final_sequence_audit` | 0 | `failures=0` |
| `e2e_runner` | 0 | `TOTAL: 55, PASSED: 55, FAILED: 0` |
| `traversal_bot_audit` | 0 | `failures=0` |
| `fa2_lifecycle_audit` | 0 | `FAILURES=0` |
| `save_robustness_audit` | 0 | `failures=0` |
| `v122_regression_audit` | 0 | `pass=69 failures=0` |
| `pt_opus_probe` (geçici, yalnız izole kopyada) | – | `failures=0`; ODA 29 perdesi, kitap iptali, final seçimi kaydı |

Günlükler: `/tmp/trr_pt_opus/` (yoklamanın günlüğü saklanmadı).

## Test edilmeyenler

- Gerçek video oynatma, ses ve Android cihaz/dokunmatik davranışı.
- Gerçek v1.16/v1.17 kayıt dosyasıyla yükleme.
- `apart` finalinin baştan sona akışı; kapanış repliği ve seçim kaydı doğrulandı.
- Kapsam dışı: karakter/portre görselleri (A1/A2) ve HUD seçimi (U1).
