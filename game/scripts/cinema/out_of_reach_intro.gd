extends "res://scripts/rooms/dive/out_of_reach.gd"
## Extends only the entry, controls and effects. Dive gameplay + exit stay in the original room.
const Take=preload("res://scripts/cinema/boat_take.gd")
const Sequence=preload("res://scripts/cinema/sequence.gd")
const Morning=preload("res://scripts/cinema/morning.gd")
var take
var sequence
var rim:=ShaderMaterial.new()
var water_audio:=preload("res://scripts/cinema/ocean_audio.gd").new()
var look_delta:=0.
var settling:=false
var showing_pause:=false
var paused_music:=false
var room_started:=false
var morning                                   # the ending on the boat, made out of sight while he swims back
var _film_at:=0.

func _build():
	await super()
	# The tape and optics are already part of the original room's draw order.
	var copy:=BackBufferCopy.new()
	copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(copy)
	var mask:=ColorRect.new()
	mask.size=lens.size
	mask.mouse_filter=Control.MOUSE_FILTER_IGNORE
	rim.shader=preload("res://scripts/cinema/mask.gdshader")
	mask.material=rim
	add_child(mask)
	move_child(snapshot,-1)
	view.add_child(water_audio)
	water_audio.setup(null,cam)

func _filmed()->bool:
	return true

## The whole boat is made here, in steps, while the loading picture still stands. The card learns all of it from the film's own camera.
func _prepare_view():
	await super()
	if not entry in ["Shop","Opening"]:return
	sequence=Sequence.new()
	add_child(sequence)
	sequence.level=game.sfx.sfx_vol
	water_audio.bank=sequence
	take=Take.new()
	await take.setup(self,sequence)
	if closed or is_queued_for_deletion():return
	if ahead:
		# He is still playing. The boat's first picture takes the card almost half a second, so it gets the boat a few pieces at a time.
		var parts:Array=take.stage.find_children("*","GeometryInstance3D",true,false).filter(func(p):return p.visible)
		for p in parts:p.hide()
		for i in parts.size():
			parts[i].show()
			if i%12<11 and i<parts.size()-1:continue
			await Card.settle()
			view.render_target_update_mode=SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			if closed or is_queued_for_deletion():return
	await Card.settle()

func _begin():
	super()
	room_started=true
	water_audio.gain=game.sfx.sfx_vol
	if entry in ["Shop","Opening"]:
		world.cabin.hide()
		cam_kit.use("clean")
		sequence.level=game.sfx.sfx_vol
		# The boat is old family tape: rougher than the dive. Clean stays clean, Tape is milder.
		if lens.material:lens.material.set_shader_parameter("vhs",[0.,1.,1.7][clampi(game.menus.camera_filter,0,2)])
		take.go()
		if entry=="Opening":
			snapshot.hide()
			sequence.time=7.46
			while sequence.cursor<sequence.cues.size() and sequence.cues[sequence.cursor][0]<7.46:
				sequence.cursor+=1
			sequence.advance(0.)
	else:
		start_controls()

## The ending takes place on the real boat, with the real June (cinema/morning.gd). It is made as soon as he has the mitten.
func _make_morning():
	if morning!=null:return
	morning=Morning.new()
	morning.setup(self)
	morning.stage.hide()
	cam.make_current()

func _change(which:String):
	super(which)
	if which!="Ending":return
	_make_morning()
	world.cabin.hide()
	arm.hide()
	morning.reduced=reduced
	morning.begin()
	_film_at=0.
	rim.set_shader_parameter("amount",0.)
	if lens.material:lens.material.set_shader_parameter("vhs",[0.,1.,1.7][clampi(game.menus.camera_filter,0,2)])

func _film(u:float):
	if scene!="Ending" or morning==null:
		super(u)
		return
	while next_line<script_lines.size() and u>=script_lines[next_line][0]:
		var beat=script_lines[next_line]
		caption.text=(beat[1]+"   " if beat[1]!="" else "")+beat[2]
		next_line+=1
	morning.frame(u,maxf(u-_film_at,0.))
	_film_at=u
	fx.set_shader_parameter("blur",0. if reduced else smoothstep(32.2,35.,u)*3.4)
	veil.modulate.a=maxf(1.-smoothstep(0.,1.2,u),smoothstep(33.6,35.,u))
	if u>35.:leave(true)

func start_controls():
	sequence=Sequence.new()
	sequence.skip_allowed=false
	add_child(sequence)
	sequence.start(INF,func(reason):
		if reason=="leave" and is_inside_tree() and not closed:leave(false))
	water_audio.bank=sequence
	water_audio.reset_turn()
	rim.set_shader_parameter("amount",1. if scene=="Dive" else 0.)

func enter_water(result:String):
	if not is_inside_tree() or closed or is_queued_for_deletion():return
	if is_instance_valid(take.stage):
		take.stage.hide()
		take.stage.queue_free()
	take=null
	cam.make_current()
	speech.show()
	if result=="leave":
		game.sfx.music.stream_paused=old_pause
		leave(false)
		return
	sequence.queue_free()
	_change("Dive")
	if lens.material:lens.material.set_shader_parameter("vhs",[0.,.6,1.][clampi(game.menus.camera_filter,0,2)])
	start_controls()
	settling=result=="complete"
	if settling:
		controls_at=t+1.45
		title_in=t+2.
		title_out=title_in+4.2
		water_audio.emit_local(water_audio.burst,-11.,.72)
		cam.position=Vector3(0,-.86,1.04)
		cam.rotation=Vector3(-.505,0,0)
		optics_entry(0.)
	water_audio.distant=3.5

func optics_entry(s:float):
	veil.modulate.a=0.
	fx.set_shader_parameter("blur",0. if reduced else 2.8*(1.-smoothstep(0.,1.17,s)))
	fx.set_shader_parameter("bubbles",1.+1.6*(1.-smoothstep(.13,1.3,s)))

func _music(dt:float):
	if take!=null and exiting<0:_music_level(1.-smoothstep(2.6,7.1,sequence.time))
	else:super(dt)

func _frame(dt:float):
	if exiting>=0:
		rim.set_shader_parameter("amount",0.)
		super(dt)
		return
	if take!=null:
		elapsed+=dt
		take.reduced=reduced
		soundscape.anomaly(sequence.time-14. if not mild else -1.,game.sfx.sfx_vol)
		sequence.advance(dt)
		return
	rim.set_shader_parameter("amount",1. if scene=="Dive" else 0.)
	if settling:
		elapsed+=dt
		# Fade the surface reflection while the camera crosses into the original view.
		_water(1.4)
		var u:=1.-pow(1.-minf(elapsed/1.45,1.),3.)
		cam.position=Vector3(0,-.86,1.04).lerp(BOAT,u)
		cam.rotation.x=lerpf(-.505,pitch,u)
		optics_entry(elapsed)
		veil.modulate.a=.52*(1.-smoothstep(0.,1.22,elapsed))
		fx.set_shader_parameter("clock",t)
		soundscape.mix_room(dt,true,false,game.sfx.sfx_vol)
		world.snow.global_position=cam.global_position
		world.dust.global_position=cam.global_position
		if elapsed>=1.45:settling=false
		return
	super(dt)
	if scene=="Dive":
		water_audio.gain=game.sfx.sfx_vol
		water_audio.step(dt,look_delta,velocity.length())
	look_delta=0.

func _looked(turn:Vector2):
	if scene=="Dive" and not settling:look_delta-=turn.x*.0026

func _input(event:InputEvent):
	if not room_started or exiting>=0 or closed:return
	if event is InputEventKey and event.keycode in [KEY_ESCAPE,KEY_P,KEY_ENTER,KEY_KP_ENTER]:
		sequence._input(event)
		return
	if sequence.held or sequence.suspended or unfocused:return
	super(event)

func _process(dt:float):
	if not room_started or closed:return
	if exiting>=0:
		game.sfx.music.stream_paused=old_pause
		super(dt)
		return
	var blocked:bool=sequence.held or unfocused or get_tree().paused or get_window().mode==Window.MODE_MINIMIZED or game.menus.blocking_menu()
	if exiting<0 and blocked!=showing_pause:
		showing_pause=blocked
		if blocked:
			paused_music=game.sfx.music.stream_paused
			game.sfx.music.stream_paused=true
		else:
			game.sfx.music.stream_paused=paused_music
		_cursor(blocked)
		sequence.suspended=blocked and not sequence.held
		sequence._sync()
		lens.material.set_shader_parameter("moving_noise",not blocked and game.menus.flashes_ok)
		look_delta=0.
	if blocked and exiting<0:
		last_tick=0
		if owned_mic:game.mic.effects.stop()
		for player in soundscape.get_children():player.stream_paused=true
		_hush_flares(true)
		return
	super(dt)
