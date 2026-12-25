extends "res://scripts/rooms/frights/own.gd"
## Fear of spiders. The big one is never seen whole. These are the ones that everybody has met: small, quick, and suddenly there.
##   leaf    something with many legs lets itself down beside him. It is a dry leaf on a thread
##   runs    one crosses the floor in front of him, stops in the middle, and runs again when he comes nearer
##   sleeve  he feels something: it comes round his hand from below, stops on the back of it, and goes up his sleeve
##   thread  one falls down right in front of his face and hangs there, with all its legs out
const Spider:=preload("res://scripts/rooms/house_spider.gd")
const Chart:=preload("res://scripts/rooms/arm_chart.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const Silk:=preload("res://scripts/rooms/f042_silk.gd")
var one                                        # the animal, on the floor or on its thread
var his                                        # the same, on his arm
var chart
var string:MeshInstance3D
var leaf:Node3D
var p:=Vector3.ZERO
var goals:=[]                                  # [where on the chart, how fast, how long it stays there]
var waits:=0.
var fallen:=-9.
var down:=Vector3.ZERO
var round_:=0.
var brushes:=-9.

func names()->Array:return ["leaf","runs","sleeve","thread"]
func loud()->Array:return ["thread"]
func shown()->Array:return ["runs","sleeve","thread"]
func _init(room):
	super(room)
	read(["web/rasp0","web/rasp1","web/pluck1","web/pluck3","web/twang","scopo/gasp"])
	one=Spider.new(r,null,1.55)
	chart=Chart.new(r.arms[1].arm)
	his=Spider.new(r,r.arms[1].arm)
	his.on=chart.on
	var st:SurfaceTool=r.silk.begin()
	r.silk.line(st,[Vector3.ZERO,Vector3(0,.5,0),Vector3(0,1,0)],1.1,0.,0.)
	string=r.silk.net(st)
	_leaf_made()
	# in front of the first picture, for the card
	one.on=func(c:Vector2):return [Vector3(c.x,0,c.y),Vector3.UP]
	one.stand(Vector2(.2,-1.6),0.)
	leaf.position=Vector3(-.2,1.4,-1.5)
	chart.fresh()
	his.stand(Vector2.ZERO,0.)

func begin():
	for q in [one.all,his.all,string,leaf]:q.hide()

func _leaf_made():
	leaf=Node3D.new()
	r.view.add_child(leaf)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=0
	var odd:=RandomNumberGenerator.new()
	odd.seed=12
	for i in 7:
		# Every lobe has rolled itself up on the way to being dry, one more than the other.
		var a:=TAU*(i+.5)/7.+odd.randf_range(-.12,.12)
		var out:=Vector3(cos(a),0,sin(a))
		var side:=Vector3(-out.z,0,out.x)
		var long_:=odd.randf_range(.034,.047)
		var curl:=odd.randf_range(1.5,2.5)
		var at_:=out*.004
		var bend:=-.25
		for k in 9:
			var u:=k/8.
			var w:=.0062*sin(PI*minf(1.,u*.85+.13))*(1.+.22*sin(k*2.4+i))
			var f:=out*cos(bend)-Vector3.UP*sin(bend)
			var up:=f.cross(side).normalized()
			for s in [-1.,0.,1.]:
				st.set_uv(Vector2(s*.5+.5,u))
				st.set_normal((up*-1.+side*s*.5).normalized())
				st.add_vertex(at_+side*s*w+up*absf(s)*w*.45)
			if k>0:
				for e in [0,1]:for v in [n+e-3,n+e-2,n+e,n+e-2,n+e+1,n+e]:st.add_index(v)
			n+=3
			at_+=f*long_/8.
			bend+=curl/8.*(1.+u)*.75
	var dry:=StandardMaterial3D.new()
	dry.albedo_color=Color("5d3f24")
	dry.roughness=.85
	dry.cull_mode=BaseMaterial3D.CULL_DISABLED
	dry.backlight_enabled=true
	dry.backlight=Color(.16,.08,.03)
	Forms.put(leaf,st.commit(),dry)
	Forms.put(leaf,Forms.pipe([Vector3.ZERO,Vector3(.002,.012,.001),Vector3(0,.026,0)],.0009,5),dry)

func _clear(q:Vector3)->bool:return absf(q.x)<1.35 and q.z>-7.7 and q.z<-.35

func may(kind:String)->bool:
	if r.eye<1.5 or r.has_method("pumping") and not r.phase in ["chore","big"]:return false
	var fwd:=ahead()
	match kind:
		"leaf":
			p=r.cam.position+fwd.rotated(Vector3.UP,[-.30,.30].pick_random())*1.0
			return _clear(p) and absf(p.x)<.9 and absf(r.pitch)<.5
		"runs":
			if absf(fwd.z)<.85 or r.pitch>.25:return false
			p=Vector3(0,0,r.cam.position.z+signf(fwd.z)*2.75)
			return p.z>-6.2 and p.z<-.9
		"sleeve":
			var hand:Vector3=r.arms[1].arm.global_position
			return r.has_can and r.pouring.is_empty() and r.job.is_empty() and r.carried and (r.arms[1].arm as Node3D).visible and r.cam.is_position_in_frustum(hand) and off(hand)<38.
		"thread":
			p=r.cam.position+fwd*(.215+.28*r.going)
			return _clear(p) and _clear(r.cam.position+fwd*.7) and absf(r.pitch+.08)<.30 and r.pouring.is_empty() and r.falls.is_empty() and fwd.dot(-r.cam.global_basis.z)>.9
	return false

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

func _string(a:Vector3,b:Vector3):
	string.show()
	var d:=b-a
	string.transform=Transform3D(Basis(Quaternion(Vector3.UP,d.normalized()))*Basis.from_scale(Vector3(1,d.length(),1)),a)

## From goal to goal, never straight, and never at one speed.
func _go(who,dt:float)->bool:
	if waits>0.:
		waits-=dt
		who.speed=0.
		who.walk(dt)
		return false
	if goals.is_empty():return true
	var g:Array=goals[0]
	var to:Vector2=g[0]-who.at
	if to.length()<maxf(.006,g[1]*dt*1.3):
		waits=g[2]
		goals.pop_front()
		who.speed=0.
		who.walk(dt)
		return false
	var want:=atan2(to.x,to.y)+.55*sin(r.t*11.+to.length()*31.)*minf(1.,to.length()/.05)
	who.way=lerp_angle(who.way,want,1.-exp(-dt*22.))
	who.speed=g[1]*(.82+.3*sin(r.t*17.))
	who.walk(dt)
	return false

# ---------------------------------------------------------------- it is only a leaf

func _leaf(u:float,dt:float,first:bool):
	if first:
		fallen=-9.
		p.y=r.cam.position.y+.62
		round_=randf()*TAU
		leaf.show()
		sound("web/rasp0",p,-24.,1.3)
	if fallen<0.:
		# a hand's breadth, then it waits, then on. Threads let go in jerks
		var k:=0.
		for s in [0.,1.15,2.1,3.3]:k+=smoothstep(s,s+.55,u)
		var y:=p.y-.17*k
		round_+=dt*(.9*sin(u*.8)+.5)
		var sway:=Vector3(sin(u*1.7),0,cos(u*1.3))*.012
		leaf.position=Vector3(p.x,y,p.z)+sway
		leaf.rotation=Vector3(.10*sin(u*2.1),round_,.10*cos(u*1.9))
		var top:=Vector3(p.x,r.place._roof_y(p.x)-.02,p.z)
		_string(leaf.position+Vector3(0,.026,0),top)
		if u>4.2 and off(leaf.position)<24. or u>8.:
			fallen=u
			down=leaf.position
			string.hide()
			sound("web/pluck1",down,-19.,1.5)
			f.log_[-1].append("looked" if u<=8. else "missed")
	else:
		# It goes down the way leaves do, from side to side.
		var v:=u-fallen
		var under:float=(.81 if absf(down.x)>.60 and down.z>-6.5 else .012)
		var y:=maxf(under,down.y-.42*v-.10*sin(v*5.))
		var swing:=sin(v*3.4)*.13*(1. if y>under else 0.)
		if y>under:
			leaf.position=Vector3(down.x+swing*cos(round_),y,down.z+swing*sin(round_))
			leaf.rotation=Vector3(.7*cos(v*3.4)*cos(round_),round_+v*.6,.7*cos(v*3.4)*sin(round_))
		elif leaf.rotation.x!=2.9:
			leaf.position.y=under+.012
			leaf.rotation=Vector3(2.9,leaf.rotation.y,.2)
			sound("web/rasp1",leaf.position,-27.,1.7)
			f._over(0.)

# ---------------------------------------------------------------- over the floor

func _runs(u:float,dt:float,first:bool):
	if first:
		var s:float=[-1.,1.].pick_random()
		one.on=func(c:Vector2):return [Vector3(c.x,.002,c.y),Vector3.UP]
		one.grown(1.9,2.3)
		one.stand(Vector2(s*.86,p.z),-s*PI*.5)
		var toward:=signf(r.cam.position.z-p.z)
		goals=[[Vector2(s*.40,p.z+toward*.10),.42,.18],[Vector2(s*.06,p.z-toward*.06),.50,1.5],[Vector2(-s*.34,p.z+toward*.13),.55,.0],[Vector2(-s*.95,p.z-toward*.05),.62,0.]]
		waits=0.
		sound("web/rasp1",Vector3(s*.6,.1,p.z),-20.,1.6)
	# He comes nearer: it doesn't wait for him.
	if waits>.05 and goals.size()==2 and Vector2(r.cam.position.x-one.at.x,r.cam.position.z-one.at.y).length()<1.9:waits=.02
	if goals.size()==2 and waits<=0. and not f.log_[-1].has("on"):
		f.log_[-1].append("on")
		sound("web/rasp0",Vector3(one.at.x,.1,one.at.y),-19.,1.7)
	if _go(one,dt) or u>9.:
		one.show(false)
		f._over(0.)

# ---------------------------------------------------------------- up his sleeve

func _sleeve(u:float,dt:float,first:bool):
	chart.fresh()
	if first:
		chart.aim(r.cam.global_position)
		# From below, over the back of his hand. Where the thumb is there is no way.
		var s:float=chart.back
		his.stand(Vector2(s*.120,-.058),-s*PI*.5)
		goals=[[Vector2(s*.066,-.050),.22,.10],[Vector2(s*.006,-.032),.16,1.05],[Vector2(-s*.006,.050),.30,.25],[Vector2(-s*.016,.105),.34,.0],[Vector2(-s*.120,.175),.40,0.]]
		waits=0.
		brushes=-9.
		sound("web/rasp1",r.arms[1].arm.global_position,-25.,1.8)
	var gone:=_go(his,dt)
	if goals.size()==3 and waits<=0. and not f.log_[-1].has("feels"):
		# Now he has felt it.
		f.log_[-1].append("feels")
		r.bearing.startle(.45)
		sound("scopo/gasp",r.cam.global_position-Vector3(0,.1,0)+ahead()*.1,-13.,1.05)
		sound("web/tin",r.can_at.origin+Vector3(0,.2,0),-20.,1.1)
	if gone and brushes<0.:
		his.show(false)
		brushes=u
	if brushes>0.:f._over(brushes+1.2)
	if u>9.:
		his.show(false)
		f._over(0.)

# ---------------------------------------------------------------- in his face

func _thread(u:float,dt:float,first:bool):
	if first:
		round_=[-.55,.55].pick_random()
		var fwd:=ahead()
		round_+=atan2(-fwd.x,-fwd.z)
		p.y=r.cam.position.y-.012
		one.grown(1.55)
		one.show(true)
	# It lets itself fall, and brakes with the thread it is making.
	var y:=p.y
	if u<.30:y=p.y+.44*(1.-pow(u/.30,2.))
	else:
		var v:=u-.30
		y=p.y-.030*exp(-v*4.2)*sin(v*24.)
	if u>=.30 and not f.log_[-1].has("there"):
		f.log_[-1].append("there")
		jolt(1.)
		sound("web/twang",Vector3(p.x,p.y+.1,p.z),-4.,1.35)
		sound("web/rasp1",Vector3(p.x,p.y,p.z),3.,1.25)
		sound("shock/pin_last",Vector3(p.x,p.y,p.z),2.,.8)
		at(.62,func():sound("scopo/gasp",r.cam.global_position-Vector3(0,.1,0),-7.,1.))
	# He turns his head: it swings round after him and is in front of his eyes again. It hangs on what he wears, as they do.
	if u>.24 and u<2.6:
		var g:Transform3D=r.cam.global_transform
		var to_:Vector3=g*Vector3(0,-.006,-.205)
		p=p.lerp(to_,1.-exp(-dt*(9. if u<.6 else 14.)))
		y=lerpf(y,p.y+(y-p.y),1.)
	var climbs:=smoothstep(2.55,2.78,u)
	if u>2.72:
		y+=.52*pow(u-2.72,1.25)+.012*sin(u*33.)
		if not f.log_[-1].has("up"):
			f.log_[-1].append("up")
			sound("web/rasp0",Vector3(p.x,p.y+.2,p.z),-8.,1.5)
	one.rough=exp(-maxf(0.,u-.30)*3.2) if u>.2 else .7
	round_+=dt*(.22*cos(u*1.4))
	# He can't walk through it. He is the one who gives way.
	var from:Vector3=(r.cam.position-p)*Vector3(1,0,1)
	if u<2.1 and from.length()<.20 and from.length()>.01:
		var to:Vector2=Vector2(p.x,p.z)+Vector2(from.x,from.z).normalized()*.20
		to=r._collide(r.cam.position,to)
		r.cam.position.x=lerpf(r.cam.position.x,to.x,1.-exp(-dt*18.))
		r.cam.position.z=lerpf(r.cam.position.z,to.y,1.-exp(-dt*18.))
	var here:=Vector3(p.x,y,p.z)
	one.hang(dt,here,round_,climbs)
	_string(here,Vector3(p.x,r.place._roof_y(p.x)-.02,p.z))
	if u>4.2:
		one.show(false)
		string.hide()
		f._over(4.6)
