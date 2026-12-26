# Ara sahne düzeltmeleri: CINEMATICS.md bulguları (2026-12-25)

## Sonuç
Yalnız kod ya da metinle düzelen bulgular (2, 3, 4, 8 ve küçükler) kapatıldı. 22 denetim ve finalin iki dalı 0 hata verdi.
1, 5, 6, 7 ve 9 numaralı bulgulara istendiği gibi dokunulmadı. Commit, push ve sürüm yok; PROGRESS.md'ye yazılmadı.

## Madde madde (FS = scripts/story/final_sequence.gd, kanıtlar `cine_fix/` altında)
- **2. Uçan sayfalar:** cs05 s2'den `pages` satırı kaldırıldı (scripts/ui/cinematic_shots.gd). Açık kitap artık örtülmüyor. `01_cs05_kitap.jpg`
- **3. Kart öncesi siyah:** ekran zaten siyahsa kart yeniden karartmıyor (FS:1096). Bekleme resmin üstüne taşındı:
  son sözden sonra resim 1 sn yazısız kalıyor (scripts/ui/cinematic_overlay.gd:49, 687; yalnız cs06'nın iki dalı).
  Önce 3,0 sn siyah, sonra en çok tek kare (≤0,2 sn). İstenen 0,6 sn dolayından kısa; bekleme siyahta değil resimde. `04_kart_oncesi_siyah.jpg`
- **4. Açılış:** Noroi yerde yatıyor, ilk sözünde doğruluyor, konuşma bitince kalkıyor (yeni scripts/story/wake_rise.gd, scripts/main.gd:255-281).
  Kareler `death` klibinin uzunluğundan türer; numara yazılı değil. Klip yoksa sahne eskisi gibi ayakta başlar. Kayıttan devamda çalışmaz.
  Poz gözle kabul edilebilir bulundu, metne kaçma yoluna gerek kalmadı. Odada yatak seçilmediği için iki cümle değişti:
  - "Duvardaki çizikler eski; mumlar ise hâlâ yanıyor."
  - "Yine bu oda. Saat hâlâ aynı yerde duruyor." `05_acilis.jpg`, `acilis_ilk_olum_1x.mp4`
- **8. cs05 s1 metni:** "Kızıl ciltli kitap kendi adınla açılıyor." (cinematic_shots.gd:145, docs/specs/CINEMATIC_SHOTS.md:156). `01_cs05_kitap.jpg`
- **Final konumları:** Noroi sunağın solunda, Shilda sağında (FS:478-491). Önce üst üsteydiler. `07_final_konum.jpg`
- **Ayrı dal:** Noroi Shilda'ya dönüp birkaç adım atıyor, çöküyor, konuşuyor, kalkıyor (FS:422-452). Replikler aynı, yalnız ikiye bölündü.
  `07b_ayri_dal_1280.jpg`, `ayri_ayrilis_kart_1x_2712.mp4`
- **Jenerik:** basılı tutunca 5 kat hızlanıyor, bırakınca normale dönüyor; ilk izlemede atlanmıyor, atlama eski izin kuralına bağlı (FS:1176, 1202; scripts/ui/credits_scroll.gd:104).
  Satırlar üstte ve altta sönüyor (credits_scroll.gd:9-33). Sondaki mor kare yok (FS:1260, 1276). `08_jenerik.jpg`, `jenerik_baslik_1x_2712.mp4`
  Başlıktaki Jenerik sayfası aynı bileşeni kullanıyor; orada da bozulma yok. `09_baslik_jenerik.jpg`
- **İlk ölüm:** Shilda ruh ve cesedin yanına çöküyor, bedene dönük (scripts/keeper/keeper_controller.gd:657, 712). `06_ilk_olum.jpg`
- **cs01 s4:** kadraj yukarı alındı, telefonda saç tepesi görünüyor (cinematic_shots.gd:56). `02_cs01_s4_sac.jpg`
- **Oda 25:** "Kayıt" etiketi aynanın yanında (scripts/world/interact_glow.gd:521, scenes/rooms/mirrors_1927.tscn:34). `03_oda25_oda23.jpg`
- **Oda 23 hedefi:** "Sağlam taşı bul; son boşluğu bedeninle kapat." Tek satır (scripts/story/campaign_objectives.gd:36). `03_oda25_oda23.jpg`

## Testler (hepsi n_cfix kopyasında, son kodla)
- **İstenen 10:** cinematic_shots 234/0, cinematic_breath 101/0, v123_mirror 148/0; eye_intro, final_sequence, v124_regression,
  dialogue_lint, dialogue_data, lore_canon, thematic_canon 0 hata.
- **Ek 12:** start_flow, ui_header_portrait, death_loop, cinematic_placement, keeper_anim, test_mode, softlock_reset, resume_m3, save_quit,
  v122_regression, v123_narrative, v123_ui 0 hata.
- **Final baştan sona:** birlikte 17/0, ayrı 17/0. Görüntülü koşular 1280×720 ve 2712×1220'de iki dalda da 17/0.
- **Değiştirilen iki denetim:**
  - `cinematic_shots_audit`, son dokunuşta anında kapanma beklediği için önce 20 hata verdi. Yeni 1 sn payı ölçecek biçimde güncellendi.
  - `ui_header_portrait_audit.gd:122` yeni açılış cümlesini arıyor.

## Kararlar ve elenenler
- **Kaynak:** CINEMATICS.md, görev metni, docs/specs/CINEMATIC_SHOTS.md ve depodaki mevcut `hold_pose` kullanımı.
- **Siyahta 0,6 sn bekleme:** elendi; istenen nefes payı resmin üstünde veriliyor.
- **Jenerikte dokununca atlama:** elendi; yanlış dokunuş sonu tamamen kaçırırdı.
- **Noroi'nin 44 px yürümesi:** elendi; telefonda sunağa biniyordu, 22 px'e indi.

## Riskler ve doğrulanmayanlar
- Gerçek telefonda denenmedi; 2712×1220 yalnız pencere boyutu.
- Jenerik hızı sayıyla ölçülmedi, karelerden ve süreden görüldü.
- 1280 "birlikte" görüntüleri ayrı daldaki son adım ayarından önce çekildi; o ayar bu dalda çalışmıyor. Dal son kodla ekransız koştu.
- Ayrı daldaki çökme, eldeki `land` karesiyle yapılıyor: tam diz çökme değil, alçak bir çömelme gibi duruyor.
- Bu poz sabit kare 1 kullanıyor (FS:450). Aynı kural dosyada önceden iki yerde daha vardı (FS:1011, 1037).
  Yeni Noroi kareleri gelince üçü ve açılış pozu yeniden gözle bakılmalı.
- Shilda'nın eteği sunağın sağ kenarına çok yakın; gövdeler üst üste binmiyor.
- `scripts/world/curse_cloud.gd` test kopyası alındıktan sonra başka bir ajanca değişti; bu testler o son hâli kapsamıyor.
- player_controller.gd'de değişiklik gerekmedi.

## Onay gerekir
Yok.

## Sonraki adım
Noroi kareleri değişince açılışı ve finali yeniden kaydetmek; 1, 5, 6, 7 ve 9 için çizim işi.
