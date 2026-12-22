extends SceneTree
# Claude's trailer takes: the wave with a real palm, and Pip pulling its face off. Throwaway profile only. Run by capture.ps1.
var m
var out := OS.get_environment("TAKES").replace("\\", "/")
var job: String = OS.get_cmdline_user_args()[0]
func _init():
	if not OS.get_user_data_dir().replace("\\", "/").contains("/trailer-profile/"):
		quit(2)
		return
	call_deferred("go")
func shot(tag: String, i: int):
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	assert(im.get_size() == Vector2i(1920, 1080))
	assert(im.get_region(Rect2i(0, 0, 960, 540)).save_jpg("%s/%s%04d.jpg" % [out, tag, i], .97) == OK)
func palm():
	# Same treatment the game gives its own level 0 paw.
	var im := Image.load_from_file(out + "/palm_base.png")
	im.convert(Image.FORMAT_RGBA8)
	im.resize(42, 42, Image.INTERPOLATE_LANCZOS)
	for y in 42:
		for x in 42:
			var c := im.get_pixel(x, y)
			c.a = smoothstep(0.92, 0.995, c.a)
			im.set_pixel(x, y, c)
	var mask := im.duplicate() as Image
	for y in range(1, 41):
		for x in range(1, 41):
			if mask.get_pixel(x, y).a > 0.5: continue
			for s in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if mask.get_pixelv(Vector2i(x, y) + s).a > 0.5:
					im.set_pixel(x, y, Color("5a3a5e"))
					break
	im.fix_alpha_edges()
	m.morph.hand_textures[0] = ImageTexture.create_from_image(im)
func go():
	preload("res://scripts/rooms/room.gd").leave_mouse = true
	m = load("res://main.tscn").instantiate()
	m.save_path = "user://test_save.json"
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.tut = -1
	m.seen_shop = true
	root.size = Vector2i(1920, 1080)
	preload("res://scripts/core/graphics.gd").choose(2, 0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	seed(235)
	for i in 16: await process_frame
	if job == "wave":
		palm()
		m.say("HEWWO! :3", "happy")
		for i in 225:
			if i in [8, 115]: m.touch.start(m.touch.LIST[5], true)
			await shot("wave", i)
	elif job == "tear":
		for cue in ["paper_tick", "paper_peel", "paper_snap", "flesh", "blip"]:
			assert(m.sfx.streams[cue].save_to_wav(out + "/" + cue + ".wav") == OK)
		var S = preload("res://scripts/scream.gd")
		S.make(1.0, 77, .8).save_to_wav(out + "/scream.wav")
		for d in [0, 2, 4]:
			for n in [3, 5, 6]:
				m.hz.answers["wounds"] = n
				m.pip_detail = d
				m._rebuild_faces()
				await process_frame
				m.pip_rect.texture.get_image().save_png("%s/face%d%d.png" % [out, d, n])
		m.pip_detail = 0
		m.hz.answers["wounds"] = 2
		m.hz.answers["sewn"] = 2
		m._rebuild_faces()
		m.morph.any_stage = true
		m.morph.tear_next()
		var off := -1
		for i in 1500:
			await shot("tear", i)
			if off < 0 and m.morph.wounds() == 3:
				off = i
				print("PEEL ", i)
			if i % 120 == 0: print(i, " ", m.morph.wounds(), " ", m.bubble_lbl.text)
			if off > 0 and i > off + 270: break
	print("DONE ", job)
	quit()
