extends SceneTree
## Types into Pip's console like a player and screenshots the real window. Never opens Explorer.
func _type(main, text: String) -> void:
	for ch in text:
		var e := InputEventKey.new()
		e.pressed = true
		e.unicode = ch.unicode_at(0)
		e.keycode = KEY_A
		main.meta._console_key(e)
		await create_timer(0.03).timeout
	var en := InputEventKey.new()
	en.pressed = true
	en.keycode = KEY_ENTER
	main.meta._console_key(en)

func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.meta.open_console("pip.exe", main.meta.devlog_lines())
	print("console open: ", main.meta.console != null and main.meta.console.visible)
	var w := 0
	while not main.meta.con_input and w < 60:
		w += 1
		await create_timer(0.2).timeout
	print("waiting for input: ", main.meta.con_input, " | ", main.meta.console_lbl.text.replace("\n", " / ").right(160))
	for cmd in ["help", "hello", "type maker_log.txt", "remember 2020-01-09", "dir"]:
		await _type(main, cmd)
		await create_timer(0.3).timeout
		var w2 := 0
		while not main.meta.con_input and w2 < 100:
			w2 += 1
			await create_timer(0.2).timeout
		print("typed: ", cmd, " -> ready again: ", main.meta.con_input)
	await create_timer(0.3).timeout
	if DisplayServer.get_name() != "headless": main.meta.console.get_texture().get_image().save_png("res://tests/shot_console.png")
	print(main.meta.console_lbl.text.right(1400))
	print("log file exists: ", main.meta.J.log_exists())
	main.meta._close_console()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://maker_log.txt"))
	main.meta.forget()
	quit()
