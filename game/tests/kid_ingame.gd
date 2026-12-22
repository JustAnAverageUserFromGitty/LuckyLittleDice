extends SceneTree
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.8).timeout
	main.endings.play("june")
	await create_timer(3.5).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_kid_june.png")
	main.endings._close()
	main.memory.play("2021")
	await create_timer(4.8).timeout
	main.memory._use("present")
	for k in 8:
		await create_timer(0.25).timeout
		if not main.memory.choices.is_empty():
			main.memory._pick()
			break
		main.memory.lbl.visible_characters = -1
		main.memory._next_line()
	await create_timer(0.6).timeout
	main.memory.lbl.visible_characters = -1
	await create_timer(0.1).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_kid_present.png")
	main.meta.G.erase("endings")
	main.meta.save_mem()
	quit()
