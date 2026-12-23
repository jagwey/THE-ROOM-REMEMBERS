# t_c1: gizli test kipi (22 Aralık 2026)

**Sonuç:** Gerçek kaydı bozan bir yol bulunamadı. Kip kapalıyken v1.23.0'dan fark bulunamadı. 3 küçük hata, 1 şüphe var.

## Ne denendi
31 odanın hepsi gezildi. Komutlar: `trr <kopya> test|shot tc1_*.gd` (betikler özel kopyadaydı, ana klasöre dosya eklenmedi). Sayılar geçen/kalan denetimdir.

**Şart 1, gerçek kayıt bayt bayt aynı** (gerçek kayıt dosyalarının özeti önce/sonra karşılaştırıldı; `settings.cfg` ayrı, bkz. hata 1):

| Deneme | Sonuç |
|---|---|
| Bozuk kayıt çeşitleri | 100/0 |
| İş ortasında kapatma | 88/0 |
| Yazma hatası / kopyalama hatası / yeniden kopyalama hatası | 13/0, 10/0, 9/0 |
| Final, jenerik, başlığa dönüş | 13/0 |
| Arka plana alma | 12/0 |
| Kip içinde Yeni Oyun ve menüler | 12/0 |
| Rastgele anda SIGKILL (açma, kapatma, yeniden kurma, oda atlama, oda sıfırlama, yeni oyun) | 76/0 |

**Şart 2, kip kapalıyken:**
- `git diff` kancaları tek tek okundu: hepsi `TestMode.*` korumalı tek satır. `final_sequence.gd` ayrıca bir ses dizisini sabite taşıyor.
- v1.23.0 ile yan yana iz karşılaştırması (yürüme, zıplama, atılma, hasar, ölüm, diriliş, kayıt, ele geçirme): aynı. Tek fark başlık arka planında piksel altı kayma.
- Başlıkta rastgele dokunuş ve menü düğmelerinin ilk basışı: 19/0 (başsız), 19/0 (1280x720 çizimli).

**Panel düğmeleri** (sırayla + hızlı rastgele, art arda): 31 oda, 0 kalan. Oda başına yaklaşık 130 denetim.

**Hangi sürümde:** Ana klasör test sürerken değişti. Kayıt, öldürme, başlık testleri ve 2–7 ile 23–30 arası odalar 23:51'den sonra alınan kopyada yinelendi. 0–1 ve 8–22 arası odalar, v1.23.0 karşılaştırması ve çizimli başlık testi yalnız 22:53 kopyasında koştu.

## Hatalar

1. **küçük · her oda · Test kipi oyuncunun tek seferlik ipucunu harcıyor**
   - Adım: kipi aç, panelden odalar arasında atla (5. atlamada oldu), kipi kapat.
   - Beklenen: gerçek oyuncunun ayarı değişmez. Olan: ortak `settings.cfg` içine `fast_travel_hint_shown=true` yazılıyor ve kapatınca kalıyor; oyuncu hızlı seyahat ipucunu bir daha görmez.
   - `scripts/world/room_ambient.gd:77-80`. Aynı korumasız kalıp "geri" ipucunda da var: `scripts/autoload/mobile_input_manager.gd:303-305` (bunu işlevi doğrudan çağırarak gördüm).
   - Kanıt: `hints` iki kopyada da; ayrıca 13–15 düğme turunda kendiliğinden.
   - Öneri: `final_seen` gibi `TestMode.active` iken yazma.

2. **küçük · başlık/panel · "Gerçek kayıttan yeniden kopyala" başarısız olunca söylemiyor**
   - Adım: hedef dosyanın yerine klasör koyarak kopyayı engelle, düğmeye bas.
   - Beklenen: hata iletisi. Olan: panel başarılıymış gibi açılıyor; deneme kaydı eksik (`_resume` yok) ya da hiç yok. Gerçek kayıt sağlam.
   - `scripts/autoload/test_mode.gd:256`, `_copy_real_set()` sonucu yok sayılıyor. `enable()` (satır 211) de kopya hatasında sessizce vazgeçiyor.
   - Kanıt: `rebuildfail2`, iki hedef dosyada, iki kopyada.

3. **küçük · henüz duyurulmamış bölgeye geçiş · Oda atla + hemen "Bu odayı baştan kur" 2 betik hatası veriyor**
   - Adım: yeni bölgeden bir odaya atla, beklemeden "Bu odayı baştan kur"a bas (ör. `library_hall`, `core_threshold`).
   - Beklenen: bölge kartı çıkar. Olan: kart çıkmıyor, `_container` ve metin etiketi null hatası düşüyor. Oyun, can ve oda normal sürüyor.
   - `scripts/ui/region_title_card.gd:121` ve `:136`. Olası neden (kod okuması, kanıtlanmadı): `lane()` satır 63 kartı, o sırada değişen eski sahneye ekliyor.
   - Kanıt: `lane2`, `lane3`, `lane4` ve hızlı basma turları (8, 28, 29–30). Her denemede olmuyor. `lane()` v1.23.0'da da aynı; normal oyunda tetiklenip tetiklenmediği denenmedi.

## Şüphe
- **küçük · Kapatma tam ortasında uygulama ölürse:** `disable()` önce deneme kaydını (satır 237), sonra `mode.cfg` dosyasını (238) siliyor. Arada ölürse sonraki açılış kipte ve kayıtsız başlar. Gerçek kayıt sağlam. Yalnız elle kurulan durumda görüldü, rastgele öldürmelerin hiçbiri buna denk gelmedi. Öneri: önce `mode.cfg` silinsin.

## Not (hata değil)
- Oda sıfırlama gibi bir iş sürerken gelen kapatma çağrısı yok sayılıyor; iş bitince ikinci çağrı kapatıyor.

## Denenmedi
- Telefon/APK, gerçek dolu disk (yazma hatası taklit edildi), elektrik kesintisi.
- Çizimli görüntülere gözle bakılmadı; panelin görünüşü değerlendirilmedi.
- "Klip" düğmeleri sırayla yalnız oda 8'de, "kayıt" düğmeleri sırayla her 5 odada bir; öbür odalarda rastgele basıldı.
- 23:51'den sonra değişen `keeper_controller.gd`, `soul_slash_wave.gd`, `core_bloom_garden.tscn`, `core_threshold.tscn`, `mirrors_shrine.tscn`.
