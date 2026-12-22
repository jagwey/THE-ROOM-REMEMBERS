# v1.23 P2 — Ara Sahne Tutarlılık, 960×540 Yükseltme & NORMAL Kıyafet Raporu

**Tarih:** 2026-12-22  
**Kodlama Standardı:** `960×540`, `24 fps`, `libtheora` (`-q:v 8`, `cs01`'in `-q:v 7` ayarının üstünde), `yuv420p`, `-an`; her `.ogv` için birebir `960×540` RGB `.png` poster.  
**Flow Kredi Özeti:** Başlangıç `580` · Harcanan **`15`** (üst sınır `150`) · Kalan **`565`** (`jagweyy`).  
**Yedek & Çalışma Klasörü:** `docs/specs/refs/staging/v123/cinematics_p2/` (eskiler `old/` altında).

---

## Klip Bazlı Özet Tablo

| Klip | Eski (Çözünürlük · Süre · Boyut) | Yeni (Çözünürlük · Süre · Boyut · Poster) | Kaynak / Yöntem | Kredi | İzleme Gözlemi (Baştan Sona 4 fps + Yakın Kontrol) |
|---|---|---|---|---:|---|
| `cs01_awakening_rift` | `960×540` · `18.00 s` · `8.36 MB` | **Korundu** (dokunulmadı) | Karar gereği yeniden sıkıştırılmadı | `0` | Mevcut onaylı kalite korundu (NORMAL kıyafet). |
| `cs02_shilda_garden` | `640×360` · `5.00 s` · `2.47 MB` | `960×540` · `5.00 s` · `7.01 MB` · `897 KB` | Flow 720p master (`01b4e205…`, 1280×720) → Lanczos 540p | `0` | Net çizgiler, kanonik Muhafız Asası sabit, beyaz-gümüş dantel kollar, Noroi baştan ayağa görünür, kırpışma/yazı yok, son kare sabit. |
| `cs03_subject_14` | `640×360` · `4.42 s` · `0.98 MB` | `960×540` · `4.42 s` · `2.72 MB` · `689 KB` | Flow 720p master (`5b9ed5ef…`, kare `14..119`) + 720p `"|A"` temizliği + izleyici-sol göz gri düzeltmesi | `0` | Palto köşesindeki `"|A"` izi 106 karenin tamamında 0 piksel (kızıl ışık geçişi korunarak); her karede yalnız izleyici-sağ göz kızıl, sol göz gri; 5 parmak temiz, son kare sabit. |
| `cs04_night_1927` | `640×360` · `3.96 s` · `1.23 MB` | `960×540` · `3.96 s` · `3.60 MB` · `706 KB` | Flow 720p master (`07d321c7…`, kare `0..94`) + kare `90..94` yumuşak kararma | `0` | Shilda cam ardında 5'er parmaklı ve tutarlı; X kilidi çevirip dönerken sırtına broş sıçramadan yumuşak kararmayla biter; yazı/kırpışma yok. |
| `cs05_memory_book` | `640×360` · `5.00 s` · `2.49 MB` | `960×540` · `4.88 s` · `5.01 MB` · `876 KB` | `nano3` (`fcdb066b…`, 2720×1530, `0` kredi) → `omni_1_2_flash` 720p i2v (`e00dd1c8…`, 5 s, `15` kredi), son 3 göz kırpma karesi kırpıldı (`117` kare) | `15` | Noroi NORMAL kıyafette (koyu yırtık palto + bordo atkı, fildişi pelerin yok); izleyici-sağ göz kızıl, sol göz gri; 5 parmak temiz; hayalet Shilda tamamen kaldırıldı (K-01); yükselen sayfalarda yalnız mürekkep çizimler (arkadan iki figür, kızıl örümcek zambağı, kemer), okunur harf yok; `3.5 s`'de tek doğal kırpma, son kare açık gözlü ve net. |
| `cs06_new_horizon` | `960×540` · `6.00 s` · `3.40 MB` | `960×540` · `6.00 s` · `3.45 MB` · `750 KB` | `nano3` keyframe düzenleme (`9e109092…`, 2720×1530) + önceki `cs06_crescent` hareket hattı (144 kare) | `0` | Yalnız Noroi'nin kıyafeti NORMAL koyu palto + bordo atkıya döndü; keskin kanlı hilal ay, kemer, Shilda, katedral kuleleri ve hareket birebir korundu; son kare çok temiz. |
| `cs06_new_horizon_apart` | `960×540` · `6.00 s` · `3.07 MB` | `960×540` · `6.00 s` · `3.11 MB` · `729 KB` | `nano3` keyframe düzenleme (`b8161ca5…`, 2720×1530) + aynı 144 kare hareket hattı | `0` | `cs06_new_horizon` ile arka plan/ay (`MAE 1.1`) ve Noroi (`MAE 1.76`) piksel düzeyinde eşleşir; Shilda tamamen yok, boş kayalık uçurum ve sis temiz. |
| `fin02b_shard_pull` | `960×540` · `13.50 s` · `7.12 MB` | **Korundu** (dokunulmadı) | Karar gereği yeniden sıkıştırılmadı | `0` | Mevcut onaylı kalite korundu (NORMAL kıyafet). |

**Altyazı / Zamanlama Notu:** Değişiklik önerisi gerekmez. `cs02`, `cs03`, `cs04`, `cs06` ve `cs06_apart` süreleri eskiyle kare düzeyinde aynıdır; `cs05_memory_book` `4.88 s` (`-0.125 s`) olup `CinematicOverlay` son kareyi (açık gözlü, net) altyazı okuma süresi dolana dek tutar.

---

## İletişim Sayfaları (Eski vs. Yeni Contact Sheet PNG'leri)

- `/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/specs/refs/staging/v123/cinematics_p2/contact_cs02_shilda_garden.png`
- `/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/specs/refs/staging/v123/cinematics_p2/contact_cs03_subject_14.png`
- `/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/specs/refs/staging/v123/cinematics_p2/contact_cs04_night_1927.png`
- `/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/specs/refs/staging/v123/cinematics_p2/contact_cs05_memory_book.png`
- `/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/specs/refs/staging/v123/cinematics_p2/contact_cs06_new_horizon.png`
- `/home/jagwey/Projects/THE-ROOM-REMEMBERS/docs/specs/refs/staging/v123/cinematics_p2/contact_cs06_new_horizon_apart.png`

---

## İzole Godot 4.7.2 Doğrulama Sonuçları (`trr p2cin`)

`~/.cache/trr_qa/bin/trr p2cin sync` ve `trr p2cin import` (6 yeni poster temiz içe aktarıldı) sonrasında sırayla tek Godot süreciyle çalıştırıldı:

| Denetim | Sonuç | Çıkış Kodu |
|---|---|---:|
| `thematic_canon_audit.gd` | `THEMATIC_CANON_AUDIT failures=0` | `0` |
| `final_sequence_audit.gd` | `FINAL DONE failures=0` | `0` |
| `v123_narrative_audit.gd` | `V123N DONE passes=255 failures=0` | `0` |
| `lore_canon_audit.gd` | `LORE failures=0` | `0` |
