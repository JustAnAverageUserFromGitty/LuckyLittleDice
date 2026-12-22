extends RefCounted
## The game's own mouse cursor, drawn in code like the rest of the art.
## level follows the lore phase: 1 cute, 2 a little grey, 3 dull, 4 too real.
## missing = how many fingers the hand has lost (0, 1 or 2). Losing fingers = losing support.

const LOOKS := {
	1: {"fill": "fff9f2", "shade": "f7c6d6", "line": "3d2a40", "cuff": "e05a87"},
	2: {"fill": "f6f1ec", "shade": "dccbd2", "line": "3d2a40", "cuff": "d9668e"},
	3: {"fill": "e9e1dc", "shade": "b9a3ab", "line": "2b1d2e", "cuff": "a86a82"},
	4: {"fill": "e3b49b", "shade": "b07a64", "line": "3b2420", "cuff": "6b2a3a"},
}

# Level 4 (too real) uses a quantized 6-color palette for the bitcrushed hand.
const HAND_PALETTE_4 := {
	"fill": "e3b49b",    # warm skin
	"shade": "b07a64",   # shadow
	"line": "3b2420",    # outline
	"cuff": "6b2a3a",    # dark cuff
	"nail": "f3d9cc",    # fingernail
	"crease": "8a5a42",  # knuckle crease
}


static func _mask(w: int, h: int) -> Array:
	var m := []
	for y in h:
		var row := []
		row.resize(w)
		row.fill(0)
		m.append(row)
	return m


static func _rect(m: Array, x0: int, y0: int, x1: int, y1: int, v := 1) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			m[y][x] = v


## Turn a filled shape into pixels: outline around it, shade on its lower-right edges.
static func _paint(m: Array, level: int) -> Image:
	var look: Dictionary = LOOKS[clampi(level, 1, 4)]
	var h := m.size()
	var w: int = m[0].size()
	var im := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var v: int = m[y][x]
			if v == 0:
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx: int = x + d.x
					var ny: int = y + d.y
					if nx >= 0 and ny >= 0 and nx < w and ny < h and m[ny][nx] != 0:
						im.set_pixel(x, y, Color(look["line"]))
						break
				continue
			var col := Color(look["cuff"]) if v == 2 else Color(look["fill"])
			var edge: bool = (y + 1 < h and m[y + 1][x] == 0) or (x + 1 < w and m[y][x + 1] == 0)
			if v == 1 and edge:
				col = Color(look["shade"])
			im.set_pixel(x, y, col)
	return im


static func arrow(level: int) -> Image:
	var m := _mask(11, 15)
	var rows := ["w", "ww", "www", "wwww", "wwwww", "wwwwww", "wwwwwww", "wwwwwwww", "wwwww", "ww.ww", "w...ww", "....ww"]
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "w":
				m[y + 1][x + 1] = 1
	return _paint(m, level)


## pointing = index finger up (for things you can click). Otherwise a closed, holding hand.
## Smaller (12x13) and quantized at level 4 for the "too real" bitcrushed look.
static func hand(level: int, missing: int, pointing: bool) -> Image:
	var m := _mask(12, 13)
	_rect(m, 2, 6, 9, 9)   # palm
	_rect(m, 0, 7, 1, 9)   # thumb
	if pointing:
		_rect(m, 4, 0, 5, 5)  # index finger, up
	else:
		_rect(m, 3, 4, 5, 5)  # index finger, curled
	if missing < 2:
		_rect(m, 6, 3, 7, 5)  # middle
	if missing < 1:
		_rect(m, 9, 4, 10, 5) # ring
	_rect(m, 2, 10, 9, 11, 2) # cuff
	var im := _paint(m, level)
	if level >= 4:
		# Too real: quantized 6-color palette, hard edges, fingernail and knuckle creases.
		var p := HAND_PALETTE_4
		if pointing:
			im.set_pixel(5, 1, Color(p["nail"]))
			im.set_pixel(4, 3, Color(p["crease"]))
			im.set_pixel(5, 3, Color(p["crease"]))
		im.set_pixel(7, 7, Color(p["crease"]))
		im.set_pixel(9, 7, Color(p["crease"]))
	return im


## Godot draws the real cursor at screen size, so scale the pixel art up to match the game.
static func scaled(im: Image, f: int) -> Image:
	var out := im.duplicate()
	out.resize(im.get_width() * f, im.get_height() * f, Image.INTERPOLATE_NEAREST)
	return out
