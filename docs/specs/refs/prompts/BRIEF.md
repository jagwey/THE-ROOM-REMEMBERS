# Prompt yarışması — Shilda & Noroi sprite üretimi

Proje: THE ROOM REMEMBERS (Godot 4.7.2, yan görünüş pixel-art). Üç model (Neon, Astra 6.3, Opus) aynı brief'le bağımsız prompt yazar, sonra hepsi oylar; ortak kazanan prompt ile üretim yapılır.

## Referanslar (kullanıcı onaylı resmi kanon — görselleri BİZZAT aç ve incele)
- `docs/specs/refs/shilda_design_board.png`
- `docs/specs/refs/noroi_design_board.png`
- Oyundaki mevcut stil için örnek kareler: `assets/characters/noroi_motion/idle/00.png` (96×96), `assets/characters/keeper_sheet.png` (104×128 kareler, 9 satır; animasyon listesi `assets/characters/keeper.tres`).

## Kısıtlar
- Boy: Shilda 216 cm, Noroi 179 cm (oran 1.207). Oyunda Noroi görünür boyu ≈74 px (96×96 kare) → Shilda ≈89 px (104×128 kare), ayak tabanı mevcut sheet ile aynı satırda.
- Yan görünüş (side view, sağa bakan), oyunun mevcut piksel yoğunluğu/outline stiline uyumlu, nearest-neighbour, bulanık küçültme ve palet-swap hilesi yok.
- Noroi: SAĞ iris her formda kırmızı (orijinal asimetri) — kalıcı kural.
- Kanon: 17 Haziran 1927 03:14 donmuş gotik tesis; bkz. `docs/specs/ENEMY_LORE_ART_BIBLE.md`.
- Üretim aracı (2026-12-14 kararı): **Nano Banana 3** (Google Flow, gflow MCP `gflow_generate_image`, model `nano3`, 14'e kadar referans görsel, aspect 16:9/1:1/4:3/3:4/9:16). Pano görselleri + oyundaki mevcut sprite örnekleri referans olarak verilir. Tüm kareler TEK görselde yatay sprite şeridi (sprite strip) olarak, düz tek renk arka planla üretilir ki kareler arası tutarlılık korunsun.
- Nano Banana gerçek piksel ızgarası üretmez: çıktı sonra bizim hattımızda nearest-neighbour ile hedef boya (Noroi ~74 px, Shilda ~89 px) indirilir, sabit palete kuantize edilir, outline elle temizlenir. Prompt bunu kolaylaştırmalı (büyük, net bloklu pikseller, sınırlı palet, 1 px koyu outline, anti-aliasing yok, gölge/zemin yok, karakterler aynı ölçek ve aynı zemin çizgisinde).
- PixelLab yalnız yedek (deneme hesabı, günde ~20 üretim): gerekirse `image_to_pixelart` dönüşümü için.

## Kullanıcı kararları (2026-12-14, oylamada bağlayıcı)
- Pano > eski spec/bible: Shilda **asalı** (bible'daki asa yasağı kalkar, bible güncellenecek).
- Shilda insan formu da panodaki gibi: gotik siyah-bordo elbise, kırmızı göz, **216 cm** (eski 1927 tunik / gri-mavi göz / 178 cm spec'i geçersiz).
- Bu turda **yalnız Shilda** üretilir. Noroi olduğu gibi kalır; Shilda sonucu görüldükten sonra karar verilecek (Noroi promptları saklanır, şimdi kullanılmaz).
- Lanetli Noroi'nin dev mühür halesi sprite'a gömülmez, gerekirse ayrı efekt (ileride).
