# CANON SPINE 2026 — THE ROOM REMEMBERS, Bölüm I

> **Durum:** KİLİTLİ TASLAK (W2a · Lead Narrative Architect & Canon Designer) · 2026-12-13
> **Sürüm tabanı:** v1.20.9 (`project.godot` `config/version`)
> **Kapsam:** FA3-001…FA3-034 (`docs/qa/full-audit-2026-12/fa3_story.md`) + FA1 akış bulgularının hikâyeye değen kısmı.
> **Okuyucular:** Batch 3 `W2b-Flow` (kod/akış), Batch 4 `W2-Story` (metin), `W2-Verify` (audit + kabul).
> Bu belge **tek kanonik kaynak**tır. Bir uygulayıcı burada yazmayan bir hikâye kararına ihtiyaç duyarsa
> tahmin yürütmez; §6.4 "Açık sorular"a ekler ve orkestratöre sorar.

---

## §0 — Kullanım kuralları

### 0.1 Öncelik sırası (çelişkide üstteki kazanır)

1. CEO / `docs/qa/full-audit-2026-12/MASTER_FIX_PLAN.md` kararları
2. **Bu dosya (`CANON_SPINE_2026.md`)**
3. `docs/superpowers/specs/torimon-v3-spec.md` (özellikle §3 Shilda kimliği)
4. `docs/superpowers/specs/2026-11-11-uc-saatlik-hikaye-design.md`
5. FA3 bulgularındaki "Önerilen yeni metin" satırları (bu dosya onları seçip düzeltti; doğrudan kopyalama)

### 0.2 Sahiplik

| Ekip | Dokunur | Dokunmaz |
|---|---|---|
| **W2b-Flow** (Batch 3) | `.gd` mantığı: `{deaths}` JSON desteği, 725 altyapısı, ipucu kademe kapısı + hata sayacı, `queue_toast` yönlendirmesi, mühür parçası çıkış kapıları, keeper güven teklifi bölge kilidi, `game_completed` / `shilda_past_discovered` dalları, CampaignObjectives tablosu ve dinamik hedefler, kayıt göçü (save migration) | Hikâye metninin içeriği (yalnız bu dosyadaki metni birebir taşır) |
| **W2-Story** (Batch 4) | `data/dialogue/*.json`, `.tscn` içindeki metin alanları, `story_beat.gd` / `keeper_controller.gd` / `final_sequence.gd` içindeki `say()` metinleri, 6 yan oda metni, `README.md` (spoilersiz) | Akış mantığı, flag adları, bulmaca cevapları |
| **W2-Verify** (Batch 4) | `scripts/dev/*_audit.gd`, `e2e_runner.gd`, stres testleri; `bash docs/gelistirme/run_audit.sh --full` | Oyun metni (bulduğunu raporlar, W2-Story düzeltir) |

### 0.3 Değişmezler (hiçbir ekip değiştiremez)

- `RoomManager.ROOM_ORDER`, `PROGRESS_ORDER`, `SIDE_ROOM_HUB`, ODA numaraları, `ROOM_TITLES_TR`.
- Tüm flag / puzzle id adları (`shilda_past_discovered`, `game_completed`, `final_together`, `awakening_memory_code`, `seal_shard_1/2`, …).
- Bulmaca cevapları — **tek istisna:** Mühürlü Eşik kodu `314` → `725` (§4.1).
- Final iskeleti (`final_sequence.gd` sahne sırası), `BÖLÜM I SONU` / `END OF PART I` kartı, `can_begin_final` koşulları.
- `SoulManager.SOULS` (9 ruh, dağılımı aynı).
- Kod/identifier İngilizce, oyun metni Türkçe, UTF-8. Kök dizine dosya yok.

### 0.4 Karar özeti (K-xx)

| # | Karar | Gerekçe |
|---|---|---|
| K-01 | **Shilda = Araştırma Yardımcısı S.** Fiziksel, insansı, mühre bağlı Bekçi. Hayalet değil, lanetli değil. Yaşlanmaz, tesisten çıkamaz, aynada yansıması yok, güçlü ışıkta zayıflar. | v3 §3; tırnak izi, katlanan palto, finaldeki "Ellerim…" sahnesi fiziksel bedeni şart koşuyor. "Katı bedeni yok" önerisi **reddedildi**. |
| K-02 | **"Gölge" yalnız Noroi'nin taktığı lakaptır.** Anlatıcı, HUD, sistem ve diğer konuşmacılar Shilda'ya "Gölge" demez: isimden önce `???` / "siluet", sonra "Shilda". Küçük harf "gölge" (görsel olgu, `vigil_shades`) ve yetenek adı "Gölge Atılması" serbest. | FA3-011 tek kimlik kuralı. |
| K-03 | **Tek kırılma:** 17 Haziran 1927, saat 03:14. Kurucu (X) camın ardından kapıyı dışarıdan mühürler ve kaçar. | FA3-002 |
| K-04 | **Zaman donması:** Çekirdek döngüsü tesisin içini 03:14'te tutar. Saatler 3:14'te durur, seradan alınan çiçek solmaz, 1927 mürekkebi kurumaz. Dışarıdan gelen nesne içeri girdiği anda durur (Noroi'nin cep saati: 6). | 3:14 kodu, taze çiçek ve ıslak mürekkep tek açıklamaya bağlanır (FA3-034). |
| K-05 | **13 kayıtlı denek (1921–1927); Noroi = Denek 14 (1995).** "On iki" sayısı kanondan kalkar (istisnalar §2.2). | FA3-003 |
| K-06 | **68 = 1995 − 1927.** Shilda bu sayıyı içeri düşen transfer belgesinden bilir, ama ODA 21'den önce söylemez. | FA3-002/004 |
| K-07 | X'in dış paravanı **"Ses ve Hafıza Kliniği"**. ("Bellek" kökü `dialogue_lint_audit.gd` `BANNED_ROOTS` içinde yasak; "Bellek Kliniği" **kullanılmaz**.) | Lint uyumu |
| K-08 | **Noroi'nin motivasyonu:** kaybettiği bir yakınının sesini yeniden duyma vaadi. Yakının kimliği **Bölüm II kancası**, Bölüm I'de açıklanmaz. | FA3-008 seçenek A |
| K-09 | **Hafıza kuralı:** Noroi'nin amnezisi ölümden değil, 1995 transferindeki "kabul işlemi"nden gelir. Ölüm bedeni geride bırakır, hafızayı değil (göğüsteki Çekirdek kıymığı sayesinde). Cebindeki defter dışarıdan, kendi el yazısıdır. | FA3-012; "hafıza sıfır" kayıtlarını ve günlüğü uzlaştırır. |
| K-10 | **İki ayrı terim:** *Mühür Parçası* (2 adet, `seal_shard_1/2`, kapı için) ≠ *Çekirdek kıymığı* (Noroi'nin göğsündeki implant). Finalde "parça" kelimesi tek başına kullanılmaz. | FA3-009 |
| K-11 | **9 Parçalanmış Ruh** = kırılma gecesi içeride olan dokuz kayıtlı denek. Arşivci ODA 11'de tanıtır. | FA3-009/031 |
| K-12 | **Kurucu (X) bilgisi kademeli:** "Kurucu" unvanı ODA 11'den itibaren; **"X" harfi yalnız ODA 31 (`mirrors_1927`) ve sonrasında**. `mirrors_1927`'deki X tek yönlü otomatik kayıttır, canlı konuşmaz. | `lore_canon_audit.gd` `X_NAME_RE`; FA3-004/011 |
| K-13 | **Uyanış kodları ayrılır:** Kırık Geçit `3-1-4` (değişmez), Mühürlü Eşik `7-2-5` (yeni). | FA3-019, FA1 akış |
| K-14 | **İpucu kademe 3 (açık çözüm)** yalnız o bulmacada ≥3 başarısız deneme ya da ölüm eşiği sonrası açılır. | Görev §4 |
| K-15 | **HUD hedefleri ≤70 karakter ve cevapsız.** | `MAX_HINT 70` |
| K-16 | **4. duvar kırılmaz:** tuş, saniye, yüzde, parantez içi oyun mekaniği konuşmacılı satırdan çıkar → `HUD.queue_toast()` (konuşmacısız). | FA3-018 |
| K-17 | Keeper'ın **güven teklifi yalnız Çekirdek bölgesinde** (`core_` önekli odalar + `core`). | FA3-005 |
| K-18 | **Final kapanışı bedel + yön taşır**, ama oyun sonrası serbest dolaşımla çelişmemek için "kesin ölüm" demez (§3.6, §6.4 S-2). | FA3-024 |
| K-19 | `"bırakmadım, izledim"` cümlesi **yalnız finalde** X'in ağzında geçer. | FA3-014 sızıntısı |

---

## §1 — Kronoloji (tek kanonik zaman çizelgesi)

### 1.1 Tablo

| Tarih | Olay | Oyunda nerede görünür | Kim bilir |
|---|---|---|---|
| **Ekim 1921** | Tesis açılır. Resmî amaç: **Ses Arşivi Projesi — "kaybedilenlerin seslerini saklamak"**. Kurucu (X) ve Araştırma Yardımcısı S. ilk günden beri içeride. Sera ilk günden beri var. Kapıdaki görevli S.'yi deftere "S., yardımcı" diye yazar. | `awakening_s_room` WallMemories "İlk Gün"; `memory_shrine.gd` (post dalı); `library_upper_stacks` | Shilda (her şeyi), X |
| 1921–1927 | **Denek 1–13** kabul defterine kayıtlı. Gönüllü sayılırlar; çoğu kayıp bir sesin peşindedir. | `experiment_intake` `intake_ledger` ("on üç satır dolu") | Shilda, X |
| Mart 1923 | Seranın ilk çiçeklenmesi (S.'nin anısı; sera binası 1921'den). | s_room WallMemories "Sera" | Shilda |
| Ocak 1926 | **"Yanlış Sayı":** S. kayıtlardaki ölüm sayılarının tutmadığını fark eder. X, S. üzerindeki "koruma prosedürü"ne başlar; S. bunu kendini koruyan bir işlem sanır. | s_room WallMemories; `library_forbidden_wing` belgeleri | Shilda (yanlış yorumla), X |
| Şubat 1927 | Denek 12 laneti emer ve ölür. Ölü bedenlerin lanete **kalkan** olarak kullanılması kararı. (Ceset-kalkan mekaniğinin kökeni.) | `experiment_quarantine.tscn:50` | Shilda |
| **9 Mart 1927** | S.'nin acil kapatma talebi. "Reddedildi" damgası; imza kazınmış. | `experiment_authority` (ODA 21) | Shilda, X |
| Mart 1927 | "Geç Yansıma": S.'nin yansıması aynalarda solmaya başlar (mühür bağının ilk belirtisi). | s_room WallMemories | Shilda |
| **Nisan 1927** | Kurucu Çekirdek mührünü vurur. S.'ye "koruma" denir. | `library_archive_vault` (ay 4) | Shilda, X |
| **17 Haziran 1927, 03:14** | **Tek kırılma.** Önce ışık gelir, sonra çığlık. 9 kayıtlı denek içeridedir → 9 Parçalanmış Ruh. X camın ardından kapıyı **dışarıdan** mühürler. Otomatik kayıt: *"Çekirdek eşiği aştı. Araştırma Yardımcısı S. içeride. Çıkış mühürlendi — X."* Shilda ışık yüzünden camın ardındakinin yüzünü göremez, kilit sesini duyar, bayılır. Uyandığında kimse yoktur. **Kurucu'nun onu kurtarmaya geldiğini sanır.** Mühür bağı o gece kurulur: yaşlanma durur, hafıza kusursuzlaşır, saatler 3:14'te kalır. | `mirrors_1927` (ODA 31), `mirrors_labyrinth` tuğlası, `awakening` durmuş saati, `awakening_passage` kodu 314 | Shilda (yanılgıyla), X |
| "Temmuz 1927" | S. son satırı düzeltir. **Bu ve sonraki tarihler gerçek takvim değil, S.'nin kendi sayım notlarıdır.** | `library_archive_vault` (ay 7) | Shilda |
| "Kasım 1927" | S. kaydı kapatır. | `library_archive_vault` (ay 11) | Shilda |
| "2 Aralık 1927" | S.'nin defterinin son sayfası. Sonra gün saymayı bırakır, çünkü içeride gün geçmez. Artık **gelenleri ve ölümleri** sayar. | s_room defteri; `library_archive_vault` "Aralık on iki" (ay ifadesi, kalır) | Shilda |
| 1927–1995 | X tek yönlü **transfer kapağından** içeri kayıtsız insanlar göndermeye devam eder ("çoğunun adı yok"). Hiçbiri dönmez. Sarnıç günlüğü ("Gün 1… Gün 400") bunlardan birine aittir (gün = öznel uyku sayısı). | `decay_cistern` `diary` | Shilda (izledi), X |
| **1995** | X dış dünyada **"Ses ve Hafıza Kliniği"** paravanıyla Noroi'yi kandırır: kaybettiği bir yakınının sesini yeniden duyma vaadi. Sahte sözleşme ("kendi isteğiyle"), yırtık fotoğraf, arkasında Noroi'nin el yazısı: *"Sesini kaybetmeyeceğim."* "Kabul işlemi": hafıza sıfırlanır, göğsün soluna **Çekirdek kıymığı** yerleştirilir. **Transfer belgesi Noroi'den önce içeri düşer.** Noroi resmî kayda **Denek 14** olarak girer (1927'den beri ilk kayıtlı denek, çünkü kıymık taşıyan ilk denek). Shilda belgedeki tarihten 68 yılı hesaplar ve Noroi'nin adını oradan öğrenir. | `experiment_intake` (ODA 19), `experiment_authority` (ODA 21), `core_memory_vault` (ODA 35), Noroi'nin defteri | X; Shilda (belge kadarını) |
| **Şimdi** | Zaman donmuş döngü. Noroi uyanır; öldüğünde bedeni kalır, kendisi geri gelir. Cep saati 6'da (girdiği an). Kadranlar 3 / 9 / 6. | Tüm oyun | — |

### 1.2 Tesis fiziği (sabit)

- Tesis **yeraltında değil, boşlukta asılı**; pencerelerden gökyüzü yerine karanlık görünür, tavan ışıkları "gece gibi" parlar (FA3-016). README:43 "yeraltı tesisi" → W2-Story "boşlukta asılı bir tesis" yapar (spoilersiz).
- İçeri tek yol: X'in dışarıdan açtığı **tek yönlü transfer kapağı**. Çıkış: Çekirdek mührü.
- 1927'den sonra **içeride hiç personel yok**. 1995 kayıtları (kabul, gözlem) **otomatik terminal şeridi** çıktısıdır; kâğıda makine basar. Kenar notları Shilda'nın kurşun kalemidir. Kalem/mürekkep yalnız 1921–1927 belgelerinde (FA3-034).
- 1995 kayıtlarında imza alanı hep **[kazınmış]**; X harfi `mirrors_1927`'den önce hiçbir belgede yok.

### 1.3 Kim neyi biliyor (oyun başında)

| Karakter | Bilir | Bilmez / yanılır |
|---|---|---|
| **Noroi** | Hiçbir şey. Cebinde kendi el yazısıyla bir defter, yırtık bir fotoğraf. | Ölümsüz olduğunu (ilk ölüme kadar), nerede olduğunu, Denek 14 olduğunu, kıymığı. |
| **Shilda** | 1921–1927 geçmişi, Noroi'nin adı ve geliş yılı (transfer belgesi), 68 yıl, 9 ruh. | X'in onu **bilerek** kilitlediğini (ODA 31'e kadar kurtarılacağını sanır), X'in yaşadığını (finale kadar), kıymığı (finale kadar). |
| **Kurucu / X** | Her şey. | — |
| **Arşivci** | Kütüphane kanadı, 9 ruh, "Kurucu" unvanı. | 1927 sonrasını, "X" harfini. Kendi kim olduğunu (Bölüm I'de açıklanmaz). |

### 1.4 Kronoloji yeniden yazım listesi (W2-Story)

| Konum | Şimdiki | Kanon metni |
|---|---|---|
| `decay_greenhouse.json` `greenhouse_roots` | "Bu sera benden de eski." | `@shilda`: "Bu sera ilk günden beri burada. Ben geldiğimde de çiçekteydi." |
| `decay_cistern.json` `diary` [@shilda] | "Altmış sekiz yıl önce yazılmış." | pre: "Çok eski bir el yazısı. Benden sonra gelenlerden biri." · post (`shilda_past_discovered`): "Benden sonra gelenlerden biri. Ona yetişemedim." |
| `decay_cistern.json` `cistern_edge` | "Buraya yürüyerek geldim, birinden kaçıyordum." | Noroi: "Sen buraya nasıl geldin?" · `@shilda`: "Gelmedim. Buradaydım; kapı arkamdan kapandı." · Noroi: "O günden beri mi?" · `@shilda`: "Sarnıçta değil. Ama bu duvarların içinde, evet." |
| `experiment_intake.json` `file` | "Kabul kaydı: yıl 1995, numara Denek 14." / "Eşyalar: cep saati, kurumuş çiçek, kazınmış bir ad." / "O çiçek benimdi. Cebine ben koydum." | "Terminal şeridi: Kabul 1995. Denek 14. Kaynak: Ses ve Hafıza Kliniği." · "Eşyalar: cep saati, yırtık fotoğraf, bir defter." · "Ek işlem: göğüs, sol. Kabul işlemi: hafıza sıfırlandı." · `@shilda`: "Çiçek listede yok. Cebine sonra ben koydum, seradan." |
| `experiment_intake.json` `coat` | "Gölgeler palto katlamaz." / "Gölgeyken de katlanır." | Noroi: "Paltoyu sen mi katladın? Gölgeler palto katlamaz." · `@shilda`: "Bana Gölge diyen sensin. Ben hâlâ paltoyu katlarım." |
| `experiment_observation.json` `notes` | "Masada kurşun kalemle yazılmış notlar" / "«Denek 14 öldü. On ikinci uyanış: hafıza sıfır.»" | "Masadaki terminal hâlâ şerit basıyor." · "«Denek 14. Ölüm sonrası dönüş: {deaths}. Kıymık tepkisi olumlu.»" (bkz. §2.3) |
| `mirrors_1927.json` `night_pen` | "mürekkebi taze" | "Yerde ezilmiş bir kalem. Mürekkep hâlâ ıslak; burada zaman gerçekten durmuş." |
| `core_memory_vault.json` `vault_dust` | "Büyüğünü hiç tanımadım." / "İzini her yere bıraktı, yüzünü hiç göstermedi." | `@shilda`: "Altı yıl Kurucu'nun yanında çalıştım. Yüzünü hep camın ardından gördüm." |
| `awakening_s_room.tscn` SShrine evidence | "S.'nin insan yılları 1921'den 1927'ye uzanır. Lanet, defterin yarım kaldığı yerde başladı…" | "Defter Ekim 1921'de başlar, Haziran 1927'de yarım kalır. Mühür bağı, son satırın kurumadığı gece kuruldu." |
| `experiment_quarantine.tscn:50` | "…Ölüler paratoner olarak kullanılacak." | "Denek 12 laneti emdi ve öldü. Ölü bedenler lanete kalkan olarak kullanılacak." |
| `corpse.gd:492` | "içeride ağlayan biri" | "Hücrelerin camı buğuluydu, koridor sessizdi." |
| `mirrors_labyrinth.tscn:64` tuğla | "Tuğlayı hatırla (1927)" | "Tuğlaya kazınmış: 17.06.1927 · 03:14" |
| `core_memory_vault.tscn:34` VaultEcho | — | "Önce kuruluş, sonra senin gelişin, en son kapanış." |
| `awakening_balcony` mektup (FA3-016) | gökyüzü ifadesi | "Anne, burada gökyüzü yok ama tavan ışıkları gece gibi parlıyor." (1920'lerden bir **deneğin** mektubu; Noroi'nin kaybettiği kişiyle ilişkilendirilmez.) |
| `README.md:43` | "yeraltı tesisi" | "boşlukta asılı bir tesis" |

---

## §2 — Sayı sözlüğü

### 2.1 Tablo

| Sayı | Anlam | Kaynak | Not |
|---|---|---|---|
| **13** | 1921–1927 kayıtlı denekler | `intake_ledger` "on üç satır dolu" | 4'ü kırılmadan önce öldü (Denek 12 dahil), 9'u kırılma gecesi içerideydi. |
| **14** | Noroi'nin numarası (1995) | `experiment_intake`, `obs_file` | 1927'den beri ilk **kayıtlı** denek. |
| **9** | Parçalanmış Ruh | `SoulManager.SOULS`: library_hall 2, library_upper_stacks 2, experiment_quarantine 3, experiment_observation 2 | ODA 11'de Arşivci tanıtır. |
| **68** | 1995 − 1927 | Transfer belgesi | Shilda ağzından yalnız ODA 21 ve sonrası. |
| **2** | Mühür Parçası | `seal_shard_1` (Yasak Kanat), `seal_shard_2` (Ayna Tapınağı) | Çekirdek kıymığından ayrı terim. |
| **1** | Çekirdek kıymığı | Noroi'nin göğsü | Finalde X çeker. |
| **3:14** | Kırılma saati | `awakening` saati, geçit kodu `3-1-4`, labirent tuğlası | Saatler bu anda durdu. |
| **7-2-5** | Mühürlü Eşik kodu | Balkon teleskopu 7, Mahzen halka tableti 2, Mahzen yatak anısı 5 | Tarih değil; S.'nin üç güvenli yere bıraktığı haneler. |
| **3 / 9 / 6** | Saatler Odası kadranları | 1927 saati 3, 1995 saati 9, cep saati 6 | Değişmez. |
| **{deaths}** | Noroi'nin ölüm sayısı | `GameState.player_progress_knowledge["deaths"]` | Sabit "on iki" yerine. |

### 2.2 "12" temizliği

| Konum | İşlem |
|---|---|
| `mirrors_gallery.json:26,27,31` ("eski bir sayı kazınmış: 12" / "Senden önce on iki ölüm" / "On iki kişi.") | Canlı ölüm sayısına çevir: "Camlara çentik atılmış. Saydım: {deaths}." · Noroi: "Bu benim sayım. Kim tutuyor bunu?" · `@shilda`: "Ben. Her düşüşünde bir çentik." |
| `mirrors_gallery.tscn:155` repeat_line | "Her cama bir çentik. Hepsi benim ölümlerim." |
| `experiment_observation.json:6,13` ("On ikinci uyanış", "On iki kez. On ikisinde de…") | §1.4 terminal metni + `@shilda`: "Kaç kez uyandıysan o kadar izledim." |
| `story_beat.gd:382` `_deaths_line()` 0 durumu "Ben on iki kez öldüm." | 0 ise: "Henüz düşmedim. Ama bu odalar düşenleri sayıyor." >0 ise mevcut sayılı satır. |
| `ordered_relic.gd:67-68` sabit "Duvar üç beden sayıyor. Üçü de benim." | Canlı: `"Duvar %d beden sayıyor. Hepsi benim." % CorpseManager`'daki mevcut ceset sayısı (yoksa `deaths`). 0/1 için tekil: "Duvar tek bir beden sayıyor. Benim." |
| `experiment_quarantine.tscn:50` "Denek 12" | **Kalır** (13 kayıtlı denekten biri). |
| `library_archive_vault` "Aralık on iki" | **Kalır** (ay numarası). |

### 2.3 `{deaths}` uygulaması (W2b-Flow)

- Şu an yalnız `scripts/world/lore_point.gd:169-175` değiştiriyor. **`dialogue_data.gd` `get_set()` içinde** her satır metnine aynı değiştirme eklenir: `text.replace("{deaths}", str(maxi(1, deaths)))`.
- `awakening_crypt.tscn:52` defteri (FA3-030): `deaths <= 0` ise `"{deaths}. ölüm"` yerine **"İlk uyanış. Henüz düşmedi."** gösterilir (`lore_point.gd:174` dalı).
- Ölüm sayısı kaynağı tek: `GameState.player_progress_knowledge["deaths"]`.

---

## §3 — Karakterler, bilgi kapıları ve 47 oda matrisi

### 3.1 Konuşmacı ve ses kuralları

| Konuşmacı | Etiket | Ses | Yasak |
|---|---|---|---|
| **Noroi** | `Noroi` | 1995'ten biri; kuru, doğrudan, sorgulayan. Kısa soru + tam cümle karışık. İlk kişi. | Eski/arkaik dil, aforizma. |
| **Shilda** | tscn `Shilda`, JSON `@shilda` (isimden önce otomatik `???`) | 1920'lerin araştırma yardımcısı: ölçülü, kesin, laboratuvar sözcükleri (kayıt, gözlem, örnek, denek). Cümle uzunlukları **değişken**; somut duyusal ayrıntı verir; konuyu dağıtarak saptırır. Kurucu'dan saygıyla söz eder (ODA 31'e kadar). | ODA 31 öncesi "X"; ODA 24 öncesi "insan" cümleleri (`SHILDA_HUMAN_PHRASES`); ODA 21 öncesi "68", "1921", "S. bendim"; kendine "Gölge" demesi (yalnız Noroi'nin lakabına gönderme olarak). |
| **Kayıt** | `Kayıt` | Otomatik terminal: edilgen, zaman damgalı, duygusuz. 1927 kayıtları "— X" ile biter (yalnız ODA 31+). | Canlı cevap, soru. |
| **X / Kurucu** | `X` (finalde önce `X?` = `DialogueManager.UNKNOWN_VOICE`) | Yalnız finalde canlı. Klinik, sakin, kibirli. | Finalden önce canlı replik. |
| **Arşivci** | `Arşivci` | Yorgun, bürokratik, hafif alaycı. Kütüphane kanadına bağlı. | "X", 1927 sonrası olaylar. |
| **Yansıma / Yankı** | `Yansıma`, `Yankı` | Noroi'nin kendi geçmiş cümlelerinin parçaları. | Yeni bilgi vermek. |
| **Sistem** | konuşmacısız → `HUD.queue_toast(text)` (`hud_controller.gd:1898`) | Tuş, süre, yüzde, mekanik. | Hikâye cümlesi. |

**Shilda kimlik tek kuralı (FA3-011):** Her metin şu cümleyle çelişmemelidir:
> *Shilda, 1921–1927 arasında Kurucu'nun araştırma yardımcısı olan S.'dir; 17 Haziran 1927 gecesi Çekirdek'in mührüne bağlanmış, yaşlanmayan, tesisten çıkamayan, fiziksel bir Bekçidir. Hayalet ya da lanetli değildir. "İnsandım" derken kastettiği, zamanın üzerinden geçtiği ve ölebilen biri olmaktır.*

### 3.2 Bilgi kapıları (R-kapıları)

| Kapı | Açılan bilgi | En erken oda | Tetik |
|---|---|---|---|
| **R0** | Noroi ölünce bedeni kalır, kendisi döner | ODA 01 | İlk ölüm (`deaths >= 1`) |
| **R1** | Uzakta biri var (`???` sesi, siluet) | ODA 01–04 | — |
| **R2** | Siluetle yüz yüze | ODA 05 | `vigil_parted` |
| **R3** | Mühür onu yaklaşanlara saldırtır (refleks) | ODA 08 uyarı, ODA 09 saldırı | duvar karşılaşması |
| **R4** | Adı: Shilda | ODA 10 | `GameState.set_shilda_named(true)` (isim sahnesi) |
| **R5** | "Kurucu" unvanı, 9 Parçalanmış Ruh | ODA 11 | Arşivci |
| **R6** | "Araştırma Yardımcısı S." yalnız **belge** olarak (Shilda saptırır) | ODA 13 | `clock_photo` |
| **R7** | 1995, Denek 14, Ses ve Hafıza Kliniği, hafıza silme | ODA 19 | kabul kaydı |
| **R8** | S. = Shilda; 68 yıl; reddedilen kapatma talebi | ODA 21 | `shilda_past_discovered` |
| **R9** | "Ben de insandım."; kıymık tepkisi | ODA 24 | gözlem terminali |
| **R10** | "— X" imzası; X'in kapıyı bilerek mühürlediği; Shilda'nın yanılgısı | ODA 31 | `mirrors_1927` |
| **R11** | Noroi'nin motivasyonu (kayıp ses), "truth" | ODA 35 | `core_memory_vault` |
| **R12** | X yaşıyor; kıymık; "en başarılı denek" | ODA 37 final | `final_sequence.gd` |

Kural: Bir oda, numarası kapının "en erken oda"sından küçükse o bilgiyi **ne satırda, ne kanıtta (evidence), ne hedefte** taşıyabilir. Geri dönülebilen odalarda geç bilgi **flag dalı** ile verilir.

### 3.3 47 oda matrisi

Sütunlar: ODA · room_id · başlık · açılan kapı · bu odada **yasak** · dal (flag) · dokunulacak yerler · FA3.

| ODA | room_id | Başlık | Açılan | Yasak | Dal | Dokunulacak | FA3 |
|---|---|---|---|---|---|---|---|
| 01 | awakening | Uyanış | R0, R1 | Ölümsüzlük (ölüm öncesi), Shilda adı/rolü, 1927 | `deaths>=1` hedef + ClockHint | `main.gd:176-178`, `awakening.tscn:253-259`, `death_manager.gd:543-544`, `CampaignObjectives._awakening_objective` | 001, 007, 012, 025 |
| 01A | awakening_s_room | S.'nin Odası | (R8 sonrası erişilir) | Kıymık, X'in yaşadığı (final öncesi) | `game_completed` | `awakening_s_room.tscn` (başlık, SShrine), `s_room_shrine.gd:12-13` | 015 |
| 02 | awakening_balcony | Gözlem Balkonu | R1; hane 7; boşlukta asılı tesis | S.=Shilda, 1921 Shilda ağzından | `shilda_past_discovered` (Telescope Shilda satırı) | `awakening_balcony.tscn:168`, `balcony_rail` | 004, 016 |
| 02A | awakening_crypt | İlk Bedenler Mahzeni | Haneler 2 ve 5; ilk dört deneğin bedenleri | Shilda'nın 1921 anısı | `shilda_past_discovered` (BedMemory "Söz.", NookRecord); `deaths<=0` defter | `awakening_crypt.tscn:52,139,168-186`, `lore_point.gd:174`, `nook_record.gd` | 004, 019, 030 |
| 03 | awakening_passage | Kırık Geçit | R1 (siluet uyarısı); 3-1-4 | Ad, rol | — | rift echo `memory_key` | 013 |
| 04 | awakening_seal | Mühürlü Eşik | 7-2-5 | Kodu doğrudan veren her satır | `seal_digits` (yönlendirme) | `awakening_seal.tscn`, `awakening_seal_echo_recall.gd` | 019 |
| 05 | awakening_vigil | Nöbet Odası | R2 | Ad, 1921, "yardımcı" | `memory_shrine` pre/post | `awakening_vigil.tscn:221`, `memory_shrine.gd:17,23`, `awakening_vigil.json` | 004, 013, 023 |
| 05A | awakening_bellroom | Sessiz Çanlar | Deneklerin gündelik düzeni | — | — | `awakening_bellroom.tscn` | 014 |
| 06 | decay_vines | Sarmaşık Yolu | Çiçekli beden kuralı | — | — | `vine_gate.gd:106`, `vine_interact.gd:20-21`, `decay_vines.json` | 026, 033 |
| 06A | decay_catacombs | Kemik Mahzeni | — | Mekanik parantezleri | — | `decay_catacombs.tscn:340` → toast | 018 |
| 07 | decay_weight | Ağırlık Salonu | — | — | — | (yalnız hedef) | — |
| 07A | decay_cistern | Sarnıç | 1927 sonrası kayıtsız kurbanlar | "68" | `shilda_past_discovered` (`diary`) | `decay_cistern.json` | 004, 017 |
| 08 | decay_greenhouse | Sera | Sera ilk günden beri; R3 uyarısı | 4. duvar | — | `decay_greenhouse.json` | 010, 018 |
| 09 | decay_shilda_wall | Çatlak Duvar | R3 | **Ad** (HUD hedefi dahil) | — | `decay_shilda_wall.json`, `encounter_zone.gd:61-63,86` | 006, 010 |
| 10 | decay_garden | Solmuş Bahçe | **R4** (atlanamaz) | — | isim | `keeper_controller.gd:751-790` | 006, 028 |
| 10A | decay_rootworks | Kök Damarları | Sera defteri 1923 | — | — | `decay_rootworks.tscn` | 014 |
| 11 | library_hall | Hafıza Kütüphanesi | R5 | "X" | — | `library_hall.tscn` (Arşivci, :676) | 009, 019 |
| 12 | library_witness | Üç Tanık | — | Çift ipucu | — | `library_witness_room.gd:12` | 019 |
| 13 | library_clockroom | Saatler Odası | R6; "1995" yalnız kadran etiketi | S.=Shilda onayı; 1995'in anlamı | — | `library_clockroom.json` | 019 |
| 14 | library_page | Unutulmuş Sayfa | — | Cevap sırası | — | `page_order_puzzle.gd:26,161` | 019, 020 |
| 15 | library_upper_stacks | Üst Raflar | Ses Arşivi Projesi (1921 amacı) | 1995 kliniği | — | `library_upper_stacks.tscn:28,36-38` | 008, 020 |
| 15A | library_archive_vault | Kayıt Mahzeni | Nisan 1927 mühür; S.'nin sayım notları | — | — | `library_archive_vault.tscn` | 014 |
| 16 | library_forbidden_wing | Yasak Kanat | Mühür Parçası 1; "Yanlış Sayı" | — | `seal_shard_1` çıkış kapısı | `library_forbidden_wing.tscn` | — |
| 17 | library_reading_cell | Okuma Hücresi | — | — | — | `library_reading_cell.json` (kısaltma) | 023 |
| 18 | experiment_cells | Gözlem Hücreleri | Kıymık ipucu (Hücre C) | — | — | `experiment_cells.tscn` | 009 |
| 19 | experiment_intake | Kabul Odası | **R7** | "X", "68" | — | `experiment_intake.json` | 002, 003, 008, 034 |
| 20 | experiment_circuit | Yankı Devresi | — | "Sekiz saniyen var" | — | `story_beat.gd:207-209` → toast | 018 |
| 20A | experiment_twin_lab | İkiz Laboratuvarı | — | — | — | `experiment_twin_lab.tscn` | 014 |
| 21 | experiment_authority | Yetki Masası | **R8** | "X" | **set** `shilda_past_discovered` | `story_beat.gd:168,232-240` | 002, 004, 020 |
| 22 | experiment_quarantine | Karantina Mahzeni | Denek 12, ceset-kalkan | "paratoner" | — | `experiment_quarantine.tscn:50`, `corpse.gd:492` | 003, 032 |
| 23 | experiment_core_conduit | Ruh Damarları Kanalı | Kıymık ipucu | — | — | `experiment_core_conduit.tscn` | 009 |
| 24 | experiment_observation | Gözlem Camı | **R9** | "X" | — | `experiment_observation.json` | 003, 009, 034 |
| 25 | mirrors_reverse | Ayna Geçidi | — | "haritadan geçebilirim" | — | `cracked_mirror.gd:88` → toast | 018 |
| 26 | mirrors_dual | İki Yankı | — | — | — | — | — |
| 27 | mirrors_gallery | Bedenler Galerisi | Noroi'nin ölüm sayısı | "on iki" | — | `mirrors_gallery.json`, `.tscn:155` | 003 |
| 28 | mirrors_unbroken | Kırılmayan Ayna | — | — | — | (stil) | 013 |
| 29 | mirrors_labyrinth | Yansıma Labirenti | 17.06.1927 03:14 | — | — | `mirrors_labyrinth.tscn:64` | 031 |
| 29A | mirrors_inverse_hall | Ters Salon | Shilda'nın yansıması yok | — | — | `mirrors_inverse_hall.tscn` | 014 |
| 30 | mirrors_shrine | Ayna Tapınağı | Gölge Atılması; Mühür Parçası 2 | — | `seal_shard_2` çıkış kapısı | `mirrors_shrine.tscn` | — |
| 31 | mirrors_1927 | 1927 Gecesi | **R10** | X'in yaşadığı | — | `mirrors_1927.json` (`echo` 9-15, `night_window`, `night_pen`), `.tscn:49` | 002, 031, 034 |
| 32 | core_threshold | Son Eşik | Kıymık: göğüs sıcaklığı | — | güven teklifi (core) | `core_threshold.json` `threshold_stone` | 005, 009, 021 |
| 33 | core_ascent | Son Merdiven | — | — | — | (stil) | 013 |
| 34 | core_seal_chamber | Mühür Odası | "Çekirdekten bir parça eksik" | — | — | `core_seal_chamber.tscn` | 009 |
| 35 | core_memory_vault | Hafıza Kasası | **R11** | — | `truth` | `core_memory_vault.json`, `.tscn:34` | 008, 022, 031 |
| 35A | core_last_record | Son Kayıt | Denek 14 dosyası açık | X'in final cümlesi | — | `core_last_record.tscn` | 014 |
| 36 | core_bloom_garden | Çiçek Bahçesi | — | — | — | (stil) | — |
| 37 | core | Çekirdek | **R12** | — | `trusted`, `game_completed` hedefi | `keeper_controller.gd:607-615`, `final_sequence.gd` | 005, 009, 024 |

### 3.4 Kritik sahne metinleri (W2-Story birebir uygular; satırlar ≤90 karakter)

#### 3.4.1 ODA 01 — Uyanış (R0)

- **Açılış (`main.gd:176-178`, FA3-025):** Noroi: "Burası neresi… Başım dönüyor. Buraya nasıl geldim?"
- **ClockHint (`awakening.tscn:253-259`, FA3-007):** görsel `candles.png` yerine saat/çark görseli (W2b-Flow varlık seçer).
  - Ölüm öncesi: "Saat durmuş. Akrep üçte, yelkovan biraz ötesinde." · "Çarkların arasında kurumuş bir leke var."
  - Kristal uyarısı (ölüm öncesi): "Kırmızı dikenler soğuk ama nabız gibi atıyor. Dokunmak tehlikeli."
  - **Kaldırılır:** "Kristale dokunursam ölürüm. Bedenim plakayı tutar." (R0 sızıntısı)
- **İlk ölüm sonrası (`death_manager.gd:543-544`, FA3-012):**
  - Noroi: "Öldüm… ama bedenim hâlâ orada. Plakanın üstünde."
  - Noroi: "Defter cebimde. El yazısı benim ama bunları ne zaman yazdığımı hatırlamıyorum."
  - Sonraki dönüşlerde tekrar satırı: "Defterde yazıyor: ölünce geri geliyorum. Bedenim kalıyor."
- **Hedef:** §4.3 tablosu, iki dal.

#### 3.4.2 ODA 02 / 02A — Balkon ve Mahzen pre/post dalları (FA3-004)

Kural: Bu odalar ODA 21'den önce ziyaret edilir. **Varsayılan metin tarafsızdır;** `shilda_past_discovered` true ise kişisel katman eklenir (geri dönüş ödülü).

| Öğe | pre (varsayılan) | post (`shilda_past_discovered`) |
|---|---|---|
| Balkon `BalconyTelescope` Shilda satırı | Noroi: "Merceğe biri yedi çentik kazımış." (hane 7, §4.1) | + `@shilda`: "O çentikleri ben attım. Dışarıyı görebildiğimiz son yıl." |
| Balkon `balcony_rail` | `@shilda` (`???`): "Düşme. Seni tutacak halim yok." / "Aşağı bakma. Aşağısı yok." | aynı |
| Balkon mektubu | "Anne, burada gökyüzü yok ama tavan ışıkları gece gibi parlıyor." | aynı (denek mektubu) |
| Mahzen halka tableti (`PagesShrine`) | "Tablette iki halka kazılı; ikisi de kapanmamış." (hane 2) | + `@shilda`: "Kapanmayan halka, yaşayan denek demekti. İkisini ben işaretledim." |
| Mahzen `BedMemory` | Yankı: "Beş gün daha dayan. Söz." (hane 5) | + `@shilda`: "O sözü ben verdim. Tutamadım." |
| Mahzen `NookRecord` | "Kayıt\|Köşeye sıkışmış bir kâğıt. İmza tek harf: S." | + Noroi: "S. … Sen." · `@shilda`: "Ben. O köşeyi kimse bulmasın diye seçmiştim." |
| `memory_shrine.gd:17,23` (ODA 05) | "Kayıt\|Ekim 1921. Kapıdaki görevli bir adı deftere yazdı." · `???`: "Bu kaydı biliyorum. Ama sırası değil." | "Kayıt\|Ekim 1921. Kapıdaki görevli adımı deftere yazdı: S., yardımcı." · `@shilda`: "İlk günümü hatırlıyorum. Sera o gün de çiçekteydi." |
| Mahzen defteri (`lore_point`) | `deaths<=0`: "İlk uyanış. Henüz düşmedi." | `{deaths}. ölüm` |

Uygulama: tscn tarafında koşullu satırlar mevcut `lore_point`/`memory_shrine` dal desteğiyle; destek yoksa W2b-Flow bu üç script'e `post_flag := &"shilda_past_discovered"` ve `post_lines` ekler.

#### 3.4.3 ODA 05 — Nöbet Odası (R2, ritim örneği)

`awakening_vigil.json` `meeting` (şu an 4 kısa kalıp satır) →
- `???`: "Dur. O kırmızı yarık seni yutar; daha önce yuttuğunu gördüm."
- Noroi: "Kimsin sen?"
- `???`: "Burada kalan biri. Sağdaki kapıya giden izi bırakacağım, sen yalnız onu izle."
- Noroi: "Sen gelmiyor musun?"
- `???`: "Ben bu odalardan çıkamam. Git."

`vigil_log` "Ben buraya aitim, sen değilsin…" → `???`: "Ben buraya bağlıyım. Sen değilsin; o yüzden acele et."
`first_meeting` ölü veridir; W2-Story siler (W2b-Flow referans olmadığını doğrular).
VigilTrace (FA3-023): "Yerde taze bir ayak izi sağ kapıya uzanıyor; kırmızı yarığın etrafından dolaşmış."

#### 3.4.4 ODA 08 → 09 → 10 — Mühür refleksi ve isim (R3, R4; FA3-006/010)

- **ODA 08 (`decay_greenhouse.json` `shared_seal`):**
  - "Gölge doğru saksıyı biliyor. Oraya ayağınla değil, bedeninle basacaksın." → **kaldırılır** (4. duvar + cevap).
  - `???`: "Hep aynı saksının önünde diz çökerim. Nedenini cam söyler."
  - "İlerideki duvarda beni aşman gerekecek." → `???`: "İlerideki koridorda mühür beni zorluyor. Yaklaşırsan kendimi tutamam."
- **ODA 09 (`decay_shilda_wall.json` `wall_marks`):**
  - `???`: "O izler benim. Mühür yaklaşanı bana durdurtuyor, istesem de istemesem de."
  - Noroi: "O zaman ne yapacağım?"
  - `???`: "Geç. Saldırırsam kenara çekil; vuran ben değilim, mühür."
  - Taktik bilgisi (`encounter_zone.gd:61-63` "Gözlerim kızarınca atıl. Son adımda kenara çekil.") → **toast**: "Gözler kızarınca atılma gelir. Son anda kenara çekil."
  - Duvar kırılınca (`encounter_zone.gd:86` "…Affet…" yerine): `???`: "…Mühür gevşedi. Sana zarar vermedim, değil mi?" · Noroi: "Vermedin. Ama denedin."
- **ODA 10 isim sahnesi (`keeper_controller.gd` `_queue_naming_lines`):** atlanamaz. "Ben Noroi." satırından önce kesilirse isim öğrenilmez ve sahne sonraki uygun anda baştan oynar (mevcut davranış korunur). Dialog atlama düğmesi bu sahnede **satır satır ilerletir, toplu atlamaz** (W2b-Flow doğrular). `e2e_runner.gd:247` gereği metin **"Ben Shilda."** içermez.
  1. Noroi: "Az önce beni öldürmeye çalıştın."
  2. `???`: "Mühür. Yaklaşan herkese aynısını yaptırır. Sen geçtin; artık bırakıyor."
  3. Noroi: "Ne zamandır orada duruyorsun?"
  4. `???`: "Buraya geldiğinden beri."
  5. Noroi: "Çıkan oldu mu?"
  6. `???`: "Hiçbiri çıkamadı. Çoğunun adını bile bilmedim."
  7. Noroi: "Senin bir adın var mı?"
  8. `???`: "Vardı. Shilda."
  9. Noroi: "Ben Noroi." ← `set_shilda_named(true)`
  10. Shilda: "Biliyorum."
  11. Noroi: "Adımı nereden biliyorsun?"
  12. Shilda: "Senden önce içeri bir kâğıt düştü. Adın üstündeydi."
  13. Noroi: "Hangi kâğıt?"
  14. Shilda: "Sırası gelince bulursun. Kütüphane bekliyor." (FA3-028: "Oda senden önce konuşur" **kaldırılır**)

#### 3.4.5 ODA 11 — Arşivci ve 9 ruh (R5)

`library_hall.tscn` Arşivci girişine eklenir:
- Arşivci: "Bu kanatlarda dokuz parçalanmış ruh dolaşıyor. Kurucu'nun deneyinden artakalanlar."
- Noroi: "Onlara ne olacak?"
- Arşivci: "Toplarsan çıkış kapısında serbest kalırlar. Bırakırsan burada kalırlar."
- `library_hall.tscn:676` ile `library_witness_room.gd:12` aynı "iki" ipucunu veriyor (FA3-019): **kütüphanedeki kopya kalkar**, Üç Tanık'taki kalır.

#### 3.4.6 ODA 13 — Saatler Odası (R6)

- `clock_photo`: "Kayıt\|Fotoğrafın altı: «Araştırma Yardımcısı S., ön sıra.»" · Noroi: "Ön sıradaki kadın sana benziyor." · `@shilda`: "Fotoğraftakiler çoktan gitti. Saatler durduğundan beri kimse poz vermedi."
- `clock_1995` "Üç kadran: 1927, 1995, bugün. Sırayla, soldan sağa." → **cevap sızıntısı, kalkar.** Yerine: "Üç kadranın altında üç zaman yazıyor. Hangisi önce yaşandıysa o önce gelir." (orientation düzeyi)

#### 3.4.7 ODA 14–15 — Akış satırları (FA3-019/020)

- `page_order_puzzle.gd:26`: "Dağılmış üç kayıt. Olayları gerçekleşme sırasına diz." (Kayıt I/II/III önekleri kalkar.)
- `page_order_puzzle.gd:161`: "Yetki kaydı kütüphanede değil. Üst raflardan geçip deney alanına inmelisin."
- `story_beat.gd:168`: "Önce kabul odası. Kayıt orada başlıyor."
- `library_upper_stacks.tscn:28` Arşivci ("on dört" sızıntısı kalkar): "Yine mi sen? Üst raflara kadar çıkmışsın." · Noroi: "Burası yasak kanada mı çıkıyor?" · Arşivci: "Evet. Eski kayıtların yarısı orada kilitli."
- `library_upper_stacks.tscn:36-38`: "Ses Arşivi Projesi — kaybedilenlerin seslerini saklamak." (1921 resmî amacı; "Çekirdek deneyi…" evidence'ı "Projenin ikinci sayfası yırtılmış." olur.)

#### 3.4.8 ODA 19 → 21 → 24 — Kabul, Yetki, Gözlem (R7–R9)

- **ODA 19:** §1.4 kabul metinleri + `intake_ledger`: "Defterde on üç satır dolu. On dördüncüsü benim." (kalır) · `obs_file`/`file` "«kendi isteğiyle»" kalır; ardından Noroi: "Bunu imzaladığımı hatırlamıyorum." · `@shilda`: "Kabul işleminden sonra kimse hatırlamaz."
- **ODA 21 (`story_beat.gd:232-240`):** sıra:
  1. Kayıt: "9 Mart 1927. Acil kapatma talebi. İmza: Araştırma Yardımcısı S. — REDDEDİLDİ."
  2. Kayıt: "Transfer belgesi, 1995. Denek 14: Noroi. Gönderen imzası kazınmış."
  3. Noroi: "S. … Talebi yazan sendin."
  4. Shilda: "Bendim. Kurucu'nun yardımcısıydım; kapatmak istedim, izin vermedi."
  5. Noroi: "Belgedeki tarih 1995. Sen ne zamandan beri buradasın?"
  6. Shilda: "1927'den. Bu kâğıt düştüğünde saydım: altmış sekiz yıl."
  7. Noroi: "Geri dönmeyeceğim. Devam edelim." → `set_story_flag(&"shilda_past_discovered")`, `ev_authority_desk` (mevcut)
- **ODA 24 (`experiment_observation.json`):**
  - `notes`: "Masadaki terminal hâlâ şerit basıyor." · "«Denek 14. Ölüm sonrası dönüş: {deaths}. Kıymık tepkisi olumlu.»" · Noroi: "Kıymık mı? Hangi kıymık?" · Shilda: "Bilmiyorum. Bu satırı daha önce hiç görmedim."
  - Noroi: "Sen de mi böyle bir şeyin içindeydin?" · Shilda: "Ben de insandım. Zaman üstümden geçerdi; ölebilirdim."
  - Noroi: "Ağlıyor musun? Gölgeler ağlamaz." · Shilda: "Bana Gölge diyen sensin. Gölge olmayı ben seçmedim."
  - `obs_stand` "Ötekileri yazan imzasını kazıttı." kalır. `obs_file` "«Denek 14 gönüllüdür.»" kalır.

#### 3.4.9 ODA 31 — 1927 Gecesi (R10; FA3-002/011)

`mirrors_1927.json` `echo` satır 9-15'teki **canlı X replikleri kaldırılır** ("Not: denek geceyi izledi…", "İzlemeye devam edeceğim.", "Kayıt tutan görünmez…", "Yetki kaydındaki kazınmış imza… seninmiş.", "Adım gerekmez. X yeter."). Yerine tek yönlü kayıt:
1. Kayıt: "17 Haziran 1927, 03:14. Çekirdek eşiği aştı."
2. Kayıt: "Araştırma Yardımcısı S. içeride. Çıkış dışarıdan mühürlendi. — X"
3. Noroi: "X. Yetki kaydındaki kazınmış imza da bu muydu?"
4. `@shilda`: "Kurucu'nun harfi. Bütün defterlerin altında aynı harf vardı."
5. `@shilda`: "Camın ardında biri vardı, ışık yüzünü kapattı. Kurucu sandım."
6. `@shilda`: "Beni çıkarmaya geldi sandım. Altmış sekiz yıl bunu düşündüm."
7. Noroi: "Kapıyı dışarıdan kilitleyen kurtarmaya gelmez, Shilda."
8. `@shilda`: "…Biliyorum. Şimdi biliyorum."

`night_window`: "İki. Ben ve camın ardındaki." kalır · "Kilit sesi camın öte yanından geldi." kalır. `night_pen` §1.4. `mirrors_1927.tscn:49` tuğla/ipucu §1.4 ile aynı tarihe bağlanır.

#### 3.4.10 Çekirdek bölgesi — güven teklifi ve kıymık kurulumu (FA3-005/009/021)

- **Kıymık ipuçları (en az 3, sırasıyla):** ODA 19 "Ek işlem: göğüs, sol." · ODA 24 "Kıymık tepkisi olumlu." · ODA 32 Noroi: "Göğsüm ısınıyor. Kristale yaklaştıkça artıyor." · ODA 34 Kayıt: "Çekirdekten bir parça eksik. Örnek dışarıda."
- **ODA 32 `threshold_stone` (FA3-021):** Shilda: "Çekirdek burada. Hazır mısın?" · Shilda: "Altmış sekiz yıldır bu kapıyı açabilen olmadı." · Noroi: "İki mühür parçası da bizde. Deneyeceğiz." · Shilda: "Önümüzdeki bulut canlıyı yer; dikkatli geç." ("Sıcak olan sensin. Soğuk olan ben." → kıymık ipucuyla bağlanır, kalır.)
- **`keeper_controller.gd:607-615` güven teklifi:** yalnız `rid == "core" or rid.begins_with("core_")` iken. Metin: Shilda: "Bana… güvenebilir misin?" · Noroi: "…Güveniyorum." · Shilda: "O zaman kristale birlikte yaklaşalım. Mührü ikimiz kıracağız." Çekirdek içinde "Çekirdek seni bekliyor." → "Kristal burada. Hazırsan yaklaş."
- **ODA 35 (FA3-022):** Kayıt: "Denek 14, kaybettiği bir sesi geri alabileceğine inanarak imzaladı. Kapı arkasından kapandı." · Noroi (defterden): "Fotoğrafın arkasında benim yazım var: «Sesini kaybetmeyeceğim.»" · Shilda: "Kimin sesi?" · Noroi: "Yüzü yırtılmış. Ama sesi… neredeyse duyuyorum." (Kimlik açıklanmaz — K-08.)

### 3.5 Final (`final_sequence.gd`; iskelet değişmez)

Değişiklikler yalnız aşağıdakiler; kalan satırlar korunur:

1. **`_shard_pull` sonrası X (FA3-009):** X: "Sana yerleştirdiğim Çekirdek kıymığı olmasaydı ilk ölümünde silinirdin." · X: "Şimdi görevi bitti." ("İhtiyacım olan şeyi aldım." satırından sonra.)
2. "Her şeyi kaydettim." / "Bırakmadım, izledim. Kayıt böyle daha temiz." **yalnız burada** kalır (K-19).
3. "O gün bir kaza değil miydi?" · "Hayır, Shilda." korunur; ODA 31 yanılgısıyla uyumlu (Shilda artık biliyor ama X'in ağzından duymak istiyor). Shilda'nın "Yıllarca sizi aradım…" satırı: "Altmış sekiz yıl sizi bekledim. İnsanlar öldü, ben burada kaldım."
4. `_souls_verdict` metinleri korunur (ODA 11 kurulumu sayesinde artık karşılığı var).
5. **Kapanış (FA3-024, K-18):**
   - **together** (`final_together`): Shilda: "Noroi… göğsündeki kıymık gitti." · Shilda: "Bundan sonra ölüm seni eskisi gibi geri getirmeyebilir." · Noroi: "Biliyorum. Ama bu sefer unutmuyorum." · Shilda: "Çıkış açık. Ama öteki kapıların ardında da insanlar var." · Noroi: "O zaman onları bulacağız. Birlikte."
   - **apart:** Noroi: "Göğsümdeki sıcaklık gitti. Bir daha düşersem kalkamayabilirim." · Noroi: "Shilda öte yanda kaldı. Kapılar açılmadan ona ulaşamam." · Noroi: "Kalkıyorum. Onu bulacağım."
   - Mevcut "Duyuyorum; bu sefer adın aklımda kalacak." satırı together varyantında kalır.

### 3.6 S.'nin Odası (ODA 01A; FA3-015)

- Başlık "Epilog: S.'nin Defteri" → **"S.'nin Defteri (1921–1927)"**.
- Oda kapısı (8 köşe kaydı + Gölge Atılması) nedeniyle her zaman ODA 30 sonrası açılır → `shilda_past_discovered` her zaman true. **Gereken tek dal `game_completed`.**
- `s_room_shrine.gd:12-13`:
  - `game_completed == false`: Shilda: "Bu defteri bitirmeden Çekirdek'e gitmeyelim." · Noroi: "Bu kez unutmadan çıkacağız."
  - `game_completed == true`: Noroi: "Defter burada bitiyor. Bizimki bitmedi." · Noroi: "Kapılar hâlâ önümüzde."
- WallMemories tarihleri §1.1 ile aynı (İlk Gün Ekim 1921, Sera Mart 1923, Yanlış Sayı Ocak 1926, Geç Yansıma Mart 1927). WallNooks imzası "S." kalır.

---

## §4 — Kodlar, mühür parçaları, HUD hedefleri ve ipuçları

### 4.1 Uyanış kodları: 3-1-4 ve 7-2-5 (W2b-Flow)

**Mevcut durum (doğrulandı):** `awakening_passage.tscn:229` `order = ("3","1","4")`; rift yankısı `echo_manager.gd` `memory_code "314"` → satır 149 `GameState.learn_memory_code("awakening", code)`; `code_seal_base.gd:6,8` `code_key "awakening"`, `story_code "314"`; Mühürlü Eşik bulmacası = `awakening_memory_code`.

**Hedef:**

| Adım | Değişiklik |
|---|---|
| 1 | `echo_manager.gd:149` → `GameState.learn_memory_code(entry.get("memory_key", "awakening"), code)`. Rift yankısı girdisine `"memory_key": "awakening_passage"` eklenir; kod `314` kalır. |
| 2 | Yeni `GameState.player_progress_knowledge["seal_digits"]: Dictionary` (`{"7": bool, "2": bool, "5": bool}` ya da konum anahtarlı). Kaynaklar: Balkon `BalconyTelescope` → 7; Mahzen `PagesShrine` halka tableti → 2; Mahzen `BedMemory` → 5. Üçü tamamlanınca `learn_memory_code("awakening", "725")`. |
| 3 | `awakening_seal.tscn` içindeki mühür düğümünde `story_code = "725"` (export override). `code_seal_base.gd` varsayılanı yalnız başka kullanıcı yoksa değişir (`grep -rn "code_seal_base" scenes`). |
| 4 | Yankı metinleri: teleskop "ilk hane üç" → "Merceğe yedi çentik kazınmış."; halka tableti "bir" → "iki"; yatak anısı "dört" → "beş" (§3.4.2). Metinlerde "hane" sözcüğü, tire veya bitişik kod **yok**. |
| 5 | `awakening_seal_echo_recall.gd` **kod vermez**; eksik haneye göre yönlendirir: 7 eksik → "Balkondaki mercek bir şey saklıyor."; 2 veya 5 eksik → "Mahzendeki tablet ve yatak hâlâ konuşmadı."; hepsi tamam → "Üç haneyi biliyorsun. Bulduğun sırayla gir." |
| 6 | Mahzen hedefi (§4.3): haneler tamamsa "Mührün hanelerini topladın; Mühürlü Eşik'e dön." |
| 7 | `journal_ui.gd` kod satırı (≈321): "Geçit: 3-1-4" ayrı, "Mühür: 7-2-5" ayrı; mühür için bilinmeyen hane `?` ("Mühür: 7-?-5"). |
| 8 | `corpse.gd:453-455` (ilk uyanış cesedi 314 yankısını taşır) **dokunulmaz** — geçit bağlamı. |
| 9 | **Kayıt göçü** (`PuzzleManager` eski kayıt bloğu, satır ~24-40): `awakening_memory_code` çözülmüşse dokunma. Çözülmemişse: `awakening_crypt_pages` çözülmüş → hane 2; `awakening_crypt_bed` çözülmüş → hane 5; teleskop yankısı `echoes_seen` içinde → hane 7. |
| 10 | Mahzen (02A) artık **zorunlu** yan oda: kapısı ODA 02'den her zaman açık ve görünür olmalı; `traversal_bot_audit` kritik yola ekler. |
| 11 | `HINTS[&"awakening_memory_code"]`: goal "Taş mühür üç haneli bir sayı bekliyor." · orientation "Hanelerden biri balkonda, ikisi mahzende saklı." · explicit "Mercek yedi, tablet iki, yatak beş: 7-2-5." |

**Neden 725 bir tarih değil:** S. kodu, kendisinin güvendiği üç yere (dışarıyı gören mercek, yaşayan denek tableti, verdiği söz) bıraktı. Sayının ayrıca anlamı yoktur; anlam üç nesnededir.

**Etkilenen testler (W2-Verify):** `clue_solvability_audit.gd` (≈263/300/305/517), `phase2_rooms_audit.gd` (≈642-683, 755, 1040, 1502, 2018), `phase3_rooms_audit.gd:149`, `e2e_runner.gd`, `release_audit`, `door_audit`, `controls_audit`, `m1_stress_challenger2`. Her birinde 314 geçişi "geçit mi, mühür mü" diye ayrılır.

### 4.2 Mühür parçası kapıları (W2b-Flow)

- `library_forbidden_wing` çıkışı `seal_shard_1` olmadan açılmaz; toast: "Mühür parçası olmadan bu kanattan çıkamazsın."
- `mirrors_shrine` çıkışı `seal_shard_2` olmadan açılmaz; aynı kalıp.
- Çekirdek girişi eksik parçayı oda adıyla söyler (≤70): "Mühür parçalarından biri eksik: Yasak Kanat'ta kaldı." / "…: Ayna Tapınağı'nda kaldı."
- `EndingManager.can_begin_final` değişmez.

### 4.3 CampaignObjectives — 47 oda (≤70 karakter, cevapsız)

Kurallar: kod/sıra/doğru nesne söylenmez; mekanik yön verilir. İsimden önce Shilda yok (ODA 09 dahil). "Gölge" Shilda için kullanılmaz. Yeni dallar `CampaignObjectives.objective_for_room` içinde.

| ODA | room_id | Hedef metni |
|---|---|---|
| 01 | awakening (`deaths == 0`) | Durmuş saati incele; sağdaki geçidi açmanın yolunu ara. |
| 01 | awakening (`deaths >= 1`) | Bedenin hâlâ yerde. Onu kapıyı açmak için kullan. |
| 01A | awakening_s_room (`!game_completed`) | Kilitleri aç; duvardaki yıllar sayfaların sırasını saklar. |
| 01A | awakening_s_room (`game_completed`) | Defter seni bekliyor. Bu kez son sayfayı da oku. |
| 02 | awakening_balcony | Uçurumun karşısına geçmenin yolunu bul; merceğe bak. |
| 02A | awakening_crypt (haneler eksik) | Dağınık sayfaları düzene sok; yataktaki anıyı dinle. |
| 02A | awakening_crypt (haneler tamam) | Mührün hanelerini topladın; Mühürlü Eşik'e dön. |
| 03 | awakening_passage | Yarıktaki sesi dinle; halkalar bir sıra bekliyor. |
| 04 | awakening_seal | Kapıyı aç; mühür üç hane ister. Haneler balkonda ve mahzende. |
| 05 | awakening_vigil | Siluetle konuş, sonra yerdeki izi takip et. |
| 05A | awakening_bellroom | Sessiz çanları uyandır; plakalar tek başına tutulmaz. |
| 06 | decay_vines | Sarmaşık kılıçla kesilmiyor. Çiçek ile bedenin bağını çöz. |
| 06A | decay_catacombs | Mahzen karanlık; sembolleri okuyup mührü aç. |
| 07 | decay_weight | İki plaka iki ağırlık ister. Taş yetmezse başka ağırlık bul. |
| 07A | decay_cistern | Su seviyesini vanalarla değiştir; üç ıslak sayfayı topla. |
| 08 | decay_greenhouse | Doğru saksıyı bul; camdaki yazı neden orası olduğunu söyler. |
| 09 | decay_shilda_wall | Bulutu aş, duvarın ardına geç; siluetin hamlesine dikkat et. |
| 10 | decay_garden | Bahçeyi uyandır; çiçekler camdaki sırayı bekliyor. |
| 10A | decay_rootworks | Üç plakayı aynı anda tut; kökler defterdeki sırayı izler. |
| 11 | library_hall | Arşivciyi dinle, Kayıt A'yı oku; rafların sırası orada. |
| 12 | library_witness | Üç tanığı dinle; rakamları anlattıkları sırayla gir. |
| 13 | library_clockroom | Saatleri ve cep saatini dinle; kadran bir sıra bekliyor. |
| 14 | library_page | Dağılmış kayıtları olayların gerçekleştiği sıraya koy. |
| 15 | library_upper_stacks | Rafları ipucundaki sırayla seç; tahta inince tırman. |
| 15A | library_archive_vault | Kasayı aç; raflar ve kadranlar tarih bekliyor. |
| 16 | library_forbidden_wing | Havadaki kesiği al; kanadın mühürlerini aş. |
| 17 | library_reading_cell | Kabin mührünü aç; duvardaki çentiklere bak. |
| 18 | experiment_cells | Hücre kayıtlarını oku; kapılar bir ağırlık bekliyor. |
| 19 | experiment_intake | Kabul kaydını oku; terazinin iki kefesini dengele. |
| 20 | experiment_circuit | Bir anahtarı yankın tutsun, ötekini sen aç. |
| 20A | experiment_twin_lab | İkiz kayıtları karşılaştır; föydeki sıra kapıyı açar. |
| 21 | experiment_authority | Yetki mührünün hanelerini hücre ve kabul kayıtlarında ara. |
| 22 | experiment_quarantine | Sisi aş; güvenli koridor bir bedenle açılır. |
| 23 | experiment_core_conduit | Damarları kayıttaki sırayla kes. |
| 24 | experiment_observation | Projektörü çalıştır ve camın ardını izle. |
| 25 | mirrors_reverse | Ayna zemininde yön ters; kırmızıya basmadan sağ uca var. |
| 26 | mirrors_dual | Yankın ters yürür; plakayı o tutsun, kapıyı sen aç. |
| 27 | mirrors_gallery | Taşı plakalara taşı; aradaki mührü ruhla kes. |
| 28 | mirrors_unbroken | Yansımanın yolunu izle, sonra Shilda ile yüzleş. |
| 29 | mirrors_labyrinth | Gerçek taşı sahtesinden ayır; son boşluğu bedeninle kapat. |
| 29A | mirrors_inverse_hall | Aynaları notlardaki sırayla yak. |
| 30 | mirrors_shrine | Sunaktaki gücü al, perdeleri aş; bir mühür parçası burada. |
| 31 | mirrors_1927 | Gece kendi kendine oynuyor. Kaydı sonuna kadar izle. |
| 32 | core_threshold | Bulutu ölümlerinle aş; cesetlerin seni korur. |
| 33 | core_ascent | Mührü kes, perdeyi aş; kapı bir yankı bekliyor. |
| 34 | core_seal_chamber | Üç bağı Ruh Kesimi'yle kes, sonra kayda dokun. |
| 35 | core_memory_vault | Sütunları olayların sırasına göre uyandır. |
| 35A | core_last_record | Kasayı dört yetinle aç; sayfalar bir veda sırası saklar. |
| 36 | core_bloom_garden | Perdeyi aş; taçları say ve taşları uyandır. |
| 37 | core (`!game_completed`) | Yankını plakaya bırak, dalgaları yen; kristal seni bekliyor. |
| 37 | core (`game_completed`) | Çekirdek sustu. Kalan odalar ve ruhlar hâlâ burada. |

Kaldırılan cevap sızıntıları (eski metinde): "Gölgenin diz çöktüğü saksının dikeninde öl" (08), "Shilda atılınca kenara çekil" (09, ad sızıntısı), "rakamları saat, çiçek, mühür sırasıyla gir" (12), "soldan sağa" (34), "Kapı açılınca sayıyı mühre yaz" (04).

### 4.4 İpuçları (`PuzzleManager.HINTS`, W2b-Flow + W2-Story)

**Kademeler:** 1 `goal` (ne yapılmalı) · 2 `orientation` (nereye/neye bakılmalı) · 3 `explicit` (çözüm). Hepsi ≤70 karakter. `goal` ve `orientation` **cevap içermez** (kod rakamı, sıra kelimesi, doğru nesne adı). `explicit` içerebilir.

**Kapı kuralı (yeni):**
- `PuzzleManager.register_fail(id)` — yanlış giriş/yanlış sıra/sıfırlanan deneme. Çağıranlar: `code_seal_base.gd`, `dial_puzzle.gd`, `sequence_shrine.gd`, `page_order_puzzle.gd`, `greenhouse_pots.gd`, `memory_shrine.gd` ve benzerleri (W2b-Flow `grep` ile tamamlar).
- Sayaç `GameState.world_memory_state["hint_fails"][id]` içinde tutulur (kayıtla birlikte saklanır).
- Ölüm sayacı: bulmaca `is_live` iken o odada ölüm → `hint_deaths[id] += 1`.
- `explicit_unlocked(id) = fails >= 3 or deaths_in_room >= death_unlock`. `death_unlock` HINT girdisinde opsiyonel; **varsayılan 1, çözümü ölüm gerektiren (ceset/plaka) bulmacalarda 2** (§6.4 S-4).
- `get_current_hint(id, tier)`: `tier == 3 and not explicit_unlocked(id)` → 2'ye düşer. Tavan `GameSettings.max_hint_tier()` korunur.
- `helper_hint_for_room` (≈800-815): `clampi(max_tier, 2, 3)` yerine `2`; `explicit_unlocked` ise `mini(3, max_tier)`.
- `get_hints` varsayılan yedeği cevapsız kalır.

**Örnekler:**

| id | goal | orientation | explicit |
|---|---|---|---|
| `awakening_passage_rings` | Halkalar belli bir sırayla dokunulmayı bekliyor. | Yarıktaki ses üç sayı fısıldıyor; saat de aynı anda durmuş. | Halkalara 3, 1, 4 sırasıyla dokun. |
| `awakening_memory_code` | Taş mühür üç haneli bir sayı bekliyor. | Hanelerden biri balkonda, ikisi mahzende saklı. | Mercek yedi, tablet iki, yatak beş: 7-2-5. |
| `library_clockroom` (kadran) | Kadran üç akrebin sırasını bekliyor. | En eski saatten başla; cep saati en son. | 1927'de üç, 1995'te dokuz, cep saati altı: 3-9-6. |

---

## §5 — Tarz rehberi ve AI-slop temizliği

### 5.1 Ritim kuralı (FA3-013)

Sorun: Shilda satırlarının ~%91'i "Kısa cümle. Kısa cümle." kalıbında.

Kural:
- Bir diyalog setinde Shilda'nın satırlarının **en fazla 1/3'ü** iki kısa cümle kalıbında olabilir.
- Her sette en az bir **uzun bileşik cümle** (50–85 karakter), en az bir **somut duyusal ayrıntı** (koku, ısı, ses, doku) bulunur.
- "…" ile yarım bırakılan cümle setsinde en fazla 1 kez.
- Aforizma yasağı: "Oda hatırlar.", "Her şeyin bir bedeli var.", "Zaman burada başka akar." tipi bağlamsız genel hükümler.
- Cevapsız biten set yok (FA3-026 `vine_hold`: son satır `@shilda`: "Onları ben bıraktım. Sana yol olsun diye.").

Örnek dönüşüm:

| Önce | Sonra |
|---|---|
| "Dur." / "Sağda bir kapı var." | "Dur. O kırmızı yarık seni yutar; daha önce yuttuğunu gördüm." |
| "Işık bana iyi gelmiyor." | "Işık bana iyi gelmiyor; cam ısındıkça ellerim titriyor." |
| "Artık kimse değil. Yürü." | "Fotoğraftakiler çoktan gitti. Saatler durduğundan beri kimse poz vermedi." |

### 5.2 Dördüncü duvar → diegetik karşılık / toast (FA3-018)

| Konum | Şimdiki | Yeni (konuşmacılı) | Toast (`queue_toast`) |
|---|---|---|---|
| `decay_greenhouse.json` `shared_seal` | "Gölge doğru saksıyı biliyor…" | §3.4.4 | — |
| `decay_catacombs.tscn:340` | "Çiçek kaynağı tükenmez…" | Noroi: "Bu saksı solmuyor; ne kadar alırsam alayım." | — |
| `memory_hazard.gd:183` | "(%s)" | — | parantez içeriği toast |
| `story_beat.gd:207-209` | "Sekiz saniyen var…" | Shilda: "Yankın uzun dayanmaz; kapı kapanmadan geç." | "Yankı süresi: 8 sn" |
| `cracked_mirror.gd:88` | "haritadan geçebilirim" | Noroi: "Kırık aynalar birbirine bağlı. Birinden ötekine geçebilirim." | "Kırık aynalar arası geçiş günlük haritasında açıldı." |
| `soul_seal.gd:119` | mekanik açıklama | — | toast |
| `clarity_spark.gd:84` | "+%10 Berraklık" | — | "Berraklık +%10" |
| `blood_thorn.gd:203` | "(Yine dokunursan bilerek ölürsün.)" | Noroi: "Bir daha dokunursam ne olacağını biliyorum." | — |
| `encounter_zone.gd:61-63` | taktik | §3.4.4 | "Gözler kızarınca atılma gelir. Son anda kenara çekil." |
| `story_beat.gd:74` | 3. tekil yedek | Noroi: "Bir şey hatırlamaya çalışıyorum." | — |
| `story_beat.gd:167` | "Kimseyi feda etmeyeceğiz" | Noroi: "Seni burada bırakmayacağım." | — |
| `keeper_controller.gd:655-657` | "Buradan…orası" | Shilda: "İleriden uzak dur. Çünkü orası güvenli değil." | — |
| `echo_manager.gd:181-189` | her yankıda aynı "Yankı notu" | yalnız **ilk** yankıda tek günlük notu | — |

Genel kalıp listesi (konuşmacılı satırda yasak): parantez içi talimat `\(.*\)`, yüzde/sayısal bonus `[+-]?%\d`, "tuş", "bas (tuşuna)", "ekran", "seviye", "checkpoint", "kaydedildi", rakamlı süre "\d+ saniye".

### 5.3 Altı derin yan oda — özgün taslak (FA3-014)

Kural: mekanik kılavuz cümleleri insan hikâyesine dönüşür; **çözüm sırası metnin içinde korunur.** Her oda 3 kayıt + 1 sunak. Konuşmacı tscn'de `Kayıt|…` ya da `Shilda|…` (isim sonrası odalar).

**05A Sessiz Çanlar** (çözüm: Gün → Yas → Gece; plakalar: beden, yankı, nöbetçi)
- RecordDay: "Kayıt|Gün çanı her sabah ilk çalardı. Denekler onu duymadan gözlerini açmazdı."
- RecordGrief: "Kayıt|Yas çanı gün ile gece arasında çalardı; o gün biri düşmüşse."
- RecordNight: "Kayıt|Gece çanını hep en son S. çalardı. Ondan sonra koridorda kimse yürümezdi."
- RecordTower: "Kayıt|Çan ipi üçe bölündü: biri bedene, biri sese, biri nöbet tutana."
- BellShrine: "Kayıt|1927'den beri hiçbiri çalmadı. Üçü birden çekilmezse çanlar susar."

**10A Kök Damarları** (çözüm: su → kök → çiçek; plakalar: taş, beden, sal)
- RecordRoot1: "Kayıt|Sera defteri, 1923. Önce su verilir; kuru köke dokunulmaz."
- RecordRoot2: "Kayıt|Kök ıslanınca uyanır. Çiçek, kök uyanmadan açmaz."
- RecordRoot3: "Kayıt|Çiçeği en son açtırın. Erken açan çiçek köke geri döner."
- Plaka kaydı: "Kayıt|Pompa durunca köke üç ağırlık bastırdık: taş, sal ve içimizden biri. — S."

**15A Kayıt Mahzeni** (çözüm ayları: Mühür 4, Son 7, Kayıt 11; raflar tarih sırası)
- intro_text: "Yankın tartıyı tutsun" → "Yankın plakayı tutsun." (kopya hatası)
- Kayıt 1: "Kayıt|Nisan 1927. Kurucu Çekirdek'i mühürledi. Bize «koruma» dedi; inandım. — S."
- Kayıt 2: "Kayıt|Temmuz, sanırım. Son satırı düzelttim; içeride takvim tutmak zorlaşıyor."
- Kayıt 3: "Kayıt|Kasım, saydığım kadarıyla. Kaydı kapattım. Okuyacak kimse kalmadı."
- Kadran notu: "Kayıt|S. her şeyi ayla yazardı. Kasanın kadranları da ay ister."
- VaultShrine: "Kayıt|Son satır S.'nin el yazısıyla: «Kimse gelmezse, saymaya devam ederim.»"

**20A İkiz Laboratuvarı** (çözüm: tartı → kesim → dosya)
- Kayıt 1: "Kayıt|Tartı: Denek 14 iki kez tartıldı. İkincisinde hafifti; fark bir sesti."
- Kayıt 2: "Kayıt|Kesim: Bağ ölçümden sonra kesilir. Ölçülmeden kesilen bağ geri bağlanır."
- Kayıt 3: "Kayıt|Dosya: Kesim yapılmadan dosya kapanmaz. Dosya her zaman en son."
- TwinShrine: "Kayıt|İkiz dedikleri: biri denek, biri yankısı. Hangisi gerçek, tartı bilmez."

**29A Ters Salon** (çözüm: Ayna → Yansıma → Gölge)
- Not 1: "Kayıt|Önce ayna. Yüzünü görmeden yansımana güvenme."
- Not 2: "Kayıt|Yansıma aynadan sonra gelir; seni değil, odanın gördüğünü gösterir."
- Not 3: "Kayıt|Gölge en sondur. Işık hepsini söndürünce geriye o kalır."
- InverseShrine: "Kayıt|Mart 1927'den beri bu salon S.'nin yansımasını göstermiyor."
  + Shilda: "Aynaya bakmayı bıraktım. Bakınca hep arkamdaki duvarı görüyorum."

**35A Son Kayıt** (çözüm: Gözlem → Kayıt → Veda)
- Sayfa 1: "Kayıt|Gözlem: Kayıt tutan önce bakar. Bakmadan yazılan kayıt eksiktir."
- Sayfa 2: "Kayıt|Kayıt: Gözlemden sonra yazılır, vedadan önce kapanır."
- Sayfa 3: "Kayıt|Veda: Son sayfa vedadır. Kimse okumasa da yazılır."
- LastShrine ("Her şeyi kaydettim; bırakmadım, izledim…" **kaldırılır**, K-19): "Kayıt|Denek 14 dosyası: açık. Kapanış koşulu: belirtilmemiş." + Noroi: "Kapanış koşulunu yazmamışlar. Demek ki ben yazacağım."

Okuma Hücresi (FA3-023): `notches` 8 → 4, `candle` 4 → 2 satır; toplam set 6–7 satır.

### 5.4 Küçük metin düzeltmeleri (tamamlayıcı)

- `decay_vines` (FA3-033): `vine_gate.gd:106` "Kılıç işlemiyor. Yalnız çiçekli bir beden bu kökü yakar." · `vine_interact.gd:21` "Bu ince dallar kılıçla kesilir; kol da aynı düğümü çözer."
- `death_manager`/`lore_point` ölüm sayısı tekil/çoğul Türkçe ekleri: "{deaths}. ölüm" biçimi korunur.

### 5.5 Audit güncelleme listesi (W2-Verify)

**`scripts/dev/lore_canon_audit.gd`**
- `REQUIRED` korunur (`"1927","1995","Araştırma Yardımcısı S."`), eklenir: `"17 Haziran 1927"`, `"Ses ve Hafıza Kliniği"`, `"Denek 14"`.
- `TEXT_REGRESSIONS` eklenir: `"on iki ölüm"`, `"Senden önce on iki"`, `"Benden önce on iki"`, `"On ikinci uyanış"`, `"Ben on iki kez öldüm"`, `"X yeter"`, `"Bellek Kliniği"`, `"Lanet, defterin"`, `"insan yılları"`, `"paratoner"`, `"benden de eski"`, `"Altmış sekiz yıl önce yazılmış"`, `"Oda senden önce konuşur"`, `"Kimseyi feda etmeyeceğiz"`, `"kurşun kalemle yazılmış"`, `"Epilog: S.'nin Defteri"`, `"Kristale dokunursam ölürüm"`, `"soldan sağa"` (yalnız `library_clockroom` ve hedeflerde).
- `"bırakmadım, izledim"` / `"Bırakmadım, izledim"`: yalnız `final_sequence.gd` beyaz listede; başka dosyada fail.
- `X_NAME_RE` korunur; tarama `Kayıt` konuşmacılı satırları ve tscn evidence alanlarını da kapsar (`mirrors_1927` ve sonrası hariç).
- `SHILDA_HUMAN_PHRASES` korunur (gözlem öncesi yasak).
- Yeni uyarı: `Shilda`/`@shilda`/`Kayıt`/`Arşivci` konuşmacılı satırda Shilda'yı kastederek büyük harfli "Gölge" (Noroi alıntısı hariç).
- Yeni uyarı: `"68"` / `"altmış sekiz"` ODA 21 öncesi odalarda (flag dalı hariç).

**`scripts/dev/dialogue_lint_audit.gd`**
- `BANNED_ROOTS` ("hatıra","bellek") **korunur**.
- Yeni kural `shilda_rhythm` (warn): set başına `^[^.?!…]{1,30}[.!?] [^.?!…]{1,30}[.!?]$` eşleşen Shilda satırı oranı > %35.
- Yeni kural `fourth_wall` (fail): konuşmacılı satırda §5.2 kalıpları.
- Yeni kural `deaths_placeholder` (fail): `{deaths}` içeren JSON seti varsa `dialogue_data.gd` değiştirme desteği bulunmalı.
- `MAX_DIALOGUE 90`, `MAX_HINT 70` korunur; HUD hedefleri de `MAX_HINT` ile ölçülür.

**`clue_solvability_audit.gd`**: 314 yalnız geçit; 725'in üç kaynağı (teleskop, tablet, yatak) var mı; `awakening_seal_echo_recall.gd` "725" / "7-2-5" **içermiyor** mu; HINT `goal`/`orientation` alanlarında çözüm rakamı yok mu.

**`story_fill_audit`**: 6 yan oda ≥3 kayıt + sunak; `intro_text` kopyası yok; Balkon/Mahzen/`memory_shrine`/`nook_record`/Sarnıç için pre ve post metin var.

**`story_flags_audit`**: `shilda_past_discovered` yalnız `experiment_authority` akışında set edilir; `game_completed` yalnız `final_sequence.gd`; okuyucular: `s_room_shrine.gd`, `CampaignObjectives` (core, s_room); `keeper_controller` güven teklifi `core` bölge koşulu taşıyor.

**`final_sequence_audit`**: X kıymık satırı ("Çekirdek kıymığı") var; together ve apart kapanışlarının ikisi de var; "bırakmadım, izledim" tam bir kez; `_souls_verdict` iki metni var; kapanışta "geri dönemezsin" kesin ifadesi **yok** (K-18).

**Diğer:** `e2e_runner.gd:247` isim sahnesi denetimi korunur ("Ben Shilda." yok); `traversal_bot_audit` Mahzen'i kritik yola ekler; 314/725 testleri §4.1 listesi.

---

## §6 — Uygulama sırası ve kabul

### 6.1 Sıra

1. **W2b-Flow (Batch 3)** — önce altyapı, metin değiştirmeden:
   1. `dialogue_data.gd` `{deaths}` desteği; `lore_point.gd` `deaths<=0` dalı.
   2. 725 altyapısı (§4.1 adım 1-3, 5, 7, 9, 10) + kayıt göçü.
   3. İpucu kademe kapısı + `register_fail` + `hint_fails` / `hint_deaths` (§4.4).
   4. `queue_toast` yönlendirmesi için konuşmacısız satır yardımcı fonksiyonu.
   5. Mühür parçası çıkış kapıları (§4.2); keeper güven teklifi bölge kilidi.
   6. Flag dalları: `shilda_past_discovered` (Balkon, Mahzen, `memory_shrine`, `nook_record`, Sarnıç), `game_completed` (s_room, core hedefi), `deaths` (ODA 01 hedefi/ClockHint).
   7. `CampaignObjectives` tablosu (§4.3) ve dinamik dallar.
   8. İsim sahnesinin toplu atlanmadığını doğrula.
2. **W2-Story (Batch 4)** — perde perde metin (§1.4, §2.2, §3.4–3.6, §5.2–5.4), final, README.
3. **W2-Verify (Batch 4)** — §5.5 audit güncellemeleri; ardından tam koşu.

### 6.2 Komutlar

```bash
bash docs/gelistirme/run_audit.sh --full
```

### 6.3 Kabul kriterleri

- [ ] `run_audit.sh --full` yeşil; yeni kurallar (`shilda_rhythm` hariç) fail vermiyor.
- [ ] `grep -rn "on iki\|On iki" data/dialogue scenes/rooms scripts` sonuçlarında yalnız §2.2 istisnaları.
- [ ] `grep -rn "Bellek\|bellek" data/dialogue scenes/rooms` boş.
- [ ] "X" harfi `mirrors_1927` öncesi hiçbir oyun metninde yok (`X_NAME_RE`).
- [ ] ODA 01'de ilk ölümden önce ölümsüzlük ima eden metin/hedef yok.
- [ ] ODA 09 hedefinde ve diyaloglarında "Shilda" adı yok.
- [ ] Mühürlü Eşik 725 ile açılıyor; 314 yalnız geçit; eski kayıtlar göçle kilitlenmiyor.
- [ ] 47 hedef ≤70 karakter, hiçbiri kod/sıra cevabı içermiyor.
- [ ] Kademe 3 ipucu 3 hata veya ölüm eşiği öncesi görünmüyor.
- [ ] "bırakmadım, izledim" yalnız finalde.
- [ ] Final: kıymık satırı + bedel/yön kapanışı iki varyantta da var.
- [ ] `PROGRESS.md` ve `README.md` güncel (orkestratör/W2-Story).

### 6.4 Açık sorular (kullanıcı/CEO onayı gerekir)

| # | Soru | Öneri |
|---|---|---|
| S-1 | Noroi'nin sesini kaybettiği yakın kim? | Bölüm II'ye bırak. Bölüm I'de yüz yırtık, cinsiyet/yakınlık belirtilmez. Balkon mektubundaki "Anne" bir 1920'ler deneğine aittir. |
| S-2 | Oyun sonrası serbest dolaşımda Noroi ölünce yine dönüyor; "kıymık gitti" ile çelişir mi? | Kapanış metni bilinçli olarak "geri getirmeyebilir" der (K-18). Bölüm II'de bedel mekaniğe bağlanabilir. Kesin "geri dönemezsin" istenirse oyun sonrası dolaşımın da çerçevelenmesi gerekir. |
| S-3 | 725 ile Mahzen (02A) fiilen zorunlu oluyor. | Kabul et; kapıyı görünür yap. Alternatif: 2. ve 5. haneyi Balkon'a taşımak (Mahzen yeniden isteğe bağlı olur ama Balkon kalabalıklaşır). |
| S-4 | Ceset/plaka bulmacalarında ölüm zaten çözümün parçası; ölüm eşiği 1 olursa açık çözüm erken açılır. | Bu bulmacalarda `death_unlock = 2`. |
| S-5 | Arşivci kim? | Bölüm I'de açıklanmaz; kütüphaneye bağlı bir yankı olarak kalır. |
