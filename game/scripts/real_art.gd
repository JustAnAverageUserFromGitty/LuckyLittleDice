extends RefCounted
## TOO REAL (late stages). The side panel, the cursor and Pip stop being pixel art and start to look
## like photographs of real things: a wet anatomical heart, an old ivory die, a worn coin, a human
## hand, Pip's skin. Drawn in code at full screen resolution (the game renders at 2x, so a 48 px
## texture in a 24 px slot shows every pixel). Placeholders for the human artist (art-brief-lore.md).

static func _noise(rng: RandomNumberGenerator, amt: float) -> float:
	return rng.randf_range(-amt, amt)


## Low-frequency blotches (cheap value noise), 0..1.
static func _blot(x: float, y: float, seed: int, scale: float) -> float:
	var fx := x / scale
	var fy := y / scale
	var ix := floori(fx)
	var iy := floori(fy)
	var tx := fx - ix
	var ty := fy - iy
	var h := func(a: int, b: int) -> float:
		return float(hash(Vector3i(a, b, seed)) % 1000) / 1000.0
	var a: float = lerpf(h.call(ix, iy), h.call(ix + 1, iy), tx)
	var b: float = lerpf(h.call(ix, iy + 1), h.call(ix + 1, iy + 1), tx)
	return lerpf(a, b, ty)


## A real heart: dark wet muscle, the big vessels on top, a blue vein, a highlight that looks wet.
## full=false: a used hand. The heart is grey, shrunken, wrinkled.
static func heart(full: bool, sz := 48) -> ImageTexture:
	var im := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 if full else 8
	var shrink := 1.0 if full else 0.82
	var c := Vector2(sz * 0.5, sz * 0.56)
	for y in sz:
		for x in sz:
			# A lopsided heart shape (real hearts aren't symmetric): two lobes and a tilted point.
			var p := (Vector2(x, y) - c) / (sz * 0.42 * shrink)
			p = p.rotated(-0.25)
			var q := Vector2(p.x * 1.05, -p.y * 1.1 + absf(p.x) * 0.55)
			var inside := q.length() < 0.86 + 0.06 * sin(atan2(q.y, q.x) * 3.0)
			var vessel := false
			# Aorta and the vessels: tubes out of the top.
			var top := Vector2(x, y) - c - Vector2(-sz * 0.06, -sz * 0.34 * shrink)
			if absf(top.x) < sz * 0.08 and top.y > -sz * 0.14 and top.y < sz * 0.06:
				vessel = true
			var top2 := Vector2(x, y) - c - Vector2(sz * 0.14, -sz * 0.3 * shrink)
			if Vector2(top2.x * 1.4, top2.y).length() < sz * 0.07:
				vessel = true
			if not inside and not vessel:
				continue
			var n := Vector3(q.x * 0.8, -q.y * 0.6, sqrt(maxf(0.05, 1.0 - q.length_squared() * 0.7))).normalized()
			var light := clampf(n.dot(Vector3(-0.5, -0.6, 0.62).normalized()), 0.0, 1.0)
			var base := Color("7e1622") if full else Color("6e6266")
			var hi := Color("c84a52") if full else Color("a59ea0")
			if vessel and not inside:
				# A tube: lit on the left, dark on the right, a pale ring at the cut end.
				var tx := clampf((x - (c.x - sz * 0.06 if x < c.x + sz * 0.04 else c.x + sz * 0.14)) / (sz * 0.09) * 0.5 + 0.5, 0.0, 1.0)
				light = 1.0 - tx
				base = Color("4a0e14") if full else Color("5a5254")
				hi = Color("b8545a") if full else Color("a59ea0")
				if y < c.y - sz * 0.46 * shrink:
					base = Color("e3b8a8") if full else Color("c8c0c2")
					hi = base
			var col := base.lerp(hi, light)
			# Fat on the surface (yellowish patches), muscle fibres, noise.
			var b := _blot(x, y, 3, sz * 0.18)
			if full and b > 0.72:
				col = col.lerp(Color("d9b98a"), (b - 0.72) * 1.6)
			col = col.darkened(0.06 * sin(x * 0.9 + y * 0.35) + _noise(rng, 0.05))
			if not full:
				col = col.darkened(0.1 * absf(sin(x * 0.6 - y * 0.4)))  # wrinkles
			# A vein.
			var vy := c.y - sz * 0.05 + sin(x * 0.25) * sz * 0.05 + (x - c.x) * 0.4
			if inside and absf(y - vy) < 0.9 and x > c.x - sz * 0.2 and x < c.x + sz * 0.22:
				col = col.lerp(Color("3a3f7a") if full else Color("5a5a66"), 0.6)
			# Wet highlight.
			if light > 0.93 and full:
				col = col.lerp(Color("ffe8e8"), (light - 0.93) * 9.0)
			# A dark edge, so it sits in the slot.
			if not vessel and q.length() > 0.8:
				col = col.darkened(0.35)
			im.set_pixel(x, y, Color(col, 1.0))
	return ImageTexture.create_from_image(im)


## An old ivory die: rounded, yellowed, with carved holes that have depth. on=false: used, cracked.
static func die(on: bool, sz := 48) -> ImageTexture:
	var im := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11 if on else 12
	var m := sz * 0.1
	var r := sz * 0.17  # corner radius
	var pips := [Vector2(0.3, 0.3), Vector2(0.7, 0.7)] if on else [Vector2(0.5, 0.5)]
	for y in sz:
		for x in sz:
			var lx := clampf(x, m + r, sz - m - r)
			var ly := clampf(y, m + r, sz - m - r)
			var d := Vector2(x, y).distance_to(Vector2(lx, ly))
			if d > r:
				# Soft shadow under the die.
				var sd := Vector2(x - 2, y - 3).distance_to(Vector2(clampf(x - 2, m + r, sz - m - r), clampf(y - 3, m + r, sz - m - r)))
				if sd < r + 2.0:
					im.set_pixel(x, y, Color(0.05, 0.03, 0.03, 0.35 * (1.0 - (sd - r) / 2.0)))
				continue
			var edge := d / r  # 0 flat face, 1 rounded edge
			var u := float(x) / sz
			var v := float(y) / sz
			var col := Color("efe6cf") if on else Color("d8cbae")
			col = col.darkened(edge * edge * 0.45 * (0.6 + 0.6 * (u + v) * 0.5))
			col = col.lightened(maxf(0.0, (0.35 - u - v * 0.6)) * 0.4)
			col = col.darkened(_blot(x, y, 5, sz * 0.25) * 0.08 + _noise(rng, 0.025))  # grain, stains
			for pp in pips:
				var pc: Vector2 = pp * sz
				var pd := Vector2(x, y).distance_to(pc)
				if pd < sz * 0.085:
					var depth := 1.0 - pd / (sz * 0.085)
					col = Color("2a1d14").lerp(Color("6b5640"), clampf((x - pc.x + y - pc.y) / (sz * 0.12) + 0.5, 0.0, 1.0) * (1.0 - depth))
			if not on and absf((x - sz * 0.62) - (y - sz * 0.2) * 0.5) < 0.7 and y < sz * 0.6:
				col = Color("4a3a2a")  # a crack
			im.set_pixel(x, y, Color(col, 1.0))
	return ImageTexture.create_from_image(im)


## A worn coin: brass, dull, scratched. Pip's face stamped on it, rubbed almost flat.
static func coin(sz := 48, turn := 1.0) -> ImageTexture:
	var im := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var c := Vector2(sz, sz) * 0.5
	var rad := sz * 0.44
	for y in sz:
		for x in sz:
			var p := Vector2(x + 0.5, y + 0.5) - c
			p.x /= maxf(0.08, absf(turn))  # turning on its edge
			var d := p.length()
			if d > rad:
				continue
			var a := atan2(p.y, p.x)
			var metal := 0.55 + 0.35 * cos(a * 2.0 + 0.8) * (d / rad)  # brushed, anisotropic shine
			var col := Color("6b4c1e").lerp(Color("e6c27a"), clampf(metal, 0.0, 1.0))
			if d > rad * 0.86:
				col = col.darkened(0.25 + 0.25 * sin(a * 40.0) * 0.5)  # milled rim
			else:
				# The face: a raised circle with two eye dents, worn down.
				var f := p / (rad * 0.6)
				if absf(f.length() - 0.8) < 0.08:
					col = col.lightened(0.18)
				for e in [Vector2(-0.3, -0.15), Vector2(0.3, -0.15)]:
					if f.distance_to(e) < 0.12:
						col = col.darkened(0.3)
			col = col.darkened(_blot(x, y, 9, sz * 0.2) * 0.2 + _noise(rng, 0.04))  # tarnish
			if rng.randf() < 0.012:
				col = col.lightened(0.3)  # a scratch glint
			im.set_pixel(x, y, Color(col, 1.0))
	return ImageTexture.create_from_image(im)


## A human hand, as the cursor: skin, nails, knuckles, a little hair and dirt. w x h screen pixels.
static func hand(pointing: bool, w := 34, h := 38) -> Image:
	var im := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	var sx := w / 17.0
	var sy := h / 19.0
	# Capsules for the palm and fingers (in the pixel cursor's 17x19 layout).
	var parts := [[Vector2(8.5, 12.5), Vector2(8.5, 12.5), 5.2]]  # palm
	parts.append([Vector2(1.8, 10.5), Vector2(3.2, 12.0), 1.3])  # thumb
	if pointing:
		parts.append([Vector2(6.0, 1.6), Vector2(6.0, 8.5), 1.35])  # index, up
	else:
		parts.append([Vector2(5.0, 6.8), Vector2(5.5, 8.5), 1.3])
	parts.append([Vector2(10.0, 5.6), Vector2(10.0, 8.5), 1.35])
	parts.append([Vector2(13.6, 6.6), Vector2(13.6, 8.5), 1.2])
	for y in h:
		for x in w:
			var p := Vector2((x + 0.5) / sx, (y + 0.5) / sy)
			var best := 99.0
			var tip := false
			var nail_y := 0.0
			for part in parts:
				var a: Vector2 = part[0]
				var b: Vector2 = part[1]
				var t := 0.0 if a == b else clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
				var dd: float = p.distance_to(a.lerp(b, t)) / float(part[2])
				if dd < best:
					best = dd
					tip = t < 0.25 and a != b and part != parts[1]
					nail_y = a.y
			if p.y > 16.2 and p.y < 18.6 and p.x > 3.6 and p.x < 13.6:
				var cuff := Color("3a2a30").lerp(Color("5a4048"), 0.5 + 0.5 * sin(p.x * 3.0))
				im.set_pixel(x, y, cuff)
				continue
			if best > 1.0:
				continue
			var shade := sqrt(maxf(0.0, 1.0 - best * best))
			var col := Color("8a5440").lerp(Color("e8b59a"), shade * 0.85 + 0.1)
			col = col.lerp(Color("c66a5e"), _blot(x, y, 4, 5.0) * 0.18)  # blood under the skin
			col = col.darkened(_noise(rng, 0.035))  # pores
			if tip and p.y < nail_y + 1.4 and best < 0.7:
				col = Color("f0d2c4").lerp(Color("c9a89a"), best)  # nail
			if best > 0.85:
				col = col.darkened(0.45)  # contour
			if absf(p.y - 9.3) < 0.18 and p.x > 4.0 and p.x < 14.5:
				col = col.darkened(0.25)  # knuckle crease
			if rng.randf() < 0.01:
				col = col.darkened(0.5)  # a hair, dirt
			im.set_pixel(x, y, Color(col, 1.0))
	return im


## The photo pass, for Pip: skin texture, blotches, a wet sheen in the eyes, a slight lens blur
## and grain. It stops being a drawing.
static func photo(tex: Texture2D, seed := 1) -> ImageTexture:
	var im := tex.get_image()
	im.convert(Image.FORMAT_RGBA8)
	var w := im.get_width()
	var h := im.get_height()
	var out := im.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for y in h:
		for x in w:
			var c := im.get_pixel(x, y)
			if c.a < 0.05:
				continue
			# Soften (a camera, not a pen): average with the neighbours.
			var acc := Color(0, 0, 0, 0)
			var n := 0
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var q := im.get_pixel(clampi(x + dx, 0, w - 1), clampi(y + dy, 0, h - 1))
					if q.a > 0.05:
						acc += q
						n += 1
			var col: Color = (acc / n).lerp(c, 0.45)
			var skin := c.r > 0.55 and c.g > 0.35 and c.b > 0.3 and c.r > c.b
			var rim := Vector2(x - w * 0.5, y - h * 0.5).length() / (w * 0.5)
			if skin:
				col = col.lerp(Color("d6a090"), 0.3)  # pink plastic -> real skin
				col = col.lerp(Color("b45a52"), _blot(x, y, seed, w * 0.08) * 0.35)  # blotchy, flushed
				col = col.lerp(Color("8a6a9a"), maxf(0.0, _blot(x, y, seed + 3, w * 0.12) - 0.75) * 0.5)  # a vein's shadow
				col = col.darkened(_noise(rng, 0.08))  # pores
				col = col.lightened(maxf(0.0, _blot(x, y, seed + 7, w * 0.05) - 0.78) * 1.2)  # oily shine
				col = col.darkened(maxf(0.0, rim - 0.6) * 0.6)  # round, in light, like a real head
			else:
				col = col.darkened(_noise(rng, 0.03))
				if c.get_luminance() > 0.85:
					col = col.lightened(0.1)  # wet eyes, teeth
			out.set_pixel(x, y, Color(col, c.a))
	return ImageTexture.create_from_image(out)


# ---------- real photos (docs/photo-list.md) ----------
## Drop photos into game/art/real/. Any that exist replace the drawn ones; missing ones fall back.

const PHOTO_DIR := "res://art/real"
static var _cache := {}


static func photo_file(name: String) -> Image:
	if _cache.has(name):
		return _cache[name]
	var im: Image = null
	for ext in ["png", "jpg", "jpeg", "webp"]:
		var p := "%s/%s.%s" % [PHOTO_DIR, name, ext]
		if ResourceLoader.exists(p):
			var t = load(p)
			if t is Texture2D:
				im = t.get_image()
				break
		elif FileAccess.file_exists(p):
			im = Image.load_from_file(p)
			if im:
				break
	if im:
		im.convert(Image.FORMAT_RGBA8)
	_cache[name] = im
	return im


## A photo cut to fit a sz x sz icon: cropped to a square, scaled, a soft round edge (keep_alpha:
## photos with transparency keep it), a little grain so it sits with the rest.
static func photo_icon(name: String, sz := 48, round_cut := true) -> ImageTexture:
	var src := photo_file(name)
	if src == null:
		return null
	var im: Image = src.duplicate()
	var s := mini(im.get_width(), im.get_height())
	im = im.get_region(Rect2i((im.get_width() - s) / 2, (im.get_height() - s) / 2, s, s))
	im.resize(sz, sz, Image.INTERPOLATE_LANCZOS)
	if round_cut:
		for y in sz:
			for x in sz:
				var d := Vector2(x + 0.5 - sz * 0.5, y + 0.5 - sz * 0.5).length() / (sz * 0.5)
				var c: Color = im.get_pixel(x, y)
				c.a *= clampf((1.0 - d) * 6.0, 0.0, 1.0)
				im.set_pixel(x, y, c)
	return ImageTexture.create_from_image(im)


## Pip, with real eyes and a real mouth: pasted onto a FEATURELESS Pip face (pass one), whole,
## with their own cut-out edges. One eye photo is used twice (the second mirrored), which is why
## they never quite match. The expression bends the real mouth: happy = the grin, normal = squashed
## tight, worried = upside down. blink = no eyes at all.
static func pip_real(face: Texture2D, expr := "happy") -> ImageTexture:
	var eye := photo_file("pip_eye")
	var mouth := photo_file("pip_mouth")
	var im := face.get_image()
	im.convert(Image.FORMAT_RGBA8)
	var w := im.get_width()
	if eye and expr != "blink":
		for side in [-1, 1]:
			var e: Image = eye.duplicate()
			var ew := int(w * 0.27)
			var eh := int(ew * float(e.get_height()) / e.get_width())
			if expr == "worried":
				eh = int(eh * 1.25)  # wider open
			e.resize(ew, eh, Image.INTERPOLATE_LANCZOS)
			if side > 0:
				e.flip_x()
			_paste_soft(im, e, Vector2(w * (0.5 + side * 0.19), w * 0.42))
	if mouth:
		var mo: Image = mouth.duplicate()
		var mw := int(w * 0.5)
		var mh := int(mw * float(mo.get_height()) / mo.get_width())
		if expr == "normal":
			mh = int(mh * 0.55)
		mo.resize(mw, mh, Image.INTERPOLATE_LANCZOS)
		if expr == "worried":
			mo.flip_y()
		_paste_soft(im, mo, Vector2(w * 0.5, w * 0.7))
	return ImageTexture.create_from_image(im)


## Paste src centred at c, fading out at the edges (an oval), only over Pip (not the background).
static func _paste_soft(dst: Image, src: Image, c: Vector2) -> void:
	var sw := src.get_width()
	var sh := src.get_height()
	var o := Vector2i(int(c.x - sw * 0.5), int(c.y - sh * 0.5))
	for y in sh:
		for x in sw:
			var dx := o.x + x
			var dy := o.y + y
			if dx < 0 or dy < 0 or dx >= dst.get_width() or dy >= dst.get_height():
				continue
			var under := dst.get_pixel(dx, dy)
			if under.a < 0.5:
				continue
			var s := src.get_pixel(x, y)
			var a := s.a  # the photo's own cut-out edge
			dst.set_pixel(dx, dy, Color(under.lerp(s, a), under.a))


# ---------- Pip, photographed (tools/pip_photo.py renders these in Blender) ----------

static var _photo_src := {}
static var _toward := {}


## A rendered photo from res://assets/photo (null if it isn't there).
static func photo_img(file: String) -> Image:
	if not _photo_src.has(file):
		var path := "res://assets/photo/%s.png" % file
		var im: Image = null
		if ResourceLoader.exists(path):
			var t: Texture2D = load(path)
			im = t.get_image() if t else null
		if im == null and FileAccess.file_exists(path):
			im = Image.load_from_file(ProjectSettings.globalize_path(path))
		if im:
			if im.is_compressed():
				im.decompress()
			im.convert(Image.FORMAT_RGBA8)
		_photo_src[file] = im
	return _photo_src[file]


## Pip's face after r tears (1..6): one step further from her pixel face toward the painting
## (tools/pip_paint.py) - but ALWAYS pixel art. The painting comes in pixelated: 34px at first,
## never finer than 68px (2x her sprite), on a limited palette, hard pixel edges. She stays a
## pixel character; only her pixels get more real.
static func toward_photo(tex: Texture2D, expr: String, r: int, key: String) -> Texture2D:
	var ph := photo_img("pip_" + expr)
	if ph == null or tex == null or r <= 0:
		return tex
	r = mini(r, 6)
	var ck := "%s|%d|%s" % [expr, r, key]
	if _toward.has(ck):
		return _toward[ck]
	var n := 136
	var res: int = [48, 52, 56, 60, 64, 68][r - 1]
	var amt: float = [0.25, 0.42, 0.58, 0.74, 0.88, 1.0][r - 1]
	var levels: float = [10.0, 12.0, 14.0, 16.0, 20.0, 24.0][r - 1]  # palette: steps per channel
	var p: Image = ph.duplicate()
	p.convert(Image.FORMAT_RGBA8)
	p.resize(res, res, Image.INTERPOLATE_LANCZOS)
	for y in res:
		for x in res:
			var q := p.get_pixel(x, y)
			p.set_pixel(x, y, Color(snappedf(q.r, 1.0 / levels), snappedf(q.g, 1.0 / levels), snappedf(q.b, 1.0 / levels), 1.0 if q.a > 0.5 else 0.0))
	p.resize(n, n, Image.INTERPOLATE_NEAREST)
	# Use one opaque portrait. Resolution and palette carry the transition.
	var out := p
	# Her outline stays: one crisp dark pixel round the edge, at every stage (2px at this 2x size).
	var edge := Color("3a2440").lerp(Color("2a1418"), amt)
	var src: Image = out.duplicate()
	for y in n:
		for x in n:
			if src.get_pixel(x, y).a < 0.5:
				continue
			for o in [Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -2), Vector2i(0, 2)]:
				var q: Vector2i = Vector2i(x, y) + o
				if q.x < 0 or q.y < 0 or q.x >= n or q.y >= n or src.get_pixelv(q).a < 0.5:
					out.set_pixel(x, y, edge)
					break
	_toward[ck] = ImageTexture.create_from_image(out)
	return _toward[ck]
