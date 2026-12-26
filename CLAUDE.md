# THE ROOM REMEMBERS (Godot 4.7.2, GDScript)
Yan görünüşlü bellek/lanet oyunu. Kapalı kaynak, private repo. Paket: com.torimon.theroomremembers (Android arm64).

## Mimari
- Ana sahne: `scenes/main/main.tscn`, giriş `scripts/main.gd`
- `scripts/autoload/` global yöneticiler (game_state, death/corpse/curse/echo/ending/puzzle/dialogue/mobile_input, palette)
- `scripts/{player,keeper,world,story,ui,camera}/`; araçlar `scripts/dev/` (audit/capture/preview)
- Sahneler: `scenes/{main,player,keeper,props,rooms,ui,world,dev}/` (`preview.tscn` → `scenes/dev/preview.tscn`)
- Veri & varlıklar: `data/dialogue/` (oda diyalog JSON'ları), `data/meta/` (`manifest.*`, `palette.*`, `animations.json`), `assets/`
- Belgeler (`docs/`): `reference/` (`PROJECT.md`, `ASSET_INVENTORY.md`, `PLAY_TR.md`), `testing/` (`TEST_INFRA.md`, `TEST_READY.md`), `qa/release-readiness/`, `gelistirme/`, `play/`, `specs/`, `superpowers/`, `archive/`

## Komutlar
- Çalıştır: Godot 4.7.2 ile bu klasörü aç, F5
- Audit: `docs/gelistirme/Run-Audit.ps1`, `scripts/dev/*.gd` (headless)

## Kurallar
- Kod/identifier İngilizce, oyun metni Türkçe, UTF-8
- Sadece göreve ilgili dosyaları oku; log/zip/png dump okuma
- Yayın/commit yalnız kullanıcı isteyince
- Sır/anahtar/parola hiçbir dosyaya yazma
- **KÖK DİZİN TEMİZLİĞİ:** Kök dizine asla yeni `.md`, `.json`, `.gd` veya `.tscn` dosyası bırakma; tam klasör yapısı ve yerleşim kuralları için `PROGRESS.md` (`## Proje Dizin Mimarisi`) bölümüne uy.
- **GÖREV SONU DOKÜMANTASYON KURALI (ZORUNLU):** Her ajan / alt ajan bir işi, revizyonu veya görevi bitirdiğinde; yapılan tüm değişiklikleri, yeni mekanikleri, mimariyi ve sürüm bilgisini `PROGRESS.md` dosyasına yansıtacaktır; `README.md` ise spoiler vermeden oyuncu/vitrin özeti, GIF/ekran görüntüleri ve sürüm bağlantısı açısından güncel tutulur. Dokümantasyon asla bayat bırakılamaz.
- **Sürekli Tema & Hikâye Denetçisi (`canon-art-critic` + `thematic_canon_audit.gd`, ZORUNLU):** Her yeni veya güncellenen düşman, karakter, prop ya da oda görseli yayına girmeden önce `docs/specs/ENEMY_LORE_ART_BIBLE.md` (17 Haziran 1927 03:14 donmuş gotik tesis palet/siluet/YASAK-RED kuralları) ile doğrulanmalı, `canon-art-critic` incelemesinden geçmeli ve `TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/thematic_canon_audit.gd` denetiminden `failures=0` ile çıkmalıdır.

## 2D Karakter & Animasyon Üretim Kanonu (GFlow V2/V3 — Zorunlu)
- **Python/PIL piksel boyama KESİNLİKLE YASAKTIR:** Karakter, yüz, saç, uzuv veya kıyafet için Python/PIL ile piksel boyama, parça yapıştırma ya da HD 90° yan profili küçültüp elle düzeltme yapılamaz.
- **Birincil motor (`Nano Banana 3`, `1×4` `16:9`, düz `#00FF00` arka plan):**
  - **GFlow MCP (`TMPDIR=/tmp`):** Tüm sağlayıcılarda (`claudeAgent`, `codex`, `antigravity a1..a4`, `gemini`, `copilot`) `TMPDIR=/tmp` ile kuruludur. **Tek-sahip ban/WAF koruması:** GFlow'a **her zaman yalnız tek bir Neon (`gemini-4-neon`) ajanı** sıralı girer (`≥ 25 sn` çağrılar arası bekleme, sıfır paralel tarayıcı, `HTTP 403 / WAF` veya `429`'da **0 otomatik retry** ve soğuma süresi bekleme).
  - **WAF soğuma / yedek hat:** Kullanıcı Chrome profilinden bağımsız sunucu-taraflı **`image-generator` (`gemini-nano-banana-3`)** — `503` önlemek için **sıralı tekil çağrı** (aynı anda en fazla `1` aktif çağrı).
  - **PixelLab politikası:** Ücretli PixelLab üretimi varsayılan değildir (üyelik iptal; `create_image_pro`, `animate_image_pixminimax` ve `animate_with_skeleton_v3` artık varsayılan değildir). Yalnız **`0.00` kredili `pixellab:pixelart_workbench`** son çare cerrahi temizlik (`carry_run` 3. kol, artık kılıç yayı vb.) için serbesttir.
- **Tek-Kare Kimlik + Nötr Silüet Poz Kılavuzu (`2720×1530` `#00FF00`):** Her `1×4` hareket şeridine **yalnız tek-kare kimlik çapası + kanon sayfa + nötr gri silüet poz kılavuzu** verilir. Başka bir renkli `1×4` şerit **ASLA** referans verilmez (difüzyon uzamsal klonlamasını önlemek için).
- **Deterministik Python + FFmpeg paketleme:** Kare-bazlı / FFT faz-kilitli orta-%50 medyan regrid → `#00FF00` chroma temizliği + `1 px` kenar despill → **birleşik `41`-renkli Shilda+Noroi CIE Lab gotik LUT** (`0` saf siyah `#000000`, `0` neon `HSV S > 0.70`, `0` yeşil `65°..175°`, `ΔE ≥ 4.2`) → tam sayı tuval & zemin hizalama (`Noroi 96×96, feet_row = 91`; `Shilda 104×128, feet_row = 122`) → tekil `G5-STRAY == 0` → `ffmpeg palettegen=stats_mode=full + paletteuse=dither=none` GIF/MP4 (**Pillow `mode="P"` çok kareli GIF kodlaması yasaktır** — RGB palet bozulması yapar).
- **Kılıçsız lokomosyon kuralı:** `idle`, `walk`, `run`, `jump`, `fall`, `land`, `dash`, `push`, `hurt`, `death` kılıçsız üretilir; kılıç/yakut kesiş yayı yalnız `attack*` ve `soul_cast` kliplerinde bulunur.

## Sinematik & Jenerik Tipografi (Zorunlu)
- Boyalı ara sahneler (`scripts/ui/cinematic_overlay.gd`), final bölüm kartı ve jenerikte (`scripts/ui/credits_scroll.gd`) bloklu piksel font kullanılmaz; %100 Türkçe glifli anti-aliased SIL OFL serif **`Spectral`** (`assets/fonts/Spectral-Medium/SemiBold/Bold/Italic.ttf`) kullanılır.
- **`PixeloidSans`** yalnız piksel oda UI/HUD'ındadır (`scripts/autoload/ui_theme.gd`).

## T3 Code Çoklu Ajan Koordinasyonu & Otomatik Kota Devri (Zorunlu)
- **Ana thread koordinatör kalır:** Çok adımlı veya ağır işlerde işi alt ajanlara (`delegate_task`) dağıt; ana sohbet kullanıcıyla anlık soru-cevap ve durum takibi için serbest kalsın.
- **Periyodik kontrol:** Alt ajanların durumunu takip et (çalışan görevi gereksiz döngüde poll etmeden, tamamlanma/hata bildirimlerinde, sunucu yeniden başlangıcında veya kullanıcı sorduğunda `t3_thread_read` ile kontrol et).
- **Kota / limit bitince otomatik devir (failover):** Bir alt ajan (veya aktif sağlayıcı) kota/limit hatasına (`Individual quota reached`, rate limit, capacity exhaustion vb.) takılırsa ya da yarım kalırsa, işi kaybetmeden kalan adımları `orchestrator_capabilities` içindeki bir sonraki sağlıklı sağlayıcıya/modele (örn. `antigravity_2` ↔ `antigravity` ↔ `claudeAgent` ↔ `codex`) devret ve kullanıcıya hangi sağlayıcıya geçildiğini tek satırda bildir.
- **Kayıpsız devir:** Devir öncesinde önceki alt ajanın yaptığı dosya değişikliklerini ve commit'leri koru; kaldığı yerden temiz biçimde devam et.
- **Model seçimi (zorunlu):** Sonnet kullanma; her zaman üst düzey ailelerle çalış (**Opus**, **Neon**, **Argon**, **Sol**, **Astra**); sürüm sabit yazılmaz — `orchestrator_capabilities` listesindeki o ailenin en yeni sürümü seçilir (ayrıntı: global `~/.claude/CLAUDE.md` → Dinamik model kuralı).

## Release (ÖNEMLİ)
- Kaynak repo `jagwey/THE-ROOM-REMEMBERS` **private**. Oyuncuların gördüğü APK'lar **public** repo'ya gider: https://github.com/jagwey/THE-ROOM-REMEMBERS-release
- Oyun içi güncelleme: `scripts/autoload/update_checker.gd` açılışta `api.github.com/repos/jagwey/THE-ROOM-REMEMBERS-release/releases/latest` okur (token YOK). `tag_name` > `config/version` ise başlık ekranında "Güncelle → vX" düğmesi APK'yı açar. Android `permissions/internet=true` gerekli.
- Her sürümde: `project.godot` `config/version` + `export_presets.cfg` `version/code` (+1) ve `version/name` artır → APK derle → `TheRoomRemembers-X.Y.Z-android-arm64.apk`.
- Yayın: `gh release create vX.Y.Z <apk> --repo jagwey/THE-ROOM-REMEMBERS-release --title vX.Y.Z --notes "..."` (tag `v` önekli, APK asset adı `.apk` ile bitsin). İsteğe bağlı aynı APK private repoya da.
- Release'i oraya atmazsan oyuncular güncellemeyi göremez.
- **Release temizliği (ZORUNLU, GitHub 2 GB sınırı):** her iki repoda (`THE-ROOM-REMEMBERS-release` ve `THE-ROOM-REMEMBERS`) en fazla güncel sürüm + 3 eski sürüm kalır. Yeni release yayınlandıktan sonra en yeni 4'ten eskilerini sil: `gh release delete vX.Y.Z --repo <repo> --cleanup-tag --yes`. Silmeden önce `gh release list --repo <repo>` ile kontrol et; `latest` asla silinmez.

## Kritik kararlar
- Güncel sürüm: sabit yazılmaz — her zaman `project.godot` `config/version` ve `export_presets.cfg` `version/code`'dan oku
- v0.10.1: awakening gate, objective, softlock korumaları, tek final (BÖLÜM I SONU / END OF PART I), core_choice kaldırıldı
- Çalışma planı ve durum: `PROGRESS.md` (her alt görevden sonra güncelle, sıkıştırma sonrası ilk onu oku)
