extends SceneTree
## Pip's face after each heal, side by side: original, then heal 1..6 (^ _ ^ ... the photo).
func _init() -> void:
	var M = load("res://scripts/pip_morph.gd")
	var A = load("res://scripts/art.gd")
	var base: Image = A.pip("happy").get_image()
	base.convert(Image.FORMAT_RGBA8)
	var w := base.get_width()
	var hh := base.get_height()
	var out := Image.create_empty(w * 7, hh * 2, false, Image.FORMAT_RGBA8)
	out.fill(Color("f6ead8"))
	out.blend_rect(base, Rect2i(Vector2i.ZERO, base.get_size()), Vector2i.ZERO)
	for k in range(1, 7):
		var im: Image = base.duplicate()
		M.stage_face(im, float(k) / 6.0)
		M.paint(im, k, k)
		out.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(w * k, 0))
	# Row 2: each stage with the NEXT part freshly torn (raw), as it looks before the wrap.
	for k in range(0, 6):
		var im2: Image = base.duplicate()
		if k > 0:
			M.stage_face(im2, float(k) / 6.0)
		M.paint(im2, k + 1, k)
		out.blend_rect(im2, Rect2i(Vector2i.ZERO, im2.get_size()), Vector2i(w * k, hh))
	out.resize(out.get_width() * 3, out.get_height() * 3, Image.INTERPOLATE_NEAREST)
	out.save_png("res://tests/show_pip_heal_progression.png")
	print("HEAL_FACES_OK")
	quit()
