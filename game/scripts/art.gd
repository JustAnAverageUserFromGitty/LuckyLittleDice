extends RefCounted
const R := preload("res://scripts/rules.gd")
## Pixel art drawn in code (placeholder art for version 1).
## Later, real hand-drawn PNGs can replace these.

static var INK := Color("3d2a40")
static var EYE := Color("2b1d2e")
static var BLUSH := Color("ff7fa8")


static func _blank(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)


static func _put(im: Image, pts: Array, col: Color) -> void:
	for p in pts:
		im.set_pixel(p[0], p[1], col)


## Pip, the host. expr: normal, blink, happy, worried.
static func pip(expr: String, look := Vector2i.ZERO) -> ImageTexture:
	# 34x34, shown 2x. Soft pixel shading in four bands (light from the top left), a rim of
	# reflected light along the bottom, a glossy shine, two-tone cheeks, and eyes with two catchlights.
	var im := _blank(34, 34)
	var cx := 16.5
	var cy := 17.0
	var r := 15.6
	var light := Vector3(-0.5, -0.6, 0.62).normalized()
	var tones := [Color("c7678c"), Color("e389ad"), Color("f7a8c4"), Color("ffc6da"), Color("ffe3ee")]
	for y in 34:
		for x in 34:
			var px := (x - cx) / r
			var py := (y - cy) / (r * 0.97)
			var d := px * px + py * py
			if d > 1.0:
				continue
			if d > 0.84:
				im.set_pixel(x, y, Color("5a3a5e"))  # outline
				continue
			var n := Vector3(px, py, sqrt(maxf(0.0, 1.0 - d)))
			var lam := n.dot(light)
			var band := clampi(int(floor((lam + 0.35) * 3.2)), 0, 4)
			var col: Color = tones[band]
			if py > 0.55 and d > 0.62 and absf(px) < 0.6:
				col = Color("f2b9d0")  # bounce light from the table
			im.set_pixel(x, y, col)
	_put(im, [[9, 7], [10, 7], [8, 8], [9, 8], [10, 8], [8, 9], [9, 9]], Color.WHITE)  # shine
	_put(im, [[12, 6], [13, 6]], Color("fff4f8"))
	var cheeks := [[6, 21], [7, 21], [8, 21], [9, 21], [7, 22], [8, 22], [24, 21], [25, 21], [26, 21], [27, 21], [25, 22], [26, 22]]
	var lid := Color("3a2440")
	match expr:
		"blink":
			_put(im, [[9, 17], [10, 18], [11, 18], [12, 18], [13, 17], [20, 17], [21, 18], [22, 18], [23, 18], [24, 17]], lid)
		"happy":
			_put(im, [[8, 18], [9, 17], [10, 16], [11, 16], [12, 16], [13, 17], [14, 18],
				[19, 18], [20, 17], [21, 16], [22, 16], [23, 16], [24, 17], [25, 18]], lid)
		_:
			for e0 in [10, 21]:
				var e: int = e0 + look.x
				var skin_c := im.get_pixel(e0 - 2, 17)
				for yy in range(14, 20):
					for xx in range(e, e + 3):
						if not ((yy == 14 or yy == 19) and xx != e + 1):
							im.set_pixel(xx, yy + look.y, EYE)
				_put(im, [[e, 15 + look.y], [e + 1, 15 + look.y], [e, 16 + look.y]], Color.WHITE)  # big catchlight
				im.set_pixel(e + 2, 18 + look.y, Color("8e7aa8"))  # small reflected light
				if expr == "blink_up":
					# The lids close from the BOTTOM. Wrong in a way you feel before you see it.
					for yy in range(16, 21):
						for xx in range(e - 1, e + 4):
							im.set_pixel(xx, yy, skin_c)
					_put(im, [[e - 1, 16], [e, 15], [e + 1, 15], [e + 2, 15], [e + 3, 16]], lid)
			if expr == "worried" or expr == "sad":
				_put(im, [[9, 12], [10, 11], [11, 11], [22, 11], [23, 11], [24, 12]], lid)  # brows up in the middle
	if expr == "stare":
		return ImageTexture.create_from_image(im)  # no mouth, no cheeks: just looking at you
	if expr == "blank":
		# Nothing on it. A flat line, no cheeks. The face of someone saying something true.
		_put(im, [[14, 24], [15, 24], [16, 24], [17, 24], [18, 24], [19, 24]], lid)
		return ImageTexture.create_from_image(im)
	if expr == "sad":
		_put(im, [[13, 26], [14, 25], [15, 24], [16, 24], [17, 24], [18, 24], [19, 25], [20, 26]], lid)
		_put(im, [[11, 20], [11, 21], [12, 22]], Color("a9d4f0"))  # a tear
		return ImageTexture.create_from_image(im)
	if expr == "worried":
		_put(im, [[14, 25], [15, 24], [16, 24], [17, 24], [18, 24], [19, 25]], lid)
	elif expr == "happy":
		for yy in range(23, 27):
			for xx in range(14, 20):
				var u := (xx - 16.5) / 3.0
				if yy - 23 <= int(3.0 * (1.0 - u * u)) + 0:
					im.set_pixel(xx, yy, lid)
		_put(im, [[16, 26], [17, 26], [15, 25], [18, 25]], Color("ff7f9e"))  # tongue
	else:
		_put(im, [[13, 23], [14, 24], [15, 24], [16, 23], [17, 23], [18, 24], [19, 24], [20, 23]], lid)  # a little "w"
	for c in cheeks:
		im.set_pixel(c[0], c[1], BLUSH)
	_put(im, [[7, 21], [25, 21]], Color("ffb3cb"))
	return ImageTexture.create_from_image(im)


## A 24x24 die, shown 2x. Rounded corners, a bright top bevel, a shaded bottom and right side,
## a soft contact shadow, and round pips sunk into the face (dark, with a lit lower edge).
static func die(body: Color, v: int, show_pips: bool) -> ImageTexture:
	var im := _blank(24, 24)
	for y in 24:
		for x in 24:
			# Rounded square: cut the corners.
			var cxd := maxf(0.0, absf(x - 11.5) - 8.5)
			var cyd := maxf(0.0, absf(y - 11.5) - 8.5)
			var d := sqrt(cxd * cxd + cyd * cyd)
			if d > 3.2:
				continue
			var col := body
			if d > 2.3 or x == 0 or y == 0 or x == 23 or y == 23:
				col = INK
			elif y <= 2:
				col = body.lightened(0.42)  # top bevel
			elif x <= 1:
				col = body.lightened(0.22)
			elif y >= 20:
				col = body.darkened(0.22)  # bottom side, in shadow
			elif x >= 21:
				col = body.darkened(0.12)
			elif (x + y) % 9 == 0 and y < 9:
				col = body.lightened(0.06)  # faint sheen
			im.set_pixel(x, y, col)
	if show_pips and v >= 1 and v <= 7:
		var slots := [4, 10, 16]
		var pips: Array = [[4], [0, 8], [0, 4, 8], [0, 2, 6, 8], [0, 2, 4, 6, 8], [0, 2, 3, 5, 6, 8], [0, 2, 3, 4, 5, 6, 8]][v - 1]
		for sl in pips:
			var px: int = slots[sl % 3]
			var py: int = slots[floori(sl / 3.0)]
			for yy in 4:
				for xx in 4:
					if (xx == 0 or xx == 3) and (yy == 0 or yy == 3):
						continue
					im.set_pixel(px + xx, py + yy, INK)
			im.set_pixel(px + 1, py + 3, body.darkened(0.35))  # the pip's lit lower lip
			im.set_pixel(px + 2, py + 3, body.darkened(0.35))
			im.set_pixel(px + 1, py + 1, Color("4b3650"))
	return ImageTexture.create_from_image(im)


## A friend's face, 12x12, shown 2x. Each of the Five has a look of their own:
##  0 Bo      sleepy half-closed eyes, a shell pattern on top   (slow and steady)
##  1 Tilly   a little bow, a confident grin                    (leave it to me!)
##  2 Mags    round glasses, a neat straight mouth               (in order, everyone!)
##  3 Biscuit floppy ears, a black nose                          (woof?!)
##  4 Nib     bangs hiding the eyes, tiny mouth                 (...h-hi)
## staring: everyone's eyes wide open, looking out of the screen, no mouth.
## wrong: brought back, but not quite. One eye a pixel too high. (See "The Replaced", horror-notes.)
static func face_icon(body: Color, staring := false, who := -1, wrong := false, sin := false, look := Vector2i.ZERO, grin := 0, scared := false) -> ImageTexture:
	var im := _blank(12, 12)
	var dark := body.darkened(0.25)
	for y in 12:
		for x in 12:
			var dx := (x - 5.5) / 5.5
			var dy := (y - 6.0) / 5.4
			var d := dx * dx + dy * dy
			if d > 1.0:
				continue
			var col := body
			if d > 0.66:
				col = INK
			elif dy < -0.35 and dx < 0.1:
				col = body.lightened(0.28)
			elif dy > 0.45:
				col = dark
			im.set_pixel(x, y, col)
	# Their own look.
	match who:
		0:
			_put(im, [[4, 1], [5, 1], [6, 1], [3, 2], [5, 2], [7, 2]], body.darkened(0.4))
		1:
			_put(im, [[7, 0], [8, 0], [10, 0], [11, 0], [8, 1], [9, 1], [10, 1], [9, 0]], Color("e05a87"))
		3:
			_put(im, [[0, 3], [0, 4], [0, 5], [1, 6], [11, 3], [11, 4], [11, 5], [10, 6]], Color("a8785e"))
		4:
			for x in range(2, 10):
				im.set_pixel(x, 3, body.darkened(0.45))
				if x % 2 == 0:
					im.set_pixel(x, 4, body.darkened(0.45))
	var ly := 5 if not wrong else 4
	if sin:
		return ImageTexture.create_from_image(_sin_face(im, body, who))
	if scared:
		# Their own face, frightened: still them (Mags's glasses, Biscuit's nose), eyes wide with
		# tiny pupils, a wobbly mouth, and a drop of sweat.
		if who == 2:
			_put(im, [[2, 4], [3, 4], [4, 4], [2, 6], [4, 6], [2, 5], [6, 4], [7, 4], [8, 4], [6, 6], [8, 6], [8, 5], [5, 5]], Color("6a7fa8"))
			_put(im, [[3, 5], [7, 5]], Color.WHITE)
			_put(im, [[3, 5]], EYE)
		else:
			_put(im, [[3, 4], [4, 4], [3, 5], [4, 5], [7, 4], [8, 4], [7, 5], [8, 5]], Color.WHITE)
			var dx := clampi(look.x, -1, 1)
			var ey := 4 if look.y < 0 else 5
			_put(im, [[3 if dx < 0 else 4, ey], [8 if dx > 0 else 7, ey]], EYE)
		if who == 3:
			_put(im, [[5, 7], [6, 7]], Color("2b1d2e"))
		_put(im, [[4, 9], [5, 8], [6, 9], [7, 8]], EYE)  # ~
		_put(im, [[10, 3], [10, 4], [9, 4]], Color("9fd3f2"))  # sweat
		return ImageTexture.create_from_image(im)
	if staring:
		_put(im, [[3, 5], [4, 5], [3, 6], [7, 5], [8, 5], [8, 6]], Color.WHITE)
		_put(im, [[4, 6], [7, 6]], EYE)
		return ImageTexture.create_from_image(im)
	match who:
		0:
			_put(im, [[3, 6], [4, 6], [7, 6], [8, 6]], EYE)  # half closed
			_put(im, [[5, 8], [6, 8]], EYE)
		1:
			_put(im, [[4, ly], [4, 6], [7, 5], [7, 6]], EYE)
			_put(im, [[4, 8], [5, 9], [6, 9], [7, 8]], EYE)  # grin
		2:
			_put(im, [[2, 4], [3, 4], [4, 4], [2, 6], [4, 6], [2, 5], [6, 4], [7, 4], [8, 4], [6, 6], [8, 6], [8, 5], [5, 5]], Color("6a7fa8"))
			_put(im, [[3, ly], [7, 5]], EYE)
			_put(im, [[4, 8], [5, 8], [6, 8], [7, 8]], EYE)
		3:
			_put(im, [[3, ly], [3, 6], [8, 5], [8, 6]], EYE)
			_put(im, [[5, 7], [6, 7]], Color("2b1d2e"))  # nose
			_put(im, [[5, 9]], Color("ff7f9e"))  # tongue
		4:
			_put(im, [[5, 8], [6, 8]], EYE)
		_:
			_put(im, [[3, ly], [7, 5], [4, 7], [5, 8], [6, 8], [7, 7]], EYE)
	if who in [1, 3]:
		_put(im, [[2, 7], [9, 7]], BLUSH)
	# Tilly's grin, one pixel wider at a time, past where a mouth should end.
	var ends := [[[3, 7], [8, 7]], [[2, 7], [9, 7]], [[1, 6], [10, 6]], [[0, 6], [11, 6]]]
	for k in mini(grin, 4):
		_put(im, ends[k], EYE)
	# Eyes that look somewhere (the cursor, another friend): move the eye pixels, not the face.
	if look != Vector2i.ZERO:
		var eyes := []
		for y in range(3, 7):
			for x in 12:
				if im.get_pixel(x, y).is_equal_approx(EYE):
					eyes.append(Vector2i(x, y))
		for p in eyes:
			im.set_pixelv(p, body)
		for p in eyes:
			var q: Vector2i = p + look
			if q.x >= 0 and q.x < 12 and q.y >= 0 and q.y < 12 and not im.get_pixelv(q).is_equal_approx(INK):
				im.set_pixelv(q, EYE)
	return ImageTexture.create_from_image(im)


## What fading shows underneath (Part 2k). Only ever seen for a moment, during a stare.
static func _sin_face(im: Image, body: Color, who: int) -> Image:
	match who:
		0:  # Bo: stopped waking up. Eyes shut flat, mouth hanging, a thread of drool.
			_put(im, [[2, 6], [3, 6], [4, 6], [7, 6], [8, 6], [9, 6]], EYE)
			_put(im, [[5, 8], [6, 8], [5, 9], [6, 9]], Color("2b1d2e"))
			_put(im, [[6, 10]], Color("cfe6f0"))
		1:  # Tilly: the grin that won't stop. Wide eyes, a smile too wide for the face.
			_put(im, [[3, 4], [4, 4], [3, 5], [4, 5], [7, 4], [8, 4], [7, 5], [8, 5]], Color.WHITE)
			_put(im, [[4, 5], [7, 5]], EYE)
			_put(im, [[1, 7], [2, 8], [3, 9], [4, 9], [5, 9], [6, 9], [7, 9], [8, 9], [9, 8], [10, 7]], EYE)
			_put(im, [[3, 8], [4, 8], [5, 8], [6, 8], [7, 8], [8, 8]], Color.WHITE)
		2:  # Mags: always watching the others. Both pupils pressed to the side.
			_put(im, [[2, 4], [3, 4], [4, 4], [2, 6], [4, 6], [2, 5], [6, 4], [7, 4], [8, 4], [6, 6], [8, 6], [8, 5], [5, 5]], Color("6a7fa8"))
			_put(im, [[3, 5], [7, 5]], Color.WHITE)
			_put(im, [[4, 5], [8, 5]], EYE)
			_put(im, [[4, 8], [5, 8], [6, 8]], EYE)
		3:  # Biscuit: something in the mouth. A die face.
			_put(im, [[3, 5], [8, 5]], EYE)
			_put(im, [[5, 6], [6, 6]], Color("2b1d2e"))
			for y in range(7, 11):
				for x in range(4, 8):
					im.set_pixel(x, y, Color("fff6ea"))
			_put(im, [[4, 7], [6, 9]], EYE)
		4:  # Nib: no sin. The bangs part, once. Just a child's eyes.
			for x in range(4, 8):
				im.set_pixel(x, 3, body)
				im.set_pixel(x, 4, body)
			_put(im, [[3, 5], [4, 5], [7, 5], [8, 5]], Color.WHITE)
			_put(im, [[4, 5], [7, 5]], Color("4a3a2e"))
			_put(im, [[5, 8], [6, 8]], EYE)
	return im


static func _from_rows(rows: Array, pal: Dictionary) -> ImageTexture:
	var im := _blank(rows[0].length(), rows.size())
	for y in rows.size():
		for x in rows[y].length():
			var ch: String = rows[y][x]
			if pal.has(ch):
				im.set_pixel(x, y, pal[ch])
	return ImageTexture.create_from_image(im)


## A heart for each hand left. full=false draws an empty (used) heart.
static func heart(full: bool) -> ImageTexture:
	var rows := [
		".oo.oo.",
		"ohfoffo",
		"ofhfffo",
		"offfffo",
		".offfo.",
		"..ofo..",
		"...o...",
	]
	var pal := {"o": INK, "f": Color("e05a87") if full else Color("e6d6dc"), "h": Color("ffb3cb") if full else Color("f4ebee")}
	return _from_rows(rows, pal)


## A tiny die for each roll left. on=false draws a used (grey) roll.
static func roll_die(on: bool) -> ImageTexture:
	var rows := [
		".oooooo.",
		"obbbbbbo",
		"obpbbbbo",
		"obbbbbbo",
		"obbbbpbo",
		"obbbbbbo",
		"osssssso",
		".oooooo.",
	]
	var pal := {"o": INK if on else Color("b9a9b6"), "b": Color("fff9f2") if on else Color("ece2e6"),
		"p": INK if on else Color("c9bcc6"), "s": Color("e9d6c4") if on else Color("ddd2d7")}
	return _from_rows(rows, pal)


static func coin() -> ImageTexture:
	# 8x8, shown 3x like the hearts (an even pixel grid). A stamped star, a shine, a darker rim.
	var rows := [
		"..oooo..",
		".oyhyyo.",
		"oyhysydo",
		"oyssssdo",
		"oyysydo.",
		"oysyysdo",
		".oddddo.",
		"..oooo..",
	]
	return _from_rows(rows, {"o": INK, "y": Color("f6c453"), "h": Color("fff0b8"), "d": Color("d99a2b"), "s": Color("e0a93a")})


## One side of a friend's die, small (11x11), for the "sides" row under each friend.
## mod: "" normal, "plus" +10, "x2" double, "wild" any number, "gold" coins.
static func mini_face(body: Color, v: int, mod: String, lv := 1) -> ImageTexture:
	var b: Color = R.TINT.get(mod, body)
	var im := _blank(11, 11)
	for y in 11:
		for x in 11:
			var ex := x == 0 or x == 10
			var ey := y == 0 or y == 10
			if ex and ey:
				continue
			im.set_pixel(x, y, INK if (ex or ey) else b)
	var c := 5
	match mod:
		"plus":
			_put(im, [[c, 3], [c, 4], [3, c], [4, c], [c, c], [6, c], [7, c], [c, 6], [c, 7]], INK)
		"x2":
			_put(im, [[3, 3], [4, 4], [c, c], [6, 6], [7, 7], [7, 3], [6, 4], [4, 6], [3, 7]], INK)
		"wild":
			_put(im, [[c, 2], [c, 3], [c, 4], [c, c], [c, 6], [c, 7], [c, 8], [3, 3], [4, 4], [6, 6], [7, 7], [7, 3], [6, 4], [4, 6], [3, 7], [2, c], [8, c]], Color.WHITE)
		_:
			var slots := [3, 5, 7]
			if v >= 1 and v <= 6:
				var pips: Array = [[4], [0, 8], [0, 4, 8], [0, 2, 6, 8], [0, 2, 4, 6, 8], [0, 2, 3, 5, 6, 8]][v - 1]
				for s in pips:
					im.set_pixel(slots[s % 3], slots[floori(s / 3.0)], INK)
	# Stacked stickers: a gold dot in the corner for each extra layer.
	for k in range(1, mini(lv, 4)):
		im.set_pixel(10 - k * 2, 9, Color("ffd36e"))
		im.set_pixel(10 - k * 2, 8, Color("ffd36e"))
	return ImageTexture.create_from_image(im)


## A round sticker with a white edge, held while you choose a friend.
static func sticker(mod: String) -> ImageTexture:
	var face := mini_face(Color.WHITE, int(R.FACES[mod]["v"]), mod).get_image()
	var im := _blank(15, 15)
	for y in 15:
		for x in 15:
			var d := Vector2(x - 7, y - 7).length()
			if d > 7.4:
				continue
			im.set_pixel(x, y, INK if d > 6.4 else Color.WHITE)
	for y in range(1, 10):
		for x in range(1, 10):
			var c := face.get_pixel(x, y)
			if c.a > 0.0 and Vector2(x - 5, y - 5).length() < 4.6:
				im.set_pixel(x + 2, y + 2, c)
	# A little shine, like a real sticker.
	_put(im, [[4, 3], [3, 4]], Color("ffffff"))
	return ImageTexture.create_from_image(im)
