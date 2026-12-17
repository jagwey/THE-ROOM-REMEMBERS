extends CanvasLayer
## Gotik Bölge Başlık Kartı HUD (Gothic Region Title Card HUD — F27)
## Oyuncu ilk kez bir ana bölgeye girdiğinde ekranın üstünde zarif bir gotik kart gösterilir ve discovery stinger çalar.

## Bölge adları tek kaynak: kart başlığı (büyük harf), günlük haritası ve hedefler "name" alanını kullanır.
const REGION_CARDS := {
	"awakening": {"name": "Uyanış Odası", "title": "UYANIŞ ODASI", "sub": "İlk Anı"},
	"decay": {"name": "Çürüme Bahçesi", "title": "ÇÜRÜME BAHÇESİ", "sub": "Zamanın Çürüttüğü Kökler"},
	"library": {"name": "Hafıza Kütüphanesi", "title": "HAFIZA KÜTÜPHANESİ", "sub": "Kazınmış Kayıtlar"},
	"experiment": {"name": "Kara Deney Mahzeni", "title": "KARA DENEY MAHZENİ", "sub": "Ruhun Parçalandığı Yer"},
	"mirrors": {"name": "Aynalar Salonu", "title": "AYNALAR SALONU", "sub": "Ters Yansımalar"},
	"core": {"name": "Hafıza Çekirdeği", "title": "HAFIZA ÇEKİRDEĞİ", "sub": "Son Mühür"},
}


## Bölge kimliği -> görünen ad (günlük haritası vb.).
static func region_name(region_id: String) -> String:
	return String((REGION_CARDS.get(region_id, {}) as Dictionary).get("name", region_id.capitalize()))


## Bölge ve mühür aynı şeridi paylaşır. Kapı kapalıyken sıra ve süre korunur.
const TitleCardStyle := preload("res://scripts/ui/title_card_style.gd")
const WIDTH := 380.0
const HEIGHT := 42.0
const MAX_CARD_HEIGHT := 58.0
const REGION_TOP := 46.0
const FADE_IN := 0.22
const HOLD := 1.66
const FADE_OUT := 0.32
static var instance: CanvasLayer

var _container: Control
var _title_label: Label
var _sub_label: Label
var _queue: Array[Control] = []
var _region := ""
var _elapsed := 0.0
var _hud: CanvasLayer


func _ready() -> void:
	instance = self
	add_to_group("region_title_card")
	layer = 11
	_container = Control.new()
	_container.name = "TitleCardContainer"
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_container.hide()
	add_child(_container)
	var parts := TitleCardStyle.build(_container, WIDTH, HEIGHT, Color(Palette.PALE_LILAC, 0.75))
	_title_label = parts["title"]
	_sub_label = parts["sub"]
	RoomManager.room_changed.connect(_on_room_changed)
	set_process(false)


static func lane() -> CanvasLayer:
	if not is_instance_valid(instance) or instance.is_queued_for_deletion():
		var tree := Engine.get_main_loop() as SceneTree
		if not tree or not tree.current_scene:
			return null
		instance = new()
		tree.current_scene.add_child.call_deferred(instance)
	return instance


static func show_region_title(region_id: String) -> void:
	var host := lane()
	if host:
		host.call_deferred("display_card", region_id)


static func is_showing() -> bool:
	return is_instance_valid(instance) and instance.visible and instance.has_visible_card()


func has_visible_card() -> bool:
	return not _queue.is_empty() and is_instance_valid(_queue[0]) and _queue[0].visible


func _on_room_changed(_from_room: StringName, to_room: StringName) -> void:
	if not _region.is_empty() and _region != String(to_room).get_slice("_", 0):
		_remove_region()


func _remove_region() -> void:
	if _queue.find(_container) == 0:
		_elapsed = 0.0
	_queue.erase(_container)
	_container.hide()
	_container.position.y = -HEIGHT
	_region = ""


func display_card(region_id: String) -> void:
	if not REGION_CARDS.has(region_id) or _region == region_id:
		return
	var announced: Array = GameState.player_progress_knowledge.get("regions_announced", [])
	if announced.has(region_id):
		return
	announced.append(region_id)
	GameState.player_progress_knowledge["regions_announced"] = announced
	_remove_region()
	_region = region_id
	_title_label.text = REGION_CARDS[region_id]["title"]
	_sub_label.text = REGION_CARDS[region_id]["sub"]
	enqueue(_container)


func _fit_card_size(card: Control, avail_w: float = WIDTH) -> void:
	if card == _container:
		card.size = Vector2(WIDTH, HEIGHT)
		return
	var w := minf(WIDTH, avail_w) if avail_w > 0.0 else WIDTH
	card.custom_minimum_size = Vector2(w, 0.0) if card is Label else Vector2.ZERO
	card.size.x = w
	var h := clampf(maxf(HEIGHT, card.get_combined_minimum_size().y), HEIGHT, MAX_CARD_HEIGHT)
	card.size = Vector2(w, h)


func enqueue(card: Control) -> void:
	var avail_w := WIDTH
	if is_instance_valid(_hud) and _hud.safe_area != null and _hud.safe_area.size.x > 0.0:
		avail_w = _hud.safe_area.size.x
	card.hide()
	if card != _container:
		# Aynı mührü peş peşe kaydettiğinde yalnız son değeri göster.
		for previous in _queue.duplicate():
			if is_instance_valid(previous) and previous != _container and previous.get_meta(&"title") == card.get_meta(&"title"):
				if _queue.front() == previous:
					_elapsed = 0.0
				_queue.erase(previous)
				previous.queue_free()
		_fit_card_size(card, avail_w)
		add_child(card)
	_fit_card_size(card, avail_w)
	card.position.y = -HEIGHT
	_queue.append(card)
	set_process(true)


func _process(delta: float) -> void:
	while not _queue.is_empty() and not is_instance_valid(_queue[0]):
		_queue.pop_front()
		_elapsed = 0.0
	if _queue.is_empty():
		set_process(false)
		return
	visible = not (DialogueManager.is_open or UiGate.blocks_gameplay_input())
	if not visible:
		return
	if not is_instance_valid(_hud):
		_hud = get_tree().get_first_node_in_group("hud") as CanvasLayer
	var rect := get_viewport().get_visible_rect()
	var card := _queue[0]
	var top := REGION_TOP
	if card == _container:
		if _hud and _hud.safe_area != null:
			rect = _hud.safe_area.get_global_rect()
		top = maxf(REGION_TOP, _hud.notification_top()) if (_hud and _hud.has_method("notification_top")) else REGION_TOP
	elif _hud and _hud.has_method("notification_top"):
		rect = _hud.safe_area.get_global_rect()
		top = _hud.notification_top()
	if _elapsed == 0.0 and card == _container:
		AudioManager.stinger(&"discovery")
	_elapsed += delta
	_fit_card_size(card, rect.size.x)
	card.position = Vector2(roundf(rect.get_center().x - card.size.x * 0.5), rect.position.y + top)
	card.show()
	var remaining := FADE_IN + HOLD + FADE_OUT - _elapsed
	card.modulate.a = clampf(minf(_elapsed / FADE_IN, remaining / FADE_OUT), 0.0, 1.0)
	if remaining <= 0.0:
		_elapsed = 0.0
		if card == _container:
			_remove_region()
		else:
			_queue.pop_front()
			card.queue_free()
