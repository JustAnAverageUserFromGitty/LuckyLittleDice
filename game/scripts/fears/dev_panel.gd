extends RefCounted
## The FEARS part of the F9 panel. Test any fear's dice rule or room without changing progress.

const Registry := preload("res://scripts/fears/registry.gd")

var menu  # menus.gd
var m
var pick := 0
var label: Label
var grid: GridContainer


func build(menus, into: Control) -> void:
	menu = menus
	m = menus.m
	var head := Label.new()
	head.text = "FEARS"
	head.add_theme_color_override("font_color", m.PINK)
	into.add_child(head)
	label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(290, 0)
	into.add_child(label)
	grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	into.add_child(grid)


func id() -> String:
	return Registry.ids()[pick]


func step(n: int) -> void:
	pick = posmod(pick + n, Registry.ids().size())
	refresh()


func try_rule() -> void:
	menu.toggle_dev()
	m.fears.begin(id(), {}, true)


func finish(outcome: String) -> void:
	# Pretend the 3D room closed with this result. This one does change progress.
	menu.toggle_dev()
	m.fears.abort()
	m.fears.opened(id())
	m.fears.room_result(id(), outcome)
	m._save()


func forget() -> void:
	m.fears.abort()
	m.hz.answers["fears"] = {"v": 1, "found": {}, "unlocked": [], "lights_on": false}
	for flag in ["water_break_seen", "door_asked"]:
		m.hz.answers.erase(flag)
	m._save()
	m.refresh()
	refresh()


func cycle(key: String, values: Array) -> void:
	var c: Dictionary = m.fears.steady.config
	c[key] = values[(values.find(c[key]) + 1) % values.size()]
	m.refresh()
	refresh()


func refresh() -> void:
	var f = m.fears
	var who := id()
	var row: Dictionary = Registry.info(who)
	var rule := Registry.rule_path(who) != ""
	var room := Registry.room_path(who) != ""
	label.text = "%s  %s\nDice rule: %s   3D room: %s\nRoom done: %s   Dice done: %s\nFound %d / 100   Active: %s\nAnswers: %d of 24   This fear: %s" % [who, row.title,
		"yes" if rule else "not yet", "yes" if room else "not yet", f.room_done(who), f.complete(who), f.discovered().size(),
		(f.active.id + (" (test)" if f.practice else "")) if f.active != null else "none", f.deep_answers(), "stronger" if f.deep() and f.mode(who) == "standard" else f.mode(who)]
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	var c: Dictionary = f.steady.config
	var specs := [["< Fear", step.bind(-1)], ["Fear >", step.bind(1)], ["+10", step.bind(10)],
		["Try dice rule", try_rule if rule else Callable()],
		["Try 3D room", (func(): menu.toggle_dev(); f.open_room(who, true)) if room and f.allows(who) else Callable()],
		["Stop rule", (func(): f.abort(); m.refresh(); refresh()) if f.active != null else Callable()],
		["Room: complete", finish.bind("completed")], ["Room: skip", finish.bind("skipped")], ["Room: cancel", finish.bind("cancelled")],
		["Lights: " + ("on" if f.lights_on else "off"), func(): f.set_lights(not f.lights_on); refresh()],
		["Forget fears", forget],
		["Ask 5 questions", func(): m.hz.answers.erase("prefs"); menu.toggle_dev(); menu.opening.begin()],
		["Ask long set", func(): menu.toggle_dev(); menu.opening.begin(Callable(), true)],
		["Microphone test", func(): menu.toggle_dev(); menu.open_mic_test()],
		["Marco: room", (func(): menu.toggle_dev(); menu.ask_mic(func(): f.open_room("MARCO", true))) if f.allows("MARCO") else Callable()],
		["Marco: Pip asks", func(): menu.toggle_dev(); m.offer.begin()],
		["Marco in play: " + ("on" if m.offer.on else "off"), func(): m.offer.on = not m.offer.on; refresh()],
		["Steady: " + c.scope, cycle.bind("scope", ["fear", "always"])],
		["Uses: %d" % c.uses, cycle.bind("uses", [1, 2, 3])],
		["Picks: " + c.pick, cycle.bind("pick", ["player", "first"])],
		["Guard: " + ("on" if c.guard else "off"), cycle.bind("guard", [true, false])],
		["Undo: " + ("on" if c.undo else "off"), cycle.bind("undo", [true, false])]]
	for study in Registry.STUDIES:
		specs.append([Registry.STUDIES[study],preview_study.bind(study) if f.allows(study) and Registry.room_path(study)!="" else Callable()])
	if f.active != null:
		for extra in f.active.dev_actions():
			specs.append([extra[0], func(): menu.toggle_dev(); extra[1].call()])
	for spec in specs:
		var b: Button = menu._btn(spec[0], spec[1] if (spec[1] as Callable).is_valid() else func(): pass, false, 20)
		b.disabled = not (spec[1] as Callable).is_valid()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)

func preview_study(study:String):
	menu.toggle_dev()
	m.fears.open_room(study,true)
