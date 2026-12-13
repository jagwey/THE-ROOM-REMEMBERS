class_name FinalXActor
extends Node2D
## X (Kurucu): uzun, koyu paltolu, yüzsüz kapüşonlu siluet + soğuk arka ışık.
## Görsel: assets/characters/x_sheet.png (104x128 ızgara, 4 satır: idle/walk/reach/vanish).
## Ayak noktası (0,0). Hale yok; yalnız soğuk kenar ışığı (glow ile güçlenir).

const HEIGHT := 86.0
const SHEET_PATH := "res://assets/characters/x_sheet.png"
const CELL := Vector2i(104, 128)
## satır, kare sayısı, fps, döngü
const ANIMS := {
	&"idle": [0, 4, 4.0, true],
	&"walk": [1, 6, 9.0, true],
	&"reach": [2, 4, 8.0, false],
	&"vanish": [3, 5, 8.0, false],
}

var glow: float = 0.0: ## 0..1 soğuk ışık şiddeti
	set(v):
		glow = v
		queue_redraw()

var sprite: AnimatedSprite2D
var _last_pos := Vector2.INF
var _locked := false ## reach/vanish oynarken yürüme/idle otomatiği devre dışı


func _init() -> void:
	name = "XActor"
	z_index = 5
	sprite = AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.offset = Vector2(0, -59) ## opak taban satırı 122 → ayak (0,0)
	sprite.sprite_frames = _build_frames()
	add_child(sprite)
	sprite.play(&"idle")
	sprite.animation_finished.connect(_on_anim_finished)


static func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var tex: Texture2D = load(SHEET_PATH)
	for anim_name in ANIMS:
		var spec: Array = ANIMS[anim_name]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, spec[2])
		frames.set_animation_loop(anim_name, spec[3])
		if tex == null:
			continue
		for i in int(spec[1]):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * CELL.x, int(spec[0]) * CELL.y, CELL.x, CELL.y)
			at.filter_clip = true
			frames.add_frame(anim_name, at)
	return frames


func play_anim(anim: StringName) -> void:
	if sprite == null or not sprite.sprite_frames.has_animation(anim):
		return
	_locked = anim == &"reach" or anim == &"vanish"
	sprite.play(anim)


func play_reach() -> void:
	play_anim(&"reach")


func play_vanish() -> void:
	play_anim(&"vanish")


func _on_anim_finished() -> void:
	if sprite.animation == &"reach":
		_locked = false
		sprite.play(&"idle")


func _process(_delta: float) -> void:
	var p := global_position
	if _last_pos != Vector2.INF and not _locked:
		var dx := p.x - _last_pos.x
		if absf(dx) > 0.05:
			sprite.flip_h = dx < 0.0
			if sprite.animation != &"walk":
				sprite.play(&"walk")
		elif sprite.animation == &"walk":
			sprite.play(&"idle")
	_last_pos = p


func _draw() -> void:
	if glow <= 0.0:
		return
	## Soğuk beyaz arka ışık (hale DEĞİL: yumuşak, gövde arkasında)
	for i in 5:
		var r := 46.0 - float(i) * 8.0
		draw_circle(Vector2(0, -HEIGHT * 0.55), r, Color(0.62, 0.72, 0.84, 0.035 * glow))
