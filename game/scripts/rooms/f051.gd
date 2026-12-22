extends "res://scripts/rooms/alpha_room.gd"
## Only the first four flights are walked on; the rest are there to be seen, until the lamps are too far to make out.
## Four physical flights. Each crossing returns the player to the same
## relative point on the first flight, three steps from the original door.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const People:=preload("res://scripts/rooms/people.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const DEEP:=11                               # flights one can see
const COUNTED:=[5,34,100,170]                # groups of five on the walls of each flight, by how often he has been round
const RUN:=4.8
const RISER:=.164
const TREAD:=.34
const N:=10
const RESET_Z:=-1.02
var loops:=0
var marks:=0
var pending_mark:=false
var chalk:=1
var plaques:Array[Label3D]=[]
var arrows:Array[Label3D]=[]
var hatch:Label3D
var door:Node3D
var trailing_at:=-1.
var height:=0.
var opening:=false
var into:Node                                # where block() puts things
var tally:MultiMesh
var man                                      # somebody going down in front of him, as fast as he does
var gap:=0.
var stood:=0.
var was_z:=0.
var speed_now:=0.
var went:=0.                                 # since the door was opened
var from_:=Transform3D.IDENTITY
var beyond:Node3D
var shock

func _title()->Array:return ["Apeirophobia","Almost There"]

func _build():
	setup("acb4b1",.042)
	shock=Shock.new(self)
	var place:=Node3D.new()
	view.add_child(place)
	into=place
	height=0. if soft else RISER*N
	bounds=Rect2(-1.23,RESET_Z-RUN-1,2.46,RUN+1.87)
	cam.position=Vector3(0,eye,-.08)
	pitch=-.22
	chalk=1 if ear.randf()<.5 else -1
	for j in DEEP:flight(j,j>3)
	for s in [-1,1]:
		block(Vector3(s*1.58,-9.,-RUN*DEEP*.5+.7),Vector3(.24,26,RUN*DEEP+1.4),"b2ac90","brick")
		block(Vector3(s*.99,1.42,.84),Vector3(1.02,3,.18),"928476","brick")
		var label:=sign_at(Vector3(s*.95,1.35,.72),"",.004)
		label.rotation.y=PI
		arrows.append(label)
	block(Vector3(0,-.13,.48),Vector3(3,.26,.96),"786758","stone")
	Kit.new(view).bake(place)
	into=view
	door=Node3D.new()
	view.add_child(door)
	door.position=Vector3(-.52,0,.78)
	block(Vector3(.52,1.07,0),Vector3(1.04,2.14,.09),"876249","wood",0.,door)
	block(Vector3(.91,.92,-.08),Vector3(.13,.04,.07),"be916b","iron",0.,door)
	block(Vector3(0,2.6,.84),Vector3(1.1,.90,.18),"aaa38a","brick")
	hatch=sign_at(Vector3(0,1.52,.699),"04",.0045)
	hatch.rotation.y=PI
	fixture(Vector3(0,2.35,.37),"ffb66f",1.75)
	_beyond()
	_tallies()
	man=People.new()
	view.add_child(man)
	man.make("man_still",{"top":"#36424c","bottom":"#23262b","hair":"#231812","seed":4})
	man.turning=false
	man.hide()
	redraw_marks()
	say("Remember the marks under 04. Go down a flight.",5.)

func block(p:Vector3,s:Vector3,color:String,texture:="",lit:=0.,parent:Node=null)->MeshInstance3D:
	var n:=super(p,s,color,texture,lit,parent if parent!=null else into)
	n.material_override=n.mesh.material
	return n

## How high the stairs are here.
func floor_at(z:float)->float:
	var along:=maxf(-z,0.)
	return -height*(floorf(along/RUN)+clampf(fmod(along,RUN)/(N*TREAD),0.,1.))

## What is behind the door marked 04: the same stairs.
func _beyond():
	beyond=Node3D.new()
	view.add_child(beyond)
	into=beyond
	for j in 5:flight(j,true)
	block(Vector3(0,-.13,.45),Vector3(3,.26,.9),"786758","stone")
	block(Vector3(0,2.99,.45),Vector3(3,.2,.9),"958878","wood")
	for s in [-1,1]:block(Vector3(s*1.58,-3.,-11.),Vector3(.24,13,24),"b2ac90","brick")
	Kit.new(view).bake(beyond)
	into=view
	beyond.position=Vector3(0,0,1.83)
	beyond.rotation.y=PI
	beyond.hide()

## Somebody has been counting. There is more of it every time, and it is the same on every flight.
func _tallies():
	var rng:=RandomNumberGenerator.new()
	rng.seed=51
	var stroke:=QuadMesh.new()
	stroke.size=Vector2(.011,.105)
	var chalk_:=StandardMaterial3D.new()
	chalk_.albedo_color=Color(.88,.86,.78,.72)
	chalk_.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	chalk_.roughness=1.
	chalk_.cull_mode=BaseMaterial3D.CULL_DISABLED
	tally=MultiMesh.new()
	tally.transform_format=MultiMesh.TRANSFORM_3D
	tally.mesh=stroke
	tally.instance_count=COUNTED[-1]*DEEP*5
	var i:=0
	for g in COUNTED[-1]:
		var s:=-1. if rng.randf()<.5 else 1.
		var z:=-rng.randf_range(.25,RUN-.05)
		var up:=clampf(rng.randfn(1.45,.42),.35,2.5)
		var tilt:=rng.randfn(0.,.10)
		for j in DEEP:
			for k in 5:
				var q:=Vector3(s*1.452,floor_at(z-j*RUN)+up+rng.randfn(0.,.003),z-j*RUN+(k-1.5)*.028*(1. if k<4 else 0.)-(.0 if k<4 else .0))
				var turn:=tilt+rng.randfn(0.,.05) if k<4 else 1.05
				tally.set_instance_transform(i,Transform3D(Basis(Vector3.UP,-s*PI*.5)*Basis(Vector3.BACK,turn)*Basis.from_scale(Vector3(1,1. if k<4 else 1.25,1)),q))
				i+=1
	var n:=MultiMeshInstance3D.new()
	n.multimesh=tally
	n.material_override=chalk_
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(n)

## He is always the same number of steps ahead. He stops when you stop.
func _ahead(dt:float):
	if marks==0 or soft and marks<2:return
	var v:=(fposmod(was_z-cam.position.z+RUN*.5,RUN)-RUN*.5)/maxf(dt,.001)      # going round again is not a step
	was_z=cam.position.z
	speed_now=lerpf(speed_now,v,1.-exp(-dt*7.))
	var d:float=[0.,10.4,7.6,5.0][marks]
	gap=d if gap==0. or cos(yaw)<-.2 else gap
	man.show()
	var z:=cam.position.z-gap
	man.position=Vector3(.42*sin(marks*2.),floor_at(z),z)
	man.rotation.y=PI
	var pace:=absf(speed_now)
	stood=0. if pace>.12 else stood+dt
	man.velocity=pace
	if pace>.12:
		man.play("Walk",.25)
		man.player.speed_scale=pace/maxf(man.pace("Walk"),.1)
	else:man.play("Idle",.35)
	# If one waits long enough, the head comes round.
	man.watch=cam.position if stood>2.4 and marks>1 and cos(yaw)>.3 else null
	man.heed=.8
	man.step(dt,false)

func flight(j:int,bare:=false):
	var y:=-j*height
	var z:=-j*RUN
	for i in N:
		var top:=y-height*(i+1)/N
		var where:=z-TREAD*(i+.5)
		block(Vector3(0,top-.11,where),Vector3(3,.22,TREAD),"958d85","stone")
		if not soft or i==0:
			block(Vector3(0,top,where+TREAD*.48),Vector3(2.87,.015,.031),"c8c0aa","iron")
	block(Vector3(0,y-height-.16,z-(RUN+N*TREAD)*.5),Vector3(3,.32,RUN-N*TREAD),"bba698","stone")
	block(Vector3(0,y+2.99,z-RUN*.5),Vector3(3,.2,RUN),"958878","wood")
	if j>0 and height>0:
		block(Vector3(0,y+3.+height*.5,z-.08),Vector3(3,height,.16),"ada186","brick")
	for s in [-1,1]:
		var rail:=block(Vector3(s*1.31,y+.85-height*.5,z-TREAD*N*.5),Vector3(.066,.071,Vector2(TREAD*N,height).length()),"935941","iron")
		rail.rotation.x=-atan2(height,TREAD*N)
		for k in [0,3,6,9]:
			block(Vector3(s*1.31,y+.39-k*height/N,z-k*TREAD),Vector3(.037,1.02,.05),"84736c","iron")
		block(Vector3(s*1.31,y+.85-height,z-4.1),Vector3(.056,.072,1.4),"62412d","iron")
	var a:=Vector3(-1.29,y-height+1.46,z-3.98)
	block(a,Vector3(.39,.58,.07),"4c564b","iron")
	if into!=beyond:plaques.append(sign_at(a+Vector3(0,0,.05),"04",.0034))
	var tone:="e4b080" if j%2==0 else "a4c2bc"
	if bare:
		block(Vector3(.4,y+2.72,z-2.48),Vector3(.42,.044,.09),tone,"",2.)
		if j<8 and into!=beyond:_lamp(Vector3(.4,y+2.5,z-2.36),tone,4.2,1.1)
		return
	fixture(Vector3(.4,y+2.72,z-2.48),tone,2.)
	_lamp(Vector3(-1.17,y-height+1.73,z-3.72),"accbbb",2.4,1.)

func redraw_marks():
	for i in 2:arrows[i].text=("///" if i==1 else "|||") if pending_mark else ""
	hatch.text="04\n"+"I".repeat(marks) if marks<3 else "OPEN"
	if tally!=null:tally.visible_instance_count=COUNTED[marks]*DEEP*5
	for plate in plaques:plate.text="04\n"+("///" if chalk==1 else "|||")

func _footfall():
	super()
	trailing_at=t+.85

func repeat_flight():
	cam.position.z+=RUN
	loops+=1
	if loose!=null:loose.shift(Vector3(0,height,RUN),func(p):return p.z<-RUN*.8)
	if not pending_mark and marks<3:
		pending_mark=true
		redraw_marks()
		_foley("wood_tap",Vector3(chalk,1.4,.7),-17)
		say("Look behind you. Match the chalk." if loops==1 else "The chalk. It's back.",3.)
	elif marks<3:say("I keep walking past it. Turn around.")
	else:say("I can leave. The door is behind me.")

func play(dt:float):
	if opening:
		_opens(dt)
		return
	_ahead(dt)
	if cam.position.z<=RESET_Z-RUN:repeat_flight()
	var along:=maxf(-cam.position.z,0.)
	var flight_index:=floori(along/RUN)
	cam.position.y-=height*(flight_index+clampf(fmod(along,RUN)/(N*TREAD),0.,1.))
	if trailing_at>0 and t>trailing_at:
		trailing_at=-1.
		_at(SOLES[(last_sole+2)%SOLES.size()],(man.position+Vector3(0,.1,0) if marks>0 and man.visible else cam.position+Vector3(.68,-.3,-2.4)),-19. if marks==0 else -13.,.86)
	caption.text=""
	var facing_door:=cos(yaw)<-.55
	if facing_door and cam.position.z> -2.1:
		if marks>=3:offer("Open 04")
		elif pending_mark:
			if absf(cam.position.x)>.4:offer("Transfer chalk")
			elif said()=="":caption.text="Stand by the matching mark."
		elif said()=="":caption.text="Carry it down one flight."
	elif pending_mark and said()=="":caption.text="Look back for the chalk by 04."
	elif marks==3 and said()=="":caption.text="Go back to the first door."

## The door marked 04 opens on the stairs. Somebody is standing at the top of them, in the same coat.
func _opens(dt:float):
	went+=dt
	var u:=went
	var k:=smoothstep(0.,.8,u)
	cam.position=from_.origin.lerp(Vector3(0,eye,-.62),k)+Vector3(0,.003*sin(t*2.2),0)
	yaw=lerp_angle(from_.basis.get_euler().y,PI,k)
	pitch=lerpf(from_.basis.get_euler().x,-.05,k)
	cam.rotation=Vector3(pitch,yaw,0)
	door.rotation.y=move_toward(door.rotation.y,-1.47,dt*lerpf(.6,1.5,smoothstep(.2,1.2,u)))
	hatch.hide()
	if soft:
		if u>2.6:leave("completed")
		return
	man.step(dt,false)
	if u>1.7 and u-dt<=1.7:say("...Those are my clothes.",2.2)
	if u>2.7:
		shock.hush()
		man.watch=cam.position
		man.heed=1.
	if u>4.3 and u-dt<=4.3:
		shock.strike("shade")
		veil.modulate.a=1.
		move_child(veil,-1)
	if u>4.75:leave("completed")

func _press(key:int):
	if key!=KEY_E or offered=="" or opening:return
	if marks==3:
		opening=true
		from_=cam.global_transform
		beyond.show()
		_lamp(Vector3(.2,2.5,2.9),"ffb66f",5.,.9)
		if not soft:
			man.show()
			man.play("Idle",0.)
			man.position=Vector3(.10,0,1.45)
			man.rotation.y=0.
			man.watch=null
			man.velocity=0.
		else:man.hide()
		shock.build(5.)
		_foley("door_creak_open",door.position,-15)
	elif pending_mark:
		if signf(cam.position.x)!=chalk:
			say("These marks don't match the landing.")
			return
		marks+=1
		pending_mark=false
		chalk=-chalk
		redraw_marks()
		_foley("turn_page",cam.position,-13)
		say(["Three steps. I counted ten.","Who's that? ...Hey! Wait!","He stops when I stop."][marks-1])
	offered=""

func goal()->Dictionary:
	if opening:return {}
	if marks>=3 or pending_mark and absf(cam.position.x-chalk)>.5 and cos(yaw)<-.55 and cam.position.z>-2.1 or pending_mark:
		return {"at":Vector3(0. if marks>=3 else chalk*.95,cam.position.y-eye+1.35,.6),"say":"The first door. I can leave." if marks>=3 else "The chalk. Behind me, by 04.","light":.3}
	return {"at":Vector3(0,cam.position.y-eye+.9,cam.position.z-3.),"say":"Down a flight.","light":0.,"wait":1.4}

func _loose_things():
	flat_floor=false
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.solid(view)
	loose.fence(Rect2(-1.43,-20.,2.86,21.))
	loose.put("ball",Vector3(.75,.2,.2))                      # touch it and it goes down before you do
	loose.put("can",Vector3(-1.05,.08,.1),.4)
	loose.put("can",Vector3(1.05,-height+.08,-4.2),.4,"47543e")
	loose.put("paper",Vector3(-.95,-height+.06,-4.35))
	loose.put("bucket",Vector3(1.05,-height*2.+.14,-9.1))
