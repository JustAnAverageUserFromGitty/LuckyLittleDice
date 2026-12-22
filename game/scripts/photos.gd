extends RefCounted
## Uncanny "photos" for when you keep doing the same thing. Drawn in code, then aged:
## washed-out colour, film grain, a dark vignette, like an old photo nobody should have taken.

const U := preload("res://scripts/uncanny_art.gd")
const PW := 192
const PH := 144


static func make(kind: String) -> Image:
	var im := Image.create(PW, PH, false, Image.FORMAT_RGBA8)
	im.fill(Color("0e0c10"))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	match kind:
		"chair":
			_glow(im, Vector2(124, 58), 70.0, Color(1.0, 0.55, 0.75))
			_r(im, 100, 40, 50, 34, Color("1a1418"))  # monitor
			_r(im, 103, 43, 44, 28, Color("f6b6d2"))
			_r(im, 116, 50, 16, 14, Color("e88ab4"))
			_r(im, 70, 74, 110, 6, Color("2a2024"))  # desk
			_r(im, 108, 70, 26, 48, Color("100c0e"))  # the empty chair, from behind
			_r(im, 104, 112, 34, 6, Color("100c0e"))
			_r(im, 110, 118, 3, 26, Color("100c0e"))
			_r(im, 130, 118, 3, 26, Color("100c0e"))
		"table":
			_glow(im, Vector2(96, 72), 90.0, Color(0.6, 0.9, 0.8))
			_r(im, 20, 30, 152, 90, Color("5aa88e"))  # the felt, from above
			for i in 5:
				var x := 30 + i * 30
				_r(im, x, 62, 22, 22, Color("efe6da"))
				_r(im, x + 9, 71, 4, 4, Color("1a1418"))  # every die shows one pip. an eye.
			_r(im, 20, 30, 152, 4, Color("3a6a5a"))
		"hall":
			for y in PH:  # a long hallway
				var d := absf(y - 74.0) / 74.0
				var w := int(lerpf(20.0, 96.0, d))
				_r(im, 96 - w, y, w * 2, 1, Color(0.16, 0.13, 0.15).lerp(Color(0.05, 0.04, 0.05), 1.0 - d))
			_r(im, 88, 56, 16, 30, Color("2a1c24"))  # the door at the end
			_r(im, 88, 85, 16, 1, Color("ff8cc0"))  # pink light under it
			_glow(im, Vector2(96, 86), 18.0, Color(1.0, 0.5, 0.75))
		"pip":
			var face := U.face(Color("f7a8c4"), 4, "normal", true, true, 2.0, 4812).get_image()
			face.resize(120, 120, Image.INTERPOLATE_BILINEAR)
			im.blend_rect(face, Rect2i(0, 0, 120, 120), Vector2i(36, 12))
		"you":
			_glow(im, Vector2(96, 56), 80.0, Color(0.95, 0.9, 1.0))
			_r(im, 46, 20, 100, 66, Color("dcd6e8"))  # a bright screen...
			_r(im, 70, 34, 52, 36, Color("f3c2d6"))  # ...with this game on it
			_r(im, 88, 40, 16, 14, Color("e88ab4"))
			_r(im, 60, 74, 72, 70, Color("0a080a"))  # someone sitting in front of it. from behind.
			_r(im, 76, 44, 40, 40, Color("0a080a"))
			_r(im, 80, 40, 32, 6, Color("0a080a"))
		"desk3am":
			# The Maker's desk at 3 AM. Two monitors, the only light. A cold mug. Her drawing, unseen,
			# under the keyboard edge. The clock on the screen.
			_r(im, 0, 96, PW, 48, Color("1c1418"))  # the desk
			_r(im, 22, 30, 70, 48, Color("15121a"))
			_r(im, 25, 33, 64, 42, Color("3a4a6a"))  # left monitor: code
			for k in 9:
				_r(im, 29, 37 + k * 4, 18 + (k * 13) % 34, 2, Color("8fb0d8"))
			_r(im, 100, 24, 78, 54, Color("15121a"))
			_r(im, 103, 27, 72, 48, Color("f3c2d6"))  # right monitor: this game
			_r(im, 130, 40, 18, 16, Color("e88ab4"))
			_r(im, 150, 66, 22, 6, Color("2a2030"))
			_glow(im, Vector2(140, 50), 70.0, Color(1.0, 0.75, 0.85))
			_glow(im, Vector2(55, 54), 50.0, Color(0.55, 0.65, 0.95))
			_r(im, 40, 100, 90, 10, Color("2c2630"))  # keyboard
			_r(im, 140, 98, 14, 16, Color("d8d0c4"))  # mug
			_r(im, 142, 100, 10, 3, Color("4a3020"))
			_r(im, 56, 112, 40, 26, Color("f4efe4"))  # her drawing, half under the keyboard
			_r(im, 60, 118, 10, 10, Color("f28ab8"))
			_r(im, 74, 124, 18, 2, Color("2f7be8"))
			_stamp(im, "03:12  01 09 '20", rng)
		"leash":
			# The front hall at night. Coat hooks. One empty loop where the leash was.
			_r(im, 0, 0, PW, PH, Color("2a2430"))
			_r(im, 30, 30, 132, 6, Color("4a3a2e"))  # the hook rail
			for k in 4:
				_r(im, 44 + k * 32, 36, 3, 8, Color("8a8070"))
			_r(im, 36, 44, 22, 46, Color("3a5a8a"))  # a small coat
			_r(im, 68, 44, 26, 60, Color("3a3030"))  # a big coat
			_r(im, 140, 44, 6, 6, Color("8a8070"))  # ...and an empty hook
			_r(im, 108, 44, 3, 30, Color("8a8070"))  # the empty loop of a lead's hook
			_r(im, 0, 120, PW, 24, Color("1c1820"))
			_r(im, 120, 122, 10, 6, Color("f28ab8"))  # one small pink mitten on the floor
			_glow(im, Vector2(170, 20), 60.0, Color(1.0, 0.95, 0.8))  # flash glare
			_stamp(im, "01 09 '20", rng)
		"thumb":
			# A polaroid with a thumb over most of the lens: just the corner of a pink mitten and a dog's ear.
			_r(im, 0, 0, PW, PH, Color("d8d0c0"))
			_r(im, 120, 90, 72, 54, Color("e88ab4"))  # mitten
			_r(im, 140, 70, 30, 26, Color("b8742e"))  # dog's ear
			for y in PH:
				for x in PW:
					var dd := Vector2(x - 40, y - 60).length() / 120.0
					if dd < 1.0:  # the thumb: warm, out of focus, glowing red at the edge
						im.set_pixel(x, y, im.get_pixel(x, y).lerp(Color("c06a58").lerp(Color("f0b090"), dd), clampf(1.4 - dd, 0.0, 1.0)))
		"printout":
			# A dot-matrix printout of his metrics. Tractor-feed holes, a faded ribbon, red pen.
			_r(im, 0, 0, PW, PH, Color("f2efe6"))
			for y in range(6, PH, 14):
				_r(im, 4, y, 5, 5, Color("bfb8a8"))
				_r(im, PW - 9, y, 5, 5, Color("bfb8a8"))
			for k in 10:
				var y := 12 + k * 12
				for x in range(18, 18 + 60 + (k * 37) % 96, 3):
					if rng.randf() < 0.8:
						im.set_pixel(x, y, Color("4a4650"))
						im.set_pixel(x, y + 1, Color("6a6670"))
			for k in 9:  # the graph: session length, climbing
				_r(im, 120 + k * 7, 120 - k * k, 4, k * k + 4, Color("7a7680"))
			_r(im, 14, 70, 110, 1, Color("d02a2a"))  # red pen circle (a box, roughly)
			_r(im, 14, 82, 110, 1, Color("d02a2a"))
			_r(im, 14, 70, 1, 12, Color("d02a2a"))
			_r(im, 124, 70, 1, 12, Color("d02a2a"))
			_glow(im, Vector2(150, 30), 26.0, Color(0.6, 0.45, 0.3))  # coffee ring
	if kind in ["printout"]:
		_paper(im, rng)
	else:
		_age(im, rng)
	return im


## A date stamp burned into the corner, orange, like an old camera.
static func _stamp(im: Image, txt: String, rng: RandomNumberGenerator) -> void:
	var x := PW - 8 - txt.length() * 4
	for ch in txt:
		if ch != " ":
			_r(im, x, PH - 12, 3, 5, Color("ff9a3a"))
			if rng.randf() < 0.5:
				_r(im, x + 1, PH - 11, 1, 3, Color("8a3a10"))
		x += 4


## Paper: faint grain, a fold line, a little yellowing at the edges.
static func _paper(im: Image, rng: RandomNumberGenerator) -> void:
	for y in PH:
		for x in PW:
			var c := im.get_pixel(x, y)
			var n := rng.randf_range(-0.035, 0.035)
			var edge := minf(minf(x, PW - x), minf(y, PH - y)) / 20.0
			c = c.lerp(Color("e4d6b0"), clampf(0.35 - edge * 0.35, 0.0, 0.35))
			im.set_pixel(x, y, Color(clampf(c.r + n, 0, 1), clampf(c.g + n, 0, 1), clampf(c.b + n, 0, 1)))
	for x in PW:
		im.set_pixel(x, PH / 2, im.get_pixel(x, PH / 2).darkened(0.12))


static func _r(im: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	im.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(0, 0, PW, PH)), c)


static func _glow(im: Image, ctr: Vector2, rad: float, c: Color) -> void:
	for y in PH:
		for x in PW:
			var k := clampf(1.0 - Vector2(x, y).distance_to(ctr) / rad, 0.0, 1.0)
			if k > 0.0:
				im.set_pixel(x, y, im.get_pixel(x, y).lerp(c, k * k * 0.5))


## Washed out, grainy, dark at the corners, slightly warm. Old film.
static func _age(im: Image, rng: RandomNumberGenerator) -> void:
	for y in PH:
		for x in PW:
			var c := im.get_pixel(x, y)
			var g := c.r * 0.35 + c.g * 0.45 + c.b * 0.2
			c = c.lerp(Color(g * 1.05, g * 0.97, g * 0.88), 0.55)
			var n := rng.randf_range(-0.09, 0.09)
			c = Color(c.r + n, c.g + n, c.b + n)
			var v := Vector2((x - PW / 2.0) / (PW / 2.0), (y - PH / 2.0) / (PH / 2.0)).length()
			c = c.darkened(clampf((v - 0.55) * 0.9, 0.0, 0.8))
			im.set_pixel(x, y, Color(clampf(c.r, 0, 1), clampf(c.g, 0, 1), clampf(c.b, 0, 1)))
	for k in 3:  # a couple of scratches
		var sx := rng.randi_range(10, PW - 10)
		for y in range(rng.randi_range(0, 40), rng.randi_range(60, PH)):
			im.set_pixel(sx, y, im.get_pixel(sx, y).lightened(0.25))
