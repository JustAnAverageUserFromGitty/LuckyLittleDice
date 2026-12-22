extends "res://scripts/events/event.gd"
## What the five friend disappearances share (prototypes for review, F9 only). One friend leaves the row and acts on a dimmed table,
## Pip watches from the usual place, and afterwards the board is exactly as it was: nobody is really gone, nothing is saved.
## Nothing is hurt, nothing jumps out. Each one is about a different way of losing somebody.
const VOICE := {"Bo": .72, "Tilly": 1.34, "Mags": 1.14, "Biscuit": .95, "Nib": 1.5, "Pip": 1.}
const Acts := preload("res://scripts/friend_acts.gd")
var cast := {}                    # the others, still in the row: they watch, and each is a little late in a different way
var bob := Vector3.ZERO           # the head of the one who is acting follows the body: x, y, and how fast it leans
var bob_v := Vector2.ZERO
var was_at := Vector2.ZERO
var was_v := Vector2.ZERO
var who := 0
var holder: Control               # the real seat, hidden while a copy acts
var actor: Control                # origin: the middle of the friend's die
var die: TextureRect
var head: TextureRect
var head_look := Vector2i.ZERO
var head_grin := 0
var head_scared := false
var dark := .80
var seat := Vector2.ZERO

func _seat(i: int) -> void:
	who = i
	borrow_pip()
	v = {"veil": 0., "smile": .6, "brow": 0., "squint": 0., "lids": 1., "up": 0., "x": 0., "y": 0., "size": 1., "a": 1.}
	holder = m.die_rects[i].get_parent()
	seat = m.die_rects[i].global_position+Vector2(24, 24)
	actor = Control.new()
	actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actor.position = seat
	was_at = seat
	_others()
	root.add_child(actor)
	die = _pic(m.die_rects[i].texture, Vector2(48, 48), Vector2(-24, -24))
	head = _pic(m.friend_icons[i].texture, Vector2(40, 40), Vector2(-20, -46))
	actor.add_child(die)
	actor.add_child(head)
	holder.modulate.a = 0.
	face()

func _pic(tex: Texture2D, size: Vector2, at: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.size = size
	r.position = at
	r.pivot_offset = size*.5
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func tex(look := Vector2i.ZERO, grin := 0, scared := false) -> Texture2D:
	return m.A.face_icon(m.FRIENDS[who]["c"], false, who, false, false, look, grin, scared)

func face(look := Vector2i.ZERO, grin := 0, scared := false) -> void:
	head_look = look
	head_grin = grin
	head_scared = scared
	head.texture = tex(look, grin, scared)

## Somebody speaks. The name is there at once, the words come letter by letter.
func as_(name_: String, text: String, hold := -1., pace := 1.) -> void:
	var pre := name_+":  "
	line.text = pre+text
	line.visible_characters = pre.length()
	line_box.visible = true
	speaking = pre+text
	said = pre.length()
	voice_pitch = VOICE.get(name_, 1.)
	speaker = name_
	var rate: float = minf(m.text_speed, 60.)*.62*pace
	set_meta("rate", rate)
	await wait(text.length()/rate+(maxf(1.1, text.length()*.035) if hold < 0. else hold))

var speaker := ""

# ---------- the others ----------

func _others() -> void:
	for j in 5:
		var ic: TextureRect = m.friend_icons[j]
		if j == who or m.hz.gone(j) or not ic.visible: continue
		var n := _pic(ic.texture, Vector2(24, 24), ic.get_global_rect().position)
		n.position = Vector2(m.die_rects[j].get_parent().global_position)+ic.position
		n.pivot_offset = Vector2(12, 22)
		root.add_child(n)
		cast[j] = {"node": n, "at": n.position, "mood": "calm", "next": [], "h": 0., "hv": 0., "squash": 0., "lean": 0., "act": 9., "side": 1., "alone": true, "key": "", "was": ic.self_modulate.a, "lit": 0.}
		ic.self_modulate.a = 0.

## What they feel. The nearest ones notice first. calm, watch, scared, glad, down, away, you
func company(mood: String, only := [], gap := .16) -> void:
	for j in cast:
		if not only.is_empty() and not j in only: continue
		var far: float = absf(cast[j].at.x+12.-actor.position.x)/80.
		cast[j].next = [t+.10+gap*far+randf()*.12, mood]

func jump(j: int, speed := 62.) -> void:
	if cast.has(j) and cast[j].h <= 0.: cast[j].hv = speed

## The thing they always do together, begun by the one who is left.
func reach(j: int, toward: int, alone := true) -> void:
	if not cast.has(j): return
	cast[j].act = 0.
	cast[j].side = signf(toward-j)
	cast[j].alone = alone

func _company(dt: float) -> void:
	for j in cast:
		var c: Dictionary = cast[j]
		var n: TextureRect = c.node
		if not c.next.is_empty() and t >= c.next[0]:
			if c.next[1] == "scared" and c.mood != "scared": c.hv = 34.
			c.mood = c.next[1]
			c.next = []
		var d: Vector2 = actor.position-(c.at+Vector2(12, 12))
		var side := signf(d.x)
		var look := Vector2i.ZERO
		if c.mood in ["watch", "scared"] and v.a > .05: look = Vector2i(int(side) if absf(d.x) > 22. else 0, -1 if d.y < -34. else 0)
		elif c.mood == "down": look = Vector2i(0, 1)
		elif c.mood == "away": look = Vector2i(-int(side), 0)
		var grin := 1 if c.mood == "glad" else 0
		var lean: float = {"watch": .10*side, "scared": -.13*side, "away": -.16*side}.get(c.mood, 0.)
		var a := [0., 0., 0., 0., 0., 0.]
		if c.act < Acts.LONG[j]:
			var before: float = c.act
			c.act += dt
			a = Acts.gesture(j, c.side, c.act, c.alone)
			if a[4] > .4: look = Vector2i(int(c.side), 0)
			grin = 1 if a[5] > .5 and c.act > .1 else 0
			if j == 3:
				for at in [.2, .52, 1.85]:
					if before < at and c.act >= at: sound(preload("res://audio/goodbye/thump.wav"), -15. if at < 1. else -21.)
		c.hv -= 330.*dt
		c.h += c.hv*dt
		if c.h <= 0.:
			if c.hv < -30.: c.squash = clampf(-c.hv*.0022, 0., .16)
			c.h = 0.
			c.hv = 0.
		c.squash = move_toward(c.squash, 0., dt*.7)
		c.lean = lerpf(c.lean, lean, 1.-exp(-dt*4.5))
		var fear: float = .5*sin(t*38.+j) if c.mood == "scared" and not soft else 0.
		n.position = c.at+Vector2(a[3]+fear*.6, a[1]-c.h)
		n.rotation = c.lean+a[0]+.03*sin(t*(1.1+.23*j)+j)
		var tall: float = 1.+a[2]-c.squash+.022*sin(t*(1.9+.17*j)+j*2.)-(.05 if c.mood == "scared" else 0.)
		n.scale = Vector2(2.-tall, tall)
		n.modulate = Color.WHITE.lerp(Color(.80, .75, .86), v.veil*(1.-c.lit))
		var key := "%s %d %s" % [look, grin, c.mood == "scared"]
		if key != c.key:
			c.key = key
			n.texture = m.A.face_icon(m.FRIENDS[j]["c"], false, j, false, false, look, grin, c.mood == "scared")

# ---------- the one who is leaving ----------

## A little jump, the way they all move: down first, then up, then a squash.
func hop(to: Vector2, high := 14., took := .42) -> void:
	var from := actor.position
	var t0 := t
	while t < t0+took:
		var u := (t-t0)/took
		var k := smoothstep(.12, .92, u)
		actor.position = from.lerp(to, k)+Vector2(0., -4.*high*k*(1.-k))
		var s := .10*(smoothstep(.0, .10, u)*(1.-smoothstep(.10, .2, u))+smoothstep(.86, .93, u)*(1.-smoothstep(.94, 1., u)))
		actor.scale = Vector2(1.+s, 1.-s*1.4)*v.size
		await ticked
	actor.position = to
	actor.scale = Vector2.ONE*v.size
	sound(preload("res://audio/foley/tap.wav"), -21., randf_range(.9, 1.1))

func _frame(dt: float) -> void:
	veil.modulate.a = v.veil*dark
	pip.at = home()+Vector2(0., roundf(sin(t*2.6)*2.)*(1.-.7*v.veil))
	for k in ["smile", "brow", "squint", "lids"]: pip.set(k, v[k])
	if actor and v.a > .05: pip.look = pip.towards(actor.position)
	pip.step(dt, mouth if speaker == "Pip" else 0.)
	actor.modulate.a = v.a
	# They breathe, each a little off the beat, and the head of the one who is talking nods.
	head.position.y = -46.+sin(t*2.1+who)*.9-(1.6*mouth if speaker == m.FRIENDS[who]["n"] else 0.)
	# The head has weight of its own: it stays behind when the body starts, and arrives after it.
	var vel := ((actor.position-was_at)/maxf(dt, .001)).limit_length(260.)
	was_at = actor.position
	bob_v += (-(vel-was_v)*.30-Vector2(bob.x, bob.y)*230.*dt-bob_v*13.*dt)
	was_v = vel
	bob.x = clampf(bob.x+bob_v.x*dt, -4., 4.)
	bob.y = clampf(bob.y+bob_v.y*dt, -4., 4.)
	head.position.y += bob.y
	head.position.x = -20.+bob.x
	die.rotation = clampf(vel.x*.0007, -.09, .09)
	_company(dt)
	_act(dt)

func _act(_dt: float) -> void: pass

func _restore() -> void:
	holder.modulate.a = 1.
	for j in cast: m.friend_icons[j].self_modulate.a = cast[j].was
	return_pip()

## Lights up again. The seat fills while nobody is looking: this was only a rehearsal.
func _end(words: String) -> void:
	hush()
	company("calm")
	glide("veil", 0., 1.6)
	glide("smile", .8, 1.)
	glide("brow", 0., 1.)
	glide("squint", .3, 1.)
	music(1., 2.5)
	await wait(1.7)
	result.line = words
	finish()
