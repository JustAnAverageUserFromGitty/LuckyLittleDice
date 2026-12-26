extends RefCounted
## Moves one of the father's arms (rooms/hands.gd) like a limb rather than a prop. aim() gives a
## target; step() follows it with a damped spring, lets the wrist trail the arm, and closes the
## fingers one after another, the thumb first and last. The wrist is on a spring too: it arrives late and settles.
## Every joint of a finger follows by itself, the middle one first. Fingers lag when the hand moves, and a hand that holds
## something shifts its grip now and then. shape() asks for exact curls instead (a rope, a pen, a needle).
const REST := Vector3(.31, -.74, -.12)      # hanging at his side, out of view
const FINGERS := ["index", "middle", "ring", "little"]
const Touch := preload("res://scripts/rooms/touch.gd")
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
## Where each joint stops on what he holds: five fingers, three bends (rooms/touch.gd). Thumb first.
var grasp := []
var pole_want := 0.                          # how far the elbow swings to keep the sleeve out of things
var pole_turn := 0.
var _grasp := 0.
var _shut := [0., 0., 0., 0., 0.]
var _face := Vector2.ZERO                    # the thumb: how far out it stands, and how far round it faces the fingers
var _spin := Vector3.ZERO                    # how fast the wrist is turning
var _joint := []                             # every joint, where it really is
var _shape := Vector4.ZERO
var _shape_thumb := 0.
var _shape_spread := 0.
var _shape_w := 0.
var _closing := -9.                          # when he began to close his hand
var _regrip := 2.                            # when he next shifts his grip
## His shoulders hang on his body, not on his eyes. NECK goes with his head, SHOULDER with his trunk, which bends forward a
## little when he looks down. lying 1: he is on his back, or crawls, and his trunk goes where his head goes.
const NECK := Vector3(0., -.11, .08)
const SHOULDER := Vector3(.19, -.11, -.01)
var lying := 0.
var _bend := [[0., 0., 0.], [0., 0., 0.], [0., 0., 0.], [0., 0., 0.], [0., 0., 0.]]

## His trunk, seen from his eyes: x to his right, y up along his back. head: how the camera stands in the world.
static func trunk(head: Basis, lying_ := 0.) -> Basis:
	var up := head.orthonormalized().inverse()*Vector3.UP
	var tall := Vector2(up.y, up.z)
	# How far his head is bowed. On his side there is no telling, and the trunk goes with the head.
	var bow := atan2(up.z, up.y)*smoothstep(.15, .5, tall.length())
	var bent := clampf(bow*.28, -.12, .34)
	return Basis(Vector3.RIGHT, lerpf(bow-bent, 0., lying_))

static func shoulder(head: Basis, side_: float, lying_ := 0.) -> Vector3:
	return NECK+trunk(head, lying_)*(SHOULDER*Vector3(side_, 1., 1.))

## An arm that reaches lets its elbow hang: down, a little out, and behind when the hand is low.
static func hang(head: Basis, side_: float, lying_ := 0.) -> Vector3:
	return trunk(head, lying_)*Vector3(side_*.42, -1., .16)

## How far a wrist is from where it is comfortable, in radians: x laid back (+) or folded (-), y towards the little finger (+)
## or the thumb (-). palm and forearm in the same space, forearm from the wrist to the elbow.
const EASY := [-.26, .60, -.17, .38]
static func strain(palm: Basis, forearm: Vector3, side_: float) -> Vector2:
	var f := palm.inverse()*forearm.normalized()
	var z := maxf(f.z, -.2)
	var back := atan2(f.y, maxf(z, .02) if absf(f.y) < absf(f.x) else z)
	var out := atan2(f.x*side_, maxf(z, .02) if absf(f.x) < absf(f.y) else z)
	return Vector2(maxf(0., back-EASY[1])+minf(0., back-EASY[0]), maxf(0., out-EASY[3])+minf(0., out-EASY[2]))

## How far his forearm is rolled over, in radians: 0 with the thumb up, as one shakes hands. Nobody gets much past a quarter turn.
static func roll(palm: Basis, wrist: Vector3, elbow_: Vector3, from: Vector3, side_: float) -> float:
	var f := (elbow_-wrist).normalized()
	var bends := (from-elbow_).slide(f)
	if bends.length() < .02: return 0.
	return (-palm.x*side_).slide(f).angle_to(bends)

## The same grip as an arm finds it: the hand turns about the thing (`about`) by no more than `most` until the wrist is
## comfortable. free: the one axis it may go round, of a rail or a wall, or zero for any.
static func ease_(palm: Transform3D, about: Vector3, from: Vector3, pole: Vector3, side_: float, lengths: Vector2, most := .6, free := Vector3.ZERO) -> Transform3D:
	var start := palm.basis.get_rotation_quaternion()
	var arm_ := {"fore": lengths.x, "upper": lengths.y}
	for i in 5:
		var wrist := palm*Vector3(0, 0, .059)
		var s := strain(palm.basis, Touch.bow(arm_, wrist, from, pole)-wrist, side_)
		if s.length() < .02: break
		# Turned about its own x it folds, about its own y it goes sideways.
		var by := (palm.basis.x*s.x*-1.+palm.basis.y*s.y*side_)*.8
		if free != Vector3.ZERO: by = free.normalized()*by.dot(free.normalized())
		if by.length() < .005: break
		var q := (Quaternion(by.normalized(), by.length())*palm.basis.get_rotation_quaternion()).normalized()
		var all := start.angle_to(q)
		if all > most: q = start.slerp(q, most/all)
		var turn_ := Basis(q)*palm.basis.inverse()
		palm = Transform3D(Basis(q), about+turn_*(palm.origin-about))
		if all > most: break
	return palm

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
	_shape_w = 0.

## Exactly these curls, index to little finger, by w. Ask before step().
var wrist := Transform3D.IDENTITY            # where the hand really is now, seen from the camera: it comes after what it was told
func shape(curls: Vector4, thumb: float, spread: float, w: float):
	_shape = curls
	_shape_thumb = thumb
	_shape_spread = spread
	_shape_w = w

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
		var off := _turn*turn.inverse()
		if off.w < 0.: off = -off
		var sine := Vector3(off.x, off.y, off.z)
		var err := sine.normalized()*2.*atan2(sine.length(), off.w) if sine.length() > .00001 else Vector3.ZERO
		_spin += (err*225.-_spin*20.5)*h
		if _spin.length() > .0001: turn = (Quaternion(_spin.normalized(), _spin.length()*h)*turn).normalized()
	# The hand trails its own travel: it droops behind as the arm leads and catches up after.
	var drag := speed.limit_length(1.4)*(1.-_firm)
	var trail := Basis.from_euler(Vector3(-drag.y*.40+drag.z*.20, -drag.x*.28, -drag.x*.22))
	for i in 5:
		var pace: float = [15., 12.5, 10.5, 8.5, 11.][i]
		curl[i] = lerpf(curl[i], _curl[i], 1.-exp(-dt*pace))
	_open = lerpf(_open, _spread, 1.-exp(-dt*9.))
	pole_turn = lerpf(pole_turn, pole_want, 1.-exp(-dt*7.))
	if _grasp < .04: _closing = t
	for i in 5:
		# The thumb sets off first and arrives last. The fingers come close behind one another, the little finger last.
		var due: bool = t-_closing > [.045, .02, .05, .10, 0.][i]
		_shut[i] = lerpf(_shut[i], _grasp if due else minf(_grasp, _shut[i]), 1.-exp(-dt*[18., 20., 17.5, 15.5, 11.][i]))
		if grasp.is_empty(): continue
		for k in 3: _bend[i][k] = grasp[i][k] if _shut[i] < .03 else lerpf(_bend[i][k], grasp[i][k], 1.-exp(-dt*16.))
	var facing := Vector2(grasp[4][3], grasp[4][4]) if not grasp.is_empty() and grasp[4].size() > 4 else Vector2.ZERO
	_face = _face.lerp(facing*_shut[4]*(1.-_shape_w), 1.-exp(-dt*13.))
	arm.visible = _weight > .0005 or at.y > -.6
	if not arm.visible: return
	var place := at.lerp(_want, _firm)
	# Small living movement, gone when the hand bears on something.
	place += Vector3(sin(t*1.13+side), sin(t*1.61+side*2.), sin(t*.87))*.0022*(1.-_firm)
	var how := trail*Basis(turn.slerp(_turn, _firm))
	# Moved up, the fingers hang back and fold a little; moved down, they are left behind and open.
	var blown := clampf((how.inverse()*speed).y*.11, -.11, .15)*(1.-_firm)
	if t > _regrip+.75 or t < _regrip-9.: _regrip = t+2.2+3.6*absf(sin(t*12.9+side*4.1))
	var fresh := _joint.is_empty()
	if fresh: _joint = [[0., 0., 0.], [0., 0., 0.], [0., 0., 0.], [0., 0., 0.], [0., 0., 0.]]
	var loosened := []
	for i in 5:
		# One finger after the other, from the little one: a moment's slack, and back on.
		var u := t-_regrip-(.10*(3-i) if i < 4 else .16)
		loosened.append(sin(PI*clampf(u/.30, 0., 1.)))
	for i in 4:
		var c: float = curl[i]+.020*sin(t*(1.07+.23*i)+i*1.9+side)+.013*sin(t*(2.31-.31*i)+i*4.3+side*2.)+[.02, -.015, .01, .03][i]*side
		c = maxf(c+blown*(.75+.13*i), 0.)
		for part in 3:
			# Outer joints close a little after the knuckle, as tendons pull them.
			var joint: float = [1.35, 1.6, 1.][part]*lerpf(c, c*c*1.25, .25*part)
			joint = lerpf(joint, _bend[i][part]*(1.-.085*loosened[i]), _shut[i])
			joint = lerpf(joint, [1.35, 1.6, 1.][part]*_shape[i]*[.92, 1., 1.04, 1.06][i]*(1.-.025*loosened[i]), _shape_w)
			_follow(i, part, joint, dt, fresh)
			arm._turn(FINGERS[i]+str(part), -_joint[i][part], lerpf(_open, _shape_spread, _shape_w)*(i-1.5)*.12 if part == 0 else 0.)
	for part in 3:
		var joint := lerpf([.55, .75, .95][part]*(curl[4]+.018*sin(t*1.1+side)+.010*sin(t*2.6+side*3.)), _bend[4][part]*(1.-.05*loosened[4]), _shut[4])
		joint = lerpf(joint, [.55, .75, .95][part]*_shape_thumb, _shape_w)
		_follow(4, part, joint, dt, fresh)
		arm._turn("thumb"+str(part), -_joint[4][part], _face.x if part == 0 else 0., _face.y if part == 0 else 0.)
	var head: Basis = arm.get_parent().global_basis if arm.is_inside_tree() else Basis.IDENTITY
	var from := shoulder(head, side, lying)
	# Further than his arm is long: the shoulder goes after it, as it does when a body leans.
	var far := place+how.z*.059-from
	from += far.normalized()*clampf(far.length()-(arm.fore+arm.upper-.02), 0., .40)
	var pole := hang(head, side, lying)
	# On its way a hand lies in line with its forearm. Only at the thing itself does it take the shape the thing wants.
	if _firm < .98:
		var free_ := ease_(Transform3D(how, place), place+how*Vector3(0, -.05, -.05), from, pole, side, Vector2(arm.fore, arm.upper), 1.5*(1.-_firm))
		how = free_.basis
		place = free_.origin
	# The elbow is never quite still, even when the hand is.
	pole = pole.rotated((from-place-how.z*.059).normalized(), pole_turn+.030*sin(t*1.55+side)+.018*sin(t*.71+side*2.))
	wrist = Transform3D(how, place)
	arm.reach(wrist, from, pole)

## The middle joint leads, the knuckle and the tip come after it, and the little finger is behind the first one.
func _follow(i: int, part: int, to: float, dt: float, at_once: bool):
	var rate: float = [15., 24., 13.][part]*[1.1, 1., .92, .84, 1.][i]*(1.+1.4*_shape_w)
	_joint[i][part] = to if at_once else lerpf(_joint[i][part], to, 1.-exp(-dt*rate))
