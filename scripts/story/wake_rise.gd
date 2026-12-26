extends Node
## Açılış uyanışı: Noroi yerde yatar, ilk sözünde doğrulur, konuşma bitince ayağa kalkar.
## Kareler `death` klibinden gelir ve tersten oynar; kare numarası yazılmaz, klibin uzunluğundan türetilir.

const CLIP := &"death"
const SPEAKER := "Noroi"
const GATE_KEY := &"wake_rise"
## Yerden dizlerinin üstüne kalkarken ve dizden ayağa kalkarken bir karenin süresi.
const STIR_FRAME_SEC := 0.22
const RISE_FRAME_SEC := 0.13
## Son sözden sonra kalkmadan önceki kısa duraklama.
const BEFORE_RISE_SEC := 0.35

var _player: Node
var _fast := false
var _frame := -1
var _target := -1


func _exit_tree() -> void:
	_finish()


## Göz kapakları açılmadan önce çağrılır. Klip yoksa sahne eskisi gibi ayakta başlar.
func lie(player: Node, fast: bool) -> void:
	var count := _frame_count(player)
	if count < 2:
		return
	_player = player
	_fast = fast
	_target = count - 1
	_show(count - 1)
	DialogueManager.line_shown.connect(_on_line_shown)


func _on_line_shown(speaker: String, _text: String) -> void:
	if speaker == SPEAKER:
		_climb(_frame_count(_player) / 2, STIR_FRAME_SEC)


## Ayağa kaldırır; bitene kadar oyuncu yerinde kalır. Konuşma iptal edildiyse beklemeden bırakır.
func rise(completed: bool) -> void:
	if _player == null:
		return
	if completed and not _fast:
		UiGate.push_cutscene(GATE_KEY)
		await get_tree().create_timer(BEFORE_RISE_SEC, false).timeout
		if is_inside_tree():
			await _climb(0, RISE_FRAME_SEC)
	_finish()


## Hedef kareye kadar klibi geri sarar. Yeni bir hedef gelirse eski sayım kendini bırakır.
func _climb(target: int, frame_sec: float) -> void:
	_target = target
	while _frame > target:
		if not _fast:
			await get_tree().create_timer(frame_sec, false).timeout
		if not is_inside_tree() or _target != target or not _holding():
			return
		_show(_frame - 1)
	if not _fast:
		await get_tree().create_timer(frame_sec, false).timeout


func _show(frame: int) -> void:
	_frame = frame
	_player.hold_pose(CLIP, frame)


func _holding() -> bool:
	return is_instance_valid(_player) and _player.is_holding_pose()


func _finish() -> void:
	if DialogueManager.line_shown.is_connected(_on_line_shown):
		DialogueManager.line_shown.disconnect(_on_line_shown)
	if _holding():
		_player.release_held_pose()
	_player = null
	UiGate.pop_cutscene(GATE_KEY)


static func _frame_count(player: Node) -> int:
	if not is_instance_valid(player) or not player.has_method("hold_pose"):
		return 0
	var frames: SpriteFrames = player.sprite.sprite_frames
	return frames.get_frame_count(CLIP) if frames != null and frames.has_animation(CLIP) else 0
