# t_c3: savaş ve hareket hissi, performans, uzun oyun

## Ne oynandı
- 31 odanın hepsi. Uzun oyun: 8 tur bekleyerek + 8 tur tuşlara basarak (tur başına 31 oda, toplam yaklaşık 500 geçiş).
- Rastgele birleşik giriş (sol/sağ/zıpla/vur/atıl/beceri, aynı anda): her odada 300 kare.
- Savaş: sürüngen, bekçi, kalkanlı gölge, çekirdek savunması, Shilda duvar karşılaşması, Ruh Kesimi, ruh kıvılcımı.
- Girişler gerçek tuş olayı. Oda atlama, can doldurma, lanet sıfırlama ve düşman canı/konumu betikle ayarlandı.
- Komutlar: `trr t_c3 sync`, `import`, `test` (hepsi headless). Betikler `~/.cache/trr_qa/copy/t_c3/scripts/dev/` içinde: `t_c3_wall`, `t_c3_wall2`, `t_c3_wall3`, `t_c3_combat`, `t_c3_fin`, `t_c3_core`, `t_c3_fuzz`, `t_c3_soak`, `t_c3_in`.

## Denenmedi
- Telefon, dokunmatik, oyun kolu, gerçek ekran kartında çizim süresi. Aşağıdaki kare süreleri headless; telefon için kanıt sayılmaz.
- Fısıltı düşmanının menzili ve mermisi ayrı ölçülmedi. Ekran görüntüsüyle bakılmadı.
- 1. hatada kayıt, menü düğmesine basılarak değil, düğmenin yaptığı `commit_save` çağrısıyla oluşturuldu.

## Hatalar

### 1. ORTA · decay_shilda_wall · Ele geçirilmeden sonra Shilda karşılaşması bir daha başlamıyor
- **Adımlar:** Odada "Kaydet ve Çık" ile kayıt al, devam et. Sağa yürü, karşılaşma başlasın. Savaş sürerken lanet 100 olsun (bulutta kısa süre beklemek yeterli). Oyuncu aynı odada x=120'de doğar. Yeniden sağa yürü.
- **Beklenen:** Karşılaşma yeniden başlar. **Olan:** Shilda hareketsiz kalır, konuşma açılmaz, duvar kırılmaz; oyuncu x=971'de duvara dayanır. Yol ancak odadan çıkıp dönünce açılır, oyun bunu söylemez.
- **Neden:** `_running` true kalıyor. Oda değişmediği için `room_changed` yayınlanmıyor (`scripts/autoload/room_manager.gd:619`), `scripts/world/encounter_zone.gd` de ele geçirilmeyi dinlemiyor. `core_defense.gd:34` ve `echo_altar.gd:145` dinliyor.
- **Kanıt:** 3 koşuda 3 kez, iki ayrı yoldan (bulutta bekleyerek; bulut dışında savaşta lanet doldurarak): `AGAIN END commit ikinci karşılaşma=false`, `zone _running=true … p=931 k=760 mode=0`, `D çık-dön sonrası karşılaşma=true`.
- **Öneri:** `possession_started` gelince `_running = false` yap.
- Kayıt başka odadaysa sorun yok: oyuncu o odaya gider, dönünce karşılaşma başlar.

### 2. KÜÇÜK · decay_shilda_wall · Karşılaşma konuşması oyuncuyu lanet bulutunun içinde durduruyor
- **Adımlar:** Lanet 0 iken x=120-150'den sağa durmadan yürü. Konuşma açılınca geç, sonra yaklaşık 1 sn bekle.
- **Beklenen:** Uyarıyı okuyan oyuncu savaşa güvenli yerde başlar. **Olan:** Oyuncu x=476'da, lanet 72 iken durur. Konuşma kapanınca bulut işlemeye devam eder; yaklaşık 0,6 sn içinde lanet 100 olur ve savaş başlamadan ele geçirilir.
- **Neden:** Bulut x=200-480, karşılaşma bölgesi x=480-560; oyuncunun gövdesi bölgeye değdiğinde merkezi hâlâ bulutta (`scenes/rooms/decay_shilda_wall.tscn:26` ve `:39`, `scripts/world/curse_cloud.gd:63`).
- **Kanıt:** Bekleyen bütün koşularda aynı: `p=476 … mode=5 curse=72`, ardından ele geçirilme ve `curse=50`.
- **Öneri:** Bölgeyi 30-40 px sağa al.

### 3. KÜÇÜK · Ruh Kesimi ile ölen her ruh düşmanı · Konsolda 3 motor hatası
- **Adımlar:** `library_hall` veya `experiment_quarantine` içinde düşmanı Ruh Kesimi ile öldür.
- **Beklenen:** Temiz konsol. **Olan:** Her ölümde `Function blocked during in/out signal. Use set_deferred("monitorable", …)` (1 kez) ve `Can't change this state while flushing queries` (2 kez).
- **Neden:** Kıvılcım, çarpışma sinyali işlenirken sahneye ekleniyor: `scripts/player/soul_slash_wave.gd:130` → `scripts/world/soul_enemy.gd:408` → `scripts/autoload/soul_manager.gd:167` → `scripts/world/soul_spark.gd:24`, `:33`, `:51`.
- **Kanıt:** 5 ayrı koşuda, iki düşman türünde. Oyuna etkisi görülmedi: kıvılcım 5 sn duruyor, alınmazsa düşman geri geliyor.
- **Öneri:** Kıvılcımı `call_deferred` ile ekle.

## Şüphe (yeniden üretilmedi, yalnız koddan)
- `encounter_zone.gd` `_on_enter`: oyuncu bölgeye başka bir konuşma açıkken girerse karşılaşma, bölgeden çıkıp yeniden girene kadar başlamayabilir.

## Sorun çıkmayanlar
- **Sızıntı yok:** 8 tur beklemede düğüm 3130 → 3130, nesne 7219 → 7215, yetim 0, bellek 104,65 → 104,93 MB. Tuşlu 8 turda 3. turdan sona nesne 7269 → 7270, bellek 107,51 → 107,52 MB. Kare ortancası iki koşuda da yaklaşık 6 ms, artmıyor.
- **Sıkışma yok:** Rastgele girişte 31 odada duvara/zemine gömülme 0, zeminin altına düşme 0, zaman ölçeği hep 1.0.
- **Menzil:** Kılıç sürüngene 49, bekçiye arkadan 42, kalkanlı gölgeye arkadan 49 px'e kadar değiyor. Kalkanlılar önden gelen kılıcı kesiyor. Ruh Kesimi 192 px'te vuruyor.
- **Düşman hasarı:** Duran oyuncuya her vuruş 1 can; vuruşlar arası sürüngen 2,7 sn, bekçi 3,5 sn, kalkanlı gölge 3 sn.
- **Çekirdek savunması:** Kaybetme, yarıda çıkma, yeniden başlatma ve kazanma düzgün.
- **Duvar karşılaşması:** Ölüp yeniden deneme çalışıyor, çatlaklar korunuyor, duvar kırılınca geçilebiliyor.
- **Konsol:** Oyundan betik hatası çıkmadı. `Committed kayıt okunamadı` uyarısı, aynı kayıt klasörünü kullanan koşularım üst üste bindiğinde göründü; hata saymadım.
