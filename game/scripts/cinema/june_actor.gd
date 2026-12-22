extends Node3D
## Sample poses in anatomical axes, independent of Blender bone roll.
var bones: Skeleton3D
var map := BoneMap.new()
var rests := {}
var sockets := {}
var mitten: Node3D
var travel := 0.0          # completed stride cycles (one cycle is two steps)
var stride_speed := 0.0    # smoothed ground speed, m/s
var stance := .57          # share of a cycle each foot spends on the ground
var _last_distance := -1.0
var _path := 0.0           # metres walked, never reset
var _planted := [0.,0.]    # where each foot touched down, in _path metres (ahead of the hips)
var _down := [false,false]
var _lifted := [0.,0.]     # ankle offset when the foot left the ground
## Performance layer, set by the take before each pose() (all optional, 0..1 unless noted):
## idle/talk (Quaternius clip mix), fidget (worries the mitten at her tummy), clutch (mitten to her
## chest), warm (hands to her mouth against the cold), point + point_at (world point, bare hand),
## shrug, tilt (head roll, -1..1), shake (head shake), brow (inner brows up), lid (lids lowered),
## wide (eyes widen), gaze (world point the eyes look at; Vector3) and glance (look-away bias).
var act := {}
var clips
var _eye_bones := {}
var _blink_axis := 1
var _eye := Vector2.ZERO
var _eye_goal := Vector2.ZERO
var _micro := Vector2.ZERO
var _next_saccade := 0.
var _next_blink := 1.2
var _blink_at := -9.
var _last_t := -1.
var _rng := RandomNumberGenerator.new()
var _follow := Vector2.ZERO  # the head turns after the eyes, slower and by less
const ClipLayer=preload("res://scripts/cinema/clip_layer.gd")

func _ready():
	var path:="res://assets/m032/June.glb"
	var body:Node
	if FileAccess.file_exists(path):
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		assert_ok(doc.append_from_file(path,state))
		body=doc.generate_scene(state)
	else:
		body=load(path).instantiate()
	add_child(body)
	bones = body.find_children("*","Skeleton3D",true,false)[0]
	map.profile = SkeletonProfileHumanoid.new()
	for i in bones.get_bone_count():
		var label := bones.get_bone_name(i)
		rests[label] = bones.get_bone_global_rest(i)
		if map.profile.find_bone(label)>=0: map.set_skeleton_bone_name(label,label)
	_rng.seed = 6031
	for label in ["LeftEye","RightEye","LeftIris","RightIris","LeftBrow","RightBrow"]:
		var n := bones.find_bone(label)
		if n>=0:_eye_bones[label]=n
	if _eye_bones.size()==6:
		var up:Vector3=rests["LeftEye"].basis.inverse()*Vector3.UP
		_blink_axis = 0 if absf(up.x)>maxf(absf(up.y),absf(up.z)) else (1 if absf(up.y)>absf(up.z) else 2)
	if ResourceLoader.exists(ClipLayer.PATH):
		clips = ClipLayer.new()
	for node in body.find_children("*","MeshInstance3D",true,false):
		node.extra_cull_margin = 1.0
		var mat = node.get_active_material(0)
		if mat and str(node.name).begins_with("glass"): mat.roughness = .18
		if mat and str(node.name).left(6) in ["d09932","df5078","28313b","ba3359"]:
			var cloth := ShaderMaterial.new()
			cloth.shader = preload("res://scripts/rooms/dive/fiber.gdshader")
			cloth.set_shader_parameter("dye",mat.albedo_color)
			node.material_override = cloth

func assert_ok(error):
	assert(error==OK,"Could not load June")

func bend(label:String, delta:Basis):
	var n := bones.find_bone(label)
	var axis: Basis = rests[label].basis
	var rest := bones.get_bone_rest(n).basis
	bones.set_bone_pose_rotation(n,(rest*axis.inverse()*delta*axis).orthonormalized().get_rotation_quaternion())

func point(label:String)->Vector3:
	return bones.global_transform*bones.get_bone_global_pose(bones.find_bone(label)).origin

func limb(prefix:String,upper:String,lower:String,tip:String,target:Vector3,pole:Vector3,finish:Basis):
	var a:Vector3=rests[prefix+upper].origin
	var b:Vector3=rests[prefix+lower].origin
	var c:Vector3=rests[prefix+tip].origin
	var l:=a.distance_to(b)
	var h:=b.distance_to(c)
	var axis:=(target-a).normalized()
	var d:=clampf(target.distance_to(a),absf(l-h)+.002,l+h-.0002)
	var part:=(d*d+l*l-h*h)/(2*d)
	var elbow:=a+axis*part+pole.slide(axis).normalized()*sqrt(maxf(0,l*l-part*part))
	var first:=Basis(Quaternion((b-a).normalized(),(elbow-a).normalized()))
	var second:=Basis(Quaternion((c-b).normalized(),(a+axis*d-elbow).normalized()))
	bend(prefix+upper,first)
	bend(prefix+lower,first.inverse()*second)
	bend(prefix+tip,second.inverse()*finish)

## Stride derives from travelled metres. During stance the ankle travels back at root speed.
## A six-year-old's gait: walking about 2.2 steps a second; running about 3.1-3.4 steps a second
## with a longer stride rather than faster feet, a flight phase, the heel kicked up behind, the
## body at its lowest in mid-stance, elbows bent near a right angle and the arms swinging
## opposite the legs (each hand furthest back as its own heel lands).
func pose(t:float, distance:float, speed:float, look:float, down:float, nod:float, worry:float, grip:float, shift:float):
	stride_speed = speed if _last_distance < 0. else lerpf(stride_speed, speed, .18)
	var run:=smoothstep(1.12,2.1,stride_speed)
	var walk:=smoothstep(.01,.47,stride_speed)
	var stride:=clampf(.86+.42*maxf(stride_speed-.9,0.),.86,1.75)
	var moved:=0. if _last_distance < 0. or distance < _last_distance else distance-_last_distance
	_last_distance = distance
	travel += moved/stride
	_path += moved
	var cycle:=travel
	stance = .57-.2*run
	# Walking vaults over the stance leg (highest mid-stance); running bounces (lowest mid-stance).
	var mid:=cos(2.*TAU*(cycle-stance*.5))
	var bob:=walk*(.023+.032*run)*(.5+.5*mid*(1.-2.*run))
	var breath:=sin(t*1.86)*.0027*(1.-worry*.7)
	var hips:=Vector3(.017*shift+.017*walk*(1.-.5*run)*sin(cycle*TAU),-.022+breath+bob-.046*walk-.022*run,0)
	var pelvis:=bones.find_bone("Hips")
	bones.set_bone_pose_position(pelvis,bones.get_bone_rest(pelvis).origin+hips)
	# Quaternius idle / talking clips add the small, never-repeating weight of a standing body.
	var layer:={}
	var lw:=0.
	var mix:={"Idle":float(act.get("idle",0.)),"Idle_Talking":float(act.get("talk",0.))}
	if clips and walk<.99 and mix.Idle+mix.Idle_Talking>.01:
		layer=clips.sample(t,mix)
		lw=(1.-walk)*clampf(mix.Idle+mix.Idle_Talking,0.,1.)
	var clip:=func(label:String,w:float)->Basis:
		return Basis(Quaternion.IDENTITY.slerp(layer[label],lw*w)) if layer else Basis.IDENTITY
	var shake:=float(act.get("shake",0.))*sin(t*5.6)*.2
	look+=_follow.x
	down-=_follow.y
	var tilt:=float(act.get("tilt",0.))
	var shrug:=float(act.get("shrug",0.))
	bend("Spine",clip.call("Spine",.85)*Basis.from_euler(Vector3(.03*worry+.17*run,0,-shift*.032)))
	bend("Chest",clip.call("Chest",.85)*Basis.from_euler(Vector3(.025*down+breath*3.-.05*shrug,(.07+.07*run)*walk*cos(cycle*TAU),0)))
	bend("Neck",clip.call("Neck",.6)*Basis.from_euler(Vector3(.13*down+.04*nod,.29*look+.4*shake-.05*run*walk*cos(cycle*TAU),.032*shift+.09*tilt)))
	bend("Head",clip.call("Head",.45)*Basis.from_euler(Vector3(.37*down+.16*nod-.12*run-.045,.71*look+.6*shake,.031*worry+.16*tilt)))
	var fidget:float=float(act.get("fidget",0.))
	var clutch:float=float(act.get("clutch",0.))
	var warm:float=float(act.get("warm",0.))
	var point:float=float(act.get("point",0.))
	var point_dir:=Vector3.FORWARD
	if point>.001 and act.has("point_at"):
		var from:Vector3=bones.global_transform*rests["RightUpperArm"].origin
		point_dir=(bones.global_transform.basis.inverse()*(act.point_at-from)).normalized()
	var hold:=clampf(grip+fidget+clutch+warm,0.,1.)
	for k in 2:
		var side:=1.-2.*k
		var prefix: String=["Left","Right"][k]
		# Shoulders lift together when she shrinks or shivers.
		bend(prefix+"Shoulder",Basis(Vector3.BACK,side*(.2*shrug+.04*shrug*sin(t*17.)*warm)))
		var phase:=fposmod(cycle+k*.5,.999999)
		var swing:=clampf((phase-stance)/(1.-stance),0,1)
		var arc:=sin(PI*swing)
		# Running: the heel flicks up behind early in the swing, then the knee drives through.
		var kick:=sin(PI*pow(swing,lerpf(1.,.62,run)))
		var ankle:=Vector3(side*(.083-.012*run),.079,0)-hips
		# A planted foot stays where it landed whatever the stride does; a swinging foot travels
		# from where it lifted to the next landing, half a stance ahead of the hips.
		var reach:=stride*stance*.5
		var step_z:float
		if phase<stance:
			if not _down[k]:
				_planted[k]=_path+reach-phase*stride
				_down[k]=true
			step_z=_planted[k]-_path
		else:
			if _down[k]:
				_lifted[k]=_planted[k]-_path
				_down[k]=false
			step_z=lerpf(_lifted[k],reach,smoothstep(0,1,swing))
		ankle.z+=walk*step_z
		ankle.y+=kick*walk*(.072+.14*run)
		limb(prefix,"UpperLeg","LowerLeg","Foot",ankle,Vector3.BACK,Basis(Vector3.RIGHT,walk*(arc*(.48+.5*run)-.11*cos(phase*TAU))))
		# +1 when this hand is furthest back: as its own heel lands, opposite the other leg.
		var rock:=walk*cos(phase*TAU)
		var wrist:=Vector3(side*(.216+.01*worry-.045*run),.532+.058*absf(rock)*(1.-run)+run*(.1+.07*maxf(-rock,0.)),.063+.04*run-(.164-.064*run)*rock)
		var busy:=hold+(point if k==1 else 0.)
		if layer:
			var sh:Vector3=rests[prefix+"UpperArm"].origin
			var l1:float=sh.distance_to(rests[prefix+"LowerArm"].origin)
			var l2:float=rests[prefix+"LowerArm"].origin.distance_to(rests[prefix+"Hand"].origin)
			var hang:Vector3=sh+layer[prefix+"Upper"]*l1+layer[prefix+"Lower"]*l2
			wrist=wrist.lerp(hang,lw*.75*clampf(1.-busy,0.,1.))
		# Where the two hands meet: showing the mitten, worrying it at her tummy, holding it to her
		# chest, or cupped at her mouth. The bare hand picks at the mitten's cuff while she fidgets.
		var sum:=grip+fidget+clutch+warm
		if sum>.001:
			var together:=(Vector3(side*.045,.704+.013*sin(t*2.4)+.019*side,.206)*grip
				+Vector3(side*.032,.622+.012*side,.158)*fidget
				+Vector3(side*.028,.792+.01*side,.112)*clutch
				+Vector3(side*.03,.968,.138)*warm)/sum
			if k==1:
				together+=fidget*Vector3(.011*sin(t*6.1)+.005*sin(t*10.7),.007*sin(t*4.3+1.),.004*sin(t*7.9))
			else:
				together+=fidget*Vector3(.004*sin(t*2.3),.004*sin(t*1.7+2.),0)
			wrist=wrist.lerp(together,hold)
		var palm:=Basis.from_euler(Vector3(-.32-.71*hold+.3*rock-.35*run-.5*warm,.25*side*hold+.28*sin(t*2.7)*fidget*float(k==0),-side*(1.13*hold+.5*run*(1.-hold))))
		if k==1 and point>.001:
			var aim:Vector3=rests["RightUpperArm"].origin+Vector3(0,.015,0)+point_dir*.355
			wrist=wrist.lerp(aim,point)
			palm=palm.slerp(Basis(Quaternion(Vector3.DOWN,point_dir))*Basis(Vector3.UP,-.35),point)
		limb(prefix,"UpperArm","LowerArm","Hand",wrist,Vector3(.33*side,-.68,-1),palm)
		if k==1:
			for i in 4:
				for j in 3:
					var finger:String="Right"+["Index","Middle","Ring","Little"][i]+["Proximal","Intermediate","Distal"][j]
					var curl:=.13+.055*i+.34*hold+.3*run*(1.-hold)+.07*sin(4*t+i)*hold+.3*sin(5.3*t+i*1.4)*fidget
					curl=lerpf(curl,.04 if i==0 else 1.25,point)
					bend(finger,Basis(Vector3.BACK,curl*[.6,1.,.58][j]))
			for j in ["Metacarpal","Proximal","Distal"]:
				bend("RightThumb"+j,Basis(Vector3.RIGHT,.08+.21*hold+.25*point))
	_face(t)

## Eyes move in saccades (quick jumps, never smooth drifts), hold, and make small corrections;
## a nervous child blinks often and blinks with big gaze shifts. Brows lift at their inner ends.
func _face(t:float):
	if _eye_bones.size()<6:return
	var dt:=clampf(t-_last_t,0.,.1) if _last_t>=0. else 0.
	if t<_last_t-.5:
		_next_saccade=t
		_next_blink=t+.6
	_last_t=t
	var head:Transform3D=bones.get_bone_global_pose(bones.find_bone("Head"))*rests["Head"].affine_inverse()
	var mid:Vector3=(rests["LeftEye"].origin+rests["RightEye"].origin)*.5
	var want:=Vector2.ZERO
	if act.has("gaze"):
		var at:Vector3=bones.global_transform.affine_inverse()*act.gaze
		var d:Vector3=head.basis.inverse()*(at-head*mid)
		want=Vector2(atan2(d.x,d.z),atan2(d.y,Vector2(d.x,d.z).length()))
	want+=act.get("glance",Vector2.ZERO)
	want=Vector2(clampf(want.x,-.75,.75),clampf(want.y,-.5,.4))
	if t>=_next_saccade or (want-_eye_goal).length()>.09:
		var big:=(want-_eye_goal).length()>.3
		_micro=Vector2(_rng.randf_range(-.05,.05),_rng.randf_range(-.03,.03))
		_eye_goal=want
		_next_saccade=t+_rng.randf_range(.35,1.9)*(1.-.4*float(act.get("fidget",0.)))
		if big and _rng.randf()<.6:_next_blink=minf(_next_blink,t+.03)
	_eye=_eye.move_toward(_eye_goal+_micro,dt*8.)
	_follow=_follow.lerp(_eye_goal*Vector2(.5,.4),1.-exp(-dt*3.2))
	if t>=_next_blink:
		_blink_at=t
		_next_blink=t+_rng.randf_range(1.6,4.6)*(1.-.35*float(act.get("brow",0.)))
	var b:=t-_blink_at
	var shut:=smoothstep(0.,.055,b)*(1.-smoothstep(.09,.21,b))
	var lid:=float(act.get("lid",0.))
	var open:=clampf((1.-.42*lid+.1*float(act.get("wide",0.)))*(1.-shut)+.06*shut,.06,1.12)
	var brow:=float(act.get("brow",0.))
	for k in 2:
		var side:=1.-2.*k
		var prefix: String=["Left","Right"][k]
		var eye:int=_eye_bones[prefix+"Eye"]
		var s:=Vector3.ONE
		s[_blink_axis]=open
		bones.set_bone_pose_scale(eye,s)
		var iris:int=_eye_bones[prefix+"Iris"]
		var shift:=Vector3(clampf(_eye.x,-.75,.75)*.0072,clampf(_eye.y,-.5,.4)*.0032-.0012*lid,0)
		bones.set_bone_pose_position(iris,bones.get_bone_rest(iris).origin+rests[prefix+"Eye"].basis.inverse()*shift)
		var browbone:int=_eye_bones[prefix+"Brow"]
		bend(prefix+"Brow",Basis(Vector3.BACK,-side*(.3*brow-.1*lid)))
		bones.set_bone_pose_position(browbone,bones.get_bone_rest(browbone).origin+rests["Head"].basis.inverse()*Vector3(0,.0018*brow-.001*lid+.0012*float(act.get("wide",0.)),0))
