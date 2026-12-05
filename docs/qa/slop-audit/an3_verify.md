# V3 · AN3 UI/Görsel Raporu Doğrulaması

- **Doğrulanan:** `docs/qa/slop-audit/an3_ui.md` (24 bulgu: 6 P0 · 14 P1 · 4 P2)
- **Yöntem:** Kod okuma (satır/geometri hesabı) + `an3_shots/` görselleri + asset boyut kontrolü. Godot çalıştırılmadı; ek görsel üretilmedi (`v3_shots/` yok).
- **Taban sürüm:** `HEAD f5bf517` (v1.20.6). **Dikkat:** doğrulama sırasında çalışma ağacında 29 kod/sahne dosyasında **commit'lenmemiş eşzamanlı düzeltmeler** vardı (başka bir ajan AN3 düzeltmelerini uyguluyor). Kararlar AN3'ün gördüğü `HEAD` üzerinden verildi; çalışma ağacının (WT) durumu ayrı sütunda not edildi.
- **Karar ölçeği:** GERÇEK = iddia ve kök neden doğru · KISMEN = sorun var ama abartılı / alt iddialardan biri yanlış / kök neden hatalı · YANLIŞ ALARM = sorun yok.

## Özet tablo

| ID | AN3 | Karar | Düzeltilmiş | Gerekçe (kısa) | WT durumu |
|---|---|---|---|---|---|
| AN3-001 | P0 | GERÇEK | **P1** | Seçenek butonları temasız Godot gri kutusu; okunur ama stil dışı, oyun akışını kesmiyor | Düzeltiliyor (`_choice_style`, bkz. V3-001) |
| AN3-002 | P0 | KISMEN | **P1** | Ayar butonları var ama 160 px kaydırmanın altında; dokunmatik metin v1.20.6'ya göre bayat (gerçek) | Düzeltiliyor (metin sona alındı, yeni metin) |
| AN3-003 | P0 | GERÇEK | **P0** | Sunak etiketi + glow isim etiketi 2 px arayla üst üste ("YarYankı Sunağıaydet"); 35A'da sunak/sınav etiketleri çakışıyor. AN3'ün "halo 32 px" kök nedeni yanlış: halo 64 px | Kısmen (glow etiketi altar/trial'da kapatıldı, trial etiketi -54'e indi) |
| AN3-004 | P0 | KISMEN | **P1** | Kapı etiketi CanvasModulate ile kararıyor ama ekranda okunur; "neredeyse görünmez" abartı. Önerilen UNSHADED çözümü doğrulanmamış | Açık (bkz. V3-003) |
| AN3-005 | P0 | GERÇEK | **P2** | 1280×720'de diyalog köşe süsü 2-3. kalbi örtüyor; diyalogda oyun durduğu için can takibi etkilenmiyor | Düzeltildi (diyalogda Hearts gizleniyor) |
| AN3-006 | P0 | GERÇEK | **P1** | Seçici 192 px'te "Sayfa: 2 Aralık 19…" kesiliyor; aynı karede dünya etiketi tam metni gösteriyor. "İncele / konuş" yedek etiketi doğru | Düzeltildi (±150 px + anlamlı yedekler) |
| AN3-007 | P1 | KISMEN | **P2** | Final X aktörü yüzsüz vektör siluet (doğru); portre ile hale benzerliği bilinçli anlatı bağı olabilir, tasarımcıya sorulmalı | — |
| AN3-008 | P1 | KISMEN | **P1** | "???" portre neredeyse siyah disk (P1); Noroi yama dikişleri gerçek ama oyunda madalyon küçük (P2). Shilda portresi şu an yeniden çiziliyor (`shilda_v2/` izlenmiyor) | Kısmen (unknown tint açıldı) |
| AN3-009 | P1 | GERÇEK | **P2** | `halo.png` AN3'ün saydığından da yaygın (14+ script); stil tekrarı, işlev bozmuyor | — |
| AN3-010 | P1 | KISMEN | **P1** | SealIndicator çapasız (x=600) ve fısıltı etiketi RoomHeader ile çakışıyor: gerçek. "8× ölçek / 32×32" yanlış: 240/64 ≈ 3.75× | Düzeltildi (seal sağ üste çapalı, fısıltı y=44) |
| AN3-011 | P1 | GERÇEK | **P1** | `curse_cloud` 34 düz `draw_circle` diski = debug küresi görüntüsü; `curse_barrier` 7 adet 2 px `draw_line` | Açık |
| AN3-012 | P1 | GERÇEK | **P1** | 01A/15A/20A/35A aynı prop şablonu (Record@140 → Thorn@180/200 → CorpsePlate@260/280 …) sahne dosyalarında birebir | Açık |
| AN3-013 | P1 | GERÇEK | **P1** | HEAD'de `OCCLUDED_ALPHA=0.32`, TargetChip `corner_radius=10` + `#F2BF66` çerçeve, `gothic_ring` AA vektör halka; piksel joystick ile karışık dil | Kısmen (0.45, r=4, ince altın çerçeve) |
| AN3-014 | P1 | KISMEN | **P2** | `door_closed.png` mezar taşı vs gotik kapı ve vektör `memory_seal_point` doğru; prop ölçek iddiaları kodla doğrulanamadı (sahnelerde `scale` yok, yalnız parallax `scroll_scale`) | Açık |
| AN3-015 | P1 | GERÇEK | **P2** | HEAD'de `SEQUENCE_TINTS` neon, `_soul_label` `Color(0.7,0.85,1.0)`; bulmaca ayrımı için renk gerekli, ciddiyet düşük | Düzeltildi (desatüre tintler, PALE_LILAC) |
| AN3-016 | P1 | KISMEN | **P2** | HEAD'de modal NinePatch STRETCH (TILE yoktu) ve journal 193×128 → 540×310 orantısız (2.80×/2.42×): gerçek. CheckButton varsayılan: gerçek. Jenerik'teki "beyaz kutular" menu.png değil, arkadaki başlık menüsü (Y/D/A/J/Ç) | Kısmen (TILE eklendi, pause yardım metni yenilendi) |
| AN3-017 | P1 | KISMEN | **P1** | Kan Dikeni = kırmızıya boyanmış `crystal.png` (ayna/anahtar/sunakla aynı siluet): gerçek, P1. Saat kadranı boş: gerçek ama bilgi diyalogla veriliyor (P2). "1927 kesilmiş" kamera kadrajı, hata değil | Kısmen (`blood_thorn.gd` değişiyor) |
| AN3-018 | P1 | KISMEN | **P2** | HEAD'de bölge başlıkları bağımsız küçülüyor ve ziyaret edilmeyen alpha 0.45: gerçek. 8 px / 0 px pay iddiaları ölçülmedi | Düzeltildi (ortak `uniform_name_size`, 0.62, line_sep 2) |
| AN3-019 | P1 | KISMEN | **P2** | PC'de kalıcı WASD ipucu ve %94 opak bölge kartı doğru; kart geçici (~2-3 sn), mobilde ipucu zaten gizli | Açık |
| AN3-020 | P1 | KISMEN | **P2** | Kapı tek karede kayboluyor (HEAD): gerçek. **Yanlış:** `_pulse_open()` `_apply`'dan ÖNCE çağrılıyor (iptal yok); plaka yalnız modulate değil (`add_trauma(0.14)` + `plate_press` sfx var); `session_menu` `ui_click` çalıyor (yalnız ses adımında) | Kısmen (kapı ghost fade + 12 parçacık) |
| AN3-021 | P2 | KISMEN | **P2** | Düz StyleBoxFlat butonlar doğru; çiçek sürüm yazısının **üstüne binmiyor**, bitişik | Düzeltildi (çiçek aralığı 0.42..0.82) |
| AN3-022 | P2 | KISMEN | **P2** | `FONT_ANTIALIASING_GRAY` var (ui_theme.gd:54) ama `canvas_items/expand` + kesirli ölçekte NONE daha kötü kırpılma yapabilir: test şart | Açık |
| AN3-023 | P2 | GERÇEK | **P2** | HEAD'de `Continue` sağ-üst çapalı `offset_top=58` (ortada); çift etiket ("İncele" + "E · Saati incele") doğru | Düzeltildi (sağ-alt çapa) |
| AN3-024 | P2 | GERÇEK | **P2** | HEAD'de etiket `(16,78)` pervaz üstünde; iki sheet ana ağaçta referanssız (yalnız worktree/out kopyaları) | Kısmen (16,62 + "BOYUT") |

**Sayım:** GERÇEK **11** · KISMEN **13** · YANLIŞ ALARM **0** (tam yanlış alarm yok; ama 7 alt iddia yanlış, bkz. §Yanlış alt iddialar).
**Onaylı P0:** yalnız **AN3-003**. Diğer 5 P0 → P1 (4) / P2 (1).

---

## Detaylar · P0'lar

### AN3-001 · GERÇEK · P0 → P1
- **Kanıt:** `themes/torimon_ui.tres` yalnız font/boyut tanımlıyor; Button stylebox yok. `hud_controller.gd:496-547` `_on_choices_shown` düz `Button.new()` (min h 40, sola hizalı), stylebox override yok. `_refresh_choice_highlight` yalnız "> " öneki + seçili olmayana `modulate 0.75`.
- **Neden P1:** Ekranda (shot 01) butonlar okunur ve çalışır; sorun stil kopukluğu, akış kırılmıyor.
- **Düzeltme:** `_on_choices_shown` içinde her butona `GothicModalPanel.style_button(b, UiTheme.HINT)`, ardından `b.focus_mode = Control.FOCUS_NONE` (style_button FOCUS_ALL yapıyor, dokunmatikte odak halkası istemeyiz). Seçili satır için modulate karartma yerine style_button'ın `pressed` kutusu (DARK_RED + CRIMSON) `normal` olarak atansın.

### AN3-002 · KISMEN · P0 → P1
- **Kanıt:** `title_screen.gd:279-322` `_build_settings_page`: 230×160 `TouchSettingsScroll` içine önce `menu.how_to_play_text()` etiketi, sonra ayar butonları ekleniyor. Butonlar **var**, kaydırma çubuğu görünüyor; ilk görünümde yalnız metin kalıyor. `session_menu.gd:183-187` dokunmatik metni ("Sağda zıplama, etkileşim, saldırı, atılma ve yankı") v1.20.6 kontrolleriyle çelişiyor: `_update_control_visibility` yalnız Kılıç + Zıpla gösteriyor, atılma = sağ yarıda kaydırma, etkileşim = nesneye dokunma.
- **Neden KISMEN:** "Ayar butonları yok / erişilemez" iddiası yanlış; keşfedilebilirlik ve bayat metin gerçek.
- **Düzeltme:** Ayar butonlarını üste, nasıl-oynanır metnini en alta (veya ayrı "Kontroller" sayfasına) al. Dokunmatik metin: "Solda hareket. Sağda Kılıç (basılı tut: Ruh Kesimi) ve Zıpla. Sağ yarıda kaydır: atıl. Nesneye dokun: etkileş. Diyalogda herhangi bir yere dokun." (WT bu yönde ilerliyor.)

### AN3-003 · GERÇEK · P0 (onaylı)
- **Kök neden (hesaplanan):** `echo_altar.gd:44-61` sprite `(0,-24)`, `halo.png` **64×64** (AN3 32 dedi; yanlış). `interact_glow.gd` etiket üstü = `anchor.y - tex_h*scale/2` = −24 − 32 = −56, `label_gap 20` → glow isim etiketi **y = −76**. Sunağın kendi `_label`'ı **y = −78**. İkisi de yatayda ortalı, 2 px arayla üst üste → sunak hedefken "YarYankı Sunağıaydet" (core.tscn, EchoAltar @ (210,288)).
- **İkinci çakışma:** `core_last_record.tscn` LastEcho (x=430) ile EchoTrial (x=565) arası 135 px; iki etiket de `y−78`, kutular 160 / 180 px. "Yankı Sunağı · E: kaydet" 160 px kutuya sığmayıp taşıyor → sınav etiketine giriyor. Ekran görüntüsüyle uyumlu.
- **Labirent:** "Kırılmayan Ayna" kapı etiketi ile "Shilda" etiketi yalnız bitişik; harf harf çakışma yok (KISMEN).
- **Düzeltme:** (1) `interact_glow.gd:~187` ebeveynin kendi etiketi varsa (`echo_altar` / `echo_trial` grubu veya `_label` özelliği) isim etiketi oluşturma (WT yaptı). (2) 35A için sabit dünya etiketlerinde dikey kademe: `echo_trial.gd:118` `_label.position.y` −54 veya −96 (WT −54), ya da aktif olmayan sunak/sınav etiketini oyuncu 120 px'ten uzaktayken gizle. (3) `echo_altar.gd` `_label` genişliğini metne göre `size.x = maxf(160, font.get_string_size(...).x + 8)` yap ki taşma olmasın.
- **Doğrulama önerisi:** Düzeltme sonrası core + core_last_record'da sunak hedefliyken kare yakalanmalı (WT değişikliği henüz ekranla doğrulanmadı).

### AN3-004 · KISMEN · P0 → P1
- **Kanıt:** `built_room.gd:46-56` karanlık odalarda `CanvasModulate(dark_color)` + PointLight2D. `room_transition.gd:72-86` DoorLabel (font 14, siyah gölge, z 4) aynı canvas katmanında → kararıyor. Ekranda soluk gri ama **okunur**.
- **Neden KISMEN:** Kök neden doğru, şiddet abartılı. AN3'ün `LIGHT_MODE_UNSHADED` önerisi Godot 4'te CanvasModulate'ten kaçışı garanti etmiyor (unshaded ışıkları yok sayar; CanvasModulate ayrı bir çarpan). Bu doğrulanmadan uygulanmamalı.
- **Düzeltme (garantili iki yol):** (a) Kapı/sunak dünya etiketlerini ayrı bir `CanvasLayer` (`follow_viewport_enabled = true`, layer 1) altına taşı; ya da (b) `room_transition.gd` içinde etiket oluşturulurken odanın `dark_color`'ını okuyup `label.self_modulate = Color(1/r, 1/g, 1/b)` (clamp ≤ 4) ile telafi et. Renk dili aynı kalsın: `Palette.IVORY` + VOID gölge.

### AN3-005 · GERÇEK · P0 → P2
- **Kanıt:** shot 07 (1280×720): diyalog NinePatch köşe süsü (Dialogue offset −270..270, y 24..189) Hearts (12,10..140,42) üstüne biniyor. `_set_header_hidden_for_dialogue` RoomHeader'ı gizliyor, Hearts'ı gizlemiyordu.
- **Neden P2:** Diyalogda oyun duruyor; can takibi gerekmiyor. Kozmetik.
- **Düzeltme:** `_set_header_hidden_for_dialogue` içinde `hearts_row.visible = not hidden` (WT yaptı).

### AN3-006 · GERÇEK · P0 → P1
- **Kanıt:** `hud_controller.gd:1405-1417` `_chooser` VBox ±96 (192 px) sabit; `_make_chooser_row` Label `clip_text` + `OVERRUN_TRIM_ELLIPSIS` → "Sayfa: 2 Aralık 19…". Aynı karede dünya etiketi tam "Sayfa: 2 Aralık 1927" gösteriyor, bilgi kaybı yok. `_friendly_target` yedeği "İncele / konuş" (1711) doğru.
- **Neden P1:** Yanlış seçime yol açmıyor; ama birden çok hedefte ayırt edicilik düşüyor.
- **Düzeltme:** `_chooser` ±150 (WT yaptı) veya içerik genişliğine göre; `_friendly_target` yedeğini düğüm adına göre fiil ("Plakaya bas", "Kaydı dinle", "Sayfayı oku"…) üret (WT yaptı). Seçili satır kutusu `corner_radius 3` yerine 0 + `Palette.CRIMSON` kenar, house style'a yakın.

---

## Detaylar · P1'ler

### AN3-007 · KISMEN · P1 → P2
- `final_x_actor.gd:19-37` `_draw`: hale katmanları `draw_circle`, palto poligonu, rim polyline, omuz rect, baş dairesi; yüz yok. Vektör siluet iddiası doğru.
- `portrait_x.png` (256×256) uzun saçlı, Shilda'ya benzer dikenli haleli, beyaz parlayan gözlü figür. Paylaşılan hale bilinçli anlatı bağı olabilir. **Tasarımcı kararı** gerekli; X'in cinsiyeti/kimliği hakkında varsayım yapılmamalı.
- **Düzeltme:** Final sahnesinde vektör siluet yerine `portrait_x.png` ile aynı dili taşıyan piksel sprite (en az idle 2 kare); bağ bilinçliyse hale formu korunur.

### AN3-008 · KISMEN · P1
- "???" portre: `portrait_medallion.gd:71` `shilda_unknown` tint `(0.55,0.5,0.7)` + vignette 0.5 → shot 01'de neredeyse siyah disk. **P1, gerçek.** (WT tint'i 0.76/0.72/0.86'ya açtı.)
- Noroi "sad" yama dikişleri: büyütülmüş kırpımda sağ kaş üstü ve sol gözde dikdörtgen yapıştırma kenarı var; oyunda madalyon küçük → **P2**.
- Madalyon `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` (31) + AA `draw_arc` halkalar (50-51): piksel diline aykırı ama portreler zaten yüksek çözünürlüklü; NEAREST'e çekmek kırpılmaya yol açabilir.
- **Uyarı:** `assets/portraits/portrait_shilda.png` WT'de değişmiş, `assets/portraits/shilda_v2/` izlenmiyor. Shilda portre yorumları yeniden çizimle geçersizleşebilir.

### AN3-009 · GERÇEK · P1 → P2
- `halo.png` kullanımı: curse_vfx, title_screen:545, ability_pickup:8, clarity_spark, cracked_mirror:55, dial_puzzle:54, echo_altar:50, echo_trial:115, interact_glow:137, memory_hazard, memory_shade_shielded, soul_enemy, soul_projectile, soul_spark. AN3'ün listesinden geniş.
- **Düzeltme:** En az iki ayrı doku: "etkileşim parıltısı" (interact_glow, altar, trial) ve "lanet/ruh" (soul_*, memory_*, curse_vfx). Yeni asset gerektirir; P2.

### AN3-010 · KISMEN · P1
- `curse_vfx.tscn`: SealIndicator çapasız, `offset_left 600, top 64` → farklı en-boy oranında kayıyor (gerçek). `curse_vfx.gd:84-88` fısıltı etiketi CENTER_TOP y 8..36, RoomHeader y 6..38 ile çakışıyor (gerçek). Halo TextureRect 240 px / 64 px doku ≈ **3.75×**, AN3'ün "8× / 32×32" iddiası yanlış. NEAREST + 3.75× kesirli ölçek yine de merdivenli görünüyor (shot 17).
- **Düzeltme:** Seal `PRESET_TOP_RIGHT` + sabit offset (WT yaptı); fısıltı `offset_top = 44` (WT yaptı). Halo ya tamamen kaldırılsın (WT `visible=false`, bkz. V3-004) ya da tam sayı ölçek (192 veya 256 px).

### AN3-011 · GERÇEK · P1
- `curse_cloud.gd:64-77` her puff için `draw_circle(pos, r, Color(0.72,0.08,0.16,a))`; shot 18'de net kenarlı disk yığını = debug çarpışma küresi görünümü. `curse_barrier.gd:41-46` 7 × `draw_line(..., 2.0)` (shot 19: ince kırmızı çubuklar).
- **Düzeltme:** curse_cloud: `draw_circle` yerine `halo.png`/yumuşak sis dokusunu `draw_texture_rect` ile `Palette.DARK_RED` → `Palette.CRIMSON` tonunda, `TEXTURE_FILTER_NEAREST`, alpha ≤ 0.22; disk kenarı kaybolur. Asset gelene kadar en ucuz çözüm puff başına 2-3 eşmerkezli düşük alpha daire (dış 0.06, iç 0.18) ile yumuşak kenar. curse_barrier: çizgiler `Palette.CRIMSON`, kalınlık 3 px tam piksel, üstte/altta 8×8 koyu taş ankraj rect'i (`Palette.DEEP_STONE`).

### AN3-012 · GERÇEK · P1
- HEAD sahne dosyaları: `awakening_s_room`, `library_archive_vault`, `experiment_twin_lab`, `core_last_record` → Record@(140,288), Thorn@(180|200,290), CorpsePlate@(260|280,278), … sıralama birebir. 01A'nın "S.'nin Odası" kimliği prop düzeninde yok.
- **Düzeltme:** En az 01A ve 35A için özgün düzen (01A: yazı masası/takvim prop'ları mevcut library varlıklarından; 35A: sunak/sınav ayrımı zaten var, şablon prop'ları kaydır). Arka plan tekrarları (01 vs 02A) içerik işi; P1 kalır çünkü keşif ödülünü doğrudan zayıflatıyor.

### AN3-013 · GERÇEK · P1
- HEAD: `hud_controller.gd:105 OCCLUDED_ALPHA := 0.32`; TargetChip `corner_radius 10`, border `Color(0.95,0.75,0.4)`, width 2 (≈ #F2BF66). `hud_touch_button.gd:61-83` `gothic_ring` → AA `draw_arc(..., true)` + vektör çift ok; joystick ve attack piksel PNG. Stil karışımı gerçek.
- **Düzeltme:** `OCCLUDED_ALPHA` 0.45-0.55 (WT 0.45); TargetChip r 0-4 + 1 px `Palette.GOLD_DIM` (WT r=4, ince altın). `gothic_ring` çiziminde `antialiased=false` ve tam piksel yarıçap (`floor`), jump ok'u `draw_polyline` 4 px yerine `jump.png` piksel ikon (yoksa `attack.png` ile aynı halka çerçevesinden türet). Kapıları sağ-alt başparmak bölgesinden taşıma önerisi oda tasarımını bozar; yalnız fade yeterli.

### AN3-014 · KISMEN · P1 → P2
- Doğru: `gate_blocker.gd:36` `door_closed.png` (64×96 yuvarlak taş) ile `GothicDoorArt` aynı odada; `memory_seal_point.gd:52-75` vektör çizim; `lore_point.gd` sarı `memory_frame.png`.
- Doğrulanamayan: "ODA 12'de 3-4× dev prop, ODA 16'da diz boyu kitaplık". İlgili `.tscn`'lerde prop `scale` yok (yalnız parallax `scroll_scale`); fark asset'lerin kendi piksel yoğunluğundan geliyor olabilir. Ekran kanıtı tek başına yeterli değil.
- **Düzeltme:** GateBlocker için `GothicDoorArt` dokusundan "kapalı" varyant; memory_seal_point için piksel sprite. Ölçek tutarlılığı asset bazında ölçülmeli (texel/dünya-piksel tablosu) ve sonra karar verilmeli.

### AN3-015 · GERÇEK · P1 → P2
- HEAD `palette.gd:21-29` SEQUENCE_TINTS neon (1.0,0.82,0.35 / 0.3,0.45,1.0 / 0.5,1.0,0.55 / 0.6,1.0,1.0 …); `hud_controller.gd:1423` `_soul_label` `Color(0.7,0.85,1.0)`.
- **Neden P2:** Renkler bulmaca ayrımı taşıyor; desatüre edilirken ayrım kaybolmamalı.
- **Düzeltme:** Desatüre tintler (WT yaptı) + her adımda şekil ipucu (Romen rakamı etiketi `UiTheme.apply_outlined(…, HINT, …, Palette.IVORY)`), renk körlüğü için. `_soul_label` → `Palette.PALE_LILAC` (WT yaptı).

### AN3-016 · KISMEN · P1 → P2
- HEAD `gothic_modal_panel.gd`: NinePatch'te `axis_stretch` tanımı yok → varsayılan STRETCH; kenar süsleri esniyor (gerçek). `menu.png` 320×180 tuval, görünen çerçeve ~148 px; AN3'ün "148 px" ölçümü görünen çerçeve için doğru, tuval için değil.
- `session_menu.gd:278` `CheckButton.new()` varsayılan toggle (gerçek, shot 30).
- `journal_ui.gd:36` `JOURNAL_ATLAS Rect2(63,2,193,128)` → BookRoot 540×310, `STRETCH_SCALE` → 2.80×/2.42× orantısız (gerçek).
- **Yanlış:** Jenerik panelindeki "Y / D / A / J / Ç" beyaz kutular `menu.png`'nin içindeki gömülü slotlar değil; dim katmanın arkasından görünen **başlık menüsü butonları** (Yeni/Devam/Ayarlar/Jenerik/Çık). Ancak `menu.png` gerçekten 5 gömülü buton slotu içeriyor; TILE'a geçince bu slotlar orta yamada tekrarlanabilir. Kontrol edilmeli.
- HEAD pause yardım metni ("Sağda zıplama, etkileşim ve saldırı.") bayat (gerçek; WT yeniledi).
- **Düzeltme:** `GothicModalPanel` için `MENU_REGION`'ı slotsuz bir alt bölgeye daralt, sonra TILE. CheckButton yerine `GothicModalPanel.style_button` ile "Açık / Kapalı" metin toggle'ı (tema genelinde CheckButton stili yazmaktan ucuz ve tutarlı). Journal: BookRoot 579×384 (3×) veya 386×256 (2×), tam sayı ölçek. Başlık menüsünü modal açıkken `visible=false` yap.

### AN3-017 · KISMEN · P1
- `blood_thorn.gd:41` `crystal.png` + `modulate(1.0,0.25,0.32)`, scale (0.55,0.7). Aynı doku `cracked_mirror.gd:44`, `echo_switch.gd:41`, `echo_altar.gd:57` → ölümcül tehlike ile etkileşim nesnesi aynı siluet. **P1, gerçek.**
- `clock_1927.png` kadranı boş (akrep yok): gerçek, ama hedef bilgi `evidence_body`/diyalogla veriliyor → P2.
- "1927 sağda kesilmiş": dial_puzzle HEAD'de x=640/840/1040 (oda 1280 px); kesilme kamera kadrajı, oyuncu ilerleyince tam görünüyor. Hata değil.
- "~5 px kırmızı şerit" (ODA 25) ekranla doğrulanmadı.
- **Düzeltme:** Dikene ayrı siluet: `blood_thorn.gd` `_draw` ile 3-4 sivri piksel üçgen (`draw_colored_polygon`, `Palette.DARK_RED` gövde + `Palette.CRIMSON` uç, tam piksel köşeler) veya yeni 32×32 sprite. Saat sprite'ına kadran üstü 1 px akrep çizgisi (`draw_line` antialiased=false) hedef saate göre.

### AN3-018 · KISMEN · P1 → P2
- HEAD `journal_map.gd`: `uniform_name_size` yok → her kart kendi başlığını küçültüyor (gerçek); ziyaret edilmeyen `tone 0.45` (gerçek). 8 px sayaç, 0 px sekme payı, DetailBody kesilmesi ölçülmedi (shot 36 sınırda).
- **Düzeltme:** Ortak başlık boyu (WT yaptı), unvisited 0.62 (WT yaptı), `journal.tscn` Scroll `offset_bottom -8`, `line_separation 2` (WT yaptı). Sayaç satırı min `UiTheme.HINT` (14) ve `INK` rengi.

### AN3-019 · KISMEN · P1 → P2
- `hud_controller.gd:363-366` WASD ipucu yalnız masaüstünde ve kalıcı (gerçek; mobilde gizli). `title_card_style.gd:9` backing `Color(0.07,0.05,0.09,0.94)`; `region_title_card.gd:33 CARD_Y 112`. Kart geçici (giriş tween'i ~2.2 sn), dünya etiketlerini kısa süre örtüyor.
- **Düzeltme:** WASD ipucunu ilk 3 odada veya oyuncu her eylemi bir kez yapana kadar göster, sonra `hint_label` boşalt. Backing alpha 0.94 → 0.78 ve yatay kenarlarda solan iki ek `ColorRect` (house style'daki VOID). CARD_Y 112 korunabilir; hedef metni 2 satıra sardığında `CARD_Y = objective_bottom + 8` dinamik.

### AN3-020 · KISMEN · P1 → P2
- Gerçek (HEAD): `gate_blocker._apply(true)` tek karede `visible=false`, animasyon yok. `journal_ui.gd` açılış/kapanış/sekme tween'i ve `ui_click` yok. Diyalog paneli tween'siz (`hud_controller.gd:425-460`).
- **Yanlış alt iddialar:** (1) `_pulse_open()` çağrıları (104/116/126) `_apply`'dan **önce**; kapı hâlâ görünürken çalışıyor, focus_pulse iptal olmuyor. (2) `pressure_plate.gd:119-126` `add_trauma(0.14)` + `plate_press` sfx var; "yalnız modulate" yanlış (çökme animasyonu yok, o kısım doğru). (3) `session_menu.gd:525` `ui_click` çalıyor (yalnız ses adımında; diğer butonlarda yok).
- **Düzeltme:** Kapı açılışında 0.28 sn ghost fade + 12 parçacık (WT yaptı; parçacık rengi `Palette.PALE_LILAC` olmalı). Journal'a 0.12 sn alpha tween + sekme `ui_click`. Plaka: `sprite.position.y += 2` tween (tam piksel).

## Detaylar · P2'ler (hızlı)

- **AN3-021 · KISMEN:** Butonlar düz StyleBoxFlat (gerçek). Shot 37'de en sağ çiçek `v1.20.6`'ya **bitişik**, üstüne binmiyor. Düzeltme: çiçek x ≤ 0.82 (WT yaptı). SEALS dairelerini kaldırma önerisi zevk meselesi; atmosfer öğesi olarak kalabilir.
- **AN3-022 · KISMEN:** `ui_theme.gd:54` `FONT_ANTIALIASING_GRAY` (gerçek). Ancak `canvas_items/expand` ve 1280×720 dışı kesirli ölçeklerde NONE, harf kalınlığını eşitsiz yapabilir; 1280×720 / 1920×1080 / 2400×1080'de A/B kare yakalanmadan değiştirilmemeli. Possession kartı = TitleCardStyle tekrarı (gerçek). Final kartı "çıplak" ekranla doğrulanmadı.
- **AN3-023 · GERÇEK:** HEAD `hud.tscn` Continue `anchors_preset 1`, `offset_top 58` → kutu ortasında (gerçek; WT sağ-alta çapaladı). Çift etiket (dünya "İncele" + alt "E · Saati incele") gerçek; WT altar/trial için glow etiketini kapattı, genel çözüm yok.
- **AN3-024 · GERÇEK:** HEAD `final_sequence.gd:303` `label.position (16,78)` pervaz üstünde (WT 16,62 + "BOYUT"). `shilda_keeper_sheet_104x128.png` ve `noroi_sheet.png` ana ağaçta referanssız (yalnız `.claude/worktrees/…` ve `out/` kopyaları). Silme kararı kullanıcıya ait.

## Yanlış alt iddialar (AN3 düzeltmesi gereken)

1. `halo.png` 32×32 değil **64×64** (AN3-003, -010). AN3-003'ün kök neden açıklaması bu yüzden hatalı; asıl neden glow etiketinin −76 ile sunak etiketinin −78'e düşmesi.
2. Curse halo ölçeği 8× değil **≈3.75×** (AN3-010).
3. Jenerik paneldeki beyaz kutular `menu.png` artığı değil, arkadaki başlık menüsü (AN3-016).
4. `_pulse_open` kapı gizlendikten sonra çağrılmıyor; iptal iddiası yanlış (AN3-020).
5. Basınç plakasında kamera sarsıntısı + ses var (AN3-020).
6. `session_menu` `ui_click` çalıyor (kısmen) (AN3-020).
7. "1927 kesilmiş" bir kamera kadrajı, taşma değil (AN3-017).
8. Başlık çiçeği sürüm yazısının üstüne binmiyor (AN3-021).

## V3 bulguları (AN3'ün kaçırdıkları)

### V3-001 · P2 · Üçüncü bir ad-hoc buton stili (WT)
- WT `hud_controller.gd` diyalog seçimleri için yeni `_choice_style(selected)` StyleBoxFlat (r 3, GOLD/IVORY) ekliyor. Böylece buton stili üç ayrı yerden geliyor: `GothicModalPanel.style_button`, başlık ekranının düz StyleBoxFlat'ı ve `_choice_style`. AN3-001/021'in kök sorunu (tek kaynak yok) daha da derinleşiyor.
- **Düzeltme:** `_choice_style` yerine `GothicModalPanel.style_button(btn)` çağrılsın; seçili durum için yalnız border rengi `Palette.CRIMSON` → `Palette.GOLD` override.

### V3-002 · P2 · MirrorLever crystal.png + palet dışı mavi (WT)
- WT `echo_altar.gd` içine eklenen `MirrorLever` sınıfı yine `crystal.png` kullanıyor, `modulate Color(0.75,0.85,1.0,0.65)` veriyor. Bu hem AN3-017'deki siluet çakışmasını (diken = kristal = ayna kolu) hem AN3-015'teki neon/soğuk mavi sorununu büyütüyor.
- **Düzeltme:** Kola ayrı siluet (`_draw` ile çubuk + topuz, tam piksel) ve `Palette.PALE_LILAC` tonu.

### V3-003 · P2 · echo_trial etiketi LIGHT_MODE_UNSHADED'e güveniyor (WT)
- WT `echo_trial.gd`, etiketi CanvasModulate kararmasından kurtarmak için `CanvasItemMaterial.LIGHT_MODE_UNSHADED` kullanıyor. Godot 4'te UNSHADED Light2D ışığını devre dışı bırakır, ama **CanvasModulate'i bypass ettiği doğrulanmadı**. Ekranla teyit edilmeden AN3-003 kapanmış sayılmamalı.
- **Düzeltme (garantili):** Etiketi ayrı `CanvasLayer` (layer ≥ 2, `follow_viewport_enabled = true`) altına al, ya da `self_modulate = Color(1,1,1) / dark_color` telafisi uygula.

### V3-004 · Not · Curse halo ölü kod (WT)
- WT `curse_vfx.gd` her karede `halo.visible = false` yapıyor. AN3-010'un merdiven sorununu çözüyor, ama lanet bandının tek "uzaktan okunur" sinyali gitti. Vignette/veil'in yükselen lanet seviyesini hâlâ ilettiği ekranla doğrulanmalı; doğrulanırsa halo node'u ve kodu silinsin.

### V3-005 · Süreç · WT değişiklikleri doğrulanmadı
- 29 WT dosyası commit'siz; WT düzeltmelerinin (Continue çapası, TargetChip, journal map, curse_vfx, gate ghost) hiçbiri ekran görüntüsüyle doğrulanmadı. `assets/characters/noroi_motion/*` ve `portrait_shilda.png` da değişmiş durumda. AN3 kanıtları HEAD'e ait; WT için yeni çekim (`scripts/dev/capture`) gerekli.

---

## Onaylı düzeltme listesi

| # | Dosya:satır (HEAD) | Sorun | Önerilen düzeltme | Öncelik | WT |
|---|---|---|---|---|---|
| 1 | `scripts/world/echo_trial.gd` (etiket, y≈−78) + `scripts/world/interact_glow.gd:137` | **AN3-003:** sunak/sınav adı ile glow "İncele" etiketi üst üste, CanvasModulate altında okunmuyor | Glow etiketini altar/trial grubunda kapat (WT yaptı); trial etiketini ayrı CanvasLayer'a taşı veya `self_modulate` telafisi (UNSHADED'e güvenme, V3-003) | **P0** | kısmi |
| 2 | `scripts/ui/hud_controller.gd` diyalog seçimleri | AN3-001: seçenekler varsayılan gri Button | `GothicModalPanel.style_button` (ad-hoc `_choice_style` değil, V3-001) | P1 | kısmi |
| 3 | `scripts/ui/portrait_medallion.gd:71` | AN3-008: "???" portre neredeyse siyah | `shilda_unknown` tint ≥ (0.76,0.72,0.86), vignette ≤ 0.35 | P1 | yapıldı |
| 4 | `scenes/ui/curse_vfx.tscn` SealIndicator + `scripts/ui/curse_vfx.gd:84-88` | AN3-010: seal kayması, fısıltı/RoomHeader çakışması | `PRESET_TOP_RIGHT`; fısıltı `offset_top 44` | P1 | yapıldı |
| 5 | `scripts/world/curse_cloud.gd:64-77`, `curse_barrier.gd:41-46` | AN3-011: debug-küre bulut, ince çizgi bariyer | Yumuşak doku/eşmerkezli düşük alpha; `Palette.CRIMSON` 3 px + taş ankraj | P1 | yok |
| 6 | `scenes/rooms/{awakening_s_room,library_archive_vault,experiment_twin_lab,core_last_record}.tscn` | AN3-012: klon prop düzeni | 01A ve 35A için özgün yerleşim | P1 | yapıldı (FIX-2: her odaya ayrı `Decor` katmanı, oynanış düğümleri yerinde) |
| 7 | `scripts/ui/hud_controller.gd:105`, TargetChip stili; `scripts/ui/hud_touch_button.gd:61-83` | AN3-013: kapı arkasında HUD alpha 0.32, yuvarlak chip, AA halka | `OCCLUDED_ALPHA 0.45-0.55`; chip r≤4 / 1 px GOLD_DIM; `draw_arc(..., false)` | P1 | kısmi |
| 8 | `scripts/world/blood_thorn.gd:41` | AN3-017: diken = kristal siluet | Ayrı piksel diken (`draw_colored_polygon`, DARK_RED/CRIMSON) | P1 | yok |
| 9 | `scripts/world/gate_blocker.gd` `_apply` | AN3-020: kapı anında kayboluyor | 0.28 sn ghost fade + parçacık `Palette.PALE_LILAC` | P2 | yapıldı |
| 10 | `scripts/ui/gothic_modal_panel.gd` NinePatch | AN3-016: kenar esneme | `MENU_REGION` slotsuz alt bölge + `AXIS_STRETCH_MODE_TILE` | P2 | yapıldı (FIX-2: slotsuz runtime doku `menu_slotless_texture()`, TILE korunuyor) |
| 11 | `scripts/ui/session_menu.gd:278` | AN3-016: varsayılan CheckButton | `style_button` ile "Açık/Kapalı" metin toggle | P2 | yok |
| 12 | `scripts/ui/journal_ui.gd:36` + `scenes/ui/journal.tscn` BookRoot | AN3-016: atlas 2.80×/2.42× orantısız | BookRoot 386×256 veya 579×384 | P2 | yapıldı (FIX-2: 482×320 = 2.5×; 386 sekmelere dar, 384 yükseklik 360 tabanı aşıyor) |
| 13 | `scenes/ui/hud.tscn` Continue | AN3-023: Continue kutu ortasında | Sağ-alt çapa | P2 | yapıldı |
| 14 | `scripts/story/final_sequence.gd:303` | AN3-024: etiket pervaz üstünde | y 62 | P2 | yapıldı |
| 15 | `scripts/autoload/palette.gd:21-29`, `hud_controller.gd:1423` | AN3-015: neon tintler, soul label mavi | Desatüre + Romen rakamı ipucu; `Palette.PALE_LILAC` | P2 | yapıldı (FIX-2: taş tonlu tintler; Romen rakamı çözüm sırası ele vereceği için eklenmedi; soul label zaten PALE_LILAC) |
| 16 | `scripts/world/echo_altar.gd` MirrorLever (WT) | V3-002: crystal.png + palet dışı mavi | Ayrı siluet + PALE_LILAC | P2 | yeni sorun |

**Öncelik sırası:** önce #1 (tek P0), sonra P1'ler #2-#8. P2'ler WT ekran doğrulamasından (V3-005) sonra ele alınmalı.
