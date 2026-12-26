# 2D Piksel-Art Animasyon Kuralları (Tek Kaynak Rehber)

Bu belge, **THE ROOM REMEMBERS** (Godot 4.7.2, `640×360` mantıksal / `1280×720` `2×` yan görünüşlü gotik aksiyon-gizem) için tüm karakter animasyonlarının bağlayıcı teknik ve sanatsal kurallarının tek kaynağıdır. Oran ve kamera ölçeği sınırları için [README.md](README.md) rehberi ile birlikte uygulanır.

**Klasik disiplin dayanağı:** Bu kurallar *Castlevania: Symphony of the Night* (Alucard ağır ipek pelerin dalgası, parlaklık tepesi kayması, kontrollü öne eğimli gotik adım ve sabit silah hattı), *Blasphemous* (Penitent One ağır kumaş dikey ağırlık düşüşü, yırtık etek ucu gecikmesi, omuz kütlesi aktarımı, keskin opak piksel silueti), *Hollow Knight* (okunur poz hiyerarşisi ve kesintisiz geçiş), Pedro Medeiros / *Saint11* (*Wave Principle* — dalga prensibi ve *contrapposto*), Lospec piksel-art lokomosyon rehberleri, Preston Blair (*Animation Techniques*) ve Richard Williams — *The Animator's Survival Kit* (8-kare simetrik adım anatomisi, *forward spine lean / line of action*, *head drag / nod / overlapping action*, *shoulder–hip contrapposto* ve ağırlık aktarımı) prensiplerini doğrudan bu projenin Godot veri hattına bağlar.

**Proje teknik referansları:**

| Parametre | Noroi (N2) | İnsan Shilda (v1.24.0) | Kaynak |
| --- | --- | --- | --- |
| **Referans boy / mantıksal boy (saçsız)** | `183 cm` / `~70–72 px` | `227 cm` / `~87–88 px` | [README.md](README.md) |
| **Hücre boyutu / `sprite_offset`** | `96×96` / `(0, -44)` | `104×128` / `(0, -59)` | `data/meta/animations.json` |
| **Zemin satırı (`feet_row` / `floor_row`)** | `91` / `92` (oyun zemini `y = 288`) | `122` / `123` (oyun zemini `y = 288`) | `data/meta/character_palettes.json` |
| **Görüntüleme ölçekleri** | `1×` (`640×360`) · `2×` (`1280×720`) · `0,9×` stres | `1×` (`640×360`) · `2×` (`1280×720`) · `0,9×` stres | `nearest` + pixel-snap |

---

## 1. 8-Kare Simetrik Adım Anatomisi (`Contact → Down → Passing → Up` × 2)

Her iki ayaklı yer değiştirme döngüsü (`walk` ve `run`) tam **8 karelik simetrik çift adım** olarak kurulur: `f0..f3` birinci adımı, `f4..f7` ise bacak/kol/omuz rol değişimiyle ikinci adımı (ayna fazı) tamamlar. Tek adımda kesilen, 4 karede tekrarlayan veya ön/arka bacak değişimi okunmayan döngüler kabul edilmez.

| Kare | Faz | Adım Yarısı | `walk` (Gotik Yürüyüş) | `run` (Gotik Koşu) |
| --- | --- | --- | --- | --- |
| **`f0`** | **Contact** | Sağ/ön temas | İki ayak yere basar (çift destek), adım tam açık; adım sesi noktası | Ön bot yere temas eder (`feet_row = 91`), arka bacak itişten yeni açılır; adım sesi noktası |
| **`f1`** | **Down (Recoil)** | Ağırlık çöküşü | Ağırlık ön bacağa biner; gövde `2–3` mantıksal px (`5–7` kaynak px) en alçak noktaya iner (`6°–10°` doğal öne eğim) | Ön diz ağırlığı emer, gövde `3–4` mantıksal px (`7–10` kaynak px) sıkışarak en alçak noktaya iner (`10°–16°` öne eğim) |
| **`f2`** | **Passing** | Geçiş | Destek bacağı dikleşir, arka bacak geçer; baş eylemsizlikle `1` kare gecikip en dip/eğik (`1–2°`) noktasını alır | Destek botu kalça altına gelir, arka diz öne toplanır; baş `1` kare gecikmeli *head drag/nod* (`2–4°` öne eğim) en dip noktasını alır |
| **`f3`** | **Up / Flight** | Yükseliş / itiş | Arka topuk iter, gövde en üst noktasına çıkar (`2–3 px` salınım); **ayak yerden kesilmez (`0 px` uçuş)** | İtiş sonrası kısa uçuş fazı: gövde en üst noktasına yükselir, en alt bot yerden **en fazla `1–3` mantıksal px** kalkar |
| **`f4`** | **Mirror Contact** | Sol/arka temas | `f0`’ın ayna temas karesi (ön/arka bacak, *contrapposto* omuz dönüşü ve gölge tonu değişir); adım sesi noktası | `f0`’ın ayna temas karesi (`feet_row = 91`, baş gecikmeli toparlanır); adım sesi noktası |
| **`f5`** | **Mirror Down** | Ayna çöküş | `f1`’in ayna ağırlık çöküşü (`2–3 px` dikey gövde salınımı tutarlı) | `f1`’in ayna sıkışma ve ağırlık emilimi (`3–4 px` dikey gövde salınımı) |
| **`f6`** | **Mirror Passing** | Ayna geçiş | `f2`’nin ayna geçişi (ön/arka bacak ayrımı açık, baş gecikmeli dip/eğik) | `f2`’nin ayna toplanma karesi (baş gecikmeli *head drag/nod* dip) |
| **`f7`** | **Mirror Up / Flight** | Ayna yükseliş | `f3`’ün ayna itişi; `f7 → f0` sarması `f3 → f4` kadar pürüzsüz | `f3`’ün ayna uçuşu (**maks `1–3` mantıksal px**); `f7 → f0` geçişinde sıçrama yok |

### Sert Sınırlar
- **`walk` karakteri:** Çift/tek destekli, yere basan doğal **`6°–10°` öne eğimli**, **`2–3` mantıksal px (`5–7` kaynak px)** dikey gövde salınımlı gotik yürüyüş olmalıdır (`0 px` uçuş). Arka bacak ile ön bacak ton/siluet ayrımı `1×` görünümde dahi okunur.
- **`run` uçuş sınırı ve öne eğimi:** Gotik koşu yerçekimli bir *kontrollü düşüştür*: **`10°–16°` öne eğimli**, **`3–4` mantıksal px (`7–10` kaynak px)** dikey sıkışma/yükselme salınımlıdır (`f1/f5` Down en alçak → `f3/f7` Up en yüksek). Uçuş karelerinde (`f3` ve `f7`) bot tabanı yerden **en fazla `1–3` mantıksal px** ayrılır. **`-5..-7 px` gibi kanguru/çizgi film zıplaması kesinlikle yasaktır.**
- **Sarma simetrisi (`f7 → f0`):** `f0` ve `f4` ayna temas kareleri arasında dikey/yatay ritim eşittir; `f7 → f0` döngü kapanışında duraksama, ani küçülme veya poz kopması olamaz.

---

## 2. Doğal İnsan Biyomekaniği: Omurga Eğimi (Forward Lean), Baş Gecikmesi (Head Drag/Nod) ve Omuz–Kalça Karşı Dönüşü (Contrapposto)

### 2.1 Hareket Çizgisi ve Omurga Eğimi (*Line of Action & Forward Spine Lean*)
- **Süpürge sopası / robot yürüyüşü yasağı:** İnsanın yürürken veya koşarken omurgasını ve başını cetvel gibi `0°` dik tutması fiziksel olarak imkânsızdır; yürüyüş ve özellikle koşu *kontrollü düşüştür* (*Richard Williams — The Animator's Survival Kit*, *Preston Blair*). Hareketli kliplerde `0°` dik gövde ve yalnız bacak oynatma **doğrudan red sebebidir**.

| Klip | Omurga Öne Eğimi | Dikey Gövde Salınımı (Mantıksal px) | Baş Gecikmesi (*Head Drag & Nod*) | Omuz–Kalça Karşı Dönüşü (*Contrapposto*) |
| --- | --- | --- | --- | --- |
| **`idle`** | `0°–3°` nötr | `1–2 px` sakin nefes | Yumuşak nefes takibi | Sakin |
| **`walk`** (`scripted_walk`) | **`6°–10°`** doğal öne eğim | **`2–3 px`** (`5–7` kaynak px; `f1/f5` dip → `f3/f7` tepe) | `1` kare gecikmeli hafif baş düşüşü/eğimi (`1–2°`, `f2/f6` dip) | `1 px` omuz–kalça zıt salınımı |
| **`run`** (`175 px/sn`) | **`10°–16°`** belirgin öne eğim | **`3–4 px`** (`7–10` kaynak px; `f1/f5` sıkışma → `f3/f7` itiş) | **`1` kare gecikmeli *head drag* + `2°–4°` öne baş/çene eğimi (`f2/f6` en dip, `f0/f4` toparlanma)** | **`1–2 px`** ileri/geri + `1 px` dikey omuz bükülmesi |
| **`carry_run`** | **`10°–16°`** yük altında eğim | **`2–4 px`** ağır çöküş (`f1/f5`) | Yük ağırlığına uyumlu `1` kare gecikmeli baş/omuz salınımı | Yükle sınırlı hafif omuz tepkisi |
| **`push`** | **`22°–32°`** ağır itme eğimi | `1–2 px` omuz çöküşü (`f1/f5`) | İtiş kuvvetiyle senkron hafif çene/boyun baskısı | Kalça itişiyle senkron omuz yüklenmesi |

### 2.2 Pelvis Merkezli Eğim (`flip_h` Işınlanmasını Önleyen Denge)
- Öne eğim verirken karakterin bütününü hücrenin önüne itmek `flip_h` dönüşünde ışınlanma üretir; **boynu sabit bir X koordinatına (`neck_x = 121` gibi) kilitlemek ise karakteri cetvel gibi dikleştirir**.
- Doğru yöntem (**pelvis merkezli eğim**): **kalçayı (pelvis) `-2..-3` mantıksal px geriye alıp göğüs, omuz ve başı `+3..+5` mantıksal px öne eğmektir.** Böylece karakterin genel kütle merkezi (`CoM X`) hücre ekseninde (`≤ ±3` mantıksal px) kalır (`0 px` `flip_h` ışınlanması), omurga ise arka itiş topuğundan boyna uzanan canlı bir `10°–16°` hareket çizgisi (*line of action*) çizer.

### 2.3 Baş Gecikmesi ve Eğimi (*Head Drag & Nod — Overlapping Action*)
- Kinetik zincir **`kalça → omurga → boyun → baş`** sırasıyla çalışır (*Richard Williams*, *Preston Blair*, *Saint11*). Baş gövdeyle aynı karede katı blok gibi hareket edemez ve nötr `0°` `idle/00` kafası açısız/salınımsız biçimde `walk`, `run` veya `carry_run` üstüne damgalanamaz.
- Gövde `f1/f5` (`Down`) karesinde en alçak noktaya vurduğunda baş eylemsizlikle **`1` kare gecikir** ve **`f2/f6` (`Passing`)** karesinde en alçak / hafif öne eğik (`1–2°` `walk`, `2–4°` `run`) konumunu alır; gövde `f3/f7` (`Up`) karesinde yükseldiğinde baş **`f0/f4` (`Contact`)** karesinde gecikmeli toparlanır.
- Bu doğal eğim ve gecikme sırasında özgün yüz oranları, bakış yönü ve koyu iris okunurluğu bozulmaz.

### 2.4 Omuz–Kalça Karşı Dönüşü (*Contrapposto / Shoulder Twist*)
- Sağ bacak öne adım attığında (`f0`) sağ kalça öne, **karşı (sol) omuz** öne döner; ayna adımda (`f4`) tersi çalışır (*Saint11*, *Lospec*, *Blasphemous*).
- `96×96` / `229×229` piksel ızgarasında `f0..f3` ve `f4..f7` fazları arasında yakın/uzak omuz ve yaka kütlelerinin **`1–2` mantıksal px (`2–5` kaynak px)** ileri/geri ve `1` px dikey bükülmesi düz karton gövde hissini kırar ve 3B ağırlık verir; koşuda serbest kol/dirsek bacak itişini dengelemek için belirgin pompalar.

---

## 3. Tek Zemin Pivotu & Pelvis Merkezli Kütle Merkezi (CoM) Kilidi

Bir karakterin yer klipleri arasında kaymaması ve yön çevirirken (`flip_h`) zıplamaması için hem dikey taban hem de yatay gövde ekseni kilitlidir.

1. **Tek zemin pivotu (`0 px` kayma):**
   - Tüm yer klipleri (`idle`, `walk`, `run`, `carry_idle`, `carry_run`, `push`, `attack`, `dash`, `interact`, `soul_cast`, `hurt`, `land`, `death`) Noroi için oyun zemini **`y = 288`** (`feet_row = 91`, `floor_row = 92`, `sprite_offset = (0, -44)`) satırına tam oturur.
   - İnsan Shilda yer klipleri `feet_row = 122`, `floor_row = 123`, `sprite_offset = (0, -59)` satırına kilitlenir.
   - İstisna yalnız havada klipler (`jump`, `fall`) ile `run` uçuş kareleridir (`f3`/`f7`, maks `1–3` mantıksal px). `dash` gibi yere yakın atılma kliplerinde destek/lunge botu zemin satırından kopamaz.
2. **Yatay kütle merkezi (`pelvis / genel kütle merkezi CoM X`) kilidi (`≤ ±3` mantıksal px):**
   - `idle`, `walk` ve `run` kliplerinin **pelvis / genel kütle merkezi (`CoM X`)** ortalaması birbirinden **en fazla `±3` mantıksal px** sapabilir.
   - Gövde bütünüyle hücre ekseninden belirgin biçimde öne veya arkaya kayarsa:
     - `idle ↔ walk ↔ run` geçişinde karakter anlık öne/arkaya ışınlanır,
     - `flip_h` ile yön değiştirildiğinde yatay ofset **iki katına** (`2 × Δx`) çıkarak görsel sıçrama üretir.
   - **Boyun/başı dik bir X koordinatına (`neck_x`) sabitleme:** Koşudaki öne eğilme, boynu geriye çekip dikleştirerek değil, **§2.2 pelvis merkezli eğim** ile (pelvis `-2..-3` mantıksal px geride, göğüs/omuz/baş `+3..+5` mantıksal px önde ve arka pelerin dengeli) verilir.

---

## 4. Mesafeye Kilitli Çift-Yürüyüş (`walk ↔ run`)

Godot çalışma zamanı (`scripts/player/player_controller.gd`), yürüyüş ve koşu animasyonlarını kör sabit FPS ile değil, gerçek kat edilen yer mesafesiyle sürer.

1. **Oyuncu hareketi** — Oyuncu kontrolünde tek hız (`175 px/sn`) ve yalnız `&"run"` kullanılır. Analog yavaş yürüyüş yoktur. `&"walk"` yalnızca kapı geçişlerindeki `scripted_walk` ve yavaş NPC gölgeleri içindir.
2. **Normalize çevrim fazı aktarımı (`walk ↔ run`):**
   - `walk` ile `run` arasında geçiş yapılırken çevrim mesafesi `0`’a sıfırlanmaz. Mevcut faz yeni klibin çevrim uzunluğuna oranlanarak aktarılır:
     ```gdscript
     next_dist = (prev_dist / prev_len) * next_len
     ```
   - Böylece `f2`’de destek olan ayak geçiş anında `f0`’a sıçramaz; adım ritmi kesintisiz sürer.
3. **`*_BOUNDARIES` ile `0 px` ayak kayması (foot skating yasağı):**
   - `walk`, `run`, `carry_run` ve `push` klipleri sabit FPS yerine, her karenin gerçek destek-botu X merkezlerinden ölçülmüş artan sınır dizileriyle (`WALK_BOUNDARIES`, `RUN_BOUNDARIES`, `CARRY_RUN_BOUNDARIES`, `PUSH_BOUNDARIES`) mesafeye kilitlenir.
   - Her fizik adımında yatay yer değiştirme (`absf(dx)`) çevrim mesafesine eklenir (`fposmod(..., boundaries[-1])`), aktif kare `bsearch` ile seçilir; destek botu yere yapışık kalır (**`0 px` kayma**).
   - `RUN_BOUNDARIES` ve diğer diziler elle tahmin edilmez; her sprite üretimi/revizyonu sonrası destek botu piksel merkezlerinden yeniden ölçülür.
4. **Adım sesi senkronu:**
   - Adım sesi (`AudioManager.footstep_from_anim()`) sabit zamanlayıcıyla değil, yalnızca gerçek yer temas karelerinde (**`[0, 4]`** — `Contact` ve ayna `Contact`) tetiklenir.

---

## 5. Hacim, Yüz, Göz, Silah & İkincil Hareket Sürekliliği

Animasyonun "amatör/yapay" görünmesinin temel nedeni pozlar arası kütle, aksesuar ve yüz tutarsızlığıdır. Aşağıdaki beş kural tüm kliplerde zorunludur:

1. **Piksel hacmi (opak alan) kararlılığı (`≤ ±8%`):**
   - Bir döngü içindeki kareler arası ve `idle ↔ walk ↔ run` arasındaki toplam opak piksel alanı sapması **`≤ ±8%`** içinde kalır.
   - Pelerin ve gövde kütlesi koşuya geçince büzülüp küçülemez (`-%19` gibi hacim çöküşü yasak) veya rastgele karelerde şişemez.
2. **Kılıçsız lokomosyon & silah (kılıç) sürekliliği:**
   - **Kılıçsız lokomosyon kuralı:** `idle`, `walk`, `run`, `jump`, `fall`, `land`, `dash`, `push`, `hurt` ve `death` klipleri **kılıçsız** üretilir; kılıç ve yakut kesiş yayı yalnız **`attack*`** ve **`soul_cast`** kliplerinde bulunur.
   - Silahlı kliplerde (`attack*`, `soul_cast`) kılıç boyu, tutuş açısı, el/kabza konumu ve yakut kesiş yayı tüm karelerde süreklidir; kılıç kareler arasında kaybolup aniden fırlayamaz.
3. **Özgün yüz ve koyu iris gölgesi (lazer göz yaması yasağı):**
   - Noroi N2’nin ve v1.24.0 İnsan Shilda’nın özgün yüz oranları, göz hizası ve koyu iris gölgesi korunur.
   - **Gözün üstüne parlak/lazer `3×3` piksel bloğu yamamak kesinlikle yasaktır.** Küçük çözünürlükte (`1×` / `0,9×`) yüz okunurluğu, parlak kare yama yapıştırarak değil, özgün iris gölgesini ve çevre ten/saç kontrastını temiz tutarak sağlanır.
4. **İkincil hareket (follow-through & overlapping action):**
   - Pelerin eteği, saç uçları ve atkı/yaka akışı gövdeyle aynı karede katı blok gibi dönmez; gövde ve kalça ivmesini **`1–2` kare gecikmeli** dalga hareketiyle izler.
   - Yön değişiminde ve duruşta pelerin ağırlığını hissettirerek sönümlenir.
5. **Hava ve iniş klipleri (`jump` / `fall` / `land`):**
   - `jump` ve `fall` klipleri hücre içinde keyfi dikey kayma yapmaz; dikey konum fizik motorundan gelir, sprite kendi pivotu içinde yukarı-aşağı sıçramaz.
   - `land` klibi ağırlığı diz ve pelerin çöküşüyle emer; yerdeki son kare pelerini yatay dikleştirip kaskatı bırakmaz, `idle` siluetine yumuşakça bağlanır.

---

## 6. Gerçek Oyun Referanslı Kıyafet, Pelerin, Saç ve Silah İkincil Hareketi

Hareket sırasında gövde ve bacaklar adım atarken kıyafetin, pelerinin, saçın veya silahın sabit kalması karakteri "karton kesim / yapıştırma" gibi gösterir. Bu bölüm, klasik 2D piksel-art referanslarından çıkarılan ölçülebilir ikincil hareket kurallarını tanımlar:

- ***Castlevania: Symphony of the Night* (Alucard):** Ağır ipek pelerin omuzdan sabitlenir; katman kıvrımları ve parlaklık tepesi (*highlight crest*) geriye doğru akıcı bir dalga halinde ilerler, koşuda koyu/kırmızı iç astar açılıp kapanarak ritmi okutur.
- ***Blasphemous* (The Penitent One):** Kumaş yerçekimi taşır; gövde hareketi bittiğinde dikey ağırlık düşüşü hissedilir, yırtık etek uçları (*tattered hem*) gövdeden `1–2` kare gecikmeli savrulup sönümlenir.
- ***Pedro Medeiros / Saint11* — Dalga Prensibi (*Wave Principle*):** İkincil hareket tek parça döndürme veya yalnız iç doku kaydırma değildir; bağlantı noktasından (*anchor*) serbest uca doğru faz gecikmeli S-eğrisi dalgası yayılır ve dış silüet hıza göre genişleyip daralır.

### 6.1 Donuk Kıyafet ve Donuk Saç Yasağı
- Hareketli hiçbir klipte (`walk`, `run`, `carry_run`, `dash`, `jump`, `fall`, `attack`) pelerin, tunik eteği veya saç uçları tek karelik donuk kopya (`hair_chg = 0%`, `cloak_chg = 0%`) olarak yapıştırılamaz.
- Sabit `idle/00` kafasının tüm hareket karelerine aynen damgalanmasıyla oluşan **`hair_chg = 0,0%`** donukluğu doğrudan red sebebidir.

### 6.2 Dalga Prensibi (*Wave Principle* — Saint11 / Alucard / Blasphemous)
- **Sabit omuz bağlantısı (*anchor*):** Pelerinin omuz/yaka bağlantı noktası omurgaya kilitli kalır; kumaş omuzdan ayrılıp havada yüzmez.
- **S-eğrisi ve parlaklık tepesi (*crest*) akışı:** Kıvrım çizgisi ve parlaklık tepesi **`4–8` kare** boyunca **omuz → orta pelerin → yırtık etek uçları** yönünde S-eğrisiyle ilerler; döngü sarmasında (`f7 → f0`) dalga fazı kırılmadan devam eder.
- **Dinamik dış silüet:** Yalnız pelerin içi ton/doku kaydırması (*texture scroll*) yeterli değildir. Pelerinin dış kenarı ve yırtık etek uçları hıza ve adım ritmine göre gerçekten genişleyip daralır, rüzgâr ve ağırlık hissi silüetten okunur.
- **Hıza ve duruma göre pelerin açısı referansları:**

| Klip / Durum | Pelerin Açısı & Davranışı | Ayırt Edici Görsel İpucu |
| --- | --- | --- |
| **`idle`** | Dikey, ağır nefes dalgası (`1–2` mantıksal px) | Etek ucu zemine yakın hafif salınır; kumaş ağır ve sakin durur |
| **`walk`** | `~15–25°` yumuşak geriye sürüklenme | Omuzdan uca ağırbaşlı ipek kıvrımı; parlaklık tepesi adım ritminde kayar |
| **`run`** | `~45–60°` belirgin savrulma | Kırmızı iç astar fazlar boyunca açılıp kapanır; dış silüet dinamik daralıp genişler |
| **`dash`** | Yatay gergin çizgi | Yüksek hız sürüklenmesiyle pelerin gövde arkasında keskin, dar hat çizer |
| **`jump` (yükselme)** | Aşağı ve geriye sarkma | Yukarı ivmeye karşı direnç; kumaş gövdenin altında ve arkasında uzar |
| **`fall` (düşme)** | Yukarı kabarma | Hava direnciyle üst/arka hacim kabarır; uçuşun son karesinde yatay kazıklaşmaz |
| **`land`** | Gövdeden `1–2` kare gecikmeli çöküş (*follow-through* / *overshoot*) | Dizler ağırlığı emdikten sonra pelerin eteği gecikmeli aşağı iner ve `idle`’a sönümlenir |

### 6.3 Yüz Kilitli, Saç Canlı
- **Yüz sabiti:** Göz hizası, koyu özgün iris, burun/çene hattı ve ifade piksel-sabit korunur; yüz okunurluğu bozulmaz ve göze parlak/lazer `3×3` yama yapıştırılmaz.
- **Gecikmeli saç ve atkı akışı:** Arka saç tutamları, üst **ahoge** ve boyun atkısı/kurdele gövdenin dikey adım salınımından **`1` kare gecikmeli** hareket eder (`idle/00..15` doğal saç fazlarından veya kontrollü tutam salınımından beslenir).
- **Ölçülebilir eşik:** Yüz-hizalı piksel fark ölçümünde **`hair_chg > 0%`** zorunludur (`0,0%` doğrudan **`FAIL`**).

### 6.4 Silah / Kol Takip Hareketi
- **Lokomosyon klipleri (`idle`, `walk`, `run`, `jump`, `fall`, `land`, `dash`, `push`, `hurt`, `death`) kılıçsızdır:** Kollar ve eller adım ritmine uyumlu, kılıçsız doğal karşı-salınım yapar.
- **Silahlı kliplerde (`attack*`, `soul_cast`)** kılıç boyu, bıçak profili ve el/kabza tutuşu sabit kalır (silah kısalmaz, kaybolmaz veya şekil değiştirmez); ancak kılıç kareler boyunca aynı açı ve konumda sabit bir damga (*rigid stamp*) gibi yapıştırılamaz, bilek ve kol hareketiyle organik yay çizer.

### 6.5 Tunik / Ceket Eteği & Bacak Uyumu
- Ön ve arka tunik/ceket etek parçaları, adım sırasında açılan diz ve uyluğun yönüne uyum sağlar: öne uzanan bacak ön etek parçasını ileri/yukarı iterken arka etek geriye hafifçe açılır.
- Etek, bacakların üstünde hareketsiz sert bir dikdörtgen gibi donamaz; her iki adım yarısında (`f0..f3` ve `f4..f7`) bacak hareketiyle tutarlı silüet ve kıvrım tepkisi verir.

### 6.6 Zorunlu Hareketli MP4 ve Yüz-Hizalı Ölçüm Testi
Her kıyafet, pelerin, saç veya silah ikincil hareket revizyonu aşağıdaki iki kapıdan geçmeden oyuna alınmaz:
1. **Yüz-hizalı piksel fark ölçümü:** Döngü kareleri yüz/göz bölgesine hizalanarak komşu kare değişimi ölçülür; **`hair_chg > 0%`** ve **`cloak_chg > 0%`** zorunludur (kılıç takip salınımı ve etek-bacak uyumu da doğrulanır).
2. **Gerçek zamanlı MP4 izlemesi:** Hareketli klip gerçek zamanlı **`10 fps`** (`walk`, örn. `walk_check.mp4`) ve **`14 fps`** (`run`, örn. `run_check.mp4`) MP4 olarak oynatılıp izlenir; pelerin S-dalgası, saç/ahoge canlılığı, etek-bacak uyumu ve kılıç salınımı akış içinde doğrulanmadan onay verilmez.

---

## 7. Tek Birleşik Baker, Linter & Video Doğrulama Kapısı

Hiçbir karakter animasyonu otomatik ölçüm + gerçek motor video incelemesi + bağımsız onay olmadan oyuna alınmaz.

### 7.1 Tek Kaynak Baker, GFlow V2/V3 Üretim Hattı ve Veri Senkronu
- **Python/PIL karakter boyama yasağı (değişmedi, kalıcı):** Karakter, yüz, saç, uzuv veya kıyafet için Python/PIL ile piksel boyama, parça yapıştırma, *affine shear* ile yamultma, HD 90° yan profili küçültüp elle düzeltme ve hareketli kliplere (`run`, `walk`, `carry_run`) sabit `0°` `idle/00` kafası damgalama **KESİNLİKLE YASAKTIR**.
- **Zorunlu 2D Karakter & Animasyon Altın Hattı — GFlow V2/V3 (`Nano Banana 3`, Godot `Skeleton2D` yasağı):** Piksel-art karakterlerde Godot `Skeleton2D`/`Bone2D` kesme-kuklası kullanılmaz (kemik döndürme piksel ızgarasını kırar ve *sub-pixel shimmer* üretir; *Blasphemous* / *Celeste* / *Castlevania: SotN* standardı kare-kare tekdüze **Sprite Sheet**'tir).
  - **Birincil motor (`Nano Banana 3`, `1×4` `16:9`, düz `#00FF00` arka plan):**
    - **GFlow MCP (`TMPDIR=/tmp`):** Tüm sağlayıcılarda (`claudeAgent`, `codex`, `antigravity a1..a4`, `gemini`, `copilot`) `TMPDIR=/tmp` ile kuruludur. **Tek-sahip ban/WAF koruması:** GFlow'a **her zaman yalnız tek bir Neon (`gemini-4-neon`) ajanı** sıralı girer (`≥ 25 sn` çağrılar arası bekleme, sıfır paralel tarayıcı, `HTTP 403 / WAF` veya `429`'da **0 otomatik retry** ve soğuma süresi bekleme).
    - **WAF soğuma / yedek hat:** Kullanıcı Chrome profilinden bağımsız sunucu-taraflı **`image-generator` (`gemini-nano-banana-3`)** — `503` önlemek için **sıralı tekil çağrı** (aynı anda en fazla `1` aktif çağrı).
    - **PixelLab politikası:** Ücretli PixelLab üretimi varsayılan değildir (üyelik kullanıcı tarafından iptal edildi; `create_image_pro`, `animate_image_pixminimax` ve `animate_with_skeleton_v3` varsayılan hattan çıkarılmıştır). Yalnız **`0.00` kredili `pixellab:pixelart_workbench`** son çare cerrahi temizlik (`carry_run` 3. kol, artık kılıç yayı vb.) için serbesttir.
  - **Tek-Kare Kimlik + Nötr Silüet Poz Kılavuzu (`2720×1530` `#00FF00`):** Her `1×4` hareket şeridine **yalnız tek-kare kimlik çapası + kanon sayfa + nötr gri silüet poz kılavuzu** verilir. Başka bir renkli `1×4` şerit **ASLA** referans verilmez (difüzyon uzamsal klonlamasını önler).
  - **Deterministik Python + FFmpeg paketleme:** Python **yalnızca** deterministik paketleme, piksel linter ve `*_BOUNDARIES` ölçümü için kullanılır: kare-bazlı / FFT faz-kilitli orta-%50 medyan regrid → `#00FF00` chroma temizliği + `1 px` kenar despill → **birleşik `41`-renkli Shilda+Noroi CIE Lab gotik LUT** (`0` saf siyah `#000000`, `0` neon `HSV S > 0.70`, `0` yeşil `65°..175°`, `ΔE ≥ 4.2`) → tam sayı tuval & zemin hizalama (`Noroi 96×96, feet_row = 91`; `Shilda 104×128, feet_row = 122`) → tekil `G5-STRAY == 0` → `ffmpeg palettegen=stats_mode=full + paletteuse=dither=none` GIF/MP4 (**Pillow `mode="P"` çok kareli GIF kodlaması yasaktır**).
  - **Kılıçsız lokomosyon kuralı:** `idle`, `walk`, `run`, `jump`, `fall`, `land`, `dash`, `push`, `hurt`, `death` kılıçsız üretilir; kılıç/yakut kesiş yayı yalnız `attack*` ve `soul_cast` kliplerinde bulunur.
- **Tek birleşik baker:** Karakter dokuları tek bir birleşik derleyici hattından (`docs/qa/v124/proportions/production/noroi/bake_noroi_n2.py` vb.) paketlenir. `--apply` bayrağı hedef çıktıları temiz biçimde yazar; **başka bir mevcut klibi (ör. `walk` klasörünü veya `.tres` kaydını) asla silmez.**
- **Metaveri ve sınır senkronu:** Her üretim/revizyon sonrasında:
  1. `data/meta/animations.json` (kare sayısı, `fps`, `stride_px`, `feet_row`, `floor_row`),
  2. `assets/characters/*.tres` (`SpriteFrames`),
  3. `scripts/player/player_controller.gd` içindeki `*_BOUNDARIES` dizileri
  tek kaynaktan eşitlenir; kodda eski kareye ait bayat adım sınırları bırakılmaz.

### 7.2 Otomatik Piksel Linter Kapıları (`scripts/dev/character_slop_linter.py`)
Her bake sonrası `python3 scripts/dev/character_slop_linter.py --character <ad> --json` çalıştırılır ve şu eşikler doğrulanır:

| Kapı | Kural | Hedef |
| --- | --- | --- |
| **`G1-ALPHA`** | Yarı saydam piksel (`0 < alpha < 255`) | Tüm karelerde **`0`** (`100% PASS`) |
| **`G5-STRAY`** | `nearest` küçültmede kopan 1 px saç/pelerin/ince hat artıkları | Gerçek VFX kareleri *(örn. `soul_cast[01]` kıvılcımları)* hariç **`0`** kopuk bileşen |
| **`G7-FEET`** | Zemin teması (`feet_row = 91` Noroi, `122` Shilda) | Tüm yer kliplerinde **`0 px` sapma** (`run` uçuş kareleri maks `1–3 px`) |
| **Boyun dikişi** | Godot `1×` (`640×360`) ve `0,9×` stres çıktısında baş–gövde birleşimi | **`0` boyun boşluğu / çentiği** (çalışma zamanı çift-sprite kesimi yok, birleşik/baked kare) |

### 7.3 Gerçek Godot Video Doğrulama & Bağımsız Denetçi Kapısı (ZORUNLU)
- **Statik kareyle onay yasağı:** Tek bir PNG karesine, sprite sheet ızgarasına veya kaynak tuval önizlemesine bakıp animasyon onaylamak **kesinlikle yasaktır**.
- **Zorunlu motor kaydı:** Her yeni veya revize karakter animasyonu, gerçek Godot 4.7.2 ortamında (`docs/qa/v124/proportions/production/capture/run_capture.sh` hattıyla) aşağıdaki senaryo için kaydedilir:
  - **`1×` (`640×360`)** ve **`2×` (`1280×720`)** çözünürlüklerde,
  - **`idle → walk → run → turn`** geçişlerinin tamamını içeren gerçek zamanlı video (`.mp4`) / GIF çıktısı.
- **Kare kare inceleme ve bağımsız onay:** Çıktı kare kare incelenir (zemin tutuşu, `flip_h` merkez kararlılığı, pelerin hacmi ve S-dalgası, saç/etek/kılıç canlılığı, göz/yüz okunurluğu, `walk ↔ run` faz aktarımı) ve **üretimi yapmayan bağımsız bir görsel denetçiden açık `PASS`** alınmadan oyuna/repoya alınmaz.

---

## 8. Olaydan Çıkarılan Anti-Pattern Tablosu ("Yapma → Yap")

Aşağıdaki tablo, projede fiilen yaşanıp düzeltilen animasyon hatalarının kalıcı kurumsal hafızasıdır; bu hataların hiçbiri tekrarlanamaz:

| # | Anti-Pattern (**Yapma**) | Görülen Bozulma / Etki | Doğru Uygulama (**Yap**) | Ölçülebilir Kapı |
| --- | --- | --- | --- | --- |
| 1 | **Gözün üstüne parlak/lazer `3×3` piksel bloğu yamamak** | Karakter yüzü bozulur, karanlık gotik ifade yerine parlak yapay leke oluşur | Özgün N2/Shilda yüzünü ve koyu iris gölgesini koru; okunurluğu çevre kontrastıyla sağla | Referans kareyle piksel/ifade uyumu (`1×`, `2×`, `0,9×`) |
| 2 | **`run` klibinde `%19` pelerin hacmi büzülmesi** | Karakter koşuya geçince bir anda incelip küçülmüş gibi görünür | `idle ↔ walk ↔ run` ve döngü içi tüm karelerde pelerin/gövde kütlesini dengeli koru | Opak alan hacim sapması **`≤ ±8%`** |
| 3 | **Gövdeyi `+15` kaynak px öne fırlatmak** | Yürümeye/koşmaya başlarken ve `flip_h` dönüşünde karakter yatay ışınlanır | `idle`, `walk`, `run` boyun/gövde X merkezini aynı düşey eksene sabitle | Klipler arası CoM X sapması **`≤ ±3` mantıksal px** |
| 4 | **`run` uçuş karesini `-7 px` yukarı kaldırmak** | Gotik koşu yerine çizgi film / kanguru zıplaması hissi verir | `run` uçuş karelerini (`f3`/`f7`) yere yakın, ağırbaşlı tut; `walk`’ta uçuş koyma | `run` uçuşu **`1–3` mantıksal px** (`walk` **`0 px`**) |
| 5 | **Lokomosyon kliplerine kılıç koymak veya `attack*`/`soul_cast` karelerinde kılıcı kaybetmek** | Lokomosyonda kılıç kol/pelerinle çakışır veya saldırı karesinde silah kaybolup titreme yapar | `idle`/`walk`/`run`/`jump`/`fall`/`land`/`dash`/`push`/`hurt`/`death` kliplerini kılıçsız üret; silahlı `attack*`/`soul_cast` kliplerinde kılıç hattını ve kesiş yayını sürekli koru | Lokomosyon kılıçsız + `attack*`/`soul_cast` kesintisiz silah hattı |
| 6 | **`bake --apply` çalışırken `walk` klibini silmesi** | Diğer çalışan klipler sessizce kaybolur, oyun eksik animasyonla `run`’a düşer | Tek birleşik baker kullan; mevcut diğer klipleri koru, yalnızca hedeflenen seti atomik güncelle | Tüm beklenen kliplerin `.ctex` + `.tres` varlık testi |
| 7 | **Kapıya yürüyüşte (`scripted_walk`) koşu oynatmak** | Yavaş senaryolu giriş/geçişlerde karakter yerinde koşturuyormuş gibi sırıtarak kayar | `scripted_walk` sırasında `walk`, oyuncu kontrolünde `run` oynat ve `walk ↔ run` fazını aktar | `door_audit.gd`: `scripted_walk` → `ps.animation == &"walk"` |
| 8 | **Statik tek kareye bakıp onay vermek** | Ayak kayması, `flip_h` ışınlanması, hacim pompalanması ve `f7 → f0` kopması gözden kaçar | Gerçek Godot 4.7.2 `1×` + `2×` `idle → walk → run → turn` videosu çek ve bağımsız denetçiden `PASS` al | Kayıtlı `.mp4`/`.gif` + bağımsız görsel denetçi **`PASS`** |
| 9 | **Sabit `idle/00` kafasını hareketli kliplere yapıştırıp saçı dondurmak (`hair_chg = 0,0%`)** | Pelerin dalgalansa bile saç ve ahoge taş gibi donuk kalır, kafa yapıştırma gibi görünür | Yüz/göz/çeneyi sabit tutarken arka saç, üst ahoge ve atkıyı dikey adım salınımından `1` kare gecikmeli canlandır | Yüz-hizalı ölçüm: **`hair_chg > 0%`**, **`cloak_chg > 0%`** |
| 10 | **Silahlı kliplerde kılıcı sabit damga gibi yapıştırmak veya hareketli kliplerde tunik eteğini sert dikdörtgen bırakmak** | Silah ve kıyafet gövdeyle organik akmaz, mekanik/robotik kopya hissi verir | Lokomosyonda kılıçsız doğal kol salınımı, `attack*`/`soul_cast` kliplerinde organik bilek/kol yayı ver; ön/arka eteği diz/uyluk açılımına uydur | `10/14 fps` MP4 izlemesi + kare kare kol/silah/etek kontrolü |
| 11 | **Gövdeyi ve kafayı cetvel gibi `0°` dik tutup yalnız bacakları oynatmak (süpürge sopası / robot koşusu)** | Bacaklar çalışsa bile üst gövde cansız, hızsız ve mekanik görünür | Pelvis merkezli öne eğim (`run` `10°–16°`, `walk` `6°–10°`, `carry_run` `10°–16°`, `push` `22°–32°`), `2–4 px` dikey gövde salınımı ve `1–2 px` omuz–kalça *contrapposto* uygula | Omurga eğim açısı + `f1/f5 → f3/f7` dikey salınım + MP4 incelemesi |
| 12 | **Kafayı gövdeye katı vidalamak veya `0°` nötr `idle/00` kafasını hareketli kliplere açısız damgalamak** | Kafa vücuttan kopuk, sabit yapıştırma gibi durur; ağırlık ve ivme hissedilmez | `kalça → omurga → boyun → baş` zincirinde `1` kare gecikmeli *head drag* ve `1–4°` ileri baş/çene eğimi (*nod*: `f2/f6` dip, `f0/f4` toparlanma) uygula | Kareler arası baş Y/eğim fazı + yüz okunurluğu (`1×`, `2×`) |
| 13 | **Başka bir renkli `1×4` şeridi GFlow / `Nano Banana 3` referansı vermek** | Difüzyon modeli kaynak şeridin pozunu/kompozisyonunu uzamsal olarak klonlar | Her `1×4` şeride yalnız tek-kare kimlik çapası + kanon sayfa + nötr gri silüet poz kılavuzu (`2720×1530` `#00FF00`) ver | Referans listesinde `0` renkli çok-kareli şerit |
| 14 | **GFlow'a paralel/çoklu ajanla girmek veya `HTTP 403 / WAF` / `429`'da otomatik retry yapmak** | Hesap/oturum WAF engeline takılır veya ban riski doğar | GFlow'a yalnız tek `gemini-4-neon` ajanı `≥ 25 sn` sıralı girer (`0` otomatik retry); soğumada `image-generator` (`gemini-nano-banana-3`) en fazla `1` aktif sıralı çağrıyla yedek olur | Tek sahip, `≥ 25 sn` aralık, `0` paralel tarayıcı, `0` otomatik retry |
| 15 | **Pillow `mode="P"` ile çok kareli GIF kodlamak veya `41`-renk LUT kilidini atlamak** | RGB palet bozulur, yeşil chroma artığı (`65°..175°`), saf siyah (`#000000`) veya neon (`S > 0.70`) sızar | `41`-renkli Shilda+Noroi CIE Lab gotik LUT (`ΔE ≥ 4.2`) uygula ve GIF/MP4 önizlemelerini `ffmpeg palettegen=stats_mode=full + paletteuse=dither=none` ile kodla | `0` `#000000`, `0` neon, `0` yeşil, `≤ 41` renk, `ffmpeg` çıktısı |

---

## 9. Onay Öncesi Kısa Kontrol Listesi

Yeni veya revize bir karakter animasyonu oyuna alınmadan önce aşağıdaki 10 maddenin tamamı `PASS` olmalıdır:

- [ ] **GFlow V2/V3 üretim & ban koruması:** Python/PIL piksel boyama yok; `Nano Banana 3` (`1×4` `16:9`, `#00FF00`) yalnız tek-kare kimlik + kanon + nötr gri silüet poz kılavuzu (`2720×1530`) ile üretildi; GFlow tek `gemini-4-neon` ile sıralı (`≥ 25 sn`, `0` retry) veya WAF soğumasında `image-generator` (`gemini-nano-banana-3`) sıralı tekil çağrıyla kullanıldı; ücretli PixelLab kullanılmadı (gerekirse yalnız `0.00` kredili `pixelart_workbench`).
- [ ] **8-kare simetrik anatomi:** `walk` (`2–3 px` gövde salınımı, `0 px` uçuş) ve `run` (`3–4 px` gövde salınımı, `f3`/`f7` en fazla `1–3 px` uçuş) tam `Contact → Down → Passing → Up` × 2 yapısında; `f7 → f0` sarması pürüzsüz.
- [ ] **Omurga eğimi, baş gecikmesi/eğimi & *contrapposto*:** Pelvis merkezli öne eğim (`walk` `6°–10°`, `run` `10°–16°`, `carry_run` `10°–16°`, `push` `22°–32°`), `1` kare gecikmeli *head drag/nod* (`f2/f6` en dip/eğik, `f0/f4` toparlanma; açısız `0°` `idle/00` baş damgası yok) ve `1–2` mantıksal px omuz–kalça karşı dönüşü.
- [ ] **Zemin & pelvis/CoM kilidi:** Yer klipleri `feet_row = 91` (`y = 288`) / Shilda `122` (`0 px` kayma); `idle`/`walk`/`run` **pelvis / genel kütle merkezi (`CoM X`)** sapması `≤ ±3` mantıksal px (boynu dik kilitlemeden, pelvis merkezli eğimle).
- [ ] **Mesafeye kilitli yürüyüş:** `scripted_walk` → `walk`, oyuncu kontrolünde tek hız (`175 px/sn`) → `run`, geçişte `dist / prev_len * next_len` faz aktarımı, güncel `*_BOUNDARIES` (`0 px` ayak kayması), adım sesi yalnız `[0, 4]`.
- [ ] **Hacim, yüz, palet & silah:** Opak alan sapması `≤ ±8%`, özgün yüz/koyu iris korunmuş (lazer `3×3` yama yok), birleşik `41`-renkli Shilda+Noroi CIE Lab gotik LUT temiz (`0` `#000000`, `0` neon `HSV S > 0.70`, `0` yeşil `65°..175°`, `ΔE ≥ 4.2`), lokomosyon klipleri kılıçsız; silahlı `attack*`/`soul_cast` kliplerinde kılıç/kesiş yayı kesintisiz.
- [ ] **Kıyafet, pelerin & saç canlılığı:** Omuzdan uca `4–8` kare S-eğrisi pelerin dalgası + dinamik dış silüet, bacak açılımına uyumlu tunik eteği, yüz kilitliyken `1` kare gecikmeli arka saç/ahoge/atkı; yüz-hizalı ölçümde **`hair_chg > 0%`** ve **`cloak_chg > 0%`**.
- [ ] **Hava/iniş tutarlılığı:** `jump`/`fall` dikey kaymasız, `land` son karesi pelerini dikleştirmeden `1–2` kare gecikmeli çöküşle `idle`’a bağlanır.
- [ ] **Baker, linter & metaveri:** Tek birleşik baker başka klip silmez; `G1-ALPHA = 0`, `G5-STRAY = 0` (VFX hariç), `1×`/`0,9×` boyun boşluğu `0`; `data/meta/animations.json` ve `*_BOUNDARIES` eşit.
- [ ] **Video & bağımsız onay:** `ffmpeg palettegen=stats_mode=full + paletteuse=dither=none` ile kodlanmış gerçek zamanlı `10/14 fps` MP4 (`walk_check.mp4` / `run_check.mp4`) ve gerçek Godot 4.7.2 `1×` (`640×360`) + `2×` (`1280×720`) `idle → walk → run → turn` videosu/GIF’i kare kare incelenip bağımsız görsel denetçiden **`PASS`** alındı.
