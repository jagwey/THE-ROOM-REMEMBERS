extends "res://scripts/world/room_atmosphere.gd"
## Oda kökü — RoomManager kaydı + Marker2D spawn haritası + bounds/checkpoint.

@export var region_id: StringName = &""
@export var bounds: Rect2 = Rect2(0, 0, 640, 360)
@export var checkpoint: Vector2 = Vector2(120, 288)
@export var checkpoint_room: StringName = &""
@export var atmosphere_bg: String = ""


func _ready() -> void:
	super._ready()
	_style_decor_labels()
	_register_room()
	preload("res://scripts/world/mirror_glass.gd").attach(self) ## ODA 20 yansıması; başka odada etkisiz.


## Dekor etiketleri (ör. ArchivistLabel) koyu zeminde okunur: UiTheme.apply_outlined.
func _style_decor_labels() -> void:
	var decor := get_node_or_null("Decor")
	if decor == null:
		return
	for c in decor.get_children():
		if c is Label:
			UiTheme.apply_outlined(c as Label, UiTheme.HINT, false)
			UiTheme.track_world(c as Label, UiTheme.HINT)


func _register_room() -> void:
	if RoomManager.has_room(room_id):
		return
	var spawns: Dictionary = {}
	var spawns_parent := get_node_or_null("Spawns") as Node2D
	if spawns_parent:
		for c in spawns_parent.get_children():
			if c is Marker2D:
				spawns[c.name] = (c as Marker2D).global_position
	var cp_room := checkpoint_room if checkpoint_room != &"" else room_id
	RoomManager.register_room(room_id, self, bounds, spawns, checkpoint, cp_room, atmosphere_bg)
