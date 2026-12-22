extends SceneTree
## Diyalog lint: JSON / tscn / gd içindeki oyuncuya görünen metinleri üslup kurallarına göre tarar.
## Çıktı: "LINT PASS <kural>" / "LINT FAIL <kural> <dosya>:<satır> <metin>". Çıkış kodu = FAIL yoksa 0.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . -s res://scripts/dev/dialogue_lint_audit.gd

const MAX_DIALOGUE := 90
const MAX_HINT := 70
const MIRROR_PIXEL_SOURCE := "res://scripts/world/mirror_dwellers.gd"

const RULES := [
	"three_dots", "banned_word", "english_residue", "json_shilda_speaker",
	"line_length", "hint_length", "speaker_format", "unknown_placeholder",
	"fourth_wall", "deaths_placeholder",
]

## Yeni konuşmacı eklemek bu listeye eklemeyi gerektirir.
const KNOWN_SPEAKERS := ["Noroi", "Shilda", "@shilda", "???", "Ses", "X", "Arşivci", "Yansıma", "Yankı", "Kayıt"]

## "<dosya>:<kural>" -> gerekçe. Gerekçesiz muafiyet yok.
const ALLOW := {
	"scripts/autoload/death_manager.gd:unknown_placeholder": "GLSL shader kaynağı; {} kod bloğu, oyuncu metni değil.",
	"scripts/ui/cinematic_overlay.gd:three_dots": "W3A-Fix sinematik dalgasının sahipliğinde (W3B dokunamaz); altyazılar '...' -> '…' olunca muafiyet kaldırılmalı.",
}

const TURKISH_LETTERS := "çğıöşüÇĞİÖŞÜ"
const BANNED_ROOTS := ["hatıra", "bellek"]
const ENGLISH_RESIDUE := ["DOMAIN", "END OF PART", "PART I", "İz: "]

## tscn: oyuncu metni taşıyan özellikler (ad kuralı). Kaynak yolu/StringName/düğüm yolu değerleri elenir.
const TEXT_PROP_SUFFIXES := ["_line", "_lines", "_text", "_title", "_body", "_hint", "_message", "_msg"]
const TEXT_PROP_NAMES := ["text", "title", "lines", "dialogue_sets"]
## Konuşmacı|metin biçimi zorunlu olanlar.
const TSCN_SPEAKER_PROPS := ["lines", "pre_death_lines", "post_past_lines", "post_complete_lines", "locked_lines", "untrusted_lines", "repeat_line", "dialogue_sets"]

var failures := 0
var fail_by_rule := {}
var allowed_used := {}
var _json_uses_deaths := false
var _rhythm_re: RegEx
var _fw_re: RegEx


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	call_deferred("_run")


func _run() -> void:
	_rhythm_re = RegEx.new()
	_rhythm_re.compile("^[^.?!…]{1,30}[.!?] [^.?!…]{1,30}[.!?]$")
	_fw_re = RegEx.new()
	_fw_re.compile("(?i)(?:\\([^)]*\\)|[+-]?%\\d|\\b\\d+\\s*saniye\\b|\\btuş|\\bcheckpoint\\b|\\bkaydedildi\\b|\\bseviye\\b|\\bekran\\b|bas\\s+tuş)")
	for r in RULES:
		fail_by_rule[r] = 0
	if OS.get_cmdline_user_args().has("pixel_grid_self_test"):
		_test_pixel_grid_lint()
		return
	for path in _walk("res://data/dialogue", ".json"):
		_scan_json(path)
	for path in _walk("res://scenes", ".tscn"):
		_scan_tscn(path)
	for path in _walk("res://scripts", ".gd"):
		if path.begins_with("res://scripts/dev/"):
			continue
		_scan_gd(path)
	_check_deaths_placeholder()
	for key in ALLOW.keys():
		print("LINT ALLOW ", key, " used=", allowed_used.has(key), " | ", ALLOW[key])
	for r in RULES:
		if int(fail_by_rule[r]) == 0:
			print("LINT PASS ", r)
	print("LINT done failures=", failures, " ", fail_by_rule)
	quit(1 if failures > 0 else 0)


# --- raporlama -------------------------------------------------------------

func _fail(rule: String, path: String, line: int, text: String) -> void:
	var key := "%s:%s" % [path.trim_prefix("res://"), rule]
	if ALLOW.has(key):
		allowed_used[key] = true
		return
	failures += 1
	fail_by_rule[rule] = int(fail_by_rule[rule]) + 1
	print("LINT FAIL ", rule, " ", path.trim_prefix("res://"), ":", line, " ", text)


func _walk(dir_path: String, ext: String) -> Array:
	var out: Array = []
	var d := DirAccess.open(dir_path)
	if d == null:
		return out
	var files: PackedStringArray = d.get_files()
	files.sort()
	for f in files:
		if String(f).ends_with(ext):
			out.append(dir_path.path_join(f))
	var dirs: PackedStringArray = d.get_directories()
	dirs.sort()
	for sub in dirs:
		out.append_array(_walk(dir_path.path_join(sub), ext))
	return out


# --- metin kuralları -------------------------------------------------------

func _has_turkish_letter(s: String) -> bool:
	for i in s.length():
		if TURKISH_LETTERS.contains(s[i]):
			return true
	return false


## Oyuncuya görünen metin gibi mi? (kimlik/yol benzeri literal'leri eler)
func _is_identifier_like(s: String) -> bool:
	var rx := RegEx.new()
	rx.compile("^[a-z0-9_\\-./:@%]+$")
	return rx.search(s) != null


## Tek kelimelik büyük harfle başlayan literal ("Ellerim...") metin sayılır.
func _is_capitalized_word(s: String) -> bool:
	var rx := RegEx.new()
	rx.compile("^[A-ZÇĞİÖŞÜ][a-zçğıöşüA-Z.…?!]*")
	return rx.search(s) != null


## Her literal için: üç nokta + yasak kök.
func _check_basic(path: String, line: int, text: String) -> void:
	if text.contains("..."):
		_fail("three_dots", path, line, text)
	var low := text.to_lower()
	for root_word in BANNED_ROOTS:
		if low.contains(root_word):
			_fail("banned_word", path, line, text)
			break


## Metin gibi görünen literal için: temel kurallar + İngilizce kalıntı + yer tutucu.
func _check_style(path: String, line: int, text: String) -> void:
	_check_basic(path, line, text)
	for residue in ENGLISH_RESIDUE:
		if text.contains(residue):
			_fail("english_residue", path, line, text)
			break
	var rx := RegEx.new()
	rx.compile("\\{[^}]*\\}")
	for m in rx.search_all(text):
		if m.get_string() != "{deaths}":
			_fail("unknown_placeholder", path, line, text)
			break


## Diyalog satırı: ';;' parçası başına, konuşmacı öneksiz uzunluk.
func _check_dialogue_length(path: String, line: int, text: String, with_speaker: bool) -> void:
	for part in text.split(";;"):
		var body := String(part)
		if with_speaker:
			var idx := body.find("|")
			if idx >= 0:
				body = body.substr(idx + 1)
		if body.length() > MAX_DIALOGUE:
			_fail("line_length", path, line, "(%d) %s" % [body.length(), body])


func _check_speaker_format(path: String, line: int, text: String) -> void:
	for part in text.split(";;"):
		var p := String(part)
		var idx := p.find("|")
		if idx <= 0 or idx == p.length() - 1:
			_fail("speaker_format", path, line, p)
			continue
		var speaker := p.substr(0, idx)
		if not KNOWN_SPEAKERS.has(speaker):
			_fail("speaker_format", path, line, "bilinmeyen konuşmacı '%s' | %s" % [speaker, p])


func _check_hint(path: String, line: int, text: String) -> void:
	if text.length() > MAX_HINT:
		_fail("hint_length", path, line, "(%d) %s" % [text.length(), text])


func _check_fourth_wall(path: String, line: int, text: String) -> void:
	if _fw_re.search(text) != null:
		_fail("fourth_wall", path, line, text)


func _check_deaths_placeholder() -> void:
	if not _json_uses_deaths:
		return
	var dd_path := "res://scripts/autoload/dialogue_data.gd"
	var dd_src := FileAccess.get_file_as_string(dd_path)
	if not (dd_src.contains("{deaths}") and dd_src.contains(".replace(")):
		_fail("deaths_placeholder", dd_path, 1, "JSON {deaths} kullanıyor ama dialogue_data.gd değiştirme desteği yok")


# --- literal ayrıştırma ----------------------------------------------------

## Satırdaki çift tırnaklı literal'leri çözülmüş haliyle döndürür; tırnak dışı '#' yorumu keser.
## Her eleman: {"s": metin, "start": literal başlangıç indeksi, "end": bitiş indeksi (kapanış tırnağı)}.
func _literals(src: String, stop_at_hash: bool) -> Array:
	var out: Array = []
	var i := 0
	var n := src.length()
	while i < n:
		var c := src[i]
		if c == "#" and stop_at_hash:
			break
		if c == "\"" or c == "'":
			var quote := c
			var start := i
			var buf := ""
			i += 1
			while i < n and src[i] != quote:
				if src[i] == "\\" and i + 1 < n:
					i += 1
					var e := src[i]
					if e == "n":
						buf += "\n"
					elif e == "t":
						buf += "\t"
					else:
						buf += e
				else:
					buf += src[i]
				i += 1
			out.append({"s": buf, "start": start, "end": i})
		i += 1
	return out


func _line_of(text: String, needle: String) -> int:
	var idx := text.find(needle)
	if idx < 0:
		return 0
	return text.substr(0, idx).count("\n") + 1


# --- JSON ------------------------------------------------------------------

func _scan_json(path: String) -> void:
	var raw := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var sets: Variant = (parsed as Dictionary).get("sets", {})
	if typeof(sets) != TYPE_DICTIONARY:
		return
	for set_id in (sets as Dictionary).keys():
		var sh_total := 0
		var sh_short := 0
		for entry in (sets as Dictionary)[set_id]:
			if typeof(entry) != TYPE_DICTIONARY:
				continue
			if (entry as Dictionary).has("variants"):
				var slot_is_sh := false
				var slot_hits := false
				for variant in (entry as Dictionary)["variants"]:
					_scan_json_entry(path, raw, variant)
					if typeof(variant) == TYPE_DICTIONARY and String((variant as Dictionary).get("s", "")) in ["@shilda", "Shilda"]:
						slot_is_sh = true
						if _rhythm_re.search(String((variant as Dictionary).get("t", ""))) != null:
							slot_hits = true
				if slot_is_sh:
					sh_total += 1
					if slot_hits:
						sh_short += 1
			else:
				_scan_json_entry(path, raw, entry)
				if String((entry as Dictionary).get("s", "")) in ["@shilda", "Shilda"]:
					sh_total += 1
					if _rhythm_re.search(String((entry as Dictionary).get("t", ""))) != null:
						sh_short += 1
		if sh_total > 0 and float(sh_short) / float(sh_total) > 0.35:
			print("LINT WARN shilda_rhythm ", path.trim_prefix("res://"), "/", set_id, " ", sh_short, "/", sh_total)


func _scan_json_entry(path: String, raw: String, entry: Variant) -> void:
	if typeof(entry) != TYPE_DICTIONARY:
		return
	var text := String((entry as Dictionary).get("t", ""))
	var line := _line_of(raw, "\"t\": \"%s" % text.substr(0, 24))
	if text.contains("{deaths}"):
		_json_uses_deaths = true
	if String((entry as Dictionary).get("s", "")) == "Shilda":
		_fail("json_shilda_speaker", path, line, text)
	_check_style(path, line, text)
	_check_dialogue_length(path, line, text, false)
	if String((entry as Dictionary).get("s", "")) != "":
		_check_fourth_wall(path, line, text)


# --- tscn ------------------------------------------------------------------

func _is_text_prop(prop: String) -> bool:
	if TEXT_PROP_NAMES.has(prop):
		return true
	for suf in TEXT_PROP_SUFFIXES:
		if prop.ends_with(suf):
			return true
	return false


func _scan_tscn(path: String) -> void:
	var rx := RegEx.new()
	rx.compile("^([A-Za-z0-9_]+) = (.*)$")
	var lines := FileAccess.get_file_as_string(path).replace("\r", "").split("\n")
	for ln in lines.size():
		var m := rx.search(String(lines[ln]))
		if m == null:
			continue
		var prop := m.get_string(1)
		var value := m.get_string(2)
		var lineno := ln + 1
		if prop == "doors":
			var lits := _literals(value, false)
			for k in range(lits.size() - 1):
				if String(lits[k]["s"]) == "msg":
					var msg := String(lits[k + 1]["s"])
					_check_style(path, lineno, msg)
					_check_dialogue_length(path, lineno, msg, false)
					_check_hint(path, lineno, msg)
			continue
		if not _is_text_prop(prop):
			continue
		if value.begins_with("&\"") or value.begins_with("^\"") or value.begins_with("NodePath(") or value.begins_with("ExtResource") or value.begins_with("SubResource"):
			continue
		var has_speaker := TSCN_SPEAKER_PROPS.has(prop)
		var is_length: bool = prop.ends_with("_line") or prop.ends_with("_lines") or prop.ends_with("_text") or prop.ends_with("_message") or prop == "lines" or prop == "dialogue_sets"
		for lit in _literals(value, false):
			var s := String(lit["s"])
			if s.is_empty() or s.begins_with("res://") or s.begins_with("uid://"):
				continue
			if _is_identifier_like(s) and not has_speaker:
				_check_basic(path, lineno, s)
				continue
			_check_style(path, lineno, s)
			if is_length:
				_check_dialogue_length(path, lineno, s, has_speaker)
			if prop.ends_with("_hint"):
				_check_hint(path, lineno, s)
			if has_speaker:
				_check_speaker_format(path, lineno, s)
				for part in s.split(";;"):
					var idx := String(part).find("|")
					var body := String(part).substr(idx + 1) if idx >= 0 else String(part)
					_check_fourth_wall(path, lineno, body)


# --- gd --------------------------------------------------------------------

func _scan_gd(path: String) -> void:
	_scan_gd_source(path, FileAccess.get_file_as_string(path))


func _scan_gd_source(path: String, source: String) -> void:
	var is_hint_file := path == "res://scripts/story/campaign_objectives.gd"
	var lines := source.split("\n")
	var call_rx := RegEx.new()
	call_rx.compile("DialogueManager\\.(say|whisper|say_with)\\(")
	var pair_rx := RegEx.new()
	pair_rx.compile("\\[\\s*(?:\"([A-ZÇĞİÖŞÜ?@][A-Za-zçğıöşüÇĞİÖŞÜ?@]{0,14})\"|[A-Z_]+)\\s*,\\s*\"((?:[^\"\\\\]|\\\\.)*)\"\\s*\\]")
	var in_pixel_rows := false
	var pixel_row := RegEx.create_from_string("^[._kdmglse]{34}$") if path == MIRROR_PIXEL_SOURCE else null
	for ln in lines.size():
		var src := String(lines[ln])
		if path == MIRROR_PIXEL_SOURCE:
			if src == "const ROWS := {":
				in_pixel_rows = true
			elif src == "}":
				in_pixel_rows = false
		if src.strip_edges().begins_with("#"):
			continue
		var lineno := ln + 1
		for lit in _literals(src, true):
			var s := String(lit["s"])
			if s.is_empty():
				continue
			if in_pixel_rows and pixel_row.search(s) != null:
				continue
			var texty := _has_turkish_letter(s) or s.contains(" ") or _is_capitalized_word(s)
			if texty or ENGLISH_RESIDUE.any(func(r): return s.contains(r)):
				_check_style(path, lineno, s)
				if is_hint_file:
					_check_hint(path, lineno, s)
			else:
				_check_basic(path, lineno, s)
		var cm := call_rx.search(src)
		if cm != null:
			var rest := src.substr(cm.get_end())
			if rest.contains(")"):
				var arg_pair := _call_speaker_and_text(rest)
				var arg_speaker := String(arg_pair[0])
				var arg_text := String(arg_pair[1])
				if arg_text != "":
					_check_dialogue_length(path, lineno, arg_text, false)
					if arg_speaker != "\"\"":
						_check_fourth_wall(path, lineno, arg_text)
			elif ln + 1 < lines.size():
				# Çok satırlı çağrı: sonraki satırdaki literal'ler (en iyi çaba).
				for lit2 in _literals(String(lines[ln + 1]), true):
					_check_dialogue_length(path, lineno + 1, String(lit2["s"]), false)
		# Dizi çifti diyalog: ["Konuşmacı", "metin"]
		for pm in pair_rx.search_all(src):
			var speaker: String = pm.get_string(1)
			var body := _unescape(pm.get_string(2))
			if speaker != "" and not (body.contains(" ") or _has_turkish_letter(body)):
				continue
			if speaker != "":
				if speaker != "" and not KNOWN_SPEAKERS.has(speaker):
					_fail("speaker_format", path, lineno, "bilinmeyen konuşmacı '%s' | %s" % [speaker, body])
				_check_fourth_wall(path, lineno, body)
			_check_dialogue_length(path, lineno, body, false)


func _test_pixel_grid_lint() -> void:
	_scan_gd_source(MIRROR_PIXEL_SOURCE, """const ROWS := {
	&"subject": [
		"..........kmmdk..kmmdk............",
	],
}
DialogueManager.say("Noroi", "Bu iz...")
""")
	var ok: bool = failures == 1 and fail_by_rule["three_dots"] == 1
	print("LINT PIXEL TEST ", "PASS" if ok else "FAIL", " pixel row ignored, dialogue flagged once")
	quit(0 if ok else 1)


func _unescape(t: String) -> String:
	return t.replace("\\\"", "\"").replace("\\n", "\n")


## say(speaker, "metin") çağrısının [speaker_expr, text_literal] çiftini döndürür.
func _call_speaker_and_text(rest: String) -> Array:
	var depth := 0
	var in_str := false
	var args: Array = []
	var cur := ""
	var i := 0
	while i < rest.length():
		var c := rest[i]
		if in_str:
			cur += c
			if c == "\\" and i + 1 < rest.length():
				i += 1
				cur += rest[i]
			elif c == "\"":
				in_str = false
		else:
			if c == "\"":
				in_str = true
				cur += c
			elif c == "(" or c == "[" or c == "{":
				depth += 1
				cur += c
			elif c == ")" or c == "]" or c == "}":
				if depth == 0:
					args.append(cur)
					cur = ""
					break
				depth -= 1
				cur += c
			elif c == "," and depth == 0:
				args.append(cur)
				cur = ""
			else:
				cur += c
		i += 1
	if cur != "":
		args.append(cur)
	if args.size() < 2:
		return ["", ""]
	var first := String(args[0]).strip_edges()
	var second := String(args[1]).strip_edges()
	if not second.begins_with("\""):
		return [first, ""]
	var lits := _literals(second, false)
	if lits.is_empty():
		return [first, ""]
	return [first, String(lits[0]["s"])]
