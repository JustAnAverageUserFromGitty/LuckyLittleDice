extends "res://scripts/rooms/f042_legs.gd"
## One of those that live in every greenhouse and every bathroom: as wide as a palm with its legs, and most of that is legs.
## They are the big ones of f042_legs.gd, the same joints and the same hair, at a fifty-fifth of the size, and here there is a body to them.
## What frightens people most about it is not how it looks but how it goes: fast, in curves, and it stops where nobody expects it
## (Frontiers in Behavioral Neuroscience 2024 and 2021). Half a metre in a second is what the quick ones do.
##   on      chart -> [place, up] in its parent's space, metres. A floor, or his own arm. Its feet are set down there and stay where they are
##   at, way, speed, and walk(dt)      where on the chart, which way it faces (0: along +y of the chart), how fast
##   hang(dt, k)                       on its thread, head down. k 1: it climbs, head up
const K:=.0182
var k_:=K                                  # this one's
const STRIDE:=.034                        # from one step of a foot to the next
const OUT:=[[.42,2.30],[1.02,2.00],[1.80,1.72],[2.55,2.30]]     # each pair: how far round from the front, and how far out it stands
var on:=Callable()
var at:=Vector2.ZERO
var way:=0.
var speed:=0.
var cycle:=0.
var here:=[]                               # where on the chart each foot stands
var was:=[]
var swings:=[]
var high:=[]
var still:=0.                              # how long it has not moved
var flips:=-1.                             # below 0: it stands on something
var dim:Decal
var rough:=1.                              # on the thread: how much its legs fight for hold
static var _small:=[]
static var _trunk:ArrayMesh
static var coat:ShaderMaterial

func _init(r,into:Node3D=null,big:=1.):
	super(r)
	k_=K*big
	if _small.is_empty():
		for k in 5:_small.append(_part(k,.16,4.))
		_trunk=_body()
		coat=ShaderMaterial.new()
		coat.shader=preload("res://scripts/rooms/f042_leg.gdshader")
		coat.set_shader_parameter("pale",Vector3(.052,.034,.022))
		coat.set_shader_parameter("rim",.35)
		coat.set_shader_parameter("dark",Vector3(.007,.005,.004))
	for i in 8:for k in 5:
		nodes[i][k].mesh=_small[k]
		nodes[i][k].material_override=coat
	if into!=null:all.reparent(into,false)
	all.scale=Vector3.ONE*k_
	var b:=MeshInstance3D.new()
	b.name="Trunk"
	b.mesh=_trunk
	b.material_override=coat
	all.add_child(b)
	nodes.append([b])
	var black:=Forms_.stuff("050403",.12)
	for s in [-1.,1.]:
		for q in [[.045,.115,.022],[.095,.095,.016],[.055,.075,.013],[.105,.060,.013]]:
			var e:=SphereMesh.new()
			e.radius=q[2]
			e.height=q[2]*2.
			e.radial_segments=8
			e.rings=4
			Forms_.put(b,e,black,Vector3(s*q[0],.075+(q[1]-.06)*.9,.375-(.02 if q[2]<.02 else 0.)))
	# What little light there is doesn't get under it.
	dim=Decal.new()
	dim.size=Vector3(3.8,1.6,4.3)
	var g:=GradientTexture2D.new()
	g.gradient=Gradient.new()
	g.gradient.set_color(0,Color(0,0,0,.86))
	g.gradient.set_color(1,Color(0,0,0,0))
	g.fill=GradientTexture2D.FILL_RADIAL
	g.fill_from=Vector2(.5,.5)
	g.fill_to=Vector2(.5,.02)
	g.width=64
	g.height=64
	dim.texture_albedo=g
	dim.albedo_mix=1.
	all.add_child(dim)
	for i in 8:
		here.append(Vector2.ZERO)
		was.append(Vector2.ZERO)
		swings.append(false)
		high.append(0.)
const Forms_:=preload("res://scripts/rooms/forms.gd")

## Two parts with a waist between them, short hair, and the two feelers in front.
func _body()->ArrayMesh:
	var r:=RandomNumberGenerator.new()
	r.seed=77
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var made:={"n":0}
	for q in [[-.17,.62,.205,.80,.55],[-.98,.84,.300,.92,.62]]:         # from where on z, how long, how wide, how flat, where it is widest
		var rings:=14
		var sides:=16
		var from:int=made.n
		for j in rings+1:
			var u:=j/float(rings)
			var w:float=q[2]*pow(maxf(0.,sin(PI*pow(u,log(.5)/log(q[4])))),.62)
			for i in sides+1:
				var a:=TAU*(i%sides)/sides
				st.set_color(Color(0,0,.1 if q[0]>-.5 else .5))
				st.set_uv(Vector2(a/TAU,.30+.4*u if q[0]>-.5 else u))
				st.set_normal(Vector3(cos(a),sin(a)/q[3],cos(PI*u)*-.9).normalized())
				st.add_vertex(Vector3(cos(a)*w,sin(a)*w*q[3]+(.05 if q[0]<-.5 else .02),q[0]+u*q[1]))
		for j in rings:for i in sides:
			var c:=from+j*(sides+1)+i
			for e in [c,c+sides+1,c+1,c+1,c+sides+1,c+sides+2]:st.add_index(e)
		made.n+=(rings+1)*(sides+1)
	for i in 420:                                                        # and the fur of the hind part
		var u:=r.randf_range(.06,.96)
		var a:=r.randf()*TAU
		var w:float=.300*pow(maxf(0.,sin(PI*pow(u,log(.5)/log(.62)))),.62)
		var root:=Vector3(cos(a)*w,sin(a)*w*.92+.05,-.98+u*.84)
		var out:=(Vector3(cos(a),sin(a),0)+Vector3(0,0,-.9)).normalized()
		var side:=out.cross(Vector3(r.randf()-.5,r.randf()-.5,r.randf()-.5)).normalized()*.004
		var tall:=r.randf_range(.05,.11)
		for e in [[root+side,0.],[root-side,0.],[root+out*tall,1.]]:
			st.set_color(Color(1,e[1],.5))
			st.set_uv(Vector2(a/TAU,u))
			st.set_normal(out)
			st.add_vertex(e[0])
		for e in 3:st.add_index(made.n+e)
		made.n+=3
	return st.commit()

## How big it is this time, and how thick its legs are for that.
func grown(big:float,fat_:=1.):
	k_=K*big
	fat=fat_
	all.scale=Vector3.ONE*k_

func show(yes:bool):all.visible=yes

func hip(i:int)->Vector3:
	var l:Dictionary=legs[i]
	return body*Vector3(l.side*(.13-.01*absf(l.pair-1.5)),-.02,.21-.105*l.pair)

func dir()->Vector2:return Vector2(sin(way),cos(way))
func _home(i:int)->Vector2:
	var l:Dictionary=legs[i]
	var a:float=way+l.side*OUT[l.pair][0]
	return at+Vector2(sin(a),cos(a))*OUT[l.pair][1]*k_

## Set down here, on all its feet.
func stand(where:Vector2,to:float):
	at=where
	way=to
	flips=-1.
	speed=0.
	still=0.
	for i in 8:
		here[i]=_home(i)
		swings[i]=false
		high[i]=0.
	_stands()
	show(true)

func walk(dt:float):
	t+=dt
	at+=dir()*speed*dt
	cycle+=speed*dt/(STRIDE*k_/K)
	still=0. if speed>.01 else still+dt
	for i in 8:
		var l:Dictionary=legs[i]
		var ph:=fposmod(cycle+.5*((l.pair+(1 if l.side>0. else 0))%2)+.05*l.pair,1.)
		if speed>.01 and ph<.5:
			if not swings[i]:
				swings[i]=true
				was[i]=here[i]
			here[i]=(was[i] as Vector2).lerp(_home(i)+dir()*STRIDE*k_/K*.25,smoothstep(0.,1.,ph/.5))
			high[i]=.34*sin(PI*ph/.5)
		else:
			if swings[i] and speed<=.01:here[i]=(here[i] as Vector2).lerp(_home(i),1.-exp(-dt*34.))
			else:swings[i]=false
			high[i]=move_toward(high[i],0.,dt*6.)
	_stands()
	if still>.18:
		# It has stopped, and feels what is in front of it.
		for i in 2:
			var w:=t*9.+i*2.4
			legs[i].foot+=(legs[i].up as Vector3)*(.30+.25*sin(w))*smoothstep(.18,.40,still)+body.basis.z*.22*sin(w*.7)
			_pose(i,legs[i])

## Where the chart says that its feet and its body are.
func _stands():
	var q:Array=on.call(at)
	var up:Vector3=(q[1] as Vector3).normalized()
	var f:Vector3=((on.call(at+dir()*.006)[0] as Vector3)-(on.call(at-dir()*.006)[0] as Vector3)).slide(up).normalized()
	body=Transform3D(Basis(up.cross(f),up,f),(q[0] as Vector3)/k_+up*(.42+.03*sin(cycle*TAU*2.)))
	pole=up
	_trunk_at()
	for i in 8:
		var l:Dictionary=legs[i]
		var g:Array=on.call(here[i])
		l.up=(g[1] as Vector3).normalized()
		l.foot=(g[0] as Vector3)/k_+(l.up as Vector3)*high[i]
		l.bend=(hip(i)-(l.foot as Vector3)).slide(l.up).normalized()*.85
		_pose(i,l)

func _trunk_at():
	nodes[8][0].transform=body
	dim.visible=flips<0.
	dim.transform=Transform3D(body.basis,body.origin-body.basis.y*.55)

## On a thread that comes down to `end` (parent's space). round: how it has turned about it. climbs 0..1: which end is up.
func hang(dt:float,end:Vector3,round_:float,climbs:float):
	t+=dt
	flips=climbs
	var b:=Basis(Vector3.UP,round_)*Basis(Vector3.RIGHT,PI*.5-PI*climbs)
	# It holds on by what is behind it when it hangs, and by its front feet when it climbs.
	body=Transform3D(b,end/k_-b*Vector3(0,.10,lerpf(-1.05,.95,climbs)))
	pole=b.y
	_trunk_at()
	for i in 8:
		var l:Dictionary=legs[i]
		var s:float=l.side
		var w:float=t*(7.+l.pair*1.3)+i*2.1
		var to:Vector3=[Vector3(s*1.25,-.75,1.75),Vector3(s*2.05,-.55,.85),Vector3(s*1.75,-.45,-.55),Vector3(s*1.35,-.25,-1.85)][l.pair]
		# feeling about, each for itself, and wildly when it has just been stopped
		to+=Vector3(s*.16*sin(w*.8),.14*sin(w),.18*cos(w*.9))+Vector3(s*.45*sin(w*4.1),.4*cos(w*3.7),.4*sin(w*4.6))*rough
		if i==6:to=to.lerp(Vector3(.02,.10,-2.15),1.-climbs)                # one hind foot keeps the thread
		if climbs>0. and l.pair<2:
			var saw:=fposmod(t*5.2+.25*i,1.)
			to=to.lerp(Vector3(s*.05,.10,1.35+.75*(1.-saw if saw>.25 else saw*4.-.25)),climbs)
		l.up=b.y
		l.bend=-(b*to).slide(b.y).normalized()*.9
		l.foot=body*to
		_pose(i,l)
