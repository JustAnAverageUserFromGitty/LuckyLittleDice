extends RefCounted
## The father's body behind the lens. The take says where he goes and what he looks at; this gives
## that plan weight: the head turns late and settles, steps come from the metres he covers, he
## breathes, and he leans against the roll of the boat.
const STEP := .64                  # metres per footfall
const TURN := 8.5                  # neck stiffness, rad/s
const SETTLE := .74                # below 1 the head overshoots a touch before it rests
var offset := Vector3.ZERO         # added to the planned eye position
var tilt := 0.
var _ready := false
var _look := Vector2.ZERO          # yaw, pitch
var _turning := Vector2.ZERO
var _last := Vector3.ZERO
var _walked := 0.
var _speed := 0.
var _lean := 0.
var _leaning := 0.
var _jolt := 0.
var _jolting := 0.

func hit(strength: float):
	_jolting += 1.1*strength

## eye: planned eye position. focus: what he looks at. Returns the point the lens should aim at.
func step(t: float, dt: float, eye: Vector3, focus: Vector3, roll: float, effort: float) -> Vector3:
	var to := focus-eye
	var want := Vector2(atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	if not _ready:
		_ready = true
		_look = want
		_last = eye
	var moved := eye-_last
	_last = eye
	moved.y = 0.
	if dt > .0001:
		_walked += moved.length()
		_speed = lerpf(_speed, moved.length()/dt, 1.-exp(-dt*7.))
	var left := minf(dt, .5)
	while left > .00001:
		var h := minf(left, 1./120.)
		left -= h
		var gap := Vector2(wrapf(want.x-_look.x, -PI, PI), want.y-_look.y)
		_turning += (gap*TURN*TURN-_turning*2.*SETTLE*TURN)*h
		_look += _turning*h
		_leaning += ((-roll*.2-_lean)*30.-_leaning*7.)*h
		_lean += _leaning*h
		_jolting += (-_jolt*190.-_jolting*13.)*h
		_jolt += _jolting*h
	var gait := smoothstep(.12, .85, _speed)
	var foot := _walked/STEP*PI
	var side := Vector3(cos(_look.x), 0, -sin(_look.x))
	var breath := sin(t*lerpf(1.55, 2.5, effort))*lerpf(.0045, .0085, effort)
	# Lowest as each foot lands, highest as he passes over it; the weight rolls side to side.
	offset = Vector3(0, breath-.026*gait*absf(cos(foot))+.012*gait-.35*_jolt, 0)
	offset += side*(.017*gait*sin(foot)+clampf(_lean, -.035, .035))
	tilt = .011*gait*sin(foot-.4)+.35*_lean
	# Eyes are never perfectly still: a slow wander, not a shake.
	var wander := Vector2(sin(t*.61)+.6*sin(t*1.37+2.), sin(t*.79+1.)+.5*sin(t*1.71))*.0035
	var yaw := _look.x+wander.x
	var pitch := clampf(_look.y+wander.y-.55*_jolt+.006*gait*sin(foot*2.), -1.45, 1.45)
	return eye+offset+Vector3(-sin(yaw)*cos(pitch), sin(pitch), -cos(yaw)*cos(pitch))*maxf(to.length(), .2)
