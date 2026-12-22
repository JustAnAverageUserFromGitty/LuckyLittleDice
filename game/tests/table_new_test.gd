extends SceneTree
## New shop items, dares, the cups and the box: -s tests/table_new_test.gd -- items|dares|you|cups|box [shots] [late]
var m
var bad := 0
var a := OS.get_cmdline_user_args()
var shot := 0
func check(ok: bool, what: String):
	print("PASS " if ok else "FAIL ", what)
	if not ok: bad += 1
func secs(s: float):
	var to: float = m.t_time+s
	while m.t_time < to:
		m.glow = maxf(m.glow, 60.)
		await process_frame
func snap(tag: String):
	if not a.has("shots"): return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://tn_%s_%02d.png" % [tag, shot])
	shot += 1
func dice(v: Array, mods := {}):
	for i in 5:
		for j in 6: m.dice[i][j] = {"v": j+1, "mod": ""}
		m.cur[i] = v[i]-1
		if mods.has(i): m.dice[i][m.cur[i]]["mod"] = mods[i]
func f(v: Array, mods := {}) -> Array:
	var o := []
	for i in 5: o.append({"v": v[i], "mod": mods.get(i, "")})
	return o
func press(at: Vector2, down := true):
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	root.push_input(e, true)
func move(at: Vector2):
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	root.push_input(e, true)
	m.touch.mouse = at
func _init():
	if not OS.get_user_data_dir().replace("\\", "/").contains("/.wipe-check/core/"):
		quit(2)
		return
	seed(77)
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut = -1
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.morph.next_at = 9999.
	m.cursor_grab.leave_mouse = true
	for n in [m.arc, m.hiccup, m.props, m.spiral, m.friends, m.memory, m.campaign, m.clock]:
		if n is Node: n.set_process(false)
	await secs(.6)
	if a.has("late"): m.runs = 40
	m.round_n = 3
	m.coins = 30
	m.start_round()
	m.refresh()
	await secs(.4)
	await call("t_"+a[0])
	print("PASS all" if bad == 0 else "FAIL %d" % bad)
	quit(bad)

func t_items():
	var R = m.R
	var e := func(v: Array, charms: Array, ctx := {}, mods := {}) -> Dictionary: return R.evaluate(f(v, mods), charms, 0, 0, {}, 0, ctx)
	var base := func(v: Array) -> Dictionary: return e.call(v, [])
	check(e.call([2,3,5,5,1], ["middle"]).mult == base.call([2,3,5,5,1]).mult+2, "middle child")
	check(e.call([5,5,3,1,2], ["middle"]).mult == base.call([5,5,3,1,2]).mult, "middle child needs the middle die")
	check(e.call([4,1,2,6,4], ["bookends"]).mult == 6 and e.call([4,4,2,6,1], ["bookends"]).mult == 2, "bookends")
	check(e.call([1,1,3,4,6], ["ladder"]).mx == 2. and e.call([1,3,1,4,6], ["ladder"]).mx == 1., "staircase")
	check(e.call([1,2,3,5,6], ["lonely"]).total == (5+6+25)*6, "lonely one")
	check(e.call([6,6,5,4,2], ["heavy"]).mult == 6 and e.call([6,6,5,4,1], ["heavy"]).mult == 2, "full pockets")
	check(e.call([6,6,5,4,2], ["lastlight"], {"left": 1}).mx == 2. and e.call([6,6,5,4,2], ["lastlight"], {"left": 2}).mx == 1., "last light")
	check(e.call([1,1,2,4,5], ["thirteen"]).mx == 3. and e.call([1,1,2,4,6], ["thirteen"]).mx == 1., "thirteen")
	check(e.call([1,1,2,4,5], ["parrot"], {"last": "pair"}).mult == 5 and e.call([1,1,2,4,5], ["parrot"], {"last": "two"}).mult == 2, "say it again")
	check(e.call([1,1,2,4,5], ["nightlight"], {"glow": .5}).mult == 5 and e.call([1,1,2,4,5], ["nightlight"]).mult == 2, "night light")
	check(e.call([1,1,2,4,5], [], {"played": 2}, {0: "moon"}).mult == 6, "moon")
	check(e.call([3,3,2,4,5], [], {}, {0: "shy"}).points == base.call([3,3,2,4,5]).points+25 and e.call([3,3,2,4,5], [], {}, {0: "shy", 2: "plus"}).points == base.call([3,3,2,4,5]).points+10, "shy")
	check(e.call([3,3,2,4,5], [], {"marble": true}).mx == 1.5, "marble")
	# in the game: preview and score agree, and each of them shows in the shop
	dice([2, 2, 4, 5, 6], {0: "heart"})
	m.rolls = 1
	m.glow = 50.
	m.refresh()
	var r: Dictionary = m._evaluate(m._cur_faces())
	m.dares.clear()
	m.target = 99999
	m.do_score()
	check(m.score == r.total and m.glow > 55. and m.glow <= 56.01, "heart sticker gives Glow back (%.1f)" % m.glow)
	m._use_treat("marble")
	m._use_treat("sugar")
	m.glow = 20.
	m._use_treat("tea")
	check(m.glow >= 59., "tea")
	m.start_round()
	dice([2, 2, 4, 5, 6])
	check(m._evaluate(m._cur_faces()).mx == 1.5, "marble on the first hand")
	m.played_hands = 1
	check(m._evaluate(m._cur_faces()).mx == 1., "and only there")
	m.treat["sugar"] = true
	m.dares.begin("straight")
	check(m.dares.pays == 12 and not m.treat.sugar, "sugar doubles one dare")
	m.dares.clear()
	check(e.call([2,5,1,5,2], ["glass"]).mx == 3. and e.call([2,5,1,5,3], ["glass"]).mx == 1., "hand mirror")
	check(e.call([6,6,5,4,2], ["stub"], {"played": 0}).mx == 2. and e.call([6,6,5,4,2], ["stub"], {"played": 1}).mx == 1., "candle stub")
	check(e.call([6,6,5,4,2], ["frame"]).mult == 10 and e.call([6,6,5,4,2], ["frame","a","b","c","d"]).mult == 2, "empty frame")
	check(e.call([6,6,5,5,2], ["button"]).points-e.call([6,6,5,5,2], []).points == 40 and e.call([6,6,5,4,2], ["button"]).points == e.call([6,6,5,4,2], []).points, "loose button")
	check(e.call([1,2,5,5,6], ["tag"]).mult == e.call([1,2,5,5,6], []).mult+4, "name tag")
	m.phase = "shop"
	var ids := []
	for q in R.CHARMS: ids.append({"k": "c", "id": q.id})
	for q in R.FACES: ids.append({"k": "f", "id": q})
	for q in R.ITEMS: ids.append({"k": "i", "id": q})
	ids.append({"k": "b", "id": "box"})
	var fresh := ids.filter(func(q): return q.id in ["middle","bookends","ladder","lonely","heavy","lastlight","thirteen","parrot","nightlight","glass","stub","frame","button","tag","moon","heart","shy","tea","marble","sugar","box"])
	for n in range(1,6):                       # some fears take dice away
		var few:=range(n).map(func(k):return {"v":k+1,"mod":""})
		var r_:Dictionary=preload("res://scripts/rules.gd").evaluate(few,["middle","bookends","ladder","lonely","heavy","lastlight","thirteen","parrot","nightlight","glass","stub","frame","button","tag"],0,0,{},0,{"left":1})
		assert(r_.has("total"),"%d dice"%n)
		if not r_.has("total"):quit(1)
	check(fresh.size() == 21, "twenty-one new things")
	for k in 6:
		m.shop = fresh.slice(k*4, k*4+4)
		m._build_shop()
		m.refresh()
		await secs(.25)
		await snap("shop")
	# the ones Pip would rather not see: bought, picked up, picked up again, sold
	m.coins = 99
	m.charms.clear()
	var U = preload("res://scripts/uneasy.gd")
	for id in U.LINES:
		m.round_n = 3
		m.shop = [{"k": "c", "id": id}]
		m._build_shop()
		m.buy(0)
		check(m.charms == [id] and m.last_line == U.LINES[id][0] if "last_line" in m else m.charms == [id], id+" bought")
		for k in 2:
			m.sel_charm = ""
			m.round_n = 4+k
			m._charm_clicked(id)
			check(m.sel_charm == id, id+" picked up")
			if k == 0 and id in ["glass", "tag"]:
				await secs(1.2)
				await snap("uneasy_"+id)
		m.sell_charm(id)
		check(m.charms.is_empty(), id+" sold")
	m.round_n = 3
	m.coins = 99
	m.shop = [{"k": "f", "id": "moon"}]
	m._build_shop()
	m.buy(0)
	await secs(.4)
	await snap("sticker")
	m.anim_lock = false
	m.apply_sticker(1, 0)
	await secs(1.)
	check(m.dice[1].any(func(q): return q.mod == "moon"), "sticker goes on")

func hand(v: Array, used := 2) -> void:
	dice(v)
	m.rolls = m.round_rolls-used
	m.rolled = used
	m.refresh()
	m.do_score()
	await secs(.1)

func t_dares():
	var plays := {"straight": [[1,2,3,4,6]], "full": [[2,2,3,3,3]], "nosix": [[1,1,2,4,5],[1,1,2,4,5],[1,1,2,4,5]], "sum13": [[1,1,2,4,5]], "same": [[1,1,2,4,5],[2,2,3,4,6]], "once": [[6,6,6,6,5]], "early": [[6,6,6,6,6]]}
	for id in plays:
		m.phase = "play"
		m.round_n = 5
		m.start_round()
		m.dares.begin(id)
		m.target = 99999 if id != "early" else 50
		await secs(.6)
		if id == "straight": await snap("slip")
		var before: int = m.coins
		m.dares.take()
		check(m.coins == before-m.dares.stake and m.dares.taken, id+" taken")
		if id == "nosix": await snap("taken")
		var pays: int = m.dares.pays
		var stake: int = m.dares.stake
		var got: int = m.coins
		for v in plays[id]: await hand(v, 1 if id == "once" else 2)
		var other: int = (3+m.hands) if id == "early" else 0
		check(m.coins == got+pays+other and m.dares.id == "", "%s paid %d for %d" % [id, pays, stake])
	# not managed: the coins stay with Pip, and that is all
	m.phase = "play"
	m.round_n = 5
	m.start_round()
	m.dares.begin("full")
	m.dares.take()
	m.target = 10
	var c: int = m.coins
	await hand([1,1,2,4,5])
	check(m.phase == "shop" and m.coins == c+3+m.hands and m.dares.id == "", "a dare you miss costs only the stake")
	# not taken: gone after the first hand
	m.next_round()
	m.dares.begin("full")
	m.target = 99999
	c = m.coins
	await hand([2,2,3,3,3])
	check(m.coins == c and m.dares.id == "", "a dare you ignore costs nothing")

func t_you():
	for id in ["still", "eyes", "look"]:
		m.phase = "play"
		m.start_round()
		m.dares.begin(id)
		await secs(.6)
		move(Vector2(46, 46) if id == "look" else Vector2(200, 112))
		var c: int = m.coins
		m.dares.take()
		check(m.dares.testing and m.scene(), id+" begins")
		await secs(4.)
		await snap(id)
		await secs(5.6)
		check(m.sfx.duck < .05, id+": the music is gone (%.2f)" % m.sfx.duck)
		await snap(id)
		await secs(3.1)
		check(not m.dares.testing and m.coins == c+5 and m.hush == 1., id+": nothing happens, and it pays")
		await secs(1.6)
		check(not m.dares.dark.visible and not m.scene() and m.sfx.duck > .5, id+": everything is back (%.2f)" % m.sfx.duck)
		await snap(id)
	m.start_round()
	m.dares.begin("still")
	await secs(.6)
	m.dares.take()
	await secs(4.)
	move(Vector2(260, 180))
	await secs(.1)
	check(not m.dares.testing and m.hush == 1. and not m.dares.dark.visible, "moving ends it")

func t_cups():
	m.phase = "shop"
	m._gen_shop()
	m.refresh()
	await secs(.3)
	await snap("door")
	for n in 3:
		m.cups.played = false
		var c: int = m.coins
		m.cups.start()
		check(m.coins == c-2 and m.scene(), "game %d costs 2" % n)
		for k in 200:
			if m.cups.phase_ == "ask": break
			if n == 0 and k % 5 == 0: await snap("cups")
			await secs(.1)
		check(m.cups.phase_ == "ask", "Pip asks")
		var xs: Array = m.cups.cups.map(func(q): return roundi(q.at.x))
		xs.sort()
		check(xs == [92, 200, 308], "each place has a cup")
		var w: int = m.cups.win
		await secs(.4 if not a.has("late") else 3.)
		if n < 2: press(Vector2(12, 100)+m.cups.cups[w].at-Vector2(0, 20))
		else: press(Vector2(12, 100)+m.cups.cups[(w+1) % 3].at-Vector2(0, 20))
		await process_frame
		check(m.cups.phase_ == "lift", "click on a cup")
		for k in 90:
			if not m.cups.open: break
			if n != 1 and k % 8 == 6: await snap("lift%d" % n)
			await secs(.1)
		check(not m.cups.open and not m.scene() and m.hush == 1. and m.coins == c-2+(6 if n < 2 else 0), "game %d is over, %s" % [n, "won" if n < 2 else "lost"])
	check(m.cups.wins == 2 and not m.cups.door.visible, "once per shop")

func t_box():
	m.phase = "shop"
	m.shop = [{"k": "b", "id": "box"}]
	m._build_shop()
	var c: int = m.coins
	m.buy(0)
	check(m.coins == c-2 and m.box.have, "bought")
	m.next_round()
	m.phase = "shop"
	m.next_round()
	await secs(.5)
	m.dares.clear()
	check(m.box.worth() == 6, "worth more for every round (%d)" % m.box.worth())
	await snap("box")
	var at: Vector2 = m.box.position+Vector2(20, 25)
	move(at)
	await process_frame
	press(at)
	await secs(1.2)
	press(at, false)
	await secs(1.)
	check(m.box.lift == 0. and m.hush == 1. and not m.box.emptied, "let go and it falls shut")
	press(at)
	await secs(2.8)
	await snap("box")
	await secs(1.2)
	check(m.sfx.duck < .1, "quiet (%.2f)" % m.sfx.duck)
	await snap("box")
	c = m.coins
	await secs(1.6)
	press(at, false)
	check(m.coins == c+6 and m.box.emptied and m.hush == 1., "coins, and nothing else")
	await snap("box")
	if a.has("late"):
		for k in 3: m.new_hand()
		await secs(.2)
		check(m.box.lift == 0. and m.box.shut_itself, "it is shut again")
		press(at)
		c = m.coins
		await secs(5.6)
		press(at, false)
		check(m.coins == c and not m.box.shut_itself, "still nothing in it")
	m.new_run()
	check(not m.box.have, "gone with the run")
