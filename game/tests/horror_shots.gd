extends SceneTree
## Screenshots of the horror states (distortion levels, faded friends, sleepy friend, Ledger, the scare).
## Run it windowed: --windowed --resolution 1280x720 --position 60,60

func _shot(name: String) -> void:
	await create_timer(0.5).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_%s.png" % name)


func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_horror.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.hz = main.Horror.new()
	main.runs = 19
	main.new_run()  # run 20: phase 3, a few friends faded
	main.do_roll()
	await create_timer(0.8).timeout
	main._distort(1.0)
	main.sleepy[2] = true
	await _shot("h_level1")
	main._distort(1.0)
	await _shot("h_level2")
	main._distort(1.2)
	main.glow = 25.0
	await _shot("h_level3")
	main.hz.notes.append(0)
	main.menus.open_ledger()
	await _shot("h_ledger")
	main.menus.ledger_panel.visible = false
	main.menus.show_title()
	main.menus.play_scare()
	await _shot("h_scare")
	await create_timer(1.2).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_horror.json"))
	quit()
