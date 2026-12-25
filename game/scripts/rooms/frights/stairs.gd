extends "res://scripts/rooms/frights/own.gd"
## Fear of what has no end. What falls never lands, and what goes away comes back from the other side.
##   falls  a ball comes down the shaft, past him, and down, and is never heard to stop. Then it comes from above again, faster. And again
##   doors  far below a door falls shut. Then the one above it. Then the one above that
##   echo   his own steps, as he took them, a floor above him two seconds later, and a floor above that. When he stops, they go on until
##          they have done all he did. Then the nearest takes one that he never took
##   cry    somebody screams down there, and further down somebody screams the same, and further down. The last one is above him
var n:=0
var mine_:=[]                                # when he set a foot down
var strode:=-1
var still:=0.
var ball:MeshInstance3D
var fell:=0.
var speed:=0.
var rounds:=0

func names()->Array:return ["falls","doors","cry","echo"]
func loud()->Array:return ["doors"]
func _init(room):
	super(room)
	read(["place/ball0","place/ball1","hands/swing","theatre/slam0","theatre/slam1","theatre/slam2","shock/far0","shock/far1","shock/far2","shock/far3"])
## Not while the floor he is on is wrong in a way that has to do with it: what can be heard or falls here is no clue.
func may(kind:String)->bool:
	if kind=="falls":return r.change not in ["up","end"]
	return kind!="echo" or r.going>.8 and r.change!="silent"

## Every step he takes is remembered for as long as it can come back.
func always(_dt:float):
	if strode==r.stride:return
	if strode>=0:mine_.append(r.t)
	strode=r.stride
	while mine_.size()>40:mine_.pop_front()

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

func _in_shaft(up:float)->Vector3:return Vector3(0,r.cam.position.y+up,-2.1)

func _falls(u:float,dt:float,first:bool):
	if first:
		if ball==null:
			ball=MeshInstance3D.new()
			ball.mesh=SphereMesh.new()
			ball.mesh.radius=.105
			ball.mesh.height=.21
			var m:=StandardMaterial3D.new()
			m.albedo_color=Color("35605c")
			m.roughness=.5
			ball.material_override=m
			r.view.add_child(ball)
		ball.show()
		fell=9.
		speed=0.
		rounds=0
		sound("place/ball0",_in_shaft(8.),-6.,.8)
	speed=minf(speed+dt*6.5,17.)
	var was:=fell
	fell-=speed*dt
	ball.position=_in_shaft(fell)+Vector3(.12*sin(rounds*2.),0,.5*cos(rounds*1.7))
	ball.rotation.x+=dt*9.
	if was>0. and fell<=0.:sound("hands/swing",ball.position,-1.-1.5*float(rounds==0),.8+.06*rounds)
	if fell<-17.:
		fell=17.
		rounds+=1
	if rounds>3:
		ball.hide()
		f._over(0.)
	f._over(16.)

func _doors(_u:float,_dt:float,first:bool):
	if first:
		var when:=[0.,1.15,2.05,2.75,3.25,3.60]
		for i in when.size():
			var deep:float=[27.,20.4,17.,10.2,6.8,3.4][i]
			at(when[i],func():sound("theatre/slam%d"%(i%3),Vector3(0,r.cam.position.y-deep,.6),[3.,3.,2.,0.,0.,0.][i],.80+.02*i))
		at(3.95,func():
			if calm():return
			f._shock().strike("iron",1.)
			r._at(load("res://audio/theatre/slam1.wav"),f._back(1.1)+Vector3(0,1.,0),8.,.82))
	f._over(6.4)

func _cry(_u:float,_dt:float,first:bool):
	if first:
		n=randi()%4
		for i in 4:
			var deep:float=[10.,17.,26.,38.][i]
			at(i*2.7,func():sound("shock/far%d"%n,_in_shaft(-deep),[5.,3.,1.,-2.][i],1.-.015*i))
		at(12.6,func():sound("shock/far%d"%n,_in_shaft(9.),0.,.94))
	f._over(15.)

## Two more of him on the same stairs, one and two floors up.
func _echo(u:float,dt:float,first:bool):
	if first:
		still=0.
		n=0
	still=0. if r.going>.3 else still+dt
	var now:float=r.t
	for s in mine_:
		if u<12.:
			for k in 2:
				var when:float=s+2.1*(k+1)
				if when<=now and when>now-dt and s>f.at-1.6:
					n+=1
					f._foot(_above(3.4*(k+1)),[-3.,-9.][k])
	# Everything he did has been done. One more.
	if (still>4.9 or u>16.9) and n<1000:
		n=1000
		f._foot(_above(1.7),1.)
		f._over(0.)
	f._over(19.)

func _above(high:float)->Vector3:return Vector3(r.cam.position.x*.8,r.cam.position.y-r.eye+high,r.cam.position.z)
