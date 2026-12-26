# Noroi sprite üretim brief'i (native yoğunluk)

Karar tarihi: 2026-12-24. Kullanıcı isteği: gerçek oyunlardaki gibi profesyonel sprite animasyonu; oyunun piksel yapısına ve Shilda'ya uyumlu.

## Teşhis
- Shilda (`keeper_sheet.png`) 1 doku pikseli = 1 oyun birimi. Mevcut Noroi 229 px dokuyu 96 birime sığdırır: 1 birime 2,385 piksel. Yan yana iki ayrı oyun gibi durur (`ref/density.png`).
- Yürüme, koşma ve itmede bacaklar düz tek renk siluet; ham PixelLab yürüyüşünde bot, bağcık ve kemer vardı (`ref/raw_vs_baked_strips.png`, 1. satır ham, altı işlenmiş). Ayrıntı Python birleştirmesinde kayboldu.
- Klipler en az üç ayrı çizim tarzında.

## Hedef
- **Yoğunluk:** 1 piksel = 1 oyun birimi, Shilda ile aynı. Ara ölçek, yarı saydam kenar, karışık piksel boyu yok.
- **Boy:** ayakta tepe tutamı dahil yaklaşık 74–75 px, saçsız gövde yaklaşık 70–72 px. Shilda saçsız yaklaşık 87–88 px (183 cm / 227 cm). Yaklaşık 7 baş boyu; baş sonradan büyütülmez, yapıştırılmaz.
- **Son kare:** GFlow V2/V3 (`2720×1530` `1×4` `16:9` → kare-bazlı / FFT faz-kilitli orta-%50 medyan regrid) hattından çıkan piksel-kilitli kareler Noroi için `96×96` (`feet_row = 91`, ayak pivotu `(48,92)`), Shilda için `104×128` (`feet_row = 122`) tam sayı tuvaline kayıpsız hizalanır, sağa bakar.
- **Palet:** Birleşik **`41`-renkli Shilda+Noroi CIE Lab gotik LUT** (`0` saf siyah `#000000`, `0` neon `HSV S > 0.70`, `0` yeşil `65°..175°`, `ΔE ≥ 4.2`): koyu erik kontur, kirli mor, soluk gül beyazı, gri, kızıl. Kontur ve gölge dili Shilda gibi: koyu erik kontur, büyük okunur kümeler, tek piksel gürültü yok.
- **Kimlik:** dağınık beyaz saç ve tepe tutamı; bakana göre sağ göz koyu doğal kırmızı, sol gri; yırtık soluk pelerin, kızıl astar, omuzda kızıl nişan; siyah yüksek yaka, kızıl atkı şeridi, iki kemer, kalçada kitap, kapalı eldiven, bağcıklı bot; düz ince kılıç ve yakut kesiş yayı yalnız `attack*` ve `soul_cast` kliplerinde bulunur (`idle`, `walk`, `run`, `jump`, `fall`, `land`, `dash`, `push`, `hurt`, `death` kılıçsızdır). Referans `ref/board_ok.png` ve `ref/pixel_ok.png`; başka görsel referans değildir.

## Zorunlu Üretim Kanonu — GFlow V2/V3 (2026-12-26, bağlayıcı)
Eski HD 90° küçültme + elle yüz düzeltme yaklaşımı ve ücretli PixelLab varsayılan hattı (üyelik kullanıcı tarafından iptal edildi) yürürlükten kaldırılmıştır. Yeni ve bağlayıcı üretim hattı:
1. **Python/PIL boyama KESİNLİKLE YASAKTIR (kalıcı):** Karakter, yüz, saç, uzuv veya kıyafet için Python/PIL ile piksel boyama, parça yapıştırma ya da HD 90° yan profili küçültüp elle düzeltme yapılamaz.
2. **Birincil motor — `Nano Banana 3` (`1×4` `16:9`, düz `#00FF00` arka plan):**
   - **GFlow MCP (`TMPDIR=/tmp`):** Tüm sağlayıcılarda (`claudeAgent`, `codex`, `antigravity a1..a4`, `gemini`, `copilot`) `TMPDIR=/tmp` ile kuruludur. **Tek-sahip ban/WAF koruması:** GFlow'a **her zaman yalnız tek bir Neon (`gemini-4-neon`) ajanı** sıralı girer (`≥ 25 sn` çağrılar arası bekleme, sıfır paralel tarayıcı, `HTTP 403 / WAF` veya `429`'da **0 otomatik retry** ve soğuma süresi bekleme).
   - **WAF soğuma / yedek hat:** Kullanıcı Chrome profilinden bağımsız sunucu-taraflı **`image-generator` (`gemini-nano-banana-3`)** — `503` önlemek için **sıralı tekil çağrı** (aynı anda en fazla `1` aktif çağrı).
   - **PixelLab politikası:** Ücretli PixelLab üretimi varsayılan değildir (üyelik iptal; `create_image_pro`, `animate_image_pixminimax` ve `animate_with_skeleton_v3` varsayılan değildir). Yalnız **`0.00` kredili `pixellab:pixelart_workbench`** son çare cerrahi temizlik (`carry_run` 3. kol, artık kılıç yayı vb.) için serbesttir.
3. **Tek-Kare Kimlik + Nötr Silüet Poz Kılavuzu (`2720×1530` `#00FF00`):** Her `1×4` hareket şeridine **yalnız tek-kare kimlik çapası + kanon sayfa + nötr gri silüet poz kılavuzu** verilir. Başka bir renkli `1×4` şerit **ASLA** referans verilmez (difüzyon uzamsal klonlamasını önler).
4. **Deterministik Python + FFmpeg paketleme:** Kare-bazlı / FFT faz-kilitli orta-%50 medyan regrid → `#00FF00` chroma temizliği + `1 px` kenar despill → **birleşik `41`-renkli Shilda+Noroi CIE Lab gotik LUT** (`0` saf siyah `#000000`, `0` neon `HSV S > 0.70`, `0` yeşil `65°..175°`, `ΔE ≥ 4.2`) → tam sayı tuval & zemin hizalama (`Noroi 96×96, feet_row = 91`; `Shilda 104×128, feet_row = 122`) → tekil `G5-STRAY == 0` → `ffmpeg palettegen=stats_mode=full + paletteuse=dither=none` GIF/MP4 kodlaması (**Pillow `mode="P"` çok kareli GIF kodlaması yasaktır** — RGB palet bozulması yapar).
5. **Kılıçsız lokomosyon kuralı:** `idle`, `walk`, `run`, `jump`, `fall`, `land`, `dash`, `push`, `hurt`, `death` kılıçsız üretilir; kılıç/yakut kesiş yayı yalnız `attack*` ve `soul_cast` kliplerinde bulunur.

## Yöntem (sektör pratiği)
1. Tek ana kare onaylanır; bütün klipler ondan türer.
2. Önce anahtar pozlar: hareket en az kareyle okunmalı. Ara kare sonra eklenir (Dead Cells yaklaşımı).
3. Koşu 8 kare: temas, çöküş, geçiş, yükseliş × 2 adım; uçuş anı var. Yürüyüş 8 kare: aynı dört poz × 2, hep bir ayak yerde.
4. Siluet testi: tek renge boyanınca poz okunmalı, iki bacak ayrılmalı.
5. Pelerin ve saç gövdeyi 1 kare geriden izler; gövde eğimi leğenden: yürüme 6–10°, koşma 10–16° (2026-12-24 v3 denetiminde gevşetildi), taşıyarak koşma 10–16°, itme 22–32°.
6. Yakın ve uzak bacak hep aynı değer farkını taşır, karelerde yer değiştirmez.

## Yasak
Python/PIL ile karakter/yüz/saç/uzuv/kıyafet piksel boyama, parça yapıştırma, eğme veya HD 90° yan profili küçültüp elle düzeltme; `Skeleton2D` kukla; başka bir renkli `1×4` şeridi referans verme (uzamsal klonlama yapar); GFlow'a birden fazla ajanla/paralel girme veya `HTTP 403 / WAF` / `429` hatasında otomatik retry yapma; ücretli PixelLab üretimi (üyelik iptal, varsayılan değil; yalnız `0.00` kredili `pixellab:pixelart_workbench` son çare cerrahi temizlik için serbest); lokomosyon kliplerine (`idle`, `walk`, `run`, `jump`, `fall`, `land`, `dash`, `push`, `hurt`, `death`) kılıç koyma; Pillow `mode="P"` çok kareli GIF kodlaması (RGB palet bozulması); büyütülmüş veya bulanık kare; düz siluet bacak; Shilda atlasına dokunma. Python yalnız deterministik paketleme yardımcısıdır (FFT faz-kilitli orta-%50 medyan regrid, `#00FF00` chroma + `1 px` despill, `41`-renkli CIE Lab gotik LUT, `feet_row` tam sayı hizalama, tekil `G5-STRAY == 0`, metrik/pano ve `ffmpeg palettegen=stats_mode=full + paletteuse=dither=none` GIF/MP4).

## Sinematik & Jenerik Tipografi
Boyalı ara sahneler, final bölüm kartı ve jenerikte bloklu piksel font kullanılmaz; %100 Türkçe glifli anti-aliased SIL OFL serif **`Spectral`** (`assets/fonts/Spectral-Medium/SemiBold/Bold/Italic.ttf`) kullanılır (`PixeloidSans` yalnız piksel oda UI/HUD'ındadır).

## Kabul kapıları (her kare için)
1. Yoğunluk ve boy Shilda yanında doğru.
2. Botlar, kemer ve bacak gölgesi okunuyor; kopuk piksel yok (`G5-STRAY == 0`), `41`-renk Shilda+Noroi CIE Lab LUT temiz (`0` `#000000`, `0` neon, `0` yeşil).
3. Baş, pelerin, nişan (ve silahlı `attack*`/`soul_cast` kliplerinde kılıç/kesiş yayı) bütün karelerde aynı karakter; lokomosyon klipleri kılıçsız.
4. Döngü dikişsiz, ayak kaymıyor.
5. Aynı tarz: herhangi iki klipten birer kare yan yana aynı elden çıkmış görünür.

Sıra: ana kare + koşu + yürüyüş (pilot) → bağımsız görsel denetim → kullanıcı onayı → kalan klipler → oyuna alma ve testler.
