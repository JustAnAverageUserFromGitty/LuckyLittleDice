extends SceneTree
## Screens: content warning, privacy page, fake message. Never writes the real settings file.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.menus.show_warning()
	await create_timer(0.3).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_warn_1.png")
	main.menus.asked_privacy = false
	main.menus._privacy_page()
	await create_timer(0.3).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_warn_2.png")
	main.menus.warning.visible = false
	main.menus.apps_ok = true
	print("chat app open: ", await main.meta.messenger_open())
	main.meta.fake_message()
	await create_timer(1.0).timeout
	if DisplayServer.get_name() != "headless": main.meta.toast.get_texture().get_image().save_png("res://tests/shot_toast.png")
	await create_timer(2.2).timeout
	print("pip: ", main.bubble_lbl.text)
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_toast_pip.png")
	await create_timer(5.5).timeout
	print("toast gone: ", not main.meta.toast.visible)
	quit()
