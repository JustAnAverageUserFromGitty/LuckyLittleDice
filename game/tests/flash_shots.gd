extends SceneTree
## Screenshots of every flash picture (held long enough to capture), and the room changing over many runs.
## Run windowed: --windowed --resolution 1280x720 --position 60,60

func _shot(name: String) -> void:
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_%s.png" % name)


func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_flash.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.hz = main.Horror.new()
	main.runs = 1
	main.new_run()
	await create_timer(0.4).timeout
	await _shot("room_run2")
	main.hz.fade = [3, 1, 0, 0, 0]
	main.hz.steps = 4
	main.hz.pname = "Sam"
	main.runs = 39
	main.new_run()
	main.do_roll()
	await create_timer(0.8).timeout
	await _shot("room_run40")
	for k in main.flashes.KINDS.keys():
		main.flashes.flash(k, 0.5)
		await create_timer(0.2).timeout
		await _shot("flash_" + k)
		await create_timer(0.5).timeout
	# The automatic flow: arm one and roll.
	main.flashes.armed = true
	main.do_roll()
	await create_timer(1.0).timeout
	print("FLASH_OK showing=", main.flashes.showing, " effects=", main.uncanny)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_flash.json"))
	quit()
