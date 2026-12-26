# Kod düzeltmesi: CODE_REVIEW.md bulguları (2026-12-25)

## Sonuç
Altı bulgu kök nedeninden düzeltildi, test boşluğu yeni bir denetimle kapatıldı. Yeni denetim 73 kontrolden oluşuyor:
düzeltilmiş kodda 0 hata, eski kodda 26 hata veriyor. İstenen 12 denetim ve ek 3 denetim temiz. Tam set koşulmadı.
Commit, push, sürüm ve PROGRESS.md'ye dokunulmadı.

## Bulgu bulgu (P = scripts/player/player_controller.gd)
1. **Dönüşte saldırı.** Fren sırasında yüz bilerek eski yönde kalıyor, saldırı da o yüzü okuyordu.
   Artık her salınım kendi başında basılan yöne döner (P:1214-1217). Yön tek yerden okunur: `_wanted_dir()` (P:955-962;
   ters eksen, lanet kayması, ölü bölge). Yürüme, atılma ve saldırı bunu kullanır. Fren görüntüsü ve salınım ortasındaki yön değişmedi.
   - Önce: 8 dönüş durumunun 8'i ve kombo ters yöne. Sonra: hepsi doğru yöne.
2. **Savaşta ipucu = E = dokunma.** Eleme yalnız `get_interaction_candidates()` içinde (P:1361; kural P:1332-1338).
   HUD'daki kopya silindi, dokunma havuzu aynı kuralı sorar (hud_controller.gd:1000). `solve_puzzle` dolu kayıtlar elenmez (interact_glow.gd:184-187).
   - Önce: ipucu cesedi gösterirken E duvar yazısını açıyordu. Sonra: üçü de aynı hedef.
3. **Hasarda kol donması.** Sendeleme dalı erken dönüyor, kolu hiç eşlemiyordu; eşleme eklendi (P:437).
   - Önce: bakılan 14 karenin 13'ünde kol takılı. Sonra: takılma yok. Kol gövdeyi en çok 1 fizik adımı (1/60 sn) geriden izler; bu eskiden beri böyle.
4. **`soul_cast` ve `walk` kol pozu.** İkisi de `air` yerine `idle` koluna eşlendi (P:319-320).
   - Gözle bakınca fark çok küçük; `idle` ve `air` kolları neredeyse aynı çizilmiş. Belirgin görsel kazanç 3. maddede.
5. **Sınıra dayanan taş.** Taş, gidecek yeri kalıp kalmadığını tek yerden hesaplar (weight_stone.gd:112-115) ve oyuncuya "itilemiyor" der (229-230).
   Oyuncu taşın önünde durur, itme ya da koşu oynamaz (P:277-289, 482-486).
   - Önce: oyuncu taşın içinden 122 px öteye yürüyordu. Sonra: durur; geri çekilme, üstünden atlama (yük taşırken de) ve içinden çıkma çalışır.
6. **Kapı aşma.** Düzeltmeden önce normal girdilerle doğrulandı: iki odada da taş, kapı kapalıyken üstünden aşmaya yetecek yere itilebiliyor
   (`decay_weight` zıplayarak, `experiment_intake` zıplayıp atılarak). Raporun `experiment_intake` için verdiği taş konumunda ise kapı zaten açık.
   Kapı çarpışması yukarı uzatıldı: 88 → 312 px, alt kenar aynı (iki odanın ve `mirrors_gallery`nin .tscn dosyası).
   `mirrors_gallery` taşla aşılamıyor, ama kapı önündeki ceset + zıpla + atıl ile üç oda da aşılıyordu; o yüzden o da uzatıldı.
   - Önce: üç odada kapalı kapı aşılıyor. Sonra: hiçbirinde aşılmıyor; açık kapıdan geçiş ve taş yerleştirme çalışıyor.
7. **Test boşluğu.** `scripts/dev/v124_code_fix_audit.gd` (~54 sn; `only=turn,gait,stone,arm,combat,gate` ile bölünür).
   `run_audit.sh` `*_audit.gd` dosyalarını kendisi bulduğu için elle kayıt gerekmedi.
   Koşu mesafesi `RUN_BOUNDARIES`'ten türer, gerçek yol ve çizimdeki ayak süpürmesiyle karşılaştırılır (%25 pay).

## Kanıt
Kontrollerin düştüğü, eski kodda ya da kodu bilerek bozarak gösterildi:

| Bozulan şey | Düşen kontrol |
|---|---|
| Eski kod | 26: dönüş 9, taş sınırı 6, kol 3, savaş hedefi 5, kapı 3 |
| Frende yüz hemen dönsün | 4: fren görüntüsü |
| Salınım ortasında yüz dönsün | 10: sabit yön, kombo, yönsüz saldırı |
| Adım ilerlemesi ×0,7 | 2: döngü yolu 154,6 px, tablo 108,5 |
| Koşu tablosu 320 px'e ölçeklensin | 2: çizim 52,2 px, tablo 148,9; döngü tamamlanmıyor |
| Adım sesi kareleri [2, 6] | 1: temas kareleri |
| Taş temas mesafesi 90 px | 1: ölçülen 89,8, beklenen 43,5 |

Fren gücünü düşüren ilk bozma denemesi hiçbir kontrolü düşürmedi: fren **gücünü** ölçen kontrol yok, yalnız görüntüsü denetleniyor.
Koşu mesafesi ve adım karesi kontrolleri eski kodda geçer; orada hata yoktu, ileride tablo ile karelerin ayrışmasını yakalarlar.

Temiz (hepsi 0 hata, betik hatası yok): push, plate_rule, jump, stress_weight_stone, v124_regression, door, interact, v123_ui, v123_p2,
v123_mechanics, m1_stress, thematic_canon; ek olarak tap_interact, move_time, v123_rooms.
Kareler: [canlı oyun](code_fix/kol_canli_once_sonra.png), [tek tek pozlar](code_fix/kol_pozlar_once_sonra.png).

## Değişen dosyalar
player_controller.gd, hud_controller.gd, interact_glow.gd, weight_stone.gd, üç oda sahnesi, yeni denetim, bu rapor ve `code_fix/`.

## Kararlar ve elenenler
- `walk` için incelemenin önerdiği `run` kolu elendi: öne eğik gövdeye göre çizilmiş, dik yürüyüşte elbisenin üstüne taşıyor. Taşırken `walk` normal oyunda görülmedi.
- Taşı tam katı yapmak elendi: üstüne çıkma tek yönlü çarpışmaya dayanıyor ([Godot belgesi](https://docs.godotengine.org/en/4.4/classes/class_collisionshape2d.html)). Atılma bu yüzden hâlâ taştan geçer.
- Plakadaki taşın içinden geçilebilmesi korundu; v124_regression bunu şart koşuyor.

## Riskler
- Koşu kareleri ya da tablo tek başına değişirse yeni denetim düşer; istenen de bu. İkisi birlikte değişmeli.
- Taşın merkezi ile duvar arasında kalan oyuncu yürüyerek değil, zıplayarak çıkar.

## Doğrulanamayanlar
- Taş + kapı kalıbı dışındaki dört kapılı oda (awakening, decay_greenhouse, experiment_cells, decay_garden) denenmedi; ceset + atılma ile aşılma orada da olabilir.
- Gerçek telefonda dokunma denenmedi; dokunmatik eksen, oyunun kendi girdi yöneticisi üzerinden sınandı.

## ONAY GEREKİR
- Bu dört odanın kapısı da yükseltilsin mi? Önerim: önce aynı ceset denemesi, aşılıyorsa aynı düzeltme.

## Sonraki adım
Tam denetim seti; yeni koşu kareleri gelince `v124_code_fix_audit.gd only=gait`.
