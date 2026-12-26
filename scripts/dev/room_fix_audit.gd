extends SceneTree
## Oda görsel düzeltmeleri denetimi: lanet sisinin düzensiz ve opak kenarı, ekran boyu bant olmaması,
## çukurların kırık taş kenarı, sera dokusunun filtresi, büyük yazı ve tırnak biçimi.
## Çarpışma, ölüm alanı ve lanet hızı sahnedeki verilerle karşılaştırılır (görsel iş bunları değiştiremez).
## Çalıştır: TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/room_fix_audit.gd

const ROOMS := "res://scenes/rooms/"
const CLOUD := "res://scripts/world/curse_cloud.gd"
const FLOOR_Y := 288.0

var failures := 0
var checks := 0


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	call_deferred("_run")


func check(ok: bool, label: String, detail: Variant = "") -> void:
	checks += 1
	if not ok:
		failures += 1
	print("RF ", "PASS " if ok else "FAIL ", label, " ", detail)


func _run() -> void:
	await process_frame
	await _fog_look()
	await _fog_rules()
	await _rooms()
	_large_text()
	_quotes()
	_texts()
	print("RF DONE failures=%d checks=%d" % [failures, checks])
	quit(1 if failures > 0 else 0)


func _make_cloud(size: Vector2, at: Vector2) -> Area2D:
	var cloud: Area2D = load(CLOUD).new()
	cloud.name = "AuditCloud"
	cloud.set("size", size)
	cloud.position = at
	root.add_child(cloud)
	return cloud


## Sis öbeklerini tek resme basar; ölçüm ekrandaki silüet üzerinden yapılır.
func _fog_look() -> void:
	var size := Vector2(420, 150)
	var cloud := _make_cloud(size, Vector2(400, FLOOR_Y))
	await process_frame
	const PAD := 40
	var w := int(size.x) + PAD * 2
	var h := int(size.y) + PAD * 2
	var mask := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var clumps := 0
	var layers := {}
	var soft := 0
	var sheets := {}
	for s in cloud.find_children("*", "Sprite2D", true, false):
		var spr := s as Sprite2D
		clumps += 1
		layers[spr.z_index] = true
		if not sheets.has(spr.texture):
			sheets[spr.texture] = spr.texture.get_image()
		var part: Image = (sheets[spr.texture] as Image).get_region(Rect2i(spr.region_rect))
		if spr.flip_h:
			part.flip_x()
		for y in part.get_height():
			for x in part.get_width():
				var a := part.get_pixel(x, y).a
				if a > 0.0 and a < 1.0:
					soft += 1
		var at := (spr.position + spr.offset).round() + Vector2(size.x * 0.5 + PAD, size.y + PAD)
		mask.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(at))
	check(clumps >= 40 and clumps <= 160, "sis: durağan öbekler (kare başına çizim yok)", clumps)
	check(sheets.size() == 1, "sis: tek ortak doku", sheets.size())
	check(clumps > 0 and soft == 0, "sis: yarı saydam piksel yok", soft)
	check(layers.keys().any(func(z): return z < 0) and layers.keys().any(func(z): return z > 0), "sis: eşyaların arkasında ve önünde katman", layers.keys())
	var lefts := {}
	var rights := {}
	var tops := {}
	var min_x := w
	var max_x := -1
	var low := 0
	var high := 0
	var spill := 0
	for y in h:
		var a := -1
		var b := -1
		for x in w:
			if mask.get_pixel(x, y).a <= 0.0:
				continue
			if a < 0:
				a = x
			b = x
			if y >= PAD + int(size.y):
				spill += 1
			elif y >= PAD + int(size.y * 0.66):
				low += 1
			elif y < PAD + int(size.y * 0.33):
				high += 1
		if a >= 0:
			lefts[a] = true
			rights[b] = true
			min_x = mini(min_x, a)
			max_x = maxi(max_x, b)
	for x in range(PAD, w - PAD):
		for y in h:
			if mask.get_pixel(x, y).a > 0.0:
				tops[y] = true
				break
	check(lefts.size() >= 12 and rights.size() >= 12, "sis: yan kenarlar düzensiz (farklı sütun sayısı)", [lefts.size(), rights.size()])
	check(tops.size() >= 15, "sis: üst kenar düzensiz (farklı satır sayısı)", tops.size())
	check(low > high * 2 and high > 0, "sis: zeminde yoğun, yukarıda seyrek", [low, high])
	check(absi(min_x - PAD) <= 8 and absi(max_x - (w - PAD)) <= 8, "sis: görünen sınır tehlike sınırına en çok 8 birim uzak", [min_x - PAD, max_x - (w - PAD)])
	check(spill <= int(size.x) * 8, "sis: zemin çizgisinin altına yayılmıyor", spill)
	cloud.queue_free()
	await process_frame


## Oynanış: kutu, hız, ceset koridoru. Eski kodda da aynı sonucu verir.
func _fog_rules() -> void:
	var curse := root.get_node("CurseManager")
	var cloud := _make_cloud(Vector2(420, 150), Vector2(4000, FLOOR_Y))
	var shape: CollisionShape2D = cloud.find_children("*", "CollisionShape2D", true, false)[0]
	check((shape.shape as RectangleShape2D).size == Vector2(420, 150) and shape.position == Vector2(0, -75), "sis: çarpışma kutusu size ile aynı", (shape.shape as RectangleShape2D).size)
	check(cloud.collision_mask == 2 and cloud.is_in_group("curse_cloud"), "sis: maske ve grup")
	check(cloud.get("curse_per_second") == 50.0 and cloud.get("safe_radius") == 120.0, "sis: hız 50, koridor 120")
	var body := CharacterBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	body.add_to_group("player")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(16, 40)
	cs.shape = r
	cs.position = Vector2(0, -20)
	body.add_child(cs)
	root.add_child(body)
	cloud.set_physics_process(false)
	var corpse := Node2D.new()
	root.add_child(corpse)
	for row in [["dışarıda (kenardan 12)", 4000.0 + 210.0 + 20.0, 0.0, 0.0], ["kenarda", 4000.0 + 210.0, 0.0, 5.0], ["ortada", 4000.0, 0.0, 5.0],
			["cesede 120", 4000.0, 3880.0, 0.0], ["cesede 121", 4000.0, 3879.0, 5.0]]:
		corpse.remove_from_group("corpse")
		if float(row[2]) > 0.0:
			corpse.global_position = Vector2(row[2], FLOOR_Y)
			corpse.add_to_group("corpse")
		body.global_position = Vector2(row[1], FLOOR_Y)
		for i in 4:
			await physics_frame
		curse.reset_for_new_life()
		var before: float = curse.curse
		cloud._physics_process(0.1)
		var got: float = curse.curse - before
		check(is_equal_approx(got, row[3]), "sis: 0,1 sn lanet, %s" % row[0], got)
	curse.reset_for_new_life()
	for n in [corpse, body, cloud]:
		n.queue_free()
	await process_frame


func _rooms() -> void:
	var pits := 0
	var hidden := 0
	for file in DirAccess.get_files_at(ROOMS):
		file = file.trim_suffix(".remap")
		if not file.ends_with(".tscn"):
			continue
		var room: Node2D = load(ROOMS + file).instantiate()
		if not "floor_gaps" in room:
			room.free()
			continue
		root.add_child(room)
		await process_frame
		var id := file.get_basename()
		var width: float = room.get("room_width")
		_check_bands(room, id, width)
		pits += _check_pits(room, id, width)
		hidden += _check_hidden(room, id)
		if id == "decay_greenhouse":
			_check_greenhouse(room)
		room.queue_free()
		await process_frame
	check(pits >= 1, "çukurlu oda bulundu", pits)
	check(hidden >= 1, "görünmez basamak bulundu", hidden)


## Oda genişliğinin %90'ını kaplayan yarı saydam yatay bant ya da çizgi olmamalı.
func _check_bands(room: Node, id: String, width: float) -> void:
	var bad: Array = []
	for n in room.get_children():
		var pts := PackedVector2Array()
		var tint := Color.WHITE
		if n is Polygon2D:
			pts = n.polygon
			tint = n.color
		elif n is Line2D:
			pts = n.points
			tint = n.default_color
		if pts.is_empty() or tint.a >= 1.0:
			continue
		var lo := INF
		var hi := -INF
		for p in pts:
			lo = minf(lo, p.x)
			hi = maxf(hi, p.x)
		if hi - lo >= width * 0.9:
			bad.append("%s a=%.2f" % [n.name, tint.a])
	check(bad.is_empty(), "%s: ekran boyu saydam bant yok" % id, bad)


func _check_pits(room: Node2D, id: String, width: float) -> int:
	var gaps: PackedVector2Array = room.get("floor_gaps")
	var solid := 0.0
	for n in room.get_children():
		if n is StaticBody2D and String(n.name).begins_with("Floor"):
			solid += ((n.get_child(0) as CollisionShape2D).shape as RectangleShape2D).size.x
	var open := 0.0
	for g in gaps:
		open += g.y - g.x
		var key := int(g.x)
		var pit := room.get_node_or_null("Pit%d" % key) as Area2D
		var ok := pit != null and pit.position == Vector2((g.x + g.y) * 0.5, 420) and pit.collision_mask == 2 and pit.is_in_group("pit")
		ok = ok and ((pit.get_child(0) as CollisionShape2D).shape as RectangleShape2D).size == Vector2(g.y - g.x + 28.0, 160)
		check(ok, "%s: çukur %d ölüm alanı aynı" % [id, key])
		if room.has_node("RoomArchitecture"):
			continue
		var art := room.get_node_or_null("PitArt%d" % key)
		var edges := art != null and art.has_node("EdgeL") and art.has_node("EdgeR") and art.has_node("StubL0") and art.has_node("StubR0")
		check(edges, "%s: çukur %d kırık taş kenarı" % [id, key])
		var tones: Array = []
		if art != null:
			for t in 3:
				var face := art.get_node_or_null("FaceL%d" % t) as Polygon2D
				if face != null and art.has_node("FaceR%d" % t):
					tones.append(face.color.get_luminance())
		check(tones.size() == 3 and tones[0] < tones[1] and tones[1] < tones[2], "%s: çukur %d içeri koyulaşan yüz" % [id, key], tones)
		if art != null:
			check(art.find_children("*", "CollisionObject2D", true, false).is_empty(), "%s: çukur %d çiziminde çarpışma yok" % [id, key])
	if not gaps.is_empty():
		check(is_equal_approx(solid, width - open + 40.0), "%s: zemin çarpışma genişliği aynı" % id, solid)
	return gaps.size()


func _check_hidden(room: Node2D, id: String) -> int:
	var steps: PackedVector3Array = room.get("invisible_platforms")
	var lies: PackedVector3Array = room.get("false_reflections")
	for i in steps.size():
		var p := steps[i]
		var body := room.get_node_or_null("Hidden%d" % i) as StaticBody2D
		var ok := body != null and body.position == Vector2(p.x + p.z * 0.5, p.y + 6) and body.collision_layer == 1
		if ok:
			var cs := body.get_child(0) as CollisionShape2D
			ok = cs.one_way_collision and (cs.shape as RectangleShape2D).size == Vector2(p.z, 12)
		check(ok, "%s: gizli basamak %d çarpışması aynı" % [id, i])
	if steps.size() + lies.size() > 0:
		var bodies := room.get_children().filter(func(n): return n is StaticBody2D and String(n.name).begins_with("Hidden"))
		check(bodies.size() == steps.size(), "%s: yalan basamaklar basılmıyor" % id, bodies.size())
		var marks: Array = []
		for pair in [["MirrorGlass", steps], ["LieGlass", lies]]:
			for i in pair[1].size():
				var glass := room.get_node_or_null("%s%d" % [pair[0], i]) as Node2D
				if glass == null or glass.position.x != pair[1][i].x or glass.get_child_count() == 0:
					marks.append("%s%d" % [pair[0], i])
		check(marks.is_empty(), "%s: her yansımanın yeri kırık camla işaretli (doğru ve yalan aynı)" % id, marks)
	return steps.size()


func _check_greenhouse(room: Node) -> void:
	var arch := room.get_node("RoomArchitecture") as Sprite2D
	check(arch.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "sera: doku filtresi nearest", arch.texture_filter)
	var missing: Array = []
	for n in ["EdgeWallWest", "EdgeSlabEast", "EdgeCapitalEast", "EdgeBaseEast", "EdgeBaseGate"]:
		var s := arch.get_node_or_null(n) as Sprite2D
		if s == null or s.texture_filter != CanvasItem.TEXTURE_FILTER_NEAREST or s.scale != Vector2.ONE:
			missing.append(n)
	check(missing.is_empty(), "sera: kesik sütun kenarları kapalı", missing)


## Ayar açıkken değişen yazı boyu: temel boy korunur, kapanınca geri döner.
func _large_text() -> void:
	var theme := root.get_node("UiTheme")
	if not theme.has_method("track"):
		check(false, "büyük yazı: açık etiketler ayarı izliyor", "UiTheme.track yok")
		return
	var settings := load("res://scripts/autoload/game_settings.gd")
	var was: bool = settings.font_large
	var label := Label.new()
	root.add_child(label)
	settings.font_large = false
	theme.track(label, 16)
	settings.font_large = true
	theme.rescale(root)
	var big := label.get_theme_font_size("font_size")
	settings.font_large = false
	theme.rescale(root)
	var normal := label.get_theme_font_size("font_size")
	settings.font_large = was
	theme.rescale(root)
	check(big == 20 and normal == 16, "büyük yazı: açık etiketler ayarı izliyor", [normal, big])
	label.queue_free()


func _quotes() -> void:
	var bad: Array = []
	for dir in ["res://scenes/rooms/", "res://scripts/world/", "res://scripts/ui/", "res://scripts/story/", "res://scripts/autoload/"]:
		for file in DirAccess.get_files_at(dir):
			if file.get_extension() in ["gd", "tscn"]:
				var text := FileAccess.get_file_as_string(dir + file)
				if text.contains("“") or text.contains("”"):
					bad.append(file)
	check(bad.is_empty(), "metin: tek tırnak biçimi « »", bad)


func _texts() -> void:
	var mirrors_1927 := FileAccess.get_file_as_string("res://scenes/rooms/mirrors_1927.tscn")
	check(mirrors_1927.contains("o silüetin") and not mirrors_1927.contains("o siluetin"), "metin: mirrors_1927 silüet yazımı")
	var reset_bad: Array = []
	for p in ["res://scripts/world/reset_lever.gd", "res://scripts/world/interact_glow.gd", "res://scripts/ui/hud_controller.gd"]:
		if FileAccess.get_file_as_string(p).contains("Taşı Sıfırla"):
			reset_bad.append(p)
	check(reset_bad.is_empty(), "metin: Taşı Sıfırla kalmadı", reset_bad)
	var ws := FileAccess.get_file_as_string("res://scripts/world/weight_stone.gd")
	check(ws.contains("Ağırlık Taşı") and not ws.contains("Kefaret Taşı"), "metin: ağırlık taşı tek ad")
	var ea := FileAccess.get_file_as_string("res://scripts/world/echo_altar.gd")
	check(not ea.contains("Yansıma Kolu"), "metin: Yankı Kolu tutarlı")
	var obj := FileAccess.get_file_as_string("res://scripts/story/campaign_objectives.gd")
	check(obj.contains("raftaki kaydı al") and not obj.contains("raftaki raporu al"), "metin: karantina hedefi kaydı al")
