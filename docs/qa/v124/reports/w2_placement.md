# W2 · Ara sahne yerleşimi ve ritim (v1.24)

Tarih: 23 Aralık 2026. Yöntem: **kod ve metin okuma + web kaynakları**. Godot çalıştırılmadı, ekran görüntüsü alınmadı; aşağıdaki "oluyor" cümleleri kodun söylediğidir. Oyun dosyalarında değişiklik yapılmadı.

Okunan sürümler: `cinematic_overlay.gd` 23 Aralık 08:58, `cinematic_shots.gd` 08:53, `final_sequence.gd` 09:00. Bu üç dosya başka ajanda; onlara ait maddeler **[bitince doğrula]** diye işaretli. Satır numaraları kayabilir.

## Özet

- **P0 bulunmadı.** Kullanıcının iki isteği yeni oynatıcının kodunda var: yazılar yalnız dokunuşla ilerliyor (`cinematic_overlay.gd:547`) ve konuşma kapandıktan sonra sahneden önce 1,2 sn bekleniyor (`:24`, `:180`).
- **Asıl sorun metin sırası.** cs03 ve cs04'te diyalog, sahnenin göstereceğini hemen önce anlatıyor. cs01, oyuncunun az önce yüz yüze konuştuğu kişiyi yabancı gibi tanıtıyor.
- **Oyun 40 değil 31 oda:** 30 ana yol + 1 yan oda (01A). Kaynak: `scripts/autoload/room_manager.gd`.

## 1. Akış

| Sahne | Oda | Tetik | Hemen öncesi | Bayrak | Sonrası |
|---|---|---|---|---|---|
| cs01 | 04 awakening_vigil | Konuşma bitmiş ve gölge izi çözülmüş (`keeper_controller.gd:915–931`) | Genelde bulmaca çözümü | `cs_seen_cs01…`, sonra `vigil_parted` + kayıt | Aynı oda; Shilda bir de oyunda kaybolur (`:939`) |
| cs02 | 09 decay_garden | Shilda ile konuşma (`shilda_garden_trust.gd:57–77`) | 4 satır diyalog | `cs_seen_cs02…`, `shilda_garden_beat` + kayıt | Aynı oda, geçit açılır |
| cs05 | 13 library_page | Sayfa bulmacası (`page_order_puzzle.gd:140–191`) | 5 + 2 satır diyalog | `cs_seen_cs05…`, `memory_book_taken` + kayıt | 2 satır diyalog, kapı vurgusu |
| cs03 | 16 experiment_intake | Kabul Terminali'ne dokunma (`experiment_intake.tscn:27–28, 50`) | 5 satır diyalog | `cs_seen_cs03…` | Aynı oda, terazi bulmacası |
| cs04 | 25 mirrors_1927 | Yankıya dokunma (`mirrors_1927.tscn:12–31`) | 13 satır diyalog | Bulmaca sahneden **önce** kaydedilir, sonra `cs_seen_cs04…` | Aynı oda |
| fin02b | 30 core | Final akışı (`final_sequence.gd:903–910`) | X'in tek satırı | Bayrak yok (`play_clip`) | Noroi diz çökmüş, 9 satır diyalog |
| cs06 (birlikte / ayrı) | 30 core | Kaçış koşusu bitince (`final_sequence.gd:298`) | Kısa koşu | Zorla oynar (`force=true`) | Siyahtan bölüm kartı ve jenerik |

Hiçbiri dövüşün ortasında açılmıyor; sahne sırasında düşman ve tehlikeler duruyor (UiGate).

**Uzunluk** (çekim / satır): cs01 5/7, cs02 3/6, cs03 3/6, cs04 3/5, cs05 2/4, cs06 2/4, fin02b 4/7. Uzunluklar makul; sorun, önlerindeki diyalogla toplam yük.

## 2. Ritim

- **Sahne odaları:** 04, 09, 13, 16, 25, 30. **En uzun boşluk 17–24: sekiz oda, hiç sahne yok.**
- **En ağır yığın:** final. Yaklaşık 45 diyalog satırı + 2 sahne. İkinci: oda 13, 7 satır + sahne + 2 satır.
- **Aynı bilgiyi tekrar eden yerler:**
  - "Her seferinde unuttun": cs02 (`cinematic_shots.gd:88`), `page_order_puzzle.gd:177`, cs05 (`:153`), `page_order_puzzle.gd:190`, `experiment_intake.json:7–8`, `mirrors_gallery.json:9`.
  - 1927 gecesi: `mirrors_1927.json:10–16`, cs04, sonra `night_window` 20–25.
  - Kıymık: fin02b, ardından `final_sequence.gd:250, 252, 273` (birlikte) veya `:289` (ayrı).
- **Erken açılan bilgi:** `core_memory_vault.json:11` (oda 28) kıymığı adıyla söylüyor; fin02b'nin (oda 30) sürprizi zayıflıyor. cs02 "unuttun" diyerek cs05'in bulgusunu dört oda önce veriyor.

## 3. Bulgular

### P1

**1. cs04 kendi açıklamasından sonra geliyor.** `data/dialogue/mirrors_1927.json:10–17`, `scenes/rooms/mirrors_1927.tscn:12–31`
10, 11, 14 ve 16. satırlar saati, dışarıdan kilidi ve camın arkasındaki kişiyi anlatıyor; sahne bunları sonra gösteriyor.
Öneri: `echo` setini ikiye böl. 5–9 kalsın ("Geçti artık. Yanımda dur yeter." son satır) → cs04 → yeni `echo_after` setinde 10–17. Böylece X'in adı sahneden sonra gelir ve gördüğümüze tepki olur.

**2. cs03'ün içeriği diyalogda önceden söyleniyor.** `data/dialogue/experiment_intake.json:5–9`
Yıl, klinik, imza, silinen hafıza ve göğüsteki işlem önce okunuyor, sonra izleniyor. Son satır bulmaca ipucu taşıyor ve hemen ardından gelen 6 satırlık sahnenin altında kalıyor.
Öneri: önce yalnız 5–6. satırlar → cs03 → yeni `file_after` seti: 8. satır (çiçek), sonra 9. satırın yalnız ipucu bölümü. 7. satırı kaldır; bilgi günlükteki kanıt metninde kalsın.

**3. cs03 tamamen kaçırılabilir.** `experiment_intake.tscn:41, 50` ve `ScaleGate`
Kapı ve terazi geçidi yalnız ağırlık taşına bağlı; terminale dokunmadan çıkılabiliyor. Hedef metni kaydı okumayı söylüyor (`campaign_objectives.gd:29`) ama zorlamıyor.
Öneri: sahne görülmediyse sağ kapıda bir kez engellemeyen uyarı: Shilda, "Kendi kaydına bakmadan mı gidiyorsun?" Kesin görülsün isteniyorsa kapıya `intake_file` şartı eklenir.

**4. cs01 metni yaşananla çelişiyor.** `cinematic_shots.gd:38–60` **[bitince doğrula]**, `keeper_controller.gd:915–940`
Oyuncu Shilda ile yüz yüze konuşup sorularını yanıtlıyor; sahne ardından "Koridorun ucunda biri duruyor" diyor. Sahnede kaybolan Shilda, oyunda ikinci kez kayboluyor.
Öneri: yeri kalsın, metin değişsin:
- s2: "Burada düşen, düştüğü yerde kalıyor." (hiç ölmemiş oyuncuya da uyar)
- s3: "Koridorun ucunda durdu." / "Her uyanışını oradan izlemiş."
- s4: "Adını söylemedi."
- s5 aynı kalsın.
- `play_disappear()` yerine Shilda perde kapalıyken gizlensin.

**5. cs01'den önce nefes yok.** `cinematic_overlay.gd:180–185` **[bitince doğrula]**
Nefes yalnız son diyaloğun kapanışından sayılıyor. cs01 genelde bulmaca çözülünce açıldığı için çözüm anı görülmeden kararıyor.
Öneri: `play_once` için `min_breath` parametresi; `keeper_controller.gd:931` 1,2 sn versin. Ayrı bir zamanlayıcı kullanılmasın: girdi o sürede açık kalır, oyuncu odadan çıkabilir.

**6. "Geç" tek basışta bütün sahneyi yakıyor.** `cinematic_overlay.gd:652, 790–806, 908–911` **[bitince doğrula]**
Onay yok, telefonun geri tuşu da aynı işi yapıyor, sahne "görüldü" yazılıyor ve oyuncu için tekrar izleme yok.
Öneri: ilk basış düğmeyi 2 sn "Geçilsin mi?" yapsın, ikinci basış geçsin; geri tuşu aynı yolu izlesin. Dokunma alanı 68×30 yerine en az 96×44 olsun.

**7. Sahne bitince oyuna sert dönülüyor.** `cinematic_overlay.gd:914–938` **[bitince doğrula]**
0,22 sn'de siyaha gidiyor, sonra oda bir anda beliriyor. cs05 ve fin02b'den sonra diyalog hemen açılabiliyor.
Öneri: siyahtan odaya 0,4–0,5 sn açılış; girdi açılış bitince verilsin; sonraki diyalogdan önce yaklaşık 0,4 sn boşluk. cs06 hariç: o zaten siyahtan bölüm kartına geçiyor.

**8. cs02'ye yol tarifiyle giriliyor.** `shilda_garden_trust.gd:67–77`
"Arşiv kapısı sağda. Seni ben geçireceğim." cümlesinden sonra itiraf başlıyor; sahneden sonra kapanış sözü yok.
Öneri: 67. satır yerine "Dur. Gitmeden bilmen gereken bir şey var." → cs02 → bayraklar ve kayıt → "Arşiv kapısı sağda. Seni ben geçireceğim."

### P2

**9. 17–24 arası boşluk.** En uygun yer oda 21, çentik konuşmasının sonu (`mirrors_gallery.json:5–11`). 1–2 çekimlik kısa bir sahne yeter; beklemedeki "Noroi'nin ilk ölümü" fikri buraya uyuyor. Yeni resim gerektirir: **kullanıcı kararı.**

**10. "Unuttun" tekrarı.** cs02'de "Sen her seferinde unuttun." satırını kaldır (`cinematic_shots.gd:88`) **[bitince doğrula]**; ilk söyleyen cs05 olsun. `page_order_puzzle.gd:177` → "Unutulanların Kitabı. Aç, kendin gör." `:190` → "Burada daha önce de öldüm… ve seni hatırlamadım."

**11. cs05 öncesi kapak bilgisi iki kez.** `page_order_puzzle.gd:176` → "Sayfanın altında kızıl ciltli bir kitap duruyor." Adı sahne söylesin.

**12. Kıymık erken açılıyor ve finalde tekrarlanıyor.** `core_memory_vault.json:11` → "Ölüm sonrası hafıza kaybı gözlendi; yalnızca beden geri döndü." Finalde `:273` kalkabilir; `:252` ve `:274` yeterli **[bitince doğrula]**.

**13. cs06 tonu.** "İkiniz de özgürsünüz." (`cinematic_shots.gd:162`), "Bir daha ölürsen geri döner misin, bilmiyorum" sözünden hemen sonra fazla kesin. Öneri: "İkiniz de dışarıdasınız." **[bitince doğrula]**

**14. Konuşmacı adı sabit.** `page_order_puzzle.gd:144, 146, 147, 177, 191` "Shilda" yazıyor; `GameState.keeper_speaker_name()` kullanılmalı.

**15. cs04 yarıda kalırsa kolay kaybolur.** Bulmaca sahneden önce kaydediliyor; uygulama o sırada kapanırsa sahne ancak yankıya yeniden dokununca oynar. Öneri: odaya girişte "çözüldü ama görülmedi" durumunu denetle ve oynat. cs01'de benzer durum var: Shilda ile yeniden konuşmak gerekiyor (`keeper_controller.gd:752`).

**16. Yanıltıcı ad.** `experiment_intake.tscn:27` `CoatCinematicScript`, paltoya değil terminale bağlı → `AdmissionCinematicScript`.

## 4. Kenar durumlar (koddan)

| Durum | Sonuç | Değerlendirme |
|---|---|---|
| Sahne sırasında ölüm isteği | Bekletilir, sahne bitince bir kez denenir (`death_manager.gd:141–170`) | Sahne biter bitmez ölünebilir; oyunda denenmeli |
| Ölüm / ele geçirilme sahneyi keserse | İptal, "görüldü" yazılmaz (`cinematic_overlay.gd:386`) | Doğru |
| Duraklatma menüsü açıksa | Sayaçlar durur, kaldığı yerden sürer (`:423`) | Doğru |
| Geri tuşu | Menü açmaz, sahneyi geçer | Bulgu 6 |
| Arka plana atma | Kayıt yazılır, sahne dokunuş bekler | Doğru |
| O kayıttan yükleme | "Görüldü" yoktur; tekrar tetiğe bağlı | Bulgu 15 |
| İkinci kez girme | Bir kez oynar; fin02b ve cs06 her finalde oynar | Doğru |
| Tetiklemeden çıkma | cs03 kaçar | Bulgu 3 |
| İki sahne isteği üst üste | Sıraya girer, açık diyaloğu bekler (`:157`) | Doğru |

## 5. Gerçek oyunlar

| Kaynak | Bulunan |
|---|---|
| [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/allow-players-to-progress-through-text-prompts-at-their-own-pace/) | Yazı zamanlayıcıyla değil oyuncunun hareketiyle ilerlemeli |
| [Xbox XAG 116](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/116) | Ori and the Will of the Wisps'te metin, tuşa basılana dek kalıyor. Dragon Quest XI S'te otomatik oynatma açılıp kapanıyor |
| [Xbox XAG 109](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/109) | Sahneyi tekrar izleme ya da yazılı özet. Örnek: Tell Me Why, Dragon Quest XI S |
| [Persona 5 kontrolleri](https://samurai-gamers.com/persona-5/basic-game-controls-3/) (ikincil) | İlk basış duraklatır, ikinci basış sahneyi geçer; konuşma geçmişi ve hızlı ileri var |
| [Genshin Impact, GameWith](https://gamewith.net/genshin-impact/article/show/23507) (ikincil) | Otomatik mod 1.2'de geldi; seçim gerekince duruyor |
| [Ender Lilies, RPGFan](https://www.rpgfan.com/review/ender-lillies-quietus-of-the-knights/) (inceleme) | Hikâyenin çoğu boss sonrası, görsel romana benzer sahnelerle anlatılıyor |
| [GRIS söyleşisi](https://digitallydownloaded.net/?p=66732) | Kamera birçok anda geri çekilip bütün sahneyi gösteriyor |

**Doğrulanamadı:** Limbus Company'nin sahne tekrar bölümü ("Theater") yalnız [arama sonucunda](https://limbuscompany.wiki.gg/wiki/Theater) göründü, sayfa okunamadı. Hollow Knight ve Library of Ruina için geçme, geçmiş ya da otomatik mod kaynağı bulunamadı. Tetik öncesi nefesin süresi için de kaynak yok; 1,2 sn bizim seçimimiz, telefonda hissedilerek ayarlanmalı.

### Bizde uygulanacak 8 madde

1. Dokunmadan ilerlemeyen yazı korunsun (kodda var).
2. Geçme iki basışlı olsun (Persona 5; bulgu 6).
3. Günlüğe "Anılar" bölümü: görülen sahneler tekrar izlensin (XAG 109).
4. Konuşma ve sahne satırları için geçmiş ekranı (Persona 5).
5. İsteğe bağlı otomatik mod: varsayılan **kapalı**, seçimde durur (Genshin, DQ XI S).
6. İlk sahnede bir kez yazılı ipucu: "Devam etmek için dokun". Şu an yalnız yanıp sönen işaret var. (Bizim önerimiz.)
7. Sahne, büyük olayın hemen ardından gelsin, açıklama sahneden sonra konuşulsun (Ender Lilies'in boss sonrası düzeninden uyarlama; bulgu 1–2).
8. Her sahnede en az bir geri çekilen geniş kadraj; en uygunu cs06'nın ufku (GRIS).

3, 4 ve 5 yeni özellik; v1.24'e yetişmek zorunda değil.

## 6. Bitince doğrulanacaklar

- Bulgu 4–7, 10, 12 ve 13'ün başka ajandaki dosyalara düşen bölümleri.
- `final_sequence.gd` 08:58–09:00 arasında yarım durumdaydı (534 satır, `play()` yok). **09:00:29 sürümünde düzeldi**; HEAD'e göre fark yalnız test modu satırı ve yeni klip çağrısı. İş bitince satır sayısına bir kez daha bakılsın.
- X'in uzanma pozu, fin02b öncesindeki nefeste ekranda görünüyor (`:904`); duruşu gözle kontrol edilmeli.
- Finalin tamamı telefonda ya da test kopyasında baştan sona oynanmalı; bu incelemede oynanmadı.
