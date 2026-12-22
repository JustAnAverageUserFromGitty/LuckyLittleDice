extends SceneTree
## Part 2k: the hidden seven. Twisted faces, the seven picture, the word under the table, the unnamed Ledger line.

const A := preload("res://scripts/art.gd")
const FL := preload("res://scripts/flashes.gd")


func _init() -> void:
	# A sheet of every friend: normal / staring / what fading leaves.
	var cols := [Color("8fd6b8"), Color("f7c86a"), Color("a7c7f0"), Color("f2b8a0"), Color("c3b6ea")]
	var sheet := Image.create(5 * 40, 3 * 40, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("fbeede"))
	for i in 5:
		for row in 3:
			var t: ImageTexture = A.face_icon(cols[i], row == 1, i, false, row == 2)
			var im := t.get_image()
			im.resize(36, 36, Image.INTERPOLATE_NEAREST)
			sheet.blit_rect(im, Rect2i(0, 0, 36, 36), Vector2i(i * 40 + 2, row * 40 + 2))
	sheet.save_png("res://tests/shot_sin_faces.png")
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_sins.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.hz = main.Horror.new()
	main.runs = 60
	main.hz.fade[0] = 3
	main.hz.steps = 12
	main.new_run()
	await create_timer(0.4).timeout
	main.meta.asking = false
	main.meta.blocker.visible = false
	var pic: Image = FL.picture("seven", main)
	pic.resize(640, 360, Image.INTERPOLATE_NEAREST)
	pic.save_png("res://tests/shot_flash_seven.png")
	var led: String = main.hz.ledger_bbcode(true, main.runs)
	assert(led.contains("avaritia") and led.contains("run %d" % main.runs), "the seventh line")
	assert(not main.hz.ledger_bbcode(false, main.runs).contains("avaritia"), "hidden before late")
	main.flashes.dev_sins = true
	main.flashes.stare(2.0)
	await create_timer(0.3).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_sins_stare.png")
	main.flashes.dev_sins = false
	print("SINS_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_sins.json"))
	quit()
