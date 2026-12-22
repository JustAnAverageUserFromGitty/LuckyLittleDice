extends SceneTree
## Opens the game, takes screenshots of each screen, saves them to tests/, and closes.
## Run it windowed so the screen does not flash: --windowed --resolution 1280x720 --position 60,60

func _shot(name: String) -> void:
	await create_timer(0.6).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_%s.png" % name)


func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.do_roll()
	await create_timer(0.8).timeout
	main.hold(1)
	await _shot("play")
	main.score = main.target - 1
	main.do_score()
	await create_timer(2.0).timeout
	main.coins = 50
	for j in main.shop.size():
		if main.shop[j]["k"] == "f":
			main.buy(j)
			break
	await _shot("shop")
	main.menus.toggle_dev()
	await _shot("dev")
	main.menus.toggle_dev()
	main.menus.toggle_pause()
	await _shot("pause")
	main.menus.open_settings(false)
	await _shot("settings")
	main.menus.settings_panel.visible = false
	main.menus.show_title()
	await _shot("title")
	quit()
