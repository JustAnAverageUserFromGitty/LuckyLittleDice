extends CanvasLayer
## How Pip kills a friend: by hand, slowly, and hardly saying a word (friends.gd calls run()). Asked for by the user on 2026-12-22. Lines are Proposed.
## Nothing jumps out and nothing is torn. What is frightening is how careful the hands are.
const Arm := preload("res://scripts/paw_arm.gd")
const Pose := preload("res://scripts/paw_pose.gd")
const INK := Color("2b1d2e")
const EYE := Color("3a2540")
const BIG := 62.                   # how big the friend stands there
const HAND := 88.
var m
var who := 0
var t := 0.
var face := TextureRect.new()
var dim := ColorRect.new()
var ground := Node2D.new()
var home := Vector2.ZERO           # where the friend stands
var at := Vector2.ZERO
var fear := 0.                     # how much they shake
var push := Vector2.ZERO           # pushed by the hands
var squash := Vector2.ONE
var squash_v := Vector2.ZERO
var squash_to := Vector2.ONE
var turn := 0.
var turn_to := 0.
var breathing := 1.
var cracks := 0
var stain := 0.
var stain_to := 0.
var hands := []                    # [paw, arm, fingers, at, wanted, speed, turned, wanted turn, pose, side, pressed]
var crumbs := []
var over := false
var heart_at := INF
var heart_gap := .62
static var noise := FastNoiseLite.new()

func run(main_, i: int) -> void:
	m = main_
	who = i
	layer = m.morph.layer.layer
	var die: Rect2 = m.die_rects[i].get_global_rect()
	home = die.get_center()+Vector2(0, 4)
	home.x = clampf(home.x, 74, 366 if i != 4 else 326)
	at = home
	dim.color = Color(.05, .02, .05, 0)
	dim.size = Vector2(640, 360)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	ground.draw.connect(_ground)
	add_child(ground)
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = Vector2.ONE*BIG
	face.pivot_offset = Vector2(BIG*.5, BIG*.92)
	face.z_index = 2
	add_child(face)
	_look("normal")
	_place()
	# They step forward out of their own small picture
	var from: Vector2 = m.friend_icons[i].get_global_rect().get_center()
	m.friend_icons[i].modulate.a = 0.
	var come := create_tween().set_parallel()
	come.tween_property(dim, "color:a", .42, 1.1)
	come.tween_method(func(k: float):
		at = from.lerp(home, k)
		squash = Vector2.ONE*lerpf(.4, 1., k), 0., 1., .7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	m.pip_expr = "normal"
	_quiet()
	await _w(1.0)
	match i:
		0: await _bo()
		1: await _tilly()
		2: await _mags()
		3: await _biscuit()
		4: await _nib()
	heart_at = INF
	m.friend_lbl.text = ""
	for h in hands: _go(h, Vector2(52, 52), 1.6, "rest")
	await _w(.55)
	for h in hands: h[0].hide()
	await _w(1.1)
	# What is left goes back to where the friend always stood
	var gone := create_tween().set_parallel()
	gone.tween_property(dim, "color:a", 0., 1.)
	var small: Vector2 = m.friend_icons[i].get_global_rect().get_center()
	var was := at
	gone.tween_method(func(k: float):
		at = was.lerp(small+Vector2(0, 12.*(1.-k)), k)
		squash_to = Vector2.ONE*lerpf(1., 24./BIG, k)
		squash = squash_to, 0., 1., .9).set_trans(Tween.TRANS_SINE)
	gone.tween_method(func(k: float): stain_to = k, stain_to, 0., .7)
	await gone.finished
	over = true

# ---------- the five ----------

## The end of the story. The hand is there before the word is.
func _bo() -> void:
	_they("...and the ending. The ending is the best part. Sit down, sit down.")
	await _w(2.2)
	var a := _hand(1.)
	_go(a, at+Vector2(8, -30), _way(), "open")
	await _w(.7)
	for k in 3:                                                   # strokes his head, the way you would
		_go(a, at+Vector2(10, -25), _way()+.1, "guard", .3)
		_look("shut")
		await _w(.42)
		_go(a, at+Vector2(-7, -21), _way()-.12, "cover", .35)
		m.sfx.kit("paper_open", -30.0, false)
		await _w(.46)
	_look("normal")
	_they("Heh. ...Where was I? Yes. Your grandmother looked at me, and she sai-")
	await _w(2.5)
	var b := _hand(-1.)
	_go(b, at+Vector2(-5, 3), _way()+.35, "guard")
	await _w(.30)
	_they("")
	_press(b, 1.)
	_sound("res://audio/goodbye/felt.wav", -9.)
	_look("scared")
	_go(a, at+Vector2(9, -12), _way()-.3, "cover", .8)            # and the other holds him still
	heart_at = t
	for k in 3:
		fear = [1., .62, .28][k]
		_sound("res://audio/killed/press.wav", -13.-3.*k, .9)
		squash_to = Vector2(1.06, .90)
		await _w([1.5, 1.1, .8][k])
		if k == 0: _pip("Don't.")
		fear = .06
		heart_gap += .30
		await _w([.45, .8, 1.3][k])
	fear = 0.
	breathing = 0.
	heart_at = INF
	await _w(1.7)                                                 # it stays there a little longer than it has to
	_look("killed")
	turn_to = .13
	squash_to = Vector2(1.02, .96)
	_go(b, at+Vector2(-52, 6), _way()+.7, "rest", 0.)
	_go(a, at+Vector2(10, -27), _way(), "open", 0.)
	await _w(1.3)
	_go(a, at+Vector2(-6, -21), _way()-.1, "cover", .3)           # one more
	await _w(1.5)

## She only wanted a nice picture.
func _tilly() -> void:
	_they("Last page of the scrapbook! Get my good side!")
	for k in 2:
		squash = Vector2(.90, 1.12)
		await _w(.55)
	await _w(.5)
	var a := _hand(1.)
	var b := _hand(-1.)
	_go(a, at+Vector2(46, 8), .10, "open")
	_go(b, at+Vector2(-46, 8), -.10, "open")
	await _w(.85)
	_go(a, at+Vector2(35, 8), -.12, "guard", .4)
	_go(b, at+Vector2(-35, 8), .12, "guard", .4)
	await _w(.6)
	turn_to = -.12                                                # her chin, a little to the left
	push = Vector2(-3, 0)
	_they("Like this? Hehe, that tickles!")
	await _w(1.5)
	turn_to = .10
	push = Vector2(3, 1)
	await _w(1.1)
	turn_to = 0.
	push = Vector2.ZERO
	_they("...okay! You can take it now!")
	await _w(1.7)
	_pip("Don't move.")
	await _w(1.2)
	for k in 3:
		_go(a, at+Vector2(34.-3.6*(k+1), 8), -.14, "cover", .7+.1*k)
		_go(b, at+Vector2(-34.+3.6*(k+1), 8), .14, "cover", .7+.1*k)
		_sound("res://audio/killed/press.wav", -11.+k*2, 1.-.05*k)
		squash_to = Vector2(.92-.09*k, 1.03+.03*k)
		if k == 0:
			_they("Um. ...Ow.")
			_look("scared")
		fear = .25+.35*k
		await _w([1.5, 1.2, .8][k])
		cracks = k+1
		_look("scared" if k < 2 else "killed")
		_sound("res://audio/killed/crack%d.wav" % k, -5.)
		_sound("res://audio/hands/joint%d.wav" % [3, 1, 5][k], -4., .9)
		_they(["Pip, that's too t-", "", ""][k])
		fear = 0. if k == 2 else fear*.6
		stain_to = [0., .35, 1.][k]
		await _w(.5)
	_they("")
	breathing = 0.
	await _w(1.6)
	turn_to = -.06
	_go(a, at+Vector2(56, 12), .5, "rest", 0.)
	_go(b, at+Vector2(-56, 12), -.5, "rest", 0.)
	await _w(.9)
	_go(a, at+Vector2(19, -24), -.35, "hush", .1)                 # and tucks the bow back where it belongs
	await _w(1.6)

## She counts. Something counts with her.
func _mags() -> void:
	_they("I did the math. Every two runs, one of us goes.")
	await _w(2.6)
	var a := _hand(1.)
	a[10] = 0.
	_look("side")
	_they("It's always the one you lean on. It's always-")
	_finger(a, at+Vector2(-6, -52))
	await _w(1.9)
	_look("scared")
	_they("...One.")
	for n in 5:
		var spot: Vector2 = at+[Vector2(-13, -15), Vector2(14, -12), Vector2(-15, 7), Vector2(13, 9), Vector2(0, -3)][n]
		_finger(a, spot+Vector2(0, -9))
		await _w(maxf(.18, .5-n*.08))
		_finger(a, spot+Vector2(0, 2), .5+.1*n)
		await _w(.10)
		_sound("res://audio/killed/crack%d.wav" % mini(n/2, 2), -14.+n*2., 1.15-.06*n)
		_sound("res://audio/hands/joint%d.wav" % (n%7), -13.+n*1.5, 1.05-.03*n)
		squash = Vector2(1.03+.015*n, .95-.02*n)
		fear = .15+.12*n
		cracks = mini(3, (n+1)/2)
		_look("scared")
		_they(["...One.", "Two.", "Three. Pip, I'm still-", "f-four", "five. please"][n])
		if n == 3: stain_to = .3
		await _w([1.0, .95, 1.1, .9, 1.2][n])
	_finger(a, at+Vector2(0, -44))
	await _w(1.1)
	_pip("Don't count.")
	await _w(1.7)
	_they("s-")
	a[0].remove_meta("tip")
	_go(a, at+Vector2(2, -6), _way(), "flat", .6)                 # the whole hand, and all of its weight
	await _w(.45)
	_they("")
	_sound("res://audio/killed/press.wav", -8., .8)
	a[10] = 1.
	fear = .9
	var down := create_tween()
	down.tween_property(self, "squash_to", Vector2(1.17, .74), 1.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await down.finished
	cracks = 3
	_look("killed")
	_sound("res://audio/killed/crack2.wav", -3., .85)
	_sound("res://audio/hands/joint1.wav", -2., .72)
	fear = 0.
	breathing = 0.
	stain_to = 1.
	await _w(1.9)
	squash_to = Vector2(1.10, .84)
	_go(a, at+Vector2(26, -44), _way()+.3, "rest", 0.)
	await _w(1.6)

## He nearly made it out.
func _biscuit() -> void:
	_they("Woof! (Biscuit is doing the spin.)")
	for k in 2:
		squash = Vector2(1.12, .88)
		await _w(.35)
	var a := _hand(1.)
	_go(a, at+Vector2(9, -28), _way(), "open")
	await _w(.75)
	for k in 4:
		_go(a, at+Vector2([10, -8][k%2], -24), _way()+[.14, -.14][k%2], "rub", .3)
		_look("shut")
		turn_to = [.09, -.09][k%2]
		await _w(.33)
	turn_to = 0.
	_look("normal")
	_they("*wag wag wag*")
	await _w(.9)
	# The hand stops, and stays on him.
	_go(a, at+Vector2(0, -20), _way(), "dig", .6)
	await _w(1.1)
	_look("scared")
	_they("...woof?")
	await _w(1.2)
	var out := Vector2(26, 252)
	var door: Array = _door()
	_sound("res://audio/goodbye/latch.wav", -12.)
	await _w(.8)
	# He slips out from under it, and runs.
	_they("")
	fear = .5
	a[8] = "open"
	var start := at
	var run_ := create_tween()
	run_.tween_method(func(k: float):
		at = start.lerp(out+Vector2(44, -10), k)+Vector2(0, -8.*absf(sin(k*PI*5.)))
		squash = Vector2(1.+.08*sin(k*TAU*5.), 1.-.08*sin(k*TAU*5.)), 0., 1., 1.25)
	await _w(.55)
	_go(a, out+Vector2(48, -40), _way(), "reach", 0.)
	await run_.finished
	_look("side")
	await _w(.20)
	_go(a, at+Vector2(4, -13), _way()+.2, "dig", 1.)
	await _w(.13)
	_look("scared")
	squash = Vector2(1.16, .80)
	_sound("res://audio/goodbye/felt.wav", -6., .8)
	_they("*whine*")
	await _w(.9)
	# Back to where he belongs. He is looking at the door the whole way.
	var pull := create_tween()
	start = at
	pull.tween_method(func(k: float):
		at = start.lerp(home, k)
		_go(a, at+Vector2(4, -13), _way(), "dig", 1.), 0., 1., 2.1).set_trans(Tween.TRANS_SINE)
	fear = .7
	await _w(1.2)
	door[0].create_tween().tween_property(door[0], "scale:x", 1., .7)
	await pull.finished
	_sound("res://audio/goodbye/close.wav", -10.)
	_pip("Don't look.")
	var b := _hand(-1.)
	_go(b, at+Vector2(-4, 4), _way()+.5, "guard", 1.)
	heart_at = t
	_they("*whine*")
	for k in 3:
		fear = [.8, .45, .18][k]
		squash_to = Vector2(1.05+.02*k, .90-.03*k)
		await _w([1.3, 1.1, 1.]  [k])
		if k == 0: _they("")
		heart_gap += .35
	fear = 0.
	breathing = 0.
	heart_at = INF
	await _w(1.5)
	_look("killed")
	turn_to = -.16
	_go(b, at+Vector2(-54, 8), _way()+.8, "rest", 0.)
	# It goes on stroking him.
	for k in 5:
		_go(a, at+Vector2([10, -8][k%2], -22), _way()+[.12, -.12][k%2], "rub", .3)
		await _w(.42+.09*k)
	_go(a, at+Vector2(0, -20), _way(), "cover", .2)
	await _w(1.4)
	for n in door: n.create_tween().tween_property(n, "modulate:a", 0., .9)
	get_tree().create_timer(1.).timeout.connect(func():
		for n in door: n.queue_free())

## She has never been held before.
func _nib() -> void:
	_they("...h-hi.")
	await _w(1.6)
	var a := _hand(1., true)                                       # open, palm up, and it waits
	a[1].z_index = 1
	_go(a, at+Vector2(62, 34), -1.25, "open")
	await _w(1.6)
	_look("side")
	await _w(1.3)
	_they("for me?")
	await _w(1.4)
	_look("normal")
	var start := at
	var step := create_tween()
	step.tween_method(func(k: float):
		at = start.lerp(home+Vector2(40, 12), k)+Vector2(0, -16.*sin(PI*k))
		squash_to = Vector2.ONE*lerpf(1., .66, k), 0., 1., .8)
	await step.finished
	squash = Vector2(.76, .56)
	_sound("res://audio/goodbye/felt.wav", -16., 1.2)
	a[8] = "rest"
	_look("shut")
	_they("it's warm.")
	await _w(2.2)
	var b := _hand(-1.)
	_go(b, at+Vector2(-2, -44), PI-.35, "open")
	await _w(.9)
	_look("normal")
	_go(b, at+Vector2(0, -11), PI-.25, "guard", .5)
	await _w(1.1)
	_they("pip?")
	await _w(1.3)
	_look("scared")
	_go(b, at+Vector2(0, -3), PI-.2, "cover", .8)
	a[8] = "close"
	await _w(.8)
	_pip("Don't cry.")
	fear = .5
	heart_at = t
	heart_gap = .5
	_sound("res://audio/killed/press.wav", -12., 1.1)
	squash_to = Vector2(.56, .50)
	await _w(1.9)
	_they("i'm n-")
	b[8] = "close"
	b[10] = 1.
	a[10] = 1.
	squash_to = Vector2(.40, .34)
	await _w(.8)
	_they("")
	_sound("res://audio/killed/crack1.wav", -6., 1.1)
	fear = 0.
	heart_at = INF
	face.hide()
	await _w(1.9)
	# It turns over, and opens.
	_go(b, at+Vector2(-46, -36), PI-.9, "rest", 0.)
	await _w(.5)
	a[8] = "open"
	for k in 26: crumbs.append([at+Vector2(randf_range(-12, 12), randf_range(-3, 9)), Vector2(randf_range(-16, 16), randf_range(-22, 4)), randf_range(1.2, 3.6), Color("cecbf6").lerp(Color("8d858c"), randf_range(.3, .95))])
	_sound("res://audio/killed/crumbs.wav", -8.)
	a[7] = -1.75
	await _w(2.3)
	cracks = 3
	_look("killed")
	face.modulate.a = 0.
	at = home
	squash_to = Vector2.ONE
	squash = Vector2.ONE

# ---------- hands ----------

## Fingers point away from Pip: these are Pip's hands, and they come from there.
func _way() -> float: return clampf((at-Vector2(44, 40)).angle()+PI*.5, 1.75, 2.75)

func _hand(side: float, up := false) -> Array:
	var paw := TextureRect.new()
	m.morph._fit_paw(paw, side, false, -1, up)
	paw.size = Vector2.ONE*HAND
	paw.pivot_offset = paw.size*Vector2(.45 if (side > 0) != up else .55, .52)
	var arm := Node2D.new()
	arm.set_script(Arm)
	add_child(arm)
	add_child(arm.upper)
	add_child(paw)
	arm.z_index = 4
	var fingers := Pose.new()
	fingers.dress(paw, up)
	var from := Vector2(50, 50)
	paw.position = from-paw.pivot_offset
	var h := [paw, arm, fingers, from, from, Vector2.ZERO, 1.7, 1.7, "rest", side, 0., up, 0.]
	hands.append(h)
	return h

func _go(h: Array, to: Vector2, way: float, pose := "", press := 0.) -> void:
	if h[0].has_meta("tip"): h[0].remove_meta("tip")
	h[4] = to
	h[7] = way
	if pose != "": h[8] = pose
	h[10] = press

func _press(h: Array, k: float) -> void: h[10] = k

func _finger(h: Array, to: Vector2, press := 0.) -> void:
	h[4] = to
	h[7] = clampf(_way(), 2., 2.6)
	h[8] = "hush"
	h[10] = press
	h[0].set_meta("tip", h[0].get_meta("tip", h[3]))

func _process(dt: float) -> void:
	if m == null: return
	dt = minf(dt, .05)
	t += dt
	var shake := Vector2(sin(t*37.)+.6*sin(t*61.+1.), .7*sin(t*43.+2.))*fear*1.7*(.6+.4*sin(t*5.3))
	for n in 2:
		var k := dt*.5
		squash_v += ((squash_to-squash)*320.-squash_v*20.)*k
		squash += squash_v*k
	turn = lerpf(turn, turn_to, 1.-exp(-dt*7.))
	stain = lerpf(stain, stain_to, 1.-exp(-dt*(.55 if stain_to > stain else 6.)))
	for h in hands:
		var paw: TextureRect = h[0]
		if not paw.visible:
			h[1].visible = false
			continue
		# Weight: it sets off slowly, runs on a little, and settles. Under load it hardly moves, but it gives with whoever is beneath it.
		var stiff := 62. if h[10] < .5 else 120.
		h[5] += ((h[4]-h[3])*stiff-h[5]*2.*sqrt(stiff)*.86)*dt
		h[3] += h[5]*dt
		h[6] = lerp_angle(h[6], h[7]+h[5].x*.0007, 1.-exp(-dt*6.5))
		h[12] = lerpf(h[12], h[10], 1.-exp(-dt*9.))
		var live: Vector2 = Vector2(sin(t*1.3+h[9]*2.), sin(t*1.7+h[9]))*.7*(1.-h[12])
		var place: Vector2 = h[3]+live+shake*.55*h[12]
		if paw.has_meta("tip"): paw.set_meta("tip", place)
		paw.position = place-paw.pivot_offset
		paw.rotation = h[6]+.02*sin(t*1.1+h[9])
		paw.scale = Vector2.ONE*(1.04-.05*h[12])
		paw.set_meta("tilt", Vector2(.10+.18*h[12]-(.30 if h[11] else 0.), 0.))
		paw.set_meta("shade", Vector2(2.5, 4.)+Vector2(6, 11)*(1.-h[12]))
		h[2].frame(dt, h[8])
		h[1].follow(paw, Vector2(50, 50), h[9], false, h[11])
	for c in crumbs:
		c[1].y += 210.*dt
		c[0] += c[1]*dt
		var floor_: float = home.y+34.+c[2]*1.5
		if c[0].y > floor_:
			c[0].y = floor_
			c[1] = Vector2(c[1].x*.4, -c[1].y*.22 if absf(c[1].y) > 26. else 0.)
	if t >= heart_at:
		heart_at = t+heart_gap
		_sound("res://audio/wipe/heart.wav", -11.)
	face.set_meta("shake", shake)
	_place()
	ground.queue_redraw()

func _place() -> void:
	var life := 1.+.018*sin(t*3.1)*breathing
	face.scale = squash*Vector2(2.-life, life)
	face.rotation = turn
	face.position = at+push+face.get_meta("shake", Vector2.ZERO)-Vector2(BIG*.5, BIG*.5)

func _ground() -> void:
	var foot := at+push+Vector2(0, BIG*.44)
	if face.visible and face.modulate.a > .1:
		ground.draw_set_transform(foot, 0., Vector2(squash.x, .26))
		for k in 4: ground.draw_circle(Vector2.ZERO, 27.-k*3., Color(0, 0, 0, .12), true, -1, true)
	if stain > .01:
		var out := PackedVector2Array()
		for k in 40:
			var a := TAU*k/40.
			var r := 38.*stain*(.72+.28*sin(a*3.+who)+.16*sin(a*7.+who*2.))
			out.append(Vector2(cos(a)*r*1.1+4., sin(a)*r*.30))
		ground.draw_set_transform(foot+Vector2(0, 1))
		if out[0].distance_to(out[20]) > 2.:
			ground.draw_colored_polygon(out, Color(.23, .0, .015, .88))
			for k in 3: ground.draw_circle(Vector2(-9+8*k, -2.-k)*stain, 1.2, Color(1, .8, .78, .22), true, -1, true)
	ground.draw_set_transform(Vector2.ZERO)
	for c in crumbs: ground.draw_rect(Rect2(c[0]-Vector2.ONE*c[2]*.5, Vector2.ONE*c[2]), c[3])

# ---------- faces, words, sounds ----------

func _look(kind: String) -> void:
	face.texture = picture(m.A, m.FRIENDS[who]["c"], who, kind, cracks)

## The friend's own little drawing, four times as fine, so that something can happen to it. "killed" is also what stays on the table.
static func picture(A, body: Color, i: int, kind: String, broken := 0) -> ImageTexture:
	if kind == "killed": body = body.lerp(Color("8f878e"), .72)
	var im: Image = A.face_icon(body, false, i, false, false, Vector2i(-1, 0) if kind == "side" else Vector2i.ZERO, 0, kind == "scared").get_image()
	im.convert(Image.FORMAT_RGBA8)
	if kind in ["shut", "killed"]:
		for y in range(3, 7):
			for x in range(2, 10):
				if im.get_pixel(x, y).is_equal_approx(EYE): im.set_pixel(x, y, body if i != 2 else body.lightened(.25))
		if kind == "shut":
			for x in ([3, 4, 7, 8] if i != 2 else [3, 7]): im.set_pixel(x, 5 if i == 2 else 6, EYE)
	im.resize(48, 48, Image.INTERPOLATE_NEAREST)
	if kind == "killed":
		# Eyes that nobody closed: half open, dull, and not looking the same way. The mouth is where the last word was.
		for e in [[12, 21, 0], [28, 20, 1]]:
			for x in 8:
				for y in 6:
					var edge: bool = (x in [0, 7]) and (y in [0, 5])
					if edge: continue
					im.set_pixel(e[0]+x, e[1]+y, body.darkened(.22) if y < 3 else (Color("d9d2d2") if y < 5 else body.darkened(.3)))
			for x in 3: im.set_pixel(e[0]+2+x+e[2], e[1]+3+(x%2), Color("4a3f4c"))
		for x in range(20, 28):
			for y in range(31, 38):
				if absf(x-23.5) < 3.6-absf(y-34.)*.45: im.set_pixel(x, y, Color("26131c"))
	noise.seed = 40+i
	noise.frequency = .22
	var lines := [[Vector2(37, 6), Vector2(20, 27)], [Vector2(25, 21), Vector2(11, 42)], [Vector2(29, 17), Vector2(44, 32)]]
	for k in broken:
		var a: Vector2 = lines[k][0]
		var b: Vector2 = lines[k][1]
		if i%2: 
			a.x = 47-a.x
			b.x = 47-b.x
		var side := (b-a).normalized().orthogonal()
		for n in 60:
			var u := n/59.
			var p := a.lerp(b, u)+side*noise.get_noise_1d(u*26.+k*50.)*7.
			_dot(im, p, INK)
			if u < .55: _dot(im, p+side, INK)
			_dot(im, p-side*1.2, body.lightened(.30), .5)
			if n%13 == 7:
				for q in 4: _dot(im, p+side*(q+1.)*(1 if n%2 else -1)+(b-a).normalized()*q, INK)
	if kind == "killed" and broken > 0:
		for q in 9: _dot(im, Vector2(27, 36)+Vector2(roundf(sin(q*.7)), q), Color("5c0404"))
		for q in 5: _dot(im, Vector2(28, 36)+Vector2(0, q), Color("5c0404"))
	return ImageTexture.create_from_image(im)

static func _dot(im: Image, p: Vector2, c: Color, w := 1.) -> void:
	var x := int(p.x)
	var y := int(p.y)
	if x < 0 or y < 0 or x > 47 or y > 47 or im.get_pixel(x, y).a < .5: return
	im.set_pixel(x, y, im.get_pixel(x, y).lerp(c, w))

func _they(line: String) -> void: m.friend_lbl.text = "%s: \"%s\"" % [m.FRIENDS[who]["n"], line] if line != "" else ""

func _quiet() -> void:
	m.bubble_lbl.text = ""
	m.friend_lbl.text = ""

## The only thing Pip says.
func _pip(line: String) -> void:
	var keep: String = m.friend_lbl.text
	m.say(line, "normal")
	m.friend_lbl.text = keep

func _w(s: float) -> void: await get_tree().create_timer(s).timeout

func _sound(path: String, db := -8., pitch := 1.) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	p.volume_db = linear_to_db(maxf(.001, m.sfx.sfx_vol))+db
	p.pitch_scale = pitch
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

## The door that was never there (props.gd keeps it afterwards).
func _door() -> Array:
	var gap := ColorRect.new()
	gap.color = Color("0b0709")
	gap.size = Vector2(24, 40)
	gap.position = Vector2(14, 214)
	var d := TextureRect.new()
	d.texture = m.props.door_tex()
	d.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	d.size = gap.size
	d.position = gap.position
	for n in [gap, d]:
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n.modulate.a = 0.
		add_child(n)
		move_child(n, 1)
		n.create_tween().tween_property(n, "modulate:a", 1., .6)
	move_child(d, 2)
	d.create_tween().tween_property(d, "scale:x", .18, 1.4).set_trans(Tween.TRANS_SINE)
	return [d, gap]
