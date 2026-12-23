extends CanvasLayer
## How Pip kills a friend: by hand, slowly, and hardly saying a word (friends.gd calls run()). Asked for by the user on 2026-12-22. Lines are Proposed.
## Nothing jumps out and nothing is torn. What is frightening is how careful the hands are.
const Arm := preload("res://scripts/paw_arm.gd")
const Pose := preload("res://scripts/paw_pose.gd")
const Body := preload("res://scripts/friend_body.gd")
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
var limp := false                  # it falls by itself: run() sets how it lies
var sag := Vector2.ONE             # flatter against the table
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
	home.x = clampf(home.x, 74, 366)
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
	come.tween_method(func(k: float):
		at = from.lerp(home, k)
		squash = Vector2.ONE*lerpf(.4, 1., k), 0., 1., .7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_bubbles()
	_quiet()
	await _w(1.0)
	match i:
		0: await _bo()
		1: await _tilly()
		2: await _mags()
		3: await _biscuit()
		4: await _nib()
	heart_at = INF
	_they("")
	pips.say("")
	_quiet()
	for h in hands: _go(h, Vector2(52, 52), 1.6, "rest")
	await _w(.55)
	for h in hands: h[0].hide()
	await _w(1.1)
	# Nobody holds it up now. It stays like that for a breath, leans, and goes over onto its side. That is where it is left (friend_body.gd).
	var gone := create_tween().set_parallel()
	gone.tween_property(dim, "color:a", 0., 1.3)
	gone.tween_method(m.sfx.mix_change, m.sfx.change_gain, 1., 2.6 if i == 4 else 1.25)
	var place: Vector2 = m.die_rects[i].get_parent().global_position+Body.REST
	var was := at
	var tilt := turn
	var small := Body.SIZE/BIG
	stain_to = Body.BLOOD[i]*.52
	if i != 4:
		breathing = 0.
		_place()
		at += push+face.pivot_offset-Vector2.ONE*BIG*.5+_middle()
		was = at
		push = Vector2.ZERO
		limp = true
		gone.tween_method(func(k: float):
			var lean := smoothstep(0., .45, k)*.10
			var fall := pow(maxf(0., (k-.38)/.62), 2.2)            # slow at first, then all of its weight
			turn = lerpf(tilt, Body.LIES[i], maxf(lean, fall))
			at = was.lerp(place, maxf(lean*.4, fall))
			squash_to = Vector2.ONE*lerpf(1., small, smoothstep(.2, 1., k))
			squash = squash_to, 0., 1., 1.25)
		await gone.finished
		_sound("res://audio/goodbye/felt.wav", -9., .72)
		# Dead weight: it gives where it lands, rocks back once, and is still.
		var rest := create_tween()
		rest.tween_method(func(k: float):
			var sway := exp(-5.*k)*sin(k*13.)
			turn = Body.LIES[i]*(1.+.07*sway)
			at = place+Vector2(0, small*2.8*(1.-exp(-9.*k)))
			var flat := .10*(1.-exp(-9.*k))+.10*exp(-7.*k)*sin(k*16.)
			sag = Vector2(1.+flat*.6, 1.-flat), 0., 1., .9)
		await rest.finished
		await _w(.5)
	else:
		await gone.finished
		Body.dust.clear()
		for c in crumbs: Body.dust.append([c[0]-m.die_rects[i].get_parent().global_position, c[2], c[3]])
	over = true

# ---------- the five ----------

## Every one of them begins as a children's game (asked for by the user on 2026-12-23), in bright light and with the music on. Pip means it, too.
## The game never stops being played. That is what is wrong with it. Lines are Proposed.

## The light goes, and the music with it: from here on it is not a game for one of the two.
var turned := Callable()           # friends.gd: what the table does then
var bright := true                 # still only a game: the table stays clean (spiral.gd)
func _turns(sec := 1.6) -> void:
	bright = false
	if turned.is_valid(): turned.call()
	var go := create_tween().set_parallel()
	go.tween_property(dim, "color:a", .46, sec)
	go.tween_method(m.sfx.mix_change, 1., .16, sec*1.4)

## Sleeping Lions: whoever lies still the longest has won.
func _bo() -> void:
	_pip("Hey Bo! Let's play Sleeping Lions!", "happy")
	await _w(2.3)
	_they("Heh. The one where you lie still? I'm good at that one.")
	await _w(2.7)
	_pip("First one to move loses! Ready? Shhhh!", "happy")
	await _w(1.9)
	_look("shut")
	squash = Vector2(1.05, .95)
	var a := _hand(1.)
	_go(a, at+Vector2(8, -30), _way(), "open")
	await _w(.8)
	for k in 3:                                                   # strokes his head, the way you would
		_go(a, at+Vector2(10, -25), _way()+.1, "guard", .3)
		await _w(.42)
		_go(a, at+Vector2(-7, -21), _way()-.12, "cover", .35)
		m.sfx.kit("paper_open", -30.0, false)
		if k == 1: _they("zzz. Heh heh.")
		await _w(.46)
	_pip("No laughing, Bo! Hehe!", "happy")
	await _w(1.7)
	_look("side")
	_they("All right, all right. Did I win ye-")
	await _w(1.35)
	var b := _hand(-1.)
	_go(b, at+Vector2(-5, 3), _way()+.35, "guard")
	await _w(.30)
	_they("")
	_turns()
	_press(b, 1.)
	_sound("res://audio/goodbye/felt.wav", -9.)
	_look("scared")
	_go(a, at+Vector2(9, -12), _way()-.3, "cover", .8)            # and the other holds him still
	_pip("Shh. No moving.")
	heart_at = t
	for k in 3:
		fear = [1., .62, .28][k]
		_sound("res://audio/killed/press.wav", -13.-3.*k, .9)
		squash_to = Vector2(1.06, .90)
		await _w([1.7, 1.2, .8][k])
		if k == 0: _pip("You're moving, Bo.")
		fear = .06
		heart_gap += .30
		await _w([.5, .9, 1.3][k])
	fear = 0.
	breathing = 0.
	heart_at = INF
	await _w(1.8)                                                 # it stays there a little longer than it has to
	_look("killed")
	turn_to = .13
	squash_to = Vector2(1.02, .96)
	_go(b, at+Vector2(-52, 6), _way()+.7, "rest", 0.)
	_go(a, at+Vector2(10, -27), _way(), "open", 0.)
	await _w(1.2)
	_go(a, at+Vector2(-6, -21), _way()-.1, "cover", .3)           # one more
	_pip("There. You win.")
	await _w(2.3)

## Pat-a-cake: two hands that clap, and she is what is between them.
func _tilly() -> void:
	_pip("Hey Tilly! Let's play Pat-a-cake!", "happy")
	await _w(2.1)
	_they("Yay! I know ALL the claps!")
	squash = Vector2(.90, 1.12)
	await _w(1.7)
	var a := _hand(1.)
	var b := _hand(-1.)
	_go(a, at+Vector2(50, 8), .10, "open")
	_go(b, at+Vector2(-50, 8), -.10, "open")
	await _w(.9)
	var claps := func(n: int, gap: float, near: float, much: float):
		for k in n:
			_go(a, at+Vector2(near, 8), -.12, "flat", .4)
			_go(b, at+Vector2(-near, 8), .12, "flat", .4)
			await _w(.13)
			_sound("res://audio/goodbye/felt.wav", -11.+much*12., 1.55-much)
			_sound("res://audio/wipe/palm.wav", -16.+much*8., 1.25-much*.5)
			squash = Vector2(.93-much*.35, 1.06+much*.2)
			await _w(.10)
			_go(a, at+Vector2(near+13., 7), .06, "open")
			_go(b, at+Vector2(-near-13., 7), -.06, "open")
			await _w(gap)
	_pip("Clap! Clap! Clap!", "happy")
	await claps.call(3, .34, 35., 0.)
	_they("Hehe! Faster!")
	await _w(1.)
	_pip("Faster? Okay!", "happy")
	await _w(.7)
	await claps.call(5, .16, 33., .12)
	_they("Ow. Hehe. That one was a bit har-")
	await _w(1.2)
	_look("scared")
	_turns(1.2)
	await claps.call(4, .08, 31., .30)
	_pip("One more.")
	await _w(1.5)
	for k in 3:
		_go(a, at+Vector2(34.-3.6*(k+1), 8), -.14, "cover", .7+.1*k)
		_go(b, at+Vector2(-34.+3.6*(k+1), 8), .14, "cover", .7+.1*k)
		_sound("res://audio/killed/press.wav", -11.+k*2, 1.-.05*k)
		squash_to = Vector2(.92-.09*k, 1.03+.03*k)
		if k == 0: _they("Pip? You didn't let g-")
		fear = .25+.35*k
		await _w([1.5, 1.2, .8][k])
		cracks = k+1
		_look("scared" if k < 2 else "killed")
		_sound("res://audio/killed/crack%d.wav" % k, -5.)
		_sound("res://audio/hands/joint%d.wav" % [3, 1, 5][k], -4., .9)
		_they("")
		fear = 0. if k == 2 else fear*.6
		stain_to = [0., .35, 1.][k]
		await _w(.5)
	breathing = 0.
	await _w(1.6)
	turn_to = -.06
	_go(a, at+Vector2(56, 12), .5, "rest", 0.)
	_go(b, at+Vector2(-56, 12), -.5, "rest", 0.)
	await _w(.9)
	_go(a, at+Vector2(19, -24), -.35, "hush", .1)                 # and tucks the bow back where it belongs
	_pip("All done. You were so good at it.")
	await _w(2.3)

## Duck, Duck, Goose, with one player. She worked it out before it was her turn.
func _mags() -> void:
	_pip("Hey Mags! Let's play Duck, Duck, Goose!", "happy")
	await _w(2.3)
	_they("With only me? Then I'm always the goose. That's just math.")
	await _w(3.0)
	var a := _hand(1.)
	a[10] = 0.
	_finger(a, at+Vector2(-6, -52))
	await _w(1.)
	for n in 5:
		var spot: Vector2 = at+[Vector2(-13, -15), Vector2(14, -12), Vector2(-15, 7), Vector2(13, 9), Vector2(0, -3)][n]
		_finger(a, spot+Vector2(0, -9))
		await _w(maxf(.18, .5-n*.08))
		_pip(["Duck!", "Duck!", "Duck.", "Duck.", "Duck."][n], "happy" if n < 2 else "normal")
		_finger(a, spot+Vector2(0, 2), .5+.1*n)
		await _w(.10)
		if n < 2: _sound("res://audio/goodbye/felt.wav", -12., 1.6)       # only a boop
		else:
			_sound("res://audio/killed/crack%d.wav" % mini(n/2, 2), -14.+n*2., 1.15-.06*n)
			_sound("res://audio/hands/joint%d.wav" % (n%7), -13.+n*1.5, 1.05-.03*n)
		squash = Vector2(1.03+.015*n, .95-.02*n)
		if n == 1: _they("Hehe. That tickles.")
		if n >= 2:
			fear = .15+.12*n
			cracks = mini(3, (n+1)/2)
			_look("scared")
		if n == 2:
			_turns()
			_they("Ow. Pip, that one broke somethi-")
		if n == 3: stain_to = .3
		if n == 4: _they("how many ducks are there")
		await _w([1.1, 1.6, 1.7, 1.2, 1.7][n])
	_finger(a, at+Vector2(0, -44))
	await _w(1.5)
	_they("s-")
	await _w(.5)
	a[0].remove_meta("tip")
	_go(a, at+Vector2(2, -6), _way(), "flat", .6)                 # the whole hand, and all of its weight
	await _w(.45)
	_they("")
	_pip("Goose.")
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
	await _w(.7)
	_pip("Your turn to chase me!", "happy")
	await _w(2.4)
	_pip("...Mags?")
	await _w(1.7)

## Peekaboo. The third time, the hands stay where they are.
func _biscuit() -> void:
	_pip("Hey Biscuit! Let's play peekaboo!", "happy")
	await _w(2.)
	_they("Woof! Woof!")
	for k in 2:
		squash = Vector2(1.12, .88)
		await _w(.35)
	await _w(.6)
	var a := _hand(1.)
	var b := _hand(-1.)
	var over_him := func(press: float):
		_go(a, at+Vector2(11, -5), _way()-.22, "cover", press)
		_go(b, at+Vector2(-10, -3), _way()+.30, "cover", press)
	var open_up := func():
		_go(a, at+Vector2(47, -8), _way()-.45, "open", 0.)
		_go(b, at+Vector2(-47, -2), _way()+.55, "open", 0.)
	open_up.call()
	await _w(.8)
	for k in 2:
		over_him.call(.25)
		_look("shut")
		await _w(.35)
		_sound("res://audio/goodbye/felt.wav", -17., 1.4)
		_they("")
		_pip(["Where's Biscuit?", "Where did he go?"][k], "happy")
		await _w([1.7, 2.5][k])
		if k == 1:
			_they("...woof?")
			await _w(1.1)
		open_up.call()
		_look("normal")
		_pip(["THERE he is!", "There he is!"][k], "happy")
		await _w(.25)
		_they(["*wag wag wag*", "Woof! *wag wag*"][k])
		for j in 3:
			turn_to = [.10, -.10][j%2]
			squash = Vector2(1.08, .92)
			await _w(.30)
		turn_to = 0.
		await _w(.8)
	# Again. He holds still for it by himself.
	_look("shut")
	_they("")
	over_him.call(.3)
	await _w(.5)
	_pip("Where's Biscuit?", "happy")
	await _w(1.9)
	_turns(2.4)
	over_him.call(1.)
	_sound("res://audio/killed/press.wav", -12., .95)
	_look("scared")
	fear = .35
	_they("...woof?")
	heart_at = t
	await _w(1.7)
	_pip("I can't see him anywhere.")
	_they("*whine*")
	for k in 3:
		fear = [.95, .55, .2][k]
		squash_to = Vector2(1.05+.02*k, .90-.03*k)
		if k < 2: _sound("res://audio/killed/press.wav", -15.-2.*k, .85)
		await _w([1.6, 1.2, 1.1][k])
		if k == 0: _they("")
		fear *= .15
		heart_gap += .35
		await _w([.4, .7, .9][k])
	fear = 0.
	breathing = 0.
	heart_at = INF
	await _w(1.8)
	_look("killed")
	turn_to = -.16
	open_up.call()
	await _w(1.2)
	_pip("...There he is.")
	await _w(2.)
	for k in 4:                                                   # and goes on petting him
		_go(a, at+Vector2([10, -8][k%2], -22), _way()+[.12, -.12][k%2], "rub", .3)
		await _w(.42+.09*k)

## Itsy Bitsy Spider. The spider is a hand, and it walks to her on its fingers.
func _nib() -> void:
	_pip("Hey Nib! Let's play Itsy Bitsy Spider!", "happy")
	await _w(2.4)
	_they("...o-okay. i like that one.")
	await _w(2.1)
	var a := _hand(1.)
	_go(a, Vector2(118, home.y-6), 1.75, "spider")
	await _w(.9)
	_look("side")
	# It sets one leg down after the other, and the whole of it sinks a little with every step.
	var from := Vector2(118, home.y-6)
	var there := home+Vector2(-37, -6)
	var steps := 11
	for k in steps:
		a[2].walk = 1.
		_go(a, from.lerp(there, (k+1.)/steps)+Vector2(0, [-5., 3.][k%2]), 1.70+[.07, -.07][k%2], "spider")
		await _w(.10)
		_sound("res://audio/foley/tap.wav", -19.+k*.5, 1.25+.12*(k%3))
		await _w([.16, .22, .13][k%3])
		if k == 4: _they("hehe. it's coming.")
	a[2].walk = .35
	await _w(.7)
	_look("normal")
	_pip("Up, up, up he goes!", "happy")
	a[2].walk = 1.
	for k in 4:
		_go(a, at+[Vector2(-28, -10), Vector2(-20, -20), Vector2(-9, -26), Vector2(0, -27)][k], 1.95+.24*k, "spider", .2)
		_sound("res://audio/foley/tap.wav", -20., 1.5)
		squash = Vector2(1.05, .94)
		if k == 1:
			_look("shut")
			_they("hehehe. it tickles.")
		await _w(.42)
	a[2].walk = .5
	await _w(1.4)
	_pip("And then it starts to rain...", "happy")
	await _w(1.2)
	_look("normal")
	var b := _hand(-1.)
	for k in 7:                                                   # drops: one fingertip after another
		var drop: Vector2 = at+Vector2([-14, 9, -4, 15, -11, 5, 0][k], -14)
		_finger(b, drop+Vector2(-3, -13))
		await _w(maxf(.10, .26-k*.03))
		_finger(b, drop, .3+.1*k)
		await _w(.09)
		_sound("res://audio/foley/tap.wav", -15.+k*1.4, 1.1-.05*k)
		squash = Vector2(1.03+.02*k, .96-.03*k)
		if k == 3:
			_look("scared")
			_turns(1.4)
			_they("pip? it's hard rain.")
		await _w(.10)
	b[0].remove_meta("tip")
	_go(b, at+Vector2(-54, -22), _way()+.6, "rest", 0.)
	a[2].walk = 0.
	await _w(1.3)
	_pip("The spider doesn't let go when it rains.")
	_go(a, at+Vector2(0, -9), 2.75, "cover", .8)                  # all its legs, round her
	fear = .5
	heart_at = t
	heart_gap = .5
	_sound("res://audio/killed/press.wav", -12., 1.1)
	squash_to = Vector2(.86, .80)
	await _w(1.7)
	_they("i don't want to play any-")
	await _w(1.3)
	a[8] = "close"
	a[10] = 1.
	squash_to = Vector2(.46, .40)
	await _w(.8)
	_they("")
	_sound("res://audio/killed/crack1.wav", -6., 1.1)
	fear = 0.
	heart_at = INF
	face.hide()
	await _w(2.)
	# It opens, and lets it fall.
	_go(a, at+Vector2(4, -30), 2.75, "open", 0.)
	for k in 26: crumbs.append([at+Vector2(randf_range(-12, 12), randf_range(-3, 9)), Vector2(randf_range(-16, 16), randf_range(-22, 4)), randf_range(1.2, 3.6), Color("cecbf6").lerp(Color("8d85b8"), randf())])
	_sound("res://audio/killed/crumbs.wav", -8.)
	await _w(1.8)
	_pip("Down came the spider.")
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
	visible = _shown()
	if not visible: return
	dt = minf(dt, .05)
	t += dt
	var shake := Vector2(sin(t*37.)+.6*sin(t*61.+1.), .7*sin(t*43.+2.))*fear*1.7*(.6+.4*sin(t*5.3))
	for n in (0 if limp else 2):
		var k := dt*.5
		squash_v += ((squash_to-squash)*320.-squash_v*20.)*k
		squash += squash_v*k
	if not limp: turn = lerpf(turn, turn_to, 1.-exp(-dt*7.))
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
	face.scale = squash*Vector2(2.-life, life)*Vector2(sag.y, sag.x)       # (sag only once it lies on its side)
	face.rotation = turn
	face.position = at+push+face.get_meta("shake", Vector2.ZERO)-Vector2(BIG*.5, BIG*.5)
	if limp: face.position = at-face.pivot_offset-_middle()          # standing, it turns on its foot. Falling, its middle goes where it goes

## Where the middle of the face is, seen from the foot it stands on
func _middle() -> Vector2: return (Vector2(0, BIG*.5-face.pivot_offset.y)*face.scale).rotated(turn)

func _ground() -> void:
	var foot := at+push+Vector2(0, BIG*.44*(squash.x if limp else 1.))
	if face.visible and face.modulate.a > .1:
		ground.draw_set_transform(foot, 0., Vector2(squash.x, .26))
		for k in 4: ground.draw_circle(Vector2.ZERO, 27.-k*3., Color(0, 0, 0, .12), true, -1, true)
	if stain > .01:
		Body.pool(ground, foot+Vector2(0, 1), stain, who)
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

const Speech := preload("res://scripts/speech.gd")
var theirs: Control                # what the friend says, right under them
var pips: Control                  # what Pip says, where Pip always speaks

func _bubbles() -> void:
	theirs = Speech.new(m.theme)
	theirs.room = Rect2(12, 90, 420, 200)
	theirs.wide = 240.
	theirs.tick = func(): m.sfx.play("blip", -22.)
	pips = Speech.new(m.theme)
	pips.fixed = m.bubble_lbl.get_parent().get_parent().get_global_rect()      # exactly over the ordinary one
	pips.mouth = Vector2(74, 40)
	for b in [theirs, pips]: add_child(b)

func _they(line: String) -> void:
	theirs.mouth = at+Vector2(0, BIG*.46)
	theirs.say(line)

func _quiet() -> void:
	m.bubble_lbl.text = ""
	m.friend_lbl.text = ""

## Pip talks: with its own voice and face, and in a bubble in front of the dark.
func _pip(line: String, look := "normal") -> void:
	m.say(line, look)
	if pips: pips.say(line)

## The pause menu is under all of this: while it is open, this waits and is not to be seen.
func _paused() -> bool: return m.menus.pause_panel.visible or m.menus.settings_panel.visible or get_tree().paused
func _shown() -> bool: return not _paused()

func _w(s: float) -> void:
	while s > 0.:
		await get_tree().process_frame
		if not _paused(): s -= get_process_delta_time()

func _exit_tree() -> void: m.sfx.mix_change(1.)       # left in the middle of it: the music is itself again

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
