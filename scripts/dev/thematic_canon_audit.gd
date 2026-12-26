extends SceneTree
## Sürekli Tema & Hikâye Kanon Denetimi — ENEMY_LORE_ART_BIBLE.md, 9 Parçalanmış Ruh,
## animasyon sözleşmeleri ve piksel/palet/hizalama kuralları.
## Çalıştır: TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/thematic_canon_audit.gd

const BIBLE_PATH := "res://docs/specs/ENEMY_LORE_ART_BIBLE.md"
const ENEMY_DIR := "res://assets/characters/enemies"
const ENEMY_SPECIES: Array[String] = ["crawler", "whisper", "warden"]
const ENEMY_ANIMS: Array[StringName] = [&"idle", &"run", &"telegraph", &"attack", &"hurt", &"death"]
const ENEMY_LOOP_ANIMS: Array[StringName] = [&"idle", &"run"]
const ENEMY_MIN_FRAMES := {
	&"idle": 4,
	&"run": 4,
	&"telegraph": 2,
	&"attack": 3,
	&"hurt": 2,
	&"death": 3,
}
const ENEMY_PROPS: Array[String] = [
	"res://assets/props/soul_telegraph_rune.png",
	"res://assets/props/warden_shield.png",
]
const CANON_SOUL_ROOMS := {
	"library_hall": 2,
	"experiment_quarantine": 3,
	"experiment_authority": 2,
}
const NOROI_ANIMS: Array[StringName] = [
	&"idle", &"walk", &"run", &"jump", &"fall", &"land",
	&"attack", &"attack2", &"attack3", &"dash",
	&"hurt", &"death", &"soul_cast", &"interact", &"push",
	&"carry_idle", &"carry_run", &"carry_dash",
	&"carry_jump", &"carry_fall", &"carry_land",
]
const KEEPER_ANIMS: Array[StringName] = [
	&"observe", &"walk", &"attack", &"grieve", &"talk",
	&"warn", &"dash", &"flower", &"disappear", &"human_idle",
]
const X_ANIMS: Array[StringName] = [&"idle", &"walk", &"reach", &"vanish"]

const CELL_SIZE := 96
const MAX_NEON_RATIO := 0.015
const MAX_PROP_NEON_RATIO := 0.05
const NEON_SAT := 0.72
const NEON_VAL := 0.72

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("THEMATIC_CANON ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _run() -> void:
	_check_art_bible()
	_check_soul_manager_canon()
	_check_enemy_assets_and_pixels()
	_check_enemy_props()
	_check_core_characters()
	print("THEMATIC_CANON_AUDIT failures=%d" % failures)
	quit(1 if failures > 0 else 0)


func _check_art_bible() -> void:
	var exists := FileAccess.file_exists(BIBLE_PATH)
	check(exists, "art bible exists: %s" % BIBLE_PATH)
	if not exists:
		return
	var text := FileAccess.get_file_as_string(BIBLE_PATH)
	for token in [
		"Sürünen", "Fısıltı", "Kopuk Bekçi",
		"crawler", "whisper", "warden",
		"1927", "03:14", "#221B27", "#7E2D3A", "#E1D3D1",
		"YASAK", "şövalye", "halberd",
	]:
		check(text.contains(token), "art bible defines '%s'" % token)


func _check_soul_manager_canon() -> void:
	var sm_script: Variant = load("res://scripts/autoload/soul_manager.gd")
	var rm_script: Variant = load("res://scripts/autoload/room_manager.gd")
	var se_script: Variant = load("res://scripts/world/soul_enemy.gd")
	check(sm_script != null and rm_script != null and se_script != null, "loaded SoulManager, RoomManager, SoulEnemy scripts")
	if sm_script == null or rm_script == null or se_script == null:
		return

	var souls: Dictionary = sm_script.SOULS
	var room_order: PackedStringArray = rm_script.ROOM_ORDER
	var enemy_kinds_var: Variant = se_script.get("KINDS")
	var enemy_kinds: Dictionary = enemy_kinds_var if enemy_kinds_var is Dictionary else {}

	var kind_keys := enemy_kinds.keys()
	var kinds_exact := kind_keys.size() == ENEMY_SPECIES.size()
	for sp in ENEMY_SPECIES:
		kinds_exact = kinds_exact and enemy_kinds.has(sp)
	check(kinds_exact, "SoulEnemy.KINDS matches canonical 3 species %s" % str(kind_keys))

	check(souls.size() == CANON_SOUL_ROOMS.size(), "SoulManager.SOULS covers exact 3 canonical rooms (Paket B+) (%d)" % souls.size())
	var total := 0
	var seen_ids := {}
	var bad_rooms: Array[String] = []
	var bad_species: Array[String] = []
	var dup_ids: Array[String] = []
	for rid_var in souls.keys():
		var rid := String(rid_var)
		if not room_order.has(rid) or not CANON_SOUL_ROOMS.has(rid):
			bad_rooms.append(rid)
		var entries: Array = souls[rid_var]
		if CANON_SOUL_ROOMS.has(rid):
			check(entries.size() == int(CANON_SOUL_ROOMS[rid]), "room %s soul count=%d (expected %d)" % [rid, entries.size(), int(CANON_SOUL_ROOMS[rid])])
		for entry in entries:
			total += 1
			var sid := String(entry.get("id", ""))
			var kind := String(entry.get("kind", ""))
			if sid == "" or seen_ids.has(sid):
				dup_ids.append(sid)
			seen_ids[sid] = true
			if not (kind in ENEMY_SPECIES):
				bad_species.append("%s:%s" % [sid, kind])
	check(total == 7, "SoulManager.SOULS total optional Shattered Souls == 7 (Paket B+) (got %d)" % total)
	check(bad_rooms.is_empty(), "all SoulManager rooms are valid canonical rooms %s" % str(bad_rooms))
	check(bad_species.is_empty(), "all SoulManager spawns use only canonical species %s" % str(bad_species))
	check(dup_ids.is_empty(), "all SoulManager soul IDs are unique %s" % str(dup_ids))


func _check_enemy_assets_and_pixels() -> void:
	for kind in ENEMY_SPECIES:
		var tres_path := "%s/%s.tres" % [ENEMY_DIR, kind]
		var sheet_path := "%s/%s_sheet.png" % [ENEMY_DIR, kind]
		var tres_ok := FileAccess.file_exists(tres_path)
		var sheet_ok := FileAccess.file_exists(sheet_path)
		check(tres_ok, "enemy SpriteFrames exists: %s" % tres_path)
		check(sheet_ok, "enemy spritesheet exists: %s" % sheet_path)

		var regions_by_anim := {}
		if tres_ok:
			var frames := load(tres_path) as SpriteFrames
			check(frames != null, "enemy SpriteFrames loads: %s" % tres_path)
			if frames != null:
				for anim in ENEMY_ANIMS:
					var has_anim := frames.has_animation(anim)
					check(has_anim, "%s.tres has animation '%s'" % [kind, String(anim)])
					if not has_anim:
						continue
					var count := frames.get_frame_count(anim)
					var min_f := int(ENEMY_MIN_FRAMES[anim])
					check(count >= min_f, "%s.%s frame_count=%d (>= %d)" % [kind, String(anim), count, min_f])
					var want_loop := anim in ENEMY_LOOP_ANIMS
					check(frames.get_animation_loop(anim) == want_loop, "%s.%s loop=%s (expected %s)" % [kind, String(anim), str(frames.get_animation_loop(anim)), str(want_loop)])
					var anim_regions: Array[Rect2i] = []
					var all_96 := true
					for i in count:
						var tex := frames.get_frame_texture(anim, i)
						if tex is AtlasTexture:
							var r: Rect2 = (tex as AtlasTexture).region
							if not (is_equal_approx(r.size.x, CELL_SIZE) and is_equal_approx(r.size.y, CELL_SIZE)):
								all_96 = false
							anim_regions.append(Rect2i(int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)))
						elif tex != null:
							var sz := tex.get_size()
							if not (is_equal_approx(sz.x, CELL_SIZE) and is_equal_approx(sz.y, CELL_SIZE)):
								all_96 = false
						else:
							all_96 = false
					check(all_96, "%s.%s all frames are %dx%d" % [kind, String(anim), CELL_SIZE, CELL_SIZE])
					regions_by_anim[anim] = anim_regions

		if sheet_ok:
			_inspect_enemy_sheet(kind, sheet_path, regions_by_anim)


func _inspect_enemy_sheet(kind: String, sheet_path: String, regions_by_anim: Dictionary) -> void:
	var img := _load_raw_image(sheet_path)
	check(img != null, "%s sheet raw Image loads" % kind)
	if img == null:
		return
	var w := img.get_width()
	var h := img.get_height()
	check(w >= 576 and h >= 576 and (w % CELL_SIZE == 0) and (h % CELL_SIZE == 0),
		"%s sheet dimensions %dx%d valid 96x96 grid" % [kind, w, h])

	var stats := _scan_image_pixels(img)
	var opaque := int(stats["opaque"])
	var semi := int(stats["semi"])
	var neon := int(stats["neon"])
	var neon_ratio := float(neon) / float(maxi(1, opaque))
	check(opaque > 1000, "%s sheet has substantial opaque content (%d px)" % [kind, opaque])
	check(semi == 0, "%s sheet has 0 semi-transparent pixels (got %d)" % [kind, semi])
	check(neon_ratio <= MAX_NEON_RATIO, "%s sheet neon pixel ratio %.4f <= %.3f (neon=%d/%d)" % [kind, neon_ratio, MAX_NEON_RATIO, neon, opaque])

	## Frame-level non-empty + bottom alignment + species silhouette scale checks.
	var empty_frames: Array[String] = []
	var bad_align: Array[String] = []
	var idle0_height := -1
	var frames_checked := 0
	for anim in ENEMY_ANIMS:
		var regs: Array = regions_by_anim.get(anim, [])
		for idx in regs.size():
			frames_checked += 1
			var rect: Rect2i = regs[idx]
			if rect.position.x < 0 or rect.position.y < 0 or rect.end.x > w or rect.end.y > h:
				empty_frames.append("%s[%d]:oob" % [String(anim), idx])
				continue
			var fstats := _scan_frame_bounds(img, rect)
			var f_opaque := int(fstats["opaque"])
			var min_y := int(fstats["min_y"])
			var max_y := int(fstats["max_y"])
			if f_opaque < 50:
				empty_frames.append("%s[%d]:%dpx" % [String(anim), idx, f_opaque])
				continue
			if anim == &"idle" and idx == 0:
				idle0_height = max_y - min_y + 1
			if anim == &"death":
				continue
			if kind == "whisper":
				if max_y > 87 or max_y < 70:
					bad_align.append("%s[%d]:bottom=%d" % [String(anim), idx, max_y])
			else:
				if max_y < 89 or max_y > 93:
					bad_align.append("%s[%d]:bottom=%d" % [String(anim), idx, max_y])
	check(frames_checked > 0 and empty_frames.is_empty(), "%s all animation frames non-empty (checked=%d bad=%s)" % [kind, frames_checked, str(empty_frames)])
	check(frames_checked > 0 and bad_align.is_empty(), "%s frame bottom alignment valid (grounded=89..93 / whisper=70..87, checked=%d bad=%s)" % [kind, frames_checked, str(bad_align)])
	if frames_checked > 0:
		if kind == "crawler":
			check(idle0_height > 0 and idle0_height <= 58, "crawler crouched height=%dpx (<= 58px vs Noroi 74px)" % idle0_height)
		elif kind == "warden":
			check(idle0_height >= 72, "warden imposing height=%dpx (>= 72px)" % idle0_height)
		elif kind == "whisper":
			check(idle0_height >= 42 and idle0_height <= 68, "whisper shroud height=%dpx (42..68px)" % idle0_height)


func _check_enemy_props() -> void:
	for p in ENEMY_PROPS:
		var exists := FileAccess.file_exists(p)
		check(exists, "enemy prop exists: %s" % p)
		if not exists:
			continue
		var img := _load_raw_image(p)
		check(img != null, "enemy prop Image loads: %s" % p)
		if img == null:
			continue
		var stats := _scan_image_pixels(img)
		var opaque := int(stats["opaque"])
		var semi := int(stats["semi"])
		var neon := int(stats["neon"])
		var neon_ratio := float(neon) / float(maxi(1, opaque))
		check(opaque > 20, "prop %s non-empty (%d opaque px)" % [p.get_file(), opaque])
		check(semi == 0, "prop %s has 0 semi-transparent pixels (got %d)" % [p.get_file(), semi])
		check(neon_ratio <= MAX_PROP_NEON_RATIO, "prop %s neon ratio %.4f <= %.2f" % [p.get_file(), neon_ratio, MAX_PROP_NEON_RATIO])


func _check_core_characters() -> void:
	## Noroi (21 animations)
	var noroi_path := "res://assets/characters/noroi.tres"
	var noroi_frames := load(noroi_path) as SpriteFrames
	check(noroi_frames != null, "noroi.tres loads as SpriteFrames")
	if noroi_frames != null:
		var n_ok := noroi_frames.get_animation_names().size() == NOROI_ANIMS.size()
		var missing_n: Array[String] = []
		for a in NOROI_ANIMS:
			if not noroi_frames.has_animation(a) or noroi_frames.get_frame_count(a) <= 0:
				n_ok = false
				missing_n.append(String(a))
		check(n_ok, "noroi.tres has all 21 canonical animations (total=%d missing=%s)" % [noroi_frames.get_animation_names().size(), str(missing_n)])

	## Shilda / Keeper (10 animations + pixel discipline)
	var keeper_path := "res://assets/characters/keeper.tres"
	var keeper_frames := load(keeper_path) as SpriteFrames
	check(keeper_frames != null, "keeper.tres loads as SpriteFrames")
	if keeper_frames != null:
		var k_ok := keeper_frames.get_animation_names().size() == KEEPER_ANIMS.size()
		var missing_k: Array[String] = []
		for a in KEEPER_ANIMS:
			if not keeper_frames.has_animation(a) or keeper_frames.get_frame_count(a) <= 0:
				k_ok = false
				missing_k.append(String(a))
		check(k_ok, "keeper.tres has all 10 canonical animations (total=%d missing=%s)" % [keeper_frames.get_animation_names().size(), str(missing_k)])
	var keeper_sheet := "res://assets/characters/keeper_sheet.png"
	var k_img := _load_raw_image(keeper_sheet)
	if k_img != null:
		var ks := _scan_image_pixels(k_img)
		check(int(ks["semi"]) == 0, "keeper_sheet.png has 0 semi-transparent pixels (got %d)" % int(ks["semi"]))

	## Kurucu X (final_x_actor.gd + x_sheet.png)
	var x_script: Variant = load("res://scripts/story/final_x_actor.gd")
	check(x_script != null, "final_x_actor.gd loads")
	if x_script != null:
		var x_anims: Dictionary = x_script.ANIMS
		var x_ok := x_anims.size() == X_ANIMS.size()
		var missing_x: Array[String] = []
		for a in X_ANIMS:
			if not x_anims.has(a):
				x_ok = false
				missing_x.append(String(a))
		check(x_ok, "final_x_actor.gd defines all 4 canonical animations (missing=%s)" % str(missing_x))
		var x_sheet := String(x_script.SHEET_PATH)
		check(FileAccess.file_exists(x_sheet), "x_sheet exists: %s" % x_sheet)
		var x_img := _load_raw_image(x_sheet)
		if x_img != null:
			var xs := _scan_image_pixels(x_img)
			var x_neon := float(int(xs["neon"])) / float(maxi(1, int(xs["opaque"])))
			check(int(xs["semi"]) == 0, "x_sheet.png has 0 semi-transparent pixels (got %d)" % int(xs["semi"]))
			check(x_neon <= MAX_NEON_RATIO, "x_sheet.png neon ratio %.4f <= %.3f" % [x_neon, MAX_NEON_RATIO])


func _load_raw_image(res_path: String) -> Image:
	var abs_path := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		return null
	var img := Image.new()
	var err := img.load(abs_path)
	return img if err == OK else null


func _scan_image_pixels(img: Image) -> Dictionary:
	var w := img.get_width()
	var h := img.get_height()
	var opaque := 0
	var semi := 0
	var neon := 0
	for y in h:
		for x in w:
			var px := img.get_pixel(x, y)
			var a8 := px.a8
			if a8 == 0:
				continue
			if a8 < 255:
				semi += 1
			else:
				opaque += 1
			if px.s > NEON_SAT and px.v > NEON_VAL:
				neon += 1
	return {"opaque": opaque, "semi": semi, "neon": neon}


func _scan_frame_bounds(img: Image, rect: Rect2i) -> Dictionary:
	var opaque := 0
	var min_y := rect.size.y
	var max_y := -1
	for ly in rect.size.y:
		var y := rect.position.y + ly
		for lx in rect.size.x:
			var x := rect.position.x + lx
			if img.get_pixel(x, y).a8 > 0:
				opaque += 1
				if ly < min_y:
					min_y = ly
				if ly > max_y:
					max_y = ly
	return {"opaque": opaque, "min_y": min_y, "max_y": max_y}
