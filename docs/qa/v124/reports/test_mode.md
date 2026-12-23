# Test modu (sahip için gizli deneme kipi) · v1.24 adayı

Yalnız iç belge. Oyuncuya görünen hiçbir metinde (README, sürüm notu, nasıl oynanır, jenerik) geçmez.

## Ne yapar
- Başlığın ana sayfasında köşelere yapılan 6 dokunuşluk gizli sıra kipi açar ve paneli getirir. Dokunurken ses, titreşim, görüntü, günlük satırı ya da ileti çıkmaz.
- Sıranın kendisi hiçbir dosyada yazmaz; kodda yalnız tuzlu SHA-256 özeti vardır.
- Kip ayrı bir kayıtla çalışır: `user://admin/torimon_save.json` ve onun devam/yedek dosyaları. Açılışta gerçek kaydın birebir kopyasıyla başlar.
- Kip uygulama yeniden açılınca da sürer (`user://admin/mode.cfg`). Kapatınca `user://admin/` silinir ve başlık gerçek kayıtla gelir.

## Nasıl kullanılır
1. Başlık ana sayfasında sırayı 6 saniye içinde gir. Yanlış dokunuş sorun değil, sırayı baştan gir (son 6 dokunuşa bakılır). Köşe dışına dokunmak sayacı sıfırlar.
2. Panel açılır. Oyunda sağ kenardaki yarı saydam **TEST** düğmesi, başlıkta **TEST MODU · Panel** aynı paneli açar. Geri tuşu paneli kapatır.
3. Kapatmak için başlıkta **Kapat** ya da panelde **Kayıt → Test modunu kapat**.
4. Temiz ekran görüntüsü için **Bilgi → TEST düğmesini gizle**. Geri getirmek için düğmenin yerine 1 saniye basılı tut ya da başlıktaki **Panel** düğmesini kullan.

| Bölüm | İçerik |
|---|---|
| Oda | 31 etkin oda, önceki/sonraki oda |
| Oyuncu | ölümsüzlük, uçma ve duvardan geçme, hız 1x/1.5x/2x, canı doldur, şimdi öl |
| Lanet | 0/25/50/75/90, laneti dondur |
| Yetenek | Ruh Kesimi, Gölge Atılması, hepsini aç |
| Bulmaca | bu odanın bulmacalarını çöz, bu odayı baştan kur |
| Ara sahne | 8 klip, finalin hemen öncesine git |
| Bilgi | bilgi yazısı, TEST düğmesini gizle |
| Kayıt | gerçek kayıttan yeniden kopyala, deneme kaydını sıfırla, test modunu kapat |

## Dosyalar
- Yeni: `scripts/autoload/test_mode.gd`, `scripts/ui/test_panel.gd`, `scripts/ui/test_overlay.gd`, `scripts/dev/test_mode_audit.gd`, `scripts/dev/test_mode_capture.gd`.
- Kısa kanca: `project.godot` (autoload), `save_manager.gd`, `game_state.gd`, `curse_manager.gd`, `death_manager.gd`, `player_controller.gd`, `hud_controller.gd`.
- `final_sequence.gd`: kip açıkken "final görüldü" işareti yazılmaz; parça çekiliş klibinin ses tanımı panelin de kullanabilmesi için sabite alındı.

## Test sonuçları
v1.24.0 / code 77 ağacında tam tur (`run_audit.sh --full` listesi, 3 paralel, 329 sn): 91 testin 90'ı geçti. Kalan `dialogue_lint_audit`, paneldeki iki yazıda yasaklı kelime buldu ("hatıra", "bellek"); yazılar düzeltildi, test tek başına yeniden koşuldu ve geçti. `test_mode_audit` geçti.

### Korumalar bilerek bozulunca (yalnız test kopyasında, sonra geri alındı)
| Bozulan koruma | Sonuç |
|---|---|
| Kayıt yazma koruması | 10 hata, yakalandı |
| Kayıt yazma koruması ve yol değişimi birlikte | 9 hata, yakalandı (denetimin önceki sürümüyle) |
| Can kaybı koruması | 4 hata, yakalandı (önceki sürümle) |
| Diken koruması | 1 hata, yakalandı (önceki sürümle) |
| Ölüm koruması (çukur ve düşman dahil) | 6 hata, yakalandı (önceki sürümle) |

Denetim iki gerçek kusur buldu, ikisi de düzeltildi:
- Oda değişirken bilgi katmanı silinmiş bir HUD düğümüne erişiyordu.
- Kapatma sırasında yazma kilidi yeni sahne yüklenmeden kalkıyordu. O kısa anda gelen bir arka plan kaydı gerçek kaydın önüne boş ilerleme yazabilirdi. Kilit artık yeni sahne kaydını yükleyene dek sürüyor.

## Ekran görüntüleri
`docs/qa/v124/tm_*.png` (2400x1080, git'e girmez): başlık kapalı/açık/kapattıktan sonra, başlıkta panel, oyunda düğme, bilgi yazısı, 8 panel bölümü. `tm_play_info.png` içindeki "2 bulmaca çözüldü" satırı çekim betiğinin örnek iletisidir.

## Bilinen sınırlar
- **Gizlilik tam koruma değildir.** 4 köşe ve 6 dokunuş 4096 olasılık eder. APK'yı açıp kodu inceleyen biri özeti bilgisayarda hemen çözebilir. Oyunu normal oynayan biri için iz yoktur. Kip bulunsa da gerçek kayda yazmaz.
- **Gerçek telefonda denenmedi.** Ekran çentiği ve yuvarlak köşe boşluğu başsız testte sıfırdır; köşe bölgeleri telefonda bir kez denenmeli.
- 1280x720'de güncelleme düğmesi görünürken sol alt köşe bölgesi 94 px yüksekliğe iner (düğmeye değmemesi için).
- Lanet 100 ele geçirilme demektir; ölümsüzlük bunu engellemez. Gerekirse laneti dondur.
- Ölümsüzlük, uçma, hız ve dondurma ayarları uygulama kapanınca sıfırlanır; kipin kendisi, düğme gizleme ve bilgi yazısı kalıcıdır.
