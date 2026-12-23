extends SceneTree
## The full game's story with nobody helping: when does each 3D fear come up? Headless, five pictures a second, a person's pace (4 s an action).
## godot --headless --fixed-fps 5 --path game -s tests/story_route.gd -- story [hours] [skip] [keep]
## The rooms themselves can't open without a screen: each one counts as finished five minutes later. `skip` leaves every one out instead.
var m
var secs := 0.0
var bad := 0

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func check(ok: bool, what: String):
	if not ok:
		bad += 1
		print("FAIL ", what)

func run():
	var args := OS.get_cmdline_user_args()
	var hours := 3.0
	for a in args:
		if a.is_valid_float(): hours = float(a)
	seed(4812)
	m = load("res://main.tscn").instantiate()
	m.save_path = "user://test_save.json"
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	check(m.campaign.story and m.campaign.enabled and m.clock.enabled, "the story is on by itself")
	check(m.campaign.ROUTES.size() == 15, "all of them")
	m.tut = -1
	m.seen_shop = true
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.skip_menu = false
	m.clock.focused = true
	var c = m.campaign
	var went := []
	var stage := 0
	var next_at := 0.0
	var known := 0
	var stuck := 0.0
	var runs := 0
	while secs < hours * 3600.0:
		await process_frame
		var dt: float = m.get_process_delta_time()
		secs += dt
		stuck += dt
		if m.arc_stage() != stage:
			stage = m.arc_stage()
			print("%5.1f min  stage %d  run %d round %d" % [secs/60., stage, m.played_runs(), m.round_n])
		if c.live() and c.data().facts.size() != known:
			known = c.data().facts.size()
			print("%5.1f min  found %s" % [secs/60., c.data().facts[-1]])
		if stuck > 120.0:
			print("STUCK ", m.phase, " scene ", m.scene(), " asks ", m.meta.asking, " says ", m.bubble_lbl.text, " ", [m.morph.busy,m.arc.busy,m.meta.blocking(),m.memory.active,m.friends.busy,m.spiral.active,m.endings.active,m.meta.speaking], " more ", [m.album.visible,m.cups.open,m.dares.testing,m.offer.active,m.props.visiting,m.puppet.active,m.smack.active,m.tour.active,m.arc.admitting,m.events.active,m.menus.blocking()])
			for p in ["mic_test","mic_panel","wipe_dialog","warning","title","settings_panel","pause_panel","ledger_panel","scare_layer","tapes_panel","opening","topics"]:
				if m.menus.get(p) != null and m.menus.get(p).visible: print("  open: ", p)
			bad += 1
			break
		if m.meta.archive_visible():
			_key(KEY_ESCAPE, m.meta._console_key)
			continue
		if m.meta.speaking:
			m.meta.press()
			continue
		if m.endings.active:
			_key(KEY_ENTER, m.endings._input)
			if m.endings.choice_row.get_child_count() > 0: m.endings.choice_row.get_child(0).pressed.emit()
			continue
		if args.has("why") and int(secs) % 60 == 0 and int(secs - dt) % 60 != 0:
			print("WHY %.1f ready %s essential %s quiet %.1f calm %s busy %s scene %s phase %s block %s" % [secs/60., m.clock.ready(m), m.clock.essential(m), m.clock.quiet, m.flashes.calm, m.busy, m.scene(), m.phase, c.last_block])
		if m.menus.title.visible:
			print("%5.1f min  an ending, back at the title: %s" % [secs/60., m.meta.G.get("endings", [])])
			m.menus.title.hide()
			m.start_file(m.save_path)
			for i in 5: await process_frame
			stuck = 0.
			continue
		if c.leading and c.pending != "":              # no renderer here: he says it, and the room itself is left out
			var id: String = c.pending
			check(not m.meta.asking, "nobody asks about " + id)
			check(id == "M008" or m.cur[0] >= 0, "his dice lie there for " + id)
			went.append(id)
			print("%5.1f min  >> %-7s run %d round %d stage %d  \"%s\"" % [secs/60., id, m.played_runs(), m.round_n, m.arc_stage(), m.bubble_lbl.text])
			stuck = 0.
			c.pending = ""
			while c.leading: await process_frame
			c.data().resolved[id] = "skipped" if args.has("skip") else "completed"
			c.reserve(id)
			if not args.has("skip"): secs += 300.
			if id == "ROUTE9": break
			continue
		if secs < next_at: continue
		next_at = secs + 4.0
		if m.meta.asking and m.meta.ask_box.visible:
			if m.meta.name_edit.visible: m.meta.name_edit.text = "Test"
			for b in m.meta.ask_row.get_children():
				if b is Button and b.visible and not b.disabled:
					b.pressed.emit()
					break
			stuck = 0.
			continue
		if m.busy or m.anim_lock or m.scene() or m.menus.blocking_menu(): continue
		stuck = 0.
		match m.phase:
			"play":
				if m.cur[0] < 0: m.do_roll()
				elif m.rolls > 0 and not m.held.all(func(x): return x):
					var faces: Array = m._cur_faces()
					for i in 5:
						if not m.held[i] and faces[i].v >= 5: m.hold(i)
					if not m.held.all(func(x): return x): m.do_roll()
				else: m.do_score()
			"shop":
				if args.has("keep") and randf() < .6:
					for j in m.shop.size():
						if m.shop[j].k == "c" and m.coins >= m._item(m.shop[j]).c:
							m.buy(j)
							break
				m.next_round()
			"over":
				runs += 1
				m.retry_after_loss()
	print("DELAYS ", c.data().delays)
	print("ORDER ", went)
	print("%.1f min, %d runs, hands %d, still to come %s" % [secs/60., runs, int(m.hz.answers.get("m013",{}).get("hands",0)), c.ROUTES.filter(func(i): return not c.data().resolved.has(i))])
	check(went.size() >= 8, "enough of them came up")
	check(went.slice(0,1) == ["F001"], "the workshop first")
	if args.has("whole"): check("ROUTE9" in went, "the last one came")
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS story_route" if bad == 0 else "FAIL %d" % bad)
	quit(1 if bad else 0)

func _key(k: int, to: Callable):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	to.call(e)
