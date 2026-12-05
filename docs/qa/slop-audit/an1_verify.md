# V1 · AN1 Diyalog / Anlatı Slop Raporu Bağımsız Doğrulaması

> Doğrulanan rapor: `docs/qa/slop-audit/an1_dialogue.md` (134 bulgu: 1 P0, 42 P1, 91 P2).
> Yöntem: P0 ve 42 P1 bulgusunun tamamı (43/43) ile P2'lerden rastgele seçilen 20 bulgu (`seed=20261203`), kaynak JSON / `.gd` / `.tscn` dosyaları, `scripts/dev/lore_canon_audit.gd`, `scripts/dev/dialogue_lint_audit.gd`, `scripts/dev/story_fill_audit.gd`, `scripts/dev/backtrack_nooks_audit.gd`, `docs/superpowers/specs/torimon-v3-spec.md`, `docs/superpowers/specs/2026-11-11-uc-saatlik-hikaye-design.md` ve `PROGRESS.md` üzerinden satır satır doğrulandı. Oyun metnine ve `an1_dialogue.md` dosyasına dokunulmadı.

---

## 1. Yönetici Özeti

| Kapsam | İncelenen | GERÇEK | KISMEN | YANLIŞ ALARM |
|---|---:|---:|---:|---:|
| **P0 + P1 (tümü)** | 43 | **29** (%67,4) | **13** (%30,2) | **1** (%2,3) |
| **P2 örneklemi (rastgele 20/91)** | 20 | **14** (%70,0) | **4** (%20,0) | **2** (%10,0) |
| **Toplam doğrulanan** | **63** | **43** (%68,3) | **17** (%27,0) | **3** (%4,8) |

- **Düzeltilmiş ağırlık dağılımı (AN1 P0+P1 = 43 bulgu):** **1 P0** · **19 P1** · **22 P2** · **1 Yok (Yanlış Alarm)**. AN1 özellikle üslup/tekrar bulgularını (22 tanesini) P1'e şişirmiş.
- **P2 yanlış alarm oranı:** Kesin yanlış alarm **%10 (2/20)**; kısmen/abartılı dahil edildiğinde **%30 (6/20)**.
- **Oyuncuyu kilitleyen (softlock) bulgu sayısı:** **0.** AN1'in "oyuncu takılır / yanlış sayıma götürür" diye öne çıkardığı bulmaca bulgularının üçünde de gerçek sahne/script mantığı kilit üretmiyor:
  - **AN1-067 (Hücre A/B vs C):** AN1 yönü **ters** kurmuş. `scripts/story/story_beat.gd:194-196` çıkış kapısını (`experiment_cells_seen`) gerçekten yalnız **A ve B** ile açıyor; `campaign_objectives.gd:15` koda uyumlu, `puzzle_manager.gd:703,706,708` fazla koşul söylüyor.
  - **AN1-068 (Taşlardaki noktalar vs taçlardaki çiçekler):** `scripts/world/sequence_step.gd:62-68` her çiçeğin üstüne gerçekten 4/1/2 kırmızı nokta (`pips`) çiziyor ve etkileşim etiketi `Dört taç / Tek taç / İki taç` yazıyor; terminoloji dağınık ama oyuncu kilitlenmiyor.
  - **AN1-106 ("raflar tarih sırasıyla çalınır"):** Bariz kopyala-yapıştır fiil hatası (Çan Kulesi artığı), ancak odadaki etkileşim adları (`Mühür/Kayıt/Son Raf`) ve `:121` ("ilk açılır") yüzünden kilit üretmiyor; yine de **onaylı P1** kafa karıştırıcı hata.
- **Hedef/yön şaşırtan onaylı kritik bulgular (oyuncu beklentisini/hikâyeyi bozan):** `AN1-001` (P0, 1995/1927 zaman kırığı), `AN1-062` + `AN1-097` + `AN1-080` (P1, kaldırılmış `core_choice` ve ters "mühürleyelim/kapatırız" hedefi), `AN1-106` (P1, "raflar çalınır"), `AN1-005` + `V1-003` (P1, ödenmeyen söz + Shilda'nın kendiyle çelişmesi), `AN1-056` + `AN1-057` + `V1-005` (P1, finalde meta "Bölüm iki", "ölenler arasında ben de varım" ve "BÖLGE" vs "boyut"), `AN1-098` (P1, Shilda/X rol karmaşası), `V1-002` (P1, v1.20.6'da silinen çizgilere hâlâ atıf yapan 4 sahne).
- **AN1 önerilerinde tespit edilen teknik/kanon tuzakları:** AN1'in 4 önerisi aynen uygulansa mevcut audit'leri veya v3 kanonunu **kırar**: `AN1-046` (91 karakter / 3 cümle → `dialogue_lint` + `story_fill` FAIL), `AN1-067` (77 karakter → `MAX_HINT=70` FAIL + koda ters), `AN1-098` (`"kendi"` düşüyor → `CANON vault_irony` FAIL), `AN1-057` (`"İlk kattan"` → v3 `deney boyutu` kanonunu bozar). Ayrıca `AN1-014` önerisi konuşmacı sırasını ters çevirmiş, `AN1-082` önerisi denetimli `unknown` dalını siliyor.
- **AN1'in kaçırdığı yeni bulgular:** **7 yeni bulgu** eklendi (`V1-001` – `V1-007`, 5 P1 + 2 P2).

---

## 2. P0 ve P1 Özet Tablosu (43/43 Doğrulandı)

| ID | AN1 Ağırlığı | Karar | Düzeltilmiş Ağırlık | Tek Cümle Gerekçe |
|---|---|---|---|---|
| AN1-001 | P0 | **GERÇEK** | **P0** | 1995 kabul gününde "gölge olmadan önce katlamıştım" repliği 1927→1995 ana zaman çizelgesini doğrudan kırıyor; hatıra/yankı sahnesi değil. |
| AN1-002 | P1 | **GERÇEK** | **P1** | Kütüphanedeki fotoğraf Shilda'nın insan S. olduğunu açık ediyor, gözlemde yeniden "insandın demek" şaşkınlığı yaşanıyor; önerideki fotoğraf atfı opsiyonel prop riski taşır. |
| AN1-003 | P1 | **KISMEN** | **P2** | `:18` cam ardındaki masa (X'in notları), `:23-24` cam önü (Shilda) olabilir; ama özne belirsiz kaldığı için çelişki gibi okunuyor. |
| AN1-004 | P1 | **YANLIŞ ALARM** | **Yok** | "Evrak sessizdi, ben de" patlama anı değil, o geceki edilgen çalışma halini anlatan mecaz; çığlıkla çelişmiyor. |
| AN1-005 | P1 | **GERÇEK** | **P1** | Noroi'nin gönüllü olma sebebi oyunda hiç söylenmiyor; üstelik `experiment_intake.json:10`'da Shilda "Bilmiyorum" demişken burada "biliyorum" diyor (bkz. V1-003). |
| AN1-006 | P1 | **GERÇEK** | **P1** | "Kaçan / kalamayan / kaçamayan" kelime oyunu kendi içinde mantığı kırıyor; AN1 önerisi net ve doğal. |
| AN1-009 | P1 | **GERÇEK** | **P1** | "Kırarsak dağılırız / kırmadan geçeriz" finalde ana mührün kırılıp Shilda'nın insana dönmesiyle doğrudan çelişiyor. |
| AN1-010 | P1 | **GERÇEK** | **P1** | "Ruh Kesimi mührü açar. Gölge Atılması perdeden geçirir." karakter ağzından çıplak kullanım kılavuzu. |
| AN1-012 | P1 | **GERÇEK** | **P2** | Aynı dosyada iki sette "Her basamak bir..." kalıbı tekrarlı; oynanışı/anlamı bozmayan P2 cilası. |
| AN1-013 | P1 | **KISMEN** | **P2** | Şiirsel simetri hafif AI kokulu ama final merdiveninde anlam bozmuyor; P2 cilası. |
| AN1-014 | P1 | **GERÇEK** | **P1** | "Artık yalnız değiliz" 4 ayrı dosyada tekrarlanan belirgin klişe; ancak AN1 önerisi konuşmacı sırasını ters çevirmiş. |
| AN1-015 | P1 | **KISMEN** | **P2** | "Birlikte" tekrarı ve tatlı kapanış gerçek ama opsiyonel lore düğümünde bulmaca ipucu aramak haksız; P2. |
| AN1-017 | P1 | **GERÇEK** | **P2** | "Bu huyun mu / iltifat mı, yoksa lanet mi?" kalıbı iki karakterde tekrar; P2 üslup cilası. |
| AN1-018 | P1 | **GERÇEK** | **P2** | "İltifat" esprisi üç bölgede tekrarlanıyor; P2 üslup cilası. |
| AN1-019 | P1 | **GERÇEK** | **P2** | "Silinmeyen tek şey" iki dosyada tekrar; AN1'in yeni önerisi de hâlâ aforizma ritminde. |
| AN1-020 | P1 | **KISMEN** | **P2** | `:20` süslü ama `:22` karakter geçmişine oturan iyi satır; `story_fill_audit` odayı Güven evresi sayıyor; P2. |
| AN1-021 | P1 | **GERÇEK** | **P1** | Shilda'nın adı bile öğrenilmeden ve `decay_shilda_wall` dövüşünün hemen öncesinde aşırı yakınlık kuruluyor; ton kırılması gerçek. |
| AN1-022 | P1 | **KISMEN** | **P2** | `decay_shilda_wall` zaten atılmadan kaçma/duvar kovalamacası (`Shilda atılınca kenara çekil`); "kaçacaksın" yanlış değil, yalnız "duvar" muğlak. |
| AN1-023 | P1 | **GERÇEK** | **P1** | Noroi duvardaki tırnak izine bakarken Shilda'nın "Beni gözlüyorsun" demesi tamamen kopuk. |
| AN1-024 | P1 | **GERÇEK** | **P2** | "Burada seslenecek kimse yok" cevabı önceki repliğe zayıf bağlanıyor ve "sanki bir şey" muğlak; P2. |
| AN1-028 | P1 | **GERÇEK** | **P2** | Dört satırlık aforizma ping-pongu gerçek; ancak AN1 önerisi `VineSign`'ın zaten anlattığı mekaniği tekrar ediyor. |
| AN1-034 | P1 | **KISMEN** | **P1** | `:8` Noroi'nin çentiğin 1927'ye ait olduğunu nereden bildiği gerçek mantık açığı ve `:11,:18,:23` aforizma; fakat Noroi monoloğu `PROGRESS.md:664` gereği kasıtlı. |
| AN1-039 | P1 | **GERÇEK** | **P2** | X kendini soru-cevapla fazla açıklıyor ve "Geri dönün" muğlak; sadeleşmeli ama P2. |
| AN1-045 | P1 | **GERÇEK** | **P1** | "Sayısız kişi" (`story_beat:98`) ile "on üç satır" (`experiment_intake:26`) çelişiyor; "Çok fazla insan" v3 kanonundan olduğu için iki uç dengelenmeli. |
| AN1-046 | P1 | **KISMEN** | **P1** | `Arşivci` sahnede etiketli NPC, tanıtılmamış değil; ancak `:86` cümlesi gerçekten öznesiz; AN1 önerisi 91 karakter/3 cümleyle lint kırar. |
| AN1-050 | P1 | **KISMEN** | **P2** | AN1 `:255` ("Soruyu değiştirme") satırını atlamış, konu değişimi kasıtlı kaçış; yalnız "Bahçe işini bilir" ifadesi tuhaf. |
| AN1-056 | P1 | **GERÇEK** | **P1** | İnsana dönen Shilda'nın "ölenler arasında ben de varım" demesi v3 spec `:1755`'in bozuk kısaltması; mantıksız. |
| AN1-057 | P1 | **GERÇEK** | **P1** | "Bölüm iki" dördüncü duvar kırığı ve "boyut" önceden hiç kurulmamış (`BÖLGE 01` ile de çatışıyor); AN1'in "İlk kattan" önerisi v3 kanonunu bozar. |
| AN1-062 | P1 | **GERÇEK** | **P1** | "Birlikte mühürleyelim" kaldırılmış eski final artığı; mevcut finalde mühür kırılıyor. |
| AN1-063 | P1 | **KISMEN** | **P2** | Tek başına doğal Türkçe; sorun yalnızca `AN1-014` ile 4x "yalnız değil" tekrarı olması; P2. |
| AN1-067 | P1 | **KISMEN** | **P2** | AN1 yönü ters kurmuş: `story_beat.gd:194` gerçekten yalnız A+B istiyor, oyuncu kilitlenmiyor; fazla söyleyen `puzzle_manager:703,708`; AN1 önerisi 77 karakterle `MAX_HINT=70` kırar. |
| AN1-068 | P1 | **KISMEN** | **P2** | Terminoloji uyuşmazlığı gerçek ama `sequence_step.gd:62-68` gerçekten 4/1/2 nokta (`pips`) çiziyor ve etiketler "Dört/Tek/İki taç"; oyuncu kilitlenmiyor. |
| AN1-080 | P1 | **GERÇEK** | **P1** | "Son Karar" kaldırılmış `core_choice`'ı vaat ediyor; "Yazılı Günahlar" oyunda hiç kurulmayan tema. |
| AN1-082 | P1 | **KISMEN** | **P2** | `echo_manager:55` "Rüyamda gördüm" tutarsız ve "ellerim biliyor" 3x tekrarlı; ama `same_life/past_life/unknown` kasıtlı/denetimli mekanik, `:83` silinmemeli. |
| AN1-085 | P1 | **KISMEN** | **P2** | Satır no `:26` değil `:27`, evre de Stage 1 değil Stage 2 (`decay_garden`); ama "çiçekler fısıldıyor" ve "güven adım adım kazanılır" klişeleri gerçek. |
| AN1-097 | P1 | **GERÇEK** | **P1** | Kaldırılmış `core_choice` ("Bağı koparırsan") vaadi ve ters "mühürlersiniz / kapatırız" hedefi; AN1 önerisindeki "yine buraya dönersin" de oyuna uymuyor. |
| AN1-098 | P1 | **GERÇEK** | **P1** | 1927 belgesinde "Bekçi Shilda denekleri unutturacak" ile `decay_catacombs:190` çelişkisi gerçek; ancak `core_memory_vault:34` X hakkındadır ve AN1 önerisi `CANON vault_irony` ("kendi") kontrolünü kırar. |
| AN1-099 | P1 | **GERÇEK** | **P1** | Noroi'nin yansımasının 1927'yi ("mühürlerin kapandığı gün") hatırlaması 68 yıllık anakronizm ve sabit "otuzuncu" çakışıyor. |
| AN1-100 | P1 | **GERÇEK** | **P2** | 3 derin kasa ödülünde "biri hatırlasın" tekrarı gerçek (üstelik X'in notuna sızmış); 4. örnek `forbidden_wing:121` kasa ödülü değil ve bu ifadeyi içermiyor. |
| AN1-101 | P1 | **GERÇEK** | **P2** | 6 NookRecord'dan 5'inde Shilda tepkisi aynı kalıpta (`decay_catacombs:231` istisna); üslup cilası P2. |
| AN1-102 | P1 | **GERÇEK** | **P2** | 6 `repeat_line` örneği gerçekten "gözlem + bilgece yorum" şablonunda; P2 cilası. |
| AN1-106 | P1 | **GERÇEK** | **P1** | "Raflar tarih sırasıyla çalınır" bariz kopyala-yapıştır fiil hatası; `:91` "Son iş" yazımı da muğlak. |
| AN1-130 | P1 | **GERÇEK** | **P2** | `README.md:41` "ceza değil, ... dönüştüğü" belirgin LLM tanıtım kalıbı; oyun içi olmadığı için P2. |

---

## 3. P2 Rastgele Örneklem Sonucu (20/91)

Rastgele seçim (`random.seed(20261203)`): 91 P2 bulgusu içinden 20 örnek incelendi.
- **GERÇEK:** **14/20 (%70)** (`AN1-026`, `032`, `040`, `048`, `072`, `079`, `086`, `090`, `092`, `110`, `111`, `114`, `124`, `125`)
- **KISMEN:** **4/20 (%20)** (`AN1-033`, `043`, `112`, `131`)
- **YANLIŞ ALARM:** **2/20 (%10)** (`AN1-065`, `132`)

| ID | Dosya:Satır | Karar | Kısa Gerekçe |
|---|---|---|---|
| AN1-026 | `awakening_vigil.json:6,10,18` | **GERÇEK** | `:6` ve `:18` "Sen kimsin?" tekrarı + "Buranın mısın" bozuk; küçük hata: `:10` "Kim var orada?" (tekrar değil). |
| AN1-032 | `experiment_observation.json:15,17` | **GERÇEK** | "Gölgenin gözü olmaz" (`:17`) `corpse.gd:500` ("gözleri ağlıyordu") ve görme replikleriyle gerçekten çelişiyor. |
| AN1-033 | `experiment_observation.json:7` | **KISMEN** | `:6`'daki "Denek 14" bağlamında "o" anlaşılıyor; yalnızca "bırakıyor" fiili biraz bulanık. |
| AN1-040 | `mirrors_1927.json:23` | **GERÇEK** | "Gece kendi ışığını taşıyor" süslü; AN1'in soruya çeviren önerisi `:24`'ü daha iyi hazırlıyor. |
| AN1-043 | `mirrors_shrine.json:7-8` | **KISMEN** | "Gölge bırakmak" tapınak mekaniğiyle belirsiz; fakat `ShadowDash` sunağı yanında zaten tutorial var, lore kabını tutorial'a çevirmek yanlış. |
| AN1-048 | `story_beat.gd:229` | **GERÇEK** | "Seni unutturmak istediler. Ben hatırlamayı seçtim." tipik simetrik AI kalıbı. |
| AN1-065 | `keeper_controller.gd:779,896` | **YANLIŞ ALARM** | `:895-896` ("Vurduğun yer hâlâ sızlıyor. Sen unuttun. Ben unutmadım.") sargı hafızası bağlamında güçlü; `:779` da erken spoiler önlüyor. |
| AN1-072 | `campaign_objectives.gd:9` | **GERÇEK** | "çiçekli cesedin sarmaşığı" tamlama gibi okunuyor; `puzzle_manager:278` doğru ("çiçekli ceset sarmaşığı"). |
| AN1-079 | `puzzle_manager.gd:221` | **GERÇEK** | Diğer `goal` satırları somutken bu satır özdeyiş; küçük P2 cilası. |
| AN1-086 | `shilda_garden_trust.gd:37-38` | **GERÇEK** | "Sana inanmak istiyorum" çeviri kokulu, "Çiçeklere zarar vermedim" savunması bağlamsız. |
| AN1-090 | `corpse.gd:509` | **GERÇEK** | Rastgele ölüm anısında "sağa bakma" yön tavsiyesi ilerleyiş sağa olduğu için oyuncuyu yanıltabilir. |
| AN1-092 | `page_order_puzzle.gd:150-153` | **GERÇEK** | "O zaman neden sakladın?" bir önceki "Kazıyan ben değilim, kopyasını sakladım" cevabından mantıken çıkmıyor. |
| AN1-110 | `library_upper_stacks.tscn:28` | **GERÇEK** | "Gezgin" hitabı tesis dünyasına yabancı; "Kılıç bedenleri keser; mühürleri ancak ruh keser." aforizmatik tutorial. |
| AN1-111 | `library_forbidden_wing.tscn:49` | **GERÇEK** | `(uzaktan)` sahne yönergesi doğrudan oyuncu metninde kalmış. |
| AN1-112 | `mirrors_gallery.tscn:155 ↔ :51` | **KISMEN** | Odanın canlı `Beden: %d` (`room_polish.gd:151`) sayacıyla sürtüşme gerçek; ama AN1 kendi `AN1-042` notuyla ("on iki tutarlı") çelişiyor ve sayının 4 dosyada sabit geçtiğini atlıyor (bkz. V1-007). |
| AN1-114 | 4 Yankı Sınavı ödülü | **GERÇEK** | "Terazi affetmedi", "defter güvendi", "ayna tanıdı", "tek ses oldu" aşırı kişileştirme/boş derinlik. |
| AN1-124 | `awakening_bellroom.tscn:208` | **GERÇEK** | "Nöbet, sıraya değil dinleyene bağlıymış." boş "X değil Y" aforizması (AN1 önerisi günlük kartı bağlamına uymuyor). |
| AN1-125 | `core_ascent.tscn:57,120` | **GERÇEK** | Odada Shilda'nın tuttuğu fiziksel mühür yok; "gölgenin tuttuğu mühür" yankı/Gölge Atılması ile karışıyor. |
| AN1-131 | `README.md:37,39,92` | **KISMEN** | "Adın Yok" ↔ `:90 Noroi` çelişkisi ve İngilizce başlık büyük harfi gerçek; ancak "her ölümde hafıza silinir" iddiasını yanlış bulması hatalı — Noroi'nin unutması v3 kanonunun çekirdeği (`torimon-v3-spec.md:36`). |
| AN1-132 | `README.md:39,43` | **YANLIŞ ALARM** | Vitrin README'sinde 3 öğeli atmosferik açılış ve güncel oda sayısı (47) normal tanıtım dilidir; AI slop değil. |

---

## 4. Kalıp Sayımı Doğrulaması ("Shilda JSON satırlarının %84'ü")

AN1'in ana teşhisi (`an1_dialogue.md:15, 853, 862`) **iki farklı metriği birbirine karıştırıyor**:

1. **Sözdizimsel sayım (2 cümlelik satır oranı) — DOĞRU:**
   21 diyalog JSON dosyası (toplam 287 satır: Noroi 161, `@shilda` 122, X 4) baştan sayıldı:
   - **Noroi (161 satır):** 1 cümle `83` (%51,6) · **2 cümle `78` (%48,4)** · soru `35` (%21,7) · ort. `6,15` kelime.
   - **`@shilda` (122 satır):** 1 cümle `18` (%14,8) · **2 cümle `104` (%85,2)** · soru `2` (%1,6) · ort. `6,61` kelime. (AN1 noktalama/kısaltma farkıyla %84 bulmuş; sözdizimsel 2 cümle oranı ~%84–85 doğrudur.)
   - **X (4 satır):** 1 cümle `1` (%25) · **2 cümle `3` (%75)** · soru `0` · ort. `6,50` kelime.
   - **Önemli teknik bağlam (AN1'in atladığı):** `scripts/dev/story_fill_audit.gd:6` tüm oyun diyaloglarına **`MAX_SENTENCES := 2`** üst sınırı koyuyor! Yani 3 cümle zaten yasak; bu yüzden uzun repliklerin 2 cümlede yığılması kısmen audit kuralının yan ürünüdür.

2. **Anlamsal iddia ("Shilda satırlarının %84'ü 'kısa gözlem + ders/duygu' kalıbında") — ABARTILI / YANILTICI:**
   122 `@shilda` satırının tamamı tek tek anlamsal olarak sınıflandırıldığında:
   - **Doğrudan emir / uyarı / mekanik / düz olgu / kısa yanıt + olgu:** **~87/122 (%71,3)** (ör. `Dur orada. Mührün öteki yanını ben tutuyorum.`, `O çiçek benimdi. Cebine ben koydum.`, `Oturmak yasaktı. Notlar ayakta tutulurdu.`, `Düşme. Seni tutacak halim yok.`, `Tutuyorum. Bırakma.`, `Söz bitti. Hazırlan.`). Bunlarda ne "ders" ne "duygu kapanışı" var.
   - **Gerçek "gözlem/yanıt + aforizma/ders/duygusal kapanış" kalıbı:** **~35/122 (%28,7)** (ör. `Işığa girersem sönerim. Bana kalan tek yer kenar.`, `Aramak seni hâlâ sen yapıyor. Silinmeyen tek şey bu.`, `Bir cam. Bazen bu çok şey demek.`, `Bulacağız. Bu kelimeyi söylemeyi özlemişim.`, `Bunu bana söyleme. Alışırım.`).
   - **Sonuç:** Shilda'nın **%85,2'si iki cümlelik ritimde** olduğu için ritmik tekdüzelik ve soru sormaması (%1,6) **gerçek bir ses sorunudur**; ancak **%84'ünün "gözlem + ders/duygu" şablonunda olduğu iddiası yaklaşık 3 kat abartılmıştır** (gerçek oran ~%28–29).

---

## 5. Ayrıntılı Doğrulama · P0 ve Bölüm A (Diyalog JSON · 23 Bulgu)

### AN1-001 · P0 → **GERÇEK · P0** · `data/dialogue/experiment_intake.json:19-21`
- **Alıntı / satır doğrulaması:** Birebir doğru (`:19` `Kabul günü ben katlamıştım. Üşümezsin diye.`, `:20` `Gölgeler palto katlamaz.`, `:21` `Gölge olmadan önce katlamıştım.`).
- **Lore / kanon incelemesi:** Hatıra veya yankı sahnesi olarak **açıklanamaz**. Aynı dosyanın `:5` satırı kabul gününü açıkça **`1995`** (`Kabul kaydı: yıl 1995, numara Denek 14.`), `:18` satırı da askıdaki paltoyu Noroi'ye ait olarak tanımlar. Oysa hem `torimon-v3-spec.md` (§2–6) hem oyun içi diyaloglar (`mirrors_1927.json:34`, `core_ascent.json:24`, `story_beat.gd:230-231`) Shilda'nın **1927 gecesi** içeride kaldığını ve **68 yıldır** bu halde olduğunu kurar. 1995'te "gölge olmadan önce" palto katlamış olması ana zaman çizelgesini doğrudan kırar. *(Not: Aynı dosyanın `:37-39` satırlarında da aynı 1927↔1995 çökmesi var; AN1 bunu kaçırmış → `V1-001`.)*
- **AN1 önerisi değerlendirmesi:** `@shilda: Gölgeyken de katlanır. Uzun sürer, o kadar.` — Doğal, kuru, Shilda'nın yorgun sesine çok uygun; AI kokusu yok. **Onaylandı.**

### AN1-002 · P1 → **GERÇEK · P1** · `data/dialogue/library_clockroom.json:33-37` ↔ `data/dialogue/experiment_observation.json:8-10`
- **Alıntı / satır doğrulaması:** Birebir doğru (`library_clockroom.json:33-37` ve `experiment_observation.json:8-10`).
- **Kanon incelemesi:** `lore_canon_audit.gd:248-257` (`CANON shilda_human_late`), Shilda'nın insan olduğunun `experiment_observation` öncesinde açık söylenmesini yasaklar. `library_clockroom.json:33-37` kelime olarak `"insandı"` geçmediği için audit'ten sıyrılmış ama `"Araştırma Yardımcısı S."` / `"En öndeki kadın"` → `"Bu sensin"` → `"Bir zamanlar"` ile sırrı Perde 3'te zaten açmış. Sonra Perde 4/Tur 2'de Noroi `"Kimdin sen burada?"` / `"İnsandın demek."` diye sıfırdan şaşırıyor.
- **AN1 önerisi değerlendirmesi:** AN1'in `Noroi: Fotoğraftaki S. sendin. Burada mı çalışıyordun?` önerisi bir **oynanış tuzağı** içeriyor: `ClockPhoto` (`library_clockroom.tscn:80`) yan/opsiyonel bir inceleme noktasıdır; oyuncu fotoğrafa tıklamadan `experiment_observation`'a gelebilir!
- **V1 onaylı önerisi:** Kütüphanedeki fotoğraf ifşasını (`library_clockroom.json:36-37`) belirsiz bırakıp gerçek ifşayı `experiment_observation`'a saklamak en temiz çözümdür (ya da gözlemde fotoğrafa bağlamadan): `library_clockroom.json:36-37`: `Noroi: Bu kadın kim?` / `@shilda: Artık kimse değil. Yürü.` — böylece `experiment_observation.json:8-10` gerçek ilk ifşa olarak çalışır ve `CANON shilda_human_late` ruhu korunur.

### AN1-003 · P1 → **KISMEN · P2** · `data/dialogue/experiment_observation.json:18` ↔ `:24`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **Şüpheci inceleme:** `notes` seti (`:18`) camın ardındaki masayı (`Masada kurşun kalemle yazılmış notlar var` — X'in veya gözlemcinin masası), `obs_stand` (`:23-24`) ise camın önünü (`Camın önünde ayakta durmuş birinin izi var`) anlatıyor olabilir; yani katı bir çelişki olmayabilir. Ama `:18` kimin oturduğunu söylemediği için iki set yan yana gelince gerçekten çelişki gibi okunuyor. Ağırlık P2'dir.
- **AN1 önerisi değerlendirmesi:** `:18` → `Noroi: Masanın önünde biri dikilmiş gibi bir iz var. Yüzü yok.` — Doğal, AI kokmuyor, kafa karışıklığını tamamen kaldırıyor. **Onaylandı.**

### AN1-004 · P1 → **YANLIŞ ALARM · Yok** · `data/dialogue/mirrors_1927.json:6` ↔ `:28`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **Şüpheci inceleme:** `:25-28` bağlamı: `O gece bu odada kaç kişi vardı?` → `Üç. Ben, bir yığın evrak ve camın ardındaki biri.` → `Evrak sayılmaz.` → `Bana sayılırdı. Evrak sessizdi, ben de.` Shilda burada patlama anındaki çığlıktan değil, o gece odada kurallara uyan sessiz, edilgen bir yardımcı olmasından söz ediyor. Bunu "hem bağırıyor hem sessizdim diyor" diye düz mantıkla çelişki saymak aşırı okuma. Üstelik AN1'in önerdiği `O gece benimle kalan tek şey onlardı.` cümlesi özgün satırın çarpıcı ironisini düzleştiriyor. **Değiştirilmemeli.**

### AN1-005 · P1 → **GERÇEK · P1** · `data/dialogue/mirrors_shrine.json:10` ↔ `data/dialogue/experiment_observation.json:35`
- **Alıntı / satır doğrulaması:** Birebir doğru. Repo genelinde `gönüllü` ve `kendi isteğiyle` grep'lendi; yalnızca `experiment_intake.json:9`, `experiment_observation.json:31-32` ve `experiment_observation.tscn:74` satırlarında geçiyor. Sebep hiçbir yerde açıklanmıyor.
- **Ek kanıt (V1-003):** `experiment_intake.json:9-10`'da Noroi `"Kayıtta «kendi isteğiyle» yazıyor, imzalı. Bunu neden yaptım?"` diye sorduğunda Shilda açıkça **`"Bilmiyorum. Yanındaydım, gitmeni istemedim."`** diyor! Sonra `experiment_observation.json:33`'te **`"o sebebi ben biliyorum"`** diyerek kendiyle çelişiyor.
- **AN1 önerisi değerlendirmesi:** AN1'in 1. önerisi (`Beni çıkarmak için gönüllü oldun`) `torimon-v3-spec.md:296,330` kanonuna aykırı (Noroi'nin geliş sebebi Bölüm I'de açıklanmıyor, X seçiyor). 2. öneri doğru yön: sözü ve "biliyorum" iddiasını kaldırmak.
- **V1 onaylı önerisi:** `experiment_observation.json:33-35`: `@shilda: Geldin. Nedenini bana hiç söylemedin.` / `Noroi: Sen de mi bilmiyorsun?` / `@shilda: Bilseydim saklamazdım.` Ve `mirrors_shrine.json:10`: `@shilda: Ederim. Bildiğim kadarını anlatırım.`

### AN1-006 · P1 → **GERÇEK · P1** · `data/dialogue/experiment_cells.json:6-8`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** `kaçanların değil, kalamayanların` → `Kalamayan da kaçamıyor` → `kaçamayan hâlâ uğraşıyor` cümlesi gerçekten mantıksal olarak dağılıyor; okur iki kez okusa da akıl yürütemiyor.
- **AN1 önerisi değerlendirmesi:** `@shilda: Bunlar ölenlerin hücreleri. Kaçan olmadı.` / `Noroi: Ben de kaçamadım.` / `@shilda: Ama hâlâ deniyorsun. Onlar bırakmıştı.` — Düz, net, Shilda sesine tam oturuyor, AI kokusu yok. **Onaylandı.**

### AN1-009 · P1 → **GERÇEK · P1** · `data/dialogue/core_threshold.json:8`
- **Alıntı / satır doğrulaması:** Birebir doğru (`:8` `Bizi birbirimize bağlıyor. Kırarsak ikimiz de dağılırız.`, `:9` `O zaman kırmadan geçeriz. Bir yolu vardır.`).
- **İnceleme:** Finalde (`final_sequence.gd`, `core_defense.gd:14`) ana mühür Ruh Kesimi ile **kırılıyor** ve ikisi dağılmıyor, aksine Shilda insan formuna dönüyor. Öncesinde "kırarsak dağılırız / kırmadan geçeriz" demek finalle çatışıyor.
- **AN1 önerisi değerlendirmesi:** `Bu taş değil, asıl mühür önemli. Onu birlikte kıracağız.` — Biraz köşeli (önceki satırlar eşik taşından bahsediyor).
- **V1 onaylı önerisi:** `:8` `@shilda: Bu taş değil, içerideki mühür bağlıyor bizi. Onu kırmadan çıkamayız.` / `:9` `Noroi: O zaman içeri girelim.` / `:10` `@shilda: Önce bu eşiği geç.`

### AN1-010 · P1 → **GERÇEK · P1** · `data/dialogue/core_ascent.json:7`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** Oyunun 36. odasında, final merdiveninde Noroi'nin `"Ruh Kesimi mührü açar. Gölge Atılması perdeden geçirir."` demesi saf kılavuz/tutorial dili (`torimon-v3-spec.md:979` ihlali).
- **AN1 önerisi değerlendirmesi:** `Noroi: Elimde ne varsa yanımda.` / `@shilda: Yeter. Son mührü ben tutarım.` — Sade ama `Elimde ne varsa yanımda` biraz düz.
- **V1 onaylı önerisi:** `Noroi: İki güç de bende. Geçebilirim.` / `@shilda: İyi. Yukarıda seni bekliyorum.` *(Not: `:8`'deki "Son mührü ben tutarım" ifadesi `AN1-125`'teki belirsizliği de besliyor; böylece ikisi birden temizlenir.)*

### AN1-012 · P1 → **GERÇEK · P2** · `data/dialogue/core_ascent.json:5` ↔ `:20`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** İki farklı sette (`echo` ve `ascent_stairs`) aynı `"Her basamak bir..."` kalıbı tekrar ediyor; ayrıca `:5`'te `"sanki"` var. Oynanışı/anlamı bozmadığı için P2.
- **AN1 önerisi değerlendirmesi:** `:20` → `@shilda: Çekirdeğe yaklaştık. Ses bu yüzden değişiyor.` — `:19` (`Her basamakta ses değişiyor.`) ile tam örtüşüyor, sıfır AI kokusu. **Onaylandı.**

### AN1-013 · P1 → **KISMEN · P2** · `data/dialogue/core_ascent.json:22`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** `Ben sana tutunurum, sen de sözlere.` kulağa hafif şiirsel/yapay gelse de final öncesi duygusal bir sahnede P1 ağırlığında değil; en fazla P2.
- **AN1 önerisi değerlendirmesi:** `@shilda: O zaman konuş. Sesini duyduğum sürece buradasın.` — Daha sade ve somut. **Onaylandı.**

### AN1-014 · P1 → **GERÇEK · P1** · `data/dialogue/core_bloom_garden.json:8-9`
- **Alıntı / satır doğrulaması:** Birebir doğru. `"Artık yalnız değiliz"` klişesi `decay_greenhouse.json:31`, `mirrors_1927.json:11` ve `keeper_controller.gd:653` ile 4 kez tekrarlanıyor.
- **AN1 önerisi değerlendirmesi (HATA TESPİTİ):** AN1'in önerisi (`Noroi: Çiçekler de yorulmuş olmalı... / Shilda: Belki. Ben yoruldum.`) konuşmacı sırasını **ters çevirmiş**! Dosyada `:7` zaten `Noroi: Neden?`, `:8` `@shilda`, `:9` `Noroi`. AN1 önerisi uygulanırsa Noroi üst üste iki kez konuşur ve `:7 Neden?` cevapsız kalır.
- **V1 onaylı önerisi:** `:8` `@shilda: Benden başka bakan olmadı. Sen bakınca şaşırdım.` / `:9` `Noroi: Hepsi hâlâ canlı. İyi bakmışsın.` (Doğal, abartısız, konuşmacı sırasına sadık.)

### AN1-015 · P1 → **KISMEN · P2** · `data/dialogue/core_memory_vault.json:9-10`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** `:10` (`Bulacağız. Bu kelimeyi söylemeyi özlemişim.`) biraz şablon duygusal kapanış ve `birlikte` tekrarına ekleniyor. Ancak `VaultDust` isteğe bağlı bir karakter/lore düğümüdür; AN1'in "kasadaki yıl sırası ipucuyla ilgisiz" eleştirisi haksız. Ağırlık P2.
- **AN1 önerisi değerlendirmesi:** `Noroi: Belki kasada yazıyordur.` / `@shilda: Yazmaz. Kendini hiç yazmadı.` — Çok iyi! X kanonuna oturuyor, kuru ve doğal. **Onaylandı.**

### AN1-017 · P1 → **GERÇEK · P2** · `data/dialogue/decay_cistern.json:19` ↔ `data/dialogue/experiment_intake.json:31`
- **Alıntı / satır doğrulaması:** Birebir doğru (`awakening_vigil.json:18` ve `experiment_observation.json:16` dahil 4 kez `"mı, yoksa"` yapısı var).
- **İnceleme:** Aynı `"X mı, yoksa lanet mi?"` şablonunun iki karakterde tekrarlanması gerçek ama P2 üslup cilası.
- **AN1 önerisi değerlendirmesi:** `experiment_intake.json:31-32`: `Noroi: Bunu övgü diye mi söylüyorsun?` / `@shilda: Hayır. Öyle olduğu için.` — Sade ve doğal. **Onaylandı.**

### AN1-018 · P1 → **GERÇEK · P2** · `decay_garden.json:10`, `experiment_cells.json:9`, `experiment_intake.json:31`
- **Alıntı / satır doğrulaması:** Birebir doğru. Üç farklı bölgede aynı "iltifat" esprisi tekrar ediyor; P2 üslup cilası.
- **AN1 önerisi değerlendirmesi:** `experiment_cells.json:9` → `Noroi: Bunu teselli diye mi söyledin?` — Doğal (ancak `:10` `@shilda: Öyle olsun. Saymak sana kalmış.` ile bağlanabilmesi için `:10` da `@shilda: Hayır. Sadece gördüğümü söyledim.` olarak güncellenmeli; AN1 `:10`'u unutmuş!).

### AN1-019 · P1 → **GERÇEK · P2** · `data/dialogue/decay_cistern.json:21`, `data/dialogue/library_clockroom.json:35`
- **Alıntı / satır doğrulaması:** Birebir doğru. İki dosyada `"Silinmeyen tek şey"` tekrarı gerçek; P2.
- **AN1 önerisi değerlendirmesi:** AN1'in `Sorman iyi. Unutanlar sormaz.` önerisi hafifçe yine "kısa onay + aforizma" kokuyor!
- **V1 onaylı önerisi:** `decay_cistern.json:21` → `@shilda: En azından arıyorsun. Çoğu onu da bıraktı.`

### AN1-020 · P1 → **KISMEN · P2** · `data/dialogue/decay_greenhouse.json:20,22`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **Şüpheci inceleme:** `:20` (`Işığa girersem sönerim. Bana kalan tek yer kenar.`) biraz süslü aforizma; ancak `:22` (`Biri bana sulamayı öğretmişti. Sonra bırakmayı da öğretti.`) Shilda'nın geçmişine ve terk edilişine oturan güçlü bir satır — bunu `"Biri öğretti. Sorma."` diye budamak satırın anlamını öldürür. Ayrıca `story_fill_audit.gd:12` `decay_greenhouse`'ı Güven evresi içinde listeliyor (fakat hikâye sırasında `decay_shilda_wall` öncesinde geldiği için `:20`'yi sadeleştirmek yararlı).
- **V1 onaylı önerisi:** Yalnız `:20` değişsin: `@shilda: Işık bana iyi gelmiyor. Kenarda dururum.` (`:22` korunsun.)

### AN1-021 · P1 → **GERÇEK · P1** · `data/dialogue/decay_greenhouse.json:29-32`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** AN1'in söylediğinden bile **daha ciddi**: `decay_greenhouse` Perde 2'de hem `decay_shilda_wall` (duvar kovalamacası) **öncesinde** hem de Shilda'nın adının öğrenildiği `decay_garden` **öncesinde** yer alıyor! Oyuncu hâlâ `???` ile konuşurken `"Yalnız hissetmediğimi söylemek istedim."` / `"Bunu bana söyleme. Alışırım."` yakınlığına çıkıp bir sonraki odada saldırıya uğramak ilişki yayını kırıyor.
- **AN1 önerisi değerlendirmesi:** `:29-30` için `Noroi: Hep buraya dönüyorum.` / `@shilda: Yol buraya çıkıyor. Benim suçum değil.` çok iyi; `:31-32`'yi de mesafeye çekmek gerek: `Noroi: En azından burada biri var.` / `@shilda: Alışma. İleride işin zorlaşacak.`

### AN1-022 · P1 → **KISMEN · P2** · `data/dialogue/decay_greenhouse.json:12`
- **Alıntı / satır doğrulaması:** Birebir doğru (`Duvarın ötesinde benden kaçacaksın. Şimdilik değil.`).
- **Şüpheci inceleme:** AN1 "kaçacaksın dövüşü değil kaçışı anlatıyor; oyuncuya yanlış talimat" diyor ama `campaign_objectives.gd:27` (`Shilda atılınca kenara çekil`), `decay_shilda_wall.tscn:24` (`Çatlak duvarı gölgenin darbesiyle yıkmalıyım`) ve tasarım belgesi (`2026-11-11-uc-saatlik-hikaye-design.md:40,63`: "Duvar kovalamacası", "boss değildir") o sahnenin gerçekten Shilda'nın hamlesinden **kaçma/sıyrılma** olduğunu gösteriyor! Yanlış talimat değil; yalnız "Duvarın ötesinde" ifadesi sonraki odayı görmemiş oyuncu için biraz muğlak.
- **AN1 önerisi değerlendirmesi:** `@shilda: İlerideki duvarda beni aşman gerekecek. Şimdilik yürü.` (AN1'in `Hazır ol` kapanışı hafif boss klişesi; sadeleştirildi.)

### AN1-023 · P1 → **GERÇEK · P1** · `data/dialogue/decay_shilda_wall.json:5-6`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** Noroi duvardaki tırnak izlerini incelerken Shilda'nın `"Beni gözlüyorsun."` demesi tamamen alakasız.
- **AN1 önerisi değerlendirmesi:** `@shilda: O izler benim. Buradan geçmene izin vermem.` — Doğrudan önceki satıra bağlanıyor, doğal, AI kokusu yok. **Onaylandı.**

### AN1-024 · P1 → **GERÇEK · P2** · `data/dialogue/awakening_balcony.json:7-8`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** `"Sanki bir şey söylemek istiyorsun ama söylemiyorsun."` → `"Yanlış anladın. Burada seslenecek kimse yok."` cevabı soruyla zayıf bağlanıyor. Kafa karıştıran ama oyun akışını bozmayan P2 cilası.
- **AN1 önerisi değerlendirmesi:** `Noroi: Bir şey diyecek gibisin.` / `@shilda: Demeyeceğim. Aşağıya bakma.` — Kısa, mesafeli, çok iyi. **Onaylandı.**

### AN1-028 · P1 → **GERÇEK · P2** · `data/dialogue/decay_vines.json:6-9`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** Dört satır üst üste aforizma alışverişi (`Tutmakla boğmak... / Bildiğimden değil, gördüğümden. / Görmek de bir şey.`). Üslup cilası = P2.
- **AN1 önerisi değerlendirmesi (REDDEDİLDİ):** AN1'in `Sarmaşık çiçeği bırakmaz. Yakman gerekecek. / Neyle? / Kendinle.` önerisi hem kendisi dramatik/bilmece kokuyor hem de odadaki `VineSign` (`decay_vines.tscn:155`) yakma mekaniğini zaten açıkça söylediği için gereksiz tutorial tekrarı yapıyor (`torimon-v3-spec.md:979` ihlali).
- **V1 onaylı önerisi:** `:6-9`: `@shilda: Kökleri koparmaya çalışma. Daha sıkı sarar.` / `Noroi: Sen mi ektin bunları?` / `@shilda: Hayır. Kendiliğinden büyüdüler.` / `Noroi: Çiçekler de mi?` (Karakter atmosferini korur, aforizmayı ve gereksiz kılavuzu kaldırır.)

### AN1-034 · P1 → **KISMEN · P1** · `data/dialogue/library_reading_cell.json:5-12, 15-18, 21-23`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **Şüpheci inceleme:** AN1'in iki tespiti **gerçek**: (1) `:8` `Son çentik 1927 gecesine ait, sonrası boşluk.` — Noroi tarihsiz bir çentiğin 1927 gecesine ait olduğunu nereden biliyor? Gerçek mantık açığı. (2) `:11` (`Bekleyen biriydi sanki...`), `:18` (`Gizlice mum getiren, biraz da umut getirmiş olmalı.`), `:23` (`...saymak onun için dua gibi olmuş.`) tipik AI "duygusal ders kapanışı". **Ancak** AN1'in "15 satırlık Noroi monoloğu (başka konuşmacı yok)" şikâyeti ve "setleri 3-4 satıra indir" önerisi bağlamı atlıyor: `PROGRESS.md:664` gereği bu JSON'da `@shilda` bilinçli olarak yasak (Shilda zaten aynı odanın `.tscn`'indeki `InitialNotch` ve `DriedFlower`'da konuşuyor) ve satır silmek `story_fill_audit.gd`'nin `MIN_TOTAL := 650` alt sınırına yaklaşır.
- **V1 onaylı önerisi:** Satır silmeden 4 sorunlu satırı sadeleştir:
  - `:8` `Son çentiğin yanına bir yıl kazınmış: 1927.`
  - `:11` `Birinin gelmesini beklemiş olmalı.`
  - `:18` `Karanlıkta bile saymayı bırakmamış.`
  - `:23` `Kim yazdıysa, biri gelsin istemiş.`

### AN1-039 · P1 → **GERÇEK · P2** · `data/dialogue/mirrors_1927.json:16-20`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** Soğukkanlı ve gizemli X'in 5 satırda kendini madde madde anlatması (`Geri dönün` → `İmzamı kazıttım` → `Evet yetki kaydındaki imza benim, bana X deyin`) tonu zayıflatıyor; `"Geri dönün"` de yön talimatı sanılabilir. Ağırlık P2.
- **AN1 önerisi değerlendirmesi:** `X: Not: denek geceyi izledi.` / `Noroi: Kimsin sen?` / `X: Kayıt tutan görünmez.` / `Noroi: O kazınmış imza senin.` / `X: X yeter.` — Çok daha soğuk, ekonomik ve X'in sesine uygun; `:20`'de `X` harfini koruduğu için `lore_canon_audit` uyumlu. (`:16` satırı yerine `:14-20` 5 satırla temizlenir, ya da satır sayısı korunacaksa `:16` `X: İzlemeye devam edeceğim.` bırakılır.) **Onaylandı.**

---

## 6. Ayrıntılı Doğrulama · Bölüm B, C, D P1 Bulguları (20 Bulgu)

### AN1-045 · P1 → **GERÇEK · P1** · `scripts/story/story_beat.gd:98, :226` ↔ `data/dialogue/experiment_intake.json:26-27`
- **Alıntı / satır doğrulaması:** Birebir doğru (`story_beat.gd:98` `Sayısız kişi bu yere girmiş.`, `:226` `Çok fazla insan. Çoğunun adını oda unuttu.`, `final_sequence.gd:107` `Bunca insan…`, `experiment_intake.json:26-27` `Kabul defterinde on üç satır dolu. On dördüncüsü benim.`).
- **Kanon incelemesi:** `torimon-v3-spec.md:254,1046` 68 yılda çok insan girdiğini söyler (`lore_canon_audit.gd:259` yalnız abartılı `"yüzlerce"` sözünü yasaklamış). `"Çok fazla insan"` (`story_beat.gd:226`) v3 spec §19'dan birebir gelmektedir ve `"Bunca insan…"` (`final_sequence.gd:107`) 13+ ölü için çelişkili değildir. Asıl sürtüşme `story_beat.gd:98` (`Sayısız kişi`) ile `experiment_intake.json:26` (`Kabul defterinde on üç satır dolu` — sanki 68 yılda yalnız 13 kişi girmiş gibi) arasındadır.
- **V1 onaylı önerisi:** Kanonla uyumlu çift taraflı hizalama: `story_beat.gd:98` `"Sayısız kişi"` → `"Birçok kişi bu yere girmiş..."` ve `experiment_intake.json:26` → `"Bu kabul defterinde on üç satır dolu. On dördüncüsü benim."` (Böylece önceki defterler dışlanmaz, Shilda'nın v3 spec satırı da korunur.)

### AN1-046 · P1 → **KISMEN · P1** · `scripts/story/story_beat.gd:82-86`
- **Alıntı / satır doğrulaması:** Birebir doğru (`:86` `Arşivci: Bir kayda göre kurtarıcı, ötekine göre kapıyı kilitleyen. İmza kazınmış.`).
- **Şüpheci inceleme (HATA TESPİTİ):** AN1 `"Arşivci daha önce tanıtılmamış bir konuşmacı"` diyerek konuşmacıyı `Kayıt` yapmayı önermiş — **YANLIŞ!** `scenes/rooms/library_hall.tscn:86-97`'de `ArchivistSprite` ve üstünde görünür `ArchivistLabel` (`text = "Arşivci"`) doğrudan odada duruyor; `2026-11-11-uc-saatlik-hikaye-design.md:136` da Arşivci'yi Perde 3 rehberi olarak tanımlar (`dialogue_lint_audit.gd:15` resmi konuşmacı). **Ancak** `:86` cümlesinin gerçekten öznesi yok (kim kurtarıcı, kim kapıyı kilitleyen? — Kurucu!).
- **AN1 önerisi değerlendirmesi (LİNT KIRICI):** AN1'in `Kurucu için iki kayıt var. Birinde kurtarıcı, ötekinde kapıyı kilitleyen. İmzası kazınmış.` önerisi **91 karakter (>90 `MAX_DIALOGUE`) ve 3 cümle (>2 `MAX_SENTENCES`)** — hem `dialogue_lint_audit.gd` hem `story_fill_audit.gd` **FAIL** verir!
- **V1 onaylı önerisi:** Konuşmacı `Arşivci` kalsın; `:86` → `"Kurucu için iki kayıt var: birinde kurtarıcı, ötekinde kapıyı kilitleyen. İmza kazınmış."` (88 karakter ≤ 90, 2 cümle ≤ 2, doğal, lint-temiz.)

### AN1-050 · P1 → **KISMEN · P2** · `scripts/story/story_beat.gd:253-254`
- **Alıntı / satır doğrulaması:** `:253-254` birebir doğru.
- **Şüpheci inceleme (BAĞLAM HATASI):** AN1 alıntıyı `:254`'te kesip `"Soru-cevap bağlantısız"` demiş ama **hemen altındaki `:255` satırını okumamış:** `DialogueManager.say("Noroi", "Soruyu değiştirme. Kimi bekliyorsun?")`! Shilda'nın `:254`'te konuyu değiştirmesi kasıtlı kaçış ve Noroi bunu anında yakalıyor. Sorun sadece `"Bahçe işini bilir."` ifadesinin ayna odasında biraz tuhaf tınlaması. Ağırlık P2.
- **V1 onaylı önerisi:** `:254` → `"Çiçekleri boş ver. Sen yürüdün, yansıman da yürüdü."` (`:255 "Soruyu değiştirme."` ile çok daha doğal bağlanır.)

### AN1-056 · P1 → **GERÇEK · P1** · `scripts/story/final_sequence.gd:94`
- **Alıntı / satır doğrulaması:** Birebir doğru (`["Shilda", "Yıllarca sizi aradım; ölenler arasında ben de varım."]`).
- **Kanon incelemesi:** `torimon-v3-spec.md:1755`'te özgün satır `"Sizi yıllarca aradım. Burada mahsur kaldık. İnsanlar öldü. Ben..."` şeklindeymiş; kısaltılırken anlamı bozulup `"ölenler arasında ben de varım"` hâline gelmiş. O anda insana dönmüş Shilda için mantıksız.
- **AN1 önerisi değerlendirmesi:** AN1'in `Kayıtta ben de ölüyüm.` önerisi `mirrors_1927.json:34` ile (`çıkış yapmadı`, "ölü" değil) hafif çelişiyor.
- **V1 onaylı önerisi:** `"Yıllarca sizi aradım. İnsanlar öldü, ben burada kaldım."` (55 karakter, 2 cümle, `torimon-v3-spec.md:1755`'e sadık, sade ve çarpıcı.)

### AN1-057 · P1 → **GERÇEK · P1** · `scripts/story/final_sequence.gd:113, :121-122`
- **Alıntı / satır doğrulaması:** Birebir doğru (`:113` `İlk boyuttan çıkmanız beklediğimden uzun sürdü.`, `:121` `Biz sadece insanız; ne işimiz kalır?`, `:122` `Bölüm iki sizsiz açılmaz.`).
- **Kanon incelemesi (KRİTİK):**
  1. `:122` (`Bölüm iki sizsiz açılmaz.`) `torimon-v3-spec.md` §32'de YOK; karakter ağzından doğrudan dördüncü duvarı kıran meta replik. Kesin değiştirilmeli.
  2. `:113` (`İlk boyuttan çıkmanız...`) `torimon-v3-spec.md:1815`'ten birebir alınmış; ancak repo genelinde `\bboyut` grep'lendi ve oyun metninde `:113` öncesinde **bir kez bile geçmediği** doğrulandı! Üstelik bir saniye önce ekranda açılan 4 monitör (`final_sequence.gd:302`) `"BOYUT 01..04"` değil **`"BÖLGE 01..04"`** yazıyor (bkz. `V1-005`)!
  3. **AN1 ÖNERİSİ KANON TUZAĞI:** AN1'in `:113` için önerdiği `"İlk kattan çıkmanız uzun sürdü."` ifadesi `torimon-v3-spec.md` (§2, §32, §33: deney **boyutları** / `EXPERIMENTAL DOMAIN 01–04`) ana kurgusunu "bina katına" indirgeyip kanonu bozar!
- **V1 onaylı önerisi:**
  - `final_sequence.gd:302`: `"BÖLGE %02d"` → `"DENEY ALANI %02d"` veya `"BOYUT %02d"` (eğer `"BOYUT %02d"` seçilirse `:113` kanonla birebir uyumlu kalır; ekranda `BOYUT 01–04` görünürken X'in `"İlk boyuttan çıkmanız uzun sürdü."` demesi anında anlaşılır!).
  - `final_sequence.gd:121`: `["Noroi", "Artık gölge değiliz. Bizden ne istiyorsun?"]` (AN1 önerisi iyi ve doğal.)
  - `final_sequence.gd:122`: `["X", "Diğer kapılar sizsiz açılmaz."]` (Meta "Bölüm iki" kalkar, v3 kanonundaki çoklu boyut/kapı devamı korunur.)

### AN1-062 · P1 → **GERÇEK · P1** · `scripts/keeper/keeper_controller.gd:608-610`
- **Alıntı / satır doğrulaması:** Birebir doğru (`:610` `O zaman Çekirdek'e git. Birlikte mühürleyelim.`). `ending_manager.gd:30-39` doğrulandı: `weight & code & echo & !trusted` koşulunda bu dal canlı tetikleniyor.
- **İnceleme:** Kaldırılmış `GOOD_TRUST_SEAL` sonunun artığı; mevcut tek finalde (`final_sequence.gd`, `core_defense.gd:14`) mühür **kırılıyor**. Oyuncuyu doğrudan ters hedefe yönlendiriyor.
- **AN1 önerisi değerlendirmesi:** `:610` → `"O zaman Çekirdek'e git. Mührü birlikte kıralım."` — Net, doğal, `core_defense.gd:14` ile birebir uyumlu. **Onaylandı.**

### AN1-063 · P1 → **KISMEN · P2** · `scripts/keeper/keeper_controller.gd:653`
- **Alıntı / satır doğrulaması:** Birebir doğru (`Evet. Ama bu sefer yalnız değilim.`).
- **Şüpheci inceleme:** Tek başına bakıldığında doğal, kısa ve sahneye uygun bir Türkçe replik (P1 AI slop değil). Yalnızca `AN1-014` + `decay_greenhouse:31` + `mirrors_1927:11` ile aynı "yalnız değil" kalıbı 4. kez tekrarlandığı için P2 çeşitlendirme olarak değerlendirilmeli.
- **AN1 önerisi değerlendirmesi:** `"Evet. Bu sefer sen varsın."` — Daha sıcak, kısa ve tekrar kırıcı. **Onaylandı.**

### AN1-067 · P1 → **KISMEN · P2** · `scripts/story/campaign_objectives.gd:15` ↔ `scripts/autoload/puzzle_manager.gd:700-708`
- **Alıntı / satır doğrulaması:** İki alıntı da birebir doğru.
- **KRİTİK MEKANİK DOĞRULAMA (AN1 YÖNÜ TERS KURMUŞ):**
  - `scenes/rooms/experiment_cells.tscn:128`: Çıkış kapısı (`ForwardIntake`) `required_puzzle = &"experiment_cells_seen"` ister.
  - `scripts/story/story_beat.gd:194-196`:
    ```gdscript
    if ev.has("ev_cell_a") and ev.has("ev_cell_b"):
        PuzzleManager.mark_solved(&"experiment_cells_seen")
    ```
  - **GERÇEK DURUM:** Çıkış kapısı **C hücresini İSTEMİYOR!** Yalnız A ve B kayıtları okununca kapı açılıyor (`ev_cells_demo` / C hücresi lore bonusudur). Yani `campaign_objectives.gd:15` (`"Hücre A ve B kayıtlarını oku, kapıları ceset plakasıyla aç."`) **koda tam uyumludur ve oyuncu asla takılmaz!** Koda ters olan yer `puzzle_manager.gd:703,706,708`'dir (`"Üçüncü dikene iki kez dokun; son kaydı okuyunca çıkış açılır."` ve `"A, B ve C hücrelerindeki üç kaydı da oku; sağ kapı açılır."` — bkz. `V1-004`).
- **AN1 önerisi değerlendirmesi (LİNT KIRICI + YANLIŞ HEDEF):** AN1'in `campaign_objectives.gd:15` için önerdiği `"Üç hücrenin kaydını oku; kapıları dikende ölüp bedenini plakada bırakarak aç."` **77 karakterdir (>70 `MAX_HINT`) → `dialogue_lint_audit.gd` FAIL verir** ve üstelik kapı koşulunu yanlış anlatır!
- **V1 onaylı önerisi:** Kod değiştirilmiyorsa `campaign_objectives.gd:15` aynen kalsın; `puzzle_manager.gd:703,706,708` düzeltilsin:
  - `:703`: `"Üçüncü dikene iki kez dokun; C hücresindeki kaydı oku."`
  - `:706`: `"Hücre A ve B kayıtları okunmadan sağ kapı açılmaz."` *(aynı zamanda `AN1-074` 1. şahıs ses kaymasını da düzeltir!)*
  - `:708`: `"A ve B hücrelerindeki kayıtları oku; sağ kapı açılır."`

### AN1-068 · P1 → **KISMEN · P2** · `scripts/autoload/puzzle_manager.gd:411-413` ↔ `scenes/rooms/core_bloom_garden.tscn:27-29` ↔ `campaign_objectives.gd:34`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **KRİTİK MEKANİK & GÖRSEL DOĞRULAMA:**
  - `scenes/rooms/core_bloom_garden.tscn:41-65`: Üç düğümün adı `Step4` (`label = "Dört taç"`, `pips = 4`), `Step1` (`label = "Tek taç"`, `pips = 1`), `Step2` (`label = "İki taç"`, `pips = 2`), çözülen sıra `order = ["4", "1", "2"]`.
  - `scripts/world/sequence_step.gd:6, 62-68`: Her adım tek bir `red_flower.png` sprite'ı ve bunun üstünde **`pips` kadar (4, 1, 2) kırmızı nokta (`draw_circle`)** çizer! Yani sahnede gerçekten **nokta** çiziliyor, 4 ayrı çiçek değil; etkileşim etiketi de `"Dört taç / Tek taç / İki taç"` diyor.
  - Sonuç: `puzzle_manager.gd:412` (`"Taşlardaki noktaları say"`) görselle uyumlu; asıl görselle uyumsuz olan `core_bloom_garden.tscn:29` (`"taçlardaki çiçek sayısına göre"`). Oyuncu hem 4/1/2 noktayı hem `"Dört/Tek/İki taç"` etiketini hem de explicit ipucundaki `"sıra dört, bir, iki"` bilgisini gördüğü için **kilitlenmez**; ama `taş / taç / nokta / çiçek` kelimelerinin aynı bulmacada karışması gerçek bir P2 kafa karışıklığıdır.
  - **Audit uyarısı (`lore_canon_audit.gd:343-344`):** `puzzle_manager.gd:412` mutlaka `"en çok"` ve `"en az"` içermeli; `core_bloom_garden.tscn` içinde ise `"dört, bir, iki"` sayı sözcükleri geçmemeli (`CANON garden_hint`).
- **V1 onaylı önerisi:** Terimi "taçların üstündeki noktalar"da birleştir:
  - `puzzle_manager.gd:412`: `"Taçların üstündeki noktaları say: önce en çok, sonra en az, sonra kalan."` (`en çok`/`en az` korunur.)
  - `core_bloom_garden.tscn:29`: `"Shilda her ölüm için bir çiçek saklamış. Taçlar üstlerindeki nokta sayısına göre uyanıyor: önce en çok, sonra en az, sonra kalan."`

### AN1-080 · P1 → **GERÇEK · P1** · `scripts/ui/region_title_card.gd:9, :12`
- **Alıntı / satır doğrulaması:** Birebir doğru (`"Yazılı Günahlar"`, `"Son Karar"`).
- **İnceleme:** `core_choice` v0.10.1'de kaldırıldığı için Çekirdek bölgesine girerken ekranda büyük gotik kartla `"Son Karar"` çıkması doğrudan olmayan bir seçim vaat ediyor. `"Yazılı Günahlar"` da oyunda kurulmayan bir "günah" teması getiriyor.
- **AN1 önerisi değerlendirmesi:** `:9` `"Kazınmış Kayıtlar"` · `:12` `"Son Mühür"` — Kısa, somut, oyunun dünyasına tam oturuyor, sıfır AI kokusu. **Onaylandı.**

### AN1-082 · P1 → **KISMEN · P2** · `awakening_seal_echo_recall.gd:21-22`, `echo_manager.gd:55`, `code_seal_base.gd:80,:83`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **Şüpheci inceleme (MEKANİK YANLIŞ OKUMASI):** AN1, `same_life / past_life / unknown` dallarını "birbiriyle çelişen üç kaynak" sanmış ve `:83`'ü silmeyi önermiş. Oysa `game_state.gd:320` (`memory_code_reaction`) ve `controls_audit.gd:132-136` + `phase3_rooms_audit.gd:785-809` bu üç dalın oyunun temel hafıza mekaniği olduğunu doğrular: oyuncu kodu bu hayatta duyduysa (`same_life`), önceki hayatta duyup öldüyse (`past_life`), ya da oyunda hiç duymadan dışarıdan/eski kayıttan ezbere girdiyse (`unknown` → `foreign_memory_used = true`) Noroi farklı tepki verir!
- **Gerçek kısım:** (1) `echo_manager.gd:55`'te günlüğe `"Rüyamda gördüm: 3 — 1 — 4."` yazması hemen üstündeki `:49` (`Yarıktan kendi sesim geliyor`) ile gerçekten çelişiyor. (2) Üç dosyada `"ellerim biliyor"` tekrar ediyor ve `?!` abartılı.
- **V1 onaylı önerisi:** Üç dalı koruyarak yalnız tutarsız/abartılı ifadeleri düzelt:
  - `echo_manager.gd:55`: `"Yarıktan gelen ses: 3-1-4. Önceki bir ölümümden kalmış olmalı."`
  - `awakening_seal_echo_recall.gd:21-22`: `"Oyuğa bakınca aklıma üç hane geliyor: 3-1-4."` / `"Bunu ne zaman duydum, hatırlamıyorum."`
  - `code_seal_base.gd:80`: `"Bu şifreyi nereden biliyorum?"`
  - `code_seal_base.gd:83` (**SİLİNMEZ**, sadeleştirilir): `"Bunu hiç öğrenmedim. Parmaklarım kendiliğinden bastı."`

### AN1-085 · P1 → **KISMEN · P2** · `scripts/story/shilda_garden_trust.gd:26, :42`
- **Alıntı / satır doğrulaması (SATIR HATASI):** `:26` satırı `if trusted:` kodudur; `"Burada güvendesin. Çiçekler fısıldıyor."` satırı **`:27`**'dedir! (`:42` doğru.)
- **Bağlam hatası:** AN1 bu script'i "stage 1 Mesafeli" sanmış; oysa `shilda_garden_trust.gd` `decay_garden.tscn`'e (Perde 2 sonu, adın öğrenildiği ve güvenin kurulduğu **Stage 2 Merak** odasına) bağlıdır.
- **Gerçek kısım:** Yine de `"Çiçekler fısıldıyor."` ve `"Burada güven adım adım kazanılır."` klişe/kişisel gelişim dili taşıyor; P2.
- **AN1 önerisi değerlendirmesi:** AN1'in `"Burada kök tutmaz. Durabilirsin."` önerisi (`kök tutmaz` = bitki yetişmez) `:35` `"Kökler seni de çeker"` ile hafif uyumsuz.
- **V1 onaylı önerisi:** `:27` `"Burada kökler çekmez. Durabilirsin."` · `:42` `"Acele ediyorsun. Kökler acele edeni çeker."`

### AN1-097 · P1 → **GERÇEK · P1** · `scenes/rooms/mirrors_shrine.tscn:75, :84`
- **Alıntı / satır doğrulaması:** Birebir doğru (`:75` `İki ad, bir mühür; Çekirdek'i ancak birlikte kapatırız.`, `:84` `Ona güvenirsen birlikte mühürlersiniz. Bağı koparırsan onu burada bırakırsın.`).
- **Kanon incelemesi:** Kaldırılmış `core_choice` / `SEVER_BOND` seçimini açıkça vaat ediyor ve iki kez finalin tersini ("kapatırız / mühürlersiniz") söylüyor. `AN1-062` ile birlikte en kritik eski-son artığı.
- **AN1 önerisi değerlendirmesi (HATA TESPİTİ):** AN1'in `:84` önerisindeki `"Kılıç kaldırırsan yine buraya dönersin."` gerçek oyun mekaniğine uymuyor (güvensiz oynasan bile finalde mühür yine kırılır, sadece `apart` kapanış satırı çıkar; döngü sonu yok!).
- **V1 onaylı önerisi:**
  - `:75`: `"Noroi|İki ad, bir mühür. Çekirdek'i ancak birlikte kırarız."`
  - `:84`: `"Yansıma|Ona güvenirsen mührü birlikte kırarsınız. Güvenmezsen o kapıdan tek yürürsün."` (82 karakter ≤ 90, 2 cümle, `together/apart` varyantıyla birebir uyumlu.)

### AN1-098 · P1 → **GERÇEK · P1** · `library_forbidden_wing.tscn:71` ↔ `core_memory_vault.tscn:34` ↔ `decay_catacombs.tscn:190`
- **Alıntı / satır doğrulaması:** Üç alıntı da birebir doğru.
- **KRİTİK KANON VE AUDİT İNCELEMESİ:**
  1. `library_forbidden_wing.tscn:71`: 1927 tarihli deney belgesinde `"Bekçi Shilda denekleri unutturacak, kayıtları tutacak"` yazması **iki yönlü çelişki** üretiyor: (a) 1927 kayıtlarında unvanı `"Araştırma Yardımcısı S."`, `"Bekçi"` unvanı gölge dönemine ait; (b) bütün oyunda Shilda hatırlatan/kayıt tutan kişi, "unutturan" değil (`unutturma` Çekirdek'in/X'in etkisi).
  2. `decay_catacombs.tscn:190`: `"Tesisi içeriden kilitleyeceğim. Kimse çıkmayacak. Ben de."` — konuşan belirsiz ve `torimon-v3-spec.md:106-108` (X dışarı çıktı) ile sürtüşüyor.
  3. **AN1'İN KRİTİK HATASI + AUDİT TUZAĞI:** `core_memory_vault.tscn:34` (`"Unutmayı yasaklayan kişi, tesisi kendi seçimiyle içeriden kilitledi."`) Shilda hakkında değil **X hakkındadır** — `lore_canon_audit.gd:272-278` (`CANON vault_irony`) bu satırda **`"kilit"` VE `"kendi"`** sözcüklerinin birlikte geçmesini zorunlu tutar! AN1'in önerdiği `"Ses|Tesisi içeriden kilitleyen kişi bir daha çıkmadı."` cümlesi `"kendi"` sözcüğünü sildiği için **`lore_canon_audit.gd` FAIL verir** ve üstelik X'in dışarı çıktığı kanonuyla çelişir!
- **V1 onaylı önerisi:**
  - `library_forbidden_wing.tscn:71` (2. eleman): `"Noroi|“Ek not: Deney başarısız olursa Araştırma Yardımcısı S. kayıtları tutacak.”"` (ve `:73` `evidence_body`: `"Yetkili imza: [kazınmış]. Deney başarısız olursa S. kayıtları tutacak."`)
  - `core_memory_vault.tscn:34` (ilgili segment, `CANON vault_irony` uyumlu!): `"Ses|Kurucu, tesisi kendi seçimiyle içeriden kilitledi."` (Hem `"kilit"` hem `"kendi"` korunur, Shilda ile karışmaz!)
  - `decay_catacombs.tscn:190` (3. eleman): `"Noroi|“Tesisi içeriden kilitleyeceğim. Kimse dışarı çıkmayacak.”"` (`Ben de.` çıkarılınca X'in yönetici çıkışıyla çelişki kalkar.)

### AN1-099 · P1 → **GERÇEK · P1** · `scenes/rooms/mirrors_labyrinth.tscn:49` ↔ `scenes/rooms/experiment_intake.tscn:171`
- **Alıntı / satır doğrulaması:** Birebir doğru.
- **İnceleme:** `"otuzuncu sen"` başka bir denek değil, Noroi'nin önceki bir döngüsüdür (dolayısıyla `Denek 14` ile değil, sabit `"on iki ölüm"` ve canlı ölüm sayısıyla çatışır). Asıl güçlü yakalama 2. cümlede: `"Mühürlerin kapandığı günü hatırlıyorum."` — 1995'te gelen Noroi'nin bir kopyası 1927 gecesini hatırlayamaz!
- **AN1 önerisi değerlendirmesi:** `"Yansıma|Ben bir önceki döngüdeki sendim. Buraya kadar geldim, sonra yine uyandım."` — Doğal, 77 karakter ≤ 90, 2 cümle, anakronizmi ve sabit sayıyı tek hamlede çözüyor. **Onaylandı.**

### AN1-100 · P1 → **GERÇEK · P2** · `core_last_record.tscn:180`, `experiment_twin_lab.tscn:158`, `library_archive_vault.tscn:161`, `library_forbidden_wing.tscn:121`
- **Alıntı / satır doğrulaması:** 4 alıntı da satırında doğru; ancak AN1'in açıklaması küçük bir hata içeriyor: `library_forbidden_wing.tscn:121` bir kasa ödülü değil `NookRecord` (`Gizli Defter`) ve `"biri hatırlasın"` değil `"O gün yalnız kalmam"` diyor.
- **Gerçek kısım + ek bulgu (`V1-006`):** İlk üç derin oda ödülü gerçekten aynı `"biri hatırlasın / unutmayacağım"` kapanışını tekrar ediyor — üstelik `core_last_record.tscn:180` (`X'in Son Notu`) bu duygusal sloganı soğukkanlı **X'in ağzına** koyuyor! Ağırlık P2 (X ses sızıntısı hariç stil tekrarı).
- **V1 onaylı önerisi:** AN1'in `core_last_record.tscn:180` önerisi (`"Denek 14'ün adı kazınmadı. Ben kazımadım."`) X'in notuna uymuyor. Bunun yerine:
  - `core_last_record.tscn:180`: `"Her şeyi kaydettim; bırakmadım, izledim. Denek 14 döngüden çıkmadan dosya kapanmaz."` (X'in klinik sesi!)
  - `experiment_twin_lab.tscn:158`: `"Denek 14 ek sayfası: tartı, kesim, dosya. Altta el yazısı: tartı 14'te iki kez ölçtü, ikincisi doğruydu."`

### AN1-101 · P1 → **GERÇEK · P2** · 6 NookRecord Shilda tepkisi
- **Alıntı / satır doğrulaması:** 6 dosya ve satır numarası doğru (`decay_catacombs:231`, `decay_cistern:219`, `experiment_cells:563`, `experiment_observation:101`, `library_hall:429`, `library_forbidden_wing:121`). Küçük not: AN1 6 dosya sayıp 5'ini alıntılamış; atladığı `decay_catacombs.tscn:231` (`Shilda|Çiçek, elim kıpırdadı. Bunu nereden biliyorum?`) aslında kalıbı kıran kırık-hafıza tepkisi olarak **iyi** bir satır!
- **İnceleme:** Diğer 5 NookRecord gerçekten aynı 2 cümlelik Shilda içgörü şablonunu tekrarlıyor; üslup cilası P2. *(Not: Aynı satırların 3'ünde AN1'in kaçırdığı silinmiş `"Çizginin ardında"` hatası var → bkz. `V1-002`!)*
- **AN1 önerisi değerlendirmesi:** `experiment_cells.tscn:563` → `Shilda|…Bu benim el yazım.` ve `experiment_observation.tscn:101` Shilda tepkisini kaldırmak (sessizlik bırakmak) gayet sade ve AI kokusuz. (`story_fill_audit` alt sınırını tehdit etmez, `backtrack_nooks_audit` Shilda satırı şart koşmaz.) **Onaylandı.**

### AN1-102 · P1 → **GERÇEK · P2** · 6 `repeat_line` aforizması
- **Alıntı / satır doğrulaması:** 6 dosya/satır da birebir doğru (`decay_greenhouse:166,176`, `decay_vines:461`, `mirrors_gallery:145`, `library_reading_cell:50`, `library_upper_stacks:84`).
- **İnceleme:** Her biri önceki diyalog setini özetleyen `repeat_line` ama topluca bakıldığında "nesne + bilgece son cümle" AI şablonu belirgin. Ağırlık P2.
- **AN1 önerisi değerlendirmesi:** Somut ayrıntıyı tutup bilgece yorumu atmak (`Kökler camı çatlatmış.`, `Sarmaşık çiçeğin sapına dolanmış.`, `Çatlaklar bir yüz oluşturuyor.`, `Kuru çiçek. Sapı bir iple bağlanmış.`) çok temiz; ayrıca `decay_greenhouse:176` → `Noroi|Camın öbür tarafında kırmızı yapraklar var.` ve `library_upper_stacks:84` → `Noroi|Üst raflarda tozdan çok mürekkep kokusu var.` eklenmeli. **Onaylandı.**

### AN1-106 · P1 → **GERÇEK · P1** · `scenes/rooms/library_archive_vault.tscn:123` ve `:91`
- **Alıntı / satır doğrulaması:** Birebir doğru (`:123` `raflar tarih sırasıyla çalınır.`, `:91` `Kayıt Kasım'da kapatıldı, Son iş Temmuz'da düzeltildi.`).
- **İnceleme:** `"raflar tarih sırasıyla çalınır"` açıkça `awakening_bellroom` ("çanlar sırayla çalınır") kopyala-yapıştır artığı; oyuncunun bulmaca kanıtında okuduğu en bariz fiil hatası. `:91`'de de virgülden sonra `"Son iş"` yazım hatası gibi duruyor. Oyuncuyu kilitlemez (rafların etiketi açık ve `:121` `"ilk açılır"` diyor), ama bulmaca ipucunda kesin P1 hata.
- **AN1 önerisi değerlendirmesi:** `:123` `Üç ad: Mühür, Kayıt, Son. Kadranlar bu sırayla ay ister; raflar tarih sırasıyla açılır.` (`campaign_objectives:47` ve `:121` ile `"açılır"` fiili tam uyumlu, `"çekilir"` de olur) · `:91` `Kayıt Kasım'da kapatıldı; «Son» işi Temmuz'da düzeltildi. Sıra ayların akışıdır.` — Doğal, net, sıfır AI kokusu. **Onaylandı.**

### AN1-130 · P1 → **GERÇEK · P2** · `README.md:41`
- **Alıntı / satır doğrulaması:** Birebir doğru (`ölümün bir ceza değil, **dünyayı değiştiren bir bulmaca aracına** dönüştüğü karanlık gotik bir 2D aksiyon-gizem oyunudur.`).
- **İnceleme:** `"X bir ceza değil, Y'ye dönüştüğü"` en tanınan LLM pazarlama kalıplarından biri; etiket yığını da gerçek. Oyun içi olmadığı için ağırlık P2.
- **AN1 önerisi değerlendirmesi:** `**THE ROOM REMEMBERS**, ölüp geride bıraktığın bedenlerle bulmaca çözdüğün 2D bir aksiyon-gizem oyunu.` — Çok daha doğrudan ve inandırıcı. **Onaylandı.**

---

## 7. AN1'in Kaçırdığı Yeni Bulgular (`V1-001` – `V1-007`)

### V1-001 · P1 · Zaman Çizelgesi Çelişkisi · `data/dialogue/experiment_intake.json:37-39`
- **Alıntı:** `@shilda: Kimse görmesin diye arka yüze çizdim.` / `Noroi: Neden saklıyorsun? Çiçek koymak suç mu?` / `@shilda: Burada her şey suçtu. Özellikle sana iyi davranmak.`
- **Neden sorun:** `AN1-001` ile aynı 1927↔1995 çökmesi. Noroi'nin kabul formu **1995**'e ait — X 1927'de gittikten ve tesis harabeye döndükten 68 yıl sonra! 1995'te arka yüze çizim yaparken Shilda'yı görecek veya "sana iyi davranmayı suç sayacak" kimse tesiste yoktu.
- **Onaylı yeni metin:** `:37` `@shilda: Ön yüz kayıt içindi. Arkaya ben çizdim.` / `:38` `Noroi: Neden arka yüze?` / `:39` `@shilda: Eski alışkanlık. Burada her şey kayıt altındaydı.`

### V1-002 · P1 · Silinmiş Bariyere Atıf · `decay_cistern.tscn:219`, `experiment_observation.tscn:101`, `library_forbidden_wing.tscn:121`, `mirrors_inverse_hall.tscn:119,121`
- **Alıntı:** `"Noroi|Çizginin ardında suya düşmemiş bir kâğıt..."` · `"Noroi|Çizginin ardında bir not..."` · `"Noroi|Çizginin ardında gizli bir defter..."` · `"Noroi|Çizgiyi geçmeden aynalar ışımaz."`
- **Neden sorun:** v1.20.6'da (`PROGRESS.md:69-70`, `backtrack_nooks_audit.gd:2-4`) yetenekten önceki 7 odadan `NookLine` ve `mirrors_inverse_hall`'dan `InverseStripe` kırmızı çizgileri **kaldırıldı** (`PROGRESS.md:70`: *"Lore metinleri kırmızı çizgi/damar anmayacak biçimde yeniden yazıldı"*). AN1 bu 3 NookRecord'u `AN1-101`'de alıntıladığı halde, hâlâ odada olmayan `"Çizgi"`ye atıf yapıldığını kaçırmış. Özellikle `mirrors_inverse_hall.tscn:119,121` ("Çizgiyi geçmeden aynalar ışımaz") oyuncunun odada olmayan bir çizgi aramasına yol açar.
- **Onaylı yeni metin:**
  - `decay_cistern.tscn:219` (1. eleman): `"Noroi|Duvar dibinde suya düşmemiş bir kâğıt: “Pompa kapatıldı, 1927.”"`
  - `experiment_observation.tscn:101` (1. eleman): `"Noroi|Camın ötesinde bir not: “Bugün biri cama el koydu. Ben değildim.”"`
  - `library_forbidden_wing.tscn:121` (1. eleman): `"Noroi|Rafın ötesinde gizli bir defter: “Yasak kitapları okudum, hepsini.”"`
  - `mirrors_inverse_hall.tscn:119` (2. eleman): `"Noroi|Salonun sonundaki taşa basmadan aynalar ışımaz."`
  - `mirrors_inverse_hall.tscn:121`: `"Üç adım: Ayna, Yansıma, Gölge. Salonun sonundaki taşa basmadan aynalar ışımaz."`

### V1-003 · P1 · Shilda'nın Kendiyle Çelişmesi · `experiment_intake.json:10` ↔ `experiment_observation.json:33`
- **Alıntı:** `experiment_intake.json:9-10`: `Kayıtta «kendi isteğiyle» yazıyor, imzalı. Bunu neden yaptım?` → `@shilda: Bilmiyorum. Yanındaydım, gitmeni istemedim.` ↔ `experiment_observation.json:33`: `@shilda: Geldin. Bir sebebin vardı ve o sebebi ben biliyorum.`
- **Neden sorun:** AN1-005 sözün ödenmediğini gördü ama Shilda'nın bir önceki ana odada aynı soruya zaten `"Bilmiyorum"` diye cevap verdiğini kaçırdı. `AN1-005` düzeltmesiyle birlikte çözülmeli.

### V1-004 · P1 · İpucu-Kod Uyuşmazlığı (AN1-067'nin Gerçek Yönü) · `scripts/autoload/puzzle_manager.gd:703,706,708` ↔ `scripts/story/story_beat.gd:194-196`
- **Alıntı:** `puzzle_manager.gd:703`: `"Üçüncü dikene iki kez dokun; son kaydı okuyunca çıkış açılır."` · `:708`: `"A, B ve C hücrelerindeki üç kaydı da oku; sağ kapı açılır."`
- **Neden sorun:** `story_beat.gd:194-196` çıkış kapısını (`experiment_cells_seen`) yalnız `ev_cell_a` ve `ev_cell_b` ile açıyor. İpucu paneli çıkış için C'nin de zorunlu olduğunu söyleyerek hem kodla hem `campaign_objectives.gd:15` ile çelişiyor. (`AN1-067` altında onaylı düzeltme verildi.)

### V1-005 · P1 · Final Ekran Etiketi vs X Repliği Uyuşmazlığı · `scripts/story/final_sequence.gd:302` ↔ `:113`
- **Alıntı:** `:302` `label.text = "BÖLGE %02d" % (i + 1)` ↔ `:113` `X: İlk boyuttan çıkmanız beklediğimden uzun sürdü.`
- **Neden sorun:** Oyunda `"BÖLGE"` mevcut tesisin 6 bölgesini (Uyanış, Çürüme…) anlatır. Finalde 4 ayrı deney boyutu (`EXPERIMENTAL DOMAIN 01–04`) açılırken ekranlarda `"BÖLGE 01–04"` yazması, bir saniye sonra X'in `"İlk boyuttan"` demesiyle hem terminolojik hem görsel kopukluk yaratıyor.
- **Onaylı yeni metin:** `final_sequence.gd:302`: `label.text = "BOYUT %02d" % (i + 1)` (v3 spec §32 ile tam uyumlu; `:113` de bununla anında anlam kazanır).

### V1-006 · P2 · X Karakter Sesi Sızıntısı · `scenes/rooms/core_last_record.tscn:179-180`
- **Alıntı:** `evidence_title = "X'in Son Notu"` · `evidence_body = "Her şeyi kaydettim; bırakmadım, izledim. Son satır: kayıt açık kalsın, biri hatırlasın."`
- **Neden sorun:** AN1-100 bunu tekrar listesine koydu ama asıl kırığı kaçırdı: `"biri hatırlasın"` Shilda'nın duygusal teması; insanları "veri" gören soğukkanlı X'in kendi son notuna bunu yazması karakter sesini kırıyor. (`AN1-100` altında onaylı düzeltme verildi.)

### V1-007 · P2 · Sabit "12 Ölüm" 4 Dosyada Dağınık + Canlı Sayaç Çakışması · `story_beat.gd:264`, `experiment_observation.json:6,13`, `mirrors_gallery.json:26-31`, `mirrors_gallery.tscn:155` vs `room_polish.gd:151`
- **Alıntı:** 4 dosyada sabit `"on iki ölüm / on ikinci uyanış / 12"`, aynı odada canlı `Beden: %d` (`room_polish.gd:151`).
- **Neden sorun:** AN1, `AN1-042`'de 12 sayısını "tutarlı" deyip `AN1-112`'de tek satırlık hızlı düzeltme olarak listeledi. Yalnız `mirrors_gallery.tscn:155`'i değiştirmek öteki 3 dosyayla çelişki yaratır. Çözüm ya 4 dosyada birden sayıyı kaldırmak ya da 12'nin oyuncunun uyanışından *önceki* kayıtlı döngüler olduğunu açıkça belirtmektir (ör. `mirrors_gallery.json:26`: `"Camların altında eski bir sayı kazınmış: 12."`).

---

## 8. Onaylı Düzeltme Listesi

> Aşağıdaki tüm onaylı yeni metinler şu teknik kurallara göre süzülmüştür:
> `dialogue_lint_audit.gd` (`MAX_DIALOGUE ≤ 90`, `MAX_HINT ≤ 70`, `...` yerine `…`, `hatıra`/`bellek` yasak, yalnız `KNOWN_SPEAKERS`), `story_fill_audit.gd` (`MAX_SENTENCES ≤ 2`, yinelenen satır yok), `lore_canon_audit.gd` (`CANON vault_irony`, `CANON garden_hint`, `CANON shilda_human_late`, `CANON x_name_late`, `CANON intake_flower_owner`).

### A. Öncelikli Düzeltmeler (Onaylı P0 ve P1 + V1 P1)

| ID | Dosya:Satır | Eski Metin | Onaylı Yeni Metin |
|---|---|---|---|
| AN1-001 (P0) | `data/dialogue/experiment_intake.json:21` | `Gölge olmadan önce katlamıştım.` | `Gölgeyken de katlanır. Uzun sürer, o kadar.` |
| V1-001 (P1) | `data/dialogue/experiment_intake.json:37-39` | `Kimse görmesin diye arka yüze çizdim.` / `Neden saklıyorsun? Çiçek koymak suç mu?` / `Burada her şey suçtu. Özellikle sana iyi davranmak.` | `Ön yüz kayıt içindi. Arkaya ben çizdim.` / `Neden arka yüze?` / `Eski alışkanlık. Burada her şey kayıt altındaydı.` |
| AN1-002 (P1) | `data/dialogue/library_clockroom.json:36-37` | `Bu sensin.` / `Bir zamanlar. Daha fazlasını sorma, yakında kendin göreceksin.` | `Bu kadın kim?` / `Artık kimse değil. Yürü.` |
| AN1-005 + V1-003 (P1) | `data/dialogue/experiment_observation.json:33-35` | `Geldin. Bir sebebin vardı ve o sebebi ben biliyorum.` / `Söyle o zaman.` / `Henüz değil, ama söyleyeceğim. Söz.` | `Geldin. Nedenini bana hiç söylemedin.` / `Sen de mi bilmiyorsun?` / `Bilseydim saklamazdım.` |
| AN1-005 (P1) | `data/dialogue/mirrors_shrine.json:10` | `Ederim. Bu kez sen sormadan anlatırım.` | `Ederim. Bildiğim kadarını anlatırım.` |
| AN1-006 (P1) | `data/dialogue/experiment_cells.json:6-8` | `Burası kaçanların değil, kalamayanların hücreleriydi.` / `Fark yok sanki. Kalamayan da kaçamıyor.` / `Fark var: kaçamayan hâlâ uğraşıyor, sen de uğraşmayı bırakmadın.` | `Bunlar ölenlerin hücreleri. Kaçan olmadı.` / `Ben de kaçamadım.` / `Ama hâlâ deniyorsun. Onlar bırakmıştı.` |
| AN1-009 (P1) | `data/dialogue/core_threshold.json:8-10` | `Bizi birbirimize bağlıyor. Kırarsak ikimiz de dağılırız.` / `O zaman kırmadan geçeriz. Bir yolu vardır.` / `Vardır. Yan yana yürürsek.` | `Bu taş değil, içerideki mühür bağlıyor bizi. Onu kırmadan çıkamayız.` / `O zaman içeri girelim.` / `Önce bu eşiği geç.` |
| AN1-010 (P1) | `data/dialogue/core_ascent.json:7-8` | `Ruh Kesimi mührü açar. Gölge Atılması perdeden geçirir.` / `İkisi de sende kalsın. Son mührü ben tutarım.` | `İki güç de bende. Geçebilirim.` / `İyi. Yukarıda seni bekliyorum.` |
| AN1-014 (P1) | `data/dialogue/core_bloom_garden.json:8-9` | `@shilda: Sen onları fark edince ben de ilk kez fark edildim.` / `Noroi: Demek ikimiz de buradayız. Artık yalnız değiliz.` | `@shilda: Benden başka bakan olmadı. Sen bakınca şaşırdım.` / `Noroi: Hepsi hâlâ canlı. İyi bakmışsın.` |
| AN1-021 (P1) | `data/dialogue/decay_greenhouse.json:29-32` | `Ölsem de buraya dönüyorum. Seni bulmak için mi?` / `Yolun buraya çıkıyor çünkü ben buradayım. Başka türlü olamazdı.` / `Yalnız hissetmediğimi söylemek istedim.` / `Bunu bana söyleme. Alışırım.` | `Hep buraya dönüyorum.` / `Yol buraya çıkıyor. Benim suçum değil.` / `En azından burada biri var.` / `Alışma. İleride işin zorlaşacak.` |
| AN1-023 (P1) | `data/dialogue/decay_shilda_wall.json:6` | `Beni gözlüyorsun. Bu duvarı aşmak kolay olmayacak.` | `O izler benim. Buradan geçmene izin vermem.` |
| AN1-034 (P1) | `data/dialogue/library_reading_cell.json:8,11,18,23` | `Son çentik 1927 gecesine ait, sonrası boşluk.` / `Bekleyen biriydi sanki. Kimin geleceğini bilmeden saymış.` / `Gizlice mum getiren, biraz da umut getirmiş olmalı.` / `Kimin yazdığını bilmiyorum. Ama saymak onun için dua gibi olmuş.` | `Son çentiğin yanına bir yıl kazınmış: 1927.` / `Birinin gelmesini beklemiş olmalı.` / `Karanlıkta bile saymayı bırakmamış.` / `Kim yazdıysa, biri gelsin istemiş.` |
| AN1-045 (P1) | `scripts/story/story_beat.gd:98` | `Sayısız kişi bu yere girmiş. Hepsinin kaydında imza kazınmış. En sonda bir yıl var: 1995.` | `Birçok kişi bu yere girmiş. Hepsinin kaydında imza kazınmış. En sonda bir yıl var: 1995.` |
| AN1-045 (P1) | `data/dialogue/experiment_intake.json:26` | `Kabul defterinde on üç satır dolu. On dördüncüsü benim.` | `Bu kabul defterinde on üç satır dolu. On dördüncüsü benim.` |
| AN1-046 (P1) | `scripts/story/story_beat.gd:86` | `Bir kayda göre kurtarıcı, ötekine göre kapıyı kilitleyen. İmza kazınmış.` | `Kurucu için iki kayıt var: birinde kurtarıcı, ötekinde kapıyı kilitleyen. İmza kazınmış.` *(konuşmacı `Arşivci` kalır; 88 karakter, 2 cümle)* |
| AN1-056 (P1) | `scripts/story/final_sequence.gd:94` | `Yıllarca sizi aradım; ölenler arasında ben de varım.` | `Yıllarca sizi aradım. İnsanlar öldü, ben burada kaldım.` |
| AN1-057 + V1-005 (P1) | `scripts/story/final_sequence.gd:302` | `label.text = "BÖLGE %02d" % (i + 1)` | `label.text = "BOYUT %02d" % (i + 1)` |
| AN1-057 (P1) | `scripts/story/final_sequence.gd:121-122` | `Biz sadece insanız; ne işimiz kalır?` / `Bölüm iki sizsiz açılmaz.` | `Artık gölge değiliz. Bizden ne istiyorsun?` / `Diğer kapılar sizsiz açılmaz.` |
| AN1-062 (P1) | `scripts/keeper/keeper_controller.gd:610` | `O zaman Çekirdek'e git. Birlikte mühürleyelim.` | `O zaman Çekirdek'e git. Mührü birlikte kıralım.` |
| AN1-080 (P1) | `scripts/ui/region_title_card.gd:9,12` | `"sub": "Yazılı Günahlar"` / `"sub": "Son Karar"` | `"sub": "Kazınmış Kayıtlar"` / `"sub": "Son Mühür"` |
| AN1-097 (P1) | `scenes/rooms/mirrors_shrine.tscn:75` | `Noroi\|İki ad, bir mühür; Çekirdek'i ancak birlikte kapatırız.` | `Noroi\|İki ad, bir mühür. Çekirdek'i ancak birlikte kırarız.` |
| AN1-097 (P1) | `scenes/rooms/mirrors_shrine.tscn:84` | `Yansıma\|Ona güvenirsen birlikte mühürlersiniz. Bağı koparırsan onu burada bırakırsın.` | `Yansıma\|Ona güvenirsen mührü birlikte kırarsınız. Güvenmezsen o kapıdan tek yürürsün.` |
| AN1-098 (P1) | `scenes/rooms/library_forbidden_wing.tscn:71,73` | `“Ek not: Deney başarısız olursa Bekçi Shilda denekleri unutturacak, kayıtları tutacak.”` / `Yetkili imza: [kazınmış]. Deney başarısız olursa Shilda denekleri unutturacak, kayıtları tutacak.` | `“Ek not: Deney başarısız olursa Araştırma Yardımcısı S. kayıtları tutacak.”` / `Yetkili imza: [kazınmış]. Deney başarısız olursa S. kayıtları tutacak.` |
| AN1-098 (P1) | `scenes/rooms/core_memory_vault.tscn:34` | `Ses\|Unutmayı yasaklayan kişi, tesisi kendi seçimiyle içeriden kilitledi.` | `Ses\|Kurucu, tesisi kendi seçimiyle içeriden kilitledi.` *(`CANON vault_irony` için "kendi" + "kilit" korunur)* |
| AN1-098 (P1) | `scenes/rooms/decay_catacombs.tscn:190` | `Noroi\|“Tesisi içeriden kilitleyeceğim. Kimse çıkmayacak. Ben de.”` | `Noroi\|“Tesisi içeriden kilitleyeceğim. Kimse dışarı çıkmayacak.”` |
| AN1-099 (P1) | `scenes/rooms/mirrors_labyrinth.tscn:49` | `Yansıma\|Ben otuzuncu sendim. Mühürlerin kapandığı günü hatırlıyorum.` | `Yansıma\|Ben bir önceki döngüdeki sendim. Buraya kadar geldim, sonra yine uyandım.` |
| AN1-106 (P1) | `scenes/rooms/library_archive_vault.tscn:91,123` | `Kayıt Kasım'da kapatıldı, Son iş Temmuz'da düzeltildi. Sıra ayların akışıdır.` / `Üç ad: Mühür, Kayıt, Son. Kadranlar bu sırayla ay ister; raflar tarih sırasıyla çalınır.` | `Kayıt Kasım'da kapatıldı; «Son» işi Temmuz'da düzeltildi. Sıra ayların akışıdır.` / `Üç ad: Mühür, Kayıt, Son. Kadranlar bu sırayla ay ister; raflar tarih sırasıyla açılır.` |
| V1-002 (P1) | `scenes/rooms/decay_cistern.tscn:219` | `Noroi\|Çizginin ardında suya düşmemiş bir kâğıt: “Pompa kapatıldı, 1927.”` | `Noroi\|Duvar dibinde suya düşmemiş bir kâğıt: “Pompa kapatıldı, 1927.”` |
| V1-002 (P1) | `scenes/rooms/experiment_observation.tscn:101` | `Noroi\|Çizginin ardında bir not: “Bugün biri cama el koydu. Ben değildim.”` | `Noroi\|Camın ötesinde bir not: “Bugün biri cama el koydu. Ben değildim.”` |
| V1-002 (P1) | `scenes/rooms/library_forbidden_wing.tscn:121` | `Noroi\|Çizginin ardında gizli bir defter: “Yasak kitapları okudum, hepsini.”` | `Noroi\|Rafın ötesinde gizli bir defter: “Yasak kitapları okudum, hepsini.”` |
| V1-002 (P1) | `scenes/rooms/mirrors_inverse_hall.tscn:119,121` | `Noroi\|Çizgiyi geçmeden aynalar ışımaz.` / `Üç adım: Ayna, Yansıma, Gölge. Çizgiyi geçmeden aynalar ışımaz.` | `Noroi\|Salonun sonundaki taşa basmadan aynalar ışımaz.` / `Üç adım: Ayna, Yansıma, Gölge. Salonun sonundaki taşa basmadan aynalar ışımaz.` |
| AN1-067 + V1-004 (P1→P2) | `scripts/autoload/puzzle_manager.gd:703,706,708` | `Üçüncü dikene iki kez dokun; son kaydı okuyunca çıkış açılır.` / `Üç hücrenin kayıtlarını incelemeden ilerleyemem.` / `A, B ve C hücrelerindeki üç kaydı da oku; sağ kapı açılır.` | `Üçüncü dikene iki kez dokun; C hücresindeki kaydı oku.` / `Hücre A ve B kayıtları okunmadan sağ kapı açılmaz.` / `A ve B hücrelerindeki kayıtları oku; sağ kapı açılır.` *(not: `campaign_objectives.gd:15` zaten koda uyumlu)* |

### B. Onaylı İkinci Öncelik Düzeltmeler (Düşürülen P1→P2 + Doğrulanan P2 Örneklem + V1 P2)

| ID | Dosya:Satır | Eski Metin | Onaylı Yeni Metin |
|---|---|---|---|
| AN1-003 (P2) | `data/dialogue/experiment_observation.json:18` | `Masada biri oturmuş gibi bir iz var. Yüzü yok.` | `Masanın önünde biri dikilmiş gibi bir iz var. Yüzü yok.` |
| AN1-012 (P2) | `data/dialogue/core_ascent.json:20` | `Çekirdeğe yaklaşıyoruz. Her basamak bir unutuşa denk geliyor.` | `Çekirdeğe yaklaşıyoruz. Ses bu yüzden değişiyor.` |
| AN1-013 (P2) | `data/dialogue/core_ascent.json:22` | `O zaman konuş. Ben sana tutunurum, sen de sözlere.` | `O zaman konuş. Sesini duyduğum sürece buradasın.` |
| AN1-015 (P2) | `data/dialogue/core_memory_vault.json:9-10` | `O yüzü birlikte bulacağız.` / `Bulacağız. Bu kelimeyi söylemeyi özlemişim.` | `Belki kasada yazıyordur.` / `Yazmaz. Kendini hiç yazmadı.` |
| AN1-017 + AN1-018 (P2) | `data/dialogue/experiment_intake.json:31-32` | `Bu iltifat mı, yoksa lanet mi?` / `İkisi de. Burada çoğu şey öyle.` | `Bunu övgü diye mi söylüyorsun?` / `Hayır. Öyle olduğu için.` |
| AN1-018 (P2) | `data/dialogue/experiment_cells.json:9-10` | `Bunu iltifat sayıyorum.` / `Öyle olsun. Saymak sana kalmış.` | `Bunu teselli diye mi söyledin?` / `Hayır. Sadece gördüğümü söyledim.` |
| AN1-019 (P2) | `data/dialogue/decay_cistern.json:21` | `Aramak seni hâlâ sen yapıyor. Silinmeyen tek şey bu.` | `En azından arıyorsun. Çoğu onu da bıraktı.` |
| AN1-020 (P2) | `data/dialogue/decay_greenhouse.json:20` | `Işığa girersem sönerim. Bana kalan tek yer kenar.` | `Işık bana iyi gelmiyor. Kenarda dururum.` *(`:22` korunur)* |
| AN1-022 (P2) | `data/dialogue/decay_greenhouse.json:12` | `Duvarın ötesinde benden kaçacaksın. Şimdilik değil.` | `İlerideki duvarda beni aşman gerekecek. Şimdilik yürü.` |
| AN1-024 (P2) | `data/dialogue/awakening_balcony.json:7-8` | `Sanki bir şey söylemek istiyorsun ama söylemiyorsun.` / `Yanlış anladın. Burada seslenecek kimse yok.` | `Bir şey diyecek gibisin.` / `Demeyeceğim. Aşağıya bakma.` |
| AN1-026 (P2) | `data/dialogue/awakening_vigil.json:18` | `Sen kimsin? Buranın mısın, yoksa benim gibi sonradan gelen mi?` | `Burada mı yaşıyorsun, yoksa sen de mi sonradan geldin?` |
| AN1-028 (P2) | `data/dialogue/decay_vines.json:6-9` | `Tutmakla boğmak arasındaki fark ince.` / `Bunu bilen biri gibi konuşuyorsun.` / `Bildiğimden değil, gördüğümden.` / `Görmek de bir şey.` | `Kökleri koparmaya çalışma. Daha sıkı sarar.` / `Sen mi ektin bunları?` / `Hayır. Kendiliğinden büyüdüler.` / `Çiçekler de mi?` |
| AN1-032 (P2) | `data/dialogue/experiment_observation.json:15,17` | `Hep. Her ölümünde adını fısıldadım, sen duymadın.` / `Ağlayamıyorum bile. Gölgenin gözü olmaz.` | `Hep. Her seferinde adını söyledim, duymadın.` / `Ağlayamıyorum bile. Gölge ağlamaz.` |
| AN1-039 (P2) | `data/dialogue/mirrors_1927.json:14-20` | `Geri dönün. Sizi izlemeye devam edeceğim.` … `Evet, yetki kaydındaki imza benim. Bana X deyin.` | `:16` `İzlemeye devam edeceğim.` · `:18` `Kayıt tutan görünmez.` · `:20` `X yeter.` |
| AN1-040 (P2) | `data/dialogue/mirrors_1927.json:23` | `Pencerede ay yok, ama oda aydınlık. Gece kendi ışığını taşıyor.` | `Ay yok ama oda aydınlık. Işık nereden geliyor?` |
| AN1-048 (P2) | `scripts/story/story_beat.gd:229` | `Seni unutturmak istediler. Ben hatırlamayı seçtim.` | `Dosyanı kazıdılar. Ben satırı ezberledim, söz vermiştim.` |
| AN1-050 (P2) | `scripts/story/story_beat.gd:254` | `Bahçe işini bilir. Sen yürüdün, yansıman da yürüdü.` | `Çiçekleri boş ver. Sen yürüdün, yansıman da yürüdü.` |
| AN1-063 (P2) | `scripts/keeper/keeper_controller.gd:653` | `Evet. Ama bu sefer yalnız değilim.` | `Evet. Bu sefer sen varsın.` |
| AN1-068 (P2) | `scripts/autoload/puzzle_manager.gd:412` | `Taşlardaki noktaları say: önce en çok, sonra en az, sonra kalan.` | `Taçların üstündeki noktaları say: önce en çok, sonra en az, sonra kalan.` |
| AN1-068 (P2) | `scenes/rooms/core_bloom_garden.tscn:29` | `Shilda her ölüm için bir çiçek saklamış. Taşlar taçlardaki çiçek sayısına göre uyanıyor: önce en çok, sonra en az, sonra kalan.` | `Shilda her ölüm için bir çiçek saklamış. Taçlar üstlerindeki nokta sayısına göre uyanıyor: önce en çok, sonra en az, sonra kalan.` |
| AN1-072 (P2) | `scripts/story/campaign_objectives.gd:9` | `Çiçeği al, kırık camda öl; çiçekli cesedin sarmaşığı yakar.` | `Çiçeği al, kırık camda öl; çiçekli ceset sarmaşığı yakar.` |
| AN1-079 (P2) | `scripts/autoload/puzzle_manager.gd:221` | `Karanlıkta yolu ölülerin ışığı gösterir.` | `Karanlıkta çiçekli ceset ışık verir.` |
| AN1-082 (P2) | `scripts/autoload/echo_manager.gd:55` | `Rüyamda gördüm: 3 — 1 — 4. Aklım bilmiyor ama ellerim biliyor.` | `Yarıktan gelen ses: 3-1-4. Önceki bir ölümümden kalmış olmalı.` |
| AN1-082 (P2) | `scripts/world/awakening_seal_echo_recall.gd:21-22` | `Oyuğa bakınca aklımda üç hane beliriyor: 3 — 1 — 4.` / `Bunu hiç duymadım, ama ellerim biliyor.` | `Oyuğa bakınca aklıma üç hane geliyor: 3-1-4.` / `Bunu ne zaman duydum, hatırlamıyorum.` |
| AN1-082 (P2) | `scripts/world/code_seal_base.gd:80,83` | `Ellerim bu şifreyi nereden biliyor?!` / `Zihnimde başka biri var. Parmaklarımı kim yönetiyor?!` | `Bu şifreyi nereden biliyorum?` / `Bunu hiç öğrenmedim. Parmaklarım kendiliğinden bastı.` |
| AN1-085 + AN1-086 (P2) | `scripts/story/shilda_garden_trust.gd:27,37-38,42` | `:27` `Burada güvendesin. Çiçekler fısıldıyor.` · `:37-38` `Seni dinliyorum. Çiçeklere zarar vermedim.` / `Fark ettim, aceleci değilsin. Sana inanmak istiyorum.` · `:42` `Acele ediyorsun. Burada güven adım adım kazanılır.` | `:27` `Burada kökler çekmez. Durabilirsin.` · `:37-38` `Çiçeklere dokunmadım.` / `Gördüm. Yavaş yürüyorsun, iyi.` · `:42` `Acele ediyorsun. Kökler acele edeni çeker.` |
| AN1-090 (P2) | `scripts/world/corpse.gd:509` | `Bir ses, bir dahaki sefere sağa bakma, dedi.` | `Bir ses, bir dahaki sefere yavaş yürü, dedi.` |
| AN1-092 (P2) | `scripts/story/page_order_puzzle.gd:152` | `O zaman neden sakladın?` | `Neden kopyasını tuttun?` |
| AN1-100 + V1-006 (P2) | `scenes/rooms/core_last_record.tscn:180` | `Her şeyi kaydettim; bırakmadım, izledim. Son satır: kayıt açık kalsın, biri hatırlasın.` | `Her şeyi kaydettim; bırakmadım, izledim. Denek 14 döngüden çıkmadan dosya kapanmaz.` |
| AN1-100 (P2) | `scenes/rooms/experiment_twin_lab.tscn:158` | `Denek 14 ek sayfası: tartı, kesim, dosya. Altta el yazısı: kayıt silinmeyecek, biri hatırlamak zorunda.` | `Denek 14 ek sayfası: tartı, kesim, dosya. Altta el yazısı: tartı 14'te iki kez ölçtü, ikincisi doğruydu.` |
| AN1-101 (P2) | `scenes/rooms/experiment_cells.tscn:563`, `experiment_observation.tscn:101` | `Shilda\|Yarım kalanları bitirmeyi severim. Bunu da bitirelim.` / `Shilda\|İzlemek de bir ortaklık. Bunu iyi bilirim.` | `Shilda\|…Bu benim el yazım.` / *(observation: Shilda tepkisini kaldır, sessizlik bırak)* |
| AN1-102 (P2) | `decay_greenhouse.tscn:166,176`, `decay_vines.tscn:461`, `mirrors_gallery.tscn:145`, `library_reading_cell.tscn:50`, `library_upper_stacks.tscn:84` | `…Burası bekleyerek büyümüş.` / `…Hep öyle olur.` / `…Boğmuyor, tutuyor.` / `…Üzgün, ama güzel.` / `…Biri buraya sevgiyle gelmiş.` / `…Çok yazılmış, az doğru.` | `Noroi\|Kökler camı çatlatmış.` / `Noroi\|Camın öbür tarafında kırmızı yapraklar var.` / `Noroi\|Sarmaşık çiçeğin sapına dolanmış.` / `Noroi\|Çatlaklar bir kadın yüzü oluşturuyor.` / `Noroi\|Kuru çiçek. Sapı bir iple bağlanmış.` / `Noroi\|Üst raflarda tozdan çok mürekkep kokusu var.` |
| AN1-110 (P2) | `scenes/rooms/library_upper_stacks.tscn:28` | `Arşivci\|Ciltlediğim kitaplar senin elinden geçti, gezgin.` / `Arşivci\|Kılıç bedenleri keser; mühürleri ancak ruh keser.` | `Arşivci\|Ciltlediğim kitaplar senin elinden geçti, on dört.` / `Arşivci\|Bu mühürler kılıçla açılmaz. Yasak kanatta başka bir güç var.` |
| AN1-111 (P2) | `scenes/rooms/library_forbidden_wing.tscn:49` | `Shilda\|(uzaktan) Diğer yarısı aynaların ardında.` | `Shilda\|Diğer yarısı aynaların ardında.` |
| AN1-114 (P2) | `experiment_twin_lab.tscn:199`, `decay_rootworks.tscn:341`, `mirrors_inverse_hall.tscn:193` | `Terazi bu kez hatayı affetmedi… İkiz deney sonunda tek ses oldu.` / `…bahçıvanın defteri sana güvendi.` / `Ayna sırayı tersten okudu ve seni tanıdı.` | `Terazi iki kez tarttı; ikisi de aynı çıktı.` / `Sıra bozulunca da kökler uyandı. Taş yerinde kaldı.` / `Ayna sırayı tersten okudu. Yansıma bu kez arkanda kaldı.` |
| AN1-124 (P2) | `scenes/rooms/awakening_bellroom.tscn:208` | `Çanlar sırasını değiştirince de çaldı. Nöbet, sıraya değil dinleyene bağlıymış.` | `Çanlar ters sırada da çaldı. Plakada ağırlık kaldıkça ses kesilmiyor.` |
| AN1-125 (P2) | `scenes/rooms/core_ascent.tscn:57,120` | `Son merdiven aynı anda yankıyı, iki yeteneği ve gölgenin tuttuğu mührü istiyor.` / `İki yetenek ve yankı birleşince gölge son mührü tuttu. Birlikte mühür odasına geçeriz.` | `Son merdiven Ruh Kesimi, Gölge Atılması ve yankıyı birlikte istiyor.` / `İki yetenek ve yankıyla kapı açıldı. Shilda ile mühür odasına geçeriz.` |
| AN1-130 (P2) | `README.md:41` | `**THE ROOM REMEMBERS**, ölümün bir ceza değil, **dünyayı değiştiren bir bulmaca aracına** dönüştüğü karanlık gotik bir 2D aksiyon-gizem oyunudur.` | `**THE ROOM REMEMBERS**, ölüp geride bıraktığın bedenlerle bulmaca çözdüğün 2D bir aksiyon-gizem oyunu.` |
| AN1-131 (P2) | `README.md:37` | `## 🕯️ Uyanıyorsun. Adın Yok. Duvarlar Seni Tanıyor.` | `## 🕯️ Uyanıyorsun. Saat durmuş. Duvarlar seni tanıyor.` |
| V1-007 (P2) | `mirrors_gallery.json:26` + `mirrors_gallery.tscn:155` | `Camların altında bir sayı kazınmış: 12.` / `On iki ölüm, her cama bir tane. Hepsini o sayıyormuş.` | `Camların altında eski bir sayı kazınmış: 12.` / `Senden önce on iki ölüm, her cama bir tane. Hepsini o saymış.` *(canlı `Beden: %d` sayacıyla uyumlu)* |
