extends SceneTree
## Pictures only: the settings screen, F9 at Pip's faces and the pause box of a sequence. -- shots
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await create_timer(1.).timeout
	m.tut=-1
	m.menus.outside_ok=false
	m.menus.open_settings()
	await create_timer(.5).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://settings.png")
	m.menus.settings_panel.visible=false
	m.menus.toggle_dev()
	await create_timer(.5).timeout
	for b in root.find_children("*","Button",true,false):
		if b.text=="After final" and b.is_visible_in_tree():
			var up=b.get_parent()
			while up and not up is ScrollContainer:up=up.get_parent()
			if up:up.ensure_control_visible(b)
	await create_timer(.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://f9.png")
	m.menus.toggle_dev()
	m.events.play("others")
	await create_timer(6.).timeout
	m.events.now.hold(true)
	await create_timer(.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://pause.png")
	print("PASS look")
	quit()
