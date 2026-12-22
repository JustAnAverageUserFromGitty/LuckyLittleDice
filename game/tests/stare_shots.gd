extends SceneTree
## Screenshots: the stare, and the pause menu that isn't safe any more. Checks the cue sound exists.
## Run windowed: --windowed --resolution 1280x720 --position 60,60

func _shot(name: String) -> void:
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_%s.png" % name)


func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_stare.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.hz = main.Horror.new()
	main.runs = 4
	main.new_run()  # phase 2, cute art
	main.do_roll()
	await create_timer(0.8).timeout
	main.flashes.stare(2.0)
	await create_timer(0.3).timeout
	await _shot("stare")
	await create_timer(2.2).timeout
	assert(not main.staring, "stare should end by itself")
	main.hz.fade = [3, 0, 0, 0, 0]
	main.hz.steps = 3
	main.runs = 11
	main.new_run()  # phase 3, Bo is gone
	await create_timer(0.5).timeout
	main.hz.meta.erase("pause_wrong")
	main.menus.toggle_pause()
	await create_timer(0.4).timeout
	assert(main.flashes.pause_wrong, "first pause in phase 3 should be wrong")
	await _shot("pause_wrong")
	main.menus.toggle_pause()
	await create_timer(0.3).timeout
	assert(not main.staring and not main.flashes.pause_wrong, "unpause should put it back")
	await _shot("pause_after")
	assert(main.sfx.streams.has("chime") and main.sfx.streams.has("step"))
	# The follower: a sliver at the right edge (mouse is on the left).
	main.runs = 30
	main.new_run()
	await create_timer(0.3).timeout
	main.meta.asking = false  # (a question from Pip may have popped up; close it for the picture)
	main.meta.blocker.visible = false
	main.follower.peek()
	main.follower.hold = 5.0
	await create_timer(0.5).timeout
	print("PEEK showing=", main.follower.showing, " vis=", main.follower.fig.visible, " pos=", main.follower.fig.position, " block=", main.menus.blocking(), " asking=", main.meta.asking, " speaking=", main.meta.speaking)
	await _shot("peek")
	main.follower._hide(true)
	# The table things, after a lot of time has passed.
	for k in 12:
		main.props.nudge("dev")
	await create_timer(0.2).timeout
	await _shot("props_moved")
	main.follower.caught()
	await create_timer(0.1).timeout
	await _shot("caught")
	print("STARE_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_stare.json"))
	quit()
