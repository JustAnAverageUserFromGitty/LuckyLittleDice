extends "res://scripts/rooms/frights/own.gd"
## Fear of needles. Nobody walks behind him here and nothing falls over for nothing: it is always the needle, and it is always meant for him.
##   tray    a tray of instruments goes over behind him. There is no tray. One syringe lies there and spins, and stops with its point at him
##   roll    one comes spinning over the floor into what he sees, slower and slower, and it is he whom it points at. When he looks away and back, still
##   tip     he turns round, and the point is a finger's breadth from his eye. A third of a second
##   drops   somewhere behind him a drip drips, faster and faster, until it runs. It stops when he looks
##   wheels  a trolley full of steel, coming for him from behind. It stops at his back, or when he turns
##   snap    somebody pulls on a rubber glove, right at his ear
const K:=1.35
const NEAR_K:=2.1                            # the one before his eye
const SPIN:=2.7
var one:Node3D                               # +z is the way it points
var lamp:=OmniLight3D.new()
var spin:={}
var spot:=Vector3.ZERO
var from:=Vector3.ZERO
var side:=1.
var n:=0
var next:=0.
var stopped:=-1.
var wheels:AudioStreamPlayer3D

func names()->Array:return ["tray","roll","tip","drops","wheels","snap"]
func loud()->Array:return ["tray","tip"]
func shown()->Array:return ["tip"]

func _init(room):
	super(room)
	one=r.kit.node(r.view,Vector3(0,-40,0))
	r.kit.syringe(one,Vector3.ZERO,K)
	lamp.omni_range=1.3
	lamp.light_color=Color("dfe9e4")
	lamp.light_energy=0.
	lamp.shadow_enabled=false
	r.view.add_child(lamp)
	read(["night/clang_glass","ambience/kit_glass_break","gantry/clink0","gantry/clink1","gantry/clink2","gantry/slide","shaft/drip","trypano/trolley","trypano/stop","foley/rope_creak2","foley/rope_creak5","scopo/blind_snap"])

func begin():one.hide()

func may(kind:String)->bool:
	match kind:
		"tip":return absf(angle_difference(f.views[0][1],r.yaw))>1.15
		"roll":
			if not spin.is_empty() or r.pitch<-.75:return false
			side=[-1.,1.].pick_random()
			# It comes in where he sees floor, and stops nearer, so that he looks down after it.
			var low:=-minf(r.pitch,0.)
			var far:=clampf(r.eye/tan(deg_to_rad(20.)+low),1.6,3.9)
			var near_:=clampf(r.eye/tan(deg_to_rad(26.)+low),1.2,3.)
			for k in [1.,.8,.62]:
				spot=floor_(r.cam.position+ahead()*maxf(1.2,near_*k))
				from=floor_(r.cam.position+ahead()*far*k)+ahead().cross(Vector3.UP)*side*far*k*.5
				if open_(spot) and open_(from):return true
			return false
		"tray":return r.eye>1. and open_(floor_(r.cam.position-ahead()*1.5))
	return true

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

func _tray(u:float,_dt:float,first:bool):
	if first:
		var back:=ahead()*-1.
		spot=floor_(r.cam.position+back*1.5)
		jolt(1.)
		sound("night/clang_glass",spot+Vector3(0,.9,0),10.,.86)
		sound("ambience/kit_glass_break",spot,6.,1.12)
		for i in 5:at(.10+.13*i*i*.5,func():sound("gantry/clink%d"%(i%3),spot+Vector3(randf_range(-.4,.4),0,randf_range(-.4,.4)),2.-3.*i,1.3+.1*i))
		_spin(spot+back.cross(Vector3.UP)*.35,spot,.25,30.)
	f._over(3.4)

func _roll(u:float,_dt:float,first:bool):
	if first:
		sound("gantry/clink1",from,-7.,1.5)
		_spin(from,spot,.05,17.)
	f._over(SPIN+.8)

func _spin(from_:Vector3,to:Vector3,after:float,turns:float):
	one.scale=Vector3.ONE
	spin={"from":from_,"to":to,"at":r.t+after,"turns":turns,"aim":0.,"half":0,"gone":0.}
	r._at(load("res://audio/gantry/slide.wav"),to,-17.,1.7)

## It loses its turning evenly, as things do that lie on a floor. And it knows when it wants to stop.
func always(_dt:float):
	if spin.is_empty():return
	var u:float=r.t-spin.at
	one.visible=u>=0.
	if u<0.:return
	var p:Vector3=spin.from.lerp(spin.to,1.-pow(1.-clampf(u/1.5,0.,1.),2.))
	var me:Vector3=r.cam.position-p
	var aim:=atan2(me.x,me.z)
	var left:float=spin.turns*pow(1.-clampf(u/SPIN,0.,1.),2.)
	if u<SPIN:
		spin.aim=aim
		var half:=int(left/PI)
		if half!=spin.half:
			spin.half=half
			sound("shock/pin%d"%(half%4),p,-24.,1.4)
	elif off(p)>58.:
		spin.aim=aim                             # nobody saw it move
		spin.gone+=_dt
		if spin.gone>14. or me.length()>7.:
			spin={}
			one.hide()
			return
	one.global_transform=Transform3D(Basis(Vector3.UP,spin.aim+left),p+Vector3(0,.0245*K,0))

func _tip(u:float,_dt:float,first:bool):
	if first:
		spin={}
		side=[-1.,1.].pick_random()
		f._shock().strike("needle",3.)
	var here:=u<.42
	one.visible=here
	r.lens.material.set_shader_parameter("fault",.45*(1.-u/.5) if u<.5 else 0.)
	lamp.light_energy=.35 if here else 0.
	if here:
		# It is on its way to him, and it holds still where a hand would: not quite.
		var b:Basis=r.cam.global_basis
		var far:=lerpf(.42,.15,1.-pow(1.-clampf(u/.15,0.,1.),3.))
		var tip:Vector3=r.cam.global_position-b.z*far+b.x*(.010*side+.0012*sin(u*61.))-b.y*(.006+.0010*sin(u*47.))
		var back:Vector3=tip-b.z*.62+b.x*.30*side-b.y*.23
		var z:=(tip-back).normalized()
		one.global_transform=Transform3D(Basis.looking_at(-z,b.y).scaled(Vector3.ONE*NEAR_K/K),tip-z*r.kit.SYRINGE_TIP*NEAR_K)
		# Only the point is out of focus, as everywhere in here.
		var a:CameraAttributesPractical=r.cam.attributes
		a.dof_blur_near_enabled=true
		a.dof_blur_amount=.12
		a.dof_blur_near_distance=.24
		a.dof_blur_near_transition=.14
		lamp.global_position=r.cam.global_position-b.z*.12+b.y*.16+b.x*.10*side
	f._over(1.4)

func _drops(u:float,_dt:float,first:bool):
	if first:
		spot=f._back(2.4,[-.8,.8].pick_random())+Vector3(0,1.1,0)
		next=0.
		stopped=-1.
		n=0
	if stopped<0.:
		if u>=next:
			n+=1
			next=u+lerpf(.85,.065,pow(clampf(u/6.5,0.,1.),.6))
			sound("shaft/drip",spot,lerpf(-15.,-5.,clampf(u/7.,0.,1.)),randf_range(1.35,1.6))
		if off(spot)<34. or u>9.:
			stopped=u
			f.log_[-1].append("looked" if u<=9. else "ran")
	elif u>stopped+1.5:
		if n>0:
			n=0
			sound("shaft/drip",r.cam.position+r.cam.global_basis.x*.3+Vector3(0,.2,0),-4.,1.1)       # and one more, on him
			r.bearing.startle(.3)
		f._over(stopped+3.)

func _wheels(u:float,_dt:float,first:bool):
	if first:
		spot=f._back(1.)-f._back(0.)
		stopped=-1.
		next=.3
		n=0
		wheels=AudioStreamPlayer3D.new()
		wheels.stream=load("res://audio/trypano/trolley.wav")
		wheels.bus=r.sound_bus
		wheels.unit_size=2.4
		wheels.pitch_scale=1.35
		r.view.add_child(wheels)
		wheels.play(.4)
	var k:=clampf(u/2.9,0.,1.)
	var far:=lerpf(13.,.6,pow(k,1.2))
	var p:Vector3=floor_(r.cam.position+spot*far)+Vector3(0,.7,0)
	if stopped<0.:
		wheels.position=p
		wheels.volume_db=lerpf(-16.,5.,k)-(9. if calm() else 0.)+linear_to_db(maxf(.0001,r.game.sfx.sfx_vol))
		if u>next:
			next=u+randf_range(.10,.24)
			sound("gantry/clink%d"%(randi()%3),p,lerpf(-20.,-3.,k),randf_range(1.2,1.6))
		if k>=1. or ahead().dot(spot)>.35:
			stopped=u
			f.log_[-1].append(snappedf(far,.1))
			wheels.queue_free()
			sound("trypano/stop",p,2.)
			sound("gantry/clink0",p,-3.,1.3)
			if far<.8:r.bearing.startle(.6)
	elif u>stopped+1.7 and n==0:
		n=1
		if far<.8 and off(p)>60.:sound("shock/pin2",f._back(.4)+Vector3(0,r.eye,0),-9.)       # one of them is picked up
	if stopped>0.:f._over(stopped+3.2)

func _snap(u:float,_dt:float,first:bool):
	if first:
		side=[-1.,1.].pick_random()
		var ear:=func()->Vector3:return r.cam.position+r.cam.global_basis.x*.24*side+r.cam.global_basis.z*.10
		at(.0,func():sound("foley/rope_creak2",ear.call(),-13.,2.1))
		at(.55,func():sound("foley/rope_creak5",ear.call(),-9.,2.5))
		at(1.35,func():
			sound("scopo/blind_snap",ear.call(),3.,1.6)
			r.bearing.startle(.8 if not calm() else .3))
	f._over(2.8)

## The one who stands at the edge of what he sees holds it up. fright.gd asks for this while she is there, {"dress": ...}.
func dress(p):
	if p==null or not p.visible:
		if spin.is_empty() and f.kind=="glimpse":one.hide()
		return
	spin={}
	one.show()
	var held_:=Transform3D(Basis(Vector3.UP,.12)*Basis(Vector3.RIGHT,-.62),Vector3(-.05,1.24,.34))
	one.global_transform=p.global_transform*held_*Transform3D(Basis.from_scale(Vector3.ONE*1.35),Vector3.ZERO)
	var z:=held_.basis.z
	for q in [[-1,held_.origin-z*.02,.74],[1,held_.origin+z*.16,.70]]:
		var s:float=q[0]
		var way:=Vector3(-.95*s,.1,.25).normalized()
		var b:=Vector3(.45*s,.55,.7).slide(way).normalized()
		p.hands[q[0]]={"local":Transform3D(Basis(b.cross(-way),b,-way),q[1]-way*.082+b*.030),"grip":q[2],"pole":Vector3(.9*s,-.8,-.3)}
