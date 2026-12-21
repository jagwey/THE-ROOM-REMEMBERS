# THE ROOM REMEMBERS v1.22.0 (`1c34fb2`) — D4b Görsel AI-Slop, 31 Canlı Oda, Portreler, 4 Sinematik, UI/HUD & Mobil Kontroller Denetim Raporu

- **Denetçi:** `an1_carbon` (`D4b` bağımsız görsel & UI/mobil denetim alt ajanı)
- **Sürüm / Commit:** `v1.22.0` (`1c34fb2`)
- **İncelenen Ana Görseller:** **42 / 42** (`31/31` canlı oda ekran görüntüsü `/tmp/trr_v122_shots/rooms/01..31.png` + `7/7` portre `assets/portraits/portrait_*.png` + `4/4` sinematik `assets/cinematics/cs01..cs04.png` ve `.ogv` akışları) + **23** izole `16:9` / `20:9` canlı UI/HUD/harita/yakınlaştırma doğrulama karesi (`/tmp/trr_v122_d4b/`) = **toplam 65 doğrudan görsel inceleme**.
- **Önem Dağılımı:** **0 `P0` · 10 `P1` · 4 `P2`** (Toplam **14** kanıtlı bulgu)

---

## 1. Yönetici Özeti (En Kritik Bulgular)

1. **`D4b-01` (`P1`, `HAYALET-ODA`) — Günlük ve Haritada Emekli Odalara Bağlı Kalan Asla Çözülemez `"Mühür: 7-?-?"` & `Uyanış Odası` Bölge Mührü:** `journal_map.gd:13` hâlâ emekli `awakening_seal` odasına ait `&"awakening_memory_code"` bulmacasını beklediği için oyun %100 bitirilse bile haritada **Uyanış Odası** sağ-üst bölge mührü elması boş (`◇`) kalıyor; `journal_ui.gd:489-493` ise Günlük listesine koşulsuz olarak `"Mühür: 7-?-?"` ve emekli `awakening_crypt` odasına yönlendiren `"İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` kaydını ekliyor.
2. **`D4b-02` (`P1`, `HAYALET-ODA`) — Kaldırılmış `NookRecord` (`ROOM_NOOKS` İçinde 4'ü Emekli 8 Oda) Yüzünden Haritada 4 Aktif Odada Temizlenemeyen Hayalet `◇` Elmasları:** `nook_record.gd` tüm aktif sahnelerden kaldırılmış olmasına rağmen `journal_map.gd:481, 512-516` `NookRecordScript.ROOM_NOOKS` tablosunu okuyarak `awakening_balcony`, `library_hall`, `library_forbidden_wing` ve `experiment_cells` düğümlerinin üstüne oyun boyunca asla toplanamayan ve harita lejantında karşılığı olmayan 4 hayalet altın `◇` işareti çiziyor (`room_transition.gd:295` içinde de emekli `awakening_crypt` anahtarına doğrudan `ROOM_TITLES[...]` erişimi potansiyel `KeyError` barındırıyor).
3. **`D4b-03` & `D4b-05` & `D4b-07` (`P1`, `GÖRSEL-UI` / `AI-SLOP`) — 20 Odada Havada Asılı Arka Plan Katmanları, Noroi'nin Başını Örten `z_index=20` Kutu Etiketleri, Shilda-Şamdan / Noroi-Shilda Doğuş Çakışmaları ve `cs03_subject_14.png` Üzerinde Unutulmuş `"|A"` AI Sanatçı İmzası:** `front.png` katmanlarındaki sol/sağ dekor taban farkı (`266` vs `295`) nedeniyle `experiment`, `mirrors`, `library` ve `core` bölgelerindeki 20 odada mezar taşları, kitap yığınları ve zambak tarhları zeminden `60–95 px` havada duruyor; `02` ve `07` numaralı odalarda koyu etiket kutusu Noroi'nin başını tamamen kapatıyor; `15`'te Noroi doğrudan Shilda siluetinin içine doğuyor; `12`'de şamdan mumları Shilda'nın başından çıkıyor ve cep saati zemine gömülüyor; `31_core`'da tavan zincirleri açık gökyüzünden sarkıyor; `cs03_subject_14.png` (`x≈385, y≈315`) üzerinde pelerin eteğinde `"|A"` AI imzası duruyor.

---

## 2. Kanıtlı Bulgular (`D4b-01` .. `D4b-14`)

### `D4b-01` · [`P1`] [`HAYALET-ODA`] Günlük Haritasında `Uyanış Odası` Mühür Elması ve Günlük Listesinde `"Mühür: 7-?-?"` Kaydı Emekli Odalara Bağlı Kaldığı İçin Çözülemiyor
- **Konum:** `scripts/ui/journal_map.gd:13, 14, 25-26, 285-288, 412-414` · `scripts/ui/journal_ui.gd:489-493` · `scripts/autoload/echo_manager.gd:75` · `scripts/autoload/puzzle_manager.gd:61-64`
- **Somut Kanıt:**
  - `journal_map.gd:13` `{"id": "awakening", "seal": &"awakening_memory_code"}` tanımını kullanır (`seal_alt` yok). `awakening_memory_code` yalnızca emekli `scenes/rooms/awakening_seal.tscn:145` sahnesinde çözülüyordu; aktif 31 odalı akışta `ODA 03 · Kırık Geçit` `awakening_passage_rings` bulmacasını çözer. Bu yüzden taze v1.22.0 kaydında 31/31 oda ve tüm aktif bulmacalar tamamlansa bile **Uyanış Odası** kartının sağ üstündeki bölge mührü elması kalıcı olarak boş (`◇`) kalır.
  - `journal_ui.gd:489-493` her oyuncunun birleşik **Günlük** sekmesine koşulsuz olarak `"Mühür: " + "-".join(digits)` (`GameState.SEAL_CODE = "725"`) ve `"İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` girdisini ekler. Aktif oyunda yalnızca `awakening_balcony` teleskobu `"7"` hanesini verir (`echo_manager.gd:75`); `"2"` ve `"5"` haneleri emekli `awakening_crypt` ("mahzen") odasındaki `awakening_crypt_pages` ve `awakening_crypt_bed` bulmacalarında kaldığı için girdi oyun boyunca **`Mühür: 7-?-?`** olarak asılı kalır ve oyuncuyu var olmayan mahzen odasına yönlendirir.
  - Ayrıca `journal_map.gd:25` emekli `"shortcut_decay_crypt": ["decay", "awakening"]` bağını tutmakta, `journal_map.gd:14, 26, 285-288` ise ana yolun ilk Çürüme odası olan `decay_vines` (`decay_vine_shortcut`) çözülür çözülmez `Çürüme Bahçesi` ile `Hafıza Kütüphanesi` kartları arasına gerçekte var olmayan kesikli bir kısayol çizgisi çizmektedir.
- **Düzeltme Önerisi:** `journal_map.gd:13`'te `awakening` bölge mührüne `"seal_alt": &"awakening_passage_rings"` ekleyin; `journal_map.gd:24-27` içindeki emekli `shortcut_decay_crypt` ve yanıltıcı `decay_vine_shortcut` bölge-arası kısayol çizimini temizleyin; `journal_ui.gd:489-493`'teki emekli `725` mahzen mührü satırını yalnızca eski göç kayıtlarında `seal_solved` ise gösterin veya aktif 31 oda akışından tamamen kaldırın.

---

### `D4b-02` · [`P1`] [`HAYALET-ODA`] Kaldırılmış `NookRecord` (`ROOM_NOOKS`) Yüzünden Haritada 4 Aktif Odada Kalıcı Hayalet `◇` İşaretleri ve `room_transition.gd`'de Potansiyel `KeyError`
- **Konum:** `scripts/ui/journal_map.gd:481, 512-516` · `scripts/world/nook_record.gd:5-11` · `scripts/world/room_transition.gd:21-31, 289-302` · `scripts/ui/journal_ui.gd:408-411`
- **Somut Kanıt:**
  - Paket B kapsamında `nook_record.gd` düğümleri aktif 31 sahnenin tamamından çıkarılmıştır (`scripts/dev/backtrack_nooks_audit.gd:30-31` bunu açıkça doğrular). Ancak `nook_record.gd:5-10` içindeki `ROOM_NOOKS` sözlüğü hâlâ 4 emekli (`awakening_crypt`, `decay_catacombs`, `decay_cistern`, `experiment_observation`) ve 4 aktif (`awakening_balcony`, `library_hall`, `library_forbidden_wing`, `experiment_cells`) odayı barındırır.
  - `journal_map.gd:481, 512-516` her çizimde `not NookRecordScript.has_nook(nook)` kontrolüyle bu 4 aktif oda dairesinin sağ üstüne (`nook:awakening_balcony`, `nook:library_hall`, `nook:library_forbidden_wing`, `nook:experiment_cells`) içi boş altın elmas (`◇`) çizer. Sahnelerde artık hiçbir `NookRecord` bulunmadığı için bu 4 işaret **asla toplanamaz/temizlenemez** ve `journal_map.gd:231` lejantında (`Oda`, `Yan`, `Ceset`, `Mühür`) açıklaması dahi yoktur.
  - `room_transition.gd:21-31, 295` içindeki `NOOK_ROOMS` aynı 4 emekli odayı tutar ve `String(ROOM_TITLES[NOOK_ROOMS[id]])` satırı `RoomManager.ROOM_TITLES_TR` üzerinde doğrudan indeksleme yapar; emekli odalar `ROOM_TITLES_TR`'de bulunmadığından `required_nooks > 0` olan herhangi bir kapıda çalışma zamanı `KeyError` hatası üretir.
- **Düzeltme Önerisi:** `journal_map.gd:481, 512-516` içindeki bayat `nook` elmas çizimini kaldırın (veya `ROOM_NOOKS`'u boşaltın) ve `room_transition.gd:295`'te `ROOM_TITLES.get(NOOK_ROOMS[id], NOOK_ROOMS[id])` güvenli erişimine geçip emekli oda girdilerini temizleyin.

---

### `D4b-03` · [`P1`] [`GÖRSEL-UI`] 4 Bölgede (Toplam 20 Canlı Oda) `front.png` Katmanındaki Çift Dekor Taban Uyuşmazlığı Yüzünden Havada Asılı Duran Mezar Taşları, Kitap Yığınları ve Zambaklar
- **Konum:** `scripts/world/room_atmosphere.gd:24-25, 121-123, 146-177` · `assets/backgrounds/{library,experiment,mirrors,core}/front.png` · Canlı kareler `11`..`31`
- **Somut Kanıt:**
  - `room_atmosphere.gd:24-25, 123` `640×360` boyutundaki tüm `front.png` katmanını tek bir `FRONT_BASE - FRONT_BOTTOM_ROW[region]` değeriyle dikey kaydırır; ancak PNG'lerin sol ve sağ yarısındaki dekorlar aynı Y tabanına oturmamaktadır (`1920×1080` ekran görüntülerinde zemin üst yüzeyi `y = 800` / oyun uzayında `y = 288`):
    1. **Kara Deney Mahzeni (`16_experiment_cells.png`..`20_experiment_quarantine.png`, 5/5 oda):** `experiment/front.png` sol mezar taşı `y_bottom = 266`, sağ şamdan `y_bottom = 295`. Katman `-11 px` yukarı çekilince şamdan zemine oturur fakat sol mezar taşı (`1080p`'de `x≈240..425, y≈535..705`) zeminden **~95 px havada asılı** kalır ve sol kapının arkasına biner.
    2. **Aynalar Salonu (`21_mirrors_reverse.png`..`26_mirrors_1927.png`, 6/6 oda):** `mirrors/front.png` sol ayna kırıkları `y_bottom = 295`, sağ mezar taşı+ayna kırığı kümesi `y_bottom = 266`. Katman `-11 px` yukarı çekilince sağdaki mezar taşı kümesi (`1080p`'de `x≈1440..1800, y≈370..745`) tüm 6 odada **~60–95 px havada** (ve `24_mirrors_labyrinth.png`'de uçurum boşluğunun üstünde) asılı durur.
    3. **Hafıza Kütüphanesi (`11_library_hall.png`..`15_library_forbidden_wing.png`, 5/5 oda):** `library/front.png` sol dev kitap yığını `y_bottom = 266`, sağ şamdan `y_bottom = 295`. `-11 px` kaydırmayla sol kapının hemen sağında (`x≈240..405, y≈530..705`) Noroi'nin gövdesinden büyük, altı `y≈705`'te havada bıçak gibi kesilmiş bir kitap yığını asılı durur.
    4. **Hafıza Çekirdeği (`27_core_threshold.png`..`31_core.png`, özellikle `28`, `29`, `31`):** `core/front.png` sol mumlu sunak `y_bottom = 275`, sağ zambak tarhı `y_bottom = 256`. `+10 px` kaydırmayla sağ zambak tarhı (`x≈1440..1800, y≈600..740`) zeminin **~60 px üstünde** siyah boşlukta yüzer. Ayrıca `28_core_seal_chamber.png` ve `29_core_memory_vault.png` karelerinde `core/far_alt.png` / `core/mid.png` üzerindeki üç zambaklı taş kümesi (`x≈645..845`, `x≈1085..1280`, `x≈1710..1890`, `y≈535..675`) tuğla kemerlerin önünde desteksiz havada asılıdır (`_curate_middle_plane` içinde `core/mid.png` dalı eksiktir).
- **Düzeltme Önerisi:** `library`, `experiment`, `mirrors` ve `core` `front.png` dosyalarındaki sol ve sağ dekorları aynı taban satırına (`y = 284`) hizalayın veya `room_atmosphere.gd` içinde `region_rect` ile sol/sağ yarıyı iki ayrı `Sprite2D` olarak kendi taban satırlarına oturtun; sol kapı (`x≈40`) ile çakışan sol `front.png` dekorlarını kapı açıklığından uzaklaştırın.

---

### `D4b-04` · [`P1`] [`GÖRSEL-UI`] Dünya İçi Kutu Etiketlerinin (`InteractNameLabel`, `z_index=20`) Noroi'nin Başını Kapatarak Karakteri Başsız Göstermesi ve Dekor/Kadraj Çarpışmaları
- **Konum:** `scripts/world/interact_glow.gd:261-290, 313-334, 464-486` · Canlı kareler `02`, `06`, `07`, `09`, `13`, `18`, `23`
- **Somut Kanıt:**
  - `InteractNameLabel` `z_index = 20` ve koyu opak arka plan (`LABEL_SCRIM_BG = Color("#19141F", 0.84)`) ile oluşturulur. Dokulu alt `Sprite2D` içermeyen hedeflerde (`reset_lever.gd` vb.) `top = -40, label_gap = 20` varsayılanıyla etiket tam `y = 228..250` (`1080p`'de `y≈582..643`, yani Noroi'nin baş yüksekliği!) hizasına yerleşir; `_fit_name_label()` oyuncu sprite dikdörtgeninden kaçınmaz:
    - `02_awakening_balcony.png`: `[Gözlem Balkonu]` kutusu (`x≈400..800, y≈583..643`) Noroi'nin beyaz saçlı başını tamamen örterek karakteri **başsız** bırakır.
    - `07_decay_weight.png`: `[Taşı Sıfırla]` kutusu (`x≈426..712, y≈582..641`) yine Noroi'nin başını tamamen örter; altında fiziksel bir kol/nesne olmadan boş zeminde dev (`r≈100 px`) parlak sarı hale durur.
    - `06_decay_vines.png` (`[Lanet İzi]`, `x≈415..670, y≈660..720`) ve `09_decay_shilda_wall.png` (`[Kan Dikeni]`, `x≈432..709, y≈634..693`): Etiket kutusunun sol yarısı Noroi'nin yüzü, boynu ve beyaz pelerininin üstüne biner.
    - `18_experiment_circuit.png`: `[Yankı Sunağı · E: kaydet]` kutusu (`x≈1119..1700, y≈523..595`) sağdaki şamdanın yanan mumlarını kapatır.
    - `23_mirrors_unbroken.png`: `[Yankı Sunağı · E: kaydet]` kutusu (`x≈490..1070, y≈578..650`) soldan Noroi'nin saçına, alttan sunağın sivri tepesine değer.
    - `13_library_clockroom.png`: Sağ kenardaki kutulu etiket (`x≈1905..1920, y≈585..645`) kadraj dışından yarım kesilmiş görünür.
- **Düzeltme Önerisi:** `_fit_name_label()` içinde aktif oyuncunun ekran/dünya dikdörtgeniyle (`player` `Rect2`) kesişim varsa etiketi oyuncunun baş üstüne (`y < player_top - 6`) veya yatayda nesne merkezinin oyuncudan uzak tarafına kaydırın; `echo_altar.gd` kendi `HintLabel`'ını çizdiğinde komşu dekor ve kadraj sınırına göre `_camera_view()` sıkıştırması uygulayın.

---

### `D4b-05` · [`P1`] [`GÖRSEL-UI`] Sahne İçi Doğrudan Prop/NPC Çakışmaları, Havada Yüzen Etkileşim Nesneleri ve Zemine Gömülü Proplar
- **Konum:** `scenes/rooms/library_forbidden_wing.tscn:26,42` · `scenes/rooms/library_witness.tscn:39-40,125-136` · `scenes/rooms/library_hall.tscn:82-90,159-175` · `scenes/rooms/core.tscn:96-112,129-143` · `scenes/rooms/awakening_passage.tscn:153-158` · `scenes/rooms/experiment_cells.tscn:102-106` · `scenes/rooms/experiment_intake.tscn:65-78`
- **Somut Kanıt:**
  1. **Noroi'nin doğrudan Shilda siluetinin içine doğması (`15_library_forbidden_wing.png`, `x≈370..580, y≈555..800`):** `library_forbidden_wing.tscn:26` `default_spawn = Vector2(150, 288)` (ve `RoomManager.LEFT_SPAWN_MIN_X = 150.0`) ile `Spawns/keeper_observe = Vector2(150, 288)` (`satır 42`) birebir aynı noktadadır. Aynı odada sağdaki parlak kırmızı mühür (`x≈1480, y≈700`) doğrudan `WingCandlestick` (`480, 251`) şamdanının üstüne biner.
  2. **Şamdan mumlarının Shilda'nın başından çıkması ve zemine gömülü dev cep saati (`12_library_witness.png`):** `library_witness.tscn:39-40` `keeper_observe = Vector2(540, 288)` konumu `library/front.png` içindeki şamdanla (`x=516..563`) çakışır (`1080p`'de `x≈1525..1755, y≈460..800`); ayrıca yerde bir kırmızı mühür Shilda'nın etek ucuna dolanır (`x≈1740, y≈760`). Aynı karede `ClockEcho` cep saati (`x≈625..755, y≈670..802`) alt %15–20 dilimiyle taş zeminin içine gömülüdür.
  3. **Havada ~80 px yüzen etkileşimli kitap ve çiçek (`11_library_hall.png`):** `HallShrine/BookSaat` (`x≈1255, y≈705`) ve `BookCicek` (`x≈1770, y≈705`) altın haleleriyle birlikte zeminden (`y=800`) ~80 px yukarıda boşlukta asılı durur; `Decor/ArchivistLabel` (`"Arşivci"`, `x≈640..790, y≈565..598`) arka plandaki parlak kırmızı fener ve merdivenle üst üste biner.
  4. **Açık gökyüzünden sarkan tavan zincirleri (`31_core.png`):** `core.tscn:96-112` içindeki `ChainsL` (`360, 180`) ve `ChainsR` (`600, 180`) açık hava/kızıl tutulma manzarasının ortasında (`x≈895..1255, y≈330..570`) üç halkayla boş gökyüzüne çivilenmiş gibi asılı durur; `CoreCrystal` (`480, 250`) arkasındaki mum kümesiyle çakışır (`x≈1295..1575`).
  5. **Diğer prop çarpışma ve gömülmeleri:** `03_awakening_passage.png` (`Candlestick` `Vector2(520, 270)` mavi halka sütununun tam içinden geçer, `x≈1555`); `04_awakening_vigil.png` (Shilda sağ ekran kenarında `x≈1830..1920` yarı kesik, asası şamdana biner ve `x≈900, y≈765` açık defter havada durur); `08_decay_greenhouse.png` (sağ kenarda `x≈1860` saksı, mezar taşı ve kristal üst üste yığılmış); `16_experiment_cells.png` (`Tank` `Vector2(480, 227)` hücre kapısının tam arkasında kalıp yarım taşar, `x≈1345..1540`); `17_experiment_intake.png` (`Interactive/Coat` `"Askıdaki Palto"` askı/palto yerine boşlukta çerçevesiz eğik fotoğraf olarak `x≈1318, y≈740` havada durur); `19_experiment_authority.png` (`"Masadaki yetki dosyasını oku"` hedefine rağmen masa yoktur, dosya `x≈1110, y≈790` çıplak zemindedir); `23_mirrors_unbroken.png` (`x≈912..950, y≈760..845`) ve `26_mirrors_1927.png` (`x≈512..550, y≈738..816`) sütun propları zemin çizgisinin (`y=800`) altına taşar.
- **Düzeltme Önerisi:** Belirtilen sahnelerde `keeper_observe` X koordinatlarını oyuncu doğuşundan ve `front.png` şamdan sütunlarından (`x≈540`) en az `80 px` uzağa taşıyın; `core.tscn` içindeki gökyüzü zincirlerini kaldırın veya yan kemer sütunlarına hizalayın; `ClockEcho` ve ayna sütunlarının Y tabanını `y=288` zemin üst yüzeyine sıfırlayın.

---

### `D4b-06` · [`P1`] [`GÖRSEL-UI`] `ODA 23 · Yansıma Labirenti` Ayna Yansıma Katmanının ve Tavan Dekorlarının Üst HUD Başlığı / Hedef Yazısıyla Çarpışması
- **Konum:** `scripts/world/built_room.gd:195-239` · `scenes/ui/hud.tscn:29-108` · Canlı kareler `15`, `24`, `25`, `29`, `30`
- **Somut Kanıt:**
  - `24_mirrors_labyrinth.png`: `_build_invisible_platforms()` tarafından `y = 20 .. mirror_line - 6` bandına çizilen ters yansıma platformları ve kesikli mavi dikmeler, doğrudan sol-üst HUD hedef metninin (`"Gerçek taşı sahtesinden ayır; son boşluğu bedeninle\nkapat."`, özellikle `x≈865..1215, y≈155..200`) arkasına koyu taş blok olarak biner; `y≈425` boyunca uzanan parlak yatay ayna sınır çizgisi ise soldaki `Kırılmayan Ayna / [E] Geç` kapı yazısını ortadan keser.
  - `RoomHeader` (`◆ ODA XX · ... ◆`, `hud.tscn:29-108`) arkasında koyu bir scrim/arka plan bandı bulunmadığı için `24_mirrors_labyrinth.png` (`x≈1250..1420, y≈0..165`), `25_mirrors_shrine.png` (`ShrineShardsA` `Vector2(310, 31)`, `x≈860..1000, y≈5..160`), `15_library_forbidden_wing.png` (`WingChains` `Vector2(390, 37)`) ve `29_core_memory_vault.png` (`x≈795..1005, y≈0..155`) karelerinde tavandan sarkan parlak ayna kırıkları ve demir zincirler doğrudan oda başlığı harflerinin arkasına girerek kontrastı bozar.
- **Düzeltme Önerisi:** `SafeArea/RoomHeader` altına yarı saydam koyu gotik bir scrim (`Color("#09060A", 0.62)`) ekleyin ve `mirrors_labyrinth` sahnesinde `mirror_line` / kamera üst sınırını HUD üst şeridinin (`y < 68` oyun pikseli) altına indirin.

---

### `D4b-07` · [`P1`] [`AI-SLOP`] `cs03_subject_14.png` Sinematik Karesinde Noroi'nin Pelerininde Unutulmuş `"|A"` AI Sanatçı İmzası ve Ayna Yansıma Hatası
- **Konum:** `assets/cinematics/cs03_subject_14.png` (ve `cs03_subject_14.ogv`) · `640×360` piksel koordinatı `x≈380..398, y≈306..328`
- **Somut Kanıt:**
  - `cs03_subject_14.png` görselinde Noroi'nin göğsündeki kırmızı kıymığı tutan sol elinin hemen sağ-altında, siyah omuz pelerininin alt kenarı üzerinde (`x≈385, y≈315`) açık gri çizgilerle yazılmış **`"|A"` şeklinde tipik bir AI sanatçı imzası/monogram kalıntısı** yer almaktadır.
  - Aynı karede Noroi'nin tam arkasında duran boy aynası (`x≈395..480, y≈85..310`) Noroi'nin beyaz saçlı başını/sırtını yansıtmak yerine anlamsız bulanık koyu lekeler göstermekte ve Noroi'nin üst saç tutamı `y = 0` (`x≈290..315`) kenarından kırpılmaktadır.
- **Düzeltme Önerisi:** `cs03_subject_14.png` üzerindeki `x=380..400, y=305..330` bölgesindeki `"|A"` imzasını koyu kumaş dokusuyla temizleyip `.ogv` videosunu bu temizlenmiş kareden yeniden üretin.

---

### `D4b-08` · [`P1`] [`GÖRSEL-UI`] Başlık Ekranında (`title_screen.gd`) Dolu `SaveCard` Yüksekliğinin `360 px` Dikey Çözünürlüğü Aşıp Alt Bilgiyi (`v1.22.0`) Ekran Dışına İtmesi
- **Konum:** `scripts/ui/title_screen.gd:140-201, 362-397`
- **Somut Kanıt:**
  - `title_screen.gd` `640×360` mantıksal yüksekliğe sahip ekranda `margin_top = 20, margin_bottom = 12` (`328 px` kullanılabilir dikey alan) içinde başlık bloğu (`~89 px`), orta `CenterContainer` (`SaveCard` + butonlar) ve alt `footer` (`v1.22.0` + yön tuşları ipucu, `~18 px`) öğelerini tek bir `VBoxContainer` içine dizer (`orta satıra kalan maksimum bütçe ≈ 221 px`).
  - Canlı ölçümde `"Son not:"` ve 2–3 satırlık `"Hedef:"` içeren gerçek bir kayıtta `SaveCard` yüksekliği **`269.0 px`** olmakta (`toplam içerik ≈ 400 px > 360 px`), hem `16:9` hem `20:9` ekranlarda alt `footer` satırını (`v1.22.0`) görünür alanın dışına (`y > 360`) itmektedir.
- **Düzeltme Önerisi:** `title_screen.gd:_refresh_card()` içinde `SaveCard` yazı boyutu/satır aralığını sıkılaştırın (`Hedef:` satırını `max_lines_visible = 2` + `OVERRUN_TRIM_ELLIPSIS` ile sınırlayın) ve başlık üst boşluğu/ayırıcı paylarını küçülterek orta satırın `<= 215 px` kalmasını sağlayın.

---

### `D4b-09` · [`P1`] [`GÖRSEL-UI`] Diyalog Seçim Kutusunun (`_place_choice_box`) Alt Ekran Sınırına Sıkıştırılmaması (3–4 Seçenekte Alt Taşma)
- **Konum:** `scripts/ui/hud_controller.gd:521-562` · `scenes/ui/hud.tscn:243-253`
- **Somut Kanıt:**
  - `SafeArea/Dialogue` `y = 24..189` konumundadır. `_on_choices_shown` her seçeneği `custom_minimum_size.y = 40` (`separation = 4`) olarak üretir; `_place_choice_box()` üstte yer bulamayınca (`above_y < sa.position.y + 4`) kutuyu `y = r.end.y + 6` (`~195..219`) koordinatına koyar fakat `sa.end.y` için hiçbir alt sınır/kaydırma uygulamaz.
  - Canlı `16:9` (`675×360`) ve `20:9` (`800×360`) testinde (`dlg_4choices_16x9.png`, `dlg_4choices_20x9.png`) 4 seçenekli kutu `[P: (130.0, 218.3), S: (540.0, 172.0)]` (`y_end = 390.3 > 360.0`) ölçüsüyle 4. seçeneği tamamen ekran dışına kesip dokunulmaz bırakmaktadır; 3 seçenekte dahi (`y_end ≈ 347`) mobil alt güvenli alan (`mb >= 16`) içine taşmaktadır.
- **Düzeltme Önerisi:** `_place_choice_box()` içinde `y + h > sa.end.y - 4.0` olduğunda buton yüksekliğini (`40 → 30 px`) daraltın, seçenekleri `ScrollContainer` içine sarın veya seçim aktifken `dialogue_panel.offset_top`'u yukarı çekin.

---

### `D4b-10` · [`P1`] [`GÖRSEL-UI`] Mobil `Atıl` Düğmesi, `SoulChargeRing`, `Jump` Çerçevesi ve Dar Güvenli Alan Ölçekleme Hataları
- **Konum:** `scripts/autoload/mobile_input_manager.gd:75` · `scripts/ui/hud_controller.gd:356-359, 625, 785-817, 1288-1323` · `scripts/ui/hud_touch_button.gd:6-10, 53-57` · `scenes/ui/hud.tscn:194-253`
- **Somut Kanıt:**
  1. **`MobileInputManager.control_name(&"dash")` metin uyumsuzluğu (`mobile_input_manager.gd:75`):** Dokunmatik HUD'a özel **`Atıl`** düğmesi (`btn_dash`) eklenmiş olmasına rağmen `control_name(&"dash")` hâlâ `"Sağda yana kaydır"` döndürür; eğitim ve ipucu metinleri ekrandaki `Atıl` düğmesini referans vermez.
  2. **`"Atıl"` etiketinin simge üstüne binmesi (`hud_controller.gd:785-796`, `hud_mobile_20x9_100_charging.png`):** `DashCaption` (`offset_top = -15, offset_bottom = -1`) `64×64` düğmenin içine çizildiği için `dash.png` figürünün ayağı ve alt halka çizgisiyle çakışır; `_tick_control_fade` (`OCCLUDED_ALPHA = 0.45`) sırasında arka plandaki taş dokusu üzerinde okunurluğu düşer.
  3. **`SoulChargeRing` düşük dolum kontrastı (`hud_controller.gd:805-816`, `hud_mobile_20x9_100_charging.png`):** Kılıç düğmesi (`attack.png`) basılı tutulurken `%1..%99` şarj halkası `Palette.PALE_LILAC` (`#AB98A9`) rengiyle tam `attack.png`'nin açık renkli çift dış çemberinin üstüne (`r = size*0.5 - 2.0`) çizildiği için şarj ilerleyişi düğme çerçevesinden güçlükle ayrılır.
  4. **Sağ-alt küme görsel tutarsızlığı ve dar güvenli alan taşması:** `btn_jump` (`assets/ui/jump.png`), `attack.png` ve `dash.png`'deki parlak fildişi dış halkaya sahip değildir. Ayrıca çentikli `16:9` ekranda `ml = mr = 56` güvenli alan daralmasında `safe_area.size.x = 528` olurken sabit `540 px` genişliğindeki `SafeArea/Dialogue` (`hud.tscn:249-251`) güvenli alandan taşar; `mt + mb > 64` ve `%120` düğme ölçeğinde `btn_dash` üstteki `JournalBtn` (`y=8..76`) alanına girer.
- **Düzeltme Önerisi:** `control_name(&"dash")` çıktısını `"Atıl"` olarak güncelleyin; `DashCaption`'ı düğme çemberinin hemen altına (`offset_top = 0..2` dış bant) veya simgeyi `4 px` yukarı kaydırarak temiz alana alın; `SoulChargeRing` dolum rengini `Palette.CRIMSON_BRIGHT` / `Palette.ATTENTION` geçişli yapıp daha koyu `VOID` alt halka (`width = 5.5`) üstüne çizin; `SafeArea/Dialogue` genişliğini `min(540, safe_area.size.x - 12)` ile sınırlayın.

---

### `D4b-11` · [`P2`] [`GÖRSEL-UI`] İki Kademeli `InteractGlow` Sisteminde Betik Sınıflandırma Boşluğu ve Düşük Ön-Plan/Arka-Plan Kontrastlı Nesneler
- **Konum:** `scripts/world/interact_glow.gd:21-42, 144-172, 447-455` · `scripts/world/room_transition.gd:84-102` · Canlı kareler `05`, `08`, `15`, `22`, `28`, `30`
- **Somut Kanıt:**
  - `pocket_watch_inspect.gd` `KIND_BY_SCRIPT` içinde `&"memory"` olmasına karşın `OPTIONAL_LORE_SCRIPTS` (`satır 21-25`) listesinde unutulduğu için 2. kademe sakin lila parıltı (`0.42×`, normal karışım, `alpha <= 0.35`) yerine 1. kademe toplamsal (`BLEND_MODE_ADD`, `1.1×`) hale alır. Tersine `keeper_controller.gd`, `shilda_garden_trust.gd`, `cracked_mirror.gd` ve `room_transition.gd` her iki listede de yer almadığı için uzaktan (`not _is_target and not _in_range`) `final_a = 0.0` ile tamamen halesiz kalır (`satır 450-454`). Ayrıca `interact_glow.gd:24,37,46,247` hâlâ emekli `awakening_seal_echo_recall.gd`, `valve.gd`, `page_pickup.gd` betiklerini referanslar.
  - **Düşük kontrastlı sahne öğeleri:** `05_awakening_s_room.png` (`x≈1795, y≈770` açık defter, arkasındaki kahverengi kitaplık rafıyla aynı tonda kamufle oluyor); `08_decay_greenhouse.png` (`x≈915, y≈600..800` koyu gölge düşman `#121018`, siyah alt duvar `#100d17` önünde kayboluyor); `15`, `22`, `28` numaralı karelerde koyu mor sarmaşıklar (`#3a1230`) üstündeki koyu bordo `soul_seal` mühürleri (`#661b2f`) çok düşük kontrastlı; `22_mirrors_gallery.png` (`x≈1535..1715, y≈360..400`) kutusuz gri `Beden: 0` sayacı mor vitray pencere üzerinde zor okunuyor; kapı üstü `[E] Geç` etiketleri (`room_transition.gd:84-102`) scrim kutusu olmadığı için sarmaşık/zincir dokularına karışıyor.
- **Düzeltme Önerisi:** `pocket_watch_inspect.gd`'yi `OPTIONAL_LORE_SCRIPTS`'e, zorunlu hikâye hedefi olan Shilda/ayna etkileşimlerini uygun kademeye ekleyin; `soul_seal` ve gölge düşmana ince açık kenar konturu (`rim highlight`), `Beden: 0` ve `DoorLabel` etiketlerine hafif yarı-saydam koyu scrim verin; `05_awakening_s_room`'daki defteri kitaplığın önünden yanındaki boş kaideye/zemine kaydırın.

---

### `D4b-12` · [`P2`] [`AI-SLOP`] Portrelerde (`portrait_*.png`) Işık Sızıntısı, Arka Plan/Stil Uyumsuzluğu, `portrait_unknown` Siluet Tutarsızlığı ve Madalyon Kırpması
- **Konum:** `assets/portraits/portrait_*.png` · `scripts/ui/portrait_medallion.gd:10-14, 33-36`
- **Somut Kanıt:**
  - `portrait_noroi_sad.png`: `portrait_noroi.png` (`RGB(34,27,39)` erik zemin) ile kıyaslandığında zemin `RGB(26,24,31)` soğuk griye kaymış ve sağ kulak kepçesi/saç tellerinde (`x≈400..455, y≈225..310`) parlayan kırmızı gözden sıçramış **pembe-kırmızı AI boya sızıntısı** var; her iki Noroi portresinde de saçın tepe kısmı `y = 0` sınırında düz kesilmiş.
  - `portrait_unknown.png` (`???` / adı henüz bilinmeyen Shilda): Dış konturda kalın beyaz-lila airbrush **hale artığı** bulunuyor (dairesel madalyonun alt yayında sert biçimde kesiliyor, `dlg_portrait_unknown.png`) ve başındaki çiçek/yaprak süsü karakterin **sol** şakağında (izleyiciye göre sağda, yapraklı dal şeklinde); oysa gerçek `portrait_shilda{,_sad,_stern}.png` portrelerinde kırmızı zambak ve iki püskül karakterin **sağ** şakağındadır (izleyiciye göre solda, 3/4 profil).
  - `portrait_shilda{,_sad,_stern}.png`: Üç varyant kendi aralarında çok temiz ve tutarlıdır; ancak sol kenardaki kırmızı zambak yaprağı (`x≈14/512`) dairesel madalyonun (`portrait_medallion.gd`) sol iç halkasına değerek ucundan kırpılmakta ve sol-alt saç zinciri `x = 0`'da kesilmektedir.
  - `portrait_x.png`: Çizgisel tarama (`cross-hatching`) stili ve `RGB(25,28,37)` lacivert zemini, Shilda/Noroi'nin yumuşak dijital boyama stilinden ayrışmaktadır.
- **Düzeltme Önerisi:** `portrait_unknown.png` siluetini doğrudan yeni `portrait_shilda.png`'nin karartılmış/yüzsüz türevi olarak üretip aşırı dış haleyi temizleyin; `portrait_noroi_sad.png` kulağındaki kırmızı sızıntıyı ve arka plan tonunu (`#221B27`) düzeltin; Shilda portrelerinde madalyon kırpmasını önlemek için `%6` iç boşluk (`padding`) bırakın.

---

### `D4b-13` · [`P2`] [`AI-SLOP`] Sinematiklerde (`cs01`, `cs02`, `cs04`) AI Mekanik/Süreklilik Hataları, `640×360` Çözünürlük Bulanıklığı ve `CinematicOverlay` Güvenli Alan Eksikliği
- **Konum:** `assets/cinematics/cs01_awakening_rift.png`, `cs02_shilda_garden.png`, `cs04_night_1927.png` (`.ogv` dahil) · `scripts/ui/cinematic_overlay.gd:263-280, 311-368`
- **Somut Kanıt:**
  - `cs01_awakening_rift.png`: Ön plandaki cep saatinin kadranında hiç rakam yok; açık kapağı (`x≈130..242, y≈292..342`) kasaya menteşeyle bağlanmadan perspektifi kayık ve saat yüzünden küçük biçimde taş zeminde yatıyor (benzer şekilde `13_library_clockroom.png` içindeki iki duvar saatinin kadranında da akrep/yelkovan bulunmuyor).
  - `cs02_shilda_garden.png`: Shilda'nın kırmızı zambak tokası portrelerin ve `cs04`'ün tersine başının **sol** yanına geçmiş ve kıyafeti siyah-altın dik yakalı elbise yerine bordo-beyaz dantelli farklı bir elbiseye dönüşmüş; Noroi de oyun içi beyaz pelerinli sprite yerine `cs01`, `cs02`, `cs03` karelerinde üç farklı siyah ceket/palto giyiyor.
  - `cs04_night_1927.png`: Kapıdaki demir kilit çarkının (`x≈330..415, y≈188..288`) sağ-üst (`saat 1:30`) dış tutamağını merkeze bağlayan **iç jant kolu (spoke) tamamen eksik**, `saat 3:00` dış tutamağı ise yok.
  - **Çözünürlük & Mobil Güvenli Alan:** Dört `.png` ve `.ogv` dosyasının tamamı `640×360` (`360p`) çözünürlüktedir; `1080p` ekranda `TEXTURE_FILTER_LINEAR` ile `3×` büyütüldüğünde çizgiler yumuşayıp bulanıklaşmaktadır. Ayrıca `cinematic_overlay.gd:311-368` `DisplayServer.get_display_safe_area()` inset'lerini okumadığı için sağ üstteki `Geç` düğmesi (`offset_right=-16, offset_top=12`) ve alttaki `SubtitleScrim` (`offset_bottom=-10`), çentikli/delikli `20:9` telefonlarda ekran kesiklerine yakındır.
- **Düzeltme Önerisi:** `cs01` saat kapağı, `cs02` toka/elbise yönü ve `cs04` çark kolunu rötuşlayıp sinematikleri en az `1280×720` çözünürlükte dışa aktarın; `CinematicOverlay` içindeki `SkipButton` ve `SubtitleScrim` konumlarına `SafeArea` kenar paylarını ekleyin.

---

### `D4b-14` · [`P2`] [`GÖRSEL-UI`] Piksel-Sanat Sahne Dokusu Üzerinde Bulanık Yumuşak-Daire (`Sis/Bulut`), Düz `Line2D` (`Perde`) ve Farklı Karakter Piksel Ölçekleri
- **Konum:** Canlı kareler `09`, `20`, `25`, `27`, `30` (`assets/characters/`, zehirli sis ve perde düğümleri)
- **Somut Kanıt:**
  - `09_decay_shilda_wall.png` (`x≈600..1460, y≈390..830`), `20_experiment_quarantine.png` (`x≈1400..1920, y≈360..815`) ve `27_core_threshold.png` (`x≈1310..1920, y≈380..800`): Bulut/sis engelleri keskin piksel sanatı üzerinde onlarca yumuşak kenarlı bulanık daire lekesiyle çizilmekte ve taş zemin karolarının (`y = 800..840`) içine taşmaktadır.
  - `30_core_bloom_garden.png` (`x≈865..945, y≈460..800`): `"Perde"` engeli `25_mirrors_shrine.png`'deki piksel-sanat zincir bariyerinden farklı olarak 3 adet ince düz kırmızı vektör çizgisi (`Line2D`) halinde durmakta ve `y≈460`'ta boşlukta kesilmektedir.
  - `25_mirrors_shrine.png` (`x≈705..790, y≈608..800`): Mor gölge karakter büyük kafalı "chibi" oranlarına sahipken yanındaki Noroi (`x≈450`) normal oranda, Shilda'nın dünya sprite'ı (`04`, `10`, `12`, `23`, `24`) ise çok daha ince pikselli uzun illüstratif orandadır.
- **Düzeltme Önerisi:** Sis parçacıklarını pikselli/dithered doku ile `y <= 800` zemin üstünde sınırlandırın ve `30_core_bloom_garden` perdesinde `25_mirrors_shrine`'daki piksel-sanat bariyer dokusunu kullanın.

---

## 3. 31/31 Canlı Oda Görsel Kontrol Tablosu

| # | Dosya (`ROOM_ORDER`) | HUD Başlığı | Durum | Görsel Gözlem & Somut Kanıt (`1920×1080` px) |
|---|---|---|---|---|
| 01 | `01_awakening.png` (`awakening`) | `ODA 01 · Uyanış` | Geçti (Temiz) | Prop yerleşimi, zemin hizası, Noroi ve HUD temiz (`UYANIŞ ODASI` kartı soluyor). |
| 02 | `02_awakening_balcony.png` (`awakening_balcony`) | `ODA 02 · Gözlem Balkonu` | **HATA (`D4b-04`)** | `[Gözlem Balkonu]` koyu etiket kutusu (`x≈400..800, y≈583..643`) Noroi'nin başını tamamen örtüyor (karakter başsız görünüyor). |
| 03 | `03_awakening_passage.png` (`awakening_passage`) | `ODA 03 · Kırık Geçit` | **HATA (`D4b-05`)** | Sağda (`x≈1555, y≈630..800`) mavi halka sütunu ile üç kollu şamdan doğrudan üst üste çakışıyor. |
| 04 | `04_awakening_vigil.png` (`awakening_vigil`) | `ODA 04 · Nöbet Odası` | **HATA (`D4b-05`)** | Shilda sağ ekran kenarında (`x≈1830..1920`) yarı kesik ve asası şamdanla çakışıyor; ortadaki açık defter (`x≈900, y≈765`) havada duruyor. |
| 05 | `05_awakening_s_room.png` (`awakening_s_room`) | `ODA 01A · S.'nin Odası` | **HATA (`D4b-11`)** | Sağ alttaki açık defter (`x≈1795, y≈770`) arkasındaki kitaplık alt rafının üstüne binip aynı kahverengi tonda kamufle oluyor. |
| 06 | `06_decay_vines.png` (`decay_vines`) | `ODA 05 · Sarmaşık Yolu` | **HATA (`D4b-04`)** | `[Lanet İzi]` kutusu (`x≈415..670, y≈660..720`) Noroi'nin göğsü ve beyaz pelerininin üstüne biniyor. |
| 07 | `07_decay_weight.png` (`decay_weight`) | `ODA 06 · Ağırlık Salonu` | **HATA (`D4b-04`)** | `[Taşı Sıfırla]` kutusu (`x≈426..712, y≈582..641`) Noroi'nin başını tamamen örtüyor; altında görünür prop olmadan dev sarı hale var. |
| 08 | `08_decay_greenhouse.png` (`decay_greenhouse`) | `ODA 07 · Sera` | **HATA (`D4b-05`, `D4b-11`)** | Ortadaki koyu gölge düşman (`x≈915, y≈600..800`) siyah duvar şeridi önünde neredeyse görünmez; sağ kenarda (`x≈1860`) saksı, mezar taşı ve kristal iç içe. |
| 09 | `09_decay_shilda_wall.png` (`decay_shilda_wall`) | `ODA 08 · Çatlak Duvar` | **HATA (`D4b-04`, `D4b-14`)** | `[Kan Dikeni]` kutusu (`x≈432..709, y≈634..693`) Noroi'nin yüzüne/pelerinine biniyor; bulanık kırmızı sis daireleri piksel sanatıyla uyumsuz ve zemine (`y>800`) taşıyor. |
| 10 | `10_decay_garden.png` (`decay_garden`) | `ODA 09 · Solmuş Bahçe` | Uyarı (`D4b-11`) | Kompozisyon temiz; sol kapı üstü kutusuz `Çatlak Duvar / [E] Geç` yazısı sütun dokusu üstünde. |
| 11 | `11_library_hall.png` (`library_hall`) | `ODA 10 · Hafıza Kütüphanesi` | **HATA (`D4b-03`, `D4b-05`)** | Solda havada kesik dev arka plan kitap yığını (`x≈240..405, y≈530..705`); iki etkileşimli prop (`x≈1255` kitap, `x≈1770` çiçek, `y≈705`) **~80 px havada**; `Arşivci` yazısı fenerle çakışıyor. |
| 12 | `12_library_witness.png` (`library_witness`) | `ODA 11 · Üç Tanık` | **HATA (`D4b-03`, `D4b-05`)** | Dev cep saati (`x≈625..755, y≈670..802`) **zemine gömülü**; sağda Shilda tam şamdanın üstünde (`x≈1525..1755`, mumlar başından çıkıyor); solda havada kesik kitap yığını. |
| 13 | `13_library_clockroom.png` (`library_clockroom`) | `ODA 12 · Saatler Odası` | **HATA (`D4b-03`, `D4b-04`, `D4b-13`)** | İki sarkaçlı duvar saatinin (`x≈750, 1325`) kadranı tamamen boş (akrep/yelkovan yok); sağ kenarda `x≈1905..1920` kutulu etiket yarı kesik; solda havada kesik kitap yığını. |
| 14 | `14_library_page.png` (`library_page`) | `ODA 13 · Unutulmuş Sayfa` | **HATA (`D4b-03`)** | Sol kapının sağında `library/front.png` kaynaklı havada kesik dev kitap yığını (`x≈240..405, y≈530..705`). |
| 15 | `15_library_forbidden_wing.png` (`library_forbidden_wing`) | `ODA 14 · Yasak Kanat` | **HATA (`D4b-03`, `D4b-05`, `D4b-06`, `D4b-11`)** | **Noroi doğrudan koyu Shilda siluetinin üstüne doğmuş (`x≈370..580`)**; kırmızı mühür şamdana biniyor (`x≈1480`); tavan zinciri `Kanat` başlığına değiyor; mor sarmaşık üstü mühürler düşük kontrastlı. |
| 16 | `16_experiment_cells.png` (`experiment_cells`) | `ODA 15 · Gözlem Hücreleri` | **HATA (`D4b-03`, `D4b-05`)** | Solda mezar taşı (`x≈240..425, y≈535..705`) **~95 px havada asılı**; sağda hücre kapısı numune tankının tam önüne binmiş (`x≈1345..1540`). |
| 17 | `17_experiment_intake.png` (`experiment_intake`) | `ODA 16 · Kabul Odası` | **HATA (`D4b-03`, `D4b-05`)** | Solda aynı **~95 px havada asılı mezar taşı**; sağ-ortada (`x≈1318, y≈740`) çerçevesiz fotoğraf (`Askıdaki Palto`) karanlık boşlukta havada duruyor. |
| 18 | `18_experiment_circuit.png` (`experiment_circuit`) | `ODA 17 · Yankı Devresi` | **HATA (`D4b-03`, `D4b-04`)** | Solda **~95 px havada asılı mezar taşı**; `[Yankı Sunağı · E: kaydet]` kutusu (`x≈1119..1700, y≈523..595`) sağdaki şamdanın mum alevlerini kapatıyor. |
| 19 | `19_experiment_authority.png` (`experiment_authority`) | `ODA 18 · Yetki Masası` | **HATA (`D4b-03`, `D4b-05`)** | Solda **~95 px havada asılı mezar taşı**; `"Masadaki yetki dosyasını oku"` hedefine rağmen masa yok, dosya (`x≈1110, y≈790`) çıplak taş zeminde; düşman şamdan önünde. |
| 20 | `20_experiment_quarantine.png` (`experiment_quarantine`) | `ODA 19 · Karantina Mahzeni` | **HATA (`D4b-03`, `D4b-05`, `D4b-14`)** | Solda **~95 px havada asılı mezar taşı**; sağda bulanık kırmızı sis içinde şamdan ve ikinci mezar taşı çakışıyor (`x≈1530..1710`); Noroi yanında yerde dik duran dev pano (`x≈540`). |
| 21 | `21_mirrors_reverse.png` (`mirrors_reverse`) | `ODA 20 · Ayna Geçidi` | **HATA (`D4b-03`)** | Sağdaki mezar taşı + ayna kırığı kümesi (`x≈1440..1800, y≈370..745`) zeminden **~60–95 px havada asılı**. |
| 22 | `22_mirrors_gallery.png` (`mirrors_gallery`) | `ODA 21 · Bedenler Galerisi` | **HATA (`D4b-03`, `D4b-11`)** | Sağda aynı **havada asılı mezar taşı kümesi**; vitray önünde kutusuz düşük kontrastlı `Beden: 0` (`x≈1535..1715, y≈360..400`); mor sarmaşık üstü mühür düşük kontrastlı. |
| 23 | `23_mirrors_unbroken.png` (`mirrors_unbroken`) | `ODA 22 · Kırılmayan Ayna` | **HATA (`D4b-03`, `D4b-04`, `D4b-05`)** | Sağda **havada asılı mezar taşı kümesi**; mavi sütun (`x≈912..950, y≈760..845`) **zeminin 45 px altına taşıyor**; `[Yankı Sunağı]` kutusu Noroi saçı ve sunak tepesine değiyor. |
| 24 | `24_mirrors_labyrinth.png` (`mirrors_labyrinth`) | `ODA 23 · Yansıma Labirenti` | **HATA (`D4b-03`, `D4b-06`)** | Ters ayna platformu HUD hedef yazısına (`x≈865..1215, y≈155..200`), tavan cam kırığı `Labirenti` başlığına biniyor; `y≈425` çizgisi kapı etiketini kesiyor; mezar taşının sol yarısı uçurumda havada. |
| 25 | `25_mirrors_shrine.png` (`mirrors_shrine`) | `ODA 24 · Ayna Tapınağı` | **HATA (`D4b-03`, `D4b-06`, `D4b-14`)** | Tavan ayna kırığı doğrudan `ODA 24 · Ayna` başlığının arkasında (`x≈860..1000, y≈5..160`); sağda havada mezar taşı + önünde zincir perde; ortada chibi oranlı mor gölge sprite (`x≈750`). |
| 26 | `26_mirrors_1927.png` (`mirrors_1927`) | `ODA 25 · 1927 Gecesi` | **HATA (`D4b-03`, `D4b-05`)** | Sağdaki mezar taşının `x>1500` kısmı **~95 px havada asılı**; Noroi önündeki mor silindir (`x≈512..550, y≈738..816`) zemin karolarının içine taşmış. |
| 27 | `27_core_threshold.png` (`core_threshold`) | `ODA 26 · Son Eşik` | Uyarı (`D4b-14`) | Sağda bulanık yumuşak-daire sis kümeleri (`x≈1310..1920`) piksel sanatıyla stil uyumsuz; sol sunak kapıyla kısmen örtüşüyor. |
| 28 | `28_core_seal_chamber.png` (`core_seal_chamber`) | `ODA 27 · Mühür Odası` | **HATA (`D4b-03`, `D4b-11`)** | Sağ zambak tarhı (`x≈1440..1800, y≈740`) **~60 px havada**; duvar önünde üç zambak/basamak kümesi (`y≈535..675`) desteksiz havada; mor sarmaşık üstü 3 mühür düşük kontrastlı. |
| 29 | `29_core_memory_vault.png` (`core_memory_vault`) | `ODA 28 · Hafıza Kasası` | **HATA (`D4b-03`, `D4b-06`)** | Tavan zinciri doğrudan `ODA 28 · Haf` başlığının arkasında (`x≈795..1005, y≈0..155`); sağ zambak tarhı ve 3 duvar zambak kümesi **havada asılı**; sol sütun mumlu sunağın önünde. |
| 30 | `30_core_bloom_garden.png` (`core_bloom_garden`) | `ODA 29 · Çiçek Bahçesi` | **HATA (`D4b-11`, `D4b-14`)** | Ortadaki `"Perde"` (`x≈865..945, y≈460..800`) 3 düz `Line2D` çizgisinden ibaret ve `y≈460`'ta boşlukta bitiyor; tavan sarmaşığı başlık sağ elmasına değiyor; iki küçük çiçek siyah duvarda kayboluyor. |
| 31 | `31_core.png` (`core`) | `ODA 30 · Çekirdek` | **HATA (`D4b-03`, `D4b-05`)** | Tavan zinciri (`x≈895..1255, y≈330..570`) **kızıl tutulma gökyüzünün ortasından boşlukta sarkıyor**; `Çekirdek Kristali` arka mum kümesiyle çakışıyor; sağ zambak tarhı **~60 px havada**. |

---

## 4. Portreler (`7/7`) ve Sinematikler (`4/4`) Görsel Kontrol Tablosu

| Tür | Dosya | Boyut / Biçim | Durum | Görsel Gözlem & AI-Slop / Kırpma Kanıtı |
|---|---|---|---|---|
| Portre | `assets/portraits/portrait_shilda.png` | `512×512` RGBA (`#221B27`) | Uyarı (`D4b-12`) | Anatomi/çizim çok temiz; sol zambak yaprağı (`x≈14`) dairesel madalyon sol iç halkasına değip ucundan kırpılıyor, alt-sol saç zinciri `x=0`'da kesik. |
| Portre | `assets/portraits/portrait_shilda_sad.png` | `512×512` RGBA (`#221B27`) | Uyarı (`D4b-12`) | `portrait_shilda` ile piksel-hizalı temiz gözyaşı/kaş varyantı; aynı sol zambak madalyon kenar kırpması. |
| Portre | `assets/portraits/portrait_shilda_stern.png` | `512×512` RGBA (`#221B27`) | Uyarı (`D4b-12`) | `portrait_shilda` ile piksel-hizalı temiz sert bakış varyantı; aynı sol zambak madalyon kenar kırpması. |
| Portre | `assets/portraits/portrait_noroi.png` | `512×512` RGBA (`#221B27`) | Uyarı (`D4b-12`) | Temiz çizim ve kırmızı nişangâh gözü; ancak saç tepesi `y=0` boyunca düz kırpılmış. |
| Portre | `assets/portraits/portrait_noroi_sad.png` | `512×512` RGBA (`#1A181F`) | **HATA (`D4b-12`)** | Zemin `#1A181F` griye kaymış; sağ kulak kepçesinde (`x≈400..455, y≈225..310`) kırmızı gözden sıçramış **pembe-kırmızı AI ışık sızıntısı** var; saç `y=0`'da düz kesik. |
| Portre | `assets/portraits/portrait_unknown.png` | `512×512` RGBA (`#16111E`) | **HATA (`D4b-12`)** | Kalın beyaz-lila airbrush **hale artığı** madalyonun alt yayında sert kesiliyor; çiçek/yaprak süsü gerçek Shilda portrelerinin ters tarafında (karakterin sol şakağında). |
| Portre | `assets/portraits/portrait_x.png` | `512×512` RGBA (`#191C25`) | Uyarı (`D4b-12`) | Anatomik hata yok; mürekkep tarama (`cross-hatching`) stili ve `#191C25` lacivert zemini diğer portrelerin yumuşak boyama stilinden farklı. |
| Sinematik | `assets/cinematics/cs01_awakening_rift.png` (+ `.ogv`) | `640×360` RGB + Theora `5.00s` | **HATA (`D4b-13`)** | Cep saatinin kadranında rakam yok ve açık kapağı (`x≈130..242, y≈292..342`) menteşesiz/perspektifi bozuk; Noroi'nin eli (4 görünür parmak) temiz; `360p` büyütme bulanıklığı. |
| Sinematik | `assets/cinematics/cs02_shilda_garden.png` (+ `.ogv`) | `640×360` RGB + Theora `5.00s` | **HATA (`D4b-13`)** | El anatomileri temiz; ancak Shilda'nın kırmızı zambak tokası portrelerin/cs04'ün ters yönünde (sol şakakta) ve elbisesi farklı; Noroi'de oyun içi beyaz pelerin yok; `360p`. |
| Sinematik | `assets/cinematics/cs03_subject_14.png` (+ `.ogv`) | `640×360` RGB + Theora `4.42s` | **HATA (`D4b-07`, `D4b-13`)** | Noroi'nin siyah pelerin eteğinde (`x≈380..398, y≈306..328`) unutulmuş **`"|A"` AI sanatçı imzası**; arka aynada Noroi'nin baş yansıması yok; saç `y=0`'da hafif kesik; `360p`. |
| Sinematik | `assets/cinematics/cs04_night_1927.png` (+ `.ogv`) | `640×360` RGB + Theora `3.96s` | **HATA (`D4b-13`)** | Shilda'nın iki eli de 5'er parmakla temiz; fakat kapıdaki vana çarkının (`x≈330..415, y≈188..288`) `saat 1:30` tutamağının **iç jant kolu (spoke) eksik** ve `saat 3:00` tutamağı yok; `360p`. |
