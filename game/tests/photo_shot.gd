extends SceneTree
## The group photo: the big developing picture, then on the table. Test save only.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_photo.json"
	main.skip_menu = true
	root.add_child(main)
	root.gui_disable_input = true
	await create_timer(1.0).timeout
	main.hz.answers["group_photo"] = false
	main.arc.group_photo()
	await create_timer(4.6).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/show_photo_big.png")
	await create_timer(5.0).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/show_photo_table.png")
	var img: Image = main.props.group_img(main)
	img.resize(240, 280, Image.INTERPOLATE_NEAREST)
	img.save_png("res://tests/show_photo_closeup.png")
	assert(main.props.nodes["group"].visible, "the photo is on the table")
	print("PHOTO_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_photo.json"))
	quit()
