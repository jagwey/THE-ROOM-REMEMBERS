extends Area2D
## Kırmızı çizgi (engelsiz) — yalnız Gölge Atılması ile içinden atılınca açılır. Açılınca puzzle_id çözülür.
## Yetenek yokken / yürürken çizgi geri iter (replik), yol kapanmaz.

@export var puzzle_id: StringName = &"dash_line"
@export var height: float = 110.0
@export var refusal_line: String = ""
@export var hint_line: String = "Çizgiyi yürüyerek geçemem; Gölge Atılması ile içinden atılmalıyım."

const VEIL := preload("res://assets/props/curse_barrier.png")

var _t: float = 0.0
var _warned: bool = false


func _ready() -> void:
	add_to_group("dash_line")
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(36, height)
	cs.shape = r
	cs.position = Vector2(0, -height * 0.5)
	add_child(cs)
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	body_entered.connect(_on_enter)
	body_exited.connect(func(b: Node): if b.is_in_group("player"): _warned = false)


func is_open() -> bool:
	return PuzzleManager.is_solved(puzzle_id)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if is_open():
		return
	for b in get_overlapping_bodies():
		if b.is_in_group("player") and b.has_method("is_shadow_dashing") and b.is_shadow_dashing():
			receive_shadow_dash(b)
			return


func _draw() -> void:
	var alpha := 0.12 if is_open() else 0.89 + 0.11 * sin(_t * 3.9)
	var rect := Rect2(-8, -roundf(height), 16, roundf(height))
	draw_texture_rect(VEIL, rect, true, Color(Color.WHITE, alpha))


func _on_enter(b: Node) -> void:
	if _warned or is_open() or not b.is_in_group("player"):
		return
	if b.has_method("is_shadow_dashing") and b.is_shadow_dashing():
		return
	_warned = true
	## Uzun satır (yetenekli / yeteneksiz ayrı) bir kez; bayrak kayıtta. Sonra kısa hatırlatma.
	var can_dash: bool = b.has_method("has_shadow_dash") and b.has_shadow_dash()
	var key := "dash_line_%s_%s" % [String(puzzle_id), "dash" if can_dash else "refused"]
	if bool(GameState.player_progress_knowledge.get(key, false)):
		DialogueManager.whisper("Noroi", "Yürüyerek olmaz. Gölge Atılması gerek." if can_dash else "Çizgi yine itiyor.")
		return
	GameState.player_progress_knowledge[key] = true
	if can_dash:
		DialogueManager.whisper("Noroi", hint_line)
	else:
		DialogueManager.whisper("Noroi", refusal_line if refusal_line != "" else "Kırmızı çizgi beni itiyor, gölge olsaydım geçebilirdim.")


## Gölge Atılması çizgiyi geçti: kalıcı olarak açılır.
func receive_shadow_dash(_by: Node) -> void:
	if is_open():
		return
	PuzzleManager.mark_solved(puzzle_id)
	MobileInputManager.vibrate(30)
	DialogueManager.whisper("Noroi", "Çizgiden gölge gibi geçtim; arkası açıldı.")
	SaveManager.save_game()
