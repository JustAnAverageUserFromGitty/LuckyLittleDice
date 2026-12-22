extends SceneTree
## New art, as still images (no window needed): the paper tear running round, the stare,
## and the friends' scared faces.
func _init() -> void:
	var M = load("res://scripts/pip_morph.gd")
	var A = load("res://scripts/art.gd")
	var base: Image = A.pip("happy").get_image()
	base.convert(Image.FORMAT_RGBA8)
	var w := base.get_width()
	var h := base.get_height()
	var out := Image.create_empty(w * 8, h * 3, false, Image.FORMAT_RGBA8)
	out.fill(Color("f6ead8"))
	# Row 1: the split running round the left eye, from the pinch (left), like paper.
	var arcs := [0.12, 0.2, 0.33, 0.4, 0.55, 0.62, 0.74, 0.85]
	for k in arcs.size():
		var im: Image = base.duplicate()
		M.paint_part(im, 0, 0, 1.0, true, -1.0, arcs[k], PI + 0.33)
		out.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(w * k, 0))
	# Row 2: the stare, at stages 0, 2, 4 (with one open wound).
	for k in 4:
		var im2: Image = base.duplicate()
		if k > 0:
			M.stage_face(im2, float(k * 2 - 1) / 6.0)
		M.paint(im2, mini(6, k * 2), maxi(0, k * 2 - 1))
		M.soul_stare(im2)
		out.blend_rect(im2, Rect2i(Vector2i.ZERO, im2.get_size()), Vector2i(w * k * 2, h))
	# Row 3: each friend, normal then scared.
	var cols := [Color("9fdcc4"), Color("f7c96b"), Color("a9c3ea"), Color("f0b8a8"), Color("c9c3ee")]
	for i in 5:
		var a: Image = A.face_icon(cols[i], false, i).get_image()
		var b: Image = A.face_icon(cols[i], false, i, false, false, Vector2i.ZERO, 0, true).get_image()
		a.resize(16, 16, Image.INTERPOLATE_NEAREST)
		b.resize(16, 16, Image.INTERPOLATE_NEAREST)
		out.blend_rect(a, Rect2i(0, 0, 16, 16), Vector2i(i * 54 + 2, h * 2 + 8))
		out.blend_rect(b, Rect2i(0, 0, 16, 16), Vector2i(i * 54 + 22, h * 2 + 8))
	out.resize(out.get_width() * 3, out.get_height() * 3, Image.INTERPOLATE_NEAREST)
	out.save_png("res://tests/show_art_check.png")
	print("ART_OK")
	quit()
