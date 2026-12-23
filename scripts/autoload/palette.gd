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
## Renk konuşmacıya sabittir, ruh haliyle değişmez: Noroi ve Shilda kırmızı, kalan herkes siyah.
const SPEAKER_RED := {
	"speaker": Color("#E8B4BE"),
	"body": Color("#EAE2E4"),
	"continue": Color("#D95B6E"),
	"outer_ring": Color("#C9A4AD"),
	"inner_ring": Color("#7E2D3A"),
	"border_tint": Color.WHITE,
}
const SPEAKER_BLACK := {
	"speaker": Color("#C9C2C6"),
	"body": Color("#E4DEE0"),
	"continue": Color("#9A9398"),
	"outer_ring": Color("#6E686C"),
	"inner_ring": Color("#2A272A"),
	"border_tint": Color.WHITE,
}
const SPEAKER_PALETTE := {
	&"noroi": SPEAKER_RED,
	&"noroi_sad": SPEAKER_RED,
	&"shilda": SPEAKER_RED,
	&"shilda_sad": SPEAKER_RED,
	&"shilda_stern": SPEAKER_RED,
	&"shilda_unknown": SPEAKER_BLACK,
	&"x_unknown": SPEAKER_BLACK,
	&"default": SPEAKER_BLACK,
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
