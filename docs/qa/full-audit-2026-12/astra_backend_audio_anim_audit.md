# THE ROOM REMEMBERS · Teknik denetim

13 Aralık 2026 · Kaynak v1.20.9 (`project.godot:9`) · Kayıt şeması 6 · Godot 4.7.2.stable.official.ed1daf0bf

## Yönetici özeti

**0 P0 · 5 P1 · 7 P2.** Öncelik oyuncunun ilerlemesini korumak. Uygulama yalnız yedek kaldığında kaydı atlayabiliyor. Yazma hatasında yeni oyun en güncel devam dosyasını silebiliyor, mobil kayıt başarılı görünebiliyor ve final diske geçmeden izlenmiş sayılabiliyor. Ayrıca dört bozuk alanla dört ayrı betik hatası üretildi. Bu beş bulguyu sürüm öncesinde kapatmayı öneriyorum.

Normal başlık → oyun → 47 oda → üç kez başlığa dön ve devam et akışında **0 hata, 0 uyarı, 0 yetim düğüm, 0 RID sızıntısı** görüldü. Ses etkinleştirilince Devam Et sonrası yanlış bölge sesleri, üst üste binen ödül sesleri, miks taşması ve hızlı kapanışta ObjectDB uyarıları ortaya çıktı. Hata enjeksiyonu ve erken çıkış ölçümleri aşağıda normal akıştan ayrı verildi.

| Denetim | Ölçüm |
|---|---|
| Ses dosyaları | 0 OGG, 0 WAV. `assets/audio/` yok. Godot içinde 48 geçerli mono PCM akışı, 1.737.302 örnek, 0 sessiz akış, 0 tekil örnek kırpılması |
| Ses çağrıları | Oyun kodunda ses yöneticisine 67 dış çağrı, geliştirme kodunda 9. Sahnelerde 9 ses anahtarı ataması. Çözülemeyen üretim anahtarı 0 |
| Animasyon | 63 doğrudan `.play()` çağrı noktası, 50 sprite çağrısı. 27 klip, 141 kare kullanımı, 12 döngü, 15 tek seferlik. Boş veya sınır dışı kare 0 |
| Oda kaynakları | 47/47 oda, 559 `ext_resource` (130 ayrı yol), 153 `texture_path` (21 ayrı yol). Geçersiz yol 0 |
| Arka plan ve fizik | 23 PNG, 29 açık `bg_region`, 22 alternatif duvar, 714 çarpışma nesnesi. Pasif odalarda 32.510 kontrolde açık kalan katman/maske 0 |
| Yönetim ve regresyon | 18 autoload, ayrıca statik GameSettings, 25 sinyal bağlantı noktası. 10 proje denetiminde 1.053 PASS, 0 FAIL |

## P1 · Kayıt ve ilerleme

### P1-1 · Ana dosya yokken sağlam yedek başlıktan erişilemiyor

**Kaynak** — `scripts/autoload/save_manager.gd:132–133, 228–236, 335–347, 366–378`, `scripts/main.gd:140`, `scripts/ui/session_menu.gd:68,262`.

**Tekrar** — Devam dosyası olmayan oturumda `decay_garden` kaydı yazıldı. Ana dosya aynı dizinde `.bak` adına taşındı. Bu durum eski dosyanın taşınmasıyla yeni dosyanın yerleştirilmesi arasındaki kesintiyi temsil ediyor. Başlığa dönünce `has_save=false`, `_read_with_fallback(...) != null`, etkin oda `awakening`. Başlık ve Main, yedeği okuyabilecek yükleyiciye ulaşamıyor. Ters yönde, okunamayan tek bir dosyanın varlığı da Devam Et için yeterli görülüyor.

**Düzeltme** — Ana ve devam kayıtlarının geçerli adaylarını yan etkisiz tek işlevde seçin. Her ikisi için ana dosya, `.bak`, `.prev` sırasını koruyun. İki grubun geçerli sonuçlarını `save_serial` ile karşılaştırın. Menü ve yükleyici aynı seçim sonucunu kullansın. Yalnız `.bak`, yalnız `.prev`, yalnız devam yedeği ve tümü geçersiz durumlarını gerçek başlık açılışıyla sınayın.

### P1-2 · Yeni oyun yazılamadığında en güncel devam kaydı kayboluyor

**Kaynak** — `scripts/autoload/save_manager.gd:114–128, 288–292`, `scripts/ui/session_menu.gd:756–758`, `scripts/dev/save_robustness_audit.gd:159–165`.

**Tekrar** — Önce eski kalıcı kayıt, sonra yalnız devam dosyasında `x_revealed=true` bulunan yeni durum yazıldı. `force_fail_for_test=true` ile yeni oyun başlatıldı. Eski kalıcı dosya korundu, devam dosyası silindi. `load_game(false)` başarılı döndü fakat işaret artık yoktu. Mevcut d1 testi sadece eski kalıcı dosyayı sınadığı için geçiyor.

**Düzeltme** — Taze durumu ayrı bir sözlükte hazırlayın. Yeni kalıcı kayıt doğrulanana kadar devam dosyasını, canlı durumu ve oda sicilini koruyun. Hata halinde başlıkta yeniden deneme sunun. Başarılı yazımdan sonra eski yedekleri temizleyip sahneyi yenileyin. d1 testine iki farklı seri numarasıyla son ilerlemenin korunmasını ekleyin.

### P1-3 · Mobil otomatik kayıt başarısız yazımı başarılı sayıyor

**Kaynak** — `scripts/autoload/mobile_input_manager.gd:302–307, 320–340, 351–369`, `scripts/autoload/save_manager.gd:138–145, 159–161`.

**Tekrar** — Oyun açıkken mobil test kancası ve zorunlu yazma hatası etkinleştirildi. `_try_autosave(false)` sonucu `true`, `save_pending=false`, devam dosyası yok. Hata kaldırılıp hemen tekrar denendiğinde sonuç `false` ve dosya hâlâ yok. Başarısız deneme iki saniyelik beklemeyi başlatıyor.

**Düzeltme** — `wrote` değerini doğrudan `save_resume_point()` sonucundan alın. Zaman damgasını yalnız başarıda ilerletin. Başarısızlıkta mevcut sınırlı yeniden deneme döngüsünü kullanın ve son başarısızlığı oyuncuya bildirin. Yeni oyun veya kasıtlı vazgeçme sonrasında eski oturumun bekleyen işini iptal edin.

### P1-4 · Final kaydı başarısız olsa da izlenmiş işareti kalıcılaşıyor

**Kaynak** — `scripts/story/final_sequence.gd:43–54, 482–503`, `scripts/autoload/save_manager.gd:167–180`.

**Tekrar** — Önceden geçerli bir kayıt varken yalnız oyun kaydına hata enjekte edildi. Hızlı modda `_finish()` çağrısından sonra bellekte `game_completed=true`, diskte `false`, ayarlarda `final_seen=true`. Normal dal da aynı yazma sonucunu yok sayıp başlığa dönüyor. Başarılı hızlı final ayrıca uçtan uca denendi.

**Düzeltme** — `commit_save(&"final")` başarısız olursa final durumunu bellekte tutun ve tekrar kaydetme sunun. `mark_final_seen()` ile otomatik başlığa dönüşü doğrulanmış kaydın arkasına alın. İkinci denemenin aynı hikâye olaylarını tekrar üretmediğini doğrulayın.

### P1-5 · Geçerli JSON içindeki yanlış tipler oda ve lanet akışını yarıda kesiyor

**Kaynak** — `scripts/autoload/save_manager.gd:149–154, 313–331, 558–571, 578–627, 640–663`, `scripts/autoload/room_manager.gd:458–493`, `scripts/autoload/curse_manager.gd:162–200`.

| Tek başına değiştirilen alan | Sonuç |
|---|---|
| `world_memory_state.regions_visited = "decay"` | `scripts/autoload/room_manager.gd:466` String → Array hatası. Etkin oda değişti, kontrol noktası önceki odada kaldı |
| `player_progress_knowledge.discovered_regions = {}` | Yeni bölgeye ilk girişte `scripts/autoload/room_manager.gd:470` Dictionary → Array hatası |
| `character_current_life_knowledge.checkpoint.x = []` | `scripts/autoload/curse_manager.gd:176` geçersiz `float` dönüşümü. Geri yükleme sonrası lanet 90'da kaldı |
| `character_current_life_knowledge.resume.x = {}` | `scripts/autoload/save_manager.gd:154` geçersiz `float` dönüşümü. Devam konumu tüketildi, sonuç null |

**Düzeltme** — Bölge alanlarını yüklemede diziye zorlayın ve metin olmayan elemanları ayıklayın. Devam konumu ve lanet dönüşünde ortak, sonlu sayı doğrulayan koordinat okuyucusu kullanın. Geçersiz devam konumunu atın. Geçersiz kontrol noktasında kayıtlı odanın güvenli varsayılanına dönün. Her dört testte de son oda, kamera, kayıt ve güvenli lanet değerini doğrulayın.

## P2 · Dayanıklılık, ses ve animasyon verisi

### P2-1 · Yedek kopyalanamasa da eski hedef silinebiliyor

**Kaynak** — `scripts/autoload/save_manager.gd:222–244, 246–257`. Geçici test dizininde `.prev` ve `.bak` yollarında aynı adlı iki dizin oluşturuldu. İki kopyalama hatasına rağmen işlem eski dosyayı kaldırdı ve yeni dosyanın taşınması başarılı olduğu için `true` döndü. Bu denemede yeni kayıt sağlamdı. Son taşıma da başarısız olursa geri alınacak kopya garanti edilmiyor.

**Düzeltme** — Taşıma başarısız olduğunda kopyalama sonucunu ve kopyanın okunabilirliğini doğrulamadan hedefi silmeyin. Hata halinde eski hedefe dokunmadan çıkın. Başarısız geri yüklemeyi ayrıca raporlayın.

### P2-2 · Devam Et sonrası başlık müziği sürüyor, başlıkta lanet sesi kalıyor

**Kaynak** — `scripts/main.gd:159–175,184–190`, `scripts/autoload/audio_manager.gd:120–154, 481–484, 499–506, 525–533`, `scripts/autoload/save_manager.gd:677–684`.

**Tekrar** — `decay_garden` ve 65 lanet ile başlığa dönüp devam edin. Üç turun üçünde de iki saniye sonra oyun odası `decay_garden`, ses bölgesi `awakening` kaldı. Etkin müzik −9 dB, ortam −7 dB ve her ikisi Uyanış akışıydı. Başlık açıkken lanet oynatıcısı da çalışıyordu. İki paralel bölge döngüsü birikmedi. Başlık son bölge seçimini değiştiriyor ve kapandığında geri almıyor.

**Düzeltme** — Başlık kapanınca etkin odadan bölgeyi yeniden seçin. Başlık açıkken lanet katmanını ve oyun içi kısa sesleri durdurun, devamda mevcut lanet değerini yeniden uygulayın. Yeni oyun sırasında eski oturumun seslerini kısa süreliğine başlatmamak için geçişi tek noktadan yönetin.

### P2-3 · Bazı bulmacalarda aynı ödül iki kanaldan çalıyor

**Kaynak** — `scripts/autoload/puzzle_manager.gd:84–86,105–119,123–128`, `scripts/autoload/audio_manager.gd:235–244,301–303,328`. `library_shelf_order` ilk çözümünde aynı `discovery` akışı Music üzerinde −2 dB ve SFX üzerinde −8 dB eşzamanlı başladı. Ölçülen perdeler 1,00 ve 0,9503. Tekrarlanan sinyal bağlantısı yok. Hem genel dinleyici hem bulmaca ödülü aynı sesi istiyor.

**Düzeltme** — Ödül seçimini tek yerde yapın. Özel ses zaten `discovery` ise yalnız bir kez çalın. Müzik ve efekt ayarlarının ödül sesi üzerindeki etkisini tek kanalda tutarlı kılın.

### P2-4 · Eşzamanlı efektlerde Master tam ölçeği aşıyor

**Kaynak** — `scripts/autoload/audio_manager.gd:96–117,201–208,222–228,276–290`, `scripts/audio/sound_bank.gd:76–79,95–100`. Son kalp akışında `hurt` ve ölüm akoru aynı karede istenebilir (`scripts/player/player_controller.gd:831–836`, `scripts/autoload/game_state.gd:298–301`, `scripts/autoload/death_manager.gd:127`).

**Ölçüm** — Dummy sürücüsünde Master sonuna geçici `AudioEffectCapture` kondu. Varsayılan seviyelerde 2,2 saniyelik pencerelerde boşta tepe 0,271, bulmaca çözümünde 0,639, ölüm akoru ve `hurt` birlikte 0,935. Bunlarda taşma yoktu. Zorlamalı testte aynı kareye `sword_hit` eklenince üç ölçümde tepe 1,324 / 1,329 / 1,196 ve 94.208 stereo kare başına tam ölçeğe ulaşan veya aşan 57 / 69 / 74 kare ölçüldü. Bu, çıkışta kırpılma riskidir. Fiziksel cihazda duyulur bozulma ölçülmedi.

**Düzeltme** — Yoğun efektler için SFX kanalında yaklaşık 3 dB pay bırakıp aynı testi tekrarlayın. Gerekirse Master çıkışına sınırlayıcı ekleyin. Hedef aynı anda çalışan efektlerle de tepenin 1,0 altında kalması.

### P2-5 · Ses geçişi sırasında hızlı çıkışta ObjectDB ses nesneleri kalıyor

**Kaynak** — `scripts/ui/title_screen.gd:218–220,292,408–409`, `scripts/ui/session_menu.gd:526–527`, `scripts/autoload/audio_manager.gd:67–83,455–476`. Başlık düğmesi çıkış isteğinden önce tıklama sesini başlatıyor. Menü hemen `quit()` çağırıyor. Oynatıcılar ağaçtan çıkarken temizleniyor.

**Tekrar** — Ses etkin, Dummy sürücüsü ve 75 FPS üst sınırıyla `decay_garden` odasından başlığa döndükten 12 kare sonra çıkıldı. 3/3 çalıştırmada birer ObjectDB uyarısı ve her seferinde 5 AudioStreamWAV + 5 AudioStreamPlaybackWAV kaldı. Ayrıca `play_sfx(&"ui_click", -6)` ardından doğrudan `_quit_app()` ile 7 + 7 nesne kaldı. RID hatası yok. Geçişten sonra 3,5 saniye beklenen kontrolde ve oynatıcıların durdurulup akışların ayrılmasından 180 ms sonra çıkılan kontrolde uyarı yoktu. Sekiz yeniden yüklemede düğüm ve bağlantı sayıları sabit kaldı. Kanıt hızlı kapanışla sınırlı.

**Düzeltme** — Çıkış isteğinde yeni sesi engelleyin, geçiş tween'lerini iptal edin, oynatıcıları durdurup akışları bırakın. Ana iş parçacığını kilitlemeden ses miksinin işlemi tamamlamasına fırsat verip çıkın. Android ve masaüstünde yeniden test edin. Ölçümdeki bekleme sürelerini sabit gecikme olarak kodlamayın.

### P2-6 · Müzik açma düğmesi sıfır sesin susturma bayrağını kaldırıyor

**Kaynak** — `scripts/autoload/audio_manager.gd:165–167,183–198`, `scripts/ui/session_menu.gd:578–580,653,699–702`. Önce `set_music_volume(0)`, sonra `set_music_enabled(false)` ve `set_music_enabled(true)` çağrıldı. Music için `is_bus_mute=false` ve seviye −80 dB kaldı. Sıfır ayarındaki bayrak tutarsızlığı doğrulandı. Duyulur ses sızıntısı doğrulanmadı.

**Düzeltme** — `_music_on` değişince `_apply_bus_volume("Music", _music_linear)` çağırın. Sıfır ve pozitif seviyelerin her birinde iki ayarın uygulanma sırasını ters çeviren testler ekleyin.

### P2-7 · Keeper animasyon kataloğu çalışan kaynaktan geride

**Kaynak** — `data/meta/animations.json:57–98`, `assets/characters/keeper.tres:351–360`. JSON içinde `observe / walk / attack / grieve` sırasıyla 4 / 6 / 8 / 3 FPS ve dörder kare. Godot kaynağında 7 / 10 / 16 / 6 FPS ve sekizer kare. `dash`, `disappear`, `flower`, `human_idle`, `talk` ve `warn` yalnız çalışan kaynakta var. Oyun içinde JSON'u kullanan bir oynatma yolu bulunmadı. Risk eski veriden yeniden üretim veya yanlış doğrulama yapılması.

**Düzeltme** — Keeper kataloğunu yüklenen SpriteFrames üzerinden üretin ve ad, kare sayısı, FPS ve döngü bilgilerini testte karşılaştırın. Yalnız arşiv için saklanıyorsa eski sürüm olduğunu açıkça belirtin. W3b'nin aynı dosyadaki Noroi çalışmasıyla birleştirirken bölümleri ayrı tutun.

## Kapsam ve doğrulama kanıtları

### Ses envanteri ve yönlendirme

`scripts/autoload/audio_manager.gd:53–64,86–91` headless ve test kipinde sesi kapatıyor. Geçici kopyada ayrı bir test betiği mevcut yönetici üzerinde kanal, oynatıcı, sinyal, kuyruk ve iş parçacığı kurulumunu çalıştırdı. Godot'un ürettiği her AudioStreamWAV için örnekler doğrudan okundu. Harici dosya olmadığı için ffprobe uygulanmadı. Bölgesel OGG yolları isteğe bağlı. Ölüm ve uyanışta dosya bulunmayınca sentezlenmiş akorlar kullanılıyor.

| Grup | Anahtarlar ve çözüm |
|---|---|
| Kullanılan 27 efekt | `breath`, `clock_tick`, `corpse_drag`, `curse_whisper`, `dash`, `death_chord`, `door_open`, `echo_playback`, `echo_record`, `footstep`, `hurt`, `jump`, `keeper_charge`, `keeper_claw`, `keeper_telegraph`, `land`, `plate_press`, `rebirth_chord`, `seal_key`, `seal_open`, `soul_slash`, `sword_hit`, `sword_swing`, `typewriter`, `ui_click`, `wall_break`, `wall_crack` |
| Kayıtlı ek efektler | `ui_open`, `ui_close` için üretim çağrısı yok |
| Kısa müzikler | `discovery`, `ending_good` |
| 12 bölge döngüsü | `music:` ve `amb:` önekleriyle `awakening`, `decay`, `library`, `experiment`, `mirrors`, `core` |
| Ek katman ve konuşma | `curse` döngüsü ve dört kısa ses profili — Noroi, Shilda / ???, Arşivci / arsivci, varsayılan |

- `scripts/audio/sound_bank.gd:5–17,50–56,181–193,267` ve `scripts/autoload/audio_manager.gd:129–154,201–232,295–328,550–581` ile çağrılar eşleştirildi. 54 `play_sfx`, 2 `stinger`, birer `play_region_ambient`, `play_title_ambience`, `footstep_from_anim` ve 8 ayar çağrısı var. Müzik bölge değişiminden seçiliyor. Ayrı `play_music` çağrısı yok.
- Oyuncu, Keeper ve yankı sunağı yardımcıları, `scripts/autoload/puzzle_manager.gd:90–128`, `scripts/world/room_ambient.gd:11–18,69` ve `scripts/world/room_touch.gd:7–30,59–73,111` üzerinden taşınan adlar dahil edildi. `scripts/dev/audio_probe.gd:29` içindeki `nope_unknown` kasıtlı negatif test.
- 16 bit mono örneklerde tek seferlik 29 akış 22.050 Hz, 6 akış 16.000 Hz. Süreler yaklaşık 35 ms–5 sn. 8.000 Hz döngülerde 12 bölge katmanı 12'şer saniye, lanet 6 saniye. Tüm döngü sonları örnek sayısına eşit. Mutlak tepe 9.830–29.490, en düşük RMS 1.135,54 PCM birimi.
- Master'a Music üzerinden iki müzik oynatıcısı ve bir kısa müzik, SFX üzerinden sekiz efekt oynatıcısı, Ambience üzerinden iki ortam oynatıcısı ve lanet katmanı gidiyor. Yankı efekti Ambience üzerinde. `scenes/main/main.tscn:269–271` içindeki BGM ve SFX düğümleri boş.
- Core'da `EndingManager.trigger(PART_ONE, true)` ile `ending_good` başladı ve tamamlanma işareti oluştu. Hızlı dal otomatik dönüşü atladığı için ayrıca `return_to_title()` çağrıldı (`scripts/story/final_sequence.gd:489–497`). 2,2 saniye sonra yalnız bir Uyanış müziği ve bir Uyanış ortam döngüsü çalıyordu.

### Animasyon bağlantıları

63 çağrının 45'i oyun, 5'i önizleme sprite'larına, 6'sı ses oynatıcılarına, 1'i Tween'e, 6'sı giriş, jenerik, ele geçirilme ve final betiklerine gidiyor. AnimationPlayer hedefi yok. Godot'tan alınan her klip ve kare bölgesi, kaynak görselin sınırları ve alfa içeriğiyle karşılaştırıldı. Geçersiz üretim hedefi bulunmadı.

| Kaynak | Görsel ve hücre | Klip / kare / FPS | Döngü | Tek seferlik |
|---|---|---|---|---|
| Keeper | 832×1152, 104×128 | 10 / 69 / 6–16 | observe, walk, talk, human_idle | attack, dash, disappear, flower, grieve, warn |
| NPC | 320×320, 80×80 | 4 / 16 / 4–7 | librarian_idle, librarian_walk, echo_idle, echo_walk | Yok |
| Noroi | 37 ayrı 96×96 PNG | 9 / 37 / 6–30 | idle, run | jump, fall, land, dash, attack, hurt, death |
| X | 832×512, 104×128 | 4 / 19 / 4–9 | idle, walk | reach, vanish |

Tek `animation_finished` bağlantısı `scripts/story/final_x_actor.gd:37–38,61–79` içinde. Yardımcılar doğrudan çağrıldığında `reach` kilidi bırakıp idle'a döndü, `vanish` son karede (indeks 4) durdu. Döngü bekleyen bir callback yok. Noroi koşu temas kareleri 0 ve 4 geçerli (`scripts/player/player_controller.gd:597–615`). Ceset ve yankı kayıtlarında ad kontrolü var (`scripts/world/corpse.gd:606–608`, `scripts/world/echo_twin.gd:83–85`). Oda NPC adları ve önizleme seçimleri de karşılaştırıldı.

### Odalar, arka planlar ve fizik

- Altı bölgenin her birinde far, mid ve front var. Beş ek far_alt dosyası var. Uyanış alternatifleri decay ve library görsellerini kullanıyor. 23 görselin tamamı 640×360. Uzak katmanlar tam opak, mid ve front katmanlarının alfa alt sınırı 0, üst sınırları 251–255. `ALT_FAR_ROOMS` içindeki 22 oda ve yüklü dokuları eşleşti (`scripts/world/room_atmosphere.gd:40–63,71–138,164–169`).
- 43 odada görünür z sırası uzak −7, dolgu −6, orta −5, ön −4. `awakening_balcony` dolgusu −6. `decay_rootworks`, `decay_greenhouse` ve `decay_cistern` mimarisi −2, sarnıç kaplaması −1. Oyuncu 0 ve kapı etiketleri +4. Alternatif kütüphane duvarlarında orta katman bilerek gizleniyor. Arka planın oyuncunun önüne geçtiği bir sıralama görülmedi.
- 463 Area2D, 227 StaticBody2D, 22 CharacterBody2D, 2 AnimatableBody2D içinde şekilsiz nesne yok. 55 zemin ve 94 yan duvar katman 1'de. Sekiz Pit alanında katman/maske 0/2, oyuncuda 2/17, 385 etkileşim alanında 8/0. Basınç plakalarının maskeleri 65 veya 67, yankı anahtarları 67. Lanet bariyerleri katman 16, mühürler ve çatlak duvar 33. Pasif oda fiziği her geçişte yeniden incelendi (`scripts/autoload/room_manager.gd:605–624`, `scripts/world/built_room.gd:115–147,255–257`).

### Autoload ömrü ve çalışma zamanı

`project.godot` içindeki 18 yönetici ile `scripts/main.gd` incelendi. Kalıcı yöneticilerin 25 bağlantı noktası AudioManager 9, SaveManager 5, DeathManager 4, UiGate 3, DialogueManager, RoomManager, MobileInputManager ve UpdateChecker birer adet. Tek seferlik autoload kurulumunda korumasız bağlantılar sahne yeniden yüklendiğinde tekrarlanmadı. Standart üç turda 470, sesli sekiz turda 479 bağlantı sabit kaldı. Sesli turda başlık başına 5.295 düğüm, 0 geçersiz bağlantı, 0 yetim düğüm ölçüldü.

`scripts/autoload/save_manager.gd:77–107` ve ilgili sıfırlama yollarında GameState, PuzzleManager, EchoManager, SoulManager, CorpseManager, DialogueManager ve final durumu incelendi. Ölüm, lanet ve finalde eski asenkron işlerin yeni oturuma geçmesini engelleyen sayaçlar kontrol edildi. UpdateChecker için simüle edilmiş 1.20.10 yanıtı ve APK seçimi ile büyük, eşit ve küçük sürüm karşılaştırmaları denendi (`scripts/autoload/update_checker.gd:25–39,50–67`). Canlı GitHub isteği yapılmadı.

| Proje denetimi | PASS | Proje denetimi | PASS |
|---|---:|---|---:|
| save_robust_audit | 7 | save_robustness_audit | 38 |
| save_split_audit | 32 | save_quit_audit | 44 |
| start_flow_audit | 44 | curse_reload_audit | 92 |
| final_sequence_audit | 36 | echo_trials_audit | 265 |
| soul_e2e_audit | 150 | dialogue_data_audit | 345 |

On tamamlanmış koşuda 0 betik hatası görüldü. Kasıtlı bozuk kayıt denemeleri 14 uyarı, diyalog negatif testleri 2 beklenen ERROR üretti (`scripts/dev/dialogue_data_audit.gd:74,76`). Soul denetimi ilk çalıştırmada 100 saniye sınırını aştı, `--fixed-fps 60` ile tamamlandı. Ek hata enjeksiyonundaki dört betik hatası P1-5'te, iki kopyalama hatası P2-1'de ayrı raporlandı. Normal ana sahne akışında parse veya betik hatası çıkmadı.

### Yöntem ve sınırlar

Depo `rsync -a --delete --exclude='.git'` ile `/tmp/trr_astra_debug/` altına kopyalandı. Denetimlerde yerel Godot 4.7.2, ayrı XDG kayıt dizinleri ve `TORIMON_TEST=1` kullanıldı. Başlık zorlanarak ana sahne açıldı, menü kapatıldı, `RoomManager.enter_room` ile 47 odaya girildi ve oda başına üç kare beklendi. `return_to_title()` yoluyla `reload_current_scene()` sınandı. Bu akış her kapıyı oyuncu olarak yürüyerek geçmeyi, görsel kompozisyonun elle kontrolünü, fiziksel Android sesini veya cihazdaki işletim sistemi kapanışını kapsamıyor.

Son eşitlemeden sonra içe aktarma, oda geçişi, fizik ve animasyon kontrolleri tekrarlandı. W3-RoomDecor, W3-HazardProps ve W3b-NoroiAnim eşzamanlı çalışıyordu. Noroi kataloğundaki geçici farklar, süren dekor ve tehlike düzenlemeleri açık hata sayılmadı. W3a'nın mevcut klipleri doğrulandı. Keeper `human_idle` ile X'in `play_reach` ve `play_vanish` yardımcılarının hikâyede ileride kullanılması ayrı kapsamda. Rapor kaynak, sahne, varlık veya sürüm değişikliği içermiyor.
