# v1.24.0 oyun testi – ortak brief

Oyunu oyuncu gibi oyna, hata ara. **Yalnız rapor yaz, oyun kodunu ana klasörde değiştirme.** Commit, push, release, telefon/adb yok. Alt ajan açma.

## Çalıştırma (oyun penceresi kullanıcının ekranında asla açılmaz)
`T=~/.cache/trr_qa/bin/trr`, `<ad>` = sana verilen ajan adı:
1. `$T <ad> sync` → kendi kopyan: `~/.cache/trr_qa/copy/<ad>`. Deneme betiklerini **yalnız** kopyanda `scripts/dev/` altına yaz.
2. Godot çalıştırmadan önce bekle: `until [ -e ~/.cache/trr_qa/GO_v124 ]; do sleep 5; done` (tam test turu bitince açılır). Beklerken kodu oku ve betiğini yaz.
3. `$T <ad> import`, sonra `$T <ad> test <betik.gd>` (görüntüsüz) veya `$T <ad> shot <betik.gd>` (ekran dışı, ekran görüntüsü alabilir).
Aynı anda en çok 3 Godot çalışır, sıra bekleyebilirsin. Aracı atlayıp doğrudan `godot` çağırma. Arka planda süreç bırakma.

Örnekler: `scripts/dev/e2e_runner.gd`, `traversal_bot_audit.gd`, `test_mode_capture.gd` (ekran görüntüsü alma). Gerçek giriş gönder (`Input.parse_input_event`, `InputEventScreenTouch`, eylem basma); yalnız fonksiyon çağırıp "çalışıyor" deme.

Oda atlamak için betikte `await root.get_node("TestMode").enable(false)` ve ardından `travel(oda)` kullanabilirsin. Bu kipin açılış hareketini çözmeye çalışma ve hiçbir yere yazma; özetini kırma.

## Kapsam dışı (bildirme)
Karakter ve portre çizimleri, Shilda'nın insan hâli, HUD yerleşimi (`U1`): kullanıcı kendisi yapacak. Eski ve bilinen kararlar `PROGRESS.md` başındadır.

## Rapor: `docs/qa/v124/reports/play_<ad>.md` (ana klasöre, kısa, Türkçe)
- Önce: ne oynandı, kaç oda, hangi komutlar; ne **denenmedi**.
- Her hata: `ÖNEM (kritik/orta/küçük) · oda · yeniden üretme adımları · beklenen/olan · dosya:satır · kanıt (çıktı satırı veya görüntü yolu)`.
- Yeniden üretemediğini "şüphe" diye ayır. Betiğinin kendi hatasını oyun hatası sayma: her bulguyu ikinci kez, tercihen başka yoldan doğrula.
- Hata yoksa açıkça "hata bulunmadı" yaz; liste doldurmak için madde uydurma.
Bulmaca cevaplarını son mesajında yazma. Son mesaj: en çok 10 satır özet. Hedef süre: GO sonrası yaklaşık 25 dakika.
