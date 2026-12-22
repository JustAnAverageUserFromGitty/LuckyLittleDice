extends SceneTree
## Plays The Warning Email (M041) from the card to the next roll. -- [gentle] [shots] [film] [wait] [leave]
## wait: never clicks the second message. leave: pauses in the middle, checks that everything stops, and leaves.
var m
var e
var args := OS.get_cmdline_user_args()
var n_shot := 0
var outcome := ""

func _init() -> void:
	if not OS.get_user_data_dir().replace("\\", "/").contains("/.wipe-check/core/"):
		quit(2)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	call_deferred("run")

func check(ok: bool, what: String) -> void:
	if not ok:
		print("FAIL ", what)
		quit(1)
		assert(false, what)

func key(code: Key) -> void:
	var k := InputEventKey.new()
	k.keycode = code
	k.pressed = true
	root.push_input(k, true)

func shot(id: String) -> void:
	if args.has("shots"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://mail_%02d_%s.png" % [n_shot, id])
		n_shot += 1

func board() -> Array:
	return [m.phase, m.round_n, m.coins, m.score, m.hands, m.rolls, m.cur.duplicate(), m.held.duplicate()]

func run() -> void:
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut = -1
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.cur = [3, 2, 1, 4, 0]
	m.refresh()
	await create_timer(2.0).timeout
	var before := board()
	m.events.finished.connect(func(_id, how, _data): outcome = how)
	check(m.events.play("email", {"gentle": args.has("gentle")}), "opens")
	e = m.events.now
	await create_timer(1.0).timeout
	check(not e.chosen, "waits for an answer")
	await shot("card")
	if args.has("film"):
		await create_timer(2.0).timeout
	e._choose("reduced" if args.has("gentle") else "full")
	check(e.soft == args.has("gentle"), "version")
	var next := 0.0
	var started: float = e.t
	var far := 0.0
	var far_at := 0.0
	var apart := 0.0
	var torn := {}
	var stance := []
	var steady := []
	while is_instance_valid(e) and not e.over:
		await process_frame
		if not is_instance_valid(e) or e.over:
			break
		check(e.t < started + 260.0, "ends, stuck at %s" % e.t)
		for s in 2:
			# A hand that is down stays down: it may not slip while it carries weight.
			var h: Dictionary = e.body.hands[s]
			if h.down and h.u >= 1.0 and not e.stuck.has(s) and not e.falling:
				apart = maxf(apart, h.at.distance_to(h.to))
			var f: Dictionary = e.body.feet[s]
			if f.down and f.u >= 1.0 and not e.falling:
				apart = maxf(apart, f.at.distance_to(f.to))
			if e.body.arms > 0.9 and h.down and h.u >= 1.0 and not e.falling:
				var long: float = e.body.wrist(s).distance_to(e.body.shoulder(s)) / (54.0 * e.body.size)
				if long > far:
					far = long
					far_at = e.t - started
		if e.body.goal != null and e.body.arms > 0.9:
			var off: Vector2 = -e.body.heading.orthogonal()
			stance.append((e.body.hands[1].at - e.body.hands[0].at).dot(off) / e.body.size)
			steady.append(e.body.hands.any(func(h): return h.u >= 1.0) or e.body.feet.any(func(h): return h.u >= 1.0))
		for k in e.panes:
			if e.panes[k].torn:
				torn[k] = true
		var u: float = e.t - started
		var dense: bool = args.has("dense") and ((u > 10.0 and u < 14.8) or (u > 18.0 and u < 22.4) or (u > 49.0 and u < 54.0) or (u > 58.0 and u < 60.4))
		if e.t >= next and (dense or not args.has("dense")):
			next = e.t + (0.2 if dense else 1.5)
			await shot("%05.1f" % (e.t - started))
		if args.has("leave") and e.t > started + 22.0:
			key(KEY_ESCAPE)
			await process_frame
			var was: float = e.t
			var sits: Vector2 = e.body.at
			for i in 20:
				await process_frame
			check(e.held and e.t == was and e.body.at == sits, "Esc stops everything")
			check(e.players.all(func(p): return not is_instance_valid(p) or p.stream_paused), "and every sound")
			await shot("paused")
			e._set_loud(0.1)
			key(KEY_ESCAPE)
			await process_frame
			check(not e.held, "Esc goes on")
			key(KEY_F9)
			break
		if e.toast_text.text.contains("Click") and not e.clicked and not args.has("wait"):
			await create_timer(1.2).timeout
			if is_instance_valid(e):
				e.clicked = true
	for i in 30:
		await process_frame
	check(m.events.active == "" and not m.scene(), "gone")
	check(outcome == ("cancelled" if args.has("leave") else "completed"), "outcome %s" % outcome)
	check(board() == before, "the hand is as it was")
	check(m.pip_rect.self_modulate.a == 1.0, "Pip is back")
	if not args.has("leave"):
		check(torn.size() == 3, "three windows torn: %s" % [torn.keys()])
		check(apart < 0.01, "hands and feet don't slide: %s" % apart)
		check(far < 1.1, "no arm stretches: %.2f at %.1f s" % [far, far_at])
		stance.sort()
		check(stance[stance.size() / 2] > 40.0, "stands wide: %s" % stance[stance.size() / 2])
		print("CRAWL hands apart, narrowest tenth %.0f, middle %.0f. Something holding %.1f%% of the time" % [stance[stance.size() / 10], stance[stance.size() / 2], 100.0 * steady.count(true) / steady.size()])
	await shot("after")
	if args.has("film"):
		await create_timer(3.0).timeout
	print("PASS email ", args, " reach %.2f of the arm" % far)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
