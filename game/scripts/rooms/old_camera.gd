extends RefCounted
## What the cheap old camera sounds like. A soft hiss lies under every 3D room, and now and then the tape slips: it crackles, and the picture
## tears for as long as that lasts. Nothing comes of it. The sounds are made by tools/camera_static.py, from the user's TV static.
## Settings, Camera: Clean has none of it, Tape is softer, Worn tape is all of it. V (tape off) stops it too, and so does the sound slider.
## With flicker turned off, or in the gentle version of a room, the tape never slips.
const HISS:=-16.                               # dB. The file is at -26, so this lies at -42: heard when it is quiet, and gone under anything else
const SLIP:=-16.
const FIRST:=Vector2(16,34)                    # seconds until it slips for the first time, and between two
const NEXT:=Vector2(26,75)
var r
var hiss:=AudioStreamPlayer.new()
var slip:=AudioStreamPlayer.new()
var takes:=[]
var level:=0.
var due:=0.
var from:=-9.
var long_:=0.
var much:=0.
var slips:=0                                   # for the tests
var dice:=RandomNumberGenerator.new()

func _init(room):
	r=room
	dice.randomize()
	var s:AudioStreamWAV=load("res://audio/camera/hiss.wav").duplicate()
	s.loop_mode=AudioStreamWAV.LOOP_FORWARD
	s.loop_begin=0
	s.loop_end=int(s.get_length()*s.mix_rate)
	hiss.stream=s
	for i in 4:takes.append(load("res://audio/camera/slip%d.wav"%i))
	for p in [hiss,slip]:
		p.bus="Fx"
		p.volume_db=-80.
		r.add_child(p)
	due=dice.randf_range(FIRST.x,FIRST.y)

func _worn()->float:
	var how:int=r.game.menus.camera_filter
	return 0. if how==0 or r.game.menus.flashes_ok and not r.tape else .55 if how==1 else 1.

func frame(dt:float):
	var want:=_worn()
	if r.exiting>=0.:want*=1.-smoothstep(.3,1.6,r.exiting)
	if r.hushed():want*=.35
	level=move_toward(level,want,dt*(.7 if want>level else 1.6))
	if level>0. and not hiss.playing:hiss.play()
	elif level<=0. and hiss.playing:hiss.stop()
	hiss.volume_db=HISS+linear_to_db(maxf(1e-4,level*r.game.sfx.sfx_vol))
	if from>=0.:
		var u:float=(r.t-from)/long_
		var on:=u<1. and _quiet_now()
		r.lens.material.set_shader_parameter("fault",much*(1.-u*u)*(.55+.45*sin(r.t*61.)*sin(r.t*23.)) if on else 0.)
		if not on:from=-9.
	elif r.t>due:
		due=r.t+dice.randf_range(NEXT.x,NEXT.y)
		if want>.5 and r.game.menus.flashes_ok and not r.mild and r.t>r.controls_at+4. and _quiet_now():_slips()

## For a room with a pause of its own.
func still(on:bool):
	for p in [hiss,slip]:p.stream_paused=on

## Not while something else has the picture, and not while he is on his way out.
func _quiet_now()->bool:
	return r.scare<0. and r.exiting<0. and (r.fright==null or r.fright.kind=="") and r.lens.material is ShaderMaterial

func _slips():
	var i:=dice.randi_range(0,takes.size()-1)
	slip.stream=takes[i]
	slip.volume_db=SLIP+dice.randf_range(-4.,0.)+linear_to_db(maxf(1e-4,_worn()*r.game.sfx.sfx_vol))
	slip.pitch_scale=dice.randf_range(.92,1.08)
	slip.play()
	from=r.t
	long_=slip.stream.get_length()/slip.pitch_scale
	much=dice.randf_range(.45,.85)*(1. if r.game.menus.camera_filter==2 else .6)
	slips+=1
