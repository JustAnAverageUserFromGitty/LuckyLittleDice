extends SceneTree

func _init() -> void:
	var board := SubViewport.new()
	board.size = Vector2i(1280,720)
	board.global_canvas_transform = Transform2D.IDENTITY.scaled(Vector2(2,2))
	board.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(board)
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://grime_preview_%d.json" % Time.get_ticks_usec()
	board.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.tut = -1
	m.cur = [1,3,4,2,5]
	m.refresh()
	m.say("You said it would wash out.", "worried")
	m.bubble_lbl.visible_characters = -1
	m.morph.set_process(false)
	m.hz.answers["blood"] = 0.37
	m.hz.answers["wounds"] = 1
	m.morph._seed_pool(m.morph._floor())
	m.morph.fx.visible = true
	m.morph.fx.queue_redraw()
	var s = m.spiral
	s.set_process(false)
	s._start_grime()
	s.grime.visible = true
	s.grime_a = 1.0
	s.scratch_time = 12.0
	while not s.grime_tex:
		s.grime.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	board.get_texture().get_image().save_png("res://../docs/grime.png")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS grime and blood preview")
	quit()
