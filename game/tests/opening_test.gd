extends SceneTree
## Pip's opening questions and what the answers change. Headless.
var m
const SAVE := "user://test_opening.json"

func fresh() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	m.start_file(SAVE)
	m.hz.answers.erase("prefs")

func click(i: int) -> void:
	m.menus.opening.row.get_child(i).pressed.emit()

## Answers until the page has no question left. pick gives the button for a question.
func answer_all(pick: Callable) -> int:
	var o = m.menus.opening
	var n := 0
	var now: int = o.list.size()
	while o.at<now:
		click(pick.call(o.list[o.at]))
		n += 1
		while o.locked:
			await process_frame
	return n

func round_ten() -> void:
	m.meta.reset_ui()
	m.tut = -1
	m.phase = "shop"
	m.round_n = 9
	m.next_round()
	m.busy = false

func _init() -> void:
	m = load("res://main.tscn").instantiate()
	m.save_path = SAVE
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	var o = m.menus.opening
	# Five questions, then a choice.
	fresh()
	assert(o.due())
	o.begin()
	assert(o.visible and m.scene() and o.list.size()==5)
	var rolls: int = m.rolls
	m.do_roll()
	assert(m.rolls == rolls)  # the table waits
	m.menus.toggle_pause()
	assert(o.visible and not m.menus.pause_panel.visible)
	assert(await answer_all(func(_q): return 1) == 5)
	assert(o.visible and o.row.get_child_count()==2 and o.row.get_child(1).text == "Ask me 24 more")
	click(0)
	assert(not o.visible and not o.due() and not m.fears.deep())
	assert(m.fears.mode("F001") == "standard" and m.fears.prefs().answers.intro_trail == "nature")
	# The long set: strong once 20 are answered.
	fresh()
	o.begin()
	await answer_all(func(_q): return 0)
	click(1)
	assert(o.deeper and o.list.size()==24)
	assert(await answer_all(func(_q): return 0) == 24)
	assert(m.fears.deep() and m.fears.deep_answers()==24 and o.words.text.contains("know you"))
	click(0)
	var room := {"mild":true,"deep":false}
	m.fears.ready_room(room,"F001")
	assert(room.deep and not room.mild and m.fears.told() != "")
	m.round_n = 10
	m.start_round()
	assert(m.fears.begin("F001") and m.fears.active.deep)
	var f = m.fears.active
	f._end_silence()
	assert(f.silence == "waiting")
	f._end_silence()
	assert(f.silence == "done")
	m.fears.abort()
	# Saved with the file.
	m._save()
	m.start_file(SAVE)
	assert(m.fears.deep() and not o.due())
	# Gentler: a softer F001, and fears with no soft version are left out.
	m.fears.prefs().limits.clear()
	m.fears.taste().set_limit("pursuit","gentle")
	assert(m.fears.mode("F001") == "gentle" and m.fears.allows("F001"))
	var softer := 0
	for id in m.fears.Registry.ids():
		if "pursuit" in m.fears.Registry.info(id).tags and id != "F001":
			assert(not m.fears.allows(id))
			softer += 1
	assert(softer>0)
	m.round_n = 10
	m.start_round()
	m.fears.begin("F001")
	assert(m.fears.active.mild and not m.fears.active.deep)
	for n in 20:
		m.new_hand()
		m.do_roll()
		m.cancel_die_motion()
		assert(m.fears.hidden.count(true) == 1)
	m.fears.abort()
	# Left out: no workshop, and the story still reaches the door.
	m.fears.taste().set_limit("pursuit","avoid")
	assert(not m.fears.allows("F001"))
	round_ten()
	assert(not m.meta._hall_due() and m.fears.active == null)
	for n in 400:
		if m.meta.asking:
			break
		await process_frame
	assert(m.meta.asking and m.hz.answers.door_asked)
	m.meta._answer(1)
	assert(not m.fears.room_done("F001"))
	# Every topic really removes every fear that has it.
	for tag in m.fears.taste().DB.TOPICS:
		m.fears.prefs().limits.clear()
		m.fears.taste().set_limit(tag,"avoid")
		for id in m.fears.Registry.ids():
			assert(m.fears.allows(id) == not (tag in m.fears.Registry.info(id).tags))
	# Skipping, stopping early, closing halfway, and damaged answers.
	fresh()
	o.begin()
	o._enough()
	assert(not o.visible and not o.due() and m.fears.mode("F001") == "standard")
	fresh()
	o.begin()
	click(0)
	m._save()
	o.hide()
	m.start_file(SAVE)
	assert(o.due())
	o.begin()
	assert(o.list.size()==4)  # carries on where it stopped
	o._enough()
	for bad in [3,"x",{"answers":5,"limits":{"dark":"banana","cheese":"avoid"},"finished":"no"}]:
		m.hz.answers.prefs = bad
		assert(m.fears.allows("F001") and m.fears.prefs().limits.is_empty())
	# The list in the pause menu.
	m.menus.open_topics()
	assert(m.menus.topic_grid.get_child_count()==16)
	m.menus.topic_grid.get_child(0).pressed.emit()
	m.menus.topic_grid.get_child(0).pressed.emit()
	assert(m.fears.prefs().limits.dark == "avoid")
	m.menus.toggle_pause()
	assert(not m.menus.topics.visible)
	m.meta.reset_ui()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS opening questions and fear filter")
	quit()
