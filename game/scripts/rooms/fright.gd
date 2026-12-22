extends RefCounted
## Something that is in no script. It comes at another moment every time, or not at all, so nobody can learn where it is
## (the user, 2026-12-22: louder, random, unsettling. In 3D only, never at Pip's table).
##   face   he turns round, and somebody is right there. A third of a second, and there never was anybody
##   slam   something falls to right behind him. The room holds its breath. There is nothing
##   ear    somebody breathes at his ear, on one side, until he turns that way
## A room asks for it with _frights(): {"may": Callable, "kinds": ["face","slam","ear"], "who": "man_still"}.
## Gentler version, or flashes off: nobody appears, and what is heard is soft (shock.gd).
const People:=preload("res://scripts/rooms/people.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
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

func _init(room,what:Dictionary):
	r=room
	how=what
	left=1+int(randf()<.55)
	next=maxf(r.t,r.controls_at if r.controls_at<900. else 0.)+randf_range(24.,75.)
	if not ("shock" in r and r.shock!=null and r.shock is Shock):own=Shock.new(r)
	if "face" in how.kinds and not _shock().calm():
		# Built now, while the picture is still covered: nothing may stop for a moment when it comes.
		man=People.new()
		r.view.add_child(man)
		man.make(how.get("who","man_still"),{"top":"#0e0f10","bottom":"#0c0d0e","hair":"#0d0c0c","seed":5,"pale":.55})
		man.hide()
		man.turning=false
		man.calm=0.
		lamp=OmniLight3D.new()
		lamp.light_color=Color("cfe0dc")
		lamp.omni_range=1.5
		lamp.light_energy=0.
		lamp.shadow_enabled=false
		r.view.add_child(lamp)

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
	var all:Array=how.kinds.filter(func(q):return q!="face" or man!=null)
	return all.pick_random()

func frame(dt:float):
	if own!=null:own.frame(dt)
	views.append([r.t,r.yaw])
	while views.size()>2 and r.t-views[0][0]>.75:views.pop_front()
	if at>0.:
		call("_"+kind,r.t-at,dt)
		return
	if left<=0 or r.t<next or not _may():return
	if kind=="":
		kind=_pick()
		limit=r.t+26.
	match kind:
		"face":
			# Only when he looks behind him by himself. If he never does, it is something else.
			if absf(angle_difference(views[0][1],r.yaw))>1.15 and _room_for():_begin()
			elif r.t>limit:kind="slam"
		_:_begin()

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
	log_.append([kind,snappedf(r.t,.1)])
	side=[-1.,1.].pick_random()

func _over(wait_:float):
	if r.t-at<wait_:return
	at=-9.
	kind=""
	next=r.t+randf_range(45.,110.)

func _face(u:float,_dt:float):
	if man.get_meta("n",0)!=log_.size():
		man.set_meta("n",log_.size())
		_shock().strike("shade" if randf()<.5 else "grab",3.)
		man.show()
		man.play("Idle",0.)
	var here:bool=u<.36
	man.visible=here
	lamp.light_energy=.17*smoothstep(0.,.09,u) if here else 0.
	r.lens.material.set_shader_parameter("fault",.55*(1.-u/.5) if u<.5 else 0.)
	if here:
		# It is already leaning in when he sees it, and it goes on coming.
		way=way.lerp((-r.cam.global_basis.z*Vector3(1,0,1)).normalized(),.5).normalized()
		var far:=lerpf(.78,.40,smoothstep(0.,.26,u))
		var floor_:float=r.cam.position.y-r.eye
		man.global_position=Vector3(r.cam.position.x,floor_,r.cam.position.z)+way*far
		man.rotation.y=atan2(-way.x,-way.z)
		man.lean=Vector3(.30,0,.06*side)
		man.nod=Vector3(-.26,0,.42*side)
		man.watch=null
		man.step(.0333)
		# its head where his eyes are, whatever its height
		man.global_position.y+=r.cam.position.y-.02-man.head().y
		lamp.global_position=r.cam.position+way*.10+Vector3(0,-.26,0)+r.cam.global_basis.x*.10*side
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
