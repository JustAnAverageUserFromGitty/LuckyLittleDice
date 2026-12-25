extends "res://scripts/rooms/frights/own.gd"
## Fear of being afraid (F094). Nothing ever comes of any of these. Each of them is only the moment before.
##   gasp   the empty house draws in its breath, all of it at once, as an audience does that sees what he can't. And holds it
##   sits   behind his back a seat goes down, slowly, under somebody. It stays down for as long as he looks. Then it folds up with a bang
##   lamps  the red lamps beside the stage begin to count by themselves. Three. Two. They don't count any further
var chosen:=Vector2i(-1,-1)
var sat:={}                                  # {s, seen, since, taken}
var bulb_was:=1.

func names()->Array:return ["gasp","sits","lamps"]
func loud()->Array:return ["sits"]
func _init(room):
	super(room)
	read(["theatre/gasp","theatre/cue","theatre/down0","theatre/down1","theatre/slam1","archive/relay"])

func may(kind:String)->bool:
	match kind:
		"gasp":return r.phase!="wait" and r.bulb_to>.9
		"lamps":return r.phase in ["card","notice","rope"] and r.cues.all(func(q):return q.to==0.)
	if not sat.is_empty() or r.phase=="wait":return false
	chosen=Vector2i(-1,-1)
	var near:=7.5
	for s:Vector2i in r.seats:
		var p:Vector3=r._seat_at(s)+Vector3(0,.6,0)
		var far:float=p.distance_to(r.cam.position)
		if r.seats[s].to>.5 or r.seats[s].down>.01 or s==r.MINE or s==r.MINE+Vector2i(1,0) or far<2.4 or far>=near or off(p)<84.:continue
		near=far
		chosen=s
	return chosen.x>=0

func play(kind:String,u:float,_dt:float):
	due(u)
	call("_"+kind,u,f._first())

func _gasp(_u:float,first:bool):
	if first:
		var house:=Vector3(0,1.6,r.FRONT-r.BACK*2.)
		sound("theatre/gasp",house,3.)
		sound("theatre/gasp",r.cam.position+(house-r.cam.position).normalized()*1.6+Vector3(.8,0,0),-9.,1.07)
		bulb_was=r.bulb_to
		at(.10,func():r.bulb_to=.42)
		# They hold it, and so does everything else in the building.
		at(.66,func():f._shock().hush())
		at(2.3,func():f._shock().release())
		at(2.7,func():r.bulb_to=bulb_was)
	f._over(3.4)

func _sits(_u:float,first:bool):
	if first:
		var s:=chosen
		sat={"s":s,"seen":0.,"since":r.t,"taken":r.taken()}
		r.seat(s,true,0.,true)
		at(.9,func():sound("foley/creak4",r._seat_at(s)+Vector3(0,.5,0),-13.,.9))
	f._over(1.8)

## It is never anybody. But it waits until he has made sure.
func always(_dt:float):
	if sat.is_empty():return
	var p:Vector3=r._seat_at(sat.s)+Vector3(0,.55,0)
	if off(p)<20.:sat.seen+=_dt
	var story:bool=not r.phase in ["card","creak","notice","rope"]
	if sat.seen>1.3 or r.t-sat.since>22. or story:
		var q:Dictionary=r.seats[sat.s]
		if sat.seen>1.3 and not story:
			q.to=0.
			q.at=r.t
			q.hard=true
			q.v=-17.
			sound("theatre/slam1",p,2.,1.24)
			jolt(.45)
			f.log_[-1].append("gone")
		else:
			r.seat(sat.s,false,0.,false)
			f.log_[-1].append("left")
		sat={}

func _lamps(_u:float,first:bool):
	if first:
		var where:=Vector3(-4.0,1.95,-1.9)
		at(0.,func():
			sound("archive/relay",where,-7.,1.2)
			for q in r.cues:q.to=1.)
		for i in 2:at(2.1+2.1*i,func():
			r.cues[i].to=0.
			sound("theatre/cue",where,-9.))
		at(8.4,func():
			for q in r.cues:q.to=0.
			sound("archive/relay",where,-14.,.8))
	f._over(8.8)
