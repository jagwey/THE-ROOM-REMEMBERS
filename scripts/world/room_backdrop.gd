extends Node2D
## Boyalı oda duvarının tavan gölgesi, zemin katmanları ve balkona özgü manzara.

const FLOOR_Y := 288.0
const ROOM_H := 360.0

const SHARD := preload("res://assets/trr_refresh/mirrors/hanging_mirror_shard.png")

var width: float = 960.0
var tint: Color = Color(1, 1, 1, 1)
var balcony: bool = false
var show_shards := false
## Odaya özel ek çizim: &"" (yok), &"balcony", &"study", &"crypt", &"cistern".
var mode: StringName = &""


func setup(w: float, region_tint: Color, is_balcony: bool, hanging_shards: bool) -> void:
	width = maxf(w, 640.0)
	tint = region_tint
	balcony = is_balcony
	show_shards = hanging_shards
	queue_redraw()


static func _h(x: float, y: float) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233) * 43758.5453, 1.0)


func _tc(c: Color, a: float = 1.0) -> Color:
	return Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, a)


## İki merkezli sivri kemer noktaları (yay + yan duvarlar hariç); sol alt → tepe → sağ alt.
static func arch_points(cx: float, spring: float, a: float, h: float, n: int = 20) -> PackedVector2Array:
	var r := (a * a + h * h) / (2.0 * a)
	var pts := PackedVector2Array()
	var apex_l := atan2(-h, a - r)
	var apex_r := atan2(-h, r - a)
	var lc := Vector2(cx - a + r, spring)
	for i in n + 1:
		var t := lerpf(-PI, apex_l, float(i) / float(n))
		pts.append(lc + Vector2(cos(t), sin(t)) * r)
	var rc := Vector2(cx + a - r, spring)
	for i in n + 1:
		var t2 := lerpf(apex_r, 0.0, float(i) / float(n))
		pts.append(rc + Vector2(cos(t2), sin(t2)) * r)
	return pts


func _draw() -> void:
	# Sarnıç: tam boy boyalı duvarın üstüne yalnız ızgara/pas/damla dokusu.
	if mode == &"cistern":
		_draw_cistern_overlay()
		return
	_draw_ceiling()
	if show_shards:
		_draw_ceiling_accents(SHARD, Vector2(24, 51), 0.48)
	if balcony:
		_draw_balcony()
	elif mode == &"crypt":
		_draw_crypt_niches()
	_draw_floor()
	if mode == &"study":
		_draw_study()


## Tek sıra, geniş aralık: duvar illüstrasyonuna ve geçişlere görsel alan bırakır.
func _draw_ceiling_accents(texture: Texture2D, size: Vector2, opacity: float) -> void:
	var spacing := 320.0
	var left := floorf((spacing - size.x) * 0.5)
	var color := Color(1.0, 1.0, 1.0, opacity)
	for index in int(ceil(width / spacing)):
		var x := left + index * spacing
		if x + size.x <= width - 96.0:
			draw_texture_rect(texture, Rect2(Vector2(x, -2), size), false, color)


func _draw_ceiling() -> void:
	# Mimari ve taşıyıcılar far.png üzerinde birlikte kayar; burada yalnız ortam gölgesi var.
	var edge := Color(0.033, 0.023, 0.045, 0.45)
	var clear := Color(edge.r, edge.g, edge.b, 0.0)
	var corners := PackedVector2Array([Vector2.ZERO, Vector2(width, 0), Vector2(width, 60), Vector2(0, 60)])
	draw_polygon(corners, PackedColorArray([edge, edge, clear, clear]))


func _draw_floor() -> void:
	var w := width
	var base := _tc(Color(0.1, 0.085, 0.125), 1.0)
	## Duvar tabanı gölgesi (süpürgelik üstü).
	for i in 8:
		draw_rect(Rect2(0, 236.0 + float(i) * 5.0, w, 5.0), Color(0.02, 0.012, 0.035, 0.05 * float(i + 1)))
	## Süpürgelik: üst silme, gövde, alt gölge.
	var sk_top := _tc(Color(0.36, 0.31, 0.42), 1.0)
	var sk_mid := _tc(Color(0.2, 0.17, 0.235), 1.0)
	var sk_dk := _tc(Color(0.06, 0.045, 0.08), 1.0)
	draw_rect(Rect2(0, 270.0, w, 2.0), sk_top)
	draw_rect(Rect2(0, 272.0, w, 11.0), sk_mid)
	draw_rect(Rect2(0, 283.0, w, 5.0), sk_dk)
	var x := 0.0
	var i2 := 0
	while x < w:
		var seg := 40.0 + _h(float(i2), 3.0) * 40.0
		draw_rect(Rect2(x, 272.0, 1.0, 11.0), Color(sk_dk.r, sk_dk.g, sk_dk.b, 0.7))
		draw_rect(Rect2(x + 2.0, 274.0 + _h(float(i2), 9.0) * 4.0, seg * 0.35, 1.0), Color(sk_top.r, sk_top.g, sk_top.b, 0.25))
		x += seg
		i2 += 1
	## Zemin: koyu taban + üst taş şerit + perspektifli kaldırım taşı sıraları.
	draw_rect(Rect2(0, FLOOR_Y, w, ROOM_H - FLOOR_Y), base)
	var rows := [[FLOOR_Y, 10.0, 56.0], [FLOOR_Y + 10.0, 14.0, 72.0], [FLOOR_Y + 24.0, 20.0, 96.0], [FLOOR_Y + 44.0, 28.0, 128.0]]
	for ri in rows.size():
		var ry: float = rows[ri][0]
		var rh: float = rows[ri][1]
		var sw: float = rows[ri][2]
		var sx := -fposmod(float(ri) * 23.0, sw)
		var si := 0
		while sx < w:
			var wv := sw * (0.8 + 0.4 * _h(float(si), float(ri)))
			var shade := 0.82 + 0.28 * _h(float(si) + 7.0, float(ri) + 1.0)
			var c := Color(base.r * shade * 1.55, base.g * shade * 1.5, base.b * shade * 1.5, 1.0)
			draw_rect(Rect2(sx, ry, wv, rh), c)
			draw_rect(Rect2(sx, ry, wv, 1.0), Color(sk_top.r, sk_top.g, sk_top.b, 0.35))
			draw_rect(Rect2(sx + wv - 1.0, ry, 1.0, rh), sk_dk)
			sx += wv
			si += 1
		draw_rect(Rect2(0, ry + rh - 1.0, w, 1.0), sk_dk)
	## Üst taş şerit (y=288 çizgisi) — oyuncunun bastığı kenar.
	draw_rect(Rect2(0, FLOOR_Y, w, 2.0), sk_top)
	draw_rect(Rect2(0, FLOOR_Y + 2.0, w, 2.0), sk_mid)
	## Derinlik gölgesi: aşağı doğru kararır.
	var shade_pts := PackedVector2Array([Vector2(0, FLOOR_Y), Vector2(w, FLOOR_Y), Vector2(w, ROOM_H), Vector2(0, ROOM_H)])
	var shade_cols := PackedColorArray([Color(0.02, 0.012, 0.035, 0.0), Color(0.02, 0.012, 0.035, 0.0), Color(0.02, 0.012, 0.035, 0.78), Color(0.02, 0.012, 0.035, 0.78)])
	draw_polygon(shade_pts, shade_cols)


func _draw_balcony() -> void:
	var stone := _tc(Color(0.22, 0.19, 0.26), 1.0)
	var stone_hi := _tc(Color(0.4, 0.35, 0.46), 1.0)
	var stone_dk := _tc(Color(0.07, 0.055, 0.09), 1.0)
	var w := width
	## Tam genişlikte koyu taş arka duvar — dışarıda yıldız, ay veya şehir yok (kanon: yalnız karanlık boşluk ve sis).
	draw_rect(Rect2(0, 0, w, FLOOR_Y), _tc(Color(0.11, 0.09, 0.14), 1.0))
	_draw_block_courses(Rect2(0, 0, w, 244.0), 12.0, 28.0, stone_dk, stone_hi)
	var spring := 168.0
	var cxs := [w * 0.5 - 320.0, w * 0.5, w * 0.5 + 320.0]
	for cx in cxs:
		## Taş çerçeve (dış kemer) → dipsiz boşluk ve sis (iç kemer).
		var outer := arch_points(cx, spring, 138.0, 126.0, 22)
		outer.append(Vector2(cx + 138.0, 262.0))
		outer.append(Vector2(cx - 138.0, 262.0))
		draw_colored_polygon(outer, stone)
		var inner := arch_points(cx, spring, 124.0, 116.0, 22)
		var void_poly := PackedVector2Array(inner)
		void_poly.append(Vector2(cx + 124.0, 262.0))
		void_poly.append(Vector2(cx - 124.0, 262.0))
		var cols := PackedColorArray()
		for p in void_poly:
			var k := clampf((p.y - 42.0) / 220.0, 0.0, 1.0)
			cols.append(Color(0.02, 0.015, 0.038).lerp(Color(0.12, 0.095, 0.16), k * k))
		draw_polygon(void_poly, cols)
		## Aşağıdan yükselen katmanlı boşluk sisi (dış dünya/şehir yok).
		for mi in 5:
			var my: float = 204.0 + float(mi) * 12.0
			var ma: float = 0.045 + float(mi) * 0.028
			draw_rect(Rect2(cx - 122.0, my, 244.0, 14.0), Color(0.28, 0.22, 0.34, ma))
		## Gül pencere taş oyması kemere ve orta sütuna bağlı.
		var rose := Vector2(cx, spring - 64.0)
		var rose_r := 12.0
		draw_arc(rose, rose_r, 0.0, TAU, 20, stone, 3.0)
		draw_line(rose + Vector2(-rose_r, -2.0), Vector2(cx - 36.0, spring - 28.0), stone, 2.0)
		draw_line(rose + Vector2(rose_r, -2.0), Vector2(cx + 36.0, spring - 28.0), stone, 2.0)
		draw_line(rose + Vector2(0.0, -rose_r), Vector2(cx, spring - 96.0), stone, 2.0)
		var mull_top := rose.y + rose_r - 1.0
		draw_rect(Rect2(cx - 2.0, mull_top, 4.0, 262.0 - mull_top), stone)
		draw_polyline(inner, stone_hi, 1.0)
		draw_polyline(arch_points(cx, spring, 138.0, 126.0, 22), stone_dk, 1.0)
		## Kemer taşları (voussoir): dış ve iç yay arasında derz çizgileri + taş başına ton farkı.
		var outer_arc := arch_points(cx, spring, 138.0, 126.0, 22)
		for vi in range(1, inner.size() - 1, 3):
			var a_pt: Vector2 = inner[vi]
			var b_pt: Vector2 = outer_arc[vi]
			draw_line(a_pt.round(), b_pt.round(), stone_dk, 1.0)
			if _h(cx, float(vi)) > 0.55:
				var mid_pt := ((a_pt + b_pt) * 0.5).round()
				draw_rect(Rect2(mid_pt - Vector2(2, 1), Vector2(3, 2)), Color(stone_hi.r, stone_hi.g, stone_hi.b, 0.35))
		## Kemer ayakları: yan duvar taş sıraları.
		for side in [-1.0, 1.0]:
			var jx: float = cx + side * 131.0 - 7.0
			_draw_block_courses(Rect2(jx, spring, 14.0, 262.0 - spring), 9.0, 14.0, stone_dk, stone_hi)
		## Mermer çatlak + yosun pikselleri.
		for ci in 6:
			var px: float = floorf(cx - 120.0 + _h(cx, float(ci) + 40.0) * 240.0)
			var py: float = floorf(spring - 110.0 + _h(float(ci), cx) * 40.0)
			if _h(px, py) > 0.5:
				draw_rect(Rect2(px, py, 1.0, 3.0), stone_dk)
				draw_rect(Rect2(px + 1.0, py + 3.0, 1.0, 2.0), stone_dk)
	## Korkuluk: üst küpeşte, balusterler, alt kaide, pilastr.
	draw_rect(Rect2(0, 244.0, w, 6.0), stone_hi)
	draw_rect(Rect2(0, 250.0, w, 2.0), stone_dk)
	draw_rect(Rect2(0, 276.0, w, 12.0), stone)
	draw_rect(Rect2(0, 276.0, w, 2.0), stone_hi)
	## Küpeşte ve kaide taş derzleri.
	var jx2 := 0.0
	var ji := 0
	while jx2 < w:
		draw_rect(Rect2(jx2, 244.0, 1.0, 6.0), stone_dk)
		draw_rect(Rect2(jx2 + 9.0, 278.0, 1.0, 10.0), stone_dk)
		jx2 += 36.0 + floorf(_h(float(ji), 5.0) * 16.0)
		ji += 1
	var bx := 10.0
	var bi := 0
	while bx < w - 8.0:
		## Balusterler: şişkin gövde (vazo profili) + tek tük kırık olanlar.
		var broken := _h(float(bi), 17.0) > 0.9
		var bh := 14.0 if broken else 26.0
		draw_rect(Rect2(bx, 276.0 - bh, 4.0, bh), stone)
		if not broken:
			draw_rect(Rect2(bx - 1.0, 262.0, 6.0, 6.0), stone)
		draw_rect(Rect2(bx, 276.0 - bh, 1.0, bh), stone_hi)
		draw_rect(Rect2(bx + 3.0, 276.0 - bh, 1.0, bh), stone_dk)
		draw_rect(Rect2(bx + 1.0, 255.0, 2.0, 1.0), stone_dk)
		bx += 16.0
		bi += 1
	var pil := 0.0
	while pil <= w:
		draw_rect(Rect2(pil - 8.0, 236.0, 16.0, 52.0), stone)
		draw_rect(Rect2(pil - 8.0, 236.0, 3.0, 52.0), stone_hi)
		draw_rect(Rect2(pil - 10.0, 232.0, 20.0, 6.0), stone_hi)
		draw_rect(Rect2(pil + 5.0, 236.0, 3.0, 52.0), stone_dk)
		for py2 in [248.0, 262.0, 276.0]:
			draw_rect(Rect2(pil - 8.0, py2, 16.0, 1.0), stone_dk)
		pil += 240.0


## Pikselli taş sıraları: yatay harç + kaydırmalı dikey derzler + taş başına hafif ton farkı.
func _draw_block_courses(area: Rect2, course_h: float, block_w: float, mortar: Color, hi: Color) -> void:
	var row := 0
	var y := area.position.y
	while y < area.end.y:
		var h := minf(course_h, area.end.y - y)
		draw_rect(Rect2(area.position.x, y, area.size.x, 1.0), Color(mortar.r, mortar.g, mortar.b, 0.75))
		var x := area.position.x - (block_w * 0.5 if row % 2 == 1 else 0.0)
		var bi := 0
		while x < area.end.x:
			var bw := floorf(block_w * (0.75 + 0.5 * _h(float(bi), float(row) + area.position.x)))
			var x0 := maxf(x, area.position.x)
			var x1 := minf(x + bw, area.end.x)
			if x1 > x0:
				var k := _h(float(bi) + 3.0, float(row) + 11.0)
				if k > 0.66:
					draw_rect(Rect2(x0, y + 1.0, x1 - x0, h - 1.0), Color(hi.r, hi.g, hi.b, 0.07))
				elif k < 0.2:
					draw_rect(Rect2(x0, y + 1.0, x1 - x0, h - 1.0), Color(mortar.r, mortar.g, mortar.b, 0.18))
				if x > area.position.x:
					draw_rect(Rect2(x, y + 1.0, 1.0, h - 1.0), Color(mortar.r, mortar.g, mortar.b, 0.6))
			x += bw
			bi += 1
		y += course_h
		row += 1


## 02A Mezar Odası: yatak/kapsül yok — iki sıra gömü nişi (loculi), mühürlü kapaklar ve kemik solgunluğu.
func _draw_crypt_niches() -> void:
	## Boyalı duvarın önünde tek, alçak sıra: koyu, yarı saydam — kemerleri örtmez.
	var frame := _tc(Color(0.16, 0.15, 0.21), 0.62)
	var frame_hi := _tc(Color(0.3, 0.29, 0.38), 0.45)
	var hole := Color(0.02, 0.018, 0.035, 0.6)
	var slab := _tc(Color(0.2, 0.19, 0.25), 0.6)
	var bone := Color(Palette.IVORY.r, Palette.IVORY.g, Palette.IVORY.b, 0.28)
	var x := 110.0
	var ni := 0
	while x < width - 140.0:
		var y := 238.0
		draw_rect(Rect2(x - 2.0, y - 2.0, 26.0, 18.0), frame)
		draw_rect(Rect2(x - 2.0, y - 2.0, 26.0, 1.0), frame_hi)
		var k := _h(float(ni), 2.0)
		if k > 0.55:
			## Mühürlü kapak: taş levha, ortada sönük kızıl mum mühür.
			draw_rect(Rect2(x, y, 22.0, 14.0), slab)
			draw_rect(Rect2(x + 10.0, y + 6.0, 2.0, 2.0), Color(Palette.CRIMSON.r, Palette.CRIMSON.g, Palette.CRIMSON.b, 0.5))
		else:
			## Açık niş: karanlık oyuk + içte örtülü kemik silueti.
			draw_rect(Rect2(x, y, 22.0, 14.0), hole)
			if k > 0.2:
				draw_rect(Rect2(x + 3.0, y + 10.0, 16.0, 2.0), bone)
		x += 64.0 + floorf(_h(float(ni), 9.0) * 24.0)
		ni += 1


## 01A S.'nin Odası: kişisel çalışma/sığınak — sıcak mum halesi, ahşap lambri, kızıl kilim.
func _draw_study() -> void:
	var w := width
	## Duvardaki sıcak mum halesi (sabit, titreşimsiz; yumuşak katmanlar).
	for gx in [w * 0.28, w * 0.62]:
		for gi in 5:
			var r := 70.0 - float(gi) * 12.0
			draw_rect(Rect2(gx - r, 150.0 - r * 0.6, r * 2.0, r * 1.2), Color(0.95, 0.62, 0.32, 0.025))
	## Ahşap lambri: süpürgelik üstünde panel sırası.
	var wood := Color(0.24, 0.13, 0.11, 1.0)
	var wood_hi := Color(0.38, 0.22, 0.17, 1.0)
	var wood_dk := Color(0.1, 0.05, 0.05, 1.0)
	draw_rect(Rect2(0, 246.0, w, 24.0), wood)
	draw_rect(Rect2(0, 246.0, w, 2.0), wood_hi)
	var px := 6.0
	while px < w:
		draw_rect(Rect2(px, 251.0, 34.0, 15.0), wood_dk)
		draw_rect(Rect2(px + 1.0, 252.0, 32.0, 13.0), Color(wood.r * 1.15, wood.g * 1.1, wood.b * 1.1, 1.0))
		draw_rect(Rect2(px + 1.0, 252.0, 32.0, 1.0), wood_hi)
		px += 40.0
	## Kızıl kilim: zemin üst sırasında ince, kenarı fildişi saçaklı.
	var rug_l := w * 0.3
	var rug_r := w * 0.72
	var crim := Color(Palette.DARK_RED.r, Palette.DARK_RED.g, Palette.DARK_RED.b, 0.85)
	draw_rect(Rect2(rug_l, FLOOR_Y + 4.0, rug_r - rug_l, 6.0), crim)
	draw_rect(Rect2(rug_l, FLOOR_Y + 5.0, rug_r - rug_l, 1.0), Color(Palette.CRIMSON.r, Palette.CRIMSON.g, Palette.CRIMSON.b, 0.9))
	var fx := rug_l
	while fx < rug_r:
		draw_rect(Rect2(fx, FLOOR_Y + 10.0, 1.0, 2.0), Color(Palette.IVORY.r, Palette.IVORY.g, Palette.IVORY.b, 0.4))
		fx += 4.0


## 07A Sarnıç: boyalı duvarın kemerli nişlerine demir ızgara, boru üzerinde pas, harçtan sızan nem izleri.
func _draw_cistern_overlay() -> void:
	var iron := Color(0.09, 0.08, 0.11, 0.9)
	var iron_hi := Color(0.36, 0.33, 0.4, 0.7)
	var rust := Color(Palette.DARK_RED.r, Palette.DARK_RED.g, Palette.DARK_RED.b, 0.55)
	## Kemerli niş ızgaraları (duvar resmindeki üç pencere nişi: x 100-195, 310-410, 930-1025).
	for niche in [[104.0, 188.0], [316.0, 402.0], [936.0, 1020.0]]:
		var nx0: float = niche[0]
		var nx1: float = niche[1]
		var bxx := nx0 + 6.0
		while bxx < nx1 - 4.0:
			draw_rect(Rect2(bxx, 118.0, 2.0, 120.0), iron)
			draw_rect(Rect2(bxx, 118.0, 1.0, 120.0), iron_hi)
			if _h(bxx, 1.0) > 0.6:
				draw_rect(Rect2(bxx, 180.0 + floorf(_h(bxx, 2.0) * 40.0), 2.0, 3.0), rust)
			bxx += 12.0
		for by in [150.0, 206.0]:
			draw_rect(Rect2(nx0 + 2.0, by, nx1 - nx0 - 4.0, 3.0), iron)
			draw_rect(Rect2(nx0 + 2.0, by, nx1 - nx0 - 4.0, 1.0), iron_hi)
	## Boru üzerinde pas lekeleri ve kelepçeler (vektörel görünümü kırar).
	for cy in [112.0, 150.0, 196.0, 236.0]:
		draw_rect(Rect2(674.0, cy, 14.0, 3.0), iron)
		draw_rect(Rect2(674.0, cy, 14.0, 1.0), iron_hi)
	for ri in 18:
		var rx := 604.0 + floorf(_h(float(ri), 7.0) * 86.0)
		var ry := 98.0 + floorf(_h(7.0, float(ri)) * 150.0)
		draw_rect(Rect2(rx, ry, 2.0, 1.0), rust)
	## Nem izleri: harç çizgilerinden aşağı sızan koyu damlalar.
	var dx := 30.0
	var di := 0
	while dx < width - 20.0:
		var drip_len := 10.0 + floorf(_h(float(di), 3.0) * 26.0)
		var top := 250.0 + floorf(_h(3.0, float(di)) * 20.0)
		draw_rect(Rect2(dx, top, 1.0, drip_len), Color(0.02, 0.03, 0.04, 0.35))
		draw_rect(Rect2(dx, top + drip_len, 2.0, 1.0), Color(0.3, 0.42, 0.4, 0.25))
		dx += 34.0 + floorf(_h(float(di), 9.0) * 40.0)
		di += 1
