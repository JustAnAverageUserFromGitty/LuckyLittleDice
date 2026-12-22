extends RefCounted
## Moves one of the father's arms (rooms/hands.gd) like a limb rather than a prop. aim() gives a
## target; step() follows it with a damped spring, lets the wrist trail the arm, and closes the
## fingers one after another, little finger last to let go.
const REST := Vector3(.31, -.74, -.12)      # hanging at his side, out of view
const FINGERS := ["index", "middle", "ring", "little"]
var arm
var side := 1.
var at := Vector3.ZERO
var speed := Vector3.ZERO
var turn := Quaternion.IDENTITY
var curl := [.22, .26, .3, .34, .25]         # index, middle, ring, little, thumb
var _want := Vector3.ZERO
var _turn := Quaternion.IDENTITY
var _curl := [.22, .26, .3, .34, .25]
var _spread := 0.
var _open := 0.
var _firm := 0.
var _weight := 0.
var _ready := false
## Where each joint stops on what he holds: five fingers, three bends (rooms/touch.gd). Little finger first to shut.
var grasp := []
var pole_want := 0.                          # how far the elbow swings to keep the sleeve out of things
var pole_turn := 0.
var _grasp := 0.
var _shut := [0., 0., 0., 0., 0.]
var _bend := [[0., 0., 0.], [0., 0., 0.], [0., 0., 0.], [0., 0., 0.], [0., 0., 0.]]

func close_on(bends: Array, w: float):
	grasp = bends
	_grasp = w

func setup(hand, which: float):
	arm = hand
	side = which
	rest()

func rest():
	_weight = 0.
	_want = Vector3(side*REST.x, REST.y, REST.z)
	_turn = Basis.from_euler(Vector3(-.9, side*.25, -side*.5)).get_rotation_quaternion()
	_curl = [.22, .28, .34, .4, .25]
	_spread = 0.
	_firm = 0.
	_grasp = 0.

## Blend a pose over whatever was asked for before, by weight w (0..1). Positions and rotations are
## in the camera's space. firm 1 holds the hand exactly there (planted on something solid).
func aim(w: float, where: Vector3, how: Basis, fingers: float, thumb: float, spread := 0., firm := 0.):
	if w <= .0005: return
	_want = _want.lerp(where, w)
	_turn = _turn.slerp(how.orthonormalized().get_rotation_quaternion(), w)
	for i in 4: _curl[i] = lerpf(_curl[i], fingers*(.86+.1*i), w)
	_curl[4] = lerpf(_curl[4], thumb, w)
	_spread = lerpf(_spread, spread, w)
	_firm = lerpf(_firm, firm, w)
	_weight = maxf(_weight, w)

func step(t: float, dt: float):
	if not _ready:
		_ready = true
		at = _want
		turn = _turn
	var left := minf(dt, .5)
	while left > .00001:
		var h := minf(left, 1./120.)
		left -= h
		speed += ((_want-at)*210.-speed*21.)*h
		at += speed*h
	# The hand trails its own travel: it droops behind as the arm leads and catches up after.
	var drag := speed.limit_length(1.4)*(1.-_firm)
	var trail := Basis.from_euler(Vector3(-drag.y*.3+drag.z*.16, -drag.x*.22, -drag.x*.16))
	turn = turn.slerp(_turn, 1.-exp(-dt*13.))
	for i in 5:
		var pace: float = [15., 12.5, 10.5, 8.5, 11.][i]
		curl[i] = lerpf(curl[i], _curl[i], 1.-exp(-dt*pace))
	_open = lerpf(_open, _spread, 1.-exp(-dt*9.))
	pole_turn = lerpf(pole_turn, pole_want, 1.-exp(-dt*7.))
	for i in 5:
		_shut[i] = lerpf(_shut[i], _grasp, 1.-exp(-dt*[13., 15.5, 18., 20.5, 12.][i]))
		if grasp.is_empty(): continue
		for k in 3: _bend[i][k] = grasp[i][k] if _shut[i] < .03 else lerpf(_bend[i][k], grasp[i][k], 1.-exp(-dt*16.))
	arm.visible = _weight > .0005 or at.y > -.6
	if not arm.visible: return
	var place := at.lerp(_want, _firm)
	# Small living movement, gone when the hand bears on something.
	place += Vector3(sin(t*1.13+side), sin(t*1.61+side*2.), sin(t*.87))*.0022*(1.-_firm)
	for i in 4:
		var c: float = curl[i]+.016*sin(t*(1.3+.27*i)+i*1.9+side)
		for part in 3:
			# Outer joints close a little after the knuckle, as tendons pull them.
			var joint: float = [1.35, 1.6, 1.][part]*lerpf(c, c*c*1.25, .25*part)
			joint = lerpf(joint, _bend[i][part], _shut[i])
			arm._turn(FINGERS[i]+str(part), -joint, _open*(i-1.5)*.12 if part == 0 else 0.)
	for part in 3:
		arm._turn("thumb"+str(part), -lerpf([.55, .75, .95][part]*(curl[4]+.012*sin(t*1.1+side)), _bend[4][part], _shut[4]), 0)
	var how := trail*Basis(turn.slerp(_turn, _firm))
	var shoulder := Vector3(.18*side, -.17, .05)
	# Further than his arm is long: the shoulder goes after it, as it does when a body leans.
	var far := place+how.z*.059-shoulder
	shoulder += far.normalized()*clampf(far.length()-(arm.fore+arm.upper-.02), 0., .34)
	var pole := Vector3(side, -.6-.25*clampf(place.y+.3, -.3, .3), .05)
	if absf(pole_turn) > .001: pole = pole.rotated((shoulder-place).normalized(), pole_turn)
	arm.reach(Transform3D(how, place), shoulder, pole)
