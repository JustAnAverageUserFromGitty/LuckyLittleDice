extends "res://scripts/rooms/alpha_room.gd"
## Only four physical flights. Each crossing returns the player to the same
## relative point on the first flight, three steps from the original door.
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

func _title()->Array:return ["Apeirophobia","Almost There"]

func _build():
	setup("acb4b1",.065)
	height=0. if soft else RISER*N
	bounds=Rect2(-1.23,RESET_Z-RUN-1,2.46,RUN+1.87)
	cam.position=Vector3(0,eye,-.08)
	pitch=-.22
	chalk=1 if ear.randf()<.5 else -1
	for j in 4:flight(j)
	for s in [-1,1]:
		block(Vector3(s*1.58,-1.5,-9.1),Vector3(.24,11,21),"b2ac90","brick")
		block(Vector3(s*.99,1.42,.84),Vector3(1.02,3,.18),"928476","brick")
		var label:=sign_at(Vector3(s*.95,1.35,.72),"",.004)
		label.rotation.y=PI
		arrows.append(label)
	block(Vector3(0,-.13,.48),Vector3(3,.26,.96),"786758","stone")
	door=Node3D.new()
	view.add_child(door)
	door.position=Vector3(-.52,0,.78)
	block(Vector3(.52,1.07,0),Vector3(1.04,2.14,.09),"876249","wood",0.,door)
	block(Vector3(.91,.92,-.08),Vector3(.13,.04,.07),"be916b","iron",0.,door)
	block(Vector3(0,2.6,.84),Vector3(1.1,.90,.18),"aaa38a","brick")
	hatch=sign_at(Vector3(0,1.52,.699),"04",.0045)
	hatch.rotation.y=PI
	fixture(Vector3(0,2.35,.37),"ffb66f",1.75)
	redraw_marks()
	say("Remember the marks under 04. Go down a flight.",5.)

func flight(j:int):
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
	plaques.append(sign_at(a+Vector3(0,0,.05),"04",.0034))
	fixture(Vector3(.4,y+2.72,z-2.48),"e4b080" if j%2==0 else "a4c2bc",2.)
	_lamp(Vector3(-1.17,y-height+1.73,z-3.72),"accbbb",2.4,1.)

func redraw_marks():
	for i in 2:arrows[i].text=("///" if i==1 else "|||") if pending_mark else ""
	hatch.text="04\n"+"I".repeat(marks) if marks<3 else "OPEN"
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
		cam.position.y-=height*clampf(-cam.position.z/(N*TREAD),0.,1.)
		door.rotation.y=move_toward(door.rotation.y,-1.47,dt*1.55)
		hatch.hide()
		if door.rotation.y< -1.46:leave("completed")
		return
	if cam.position.z<=RESET_Z-RUN:repeat_flight()
	var along:=maxf(-cam.position.z,0.)
	var flight_index:=floori(along/RUN)
	cam.position.y-=height*(flight_index+clampf(fmod(along,RUN)/(N*TREAD),0.,1.))
	if trailing_at>0 and t>trailing_at:
		trailing_at=-1.
		_at(SOLES[(last_sole+2)%SOLES.size()],cam.position+Vector3(.68,-.3,-2.4),-19,.86)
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

func _press(key:int):
	if key!=KEY_E or offered=="" or opening:return
	if marks==3:
		opening=true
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
		say(["Three steps. I counted ten.","One more build. Then I'll come upstairs.","I think I can stop now."][marks-1])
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
