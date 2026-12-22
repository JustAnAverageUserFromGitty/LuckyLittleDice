extends SceneTree

func _init() -> void:
	var board := SubViewport.new()
	board.size = Vector2i(640, 360)
	board.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(board)
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://shell_test_%d.json" % Time.get_ticks_usec()
	board.add_child(m)
	await process_frame
	m.hz.answers["last_seat"] = 3
	m.hz.answers["seat_count"] = 4
	for kind in ["restore", "glow", "eye", "leave", "inventory"]:
		if kind == "restore" and DisplayServer.get_name() != "headless":
			m.meta.show_shell(kind)
			var small = m.meta.shell
			small.set_process(false)
			small._process(5.5)
			await process_frame
			await RenderingServer.frame_post_draw
			board.get_texture().get_image().save_png("res://../docs/sixth-chair/shell-compact.png")
			small.dismiss()
			await process_frame
		if kind == "inventory":
			board.size = Vector2i(1112, 628)
		m.meta.show_shell(kind)
		var s = m.meta.shell
		s.set_process(false)
		assert(s.popup == null and not m.meta.archive_visible())
		if kind == "inventory":
			assert("Windows PowerShell 5.1" in s.current)
			if DisplayServer.get_name() != "headless":
				await process_frame
				await RenderingServer.frame_post_draw
				board.get_texture().get_image().save_png("res://../docs/sixth-chair/powershell.png")
			s._process(4.85 + s.START_DELAY)
			assert("Biscuit" in s.current and "Inventory" in s.current)
			if DisplayServer.get_name() != "headless":
				await process_frame
				await RenderingServer.frame_post_draw
				board.get_texture().get_image().save_png("res://../docs/sixth-chair/shell.png")
			s._process(4.25)
			assert("No changes detected" in s.current and not "Biscuit" in s.current)
		s._process(12.0)
		assert(s.closed)
		await process_frame
	m.meta.show_shell()
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	m.meta.shell._input(esc)
	assert(m.meta.shell.closed)
	m.meta.open_chat()
	assert(m.meta.archive.tab == 1)
	m.meta._close_console()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS shell")
	quit()
