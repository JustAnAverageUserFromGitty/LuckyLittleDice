extends SceneTree
## Pip's face at every tear, 0..6: pixel art sliding into a photograph. Also the friend-wear
## faces (phase_face) and the in-game _rebuild_faces path at 3 tears.
func _init() -> void:
	var RA = load("res://scripts/real_art.gd")
	var A = load("res://scripts/art.gd")
	var out := Image.create_empty(136 * 7, 136 * 2, false, Image.FORMAT_RGBA8)
	out.fill(Color("1a1014"))
	for row in 2:
		var expr: String = ["normal", "happy"][row]
		for r in 7:
			var t: Texture2D = RA.toward_photo(A.pip(expr), expr, r, "test") if r > 0 else A.pip(expr)
			var im: Image = t.get_image()
			im.convert(Image.FORMAT_RGBA8)
			im.resize(136, 136, Image.INTERPOLATE_NEAREST)
			out.blend_rect(im, Rect2i(0, 0, 136, 136), Vector2i(r * 136, row * 136))
	out.save_png("res://tests/show_photo_stages.png")
	var MO = load("res://scripts/pip_morph.gd")
	# in game: 3 tears, the faces rebuild with photos and wounds
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_photo_stages.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_photo_stages.json"))
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.hz.answers["wounds"] = 3
	main.hz.answers["sewn"] = 2
	main._rebuild_faces()
	print("in-game face size at 3 tears: ", main.pip_tex["normal"].get_width())
	assert(main.pip_tex["normal"].get_width() == 136)
	var pf: Image = main.morph.phase_face(4)
	print("friend-wear face 4: ", pf.get_size())
	assert(pf.get_width() == 34)
	var st := Image.create_empty(288 * 2 + 8, 288, false, Image.FORMAT_RGBA8)
	for k in 2:
		var t: Texture2D = main.morph.soul_stare_tex(k == 0)
		var im: Image = t.get_image()
		print("stare px: ", im.get_size())
		im.resize(288, 288, Image.INTERPOLATE_NEAREST)
		st.blit_rect(im, Rect2i(0, 0, 288, 288), Vector2i(k * 296, 0))
	st.save_png("res://tests/show_stares_pixel.png")
	print("PHOTO_STAGES_OK")
	quit()
