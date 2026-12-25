extends "res://scripts/rooms/frights/own.gd"
## Fear of sounds. Nothing here is ever to be seen. It is the sounds of any house at night, and what is wrong with them.
##   dog     outside, far away, a dog barks. It barks what he has knocked
##   pipes   his knocks go for a walk: down in the wall, up through the ceiling, and the last time they are over his head
##   nothing everything that can be heard stops, even the air. One knows then what has to come. It comes from the door behind him
const DOG:=Vector3(-15,.6,11)
var from:=Vector3.ZERO

func names()->Array:return ["dog","pipes","nothing"]
func loud()->Array:return ["nothing"]
func _init(room):
	super(room)
	read(["place/bark","gantry/rung1","gantry/rung3","gantry/rung6","theatre/slam0","foley/creak3"])

func may(kind:String)->bool:
	# He has to have knocked something first that he would know again.
	return kind=="nothing" and r.raps.is_empty() or r.round_>0 and r.raps.is_empty() and r.beat.size()>1 and r.beat[-1]>.25

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

func _dog(_u:float,_dt:float,first:bool):
	if first:
		var long_:float=r.beat[-1]
		for i in r.beat.size():at(r.beat[i],func():sound("place/bark",DOG,-1.,randf_range(.97,1.03)))
		# Once more, so that nobody has to wonder. The second time it is further away, and slower than a dog is.
		for i in r.beat.size():at(long_+2.3+r.beat[i],func():sound("place/bark",DOG*1.25,-1.,.80))
		f.log_[-1].append(r.beat.size())
	f._over(maxf(3.6,r.beat[-1]*2.+3.4))

func _pipes(_u:float,_dt:float,first:bool):
	if first:
		var here:Vector3=r.cam.position
		var long_:float=r.beat[-1]+1.15
		var spots:=[r.SPOT+Vector3(.5,-1.15,-.10),r.SPOT+Vector3(-.9,1.15,.35),Vector3(here.x,2.62,here.z)]
		for k in 3:
			for i in r.beat.size():
				at(k*long_+r.beat[i],func():sound("gantry/rung%d"%[1,3,6][k],spots[k] if k<2 else Vector3(r.cam.position.x,2.55,r.cam.position.z),[-9.,-7.,-2.][k],[.52,.55,.48][k]))
		at(3.*long_-.3,func():f.log_[-1].append("over him"))
	f._over(3.*(r.beat[-1]+1.15)+.6)

func _nothing(u:float,_dt:float,first:bool):
	var s=f._shock()
	if first:s.hush()
	if u<2.15:s.bus_to=-60.
	if u>=2.15 and not f.log_[-1].has("it comes"):
		f.log_[-1].append("it comes")
		s.release()
		s.bus_now=0.
		from=f._back(1.25)+Vector3(0,1.05,0)
		jolt(1.)
		sound("theatre/slam0",from,9.,.96)
		at(3.1,func():sound("foley/creak3",from,-7.,.8))
	f._over(4.6)
