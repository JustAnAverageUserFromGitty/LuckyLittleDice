extends SceneTree
## Plays the Maker's three memories like a player: walks, reads, tries the kind choice first.
var main
var mem

func _shot(n: String) -> void:
	await process_frame
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_mem_%s.png" % n)

func _key(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)

func _clear_text() -> void:
	var guard := 0
	while (mem.box.visible or not mem.choices.is_empty()) and guard < 60:
		guard += 1
		if not mem.choices.is_empty():
			# Try a kind (greyed) option first, then take the one that works.
			var kind := -1
			for i in mem.choices.size():
				if not mem.choices[i]["ok"] and not mem.choices[i].get("grey", false):
					kind = i
			mem.sel = kind if kind >= 0 else mem.choices.find_custom(func(x): return x["ok"])
			print("    choose: ", mem.choices[mem.sel]["t"], " (works)" if mem.choices[mem.sel]["ok"] else " (kind: greys out)")
			mem._pick()
		else:
			print("    | ", mem.lbl.text)
			mem.lbl.visible_characters = -1
			mem._next_line()
		await create_timer(0.15).timeout

func _walk(k: Key, sec: float) -> void:
	_key(k, true)
	await create_timer(sec).timeout
	_key(k, false)

func _wait_end() -> void:
	while mem.active:
		await create_timer(0.3).timeout
	print("  END. Pip: ", main.bubble_lbl.text)

func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	mem = main.memory
	print("== 2019-07-16")
	mem.play("2019-07-16")
	await create_timer(5.2).timeout
	await _shot("1_office")
	await _clear_text()
	mem._use("drawing"); await _clear_text()
	mem._use("to_hall"); await _clear_text()
	mem._use("laptop"); await _clear_text()
	mem._use("to_hall"); await _clear_text()
	await _walk(KEY_D, 4.0)
	await _shot("2_hall")
	print("  hall: dad x %d, door x %d" % [mem.px, mem.door_x])
	await _walk(KEY_D, 3.5)
	await _clear_text()
	await _wait_end()
	print("== 2019-12-24")
	mem.play("2019-12-24")
	await create_timer(5.2).timeout
	await _clear_text()
	mem._use("tree"); await _clear_text()
	await _shot("3_living")
	mem._use("june"); await _clear_text()
	mem._use("to_office"); await _clear_text()
	mem._use("laptop2"); await _clear_text()
	await _wait_end()
	print("== 2020-02-14")
	mem.play("2020-02-14")
	await create_timer(5.2).timeout
	await _clear_text()
	await _shot("4_hall_night")
	mem._use("night_door"); await _clear_text()
	mem._use("front_door"); await _clear_text()
	await _walk(KEY_D, 1.0)
	await _clear_text()
	print("  tried walking back to the house: x %d (started 470)" % mem.px)
	await _walk(KEY_A, 3.0)
	await _shot("5_outside")
	await _walk(KEY_A, 7.0)
	print("  near: ", mem.near)
	mem._use("car"); await _clear_text()
	await _wait_end()
	quit()
