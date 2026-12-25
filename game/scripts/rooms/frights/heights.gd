extends "res://scripts/rooms/frights/own.gd"
## Fear of heights. Nobody comes and nothing takes hold of him. It is what one thinks of up here, happening: how long a fall lasts, a floor that
## is only laid on, and one's own start where one must not start.
##   nut    one of the bolts that hold all this together rolls past his boots, over the edge, and is gone. He has time to think about it. Then it lands, far too late
##   gives  the piece of grating he stands on drops by the breadth of a finger, with a bang, and holds
##   crow   one has slept behind the top of the sign. It leaves right past his face, and he has nowhere to step back to
const HIGH:=19.
const FALL:=1.97                              # seconds, for nineteen metres
var nut:Node3D
var bird:Node3D
var wings:=[]
var a:=Vector3.ZERO
var b:=Vector3.ZERO
var c:=Vector3.ZERO
var low:=0.                                   # how far the floor has gone down under him
var tilt:=0.
var ticks:=0
var side:=1.

func names()->Array:return ["nut","gives","crow"]
func loud()->Array:return ["gives","crow"]
func shown()->Array:return ["crow"]
func _init(room):
	super(room)
	make()
	read(["gantry/nut","gantry/click3","gantry/clink0","gantry/clink1","gantry/plate_hangs","gantry/creak1","gantry/creak3","foley/cloth3","foley/cloth6"])

func make():
	var kit=r.place.kit
	var steel:Material=kit.plain("eceeea",.5,.1)
	nut=kit.node(r.view,Vector3(84.,.02,-10.))
	# as long as a finger, across the way it rolls: shank, thread, and the six-sided head on one end
	kit.rod(nut,[Vector3(-.050,0,0),Vector3(.062,0,0)],.0105,steel,12)
	kit.rod(nut,[Vector3(.018,0,0),Vector3(.060,0,0)],.0120,steel,6)
	kit.rod(nut,[Vector3(-.066,0,0),Vector3(-.049,0,0)],.0215,steel,6)
	var black:StandardMaterial3D=kit.plain("1b1d22",.55)
	black.cull_mode=BaseMaterial3D.CULL_DISABLED
	black.roughness=1.
	black.metallic_specular=.08
	bird=kit.node(r.view,Vector3(84.,2.,-10.))
	# from the tip of the beak (forward is -z) to the end of the tail
	kit.turned(bird,[Vector2(0,.235),Vector2(.008,.215),Vector2(.014,.185),Vector2(.032,.165),Vector2(.037,.135),Vector2(.034,.105),Vector2(.052,.05),Vector2(.060,-.01),Vector2(.050,-.08),Vector2(.028,-.14),Vector2(.0,-.17)],black,Vector3.ZERO,Vector3(-PI*.5,0,0),12)
	_sheet(bird,[Vector3(-.016,.004,.11),Vector3(.016,.004,.11),Vector3(.062,.0,.29),Vector3(.022,.002,.305),Vector3(-.022,.002,.305),Vector3(-.062,.0,.29)],black)
	for s in [-1.,1.]:
		var arm:Node3D=kit.node(bird,Vector3(s*.035,.026,-.035))
		_sheet(arm,[Vector3(0,0,-.055),Vector3(s*.19,.012,-.085),Vector3(s*.20,.0,.095),Vector3(s*.09,.0,.125),Vector3(0,0,.115)],black)
		var hand:Node3D=kit.node(arm,Vector3(s*.19,.010,0))
		_sheet(hand,[Vector3(0,0,-.085),Vector3(s*.13,0,-.070),Vector3(s*.255,0,-.010),Vector3(s*.20,0,.012),Vector3(s*.235,0,.045),Vector3(s*.175,0,.052),Vector3(s*.19,0,.090),Vector3(s*.125,0,.080),Vector3(s*.11,0,.115),Vector3(0,0,.095)],black)
		wings.append([arm,hand,s])

func _sheet(to:Node3D,edge:Array,m:Material):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flat:=PackedVector2Array(edge.map(func(p):return Vector2(p.x,p.z)))
	for i in Geometry2D.triangulate_polygon(flat):
		st.set_normal(Vector3.UP)
		st.set_uv(flat[i])
		st.add_vertex(edge[i])
	var q:=MeshInstance3D.new()
	q.mesh=st.commit()
	q.material_override=m
	to.add_child(q)

func begin():
	nut.hide()
	bird.hide()

func _on_the_deck()->bool:
	if r.changing>=0 or not r.hooking.is_empty() or r.other_x<98. or r.place.truck.visible and absf(r.place.truck.position.z-r.Z)<40.:return false
	for q in r.Gantry.PARTS:if r.cam.position.x<q[0]-.9 and r.cam.position.x>q[1]+1.0:return true
	return false

func may(kind:String)->bool:
	if not _on_the_deck():return false
	var to:=ahead()
	match kind:
		"nut":return absf(to.x)>.75 and r.pitch<-.12 and r.pitch>-1.
		"gives":return r.going>.4
		"crow":return absf(to.x)>.6 and absf(r.pitch)<.5
	return true

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

## Over the bars, one after another: it rattles on every one. Towards the sign, where the deck ends and nothing keeps anything back.
func _nut(u:float,_dt:float,first:bool):
	const ROLLS:=1.55
	if first:
		side=signf(ahead().x)
		a=Vector3(r.cam.position.x+side*1.25,.0175,-9.86)      # far enough ahead that he sees it without looking for it
		b=Vector3(a.x+side*.95,.0175,r.Z-r.Gantry.HALF-.006)
		nut.show()
		ticks=0
		sound("gantry/nut",a,-13.,1.25)
	if u<ROLLS:
		var k:=u/ROLLS
		k=k*(1.18-.18*k)
		var way:=(b-a).normalized()
		nut.position=a.lerp(b,k)+Vector3(0,.0016*absf(sin(k*a.distance_to(b)/.034*PI)),0)
		nut.basis=Basis(Vector3.UP,atan2(-way.x,-way.z)+.12*sin(u*7.))*Basis(Vector3.RIGHT,-k*a.distance_to(b)/.0175)
		var n:=int(k*22.)
		if n>ticks:
			ticks=n
			sound("gantry/click3",nut.position,-27.+3.*sin(n*1.7),randf_range(1.9,2.2))
	elif u<ROLLS+FALL:
		var v:=u-ROLLS
		nut.position=b+Vector3(side*.22*v,-4.9*v*v,-.10*minf(v*4.,1.))
		nut.rotation+=Vector3(.31,.12,.05)
	else:
		if nut.visible:
			nut.hide()
			sound("gantry/clink0",Vector3(r.cam.position.x+side*1.2,-HIGH+.3,-10.6),3.,.9)
			at(u+.21,func():sound("gantry/clink1",Vector3(r.cam.position.x+side*1.5,-HIGH+.3,-10.7),-4.,1.05))
	f._over(ROLLS+FALL+1.6)

## A clip has let go of it at one corner. It lies on its beams all the same.
func _gives(u:float,_dt:float,first:bool):
	if first:
		side=[-1.,1.].pick_random()
		var here_:=Vector3(r.cam.position.x,0.,r.Z)
		sound("gantry/plate_hangs",here_,3.,1.12)
		sound("gantry/creak3",here_,-6.,.9)
		jolt(.8)
		r.quake=.8
		at(.55,func():sound("gantry/nut",here_+Vector3(.2,0,.2),-9.))
		at(.55+FALL,func():sound("gantry/clink1",Vector3(here_.x,-HIGH+.3,-10.),-2.,.95))
	var k:=0. if calm() or r.soft else 1.
	low=.034*k*(1.-exp(-u*38.))*(1.-smoothstep(1.7,2.9,u))
	tilt=.030*side*k*(1.-exp(-u*26.))*(1.+.5*exp(-u*4.)*cos(u*31.))*(1.-smoothstep(1.7,2.9,u))
	r.cam.position.y-=low
	r.cam.rotation.z+=tilt
	f._over(3.4)

const PAST:=.34                               # seconds until it is at his face
func _crow(u:float,_dt:float,first:bool):
	if first:
		var to:=ahead()
		a=Vector3(r.cam.position.x+to.x*1.35,3.78,-10.78)
		b=r.cam.position+to*.52+Vector3(0,.07,.06)
		c=Vector3(b.x-to.x*1.6,b.y-1.1,b.z+5.5)
		bird.show()
		sound("gantry/creak1",a,-14.,1.6)
		for i in 9:at(.02+i*.105+.012*(i%2),func():sound("foley/cloth%d"%[3,6][i%2],bird.position,(2. if i<4 else -3.)-i*1.6,1.55+.07*(i%3)))
		at(PAST-.10,func():jolt(1.))
	var p:Vector3
	var way:Vector3
	if u<PAST:
		var k:=u/PAST
		var m_:=Vector3(lerpf(a.x,b.x,.35),4.02,lerpf(a.z,b.z,.45))
		p=a.lerp(m_,k).lerp(m_.lerp(b,k),k)
		way=(m_-a).lerp(b-m_,k)
	else:
		var k:=(u-PAST)/1.5
		var m_:=b+Vector3(-ahead().x*.2,-.25,1.3)
		p=b.lerp(m_,k).lerp(m_.lerp(c,k),k)+Vector3(0,1.6*k*k,0)
		way=(m_-b).lerp(c-m_,k)+Vector3(0,.8*k,0)
	bird.position=p
	bird.basis=Basis.looking_at(way.normalized(),Vector3.UP)*Basis(Vector3.BACK,.35*sin(u*9.))
	var beat:=u*TAU*(8.6 if u<.9 else 6.2)
	for w in wings:
		w[0].rotation.z=w[2]*(.18+.85*sin(beat))
		w[1].rotation.z=w[2]*(.10+.75*sin(beat-1.05))
	if u>1.8 and bird.visible:bird.hide()
	f._over(2.4)
