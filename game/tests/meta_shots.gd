extends SceneTree
## Screenshots of the meta horror: a question, June's room (early and late), the dev panel, the console window.
## Run it windowed. It does NOT open Notepad.

func _shot(name: String, vp: Viewport = null) -> void:
	await create_timer(0.6).timeout
	var v: Viewport = vp if vp else root.get_viewport()
	if DisplayServer.get_name() != "headless": v.get_texture().get_image().save_png("res://tests/shot_%s.png" % name)


func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_meta.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.hz = main.Horror.new()
	main.hz.meta = ["name", "fav", "alone", "home", "see", "realname", "stay", "room2", "out", "note"]
	main.runs = 21
	main.new_run()
	main.meta.run_event("fav")
	await _shot("m_question")
	main.meta._answer(1)
	main.meta.enter_room(1)
	await create_timer(2.2).timeout
	main.meta._look("draw0")
	await _shot("m_room1")
	main.meta.room.visible = false
	main.meta.in_room = false
	main.meta.enter_room(2)
	await create_timer(2.2).timeout
	main.meta._look("note")
	await _shot("m_room2")
	main.meta.reset_ui()
	main.menus.toggle_dev()
	await _shot("m_dev")
	main.menus.toggle_dev()
	main.meta.show_shell()
	await create_timer(4.5).timeout
	await _shot("m_console", main.meta.shell.popup)
	main.meta.show_desk_pip()
	await _shot("m_desk", main.meta.desk_pip)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_meta.json"))
	quit()
