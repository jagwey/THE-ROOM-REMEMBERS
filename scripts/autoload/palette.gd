extends Node
## Moodboard paleti — void / stone / ivory / crimson.

const VOID := Color("#221B27")
const DEEP_STONE := Color("#322A39")
const STONE := Color("#493F51")
const PALE_LILAC := Color("#AB98A9")
const IVORY := Color("#E1D3D1")
const CRIMSON := Color("#7E2D3A")
const DARK_RED := Color("#521D29")

## Eklemeli UI / diyalog / oynanış odak token'ları (7 kanon sabit değişmez).
const PORTRAIT_BG := Color("#16111E")
const ROSE_BRONZE := Color("#D4B4A6")
const ROSE_BRONZE_DIM := Color("#9E7F78")
const SPECTRAL_SLATE := Color("#9EB0C9")
const CRIMSON_BRIGHT := Color("#D95B6E")
const SOLVED_SAGE := Color("#8FB59B")
## Yalnız yüksek kontrastlı oynanış/sistem odakları için (diyalog/madalyona sızmaz).
const ATTENTION := Color("#FFD180")

## Eski dağınık sabitler (yalnız henüz göçmemiş dış betikler için korunur; küresel takma ad YOK).
const GOLD := Color(1.0, 0.82, 0.5)
const GOLD_DIM := Color(0.78, 0.62, 0.3, 0.75)
const SHIELD_BLUE := Color(0.75, 0.85, 1.0, 0.65)
const SHIELD_BLUE_DOWN := Color(0.75, 0.85, 1.0, 0.12)
const SOLVED_GREEN := Color(0.6, 0.9, 0.7, 1.0)

## Konuşmacı bazlı diyalog ve madalyon renk kimliği (PortraitsLib.key_for anahtarlarıyla eşleşir).
const SPEAKER_PALETTE := {
	&"noroi": {
		"speaker": Color("#C8D4E3"),
		"body": Color("#EAE2E4"),
		"continue": Color("#9EB0C9"),
		"outer_ring": Color("#8E9EB8"),
		"inner_ring": Color("#495469"),
		"border_tint": Color.WHITE,
	},
	&"noroi_sad": {
		"speaker": Color("#B0BECE"),
		"body": Color("#EAE2E4"),
		"continue": Color("#8494AB"),
		"outer_ring": Color("#75849E"),
		"inner_ring": Color("#3B4354"),
		"border_tint": Color(0.88, 0.90, 0.96, 1.0),
	},
	&"shilda": {
		"speaker": Color("#E8B4BE"),
		"body": Color("#EAE2E4"),
		"continue": Color("#D95B6E"),
		"outer_ring": Color("#C9A4AD"),
		"inner_ring": Color("#7E2D3A"),
		"border_tint": Color.WHITE,
	},
	&"shilda_sad": {
		"speaker": Color("#D8B8C2"),
		"body": Color("#EAE2E4"),
		"continue": Color("#B87382"),
		"outer_ring": Color("#B08C98"),
		"inner_ring": Color("#6A3D4C"),
		"border_tint": Color(0.90, 0.92, 0.96, 1.0),
	},
	&"shilda_stern": {
		"speaker": Color("#E8B4BE"),
		"body": Color("#EAE2E4"),
		"continue": Color("#C9465C"),
		"outer_ring": Color("#D4B4A6"),
		"inner_ring": Color("#C9465C"),
		"border_tint": Color(1.04, 0.96, 0.98, 1.0),
	},
	&"shilda_unknown": {
		"speaker": Color("#C5B2D6"),
		"body": Color("#E2D9E6"),
		"continue": Color("#A593BA"),
		"outer_ring": Color("#9581AD"),
		"inner_ring": Color("#4D3F61"),
		"border_tint": Color.WHITE,
	},
	&"x_unknown": {
		"speaker": Color("#A8B5C2"),
		"body": Color("#D8DEE3"),
		"continue": Color("#8F9AA6"),
		"outer_ring": Color("#7C8894"),
		"inner_ring": Color("#3A414A"),
		"border_tint": Color.WHITE,
	},
	&"default": {
		"speaker": IVORY,
		"body": IVORY,
		"continue": Color("#9A8DA6"),
		"outer_ring": Color("#6E627A"),
		"inner_ring": Color("#362E40"),
		"border_tint": Color.WHITE,
	},
}


static func speaker_style(key: StringName) -> Dictionary:
	return SPEAKER_PALETTE.get(key, SPEAKER_PALETTE[&"default"])

## Sıra taşı ipuçları: renk körlüğü için hem ton hem parlaklık değişir.
## AN3-015: gotik taş/mücevher tonları; neon yok, komşu taşlar parlaklıkla da ayrışır.
const SEQUENCE_TINTS: Array[Color] = [
	Color("#C79A63"), # paslı kehribar
	Color("#6E7F94"), # küllü arduvaz
	Color("#7C8F78"), # soluk yosun
	Color("#9E3B4B"), # kan kırmızısı
	Color("#E1D3D1"), # fildişi
	Color("#8A7398"), # alacakaranlık moru
	Color("#A8765A"), # pas
	Color("#AB98A9"), # soluk lila
]
