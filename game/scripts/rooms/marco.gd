extends "res://scripts/rooms/room.gd"
## Marco Polo. A test encounter: the rules are real, the building is a stand-in until Astra's
## amusement centre is ready. Turn on three machines, then get out. Say "Marco" (or press M) and the
## mannequin answers "Polo" where it stands, even if it is close or frozen in sight.

const Clown := preload("res://scripts/rooms/clown.gd")
const Seeker := preload("res://scripts/rooms/seeker.gd")
const Objectives := preload("res://scripts/rooms/objectives.gd")
const Intro := preload("res://scripts/rooms/laptop_intro.gd")
const Arcade := preload("res://scripts/rooms/arcade.gd")
const AMBIENT := 1.25
const RUN := 3.35
const WALK := 2.05
const BLACK := 2.6            # seconds of black after being caught
const START:=Vector2(-2,-17.4)
const PATROL:=[Vector2(-7.5,-16),Vector2(7.4,-11),Vector2(-7.5,-4),Vector2(0,-1.5),Vector2(4,-7),Vector2(-4,-11.5)]
const BLOCKS := [
	Rect2(-6.6,-6.2,1.5,3.6), Rect2(-6.6,-13.4,1.5,4.6), Rect2(-2.9,-9.2,1.6,3.8), Rect2(1.3,-9.2,1.6,3.8),
	Rect2(5.1,-6.2,1.5,3.6), Rect2(5.1,-13.4,1.5,4.6), Rect2(-3.2,-15.6,2.4,1.6), Rect2(.9,-15.6,2.4,1.6),
	Rect2(-.7,-12.6,1.4,1.4),
]

var seeker := Seeker.new()
var tasks := Objectives.new()
var clown: Node3D
var heads: Node3D                    # the stall with the painted heads (clown_heads.gd)
const STALL := Rect2(8.38,-4.72,.70,2.44)
var hurry := 0.0
var machines := {}
var way_out: OmniLight3D
var called := 0
var heard := []                # recent reply markers for diagnostics
var taken := -1.0
var thud: AudioStream
var polo: AudioStream
var awake:TextureRect
var hinted := false
var running := false
var intro := Intro.new()
var listening:=preload("res://scripts/rooms/alpha_listening.gd").new()
var occluders:Array[AABB]=[]
var observed:=false
var echo_mode:=false
var echo_point:=Vector2.ZERO
var echo_until:=-1.
var listened_from:=Vector2.ZERO
var locks:=0
var arcade:=Arcade.new()

func _init() -> void:
	own_body = true
	bearing.side_pace = 1.          # the chase keeps the speeds it was tuned for
	bearing.back_pace = 1.
	bearing.quick = 13.
	tempo.rush = 1.                 # its own run, with its own rules
	crossing_in = false  # the dice game turns out to be on his laptop

func _title() -> Array:
	return ["Coulrophobia","Fear of clowns"]

func _words() -> Array:
	return ["marco"]

func _build() -> void:
	echo_mode=game.menus.marco_echo_test
	bounds = Rect2(-8.6,-18.6,17.2,18.2)
	eye = 1.62                       # he is as tall here as everywhere
	controls_at = Intro.END
	title_in = Intro.END+.5
	title_out = title_in+4.1
	cam.position = Vector3(0,eye,-1.2)
	cam.environment.ambient_light_color = Color("4a4560")
	cam.environment.ambient_light_energy = 0
	cam.environment.fog_enabled = true
	cam.environment.fog_light_color = Color("0b0910")
	cam.environment.fog_density = .035
	_give_torch()
	torch.light_energy = 7.0
	torch.spot_range = 14
	torch.spot_angle = 36
	cam.environment.fog_light_energy = .6
	await breathe()
	await _hall()
	await breathe()
	seeker.place(START,bounds.grow(-.3),BLOCKS)
	seeker.patrol.assign(PATROL)
	if deep:
		seeker.config.notice = .65
		seeker.config.lose = 3.6
		seeker.config.grace = 6.0
	clown = Clown.new()
	await breathe()
	view.add_child(clown)
	await breathe()
	clown.hide()
	clown.position=Vector3(seeker.at.x,0,seeker.at.y)
	seeker.stepped.connect(_thud)
	seeker.answered.connect(_polo)
	seeker.caught.connect(_caught)
	tasks.add("carousel","Start the carousel",Vector3(-7.9,1,-16.6))
	tasks.add("claw","Start the claw machine",Vector3(7.9,1,-11.0))
	tasks.add("band","Start the music box",Vector3(-7.9,1,-4.4))
	for item in tasks.list:
		_machine(item)
		await breathe()
	tasks.finished.connect(_started)
	tasks.all_done.connect(func():
		way_out.light_energy = 1.6
		say("The front door is open. Go back to the start."))

## The game's music plays on through the laptop until he shuts it.
func _music(dt: float) -> void:
	if exiting>=0 or t>Intro.SHUT+.2:
		super._music(dt)
	elif t>=Intro.SHUT:
		_music_level(0)
	else:
		_music_level(1.0-.6*smoothstep(Intro.PULL,Intro.SEATED,t))

func _skip() -> void:
	if t>1.0 and t<Intro.END-1.6:
		intro.skip()

func _box(at: Vector3, size: Vector3, tone: String, rough := .7, glow := 0.0) -> MeshInstance3D:
	occluders.append(AABB(at-size*.5,size))
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(tone)
	paint.roughness = rough
	if glow>0:
		paint.emission_enabled = true
		paint.emission = Color(tone)
		paint.emission_energy_multiplier = glow
	mesh.material_override = paint
	mesh.position = at
	view.add_child(mesh)
	return mesh

## The occluders are these boxes. What one sees of them is arcade.gd, which fills them exactly.
func _hall() -> void:
	_box(Vector3(0,-.05,-9.5),Vector3(18.4,.1,20),"3a3030",.45).material_override=arcade.surface(0)
	_box(Vector3(0,3.25,-9.5),Vector3(18.4,.1,20),"1c1a22",.9).material_override=arcade.surface(2)
	var wall:=arcade.surface(1)
	for x in [-9.1,9.1]:
		_box(Vector3(x,1.6,-9.5),Vector3(.2,3.3,20),"4d4a58",.85).material_override=wall
	for z in [.3,-19.3]:
		_box(Vector3(0,1.6,z),Vector3(18.4,3.3,.2),"4d4a58",.85).material_override=wall
	await breathe()
	for i in BLOCKS.size():
		var r: Rect2 = BLOCKS[i]
		var tall := 1.9 if i%3!=2 else 2.25
		var mid := r.get_center()
		await breathe()
		_box(Vector3(mid.x,tall*.5,mid.y),Vector3(r.size.x,tall,r.size.y),"000000").hide()
		_box(Vector3(mid.x,tall+.11,mid.y),Vector3(r.size.x+.12,.22,r.size.y+.12),"000000").hide()
	await breathe()
	await arcade.build(self,BLOCKS)
	await breathe()
	await breathe()
	heads=preload("res://scripts/rooms/clown_heads.gd").new()
	view.add_child(heads)
	heads.position=Vector3(8.98,0,STALL.get_center().y)
	heads.rotation.y=-PI*.5
	heads.build()
	_box(Vector3(STALL.get_center().x,1.05,STALL.get_center().y),Vector3(STALL.size.x,2.1,STALL.size.y),"000000").hide()
	await breathe()
	for p in [Vector3(-4.2,2.9,-8),Vector3(4.2,2.9,-14.6)]:
		_lamp(p,"e8b878",9,2.4)
	_lamp(Vector3(0,2.8,-2),"8fa6c8",8,1.8)
	way_out = _lamp(Vector3(0,2.2,-.3),"9be0a8",4,0)
	_box(Vector3(0,1.05,.16),Vector3(1.2,2.1,.06),"2d3a34",.5)

func _machine(item: Dictionary) -> void:
	var p: Vector3 = item.at
	_box(Vector3(signf(p.x)*8.55,.75,p.z),Vector3(.7,1.5,1.1),"6a3550",.5)
	var bulb := _box(Vector3(signf(p.x)*8.17,1.25,p.z),Vector3(.06,.16,.16),"c23b2e",.4,1.4)
	var light := _lamp(Vector3(signf(p.x)*7.7,1.5,p.z),"e0503c",2.6,.5)
	machines[item.id] = [bulb,light]
	arcade.machine(item.id,p)

func _collide(prev: Vector3, to: Vector2) -> Vector2:
	for p in [to,Vector2(to.x,prev.z),Vector2(prev.x,to.y)]:
		if BLOCKS.any(func(r): return r.grow(.3).has_point(p)) or STALL.grow(.28).has_point(p):continue
		# The three machines, and whoever stands under a sheet.
		if tasks.list.any(func(i): return absf(p.x-signf(i.at.x)*8.55)<.62 and absf(p.y-i.at.z)<.84):continue
		var was:=Vector2(prev.x,prev.z)
		if arcade.sheets.any(func(s):
				var o:=Vector2(s.n.global_position.x,s.n.global_position.z)
				return p.distance_to(o)<.58 and p.distance_to(o)<was.distance_to(o)):continue
		if Arcade.STOOLS.any(func(s):
				var o:=Vector2(s[0],s[1])
				return p.distance_to(o)<.40 and p.distance_to(o)<was.distance_to(o)):continue
		return p
	return Vector2(prev.x,prev.z)

func _acoustics(bus: int) -> void:
	var space := AudioEffectReverb.new()
	space.room_size = .78
	space.damping = .55
	space.wet = .24
	space.dry = .9
	AudioServer.add_bus_effect(bus,space)
	# Nothing in here can jump out louder than this.
	var cap := AudioEffectHardLimiter.new()
	cap.ceiling_db = -5
	AudioServer.add_bus_effect(bus,cap)

func _table_known() -> void:
	intro.show_table(picture)

func _prepare_view() -> void:
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	intro.build(self)
	torch.hide()
	# Draw particles on temporary emitters so the real impact still begins
	# with empty buffers and no spent one-shots or random sound cues.
	# His hands have to be in the picture. Skin switches the renderer to another set of pipelines,
	# and the sparks were built again for it at the impact, which stopped the game for most of a second.
	intro._camera(8.0,1.)
	intro._hold(8.0)
	var previews:=[intro.smoke.duplicate(),intro.sparks[0].duplicate(),intro.sparks[1].duplicate()]
	for effect in previews:
		view.add_child(effect)
		effect.position=intro.wall
		effect.preprocess=.25
		effect.one_shot=false
		effect.emitting=true
	intro.arcs.show()
	intro.arcs.multimesh.set_instance_transform(0,Transform3D(Basis.IDENTITY,intro.wall))
	await Card.settle()
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in 4:await RenderingServer.frame_post_draw
	for hand in intro.hands:hand.hide()     # and once more as they leave the picture
	for i in 2:await RenderingServer.frame_post_draw
	for effect in previews:effect.queue_free()
	intro.arcs.hide()
	intro.arcs.multimesh.set_instance_transform(0,Transform3D.IDENTITY)
	# The torch and the mannequin first appear when he gets up.
	torch.show()
	for u in [Intro.REST+.1,Intro.END-.1]:
		intro._camera(u,1.)
		await RenderingServer.frame_post_draw
	var stood:=clown.transform
	var seen:=clown.visible
	clown.position=Vector3(cam.position.x,0,cam.position.z)-cam.global_basis.z*Vector3(3,0,3)
	clown.show()
	# With his hands in view, and then without them, from near and from where it really waits.
	for with_hands in [true,false]:
		for hand in intro.hands:hand.visible=with_hands
		await RenderingServer.frame_post_draw
	clown.position=Vector3(seeker.at.x,0,seeker.at.y)
	for i in 2:await RenderingServer.frame_post_draw
	clown.transform=stood
	clown.visible=seen
	torch.hide()
	for u in [3.7,4.95,7.1,1.6,0.]:
		intro._camera(u,smoothstep(Intro.PULL,Intro.SEATED,u))
		intro._hold(u)
		await RenderingServer.frame_post_draw

func _begin() -> void:
	thud = _own("thud",_make_thud)
	polo = _own("polo",_make_polo)
	seeker.config.again=seeker.config.pause+polo.get_length()+.28

## A recording in audio/marco/ replaces the stand-in sound.
static var _standins: Dictionary = {}

func _own(sound: String, make: Callable) -> AudioStream:
	for ext in ["ogg","wav"]:
		var path := "res://audio/marco/%s.%s" % [sound,ext]
		if ResourceLoader.exists(path):
			return load(path)
	# Share just the two immutable synthetic samples, never players or mic data.
	if not _standins.has(sound):
		_standins[sound] = make.call()
	return _standins[sound]

func _wave(seconds: float, f: Callable) -> AudioStreamWAV:
	var out := AudioStreamWAV.new()
	out.format = AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate = 22050
	var data := PackedByteArray()
	data.resize(int(seconds*22050)*2)
	for i in int(seconds*22050):
		data.encode_s16(i*2,int(clampf(f.call(i/22050.0),-1,1)*30000))
	out.data = data
	return out

func _make_thud() -> AudioStream:
	return _wave(.7,func(s: float) -> float:
		var weight := sin(TAU*(74*s+9*(1-exp(-s*22))))*exp(-s*9)*.62
		var shell := (sin(TAU*213*s)+.6*sin(TAU*337*s)+.4*sin(TAU*521*s))*exp(-s*21)*.22
		var click := randf_range(-1,1)*exp(-s*120)*.35
		if s>.09:
			click += sin(TAU*1480*s)*exp(-(s-.09)*70)*.05
		return weight+shell+click)

func _make_polo() -> AudioStream:
	# Two sung notes through a small speaker. The real voice is for the user to record.
	return _wave(1.05,func(s: float) -> float:
		var second := s>.44
		var local := s-.46 if second else s-.02
		if local<0:
			return 0.0
		var pitch := 262.0 if second else 330.0
		var wave := 0.0
		for k in range(1,9):
			wave += sin(TAU*pitch*k*s+sin(TAU*5.5*s)*.25)/k*(1.0 if absf(pitch*k-520)<260 else .3)
		return wave*.26*smoothstep(0,.035,local)*exp(-local*(3.4 if second else 5.5)))

func _me() -> Vector2:
	return Vector2(cam.position.x,cam.position.z)

var call_hint_at:=-1.
var safety_hint:=-1.

func _frame(dt: float) -> void:
	if exiting>=0:return
	if taken>=0:
		if seized>=0:_seize(dt)
		else:_waking(dt)
		return
	if closing_>=0.:
		_the_fuse(dt)
		return
	_expose(1.0,dt)
	if not intro.ended:
		if exiting<0:
			intro.frame(dt)
	else:
		intro.after(dt)
	if t<controls_at or exiting>=0 or not intro.ended:
		return
	running = Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_SHIFT)
	speed = RUN if running else WALK
	var moved := walk(dt)
	if game.mic.live:listening.step(game.mic,_me(),_noise)
	observed=_in_view()
	arcade.step(dt,cam.global_position,cam.is_position_in_frustum)
	heads.step(dt)
	seeker.update(dt,_me(),clampf(moved/maxf(dt,.0001)/RUN,0,1),observed)
	_unasked()
	clown.show()
	clown.position=Vector3(seeker.at.x,0,seeker.at.y)
	if not observed:
		clown.rotation.y=lerp_angle(clown.rotation.y,atan2(-seeker.facing.x,-seeker.facing.y),1-exp(-dt*9))
		hurry=move_toward(hurry,1.0 if seeker.state=="chase" else 0.0,dt*1.8)
		if seeker.sees(_me()):clown.look(cam.global_position)
		clown.pose(seeker.lurch,seeker.side,hurry,dt,seeker.to)
	if closed or taken>=0:
		return
	if not hinted and t>Intro.END+5:
		hinted = true
		say("Face a reply and press E. Catch two from different places." if echo_mode else "Turn on three machines to open the door.",4.5)
		call_hint_at=t+5.5
	if call_hint_at>0 and t>=call_hint_at and said()=="":
		call_hint_at=-1.
		say("M calls Marco. Watch it to keep it still.",5.)
		safety_hint=t+6.
	if safety_hint>0 and t>safety_hint and said()=="":
		safety_hint=-1.
		say("It hears more than a whisper. K turns the mic off." if game.mic.live else "N makes a noise. Space runs.",5.)
	if echo_mode:
		caption.text=""
		if _at_door():offer("Leave")
		elif locks<2 and echo_until>t:
			caption.text="Polo!  [%s]"%_direction(echo_point)
			if _aligned():offer("Catch the echo")
		elif said()=="" and hinted:
			if locks==2:caption.text="Return to the front door."
			elif locks==1 and listened_from.distance_to(_me())<4:caption.text="Try another aisle."
			else:caption.text="M  /  Call Marco"
		return
	var item := tasks.near(cam)
	if not item.is_empty():
		offer(item.label)
	elif _at_door():
		offer("Leave")

## When all three machines run: the balls lie in a row before the door, and what is left of the laptop answers. Nobody called, and
## nobody says anything about either (docs/scare-notes-fears-to-fathom.md). It is never the mannequin: that one he can trust.
var in_a_row:=false
var answered_:=false
func _unasked():
	if echo_mode or tasks.left()>0:return
	if not in_a_row and loose and cam.position.z<-3.9 and (-cam.global_basis.z).dot((Vector3(0,.1,-2.35)-cam.position).normalized())<.2:
		in_a_row=true
		var balls:Array=loose.things.filter(func(b):return b.get_meta("kind","")=="ball" and b!=loose.held)
		for i in balls.size():
			var b:RigidBody3D=balls[i]
			b.global_transform=Transform3D(Basis(),Vector3((i-(balls.size()-1)*.5)*.42,.10,-2.35))
			b.linear_velocity=Vector3.ZERO
			b.angular_velocity=Vector3.ZERO
			b.sleeping=true
	if not answered_ and cam.position.z>-3.3 and echo_until<t and seeker.answer<0.:
		answered_=true
		if game.mic.live:game.mic.cover(polo.get_length()/1.16+.28)
		_at(polo,intro.laptop.global_position+Vector3(0,.1,0),-13.,1.16)

# The same boxes used to build the arcade occlude rays in 3D, including cabinet tops.
func _in_view()->bool:
	for sample in [Vector3(0,1.82,0),Vector3(0,1.12,0),Vector3(.24,1.34,0),Vector3(-.24,1.34,0),Vector3(0,.46,0)]:
		var point:Vector3=Vector3(seeker.at.x,0,seeker.at.y)+sample
		if not cam.is_position_in_frustum(point):continue
		var clear:=true
		for box in occluders:
			if box.intersects_segment(cam.global_position,point)!=null:
				clear=false
				break
		if clear:return true
	return false

func _noise(point:Vector2):
	seeker.hear(point,INF)

func pause_room(value:bool):
	listening.reset()
	super(value)

func _footfall():
	# A long mute on every player step would disable speech while walking.
	if not game.mic.live:super()
	else:_at(SOLES[posmod(last_sole,SOLES.size())],cam.position-Vector3.UP*eye,-31.)

func _at_door() -> bool:
	return (locks==2 if echo_mode else tasks.left()==0) and cam.position.z>-2.0 and absf(cam.position.x)<1.6

func _aligned()->bool:
	var front:Vector3=-cam.global_basis.z
	return Vector2(front.x,front.z).normalized().dot(_me().direction_to(echo_point))>.88

func _press(key: int) -> void:
	if taken>=0 or exiting>=0 or room_paused or not intro.ended:return
	if key==KEY_K and game.mic.live:
		game.mic.close()
		listening.reset()
		say("Microphone off. M calls Marco. N makes noise.")
		return
	if key==KEY_N:
		_noise(_me())
		say("Something heard that.",1.2)
		return
	if key != KEY_E:
		return
	if echo_mode:
		if _at_door():leave("completed")
		elif locks<2 and echo_until>t and _aligned():
			if locks==1 and listened_from.distance_to(_me())<4:
				say("Too close to the first recording. Try another aisle.")
				return
			locks+=1
			listened_from=_me()
			echo_until=-1
			_foley("clink2",cam.position,-15)
			if locks==2:
				way_out.light_energy=1.6
				say("The front door just clicked.")
			else:say("One. Now from another aisle.")
		return
	var item := tasks.near(cam)
	if not item.is_empty():
		tasks.finish(item.id)
	elif _at_door():
		if mild or not game.menus.flashes_ok:leave("completed")
		else:_the_handle()

## The end (the rule of 25 December 2026: every fear ends with a fright), by the one rule he has learned: it only moves when he can't see it.
## The door sticks. Somebody answers right behind him, and nobody has called. It stands there and holds still, as it should. Then the fuse goes.
var closing_:=-1.
var won:=false
var lamps_:=[]
const FLASHES:=[[4.55,4.95,3.5],[5.85,6.15,1.55]]     # when the machines come on again, until when, and how near it is then
func _the_handle():
	closing_=0.
	game.mic.close()
	caption.text=""
	line_until=-9.
	held_from=[cam.position,yaw,pitch]
	grip=preload("res://scripts/rooms/shock.gd").new(self)

func _stands(z:float,side:int,arms_:float):
	clown.position=Vector3(.05,0,z)
	clown.rotation.y=0.
	clown.look(cam.global_position)
	clown.pose(1.,side,arms_,.02)
	clown.look(cam.global_position)

func _the_fuse(dt:float):
	var was:=closing_
	closing_+=dt
	var u:=closing_
	var at_:=func(s:float)->bool:return was<s and u>=s
	var to_door:=smoothstep(0.,.55,u)
	var round_:=smoothstep(2.15,2.75,u)
	cam.position=(held_from[0] as Vector3).lerp(Vector3(0,eye,-.95),to_door)
	yaw=lerp_angle(held_from[1],PI,to_door)
	if u>2.15:yaw=lerpf(PI,0.,round_)
	pitch=lerpf(held_from[2],-.22,to_door)*(1.-round_)-.02
	cam.position.y+=.007*sin(u*2.3)
	cam.rotation=Vector3(pitch+.004*sin(u*2.9),yaw+.012*sin(u*31.)*float(u>.55 and u<.72 or u>1.05 and u<1.3),.05*sin(PI*round_))
	last_view=Vector2(pitch,yaw)
	# The handle, twice.
	for q in [.55,1.05]:if at_.call(q):_at(load("res://audio/scopo/rattle.wav"),Vector3(.4,1.05,.1),-6.,.86)
	if at_.call(1.75):
		_at(polo,Vector3(0,1.75,-7.2),3.)
		arcade.stare()
	if u<3.75:
		if at_.call(1.6) or u-dt<=0.:_stands(-7.2,1,0.)
		clown.show()
		clown.look(cam.global_position)
	if at_.call(3.75):
		_at(load("res://audio/shock/lamp_out.wav"),Vector3(0,2.5,-5.),2.)
		for q in view.find_children("*","Light3D",true,false):lamps_.append([q,q.light_energy])
		for q in view.find_children("*","AudioStreamPlayer3D",true,false):if q.stream!=polo and q.playing and q.stream.get_length()>4.:q.stop()
	var lit:=u<3.75
	for i in FLASHES.size():
		if at_.call(FLASHES[i][0]):
			_stands(-.95-FLASHES[i][2],-1 if i==0 else 1,1.)
			_foley("reply",Vector3(0,2.4,-4.),-3.)
		if u>=FLASHES[i][0] and u<FLASHES[i][1]:lit=true
		if at_.call(FLASHES[i][1]):_at(load("res://audio/shock/lamp_out.wav"),Vector3(0,2.5,-3.),-3.,1.1)
	# It walks in the dark. He can count the steps.
	for q in [[4.0,-6.],[4.22,-5.2],[4.42,-4.5],[5.2,-3.6],[5.42,-3.],[5.66,-2.5]]:if at_.call(q[0]):_thud(Vector2(0,q[1]),1.)
	exposure=1. if lit and sin(u*70.)>-.75 else .016
	if u<3.75:exposure=1.
	lens.material.set_shader_parameter("gain",exposure)
	if at_.call(6.2):grip.hush()
	if u>7.05:
		# And now it is not dark any more.
		won=true
		closing_=-1.
		exposure=1.
		lens.material.set_shader_parameter("gain",1.)
		_stands(-1.75,1,1.)
		_caught()

func _started(id: String) -> void:
	arcade.start(id)
	heads.sweep(true)                    # they are on the same fuse
	machines[id][0].material_override.emission = Color("7fe39a")
	machines[id][0].material_override.albedo_color = Color("7fe39a")
	machines[id][1].light_color = Color("8be6a6")
	var at: Vector3 = tasks.list.filter(func(i): return i.id==id)[0].at
	_foley("clink2",at,-6)
	_foley("reply",at,-12)
	if game.mic.live:game.mic.cover(1.1)
	if tasks.left()>0:
		say("%d left." % tasks.left())

## M and recognized speech use the same reply path.
func _heard(word: String, _source: String) -> void:
	if word != "marco" or t<controls_at or taken>=0 or exiting>=0 or room_paused or not intro.ended:
		return
	if _source=="voice":
		if not game.mic.live or game.mic.deaf>0:return
		listening.command(game.mic.clock)
	if seeker.call_out(_me()):
		echo_until=-1
		called += 1
		say("Marco?",1.6)

func _voice(words: String) -> Color:
	return Color("d9b45c") if words.begins_with("Polo") else Color("e4e6e1")

func _polo(at: Vector2) -> void:
	if echo_mode:
		echo_point=at
		echo_until=t+4.5
	heard.append("polo")
	if heard.size()>8:heard.pop_front()
	if game.mic.live:game.mic.cover(polo.get_length()+.28)
	_at(polo,Vector3(at.x,1.75,at.y),0)
	arcade.stare()
	say("Polo!  [%s]"%_direction(at) if not echo_mode and game.sfx.sfx_vol<.1 else "Polo!",1.8)

func _direction(at:Vector2)->String:
	var relative:=cam.to_local(Vector3(at.x,cam.global_position.y,at.y))
	return "behind" if relative.z>absf(relative.x) else ("ahead" if -relative.z>absf(relative.x) else ("left" if relative.x<0 else "right"))

func _thud(at: Vector2, weight: float) -> void:
	if game.mic.live:game.mic.cover(thud.get_length()/.93+.22)
	_at(thud,Vector3(at.x,.1,at.y),lerpf(-16,-7,weight),ear.randf_range(.93,1.05))

func _title_blocked() -> bool:
	return seeker.state=="chase"


# ---------- Caught ----------
# It ends in the middle of things: its hands, its face, and then black and the dice table, as if nothing had happened.
# Astra's awakening at the desk goes here, in place of the plain fade.
# Gentler version, or flashes off: black at once.

const HAS_HIM:=.13             # it has pulled him round by now
const FACE_:=1.30              # and this is how long he sees it
var seized:=-1.0
var grip                       # the hit: shock.gd
var held_from:=[]
var near_lamp:OmniLight3D

func _caught() -> void:
	taken = 0
	scare = 0
	game.mic.close()
	for p in view.find_children("*","AudioStreamPlayer3D",true,false):
		p.stop()
	grip=preload("res://scripts/rooms/shock.gd").new(self)
	if grip.calm():
		grip.strike("clown")
		_gone()
		return
	seized=0.
	line_until=-9.
	caption.text=""
	var from:=Vector3(clown.position.x-cam.position.x,0,clown.position.z-cam.position.z)
	if from.length()<.05:from=-cam.global_basis.z*Vector3(1,0,1)
	held_from=[from.normalized(),clampf(from.length(),.75,1.3),yaw,pitch,cam.position]
	near_lamp=_lamp(cam.position,"d8e2d2",1.6,0.)
	clown.show()

func _seize(dt:float) -> void:
	grip.before()
	seized+=dt
	var from:Vector3=held_from[0]
	var k:=smoothstep(0.,HAS_HIM,seized)
	yaw=lerp_angle(held_from[2],atan2(-from.x,-from.z),k)
	pitch=lerpf(held_from[3],0.,k)
	cam.position=held_from[4]
	cam.rotation=Vector3(pitch,yaw,.16*sin(PI*k))
	# It is there. It looks. And then it comes closer still.
	var far:=lerpf(held_from[1],.45,pow(smoothstep(.04,.24,seized),1.4))-.05*smoothstep(.30,.75,seized)-.11*smoothstep(.84,.92,seized)
	clown.position=Vector3(cam.position.x,cam.position.y-1.785,cam.position.z)+from*far
	clown.rotation.y=atan2(from.x,from.z)
	clown.seize(seized,cam.global_position)
	# Its eyes where his are, whichever way it leans.
	clown.position+=cam.position+from*far+Vector3(0,-.02,0)-clown.head.global_position
	near_lamp.position=cam.position+from*.08+Vector3(0,-.24,0)
	near_lamp.light_energy=.34*smoothstep(.03,.16,seized)
	if grip.struck==0 and seized>=HAS_HIM*.6:grip.strike("clown",2.,true)
	lens.material.set_shader_parameter("fault",.35*smoothstep(.80,FACE_,seized))
	grip.frame(dt)
	if seized>=FACE_:
		seized=-1.
		_gone()

func _gone() -> void:
	clown.hide()
	veil.modulate.a = 1
	move_child(veil,-1)
	awake=TextureRect.new()
	awake.texture = picture
	awake.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	awake.size = Vector2(640,360)
	awake.mouse_filter = Control.MOUSE_FILTER_IGNORE
	awake.modulate.a = 0
	add_child(awake)

func _waking(dt: float) -> void:
	taken += dt
	awake.modulate.a = smoothstep(BLACK-1.1,BLACK,taken)
	_music_level(awake.modulate.a)
	if taken>=BLACK:
		_finish("completed" if won else "caught")

func goal() -> Dictionary:
	if echo_mode or not intro.ended or taken>=0 or closing_>=0.:return {}
	if tasks.left()==0:return {"at":Vector3(0,1.1,-.1),"say":"The front door."}
	var best := {}
	var near := INF
	for item in tasks.list:
		var d: float = cam.position.distance_to(item.at)
		if not item.done and d<near:
			near = d
			best = item
	# The machines have their own red lamps. The mark only comes when he has been lost for a good while.
	return {"at":best.at,"wait":2.4,"light":0.} if not best.is_empty() else {}

func _loose_things() -> void:
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.rects(BLOCKS,2.)
	loose.fence(bounds.grow(.2))
	for p in [["ball",Vector3(-1.2,.12,-3.4),"7c2f2a"],["ball",Vector3(6.95,.12,-8.5),"35605c"],["ball",Vector3(-5.9,.12,-13.9),"8a7440"],["can",Vector3(1.5,.07,-5.05),""],["can",Vector3(-7.4,.07,-7.6),"47543e"],["bucket",Vector3(7.9,.14,-16.8),""],["carton",Vector3(-8.1,.15,-10.4),""],["carton",Vector3(8.2,.15,-5.35),""],["paper",Vector3(.4,.05,-10.),""]]:
		loose.put(p[0],p[1],.4,p[2])

## A hall as big as this one works in the wind.
func _life()->Array:
	return [{"s":["res://audio/place/gust.wav"],"at":[Vector3(0,8,-10)],"every":[16.0, 38.0],"db":-10.0,"pace":0.06},
		{"s":["res://audio/foley/rope_creak1.wav","res://audio/foley/rope_creak4.wav","res://audio/foley/rope_creak7.wav"],"at":[Vector3(-7,5,-6),Vector3(7,5,-13),Vector3(0,6,-17)],"every":[9.0, 23.0],"db":-9.0,"pace":0.1},
		{"s":["res://audio/place/door0.wav","res://audio/place/door1.wav","res://audio/place/door2.wav"],"at":[Vector3(-12,1.4,-20),Vector3(12,1.4,-3)],"every":[24.0, 55.0],"db":-11.0,"pace":0.06},
		{"s":["res://audio/place/pipe0.wav","res://audio/place/pipe1.wav","res://audio/place/pipe2.wav"],"at":[Vector3(8,3,-9),Vector3(-8,3,-15)],"every":[14.0, 33.0],"db":-12.0,"pace":0.06}]

## Only what belongs to clowns and is not the one that hunts him (frights/clowns.gd). He has to be able to trust what he hears of that one.
func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/clowns.gd").new(self),"spots":[Vector3(-7.9,0,-4),Vector3(7.9,0,-4),Vector3(-7.9,0,-11),Vector3(7.9,0,-11),Vector3(-4.3,0,-17.7),Vector3(4.3,0,-17.7),Vector3(0,0,-17.9),Vector3(-3.35,0,-7.3),Vector3(3.35,0,-7.3),Vector3(-5.8,0,-7.5),Vector3(5.8,0,-7.5),Vector3(0,0,-10.7),Vector3(-2.,0,-13.3),Vector3(2.,0,-13.3)],"may":func():return intro.ended and taken<0. and echo_until<t and seeker.state!="chase"}
