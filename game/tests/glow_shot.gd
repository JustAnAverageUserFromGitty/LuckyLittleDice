extends SceneTree
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_glow.json"
	main.skip_menu = true
	root.add_child(main)
	root.gui_disable_input = true
	await create_timer(1.0).timeout
	main.glow = 40.0
	await create_timer(0.3).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/show_glow_in_panel.png")
	print("GLOW_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_glow.json"))
	quit()
