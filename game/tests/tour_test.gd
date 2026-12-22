extends SceneTree
## Clicks through the whole Story Tour like a player would. Never opens Notepad.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	root.add_child(main)
	await create_timer(0.6).timeout
	main.menus.scare_layer.visible = false
	var t = main.tour
	for st in t.steps:
		if st[0].contains("letter") or st[0].contains("folder opened"):
			st[1] = func(): main.say("(test: steps that open Notepad or Explorer are skipped)", "normal")
	t.start()
	var shots := [14]
	while t.active:
		var n: int = t.step
		var waited := 0.0
		await create_timer(0.8).timeout
		if n in shots:
			if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_tour_%d.png" % n)
		while t.next_btn.disabled and waited < 120.0:
			if main.meta.asking:
				main.meta._answer(0)
			elif main.meta.in_room:
				main.meta.leave_room()
			elif main.meta.speaking:
				main.meta.press()
			elif main.endings.active:
				main.endings._go = true
				if main.endings.choice_row.get_child_count() > 0:
					main.endings._choice = 0
			elif main.memory.active and not main.memory.locked:
				main.memory._end("(test skip)", "(test)")
			await create_timer(0.5).timeout
			waited += 0.5
		print("step %d ok%s  run %d  | %s" % [n, " (STUCK)" if waited >= 120.0 else "", main.runs, t.cap.text.left(60)])
		for w in root.get_children():
			if w is Window and w != root:
				w.queue_free()  # close the outside windows quickly
		t.next()
	print("tour finished, title visible: ", main.menus.title.visible, "  tour memory off: ", not main.meta.tour)
	quit()
