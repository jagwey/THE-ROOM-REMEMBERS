# MÜZİK İNCELEME RAPORU (NEON MULTİMODAL DİNLEME) — THE ROOM REMEMBERS

> **İnceleme Yöntemi:** `assets/audio/music/*.ogg` altındaki **9 parçanın tamamı** doğrudan çok-kipli (multimodal) ses dinlemesiyle baştan sona dinlendi. Buna ek olarak her parça için `[son 5 sn] + [ilk 5 sn]` birleşimli 10 saniyelik döngü-dikişi (loop seam) klipleri oluşturulup ayrıca dinlendi; işitsel yargılar `ffprobe` / `ffmpeg loudnorm` (EBU R128) ve örnek-düzeyi sınır sıçrama ölçümleriyle çapraz doğrulandı.
> **Kanon & Ton Referansı:** `docs/specs/CANON_SPINE_2026.md` (17 Haziran 1927, 03:14 donmuş zaman; boşlukta asılı gotik bilinç ve ses araştırma tesisi; kayıp ses/yas teması), `docs/specs/ENEMY_LORE_ART_BIBLE.md` (9 Parçalanmış Ruh, yalnız 4 çatışma odası), `docs/specs/AUDIO_PROVENANCE.md`, `scripts/audio/music_map.gd`, `scripts/autoload/audio_manager.gd`.
> **Kapsam Kısıtı:** Bu rapor yalnız denetim ve öneri belgesidir; hiçbir oyun dosyası değiştirilmemiştir.

---

## 1. Yönetici Özeti

| Karar | Adet | Parçalar |
|---|---:|---|
| **KORU (Keep)** | **5** | `mirrors.ogg` (9/10), `experiment.ogg` (8.5/10), `title.ogg` (8/10), `decay.ogg` (8/10), `core.ogg` (8/10) |
| **DEĞİŞTİR (Replace)** | **4** | `combat.ogg` (3/10 · **P0**), `library.ogg` (4/10 · **P1**), `finale.ogg` (5/10 · **P2**), `awakening.ogg` (5.5/10 · **P1**) |
| **TAŞI (Move — Ana Bölge)** | **0** | Ana bölge takası gerekmiyor; ancak mevcut/yeni parçalar için `ROOM_ROUTES` oda istisnaları (`awakening_s_room`, `core_bloom_garden`) önerilir. |

### Temel Bulgular (Dürüst Eleştiri)
1. **En büyük sorun — `combat.ogg` ağır ton kırılması yaratıyor:** `AUDIO_PROVENANCE.md` belgesinde "gotik orkestral çatışma" diye övülse de gerçekte duyulan şey **jenerik Hollywood aksiyon fragmanı / mobil RPG boss savaşı** (devasa savaş davulları + agresif staccato yaylılar). 47 odalık oyunda yalnız 4 odada ve toplam 9 kırık ruha karşı yaşanan kısa çatışmalarda oyuncunun kulaklarını patlatan ve 1927 sanatoryum atmosferini paramparça eden bir kontrast oluşturuyor. Ayrıca dikiş noktasında belirgin ritmik kayma/bulanma duyulan tek parça.
2. **İkinci büyük sorun — `library.ogg` okuma bölgesinde yorucu ve klişe:** `AUDIO_PROVENANCE.md`'deki iyimser notun aksine, dinlendiğinde **sıkıştırılmış (LRA 1.7 LU), durmaksızın kendini tekrar eden MIDI/stok-kemancı "Halloween/korku konağı valsi"** havası veriyor. Oyunun en çok diyalog ve belge okunan kanadında (Arşivci + notlar) orta-üst frekansları sürekli doldurup okumayı yoruyor.
3. **İlk izlenim ve final zayıflığı (`awakening.ogg` & `finale.ogg`):** `title.ogg` sıcak ve gerçek bir akustik piyano hissi verirken oyuna geçildiği anda `awakening.ogg`'nin kuru/plastik VST piyano tınısına ve 2 ölçülük "RPG Maker gizemli ev" motifine düşmesi kalite hissini aşağı çekiyor. `finale.ogg` ise 1927 gotik trajedisi ve Bölüm II tekinsizliği yerine **parıltılı celesta/synth-pad'li rüyamsı JRPG epiloğu** gibi tınlıyor.
4. **Mevcut miks seviyesi (`-10` / `-11 dB`) diyalog ve adım seslerine göre yüksek:** `audio_manager.gd` içinde diyalog harf blip'leri etkin `-22.0 dB` (`-19 dB` + `-3 dB` SFX headroom), adımlar etkin `-11.0 dB` çalıyor. `-18 LUFS` master'lı yoğun müzikleri `-11 dB`'de çalmak (üstelik diyalog ducking olmadan) müziği öne fazla itiyor; tüm oyun içi parçalar **`-15.0` ile `-18.0 dB`** bandına çekilmeli.

---

## 2. Parça Bazlı Ayrıntılı Dinleme Raporu

### 2.1 `title.ogg` — Başlık Ekranı
- **Duyulan Ruh Hâli / Ton:** Derin yas, ağırbaşlı hüzün, kayıp ve özlem. Noroi'nin "Sesini kaybetmeyeceğim" motivasyonuyla duygusal olarak örtüşüyor. Korku klişesine kaçmadan melankolik bir ciddiyet kuruyor; hafif "dramatik sinema piyanosu" tarafında ama başlık ekranında alttan gelen `awakening` ortam yatağıyla birlikte 1927 soğukluğunu dengeliyor.
- **Tempo / Enerji:** Yavaş (~62–66 BPM rubato hissi), düşük-orta dinamik kabarma, sakin çözülme.
- **Enstrümantasyon:** Tek başına gerçekçi akustik kuyruklu piyano; derin oktav baslar, doğal pedal sönümü ve sıcak salon tınısı.
- **Döngü Dikişi (Seam):** `title_seam.ogg` dinlemesinde tıklama veya boşluk yok, ancak 5. saniyedeki geçişte bas akorun hafif üst üste binmesi ve küçük bir seviye düşüşü hissediliyor (`rms_end -19.1 dB → rms_start -23.8 dB`, `seam_jump 0.023`). Başlık ekranı için kabul edilebilir.
- **Ses Yüksekliği / Kırpılma:** `-18.01 LUFS`, `-3.54 dBTP`, `LRA 6.9 LU`. Kırpılma yok, doğal dinamik aralık.
- **Ucuz / 8-bit / AI-Slop Kontrolü:** Temiz. İnsansı tuşe ve doğal çekiç/pedal akustiği var; sentetiklik veya yapay eser yok.
- **Bölge Uyumu:** **8 / 10**
- **Karar:** **KORU** (`title` yuvasında; ayrıca `awakening_s_room` için kısık leitmotif olarak kullanılabilir).

### 2.2 `awakening.ogg` — Uyanış (`ODA 01–06`)
- **Duyulan Ruh Hâli / Ton:** Boş, soğuk, tedirgin ve yalnız bir atmosfer hedeflemiş; kavramsal olarak Uyanış'a yakın ama müzikal karakteri zayıf ve jenerik bir "gizemli köşk" hissi veriyor.
- **Tempo / Enerji:** Çok seyrek (~55–65 BPM ima edilen cümleler), cümleler arasında 3–4 saniyelik uzun boşluklar; çok düşük enerji.
- **Enstrümantasyon:** Solo dijital/VST piyano. `title.ogg`'deki akustik derinliğin aksine kuru, üst tuşlarda hafif plastik/metalik atak veren, dinamik katmanı dar bir ses kütüphanesi tınısı.
- **Döngü Dikişi (Seam):** Başlangıç ve bitiş neredeyse sessiz sönüm kuyruğuna denk geldiği için (`-46.3 dB → -49.7 dB`, `seam_jump 0.0028`) tıklama veya sıçrama **yok**. Ancak parça içinde aynı kısa minör/kromatik 2 ölçülük motifin tekrar etmesi 1 dakika sonra kendini fazlasıyla belli ediyor.
- **Ses Yüksekliği / Kırpılma:** `-18.21 LUFS`, `-2.23 dBTP`, `LRA 9.4 LU`. Dijital kırpılma yok; fakat yüksek `LRA` (uzun sessizlik + ani sert piyano vuruşları) yüzünden sessiz anlardan sonra notalar beklenmedik biçimde fırlayıp diyalog blip'lerini bastırabiliyor.
- **Ucuz / 8-bit / AI-Slop Kontrolü:** 8-bit veya AI-slop değil, fakat **ucuz stok MIDI/VST piyano** tınısı belirgin. Oyunun ilk 15–20 dakikasını taşıyan açılış bölgesi için `title.ogg`'den sonra bariz bir kalite düşüşü yaratıyor.
- **Bölge Uyumu:** **5.5 / 10**
- **Karar:** **DEĞİŞTİR (P1 — Yüksek Öncelik)**. Geçici yer tutucu olarak bozuk değil ama çıkış kalitesinde açılış atmosferi taşımıyor.

### 2.3 `decay.ogg` — Çürüme Bahçesi (`decay_*`)
- **Duyulan Ruh Hâli / Ton:** Nemli, ağır, yaslı ve yosun tutmuş bir keder. Sera, Sarnıç ve Kemik Mahzeni'nin rutubetli taş ve solmuş anı dokusuna çok yakışıyor.
- **Tempo / Enerji:** Vuruşsuz/yüzen çok yavaş armonik akış (~45–50 BPM hissi), düşük-orta sürekli enerji.
- **Enstrümantasyon:** Yavaş legato yaylı topluluğu (derin çello/kontrbas tabanı üstünde yükselen hüzünlü viyola ve keman kabarmaları). Orta bölümdeki tiz keman yükselişinde hafif örneklenmiş-pad parlaklığı hissedilse de bas ve orta gövde tok ve karanlık.
- **Döngü Dikişi (Seam):** Çok temiz (`seam_jump 0.0040`, `rms_end -21.7 dB → rms_start -22.7 dB`). Tıklama, boşluk veya ritmik kopukluk yok; geçiş neredeyse görünmez.
- **Ses Yüksekliği / Kırpılma:** `-18.06 LUFS`, `-4.26 dBTP`, `LRA 4.7 LU`. Dengeli, temiz, kırpılma yok.
- **Ucuz / 8-bit / AI-Slop Kontrolü:** Çok düşük. Ucuzluk veya AI bozulması yok; ortam damlama/rüzgâr sesleriyle çakışmıyor.
- **Bölge Uyumu:** **8 / 10**
- **Karar:** **KORU** (`decay` bölgesi; ayrıca `core_bloom_garden` için oda istisnası olarak önerilir).

### 2.4 `library.ogg` — Hafıza Kütüphanesi (`library_*`)
- **Duyulan Ruh Hâli / Ton:** Ağırbaşlı 1927 arşiv sessizliği yerine **melodramatik "korkunç şato / Halloween valsi"** havası veriyor. Sürekli işleyen aceleci arpejler dingin okuma ve araştırma duygusunu bozuyor.
- **Tempo / Enerji:** Orta (~95–105 BPM, 3/4 veya 6/8 salınımlı), aralıksız yoğun hareket; nefes alma payı yok.
- **Enstrümantasyon:** Mekanik/kuantize tınlayan parlak piyano arpejleri + sentetik, sert vibratolu solo keman/yaylı melodisi. Üst-orta frekanslar (500 Hz – 3 kHz) sürekli dolu.
- **Döngü Dikişi (Seam):** Teknik olarak pürüzsüz (`seam_jump 0.0081`, `rms_end -20.5 dB → rms_start -19.0 dB`), tıklama/boşluk yok — ama bunun başlıca sebebi parçanın zaten 36 saniye boyunca aynı 6 saniyelik döngüyü tekrar etmesi.
- **Ses Yüksekliği / Kırpılma:** `-17.99 LUFS`, `-4.27 dBTP`, `LRA 1.7 LU`. Kırpılma yok, fakat aşırı düz ve sıkışık dinamik (`1.7 LU`) uzun kütüphane keşfinde kulak yorgunluğu üretiyor.
- **Ucuz / 8-bit / AI-Slop Kontrolü:** **Yüksek stok-MIDI / telifsiz Halloween fon müziği hissi.** Solo keman örneği yapay/plastik tınlıyor; oyunun kanonik ciddiyetiyle (`CANON_SPINE_2026.md`) bağdaşmıyor.
- **Bölge Uyumu:** **4 / 10**
- **Karar:** **DEĞİŞTİR (P1 — Yüksek Öncelik)**. Kütüphane, diyalog/belge yoğunluğu nedeniyle nefes alan, tozlu, oda müziği (chamber) inceliğinde bir parça gerektirir.

### 2.5 `experiment.ogg` — Deney Bölgesi (`experiment_*`)
- **Duyulan Ruh Hâli / Ton:** Baskıcı, klinik, yeraltı/mahzen soğukluğunda saf psikolojik tedirginlik. 1927 karantina hücreleri, gözlem camı ve otomatik terminal şeritleriyle son derece tutarlı; ucuz bilimkurgu synth klişelerine düşmüyor.
- **Tempo / Enerji:** Vuruşsuz, ağır sürüklenen alt-bas drone; düşük-orta ama yoğun psikolojik basınç.
- **Enstrümantasyon:** Derin sub-bas ve karanlık ortam drone'u, boşlukta yankılanan soğuk metalik rezonanslar (saf ses tasarımı yatağı; melodi yok).
- **Döngü Dikişi (Seam):** Çok pürüzsüz (`seam_jump 0.0091`, `rms_end -15.4 dB → rms_start -16.8 dB`). Tıklama/boşluk yok; yalnız stüdyo kulaklığında çok hafif bir tını kayması seçilebilir, oyunda görünmez.
- **Ses Yüksekliği / Kırpılma:** `-18.01 LUFS`, `-4.41 dBTP`, `LRA 2.5 LU`. Kırpılma yok; ancak düşük frekans enerjisi yoğun (`rms_end -15.4 dB`), bu yüzden telefon hoparlöründe boğulma yapmaması ve adım/diyalog seslerini örtmemesi için düşük `volume_db` (`-16.5 dB`) ile çalınmalı.
- **Ucuz / 8-bit / AI-Slop Kontrolü:** Yok. Olgun, sinematik dark-ambient kalitesi (*Silent Hill* / *Signalis* çizgisine yakın).
- **Bölge Uyumu:** **8.5 / 10**
- **Karar:** **KORU** (`experiment` bölgesi).

### 2.6 `mirrors.ogg` — Ayna Galerisi (`mirrors_*`)
- **Duyulan Ruh Hâli / Ton:** Buz gibi, kristalize, tekinsiz, yansımalı ve hipnotik. Aynada yansıması olmayan Shilda'nın ve 03:14 kırılmasının soğuk cam dokusunu doğrudan duyuruyor.
- **Tempo / Enerji:** Vuruşsuz, yavaş dalgalanan armonik süzülme; düşük enerji ama yüksek ürperti.
- **Enstrümantasyon:** Gerçek akustik yayla çalınmış cam / aquaphone (waterphone) tınıları ve karanlık alt rezonanslar.
- **Döngü Dikişi (Seam):** Temiz ve organik (`seam_jump 0.0124`, `rms_end -21.8 dB → rms_start -23.0 dB`). Tıklama veya boşluk yok; doğuşkanlar birinden diğerine eriyerek geçiyor.
- **Ses Yüksekliği / Kırpılma:** `-18.01 LUFS`, `-5.24 dBTP`, `LRA 2.4 LU`. Kırpılma yok. **Dikkat:** Cam doğuşkanları 1.5–4 kHz bandında dar tepeler üretebilir; ayna bulmacalarında 10+ dakika dinlenirken tiz yorgunluğu yapmaması için `-17.0 dB` civarında tutulmalı.
- **Ucuz / 8-bit / AI-Slop Kontrolü:** Sıfır. Paket içindeki en özgün, en organik ve en akılda kalıcı ses kimliği.
- **Bölge Uyumu:** **9 / 10**
- **Karar:** **KORU** (`mirrors` bölgesi).

### 2.7 `core.ogg` — Çekirdek (`core_*`, `core`)
- **Duyulan Ruh Hâli / Ton:** Ağır, tehditkâr, ritüelvari bir kalp atışı ve yaklaşan kaçınılmazlık hissi. Donmuş 03:14 çekirdek döngüsünün fiziksel ağırlığını taşıyor.
- **Tempo / Enerji:** Yavaş-orta (~66–72 BPM nabız), ağır ve kararlı orta-yüksek gerilim.
- **Enstrümantasyon:** Örneklenmiş derin kontrbas/çello vuruşları, boğuk orkestral bas davul/timpani nabzı ve koyu yaylı pedal tonu. Canlı orkestra değil ama ciddi, oturaklı bir sinematik örnek kütüphanesi tınısı.
- **Döngü Dikişi (Seam):** `core_seam.ogg` dinlemesinde nabız ritmi oturuyor; tıklama, boşluk veya belirgin çift vuruş (flam) **yok** (`seam_jump 0.0066`). Sadece bitişteki küçük yükselişin başlangıçtaki biraz daha sakin ölçüye (`-18.1 dB → -21.1 dB`) inmesi dikkatli dinlemede hissediliyor; oyunda rahatsız edici değil.
- **Ses Yüksekliği / Kırpılma:** `-18.02 LUFS`, `-5.80 dBTP`, `LRA 1.6 LU`. Geniş tavan payı, kırpılma yok. Sürekli yoğun bas basıncı nedeniyle `core_memory_vault` gibi metinli odalarda `-16.0 dB` bandında kalmalı.
- **Ucuz / 8-bit / AI-Slop Kontrolü:** Düşük. Hafif "sinematik gerilim kütüphanesi" aşinalığı var ama ucuz veya yapay değil.
- **Bölge Uyumu:** **8 / 10** (`core_bloom_garden` hariç — o oda için `decay` istisnası gerekir).
- **Karar:** **KORU** (`core` bölgesi).

### 2.8 `combat.ogg` — Dinamik Çatışma
- **Duyulan Ruh Hâli / Ton:** **Hollywood aksiyon filmi fragmanı / epik fantezi boss savaşı.** Kahramanca/agresif adrenalin pompalıyor; 1927'de kapalı kalmış çaresiz, kırık denek ruhlarıyla yüzleşmenin klostrofobik gotik trajedisiyle **taban tabana zıt**.
- **Tempo / Enerji:** Hızlı (~125–135 BPM kesintisiz 16'lık ostinato), aşırı yüksek enerji ve agresif vurmalı geçici tepeler (transients).
- **Enstrümantasyon:** Dev hibrit fragman perküsyonları (taiko/savaş davulları, metalik vurmalar), sert kesik staccato yaylılar, sinematik bas vuruşları.
- **Döngü Dikişi (Seam):** **Paketin en zayıf dikişi.** `combat_seam.ogg` dinlemesinde 5. saniyede bariz bir ritmik sıfırlanma ve 2 saniyelik crossfade sırasında vurmalıların hafif çiftlenme/bulanması duyuluyor (`seam_jump 0.0259` — en yüksek değer).
- **Ses Yüksekliği / Kırpılma:** `-17.92 LUFS`, `-2.93 dBTP`, `LRA 2.2 LU`. Dijital kırpılma yok, **fakat** aşırı yoğun vurmalı ve orta-frekans enerjisi nedeniyle keşif parçalarından **algısal olarak 4–6 dB daha gürültülü** duyuluyor. Kılıç vuruşu, Bekçi telegraph uyarısı ve hasar SFX'lerini kolayca bastırıyor.
- **Ucuz / 8-bit / AI-Slop Kontrolü:** 8-bit değil ama **jenerik telifsiz "Epic Action Trailer" stok müziği** kokuyor. Oyunun tüm sanat yönetimini bir anda ucuzlaştırıyor.
- **Bölge Uyumu:** **3 / 10**
- **Karar:** **DEĞİŞTİR (P0 — Kritik Öncelik)** + aşağıdaki §3 mimari kararıyla **yoğunluk katmanına (intensity layer)** dönüştürülmesi önerilir.

### 2.9 `finale.ogg` — Bölüm I Sonu (`BÖLÜM I SONU`)
- **Duyulan Ruh Hâli / Ton:** Rüyamsı, parıltılı, hafif masalsı/umutlu "fantastik oyun kapanışı / güvenli kayıt odası". Oysa `CANON_SPINE_2026.md` finali acı bir ihanet keşfi ("bırakmadım, izledim"), Shilda'nın bedensel uyanışı ("Ellerim..."), göğüsteki Çekirdek kıymığı bedeli ve Bölüm II tekinsizliği taşır. Parça bu ağırlığa göre fazla "yumuşak, peri masalı ve new-age" kalıyor.
- **Tempo / Enerji:** Yavaş-orta (~75–85 BPM hızlı üst arpej kıpırtısı + yavaş pad), düşük-orta enerji.
- **Enstrümantasyon:** Yoğun shimmer reverb'lü dijital piyano / celesta benzeri parlak üst arpejler, geniş sentetik yaylı pad ve havadar tiz keman çizgisi. Organik oda müziğinden çok elektronik ambient-pad tınısında.
- **Döngü Dikişi (Seam):** Kabul edilebilir (`seam_jump 0.0068`, `rms_end -23.7 dB → rms_start -22.8 dB`). Tıklama veya boşluk yok; crossfade boyunca pad akorları yumuşakça birbirine karışıyor.
- **Ses Yüksekliği / Kırpılma:** `-18.05 LUFS`, `-6.57 dBTP`, `LRA 2.9 LU`. Temiz, bol tavan payı, kırpılma yok.
- **Ucuz / 8-bit / AI-Slop Kontrolü:** Kırık/çirkin değil ama **jenerik "huzurlu fantastik ambient" stok tınısı** taşıyor; 1927 taş mahzen ve akustik piyano/çello dilinden kopuk.
- **Bölge Uyumu:** **5 / 10**
- **Karar:** **DEĞİŞTİR (P2 — Orta-Yüksek Öncelik)**. Ham, çıplak akustik çello + sade koyu piyano ile gerçek gotik ağıt + çözülmeyen hafif tekinsiz kapanış tonu kurulmalı.

---

## 3. Mimari Karar: Çatışma İçin Ayrı Parça mı, Yoğunluk Katmanı (Intensity Layer) mı?

**Kesin Öneri: Ayrı bir tam savaş parçası YERİNE, aktif bölge müziğinin üstüne binen enstrümantal bir "Gerilim / Yoğunluk Katmanı" (`combat_layer.ogg`) kullanılmalı.**

### Gerekçeler
1. **Oyunun gerçek çatışma haritası:** `ENEMY_LORE_ART_BIBLE.md` kilidine göre tüm oyunda yalnız **4 oda** (`library_hall`, `library_upper_stacks`, `experiment_quarantine`, `experiment_observation`) ve toplam **9 Parçalanmış Ruh** var. Çatışmalar 10–40 saniyelik kısa, klostrofobik karşılaşmalar.
2. **Ton kırılması ve "pinpon" sorunu:** Kütüphane ya da Deney Bölgesi'nde dolaşırken bir Sürünen saldırınca tamamen farklı tonda/tempoda yeni bir orkestra parçasına geçmek (`1.5 sn` fade-in → `6 sn` dövüş → `4.0 sn` bekleme → `1.5 sn` fade-out) oyunun psikolojik gerilimini kırıyor ve ucuz bir "savaş başladı" anahtarı hissi veriyor.
3. **Teknik uygulanabilirlik (sıfır armoni çatışması):**
   - Çatışma yalnız **`library`** ve **`experiment`** bölgelerinde yaşanıyor.
   - `experiment.ogg` vuruşsuz bir drone; yeni `library.ogg` de (aşağıdaki brief'e göre) çok seyrek, dar armonili (Re minör / D pedal merkezli) bir oda müziği olacak.
   - Üst katman (`combat_layer.ogg`) **melodisiz / perdesiz veya tek-nota pedal (D) tabanlı** tasarlanırsa (kuru el/çerçeve davulu nabzı + köprüye yakın sürtünen *sul ponticello* çello/metal gerilimi + düşük nabız), **her iki bölgenin de üstüne armoni çatışması olmadan** oturur!
4. **Kod maliyeti çok düşük:** `audio_manager.gd` içinde `_curse_player` zaten paralel katman olarak çalışıyor. Aynı desenle `Music` bus'ında tek bir `_combat_layer_player` açılır:
   - Çatışma başladığında: aktif bölge müziği `0.8 sn` içinde `-4.0 dB` kısılır (duck), `_combat_layer_player` `-80 dB → -15.5 dB` yükselir.
   - Çatışma bitip `COMBAT_HOLD_SEC` (`3.0–3.5 sn`) dolduğunda: katman `2.5 sn` içinde `-80 dB`'ye sönümlenir, bölge müziği normal seviyesine döner.
5. **Kod değiştirilmeden geçici çözüm gerekirse:** Mevcut tek-kanal `_play_music_file("combat")` yapısı korunacaksa bile `combat.ogg` mutlaka **klostrofobik gotik oda-gerilimi** parçasıyla değiştirilmeli (aşağıda hem **Katman Brief'i [Önerilen]** hem **Tek Başına Parça Alternatifi** verilmiştir).

---

## 4. Önerilen Nihai Eşleme, Ses Seviyeleri ve Geçiş Süreleri

### 4.1 Seviye Kalibrasyonu Mantığı (`audio_manager.gd` Referanslı)
- Tüm `.ogg` dosyaları `-18.0 LUFS` (TP ≤ `-2.0 dBTP`) standardında kalmalı.
- Oyun içi diyalog yazım blip'leri etkin **`-22.0 dB`**, ayak sesleri etkin **`-11.0 dB`**, kılıç/darbe SFX'leri `-3.0 dB` headroom altında çalıyor.
- Bu nedenle mevcut `-10 / -11 dB` müzik seviyeleri **4–6 dB fazla yüksek**. Aşağıdaki öneriler müziği net duyulur ama diyalog, blip ve düşman telegraph SFX'lerinin *altında* tutar.
- **Ek miks önerisi:** `DialogueManager.is_open` açıkken `Music` oynatıcısına yumuşak **`-3.5 dB` diyalog ducking** (`0.35 sn` iniş / `0.8 sn` dönüş) eklenmesi, özellikle `library` ve `core_memory_vault` okuma deneyimini belirgin biçimde iyileştirir.

### 4.2 Bölge / Oda Türü → Parça Eşleme Tablosu (`music_map.gd` İçin)

| Bölge / Oda Türü / Durum | `music_map.gd` Yolu | Parça Dosyası | Durum | Önerilen `volume_db` | Çapraz Geçiş (`crossfade`) | Not |
|---|---|---|---|---:|---:|---|
| Başlık Ekranı | `CUES["title"]` | `title.ogg` | KORU | **`-13.5 dB`** | `1.8 sn` | Başlıkta oyun SFX'i yok; biraz daha dolgun durabilir. |
| Uyanış (`awakening_*`) | `REGION_ROUTES["awakening"]` | `awakening.ogg` | **YENİ ÜRET** | **`-16.0 dB`** | `2.5 sn` | Title → Oyun geçişinde yumuşak `2.5 sn` sönümleme. |
| S.'nin Odası (`awakening_s_room`) | `ROOM_ROUTES["awakening_s_room"]` | `title.ogg` | KORU (İstisna) | **`-17.5 dB`** | `2.5 sn` | Başlıktaki yas temasını Shilda'nın insan odasına bağlayan duygusal leitmotif. |
| Çürüme Bahçesi (`decay_*`) | `REGION_ROUTES["decay"]` | `decay.ogg` | KORU | **`-15.5 dB`** | `2.5 sn` | Ambience damlama/rüzgâr katmanıyla rahat nefes alır. |
| Hafıza Kütüphanesi (`library_*`) | `REGION_ROUTES["library"]` | `library.ogg` | **YENİ ÜRET** | **`-16.5 dB`** | `2.5 sn` | En yoğun okuma/diyalog bölgesi; geri planda kalmalı. |
| Deney Bölgesi (`experiment_*`) | `REGION_ROUTES["experiment"]` | `experiment.ogg` | KORU | **`-16.5 dB`** | `2.2 sn` | Yoğun alt-bas drone'un SFX'i boğmaması için kısılmış seviye. |
| Ayna Galerisi (`mirrors_*`) | `REGION_ROUTES["mirrors"]` | `mirrors.ogg` | KORU | **`-17.0 dB`** | `2.5 sn` | Yaylı-cam tiz doğuşkanlarının uzun sürede kulak yormaması için mütevazı seviye. |
| Çekirdek (`core_*`, `core`) | `REGION_ROUTES["core"]` | `core.ogg` | KORU | **`-16.0 dB`** | `2.2 sn` | Sürekli düşük frekans nabzı; diyalogların altında oturmalı. |
| Çiçek Bahçesi (`core_bloom_garden`) | `ROOM_ROUTES["core_bloom_garden"]` | `decay.ogg` | KORU (İstisna) | **`-16.5 dB`** | `3.0 sn` | Çekirdek içindeki tek sıcak/hüzünlü nefes alma odası; ağır nabız yerine solgun yaylılar. |
| Çatışma (4 ruh odası) — **Önerilen** | Paralel Katman (`_combat_layer`) | `combat_layer.ogg` | **YENİ ÜRET** | **`-15.5 dB`** (bölgeye `-4 dB` duck) | Giriş `0.8 sn` / Çıkış `2.5 sn` | `COMBAT_HOLD_SEC = 3.0 sn`; bölge kimliği korunur. |
| Çatışma — *Yedek (Tek Kanal)* | `CUES["combat"]` | `combat.ogg` | **YENİ ÜRET** | **`-15.0 dB`** | Giriş `0.9 sn` / Çıkış `2.2 sn` | Yalnız paralel katman kodlanmazsa kullanılır. |
| Bölüm I Sonu (`BÖLÜM I SONU`) | `CUES["finale"]` | `finale.ogg` | **YENİ ÜRET** | **`-13.5 dB`** | `3.0 sn` | `ending_good` stinger'ından sonra ağırbaşlı, net kapanış. |

> **Önemli Geçiş Kuralı:** `audio_manager.gd`'de sabit `XFADE_SEC := 1.5` yerine en azından iki profil ayrımı önerilir: **keşif geçişleri `2.2–2.5 sn`** (yumuşak, fark edilmeyen oda/bölge akışı) ve **çatışma girişi `0.8–0.9 sn`** (tepkisel ama kulak tırmalamayan hız).

---

## 5. Yeniden Üretim (REPLACE) Brief'leri — Google Flow / Benzeri Müzik Üreticileri İçin

Tüm yeni üretimler için ortak mastering kapısı:
- **Hedef format:** `44100 Hz`, stereo Ogg Vorbis (`-q:a 4`), vokal/koro/konuşma **KESİNLİKLE YOK**.
- **Hedef ses yüksekliği:** `-18.0 LUFS`, True Peak `≤ -2.0 dBTP`, `LRA 3.0–6.0 LU` (ne aşırı sıkışık duvar ne de ani fırlayan pik).
- **Döngüleme:** Üretilen 45–60 sn'lik parçadan temiz bir döngü kesilip (müzikal ölçü/nabız hizalı) `2.0–3.0 sn` equal-power crossfade ile eksiz döngüye alınmalı.

---

### Brief 1 (P0 — Kritik · Önerilen Yol): `combat_layer.ogg` — Çatışma Yoğunluk Katmanı
- **Stil:** Dark Gothic chamber tension percussion & bowed-string texture, minimalist psychological horror underscore (kesinlikle Hollywood aksiyon fragmanı, EDM veya metal değil).
- **Enstrümanlar:** Boğuk deri çerçeve davulu (frame drum / muted bodhrán) kalp atışı nabzı, köprüye yakın sürtünen *sul ponticello* solo çello ve kontrbas tremolo, çok kısık soğuk yaylı-metal/sürtünme tınısı. **Melodi yok, bakır nefesli (brass) yok, dev taiko/savaş davulu yok.**
- **BPM:** `96 BPM` (net ama telaşsız, klostrofobik nabız; 8 veya 16 ölçülük döngü).
- **Ton / Ruh Hâli:** `D` pedal / atonal-uyumlu nötr karanlık gerilim (hem `experiment.ogg` drone'u hem yeni `library.ogg` Re minör yatağı üstüne armonik çakışma yapmadan binecek biçimde).
- **Süre:** `30–40 sn` (üretim: 45 sn, eksiz döngü: ~30 sn veya 20 sn = 8/12 ölçü @ 96 BPM).
- **Döngü / Vokal:** Eksiz döngülenebilir (`loopable`), **sıfır vokal / sıfır koro**.
- **Google Flow Prompt (Kopyala-Yapıştır):**
  > `Minimalist dark Gothic psychological horror tension underscore layer, 1920s frozen stone sanatorium atmosphere. Steady claustrophobic 96 BPM muted low frame-drum heartbeat pulse, dry sul ponticello bowed cello and contrabass tremolo drones centered on a single low D pedal, subtle cold bowed metal friction. No melody, no heroic brass, no epic trailer war drums, no rock or EDM, no vocals or choir. Restraint, dread, acoustic chamber realism, seamless loopable rhythm, 45 seconds.`

*(Eğer paralel katman yerine tek-kanal `combat.ogg` kullanılacaksa ek not: aynı prompt'a `"add a sparse, anxious low cello ostinato in D Phrygian/minor with stark dissonant pauses"` eklenip `"No melody"` çıkarılır; yine de savaş davulu ve epik brass kesinlikle yasak kalır.)*

---

### Brief 2 (P1 — Yüksek): `library.ogg` — Hafıza Kütüphanesi
- **Stil:** Intimate 1920s dark Gothic chamber minimalism, hushed archival melancholy (tozlu kütüphane rafları, eski kâğıt, donmuş saatler; "Halloween valsi" veya gotik melodram klişesi kesinlikle yok).
- **Enstrümanlar:** Keçeli/yumuşak (felt) koyu akustik piyano ile çok seyrek ve ağır arpejler/akorlar, sıcak ve kırılgan solo çello (kısa nefes alan cümleler, uzun duraklar), arka planda neredeyse duyulmayan eski mekanik saat tik-tak'ı hissi veren yumuşak ahşap/pizzicato dokunuşu (isteğe bağlı, çok geride).
- **BPM:** `58 BPM` (yavaş, düşünceli, okuma ritmine saygılı).
- **Ton / Ruh Hâli:** `D minor` (Re minör) — tozlu, nostaljik, sessiz bir keder ve hafif tekinsiz merak; diyalog ve belge okurken arka planda eriyen geniş boşluklu (airy) düzenleme.
- **Süre:** `45–55 sn` (uzun tekrar süresi; 6 saniyelik bayat döngü hissini tamamen önlemek için).
- **Döngü / Vokal:** Eksiz döngülenebilir (`loopable`), **sıfır vokal / sıfır koro**.
- **Google Flow Prompt (Kopyala-Yapıştır):**
  > `Hushed, intimate 1920s Gothic chamber music for an abandoned memory archive library. Soft muted felt piano playing very sparse slow minor chords with generous breathing silence, paired with a warm, fragile solo acoustic cello playing understated melancholic long notes. 58 BPM, D minor. Dusty, contemplative, scholarly sorrow, subtle antique stillness, no spooky Halloween waltz tropes, no fast arpeggios, no synthetic violin, no percussion, no vocals or choir. Organic close-mic acoustic realism, seamless loopable structure, 50 seconds.`

---

### Brief 3 (P1 — Yüksek): `awakening.ogg` — Uyanış
- **Stil:** Stark Gothic ambient chamber minimalism — `title.ogg`'deki gerçek akustik piyano kalitesini koruyan ama daha soğuk, boşlukta asılı ve tekinsiz bir açılış atmosferi.
- **Enstrümanlar:** Derin oda yankılı, gerçekçi koyu akustik kuyruklu veya yaşlı duvar piyanosu (kuru/ucuz VST hissi kesinlikle yok) + alt katmanda çok hafif, nefes gibi yükselen koyu kontrbas/çello armonik yatağı (piyanonun sessiz aralıklarını doldurup `LRA` sıçramalarını yumuşatmak için).
- **BPM:** `52 BPM` (çok yavaş, serbest/rubato ama tutarlı nefes akışı).
- **Ton / Ruh Hâli:** `C# minor` veya `D minor` (doğal/dorian karanlık renkler) — soğuk taş duvarlar, saat 03:14'te donmuş sessizlik, amnezik kırılganlık ve sessiz gizem.
- **Süre:** `45–50 sn` (tekrarın fark edilmemesi için en az 3 ayrı cümlelik gelişim).
- **Döngü / Vokal:** Eksiz döngülenebilir (`loopable`), **sıfır vokal / sıfır koro**.
- **Google Flow Prompt (Kopyala-Yapıştır):**
  > `Stark, cold 1920s Gothic minimalist ambient chamber music for waking up in a frozen stone facility at 03:14 AM. Expressive real acoustic dark upright piano with natural wood resonance and long cavern decay playing sparse, fragile phrases, supported underneath by a very quiet, warm low contrabass and cello harmonic bed so silences never feel empty. 52 BPM, D minor. Haunting, lonely, restrained, melancholic mystery, no cliché horror riffs, no brittle MIDI piano, no synth pads, no drums, no vocals or choir. Seamless loopable, 48 seconds.`

---

### Brief 4 (P2 — Orta-Yüksek): `finale.ogg` — Bölüm I Sonu (`BÖLÜM I SONU`)
- **Stil:** Raw acoustic Gothic chamber elegy — acı-tatlı katarsis, kaybın bedeli ve ufukta çözülmeden kalan soğuk Bölüm II gizemi (parıltılı celesta, new-age shimmer pad veya masalsı JRPG kapanışı kesinlikle yok).
- **Enstrümanlar:** Yorgun ama derin akustik piyano + ön planda duygusal, nefesli solo çello (keman tizliğine kaçmadan gövdeli bariton/tenor acısı) + arka planda çok sade, koyu yaylı dörtlüsü (viyola/kontrbas).
- **BPM:** `56 BPM` (ağırbaşlı, nefes alan, zamansız kapanış).
- **Ton / Ruh Hâli:** `A minor` veya `D minor` — hüzünlü ama onurlu bir çözülme; tam majör "mutlu son"a asla dönmeyen, son akorlarda hafif askıda kalan (sus2 / minor add9) buruk bir "henüz bitmedi" hissi.
- **Süre:** `45–60 sn` (final kartında oyuncu metni okurken döngü acele etmemeli).
- **Döngü / Vokal:** Eksiz döngülenebilir (`loopable`), **sıfır vokal / sıfır koro**.
- **Google Flow Prompt (Kopyala-Yapıştır):**
  > `Raw, deeply moving 1920s Gothic acoustic chamber elegy for a bittersweet tragic chapter ending. Intimate dark acoustic grand piano and an aching, expressive solo cello leading a restrained, mournful melody, supported by subtle low dark chamber strings (viola and contrabass). 56 BPM, A minor. Dignified grief, quiet emotional catharsis tinged with cold unresolved tension and lingering mystery, never turning major-key sentimental. No sparkling celesta, no dreamy synth pads, no shimmer reverb, no fantasy fairy-tale sound, no percussion, no vocals or choir. Natural acoustic hall warmth, seamless loopable, 55 seconds.`

---

## 6. Flow Music aday dinlemesi (v1.21.1)

Google Flow Music (Lyria) ile Bölüm 5 brief'leri doğrultusunda üretilen 8 aday (`assets/audio/music/_candidates/{library,awakening,finale,combat_layer}_{a,b}.wav`, 48 kHz stereo, ~60 sn, gömülü MJPEG kapaklı) **multimodal olarak baştan sona bizzat dinlendi**; ek olarak `experiment.ogg` ile `combat_layer_a` ve `library_a` ile `combat_layer_a` bindirme (layering) test miksleri üretilip kulakla doğrulandı.

**Kırmızı çizgi kontrolü (tüm 8 aday):** Hiçbir adayda vokal/koro, Halloween valsi klişesi, epik Hollywood trailer/savaş davulu veya majör-sentimental masalsı kapanış tespit edilmedi. Seçim kararları tamamen brief sadakati, enstrümantasyon gerçekçiliği, oyun içi diyalog/katman işlevi ve atmosfer tutarlılığı üzerinden verildi.

### 6.1 Aday Puan ve Seçim Özeti

| Hedef Parça | Aday | Süre (ham) | Puan | Karar | Ölçülen Ton / Tempo | Önerilen & Uygulanan Döngü Penceresi (ölçü hizalı) |
|---|---|---:|---:|---|---|---|
| `library.ogg` | `library_a.wav` | 59.35 s | **8.5 / 10** | **SEÇİLDİ** | D#m / Eb minör (F# %19, A# %13.5, D# %11.6) · ~56 BPM | `3.500 s – 50.600 s` (**47.100 s**, 11 ölçü) |
| `library.ogg` | `library_b.wav` | 68.22 s | 6.5 / 10 | Reddedildi | Klasik romantik minör · orta-canlı akış | — (diyalog/okuma için fazla yoğun ve parlak) |
| `awakening.ogg` | `awakening_a.wav` | 61.47 s | **8.0 / 10** | **SEÇİLDİ** | E minör (E %29.6, G %13.2, B %11.5) · ~64 BPM rubato | `4.400 s – 49.200 s` (**44.800 s**, 12 ölçü) |
| `awakening.ogg` | `awakening_b.wav` | 61.51 s | 6.0 / 10 | Reddedildi | Lirik romantik oda müziği · sıcak solo çello | — (soğuk 03:14 amnezik açılış yerine sıcak ağıt) |
| `finale.ogg` | `finale_a.wav` | 63.35 s | **8.5 / 10** | **SEÇİLDİ** | F minör / C minör (C %18.5, F %17.2, A# %13.2) · ~49 BPM rubato | `6.000 s – 55.140 s` (**49.140 s**, 10 ölçü) |
| `finale.ogg` | `finale_b.wav` | 61.79 s | 6.8 / 10 | Reddedildi | Sinematik-romantik yaylı kabarma | — (fazla dolgun/sentimental kapanış eğilimi) |
| `combat_layer.ogg` | `combat_layer_a.wav` | 60.94 s | **8.5 / 10** | **SEÇİLDİ** | Tek bas E pedalı (E %32.5, D# %11.8) · ~77 BPM nabız | `15.640 s – 53.128 s` (**37.488 s**, 12 ölçü) |
| `combat_layer.ogg` | `combat_layer_b.wav` | 62.78 s | 5.5 / 10 | Reddedildi | Minör solo çello melodili ritmik katman | — (Brief 1 "melodi yok" kuralını ihlal eder) |

### 6.2 Parça Bazlı Multimodal Dinleme Notları

1. **`library.ogg` — Seçilen: `library_a.wav` (8.5/10)**
   - **`a` gerekçesi:** Yakın mikrofonlu, doğal pedal ve keçe gürültüsü duyulan yumuşak akustik (felt) piyano ile geniş nefes boşluklu seyrek akorlar açılıyor (`0–17 s`); `~17.5 s` civarında sıcak, kırılgan ve organik yay sürtünmeli solo akustik çello devreye giriyor. Sentetik keman, Halloween klişesi, perküsyon ve vokal yok. Okuma ve diyalog ekranında metnin önüne geçmeden "1920'ler tozlu hafıza arşivi" atmosferini tam kuruyor. Küçük not: brief `D minor` isterken model yarım ton yukarıda (`D#m / Eb minor`) üretmiş; oda geçişi ayrı olduğu için tek başına kusursuz, yalnızca `combat_layer` bindirmesinde aşağıdaki armoni notu geçerli.
   - **`b` neden reddedildi (6.5/10):** Temiz akustik kayıt olsa da piyano daha parlak ve sürekli hareketli eşlik çalıyor (`0–32 s` arası neredeyse hiç sessiz nefes yok); `32–64 s` arası çello melodisi dramatik biçimde ön plana kabarıyor. Kütüphane okuma sakinliğini bozar.
   - **Döngü noktası:** `3.500 s – 50.600 s` (`47.100 s`, 11 ölçü @ ~56 BPM, `+2.5 s` kuyruk `50.600–53.100 s`). Hem `0–17 s` arasındaki hushed solo piyano açılışını koruyor hem `54–56 s` bitiş sönümlemesine hiç değmiyor.

2. **`awakening.ogg` — Seçilen: `awakening_a.wav` (8.0/10)**
   - **`a` gerekçesi:** Derin taş oda yankılı koyu akustik piyano bas akorları, karanlık ve ağır solo çello + `~30 s` sonrası giren derin kontrbas/piyano uğultusuyla soğuk, tekinsiz, donmuş 03:14 sanatoryum hissini çok güçlü veriyor. Eski sürümdeki kuru/kırılgan MIDI piyano hissini tamamen ortadan kaldırıyor; davul, synth pad ve vokal yok. Küçük not: çello yer yer "çok kısık armonik yatak" tarifinden biraz daha belirgin ama soğuk ve ağıtsı karakteri bozmuyor.
   - **`b` neden reddedildi (6.0/10):** Baştan sona sıcak, lirik ve duygusal bir solo çello melodisi taşıyor; uyanış anının amnezik boşluğu ve soğuk taş duvar gerilimi yerine melankolik bir oda aşk ağıdı gibi tınlıyor.
   - **Döngü noktası:** `4.400 s – 49.200 s` (`44.800 s`, 12 ölçü @ ~64 BPM rubato, `+2.5 s` kuyruk `49.200–51.700 s`). Giriş/çıkış RMS farkı düşük ve armonik devamlılık pürüzsüz.

3. **`finale.ogg` — Seçilen: `finale_a.wav` (8.5/10)**
   - **`a` gerekçesi:** Ham, çıplak ve derin 1920'ler akustik kuyruklu piyano + acı ve vakur solo çello (`~15–30 s` arası kederli yükseliş, `~38–55 s` arası koyu bas kayıtlara iniş ve çözülmeden asılı kalan karanlık minör kapanış). Eski sürümdeki parıltılı celesta / shimmer pad / JRPG kapanışı tamamen yok; majör sentimental dönüş, davul ve vokal kesinlikle yok. "BÖLÜM I SONU" kartının buruk katarsisine ve Bölüm II gizemine birebir oturuyor.
   - **`b` neden reddedildi (6.8/10):** Başlangıçta düzenli bas piyano nabzıyla açılıp `~33–52 s` arasında daha dolgun, romantik-sinematik yaylı kabarmasına ve daha yumuşak/geleneksel bir kapanışa gidiyor. `a`'daki çıplak oda trajedisi ve soğuk askıda kalma gücü `b`'de zayıf.
   - **Döngü noktası:** `6.000 s – 55.140 s` (`49.140 s`, 10 ölçü @ ~49 BPM rubato, `+2.5 s` kuyruk `55.140–57.640 s`).

4. **`combat_layer.ogg` — Seçilen: `combat_layer_a.wav` (8.5/10)**
   - **`a` gerekçesi:** Kuru, gerilimli *sul ponticello* / *col legno* koyu yaylı sürtünmesi, boğuk deri çerçeve davulu kalp atışı nabzı (`~77 BPM`) ve ince metalik/ahşap tik dokuları **tek bas E pedalı** üzerinde ilerliyor. Melodi yok, kahramanlık bakır nefeslisi yok, Hollywood savaş davulu yok, vokal/koro yok. Gerçek bir paralel gerilim katmanı olarak çalışıyor.
   - **`b` neden reddedildi (5.5/10):** Çerçeve davulu ritmi iyi olsa da `~6 s`'den itibaren belirgin ve tekrarlayan bir minör solo çello melodisi taşıyor. Brief 1'in "melodi yok" şartını bozduğu için başka bir oda müziğinin üstüne bindiğinde doğrudan melodik/kontrpuan çakışması yaratır.
   - **Döngü noktası:** `15.640 s – 53.128 s` (`37.488 s`, 12 ölçü @ `~76.99 BPM`, 2 ms onset korelasyon kilidi `corr=0.8128`, `+2.5 s` kuyruk `53.128–55.628 s`).

### 6.3 `combat_layer.ogg` Armonik Bindirme (Layering) Testi

İki gerçek bindirme miksi (`-3 dB` taban + `-8 dB` `combat_layer_a`) üretilip spektral kroma analizi + multimodal dinleme ile sınandı:

- **`experiment.ogg` + `combat_layer_a` → ÇAKIŞMA YOK (Mükemmel uyum):** `experiment.ogg` alt frekanslarda `G (%42.2) + E (%33.4)` drone merkezli, melodi ve perküsyonsuz. `combat_layer_a`'nın `E (%34.4)` pedalı doğrudan `experiment.ogg`'nin `E–G` minör üçlü yatağına kilitleniyor; kulakla dinlendiğinde aynı stüdyo oturumundan çıkmış tek bir karanlık gotik katman gibi duyuluyor. (Aynı şekilde `awakening.ogg` da `E minör` olduğu için `E` pedalıyla tam ünison uyumludur.)
- **`library.ogg` (`library_a`) + `combat_layer_a` → HAFİF–ORTA ALT FREKANS YARIM TON SÜRTÜNMESİ (`D#` ↔ `E`):** `combat_layer_a`'da melodi olmadığı için melodik çakışma **yok**, kalp atışı ritmi ve metalik sürtünmeler kütüphane dokusuyla iyi çalışıyor. Ancak `library_a` `D#m / Eb minor` (F# %19, A# %13.5, D# %11.6) ekseninde olduğundan, `combat_layer_a`'nın `E` bas yaylı pedalı `library`'nin uzayan `D#` bas/çello notalarıyla yarım tonluk (`m2`) bir karanlık gerilim sürtünmesi yaratıyor. `-8 dB` test miksinde bu sürtünme kulak tırmalayan bir "yanlış nota"dan çok tekinsiz gotik korku gerilimi gibi okunuyor; yine de `music_map.gd` entegrasyonunda öneri:
  - `experiment` / `awakening` (ve E-uyumlu odalar) üstünde `combat_layer` `-6` ile `-8 dB` arası doğrudan bindirilebilir.
  - `library` (D#m) üstünde çatışma katmanı devreye girerken `library` katmanının `-3` ila `-4 dB` kısılması (ducking) veya `combat_layer`'ın `-10 dB` civarında tutulması önerilir.

### 6.4 Mastering, Yedekleme ve Eksiz Döngü Doğrulaması

- **Eski dosya yedekleri:** Mevcut `library.ogg`, `awakening.ogg`, `finale.ogg` üzerine yazılmadan önce `assets/audio/music/_candidates/_old/` klasörüne taşındı.
- **İşleme zinciri (`ffmpeg`):** Her parça ölçü hizalı `[S, E]` bölgesinden kesildi; `2.5 s` eşit-güçlü çeyrek sinüs crossfade (`cos²+sin²=1`, `[E..E+2.5]` kuyruk × `[S..S+2.5]` baş) ile örnek-doğru (sample-accurate) eksiz döngü oluşturuldu. `loudnorm` iç 192 kHz yeniden örnekleme gecikmesinin döngü süresini/fazını kaydırmaması için döngü `[son 4 s][döngü][ilk 4 s]` biçiminde çevrimsel dolgulanıp 2-geçişli doğrusal `loudnorm` (`I=-18`, `TP≤-2.0 dBTP`, `LRA=7`, `linear=true`) uygulandı, tam orta `L` örnek kesildi ve `-vn` (gömülü MJPEG temiz) ile `44.1 kHz` stereo Ogg Vorbis `-q:a 4` olarak kodlandı.
- **Dikiş (seam) doğrulaması:** Her nihai `.ogg` için sınır sıçraması (`max |y[-1] - y[0]|`) ölçüldü ve `[son 5 s] + [ilk 5 s]` (`t = 5.000 s` tam dikiş noktası) önizleme dosyaları üretilip **4/4 parça multimodal olarak dinlendi**.

| Çıktı Dosyası | Kaynak / Yedek | Kesim `[S, E]` | Süre | Format | `I` (LUFS) | `TP` (dBTP) | `LRA` (LU) | Boyut | Sınır Sıçraması | Dikiş Dinleme Sonucu |
|---|---|---|---:|---|---:|---:|---:|---:|---:|---|
| `assets/audio/music/library.ogg` | `library_a.wav` · yedek `_old/library.ogg` | `3.500–50.600 s` | `47.100 s` | 44.1 kHz st · Vorbis q4 | `-18.19` | `-2.78` | `6.70` | 627 KB | `0.00845` | **GEÇTİ** — sıfır tık, çello → piyano akışı eksiz |
| `assets/audio/music/awakening.ogg` | `awakening_a.wav` · yedek `_old/awakening.ogg` | `4.400–49.200 s` | `44.800 s` | 44.1 kHz st · Vorbis q4 | `-18.01` | `-4.85` | `4.90` | 553 KB | `0.00562` | **GEÇTİ** — sıfır tık, yankı ve bas akışı eksiz |
| `assets/audio/music/finale.ogg` | `finale_a.wav` · yedek `_old/finale.ogg` | `6.000–55.140 s` | `49.140 s` | 44.1 kHz st · Vorbis q4 | `-18.21` | `-2.97` | `5.70` | 705 KB | `0.00315` | **GEÇTİ** — sıfır tık, çello nefesi eksiz |
| `assets/audio/music/combat_layer.ogg` | `combat_layer_a.wav` · (yeni dosya) | `15.640–53.128 s` | `37.488 s` | 44.1 kHz st · Vorbis q4 | `-18.33` | `-2.24` | `3.10` | 481 KB | `0.02010` | **GEÇTİ** — sıfır tık, 77 BPM kalp atışı nabzı sıfır kayma |

> **Ana thread notu (`music_map.gd`):** `assets/audio/music/*.ogg.import` dosyalarında `loop=false` kayıtlı (Godot döngüyü `AudioManager` veya `.import` üzerinden yönetiyor); yeni `combat_layer.ogg` eklenirken Godot import + `music_map.gd` paralel katman bağlantısı ve `library` üstünde `-3..-4 dB` ducking / `-10 dB` katman seviyesi dikkate alınmalıdır.

