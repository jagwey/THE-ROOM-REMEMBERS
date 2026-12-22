# v1.23 Yetenek & Efekt Briefi — ODA 14 Ruh Kesimi (Soul Cut) İkon, Animasyon ve Dalga (A3)

- **Sahip:** v5 (Sanat Yönetmeni) → **Üretici:** Astra (`gpt-6.3-astra`)
- **Referans Görüntüler (Mevcut):** `~/.cache/trr_qa/base/15_library_forbidden_wing.png`, `assets/props/slash.png`, `assets/characters/noroi_motion/soul_cast/00..03.png`
- **İlgili Sahne / Betikler:** `scenes/rooms/library_forbidden_wing.tscn:76-83` (`SoulSlash` `ability_pickup.gd`), `scripts/player/player_controller.gd:63-66, 650-683` (`SOUL_CAST_RELEASE_FRAME = 2`), `scripts/player/soul_slash_wave.gd`, `assets/characters/noroi.tres` (`soul_cast`).

---

## 1. Ne Var / Neden Kötü?

1. **ODA 14 İkonu (`assets/props/slash.png`, `64×64`, 698 yarı saydam piksel!):**
   - `15_library_forbidden_wing.png`'de sol alt yolda sarı-beyaz bulanık bir hale içinde pembe-kırmızı sıradan bir **mobil RPG hilal kesiği** yüzüyor. Hem 698 yarı saydam anti-alias pikseliyle sert piksel standardını kırıyor, hem de Noroi'nin sahnedeki repliği (*"Havada asılı bir kesik var. Işıktan yapılmış gibi."*) ile bağdaşmayan ucuz bir çıkartma gibi duruyor.
2. **Noroi `soul_cast` Animasyonu (`assets/characters/noroi_motion/soul_cast/00..03.png`, 4 kare @ 12 fps):**
   - İncelenen karelerde: `f0` neredeyse durgun; `f1` kılıcı düz uzatıp ucuna ufak kırmızı `#` işareti koymuş; `f2` kılıç ucuna kırmızı halkalı beyaz `+` (hedef/ateş topu gibi!) yapıştırmış; `f3` kılıcı zayıfça indirmiş. Gövde dönmesi, savurma yayı (smear), pelerin tepkisi ve ağırlık yok.
3. **Ruh Kesimi Dalgası (`scripts/player/soul_slash_wave.gd`):**
   - Hiçbir sprite yok — Godot'ta prosedürel 9 köşeli düz mor `Polygon2D` muz (`Color(0.78, 0.6, 1.0, 0.85)`) sağa kayıp saydamlaşarak yok oluyor.

---

## 2. Hedef Görüntü — 3 Bileşenli Tek Görsel Dil

Tema: **1927 mühür bağlarını ve kırık hafıza zarını yaran soğuk fildişi-lila mekânsal yırtık** (büyücü ateşi değil, keskin bir ayna/cam kesisi + karanlık boşluk yarığı).

### 2.1 ODA 14 Yetenek Sunağı / İkonu (`soul_cut_pickup.png`, 4 kare × `48×48 px` = `192×48` + statik `assets/props/slash.png` `48×48 px`)
- **Form:** Havada hafif çapraz (`~18°` eğik) asılı duran **ince dikey bir boşluk kesiği (spatial rift)** — ortası saf obsidyen yarık (`#221B27`, 2–4 px genişlik, uçlara doğru 1 px'e sivrilir), çevresi jilet gibi keskin **fildişi ışık kenarı** (`#E1D3D1`, 1–2 px), dışında ince soğuk **lila kırılma dişleri** (`#AB98A9` / `#6E5A82`) ve yarıktan kopmuş 3–4 adet 1–2 px **koyu kızıl kıymık** (`#7E2D3A` / `#D95B6E`).
- **4 Karelik Asılı Titreşim (`8 fps`, döngü):** `f0` dar kesik (`3 px` iç yarık) → `f1` kesik hafif açılır (`5 px`), üst-alt ışık kıymığı `2 px` uzaklaşır → `f2` ince yatay 1 px kırılma çizgisi parlar (`#E1D3D1`) → `f3` daralır, döngüye döner.
- **Not:** `ability_pickup.gd`'deki `scale = Vector2(0.7, 0.7)` ve yumuşak `halo` parlama yerine **1:1 `48×48` keskin piksel** (`scale = Vector2(1, 1)`) kullanılması önerilir (kod ajanına not).

### 2.2 Noroi `soul_cast` Animasyonu (`96×96 px`, taban `y = 91`, 6 kare @ `15 fps` = `0.40 s`)
*(Not: `player_controller.gd:63` `SOUL_CAST_RELEASE_FRAME = 2` olduğu için **dalga çıkışı `f2` karesinde kilitlidir**; `f2` tam savurma zirvesi olacak. Eğer 4 kare sabit tutulursa `f0, f1, f2, f4` kullanılır — ancak 6 kare @ 15 fps güçlü vuruş hissi için birincil hedeftir.)*

| Kare | Aşama | Süre (ms) | Gövde / Duruş (`96×96`, `y=91`) | Kılıç & Kesik Yayı (Smear) | Pelerin & İkincil Hareket |
|---|---|---:|---|---|---|
| **f0** | **Hazırlık (Anticipation)** | 67 | Arka ayak `(35,91)`, ön ayak `(54,91)` dizler bükülü (`~125°`), gövde `-8°` geriye kurulu, omuz `(44,44)` | Sağ el kılıcı kalça gerisinde alçak yatay tutar `(31,62)→(18,64)`; kabza ucunda 2 px `#E1D3D1` soğuk parıltı | Pelerin yüklenmeyle öne-aşağı toplanır `(28,74)` |
| **f1** | **Atılım (Drive)** | 53 | Ön ayak `+5 px` hamle `(59,91)`, ön diz `112°`, gövde `+12°` öne döner, omuz `(54,46)` | Kol göğüs hizasında kırbaç gibi öne savrulur; kılıç ucu `x=76`'da **1 px fildişi iz** bırakır | Saç ve pelerin geride gerilir `(20,66)` |
| **f2** | **SALINIM / ÇIKIŞ (`RELEASE`)** | 67 | Tam uzanım, gövde `+18°`, omuz `(57,47)`, ön el tam ileri `(72,49)`, kılıç ucu `x=92` | **Keskin piksel orak yayı (smear):** `x=58..93, y=24..72` boyunca dış kenar `2 px #E1D3D1`, iç bant `4 px #AB98A9`, arka yırtık dişleri `#7E2D3A` ve `#221B27` boşluk çizgisi. **Dalga bu karede çıkar!** | Pelerin patlamayla arkaya kamçılanır `(14,62)`, arka çizme parmak ucunda |
| **f3** | **Devam (Follow-through)** | 67 | Ön diz derin emer (`106°`), gövde `+14°`, kılıç aşağı-ileri geçer `(68,66)→(84,76)` | Yay 4–5 keskin `#AB98A9` / `#7E2D3A` piksel kıymığına bölünüp dağılır (kılıç ucunda top/artı YOK!) | Pelerin dalgası aşağı kırılır `(18,70)` |
| **f4** | **Dengeleme (Settle)** | 73 | Gövde `+6°` doğrulur, kılıç yan-aşağı çekilir `(56,64)→(66,74)` | 2 küçük `#AB98A9` toz pikseli söner | Pelerin sırt hizasına iner `(26,75)` |
| **f5** | **Toparlanma (`idle`'a bağ)** | 73 | Nötr duruşa yakın (`+2°`), ayaklar `(42,91)` & `(54,91)` | Kılıç kın/yan konumuna oturur | `idle/00` ile pürüzsüz geçiş |

### 2.3 Ruh Kesimi Dalgası (`assets/props/soul_slash_wave_sheet.png`, 4 kare × `48×56 px` = `192×56`, `16 fps`)
- `soul_slash_wave.gd` içindeki prosedürel `Polygon2D` yerine oynatılacak **sert piksel dikey hilal yarığı**:
  - **Ölçü:** `48×56 px` (mevcut `RectangleShape2D(26, 44)` hitbox'ıyla tam uyumlu, ön uç `x=44`, gövde `x=16..44`, boy `y=4..52`).
  - **Katmanlı Piksel Yapısı (Sağa `+X` giderken):**
    - Ön kesici ağız (`x=36..45`): `2 px` keskin fildişi-beyaz (`#E1D3D1`).
    - Orta gövde (`x=26..38`): pürüzlü kristal-lila (`#AB98A9`) + iç çekirdek koyu obsidyen yırtık çizgisi (`#221B27`).
    - Arka kuyruk (`x=6..28`): geriye doğru savrulan **dişli kızıl-mor piksel kıymıkları** (`#7E2D3A`, `#5E4678`, `#221B27`) — 4 karede kıymıklar geriye kayarak keskin rüzgâr hızı verir.
  - **Sönüş (Ömür Sonu / Çarpma):** Alfa solması yerine son 2 karede (`soul_slash_wave_hit.png`, 3 kare × `48×56`) 6–8 sert piksel parçaya bölünüp kaybolur.

---

## 3. Kesin Palet (Hex)

| Rol | Hex | Kullanım |
|---|---|---|
| Mekânsal Yarık / Kontur | `#221B27` | Yarığın iç boşluğu, 1 px dış kontur |
| Koyu Eflatun Gölge | `#4A3761` | Kesik kuyruğu derinliği |
| Orta Lila Akustik Ton | `#7C6596` / `#AB98A9` | Ana ruh kesimi gövdesi ve kıvılcımlar |
| Jilet Kesik Çekirdeği | `#E1D3D1` | Kesici ön kenar, en parlak 1–2 px hat |
| Lanet / Mühür Kızıılı | `#7E2D3A` | Kuyruk dişleri ve ODA 14 ikon kıymıkları |
| Vurgu Kızıılı (Kısıtlı) | `#D95B6E` | En fazla `%1.2` piksel: 2–3 noktasal kıymık ucu |

---

## 4. Dosya Adları ve Staging Yolları

- Staging:
  - `docs/specs/refs/staging/v123/soul_cut/slash_icon_sheet.png` (`192×48`, 4 kare) + `slash.png` (`48×48`)
  - `docs/specs/refs/staging/v123/soul_cut/soul_cast/00.png..05.png` (`96×96`, 6 kare)
  - `docs/specs/refs/staging/v123/soul_cut/soul_slash_wave_sheet.png` (`192×56`, 4 kare) + `soul_slash_wave_hit.png` (`144×56`, 3 kare)
- Hedef (onay sonrası): `assets/props/slash.png`, `assets/props/soul_slash_wave_sheet.png`, `assets/characters/noroi_motion/soul_cast/*.png`.

---

## 5. YASAK Listesi

- Kılıç ucunda küçük kırmızı top, `#` veya `+` nişangâhı (mevcut `soul_cast f1/f2` hatası) **KESİNLİKLE YASAK**.
- Prosedürel düz mor `Polygon2D` muz (`soul_slash_wave.gd`) **YASAK**.
- Bulanık sarı/pembe dış hale (`slash.png` mevcut 698 yarı saydam piksel) ve `0 < alpha < 255` kenar **YASAK**.
- Neon mor/cyan anime lazer ışını (`neon_ratio > 0.015`) veya fantastik büyü çemberi **YASAK**.
- Kılıç savrulurken Noroi'nin kırmızı irisinin (bakanın sağı) kaybolması veya kostümünün değişmesi **YASAK**.

---

## 6. Kabul Ölçütü

1. ODA 14'te asılı duran yetenek ikonu, kütüphanenin karanlık taş kemerleri önünde blur olmadan "havada asılı keskin ışık yırtığı" olarak anında okunur.
2. `soul_cast` oynatıldığında `f0` hazırlık → `f2` tam yay çıkışı → `f3–f5` toparlanma ağırlığı hissedilir; dalga tam `f2` karesinde kılıç ucundan koparak çıkar.
3. Uçan dalga sprite'ı `soul_seal` (mor mühür) ve düşman kalkanlarına çarparken keskin gotik piksel dilini korur.
4. Tüm dosyalarda `semi_alpha = 0`, neon oranı `≤ %1.5`, `thematic_canon_audit.gd failures=0`.
