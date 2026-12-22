extends SceneTree
## Draws every cursor version side by side into tests/cursors.png (for checking the art).
const Cur := preload("res://scripts/cursor.gd")
const A := preload("res://scripts/art.gd")

func _init() -> void:
	var sheet := Image.create_empty(17 * 5 + 6, 19 * 4 + 5, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("a8dcc8"))
	for level in range(1, 5):
		var missing := clampi(level - 2, 0, 2)
		var imgs := [Cur.arrow(level), Cur.hand(level, missing, true), Cur.hand(level, missing, false), Cur.hand(level, 1, true), A.sticker("x2").get_image()]
		for k in imgs.size():
			var im: Image = imgs[k]
			sheet.blend_rect(im, Rect2i(0, 0, im.get_width(), im.get_height()), Vector2i(1 + k * 18, 1 + (level - 1) * 20))
	Cur.scaled(sheet, 8).save_png("res://tests/cursors.png")
	quit()
