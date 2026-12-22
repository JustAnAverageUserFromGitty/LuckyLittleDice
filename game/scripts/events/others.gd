extends "res://scripts/events/event.gd"
## "You're just like the others..." A prototype for review: every word here is a proposal and nothing schedules it (F9 only).
## Pip stops in the middle of being cheerful and says nothing. A machine somewhere lets go. While it sinks, fingerprints come up on
## Pip's face, one after another, everywhere anybody ever clicked. Then Pip says it, and waits for what your hand does.
## Nothing jumps out. Touching and not touching are both answered, and neither is punished.
const FALL := preload("res://audio/pip/descent.wav")
const FALL_SHORT := preload("res://audio/pip/descent_short.wav")
var marks: Node2D
var prints := []                 # [place in face radii, size, turn, strength, when it came]
var due := []                    # when the next ones come
var waiting := false
var touched := false
var near_for := 0.

## A fingertip left in skin: a few broken ridges round an off-centre core.
class Marks extends Node2D:
	var list := []
	var clock := 0.
	var wash := 0.
	func _draw():
		for p in list:
			var a: float = smoothstep(0., .5, clock-p[4])*p[3]*(1.-(wash if p.size() < 6 else 0.))
			if a < .01: continue
			# Pressed skin first, then the ridges: arches over a core, flat lines under it, a few of them missing where the finger was lifted.
			draw_set_transform(p[0], p[2], Vector2(1., 1.42)*p[1])
			for k in 4: draw_circle(Vector2.ZERO, .088-.012*k, Color(.42, .12, .20, .085*a))
			var odd := int(absf(p[2])*97.)
			for k in 8:
				var r := .010+.0094*k
				var from := PI*1.02+.10*sin(odd+k*2.1)
				var to := TAU*.995+.10*cos(odd*2+k*1.7)
				var ink := Color(.27, .06, .15, .58*a*(.55+.45*absf(sin(odd+k*1.3))))
				draw_arc(Vector2(.004*sin(odd), .012), r, from, to, 16, ink, .0040)
				if k > 1 and (k+odd)%5 != 0:                        # the arch runs down its sides
					for side in [-1., 1.]: draw_line(Vector2(side*r, .010), Vector2(side*r*.93, .010+sqrt(maxf(0., .0072-r*r))*.62), ink, .0040)
			for k in 3:
				var y := .030+.013*k
				var half := sqrt(maxf(0., .0066-y*y))*.45
				draw_line(Vector2(-half, y+.003), Vector2(half, y-.002), Color(.27, .06, .15, .40*a), .0038)
		draw_set_transform(Vector2.ZERO)

func _build() -> void:
	borrow_pip()
	v = {"near": 0., "real": 0., "veil": 0., "smile": .9, "lids": 1., "brow": .2, "squint": .6, "tired": 0., "tear": 0., "down": 0., "follow": 0., "wash": 0., "jaw": 0., "dark": 1., "lean": 0.}
	marks = Marks.new()
	root.add_child(marks)
	root.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and waiting and _on_face(e.position): _touch(e.position))
	var r := RandomNumberGenerator.new()
	r.seed = 4812
	var many := 13 if soft else 46
	var at := 0.
	var hand := []                            # places still to come from the same hand: two, three or four fingertips side by side
	var lean := 0.
	for i in many:
		var where := Vector2.ZERO
		if hand.is_empty():
			for _try in 80:
				where = Vector2.from_angle(r.randf()*TAU)*sqrt(r.randf())*.80
				if _free(where, .18): break
			lean = -where.x*.7+r.randf_range(-.25, .25)
			var dir := Vector2.from_angle(lean)*(-1. if where.x > 0. else 1.)
			if i > 4:
				for k in r.randi_range(0, 3): hand.append(where+dir*.168*(k+1)+dir.orthogonal()*[.03, .02, -.05][k])
		else:
			where = hand.pop_front()
			if not _free(where, .135): where = Vector2(9, 9)              # (that finger touched nothing)
		var small := r.randf() < .25
		prints.append([where, (.74 if small else 1.)*r.randf_range(.88, 1.1), lean+r.randf_range(-.12, .12), r.randf_range(.35, 1.), 0.])
		at += lerpf(1.15, .06, pow(float(i)/many, .55))*r.randf_range(.7, 1.3)*(.35 if not hand.is_empty() else 1.)
		due.append(at)

func _free(w: Vector2, gap: float) -> bool:
	if w.length() > .86: return false
	if absf(absf(w.x)-.36) < .19 and absf(w.y+.06) < .17: return false         # not the eyes
	if absf(w.x) < .34 and absf(w.y-.40) < .15: return false                   # nor the lips
	return not prints.any(func(o): return o[0].distance_to(w) < gap)

func _on_face(p: Vector2) -> bool: return p.distance_to(pip.at) < pip.r

func _touch(p: Vector2) -> void:
	if touched: return
	touched = true
	var n: Array = [(p-pip.at)/pip.r, 1.05, .2, 1., t, "yours"]
	marks.list.append(n)
	sound(Sounds.get_it("lid"), -16.)

func _story() -> void:
	music(0., 5.)
	await say("Again? Okay! One more ro", .15)
	# The mouth stays open a moment after the voice has gone.
	glide("jaw", .22, .2)
	glide("squint", 0., 1.4)
	await wait(1.1)
	hush()
	glide("jaw", 0., 1.6)
	glide("smile", .05, 3.4)
	glide("follow", 1., .8)
	await wait(2.6)
	# Closer, slowly. It is looking at your hand, and then at you.
	glide("near", 1., 7.5)
	glide("veil", .86, 6.)
	glide("real", .30 if soft else .74, 9.)
	glide("brow", 0., 2.)
	await wait(1.9)
	sound(FALL_SHORT if soft else FALL, -19. if soft else -12.)
	var began := t
	var last: float = due[-1]
	var fall := 3.2 if soft else 7.4
	for i in prints.size():
		while t < began+due[i]/last*(fall-.5): await ticked
		prints[i][4] = t
		marks.list.append(prints[i])
		# The first ones are felt. After a few, Pip doesn't blink any more.
		if i < 3:
			glide("squint", .75-.2*i, .06)
			pip.look = prints[i][0]*Vector2(1., -1.)
			await wait(.16)
			glide("squint", 0., .5)
		elif i == 4: glide("lids", 1.12, .8)
		elif i == 9: pip.blinking = false
	while t < began+fall: await ticked
	glide("lids", .94, .12)                       # something heavy has reached the bottom
	glide("tired", .5, 4.)
	await wait(2.4)
	await _slow([["You're just", .55], [" like", .95], [" the others...", 2.9]], .74, .50)
	hush()
	glide("down", 1., 1.1)
	glide("brow", .7, 2.2)
	await wait(2.1)
	await _slow([["They all said", .45], [" one more.", 1.9]], .84, .62)
	await _slow([["I thought that meant", .8], [" they liked me.", 2.3]], .86, .55)
	hush()
	glide("down", 0., .9)
	glide("brow", .25, 1.)
	if not soft: glide("tear", .4, 6.)
	# Now it only waits. No words, no button, no clock on the screen.
	waiting = true
	pip.blinking = true
	var until := t+8.
	while t < until and not touched: await ticked
	waiting = false
	result.touched = touched
	if touched:
		glide("lids", 0., .7)
		glide("lean", 1., 1.6)
		glide("smile", .30, 2.4)
		await wait(2.6)
		await _slow([["There.", 1.5], [" That's how it starts.", 2.2]], .88, .6)
	else:
		glide("brow", .9, 1.2)
		await wait(.8)
		await _slow([["You didn't.", 2.0]], .9, .6)
		glide("smile", .35, 1.8)
		await _slow([["...Thank you.", 2.2]], .96, .55)
	hush()
	# It is put away carefully, in the order it came. Yours goes last.
	glide("wash", 1., 2.8)
	glide("tear", 0., 1.5)
	glide("lids", 1., 1.2)
	glide("lean", 0., 1.6)
	await wait(1.5)
	glide("near", 0., 3.)
	glide("real", 0., 2.2)
	glide("tired", 0., 2.)
	glide("veil", 0., 3.2)
	glide("follow", 0., 1.)
	glide("smile", .9, 1.1)
	glide("brow", .2, 1.)
	music(1., 4.)
	await wait(3.3)
	result.line = "...und! One more round! Your turn."
	finish()

## One sentence in pieces, with a silence written for each.
func _slow(pieces: Array, pitch: float, pace: float) -> void:
	var all := ""
	for k in pieces.size():
		var from := all.length()
		all += pieces[k][0]
		line.text = all
		line.visible_characters = from
		line_box.visible = true
		speaking = all
		said = from
		voice_pitch = pitch
		set_meta("rate", minf(m.text_speed, 60.)*pace*.62)
		await wait(pieces[k][0].length()/float(get_meta("rate"))+pieces[k][1])

func _frame(dt: float) -> void:
	veil.modulate.a = v.veil
	var n: float = v.near
	var breath := sin(t*1.15)
	pip.r = lerpf(31., 66. if soft else 104., n)*(1.+.006*breath*n)
	pip.at = home().lerp(Vector2(320, 148), n)+Vector2(sin(t*.43)*1.6, breath*1.5)*n
	var to_hand: Vector2 = (pointer-pip.at)
	if v.lean > 0. and touched: pip.at += to_hand.limit_length(9.)*v.lean
	pip.cell = 2. if soft else lerpf(2., .5, smoothstep(.15, .6, v.real))
	pip.real = v.real
	pip.eyes = minf(.45 if soft else 1., smoothstep(.1, .7, n))
	for k in ["smile", "squint", "brow", "tired", "tear", "jaw", "lids"]: pip.set(k, v[k])
	pip.tilt = .05*v.down+.03*v.lean*signf(to_hand.x)
	pip.pupil = .5+.28*v.follow*(1. if waiting else .4)
	if waiting or n < .25 or marks.list.size() > 3:
		# It follows your hand first. Once the marks are many, it only looks at you.
		var hand: Vector2 = pip.towards(pointer)*v.follow
		var you := Vector2(0., .02)
		pip.look = (hand if waiting or n < .45 else hand.lerp(you, smoothstep(.45, .9, n))).lerp(Vector2(.12, -.75), v.down)
	pip.step(dt, mouth)
	marks.position = pip.at
	marks.rotation = pip.tilt
	marks.scale = Vector2.ONE*pip.r
	marks.modulate.a = smoothstep(.15, .5, n)
	marks.clock = t
	marks.wash = v.wash
	for p in marks.list:
		if p.size() > 5: p[3] = 1.-smoothstep(.1, .6, 1.-n)
	marks.queue_redraw()

func _restore() -> void:
	return_pip()
