# Noroi | 7 baş (+%11,5) tam hareket testi • 23.12.2026

Karşılaştırmaları %100 aç: [Idle 16 kare](noroi_idle_motion_7h.png) · [Koşu 8 kare](noroi_run_motion_7h.png) · [1× / 0,9× piksel yakınlaştırma (5×)](noroi_1x_eye_seam_zoom.png)

**Özet karar:** **7 baş (+%11,5)** oranı tam `idle` (16 kare) ve `run` (8 kare) döngülerinde siluet ve kafa/gövde dengesi açısından çalışıyor; 96×96 kutudan taşma yok. Ancak bu test **iki somut sınır** ortaya çıkardı:
1. **Sabit kare-00 maskesi hareketli dizide kullanılamaz**, kareye uyarlı pivot + maske şarttır; ayrıca iki ayrı `Sprite2D` + `snap_2d_transforms_to_pixel=true` yöntemi `1×` ölçekte özellikle `run 07`'de 1 px boyun dikiş çentiği açar. Nihai üründe çalışma zamanı shader kesimi yerine birleşik (baked) kaynak kare gerekir.
2. **+%11,5 büyütme tek başına kırmızı gözü `1×` ve `0,9×`'te her karede okunur kılmaz**; `nearest` örnekleme nedeniyle göz hâlâ kareler arası yanıp sönüyor.

## Kareler arası bulgular (1× ve 0,9×)

### 1. Yaka ve boyun dikişi
- **Sabit kare-00 maskesi (başarısız):** `run` döngüsünde baş kaynak uzayında 7 px dikey salınım yapar (`run 01` +2 px aşağı, `run 03` −4 px, `run 06` −3 px, `run 07` −5 px yukarı). Sabit `run 00` maskesi `run 01`'de çene altını keser, `run 03/06/07`'de ise yaka, altın şerit ve pelerin omzunu başla birlikte büyütüp basamaklı kırılma yaratır ([Koşu 8 kare](noroi_run_motion_7h.png), en alt sıra). `idle 11–15`'te ise arka kapüşon tepesi 1 px yükseldiği (`y=73`) için sabit `y=74` kesimi kapüşondan 1 px ısırır.
- **Kareye uyarlı pivot + maske:** Kaynak kesitinde (detay sırası) 16 `idle` ve 8 `run` karesinin tamamında yaka, `run 06–07` altın şeridi ve `idle 11–15` arka kapüşonu temiz ayrılır.
- **1× piksel-snap sınırı:** İki ayrı `Sprite2D` üzerinde `snap_2d_transforms_to_pixel=true` etkinken başın `p · f · (1 − s)` ofseti `1×`'te `y ≈ −3,51..−3,82 px` değerinden **`−4 px`'e (yukarı)** yuvarlanır. Gövde katmanı maske üstünü `discard` ettiği için **`run 07` `1×`'te boyun-yaka hattında 1 px ince koyu/boşluk çentiği** açılır ([1× / 0,9× piksel yakınlaştırma](noroi_1x_eye_seam_zoom.png), `run 07`). `0,9×`'te ofset `−3,16..−3,44 px`'den **`−3 px`'e (aşağı, yakaya doğru)** yuvarlandığı için boşluk açılmaz (0/24 kare).

### 2. Kırmızı göz okunurluğu
Kaynak 229×229 karelerde kızıl iris ~2×2 px; `96/229 × 1,1154 ≈ 0,468` (`1×`) ve `0,421` (`0,9×`) `nearest` küçültmede 1 mantıksal piksel sınırında kalır:
- **Idle `1×`:** Özgün'de net kızıl göz 4/16, koyu-pembe/kızıl iz 13/16 kare; 7 baş `+%11,5`'te net kızıl yine **4/16** (`08, 10–12`), koyu-pembe/kızıl iz **16/16** kare (`03–05` soluk/griye kaçar).
- **Idle `0,9×`:** Özgün'de net kızıl **0/16**; 7 baş `+%11,5`'te `0,9 × 1,1154 ≈ 1,004` etkisiyle Özgün `1×` düzeyine geri döner (**4/16** net kızıl, `01/04/05`'te göz noktası kaybolur).
- **Koşu `1×`:** Özgün **5/8** (`00, 02, 04, 05, 07`), 7 baş **3/8** net kızıl (`02, 04, 05`; koyu/kızıl iz **7/8**). `run 06` ve `07`'de 7 baş gözü belirgin biçimde kurtarırken, `run 00`'da `nearest` faz kayması yüzünden Özgün'deki net kırmızı piksel 7 başta soluklaşır; `run 03`'te iki sürümde de yalnız koyu çizgi kalır.
- **Koşu `0,9×`:** Özgün **5/8**, 7 baş **6/8** net kızıl (`03` ve `06` kayıp).

Sonuç olarak `+%11,5` yüz alanını rahatlatır ama her karede istikrarlı kırmızı göz istiyorsak irisin kaynak piksel sanatında ayrıca güçlendirilmesi gerekir.

### 3. Taşma ve kareler arası titreme
- **Taşma yok:** 96×96 mantıksal kutu üst sınırına en yakın karelerde bile üst boşluk `1×`'te **16,0 px**, `0,9×`'te **14,8 px** (Özgün: 18,0 / 15,8 px). Toplam karakter boyu `1×`'te 73–74 px → 75–76 px (+2 px).
- **Idle titreme:** `1×` Özgün'de baş üstü `sum|dy|=2`, baş genişliği `13–14 px` (`max|dw|=1`). `1×` 7 başta saç ucu/kenarı `sum|dy|=4`, genişlik `14–16 px` (`max|dw|=2`, ör. `12→13→14`'te `14→16→14 px`) ile hafif kenar titremesi (shimmer) artar. Buna karşın `0,9×` 7 baş (`sum|dy|=2`, `max|dw|=1`), `0,9×` Özgün'den (`sum|dy|=4`, `max|dw|=2`) daha sakindir.
- **Koşu titreme:** `1×` Özgün'de `y_top` `34..37` (`max|dy|=2`, `sum|dy|=8`, genişlik `14–15 px`). `1×` 7 başta `y_top` `32..35` (`run 03→04`'te tek adımda `32→35` yani `max|dy|=3`, `sum|dy|=10`, genişlik `15–18 px`). `0,9×` 7 başta `max|dy|=2`, `sum|dy|=8`.

## Yeniden çalıştırma ve kapsam sınırı

- Test kaynağı (oyun dışı metin dosyaları): [test_motion.gd.txt](test_motion.gd.txt) · [run_motion.sh.txt](run_motion.sh.txt)
- Komut (Godot 4.7.2, GL Compatibility, izole `/tmp/trr_*`):
  ```bash
  bash docs/qa/v124/proportions/noroi/motion/run_motion.sh.txt
  ```
- Kaynak klasör: `/tmp/claude-1000/-home-jagwey-Projects-THE-ROOM-REMEMBERS/4acee9f5-9b62-4a26-badd-18d2f20578ad/scratchpad/n2/final2` (harici geçici klasör silinirse birinci argümanla N2 `final2` klasörü verilmelidir).
- **Sınırlamalar:** Gerçek zamanlı 60 fps hareketli video/GIF, oda aydınlatması, kamera kayması (subpixel scroll) ve fiziksel telefon ekranı bu statik şerit testinde denenmemiştir. Kaynak PNG'ler, önceki QA çıktıları ve oyun dosyaları değiştirilmemiştir.
