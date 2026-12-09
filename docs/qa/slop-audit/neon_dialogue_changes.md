# Neon Tüm Oyun Diyalog & Anlatı Doğallık Denetimi (`v1.20.8` → çalışma kopyası)

> **Model:** `gemini-4-neon` (`thought_level: high`) · **Çalışanlar:** N1 (`antigravity`), N2 (`antigravity_2`), N3 (`antigravity_3`) · **Taban:** `HEAD e1d9901` (`v1.20.8`)

## Genel Özet

- **Taranan toplam dosya:** 170 (oyuncu metni içeren 128 dosya: 21 JSON + 47 oda `.tscn` + 60 `.gd`)
- **Denetlenen toplam metin satırı / alanı:** 1.904 (`N1`: 542, `N2`: 402, `N3`: 960)
- **Değiştirilen toplam satır/alan:** **152** (`57` benzersiz dosyada)
  - **Hata:** 49 (dilbilgisi, yazım, deyim hatası, mekanik/özne tersliği, `>90` karakter veya `>2` cümle ihlali, `MAX_HINT=70` aşımı)
  - **Tutarsızlık:** 27 (1995/S.→Shilda erken sızıntıları, isim sahnesi öncesi `"Shilda"`, `mirrors_gallery` 12 önceki ölüm kanonu, kaldırılmış dövüş/tek çıkış seçimi kalıntısı, bulmaca yön/sıra uyuşmazlığı)
  - **Doğallık:** 76 (terapi dili, rom-com/tsundere atışmaları, melodram, yapay aforizma ve çeviri kokusu temizliği)
- **Bilinçli olarak dokunulmayan satır / alan:** 1752 (halihazırda kısa, somut, atmosferik veya test/kanon kilitli metinler; ör. `final_sequence.gd` içindeki 19 kilitli satır ve 12 satırlık Shilda isim sahnesi).

### Otomatik Doğrulama (`C:\tb\trr118`, `TORIMON_TEST=1`)

1. **Çapraz Python kontrolü:** 21/21 JSON hatasız ayrıştırıldı (`0` `Shilda` ham etiketi, `0` JSON tekrarı, `0` dengesiz `.tscn` tırnağı, `git diff` yalnızca metin satırları).
2. **Tam denetim paketi (`Run-Audit.ps1`, 65 betik):** 62/65 tam PASS; yalnız `m1_stress` (`cracked_wall.gd:79`) ve `phase3_rooms` (`story_beat.gd:168`) sabit test alt-dizgisi nedeniyle 1'er uyarı verdi + `e2e_runner` 54/55 PASS (yalnız `HEAD` `export_presets.cfg:12`'deki önceden mevcut `T1-F32` sürüm dosya adı uyuşmazlığı).
3. **Son düzenlemeler sonrası hedefli yeniden koşu (14/14 PASS, `failures=0`):**
   - `m1_stress_audit.gd` — **PASS** (`rc=0`)
   - `phase3_rooms_audit.gd` — **PASS** (`rc=0`)
   - `dialogue_lint_audit.gd` — **PASS** (`failures=0`)
   - `dialogue_data_audit.gd` — **PASS** (`rc=0`)
   - `lore_canon_audit.gd` — **PASS** (`failures=0`)
   - `story_fill_audit.gd` — **PASS** (`rc=0`)
   - `story_flags_audit.gd` — **PASS** (`rc=0`)
   - `final_sequence_audit.gd` — **PASS** (`failures=0`)
   - `keeper_naming_audit.gd` — **PASS** (`rc=0`)
   - `ui_header_portrait_audit.gd` — **PASS** (`rc=0`)
   - `softlock_phase0_audit.gd` — **PASS** (`rc=0`)
   - `clue_solvability_audit.gd` — **PASS** (`rc=0`)
   - `backtrack_nooks_audit.gd` — **PASS** (`failures=0`)
   - `fix1_p0_audit.gd` — **PASS** (`rc=0`)

---

## Bölüm 1: Uyanış · Çürüme · Kütüphane (`N1` — 38 değişiklik)

| Dosya:satır | Kategori | Eski | Yeni | Gerekçe |
|---|---|---|---|---|
| `data/dialogue/awakening_vigil.json:21` | Doğallık | Koruyorum. Kovmak değil bu, ama sana öyle görünebilir. | Koruyorum. Uzak durman daha iyi. | Aşırı açıklama yapan AI kalıbı temizlendi; Shilda'nın mesafeli ve kuru üslubuna sıkılaştırıldı. |
| `data/dialogue/decay_cistern.json:11` | Doğallık | Sayfayı göğsüme koyuyorum. Gerisini su tutsun, ben yeterince unuttum. | Sayfayı cebime alıyorum. Gerisi suda kalsın, yeterince şey unuttum. | Yapay/melodramatik çeviri kokusu ("göğsüme koyuyorum") Noroi'nin somut üslubuna çevrildi. |
| `data/dialogue/decay_cistern.json:20` | Doğallık | Bilmiyorum. Bir şey aradığımı biliyorum ama ne olduğunu bilmiyorum. | Bilmiyorum. Bir şey arıyorum ama ne olduğunu çıkaramıyorum. | Tek satırda üç kez "biliyorum/bilmiyorum" tekrarı giderildi. |
| `data/dialogue/decay_garden.json:9` | Doğallık | Bu bahçe sana benziyor. Sessiz ama dikenli. | Bankın önündeki çiçekler hâlâ taze. Buraya arada uğruyorsun. | Rom-com/AI klişesi yerine Noroi'ye yakışan somut bir gözlem yazıldı. |
| `data/dialogue/decay_garden.json:10` | Doğallık | Yeter. Daha fazla iltifat kaldıramam. | Alışkanlık. Bazen biraz sessizlik gerekiyor. | Anime-tsundere / rom-com klişesi kaldırılarak Shilda'nın yorgun, kuru sesine çekildi. |
| `data/dialogue/decay_greenhouse.json:18` | Doğallık | İkisi de. Bakmayı hiç bırakmadım, sen fark etmedin. | İkisi de. Ben hep buralardaydım, sen yeni fark ettin. | Çeviri kokulu "Bakmayı hiç bırakmadım" ifadesi doğal Türkçeye düzeltildi. |
| `data/dialogue/decay_greenhouse.json:22` | Doğallık | Biri bana sulamayı öğretmişti. Sonra bırakmayı da öğretti. | Yıllardır buradayım. Çiçeklerden başka ilgilenecek ne vardı? | Yapay şiirsel aforizma ("X'i öğretti, sonra bırakmayı da öğretti") yerine somut, kuru Shilda repliği yazıldı. |
| `data/dialogue/library_clockroom.json:14` | Tutarsızlık | 1995. Girdiğim yıl. | 1995… Bu yıl bana tanıdık geliyor ama çıkaramıyorum. | Zaman çizelgesi hatası (BUG-004): Noroi 1995'in kendi giriş yılı olduğunu altı oda sonra `experiment_intake`'te öğrenir. |
| `data/dialogue/library_clockroom.json:29` | Doğallık | Sana hiç kızmadım. Kendime kızıyordum, sen de yanlış yerdeydin. | Sana değildi. Sadece burada birini daha görmek istemedim. | Terapi dili ("Kendime kızıyordum, sen de yanlış yerdeydin") yerine Shilda'nın savunmacı ve kısa üslubu kullanıldı. |
| `data/dialogue/library_forbidden_wing.json:9` | Doğallık | Şimdi buradasın. Satırdan fazlasısın. | Adının yazdığı sayfa hâlâ bu raflarda mı? | Yapay motivasyon/terapi klişesi kaldırıldı; Noroi'nin doğrudan merakına çevrildi. |
| `data/dialogue/library_forbidden_wing.json:10` | Doğallık | Bunu söyleyen ilk kişi sensin. | Baksan da bulamazsın. Çoğu sayfa çoktan boşaldı. | Melodramatik/rom-com yanıtı kaldırılarak atmosfere ve Shilda'ya uygun gerçekçi yanıt yazıldı. |
| `data/dialogue/library_reading_cell.json:10` | Doğallık | Bu kadar sabırla saymak, ya bir şeyi bekleyenin ya da ondan kaçanın işi. | Aylarca durmadan saymış. Zamanı elinden kaçırmak istememiş. | Noroi'ye uymayan felsefi AI şablonu ("ya X'in ya da Y'nin işi") somut gözleme çevrildi. |
| `data/dialogue/library_reading_cell.json:23` | Doğallık | Kim yazdıysa, biri gelsin istemiş. | Kâğıt hâlâ düz, kenarı kıvrılmamış. Notu kimse almamış. | Bir önceki satırla ("okunmasını isteyen biri vardı") anlam tekrarını önleyen somut fiziksel detay eklendi. |
| `data/dialogue/library_upper_stacks.json:9` | Doğallık | Sana inanıyorum. Biraz da korkarak. | Sana inanıyorum. Ama buradan hâlâ emin değilim. | Aforizma kurulumuna zemin hazırlayan yapay tını Noroi'nin gerçekçi temkinliliğine çevrildi. |
| `data/dialogue/library_upper_stacks.json:10` | Doğallık | Korkunun yarısı akıldır, ondan vazgeçme. | İyi yapıyorsun. Burada dikkatsiz olan fazla dayanmaz. | Bilge hayat dersi veren AI klişesi ("Korkunun yarısı akıldır") kaldırıldı. |
| `scenes/rooms/awakening.tscn:207` | Doğallık | Noroi\ | Taze bir kırmızı çiçek, bu odadaki tek taze şey. | Noroi\ |
| `scenes/rooms/awakening_balcony.tscn:47` | Doğallık | Noroi\ | Gözümde bir şimşek çaktı: beyaz önlüklü, yüzü kazınmış biri emir veriyor. | Noroi\ |
| `scenes/rooms/awakening_balcony.tscn:168` | Doğallık | Shilda\ | Anne… Bu kelime içimde bir yere çarptı, sonra sustu. | Shilda\ |
| `scenes/rooms/awakening_bellroom.tscn:55` | Hata | Dokunursam ölürüm; bedenim plakada çan tutar. | Dikene dokunursam ölürüm; bedenim plakayı basılı tutar. | Bozuk Türkçe ve mekanik anlatım ("plakada çan tutar") düzeltildi. |
| `scenes/rooms/awakening_bellroom.tscn:206` | Tutarsızlık | Çanlar ters sırayla çalacak. Çan plakası bedensiz kalırsa ses çıkmaz. | Çanlar bu kez başka sırayla çalacak. Çan plakası bedensiz kalırsa ses çıkmaz. | Mekanik uyuşmazlığı: `BellShrine` (`gun, yas, gece`), `EchoTrial` ise (`gece, gun, yas`) — ters sıra değil, kaydırılmış farklı sıra. |
| `scenes/rooms/awakening_bellroom.tscn:208` | Tutarsızlık | Çanlar ters sırada da çaldı. Plakada ağırlık kaldıkça ses kesilmiyor. | Çanlar yeni sırada da çaldı. Plakada ağırlık kaldıkça ses kesilmiyor. | `EchoTrial` ödül metni de gerçek sınav sırasıyla (`gece, gun, yas`) uyumlu hale getirildi. |
| `scenes/rooms/awakening_passage.tscn:223` | Hata | Noroi\ | Önce halkalarla kilidi aç, sonra bedenimi basamağa bırak. | Noroi\ |
| `scenes/rooms/awakening_s_room.tscn:83` | Doğallık | Noroi\ | Duvara geri dönüş köşelerinden topladığım kayıtlar yazılmış. | Noroi\ |
| `scenes/rooms/awakening_s_room.tscn:123` | Hata | Kayıt\ | Gözlem: “Bugün biri cama el koydu. Ben değildim.” S. | Kayıt\ |
| `scenes/rooms/awakening_s_room.tscn:123` | Hata | Noroi\ | Sekiz köşe, sekiz kayıt. S.'nin hepsi bu odaya çıkıyor. | Noroi\ |
| `scenes/rooms/decay_catacombs.tscn:231` | Doğallık | Shilda\ | Çiçek, elim kıpırdadı. Bunu nereden biliyorum? | Shilda\ |
| `scenes/rooms/decay_cistern.tscn:154` | Hata | Diken durdu; tahliye plakası bedeni tutuyor. | Diken durdu; beden tahliye plakasını tutuyor. | Ters özne-nesne hatası: plakayı basılı tutan şey bedendir, plaka bedeni tutmaz. |
| `scenes/rooms/decay_rootworks.tscn:298` | Hata | Su, kök, çiçek. Defter sana açıldı. | Su, kök, çiçek. Bahçıvanın defteri açıldı. | `sequence_shrine.gd` bu satırı `Noroi` ağzından söyler; Noroi'nin kendine "sana" demesi düzeltildi. |
| `scenes/rooms/decay_rootworks.tscn:301` | Tutarsızlık | Önce su, sonra kök, en son çiçek. Kapıyı taş, beden ve sal üstündeki levha birlikte tutar. | Önce su, sonra kök, en son çiçek. Kapıyı taş, beden ve yukarıdaki levha birlikte tutar. | Konum çelişkisi: `RootHighPlate` salın üstünde değil, yukarıdaki çıkıntıdadır (`RecordRoot2` ile uyumlu). |
| `scenes/rooms/decay_shilda_wall.tscn:88` | Tutarsızlık | Noroi\ | Duvarda aynı boyda parmak izleri. Hepsi yukarı uzanıyor. | Noroi\ |
| `scenes/rooms/decay_weight.tscn:174` | Hata | Sürgü taşı tutuyor ama kapı bir beden daha istiyor. Plakada ölürsem bedenim kalır. | Taş bir plakayı tutar, kapı bir ağırlık daha istiyor. Burada ölürsem bedenim kalır. | Ters/bozuk mekanik anlatım ("Sürgü taşı tutuyor") gerçek bulmaca işleyişine göre düzeltildi. |
| `scenes/rooms/decay_weight.tscn:175` | Hata | Dikenli plaka durdu. Beden onu basılı tutuyor. | Diken durdu. Beden plakayı basılı tutuyor. | Plaka dikenli değil; diken ile plaka ayrıştırılarak diğer odalarla tutarlı hale getirildi. |
| `scenes/rooms/library_archive_vault.tscn:187` | Tutarsızlık | Shilda'nın 1927 Kaydı | S.'nin 1927 Kaydı | Reveal-gate ihlali: Perde 3'te (`experiment_authority` öncesi) `Araştırma Yardımcısı S.` = `Shilda` kimliğini başlıkta doğrudan ifşa ediyordu. |
| `scenes/rooms/library_archive_vault.tscn:231` | Doğallık | Kasa bu kez Mühür kadranını Mart'a çevirtiyor. Raflar ondan sonra açılır. | Kasa bu kez Mühür kadranını Mart'ta istiyor. Raflar ondan sonra açılır. | Yapay ettirgen kullanım ("Mart'a çevirtiyor") doğal Türkçeye çevrildi. |
| `scenes/rooms/library_forbidden_wing.tscn:121` | Tutarsızlık | Shilda\ | Biri okuyacak diye yazmış. Ben okudum; yeter mi bilmem. | Shilda\ |
| `scenes/rooms/library_hall.tscn:429` | Doğallık | Shilda\ | Kimse sormadı mı? Sorarsan belki cevap veririm. | Shilda\ |
| `scenes/rooms/library_reading_cell.tscn:49` | Tutarsızlık | Shilda\ | Böyle döndüm, gölge olarak. Çiçeği tutacak elim bile yok. | Shilda\ |
| `scenes/rooms/library_reading_cell.tscn:84` | Hata | Noroi\ | Küçük bir not: sayıya devam ettim. Kime yazılmış, bilmiyorum. | Noroi\ |

---

## Bölüm 2: Deney · Aynalar · Çekirdek (`N2` — 47 değişiklik)

| Dosya:satır | Kategori | Eski | Yeni | Gerekçe |
|---|---|---|---|---|
| `data/dialogue/experiment_intake.json:10` | Tutarsızlık | Bilmiyorum. Yanındaydım, gitmeni istemedim. | Bilmiyorum. Kapıdan geçtiğinde buradaydım, tek bildiğim bu. | Shilda 1927'den beri içeride gölge hâlindeydi; "gitmeni istemedim" ifadesi `mirrors_unbroken` ve `core_memory_vault` kanonuyla çelişiyordu. |
| `data/dialogue/experiment_intake.json:18` | Doğallık | Palto bana göre dikilmiş. Yakası hâlâ özenle katlı. | Palto tam bedenime göre. Yakası hâlâ özenle katlı. | Kendi paltosunu tanıyan biri için "bana göre dikilmiş" çeviri kokan yapay ifade. |
| `data/dialogue/experiment_intake.json:31` | Doğallık | Bunu övgü diye mi söylüyorsun? | Bu iyi bir şey mi? | `experiment_cells.json:9` ile birebir tekrarlanan "Bunu X diye mi söylüyorsun?" yapay AI kalıbı kırıldı. |
| `data/dialogue/experiment_intake.json:32` | Doğallık | Hayır. Öyle olduğu için. | İyi demedim. Ama hâlâ buradasın. | `experiment_cells.json:10` ile tekrarlanan şablon ret yerine Shilda'nın kuru, somut üslubu. |
| `data/dialogue/experiment_intake.json:40` | Doğallık | O zaman sana bir teşekkür borcum var. | Bunu benim için sakladın. Sağ ol. | "Teşekkür borcum var" yapay/resmî kalıbı yerine Noroi'nin kısa ve doğrudan konuşması. |
| `data/dialogue/experiment_intake.json:41` | Doğallık | Borç değil. Sen hatırla yeter; hatırlayamazsan ben hatırlarım. | Teşekküre gerek yok. Yeter ki bu sefer unutma. | "X değil. Y yeter; Y olmazsa ben Z" yapay AI kalıbı yerine sade ve yorgun Shilda sesi. |
| `data/dialogue/experiment_cells.json:9` | Doğallık | Bunu teselli diye mi söyledin? | Bırakmadım diye çıkabileceğim kesin değil. | `experiment_intake.json:31` ile tekrarlanan AI soru-ret şablonu kırıldı; Noroi'nin somut şüphesi öne çıkarıldı. |
| `data/dialogue/experiment_cells.json:10` | Doğallık | Hayır. Sadece gördüğümü söyledim. | Kesin değil. Ama duranların hepsi burada kaldı. | Tekrarlanan kuru AI yanıtı yerine gerçekçi ve atmosferik Shilda cevabı. |
| `data/dialogue/experiment_observation.json:16` | Doğallık | Duymamak mı, yoksa duyup unutmak mı daha kötü, bilmiyorum. | Sesin titriyor. | Noroi'ye yakışmayan yapay felsefi kıyaslama yerine somut gözlem; bir sonraki satırla organik bağ kuruldu. |
| `data/dialogue/experiment_observation.json:17` | Doğallık | Ağlayamıyorum bile. Gölge ağlamaz. | Gölge ağlamaz. Sadece sesim kısılıyor. | Önceki satırla kopuk melodramatik çıkış yerine bastırılmış, kuru Shilda tepkisi. |
| `data/dialogue/experiment_observation.json:28` | Doğallık | Bir cam. Bazen bu çok şey demek. | Bir cam. Hiç aynı tarafa geçmedik. | "Bazen bu çok şey demek" İngilizce çeviri kokan AI aforizması; somut ve soğuk gözleme dönüştürüldü. |
| `data/dialogue/experiment_observation.json:32` | Doğallık | Gönüllüymüşüm. Yani buraya yine kendim geldim. | Gönüllüymüşüm. Kimse beni zorla getirmemiş. | "Buraya yine kendim geldim" ifadesindeki "yine" gereksiz ve kafa karıştırıcıydı. |
| `data/dialogue/experiment_observation.json:36` | Doğallık | Sözün neye yarar bilmem. Yine de tutacağını sanıyorum. | İnanıyorum. Zaten saklasan da yakında çıkar. | Önceki satırda Shilda söz vermediği hâlde "Sözün neye yarar" kopuk duruyordu; Noroi'nin ayakları yere basan sesine çekildi. |
| `data/dialogue/mirrors_1927.json:5` | Doğallık | Gece kendi kendine oynuyor. Müdahale edemiyorum. | Gece önümde tekrarlanıyor. Müdahale edemiyorum. | "Kendi kendine oynuyor" İngilizce "plays out on its own" çeviri kokusuydu. |
| `data/dialogue/mirrors_1927.json:13` | Hata | Yüzünü hiç görmedim. Yalnız sesini. | Yüzünü hiç görmedim. Sadece sesini duydum. | Dilbilgisi/yüklem uyumsuzluğu ("sesini [görmedim]" hatası) düzeltildi. |
| `data/dialogue/mirrors_1927.json:26` | Doğallık | Üç. Ben, bir yığın evrak ve camın ardındaki biri. | İki. Ben ve camın ardındaki. | Evrakı kişi sayan yapay şakacı AI atışması kaldırıldı; 1927 gecesinin gergin tonu korundu. |
| `data/dialogue/mirrors_1927.json:27` | Doğallık | Evrak sayılmaz. | Kapıyı o mu kilitledi? | Yapay kelime oyunu yerine doğrudan olaya ve X'in rolüne odaklanan soru. |
| `data/dialogue/mirrors_1927.json:28` | Doğallık | Bana sayılırdı. Evrak sessizdi, ben de. | Kilit sesi camın öte yanından geldi. Sonra ışık söndü. | Şakacı AI retoriği yerine X'in kapıyı içeriden kilitlemesi kanonunu güçlendiren somut anı. |
| `data/dialogue/mirrors_gallery.json:12` | Doğallık | Beni değil. Yalnız seni, daha az acı çek diye. | Seni korur sandım. Bilmezsen daha kolay kalkarsın diye. | Klişe "daha az acı çek diye" kalıbı yerine döngü bağlamına oturan somut gerekçe. |
| `data/dialogue/mirrors_gallery.json:13` | Doğallık | Acıyı benim yerime kimse seçemez. | Benden saklayarak beni koruyamazsın. | Yapay terapi dili ("Acıyı benim yerime kimse seçemez") kaldırıldı; Noroi'nin doğrudan itirazı yazıldı. |
| `data/dialogue/mirrors_gallery.json:14` | Doğallık | Biliyorum. Bu yüzden artık seçmiyorum, sana bırakıyorum. | Anladım. Bundan sonra ne biliyorsam söylerim. | Yapay terapi dili ("artık seçmiyorum, sana bırakıyorum") yerine kısa ve net Shilda yanıtı. |
| `data/dialogue/mirrors_gallery.json:15` | Doğallık | Sağdaki ayna kırılmamış. Orada yüzleşelim. | Sağdaki ayna sağlam kalmış. Orada konuşalım. | Melodramatik "Orada yüzleşelim" yerine doğal konuşma dili. |
| `data/dialogue/mirrors_gallery.json:21` | Doğallık | O zaman sadece sen görürsün. Ben görmemiş olurum. | Bak. Yine de bana anlatma. | Gereksiz açıklayıcı ve tekrarlı cümle Shilda'nın kısa, kuru ritmine çekildi. |
| `data/dialogue/mirrors_gallery.json:22` | Doğallık | Üzgün ama güzel. | Yorgun görünüyor. Uzun süre beklemiş gibi. | Yapay rom-com klişesi ("Üzgün ama güzel.") yerine gözlemci Noroi ifadesi. |
| `data/dialogue/mirrors_gallery.json:23` | Doğallık | Susar mısın artık? | Yeter. Yürüyelim. | Anime-tsundere tonu ("Susar mısın artık?") yerine mesafeli, yorgun Shilda kapanışı. |
| `data/dialogue/mirrors_gallery.json:27` | Tutarsızlık | On iki ölüm. Her biri bir cam, her camda sen. | Senden önce on iki ölüm. Her biri bir camda kaldı. | Noroi Denek 14'tür; camlardaki 12 ölüm Noroi'den önceki deneklere aittir (`mirrors_gallery.tscn:155` kanonuyla hizalandı). |
| `data/dialogue/mirrors_gallery.json:28` | Tutarsızlık | Her camda ben ölüyordum. Sen izliyordun. | Benden önce gelenler. Hepsini sen gördün. | 12 ölümün Noroi'ye değil önceki deneklere ait olması kanonuna uyarlandı. |
| `data/dialogue/mirrors_gallery.json:29` | Tutarsızlık | Evet. Her biri için bir şey söylemek istedim. | Gördüm. Oda adlarını sildi, sayıyı ben kazıdım. | Önceki deneklerin anısının Shilda tarafından sayıldığı kanonuna bağlandı. |
| `data/dialogue/mirrors_gallery.json:30` | Tutarsızlık | Şimdi söyleyebilirsin. | Neden sayıyı bıraktın? | Yeni akışa uygun, Noroi'nin doğrudan sorusu. |
| `data/dialogue/mirrors_gallery.json:31` | Tutarsızlık | «Üzgünüm.» On iki kez; ne fazla, ne eksik. | Buradan geçtikleri bilinsin diye. On iki kişi. | Teatral AI klişesi ("ne fazla, ne eksik") ve yanlış özne giderildi; önceki 12 kişi kanonu pekiştirildi. |
| `data/dialogue/mirrors_shrine.json:8` | Doğallık | Geri almak istemezsin. Yine de niyetini anlıyorum. | Geri almak kolay olmaz. Yine de dene. | Yapay kibar AI kalıbı ("Yine de niyetini anlıyorum") yerine kuru Shilda yanıtı. |
| `data/dialogue/mirrors_shrine.json:9` | Doğallık | Bilmediğim şeyleri öğrenmek istiyorum. Yardım eder misin? | Burada ne olduğunu bulacağım. Yanımda mısın? | Genel ve tutuk "Bilmediğim şeyleri öğrenmek istiyorum" ifadesi Noroi'nin kararlı sesine çekildi. |
| `data/dialogue/mirrors_shrine.json:10` | Doğallık | Ederim. Bildiğim kadarını anlatırım. | Buradayım. Bildiğim kadarını anlatırım. | 9. satırdaki soruya doğal ve kısa karşılık. |
| `data/dialogue/core_ascent.json:25` | Doğallık | O zaman birlikte korkarız. Daha kolay olur. | Dursak da geçmeyecek. Çıkalım. | Melodramatik AI klişesi ("O zaman birlikte korkarız. Daha kolay olur.") yerine Noroi'nin somut ve net tonu. |
| `data/dialogue/core_bloom_garden.json:8` | Doğallık | Benden başka bakan olmadı. Sen bakınca şaşırdım. | Senin sıcaklığına dönüyorlar. Ben sadece kurumasınlar diye ilgilendim. | "Neden bana dönükler?" sorusuna "bakmak" fiilini karıştıran kopuk AI yanıtı düzeltildi. |
| `data/dialogue/core_bloom_garden.json:9` | Doğallık | Hepsi hâlâ canlı. İyi bakmışsın. | Hiçbiri solmamış. İyi bakmışsın. | 8. satırla uyumlu, doğal kapanış. |
| `data/dialogue/core_memory_vault.json:8` | Doğallık | Olabilir. Elinin izi kayıtlarda var, yüzü yok. | Olabilir. İzini her yere bıraktı, yüzünü hiç göstermedi. | "Elinin izi kayıtlarda var" anlamsal olarak aksıyordu; X'in gizliliği doğal biçimde ifade edildi. |
| `scenes/rooms/experiment_cells.tscn:140` | Tutarsızlık | Noroi\ | Çizgilerin sonunda taze bir iz var: «14». Biri benden önce bu sırayla geçmiş. | Noroi\ |
| `scenes/rooms/experiment_cells.tscn:528` | Hata | Noroi\ | Üç kayıt, üç boş hücre. Biri kalmamış. | Noroi\ |
| `scenes/rooms/experiment_quarantine.tscn:32` | Hata | Shilda\ | Sis canlıyı yer, ölüyü emer. Bedenini bir kalkan say. | Shilda\ |
| `scenes/rooms/experiment_observation.tscn:101` | Hata | Noroi\ | Camın ötesinde bir not: “Bugün biri cama el koydu. Ben değildim.” | Noroi\ |
| `scenes/rooms/experiment_observation.tscn:103` | Tutarsızlık | Cam notunda S., kimsenin camı bırakmadığını yazmış: izlemiş ve hâlâ izliyor. | Cam notunda S., birinin cama elini koyduğunu yazmış; kendisi değilmiş ama izlemiş, hâlâ izliyor. | Kanıt metni 101. satırdaki gerçek not içeriğiyle çelişiyordu; birebir uyumlu hâle getirildi. |
| `scenes/rooms/mirrors_gallery.tscn:155` | Hata | Noroi\ | Senden önce on iki ölüm, her cama bir tane. Hepsini o saymış. | Noroi\ |
| `scenes/rooms/mirrors_shrine.tscn:75` | Doğallık | Noroi\ | İki ad, bir mühür. Çekirdek'i ancak birlikte kırarız. | Noroi\ |
| `scenes/rooms/mirrors_shrine.tscn:84` | Tutarsızlık | Yansıma\ | Her döngüde buraya kadar geldin. Her seferinde Shilda'ya kılıç kaldırdın.;;Yansıma\ | Kaldırılmış Shilda dövüşü ve kaldırılmış tek çıkış seçimi vaadi temizlendi; mevcut `together`/`apart` final kanonuna uyarlandı. |
| `scenes/rooms/core_bloom_garden.tscn:84` | Tutarsızlık | Noroi\ | Hatırlamıyorum ama özür dilerim. | Noroi\ |
| `scenes/rooms/core_bloom_garden.tscn:90` | Tutarsızlık | Hatırlamasam da özür diledim. Shilda bunun yettiğini söyledi; yanımda kalacak. | Her seferinde onu unutmuşum; bu kez yanında kalacağımı söyledim. Shilda bunun yettiğini söyledi. | 84. satırdaki güncellenmiş kanon diyaloguyla uyumlu kanıt özeti. |

---

## Bölüm 3: Hikâye · Bekçi · Autoload · Dünya Scriptleri (`N3` + Çapraz Kontrol — 67 değişiklik)

| Dosya:satır | Kategori | Eski | Yeni | Gerekçe |
|---|---|---|---|---|
| `scripts/story/story_beat.gd:98` | Doğallık | `Birçok kişi bu yere girmiş. Hepsinin kaydında imza kazınmış. En sonda bir yıl var: 1995.` | `Buraya birçok kişi girmiş; hepsinin kaydında imza kazınmış. En sonda bir yıl var: 1995.` | "bu yere girmiş" çeviri kokusu giderildi ve 3 cümle 2 cümleye indirildi. |
| `scripts/story/story_beat.gd:168` | Tutarsızlık | `İleride bir devre yankını bekliyor.` | `İleride bir devre yankını bekliyor. Bir ucunu o tutar.` | Sonraki satırdaki "Ötekini" zamirinin karşılığı netleştirildi (`phase3_rooms_audit` sabit alt-dizgisi korunarak). |
| `scripts/story/story_beat.gd:169` | Doğallık | `Sen de diğerini açacaksın. Bu sefer birlikte.` | `Ötekini sen açacaksın. Bu sefer tek başına değil.` | Shilda'nın kuru ve mesafeli tonuna yaklaştırıldı. |
| `scripts/story/story_beat.gd:189` | Tutarsızlık | `İçimdeki lanet bir deneyden doğmuş. Bir patlamadan sonra bozulmuş ve gelen herkese tutunmuş.` | `İçimdeki lanet bir hafıza deneyinden doğmuş; kapılar kapanınca gelen herkese tutunmuş.` | Kanonda "patlama" olayı yok (kaza değil, 1927 kapı kilidi/deney); ayrıca 92→87 karakter. |
| `scripts/story/story_beat.gd:207` | Tutarsızlık | `Yankın anahtara varana dek devre sende. Sekiz saniye.` | `Yankın bir anahtarı tutarken ötekini sen açacaksın. Sekiz saniyen var.` | Mekanik açıklama ters kalıyordu; gerçek Yankı Sunağı akışıyla hizalandı. |
| `scripts/story/story_beat.gd:209` | Doğallık | `Kaçırırsan yeniden dene. Bu oda affeder.` | `Kaçırırsan baştan al. Sunak yeniden kayıt tutar.` | "Bu oda affeder." AI şiirsel klişesi ve soğuk atmosferle çelişiyor; somutlaştırıldı. |
| `scripts/story/story_beat.gd:232` | Doğallık | `Bu kez kaçmayacağım, devam edelim.` | `Geri dönmeyeceğim. Devam edelim.` | Noroi kaçmıyordu, döngüde uyanıyordu; daha doğrudan ve karakterine uygun. |
| `scripts/story/story_beat.gd:267` | Doğallık | `Seni yargılamıyorum. Yalnız artık hiçbir şeyi saklama.` | `Seni suçlamıyorum. Ama artık benden bir şey saklama.` | "Seni yargılamıyorum" terapi dili (therapy-speak); doğal konuşma diline çevrildi. |
| `scripts/story/story_beat.gd:268` | Doğallık | `Haklısın. Yanındayım; sırrı birlikte taşıyalım.` | `Artık saklamayacağım. Ne sorarsan söylerim.` | "sırrı birlikte taşıyalım" terapi/melodram tonu temizlendi ve `mirrors_gallery.json:14` ile çapraz tekrardan kaçınıldı. |
| `scripts/story/story_beat.gd:270` | Doğallık | `Bu odadan çıkmak ve kimin sustuğunu bulmak. Evet.` | `Bu odadan çıkmak, bunu kimin yaptığını bulmak.` | "kimin sustuğunu bulmak" muğlak ve yapaydı; somut amaçla değiştirildi. |
| `scripts/story/story_beat.gd:272` | Doğallık | `Kızgınım, evet. Ama kaçmayacağım.` | `Sana güvenmiyorum ama yarım bırakmayacağım.` | "Kızgınım, evet." yapay AI tonuydu; Noroi'nin doğrudanlığına uyarlandı. |
| `scripts/story/story_beat.gd:273` | Doğallık | `Bana kızgınsın. Yine de yürü.` | `Güvenmen gerekmiyor. Yine de yürü.` | Önceki satırla uyumlu, soğuk ve keskin Shilda cevabı. |
| `scripts/story/story_beat.gd:303` | Doğallık | `Yine de bu eşik bedenini isteyecek; ölümün boşa gitmeyecek.` | `Önümüzdeki eşik yine bedenini isteyecek. Hazır ol.` | "ölümün boşa gitmeyecek" melodramı kırpıldı; kısa Shilda uyarısına çevrildi. |
| `scripts/story/story_beat.gd:304` | Doğallık | `Bulutun girişindeki kırmızı kristale iki kez dokunup bedenimi kalkan yapacağım.` | `Bulutun ucundaki kristale dokunacağım. Bedenim geçidi açsın.` | "iki kez dokunup" arayüz/tutorial dili karakter ağzından çıkarıldı. |
| `scripts/story/story_beat.gd:326` | Doğallık | `Silinen hafızalar burada kaldı, hiçbiri kayıp değil artık.` | `Silinen anılar burada tutulmuş. Hiçbiri yok olmamış.` | Yapay umutlu tını yerine somut gözlem + "anı" terminolojisi. |
| `scripts/story/final_sequence.gd:101` | Hata | `Bırakmadım. İzledim. Kayıt böyle daha temiz.` | `Bırakmadım, izledim. Kayıt böyle daha temiz.` | 3 cümle `MAX_SENTENCES=2` sınırını aşıyordu. |
| `scripts/story/final_sequence.gd:123` | Tutarsızlık | `Artık gölge değiliz. Bizden ne istiyorsun?` | `Mührü kırdık. Bizden ne istiyorsun?` | Gölge olan Shilda'ydı, Noroi değil; kanona hizalandı. |
| `scripts/story/final_sequence.gd:131` | Doğallık | `O zaman yürü. Oda bizi bekleyemez.` | `O zaman yürü. Geri dönemeyiz.` | "Oda bizi bekleyemez" çeviri kokusu giderildi. |
| `scripts/story/final_sequence.gd:136` | Doğallık | `Duyuyorum, ama sana hâlâ tam güvenemiyorum.` | `Duyuyorum. Ama sana hâlâ güvenmiyorum.` | "ama" öncesi virgül + çekingen terapi dili yerine doğrudan Noroi ifadesi. |
| `scripts/story/final_sequence.gd:138` | Doğallık | `Duyuyorum. Sana güveniyorum, ama gerçeği hâlâ bilmiyorum.` | `Duyuyorum. Sana güveniyorum ama her şeyi hâlâ bilmiyorum.` | Türkçe "ama" öncesi gereksiz virgül kaldırıldı ve akış doğallaştırıldı. |
| `scripts/story/campaign_objectives.gd:6` | Hata | `Durmuş saate bak. Gölge konuşursa dinle. Sağdaki geçide yürü.` | `Durmuş saate bak, gölgeyi dinle; sağdaki geçide yürü.` | 3 cümle `MAX_SENTENCES=2` sınırını aşıyordu. |
| `scripts/story/campaign_objectives.gd:31` | Tutarsızlık | `Kayıttaki sırayla üç damarı ruhla kes.` | `Kayıttaki sırayla üç damarı Ruh Kesimi'yle kes.` | Yetenek adı diğer hedeflerle (`Ruh Kesimi`) tutarlı hale getirildi. |
| `scripts/story/campaign_objectives.gd:39` | Tutarsızlık | `Kabini ruhla kes, duvardaki çentiklere bak.` | `Kabin mührünü Ruh Kesimi'yle aç, çentiklere bak.` | Kesilen kabin değil kabin mührü; yetenek adı tutarlılaştırıldı. |
| `scripts/story/campaign_objectives.gd:52` | Hata | `Mührü kes, perdeyi at; yankını plakaya koy, kapıdan geç.` | `Mührü kes, perdeyi aş; yankını plakaya bırak, kapıdan geç.` | "perdeyi at" yanlış fiildi ("perdeyi aş" olmalı). |
| `scripts/story/pocket_watch_inspect.gd:31` | Hata | `Akrep üçte, yelkovan on dörtte donmuş.` | `Saat üçü on dört geçe donmuş.` | Saat kadranında 14 rakamı yok; 03:14 okuması doğal Türkçeye çevrildi. |
| `scripts/keeper/keeper_controller.gd:573` | Hata | `…Acıdı. Ama affettim. Yanımda dur.` | `…Acıdı ama geçti. Yanımda dur.` | 3 cümle sınır aşımı giderildi; "Ama affettim." yapaylığı Shilda'nın kuru tonuna çekildi. |
| `scripts/keeper/keeper_controller.gd:653` | Doğallık | `Evet. Bu sefer sen varsın.` | `Evet. Ama bu sefer sen varsın.` | "Korkuyor musun?" sorusuna "Evet." ardından gelen karşıtlık bağı (`Ama`) tamamlandı (klişe ifadeye düşmeden). |
| `scripts/keeper/keeper_controller.gd:822` | Doğallık | `Geri çekiliyorum. Hazır olunca yine sorarsın.` | `Geri çekiliyorum. Konuşmak istersen buradayım.` | "Hazır olunca" terapi dili kaldırıldı. |
| `scripts/autoload/echo_manager.gd:23` | Hata | `Bir fısıltı: Oraya gitme. Sonra boşluk. Beden orada kaldı; ben değil.` | `Bir fısıltı: Oraya gitme; sonra boşluk. Beden orada kaldı, ben değil.` | 3 cümle 2 cümleye indirildi. |
| `scripts/autoload/echo_manager.gd:47` | Hata | `Üç çatlak. Bir nefes. Dört kalp atışı.` | `Üç çatlak, bir nefes, dört kalp atışı.` | 3 cümle sınır aşımı giderildi (3-1-4 ipucu sırası korundu). |
| `scripts/autoload/echo_manager.gd:70` | Hata | `Dürbünün camında eski Noroi'nin yolu ve halkanın ilk hanesi var: 3. Gerisini başka yerde aramalıyım.` | `Dürbünde eski yolum ve halkanın ilk hanesi görünüyor: 3. Gerisini ileride aramalıyım.` | 100→85 karakter (`<=90`) ve 1. tekil günlük sesiyle tutarlı. |
| `scripts/autoload/echo_manager.gd:85` | Hata | `Anılarımın silinmesi için bir imza atılmış, ama imza kazınmış. Bir gölge söz vermiş: ben unutursam o hatırlayacak.` | `Silme emrinin altındaki imza kazınmış. Bir gölge söz vermiş: ben unutursam o hatırlayacak.` | 114→90 karakter (`<=90`) ve "ama" öncesi virgül kaldırıldı. |
| `scripts/main.gd:176` | Hata | `Gözlerin açılıyor. Saat durmuş. Biri nefesini tutmuş.` | `Gözlerin açılıyor; saat durmuş. Biri nefesini tutmuş.` | 3 cümle `MAX_SENTENCES=2` sınırını aşıyordu. |
| `scripts/main.gd:186` | Hata | `Yine bu yatak. Oda saydı. Sen unuttun.` | `Yine bu yatak. Oda saydı, sen unuttun.` | 3 cümle `MAX_SENTENCES=2` sınırını aşıyordu. |
| `scripts/autoload/puzzle_manager.gd:318` | Hata | `Dikene dokun, sunağa dokun, plakaya bas, mühre koş: saat, çiçek, mühür.` | `Dikende öl, sunağı aç, plakaya bas, mühre koş: saat, çiçek, mühür.` | `MAX_HINT=70` aşımı (71→66 karakter); `saat, çiçek, mühür` sırası korundu. |
| `scripts/autoload/puzzle_manager.gd:333` | Hata | `Kırmızı şeritlere basma; yönler ters, atlayarak sağ uca var. Kalkanlı gölgeye vurma.` | `Yönler ters; kırmızı şeritlerden atla, kalkanlı gölgeye vurma.` | `MAX_HINT=70` aşımı (84→62 karakter). |
| `scripts/autoload/puzzle_manager.gd:338` | Hata | `Dikende öl, sunağa dokunup kaydet, sağa yürü; yankı plakayı ve kolu tutar.` | `Dikende öl, sunakta kaydet, sağa yürü; yankı plakayı ve kolu tutar.` | `MAX_HINT=70` aşımı (74→67 karakter). |
| `scripts/autoload/puzzle_manager.gd:368` | Hata | `Sunağa dokunup kaydet; yankı alçak, yüksek, alçak noktaya sırayla uğrasın.` | `Sunakta kaydet; yankı alçak, yüksek, alçak noktadan sırayla geçsin.` | `MAX_HINT=70` aşımı (74→67 karakter). |
| `scripts/autoload/puzzle_manager.gd:382` | Hata | `Ölü beden laneti emer. Bulutun içindeki kırmızı kristallerle iki beden bırak.` | `Ölü beden laneti emer. Buluttaki kırmızı kristallerle iki beden bırak.` | `MAX_HINT=70` aşımı (77→70 karakter). |
| `scripts/autoload/puzzle_manager.gd:383` | Hata | `Soldaki kristale iki kez dokunup öl, sonraki kristalde bunu tekrarla, geç.` | `Soldaki kristalde öl, sonraki kristalde de aynısını yap ve geç.` | `MAX_HINT=70` aşımı (74→63 karakter). |
| `scripts/autoload/puzzle_manager.gd:453` | Hata | `Kırmızı basamağa atlama. Mavi taşları izleyerek son boşlukta kırmızı kristale dokun; bedenin köprü olur.` | `Mavi taşlardan git; son boşlukta kristalde öl, bedenin köprü olur.` | `MAX_HINT=70` aşımı (104→66 karakter). |
| `scripts/autoload/puzzle_manager.gd:493` | Hata | `Sunakta kaydı başlat, orta plakada sekiz saniye dur; yankı orada kalır.` | `Sunakta kaydet, orta plakada sekiz saniye dur; yankı orada kalır.` | `MAX_HINT=70` aşımı (71→65 karakter). |
| `scripts/autoload/puzzle_manager.gd:518` | Hata | `Vanaya bir kez dokun, sal yükselince sağdaki çıkıntıdaki levhaya çık ve orada dur.` | `Vanaya dokun; sal yükselince sağ çıkıntıdaki levhaya çıkıp dur.` | `MAX_HINT=70` aşımı (82→63 karakter). |
| `scripts/autoload/puzzle_manager.gd:533` | Hata | `Sunakta kaydı başlat, sağdaki plakada sekiz saniye dur; yankı orada kalır.` | `Sunakta kaydet, sağ plakada sekiz saniye dur; yankı orada kalır.` | `MAX_HINT=70` aşımı (74→64 karakter). |
| `scripts/autoload/puzzle_manager.gd:553` | Hata | `Sunakta kaydı başlat, sağdaki kefede sekiz saniye dur; yankı orada kalır.` | `Sunakta kaydet, sağ kefede sekiz saniye dur; yankı orada kalır.` | `MAX_HINT=70` aşımı (73→63 karakter). |
| `scripts/autoload/puzzle_manager.gd:567` | Hata | `Sunağa dokun; yankın sırasıyla alçak, yüksek, alçak noktalardan geçmeli.` | `Sunağa dokun; yankın alçak, yüksek, alçak noktalardan sırayla geçsin.` | `MAX_HINT=70` aşımı (72→69 karakter). |
| `scripts/autoload/puzzle_manager.gd:568` | Hata | `Sunakta kaydı başlat; ters yönde sağa yürü, ortadaki platforma çık, sonra in.` | `Sunakta kaydet; ters yönde sağa yürü, orta platforma çık ve in.` | `MAX_HINT=70` aşımı (77→63 karakter). |
| `scripts/autoload/puzzle_manager.gd:658` | Hata | `Dikene dokun, bedenin plakada dursun; sunağa dokun, sonra Gece, Gün, Yas çanlarına bas.` | `Dikende öl, sunağı aç; sonra Gece, Gün, Yas çanlarına bas.` | `MAX_HINT=70` aşımı (87→58 karakter). |
| `scripts/autoload/puzzle_manager.gd:668` | Hata | `Mühür kadranını Mart'a (3) çevir, sunağa dokun, Kayıt, Mühür, Kayıt, Son raflarına bas.` | `Kadranı 3'e çevir, sunağı aç; Kayıt, Mühür, Kayıt, Son raflarına bas.` | `MAX_HINT=70` aşımı (87→69 karakter). |
| `scripts/autoload/puzzle_manager.gd:678` | Hata | `Gölge, Yansıma aynalarına bas; sunağa geri yürü ve dokun, sonra Ana Ayna.` | `Gölge ve Yansıma'ya bas, sunağa dönüp dokun; en son Ana Ayna.` | `MAX_HINT=70` aşımı (73→61 karakter). |
| `scripts/world/s_room_shrine.gd:8` | Doğallık | `Bu oda benim insan zamanımdı. Burada defter tutardım.` | `İnsanken burası benim odamdı. Defterimi burada tutardım.` | "insan zamanımdı" çeviri kokusu düzeltildi. |
| `scripts/world/s_room_shrine.gd:11` | Hata | `O zaman yarımı tamamlarız. Ben kaydı sürdürürüm.` | `O zaman yarım kalanı tamamlarız. Kaydı ben sürdürürüm.` | "yarımı tamamlarız" bozuk tamlama; "yarım kalanı" olarak düzeltildi. |
| `scripts/world/s_room_shrine.gd:12` | Doğallık | `Ortak bir işimiz var: bu odayı unutuluştan çıkarmak.` | `Bu kez unutmadan çıkarız. Her satırı yanımıza alırız.` | AI slogan/kurumsal dil ("Ortak bir işimiz var: … unutuluştan çıkarmak") giderildi. |
| `scripts/world/s_room_shrine.gd:13` | Tutarsızlık | `Birlikte. Bölüm bitmedi; kapılar hâlâ bizi bekliyor.` | `Birlikte. Kapılar hâlâ önümüzde; işimiz bitmedi.` | "Bölüm bitmedi" oyun-dışı meta kırılma; dünya içi ifadeye çevrildi. |
| `scripts/world/encounter_zone.gd:65` | Hata | `Yine mi. Atıl.` | `Yine mi? Atıl.` | Eksik soru işareti eklendi. |
| `scripts/world/encounter_zone.gd:67` | Hata | `Duvar yoruldu. Bir çarpma yeter. Kenara çekil.` | `Duvar iyice çatladı. Bir çarpma daha yeter, kenara çekil.` | 3 cümle sınır aşımı + "Duvar yoruldu" yapay kişileştirmesi giderildi. |
| `scripts/world/encounter_zone.gd:87` | Doğallık | `Bazen gerçeğe giden yol duvardan geçer.` | `Geçit açıldı. Arkasındakini kendin gör.` | AI aforizma/klişe ("gerçeğe giden yol duvardan geçer") yerine kuru Shilda satırı. |
| `scripts/world/cracked_wall.gd:79` | Tutarsızlık | `Kılıç taşı çizmiyor. Bunu Shilda'nın hücumu yıkar; son anda kenara atılmalıyım.` | `Kılıcım taşı çizmiyor. Bunu gölgenin hücumu yıkar; son anda kenara çekilmeliyim.` | Kronoloji hatası (`decay_shilda_wall` isim sahnesinden önce geldiği için "Shilda" kaldırıldı) ve "kenara çekilmeliyim" düzeltmesi (`m1_stress_audit` için `Kılıcım` korundu). |
| `scripts/world/echo_altar.gd:342` | Doğallık | `Yankım geçmişi tuttu; ben yeni bir adım attım.` | `Yankım yerini tuttu, kilit açıldı.` | Her sunak çözümünde tekrar eden yapay şiirsel dolgu yerine somut gözlem. |
| `scripts/world/room_transition.gd:346` | Hata | `Kapının ardında kırmızı bir perde var; Gölge Atılması'nı Ayna Tapınağı'nda öğrenince dönmeliyim.` | `Ardında kırmızı perde var; Ayna Tapınağı'ndan Gölge Atılması'nı alınca dönerim.` | `MAX_DIALOGUE=90` aşımı (96→79 karakter). |
| `scripts/world/memory_hazard.gd:183` | Hata | `Geri çekil. Bu şerit anını yer. Dar olanın üstünden atıl (%s).` | `Geri çekil, bu şerit anını yer. Dar olanın üstünden atıl (%s).` | 3 cümle `MAX_SENTENCES=2` sınırını aşıyordu. |
| `scripts/world/memory_shrine.gd:31` | Hata | `Mayıs 1923. Müdür serayı kapattı. Notlarımı bana bıraktı.` | `Mayıs 1923. Müdür serayı kapattı, notlarımı bana bıraktı.` | 3 cümle sınır aşımı giderildi (`Mayıs 1923.` başlığı `step_label()` için korundu). |
| `scripts/world/experiment_authority_seal.gd:15` | Hata | `Yetki masasındaki imza kazınmış; kayıtta silik bir fısıltı izi kaldı. Mühür üç hanelik bir kodla açıldı. Düzeni kimin kurduğu okunmuyor.` | `İmza kazınmış, mühür üç haneli kodla açıldı. Düzeni kimin kurduğu hâlâ okunmuyor.` | 136→81 karakter, 3→2 cümle ve "üç hanelik" → "üç haneli" düzeltildi. |
| `scripts/world/corpse.gd:500` | Doğallık | `Gölgenin pençesi vurdu ama gözleri ağlıyordu.` | `Gölgenin pençesi vurdu ama eli titriyordu.` | "gözleri ağlıyordu" bozuk/melodramatik Türkçe; daha soğuk ve doğal imgeyle değiştirildi. |
| `scripts/world/code_seal_base.gd:83` | Doğallık | `Bunu hiç öğrenmedim. Parmaklarım kendiliğinden bastı.` | `Parmaklarım kendiliğinden bastı.` | Bir önceki satırdaki `Bunu hiç görmedim.` ile gereksiz tekrar kaldırıldı. |
| `scripts/world/awakening_seal_echo_recall.gd:28` | Hata | `Yankıyı yeniden duydum: 3 — 1 — 4, mühre bunu yazacağım.` | `Yankıyı yeniden duydum: 3-1-4. Mühre bunu yazacağım.` | 21. satırdaki `3-1-4` biçimiyle tutarlılaştırıldı ve noktalama düzeltildi. |
| `scripts/world/page_pickup.gd:9` | Doğallık | `Sarnıçtaki sayfalar altmış sekiz yıl önce yazılmış. Bir el yazmış, su silememiş.` | `Sarnıçtaki sayfalar altmış sekiz yıl önceden kalma. Su bile mürekkebi silememiş.` | "yazılmış / yazmış" kelime tekrarı giderildi (68 yıl kanonu korundu). |
