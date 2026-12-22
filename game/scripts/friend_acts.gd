extends Node
## main.friend_acts: how the friends on the table move when somebody is missing. Rituals, choice of moment and words all belong to
## core/friendship.gd and core/collapse.gd; this only listens to their signals and does the acting. Nothing happens unless their previews are on.
## A gesture always starts the way it always did. What is new is the part where nobody answers.
const LONG := [3.4, 2.7, 3.3, 2.9, 4.2]        # seconds, alone
const BOTH := [1.5, 1.35, 1.7, 1.2, 1.9]       # with an answer

## One friend's gesture: [turn, down, taller, x, look at the other 0..1, smiling 0..1]. side: which way the other one sits.
static func gesture(i: int, side: float, t: float, alone: bool) -> Array:
	var long: float = LONG[i] if alone else BOTH[i]
	if t <= 0. or t >= long: return [0., 0., 0., 0., 0., 0.]
	var out := 1.-smoothstep(long-.55, long, t)
	var o := [0., 0., 0., side*.8*out*smoothstep(0., .2, t), out, 1.]
	match i:
		0:                                             # Bo bows. The answer lets him up again. Without one he looks up from down there
			var d := smoothstep(.12, .55, t)*(1.-smoothstep(.75, 1.3, t)) if not alone else smoothstep(.12, .6, t)*(1.-.45*smoothstep(1.25, 1.6, t)+.3*smoothstep(1.9, 2.2, t))*(1.-smoothstep(2.6, 3.3, t)*.99)
			o[0] = side*.34*d
			o[1] = 2.6*d-1.2*smoothstep(0., .1, t)*(1.-smoothstep(.1, .22, t))
			o[2] = -.12*d
			o[5] = 1.-smoothstep(1.2, 1.4, t) if alone else 1.
		1:                                             # Tilly hops twice. The second one used to be done together
			for k in 2:
				var h := clampf((t-.14-k*.52)/.36, 0., 1.)
				var up := 1. if k == 0 or not alone else 0.
				o[1] -= 26.*h*(1.-h)*up
				o[2] += .12*sin(h*TAU)*up
				o[2] -= .13*sin(clampf((t-k*.52)/.16, 0., 1.)*PI)       # down before up
			if alone:                                      # she gets as far as bending her knees
				var c := smoothstep(.52, .66, t)*(1.-smoothstep(1.3, 2.2, t))
				o[2] = minf(o[2], 0.)*.0-.13*c if t > .52 else o[2]
				o[1] = 1.5*c if t > .52 else o[1]
				o[5] = 1.-smoothstep(.9, 1.1, t)
			o[0] = side*.10*out*smoothstep(0., .3, t)
		2:                                             # Mags counts: one, two, three, and the other one says four
			for k in (3 if alone else 4):
				var n := sin(clampf((t-.1-k*.34)/.26, 0., 1.)*PI)
				o[1] += 2.2*n
				o[0] += (.05 if k%2 == 0 else -.05)*n
			if alone:                                      # her head is already going down for it. It stops
				var w := smoothstep(1.12, 1.24, t)*(1.-smoothstep(2.3, 2.9, t))
				o[1] += 1.1*w
				o[0] += side*.13*w
				o[4] = w
			o[5] = 0.
		3:                                             # Biscuit thumps twice and waits, with his whole head
			for k in (3 if alone else 2):
				var at: float = [.10, .42, 1.75][k]
				var h := sin(clampf((t-at)/.26, 0., 1.)*PI)
				var a: float = [1., 1., .45][k]
				o[1] += 2.8*h*a-2.*a*sin(clampf((t-at+.12)/.12, 0., 1.)*PI)
				o[2] -= .16*h*a
			o[0] = .16*sin(t*21.)*(1.-smoothstep(.7, 1., t))*smoothstep(0., .1, t)
			if alone:
				var w := smoothstep(.95, 1.15, t)*(1.-smoothstep(1.55, 1.75, t))+smoothstep(2.0, 2.2, t)*out
				o[0] += side*.26*w
				o[5] = 1.-smoothstep(1.0, 1.2, t)
		4:                                             # Nib comes up a little, turns, and pushes a pencil over
			var w := smoothstep(.1, .5, t)*out
			o[0] = side*.20*w
			o[1] = -2.4*smoothstep(.0, .35, t)*(1.-smoothstep(.6, 1., t))+1.4*smoothstep(1.4, 2.2, t)*out*(1. if alone else 0.)
			o[2] = .06*w-.05*smoothstep(1.4, 2.2, t)*out*(1. if alone else 0.)
			o[3] = side*(1.6*w+1.4*sin(clampf((t-.45)/.5, 0., 1.)*PI))
			o[5] = 0.
	return o

## Someone stops being happy halfway: the jump that went along the row and had nobody to go to.
static func cheer(t: float, whole: bool) -> Array:
	var o := [0., 0., 0., 0., 0., 1.]
	if t <= 0. or t > 1.9: return [0., 0., 0., 0., 0., 0.]
	var c := sin(clampf(t/.18, 0., 1.)*PI)
	o[2] = -.13*c
	if whole:
		var h := clampf((t-.14)/.40, 0., 1.)
		o[1] = -30.*h*(1.-h)
		o[2] += .12*sin(h*TAU)
	else:
		var d := smoothstep(.08, .2, t)*(1.-smoothstep(.75, 1.5, t))
		o[2] = -.11*d
		o[1] = 1.2*d
		o[4] = d
		o[5] = 0. if t > .3 else 1.
	return o

var m
var now := {}                     # seat: {"t", "kind", "side", "alone", "whole"}
var worn := {}                    # seats whose face I changed
var waves := 0
var idle_at := 45.
var pencil: Control
var pencil_side := -1.
var pencil_t := 9.
var hooked := false
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	process_priority = 40                    # after anim, before Pip's face
	m.friendship.ritual.connect(_ritual)
	m.friendship.motion.connect(_motion)
	m.collapse.goodbye_finished.connect(_left)
	m.collapse.imitation.connect(func(seat, attempt): m.alive.imitate(seat, attempt))

func can() -> bool: return m.menus.flashes_ok and not m.scene() and m.phase == "play"

func act(i: int, toward: int, wait: float, alone: bool) -> void:
	now[i] = {"t": -wait, "kind": "own", "side": signf(toward-i), "alone": alone, "whole": true}

func _ritual(leader: int, partner: int, missing: bool) -> void:
	act(leader, partner, .85, missing)
	if not missing: act(partner, leader, 1.5, false)

## A win goes along the row, one after the other. It stops at the first empty seat.
func _motion(seat: int, what: String) -> void:
	if what != "celebrate" or not m.collapse.enabled: return
	var gone: Array = m.collapse.losses(m)
	if gone.is_empty(): return
	if seat == _first(): waves += 1
	if waves > 2 and waves%4 != 0: return
	var whole := true
	for g in gone: whole = whole and g > seat
	now[seat] = {"t": -.16*seat, "kind": "cheer", "side": signf(gone[0]-seat), "alone": true, "whole": whole}

func _first() -> int:
	for i in 5:
		if m.friendship.available(m, i): return i
	return -1

func _left(seat: int, _mask: int) -> void:
	waves = 0
	idle_at = 14.
	for i in 5:
		if i != seat and m.friendship.available(m, i): now[i] = {"t": -1.2-.35*absf(i-seat), "kind": "look", "side": signf(seat-i), "alone": true, "whole": true}

func busy(i: int) -> bool: return now.has(i) and now[i].t > 0.

## For friendship.animate: the same three numbers its own poses use.
func pose(i: int) -> Vector3:
	var o := _of(i)
	return Vector3(o[0], o[1], o[2])

func _of(i: int) -> Array:
	var a: Dictionary = now[i]
	match a.kind:
		"own": return gesture(i, a.side, a.t, a.alone)
		"cheer": return cheer(a.t, a.whole)
	var w := smoothstep(0., .4, a.t)*(1.-smoothstep(2.6, 3.3, a.t))
	return [a.side*.13*w, .8*w, -.03*w, 0., w, 0.]

func _process(dt: float) -> void:
	if not m.friendship.enabled or not can():
		if not now.is_empty(): _stop()
		return
	if m.get_tree().paused or m.menus.dev_panel.visible: return
	for i in now.keys():
		var a: Dictionary = now[i]
		var before: float = a.t
		a.t += dt
		if a.t > 0.:
			var o := _of(i)
			if not m.friendship.available(m, i):
				now.erase(i)
				continue
			if o[4] > .4 or o[5] > .5:
				m.friend_icons[i].texture = m.anim.face(i, Vector2i(int(a.side), 0) if o[4] > .4 else Vector2i.ZERO, 1 if o[5] > .5 else 0)
				worn[i] = true
			elif worn.has(i): _give_back(i)
			if i == 4 and a.kind == "own" and before < .45 and a.t >= .45: _push(a.side, a.alone)
			if i == 3 and a.kind == "own":
				for at in ([.2, .52, 1.85] if a.alone else [.2, .52]):
					if before < at and a.t >= at: _sound("thump", -20. if at < 1. else -26.)
		if a.t > (LONG[i] if a.kind == "own" else 2.0 if a.kind == "cheer" else 3.4):
			now.erase(i)
			_give_back(i)
	_pencil(dt)
	# Between hands, when nothing is happening: Nib looks over at the seat next door. That is all.
	if m.collapse.enabled and now.is_empty() and not m.busy and m.collapse.absent(m, 3) and m.friendship.available(m, 4):
		idle_at -= dt
		if idle_at <= 0.:
			idle_at = rng.randf_range(50., 95.)
			act(4, 3, 0., true)

func _give_back(i: int) -> void:
	if not worn.has(i): return
	worn.erase(i)
	m.anim._restore_face(i)

func _stop() -> void:
	now.clear()
	for i in worn.keys(): _give_back(i)
	if pencil: pencil.hide()
	pencil_t = 9.

func _sound(id: String, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://audio/goodbye/%s.wav" % id)
	p.bus = "Fx" if AudioServer.get_bus_index("Fx") >= 0 else "Master"
	p.volume_db = db+linear_to_db(maxf(m.sfx.sfx_vol, .0001))
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

# ---------- the pencil ----------

## Drawn like the big one on the table, a third of the size. Nib leaves it halfway to the next seat, and after a while takes it back.
static func draw_pencil(on: CanvasItem, at: Vector2, turn: float, a: float) -> void:
	on.draw_set_transform(at, turn, Vector2.ONE)
	for r in [[-11, -2, 22, 5, "3d2a40"], [-10, -1, 3, 3, "f08aa8"], [-7, -1, 11, 2, "f2c14e"], [-7, 1, 11, 1, "d19a35"], [4, -1, 4, 3, "f0d2a8"], [8, 0, 2, 1, "3d2a40"]]:
		on.draw_rect(Rect2(r[0], r[1], r[2], r[3]), Color(Color(r[4]), a))
	on.draw_set_transform(Vector2.ZERO)

var left_there := false
func _push(side: float, alone: bool) -> void:
	if pencil == null:
		pencil = Control.new()
		pencil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pencil.size = Vector2(80, 20)
		m.stage.add_child(pencil)
		pencil.draw.connect(func():
			var go := smoothstep(0., .8, pencil_t)
			var back := smoothstep(7.5, 9.4, pencil_t) if left_there else 0.
			draw_pencil(pencil, Vector2(40.+pencil_side*(6.+20.*(go-back)), 10.), -.12*pencil_side+.25*sin(go*3.)*(1.-go), smoothstep(0., .15, pencil_t)*(1.-smoothstep(9.2, 9.8, pencil_t) if left_there else 1.-smoothstep(1.6, 2., pencil_t))))
	pencil.global_position = m.friend_icons[4].global_position+Vector2(-28, 22)
	pencil.show()
	pencil_side = side
	pencil_t = 0.
	left_there = alone
	_sound("felt", -24.)

func _pencil(dt: float) -> void:
	if pencil == null or not pencil.visible: return
	pencil_t += dt
	pencil.queue_redraw()
	if pencil_t > 10.: pencil.hide()
