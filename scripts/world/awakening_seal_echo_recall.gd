extends Area2D
## Mühür odası nişi eksik ipucunun bulunduğu yeri hatırlatır.

func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true


func on_interact(_by: Node) -> void:
	if PuzzleManager.is_solved(&"awakening_memory_code"):
		DialogueManager.say("Noroi", "Mühür zaten açık.")
	elif not GameState.has_seal_digit("7"):
		DialogueManager.say("Noroi", "Balkondaki mercek bir şey saklıyor.")
	elif not GameState.has_seal_digit("2") or not GameState.has_seal_digit("5"):
		DialogueManager.say("Noroi", "Mahzendeki tablet ve yatak hâlâ konuşmadı.")
	else:
		DialogueManager.say("Noroi", "Üç haneyi biliyorsun. Bulduğun sırayla gir.")
