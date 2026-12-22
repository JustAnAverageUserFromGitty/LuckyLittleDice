extends SceneTree

func _init() -> void:
	var board := SubViewport.new()
	board.size = Vector2i(672, 168)
	board.transparent_bg = true
	board.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(board)
	for i in 4:
		var clip := Control.new()
		clip.clip_contents = true
		clip.size = Vector2.ONE * 168
		clip.position.x = i * 168
		board.add_child(clip)
		var v := preload("res://scripts/edge_pip.gd").new()
		clip.add_child(v)
		v.size = clip.size
		v.setup({}, false, i == 3, [-1,-1,0,1][i], i)
		v.advance([0.84,2.1,2.2,4.1][i], Vector2(28,15))
	await process_frame
	await RenderingServer.frame_post_draw
	var im := board.get_texture().get_image()
	im.save_png("res://../docs/peek.png")
	assert(im.get_pixel(0,0).a == 0 and im.get_pixel(175,84).a > 0)
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://edge_test.json"
	root.add_child(m)
	await process_frame
	var o = m.meta.outside
	o.set_process(false)
	o.force = true
	m.menus.outside_ok = true
	m.menus.streamer = true
	o.peek(Vector2.ZERO)
	assert(o.eyes == null)
	m.menus.streamer = false
	o._make_eyes()
	o.eyes.size = Vector2i(168,168)
	o.eyes.position = Vector2i(-30000,-30000)
	o.visitor.size = Vector2(168,168)
	o.visitor.setup(m.pip_tex, true, false, 1, 0)
	o.eyes.mouse_passthrough_polygon = o.visitor.outline()
	o.eyes.show()
	await process_frame
	assert(o.eyes.mouse_passthrough_polygon.size()>40 and o.eyes.unfocusable and o.eyes.transparent)
	o.eyes_life = 0.5
	o._eyes_tick(0.1)
	assert(o.visitor.retreat > 0.0)
	o._eyes_tick(0.5)
	assert(not o.eyes.visible)
	o.eyes.show()
	o.focus_in()
	assert(not o.eyes.visible)
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS edge poses, settings, native window flags and dismissal")
	quit()
