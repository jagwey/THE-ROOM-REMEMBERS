extends SceneTree
## Resimli ara sahne oynatıcısı: hiçbir şey kendiliğinden ilerlemez, dokunuş önce tamamlar sonra geçer, Geç ve geri
## bütün sahneyi atlar, kesinti bayrak yazmaz, eksik resim sahneyi bozmaz, her sahnenin resmi ve yazısı vardır.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/cinematic_shots_audit.gd
const Overlay := preload("res://scripts/ui/cinematic_overlay.gd")
const Shots := preload("res://scripts/ui/cinematic_shots.gd")
const LONG_WAIT_SEC := 600.0
const STEP := 0.1
const MAX_LINE := 90

var failures := 0
var passes := 0
var gate: Node
var gs: Node


func _initialize() -> void:
	OS.set_environment("TORIMON_FRESH", "1")
	OS.set_environment("TORIMON_NO_AUTO_DIALOGUE", "1")
	_run.call_deferred()


func check(ok: bool, label: String, detail: Variant = "") -> void:
	if ok:
		passes += 1
	else:
		failures += 1
	print("SHOTS ", "PASS " if ok else "FAIL ", label, " ", detail)


func _run() -> void:
	var sm := root.get_node("SaveManager")
	if not ("qa/" in String(sm.SAVE_PATH)):
		print("SHOTS SKIP (run with TORIMON_TEST=1)")
		quit(0)
		return
	gate = root.get_node("UiGate")
	gs = root.get_node("GameState")
	await process_frame
	_test_table()
	for id: String in Shots.TABLE:
		await _test_play_through(id)
	await _test_long_wait()
	await _test_tap_rules()
	await _test_grace()
	await _test_skip_button()
	await _test_brightness()
	await _test_back()
	await _test_ending()
	await _test_hint()
	await _test_aborts()
	await _test_missing_files()
	await _test_crossfade()
	await _test_headless_return()
	check(not gate.is_cutscene(), "sonda kilit kalmadı")
	sm.delete_all_save_files()
	print("SHOTS DONE passes=", passes, " failures=", failures)
	quit(1 if failures else 0)


## ---- Yardımcılar ----
func _open(id: String, clip := false) -> CanvasLayer:
	gs.set_world_flag(Overlay.flag_name(id), false)
	var o: CanvasLayer = Overlay.new()
	if clip:
		o._configure_clip(id)
	else:
		o._configure(id)
	root.add_child(o)
	## Zamanı denetim yürütür; gerçek kareler araya girmez.
	o.set_process(false)
	return o


func _run_time(o: CanvasLayer, sec: float) -> void:
	for i in int(ceil(sec / STEP - 0.001)):
		if o._closing:
			return
		o._process(STEP)


## Perde kalkmış ve koruma süresi geçmiş; ilk satır yazılıyor ya da bitmiş.
func _open_playing(id: String, clip := false) -> CanvasLayer:
	var o := _open(id, clip)
	_run_time(o, Overlay.BLACKOUT_SEC + 0.1)
	_run_time(o, Overlay.SKIP_GRACE_SEC + 0.1)
	return o


func _tap(at := Vector2(200, 150), emulated_copy := true) -> void:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = true
	root.push_input(e, true)
	if emulated_copy:
		var m := InputEventMouseButton.new()
		m.device = InputEvent.DEVICE_ID_EMULATION
		m.button_index = MOUSE_BUTTON_LEFT
		m.position = at
		m.pressed = true
		root.push_input(m, true)
	var up := InputEventScreenTouch.new()
	up.position = at
	up.pressed = false
	root.push_input(up, true)


func _where(o: CanvasLayer) -> Vector2i:
	return Vector2i(o._shot_index, o._line_index)


func _await_closed(o: Variant) -> bool:
	var until := Time.get_ticks_msec() + 3000
	while is_instance_valid(o) and Time.get_ticks_msec() < until:
		await process_frame
	return not is_instance_valid(o)


func _seen(id: String) -> bool:
	return Overlay.has_seen(self, id)


## ---- Denetimler ----
func _test_table() -> void:
	check(Shots.TABLE.size() >= 8, "sekiz sahne tabloda", Shots.TABLE.size())
	for id: String in Shots.TABLE:
		var shots: Array = Shots.shots(id)
		check(shots.size() >= 2, "%s en az iki çekim" % id, shots.size())
		for i in shots.size():
			var path: String = Overlay.resolve_picture_path(id, i)
			check("/shots/" in path and load(path) is Texture2D, "%s s%d resmi var" % [id, i + 1], path)
			var lines: Array = (shots[i] as Dictionary).get("lines", [])
			check(not lines.is_empty(), "%s s%d yazısı var" % [id, i + 1])
			for line: String in lines:
				check(line.strip_edges() != "" and line.length() <= MAX_LINE and not ("..." in line), "satır düzgün", line)


func _test_play_through(id: String) -> void:
	var clip: bool = not Overlay.CUTSCENES.has(id)
	var o := _open_playing(id, clip)
	check(gate.is_cutscene(), "%s kilit tutuyor" % id)
	var shots: Array = Shots.shots(id)
	var ok_wait := true
	var ok_text := true
	var ok_marker := true
	for s in shots.size():
		var lines: Array = (shots[s] as Dictionary)["lines"]
		for l in lines.size():
			_run_time(o, 30.0)
			ok_wait = ok_wait and not o._closing and _where(o) == Vector2i(s, l)
			ok_text = ok_text and o._subtitle_label.text == lines[l] and o._line_complete
			ok_marker = ok_marker and o._marker.visible
			if s == shots.size() - 1 and l == lines.size() - 1:
				check(not _seen(id), "%s bitmeden bayrak yok" % id)
			_tap()
	check(ok_wait, "%s her satır dokunuş bekledi" % id)
	check(ok_text, "%s yazılar sırayla" % id)
	check(ok_marker, "%s devam işareti" % id)
	if id in Overlay.HANDOVER_AT_BLACK:
		## Siyahta devreden sahnede bekleme resim üstünde geçer: yazı kalkar, dokunuş payı kısaltmaz.
		check(o._phase == Overlay.Phase.LINGER and o._subtitle_label.text == "" and gate.is_cutscene(), "%s son sözden sonra resim kalıyor" % id)
		_run_time(o, Overlay.LINGER_SEC * 0.5)
		_tap()
		check(o._phase == Overlay.Phase.LINGER and not o._closing, "%s pay dokunuşla kesilmez" % id)
		_run_time(o, Overlay.LINGER_SEC)
	check(await _await_closed(o), "%s son dokunuşla kapandı" % id)
	check(_seen(id) != clip, "%s bayrak %s" % [id, "yazılmaz" if clip else "yazıldı"])
	check(not gate.is_cutscene(), "%s kilit bırakıldı" % id)


func _test_long_wait() -> void:
	var o := _open_playing("cs05_memory_book")
	_run_time(o, LONG_WAIT_SEC)
	check(not o._closing and _where(o) == Vector2i.ZERO, "%d sn beklemede ilerleme yok" % int(LONG_WAIT_SEC), _where(o))
	check(o._line_complete and o._marker.visible and o._marker.modulate.a > 0.2, "beklerken işaret görünür")
	## Resim beklerken de canlı: görünüm kendi karesini işler ve sahne düğümde kalır.
	check(o._views.size() == 1 and (o._views[0] as Control).is_processing(), "beklerken resim canlı")
	o._abort()
	await _await_closed(o)


func _test_tap_rules() -> void:
	var id := "cs01_awakening_rift"
	var o := _open_playing(id)
	## Yazı ortasına al: koruma süresi geçti, satır bitmedi.
	o._show_line(0)
	_run_time(o, 0.2)
	check(not o._line_complete and o._subtitle_label.visible_characters < o._subtitle_label.text.length(), "yazı harf harf geliyor")
	check(not o._marker.visible, "yazılırken işaret yok")
	_tap()
	check(o._line_complete and _where(o) == Vector2i.ZERO, "ilk dokunuş yalnız tamamlar", _where(o))
	check(o._subtitle_label.visible_characters == -1, "satırın tamamı göründü")
	var before := _where(o)
	_tap()
	check(_where(o) != before and not o._closing, "ikinci dokunuş bir adım geçer", _where(o))
	## Art arda dokunuşlar da sahneyi atlatmaz: her satır iki dokunuş ister.
	var total := 0
	for shot: Dictionary in Shots.shots(id):
		total += (shot["lines"] as Array).size()
	for i in total - 1:
		_tap(Vector2(40 + i * 7, 60 + i * 9))
	check(not o._closing and not _seen(id), "rastgele dokunuş sahneyi atlatmaz")
	for key: Key in [KEY_SPACE, KEY_ENTER, KEY_E]:
		o._show_line(0)
		var k := InputEventKey.new()
		k.keycode = key
		k.physical_keycode = key
		k.pressed = true
		root.push_input(k, true)
		check(o._line_complete, "tuş tamamlar", OS.get_keycode_string(key))
		o._show_line(0)
		k = k.duplicate()
		k.echo = true
		root.push_input(k, true)
		check(not o._line_complete, "basılı tuş saymaz", OS.get_keycode_string(key))
	o._abort()
	await _await_closed(o)


func _test_grace() -> void:
	var o := _open("cs02_forgotten_garden" if Shots.has("cs02_forgotten_garden") else String(Shots.TABLE.keys()[1]))
	_tap()
	root.go_back_requested.emit()
	check(not o._closing and o._phase == Overlay.Phase.BLACKOUT, "kararmada dokunuş ve geri yok sayılır")
	_run_time(o, Overlay.BLACKOUT_SEC + 0.1)
	_run_time(o, Overlay.SKIP_GRACE_SEC - 0.2)
	_tap()
	root.go_back_requested.emit()
	o._skip_button.pressed.emit()
	check(not o._closing and not o._line_complete and _where(o) == Vector2i.ZERO, "%.2f sn koruma" % Overlay.SKIP_GRACE_SEC)
	_run_time(o, 0.3)
	_tap()
	check(o._line_complete, "koruma bitince dokunuş işler")
	o._abort()
	await _await_closed(o)


## Geç düğmesine gerçek basış: fare olayı düğmeye kendi yolundan gider.
func _click_skip(o: CanvasLayer) -> void:
	var at: Vector2 = o._skip_button.get_global_rect().get_center()
	for down: bool in [true, false]:
		var m := InputEventMouseButton.new()
		m.button_index = MOUSE_BUTTON_LEFT
		m.position = at
		m.global_position = at
		m.pressed = down
		root.push_input(m, true)


func _press_escape() -> void:
	var k := InputEventKey.new()
	k.keycode = KEY_ESCAPE
	k.pressed = true
	root.push_input(k, true)


func _test_skip_button() -> void:
	var id := "cs01_awakening_rift"
	var o := _open_playing(id)
	await process_frame
	check(o._skip_button.text == Overlay.SKIP_TEXT and o._skip_button.is_visible_in_tree(), "Geç düğmesi görünür")
	var area: Vector2 = o._skip_button.get_global_rect().size
	check(area.x >= 96.0 and area.y >= 44.0, "Geç dokunma alanı", area)
	_click_skip(o)
	check(not o._closing and o._skip_button.text == Overlay.SKIP_CONFIRM_TEXT, "ilk basış yalnız sorar", o._skip_button.text)
	_click_skip(o)
	check(not o._closing, "çift dokunuş onay sayılmaz")
	_run_time(o, Overlay.SKIP_CONFIRM_SEC + 0.2)
	check(not o._closing and o._skip_button.text == Overlay.SKIP_TEXT, "basış gelmezse eski hâline döner")
	_click_skip(o)
	_run_time(o, 0.4)
	check(o._skip_button.text == Overlay.SKIP_CONFIRM_TEXT, "yeniden sorar")
	_tap()
	check(not o._closing and o._skip_button.text == Overlay.SKIP_TEXT, "başka yere dokunuş soruyu kapatır")
	var shot: int = o._shot_index
	_click_skip(o)
	_run_time(o, 0.4)
	_click_skip(o)
	check(o._closing and o._shot_index == shot, "ikinci basış bütün sahneyi atlar")
	check(await _await_closed(o) and _seen(id), "Geç sonrası görülmüş sayılır")


## Oyuncu "kapkara olmuş" demişti: alt gölge kısa ve hafif kalır, yazıyı kontur okutur.
func _test_brightness() -> void:
	var o := await _open_playing("cs03_subject_14")
	var veil := o._stage.find_child("BottomGradient", true, false) as TextureRect
	check(veil != null and veil.anchor_top > 0.699, "alt gölge %70'in üstüne çıkmaz")
	var darkest := 0.0
	for c: Color in ((veil.texture as GradientTexture2D).gradient as Gradient).colors:
		darkest = maxf(darkest, c.a)
	check(darkest <= 0.70, "alt gölge yarı saydam", darkest)
	for lbl: Label in [o._speaker_label, o._subtitle_label, o._hint_label]:
		check(lbl.get_theme_constant("outline_size") >= 4 and lbl.get_theme_constant("shadow_outline_size") >= 8
			and lbl.get_theme_color("font_outline_color").get_luminance() < 0.05, "koyu kontur: %s" % lbl.name)
	o._abort()
	await _await_closed(o)


func _test_back() -> void:
	var id := "cs01_awakening_rift"
	var o := _open_playing(id)
	root.go_back_requested.emit()
	check(not o._closing and o._skip_button.text == Overlay.SKIP_CONFIRM_TEXT, "geri tuşu önce sorar")
	_run_time(o, 0.4)
	root.go_back_requested.emit()
	check(o._closing, "ikinci geri sahneyi atlar")
	check(await _await_closed(o) and _seen(id) and not gate.is_cutscene(), "geri sonrası bayrak var, kilit yok")
	o = _open_playing(id)
	_press_escape()
	check(not o._closing, "Esc önce sorar")
	_run_time(o, 0.4)
	_press_escape()
	check(o._closing, "ikinci Esc sahneyi atlar")
	await _await_closed(o)


## Sahne siyahta devredilir, oda perdeyle açılır, girdi perde kalkınca gelir, çağırana kısa boşluktan sonra dönülür.
func _test_ending() -> void:
	for id: String in ["cs01_awakening_rift", "cs06_new_horizon"]:
		var o := _open_playing(id)
		var log := {"black": 0, "curtain": -1.0, "black_ms": 0, "open_ms": 0, "done_ms": 0}
		o._on_black = func() -> void:
			log["black"] += 1
			log["curtain"] = o._fade_curtain.modulate.a
			log["black_ms"] = Time.get_ticks_msec()
		o.finished.connect(func() -> void: log["done_ms"] = Time.get_ticks_msec())
		o._finish(true)
		var until := Time.get_ticks_msec() + 3000
		while is_instance_valid(o) and Time.get_ticks_msec() < until:
			if log["open_ms"] == 0 and not gate.is_cutscene():
				log["open_ms"] = Time.get_ticks_msec()
			await process_frame
		check(log["black"] == 1 and float(log["curtain"]) >= 0.99, "%s siyahta bir kez devredilir" % id, log["curtain"])
		var lock_ms: int = log["open_ms"] - log["black_ms"]
		var gap_ms: int = log["done_ms"] - log["open_ms"]
		if id in Overlay.HANDOVER_AT_BLACK:
			check(log["done_ms"] > 0 and log["done_ms"] - log["black_ms"] <= 60, "%s siyahta biter (ms)" % id, log["done_ms"] - log["black_ms"])
		else:
			check(log["open_ms"] > 0 and lock_ms >= 380 and lock_ms <= 620, "%s açılışta kilit sürer (ms)" % id, lock_ms)
			check(gap_ms >= 300 and gap_ms <= 550, "%s sonrası boşluk (ms)" % id, gap_ms)
	## Kesilen sahne siyah devrini çağırmaz.
	var cut := _open_playing("cs01_awakening_rift")
	var called := [false]
	cut._on_black = func() -> void: called[0] = true
	cut._abort()
	await _await_closed(cut)
	check(not called[0], "kesintide siyah devri yok")


func _test_hint() -> void:
	gs.set_world_flag(String(Overlay.TAP_HINT_FLAG), false)
	var o := _open_playing("cs01_awakening_rift")
	_run_time(o, 20.0)
	check(o._hint_label.visible and o._hint_label.text == Overlay.TAP_HINT_TEXT, "ilk sahnede dokunma ipucu")
	_tap()
	_run_time(o, 20.0)
	check(not o._hint_label.visible, "ipucu ilk dokunuşta gider")
	o._abort()
	await _await_closed(o)
	o = _open_playing("cs05_memory_book")
	_run_time(o, 20.0)
	check(not o._hint_label.visible, "ipucu bir kez")
	o._abort()
	await _await_closed(o)


func _test_aborts() -> void:
	var id := "cs01_awakening_rift"
	for link: Array in [["DeathManager", &"death_started"], ["CurseManager", &"possession_started"]]:
		for early: bool in [true, false]:
			var o := _open(id) if early else _open_playing(id)
			var done := [false]
			o.finished.connect(func() -> void: done[0] = true)
			## Yalnız ara sahnenin bağlantısı çağrılır; ölüm akışının kendisi burada başlamaz.
			var hit := false
			for c: Dictionary in root.get_node(link[0]).get_signal_connection_list(link[1]):
				if (c["callable"] as Callable).get_object() == o:
					hit = true
					(c["callable"] as Callable).call()
					break
			var label := "%s (%s)" % [link[0], "kararma" if early else "oynarken"]
			check(hit and done[0], "%s sahneyi keser" % label)
			check(not _seen(id) and not gate.is_cutscene(), "%s bayrak yazmaz, kilit bırakır" % label)
			await _await_closed(o)
	## Sahne ağacından dışarıdan silinse de bekleyen ve kilit askıda kalmaz.
	var gone := _open_playing(id)
	var freed := [false]
	gone.finished.connect(func() -> void: freed[0] = true)
	gone.queue_free()
	await _await_closed(gone)
	check(freed[0] and not gate.is_cutscene() and not _seen(id), "dış silme temiz")


func _test_missing_files() -> void:
	check(Overlay.resolve_picture_path("yok_boyle_sahne", 0) == "", "eksik resim yolu boş")
	var o := _open("cs05_memory_book", true)
	## Tablosu olan ama dosyası olmayan sahne.
	o._drain_preloads()
	o._cutscene_id = "yok_boyle_sahne"
	_run_time(o, Overlay.BLACKOUT_SEC + 0.1)
	_run_time(o, 5.0)
	check(o._phase == Overlay.Phase.PLAYING and o._views.size() == 1, "resim yokken sahne açılır")
	check(o._take_picture(0) is GradientTexture2D, "yedek arka plan gelir")
	check(o._line_complete and o._subtitle_label.text != "", "resim yokken yazı akar")
	var shots: int = o._shots.size()
	for i in 40:
		if o._closing:
			break
		_run_time(o, 1.0)
		_tap()
	check(o._closing and o._shot_index == shots - 1, "resim yokken sona kadar gidilir")
	await _await_closed(o)
	## Derinlik haritası olmayan çekim de çizilir.
	var bare := 0
	for id: String in Shots.TABLE:
		for i in Shots.shots(id).size():
			if not ResourceLoader.exists(Shots.picture_path(id, i, "_depth")):
				bare += 1
	print("SHOTS INFO derinlik haritası olmayan çekim: ", bare)


func _test_crossfade() -> void:
	var o := _open_playing("cs01_awakening_rift")
	var guard := 0
	while o._shot_index == 0 and guard < 20:
		_run_time(o, 10.0)
		_tap()
		guard += 1
	check(o._shot_index == 1 and o._views.size() == 2, "çekimler üst üste biner", o._views.size())
	var top: Control = o._views.back()
	check(top.modulate.a < 0.05, "yeni resim saydam başlar", top.modulate.a)
	_run_time(o, Overlay.CROSSFADE_SEC * 0.5)
	check(top.modulate.a > 0.2 and top.modulate.a < 0.9, "geçiş yumuşak", top.modulate.a)
	_run_time(o, Overlay.CROSSFADE_SEC)
	check(o._views.size() == 1 and top.modulate.a >= 1.0, "eski resim bırakılır")
	o._abort()
	await _await_closed(o)


func _test_headless_return() -> void:
	var id := "cs01_awakening_rift"
	gs.set_world_flag(Overlay.flag_name(id), false)
	var t := Time.get_ticks_msec()
	await Overlay.play_once(self, id)
	await Overlay.play_clip(self, "fin02b_shard_pull")
	check(Time.get_ticks_msec() - t < 150, "başsız ortamda hemen döner (ms)", Time.get_ticks_msec() - t)
	check(_seen(id) and not Overlay.is_playing(), "başsız ortamda bayrak yazılır, sahne açılmaz")
