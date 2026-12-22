extends TextureRect
## The sudden face of The Warning Email (Full version only). go() starts it, step(dt) moves it, `done` when it's over.
## A row of pictures, made once by tools/scare_face.gd. The light never flashes: only the shape moves.
const COUNT := 35
const RATE := 30.0
var frames := []
var u := -1.0
var done := false

func _init() -> void:
	for i in COUNT:
		frames.append(load("res://assets/email/face_%02d.webp" % i))
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	size = Vector2(640, 360)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func go() -> void:
	u = 0.0
	done = false
	texture = frames[0]
	show()

func stop() -> void:
	u = -1.0
	hide()

func step(dt: float) -> void:
	if u < 0.0:
		return
	u += dt
	var i := int(u * RATE)
	done = i >= COUNT
	texture = frames[mini(i, COUNT - 1)]
