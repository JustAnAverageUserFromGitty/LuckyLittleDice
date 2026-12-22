extends SceneTree
## The fear system and the F001 dark round, with the real dice game around them.
## Run with a disposable APPDATA: godot --headless --path game --fixed-fps 30 -s res://tests/fear_test.gd

const Registry := preload("res://scripts/fears/registry.gd")
const SAVE := "user://test_fears.json"
var m
var checks := 0
var failed := 0


## A fear made only for this test, to prove a new one needs no change in main.gd.
class Generous extends "res://scripts/fears/modifier.gd":
	func goal_scale() -> float:
		return 0.5
	func bonus(_r: Dictionary) -> int:
		return 7


func ok(what: String, good: bool) -> void:
	checks += 1
	if not good:
		failed += 1
		print("FAIL  ", what)


func fresh() -> void:
	if m:
		m.queue_free()
		await process_frame
	m = load("res://main.tscn").instantiate()
	m.save_path = SAVE
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	m.tut = -1
	m.seen_shop = true
	m.menus.outside_ok = false


## A quiet table on round n, with no story event in the way.
func table(n := 10) -> void:
	m.meta.reset_ui()
	m.fears.abort()
	m.round_n = n
	m.hz.fade = [0, 0, 0, 0, 0]
	m.sleepy = [false, false, false, false, false]
	m.start_round()
	m.busy = false
	m.glow = 100.0
	m.refresh()


func roll() -> void:
	m.do_roll()
	m.cancel_die_motion()  # skip the throw animation
	m.refresh()


func set_dice(values: Array, dark := []) -> void:
	for i in 5:
		m.cur[i] = values[i] - 1
		m.fears.hidden[i] = dark.has(i)
	m.refresh()


func dark_count() -> int:
	return m.fears.hidden.count(true)


func _init() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	await fresh()
	await registry_checks()
	await dark_checks()
	await steady_checks()
	await compatibility_checks()
	await progress_checks()
	await dev_checks()
	for player in m.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
	m.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("%s fears: %d checks, %d failed" % ["PASS" if failed == 0 else "FAIL", checks, failed])
	quit(0 if failed == 0 else 1)


func registry_checks() -> void:
	var ids := Registry.ids()
	ok("100 fears are registered", ids.size() == 100)
	var unique := {}
	for id in ids:
		unique[id] = true
		ok(id + " has a title", str(Registry.info(id).get("title", "")) != "")
	ok("every id is unique", unique.size() == 100)
	ok("F001 is playable", Registry.playable() == ["F001"])
	ok("F001 has a room", Registry.room_path("F001") != "")
	ok("an unknown fear is refused", Registry.info("F999").is_empty() and Registry.rule_path("F999") == "" and not m.fears.begin("F999"))
	ok("a fear without a rule is refused", not m.fears.begin("F015") and m.fears.active == null)
	# A new rule works through the hooks alone.
	table(5)
	var goal: int = m.target
	var fear := Generous.new()
	fear.m = m
	fear.fears = m.fears
	fear.id = "F015"
	m.fears.active = fear
	m.fears.practice = true
	m.fears._goal_before = goal
	m.fears._scale_goal()
	ok("a fear can change the goal", m.target < goal)
	roll()
	set_dice([2, 2, 3, 5, 6])
	m.seat.guest = -1
	m.refresh()
	var base: int = m.R.evaluate(m._cur_faces(), m.charms, m.rolls, m.momentum, m.levels, m.round_n - 1).total
	ok("its bonus is in the preview", m.preview_lbl.text.ends_with("= %d" % (base + 7)))
	m.target = 99999
	m.do_score()
	ok("its bonus is in the score", m.score == base + 7)
	m.fears.abort()
	ok("stopping it puts the goal back", m.target == goal)


func dark_checks() -> void:
	table()
	var goal: int = m.target
	ok("the dark round starts", m.fears.begin("F001", {}, true))
	ok("its goal is lower", m.target < goal)
	for n in 60:
		m.new_hand()
		m.fears.active.silence = "done"
		roll()
		ok("two dice land in the dark", dark_count() == 2)
		var dark: int = m.fears.hidden.find(true)
		m.hold(dark)
		ok("the lamp lights one", dark_count() == 1 and not m.held[dark])
		var other: int = m.fears.hidden.find(true)
		m.hold(other)
		ok("then a dark die can be kept", m.held[other] and m.fears.hidden[other])
		roll()
		ok("a kept die stays dark, and never more than two", m.fears.hidden[other] and dark_count() == 2)
	# Nothing on the table may give a dark number away.
	for n in 40:
		m.new_hand()
		roll()
		m.fears.active.last = ""
		for i in 5:
			if m.fears.hidden[i]:
				ok("a dark die looks blank", m.shown_face(i).v == 0 and m.die_rects[i].texture == m._die_tex(i, {"v": 0, "mod": ""}) and m.die_tags[i].text == "")
		var lit := []
		for i in 5:
			if not m.fears.hidden[i]:
				lit.append(m.dice[i][m.cur[i]])
		var known: Dictionary = m.R.evaluate(lit, m.charms, m.rolls, m.momentum, m.levels, m.round_n - 1)
		ok("the preview counts lit dice only", m.preview_lbl.text == "Lit dice: %s = %d   + 2 dark" % [m.R.HANDS[known.t][0], known.total])
	set_dice([1, 2, 3, 4, 5], [0, 1, 2, 3, 4])
	ok("all dark doesn't crash", m.preview_lbl.text.contains("All 5"))
	# The silence.
	m.new_hand()
	var f = m.fears.active
	f.silence = "waiting"
	roll()
	f.begin_silence()
	ok("the silence is written on screen", m.fears.line.text == "The crickets stopped.")
	f.quiet_t = 1.0
	roll()
	ok("rolling in the silence darkens three", dark_count() == 3 and f.silence == "done")
	m.new_hand()
	f.silence = "waiting"
	roll()
	f.begin_silence()
	for n in 40:
		f.tick(0.1)
	ok("waiting is safe", f.silence == "done" and dark_count() == 2)
	roll()
	ok("and the next roll is normal", dark_count() == 2)
	m.new_hand()
	f.silence = "waiting"
	roll()
	f.begin_silence()
	f.quiet_t = 0.1
	roll()
	ok("a click already on its way is forgiven", dark_count() == 2)
	# Scoring uses every die, and says what was hidden.
	m.new_hand()
	roll()
	m.target = 99999
	m.seat.guest = -1
	m.powers.double = false
	set_dice([6, 6, 6, 6, 6], [1, 4])
	var want: int = m.R.evaluate(m._cur_faces(), m.charms, m.rolls, m.momentum, m.levels, m.round_n - 1).total
	var before: int = m.score
	m.do_score()
	ok("dark dice still count", m.score - before == want)
	ok("and are revealed", m.fears.line.text == "In the dark: Tilly 6, Nib 6")
	ok("the next hand starts lit", dark_count() == 0)
	# Lights on.
	m.fears.set_lights(true)
	ok("lights on gives the full goal back", m.target == m.fears._goal_before)
	roll()
	ok("lights on hides nothing", dark_count() == 0)
	m.fears.set_lights(false)
	m.fears.abort()
	ok("stopping clears everything", m.fears.active == null and dark_count() == 0 and not m.fears.steady.available())


func steady_checks() -> void:
	var s = m.fears.steady
	table()
	m.fears.begin("F001", {}, true)
	m.fears.active.silence = "done"
	for n in 60:
		m.new_hand()
		ok("no Steady before the first roll", not s.usable())
		roll()
		for i in 5:
			m.fears.hidden[i] = false
		m.fears.active.looks = 0
		var was: int = m.cur[2]
		s.press()
		m.hold(2)
		ok("the player picks the die", s.mark == 2 and not m.held[2])
		roll()
		ok("it can't land in the dark", not m.fears.hidden[2])
		s.press()
		ok("its old face comes back", m.cur[2] == was)
		ok("once per hand", not s.usable())
	m.new_hand()
	roll()
	s.press()
	s.press()
	ok("changing your mind costs nothing", s.mark < 0 and s.used == 0)
	s.config.pick = "first"
	m.held[0] = true
	s.press()
	ok("first: takes the first free die", s.mark == 1)
	s.clear()
	s.config.undo = false
	s.press()
	roll()
	ok("undo off: nothing to put back", not s.can_undo)
	s.config = s.DEFAULTS.duplicate()
	m.fears.abort()
	ok("not usable in normal rounds by default", not s.available())
	m.fears._unlock("F001")
	s.config.scope = "always"
	ok("always: works in normal rounds", s.available())
	s.config = s.DEFAULTS.duplicate()


func compatibility_checks() -> void:
	# Every charm and sticker, dark and lit: the dark must never change what a hand is worth.
	for charm in m.R.CHARMS:
		table()
		m.charms = [charm.id]
		m.fears.begin("F001", {}, true)
		m.fears.active.silence = "done"
		roll()
		m.target = 99999
		m.seat.guest = -1
		m.refresh()
		var want: int = m._evaluate(m._cur_faces()).total
		m.score = 0
		m.do_score()
		ok("charm " + charm.id, m.score == want)
	m.charms = []
	for mod in m.R.FACES:
		if mod == "":
			continue
		table()
		m.fears.begin("F001", {}, true)
		m.fears.active.silence = "done"
		for k in 6:
			m.dice[0][k] = {"v": 4, "mod": mod, "lv": 1}
		roll()
		m.fears.hidden = [true, false, false, true, false]
		m.refresh()
		ok("sticker %s is hidden" % mod, m.die_tags[0].text == "" and m.die_rects[0].texture == m._die_tex(0, {"v": 0, "mod": ""}))
		m.target = 99999
		m.seat.guest = -1
		var want: int = m.R.evaluate(m._cur_faces(), m.charms, m.rolls, m.momentum, m.levels, m.round_n - 1).total
		m.score = 0
		m.do_score()
		ok("sticker %s still scores" % mod, m.score == want)
		for k in 6:
			m.dice[0][k] = {"v": k + 1, "mod": ""}
	# Notebook moves can't be used to read a dark die.
	for kind in 6:
		table()
		m.fears.begin("F001", {}, true)
		m.fears.active.silence = "done"
		roll()
		roll()
		m.held = [false, true, false, false, false]
		m.notebook.pair = [kind, (kind + 1) % 6]
		m.notebook.spent = [false, false]
		set_dice([1, 2, 3, 4, 5], [0, 2])
		m.fears.hidden_before = [false, false, false, true, false]
		m.refresh()
		var expect: Array = m.fears.hidden_after(kind)
		var shown: String = m.notebook.buttons[0].tooltip_text.get_slice("After move   ", 1)
		for i in 5:
			ok("move %d tooltip hides die %d" % [kind, i], (shown.split("   ")[i] == "?") == expect[i])
		if kind == 3:
			ok("copying a dark neighbour stays dark", expect[3] and expect[0] == false)
		var plan: Array = m.notebook.plan(kind)
		m.notebook.use(0)
		await create_timer(0.6).timeout
		ok("move %d works in the dark" % kind, m.cur == plan and m.fears.hidden == expect)
	# Friend powers, the sixth chair and Pip's help.
	table()
	m.fears.begin("F001", {}, true)
	m.fears.active.silence = "done"
	roll()
	set_dice([1, 1, 1, 2, 2], [1, 3])
	m.powers.charge = [3, 3, 3, 3, 4]
	m.powers.use(1)
	ok("Tilly's power lights her die", not m.fears.hidden[1] and int(m.dice[1][m.cur[1]].v) == 6)
	m.hz.answers["lose_streak"] = 50
	for n in 40:
		m.smack.check([0, 1, 2, 3, 4])
	ok("Pip doesn't fix dice in the dark", not m.smack.active)
	m.hz.answers["lose_streak"] = 0
	m.sleepy[0] = true
	m.fears.hidden[0] = true
	m.hold(0)
	ok("a sleepy friend wakes first", not m.sleepy[0] and m.fears.hidden[0])
	var rolls: int = m.rolls
	m.powers.use(3)
	m.cancel_die_motion()
	ok("Biscuit's fetch rolls through the same rules", m.rolls == rolls and dark_count() <= 2)
	m.fears.abort()
	# When Pip plays a turn for you, she can't use the dark dice.
	table()
	m.fears.begin("F001", {}, true)
	m.fears.active.silence = "done"
	for i in 5:
		for k in 6:
			m.dice[i][k] = {"v": 6, "mod": ""}
	m.flashes.autoplay()
	await create_timer(6.0).timeout
	ok("Pip's own turn happened", m.held.has(true) and m.fears.any_hidden())
	for i in 5:
		ok("Pip leaves dark die %d alone" % i, not (m.held[i] and m.fears.hidden[i]))
	for i in 5:
		for k in 6:
			m.dice[i][k] = {"v": k + 1, "mod": ""}
	m.fears.abort()
	# Normal rounds are untouched.
	table(6)
	var goal: int = m.target
	ok("no fear: same goal", goal == m.R.target(6, m.runs))
	roll()
	ok("no fear: nothing dark, no extra buttons", dark_count() == 0 and not m.fears.steady_btn.visible and not m.fears.lights_btn.visible and m.fears.line.text == "")
	var r: Dictionary = m.R.evaluate(m._cur_faces(), m.charms, m.rolls, m.momentum, m.levels, 5)
	ok("no fear: normal preview", m.preview_lbl.text.begins_with(m.R.HANDS[r.t][0]))


func win() -> void:
	if m.cur[0] < 0:
		roll()
	m.score = m.target
	m.do_score()


func progress_checks() -> void:
	m.hz.answers.erase("fears")
	m.hz.answers.erase("water_break_seen")
	m.hz.answers.erase("door_asked")
	table()
	ok("nothing found yet", m.fears.discovered().is_empty())
	# Leaving the room early.
	m.fears.opened("F001")
	ok("entering counts as found", m.fears.discovered() == ["F001"])
	m.meta._hall_done(false, true, false)
	ok("leaving early finishes nothing", not m.fears.room_done("F001") and m.fears.active == null and m.meta._hall_due() and not m.fears.owns("steady"))
	# A preview changes nothing.
	var was: String = JSON.stringify(m.hz.answers)
	m.fears.opened("F001", true)
	m.meta._hall_done(true, true, true)
	ok("a preview changes nothing", JSON.stringify(m.hz.answers) == was and m.fears.active == null)
	# Finishing it.
	m.fears.opened("F001")
	m.meta._hall_done({"outcome": "completed", "data": {"caught": true}}, true, false)
	ok("finishing starts the dark round", m.fears.active != null and m.fears.active.id == "F001" and m.fears.active.data.get("caught") == true)
	ok("the room is done, the dice aren't", m.fears.room_done("F001") and not m.fears.complete("F001"))
	ok("Steady is unlocked", m.fears.owns("steady"))
	ok("the door question waits", not m.meta.asking)
	var running = m.fears.active
	ok("a second signal is ignored", m.fears.room_result("F001", true) == "ignored" and m.fears.active == running)
	# Quit halfway, then load the file again.
	m._save()
	await fresh()
	ok("after a restart the room is still done", m.fears.room_done("F001") and not m.fears.complete("F001") and m.fears.owns("steady"))
	ok("and the table is normal", m.fears.active == null)
	m.meta.reset_ui()
	m.phase = "shop"
	m.round_n = 9
	m.next_round()
	ok("the dark round comes back on round 10", m.round_n == 10 and m.fears.active != null and m.fears.active.id == "F001")
	m.meta.reset_ui()
	m.busy = false
	win()
	ok("winning finishes the fear", m.phase == "shop" and m.fears.complete("F001") and m.fears.active == null)
	ok("the shop still opens", not m.shop.is_empty() and m.shop_panel.visible)
	var coins: int = m.coins
	m.coins = 50
	m.shop = [{"k": "c", "id": "weight6"}]
	m.buy(0)
	ok("buying still works", m.charms.has("weight6") and m.coins < 50)
	m.coins = coins
	m.next_round()
	ok("round 11 is normal", m.round_n == 11 and m.fears.active == null and m.target == m.R.target(11, m.runs))
	await create_timer(2.5).timeout
	ok("then the door question arrives", m.hz.answers.get("door_asked", false))
	m._save()
	await fresh()
	ok("completion is saved", m.fears.complete("F001") and m.fears.owns("steady"))
	table()
	ok("a finished fear isn't owed again", not m.fears.resume())
	# Losing also finishes it. Starting over in the middle doesn't.
	m.fears._entry("F001")["dice"] = false
	ok("owed again", m.fears.resume())
	m.new_run()
	ok("a new run leaves it owed", m.fears.active == null and m.fears.owed("F001"))
	table()
	m.fears.resume()
	roll()
	m.hands = 1
	m.target = 99999
	m.do_score()
	ok("losing the round finishes it", m.phase == "over" and m.fears.complete("F001"))
	# Skipping, bad results, and older or damaged saves.
	m.new_run()
	m.hz.answers.erase("fears")
	m.hz.answers.erase("water_break_seen")
	table()
	m.fears.opened("F001")
	ok("skipping gives the same progress", m.fears.room_result("F001", "skipped") == "skipped" and m.fears.room_done("F001") and m.fears.owns("steady"))
	m.fears.abort()
	m.hz.answers.erase("fears")
	m.fears.opened("F001")
	ok("an unknown result counts as leaving", m.fears.room_result("F001", "banana") == "cancelled" and not m.fears.room_done("F001"))
	m.hz.answers.erase("fears")
	m.hz.answers["water_break_seen"] = true
	ok("an old save keeps its workshop and owes the dice round", m.fears.owed("F001") and m.fears.owns("steady"))
	for bad in [5, "x", [], {"found": 3, "unlocked": "no"}]:
		m.hz.answers["fears"] = bad
		ok("a damaged entry is repaired", m.fears.discovered() is Array and not m.fears.owns("nothing"))


func dev_checks() -> void:
	m.hz.answers["fears"] = {"v": 1, "found": {}, "unlocked": [], "lights_on": false}
	table()
	var menu = m.menus
	if not menu.dev_panel.visible:
		menu.toggle_dev()
	var d = menu.fear_dev
	ok("F9 lists the fear", d.label.text.begins_with("F001"))
	d.step(-1)
	ok("F9 steps through all 100", d.id() == "F100")
	ok("F9 can't start a fear that has no rule", d.grid.get_child(3).disabled)
	d.step(1)
	var was: String = JSON.stringify(m.fears.book())
	d.try_rule()
	ok("F9 starts the rule", m.fears.active != null and m.fears.practice)
	m.busy = false
	win()
	ok("F9 practice saves no progress", JSON.stringify(m.fears.book()) == was)
	menu.toggle_dev()
	d.cycle("scope", ["fear", "always"])
	ok("F9 changes Steady", m.fears.steady.config.scope == "always")
	d.cycle("scope", ["fear", "always"])
	menu.toggle_dev()
