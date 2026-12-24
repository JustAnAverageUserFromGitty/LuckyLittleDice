extends RefCounted
## What may come at random in ONE fear, because it is about that fear, and in no other (the user, 2026-12-24: every scare has to belong to
## what he is afraid of). fright.gd still decides when, how often and never twice running. A room gives it with _frights(): {"own": Needles.new(self)}.
## A new one: names() and may()/play() for each of them. Say in one sentence what it has to do with the fear. If that sentence is hard, it is the wrong scare.
var r
var f                                        # fright.gd
var queue:=[]                                # [seconds since it began, what]
var held:=[]                                 # sounds that are read with the room

func _init(room):r=room
func names()->Array:return []
func loud()->Array:return []                 # seldom more than one of these in a room
func shown()->Array:return []                # somebody or something sudden to be seen: not in the gentle version
func may(_kind:String)->bool:return true     # is this the moment?
func play(_kind:String,_u:float,_dt:float):pass
func always(_dt:float):pass                  # also between them: what is left lying there
func begin():pass                            # the room is seen from now on: put away what was only made

func read(files:Array):for p in files:held.append(load("res://audio/"+p+".wav"))
func calm()->bool:return f._shock().calm()
func sound(file:String,at:Vector3,db:float,speed:=1.):r._at(load("res://audio/"+file+".wav"),at,db-(7. if calm() else 0.),speed)
## The picture jumps as it does with shock.strike(), but the room can still be heard: for what makes its noise in a certain place.
func jolt(k:=1.):
	r.bearing.startle(k if not calm() else .3)
	if calm():return
	if r.loose!=null:r.loose.drop()
	var s=f._shock()
	s.kick=k
	s.age=0.
	if s.fov==0.:s.fov=r.cam.fov-r.tempo.wide
func at(seconds:float,what:Callable):queue.append([seconds,what])
func due(u:float):
	for q in queue.duplicate():
		if u>=q[0]:
			queue.erase(q)
			q[1].call()
func ahead()->Vector3:return (-r.cam.global_basis.z*Vector3(1,0,1)).normalized()
func floor_(p:Vector3)->Vector3:return Vector3(p.x,r.cam.position.y-r.eye+r.tempo.squat,p.z)
## How far from the middle of what he sees, in degrees.
func off(p:Vector3)->float:return rad_to_deg((-r.cam.global_basis.z).angle_to((p-r.cam.global_position).normalized()))
## Can one stand there, and is there a clear way from him to it?
func open_(p:Vector3)->bool:
	var me:Vector3=r.cam.position
	for k in [.35,.7,1.]:
		var s:=Vector2(lerpf(me.x,p.x,k),lerpf(me.z,p.z,k))
		if not r.bounds.has_point(s) or r._collide(Vector3(s.x,me.y,s.y),s).distance_to(s)>.02:return false
	return r.behind_wall(p)<=0.
