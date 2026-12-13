extends "res://scripts/world/sequence_shrine.gd"
## S.'nin Odası son rafı: beş Kırık Anı sayfası yıl sırasıyla çevrilir.
## Çözüm: epilog kaydı (günlük) + Shilda/Noroi "Ortak amaç" konuşması (bir kez) + kalıcı bayrak.

const FLAG := "s_room_epilogue"

const EXCHANGE := [
	["Shilda", "İnsanken burası benim odamdı. Defterimi burada tutardım."],
	["Noroi", "Duvardaki her sayfa senin elinden geçmiş."],
	["Shilda", "Lanet bu defterin yarım kaldığı yerde başladı, Noroi."],
	["Noroi", "O zaman yarım kalanı tamamlarız. Kaydı ben sürdürürüm."],
]
const BEFORE_END := [
	["Shilda", "Bu defteri bitirmeden Çekirdek'e gitmeyelim."],
	["Noroi", "Bu kez unutmadan çıkacağız."],
]
const AFTER_END := [
	["Noroi", "Defter burada bitiyor. Bizimki bitmedi."],
	["Noroi", "Kapılar hâlâ önümüzde."],
]


static func done() -> bool:
	return bool(GameState.player_progress_knowledge.get(FLAG, false))


func _add_evidence() -> void:
	evidence_title = "S.'nin Defteri (1921–1927)"
	super._add_evidence()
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
