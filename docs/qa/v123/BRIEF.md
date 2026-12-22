# v1.23 — Telefon testi geri bildirimi (ortak brief)
Kullanıcı v1.22.1'i telefonda baştan sona oynadı. Hedef: karanlık psikolojik gotik atmosfer, tek sanat dili, "AI slop" hissi yok.

## Herkes için kurallar
- Türkçe rapor; kod/identifier İngilizce; oyun metni Türkçe, UTF-8.
- Yalnız sana verilen dosyalara dokun. Başka dosyada değişiklik gerekiyorsa raporuna yaz. Aynı checkout'ta başka ajanlar da çalışıyor: `git checkout/stash/reset/clean` YOK, commit/push/release YOK.
- PROGRESS.md'ye dokunma (ana thread günceller). Kök dizine dosya bırakma. Sır yazma.
- Kendin yap; alt ajan başlatma.
- Bir hatayı düzeltmeden önce kök nedeni kanıtla (testle yeniden üret), sonra düzelt, sonra aynı testin geçtiğini göster. Koşmadığın testi "geçti" yazma.
- Godot'u ASLA doğrudan açma (kullanıcının ekranında pencere açılıyor, kaydı bozuluyor). Yalnız:
  - `~/.cache/trr_qa/bin/trr <ajan> sync` (repo -> özel kopya; her testten önce)
  - `~/.cache/trr_qa/bin/trr <ajan> import` (yeni/değişen görsel-ses varsa)
  - `~/.cache/trr_qa/bin/trr <ajan> test <x_audit.gd>` (headless; `scripts/dev/` altından)
  - `~/.cache/trr_qa/bin/trr <ajan> shot room_visual_capture_all.gd <mutlak_çıktı_klasörü> oda_id,oda_id` (ekran dışı görüntü; W=/H= ile boyut)
  - Ölçüm betiklerin ~1 dakikada bitsin. Yeni audit `scripts/dev/` altına.
- Referans görüntüler (düzeltme öncesi 31 oda): `~/.cache/trr_qa/base/`.
- Kanon ve palet: `docs/specs/ENEMY_LORE_ART_BIBLE.md`, `docs/specs/CANON_SPINE_2026.md`. Noroi'nin kırmızı irisi önden bakışta İZLEYİCİNİN SAĞINDAKİ gözdür (`assets/portraits/portrait_noroi.png` ve pano ile aynı), diğeri gri; her formda böyle. Yandan sprite'ta görünen tek göz, mevcut sayfadaki gibi kırmızı kalır. Shilda 216 cm (89 px), Noroi 179 cm (74 px); kareler 104x128, taban y=122.
- Noroi/Shilda sprite'ları önce `docs/specs/refs/staging/v123/`; onaysız `assets/characters/` ezilmez.
- Oyuncuya bulmaca cevabı verilmez; yalnız yön.
- Raporun kısa olsun: kök neden, değişen dosya:satır, test çıktısı, kalan/şüpheli.

## Oda numaraları
01 awakening, 02 awakening_balcony, 03 awakening_passage, 04 awakening_vigil, 05 decay_vines, 06 decay_weight, 07 decay_greenhouse, 08 decay_shilda_wall, 09 decay_garden, 10 library_hall, 11 library_witness, 12 library_clockroom, 13 library_page, 14 library_forbidden_wing (Ruh Kesimi), 15 experiment_cells, 16 experiment_intake, 17 experiment_circuit, 18 experiment_authority, 19 experiment_quarantine, 20 mirrors_reverse, 21 mirrors_gallery, 22 mirrors_unbroken, 23 mirrors_labyrinth, 24 mirrors_shrine (Gölge Atılışı), 25 mirrors_1927, 26 core_threshold, 27 core_seal_chamber, 28 core_memory_vault, 29 core_bloom_garden, 30 core; 01A awakening_s_room.

## Kullanıcının istekleri
Mekanik: (M1) atılma kaybolmuş; (M2) ODA 01'de görünür sebep olmadan ölüm; (M3) ODA 20 ters yön girip çıkıyor, tüm odada sabit kalmalı ve oyuncuya açıkça söylenmeli; (M4) ODA 23 son basamakta ayna ve gerçek basamak üst üste; (M5) final, son arınma ruhları yenilip toplanmadan ve mühre son kez dokunulmadan başlamamalı.
Animasyon/sanat: (A1) yürüme/koşma: çubuk bacak, diz bükülmüyor; (A2) ceset taşıma kötü, ağırlık hissi yok; (A3) ODA 14 Ruh Kesimi ikon+animasyon tamamen yenilensin; (A4) yol gösteren siluet doğru düzgün, gizemli bir gölge varlık olsun; (A5) kristal mühür kırılması: parçacık, ışık, tempo; (A6) final sahneleri (X'in kırmızı nesneyle Noroi'nin ruhunu çekmesi vb.) etkileyici sinematik olsun.
Odalar: (R1) ODA 02 pencere arkaları boş/anlamsız, "bedenin köprü olması" mekaniği iyi ama görseli saçma; (R2) ODA 03 basamak/halka görselleri oyunun ruhuna aykırı; (R3) ODA 04 ara sahnesi düşük kalite ve çok kısa; (R4) ODA 27 arka planı aşırı slop.
UI: (U1) kontrol/HUD yerleşimi, örnek görsellerle; (U2) konuşma balonu metne göre boyutlansın; (U3) Shilda ölüm sözü bazen okunamadan geçiyor; (U4) yankı mühürleri (kırmızı, içinde amblem) çok küçük.
Anlatı/ses: (N1) hiçbir söz havada kalmasın, her ayrıntı bağlansın; (N2) aynalarda kendi yansımamız görünsün, Lanet > %50 olunca kaybolsun; (N3) aynaların içinde kalanlar belli açılardan gerçekten görünsün; (N4) 3 kez tekrarlanan "Aynalara uzun bakma / İçlerinde kalanlar oldu" doğal ve anlamlı bir şeyle değişsin; (S1) bazı odalarda müzik yok, odalar arası süreklilik sağlansın.
