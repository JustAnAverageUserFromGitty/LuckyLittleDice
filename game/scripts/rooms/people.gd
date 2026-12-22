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
const SKIN:=preload("res://scripts/rooms/people_skin.gdshader")
const CLOTH:=preload("res://scripts/rooms/people_cloth.gdshader")
const HAIR:=preload("res://scripts/rooms/people_hair.gdshader")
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
var stepped:=false                            # a foot has just come down: for the sound

static func _clips(hip:float)->AnimationLibrary:
	var key:=snappedf(hip,.01)
	if libraries.has(key):return libraries[key]
	var scene:Node=load(LIB).instantiate()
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
	libraries[key]=out
	return out

func make(who:String,how:={}):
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

const EXTRA:={"man_tee":["m",.55,0.],"man_shirt":["m",.25,.8],"man_still":["m",.35,0.],"man_jog":["m",.8,0.],"man_coat":["m",.15,.35],"man_gown":["m",.7,1.],"woman_blouse":["f",0.,0.],"woman_dress":["f",0.,0.],"woman_scrubs":["f",0.,0.],"woman_old":["f",0.,1.],"boy":["m",0.,0.],"girl":["m",0.,0.]}

func _cloth(tone,weave:=0,how:={})->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=CLOTH
	m.set_shader_parameter("tone",Color(tone))
	m.set_shader_parameter("weave",weave)
	for k in how:m.set_shader_parameter(k,how[k])
	return m

func _dress(scene:Node,who:String):
	var hair:=Color(look.get("hair","#2a1b11"))
	for m in scene.find_children("*","MeshInstance3D",true,false):
		var kind:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else str(m.name)
		var mat:Material
		match kind:
			"skin":
				var s:=ShaderMaterial.new()
				s.shader=SKIN
				var woman:bool=EXTRA[who][0]=="f"
				var how:={"tone":Color(look.get("skin","#c99a7c")),"hair":hair,"pale":look.get("pale",0.),"scalp":look.get("scalp",.3 if who in ["man_shirt","man_gown"] else 1.),"eye":Vector3(.033,1.574,.122),"brow_line":.062 if woman else .064}
				for k in how:s.set_shader_parameter(k,how[k])
				mat=s
			"hair":
				var s:=ShaderMaterial.new()
				s.shader=HAIR
				s.set_shader_parameter("tone",hair)
				s.set_shader_parameter("grey",look.get("grey",EXTRA[who][2]*.7))
				mat=s
			"bottom":mat=_cloth(look.get("bottom","#33445c"),look.get("bottom_weave",2),look.get("bottom_how",{}))
			"shoes":mat=_cloth(look.get("shoes","#3a2a20"),4)
			"coat","coat_tail":mat=_cloth(look.get("coat","#d9dcda"),1)
			"skirt":mat=_cloth(look.get("top","#6e8494"),look.get("weave",0),look.get("top_how",{}))
			_:mat=_cloth(look.get("top","#6e8494"),look.get("weave",0),look.get("top_how",{}))
		m.material_override=mat
		m.extra_cull_margin=.6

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
		for i in 61:
			player.seek(a.length*i/60.,true)
			var now:=[bones.get_bone_global_pose(_id.ball_l).origin,bones.get_bone_global_pose(_id.ball_r).origin]
			if i>0:
				var k:=0 if now[0].y+was[0].y<now[1].y+was[1].y else 1
				var v:float=(was[k].z-now[k].z)/(a.length/60.)
				if v>.1:
					sum+=v
					n+=1
			was=now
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
		play(look.get("walk",what) if _speed<2. else what,.28,1.)
		var quick:=velocity/maxf(pace(clip),.1)
		if what in RUNS:
			# Slow running is short steps, not slow ones: three and more in a second from the first one on.
			player.speed_scale=clampf(quick,1.02 if what=="Sprint" else .92,1.17)
			_stride=quick/player.speed_scale
		else:player.speed_scale=quick
	elif clip in ["Walk","Walk_Formal","Jog_Fwd","Sprint"]:play(look.get("rest","Idle"),.45)

func head()->Vector3:return bones.global_transform*bones.get_bone_global_pose(_id.Head)*Vector3(0,.07,.09)

func step(dt:float,moving:=true):
	t+=dt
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
	if _go>.01:_run()
	elif brace>.01:_arms((_back.get(-1,0.)-_back.get(1,0.))*2.6,brace*.85)
	_gaze(dt)
	# A raised arm takes its shoulder with it, up and forward.
	for side in reach:_turn("clavicle_l" if side>0 else "clavicle_r",Vector3(0,-.20*side,.17*side)*reach[side])
	for side in feet:_limb(["thigh_","calf_","foot_"],side,feet[side],Vector3(.12*side,0,1))
	for side in hands:_limb(["upperarm_","lowerarm_","hand_"],side,hands[side],Vector3(.55*side,-1.,-.35))

## A turn on top of the clip, about the person's own axes (x forward and down, y left, z towards their right shoulder).
func _turn(bone:String,r:Vector3):
	if r.is_zero_approx():return
	var i:int=_id[bone]
	var g:=bones.get_bone_global_pose(i).basis.orthonormalized()
	bones.set_bone_pose_rotation(i,(bones.get_bone_pose_rotation(i)*(g.inverse()*Basis.from_euler(r)*g).get_rotation_quaternion()).normalized())

## Sit: at a place (world, where the hips are), looking along yaw. "chair": feet on the floor below. "floor": legs in front.
func sit(kind:String,hips:Vector3,yaw:float,floor_y:=0.,how:={}):
	pose=kind
	seat=hips
	turning=false
	velocity=0.
	there=true
	rotation.y=yaw
	global_position=Vector3(hips.x,floor_y,hips.z)
	play("Idle",0.)
	_still=1.
	var b:=Basis(Vector3.UP,yaw)
	var k:float=look.get("size",1.)*bones.get_bone_global_rest(_id.pelvis).origin.y/.92
	for s in [1,-1]:
		if kind=="floor":
			var cross:bool=how.get("cross",false)
			feet[s]={"at":Transform3D(b*Basis(Vector3.UP,s*(.9 if cross else .22))*Basis(Vector3.RIGHT,.0 if cross else -.35),Vector3(hips.x,floor_y+.075,hips.z)+b*Vector3(s*(-.06 if cross else .17),0,(.36 if cross else .62)*k)),"pole":Vector3(s*(1.3 if cross else .3),1.,.2)}
			hands[s]={"at":Transform3D(b*Basis(Vector3.UP,PI-s*.25)*Basis(Vector3.RIGHT,-.35),hips+b*Vector3(s*(.23 if cross else .16),(.13 if cross else .24)*k,(.27 if cross else .30)*k)),"grip":.35,"pole":Vector3(.8*s,-.5,-.5)}
		else:
			feet[s]={"at":Transform3D(b*Basis(Vector3.UP,s*.16),Vector3(hips.x,floor_y+.075,hips.z)+b*Vector3(s*.12,0,.40*k)),"pole":Vector3(s*.16,.5,1.)}
			hands[s]={"at":Transform3D(b*Basis(Vector3.UP,PI+s*.18)*Basis(Vector3.RIGHT,-.10),hips+b*Vector3(s*.13,.135*k,.27*k)),"grip":.30,"pole":Vector3(.8*s,-.5,-.5)}

func rise():
	pose="stand"
	turning=true
	feet.clear()
	hands.clear()
	planted.clear()

## Running, on top of the clip. Its arms never came in front of him and stood out to the sides, its hips went up and down by
## fifteen centimetres and never turned, and it leaned by the same 34 degrees at any speed.
## What people do: docs/core/Claude-running-notes.md
func _run():
	var tall:=bones.get_bone_global_rest(_id.pelvis).origin.y/1.038
	var hard:=clampf(_push/7.6,0.,1.)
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
	var at:=Vector3(hip.x,lerpf(hip.y,(.985+(hip.y/tall-.985)*.5-.055*hard)*tall,_go),hip.z)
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
		var goal:=Vector3(f.origin.x*lerpf(1.,.72,_go),f.origin.y-.02*on*_go*tall,lerpf(f.origin.z,hip.z+z,_go))
		_limb(["thigh_","calf_","foot_"],s,{"at":bones.global_transform*Transform3D(f.basis,goal),"turn":false,"pole":Vector3(.05*s,0,1)},Vector3.FORWARD)
		var i:int=_id["foot_l" if s>0 else "foot_r"]
		var over:=bones.get_bone_global_pose(bones.get_bone_parent(i)).basis.orthonormalized()
		bones.set_bone_pose_rotation(i,(over.inverse()*f.basis.orthonormalized()).get_rotation_quaternion())
	_arms(_swing,_go)

## Arms go against the legs, from the shoulder: the fist up to the chin in front, the elbow up behind, close to the body.
func _arms(leg:float,w:float):
	var hip:=bones.get_bone_global_pose(_id.pelvis).origin
	var chest:=bones.get_bone_global_pose(_id.neck_01).origin
	var up:=(chest-hip).normalized()
	var front:=Vector3.BACK.slide(up).normalized()
	for s in [1,-1]:
		if hands.has(s):continue
		var n:="l" if s>0 else "r"
		var fore:float=clampf(-leg*s,-1.,1.)
		var a:=-.14+.80*fore
		var bend:=deg_to_rad(180.-(94.-19.*fore-8.*fore*fore))
		var out:=Vector3(s,0,0)
		var one:=(-up*cos(a)+front*sin(a)+out*(.24-.06*fore)).normalized()
		var two:=(-up*cos(a+bend)+front*sin(a+bend)-out*(.16+.20*maxf(fore,0.))).normalized()
		for q in [["upperarm_","lowerarm_",one],["lowerarm_","hand_",two]]:
			var from:=(bones.get_bone_global_pose(_id[q[1]+n]).origin-bones.get_bone_global_pose(_id[q[0]+n]).origin).normalized()
			_aim(_id[q[0]+n],from,from.slerp(q[2],w) if from.dot(q[2])>-.98 else q[2])
		_grip(n,.7,w,[.62,.70,.76,.80,1.75])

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
		g=rest+Vector3(.020*_weight+_over,-.0022-.0015*absf(_weight)-.0065*_hop*clampf(_hurry,1.,2.5)-.085*brace,.004+.075*brace)
	else:
		g=w.affine_inverse()*seat
	bones.set_bone_pose_position(_id.pelvis,bones.get_bone_pose_position(_id.pelvis).lerp(up.affine_inverse()*g,_still))
	if pose!="stand":return
	_turn("pelvis",Vector3(0,0,.022*_weight*_still))
	_turn("spine_01",Vector3(0,0,-.030*_weight*_still))
	if brace>0.:
		for q in [["pelvis",.26],["spine_01",.17],["spine_02",.13],["spine_03",.08]]:_turn(q[0],Vector3(q[1]*brace*_still,0,0))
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
	if part[2]=="hand_" and plan.has("grip"):_grip(s,plan.grip*w,w,plan.get("curl",[]))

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
func _grip(s:String,much:float,w:float,curl:=[]):
	for n in 5:
		var f:String=["index","middle","ring","pinky","thumb"][n]
		if not curl.is_empty():much=curl[n]*w
		for k in [1,2,3]:
			var i:int=_id["%s_0%d_%s"%[f,k,s]]
			var rest:=bones.get_bone_rest(i).basis.get_rotation_quaternion()
			var g:=bones.get_bone_global_rest(i).basis.orthonormalized()
			var axis:=Vector3(0,0,-1. if s=="l" else 1.)
			var bend:float=([.0,1.15,1.35,.9][k] if f!="thumb" else [.0,.25,.45,.5][k])*much
			if f=="thumb":axis=Vector3(0,(-1. if s=="l" else 1.),0)
			bones.set_bone_pose_rotation(i,bones.get_bone_pose_rotation(i).slerp(rest*Quaternion(g.inverse()*axis,bend),w))
