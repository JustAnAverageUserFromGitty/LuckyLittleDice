extends Node3D
class_name Shark
## Body length the route and keep_clear() are built for.
const LENGTH := 210.
const SIZE := 54.        # metres across the head; the sculpt is 3.9 long
# Local +X is the nose. Only elapsed crossing time drives the animal.
# Route: it crosses above the stone figure's head, straight and unhurried,
# never turning toward the diver, who sees it from below against the last light from the
# surface. It clears the platform, the figure and the columns (checked in tests/bodycam_test.gd).
const START := Vector3(-420,-66,-496)
const STRAIGHT := 840.
const TURN := 18.
const SPEED := 10.

## Where the shark is and which way it faces after `metres` of swimming.
static func route(metres: float) -> Array:
	var arc := TURN*PI*.5
	if metres<=STRAIGHT:
		return [START+Vector3(metres,0,0), Vector3.RIGHT, 0.]
	if metres<=STRAIGHT+arc:
		var phi := (metres-STRAIGHT)/TURN
		var centre := START+Vector3(STRAIGHT,0,-TURN)
		# A heavy animal leans into the turn a little, most in the middle of it.
		return [centre+Vector3(TURN*sin(phi),0,TURN*cos(phi)), Vector3(cos(phi),0,-sin(phi)), .2*sin(phi*2.)]
	var rest := metres-STRAIGHT-arc
	var heading := Vector3(0,-.08,-1).normalized()
	return [START+Vector3(STRAIGHT+TURN,0,-TURN)+heading*rest, heading, 0.]

## Our own sculpt (tools/build_grin.py): broad scarred head, fixed grin, black eyes, heavy fins.
var body: Node3D
var skin := ShaderMaterial.new()
func dress():
	body = load("res://assets/dive/grin.glb").instantiate()
	add_child(body)
	body.scale = Vector3.ONE*SIZE
	body.position.x = LENGTH*.5-SIZE
	skin.shader = preload("res://scripts/rooms/dive/grin.gdshader")
	skin.set_shader_parameter("grain", preload("res://assets/dive/stone_diff.jpg"))
	skin.set_shader_parameter("relief", preload("res://assets/dive/stone_nor.jpg"))
	skin.set_shader_parameter("metres", SIZE)
	skin.set_shader_parameter("crust_noise", preload("res://scripts/rooms/dive/crust.gd").noise())
	for mesh in body.find_children("*","MeshInstance3D",true,false):
		mesh.material_override = skin
		mesh.extra_cull_margin = 60.

## One tail beat takes six seconds. It surges a little on every stroke and coasts between them.
const BEAT := 1.05
static func surge(seconds: float) -> float: return 2.2*sin(seconds*BEAT*2.)

func pass_at(seconds: float):
	var at: Array = route(clampf(seconds*SPEED+surge(seconds),0.,STRAIGHT))
	var nose: Vector3 = at[1]
	var side := nose.cross(Vector3.UP).normalized()
	var up := side.cross(nose)
	transform = Transform3D(Basis(nose,up,side).rotated(nose,at[2]+.05*sin(seconds*BEAT*.5)), at[0])
	skin.set_shader_parameter("clock", seconds)
	skin.set_shader_parameter("beat", 1.)
	skin.set_shader_parameter("jaw", .25+.12*sin(seconds*.4))
	visible = seconds>=0 and seconds<STRAIGHT/SPEED

func keep_clear(point: Vector3) -> Vector3:
	# A weak lateral current deflects swimmers around the flank without steering the shark.
	if not visible: return point
	var local := global_transform.affine_inverse()*point
	var half := LENGTH*.5
	var section := 1.-pow((local.x-1.)/half,2)
	if section<=0: return point
	var radius := SIZE*.52*sqrt(section)
	var offset := Vector2(local.y,local.z)
	if offset.length()>=radius: return point
	var outward := offset.normalized() if offset.length()>.001 else Vector2.DOWN
	return global_transform*Vector3(local.x,outward.x*radius,outward.y*radius)

## On the way up it comes back, head-on: out of the blue on the open side, slowly, until its face
## fills the view, looks, and sinks back the way it came. `at` is the diver.
const STARE := 40.
## Points on the fins and the swinging tail, metres from the middle: they reach much further than
## the body, so the route is checked against them too.
static func reach() -> Array:
	var mid := LENGTH*.5-SIZE
	var out := []
	for s in [-1.,1.]:
		for q in [Vector3(-.5,-.34,.66),Vector3(-1.02,-.46,.97),Vector3(-.98,-.42,.8),Vector3(-3.3,-.62,.46),Vector3(-3.4,1.02,.46),Vector3(-2.9,.3,.36)]:
			out.append(Vector3(mid+q.x*SIZE,q.y*SIZE,q.z*s*SIZE))
	out.append(Vector3(mid-1.1*SIZE,1.12*SIZE,0))
	return out

static func stare_range(s: float) -> float:
	return lerpf(260., 38., smoothstep(0.,15.,s))+lerpf(0., 220., smoothstep(22.,STARE,s))

func stare(at: Vector3, s: float):
	visible = s >= 0. and s < STARE
	if not visible: return
	var away := Vector3(-.96,-.05,-.28).normalized()
	var nose := -away
	var side := nose.cross(Vector3.UP).normalized()
	var up := side.cross(nose)
	var roll := .05*sin(s*.37)
	transform = Transform3D(Basis(nose,up,side).rotated(nose,roll).rotated(up,.06*sin(s*.5)), at+away*(stare_range(s)+LENGTH*.5)+Vector3(0,1.5*sin(s*.4)-3.,0))
	skin.set_shader_parameter("clock", s)
	# It swims in, stops beating, hangs there on its own weight, and the jaw comes down.
	skin.set_shader_parameter("beat", lerpf(1.,.16,smoothstep(8.,16.,s))+lerpf(0.,.84,smoothstep(22.,27.,s)))
	skin.set_shader_parameter("jaw", smoothstep(11.,19.,s)*(1.-smoothstep(21.,24.,s)))
