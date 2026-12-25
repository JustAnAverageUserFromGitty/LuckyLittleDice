extends Node3D
## One person from assets/people (tools/build_people.py), who moves like one.
##   var p:=People.new(); parent.add_child(p); p.make("man_tee",{"top":"#35506b","hair":"#2b1c12"})
##   p.play("Walk",.35)      a clip of the Universal Animation Library, blended from what they were doing
##   p.walk_to(point,1.3)         turns, sets off, slows down. p.there when they have arrived
##   p.watch=point or null        the head first, then the shoulders, then the feet step round. p.heed 0..1 how much of it
##   They have no faces (the user, 2026-12-21). Everything they mean is in the head, the back and the feet.
##   p.pose="stand" "chair" "floor" "saddle"   p.seat=where the hips are (world) for the last three
##   p.hands[side]={"at":Transform3D (world),"w":1.}   side -1 their right, 1 their left. p.feet the same.
##   "local" instead of "at": in their own space, for a thing they carry with them
##   p.step(dt)                   once a frame. Nothing moves while it isn't called, so a paused room is still
## They face +Z. Every one has their own timing, so no two do the same thing at once.
const LIB:="res://assets/m032/anim/UAL1_Standard.glb"
const Acts:=preload("res://scripts/rooms/hand_acts.gd")
const SKIN:=preload("res://scripts/rooms/people_skin.gdshader")
const CLOTH:=preload("res://scripts/rooms/people_cloth.gdshader")
const HAIR:=preload("res://scripts/rooms/people_hair.gdshader")
const KNIT:=preload("res://scripts/rooms/knit.gdshader")
const REAL:="res://assets/people/real/"
## Skin and cloth as they were photographed, for whoever asks for nothing else.
static func _static_init():
	for s in [SKIN,CLOTH]:real(s)
static func real(s:Shader):
	for q in [["skin_n","skin_n.png"],["skin_d","skin_d.jpg"],["cloth_n","jersey_n.jpg"],["cloth_d","jersey_d.jpg"]]:s.set_default_texture_parameter(q[0],load(REAL+q[1]))
static func woven(m:ShaderMaterial,weave:int):
	if weave<1 or weave>3:return
	var n:String=["","shirt","denim","wool"][weave]
	m.set_shader_parameter("cloth_n",load(REAL+n+"_n.jpg"))
	m.set_shader_parameter("cloth_d",load(REAL+n+"_d.jpg"))
## Which hairstyle each of them was made with (tools/build_people.py): the picture of its strands.
const STYLE:={"man_tee":"short02","man_shirt":"short04","man_still":"short04","man_jog":"short01","man_coat":"short02","man_gown":"short04",
	"woman_blouse":"long01","woman_dress":"bob01","woman_scrubs":"ponytail01","woman_old":"bob02","boy":"short02","girl":"ponytail01","june":"ponytail01","dad":"short04"}
const FREE:=["Fixing_Kneeling","PickUp_Table","Roll","Death01"]
static var libraries:={}                      # hip height -> AnimationLibrary
static var paces:={}                          # clip -> metres a second, for a hip at 1 m
var bones:Skeleton3D
var player:AnimationPlayer
var look:={}
var clip:=""
var watch=null
var heed:=1.
var calm:=1.                                  # breathing and small movements. 0 is not a living thing
var hands:={}
var feet:={}
var bow:=0.                                  # bends over something while standing, from the hips up. `lean` hardly shows in somebody who stands
var lean:=Vector3.ZERO                        # extra turn of the spine: forward, twist, side
var nod:=Vector3.ZERO                         # and of the head, on top of where they look
var rate:=1.                                  # their own speed of living
var there:=true
var velocity:=0.
var t:=0.
var odds:=RandomNumberGenerator.new()
var _goal:=Vector3.ZERO
var _speed:=1.2
var _head:=Vector2.ZERO
var _chest:=0.
var _late:=Vector2.ZERO
var _dart:=Vector2.ZERO
var _wander:=Vector2.ZERO
var pose:="stand"
var seat:=Vector3.ZERO
var planted:={}
var turning:=true                             # may they step round to face what they watch
var _asked:=0.
var _next_dart:=0.
var _id:={}
var _lag:=0.
var _seen=null
var _still:=1.
var _touched:={}
var _weight:=0.
var _hop:=0.
var steps_:=[]                                # [side, yaw]: footfalls still to come
var _hurry:=1.
var _over:=0.                                # how far the hips have gone over the leg that carries
var _yaw_was:=INF
var _spin:=0.
var reach:={}                                 # {side: 0..1}: an arm that is held up
var brace:=0.                                 # 0..1: he gets ready to run, one foot back, down, and over it
var _back:={}                                 # {side: metres}: a foot that stands further back
var _way:=0.                                  # which way round he is turning
var _wait:=0.                                 # the head goes first, the feet after it
var _go:=0.                                   # how far the run below has taken over from standing
var _push:=0.                                 # what he is speeding up by, m/s2
var _stride:=1.                               # how long the steps are, against the clip's
var _ran:=0.                                  # how far since he started
var _swing:=0.                                # which leg is in front: 1 the left one, -1 the right one
const RUNS:=["Jog_Fwd","Sprint"]
const WALKS:=["Walk","Walk_Formal"]
var _amble:=0.                                # the same for walking
var _late_arm:=0.
var _carry:=0.                                # which leg carries: 1 the left one
var _set:=0.                                  # getting ready before they run
var footfalls:=0                              # how often a foot has come down while they walk or run
var _up:={1:false,-1:false}
var stepped:=false                            # a foot has just come down, for the sound: true until the next step()

## Their movements, fitted to how long their legs are: 35 ms for everybody of another height. Done on another processor core while
## a room is made ahead (core/room_prep.gd), for the models that were just read.
static func fit_ahead(models:Array)->Array:
	var tasks:=[]
	var asked:={}
	var lib:PackedScene=load(LIB)          # read here, once: a job that reads it again can wait for the picture, and the picture for the job
	for glb:PackedScene in models:
		var one:Node=glb.instantiate()
		var sk:Skeleton3D=one.find_children("*","Skeleton3D",true,false)[0]
		var hip:float=sk.get_bone_global_rest(sk.find_bone("pelvis")).origin.y
		one.free()
		var key:=snappedf(hip,.01)
		if libraries.has(key) or asked.has(key):continue
		asked[key]=true
		tasks.append(preload("res://scripts/core/tidy.gd").job(func():
			var made:=_fit(hip,lib)
			_keep.call_deferred(key,made),"movements"))
	return tasks

static func _keep(key:float,made:AnimationLibrary):
	if not libraries.has(key):libraries[key]=made

static func _clips(hip:float)->AnimationLibrary:
	var key:=snappedf(hip,.01)
	if not libraries.has(key):libraries[key]=_fit(hip)
	return libraries[key]

static func _fit(hip:float,lib:PackedScene=null)->AnimationLibrary:
	var scene:Node=(lib if lib else load(LIB)).instantiate()
	var from:AnimationPlayer=scene.find_children("*","AnimationPlayer",true,false)[0]
	var sk:Skeleton3D=scene.find_children("*","Skeleton3D",true,false)[0]
	var base:float=sk.get_bone_global_rest(sk.find_bone("pelvis")).origin.y
	var out:=AnimationLibrary.new()
	for n in from.get_animation_list():
		var a:Animation=from.get_animation(n).duplicate(true)
		for i in range(a.get_track_count()-1,-1,-1):
			var bone:=str(a.track_get_path(i).get_concatenated_subnames())
			if a.track_get_type(i)==Animation.TYPE_ROTATION_3D and bone!="root":a.track_set_path(i,NodePath("Armature/Skeleton3D:"+bone))
			elif a.track_get_type(i)==Animation.TYPE_POSITION_3D and bone=="pelvis":
				a.track_set_path(i,NodePath("Armature/Skeleton3D:pelvis"))
				for k in a.track_get_key_count(i):a.track_set_key_value(i,k,a.track_get_key_value(i,k)*hip/base)
			else:a.remove_track(i)
		if from.get_animation(n).loop_mode!=Animation.LOOP_NONE or str(n)=="Fixing_Kneeling":a.loop_mode=Animation.LOOP_LINEAR
		out.add_animation(n,a)
	scene.free()
	return out

var made_of:=""        # whose .glb this is
func make(who:String,how:={}):
	made_of=who
	look=how
	odds.seed=hash(who)+how.get("seed",0)
	rate=odds.randf_range(.93,1.07)
	_lag=odds.randf_range(.0,.45)
	var scene:Node3D=load("res://assets/people/%s.glb"%who).instantiate()
	add_child(scene)
	bones=scene.find_children("*","Skeleton3D",true,false)[0]
	for n in bones.get_bone_count():_id[bones.get_bone_name(n)]=n
	for n in ["pelvis","spine_01","spine_02","spine_03","neck_01","Head","clavicle_l","clavicle_r","upperarm_l","upperarm_r","lowerarm_l","lowerarm_r","hand_l","hand_r","thigh_l","thigh_r","calf_l","calf_r","foot_l","foot_r","ball_l","ball_r"]:
		_touched[_id[n]]=bones.get_bone_rest(_id[n]).basis.get_rotation_quaternion()
	if HAND_L==Quaternion.IDENTITY:_hand_frames()
	player=AnimationPlayer.new()
	scene.add_child(player)
	player.root_node=NodePath("..")
	player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.add_animation_library("",_clips(bones.get_bone_global_rest(_id.pelvis).origin.y))
	_dress(scene,who)
	var big:float=how.get("size",1.)
	scene.scale=Vector3.ONE*big
	play("Idle",0.)
	player.seek(odds.randf()*2.4,true)
	scene.position.y=.011*big

const EXTRA:={"man_tee":["m",.55,0.],"man_shirt":["m",.25,.8],"man_still":["m",.35,0.],"man_jog":["m",.8,0.],"man_coat":["m",.15,.35],"man_gown":["m",.7,1.],"woman_blouse":["f",0.,0.],"woman_dress":["f",0.,0.],"woman_scrubs":["f",0.,0.],"woman_old":["f",0.,1.],"boy":["m",0.,0.],"girl":["m",0.,0.],"june":["m",0.,0.],"dad":["m",.8,.25]}

## What everybody has on their feet: 0 laced leather, 1 trainers, 2 loafers, 3 a strap over the foot (tools/build_shoes.py)
const SHOES:={"man_tee":1,"man_jog":1,"woman_scrubs":1,"boy":1,"woman_blouse":2,"woman_old":2,"woman_dress":2,"girl":3}
func _cloth(tone,weave:=0,how:={})->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=CLOTH
	m.set_shader_parameter("tone",Color(tone))
	m.set_shader_parameter("weave",weave)
	woven(m,weave)
	for k in how:m.set_shader_parameter(k,how[k])
	return m

func _dress(scene:Node,who:String):
	var hair:=Color(look.get("hair","#2a1b11"))
	for m in scene.find_children("*","MeshInstance3D",true,false):
		var kind:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else str(m.name)
		var mat:Material
		match kind:
			"skin","skin_l":
				var s:=ShaderMaterial.new()
				s.shader=SKIN
				var woman:bool=EXTRA[who][0]=="f"
				var how:={"tone":Color(look.get("skin","#c99a7c")),"hair":hair,"pale":look.get("pale",0.),"bone":look.get("bone",1.),"scalp":look.get("scalp",.3 if who in ["man_shirt","man_gown"] else 1.),"eye":Vector3(.033,1.574,.122),"brow_line":.062 if woman else .064}
				for k in how:s.set_shader_parameter(k,how[k])
				mat=s
			"hair","braid":
				var s:=ShaderMaterial.new()
				s.shader=HAIR
				s.set_shader_parameter("tone",hair)
				s.set_shader_parameter("grey",look.get("grey",EXTRA[who][2]*.7))
				s.set_shader_parameter("wet",look.get("hair_wet",0.))
				s.set_shader_parameter("strands",load("res://assets/people/hair/%s.png"%(STYLE[who] if kind!="braid" else "braid01")))
				mat=s
			"mitten":
				var k:=ShaderMaterial.new()
				k.shader=KNIT
				var how:={"tone":Color(look.get("mitten","#c8476e")),"own":1,"gauge":Vector2(.0045,.0034),"heart":1.}
				how.merge(look.get("mitten_how",{}),true)
				for q in how:k.set_shader_parameter(q,how[q])
				mat=k
			"boots":mat=_cloth(look.get("boots","#8f2a22"),4)
			"top" when look.has("knit"):
				var k:=ShaderMaterial.new()
				k.shader=KNIT
				k.set_shader_parameter("tone",Color(look.get("top","#b98a1e")))
				for q in look.knit:k.set_shader_parameter(q,look.knit[q])
				mat=k
			"bottom":mat=_cloth(look.get("bottom","#33445c"),look.get("bottom_weave",2),look.get("bottom_how",{}))
			"shoes":
				var cut:int=SHOES.get(who,0)
				mat=_cloth(look.get("shoes",["#3a2a20","#8b9096","#4a3426","#7a2f35"][cut]),5,{"cut":cut})
			"coat","coat_tail":mat=_cloth(look.get("coat","#d9dcda"),1)
			"skirt":mat=_cloth(look.get("top","#6e8494"),look.get("weave",0),look.get("top_how",{}))
			_:mat=_cloth(look.get("top","#6e8494"),look.get("weave",0),look.get("top_how",{}))
		m.material_override=mat
		m.extra_cull_margin=.6
		if m.get_blend_shape_count()>0:_drapes.append(m)

func play(what:String,blend:=.35,speed:=1.):
	if clip!=what:
		clip=what
		player.play(what,blend)
		if blend<=0.:player.advance(0.)
	player.speed_scale=speed*rate

## How fast this clip carries them, from how fast the standing foot goes back under them.
func pace(what:String)->float:
	if not paces.has(what):
		var a:Animation=player.get_animation(what)
		var keep:=clip
		var hip:float=bones.get_bone_global_rest(_id.pelvis).origin.y
		player.play(what)
		var was:=[]
		var sum:=0.
		var n:=0
		var low:=[]                              # in a run: [how high the ball of the foot is, how fast it goes back]
		for i in 61:
			player.seek(a.length*i/60.,true)
			var now:=[bones.get_bone_global_pose(_id.ball_l).origin,bones.get_bone_global_pose(_id.ball_r).origin]
			if i>0:
				var k:=0 if now[0].y+was[0].y<now[1].y+was[1].y else 1
				var v:float=(was[k].z-now[k].z)/(a.length/60.)
				if v>.1:
					sum+=v
					n+=1
					low.append([minf(now[k].y+was[k].y,9.),v])
			was=now
		if what in RUNS and low.size()>6:
			# Both feet are in the air for a good part of a run. Only the foot that really stands says how fast the ground goes by.
			low.sort_custom(func(a,b):return a[0]<b[0])
			var stands:=low.slice(0,maxi(5,low.size()/4)).map(func(x):return x[1])
			stands.sort()
			sum=stands[stands.size()/2]
			n=1
		paces[what]=sum/maxi(n,1)/hip
		clip=""
		play(keep if keep!="" else "Idle",0.)
	return paces[what]*bones.get_bone_global_rest(_id.pelvis).origin.y*look.get("size",1.)

func walk_to(p:Vector3,speed:=1.25):
	_goal=p
	_speed=speed
	there=false

func _walk(dt:float):
	var d:=_goal-global_position
	d.y=0.
	var far:=d.length()
	if there or far<.05:
		if not there:there=true
		velocity=move_toward(velocity,0.,dt*3.)
	else:
		var want:=atan2(d.x,d.z)
		var off:=angle_difference(global_rotation.y,want)
		if velocity<.15 and _still>.6 and pose=="stand" and (absf(off)>.85 or not steps_.is_empty()):
			if steps_.is_empty() and _hop<.05:face(want,1.15 if _speed<2.5 else 2.4)
			return
		var quick:=2.1 if _speed<2.5 else 4.6
		_spin=move_toward(_spin,clampf(off*3.2,-quick,quick),dt*quick*4.)
		rotation.y+=_spin*dt
		lean.z=lerpf(lean.z,-_spin*velocity*.030,1.-exp(-dt*5.))
		var to:=minf(_speed,.35+far*2.2)*clampf(1.25-absf(off)*.9,.12,1.)
		var was:=velocity
		# Nobody runs out of standing straight. Down a little, over the feet, and off.
		if _speed>=2.5 and velocity<.1 and clip not in RUNS and brace<.6 and pose=="stand":
			if _set<=0.:ready_(1 if odds.randf()<.5 else -1)
			_set+=dt
			brace=.62*smoothstep(0.,.30,_set)
			if _set<.30:return
		_set=0.
		# A runner gains most in the first steps and less and less after them.
		velocity=move_toward(velocity,to,dt*(1.7 if _speed<2.5 else clampf(absf(to-velocity)*1.55+.6,1.,7.6)))
		_push=lerpf(_push,(velocity-was)/maxf(dt,.001),1.-exp(-dt*9.))
		global_position+=Vector3(sin(rotation.y),0,cos(rotation.y))*velocity*dt
	if velocity>.12:
		var what:="Walk" if _speed<2. else ("Jog_Fwd" if _speed<4. else "Sprint")
		if what in RUNS and clip not in RUNS:
			# The foot that stands behind comes through first; the other one carries him.
			var first:=1 if _back.get(1,0.)>=_back.get(-1,0.) else -1
			pace(what)                               # measured now: measuring starts the clip afresh
			play(what,.12,1.)
			player.seek(player.get_animation(what).length*(.60 if first>0 else .10),false)
			_push=7.6 if _speed>=4. else 3.
			_back.clear()
			_ran=0.
		_ran+=velocity*dt
		if what in RUNS:
			play(what,.28,1.)
			var quick:=velocity/maxf(pace(clip),.1)
			# Slow running is short steps, not slow ones: three and more in a second from the first one on.
			player.speed_scale=clampf(quick,1.02 if what=="Sprint" else 1.22,1.17 if what=="Sprint" else 1.36)
			_stride=quick/player.speed_scale
		else:amble(velocity)
	elif clip in ["Walk","Walk_Formal","Jog_Fwd","Sprint"]:play(look.get("rest","Idle"),.45)

## The walk for this speed. Somebody slow takes shorter steps and only a few less of them, somebody quick longer ones and more.
func amble(v:float):
	var what:String=look.get("walk","Walk")
	if clip not in WALKS:
		pace(what)
		play(what,.30,1.)
		# One foot is just coming past the other: that is how a first step looks.
		player.seek(player.get_animation(what).length*(.70 if odds.randf()<.5 else .20),false)
	play(what,.28,1.)
	var quick:=v/maxf(pace(clip),.1)
	player.speed_scale=maxf(pow(quick,.58),.46)*(1.45 if ground.is_valid() else 1.)      # on stairs short quick steps
	_stride=quick/player.speed_scale

func head()->Vector3:return bones.global_transform*bones.get_bone_global_pose(_id.Head)*Vector3(0,.07,.09)

func step(dt:float,moving:=true):
	t+=dt
	if not _drapes.is_empty():_drape(dt)
	stepped=false
	if moving:_walk(dt)
	# Bones a clip leaves alone have no track, so what was added last frame is taken off first.
	for i in _touched:bones.set_bone_pose_rotation(i,_touched[i])
	player.advance(dt)
	# Breath: the ribs widen and the shoulders go up a little.
	var b:=sin(t*TAU*(.24 if velocity<2. else .62)*rate)*calm
	_turn("spine_02",Vector3(-.010*b+lean.x*.5,lean.y*.4,lean.z*.5))
	_turn("spine_03",Vector3(-.014*b+lean.x*.5,lean.y*.6+_chest,lean.z*.5))
	for s in [["clavicle_l",1.],["clavicle_r",-1.]]:_turn(s[0],Vector3(0,0,.016*b*s[1]))
	# The library stands ready for a fight. People stand with their arms down, their knees straight and their feet under
	# them, and move their weight from one leg to the other now and then.
	_still=lerpf(_still,1. if clip in ["Idle","Idle_Talking"] and velocity<.1 else 0.,1.-exp(-dt*(7. if clip not in RUNS else 17.)))
	if _still<.25:
		planted.clear()
		steps_.clear()
	if clip in ["Idle","Idle_Talking","Walk","Walk_Formal"]:
		for s in [["l",1.],["r",-1.]]:_turn("upperarm_"+s[0],Vector3(.27*_still,0,(-.13-.05*_still)*s[1]*look.get("arms",1.)))
		# hands hang half open, never clenched
		for s in ["l","r"]:
			if not hands.has(1 if s=="l" else -1):_grip(s,.30+.05*sin(t*.31+_lag*9.),1.)
	if _still>.01:_stand(dt)
	_go=lerpf(_go,1. if clip in RUNS and velocity>.1 else 0.,1.-exp(-dt*(20. if clip in RUNS else 8.)))
	if clip in RUNS:brace=move_toward(brace,0.,dt*4.)
	_amble=lerpf(_amble,1. if clip in WALKS and velocity>.05 else 0.,1.-exp(-dt*9.))
	if _amble>.01 and _go<.5:_stroll(dt)
	if _go>.01:_run()
	elif brace>.01:_arms((_back.get(-1,0.)-_back.get(1,0.))*2.6,brace*.85)
	if velocity>.2 and _still<.5:_falls()
	_gaze(dt)
	# A raised arm takes its shoulder with it, up and forward.
	for side in reach:_turn("clavicle_l" if side>0 else "clavicle_r",Vector3(0,-.20*side,.17*side)*reach[side])
	for side in feet:_limb(["thigh_","calf_","foot_"],side,feet[side],Vector3(.12*side,0,1))
	for side in [1,-1]:
		if hands.has(side):_close(side,dt)
		else:_shut.erase(side)
	for side in hands:_limb(["upperarm_","lowerarm_","hand_"],side,hands[side],Vector3(.55*side,-1.,-.35))

## A turn on top of the clip, about the person's own axes (x forward and down, y left, z towards their right shoulder).
func _turn(bone:String,r:Vector3):
	if r.is_zero_approx():return
	var i:int=_id[bone]
	var g:=bones.get_bone_global_pose(i).basis.orthonormalized()
	bones.set_bone_pose_rotation(i,(bones.get_bone_pose_rotation(i)*(g.inverse()*Basis.from_euler(r)*g).get_rotation_quaternion()).normalized())

## Sit: at a place (world, where the hips are), looking along yaw. "chair": feet on the floor below. "floor": legs in front.
## Thick trousers: so much further up is the lap on which their hands lie (tools: thigh to cloth, against bare or thin legs).
const LAP_UP:={"man_shirt":.024,"man_still":.020,"man_tee":.018,"man_coat":.021,"dad":.022,"woman_scrubs":.006}
func sit(kind:String,hips:Vector3,yaw:float,floor_y:=0.,how:={}):
	# In a skirt on the ground: with the legs out in front, the knees low. Raised or crossed, no skirt would stay on them.
	var long_:bool=kind=="floor" and _drapes.any(func(m):return "skirt" in str(m.name))
	if long_:how={}
	pose=kind
	seat=hips
	turning=false
	velocity=0.
	there=true
	rotation.y=yaw
	global_position=Vector3(hips.x,floor_y,hips.z)
	play("Idle",0.)
	_still=1.
	lay("cross" if how.get("cross",false) else ("floor" if kind=="floor" else ("bed" if hips.y-floor_y>.66 else "chair")))
	var b:=Basis(Vector3.UP,yaw)
	var k:float=look.get("size",1.)*bones.get_bone_global_rest(_id.pelvis).origin.y/.92
	var sole:float=bones.get_bone_global_rest(_id.foot_l).origin.y*look.get("size",1.)      # ankle over floor: .10 in a grown person, .08 in a child
	# On something high the thighs slope down, and the hands lie on them, not in the air above.
	var part:=func(a,c)->float:return bones.get_bone_global_rest(_id[a]).origin.distance_to(bones.get_bone_global_rest(_id[c]).origin)*look.get("size",1.)
	var leg:=Vector2(.395*k,sole-(hips.y-floor_y-.03*k))
	var far:=minf(leg.length(),(part.call("thigh_l","calf_l")+part.call("calf_l","foot_l"))*.999)
	var slope:=maxf(0.,atan2(-leg.y,leg.x)-acos(clampf((part.call("thigh_l","calf_l")**2+far*far-part.call("calf_l","foot_l")**2)/(2.*far*part.call("thigh_l","calf_l")),-1.,1.))+.02)
	var down:=Basis(Vector3.RIGHT,slope)
	for s in [1,-1]:
		if kind=="floor":
			var cross:bool=how.get("cross",false)
			if long_:
				feet[s]={"at":Transform3D(b*Basis(Vector3.UP,s*.16)*Basis(Vector3.RIGHT,-.95),Vector3(hips.x,floor_y+sole*.80,hips.z)+b*Vector3(s*.085,0,.80*k)),"pole":Vector3(s*.10,1.,.3)}
				hands[s]={"at":Transform3D(b*Basis(Vector3.UP,PI+s*.18)*Basis(Vector3.RIGHT,.02),hips+b*Vector3(s*.12,.118*k,.27*k)),"grip":.30,"pole":Vector3(.8*s,-.5,-.5)}
				continue
			feet[s]={"at":Transform3D(b*Basis(Vector3.UP,s*(.9 if cross else .22))*Basis(Vector3.RIGHT,.0 if cross else -.35),Vector3(hips.x,floor_y+sole,hips.z)+b*Vector3(s*(-.06 if cross else .17),0,(.36 if cross else .62)*k)),"pole":Vector3(s*(1.3 if cross else .3),1.,.2)}
			hands[s]={"at":Transform3D(b*Basis(Vector3.UP,PI-s*.25)*Basis(Vector3.RIGHT,-.35),hips+b*Vector3(s*(.23 if cross else .16),(.13 if cross else .24+LAP_UP.get(made_of,0.))*k,(.27 if cross else .30)*k)),"grip":.35,"pole":Vector3(.8*s,-.5,-.5)}
		else:
			feet[s]={"at":Transform3D(b*Basis(Vector3.UP,s*.16),Vector3(hips.x,floor_y+sole,hips.z)+b*Vector3(s*.12,0,.40*k)),"pole":Vector3(s*.16,.5,1.)}
			hands[s]={"at":Transform3D(b*down*Basis(Vector3.UP,PI+s*.18)*Basis(Vector3.RIGHT,-.10),hips+b*(Vector3(s*.13,-.03*k,0)+down*Vector3(0,(.173+LAP_UP.get(made_of,0.))*k,.27*k))),"grip":.30,"pole":Vector3(.8*s,-.5,-.5)}

## Shorts and skirts lie on the thighs and hang down from there (tools/drape_people.py) instead of standing round them.
## how: "chair", "bed", "floor", "cross" or "" for standing. at_once: nobody saw him sit down.
var _drapes:=[]
var _lies:=""
func lay(how:String,at_once:=true):
	_lies=how
	if at_once:_drape(9.)
func _drape(dt:float):
	for m in _drapes:
		var want:int=m.find_blend_shape_by_name(_lies)
		if want<0 and _lies!="":want=m.find_blend_shape_by_name("chair")
		for i in m.get_blend_shape_count():m.set_blend_shape_value(i,move_toward(m.get_blend_shape_value(i),1. if i==want else 0.,dt*2.2))

func rise():
	pose="stand"
	lay("",false)
	turning=true
	feet.clear()
	hands.clear()
	planted.clear()

func _falls():
	var tall:=bones.get_bone_global_rest(_id.pelvis).origin.y/1.038
	for s in [1,-1]:
		var f:=bones.get_bone_global_pose(_id["foot_l" if s>0 else "foot_r"]).origin
		var high:=f.y>(.15 if clip in WALKS else .24)*tall
		if _up[s] and not high and f.z>bones.get_bone_global_pose(_id.pelvis).origin.z-.05*tall:footfalls+=1
		if high or f.z>bones.get_bone_global_pose(_id.pelvis).origin.z-.05*tall:_up[s]=high

## Walking, on top of the clip. It lifted the feet as high as somebody on stairs, and its hips neither turned nor tipped.
## What people do: docs/core/Claude-walking-and-hands.md
## On stairs: takes a place in the world, gives the height of the step there. Each foot then goes down on a step of its own.
var ground:=Callable()
var _tread:={}
var _sink:=0.
func _on_step(s:int,at:Vector3,dt:float)->float:
	var ahead:=(global_basis.z*Vector3(1,0,1)).normalized()
	# In the air the whole sole has to clear them. Standing, what is under the heel and the arch carries.
	var up_:=smoothstep(.10,.16,at.y-global_position.y-_tread.get(s,0.))
	var most:=-9.
	for q in [-.05,.02,.14]:
		if q<.1 or up_>.5:most=maxf(most,ground.call(at+ahead*q))
	most-=global_position.y
	# Up at once, down no faster than a leg is let down.
	var was:float=_tread.get(s,most)
	_tread[s]=most if absf(most-was)>.8 else (minf(most,was+dt*4.) if most>was else maxf(most,was-dt*1.9))
	return _tread[s]

func _stroll(dt:float):
	var w:=_amble*(1.-_go)
	var tall:=bones.get_bone_global_rest(_id.pelvis).origin.y/1.038
	var hip:=bones.get_bone_global_pose(_id.pelvis).origin
	var at_:={}
	var toe:={}
	for s in [1,-1]:
		at_[s]=bones.get_bone_global_pose(_id["foot_l" if s>0 else "foot_r"])
		toe[s]=bones.get_bone_global_pose(_id["ball_l" if s>0 else "ball_r"]).origin.y-at_[s].origin.y
	_swing=clampf((at_[1].origin.z-at_[-1].origin.z)/(.68*tall),-1.,1.)*minf(_stride,1.15)
	var down:=func(s):return 1.-smoothstep(.125*tall,.20*tall,at_[s].origin.y)
	_carry=lerpf(_carry,down.call(1)-down.call(-1),1.-exp(-dt*11.))
	var own:float=.85+.3*fposmod(_lag*37.,1.)                    # everybody has their own walk
	# The hips ride over the leg that carries, sink on the other side, and go forward with the leg that swings.
	var up:=bones.get_bone_global_pose(bones.get_bone_parent(_id.pelvis))
	var y:=1.021*tall+(hip.y-1.008*tall)*minf(_stride,1.)*.85-maxf(_stride-1.,0.)*.07*tall
	if ground.is_valid():
		for s in [1,-1]:_on_step(s,bones.global_transform*at_[s].origin,dt)
		_sink=lerpf(_sink,.55*maxf(0.,-minf(_tread[1],_tread[-1])),1.-exp(-dt*9.))
		y-=_sink
	bones.set_bone_pose_position(_id.pelvis,up.affine_inverse()*Vector3(hip.x+.024*_carry*tall*w,lerpf(hip.y,y,w),hip.z))
	var neck:=bones.get_bone_global_pose(_id.neck_01).origin
	var upright:=(.045+.02*_stride-atan2(neck.z-hip.z,neck.y-hip.y))*.7*w
	_turn("pelvis",Vector3(0,-.085*_swing*own,.058*_carry*own)*w)
	_turn("spine_01",Vector3(upright*.5,.045*_swing*own*w,-.040*_carry*own*w))
	_turn("spine_02",Vector3(upright*.5,.045*_swing*own*w,-.022*_carry*own*w))
	hip=bones.get_bone_global_pose(_id.pelvis).origin
	for s in [1,-1]:
		var f:Transform3D=at_[s]
		var rest:=bones.get_bone_global_rest(_id["foot_l" if s>0 else "foot_r"])
		var z:=f.origin.z-hip.z
		var low:=rest.origin.y*tall/tall
		# The heel comes up behind. From there on the foot goes past close to the ground, its toes held up.
		var behind:=smoothstep(-.06*tall,-.28*tall,z)
		var air:=smoothstep(low+.02*tall,low+.12*tall,f.origin.y)
		var flat_:=f.basis.orthonormalized().slerp(Basis(Vector3.RIGHT,-.10)*rest.basis.orthonormalized(),.72*air*(1.-behind)*w)
		var h:=lerpf(f.origin.y,low+(f.origin.y-low)*lerpf(.34,.80,behind),w)
		h=maxf(h,.026*tall-toe[s]*(1.-.72*air*(1.-behind)))
		if ground.is_valid():h+=_tread[s]*w
		var goal:=Vector3(f.origin.x*lerpf(1.,.80,w),h,hip.z+z*lerpf(1.,_stride,w))
		_limb(["thigh_","calf_","foot_"],s,{"at":bones.global_transform*Transform3D(flat_,goal),"turn":false,"pole":Vector3(.08*s,0,1)},Vector3.FORWARD)
		var i:int=_id["foot_l" if s>0 else "foot_r"]
		var over:=bones.get_bone_global_pose(bones.get_bone_parent(i)).basis.orthonormalized()
		bones.set_bone_pose_rotation(i,(over.inverse()*flat_).get_rotation_quaternion())
	# An arm hangs, and goes with the other leg like a pendulum: 27 degrees from the shoulder in all. The elbow gives a little
	# on the way forward and is nearly straight behind.
	_late_arm=lerpf(_late_arm,_swing,1.-exp(-dt*14.))
	for s in [1,-1]:
		if hands.has(s):continue
		var fore:float=clampf(-_late_arm*s,-1.,1.)
		_arm(s,(-.10+.235*fore)*lerpf(.7,1.25,fposmod(_lag*53.,1.))*lerpf(.75,1.,minf(_stride,1.)),.30+.125*fore,.105,-.03+.10*maxf(fore,0.),w)
		var n:="l" if s>0 else "r"
		_grip(n,.35,w,[.28,.36,.43,.48,1.05])
		bones.set_bone_pose_rotation(_id["hand_"+n],bones.get_bone_pose_rotation(_id["hand_"+n]).slerp(bones.get_bone_rest(_id["hand_"+n]).basis.get_rotation_quaternion(),.75*w))

## Running, on top of the clip. Its arms never came in front of him and stood out to the sides, its hips went up and down by
## fifteen centimetres and never turned, and it leaned by the same 34 degrees at any speed.
## What people do: docs/core/Claude-running-notes.md
func _run():
	var tall:=bones.get_bone_global_rest(_id.pelvis).origin.y/1.038
	var hard:=clampf(_push/7.6,0.,1.)
	# Somebody who jogs keeps low: small arms, heels no higher than the calf, hardly off the ground.
	var all:=maxf(smoothstep(2.4,5.2,velocity),hard*.8)
	var hip:=bones.get_bone_global_pose(_id.pelvis).origin
	var feet_:={}
	for s in [1,-1]:
		var n:="foot_l" if s>0 else "foot_r"
		feet_[s]=bones.get_bone_global_pose(_id[n])
	_swing=clampf((feet_[1].origin.z-feet_[-1].origin.z)/(1.12*tall),-1.,1.)
	# The trunk leans as much as he is speeding up, and comes up with the speed.
	var neck:=bones.get_bone_global_pose(_id.neck_01).origin
	var now:=atan2(neck.z-hip.z,neck.y-hip.y)
	var more:=(.16+1.02*atan(_push/9.8)*(1. if clip=="Sprint" else .6)-now)*_go
	var up:=bones.get_bone_global_pose(bones.get_bone_parent(_id.pelvis))
	var at:=Vector3(hip.x,lerpf(hip.y,(.985+(hip.y/tall-.985)*lerpf(.30,.5,all)-.055*hard)*tall,_go),hip.z)
	bones.set_bone_pose_position(_id.pelvis,up.affine_inverse()*at)
	# The hip goes forward with its leg, the shoulders go against it.
	_turn("pelvis",Vector3(more*.30,-.15*_swing*_go,.035*_swing*_go))
	_turn("spine_01",Vector3(more*.28,.07*_swing*_go,-.03*_swing*_go))
	_turn("spine_02",Vector3(more*.24,.07*_swing*_go,0))
	_turn("spine_03",Vector3(more*.18,.05*_swing*_go,0))
	for s in [1,-1]:
		var f:Transform3D=feet_[s]
		var on:=1.-smoothstep(.17*tall,.32*tall,f.origin.y)       # it carries him
		# The one that carries goes back as fast as the ground does. The free one swings through whatever the speed is.
		var z:=(f.origin.z-hip.z)*lerpf(maxf(_stride,.74),_stride,on)-(.34*on*smoothstep(.05,.75,_ran)-.07*(1.-on))*hard*tall
		var goal:=Vector3(f.origin.x*lerpf(1.,.72,_go),lerpf(f.origin.y,.106*tall+(f.origin.y-.106*tall)*lerpf(.60,1.,all),_go*(1.-on))-.02*on*_go*tall,lerpf(f.origin.z,hip.z+z,_go))
		_limb(["thigh_","calf_","foot_"],s,{"at":bones.global_transform*Transform3D(f.basis,goal),"turn":false,"pole":Vector3(.05*s,0,1)},Vector3.FORWARD)
		var i:int=_id["foot_l" if s>0 else "foot_r"]
		var over:=bones.get_bone_global_pose(bones.get_bone_parent(i)).basis.orthonormalized()
		bones.set_bone_pose_rotation(i,(over.inverse()*f.basis.orthonormalized()).get_rotation_quaternion())
	_arms(_swing*lerpf(.50,1.,all),_go)

## Arms go against the legs, from the shoulder: the fist up to the chin in front, the elbow up behind, close to the body.
func _arms(leg:float,w:float):
	for s in [1,-1]:
		if hands.has(s):continue
		var fore:float=clampf(-leg*s,-1.,1.)
		_arm(s,-.14+.80*fore,deg_to_rad(180.-(94.-19.*fore-8.*fore*fore)),.24-.06*fore,.16+.20*maxf(fore,0.),w)
		_grip("l" if s>0 else "r",.7,w,[.62,.70,.76,.80,1.75])

## One arm from the shoulder: a = forward of hanging down, bend = the elbow, out = the elbow away from the ribs, in_ = the hand across.
func _arm(s:int,a:float,bend:float,out:float,in_:float,w:float):
	var n:="l" if s>0 else "r"
	var hip:=bones.get_bone_global_pose(_id.pelvis).origin
	var chest:=bones.get_bone_global_pose(_id.neck_01).origin
	var up:=(chest-hip).normalized()
	var front:=Vector3.BACK.slide(up).normalized()
	var side:=Vector3(s,0,0)
	var one:=(-up*cos(a)+front*sin(a)+side*out).normalized()
	var two:=(-up*cos(a+bend)+front*sin(a+bend)-side*in_).normalized()
	for q in [["upperarm_","lowerarm_",one],["lowerarm_","hand_",two]]:
		var from:=(bones.get_bone_global_pose(_id[q[1]+n]).origin-bones.get_bone_global_pose(_id[q[0]+n]).origin).normalized()
		_aim(_id[q[0]+n],from,from.slerp(q[2],w) if from.dot(q[2])>-.98 else q[2])

func _stand(dt:float):
	var side:=sin(t*.23*rate+_lag*20.)
	_weight=lerpf(_weight,smoothstep(-.35,.35,side)*2.-1.,1.-exp(-dt*1.3))
	for n in ["pelvis","thigh_l","thigh_r","calf_l","calf_r","foot_l","foot_r","ball_l","ball_r"]:
		bones.set_bone_pose_rotation(_id[n],bones.get_bone_pose_rotation(_id[n]).slerp(bones.get_bone_rest(_id[n]).basis.get_rotation_quaternion(),_still))
	for n in ["spine_01","spine_02","spine_03"]:
		bones.set_bone_pose_rotation(_id[n],bones.get_bone_pose_rotation(_id[n]).slerp(bones.get_bone_rest(_id[n]).basis.get_rotation_quaternion(),_still*.8))
	var w:=bones.global_transform
	var up:=bones.get_bone_global_pose(bones.get_bone_parent(_id.pelvis))
	var rest:=bones.get_bone_global_rest(_id.pelvis).origin
	var g:=Vector3.ZERO
	if pose=="stand":
		if watch!=null and turning:
			var d:Vector3=(watch as Vector3)-global_position
			var off:=angle_difference(global_rotation.y,atan2(d.x,d.z))
			_asked=_asked+dt if absf(off)>.70 else 0.
			if _asked>.5+_lag*2.4 and steps_.is_empty():face(atan2(d.x,d.z)-off*.10)
		_foot_work(dt)
		w=bones.global_transform
		_weight=lerpf(_weight,0.,_hop)
		g=rest+Vector3(.020*_weight+_over,-.0022-.0015*absf(_weight)-.0065*_hop*clampf(_hurry,1.,2.5)-.085*brace,.004+.075*brace-.07*bow)
	else:
		g=w.affine_inverse()*seat
	bones.set_bone_pose_position(_id.pelvis,bones.get_bone_pose_position(_id.pelvis).lerp(up.affine_inverse()*g,_still))
	if pose!="stand":return
	_turn("pelvis",Vector3(0,0,.022*_weight*_still))
	_turn("spine_01",Vector3(0,0,-.030*_weight*_still))
	if brace>0.:
		for q in [["pelvis",.26],["spine_01",.17],["spine_02",.13],["spine_03",.08]]:_turn(q[0],Vector3(q[1]*brace*_still,0,0))
	if bow>0.:
		for q in [["pelvis",.34],["spine_01",.26],["spine_02",.24],["spine_03",.16]]:_turn(q[0],Vector3(q[1]*bow*_still,0,0))
	# hips a little ahead of the feet, ribs over the leg that carries
	_turn("pelvis",Vector3(0,_spin*.05,-_over*1.1)*_still)
	_turn("spine_02",Vector3(.03*_hop,_spin*.05,_over*1.5)*_still)
	for s in [["l",1.],["r",-1.]]:_turn("upperarm_"+s[0],Vector3(-_spin*.07*s[1],0,-absf(_spin)*.035*s[1])*_still)
	for s in [1,-1]:
		if planted.has(s):_limb(["thigh_","calf_","foot_"],s,{"at":planted[s].at,"w":smoothstep(.25,.62,_still),"pole":Vector3(.25*s,0,1)},Vector3.FORWARD)

## One foot goes back, to push off from.
func ready_(side:=1):
	_back={side:.34,-side:-.04}
	_hurry=2.
	steps_.append([side,global_rotation.y])

## Turn on the spot to look along `yaw`. hurry 1: as one does. 2.5: whirls round.
## A person turns with the feet: the foot on that side opens out, the weight goes over to it, the other one closes. The hips are
## carried by the feet, never the other way round, so nothing can slide.
func face(yaw:float,hurry:=1.):
	var off:=angle_difference(global_rotation.y,yaw)
	steps_.clear()
	_hurry=hurry
	if absf(off)<.12:return
	var lead:=1 if off>0. else -1
	_way=float(lead) if absf(off)>1.25 else 0.
	_wait=(.24 if absf(off)>1.25 else .10)/clampf(hurry,.8,1.6)
	# Right round takes three steps of some eighty degrees and a small one to stand on, never both feet round at once.
	for q in ([[lead,1.],[-lead,1.]] if absf(off)<1.25 else [[lead,.46],[-lead,.92],[lead,1.],[-lead,1.]]):steps_.append([q[0],global_rotation.y+off*q[1]])

func _home(s:int,yaw:float)->Transform3D:
	var big:float=look.get("size",1.)
	var f:=bones.get_bone_global_rest(_id["foot_l" if s>0 else "foot_r"]).origin
	var b:=Basis(Vector3.UP,yaw)
	return Transform3D(b*Basis(Vector3.UP,s*(.12+.16*look.get("toes",.5))),bones.global_position+b*Vector3(f.x+.012*s,f.y,f.z-.012*s-_back.get(s,0.))*big)

func _foot_work(dt:float):
	for s in [1,-1]:
		if not planted.has(s):
			# where the foot is now, and from there it is set down properly
			var f:Transform3D=bones.global_transform*bones.get_bone_global_pose(_id["foot_l" if s>0 else "foot_r"])
			var h:=_home(s,global_rotation.y)
			var from:=Transform3D(h.basis,Vector3(f.origin.x,h.origin.y,f.origin.z))
			planted[s]={"at":from,"from":from,"yaw":global_rotation.y,"was":global_rotation.y,"to":global_rotation.y,"u":1.}
			if from.origin.distance_to(h.origin)>.05:steps_.append([s,global_rotation.y])
	var moving_:=0
	for s in [1,-1]:
		if planted[s].u<1.:moving_=s
	_wait-=dt
	if moving_==0 and not steps_.is_empty() and _wait<=0.:
		var q:Array=steps_.pop_front()
		var p:Dictionary=planted[q[0]]
		p.from=p.at
		p.was=p.yaw
		p.to=p.yaw+angle_difference(p.yaw,q[1])
		p.u=0.
		moving_=q[0]
	if moving_!=0:
		var p:Dictionary=planted[moving_]
		var before:float=p.u
		p.u=minf(1.,p.u+dt*_hurry/(.46+.10*absf(p.to-p.was)))
		# first the weight leaves it, then it goes
		var e:=smoothstep(.20,.94,p.u)
		p.yaw=lerpf(p.was,p.to,e)
		var h:=_home(moving_,p.yaw)
		var start:=_home(moving_,p.was)
		h.origin+=(p.from.origin-start.origin)*(1.-e)
		var up:=sin(PI*clampf((p.u-.20)/.74,0.,1.))
		h.origin.y+=(.035+.02*absf(p.to-p.was))*up
		h.origin+=h.basis*Vector3(moving_*.022*up,0,0)
		h.basis=h.basis*Basis(Vector3.RIGHT,.30*up*(1.-e*1.5))
		p.at=h
		if before<.94 and p.u>=.94:stepped=true
	_hop=move_toward(_hop,1. if moving_!=0 else 0.,dt*5.*_hurry)
	_over=lerpf(_over,-moving_*.042,1.-exp(-dt*8.*_hurry))
	var mean:float=(planted[1].yaw+planted[-1].yaw)*.5
	var was:=rotation.y
	rotation.y+=angle_difference(global_rotation.y,mean)*(1.-exp(-dt*(13.*_hurry if _way==0. else 7.5)))
	_spin=lerpf(_spin,angle_difference(was,rotation.y)/maxf(dt,.001),1.-exp(-dt*10.)) if dt>0. else _spin

func _gaze(dt:float):
	var want:=Vector2.ZERO
	if watch!=null:
		# They notice a moment later, each in their own time.
		_seen=watch if _seen==null else (_seen as Vector3).lerp(watch,1.-exp(-dt*9.))
		var h:Transform3D=bones.global_transform*bones.get_bone_global_pose(_id.spine_03)
		var d:Vector3=global_basis.orthonormalized().inverse()*((_seen as Vector3)-head())
		want=Vector2(atan2(d.x,d.z),atan2(d.y,Vector2(d.x,d.z).length()))*heed
		want.y=clampf(want.y,-.9,.7)
	else:_seen=null
	# Turning round, the head goes ahead of the body, and the same way round as it.
	var round_:bool=pose=="stand" and not steps_.is_empty() and watch!=null
	if round_ and _way!=0. and absf(want.x)>1.9:want.x=absf(want.x)*_way
	var turn:=clampf(want.x,-1.95,1.95) if not round_ else clampf(want.x,-1.25,1.25)
	var fast:=clampf(_hurry*1.25,1.,2.6) if round_ else 1.
	_chest=lerpf(_chest,clampf(turn*.30,-.50,.50) if absf(turn)>.35 else 0.,1.-exp(-dt*(1.9 if not round_ else 3.4*fast)))
	var goal:=Vector2(clampf(turn-_chest,-1.25,1.25),want.y)
	var swung:=0. if _yaw_was==INF else angle_difference(_yaw_was,global_rotation.y)
	_yaw_was=global_rotation.y
	if absf(swung)<.5 and (watch!=null or pose=="stand" and not steps_.is_empty()):
		_late.x=clampf(_late.x-swung,-1.25,1.25)
		_head.x=clampf(_head.x-swung,-1.25,1.25)
	_late=_late.lerp(goal,1.-exp(-dt*lerpf(7.,3.2,_lag*2.)*fast))
	_head=_head.lerp(_late,1.-exp(-dt*6.5*fast))
	if t>_next_dart:
		_next_dart=t+odds.randf_range(1.6,5.)
		_dart=Vector2.ZERO if watch!=null else Vector2(odds.randfn(0.,.30),odds.randfn(-.05,.09))*look.get("restless",1.)
	_wander=_wander.lerp(_dart if watch==null else Vector2.ZERO,1.-exp(-dt*3.4))
	_head+=_wander*(1.-exp(-dt*6.5))
	var part:=1.09
	# The head is held level whatever the back does; the clip only stirs it.
	var on:=lerpf(.6,1.,heed if watch!=null else clampf(_head.length()*4.,0.,1.))*(0. if clip in FREE else 1.)
	_turn("neck_01",Vector3(-_head.y*.35+nod.x*.4,_head.x*.42+nod.y*.4,nod.z*.4-_head.x*.03))
	var h:int=_id.Head
	var body:=Basis(Vector3.UP,_chest)
	var level:=body*Basis.from_euler(Vector3(-_head.y*.9*part+nod.x,_head.x*.92*part+nod.y,nod.z-_head.x*.08))*bones.get_bone_global_rest(h).basis.orthonormalized()
	var under:=bones.get_bone_global_pose(bones.get_bone_parent(h)).basis.orthonormalized()
	bones.set_bone_pose_rotation(h,bones.get_bone_pose_rotation(h).slerp((under.inverse()*level).get_rotation_quaternion(),on))

## Fingers take time. The thumb sets off first and arrives last, the middle joints go ahead of the knuckles and the tips.
var _shut:={}                                 # side: [the middle joints, the others], each index to thumb
func _close(side:int,dt:float):
	var plan:Dictionary=hands[side]
	if not plan.has("grip"):return
	var to:Array=plan.get("curl",[])
	if to.is_empty():to=[plan.grip*.95,plan.grip,plan.grip*1.03,plan.grip*1.07,plan.grip]
	var w:float=plan.get("w",1.)
	if not _shut.has(side):_shut[side]=[to.duplicate(),to.duplicate(),w] if w>.98 else [[.28,.34,.40,.44,.5],[.28,.34,.40,.44,.5],w]
	var q:Array=_shut[side]
	if w<.98 and w>q[2]-.0001:to=Acts.open_for(to,w)
	q[2]=w
	for i in 5:
		q[0][i]=lerpf(q[0][i],to[i],1.-exp(-dt*[27.,30.,27.,24.,17.][i]))
		q[1][i]=lerpf(q[1][i],q[0][i],1.-exp(-dt*24.))

## Two bones to a point: a hand on something, a foot on something. The clip keeps the rest.
func _limb(part:Array,side:int,plan:Dictionary,pole:Vector3):
	var w:float=plan.get("w",1.)
	if w<=.001:return
	var s:="l" if side>0 else "r"
	var ids:=[_id[part[0]+s],_id[part[1]+s],_id[part[2]+s]]
	var inv:=bones.global_transform.affine_inverse()
	var a:=bones.get_bone_global_pose(ids[0])
	var e:=bones.get_bone_global_pose(ids[1])
	var h:=bones.get_bone_global_pose(ids[2])
	var goal:Transform3D=inv*(global_transform*(plan.local as Transform3D) if plan.has("local") else plan.at as Transform3D)
	var to:=h.origin.lerp(goal.origin,w)
	var l1:=a.origin.distance_to(e.origin)
	var l2:=e.origin.distance_to(h.origin)
	var d:=to-a.origin
	var far:=clampf(d.length(),absf(l1-l2)+.01,l1+l2-.003)
	d=d.normalized()
	var p:Vector3=plan.get("pole",pole)
	var out:=((e.origin-a.origin).lerp(p*.4,.75*w)).slide(d).normalized()
	var along:=(l1*l1-l2*l2+far*far)/(2.*far)
	var knee:=a.origin+d*along+out*sqrt(maxf(0.,l1*l1-along*along))
	_aim(ids[0],e.origin-a.origin,knee-a.origin)
	e=bones.get_bone_global_pose(ids[1])
	h=bones.get_bone_global_pose(ids[2])
	_aim(ids[1],h.origin-e.origin,a.origin+d*far-e.origin)
	if plan.get("turn",true):
		h=bones.get_bone_global_pose(ids[2])
		var parent:=bones.get_bone_global_pose(bones.get_bone_parent(ids[2])).basis.orthonormalized()
		var want:Quaternion=(parent.inverse()*goal.basis.orthonormalized()*Basis(HAND_L if side>0 else HAND_R) if part[2]=="hand_" else parent.inverse()*goal.basis.orthonormalized()*bones.get_bone_global_rest(ids[2]).basis.orthonormalized()).get_rotation_quaternion()
		bones.set_bone_pose_rotation(ids[2],bones.get_bone_pose_rotation(ids[2]).slerp(want,w))
	if part[2]=="hand_" and plan.has("grip"):_grip(s,plan.grip*w,w,_shut[side][0] if _shut.has(side) else plan.get("curl",[]),_shut[side][1] if _shut.has(side) else [])

## A hand's target: -Z along the fingers, +Y out of the back of the hand.
static var HAND_L:=Quaternion.IDENTITY
static var HAND_R:=Quaternion.IDENTITY
func _hand_frames():
	for s in ["l","r"]:
		var g:=bones.get_bone_global_rest(_id["hand_"+s])
		var tips:Vector3=(bones.get_bone_global_rest(_id["middle_01_"+s]).origin-g.origin).normalized()
		var up:=Vector3.UP.slide(tips).normalized()
		var mine:=Basis(up.cross(-tips),up,-tips)
		if s=="l":HAND_L=(mine.inverse()*g.basis.orthonormalized()).get_rotation_quaternion()
		else:HAND_R=(mine.inverse()*g.basis.orthonormalized()).get_rotation_quaternion()

func _aim(i:int,from:Vector3,to:Vector3):
	var q:=Quaternion(from.normalized(),to.normalized())
	var g:=bones.get_bone_global_pose(i).basis.orthonormalized()
	bones.set_bone_pose_rotation(i,(bones.get_bone_pose_rotation(i)*(g.inverse()*Basis(q)*g).get_rotation_quaternion()).normalized())

## curl: each finger by itself, index to thumb. 0 straight, 1 closed.
func _grip(s:String,much:float,w:float,curl:=[],late:=[]):
	# What never changes about each joint is looked up once: twenty people have three hundred of them, sixty times a second.
	if not _joints.has(s):
		var all:=[]
		for n in 5:
			var f:String=["index","middle","ring","pinky","thumb"][n]
			for k in [1,2,3]:
				var i:int=_id["%s_0%d_%s"%[f,k,s]]
				var way:float=-1. if s=="l" else 1.
				all.append([i,bones.get_bone_rest(i).basis.get_rotation_quaternion(),bones.get_bone_global_rest(i).basis.orthonormalized().inverse()*(Vector3(0,way,0) if f=="thumb" else Vector3(0,0,way)),
					[.0,.25,.45,.5][k] if f=="thumb" else [.0,1.15,1.35,.9][k],k==2])
		_joints[s]=all
	var at:=0
	for q in _joints[s]:
		var n:=at/3
		at+=1
		if not curl.is_empty():much=curl[n]*w
		var bend:float=q[3]*(much if late.is_empty() or q[4] else late[n]*w)
		var to:Quaternion=q[1]*Quaternion(q[2],bend)
		bones.set_bone_pose_rotation(q[0],to if w>=1. else bones.get_bone_pose_rotation(q[0]).slerp(to,w))
var _joints:={}                               # "l", "r" -> [[bone, at rest, the axis it bends about, how far, the middle one]]
