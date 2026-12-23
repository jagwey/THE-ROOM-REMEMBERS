# v1.24.0 Oyun Testi Raporu — `t_c2` (İlerleme kaybı ve takılma)

**Sonuç:** 1 küçük hata (yalnız günlük hatası). İlerleme kaybı, kaybolan yetenek/bulmaca veya kalıcı takılma bulunmadı.

## Kapsam ve komutlar
- **Oda:** 31 (30 ana oda + `awakening_s_room`). Hepsi ekransız (headless).
- **Komut:** `~/.cache/trr_qa/bin/trr t_c2 test <betik>`; betikler `~/.cache/trr_qa/copy/t_c2/scripts/dev/tc2_*.gd`, günlükler `~/.cache/trr_qa/data/t_c2/*.log`.
- Ek olarak oyunun kendi denetimi `puzzle_traversal_audit.gd`: 12 PASS, failures=0.

| Durum | Betik | Sonuç |
|---|---|---|
| Kaydet ve Çık → Devam; bellek silinip Devam (odanın bulmacası çözülmemişken ve çözülmüşken), 31 oda | `tc2_a` | Kayıp yok (2 FAIL benim kurulumumdan, aşağıda) |
| Ölürken kesilme | `tc2_b` | 25 OK |
| Oda geçişi sırasında kesilme | `tc2_b` | 5 OK |
| Lanet 99 iken ölüm; hızlı yolculuk (`core` → diğer 30 oda) ve yolculuk ortasında kesilme (3) | `tc2_b` | OK |
| Lanet dolunca ele geçirilme, 0 / 1 / 3,9 / 4,2 sn'de kesilme | `tc2_c`, `tc2_e` | Lanet 50'ye iner, bulmaca ve yetenek durur, oyuncu yürür |
| Çekirdek savunması yarıda: ölüm, kesilme, Kaydet ve Çık, ele geçirilme, kapıdan çıkıp dönme | `tc2_c`, `tc2_f`, `tc2_i` | Savunma iptal olur, yeniden başlar; kristal finale hazır hale gelir |
| 7 kapı, iki yönde geçiş; kesilip Devam sonrası hâlâ açık | `tc2_c`, `tc2_g`, `tc2_j` | OK |
| Bulmaca etkileşimlerini ters sırada yapma, 31 oda | `tc2_c` | Eksik kalan yok, Devam OK (sınırı aşağıda) |
| v1.22 ve v1.23 biçiminde kayıt açma + kapıdan ileri/geri | `tc2_d` | v1.22: 30 OK / 0 FAIL; v1.23: 0 FAIL |

## Bulgular

### 1. `KÜÇÜK` · `experiment_intake`, `mirrors_gallery`, `decay_weight` · Plaka basılıyken başlığa dönünce betik hatası
- **Yeniden üretme:** Basınç plakasının üstünde dur (plaka basılı) → oturum menüsü → "Kaydet ve Çık".
- **Beklenen:** Başlığa hatasız dönüş.
- **Olan:** Günlüğe betik hatası düşüyor. Başlık açılıyor, Devam doğru odaya dönüyor, ilerleme kaybı yok.
- **Dosya:satır:** `scripts/ui/hud_controller.gd:1611` (`_on_live_feedback`). Sahne sökülürken `pressure_plate.gd` plakanın durumunu yeniden yayınlıyor (`:30` → `:98` → `:121`), sinyal `puzzle_manager.gd:175` ve `gate_blocker.gd:129` üzerinden ağaçtan çıkmış HUD'a ulaşıyor.
- **Kanıt:** `SCRIPT ERROR: Cannot call method 'create_timer' on a null value.` İki ayrı yol: gerçek "Kaydet ve Çık" düğmesi (`h.log` satır 16, 43, 70; basılı 3 plakanın 3'ü) ve doğrudan başlığa dönüş (`c_o3.log` satır 26, 53). Basılı olmayan plaka hata vermedi.
- **Öneri (denenmedi):** `_on_live_feedback` başında `if not is_inside_tree(): return`.
- **Not:** `decay_weight` denemesinde başlıkta bellekte `decay_weight_latch` kısmi işareti kaldı. Görünür bir etkisi çıkmadı, ayrıca incelenmedi.

## Elenen şüpheler
- **Diyalog kapanınca oyuncu duruyor:** Yön tuşu diyalog boyunca basılı kalırsa karakter yürümez, tuşu bırakıp yeniden basınca yürür. Bilinçli kural: `mobile_input_manager.gd:31-33` ve `:113` (`_need_neutral`). `tc2_k` ile doğrulandı.
- **Ele geçirilmeden sonra yürüyememe:** Açık diyalog `interact` ile geçilince yürüyor.
- **Mühürsüz ele geçirilme `awakening`'e döndürüyor:** Bulmaca ve yetenekler duruyor, geri gidilebiliyor. Mesafe şikâyeti `play_t_a1.md` bulgu 1'de.
- **Savunma sırasında hızlı yolculuk yok:** Bilinçli ret ("Kristali korurken ayrılamam.").
- **`tc2_a`'daki 2 FAIL (`library_forbidden_wing`):** Benim hazırladığım kayda geç oda göçü `library_shelf_order` ekliyor. Eklenen var, silinen yok.

## Denenmeyenler ve sınırlar
- Oyuncudan alınmış gerçek v1.22/v1.23 kaydı yoktu; kayıtlar o biçimlerde elle kuruldu.
- "Kesilme" işletim sistemi düzeyinde süreç öldürme değil; bellek silinip sahne diskten yeniden kuruldu. Diske yazma ortasında kesilme denenmedi.
- Bulmacaların çoğu baştan sona elle oynanmadı: betik çözülmüş saydı ya da oyuncuyu nesnenin yanına ışınlayıp etkileşti.
- Ters sıra denemesi yalnız 15 odada anlamlı; kalan 16 odada tek başına etkileşim hiçbir sırada bulmaca çözmüyor.
- Savunma dalgaları dövüşülmedi, `debug_clear_wave` ile geçildi.
- Telefon, dokunmatik ve ekran görüntüsü denenmedi.
