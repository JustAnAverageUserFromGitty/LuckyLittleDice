extends SceneTree
## Pip leaves the game, roams the desktop, peeks, and jumps back in. Logs states and positions.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.hz.answers.erase("out_visits")
	var d = main.meta.desk
	main.meta.show_desk_pip()
	await create_timer(0.5).timeout
	print("home in game (screen px): ", d.home, "  size ", d.size_px, "  game corner empty: ", not main.pip_rect.visible)
	var last := ""
	var tt := 0.0
	while d.out and tt < 90.0:
		if d.state != last:
			print("  %5.1fs  %-8s  at %s" % [tt, d.state, Vector2i(d.pos)])
			last = d.state
			if d.state == "walk" or d.state == "peek":
				if DisplayServer.get_name() != "headless": d.win.get_texture().get_image().save_png("res://tests/shot_desk_%s.png" % d.state)
		await create_timer(0.1).timeout
		tt += 0.1
	print("back in game: ", main.pip_rect.visible, "  pip says: ", main.bubble_lbl.text)
	# Second visit: try to close the game while Pip is out.
	main.meta.held_close = false
	main.meta.show_desk_pip()
	await create_timer(2.5).timeout
	print("close blocked: ", not main.meta.on_close_request(), "  state: ", d.state, "  pip says: ", main.bubble_lbl.text)
	await create_timer(1.5).timeout
	print("  sitting at ", Vector2i(d.pos), "  game window (with frame) at ", DisplayServer.window_get_position_with_decorations(), " size ", DisplayServer.window_get_size_with_decorations())
	print("second click closes: ", main.meta.on_close_request())
	main.meta.reset_ui()
	print("put back: ", main.pip_rect.visible, " out: ", d.out)
	quit()
