# FA-4 — UI/UX, Görsel Tutarlılık, Karakter Tasarımı ve Animasyon Denetimi

**Proje:** `THE ROOM REMEMBERS` (`v1.20.9`, Godot 4.7, `640×360` temel viewport, `canvas_items / expand`, PC + Android yatay dokunmatik)\
**Denetçi:** FA-4 (Araştırma alt ajanı — salt okuma)\
**Tarih:** 2026-12-13\
**Kapsam:** `scenes/ui/`, `scripts/ui/`, `themes/torimon_ui.tres`, `scripts/autoload/{ui_theme,palette,mobile_input_manager,game_settings}.gd`, `assets/characters/` (`noroi_motion`, `noroi.tres`, `keeper_sheet.png`, `keeper.tres`, `npc_sheet.png`, `npc.tres`), `assets/portraits/`, `data/meta/animations.json`, 47 oda sahnesi (`scenes/rooms/*.tscn`) ve `scripts/world/` görsel bileşenleri. Tüm canlı ekran görüntüleri izole geçici kopyada (`/tmp/fa4_trr`) Godot ile üretilip tek tek açılarak incelendi.

---

## Kısa Özet

| Metrik | Değer |
|---|---|
| **Toplam Bulgu** | **24** |
| **P0 (Oynanamaz / okunamaz / ekran dışına kırpılma)** | **4** (`FA4-001` – `FA4-004`) |
| **P1 (Belirgin kötü görünüm / AI slop / karakter-animasyon hatası)** | **15** (`FA4-005` – `FA4-019`) |
| **P2 (Cila / mimari temizlik)** | **5** (`FA4-020` – `FA4-024`) |
| **Kanıt Görseli** | **29 PNG** (`docs/qa/full-audit-2026-12/fa4_shots/`, toplam ~10 MB) |

**Genel Teşhis:** Oyunun gotik piksel art temel atmosferi (arka plan kompozisyonları, `GothicDoorArt` kemerleri, `dialogue_*.png` çerçeveleri, `PixeloidSans` Türkçe tipografisi — `ğüşıöç İĞÜŞÖÇ` eksiksiz) güçlü; ancak **yamayla büyüyen UI katmanları** (ekran üstünde üst üste binen HUD/sınav/fısıltı/bölge kartları, kitap kapağından taşan menü metinleri, 360 px ekrandan taşan 380 px bulmaca modalı) ve **dört ayrı sanat dilinin çarpışması** (yüksek renkli AI-render karakterler + 7–30 renkli kaba piksel proplar + pürüzsüz vektör/programcı geometrisi + yüksek çözünürlüklü anime portreler) "AI slop / prototip yaması" hissini doğrudan doğuruyor. Karakter tarafında **Shilda portre-sprite saç rengi çelişkisi** (portre beyaz, sprite koyu siyah) ve **Noroi `noroi_motion` kıyafet/yüz/sembol/kılıç-kırpılma tutarsızlıkları** ilk bakışta göze batıyor.

### Önceki Tur (`AN3` / `V3` + `FIX-1` / `FIX-2`) Durum Özeti
- **Düzeltilmiş (aşağıda tekrar yazılmadı):** `AN3-001` (diyalog seçim butonları gotik stile alındı), `AN3-003` ana çakışma (`Yankı Sunağı` + `InteractNameLabel` çift üst üste binmesi kapatıldı), `AN3-005` (diyalogda kalpler gizleniyor), `AN3-010` merkezi dev `Halo` (kaldırıldı, vinyet 320×180 pikselleştirildi, `SealIndicator` sağ üste çapalandı), `AN3-015` (`SEQUENCE_TINTS` taş tonlarına çekildi, `_soul_label` `PALE_LILAC`), `AN3-016` `CheckButton` (metin toggle butonuna çevrildi) ve `menu_slotless_texture`, `AN3-020` kapı açılış ghost fade, `AN3-023` `Continue` sağ-alt çapası, `AN3-024` `BOYUT` etiketi `y=62`.
- **Düzelmemiş / kısmi kalmış / yeni regresyon üreten (aşağıda işaretlendi):** `AN3-002`, `AN3-004`, `AN3-006` (özdeş seçici satırları), `AN3-007`, `AN3-008` (`???` hâlâ siyah disk + `noroi_sad` dikiş izi), `AN3-009`, `AN3-010` (`whisper_label` yeni `RoomHeader`/hedef çakışması), `AN3-011` (`CurseCloud` neredeyse görünmez oldu), `AN3-012`, `AN3-013`, `AN3-014`, `AN3-016` (TILE üst kenar tekrarı, gri `VScrollBar`, `BookRoot` küçülmesiyle kaybolan `Yan` harita lejantı), `AN3-017`, `AN3-018`, `AN3-019`, `AN3-020` (diyalog/günlük/plaka juice), `AN3-021` (alt ipucu çiçeklere biniyor), `AN3-022`, `AN3-024` (ölü karakter sheet dosyaları).

---

## Bulgular

---

### FA4-001 [P0] Aktif Yankı Sınavı HUD'u hedef/ipucu metinlerinin üstüne biniyor, ekran dışına taşıyor ve Günlük katmanının üstünde kalıyor
- **Kategori:** UI düzeni / okunabilirlik
- **Konum:** `scripts/world/echo_trial.gd:415-458`
- **Sorun:** Yankı Sınavı başladığında `echo_trial.gd` `layer = 40` üzerinde bağımsız bir `CanvasLayer` açıyor (`HUD = 10`, `Journal = 20`, `RegionTitleCard = 28`). Bu yüzden:
  1. `_timer_label` (`y = 56..84`) doğrudan sol üstteki `_objective` (`y = 44..76`) metninin üstüne biniyor; iki satır da tamamen okunmaz harf yığınına dönüyor.
  2. `_seq_label` (`y = 84..108`) doğrudan PC kontrol ipucu (`hint_label`) ve ruh sayacı (`_soul_label`) ile çakışıyor; üstelik `autowrap_mode` kapalı olduğu için uzun sıra + büküm + uyarı metni (`Plaka boş; ağırlığı geri koymalıyım. · Gece Çanı › Gün Çanı › Yas Çanı (0/3) · Çan plak...`) 640 px tabanda **soldan ve sağdan ekran dışına taşıp kesiliyor**.
  3. `layer = 40` olduğu için oyuncu sınav sırasında Günlük/Menü açtığında sayaç kitabın üstünde çizilmeye devam ediyor.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/16_echo_trial_active_hud.png`
- **Önerilen düzeltme:** **Bileşen baştan yazılmalı.** Sınav HUD'u bağımsız `layer = 40` katmanı yerine doğrudan `HUD` (`hud_controller.gd`, `SafeArea`) içine alınmalı; sınav aktifken normal `_objective` geçici gizlenip yerini tek, koyu yarı-saydam arka şeritli, `AUTOWRAP_WORD_SMART` destekli kompakt sınav şeridine bırakmalı.

---

### FA4-002 [P0] `PageOrderPuzzle` modalı (`470×380`) 360 px taban yüksekliğinden taşarak üstten ve alttan ekran dışına kırpılıyor
- **Kategori:** UI düzeni / okunabilirlik / dokunmatik
- **Konum:** `scripts/story/page_order_puzzle.gd:21-42`
- **Sorun:** Oyun `640×360` temel viewport (`canvas_items / expand`) kullanıyor; yani tüm 16:9 ve 20:9 ekranlarda (`1280×720`, `1600×720`, `2400×1080`) mantıksal yükseklik **360 px** sabittir. Buna rağmen `page_order_puzzle.gd:24` paneli `Vector2(470, 380)` boyutunda kuruyor. Sonuç olarak modalın üst kenarı ve alt kenarı **10'ar piksel ekran dışına kırpılıyor** (`shot 10`). Ayrıca 3 kartı sıralamak için 6 ayrı düğme (`← önceki kart`, `sonraki kart →`, `Yukarı al`, `Aşağı al`, `Doğrula`, `Kapat`) koyulması dokunmatikte gereksiz derecede hantal.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/10_page_order_puzzle_1280x720.png`
- **Önerilen düzeltme:** **Bu ekran baştan yazılmalı** (hem fiziksel yükseklik taşması hem dokunmatik UX sebebiyle). `480×310` boyutunda, 3 kart satırının kendi kutusu içinde sağında kompakt `▲` / `▼` dokunma düğmeleri olan (seçme adımını ortadan kaldıran) doğrudan sıralama arayüzü + altta tek satır `Doğrula` / `Kapat`.

---

### FA4-003 [P0] Günlük → Menü sağ sayfasında "Nasıl oynanır?" ve "Ses" ayarları kitap parşömeninden taşıp okunmaz oluyor; mobil kontrol metni hâlâ yanlış
- **Kategori:** UI düzeni / okunabilirlik / dokunmatik *(AN3-002 / AN3-016 açık kalan + yeni taşma)*
- **Konum:** `scripts/ui/session_menu.gd:85-141, 190-199`, `scripts/autoload/mobile_input_manager.gd:68-83`
- **Sorun:**
  1. `session_menu.gd:86` sağ sütunu kırmızı kurdeleden kaçmak için `anchor_top = 0.40` (kitabın neredeyse ortası) konumundan başlatıyor ve kırpma/kaydırma eklemiyor. `14_journal_pause_main_20x9.png` görselinde "Nasıl oynanır?" metninin son iki satırı (`I günlük · Esc menü · Sunak: E.`) **parşömen dışına çıkıp koyu kahverengi kitap kapağının üstüne biniyor** ve koyu bordo mürekkeple okunmaz oluyor.
  2. `13_journal_pause_settings_20x9.png` görselinde sağ sayfadaki `Ses` kontrolleri (`Müzik: Açık` ve `+` düğmeleri) **sağ parşömen sınırını aşıp kitap tokasının üstüne taşıyor**; sol sayfadaki `Geri` düğmesi alt sayfa sınırına yapışıyor.
  3. Mobil kontrol yardım metni (`session_menu.gd:104, 196`) `MobileInputManager.control_name(&"interact")` = `"Dokun"` değerini `"Sağda %s, %s, %s."` kalıbına soktuğu için mobilde **"Sağda Zıpla, Dokun, Kılıç."** yazıyor — oysa sağda "Dokun" diye bir düğme yok (nesneye/çipe dokunuluyor).
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/13_journal_pause_settings_20x9.png`, `docs/qa/full-audit-2026-12/fa4_shots/14_journal_pause_main_20x9.png`
- **Önerilen düzeltme:** **Günlük / Duraklatma kitap arayüzü baştan tasarlanmalı** (bkz. son bölüm). Acil yama gerekirse: sağ sütuna `ScrollContainer` + `clip_contents = true` ve sağ kenar payı (`anchor_right = 0.84`) eklenmeli; mobil kontrol metni doğrudan v1.20.6 gerçekliğine göre yazılmalı (`"Solda hareket. Sağda Kılıç (basılı: Ruh Kesimi) ve Zıpla. Etkileşim için nesneye dokun, atılmak için sağ yarıda kaydır."`).

---

### FA4-004 [P0] `SealCode` şifre ekranı Android Geri tuşuyla kapatılamıyor (eksik metodlar), gotik çerçevesi yok ve üst HUD elemanları arkada kalıyor
- **Kategori:** Dokunmatik / UI düzeni / tema
- **Konum:** `scripts/autoload/mobile_input_manager.gd:218-219`, `scripts/ui/hud_controller.gd:246-317`, `scenes/ui/hud.tscn:316-372`
- **Sorun:**
  1. `mobile_input_manager.gd:218-219`, Android Geri tuşuna basıldığında `hud.is_seal_code_open()` ve `hud.cancel_seal_code()` metodlarını çağırarak şifre ekranını kapatmaya çalışıyor; ancak **`hud_controller.gd` içinde bu iki metod hiç tanımlı değil!** Android kullanıcısı şifre ekranında Geri tuşuna bastığında ekran kapanmıyor.
  2. `hud.tscn:335-345` `SealCode/Box` `offset_top = -120..+120` (240 px) alanına ~278 px yükseklikte tuş takımı yığıyor; hiç `GothicModalPanel` çerçevesi yok (çıplak siyah `ColorRect` üstünde yüzen düz kutular) ve `RoomHeader`, `Hearts`, `JournalBtn` dim katmanı altında görünür kalıyor.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/09_seal_code_1280x720.png`
- **Önerilen düzeltme:** **`SealCode` ekranı baştan yazılmalı.** `GothicModalPanel` (`320×296`, kompakt 4×3 tuş takımı veya solda kod ekranı + sağda 3×4 tuş takımı) ile yeniden kurulmalı, `is_seal_code_open()` / `cancel_seal_code()` eklenmeli ve `UiGate.Layer.SEAL` açıkken üst HUD gizlenmeli.

---

### FA4-005 [P1] Shilda karakter tasarımı çelişkisi: portre kar beyazı saçlı, oyun içi sprite (`keeper_sheet.png`) koyu siyah-mor saçlı + `disappear` animasyonu beyaz kesme artefaktlı
- **Kategori:** Karakter tasarımı / animasyon
- **Konum:** `assets/characters/keeper_sheet.png`, `assets/characters/keeper.tres`, `assets/portraits/portrait_shilda.png`
- **Sorun:**
  1. Kullanıcı kararı ve kanona göre Shilda **beyaz saçlı** (yeni `portrait_shilda*.png` portreleri saf beyaz saçlı), ancak oyun içi `keeper_sheet.png` (832×1024, 104×128 ızgara) tüm karelerde Shilda'yı **koyu siyah-kahverengi saçlı** gösteriyor. Oyuncu aynı ekranda üstte beyaz saçlı portreye, altta siyah saçlı sprite'a bakıyor (`shot 26`).
  2. `keeper_sheet.png` AI-render downscale ürünü olduğu için kare başına **2.396–3.780 farklı opak renk** içeriyor (gerçek piksel art değil); `disappear` (satır 7) kareleri saydamlaşmak yerine opak soluk beyaz-gri karton siluete dönüşüyor (`3.917` yarı-saydam piksel).
  3. `keeper.tres` içinde hiç kullanılmayan 9 adet `AtlasTexture` (`Atlas_50..57` satır 3 kopyası + `Atlas_63`) tanımlı; `grieve`/`warn`/`dash`/`disappear` satırlarında ayak tabanı `y=124` (1 px zemine gömülü).
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/26_shilda_sprite_vs_portrait.png`
- **Önerilen düzeltme:** **Varlık baştan üretilmeli.** Shilda'nın 216 cm boy oranını (Noroi ~75 px iken Shilda ~98 px, oran 1.31× — doğru) ve dikenli halesini koruyarak **beyaz saçlı**, palet kilitli (≤28 renk) gerçek piksel art `keeper_sheet.png` (**PixelLab** + Aseprite temizlik) üretilmeli; `disappear` beyaz siluet yerine gotik mor-siyah parçacık/shader çözülmesiyle yapılmalı; `keeper.tres` ölü atlasları temizlenmeli.

---

### FA4-006 [P1] Noroi `noroi_motion` animasyonlarında kıyafet/sembol/yüz kayması, kesilmiş kılıç efekti ve tuval içi dikey zıplama sapması
- **Kategori:** Karakter tasarımı / animasyon
- **Konum:** `assets/characters/noroi_motion/*/*.png` (37 kare), `assets/characters/noroi.tres`, `scripts/player/player_controller.gd:92`
- **Sorun:** Tüm 37 karenin zemin çizgisi (`y=92`) ve merkez ekseniyle denetiminde (`shot 28`) belirgin AI tutarsızlıkları saptandı:
  1. **Kıyafet tutarsızlığı:** `idle`/`hurt`/`death` karelerinde bol şort + çorap + kahverengi tokalı bot varken, `run`/`jump`/`fall`/`land` karelerinde bunlar kaybolup dar siyah pantolon + düz siyah ayakkabıya dönüşüyor. `attack/01..03`'te belde kahverengi kemer/çanta belirip sonra yok oluyor.
  2. **Göğüs/pelerin sembolü değişimi:** `idle`/`run`'da dikey kırmızı şerit/haç varken `attack/01..03`'te göğüste yuvarlak kırmızı hedef mührü, `death/03..04`'te sırt pelerininde dev kırmızı nişangâh çıkıyor.
  3. **`attack/01..03` yüzü düzeltilmemiş:** Önceki turda "yüz görünmüyor" diye atlanan bu 3 karede yüz görünür durumda — soluk gri-beyaz tenli ve **kızıl göz yok** (kanon: Noroi'nin gözleri her formda kırmızı).
  4. **`attack/03` kırpılmış kılıç kesişi:** Kılıç ucu ve kırmızı kesme yayı 96×96 tuvalin sağ kenarından (`x=93..96`) dikey olarak kesilmiş.
  5. **İç tuval dikey kayması ve yüksek renk gürültüsü:** `jump` (`bottom_y` 85→76, 9 px) ve `fall` (`bottom_y` 74→88, 14 px) karelerinde gövde tuval içinde zaten kaydırıldığı için fizik hareketiyle birleşince sarsıntı yapıyor; `land/01` zemin çizgisinin 2 px altına (`y=94`) batıyor. Kare başına **656–1.573 renk** ve **144–499 yarı-saydam AI kenar pikseli** var.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/28_noroi_motion_contact_sheet.png`
- **Önerilen düzeltme:** **Varlık seti baştan tutarlı piksel art olarak üretilmeli.** Kullanıcının onayladığı Noroi tasarımını (kısa beyaz dağınık saç, sağ iris kırmızı, yırtık açık pelerin, tek göğüs haçı, bol şort + tokalı bot) koruyarak **PixelLab** (kılıç payı için `112×96` veya genişletilmiş tuval, ≤24 renk, 0 yarı-saydam kenar, tüm yer hareketlerinde sabit `bottom_y = 92`) ile tüm hareket seti tek tutarlı karakter şablonundan yeniden üretilmeli.

---

### FA4-007 [P1] Noroi'nin temel mekanik animasyonları eksik (Ruh Kesimi, etkileşim, itme, ceset taşıma) + `animations.json` bayat
- **Kategori:** Animasyon
- **Konum:** `scripts/player/player_controller.gd:192-201, 545-559, 615-632`, `assets/characters/noroi.tres`, `data/meta/animations.json:1-98`
- **Sorun:**
  1. Oyunun ana mekanikleri olan **Ruh Kesimi (`_on_skill`)**, **nesne/kapı/kol etkileşimi (`_on_interact`)**, **taş/ceset itme (`is_pushing()`)** ve **ceset sırtlama (`is_carrying()`)** için animasyon yok. Noroi ruh dalgası fırlatırken kımıldamadan duruyor, ağır taş iterken normal koşuyor, sırtında beden taşırken kolları boşta yürüyor (`corpse.gd:22` cesedi sabit `(-3, -50)` noktasına yapıştırıyor).
  2. `noroi.tres` FPS değerleri aşırı dağınık (`idle 6`, `hurt 9`, `death 11`, `jump/fall 12`, `run/dash 18`, `attack 24`, `land 30` FPS — piksel artta `30 FPS` 3 karelik iniş anlık göz kırpmasına dönüşüyor).
  3. `data/meta/animations.json` hâlâ eski 16-karelik `noroi_sheet` (4 kare koşu, jump/fall/land yok) ve 16-karelik `keeper` verilerini tutuyor.
- **Kanıt:** Kod incelemesi (`player_controller.gd:545-559, 615-632`, `noroi.tres:42-50`, `data/meta/animations.json`).
- **Önerilen düzeltme:** `FA4-006` ile birlikte **PixelLab** üzerinden `soul_cast` (4 kare), `interact` (3 kare), `push` (4 kare) ve `carry_idle`/`carry_run` (4 kare) üretilip `player_controller.gd` içine bağlanmalı; tüm animasyonlar 8–15 FPS bandında dengelenip `data/meta/animations.json` senkronize edilmeli.

---

### FA4-008 [P1] Diyalog portrelerinde stil çarpışması, görünmeyen `???` silueti, `portrait_noroi_sad` kes-yapıştır dikişi ve bağlanmamış `shilda_stern`
- **Kategori:** Karakter tasarımı / slop *(AN3-008 kısmen düzelmemiş + yeni bulgular)*
- **Konum:** `assets/portraits/*.png`, `scripts/ui/portrait_medallion.gd:31, 46-74`, `scripts/ui/dialogue_portraits.gd:4-34`
- **Sorun:**
  1. **`???` (`portrait_unknown.png`) hâlâ siyah daire (`shot 08`):** FIX-1 `tint`'i `(0.76, 0.72, 0.86)` yaptı ama koyu `#2B2330` siluet `#221B27` zemin + `vignette = 0.5` altında hâlâ neredeyse görünmez.
  2. **`portrait_noroi_sad.png` kes-yapıştır izi hâlâ duruyor:** Kaş üstünde jilet gibi yatay dikdörtgen yama sınırı, klon-damgalı bulanık ters ağız ve 2.5× düşük renk derinliği (`8.024` vs `20.499`).
  3. **3 farklı portre stili + çözünürlüğü + `rembg` artığı:** `portrait_shilda*.png` (`384×384`, ~44K renk, şeffaf zemin + sol-alt omuzda bulanık gri `rembg` kesim artığı), `portrait_noroi.png` (`384×384`, 20K renk, opak koyu zemin, sol gözde [izleyici sağında] kırmızı nişangâh), `portrait_x.png` (`256×256`, 242 renk, kaba mavi eskiz).
  4. **Kod kopuklukları:** `portrait_shilda_stern.png` hiçbir yerden tetiklenmiyor (`key_for` yalnız `sad` destekliyor); `portrait_medallion.gd:68` sıcak renk tonunu yalnız `&"shilda"` için uygulayıp `&"shilda_sad"` ve `&"shilda_stern"` için atlıyor (ifadeler arası renk sıçraması).
  5. Pikselli diyalog çerçevesi içinde `LINEAR_WITH_MIPMAPS` anime portre ve AA vektör çift halka (`draw_arc(..., true)`) stil kopukluğu yaratıyor.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/06_dialogue_large_font_20x9.png`, `07_dialogue_choices_20x9.png`, `08_portrait_unknown_live.png`, `27_final_x_actor_and_portrait.png` (ek olarak kaynak dosyalar `assets/portraits/*.png`)
- **Önerilen düzeltme:** **Portre seti ve madalyon baştan üretilmeli.** Oyunun tüm görsel kimliğini tek dilde toplamak için en güçlü seçenek: tüm portreleri (Noroi normal/sad, Shilda beyaz saçlı normal/sad/stern, `???` lila konturlu siluet, Kurucu X) **64×64 veya 96×96 pikselli gotik portre** (`PixelLab` / `Aseprite`, `TEXTURE_FILTER_NEAREST`) ve pikselli `portrait_frame.png` ile yeniden üretmek. Yüksek çözünürlüklü anime portre korunacaksa da tüm karakterler aynı 384×384 boyamalı tarzda, temiz alfalı (rembg artıksız) ve dikişsiz yeniden çizilmeli (`portrait_medallion.gd:68` `shilda_sad`/`shilda_stern` kapsamalı, `unknown` için arka ışık + `vignette = 0.2` verilmeli).

---

### FA4-009 [P1] Kurucu X final aktörü hâlâ tuvalet tabelası vektör silueti, portresi ise Shilda halesi takan mavi kadın (`AN3-007` düzelmemiş)
- **Kategori:** Karakter tasarımı / slop
- **Konum:** `scripts/story/final_x_actor.gd:19-37`, `scripts/story/final_sequence.gd:7-8, 231-254`, `assets/portraits/portrait_x.png`
- **Sorun:** Final sahnesindeki ana antagonist Kurucu X, siyah yamuk + dikdörtgen omuz + siyah daire baştan ibaret prosedürel bir bowling lobutu/tabela figürü (`shot 27`). Portresi (`portrait_x.png`) ise farklı çözünürlükte (`256×256`), parlak beyaz oval gözlü ve Shilda'nın dikenli halesini takan mavi bir kadın eskizi. Ayrıca Shilda'nın finaldeki "insan formuna dönüşümü" (`final_sequence.gd:244-248`) hâlâ yeni sprite yerine mevcut bekçi sprite'ını parlatıp `%6` küçültmekten ibaret.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/27_final_x_actor_and_portrait.png`
- **Önerilen düzeltme:** **Yeni varlıklar üretilmeli.** Kurucu X için **PixelLab** ile `noroi`/`keeper` piksel yoğunluğunda (`104×128`) uzun paltolu pikselli sprite (`x_sheet.png`: `idle`, `walk`, `reach`, `vanish`) + buna uyumlu yeni `portrait_x.png`; Shilda insan formu için halesiz/sade elbiseli ayrı `keeper_human_idle` karesi hazırlanmalı.

---

### FA4-010 [P1] Tüm NPC'ler (`npc_actor.gd`, ör. Arşivci) yanlış `sprite.offset` yüzünden zeminin 8 piksel üstünde havada yüzüyor
- **Kategori:** Animasyon / karakter tasarımı
- **Konum:** `scripts/world/npc_actor.gd:34`, `assets/characters/npc_sheet.png`
- **Sorun:** `npc_sheet.png` kareleri `80×80` (merkez `y=40`, opak ayak tabanı `y=76`, merkezden `+36 px` aşağıda). Ancak `npc_actor.gd:34`, 96×96 Noroi'den kopyalanan `_sprite.offset = Vector2(0, -44)` değerini kullanıyor (`36 - 44 = -8 px`). Sonuç olarak `ODA 11 · Hafıza Kütüphanesi` içindeki Arşivci ve tüm yankı NPC'leri zemine basmadan **8 piksel havada süzülüyor** (`shot 24`, sol alt).
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/24_room_library_hall_11.png`
- **Önerilen düzeltme:** **Yama.** `scripts/world/npc_actor.gd:34` satırında `_sprite.offset = Vector2(0, -36)` yapılmalı.

---

### FA4-011 [P1] Lanet fısıltısı (`CurseVFX/Whisper`) oda başlığının alt çizgisine çarpıyor ve hedef metniyle aynı dikey banda (`y=44`) biniyor
- **Kategori:** UI düzeni / okunabilirlik *(AN3-010 yaması yeni çakışma doğurdu)*
- **Konum:** `scripts/ui/curse_vfx.gd:75-91`, `scripts/ui/hud_controller.gd:1401`, `scenes/ui/hud.tscn:27-35`
- **Sorun:** `AN3-010` yamasında `whisper_label` `y=8`'den `offset_top = 44.0` konumuna çekildi, ancak `15_curse_vfx_whisper_96.png` görselinde `Duvarlar adını fısıldıyor...` yazısının üst pikselleri doğrudan `ODA 01 · Uyanış` alt çizgisi ve metniyle çarpışıyor; hedef 2 satıra çıktığında veya genişlediğinde `_objective` (`y=44..76`) ile doğrudan kesişiyor. Sağ üstteki `SealIndicator` (`24×24` elmas) ise hiçbir yüzde/etiket/dolum çubuğu içermediğinden oyuncuya lanetin %96'da olduğunu anlatamıyor.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/15_curse_vfx_whisper_96.png`
- **Önerilen düzeltme:** **Yama + küçük HUD yenilemesi.** `whisper_label` alt-orta güvenli banda (`PRESET_CENTER_BOTTOM`, `offset_top = -124`, `offset_bottom = -96`) taşınmalı; `SealIndicator` altına küçük bir gotik lanet barı veya `Lanet %XX` etiketi eklenmeli.

---

### FA4-012 [P1] Başlık Ayarlar ekranında buton yarıdan kesiliyor, 6 ayar eksik, PC'de dokunmatik "Buton boyutu" görünüyor ve Jenerik/Başlık ekranında sızma/çakışmalar var
- **Kategori:** UI düzeni / tema *(AN3-002 / AN3-016 / AN3-021 açık kalanlar)*
- **Konum:** `scripts/ui/title_screen.gd:197-207, 279-324, 341-366, 548`, `scripts/ui/gothic_modal_panel.gd:73-74`
- **Sorun:**
  1. `02_title_settings_20x9.png`: `SettingsScroll` (`230×160`) içinde `Buton boyutu: %100` alttan yarıya kesiliyor ve sağında temasız varsayılan gri Godot `VScrollBar` duruyor. Sağdaki kayıt kartı Ayarlar açıkken bile ekranın yarısını işgal ederken, başlık ayarlarında Duraklatma'daki 6 ayar (`Müzik sesi`, `Efekt sesi`, `Metin hızı`, `Yazı boyutu`, `İpucu`, `Ekran sarsıntısı`) yok.
  2. `title_screen.gd:316`: `_btn_scale_button` için `is_touch_ui()` görünürlük koşulu unutulmuş — PC kullanıcıları başlık ayarlarında işlevsiz "Buton boyutu: %100" düğmesi görüyor.
  3. `01_title_1280x720.png`: Alt şeritteki `"Yön tuşları: seç · Enter: onayla · Esc: geri"` yazısı `_Atmos` kırmızı çiçeklerinin üstüne biniyor (`Esc: geri` çiçeklerin içinde).
  4. `03_title_credits_1280x720.png`: Jenerik modalı açıkken ana menü gizlenmediği için arkadan `Y/D/A/J/O` düğmeleri ve alt ipucu sızıyor; ayrıca `GothicModalPanel` `AXIS_STRETCH_MODE_TILE` üst kenardaki kılıç/kemer motifini 6 kez kesik kesik tekrarlıyor (`shot 03, 04`).
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/01_title_1280x720.png`, `02_title_settings_20x9.png`, `03_title_credits_1280x720.png`, `04_touch_picker_20x9.png`
- **Önerilen düzeltme:** **Başlık ekranı ve `GothicModalPanel` çerçevesi baştan düzenlenmeli.** Başlık ve Duraklatma tek bir iki sütunlu ortak `SettingsPanel` bileşeni paylaşmalı; `GothicModalPanel` için tekrarlı/tile edilebilir temiz taş kenarlı gerçek 9-dilim PNG (`modal_frame_9slice.png`, Aseprite/PixelLab) çizilmeli; Jenerik/modal açıldığında alt sayfa gizlenmeli; çiçekler alt ipucu şeridinden uzaklaştırılmalı.

---

### FA4-013 [P1] Günlük (`Journal`) küçülünce `◈ Yan` harita lejantı kayboldu, bölge/oda adları kesiliyor, sayaçlar 8 px okunmaz ve sağ sayfanın %40'ı ölü alan
- **Kategori:** UI düzeni / okunabilirlik / tema *(AN3-016 / AN3-018 açık kalan + FIX-2 regresyonu)*
- **Konum:** `scenes/ui/journal.tscn:21-178`, `scripts/ui/journal_ui.gd:57, 64, 67-77`, `scripts/ui/journal_map.gd:255-286, 470, 524`
- **Sorun:**
  1. **FIX-2 regresyonu (`shot 12`):** `BookRoot` `540→482 px` küçültülünce `journal_map.gd:278` içindeki `yan_inline` koşulu `false` döndü ve haritadaki **`◈ Yan` (yan oda) lejantı tamamen ekrandan kayboldu**.
  2. **Kesilen başlıklar ve 8 px yazı (`shot 12`):** `Hafıza Kütüpha...` ve `ODA 10 · Solmuş Ba...` kesiliyor; `Kayıt 0/8 Sınav 0/6 Anı 0/5` satırı **8 px** boyutuna düşüyor (telefonda okunmaz); üstteki `Harita & Mühürler` sekme metni 0 px payla kenarlığa yapışıyor; 6 sekme toplam genişliği kitaptan büyük olup kapakların dışına taşıyor (`shot 11, 12`).
  3. **Ölü alan + varsayılan scrollbar (`shot 11`):** `journal.png`'deki kırmızı kurdele sağ sayfanın üst %40'ını boş bırakmaya zorluyor (`DetailTitle` `offset_top = 90`); sol listede son görünür kayıt alttan yarıya kesiliyor ve ortada temasız gri `VScrollBar` duruyor. Ayrıca `journal_ui.gd:57, 64` satırları `journal.tscn:150`'deki `line_separation = 2` düzeltmesini sessizce `4` ile eziyor.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/11_journal_gunluk_1280x720.png`, `12_journal_map_20x9.png`
- **Önerilen düzeltme:** **Günlük/Kitap arayüzü baştan yazılmalı** (bkz. son bölüm). Kurdelesi sayfa içine sarkmayan 9-dilim gotik kitap/parşömen çerçevesi (`~560×312`), kitabın genişliğine oturan kısa sekmeler (`Günlük · Notlar · İzler · Harita · Menü · X`), minimum 11–12 px harita tipografisi ve özel piksel `VScrollBar`.

---

### FA4-014 [P1] Dokunmatik HUD stil karışıklığı (piksel kılıç vs vektör zıpla vs yuvarlatılmış çip) ve `InteractChooser` özdeş çift satırları
- **Kategori:** Dokunmatik / tema *(AN3-013 + AN3-006 açık kalanlar)*
- **Konum:** `scripts/ui/hud_touch_button.gd:61-92`, `scripts/ui/hud_controller.gd:1548-1630`
- **Sorun:**
  1. `05_hud_mobile_20x9.png`: Sol altta kalın piksel `joystick_base.png`, sağ altta kalın piksel `attack.png` kılıç düğmesi, hemen yanında ise ince 48-segment vektör çift halka + vektör çift ok (`hud_touch_button.gd:64-78`) duruyor. Cooldown yayı hâlâ `antialiased = true` (`satır 92`).
  2. `TargetChip` (`corner_radius = 4`) ve `InteractChooser` satırları (`corner_radius = 3`, ad-hoc pembe-kahve kenarlık `Color(0.9, 0.55, 0.45)`) oyunun keskin köşeli gotik piksel diliyle çatışıyor.
  3. `25_room_clockroom_13.png`: `InteractChooser` içinde iki ayrı nesne birebir aynı metinle (`▸ E · Kırık Anı Parçası · oku` ve `Kırık Anı Parçası · oku`) listeleniyor — oyuncu hangisini seçtiğini bilemiyor.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/05_hud_mobile_20x9.png`, `25_room_clockroom_13.png`
- **Önerilen düzeltme:** **Yama + 3 yeni piksel ikon.** `attack.png` ile aynı 64×64 piksel halka çerçevesinde `jump.png`, `arrow_left.png`, `arrow_right.png` (**Aseprite / PixelLab**) üretilip `gothic_ring` vektör çizimi kaldırılmalı; `TargetChip` ve `InteractChooser` köşeleri `0 px` + `Palette` sabitlerine çekilmeli; aynı odadaki özdeş anı parçalarına `Parça I / II / III` ayrımı eklenmeli.

---

### FA4-015 [P1] Temel tehlike ve mekanik görselleri "programcı geometrisi + `halo.png` spamı" (`CurseCloud`, `BloodThorn`, `CurseBarrier`, `MemorySealPoint`, `EchoAltar`, `DialPuzzle`)
- **Kategori:** Oda görseli / slop *(AN3-009, AN3-011, AN3-014, AN3-017 açık kalanlar + FIX-1 yan etkisi)*
- **Konum:** `scripts/world/curse_cloud.gd:64-79`, `scripts/world/curse_barrier.gd:41-48`, `scripts/world/blood_thorn.gd:80-89, 201`, `scripts/world/memory_seal_point.gd:52-74`, `scripts/world/echo_altar.gd:106`, `scripts/world/dial_puzzle.gd:54`, `scripts/world/interact_glow.gd:137, 296`
- **Sorun:**
  1. **`CurseCloud` neredeyse görünmez (`shot 21`):** FIX-1 `alpha = 0.06 / 0.18` yapınca saniyede +50 lanet veren ölümcül tehlike zeminde zor seçilen soluk pembe daire lekelerine döndü — tehlike okunabilirliği çöktü ve hâlâ düz `draw_circle` geometrisi.
  2. **`BloodThorn` kaba 3 üçgen + metin çelişkisi (`shot 21, 22`):** FIX-1'deki 3 düz `draw_colored_polygon` kırmızı üçgen piksel art odalarda MS-Paint gibi sırıtıyor; üstelik `blood_thorn.gd:201` ("Kırmızı kristal") ve `ODA 32` hedefi ("kırmızı kristallerinde öl") hâlâ kristal diyor.
  3. **`CurseBarrier`:** Hâlâ 7 adet düz kırmızı `draw_line` çubuğu + iki 8×8 düz dikdörtgen.
  4. **`MemorySealPoint` (`shot 05, 08, 24`):** Düz 2 gri dikdörtgen kaide + vektör halka + vektör kırmızı elmas.
  5. **Yüzen boş `halo.png` halkaları (`shot 08, 17, 24, 25, 29`):** `EchoAltar`, `EchoTrial` ve `ODA 13`'teki 3 `DialPuzzle` kadranı hiçbir fiziksel sunak/saat görseli olmadan zemine yarı gömülü veya havada asılı pembe `halo.png` nişangâh halkaları olarak duruyor; ayrıca `interact_glow.gd:296` her nesnenin arkasında sürekli `LINEAR` bulanık `halo.png` yakıyor (`shot 22`'de yan yana 5 adet).
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/05_hud_mobile_20x9.png`, `17_room_core_altar_labels.png`, `21_room_curse_cloud_barrier.png`, `22_room_balcony_02.png`, `25_room_clockroom_13.png`
- **Önerilen düzeltme:** **6 temel dünya varlığı gerçek piksel art olarak üretilmeli** (**PixelLab / Aseprite**, `1 texel = 1 dünya pikseli`, `Palette` kilitli): `blood_thorn.png` (dikenli kan kristali — metinle tutarlı), `curse_cloud_puff.png` (16×16 pikselli sis parçacıkları + `CPUParticles2D` ile belirgin koyu kırmızı bulut duvarı), `curse_barrier.png` (16×120 döşenebilir piksel zincir/kan perdesi), `memory_seal_pedestal.png`, `echo_altar_pedestal.png`, `clock_dial_stand.png` (akrep/yelkovanlı gerçek saat kadranı). `interact_glow.gd` pasif hale alfayı `0.0` yapıp yalnız yakın/hedef nesnede 1 px kontur shader'ı göstermeli.

---

### FA4-016 [P1] Aynı odada 5 farklı sanat stili ve 15 farklı sprite ölçeği çarpışıyor (`door_closed.png`, `mirror_cracked.png`, dev mühürler, vektör odalar)
- **Kategori:** Oda görseli / slop *(AN3-014 doğrulandı ve genişletildi)*
- **Konum:** `assets/props/` (`door_closed.png`, `mirror_cracked.png`, `seal.png`, `photograph.png`, `memory_frame.png`, `weight_stone.png`), `scripts/world/room_backdrop.gd:125-182`, `scenes/rooms/{library_witness,awakening_passage,decay_cistern,decay_garden}.tscn`
- **Sorun:**
  1. **Tek karede 5 ayrı stil (`shot 26`):** 8 renkli kaba piksel `mirror_cracked.png` + 30 renkli düz gri mezar taşı `door_closed.png` + detaylı `GothicDoorArt` taş kemer + 3.000 renkli AI-render `keeper_sheet.png` + 39.000 renkli AI-render `decay/far.png` aynı zeminde yan yana.
  2. **Ölçek / piksel yoğunluğu tutarsızlığı:** 47 oda sahnesinde **15 farklı `Sprite2D.scale`** (`0.32` ile `1.6×0.7` arası!) kullanılıyor. `ODA 12 · Üç Tanık` (`shot 29`) içinde iki `seal.png` balmumu mührü **Noroi'nin gövdesi kadar dev (~56 px)**! `awakening_passage` `MemoryStrip` orantısız `(1.6, 0.7)` esnetilmiş. `WeightStone` (`96×96` @ `0.375`) ve `red_flower` (`64×64` @ `0.32`) 3× sıkıştırılmış piksellerle 1× zemin karolarında duruyor.
  3. **Vektör arka planlı odalar (`shot 22, 23`):** `ODA 02 · Gözlem Balkonu` ve `ODA 07A · Sarnıç` dokusuz düz vektör kemer/boru/artı-vanalarla piksel art odalardan kopuyor; `lore_point.gd` parlak sarı `memory_frame.png` çerçeveleriyle zemine polaroid diziyor (`shot 22, 23, 24, 25`).
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/22_room_balcony_02.png`, `23_room_cistern_07A.png`, `26_shilda_sprite_vs_portrait.png`, `29_room_witness_12_prop_scales.png`
- **Önerilen düzeltme:** `1 texel = 1 dünya pikseli` standardı getirilmeli (`scale = 1.0`). `door_closed.png` → `GothicDoorArt` dokulu demir parmaklıklı kapı; `mirror_cracked.png`, `seal.png` (20–24 px), `valve` ve `ODA 02 / 07A` arka planları **PixelLab / Aseprite** ile diğer odaların taş dokusuna uyarlanmalı; sarı `memory_frame.png` kaldırılmalı.

---

### FA4-017 [P1] Karanlık odada (`ODA 06A · Kemik Mahzeni`) `DoorLabel` ve `InteractNameLabel` hâlâ `CanvasModulate` ile kararıyor; çelişkili "İncele" etiketi
- **Kategori:** Okunabilirlik *(AN3-004 düzelmemiş)*
- **Konum:** `scripts/world/room_transition.gd:82-90`, `scripts/world/interact_glow.gd:193-206`, `scripts/autoload/ui_theme.gd:106-119`
- **Sorun:** V3-003 ile yazılan `UiTheme.compensate_dark_room()` yalnız `echo_altar.gd` ve `echo_trial.gd`'ye eklendi; **asıl sorunlu olan `room_transition.gd` (`DoorLabel`) ve `interact_glow.gd` (`InteractNameLabel`) unutuldu** — ikisi de hâlâ `CanvasModulate`'i atlayamayan `LIGHT_MODE_UNSHADED` materyaline güveniyor. Ek olarak `shot 20` sol kenarda `InteractNameLabel` jenerik `"İncele"` yazarken alt HUD `"E · Çiçeği incele"` yazıyor (çift/tutarsız etiket).
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/20_room_dark_catacombs_06A.png`
- **Önerilen düzeltme:** **Yama.** `room_transition.gd:90` ve `interact_glow.gd:206` içine `UiTheme.compensate_dark_room.call_deferred(_label)` eklenmeli (veya tüm dünya etiketleri `follow_viewport_enabled = true` olan tek bir üst `CanvasLayer`'a taşınmalı); `interact_glow.gd:193` `_target_label()` mantığıyla birleştirilmeli.

---

### FA4-018 [P1] `RegionTitleCard` + `SealBanner` dev siyah blokları oyun alanının %60'ını örtüyor, birbirinin ve HUD/dünya etiketlerinin üstüne biniyor
- **Kategori:** UI düzeni / okunabilirlik *(AN3-019 genişletildi)*
- **Konum:** `scripts/ui/title_card_style.gd:7-13`, `scripts/ui/region_title_card.gd:33`, `scripts/ui/seal_banner.gd:7-10`, `scripts/ui/hud_controller.gd:364-366, 1437`
- **Sorun:**
  1. `RegionTitleCard` (`y=112..186`) ve `SealBanner` (`y=200..274`) aynı anda göründüğünde (`shot 16, 17, 18`) %94 opak iki dev siyah blok tüm oda görselini kapatıyor.
  2. `24_room_library_hall_11.png`: Sol üstteki `Ruhlar 0/2 (0/9)` (`_soul_label` sabit `y=98`) doğrudan `HAFIZA KÜTÜPHANESİ` kartının içine gömülüyor; altta `Arşivci` etiketi kart tarafından ikiye kesiliyor.
  3. `25_room_clockroom_13.png`: Hedef 2 satıra sarınca kalıcı PC `WASD yürü...` ipucu (`hint_label`) aşağı itilip `RegionTitleCard`'ın üst kenarına çarpıyor (ve ruhlu odada `_soul_label` `y=98` ile çakışıyor).
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/16_echo_trial_active_hud.png`, `17_room_core_altar_labels.png`, `18_room_last_record_35A.png`, `24_room_library_hall_11.png`, `25_room_clockroom_13.png`
- **Önerilen düzeltme:** **Yama + stil yenilemesi.** `RegionTitleCard` ve `SealBanner` ortak tek bildirim kuyruğuna alınmalı; %94 düz siyah kutu yerine yatay kenarlarda şeffaflaşan ince (`48 px`) gotik şerit kullanılmalı; `_soul_label` konumu dinamik (sağ-üstte kitap simgesinin solu) olmalı; `WASD` ipucu yalnız ilk 2 odada gösterilip kaybolmalı.

---

### FA4-019 [P1] Klon yan oda düzenleri (`01A/15A/20A/35A`), 10 sıfır-dekorlu oda ve arka plan tekrarları (`AN3-012` kısmen açık)
- **Kategori:** Oda görseli
- **Konum:** `scenes/rooms/{awakening_s_room,library_archive_vault,experiment_twin_lab,core_last_record}.tscn`, `scripts/world/room_atmosphere.gd:26-53`, 10 sıfır-dekorlu oda `.tscn`
- **Sorun:**
  1. FIX-2 dört klon yan odaya (`01A, 15A, 20A, 35A`) birer `Decor` katmanı eklese de `shot 18` ve `shot 19`'da **soldan sağa oynanış prop dizilimi hâlâ birebir aynı şablon** (`[Sarı Fotoğraf] → [Kan Dikeni] → [Plaka] → [Kapı] → [Sıralı Kitaplar]`). Hikâyede özel yeri olan `ODA 01A · S.'nin Odası` hâlâ jenerik `decay/far_alt.png` duvarını kullanıyor. `ODA 35A` (`shot 18` sol) üzerindeki çiğ beyaz diagonal ışık üçgeni altındaki sunağı sertçe kesiyor.
  2. Statik sahne taramasında **10 oda** (`awakening_vigil`, `core_bloom_garden`, `core_memory_vault`, `experiment_core_conduit`, `experiment_quarantine`, `library_forbidden_wing`, `library_reading_cell`, `library_upper_stacks`, `mirrors_labyrinth`, `mirrors_shrine`) `.tscn` içinde **0 adet `Decor` ve 0 adet yerleşik `Sprite2D`** içeriyor.
  3. `ODA 02A · İlk Bedenler Mahzeni` hâlâ `ODA 01`'in yataklı/kapsüllü `awakening/far.png` arka planını kullanıyor.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/18_room_last_record_35A.png`, `19_room_s_room_01A.png` + 47 oda statik sahne taraması
- **Önerilen düzeltme:** `ODA 01A (S.'nin Odası)` ve `ODA 02A (İlk Bedenler Mahzeni)` için özgün piksel art arka planlar (**PixelLab / Nano Banana → piksel art temizliği**) üretilmeli; 4 klon yan odada platform/prop geometrisi ayrıştırılmalı; 10 boş sahneli odaya mevcut bölge proplarından 3–5 sahne dekoru eklenmeli.

---

### FA4-020 [P2] Dünya etiketleri (`echo_altar.gd`, `echo_trial.gd`) diyalog/modal açıkken gizlenmiyor
- **Kategori:** Okunabilirlik / UI düzeni
- **Konum:** `scripts/world/echo_altar.gd:109-128`, `scripts/world/echo_trial.gd:118-135`
- **Sorun:** `room_transition.gd` `UiGate.gate_changed` dinleyip diyalogda kapı etiketini gizlerken, `echo_altar` ve `echo_trial` sabit dünya etiketleri diyalog kutusunun hemen altında görünmeye devam ediyor (`shot 08, 27` — `Yankı Sunağı · E: kaydet`).
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/08_portrait_unknown_live.png`, `27_final_x_actor_and_portrait.png`
- **Önerilen düzeltme:** **Yama.** Her iki betiğe `UiGate.gate_changed` bağlantısı eklenip `layer != UiGate.Layer.NONE` iken `_label.visible = false` yapılmalı.

---

### FA4-021 [P2] Diyalog, Günlük ve basınç plakasında açılış/etkileşim geri bildirimi (juice) eksik (`AN3-020` açık kalan kısım)
- **Kategori:** Animasyon / UI düzeni
- **Konum:** `scripts/ui/hud_controller.gd:426-461`, `scripts/ui/journal_ui.gd:137-152, 169-191`, `scripts/world/pressure_plate.gd:118-127`
- **Sorun:** Diyalog paneli, Günlük kitabı ve sekme geçişleri 0 sn keskin kesmeyle beliriyor; günlük sekme tıklamalarında `ui_click` çalmıyor; basınç plakası basıldığında yalnız `modulate` rengi değişiyor, taş fiziksel olarak 2 px aşağı çökmüyor.
- **Kanıt:** Kod incelemesi (`hud_controller.gd:426`, `journal_ui.gd:137-191`, `pressure_plate.gd:119`).
- **Önerilen düzeltme:** **Yama.** Diyalog ve Günlük için 0.12 sn alfa + 4 px dikey kayma tween'i; günlük sekmelerine `ui_click`; basınç plakasına `sprite.position.y += 2` tam piksel tween'i eklenmeli.

---

### FA4-022 [P2] Kullanılmayan 34 eski karakter dosyası APK'ya paketleniyor (`AN3-024` genişletildi)
- **Kategori:** Karakter tasarımı / varlık temizliği
- **Konum:** `assets/characters/noroi_sheet.png` (117 KB), `assets/characters/shilda_keeper_sheet_104x128.png` (798 KB), `assets/characters/noroi/frame_00..15.png`, `assets/characters/keeper/frame_00..15.png`
- **Sorun:** Hiçbir sahne/betik tarafından referans verilmeyen bu 34 eski PNG ve `.import` dosyası Godot tarafından içe aktarılıp Android APK boyutunu gereksiz şişiriyor ve yeni geliştirici/ajanları yanıltıyor.
- **Kanıt:** Repo grep taraması (0 kod/sahne referansı, 34 `.import` girdisi).
- **Önerilen düzeltme:** **Yama.** Bu dosyalar silinmeli veya `.gdignore` barındıran `assets/_src/legacy/` altına taşınmalı.

---

### FA4-023 [P2] `themes/torimon_ui.tres` neredeyse boş; buton/panel/scrollbar stilleri 4 farklı betiğe dağılmış durumda
- **Kategori:** Tema
- **Konum:** `themes/torimon_ui.tres`, `scripts/ui/gothic_modal_panel.gd:150-175`, `scripts/ui/hud_controller.gd:1548-1630`, `scripts/ui/title_screen.gd:368-383`, `scripts/ui/journal_ui.gd:71-77`
- **Sorun:** Proje teması (`torimon_ui.tres`) 22 satırlık ham font tanımından ibaret. `Button`, `PanelContainer`, `VScrollBar`, `HScrollBar` stilleri temada tanımlı olmadığı için tüm `ScrollContainer` bileşenleri varsayılan pürüzsüz gri Godot kaydırma çubuğuyla görünüyor (`shot 02, 11, 13`) ve her UI betiği kendi ad-hoc `StyleBoxFlat` ve hardcoded renklerini (`Color(0.95, 0.88, 0.8)`, `Color(0.9, 0.55, 0.45)` vb.) üretiyor.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/02_title_settings_20x9.png`, `11_journal_gunluk_1280x720.png`, `13_journal_pause_settings_20x9.png`
- **Önerilen düzeltme:** **Tema baştan kurulmalı.** `themes/torimon_ui.tres` içinde tüm gotik `Button`, `PanelContainer`, pikselli `VScrollBar` (6 px genişlik, `corner_radius = 0`, `Palette.STONE`/`Palette.CRIMSON`) stilleri merkezi tanımlanmalı; ad-hoc renk literalleri `Palette` sabitlerine çekilmeli.

---

### FA4-024 [P2] "Yazı boyutu: Büyük" ayarı yalnız diyalog metnini büyütüyor; Günlük, Harita ve HUD etkilenmiyor
- **Kategori:** Okunabilirlik / tema *(AN3-022 ek bulgu)*
- **Konum:** `scripts/ui/hud_controller.gd:370-375`, `scripts/ui/journal_ui.gd`, `scripts/autoload/ui_theme.gd:54`
- **Sorun:** `PixeloidSans` Türkçe karakterleri (`ğüşıöç İĞÜŞÖÇ`) eksiksiz ve temiz çiziyor (`shot 06`), ancak erişilebilirlik için konulan **"Yazı boyutu: Büyük"** (`GameSettings.font_large`) ayarı yalnızca `hud_controller.gd:373` içindeki `dialogue_text` etiketini ölçekliyor — Günlük sayfaları, harita metinleri, hedef satırı ve seçim kutuları küçük kalmaya devam ediyor.
- **Kanıt:** `docs/qa/full-audit-2026-12/fa4_shots/06_dialogue_large_font_20x9.png`, `11_journal_gunluk_1280x720.png` + kod incelemesi (`journal_ui.gd` içinde `font_scale` referansı 0).
- **Önerilen düzeltme:** **Yama.** `GameSettings.font_scale()` Günlük gövdesi/listesi, hedef metni ve diyalog seçim butonlarına da uygulanmalı; harita alt sınırı `>= 11 px` yapılmalı; `FONT_ANTIALIASING_NONE` vs `GRAY` 20:9/16:9 telefon çözünürlüğünde A/B test edilmeli.

---

## Baştan Yazılması Önerilen Arayüzler / Varlıklar

Kullanıcının *"gerekirse arayüzü baştan yazarız, karakter tasarımları, animasyonlar"* yaklaşımı doğrultusunda, **yama ile kurtarmak yerine doğrudan temiz bir mimariyle yeniden kurulması en yüksek kalite/emek oranını verecek** 5 arayüz ve 4 varlık grubu:

### A. Baştan Yazılması Önerilen Arayüzler (UI)
1. **Merkezi Gotik UI Teması (`themes/torimon_ui.tres` + `GothicModalPanel` 9-dilim çerçeve):**
   - *Neden baştan:* 4 ayrı betikte dağınık `StyleBoxFlat` yamaları, varsayılan gri `VScrollBar`'lar ve `menu.png` kes-yapıştır `TILE` bozulması (`FA4-012, FA4-023`) yamayla bitmiyor. Tek gerçek 9-dilim piksel çerçeve + tek Godot `Theme` tüm oyun UI'ını anında tek dile kavuşturur.
2. **Günlük + Harita + Duraklatma Kitap Arayüzü (`journal.tscn`, `journal_ui.gd`, `journal_map.gd`, `session_menu.gd` kitap sütunları):**
   - *Neden baştan:* `193×128`'lik kırmızı kurdeleli eski kitap görseli yüzünden sağ sayfanın %40'ı ölü alan, metinler deri kapağa taşıyor, ses düğmeleri tokaya biniyor, sekmeler kitaptan geniş ve 482 px daralması `◈ Yan` harita lejantını sildi (`FA4-003, FA4-013`). Kurdelesi kenara alınmış geniş bir 9-dilim gotik kitap çerçevesi (`~560×312`) ve ortak `SettingsPanel` (Başlık + Duraklatma aynı ayar bileşeni) ile baştan yazılmalı.
3. **Bulmaca & Şifre Modalları (`page_order_puzzle.gd` + `HUD/SealCode`):**
   - *Neden baştan:* `PageOrderPuzzle` `380 px` ile 360 px ekrandan taşıyor ve 6 düğmeli hantal akışa sahip (`FA4-002`); `SealCode` çerçevesiz ve Android Geri bağlantısı eksik (`FA4-004`). İkisi de yeni `GothicModalPanel` üstünde dokunmatik-öncelikli (`<= 310 px` yükseklik) baştan yazılmalı.
4. **Üst HUD Bildirim & Sınav Şeridi (`echo_trial.gd` HUD + `curse_vfx.gd` fısıltı + `region_title_card.gd` / `seal_banner.gd`):**
   - *Neden baştan:* 5 ayrı `CanvasLayer` birbirinden habersiz üst yarıya metin/siyah kutu yığıyor (`FA4-001, FA4-011, FA4-018`). Tüm geçici üst bildirimler (Bölge Kartı, Mühür Banner'ı, Lanet Fısıltısı, Yankı Sınavı Sayacı) `HUD` içinde tek bir **Bildirim/Üst Şerit Yöneticisi** kuyruğunda toplanmalı.
5. **Başlık Ekranı Ayarlar & Düzen (`title_screen.gd`):**
   - *Neden baştan:* Ayarlar 230×160 dar kutuya sıkışıp buton kesiyor ve 6 ayarı eksik bırakıyor, çiçekler alt ipucunun üstüne biniyor (`FA4-012`). Ana sayfa / iki sütunlu ortak Ayarlar / Jenerik geçişleri temiz tek katman düzeninde yenilenmeli.

### B. Baştan Üretilmesi Önerilen Varlıklar (Araç Önerisiyle)
1. **Noroi Hareket Paketi (`assets/characters/noroi_motion/`, 9+4 animasyon) — Araç: `PixelLab` + `Aseprite`:**
   - Mevcut onaylı tasarım (sağ iris kırmızı, yırtık açık pelerin, tek göğüs sembolü, bol şort + tokalı bot) korunarak `112×96` tuvalde (kesilmeyen kılıç yayı), ≤24 renk gerçek piksel art, sabit zemin `bottom_y`, + `soul_cast`, `interact`, `push`, `carry` animasyonları (`FA4-006, FA4-007`).
2. **Shilda / Keeper Beyaz Saçlı Sprite Seti (`assets/characters/keeper_sheet.png`) + Kurucu X Sprite (`x_sheet.png`) — Araç: `PixelLab` + `Aseprite`:**
   - Shilda'yı kanona ve yeni portreye uygun **beyaz saçlı** (216 cm boy oranı korunarak, ≤28 renk gerçek piksel art) + final insan formu karesiyle yenile; Kurucu X'in vektör bowling lobutu (`FinalXActor`) yerine gerçek `104×128` pikselli sprite üret (`FA4-005, FA4-009`).
3. **Birleşik Diyalog Portre Seti (`assets/portraits/*.png` + `portrait_frame.png`) — Araç: `PixelLab` / `Aseprite` (piksel portre seçilirse — önerilen) veya `Nano Banana` + elle temizlik (yüksek çözünürlüklü portre seçilirse):**
   - Noroi (normal/sad — kesik dikişsiz), Shilda (beyaz saçlı normal/sad/stern — `rembg` artıksız, `stern` bağlı), `???` (lila konturlu görünür siluet) ve Kurucu X (paltolu/tutarlı) tek çözünürlük ve tek sanat dilinde (`FA4-008, FA4-009`).
4. **6 Temel Dünya Mekaniği + 3 Dokunmatik İkon + 2 Özel Oda Arka Planı — Araç: `PixelLab` / `Aseprite`:**
   - Dünya propları (`1 texel = 1 dünya pikseli`): `blood_thorn.png` (dikenli kan kristali), `curse_cloud_puff.png`, `curse_barrier.png`, `memory_seal_pedestal.png`, `echo_altar_pedestal.png`, `clock_dial_stand.png`, `gate_blocker_bars.png`, `mirror_cracked.png` (`FA4-015, FA4-016`).
   - Dokunmatik ikonlar (`64×64`, `attack.png` ile aynı piksel halka): `jump.png`, `arrow_left.png`, `arrow_right.png` (`FA4-014`).
   - Özel oda duvarları: `ODA 01A (S.'nin Odası)`, `ODA 02A (Mahzen)`, `ODA 02 (Balkon)`, `ODA 07A (Sarnıç)` (`FA4-016, FA4-019`).
