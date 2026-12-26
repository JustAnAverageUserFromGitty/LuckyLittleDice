extends RefCounted
## F065. What was under the cover has got up, and it still has the cover on. It sees nothing. It knocks, and then it stands there and listens.
##   It walks to where it heard something: his step, or a block he has thrown into the other corner.
##   Whoever stands quite still has it before his face for a moment, and hears it draw in breath. Then it goes on.
const BEND:=Vector3(-1.60,0,1.00)                 # past the foot of the bed
const CORNER:=Vector3(-1.75,0,3.55)               # past the foot of the bed at the other end
const ROUND:=[Vector3(-1.45,0,1.15),Vector3(-1.75,0,2.35),Vector3(-1.45,0,3.70),Vector3(-1.85,0,5.70),Vector3(-3.30,0,4.90),Vector3(-5.00,0,4.60),Vector3(-3.10,0,6.10),Vector3(-1.40,0,4.70)]
var r
var node:MeshInstance3D
var mat:=ShaderMaterial.new()
var bare:=ShaderMaterial.new()                    # its legs, from the knee down
var body:Resource
var frame_:=0
var at:=Vector3(-1.70,0,2.35)
var yaw:=0.
var up:=false                                     # it is on its feet
var goal=null
var next:=0
var pace:=0.
var tread:=0.
var foot:=0
var ear:=0.                                       # which way its head goes, against its shoulders
var suck:=0.
var sniffs:=-99.
var cool:=0.
var rush:=-1.
var rush_from:=Vector3.ZERO
var bent:=0.
var lit:SpotLight3D

func _init(room):
	r=room
	node=r.cover
	body=load("res://assets/people/shroud/shroud.res")
	var clips:Dictionary=body.get_meta("clips")
	for part in ["cover","legs"]:
		var d:Dictionary=body.get_meta(part)
		var m:=mat if part=="cover" else bare
		var n:=node
		if part=="legs":
			n=MeshInstance3D.new()
			node.add_child(n)
		n.mesh=d.mesh
		n.material_override=m
		m.shader=preload("res://scripts/rooms/bedcover.gdshader")
		m.set_shader_parameter("at",d.at)
		m.set_shader_parameter("side",d.side)
		m.set_shader_parameter("points",d.points)
		for c in [["bend","bends"],["walk","walks"],["rush","throws"]]:
			m.set_shader_parameter(c[1],Vector2i(int(clips[c[0]][0]),int(clips[c[0]][1])))
	bare.set_shader_parameter("skin",true)
	bare.set_shader_parameter("whole",1.)
	mat.set_shader_parameter("tone",load("res://assets/ph/poly_wool_herringbone/poly_wool_herringbone_diff_2k.jpg"))
	mat.set_shader_parameter("weave",load("res://assets/ph/poly_wool_herringbone/poly_wool_herringbone_nor_gl_2k.jpg"))
	_pose(0.,0.,0.,0.)
	# A car turns round in the street, and its lamps come in past the curtain.
	lit=SpotLight3D.new()
	r.view.add_child(lit)
	lit.light_color=Color("ffe6bd")
	lit.spot_range=11.
	lit.spot_angle=30.
	lit.spot_angle_attenuation=.6
	lit.shadow_enabled=true
	lit.shadow_blur=1.4
	lit.light_energy=0.
	lit.hide()

func gap()->float:return Vector2(at.x-r.cam.position.x,at.z-r.cam.position.z).length()
func face()->Vector3:return at+Basis(Vector3.UP,yaw)*own_face()
func own_face()->Vector3:return (body.get_meta("face") as PackedVector3Array)[frame_]

## How it stands: walking, where in the pair of steps, bent down, thrown forward.
func _pose(going:float,stride:float,low:float,rush_:float):
	var clips:Dictionary=body.get_meta("clips")
	var c:Array=clips.rush if rush_>.001 else clips.bend if low>going else clips.walk if going>.3 else clips.stand
	var k:=rush_ if rush_>.001 else low if low>going else fposmod(stride,1.)
	frame_=int(c[0])+clampi(int(k*(float(c[1])-1.)),0,int(c[1])-1)
	for m in [mat,bare]:
		m.set_shader_parameter("going",going)
		m.set_shader_parameter("stride",fposmod(stride,1.))
		m.set_shader_parameter("bent",low)
		m.set_shader_parameter("rush",rush_)
	mat.set_shader_parameter("mouth",(body.get_meta("mouth") as PackedVector3Array)[frame_])
	mat.set_shader_parameter("ahead",(body.get_meta("ahead") as PackedVector3Array)[frame_])

## It gets up behind his back. All he hears is the cover, and then a car comes by.
func rise():
	r._at(load("res://audio/shock/sheet.wav"),r.BED,-3.,.86)
	r._later(.55,func():r.foley("creak",r.BED-Vector3(0,.3,0),-7.,.8))
	r._later(1.5,func():
		up=true
		r.under_it=0.
		r.duvet.hide()
		var d:Vector3=r.cam.position-at
		yaw=atan2(d.x,d.z)+PI*.62                 # not to him, yet
		_put()
		shows(1.)
		node.show()
		_sweep(2.9)
		r._at(load("res://audio/place/car_pass.wav"),Vector3(-6,.8,9),-6.,1.)
		r.shock.look(func():return at+Vector3(0,1.30,0),2.1))
	r._later(3.0,func():
		ear=.5
		r._at(load("res://audio/shock/ear_sniff.wav"),face(),-4.,.8)
		r.bearing.startle(.35))

func _sweep(secs:float):
	lit.show()
	r._move(secs,func(k):
		# In at the window, along the wall by the bathroom, over whoever is standing there, and out.
		lit.position=Vector3(lerpf(-3.5,-2.7,k),1.55,7.02)
		lit.look_at(Vector3(lerpf(-3.9,.9,smoothstep(0.,1.,k)),1.10,lerpf(.4,2.0,k)))
		lit.light_energy=(5. if not r.soft else 2.5)*pow(sin(PI*k),.6)
		if k>=1.:lit.hide())

## Something made a noise at p. `loud` is how much of it reached it.
func hears(p:Vector3,loud:float):
	if not up or rush>=0.:return
	if loud<.10:return
	goal=_on_floor(p)
	pace=maxf(pace,.05)
	cool=0.

func _on_floor(p:Vector3)->Vector3:
	if p.z>3.25:return Vector3(clampf(p.x,-5.40,-1.15),0,clampf(p.z,3.95 if p.x<-3.9 else 3.45,5.85 if p.x<-3.6 else 6.45))
	if p.x<-2.35:return Vector3(clampf(p.x,-3.30,-2.35),0,1.00)
	return Vector3(clampf(p.x,-2.05,-1.15),0,clampf(p.z,.90,3.25))

## 0 between the bed and the wall, 1 at the foot of the bed, 2 the rest of the room
func _part(p:Vector3)->int:return 2 if p.z>3.30 else 0 if p.x<-2.30 else 1

func _way(to_:Vector3)->Vector3:
	var a:=_part(at)
	var b:=_part(to_)
	if a==b:return to_
	if a==0:return BEND
	if a==2:
		if at.x<-2.10:return CORNER
		return BEND if b==0 else to_
	if b==0:return BEND if at.distance_to(BEND)>.22 and at.z>1.25 else to_
	return CORNER if to_.x<-2.10 else to_

func step(dt:float):
	if not up:return
	if rush>=0.:return _rushes(dt)
	var knocks:bool=r.t<r.knocks_to
	var near:=gap()
	var want:=0.
	var to_:Vector3=goal if goal!=null else ROUND[next]
	var me:=Vector3(r.cam.position.x,0,r.cam.position.z)
	if sniffs>r.t-2.7:
		_sniffing(dt,me)
	else:
		bent=move_toward(bent,0.,dt*1.2)
		cool-=dt
		if cool<=0. and not knocks:
			want=(.62 if r.heard>.62 else .46 if goal!=null else .30)*(1.+clampf((near-1.8)*.22,0.,.7))      # the room is long
			# It does not come round the bed to him unless it is sure.
			if near<.78 and r.t-sniffs>11. and r.job.is_empty():
				sniffs=r.t
				want=0.
				r.shock.look(func():return face(),1.0)
				r._later(.55,func():r._at(load("res://audio/shock/ear_sniff.wav"),face(),2.,.86))
			elif near<.70 and (to_-at).normalized().dot((me-at).normalized())>.2:
				want=0.
				goal=null
				next=(next+2)%ROUND.size()
				cool=.8
		var w:=_way(to_)
		var d:=w-at
		pace=move_toward(pace,want,dt*1.4)
		if d.length()>.03:
			var turn_:=angle_difference(yaw,atan2(d.x,d.z))
			yaw+=clampf(turn_,-1.7*dt,1.7*dt)*(1. if want>0. else 0.)
			if absf(turn_)<.9:at+=d.limit_length(pace*dt)
		if at.distance_to(to_)<.09:
			if goal==null:next=(next+1)%ROUND.size()
			goal=null
			cool=1.1 if r.heard<.3 else .4
	# Its head goes to where the last sound was, as far as a neck goes.
	var towards:Vector3=(goal if goal!=null else me if near<1.3 else to_)-at
	var by:=clampf(angle_difference(yaw,atan2(towards.x,towards.z)),-.85,.85) if not knocks else 0.
	ear=lerpf(ear,by,1.-exp(-dt*(3.2 if goal!=null else 1.4)))
	_walks(dt)
	_put()

## Right before him. It has no eyes. It draws in what there is of him.
func _sniffing(dt:float,me:Vector3):
	var u:float=r.t-sniffs
	pace=0.
	var d:=me-at
	yaw=lerp_angle(yaw,atan2(d.x,d.z),1.-exp(-dt*4.))
	bent=smoothstep(.2,1.,u)*(1.-smoothstep(2.1,2.7,u))
	suck=maxf(suck,smoothstep(.5,.9,u)*(1.-smoothstep(1.5,1.9,u))*1.6)
	if u+dt>=2.7:
		goal=null
		cool=.5
		# and away from him
		var far:=0.
		for i in ROUND.size():
			if ROUND[i].distance_to(me)>far:
				far=ROUND[i].distance_to(me)
				next=i

func _walks(dt:float):
	tread+=pace*dt/.46
	var f:=int(tread)
	if f!=foot:
		foot=f
		r._at(r.steps.pick("res://audio/steps/bare/"),at,-6.,.70)
		r._at(r.steps.pick("res://audio/foley/cloth"),at+Vector3(0,.3,0),-9.,.72)
		if f%5==0:r.foley("creak",at,-13.,.78)
	# When it stops, the foot that is in the air comes down first.
	walks_=move_toward(walks_,clampf(pace/.30,0.,1.),dt*2.6)
	suck=move_toward(suck,.35+.35*sin(r.t*1.5),dt*1.6)
	mat.set_shader_parameter("suck",suck)
	_pose(walks_,tread*.5,clampf(bent,0.,1.),0.)
	mat.set_shader_parameter("turn",ear)
	mat.set_shader_parameter("tilt",.24*smoothstep(.0,.6,r.heard)*(1. if ear>=0. else -1.)+.07*sin(r.t*.7))
var walks_:=0.

func _put():
	node.scale=Vector3.ONE
	node.transform=Transform3D(Basis(Vector3.UP,yaw),at)

## It knows. The last metre and a half are nothing.
func finds():
	rush=0.
	rush_from=at
	mat.set_shader_parameter("shake",1.)
	r._at(load("res://audio/shock/drag.wav"),at+Vector3(0,.6,0),2.,1.7)

func _rushes(dt:float):
	rush+=dt
	var f:=Vector3(-sin(r.yaw),0,-cos(r.yaw))
	var to_:=Vector3(r.cam.position.x,0,r.cam.position.z)
	var d:Vector3=(rush_from-to_)
	if d.length()<.05:d=f
	var stop:=to_+d.normalized()*.62                 # its face comes as near as his own hand
	at=rush_from.lerp(stop,pow(clampf(rush/.34,0.,1.),1.5))
	yaw=lerp_angle(yaw,atan2(-d.x,-d.z),1.-exp(-dt*22.))
	bent=smoothstep(.1,.36,rush)
	mat.set_shader_parameter("turn",0.)
	mat.set_shader_parameter("tilt",.12)
	mat.set_shader_parameter("suck",1.8)
	_pose(0.,0.,0.,clampf(rush/.40,.05,1.))
	_put()

## He comes to himself by the lamp, and it is at the other end of the room again.
func again():
	rush=-1.
	at=Vector3(-4.60,0,4.70)
	goal=null
	next=4
	cool=2.
	pace=0.
	bent=0.
	sniffs=r.t-6.
	mat.set_shader_parameter("shake",0.)
	_put()

## 1: the light falls on all of it. 0: on nothing but its face.
func shows(all:float):mat.set_shader_parameter("whole",all)

func off():
	up=false
	lit.hide()
	for q in ["turn","tilt","suck","shake"]:mat.set_shader_parameter(q,0.)
	_pose(0.,0.,0.,0.)
	node.scale=Vector3.ONE
	node.rotation=Vector3.ZERO
