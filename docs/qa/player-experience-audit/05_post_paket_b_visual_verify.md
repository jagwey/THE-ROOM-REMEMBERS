# 05 — Paket B+ Sonrası Canlı Görsel Doğrulama & Öncesi/Sonrası Metrik Raporu

- **Tarih:** 2026-12-16
- **Denetçi:** inceleme alt ajanı (`gemini-4-neon`) — salt-okuma görsel & metrik doğrulama (`.gd`, `.tscn`, `.json`, `assets/*` değiştirilmedi).
- **Kaynaklar:**
  - `/tmp/trr_paket_b_shots/rooms/01..31_*.png` (`31/31` oda, `1920×1080`, `scripts/dev/room_visual_capture_all.gd`)
  - `/tmp/trr_audit_logs/summary.txt` (**PASS 81 / FAIL 0 / TOTAL 81**)
  - `/tmp/trr_audit_logs/paket_b_canon_audit.log` (**435 PASS / 0 FAIL**)
  - Canlı `SceneTree` ölçümü (`/tmp/trr_paket_b_shots/measure_metrics.gd`, 31 aktif oda)

---

## 1. Yakalanan Canlı Görsel / Oynanış Bulguları (`VISUAL_ISSUE`)

> **Güncelleme (Kapanış Doğrulaması):** Aşağıdaki `experiment_authority` (`19_experiment_authority.png`) bulgularının ikisi de (ek olarak `awakening_vigil`, `experiment_authority` ve `core` için 3 güncel HUD hedefi) koordinatör tarafından düzeltildi; `/tmp/trr_paket_b_shots_v2/rooms/19_experiment_authority.png` yeniden çekimiyle **31/31 görsel PASS** ve ardından `bash docs/gelistirme/run_audit.sh --full` ile **`PASS 81 / FAIL 0 / TOTAL 81`** doğrulandı.

1. **`VISUAL_ISSUE` [ÇÖZÜLDÜ — Kapı Ağzı Düşman Teması] `experiment_authority` (`ODA 18 · Yetki Masası`):**
   - `scripts/autoload/soul_manager.gd:30` üzerinde `experiment_observation/crawler` konumu `x = 200.0` → **`x = 520.0`** noktasına taşındı (`AuthBeat` `x=370` ve `AuthoritySeal` `x=670` ortası, giriş doğuşu `x=150`'den `370 px` uzak).
   - Yeniden yakalanan `19_experiment_authority.png` görüntüsünde giriş kapısında temas kalmadığı doğrulandı.
2. **`VISUAL_ISSUE` [ÇÖZÜLDÜ — Havada Süzülen Nesne] `experiment_authority` (`ODA 18 · Yetki Masası`):**
   - `scenes/rooms/experiment_authority.tscn:12` (`AuthDeskScript._ready()`) içinde `spr.position = Vector2(0, -18)` → **`Vector2(0, 12)`** olarak düzeltildi.
   - Yeniden yakalanan `19_experiment_authority.png` görüntüsünde açık defterin (`ledger.png`) taş zemine tam oturduğu doğrulandı.
3. *Engel olmayan küçük gözlem (geçici UI):* Yeni bölgeye girişte (`02, 03, 06, 07, 11, 12, 16, 17, 21, 22, 27, 28`) ~2.5 sn görünen `RegionTitleCard` (`UYANIŞ ODASI`, `ÇÜRÜME BAHÇESİ`, `HAFIZA KÜTÜPHANESİ`, `KARA DENEY MAHZENİ`, `AYNALAR SALONU`, `HAFIZA ÇEKİRDEĞİ`) sol üstteki `ObjectiveLabel` metniyle aynı yatay bantta kısa süre üst üste biniyor ve kendiliğinden sönüyor.

---

## 2. Öncesi / Sonrası Gerçek Ölçülmüş Metrikler

| Metrik | Paket B+ Öncesi (`v1.21.2`) | Paket B+ Sonrası (Ölçülen) | Değişim |
|---|---:|---:|---:|
| Aktif oda sayısı (`ROOM_ORDER` / `PROGRESS_ORDER`) | `47` | **`31`** (`30` ana + `awakening_s_room`; `16` emekli fallback) | **−34,0%** |
| Toplam `on_interact` düğümü (canlı `SceneTree`) | `402` | **`140`** | **−65,2%** |
| — Kapı dışı etkileşim (ham `on_interact` düğümü) | `308` | **`80`** (gruplu `ClockDials` = **`78`**) | **−74,0%** |
| — Oda kapısı (`room_door`) | `94` | **`60`** | **−36,2%** |
| `lore_point.gd` kayıt düğümü | `82` | **`16`** | **−80,5%** |
| `InteractGlow` halesi (canlı `SceneTree`) | `394` (tek düzey) | **`137`** (`normal: 61`, `cursed: 33`, `memory: 43` iki kademeli) | **−65,2%** |
| Oda başı maks. kapı dışı etkileşim | `14` | **`≤ 5`** (`paket_b_canon_audit` 31/31 PASS) | **−64,3%** |
| Zemin etkileşimleri arası en küçük boşluk | `40–70 px` | **`140 px`** (`min_floor_gap ≥ 140 px`) | **≥ 2× ferahlık** |
| Doğuşta seçici çakışması (`_chooser`) | Çoklu doğuş çakışması (`151` oynanış çakışması) | **`0`** doğuş / **`0`** statik nesne çakışması | **−100%** |
| Ham `"İncele / konuş"` etiketi | `5` | **`0`** | **−100%** |
| Emekli düğümler (`CrackedMirror/Nook/EchoTrial/PathMimic`) | Yaygın | **`0`** | **Temiz** |
| `S.'nin Günlüğü` (`s_diary_1..5`) | `15` dağınık kitap | **`5`** tekil parça | **−66,7%** |
| İsteğe bağlı ruhlar (`SoulManager.SOULS`) | `9` (HUD'da `0/9` sayacı) | **`7`** (HUD sayacı kaldırıldı) | **−22,2%** |
| 4 GFlow ara sahnesi (`cs01..cs04.ogv`, `640×360` 24 fps) | `0` | **`4`** klip · **`5.478.958` bayt (`5,23 MiB`)** + `4` PNG **`1.330.095` bayt (`1,27 MiB`)** | **+6,49 MiB** |
| Tam headless doğrulama (`run_audit.sh --full`) | `80/80 PASS` | **`81/81 PASS`** (`paket_b_canon_audit`: **435 PASS / 0 FAIL**) | **0 hata** |

### Ara Sahne Dosya Boyutları (Ölçülen)
- `assets/cinematics/cs01_awakening_rift.ogv`: `854.882` bayt (`0,82 MiB`, `5.00 sn`) · `.png`: `317.763` bayt
- `assets/cinematics/cs02_shilda_garden.ogv`: `2.474.146` bayt (`2,36 MiB`, `5.00 sn`) · `.png`: `416.716` bayt
- `assets/cinematics/cs03_subject_14.ogv`: `923.384` bayt (`0,88 MiB`, `4.42 sn`) · `.png`: `230.062` bayt
- `assets/cinematics/cs04_night_1927.ogv`: `1.226.546` bayt (`1,17 MiB`, `3.96 sn`) · `.png`: `365.554` bayt
- **Toplam `.ogv`:** `5.478.958` bayt (`5,23 MiB`) · **Toplam `.png`:** `1.330.095` bayt (`1,27 MiB`)

---

## 3. Canlı Oda Görsel İnceleme Tablosu (`31/31` Ekran Görüntüsü)

### Kritik 17 Oda (Detaylı Kontrol)

| # | Dosya | Oda | Etiket Çakışması | Kapı/Doğuş Tehlikesi | Doku / Ölçek / Süzülme | `InteractGlow` & Ferahlık | Sonuç |
|---|---|---|---|---|---|---|---|
| 01 | `01_awakening.png` | `ODA 01 · Uyanış` | Yok | Yok | Temiz | Ferah, net hiyerarşi | **PASS** |
| 02 | `02_awakening_balcony.png` | `ODA 02 · Gözlem Balkonu` | Yok (tek `Gözlem Balkonu`) | Yok (diken sağ uçta) | Temiz | Ferah, 150+ px aralık | **PASS** |
| 03 | `03_awakening_passage.png` | `ODA 03 · Kırık Geçit` | Yok (tek `Ses İzi`) | Yok | Temiz | Altın Kademe-1 + soluk `Ses İzi` çok net | **PASS** |
| 05 | `05_awakening_s_room.png` | `ODA 01A · S.'nin Odası` | Yok | Yok | Temiz | Huzurlu, düzenli ödül odası | **PASS** |
| 06 | `06_decay_vines.png` | `ODA 05 · Sarmaşık Yolu` | Yok (tek `Lanet İzi`) | Yok | Temiz | Ferah ve okunabilir | **PASS** |
| 08 | `08_decay_greenhouse.png` | `ODA 07 · Sera` | Yok | Yok (`ThornA/C` saksılarda) | Temiz | Ferah, Shilda silüeti net | **PASS** |
| 10 | `10_decay_garden.png` | `ODA 09 · Solmuş Bahçe` | Yok | Yok | Temiz | Çok temiz, Shilda sağda | **PASS** |
| 11 | `11_library_hall.png` | `ODA 10 · Hafıza Kütüphanesi` | Yok (`Arşivci`) | Yok (`crawler` `x=330`, güvenli) | Temiz | Altın parıltılar belirgin, ferah | **PASS** |
| 13 | `13_library_clockroom.png` | `ODA 12 · Saatler Odası` | Yok | Yok | Temiz | İki saat + Shilda ferah | **PASS** |
| 16 | `16_experiment_cells.png` | `ODA 15 · Gözlem Hücreleri` | Yok | Yok (diken ortada) | Temiz | Net, ferah | **PASS** |
| 17 | `17_experiment_intake.png` | `ODA 16 · Kabul Odası` | Yok | Yok | Temiz (defter zeminde) | Ferah, sade | **PASS** |
| 19 | `19_experiment_authority.png` | `ODA 18 · Yetki Masası` | Yok | Yok (`crawler x=520`, düzeltildi) | Yok (`ledger` zeminde, düzeltildi) | Ferah, 2 bulgu giderildi (`shots_v2`) | **PASS** |
| 24 | `24_mirrors_labyrinth.png` | `ODA 23 · Yansıma Labirenti` | Yok | Yok | Temiz | Ferah, ayna katmanı okunur | **PASS** |
| 25 | `25_mirrors_shrine.png` | `ODA 24 · Ayna Tapınağı` | Yok | Yok | Temiz | Sunak parıltısı ve perdeler net | **PASS** |
| 29 | `29_core_memory_vault.png` | `ODA 28 · Hafıza Kasası` | Yok | Yok | Temiz | 3 kristal geniş aralıklı, net | **PASS** |
| 30 | `30_core_bloom_garden.png` | `ODA 29 · Çiçek Bahçesi` | Yok | Yok | Temiz | Çok temiz, dramatik kompozisyon | **PASS** |
| 31 | `31_core.png` | `ODA 30 · Çekirdek` | Yok | Yok | Temiz | Tek kristal, sıfır gürültü | **PASS** |

### Kalan 14 Oda (Hızlı Tam Kontrol — `14/14 PASS`)
- `04_awakening_vigil.png`, `07_decay_weight.png`, `09_decay_shilda_wall.png` (`WallThorn` `E` ile etkileşilen kasıtlı kurban dikeni, dokunma tuzağı değil), `12_library_witness.png`, `14_library_page.png`, `15_library_forbidden_wing.png`, `18_experiment_circuit.png`, `20_experiment_quarantine.png`, `21_mirrors_reverse.png`, `22_mirrors_gallery.png`, `23_mirrors_unbroken.png`, `26_mirrors_1927.png`, `27_core_threshold.png`, `28_core_seal_chamber.png`: tamamında etiket çakışması **yok**, doğuşta temas tuzağı **yok**, eksik/bozuk doku **yok**, iki kademeli parıltı ve oda ferahlığı **temiz**.
