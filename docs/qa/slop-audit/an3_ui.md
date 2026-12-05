# AN3 — UI ve Görsel Tasarım Denetimi (THE ROOM REMEMBERS v1.20.6)

**Denetçi:** AN3 (UI & Görsel Tasarım Denetçisi)  
**Hedef Proje:** `THE-ROOM-REMEMBERS` (Godot 4.7.2, `640×360` temel viewport, `canvas_items / expand`, PC + Android yatay dokunmatik)  
**Denetim Kapsamı:** 47/47 oda ekran görüntüsü (`C:/tb/qa_ui` taze import + canlı GPU render), başlık ekranı, duraklatma & başlık ayarları, diyalog kutusu + seçim kutusu + 6 portre/anlatıcı durumu, günlük (Günlük / Notlar / İzler / Harita & Mühürler / Menü — normal & büyük yazı), dokunmatik kontrol katmanı (`1280×720`, `1600×720`, `2048×1536`, `2400×1080`), lanet VFX (62/84/96), lanet ele geçirilme ölüm kartı, ölüm sekansı (vinyet + ruh + yatak mührü), final sekansı (X aktörü, Bölge 01–04 ekranları, BÖLÜM I SONU kartı, Jenerik) ve UI/dünya betiklerinin kaynak kod incelemesi.

---

## Özet

| Metrik | Değer |
|---|---|
| **Toplam Bulgu** | **24** |
| **P0 (Oynanışı engeller / okunmaz)** | **6** (`AN3-001` – `AN3-006`) |
| **P1 (Belirgin ucuz / AI-slop görüntüsü veya kafa karıştırır)** | **14** (`AN3-007` – `AN3-020`) |
| **P2 (Cila)** | **4** (`AN3-021` – `AN3-024`) |
| **Kanıt Görseli Sayısı / Toplam Boyut** | **40 PNG / 10.96 MB** (`docs/qa/slop-audit/an3_shots/`) |

### Kategori Dağılımı
- **Kat. 1 — AI-Slop Görsel / Ölçek / Palet:** 8 birincil/ortak bulgu (`AN3-007`, `AN3-008`, `AN3-009`, `AN3-010`, `AN3-011`, `AN3-014`, `AN3-015`, `AN3-021`)
- **Kat. 2 — Tutarlılık (Portre/Sprite, Panel Dili, Tipografi):** 6 bulgu (`AN3-007`, `AN3-008`, `AN3-013`, `AN3-016`, `AN3-022`, `AN3-024`)
- **Kat. 3 — Okunabilirlik (Kontrast, Taşma, Örtme, Hizalama):** 9 bulgu (`AN3-001`, `AN3-002`, `AN3-003`, `AN3-004`, `AN3-005`, `AN3-006`, `AN3-018`, `AN3-019`, `AN3-023`)
- **Kat. 4 — Görsel İletişim (Tehlike, Etkileşim, Oda Kimliği):** 3 bulgu (`AN3-011`, `AN3-012`, `AN3-017`)
- **Kat. 5 — Juice Eksikliği:** 1 kapsamlı sistemik bulgu (`AN3-020`)

### En Kötü 10 Bulgu
1. **`AN3-001` (P0)** — Diyalog seçim kutusu tamamen temasız varsayılan gri Godot `Button` olarak çiziliyor; sahne proplarının üstünde okunaklılık çöküyor.
2. **`AN3-002` (P0)** — Başlık ekranı "Ayarlar" sayfası açıldığında tek bir ayar düğmesi bile görünmüyor; tüm 160 px kutuyu v1.20.6 için bayat/yanlış bir "Nasıl oynanır" duvar metni doldurup alt satırı kesiyor.
3. **`AN3-003` (P0)** — Final odası (`ODA 37 · Çekirdek`) ve derin odalarda (`ODA 35A`, `ODA 29`) dünya etiketleri harf harf üst üste binip okunmaz metin çorbasına dönüşüyor (`YarYankı Sunağıkun: kaydet`).
4. **`AN3-004` (P0)** — Karanlık odada (`ODA 06A · Kemik Mahzeni`) `CanvasModulate` kapı etiketini siyaha gömüyor; çıkış yazısı neredeyse görünmez.
5. **`AN3-005` (P0)** — Diyalog kutusu varsayılan `1280×720` (PC) ve `2048×1536` (4:3) çözünürlüklerde sol üst köşeden can kalplerinin (2. ve 3. kalp) üstüne biniyor.
6. **`AN3-006` (P0)** — Etkileşim seçicisi (`InteractChooser`) tarih sıralama bulmacasında kritik yılı kesiyor (`Sayfa: 2 Aralık 19...`) ve jenerik `İncele / konuş` satırı gösteriyor.
7. **`AN3-007` (P1)** — Bölüm I finalinin ana antagonisti "Kurucu X" oyunda 4 geometrik şekilden oluşan bir tuvalet tabelası silueti (`FinalXActor`), diyalog portresi ise Shilda halesi takan parlak gözlü bir kadın (`portrait_x.png`).
8. **`AN3-008` (P1)** — Piksel art oyunda yumuşak lineer anime portreler kullanılıyor; `portrait_noroi_sad.png` alnında/kaşında bariz kes-yapıştır yatay kesik çizgisi taşıyor, `???` portresi siyah yuvarlağa dönüşmüş durumda.
9. **`AN3-010` (P1)** — Yüksek lanette ekranın tam ortasına 32×32 `halo.png` 8× büyütülüp dev bloklu piksellerle yapıştırılırken ekran kenarları yumuşak Perlin shader damarı çiziyor; `SealIndicator` geniş telefonda ekranda havada kalıyor.
10. **`AN3-012` (P1)** — 47 oda yalnız 6 ana + 5 ikincil arka planı dönüyor; 4 farklı bölgenin gizli/yan odası (`ODA 01A S.'nin Odası`, `ODA 15A`, `ODA 20A`, `ODA 35A`) soldan sağa birebir aynı prop dizilimiyle kopyala-yapıştır şablon.

---

## Genel Stil Teşhisi

**Oyunun gerçek görsel kimliği ne?**  
*The Room Remembers*'ın en güçlü anları (`assets/backgrounds/awakening/far.png`, `library/far.png`, `core/far.png`, `assets/characters/noroi_motion/*`, `assets/characters/keeper_sheet.png`, `assets/trr_refresh/dialogue/dialogue_*.png`, `assets/trr_refresh/screens/domain_01..04.png`, gotik kemerli kapılar `GothicDoorArt` ve 7 renkli `void / deep_stone / stone / pale_lilac / ivory / crimson / dark_red` paleti) son derece tutarlı ve atmosferik bir **gotik karanlık-mor + kan kırmızısı 1-piksel piksel art** kimliği kuruyor.

**Bu kimlik tam olarak nerede bozuluyor?**  
Oyun, **dört farklı görsel katmanın birbirine yamalanmasıyla** "AI/prototip karışımı" hissine düşüyor:
1. **Piksel art + Pürüzsüz Vektör / Shader Çarpışması:** Pikselli oyun alanında düz `draw_circle` Venn-diyagramı lanet bulutları (`curse_cloud.gd`), 7 kırmızı çizgilik lanet bariyerleri (`curse_barrier.gd`), düz vektör kemerli balkon/sarnıç duvarları (`room_backdrop.gd`), pürüzsüz anti-aliased vektör Zıpla tuşu (`hud_touch_button.gd`), yuvarlatılmış sarı `TargetChip` hapı, düz siyah `TitleCardStyle` blokları ve tuvalet tabelası şeklindeki `FinalXActor`.
2. **Piksel Art + Yüksek Çözünürlüklü Anime Portre Çarpışması:** `portrait_medallion.gd` bilerek `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` ile yumuşak anime illüstrasyonlarını pikselli çerçevenin içine yerleştiriyor; üstelik karakterler arası portre stili tutmuyor (`Noroi` cel-shaded + kesik yamalı sad varyantı, `Shilda` boyamalı anime, `X` eski mavi bekçi kırpıntısı).
3. **Aynı Efekt ve Prop'un Her Yere Yapıştırılması (Asset Spam):** `halo.png` hem her nesnenin arkasında parlama hem de 4 ayrı mekaniğin birincil sprite'ı hem de ekran ortasında 8× büyütülmüş lanet göstergesi. `crystal.png` aynı anda ölümcül diken, ayna ve anahtar. `photograph.png` sarı çerçeveyle her odada yerde. 6+ yan oda birebir aynı prop sırasını kopyalıyor.
4. **Temasız Godot UI Artıkları & Çakışan Metin Katmanları:** Diyalog seçim butonları, `CheckButton` iOS anahtarı, gri `VScrollBar` çubukları, 9-dilim esnetilip bozulmuş `GothicModalPanel` sarmaşıkları ve üçlü tekrar/çakışma yapan etkileşim etiketleri oyunun el yapımı hissini anında kırıyor.

---

## Bulgular

---

### `AN3-001` · P0 · Kat. 3 (Okunabilirlik)
- **Ekran/Oda & Konum:** Diyalog Seçim Kutusu (tüm çözünürlükler; özellikle `2400×1080`, `1600×720`, `2048×1536`) · `scripts/ui/hud_controller.gd:498-547` (`_on_choices_shown`, `_place_choice_box`, `_refresh_choice_highlight`)
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/01_dialogue_choices_2400x1080.png` (ek: `08_dialogue_overlaps_hearts_2048x1536.png`)
- **Ne görülüyor:** Gotik piksel çerçeveli diyalog kutusunun altında açılan 3 seçim düğmesi (`> Evet, hatırlıyorum.`, `Hayır, hiçbir şey hatırlamıyorum.`, `Sana güvenmiyorum.`) tamamen temasız varsayılan Godot yarı saydam gri butonları olarak çiziliyor. Düğmeler doğrudan Noroi'nin, cep saatinin ve parlak kırmızı kürenin üstüne biniyor; seçili olmayan satırlar `Color(0.75, 0.75, 0.75)` ile soluklaşıp arka planla karışıyor.
- **Neden sorun:** Kontrast çok düşük (özellikle 2. satır parlak kırmızı kürenin ve şamdanın üstünde zor okunuyor) ve oyunun en önemli anlatı seçim anında "Godot varsayılan teması unutulmuş" ucuz görüntüsü veriyor.
- **Önerilen düzeltme:** `_on_choices_shown` içinde her `Button` için `GothicModalPanel.style_button(b, UiTheme.BODY)` uygula; `normal` stilini `bg_color = Color("#221B27", 0.92)`, `border_color = Color("#493F51")`, `border_width = 2`, seçili satırı `bg_color = Color("#521D29", 0.95)`, `border_color = Color("#E1D3D1")` yap; `UiTheme.apply_outlined(b, UiTheme.BODY, false, Palette.IVORY)` ekle ve seçim kutusunun arkasına tam genişlikte yarı opak `Color("#221B27", 0.55)` karartma paneli koy.
- **Güven:** Yüksek

---

### `AN3-002` · P0 · Kat. 3 (Okunabilirlik)
- **Ekran/Oda & Konum:** Başlık Ekranı → Ayarlar Alt Sayfası (`2400×1080`, `1600×720`, `1280×720`) · `scripts/ui/title_screen.gd:279-324` (`_build_settings_page`), `scripts/ui/session_menu.gd:184-189` (`how_to_play_text`)
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/02_title_settings_2400x1080.png`
- **Ne görülüyor:** "Ayarlar"a basıldığında açılan `SettingsScroll` (`custom_minimum_size = Vector2(230, 160)`) kutusunun tamamı 7 satırlık "Nasıl oynanır?" yazısıyla doluyor (`odada kalır ve bulmacalara` satırı alttan ikiye kesiliyor). Ekranda **tek bir ayar düğmesi (Ses, Müzik, Joystick, Titreşim, Buton boyutu) bile görünmüyor**. Üstelik görünen metin `"Sağda zıplama, etkileşim, saldırı, atılma ve yankı."` diyerek v1.20.6'da kaldırılmış düğmeleri tarif ediyor.
- **Neden sorun:** Oyuncu başlık ekranından ses veya dokunmatik ayarını değiştirmek istediğinde ayarların var olduğunu dahi göremiyor; metin yanlış tuş bilgisi vererek ilk dakikadan kafa karıştırıyor.
- **Önerilen düzeltme:** `how_to_play_text()` metnini `title_screen.gd:298` üzerinden `SettingsScroll` içine koymaktan vazgeç; sağdaki kayıt kartı alanını (`_card_box`) Ayarlar sayfasındayken "Kontroller" özetine çevir veya "Nasıl Oynanır"ı ayrı sekme/buton yap. `how_to_play_text()` metnini v1.20.6 gerçekliğine güncelle ("Solda hareket, sağda Kılıç (basılı: Ruh Kesimi) ve Zıpla, atılma için sağ yarıda kaydır, etkileşim için nesneye dokun"). Ayrıca `SettingsScroll` yüksekliğini `200 px` yap ve başlık ayarlarına duraklatmadaki eksik ayarları (`Metin hızı`, `Yazı boyutu`, `Ekran sarsıntısı`, `Müzik/Efekt sesi`) eşitle.
- **Güven:** Yüksek

---

### `AN3-003` · P0 · Kat. 3 (Okunabilirlik)
- **Ekran/Oda & Konum:** `ODA 37 · Çekirdek` (`core.tscn`), `ODA 35A · Son Kayıt` (`core_last_record.tscn`), `ODA 29 · Yansıma Labirenti` (`mirrors_labyrinth.tscn`), `ODA 24 · Gözlem Camı`, `ODA 26 · İki Yankı`, `ODA 28 · Kırılmayan Ayna` · `scripts/world/echo_altar.gd:53-61`, `scripts/world/interact_glow.gd:189-207`, `scripts/world/echo_trial.gd:49`, `scripts/world/room_transition.gd:72-86`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/03_core_label_garble.png`, `docs/qa/slop-audit/an3_shots/04_last_record_label_collision.png`, `docs/qa/slop-audit/an3_shots/05_labyrinth_door_shilda_overlap.png`
- **Ne görülüyor:**
  - `ODA 37 · Çekirdek` içinde `echo_altar.gd`'nin kendi etiketi (`Yankı Sunağı · E: kaydet` / `Dokun: kaydet`) ile `interact_glow.gd`'nin `InteractNameLabel` etiketi (`Yankı Sunağı`) tam aynı dikey koordinatta üst üste çizilip **`YarYankı Sunağıaydet`** (mobilde `YarYankı Sunağıkun: kaydet`) şeklinde tamamen okunmaz hale geliyor; altta HUD aynı adı 3. kez tekrarlıyor.
  - `ODA 35A · Son Kayıt` içinde `Yankı Sunağı · E: kaydet` ve `Yankı Sınavı · kilitli` yatayda çarpışıp **`Yankı Sunağı · E: kayYankı Sınavı · kilitli`** oluyor.
  - `ODA 29 · Yansıma Labirenti` içinde sol kapının `Kırılmayan Ayna` etiketi ile Shilda'nın `Shilda` etiketi harf harf çakışıyor.
- **Neden sorun:** Oyunun doruk noktası olan final odasında ve geç oyun bulmaca odalarında oyuncu üst üste binmiş okunmaz harf yığınıyla karşılaşıyor.
- **Önerilen düzeltme:** Tek bir etkileşim etiketi kaynağına in: `interact_glow.gd` üstündeki `InteractNameLabel` düğümünü, ebeveyninde kendi `_label` düğümü olan (`echo_altar.gd`, `echo_trial.gd`) nesnelerde oluşturma (`if par.is_in_group("echo_altar") or par.is_in_group("echo_trial"): return`). Daha iyisi, `echo_altar.gd:53-61` ve `echo_trial.gd` üzerindeki sabit dünya etiketlerini yalnız kayıt/sınav aktifken göster, pasifken tamamen gizleyip alt HUD etiketine bırak. Yakın kapı/NPC etiketleri için dünya etiket çakışma çözücü (dikey `22 px` kademeli öteleme) ekle.
- **Güven:** Yüksek

---

### `AN3-004` · P0 · Kat. 3 (Okunabilirlik)
- **Ekran/Oda & Konum:** `ODA 06A · Kemik Mahzeni` (`scenes/rooms/decay_catacombs.tscn`, `dark = true`) · `scripts/world/built_room.gd:46-56`, `scripts/world/room_transition.gd:72-86`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/06_dark_room_unreadable_door.png`
- **Ne görülüyor:** Karanlık odadaki `CanvasModulate` (`dark_color = Color(0.16, 0.13, 0.2, 1.0)`), dünya uzayında bulunan `DoorLabel` (`Sarmaşık Yolu / [E] Geç`) düğümünü de karartıyor. Kapı etiketi koyu arka plan üstünde neredeyse siyah-gri (`~#28222F`) renge düşüyor ve okunmuyor. Aynı etki karanlık odalardaki diğer dünya etiketlerinde de oluşuyor.
- **Neden sorun:** Oyuncu karanlık odada çıkış kapısının nereye gittiğini ve kapının açık mı mühürlü mü olduğunu okuyamıyor.
- **Önerilen düzeltme:** `room_transition.gd:72-85` ve `interact_glow.gd:190-206` içindeki tüm dünya `Label` düğümlerine `CanvasItemMaterial` ile `light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED` ata ve `UiTheme.apply_outlined(_label, 14, false, Palette.IVORY)` kullanarak 3 px `VOID` dış çizgi ekle.
- **Güven:** Yüksek

---

### `AN3-005` · P0 · Kat. 3 (Okunabilirlik)
- **Ekran/Oda & Konum:** Diyalog Paneli (`1280×720` varsayılan PC ve `2048×1536` 4:3 tablet) · `scenes/ui/hud.tscn:19-25, 242-258`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/07_dialogue_overlaps_hearts_1280x720.png`, `docs/qa/slop-audit/an3_shots/08_dialogue_overlaps_hearts_2048x1536.png`
- **Ne görülüyor:** `SafeArea/Dialogue` (`offset_left = -270, offset_right = 270, offset_top = 24` → 640×360 tabanda `x = 50..590, y = 24..189`), sol üstteki `SafeArea/Hearts` (`x = 12..108, y = 10..38`) satırıyla doğrudan kesişiyor. Diyalog kutusunun süslü sol üst köşesi 2. ve 3. kalbin alt yarısının üstüne biniyor.
- **Neden sorun:** Varsayılan PC çözünürlüğünde (1280×720) oyunun neredeyse her diyalog satırında HUD elemanları birbiriyle çarpışıyor; özellikle çatışma/hasar anındaki diyaloglarda can takibi bozuluyor ve amatör hizalama hissi veriyor.
- **Önerilen düzeltme:** İki somut seçenekten birini uygula: (1) `scenes/ui/hud.tscn` içinde `SafeArea/Dialogue` `offset_top = 44.0`, `offset_bottom = 196.0` yaparak kalp satırının (`y = 42`) tamamen altına indir; veya (2) `hud_controller.gd:_on_dialogue_page` içinde diyalog açıkken `hearts_row.visible = false` yap (zaten `RoomHeader` satır 457'de gizleniyor) ve `_on_dialogue_closed` içinde tekrar aç.
- **Güven:** Yüksek

---

### `AN3-006` · P0 · Kat. 3 (Okunabilirlik)
- **Ekran/Oda & Konum:** `ODA 02A · İlk Bedenler Mahzeni`, `ODA 02 · Gözlem Balkonu`, `ODA 11 · Hafıza Kütüphanesi`, `ODA 15 · Üst Raflar`, `ODA 20 · Yankı Devresi` · `scripts/ui/hud_controller.gd:1405-1417, 1507-1549, 1693-1711`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/09_chooser_truncates_year.png` (ek: `15_balcony_halo_spam_and_vector_bg.png`, `16_library_asset_zoo.png`)
- **Ne görülüyor:** `InteractChooser` sabit `192 px` genişlikte (`offset_left = -96, offset_right = 96`) tutulduğu için tarih sıralama bulmacasında **`▸ E · Sayfa: 2 Aralık 19...`** şeklinde **yılı (`1927`) üç noktayla kesiyor**. Aynı seçicinin 2. satırı (`ODA 02A`, `ODA 02`, `ODA 11`, `ODA 15`) hiçbir anlam taşımayan jenerik **`İncele / konuş`** fallback metnini gösteriyor. `ODA 20` içinde iki satır da neredeyse özdeş (`▸ E · Kırık Anı Parçası · ...` ve `Kırık Anı Parçası · oku`).
- **Neden sorun:** Oyuncunun nesneleri ayırt edip tarih sırasına göre seçmesi gereken kritik bulmacada ayırt edici bilgi (yıl / nesne adı) kesiliyor veya jenerik etiketle gizleniyor.
- **Önerilen düzeltme:** `hud_controller.gd:1408-1409` içindeki `_chooser` genişliğini sabit `192 px` yerine dinamik (`min_w = 240, max_w = 380`) yap veya `clip_text = false` ile içeriğe göre genişlet; `_friendly_target()` fallback'ini (`İncele / konuş`) kaldırıp tüm etkileşilebilir sahne düğümlerine anlamlı `get_interact_label()` zorunlu kıl (ör. `ODA 20` parçalarına `Parça I / II / III` numarası ekle).
- **Güven:** Yüksek

---

### `AN3-007` · P1 · Kat. 1 & 2 (AI-Slop / Karakter Tutarsızlığı)
- **Ekran/Oda & Konum:** Bölüm I Finali (`ODA 37 · Çekirdek` + X Diyalogları) · `scripts/story/final_x_actor.gd:19-37`, `scripts/story/final_sequence.gd:7-8, 229-253`, `assets/portraits/portrait_x.png`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/10_final_x_placeholder_and_garble.png`, `docs/qa/slop-audit/an3_shots/11_portrait_x_mismatch.png`
- **Ne görülüyor:** Finalde sahneye giren ana antagonist **Kurucu X**, `FinalXActor._draw()` ile çizilmiş siyah bir yamuk, düz omuz dikdörtgeni, siyah yuvarlak baş ve pürüzsüz beyaz kenar çizgisinden oluşan bir **tuvalet kapısı figürü / bowling lobutu** gibi duruyor. Aynı karakterin diyalog portresi (`portrait_x.png`) ise uzun saçlı, **Shilda'nın dikenli halesini takan**, parlak beyaz çizgi film gözlü mavi-gri bir kadın silueti! Ayrıca Shilda'nın finaldeki "insan formuna dönüşümü" (`final_sequence.gd:229-253`) yeni sprite yerine mevcut bekçi sprite'ını `Color(1.35, 1.3, 1.25)` parlatıp `%6` küçültmekten ibaret.
- **Neden sorun:** Tüm oyunun 37 odalık gizeminin zirve anında yer tutucu geometri + yanlış cinsiyet/siluetli geri dönüştürülmüş portre tüm dramatik etkiyi sıfırlıyor.
- **Önerilen düzeltme:** `FinalXActor` için `noroi_motion` / `keeper_sheet` ile aynı piksel yoğunluğunda (`~104×128`, `TEXTURE_FILTER_NEAREST`), yüzü gölgeli uzun paltolu pikselli `x_sheet.png` sprite'ı üret ve `portrait_x.png`'yi bu tasarıma uyumlu (halesiz, gölgeli paltolu, soğuk gümüş vurgulu) yeni bir portreyle değiştir. Shilda insan formu için en azından halesiz + sadeleştirilmiş kıyafetli ayrı bir `keeper_human_idle` karesi ekle.
- **Güven:** Yüksek

---

### `AN3-008` · P1 · Kat. 1 & 2 (AI-Slop / Portre & Sprite Tutarsızlığı)
- **Ekran/Oda & Konum:** Diyalog Portre Madalyonu (tüm konuşmalar) · `scripts/ui/portrait_medallion.gd:5-31, 65-74`, `assets/portraits/portrait_noroi.png`, `assets/portraits/portrait_noroi_sad.png`, `assets/portraits/portrait_shilda.png`, `assets/portraits/portrait_unknown.png`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/12_portrait_noroi_sad_seam.png`, `docs/qa/slop-audit/an3_shots/13_portrait_shilda_style_clash.png`, `docs/qa/slop-audit/an3_shots/14_portrait_unknown_blackblob.png`
- **Ne görülüyor:**
  1. **Stil çarpışması:** 1-piksel pikselli diyalog çerçevesi (`dialogue_default.png`) içinde pürüzsüz anti-aliased vektör çift halka (`draw_arc(..., true)`) ve `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` kullanan yüksek çözünürlüklü anime portreler duruyor.
  2. **Bozuk kes-yapıştır artefaktı (`portrait_noroi_sad.png`):** Noroi'nin üzgün portresinde saç kâküllerinin ve kaşların tam üstünde **jilet gibi keskin yatay dikdörtgen yapıştırma çizgisi** ve bulanık klon-damgalı ters çevrilmiş ağız var (bariz amatör/AI yama izi).
  3. **Karakter içi tutarsızlık:** `portrait_noroi.png` düz çizgili anime + opak koyu zemin + sol gözünde kırmızı nişangâh (oyun içi sprite'ta böyle bir göz yok); `portrait_shilda.png` ise şeffaf zeminli boyamalı (painterly) yarı-gerçekçi başka bir anime stilinde.
  4. **Görünmeyen `???` portresi:** Zaten koyu olan `portrait_unknown.png`, `portrait_medallion.gd:71`'de `tint = Vector3(0.55, 0.5, 0.7)` ve `vignette = 0.5` ile ikinci kez karartılınca `VOID` dairenin içinde **neredeyse tamamen siyah boş bir daireye** dönüşüyor.
- **Neden sorun:** Oyuncunun saatlerce yüzüne baktığı ana karakter portreleri "farklı AI araçlarından alınıp kes-yapıştır yapılmış" hissi veriyor; `???` silueti okunmuyor.
- **Önerilen düzeltme:** Tüm portreleri tek bir **64×64 piksel art portre seti** (`TEXTURE_FILTER_NEAREST`, `data/meta/palette.json` 7 rengine kilitli) olarak yeniden çiz ve madalyon halkasını vektör `draw_arc` yerine pikselli bir çerçeve PNG'sine (`portrait_frame.png`) çevir. Acil ara çözüm olarak: `portrait_noroi_sad.png` üzerindeki kesik dikdörtgen yamayı temizle, `portrait_medallion.gd:71` içindeki `shilda_unknown` tint'ini `Vector3(1.15, 1.05, 1.3)` yapıp siluetin arkasına hafif soluk lila (`#AB98A9`, alpha `0.18`) arka ışık koy.
- **Güven:** Yüksek

---

### `AN3-009` · P1 · Kat. 1 (AI-Slop / Anlamsız Parıltı Spamı)
- **Ekran/Oda & Konum:** Tüm odalar (özellikle `ODA 02`, `ODA 03`, `ODA 11`, `ODA 18`, `ODA 19`, `ODA 27`) · `scripts/world/interact_glow.gd:137-141, 182-187, 296-302`, `scripts/world/echo_altar.gd:50`, `scripts/world/echo_trial.gd:115`, `scripts/world/ability_pickup.gd:8`, `scripts/world/dial_puzzle.gd:54`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/15_balcony_halo_spam_and_vector_bg.png`, `docs/qa/slop-audit/an3_shots/16_library_asset_zoo.png`
- **Ne görülüyor:** Odadaki hemen her nesnenin arkasında aynı `TEXTURE_FILTER_LINEAR` toplamsal `halo.png` yıldız-halkası sürekli nabız atıyor (`ODA 02`'de yan yana 6 özdeş kırmızı/lila yıldız parıltısı). Üstelik `echo_altar`, `echo_trial`, `ability_pickup`, `dial_puzzle` kendi fiziksel sunak/kaide görselleri olmadığı için doğrudan **`halo.png`'yi ana sprite olarak** kullanıyor — bu yüzden odaların ortasında havada asılı boş neon halkalar yüzüyor (`ODA 03`, `ODA 19`, `ODA 27`).
- **Neden sorun:** Her şey aynı parlak yıldız halesiyle parladığında hiyerarşi kayboluyor ("her yer ışıl ışıl" AI/mobil reklam estetiği), önemli mekanikler dekoratif ipuçlarından ayrışmıyor ve fiziksel nesnesiz yüzen halkalar dünyayı boş/bitmemiş gösteriyor.
- **Önerilen düzeltme:** `interact_glow.gd:296` pasif taban parlaklığını `0.26 + 0.18*pulse` yerine yalnız oyuncu `<= 110 px` yaklaştığında açılacak şekilde `0.0` (uzakta kapalı, yakında yumuşak 1 px `OUTLINE_SHADER` vurgusu) yap; `halo.png`'yi lineer filtreden çıkarıp `TEXTURE_FILTER_NEAREST` ufak 16×16 pikselli kıvılcıma indir. `echo_altar`, `echo_trial`, `dial_puzzle` için zemin üstüne oturan pikselli taş sunak/kaide sprite'ları ekle.
- **Güven:** Yüksek

---

### `AN3-010` · P1 · Kat. 1 & 3 (AI-Slop / Piksel Ölçeği Çorbası & Hizalama)
- **Ekran/Oda & Konum:** Lanet VFX Katmanı (`CurseVFX`, 50–99 lanet bandı; tüm çözünürlükler) · `scenes/ui/curse_vfx.tscn:18-45`, `scripts/ui/curse_vfx.gd:26-63, 71-90, 113-115, 123-125`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/17_curse_vfx_blocky_halo_96.png`
- **Ne görülüyor:**
  1. Lanet 50'yi geçtiğinde ekranın tam ortasında `240×240 px` boyutunda (`offset -120..120`, `scale` ile `1.2×` daha da büyüyen) 32×32 `halo.png` `TEXTURE_FILTER_NEAREST` ile çiziliyor — ekranın merkezinde karakteri ve odayı kapatan **dev 8× büyütülmüş bloklu kırmızı nişangâh pikselleri** beliriyor.
  2. Aynı anda ekran kenarlarında `VIGNETTE_SHADER` **yüksek çözünürlüklü pürüzsüz Perlin gürültüsü kırmızı şeritler** çiziyor — bloklu dev piksel ile pürüzsüz bulanık shader yan yana şiddetle çatışıyor.
  3. `SealIndicator` (`curse_vfx.tscn:35-44`) **sağ çapa (`anchor_left/right`) olmadan sabit `offset_left = 600` ile** yerleştirilmiş; 16:9'da günlük kitabının altına yapışmış etiketsiz minik kırmızı elmas gibi dururken, `2400×1080` geniş telefonda (800 px mantıksal genişlik) ekranın sağından 180 px içeride havada yüzüyor!
  4. `curse_vfx.gd:84-88` içinde `whisper_label` üst-ortada `y = 8..36` konumunda — yani `SafeArea/RoomHeader` (`y = 6..38`) ile **tam üst üste biniyor**!
- **Neden sorun:** Lanet gerilimi atmosfer yaratmak yerine ekran ortasını dev bulanık/bloklu artefaktla kapatıyor, gösterge ne anlama geldiğini anlatmıyor ve fısıltı metni oda başlığıyla çarpışıyor.
- **Önerilen düzeltme:** `curse_vfx.tscn` içindeki merkezi `Halo` düğümünü tamamen kaldır; `VIGNETTE_SHADER` içinde UV'yi `floor(UV * vec2(320.0, 180.0)) / vec2(320.0, 180.0)` ile piksel ızgarasına kilitleyerek dithered/pikselli karanlık damarlar üret. `SealIndicator` düğümünü `SafeArea` sağ üstüne (`anchor_left = 1.0, anchor_right = 1.0, offset_left = -88, offset_top = 82`) taşıyıp yanına `Lanet %XX` veya küçük gotik dolum çubuğu ekle. `whisper_label` konumunu `offset_top = 46, offset_bottom = 74` (veya alt-orta `y = -88`) yaparak `RoomHeader` çakışmasını gider.
- **Güven:** Yüksek

---

### `AN3-011` · P1 · Kat. 1 & 4 (AI-Slop / Tehlike Okunabilirliği)
- **Ekran/Oda & Konum:** `ODA 09 · Çatlak Duvar`, `ODA 22 · Karantina Mahzeni`, `ODA 32 · Son Eşiğe`, `ODA 30 · Ayna Tapınağı`, `ODA 33 · Son Merdiven`, `ODA 36 · Çiçek Bahçesi` · `scripts/world/curse_cloud.gd:64-77`, `scripts/world/curse_barrier.gd:41-46`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/18_curse_cloud_red_circles.png`, `docs/qa/slop-audit/an3_shots/19_curse_barrier_sticks.png`
- **Ne görülüyor:**
  - `CurseCloud` (`curse_cloud.gd:77`): 34 adet keskin kenarlı düz yarı saydam kırmızı `draw_circle` diski üst üste biniyor — tıpkı bir Venn diyagramı veya debug çarpışma küresi yığını gibi görünüyor.
  - `CurseBarrier` (`curse_barrier.gd:45`): `Gölge Atılması` ile geçilen kırmızı lanet perdesi, havada çapraz sallanan 7 adet `2.0 px` kalınlığında düz kırmızı `draw_line` çubuğu olarak çiziliyor.
- **Neden sorun:** Oyunun iki temel çevresel tehlikesi/engeli, detaylı gotik piksel art odaların içinde kaba programcı çizimi gibi sırıtıyor; bariyerin katı bir engel olduğu uzaktan okunmuyor.
- **Önerilen düzeltme:** `curse_cloud.gd` içinde düz `draw_circle` yerine pikselli duman sprite parçacıkları (`CPUParticles2D`, 16×16 pikselli sis dokusu, `Palette.DARK_RED` → `Palette.CRIMSON` renk rampası, `TEXTURE_FILTER_NEAREST`) + zeminde ince kırmızı lanet dumanı tabanı kullan. `curse_barrier.gd` için dikey pikselli gotik zincir/rüzgâr perdesi sprite'ı + altta/üstte taş ankraj (`16×120` döşenebilir piksel doku + dikey akan kırmızı parçacıklar) kullan.
- **Güven:** Yüksek

---

### `AN3-012` · P1 · Kat. 1 & 4 (Oda Kimliği / Kopyala-Yapıştır Odalar)
- **Ekran/Oda & Konum:** 47 oda geneli; özellikle `ODA 01` vs `ODA 02A`, `ODA 03/05/06/07`, `ODA 19/20/21/23` ve 4 birebir kopya yan oda: `ODA 01A (S.'nin Odası)`, `ODA 15A (Kayıt Mahzeni)`, `ODA 20A (İkiz Laboratuvarı)`, `ODA 35A (Son Kayıt)` · `scripts/world/room_atmosphere.gd:28-53`, `scenes/rooms/{awakening_s_room,library_archive_vault,experiment_twin_lab,core_last_record}.tscn`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/20_clone_room_archive_vault.png`, `docs/qa/slop-audit/an3_shots/21_clone_room_s_room.png`, `docs/qa/slop-audit/an3_shots/22_awakening_crypt_duplicate_bg.png`
- **Ne görülüyor:**
  1. 47 oda yalnız 6 ana + 5 ikincil arka plan görselini paylaşıyor. `ODA 01 · Uyanış` ve `ODA 02A · İlk Bedenler Mahzeni` birebir aynı yatak, cam kapsül, pencere ve çiçekli komodin arka planını kullanıyor (oysa `ODA 02A` bir mahzen!). `ODA 03`, `05`, `06`, `07` dört oda boyunca birebir aynı `decay/far.png` kemerlerini tekrarlıyor.
  2. Çok daha vahimi: 4 farklı bölgedeki özel/yan odalar (`ODA 01A · S.'nin Odası`, `ODA 15A · Kayıt Mahzeni`, `ODA 20A · İkiz Laboratuvarı`, `ODA 35A · Son Kayıt`) soldan sağa **milimetrik olarak aynı prop şablonunu** kopyalıyor: `[Kapı] → [Sarı Çerçeveli Fotoğraf] → [Kırmızı Kristal] → [Plaka] → [Fotoğraf #2] → [Pembe Halka Yankı Sunağı] → [Plaka #2]`. Hikâyede özel anlam taşıyan **`S.'nin Odası`** bile bir yatak, çalışma masası veya kişisel eşya yerine aynı jenerik kopya şablonu ve `decay/far_alt.png` duvar kâğıdını kullanıyor!
- **Neden sorun:** Oyuncu hangi odada olduğunu başlığı okumadan ayırt edemiyor; keşif ve gizli oda ödül hissi ciddi biçimde zedeleniyor ("otomatik üretilmiş seri üretim oda" hissi).
- **Önerilen düzeltme:** En azından `ODA 01A · S.'nin Odası` (çalışma masası, duvar takvimi/yıllar, kişisel defter rafları) ve `ODA 02A · İlk Bedenler Mahzeni` (yatak/pencere arka planı yerine taş nişli mahzen duvarı) için özgün arka plan/sahne düzeni kur. Kopya yan odalardaki `[Fotoğraf][Kristal][Plaka][Fotoğraf][Halka]` dizilimini her bölgenin kendi özgün prop ve platform geometrisiyle (yükseltilmiş niş, farklı ışık tonu, bölgeye özel sahne dekoru) ayrıştır.
- **Güven:** Yüksek

---

### `AN3-013` · P1 · Kat. 1, 2 & 3 (Stil Tutarsızlığı & Dokunmatik Kapatma)
- **Ekran/Oda & Konum:** Mobil Dokunmatik HUD (`1280×720`, `2400×1080`, `2048×1536`) · `scripts/ui/hud_touch_button.gd:61-83`, `scripts/ui/hud_controller.gd:105, 1574-1613, 1660-1691`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/23_touch_style_clash_1280x720.png`, `docs/qa/slop-audit/an3_shots/24_touch_overlap_door_2400x1080.png`
- **Ne görülüyor:** Tek bir mobil oyun ekranında **4 farklı arayüz stili** yan yana duruyor:
  - Sol alt: Kalın merdivenli pikselli `joystick_base.png` + `joystick_thumb.png`.
  - Sağ alt sol düğme: Pikselli `attack.png` kılıç dairesi.
  - Sağ alt sağ düğme: Pürüzsüz anti-aliased vektör çift halka + vektör çift ok (`gothic_ring = true`, `draw_arc(..., true)`).
  - Alt orta: Yuvarlatılmış hap şeklinde (`corner_radius = 10`) parlak sarı çerçeveli (`#F2BF66`) `TargetChip`.
  - Ayrıca `_tick_control_fade` arkasında kapı veya etkileşim nesnesi gördüğünde kılıç/zıpla/joystick düğmelerini **`OCCLUDED_ALPHA = 0.32`** saydamlığına düşürüyor (`2400×1080` `ODA 01`'de sağ alt tuşlar kapının tam üstüne gelip hayalet gibi kayboluyor).
- **Neden sorun:** Yan yana duran kılıç ve zıpla düğmelerinin biri piksel art biri vektör olunca amatör yama hissi doğuyor; %32'ye düşen soluk tuşlar mobilde refleks anında başparmak hedefini belirsizleştiriyor.
- **Önerilen düzeltme:** `hud_touch_button.gd` içindeki vektör `gothic_ring` çizimini kaldırıp `attack.png` ile birebir aynı 32×32 piksel halka çerçevesine sahip `jump.png`, `arrow_left.png`, `arrow_right.png` piksel ikonları kullan (`TEXTURE_FILTER_NEAREST`). `TargetChip` (`hud_controller.gd:1585-1594`) için `corner_radius = 0`, `border_color = Palette.PALE_LILAC`, `bg_color = Color(Palette.VOID, 0.90)` ile gotik piksel diline çek. `OCCLUDED_ALPHA` tabanını `0.32`'den `0.60`'a yükselt ve kapıları/odaları sağ alt başparmak köşesinden en az `64 px` sola veya yukarı konumlandır.
- **Güven:** Yüksek

---

### `AN3-014` · P1 · Kat. 1 & 2 (Stil Tutarsızlığı / Piksel Ölçeği Bozulması)
- **Ekran/Oda & Konum:** `ODA 02` (Balkon), `ODA 04` (Mühürlü Eşik), `ODA 07A` (Sarnıç), `ODA 12` (Üç Tanık), `ODA 16` (Yasak Kanat), `ODA 18` (Gözlem Hücreleri), `ODA 37` (Çekirdek) · `scripts/world/room_backdrop.gd:125-182`, `scripts/world/memory_seal_point.gd:52-75`, `scripts/world/gate_blocker.gd:36`, `scripts/world/lore_point.gd:83-95`, `scenes/rooms/{library_witness,library_forbidden_wing}.tscn`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/25_giant_props_witness.png`, `docs/qa/slop-audit/an3_shots/26_mixed_doors_seal_room.png`, `docs/qa/slop-audit/an3_shots/27_cistern_vector_bg_and_valves.png`
- **Ne görülüyor:**
  - **Vektör oda duvarları:** `ODA 02 · Gözlem Balkonu` ve `ODA 07A · Sarnıç` dokusuz düz gri geometrik kemer/korkuluk/boru çizimiyle (`room_backdrop.gd`) diğer piksel art odalardan tamamen kopuyor; `Sarnıç` vanaları minik beyaz-artılı vektör daireler.
  - **İki farklı kapı dili aynı odada:** Sol kapı detaylı piksel art gotik kemer (`GothicDoorArt`), sağdaki `GateBlocker` (`door_closed.png`) ise düz gri yumuşak yuvarlatılmış bir mezar taşı (`ODA 04`, `07`, `18`, `37`).
  - **Vektör kaideli dev küre:** `MemorySealPoint` (`Sessiz Mühür`) pürüzsüz vektör `draw_circle` + `draw_arc` + düz dikdörtgenlerle çiziliyor.
  - **Absürt prop ölçekleri:** `ODA 12 · Üç Tanık`'ta cep saati, kırmızı çiçek ve balmumu mühür Noroi'nin beli/göğsü kadar devleştirilmiş (3–4× kalın piksel); `ODA 16 · Yasak Kanat`'ta ise kitaplık prop'u Noroi'nin diz boyunda (şamdanın yarısı kadar!).
  - **Sarı çerçeveli polaroid:** `lore_point.gd` her `photograph.png` etrafına parlak sarı düz kare `memory_frame.png` koyup zemine diziyor.
- **Neden sorun:** Farklı kaynaklardan toplanmış, farklı piksel yoğunluğundaki (1×, 2×, 4× ve vektör) öğelerin aynı zeminde yan yana durması oyunun bütünlüklü bir sanat yönetimi olmadığı izlenimini doğuruyor.
- **Önerilen düzeltme:** `1 texel = 1 dünya pikseli` kuralını sabitle: tüm prop `Sprite2D.scale` değerlerini `1.0` (en fazla `0.75–1.25`) bandına çek; `ODA 12` (cep saati/çiçek/mühür) ve `ODA 16` (kitaplık) ölçeklerini düzelt. `door_closed.png` engelini `GothicDoorArt` ile aynı taş dokusuna sahip demir parmaklıklı gotik kapı sprite'ıyla değiştir. `memory_seal_point.gd` için pikselli taş sunak + kırık halka sprite'ı üret. `ODA 02` ve `ODA 07A` arka planlarını dokulu piksel art duvarla değiştir.
- **Güven:** Yüksek

---

### `AN3-015` · P1 · Kat. 1 (Palet Dışı Renkler)
- **Ekran/Oda & Konum:** `ODA 03`, `ODA 05`, `ODA 13`, `ODA 20`, `ODA 26`, `ODA 35` + HUD Ruh Sayacı (`ODA 11`, `15`, `22`, `24`) · `scripts/autoload/palette.gd:13-29`, `scripts/world/sequence_step.gd:62-84`, `scripts/ui/hud_controller.gd:1423`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/28_off_palette_neon_books.png`, `docs/qa/slop-audit/an3_shots/29_off_palette_crystals_and_doors.png`
- **Ne görülüyor:** `data/meta/palette.json` dosyasındaki 7 renkli gotik palet (`#221B27`, `#322A39`, `#493F51`, `#AB98A9`, `#E1D3D1`, `#7E2D3A`, `#521D29`), `Palette.SEQUENCE_TINTS` dizisindeki neon-yeşil (`Color(0.5, 1.0, 0.55)`), elektrik mavisi (`Color(0.3, 0.45, 1.0)`), parlak sarı (`Color(1.0, 0.82, 0.35)`) ve camgöbeği (`Color(0.6, 1.0, 1.0)`) renklerle deliniyor. Açık kitaplar ve kristaller trafik lambası gibi boyanıyor, üstlerine de `draw_circle` ile düz renkli noktalar konuyor. Sol üstteki `Ruhlar 0/2 (0/9)` etiketi de palet dışı bebek mavisi (`Color(0.7, 0.85, 1.0)`).
- **Neden sorun:** Karanlık gotik atmosferin içine parlak RGB birincil renklerle boyanmış "oyuncak/bulmaca blokları" düşüyor; renk körlüğü için renk tonundan ziyade şekil/rükün/sembol kullanmak çok daha atmosferik ve erişilebilir.
- **Önerilen düzeltme:** `Palette.SEQUENCE_TINTS` renklerini doygunluğu düşürülmüş gotik taş/mücevher tonlarına çek (fildişi `#E1D3D1`, soluk lila `#AB98A9`, paslı kehribar `#C79A63`, kan kırmızısı `#9E3B4B`, küllü arduvaz `#6E7F94`, soluk yosun `#7C8F78`) ve ayrımı neon renk + düz daire yerine her adımın üstünde pikselli Romen rakamı (`I, II, III, IV`) veya gotik sembolle ver. `_soul_label` rengini `Palette.PALE_LILAC` veya `Palette.IVORY` yap.
- **Güven:** Yüksek

---

### `AN3-016` · P1 · Kat. 1 & 2 (Piksel Bozulması / Panel Dili Tutarsızlığı)
- **Ekran/Oda & Konum:** `GothicModalPanel` (`Hareket Kontrolleri`, `Kaydet ve Çık`, `Jenerik`), `Journal` kitap zemini, `Pause Settings` vs `Title Settings` · `scripts/ui/gothic_modal_panel.gd:36-74`, `scripts/ui/journal_ui.gd:36, 46-51`, `scenes/ui/journal.tscn:21-44`, `scripts/ui/session_menu.gd:79-136, 260-290`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/30_modal_stretched_vines_and_ios_toggle.png`, `docs/qa/slop-audit/an3_shots/31_credits_panel_bleed.png`, `docs/qa/slop-audit/an3_shots/32_pause_settings_cut_button.png`
- **Ne görülüyor:**
  1. `GothicModalPanel`, aslen `148 px` genişliğindeki `assets/panels/menu.png` çerçevesini yatayda `380–510 px`'e esnetiyor; üst ve alt kenardaki kırmızı sarmaşıklar ve kemerler **kalın yatay kırmızı şeritlere sünerek** pikselleri tamamen bozuyor. `Jenerik` panelinde (`31_credits_panel_bleed.png`) `menu.png`'nin içine gömülü eski beyaz köşeli buton çerçeveleri iç kutunun arkasından taşıyor!
  2. `Hareket Kontrolleri` modalındaki `Joystick'i yukarı itince zıpla` anahtarı **temasız varsayılan Godot yuvarlak iOS toggle'ı** (`CheckButton`).
  3. `Journal` içindeki `193×128` kitap resmi `540×310`'a **orantısız esnetiliyor (`2.80×` yatay, `2.42×` dikey)**; sekmeler ve duraklatma ayar butonları parşömen mürekkebi dili yerine kapkara `VOID` dikdörtgen kutularla basılıyor; kaydırma çubukları varsayılan pürüzsüz gri Godot `VScrollBar`; duraklatma ayarlarında `Yazı boyutu: Normal` butonu alttan ikiye kesiliyor.
  4. Duraklatma menüsü sağ sayfasındaki yardım metni de (`Sağda zıplama, etkileşim ve saldırı.`) v1.20.6'ya göre bayat.
- **Neden sorun:** Farklı panellerde (Başlık vs Duraklatma vs Günlük vs Modal) 3 ayrı UI dili kullanılıyor, pikseller sünüyor ve varsayılan Godot kontrolleri oyunun dışına atıyor.
- **Önerilen düzeltme:** `GothicModalPanel` için `menu.png` yerine `axis_stretch_horizontal = AXIS_STRETCH_MODE_TILE` destekleyen tekrarlı 9-dilim kenarlı yeni bir çerçeve PNG'si (veya `dialogue_default.png` stilinde köşeli 9-dilim çerçeve) kullan. `torimon_ui.tres` temasına özel pikselli `CheckButton` (kare kutu + kırmızı tik) ve pikselli `VScrollBar` (6 px genişlik, `Palette.STONE` / `Palette.CRIMSON`, `corner_radius = 0`) stilleri ekle. `BookRoot` boyutunu `193×128`'in tam sayı/eşit oranlı katı olan `579×384` (veya `516×342`, oran 1.508) yap. Duraklatma ayarları kaydırma kutusuna `scroll_vertical` için alt `8 px` kenar boşluğu veya 2 sütunlu kompakt yerleşim ver.
- **Güven:** Yüksek

---

### `AN3-017` · P1 · Kat. 4 (Görsel İletişim / Tehlike & Bulmaca Okunabilirliği)
- **Ekran/Oda & Konum:** `ODA 07 · Ağırlık Salonu`, `ODA 13 · Saatler Odası`, `ODA 25 · Ayna Geçidi` ve tüm `BloodThorn` odaları · `scripts/world/blood_thorn.gd:40-44`, `scripts/world/cracked_mirror.gd:44`, `scripts/world/echo_switch.gd:41`, `scenes/rooms/library_clockroom.tscn`, `scenes/rooms/mirrors_reverse.tscn`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/33_clockroom_blank_clocks_and_clipped_1927.png`, `docs/qa/slop-audit/an3_shots/34_weight_room_crystal_as_thorn.png`
- **Ne görülüyor:**
  1. Oyuncunun bilerek ölüp beden bırakacağı ölümcül **"Kan Dikeni"** (`blood_thorn.gd`), herhangi bir diken/kazık görseli yerine `assets/props/crystal.png` sprite'ını kırmızıya boyayarak kullanıyor — üstelik aynı `crystal.png` başka yerlerde ayna (`cracked_mirror.gd`) ve anahtar (`echo_switch.gd`) olarak da karşımıza çıkıyor!
  2. `ODA 13 · Saatler Odası` hedefi `"İki saati ve cep saatini dinle: akrepler sırayla üç, dokuz, altı der."` diyor; oysa iki büyük duvar saatinin kadranları **tamamen boş beyaz daire — hiçbirinde akrep/yelkovan yok!** Aynı odanın sağ kenarında `1927` yazısı ekran dışına taşarak `192` şeklinde kesilmiş.
  3. `ODA 25 · Ayna Geçidi` hedefindeki ölümcül `"kırmızı şeritler"` zeminde sadece ~5 px yüksekliğinde zor seçilen minik kırmızı üçgen çıkıntılar.
- **Neden sorun:** Görseller oyuncuya mekaniği öğretmek yerine çelişiyor; tehlike ile toplanabilir/etkileşilebilir nesne aynı siluete sahip, saat bulmacasının görsel ipucu kadranlarda eksik.
- **Önerilen düzeltme:** `blood_thorn.gd` için belirgin sivri siyah-kırmızı diken/çalı sprite'ı (`blood_thorn.png`, `32×32`, keskin üçgen siluet) üret. `ODA 13` saat kadranlarına hedeflenen saatleri (`3`, `9`, `6`) gösteren pikselli akrep/yelkovan çiz ve sağdaki `1927` etiketini kamera sınırından `32 px` sola çek. `ODA 25` kırmızı şerit tuzaklarına en az `14 px` yükseklikte parlayan kırmızı zemin rünü/ışık sütunu ekle.
- **Güven:** Yüksek

---

### `AN3-018` · P1 · Kat. 3 (Okunabilirlik)
- **Ekran/Oda & Konum:** Günlük → `Harita & Mühürler` ve `İzler` Sekmeleri (`1920×1080`, `2400×1080`, `2048×1536`) · `scripts/ui/journal_map.gd:253-286, 494-510`, `scenes/ui/journal.tscn:45-84, 136-155`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/35_journal_map_inconsistent_fonts.png`, `docs/qa/slop-audit/an3_shots/36_journal_izler_clipped_bottom.png`
- **Ne görülüyor:**
  1. `Harita & Mühürler` sayfasındaki 6 bölge kartı kendi başlık boyutunu birbirinden bağımsız küçülttüğü için aynı sayfada **4 farklı başlık boyutu** oluşuyor (`Uyanış Odası` ~14 px, `Çürüme Bahçesi` ~12 px, `Hafıza Çekirdeği` ~11 px, `Hafıza Kütüphanesi` & `Kara Deney Mahzeni` ~10 px).
  2. Sol üstteki `Kayıt 8/8 Sınav 6/6 Anı 5/5` satırı **8 px** boyutuna ve açık altın (`#8A5914`) rengine düşüyor; sağ üstteki `Oda ◆Yan` sıkışık ve `Odaya dokun: hızlı git` 9–10 px ile telefonda güçlükle okunuyor. Ziyaret edilmemiş bölgelerin `alpha = 0.45` opaklığı dokulu parşömen üstünde çok silik.
  3. Üstteki `Harita & Mühürler` sekme düğmesinin yazısı sol ve sağ kenarlık çizgilerine 0 px payla yapışıyor.
  4. `İzler` sekmesinde sağ sayfadaki `DetailBody` en alttaki satırı (`Üst Raflar: 0/2 ruh` altındaki satırın üst pikselleri görünüyor) dikeyde kesiyor.
- **Neden sorun:** Harita ve günlük oyunun ana yön bulma aracı; küçük/tutarsız tipografi telefonda göz yoruyor ve "otomatik sığdırma yaması" görüntüsü veriyor.
- **Önerilen düzeltme:** `journal_map.gd:500-509` içinde 6 bölge başlığı için tek ortak `name_size` hesapla (tüm kartlar en uzun ada göre aynı `11 px` veya `12 px` boyutu paylaşsın). `Kayıt / Sınav / Anı` satırını en az `11 px` yapıp koyu mürekkep (`#3D1220`) ile çiz; ziyaret edilmemiş bölge opaklığını `0.45` → `0.65`'e çıkar. `Harita & Mühürler` sekme metnini `Harita` yap veya `custom_minimum_size.x = 138` ver. `journal.tscn:142` içindeki sağ sayfa `Scroll` alt kenarını `-10.0` ve `DetailBody` satır aralığını `2` yap.
- **Güven:** Yüksek

---

### `AN3-019` · P1 · Kat. 3 (Okunabilirlik / Ekran Doluluğu)
- **Ekran/Oda & Konum:** Üst HUD + Bölge Başlık Kartı (`ODA 02A`, `ODA 07`, `ODA 08`, `ODA 11`, `ODA 27` ve tüm PC odaları) · `scripts/ui/hud_controller.gd:363-365, 1383-1390`, `scripts/ui/region_title_card.gd:33, 50-67`, `scripts/ui/title_card_style.gd:7-13`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/16_library_asset_zoo.png`, `docs/qa/slop-audit/an3_shots/34_weight_room_crystal_as_thorn.png`
- **Ne görülüyor:**
  1. PC'de sol üstteki `WASD yürü · Z saldır · X atıl · E etkileş · I günlüğü aç` tuş özeti **tüm 47 oda boyunca kalıcı olarak ekranın üstünde duruyor**. Hedef metni 2 satıra sardığında bu ipucu aşağı itilip `RegionTitleCard` (`CARD_Y = 112`) siyah kutusunun üst sınırına çarpıyor (`ODA 07`, `ODA 08`, `ODA 13`, `ODA 25`).
  2. `RegionTitleCard` ekran ortasına `440×74 px` boyutunda neredeyse tamamen opak siyah bir kutu (`Color(0.07, 0.05, 0.09, 0.94)`) indiriyor; bu kutu `ODA 11`'de `Arşivci` etiketini, `ODA 27`'de `Beden: 0` sayacını ikiye bölerek örtüyor ve `ODA 11`'de `Ruhlar 0/2 (0/9)` satırı kutunun sol üst köşesine oturuyor.
  3. Uzun oda başlıklarında (`ODA 02A · İlk Bedenler Mahzeni`, `ODA 11 · Hafıza Kütüphanesi`) başlık kutusu sola genişleyip 3. kalbe neredeyse değiyor (`~6 px` boşluk).
- **Neden sorun:** Ekranın üst yarısı kalıcı metin ve kaba siyah kutuyla boğuluyor; oyunun en güçlü yanı olan gotik oda mimarisi HUD gürültüsünün altında kalıyor.
- **Önerilen düzeltme:** Kalıcı `WASD yürü...` ipucunu yalnız `ODA 01 · Uyanış` odasında (veya oyuncu ilk kez yürüme/etkileşim/günlük yaptıktan sonra 10 sn içinde solarak) göster. `TitleCardStyle` içindeki katı siyah `Backing` kutusu yerine yatay uçlara doğru şeffaflaşan ince gölgeli şerit (`alpha = 0.72` merkez → `0.0` kenar) kullan ve yüksekliğini `48 px`'e indirip `CARD_Y = 122`'ye al; bölge kartı görünürken dünya NPC/sayaç etiketlerini de (kapı etiketleri gibi) geçici gizle.
- **Güven:** Yüksek

---

### `AN3-020` · P1 · Kat. 5 (Juice Eksikliği)
- **Ekran/Oda & Konum:** Engel/Kapı Açılışı, Günlük/Menü Geçişleri, Diyalog Açılış/Kapanış, Kanıt Toplama, Basınç Plakası · `scripts/world/gate_blocker.gd:185-201`, `scripts/ui/journal_ui.gd:136-151, 168-189`, `scripts/ui/hud_controller.gd:425-460, 555-564`, `scripts/world/lore_point.gd:103-162`, `scripts/world/pressure_plate.gd:112-132`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/26_mixed_doors_seal_room.png`, `docs/qa/slop-audit/an3_shots/35_journal_map_inconsistent_fonts.png` (kod doğrulamalı 5 etkileşim hattı)
- **Ne görülüyor (ve kodda doğrulanan davranış):**
  1. **`GateBlocker._apply(true)` (`gate_blocker.gd:185-194`):** Bulmaca çözüldüğünde kilitli kapı **tek karede `visible = false` olarak aniden yok oluyor** — hiçbir kayma/erime animasyonu, toz parçacığı veya mühür kırılma parıltısı yok. Üstelik `_pulse_open()` satır 197'de `if not is_visible_in_tree(): return` kontrolü yaptığı için, kapı zaten gizlendikten sonra çağrıldığında kamera odak darbesi (`focus_pulse`) sessizce iptal oluyor!
  2. **Günlük ve Diyalog geçişleri (`journal_ui.gd:136-151`, `hud_controller.gd:425-564`):** Günlük açılışı/kapanışı, sekme değişimi, duraklatma menüsü ve diyalog kutusu tek karede pat diye belirip kayboluyor; `journal_ui.gd` ve `session_menu.gd` buton tıklamalarında `AudioManager.play_sfx(&"ui_click")` dahi çalmıyor (yalnız `title_screen.gd` çalıyor).
  3. **Kanıt/kayıt etkileşimi (`lore_point.gd:103-162`, `evidence_card.gd:18-40`):** Bir kayda/fotoğrafa dokunulduğunda dünyada sıfır parıltı/parçacık/kâğıt sesi var; yeni not eklendiğinde oyuncu yalnız sağ üst kitapta sessiz beliren 12 px kırmızı noktayı fark ederse anlayabiliyor.
  4. **Basınç plakası (`pressure_plate.gd:119`):** Ağırlık konunca plaka fiziksel olarak çökmüyor, yalnız tek karede pembemsi `modulate` alıyor.
- **Neden sorun:** Bulmaca çözme, kapı açma ve menü kullanma anları "ağırlıksız / kuru" hissettiriyor; oyuncu kapının açıldığını görsel olarak kaçırabiliyor.
- **Önerilen düzeltme:** `gate_blocker.gd` içinde açılışta `0.35 sn` aşağı kayma + `modulate:a -> 0.0` tween + 12 parçacıklı taş tozu (`CPUParticles2D`) ve `focus_pulse`'ı `visible = false` öncesi tetikle. `journal_ui.gd` açılış/kapanışına `0.16 sn` scale (`0.96 -> 1.0`) + alpha tween ve sekme değişiminde `ui_click` / sayfa sesi ekle. `hud_controller.gd` diyalog paneline `0.12 sn` fade + `6 px` yukarı kayma ekle. `pressure_plate.gd` basıldığında `sprite.position.y += 3.0` tween + küçük taş tozu patlaması ekle. `lore_point.gd` yeni kanıt kaydedince sağ üst `JournalBtn` üzerinde `1.18×` kısa nabız + `"Not eklendi"` mikro bildirimi tetikle.
- **Güven:** Yüksek

---

### `AN3-021` · P2 · Kat. 1 (AI-Slop / Başlık Ekranı)
- **Ekran/Oda & Konum:** Başlık Ekranı (`2400×1080`, `1280×720`) · `scripts/ui/title_screen.gd:123-145, 219-233, 374-389, 519-599`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/37_title_screen_flowers_overlap_version.png`
- **Ne görülüyor:** Başlık ekranı, arka plandaki atmosferik gotik piksel art duvarın üstüne düz sharp-cornered `StyleBoxFlat` dikdörtgen butonlar ve düz çerçeveli `YENİ UYANIŞ` kutusu koyuyor. Ayrıca `_Atmos` içinde 9 adet özdeş `red_flower.png` damgası alt kenara tek sıra dizilmiş; en sağdaki çiçek doğrudan **`v1.20.6` sürüm yazısının üstüne biniyor**. Gökyüzünde/pencerede yarı saydam `seal.png` + `halo.png` daireleri kopuk biçimde yüzüyor.
- **Neden sorun:** Oyuncunun gördüğü ilk ekran (vitrin) düz programcı dikdörtgenleri, alt kenarda çakışan çiçek damgası ve havada yüzen jenerik parıltılarla ucuz duruyor.
- **Önerilen düzeltme:** Menü düğmelerini tam çerçeveli ağır kutular yerine yalnız seçili/odaklı düğmede sol tarafında gotik kırmızı elmas (`diamond_selected.png`) + ince alt çizgi (`Palette.CRIMSON`) gösteren sade tipografik listeye dönüştür. `_flowers` dizisini `x` aralığı `0.42..0.86` ile sınırlayıp sağ alttaki `v1.20.6` alanını boş bırak; havada yüzen `SEALS` dairelerini kaldırıp yalnız yükselen piksel zerreleri (`draw_rect(..., Vector2(2, 2))`, `draw_circle` değil) bırak.
- **Güven:** Yüksek

---

### `AN3-022` · P2 · Kat. 1 & 2 (Tipografi Anti-Aliasing & Boş Final/Ölüm Kartları)
- **Ekran/Oda & Konum:** Global Font Ayarı, Lanet Ele Geçirilme Kartı (`PossessionOverlay`) ve Final Kartı (`FinalSequence._title_card`) · `scripts/autoload/ui_theme.gd:50-57`, `scripts/ui/possession_overlay.gd:91-105`, `scripts/story/final_sequence.gd:382-451`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/38_final_ending_card_bare.png`, `docs/qa/slop-audit/an3_shots/39_possession_card_generic.png`
- **Ne görülüyor:**
  1. `ui_theme.gd:54` piksel fontu olan `PixeloidSans.ttf` üzerinde `TextServer.FONT_ANTIALIASING_GRAY` bırakıyor; bu da `canvas_items` ölçeklemesinde keskin piksel harf kenarlarında hafif gri yumuşama/bulanıklık yaratıyor.
  2. `PossessionOverlay` ("LANET SENİ ELE GEÇİRDİ"), bölge keşif kartıyla (`RegionTitleCard`) ve mühür bildirimiyle (`SealBanner`) birebir aynı düz siyah `TitleCardStyle` dikdörtgenini kullanıyor — ölüm anının özgün bir görsel dili yok.
  3. Finaldeki `THE ROOM REMEMBERS / BÖLÜM I SONU` ekranı dümdüz `#000000` zemin üstünde yalnızca iki ortalı etiketten ibaret; hiçbir gotik ayırıcı, mühür amblemi veya atmosferik zerre yok.
- **Neden sorun:** Piksel tutarlılığı font seviyesinde gevşiyor; oyunun en dramatik iki anı (lanet ölümü ve final kapanışı) sıradan sistem uyarısı gibi görünüyor.
- **Önerilen düzeltme:** `ui_theme.gd:54` içinde `ff.antialiasing = TextServer.FONT_ANTIALIASING_NONE` test edip piksel tam katı boyutlarda (`12 / 16 / 24 / 32`) kilitle. `PossessionOverlay` kartına çatlak kırmızı gotik çerçeve + arka planda sönen damar vinyeti ekle. `FinalSequence._title_card` içine başlık ile `BÖLÜM I SONU` arasına `180×2 px` `Palette.CRIMSON` çizgi, ortasına küçük kırmızı mühür elması ve yavaşça yükselen 16 adet `2×2` kor parçacığı ekle.
- **Güven:** Orta-Yüksek

---

### `AN3-023` · P2 · Kat. 2 & 3 (Hizalama & Çift Etiket Tekrarı)
- **Ekran/Oda & Konum:** Diyalog Paneli iç düzeni + Keşif sırası etkileşim etiketleri (`ODA 01`, `04`, `05`, `06`, `07`, `08`, `13`, `16`, `25`, `36`) · `scenes/ui/hud.tscn:242-312`, `scripts/ui/hud_controller.gd:84, 463-481, 1485-1496`, `scripts/world/interact_glow.gd:189-207`
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/07_dialogue_overlaps_hearts_1280x720.png`, `docs/qa/slop-audit/an3_shots/23_touch_style_clash_1280x720.png` (ek: `26_mixed_doors_seal_room.png`, `33_clockroom_blank_clocks_and_clipped_1927.png`)
- **Ne görülüyor:**
  1. Kısa diyaloglarda 165 px yüksekliğindeki panelin alt yarısında ~80 px boş karanlık alan kalıyor; `Continue` oku (`offset_top = 58`) sağ alt köşe yerine kutunun ortasında havada zıplıyor ve portre madalyonu (`MEDALLION_POS = Vector2(22, 52)`) dikeyde üst tarafa yaslı kalıyor.
  2. Keşifte oyuncu bir nesneye yaklaştığında **aynı anda iki ayrı yerde etiket çıkıyor**: nesnenin üstünde (çoğunlukla doğrudan Noroi'nin yüzü/göğsü üstünde!) `InteractNameLabel` ve ekranın alt ortasında `E · ...` veya `TargetChip`. Üstelik bazı nesnelerde iki etiket birbiriyle çelişiyor (`ODA 04`'te üstte `İncele`, altta `E · Mührü incele`; `ODA 13`'te üstte `İncele`, altta `E · Saati incele`).
- **Neden sorun:** Ekran gereksiz yere aynı yazıyla iki kez kirleniyor, Noroi'nin sprite'ı sık sık dünya etiketinin altında kalıyor ve tutarsız metinler (`İncele` vs `Saati incele`) dağınık görünüyor.
- **Önerilen düzeltme:** `scenes/ui/hud.tscn` içinde `Dialogue/Continue` düğümünü sağ alt köşeye (`anchors_preset = 3`, `offset_left = -38, offset_top = -34, offset_right = -20, offset_bottom = -16`) sabitle ve portre madalyonunu `dialogue_panel.size.y * 0.5 - 34.0` ile dikey ortala. Tek hedef varken `InteractNameLabel`'ı ya tamamen kaldırıp yalnız alt `E · <Ad>` / `TargetChip`'i kullan, ya da en azından ikisinin aynı kaynaktan (`_target_label`) beslenip Noroi'nin başının en az `16 px` üstüne yerleşmesini sağla.
- **Güven:** Yüksek

---

### `AN3-024` · P2 · Kat. 2 (Artık/Kusurlu Asset Sheet'leri & Final Monitör Etiket Taşması)
- **Ekran/Oda & Konum:** `assets/characters/shilda_keeper_sheet_104x128.png`, `assets/characters/noroi_sheet.png`, `scripts/story/final_sequence.gd:295-307` (`_domain_screens`)
- **Kanıt Görseli:** `docs/qa/slop-audit/an3_shots/40_final_domain_screens_bezel_overlap.png`
- **Ne görülüyor:**
  1. Finaldeki `BÖLGE 01–04` gotik CRT monitörleri (`assets/trr_refresh/screens/domain_01..04.png`) oyunun en iyi piksel art parçalarından biri olmasına rağmen, üstlerine konulan `BÖLGE 01`–`BÖLGE 04` etiketleri (`position = Vector2(16, 78)`) doğrudan monitörlerin **alt piksel çerçeve pervazının (bezel) üstüne biniyor**.
  2. Depoda hâlâ kullanılmayan ama çelişkili/kusurlu iki karakter sheet'i taşınıyor: `shilda_keeper_sheet_104x128.png` (beyaz saçlı, piksel art değil yumuşak AI/Gaussian dumanlı, 1. satır her karenin sağında kopuk mızrak ucu pikselleri var) ve `noroi_sheet.png` (sağ alt 2 karede orantısız çubuk-kol anatomisi). Aktif `.tres` dosyaları `keeper_sheet.png` ve `noroi_motion/*` kullandığı için oyunda şimdilik görünmüyorlar ama yanlışlıkla bağlanma ve paket şişirme riski taşıyorlar.
- **Neden sorun:** Final ekranındaki en iyi piksel varlıklardan birinin çerçevesi etiketle bozuluyor; repodaki artık kusurlu sheet'ler APK/PC paket boyutunu şişiriyor ve gelecekteki sanat değişikliklerinde yanlış kaynak riski oluşturuyor.
- **Önerilen düzeltme:** `final_sequence.gd:303` içinde `label.position = Vector2(16, 62)` (ekran camı iç alt kenarı) veya monitörleri `VBoxContainer` içine alıp `BÖLGE 0X` etiketini monitör çerçevesinin `4 px` altına yerleştir. Kullanılmayan `shilda_keeper_sheet_104x128.png` ve `noroi_sheet.png` (referans kontrolü sonrası) dosyalarını arşivle/temizle.
- **Güven:** Yüksek
