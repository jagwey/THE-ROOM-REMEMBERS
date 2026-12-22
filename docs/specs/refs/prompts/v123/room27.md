# v1.23 Oda Briefi — ODA 27: Mühür Odası (`core_seal_chamber`) (R4)

- **Sahip:** v5 (Sanat Yönetmeni) → **Üretici:** Astra (`gpt-6.3-astra`)
- **Referans Görüntü (Mevcut):** `~/.cache/trr_qa/base/28_core_seal_chamber.png`
- **Ölçü Alınacak İyi Komşu Odalar:** `~/.cache/trr_qa/base/01_awakening.png` (`awakening/far.png`), `03_awakening_passage.png` (`decay/far.png`), `21_mirrors_reverse.png` (`mirrors/far.png`) ve `31_core.png` (`core/far.png`)
- **İlgili Sahne / Betikler:** `scenes/rooms/core_seal_chamber.tscn` (`room_width=960`, `Bond1/2/3` @ `x=220, 360, 500`, `SealBeat` @ `x=640`, `keeper_observe` @ `x=780`), `scripts/world/room_atmosphere.gd:67` (`&"core_seal_chamber": "res://assets/backgrounds/core/far_alt.png"`).

---

## 1. Ne Var / Neden Kötü?

`28_core_seal_chamber.png` doğrudan incelendiğinde `assets/backgrounds/core/far_alt.png` (`640×360`) oyunun en kötü "slop" arka planıdır:
1. **Düz Prosedürel Tuğla Izgarası:** Derinlik, ışık yönü veya aşınma olmayan tekdüze dikdörtgen tuğla döşemesi.
2. **İlkel Vektör Semboller:** Orta kemerde düz geometrik elmas + iki ince kırmızı dikey çubuk; yan kemerlerde basit cetvelle çizilmiş merdiven çizgili dikdörtgenler. 1927 gotik araştırma tesisiyle hiçbir bağı yok.
3. **Ucuz Neon/Airbrush Parlama & MS-Paint Damarlar:** Kemerlerin içinden taşan pembe-kırmızı yumuşak radyal blur glow + duvara gelişigüzel karalanmış 1–2 px neon kırmızı çatlak çizgileri (`#FF2040` hissi).
4. **Komşu Odalarla Tam Kopukluk:** `31_core.png` (`core/far.png`) ve `21_mirrors_reverse.png` (`mirrors/far.png`) çok katmanlı gotik sütunlar, mimari perspektif ve keskin piksel taş dokularına sahipken, ODA 27 bambaşka, amatör bir oyundan yapıştırılmış gibi duruyor.

---

## 2. Hedef Görüntü — 1927 Çekirdek Kilit / Mühür Mahzeni

ODA 27, Çekirdek'ten hemen önceki **son mühür bölmesidir** (Nisan 1927'de Kurucu X'in Çekirdek mührünü vurduğu, 3 ruh bağının tutulduğu yer — `CANON_SPINE_2026.md` §1.1 & §3.3).

### Kompozisyon (`640×360` yatayda dikişsiz döngü — veya `960×360` tam oda `RoomArchitecture`)
- **Önerilen Yaklaşım:** `assets/backgrounds/core/far_alt.png` **`640×360`** olarak tamamen yeniden boyanır (aynı dosya `core_memory_vault` ve `core_last_record` tarafından da kullanılıyor; bu yüzden **yatayda dikişsiz 640 px döngü** üç odayı birden kurtarır!).
- **3 Derinlik Planı (`01_awakening.png` & `21_mirrors_reverse.png` yoğunluğunda):**
  1. **Ön Mimari Çerçeve (`y = 0..270`):** İki kalın, yivli gotik taş sütun (`x = 0..56` ve `x = 584..640`, başlıklarında kırık kemer kaburgaları ve tavana uzanan demir kenetler). Üst kenar (`y = 0..48`) koyu taş kemer tonozu ve aşağı sarkan ağır paslı gergi zincirleri.
  2. **Orta Plan — Mühür Perdesi & Üçlü Niş (`x = 72..568`, `y = 32..252`):**
     - **Merkez Büyük Sivri Kemer (`x = 200..440`):** Dev bir **1927 dökme demir-pirinç mühür kapağı / akustik kilit perdesi** (içi içe geçmiş oymalı taş kemer silmeleri, perçinli ağır koyu demir kanatlar `#281B2C`/`#4A2B44`, ortasında üçlü kilit yuvası). Perdenin ortasındaki dar dikey çatlakta çok kısıtlı, derin kan-kızılı iç kor ışığı (`#7E2D3A` → `#521D29`, **keskin piksel adımlarıyla**, airbrush blur YOK!).
     - **İki Yan Niş (`x = 72..184` ve `x = 456..568`):** Dar sivri gotik taş kemerler; içinde **1927 boru/kablo kanalları, paslı vana çarkı silueti ve yüksek pencerelerden sızan soğuk kül-mor boşluk ışığı** (`#4A2B44` → `#281B2C`), tabanlarda kırık mermer kaideler ve kurumuş koyu zambak dalları (`#521D29`).
  3. **Alt Kuşak (`y = 228..288` — Oyuncu & Bağ Okunurluk Bandı):**
     - Süpürgelik ve alt duvar bölgesi kasten **koyu ve sakin** (`#17111B` → `#241423`) tutulur; böylece ön plandaki **Noroi**, **Shilda**, **3 adet `Bond` mührü (`x=220, 360, 500`)** ve ön plandaki `core/front.png` çiçekleri arka plana karışmadan kristal gibi öne çıkar.
- **Işık Yönü:** Üst-sol sabit soğuk taş kenar ışığı (`#8E5A73` / `#AB98A9`), yalnız merkez mühür yarığından sınırlı alt-orta koyu kızıl yansıma (`#7E2D3A`).

---

## 3. Kesin Palet (Hex) — `core/far.png` ve `mirrors/far.png` ile Kilitli

| Rol | Hex | Kullanım |
|---|---|---|
| Derin Boşluk / Harç / Kontur | `#16101B` / `#17111B` | Kemer içi derinlik, harç çizgileri, alt gölge bandı |
| Koyu Obsidyen Taş | `#281B2C` / `#322A39` | Ana duvar kütlesi, demir mühür kanatları |
| Orta Mor-Arduvaz Taş | `#3D1F34` / `#4A2B44` | Sütun gövdeleri, kaburga kemerler, oyma silmeler |
| Taş Kenar Işığı | `#775268` / `#8E5A73` | Üst-sol mimari pahlar, perçin vurguları, kırık mermer |
| Soğuk Yüksek Vurgu | `#AB98A9` | Yalnız en keskin 1 px kenar/metal yansımaları |
| Mühür Koyu Kızıılı | `#521D29` | Çatlak içi koyu kor, kurumuş sarmaşık/zambak |
| Mühür Odak Kızıılı | `#7E2D3A` | Yalnız merkez kilit yarığı ve kabartma mühür kenarı |
| Kısıtlı Sıcak Kor | `#B34B5E` | En fazla `%0.8` piksel: yarığın en içindeki 1–2 px çatlak hattı |

---

## 4. Boyut, Katman ve Dosya Adı

| Dosya Adı | Boyut (px) | Katman / `z_index` | Tekrar / Filtre |
|---|---:|---:|---|
| `assets/backgrounds/core/far_alt.png` | **`640×360`** | `ParallaxFar` (`z = -7`, `scroll_scale=0.15`) | Yatayda dikişsiz (`x=0` ile `x=639` birebir birleşir), `TEXTURE_FILTER_NEAREST` |
| *(Staging yolu)* `docs/specs/refs/staging/v123/room27/core_far_alt.png` | **`640×360`** | İnceleme & onay sonrası hedefe taşınır | 0 yarı saydam piksel (`RGB` veya tam opak `RGBA`) |

- **Not:** `core/mid.png` `room_atmosphere.gd:206`'da gizlidir; `core/front.png` (`z = -4`) alt zambak/taş sunak ön planı olarak kalır. Bu yüzden tüm mimari ağırlık `core/far_alt.png` üzerinde temizce çözülür ve `core_memory_vault` ile `core_last_record` da otomatik olarak iyileşir.

---

## 5. YASAK Listesi

- Düz tekrarlayan prosedürel tuğla ızgarası **KESİNLİKLE YASAK**.
- İlkel geometrik elmas/çizgi vektör rünleri ve MS-Paint tarzı kırmızı dal/damar karalamaları **YASAK**.
- Yumuşak radyal airbrush pembe/kırmızı glow ve neon doygunluk (`HSV s>0.72 && v>0.72` > `%1.5`) **YASAK**.
- Bulanık / anti-aliased fırça darbeleri veya yarı saydam pikseller (`0 < alpha < 255`) **YASAK**.
- `y = 228..288` karakter yürüyüş bandında yüksek kontrastlı parlak nesne (oyuncu ve 3 `Bond` mührüyle çakışır) **YASAK**.
- Ortaçağ katedral vitrayı, fantastik büyü çemberi veya bilimkurgu lazer konsolu **YASAK**.

---

## 6. Kabul Ölçütü

1. `28_core_seal_chamber.png` yakalandığında `01_awakening.png`, `21_mirrors_reverse.png` ve `31_core.png` ile yan yana tek bir sanat yönetiminin ürünü olarak okunur.
2. `x = 0` ve `x = 639` kenarları yan yana getirildiğinde (2× döngü testi) hiçbir dikey ek yeri veya tuğla kayması görünmez.
3. Ön plandaki Noroi, Shilda ve `Bond1..3` soul mühürleri `y = 228..288` koyu bandının önünde anında okunur.
4. `semi_alpha = 0`, neon piksel oranı `≤ %1.5`, renk sayısı kontrollü piksel kümeleri (≤ 32 ana ton, sıfır blur).
