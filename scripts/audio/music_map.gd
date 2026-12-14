extends RefCounted
## Müzik eşlemesi — TEK YER. AudioManager yalnız bu tabloları okur; parça değiştirmek / ses ayarı
## için kod değil burası düzenlenir. Dosyalar assets/audio/music/ (~-18 LUFS, döngülü çalınır).
## Kaynak/lisans: docs/specs/AUDIO_PROVENANCE.md.
##
## TRACKS: parça kimliği -> {file, db}. db = Music veri yolu içindeki hedef seviye (dB); ayarlar
##         menüsündeki Müzik sürgüsü bunun üstüne Music bus'ında uygulanır.
## ROOM_ROUTES: tek oda istisnası (oda kimliği -> parça kimliği). Önce buna bakılır.
## REGION_ROUTES: bölge (oda kimliğinin "_" öncesi; "decay_garden" -> "decay") -> parça kimliği.
## CUES: özel durumlar (başlık ekranı, ruh düşmanıyla çatışma katmanı, final) -> parça kimliği.
## Eşleme yoksa ya da dosya eksikse AudioManager bölgenin prosedürel (synth) müziğine düşer.

const TRACKS := {
	"title": {"file": "res://assets/audio/music/title.ogg", "db": -13.5, "xfade": 1.8},
	## Uyanış koridoru (awakening_s_room): başlık temasının kısık yankısı.
	"title_echo": {"file": "res://assets/audio/music/title.ogg", "db": -17.5, "xfade": 2.5},
	"awakening": {"file": "res://assets/audio/music/awakening.ogg", "db": -16.0, "xfade": 2.5},
	"decay": {"file": "res://assets/audio/music/decay.ogg", "db": -15.5},
	## Çekirdek bahçesi (core_bloom_garden): decay temasının dönüşü.
	"decay_bloom": {"file": "res://assets/audio/music/decay.ogg", "db": -16.5, "xfade": 3.0},
	"library": {"file": "res://assets/audio/music/library.ogg", "db": -16.5},
	"experiment": {"file": "res://assets/audio/music/experiment.ogg", "db": -16.5, "xfade": 2.2},
	"mirrors": {"file": "res://assets/audio/music/mirrors.ogg", "db": -17.0},
	"core": {"file": "res://assets/audio/music/core.ogg", "db": -16.0, "xfade": 2.2},
	"finale": {"file": "res://assets/audio/music/finale.ogg", "db": -13.5, "xfade": 3.0},
	## Paralel katman: bölge parçasının üstüne biner (değiştirmez), bkz. COMBAT_* sabitleri.
	"combat_layer": {"file": "res://assets/audio/music/combat_layer.ogg", "db": -15.5},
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
	return float(TRACKS[track_id].get("db", -16.0)) if TRACKS.has(track_id) else -16.0


static func xfade_of(track_id: String) -> float:
	return float(TRACKS[track_id].get("xfade", XFADE_DEFAULT_SEC)) if TRACKS.has(track_id) else XFADE_DEFAULT_SEC


static func combat_duck_db(region: String) -> float:
	return COMBAT_DUCK_DB + float(COMBAT_EXTRA_DUCK.get(region, 0.0))
