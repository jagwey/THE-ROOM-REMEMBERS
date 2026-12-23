# v1.24 ikinci dalga: ortak kurallar

Proje: `/home/jagwey/Projects/THE-ROOM-REMEMBERS` (Godot 4.7.2). Birkaç ajan aynı klasörde aynı anda çalışıyor.

- Yalnız kendi görevindeki dosyalara dokun. `scripts/ui/cinematic_overlay.gd`, `scripts/ui/cinematic_shots.gd`, `scripts/story/final_sequence.gd` ve `assets/cinematics/shots/` başka ajanda: okuyabilirsin, değiştiremezsin.
- `assets/characters/` ve `assets/portraits/` kullanıcıda: değiştirme.
- Commit, push, yayın, telefona kurulum yok. Silme, geri alma (`git checkout/stash/reset`) yok. Kök dizine dosya bırakma.
- `gflow` araçlarını ve komutunu kullanma (hizmet kısa süreli bekletme istedi). `antigravity_3` sağlayıcısına iş verme.
- Ücretli/kredili üretim yapma; aboneliğine dahil kendi araçların serbest.
- Kullanıcının ekranında oyun penceresi açma. Godot yalnız `~/.cache/trr_qa/bin/trr <kopya adı> sync|import|test|shot` ile, kendi kopya adınla. Aynı kopyada iki Godot aynı anda çalışmaz. En fazla 2 Godot süreci.
- Ölçüm betikleri 1 dakikayı geçmesin; bağımsız parçaları aynı anda çalıştır.
- Hikâye ve görsel kuralları: `docs/specs/CINEMATIC_SHOTS.md`, `docs/specs/ENEMY_LORE_ART_BIBLE.md`.
- `PROGRESS.md` dosyasını sen değiştirme; ana thread günceller. Raporu görevde yazan yola koy, Türkçe ve kısa yaz. Yapmadığını ya da doğrulamadığını açıkça söyle.
