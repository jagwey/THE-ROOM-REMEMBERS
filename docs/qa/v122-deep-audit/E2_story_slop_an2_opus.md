# E2 — Hikâye, Diyalog & Türkçe AI-Slop Cerrahisi (an2 · Opus 5.5)

> **Sürüm:** v1.22.0 (`1c34fb2`) · **Kapsam:** 31 aktif oda · salt-analiz (oyun dosyasına dokunulmadı)
> **Kanon referansı:** `docs/specs/CANON_SPINE_2026.md` (47-oda numaralı; bu rapor 31-oda ODA numarasını kullanır)
> **Durum:** ARTIMLI YAZIM — her grup bitince güncellenir. Kesilirse son yazılan grup geçerlidir.

## 31-oda ODA numarası (PROGRESS_ORDER)

01 awakening · 01A awakening_s_room · 02 awakening_balcony · 03 awakening_passage · 04 awakening_vigil ·
05 decay_vines · 06 decay_weight · 07 decay_greenhouse · 08 decay_shilda_wall · 09 decay_garden ·
10 library_hall · 11 library_witness · 12 library_clockroom · 13 library_page · 14 library_forbidden_wing ·
15 experiment_cells · 16 experiment_intake · 17 experiment_circuit · 18 experiment_authority · 19 experiment_quarantine ·
20 mirrors_reverse · 21 mirrors_gallery · 22 mirrors_unbroken · 23 mirrors_labyrinth · 24 mirrors_shrine · 25 mirrors_1927 ·
26 core_threshold · 27 core_seal_chamber · 28 core_memory_vault · 29 core_bloom_garden · 30 core

Önem: **P0** = hikâyeyi kıran / yanlış bilgi / oyuncuyu yanlış odaya yollayan · **P1** = belirgin kopukluk, spoiler, kanon çelişkisi, göze batan slop · **P2** = cila.

---

## Grup A — Uyanış + Çürüme diyalogları (`awakening_*`, `decay_*` JSON)

### E2-01 · P1 · Sera zaman çizelgesi üç yerde birbirini yalanlıyor
- [decay_greenhouse.json:13](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_greenhouse.json:13) `@shilda`: «Bu sera ilk günden beri burada. Ben geldiğimde de çiçekteydi.» (→ Ekim 1921 çiçekte)
- [memory_shrine.gd:34-40](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/memory_shrine.gd:34) «Mart 1923. Serada ilk fide öldü… Mayıs 1923. Müdür serayı kapattı» (→ 1923 çürüme + kapanış)
- [awakening_s_room.tscn:83](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/awakening_s_room.tscn:83) «Sera: “Pazartesi, 1927. S. ilk çiçeği buldu.”» (→ ilk çiçek 1927)
- Kanon §1.1: «Mart 1923 seranın ilk çiçeklenmesi».
- **Sorun:** Oyuncu aynı serayı üç farklı yılla duyuyor (1921 çiçekte / 1923 çürüdü ve kapandı / 1927 ilk çiçek). Ayrıca 1923'te "kapatılan" sera şimdi canlı ve kırmızı yapraklı.
- **Öneri (tek hat: 1921 bina, 1923 çürüme, 1927 ilk çiçek = mühürden sonra geri gelen hayat):**
  - greenhouse:13 → «Bu sera benden önce de buradaydı. Bir ara çürüdü; sonra kendi kendine yeniden açtı.»
  - s_room:83 → «Sera: “Haziran 1927. Kapanmış serada ilk çiçek açtı. S.”» (mühür gecesiyle bağlanır)
  - memory_shrine:36 «Müdür» → «Kurucu» (bkz. E2-03).

### E2-02 · P1 · Sera bulmacasının cevabı Shilda'nın ağzında (erken çözüm sızıntısı)
- [decay_greenhouse.json:8](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_greenhouse.json:8) «Hep ortadaki saksının başında diz çökerim. Dikeni orada; mühür bedeni orada tanır.»
- Aynı bilgi [puzzle_manager.gd:347](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/autoload/puzzle_manager.gd:347) kademe-2 ipucunda («Camdaki not ortadaki saksıyı anlatıyor») kilitli; diyalog ise kademeyi ilk temasta atlıyor. Kanon §3.4.4 bu cümleyi açıkça "cevapsız" istiyor.
- **Öneri:** «Hep aynı saksının başında diz çökerim. Hangisi olduğunu cam söyler.»

### E2-03 · P2 · "Müdür" unvanı tek seferlik, kanonda yok
- [memory_shrine.gd:36](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scripts/world/memory_shrine.gd:36) «Müdür serayı kapattı, notlarımı bana bıraktı.» Oyunun geri kalanı "Kurucu" diyor (R5). Üçüncü bir otorite figürü var sanılıyor.
- **Öneri:** «Mayıs 1923. Kurucu serayı kapattı; notlarımı bana bıraktı.»

### E2-04 · P2 · Bahçe: "hâlâ taze → uğruyorsun" çıkarımı kanonla çelişiyor + yapay metafor
- [decay_garden.json:9-10](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_garden.json:9) Noroi: «Bankın önündeki çiçekler hâlâ taze. Buraya arada uğruyorsun.» · `@shilda`: «Uğruyorum; taşın soğuğu bana hâlâ nerede durduğumu söylüyor.»
- K-04: içeride çiçek solmaz; tazelik ziyaret kanıtı olamaz. İkinci satır "X bana Y'yi söylüyor" kalıbında çeviri-metafor.
- **Öneri:** Noroi: «Bankın önü temiz süpürülmüş. Buraya hâlâ geliyorsun.» · `@shilda`: «Geliyorum. Taş soğuk; oturunca nerede olduğumu unutmuyorum.»
- [decay_garden.json:6](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_garden.json:6) «Nöbet bitince burada otururdum, kimse görmezken ve ses çıkarmadan.» → «Nöbetten sonra burada otururdum. Kimse görmesin, kimse duymasın diye.»

### E2-05 · P2 · Nöbet Odası kapanışı: "iz seninle olacak" çeviri kokuyor; Noroi'nin repliği yerine oturmuyor
- [awakening_vigil.json:18-19](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/awakening_vigil.json:18) Noroi: «Gözümün önünde kal, yeter.» · `@shilda`: «Söz veremem, ama bıraktığım iz kapıya kadar seninle olacak.»
- Az önce "acele et" diyen birine Noroi'nin emir kipi kuru düşüyor; Shilda cevabı İngilizce "will be with you" kalıbı.
- **Öneri:** Noroi: «Bari gözümün önünden ayrılma.» · `@shilda`: «Söz veremem. Ama izim kapıya kadar gider; onu takip et.»

### E2-06 · P2 · Sera `greenhouse_glass`: kriptik aforizma
- [decay_greenhouse.json:23](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_greenhouse.json:23) «Dışarıdan her şey canlı görünür. İçeri girince anlarsın.» — anlamı boş, "bilge söz" kalıbı.
- **Öneri:** «Camın arkası sıcak, o yüzden. Elini dayarsan buğusu avucuna geçer.»
- [decay_greenhouse.json:25](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_greenhouse.json:25) «Senin için ilk değil. Benim için de.» — Noroi'nin daha önceki döngülerini ODA 07'de ima ediyor (bkz. E2-xx Ayna Tapınağı "Her döngüde"); kanonda Noroi'nin döngü geçmişi yok, yalnız ölüm-dönüş var. **Öneri:** «Bu odaya ilk kez geliyorsun. Ama yolun buradan geçen ilk kişi değilsin.»

### E2-07 · P2 · Sarmaşık Yolu "X değil, Y" kalıbı
- [decay_vines.json:5](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_vines.json:5) «Sarmaşıklar çiçekleri sarmış. Boğmuyor, tutuyor.» → «Sarmaşıklar çiçeklerin etrafına dolanmış ama ezmemiş. Korur gibi.»

### E2-08 · P2 · Çatlak Duvar: taktik talimat konuşmacılı satırda (K-16), üstelik isimsiz siluetten
- [decay_shilda_wall.json:6](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_shilda_wall.json:6) `@shilda` (stern): «Saldırırsam çatlak duvarın önünde dur, son anda çekil. Darbem seni değil, duvarı bulsun.»
- Saldıracak kişinin saldırıyı önceden anlatması mühür refleksi fikrini (istemsiz saldırı) zayıflatıyor; kanon §3.4.4 neden saldırdığını önce söyletiyor.
- **Öneri:** `@shilda`: «O izler benim. Mühür yaklaşanı bana durdurtuyor, istesem de istemesem de.» · Noroi: «O zaman ne yapacağım?» · `@shilda`: «Duvarın önünde bekle. Üstüne gelirsem son anda çekil.»

---

## Grup B — Kütüphane + Deney diyalogları (`library_*`, `experiment_*` JSON + aynı odaların satır içi `.tscn` diyalogları)

### E2-09 · P0 · Saatler Odası: cevap iki kez açıkça söyleniyor, üstelik cep saati satırı kendisiyle çelişiyor
- [library_clockroom.json:15](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/library_clockroom.json:15) Noroi: «Kadranlar hazır: 1927 için üç, 1995 için dokuz, 03:14 için altı.» → bulmacanın tam çözümü (3-9-6) ilk temasta. HINTS kademe sistemi (K-14) anlamsızlaşıyor.
- [library_clockroom.json:9](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/library_clockroom.json:9) `@shilda`: «Ona da bak; üç kadran 1927, 1995 ve 03:14 sırasını bekler.» → sıra da veriliyor (kanon §3.4.6 bunu "cevap sızıntısı, kalkar" diye işaretlemişti; geri gelmiş).
- [library_clockroom.json:6](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/library_clockroom.json:6) «Cebimdeki saat burada 03:14'e kilitli — ibresi altıda duruyor.» → saat hem 03:14'te hem altıda; okuyan için mantıksız. K-04'e göre cep saati **içeri girdiği anda (6)** durdu, 3:14 tesisin saati. Ayrıca üçüncü kadranın etiketi "03:14" olunca "03:14 için altı" iyice karışıyor (kanonda etiket "bugün").
- **Öneri:**
  - :6 → «Cebimdeki saat de durmuş. Ama 3:14'te değil; ibresi altıda kalmış.»
  - :9 → «Ona da bak. Üç kadranın altında üç zaman yazıyor; hangisi önce yaşandıysa o önce gelir.»
  - :15 → «Her saat başka bir yerde durmuş. Kadranlar galiba bunu soruyor.»

### E2-10 · P0 · Kabul Odası: "X" harfi ve Noroi'nin motivasyonu 9 oda erken (R10/R11 sızıntısı) + Shilda kıymığı biliyor
- [experiment_intake.json:14](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/experiment_intake.json:14) Noroi: «X onu bana geri vereceği vaadiyle bu belgeyi imzalattı.» → "X" kanonda ilk kez ODA 25 (`mirrors_1927`) imzasında görülmeli; burada ODA 16'da Noroi'nin ağzından, üstelik açıklamasız. 1927 Gecesi'ndeki "X. Yetki kaydındaki kazınmış imza da bu muydu?" anının vurucu etkisini öldürüyor.
- [experiment_intake.json:13](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/experiment_intake.json:13) «Yırtık fotoğraftaki kayıp ses dışarıda yitirdiğim yakınıma aitti.» → hafızası sıfırlanmış Noroi bunu bir paltodan çıkaramaz; kanonda bu R11 (ODA 28 `core_memory_vault`) ödülü. Cümle de çeviri kokuyor ("kayıp ses … aitti").
- [experiment_intake.json:16](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/experiment_intake.json:16) `@shilda`: «Sahte bir vaatle seni içeri alıp kıymığı taktılar.» → Kanon §1.3/§3.4.8: Shilda kıymığı **bilmez** (finale kadar). Ayrıca [experiment_intake.json:7](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/experiment_intake.json:7) «göğüs sol kıymık» kelimeyi adlandırarak kıymık zincirinin (ek işlem → kıymık tepkisi → göğüs ısınıyor → parça eksik) ilk halkasını atlıyor.
- [experiment_intake.json:17](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/experiment_intake.json:17) «Denek 14 benim. Şimdi teraziyi dengeleyip ötedeki devre odasına geçmeliyim.» → hedef metni diyaloğa gömülmüş, oyun-içi ses kırılıyor.
- **Öneri (`coat` seti tamamen):**
  - Noroi: «Askıdaki paltonun iç cebinde saatimin kayışı var. Bir de fotoğrafın yırtık öbür yarısı.»
  - Noroi: «Bu yarıda da yüz yok. Sadece bir omuz, bir el.»
  - `@shilda`: «Kabul günü bu paltoyu ben katladım.»
  - Noroi: «Paltoyu sen mi katladın? Gölgeler palto katlamaz.»
  - `@shilda`: «Bana Gölge diyen sensin. Ben hâlâ paltoyu katlarım.»
  - (:7) → «Ek işlem: göğüs, sol. Hafıza sıfırlandı.»

### E2-11 · P1 · Gözlem Hücreleri (`.tscn` satır içi): Noroi'yi 1927'de içerideymiş gibi anlatıyor; kopuk "kurucu değilim" satırı
- [experiment_cells.tscn:17](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_cells.tscn:17) (gömülü script)
  - Noroi: «Denek 14… Bu benim adım. Ben kurucu değilim — buraya denek olarak getirildim.» → Kimse Noroi'nin Kurucu olduğunu ima etmedi; cevapsız bir soruya cevap. "Denek 14" bir ad değil, numara.
  - Shilda: «Kurucu başlattı, Noroi. Sen içeride kaldın; sesler bedenlerinden koptu, oda onları sakladı.» → Noroi 1995'te geldi; "sen içeride kaldın" onu 1927 kırılmasının içine koyuyor (K-03/K-05 çelişkisi).
  - Shilda: «Kendi gözünle görmeden inanmazdın.» → klişe; ayrıca Shilda R7'yi (ODA 16) bir oda önce açıyor.
  - Tekrar satırı: «Artık biliyorum. Kabul Odası'na geçmeliyim.» → hedef metni diyalogda.
- **Öneri:**
  - Noroi: «Denek 14. Adımın yanında bir numara var. Demek buraya böyle girdim.»
  - Shilda: «Bu hücreler 1927'den kalma. Senin kaydın onlardan çok sonra yazıldı.»
  - Noroi: «Bunu baştan beri biliyordun.»
  - Shilda: «Numarayı biliyordum, gerisini değil. Gerisi Kabul Odası'nda.»
  - Noroi: «O zaman oradan başlayalım.»
  - Tekrar: Noroi: «Hücre A dört, Hücre B bir. Gerisi kabul kaydında.»

### E2-12 · P1 · Yetki Masası (`.tscn`): Shilda'nın gün sayımı kanonla ve S.'nin defteriyle çelişiyor; kod üç kez açık yazılı
- [experiment_authority.tscn:12](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_authority.tscn:12) Shilda: «Altmış sekiz yıl. Senin dosyan masaya düştüğünde günleri saymayı bıraktım.» → Kanon §1.1: S. gün saymayı **2 Aralık 1927**'de bıraktı (içeride gün geçmez); 1995'te değil. Ayrıca isim sahnesi "senden önce içeri bir kâğıt düştü" diyor, burada "masaya". 
- **Öneri:** «1927'den. Bu kâğıt düştüğünde saydım: altmış sekiz yıl.» (kanon §3.4.8 metni)
- Aynı dosya: «Yetki Mührü doğrulama özeti — Hücre A: 4 · Hücre B: 1 · Kabul 1995: 8. (Kod: 4-1-8)» + Noroi «Üç hane de burada yazılı: 4-1-8.» + [experiment_authority.tscn:136](/home/jagwey/Projects/THE-ROOM-REMEMBERS/scenes/rooms/experiment_authority.tscn:136) `intro_line` «…masadaki dosya özeti: 4-1-8.» + :139 `wrong_line` «Olmadı. Dosyadaki üç hane 4-1-8.» → Hücre A/B ve kabul formundaki haneleri toplatmanın (cells, intake `:9` "son hane: sekiz") hiçbir anlamı kalmıyor; HINTS `experiment_authority` kademe-3 (`puzzle_manager.gd:503`) zaten oyuncunun ilk gördüğü metin.
- **Öneri:** Özet satırını sil; Noroi: «Hücrelerde iki hane, kabul formunda bir hane vardı. Sırayla.» · `intro_line`: «Yetki mührü üç hane istiyor.» · `wrong_line`: «Olmadı. Haneleri bulduğun sırayla dene.»
- Ek slop: «Bendim, Noroi. Araştırma Yardımcısı S. — Shilda.» → «Bendim. Araştırma Yardımcısı S.» (adını zaten biliyor; "— Shilda" etiket gibi).

### E2-13 · P1 · Saatler Odası sarkacı: Shilda'yı hayalet gibi kurguluyor (K-01 ihlali)
- [library_clockroom.json:21-22](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/library_clockroom.json:21) Noroi: «Sen ise hâlâ yürüyorsun. Ya da süzülüyorsun.» · `@shilda`: «Dışarıda sayılmam, içeride de. Arada bir yerdeyim.»
- K-01: Shilda fiziksel, hayalet değil. "Süzülüyorsun / arada bir yerdeyim" tam tersini öğretiyor ve kriptik.
- **Öneri:** Noroi: «Ama sen hâlâ yürüyorsun.» · `@shilda`: «Yürüyorum. Yaşlanmıyorum sadece. Saatler gibi.»

### E2-14 · P2 · Saatler Odası fotoğrafı: anlamsız cümle
- [library_clockroom.json:32](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/library_clockroom.json:32) «…kapakları hep mürekkep olurdu.» → «…kapakları hep mürekkep lekesi olurdu.»
- [library_clockroom.json:7](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/library_clockroom.json:7) «O gece bir ses kayboldu. Saatler hâlâ o dakikayı bekliyor.» → kriptik; "bir ses" henüz kurulmadı. Öneri: «O gece bir şey koptu. Saatler o dakikadan ileri gidemedi.»

### E2-15 · P2 · Gözlem Hücreleri JSON: "anlamına gelmiyor" kalıbı + kopuk ilk Noroi cevabı
- [experiment_cells.json:7-9](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/experiment_cells.json:7) «Ben de kaçamadım.» (soru/bağlam yok) · «Denemek, çıkacağım anlamına gelmiyor.»
- **Öneri:** Noroi: «Benim de hücrem bunlardan farklı değil.» · … · Noroi: «Denemek yetmiyor ama.»

### E2-16 · P2 · Yasak Kanat: aforizma yığını
- [library_forbidden_wing.json:6,8](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/library_forbidden_wing.json:6) «Yasak olan kitap değildi, kimin okuduğuydu.» · «Ben de bir zamanlar bir satırdım.»
- **Öneri:** «Kitaplar yasak değildi. Kimin okuduğu yazılırdı.» · «Her okuyanın adı deftere girerdi. Benimki de.»
- Not: :8 "Ben de bir satırdım" + s_room «Okuma izni: yalnız S.» birlikte S.=Shilda'yı ODA 14'te (R8 = ODA 18 öncesi) doğrudan ima ediyor; yeni öneri bunu yumuşatmaz, ama "S." harfi geçmediği için kabul edilebilir.

---

## Grup C — Ayna + Çekirdek diyalogları ve **erişilemeyen (ölü) diyalog setleri**

### E2-17 · P0 · Kanonun omurga anlarının çoğu oyunda tetiklenmiyor (ölü JSON setleri)
`DialogueData.get_set()` yalnız `.tscn` içinde `dialogue_room/dialogue_set` export'u olan `lore_point`/`ordered_relic` düğümlerinden, `keeper_controller.gd:827` (`awakening_vigil/meeting`) ve emekli odalara ait `page_pickup.gd`/`observation_echo.gd`'den çağrılıyor. 31 aktif odanın sahnelerinde bağlı olan setler yalnızca şunlar: `decay_greenhouse/shared_seal`, `decay_shilda_wall/wall_marks`, `decay_garden/garden_bench`, `library_clockroom/clock_1927|clock_1995`, `experiment_intake/file|coat`, `mirrors_gallery/gallery_count`, `mirrors_1927/echo|night_window`, `awakening_vigil/meeting`.

**Hiçbir aktif sahneye bağlı olmayan 20 set** (repo genelinde `grep` sıfır sonuç):
`awakening_balcony/balcony_rail` · `awakening_vigil/vigil_log` · `decay_vines/vine_hold` · `decay_greenhouse/greenhouse_roots|greenhouse_glass` · `library_clockroom/clock_pendulum|clock_photo` · `library_forbidden_wing/forbidden_shelf` · `experiment_cells/cells_glimpse` · `experiment_intake/intake_ledger|intake_slip` · `mirrors_gallery/reflections|gallery_cracks` · `mirrors_shrine/shrine_bowl` · `mirrors_1927/night_pen` · `core_threshold/threshold_stone` · `core_memory_vault/vault_dust` · `core_bloom_garden/bloom_facing`.

Hikâyeye etkisi (kanon §3.2 R-kapıları):
| Kanon anı | Bulunduğu ölü set | Sonuç |
|---|---|---|
| **R6** «Araştırma Yardımcısı S., ön sıra» | `clock_photo` | S.'nin ilk belgesel izi yok; ODA 18'deki "S. … sendin" açılımı temelsiz. |
| **R11** Noroi'nin motivasyonu, «Sesini kaybetmeyeceğim» (Noroi'nin yazısı) | `vault_dust` | Final öncesi kişisel ödül yok; motivasyon yalnız Kabul'deki sızıntıdan (E2-10) öğreniliyor. |
| Kıymık zinciri halka 3 «Göğsüm ısınıyor» | `threshold_stone` | Finalde X'in kıymığı çekmesi (R12) kurulumsuz kalıyor. Halka 2 «Kıymık tepkisi olumlu» emekli `experiment_observation` ile gitti, halka 4 «Çekirdekten bir parça eksik» hiçbir yerde yok (`grep` sıfır). |
| **R9** «Ben de insandım» | emekli `experiment_observation.json` | Shilda'nın insanlık itirafı oyunda hiç geçmiyor. |
| 13 denek / «On dördüncüsü benim» | `intake_ledger` | "13 kayıtlı denek" sayısı oyunda yok. |
| «Altmış sekiz yıldır bu kapıyı açabilen olmadı» + iki mühür parçası | `threshold_stone` | Çekirdek eşiğinde Shilda tek satır konuşmuyor. |
| «O gecenin son satırı… mürekkep kurumadı» (K-04 kanıtı) | `night_pen` | Zaman donması açıklaması zayıflıyor. |

- **Öneri (W2b-Flow işi, metin değil):** Her ölü set için ilgili aktif odaya bir `lore_point` (veya mevcut bir dekora `dialogue_set`) bağlanmalı. Asgari öncelik: `clock_photo` (ODA 12), `intake_ledger` (ODA 16), `threshold_stone` (ODA 26), `vault_dust` (ODA 28). R9 için `experiment_observation.json`'daki itiraf satırları `experiment_quarantine` (ODA 19) ya da `experiment_authority` sonrasına taşınmalı (aşağıda E2-30).
- Bu setlerdeki metin kusurları (E2-05, E2-06, E2-13, E2-14, E2-15, E2-16, E2-18…) **şu an oyuncuya görünmüyor**; bağlanmadan önce düzeltilmeli.

### E2-18 · P1 · Bedenler Galerisi `reflections` (ölü set): Shilda'nın "daha önce söylemedim"i Kabul Odası'yla çelişiyor + terapi dili
- [mirrors_gallery.json:8-13](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/mirrors_gallery.json:8) «Çünkü hep kalktın. Ötekiler bir kez düştü.» → Noroi: «Bunu daha önce neden söylemedin?» — ama Shilda bunu ODA 16'da söyledi ([experiment_intake.json:24](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/experiment_intake.json:24) «Çünkü sen düşsen de dönüyorsun. Ötekiler dönmedi.»).
- «Benden saklayarak beni koruyamazsın.» · «Anladım. Bundan sonra ne biliyorsam söylerim.» · «İlerideki kapıyı açalım. Orada konuşmaya devam ederiz.» → kurumsal/terapi Türkçesi + dolgu. Shilda bir sonraki sette (`gallery_cracks`) yine "bana anlatma" diyor; vaat hemen bozuluyor.
- [mirrors_gallery.json:6](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/mirrors_gallery.json:6) «Cam onları buz tutmuş bir su gibi saklıyor, hiç bırakmıyor.» → yapay benzetme.
- **Öneri:**
  - `@shilda`: «Düştüğün her yer. Cam hepsini tutuyor.»
  - Noroi: «Hepsini hatırlıyorum. Ama bu kadar çok muydu?»
  - `@shilda`: «Çok. Ötekiler bir kez düştü; sen her seferinde kalktın.»
  - Noroi: «Bunu saymayı ne zaman bıraktın?»
  - `@shilda`: «Bırakmadım. Sadece sana söylemedim.»

### E2-19 · P2 · Galeri `gallery_count`: "Neden?" sorusuna "nasıl" cevabı
- [mirrors_gallery.json:27-28](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/mirrors_gallery.json:27) Noroi: «Neden sayıyorsun?» · `@shilda`: «Çentiği tırnağımla atarım; cam ince ince gıcırdar, sayı eksik kalmaz.»
- **Öneri:** `@shilda`: «Biri saymazsa düştüğün yer kaybolur. Tırnağımla atarım; cam gıcırdar ama sayı eksik kalmaz.»
- Not: `{deaths}` = 0 ise «Saydım: 0.» görünür (`dialogue_data.gd:32` `maxi(1, …)` yok; kanon §2.3 `maxi(1, deaths)` istiyordu). ODA 01 ölüm zorunlu olduğundan pratikte nadir; savunmacı düzeltme önerilir.

### E2-20 · P2 · 1927 Gecesi: "Kurucu sandım" mantık düğümü
- [mirrors_1927.json:13-14](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/mirrors_1927.json:13) «Kurucu'nun harfi. Bütün defterlerin altında aynı harf vardı.» · «Camın ardında biri vardı, ışık yüzünü kapattı. Kurucu sandım.»
- İmza zaten X = Kurucu diyor; "Kurucu sandım" oyuncuya "aslında başkasıydı" diye okunuyor. Asıl yanılgı "kurtarmaya geldi sandım" (bir sonraki satır). Ayrıca "bütün defterlerin altında aynı harf" → oyuncu hiçbir defterde X görmedi (kanon §1.2: X harfi bundan önce hiçbir belgede yok); Shilda'nın bu harfi 68 yıl görmezden gelmesi açıklanmalı.
- **Öneri:** «Kurucu'nun harfi. Defterleri hep böyle imzalardı; kazıyan da o.» · «Camın ardında biri vardı. Işık yüzünü kapattı ama duruşunu tanıdım.»
- [mirrors_1927.json:7](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/mirrors_1927.json:7) «O çığlık benimdi. Dokunma; bu gece yalnız izlenir, camı ısıtan ışık hâlâ orada.» → üç cümle bir satıra yapıştırılmış (bkz. E2-21). Öneri: «O çığlık benimdi. Dokunma; bu gece sadece izlenir.»
- `night_pen` (ölü) «Dosyamı böyle kapattılar.» vs kanon §1.1 "Kasım 1927 S. kaydı kendisi kapatır" → bağlanırsa «Dosyamı o gece böyle kapattı.» (tekil, X).

### E2-21 · P1 · Sistematik slop kalıbı: "duyusal ayrıntı yamaması"
Kanon §3.1 Shilda'dan "somut duyusal ayrıntı" istemiş; metinlerde bu, anlamla ilgisiz bir duyusal yan cümlenin noktalı virgül/"ama" ile cevaba yapıştırılması şeklinde mekanikleşmiş. Aynı kalıp 15+ satırda:
| Satır | Yamanmış kısım |
|---|---|
| [mirrors_shrine.json:10](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/mirrors_shrine.json:10) | «Buradayım. **Fitilin isi parmaklarıma bulaştı, ama** bildiğim kadarını anlatırım.» |
| [mirrors_shrine.json:6](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/mirrors_shrine.json:6) | «…**yağ kokusu bitince** gölgelerini burada bırakırlardı.» |
| [awakening_vigil.json:17](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/awakening_vigil.json:17) | «Nem bodrumdan çıkar; **o satırı yazan da her gece aynı küf kokusunu duyardı**.» |
| [experiment_intake.json:22](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/experiment_intake.json:22) | «Onlar çıkamadı. Defterin çıkış sütunu boş, **kenarları rutubetten kabarmış**.» |
| [mirrors_gallery.json:21](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/mirrors_gallery.json:21) | «Yeter. **Çatlaklardan soğuk bir hava sızıyor**, yürüyelim.» |
| [core_memory_vault.json:6](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/core_memory_vault.json:6) | «Küçük olan benim. **Demir o gün de buz gibiydi, avucum yapışmıştı.**» |
| [core_threshold.json:8](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/core_threshold.json:8) | «Taşın sıcak yarısı sana dönük. **Avucumu yaklaştırınca ben de o ısıyı duyuyorum.**» |
| [decay_greenhouse.json:27](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_greenhouse.json:27) | «Yol buraya çıkıyor; **camın buğusu her dönüşünde biraz daha kalınlaşıyor**.» |
| [library_clockroom.json:32](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/library_clockroom.json:32) | «…**kapakları hep mürekkep olurdu**.» |
| [core_bloom_garden.json:10](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/core_bloom_garden.json:10) | «Burada çiçek solmaz; **ama yaprakların sen geçerken titrediğini ilk kez görüyorum**.» |
| [decay_garden.json:10](/home/jagwey/Projects/THE-ROOM-REMEMBERS/data/dialogue/decay_garden.json:10) | «Uğruyorum; **taşın soğuğu bana hâlâ nerede durduğumu söylüyor**.» |
- **Kural önerisi (W2-Story için):** Bir satırda tek fikir. Duyusal ayrıntı ya Noroi'nin gözleminde olur ya da cevabın *kendisi* olur; cevaba ek olmaz.
- **Birebir öneriler:** shrine:10 → «Buradayım. Bildiğim kadarını anlatırım.» · shrine:6 → «Gelenler önce kandili yakardı. Sonra gölgelerini burada bırakıp giderlerdi.» · vigil:17 → «Nem bodrumdan çıkar. Defter kurumaz.» · intake:22 → «Çıkamadılar. Çıkış sütununa bak; boş.» · gallery:21 → «Yeter. Yürüyelim.» · vault:6 → «Küçük olan benim.» · threshold:8 → «Taşın sıcak yarısı sana dönük. Benim tarafım hep soğuk.» · greenhouse:27 → «Yol hep buradan geçiyor.» · bloom:10 → «Burada çiçek solmaz. Ama sana dönenini ilk kez görüyorum.»

