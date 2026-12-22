extends SceneTree
## Repeat too much: silent stare, then the fake crash, then (next time) the fake update. Both end
## back at the table with sound on, Pip talking, nothing left on screen.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_stare_out.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_stare_out.json"))
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	var master := AudioServer.get_bus_index("Master")
	for n in 2:
		var t0 := Time.get_ticks_msec()
		main.meta.stare_out()
		await process_frame
		assert(main.meta.breaking, "it started")
		while main.meta.breaking and Time.get_ticks_msec() - t0 < 60000:
			await process_frame
		print("break %d: %s  took %.1f s  muted after: %s  pip: %s" % [n, main.meta.broke.keys(), (Time.get_ticks_msec() - t0) / 1000.0, AudioServer.is_bus_mute(master), main.bubble_lbl.text])
		assert(not main.meta.breaking and not AudioServer.is_bus_mute(master) and not main.staring)
	assert(main.meta.broke.has("crash") and main.meta.broke.has("update"), "one of each")
	print("STARE_OUT_OK")
	quit()
