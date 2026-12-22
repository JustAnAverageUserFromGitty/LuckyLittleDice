extends SceneTree
## Settings: fits on screen (Back visible), and Esc closes it from the title.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_settings.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_settings.json"))
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.menus.title.visible = true
	main.menus.open_settings(true)
	await process_frame
	await process_frame
	var r: Rect2 = main.menus.settings_panel.get_global_rect()
	print("settings panel: ", r)
	assert(r.position.y >= 0.0 and r.end.y <= 360.0, "the whole panel (and Back) is on screen")
	main.menus.toggle_pause()  # Esc
	assert(not main.menus.settings_panel.visible, "Esc closes it, even from the title")
	print("SETTINGS_OK")
	quit()
