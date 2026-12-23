extends RefCounted
## Something that is in no script. It comes at another moment every time, or not at all, so nobody can learn where it is
## (the user, 2026-12-22: louder, random, unsettling. In 3D only, never at Pip's table).
##   face   he turns round, and somebody is right there. A third of a second, and there never was anybody
##   slam   something falls to right behind him. The room holds its breath. There is nothing
##   ear    somebody breathes at his ear, on one side, until he turns that way
## Those are the loud ones, and there is seldom more than one of them in a room. The quiet ones leave the rest to him:
##   steps    when he stops walking, somebody else takes one step more. The next time two, and nearer
##   rush     bare feet, running, from far behind him, right up to his back. They stop when he turns round, or at half a metre
##   glimpse  somebody stands at the edge of what he sees. When he looks there, nobody does
##   fingers  four long fingers lie round a corner. When he looks straight at them they let go, one by one. Nobody is behind it
##   moved    something he walked past stands exactly where he himself just stood. It is set down softly, behind him
##   far      a scream, a long way off, and for a while after it the building makes no sound at all
## A room asks for it with _frights(): {"may": Callable, "kinds": ["face","slam","ear"], "who": "man_still"}.
##   "spots": [Vector3, ...]   where feet can stand, for glimpse (or a Callable that says so).   "far": Vector3   where a scream would come from
##   "high": 1.34              how high they hold on, for fingers. The corners are the ones of room.walls, or "walls" of its own, or "edges": [[at, out, in, how thick], ...]. "proud": .022 when wood stands out from the wall there
##   "loud": 0                 never more than this many loud ones
## Gentler version, or flashes off: nobody appears, and what is heard is soft (shock.gd).
const People:=preload("res://scripts/rooms/people.gd")
const Lunge:=preload("res://scripts/rooms/lunge.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Long:=preload("res://scripts/rooms/long_hand.gd")
const LOUD:=["face","slam","ear"]
static var latest:=""                        # never the same kind twice running, not even in another room
static var off:=false                        # tests that count what is in the script
static var soon:=""                          # tests: this kind, as soon as it may
var r
var how:Dictionary
var man=null
var lamp:OmniLight3D
var own=null                                 # a room without a shock of its own
var next:=0.
var limit:=0.
var kind:=""
var left:=0
var views:=[]                                # [when, yaw], for how far he has turned
var at:=-9.
var ear:AudioStreamPlayer3D
var side:=1.
var from:=Vector3.ZERO
var way:=Vector3.FORWARD
var log_:=[]
var loud:=1
var count:=0                                 # steps so far, or how often he has stopped
var walked:=0.
var stopped:=0.
var due:=[]                                  # [when, how far behind him, dB]
var spot:=Vector3.ZERO
var quiet:=0.
var fresh:=false
var hands:={}                                # fingers: a right one and a left one
var edge:=[]                                 # [the corner, out of the side he sees, out of the side he does not]
var trail:=[]                                # [when, where his feet were], for moved
var thing:RigidBody3D
var held:=[]                                 # sounds that are read with the room

func _init(room,what:Dictionary):
	r=room
	how=what
	left=2+int(randf()<.5)
	loud=how.get("loud",1+int(randf()<.35))
	if not ("shock" in r and r.shock!=null and r.shock is Shock):own=Shock.new(r)
	for q in [["far","far"],["rush","near"]]:
		if q[0] in how.kinds:for i in 4:held.append(load("res://audio/shock/%s%d.wav"%[q[1],i]))
	if ("face" in how.kinds or "glimpse" in how.kinds) and not _shock().calm():
		# Built with the room, and far under it, in the open, so that the card gets to know him too. begin() takes him away.
		man=People.new()
		r.view.add_child(man)
		man.make(how.get("who","man_still"),{"top":"#0e0f10","bottom":"#0c0d0e","hair":"#0d0c0c","seed":5,"pale":.55})
		man.position=Vector3(0,-40,0)
		man.turning=false
		man.calm=0.
		lamp=OmniLight3D.new()
		lamp.light_color=Color("cfe0dc")
		lamp.omni_range=1.5
		lamp.light_energy=0.
		lamp.shadow_enabled=false
		r.view.add_child(lamp)

	if "fingers" in how.kinds and not _shock().calm():
		for s in [1,-1]:
			hands[s]=Long.new()
			r.view.add_child(hands[s])
			hands[s].make(s)
			hands[s].position=Vector3(s,-40,0)

## The room is seen from now on.
func begin():
	next=maxf(r.t,r.controls_at if r.controls_at<900. else 0.)+randf_range(15.,48.)
	if man!=null:man.hide()
	for s in hands:hands[s].hide()

func _shock():return own if own!=null else r.shock

func before():
	if own!=null:own.before()

func _may()->bool:
	if off and soon=="":return false
	if r.scare>=0. or r.exiting>=0. or r.hushed() or r.t<r.line_until+.4:return false
	if "job" in r and not r.job.is_empty() or "stun" in r and not r.stun.is_empty():return false
	return _shock().kick<=0. and how.may.call()

func _pick()->String:
	if soon!="":return soon
	var all:Array=how.kinds.filter(func(q):return (man!=null or not q in ["face","glimpse"]) and (q!="fingers" or not hands.is_empty()) and (loud>0 or not q in LOUD))
	var other:=all.filter(func(q):return q!=latest)
	return "" if all.is_empty() else (other if not other.is_empty() else all).pick_random()

func frame(dt:float):
	if own!=null:own.frame(dt)
	views.append([r.t,r.yaw])
	while views.size()>2 and r.t-views[0][0]>.75:views.pop_front()
	if "moved" in how.kinds and r.eye>1. and (trail.is_empty() or r.t-trail[-1][0]>.4):
		trail.append([r.t,r.cam.position-Vector3(0,r.eye,0)])
		if trail.size()>40:trail.pop_front()
	if at>0.:
		call("_"+kind,r.t-at,dt)
		return
	if left<=0 or r.t<next or not _may():return
	if kind=="":
		kind=_pick()
		if kind=="":
			left=0
			return
		limit=r.t+26.
	match kind:
		"face":
			# Only when he looks behind him by himself. If he never does, it is something else.
			if absf(angle_difference(views[0][1],r.yaw))>1.15 and _room_for():_begin()
			elif r.t>limit:kind="slam" if "slam" in how.kinds or soon!="" else ""
		"glimpse":
			if _edge():_begin()
			elif r.t>limit:kind=""
		"moved":
			if _trail():_begin()
			elif r.t>limit:kind=""
		"fingers":
			if _corner():_begin()
			elif r.t>limit:kind=""
		"steps":
			# He has to be on his way somewhere.
			if r.going>.8 and r.eye>1.:_begin()
			elif r.t>limit:kind=""
		"rush":
			if r.eye>1.:_begin()
		_:_begin()

## Somewhere at the edge of what he sees, that nothing hides. The nearest such place.
func _edge()->bool:
	var here:=INF
	var places=how.get("spots",[])
	if places is Callable:places=places.call()
	for p:Vector3 in places:
		var to:Vector3=(p-r.cam.position)*Vector3(1,0,1)
		var far:=to.length()
		if far<2.6 or far>15. or far>=here or r.behind_wall(p)>0.:continue
		var ahead:Vector3=(-r.cam.global_basis.z*Vector3(1,0,1)).normalized()
		var off_:=rad_to_deg(ahead.angle_to(to/far))
		if off_<27. or off_>41.:continue
		here=far
		spot=p
	return here<INF

func _walls()->Array:return how.get("walls",r.walls)

## Where he stood some seconds ago, and something light that he can't see now. Both of them behind him.
func _trail()->bool:
	if r.loose==null:return false
	var ahead:Vector3=(-r.cam.global_basis.z*Vector3(1,0,1)).normalized()
	var sees:=func(p:Vector3,wide:float):
		var to:Vector3=(p-r.cam.position)*Vector3(1,0,1)
		return rad_to_deg(ahead.angle_to(to.normalized()))<wide
	spot=Vector3.INF
	for i in range(trail.size()-1,-1,-1):
		var p:Vector3=trail[i][1]
		var far:=Vector2(p.x-r.cam.position.x,p.z-r.cam.position.z).length()
		if r.t-trail[i][0]<1.6 or far<1.5 or far>6. or sees.call(p,72.) or absf(p.y-(r.cam.position.y-r.eye))>.05 or r.behind_wall(p)>0.:continue
		spot=p
		break
	if spot==Vector3.INF:return false
	var near_:=INF
	thing=null
	for b in r.loose.things:
		if not is_instance_valid(b) or b==r.loose.held or b.freeze or not b.get_meta("kind") in ["can","bucket","ball","book","carton","block"]:continue
		var far:float=b.global_position.distance_to(r.cam.position)
		if far<1.2 or b.global_position.distance_to(spot)<.6 or b.linear_velocity.length()>.05 or absf(b.global_position.y-spot.y)>1. or sees.call(b.global_position,64.):continue
		if far<near_:
			near_=far
			thing=b
	return thing!=null

## A corner he sees one side of, a few steps away and not where he is looking. Behind the other side there has to be room for somebody.
func _corner()->bool:
	var here:=INF
	var me:=Vector2(r.cam.position.x,r.cam.position.z)
	var ahead:Vector3=(-r.cam.global_basis.z*Vector3(1,0,1)).normalized()
	var all:Array=how.get("edges",[])
	if all.is_empty():
		for w:Rect2 in _walls():
			for q in [[w.position,Vector2(-1,0),Vector2(0,-1)],[Vector2(w.end.x,w.position.y),Vector2(1,0),Vector2(0,-1)],[w.end,Vector2(1,0),Vector2(0,1)],[Vector2(w.position.x,w.end.y),Vector2(-1,0),Vector2(0,1)]]:
				for k in 2:all.append([q[0],q[1+k],q[2-k],w.size.x if absf(q[1+k].x)>.5 else w.size.y])
	for q in all:
		var c:Vector2=q[0]
		var far:=me.distance_to(c)
		if far<2.3 or far>7.5 or far>=here:continue
		if (me-c).dot(q[1])<.35*far or (me-c).dot(q[2])>-.10*far:continue
		var off_:=rad_to_deg(ahead.angle_to(Vector3(c.x-me.x,0,c.y-me.y).normalized()))
		if off_<9. or off_>33.:continue
		var there:Vector2=c+(q[2] as Vector2)*.34-(q[1] as Vector2)*.42
		var seen_:Vector2=c+(q[1] as Vector2)*.06-(q[2] as Vector2)*.06
		if not r.bounds.has_point(there) or _walls().any(func(w:Rect2):return w.has_point(there) or w.has_point(seen_)):continue
		if r.behind_wall(Vector3(seen_.x,1.3,seen_.y))>0.:continue
		here=far
		edge=q
	return here<INF

## Is there floor and air in front of him, where somebody could stand?
func _room_for()->bool:
	way=(-r.cam.global_basis.z*Vector3(1,0,1)).normalized()
	from=r.cam.position
	for far in [.3,.6,.95]:
		var to:=Vector2(from.x+way.x*far,from.z+way.z*far)
		if to.clamp(r.bounds.position,r.bounds.end)!=to or r._collide(Vector3(to.x,from.y,to.y),to).distance_to(to)>.02:return false
	return true

func _begin():
	at=r.t
	left-=1
	latest=kind
	if kind in LOUD:loud-=1
	count=0
	walked=0.
	stopped=0.
	due=[]
	fresh=true
	log_.append([kind,snappedf(r.t,.1)])
	side=[-1.,1.].pick_random()

func _over(wait_:float):
	if r.t-at<wait_:return
	at=-9.
	kind=""
	next=r.t+randf_range(26.,68.)

func _face(u:float,dt:float):
	if man.get_meta("n",0)!=log_.size():
		man.set_meta("n",log_.size())
		_shock().strike("shade" if randf()<.5 else "grab",3.)
		_put(r.cam.position+way*.95-Vector3(0,r.eye,0))
		man.show()
		man.play("Idle",0.)
	var here:bool=u<.40
	man.visible=here
	lamp.light_energy=.17*smoothstep(0.,.09,u) if here else 0.
	r.lens.material.set_shader_parameter("fault",.55*(1.-u/.5) if u<.5 else 0.)
	if here:
		# The same way they all come (lunge.gd), but this one is gone before his hands have closed.
		way=way.lerp((-r.cam.global_basis.z*Vector3(1,0,1)).normalized(),.5).normalized()
		Lunge.frame(man,r.cam,u,way,.95,dt)
		lamp.global_position=r.cam.position+way*.10+Vector3(0,-.26,0)+r.cam.global_basis.x*.10*side
	elif not man.hands.is_empty():man.hands.clear()
	_over(1.4)

func _slam(u:float,_dt:float):
	if u<.05 and log_[-1].size()==2:
		log_[-1].append("heard")
		var back:Vector3=r.cam.global_basis.z*Vector3(1,0,1)
		if _shock().calm():
			r._at(load("res://audio/night/thud2.wav"),r.cam.position+back.normalized()*2.6,-8.,.8)
		else:
			_shock().strike("wall",1.)
			r._at(load("res://audio/theatre/slam%d.wav"%(randi()%3)),r.cam.position+back.normalized()*1.4,8.,.82)
	if u>2.2 and log_[-1].size()==3:
		log_[-1].append("said")
		if r.t>r.line_until:r.say(["...What was that?","Hello?","...There's nothing there."].pick_random(),2.)
	_over(2.6)

func _ear(u:float,dt:float):
	if ear==null:
		ear=AudioStreamPlayer3D.new()
		ear.stream=load("res://audio/shock/at_ear.wav")
		ear.bus=r.sound_bus
		ear.unit_size=1.2
		ear.volume_db=-60.
		r.view.add_child(ear)
		ear.play()
		from=r.cam.global_basis.x*Vector3(1,0,1)*side          # it stays on that side of the room, not of his head
	ear.position=r.cam.position+from.normalized()*.22
	var faces:bool=(-r.cam.global_basis.z).dot(from.normalized())>.62
	if faces and not ear.has_meta("gone"):ear.set_meta("gone",u)
	var loud:=smoothstep(0.,1.1,u)*(1.-smoothstep(0.,.10,u-float(ear.get_meta("gone",99.))))
	ear.volume_db=linear_to_db(maxf(.0001,loud*r.game.sfx.sfx_vol))+(2. if not _shock().calm() else -9.)
	if u>ear.stream.get_length()/1.-.05 or ear.has_meta("gone") and u>float(ear.get_meta("gone"))+.2:
		ear.queue_free()
		ear=null
		_over(0.)

## Somewhere else, all of him: his feet still stand where he was last time.
func _put(p:Vector3):
	man.global_position=p
	man.planted.clear()
	man.steps_.clear()
	man.feet.clear()
	man.hands.clear()
	man.velocity=0.

func _first()->bool:
	var was:=fresh
	fresh=false
	return was

## One foot of somebody else: the same floor as his, a little heavier, and it is not his own.
func _foot(p:Vector3,db:float,bare:=false):
	var ground:String=r.ground_at(p)
	var from_:String=r.steps.SURFACES.get(ground,r.steps.SURFACES.concrete).get("from",ground)
	r._at(r.steps.pick("res://audio/steps/%s/"%("bare" if bare else from_)),p,db-(7. if _shock().calm() else 0.),randf_range(.86,.92) if not bare else randf_range(.94,1.02))

func _back(far:float,to_side:=0.)->Vector3:
	var b:Vector3=(r.cam.global_basis.z*Vector3(1,0,1)).normalized()
	return Vector3(r.cam.position.x,r.cam.position.y-r.eye+.06,r.cam.position.z)+b*far+b.cross(Vector3.UP)*to_side

func _steps(u:float,dt:float):
	for q in due.duplicate():
		if r.t>=q[0]:
			due.erase(q)
			_foot(_back(q[1],.16*(1. if due.size()%2 else -1.)),q[2])
	if r.going>.8:
		walked+=dt
		stopped=0.
	elif r.going<.25:
		stopped+=dt
		if walked>.9:
			walked=0.
			count+=1
			# One more than he took himself. Then two. Then two, and they are right there.
			var far:float=[2.6,1.9,1.0][mini(count,3)-1]
			for i in mini(count,2):due.append([r.t+.34+.44*i,far-.45*i,[-7.,-4.,-1.][mini(count,3)-1]])
			if count==3:log_[-1].append("three")
	if count>=3 and due.is_empty() and stopped>.9 or u>34. and due.is_empty():_over(0.)

const RUN_UP:=2.5                            # seconds
func _rush(u:float,_dt:float):
	if _first():from=_back(1.)-_back(0.)               # it stays behind where he was looking, whatever he does then
	var k:=clampf(u/RUN_UP,0.,1.)
	var far:=lerpf(13.,.55,pow(k,1.15))
	var seen_:bool=(-r.cam.global_basis.z*Vector3(1,0,1)).normalized().dot(from.normalized())>.35
	if stopped==0. and (seen_ or k>=1.):
		# It is where it is. Not one step more, and the room does not say anything either.
		stopped=u
		log_[-1].append(snappedf(far,.1))
		_shock().hush()
		quiet=u+(1.5 if k>=1. else .8)
	if stopped==0. and u>=walked:
		walked=u+lerpf(.25,.165,k)
		count+=1
		var b:=from.normalized()
		var p:Vector3=Vector3(r.cam.position.x,r.cam.position.y-r.eye+.06,r.cam.position.z)+b*far+b.cross(Vector3.UP)*(.14 if count%2 else -.14)
		_foot(p,lerpf(-3.,5.,k),true)
	if stopped>0. and quiet>0. and u>quiet:
		quiet=0.
		if not r.hushed():_shock().release()
		r.bearing.startle(.55)
		# He never turned round. It is still there, and it is not out of breath.
		if log_[-1][-1]<.7:r._at(load("res://audio/shock/near%d.wav"%(randi()%4)),_back(.45)+Vector3(0,r.eye-.1,0),-3. if not _shock().calm() else -12.)
	if stopped>0. and u>stopped+3.4:_over(0.)

func _glimpse(u:float,_dt:float):
	if _first():
		man.show()
		man.play("Idle",0.)
		man.calm=0.
		man.lean=Vector3(.06,0,.05*side)
		man.nod=Vector3(-.10,0,.20*side)
		_put(spot)
		stopped=0.
	var to:Vector3=(spot-r.cam.position)*Vector3(1,0,1)
	man.rotation.y=atan2(-to.x,-to.z)
	man.watch=null
	man.step(.0333)
	lamp.light_energy=0.
	var off_:float=rad_to_deg((-r.cam.global_basis.z*Vector3(1,0,1)).normalized().angle_to(to.normalized()))
	if stopped==0. and (off_<19. or off_>58. or to.length()<1.7 or u>11.):
		# He has only just begun to look. What is left is one step on that floor, going away.
		stopped=u
		log_[-1].append("looked" if off_<19. else "missed")
		man.hide()
		if off_<19.:
			r.lens.material.set_shader_parameter("fault",.22)
			_foot(spot+to.normalized()*.7+Vector3(0,.06,0),-3.)
	if stopped>0.:
		var v:=u-stopped
		if v<.2:r.lens.material.set_shader_parameter("fault",.22*(1.-v/.2))
		elif v>.2:_over(0.)

const LIE:=[[.30,1.16,.16],[.26,1.22,.14],[.28,1.18,.15],[.34,1.06,.18],[.95,.95,.70]]          # how every finger lies round it
const STRAIGHT:=[[-.10,.10,.08],[-.12,.08,.06],[-.10,.10,.08],[-.06,.14,.10],[.70,.70,.50]]
func _fingers(u:float,dt:float):
	var n1:=Vector3(edge[1].x,0,edge[1].y)
	var n2:=Vector3(edge[2].x,0,edge[2].y)
	var s:=1 if n1.cross(n2).y<0. else -1          # thumb up, whichever way round
	var h=hands[s]
	var at_:Vector3=Vector3(edge[0].x,r.cam.position.y-r.eye+how.get("high",1.34),edge[0].y)+n1*how.get("proud",.004)
	if _first():
		stopped=0.
		count=0
		walked=0.
		h.show()
	var to:Vector3=at_-r.cam.position
	var off_:=rad_to_deg((-r.cam.global_basis.z).angle_to(to.normalized()))
	# He has seen them, and for a moment nothing happens.
	walked=walked+dt if off_<8. else maxf(0.,walked-dt)
	if stopped==0. and u>1.6 and (walked>.42 or to.length()<1.75 or u>13. or off_>70.):
		stopped=u
		log_[-1].append("looked" if walked>.42 else ("near" if to.length()<1.75 else "missed"))
	var out:=1.-smoothstep(0.,.55,u)
	var tips:={}
	for f in 5:
		var on:=smoothstep(.50+.15*f,.66+.15*f,u) if f<4 else smoothstep(.8,1.1,u)
		if stopped>0.:on*=1.-smoothstep(.16*(3-f),.16*(3-f)+.14,u-stopped) if f<4 else 1.-smoothstep(0.,.2,u-stopped)
		if f<4 and on>.95 and count==f:
			count+=1
			r._at(load("res://audio/shock/knuckle%d.wav"%f),at_,-25.,1.5)
		var b:=[]
		for k in 3:b.append(lerpf(STRAIGHT[f][k],LIE[f][k],on))
		tips[f]=[b,(f-1.5)*.07 if f<4 else 0.]
	if stopped>0.:
		out=smoothstep(.64,1.02,u-stopped)
		if u>stopped+.64 and quiet==0.:
			quiet=1.
			r._at(load("res://audio/shock/nails.wav"),at_,-19.,1.25)
	var palm:=Transform3D(Basis(n2.cross(-n1),n2,-n1),at_+n2*(.020+.035*sin(PI*minf(1.,out*1.6)))-n1*(.052+.42*out)+Vector3(0,.004*sin(r.t*1.3),0))
	h.step(dt,.4,tips)
	# Behind a wall the arm goes round it as well. Along something thick it goes straight back into the dark.
	if edge.size()<4 or edge[3]<.4:h.reach(palm,at_-n1*(.52+.2*out)-n2*.44-Vector3(0,.14,0),-n1+n2*.15)
	else:h.reach(palm,at_-n1*(.75+.4*out)-Vector3(0,.10,0),-Vector3(0,1.,0))
	if stopped>0. and u>stopped+1.12:
		h.hide()
		quiet=0.
		_over(0.)

func _moved(u:float,_dt:float):
	if _first():
		# Upright, and turned to him.
		var to:Vector3=r.cam.position-spot
		var stand:=Basis(Vector3.UP,atan2(to.x,to.z))
		var low:=0.
		for m in thing.find_children("*","MeshInstance3D",true,false):
			var box:AABB=(thing.global_transform.affine_inverse()*m.global_transform)*m.get_aabb()
			low=minf(low,box.position.y)
		thing.global_transform=Transform3D(stand,spot+Vector3(0,.004-low,0))
		PhysicsServer3D.body_set_state(thing.get_rid(),PhysicsServer3D.BODY_STATE_TRANSFORM,thing.global_transform)
		thing.reset_physics_interpolation()
		thing.linear_velocity=Vector3.ZERO
		thing.angular_velocity=Vector3.ZERO
		thing.set_meta("quiet",r.t+.5)
		var s:Array=r.loose.SOUND[thing.get_meta("kind")]
		r._at(r.steps.pick(s[0]),spot,s[2]-(5. if not _shock().calm() else 11.),s[1])
		log_[-1].append(thing.get_meta("kind"))
	_over(1.5)

func _far(u:float,_dt:float):
	if _first():
		var where:Vector3=how.get("far",_back(17.)+Vector3(0,-1.,0))
		r._at(load("res://audio/shock/far%d.wav"%(randi()%4)),where,7. if not _shock().calm() else -4.)
		quiet=3.
	if quiet>0. and u>quiet:
		quiet=0.
		_shock().hush()
	if u>5.6 and count==0:
		count=1
		if not r.hushed():_shock().release()
	_over(6.2)
