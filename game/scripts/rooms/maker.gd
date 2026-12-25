extends Node3D
## The father seen from outside. tools/build_maker.py makes the body; the arms are rooms/hands.gd.
## step() puts his eyes exactly at `eye` and builds the rest of him under them: feet stay where they
## were set down until he takes a step, hips ride over the standing leg, shoulders follow the head,
## and an arm swings against its own leg. `will` is what he wants to do:
##   look: Vector3   something he turns to (eyes first, then head, then shoulders)
##   turn: 0..1      how much of him has turned to it
##   aim: Vector3, hand: -1/1, raise: 0..1, grip: 0..1   one hand going to a point
##   bow: 0..1 bent forward over something. brow, tilt, lids: how he looks at it. hands may have `place` and `curls` instead: exactly where that hand is, in the room
##   hang: his arms hang the way tired arms do, elbows back and close to him (the player's own body)
##   phase: how many steps he has taken, if somebody else is counting (the player's own feet)
##   hands: {-1: {aim, raise, grip}, 1: {...}}           or both; `flat` lays a palm against a wall
const BODY := preload("res://assets/night/maker.glb")
const Hand := preload("res://scripts/rooms/hands.gd")
const STAND := 1.6
const ANKLE := .075
const TOE := .185                    # from the ankle to where the sole ends in front
const THIGH := .380
const SHIN := .386
var body: PackedScene = BODY      # or maker_blank.glb, the same man without a face
var bones: Skeleton3D
var rests := {}
var hands := [Hand.new(),Hand.new()]
var _under := [0.,0.]             # how high the floor is under each foot. will.floor(p) says so, on stairs
var feet := []                    # {at, yaw, from, to, u, from_yaw, to_yaw}
var body_yaw := 0.
var t := 0.
var last_foot := 1
var _was := Vector3.ZERO
var _speed := Vector3.ZERO
var _set := false
var _turn := Vector2.ZERO         # head's own turn away from where the eyes' owner faces
var _turning := Vector2.ZERO
var _chest := 0.
var _chesting := 0.
var _sit := Vector3.ZERO          # weight over the standing leg
var _still := 0.
var _favour := 1.
var _favour_at := 4.
var _reach := [Vector3.ZERO,Vector3.ZERO]
var _moving := [Vector3.ZERO,Vector3.ZERO]
var _how := [Quaternion.IDENTITY,Quaternion.IDENTITY]
var _curl := [.3,.3]
var _gaze := Vector2.ZERO
var _glance := Vector2.ZERO
var _glance_at := .8
var _blink := -9.
## Sideways nobody walks with crossed legs. The hips turn some way into it while the chest stays where it looks, the foot on that side steps
## out, and the other one closes up to it and never passes it (what third-person games call a strafe with turned hips).
var _short := 0.
var _hips := 0.                   # how far the hips have turned away from where he faces
const APART := .086               # half of the space between his feet: two lines, side by side
const TOES := .025                # and they point where he goes
const SPLAY := .36                # the shoes themselves are modelled turned out by 21 degrees (tests/shoe_axis.gd): taken back here, or straight feet look like \ /
static func sideways(speed: Vector3, yaw: float) -> float:      # 0 straight on or straight back, 1 to the side
	return absf((Basis(Vector3.UP,-yaw)*speed).normalized().x) if speed.length_squared()>.0001 else 0.
static func shorter(side: float) -> float: return lerpf(1.,.52,side*side)
var _ph := 0.                     # steps taken; a foot lands at every whole number
const NOT_YET := -99999          # not -1: his first step can be number -1
var _pace_n := NOT_YET
var _blink_at := 1.7
var _rng := RandomNumberGenerator.new()

func _init():
	_rng.seed = 818

func _ready() -> void:
	var model := body.instantiate()
	add_child(model)
	bones = model.find_children("*","Skeleton3D",true,false)[0]
	for i in bones.get_bone_count():
		rests[bones.get_bone_name(i)] = bones.get_bone_global_rest(i)
	for part in model.find_children("*","MeshInstance3D",true,false):
		part.extra_cull_margin = .6
		var kind: String = str(part.mesh.surface_get_material(0).resource_name) if part.mesh.surface_get_material(0) else ""
		part.material_override = _paint(kind)
	for i in 2:
		add_child(hands[i].make(-1 if i==0 else 1))
		for part in hands[i].find_children("*","MeshInstance3D",true,false) if hands[i] is Node else find_children("*","MeshInstance3D",true,false):
			for m in [part.material_override,part.get_active_material(0) if part.mesh and part.mesh.get_surface_count()>0 else null]:
				if m is ShaderMaterial and m.shader.resource_path.ends_with("wool.gdshader") and float(m.get_shader_parameter("from_top") if m.get_shader_parameter("from_top")!=null else 0.)>.5:m.set_shader_parameter("tuck",.046)
		feet.append({"at":Vector3.ZERO,"yaw":0.,"from":Vector3.ZERO,"to":Vector3.ZERO,"u":1.,"from_yaw":0.,"to_yaw":0.})

func _paint(kind: String) -> Material:
	# Skin photographed from faces, trousers from a scanned cloth (tools/build_father.py).
	if kind=="face":
		var f := ShaderMaterial.new()
		f.shader = preload("res://scripts/rooms/father_face.gdshader")
		f.set_shader_parameter("skin",preload("res://assets/night/father_skin.jpg"))
		f.set_shader_parameter("pores",preload("res://assets/people/real/skin_n.png"))
		return f
	if kind=="cloth":
		var d := StandardMaterial3D.new()
		d.albedo_texture = preload("res://assets/people/real/denim_d.jpg")
		d.albedo_color = Color(.20,.19,.19)
		d.normal_enabled = true
		d.normal_texture = preload("res://assets/people/real/denim_n.jpg")
		d.roughness = .93
		d.metallic_specular = .2
		d.uv1_scale = Vector3(4.,4.,1.)
		return d
	var shader: Shader = {"skin":preload("res://scripts/rooms/maker_skin.gdshader"),"eye":preload("res://scripts/rooms/maker_eye.gdshader"),
		"wool":preload("res://scripts/rooms/wool.gdshader"),"cloth":preload("res://scripts/rooms/wool.gdshader")}.get(kind)
	if shader:
		var m := ShaderMaterial.new()
		m.shader = shader
		if kind=="cloth": m.set_shader_parameter("tone",Color("2b2620"))
		return m
	var plain := StandardMaterial3D.new()
	plain.albedo_color = Color("1d1512") if kind=="hair" else Color("2c1a11")
	plain.roughness = .62 if kind=="hair" else .42
	if kind=="hair":
		plain.metallic_specular = .25
	return plain

## Put him somewhere else at once, feet and all. For a moment nobody sees.
func place() -> void:
	_set = false
	_speed = Vector3.ZERO
	_turn = Vector2.ZERO
	_turning = Vector2.ZERO
	_chest = 0.
	_chesting = 0.
	_pace_n = NOT_YET
	for f in feet: f.u = 1.

func _rest(label: String) -> Vector3:
	return rests[label].origin

## Turn a bone by `delta`, given in the body's own axes.
func bend(label: String, delta: Basis) -> void:
	var n := bones.find_bone(label)
	var axis: Basis = rests[label].basis.orthonormalized()
	bones.set_bone_pose_rotation(n,(bones.get_bone_rest(n).basis.orthonormalized()*axis.inverse()*delta*axis).orthonormalized().get_rotation_quaternion())

func _pose(label: String) -> Transform3D:
	return bones.get_bone_global_pose(bones.find_bone(label))

## How a bone has turned from rest, in the body's own axes.
func _spun(label: String) -> Basis:
	return (_pose(label).basis*rests[label].basis.inverse()).orthonormalized()

func _home(i: int, at: Vector3) -> Vector3:
	return at+Basis(Vector3.UP,body_yaw)*Vector3((i*2-1)*APART,0,0)

## Walking: one foot is always down. Each is off the floor for four fifths of a step and lands half a step ahead of
## his hips, and steps grow with speed (about 75 cm at an easy walk). Slower than that he only shuffles, as below.
func _stride(dt: float, ground: Vector3, pace: float, will: Dictionary) -> void:
	var length := clampf(.66*pow(maxf(pace,.05),.42),.30,1.0)*shorter(sideways(_speed,body_yaw-_hips))
	var way := (Basis(Vector3.UP,-body_yaw)*_speed).normalized()             # as his hips see it
	var rate := pace/length
	if will.has("phase"): _ph = will.phase
	else: _ph += rate*dt
	var n := floori(_ph)
	var a := _ph-n
	var i := 0 if posmod(n,2)==0 else 1
	var other: Dictionary = feet[1-i]
	if other.u<1.:                                             # its time is up: it is down
		other.u = 1.
		other.at = other.to
		other.yaw = other.to_yaw
	var f: Dictionary = feet[i]
	if a<.2: return
	if _pace_n!=n:
		_pace_n = n
		f.from = f.at
		f.from_yaw = f.yaw
		last_foot = i
	f.u = minf(.999,(a-.2)/.8)
	var ahead := (1.-a)/maxf(rate,.4)
	if f.u<.85:
		f.to = _home(i,ground)+(_speed*ahead).limit_length(1.7)
		var out := (.80 if way.x*(i*2-1)>0. else -.12*absf(way.x))*length*way.x              # the leading foot goes out, the other comes up to it
		f.to += Basis(Vector3.UP,body_yaw)*Vector3(out,0,way.z*minf(length*.42,.33))
		# Slantwise the one that comes up would end in line with the other: it always lands on its own side of it.
		var hips := Basis(Vector3.UP,body_yaw)
		var gap: float = ((hips.inverse()*(f.to-other.at)).x)*(i*2-1)
		if gap<.12 and gap>-.60: f.to += hips*Vector3((.12-gap)*(i*2-1),0,0)       # further than that and he has been put somewhere else
		f.to_yaw = body_yaw-_hips*.30-(i*2-1)*TOES
	# Thrown from the hip: slow off the floor, fastest as it passes the other, and set down.
	var k := smoothstep(0.,1.,f.u)
	f.at = f.from.lerp(f.to,k)
	f.yaw = lerp_angle(f.from_yaw,f.to_yaw,k)

func _walk(dt: float, ground: Vector3, will := {}) -> void:
	var pace := _speed.length()
	if pace>.42:
		_stride(dt,ground,pace,will)
		return
	_pace_n = NOT_YET
	if not will.has("phase"): _ph = floorf(_ph)+(.0 if last_foot==1 else 1.)*float(posmod(int(floorf(_ph)),2)==0)
	var busy := false
	for f in feet:
		busy = busy or f.u<1.
	if not busy:
		var worst := -1
		var most := 0.
		for i in 2:
			var f: Dictionary = feet[i]
			var off: float = f.at.distance_to(_home(i,ground)+_speed*.10)+absf(angle_difference(f.yaw,body_yaw))*.16+(.05 if i!=last_foot and pace>.3 else 0.)
			if off>most:
				most = off
				worst = i
		if most>lerpf(.085,.19,clampf(pace/1.6,0.,1.)):
			var f: Dictionary = feet[worst]
			f.u = 0.
			f.from = f.at
			f.from_yaw = f.yaw
			last_foot = worst
	for i in 2:
		var f: Dictionary = feet[i]
		if f.u>=1.: continue
		f.u = minf(1.,f.u+dt/lerpf(.42,.30,clampf(pace/1.8,0.,1.)))
		if f.u<.7:
			f.to = _home(i,ground)+_speed*.24
			f.to_yaw = body_yaw-(i*2-1)*TOES
		var k := smoothstep(0.,1.,f.u)
		f.at = f.from.lerp(f.to,k)
		f.yaw = lerp_angle(f.from_yaw,f.to_yaw,k)

func step(dt: float, eye: Vector3, yaw: float, pitch: float, will := {}) -> void:
	t += dt
	var ground := Vector3(eye.x,0,eye.z)
	var here: Vector3 = will.get("walks",ground)              # where he is, for how fast he goes: turning round on the spot is not walking
	if not _set:
		_set = true
		_was = here
		body_yaw = yaw
		for i in 2:
			feet[i].at = _home(i,ground)
			feet[i].yaw = yaw-(i*2-1)*TOES
	if dt>.0001:
		_speed = _speed.lerp((here-_was)/dt,1.-exp(-dt*9.))
	_was = here
	var pace := _speed.length()
	var going := smoothstep(.15,.9,pace)
	# What he has turned to, as an angle away from where he faces.
	var turned: float = will.get("turn",0.)
	var off := Vector2.ZERO
	if turned>0. and will.has("look"):
		var d: Vector3 = will.look-eye
		off = Vector2(angle_difference(yaw,atan2(-d.x,-d.z)),atan2(d.y,Vector2(d.x,d.z).length())-pitch)
	var left := minf(dt,.1)
	while left>.00001:
		var h := minf(left,1./120.)
		left -= h
		var want := Vector2(clampf(off.x,-1.05,1.05)*.80,clampf(off.y,-.6,.5)*.75)*smoothstep(.05,.45,turned)
		_turning += ((want-_turn)*72.-_turning*13.2)*h
		_turn += _turning*h
		# The shoulders are heavier: they start later and take longer.
		_chesting += ((clampf(off.x,-1.1,1.1)*.48*smoothstep(.35,1.,turned)-_chest)*30.-_chesting*8.6)*h
		_chest += _chesting*h
	# The body comes round after the head, sooner when he is on the move.
	var local := Basis(Vector3.UP,-yaw)*_speed
	var to_side := atan2(-local.x,-local.z)                                  # 0 straight on, half a turn: backwards
	if absf(to_side)>1.95: to_side -= signf(to_side)*PI                       # going back he turns them the other way
	var toward := clampf(to_side*.60,-1.,1.)*lerpf(.92,1.08,smoothstep(1.4,2.8,pace))*smoothstep(.25,.7,pace)
	toward *= 1.-float(will.get("square",0.))                                 # along a ledge: his front stays to the rail
	var own: bool = will.get("own",false)                                     # seen from his own eyes: hips and feet stay the way he looks, | | and never \ /
	if own: toward = 0.
	_hips = lerpf(_hips,toward,1.-exp(-dt*7.))
	var aim := yaw+_hips
	var lag := angle_difference(body_yaw,aim)
	if absf(lag)>lerpf(.16 if own else .42,.02 if own else .06,going):
		body_yaw = lerp_angle(body_yaw,aim,1.-exp(-dt*lerpf(6. if own else 3.6,14. if own else 8.,going)))
	_still = 0. if pace>.12 else _still+dt
	if t>_favour_at:
		_favour = -_favour
		_favour_at = t+_rng.randf_range(4.5,9.)
	# Crouching folds him at the hips and knees; the feet stay.
	var drop := maxf(0.,STAND-eye.y-.03)
	var fold := clampf(drop*1.9+float(will.get("bow",0.)),0.,1.05)
	var back := Basis(Vector3.UP,body_yaw)
	_walk(dt,ground+back*Vector3(0,0,.46*sin(fold)),will)
	transform = Transform3D(back,eye)
	var into := transform.affine_inverse()
	var bear := 0.
	for i in 2:
		bear += (i*2-1)*(.0 if feet[i].u<1. else .5)
	var lean := lerpf(_favour*.75*smoothstep(1.,3.,_still),bear*1.5,going if pace>.12 else (1. if feet[0].u<1. or feet[1].u<1. else 0.))
	_sit = _sit.lerp(Vector3(lean*.021,0,0),1.-exp(-dt*(7. if pace>.12 else 2.6)))
	var breath := sin(t*1.62)
	var ride: Vector3 = into*feet[1].at-into*feet[0].at        # how far apart the feet are, front to back
	var twist := clampf(ride.z*.17,-.14,.14)
	var head_yaw := angle_difference(body_yaw,yaw)
	# From the hips up. Each turn is shared out along the back, as a spine does it.
	var shoulder := clampf((head_yaw+_hips)*.36,-.4,.4)-_hips*.92+_chest-twist*.9
	bend("Hips",Basis.from_euler(Vector3(-fold*.42,twist,-_sit.x*1.7)))
	bend("Spine",Basis.from_euler(Vector3(-fold*.34-.012*going,(shoulder-twist)*.45,_sit.x*1.5)))
	bend("Chest",Basis.from_euler(Vector3(-fold*.24-.010+.007*breath,(shoulder-twist)*.55,_sit.x*.7)))
	var chest := _spun("Chest")
	var head := Basis.from_euler(Vector3(pitch*.92+_turn.y,head_yaw+_turn.x,-_turn.x*.07+.012*sin(t*.43)+float(will.get("tilt",0.))))
	var neck := chest.slerp(head,.45)
	bend("Neck",chest.inverse()*neck)
	bend("Head",neck.inverse()*head)
	# Everything hangs from the eyes: they are the point the mirror tracks.
	var hips := bones.find_bone("Hips")
	bones.set_bone_pose_position(hips,bones.get_bone_rest(hips).origin)
	var eyes: Vector3 = _pose("Head")*rests["Head"].affine_inverse()*Vector3.ZERO
	# A turned head carries the eyes round the neck; let the body give way rather than the eyes.
	bones.set_bone_pose_position(hips,bones.get_bone_rest(hips).origin-eyes)
	var floor_: Callable = will.get("floor",Callable())
	# Eyes at full height are two centimetres more than his legs are long. He stands on the floor; the eyes give way by that much.
	var short := 0.
	for i in 2:
		if feet[i].u>=1.: short = maxf(short,(into*feet[i].at+Vector3.UP*ANKLE).distance_to(_pose(["LeftThigh","RightThigh"][i]).origin)-(THIGH+SHIN-.005))
	_short = lerpf(_short,clampf(short,0.,.030),1.-exp(-dt*9.))
	if _short>.0005: bones.set_bone_pose_position(hips,bones.get_bone_rest(hips).origin-eyes-Vector3(0,_short,0))
	for i in 2:
		var f: Dictionary = feet[i]
		_under[i] = 0. if not floor_.is_valid() else (floor_.call(f.at) if f.u>=1. else lerpf(floor_.call(f.from),floor_.call(f.to),smoothstep(0.,1.,f.u)))
		_leg(i,into)
	for i in 2: _arm(i,dt,ride,going,will)
	_face(dt,eye,yaw,pitch,head,will,turned)

func _leg(i: int, into: Transform3D) -> void:
	var s: String = ["Left","Right"][i]
	var f: Dictionary = feet[i]
	var lift := sin(PI*f.u)*(.028+.15*clampf(f.from.distance_to(f.to),0.,.5)) if f.u<1. else 0.
	var hip := _pose(s+"Thigh").origin
	var ground: Vector3 = into*(f.at+Vector3(0,_under[i],0))
	var foot := Basis(Vector3.UP,angle_difference(body_yaw,f.yaw))
	# The heel peels off before the toe, and lands before it.
	var tip := 0.
	if f.u<1.: tip = -.55*sin(PI*minf(1.,f.u*1.5))*clampf(f.from.distance_to(f.to)/.4,0.,1.)+.20*smoothstep(.6,.9,f.u)*(1.-smoothstep(.93,1.,f.u))
	var ankle := ground+Vector3.UP*(ANKLE+lift)
	var over := ankle.distance_to(hip)-(THIGH+SHIN-.004)
	if over>0.:
		# Out of reach with a flat foot: he is up on the ball of it.
		var rise := minf(.11,over*1.25)
		tip -= rise*4.2
		ankle += Vector3.UP*rise+foot*Vector3(0,0,-rise*.35)
	# The foot rolls over its ball: the ankle rises as far as the toe would otherwise go through the floor.
	if tip<0.: ankle += Vector3.UP*maxf(0.,TOE*sin(-tip)-(ankle.y-ground.y-ANKLE))
	var parent := _spun("Hips")
	var line := ankle-hip
	var far := clampf(line.length(),.2,THIGH+SHIN-.002)
	line = line.normalized()
	var along := (far*far+THIGH*THIGH-SHIN*SHIN)/(2.*far)
	var fore := (foot*Vector3(0,0,-1)).slide(line).normalized()
	var knee := hip+line*along+fore*sqrt(maxf(0.,THIGH*THIGH-along*along))
	var a := (_rest(s+"Shin")-_rest(s+"Thigh")).normalized()
	var b := (_rest(s+"Foot")-_rest(s+"Shin")).normalized()
	var first := Basis(Quaternion(a,(knee-hip).normalized()))*Basis(a,0.)
	var second := Basis(Quaternion(b,(hip+line*far-knee).normalized()))
	bend(s+"Thigh",parent.inverse()*first)
	bend(s+"Shin",first.inverse()*second)
	bend(s+"Foot",second.inverse()*foot*Basis(Vector3.RIGHT,tip)*Basis(Vector3.UP,(i*2-1)*SPLAY))

func shoulder(i: int) -> Vector3:
	return _pose(["LeftArm","RightArm"][i]).origin

func _arm(i: int, dt: float, ride: Vector3, going: float, will: Dictionary) -> void:
	var s := i*2-1.
	var from := shoulder(i)
	var chest := _spun("Chest")
	# An arm swings with the other leg, mostly from the shoulder, elbow a little bent.
	var swing := -ride.z*s*.34*going
	var hang: bool = will.get("hang",false)
	var at := from+chest*Vector3(s*(.030 if hang else .062),0,0)+Vector3(0,(-.590 if hang else -.555)+.05*absf(swing)+.02*going,-.035-swing*1.0-.05*going)
	var down := (at-from).normalized()
	var palm := chest*Vector3(s,0,-.35).normalized()           # the back of the hand faces out
	palm = palm.slide(down).normalized()
	var how := Basis(palm.cross(-down),palm,-down).get_rotation_quaternion()
	var curl := .30+.05*sin(t*.7+i*2.)
	var mine: Dictionary = will.get("hands",{}).get(int(s),will if int(will.get("hand",0))==int(s) else {})
	var raise: float = mine.get("raise",0.)
	var gripping := 0.
	if mine.has("place"):
		var into: Transform3D = transform.affine_inverse()*(mine.place as Transform3D)
		at = at.lerp(into.origin,raise)
		how = how.slerp(into.basis.orthonormalized().get_rotation_quaternion(),raise)
		gripping = raise
	elif raise>0.:
		var goal: Vector3 = transform.affine_inverse()*mine.aim
		var d := goal-from
		var dir := d.normalized()
		var fits := d.length()<.60
		var up := Vector3.UP.slide(dir).normalized()
		var palm_at := goal-dir*.085+up*.02 if fits else from+dir*.50+Vector3(0,.02,0)
		# Over the top of the arc rather than straight through the counter.
		palm_at += Vector3(0,.10,0)*sin(PI*raise)*(1. if fits else .25)
		var turned := Basis(up.cross(-dir),up,-dir)
		if mine.get("flat",false):
			palm_at = goal+Vector3(0,-.03,.026)
			turned = Basis(Vector3.RIGHT,Vector3.BACK,Vector3.DOWN)
		elif mine.has("how"): turned = transform.basis.inverse()*(mine.how as Basis)
		at = at.lerp(palm_at,raise)
		how = how.slerp(turned.orthonormalized().get_rotation_quaternion(),smoothstep(.1,.95,raise))
		gripping = mine.get("grip",0.)
		curl = lerpf(curl,.05 if mine.get("flat",false) else (.62 if gripping>.5 else (.16 if fits else .74)),raise)
	if _reach[i]==Vector3.ZERO:
		_reach[i] = at
		_how[i] = how
	var left := minf(dt,.1)
	while left>.00001:
		var h := minf(left,1./120.)
		left -= h
		_moving[i] += ((at-_reach[i])*150.-_moving[i]*19.)*h
		_reach[i] += _moving[i]*h
	var place: Vector3 = _reach[i].lerp(at,gripping)
	_how[i] = _how[i].slerp(how,1.-exp(-dt*11.))
	_curl[i] = lerpf(_curl[i],curl,1.-exp(-dt*9.))
	hands[i].fold(_curl[i],_curl[i]*.8+.08,.2)
	if mine.has("curls"):
		var c: Array = mine.curls
		hands[i].articulate((Vector4.ONE*_curl[i]).lerp(Vector4(c[0],c[1],c[2],c[3]),raise),lerpf(_curl[i]*.8+.08,c[4],raise),.2*(1.-raise))
		if raise>.5: _how[i] = how
	if raise>.3 and gripping<.5 and mine.get("point",false):
		for j in 3: hands[i]._turn("index"+str(j),-.12*raise,0)
	var drag: Vector3 = _moving[i].limit_length(1.2)*(1.-gripping)
	var ease_ := Vector3(s*.10,-.25,1.) if hang else Vector3(s*.55,-.25,.9)
	var pole := chest*ease_.lerp(Vector3(s*.8,-1.,.15),raise)
	if mine.has("place"): pole = chest*ease_.lerp(Vector3(s*.42,-.8,lerpf(.45,-.30,smoothstep(-.5,-.2,at.y))),raise)
	if mine.has("pole"): pole = chest*(mine.pole as Vector3)
	hands[i].reach(Transform3D(Basis.from_euler(Vector3(drag.y*-.16,-drag.x*.12,0))*Basis(_how[i]),place),from+chest*Vector3(-s*.026,-.050,0) if hang else from,pole)
	# The jumper's shoulder goes with the upper arm.
	var rig: Skeleton3D = hands[i].bones
	var elbow: Vector3 = global_transform.affine_inverse()*(rig.global_transform*rig.get_bone_global_pose(rig.find_bone("upper")).origin)
	var rested := Vector3(s*.21,-.977,0).normalized()
	bend(["LeftArm","RightArm"][i],chest.inverse()*Basis(Quaternion(rested,(elbow-from).normalized())))

func _face(dt: float, eye: Vector3, yaw: float, pitch: float, head: Basis, will: Dictionary, turned: float) -> void:
	# Eyes jump, hold, and drift a hair. They get there before the head does.
	var ahead := Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)*Vector3(0,0,-1)
	if turned>.02 and will.has("look"): ahead = (will.look-eye).normalized()
	elif will.has("watch"): ahead = (will.watch-eye).normalized()
	var d := (Basis(Vector3.UP,body_yaw)*head).inverse()*ahead
	var want := Vector2(clampf(atan2(-d.x,-d.z),-.62,.62),clampf(atan2(d.y,Vector2(d.x,d.z).length()),-.42,.34))
	if t>_glance_at:
		_glance = Vector2(_rng.randf_range(-.045,.045),_rng.randf_range(-.028,.028))
		_glance_at = t+_rng.randf_range(.5,2.3)
	var jump := (want+_glance-_gaze).length()
	if jump>.30 and t-_blink>.8: _blink_at = minf(_blink_at,t)
	_gaze = _gaze.move_toward(want+_glance,dt*(9. if jump>.05 else 1.5))
	if t>=_blink_at:
		_blink = t
		_blink_at = t+_rng.randf_range(2.2,5.8)
	var b := t-_blink
	var shut := maxf(smoothstep(0.,.07,b)*(1.-smoothstep(.10,.25,b)),float(will.get("lids",0.)))
	for s in ["Left","Right"]:
		bend(s+"Eye",Basis.from_euler(Vector3(_gaze.y,_gaze.x,0)))
		bend(s+"Lid",Basis(Vector3.RIGHT,-1.04*shut+(_gaze.y*.45-.15)*(1.-shut)))
		var brow := bones.find_bone(s+"Brow")
		bones.set_bone_pose_position(brow,bones.get_bone_rest(brow).origin+Vector3(0,.0022*float(will.get("brow",0.))+.05*maxf(0.,_gaze.y)*.02-.0008*shut,0))
