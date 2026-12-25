extends "res://scripts/rooms/frights/own.gd"
## Fear of clowns (MARCO). What was made to be funny, when nobody is there to find it funny. He can still trust what he hears of the one that
## hunts him: none of this is that one, and none of it moves behind his back (that is what the dolls do).
##   laugh    the painted heads in the stall begin to turn and laugh by themselves. Then the drum runs down, and they stop with their mouths to him
##   honk     a rubber horn, once, right behind him, at the height of a hand that hangs down. There is nothing
##   balloon  a red balloon comes round the corner by itself, at the height of a face, without hurry. It bursts when it has nearly reached him
const Forms:=preload("res://scripts/rooms/forms.gd")
const STOPS:=6.9                             # when the drum has run down
var toy:Node3D
var skin:Node3D
var spot:=Vector3.ZERO
var saw:=-1.
var bits:=[]                                 # what is left of it: [node, speed, spin]
var burst_at:=-1.

func names()->Array:return ["laugh","honk","balloon"]
func loud()->Array:return ["balloon"]
func shown()->Array:return ["balloon"]
func _init(room):
	super(room)
	read(["arcade/laugh","arcade/heads_stop","arcade/honk","arcade/burst","foley/cloth4"])
	_make()

func _make():
	toy=Node3D.new()
	r.view.add_child(toy)
	toy.position=Vector3(1.2,1.5,-3.4)           # in the first picture, for the card
	skin=Node3D.new()
	toy.add_child(skin)
	var red:=Forms.stuff("7e1214",.16)
	red.rim_enabled=true
	red.rim=.5
	var ball:=SphereMesh.new()
	ball.radius=.5
	ball.height=1.
	ball.radial_segments=40
	ball.rings=22
	Forms.put(skin,ball,red).scale=Vector3(.27,.32,.27)
	var neck:=CylinderMesh.new()
	neck.top_radius=.022
	neck.bottom_radius=.006
	neck.height=.045
	Forms.put(skin,neck,red,Vector3(0,-.168,0))
	Forms.put(skin,ball,red,Vector3(0,-.194,0)).scale=Vector3(.022,.012,.022)
	var way:=[]
	for i in 12:way.append(Vector3(.018*sin(i*1.1)*minf(1.,i*.3),-.196-.085*i,.014*cos(i*.8)*minf(1.,i*.3)))
	Forms.put(skin,Forms.pipe(way,.0011,5),Forms.stuff("b5ab95",.9))
	for i in 7:
		var n:=Forms.put(toy,Forms.block(Vector3(.05+.012*(i%3),.0012,.028+.01*(i%2)),.0005,1),red)
		n.hide()
		bits.append([n,Vector3.ZERO,Vector3.ZERO])

func begin():toy.hide()

func _mid()->Vector3:return r.heads.global_position+r.heads.global_basis.z*.3+Vector3(0,1.4,0)
func _open(p:Vector3)->bool:
	var q:=Vector2(p.x,p.z)
	return r._collide(Vector3(p.x,r.cam.position.y,p.z),q).distance_to(q)<.02
## No row of machines between him and it.
func _clear(p:Vector3)->bool:
	var a:=Vector2(r.cam.position.x,r.cam.position.z)
	var b:=Vector2(p.x,p.z)
	for q:Rect2 in r.BLOCKS:
		for e in [[q.position,q.end],[Vector2(q.end.x,q.position.y),Vector2(q.position.x,q.end.y)]]:
			if Geometry2D.segment_intersects_segment(a,b,e[0],e[1])!=null:return false
	return true
func _sees(p:Vector3)->bool:return r.cam.is_position_in_frustum(p) and _clear(p)

func may(kind:String)->bool:
	match kind:
		"laugh":return _mid().distance_to(r.cam.position)<15. and _mid().distance_to(r.cam.position)>1.6
		"honk":return r.going<1.9
		"balloon":
			if toy.visible or r.seeker.at.distance_to(Vector2(r.cam.position.x,r.cam.position.z))<4.5:return false
			var near:=8.5
			var found:=false
			for p:Vector3 in f.how.spots:
				var far:float=p.distance_to(r.cam.position*Vector3(1,0,1))
				if far<3.4 or far>=near or _sees(p+Vector3(0,1.5,0)) or not _open(p) or not _clear(p):continue
				near=far
				spot=p
				found=true
			return found
	return true

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

func _laugh(u:float,_dt:float,first:bool):
	if first:
		r.heads.sweep(true)
		sound("arcade/laugh",_mid(),0.)
		at(STOPS,func():
			sound("arcade/heads_stop",_mid(),3.)
			r.heads.stop_at(r.cam.position))
	f._over(STOPS+3.4)

func _honk(_u:float,_dt:float,first:bool):
	if first:
		sound("arcade/honk",f._back(.85,.25*f.side)+Vector3(0,.72,0),1.)
		r.bearing.startle(.55 if not calm() else .2)
	f._over(2.2)

func _balloon(u:float,dt:float,first:bool):
	if first:
		saw=-1.
		burst_at=-1.
		toy.position=spot+Vector3(0,1.56,0)
		toy.rotation=Vector3.ZERO
		skin.show()
		toy.show()
	if burst_at>=0.:
		var v:=u-burst_at
		for q in bits:
			q[1]+=Vector3(0,-5.2,0)*dt
			q[1]*=1.-dt*2.4
			var floor:float=.004-toy.position.y
			if q[0].position.y>floor:
				q[0].position+=q[1]*dt
				q[0].rotation+=q[2]*dt
				q[0].position.y=maxf(q[0].position.y,floor)
			else:q[0].rotation=Vector3(0,q[0].rotation.y,0)
		if v>1.6:f._over(0.)
		return
	var to:Vector3=(r.cam.position-toy.position)*Vector3(1,0,1)
	var far:=to.length()
	if saw<0. and _sees(toy.position):saw=u
	# As fast as warm air in a corridor. And always his way.
	if saw>=0.:
		var next:=toy.position+to.normalized()*dt*lerpf(.12,.46,smoothstep(0.,2.5,u-saw))
		if _open(next):toy.position=next
	toy.position.y=1.56+.035*sin(u*1.3)
	skin.rotation=Vector3(.05*sin(u*.9),u*.22,.06*sin(u*1.1+1.))
	if saw<0. and u>40. or far>12.:
		toy.hide()
		f._over(0.)
	elif saw>=0. and (far<1.05 or u-saw>13. and _sees(toy.position)):_bursts(u)

func _bursts(u:float):
	burst_at=u
	skin.hide()
	sound("arcade/burst",toy.position,9.)
	jolt(1.)
	f.log_[-1].append("burst")
	for i in bits.size():
		bits[i][0].show()
		bits[i][0].position=Vector3(.05*sin(i*2.),.06*cos(i*3.),.05*cos(i*2.))
		bits[i][1]=Vector3(sin(i*2.4)*1.7,.6+.5*sin(i*5.),cos(i*2.4)*1.7)
		bits[i][2]=Vector3(7.+i,5.*sin(i*3.),6.)

## What is left of it lies there. It has been here all along.
func always(_dt:float):
	if burst_at>=0. and f.at<0. and toy.position.distance_to(r.cam.position)>9. and not _sees(toy.position):
		toy.hide()
		burst_at=-1.
		for q in bits:q[0].hide()
