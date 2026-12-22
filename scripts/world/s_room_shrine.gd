extends Area2D
## S.'nin Odası günlük rafı (Dalga 2A sadeleştirme): kilit, sıra bulmacası, canlı-şartı yok.
## Bir kez dokun → S.'nin 1921–1927 defteri yıl sırasıyla okunur; epilog kaydı + Shilda/Noroi
## "Ortak amaç" konuşması (bir kez) + kalıcı bayrak.

const LorePointScript := preload("res://scripts/world/lore_point.gd")

const FLAG := "s_room_epilogue"
const PUZZLE_ID := &"awakening_s_room"
const EVIDENCE_ID := "ev_s_room_epilogue"
const EVIDENCE_TITLE := "S.'nin Defteri (1921–1927)"
const EVIDENCE_BODY := "Defter Ekim 1921'de başlar, Haziran 1927'de yarım kalır. Mühür bağı, son satırın kurumadığı gece kuruldu."

## Yıl sırasıyla tam günlük (oyuncu yalnız okur; sıralama bulmacası yok).
const PAGES := [
	"Ekim 1921. Görevli bir adı deftere yazdı: kayıt, anahtar, boş defter. Bugün çalışmaya başladım.",
	"Bahar 1923. Seradaki çürüme benim notlarımda başladı. Sera kapatıldı; çiçeği ben buldum.",
	"1924–1925. Yasak rafın anahtarını aldım. Koparılan sayfaları kütüphaneye sakladım.",
	"1926. Kabul defterindeki sayı hücrelerdekiyle tutmadı. Kurucu defteri kilit altına aldı.",
	"Haziran 1927. Galerideki yansımam benden geç kaldı. Bu satırı bitiremeden saat durdu.",
]

const REPEAT_LINE := "Defter Haziran 1927'de yarım kalıyor. Son satırın mürekkebi dağılmış."

const EXCHANGE := [
	["Shilda", "İnsanken burası benim odamdı. Defterimi burada tutardım."],
	["Noroi", "Duvardaki her sayfa senin elinden geçmiş."],
	["Shilda", "Mühür beni bu defterin yarım kaldığı gece tuttu, Noroi."],
	["Noroi", "O zaman yarım kalanı tamamlarız. Kaydı ben sürdürürüm."],
]
const BEFORE_END := [
	["Shilda", "Artık defterin tamamını biliyorsun. Çekirdek'e gidelim."],
	["Noroi", "Bu kez unutmadan çıkacağız."],
]
const AFTER_END := [
	["Noroi", "Defter burada bitiyor. Bizimki bitmedi."],
	["Noroi", "Kapılar hâlâ önümüzde."],
]

var _busy: bool = false


static func done() -> bool:
	return bool(GameState.player_progress_knowledge.get(FLAG, false))


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true
	if get_node_or_null("CollisionShape2D") == null:
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(48, 56)
		cs.shape = rect
		cs.position = Vector2(0, -20)
		add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/props/ledger.png")
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(0.55, 0.55)
	spr.position = Vector2(0, -18)
	spr.modulate = Color(0.95, 0.85, 0.7, 1.0)
	add_child(spr)


func get_interact_label() -> String:
	return "S.'nin Defteri (1921–1927)"


func get_glow_kind() -> StringName:
	return &"memory"


func on_interact(_by: Node) -> void:
	if _busy or DialogueManager.is_open:
		return
	_busy = true
	if done():
		DialogueManager.say("Noroi", REPEAT_LINE)
	else:
		for page in PAGES:
			DialogueManager.say("S.'nin Defteri", String(page))
	var ok: bool = await DialogueManager.dialogue_finished
	if ok and is_inside_tree():
		await _finish()
	_busy = false


func _finish() -> void:
	LorePointScript.record_evidence(EVIDENCE_ID, EVIDENCE_TITLE, EVIDENCE_BODY, "notlar")
	if not PuzzleManager.is_solved(PUZZLE_ID):
		PuzzleManager.mark_solved(PUZZLE_ID)
	if done():
		return
	GameState.player_progress_knowledge[FLAG] = true
	var closing := AFTER_END if GameState.has_story_flag(&"game_completed") else BEFORE_END
	for e in EXCHANGE + closing:
		var who: String = String(e[0])
		if who == "Shilda":
			who = GameState.keeper_speaker_name()
		DialogueManager.say(who, String(e[1]))
	SaveManager.save_game()
	if DialogueManager.is_open:
		await DialogueManager.dialogue_finished
