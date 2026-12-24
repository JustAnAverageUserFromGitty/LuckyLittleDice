extends "res://scripts/rooms/frights/own.gd"
## Fear of shadows. There is never anybody in the room. There is only what the lamp makes of nobody.
##   late     he walks, and his shadow stays where it was. Then it comes after him, too fast
##   crosses  a shadow goes across the wall from one side to the other, with steps, at the pace of somebody who belongs here
##   over     the shadow of somebody between him and the lamp, as big as the wall. Behind him is only the lamp
var from:=Vector3.INF
var who
var home:=Transform3D.IDENTITY
var side:=1.
var steps:=0

func names()->Array:return ["late","crosses","over"]
func loud()->Array:return ["over"]
func shown()->Array:return ["over"]
func _init(room):
	super(room)
	read(["foley/cloth3","foley/cloth6","night/switch_off"])

func may(kind:String)->bool:
	if not r.facing_wall() or r.glow<.9 or not is_equal_approx(r.glow_to,1.):return false
	match kind:
		"late":return r.going>.55
		"crosses":return r.phase in ["count","fits","with"] and r.crowd.size()>0
		"over":return r.phase in ["count","fits","with"] and r.crowd.size()>1 and r.going<.5 and r.cam.position.z<.9
	return true

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

func _late(u:float,_dt:float,first:bool):
	if first:from=r.own_at
	if u>1.35 and u-_dt<=1.35:sound("foley/cloth6",Vector3(r.own_at.x,1.2,r.WALL_Z),-12.,1.2)
	if u>1.70:
		from=Vector3.INF
		f._over(0.)

## f002.gd asks where the body stands that throws his shadow.
func place(own:Vector3)->Vector3:
	if from==Vector3.INF:return own
	return from.lerp(own,smoothstep(1.30,1.62,r.t-f.at) if f.at>0. else 1.)

func _enter(i:int,p:Vector3,yaw:float):
	who=r.crowd[i][0]
	home=who.global_transform
	who.global_position=p
	who.rotation.y=yaw
	who.planted.clear()
	who.steps_.clear()
	who.feet.clear()
	who.velocity=0.
	who.watch=null
	who.show()

func _leave():
	if who==null:return
	who.hide()
	who.walk_to(home.origin,1.)
	who.global_transform=home
	who.planted.clear()
	who.steps_.clear()
	who.feet.clear()
	who.velocity=0.
	who=null

func _crosses(u:float,dt:float,first:bool):
	if first:
		side=[-1.,1.].pick_random()
		_enter(0,Vector3(-side*3.5,0,-1.35),side*PI*.5)
		who.walk_to(Vector3(side*3.5,0,-1.35),1.2)
		steps=who.footfalls
	if who==null:return
	who.step(dt)
	if who.footfalls!=steps:
		steps=who.footfalls
		sound("boots/wood%d"%(randi()%5),who.global_position,-11.,.92)
	if who.there or u>9. or not r.phase in ["count","fits","with"]:
		_leave()
		f._over(0.)

func _over(u:float,dt:float,first:bool):
	if first:
		_enter(1,Vector3(r.stand.position.x+.05,0,-.35),0.)
		who.play("Idle",0.)
		f._shock().strike("shade",2.)
	if who!=null:
		# Nearer to the lamp, bigger on the wall.
		who.global_position.z=lerpf(-.35,r.LAMP_Z-.92,1.-pow(1.-clampf(u/.24,0.,1.),2.))
		who.planted.clear()
		who.lean=Vector3(.25*smoothstep(0.,.3,u),0,0)
		who.rotation.y=PI
		who.step(dt,false)
		if u>.62:
			who.lean=Vector3.ZERO
			_leave()
			r.glow_to=0.
			sound("night/switch_off",r.stand.position+Vector3(0,1.5,0),-10.)
			at(.80,func():r.glow_to=1.)
	f._over(2.2)
