extends Control
## main.cups: three wooden cups and a coin, once per shop. Pip puts the coin under one, pushes them round, and you say where it is.
## It is an honest game: the coin really is under the cup you followed. Every win makes the next one faster.
## Late in the story Pip takes a long time to lift the cup. There is only ever a coin under it, or nothing.
const COST := 2
const PRIZE := 6
const X := [92., 200., 308.]
const Y := 172.                    # where a cup stands, in the felt's own pixels
const BIG := 1.5
const TOP := -53.                  # where the hand is, so that the fingers come down over the rim of a cup
const Arm := preload("res://scripts/paw_arm.gd")
const Pose := preload("res://scripts/paw_pose.gd")
var m
var door := Button.new()           # the little sign in the shop
var open := false
var played := false                # in this shop
var wins := 0
var board := Control.new()         # the felt. Everything on it is cut off at its edge
var cups := []                     # {at, z, tilt, up, node}
var win := 0                       # which cup has it
var coin := TextureRect.new()
var hands := []                    # {node, arm, pose, at, on (cup), grip}
var leave_btn: Button
var hint := Label.new()
var phase_ := ""
var t := 0.
var swaps := []
var swap := {}
var picked := -1
var pace := .6
var told := {}
var shiver := -1                   # late: a cup that isn't quite still
static var tex: ImageTexture

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	door = m._mk_btn("Cups %d" % COST, start)
	door.position = Vector2(554, 222)
	door.size = Vector2(70, 24)
	door.add_theme_font_size_override("font_size", 14)
	door.tooltip_text = "Three cups, one coin. Follow it. %d in, %d out. Once per shop." % [COST, PRIZE]
	add_child(door)
	board.position = Vector2(12, 100)
	board.size = Vector2(418, 254)
	board.clip_contents = true
	board.mouse_filter = MOUSE_FILTER_STOP
	board.gui_input.connect(_click)
	board.hide()
	add_child(board)
	var wood := ColorRect.new()
	wood.color = Color("c49a6c")
	wood.size = board.size
	wood.mouse_filter = MOUSE_FILTER_IGNORE
	board.add_child(wood)
	var felt := ColorRect.new()
	felt.color = Color("9fd8c0")
	felt.position = Vector2(6, 6)
	felt.size = board.size-Vector2(12, 12)
	felt.mouse_filter = MOUSE_FILTER_IGNORE
	board.add_child(felt)
	coin.texture = m.icon_tex["coin"]
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.texture_filter = TEXTURE_FILTER_NEAREST
	coin.size = Vector2(22, 22)
	coin.mouse_filter = MOUSE_FILTER_IGNORE
	board.add_child(coin)
	for i in 3:
		var c := TextureRect.new()
		c.texture = cup_tex()
		c.texture_filter = TEXTURE_FILTER_NEAREST
		c.size = c.texture.get_size()
		c.pivot_offset = Vector2(c.size.x*.5, c.size.y)
		c.scale = Vector2(BIG, BIG)
		c.mouse_filter = MOUSE_FILTER_IGNORE
		var shade := ColorRect.new()
		shade.color = Color(.1, .18, .2, .22)
		shade.size = Vector2(68, 6)
		shade.mouse_filter = MOUSE_FILTER_IGNORE
		board.add_child(shade)
		board.add_child(c)
		cups.append({"at": Vector2(X[i], Y), "tilt": 0., "up": 0., "node": c, "shade": shade, "vx": 0.})
	for k in 2:
		var h := TextureRect.new()
		var arm := Node2D.new()
		arm.set_script(Arm)
		board.add_child(arm.upper)
		board.add_child(arm)
		board.add_child(h)
		hands.append({"node": h, "arm": arm, "pose": Pose.new(), "at": Vector2(150+k*120, -30), "v": Vector2.ZERO, "to": Vector2(150+k*120, -30), "look": "rest", "tex": null})
	hint.position = Vector2(20, 218)
	hint.size = Vector2(280, 24)
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", m.INK)
	hint.mouse_filter = MOUSE_FILTER_IGNORE
	board.add_child(hint)
	leave_btn = m._mk_btn("Back", stop)
	leave_btn.position = Vector2(344, 220)
	leave_btn.size = Vector2(62, 24)
	board.add_child(leave_btn)

## A turned wooden cup, upside down. Light from the left, a painted band, the grain running round it.
static func cup_tex() -> ImageTexture:
	if tex: return tex
	var im := Image.create_empty(44, 48, false, Image.FORMAT_RGBA8)
	var ink := Color("3a2433")
	for y in 48:
		var half := 14.+y*.155+(2.5 if y > 42 else 0.)
		if y < 4: half -= [6, 3, 1.5, .5][y]
		for x in 44:
			var d := (x-21.5)/half
			if absf(d) > 1.: continue
			var c := Color("d79a62")
			c = c.lightened(.20*exp(-pow((d+.45)*3.2, 2.)))
			c = c.darkened(.32*smoothstep(.1, 1., d))
			if y in [10, 19, 20, 33, 40]: c = c.darkened(.09)
			if y > 24 and y < 31: c = Color("ef6d95").darkened(.30*smoothstep(.1, 1., d)).lightened(.18*exp(-pow((d+.45)*3.2, 2.)))
			if absf(d) > 1.-1.15/half or y == 0 or y == 47: c = ink
			if y == 42: c = c.darkened(.22)
			im.set_pixel(x, y, c)
	tex = ImageTexture.create_from_image(im)
	return tex

func late() -> bool: return m.L.phase_of(m.srun()) >= 3 or m.hz.steps >= 2

func shop_opens() -> void: played = false

func start() -> void:
	if open or played or m.phase != "shop" or m.scene(): return
	if m.pending != "":
		m.say("Stick your sticker on a friend first! Click a die.", "worried")
		return
	if m.coins < COST:
		m.say("You need %d coins to play. Hehe." % COST, "worried")
		return
	m.coins -= COST
	m.refresh()
	played = true
	open = true
	board.show()
	picked = -1
	swap = {}
	told.clear()
	win = randi() % 3
	for i in 3:
		cups[i].at = Vector2(X[i], Y)
		cups[i].up = 0.
		cups[i].tilt = 0.
	pace = maxf(.27, .60-.055*wins)
	swaps.clear()
	var before := -1
	for k in mini(12, 5+wins):
		var gap := randi() % 3
		if gap == before: gap = (gap+1+randi() % 2) % 3
		before = gap
		swaps.append([[0, 1], [1, 2], [0, 2]][gap])
	shiver = -1
	hint.text = ""
	leave_btn.hide()
	_go("show")
	m.say("Watch the coin! Keep your eyes on it. Don't blink." if wins == 0 else "Again? Faster this time!", "happy")

func _go(p: String) -> void:
	phase_ = p
	t = 0.

func stop() -> void:
	open = false
	board.hide()
	m.hush = 1.
	m.refresh()

func _hear(file: String, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://audio/%s.wav" % file)
	p.volume_db = db
	p.pitch_scale = randf_range(.94, 1.06)
	p.bus = "Fx"
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

func _once(at: float, what: String) -> bool:
	if t < at or told.has(what): return false
	told[what] = true
	return true

## The place on the table (0 left, 2 right) -> the cup that stands there now.
func cup_at(place: int) -> int:
	for i in 3:
		if absf(cups[i].at.x-X[place]) < 30.: return i
	return place

func _click(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and phase_ == "ask":
		for i in 3:
			if Rect2(cups[i].at-Vector2(36, 76), Vector2(72, 84)).has_point(e.position): pick(i)

func key(place: int) -> void:
	if phase_ == "ask": pick(cup_at(place))

func pick(i: int) -> void:
	picked = i
	hint.text = ""
	told.clear()
	_go("lift")

func _process(dt: float) -> void:
	door.visible = m.phase == "shop" and m.round_n >= 2 and not played and not open and not m.album.visible
	if not open: return
	if m.phase != "shop" or m.menus.title.visible:
		stop()
		return
	if m.menus.blocking_menu(): return
	t += dt
	var c: Dictionary = cups[win]
	match phase_:
		"show":
			# One hand tips the cup up, the other puts the coin under it.
			var a := smoothstep(.55, .95, t)*(1.-smoothstep(1.95, 2.35, t))
			c.up = 26.*a
			c.tilt = .20*a
			_hand(0, _grip(c), "dig" if t > .4 else "reach")
			var in_ := smoothstep(.9, 1.35, t)*(1.-smoothstep(1.62, 1.95, t))
			var side := 1. if win < 2 else -1.
			_hand(1, c.at+Vector2(side*lerpf(74., 15., in_), lerpf(-62., -14., in_)), "close" if t < 1.5 else "open")
			coin.visible = t < 2.6
			coin.position = (hands[1].at+Vector2(-11-side*2, -9) if t < 1.5 else c.at+Vector2(-11, -21))
			if _once(.5, "up"): _hear("table/lift", -9.)
			if _once(1.5, "coin"): m.sfx.play("coin", -8.)
			if _once(2.3, "down"): _hear("table/set", -7.)
			if t > 2.75: _go("mix")
		"mix": _mix(dt)
		"ask":
			_hand(0, Vector2(120, 26), "rest")
			_hand(1, Vector2(290, 26), "rest")
			for i in 3: cups[i].tilt = lerpf(cups[i].tilt, 0., dt*12.)
			if shiver >= 0 and fmod(t, 2.6) > 2.25: cups[shiver].tilt = .030*sin(t*46.)
			if shiver >= 0 and _once(2.25, "warm"): _hear("table/box_move", -19.)
		"lift": _lift()
		"end":
			# Put back where they stood, and only then does Pip let go.
			for i in 3:
				var q: Dictionary = cups[i]
				if q.up <= 0.: continue
				q.up = maxf(0., q.up-dt*95.)
				q.tilt = lerpf(q.tilt, 0., minf(1., dt*12.))
				var k := 1 if i == win and picked != win else 0
				_hand(k, _grip(q), "dig")
				if q.up <= 0.:
					q.tilt = 0.
					_hear("table/set", -11.)
			if t > .45: coin.hide()
			if t > .7:
				_hand(0, Vector2(120, -44), "rest")
				_hand(1, Vector2(290, -44), "rest")
			if t > 1.5: stop()
	_place(dt)

func _mix(dt: float) -> void:
	coin.hide()
	if swap.is_empty():
		if swaps.is_empty():
			for q in cups: q.at.x = X[_near(q.at.x)]
			shiver = randi() % 3 if late() and not m.flashes.calm and randf() < .5 else -1
			told.erase("warm")
			hint.text = "Where is it?   Click a cup, or 1 2 3"
			leave_btn.show()
			_go("ask")
			return
		var pair: Array = swaps.pop_front()
		var a := cup_at(pair[0])
		var b := cup_at(pair[1])
		swap = {"a": a, "b": b, "xa": X[pair[0]], "xb": X[pair[1]], "t": -.16, "front": randf() < .5, "heard": false}
	swap.t += dt
	var u := clampf(swap.t/pace, 0., 1.)
	var k := u*u*(3.-2.*u)
	if swap.t > 0. and not swap.heard:
		swap.heard = true
		_hear("table/slide%d" % (randi() % 3), -10.)
	var way := 1. if swap.front else -1.
	var far := 15.+8.*absf(swap.xb-swap.xa)/216.
	for q in [[swap.a, swap.xa, swap.xb, way], [swap.b, swap.xb, swap.xa, -way]]:
		var cup: Dictionary = cups[q[0]]
		var was: float = cup.at.x
		cup.at = Vector2(lerpf(q[1], q[2], k), Y+q[3]*far*sin(PI*k))
		# It leans back when it's pushed and forward when it's stopped.
		var v: float = (cup.at.x-was)/maxf(dt, .001)
		cup.tilt = lerpf(cup.tilt, clampf((v-cup.vx)*-.0009, -.13, .13), minf(1., dt*18.))
		cup.vx = v
	var left := 0 if cups[swap.a].at.x+(1. if swap.xa < swap.xb else -1.)*.01 < cups[swap.b].at.x else 1
	if not swap.has("hand"): swap["hand"] = left                    # a hand stays on its cup all the way across
	var ha: int = swap.hand
	_hand(ha, _grip(cups[swap.a]), "dig" if swap.t > -.06 else "reach")
	_hand(1-ha, _grip(cups[swap.b]), "dig" if swap.t > -.06 else "reach")
	if u >= 1. and swap.t > pace+.05:
		_hear("table/set", -15.)
		swap = {}

func _near(x: float) -> int:
	var best := 0
	for i in 3:
		if absf(X[i]-x) < absf(X[best]-x): best = i
	return best

func _lift() -> void:
	leave_btn.hide()
	var slow: bool = late() and not m.flashes.calm
	var at := 2.9 if slow else .7                                   # how long Pip makes you wait
	var q: Dictionary = cups[picked]
	_hand(1, Vector2(290, -20) if picked < 2 else Vector2(110, -20), "rest")
	_hand(0, _grip(q), "dig" if t > .45 else "reach")
	if slow and t < at:
		m.hush = move_toward(m.hush, 0., .03)
		if _once(.5, "stop"): m.say("...", "normal")
		if _once(1.5, "heart"): _hear("wipe/heart", -11.)
		q.tilt = .022*smoothstep(.6, 2., t)*sin(t*31.)
	var a := smoothstep(at, at+(.75 if slow else .35), t)
	q.up = 34.*a
	if a > 0.: q.tilt = .24*a
	coin.visible = picked == win and a > .05
	coin.position = cups[win].at+Vector2(-11, -21)
	if _once(at, "up"): _hear("table/lift", -8.)
	if t > at+.85 and not told.has("done"):
		told["done"] = true
		m.hush = 1.
		if picked == win:
			wins += 1
			m.coins += PRIZE
			m._pop("+%d coins" % PRIZE)
			m.sfx.play("jackpot", -8.)
			m.say("There it is! You never took your eyes off it, did you?" if not slow else "There it is. ...You looked so worried.", "happy")
			m.refresh()
		else: m.say("Empty! It was over there. Hehe." if not slow else ("Empty. ...I did feel something move." if picked == shiver else "Empty. That's all it is. It's empty."), "happy" if not slow else "normal")
	if picked != win and t > at+1.2:
		# and where it was, so you can see it was a fair game
		var b := smoothstep(at+1.4, at+1.8, t)
		_hand(1, _grip(cups[win]), "dig")
		cups[win].up = 34.*b
		cups[win].tilt = -.2*b
		coin.visible = b > .05
	if t > at+(1.8 if picked == win else 2.9): _go("end")

## to: where the fingertips should be.
## Where a hand holds this cup, however it leans.
func _grip(q: Dictionary) -> Vector2:
	var pivot: Vector2 = q.node.pivot_offset-Vector2(22, 48)
	return q.at-Vector2(0, q.up)+pivot+(Vector2(-1, TOP)-pivot).rotated(q.tilt)

func _hand(k: int, to: Vector2, look: String) -> void:
	hands[k].to = to
	hands[k].look = look

func _place(dt: float) -> void:
	for i in 3:
		var q: Dictionary = cups[i]
		q.node.position = q.at-Vector2(22, 48+q.up)
		q.node.rotation = q.tilt
		q.node.z_index = 1+int(q.at.y-Y+40.)
		q.shade.position = q.at+Vector2(-34+q.up*.2, -3)
		q.shade.color.a = .22-.10*q.up/34.
	coin.z_index = 60 if phase_ == "show" else 1
	for k in 2:
		var h: Dictionary = hands[k]
		# The hand has some weight: it follows, it doesn't jump.
		var stiff := 900. if phase_ == "mix" and swap.has("t") and swap.t > 0. else 190.
		h.v += ((h.to-h.at)*stiff-h.v*2.*sqrt(stiff)*.92)*minf(dt, .02)
		h.at += h.v*minf(dt, .02)
		if stiff > 500. and h.at.distance_to(h.to) < 9.: h.at = h.at.lerp(h.to, .85)
		var side := -1. if k == 0 else 1.
		m.morph._fit_paw(h.node, side)
		if h.tex != h.node.texture:
			h.tex = h.node.texture
			h.pose.dress(h.node, false)
		h.pose.frame(dt, h.look)
		h.node.scale = Vector2.ONE*2.2
		h.node.rotation = PI-clampf((h.at.x-(150.+k*120.))*.0022, -.35, .35)
		h.node.position = h.at-h.node.pivot_offset
		h.node.z_index = 70+k
		h.arm.z_index = 69
		h.arm.upper.z_index = 68
		h.arm.follow(h.node, Vector2(lerpf(150.+k*120., h.at.x, .4), -46), -side, false, false)
