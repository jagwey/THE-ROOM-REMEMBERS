extends RefCounted
## Ara sahnelerin tek veri tablosu: sahne -> çekimler. Oynatıcı: `cinematic_overlay.gd`, görüntü: `cinematic_shot_view.gd`.
## Resim listesi ve çizim tarifleri: docs/specs/CINEMATIC_SHOTS.md (metin değişirse orası da güncellenir).
##
## Dosya adı sıradan gelir: `<id>_s<N>.webp`, isteğe bağlı `<id>_s<N>_depth.webp` (beyaz = yakın).
## Çekim alanları:
##   lines    Her öğe bir dokunuş. Boşsa çekim yine dokunuş bekler.
##   speaker  Bandın üstündeki ad; "@shilda" oyuncunun bildiği adı kullanır. Yoksa anlatıcı.
##   from/to  Kamera (x, y, yakınlık); x/y resmin 0–1 oranı.
##   blink    true ise `<id>_s<N>_blink.webp` göz kırpar.
##   shake    Çekim açılışında tek sarsıntı (piksel).
##   sfx      [{id, db, line, delay}] — `line` satır sırası, `delay` satırdan sonra saniye.
##   lights   [{at, r, color, power, mode}] — mode: steady | pulse | candle | flicker | fade
##   fog      {power, color, top} — top: sisin başladığı yükseklik (0 üst, 1 alt)
##   sweep    {power, color, width} — resmin üstünde ağır ağır kayan ışık
##   dust/petals/embers/leaves  Parçacık yoğunluğu (0–1.5)
##   pages    {count, at, clear_left} — `at` noktasından savrulan kitap sayfaları;
##            `clear_left` verilirse sayfalar bu x'in soluna (yüzün üstüne) geçmeden söner

const SHOTS_DIR := "res://assets/cinematics/shots"

const RED := Color("#ff3a4e")
const DEEP_RED := Color("#c01830")
const CANDLE := Color("#ffb066")
const PALE := Color("#cfd8ea")
const MIST := Color("#8d8296")
const RED_MIST := Color("#7a3344")

const TABLE := {
	"cs01_awakening_rift": [
		{
			"lines": ["Saat 03:14'te durmuş."],
			"from": Vector3(0.50, 0.50, 1.08), "to": Vector3(0.50, 0.42, 1.26),
			"dust": 0.8,
			"lights": [{"at": Vector2(0.50, 0.33), "r": 0.30, "color": PALE, "power": 0.22, "mode": "pulse"}],
			"sfx": [{"id": &"clock_tick", "db": 0.0, "line": 0}],
		},
		{
			"lines": ["Burada düşen, düştüğü yerde kalıyor."],
			"from": Vector3(0.38, 0.78, 1.52), "to": Vector3(0.52, 0.78, 1.60),
			"dust": 0.6,
			"lights": [{"at": Vector2(0.67, 0.84), "r": 0.26, "color": RED, "power": 0.55, "mode": "pulse"}],
			"sfx": [{"id": &"death_chord", "db": -8.0, "line": 0}],
		},
		{
			"lines": ["Koridorun ucunda durdu.", "Her uyanışını oradan izlemiş."],
			"from": Vector3(0.50, 0.50, 1.08), "to": Vector3(0.62, 0.52, 1.28),
			"dust": 0.5,
			"fog": {"power": 0.42, "color": MIST, "top": 0.45},
			"lights": [{"at": Vector2(0.21, 0.62), "r": 0.20, "color": CANDLE, "power": 0.40, "mode": "candle"}],
			"sfx": [{"id": &"curse_whisper", "db": -10.0, "line": 0}],
		},
		{
			"lines": ["Adını söylemedi."],
			"blink": true,
			"from": Vector3(0.50, 0.48, 1.10), "to": Vector3(0.50, 0.44, 1.20),
			"dust": 0.7,
			"sfx": [{"id": &"breath", "db": -6.0, "line": 0}],
		},
		{
			"lines": ["Gitmiş.", "Geriye bir zambak kalmış."],
			"from": Vector3(0.44, 0.80, 1.46), "to": Vector3(0.36, 0.80, 1.68),
			"dust": 0.5,
			"fog": {"power": 0.24, "color": MIST, "top": 0.60},
			"lights": [
				{"at": Vector2(0.24, 0.62), "r": 0.24, "color": CANDLE, "power": 0.45, "mode": "candle"},
				{"at": Vector2(0.34, 0.76), "r": 0.12, "color": RED, "power": 0.40, "mode": "pulse"},
			],
			"sfx": [{"id": &"echo_playback", "db": -8.0, "line": 0}],
		},
	],
	"cs02_shilda_garden": [
		{
			"speaker": "@shilda",
			"lines": ["Sana el kaldırdığımda o eli mühür kaldırıyor.", "İstesem de duramıyorum."],
			"from": Vector3(0.50, 0.50, 1.08), "to": Vector3(0.47, 0.42, 1.16),
			"dust": 0.8,
			"lights": [{"at": Vector2(0.145, 0.175), "r": 0.13, "color": RED, "power": 0.45, "mode": "pulse"}],
		},
		{
			"speaker": "@shilda",
			"lines": ["Her düştüğünde yanına geldim.", "O kırmızı çiçeği bırakan bendim."],
			"from": Vector3(0.56, 0.50, 1.14), "to": Vector3(0.46, 0.52, 1.18),
			"dust": 0.3, "petals": 0.9,
			"lights": [{"at": Vector2(0.62, 0.58), "r": 0.20, "color": RED, "power": 0.36, "mode": "pulse"}],
			"sfx": [{"id": &"echo_playback", "db": -11.0, "line": 1}],
		},
		{
			"speaker": "@shilda",
			"lines": ["Kaç kez olduğunu ben hiç unutmadım."],
			"from": Vector3(0.50, 0.48, 1.24), "to": Vector3(0.50, 0.50, 1.07),
			"dust": 1.0,
			"fog": {"power": 0.30, "color": MIST, "top": 0.55},
			"sweep": {"power": 0.10, "color": PALE, "width": 0.30},
		},
	],
	"cs03_subject_14": [
		{
			"lines": ["1995. Ses ve Hafıza Kliniği.", "Belgeyi kendi elinle imzaladın."],
			"from": Vector3(0.50, 0.50, 1.07), "to": Vector3(0.52, 0.48, 1.22),
			"dust": 0.9,
			"lights": [{"at": Vector2(0.50, 0.22), "r": 0.42, "color": CANDLE, "power": 0.20, "mode": "flicker"}],
			"sfx": [{"id": &"page_turn", "db": -4.0, "line": 1, "delay": 0.35}],
		},
		{
			"lines": ["O gece hafızanı sildiler.", "Neden geldiğini bile unuttun."],
			"from": Vector3(0.50, 0.50, 1.12), "to": Vector3(0.50, 0.48, 1.15),
			"dust": 0.3,
			"fog": {"power": 0.22, "color": PALE, "top": 0.20},
			"lights": [{"at": Vector2(0.50, 0.10), "r": 0.50, "color": PALE, "power": 0.08, "mode": "flicker"}],
			"sfx": [{"id": &"breath", "db": -9.0, "line": 0}],
		},
		{
			"lines": ["Göğsünün solunda ince bir iz kaldı.", "Oraya ne koyduklarını kayda geçmediler."],
			"from": Vector3(0.50, 0.50, 1.08), "to": Vector3(0.52, 0.48, 1.26),
			"dust": 0.6,
			"sweep": {"power": 0.12, "color": PALE, "width": 0.18},
		},
	],
	"cs04_night_1927": [
		{
			"lines": ["17 Haziran 1927, saat 03:14.", "Tesisteki bütün saatler aynı anda durdu."],
			"from": Vector3(0.50, 0.50, 1.07), "to": Vector3(0.50, 0.46, 1.22),
			"dust": 0.9,
			"lights": [{"at": Vector2(0.525, 0.46), "r": 0.22, "color": PALE, "power": 0.26, "mode": "pulse"}],
			"sfx": [{"id": &"clock_tick", "db": -2.0, "line": 0}],
		},
		{
			"lines": ["Kapılar dışarıdan kilitlendi."],
			"from": Vector3(0.50, 0.50, 1.08), "to": Vector3(0.50, 0.48, 1.26),
			"dust": 0.5,
			"lights": [{"at": Vector2(0.50, 0.11), "r": 0.36, "color": PALE, "power": 0.18, "mode": "flicker"}],
			"sfx": [{"id": &"iron_lock", "db": -3.0, "line": 0}],
		},
		{
			"lines": ["Camın arkasında biri duruyordu.", "İçeriyi izledi. Kapıyı açmadı."],
			"from": Vector3(0.50, 0.50, 1.07), "to": Vector3(0.53, 0.46, 1.17),
			"dust": 0.3,
			"fog": {"power": 0.32, "color": MIST, "top": 0.50},
			"sweep": {"power": 0.13, "color": PALE, "width": 0.16},
		},
	],
	"cs05_memory_book": [
		{
			"lines": ["Kızıl cildin üstünde kendi adın yazıyor.", "Sayfalar eski ölümlerinle dolu."],
			"from": Vector3(0.46, 0.46, 1.08), "to": Vector3(0.54, 0.52, 1.18),
			"dust": 0.4, "embers": 0.9,
			"pages": {"count": 7, "at": Vector2(0.58, 0.70), "clear_left": 0.50},
			"lights": [
				{"at": Vector2(0.56, 0.70), "r": 0.24, "color": RED, "power": 0.60, "mode": "pulse"},
				{"at": Vector2(0.063, 0.61), "r": 0.14, "color": CANDLE, "power": 0.55, "mode": "candle"},
				{"at": Vector2(0.152, 0.44), "r": 0.10, "color": CANDLE, "power": 0.50, "mode": "candle"},
				{"at": Vector2(0.90, 0.72), "r": 0.14, "color": CANDLE, "power": 0.50, "mode": "candle"},
			],
			"sfx": [{"id": &"book_pages", "db": -4.0, "line": 0}],
		},
		{
			"lines": ["Her düşüşte unuttuğun ne varsa burada.", "Unutulanların Kitabı hepsini senin için saklamış."],
			"from": Vector3(0.50, 0.50, 1.07), "to": Vector3(0.57, 0.42, 1.22),
			"dust": 0.3, "embers": 1.3,
			"pages": {"count": 9, "at": Vector2(0.60, 0.36), "clear_left": 0.32},
			"lights": [{"at": Vector2(0.60, 0.34), "r": 0.30, "color": RED, "power": 0.40, "mode": "pulse"}],
			"sfx": [{"id": &"book_pages", "db": -5.0, "line": 0}],
		},
	],
	"cs06_new_horizon": [
		{
			"lines": ["Gerçek rüzgâr yüzünüze vuruyor.", "İkiniz de dışarıdasınız."],
			"from": Vector3(0.44, 0.54, 1.18), "to": Vector3(0.56, 0.46, 1.10),
			"dust": 0.7, "leaves": 0.8,
			"fog": {"power": 0.26, "color": RED_MIST, "top": 0.55},
			"lights": [{"at": Vector2(0.755, 0.320), "r": 0.32, "color": RED, "power": 0.30, "mode": "pulse"}],
			"sfx": [{"id": &"breath", "db": -10.0, "line": 0}],
		},
		{
			"lines": ["Gökte devasa bir Kızıl Ay yükseliyor.", "X'in izi bu yeni dünyanın ötesine uzanıyor."],
			"from": Vector3(0.48, 0.56, 1.22), "to": Vector3(0.48, 0.46, 1.10),
			"dust": 0.3,
			"fog": {"power": 0.36, "color": RED_MIST, "top": 0.50},
			"lights": [{"at": Vector2(0.488, 0.539), "r": 0.50, "color": RED, "power": 0.30, "mode": "pulse"}],
		},
	],
	"cs06_new_horizon_apart": [
		{
			"lines": ["Gerçek rüzgâr yüzüne vuruyor.", "Eşik geride kaldı."],
			"from": Vector3(0.44, 0.54, 1.18), "to": Vector3(0.56, 0.46, 1.10),
			"dust": 0.7, "leaves": 0.8,
			"fog": {"power": 0.26, "color": RED_MIST, "top": 0.55},
			"lights": [{"at": Vector2(0.755, 0.320), "r": 0.32, "color": RED, "power": 0.30, "mode": "pulse"}],
			"sfx": [{"id": &"breath", "db": -10.0, "line": 0}],
		},
		{
			"lines": ["Gökte devasa bir Kızıl Ay yükseliyor.", "X'in izi bu yeni dünyanın ötesine uzanıyor."],
			"from": Vector3(0.48, 0.56, 1.22), "to": Vector3(0.48, 0.46, 1.10),
			"dust": 0.3,
			"fog": {"power": 0.36, "color": RED_MIST, "top": 0.50},
			"lights": [{"at": Vector2(0.488, 0.539), "r": 0.50, "color": RED, "power": 0.30, "mode": "pulse"}],
		},
	],
	"fin02b_shard_pull": [
		{
			"lines": ["X elini uzatıyor.", "Göğsünün solunda bir şey kıpırdıyor."],
			"from": Vector3(0.50, 0.50, 1.07), "to": Vector3(0.50, 0.48, 1.22),
			"dust": 0.8,
			"sfx": [
				{"id": &"seal_key", "db": -4.0, "line": 0, "delay": 0.3},
				{"id": &"keeper_charge", "db": -4.0, "line": 1},
			],
		},
		{
			"lines": ["İçinde taşıdığın şey yerinden sökülüyor."],
			"from": Vector3(0.50, 0.48, 1.12), "to": Vector3(0.58, 0.44, 1.32),
			"shake": 5.0,
			"embers": 1.3,
			"lights": [{"at": Vector2(0.66, 0.46), "r": 0.17, "color": RED, "power": 0.34, "mode": "pulse"}],
			"sfx": [
				{"id": &"wall_crack", "db": -2.0, "line": 0},
				{"id": &"hurt", "db": -4.0, "line": 0, "delay": 0.2},
			],
		},
		{
			"lines": ["Küçük, keskin, kıpkırmızı bir kıymık.", "Baştan beri göğsündeymiş."],
			"from": Vector3(0.50, 0.50, 1.07), "to": Vector3(0.50, 0.48, 1.16),
			"dust": 0.9,
			"lights": [{"at": Vector2(0.558, 0.424), "r": 0.15, "color": RED, "power": 0.60, "mode": "pulse"}],
			"sfx": [{"id": &"echo_playback", "db": -10.0, "line": 0}],
		},
		{
			"lines": ["X avucunu kapatıyor.", "Göğsündeki sıcaklık sönüyor."],
			"from": Vector3(0.50, 0.48, 1.26), "to": Vector3(0.50, 0.50, 1.07),
			"dust": 0.4,
			"fog": {"power": 0.36, "color": MIST, "top": 0.55},
			"lights": [{"at": Vector2(0.706, 0.479), "r": 0.16, "color": DEEP_RED, "power": 0.70, "mode": "fade"}],
			"sfx": [
				{"id": &"land", "db": -2.0, "line": 0},
				{"id": &"seal_key", "db": -6.0, "line": 0, "delay": 0.5},
			],
		},
	],
}

## Görülme bayrağı olmayan, yalnız `play_clip` ile oynayan sahneler.
const CLIP_ONLY: Array[String] = ["fin02b_shard_pull"]


static func has(cutscene_id: String) -> bool:
	return TABLE.has(cutscene_id)


static func shots(cutscene_id: String) -> Array:
	return TABLE.get(cutscene_id, [])


## Bir sahnenin bütün satırları, gösterildiği sırayla.
static func lines_of(cutscene_id: String) -> Array[String]:
	var out: Array[String] = []
	for shot: Dictionary in shots(cutscene_id):
		for line: String in shot.get("lines", []):
			out.append(line)
	return out


## `play_once` ile açılan sahneler: kimlik -> satırlar.
static func flagged_lines() -> Dictionary:
	var out := {}
	for id: String in TABLE:
		if not CLIP_ONLY.has(id):
			out[id] = lines_of(id)
	return out


## `index` 0'dan başlar; `suffix`: "", "_depth" ya da "_blink".
static func picture_path(cutscene_id: String, index: int, suffix: String = "") -> String:
	return "%s/%s_s%d%s.webp" % [SHOTS_DIR, cutscene_id, index + 1, suffix]
