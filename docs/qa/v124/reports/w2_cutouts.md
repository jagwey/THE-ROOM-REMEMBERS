# v1.24 Dalga 2 — Noroi & Shilda Saydam PNG Kesim Raporu

## Özet
- **Çıktı klasörü:** `/home/jagwey/İndirilenler/TRR_Noroi_Shilda_PNG/`
- **Zip arşivi:** `/home/jagwey/İndirilenler/TRR_Noroi_Shilda_PNG.zip` (27.36 MB, 22 dosya: 11 Noroi PNG + 9 Shilda PNG + 2 önizleme sayfası)
- **Format doğrulaması:** Zip geçici klasöre açılıp tüm 20 karakter PNG'sinin `RGBA` modu, geçerli şeffaf/opak alfa kanalı ve 4 kenarda tam `20 px` şeffaf boşluk taşıdığı doğrulandı. Oyun dosyalarına dokunulmadı.
- **Yöntem ve kalite kapısı:** Her kareye uygun `isnet-anime` + hedefli `sam` (koyu kumaş, asalar, yerde yatan figür) + elle çokgen ayrımı + yerel delik doldurma + kenar arka plan rengi arındırması (color decontamination) uygulandı. Tüm 20 PNG tek tek büyük boyda **açık gri**, **koyu mor** ve **parlak yeşil** zeminlerde görsel kontrolden geçirildi.

---

## Noroi (11 PNG)

| Dosya | Boyut | Kaynak | Açı / Kadraj | Not |
|---|---|---|---|---|
| `Noroi/01_portre_bust_goz_acik.png` | 1292×1533 | `src/P4.png` | Büst, 3/4 ön-sağ, gözler açık | Alt kenar kadraj dışı; saç aralarındaki taş boşlukları ve omuz kenarı temizlendi. |
| `Noroi/02_portre_bust_goz_kapali.png` | 1294×1533 | `src/P4_blink.png` | Büst, 3/4 ön-sağ, gözler kapalı | `P4` ile eşdeğer temizlik; alt kenar kadraj dışı. |
| `Noroi/03_on_cephe_belden_yukari.png` | 457×706 | `src/cs03_0.1.png` | Belden yukarı, tam ön cephe | Koyu üniforma, el göğüste parıltılı; saç ucu tam (video 720p kaynaklı). |
| `Noroi/04_yatarken_kulaklikli_bust.png` | 1509×1527 | `gflow/2026-12-23/07d28329..._1.jpg` | Büst, tepeden yatarken, kulaklıklı | Sakin ifade; polaroidler, fayans derzleri ve kablo uzantısı ayıklandı. |
| `Noroi/05_yatarken_kulaklikli_bust_yorgun.png` | 1549×1525 | `gflow/2026-12-23/6d47f822..._2.jpg` | Büst, tepeden yatarken, kulaklıklı | Göz altları koyu / yorgun ifade (oyun içi `cs03_s2` varyantı). |
| `Noroi/06_ayakta_tam_boy_yandan.png` | 493×878 | `src/F7_start.png` | Tam boy, ayakta, 3/4 yan | Shilda'nın omzu arkasındaki eli, elbisesi ve kırmızı ışın tamamen ayıklandı. |
| `Noroi/07_diz_cokmus_tam_boy_on_capraz.png` | 824×897 | `src/F9_base.png` | Tam boy, diz çökmüş, ön-çapraz | Shilda'nın parmak ucu ve zemin taş gölgesi temizlendi. |
| `Noroi/08_arkadan_pelerinli_tam_boy.png` | 565×933 | `src/cs06a.png` | Tam boy, arkadan-çapraz, pelerinli | `cs06a` (Shilda'sız) karesinden; sütun sıfır, pelerindeki gerçek yırtık temiz şeffaf. |
| `Noroi/09_yerde_yatarken_tam_boy.png` | 1493×419 | `src/P2.png` | Tam boy, yerde yüzüstü/yan yatarken | Hedefli SAM + sırt üstü sarmaşık ayıklaması; botlar, pelerin ve uzanan el tam. |
| `Noroi/10_govde_yakin_cekim_kristal.png` | 1572×1570 | `src/F8_start.png` | Gövde yakın çekim (baş/bacak kadraj dışı) | İlk denemede yanlışlıkla Shilda klasöründeydi; doğru klasöre (Noroi) alındı, sağ sis arındırıldı. |
| `Noroi/11_kitap_okurken_belden_yukari.png` | 1183×946 | `assets/cinematics/shots/cs05_memory_book_s1.webp` | Belden yukarı, 3/4, açık kitap/kürsüyle | 1080p still; uçuşan sayfalar ve saç üstü arka plan izi temizlendi. |

---

## Shilda (9 PNG)

| Dosya | Boyut | Kaynak | Açı / Kadraj | Not |
|---|---|---|---|---|
| `Shilda/01_belden_yukari_asali_yakin.png` | 2304×1570 | `gflow/2026-12-23/1010a3ba..._2.jpg` | Belden yukarı, 3/4 ön, asalı, göz açık | Asa başı, dikenleri ve iki sarkık elmas zinciri sera demirlerinden ayrıldı. |
| `Shilda/02_otururken_asali_goz_kapali.png` | 2456×1570 | `gflow/2026-12-23/f4afaba9..._1.jpg` | Belden yukarı/otururken, asalı, göz kapalı | Asa başı ve sarkık zincirler sera çubuklarından ayrıldı; saç arası sis temizlendi. |
| `Shilda/03_tam_boy_yandan_asali.png` | 851×1186 | `src/F9_base.png` | Tam boy, sağa dönük, asalı, uzanan el | Noroi ve gotik pencere kemeri ayıklandı; asa başı ve koyu etek ucu tam kurtarıldı. |
| `Shilda/04_tam_boy_on_asali.png` | 557×820 | `gflow/2026-12-22/b246133c..._1.jpg` | Tam boy, ön-sola dönük, asalı | Baş üstündeki beyaz pencere ve koyu etek altındaki şeffaflaşma giderildi. |
| `Shilda/05_tam_boy_yakin_golgeli_asali.png` | 678×1090 | `gflow/2026-12-22/d931306c..._1.jpg` | Tam boy, yakın 3/4, gölgeli yüz, asalı | Yüksek çözünürlüklü tam boy; asa tekeri ve pencere dikmesi temizlendi. |
| `Shilda/06_tam_boy_uzaktan_asali.png` | 516×823 | `src/P3.png` | Tam boy, orta-uzak, asalı | Açılış sahnesinden; asa başı ve sarkık zincirler eksiksiz kurtarıldı. |
| `Shilda/07_tam_boy_yan_arka_profil.png` | 590×915 | `gflow/2026-12-23/047388ad..._1.jpg` | Tam boy, yan-arka profil, sola bakış | Koyu elbise kuyruğu SAM + delik dolguyla tam opak kurtarıldı. |
| `Shilda/08_tam_boy_arkadan_yan.png` | 535×814 | `gflow/2026-12-23/e1fb15ee..._2.jpg` | Tam boy, arkadan-çapraz, sola bakış | Saç bölgesi saf `isnet-anime`, koyu elbise SAM birleşimiyle pencere/sütun izi sıfır. |
| `Shilda/09_insan_hali_tam_boy_arkadan.png` | 419×876 | `src/cs06.png` | İnsan hali, tam boy, arkadan-çapraz | Solundaki Noroi'den tamamen ayrıldı; saç uçları ve palto kenarları temiz. |

---

## Elenen Kareler ve Nedenleri
- **`F7_start.png` — Shilda:** Yakın planda incelendiğinde Noroi, Shilda'nın doğrudan önünde duruyor ve Shilda'nın sol kol yenini (`x=680..760`) ile sağ etek kuyruğunu (`x=630..820`) geniş biçimde kapatıyor. Yeniden çizim/inpaint yasak olduğu ve büyük eksik parça kalacağı için elendi (`F9`, `b246`, `d931`, `P3` zaten eksiksiz tam boy asalı açılar sunuyor).
- **`cs06.png` — Noroi:** `cs06a.png` ile birebir aynı Noroi pozu ve çözünürlüğüne sahip; `cs06a` Shilda'sız olduğundan örtüşme riski olmadan daha temiz kesim verdi (çift kopya olmaması için yalnız `cs06a` eklendi).
- **`cs02_*.png` (1280×720) — Shilda & Noroi:** Noroi'nin gövdesi Shilda'nın eli ve çiçeklerle kısmen örtülü; ayrıca video sıkıştırmalı düşük çözünürlükte.
- **`cs03_1.6 / 3.2 / 4.7.png` — Noroi:** `cs03_0.1.png` ile aynı açı; `cs03_4.7` üst saç ucunu kadrajdan kırpıyor, `cs03_1.6/3.2` göğüs etrafında yoğun kırmızı parçacık bulutu içeriyor. En temiz olan `cs03_0.1` seçildi.
- **`cs04_*.png` (1280×720) — Shilda:** Shilda kırık cam pencere kayıtlarının arkasında duruyor; demir bölmeler gövdesini çapraz kesiyor, tek parça temiz kesim mümkün değil.
- **`F7v_*.png`, `fin_*.png`:** `F7v` düşük çözünürlüklü `F7_start` video varyantı; `fin_0.3/1.5/2.8` yalnızca dürbün tutan el (karakter figürü yok).
- **`gflow/2026-12-23` diğer 4 görsel (`467d867f`, `c64004e8`, `51304044`, `b2adbaf3`):** Yalnızca yerde uzanan eller/çiçek ve masa üstü belge/el yakın çekimleri; tam/büst karakter figürü içermiyor.
- **`gflow/2026-12-22/2818ae7f` ve `600f364c`:** `2818ae7f`, `P2.png` ile aynı yatan Noroi sahnesinin JPG kopyası (PNG kaynak olan `P2.png` tercih edildi); `600f364c` boş oda (karakter yok).
