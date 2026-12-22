extends "res://tests/endings_test.gd"
## The two endings that endings_test reaches through a memory, played directly.
func _init():
	main=load("res://main.tscn").instantiate()
	main.save_path="user://test_save.json"
	main.skip_menu=true
	root.add_child(main)
	await create_timer(.6).timeout
	main.text_speed=9999.
	for id in ["maker","june"]:
		main.menus.title.visible=false
		main.endings.play(id)
		await _drive(id)
		assert(main.endings.has_seen(id))
	print("PASS maker and june")
	quit()
