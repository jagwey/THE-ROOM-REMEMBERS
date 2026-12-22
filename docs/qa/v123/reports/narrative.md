# N1 — Anlatı Bütünlüğü, Bağlantılar ve Tekrar Denetimi (v1.22.1 · 31 Oda)

**Kapsam:** Oyuncunun gördüğü sırayla (ODA 01 → 30 + ODA 01A + açılış/ölüm/günlük/ara sahneler/final) tüm `data/dialogue/*.json` (10 dosya), `scenes/rooms/*.tscn` (31 sahne), `scripts/story/`, `scripts/keeper/keeper_controller.gd`, `scripts/world/`, `scripts/autoload/`, `scripts/ui/` (`cinematic_overlay.gd`, `journal_ui.gd`) metinleri.
**Referans kanon:** `docs/specs/CANON_SPINE_2026.md` (not: 47 odadan 31 odaya daralma sonrası emekli edilen 16 odanın metin artıkları ve yeni eklenen 4 ara sahne bu denetimde ayrıntıyla yakalandı).
**Salt rapor:** Hiçbir oyun dosyası değiştirilmedi.

---

## Özet Sayılar

| Kategori | Adet |
|---|---:|
| İncelenen ima / soru / vaat / anlatı bağı (Tablo 1) | 38 |
| — **bağlı** | 12 |
| — **kasıtlı (Bölüm II)** *(Tablo 1'de 1, K1–K4 kanca listesinde toplam 4)* | 1 *(toplam 4)* |
| — **zayıf** | 3 |
| — **havada** *(1'i V3 kapsamındaki ayna repliği)* | 7 |
| — **çelişkili** | 15 |
| Tekrar tetiklenen (bir kez bayrağı olmayan) diyalog noktası (Bölüm 2) | 18 |
| Öncelik sıralı düzeltme önerisi (Bölüm 3; ayna replikleri hariç) | 16 |
| "Vay be" anı önerisi (Bölüm 4) | 5 |

---

## 1. İma, Soru ve Vaatler Tablosu (Oynanış Sırasıyla)

> Durumlar: `bağlı` · `zayıf` · `havada` · `çelişkili` · `kasıtlı (Bölüm II)`
> *(Not: `keeper_controller.gd:815` ve `story_beat.gd:66` ayna replikleri V3'te yeniden yazıldığı için listede yer alır, Bölüm 3'te öneri yazılmamıştır.)*

| # | İma / Soru / Vaat (Birebir Alıntı) | Kurulum (`dosya:satır`, Oda) | Karşılık (`dosya:satır`, Oda) | Durum |
|---|---|---|---|---|
| 1 | `"Bu oda seni daha önce gördü; duvarlardaki izler yeni değil."` / `"Burası neresi? Başıma ne geldi benim?"` | `scripts/main.gd:261-262` (ODA 01) | `data/dialogue/experiment_intake.json:5-19` (ODA 16), `scenes/rooms/experiment_cells.tscn:17` (ODA 15) | **bağlı** |
| 2 | `"Saat durmuş ama camın ardından hâlâ tıkırtı geliyor."` / `"Duvardaki üçü on dört geçe durmuş. Benimkiyle tutmuyor."` | `scripts/story/pocket_watch_inspect.gd:30-31` (ODA 01) | `data/dialogue/library_clockroom.json:5-6,14` (ODA 12: `"Burada saat 03:14’te kalmış, cep saatimin akrebiyse altıda."`); **ancak** `scripts/autoload/game_state.gd:574` (Günlük Zaman Çizelgesi: `"year": "BUGÜN · 03:14" if bool(player_progress_knowledge.get("pocket_watch_seen", false)) else "BUGÜN"`) ve durmuş saatin neden tıkırdadığı hiç açıklanmıyor. | **çelişkili** |
| 3 | İlk ceset etkileşiminde: `"Bu benim kıyafetim."` / `"Bunu kim bıraktı?"` ve hemen ardından `awakening_rift_echo`: `"Kırmızı halka. Zemin yalan söylüyor."` / `"Sayı: üç, bir, dört."` / `"Yarıktan kendi sesim geliyor. Bu ölümden değil, bir öncekinden."` | `scripts/world/corpse.gd:123-124,520-521` + `scripts/autoload/echo_manager.gd:46-49` (ODA 01) | `scenes/rooms/awakening_passage.tscn:212,220` (ODA 03 `RiftEchoStone` + `RingShrine`). `corpse.gd:520` `room.begins_with("awakening")` koşulu yüzünden ODA 01'deki ilk ceset, henüz görülmemiş ODA 03 "kırmızı halka / yarık" yankısını ODA 01'de oynatıyor; ODA 03'te `RiftEchoStone` aynı yankıyı ikinci kez oynatıyor. | **çelişkili** |
| 4 | Ölüm sonrası hafıza kuralı: `"Kalk. Bu kez unutmamaya çalış."` / `"Yine unuttun."` / `"Neredeyim?"` `"Bir şeyi unuttum."` / `"Yine unuttum. Ellerim yolu benden iyi biliyor."` / `"Göğsündeki kıymık seni ölümden döndürüyor; bedeli her seferinde unutmak."` / `"Her uyandığımda seni yeniden yabancı sandım."` / `"Duyuyorum. Bu kez unutmadım, adın aklımda."` | `scripts/keeper/keeper_controller.gd:653,660` (ODA 01+), `scripts/autoload/death_manager.gd:616-617` (ODA 01), `scripts/world/corpse.gd:569` (genel), `scripts/ui/cinematic_overlay.gd:43-44` (`cs03_subject_14`, ODA 16), `scenes/rooms/core_bloom_garden.tscn:118` (ODA 29) | `data/dialogue/experiment_intake.json:7` (ODA 16: `"Ek işlem: göğüs, sol. Hafıza sıfırlandı."` — tek seferlik kabul silmesi), `scripts/story/final_sequence.gd:227` (ODA 30: `"Sana yerleştirdiğim Çekirdek kıymığı olmasaydı ilk ölümünde silinirdin."` — kıymık unutturmuyor, bilinci tutuyor!), `CANON_SPINE_2026.md` K-09. Ayrıca oynanışta Noroi ölünce hiçbir şeyi unutmuyor (Shilda'nın adı, defter, kodlar duruyor). | **çelişkili** |
| 5 | `"Bina bir boşluğun ortasında duruyor. Etrafta hiçbir şey yok."` / `"Bakma oraya. Altı boş, dibi yok."` | `scenes/rooms/awakening_balcony.tscn:40` (ODA 02) | `scripts/story/final_sequence.gd:215-221` (ODA 30: BOYUT 01–04 ekranları, `"İlk boyuttan çıkmanız beklediğimden uzun sürdü."`). Arada 28 oda boyunca tesisin boşlukta asılı olduğu bir daha hiç işlenmiyor. | **zayıf** |
| 6 | `"Merceğin kenarına biri yedi çentik kazımış."` / `"O çentikleri ben attım. Dışarıyı gördüğüm her yıl için bir tane."` + Günlük artığı: `"Mühür: "` / `"İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` | `scenes/rooms/awakening_balcony.tscn:41` (ODA 02 `post_past_lines`), `scripts/ui/journal_ui.gd:528` (Günlük) | `data/dialogue/core_memory_vault.json:8` (ODA 28: `"Altı yıl yanında çalıştım"` — 1921→1927 6 yıl, 7 değil!). Ayrıca `awakening_crypt` (mahzen) ve `awakening_seal` (725 mührü) kaldırıldığı için `journal_ui.gd:528` var olmayan odalara atıf yapıyor. | **çelişkili** |
| 7 | `"Yırtık bir fotoğraf. Biri benim, yanımdakinin yüzü silinmiş."` / `"Arkasında tanıdık bir el yazısı: «Sesini kaybetmeyeceğim.»"` / `"Fotoğrafın öbür yarısı yok."` → `"Bir de fotoğrafın yırtık öbür yarısı. Bu yarıda da yüz yok. Sadece bir omuz, bir el."` | `scenes/rooms/awakening_balcony.tscn:52` (ODA 02 `Photo`), `data/dialogue/experiment_intake.json:12-13` (ODA 16 `Coat`) | `scripts/ui/cinematic_overlay.gd:43` (`cs03_subject_14`, ODA 16 — erken açılım: `"O sesi bir daha duymak için imza attın."`), `data/dialogue/core_memory_vault.json:9,11-13` (ODA 28: `"Fotoğrafın arkasında benim yazım var: «Sesini kaybetmeyeceğim.»"` / `"Yüzü yırtılmış. Ama sesi hâlâ kulağımda."`). ODA 28'de Noroi yazıyı ilk kez görüyormuş gibi tekrarlıyor, ODA 16'daki öbür yarıyı anmıyor; "yüzü silinmiş" ile "yüzü yırtılmış / bu yarıda da yüz yok" tutarsız. | **zayıf** |
| 8 | `"Kimin sesi?"` / `"Yüzü yırtılmış. Ama sesi hâlâ kulağımda."` (Noroi'nin kaybettiği yakının kimliği) | `scenes/rooms/awakening_balcony.tscn:52` (ODA 02), `data/dialogue/core_memory_vault.json:12-13` (ODA 28) | Açıklanmıyor — `CANON_SPINE_2026.md` K-08 ve §6.4 S-1 gereği Bölüm II'ye bırakılmış. | **kasıtlı (Bölüm II)** |
| 9 | `"Dur."` / `"Kim var orada?"` / `"Oraya yaklaşma."` (İlk silüet uyarısı) | `scripts/keeper/keeper_controller.gd:280-282` (ODA 03) | `data/dialogue/awakening_vigil.json:5-9` (ODA 04 yüz yüze karşılaşma), `scripts/keeper/keeper_controller.gd:955-966` (ODA 09 isim sahnesi) | **bağlı** |
| 10 | `"Üç çatlak, bir nefes, dört kalp atışı. Sayı: üç, bir, dört."` | `scenes/rooms/awakening_passage.tscn:212` + `scripts/autoload/echo_manager.gd:47-48` (ODA 03) | `scenes/rooms/awakening_passage.tscn:220` (`RingShrine` 3-1-4), `data/dialogue/library_clockroom.json:5` (03:14), `data/dialogue/mirrors_1927.json:10` (17 Haziran 1927, 03:14) | **bağlı** |
| 11 | `"Ekim 1921, ilk günüm. Akşam bir anahtar, bir de boş defter verdiler."` + `???`: `"Bu sayfayı hatırlıyorum."` | `scenes/rooms/awakening_vigil.tscn:11` (ODA 04 `SDiary1`) | `scenes/rooms/experiment_authority.tscn:12` (ODA 18: S. = Shilda) + `scripts/autoload/game_state.gd:558-559` (Zaman Çizelgesi `diary > 0` olunca ODA 04'te hemen `"Ses ve Hafıza Kliniği açıldı. Araştırma Yardımcısı S., ilk gözlem defterini tutmaya başladı."` açıyor!). Hem `???` 1921'den beri orada olduğunu 14 oda erken belli ediyor hem 1995 paravan adı "Ses ve Hafıza Kliniği" 1921 kuruluşuna yazılmış (K-07 & R8 ihlali). | **çelişkili** |
| 12 | `"O kırmızı yarığa yaklaşma. Seni daha önce de yuttu."` (`min_deaths >= 3`: `"Yine sen. O yarığa her düşüşünü saydım."`) | `data/dialogue/awakening_vigil.json:5` (ODA 04 `meeting`) | `scenes/rooms/awakening_vigil.tscn` içinde **kırmızı yarık yok** (`MemoryStrip` ODA 03 `awakening_passage.tscn:259`'da kaldı; ODA 04'te yalnız `VigilShades` var). | **çelişkili** |
| 13 | `"Ben bu odalardan çıkamam. Git."` | `data/dialogue/awakening_vigil.json:9` (ODA 04) | `scenes/rooms/experiment_authority.tscn:12` (ODA 18), `data/dialogue/mirrors_1927.json:11` (ODA 25), `scripts/story/final_sequence.gd:171-178` (ODA 30: mühür kırılınca çıkış açılıyor) | **bağlı** |
| 14 | `"Mart 1923’te ilk kırmızı çiçeği buldum, nisanda fideler çürüdü. Mayısta serayı kapatıp anahtarı bana verdiler."` + `"Duvar boyu sarmaşık, kılıç kesmiyor... Buraya çiçekli bir beden getirirsem dallar çekilir."` | `scenes/rooms/decay_vines.tscn:38,166` (ODA 05 `SDiary2` + `VineSign`) | `scenes/rooms/awakening_s_room.tscn:83` (ODA 01A: `"Sera: Mayıs 1923’te kapatıldı."`), `data/dialogue/decay_greenhouse.json:5` (ODA 07: `"Kilidin üstünde 1923 yazıyor."`). Ancak kırmızı çiçeğin neden sarmaşığı yaktığı / elde ışık gibi parladığı (`scripts/world/flower_source.gd:6`) hiç açıklanmıyor. | **zayıf** |
| 15 | `"Orada dur. Mührün öbür ucu bende."` / `"Koridorda benden uzak dur. Mühür orada beni üstüne salıyor."` / `"Bu çiçeklere kim bakıyor?"` | `data/dialogue/decay_greenhouse.json:5-9` (ODA 07 `shared_seal`) | Koridor saldırısı: `data/dialogue/decay_shilda_wall.json:5-6` + `scripts/world/encounter_zone.gd:60` (ODA 08); çiçeklere bakan: `data/dialogue/decay_garden.json:8` (ODA 09: `"Çiçekler için. Onlara ben bakıyordum."`). `"Mührün öbür ucu bende"` sözü ise seradaki tek saksıyla nasıl bağlı olduğu belirsiz. | **bağlı** *(saksı-mühür bağı zayıf)* |
| 16 | `"Tek bir kırmızı çiçek. Her uyandığımda yanımda bulduğumun aynısı."` + `"Her düştüğünde yanına o kırmızı çiçeği koyan bendim."` | `scripts/story/decay_flower_evidence.gd:34` (ODA 09), `scripts/ui/cinematic_overlay.gd:41` (`cs02_shilda_garden`, ODA 09) | `data/dialogue/experiment_intake.json:8` (ODA 16: `"Unutursan diye onu seradan koparıp cebine ben koydum."`), `scenes/rooms/core_memory_vault.tscn:115` (ODA 28: `"Araştırma Yardımcısı S., eşiğe bir çiçek bıraktı."`), `scenes/rooms/core_bloom_garden.tscn:117` (ODA 29). (Küçük pürüz: oyuncu ODA 01'de uyanınca yanında etkileşimli çiçek görmüyor, yalnız cesedinde görüyor.) | **bağlı** |
| 17 | `"Senden önce içeri bir dosya düştü. Adın üstünde yazıyordu."` | `scripts/keeper/keeper_controller.gd:966` (ODA 09 isim sahnesi) | `scenes/rooms/experiment_cells.tscn:17` (ODA 15), `data/dialogue/experiment_intake.json:5` (ODA 16), `scenes/rooms/experiment_authority.tscn:12` (ODA 18: `"1995, nakil belgesi, Denek 14: Noroi."` / `"Senin dosyan gelince hesapladım, altmış sekiz yıl."`) | **bağlı** |
| 18 | `"Yine geldin, Noroi. Kurucu hakkında iki kayıt var. Birinde kurtarıcı yazıyor, ötekinde kapıyı kilitleyen. İkisinde de imza kazınmış."` + kanıt: `"...imzalar kazınmış, en altta 1995 yazıyor."` | `scenes/rooms/library_hall.tscn:138,141` (ODA 10 `HallBeat`) | **Karşılığı yok:** (a) Arşivci'nin Noroi'nin adını nereden bildiği ve neden *"Yine geldin"* dediği hiç açıklanmıyor. (b) Oyunda Kurucu'ya *"kurtarıcı"* diyen hiçbir kayıt yok. (c) Konuşmada `1995` geçmediği hâlde günlük kanıtı `"en altta 1995 yazıyor"` diyor. | **havada** |
| 19 | **7 Parçalanmış Ruh** (ODA 10'da 2, ODA 18'de 2, ODA 19'da 3 ruh düşmanı + günlükte `"Parçalanmış Ruhlar 0/7"`) | `scripts/autoload/soul_manager.gd:17-33`, `scripts/ui/journal_ui.gd:535-538` (ODA 10+) | `scripts/story/final_sequence.gd:302-306` (ODA 30: `"Hepsini getirdin. Senden önce kalanlar artık çıkabilir."`). Oyun boyunca **hiçbir karakter veya kayıt** bu 7 ruhun kim olduğunu, neden saldırdığını ve toplayınca ne olacağını tanıtmıyor (`CANON_SPINE_2026.md` §3.4.5'teki Arşivci repliği eklenmemiş; üstelik ruh sayısı 9'dan 7'ye inmiş). | **havada** |
| 20 | `"Gece iki kez çaldım, sonra sustum."` / `"Beş yaprağım kaldı, gerisi döküldü."` / `"Kapanırken tek bir kez vurdum."` | `scripts/story/library_witness_room.gd:12,24,36` (ODA 11) | `scenes/rooms/library_witness.tscn:181` (`WitnessSeal` = `251`). Oda içi karşılığı tam. | **bağlı** |
| 21 | 1927 saati (3), 1995 saati (9), cep saati (6) + kadran etiketleri `("1927", "1995", "03:14")` + Zaman Çizelgesi 1927 kilidi | `data/dialogue/library_clockroom.json:5-18`, `scenes/rooms/library_clockroom.tscn:76` (ODA 12), `scripts/autoload/game_state.gd:562-566` | İki çelişki: (a) 3. kadranın hedefi `6` (cep saati) ama etiketi `"03:14"` (1927 saati!). (b) `_visited("library_clockroom")` ODA 12'de Zaman Çizelgesi'nde `"17 Haziran, 03:14 · Mühür Gecesi — Kapılar dışarıdan kilitlendi"` bilgisini ODA 25'ten 13 oda önce açıyor. | **çelişkili** |
| 22 | `"Fotoğrafın altı: «Araştırma Yardımcısı S., ön sıra.»"` / `"Ön sıradaki kadının duruşu sana benziyor."` / `"Elinde küçük bir defter tutuyor."` | `data/dialogue/library_clockroom.json:20-26` (ODA 12 `clock_photo`) | `scenes/rooms/experiment_authority.tscn:12` (ODA 18: `"Araştırma Yardımcısı S. bendim."`), `scripts/world/s_room_shrine.gd:24` (ODA 01A) | **bağlı** |
| 23 | `"Eylül 1924–Haziran 1925: yasak rafın anahtarı bende. Eksik sayfalar Saatler Odası'nda."` | `scenes/rooms/library_page.tscn:15` (ODA 13 `SDiary3`), `scripts/world/s_room_shrine.gd:18` (ODA 01A) | **Karşılığı yok:** ODA 12 (`library_clockroom.tscn`) içinde eksik deney sayfası yok (yalnız 2 duvar saati, grup fotoğrafı ve kadranlar var). Oyuncu dönüp arasa bulamıyor. | **havada** |
| 24 | `"Kaydı sen mi sildin?"` / `"Hayır. Ben sadece kopyasını sakladım."` / `"Yetki kaydını arıyorsan deney hücrelerinin ötesinde."` | `scripts/story/page_order_puzzle.gd:138-142` (ODA 13) | `scenes/rooms/experiment_authority.tscn:12` (ODA 18 Yetki Dosyası). (Küçük pürüz: Noroi o ana dek "yetki kaydı" aradığını hiç söylemediği için soru biraz ani geliyor.) | **bağlı** |
| 25 | `"Kırık bir mührün yarısı. Kenarında bekçi damgası var."` / `"Diğer yarısı aynaların ardında."` | `scenes/rooms/library_forbidden_wing.tscn:105` (ODA 14 `Shard1`) | `scenes/rooms/mirrors_shrine.tscn:133` (ODA 24 `Shard2`), `scripts/world/core_crystal.gd:35` (ODA 30) | **bağlı** *(ancak bkz. #32)* |
| 26 | `NotchWall` `post_past_lines`: `"Kurucu Nisan'da bu kanadı kapattı. Haziran'da bütün kapıları mühürleyip gitti."` | `scenes/rooms/library_forbidden_wing.tscn:122` (ODA 14, `shilda_past_discovered` sonrası) | `data/dialogue/mirrors_1927.json:15` (ODA 25: `"Beni çıkarmaya geldi sandım. Altmış sekiz yıl kendimi buna inandırdım."`). `shilda_past_discovered` ODA 18'de açıldığı için ODA 18–24 arasında geri dönen oyuncu, Shilda'dan ODA 25'teki yanılgısıyla çelişen itirafı 7 oda erken duyuyor. | **çelişkili** |
| 27 | `"Ek işlem: göğüs, sol. Hafıza sıfırlandı."` + `Coat` sonrası `cs03_subject_14`: `"1995, Denek 14. O sesi bir daha duymak için imza attın. Göğsündeki kıymık seni ölümden döndürüyor; bedeli her seferinde unutmak."` | `data/dialogue/experiment_intake.json:7`, `scenes/rooms/experiment_intake.tscn:28` → `scripts/ui/cinematic_overlay.gd:43-44` (ODA 16) | `data/dialogue/core_threshold.json:7` (ODA 26: `"Göğsüm ısınıyor."`), `data/dialogue/core_memory_vault.json:9` (ODA 28), `scripts/story/final_sequence.gd:225-228` (ODA 30). `cs03_subject_14` hem ODA 28'in ("o ses için imza") hem finalin ("göğüsteki kıymık") iki büyük açılımını 12–14 oda erken yakıyor hem de `"bedeli her seferinde unutmak"` diyerek finalle çelişiyor. | **çelişkili** |
| 28 | `"1926. Yetki defterindeki sayılardan biri tutmuyor. Kurucu'ya gösterdim. Beni susturdu, masayı da kilitletti."` | `scenes/rooms/experiment_intake.tscn:31` (ODA 16 `SDiary4`), `scripts/world/s_room_shrine.gd:19` (ODA 01A) | **Karşılığı yok:** ODA 18 (`experiment_authority.tscn:12`) yetki dosyasında yalnızca 9 Mart 1927 kapatma reddi ve 1995 nakil belgesi var; 1926'da *hangi sayının* neden tutmadığı (ör. ölüm/denek sayısı) hiçbir yerde açılmıyor. | **havada** |
| 29 | `"2 Aralık 1927’de gün saymayı bıraktım."` + kanıt: `"Shilda’nın 9 Mart 1927 tarihli talebi reddedildi. 17 Haziran’da kapılar kilitlenince içeride kaldı, tam 68 yıl."` | `scenes/rooms/experiment_authority.tscn:12` (ODA 18 `AuthDeskScript`) | İki çelişki: (a) `scripts/world/s_room_shrine.gd:12,20` (ODA 01A) defterin **"Haziran 1927'de yarım kaldığını"** (`"Bu satırı bitiremeden saat durdu"`) söylüyor; eski `library_archive_vault` kaldırıldığı için "2 Aralık 1927" havada ve Haziran 1927 ile çelişkili kalıyor. (b) Konuşmada geçmeyen `"17 Haziran"` tarihi günlük kanıtıyla ODA 25'ten 7 oda önce sızıyor. | **çelişkili** |
| 30 | `"Denek 12 sise canlı girdi ve öldü. Ölümden sonra beden sisi emmeye devam etti. Karar: ölü bedenler lanete karşı kalkan olarak kullanılacak."` · **Buna karşılık:** `"Hücrelerin camı buğuluydu, içeride biri ağlıyordu."` / `"Duvarın ardında bir nefes var."` / `"Masalardan biri hâlâ sıcak."` | `scenes/rooms/experiment_quarantine.tscn:104` (ODA 19), `scripts/world/corpse.gd:553` (Deney ceset yankısı), `scripts/world/room_ambient.gd:12-13` (ODA 18–19 ortam fısıltısı) | Denek 12 ceset-kalkanı ODA 08/19/26 mekaniğiyle **bağlı**; ancak `corpse.gd:553` ve `room_ambient.gd:12-13` tesiste 1927'den beri yaşayan kimse olmadığı (CANON §1.2) hâlde içeride canlı biri varmış gibi çelişki yaratıyor. | **çelişkili** |
| 31 | *(V3'te yeniden yazılıyor)* `"Aynalara uzun bakma."` / `"Neden?"` / `"İçlerinde kalanlar oldu."` · ve `"Bu aynalarda yoksun. Neden hiçbir camda yansıman çıkmıyor?"` / `"Mührün tuttuğu kişinin yansıması olmaz."` | `scripts/keeper/keeper_controller.gd:815-817` (ODA 21–23), `scripts/story/story_beat.gd:65-66` (ODA 22) | `keeper_controller.gd:815` karşılıksız (**havada** — aynanın içinde kalan kimse görünmüyor); `story_beat.gd:66` `mirrors_gallery.tscn:63` (`SDiary5`) ile **bağlı**. *(Not: V3 kapsamı — Bölüm 3'te öneri yazılmadı.)* | **havada** *(V3)* / **bağlı** *(V3)* |
| 32 | `"Kırık camdaki yüz benim ama çok daha yaşlı. Gerçekten bu kadar yıl mı geçti?"` | `scenes/rooms/mirrors_labyrinth.tscn:98` (ODA 23 `Shard`) | **Karşılığı yok / çelişkili:** İçeride zaman 03:14'te donmuş (K-04), Noroi de 1995'te girdi ve yaşlanmadı. Aynadaki "çok daha yaşlı yüz" ne açıklanıyor ne başka bir yerde anılıyor. | **havada** |
| 33 | `"Mührü tek başına kıramazsın."` / `"Mührün öbür yarısında benim adım kazılı."` / `"İki isim, tek mühür. Çekirdek'tekini tek başıma açamayacağım."` | `scenes/rooms/mirrors_shrine.tscn:93,133` (ODA 24 `ShrineEcho` + `Shard2`) | (a) `Shard1` (`library_forbidden_wing.tscn:105`) `"bekçi damgası"` taşır, isim değil; 1927 mührünün yarısında Noroi'nin 1995 adının neden kazılı olduğu hiç açıklanmıyor. (b) ODA 29'da `"Buradan tek başıma çıkacağım"` (`core_bloom_garden.tscn:62`) seçilse de ODA 30'da mühür tek başına kırılıyor (`final_sequence.gd:171-178`). | **çelişkili** |
| 34 | `"17 Haziran 1927, 03:14. Çekirdek eşiği aştı. Araştırma Yardımcısı S. içeride, çıkış dışarıdan mühürlendi. İmza: X."` / `"Beni çıkarmaya geldi sandım."` + `cs04_night_1927`: `"Klinikteki tüm saatler durdu."` | `data/dialogue/mirrors_1927.json:10-15` (ODA 25), `scripts/ui/cinematic_overlay.gd:48` (ODA 25) | `scripts/story/final_sequence.gd:191-203` (ODA 30: X'in gelişi, `"Kasten mi kapattınız kapıyı?"` / `"Olmadı, Shilda."` / `"Bırakmadım, izledim."`). Ana olay örgüsü tam **bağlı** (yalnız `cs04_night_1927` 1927 için 1995 paravan adı olan `"Klinikteki"` kelimesini kullanıyor). | **bağlı** |
| 35 | `"Kayıt|Emilim gerçekleşmedi. Çekirdek kaydı açık bıraktı."` | `scenes/rooms/core_memory_vault.tscn:115` (ODA 28 `Vault`) | **Karşılığı yok:** "Emilim" terimi oyunun başka hiçbir satırında geçmiyor; Çekirdek'in neyi emdiği (ruhları mı, hafızayı mı?) anlaşılmıyor. | **havada** |
| 36 | ODA 29 `"Buradan tek başıma çıkacağım."` seçimi vs. ODA 30'da Shilda ile konuşunca `"Bana… güvenebilir misin?"` → `"Güveniyorum."` → `"Öyleyse kristale birlikte gidelim. Mührü ikimiz kırarız."` | `scenes/rooms/core_bloom_garden.tscn:62,131-133` (ODA 29) → `scripts/keeper/keeper_controller.gd:771-777` (ODA 30 `core`) | `scripts/story/final_sequence.gd:255-260` (`apart` kapanışında `"Ayrı yürümeyi ben seçtim; Shilda açık kapıdan çıkıp gitti."`). ODA 29'da "tek başıma" seçilince `trusted` false kaldığı için `keeper_controller.gd:771` koşulu ODA 30'da hâlâ tetikleniyor ve Noroi'ye otomatik "Güveniyorum, birlikte gidelim" dedirtip hemen ardından ayrılık finalini oynatıyor! | **çelişkili** |
| 37 | Finalde X göğüsten kıymığı çekince Shilda (X henüz söylemeden): `"Göğsündeki kıymığı söktünüz… Onu hayatta tutan oydu!"` → hemen sonra X: `"Sana yerleştirdiğim Çekirdek kıymığı olmasaydı ilk ölümünde silinirdin."` | `scripts/story/final_sequence.gd:225,227` (ODA 30 Final) | `CANON_SPINE_2026.md` §1.3 ("Shilda kıymığı finale kadar bilmez"); ODA 16 `experiment_intake.json:7`'de yalnız `"Ek işlem: göğüs, sol"` yazıyordu, Shilda bunun Çekirdek kıymığı olduğunu ve Noroi'yi hayatta tuttuğunu X'ten önce bilemez. | **çelişkili** |
| 38 | ODA 01A duvar notları & defter: `"Balkon: “Anne, burada gökyüzü yok.” Kenarda: S."` / `"Salon: “Okuma izni: yalnız S.”"` / `"Lanet bu defterin yarım kaldığı yerde başladı, Noroi."` | `scenes/rooms/awakening_s_room.tscn:83` (`WallNooks1`), `scripts/world/s_room_shrine.gd:26` (`SDiaryShelf`) (ODA 01A) | (a) ODA 02'de `"Anne, burada gökyüzü yok"` mektubu artık yok (**havada**). (b) `library_reading_cell` kaldırıldığı için `"Okuma izni: yalnız S."` yazan bir salon yok (**havada**). (c) `"Lanet bu defterin yarım kaldığı yerde başladı"` hem K-01'le hem Şubat 1927'de laneti emen Denek 12 (`experiment_quarantine.tscn:104`) ile **çelişkili** (`CANON_SPINE_2026.md` §5.5'te yasaklı metin). | **çelişkili** |

### Kasıtlı Açık Bırakılan Bölüm II Kancaları (Düzeltme Gerektirmez)

| # | Kanca (Birebir Alıntı) | Konum | Gerekçe |
|---|---|---|---|
| K1 | `"Yüzü yırtılmış. Ama sesi hâlâ kulağımda."` (Noroi'nin kaybettiği yakının kimliği) | `data/dialogue/core_memory_vault.json:13` (ODA 28) | `CANON_SPINE_2026.md` K-08 / §6.4 S-1: Bölüm II kancası. |
| K2 | `"BOYUT 01..04"` / `"İlk boyuttan çıkmanız beklediğimden uzun sürdü."` / `"Diğer kapılar siz olmadan açılmıyor."` / `"Diğer kapılar hâlâ kilitli. BÖLÜM II · Yakında"` | `scripts/story/final_sequence.gd:221,232,516,521` (ODA 30) | Ana Bölüm II kurulumu. |
| K3 | `"Göğsündeki kıymık gitti. Bir daha ölürsen geri döner misin, bilmiyorum."` / `"Bir daha düşersem kalkamayabilirim."` | `scripts/story/final_sequence.gd:241-242,256` (ODA 30) | `CANON_SPINE_2026.md` K-18 / §6.4 S-2: Oyun sonrası serbest dolaşımla çelişmemek için bilinçli muğlaklık. |
| K4 | Arşivci'nin kendi kimliği (kütüphaneye bağlı yankı) | `scenes/rooms/library_hall.tscn:138` (ODA 10) | `CANON_SPINE_2026.md` §6.4 S-5: Bölüm I'de açıklanmaz *(yalnız "Yine geldin, Noroi" / "kurtarıcı" çelişkisi düzeltilmeli)*. |

---

## 2. Birden Çok Kez Tetiklenen Sözler (Bir Kez Bayrağı Olmayanlar)

Aşağıdaki noktalarda metin kalıcı veya oda-içi bir "görüldü" bayrağıyla (ya da kısa `repeat_line` ile) korunmadığı için aynı tam konuşma her etkileşimde/girişte yeniden oynuyor:

| # | Oda | Konum & Alıntı | Sebep Satırı |
|---|---|---|---|
| 1 | ODA 01 | `Awakening` `CorpsePlate`: `"İnince sürgü geri düşüyor. Plakada benim yerime bir beden kalmalı."` | `scripts/story/awakening_room.gd:21-22`: `_on_room_changed` her oda girişinde `_plate_hint_shown = false` yapıyor (bulmaca çözülene dek her dönüşte tekrar). |
| 2 | ODA 01–30 | Tüm `BloodThorn` noktaları: 3 satırlık `"Kırmızı kristal..."` + `body_line` + `"Bir daha dokunursam ne olacağını biliyorum."` | `scripts/world/blood_thorn.gd:185-194`: `_armed` her ölümde sıfırlanır (kalıcı bayrak yok); oyuncu aynı odada başka bir sebeple ölüp geri dönünce 3 satır baştan oynar. |
| 3 | ODA 01 + 03 | `awakening_rift_echo` (`"Kırmızı halka. Zemin yalan söylüyor... Sayı: üç, bir, dört."`) | `scripts/world/corpse.gd:520-521` ODA 01 cesedinde bu yankıyı oynatır; `scripts/world/echo_interactable.gd:28-34` (`RiftEchoStone`, ODA 03) `echoes_seen` kontrolü yapmadığı için her dokunuşta aynı 5 satır yeniden oynar. |
| 4 | ODA 02 | `Telescope` (`awakening_balcony.tscn:40-41`): 4–5 satırlık tam dürbün konuşması | `scenes/rooms/awakening_balcony.tscn:34-45` üzerinde `repeat_line` boş; `scripts/world/lore_point.gd:182` (`if _done() and repeat_line != "":`) atlanır ve tüm `lines` her etkileşimde tekrar oynar. |
| 5 | ODA 02 | `Photo` (`awakening_balcony.tscn:52`): 3 satırlık yırtık fotoğraf konuşması | `scenes/rooms/awakening_balcony.tscn:47-55` üzerinde `repeat_line` boş → `lore_point.gd:182` nedeniyle her seferinde 3 satır tekrarlanır. |
| 6 | ODA 07 | `GlassNote` (`decay_greenhouse.tscn:47-56`): 5 satırlık `shared_seal` konuşması | `scenes/rooms/decay_greenhouse.tscn:47-56` üzerinde `repeat_line` boş → `lore_point.gd:182` nedeniyle 5 satır her seferinde baştan oynar. |
| 7 | ODA 09 | `FlowerInspect` (`decay_flower_evidence.gd:34-36`): `"Tek bir kırmızı çiçek. Her uyandığımda yanımda bulduğumun aynısı."` | `scripts/story/decay_flower_evidence.gd:23-38`: hiçbir "görüldü" bayrağı yok; her etkileşimde aynı satır tekrarlanır. |
| 8 | ODA 10–30 | Shilda bölge konuşmaları (`library`, `experiment`, `mirrors`, `core`, `else`) — **özellikle ODA 21–23'te 3 odada aynı `"Aynalara uzun bakma / İçlerinde kalanlar oldu"` ve ODA 26–30'da 4 odada aynı `"Artık sona geldik / Korkuyor musun?"`** | `scripts/keeper/keeper_controller.gd:801-824` (`_queue_stage_talk`): hiçbir bölge/oda konuşuldu bayrağı yok; her etkileşimde ve aynı bölgedeki her odada aynı diyalog baştan oynar. *(Ayna satırları V3'te değişiyor.)* |
| 9 | ODA 11 | `ClockEcho`, `FlowerEcho`, `SealEcho` (`library_witness.tscn:133-173`) | `scripts/world/echo_interactable.gd:28-34`: `echoes_seen` kontrolü yok; her dokunuşta `"(gözlerin buğulanıyor)"` + yankı baştan oynar. |
| 10 | ODA 12 | `Clock1927` (5 satır) ve `Clock1995` (5 satır) (`library_clockroom.tscn:31-58`) | `scripts/world/ordered_relic.gd:107-110`: `ordered_relic` sınıfında hiç `repeat_line` / `seen` kısa dalı yok; 5 satırlık tam diyalog her etkileşimde baştan oynar. |
| 11 | ODA 16 | `Admission` (5 satır) ve `Coat` (6 satır) (`experiment_intake.tscn:52-77`) | `scripts/world/ordered_relic.gd:107-110`: tekrar koruması yok; 5 ve 6 satırlık diyaloglar her dokunuşta baştan oynar (`cs03_subject_14` `play_once` ile korunur ama diyalog tekrarlar). |
| 12 | ODA 20 | `InvertZone` (`mirrors_reverse.tscn:329-336`): `"Burada sağla sol yer değiştirmiş..."` / `"Geçti..."` | `scripts/world/control_invert.gd:12-13,41-54`: `_spoke` ve `_spoke_exit` yalnızca bellekte tutulur (kayıtta yok); kayıt yükleyince veya oyun yeniden açılınca tekrar oynar. |
| 13 | ODA 23 | `Hint` (3 satır) ve `Shard` (2 satır) (`mirrors_labyrinth.tscn:76-101`) | `scenes/rooms/mirrors_labyrinth.tscn:76-101` üzerinde `repeat_line` boş → `lore_point.gd:182` nedeniyle her seferinde tam metin tekrarlanır. |
| 14 | ODA 25 | `NightEcho` (`mirrors_1927.tscn:60-70`): **13 satırlık** büyük 1927 kırılma ve X ifşa sahnesi | `scripts/world/ordered_relic.gd:107-110`: tekrar koruması yok; 13 satırlık duygusal zirve her etkileşimde baştan oynar! |
| 15 | ODA 26 | `ThreshBeat` (`core_threshold.tscn:129`): 6 satırlık `"Buradan ikimiz de çıkacağız"` konuşması | `scripts/story/story_beat.gd:103-118` (`_core_threshold`): hiçbir `solved`/görüldü bayrağı kontrolü yok; her dokunuşta 6 satır baştan oynar. |
| 16 | ODA 27 | `SealBeat` (`core_seal_chamber.tscn:157`): 5 satırlık `"Deney başlatıldı... Üçü de koptu"` konuşması | `scripts/story/story_beat.gd:120-147` (`_core_seal_chamber`): `PuzzleManager.is_solved(&"core_seal")` kontrolü yok; 3 bağ kesildikten sonra her dokunuşta 5 satır baştan oynar. |
| 17 | ODA 29 | `BloomVeil` (`core_bloom_garden.tscn:224-230`): `"Perdeden Gölge Atılması ile geçmeliyim."` | `scripts/world/dash_line.gd:32,61`: `body_exited` her seferinde `_warned = false` yapar; perdeye yaklaşıp geri çekildikçe aynı fısıltı her defasında yeniden tetiklenir. |
| 18 | ODA 01A | `WallNooks1` (5 satır) ve `SDiaryShelf` (5 sayfa) (`awakening_s_room.tscn:77-87`) | `WallNooks1`'de `repeat_line` boş (`lore_point.gd:182`); `scripts/world/s_room_shrine.gd:79-85` `EXCHANGE`'i bir kezle sınırlar ama 5 `PAGES` satırını her etkileşimde baştan okutur. |

*(Not: `SDiary1–5` sahnelerinde Shilda'nın tepki satırı `first` bayrağıyla korunmuş, yalnız günlüğün kendi metni yeniden okunabiliyor — bu kabul edilebilir; `room_ambient.gd` ise her oda girişinde `_fired = false` yaptığı için aynı odaya her geri dönüşte aynı ortam toast'u tekrar çıkabiliyor.)*

---

## 3. Öncelik Sıralı Düzeltme Önerileri (Havada & Çelişkili Maddeler)

> Kural: En az yeni metinle mevcut nesne/oda/karakterlere bağlanır; yeni karakter/isim/lore yok; Noroi kısa ve kuru, Shilda ölçülü ve saklayan; çeviri kokusu ve aforizma yok. Ayna replikleri (`keeper_controller.gd:815`, `story_beat.gd:66`) V3'e bırakıldığı için kapsam dışıdır.

### P0 — Büyük Hikâye / Kurgusal Çelişkiler ve Erken Spoilerlar

1. **`cs03_subject_14` erken kıymık/ses spoilerı ve hafıza kuralı çelişkisi (`scripts/ui/cinematic_overlay.gd:43-44`, ODA 16)**
   - **Sorun:** ODA 16'da finalin iki sırrını (göğüsteki kıymık + ses için imza) 12–14 oda erken yakıyor ve `"bedeli her seferinde unutmak"` diyerek K-09 ile çelişiyor.
   - **Öneri:** Altyazıyı yalnızca ODA 16'da bilinenlere (1995 kabulü, hafızanın o gece silinmesi, sol göğüsteki iz) çek:
     - Satır 1: `"1995, Denek 14. Kendi imzanla girdin; o gece hafızanı sildiler."`
     - Satır 2: `"Sol göğsünde bir işlem izi var. O günden beri ölünce geri geliyorsun."`

2. **Finalde Shilda'nın kıymığı X'ten önce bilmesi (`scripts/story/final_sequence.gd:225`, ODA 30)**
   - **Sorun:** Shilda X daha açıklamadan `"Göğsündeki kıymığı söktünüz… Onu hayatta tutan oydu!"` diyor.
   - **Öneri:** Satır sırasını ve Shilda'nın tepkisini "gördüğüne şaşırma" olarak değiştir; kıymığın adını ve işlevini ilk kez X söylesin:
     - `Shilda`: `"Noroi!"`
     - `Shilda`: `"Göğsünden ne çıkardınız öyle…?"`
     - `X`: `"İhtiyacım olan şeyi aldım."`
     - `X`: `"Sana yerleştirdiğim Çekirdek kıymığı olmasaydı ilk ölümünde silinirdin."`

3. **ODA 29 "Tek başıma" seçimi → ODA 30 otomatik "Güveniyorum, birlikte gidelim" çelişkisi (`scripts/keeper/keeper_controller.gd:771`, ODA 30)**
   - **Sorun:** ODA 29'da `final_choice_together = false` seçen oyuncuya ODA 30'da Shilda hâlâ güven teklifi yapıp otomatik `"Güveniyorum / Mührü ikimiz kırarız"` dedirtiyor.
   - **Öneri:** `keeper_controller.gd:771` koşuluna `and EndingManager.explicit_final_choice() == null` ekle. Seçim `false` ise ODA 30'da Shilda yalnız şu kısa satırı söylesin:
     - `Shilda`: `"Kristal orada. Yolunu kesmeyeceğim."`

4. **Ölüm-unutma çelişkisi (`death_manager.gd:616-617`, `keeper_controller.gd:653,660`, `corpse.gd:569`, `core_bloom_garden.tscn:118`)**
   - **Sorun:** Bazı satırlar Noroi her ölümde hafızasını sıfırlıyormuş gibi yazılmış; oysa K-09'a ve oynanışa göre hafıza 1995 kabulünde bir kez silindi, ölümde yalnız beden kalıyor.
   - **Öneri:** "Her seferinde unuttun" dilini "kabuldeki kayıp / başlangıçtaki boşluk" diline çevir:
     - `death_manager.gd:616-617` (ilk ölüm): `Noroi`: `"Öldüm… ama geri geldim. Bedenim hâlâ orada duruyor."` / `"Başım boş, sadece cebimdeki defter duruyor."`
     - `keeper_controller.gd:653`: `"Bedenin soğuyor. Oda onu burada tutacak."` / `"Kalk. Yol yarım kaldı."`
     - `keeper_controller.gd:660` (tekrar ölüm baş üstü): `"Yine düştün."`
     - `corpse.gd:569`: `"Bedenim kaldı. Yol hâlâ aklımda."`
     - `core_bloom_garden.tscn:118`: `Noroi`: `"Başta seni yabancı sandım. Artık kim olduğunu biliyorum."`

5. **7 Parçalanmış Ruhun oyunda hiç kurulmaması + Arşivci'nin havada sözleri (`scenes/rooms/library_hall.tscn:138,141`, ODA 10)**
   - **Sorun:** Oyundaki 7 ruh (ODA 10, 18, 19) finalde hüküm veriyor ama kim oldukları hiç söylenmiyor; Arşivci ise `"Yine geldin, Noroi"`, var olmayan `"kurtarıcı kaydı"` ve konuşmada geçmeyen `"1995"` diyor.
   - **Öneri:** `library_hall.tscn:138` Arşivci diyaloğunu hem 7 ruhu kuracak hem tutarlı olacak biçimde sadeleştir (yeni karakter/isim yok):
     - `Arşivci`: `"Yeni biri. Bu kanatlarda yedi parçalanmış ruh dolaşıyor; Kurucu'nun deneyinden kalanlar."`
     - `Noroi`: `"Onlara ne olacak?"`
     - `Arşivci`: `"Toplarsan çıkış açıldığında serbest kalırlar. Bırakırsan burada sürünürler."`
     - `Noroi`: `"Raflar kilitli. Hangisinden başlayayım?"`
     - `Arşivci`: `"Kayıt A'nın kenarına düşülmüş: önce Saat, sonra Çiçek, en son Mühür."`
     - `evidence_body` (`library_hall.tscn:141`): `"Bu kanatlarda Kurucu'nun deneyinden kalma yedi parçalanmış ruh var. Kayıt A'daki sıra: önce Saat, sonra Çiçek, en son Mühür."`

6. **Zaman Çizelgesi ve Kanıt Erken Tarih/İsim Sızıntıları (`game_state.gd:558-574`, `experiment_authority.tscn:12`, `library_forbidden_wing.tscn:122`)**
   - **Sorun:** (a) 1921 maddesi ODA 04'te açılıyor ve 1995 adı olan `"Ses ve Hafıza Kliniği"` yazıyor. (b) 1927 maddesi ODA 12'de açılıp `"17 Haziran"` ve `"kapılar dışarıdan kilitlendi"` bilgisini 13 oda erken veriyor. (c) `BUGÜN · 03:14` cep saatiyle çelişiyor. (d) ODA 18 `ev_authority_desk` `"17 Haziran"` sızdırıyor. (e) ODA 14 `NotchWall` `post_past_lines` ODA 18 sonrası Shilda'ya `"Haziran'da bütün kapıları mühürleyip gitti"` dedirterek ODA 25 yanılgısını bozuyor.
   - **Öneri:**
     - `game_state.gd:558-559`: 1921 kilidi `has_story_flag(&"shilda_past_discovered") or _visited("library_forbidden_wing")`; metin: `"Hafıza Koruma Deneyi başladı. Araştırma Yardımcısı S. ilk gözlem defterini tuttu."`
     - `game_state.gd:562-566`: 1927 kilidi `_visited("mirrors_1927")` (veya ODA 12 için nötr ön-metin: `"1927 · Durmuş Saatler — Duvar saatleri 03:14'te durmuş. O gece ne olduğu hâlâ kayıp."`, `mirrors_1927` sonrası 17 Haziran açılır).
     - `game_state.gd:574`: `"BUGÜN · 06:00"` yerine `"BUGÜN"` sabit kalsın (ya da `"BUGÜN · 6"`).
     - `experiment_authority.tscn:12` `ev_authority_desk`: `"17 Haziran'da"` → `"Haziran 1927'de kapılar kilitlenince içeride kaldı, tam 68 yıl."`
     - `library_forbidden_wing.tscn:122` `post_past_lines`: `"Haziran'da bütün kapıları mühürleyip gitti."` → `"Haziran'da kapılar kilitlendi. O günden beri bu duvarların içindeyim."`

### P1 — Oda İçi Çelişkiler ve Kaldırılmış Oda Artıkları

7. **ODA 01 cesedinin ODA 03 yarık yankısını çalması (`scripts/world/corpse.gd:520-521`, ODA 01)**
   - **Sorun:** `room.begins_with("awakening")` yüzünden ODA 01 cesedi `"Kırmızı halka. Zemin yalan söylüyor. Sayı: üç, bir, dört"` diyor.
   - **Öneri:** Koşulu `room == "awakening_passage"` yap; ODA 01'deki ilk ceset normal `_build_echo_entry()` oynatsın. İlk ceset repliği (`corpse.gd:123-124`) de: `"Bu benim kıyafetim. Demek gerçekten burada kaldı."`

8. **ODA 04 `awakening_vigil.json:5` odada olmayan "kırmızı yarık" + `SDiary1` erken itirafı (`awakening_vigil.tscn:11`)**
   - **Sorun:** ODA 04'te kırmızı yarık yok; ayrıca `SDiary1` (1921) okuyunca `???` `"Bu sayfayı hatırlıyorum"` diyerek 1921 geçmişini 14 oda erken belli ediyor.
   - **Öneri:**
     - `awakening_vigil.json:5`: `"O kırmızı yarığa yaklaşma. Seni daha önce de yuttu."` → `"Sağdaki gölgelere dikkat et. Biri seni kapıya götürür, ötekiler yanıltır."` (`min_deaths >= 3`: `"Yine sen. Sağdaki gölgelerden yalnız biri doğru yolu bilir."`).
     - `awakening_vigil.tscn:11` (`SDiary1` `???` satırı): `"Bu sayfayı hatırlıyorum."` → `"O defterin yeri burası değil. Bırak."` (ölçülü ve saklayan Shilda).

9. **ODA 01A S.'nin Odası kaldırılmış oda atıfları ve tarih/lanet çelişkileri (`awakening_s_room.tscn:83`, `s_room_shrine.gd:12,18,20,26`, `experiment_authority.tscn:12`)**
   - **Sorun:** (a) ODA 02'de olmayan `"Anne, burada gökyüzü yok"` mektubu ve olmayan `"Okuma izni: yalnız S."` salonu anılıyor. (b) `"Lanet bu defterin yarım kaldığı yerde başladı"` K-01 ve Denek 12 (Şubat 1927) ile çelişiyor. (c) ODA 18 `"2 Aralık 1927"` ile ODA 01A `"Haziran 1927'de yarım kalır"` çelişiyor.
   - **Öneri:**
     - `awakening_s_room.tscn:83` (`WallNooks1`) mevcut odalara bağlansın:
       - `"Kayıt|Balkon: “Altı boş. Dışarıyı gördüğüm her yıl için bir çentik.” Kenarda: S."`
       - `"Kayıt|Sera: “Mayıs 1923’te kapatıldı.” Altında: “1927, mühürden sonra yine çiçek açtı.”"`
       - `"Kayıt|Yasak Kanat: “Deney aksarsa kayıtları S. tutacak.”"`
     - `s_room_shrine.gd:26`: `"Lanet bu defterin yarım kaldığı yerde başladı, Noroi."` → `"Mühür beni bu defterin yarım kaldığı gece tuttu, Noroi."`
     - `experiment_authority.tscn:12`: `"2 Aralık 1927’de gün saymayı bıraktım."` → `"Haziran 1927’de saat durdu, bir süre sonra gün saymayı bıraktım."` (böylece ODA 01A'daki "Haziran 1927'de yarım kaldı" ile birebir uyuşur).

10. **ODA 13 `SDiary3` & ODA 01A: "Eksik sayfalar Saatler Odası'nda" havada vaadi (`library_page.tscn:15`, `s_room_shrine.gd:18`)**
    - **Sorun:** ODA 12 Saatler Odası'nda eksik deney sayfası yok.
    - **Öneri:** Mevcut ODA 13 (`library_page`) ve ODA 14 (`library_forbidden_wing`) nesnelerine bağla:
      - `library_page.tscn:15`: `"Eylül 1924–Haziran 1925: yasak kanadın anahtarı bende. Koparılan sayfaları buraya sakladım."`
      - `s_room_shrine.gd:18`: `"1924–1925. Yasak kanadın anahtarını aldım. Koparılan sayfaları kütüphaneye sakladım."`

11. **ODA 16 `SDiary4`: "Yetki defterindeki sayılardan biri tutmuyor" havada ipucu (`experiment_intake.tscn:31`, `experiment_authority.tscn:12`)**
    - **Sorun:** Hangi sayının tutmadığı hiç bağlanmıyor.
    - **Öneri:** Mevcut 13 denek / 7 ruh / ölüm kaydı gerçeğine tek cümleyle bağla:
      - `experiment_intake.tscn:31` (`SDiary4`): `"1926. Kabul defterinde on üç ad var ama yaşayan sayısı tutmuyor."` / `"Kurucu'ya gösterdim. Beni susturdu, yetki masasını kilitletti."`
      - `s_room_shrine.gd:19`: `"1926. Kabul defterindeki denek sayıları tutmuyordu. Kurucu dosyayı kilit altına aldı."`

12. **ODA 12 `ClockDials` etiket hatası (`scenes/rooms/library_clockroom.tscn:76`)**
    - **Sorun:** 3. kadranın hedefi `6` (Noroi'nin cep saati), etiketi `"03:14"`.
    - **Öneri:** `labels = PackedStringArray("1927", "1995", "Cep Saati")` (veya `"Bugün"`).

13. **ODA 23 `Shard`: "Kırık camdaki yüz benim ama çok daha yaşlı" (`scenes/rooms/mirrors_labyrinth.tscn:98`)**
    - **Sorun:** Zaman donmuş (K-04), yaşlı Noroi hiçbir yere bağlanmıyor.
    - **Öneri:** Mevcut ölüm/döngü temasına bağla:
      - `"Noroi|Kırık camda kendi yüzüm var ama gözlerim yorgun; sanki bu yolu kaç kez yürüdüm."`
      - `"Noroi|Kenarına bir satır kazınmış. O gecenin kaydı tapınağın ötesindeki odadaymış."`

14. **ODA 24 `Shard2` & `ShrineEcho`: "Benim adım kazılı / tek başına kıramazsın" çelişkisi (`scenes/rooms/mirrors_shrine.tscn:93,133`)**
    - **Sorun:** 1927 mühründe Noroi'nin adı neden kazılı olduğu açıklanmıyor ve ODA 29'da "tek başıma" seçilince de mühür kırılabiliyor.
    - **Öneri:**
      - `Shard2` (`mirrors_shrine.tscn:133`): `"Noroi|Mührün öbür yarısı. Üstünde Çekirdek işareti var; ikisi birbirine oturuyor."` / `"Noroi|İki parça da tamam. Artık Çekirdek kapısı açılır."`
      - `ShrineEcho` (`mirrors_shrine.tscn:93`): `"Yansıma|Mührü kırmaya yaklaştın. Shilda hâlâ aynı kapının önünde."`

15. **ODA 28 `Vault`: "Emilim gerçekleşmedi" havada terimi + Fotoğraf tekrarı (`core_memory_vault.tscn:115`, `core_memory_vault.json:11`, `experiment_intake.json:13`)**
    - **Sorun:** "Emilim" oyunda tek seferlik tanımsız terim; Noroi fotoğraf yazısını ODA 02'de okuyup ODA 28'de ilk kez görüyormuş gibi söylüyor.
    - **Öneri:**
      - `core_memory_vault.tscn:115`: `"Kayıt|Emilim gerçekleşmedi. Çekirdek kaydı açık bıraktı."` → `"Kayıt|İlk ölümde kayıt kapanmadı. Çekirdek deneyi açık bıraktı."`
      - `core_memory_vault.json:11`: `"Fotoğrafın arkasında benim yazım var: «Sesini kaybetmeyeceğim.»"` → `"İki yarıyı da buldum, yüzü yok. Arkasında yine o yazı: «Sesini kaybetmeyeceğim.»"`

16. **P2 — Küçük Tutarlılık Temizliği (Balkon 6 vs 7 çentik, `journal_ui.gd` mahzen artığı, `corpse.gd` & `room_ambient.gd` canlı insan çelişkisi, `cs04_night_1927` "Klinikteki")**
    - `scenes/rooms/awakening_balcony.tscn:41`: `"yedi çentik"` → `"altı çentik"` (`core_memory_vault.json:8`'deki `"Altı yıl yanında çalıştım"` ile birebir tutar).
    - `scripts/ui/journal_ui.gd:528`: Emekli `awakening_seal` / `awakening_crypt` artığı olan `"Mühür: ... İzler balkondaki mercekte, mahzendeki tablette ve yatakta."` bloğu 31 odada artık tetiklenmemeli (eski kayıt göçü hariç).
    - `scripts/world/corpse.gd:553`: `"Hücrelerin camı buğuluydu, içeride biri ağlıyordu."` → `"Hücrelerin camı buğuluydu, koridor sessizdi."` (`CANON_SPINE_2026.md` §1.4).
    - `scripts/world/room_ambient.gd:12-13`: `"Duvarın ardında bir nefes var."` → `"Duvarın ardında ince bir esinti var."`; `"Masalardan biri hâlâ sıcak."` → `"Masadaki kâğıt hâlâ kıpırdıyor."`
    - `scripts/ui/cinematic_overlay.gd:48` (`cs04_night_1927`): `"Klinikteki tüm saatler durdu."` → `"Tesisteki tüm saatler durdu."`

---

## 4. "Vay Be" Anı Önerileri (En Fazla 5 · Mevcut Varlıklarla)

Erken odada sıradan bir ayrıntı gibi görünen, geç odada bütün taşları yerine oturtan 5 küçük ekleme (sıfır yeni görsel/karakter/lore):

1. **"Saat değil, göğsün solu" (ODA 01 → ODA 16 → ODA 26 → ODA 30)**
   - **Erken kurulum (ODA 01, `pocket_watch_inspect.gd:30`):** `"Saat durmuş ama camın ardından hâlâ tıkırtı geliyor."` yerine: `"Saat durmuş. Yine de bir tıkırtı var; saatten değil, göğsümün solundan geliyor."`
   - **Geç karşılık:** Oyuncu bunu ODA 01'de kalp atışı/panik sanır. ODA 16'da `"Ek işlem: göğüs, sol"` kaydını, ODA 26'da `"Göğsüm ısınıyor. Çekirdeğe yaklaştıkça artıyor"` satırını okuyunca irkilir; ODA 30'da X sol göğüsten Çekirdek kıymığını çekince ODA 01'deki o ilk cümle bir anda anlam kazanır.

2. **Kopuk Saat Kayışı (ODA 01 → ODA 16)**
   - **Erken kurulum (ODA 01, `pocket_watch_inspect.gd:31`):** `"Duvardaki üçü on dört geçe durmuş. Benimkiyle tutmuyor."` satırına kısa bir gözlem ekle: `"Kayışı kopmuş; akrebi altıda. Duvardaki üçü on dört geçe durmuş."`
   - **Geç karşılık (ODA 16, `experiment_intake.json:12`, mevcut):** `"Askıdaki paltonun iç cebinde saatimin kayışı var."` — Oyuncu 15 oda sonra paltodaki kayışı bulunca kabul gününde üstünün zorla değiştirildiğini ve saatinin orada koptuğunu kendi kafasında birleştirir.

3. **Tırnak Çentiklerinden "Ellerim…"e (ODA 02 → ODA 08 → ODA 14 → ODA 21 → ODA 30)**
   - **Erken kurulum (ODA 02, `awakening_balcony.tscn:40` pre-past satırına ekle):** `"Merceğin kenarına tırnakla altı çizik atılmış."` (kim attığı söylenmez).
   - **Geç karşılık:** ODA 08'de duvarda tırnak izleri (`decay_shilda_wall.json:5`), ODA 14'te duvarda gün çentikleri (`library_forbidden_wing.tscn:121`), ODA 21'de Shilda'nın `"Tırnağımla çiziyorum ki eksik kalmasın"` (`mirrors_gallery.json:9`) itirafı ve ODA 30'da mühür kırılıp insan formuna dönünce ilk sözünün `"Ellerim…"` (`final_sequence.gd:171`) olması, 68 yıl boyunca yalnız elleriyle zaman tutan Shilda'nın tüm izlerini tek bir çizgide toplar.

4. **Yatağın Dibindeki Taze Çiçek (ODA 01 → ODA 07 → ODA 16 → ODA 28)**
   - **Erken kurulum (ODA 01, `awakening.tscn:115` mevcut `Decor/Flowers` üstüne veya `main.gd:261` açılışına tek cümle):** `"Yatağın dibinde tek bir kırmızı çiçek duruyor; yaprakları hâlâ taze."`
   - **Geç karşılık:** Oyuncu başta bunu dekor sanır. ODA 07'de seranın 1923'te kapandığını, ODA 12'de içeride zamanın durduğunu, ODA 16'da Shilda'nın `"Unutursan diye onu seradan koparıp cebine ben koydum"` dediğini ve ODA 28'de otomatik terminal kaydının `"Araştırma Yardımcısı S., eşiğe bir çiçek bıraktı. Görev dışı."` yazdığını görünce, o çiçeğin 1995 gecesinden beri zaman donduğu için solmadığını fark eder.

5. **Grup Fotoğrafındaki Camın Arkasındaki Gölge (ODA 12 → ODA 25 → ODA 28 → ODA 30)**
   - **Erken kurulum (ODA 12, `library_clockroom.json:20`, `clock_photo`):** Mevcut `"Camın altında tozlu bir fotoğraf. Sıradaki herkesin yüzü silinmiş."` satırının arkasına tek cümle: `"En arkada, camın gerisinde uzun bir gölge daha duruyor."`
   - **Geç karşılık:** Oyuncu bunu fotoğrafın karanlığı sanıp geçer. ODA 25'te Shilda `"Camın arkasında duruyordu. Işık yüzünü kapattı"` (`mirrors_1927.json:14`), ODA 28'de `"Altı yıl yanında çalıştım, yüzünü hep camın arkasından gördüm"` (`core_memory_vault.json:8`) dediğinde ve ODA 30'da X uzun siluetiyle belirdiğinde (`final_sequence.gd:191`), oyuncu ODA 12'deki fotoğrafta camın arkasından bakan o gölgenin X olduğunu bir anda hatırlar.
