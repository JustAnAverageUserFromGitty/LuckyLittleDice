extends SceneTree
## The reveal's audience, mid-applause. Test save only.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_crowd.json"
	main.skip_menu = true
	root.add_child(main)
	root.gui_disable_input = true
	await create_timer(1.0).timeout
	var mo = main.morph
	main.hz.answers["wounds"] = 2
	main.hz.answers["sewn"] = 1
	main.hz.answers["wrapped"] = true
	main._rebuild_faces()
	mo._unwrap()
	var k := 0
	while mo.busy and k < 200:
		await create_timer(0.1).timeout
		k += 1
		if k in [24, 34, 44, 70, 85]:
			if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/show_crowd_%d.png" % k)
	print("CROWD_OK ", k)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_crowd.json"))
	quit()
