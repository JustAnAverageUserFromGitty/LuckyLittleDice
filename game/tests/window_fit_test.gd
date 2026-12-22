extends SceneTree

func _init() -> void:
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://fit_%d.json" % Time.get_ticks_usec()
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	assert(root.content_scale_stretch == Window.CONTENT_SCALE_STRETCH_FRACTIONAL)
	for dimensions in [Vector2i(1920, 1080),Vector2i(1920, 1009),Vector2i(1366, 697),Vector2i(2560,1080),Vector2i(1280,720)]:
		root.size = dimensions
		await process_frame
		await process_frame
		var pixels := root.get_final_transform().get_scale() * Vector2(640,360)
		print(root.size, " content ", pixels, " mode ", root.mode, " aspect ", root.content_scale_aspect)
		assert(root.size == dimensions)
		if dimensions.x == 2560:
			assert(root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP)
			assert(pixels.distance_to(Vector2(1920,1080)) < 2.0)
		else:
			assert(pixels.distance_to(Vector2(dimensions)) < 2.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS window fit")
	quit()
