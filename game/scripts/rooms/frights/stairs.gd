extends "res://scripts/rooms/frights/own.gd"
## Fear of what has no end. What falls never lands, and what goes away comes back from the other side.
##   falls  something bounces past him and down, and down, and is never heard to stop. Then it comes from above
##   doors  far below a door falls shut. Then the one above it. Then the one above that
##   echo   his own steps, as he took them, a flight above him two seconds later, and a flight above that. When he stops, they go on until
##          they have done all he did. Then the nearest takes one that he never took
##   cry    somebody screams down there, and further down somebody screams the same, and further down. The last one is above him
var n:=0
var mine_:=[]                                # when he set a foot down
var strode:=-1
var still:=0.

func names()->Array:return ["falls","doors","cry","echo"]
func loud()->Array:return ["doors"]
func _init(room):
	super(room)
	read(["place/ball0","place/ball1","theatre/slam0","theatre/slam1","theatre/slam2","shock/far0","shock/far1","shock/far2","shock/far3"])
func may(kind:String)->bool:
	var z:float=r.cam.position.z
	return z<-2.6 and z>-4.4 if kind=="falls" else r.eye>1. and (kind!="echo" or r.going>.8)

func _step(ahead_:float)->Vector3:return Vector3(.35,r.floor_at(r.cam.position.z-ahead_) if ahead_>0. else r.floor_at(r.cam.position.z)-ahead_*.48,r.cam.position.z-ahead_)

## Every step he takes is remembered for as long as it can come back.
func always(_dt:float):
	if strode==r.stride:return
	if strode>=0:mine_.append(r.t)
	strode=r.stride
	while mine_.size()>40:mine_.pop_front()

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

func _falls(_u:float,_dt:float,first:bool):
	if first:
		for i in 15:at(.05+i*.31,func():sound("place/ball%d"%(i%2),_step(-.6+i*.75),-3.-i*1.7,randf_range(.94,1.05)))
		for i in 8:at(8.2+i*.31,func():sound("place/ball%d"%(i%2),_step(-7.+i*.75),-18.+i*2.1,randf_range(.94,1.05)))
		at(10.6,_comes)
	f._over(13.)

## And there it is. It is the same one.
func _comes():
	if r.loose==null or not r.held_at.is_empty() or r.opening:return
	var z:float=minf(r.cam.position.z+1.5,.2)
	var b=r.loose.put("ball",Vector3(.42 if r.cam.position.x<.1 else -.42,r.floor_at(z)+.30,z),0.,"35605c")
	var body=b if b is RigidBody3D else r.loose.things[-1]
	body.linear_velocity=Vector3(0,.4,-2.7)

func _doors(_u:float,_dt:float,first:bool):
	if first:
		var when:=[0.,1.15,2.05,2.75,3.25,3.60]
		for i in when.size():
			var deep:float=[30.,23.,17.,11.5,7.,3.6][i]
			at(when[i],func():sound("theatre/slam%d"%(i%3),r.cam.position+Vector3(0,-deep*.40,-deep*.8),[1.,1.,1.,0.,0.,0.][i]+(-3. if i==0 else 0.),.80+.02*i))
		at(3.95,func():
			if calm():return
			f._shock().strike("iron",1.)
			r._at(load("res://audio/theatre/slam1.wav"),f._back(1.1)+Vector3(0,1.,0),8.,.82))
	f._over(6.4)

func _cry(_u:float,_dt:float,first:bool):
	if first:
		n=randi()%4
		for i in 4:
			var deep:float=[12.,20.,31.,45.][i]
			at(i*2.7,func():sound("shock/far%d"%n,r.cam.position+Vector3(0,-deep*.42,-deep*.8),[5.,3.,1.,-2.][i],1.-.015*i))
		at(12.6,func():sound("shock/far%d"%n,r.cam.position+Vector3(0,7.,9.),0.,.94))
	f._over(15.)

## Two more of him on their way down, one and two flights behind.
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
					f._foot(_behind(5.5+6.5*k),[-3.,-9.][k])
	# Everything he did has been done. One more.
	if (still>4.9 or u>16.9) and n<1000:
		n=1000
		f._foot(_behind(2.6),1.)
		f._over(0.)
	f._over(19.)

func _behind(far:float)->Vector3:
	var z:float=r.cam.position.z+far
	return Vector3(.15,r.cam.position.y-r.eye+(far*.5 if r.height>0. else .06),z)
