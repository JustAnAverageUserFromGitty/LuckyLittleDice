extends SceneTree
## Renders both of Pip's painted stares at 3x, side by side, as the game shows them.
func _init() -> void:
	var sc = load("res://scripts/pip_morph.gd")
	var out := Image.create_empty(288 * 2 + 8, 288, false, Image.FORMAT_RGBA8)
	out.fill(Color.BLACK)
	for k in 2:
		var im: Image = sc.stare_portrait(k == 0)
		im.resize(288, 288, Image.INTERPOLATE_NEAREST)
		out.blit_rect(im, Rect2i(0, 0, 288, 288), Vector2i(k * 296, 0))
	out.save_png("res://tests/show_stare.png")
	print("STARE_ART_OK")
	quit()
