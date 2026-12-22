extends SceneTree
var main
var mem

func _clear(limit := 30) -> void:
	for k in limit:
		await create_timer(0.15).timeout
		if not mem.choices.is_empty():
			mem._pick()
		elif mem.box.visible:
			mem.lbl.visible_characters = -1
			mem._next_line()
		elif not mem.locked:
			return

func _shot(n: String) -> void:
	await create_timer(0.2).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_jan_%s.png" % n)

func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	mem = main.memory
	# The console only lets you in after Christmas.
	main.hz.answers.erase("mem_2019-12-24")
	print("before Christmas: ", main.meta.command("remember 2020-01-09")[1][0])
	main.hz.answers["mem_2019-12-24"] = true
	mem.play("2020-01-09")
	await create_timer(4.6).timeout
	await _clear()
	mem.px = 70.0
	await _shot("1_office")
	for o in ["to_hall_jan", "laptop_jan", "window_jan", "laptop_jan"]:
		mem._use(o)
		await _clear()
	await _shot("2_sirens")
	for o in ["to_hall_jan", "front_open", "june_open", "hook", "front_open"]:
		mem._use(o)
		await _clear()
		if o == "june_open":
			mem.px = 330.0
			await _shot("3_hall")
	mem._use("biscuit")
	mem.px = 260.0
	await create_timer(0.2).timeout
	await _shot("4_road")
	await _clear()
	mem.px = 140.0
	await create_timer(0.3).timeout
	await _clear()
	var w := 0
	while not mem.paper_wait and w < 60:
		await create_timer(0.1).timeout
		w += 1
	await _shot("5_paper")
	mem.paper_wait = false
	await create_timer(6.5).timeout
	print("memory done: ", main.hz.answers.get("mem_2020-01-09", false), "   pip: ", main.bubble_lbl.text)
	print("console d_h: ", main.meta.command("type d_h.sav").map(func(x): return x[0]))
	quit()
