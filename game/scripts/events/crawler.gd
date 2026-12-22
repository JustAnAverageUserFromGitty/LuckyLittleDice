extends Node2D
## Pip with a body, hung under the face (pip_face.gd). It moves like an insect: four long limbs held wide, stepping in
## diagonal pairs, quick to swing and slow to push, in short runs with dead stops. The limbs carry the body, never the reverse.
## Positions are in the desktop's units; `view` turns them into the screen's. Nothing slides: a hand or foot that is
## down stays where it is, and the body is pulled past it. Script it with reach() and lean(), or give it a `goal`.
signal landed(side: int, at: Vector2, hard: float)     # 0, 1: a palm came down. 2, 3: a foot
const OUT := Color("5a3a5e")
const DARK := Color("c7678c")
const MID := Color("f7a8c4")
const LIGHT := Color("ffc6da")
const UPPER := 27.0
const FORE := 27.0
const THIGH := 19.0
const SHIN := 20.0
const STRIDE := 26.0
var view := Transform2D.IDENTITY
var face                                   # its at / r / tilt are set here
var fingers: Node2D                        # drawn above the windows: whatever is hooked over an edge
var at := Vector2.ZERO
var vel := Vector2.ZERO
var want := Vector2.ZERO                   # where the arms are trying to bring the head
var grip := 46.0                           # how hard they try
var size := 1.0
var arms := 0.0                            # 0 they aren't there, 1 they are
var strain := 0.0                          # trembling
var tilt := 0.0
var goal = null                            # Vector2: crawl there
var pace := 78.0
var heading := Vector2.RIGHT
var t := 0.0
var hands := [_limb(), _limb()]
var feet := [_limb(), _limb()]
var spine := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var _last := 0
var loose := false                         # nothing under the feet: they dangle
var _run := 0.5
var _stop := 0.0
var _cock := 0.0
var _rng := RandomNumberGenerator.new()
var _tilt_v := 0.0

static func _limb() -> Dictionary:
	return {"at": Vector2.ZERO, "from": Vector2.ZERO, "to": Vector2.ZERO, "u": 1.0, "secs": 0.3, "down": false, "over": false,
		"curl": 0.35, "curl_to": 0.35, "spread": 0.5, "spread_to": 0.5, "dir": Vector2.UP, "dir_to": Vector2.UP, "press": 0.0, "hang": true, "bend": 0.0, "wait": 0.0}

func _init() -> void:
	_rng.seed = 41
	fingers = Node2D.new()
	fingers.draw.connect(_draw_over)

func place(p: Vector2) -> void:
	at = p
	want = p
	vel = Vector2.ZERO
	for i in 3:
		spine[i] = p + Vector2(0, 9 + 10 * i) * size
	for s in 2:
		for l in [hands[s], feet[s]]:
			l.at = p + Vector2(-8 + 16 * s, 10)
			l.hang = true
			l.down = false
			l.u = 1.0

## From the tail to the head, and the creature's own right hand side. One body has one set of sides, whichever way it faces.
func axis() -> Vector2:
	var a: Vector2 = at - spine[1]
	return a.normalized() if a.length() > 0.5 else Vector2.UP

func across() -> Vector2:
	return -axis().orthogonal()

func shoulder(s: int) -> Vector2:
	return at.lerp(spine[0], 0.75) + across() * (-8.5 + 17.0 * s) * size

func hip(s: int) -> Vector2:
	var a: Vector2 = (spine[1] - spine[2]).normalized()
	return spine[2] - a.orthogonal() * (-7.0 + 14.0 * s) * size

## Put a hand somewhere. `over`: the fingers go over an edge and stay in front of it. `dir`: where the fingers point.
func reach(s: int, to: Vector2, secs := 0.34, over := false, dir := Vector2.ZERO, curl := -1.0, spread := -1.0) -> void:
	var h: Dictionary = hands[s]
	h.from = h.at
	h.to = to
	h.u = 0.0
	h.secs = secs
	h.down = true
	h.hang = false
	h.over = over
	h.dir_to = dir if dir != Vector2.ZERO else (to - shoulder(s)).normalized()
	h.curl_to = curl if curl >= 0.0 else (0.85 if over else 0.08)
	h.spread_to = spread if spread >= 0.0 else (0.45 if over else 0.9)

func let_go(s: int) -> void:
	hands[s].hang = true
	hands[s].down = false
	hands[s].over = false
	hands[s].curl_to = 0.4
	hands[s].spread_to = 0.4

func lean(to: Vector2, pull := -1.0) -> void:
	want = to
	if pull > 0.0:
		grip = pull

func arrived() -> bool:
	return goal == null or at.distance_to(goal) < 5.0

func step(dt: float, talk := 0.0) -> void:
	var left := minf(dt, 0.1)
	while left > 0.0001:
		var h := minf(left, 1.0 / 60.0)
		left -= h
		_tick(h)
	face.at = view * at + Vector2(sin(t * 61.0), sin(t * 73.0)) * 0.7 * strain
	face.tilt = tilt
	face.step(dt, talk)
	queue_redraw()
	fingers.queue_redraw()

func _tick(dt: float) -> void:
	t += dt
	if goal != null:
		_crawl(dt)
	else:
		# Holding on: the arms pull the head, weight hangs on them. It overshoots a little and settles.
		var pulling := 0.0
		for h in hands:
			if h.down and h.u >= 1.0:
				pulling += 0.5
		var k := grip * (0.35 + 0.65 * pulling)
		vel += ((want - at) * k - vel * (2.0 * sqrt(k) * 0.72)) * dt
		at += vel * dt
	# An arm is only so long. A hand that is down holds the body back.
	if arms > 0.9:
		for s in 2:
			if hands[s].down and hands[s].u >= 1.0:
				var d: Vector2 = wrist(s) - shoulder(s)
				var past := d.length() - (UPPER + FORE) * size * 0.97
				if past > 0.0:
					at += d.normalized() * past
					spine[0] += d.normalized() * past
	_legs()
	for s in 2:
		_move(hands[s], s, dt, true)
		_move(feet[s], s, dt, false)
	# The rest of the body: stiff enough to be one piece, each part a little later than the one before.
	var ahead := at
	var along := -heading if goal != null else Vector2.ZERO
	for i in 3:
		var gap := (8.5 + 1.0 * i) * size
		if goal == null:
			spine[i] += Vector2(0, 46.0) * dt
		var d: Vector2 = spine[i] - ahead
		var dir := d.normalized() if d.length() > 0.1 else Vector2.DOWN
		if along != Vector2.ZERO:
			dir = _turn(dir, along, 1.0 - exp(-dt * (15.0 - 3.0 * i)))
			spine[i] = ahead + dir * gap
		elif d.length() > gap or d.length() < gap * 0.8:
			spine[i] = ahead + dir * gap * clampf(d.length() / gap, 0.8, 1.0)
		if goal != null or i > 0:
			along = dir
		ahead = spine[i]
	# The head is quick: it snaps to a new angle and stays there.
	var lean_to := (_cock + clampf(heading.x * 0.10, -0.1, 0.1)) if goal != null else clampf(vel.x * 0.0035, -0.3, 0.3) + clampf((at.x - spine[2].x) * 0.006, -0.22, 0.22)
	var stiff := 320.0 if goal != null else 60.0
	_tilt_v += ((lean_to - tilt) * stiff - _tilt_v * 1.15 * sqrt(stiff)) * dt
	tilt += _tilt_v * dt

static func _turn(from: Vector2, to: Vector2, much: float) -> Vector2:
	return from.rotated(from.angle_to(to) * much)

func _move(l: Dictionary, s: int, dt: float, hand: bool) -> void:
	l.press = maxf(0.0, l.press - dt * 3.0)
	if l.hang:
		# Nothing to hold: it dangles, late.
		var rest: Vector2 = (shoulder(s) + across() * (-15 + 30 * s) * size + Vector2(0, 24) * size) if hand else (hip(s) + Vector2(-7 + 14 * s, 25) * size)
		l.at = l.at.lerp(rest, 1.0 - exp(-dt * 7.0))
		l.dir_to = Vector2(-0.2 + 0.4 * s, 1.0).normalized()
	elif l.wait > 0.0:
		l.wait -= dt
	elif l.u < 1.0:
		l.u = minf(1.0, l.u + dt / l.secs)
		var e: float = l.u * l.u * (3.0 - 2.0 * l.u)
		# It is lifted outwards, away from the body, so nothing crosses underneath.
		var out: Vector2 = across() * (-1.0 if s == 0 else 1.0)
		l.at = l.from.lerp(l.to, e) + out * sin(PI * l.u) * minf(7.0, 0.22 * l.from.distance_to(l.to)) * size
		if hand and arms > 0.9 and l.u < 1.0:
			var a := shoulder(s)
			l.at = a + (l.at - a).limit_length((UPPER + FORE + 6.0) * size)
		if l.u >= 1.0:
			l.press = 1.0
			landed.emit(s if hand else s + 2, l.to, clampf(l.from.distance_to(l.to) / 40.0, 0.2, 1.0) * (1.0 if hand else 0.4))
	var quick := 1.0 - exp(-dt * 16.0)
	# Fingers open on the way and close when they get there.
	var open := sin(PI * l.u) if l.u < 1.0 else 0.0
	l.curl = lerpf(l.curl, l.curl_to * (1.0 - 0.8 * open), quick)
	l.spread = lerpf(l.spread, maxf(l.spread_to, 0.8 * open), quick)
	l.dir = _turn(l.dir, l.dir_to, quick).normalized()
	# Elbows and knees stand out to the side and up towards the head.
	var from: Vector2 = shoulder(s) if hand else hip(s)
	var to: Vector2 = wrist(s) if hand else l.at
	var pref := across() * (-1.0 if s == 0 else 1.0) + axis() * 0.55
	var side: float = (to - from).normalized().orthogonal().dot(pref)
	l.bend = move_toward(l.bend, clampf(side * 4.0, -1.0, 1.0), dt * 9.0)

## Where each limb stands when the body is at rest: wide, hands ahead, feet behind.
func _home(s: int, hand: bool) -> Vector2:
	var fwd := heading if goal != null else axis()
	var out := -fwd.orthogonal() * (-1.0 if s == 0 else 1.0)
	if hand:
		return at + (fwd * 13.0 + out * 29.0) * size
	return hip(s) + (out * 22.0 - fwd * 5.0) * size

func _plant(l: Dictionary, to: Vector2, secs: float, later := 0.0) -> void:
	l.from = l.at
	l.to = to
	l.u = 0.0
	l.secs = secs
	l.wait = later
	l.down = true
	l.hang = false

## Left hand with right foot, right hand with left foot. A pair goes when the body has left it behind and the other pair is down.
func _crawl(dt: float) -> void:
	var to: Vector2 = goal - at
	var far := to.length()
	if far > 1.0:
		heading = heading.rotated(clampf(heading.angle_to(to), -9.0 * dt, 9.0 * dt)).normalized()
	# Runs and dead stops. At a stop only the head moves.
	if _stop > 0.0:
		_stop -= dt
	else:
		_run -= dt
		if _run <= 0.0 and far > 30.0:
			_run = _rng.randf_range(0.34, 0.72)
			_stop = _rng.randf_range(0.10, 0.30)
			_cock = _rng.randf_range(0.14, 0.30) * (-1.0 if _cock > 0.0 else 1.0)
	var fast := minf(pace * 1.6, 12.0 + far * 9.0) * clampf(heading.dot(to.normalized()) * 1.6 - 0.6, 0.0, 1.0)
	if _stop > 0.0:
		fast = 0.0
	vel = vel.lerp(heading * fast, 1.0 - exp(-dt * (30.0 if _stop > 0.0 else 14.0)))
	# The body sits in the middle of whatever is holding it.
	var side := -heading.orthogonal()
	var middle := 0.0
	var held := 0
	for s in 2:
		for l in [hands[s], feet[s]]:
			if l.down and l.u >= 1.0:
				middle += (l.at - at).dot(side)
				held += 1
	if held > 0:
		vel += side * clampf(middle / held, -10.0, 10.0) * 22.0 * dt
	at += vel * dt
	want = at
	var swing := clampf(12.0 / pace, 0.085, 0.16)
	var lag := [0.0, 0.0]
	var busy := [false, false]
	for g in 2:
		for l in [[hands[g], _home(g, true)], [feet[1 - g], _home(1 - g, false)]]:
			busy[g] = busy[g] or (not l[0].hang and l[0].u < 1.0)
			lag[g] = maxf(lag[g], 999.0 if l[0].hang or not l[0].down else l[0].at.distance_to(l[1]))
	var first := 0 if lag[0] > lag[1] + 1.0 else (1 if lag[1] > lag[0] + 1.0 else 1 - _last)
	for g in [first, 1 - first]:
		var due: bool = lag[g] > STRIDE * size * (0.5 if fast > 5.0 else 0.35)
		var stretched: bool = wrist(g).distance_to(shoulder(g)) > (UPPER + FORE) * size * 0.93
		if busy[g] or not (stretched or (due and not busy[1 - g])):
			continue
		var lead: Vector2 = (vel * (swing + 0.5 * STRIDE * size / maxf(fast, 40.0))).limit_length(STRIDE * 0.72 * size)
		var h: Dictionary = hands[g]
		_plant(h, _home(g, true) + lead, swing)
		h.over = false
		h.dir_to = heading.rotated(0.42 * (-1.0 if g == 0 else 1.0))
		h.curl_to = 0.10
		h.spread_to = 1.0
		_plant(feet[1 - g], _home(1 - g, false) + lead, swing, 0.03)
		busy[g] = true
		_last = g

## When it isn't going anywhere the feet still find their own places, one at a time.
func _legs() -> void:
	if loose:
		for f in feet:
			f.hang = true
			f.down = false
		return
	if goal != null or feet[0].u < 1.0 or feet[1].u < 1.0:
		return
	var off := [0.0, 0.0]
	for s in 2:
		off[s] = 999.0 if feet[s].hang else feet[s].at.distance_to(_home(s, false))
	var worst := 0 if off[0] > off[1] else 1
	if off[worst] > 9.0 * size:
		_plant(feet[worst], _home(worst, false), 0.15)

# ---------- drawing ----------

## The middle joint. `way` runs from -1 to 1, so a joint can swing over to the other side instead of jumping there.
static func bent(a: Vector2, b: Vector2, l1: float, l2: float, way: float) -> Vector2:
	var m := joint(a, b, l1, l2, 1.0)
	var along := (b - a).normalized()
	var on := a + along * (m - a).dot(along)
	return on + (m - on) * way

static func joint(a: Vector2, b: Vector2, l1: float, l2: float, way: float) -> Vector2:
	var d := clampf(a.distance_to(b), absf(l1 - l2) + 0.1, l1 + l2 - 0.1)
	var along := (b - a).normalized()
	var x := (d * d + l1 * l1 - l2 * l2) / (2.0 * d)
	return a + along * x + along.orthogonal() * way * sqrt(maxf(0.0, l1 * l1 - x * x))

## A limb: round at every joint, with straight tapering sides between them. (It used to be a row of circles 1.5 pixels
## apart: the same shape, but thousands of them, and that alone took most of the frame.)
func _tube(on: Node2D, pts: Array, wide: Array, grow: float, col: Color, shift := Vector2.ZERO) -> void:
	var z := view.get_scale().x
	var ends := PackedVector2Array()
	var radii := PackedFloat32Array()
	for i in pts.size():
		ends.append(view * (pts[i] as Vector2) + shift * z)
		radii.append(maxf(0.5, float(wide[i]) * z * size + grow))
		on.draw_circle(ends[i], radii[i], col)
	for i in ends.size() - 1:
		var along := ends[i + 1] - ends[i]
		var far := along.length()
		var less := radii[i] - radii[i + 1]
		if far <= absf(less) + 0.01:
			continue                                   # one circle hides the other
		along /= far
		var lean_ := along * (less / far)              # the sides touch both circles
		var up := along.orthogonal() * sqrt(1.0 - less * less / (far * far))
		on.draw_primitive(PackedVector2Array([ends[i] + (lean_ + up) * radii[i], ends[i + 1] + (lean_ + up) * radii[i + 1],
			ends[i + 1] + (lean_ - up) * radii[i + 1], ends[i] + (lean_ - up) * radii[i]]), PackedColorArray([col, col, col, col]), PackedVector2Array())

func _flesh(on: Node2D, pts: Array, wide: Array) -> void:
	_tube(on, pts, wide, 1.2, OUT)
	_tube(on, pts, wide, 0.0, DARK)
	_tube(on, pts, wide.map(func(w): return w * 0.78), 0.0, MID, Vector2(-0.45, -0.5) * size)
	_tube(on, pts, wide.map(func(w): return w * 0.36), 0.0, LIGHT, Vector2(-0.95, -1.05) * size)

func _draw() -> void:
	if arms <= 0.01:
		return
	for s in 2:
		var h := hip(s)
		var f: Vector2 = h + (feet[s].at - h).limit_length((THIGH + SHIN) * 0.98 * size * arms)
		var knee := bent(h, f, THIGH * size * arms, SHIN * size * arms, feet[s].bend)
		_flesh(self, [h, h.lerp(knee, 0.5), knee, f], [3.4, 3.0, 2.2, 1.7])
		var toe: Vector2 = (f - knee).normalized() if not feet[s].hang else Vector2(-0.3 + 0.6 * s, 1.0).normalized()
		for k in 3:
			_flesh(self, [f, f + toe.rotated((k - 1) * 0.45) * (5.4 - 0.7 * absf(k - 1)) * size * arms], [1.7, 1.1])
	_flesh(self, [at.lerp(spine[0], 0.6), spine[0], spine[1], spine[2]], [6.4, 8.2, 5.8, 7.0].map(func(w): return w * arms))
	for s in 2:
		_arm(s)
		_hand(self, s, not hands[s].over)

func wrist(s: int) -> Vector2:
	var h: Dictionary = hands[s]
	return h.at - h.dir * 7.0 * size

func _arm(s: int) -> void:
	var a := shoulder(s)
	var w := a + (wrist(s) - a).limit_length((UPPER + FORE) * size * arms)
	var e := bent(a, w, UPPER * size * arms, FORE * size * arms, hands[s].bend)
	_flesh(self, [a, a.lerp(e, 0.5), e, e.lerp(w, 0.35), w], [3.4, 2.9, 2.2, 2.6, 1.7])

## Palm and five fingers, three bones each. Over an edge, only what comes over it is drawn on the top layer.
func _hand(on: Node2D, s: int, all: bool) -> void:
	var h: Dictionary = hands[s]
	var d: Vector2 = h.dir
	var across := d.orthogonal() * (1.0 if s == 0 else -1.0)      # towards the thumb
	var palm: Vector2 = h.at
	var flat: float = 1.0 + 0.10 * h.press
	if on == self:
		_flesh(on, [wrist(s), palm - d * 2.0 * size, palm + d * 1.2 * size], [2.0, 3.9 * flat, 4.1 * flat])
		_finger(on, palm - d * 1.5 * size + across * 3.4 * size, (d * 0.55 + across).normalized(), [3.6, 2.9], h.curl * 0.7, across * -1.0, 1.65)
	if all or on == fingers:
		for k in 4:
			var out := 1.5 - k
			var root := palm + d * (3.4 - 0.35 * absf(out)) * size + across * out * 2.15 * size
			var way := d.rotated(across.angle_to(d) * 0.0 + (-out if s == 0 else out) * -0.26 * h.spread)
			var long: float = [4.1, 4.7, 4.4, 3.5][k]
			var lag: float = clampf(h.curl + 0.05 * sin(t * 2.3 + k * 1.7) + 0.06 * strain * sin(t * 37.0 + k), 0.0, 1.0)
			_finger(on, root, way, [long, long * 0.72, long * 0.55], lag, -across * signf(out) * 0.0, 1.45)

## Bending towards the glass looks like getting shorter, with the knuckle standing out.
func _finger(on: Node2D, root: Vector2, way: Vector2, bones: Array, curl: float, turn: Vector2, wide: float) -> void:
	var pts := [root]
	var p := root
	for i in bones.size():
		var bend := curl * (0.35 + 0.45 * i)
		p += (way * cos(bend * 1.25) + turn * sin(bend) * 0.8) * bones[i] * size
		pts.append(p)
	var w := []
	for i in pts.size():
		w.append(wide * (1.0 - 0.10 * i) + (0.28 * curl if i == 1 else 0.0))
	_flesh(on, pts, w)
	var z := view.get_scale().x
	on.draw_circle(view * p + Vector2(-0.3, -0.3) * z, maxf(0.5, 0.62 * z * size), Color("ffe3ee"))      # nail

func _draw_over() -> void:
	if arms <= 0.01:
		return
	for s in 2:
		if hands[s].over:
			_hand(fingers, s, true)
