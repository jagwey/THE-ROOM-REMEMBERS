# v1.24.0 Dokunmatik Oynanış Raporu — `t_a4`

## Kapsam ve Koşular
- **Oynanan alanlar / odalar (5 oda + başlık/menüler):** Başlık ekranı (Ana sayfa, Ayarlar, Jenerik, Yeni Oyun/Çıkış onayı, Dokunmatik düzen seçici), `awakening` (ODA 01), `awakening_passage` (ODA 03, Harita hızlı seyahat), `library_clockroom`, `library_page` (`PageOrderPuzzle`), `experiment_circuit` (`EchoAltar`), `mirrors_reverse` (ters kontrol).
- **Denenen oranlar & güvenli alanlar:** `16:9` (`1280×720`), `19.5:9` (`2340×1080`), `20:9` (`2400×1080` + ekran dışı `1334×600`), `4:3` (`1024×768`); çentik/jest çubuğu senaryoları `(0,0,0,0)`, `(48,0,48,0)`, `(48,20,48,24)` ve `(64,32,64,32)`; buton ölçekleri `%80 / %100 / %120`; normal + büyük yazı; Yüzen joystick / Sabit joystick / Yön tuşları; gerçek `InputEventScreenTouch` / `InputEventScreenDrag` (`root.get_final_transform()` ile pencere koordinatı), 4 parmak eşzamanlı giriş, `canceled=true` iptal, arka plan/ön plan (`FOCUS_OUT/PAUSED/RESUMED/FOCUS_IN`) ve Android geri (`NOTIFICATION_WM_GO_BACK_REQUEST` / `go_back_requested`).
- **Komutlar (`T=~/.cache/trr_qa/bin/trr`):**
  - `"$T" t_a4 sync && "$T" t_a4 import`
  - `"$T" t_a4 test t_a4_touch_playtest.gd` (Pass 1 — tüm oran/çentik/menü/oynanış matrisi)
  - `"$T" t_a4 test t_a4_verify_pass2.gd` (Pass 2 — bağımsız ikinci doğrulama)
  - `"$T" t_a4 test t_a4_diag_p3.gd` (Pass 3 — 1280×720 kesin doğrulama)
  - `W=1280 H=720 "$T" t_a4 shot t_a4_visual_shots.gd` ve `W=1334 H=600 "$T" t_a4 shot t_a4_visual_shots.gd` (12 ekran dışı PNG)
- **Denenmeyenler:** Gerçek Android cihaz/emülatör OS donanım çentik bildirimleri (`DisplayServer.get_display_safe_area()` kopyada elle simüle edildi), `4:3` ekran dışı PNG çekimi (sayısal/canlı yerleşim Pass 1 ve Pass 2'de doğrulandı), tam son sekansı (`FinalSequence`) ve video oynatımı sırasında arka plana geçiş.

---

## Temiz Geçenler (Özet)
- **Oynanış HUD (`SafeArea`):** 4 en-boy oranı × 4 çentik profili × `%80–%120` ölçek × normal/büyük yazıda `Dash`, `Jump`, `Sword`, `JournalBtn`, `Joystick`, `Arrows`, `RoomHeader`, `Dialogue`, `DialogueChoices` ve `SealCode` ekran/güvenli alan içinde kaldı; çakışma yok.
- **4 parmak eşzamanlı & iptal:** Yüzen joystick + Zıpla + Kılıç (350 ms basılı → Ruh Kesimi) + Atıl aynı anda çalışıp karışık bırakışta ve `canceled=true` iptalinde takılı düğme bırakmadı (`D3_4FINGER`, `mt_cancel`).
- **Dokunuş izolasyonu & menüler:** Başlık → Yeni Oyun, açılış diyaloğu, seçim kutusu, `TargetChip`, `SealCode` (tuş takımı + `Sil` + `OK` + `Vazgeç` + karartma perdesi), `PageOrderPuzzle` (`▲/▼/Kapat`), `ClockDials`, `EchoAltar`, `mirrors_reverse` ters kontrol, `JournalMap` tek dokunuş seç / ikinci dokunuş git ve `TouchSettingsScroll` hızlı tek-kare kaydırmada yanlış düğme basmama temiz geçti.
- **Tam Android arka plan/dönüş (`FOCUS_OUT → PAUSED → RESUMED → FOCUS_IN`):** Basılı dokunuşlar sıfırlandı, duraklatma menüsü açıldı, `Devam Et` ile dönüldü; diyalog ve `SealCode` açıkken menü üst üste binmedi.

---

## Doğrulanmış Hatalar

### 1. KRİTİK · Günlük (tüm odalar) · Günlük sol liste ve sağ metin parmakla kaydırılamıyor
- **Yeniden üretme:** Oyunda 10+ günlük girdisi veya uzun bir girdi (`Zaman Çizelgesi` / not gövdesi) varken Günlük kitabını aç → sol `EntryList` butonlarının üstünde veya sağ `DetailBody` metninin üstünde parmağı yukarı sürükle (`InputEventScreenTouch` + 10 adımlı `InputEventScreenDrag`).
- **Beklenen / Olan:** Ayarlar listesinde olduğu gibi (`TouchSettingsScroll`) parmak sürüklemesiyle sayfa kaymalı; oysa hem sol liste (`max=506, page=196.9`) hem sağ metin (`max=1322, page=208.0`) `scroll_vertical=0` konumunda hiç kıpırdamıyor. `EntryList` butonları ve `DetailBody` (`RichTextLabel`, `mouse_filter=0` / `STOP`) dokunuş sürüklemesini yutuyor.
- **Dosya:satır:** `scenes/ui/journal.tscn:102` (`LeftPage/Scroll`), `scenes/ui/journal.tscn:128` (`RightPage/Scroll`), `scenes/ui/journal.tscn:134` (`DetailBody`).
- **Kanıt:**
  - `A4 FAIL | journal_touch_scroll_left | scroll_vertical=0 max=632.0 page=196.9`
  - `P2 FAIL | v5_journal_left_10step_drag | scroll=0 max=506.0 page=196.9`
  - `P2 FAIL | v5_journal_right_10step_drag | scroll=0 max=1322.0 page=208.0 detail_mf=0`

### 2. ORTA · Oynanış (tüm odalar) · İlk Android geri jestinde `add_child()` hatası: ipucu görünmüyor ve `CanvasLayer` sızıyor
- **Yeniden üretme:** Serbest oynanışta (`UiGate.Layer.NONE`, `back_hint_count=0`) ilk kez Android geri bildirimi (`NOTIFICATION_WM_GO_BACK_REQUEST`) gönder.
- **Beklenen / Olan:** Altta `"Kitabı açmak için tekrar geri"` etiketi belirmeli; oysa `_notification()` içinde eşzamanlı `add_child(layer)` çağrısı Godot tarafından reddediliyor (`Parent node is busy setting up children`). `_back_hint` ağaca eklenmeden atanıyor (`in_tree=false`), `back_hint_count` yine de artıyor (bir daha denenmiyor) ve sahipsiz `CanvasLayer` çıkışta sızıyor.
- **Dosya:satır:** `scripts/autoload/mobile_input_manager.gd:199-200`, `scripts/autoload/mobile_input_manager.gd:290-293`.
- **Kanıt:**
  - `ERROR: Parent node is busy setting up children, add_child() failed. ... [0] _show_back_hint (res://scripts/autoload/mobile_input_manager.gd:293)`
  - `D3_BACK_TEST1_RES | hint=@Label@1677 in_tree=false count=1` + çıkışta `WARNING: 1 RID of type "Canvas" was leaked.`

### 3. ORTA · Oynanış (tüm odalar) · `JournalBtn` üstünden kaydırma arkaya geçip Atıl (dash) tetikliyor
- **Yeniden üretme:** Serbest oynanışta sağ üstteki Günlük düğmesi (`JournalBtn`, `x=564..632, y=8..76`) içinden parmak basıp yatay sürükleyerek bırak.
- **Beklenen / Olan:** Dokunuş yalnız Günlük düğmesine ait olmalı, oynanışa sızmamalı; oysa `HUD._handle_touch` içindeki `_button_at()` yalnız savaş/zıplama düğmelerini kontrol edip `btn_journal`'ı hariç tutmadığı için dokunuş sağ yarı kaydırma alanına (`_swipes`) giriyor ve hem Atıl (`dash_pressed`) ateşleniyor hem Günlük açılıyor.
- **Dosya:satır:** `scripts/ui/hud_controller.gd:1292-1311`, `scripts/ui/hud_controller.gd:1065-1067`.
- **Kanıt:** `P2 FAIL | v2_journal_btn_swipe_bleed | dash_count=1 journal_vis=true jr=[P: (564.0, 8.0), S: (68.0, 68.0)]`

### 4. ORTA · Oynanış (tüm odalar) · "Yön tuşları" kipinde düğme kenarında basılı tutarken 1 px parmak hareketi yürümeyi kesiyor
- **Yeniden üretme:** Ayarlardan `Yön tuşları` (`ARROWS`) düzenini seç → Sol veya Sağ okun dış kenarından 2 px içeriye basılı tut → `0.12 sn` sonra parmağı 1 px oynat (`InputEventScreenDrag`).
- **Beklenen / Olan:** Parmak hâlâ düğmenin taban alanı içindeyken karakter yürümeyi sürdürmeli; oysa `HudTouchButton.set_held(true)` düğmeyi `0.88` ölçeğe küçültüyor (`60×60 → 55.08×55.08`, her kenardan ~2.5–3.6 px daralma) ve `_direction_at()` ham `get_global_rect()` kullandığı için hareket aniden `0.0` oluyor.
- **Dosya:satır:** `scripts/ui/hud_controller.gd:1241-1245`, `scripts/ui/hud_touch_button.gd:77`.
- **Kanıt:**
  - `A4 FAIL | arrows_edge_shrink | before=-1.00 after=0.00 rect_pre=[P: (26.0, 270.0), S: (60.0, 60.0)] rect_held=[P: (28.46572, 272.4657), S: (55.06856, 55.06856)]`
  - `P2 FAIL | v4_arrows_right_edge_shrink | b1=1.00 b2=0.00 pre=[P: (94.0, 550.0), S: (60.0, 60.0)] held=[P: (96.46011, 552.4601), S: (55.07978, 55.07978)]`

### 5. ORTA · Oynanış (tüm odalar) · "Yön tuşları" kipinde iki parmakla hızlı yön değiştirme hareketi sıfırlıyor
- **Yeniden üretme:** `Yön tuşları` (`ARROWS`) düzeninde 0. parmakla Sol (veya Sağ) oku basılı tut → 0. parmağı kaldırmadan 1. parmakla karşı oka bas → 0. parmağı kaldır.
- **Beklenen / Olan:** 1. parmak karşı oku tuttuğu için karakter ters yöne yürümeye geçmeli; oysa `_handle_touch()` tek parmaklı `_joy_active` kilidi yüzünden 1. parmağı yok sayıyor ve 0. parmak kalkınca hareket tamamen duruyor (`move_vector.x = 0.0`).
- **Dosya:satır:** `scripts/ui/hud_controller.gd:1313-1321`.
- **Kanıt:**
  - `A4 FAIL | arrows_2finger_roll | mv_after_release_f0=0.00 joy_active=false`
  - `P2 FAIL | v4_arrows_2finger_roll_R2L | mv=0.00`

### 6. ORTA · Başlık / Günlük / `library_page` · Sabit boyutlu modallar ve `BookRoot` çentikli güvenli alana taşıyor
- **Yeniden üretme:** Çentikli/jest çubuklu güvenli alanla (`48–64 px` yan çentik veya `20–32 px` üst/alt çubuk) `16:9`, `19.5:9`, `20:9` veya `4:3` oranında Başlık → `Ayarlar`, Başlık → `Jenerik`, Günlük/Duraklatma kitabı (`BookRoot`) veya `library_page` → `Unutulmuş sayfa` ekranını aç.
- **Beklenen / Olan:** `HUD` ve `SealCode` gibi tüm modallar `MobileInputManager.safe_insets()` içine sığmalı; oysa bu ekranlar sabit piksel boyutuyla doğrudan pencere ortasına yerleşiyor:
  - Başlık `AYARLAR` (`554×310`): `16:9` ve `4:3`'te `x=43..597` (yan çentiğe `>=48 px`'te taşar, `64 px`'te iç düğmeler de çentik bölgesine girer); `16:9/19.5:9/20:9`'da `y=25..335` (`32 px` üst/alt şeride taşar).
  - Başlık `JENERİK` (`460×320`): `16:9/19.5:9/20:9`'da `y=20..340` (`24–32 px` alt jest çubuğuna taşar).
  - Günlük/Duraklatma `BookRoot` (`552×312`): `16:9` ve `4:3`'te `x=44..596` (yan çentiğe taşar); `16:9/19.5:9/20:9`'da `y=24..336` (üst sekmeler `y=28..56` → `32 px` üst güvenli alan dışına taşar).
  - `PageOrderPuzzle` (`480×308`): `16:9/19.5:9/20:9`'da `y=26..334` (`32 px` üst/alt şeride taşar).
  - Ek olarak `CinematicOverlay._apply_safe_area()` `window_get_size()` yerine `screen_get_size()` kullanıyor ve sağ yan çentikte `_scrim_band.offset_right` (`+292` → `612/640`) daraltılmıyor.
- **Dosya:satır:** `scripts/ui/title_screen.gd:303,328`, `scenes/ui/journal.tscn:20-29`, `scripts/story/page_order_puzzle.gd:25`, `scripts/ui/cinematic_overlay.gd:414-441`.
- **Kanıt:**
  - `INFO | settled BookRoot 16:9 rect=[P: (44.0, 24.0), S: (552.0, 312.0)] tab_gunluk=[P: (150.0, 28.0), S: (88.0, 28.0)]`
  - `A4 FAIL | title 16:9 side_notch_48 settings_modal | [P: (43.0, 25.0), S: (554.0, 310.0)] vs [P: (48.0, 0.0), S: (544.0, 360.0)]`
  - Görseller (`~/.cache/trr_qa/data/t_a4/godot/app_userdata/The Room Remembers/qa/shots_a4/`): `1280x720_title_settings_notch.png`, `1280x720_title_credits_notch.png`, `1280x720_journal_book_notch.png`, `1280x720_pause_settings_notch.png`, `1280x720_page_order_notch.png`, `1334x600_journal_book_notch.png`, `1334x600_title_settings_notch.png`.

### 7. ORTA · Oynanış (tüm odalar) · `NOTIFICATION_APPLICATION_PAUSED` tek başına gelirse dokunmatik düğmeler takılı kalıyor
- **Yeniden üretme:** Oynanışta joystick ve Zıpla düğmesini parmakla basılı tut → öncesinde `FOCUS_OUT` gelmeden (veya otomatik kayıt/menü açılışı `_unsafe_to_autosave()` / kayıt hatası nedeniyle atlandığında) `NOTIFICATION_APPLICATION_PAUSED` gönder.
- **Beklenen / Olan:** Uygulama arka plana geçerken tüm basılı dokunmatik girişler serbest bırakılmalı; oysa hem `HUDController._notification` hem `MobileInputManager._notification` yalnız `FOCUS_OUT` bildiriminde temizlik yapıyor, `PAUSED` bildiriminde joystick/düğmeler basılı kalıyor.
- **Dosya:satır:** `scripts/ui/hud_controller.gd:1383-1386`, `scripts/autoload/mobile_input_manager.gd:188-193`.
- **Kanıt:**
  - `A4 FAIL | bg_paused_only | joy=true btn_jump=true mim_jump=true`
  - `P2 FAIL | v8_bg_paused_no_focus_out | joy=false btn_j=true mim_j=true`

### 8. KÜÇÜK · Duraklatma / Ayarlar · `TouchSettingsScroll` çoklu parmakta ikinci parmağın kalkışıyla aktif kaydırmayı kesiyor
- **Yeniden üretme:** Kaydırılabilir bir `TouchSettingsScroll` listesinde (ör. Duraklatma Menüsü → `"Nasıl oynanır?"`, `max=277, page=230`) 0. parmakla kaydırma başlat → 0. parmağı bırakmadan 1. parmakla ekranda başka bir yere dokunup bırak → 0. parmakla sürüklemeye devam et.
- **Beklenen / Olan:** 0. parmağın kaydırması devam etmeli; oysa `TouchSettingsScroll` parmak indeksini (`event.index`) izlemediği için 1. parmağın bırakışı `_drag_active = false` yapıp 0. parmağın kaydırmasını donduruyor (`sv1=14 → sv2=14`).
- **Dosya:satır:** `scripts/ui/touch_settings_scroll.gd:29-39`.
- **Kanıt:** `D3_MT_SCROLL | sv1=14 sv2=14` (`D3_HELP_SCROLL | max=277.0 page=230.0`).

---

## Şüphe / Bilinçli Tasarım Notları
- **Yüzen joystick sol-alt çeyrekte dünya dokunuşu:** `hud_controller.gd:1316` yorumunda `FA2-009` gereği sol-alt çeyrekteki dokunuşların bilinçli olarak hareket parmağına ayrıldığı görülüyor; yakın hedefler için alt ortadaki `TargetChip` çalışıyor (hata sayılmadı).
- **Ceset sırtlanınca eylem düğmesinin `"Bırak"` ikonuna geçmesi:** `D3_CORPSE_CARRY` çıktısında fısıltı diyaloğu kapandıktan sonraki ilk 0–150 ms pencerede `_hint_tick` yenilenene kadar `_action_drop` eski değerinde kalabildiği gözlendi (`hud_controller.gd:1744`); kısa gecikme olduğundan şüphe notu olarak bırakıldı.
