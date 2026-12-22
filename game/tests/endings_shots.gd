extends SceneTree
## Quick pictures: Erased (from a real game screen), June's drawing, and the 2021 memory room.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.8).timeout
	var e = main.endings
	main.endings.play("erased")
	for k in 60:
		await create_timer(0.3).timeout
		if e.text.text.begins_with("There"):
			break
		e._go = true
	await create_timer(0.6).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_x_erased.png")
	e._close()
	main.endings.play("june")
	await create_timer(3.0).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_x_june.png")
	e._close()
	main.memory.play("2021")
	await create_timer(4.8).timeout
	main.memory._use("present")
	for k in 12:
		await create_timer(0.2).timeout
		if not main.memory.choices.is_empty():
			main.memory._pick()
		elif main.memory.box.visible:
			main.memory.lbl.visible_characters = -1
			main.memory._next_line()
	main.memory.px = 150.0
	main.memory._say(["14 missed calls. Rae. His sister."])
	await create_timer(0.6).timeout
	main.memory.lbl.visible_characters = -1
	await create_timer(0.1).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_x_2021.png")
	main.meta.G.erase("endings")
	main.meta.save_mem()
	quit()
