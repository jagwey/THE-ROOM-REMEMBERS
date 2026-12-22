# v1.23 P2: kod, diyalog ve test maddeleri

Kalıcı denetim: `scripts/dev/v123_p2_audit.gd` (`p1`–`p9`, ayrıca ekransız `capture <klasör>`). `run_audit.sh` `*_audit.gd` dosyalarını kendisi topladığı için ek kayıt gerekmedi.

| # | Sorun | Değişiklik | Kanıt |
|---|---|---|---|
| 1 | Köprüye yerleşen bedenin yuvarlak halesi Noroi'nin arkasında parlıyordu. | `scripts/world/corpse.gd:75`: yalnız kalas köprüdeki bedene `suppress_halo`. ODA 23'teki kalas köprü de aynı kuralı kullanır. | `p1`: gerçek diken ölümünden ve bedenler yeniden kurulduktan sonra hale yok, etiket ve dokunuş hedefi duruyor; sıradan beden halesini koruyor. Görüntüye bakıldı. |
| 2 | ODA 29 çiçeği test ortamında `core_bloom_weight`'i kendisi çözüyordu; bozuk perde fark edilemezdi. | Kısayol silindi (`scenes/rooms/core_bloom_garden.tscn:106`). `v123_narrative_audit.gd:478` durumu kendisi kuruyor. | `p2`: normal atılma perdeye değiyor ama açmıyor, çiçeğe dokunmak çözmüyor, Gölge Atılması açıyor. |
| 3 | Gölge Atılması göçü yalnız bulunulan odaya bakıyordu; ileri gidip geri yürüyen eski kayıt yeteneksiz kalıyordu. | `scripts/autoload/save_manager.gd:756`: `rooms_visited` de okunuyor. `:583` ve `:743` metin olmayan öğelere karşı güvenli. | `p3`: 16 durum (geçip dönmüş, hiç varmamış, yalnız tapınağa varmış, emekli kimlikler, eksik/bozuk liste, StringName). |
| 4 | ODA 28, isteğe bağlı iki fotoğraf yarısını hep görülmüş sayıyordu. | `core_memory_vault.json:13-16`: ikisi / yalnız balkon / yalnız palto / hiçbiri için dört satır. `dialogue_data.gd:96-100`: yeni `lore` ve `relic` koşulları. `core_memory_vault.tscn:116` ve kanıt metni artık fotoğraf varsaymıyor. | `p4`: dört durum ve kimliklerin gerçek nesnelere bağlı olduğu. |
| 5 | cs01'in son iki altyazısı az önceki konuşmayı ve bulmaca yönergesini tekrarlıyordu. | `cinematic_overlay.gd:77-78`: "Sen de ona bakıyorsun." / "Gitmiş. Geriye bir zambak kalmış." Üçüncü satır saniyede 17,7 karakterdi; bitişi 10,8'den 11,2 sn'ye alındı (`:76`). | `p5`: sıra, süre (en çok 17 karakter/sn), tekrar ve isim denetimi. |
| 6 | "Sen unuttun ama ben unutmadım." kitap alındıktan sonra yanlıştı. | `keeper_controller.gd:1140`: kitaptan sonra "Bunu da kitabına yaz." | `p6`: kitaplı ve kitapsız, birer kez. |
| 7 | İpucu sınırı 3'ün altındayken günlük düğmesi etkin görünüp hiçbir şey yapmıyordu. | `journal_ui.gd:484`: sınırda düğme kapanıyor ve "Ayarlarda İpucu: Yok (1/3)" gibi nedeni yazıyor. | `p7`: üç ayar, basış sayısı, etiketin sığması. Görüntüye bakıldı. |
| 7b | Kapı kilidi repliğindeki tuş ipucu. | **Zaten kapalıydı:** `room_transition.gd:403-404` tuşu bildirimde gösteriyor. | Kod okundu. |
| 8 | Üç sette kesik ritim uyarısı. | `awakening_vigil.json:7`, `decay_garden.json:8`, `decay_greenhouse.json:8` doğal cümleyle yazıldı; lint gevşetilmedi. | `p8` ve `dialogue_lint_audit`. |
| 9 | ODA 23 dikeninin ucu basamağın altına taşıyordu. | `blood_thorn.gd:19,57,195`: `surface_y`; `mirrors_labyrinth.tscn:113` = 270. | `p9`: görselin altı tam y=270, tam piksel, dokunma alanı aynı (44×18); balkon dikeni 288'de. Görüntüye bakıldı. |
| 10 | ODA 01 diken temposu (~0,6 sn) izlenecekti. | **Değişiklik yok.** 0,36 + 0,24 sn, oyuncu "Bir kez daha dokunursam ölürüm, bedenim burada kalır." uyarısından sonra ikinci kez bilerek dokununca başlar ve girişler kilitlidir. Kaçma penceresi değil ölüm animasyonudur; tepki süresiyle haksızlık doğmaz. | Kod okundu (`blood_thorn.gd:25-26,275-315`). |

## Denetim sonuçları (22 Aralık 2026, özel kopyada, `TORIMON_TEST=1`)

32 denetimin 32'si çıkış kodu 0 ile bitti; loglarda `FAIL`, `SCRIPT ERROR` veya `LINT WARN` yok.

- **İstenenler:** dialogue_lint, dialogue_data, lore_canon, v123_narrative, v123_mechanics, v123_rooms, story_flags, clue_solvability, save_robustness, final_sequence, e2e_runner, traversal_bot, v122_regression.
- **Dokunulan alanlar:** v123_p2 (104 kontrol), v123_ui, v123_fx, settings, journal_layout, room_identity, paket_b_canon, fix1_p0, curse_reload, puzzle_traversal, phase4_rooms, release, tap_interact, keeper_anim, thematic_canon, save_robust, softlock_reset, weak_rooms, story_fill.

İlk p2 koşusunda 4 hata çıktı. Üçü denetimin bedeni yanlış düğüm türünde aramasındandı. Dördüncüsü gerçekti: cs01'in üçüncü altyazısı fazla hızlıydı, düzeltildi.

## Doğrulanmayanlar ve notlar

- Yeni cs01 altyazıları video üstünde izlenmedi; yalnız metin, süre ve sıra denetlendi. Klip değişirse son iki satıra yeniden bakılmalı.
- Android cihazda deneme yapılmadı.
- ODA 23'te kalas kurulduktan sonraki halesiz beden ayrıca görüntülenmedi; aynı kod yolunu ODA 02 sınıyor.
- `v123_mechanics_audit` iki kol paralelken 84 sn sürdü. `run_audit.sh` sınırı 90 sn; yoğun makinede zaman aşımı görülebilir.
- `_migrate_soul_slash_for_late_rooms` ve `_migrate_shelf_order_for_late_rooms` hâlâ yalnız bulunulan odaya bakıyor. Madde 3 ile aynı zayıflık; görev dışı olduğu için değiştirilmedi.
