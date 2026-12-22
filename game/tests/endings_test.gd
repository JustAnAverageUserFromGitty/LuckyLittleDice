extends SceneTree
## Plays every ending start to finish with an auto-clicker. Saves a few screenshots of each.
## Test files only: never touches the real save or Pip's real memory.
var main
var shots := {}

func _snap(id: String, what: String) -> void:
	var n: int = shots.get(id, 0)
	if n >= 4:
		return
	shots[id] = n + 1
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_end_%s_%d.png" % [id, n])
	print("    shot %s_%d: %s" % [id, n, what.replace("\n", " / ").left(90)])

func _drive(id: String, limit := 120.0) -> void:
	var e = main.endings
	var last_big := ""
	var last_txt := ""
	var t := 0.0
	await create_timer(0.4).timeout
	while (e.active or main.memory.active) and t < limit:
		var mem = main.memory
		if mem.active:
			if not mem.choices.is_empty():
				mem.sel = mem.choices.find_custom(func(x): return x["ok"])  # (the kind choices only grey out)
				mem._pick()
			elif mem.box.visible:
				if mem.lbl.visible_characters != -1:
					mem.lbl.visible_characters = -1
				else:
					mem._next_line()
			elif not mem.locked:
				for o in ["present", "phone", "laptop3"]:
					if not mem.flags.has({"present": "opened", "phone": "phone", "laptop3": "dark"}[o]):
						mem._use(o)
						break
		else:
			if e.big.text != "" and e.big.text != last_big and e.big.modulate.a > 0.9:
				last_big = e.big.text
				_snap(id, last_big)
			if e.text.text != "" and e.text.text != last_txt and e.text.visible_characters == -1:
				last_txt = e.text.text
				if shots.get(id, 0) < 2:
					_snap(id, last_txt)
			if e.choice_row.get_child_count() > 0:
				_snap(id, "choice")
				e._choice = 0
			e._go = true
		await create_timer(0.3).timeout
		t += 0.3
	print("  %s: done in %.0fs  (seen: %s)" % [id, t, str(e.seen())])

func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.meta.G.erase("endings")
	main.meta.G.erase("retained")
	main.text_speed = 9999.0
	main.hz.pname = "Sam"
	for id in ["fake", "kind", "retained", "erased", "away"]:
		main.hz.answers.erase("ended")
		if main.menus.title.visible:
			main.menus.title.visible = false
		print("ENDING ", id)
		main.endings.play(id)
		await _drive(id)
	print("ENDING maker (via the 2021 memory)")
	main.menus.title.visible = false
	main.hz.answers.erase("ended")
	main.memory.play("2021")
	await create_timer(4.5).timeout
	await _drive("maker", 200.0)
	print("ENDING june (JUN save after 3 endings): real_count=", main.endings.real_count())
	main.menus._jun_clicked()
	await _drive("june", 150.0)
	main.menus.show_title()
	await create_timer(0.5).timeout
	print("title endings label: ", main.menus.endings_lbl.text, "   title: ", main.menus.title_lbl.text)
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_end_title.png")
	main.meta.G.erase("endings")
	main.meta.G.erase("retained")
	main.meta.save_mem()
	quit()
