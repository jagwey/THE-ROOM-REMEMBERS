# D3b — Hikâye Tutarlılığı, Hayalet Oda ve AI-Slop Denetimi (v1.22.0)

- **Ajan:** D3b · claudeAgent / claude-opus-5-5 · salt-analiz (oyun dosyalarına dokunulmadı)
- **Commit:** `1c34fb2` (v1.22.0) · Godot 4.7.2
- **Yöntem:** Kod ve JSON içindeki string'ler `dosya:satır` olarak döküldü (~1220 satır kod/JSON metni). 31 aktif `.tscn` odanın `script/source` içi metinleri de döküldü (~280 satır). Her aday bulgu kaynakta `grep`/`sed` ile yeniden doğrulandı. Headless Godot çalıştırılmadı.
- **Kapsam:** 31 aktif oda (`ROOM_ORDER`), aktif `data/dialogue/*.json`, `scripts/story/*` (`campaign_objectives.gd`, `final_sequence.gd`, `story_beat.gd`, `shilda_garden_trust.gd`, `page_order_puzzle.gd`, `library_witness_room.gd`), `scripts/autoload/puzzle_manager.gd` (HINTS 300-563, ROOM_PUZZLES 568-600), `game_state.gd` (zaman çizelgesi 505-552, mühür hanesi 330-355, `is_shilda_named` 391), `scripts/ui/journal_ui.gd` (480-505), `scripts/ui/cinematic_overlay.gd` (CUTSCENES 33-50), `scripts/keeper/keeper_controller.gd` (isim sahnesi 170-190, 905-925), `scripts/world/lore_point.gd` (`say_inline` 230-242).
- **Emekli 16 oda:** Diskte bulunmaları alarm sayılmadı. Yalnız aktif metin, ipucu, günlük ve koddan bu odalara giden atıflar raporlandı.

## Özet

| Önem | Sayı |
|---|---|
| P0 | 0 |
| P1 | 6 |
| P2 | 16 |

P0 yok: metin kaynaklı softlock bulunmadı. İsim ifşası (`is_shilda_named`) ve `@shilda`/`Shilda|` konuşmacı çözümü doğru çalışıyor (bkz. "Doğrulanan ve sorun olmayanlar").

---

## P1 bulguları

### D3b-01 · P1 · HAYALET-ODA / GÖRSEL-UI: Günlükteki mühür notu emekli Mahzen'e bağlı, aktif oyunda hep `7-?-?` kalıyor
- **Dosya:** `scripts/ui/journal_ui.gd:489-493`, `scripts/autoload/puzzle_manager.gd:57-64`, `scripts/autoload/game_state.gd:14`
- **Alıntı:** `notes.append({"title": "Mühür: " + "-".join(digits), "body": "İzler balkondaki mercekte, mahzendeki tablette ve yatakta."})`
- **Kanıt:** Not koşulsuz ekleniyor. `SEAL_CODE := "725"`. "2" ve "5" haneleri yalnız `awakening_crypt_pages` ve `awakening_crypt_bed` çözülünce öğreniliyor (`puzzle_manager.gd:61-64`). Bu iki bulmaca emekli `awakening_crypt` odasında. `awakening_memory_code` bulmacası da yalnız emekli `awakening_seal.tscn` ve `decay_catacombs.tscn` içinde. Sonuç: oyuncunun günlüğünde oyun boyunca "Mühür: 7-?-?" ve var olmayan "mahzendeki tablet" yazıyor. Bu, çözülemeyecek bir bulmaca izlenimi veriyor.
- **Düzeltme:** `_append_world_traces` içindeki mühür satırını kaldır ya da `if PuzzleManager.is_solved(&"awakening_memory_code") or GameState.player_progress_knowledge.has("seal_digits")` koşuluna bağla. Mahzen cümlesini metinden sil.

### D3b-02 · P1 · MANTIK: "S. = Shilda" ifşası resmî sahneden 4 oda önce, üstelik aynı odada kendi içinde çelişkili
- **Dosya:** `scenes/rooms/library_forbidden_wing.tscn:121-122` (oda 15) ile `scenes/rooms/experiment_authority.tscn:12` (oda 19, resmî ifşa)
- **Alıntı (oda 15):** `Shilda|Kimse gelmezse saymaya devam ederim demişti.` → hemen ardından `Shilda|Adımı unutmamanın tek yoluydu.` / `Shilda|Kurucu kapıyı koruma bahanesiyle mühürlediğinde içeride yalnız kaldım.`
- **Alıntı (oda 19):** `S. … 1927'de kapatma talebini yazan sendin.` / `Bendim, Noroi. Araştırma Yardımcısı S. — Shilda.`
- **Sorun:** (a) Oda 15'te Shilda, «S.» çentiklerini birinci tekil sahipleniyor ("Adımı…", "içeride yalnız kaldım"). Böylece oda 19'daki "Bendim, Noroi" ifşası boşa düşüyor. (b) Aynı diyalog bloğunda Shilda S.'den önce üçüncü şahıs gibi söz ediyor ("…demişti"), bir satır sonra kendisi olduğunu söylüyor. Bu metin içi tutarsızlık.
- **Düzeltme:** Oda 15'teki Shilda satırlarını kaçamak yap; örneğin `Shilda|Bu duvarı ben de saydım. Kimin attığını sorma… henüz.` ve `Shilda|Kurucu kapıyı mühürlediğinde biri içeride kaldı.` "Adımı unutmamanın…" satırını oda 19'daki ifşadan sonraya taşı (örneğin experiment_authority'nin kapanış satırı).

### D3b-03 · P1 · MANTIK: Finalde X "izledim" diyor, sinematik 4 "arkasına bakmadan yürüdü" diyor
- **Dosya:** `scripts/story/final_sequence.gd:105-106` ile `scripts/ui/cinematic_overlay.gd:49` (`cs04_night_1927`, `mirrors_1927.tscn:23`'te oynuyor)
- **Alıntı:** `["Noroi", "Bizi burada bıraktın."], ["X", "Bırakmadım, izledim. Kayıt böyle daha temiz."]` ile `"Kurucu X kapıyı dışarıdan kilitledi — ve arkasına bakmadan yürüdü."`
- **Sorun:** Oyuncunun final öncesi son gördüğü sinematik, X'in gidip bir daha bakmadığını kesin dille söylüyor. Finaldeki büyük ters köşe ise X'in hep izlediği. Biri ötekini yalanlıyor ve sinematik yalancı anlatıcı olarak kurulmamış.
- **Düzeltme:** cs04'ün 2. satırını `"Kurucu X kapıyı dışarıdan kilitledi — ve camın ardından izlemeye başladı."` yap, ya da finali sinematikle uyumlu hâle getir: `"Gitmedim. Yalnızca bakmadım; kayıt bakar."`

### D3b-04 · P1 · MANTIK: Shilda finalde "kaza değil miydi?" diye soruyor, ama kapatma talebini yazan oydu
- **Dosya:** `scripts/story/final_sequence.gd:107-108`
- **Alıntı:** `["Shilda", "O gün bir kaza değil miydi?"], ["X", "Hayır, Shilda."]`
- **Çelişki:** `experiment_authority.tscn:12` → `9 Mart 1927 kapatma talebi — Araştırma Yardımcısı S. (Shilda): REDDEDİLDİ.` ve `Kurucu'nun yardımcısıydım; durdurmak istedim, izin vermedi.` Ayrıca `cinematic_overlay.gd:48`: `"17 Haziran 1927, 03:14. Bu bir kaza değildi."` (final öncesi oynuyor). Tehlikeyi önceden bilip deneyi durdurmaya çalışan biri 68 yıl sonra "kaza" sanıyor olamaz. Oyuncu da cevabı zaten sinematikten biliyor.
- **Düzeltme:** `["Shilda", "Kapıyı kilitlediğinizi biliyordum. Ama bizi izlediğinizi… bilmiyordum."]`, ya da `["Shilda", "Talebimi reddettiğinizde bunun bir deney olduğunu anlamalıydım."]`

### D3b-05 · P1 · MANTIK: "İlk çiçek" iki farklı yılda; satır emekli Yeraltı Mezarı'ndan kopyalanmış
- **Dosya:** `scenes/rooms/awakening_s_room.tscn:83` ile `scenes/rooms/decay_vines.tscn:38` (S.'nin Günlüğü II)
- **Alıntı:** `Kayıt|Sera: “Pazartesi, 1927. S. ilk çiçeği buldu.”` ile `Mart 1923. Seradaki ilk kırmızı çiçeği ben buldum.`
- **Kanıt:** Aynı "Pazartesi, 1927" satırı emekli `decay_catacombs.tscn:231,233`'te de var, yani taşınma sırasında elden geçirilmemiş. Aynı odada `Kayıt|Salon: “Okuma izni: yalnız S. Kimse ona sormadı.”` satırı da emekli okuma hücresi bağlamından kalmış ve aktif haritada karşılığı belirsiz.
- **Düzeltme:** `Kayıt|Sera: “Mart 1923. S. ilk kırmızı çiçeği buldu.”` "Salon" satırını aktif bir odaya bağla (ör. `Kayıt|Kütüphane: “Yasak kanat anahtarı: yalnız S.”`) ya da sil.

### D3b-06 · P1 · HAYALET-ODA / MANTIK: Günlük IV emekli "gözlem odası"na atıf yapıyor ve kanon dışı "müdür" terimini kullanıyor
- **Dosya:** `scenes/rooms/experiment_intake.tscn:30` (S.'nin Günlüğü IV ve kanıt notu)
- **Alıntı:** `Gözlem odasında defter tutarken bir sayının yanlış olduğunu gördüm; müdüre gösterince beni susturdu ve odayı kilitledi.` / kanıt: `1926. S. gözlem kayıtlarında yanlış bir sayı buldu; müdür onu susturup odayı kilitledi.`
- **Sorun:** "Gözlem odası", emekli `experiment_observation`a (fallback: `experiment_authority`) gidiyor. Aktif "Gözlem Hücreleri" (`experiment_cells`) ise başka bir yer. Kanonda otorite hep "Kurucu" (cinematic cs04, forbidden_wing:121, authority:12). "Müdür" yalnız burada geçiyor ve oyuncuya üçüncü bir figür varmış gibi okunuyor.
- **Düzeltme:** `Yetki masasında defter tutarken bir sayının yanlış olduğunu gördüm; Kurucu'ya gösterince beni susturdu ve masayı kilitledi.` Kanıt notunda da "müdür" → "Kurucu".

---

## P2 bulguları

### D3b-07 · P2 · HAYALET-ODA: Ölü ipucu `awakening_memory_code` "ikisi mahzende" diyor
- `scripts/autoload/puzzle_manager.gd:326-328`: `"Hanelerden biri balkonda, ikisi mahzende saklı."` / `"Mercek yedi, tablet iki, yatak beş: 7-2-5."`
- Bulmaca ROOM_PUZZLES'ta yok, yalnız emekli odalarda kurulu (`awakening_seal_echo_recall.gd` → `awakening_seal.tscn`, `decay_catacombs.tscn`). Ancak `LEGACY_ROOM_DONE` üzerinden `awakening_passage`a bağlı.
- **Düzeltme:** HINTS girdisini ve LEGACY bağını kaldır ya da metni "emekli" etiketiyle dondur. D3b-01 ile birlikte temizle.

### D3b-08 · P2 · HAYALET-ODA: Var olmayan "C hücresi" ipucu
- `scripts/autoload/puzzle_manager.gd:556`: `"C hücresinin kapısı kapalı; son kayıt içeride."` (`experiment_cell_c`)
- Aktif `experiment_cells.tscn`'de yalnız A/B kaydı ve `experiment_cells_seen` var (`:17` "Hücre Kaydı (A: 4 · B: 1)"). `experiment_cell_c` yalnız `story_beat.gd:48`, `save_manager.gd` ve HINTS içinde geçiyor, hiçbir aktif sahnede yok.
- **Düzeltme:** `experiment_cell_b`/`experiment_cell_c` HINTS girdilerini sil ya da kodu `story_beat.gd` ile birlikte "emekli" bloğuna taşı.

### D3b-09 · P2 · HAYALET-ODA / MANTIK: Ölü `library_shelf_order` ipucu aktif sırayla çelişiyor
- `scripts/autoload/puzzle_manager.gd:471-473`: `"Ses, mühür, çiçek."` Aktif `library_hall`/`library_witness` sırası Saat→Çiçek→Mühür (2-5-1, `library_witness_room.gd:2`). `library_shelf_order` hiçbir sahnede yok.
- **Düzeltme:** Girdiyi kaldır. Yeniden kullanılacaksa sırayı aktif kanona göre güncelle.

### D3b-10 · P2 · MANTIK / AI-SLOP: `memory_*` ipuçları yanlış oda adı ve yanlış mekanik veriyor
- `scripts/autoload/puzzle_manager.gd:526` `"Saat odasında kırık bir anı…"`: `memory_kutuphane` aslında `library_page` ("Unutulmuş Sayfa") odasında çözülüyor, "Saatler Odası"nda değil.
- `:531` `"Devre odasında…"`: `memory_deney` aslında `experiment_intake` ("Kabul Odası") odasında, "Yankı Devresi"nde değil.
- `:536` `"Aynalı odada…"`: belirsiz. Gerçek oda `mirrors_gallery` ("Bedenler Galerisi").
- `:528` `"Eylül 1924, Şubat 1925, Haziran 1925 sırasıyla dokun."`: `library_page.tscn` `memory_kutuphane`ı tek etkileşimle `mark_solved` ediyor, sıralı dokunma yok (`ordered_relic` yalnız `experiment_intake`ta).
- **Düzeltme:** Hedef metinlerini `RoomManager.ROOM_TITLES_TR` ile üret. Tek tıklı odalar için "explicit" kademesini `"Günlük sayfasını oku."` yap.

### D3b-11 · P2 · HAYALET-ODA: Zaman çizelgesi kilidi emekli `library_reading_cell` ziyaretine bakıyor
- `scripts/autoload/game_state.gd:532`: `"unlocked": diary > 0 or has_story_flag(&"shilda_past_discovered") or _visited("library_reading_cell")`
- Aktif oyunda üçüncü koşul hiç doğru olmaz. Eski kayıtlarda ise fallback yüzünden yanlış pozitif verebilir.
- **Düzeltme:** `_visited("library_page")` (Günlük III odası) yap ya da koşulu sil.

### D3b-12 · P2 · DEBUG / HAYALET-ODA: `campaign_objectives.gd` içinde ölü Mahzen hedefi ve bayat oda sayısı
- `scripts/story/campaign_objectives.gd:49-50`: `## Eski dal (Mühürlü Eşik emekli)…` / `const CRYPT_DIGITS_DONE := "Mahzenin anısı seninle; geçide geri dön."` Bu sabit `all_objective_texts()` (`:82`) içinde döndüğü için metin denetimleri hayalet cümleyi "aktif" sayıyor.
- `:77` yorumu "36 oda" diyor, aktif sayı 31.
- **Düzeltme:** Sabiti `all_objective_texts()` dışına al ya da sil. Yorumu "31 oda" yap.

### D3b-13 · P2 · KARMAŞIKLIK: Kodlar ilk okumada açıkça veriliyor, bulmaca anlamsızlaşıyor
- `scenes/rooms/experiment_authority.tscn:12`: ilk kayıt satırı `"…REDDEDİLDİ. Yetki Mührü kodu: 4-1-8."`. Ardından `"Yetki Mührü doğrulama özeti — Hücre A: 4 · Hücre B: 1 · Kabul 1995: 8. (Kod: 4-1-8)"` ve Noroi `"Üç hane de burada yazılı: 4-1-8."` geliyor. Yani 4-1-8 üç kez yazıyor.
- `scenes/rooms/experiment_cells.tscn:17`: `"Hafıza Koruma Deneyi — Hücre Kaydı (A: 4 · B: 1)."`, `experiment_intake.tscn:56`: `"Son hane: sekiz (8)"`, `library_clockroom.tscn:48`: `"Kadranlar sırayla: 1927 (3), 1995 (9), 03:14 (6)"`.
- Hane toplama zinciri (cells → intake → authority) son odada kodun düz yazılmasıyla boşa çıkıyor. İpucu sistemi (`HINT_DEATH_UNLOCK`) zaten kademeli yardım veriyor.
- **Düzeltme:** authority:12'deki ilk satırdan `Yetki Mührü kodu: 4-1-8` ekini çıkar. Özet satırı yalnız `experiment_cells_seen` ve `memory_deney` çözülmüşse göster.

### D3b-14 · P2 · MANTIK: "Mührü ancak birlikte kırarız" ile "tek başıma" seçeneği
- `scenes/rooms/mirrors_shrine.tscn:133`: `"Çekirdek'teki mührü ancak birlikte kırarız."` ile `scenes/rooms/core_bloom_garden.tscn:62`: `const OPT_ALONE := "Buradan tek başıma çıkacağım."`
- `final_sequence.gd:130`'da iki varyantta da Noroi `"Mührü kırdık."` diyor, yani mekanik çelişki yok. Ama "ancak birlikte" kesinliği yalnız seçeneğini tonsal olarak anlamsızlaştırıyor.
- **Düzeltme:** `"Çekirdek'teki mühür ikimizi de istiyor. Sonrası senin kararın."`

### D3b-15 · P2 · MANTIK: Üç ayrı "kilitlendik" tarihi, hangisinin hangisi olduğu belirsiz
- `library_forbidden_wing.tscn:121`: `Kayıt|Nisan 1927: Kurucu koruma bahanesiyle mühürledi.` + Shilda `"…mühürlediğinde içeride yalnız kaldım."`
- `experiment_authority.tscn:12`: `9 Mart 1927 kapatma talebi… REDDEDİLDİ.`
- `cinematic_overlay.gd:48-49` / `game_state.gd` 1927 kartı: `17 Haziran 1927, 03:14… kapıyı dışarıdan kilitledi.`
- Nisan'da kanat mühürlenip Shilda içeride kaldıysa, Haziran gecesi ikinci bir kilitlenme gibi okunuyor. Metinde "kanat" ile "tesis" ayrımı yok.
- **Düzeltme:** forbidden_wing satırını `Nisan 1927: Kurucu yasak kanadı koruma bahanesiyle kapattı.` yap. Shilda'nın "içeride yalnız kaldım" satırını Haziran gecesine bağla.

### D3b-16 · P2 · MANTIK: "Kapı dışarıdan kapandı" iki farklı gece için aynı kalıpla kullanılıyor
- `scenes/rooms/core_memory_vault.tscn:118`: `Kayıt|Denek 14, kabul gecesi. Kapı dışarıdan kapandı.` (1995) ile `scenes/rooms/mirrors_1927.tscn:60`: `…çıkış dışarıdan mühürlenir.` (1927)
- Ardışık son odalarda aynı cümle kalıbı, oyuncuya iki gecenin aynı olduğunu düşündürüyor.
- **Düzeltme:** vault:118 → `Kayıt|Denek 14, 1995 kabul gecesi. Transfer kapısı arkasından kilitlendi.`

### D3b-17 · P2 · AI-SLOP: Mühür yuvalarından biri "mühür" diye adlandırılmış
- `scenes/rooms/library_witness.tscn:179`: `"Mühürde üç boşluk var: saat, çiçek, mühür."` (ipucu `puzzle_manager.gd:378`: `"Üç tanığı dinle, mühre 2-5-1 gir."`)
- Mührün içindeki "mühür" yuvası kendini tekrarlayan, çeviri kokan bir yapı.
- **Düzeltme:** Üçüncü tanığın sembolünü ayrı adlandır, ör. `"saat, çiçek, kilit"`. Tanık etiketini de aynı şekilde güncelle.

### D3b-18 · P2 · AI-SLOP: Engelleyici mesajlarda kişi ve ses tutarsızlığı
- `scenes/rooms/library_forbidden_wing.tscn:80` ve `scenes/rooms/mirrors_shrine.tscn:84`: `"Mühür parçası olmadan bu kanattan/tapınaktan çıkamazsın."` (2. tekil, anlatıcı)
- `scenes/rooms/mirrors_unbroken.tscn:132`: `"Kırılmayan Ayna'da Shilda seni bekliyor."` (2. tekil)
- Diğer kapı ve engel satırları Noroi'nin 1. tekil iç sesi (ör. forbidden_wing:113 `"Bu mühür, ilk mühür çözülmeden kıpırdamıyor."`).
- **Düzeltme:** `"Mühür parçası olmadan bu kanattan çıkamam."`, `"Shilda beni Kırılmayan Ayna'da bekliyor."`

### D3b-19 · P2 · AI-SLOP: Bağlamsız ve kriptik balkon satırları
- `scenes/rooms/awakening_balcony.tscn:40`: `"Merceğin kenarına biri yedi çentik kazımış."` / `"Dışarıyı görebildiğimiz son yıl."`, `:51`: `"Yataklar boş değildi."`
- "Yedi" mühür hanesine (D3b-01) atıf yapıyor ama o hane sistemi aktif oyunda tamamlanamıyor. "Yataklar" satırı ise balkonda yatak olmadığı için yerinden kopuk.
- **Düzeltme:** Mühür hanesi temizlenince "yedi çentik" satırını forbidden_wing'deki çentik motifine bağla (ör. `"Merceğin kenarına çentik atılmış; birisi günleri buradan da saymış."`). `:51`'i kaldır ya da yatak/hücre bağlamı olan odaya taşı.

### D3b-20 · P2 · AI-SLOP: Terminoloji ikiliği (Yankı / Ses İzi / Anı Kaydı / Kayıt)
- Etkileşim etiketleri "Ses İzi" diyor (`echo_point.gd:27`, `echo_interactable.gd:26`, `interact_glow.gd:46,211`, `hud_controller.gd:1914`). Diyalog ve hedef metinleri ise aynı nesneye çoğunlukla "yankı" diyor (aktif metinlerde ~44 geçiş). "Anı Kaydı" (`ordered_relic.gd:81`, `lore_point.gd:112`) ile konuşmacı "Kayıt" (~23 `Kayıt|` satırı) ayrı kavramlar ama ikisi de "kayıt" kökünü taşıyor.
- **Düzeltme:** Tek bir sözlük seç: nesne = "Ses İzi", fiil/olay = "yankı" ("Ses İzi'ni dinle, yankı fısıldadı"). Bunu `docs/specs` altına terim tablosu olarak yaz. Hedef metinlerini (campaign_objectives) etiketle eşleştir.

### D3b-21 · P2 · HAYALET-ODA (hijyen): Emekli odaların diyalog JSON'ları ve kod girdileri
- `data/dialogue/{core_ascent,decay_cistern,experiment_observation,library_reading_cell,library_upper_stacks}.json` diskte duruyor. Yükleyiciler yalnız emekli sahnelerde: `scripts/world/page_pickup.gd:100` (decay_cistern "diary"), `scripts/world/observation_echo.gd:10` (`ROOM_ID := &"experiment_observation"`).
- `scripts/camera/follow_camera.gd:20` `"library_upper_stacks": ZOOM_WIDE`, `scripts/autoload/soul_manager.gd:30-31` (experiment_observation ruh id'leri; `soul_manager.gd:16`'daki yorum zararsız diyor), `scripts/main.gd:45,47` `from_core_ascent` spawn'ları.
- Oyuncuya görünmüyor, ama metin denetimlerinde gürültü yaratıyor ve tekrar bağlanma riski taşıyor.
- **Düzeltme:** `docs/archive/` ya da `data/dialogue/_retired/` altına taşı. Ölü sözlük girdilerini `RETIRED_ROOM_FALLBACK` yorumuyla işaretle.

### D3b-22 · P2 · MANTIK: `core_vault_order` ipucunda "Son" tarih gibi sayılıyor
- `scripts/autoload/puzzle_manager.gd:468`: `"1927, sonra 1995, sonra Son."` Oda metni "üç tarih sütunu" anlatıyor, ama üçüncüsü tarih değil, "Son Kayıt" başlığı.
- **Düzeltme:** `"1927, sonra 1995, en son da 'Son Kayıt' sütunu."`

---

## Doğrulanan ve sorun olmayanlar (yanlış alarm olarak elendi)
- **Shilda adı:** Tek kaynak `GameState.is_shilda_named()` (`game_state.gd:391`). Ad `keeper_controller.gd:924` `say_with("Noroi","Ben Noroi.", set_shilda_named(true))` ile öğreniliyor. Geç oda yedeği `:187`. `awakening_balcony.tscn:39-40`'taki literal `Shilda|` konuşmacısı `lore_point.gd:238` tarafından `keeper_speaker_name()`e çevriliyor, isimsiz oyuncu "???" görür. Erken isim sızıntısı yok.
- **cs02 "Adım Shilda."** (`cinematic_overlay.gd:40`): `shilda_garden_trust.gd:65` → `decay_garden` (oda 10), isim sahnesinden (vigil) sonra. Uyumlu.
- **cs03** (`experiment_intake`) "Kaybettiğin bir sesi geri almak için imzaladın" ile `experiment_intake.tscn:71` Palto satırı uyumlu.
- **68 yıl** (1927→1995): `experiment_authority:12` ve `final_sequence.gd:101` tutarlı.
- **Final varyantları:** `final_sequence.gd:135-152` together/alone dalları ve ruh hükmü (`:160-167`) suçlama içermiyor, K-18 notuyla uyumlu.
- **`decay_shilda_wall`:** hedef (`campaign_objectives.gd:21` "kılıç değil başka bir darbe"), ipucu (`puzzle_manager.gd:356-358`) ve oda metni (`decay_shilda_wall.tscn:20` "gölgenin darbesi") çelişmiyor.
- **`mirrors_labyrinth.tscn:97`** "tuğla, gecenin odasında…": `mirrors_1927.tscn`'de tuğla etkileşimi mevcut.

## Kapsam dışı ve doğrulanamayanlar
- Headless Godot çalıştırılmadı. `HINTS` girdilerinin HUD'da hangi koşulda göründüğü (ROOM_PUZZLES dışındaki id'ler için) çalışma zamanında doğrulanmadı. D3b-07/08/09/10 bu yüzden P2.
- Terminoloji sayıları (D3b-20) `grep -F` ile yapılmış ham sayımlar. Bağlamsal ayrım elle yapılmadı.
