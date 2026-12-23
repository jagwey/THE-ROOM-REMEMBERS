# v1.24 Dalga 3 — Shilda Saydam PNG Seti Kesim ve Doğrulama Raporu (`w3_shilda_cutouts`)

## Özet
- **Hedef klasör:** `/home/jagwey/İndirilenler/TRR_Noroi_Shilda_PNG/Shilda/` (**10 adet** yüksek çözünürlüklü `RGBA` PNG; 7 tam boy `1868–2398 px`, 3 portre `1468–2210 px`)
- **Önizleme levhası:** `/home/jagwey/İndirilenler/TRR_Noroi_Shilda_PNG/ONIZLEME_Shilda.png` (`2944×1476`, 5×2 ızgara; `ONIZLEME_Noroi.png` ve `Noroi/` içindeki 11 PNG'ye **dokunulmadı**)
- **Eski Shilda arşivi:** Önceki 9 eski Shilda PNG'si silinmeden `docs/qa/v124/staging/cutouts/eski_shilda/` altına taşındı.
- **Zip arşivi:** `/home/jagwey/İndirilenler/TRR_Noroi_Shilda_PNG.zip` (`42.60 MB`, 23 dosya: 11 Noroi PNG + 10 yeni Shilda PNG + 2 önizleme)
- **Arşiv & biçim doğrulaması:**
  - `unzip -t /home/jagwey/İndirilenler/TRR_Noroi_Shilda_PNG.zip` → **`No errors detected`** (23/23 OK).
  - Geçici klasöre açılıp tüm 21 karakter PNG'sinin `RGBA` modu, geçerli saydam/opak alfa dağılımı ve 4 kenarda `>= 20 px` (`Shilda/` setinde tam `24 px`) boş saydam pay taşıdığı doğrulandı.
  - Oyun içi `assets/` klasörüne ve `Noroi/` dosyalarına dokunulmadı; Godot çalıştırılmadı; commit/push/release yapılmadı.

---

## Zorunlu 2 Kıyafet Kuralı Doğrulaması

### 1. Göğüste Elmas / Anahtar Deliği Boşluğu (`keyhole`) Yasağı — GEÇTİ (%100 Kapalı)
- **`shilda_portrait_sad.jpg` → `10_portre_huzunlu.png`:**
  - Ham görselde göğüs ortasındaki ten rengi elmas boşluk (`x=512..552, y=744..818`), komşu koyu siyah-bordo korsaj kumaşı klonlanarak, doğal dikey orta dikiş gölgesi ve dantel yaka sürekliliğiyle kapatıldı; ardından 4× `realesrgan-x4plus-anime` → 2× Lanczos ile çizgi/doku bütünlüğü sağlandı.
  - Programatik kontrol: göğüs ortası bölgesinde kalan ten tonlu piksel sayısı **`0`** (`max RGB [87, 77, 81]`).
  - Görsel kanıt (%200 yakınlaştırma):
    - Önce/sonra native: `docs/qa/v124/staging/cutouts/work/inspect/sad_keyhole_p3_200.png`
    - Final PNG (3 zemin): `docs/qa/v124/staging/cutouts/work/qa_zoom/zoom_10_chest_200.png`
- **Diğer 9 kare:** `01`–`09` arası tüm karelerde korsaj göğüs bölgesinin referans panodaki (`docs/specs/refs/shilda_design_board.png`) gibi tamamen kapalı/düz olduğu tek tek görsel olarak doğrulandı.

### 2. Abartılı Açık Sırt Yasağı — GEÇTİ (%100 Referans Pano)
- Kullanıcı tarafından reddedilen ve silinen `shilda_04_3q_rear.jpg` kesinlikle kullanılmadı.
- Arka (`06_tam_boy_arkadan.png`), 3/4 arka (`07_tam_boy_3q_arkadan.png`), yan profil (`05_tam_boy_yan_profil.png`), ana tam boy asalı figür (`02_tam_boy_pano_ana_asali.png`) ve sakin yakın portre (`08_portre_pano_sakin.png`) **doğrudan `docs/specs/refs/shilda_design_board.png`** üzerinden `realesrgan-x4plus-anime` (4×) + turnaround/portre için ek `realesr-animevideov3` (2×) ile büyütülüp kesildi.
- Hem tam arka (`+ Back +`) hem 3/4 arka (`+ 3/4 Back +`) karelerinde sırt uzun gümüş saçlarla tamamen kapalıdır; açık V-sırt yoktur.

---

## Omuz Askı/Zincir Temizliği Kanıtı
Üç karedeki omuz derisinden geçen ince askı/zincir pikselleri, deri sınırının kesinlikle içinde kalan harmonik Laplace çözücü (`harmonic_inpaint_within_roi`) ile kenarlara taşmadan temizlendi ve 200–300% yakınlaştırmada doğrulandı:
- **`01_tam_boy_3q_on_asali.png` (`shilda_02_3q_front_staff.jpg`):** Sağ çıplak omuzdaki koyu ince askılar temizlendi (`docs/qa/v124/staging/cutouts/work/inspect/02_shoulder_p2_300.png`).
- **`04_tam_boy_yandan_asali.png` (`shilda_03_side_staff.jpg`):** Sağ çıplak omuzdaki koyu ince askılar temizlendi (`docs/qa/v124/staging/cutouts/work/inspect/03_shoulder_p2_300.png`).
- **`10_portre_huzunlu.png` (`shilda_portrait_sad.jpg`):** Sağ çıplak omuzdan sarkan çift gümüş zincir ve sol kol kenarındaki taşkın halka ucu temizlendi; doğal omuz çizgisi korundu (`docs/qa/v124/staging/cutouts/work/inspect/sad_shoulder_p3_200.png`, final PNG: `docs/qa/v124/staging/cutouts/work/qa_zoom/zoom_10_shoulder_200.png`).

---

## Üretilen Shilda PNG Listesi (10 Dosya)

| # | Dosya | Boyut (px) | Kaynak & Büyütme | Kadraj / Açı | Kalite & Düzeltme Notu |
|---|---|---:|---|---|---|
| 01 | `01_tam_boy_3q_on_asali.png` | `1401×2219` | `raw/shilda_02_3q_front_staff.jpg` (4× anime → 2×) | Tam boy, 3/4 ön, asalı | Omuz askısı temizlendi; asa halkası %100 saydam; tül etekte 0 yeşil/zeytin dökülmesi. |
| 02 | `02_tam_boy_pano_ana_asali.png` | `1590×2398` | `shilda_design_board.png` ana figür (4× anime) | Tam boy, 3/4 ön, asalı (orijinal pano) | Katedral arka planı, sağ metin/paneller, zemin yansıması ve sol-alt güller ayıklandı; asa halkası ve sol saç kıvrımları saydam. |
| 03 | `03_tam_boy_on_asali.png` | `1539×2389` | `raw/shilda_01_front_staff.jpg` (4× anime → 2×) | Tam boy, tam ön cephe, asalı | Kapalı göğüs, temiz omuz, asa halkası %100 saydam; asılı sol el %200 incelendi (aşağıdaki nota bkz.). |
| 04 | `04_tam_boy_yandan_asali.png` | `1513×2224` | `raw/shilda_03_side_staff.jpg` (4× anime → 2×) | Tam boy, 3/4 yan (sağa dönük), asalı | Omuz askısı temizlendi; asa halkası %100 saydam; yarı saydam tül dekontamine edildi. |
| 05 | `05_tam_boy_yan_profil.png` | `962×1868` | `shilda_design_board.png` `+ Side +` (4× + 2×) | Tam boy, tam yan profil (sola dönük) | Saç bukleleri arasındaki koyu arka plan cepleri temizlendi; etek/saç kenarı 3 zeminde sıfır hale. |
| 06 | `06_tam_boy_arkadan.png` | `1183×1868` | `shilda_design_board.png` `+ Back +` (4× + 2×) | Tam boy, tam arkadan | Sırt uzun gümüş saçlarla tamamen kapalı (açık sırt yok); etek işlemeleri ve iki el temiz. |
| 07 | `07_tam_boy_3q_arkadan.png` | `947×1868` | `shilda_design_board.png` `+ 3/4 Back +` (4× + 2×) | Tam boy, 3/4 arkadan | Sırt uzun gümüş saçlarla tamamen kapalı; sol saç halkalarındaki arka plan cepleri (`7010 px`) boşaltıldı. |
| 08 | `08_portre_pano_sakin.png` | `1463×1468` | `shilda_design_board.png` üst-orta portre (4× + 2×) | Yakın portre, sakin / mağrur bakış | Çerçeve köşe süsleri ve alt-sol saç arası koyu arka plan temizlendi; zambak ve küpe net. |
| 09 | `09_portre_nazik_gulumseme.png` | `1541×2188` | `raw/shilda_portrait_gentle.jpg` (4× anime → 2×) | Belden yukarı portre, nazik gülümseme | Göğüs zaten kapalı, omuzlar temiz; tül kollardaki yeşil/zeytin dökülmesi tamamen nötralize edildi. |
| 10 | `10_portre_huzunlu.png` | `1735×2210` | `raw/shilda_portrait_sad.jpg` (4× anime → 2×) | Belden yukarı portre, hüzünlü ifade | Göğüs elmas boşluğu %100 kapatıldı (0 ten pikseli), omuz zincirleri silindi, tül kollar nötralize edildi. |

---

## Üç Zemin Kalite Denetimi (`#1b1422` / `#c8c8cc` / `#b8253a`)
Tüm 10 PNG tek tek **koyu mor (`#1b1422`)**, **açık gri (`#c8c8cc`)** ve **parlak kırmızı (`#b8253a`)** zeminlerde birleştirilip (`docs/qa/v124/staging/cutouts/work/qa_3bg/qa_*.png`) görsel olarak incelendi; ek olarak kritik bölgeler (göğüs, omuz, asa halkaları, yarı saydam tül kollar/etekler) %100–%200 yakınlaştırmada (`docs/qa/v124/staging/cutouts/work/qa_zoom/zoom_*.png`) doğrulandı:
- **Yeşil/beyaz saçak (`#00FF00` dekontaminasyonu):** İlk geçişte yarı saydam tül etek ve kollarda kalan hafif zeytin-yeşil ton, yeşil-dökülme spektral nötralizasyonu (`olive_w` → Shilda lavanta-taş tül tonu) + `decontaminate_edges` ile giderildi. Tüm 5 `#00FF00` kaynaklı PNG'de `green_fringe_px = 0`.
- **Asa halkaları:** `01`, `02`, `03`, `04` numaralı tüm asalı karelerde halka içi ve sarkık kristaller çevresi %100 saydam.
- **Kenar payı & format:** 10/10 PNG `RGBA`, 4 kenarda `24 px` tam saydam boşluk (`pad24_max = 0`).

---

## Elenen Kareler ve Bilinen Küçük Kusurlar / Dürüst Notlar
- **Elenen — `shilda_04_3q_rear.jpg`:** Abartılı açık V-sırt çizdiği için kullanıcı tarafından reddedilip silindi; yerine doğrudan tasarım panosunun `+ Back +` ve `+ 3/4 Back +` turnaround figürleri kullanıldı.
- **Elenen — Pano `+ Front +` turnaround ve 6 küçük `Expressions` kutusu:** `+ Front +` figürü kaynak panoda yalnızca `~240 px` boyunda olduğundan yüz detayları (göz/ağız) sadeleştirilmişti; ön cephe için çok daha yüksek detaylı `shilda_01_front_staff.jpg` (`03_tam_boy_on_asali.png`) tercih edildi. 6 küçük ifade kutusu (`~100×100 px`) 1200 px portre kalite eşiğini doğal detayla karşılamadığı için sete alınmadı.
- **Dürüst not — `03_tam_boy_on_asali.png` (`shilda_01_front_staff.jpg`) asılı sol el:** `%200` yakınlaştırmada (`docs/qa/v124/staging/cutouts/work/inspect/01_left_hand_200.png`) incelendiğinde aslında **5 parmak ucunun tamamının mevcut olduğu** (önde başparmak, başparmağın hemen altında içe kıvrılmış 5. parmak ucu, ortada 2 kıvrık parmak ve dışta uzun düz parmak — `shilda_02_3q_front_staff.jpg` ve pano ana figüründeki anime el stiliyle aynı stilizasyon) görüldü. Normal izleme ölçeğinde temiz ve doğal durduğu için sete dahil edildi; ancak çok yakından bakıldığında kıvrık iç parmağın başparmak gölgesinde kalması nedeniyle ilk bakışta 4 parmak algısı verebilir.
- **Dürüst not — `02_tam_boy_pano_ana_asali.png` sol alt etek ucu:** Orijinal tasarım panosunda ön plandaki kırmızı güller sol alt tül etek ucunun ~25 px'lik kenarıyla temas ediyordu; güller ayıklanırken etek ucunun doğal kıvrımı korundu ancak sol-alt kenarda ~10–15 px'lik hafif koyu gölge dokusu pano kaynağından miras kalmıştır (3 zeminde de doğal gölge olarak bütünleşir).
- **Dürüst not — `05`/`06`/`07` turnaround figürleri:** Kaynak panodaki `~260 px` boyundaki turnaround çizimlerinden 4×+2× Real-ESRGAN anime ile `1868 px`'e büyütüldükleri için çizgileri çok net olsa da, `01`/`03`/`04` gibi yüksek çözünürlüklü ham çizimlere kıyasla kumaş mikro-desen yoğunluğu doğası gereği biraz daha sadedir.
