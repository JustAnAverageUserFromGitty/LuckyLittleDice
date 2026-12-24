extends Node
const L := preload("res://scripts/lore.gd")
## FRIEND POWERS. Each friend under the dice charges up when their die is part of a hand you
## score. When their dots are full, click the friend to use their power.
## The catch: using a friend is leaning on them, and the friend you lean on most fades first.

const POWERS := [
	{"need": 3, "n": "Slow and steady", "d": "+1 roll this hand."},
	{"need": 3, "n": "Leave it to me!", "d": "Tilly's die jumps to its best side."},
	{"need": 3, "n": "In order, everyone!", "d": "Your next hand scores double."},
	{"need": 3, "n": "Fetch!", "d": "A free re-roll of the dice you didn't keep, and +2 coins."},
	{"need": 4, "n": "Brave", "d": "+1 hand. (Nib is shy. It takes longer.)"},
]
const LEAN := [
	"You lean on %s a lot. ...%s doesn't mind. Yet.",
	"%s is tired. You keep asking. ...%s keeps saying yes.",
	"Careful with %s. You know what happens to the ones you lean on.",
]

var m  # main.gd
var charge: Array = [0, 0, 0, 0, 0]
var double := false  # Mags: the next hand scores x2
var dots: Array = []  # per friend: an HBox of little dots
var hits: Array = []  # per friend: a clickable area over the icon and name


## Builds the dots and the click areas under each die (called once main has built the dice).
func build() -> void:
	for i in 5:
		var holder: Control = m.die_rects[i].get_parent()
		var row := HBoxContainer.new()
		row.position = Vector2(27, 80)
		row.add_theme_constant_override("separation", 2)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(row)
		for k in 4:
			var d := ColorRect.new()
			d.custom_minimum_size = Vector2(5, 5)
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(d)
		dots.append(row)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.position = Vector2(0, 60)
		b.size = Vector2(72, 28)
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(use.bind(i))
		holder.add_child(b)
		hits.append(b)


func reset() -> void:
	charge = [0, 0, 0, 0, 0]
	double = false


## How many dots this friend needs. A friend with a blank face needs one more.
func need(i: int) -> int:
	return int(POWERS[i]["need"]) + (1 if int(m.hz.fade[i]) >= 2 else 0)


func ready(i: int) -> bool:
	return not m.hz.gone(i) and charge[i] >= need(i)


## A hand was scored with these dice: their friends charge up.
func on_score(idx: Array) -> void:
	for i in idx:
		if m.hz.gone(i) or m.sleepy[i]:
			continue
		var was := ready(i)
		charge[i] = mini(charge[i] + 1, need(i))
		if ready(i) and not was:
			m._hop(i)
			if not m.hz.answers.has("power_tip"):
				m.hz.answers["power_tip"] = true
				m.meta._later(1.6, func(): m.chat("Ooh! %s is all charged up! Click %s's name to use their power!" % [m.FRIENDS[i]["n"], m.FRIENDS[i]["n"]], "happy", "", true))


func use(i: int) -> void:
	if m.busy or m.phase != "play" or m.scene():
		return
	var nm: String = m.FRIENDS[i]["n"]
	if m.hz.gone(i):
		m.say("...%s can't hear you anymore." % nm, "worried")
		return
	if not ready(i):
		m.say("%s: %s (%s) Score hands with %s's die to charge it: %d/%d." % [nm, POWERS[i]["n"], POWERS[i]["d"], nm, charge[i], need(i)], "normal")
		return
	if (i == 1 or i == 3) and m.cur[0] < 0:
		m.say("Roll first! Then %s can help." % nm, "worried")
		return
	if i == 2 and double:
		m.say("Mags already doubled this hand!", "happy")
		return
	if i == 3 and not range(5).any(func(j): return not m.held[j] and not m.sleepy[j]):
		m.say("You're keeping every die! Biscuit has nothing to fetch.", "worried")
		return
	charge[i] = 0
	m.hz.use[i] += 4  # leaning on them. the one you lean on most fades first.
	m._hop(i)
	m.sfx.play("power")
	var said: String = "..." if m.quiet(i) else m.catch(i)
	match i:
		0:
			m.rolls += 1
			m.say("Bo: \"%s\" +1 roll!" % said, "happy")
		1:
			var best: int = m.cur[1]
			for k in (m.dice[1] as Array).size():
				if int(m.dice[1][k]["v"]) > int(m.dice[1][best]["v"]):
					best = k
			m.cur[1] = best
			m.fears.hidden[1] = false  # she's jumping up and down about it
			m._sparkle(m.die_rects[1].global_position + Vector2(24, 24), m.FRIENDS[1]["c"])
			m.say("Tilly: \"%s\" Her die jumps to a %d!" % [said, int(m.dice[1][best]["v"])], "happy")
		2:
			double = true
			m.say("Mags: \"%s\" Your next hand scores double!" % said, "happy")
		3:
			m.coins += 2
			m.rolls += 1
			m.sfx.play("coin")
			m.say("Biscuit: \"%s\" Fetch! +2 coins!" % said, "happy")
			m.do_roll()
			return
		4:
			m.hands += 1
			m.say("Nib: \"%s\" ...Nib is being brave. +1 hand." % said, "happy")
	m.refresh()
	# Later in the game, Pip notices who you keep leaning on.
	if L.phase_of(m.srun()) >= 2 and randf() < 0.35:
		m.meta._later(3.2, func(): m.say(LEAN.pick_random().replace("%s", nm), "worried"))


func refresh() -> void:
	for i in 5:
		var row: HBoxContainer = dots[i]
		var n := need(i)
		row.visible = m.phase == "play" and not m.hz.gone(i)
		var col: Color = m.FRIENDS[i]["c"]
		for k in 4:
			var d: ColorRect = row.get_child(k)
			d.visible = k < n
			d.color = col.darkened(0.25) if k < charge[i] else Color(0, 0, 0, 0.12)
		hits[i].tooltip_text = "" if m.hz.gone(i) else "%s: %s\n%s\nCharge: score hands with this die (%d/%d)." % [m.FRIENDS[i]["n"], POWERS[i]["n"], POWERS[i]["d"], charge[i], n]


func _process(_d: float) -> void:
	if m == null or dots.is_empty():
		return
	for i in 5:
		# A charged friend's name glows pink, gently pulsing: "use me".
		var lbl: Label = m.name_lbls[i]
		if ready(i) and m.phase == "play":
			var k := 0.5 + 0.5 * sin(m.t_time * 6.0)
			lbl.add_theme_color_override("font_color", m.INK.lerp(m.PINK, k))
		elif not m.hz.gone(i):
			lbl.add_theme_color_override("font_color", m.INK)
