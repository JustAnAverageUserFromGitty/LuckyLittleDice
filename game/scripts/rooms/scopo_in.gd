extends RefCounted
## The end of Scopophobia, as the user wanted it (25 December 2026): "all you see is all the people who are around you", at every window and at
## the door, and they try to break it and get in. The last picture is the windows and the door coming open, and then it is dark.
## They never make a sound but for their hands. The gentle version: nobody strikes anything. They stand there, and it opens.
## scopo.gd calls frame() from the moment they take their step (u: seconds since he went to the window).
const FROM:=9.1                                # all of them, one step
const KNOB:=10.7                               # somebody tries the door
const SECOND:=12.7                             # the blind of the other window lets go
const BLOWS:=[13.5,14.75,15.9,16.75,17.45,18.05,18.6,19.1,19.55,19.95,20.3,20.6]
const SIDES:=[14.1,15.35]
const GAP:=17.45                               # from here on it no longer shuts
const STOPS:=20.95                             # and then they stop
const OPENS:=22.35
const DARK:=23.92
const FACE:=-13.02                             # where one stands who has his hands on the glass
const END:=Vector3(-17.34,1.60,6.03)
var r
var town
var from:Transform3D
var front:Dictionary
var wins:=[]                                   # {b: blind, at, way (outwards), half, up}
var at_glass:=[]                               # {f, side windows' index, spot, yaw, beat, off}
var at_door:=[]
var rest:=[]
var said:={}
var kick:=-9.
var kicks:=0
var last_step:=0.
var odds:=RandomNumberGenerator.new()
var struck:=0                                  # tests: how many hands
var heard:=0.
var light:=1.                                  # so many against the glass: it gets dark in here

func _init(room):
	r=room
	town=r.town
	odds.seed=404

func once(n:String)->bool:
	if said.has(n):return false
	said[n]=true
	return true

func _child(f)->bool:return f.p.bones.get_bone_global_rest(f.p._id.pelvis).origin.y<.75

func start():
	from=r.cam.global_transform
	front=r.doors.filter(func(q):return q.name=="mine front")[0]
	front.way=-1.
	for q in [[r.WINDOW,Vector3.RIGHT,.95],[Vector3(-13.5,1.475,8.9),Vector3.RIGHT,.95],[Vector3(-15.5,1.525,11.),Vector3.BACK,.60],[Vector3(-15.5,1.525,1.),Vector3.FORWARD,.60]]:
		var best={}
		for b in town.kit.blinds:
			if best.is_empty() or (b.at as Vector3).distance_to(q[0])<(best.at as Vector3).distance_to(q[0]):best=b
		wins.append({"b":best,"at":q[0],"way":q[1],"half":q[2],"up":1. if wins.is_empty() else 0.,"snap":-1.})
	# Who goes where. The nearest five are already on their way to the glass he looks through.
	var left:Array=town.folk.duplicate()
	for z in [-.92,.92,-.46,.46]:_send(left,0,z,true)
	# Side by side, as they stand: no two of them cross on the way.
	var who:=at_glass.map(func(q):return q.f)
	who.sort_custom(func(a,b):return a.p.global_position.z<b.p.global_position.z)
	at_glass.sort_custom(func(a,b):return a.spot.z<b.spot.z)
	for i in who.size():at_glass[i].f=who[i]
	for q in [Vector3(FACE,0,5.80),Vector3(FACE+.02,0,6.36),Vector3(-12.55,0,6.62),Vector3(-12.52,0,6.08),Vector3(-12.55,0,5.50),Vector3(-12.05,0,6.35),Vector3(-12.02,0,5.80)]:
		var f=_take(left,q,false,["man_still","man_tee","man_jog","woman_old"])
		if f!=null:at_door.append({"f":f,"spot":q,"yaw":-PI*.5,"there":false,"beat":odds.randf()})
	# And the others behind those, as far as one can see.
	for w in [1,2,3]:
		for z in ([-.90,-.45,.0,.45,.90] if w==1 else [-.42,.0,.42]):_send(left,w,z,false)
	# Behind the glass there is no gap: they stand where he would see between the others, row after row.
	var used:=[Vector3(FACE,0,3.1)]
	for q in at_glass+at_door:used.append(q.spot)
	var spots:=[]
	for x in [-12.50,-12.02,-11.5,-10.95,-10.3,-9.6]:
		for i in 7:
			for side in [-1,1]:
				var on:float=6.+side*(2.9+(i-3)*.36+.09*sin(i*7.+x*5.))
				var q:=Vector3(x+.09*sin(i*3.+x*9.),0,END.z+(on-END.z)*(x-END.x)/(-13.5-END.x))
				if absf(q.z-6.)<1.0 and q.x<-11.6 or not r._free(Vector2(q.x,q.z),.24):continue
				if used.all(func(e):return Vector2(e.x-q.x,e.z-q.z).length()>.47):
					used.append(q)
					spots.append(q)
	left.sort_custom(func(a,b):return not _child(a) and _child(b))
	for i in mini(left.size(),spots.size()):rest.append({"f":left[i],"spot":spots[i],"yaw":atan2(END.x-spots[i].x,END.z-spots[i].z),"there":false})
	for i in range(spots.size(),left.size()):rest.append({"f":left[i],"spot":Vector3(-8.+.6*(i%3),0,-1.+.7*i),"yaw":-PI*.5,"there":false})

func _take(left:Array,q:Vector3,near:bool,who:=[]):
	var best=null
	var by:=1e9
	for f in left:
		if _child(f):continue
		var d:float=Vector2(f.p.global_position.x-q.x,f.p.global_position.z-q.z).length()
		if not near:d=-Vector2(f.p.global_position.x-r.WINDOW.x,f.p.global_position.z-r.WINDOW.z).length()
		# The first ones through the door: grown, in dark sleeves. They come very close.
		if who.has(f.o.get("who","")):d-=60.*(who.size()-who.find(f.o.who))
		if d<by:
			by=d
			best=f
	left.erase(best)
	return best

func _send(left:Array,w:int,off:float,walks:bool):
	var o:Vector3=wins[w].way
	var along:=Vector3.UP.cross(o)
	var spot:Vector3=wins[w].at*Vector3(1,0,1)+o*.48+along*off
	var f=_take(left,spot,walks)
	if f==null:return
	at_glass.append({"f":f,"w":w,"spot":spot,"yaw":atan2(-o.x,-o.z),"there":false,"walks":walks,"beat":odds.randf_range(.0,1.),"pace":odds.randf_range(.52,.86),"off":[odds.randf_range(-.05,.05),odds.randf_range(-.12,.12)]})

## Until the second blind goes up there is one window he can see them through.
func _out_of_sight(p:Vector3,half:=1.3)->bool:
	var a:Vector3=r.cam.global_position
	if p.x<-13.4:return true
	var z:=lerpf(a.z,p.z,(-13.5-a.x)/(p.x-a.x))
	if absf(z-r.WINDOW.z)>half:return true
	for y in [.3,.9,1.55]:if r.cam.is_position_in_frustum(p+Vector3.UP*y):return false
	return true

## Both hands flat on it. When they strike, one and then the other.
func _hands(q:Dictionary,u:float,hard:float):
	var f=q.f
	var o:Vector3=wins[q.w].way
	var along:=Vector3.UP.cross(o)
	var inv:Transform3D=f.p.global_transform.affine_inverse()
	var k:float=f.p.scale.y
	for s in [-1,1]:
		var c:float=fposmod(u*q.pace*(1.+.7*hard)+q.beat+(.5 if s>0 else 0.),1.)
		var back:=0.
		if hard>.02:
			back=(smoothstep(.0,.55,c)*(1.-smoothstep(.80,.90,c)))*.26*clampf(hard,.35,1.)
			var key:="h%d"%s
			if c>.88 and not q.get(key,false):
				q[key]=true
				struck+=1
				if r.t-heard>.045:
					heard=r.t
					var p:Vector3=q.spot+Vector3(0,1.45,0)-o*.4
					r.sound("bang%d"%odds.randi_range(0,7),p,lerpf(-17.,-6.,hard),odds.randf_range(1.35,1.75))
					if odds.randf()<.22:r._at(load("res://audio/night/clang_glass.wav"),p,-19.+7.*hard,odds.randf_range(.5,.62))
			elif c<.5:q[key]=false
		# in a bay of the window, not on its frame
		var half:float=wins[q.w].half-.09
		var x:=clampf(Vector3(q.spot-wins[q.w].at).dot(along)-s*.185*signf(along.dot(f.p.global_basis.x))*-1.+q.off[0],-half,half)
		var y:float=clampf(1.50+q.off[1]+.10*s*q.off[1]*8.,1.06,1.95)*lerpf(1.,k,.6)
		var on:Vector3=wins[q.w].at*Vector3(1,0,1)+along*x+Vector3(0,y+back*.35,0)+o*(.035+back)
		f._hold(s,inv*on,inv.basis*Vector3(0,1.,0)+Vector3(-.18*s,0,0),inv.basis*o,.03,Vector3(.8*s,-1.,-.2),1.)
	f.p.lean=f.p.lean.lerp(Vector3(.13+.05*hard*sin(u*5.+q.beat*9.),0,.05*sin(q.beat*20.)),.12)

func _blind(w:Dictionary,k:float,wave:=0.):
	var b:Dictionary=w.b
	var open_:float=lerpf(0.,b.tall-.02,k)
	b.node.get_child(0).scale.y=maxf(.02,1.-open_/b.tall)
	b.node.get_child(0).position.y=-(b.tall+.03)*.5*b.node.get_child(0).scale.y
	b.bar.position.y=-(b.tall+.05)+open_+wave

func _snap(i:int,u:float,at:float,hit:=false):
	var w:Dictionary=wins[i]
	if u<at:return
	if once("snap%d"%i):
		r.sound("blind_drop",w.at,2.,1.3)
		r._later(.16,r.sound.bind("blind_snap",w.at+Vector3.UP*.5,1.))
		if hit:r.shock.strike("stare",-3.)
	var v:=u-at
	_blind(w,smoothstep(0.,.19,v),.03*sin(v*38.)*exp(-v*5.)*float(v>.19))
	w.up=1.

## Nobody is put where somebody stands, and whoever is in the way of the ones who come to the glass steps aside for them.
func _free_of(q:Dictionary)->bool:
	for f in town.folk:
		if f!=q.f and f.p.visible and Vector2(f.p.global_position.x-q.spot.x,f.p.global_position.z-q.spot.z).length()<.42:return false
	# nor where one of them is about to walk
	for c in at_glass:
		if c.walks and not c.there and c!=q:
			var at:Vector3=c.f.p.global_position
			if Vector2(q.spot.x,q.spot.z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(q.spot.x,q.spot.z),Vector2(at.x,at.z),Vector2(c.spot.x,c.spot.z)))<.44:return false
	return Vector2(town.stranger.global_position.x-q.spot.x,town.stranger.global_position.z-q.spot.z).length()>.42

func _off(p:Vector3,a:Vector3,b:Vector3)->float:
	var me:=Vector2(p.x,p.z)
	return me.distance_to(Geometry2D.get_closest_point_to_segment(me,Vector2(a.x,a.z),Vector2(b.x,b.z)))

func _step_aside():
	var come:=at_glass.filter(func(q):return q.walks and not q.there).map(func(q):return [q.f.p,q.spot])
	for q in at_door+rest+at_glass:
		if q.has("aside") and q.f.p.there:q.f.p.turning=true
		if q.there or q.get("walks",false) or q.has("aside"):continue
		var me:Vector3=q.f.p.global_position
		for c in come:
			var at:Vector3=c[0].global_position
			var way:Vector3=((c[1] as Vector3)-at)*Vector3(1,0,1)
			var to_me:Vector3=(me-at)*Vector3(1,0,1)
			var along:=clampf(to_me.dot(way.normalized()),0.,minf(way.length()+.35,1.6))
			var off:=to_me-way.normalized()*along
			if off.length()>.50:continue
			q.aside=true
			# The nearest place that is free, more to the side than back.
			var best=null
			var by:=9.
			for i in 48:
				var to:Vector3=me+Vector3(0,0,1).rotated(Vector3.UP,TAU*(i%16)/16.)*(.34+.24*(i/16))
				var cost:float=(to-me).length()+.12*absf(to.x-me.x)
				if cost>=by or not r._free(Vector2(to.x,to.z),.22):continue
				if come.any(func(e):return _off(to,e[0].global_position,e[1])<.46):continue
				if not town.folk.all(func(f):return f==q.f or not f.p.visible or Vector2(f.p.global_position.x-to.x,f.p.global_position.z-to.z).length()>.38):continue
				by=cost
				best=to
			if best!=null:
				q.f.p.turning=false          # or he keeps turning back to the window instead of going
				q.f.p.walk_to(best,1.2)
			break

func frame(u:float,dt:float):
	if from==Transform3D():start()
	var mild:bool=r.mild
	var cam:Camera3D=r.cam
	light=lerpf(1.,.60 if mild else .44,smoothstep(SECOND-.5,SIDES[1]+1.5,u))
	# ---- they
	if u>FROM and once("step"):
		for q in at_glass:if q.walks:q.f.p.walk_to(q.spot,1.6)
		town.stranger.walk_to(Vector3(FACE,0,3.1),1.15)
		for i in 7:r._at(r.steps.pick("res://audio/steps/grass") if false else load("res://audio/scopo/slam%d.wav"%(i%2)),Vector3(-11.4,0,1.4+.6*i),-17.,.55+.03*i)
	if u>FROM-1.1 and u<SECOND-.35:_step_aside()          # they feel them coming
	var hard:=0.
	if not mild:hard=clampf((u-SECOND)/6.5,.0,1.) if u<STOPS else 0.
	for q in at_glass:
		var p=q.f.p
		if q.walks:
			if u>FROM+.1 and p.global_position.distance_to(q.spot)<.10 and not q.there:      # standing still beforehand is not having arrived
				q.there=true
				if "came" in OS.get_cmdline_user_args():print("CAME ",snappedf(u,.01)," ",q.spot)
				p.face(q.yaw)
			if q.there or p.global_position.distance_to(q.spot)<.12:_hands(q,u,hard)
		else:
			if not q.there and u>KNOB and (_out_of_sight(p.global_position) and _out_of_sight(q.spot) and _free_of(q) or u>SECOND-.35):
				q.there=true
				q.f.stand_at(q.spot,q.yaw)
			if q.there:_hands(q,u,hard)
	for q in at_door+rest:
		if not q.there and u>KNOB-.6 and (_out_of_sight(q.f.p.global_position) and _out_of_sight(q.spot) and _free_of(q) or u>SECOND-.35):
			q.there=true
			q.f.stand_at(q.spot,q.yaw)
	var st=town.stranger
	if st.there and u>FROM+1. and once("st"):st.face(-PI*.5)
	st.watch=cam.position
	# ---- the blinds
	_snap(1,u,SECOND,true)
	for i in 2:_snap(2+i,u,SIDES[i])
	# ---- the door
	if u>KNOB and once("knob"):r.sound("rattle",front.at,-5.,1.)
	if u>KNOB+1.05 and once("knob2"):r.sound("rattle",front.at,-2.,1.12)
	if not mild:
		for i in BLOWS.size():
			if u>BLOWS[i] and once("blow%d"%i):
				kick=u
				kicks+=1
				r.sound("slam%d"%(i%2),front.at,lerpf(-3.,4.,i/11.),odds.randf_range(.86,1.))
				if i in [3,6,9]:r.sound("split" if i==9 else "strain",front.at,-1.,.9)
				if r.bearing!=null:r.bearing.startle(.30+.05*i)
	var open_:=0.
	var since:=u-kick
	open_=(.028+.006*kicks)*exp(-since*7.)*absf(cos(since*21.))
	if not mild and u>GAP:open_+=.055*smoothstep(GAP,GAP+.1,u)
	if u>OPENS:open_=maxf(open_,1.-pow(1.-clampf((u-OPENS)/(.62 if not mild else 1.05),0.,1.),2.))
	front.open=open_
	front.to=open_
	front.v=0.
	r._pose_door(front)
	# fingers round the edge of it
	if not mild and u>GAP+.35 and u<OPENS+.1:
		for i in 2:
			var f=at_door[i].f
			var edge:Vector3=front.leaf.global_transform*Vector3(.03,[1.42,.96][i],.985)
			var inv:Transform3D=f.p.global_transform.affine_inverse()
			f._hold(1 if i==0 else -1,inv*edge,inv.basis*Vector3(-1.,.15,-.2),inv.basis*Vector3(.2,.2,1.),.85,Vector3(.4,-1.,-.3),smoothstep(GAP+.35,GAP+.8,u))
	# ---- and when it opens
	if u>STOPS and once("stops"):
		r.shock.hush(1.3)
		for n in ["breath","cello"]:r.still(n,0.,8.)
	if u>OPENS-.55 and once("click"):r._at(load("res://audio/night/switch_off.wav"),front.at,-6.,.7)
	if u>OPENS:
		var k:=smoothstep(0.,.55 if not mild else 1.,u-OPENS)
		for w in wins:if w.b.has("sash"):w.b.sash.position.y=1.12*k
		if once("opens"):
			r.shock.strike("stare",2.,true)
			for w in wins:r.sound("blind_lift",w.at,2.,.7)
			r._at(load("res://audio/night/door_creak_open.wav"),front.at,2.,1.7)
			if not mild:
				var way:=[Vector3(-16.80,0,6.05),Vector3(-15.8,0,5.65),Vector3(-15.5,0,6.35),Vector3(-14.9,0,5.85),Vector3(-14.,0,6.1),Vector3(-13.6,0,6.),Vector3(-13.3,0,5.8)]
				for i in at_door.size():
					at_door[i].f.p.hands.clear()
					at_door[i].f.p.velocity=2.4
					r._later(.05+.11*i,at_door[i].f.p.walk_to.bind(way[i],4.3))
		if not mild:
			# through the windows, with both arms
			for q in at_glass:
				var inv:Transform3D=q.f.p.global_transform.affine_inverse()
				var o:Vector3=wins[q.w].way
				for s in [-1,1]:
					# Only through the opening. Whoever stands at the edge of it takes the sill with the outer hand, to climb in.
					var along:=Vector3.UP.cross(o)
					var half:float=wins[q.w].half
					var mine_:float=Vector3(q.spot-wins[q.w].at).dot(along)
					var x:float=mine_+s*.13*signf(along.dot(q.f.p.global_basis.x))
					var sill:=absf(x)>half-.30
					var p:Vector3=wins[q.w].at*Vector3(1,0,1)+along*clampf(x,-half+.13,half-.13)+Vector3(0,.93 if sill else 1.40+.8*q.off[1],0)-o*(.03 if sill else lerpf(-.06,.54,k))
					q.f._hold(s,inv*p,inv.basis*(-o)+Vector3(0,-.25 if sill else .25,0),Vector3(0,1,0),.55 if sill else .12,Vector3(.8*s,-1.,-.2),1.)
				q.f.p.lean=q.f.p.lean.lerp(Vector3(.52,0,0),k)
			# and the ones who come through the door already have their hands out for him
			for i in mini(4,at_door.size()):
				var f=at_door[i].f
				var way_:=smoothstep(.12+.1*i,.5+.1*i,u-OPENS)
				var inv:Transform3D=f.p.global_transform.affine_inverse()
				var at:Vector3=inv*(cam.position+Vector3(0,-.12,0))
				var d:=at.limit_length(minf(at.length(),9.))
				for s in [-1,1]:
					var to_:Vector3=Vector3(.16*s,1.36+.10*sin(i*2.+s),0)+Vector3(d.x,0,d.z).normalized()*(.80+.05*s)
					f._hold(s,to_,Vector3(d.x,0,d.z).normalized()+Vector3(0,.32,0),Vector3(0,1,0),.06+.07*i,Vector3(.8*s,-1.,-.2),way_)
	# ---- he
	_he(u,dt)
	if u>10.95 and once("what"):r.say("What do you want from me?",2.8)
	if not mild and u>16.3 and once("stop"):r.say("Stop looking at me!",2.2)
	if u>11.4 and once("sounds"):
		r.still("breath",.8,.3)
		if not mild:r.still("cello",.7,.12)
	if not mild and u>12.9 and once("build"):r.shock.build(STOPS-12.9)

func _he(u:float,dt:float):
	var cam:Camera3D=r.cam
	var a:Vector3=from.origin
	var k:=smoothstep(FROM+.55,FROM+2.6,u)
	var j:=smoothstep(12.75,16.3,u)
	var p:=a.lerp(Vector3(-14.75,1.60,4.75),k).lerp(END,j)
	# back, back, and the wall
	var gone:=Vector2(p.x-cam.position.x,p.z-cam.position.z).length()
	last_step+=gone
	if last_step>.52:
		last_step=0.
		r.steps.land(r,"wood",p-Vector3(0,1.6,0),.75)
	p.y=1.60-.035*absf(sin(u*3.4))*(smoothstep(.1,.5,gone/maxf(dt,.001)))+.005*sin(r.t*2.3)
	cam.position=p
	# Where he looks. Whoever moves the mouse looks elsewhere: it only pulls.
	var at:Vector3=r.WINDOW
	if u>KNOB:at=front.at+Vector3(0,.35,0)
	if u>SECOND+.05:at=wins[1].at
	if u>SIDES[0]+.1:at=wins[2].at
	if u>SIDES[1]+.1:at=wins[3].at
	if u>SIDES[1]+1.35:at=front.at+Vector3(0,.35,0)
	var d:=at-p
	var want:=Vector2(atan2(-d.x,-d.z),atan2(d.y,Vector2(d.x,d.z).length()))
	var pull:=5.2 if u<SIDES[1]+2.2 else .35 if u<STOPS+.5 else 4.5
	r.yaw=lerp_angle(r.yaw,want.x,1.-exp(-dt*pull))
	r.pitch=lerpf(r.pitch,want.y,1.-exp(-dt*pull))
	r.pitch=clampf(r.pitch,-.7,.6)
	cam.rotation=Vector3(r.pitch,r.yaw,.004*sin(r.t*1.3))
	r.last_view=Vector2(r.pitch,r.yaw)
	cam.fov=lerpf(cam.fov,62.,1.-exp(-dt*1.2))
