extends SceneTree
var main

func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.8).timeout
	var o = main.meta.outside
	o.force = true
	main.tut = -1
	main.hz.fade = [0, 0, 0, 0, 0]
	main.runs = 20
	main.hz.answers["story"] = 0.0
	main.phase = "play"
	print("act: ", o.act(), "  tray exists: ", o.tray != null)
	o._tray_tick()
	print("tray visible ", o.tray.visible, " tip: ", o.tray.tooltip)
	# Away: title, creep
	var start := DisplayServer.window_get_position()
	o.focus_out()
	o.away_t = 7.0
	await create_timer(3.0).timeout
	print("title while away: ", root.get_window().title, "   crept px: ", int(o.crept), "  moved: ", DisplayServer.window_get_position() - start)
	o.away_t = 20.0
	o.eyes_cool = 0.0
	await create_timer(0.3).timeout
	print("eyes shown: ", o.eyes_shown, " visible: ", o.eyes != null and o.eyes.visible, " at ", o.eyes.position if o.eyes else Vector2i.ZERO)
	o.focus_in()
	print("after focus in, eyes visible: ", o.eyes.visible if o.eyes else false)
	# The game must leave the desktop alone when minimized.
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	await create_timer(0.8).timeout
	assert(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	# Folder (not opening Explorer in the test)
	o.force = false
	o.open_folder()
	print("folder files: ", DirAccess.get_files_at("user://for_dad"))
	for f in DirAccess.get_files_at("user://for_dad"):
		DirAccess.remove_absolute("user://for_dad/" + f)
	DirAccess.remove_absolute("user://for_dad")
	# Night
	o.force = true
	o.night_said = false
	o.night_check()
	print("night said (only if 0-4 AM): ", o.night_said)
	quit()
