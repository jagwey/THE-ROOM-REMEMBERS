# V3 · Aynalar bölgesi (ODA 20–25) · N2, N3, N4

**Durum:** ODA 21–25 oyunda çalışıyor. **ODA 20 bir satırlık bağlantı bekliyor** (aşağıda, "Yapılacak").

## Kök neden
- N2: Aynalar arka plan resminin parçasıydı; yansıma çizen kod yoktu.
- N3: Camdakiler yalnız diyalogda anılıyordu, ekranda yoktu.
- N4: `keeper_controller.gd::_queue_stage_talk` bütün `mirrors*` odalarında aynı üç satırı kuyruğa alıyordu.
- Çelişki: `story_beat.gd` yansıma satırı lanet durumuna bakmıyordu.

## Yapılan
| Dosya | Değişiklik |
|---|---|
| `scripts/world/mirror_glass.gd` (yeni) | Yansıma ve camdakiler; oda verisi `LAYOUTS` / `GROUPS`. SubViewport ve shader yok, çokgen kırpma var. |
| `scripts/world/mirror_dwellers.gd` (yeni) | Camdaki siluetler (kodla çizilir, yeni görsel dosyası yok) |
| `scripts/world/mirror_talk.gd` (yeni) | Oda başına bir kez söylenen konuşmalar |
| `scripts/world/built_room.gd:9,59` | Cam düğümünü ekler |
| `scripts/world/unbroken_confrontation.gd:6,20` | Aynısı, ODA 22 için |
| `scripts/world/cracked_mirror.gd:7,100` | Yansıma yokken ayrı satır |
| `scripts/story/story_beat.gd:5,68-73` | Yansıma var/yok iki ayrı satır |
| `scripts/keeper/keeper_controller.gd:5-6,793,842` | Ayna konuşması `MirrorTalk`'a gider; ikinci temasta kısa karşılık |
| `scripts/dev/v123_mirror_audit.gd`, `v123_mirror_capture.gd` (yeni) | Denetim ve ekran görüntüsü |

- **Yansıma:** canlı kareyi, yönü ve hareketi izler; soğuk tonlu, lanet arttıkça 0,07 → 0,38 sn gecikir. %50 aşılınca donar, silinir. %45 altına inince döner (arada titreme yok).
- **Camdakiler:** durunca, sırt dönünce ya da kenardan bakınca belirir, yaklaşınca çekilir. Kanondaki kayıtlı denekler; yeni isim yok. ODA 25'te dokuz kişi, ortada bir boş yer.
- **Konuşma sırası:** geç kalan yansıma → camdakiler → Denek 12 → Shilda'nın yansıması → boş yer.

## Testte bulunup düzeltilen hata
Yansımasının silinmesini izleyen oyuncu "Camdaki yansımam durdu, sonra silinip gitti." yerine hep "Camın önündeyim ama yansımam yok." duyuyordu. Cam önü sayacı silinme sırasında da doluyordu. Düzeltme `mirror_glass.gd` `_maybe_speak`; denetim artık söylenen cümleyi de karşılaştırıyor.

## Test (son kodla)
| Denetim | Sonuç |
|---|---|
| `v123_mirror_audit` ODA 20–22 | 45 kontrol, 0 hata |
| `v123_mirror_audit` ODA 23–25 | 66 kontrol, 0 hata |
| `v123_mirror_audit rule` (%50 kuralı) | 54 kontrol, 0 hata |
| `v123_mirror_audit keeper` (konuşma uçtan uca) | 47 kontrol, 0 hata |
| dialogue_lint, dialogue_data, lore_canon, thematic_canon, puzzle_traversal | hepsi failures=0 |
| keeper_naming | çıkış kodu 0 |

Dört ayna koşusunda açılış kontrolleri ortaktır, sayılar toplanmaz. Maliyet yaklaşık 0,04 ms/kare (masaüstü, headless, yalnız CPU).

Görüntüler `v3_shots/`: `_20` ve `_70` lanet yüzdesi, `_kalan` camdakiler. Hepsine baktım. Çekim son cümle düzeltmesinden önce; düzeltme çizimi etkilemiyor.

## Yapılacak (benim dosyam değil)
**ODA 20 (`mirrors_reverse`)** kökü `room_root.gd`; ona dokunma yetkim yoktu. Şu an gerçek oyunda bu odada yansıma, camdaki kişi ve konuşma **yok**; denetim ve çekim düğümü kendisi ekliyor. `scripts/world/room_root.gd::_ready` sonuna:

```gdscript
preload("res://scripts/world/mirror_glass.gd").attach(self)
```

İki kez çağrılması zararsız. Alternatif: V1 bitince `mirrors_reverse.tscn`'e bu betikle bir düğüm. Ekledikten sonra `v123_mirror_audit.gd mirrors_reverse` ve genel oda denetimleri koşulmalı; bu satırı ben denemedim.

## Şüpheli / kalan
- Android cihazda denenmedi; GPU maliyeti ölçülmedi.
- Küçük ayaklı aynalarda (ODA 21, 22, 23) yansıma yok; oyuncunun gövdesi zaten kapatıyor.
- ODA 23'te üstteki platformlar camdakileri kısmen örtüyor; ODA 20 ve 21'de siluetler parçalı camda soluk kalıyor. Daha belirgin istenirse opaklık artırılabilir.
- Aynı temaya değen, dokunmadığım satırlar: `mirrors_shrine.tscn:93`, `mirrors_gallery.tscn:63,75`, `s_room_shrine.gd:20`, `campaign_objectives.gd:35`.
