extends "res://scripts/rooms/frights/own.gd"
## Fear of flying (F083). He listens to everything the aeroplane does, and nobody explains it to him.
##   note   the engines drop by a whole tone, for three seconds, and go up again
##   belts  all of them pull their belts tight at the same moment. He is the only one who stands
##   ding   the bell rings once, in front. Nobody comes
func names()->Array:return ["note","belts","ding"]
func _init(room):
	super(room)
	read(["cabin/ding","cabin/click0","cabin/click1"])
func may(kind:String)->bool:return kind!="note" or r.loops.hum.to>.9

func play(kind:String,u:float,_dt:float):
	due(u)
	call("_"+kind,u,f._first())

func _note(_u:float,first:bool):
	if first:
		r.loops.hum.pitch=.80
		r.bump(.5)
		at(3.0,func():r.loops.hum.pitch=1.)
	f._over(4.)

func _belts(_u:float,first:bool):
	if first:
		for i in 14:at(.02+.011*i,func():sound("cabin/click%d"%(i%2),r.cam.position+Vector3(randf_range(-1.4,1.4),-.7,randf_range(-4.,4.)),-11.,randf_range(.92,1.08)))
	f._over(1.5)

func _ding(_u:float,first:bool):
	if first:sound("cabin/ding",Vector3(0,2.,-20.),-1.,.94)
	f._over(2.5)
