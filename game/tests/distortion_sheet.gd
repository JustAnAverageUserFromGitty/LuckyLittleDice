extends SceneTree
## Draws Pip and a friend at every distortion level into tests/distortion.png (for checking the art).
const U := preload("res://scripts/uncanny_art.gd")

func _init() -> void:
	var cell := 128
	var sheet := Image.create_empty(cell * 5, cell * 4, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("fbeede"))
	var rows := [[Color("f7a8c4"), "happy", true], [Color("f7a8c4"), "normal", true], [Color("f7a8c4"), "worried", true], [Color("9fe1cb"), "normal", false]]
	for r in rows.size():
		for level in 5:
			var im: Image = U.face(rows[r][0], level, rows[r][1], true, rows[r][2]).get_image()
			im.resize(120, 120, Image.INTERPOLATE_NEAREST)
			sheet.blend_rect(im, Rect2i(0, 0, 120, 120), Vector2i(level * cell + 4, r * cell + 4))
	sheet.save_png("res://tests/distortion.png")
	quit()
