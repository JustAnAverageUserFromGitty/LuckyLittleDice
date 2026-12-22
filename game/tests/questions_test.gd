extends SceneTree

func _init() -> void:
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	var path := "user://questions_%d.json" % Time.get_ticks_usec()
	m.save_path = path
	root.add_child(m)
	await process_frame
	var q = m.meta
	m.menus.outside_ok = false
	q._later(0.2, q.run_event.bind("alone"))
	var other := path + ".other"
	m.start_file(other)
	await create_timer(0.4).timeout
	assert(not q.asking and q.pending_question == "" and not m.hz.meta.has("alone"))
	var tap := InputEventMouseButton.new()
	tap.pressed = true
	tap.button_index = MOUSE_BUTTON_LEFT
	for j in 25:
		m._poke_pip(tap)
		assert(not m.bubble_lbl.text.contains("take it off"))
	assert(not m.morph.busy)
	m.tut = -1
	m.hz.answers["played"] = 2
	m.hz.answers["story"] = 6.0
	q.on_new_run()
	assert(q.pending_question == "name")
	q.hand_scored()
	assert(not q.asking)
	q.hand_scored()
	await create_timer(2.9).timeout
	assert(q.asking and q.name_edit.visible)
	q._answer(0)
	m.hz.answers["played"] = 3
	q.on_new_run()
	assert(q.pending_question == "")
	for id in ["birthday", "label", "fav"]:
		q.run_event(id)
		await process_frame
		await process_frame
		assert(q.ask_box.get_global_rect().end.x <= 640)
		q._answer(q.ask_row.get_child_count() - 1)
		assert(not q.asking)
	q.run_event("best")
	for j in 3:
		q.ask_row.get_child(1).pressed.emit()
		await process_frame
		assert(q.asking and q.pushback == j + 1)
	assert(not q.ask_row.get_child(1).visible)
	q.ask_row.get_child(2).pressed.emit()
	assert(not q.asking)
	for file in [path, other]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS new file, question pacing, taps, optional answers and pushback")
	quit()
