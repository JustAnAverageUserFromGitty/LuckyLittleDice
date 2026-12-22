extends RefCounted
## What it is like to carry the camera of a 3D room on one's own head. room.gd runs it once a frame, after the room has moved.
##   the picture smears while he turns, as far as the shutter is open (from what the camera really did, scripted or not)
##   his collar and jacket are heard when he looks round, dull, from just below his ears
##   what he looks at comes forward; what is behind him is quieter and loses its edge
##   shiver(k)   the hands, neck and jaw of somebody very afraid. Add it to the camera. flinch() jerks back once
##   near_eye    0..1: something is in front of his eye. Everything behind it goes a little soft; the thing itself is the camera's depth of field
## All of it scales with the camera movement setting, and is off in the gentle version.
const SHUTTER:=.008                          # seconds. In the user's footage it is .001 to .008: what is far away stays sharp in a turn
var was:=Basis.IDENTITY
var known:=false
var smear:=Vector2.ZERO
var turned:=0.
var last_rustle:=-9.
var ears:=[]
var sizes:={}
var near_eye:=0.
var hunt:=Vector2.ZERO                       # its exposure and its white, which it is always looking for
var upset:=0.
var near_:=0.
var flinched:=-9.
var side:=1.
var tense:=0.
var most:=0.                                 # for the tests: the longest smear, and how often the cloth was heard
var rustles:=0
var rng:=RandomNumberGenerator.new()

func hears(node:Node):
	if node is AudioStreamPlayer3D:ears.append(node)

func frame(room,dt:float):
	if dt<=0.:return
	var cam:Camera3D=room.cam
	var much:float=room._walk_motion()
	var b:=cam.global_basis.orthonormalized()
	var fast:=Vector2.ZERO
	if known:
		var v:Vector3=was.inverse()*(-b.z)
		if v.z<-.80:                          # further than that in one frame is a cut
			fast=Vector2(atan2(v.x,-v.z),atan2(v.y,-v.z))/dt
	was=b
	known=true
	var tall:=deg_to_rad(cam.fov)
	var wide:=2.*atan(tan(tall*.5)*16./9.)
	var goal:=(Vector2(fast.x/wide,-fast.y/tall)*SHUTTER*much).limit_length(.012)
	smear=smear.lerp(goal,1.-exp(-dt*38.))
	most=maxf(most,smear.length())
	near_=lerpf(near_,near_eye,1.-exp(-dt*(9. if near_eye>near_ else 3.)))
	var twin:=near_*much
	if room.lens.material is ShaderMaterial:
		var m:ShaderMaterial=room.lens.material
		m.set_shader_parameter("swing",smear if smear.length()>.0006 else Vector2.ZERO)
		m.set_shader_parameter("blear",.0014*twin)
		# Turned quickly, it has lost its light for a moment: too bright, and then it finds it again. No flash: a tenth, over half a second.
		upset=maxf(move_toward(upset,0.,dt*1.5),clampf(smear.length()*70.,0.,1.))
		hunt=hunt.lerp(Vector2(.10*upset+.016*sin(room.t*.71),.030*sin(room.t*.23)+.018*sin(room.t*.61+1.)+.035*upset)*much,1.-exp(-dt*3.2))
		m.set_shader_parameter("hunt",hunt)
	_cloth(room,fast.length(),dt)
	_ears(cam,much)

func _cloth(room,rate:float,dt:float):
	if room.hushed() or room.exiting>=0 or room.t<.8:return
	turned=maxf(0.,turned-dt*.35)+rate*dt
	# A slow look is silent. A quick one, or a long one, drags the collar along.
	if rate>1.15 and turned>.32 and room.t-last_rustle>.30+rng.randf()*.16:
		last_rustle=room.t
		turned=0.
		rustles+=1
		room._mine=true
		var loud:=lerpf(-7.,2.5,clampf((rate-1.15)/4.5,0.,1.))
		room._at(load("res://audio/foley/%s%d.wav"%["cloth" if rng.randf()<.7 else "rustle",rng.randi()%6]),room.cam.global_position-Vector3.UP*.16+room.cam.global_basis.z*.05,loud,rng.randf_range(.70,.84))
		room._mine=false

func _ears(cam:Camera3D,_much:float):
	var fwd:=-cam.global_basis.z
	for i in range(ears.size()-1,-1,-1):
		var p=ears[i]
		if not is_instance_valid(p):
			ears.remove_at(i)
			continue
		if not p.is_inside_tree() or not p.playing:continue
		if not sizes.has(p.get_instance_id()):sizes[p.get_instance_id()]=[p.unit_size,p.unit_size]
		var s:Array=sizes[p.get_instance_id()]
		# somebody else has changed it: that is the new size
		if absf(p.unit_size-s[1])>.001:s[0]=p.unit_size
		var d:Vector3=p.global_position-cam.global_position
		var far:=d.length()
		var k:=0. if far<.7 else fwd.dot(d/far)*smoothstep(.7,2.2,far)
		s[1]=s[0]*(1.+.42*maxf(k,0.)*maxf(k,0.)-.40*maxf(-k,0.))
		p.unit_size=s[1]
	if sizes.size()>300:sizes.clear()

func flinch(now:float):
	flinched=now
	side=-1. if rng.randf()<.5 else 1.

## x, y, z: extra pitch, yaw and roll. Eight to eleven times a second, never even, over a slower sway; and the flinch on top.
func shiver(t:float,k:float)->Vector3:
	var gust:=.55+.45*sin(t*1.9)*sin(t*3.1+.6)
	var a:=.0105*k*gust
	var f:=t-flinched
	var jerk:=(smoothstep(0.,.05,f)*exp(-maxf(f-.05,0.)*7.))*k if f>=0. and f<1.4 else 0.
	return Vector3(a*(sin(t*TAU*8.7)+.6*sin(t*TAU*11.3+1.))+.007*k*sin(t*2.7)+.055*jerk,
		a*.8*(sin(t*TAU*9.4+2.)+.5*sin(t*TAU*7.1))+.008*k*sin(t*1.9+1.)+.045*jerk*side,
		a*.7*sin(t*TAU*8.1+.5)+.035*jerk*side)
func back(t:float)->float:                    # metres his head has gone back
	var f:=t-flinched
	return smoothstep(0.,.06,f)*exp(-maxf(f-.06,0.)*3.2)*.035 if f>=0. and f<2. else 0.
