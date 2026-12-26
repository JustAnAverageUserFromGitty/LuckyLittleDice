extends RefCounted
## One hit, for any 3D room. It is loud because the room goes away first.
##   shock = Shock.new(self)
##   shock.build(7.)            the floor starts to go, for up to seven seconds
##   shock.hush(.6)             everything stops. Wait about half a second, longer than is comfortable
##   shock.strike("shade")      audio/shock/shade.wav, both ears, and it goes through his body
##                              The room comes back by itself after a second, unless it is the last thing that happens: strike("shade",0.,true)
##                              Of most there are three (shade, shade_b, shade_c), and never the same one twice running.
##                              Afterwards the building rings on, his ears stay shut for three seconds, and he hears his own heart
##   shock.look(at,.9)          his eyes go to it, whichever way he was facing (a point, or a Callable that gives one). A scare that nobody
##                              looks at is none (a playtester, December 2026): whatever strikes from outside the picture calls this first
##   shock.before()             first thing every frame, before the room touches the camera
##   shock.frame(dt)            last thing every frame
## Gentler version and reduced effects: one soft low note, no jolt. The game's sound slider always applies, and pausing holds it.
const LOUD:=4.                # the master limiter holds the peak; what comes before is kept 12 dB or more under it
var room
var under:AudioStreamPlayer
var bus_to:=0.
var bus_now:=0.
var kick:=0.
var age:=9.
var fov:=0.
var given:=Transform3D.IDENTITY
var struck:=0
var resume:=-1.               # seconds until the room can be heard again
const DEAF:=3.4               # seconds until his ears are open again
var eyes_on                   # where they go
var eyes_for:=0.
static var latest:={}         # which of the three it was
var ears:AudioEffectLowPassFilter
var ears_at:=-1               # where that sits on the room's bus
var deaf:=0.

## Read together with the room (core/room_files.json), never at the moment itself: a slow disk would hold the picture just then.
const READ:=["after0","after1","after2","heart_after","soft","under","rumble"]
static var held:=[]
## Every room has its own, made of what stands in it (tools/scare_sound_rooms.py). Until 24 December 2026 two of them were heard in eleven rooms.
const OF:={"hall.gd":["slam"],"f007.gd":["drum"],"f083.gd":["cabin"],"f081.gd":["draft"],"f002.gd":["shade"],"scopo.gd":["stare","maw_bite"],"marco.gd":["clown"],"f031.gd":["figure","shelves"],"f065.gd":["wall"],
	"f032.gd":["china"],"f095.gd":["mirror","glass"],"trypano.gd":["needle"],"f042.gd":["swarm","pane"],"f071.gd":["press"],"f051.gd":["iron"],"f013.gd":["floor"],"f094.gd":["seats"],"f041.gd":["holes"]}
static var held_for:=""
static var his:=[]

func _init(r):
	room=r
	if held.is_empty():
		for n in READ:held.append(load("res://audio/shock/"+n+".wav"))
	var file:String=r.get_script().resource_path.get_file()
	if held_for!=file:
		held_for=file
		his=[]
		for n in OF.get(file,[]):
			for v in ["","_b","_c"]:if ResourceLoader.exists("res://audio/shock/"+n+v+".wav"):his.append(load("res://audio/shock/"+n+v+".wav"))

func calm()->bool:return room.mild or not room.game.menus.flashes_ok

## One of the recordings of this kind, and not the one from last time.
func variant(kind:String)->String:
	var all:=[kind]
	for v in ["_b","_c"]:if ResourceLoader.exists("res://audio/shock/"+kind+v+".wav"):all.append(kind+v)
	if all.size()>1:all.erase(latest.get(kind,""))
	latest[kind]=all.pick_random()
	return latest[kind]

func _shut_ears():
	var i:=AudioServer.get_bus_index(room.sound_bus)
	if i<1:return
	if ears==null:
		ears=AudioEffectLowPassFilter.new()
		ears.resonance=.4
		ears_at=AudioServer.get_bus_effect_count(i)
		AudioServer.add_bus_effect(i,ears)
	ears.cutoff_hz=340.
	AudioServer.set_bus_effect_enabled(i,ears_at,true)
	deaf=DEAF

func player(n:String,db:float,speed:=1.)->AudioStreamPlayer:
	if room.game.sfx.sfx_vol<=0.:return null
	var p:=AudioStreamPlayer.new()
	room.add_child(p)
	p.bus="Fx"
	p.stream=load("res://audio/shock/"+n+".wav")
	p.volume_db=db+linear_to_db(room.game.sfx.sfx_vol)
	p.pitch_scale=speed
	p.finished.connect(p.queue_free)
	p.play()
	return p

func build(seconds:=7.):
	if calm() or is_instance_valid(under):return
	under=player("under",-15.,7./maxf(seconds,1.))
	# Under that, pipes somewhere in the building (the user's own, tools/real_takes.py). They climb, and when nothing comes they just stop.
	var pipes:=player("rumble",-60.)
	if pipes==null or under==null:return
	pipes.seek(clampf(27.-seconds,0.,24.))
	var top:=-13.+linear_to_db(room.game.sfx.sfx_vol)
	pipes.volume_db=top-34.
	var climb:=pipes.create_tween()
	climb.tween_property(pipes,"volume_db",top,maxf(seconds,1.))
	# At once, but without a click: when the time is up and nothing came, and when it does come.
	climb.tween_property(pipes,"volume_db",-60.,.09)
	climb.tween_callback(pipes.queue_free)
	var them:WeakRef=weakref(pipes)                    # they may be long gone when this is asked
	under.tree_exiting.connect(func():
		var p:Variant=them.get_ref()
		if p==null or not p.is_inside_tree():return
		climb.kill()
		var stop:Tween=p.create_tween()
		stop.tween_property(p,"volume_db",-60.,.09)
		stop.tween_callback(p.queue_free))

func hush(_seconds:=.6):
	bus_to=-60.
	resume=-1.
	if is_instance_valid(under):
		under.stop()
		under.queue_free()

func release():
	bus_to=0.
	resume=-1.

func strike(kind:String,gain:=0.,last:=false):
	struck+=1
	hush()
	if not last:resume=1.
	if calm():
		player("soft",-10.+gain)
		room.bearing.startle(.3)
		return
	player(variant(kind),LOUD+gain)
	player("after%d"%(randi()%3),-2.+gain)
	if not last:
		_shut_ears()
		if not "heart_at" in room:player("heart_after",-7.)
	room.bearing.startle(1.)
	if room.loose!=null:room.loose.drop()          # whatever he was carrying
	kick=1.35 if room.deep else 1.
	age=0.
	if fov==0.:fov=room.cam.fov-room.tempo.wide

## Is it in the picture, and not only in a corner of it?
func seen(p:Vector3,wide:=.80)->bool:
	var d:Vector3=p-room.cam.global_position
	return d.length()<.05 or d.normalized().dot(-room.cam.global_basis.z)>wide

func look(at,secs:=.9):
	# While his hands are at something his eyes belong to that (worker.gd): then it is told there.
	var job_=room.get("job")
	if job_ is Dictionary and not job_.is_empty():
		job_.startled=true
		job_.watch=func(_u):return at.call() if at is Callable else at
		if job_.has("on_at"):job_.hold=maxf(job_.hold,room.t-job_.on_at+secs)
	# Only who is walking already. Who starts now goes where he looks: once the fire (F081) drew everybody back into itself this way.
	if eyes_for<=0. and room.get("feet_way")==INF and room.going>.4 and _walks():room.feet_way=room.yaw
	eyes_on=at
	eyes_for=secs

## The room's own yaw and pitch, so that he is still looking there when he has himself back.
func _eyes(dt:float):
	eyes_for-=dt
	kept_for=kept_for+dt if room.get("feet_way")!=INF else 0.
	if room.get("feet_way")!=INF and (not _walks() or kept_for>1.):room.feet_way=INF
	var p:Vector3=eyes_on.call() if eyes_on is Callable else eyes_on
	var d:Vector3=p-room.cam.global_position
	if d.length()<.05:return
	var k:=1.-exp(-dt*(16. if room.game.menus.flashes_ok else 5.))
	room.yaw=lerp_angle(room.yaw,atan2(-d.x,-d.z),k)
	room.pitch=lerpf(room.pitch,clampf(atan2(d.y,Vector2(d.x,d.z).length()),-1.2,1.),k)

## His eyes are his own again. His feet follow as soon as he looks somewhere himself, or lets go of the key, or after half a second.
func _walks()->bool:return Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
var feet_for:=0.
var kept_for:=0.
var feet_yaw:=0.
func _feet(dt:float):
	if feet_for<=0.:feet_yaw=room.yaw
	feet_for+=dt
	if feet_for>.55 or absf(angle_difference(feet_yaw,room.yaw))>.12 or not _walks():
		room.feet_way=INF
		feet_for=0.

func before():
	if given!=Transform3D.IDENTITY:
		room.cam.transform=room.cam.transform*given.affine_inverse()
		given=Transform3D.IDENTITY

func frame(dt:float):
	if eyes_for>0.:_eyes(dt)
	elif room.get("feet_way")!=INF:_feet(dt)
	if resume>0.:
		resume-=dt
		if resume<=0.:release()
	bus_now=move_toward(bus_now,bus_to,dt*(520. if bus_to<bus_now else 70.))
	var i:=AudioServer.get_bus_index(room.sound_bus)
	if i>0:AudioServer.set_bus_volume_db(i,bus_now)
	if deaf>0. and bus_to>-1.:
		deaf-=dt
		# From inside a wall to all of it, evenly to the ear.
		ears.cutoff_hz=340.*pow(16000./340.,pow(clampf(1.-deaf/DEAF,0.,1.),1.6))
		if deaf<=0. and i>0:AudioServer.set_bus_effect_enabled(i,ears_at,false)
	if kick<=0.:return
	age+=dt
	var k:float=kick*exp(-age*5.5)*room.game.menus.bodycam.get("shake",1.)
	if age>1.2:
		kick=0.
		room.cam.fov=fov
		return
	# Thrown back once, then shaking.
	var a:=age*61.
	given=Transform3D(Basis.from_euler(Vector3(.085*k*cos(age*19.)+.022*k*sin(a*1.3),.030*k*sin(a),.045*k*sin(a*.77+1.))),Vector3(.02*k*sin(a*.9),-.02*k,.10*k))
	room.cam.transform=room.cam.transform*given
	room.cam.fov=fov-9.*k
