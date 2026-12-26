# Noroi | v1.24.0 oran deneyi • 23.12.2026

[Godot karşılaştırması](noroi.png) — PNG’yi %100 aç. **İlk hareket testi için 7 baş (+%11,5)** öneriyorum. 2× koşuda yüz yakadan daha rahat ayrılıyor, ince profil korunuyor. 1× ve 0,9× boyutlarında 7,5 özgüne çok yakın. 6,5 mevcut oyunun belirgin baş siluetine en yakın seçenek, fakat saç omuz üstünde daha fazla yer kaplıyor. Küçük ölçekte kırmızı göz her karede okunacak kadar büyük değil.

## Tekrar

- Godot 4.7.2, GL Compatibility. Geçici çalışma dizini durdukça `bash /tmp/trr_noroi_BWus9f/run.sh` aynı PNG’yi yeniden üretir. Kaynaklar her iki klasörde de `idle/00.png` ve `run/00.png`. Oyun klasörü `assets/characters/noroi_motion`, N2 klasörü `/tmp/claude-1000/-home-jagwey-Projects-THE-ROOM-REMEMBERS/4acee9f5-9b62-4a26-badd-18d2f20578ad/scratchpad/n2/final2`.
- Sprite2D, nearest, piksele hizalama. Oyunda 96×96 merkezli kare ve (0,−44) ofseti ayaktan (48,92) uzaklık verir. N2 için 229×229 tuvali 96/229 ile ölçekle. Ayak ve gövde tüm N2 sütunlarında sabit. 640×360 canvas_items için kamera ve ekran çarpanlarını doğrudan çizime uygula. Normal 1280×720 → 2×, normal 640×360 → 1×, geniş salon 640×360 → 0,9×. Son sıra yalnız detaydır.
- N2 idle sol üst kökenli tahminler (px) — saç ucu y≈44, saçsız kafatası tepesi y≈51, çene altı y≈73, taban y≈220, boyun (115,75). Özgün oran 169/22 ≈ 7,68. Boyun sabitken tepe de hareket eder. Hedef N için baş ve saçın iki eksendeki çarpanı 145/(22N−24). Koşuda (128,77) pivotuyla aynı katsayıları kullan. Eğik pozdan yeni oran ölçme.
- İki Sprite2D üzerinde tamamlayıcı shader maskeleri kullan. Baş bölgesi idle için y < clamp(74 + 0,22(x−111), 74, 76), koşuda x > 109 ve y < clamp(74 + 0,31(x−117), 74, 79). Yalnız üst parçayı pivot çevresinde ölçekle.

Saç altındaki tepe ve çene yaklaşık. Baş yüksekliğinde 1 px fark oranı yaklaşık 0,35 değiştirir. Kesim çizgisi yakayı etkileyebilir. Bu iki statik kare nötr zeminde kamera ölçeğini taklit eder. Oda ışığı, fit zoom, hareket sırasındaki titreşim ve fiziksel telefon denenmedi. Kaynak PNG’ler ve oyun dosyaları değiştirilmedi.
