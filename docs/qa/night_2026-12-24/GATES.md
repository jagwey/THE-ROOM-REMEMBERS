# Kapı aşma: kalan odalar (2026-12-25)

> Bulmaca çözümü içerir.

## Sonuç
İstenen dört odada kapalı kapı, gerçek oyun yoluyla aşılamadı; bu dört sahneye dokunulmadı.
Madde 5 taramasında beşinci bir oda çıktı: **`decay_vines`** sarmaşık kapısı normal girdiyle aşılıyordu. Aynı düzeltme orada uygulandı.
En zayıf nokta `experiment_cells`: zeminden yalnız 2,4 px eksik kalıyor (bkz. ONAY GEREKİR).

## Oda oda
Zemin y 288. Oyuncu zıplayınca ayağı 61,6 px yükselir; ceset basamağı 15 px ekler. "Eksik" = ayağın en yüksek noktası ile kapı üstü arasındaki fark.

| Oda | Kapı x / üstü (zeminden) | Zeminden | Cesetten | Aşılıyor mu | Değişiklik |
|---|---|---|---|---|---|
| `awakening` | 1090 / 80 px | 18,4 px eksik | 3,4 px eksik | hayır | yok |
| `decay_greenhouse` | 1000 / 100 px | 38,4 px eksik | 23,4 px eksik | hayır | yok |
| `decay_garden` | 820 / 100 px | 38,4 px eksik | 23,4 px eksik | hayır | yok |
| `experiment_cells` | 480 / 64 px | **2,4 px eksik** | 12,5 px payla **geçer**, ama kapı kapalıyken ceset elde edilemiyor | gerçek yolla hayır | yok |
| **`decay_vines`** | 650 / 76 px | yaklaşık 14,4 px eksik (hesap) | 0,6 px payla **geçti** | **evet** | çarpışma 72 → 296 px |

- Yöntem: yürü, zıpla, atıl, taşı ve bırak girdileri; oyuncu ışınlanmadı, kapı her denemede kapalıydı.
  `awakening`, `decay_greenhouse`, `decay_garden`: oda başına zeminden 36, cesetten 30 deneme. `experiment_cells`: zeminden 36.
- **Ceset nereden geldi:** Dört odada en kötü durumu görmek için ceset testte `damage()` ile üretildi, sonra gerçek girdiyle taşınıp kapının 8 px önüne bırakıldı.
  Yani bu satırlar "ceset olsaydı" sorusunun cevabıdır. `decay_vines` cesedi ise gerçek ölümle oluştu.
- **`experiment_cells` neden aşılamıyor:** Odadaki tek ölüm kaynağı diken ve o ölüm kapıyı aynı anda açıyor.
  Gerçek girdiyle ölçüldü: ceset varken kapının kapalı olduğu kare sayısı 0. Odada düşman ya da başka tehlike yok; lanet taşması ceset bırakmıyor.
  Diken ölümü `awakening` ve `decay_greenhouse` odalarında da kapıyı aynı karede açıyor.

### `decay_vines` ayrıntısı
- **Nasıl aşılıyordu:** Çiçek almadan ölümcül zemine yürüyünce ceset (622, 288) noktasına, kapının 14 px önüne düşüyor.
  Üstüne çıkıp düz zıplamak yetti; ilk denemede kapı kapalıyken x 780'e geçildi.
- **Kasıtlı mı:** Hayır. Oda metni kapının çiçekli bedenle açılacağını söylüyor.
- **Düzeltme:** `VineGateShape` 28×72 → 28×296, `ShortcutBlock/CollisionShape2D` konumu (0, -112). Alt kenar aynı (y 284), üst y 212 → -12. Çizim değişmedi.
- **Sonra:** 24 gerçek girdili denemede aşılmadı (en ileri x 627). Asıl yol çalışıyor: çiçek → ölüm → kapı açık → çıkışa yürüme (x 1245, çıkış 1240).

## Projedeki öteki engeller

| Engel | Durum |
|---|---|
| `decay_weight`, `experiment_intake`, `mirrors_gallery` kapıları | CODE_FIX.md'de düzeltildi; denetimde yine temiz |
| `mirrors_gallery` ruh mührü (110 px) | Taştan **1,4 px eksik**, tek geçerli deneme. Taş üstünde ceset hesapla aşar; odada ceset kaynağı bulunamadı, denenmedi |
| `library_forbidden_wing` 1. mühür | Zeminden 48,4 px eksik (12 deneme), aşılmadı |
| `library_forbidden_wing` 2. mühür | Denenmedi (aynı yükseklik, basamak yok) |
| `core_seal_chamber` bağları | Yolu kapatmıyor (`blocking = false`) |
| `mirrors_shrine` lanet engelleri (120 px) | Denenmedi; gölge atılmasıyla geçmek tasarım gereği |
| `decay_shilda_wall` çatlak duvar (320 px) | Denenmedi; zıplama yüksekliğinin çok üstünde |
| `awakening_passage` kapılı geçişi, `core_bloom_garden` atılma çizgisi | Denenmedi; katı kapı değil |
| `latch_gate.gd` | Hiçbir odada kullanılmıyor |

`experiment_quarantine`, `library_forbidden_wing`, `mirrors_labyrinth` ve `mirrors_shrine` sahnelerindeki `Gate` şekli kullanılmayan artıktır; ilk ve üçüncü odada kapanan kapı yok.

## Denetim
`scripts/dev/v124_code_fix_audit.gd`, `gate` bölümü 3 odadan 8 odaya çıktı. Her odada: kapı başta kapalı, kapalıyken aşılmıyor, açıkken yürüyerek geçiliyor.
`experiment_cells` cesetten değil zeminden denenir; ek olarak dikenin kapıyı açtığı ve odada başka ölüm kaynağı olmadığı denetlenir.
Bu bölüm hızlı kalsın diye oyuncuyu ve cesedi başlangıç yerine koyar; yukarıdaki tablo ayrı, gerçek girdili denemelerden gelir.

| Sahne | Sonuç |
|---|---|
| Şimdiki proje | 0 hata |
| `decay_vines` eski sahnesi (HEAD) | düştü: kapalı kapı aşıldı, x 785,6 |
| Dört odada kapı bilerek alçaltılınca (40, 60, 60, 76 px) | dördü de düştü |
| `experiment_cells` diken bağı silinince | düştü |

Dört odanın "eski sahnesi" bugünkü sahnedir ve geçer; kontrolün onlarda işe yaradığı alçaltılmış kapıyla gösterildi.

### Son koşu (temiz kopya, `trr n_gate sync` + `import` + `test`)
| Denetim | Sonuç |
|---|---|
| `v124_code_fix_audit` (tamamı, 86 sn) | 0 hata |
| `door_audit` | 0 hata |
| `v123_rooms_audit` | 145 geçti, 0 hata |
| `plate_rule_audit` | 0 hata |
| `jump_audit` | 0 hata |
| `v124_regression_audit` | 0 hata |
| `thematic_canon_audit` | 0 hata |
| Ek: `room_graph_audit`, `softlock_reset_audit` | 0 hata |
| Ek: `softlock_phase0_audit` | çıkış kodu 0 |

Başka ajan oda dosyalarını hâlâ düzenliyor; sonuçlar kopyanın alındığı andaki proje içindir.

## Değişen dosyalar
- `scenes/rooms/decay_vines.tscn` (şekil boyutu ve konum satırı)
- `scripts/dev/v124_code_fix_audit.gd` (`gate` bölümü)

## Doğrulanamayanlar
- `decay_vines` kapısının öbür taraftaki kolla açılması denenmedi; kapının açılma kodu değişmedi.
- Eski sürüm kaydıyla `experiment_cells` içinde cesetli ve kapalı kapılı bir durum: kodu okuyarak yol bulunamadı, gerçek kayıtla denenmedi.
- Telefonda ve dokunmatik girdiyle denenmedi.

## ONAY GEREKİR
1. **`experiment_cells` kapısını önlem olarak 88 → 312 px yapmak.** Önerim: evet. Pay 2,4 px; zıplama ya da oda biraz değişirse aşılır.
   "Aşılmayana dokunma" dendiği için yapılmadı.
2. `awakening` (cesetten 3,4 px) ve `mirrors_gallery` mührü (taştan 1,4 px) da dar paylı. Şimdilik değişiklik önermiyorum; `awakening` için denetim uyarır, mühür denetimde yok.

## Elenen seçenekler
- Bütün kapıları önlem olarak uzatmak: görev sınırının dışında.
- `decay_vines` ölüm noktasını kapıdan uzaklaştırmak: asıl çözüm de o cesede dayanıyor, onu bozabilirdi.
- Oyunu hızlandırılmış zamanla denemek: yanlış "aşılamadı" sonucu verdi; bütün sayılar sabit 60 kare/sn ile yeniden ölçüldü.

## Kaynaklar
`docs/qa/night_2026-12-24/CODE_FIX.md` (madde 6), `scripts/world/{gate_blocker,vine_gate,soul_seal,blood_thorn,curse_barrier,cracked_wall}.gd`, ilgili oda sahneleri. Dış kaynak kullanılmadı.

## Koordinatör eki (25 Ara 08:41)

- `experiment_cells` önlemi uygulandı: `GateShape` 32×88 → 32×312, `CollisionShape2D` konumu (0, -112). Öteki kapılarla aynı kalıp.
- `v124_code_fix_audit.gd` kapı bölümündeki bu odaya özel dal kaldırıldı; oda artık öbürleri gibi hem cesetten hem atılarak deneniyor.
- `n_gate` kopyasında: `v124_code_fix_audit only=gate` 0, `room_graph_audit` 0, `softlock_reset_audit` 0 hata; `softlock_phase0_audit` çıkış kodu 0.
- Yukarıdaki tabloda ve "ONAY GEREKİR" bölümünde bu oda için yazanlar değişiklikten önceki durumdur.
