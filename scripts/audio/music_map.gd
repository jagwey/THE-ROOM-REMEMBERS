extends RefCounted
## Müzik eşlemesi — TEK YER. AudioManager yalnız bu tabloları okur; parça değiştirmek / ses ayarı
## için kod değil burası düzenlenir. Dosyalar assets/audio/music/ (~-18 LUFS, döngülü çalınır).
## Kaynak/lisans: docs/specs/AUDIO_PROVENANCE.md.
##
## TRACKS: parça kimliği -> {file, db}. db = Music veri yolu içindeki hedef seviye (dB); ayarlar
##         menüsündeki Müzik sürgüsü bunun üstüne Music bus'ında uygulanır.
## ROOM_ROUTES: tek oda istisnası (oda kimliği -> parça kimliği). Önce buna bakılır.
## REGION_ROUTES: bölge (oda kimliğinin "_" öncesi; "decay_garden" -> "decay") -> parça kimliği.
## ROOM_MOODS: aynı bölge parçasını kesmeden (baştan başlatmadan) oda karakteri ayrışması:
##             {db_offset, lpf_hz, pitch, fade}.
## CUES: özel durumlar (başlık ekranı, ruh düşmanıyla çatışma katmanı, final) -> parça kimliği.
## Eşleme yoksa ya da dosya eksikse AudioManager bölgenin prosedürel (synth) müziğine düşer.

const DEFAULT_LPF_HZ := 20500.0
const MOOD_FADE_DEFAULT_SEC := 1.4

## v1.23: -18 LUFS kaynaklarda telefon hoparlöründe duyulabilirlik için +5..+6.5 dB dengelendi
## (eski -15.5..-17.5 dB ayarı telefonda -35..-47 LUFS'a düşüp ortam sesinin altında kayboluyordu).
const TRACKS := {
	"title": {"file": "res://assets/audio/music/title.ogg", "db": -9.5, "xfade": 1.8},
	## Uyanış koridoru (awakening_s_room): başlık temasının kısık, mahrem yankısı.
	"title_echo": {"file": "res://assets/audio/music/title.ogg", "db": -12.5, "xfade": 2.5},
	"awakening": {"file": "res://assets/audio/music/awakening.ogg", "db": -9.0, "xfade": 2.5},
	"decay": {"file": "res://assets/audio/music/decay.ogg", "db": -10.5},
	## Çekirdek bahçesi (core_bloom_garden): decay temasının sıcak dönüşü.
	"decay_bloom": {"file": "res://assets/audio/music/decay.ogg", "db": -11.0, "xfade": 3.0},
	"library": {"file": "res://assets/audio/music/library.ogg", "db": -11.0},
	"experiment": {"file": "res://assets/audio/music/experiment.ogg", "db": -10.0, "xfade": 2.2},
	"mirrors": {"file": "res://assets/audio/music/mirrors.ogg", "db": -11.0},
	"core": {"file": "res://assets/audio/music/core.ogg", "db": -8.0, "xfade": 2.2},
	"finale": {"file": "res://assets/audio/music/finale.ogg", "db": -9.0, "xfade": 3.0},
	## Paralel katman: bölge parçasının üstüne biner (değiştirmez), bkz. COMBAT_* sabitleri.
	"combat_layer": {"file": "res://assets/audio/music/combat_layer.ogg", "db": -10.0},
}

const ROOM_ROUTES := {
	"awakening_s_room": "title_echo",
	"core_bloom_garden": "decay_bloom",
}

const REGION_ROUTES := {
	"awakening": "awakening",
	"decay": "decay",
	"library": "library",
	"experiment": "experiment",
	"mirrors": "mirrors",
	"core": "core",
}

## Bölge içi tek düze kalan kilit odalarda parçayı kesmeden filtre / perde / seviye ayrışması.
const ROOM_MOODS := {
	## ODA 04 Nöbet Odası: hafif boğuk, gergin nöbet sessizliği.
	"awakening_vigil": {"db_offset": -0.5, "lpf_hz": 2800.0, "pitch": 0.98, "fade": 1.2},
	## ODA 14 Yasak Kanat (Ruh Kesimi): ağır kadife/taş kapı ardında boğuk, derin yasak arşiv.
	"library_forbidden_wing": {"db_offset": -1.0, "lpf_hz": 1350.0, "pitch": 0.96, "fade": 1.5},
	## ODA 19 Karantina Mahzeni: kapalı, klostrofobik ve ağır karantina basıncı.
	"experiment_quarantine": {"db_offset": 0.5, "lpf_hz": 1150.0, "pitch": 0.95, "fade": 1.4},
	## ODA 24 Ayna Tapınağı (Gölge Atılması): berrak, hafif tiz kristal gerilim.
	"mirrors_shrine": {"db_offset": 1.0, "lpf_hz": 2600.0, "pitch": 1.04, "fade": 1.4},
	## ODA 25 1927 Gecesi: donmuş anı filtresi — telefon hoparlöründe cam armonikleri koruyan 1450 Hz LPF.
	"mirrors_1927": {"db_offset": -0.5, "lpf_hz": 1450.0, "pitch": 0.95, "fade": 1.6},
	## ODA 27 Mühür Odası: yavaşlamış, ağır ritüel nabzı (telefon >300 Hz netliği korunur).
	"core_seal_chamber": {"db_offset": 0.5, "lpf_hz": 2200.0, "pitch": 0.95, "fade": 1.4},
	## ODA 28 Hafıza Kasası: kapalı kasa yankısı; ODA 29 Çiçek Bahçesi açılımına zemin hazırlar.
	"core_memory_vault": {"db_offset": -0.5, "lpf_hz": 1600.0, "pitch": 1.0, "fade": 1.4},
}

const CUES := {
	"title": "title",
	"combat": "combat_layer",
	"finale": "finale",
}

## Keşif geçişleri (parça başına "xfade" yoksa).
const XFADE_DEFAULT_SEC := 2.4
## Çatışma katmanı: giriş/çıkış süresi, bölge parçasının kısılması (dB) ve son temastan sonra bekleme.
const COMBAT_IN_SEC := 0.8
const COMBAT_OUT_SEC := 2.5
const COMBAT_DUCK_DB := -4.0
## Bölge bazında ek kısma: library (D#m) combat'ın E pedalıyla yarım ton sürtünür.
const COMBAT_EXTRA_DUCK := {"library": -3.5}
const COMBAT_HOLD_SEC := 3.0


static func track_for_room(room_id: String, region: String) -> String:
	if ROOM_ROUTES.has(room_id):
		return String(ROOM_ROUTES[room_id])
	return String(REGION_ROUTES.get(region, ""))


static func track_for_cue(cue: String) -> String:
	return String(CUES.get(cue, ""))


static func has_track(track_id: String) -> bool:
	return TRACKS.has(track_id) and ResourceLoader.exists(String(TRACKS[track_id]["file"]))


static func file_of(track_id: String) -> String:
	return String(TRACKS[track_id]["file"]) if TRACKS.has(track_id) else ""


static func db_of(track_id: String) -> float:
	return float(TRACKS[track_id].get("db", -11.0)) if TRACKS.has(track_id) else -11.0


static func mood_for_room(room_id: String) -> Dictionary:
	if ROOM_MOODS.has(room_id):
		var m: Dictionary = ROOM_MOODS[room_id]
		return {
			"db_offset": float(m.get("db_offset", 0.0)),
			"lpf_hz": float(m.get("lpf_hz", DEFAULT_LPF_HZ)),
			"pitch": float(m.get("pitch", 1.0)),
			"fade": float(m.get("fade", MOOD_FADE_DEFAULT_SEC)),
		}
	return {"db_offset": 0.0, "lpf_hz": DEFAULT_LPF_HZ, "pitch": 1.0, "fade": MOOD_FADE_DEFAULT_SEC}


static func effective_db_for(track_id: String, room_id: String = "") -> float:
	var base := db_of(track_id)
	if room_id == "":
		return base
	return base + float(mood_for_room(room_id)["db_offset"])


static func xfade_of(track_id: String) -> float:
	return float(TRACKS[track_id].get("xfade", XFADE_DEFAULT_SEC)) if TRACKS.has(track_id) else XFADE_DEFAULT_SEC


static func combat_duck_db(region: String) -> float:
	return COMBAT_DUCK_DB + float(COMBAT_EXTRA_DUCK.get(region, 0.0))
