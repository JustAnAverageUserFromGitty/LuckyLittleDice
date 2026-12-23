extends SceneTree
## Every 3D room of the story, asked for by Pip, made while he plays, entered and left again. The table must be the same afterwards.
## godot --path game --fixed-fps 30 -s tests/story_rooms.gd -- story [F002 F095 ...]     (needs a renderer)
var m
var bad := 0
var tick := 0
var known := [0,0,0,0,0]
var slow: Array = []                           # pictures that took longer than 34 ms while he plays and the room is made
func _tick():
	var now := Time.get_ticks_usec()
	if tick > 0 and now-tick > 34000: slow.append(int((now-tick)/1000.))
	# With the word "why": what the card's programs did in every long picture (canvas, mesh, surface, draw, special) and what was being made.
	var kinds := range(5).map(func(k): return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS+k))
	if tick > 0 and now-tick > 150000 and "why" in OS.get_cmdline_user_args():
		var steps = preload("res://scripts/rooms/room.gd").made_in
		if steps == null: steps = []
		print("  LONG %d ms at %.1f s %s things %d light %s step %d %s" % [(now-tick)/1000., now/1e6, range(5).map(func(k): return kinds[k]-known[k]),
			root.get_child_count(), m != null and m.get_children().any(func(n): return n is SubViewport), steps.size(), str(steps.slice(-1)).left(160)])
	known = kinds
	tick = now

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func check(ok: bool, what: String):
	if not ok:
		bad += 1
		print("FAIL ", what)

func until(f: Callable, secs: float, what: String) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while not f.call():
		if Time.get_ticks_msec() > end:
			check(false, "in time: " + what)
			return false
		await process_frame
	return true

## After the last one there is no table to come back to: his goodbye, and a title screen without him.
func _goodbye():
	var e = m.endings
	e.closes = false
	check(e.active, "his goodbye follows at once")
	m.text_speed = 9999.
	await until(func():
		if e.hint.visible: e._go = true
		if e.choice_row.get_child_count() > 0: (e.choice_row.get_child(0) as Button).pressed.emit()
		return not e.active, 60, "his goodbye ends")
	check(m.menus.title.visible and m.menus.title_mitts.visible and not m.menus.title_pip.visible, "nobody at the table")
	print("ROOM ROUTE9  and his goodbye")

func run():
	preload("res://scripts/rooms/room.gd").leave_mouse = true
	m = load("res://main.tscn").instantiate()
	m.save_path = "user://test_save.json"
	m.skip_menu = true
	root.add_child(m)
	process_frame.connect(_tick)
	preload("res://scripts/core/first_light.gd").strike(m)          # as the game does when it starts with its menu
	for i in 8: await process_frame
	process_frame.disconnect(_tick)
	print("START slow pictures ", slow)
	m.tut = -1
	m.seen_shop = true
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.clock.focused = true
	var c = m.campaign
	check(c.story, "story on")
	var ids: Array = Array(OS.get_cmdline_user_args()).filter(func(a): return a in c.ROUTES)
	if ids.is_empty(): ids = c.ROUTES.filter(func(i): return m.fears.Registry.room_path(i) != "" or i == "M008")
	m.new_run()
	var a: Dictionary = m.hz.answers
	a["group_photo"] = true
	a["fake_end"] = true
	for k in ["admitted", "devlog"]: if not m.hz.meta.has(k): m.hz.meta.append(k)
	a["m013"]["story"] = 37
	a["m013"]["credit"] = 37.0
	for id in ids:
		await until(func(): return not m.busy and not m.anim_lock and not m.scene(), 60, "a quiet table before " + id)
		c.bind_slot()
		var d: Dictionary = c.data()
		d.resolved = {}
		for o in c.ROUTES: if o != id: d.resolved[o] = "completed"
		if id == "ROUTE9": a["m013"]["story"] = 38
		c.sync()
		var from := Time.get_ticks_msec()
		tick = 0
		slow = []
		process_frame.connect(_tick)
		d.room_due = d.seconds + 40.
		if not await until(func():
			c.make_next()
			return is_instance_valid(c.made) and c.made.made_ready, 100, "made ahead: " + id):
			process_frame.disconnect(_tick)
			continue
		if id == "M008": m.phase = "shop"          # the boat comes in the shop, and is made in the round before
		var made_ms := Time.get_ticks_msec() - from
		process_frame.disconnect(_tick)
		slow.sort()
		slow.reverse()
		d.room_due = d.seconds
		check(c.candidate() == id, "%s is next, not %s" % [id, c.candidate()])
		if not await until(func(): return c.pending == id, 40, "its turn: " + id):
			print("  why ", c.last_block, " quiet ", c.quiet, " ", c.safe(), " ", m.clock.essential(m))
			continue
		for i in 40: await process_frame
		check(not m.meta.asking and not (is_instance_valid(m.meta.hall) and m.meta.hall.visible), "nobody asks, and nothing comes before he has rolled: " + id)
		if id != "M008": m.do_roll()
		if not await until(func(): return c.leading, 40, "Pip says it: " + id):
			print("  why ", c.last_block, " calm ", m.flashes.calm, " busy ", m.busy, " says ", m.bubble_lbl.text)
			continue
		var before := [m.cur.duplicate(), m.held.duplicate(), m.score, m.hands, m.rolls, m.round_n, m.coins]
		if not await until(func(): return not c.leading, 10, "and then it starts: " + id): continue
		from = Time.get_ticks_msec()
		var place = func(): return m.dive_room if id == "M008" else m.meta.hall
		if not await until(func(): return is_instance_valid(place.call()) and place.call().visible and c.current == id, 60, "opens: " + id):
			print("  now ", c.current, " ", place.call(), " ", c.data().log.slice(-3))
			continue
		var open_ms := Time.get_ticks_msec() - from
		for i in 60: await process_frame
		if id == "M008": place.call().leave(true) if place.call().has_method("leave") else place.call().done.emit(true)
		else: place.call().leave(true)
		await until(func(): return not is_instance_valid(place.call()) and c.current == "", 40, "closes: " + id)
		check(c.data().resolved.get(id, "") == "completed", id + " counts")
		if id == "ROUTE9":
			await _goodbye()
			continue
		if id == "M008": m.phase = "play"
		check(before == [m.cur, m.held, m.score, m.hands, m.rolls, m.round_n, m.coins], "the table is the same after " + id)
		if m.cur[0] >= 0: m.new_hand()             # he finishes that hand: the next one waits for an empty table
		check(m.process_mode != Node.PROCESS_MODE_DISABLED, "the table goes on after " + id)
		print("ROOM %-7s made %.1f s, open in %.1f s, slow pictures %d %s" % [id, made_ms/1000., open_ms/1000., slow.size(), slow.slice(0,5)])
		if m.fears.active: m.fears.abort()
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS story_rooms" if bad == 0 else "FAIL %d" % bad)
	quit(1 if bad else 0)
