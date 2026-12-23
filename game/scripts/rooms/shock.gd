extends RefCounted
## One hit, for any 3D room. It is loud because the room goes away first.
##   shock = Shock.new(self)
##   shock.build(7.)            the floor starts to go, for up to seven seconds
##   shock.hush(.6)             everything stops. Wait about half a second, longer than is comfortable
##   shock.strike("shade")      audio/shock/shade.wav, both ears, and it goes through his body
##                              The room comes back by itself after a second, unless it is the last thing that happens: strike("shade",0.,true)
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

func _init(r):
	room=r

func calm()->bool:return room.mild or not room.game.menus.flashes_ok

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
	under.tree_exiting.connect(func():
		if not is_instance_valid(pipes) or not pipes.is_inside_tree():return
		climb.kill()
		var stop:=pipes.create_tween()
		stop.tween_property(pipes,"volume_db",-60.,.09)
		stop.tween_callback(pipes.queue_free))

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
	player(kind,LOUD+gain)
	room.bearing.startle(1.)
	if room.loose!=null:room.loose.drop()          # whatever he was carrying
	kick=1.35 if room.deep else 1.
	age=0.
	if fov==0.:fov=room.cam.fov

func before():
	if given!=Transform3D.IDENTITY:
		room.cam.transform=room.cam.transform*given.affine_inverse()
		given=Transform3D.IDENTITY

func frame(dt:float):
	if resume>0.:
		resume-=dt
		if resume<=0.:release()
	bus_now=move_toward(bus_now,bus_to,dt*(520. if bus_to<bus_now else 70.))
	var i:=AudioServer.get_bus_index(room.sound_bus)
	if i>0:AudioServer.set_bus_volume_db(i,bus_now)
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
