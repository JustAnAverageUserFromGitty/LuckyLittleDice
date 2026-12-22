extends SceneTree
## Screenshot of the very end of the quit speech: the spam, just before the cut.
var shot_wait := 0

func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.text_speed = 9999.0
	main.meta._speak([["You're a bad friend.", "happy", 0, true, "innocent"], ["You're a bad friend. ", "happy", 3, true, "spam"]])
	while main.bubble_lbl.text.length() < 400 and not main.menus.title.visible:
		if main.meta.waiting_press:
			await create_timer(0.3).timeout
			if shot_wait == 0:
				if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_wait.png")
				shot_wait = 1
			main.meta.press()
		await process_frame
	await process_frame
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_spam.png")
	while not main.menus.title.visible:
		await process_frame
	print("bubble size after cut: ", main.bubble_lbl.get_parent().get_parent().size)
	main.meta.forget()
	quit()
