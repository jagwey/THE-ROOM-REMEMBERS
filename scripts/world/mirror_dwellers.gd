extends RefCounted
## Aynalarda kalanlar: koda gömülü küçük piksel siluetler (yeni PNG yok, içe aktarma gerekmez).
## Yalnız ENEMY_LORE_ART_BIBLE paletinin soğuk tonları kullanılır; kızıl yoktur, yüzler ayrıntısızdır.
## Kimlikler kanondan: kayıtlı denekler (Denek 12 dahil) ve 1927 sonrası gönderilen kayıtsız ziyaretçi.

const PALETTE := {
	"k": Color8(34, 27, 39), "d": Color8(50, 42, 57), "m": Color8(73, 63, 81), "g": Color8(118, 106, 124),
	"l": Color8(150, 135, 152), "s": Color8(190, 174, 180), "e": Color8(26, 20, 32),
}

## Her satır 34 piksel, "_" boş; son satır ayak tabanıdır.
const ROWS := {
	&"subject_12": [
		"_____________kkkkkkk______________", "____________kdmmddddk_____________", "___________kkdmmddddkk____________",
		"__________kdmmddddddddk___________", "__________ksssssssssllk___________", "__________ksssssssssllk___________",
		"__________ksssssssssllk___________", "__________ksssssssssllk_______k___", "__________ksssssssssllk_____kkskk_",
		"__________ksseessseellk____ksksksk", "__________ksseessseellk____ksksksk", "___________ksssssssllk_____ksksksk",
		"___________ksssssssllk_____ksssssk", "____________kssgggllk______ksssssk", "____________ksssssllk______ksssssk",
		"____________kklllllkk_____kssssssk", "___________kllgggggmmk_____ksssssk", "__________kllgggggggmmk_____klllk_",
		"______kkkkllgggggggggmmkkkkklllk__", "_____klllmlgggggggggggmmgggklllk__", "_____klllmlgggggggggggmmgggklllk__",
		"_____klllmlgggggggggggmmgggklllk__", "_____klllmlgggggggggggmmkggglllk__", "_____klllmlgggggggggggmmkgglllk___",
		"_____klllmlgggggggggggmmkgggggk___", "_____klllmgggggggggggggmmkggggk___", "_____klllmgggggggggggggmmkggggk___",
		"_____klllmgggggggggggggmmkggggk___", "_____klllmgggggggggggggmmkkkkk____", "_____klllmgggggggggggggmmk________",
		"_____klllmgggggggggggggmmk________", "_____klllmgggggggggggggmmk________", "_____klllmgggggggggggggmmk________",
		"_____klllmgggggggggggggmmk________", "_____ksssmgggggggggggggmmk________", "_____ksssmgggggggggggggmmk________",
		"_____ksssmgggggggggggggmmk________", "_____ksssmgggggggggggggmmk________", "_____ksssmgggggggggggggmmk________",
		"_____ksssmgggggggggggggmmk________", "_____ksssmggggmggggggggmmk________", "_____kssllggggmggggggggmmk________",
		"______kkllggggmggggggggmmk________", "______kllgggggmgggggggggmmk_______", "______kllgggggmgggggggggmmk_______",
		"______kllgggggmgggggggggmmk_______", "______kllgggggmgggggggggmmk_______", "______kllgggggmgggggggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______",
		"_____kllggmgggmggggmgggggmmk______", "_____kllggmgggmggggmgggggmmk______", "_____kllggmgggmggggmgggggmmk______",
		"_____kllggmgggmggggmgggggmmk______", "_____kllggmgggmggggmgggggmmk______", "_____kllggmgggmggggmgggggmmk______",
		"_____kllggmgggmggggmgggggmmk______", "_____kllggmgggmggggmgggggmmk______", "______klkgmkgkmgkgkmgkgkgmk_______",
		"_______k_kkggmkk_kggmkk_kk________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "_________kggggk__kggggk___________", "__________kkkk____kkkk____________",
	],
	&"subject_bob": [
		"_____________kkkkkkk______________", "____________kdmmddddk_____________", "__________kkkdmmddddkkk___________",
		"_________kddmmdddddddkkk__________", "_________kddmmdddddddkkk__________", "_________kddmmdddddddkkk__________",
		"_________kddsssssssslkkk__________", "_________kddsssssssslkkk__________", "_________kddseessseelkkk__________",
		"_________kddseessseelkkk__________", "_________kddsssssssllkkk__________", "_________kddsssssssllkkk__________",
		"_________kddkssgggllkkkk__________", "_________kddksssssllkkkk__________", "__________kk_klllllk_kk___________",
		"____________kllgggmmk_____________", "___________kllgggggmmk____________", "________kkkllgggggggmmkkk_________",
		"_______klllmgggggggggmgggk________", "_______klllmlgggggggmmgggk________", "_______klllmlgggggggmmgggk________",
		"_______klllmgggggggggmgggk________", "_______klllmgggggggggmgggk________", "_______klllmgggggggggmgggk________",
		"_______klllmgggggggggmgggk________", "_______klllmgggggggggmgggk________", "_______klllmgggggggggmgggk________",
		"_______klllmgggggggggmgggk________", "_______klllmgggggggggmgggk________", "_______klllmgggggggggmgggk________",
		"_______klllmgggggggggmgggk________", "_______klllmgggggggggmgggk________", "_______klllmgggggggggmgggk________",
		"_______ksssmgggggggggmlllk________", "_______ksssmgggggggggmlllk________", "_______ksssmggmggggggmlllk________",
		"_______ksssmggmggggggmlllk________", "_______ksssmggmggggggmlllk________", "_______ksssmggmggggggmlllk________",
		"_______ksssmggmggggggmlllk________", "_______ksslgggmgggggggmllk________", "________kllggmmggggmggmmk_________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "______kllggmggmggggmggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______klkggkgkmgkgkmgkgkmmk_______", "_______k_kkggmkk_kggmkk_kk________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"_________kggggk__kggggk___________", "__________kkkk____kkkk____________",
	],
	&"subject_bowed": [
		"__________________________________", "__________________________________", "__________________________________",
		"__________________________________", "__________________________________", "______________kkkkkkk_____________",
		"____________kkdmmddddkk___________", "___________kdkdmmddddkkk__________", "___________kdmmdddddddkk__________",
		"___________kdmmdddddddkk__________", "___________kdmmdddddddkk__________", "___________kdsssssssslkk__________",
		"___________kdsssssssslkk__________", "___________ksssssssssllk__________", "___________ksseessseellk__________",
		"____________ksggsssgglk___________", "____________ksssssssllk___________", "_____________ksssssllk____________",
		"____________klssgggllmk___________", "________kkkkllgggggggmmkkkk_______", "_______klllmlgggggggggmmgggk______",
		"_______klllmlgggggggggmmgggk______", "_______klllmlgggggggggmmgggk______", "_______klllmlgggggggggmmgggk______",
		"_______klllmlgggggggggmmgggk______", "_______klllmgggggggggggmgggk______", "_______klllmgggggggggggmgggk______",
		"_______klllmgggggggggggmgggk______", "_______klllmgggggggggggmgggk______", "_______klllmgggggggggggmgggk______",
		"_______klllmgggggggggggmgggk______", "_______klllmgggggggggggmgggk______", "_______klllmgggggggggggmgggk______",
		"_______klllmgggggggggggmgggk______", "_______klllmgggggggggggmgggk______", "_______ksssmgggggggggggmlllk______",
		"_______ksssmgggggggggggmlllk______", "_______ksssmgggmgggggggmlllk______", "_______ksssmgggmgggggggmlllk______",
		"______ksssmgggmgggggggmlllk_______", "______ksssmgggmgggggggmlllk_______", "______ksssmgggmgggggggmlllk_______",
		"______ksslggggmggggggggmllk_______", "_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "______kllggmggmggggmggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______",
		"______klkggkgkmgkgkmgkgkmmk_______", "_______k_kkggmkk_kggmkk_kk________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"_________kggggk__kggggk___________", "__________kkkk____kkkk____________",
	],
	&"subject_back": [
		"_____________kkkkkkk______________", "____________kmdmddddk_____________", "____________kmdmddddk_____________",
		"___________kmdmddddddk____________", "__________kmdmddddddddk___________", "__________kmdmddddddddk___________",
		"__________kmdmddddddddk___________", "__________kmdmddddddddk___________", "__________kmdmddddddddk___________",
		"__________kmdmddddddddk___________", "__________kmdmddddddddk___________", "__________kmdmddddddddk___________",
		"__________kmdmddddddddk___________", "___________kksssssllkk____________", "_____________klllllk______________",
		"____________kllgggmmk_____________", "___________kllgggggmmk____________", "_______kkkkllgggggggmmkkkk________",
		"______klllmlgggggggggmmgggk_______", "______klllmlgggggggggmmgggk_______", "______klllmlgggggggggmmgggk_______",
		"______klllmlgggggggggmmgggk_______", "______klllmlgggggggggmmgggk_______", "______klllmgggggggggggmgggk_______",
		"______klllmgggggggggggmgggk_______", "______klllmgggggggggggmgggk_______", "______klllmgggggggggggmgggk_______",
		"______klllmgggggggggggmgggk_______", "______klllmgggggggggggmgggk_______", "______klllmgggggggggggmgggk_______",
		"______klllmgggggggggggmgggk_______", "______klllmgggggggggggmgggk_______", "______klllmgggggggggggmgggk_______",
		"______ksssmgggggggggggmlllk_______", "______ksssmgggggggggggmlllk_______", "______ksssmgggggggggggmlllk_______",
		"______ksssmgggmgggggggmlllk_______", "______ksssmgggmgggggggmlllk_______", "______ksssmgggmgggggggmlllk_______",
		"______ksssmgggmgggggggmlllk_______", "______ksslggggmggggggggmllk_______", "_______kllggggmggggggggmmk________",
		"_______kllggggmggggggggmmk________", "_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________",
		"_______kllggmgmggggmgggmmk________", "_______kllggmgmggggmgggmmk________", "______kllggmggmggggmggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______",
		"______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______", "______kllggmggmggggmggggmmk_______",
		"_______klgkmkgmkgkgmkgkgmk________", "________kkkggmk_kkggmk_kk_________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "__________kggmk__kggmk____________",
		"__________kggmk__kggmk____________", "__________kggmk__kggmk____________", "_________kggggk__kggggk___________",
		"__________kkkk____kkkk____________",
	],
	&"later_visitor": [
		"_____________kkkkkkk______________", "___________kkdmmddddkk____________", "__________kdkdmmddddkkk___________",
		"__________kdmmdddddddkk___________", "__________kdmmdddddddkk___________", "__________kdmmdddddddkk___________",
		"__________kdsssssssslkk___________", "__________kdsssssssslkk___________", "__________ksseessseellk___________",
		"__________ksseessseellk___________", "___________ksssssssllk____________", "___________ksssssssllk____________",
		"____________kssgggllk_____________", "____________ksssssllk_____________", "_____________klllllk______________",
		"____________kggmmmddk_____________", "___________kggmmmmmddk____________", "_______kkkkggmmmmmmmddkkkk________",
		"______kgggdgmmmmmmmmmddmmmk_______", "______kgggdgmmmmmmmmmddmmmk_______", "______kgggdgmmmmmmmmmddmmmk_______",
		"______kgggdgmmmmmmmmmddmmmk_______", "______kgggdgmmmmmmmmmddmmmk_______", "______kgggdmmmmmmmmmmmdmmmk_______",
		"______kgggdmmmmmmmmmmmdmmmk_______", "______kgggdmmmmmmmmmmmdmmmk_______", "______kgggdmmmmmmmmmmmdmmmk_______",
		"______kgggdmmmmmmmmmmmdmmmk_______", "______kgggdmmmmmmmmmmmdmmmk_______", "______kgggdmmmmmmmmmmmdmmmk_______",
		"______kgggdmmmmmmmmmmmdmmmk_______", "______kgggdmmmmmmmmmmmdmmmk_______", "______kgggdmmmmmmmmmmmdmmmk_______",
		"______ksssdmmmmmmmmmmmdlllk_______", "______ksssdmmmmmmmmmmmdlllk_______", "______ksssdmmmmmmmmmmmdlllk_______",
		"______ksssdmmmdmmmmmmmdlllk_______", "______ksssdmmmdmmmmmmmdlllk_______", "______ksssdmmmdmmmmmmmdlllk_______",
		"______ksssdmmmdmmmmmmmdlllk_______", "______kssgmmmmdmmmmmmmmdllkkkkkk__", "_______kggmmmmdmmmmmmgggggggggggk_",
		"_______kggmmmmdmmmmmmdddddddddddk_", "_______kggmmdmdmmmmdmdddddddddddk_", "_______kggmmdmdmmmmdmdddddddddddk_",
		"_______kggmmdmdmmmmdmdddddddddddk_", "_______kggmmdmdmmmmdmdddddddddddk_", "_______kggmmdmdmmmmdmdddddddddddk_",
		"_______kggmmdmdmmmmdmdddddddddddk_", "_______kggmmdmdmmmmdmdddddddddddk_", "_______kggmmdmdmmmmdmdddddddddddk_",
		"_______kggmmdmdmmmmdmmmddkkkkkkk__", "_______kggmmdmdmmmmdmmmddk________", "______kggmmdmmdmmmmdmmmmddk_______",
		"______kggmmdmmdmmmmdmmmmddk_______", "______kggmmdmmdmmmmdmmmmddk_______", "______kggmmdmmdmmmmdmmmmddk_______",
		"______kggmmdmmdmmmmdmmmmddk_______", "______kggmmdmmdmmmmdmmmmddk_______", "______kggmmdmmdmmmmdmmmmddk_______",
		"_______kgkmdkmkmmkmkmmkmkdk_______", "________k_kmmdkkkkmmdk_k_k________", "__________kmmdk__kmmdk____________",
		"__________kmmdk__kmmdk____________", "__________kmmdk__kmmdk____________", "__________kmmdk__kmmdk____________",
		"__________kmmdk__kmmdk____________", "__________kmmdk__kmmdk____________", "__________kmmdk__kmmdk____________",
		"__________kmmdk__kmmdk____________", "__________kmmdk__kmmdk____________", "__________kmmdk__kmmdk____________",
		"__________kmmdk__kmmdk____________", "__________kmmdk__kmmdk____________", "__________kmmdk__kmmdk____________",
		"_________kkkkkk__kkkkkk___________", "__________kkkk____kkkk____________",
	],
}

static var _cache: Dictionary = {}


static func texture(kind: StringName) -> Texture2D:
	if _cache.has(kind):
		return _cache[kind]
	var rows: Array = ROWS.get(kind, [])
	if rows.is_empty():
		return null
	var image := Image.create(String(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		var row := String(rows[y])
		for x in row.length():
			if row[x] != "_":
				image.set_pixel(x, y, PALETTE[row[x]])
	_cache[kind] = ImageTexture.create_from_image(image)
	return _cache[kind]
