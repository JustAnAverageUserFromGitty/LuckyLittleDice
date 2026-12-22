extends RefCounted
## The man at the door of the place where he hides (Scopophobia). He knows. He throws himself at it, hammers on it, tears boards out of it,
## puts his arm through the hole, and tries to break the door across the middle. And then, from one moment to the next, he stops.
## scopo.gd asks frame() while he stands there, with the seconds since he got to it. The door is made in pieces for this: scopo_town.gd, h.wreck.
const SLAMS:=[.05,4.72]
const FISTS:=[.80,1.08,1.33,1.55,1.75,1.94,2.12]
const SHAKES:=[3.05,4.25]
const RIPS:=[6.35,7.95,8.95]                  # one board after another
const ARM:=[9.30,11.55]                       # his arm comes in
const BREAKS:=[11.75,13.15]                   # both hands on the upper half
const STOPS:=13.35                            # nothing. Not a sound
const LEAVES:=15.40
const AGAIN:=6.75                             # there are no boards left to tear the second time: this much is left out
var room
var h:={}
var open:=0.                                  # how far the door has come open under him
var bend:=0.
var quiet:=false
var flying:=[]
var said:={}
var odds:=RandomNumberGenerator.new()
var t:=0.
var skip:=false
var hit:=0.                                   # the last blow, fading
var stand:=.62

func _init(r):
	room=r
	odds.seed=31

func start(hide_:Dictionary):
	h=hide_
	said.clear()
	quiet=false
	open=0.
	hit=0.
	stand=.80
	skip=h.has("wreck") and h.wreck.boards.any(func(q):return not q.visible)

func once(n:String)->bool:
	if said.has(n):return false
	said[n]=true
	return true

## A place on the door, in the world: how far from the hinge, how high, how far out in front of it.
func spot(z:float,y:float,out:float)->Vector3:
	return (h.leaves[0][0] as Node3D).to_global(Vector3(out*h.wreck.front,y,z))
func outward()->Vector3:
	var o:Vector3=h.wreck.out
	return o

func _sound(n:String,p:Vector3,db:float,pace:=1.):room.sound(n,p,db,pace*odds.randf_range(.96,1.04))

func time(u:float)->float:return u+AGAIN if skip and u>2.35 else u

## How hard he is at it right now: 0 between two blows, 1 when only somebody holding on keeps it shut.
func force(u:float)->float:
	u=time(u)
	var k:=0.
	for q in SLAMS:k=maxf(k,1.-smoothstep(.0,.45,absf(u-q-.2)))
	if u>FISTS[0]-.1 and u<FISTS[-1]+.2:k=maxf(k,.55)
	if u>SHAKES[0] and u<SHAKES[1]:k=1.
	for q in RIPS:k=maxf(k,smoothstep(q-.75,q-.4,u)*(1.-smoothstep(q,q+.15,u)))
	if u>ARM[0] and u<ARM[1]:k=maxf(k,.7)
	if u>BREAKS[0] and u<BREAKS[1]:k=1.
	return k

func _hand(s,side:int,at:Vector3,tips:Vector3,back:Vector3,grip:float,w:=1.,curl:=[]):
	var f:=tips.normalized()
	var b:=back.slide(f).normalized()
	s.hands[side]={"at":Transform3D(Basis(b.cross(-f),b,-f),at),"grip":grip,"w":w,"pole":Vector3(1.*side,-.7,-.2)}
	if not curl.is_empty():s.hands[side].curl=curl

## His fingers go in past the edge of a board and hook it from behind; the palm and the thumb stay out there with him.
## on: whose place it is given in (the door, or the half or the board that moves). away: the side the edge looks to.
func _hook(s,side:int,on:Node3D,y:float,z:float,away:float,firm:float,w:float):
	var o:=outward()
	var across:=on.global_basis.z.normalized()*away
	var at:=on.to_global(Vector3(.105*h.wreck.front,y,z))+across*.022
	_hand(s,side,at,-o+Vector3(0,.10,0),across,.8,w,[.42+.42*firm,.46+.42*firm,.50+.42*firm,.54+.42*firm,.75])
	s.hands[side].pole=Vector3(.9*side,-.5,-.8)

## Both hands on board i. In a louvred door they go in between two slats, from above.
func _take(s,side:int,i:int,y:float,strain:float,w:float):
	var m:float=side*h.wreck.hand
	var b:Node3D=h.wreck.boards[i]
	if h.wreck.has("whole"):
		_hook(s,side,b,y-h.wreck.cut,.078*m,m,strain,w)
		return
	_hand(s,side,b.to_global(Vector3(.105*h.wreck.front,[1.565,1.81,1.30][i]-h.wreck.cut,.15*m)),-outward()+Vector3(0,-.12,0),Vector3.UP,.8,w,[.42+.4*strain,.46+.4*strain,.50+.4*strain,.54+.4*strain,.7])
	s.hands[side].pole=Vector3(.9*side,-.5,-.8)

## Everything he does to it. held: somebody is holding it shut from the inside.
func frame(s,u:float,dt:float,held:bool):
	t+=dt
	var real:=u
	u=time(u)
	var o:=outward()
	var across:=((h.leaves[0][0] as Node3D).global_basis.z).normalized()
	var mid:float=h.wreck.mid
	var hand_:float=h.wreck.hand               # which way his left is along the door
	var far_:float=0. if h.wreck.has("whole") else 1.
	var shake:float=room._walk_motion()
	var eye_:Vector3=room.cam.position
	hit=maxf(0.,hit-dt*3.4)
	var near:=.60
	var lean:=.10
	var pull:=0.
	var mouth:=.34
	s.hands.clear()
	s.nod=s.nod.lerp(Vector3.ZERO,1.-exp(-dt*7.))
	if u<STOPS:
		var from:=spot(mid,1.35,.1)
		# All of him, twice. The second time he goes back for it first.
		for i in 2:
			var q:float=SLAMS[i]
			var back:=smoothstep(q-.42,q-.16,u)*(1.-smoothstep(q-.12,q,u)) if i==1 else 0.
			var on:=smoothstep(q-.12,q,u)*(1.-smoothstep(q+.22,q+.55,u))
			near=lerpf(near,1.02,back)
			near=lerpf(near,.36,on)
			lean+=.16*on
			if on>.01:
				for side in [-1,1]:
					_hand(s,side,spot(mid+.24*side*hand_,1.50,.075+.05*far_),Vector3.UP+across*.2*side*hand_,o,.25,on)
					s.hands[side].pole=Vector3(1.2*side,-.3,-1.)
			if u>=q and once("slam%d"%i):
				_blow(1.,held)
				_sound("slam%d"%i,from,9.)
				_sound(["yell1","scream0"][i],s.head(),3.)
				if i==0:_crack()
		# Fists, left and right, faster and faster.
		for i in FISTS.size():
			var q:float=FISTS[i]
			var side:=1 if i%2==0 else -1
			if u>q-.30 and u<q+.24:
				var up:=smoothstep(q-.30,q-.10,u)*(1.-smoothstep(q-.075,q,u))
				var where:=spot(mid+.17*side*hand_+.05*sin(i*2.1),1.50+.10*sin(i*3.7),.062+.30*up)+Vector3.UP*.17*up
				_hand(s,side,where,Vector3.UP-o*.25*up,o+Vector3.UP*.3*up,1.,smoothstep(q-.30,q-.18,u)*(1.-smoothstep(q+.12,q+.24,u)))
				lean+=.05*(1.-up)
			if u>=q and once("fist%d"%i):
				_blow(.45+.05*i,held)
				_sound("bang%d"%(i%4),spot(mid,1.5,.05),6.+.4*i)
		if u>1.0 and once("scream1"):_sound("scream1",s.head(),5.)
		if u>1.0 and u<2.7:mouth=1.
		# He takes it by the gap and shakes it.
		if u>SHAKES[0]-.35 and u<SHAKES[1]+.12:
			var k:=smoothstep(SHAKES[0]-.35,SHAKES[0],u)*(1.-smoothstep(SHAKES[1],SHAKES[1]+.12,u))
			var jerk:=sin(u*27.)*.6+sin(u*41.)*.4
			near=lerpf(near,.50+.035*jerk,k)
			pull=maxf(pull,k*(.55+.45*jerk))
			for side in [-1,1]:_take(s,side,0,1.46+.10*side,.8,k)
			s.nod=Vector3(-.08*jerk*k,0,0)
			if once("rattle"):
				_sound("rattle",from,6.)
				_sound("strain",s.head(),2.)
		# Boards. His nails first, then his fingers behind the edge, then all his weight.
		for i in 3:
			var q:float=RIPS[i]
			var b:Node3D=h.wreck.boards[i]
			if u>q-1.05 and u<q+.40 and not said.has("gone%d"%i):
				var k:=smoothstep(q-1.05,q-.72,u)
				var strain:=smoothstep(q-.62,q,u)
				var jerk:=absf(sin((u-q)*11.))*strain
				var z:float=h.wreck.at[i]
				near=lerpf(near,.42+.16*strain,k)
				lean=lerpf(lean,-.10*strain+.06,k)
				pull=maxf(pull,.35*jerk)
				b.rotation.z=-h.wreck.front*(.05+.20*strain)*jerk
				for side in [-1,1]:
					var y:float=1.44+.13*side
					_take(s,side,i,y,strain,k)
				if u>q-.95 and once("claw%d"%i):_sound("claw",spot(z,1.4,.0),2.,1.+.12*i)
				if u>q-.60 and once("rip%d"%i):
					_sound("rip%d"%(i%2),spot(z,1.4,.0),8.,1.-.05*i)
					_sound("strain",s.head(),0.,1.1)
			if u>=q and once("gone%d"%i) and b.visible:
				_blow(.8,held)
				_throw(b,o,across*(1. if i==1 else -1.))
			if u>=q and u<q+.40:
				near=lerpf(near,.72,sin(PI*clampf((u-q)/.40,0.,1.)))          # it comes away in his hands
		# And there he is.
		if u>RIPS[0]+.18 and once("screech0"):_sound("screech0",s.head(),6.)
		if u>RIPS[1]+.15 and once("screech2"):_sound("screech2",s.head(),6.)
		if u>RIPS[0]+.10 and u<RIPS[0]+1.1 or u>RIPS[1]+.1 and u<RIPS[1]+.7:
			mouth=1.
			near=minf(near,.34)
			lean=.24
			s.nod=Vector3(-.10,0,.16*sin(u*9.))
		# His arm, up to the shoulder. It can't quite get there.
		if u>ARM[0]-.25 and u<ARM[1]+.25:
			var k:=smoothstep(ARM[0]-.25,ARM[0]+.35,u)*(1.-smoothstep(ARM[1]-.05,ARM[1]+.25,u))
			var deep:float=clampf((eye_-spot(mid,1.4,0.)).dot(-o)-.27,-.03,.62)
			var claw:=absf(sin(u*6.1))
			var goal:=spot(mid-.02,1.42,.10).lerp(spot(mid+.05*sin(u*4.3),1.40+.05*sin(u*7.1),-deep-.05*claw),k)
			_hand(s,1,goal,-o+Vector3(0,.10-.25*claw,0),Vector3.UP+across*.25*sin(u*3.),.2,minf(1.,k*3.),[.08+.55*claw,.05+.60*claw,.10+.60*claw,.16+.55*claw,.15+.35*claw])
			_hook(s,-1,h.leaves[0][0],1.36,h.wreck.edge,1.,1.,minf(1.,k*3.))
			near=lerpf(near,.20,k)
			lean=lerpf(lean,.26,k)
			s.nod=Vector3(.05,.45*k,.30*k)                 # his cheek against the boards
			mouth=.55+.45*claw
			if once("reach"):_sound("screech1",s.head(),6.)
			if u>10.5 and once("reach2"):_sound("yell2",s.head(),5.)
			if fposmod(u,.52)<dt:_sound("claw",goal,-7.,1.7)
		# The whole door, across the middle.
		if u>BREAKS[0]-.2 and u<STOPS:
			var k:=smoothstep(BREAKS[0]-.2,BREAKS[0]+.1,u)
			var strain:=smoothstep(BREAKS[0],BREAKS[1],u)
			var jerk:=absf(sin((u-BREAKS[0])*7.5))
			near=lerpf(near,.40+.18*strain*jerk,k)
			lean=lerpf(lean,.05-.18*jerk*strain,k)
			pull=maxf(pull,.4*jerk)
			bend=maxf(bend*(1.-dt*1.5),strain*(.10+.26*jerk)) if h.wreck.has("top") else 0.
			for side in [-1,1]:
				var way:float=side*h.wreck.hand
				var top_:Node3D=h.wreck.get("top",h.leaves[0][0])
				_hook(s,side,top_,1.40-(h.wreck.cut if h.wreck.has("top") else 0.),h.wreck.far if way>0. else h.wreck.edge,-way,1.,k)
			mouth=.6+.4*jerk
			if once("split"):
				_sound("split",from,9.)
				_sound("strain",s.head(),3.,.9)
			if u>12.55 and once("last"):_sound("scream0",s.head(),8.,1.05)
			if u>BREAKS[0]+1.15 and once("gives"):_blow(1.,held)
		if hit>.3 and room.bearing!=null and once("jolt%d"%int(u*6.)):room.bearing.startle(.5*hit*(1. if held else .7))
		s.watch=eye_
	else:
		# He has stopped. His arms hang down. He stands there as if somebody had called him, and looks at nothing.
		if once("quiet"):
			quiet=true
			room.shock.hush()
			room.hid.risk=0.
		var v:=u-STOPS
		near=lerpf(.42,.66,smoothstep(.2,1.2,v))
		lean=.0
		mouth=.05
		s.watch=null if v>.35 else eye_
		s.nod=Vector3(-.16,0,.24*smoothstep(.55,.95,v))
		bend=lerpf(bend,.07,1.-exp(-dt*3.))
	# His jaw needs room: the head goes back as it opens, or it would go into his collar.
	if u<STOPS:s.nod.x=lerpf(s.nod.x,-.34*mouth,1.-exp(-dt*12.))
	if h.wreck.has("top"):h.wreck.top.rotation.z=-h.wreck.front*bend
	# The door gives as far as he is let.
	var goal_:float=(pull*(.035 if held else .15)+.02*hit*sin(real*60.)) if not quiet else 0.
	open=lerpf(open,goal_,1.-exp(-dt*26.))
	s.velocity=0.
	s.lean.x=lerpf(s.lean.x,lean,1.-exp(-dt*14.))
	near+=.10*far_
	stand=lerpf(stand,near,1.-exp(-dt*(20. if u<STOPS else 4.)))
	var p:=spot(mid,0.,stand)
	s.global_position=s.global_position.lerp(Vector3(p.x,0.,p.z),1.-exp(-dt*22.))
	s.face(atan2(-o.x,-o.z),3.)
	if room.maw!=null:
		room.maw.rate=14.
		room.maw.want=mouth
	return real>=LEAVES-(AGAIN if skip else 0.)

func _blow(k:float,held:bool):
	hit=maxf(hit,k)
	room.bearing.startle((.75 if held else .5)*k)

## The first blow leaves a crack from edge to edge: from here on it is two halves that still hold together.
func _crack():
	if h.wreck.has("whole") and h.wreck.whole.visible:
		h.wreck.whole.hide()
		h.wreck.low.show()
		h.wreck.top.show()
		bend=0.

func _throw(b:Node3D,o:Vector3,side:Vector3):
	var g:=b.global_transform
	b.hide()
	var f:Node3D=b.duplicate()
	room.view.add_child(f)
	f.show()
	f.global_transform=g
	flying.append({"n":f,"v":o*2.3+side*1.9+Vector3.UP*1.7,"w":(side*-.6+o*.4+Vector3(0,.5,0)).normalized(),"spin":7.,"for":0.})
	# splinters come in as well
	for i in 9:
		var c:MeshInstance3D=room.town.kit.box(room.view,Vector3.ZERO,Vector3(.006,odds.randf_range(.02,.075),.009),h.wreck.stuff)
		c.global_position=g*Vector3(0,odds.randf_range(.15,.6),0)
		c.set_meta("no_touch",true)
		flying.append({"n":c,"v":-o*odds.randf_range(.3,1.5)+Vector3(odds.randfn(0.,.5),odds.randf_range(.2,1.4),odds.randfn(0.,.5)),"w":Vector3(odds.randfn(),odds.randfn(),odds.randfn()).normalized(),"spin":odds.randf_range(6.,20.),"for":0.})

## What flies, falls and lies there.
func fall(dt:float):
	for q in flying:
		if q.spin<=0. or not is_instance_valid(q.n):continue
		var n:Node3D=q.n
		q.v.y-=9.8*dt
		n.global_position+=q.v*dt
		n.global_basis=(Basis(q.w,q.spin*dt)*n.global_basis).orthonormalized()
		var floor_:=.05
		if n.global_position.y<floor_:
			n.global_position.y=floor_
			if absf(q.v.y)>1.4 and not (n is MeshInstance3D):room._at(load("res://audio/night/wood_tap.wav"),n.global_position,-4.,.7)
			q.v=Vector3(q.v.x*.45,-q.v.y*.22,q.v.z*.45)
			q.spin*=.45
			if q.v.length()<.35:
				q.spin=0.
				var y:=n.global_basis.y                      # and flat
				n.global_basis=Basis(Quaternion(y,y.slide(Vector3.UP).normalized()))*n.global_basis if y.slide(Vector3.UP).length()>.05 else n.global_basis

func done(s):
	s.hands.clear()
	s.nod=Vector3.ZERO
	s.lean=Vector3.ZERO
	s.watch=null
	open=0.

## Whole again: he has been caught, and it begins once more.
func mend():
	for q in flying:if is_instance_valid(q.n):q.n.queue_free()
	flying.clear()
	bend=0.
	open=0.
	quiet=false
	for one in room.town.hides:
		if not one.has("wreck"):continue
		for b in one.wreck.boards:
			b.show()
			b.rotation.z=0.
		if one.wreck.has("whole"):
			one.wreck.whole.show()
			one.wreck.low.hide()
			one.wreck.top.hide()
			one.wreck.top.rotation.z=0.
