# Karakter Oranı Üretim Rehberi (v1.24)

[Oyun kaydı (720p)](production/capture/loop_1280x720_idle_run.mp4) · [Hareket döngüsü (640×360)](production/capture/loop_640x360_idle_run.gif) · [Bekleme karesi](production/capture/still_1280x720_idle.png) · [Godot denetimleri ve Android paket kontrolü](production/audits.md)

**Güncel çizimler** · [Noroi N2](production/noroi/rapor.md) ve özgün v1.24.0 Shilda kullanılır. [İnsan Shilda denemesi](production/shilda/rapor.md) yüz ifadesini değiştirdiği için geri alındı. Shilda'nın yüzü, gözleri ve kakülü korunur. Aşağıdaki oran denemeleri yüzü değiştirmek için gerekçe değildir. [Godot çekim yöntemi](production/capture/rapor.md) iki karakteri aynı zeminde sınar. Noroi derleyicisine kaynak klasörü olarak `assets/_src/noroi_n2` verilir.

Noroi ve İnsan Shilda için sayısal oran hedeflerinin, ölçüm kurallarının ve görsel karar ölçütlerinin tek kaynağıdır. Hiçbir baş oranı için **optimum iddiası / kilidi yoktur**.

---

## 1. Boy Oranı, Ölçek Ayrımı ve Sabitleme Kuralı

- **Güncel boylar (kullanıcı, 2026-12-24):** Noroi `183 cm`, Shilda `227 cm`, oran `227 / 183 ≈ 1,240`. Orijinal Shilda atlası değişmez (`~87-88 px`), saçsız Noroi `70-72 px`; kafa oranları (7 / 7,5 baş) aynı kalır. Aşağıdaki `179 / 216 cm` değerleri testin yapıldığı günkü eski hedeftir.
- **Referans boylar:** Noroi `179 cm`, İnsan Shilda `216 cm` — aynı zemin ve derinlikte nötr anatomik **taban–kafatası tepesi** hedef oranı **`216 / 179 ≈ 1,2067`**.
- **Geçerli aynı zemin deneyi (saçsız anatomik):** Noroi N2 **`~72 px`** (`72,01 px`) ve İnsan Shilda **`~87 px`** (`86,89 px`) — [shilda/real/rapor.md](shilda/real/rapor.md).
- **Ölçek örneği (yalnız örnek):** `~74 / 89 px` (`89 / 74 ≈ 1,203`) yalnızca yuvarlama/referans ölçek örneğidir.
- **Eski saç dahil test (üretim hedefi değil):** `78 / 94 px` ([shilda/godot_olcek.md](shilda/godot_olcek.md)) saç tepesi dahil eski karşılaştırmadır; üretim hedefi olarak alınmaz.
- **Üretim kuralı — önce toplam boyu sabitle:** Üretimde önce iki karakterin aynı düzlemdeki nötr toplam boyu sabitlenir; baş oranı (`6,5 / 7 / 7,5 / 8` baş) bu sabit toplam boy içinde kurgulanır, baş büyütülürken karakterin toplam boyu kaydırılmaz.
- **Deney istisnası (Noroi N2):** [noroi/rapor.md](noroi/rapor.md) ve [noroi/motion/rapor.md](noroi/motion/rapor.md) içindeki tek kare / şerit deneylerinde mevcut gövde ve ayak sabit tutulup baş boyun pivotundan ölçeklendiği için kafatası tepesi hafif yukarı kaymış, toplam boy `~+2 px` değişmiştir. Bu yalnız kaynak kareyi bozmadan yapılan test yaklaşımıdır; üretim kuralı değildir.

| Karakter | Referans Boy | Geçerli Deney (Saçsız) | Mevcut Hedef / Aday | Karşılaştırma Bandı | Durum |
| --- | --- | --- | --- | --- | --- |
| **Noroi (N2)** | `179 cm` | `~72 px` *(örnek `~74 px`)* | **`7` baş** *(sanat hedefi)* | `6,5` · `7` · `7,5` baş | Statik ve tam `idle`/`run` şerit testi tamamlandı; baked çizim + canlı hareket/telefon doğrulaması gerekir |
| **İnsan Shilda** | `216 cm` | `~87 px` *(örnek `~89 px`)* | **`7,5` baş** *(başlangıç adayı)* | `7` · `7,5` · `8` baş | Gerçek sprite (`human_idle`) statik testi tamamlandı; yeniden çizim + hareket/telefon doğrulaması gerekir |

---

## 2. Deney Bulguları ve Raporlar

### Noroi N2 — Statik ve Hareket Şerit Testleri
- **Raporlar ve görseller:** [noroi/rapor.md](noroi/rapor.md) · [noroi/noroi.png](noroi/noroi.png) · [noroi/motion/rapor.md](noroi/motion/rapor.md) · [noroi/motion/noroi_idle_motion_7h.png](noroi/motion/noroi_idle_motion_7h.png) · [noroi/motion/noroi_run_motion_7h.png](noroi/motion/noroi_run_motion_7h.png) · [noroi/motion/noroi_1x_eye_seam_zoom.png](noroi/motion/noroi_1x_eye_seam_zoom.png)
- **Statik (`idle 00`, `run 00`):** Özgün tahmin `~7,68` baş (`169 / 22 px`). `2×` koşuda **`7` baş (`+%11,5`)** yüzü yakadan rahat ayırıp ince silueti korur; `1×` / `0,9×`'te `7,5` baş özgüne çok yakındır, `6,5` baş ise saçla omuzu daha çok kapatır.
- **Tam hareket şeridi (`16 idle`, `8 run`, `7` baş `+%11,5`):** Siluet ve kafa–gövde dengesi korunur, `96×96` kutudan taşma yoktur (`1×` üst boşluk `16,0 px`, `0,9×` `14,8 px`). İki somut sınır:
  1. **Maske ve boyun dikişi:** Sabit kare-00 maskesi hareketli dizide kullanılamaz (yaka, altın şerit ve `idle 11–15` arka kapüşonunu keser). Kareye uyarlı maskede bile çift `Sprite2D` + pixel-snap `run 07` `1×`'te `1 px` boyun çentiği açar; nihai üründe çalışma zamanı kesim yerine **birleşik (baked) kaynak kare** gerekir.
  2. **Kırmızı göz ve kenar titremesi:** `+%11,5` büyütme tek başına kırmızı gözü her karede okunur kılmaz (`idle 1×` `4/16`, `run 1×` `3/8` net kızıl; `0,9×`'te `idle` `4/16`, `run` `6/8`); özgün N2 irisinin koyu gölgesini koru, gözün üzerine parlak piksel bloğu ekleme. `1×`'te saç kenar titremesi hafif artar (`0,9×`'te daha sakin).

### İnsan Shilda — Gerçek Sprite ve Eski Ölçek Testi
- **Raporlar ve görseller:** [shilda/real/rapor.md](shilda/real/rapor.md) · [shilda/real/shilda_real.png](shilda/real/shilda_real.png) · [shilda/godot_olcek.md](shilda/godot_olcek.md) · [shilda/godot_640x360.png](shilda/godot_640x360.png)
- **`7,5` baş başlangıç adayı:** Gerçek `keeper.tres` `human_idle` (`104×128`, özgün `85 px` saçsız ≈ `~6,5` baş) ile aynı zemin (`~87 px`) testinde **`7,5` baş** korunabilir; **`7` baş** yüz/saç geçişinde daha güvenlidir.
- **Göz okunurluğu ve `8` başın riski:** Gerçek sprite'ta gözler `1–2 px` koyu bordo/kızıldır (`#562130`, `#873549`). `640×360` (`1×`) görünümünde özgün, `7` ve `7,5` başta iki göz korunur; **`8` baş** `1×` ve `0,9×`'te sol gözü (`#562130`) örneklemede tamamen kaybeder (yüz tek gözlü lekeye döner) ve eski şematik testte de zayıf kalır. `0,9×`'te `1 px` göz faz bağımlı düşebildiğinden yeniden çizimde göz kontrastı `1–2 px` korunarak netleştirilmelidir.
- **Saç ve gül sürekliliği:** Sol kırmızı gülün altından omuza inen saç kütlesi boyun pivotundan küçültmede `7` başta `~1 px`, `7,5` başta `~2 px`, `8` başta `~3 px` içe basamak oluşturur; çalışma zamanı ölçekleme yerine saç ve gülle birlikte yeniden çizim gerekir.
- **Asa karışma riski:** Göz hizasında sağ saç ile asa arası yalnız **`3 px`** boşluktur. Baş küçültürken yatay kesimle (`x < 67`) boşluk açılır (`3 → 4 / 5 / 6 px`), ancak başı büyüten denemelerde bu `3 px` aralık hızla kapanıp asayı baş maskesine katar.
- **Eski ölçek notu:** [shilda/godot_olcek.md](shilda/godot_olcek.md) (`78 / 94 px`, saç dahil) üretim hedefi değildir. `keeper_sheet.png`'de `observe` ve `human_idle` 8 eş karesi RGBA birebir aynı olduğundan `216 cm` hedefi yalnız insan formuna aittir.

---

## 3. Ölçüm Yöntemi, Kamera ve Karar Ölçütleri

- **Saç, hale ve aksesuar hariç:** Ölçüm yalnız nötr dik duruşta **taban → kafatası tepesi** ve **çene altı → kafatası tepesi** üzerinden yapılır; saç/hale/asa siluet ve boşluk açısından ayrı değerlendirilir.
- **Yaka, göz ve omuz:** Bekleme ve koşuda çene–yaka ayrımı, küçük ölçekte göz kontrastı ve yan/önden omuz–saç dengesi birlikte kontrol edilir.
- **Hareket ve poz ayrımı:** Oran yalnız nötr duruştan ölçülür; eğik koşu pozundan yeni oran çıkarılmaz.
- **Kamera sınırı (`1×` vs `0,9×`):** Ana proje `640×360` (`canvas_items / expand`). `Core` odası `960×360` sınırında `follow_camera.gd` `0,90` hedeflese de ekranı doldurma alt sınırı `max(640/960, 360/360) = 1,00` (`1×`) olur. **`0,9×`** bu nedenle Core'un fiili alt sınırı değil, küçük piksel dayanımı için **stres simülasyonu**dur; kararlar `1280×720` (`2×`), gerçek `640×360` (`1×`), `0,9×` stres simülasyonu ve küçük ekran görünümünde `nearest` + pixel-snap altında verilir.

---

## 4. Yuvarlama ve Sınırlar

- **Piksel yuvarlama:** Düşük mantıksal boyda (`~72–89 px`) `1 px` sapma oranı `~0,5–0,7` baş kaydırır (`229×229` N2 tuvalinde bile `1 px` ≈ `0,35` baş). Oranlar katı matematiksel kilit değil görsel kılavuzdur.
- **Dinamik ve telefon sınırı:** Noroi şerit testi ve Shilda statik testi nötr zemindedir; gerçek zamanlı `60 fps` hareket akışı, dinamik fit zoom / alt-piksel kamera kayması, oda aydınlatması ve fiziksel telefon ekranı henüz denenmemiştir.

---

## 5. Anatomik Referans Çerçevesi

- **Proko (*Average Figure*):** ~`7,5` baş yetişkin gövde/omuz dengesi — İnsan Shilda `7,5` baş başlangıç adayının temeli.
- **Andrew Loomis (*Figure Drawing for All It's Worth*):** `7,5–8` baş uzun figür aralığı — `216 cm` hissini koruyarak `7 / 7,5 / 8` kıyas bandını konumlandırmak için.

> Referanslar doğrudan piksel kuralı değil başlangıç çerçevesidir; son seçim her zaman `640×360` (`1×`), `0,9×` stres simülasyonu ve gerçek hareket/telefon testine göre yapılır.
