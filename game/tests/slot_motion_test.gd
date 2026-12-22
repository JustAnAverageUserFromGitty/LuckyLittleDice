extends SceneTree

func _init() -> void:
	if not OS.get_user_data_dir().replace("\\", "/").contains("/.godot-slot-check/"):
		push_error("Use an isolated .godot-slot-check APPDATA folder")
		quit(1)
		return
	var board := SubViewport.new()
	board.size = Vector2i(640,360)
	board.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(board)
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://initial.json"
	board.add_child(m)
	await process_frame
	var menu = m.menus
	menu.outside_ok = false
	for path in ["user://slot1.json", "user://legacy-import.done"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var old := FileAccess.open("user://save.json", FileAccess.WRITE)
	old.store_string(JSON.stringify({"runs":5,"best":3,"tut":-1,"seen_shop":true}))
	old.close()
	menu.show_title()
	assert(menu.file_btns[0].text.contains("Run 5"))
	m.save_path = menu.file_path(1)
	menu._erase_file(1)
	menu._erase_file(1)
	m._save()
	menu.show_title()
	assert(menu.file_btns[0].text.contains("New File"))
	assert(not FileAccess.file_exists("user://slot1.json") and FileAccess.file_exists("user://save.json"))
	menu._pick_file(1)
	assert(m.played_runs() == 1)
	m.tut = -1
	var lifted := false
	var bounced := false
	var rendered := DisplayServer.get_name() != "headless"
	for frame in 105:
		if frame == 39:
			m.do_roll()
		await process_frame
		var d: TextureRect = m.die_rects[3]
		if frame < 39 and d.position.y < 8:
			lifted = true
		if frame > 39 and m.busy and d.material == null and d.position.y < 7:
			bounced = true
		if rendered:
			await RenderingServer.frame_post_draw
			board.get_texture().get_image().get_region(Rect2i(10,94,420,124)).save_png("user://roll%03d.png" % frame)
	assert(lifted and bounced and not m.busy)
	print("PASS legacy migration, erase, reopen, idle and rebound")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
