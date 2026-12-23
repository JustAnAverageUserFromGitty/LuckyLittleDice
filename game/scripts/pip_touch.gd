extends Node
## main.touch: what Pip does when you click on Pip. It never opens a picture, never takes the table away and never blocks a button:
## roll, or let anything else speak, and the reaction simply ends.
## The least seen reaction always comes first (hz.answers.touch, kept with the save), and the last five can't come back at all.
## A line is said once, and not again for a dozen runs. Until then its face and gesture may return without the words.
## About half say nothing anyway. After a few spoken ones Pip only answers with the face and the paws for a while.
const Beats := preload("res://scripts/beats.gd")
const Faces := preload("res://scripts/pip_faces.gd")
const REST := 8                   # how many other reactions must come between one and itself
const AGAIN := 12                 # runs before the same words may be said again
const TALK := 3                   # spoken ones a minute, at most
## id, stages (A cute, B uneasy, C wrong, D the end), when, faces [[face, seconds]...], gesture, words.
## Words are pieces and silences in turn. Every silence is written for that line. "" = Pip says nothing.
## when: any, first (of this run), many (clicked fast), losing, ahead, hurt, missing, again (after leaving Pip alone a long time), habit.
const PawArm := preload("res://scripts/paw_arm.gd")
const LIST := [
	# ---- Stages 1 to 3 ----
	["a_boop", "A", "any", [["giggle", .9], ["happy", .8]], "squish", ["Boop!"]],
	["a_nose", "A", "any", [["surprised", .5], ["doubt", 1.4]], "tilt", ["Was that my nose?", .7, " Do I have a nose?"]],
	["a_wink", "A", "any", [["wink", .9], ["happy", .6]], "nod", []],
	["a_hop", "A", "any", [["giggle", .7], ["happy", .6]], "hop", []],
	["a_wave", "A", "first", [["happy", 1.8]], "wave", ["Hi!", .35, " Hi hi hi."]],
	["a_wave2", "A", "first", [["content", .6], ["happy", 1.2]], "wave", []],
	["a_paw", "A", "any", [["held", 1.0], ["content", 1.5]], "hold", ["Got you."]],
	["a_peek", "A", "any", [["giggle", 2.6]], "peek", ["You can't see me.", 1.1, " ...You can see me."]],
	["a_shy", "A", "any", [["shy", 2.0], ["happy", .5]], "rub", []],
	["a_cheek", "A", "any", [["shy", 1.4], ["content", 1.2]], "rub", ["That cheek's my favourite."]],
	["a_lean", "A", "any", [["content", 2.0]], "lean_in", []],
	["a_sleepy", "A", "again", [["sleepy", 1.4], ["surprised", .5], ["happy", .8]], "sink", ["Mm?", .9, " I wasn't asleep."]],
	["a_missed", "A", "again", [["surprised", .4], ["giggle", 1.5]], "hop", ["There you are!"]],
	["a_luck", "A", "any", [["smirk", 1.7]], "nod", ["For luck?", .5, " Okay. One for luck."]],
	["a_ahead", "A", "ahead", [["smirk", 1.0], ["giggle", 1.0]], "puff", ["Look at that score.", .45, " Look at it!"]],
	["a_ahead2", "A", "ahead", [["giggle", .8], ["happy", .6]], "wobble", []],
	["a_losing", "A", "losing", [["swallow", 1.2], ["worried", 1.2]], "shiver", ["Last one.", .8, " No, it's fine. It's fine!"]],
	["a_losing2", "A", "losing", [["wince", .6], ["worried", 1.4]], "hide", []],
	["a_many", "A", "many", [["giggle", 1.2], ["happy", .6]], "wobble", ["Okay, okay!", .3, " I'm up!"]],
	["a_many2", "A", "many", [["pout", 1.8]], "turn", []],
	["a_many3", "A", "many", [["wince", .5], ["giggle", 1.2]], "hide", ["No more!", .6, " ...One more."]],
	["a_grab", "A", "many", [["pout", .7], ["smirk", 1.], ["giggle", 1.3]], "grab", ["Okay. That's it."]],
	["a_grab2", "A", "any", [["surprised", .5], ["held", 1.2], ["giggle", 1.2]], "grab", ["Ooh. Mine!"]],
	["a_grab3", "A", "many", [["smirk", 1.6], ["giggle", 1.4]], "grab", []],
	["b_grab", "B", "any", [["watch", 1.6], ["happy", 1.4]], "grab", ["Let me see that."]],
	["b_grab2", "B", "many", [["pout", .8], ["watch", 2.2]], "grab", ["I'll take that,", .6, " then."]],
	["c_grab", "C", "many", [["watch", 3.2]], "grab", []],
	["c_grab2", "C", "any", [["content", 1.4], ["watch", 1.8]], "grab", ["You keep pointing it at me."]],
	["d_grab", "D", "many", [["watch", 3.4]], "grab", []],
	["a_habit", "A", "habit", [["smirk", 1.4]], "nod", ["You've got a system."]],
	["a_habit2", "A", "habit", [["sideways", .9], ["away", .9], ["happy", .6]], "tilt", []],
	["a_habit3", "A", "habit", [["happy", 1.2]], "nod", ["I like it when you concentrate."]],
	# ---- Stages 4 to 6 ----
	["b_again", "B", "any", [["sideways", 1.1], ["watch", 1.3]], "still", []],
	["b_warm", "B", "any", [["content", 1.6], ["watch", .8]], "lean_in", ["Your hand's warm.", 1.3, " Or mine's cold."]],
	["b_there", "B", "any", [["swallow", .7], ["happy", 1.4]], "lean_away", ["Not there.", .9, " There's fine."]],
	["b_smile", "B", "any", [["watch", 1.5], ["happy", 1.6]], "still", []],
	["b_hold", "B", "any", [["held", 1.4], ["watch", 1.6]], "hold", ["I'm just holding it.", 1.5, " You can go when you want."]],
	["b_hold2", "B", "any", [["watch", 3.]], "hold", []],
	["b_look", "B", "any", [["down", 1.5], ["watch", .9]], "sink", []],
	["b_hear", "B", "any", [["sideways", 1.2], ["watch", .9]], "tilt", ["Did you say something?"]],
	["b_peek", "B", "any", [["watch", 3.2]], "peek", []],
	["b_first", "B", "first", [["watch", .8], ["happy", 1.2]], "wave", ["It's you.", .8, " Good."]],
	["b_first2", "B", "first", [["watch", 1.4], ["happy", .9]], "nod", []],
	["b_again2", "B", "again", [["watch", 1.8], ["happy", .8]], "lean_in", ["I counted.", 1.2, " It wasn't that long."]],
	["b_again3", "B", "again", [["down", 1.0], ["surprised", .5], ["happy", .7]], "hop", []],
	["b_hush", "B", "ahead", [["smirk", .8], ["watch", 1.0]], "hush", []],
	["b_ahead", "B", "ahead", [["watch", .9], ["smirk", 1.2]], "nod", ["We're winning.", .9, " Does it feel like winning?"]],
	["b_losing", "B", "losing", [["down", 1.1], ["worried", 1.1]], "sink", ["If it goes wrong,", .7, " can we go again straight away?"]],
	["b_losing2", "B", "losing", [["swallow", 2.2]], "shiver", []],
	["b_missing", "B", "missing", [["sideways", 1.6], ["down", 1.4]], "turn", []],
	["b_missing2", "B", "missing", [["sideways", 1.2], ["watch", 1.2]], "lean_in", ["There's more room now.", 1.6, " I don't like it."]],
	["b_hurt", "BC", "hurt", [["wince", .7], ["worried", 1.2]], "guard", []],
	["b_hurt2", "BC", "hurt", [["wince", .6], ["down", 1.5]], "lean_away", ["That side's sore."]],
	["b_many", "B", "many", [["wince", .5], ["watch", 1.6]], "push", []],
	["b_many2", "B", "many", [["pout", 1.0], ["away", 1.6]], "turn", ["I felt the first one."]],
	["b_many3", "B", "many", [["watch", 2.4]], "still", []],
	["b_habit", "BC", "habit", [["watch", 1.1], ["sideways", .9]], "nod", []],
	["b_habit2", "B", "habit", [["watch", 1.6]], "tilt", ["You always do it like that."]],
	# ---- Stages 7 to 9 ----
	["c_still", "C", "any", [["watch", 3.4]], "still", []],
	["c_slow", "C", "any", [["content", 2.2], ["watch", 1.4]], "lean_in", []],
	["c_glass", "C", "any", [["watch", 2.2], ["down", 1.2]], "press", []],
	["c_flat", "C", "any", [["watch", 1.2], ["sideways", 1.1]], "tilt", ["It's flat on your side too,", 1.4, " isn't it."]],
	["c_warm", "C", "any", [["content", 2.6]], "hold", ["Leave it there a minute."]],
	["c_turn", "C", "any", [["away", 2.8]], "turn", []],
	["c_smile", "C", "any", [["happy", 3.4]], "still", []],
	["c_like", "C", "any", [["down", 1.4], ["watch", 1.8]], "sink", ["Is that for me?", 2.1, " Or were you reaching for something else?"]],
	["c_first", "C", "first", [["watch", 2.4]], "lean_in", []],
	["c_first2", "C", "first", [["watch", 1.4], ["happy", 1.3]], "wave", ["Same hand.", 1.2, " Good."]],
	["c_again", "C", "again", [["down", 1.8], ["watch", 1.6]], "still", ["You can be quiet here.", 1.7, " I don't mind."]],
	["c_losing", "C", "losing", [["watch", 1.8], ["content", 1.]], "nod", ["It's all right.", 1.5, " I know how this one ends."]],
	["c_losing2", "C", "losing", [["down", 2.6]], "sink", []],
	["c_ahead", "C", "ahead", [["watch", 2.4]], "tilt", []],
	["c_missing", "C", "missing", [["down", 2.0], ["sideways", 1.4]], "guard", []],
	["c_many", "C", "many", [["watch", 3.]], "hold", []],
	["c_many2", "C", "many", [["content", 1.0], ["watch", 1.8]], "still", ["Are you checking I'm here?", 1.9, " I'm here."]],
	["c_many3", "C", "many", [["away", 2.4]], "turn", []],
	["c_habit2", "C", "habit", [["down", 1.8]], "sink", []],
	# ---- Stage 10 ----
	["d_still", "D", "any", [["watch", 4.2]], "still", []],
	["d_press", "D", "any", [["watch", 3.4]], "press", []],
	["d_rest", "D", "any", [["content", 3.8]], "lean_in", []],
	["d_hold", "D", "any", [["content", 2.0], ["watch", 2.2]], "hold", []],
	["d_enough", "D", "any", [["down", 1.8], ["watch", 1.6]], "sink", ["You don't have to keep doing that.", 2.3, " I know you're there."]],
	["d_first", "D", "first", [["watch", 2.6]], "nod", ["Hello.", 1.8, " Again."]],
	["d_down", "D", "any", [["down", 3.6]], "sink", []],
	["d_turn", "D", "any", [["away", 3.2], ["watch", 1.]], "turn", []],
	["d_many", "D", "many", [["watch", 3.8]], "push", []],
	["d_many2", "D", "many", [["content", 3.4]], "guard", []],
	["d_losing", "D", "losing", [["watch", 2.2]], "still", ["We could just sit."]],
	["d_hush", "D", "any", [["watch", 2.8]], "hush", []],
	["d_habit", "D", "habit", [["watch", 2.2]], "nod", []],
	["d_again", "D", "again", [["watch", 2.8]], "lean_in", []],
]
const MOOD := {"A": 1., "B": 1.15, "C": 1.4, "D": 1.65}           # everything slows down with the story

## First thing every frame: give Pip back exactly as the game left it, before anything else moves Pip.
class Undo extends Node:
	var owner_
	func _process(_dt): owner_.undo()

var m
var arms := []                    # one short arm under each paw (paw_arm.gd)
var now := []                     # the reaction going on, a row of LIST
var t := 0.
var long := 1.
var gesture_length := 0.
var release_at := -1.
var gripping := false
var clicks := []                  # times of the last quick ones
var press := 0.                   # the dent your finger leaves, whatever else happens
var press_x := 0.
var spoke := []                   # when Pip last said something here
var last_at := -9999.
var touched_run := -1
var said := ""
var parts := []                   # what is still to be said: [seconds after the last letter, text]
var part_wait := 0.
var keep := {}
var paws := []
var mouse := Vector2(200, 200)
var face_on := ""
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	var u := Undo.new()
	u.owner_ = self
	u.process_priority = -100
	add_child(u)
	process_priority = 50

func _input(e: InputEvent) -> void:
	if e is InputEventMouse: mouse = e.position

func stage() -> String:
	if m.arc == null or m.arc.false_normal > 0.: return "A"
	var s: int = m.arc_stage()
	return "A" if s <= 3 else ("B" if s <= 6 else ("C" if s <= 9 else "D"))

func book() -> Dictionary:
	if not m.hz.answers.get("touch") is Dictionary: m.hz.answers["touch"] = {"seen": {}, "last": [], "said": {}}
	return m.hz.answers["touch"]

## What is going on, strongest first.
func contexts() -> Array:
	var c := []
	if clicks.size() >= 4: return ["many"]
	if touched_run != m.runs: c.append("first")
	elif t_now()-last_at > 150.: c.append("again")
	if m.morph.wounds() > 0 and m.pip_changed(): c.append("hurt")
	if m.hands <= 1 and m.score < m.target: c.append("losing")
	if m.score >= m.target*.7: c.append("ahead")
	for i in 5:
		if m.hz.gone(i):
			c.append("missing")
			break
	c.append("any")
	return c

func t_now() -> float: return m.t_time

## Has Pip already said this, not long ago?
func spent(r: Array) -> bool: return book().said.has(r[0]) and m.runs-int(book().said[r[0]]) < AGAIN

## The least used one that fits, and of those the one that fits this moment best. Never one of the last few.
func choose(when: Array) -> Array:
	var b := book()
	var s := stage()
	var may: bool = m.cursor_grab != null and m.cursor_grab.ready_()
	var fits := LIST.filter(func(r): return r[1].contains(s) and r[2] in when and (r[4] != "grab" or may))
	# Poked again and again, Pip does something about it.
	if may and when == ["many"]:
		var takes := fits.filter(func(r): return r[4] == "grab")
		if not takes.is_empty() and rng.randf() < .75: fits = takes
	if fits.is_empty(): return []
	var fresh := fits.filter(func(r): return not b.last.has(r[0]))
	if fresh.is_empty():
		return choose(["any"]) if when == ["many"] else []                     # nothing new to show: the dent under your finger is enough
	var best := []
	var least := 1e9
	for r in fresh:
		# A moment that calls for something counts for a little more than never having shown it.
		var n: float = float(b.seen.get(r[0], 0))-(.5 if r[2] != "any" and rng.randf() < .7 else 0.)
		if n < least-.01:
			least = n
			best = []
		if absf(n-least) < .02: best.append(r)
	return best[rng.randi()%best.size()]

func at_table() -> bool: return m.phase == "play" and not m.scene() and m.pip_home() and not m.staring and not m.menus.title.visible

func click() -> void:
	if not at_table(): return
	press = 1.
	press_x = clampf((mouse.x-m.pip_rect.position.x-34.)/34., -1., 1.)
	var at := t_now()
	clicks = clicks.filter(func(x): return at-x < 3.5)
	clicks.append(at)
	m.sfx.play_pitched("blip", -9.-minf(5., clicks.size()), m.sfx.blip_pitch*rng.randf_range(.9, 1.12))
	if not now.is_empty(): return                                     # it is already answering you
	react(contexts())

## Your cursor has been lying on Pip for a while (cursor_grab.gd).
func grab() -> void:
	var s := stage()
	var fits := LIST.filter(func(r): return r[4] == "grab" and r[1].contains(s))
	if fits.is_empty() or not now.is_empty(): return
	var other := fits.filter(func(r): return not book().last.has(r[0]))        # not the same way twice running, if there is another
	if not other.is_empty(): fits = other
	var r: Array = fits[rng.randi()%fits.size()]
	last_at = t_now()
	start(r, m.busy or m.bubble_lbl.visible_characters != -1 or spent(r))

## The same button again and again: Pip may notice, with a look. Nothing is taken from you for it.
func habit() -> void:
	if at_table() and now.is_empty() and not m.busy: react(["habit"])

func react(when: Array) -> void:
	var at := t_now()
	spoke = spoke.filter(func(x): return at-x < 60.)
	# Somebody is in the middle of a sentence, the dice are in the air, or Pip has talked enough: no words.
	var quiet: bool = m.busy or m.tut >= 0 or m.bubble_lbl.visible_characters != -1 or spoke.size() >= TALK or m.voice and m.voice.talking
	var r := choose(when)
	touched_run = m.runs
	last_at = at
	if r.is_empty(): return
	start(r, quiet or spent(r))

func start(r: Array, mute := false) -> void:
	m.morph._stop_itch()
	var b := book()
	b.seen[r[0]] = int(b.seen.get(r[0], 0))+1
	b.last.append(r[0])
	while b.last.size() > REST: b.last.pop_front()
	now = r
	t = 0.
	long = 0.
	for f in r[3]: long += f[1]*MOOD[stage()]
	gesture_length = long
	release_at = -1.
	gripping = false
	if r[2] == "many": clicks.clear()
	parts = []
	said = ""
	if not r[5].is_empty() and not mute:
		b.said[r[0]] = m.runs
		spoke.append(t_now())
		for i in range(1, r[5].size()-1, 2): parts.append([r[5][i]*MOOD[stage()], r[5][i+1]])
		m.say(r[5][0], "happy" if stage() == "A" else "normal")
		said = m.bubble_lbl.text
		part_wait = -1.
	if r[4] == "grab":
		gesture_length = 3.3
		long = maxf(long, 3.2)
		took = 0
		let_go = -1.
		slip = rng.randf_range(-.22, .28)
		plan = {"A": ["throw", "throw", "throw", "throw", "eat", "bend"], "B": ["throw", "eat", "bend", "keep"], "C": ["keep", "stain", "throw"], "D": ["keep", "stain", "throw"]}[stage()].filter(func(x): return x != plan).pick_random()
	_paws(r[4])

func stop() -> void:
	if m.cursor_grab and m.cursor_grab.on and not m.cursor_grab.loose: m.cursor_grab.give(false)
	now = []
	parts = []
	_clear_paws()
	if m.alive:
		m.alive.touch = ""
		m.alive.touch_side = 0.
	if face_on != "":
		face_on = ""
		if m.pip_rect and not m.staring: m.pip_rect.texture = m.pip_tex[m.pip_expr]

func undo() -> void:
	if keep.is_empty(): return
	m.pip_rect.scale = keep.scale
	m.pip_rect.rotation = keep.turn
	m.pip_rect.position = keep.at
	keep = {}

func _process(dt: float) -> void:
	if m.pip_rect == null: return
	press = move_toward(press, 0., dt*4.6)
	if not leaving.is_empty(): _leave(dt)
	if not now.is_empty():
		if not at_table() or m.smack.active or m.morph.busy or not m.pip_rect.is_visible_in_tree() or (said != "" and m.bubble_lbl.text != said): stop()
		else:
			t += dt
			_words(dt)
			if said != "" and (not parts.is_empty() or m.bubble_lbl.visible_characters != -1): long = maxf(long, t+.9)     # the last look outlasts the last word
			# The paw has its own clock. Text can still be typing when it leaves.
			if t >= gesture_length and not paws.is_empty(): _clear_paws()
			if (t >= long and parts.is_empty() and (said == "" or m.bubble_lbl.visible_characters == -1)) or t > gesture_length+14.: stop()
	if now.is_empty() and press <= 0.: return
	if not at_table(): return
	_face()
	_body(dt)

func _words(dt: float) -> void:
	if said == "" or parts.is_empty() or m.bubble_lbl.visible_characters != -1: return
	if part_wait < 0.: part_wait = parts[0][0]
	part_wait -= dt
	if part_wait <= 0.:
		m.say_more(parts.pop_front()[1])
		said = m.bubble_lbl.text
		part_wait = -1.

func _face() -> void:
	if now.is_empty() or m.events.live.on: return
	var k := 0.
	var want: String = now[3][-1][0]
	for f in now[3]:
		k += f[1]*MOOD[stage()]
		if t < k:
			want = f[0]
			break
	# A blink between two faces, the way anybody changes their mind.
	if want != face_on and face_on != "": m.blink_t = 0.
	face_on = want
	var side := 0
	if now[4] == "turn":
		var u := clampf(t/long, 0., 1.)
		side = roundi(5.*smoothstep(0., .12, u)*(1.-smoothstep(.86, 1., u)))
	if m.alive.on() and m.alive.form != "plain":     # a face with muscles: it only needs to know the feeling
		m.alive.touch = want
		m.alive.touch_side = side
		return
	if m.blink_t <= 0. and not (Faces.FACES.has(want) and drawn()): return
	m.pip_rect.texture = texture_for(want, m.blink_t <= 0., side)

func drawn() -> bool: return not (m.alive and m.alive.form in ["portrait", "final", "wrong"]) and m.pip_tex["normal"].get_width() == 34 and not m.pip_changed()

func texture_for(kind: String, shut := false, side := 0) -> Texture2D:
	if m.pip_tex.has(kind) and not Faces.FACES.has(kind): return m.pip_tex[kind]
	return Faces.get_it(kind, shut, side) if drawn() else m.pip_tex[Faces.NEAR.get(kind, "normal")]

static func swell(u: float, up := .18, down := .25) -> float: return smoothstep(0., up, u)*(1.-smoothstep(1.-down, 1., u))

func _body(dt: float) -> void:
	var p: TextureRect = m.pip_rect
	keep = {"scale": p.scale, "turn": p.rotation, "at": p.position}
	var u := clampf(t/maxf(long, .01), 0., 1.)
	var s := Vector2.ONE
	var turn := 0.
	var go := Vector2.ZERO
	var away := (p.position+Vector2(34, 34)-mouse).normalized()
	# The dent: in fast, out with a small wobble.
	var d := press*press
	s += Vector2(.10*d, -.13*d)
	go += Vector2(-press_x*2.5*d, 3.*d)
	if not now.is_empty():
		var w := swell(u)
		match now[4]:
			"squish":
				var b := exp(-t*4.)*sin(t*19.)
				s += Vector2(b, -b)*.13
			"hop":
				for at in [.05, .55]:
					var h := clampf((t-at)/.4, 0., 1.)
					go.y -= 8.*4.*h*(1.-h)
					s += Vector2(-.05, .07)*sin(h*TAU)
			"nod": go.y += 4.*maxf(0., sin(t*7.))*(1.-smoothstep(.9, 1.5, t))
			"wobble": turn += .16*sin(t*15.)*exp(-t*1.5)
			"tilt": turn += .22*w
			"puff": s += Vector2.ONE*.10*w
			"lean_in":
				go -= away*5.*w
				s += Vector2.ONE*.05*w
			"lean_away":
				go += away*7.*smoothstep(0., .07, u)*(1.-smoothstep(.7, 1., u))
				turn += .10*signf(away.x)*w
			"sink":
				go.y += 5.*w
				s += Vector2(.05, -.07)*w
			"shiver": go.x += .9*signf(sin(t*52.))*w*(.5+.5*sin(t*3.1))
			"turn":
				go.x += 4.*w
				turn += .10*w
			"still": go.y -= roundf(sin(m.t_time*2.6)*2.)*w     # it stops moving altogether, which it never does
			"rub": turn += (.035+.012*sin(t*9.))*w                 # leans into it
			"press": s += Vector2.ONE*.12*w
	p.scale *= s
	p.rotation += turn
	p.position += go
	_hands(clampf(t/maxf(gesture_length, .01), 0., 1.), dt)

# ---------- paws ----------
const PawPose := preload("res://scripts/paw_pose.gd")
const PALMS := ["wave", "press", "guard", "push"]
const LEAVE := .2
var poses := []                   # the fingers of each paw (paw_pose.gd)
var leaving := []                 # [paw, arm, fingers, seconds gone, where from, side, palm]: called off, on their way back behind Pip

func _drop(q: Array) -> void:
	q[0].hide()
	q[0].queue_free()
	q[1].hide()
	q[1].upper.hide()
	q[1].queue_free()

func _clear_paws() -> void:
	for k in paws.size():
		var q := [paws[k], arms[k], poses[k], 0., paws[k].position+paws[k].pivot_offset, -1. if k == 0 and paws.size() == 2 else 1., palm]
		if at_table() and was_front[k] and not gripping: leaving.append(q)
		else: _drop(q)
	paws = []
	arms = []
	poses = []
	was_front = []

var palm := false
var holding := false              # your cursor is in the hand, which has its own weight
var held_at := Vector2.ZERO
var held_v := Vector2.ZERO
var plan := ""                    # what is going to happen to your cursor
var slip := 0.                    # the way the hand is going when it lets go: radians below level
var let_go := -1.
var took := 0                     # 0 reaching, 1 has it, 2 let go of it, 3 missed

## The hand on its way round over the shoulder: 0 is straight up, more is further forward.
func _over(c: Vector2, a: float) -> Vector2: return c+Vector2(12, 3)+Vector2(sin(a)*35., -cos(a)*33.)

## Takes hold of the cursor, looks at it, and does something to it. Returns where the hand goes, how it is turned, and how the fingers are.
func _grab(c: Vector2, q: TextureRect, reach: float) -> Array:
	var g = m.cursor_grab
	var point: Vector2 = m.pip_rect.get_parent().get_global_transform_with_canvas().affine_inverse()*mouse
	# Once it is taken, the place it was taken from doesn't move with your hand any more.
	if took == 1 and g.on: point = m.pip_rect.get_parent().get_global_transform_with_canvas().affine_inverse()*(g.from as Vector2)
	var toward := point-c
	var near := c+toward.limit_length(52.)
	var u := t-reach
	if took == 0:
		if u >= 0.:
			if toward.length() < 58. and g.ready_():
				took = 1
				g.take(plan)
			else:
				took = 3                                            # you were quicker
		return [near, (near-(c+Vector2(20, 14))).angle()+PI*.5, "reach"]
	if took == 3:
		return [near, (near-(c+Vector2(20, 14))).angle()+PI*.5+.2*sin(t*20.)*exp(-u*4.), "close" if u < .4 else "rest"]
	if took == 1 and not g.on: took = 2                             # you took it back, or a menu opened
	if took == 1 and g.from.distance_to(mouse) > g.PULL:
		took = 2
		g.give(false)
	if took == 2:
		# The arm goes on by itself, down and across, before it comes to rest.
		var on_ := t-let_go
		if let_go >= 0. and on_ < .30:
			var a := lerpf(slip+.35, 2.1, smoothstep(0., .20, on_))
			return [_over(c, a), a*.85+.25, "open"]
		return [c+Vector2(30, 8), .5, "open"]
	# It has it. First it is pulled in, against your hand, and looked at.
	var tug: Vector2 = (mouse-g.from).limit_length(9.)
	var hold: Vector2 = near.lerp(c+Vector2(27, -2), smoothstep(.05, .55, u))+tug
	var roll := lerpf((near-(c+Vector2(20, 14))).angle()+PI*.5, .35, smoothstep(.05, .55, u))
	var pose := "close"
	match g.way:
		"throw":
			# Back over the shoulder, a moment of weight, and round over the top. What was in the hand leaves along the way the hand is going.
			var back := smoothstep(.80, 1.22, u)
			var go := clampf((u-1.34)/.26, 0., 1.)
			var a := lerpf(-1.30, 1.75, go*go*(3.-2.*go))
			hold = hold.lerp(_over(c, a), back)
			roll = lerpf(roll, a*.85+.25, back)
			if go > 0. and held_v.length() > 60. and held_v.angle() > slip:
				took = 2
				let_go = t
				pose = "open"
				g.throw_it(held_v.normalized()*rng.randf_range(500., 640.))
				var low := stage() == "D"
				g._hear("yeet", -9., .7 if low else 1.)
				m.say("Yeet." if low else "Yeet!", "normal" if low else "happy")
				said = m.bubble_lbl.text
		"eat":
			hold = hold.lerp(c+Vector2(4, 13), smoothstep(.75, 1.1, u))
			roll = lerpf(roll, -.7, smoothstep(.75, 1.1, u))
			g.toy.scale = Vector2.ONE*(1.-smoothstep(1.05, 1.2, u))
			if u > 1.15 and not q.has_meta("ate"):
				q.set_meta("ate", true)
				g._hear("chew", -6.)
				m.pip_rect.pivot_offset = m.pip_rect.size*.5
			if u > 1.2: hold = c+Vector2(15, 17+1.5*absf(sin(u*11.)))
			if u > 2.15:
				took = 2
				g.at = c+Vector2(4, 9)
				g.toy.scale = Vector2.ONE
				g.set_mark("bitten")
				g._hear("spit", -6.)
				g.spray(c+Vector2(4, 9), Vector2(260, -90))
				g.throw_it(Vector2(rng.randf_range(210., 330.), rng.randf_range(-230., -140.)))
		"bend":
			var w := smoothstep(.8, 1.05, u)*(1.-smoothstep(1.7, 1.9, u))
			roll += .75*w*sin(clampf((u-.9)/.5, 0., 1.)*PI*1.5)
			hold += Vector2(1.2*sin(u*40.), 0.)*w
			if u > 1.35 and g.mark != "bent":
				g.set_mark("bent")
				g._hear("take", -5., .7)
			hold = hold.lerp(near, smoothstep(1.9, 2.25, u))
			if u > 2.3:
				took = 2
				g.at = near
				g.give()
		_:
			# Kept, and looked at. Later it comes back with something on it.
			var long_ := 2.3
			roll += .18*sin(u*1.7)
			if g.way == "stain" and u > 1.4 and g.mark != "stained":
				g.set_mark("stained")
				g.spray(hold+Vector2(0, 6), Vector2(10, 40), true)
			hold = hold.lerp(near, smoothstep(long_-.45, long_, u))
			if u > long_:
				took = 2
				g.at = near
				g.give()
	return [hold, roll, pose]

var was_front := []

func _paws(g: String) -> void:
	_clear_paws()
	var two: bool = g in ["hide", "peek", "press", "guard"]
	if not (two or g in ["wave", "rub", "hold", "hush", "push", "grab"]): return
	palm = g in PALMS
	var deck: Node = m.pip_rect.get_parent()
	for k in (2 if two else 1):
		var q := TextureRect.new()
		m.morph._fit_paw(q, -1. if k == 0 and two else 1., false, -1, palm)
		deck.add_child(q)
		var arm := Node2D.new()
		arm.set_script(PawArm)
		deck.add_child(arm.upper)
		deck.add_child(arm)
		q.position = _behind(-1. if k == 0 and two else 1.)-q.pivot_offset
		var f := PawPose.new()
		f.dress(q, palm)
		paws.append(q)
		arms.append(arm)
		poses.append(f)
		was_front.append(false)
		_stack(q, arm, false)

## Out of sight behind Pip, or in front with only the upper arm still behind.
func _stack(q: Control, arm: Node2D, front: bool) -> void:
	var deck: Node = m.pip_rect.get_parent()
	for n in [q, arm, arm.upper]: deck.move_child(n, deck.get_child_count()-1)
	var at: int = m.pip_rect.get_index()
	deck.move_child(arm.upper, at)
	at = m.pip_rect.get_index()+(1 if front else 0)
	deck.move_child(q, at)
	deck.move_child(arm, at)

func _behind(side: float) -> Vector2: return m.pip_rect.position+Vector2(34.+side*9., 42.)

## From behind the body, out past its edge, and then up in front of it: always the long way round.
func _swing(side: float, mark: Vector2, w: float) -> Vector2:
	var a := _behind(side)
	var mid: float = m.pip_rect.position.x+34.
	var out := Vector2(mid+side*2.*(39.-.25*absf(a.x-mid)-.25*absf(mark.x-mid)), a.y+9.)
	return a.lerp(out, w).lerp(out.lerp(mark, w), w)

static func ease_(x: float) -> float:
	x = clampf(x, 0., 1.)
	return x*x*x*(x*(x*6.-15.)+10.)                   # how an arm speeds up and slows down

## Paws come out from behind Pip, do their thing and go back the same way. They follow their mark a little late, like anything with weight.
func _hands(_u: float, dt: float) -> void:
	if paws.is_empty(): return
	var c: Vector2 = m.pip_rect.position+Vector2(34, 34)
	var reach := minf(.52, gesture_length*.27)
	for k in paws.size():
		var q: TextureRect = paws[k]
		var side := -1. if k == 0 and paws.size() == 2 else 1.
		var at := t-(.075 if k == 1 else 0.)                  # two hands never do it at the same moment
		var w := ease_(at/reach)*(1.-ease_((t-gesture_length+reach*.95-(.06 if k == 0 and paws.size() == 2 else 0.))/(reach*.88)))
		var mark := c
		var roll := 0.
		var pose := "open"
		var live := sin(m.t_time*1.7+k*2.1)*.5                # nobody holds a hand perfectly still
		match now[4]:
			"wave":
				# From the elbow, with the wrist trailing behind.
				# The elbow stays where it is and the forearm swings over it. The wrist follows a moment later, and the hand gives with it.
				var on := smoothstep(reach*.8, reach+.2, t)*(1.-smoothstep(1.45, 2.05, t))
				var from := c+Vector2(23., 21.)
				var swing := .06+.25*sin(t*9.4)*on
				var wrist := from+Vector2(sin(swing), -cos(swing))*q.size.y*1.06
				roll = swing-.10+.34*sin(t*9.4-.95)*on
				mark = wrist+Vector2(0., -.725*q.size.y).rotated(roll)
				q.set_meta("elbow", from)
				q.set_meta("tilt", Vector2(.10-.05*absf(sin(t*9.4))*on, -.30*sin(t*9.4-1.5)*on))
				pose = "wave"
			"rub":
				# Fingertips on the cheek. The fingers do it, three strokes and a stop, and the wrist goes along a little.
				var u := maxf(0., t-reach)
				var turn_ := fposmod(u, .92)
				var stroke := fposmod(turn_, .19)/.19
				var pull := (smoothstep(0., .42, stroke)*(1.-smoothstep(.50, 1., stroke))) if turn_ < .57 and w > .9 else 0.
				var where := Vector2(15., 5.)+Vector2(1.4*sin(floorf(u/.92)*2.3), 1.6*cos(floorf(u/.92)*1.7))     # never twice on the same spot
				roll = -.66+.07*pull
				mark = c+where+Vector2.DOWN.rotated(roll)*2.4*pull          # the mark is where the fingertips are
				poses[k].flex = .60*pull
				pose = "scratch"
			"hush":
				mark = c+Vector2(4., 5.+live*.6)
				roll = -.34
				pose = "hush"
			"hide", "peek":
				var look := 0.
				if now[4] == "peek": look = ease_((t/maxf(gesture_length, .1)-.42)/.12)
				mark = c+Vector2(side*(11.5+.5*look), -5.+side*.8+live*.5+look*(1. if k == 0 else 6.))
				roll = -side*(.36+.05*k)
				pose = "through" if look > .1 else "cover"
				poses[k].gap = .34*look if k == 0 else .12*look
			"guard":
				mark = c+Vector2(side*14.5, 2.+side*1.2+live)
				roll = -side*.30
				pose = "guard"
			"press":
				mark = c+Vector2(side*24., 0.+side*.7)
				roll = side*.10
				q.scale = Vector2.ONE*1.1
				pose = "flat"
			"grab":
				var r := _grab(c, q, reach)
				mark = r[0]
				roll = r[1]
				pose = r[2]
			"hold", "push":
				var point: Vector2 = m.pip_rect.get_parent().get_global_transform_with_canvas().affine_inverse()*mouse
				var toward := point-c
				if toward.length()>43. and release_at < 0.: release_at=t
				if release_at >= 0.: w *= 1.-ease_((t-release_at)/.34)
				mark = c+toward.limit_length(43.)
				var closed: bool = now[4]=="hold" and w>.97 and release_at<0.
				pose = "reach" if w < .8 or now[4] == "push" else "close"
				if closed != gripping:
					var tip := q.position+q.pivot_offset
					gripping = closed
					m.morph._fit_paw(q, 1., closed, -1, palm)
					poses[k].dress(q, palm, closed)
					q.position = tip-q.pivot_offset
				# The hand is in line with the forearm, give or take what a wrist allows.
				var line: float = (arms[k].elbow-mark).angle()
				roll = line+(.05 if closed else -PI*.5)
				if now[4] == "push": mark += toward.normalized()*7.*smoothstep(reach, reach+.16, t)
		var front := w > .5
		if front != was_front[k]:
			was_front[k] = front
			_stack(q, arms[k], front)
		if w < .97:                                             # on the way: fingers trail behind the wrist
			roll = lerp_angle(side*1.9, roll, smoothstep(.25, .95, w))
			if w < .72: pose = "rest"
		var held: bool = now[4] == "grab" and took == 1
		if held:
			# An arm with a weight in it: it follows, it never jumps.
			if not holding:
				held_at = q.position+q.pivot_offset
				held_v = Vector2.ZERO
			for n in 4:
				held_v += ((mark-held_at)*1150.-held_v*66.)*dt*.25
				held_at += held_v*dt*.25
			mark = held_at
		holding = held
		q.position = mark-q.pivot_offset if gripping or held else q.position.lerp(_swing(side, mark, w)-q.pivot_offset, 1.-exp(-dt*(24. if now[4] != "wave" or w < .97 else 70.)))
		q.rotation = lerp_angle(q.rotation, roll, 1.-exp(-dt*20.))
		if held and m.cursor_grab.on and not m.cursor_grab.loose: m.cursor_grab.carry(q.position+q.pivot_offset+Vector2(-1.5, 3.).rotated(q.rotation), clampf(q.rotation*.6, -1.2, 1.2))
		q.visible = w > .02
		arms[k].visible = q.visible
		arms[k].upper.visible = q.visible
		poses[k].frame(dt, pose)
		arms[k].follow(q, c+Vector2(side*19., 13.), side, gripping, palm)

## A reaction was called off: the hands still go back where they came from.
func _leave(dt: float) -> void:
	for q in leaving.duplicate():
		q[3] += dt
		if q[3] >= LEAVE or not at_table():
			leaving.erase(q)
			_drop(q)
			continue
		var u: float = q[3]/LEAVE
		if u > .5 and not q[0].has_meta("back"):
			q[0].set_meta("back", true)
			_stack(q[0], q[1], false)
		q[0].position = _swing(q[5], q[4], 1.-smoothstep(0., 1., u))-q[0].pivot_offset
		q[0].rotation = lerp_angle(q[0].rotation, q[5]*1.9, 1.-exp(-dt*14.))
		q[2].frame(dt, "rest")
		q[0].remove_meta("elbow")
		q[1].follow(q[0], m.pip_rect.position+Vector2(34.+q[5]*19., 47.), q[5], false, q[6])
