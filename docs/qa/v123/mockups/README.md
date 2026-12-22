# U1 · Yatay dokunmatik kontroller

**Önerim A.** Sağ başparmak saldırı, zıplama ve atılma arasında gezerken sol başparmak yönü korur. Yakındaki nesne saldırı düğmesinin işlevini değiştirmez. 16:9 gezinmede C yalnızca 0,63 yüzde puan daha az yer kaplıyor. Zemin takibine öncelik verenler için C iyi bir alternatif.

[Mevcut HUD ve üç düzeni yan yana aç](COMPARE.png)

| Düzen | 16:9 gezinme | 16:9 çatışma | 20:9 gezinme | 20:9 çatışma |
|---|---:|---:|---:|---:|
| Mevcut | %19,03 | %17,18 | %15,02 | %14,70 |
| A · Başparmak yayı | [%6,43](A_explore_16x9.png) | [%8,40](A_combat_16x9.png) | [%5,14](A_explore_20x9.png) | [%6,63](A_combat_20x9.png) |
| B · Tek eylem | [%6,06](B_explore_16x9.png) | [%8,68](B_combat_16x9.png) | [%4,84](B_explore_20x9.png) | [%6,84](B_combat_20x9.png) |
| C · Alt kenar | [%5,80](C_explore_16x9.png) | [%6,98](C_combat_16x9.png) | [%4,65](C_explore_20x9.png) | [%5,48](C_combat_20x9.png) |

## Telefonda bugün ne görünüyor?

Godot 4.7.2, v1.22.1 sürüm numaralı çalışma kopyası, v1.23 için güncellenen Atıl davranışı. Normal dokunmatik oyunda ana hareket ve savaş düğmeleri görünür. Hikâye, günlük, menü ve diğer kilitleyici katmanlarda kapanırlar.

| Öğe | Görünme ve kullanım |
|---|---|
| Yürüme | Sol altta sanal çubuk veya ayara göre iki yön oku. |
| Zıpla | Sağ altta sürekli. Ayara göre çubuğu yukarı itmek de zıplatır. |
| Atıl | İlk odadan itibaren zıplamanın üstünde. Sağ yarıda yatay kaydırma da çalışır. Gölge Atılışı açılınca aynı yuvanın rengi ve yazısı değişir. |
| Saldır / Ruh Kesimi | Kılıç, sahnedeki `Interact` yuvasıdır. Kısa dokunuş bırakılınca saldırır. Yetenek açılınca en az 350 ms tutup bırakmak Ruh Kesimi yapar. Halka dolumu gösterir. Ayrı `Attack` ve `Skill` gizlidir. |
| Etkileşim | Nesneye veya adına dokunulur. Menzilde altta dokunulabilir hedef etiketi, birden çok adayda seçim listesi çıkar. |
| Taşı / Bırak | Yakındaki bedeni etkileşimle al. Taşırken kılıç ele dönüşür, dokununca bırakılır. |
| Günlük / duraklatma | Sağ üstteki kitap günlüğü açarak tehditleri durdurur. Menü sekmesi buradadır. Oyun alanında ayrı bir duraklatma düğmesi yoktur. |
| Can / lanet | Sol üstte kalpler. Lanet ilk kez sıfırı aşınca sağ üstte mühür, yüzde ve çubuk görünür. Diyalogda ve oyunu durduran katmanlarda gizlenirler. |
| Oda / hedef | Oda başlığı üst ortada, hedef sol üstte. Hedef boşsa gizlenir, sınamada yerini sınama bilgisi alır. Hikâye ikisini de gizler. Bölgeye ilk giriş kartı geçicidir. |

**Yer sorunu.** Varsayılan 1280×720 çekiminde joystick 200×200, Atıl 128×128, kılıç 144×144 ve Zıpla 152×152 px. Kılıç (1004, 612) ve Zıpla (1168, 604) arasındaki merkez uzaklığı 164,2 px. Parmak payları eklenince yarıçaplar toplamı 172 px oluyor. Yaklaşık 8 px çakışmada en yakın merkez kazanıyor. Ayrıca ortadaki nesne etiketi ve tam hedef cümlesi geniş yüzeyler kaplıyor. Önerilerde hedef tek kısa yönlendirmeye iner, tam metin günlükte kalır.

## Ölçüler ve tutuş

Tablolarda **merkez (x, y)** ve **dokunma alanı** ekran pikselidir. Başlangıç sol üst. Çizilen simge daha küçük olabilir. Referans 360 dp yükseklik ve 2 px/dp kabulüyle en küçük hedef 96×96 px (48×48 dp), komşu hedeflerin en dar aralığı 16 px (8 dp). Eski 6 birimlik parmak payı tekrar eklenmez. Gerçek yoğunluk ve ekran ölçeği cihazdan alınmalı.

Her iki genişlikte de hedefler yanlardan en az 46, üstten 16, alttan 28 px içeride. Bu payları cihazın güvenli dikdörtgeninin **içinden** başlat. Çentik, yuvarlak köşe ve sistem çubuğu alanlarını önce çıkar. Sağ ve sol kümeleri kendi kenarına, alt sırayı tabana bağla. Geniş ekranda fazladan 320 px ortada kalır. Dar alanda önce başlığı kısalt ve ikincil etiketleri kaldır, hedefleri 48 dp altına indirme.

### A · Başparmak yayı

| İşlev | 1280×720 | 1600×720 | Hedef |
|---|---:|---:|---:|
| Yürüme | 120, 614 | 120, 614 | 144×144 |
| Saldır / Ruh Kesimi / Bırak | 1178, 632 | 1498, 632 | 112×112 |
| Zıpla | 1052, 636 | 1372, 636 | 104×112 |
| Atıl | 1086, 456 | 1406, 456 | 96×108 |
| İncele / Taşı, yalnız menzilde | 934, 630 | 1254, 630 | 96×108 |
| Günlük | 1072, 68 | 1392, 68 | 96×104 |
| Duraklat | 1184, 68 | 1504, 68 | 96×104 |

**Artı** · Kılıç başparmağın dinlendiği dış yuvada. Zıplama içe, atılma yukarı hareketle erişilir. Nesne belirdiğinde kas hafızası korunur.  
**Eksi** · Mevcut kılıç ve zıplama sırası değişir. İçteki İncele küçük elleri zorlayabilir. Doğrudan nesne dokunuşunu koru.

### B · Tek eylem

| İşlev | 1280×720 | 1600×720 | Hedef |
|---|---:|---:|---:|
| Yatay hareket sürgüsü | 148, 630 | 148, 630 | 200×104 |
| Atıl | 102, 478 | 102, 478 | 96×108 |
| İncele / Taşı / Bırak / Saldır / Ruh Kesimi | 1134, 624 | 1454, 624 | 124×132 |
| Zıpla | 998, 636 | 1318, 636 | 104×112 |
| Günlük | 1072, 68 | 1392, 68 | 96×104 |
| Duraklat | 1184, 68 | 1504, 68 | 96×104 |

**Artı** · En büyük hedef tek elde kalır. Taşırken Bırak, tehdit varken Saldır, sakinken yakında hedef varsa İncele veya Taşı, aksi halde Saldır. Basış anındaki eylemi bırakana dek sabitle.  
**Eksi** · Atıl için sol parmağı yön kontrolünden çekmek gerekir. Sağda kaydırmayı koru. Nesne ve düşman yan yanayken otomatik seçim şaşırtabilir. Nesneye doğrudan dokunma yolu açık kalmalı.

### C · Alt kenar

| İşlev | 1280×720 | 1600×720 | Hedef |
|---|---:|---:|---:|
| Sol | 96, 637 | 96, 637 | 96×96 |
| Sağ | 208, 637 | 208, 637 | 96×96 |
| Atıl | 960, 637 | 1280, 637 | 96×96 |
| Saldır / Ruh Kesimi / Bırak | 1072, 637 | 1392, 637 | 96×96 |
| Zıpla | 1184, 637 | 1504, 637 | 96×96 |
| İncele / Taşı, nesneye bağlı | 520, 287 | 520, 287 | 146×96 |
| Günlük ve duraklatma | 1176, 68 | 1496, 68 | 96×104 |

**Artı** · Tuşların tamamı zemin çizgisinin altında. Oda adı yalnız girişte, sonrasında üstte sadece hedef kalır. Kitap mevcut duraklatma yolunu korur.  
**Eksi** · Atıl daha içeride, nesneye dokunmak bazen tutuşu değiştirmeyi gerektirir. İncele konumu Sera’daki nesneye özgüdür. Ekran kenarında etiketi güvenli alana sıkıştır.

## Ölçüm ve sınırlar

- Özel kopyada `trr v8 sync` ve `trr v8 shot` ile 07 Sera ve 10 Hafıza Kütüphanesi çekildi. `scripts/dev/mobile_capture.gd:15–35,96` örneğindeki dokunmatik mod kullanıldı. Geçici çekim betiği, sahnedeki HUD’a `Main/UI` üzerinden erişip aynı durdurulmuş kareyi önce normal, sonra UI ve lanet göstergeleri gizliyken kaydetti. Ruh Kesimi halkası için yetenek açık, Gölge Atılışı kapalı. Oyun kodu değişmedi.
- Her tam boy PNG için HUD’suz kareye göre **herhangi bir RGB kanalında en az 4/255 değişen piksel sayısı ÷ toplam piksel sayısı × 100** hesaplandı. Örneğin 16:9 gezinmede mevcut 175.421, A 59.293, B 55.810, C 53.464 piksel değişti. Payda 921.600, 20:9’da 1.152.000. Saydam çizimler de sayılır. Parmak, görünmez dokunma alanı ve değişmeyen dünya etiketleri hariçtir.
- 12 taslakta da Noroi ve yakın hedefin bulunduğu kutuda değişen piksel yok. Kontrol kutuları Sera’da x=388–573, çatışmada merkezden 150 px sola ve 200 px sağa, y=400–591. Zemin çizgisinde (y=578–585) 16:9 gezinmede mevcut 3.470, A 1.717, B 802, C 0 piksel değişti. C her dört karede bu şeridi tamamen açık tuttu.
- Mevcut hikâye diyaloğu çatışmayı durdurur. Taslaklardaki “Dikkat, üstüne geliyor!” yazısı örnek bir anlık uyarıdır. Arşivci’nin başına bağlıdır, giriş yakalamaz ve yüzdelere dahildir. Mevcut sütun gerçek çatışmayı balonsuz gösterir. Önerilerdeki kısa hedefler, bağımsız duraklatma ve eylem seçimleri tasarım önerisidir. Fiziksel telefonda başparmak erişimi ve yanlış basış oranı ölçülmedi.
- Kaynaklar · `scripts/ui/hud_controller.gd` içinde `_btn_home`, `_update_control_visibility`, `_release_button`, `_update_guidance_visibility`, `_tick_control_fade` ve `apply_button_scale`. Ayrıca `scripts/ui/hud_touch_button.gd:63–67`, `scripts/ui/curse_vfx.gd:146–171`, `scripts/ui/journal_ui.gd:130–146` ve `scripts/autoload/ui_gate.gd:172–192`.
