extends SceneTree

func press():
	var e := InputEventKey.new()
	e.keycode = KEY_F9
	e.pressed = true
	root.push_input(e)

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/"):
		quit(1)
		return
	var lab = load("res://phobias/pip_lab.tscn").instantiate()
	root.add_child(lab)
	await process_frame
	press()
	assert(lab.dev.visible)
	press()
	assert(lab.dev == null)
	lab.queue_free()
	await process_frame
	var m = load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	var menu = m.menus
	var camera: int = menu.camera_filter
	menu.open_settings()
	m.spiral.glitch(.35)
	await process_frame
	await process_frame
	print("Settings bounds ",menu.settings_panel.get_global_rect())
	assert(menu.settings_panel.position.y+menu.settings_panel.size.y<=360)
	assert(not m.spiral.glitch_rect.visible)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		image.resize(768,432)
		image.save_png("user://settings-camera.png")
	menu.camera_btn.pressed.emit()
	var chosen: int = menu.camera_filter
	assert(camera!=chosen)
	menu.camera_filter = camera
	menu.load_settings(false)
	assert(menu.camera_filter==chosen)
	menu.camera_filter = camera
	menu.save_settings()
	menu.close_settings()
	menu.pause_panel.hide()
	press()
	assert(menu.dev_panel.visible and menu.dev_columns.is_visible_in_tree())
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	var previous = m.cur.duplicate()
	root.push_input(key)
	assert(previous==m.cur)
	key.keycode = KEY_ESCAPE
	root.push_input(key)
	assert(not menu.dev_panel.visible)
	assert(not menu.pause_panel.visible)
	if DisplayServer.get_name()!="headless":
		var seen = m.hz.answers.get("water_break_seen")
		var old_duck = m.sfx.duck
		var old_mouse = Input.mouse_mode
		var old_pause = m.sfx.music.stream_paused
		var flash_setting = menu.flashes_ok
		menu.flashes_ok = false
		m.meta._start_hall(true,true)
		await create_timer(.85).timeout
		var h = m.meta.hall
		assert(is_instance_valid(h) and not h.tape)
		h.veil.modulate.a = 1
		root.push_input(key)
		assert(h.room_paused and h.exiting<0)
		key.keycode=KEY_L
		root.push_input(key)
		assert(h.exiting>=0 and h.veil.modulate.a==0)
		await create_timer(4.2).timeout
		assert(not is_instance_valid(m.meta.hall) and not menu.pause_panel.visible)
		assert(m.hz.answers.get("water_break_seen")==seen and Input.mouse_mode==old_mouse)
		assert(m.sfx.music.stream_paused==old_pause and is_equal_approx(m.sfx.duck,old_duck))
		menu.flashes_ok = flash_setting
	menu.title.show()
	press()
	assert(menu.dev_home.is_visible_in_tree() and not menu.dev_columns.is_visible_in_tree())
	menu._confirm_wipe()
	press()
	assert(not menu.wipe_dialog.visible and menu.dev_panel.visible)
	press()
	assert(not menu.dev_panel.visible)
	for player in m.find_children("*","AudioStreamPlayer",true,false):
		player.stream_paused = false
		player.stop()
	m.queue_free()
	await process_frame
	var drain := Time.get_ticks_msec()+520
	while Time.get_ticks_msec()<drain:
		await process_frame
	print("F9 PASS")
	quit()
