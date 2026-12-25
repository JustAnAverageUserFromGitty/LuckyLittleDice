extends "res://scripts/rooms/frights/own.gd"
## Fear of dolls (F032). What a china doll can do because of how it is made, and nothing else: a weight that shuts the eyes, a voice box, a stiff
## body on a narrow shelf. The dolls themselves: f032_crowd.gd.
##   winks   the one he is looking at shuts its eyes, and opens them
##   mama    behind him one of them says the only thing it can say. Nobody has tipped it over
##   shelf   one comes off the shelf at his back, on its face. When he has looked away it stands up there again
var who:=-1
var fallen:=-1
var down_since:=0.

func names()->Array:return ["winks","mama","shelf"]
func loud()->Array:return ["shelf"]
func shown()->Array:return ["shelf"]
func _init(room):
	super(room)
	read(["attic/mama","attic/falls","attic/tick2"])

func _all()->Array:return r.crowd.who
func may(kind:String)->bool:
	if r.mild or r.crowd==null or _all().is_empty():return false
	who=-1
	var near:=9.
	for i in _all().size():
		var d:Dictionary=_all()[i]
		if d.how==r.crowd.GONE or d.shut>.1 or d.get("held",false) or not d.next.is_empty():continue
		var at_:Vector3=r.crowd.face(i)
		var far:=at_.distance_to(r.cam.position)
		var o:=off(at_)
		match kind:
			"winks":if far>2.3 or o>11. or d.blind or r.going>.5 or i in r.crowd.BEAM:continue
			"mama":if far>4.2 or far<.9 or o<100.:continue
			# only over the boards where no box stands any more, and he is not
			"shelf":if fallen>=0 or not i in ([] if r.put_n<1 else [10] if r.put_n==1 else [9] if r.put_n==2 else [4,6]) or not r.crowd.at_home(i) or o<95. or far<1.9:continue
		if far<near:
			near=far
			who=i
	return who>=0

func play(kind:String,u:float,_dt:float):
	due(u)
	call("_"+kind,f._first())
	f._over({"winks":.6,"mama":2.2,"shelf":2.6}[kind])

func _winks(first:bool):
	if not first:return
	var i:=who
	at(0.,func():
		r.crowd.shut(i,1.)
		sound("attic/tick2",r.crowd.face(i),-24.,1.5))
	at(.13,func():
		r.crowd.shut(i,0.)
		sound("attic/tick2",r.crowd.face(i),-21.,1.3))

func _mama(first:bool):
	if not first:return
	var i:=who
	at(0.,func():
		sound("attic/mama",r.crowd.face(i),-15.)
		r.cue("ma-ma",1.6)
		r.crowd.look(i,r.cam.position))

const BOARDS:={10:Vector3(.96,0,-.42),9:Vector3(.62,0,-.42),4:Vector3(-.10,0,-.42),6:Vector3(.12,0,-.42)}     # where she lies, with her head towards +x
func _shelf(first:bool):
	if not first:return
	var i:=who
	at(0.,func():sound("attic/tick2",r.crowd.face(i),-12.,.8))
	at(.38,func():
		fallen=i
		down_since=r.t
		r.crowd.send(i,BOARDS[i],PI*.5,r.crowd.STAND,{"lie":PI*.5,"quiet":true})
		r.crowd._goes(i)
		sound("attic/falls",BOARDS[i]+Vector3(.2,.1,0),2.)
		jolt(.7))

## She lies there until he has seen her and looks away, or comes near.
func always(_dt:float):
	if fallen<0:return
	var d:Dictionary=_all()[fallen]
	if d.lie==0.:
		fallen=-1
		return
	if not d.next.is_empty() or r.t-down_since<3.:return
	if not r.crowd.seen(d.p+Vector3(.2,0,0)) and r.t-down_since>9.:r.crowd.home(fallen)
	elif Vector2(d.p.x+.2-r.cam.position.x,d.p.z-r.cam.position.z).length()<1.1 and r.out_till<0. and r.act.is_empty() and r.job.is_empty():
		r.crowd.home(fallen)
		r._lights_out(.5)
