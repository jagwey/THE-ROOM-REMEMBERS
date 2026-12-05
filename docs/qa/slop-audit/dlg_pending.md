# DLG-1 · Bekleyen metin düzeltmeleri (.tscn / diğer .gd / README)

> **DLG-2 (2026-12-05): tümü uygulandı.** 53 satırın hepsi + `awakening_balcony.tscn:168` "Çizginin ardında" → "Balkon kenarında" + `final_sequence.gd:4` yorumdaki BÖLGE → BOYUT + `mirrors_1927.json:18-20` X/Noroi akışı onarıldı ("Belgedeki imzamı bile kazıttım" → "…kazınmış imza… seninmiş." → "Adım gerekmez. X yeter."). `final_sequence.gd` etiketi (`"BOYUT %02d"`) FIX-1'de zaten düzeltilmişti.

DLG-1'in dosya sınırı dışında kalan, V1 onaylı (`an1_verify.md` §8) metinler. Biçim: `dosya:satır · eski → yeni`.
Satır numaraları an1_verify anındaki numaralardır. FIX-1 aynı dosyaları düzenliyorsa önce metinle bulun.

## A · P1 (öncelikli)

- `scripts/story/final_sequence.gd:94` · Yıllarca sizi aradım; ölenler arasında ben de varım. → Yıllarca sizi aradım. İnsanlar öldü, ben burada kaldım. · AN1-056
- `scripts/story/final_sequence.gd:302` · `"BÖLGE %02d"` → `"BOYUT %02d"` · AN1-057+V1-005
- `scripts/story/final_sequence.gd:121` · Biz sadece insanız; ne işimiz kalır? → Artık gölge değiliz. Bizden ne istiyorsun? (Noroi) · AN1-057
- `scripts/story/final_sequence.gd:122` · Bölüm iki sizsiz açılmaz. → Diğer kapılar sizsiz açılmaz. (X) · AN1-057
- `scripts/ui/region_title_card.gd:9` · `"sub": "Yazılı Günahlar"` → `"sub": "Kazınmış Kayıtlar"` · AN1-080
- `scripts/ui/region_title_card.gd:12` · `"sub": "Son Karar"` → `"sub": "Son Mühür"` · AN1-080
- `scenes/rooms/mirrors_shrine.tscn:75` · Noroi|İki ad, bir mühür; Çekirdek'i ancak birlikte kapatırız. → Noroi|İki ad, bir mühür. Çekirdek'i ancak birlikte kırarız. · AN1-097
- `scenes/rooms/mirrors_shrine.tscn:84` · Yansıma|Ona güvenirsen birlikte mühürlersiniz. Bağı koparırsan onu burada bırakırsın. → Yansıma|Ona güvenirsen mührü birlikte kırarsınız. Güvenmezsen o kapıdan tek yürürsün. · AN1-097
- `scenes/rooms/library_forbidden_wing.tscn:71` · Noroi|“Ek not: Deney başarısız olursa Bekçi Shilda denekleri unutturacak, kayıtları tutacak.” → Noroi|“Ek not: Deney başarısız olursa Araştırma Yardımcısı S. kayıtları tutacak.” · AN1-098
- `scenes/rooms/library_forbidden_wing.tscn:73` · Yetkili imza: [kazınmış]. Deney başarısız olursa Shilda denekleri unutturacak, kayıtları tutacak. → Yetkili imza: [kazınmış]. Deney başarısız olursa S. kayıtları tutacak. · AN1-098
- `scenes/rooms/core_memory_vault.tscn:34` · Ses|Unutmayı yasaklayan kişi, tesisi kendi seçimiyle içeriden kilitledi. → Ses|Kurucu, tesisi kendi seçimiyle içeriden kilitledi. · AN1-098 (`CANON vault_irony`: "kendi" + "kilit" korunur)
- `scenes/rooms/decay_catacombs.tscn:190` · Noroi|“Tesisi içeriden kilitleyeceğim. Kimse çıkmayacak. Ben de.” → Noroi|“Tesisi içeriden kilitleyeceğim. Kimse dışarı çıkmayacak.” · AN1-098
- `scenes/rooms/mirrors_labyrinth.tscn:49` · Yansıma|Ben otuzuncu sendim. Mühürlerin kapandığı günü hatırlıyorum. → Yansıma|Ben bir önceki döngüdeki sendim. Buraya kadar geldim, sonra yine uyandım. · AN1-099
- `scenes/rooms/library_archive_vault.tscn:91` · Kayıt Kasım'da kapatıldı, Son iş Temmuz'da düzeltildi. Sıra ayların akışıdır. → Kayıt Kasım'da kapatıldı; «Son» işi Temmuz'da düzeltildi. Sıra ayların akışıdır. · AN1-106
- `scenes/rooms/library_archive_vault.tscn:123` · …raflar tarih sırasıyla çalınır. → …raflar tarih sırasıyla açılır. · AN1-106 (koordinatör brief'i "çekilir" diyordu; V1 onaylı metin "açılır" — V1 esas alındı)
- `scenes/rooms/decay_cistern.tscn:219` · Noroi|Çizginin ardında suya düşmemiş bir kâğıt: “Pompa kapatıldı, 1927.” → Noroi|Duvar dibinde suya düşmemiş bir kâğıt: “Pompa kapatıldı, 1927.” · V1-002
- `scenes/rooms/experiment_observation.tscn:101` · Noroi|Çizginin ardında bir not: “Bugün biri cama el koydu. Ben değildim.” → Noroi|Camın ötesinde bir not: “Bugün biri cama el koydu. Ben değildim.” · V1-002
- `scenes/rooms/library_forbidden_wing.tscn:121` · Noroi|Çizginin ardında gizli bir defter: “Yasak kitapları okudum, hepsini.” → Noroi|Rafın ötesinde gizli bir defter: “Yasak kitapları okudum, hepsini.” · V1-002
- `scenes/rooms/mirrors_inverse_hall.tscn:119` · Noroi|Çizgiyi geçmeden aynalar ışımaz. → Noroi|Salonun sonundaki taşa basmadan aynalar ışımaz. · V1-002
- `scenes/rooms/mirrors_inverse_hall.tscn:121` · Üç adım: Ayna, Yansıma, Gölge. Çizgiyi geçmeden aynalar ışımaz. → Üç adım: Ayna, Yansıma, Gölge. Salonun sonundaki taşa basmadan aynalar ışımaz. · V1-002

## B · P2

- `scenes/rooms/core_bloom_garden.tscn:29` · Shilda her ölüm için bir çiçek saklamış. Taşlar taçlardaki çiçek sayısına göre uyanıyor: önce en çok, sonra en az, sonra kalan. → Shilda her ölüm için bir çiçek saklamış. Taçlar üstlerindeki nokta sayısına göre uyanıyor: önce en çok, sonra en az, sonra kalan. · AN1-068 (`CANON garden_hint`: "dört, bir, iki" geçmemeli)
- `scripts/autoload/echo_manager.gd:55` · Rüyamda gördüm: 3 — 1 — 4. Aklım bilmiyor ama ellerim biliyor. → Yarıktan gelen ses: 3-1-4. Önceki bir ölümümden kalmış olmalı. · AN1-082
- `scripts/world/awakening_seal_echo_recall.gd:21` · Oyuğa bakınca aklımda üç hane beliriyor: 3 — 1 — 4. → Oyuğa bakınca aklıma üç hane geliyor: 3-1-4. · AN1-082
- `scripts/world/awakening_seal_echo_recall.gd:22` · Bunu hiç duymadım, ama ellerim biliyor. → Bunu ne zaman duydum, hatırlamıyorum. · AN1-082
- `scripts/world/code_seal_base.gd:80` · Ellerim bu şifreyi nereden biliyor?! → Bu şifreyi nereden biliyorum? · AN1-082
- `scripts/world/code_seal_base.gd:83` · Zihnimde başka biri var. Parmaklarımı kim yönetiyor?! → Bunu hiç öğrenmedim. Parmaklarım kendiliğinden bastı. · AN1-082 (V1: silme değil sadeleştirme)
- `scripts/story/shilda_garden_trust.gd:27` · Burada güvendesin. Çiçekler fısıldıyor. → Burada kökler çekmez. Durabilirsin. · AN1-085
- `scripts/story/shilda_garden_trust.gd:37` · Seni dinliyorum. Çiçeklere zarar vermedim. → Çiçeklere dokunmadım. · AN1-086
- `scripts/story/shilda_garden_trust.gd:38` · Fark ettim, aceleci değilsin. Sana inanmak istiyorum. → Gördüm. Yavaş yürüyorsun, iyi. · AN1-086
- `scripts/story/shilda_garden_trust.gd:42` · Acele ediyorsun. Burada güven adım adım kazanılır. → Acele ediyorsun. Kökler acele edeni çeker. · AN1-085
- `scripts/world/corpse.gd:509` · Bir ses, bir dahaki sefere sağa bakma, dedi. → Bir ses, bir dahaki sefere yavaş yürü, dedi. · AN1-090
- `scripts/story/page_order_puzzle.gd:152` · O zaman neden sakladın? → Neden kopyasını tuttun? · AN1-092
- `scenes/rooms/core_last_record.tscn:180` · Her şeyi kaydettim; bırakmadım, izledim. Son satır: kayıt açık kalsın, biri hatırlasın. → Her şeyi kaydettim; bırakmadım, izledim. Denek 14 döngüden çıkmadan dosya kapanmaz. · AN1-100+V1-006
- `scenes/rooms/experiment_twin_lab.tscn:158` · Denek 14 ek sayfası: tartı, kesim, dosya. Altta el yazısı: kayıt silinmeyecek, biri hatırlamak zorunda. → Denek 14 ek sayfası: tartı, kesim, dosya. Altta el yazısı: tartı 14'te iki kez ölçtü, ikincisi doğruydu. · AN1-100
- `scenes/rooms/experiment_cells.tscn:563` · Shilda|Yarım kalanları bitirmeyi severim. Bunu da bitirelim. → Shilda|…Bu benim el yazım. · AN1-101
- `scenes/rooms/experiment_observation.tscn:101` · Shilda|İzlemek de bir ortaklık. Bunu iyi bilirim. → (Shilda tepkisini kaldır; Noroi satırı kalır, sessizlik) · AN1-101
- `scenes/rooms/decay_greenhouse.tscn:166` · Noroi|Kökler camı çatlatmış. Burası bekleyerek büyümüş. → Noroi|Kökler camı çatlatmış. · AN1-102
- `scenes/rooms/decay_greenhouse.tscn:176` · Noroi|Camın öbür tarafı daha canlı görünüyor. Hep öyle olur. → Noroi|Camın öbür tarafında kırmızı yapraklar var. · AN1-102
- `scenes/rooms/decay_vines.tscn:461` · Noroi|Sarmaşık çiçeği sarmış. Boğmuyor, tutuyor. → Noroi|Sarmaşık çiçeğin sapına dolanmış. · AN1-102
- `scenes/rooms/mirrors_gallery.tscn:145` · Noroi|Çatlaklar bir yüz oluşturuyor. Üzgün, ama güzel. → Noroi|Çatlaklar bir kadın yüzü oluşturuyor. · AN1-102
- `scenes/rooms/library_reading_cell.tscn:50` · Noroi|Kuru çiçek. Biri buraya sevgiyle gelmiş. → Noroi|Kuru çiçek. Sapı bir iple bağlanmış. · AN1-102
- `scenes/rooms/library_upper_stacks.tscn:84` · Noroi|Üst raflarda mürekkep kokusu var. Çok yazılmış, az doğru. → Noroi|Üst raflarda tozdan çok mürekkep kokusu var. · AN1-102
- `scenes/rooms/library_upper_stacks.tscn:28` · Arşivci|Ciltlediğim kitaplar senin elinden geçti, gezgin. / Arşivci|Kılıç bedenleri keser; mühürleri ancak ruh keser. → Arşivci|Ciltlediğim kitaplar senin elinden geçti, on dört. / Arşivci|Bu mühürler kılıçla açılmaz. Yasak kanatta başka bir güç var. · AN1-110
- `scenes/rooms/library_forbidden_wing.tscn:49` · Shilda|(uzaktan) Diğer yarısı aynaların ardında. → Shilda|Diğer yarısı aynaların ardında. · AN1-111
- `scenes/rooms/experiment_twin_lab.tscn:199` · Terazi bu kez hatayı affetmedi… İkiz deney sonunda tek ses oldu. → Terazi iki kez tarttı; ikisi de aynı çıktı. · AN1-114
- `scenes/rooms/decay_rootworks.tscn:341` · …bahçıvanın defteri sana güvendi. → Sıra bozulunca da kökler uyandı. Taş yerinde kaldı. · AN1-114
- `scenes/rooms/mirrors_inverse_hall.tscn:193` · Ayna sırayı tersten okudu ve seni tanıdı. → Ayna sırayı tersten okudu. Yansıma bu kez arkanda kaldı. · AN1-114
- `scenes/rooms/awakening_bellroom.tscn:208` · Çanlar sırasını değiştirince de çaldı. Nöbet, sıraya değil dinleyene bağlıymış. → Çanlar ters sırada da çaldı. Plakada ağırlık kaldıkça ses kesilmiyor. · AN1-124
- `scenes/rooms/core_ascent.tscn:57` · Son merdiven aynı anda yankıyı, iki yeteneği ve gölgenin tuttuğu mührü istiyor. → Son merdiven Ruh Kesimi, Gölge Atılması ve yankıyı birlikte istiyor. · AN1-125
- `scenes/rooms/core_ascent.tscn:120` · İki yetenek ve yankı birleşince gölge son mührü tuttu. Birlikte mühür odasına geçeriz. → İki yetenek ve yankıyla kapı açıldı. Shilda ile mühür odasına geçeriz. · AN1-125
- `scenes/rooms/mirrors_gallery.tscn:155` · On iki ölüm, her cama bir tane. Hepsini o sayıyormuş. → Senden önce on iki ölüm, her cama bir tane. Hepsini o saymış. · V1-007 (JSON tarafı DLG-1'de uygulandı)
- `README.md:41` · **THE ROOM REMEMBERS**, ölümün bir ceza değil, **dünyayı değiştiren bir bulmaca aracına** dönüştüğü karanlık gotik bir 2D aksiyon-gizem oyunudur. → **THE ROOM REMEMBERS**, ölüp geride bıraktığın bedenlerle bulmaca çözdüğün 2D bir aksiyon-gizem oyunu. · AN1-130
- `README.md:37` · ## 🕯️ Uyanıyorsun. Adın Yok. Duvarlar Seni Tanıyor. → ## 🕯️ Uyanıyorsun. Saat durmuş. Duvarlar seni tanıyor. · AN1-131

## Ayrı not (DLG-1 kapsamı dışı, FIX-1'e)

- `scripts/autoload/mobile_input_manager.gd:207` (çalışma kopyası): `_FINAL_SEQUENCE.get("is_running")` → "Cannot call non-static function get() on the class FinalSequence" parse hatası; tüm autoload'lar derlenmiyor. DLG-1 denetimleri bu yüzden HEAD sürümüyle çalıştırıldı.

Toplam bekleyen: A 20 · B 33 = 53 satır.
