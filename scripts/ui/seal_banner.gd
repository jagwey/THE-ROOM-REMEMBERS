extends Control
## Kart kuyruğu bölge başlığıyla ortaktır.
const RegionCard := preload("res://scripts/ui/region_title_card.gd")
const TitleCardStyle := preload("res://scripts/ui/title_card_style.gd")
const GROUP := "seal_banner"


static func show_banner(title: String, sub: String) -> void:
	var lane := RegionCard.lane()
	if not lane:
		return
	var banner := new()
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_to_group(GROUP)
	banner.set_meta(&"title", title)
	var box := Control.new()
	box.name = "BannerBox"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var parts := TitleCardStyle.build(box, RegionCard.WIDTH, RegionCard.HEIGHT, Palette.CRIMSON)
	(parts["title"] as Label).text = title
	(parts["sub"] as Label).text = sub
	lane.call_deferred("enqueue", banner)
