extends SceneTree

func _init() -> void:
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://seat_test_%d.json" % Time.get_ticks_usec()
	root.add_child(m)
	await process_frame
	m.tut = -1
	assert(m.seat.guest == -1)
	for r in [3, 4, 5, 6]:
		m.round_n = r
		m.start_round()
		if r == 5:
			assert(m.seat.guest == -1)
			continue
		var i: int = m.seat.guest
		assert(i == m.seat.rule)
		m.cur = [1, 1, 2, 3, 5]
		var result: Dictionary = m.R.evaluate(m._cur_faces(), m.charms, m.rolls, m.momentum, m.levels, r - 1)
		assert(not m.seat.eligible(m, result.idx))
		m.held[i] = true
		if i == 2:
			assert(not m.seat.eligible(m, result.idx))
			m.held[1] = true
		m.refresh()
		var expected: int = result.total + m.seat.reward
		assert(m.preview_lbl.text.ends_with("= %d" % expected))
		m.do_score()
		assert(m.score == expected)
		assert(m.seat.claim(m, result.idx) == 0)
		assert(m.friend_lbl.text.contains(m.FRIENDS[i].n))
		assert(not m.seat.absence(m, i).is_empty())
	assert(m.tapes.found().has("006") and m.tapes.found().has("m05"))
	assert(m.product.dash_text().contains("Mags"))
	m.meta.open_chat()
	var a = m.meta.archive
	assert(m.scene() and a.tab == 1)
	a.submit("save me a seat")
	assert(m.hz.answers.seat_reply)
	a.select(2)
	a.submit("006")
	assert(a.output.text.contains("sample"))
	assert(a.lookup("Mags").ends_with("1"))
	m.memory._use("june")
	m.memory._next_line()
	m.memory._next_line()
	assert(m.memory.choices.size() == 2)
	m.memory.sel = 1
	m.memory._pick()
	assert(m.hz.answers.sat_with_june)
	assert(a.lookup("december").contains("floor"))
	a.select(0)
	assert(a.terminal.visible and not a.input.visible)
	m.meta._close_console()
	assert(not m.meta.archive_visible())
	var data = JSON.parse_string(FileAccess.get_file_as_string(m.save_path))
	assert(data.horror.answers.seats == [1.0,1.0,1.0,0.0,0.0])
	assert(not str(data).contains("save me a seat"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS seats and archive")
	quit()

