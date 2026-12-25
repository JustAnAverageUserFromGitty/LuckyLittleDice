extends RefCounted
## F065. What was under the cover has got up, and it still has the cover on. It sees nothing. It knocks, and then it stands there and listens.
##   It walks to where it heard something: his step, or a block he has thrown into the other corner.
##   Whoever stands quite still has it before his face for a moment, and hears it draw in breath. Then it goes on.
const BEND:=Vector3(-1.60,0,1.00)                 # past the foot of the bed
const ROUND:=[Vector3(-1.45,0,1.15),Vector3(-1.75,0,2.35),Vector3(-1.30,0,3.10),Vector3(-1.95,0,3.05)]
const FACE:=Vector3(.02,1.58,.17)                  # its face, in its own space, when it stands
var r
var node:MeshInstance3D
var mat:=ShaderMaterial.new()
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
var lag:=Vector2.ZERO
var sniffs:=-99.
var cool:=0.
var rush:=-1.
var rush_from:=Vector3.ZERO
var bent:=0.
var lit:SpotLight3D
var feel:=Vector2.ZERO                            # a hand under the cloth, held out before it: right, left
var stoop:=.12

func _init(room):
	r=room
	node=r.cover
	mat.shader=preload("res://scripts/rooms/bedcover.gdshader")
	node.material_override=mat
	# A car turns round in the street, and its lamps come in past the curtain.
	lit=SpotLight3D.new()
	r.view.add_child(lit)
	lit.light_color=Color("ffe6bd")
	lit.spot_range=7.
	lit.spot_angle=30.
	lit.spot_angle_attenuation=.6
	lit.shadow_enabled=true
	lit.shadow_blur=1.4
	lit.light_energy=0.
	lit.hide()

func gap()->float:return Vector2(at.x-r.cam.position.x,at.z-r.cam.position.z).length()
func face()->Vector3:return at+Basis(Vector3.UP,yaw)*(FACE+Vector3(.02,-.07,.17)*bent)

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
		lit.position=Vector3(lerpf(-3.5,-2.7,k),1.55,3.52)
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
	if p.x<-2.35:return Vector3(clampf(p.x,-3.30,-2.35),0,1.00)
	return Vector3(clampf(p.x,-2.05,-1.15),0,clampf(p.z,.90,3.20))

func _way(to_:Vector3)->Vector3:
	var a:=at.x<-2.30
	var b:=to_.x<-2.30
	if a!=b and at.distance_to(BEND)>.22 and (a or at.z>1.25):return BEND
	return to_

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
			want=.62 if r.heard>.62 else .46 if goal!=null else .30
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
	var by:=clampf(angle_difference(yaw,atan2(towards.x,towards.z)),-1.05,1.05) if not knocks else 0.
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
	tread+=pace*dt/.42
	var f:=int(tread)
	if f!=foot:
		foot=f
		r._at(r.steps.pick("res://audio/steps/bare/"),at,-6.,.70)
		r._at(r.steps.pick("res://audio/foley/cloth"),at+Vector3(0,.3,0),-9.,.72)
		if f%5==0:r.foley("creak",at,-13.,.78)
	var going:=clampf(pace/.4,0.,1.)
	var k:=fposmod(tread,1.)
	var one:=sin(PI*k)*going
	mat.set_shader_parameter("knee",Vector2(one,0.) if f%2==0 else Vector2(0.,one))
	lag=lag.lerp(Vector2(.03*sin(PI*tread)*going,-.20*going),1.-exp(-dt*4.))
	mat.set_shader_parameter("drag",lag)
	suck=move_toward(suck,.35+.35*sin(r.t*1.5),dt*1.6)
	mat.set_shader_parameter("suck",suck)
	# It has no eyes. One hand goes ahead of it, and when it listens the hand stays where it is.
	var out:=going*(1. if goal!=null else .55)
	feel=feel.lerp(Vector2(out,.35*out)*(1.+.12*sin(r.t*2.1)),1.-exp(-dt*1.8))
	mat.set_shader_parameter("feel",feel*.34)
	stoop=lerpf(stoop,.12+.10*going+.16*smoothstep(0.,.7,r.heard),1.-exp(-dt*2.))
	mat.set_shader_parameter("stoop",lerpf(stoop,.80,clampf(bent,0.,1.)))
	mat.set_shader_parameter("turn",ear)
	mat.set_shader_parameter("tilt",.34*smoothstep(.0,.6,r.heard)*(1. if ear>=0. else -1.)+.10*sin(r.t*.7))

func _put():
	var sway:=.020*sin(PI*tread)*clampf(pace/.4,0.,1.)
	node.scale=Vector3.ONE
	node.transform=Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,.05*bent)*Basis(Vector3.BACK,sway),at+Vector3(0,.012*absf(sin(PI*tread))*clampf(pace/.4,0.,1.)-.01,0))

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
	mat.set_shader_parameter("tilt",.25)
	mat.set_shader_parameter("stoop",lerpf(.2,.62,bent))
	feel=feel.lerp(Vector2(1.,1.),1.-exp(-dt*14.))
	mat.set_shader_parameter("feel",feel*.26)
	mat.set_shader_parameter("suck",1.8)
	_put()

## He comes to himself by the lamp, and it is at the other end of the room again.
func again():
	rush=-1.
	at=Vector3(-1.30,0,3.10)
	goal=null
	next=3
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
	mat.set_shader_parameter("stoop",1.)
	mat.set_shader_parameter("feel",Vector2.ZERO)
	for q in ["turn","tilt","suck","shake"]:mat.set_shader_parameter(q,0.)
	mat.set_shader_parameter("knee",Vector2.ZERO)
	mat.set_shader_parameter("drag",Vector2.ZERO)
	node.scale=Vector3.ONE
	node.rotation=Vector3.ZERO
