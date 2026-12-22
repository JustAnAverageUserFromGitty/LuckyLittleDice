extends RefCounted
## Distortion art: Pip and the Five drawn at 5 levels, from cute to "too real".
## More pixels = more realistic = more uncomfortable (docs/blueprint.md, section 4d).
##   0 Cute      clean flat pixel art
##   1 Detailed  more pixels: big wet shine in the eyes, a seam on the body
##   2 Textured  shading, skin-like noise, real eyes (white, iris, pupil), teeth in the smile
##   3 Wrong     eyes drift apart, the smile is too wide, blotches
##   4 Real      (only in brief flashes) skin tones, veins in the eyes, lips and gums
## Only Pip and the friends change. The UI stays cute; the contrast is the horror.
## Research (horror-notes Part 2h): faces are most disturbing when realism is MISMATCHED (real eyes
## on a cartoon body), when a happy mouth has frightened eyes, and when proportions are off on a
## realistic face. The eyes draw the most attention, so they get the most detail.

const INK := Color("3d2a40")
const RES := [20, 34, 68, 68, 96]  # level 2+: one texture pixel per screen pixel on Pip: as fine as the game ever gets


## expr: normal, blink, happy, worried. features=false draws a blank face (an eroded friend).
static func face(base: Color, level: int, expr := "normal", features := true, blush := true, res_scale := 1.0, seed := 1) -> ImageTexture:
	level = clampi(level, 0, 4)
	var res := int(RES[level] * res_scale)
	var s := res / 20.0
	var im := Image.create_empty(res, res, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 31 + level
	var cx := res / 2.0 - 0.5
	var cy := res / 2.0
	var rad := res * 0.475
	var skin := base
	if level >= 4:
		skin = base.lerp(Color("e3b49b"), 0.55)
	elif level >= 3:
		skin = base.lerp(Color("e8bfae"), 0.25)
	var light := Vector3(-0.45, -0.55, 0.7).normalized()
	for y in res:
		for x in res:
			var px := x - cx
			var py := y - cy
			var dist := sqrt(px * px + py * py)
			if dist > rad:
				continue
			var col := skin
			if rad - dist < maxf(1.0, s * 0.9):
				col = Color("5a3a5e") if level < 4 else Color("4a2a2a")
			elif level <= 1:
				if y < cy - rad * 0.45:
					col = skin.lightened(0.35)
				if level == 1 and absf(px) < 0.6 and py < -rad * 0.55:
					col = skin.darkened(0.18)  # the seam
			else:
				var n := Vector3(px / rad, py / rad, 0.0)
				n.z = sqrt(maxf(0.0, 1.0 - n.x * n.x - n.y * n.y))
				var lam := clampf(n.dot(light), 0.0, 1.0)
				col = skin.darkened(0.38 * (1.0 - lam))
				col = col.lerp(Color.WHITE, pow(lam, 12.0) * 0.5)
				var grain := rng.randf_range(-0.035, 0.035) * (1.0 + level * 0.4)
				col = col.lightened(grain) if grain > 0.0 else col.darkened(-grain)
				# Blood under the skin: warmer and redder towards the edges, where it's thin.
				var edge := clampf(dist / rad, 0.0, 1.0)
				col = col.lerp(Color("c9606a"), pow(edge, 3.0) * (0.12 + 0.07 * level))
				if rng.randf() < 0.02 * level:
					col = col.darkened(0.09)  # pores
				if level >= 3 and rng.randf() < 0.012:
					col = col.darkened(0.15)  # blotches
			im.set_pixel(x, y, col)
	if level >= 3:
		_veins(im, s, rng, cx, cy, rad)
	if features:
		if level >= 3:
			_nose(im, s, level)
		_eyes(im, s, level, expr, rng)
		_mouth(im, s, level, expr)
		if blush:
			_blush(im, s, level)
	return ImageTexture.create_from_image(im)


static func _dot(im: Image, x: float, y: float, col: Color) -> void:
	var ix := int(round(x))
	var iy := int(round(y))
	if ix >= 0 and iy >= 0 and ix < im.get_width() and iy < im.get_height():
		im.set_pixel(ix, iy, col)


static func _ellipse(im: Image, cx: float, cy: float, rx: float, ry: float, col: Color) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var dx := (x - cx) / maxf(rx, 0.5)
			var dy := (y - cy) / maxf(ry, 0.5)
			if dx * dx + dy * dy <= 1.0:
				_dot(im, x, y, col)


static func _eyes(im: Image, s: float, level: int, expr: String, rng: RandomNumberGenerator) -> void:
	var ex := [6.5 * s, 12.5 * s]
	var ey := [9.0 * s, 9.0 * s]
	if level >= 3:
		ex[0] -= 1.3 * s  # drifting apart
		ex[1] += 1.6 * s
		ey[1] += 0.7 * s  # one eye a little lower
	var dark := Color("2b1d2e")
	for k in 2:
		var x: float = ex[k]
		var y: float = ey[k]
		if expr == "blink":
			for i in range(int(-1.0 * s), int(1.0 * s) + 1):
				_dot(im, x + i, y, dark)
			if level >= 1:
				_dot(im, x - 1.0 * s, y + 1, dark)  # lashes
				_dot(im, x + 1.0 * s, y + 1, dark)
			continue
		if level <= 1 and expr == "happy":
			for i in range(int(-1.0 * s), int(1.0 * s) + 1):
				_dot(im, x + i, y - (1.0 * s - absf(i)) * 0.5, dark)
			continue
		if level == 0:
			_ellipse(im, x, y, 0.6 * s, 0.9 * s, dark)
			_dot(im, x - 0.3 * s, y - 0.5 * s, Color.WHITE)
		elif level == 1:
			_ellipse(im, x, y, 0.85 * s, 1.15 * s, dark)
			_dot(im, x - 0.4 * s, y - 0.5 * s, Color.WHITE)
			_dot(im, x - 0.4 * s + 1, y - 0.5 * s, Color.WHITE)
			_dot(im, x + 0.4 * s, y + 0.5 * s, Color(1, 1, 1, 0.8))  # wet shine
		else:
			_real_eye(im, x, y, s, level, expr, rng, k)


## A real eye, on a cartoon face. Sclera with a shadow under the lid and a pink inner corner,
## an iris with a dark outer ring and fibres, a wet catchlight, a pink waterline, lashes.
## Smiling makes it worse: when Pip is "happy", the eyes go wide and the pupils shrink (fear).
static func _real_eye(im: Image, x: float, y: float, s: float, level: int, expr: String, rng: RandomNumberGenerator, side: int) -> void:
	var afraid := expr == "happy" or level >= 4
	var rx := 1.7 * s
	var ry := (1.35 if afraid else 1.05) * s
	var dark := Color("2b1d2e")
	# Upper lid crease: a soft shadow above the eye.
	for i in range(int(-rx), int(rx) + 1):
		var u := i / rx
		_dot(im, x + i, y - ry - 0.55 * s * (1.0 - u * u) - 1.0, Color(0.35, 0.15, 0.2, 0.25))
	for yy in range(int(y - ry) - 1, int(y + ry) + 2):
		for xx in range(int(x - rx) - 1, int(x + rx) + 2):
			var dx := (xx - x) / rx
			var dy := (yy - y) / ry
			var almond := absf(dy) <= (1.0 - dx * dx) * 1.08
			if not almond or absf(dx) > 1.0:
				continue
			var col := Color("f1e8e2") if level < 4 else Color("ecdcd3")
			col = col.darkened(clampf(-dy, 0.0, 1.0) * 0.28)  # the lid's shadow on the eyeball
			var inner := dx * (1 if side == 0 else -1)  # towards the nose
			if inner > 0.72:
				col = col.lerp(Color("d98a8e"), 0.7)  # pink inner corner
			_dot(im, xx, yy, col)
	if level >= 3:
		for v in 3 + level:
			var p := Vector2(x + (rx if rng.randf() < 0.5 else -rx) * 0.95, y + rng.randf_range(-0.3, 0.3) * ry)
			for st in int(1.2 * s):
				p += Vector2(signf(x - p.x) * rng.randf_range(0.3, 0.9), rng.randf_range(-0.5, 0.5))
				_dot(im, p.x, p.y, Color("c8646c").lerp(Color("f1e8e2"), 0.25))  # veins
	var look := 0.15 * s if expr != "worried" else -0.2 * s
	var ir := (0.72 if afraid else 0.86) * s
	var ix := x + look
	var iy := y + (0.1 * s if afraid else 0.0)
	var iris := Color("5a3a2e") if level < 4 else Color("6b5a3a")
	for yy in range(int(iy - ir) - 1, int(iy + ir) + 2):
		for xx in range(int(ix - ir) - 1, int(ix + ir) + 2):
			var d := Vector2(xx - ix, yy - iy).length()
			if d > ir:
				continue
			var t := d / ir
			var c := iris.lightened(0.18 * (1.0 - t))
			if t > 0.8:
				c = iris.darkened(0.55)  # limbal ring
			var ang := atan2(yy - iy, xx - ix)
			if fmod(ang * 7.0 + 10.0, 1.0) < 0.22 and t > 0.35 and t < 0.8:
				c = c.lightened(0.16)  # fibres
			_dot(im, xx, yy, c)
	var pr := (0.2 if afraid else 0.36) * s
	_ellipse(im, ix, iy, pr, pr, Color("0a0607"))
	# The lid covers the top of the iris (unless afraid: then you see white above it).
	if not afraid:
		for i in range(int(-rx), int(rx) + 1):
			_dot(im, x + i, y - ry * (1.0 - pow(i / rx, 2)) * 0.95, Color("e2c8c0").darkened(0.2))
	_dot(im, ix - 0.3 * s, iy - 0.32 * s, Color.WHITE)  # wet catchlight
	_dot(im, ix - 0.3 * s + 1, iy - 0.32 * s, Color(1, 1, 1, 0.85))
	_dot(im, ix + 0.3 * s, iy + 0.35 * s, Color(1, 1, 1, 0.5))
	# Lash line on top, thick; pink waterline underneath; a few lashes.
	for i in range(int(-rx) - 1, int(rx) + 2):
		var u := clampf(i / rx, -1.0, 1.0)
		var top := y - ry * (1.0 - u * u) * 1.08
		_dot(im, x + i, top, dark)
		_dot(im, x + i, top - 1, dark.lightened(0.15))
		var bot := y + ry * (1.0 - u * u) * 1.08
		_dot(im, x + i, bot, Color("c98088"))
		if level >= 3:
			_dot(im, x + i, bot + 1, Color(0.3, 0.12, 0.2, 0.3))  # dark circles
	for lsh: float in [-0.8, -0.3, 0.3, 0.8]:
		var lx: float = x + lsh * rx
		var lt: float = y - ry * (1.0 - lsh * lsh) * 1.08
		_dot(im, lx + signf(lsh), lt - 2, dark)


## A nose, on a face that never had one (level 3+). Just shading, and two nostrils.
static func _nose(im: Image, s: float, level: int) -> void:
	var nx := 9.5 * s
	var ny := 11.4 * s
	for yy in range(int(ny - 1.4 * s), int(ny + 0.6 * s)):
		_dot(im, nx + 0.6 * s, yy, Color(0.4, 0.2, 0.22, 0.22))  # shadow down one side
	for k in [-1, 1]:
		_ellipse(im, nx + k * 0.45 * s, ny + 0.5 * s, 0.22 * s, 0.14 * s, Color("5a2a30") if level >= 4 else Color("7a4048"))


## Thin blue veins at the temples, where the skin is thin.
static func _veins(im: Image, s: float, rng: RandomNumberGenerator, cx: float, cy: float, rad: float) -> void:
	for k in [-1, 1]:
		var p := Vector2(cx + k * rad * 0.82, cy - rad * 0.35)
		for st in int(4.0 * s):
			p += Vector2(-k * rng.randf_range(0.0, 0.6), rng.randf_range(-0.2, 0.9))
			var c := im.get_pixel(clampi(int(p.x), 0, im.get_width() - 1), clampi(int(p.y), 0, im.get_height() - 1))
			if c.a > 0.0:
				_dot(im, p.x, p.y, c.lerp(Color("6a7aa8"), 0.35))


static func _mouth(im: Image, s: float, level: int, expr: String) -> void:
	var cx := 9.5 * s
	var cy := 13.5 * s
	var dark := Color("2b1d2e")
	var worried := expr == "worried"
	if level <= 1:
		var w := 1.6 * s
		for i in range(int(-w), int(w) + 1):
			var curve := (1.0 - pow(i / w, 2)) * 0.8 * s
			_dot(im, cx + i, cy + (-curve if worried else curve), dark)
		return
	var w2 := 2.2 * s * (1.6 if level >= 3 else 1.0)  # level 3+: the smile is too wide
	var h := 1.1 * s if not worried else 0.6 * s
	var lip := Color("6a1f30") if level < 4 else Color("4a1420")
	for y in range(int(cy - h), int(cy + h * 1.6) + 1):
		for x in range(int(cx - w2), int(cx + w2) + 1):
			var u := (x - cx) / w2
			var top := cy - h * 0.3 + (-1.0 if worried else 1.0) * (u * u) * -h * 0.9
			var bottom := cy + h * (1.0 - u * u) * (0.4 if worried else 1.4)
			if y >= top and y <= bottom:
				_dot(im, x, y, lip)
	if level >= 2:
		for i in range(int(-w2 * 0.6), int(w2 * 0.6) + 1):
			_dot(im, cx + i, cy + h * 1.15, Color("b8606a"))  # light on the lower lip
	if not worried:
		# Teeth: a row of slightly uneven squares.
		var tooth := Color("f6f2ea") if level < 4 else Color("efe5cf")
		var tx := cx - w2 * 0.7
		var tw := maxf(1.0, 0.55 * s)
		while tx < cx + w2 * 0.7:
			for yy in range(int(cy - h * 0.1), int(cy + h * 0.45) + 1):
				for xx in range(int(tx), int(tx + tw)):
					var tc := tooth
					if xx == int(tx) or yy == int(cy + h * 0.45):
						tc = tooth.darkened(0.18)  # each tooth its own shape: shadow on the edge
					_dot(im, xx, yy, tc)
			tx += tw + 1.0
		if level >= 4:
			for i in range(int(-w2), int(w2) + 1):
				_dot(im, cx + i, cy - h * 0.35, Color("c05a6a"))  # gums


static func _blush(im: Image, s: float, level: int) -> void:
	var col := Color("ff7fa8")
	if level >= 2:
		col = Color(1.0, 0.45, 0.55, 0.35)
	for k in [-1, 1]:
		var x: float = 9.5 * s + k * 5.5 * s
		var y := 12.0 * s
		if level <= 1:
			_dot(im, x - 0.5 * s, y, col)
			_dot(im, x + 0.5 * s, y, col)
		else:
			for yy in range(int(y - 0.8 * s), int(y + 0.8 * s) + 1):
				for xx in range(int(x - 1.4 * s), int(x + 1.4 * s) + 1):
					var c := im.get_pixel(clampi(xx, 0, im.get_width() - 1), clampi(yy, 0, im.get_height() - 1))
					if c.a > 0.0:
						_dot(im, xx, yy, c.lerp(Color(1.0, 0.45, 0.55), col.a))
