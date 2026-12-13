# 01 — Oda matrisi (47 oda)

13 Aralık 2026 · v1.20.9 · 37 numaralı oda ve 10 yan oda

Satırlar `RoomManager.PROGRESS_ORDER` sırasındadır. HUD, ana numaraları **ODA 01–37** olarak gösterir. Yan odalar `SIDE_ROOM_HUB` içindeki merkezlerinin numarasını ve A ekini alır. **01A** listede en sonda yer alır ve Uyanış'a bağlıdır. **02** numaralı balkon isteğe bağlıdır. Uyanış'tan ana rotaya devam etmek için **03** kapısı kullanılır.

**W2b planı** kapsamında yalnızca `awakening_seal` kodu **314 → 725** olarak değiştirilecek. Bu tabloda mevcut sürüm esas alındı. Kırık Geçit'teki halka sırası 3 → 1 → 4 olarak kalacak.

Kapılar sütununda doğrudan bağlantıların HUD kodları bulunur. Kilitli geçişler de sayılmıştır. Kontrol noktaları oyuncunun izleyebileceği adımları özetler. Her adımın çıkış için zorunlu olduğu anlamına gelmez.

| ODA | Oda kimliği | Bölge | Başlık | Kapılar | Kontrol noktası |
|---|---|---|---|---|---|
| 01 | `awakening` | Uyanış | Uyanış | 03, 01A, 02 | Ağırlık ve beden plakası geçidi açar. 02 ve 01A yan kapılardır. |
| 02 | `awakening_balcony` | Uyanış | Gözlem Balkonu | 01, 02A | İsteğe bağlı balkon kolu. Beden basamağıyla iki sütunu aşınca Mahzen açılır. |
| 02A | `awakening_crypt` | Uyanış | İlk Bedenler Mahzeni | 02, 09 | Yatak ve sayfa sırası. 09 kısayolu ancak duvar Çürüme tarafından kırılınca açılır. |
| 03 | `awakening_passage` | Uyanış | Kırık Geçit | 01, 04 | Yarık yankısındaki 3 → 1 → 4 sırasıyla halkaları etkinleştir. |
| 04 | `awakening_seal` | Uyanış | Mühürlü Eşik | 03, 05 | Ağırlıklar ve kod mührü (`awakening_memory_code`). Mevcut kod **314**. |
| 05 | `awakening_vigil` | Uyanış | Nöbet Odası | 04, 06, 05A | Kapıya kadar yürüyen gölgeyi takip et ve nöbet kaydını incele. |
| 05A | `awakening_bellroom` | Uyanış | Sessiz Çanlar | 05 | Beden, yankı ve oyuncu plakaları ile çan sıraları. |
| 06 | `decay_vines` | Çürüme | Sarmaşık Yolu | 05, 07, 06A | Sarmaşık kısayolu ve Çürüme anısı. |
| 06A | `decay_catacombs` | Çürüme | Kemik Mahzeni | 06 | Beden köprüsüyle ikinci çukuru aş. 586 mührü kemik kaydına giden kapıyı açar. |
| 07 | `decay_weight` | Çürüme | Ağırlık Salonu | 06, 08, 07A | Taş mandalı ve beden plakası geçidi açar. |
| 07A | `decay_cistern` | Çürüme | Sarnıç | 07 | Tahliye plakası ve salın su seviyeleriyle üç günlük sayfasını topla. |
| 08 | `decay_greenhouse` | Çürüme | Sera | 07, 09 | Gölgenin gösterdiği orta saksıda beden bırak. |
| 09 | `decay_shilda_wall` | Çürüme | Çatlak Duvar | 08, 02A, 10 | Duvarı kırınca hem bahçe hem Mahzen kısayolu açılır. |
| 10 | `decay_garden` | Çürüme | Solmuş Bahçe | 09, 11, 10A | Çiçek sırası 7 → 2 → 9. Kovalama bitince kütüphane kapısını kontrol et. |
| 10A | `decay_rootworks` | Çürüme | Kök Damarları | 10 | Beden, taş ve su düzenekleri ile kök sırası. |
| 11 | `library_hall` | Kütüphane | Hafıza Kütüphanesi | 10, 12 | Raf sırası ve katalog (`library_catalog`). |
| 12 | `library_witness` | Kütüphane | Üç Tanık | 11, 13 | Beden, yankı ve oyuncu üç tanığı oluşturur. Mühür kodu 251. |
| 13 | `library_clockroom` | Kütüphane | Saatler Odası | 12, 14 | Kadran sırası 3 → 9 → 6. |
| 14 | `library_page` | Kütüphane | Unutulmuş Sayfa | 13, 15 | Sayfaları sırala (`library_page_order`). Sonraki oda Üst Raflar. |
| 15 | `library_upper_stacks` | Kütüphane | Üst Raflar | 14, 16, 15A | Ses → mühür → çiçek sırası yüksek kapıya giden tahtayı indirir. |
| 15A | `library_archive_vault` | Kütüphane | Kayıt Mahzeni | 15 | Beden ve yankı plakaları, kadranlar ve kayıt sırası. |
| 16 | `library_forbidden_wing` | Kütüphane | Yasak Kanat | 15, 17 | **Ruh Kesimi** kazanılır. İki mor mührü kır. İlk mühür parçasını (Shard1) al. |
| 17 | `library_reading_cell` | Kütüphane | Okuma Hücresi | 16, 18 | Kabini aç ve çentikli duvarı oku. |
| 18 | `experiment_cells` | Deney | Gözlem Hücreleri | 17, 19 | A ve B hücrelerinin kayıtlarını incele. |
| 19 | `experiment_intake` | Deney | Kabul Odası | 18, 20 | Kabul kaydını oku. Yetki kodunun üçüncü hanesi 8. |
| 20 | `experiment_circuit` | Deney | Yankı Devresi | 19, 21, 20A | Yankı ve anahtarlarla devreyi tamamla. |
| 20A | `experiment_twin_lab` | Deney | İkiz Laboratuvarı | 20 | Beden, yankı ve Ruh Kesimi düzenekleri ile dosya sırası. |
| 21 | `experiment_authority` | Deney | Yetki Masası | 20, 22 | Yetki mührü kodu 418. |
| 22 | `experiment_quarantine` | Deney | Karantina Mahzeni | 21, 23 | Kaset düzeneği çukurun üzerindeki yolu açar. |
| 23 | `experiment_core_conduit` | Deney | Ruh Damarları Kanalı | 22, 24 | Üç ruh damarını çöz (`experiment_conduit`). |
| 24 | `experiment_observation` | Deney | Gözlem Camı | 23, 25 | Yankı plakadayken projektör kolunu çek ve camı izle. |
| 25 | `mirrors_reverse` | Aynalar | Ayna Geçidi | 24, 26 | Ters yönlü geçidi aş. |
| 26 | `mirrors_dual` | Aynalar | İki Yankı | 25, 27 | Yankı ve ağırlık düzeneklerini tamamla. |
| 27 | `mirrors_gallery` | Aynalar | Bedenler Galerisi | 26, 28 | Üç beden plakasını etkinleştir. |
| 28 | `mirrors_unbroken` | Aynalar | Kırılmayan Ayna | 27, 29 | Yankı, taklit ve Shilda yüzleşmesi. |
| 29 | `mirrors_labyrinth` | Aynalar | Yansıma Labirenti | 28, 30, 29A | Ayna platformlarını ve beden köprüsünü geç. Karşı kıyı işareti köprüyü kalıcı kılar. |
| 29A | `mirrors_inverse_hall` | Aynalar | Ters Salon | 29 | Yankı, taklit ve karşıya geçiş düzenekleri ile yansıma sırası. |
| 30 | `mirrors_shrine` | Aynalar | Ayna Tapınağı | 29, 31 | **Gölge Atılması** kazanılır. Bariyerleri aş, sınavı tamamla ve ikinci mühür parçasını (Shard2) al. |
| 31 | `mirrors_1927` | Aynalar | 1927 Gecesi | 30, 32 | Gölgeyi izle ve yankıya dokun. |
| 32 | `core_threshold` | Çekirdek | Son Eşik | 31, 33 | Bedenlerle lanet bulutunu geç. |
| 33 | `core_ascent` | Çekirdek | Son Merdiven | 32, 34 | Ruh Kesimi, Gölge Atılması ve yankı plakası. |
| 34 | `core_seal_chamber` | Çekirdek | Mühür Odası | 33, 35 | Üç bağı çöz ve `core_seal` mührünü tamamla. |
| 35 | `core_memory_vault` | Çekirdek | Hafıza Kasası | 34, 36, 35A | Kayıt sırası 1927 → 1995 → son. |
| 35A | `core_last_record` | Çekirdek | Son Kayıt | 35 | Beden, yankı, mühür ve geçiş düzenekleri ile veda sırası. |
| 36 | `core_bloom_garden` | Çekirdek | Çiçek Bahçesi | 35, 37 | Gölge Atılması, ağırlık ve çiçek sırası 4 → 1 → 2. |
| 37 | `core` | Çekirdek | Çekirdek | 36 | Kristal için `core_seal`, iki mühür parçası ve Ruh Kesimi gerekir. Dalga savunması ve final. |
| 01A | `awakening_s_room` | Uyanış | S.'nin Odası | 01 | Giriş için 8 geri dönüş köşesi ve Gölge Atılması gerekir. Beş bölgenin sırasını tamamla. |

## Doğrulama kapsamı

Oda kimlikleri, adları ve kodları [RoomManager](../../../scripts/autoload/room_manager.gd) ile eşleştirildi. 94 yönlü bağlantı [oda sahneleri](../../../scenes/rooms/) ve [ek kapılar](../../../scripts/main.gd) üzerinden sayıldı. Akış bulguları için [FA-1](../full-audit-2026-12/fa1_flow.md) raporuna bakın.

[Oda grafiği denetimi](../../../scripts/dev/room_graph_audit.gd) bağlantıları, [bulmaca geçiş denetimi](../../../scripts/dev/puzzle_traversal_audit.gd) ise seçili odalarda kurulu düzeneklerle gidiş ve dönüşü sınar. Matris fiziksel cihazda baştan sona oynanmış bir test kaydı değildir.
