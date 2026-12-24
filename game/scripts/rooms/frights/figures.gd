extends "res://scripts/rooms/frights/own.gd"
## Fear of figures that look alive. Nobody living is ever in this hall: only what stands still while he looks.
##   sheet   a figure under a dust sheet stands where none stood. When he looks away it is nearer, and then it isn't there
##   starts  something behind him comes on by itself, plays a few bars and runs down. All the screens look at him
var s:Dictionary
var moves:=0
var seen:=false
var spot:=Vector3.ZERO

func names()->Array:return ["sheet","starts"]
func _init(room):
	super(room)
	read(["shop/runs_down","archive/relay","foley/cloth4"])
	r.arcade._sheet([60.,60.,0.])
	s=r.arcade.sheets[-1]

func _sees(p:Vector3)->bool:return r.cam.is_position_in_frustum(p) or r.cam.is_position_in_frustum(p-Vector3(0,.9,0))
## No row of machines between him and it: it is there to be found.
func _clear(p:Vector3)->bool:
	var a:=Vector2(r.cam.position.x,r.cam.position.z)
	var b:=Vector2(p.x,p.z)
	for q:Rect2 in r.BLOCKS:
		for e in [[q.position,q.end],[Vector2(q.end.x,q.position.y),Vector2(q.position.x,q.end.y)]]:
			if Geometry2D.segment_intersects_segment(a,b,e[0],e[1])!=null:return false
	return true
func _open(p:Vector3)->bool:
	var q:=Vector2(p.x,p.z)
	return r._collide(Vector3(p.x,r.cam.position.y,p.z),q).distance_to(q)<.02 and Vector2(r.seeker.at.x,r.seeker.at.y).distance_to(q)>1.5

func may(kind:String)->bool:
	if kind!="sheet":return true
	var near:=11.
	var found:=false
	for p:Vector3 in f.how.spots:
		var far:float=p.distance_to(r.cam.position*Vector3(1,0,1))
		if far<3.2 or far>=near or _sees(p+Vector3(0,1.4,0)) or not _open(p) or not _clear(p):continue
		near=far
		spot=p
		found=true
	return found

func play(kind:String,u:float,dt:float):call("_"+kind,u,dt,f._first())

func _stand(p:Vector3):
	var d:Vector3=r.cam.position-p
	s.yaw=atan2(d.x,d.z)
	s.turned=0.
	s.n.global_position=p
	s.n.rotation.y=s.yaw
	s.head.rotation.y=0.

func _sheet(u:float,_dt:float,first:bool):
	if first:
		moves=0
		seen=false
		_stand(spot)
	var here:bool=_sees(s.n.global_position+Vector3(0,1.4,0)) and _clear(s.n.global_position)
	if here:seen=true
	elif seen:
		seen=false
		var to:Vector3=(r.cam.position-s.n.global_position)*Vector3(1,0,1)
		var p:Vector3=s.n.global_position+to.normalized()*minf(1.5,to.length()-2.0)
		moves+=1
		if moves<=2 and to.length()>2.9 and _open(p) and not _sees(p+Vector3(0,1.4,0)):
			_stand(p)
			sound("foley/cloth4",p+Vector3(0,.6,0),-14.,.8)
			f.log_[-1].append("nearer")
		else:moves=9
	if moves==9 or u>45. and not here:
		if moves==9:sound("foley/cloth4",s.n.global_position+Vector3(0,.4,0),-8.,.7)
		s.n.global_position=Vector3(60,0,60)
		f._over(0.)

func _starts(_u:float,_dt:float,first:bool):
	if first:
		spot=f._back(5.,[-1.5,1.5].pick_random())+Vector3(0,1.1,0)
		sound("archive/relay",spot,-2.)
		sound("shop/runs_down",spot,1.)
		r.arcade.stare()
		r.bearing.startle(.6 if not calm() else .2)
	f._over(6.2)
