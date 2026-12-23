extends SceneTree
## From the table into a 3D room as the story does it: his own roll, one line, and the table turns. In real time, alone, no --fixed-fps:
##   -s tests/way_from_table.gd -- story          he has left F001 early, so F002 comes next. It has to be ready all the same
##   -s tests/way_from_table.gd -- story hall     straight into F001
## Prints every picture over 34 ms, by moment.
var m
var c
var note := "start"
var was := 0
var hist := {}
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func tick():
	var now := Time.get_ticks_usec()
	if was:
		if not hist.has(note): hist[note] = []
		hist[note].append((now-was)/1000.)
	was = now

func until(f: Callable, secs: float, what: String) -> bool:
	var end := Time.get_ticks_msec()+int(secs*1000)
	while not f.call():
		if Time.get_ticks_msec() > end:
			print("FAIL in time: ",what,"  block ",c.last_block," pending ",c.pending," quiet ",c.quiet)
			quit(1)
			return false
		await process_frame
	return true

## Its turn has come, he rolls, the dice land, Pip says it. Nobody asks.
func said(id: String) -> bool:
	c.quiet = 60.
	if not await until(func(): return c.pending == id, 25, "its turn: "+id): return false
	m.do_roll()
	if not await until(func(): return c.leading, 40, "Pip says it: "+id): return false
	if m.meta.asking: print("FAIL he is asked")
	return await until(func(): return not c.leading, 10, "it starts: "+id)

func run():
	preload("res://scripts/rooms/room.gd").leave_mouse = true
	m = load("res://main.tscn").instantiate()
	m.save_path = "user://test_save.json"
	m.skip_menu = true
	root.add_child(m)
	load("res://scripts/core/first_light.gd").strike(m)
	process_frame.connect(tick)
	for i in 8: await process_frame
	m.tut = -1
	m.seen_shop = true
	m.menus.outside_ok = false
	m.mic.allowed = false
	c = m.campaign
	m.new_run()
	c.bind_slot()
	var a: Dictionary = m.hz.answers
	a["group_photo"] = true
	a["m013"]["hands"] = 40
	for i in 2: if not m.hz.meta.has("love_%d"%i): m.hz.meta.append("love_%d"%i)
	c.sync()
	c.data().photo_hand = 0                   # he found the photo long ago
	c.data().intro_after = 0
	m.clock.focused = true
	var hall := "hall" in OS.get_cmdline_user_args()
	if not hall: c.data().starts["F001"] = 1
	if true:
		note = "made while he plays"
		var since := Time.get_ticks_msec()
		while Time.get_ticks_msec()-since < 30000 and not (is_instance_valid(c.made) and c.made.made_ready):
			m.clock.focused = true
			await process_frame
		print("READY %s after %.1f s" % [is_instance_valid(c.made) and c.made.made_ready, (Time.get_ticks_msec()-since)/1000.])
	note = "his roll and the line"
	if not await said("F001" if hall else "F002"): return
	note = "from the line to the room"
	var pressed := Time.get_ticks_msec()
	if not await until(func(): return is_instance_valid(m.meta.hall) and m.meta.hall.visible, 30, "the room opens"): return
	var took := (Time.get_ticks_msec()-pressed)/1000.
	note = "first 12 seconds inside"
	await create_timer(12., true, false, true).timeout
	process_frame.disconnect(tick)
	for k in hist:
		var slow: Array = hist[k].filter(func(x): return x > 34.)
		var most := 0.
		for x in hist[k]: most = maxf(most, x)
		slow.sort()
		slow.reverse()
		print("TIME %s: %d pictures, longest %d ms, %d over 34 ms: %s" % [k, hist[k].size(), most, slow.size(), str(slow.slice(0,10).map(func(x): return int(x)))])
	print("OPENS in %.2f s" % took)
	print("PASS way_from_table")
	quit()
