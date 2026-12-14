# Oy — Opus (review alt-ajanı) · Shilda turu

> Kapsam: yalnız **Shilda**. Ölçüt: `BRIEF.md` + bağlayıcı "Kullanıcı kararları":
> (1) Shilda **asalı**, (2) insan formu = **panodaki gotik siyah-bordo elbise + kırmızı göz + 216 cm**, (3) bu turda **yalnız Shilda**.
> İncelenen: `shilda_design_board.png`, `keeper_sheet.png`, `noroi_motion/idle/00.png`, `neon.md`, `opus.md`.
> Tarafsızlık notu: `opus.md` benim önerim. Puanlar, kullanıcı kararlarına uyumu ağır tartıyor. `opus.md` bu kararlardan **önce** yazıldı, ama oylama metni olduğu gibi değerlendirir.

## Panodan çıkan, iki öneride de eksik ya da hatalı olan gözlemler

- **Saç neredeyse yere kadar iniyor** (pano: ayak bileği/etek hizası). Neon "belin altı", Opus "diz" diyor; ikisi de kısa.
- **Silüeti en çok belirleyen, şeffaf kirli-beyaz dış katmanlar.** Omuzdan ve kollardan aşağı geniş diyagonal perdeler iniyor. Neon bunu "kalın 2–3 px diyagonal blok" olarak doğru yakalıyor. Opus "edge band" diyerek küçültüyor.
- **Asa:** pano insan formunda asayı **yakın (sağ) elde** gösteriyor. Asa başın biraz üstüne çıkıyor; tepede gümüş halka-yıldız, ortada kırmızı kristal, altta sarkan kırmızı damlalar var.
  - Sağa bakan yan görünüşte kameraya dönük taraf Shilda'nın **sağ** tarafı. Asa bu yüzden tam görünür.
- **Panonun insan formunda hale yok.** Halka, asanın tepesinde.
- **Pano metni "≈178 cm" diyor.** Prompt'a pano metnine güvenmemesi söylenmeli: Neon bunu yapıyor ("216 cm, NOT short"), Opus tersine 178'i benimsiyor.

## Puanlar (1–10)

| Ölçüt | Neon | Opus | Gerekçe (kısa) |
|---|---|---|---|
| Panoya kimlik sadakati (~89 px) | **7** | 6 | **Neon:** üç katmanlı elbise ve diyagonal fildişi perdeler doğru; saç kısa; varsayılanda asa yok. **Opus:** öncelik listesi iyi; perdeleri küçültüyor, asayı açıkça yasaklıyor, insan formunu tuniğe çeviriyor. |
| Kareler arası tutarlılık stratejisi | 7 | **8** | **Neon:** "Golden Anchor" tek kare (4×) + komşu-animasyon köprüleri + 4+4 kurtarma; ama 1. referans tam pano, anchor 2. sırada → model panoya kayar. Tam `keeper_sheet.png` vermek ızgara/satır kopyalama riski. **Opus:** onaylı master **şerit** her zaman 1. referans; sabit referans sırası; kırpılmış pano parçaları (yan görünüş, baş); gflow Character seçeneği; otomatik kabul kapısı. |
| Nano Banana 3 prompt kalitesi | **7** | 7 | **Neon:** her animasyon kare kare yazılmış, "NOT chibi / 216 cm" tuzağı kapatılmış. Eksileri: `grieve` ile `flower` ikisi de çiçek bırakıyor (çakışma); "halo flares", "spectral" ifadeleri glow davet ediyor. **Opus:** STYLE/LAYOUT ayrımı temiz; "same small scale as an 8-frame strip" iyi bir ölçek çapası; NO listesi net. Ama kimlik bloğu kararlara aykırı. |
| Post-process hattı sağlamlığı | 7 | **9** | **Neon:** iyi chroma + despill + flood-fill, tek `uniform_scale`, neon oranı sınırlayıcı. Eksileri: `block_px 8–14` tahmini yanlış (89 px / ~768 → ~5–6 px blok); red/yeniden-üret kriteri yok; çıktıyı **doğrudan `assets/`'e** paketliyor (staging kuralı ihlali). **Opus:** ızgara tespiti + mod örnekleme; ±2 px boy kilidi, >%6 sapmada yeniden üretim; kare sayısı tutmazsa red; yüz yönü kontrolü (ayna yok); alt satır gölge kontrolü; yalnız staging + kullanıcı onayı; flower Atlas_64…69 doğrulaması; 3 başarısızlıkta dur. |
| Maliyet / çağrı sayısı | **8** | 6 | **Neon:** Shilda ≈10 çağrı; anchor `count 2`, kalanı `count 1` → ~11 görsel (+ gerekirse 4+4). **Opus:** master `count 4`, kalanı `count 2` → ~22–24 görsel. Kabul kapısı yeniden üretimi azaltıyor ama yine de ~2× pahalı. |
| Kullanıcı kararlarına uyum | **6** | 2 | **Neon:** insan formu = pano elbisesi + kırmızı göz + 89 px ✔; asa ✘ (varsayılan eller boş, yalnız `attack` için opsiyonel); Noroi ayrı bölümde, sorun değil. **Opus:** üç kararın üçünü de çiğniyor: "NO staff", tunik + gri-mavi göz, 73 px (178 cm). |
| **Toplam** | **42 / 60** | 38 / 60 | |

## Kazanan (Shilda): **Neon**

**Gerekçe.** Bağlayıcı kararlardan ikisine (insan formu ve 216 cm) Neon zaten uyuyor. Animasyon ritimleri ve kimlik tarifi panoya daha yakın. Opus'un yapısal üstünlüğü (hat, referans disiplini) taşınabilir. Kimlik bloğu ise kararlara ters olduğu için baştan yazılmak zorunda.

## Neon'a mutlaka eklenecekler (kullanıcı kararı — pazarlık dışı)

### 1. Asa her Shilda şeridinde

Kimlik kilidine şu satır eklenir; `hands empty/free (no staff)` ve "opsiyonel asa" notu silinir:

```text
- She ALWAYS carries her Guardian Staff in her near (right) hand: a slender 1-2 pixel dark-silver shaft as tall as her, topped just above her head by a small silver ring with a four-pointed star-cross and a tiny crimson crystal at its centre, 2 tiny crimson drop tassels hanging from the ring. Flat colours, NOT glowing. The staff never leaves her cell.
```

### 2. Asa koreografisi (Neon ritimlerine eklenir)

Gesture'lar uzak (sol) kolla yapılır. Ön tarafa uzanan kol yan görünüşte görünür.

- **observe / talk / human_idle:** asa dik, yere dayalı, sabit. `talk`'ta uzak el göğüs hizasında jest yapar.
- **walk:** asa her adımda yürüyüş bastonu gibi öne konur.
- **attack:** asa ileri itilir ya da halka-yıldız ucuyla vurulur. Kızıl koruma parlaması halkanın önünde, opak, en fazla baş boyunda.
- **warn:** asa öne eğik, halka düşmana dönük. Uzak el "dur" avucu.
- **grieve:** asa omza yaslanır ya da yanına yatırılır; diz çökme sırasında yere iner.
- **flower:** asa yakın elde kalır, çiçeği uzak el koyar.
- **dash:** asa yatay, geride.
- **disappear:** asa da gövdeyle aynı opak piksel tozuna dağılır.

### 3. `human_idle` = pano

Elbise, kırmızı göz, 216 cm/89 px, **asa var, hale yok**. Hale yalnız bekçi satırlarında kalır (mevcut sheet gibi, küçük, 1 px, glow yok).

- Hale + asa halkası aynı karede üst üste binebilir. Ortak bir kural verilmeli: hale başın **arkasında**, asa halkası başın **önünde/yanında**, aralarında ≥2 px boşluk.
- Hücre sınırları: `y ≥ 20` ve asa halkasıyla birlikte genişlik ≤ 104 doğrulanmalı.
- Bu varsayımı koordinatör kullanıcıya bir kez teyit ettirsin: "Bekçi = hale + asa, insan = yalnız asa".

### 4. Saç uzunluğu

`cascading past her waist` → `cascading almost to the floor, nearly as long as the gown`.

### 5. `grieve` / `flower` ayrımı

Çiçek yalnız `flower`'da olsun. `grieve` çiçeksiz diz çöküp yas tutsun (mevcut sheet de böyle).

### 6. Glow davet eden ifadeleri sil

`halo flares subtly sharper` ve `spectral-fast` → `halo unchanged` ve `fast`.

## Kaybedenden (Opus) birleştirilecek somut öğeler

1. **Referans seti ve sırası.**
   - Tam pano + tam sheet yerine kırpımlar kullanılır:
     - R2 pano yan görünüş;
     - R3 baş/zambak;
     - **asa kırpımı** (yeni, "Accessories → Guardian Staff");
     - R4 `keeper_sheet` satır 0, 4× nearest;
     - P1 palet kutuları.
   - Tam pano en sona.
   - Onaylanınca **onaylı master şerit her zaman Referans 1** olur (tek kare anchor yerine ya da onunla birlikte).
   - Sıra her çağrıda sabit kalır.
2. **STYLE + LAYOUT bloğu.** Opus'un "every art-pixel is the same size", "same small character scale as an 8-frame strip, leave large empty green margins" ve "nothing else in the image" cümleleri Neon `[STYLE_LOCK]`'una eklenir.
3. **Kimlik NO listesi.** `physical, solid person, not a ghost, not transparent. NO wings, NO horns, NO armour, NO crown` (asa yasağı **çıkarılarak**).
4. **Hat düzeltmeleri** (Neon Adım 1–7 üzerine):
   - **Hedef dizin:** tüm çıktı `docs/specs/refs/staging/shilda/`'ya. `assets/` yalnız canon audit `failures=0` + `canon-art-critic` + kullanıcı onayından sonra.
   - **Izgara tespiti:** histogram/otokorelasyon + blok başına **mod** örnekleme; blok tahmini ilk çıktıda ölçülür (sabit 8–14 değil).
   - **Kabul kapısı:** kare sayısı = N; gövde 89 ±2 px; palet dışı piksel 0; alpha yalnız 0/255; yüz yönü sağ (ayna çevirme yasak).
   - **Red kuralları:**
     - sapma >%6 → **yeniden üret, düzeltmeye uğraşma**;
     - aynı animasyonda 3 ardışık başarısızlık → dur, kullanıcıya sor.
   - **Gölge kontrolü:** alt satır genişliği > etek genişliği ise uyarı.
   - **Yatay çapa:** gövde medyanı (göğüs–kalça satırları). Bounding box değil, çünkü saç ve asa bbox'ı kaydırır. **Asa medyandan hariç tutulmalı.**
   - **Paketleme:** `flower` paketlemesinden önce `keeper.tres` Atlas_64…69 sırası doğrulanır; `.tres`'e dokunulmaz.
5. **Palet.** `keeper_sheet.png`'nin mevcut 28 rengi + kanon 7 temel alınır. Neon'un 24'lük listesi buna eşlenir. Asa için gümüş ramp eklenir (ör. `#9C9AA0`, `#C9C6CC`).
6. **gflow teknik notları.**
   - Yerel dosya referansı kullanılır: UUID referansı nano3'te 1 adet / 9:16 / count 1 ile sınırlı.
   - `thinking_level` verilmez.
   - İsteğe bağlı: `gflow_character_create` ile kayıtlı "Shilda" karakteri, önce yerel referansla A/B.
7. **Üretim sırası.**
   - Önce yalnız `observe` master.
   - Sonra staging'de post-process + `scenes/dev/preview.tscn`'de Noroi idle ile yan yana boy kontrolü (89/74 ≈ 1.207).
   - Kullanıcı onayı.
   - Ancak sonra kalan 9 şerit. Her kredi harcayan adımdan önce onay.

## Özet

Neon kazanır, ama **olduğu gibi kullanılamaz**: asa eklenmeden üretime girilmemeli. Birleşik prompt = Neon kimlik + ritimleri, Opus'un referans disiplini, STYLE/LAYOUT ve kabul kapılı staging hattıyla.
