extends RefCounted
## Aynalar bölgesinin konuşmaları. Her oda bir kez söylenir ve bir öncekinin üstüne kurulur:
## geç kalan yansıma → camdakiler → Denek 12 → Shilda'nın yansıması → 1927'deki boş yer.

const FLAG_PREFIX := "mirror_talk_"
const SEEN_DWELLER := "mirror_dweller_seen"

## Shilda'nın yanına gidilemeyen odalar (gizli ya da uzaktan izliyor): konuşma cam önünde beklerken başlar.
const GLASS_ROOMS: Array[StringName] = [&"mirrors_reverse", &"mirrors_shrine", &"mirrors_1927"]


static func is_said(room: String) -> bool:
	return bool(GameState.player_progress_knowledge.get(FLAG_PREFIX + room, false))


## `absent`: Noroi'nin yansıması şu an yok. `seen`: camdakilerden birini gördü.
static func lines_for(room: String, absent: bool, seen: bool) -> Array:
	match room:
		"mirrors_reverse":
			if absent:
				return []
			return [["Noroi", "Camdaki yansımam benden biraz geç kalıyor."]]
		"mirrors_gallery":
			if absent:
				return [
					["Noroi", "Camda kendimi göremiyorum."],
					["@shilda", "Üzerinde çok lanet birikmiş. Azalınca yansıman geri gelir."],
					["Noroi", "Bunu nereden biliyorsun?"],
					["@shilda", "Bende de böyle başlamıştı."],
				]
			return [
				["Noroi", "Yansımam arkamdan geliyor gibi. Hep biraz geç."],
				["@shilda", "Kolunu kaldırınca o da kaldırıyor mu?"],
				["Noroi", "Kaldırıyor."],
				["@shilda", "Kaldırmadığı gün bana haber ver."],
			]
		"mirrors_unbroken":
			if seen:
				return [
					["Noroi", "Camda birini gördüm. Yanına gidince çekildi."],
					["@shilda", "Üstlerine yürürsen kaçıyorlar. Uzakta durursan geri gelirler."],
					["Noroi", "Kim onlar?"],
					["@shilda", "Denekler. Kapılar kapandığında içeride kalanlar."],
				]
			return [
				["@shilda", "Şu camlara uzaktan bak, sonra sırtını dön."],
				["Noroi", "Ne var orada?"],
				["@shilda", "Kapılar kapandığında içeride kalan denekler. Bakınca saklanıyorlar."],
			]
		"mirrors_labyrinth":
			return [
				["@shilda", "Camda uzun boylu biri var, elini kaldırıyor. Onu tanıyorum."],
				["Noroi", "Kim?"],
				["@shilda", "Denek 12. Karantina camının önünde de böyle dururdu."],
				["Noroi", "O ölmemiş miydi?"],
				["@shilda", "Öldü. Kaydını ben tuttum."],
			]
		"mirrors_shrine":
			var mine := "Benimki de şu an yok." if absent else "Benimki de geç kalıyor."
			return [
				["Noroi", "Shilda, senin yansıman ne zaman kayboldu?"],
				["@shilda", "Mart 1927'de geç kalmaya başladı. Haziranda hiç gelmedi."],
				["Noroi", mine],
				["@shilda", "Biliyorum, girdiğinden beri ona bakıyorum. Seninki hâlâ geri dönebiliyor."],
			]
		"mirrors_1927":
			var lines: Array = [
				["Noroi", "Camda dokuz kişi var. Ortalarında bir yer boş."],
				["@shilda", "O gece dokuzu içerideydi; ikisi sustu, yedisi hâlâ dolaşıyor."],
				["@shilda", "Boş yeri bana ayırdılar sanıyordum."],
				["Noroi", "Sana değil mi?"],
				["@shilda", "Sen geldiğinden beri bana bakmıyorlar."],
			]
			if absent:
				lines.append(["Noroi", "Benim yansımam da yok zaten."])
				lines.append(["@shilda", "O zaman camın önünde bekleme. Yürü."])
			else:
				lines.append(["Noroi", "Bana bakıyorlar."])
				lines.append(["@shilda", "Evet. Yansıman yerindeyken çıkalım buradan."])
			return lines
	return []


## Odanın konuşmasını kuyruğa alır; daha önce söylendiyse ya da söz yoksa false.
## Bayrak son satır ekrana gelince yazılır: konuşma ölümle yarıda kesilirse yeniden başlayabilir.
static func play(room: String, absent: bool) -> bool:
	if is_said(room):
		return false
	var seen := bool(GameState.player_progress_knowledge.get(SEEN_DWELLER, false))
	var lines := lines_for(room, absent, seen)
	if lines.is_empty():
		return false
	for i in lines.size():
		var speaker := String(lines[i][0])
		var text := String(lines[i][1])
		if i == lines.size() - 1:
			DialogueManager.say_with(speaker, text, func() -> void: GameState.player_progress_knowledge[FLAG_PREFIX + room] = true)
		else:
			DialogueManager.say(speaker, text)
	return true
