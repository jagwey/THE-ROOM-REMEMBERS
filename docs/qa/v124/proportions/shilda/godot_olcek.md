# İnsan Shilda’nın oyun ölçeği · v1.24.0

[Godot karşılaştırmasını 1× aç](godot_640x360.png)

**Öneri — 94 px boy, 7,5 baş.** Noroi’nin 179 cm karşılığı 78 px alınırsa 216 cm için 78 × 216 / 179 = 94,12 px gerekir. Mevcut insan Shilda ilk karede 87 px. Ortadaki denemede en ve boy birlikte 94/87 (≈1,0805) ile ölçeklendi. İki karakterin tabanı aynı kaldı. Üretimde bu ölçüde yeniden çizim, kesirli ölçekle animasyonda oluşabilecek piksel titreşimini önler.

## Üst sıra · gerçek dokular

Godot 4.7.2, ayrı test projesi, Camera2D, en yakın komşu ve piksel hizalama. Ana proje 640 × 360, canvas_items / expand. scripts/main.gd içindeki Core sınırı 960 × 360. scripts/camera/follow_camera.gd bu odada 0,90 hedeflese de ekranı doldurma alt sınırı max(640/960, 360/360) = 1,00. Test bu sabit değerde. Finaldeki geçici yakınlaşmalar dahil edilmedi.

- Player ve Keeper sahnelerinde ölçek 1. Denetleyicilerdeki merkezli sprite ofsetleri −44 ve −59 px. Finaldeki 70 px yatay aralık kullanıldı. Çarpışma kutuları 18 × 36 ve 28 × 56 px, görsel boy ölçüsüne katılmadı.
- assets/characters/noroi.tres → idle (96 × 96), keeper.tres → human_idle (104 × 128). İlk karede saç tepesi–taban, Noroi satır 14–91, Shilda 36–122. Asa ucu 35. satırda. Çıktıda taban y=143, tepeler 66, 57 ve hedefte 50. Noroi’nin 12 karesi 78 px, Shilda’nın sekiz karesi asa hariç 87–88 px.
- Sağdaki Keeper ayrı gösterildi. keeper_sheet.png içinde observe ve human_idle satırlarının sekiz eş kare çifti RGBA olarak birebir aynı. Bu iki klipte ayrı bir canavar silueti doğrulanamadı. 216 cm hedefi yalnız insan formuna ait.

## Alt sıra · Godot çizimi

Aynı 94 px gövde sınırında yalnız baş ölçüsü değiştirildi. 7 başta 13,43 px ve dört piksel genişliğinde göz çizgisi yüzü en rahat okutuyor. 7,5 başta 12,53 px ve üç piksellik çizgide kırmızı göz noktası korunuyor. 8 başta 11,75 px ile aynı nokta örneklemede kayboldu. 7,5 baş uzun silueti korurken bu testte yüz ayrıntısını da taşıdı.

Ölçüler saç ve giysi sınırına dayalı görsel tahminlerdir. Alt sıra orijinal sprite’ın yeniden çizilmiş animasyonu değil, tek pozluk şemadır. Göz sonucu bu çizime ve piksel hizasına özgüdür. Gerçek oda ışığı, hareket ve fiziksel telefon denenmedi. Kaynak varlıklar ve oyun dosyaları değiştirilmedi.
