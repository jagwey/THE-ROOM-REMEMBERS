# N1 — Anlatı düzeltmeleri (uygulama raporu)

Kaynak: `narrative.md` + ana thread kararları. 1. turda 32 dosya değişti ve `scripts/dev/v123_narrative_audit.gd` eklendi; 2. turda kilitli 9 dosya (Bölüm 4 + ODA 30 hedef/ipucu + `CANON_SPINE_2026.md`) tamamlandı ve denetim 255 kontrole çıkarıldı. Commit yok, `PROGRESS.md` ve `README.md`'ye dokunulmadı.

**Kök nedenler:** (1) ölüm-unutma dili K-09'dan önce yazılmış; (2) kaldırılan 16 odanın ve sonradan eklenen ara sahnelerin metni eski kalmış; (3) `ordered_relic`, yankı ve bazı `lore_point`'lerde "bir kez" bayrağı yok.

## 1. Bölüm 3 maddeleri

| # | Durum | Eski → yeni (dosya) |
|---|---|---|
| 1 | uygulandı (karar 3) | `cinematic_overlay.gd:44-45` "O sesi bir daha duymak için imza attın." → "Belgeyi kendin imzaladın; o gece hafızanı sildiler." · "Göğsündeki kıymık seni ölümden döndürüyor; bedeli her seferinde unutmak." → "Göğsünün solunda bir iz kaldı. Oraya ne koyduklarını kayda geçmediler." Video karesine bakıldı: Noroi sol göğsünü tutuyor, kırmızı ışık var; çelişki yok. |
| 2 | uygulandı (karar 4) | `final_sequence.gd:225` Shilda: "Göğsündeki kıymığı söktünüz… Onu hayatta tutan oydu!" → "Göğsünden ne çıkardınız öyle…?" Kıymığı ilk X söylüyor. Akışa ve bayraklara dokunulmadı. |
| 3 | uygulandı (2. tur) | `keeper_controller.gd`: ODA 29'da "tek başıma" (`final_choice_together == false`) seçen oyuncuya ODA 30'da güven teklifi açılmaz; Shilda "Kristal orada. Yolunu kesmeyeceğim." der. Bkz. Bölüm 4. |
| 4 | uygulandı (1. + 2. tur) | 1. tur: `corpse.gd:570` "Yine unuttum. Ellerim yolu benden iyi biliyor." → "Bedenim kaldı. Yol hâlâ aklımda." · `:563` "Uyu ve unut." → "Biraz dinlen." · `:568` "Çiçeği bırakanı hatırlamıyorum." → "Çiçeği kimin bıraktığını göremedim." · `core_bloom_garden.tscn` "Her uyandığımda seni yeniden yabancı sandım. Artık ne olduğunu biliyorum." → "Başta seni yabancı sandım. Artık kim olduğunu biliyorum." · `main.gd` "Bir boşluk var. Az önce ne yapıyordum?" → "Bir an dalmışım. Nerede kalmıştım?" 2. tur: `death_manager.gd` ilk ölüm satırları ve `keeper_controller.gd` yas satırları (Bölüm 4). |
| 5 | uygulandı (karar 2) | `library_hall.tscn`, 7 satır, aşağıda. Rapordaki "Toplarsan çıkış açıldığında serbest kalırlar" görev metni gibi durduğu için alınmadı. |
| 6 | uygulandı (b, c, d, e); a kısmen | `game_state.gd`: "Klinik Kuruluşu / Ses ve Hafıza Kliniği açıldı…" → "İlk Defter / Tesiste deney başladı…" (kilit koşulu aynı; sızıntı yapan ad gitti). 1927 maddesi ODA 25'e kadar "Duran Saatler / Duvar saatleri 03:14'te durmuş. O gece ne olduğu kayıtlarda yok.", sonra eski metin. "BUGÜN · 03:14" → "BUGÜN". `experiment_authority.tscn` kanıtı "17 Haziran'da" → "Haziran 1927'de". `library_forbidden_wing.tscn` "Haziran'da bütün kapıları mühürleyip gitti." → "Haziran'da kapılar kilitlendi, ben içeride kaldım." |
| 7 | uygulandı (karar 6) | `corpse.gd:521` `begins_with("awakening")` → `== "awakening_passage"`; `echo_manager.gd` kaydı düşmüş ceset yankısı artık 3-1-4'e değil genel yankıya düşüyor. "Bunu kim bıraktı?" → "Demek bedenim gerçekten burada kaldı." |
| 8 | uygulandı | `awakening_vigil.json` "O kırmızı yarığa yaklaşma. Seni daha önce de yuttu." → "Şu gölgelere dikkat et. Biri seni kapıya götürür, ötekiler yanıltır." · "Yine sen. O yarığa her düşüşünü saydım." → "Yine sen. O gölgelerden yalnız biri doğru yolu bilir." · `awakening_vigil.tscn` "Bu sayfayı hatırlıyorum." → "O defterin yeri burası değil. Bırak." |
| 9 | uygulandı, c hariç | `awakening_s_room.tscn` "Anne, burada gökyüzü yok." → "Her yıl merceğe bir çentik attım." · "Salon: Okuma izni: yalnız S." → "Yasak kanat: Deney aksarsa kayıtları S. tutacak." · `s_room_shrine.gd` "Lanet bu defterin yarım kaldığı yerde başladı" → "Mühür beni bu defterin yarım kaldığı gece tuttu". **c uygulanmadı:** "2 Aralık 1927" kalıyor (karar 1). |
| 10 | uygulandı | `library_page.tscn` "Eksik sayfalar Saatler Odası'nda." → "Koparılan sayfaları buraya sakladım." (kanıt metni ve `s_room_shrine.gd` eşi dahil). |
| 11 | uygulandı, daha kısa | `experiment_intake.tscn` "Yetki defterindeki sayılardan biri tutmuyor." → "Kabul defterinde yazan sayı, hücrelerdekiyle tutmuyor." Rapordaki "on üç ad" alınmadı: oyuncunun sayamadığı yeni bir rakam açardı. |
| 12 | uygulandı | `library_clockroom.tscn` 3. kadran etiketi "03:14" → "Cep Saati" (hedefi 6). |
| 13 | uygulandı (2. tur) | `mirrors_labyrinth.tscn` `Shard`: yaşlı yüz dili kaldırıldı ("Kırık camda kendi yüzüm var. Gözlerim yorgun, sanki bu yolu defalarca yürümüşüm."), `evidence_body` ve `repeat_line` güncellendi. Bkz. Bölüm 4. |
| 14 | uygulandı | `mirrors_shrine.tscn` "Mührü tek başına kıramazsın. İkiniz de aynı kapının önündesiniz." → "Mührü kırmaya yaklaştın. Shilda hâlâ aynı kapının önünde." · "Mührün öbür yarısında benim adım kazılı." → "Mührün öbür yarısı. İkisi birbirine oturuyor." · "İki isim, tek mühür…" → "İki parça da tamam. Artık Çekirdek kapısı açılır." |
| 15 | uygulandı | `core_memory_vault.tscn` "Emilim gerçekleşmedi. Çekirdek kaydı açık bıraktı." → "Ölümden sonra kayıt kapanmadı. Çekirdek onu açık bıraktı." · json "Fotoğrafın arkasında benim yazım var…" → "Fotoğrafın iki yarısı da bende. Arkasında benim yazım…" · "Yüzü yırtılmış." → "Yüzü yok." |
| 16 | uygulandı, `journal_ui` hariç | Balkon ve `echo_manager.gd` yedi → altı çentik · `corpse.gd:554` "içeride biri ağlıyordu" → "koridor sessizdi" · `room_ambient.gd` "bir nefes var" → "ince bir esinti var", "Masalardan biri hâlâ sıcak." → "Masadaki kâğıt hâlâ kıpırdıyor." · cs04 "Klinikteki" → "Tesisteki". **`journal_ui.gd:528` bırakıldı:** yalnız eski kayıtta görünüyor. |

**ODA 10 yeni sahne:**
> Arşivci: Yavaş bas. Bu tesiste yedi ses dolaşıyor, ikisi bu rafların arasında.
> Noroi: Kimin sesi bunlar?
> Arşivci: Adlarını hatırlamıyorlar. Her geleni kapıyı kilitleyen sanıp saldırıyorlar.
> Arşivci: O kapı açılana kadar da çıkamazlar.
> Noroi: Kapıyı kim kilitledi?
> Arşivci: Kurucu hakkında iki kayıt var: birinde kurtarıcı, ötekinde kapıyı kilitleyen.
> Arşivci: Kayıt A'nın kenarında bir sıra yazılı: önce Saat, sonra Çiçek, en son Mühür.

`soul_manager` sayımı doğrulandı: toplam 7, 2'si bu odada. "Bu sırayı bozarsan kilit kendini toplar." satırı 7 satır sınırı için çıktı; yalnız uyarıydı.

**Çentik "yedi" kod mu?** Hayır. `memory_seal.gd`, `balcony_telescope` ve `awakening_memory_code` hiçbir sahnede kullanılmıyor; `SEAL_CODE "725"` yalnız eski kayıt geçişinde duruyor.

## 2. "Vay be" önerileri

| # | Durum | Metin |
|---|---|---|
| 1 | uygulandı | `pocket_watch_inspect.gd`: "Saat durmuş. Tıkırtı ondan değil, göğsümün solundan geliyor. Kalbim olmalı." |
| 2 | uygulandı | "Kayışı kopmuş, akrebi altıda. Duvardaki üçü on dört geçe durmuş." |
| 3 | uygulandı | Balkon: "Kırık bir dürbün. Merceğin kenarına altı çentik atılmış." Kimin attığı söylenmiyor. |
| 4 | **uygulanmadı** | ODA 01 görüntüsünde yatağın yanında çiçek yok; çiçekler sağdaki büyük çalı. |
| 5 | uygulandı | `library_clockroom.json`: "En arkada, camın gerisinde uzun bir gölge daha duruyor." |

## 3. Tekrarlar (rapor Bölüm 2)

Uzun konuşma bir kez, sonra kısa satır. Bayraklar kayıtta tutuluyor.

| Rapor no | Kısa satır / davranış |
|---|---|
| 1 plaka | "Plaka boş. Üstünde bir beden kalmalı." |
| 3, 9 yankılar | ODA 03: "Sayı: üç, bir, dört." ODA 11 yankıları aynı metin, göz buğulanması yok |
| 4, 5 balkon | "Boşluk geniş. Bedenim köprü olursa karşıya geçerim." / "Yırtık fotoğraf. Öbür yarısı burada değil." |
| 6 sera camı | "Kilitte 1923 yazıyor. Silüet diz çöktüğü yere bakmamı söyledi." |
| 7 çiçek | "Aynı kırmızı çiçek." + gerekirse kime sorulacağı |
| 10 saatler | "1927 saati. Akrebi üçte kalmış." / "1995 saati. Akrebi dokuzda kalmış." |
| 11 kabul, palto | "Kabul kaydım. Köşedeki not: son hane sekiz." / "Paltom. Cebinden saatimin kayışı ve fotoğrafın öbür yarısı çıktı." |
| 14 gece 1927 | "17 Haziran 1927, 03:14. Altında X imzası." |
| 17 perde | "Yürüyerek olmaz. Gölge Atılması gerek." / "Çizgi yine itiyor." |
| 18 S.'nin odası | "Notların hepsi aynı elden. Altlarında aynı harf: S." / "Defter Haziran 1927'de yarım kalıyor. Son satırın mürekkebi dağılmış." |
| 2, 8, 12, 13, 15, 16 | uygulandı (2. tur, Bölüm 4): kan dikeni, ters oda, ayna labirenti, eşik/mühür ara konuşmaları ve bölge konuşmaları |

Kod: `ordered_relic.gd` yeni `repeat_line` alanı. `lore_point.gd` sonradan açılan konuşmayı (geçmiş / oyun bitti) ayrı anahtarla tutuyor; kısa satır onu yutmuyor.

## 4. İkinci tur — kilitli dosyalar ve ek düzeltmeler (uygulandı)

Diğer işçilerin değişiklikleri korunarak uygulandı. Geçerli test sonuçları Bölüm 5'te.

**`scripts/keeper/keeper_controller.gd`**
- İlk ölüm yası: "Kalk. Bu kez unutmamaya çalış." → "Kalk. Yol yarım kaldı." ("Bedenin soğuyor. Oda onu burada tutacak." korundu.)
- Tekrar ölüm fısıltısı: "Yine unuttun." → "Yine düştün."
- ODA 30 güven teklifi: `EndingManager.explicit_final_choice()` kontrolüyle bahçede "tek başıma" (`false`) diyene güven teklifi açılmıyor; bunun yerine "Kristal orada. Yolunu kesmeyeceğim." diyor. "Birlikte" seçip güveni zaten kaydedilmişse mevcut "Kristal önümüzde. Hazırsan yaklaş." dalına düşüyor; seçim yapmamış ya da güven kaydı eksikse teklif bir kez çıkıyor.
- `_queue_stage_talk`: `library_witness` özel satırından sonra `library`, `experiment`, `core` için `stage_talk_<bölge>` bayrağı (`player_progress_knowledge`); ilk sefer tam konuşma, sonraki dokunuşlarda tek satır ("Kapıları açmaya devam et." / "Burada oyalanma." / "Yanındayım.").

**`scripts/autoload/death_manager.gd`**
- İlk ölüm tepkisi: "Neredeyim?" → "Öldüm… ama geri geldim." · "Bir şeyi unuttum." → "Bedenim hâlâ orada duruyor."
- Yorum: "Karakter unutkanlığı" → "İlk ölüm tepkisi".

**`scripts/story/story_beat.gd`**
- `_core_threshold`: `core_threshold_talk` bayrağı varsa kısa tekrar ("Eşik bir beden istiyor. Kristale yürürüm."); ilk tam konuşma iptal edilmeden biterse bayrak yazılır.
- `_core_seal_chamber`: `PuzzleManager.is_solved(&"core_seal")` ise kısa tekrar ("Üç bağ da koptu.").

**`scripts/world/blood_thorn.gd`**
- Sebepsiz ölüm riskine karşı `DEATH_WARNING` ("Bir kez daha dokunursam ölürüm, bedenim burada kalır.") her odada her ilk dokunuşta söylenir (kısaltılmaz, kayda bağlanmaz); `body_line` korunur.
- Eski kapanış "Bir daha dokunursam ne olacağını biliyorum." kalktı; açık uyarı onun yerine geçti.
- Yalnız süs cümlesi ("Kırmızı kristal. Dikenleri nabız gibi atıyor.") `blood_thorn_seen` bayrağıyla kayıt başına bir kez çalar.

**`scripts/world/control_invert.gd`**
- Uzun giriş satırı `invert_spoke_<oda>` bayrağıyla kayıt başına bir kez; sonraki her girişte kısa uyarı (`REENTRY_LINE = "Yine ters."`) çalar.
- Çıkış satırı `invert_exit_<oda>` bayrağıyla kayıt başına bir kez (yalnız o girişte giriş satırı duyulduysa).

**`scenes/rooms/mirrors_labyrinth.tscn`**
- `Hint`: `repeat_line = "Noroi|Taşlar tavandaki aynada. Mavi olan sağlam, soluk kırmızı sahte."` eklendi.
- `Shard`: "Kırık camda kendi yüzüm var. Gözlerim yorgun, sanki bu yolu defalarca yürümüşüm." · `evidence_body` = "Kırık camda kendi yüzümü gördüm, gözlerim yorgundu. Kenarında yazıyor: o gecenin kaydı tapınağın ötesindeki odada." · `repeat_line` = "Noroi|Kenarındaki yazı aynı: o gecenin kaydı tapınağın ötesinde."

**`scripts/story/campaign_objectives.gd` & `scripts/autoload/puzzle_manager.gd`**
- ODA 30 savunma sonrası ruhlar akarken hedef: `CORE_SOULS_FLOWING` ("Ruhlar kristale akıyor."); ruhlar kristale yerleşince tek seferlik izleyici (`_refresh_when_souls_settle`) HUD'u kendiliğinden `CORE_LAST_TOUCH` ("Ruhlar arındı. Mührü kırmak için kristale son kez dokun.") metnine geçirir.
- `puzzle_manager.gd`: bu turda değişmedi. İçindeki `core_last_touch` ipucu V1'in işi. İpucu yalnız günlük/yardımda görünüyor (bkz. Bölüm 6).

**`docs/specs/CANON_SPINE_2026.md`**
- Eski "yedi çentik" (`:274, :422`) → "altı çentik" ve eski ODA 05 "kırmızı yarık" satırları (`:288, :542`) güncel gölge metniyle eşitlendi.

`echo_interactable.gd` için değişiklik gerekmiyor; tekrarı `EchoManager` hallediyor.

## 5. Testler

### 1. Tur (`trr n1` kopyası)
28 denetim çalıştı: hepsi `rc=0`, düşen kontrol yok, SCRIPT ERROR yok.
- `v123_narrative_audit`: düzenleme öncesi 22/38 → sonrası 75/0.
- **Bilinçli değişen test beklentisi (tek):** `clue_solvability_audit.gd` 3. kadran etiketi "03:14" → "Cep Saati".

### İkinci tur (`trr n1` kopyası, 22 Aralık 15:01–15:10)
Son kodla 20 koşu: hepsi `rc=0`, düşen kontrol yok, SCRIPT ERROR yok. 12:32'de `/tmp/trr_n1_fo` kopyasında alınan eski sonuçlar sonraki düzenlemeleri kapsamadığı için buradan çıkarıldı.

| Denetim | Sonuç |
|---|---|
| `v123_narrative_audit` | 255 geçti, 0 hata |
| `v123_mechanics_audit` m1, m2, m3, m4, m5 | beşi de 0 hata |
| `v123_mirror_audit` (mirrors_reverse, mirrors_labyrinth) | 75 kontrol, 0 hata |
| `v123_ui_audit` | 0 hata |
| `dialogue_lint_audit` | 0 hata |
| `death_loop_audit` | 0 hata |
| `final_sequence_audit` | 0 hata |
| `controls_audit`, `door_controls_audit` | 0 hata |
| `touch_controls_layout_audit` | 2580 kontrol, 0 hata |
| `clue_solvability_audit` | 67 geçti, 0 hata |
| `softlock_phase0_audit` | 16 geçti, 0 hata |
| `save_robust_audit`, `save_robustness_audit` | 0 hata |
| `v122_regression_audit` | 69 geçti, 0 hata |
| `thematic_canon_audit` | 0 hata |

- İlk denemede m2 10 hata verdi. Neden: sonradan eklenen `corpse_bridge.png` test kopyasında içe aktarılmamıştı ve `blood_thorn.gd` yüklenemiyordu. `trr n1 import` sonrası bütün liste baştan koşuldu.
- Bu koşu sürerken başka bir iş `final_sequence.gd`, `core_crystal.gd`, `soul_seal.gd`, `soul_slash_wave.gd` ve `trace_shade.gd` dosyalarını değiştirdi. Yeni haliyle narrative, final_sequence, m5, v122_regression, softlock ve death_loop tekrar koşuldu: 0 hata. Diğerleri tekrar koşulmadı.
- `v123_narrative_audit` ODA 29 → ODA 30 bağını da sınıyor: "tek başıma" diyene teklif çıkmıyor; seçim yoksa ya da "birlikte" denip güven kaydı eksikse teklif çıkıyor.

**Ekran görüntüleri** (1280x720, gerçek nesneye dokunularak; dördü de kutuya sığıyor): [diken uyarısı](n1_shots/thorn_warning_first_touch.png) 3 satır · [kırık cam, ilk](n1_shots/labyrinth_shard_first.png) 3 satır · [kırık cam, tekrar](n1_shots/labyrinth_shard_repeat.png) 2 satır · [labirent ipucu, tekrar](n1_shots/labyrinth_hint_repeat.png) 2 satır.

## 6. Kalan notlar

- Eski kayıtlarda önceden toplanmış kanıtlar eski metniyle kalır; `record_evidence` üzerine yazmıyor.
- "Sen unutursun. Oda hatırlar." (başlık, jenerik) bilerek kaldı; K-09'a göre 1995'te silinen hafızayla uyumlu.
- Ekranda yalnız ODA 12 kadran etiketine bakıldı ("Cep Saati · 6 ✓" 114/120 px, sığıyor); konuşma uzunlukları `dialogue_lint_audit` (`line_length=0`, `hint_length=0`) ile denetlendi.
- ODA 29'da "Birlikte yürüyelim, Shilda." aynı anda güveni de kaydediyor. Bu yüzden normal oyunda ODA 30'da teklif yerine "Kristal önümüzde. Hazırsan yaklaş." çıkıyor. Bu, ikinci turdan önce de böyleydi.
- Son dalgadan sonra ruhlar akarken (2–3 sn) günlük açılırsa ipucu erken olarak "Ruhlar arındı…" diyor. HUD hedefi doğru; `puzzle_manager.gd` ipucuna dokunulmadı.
- `CANON_SPINE_2026.md` "altı çentik" satırının yanında (ve ODA 02 satırında) hâlâ "hane 7" yazıyor. `echo_manager.gd` `balcony_telescope` kaydındaki `"seal_digit": "7"` de duruyor. İkisi de kaldırılmış 7-2-5 mührüne ait; oyunda görünmüyor. Silinip silinmeyeceği ana thread'in kararı.
