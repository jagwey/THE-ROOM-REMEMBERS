extends "res://scripts/world/sequence_shrine.gd"
## Kırık Anı: Shilda'nın insan hayatından 3 kırık parça. Önce üçü de okunur (her dokunuş
## parçayı gösterir); sonra parçalar tarih ve neden-sonuç sırasına göre dokunulur.
## Yanlış sıra cezasızdır, zinciri sıfırlar. Çözüm: kalıcı bayrak + günlük kaydı + Shilda satırı.
## İsteğe bağlıdır; hiçbir kapıyı kilitlemez.

const LorePointScript := preload("res://scripts/world/lore_point.gd")
const TOTAL := 5

## Kronolojik sıra (S.'nin Odası duvarı bu sırayı kullanır).
const CHRONO: Array = ["uyanis", "decay", "kutuphane", "deney", "aynalar"]

const DATA := {
	"uyanis": {
		"title": "Kırık Anı: İlk Gün",
		"year": "Ekim 1921",
		"frags": {
			"a": "Ekim 1921. Kapıdaki görevli bir adı deftere yazdı.",
			"b": "Aynı akşam bana bir anahtar ve boş bir defter verdiler.",
			"c": "Ertesi sabah ilk sayfaya yazdım: bugün çalışmaya başladım.",
		},
		"post_frags": {
			"a": "Ekim 1921. Kapıdaki görevli adımı deftere yazdı: S., yardımcı.",
		},
		"order": ["a", "b", "c"],
		"body": "Ekim 1921. Görevli bir adı deftere yazdı: kayıt, anahtar, boş defter.",
		"post_body": "Ekim 1921. Araştırma Yardımcısı S. göreve başladı: kayıt, anahtar, boş defter.",
		"line": "Bu kaydı biliyorum. Ama sırası değil.",
	},
	"decay": {
		"title": "Kırık Anı: Sera",
		"year": "Mart 1923",
		"frags": {
			"a": "Mart 1923. Serada ilk fide öldü; kimse nedenini bulamadı.",
			"b": "Nisan 1923. Toprağa baktım: kökler suyu çekmiyor, çürüyordu.",
			"c": "Mayıs 1923. Müdür serayı kapattı, notlarımı bana bıraktı.",
		},
		"order": ["a", "b", "c"],
		"body": "1923 baharı. Seradaki çürüme S.'nin notlarında başladı; sera kapatıldı.",
		"line": "Seranın kokusu hâlâ burada. Çürümeyi o zaman da durduramadım.",
	},
	"kutuphane": {
		"title": "Kırık Anı: Yasak Raf",
		"year": "Eylül 1924",
		"frags": {
			"a": "Eylül 1924. Yasak rafın anahtarı bende kaldı.",
			"b": "Şubat 1925. Rafta bir deney kaydı buldum; sayfaları eksikti.",
			"c": "Haziran 1925. Eksik sayfalar saat odasında, duvarın ardındaydı.",
		},
		"order": ["a", "b", "c"],
		"body": "1924-1925. S. yasak rafın anahtarını aldı; eksik deney sayfalarını saat odasında buldu.",
		"line": "O raf kilitliydi. Anahtar bende kalmıştı; şimdi hatırlıyorum.",
	},
	"deney": {
		"title": "Kırık Anı: Yanlış Sayı",
		"year": "Ocak 1926",
		"frags": {
			"a": "Ocak 1926. Gözlem odasında defter tutmakla görevlendirildim.",
			"b": "Ağustos 1926. Verileri geçirirken bir sayının yanlış olduğunu gördüm.",
			"c": "Aralık 1926. Sayıyı müdüre gösterdim; susturdu, odayı kilitledi.",
		},
		"order": ["a", "b", "c"],
		"body": "1926. S. gözlem kayıtlarında yanlış bir sayı buldu; müdür bunu kilit altına aldı.",
		"line": "Sayının yanlış olduğunu biliyordum. Susmayı o odada öğrendim.",
	},
	"aynalar": {
		"title": "Kırık Anı: Geç Yansıma",
		"year": "Mart 1927",
		"frags": {
			"a": "Mart 1927. Aynalı galeriye çağırdılar; kendimi iki kez gördüm.",
			"b": "Mayıs 1927. Yansımam benden bir adım geç hareket etti.",
			"c": "Haziran 1927. Son kayda tarihi yazamadım; ellerim titriyordu.",
		},
		"order": ["a", "b", "c"],
		"body": "1927. Galerideki yansıma S.'den geç kaldı; son kayıt tarihsiz kaldı.",
		"line": "Aynada geç kalan bendim. Sen düzgün yürü, Noroi.",
	},
}

@export var post_past_lines: PackedStringArray = PackedStringArray()
@export var memory_id: String = "uyanis"
@export var single_page: bool = false

var _read: Dictionary = {}


static func flags() -> Dictionary:
	var d: Variant = GameState.player_progress_knowledge.get("memories", {})
	return d if d is Dictionary else {}


static func count() -> int:
	var n := 0
	for k in flags():
		if bool(flags()[k]):
			n += 1
	return mini(n, TOTAL)


static func has_memory(id: String) -> bool:
	return bool(flags().get(id, false))


func _ready() -> void:
	var d: Dictionary = DATA.get(memory_id, {})
	puzzle_id = StringName("memory_" + memory_id)
	var ord := PackedStringArray()
	for s in d.get("order", []):
		ord.append(String(s))
	order = ord
	fail_line = "Sıra tutmadı. Tarihlere ve olayların sırasına bak."
	penalize_wrong = false
	super._ready()


func sync_from_state() -> void:
	if SaveManager.applying_save:
		_read.clear()
	if has_memory(memory_id) and not PuzzleManager.is_solved(puzzle_id):
		PuzzleManager.mark_solved(puzzle_id)
	super.sync_from_state()
	if PuzzleManager.is_solved(puzzle_id):
		for k in DATA.get(memory_id, {}).get("frags", {}):
			_read[k] = true


func read_count() -> int:
	return _read.size()


func _is_single_page_mode() -> bool:
	if single_page:
		return true
	var step_count := 0
	for c in get_children():
		if "step_id" in c:
			step_count += 1
	return step_count == 1


func _diary_body_for(d: Dictionary) -> String:
	var raw_body := String(d.get("body", ""))
	if GameState.has_story_flag(&"shilda_past_discovered") and d.has("post_body"):
		raw_body = String(d["post_body"])
	return DialogueData.format_text(raw_body)


## Okunan parça tarih/kısa etiketini gösterir; okunmamış parça "oku" olarak ayrılır.
func step_label(step_id: String, fallback: String) -> String:
	var d: Dictionary = DATA.get(memory_id, {})
	if _is_single_page_mode():
		var year := String(d.get("year", ""))
		return "S.'nin Günlüğü · %s" % year if year != "" else "S.'nin Günlüğü"
	if not _read.has(step_id):
		return "%s · oku" % fallback
	var frags: Dictionary = d.get("frags", {})
	var txt := DialogueData.format_text(String(frags.get(step_id, "")))
	var dot := txt.find(".")
	if dot > 0 and dot <= 24:
		return "Anı · %s" % txt.substr(0, dot)
	return "%s · okundu" % fallback


func press(step_id: String, source: Node = null) -> void:
	var d: Dictionary = DATA.get(memory_id, {})
	var frags: Dictionary = d.get("frags", {})
	if _is_single_page_mode():
		if d.is_empty():
			return
		var page_body := _diary_body_for(d)
		if PuzzleManager.is_solved(puzzle_id):
			if GameState.has_method("mark_s_diary_read"):
				GameState.call("mark_s_diary_read", memory_id)
			if not DialogueManager.is_open and page_body != "":
				DialogueManager.say("S.'nin Günlüğü", page_body)
			return
		for k in frags:
			_read[k] = true
		if page_body != "":
			DialogueManager.say("S.'nin Günlüğü", page_body)
		_progress = order.size()
		PuzzleManager.mark_solved(puzzle_id)
		for extra in also_solve:
			PuzzleManager.mark_solved(StringName(extra))
		_set_all_lit(true)
		_burst(source)
		_spawn_bridge()
		_add_evidence()
		return
	if not frags.has(step_id):
		return
	var raw_frag := String(frags[step_id])
	if GameState.has_story_flag(&"shilda_past_discovered"):
		var pfrags: Dictionary = d.get("post_frags", {})
		if pfrags.has(step_id):
			raw_frag = String(pfrags[step_id])
	var fragment := DialogueData.format_text(raw_frag)
	if PuzzleManager.is_solved(puzzle_id):
		if not DialogueManager.is_open:
			DialogueManager.say("Kayıt", fragment)
		return
	if _read.size() < frags.size():
		var first := not _read.has(step_id)
		_read[step_id] = true
		DialogueManager.say("Kayıt", fragment)
		if first and _read.size() >= frags.size():
			DialogueManager.say("Noroi", "Üç parça da okundu. Şimdi doğru sırayla dokunmalıyım.")
		return
	if not DialogueManager.is_open:
		DialogueManager.say("Kayıt", fragment)
	super.press(step_id, source)


func _repeat_clue() -> void:
	pass


func _add_evidence() -> void:
	var d: Dictionary = DATA.get(memory_id, {})
	if d.is_empty():
		return
	var first := not has_memory(memory_id)
	var mem: Dictionary = flags().duplicate()
	mem[memory_id] = true
	GameState.player_progress_knowledge["memories"] = mem
	if GameState.has_method("mark_s_diary_read"):
		GameState.call("mark_s_diary_read", memory_id)
	evidence_id = "memory_" + memory_id
	evidence_title = DialogueData.format_text(String(d["title"]))
	evidence_body = _diary_body_for(d)
	super._add_evidence()
	if first:
		var keeper := GameState.keeper_speaker_name()
		if not post_past_lines.is_empty() and GameState.has_story_flag(&"shilda_past_discovered"):
			for line in post_past_lines:
				LorePointScript.say_inline(line, keeper)
		else:
			DialogueManager.say(keeper, DialogueData.format_text(String(d["line"])))
		var diary_cnt := int(GameState.call("get_s_diary_count")) if GameState.has_method("get_s_diary_count") else count()
		DialogueManager.say("Kayıt", "S.'nin Günlüğü %d/%d." % [diary_cnt, TOTAL])
