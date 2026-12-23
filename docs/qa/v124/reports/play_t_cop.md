# t_cop — İlk oyuncu metin ve yönlendirme testi

- **Oynanan:** v1.24.0, TestMode ile 30 ana oda + ODA 01A; oda başlıkları ve HUD hedefleri sırayla denetlendi. `data/dialogue` içindeki 15 set oyun içi etkileşimle oynatıldı.
- **Komutlar:** `~/.cache/trr_qa/bin/trr t_cop sync`, `... import`, `... test play_t_cop.gd` (Godot 4.7.2). Son çıktı: `PLAYTCOP DONE failures=0`.
- **Doğrulama:** 31/31 oda başlığı ve hedef doğru odayla eşleşti; hedefler 70 karakter sınırında. Oynatılan diyaloglarda sıra, konuşmacı ve metin beklenen varyantla eşleşti. Yanlış/eskimiş hedef, eksik ipucu veya yanlış konuşmacı bulunmadı.
- **Denenmedi:** Açılış hareketi, bulmacaları doğal yoldan çözerek oda geçişleri, görsel arayüz/kontrol yerleşimi, mobil cihaz ve final. TestMode seyahati kullanıldı; kapılı bazı metin etkileşimleri için deneme kopyasında oda bulmacaları çözüldü.
- **Sonuç:** Hata bulunmadı.
