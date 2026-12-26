# Kod incelemesi: v1.24.0 sonrası commit'lenmemiş değişiklik (2026-12-24)

Karşılaştırma tabanı `1225b5e` (HEAD). Projede hiçbir oyun dosyası değiştirilmedi. Denemeler ayrı bir kopyada yapıldı; inceleme sonunda kopyadaki `.gd/.tscn/.tres/.json/.png/.ctex` dosyaları projeyle aynıydı.

**Sonuç: engelleyici 0 · ciddi 2 · küçük 3.** Ayrıca 1 test boşluğu ve 1 eskiden kalma sorun var. Softlock ya da kayıt bozulması bulunmadı.

## Ciddi

### 1. Ani dönüşte basılan saldırı eski yöne gidiyor
- **Yer:** `scripts/player/player_controller.gd:452-460` (fren dalı, `face_direction(-move_dir)`), `:1153` `_on_attack`, `:1169` `_start_swing`
- **Tekrar:** Yerde sağa tam hızla koş, sola bas, ilk 4 fizik karesi içinde (yaklaşık 67 ms) saldır.
- **Olan:** Kılıç sağa savruluyor. Yön salınım boyunca düzelmiyor; 12 kare sonra vuruş alanı hâlâ `x=+28`. Arkadaki düşmana dönüp vurmak isteyen oyuncu boşa vuruyor.
- **Kanıt: çalıştırıldı.** Dönüşten 1, 2, 3, 4 kare sonra: yeni kod yönü `+1`, HEAD `-1`. 5. kareden itibaren ikisi de `-1`.
- **En küçük düzeltme:** `_on_attack` içinde, salınım başlamadan önce canlı eksen 0,1'i aşıyorsa `face_direction(signf(eksen))` çağır (`invert_x` hesaba katılarak). Fren görüntüsü değişmez.

### 2. Shilda savaşında ipucu ile E tuşu farklı nesneyi gösteriyor
- **Yer:** `scripts/ui/hud_controller.gd:1895-1903`; `player_controller.gd:1228` `_on_interact` aynı elemeyi yapmıyor
- **Tekrar:** `decay_shilda_wall` odasında karşılaşma sürerken `WallMarks` kaydının (x=650) yanında dur.
- **Olan:** İpucu boş, ama E kaydı açıyor ve savaşın ortasında diyalog başlıyor. Yanda bir beden varsa ipucu "E · Beden" diyor, E yine kaydı açıyor; oyuncu bedeni alamıyor.
- **Kanıt: çalıştırıldı.** Gerçek bekçi `start_encounter` ile COMBAT modundaydı. E sonrası `dialogue_open=true`, mod hâlâ COMBAT; bedenli durumda ipucu `E · Beden`, gerçek hedef `WallMarks`. Diyaloğun savaşta açılabilmesi eski; gizlenmesi ve yanlış ad yeni (diff'ten okundu).
- **En küçük düzeltme:** Elemeyi HUD yerine `get_interaction_candidates()` içinde yap. HUD, E tuşu ve dokunma aynı listeyi kullanır. `solve_puzzle` dolu kayıtlar elemenin dışında kalmalı.

## Küçük

### 3. Taşırken hasar alınca kol katmanı koşu karesinde donuyor
- **Yer:** `player_controller.gd` sendeleme dalı (`_sync_carried(); return`), `receive_hazard_hit` (`:1379`)
- **Olan:** Gövde `hurt` oynarken ayrı çizilen kol yaklaşık 0,25 sn `run` 3. karede görünür kalıyor.
- **Kanıt: çalıştırıldı** (16 kare boyunca `hurt` + `run/f3`, görünür). Ekrandaki görüntüsüne bakılmadı.
- **En küçük düzeltme:** Sendeleme dalında `return` öncesi `_sync_carry_arm()` çağır.

### 4. Taşırken ruh dalgası ve kapı yürüyüşünde kol "havada" pozunda
- **Yer:** `player_controller.gd:297` `_resolve_carry_arm_anim`
- **Olan:** Eşleşmeyen her klip `air` koluna düşüyor. Yerdeyken `soul_cast` ve `walk` de böyle.
- **Kanıt: çalıştırıldı** (`soul_cast/air`, `walk/air`). Normal oyunda bedenle kapıdan geçilemediği için `walk` durumu yalnız zorlanarak görüldü. Görüntüye bakılmadı.
- **En küçük düzeltme:** `soul_cast` → `idle`, `walk` → `run` eşlemesi ekle.

### 5. Sınıra dayanan taş hâlâ "itiliyor"
- **Yer:** `scripts/world/weight_stone.gd:206-225`
- **Tekrar:** `experiment_intake`, taşı `max_x=840` sınırına kadar it ve yürümeye devam et.
- **Olan:** Taş durduğu hâlde oyuncu `push` pozunda 105 px/sn ile taşın içinden geçiyor. `_clear_distance` yalnız duvar ve uçuruma bakıyor, `max_x/min_x` sınırına bakmıyor.
- **Kanıt: çalıştırıldı.** HEAD'de de var; temas mesafesi 30 → 43 olduğu için yaklaşık 13 px uzadı.
- **En küçük düzeltme:** Sınıra gelindiyse itmeyi `0` say.

## Test boşluğu
Kopyada yedi değer aynı anda bozuldu:

| Değer | Doğru | Bozuk |
|---|---|---|
| `TURN_BRAKE_MULT` | 1.85 | 0.15 |
| `TURN_SPEED` | 35 | 0.5 |
| `RUN_BOUNDARIES` | 108,5 px döngü | 320 px döngü |
| `RUN_CONTACT_FRAMES` | [0, 4] | [2, 6] |
| `CARRY_SLOW` | 0.78 | 0.4 |
| Kol katmanı `z_index` | 4 | -4 |
| Taş `CONTACT_DX` | 43 | 90 |

`m1_stress`, `v123_mechanics`, `v123_p2`, `push`, `v124_regression`, `stress_weight_stone` ve `thematic_canon` denetimlerinin **hepsi 0 hatayla geçti**. Bu denetimlerin yeşil olması yeni hareket hissini, AGENTS.md'deki ayak kayması ve `[0, 4]` temas kuralını korumuyor. Diğer denetimler bu mutasyonla çalıştırılmadı.

En küçük ekleme: dönüşte saldırı yönü, bir koşu döngüsünün mesafesi, temas kareleri ve taş temas mesafesi için dört kısa kontrol.

Gevşetilmiş test bulunmadı: `door_audit`, `thematic_canon_audit` ve `v123_ui_audit` farkları okundu.

## Eskiden kalma (bu değişiklik getirmedi)
**Taşın üstünden kapı aşılıyor.** `experiment_intake` (taş 840, kapı 910) ve `decay_weight` (taş 700, kapı 740): taşın üstüne çık, sağa koşup zıpla; kapının öbür yanına iniyorsun. HEAD'de de çalışıyor. Kapı üstü `y=224`, zıplama tepesi HEAD'de 204, şimdi 179; yani kolaylaştı. **Kanıt: çalıştırıldı.** Kapı zıplama boyunca kapalıydı (çarpışma açık, yürüyerek geçilmiyor); oyuncu 910'daki kapının ötesinde 1065'e, 740'takinin ötesinde 925'e indi. Taşlar deneme için elle yerleştirildi; normal oyunda taş plakayı geçip bu noktalara itilebiliyor mu, doğrulanmadı. Düzeltme: kapı çarpışmasını yukarı uzat.

## Temiz çıkanlar
- **Animasyon verisi:** `noroi.tres` ile `data/meta/animations.json` arasında 21 klip kare, döngü ve fps olarak uyuşuyor.
- **Dışa aktarma:** `.pck` alındı; `noroi` 115 ve kol 20 karenin hepsi paketten açıldı. Silinen 72 dosyaya kalan başvuru yok.
- **Ruh dalgası:** ani dönüşte doğru yöne gidiyor.
- **Taşıma zıplaması:** 116 px (`CARRY_SLOW` 0.9 → 0.78), boş elle 149 px. Bedenle `experiment_quarantine` boşluğu (120 px) platformdan geçildi, düşme yok. `mirrors_shrine` boşluğu 80 px; bariyerler yüzünden bedenle oraya varılamadı. Köprü bulmacalı `awakening_balcony` (220 px) ve `mirrors_labyrinth` bedenle denenmedi.
- **Taş görüntüsü:** `z_index=-1` ve yeni temas mesafesi iki odada ekran karesinde düzgün.
- **Okunan, sorun bulunmayan:** `corpse.gd`, `room_manager.gd`, `room_transition.gd`, `echo_altar.gd`, `memory_shade_*`, `greenhouse_shade.gd`, `journal_ui.gd`, `campaign_objectives.gd`, değişen oda sahneleri.
- **Bozulmamış kodda 0 hata:** `push`, `plate_rule`, `jump`, `stress_weight_stone`, `v124_regression`, `door`, `thematic_canon`, `interact`, `v123_ui`, `v123_p2`, `m1_stress`, `v123_mechanics`.

## Kararların dayanağı
- **Taban:** `git show HEAD:<dosya>` ile aynı deneme eski kodda da koşuldu (bulgu 1, 5 ve kapı aşma).
- **Kurallar:** `CLAUDE.md`, `AGENTS.md` (tek hız, temas kareleri), `PROGRESS.md` Ajan defteri.

## Elenen seçenekler
- **Freni kaldırmak:** Bulgu 1 için gereksiz; sorun fren değil, saldırının yönü ondan alması.
- **Savaşta E tuşunu tümden kapatmak:** Beden alma ve taş itme de giderdi.
- **`v123_p2_audit` 13 hata:** Hızlandırılmış koşumda çıktı, gerçek hızda 0. Bulgu sayılmadı.

## Doğrulanamayanlar
- Gerçek Android cihaz, dokunmatik his ve APK derlemesi denenmedi.
- 96 denetimin tamamı yeniden koşulmadı; yukarıdaki 12'si koşuldu.
- Yankı ikizi ve ceset tekrarının yeni kliplerle görüntüsü, hızlı sağ-sol basışta adım sesi tekrarı denenmedi.
- Kare görsellerinin kalitesi kapsam dışıydı.
- Kareler başka bir ajanca yenileniyor; sonradan değişirse dışa aktarma ve veri uyumu yeniden bakılmalı.
