extends RefCounted
## More of the drawn Pip's faces, in the same pixels as art.gd's six: same head, light, outline and cheeks, other eyes and mouths.
const A := preload("res://scripts/art.gd")
const LID := Color("3a2440")
const EYE := Color("2b1d3a")
const RED := Color("ff7f9e")
## eyes: what each one does. mouth: the name below. brow: rows of pixels. cheeks: how much blush.
const FACES := {
	"giggle": {"eyes": ["squeeze", "squeeze"], "mouth": "laugh", "cheeks": 1}, "wink": {"eyes": ["open", "shut"], "mouth": "smile", "cheeks": 1},
	"surprised": {"eyes": ["wide", "wide"], "mouth": "o", "brow": "up"}, "pout": {"eyes": ["half", "half"], "mouth": "pout", "brow": "in", "cheeks": 1},
	"smirk": {"eyes": ["half", "half"], "mouth": "side", "cheeks": 1}, "shy": {"eyes": ["open", "open"], "look": Vector2i(1, 1), "mouth": "tiny", "cheeks": 2},
	"sleepy": {"eyes": ["half", "shut"], "mouth": "flat"}, "content": {"eyes": ["shut", "shut"], "mouth": "smile", "cheeks": 2},
	"sideways": {"eyes": ["open", "open"], "look": Vector2i(-1, 0), "mouth": "flat"}, "away": {"eyes": ["open", "open"], "look": Vector2i(1, 0), "mouth": "flat"},
	"down": {"eyes": ["half", "half"], "look": Vector2i(0, 1), "mouth": "flat", "brow": "sad"}, "wince": {"eyes": ["squeeze", "squeeze"], "mouth": "grit", "brow": "in"},
	"doubt": {"eyes": ["open", "half"], "mouth": "side", "brow": "one"}, "swallow": {"eyes": ["wide", "wide"], "mouth": "flat", "brow": "sad"},
	"held": {"eyes": ["wide", "wide"], "mouth": "smile"}, "watch": {"eyes": ["open", "open"], "mouth": "none"},
}
## What to show instead once Pip no longer looks drawn (real skin, wounds, a photograph).
const NEAR := {"giggle": "happy", "wink": "happy", "surprised": "worried", "pout": "worried", "smirk": "normal", "shy": "normal", "sleepy": "blink", "content": "blink",
	"sideways": "blank", "away": "blank", "down": "sad", "wince": "worried", "doubt": "worried", "swallow": "worried", "held": "happy", "watch": "blank"}
static var made := {}

static var slide := 0

## shut: the same face in the middle of a blink. side: turned that many pixels away; the head stays round, the face goes round it.
static func get_it(kind: String, shut := false, side := 0) -> ImageTexture:
	var key := "%s %s %d" % [kind, shut, side]
	if not made.has(key):
		var f: Dictionary = FACES[kind].duplicate()
		if shut: f.eyes = ["shut", "shut"]
		slide = side
		made[key] = _make(f)
		slide = 0
	return made[key]

static func _put(im: Image, at: Array, col: Color) -> void:
	for p in at:
		var x: int = p[0]+slide
		if x < 1 or x > 32 or im.get_pixel(x, p[1]).a < .5 or im.get_pixel(x+signi(slide), p[1]).a < .5: continue
		im.set_pixel(x, p[1], col)

## A head with nothing on it: the mouthless stare, with skin from the other faces where its eyes were.
static func bare() -> Image:
	var im: Image = A.pip("stare").get_image()
	var shut: Image = A.pip("blink").get_image()
	var glad: Image = A.pip("happy").get_image()
	for y in range(12, 21):
		for x in range(7, 27):
			var c := shut.get_pixel(x, y)
			if c.is_equal_approx(LID): c = glad.get_pixel(x, y)
			if not c.is_equal_approx(LID): im.set_pixel(x, y, c)
	return im

static func _make(f: Dictionary) -> ImageTexture:
	var im := bare()
	var look: Vector2i = f.get("look", Vector2i.ZERO)
	for k in 2:
		var e: int = [10, 21][k]
		match f.eyes[k]:
			"shut": _put(im, [[e-1, 17], [e, 18], [e+1, 18], [e+2, 18], [e+3, 17]], LID)
			"squeeze":
				var s := 1 if k == 0 else -1                    # > <
				var x0 := e-1 if k == 0 else e+3
				_put(im, [[x0, 15], [x0+s, 16], [x0+2*s, 16], [x0+3*s, 17], [x0+2*s, 18], [x0+s, 18], [x0, 19]], LID)
			_:
				var wide: bool = f.eyes[k] == "wide"
				var half: bool = f.eyes[k] == "half"
				var x1 := e+look.x-(1 if wide else 0)
				var x2 := e+look.x+(3 if wide else 2)
				for y in range((13 if wide else (16 if half else 14)), (21 if wide else 20)):
					for x in range(x1, x2+1):
						var corner := (x == x1 or x == x2) and (y == (13 if wide else 14) or y == (20 if wide else 19))
						if not corner: _put(im, [[x, y+look.y]], EYE)
				if half: _put(im, [[x1-1, 16+look.y], [x1, 15+look.y], [x1+1, 15+look.y], [x1+2, 15+look.y], [x2+1, 16+look.y]], LID)
				var top := 16 if half else (14 if wide else 15)
				_put(im, [[x1+(1 if wide else 0), top+look.y], [x1+(2 if wide else 1), top+look.y]], Color.WHITE)
				if not half: _put(im, [[x1+(1 if wide else 0), top+1+look.y]], Color.WHITE)
				_put(im, [[x2-(1 if wide else 0), 18+look.y]], Color("8e7aa8"))
	match f.get("brow", ""):
		"up": _put(im, [[9, 11], [10, 10], [11, 10], [12, 10], [21, 10], [22, 10], [23, 10], [24, 11]], LID)
		"in": _put(im, [[9, 12], [10, 12], [11, 13], [12, 13], [21, 13], [22, 13], [23, 12], [24, 12]], LID)
		"sad": _put(im, [[9, 12], [10, 11], [11, 11], [22, 11], [23, 11], [24, 12]], LID)
		"one": _put(im, [[9, 11], [10, 10], [11, 10], [12, 10], [21, 13], [22, 13], [23, 13]], LID)
	match f.mouth:
		"laugh":
			_put(im, [[13, 23], [14, 23], [15, 23], [16, 23], [17, 23], [18, 23], [19, 23], [20, 23], [14, 24], [15, 24], [16, 24], [17, 24], [18, 24], [19, 24], [14, 25], [19, 25], [15, 26], [18, 26], [16, 27], [17, 27]], LID)
			_put(im, [[15, 25], [16, 25], [17, 25], [18, 25], [16, 26], [17, 26]], RED)
		"smile": _put(im, [[13, 23], [14, 24], [15, 25], [16, 25], [17, 25], [18, 25], [19, 24], [20, 23]], LID)
		"o":
			_put(im, [[16, 23], [17, 23], [15, 24], [18, 24], [15, 25], [18, 25], [16, 26], [17, 26]], LID)
			_put(im, [[16, 24], [17, 24], [16, 25], [17, 25]], Color("7a3550"))
		"pout": _put(im, [[14, 25], [15, 24], [16, 23], [17, 23], [18, 24], [19, 25], [16, 25], [17, 25]], LID)
		"side": _put(im, [[14, 25], [15, 25], [16, 25], [17, 24], [18, 24], [19, 23]], LID)
		"tiny": _put(im, [[15, 24], [16, 25], [17, 25], [18, 24]], LID)
		"flat": _put(im, [[14, 24], [15, 24], [16, 24], [17, 24], [18, 24], [19, 24]], LID)
		"grit":
			_put(im, [[13, 23], [14, 23], [15, 23], [16, 23], [17, 23], [18, 23], [19, 23], [20, 23], [13, 24], [16, 24], [20, 24], [13, 25], [14, 25], [15, 25], [16, 25], [17, 25], [18, 25], [19, 25], [20, 25]], LID)
			_put(im, [[14, 24], [15, 24], [17, 24], [18, 24], [19, 24]], Color("fff4f8"))
	var blush := int(f.get("cheeks", 0))
	if blush > 0:
		_put(im, [[6, 21], [7, 21], [8, 21], [9, 21], [7, 22], [8, 22], [24, 21], [25, 21], [26, 21], [27, 21], [25, 22], [26, 22]], A.BLUSH)
		if blush > 1: _put(im, [[6, 22], [9, 22], [7, 23], [8, 23], [24, 22], [27, 22], [25, 23], [26, 23]], A.BLUSH)
	return ImageTexture.create_from_image(im)
