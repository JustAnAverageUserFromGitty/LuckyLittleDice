extends "res://scripts/rooms/shaft.gd"
## Sounding Line. He measures how deep it is. Every time he measures, it's deeper.
## The counter and the dial always tell the truth. Only his eyes are fooled: looking down, the drop stretches.
##   LOOK over the rail, BOLT, SOUND 61 m, WRITE, BOLT that never lands, SOUND 214 m, WRITE (and the line moves),
##   SOUND: it doesn't end, and something is scratching. Then (M045, "Pull the Line") TAUT, LOST, BLAST, and the table.
## What is down there is never shown. The rope is lost whatever he does; `response` only says how.
enum {LOOK,BOLT,SOUND1,WRITE1,BOLT2,SOUND2,WRITE2,SOUND3,TAUT,LOST,BLAST,DONE}
const Rope:=preload("res://scripts/rooms/rope.gd")
const Burn:=preload("res://scripts/rooms/burn.gd")
const Scrawl:=preload("res://scripts/rooms/scrawl.gd")
const WayIn:=preload("res://scripts/rooms/score_line.gd")
const WayOut:=preload("res://scripts/rooms/phone_home.gd")
const Man:=preload("res://scripts/rooms/man_below.gd")
const DEPTH:={SOUND1:61.,SOUND2:214.,SOUND3:9999.}
const STOP:=412.                     # where the third one stops, and not because it has landed
const BRACE:=Vector3(1.98,1.46,-2.50)  # leaning over the rail with both hands on the rope
const EYE_UP:=HEIGHT-.04             # height of the line's end when the weight is standing
const AT_WINCH:=Vector3(1.02,0,-2.74)
const AT_LOG:=Vector3(.52,1.50,-3.80)
const TIN:=Vector3(1.70,1.06,-3.42)
const ROWS:=[.092,.060,.028,-.004,-.036,-.068]
var stage:=LOOK
var since:=0.
var stand:=Vector3.ZERO              # where his feet are; the camera leans out from here
var over_rail:=0.
var rail_at:=-99.
var rail_grip:=0.
var gaze:=0.
var still_mode:=false
var paid:=.35                        # metres of line out, the truth
var pace:=0.
var floor_at:=61.
var running:=false                   # the brake is off
var rising:=false                    # the motor is on
var at_winch:=0.
var ticked:=0
var landed:=false
var bow:=0.
var pull_back:=0.                    # line taken from the other end
var wobble:=0.
var needle:=0.
var brake_at:=0.
var crank_turn:=0.
var weight:Node3D
var lower:Node3D                     # a platform below
var own_line:ShaderMaterial
var counter:Label3D
var dial:Node3D
var dial_face:Basis
var bolt:Node3D
var page:Scrawl
var pencil:Node3D
var written:=0.
var bolt_at:=-1.
var bolt_from:=Vector3.ZERO
var saw_at:=0.
var hinted:=0.
var bulb:OmniLight3D
var sway_out:=Vector2.ZERO
var sway_speed:=Vector2.ZERO
var told:={}
var rope:Rope                        # the part he can reach
var feed:Rope                        # from the drum, over the wheel
var pins:=[]
var burns:={}                        # the marks on each palm
var burnt:=0.
var rope_work:={}
var brace:=0.
var body:=Vector3.ZERO
var body_v:=Vector3.ZERO
var response:=""                     # "pulled", "held" or "none"
var gone_at:=-1.
var strain:=0.
var shock:=0.
var flinch_at:=-9.
var below_at:=0.
var last_heard:=""
var huge                              # one breath of whatever lies under all of it
var huge_at:=0.
var huge_db:=0.
var huge_k:=1.
var breaths_:=0
var under_us:=[]                     # what is sounding down there now
var heard:=0
var tin_at:=-1.
var work_light:SpotLight3D
var lamp_full:=1.
var lamp_tilt:=Vector2.ZERO
var lamp_v:=Vector2.ZERO
var dust:CPUParticles3D
var grit:CPUParticles3D
var fall:=0.                         # how fast it is going down, as his ears believe it: late to start, late to stop
static var falling_tone:=true        # T: the tone that only ever goes down
var machine_at:=0.
var tunnel:=0.                       # how long he has been looking down: the drop goes on growing until he looks away
var answering:=0                     # echoes still to come
var answered:=0
var way_in=WayIn.new()
var way_out=WayOut.new()
var forced:=0.                       # seconds his head is still going down with the weight
var man                              # the one on the landing at 20 m
var man_yaw:=0.
var man_lit:=0.
var man_root:=Node3D.new()
var man_light:OmniLight3D
var man_wall:OmniLight3D             # what his lamp does to a wall that size
var man_spark:MeshInstance3D
var meet:=-1                         # how far that conversation has got. -1 not yet, MEETING.size() over
var meet_at:=0.
var gone:=-1.                        # when the landing went dark
var log_lines:=[]                    # [seconds, stage], for tests and pacing notes

const PIP:=["I'm somebody!","It's your turn."]
const RADIO:=["You at the lower platform?","Previous report says sixty metres.","Check it again before we pack up.","You sure you're reading that right?","Stop the line.","Top. It's only a little further."]
## PLACEHOLDER WORDS, for the user to change. [who, line or prompt, seconds before the next, sound]
const MEETING:=[
	["him","Top! That you up there?",0.,"hail0"],["ask","Answer him"],["me","It's me. How far have you got?",2.5],
	["him","Twenty. There's no end to the ladder.",3.4,"hail1"],
	["him","There's somebody under me. They've got a light.",4.2,"hail2"],["ask","Look where he's looking"],["me","There's nobody under you.",2.6],
	["him","They're waving.",2.9,"hail3"],["him","I'll just go and see.",2.2,"hail4"],["dark"],["me","Hey. Stay where you are!",3.0],["gone"]]

func _init():crossing_in=false

func talking()->bool:return meet>=0 and meet<MEETING.size()

func _voice(words:String)->Color:
	if words.begins_with("PULL"):return Color("ffb45e")
	if words in PIP:return Color("ffc2d4")
	if words in RADIO or MEETING.any(func(b):return b[0]=="him" and b[1]==words):return Color("e8c58a")
	return super(words)

## Its name is for the workshop only. In the story nobody tells you what this is.
func _title()->Array:return ["Bathophobia","Fear of depths"] if preview else []

func _skip():way_in.skip()

func _music(dt:float):
	if exiting>=0.:super(dt)
	elif t<4.:_music_level(1.-smoothstep(.3,3.2,t))

func _build():
	setup("8ba0a2",.0075)
	eye=1.6
	speed=1.7
	still_mode=soft
	bounds=Rect2(-1.42,-4.16,2.72,6.75)
	stand=Vector3(.1,eye,1.35)
	cam.position=stand
	cam.far=2500.
	var env:=cam.environment
	env.ambient_light_energy=.17
	env.fog_light_color=Color("010203")
	env.background_color=Color("010203")
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.4
	env.ssao_enabled=true
	env.ssao_radius=.4
	env.ssao_intensity=1.4
	lens.material.set_shader_parameter("clean",.75)
	torch.light_energy=.5
	torch.spot_range=26.
	torch.spot_angle=34.
	await breathe()
	await dig()
	await breathe()
	_lights(deck,true)
	lamp_full=work_light.light_energy
	weight=_take("Weight",view)
	_take("WeightGlass",weight)
	bulb=_weight_light(weight)
	await breathe()
	lower=_station_copy(TURN)
	await breathe()
	own_line=make_line()
	rope=Rope.new()
	view.add_child(rope)
	rope.hang(LINE)
	feed=Rope.new()
	view.add_child(feed)
	await breathe()
	_debris()
	await breathe()
	# The instruments' faces.
	var n:=Vector3(0,sin(.5),-cos(.5))
	dial_face=Basis(Vector3(-1,0,0),Vector3(0,cos(.5),sin(.5)),n)
	var head:=WINCH+Vector3(0,1.13,-.25)
	counter=Label3D.new()
	counter.font=preload("res://assets/fonts/DroidSerif-Bold.ttf")
	counter.font_size=64
	counter.pixel_size=.00066
	counter.outline_size=0
	counter.modulate=Color("efe6cf")
	deck.add_child(counter)
	counter.transform=Transform3D(dial_face,head+Vector3(.085,0,0)+n*.0562)
	dial=_take("Needle",deck)
	dial.position=head+Vector3(-.085,0,0)+n*.0605
	bolt=_take("Bolt",view)
	bolt.hide()
	pencil=_take("Pencil",view)
	page=Scrawl.new()
	deck.add_child(page)
	page.transform=Transform3D(Basis(Vector3.RIGHT,.42-PI/2),PAGE)
	for i in 3:_enter(i,[12,19,60][i])
	page.write(page.length)
	written=page.length
	_rest_pencil()
	await breathe()
	make_arms()
	await breathe()
	_man()
	await breathe()
	controls_at=1e6
	title_in=1e6
	_rig(0.)
	air(0.)
	await breathe()
	way_in.build(self)
	await breathe()
	way_out.build(self)

func _enter(row:int,metres:int):
	page.add("%d   %d m"%[row+1,metres],Vector2(-.085,ROWS[row]),.018)

## Waiting for the end: dust the pressure throws up, and grit that shakes loose above.
func _debris():
	var soft_dot:=GradientTexture2D.new()
	soft_dot.gradient=Gradient.new()
	soft_dot.gradient.offsets=PackedFloat32Array([0.,.35,.7,1.])
	soft_dot.gradient.colors=PackedColorArray([Color(1,1,1,1),Color(1,1,1,.52),Color(1,1,1,.12),Color(1,1,1,0)])
	soft_dot.fill=GradientTexture2D.FILL_RADIAL
	soft_dot.fill_from=Vector2(.5,.5)
	soft_dot.fill_to=Vector2(.5,0)
	for rising in [true,false]:
		var c:=CPUParticles3D.new()
		view.add_child(c)
		c.emitting=false
		c.one_shot=true
		c.explosiveness=.72 if rising else .35
		c.amount=(190 if rising else 90) if not soft else 24
		c.lifetime=5. if rising else 4.
		c.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
		c.position=Vector3(1.6,-7.,-4.5) if rising else Vector3(1.2,7.5,-3.2)
		c.emission_box_extents=Vector3(4.5,1.5,4.) if rising else Vector3(3.6,.6,4.)
		c.direction=Vector3.UP if rising else Vector3.DOWN
		c.spread=16.
		c.gravity=Vector3(0,-1.1,0) if rising else Vector3(0,-9.8,0)
		c.initial_velocity_min=5. if rising else 0.
		c.initial_velocity_max=9.5 if rising else 2.
		c.damping_min=1.1 if rising else 0.
		c.damping_max=1.8 if rising else 0.
		c.scale_amount_min=2.6 if rising else .010
		c.scale_amount_max=6.5 if rising else .035
		var m:=StandardMaterial3D.new()
		if rising:
			var q:=QuadMesh.new()
			c.mesh=q
			m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
			m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_texture=soft_dot
			m.albedo_color=Color(.30,.26,.21,.17)
			m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			m.vertex_color_use_as_albedo=true
			m.proximity_fade_enabled=true
			m.distance_fade_mode=BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
			m.distance_fade_min_distance=.4
			m.distance_fade_max_distance=2.
			c.color_ramp=Gradient.new()
			c.color_ramp.colors=PackedColorArray([Color(1,1,1,0),Color(1,1,1,1),Color(1,1,1,0)])
			c.color_ramp.offsets=PackedFloat32Array([0.,.12,1.])
			c.mesh.material=m
			dust=c
		else:
			c.mesh=BoxMesh.new()
			m.albedo_color=Color(.24,.22,.20)
			c.mesh.material=m
			grit=c

func _weight_light(w:Node3D)->OmniLight3D:
	var l:=OmniLight3D.new()
	w.add_child(l)
	l.position=Vector3(0,-.385,0)
	l.light_color=Color("ffb05a")
	l.light_energy=1.7
	l.omni_range=15.
	l.omni_attenuation=1.1
	l.shadow_enabled=true
	spark(w,Vector3(0,-.385,0),"ffa24a",1.1,1.5).material_override.set_shader_parameter("least",.024)
	return l

func _lights(to:Node3D,here:bool):
	var l:=SpotLight3D.new()
	to.add_child(l)
	l.position=Vector3(1.30,2.56,-3.40)
	l.rotation=Vector3(-PI/2+.10,0,0)
	l.light_color=Color("ffd2a0")
	l.light_energy=6.6
	l.spot_range=15.
	l.spot_angle=66.
	l.spot_attenuation=.85
	l.shadow_enabled=here
	l.shadow_bias=.04
	if not here:return
	work_light=l
	var small:=OmniLight3D.new()
	to.add_child(small)
	small.position=Vector3(.45,1.40,-4.34)
	small.light_color=Color("ffc98c")
	small.light_energy=.07
	small.omni_range=1.5
	small.shadow_enabled=true
	small.shadow_bias=.03
	var red:=OmniLight3D.new()
	to.add_child(red)
	red.position=Vector3(-.55,2.42,2.75)
	red.light_color=Color("ff4a2c")
	red.light_energy=.9
	red.omni_range=4.5

## Another platform like this one. Nothing on it gives away that it isn't this one.
func _station_copy(turn:float)->Node3D:
	var s:=Node3D.new()
	view.add_child(s)
	for p in deck.get_children():
		if p is MeshInstance3D:s.add_child(p.duplicate())
	s.set_meta("turn",turn)
	_lights(s,false)
	s.set_meta("lamps",[s.get_child(-1),spark(s,Vector3(1.3,2.56,-3.4),"ffc98c",1.2,.9)])
	s.hide()
	return s

func _place(s:Node3D,y:float):
	s.transform=station(s.get_meta("turn"),sunk(y))

func _lit(s:Node3D,on:bool):
	for l in s.get_meta("lamps"):l.visible=on

func _begin():
	for l in [["air",-17.],["line",-33.],["motor",-27.],["works",-25.],["dive",-19.],["gale",-23.],["risset",-24.],["strain",-19.],["res://audio/foley/rope_strain.wav",-3.],["rip",-13.],["maw",-11.]]:loop(l[0],l[1])

## The way in is over and he is standing at the winch.
func begin_work():
	controls_at=t
	title_in=t+.8
	title_out=t+4.4
	hinted=t

# ---------------------------------------------------------------- the man below

func _man():
	view.add_child(man_root)
	man=Man.new()
	man_root.add_child(man)
	man_wall=OmniLight3D.new()
	man_root.add_child(man_wall)
	man_wall.position=man.LADDER+Vector3(0,1.8,-1.2)
	man_wall.light_color=Color("ffd9a0")
	man_wall.omni_range=9.
	man_wall.light_energy=0.
	man_spark=spark(man.hat,Vector3(0,.10,-.16),"ffdca0",.55,1.2)
	# A ladder of his own, over the edge of the landing and down out of the light.
	var at:=at_wall(MARKS[20],-20.)
	var rungs:=[]
	var rails:=[]
	for i in 260:rungs.append(at*Transform3D(Basis(Vector3.BACK,PI/2),man.LADDER+Vector3(0,1.12-i*man.RUNG,0)))
	for i in 37:
		for s in [-1,1]:rails.append(at*Transform3D(Basis(),man.LADDER+Vector3(s*.21,.2-i*2.,0)))
	for r in [[rungs,.015,.42],[rails,.022,2.02]]:
		var bar:=CylinderMesh.new()
		bar.top_radius=r[1]
		bar.bottom_radius=r[1]
		bar.height=r[2]
		bar.radial_segments=8
		bar.rings=1
		bar.material=_stuff("iron")
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=bar
		mm.instance_count=r[0].size()
		for i in r[0].size():mm.set_instance_transform(i,r[0][i])
		var node:=MultiMeshInstance3D.new()
		node.multimesh=mm
		node.custom_aabb=AABB(Vector3(-40,-400,-60),Vector3(80,420,90))
		view.add_child(node)
	man.near.omni_range=4.5
	for thing in hung:
		if thing[0] is Label3D and thing[0].text=="20" and thing[0].pixel_size<.012:thing[0].modulate.a*=.35      # so that he is what you see there
		if thing[0] is OmniLight3D and absf(thing[1]+17.7)<.1:man_light=thing[0]

## Pose everything that is only placed once the scene runs, so it is drawn behind the loading picture.
func _prepare_view()->void:
	await super()                                # what his hands can feel, or it is all read when he takes the winch
	await Card.settle()
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var from:=cam.transform
	_rig(0.)
	_meeting(0.)
	var shown:=man_root.visible
	man_root.show()
	for p in [LINE+Vector3(0,-6,0),man_root.global_position+Vector3(0,1,0)]:
		cam.look_at_from_position(Vector3(0,eye,0),p)
		await RenderingServer.frame_post_draw
	man_root.visible=shown
	cam.transform=from

func _meeting(dt:float):
	if gone<0. and meet>=MEETING.size():
		man_root.hide()
		return
	if gone<0.:
		var at:=at_wall(MARKS[20],sunk(-20.)+.06)
		man_root.transform=at
		# He stands at the edge with one hand on the rail and his face turned up to you.
		var up:=at.affine_inverse()*cam.global_position
		var spot:=Vector3(.45+.05*sin(t*.4),man.STAND,2.22)
		var to:=up-spot
		var speaks:bool=said()!="" and meet>0 and MEETING[mini(meet-1,MEETING.size()-1)][0]=="him"
		var below:bool=meet>=5 and not speaks
		var hands:={-1:{"aim":Vector3(.72,1.06,2.62),"raise":.9,"grip":1.},1:{"aim":spot+Vector3(-.10,.35+.22*(.5+.5*sin(t*5.2)),.42),"raise":1. if speaks or meet<2 else 0.,"grip":0.}}
		man_yaw=atan2(-to.x,-to.z)
		man.step(dt,spot,man_yaw,-.5 if below else clampf(atan2(to.y,Vector2(to.x,to.z).length()),-.4,.75),{"hands":hands})
	else:
		var b:=t-gone
		if b<=dt*1.5:man_lit=man_light.light_energy
		# The landing's light dies under him, relay click first. It never goes out in one frame.
		man_light.light_energy=man_lit*(1.-smoothstep(.15,2.6,b))*(1. if soft else 1.-.35*smoothstep(.2,.3,b)*(1.-smoothstep(.3,.55,b)))
		cold_spark.multimesh.set_instance_transform(0,Transform3D(Basis().scaled(Vector3.ONE*.0001),Vector3(0,900,0)))
		# His lamp sinks while he steps over to the ladder. You never lose him. Then hand under hand, a long way down.
		man.down=maxf(0.,b-1.5)*.72
		man_root.position.y=sunk(-20.-man.down*(1.+.10*man.down))+.06
		man_root.visible=b<10.6
		if b<=1.5:
			var over:=smoothstep(.1,1.4,b)
			var hold:={}
			for s in [-1,1]:hold[s]={"aim":Vector3(man.LADDER.x+s*.17,man.rung(0 if s>0 else 1)+1.46,man.LADDER.z),"raise":smoothstep(.45 if s>0 else .7,1.4,b),"grip":smoothstep(1.,1.4,b)}
			var spot:=Vector3(.45,man.STAND,2.22).lerp(Vector3(man.LADDER.x,man.STAND+.16,man.LADDER.z+.46),over)+Vector3(0,.40*sin(PI*over),0)
			man.step(dt,spot,lerp_angle(man_yaw,0.,smoothstep(.0,.9,b)),lerpf(-.1,-.35,over),{"hands":hold})
		elif man_root.visible:man.climb(dt,-.35-.35*smoothstep(1.5,4.,b))
		var left:=(1.-smoothstep(7.5,10.5,b))*(1.-.72*smoothstep(0.,.45,b)*(1.-smoothstep(1.5,2.3,b)))
		man.lamp.light_energy=5.*left
		man.near.light_energy=.9*left
		man_wall.light_energy=1.6*left*smoothstep(1.5,2.2,b)
		man_spark.material_override.set_shader_parameter("strength",1.2*left)
	if not talking():return
	var beat:Array=MEETING[meet]
	if t<meet_at:return
	if beat[0]=="ask":
		offer(beat[1])
		return
	meet+=1
	match beat[0]:
		"him":
			var mouth:Vector3=man_root.global_position+Vector3(0,1.6,0)
			say(beat[1],maxf(2.,float(beat[2])-.3))
			_sound_below(beat[3],mouth,mouth,1. if not soft else -4.,1.)
			meet_at=t+maxf(2.2,float(beat[2]))
		"me":
			say(beat[1],float(beat[2]))
			meet_at=t+float(beat[2])
		"dark":
			gone=t
			ring("relay",cam.position+Vector3(2.,-3.,0),-8.)
			meet_at=t+1.1
	if not talking():
		_later(6.6,func():say("...Hello?",2.2))
		_later(10.,func():
			say("There has to be a bottom.")
			to_stage(BOLT))

## Turn his head towards something, a little more every frame. The player can pull against it and will not win.
func _turn_to(p:Vector3,k:float):
	var d:=p-cam.position
	yaw=lerp_angle(yaw,atan2(-d.x,-d.z),k)
	pitch=clampf(pitch+k*(atan2(d.y,Vector2(d.x,d.z).length())-cam.rotation.x),-1.1,1.1)

# ---------------------------------------------------------------- play

func to_stage(s:int):
	stage=s
	since=t
	hinted=t
	log_lines.append([snappedf(t,.1),s])
	if DEPTH.has(s):
		floor_at=DEPTH[s]
		landed=false
		lower.visible=s!=SOUND3           # the weight's own lamp shows it, nothing else does
		_lit(lower,false)
		rope_work={}

func sounding()->bool:return stage in [SOUND1,SOUND2,SOUND3]
func slack()->float:return maxf(0.,paid-floor_at)

func _near(p:Vector3,reach:float,narrow:float)->bool:
	var d:=p-cam.position
	return Vector2(d.x,d.z).length()<reach and d.normalized().dot(-cam.global_basis.z)>narrow

func _at_winch()->bool:
	return Vector2(AT_WINCH.x-cam.position.x,AT_WINCH.z-cam.position.z).length()<1.35 and (_near(WINCH+Vector3(-.1,.9,-.3),1.9,.45) or gaze>.35
		or pitch<-.75 and Vector2(WINCH.x-cam.position.x,WINCH.z-cam.position.z).length()<.95)      # close over it and looking down: it is still the winch he stands at

func play(_dt:float):
	if not job.is_empty():return
	if not rope_work.is_empty():
		if stage==TAUT and rope_work.kind=="fight" and t-rope_work.at>.8 and t-rope_work.heave_at>1.05:offer("Pull")
		return
	match stage:
		BOLT,BOLT2:
			if bolt_at<0. and _near(TIN,1.5,.60):offer("Drop a bolt")
		SOUND1,SOUND2,SOUND3:
			if running:offer("Brake")
			elif _at_winch():
				if told.has("stop"):pass
				elif slack()>.45:offer("Take up the slack" if stage==SOUND1 else "Haul in the slack")
				elif paid<floor_at-.05:offer("Let the line down" if paid<1. else "Let it down")
		WRITE1,WRITE2:
			if written<page.length:
				if _near(PAGE,1.5,.55):offer("Write it down")
			elif paid>.4 and not rising and pull_back<=0. and not told.has("busy") and _at_winch():offer("Bring it up")
		TAUT:
			if t-since>.9 and _near_rope():offer("Grab the rope")
		LOST:
			if t-since<.75 and response=="none" and _near_rope():offer("Grab the rope")      # too late, and he tries anyway
	if stage==LOOK:_meeting(_dt)
	_hints()

func _hints():
	if t-hinted<14. or meet>=0 and stage==LOOK or said()!="" or offered!="":return
	hinted=t
	match stage:
		LOOK:say("Look over the rail, by the winch.")
		BOLT:say("Bolts. In the tin on the rail.")
		BOLT2:
			if bolt_at<0.:say("Try another bolt.")
		SOUND1,SOUND2,SOUND3:
			if not running and paid<floor_at:say("The brake's on the winch.")
		WRITE1,WRITE2:say("Write it down." if written<page.length else "Bring the weight up.")

func _press(key:int):
	if key==KEY_R:
		still_mode=true if soft else not still_mode
		say("Steady view" if still_mode else "Depth restored",2.)
	elif key==KEY_T:
		falling_tone=not falling_tone
		say("Falling tone on" if falling_tone else "Falling tone off",2.)
	elif key==KEY_H:
		hinted=-99.
		line_until=t
	if key==KEY_E and way_out.u>=0.:
		way_out.skip()
		return
	if key!=KEY_E or offered=="" or not job.is_empty():return
	if talking() and MEETING[meet][0]=="ask":
		meet+=1
		meet_at=t+.15
		return
	if offered=="Pull":
		_heave()
		return
	if not rope_work.is_empty():return
	match offered:
		"Drop a bolt":do_bolt()
		"Let the line down","Let it down":_brake(false)
		"Brake":_brake(true)
		"Take up the slack":do_crank()
		"Write it down":do_write()
		"Bring it up":do_up()
		"Haul in the slack":_begin_rope("slack")
		"Grab the rope":
			_begin_rope("fight")
			if stage==LOST:
				response="late"
				flinch_at=-9.
				rope_work.lost=t+.55

func _brake(on:bool):
	if on and told.has("order"):
		# It is on. It has been on since they told him. The line goes on running.
		ring("brake",WINCH+Vector3(0,.8,-.3),-12.,.92)
		return
	running=not on
	if running and stage==SOUND1 and not told.has("see"):
		told.see=true
		say("Let's see how far this thing goes.",2.4)
	if running:forced=3.2 if soft else 2.5        # he watches it go. Every time
	ring("brake",WINCH+Vector3(0,.8,-.3),-15.,1. if on else 1.1)
	if on and landed and slack()<=.45:
		paid=floor_at
		_measured()

func _measured():
	if stage!=SOUND1 and stage!=SOUND2:return
	say("%d metres."%int(floor_at))
	var first:=stage==SOUND1
	_enter(3 if first else 4,int(floor_at))
	to_stage(WRITE1 if first else WRITE2)

# ---------------------------------------------------------------- his hands

func do_bolt():
	var first:=stage==BOLT
	var out:=Vector3(2.02,1.20,-3.24)
	var follow:=func(u:float)->Vector3:
		return TIN.lerp(out,smoothstep(.25,1.15,u))+Vector3(0,.13*sin(PI*smoothstep(.15,1.15,u)),0)
	var watch:=func(u:float)->Vector3:
		return TIN if u<.3 else out+Vector3(.05,-.5*smoothstep(.9,1.5,u),0)
	var on:=func():
		ring("click1",TIN,-24.,1.9)
		bolt.show()
	var off:=func():
		bolt_from=bolt.position
		bolt_at=t
		if first:_later(sqrt(2.*61./9.81)+61./343.,_bolt_lands)
		else:
			_later(7.5,func():
				say("I didn't hear it.")
				to_stage(SOUND2))
	reach_for(-1,TIN,Vector3(1.46,1.52,-3.30),{"follow":follow,"watch":watch,"hold":1.75,"on":on,"off":off,"face":-PI/2,"rise":-1.0,
		"shape":{"pinch":Vector3(-.10,.95,.12),"wrist":Vector3(-.85,.25,-.10)}})

func _bolt_lands():
	bolt.hide()
	ring("bolt_far",LINE+Vector3(.4,-7,0),-9.)
	bolt_at=-1.
	_later(1.6,func():
		say("Sixty, give or take.")
		to_stage(SOUND1))

func do_crank():
	var from:=paid
	var turns:=clampf(slack()/1.1,1.,4.)
	var hub:=WINCH+Vector3(0,.78,-.376)
	var follow:=func(_u:float)->Vector3:
		return hub+Vector3(sin(crank_turn),cos(crank_turn),0)*.205
	var on:=func():
		_move(turns*.62,func(k:float):
			crank_turn=TAU*turns*smoothstep(0.,1.,k)
			paid=lerpf(from,floor_at,smoothstep(0.,1.,k)))
	var off:=func():
		crank_turn=0.
		paid=floor_at
		_measured()
	reach_for(1,follow.call(0.),Vector3(1.12,1.44,-2.86),{"follow":follow,"hold":turns*.62+.15,"look":WINCH+Vector3(0,1.0,-.3),"on":on,"off":off,"face":-PI*.80,"rise":-.55,
		"shape":{"hold":["wrap",.018],"x":Vector3.BACK,"either":true}})

func do_up():
	var button:=WINCH+Vector3(-.26,.740,-.372)
	var on:=func():
		piece("Up").position.z+=.006
		ring("click0",button,-16.,.8)
		rising=true
	reach_for(1,button,Vector3(1.02,1.42,-2.92),{"on":on,"off":func():piece("Up").position.z-=.006,"hold":.25,"face":-PI*.62,"rise":-.5,
		"shape":POKE})

func _tip()->Vector3:return page.global_transform*Vector3(page.tip.x,page.tip.y,.0005)

func _rest_pencil():
	pencil.transform=Transform3D(Basis(Vector3.RIGHT,.42)*Basis(Vector3.UP,.05)*Basis(Vector3.BACK,.03-PI/2),PAGE+Vector3(-.025,-.040,.110))          # its point to the left, as he will need it

func do_write():
	var from:=written
	var to:=page.length
	var secs:=(to-from)/.062+1.1
	var pen_from:=pencil.global_transform
	var row:float=ROWS[{WRITE1:3,WRITE2:4}.get(stage,4)]
	var start:=page.global_transform*Vector3(-.083,row+.013,.010)
	var beat:=[0]
	# He takes it between thumb and fingers from above, and turns it in his hand as it comes up. The edge of his hand lies on the paper.
	var on_page:=page.global_basis.orthonormalized()
	var lean_:=on_page*Vector3(.084,-.519,.85)
	const HELD:=.036                              # from its point to his fingers
	var shape:={"hold":["pads",.0074],"x":on_page*Vector3(-.62,.78,0),"k":0.,
		"then":{"hold":["pen",.0074],"aim":pen_from.origin,"x":lean_,"y":on_page*Vector3(.811,-.463,-.356)}}
	var follow:=func(u:float)->Vector3:
		var k:=clampf((u-.8)/(secs-1.1),0.,1.)
		page.write(lerpf(from,to,k))
		if k>0. and k<1. and int(u/.62)!=beat[0]:
			beat[0]=int(u/.62)
			ring("pencil",PAGE,-17.,ear.randf_range(.9,1.1))
		var at:=start if k<=0. else _tip()
		var held:=smoothstep(0.,.75,u)*(1.-smoothstep(secs,secs+.75,u))
		var pose:=Transform3D(Basis(Quaternion(pen_from.basis.y.normalized(),lean_.normalized()))*pen_from.basis,at)
		var now_:=pen_from.interpolate_with(pose,held) if held<1. else pose
		now_.origin+=on_page.z*.030*sin(PI*held)
		pencil.global_transform=now_
		var hand_at:=now_*Vector3(0,HELD,0)
		shape.k=smoothstep(.0,.62,held)               # the hand turns first, and the pencil with it
		shape.then.aim=hand_at
		shape.then.x=now_.basis.y.normalized().lerp(lean_,held).normalized()
		return hand_at+on_page.z*.003*(1.-held)
	var off:=func():
		written=page.length
		page.write(page.length)
		_rest_pencil()
		match stage:
			WRITE1:say("Sixty-one. Same as the report.")
			WRITE2:
				told.busy=true
				_later(.7,_taken)
	reach_for(1,pen_from.origin,AT_LOG,{"follow":follow,"hold":secs+.8,"look":PAGE+Vector3(0,0,-.01),"off":off,"face":0.,"rise":-.35,
		"shape":shape})

## While his back is turned, somebody at the other end picks the weight up and puts it down again.
func _taken():
	_three_clicks(0.)
	_later(3.4,func():_move(1.1,func(k:float):pull_back=3.*(1.-k)))
	_later(4.6,func():
		ring("groan",LINE,-17.)
		say("The line moved.")
		told.erase("busy"))

func _three_clicks(wait:float):
	for i in 3:
		_later(wait+i*.42,func():
			ring("click%d"%i,WINCH+Vector3(0,.8,0),-9.,.92)
			pull_back=float(i+1))

# ---------------------------------------------------------------- the line

func _line(dt:float):
	if running:
		var most:float={SOUND1:5.4,SOUND2:15.,SOUND3:18.}.get(stage,5.)
		if stage==SOUND3 and paid>STOP-9.:most=2.4
		if landed:most=2.2
		pace=move_toward(pace,most,dt*(2.6 if pace<most else 9.))
		paid+=pace*dt
		if paid>=floor_at and not landed:_land()
		if slack()>(5. if stage==SOUND1 else 2.1):
			_brake(true)
			say("That's all it wants.")
	elif rising:
		pace=move_toward(pace,-9. if floor_at<100. else -26.,dt*6.)
		if paid<30.:pace=maxf(pace,-1.2-paid*.8)
		paid=maxf(.35,paid+pace*dt)
		if paid<=.35:
			rising=false
			pace=0.
			ring("brake",WINCH+Vector3(0,.8,0),-17.,.9)
			lower.hide()
			if stage==WRITE1:to_stage(BOLT2)
			elif stage==WRITE2:
				say("Once more. Just to be sure.")
				to_stage(SOUND3)
	else:pace=move_toward(pace,0.,dt*40.)
	# The pawl counts. Too fast to hear one by one, it becomes a purr.
	if int(paid)!=ticked:
		ticked=int(paid)
		if absf(pace)<7. or ticked%3==0:ring("click%d"%(absi(ticked)%3),WINCH+Vector3(0,.85,0),-15. if landed or rising else -11.,ear.randf_range(.94,1.05))
	if stage==SOUND2 and not told.has("gone") and paid>62.:
		told.gone=true
		say("Sixty metres... still going.",2.4)
		_later(3.1,func():
			say("You sure you're reading that right?",2.2)
			ring("radio1",WINCH+Vector3(0,1.,0),-8.))
		_later(6.0,func():say("Yeah. Something's not right.",2.4))
	if stage==SOUND3:
		for w in [["order",250.,"Stop the line."],["him",352.,"Top. It's only a little further."]]:
			if not told.has(w[0]) and paid>w[1]:
				told[w[0]]=true
				say(w[2])
				if w[0]=="order":
					ring("radio0",WINCH+Vector3(0,1.,0),-7.)
					ring("brake",WINCH+Vector3(0,.8,-.3),-12.,.92)
					_later(2.6,func():say("I already did.",2.2))
				if w[0]=="him":ring("radio2",WINCH+Vector3(0,1.,0),-8.,.86)       # the man from the landing. He went down a ladder
		if paid>=STOP and not told.has("stop"):
			# It stops. Nothing under it, nothing pulling. The whole shaft listens.
			told.stop=true
			running=false
			pace=0.
			floor_at=paid-.5
			ring("land_far",LINE+Vector3(0,-9,0),-17.,.8)
			_later(1.5,func():say("Is that the bottom?",2.))
			_later(4.3,_tighten)
	elif stage==LOST and gone_at<0.:paid+=minf(26.,(t-since)*90.)*dt

func _land():
	landed=true
	wobble=1.
	pace=minf(pace,3.)
	ring("land_far",LINE+Vector3(0,-7,0),-8. if stage==SOUND1 else -14.,1. if stage==SOUND1 else .88)

func _rig(dt:float):
	var end:=LINE+Vector3(0,-paid,0)
	if landed or stage in [WRITE1,WRITE2]:end.y=maxf(end.y,-floor_at+EYE_UP)
	if lower.visible:_place(lower,-floor_at)
	var hang:=smoothstep(1.2,0.,paid)
	end.y=sunk(end.y)
	weight.position=end+Vector3(0,.02,0)
	weight.rotation=Vector3(.03*sin(t*1.3)*hang,paid*.08+t*.05*hang,.024*sin(t*1.7)*hang)
	bulb.shadow_enabled=paid<14.
	bulb.omni_range=lerpf(15.,34.,smoothstep(8.,40.,paid))
	bulb.light_energy=lerpf(1.7,7.,smoothstep(8.,40.,paid))
	# The rope: simulated as far as he can reach, a plain line below that.
	var span:=clampf(paid,.30,Rope.GAP*(Rope.N-1))
	var top:=LINE+deck.position
	var loose:=clampf(slack()*.05,0.,.05)*(0. if stage>=TAUT else 1.)
	rope.gap=span/(Rope.N-1)
	rope.run=paid-pull_back-float(rope_work.get("lift",0.))
	rope.clock=t
	rope.fast=lerpf(rope.fast,smoothstep(1.5,7.,absf(pace) if stage<TAUT else (20. if stage==LOST else 0.)),1.-exp(-maxf(dt,.001)*12.))
	rope.ringing=.0035*strain+.0025*clampf(absf(pace)/9.,0.,1.)
	var tail:=top+Vector3(0,-span+loose,0) if paid>span+.01 else Vector3(LINE.x,end.y,LINE.z)
	tail+=Vector3(sin(t*.9),0,cos(t*.7))*.012*(1.-strain)
	if gone_at>0.:tail=rope.at[Rope.N-1]+Vector3(0,-30.*dt,0)
	if dt>0.:rope.step(dt,null if gone_at>0. else top,tail,1.,pins)
	rope.visible=gone_at<0. or t-gone_at<1.6
	if feed.visible:
		var hub:=Vector3(WINCH.x+.04,.89,WINCH.z)+deck.position
		var wheel:=Vector3(LINE.x-.095,LINE.y,LINE.z)+deck.position
		var path:=[]
		for i in 9:path.append(hub.lerp(wheel+Vector3(-.03,.094,.02),i/8.)+Vector3(0,(.003*sin(t*43.)*(clampf(absf(pace)/9.,0.,1.)+strain)-.018*(1.-strain))*sin(i/8.*PI),0))
		for i in 4:path.append(wheel+Vector3(sin(i*PI/6.),cos(i*PI/6.),0)*.095)
		feed.run=rope.run
		feed.lay(path)
	for p in [["top",rope.at[Rope.N-1]],["bottom",end+Vector3(0,-.01,0)],["bow",0.],["hum",clampf(absf(pace)/9.,0.,1.)+strain if not landed else 0.],["clock",t]]:own_line.set_shader_parameter(p[0],p[1])
	own_line.get_meta("node").visible=gone_at<0. and paid>span+.01
	counter.text="%05.1f"%maxf(0.,paid-pull_back)
	piece("Drum").rotation.z=-paid*2.1
	piece("Sheave").rotation.z=-paid*10.
	piece("Crank").rotation.z=-crank_turn
	brake_at=move_toward(brake_at,.42 if running and not told.has("order") else 0.,dt*3.2)
	piece("Brake").rotation.z=-.16+brake_at
	# Tension: heavy while it hangs, nothing once it stands on something.
	var weighs:=1.22 if stage==TAUT else (0. if slack()>.05 or stage>TAUT else 1.)
	if stage in [WRITE1,WRITE2] and not rising:weighs=.3 if pull_back<=0. else 0.
	needle=lerpf(needle,weighs,1.-exp(-dt*(9. if weighs<needle else 4.)))
	wobble=maxf(0.,wobble-dt*.8)
	var shake:=.02*sin(t*23.)*clampf(absf(pace)*.2,0.,1.)+wobble*.25*sin(t*19.)
	dial.basis=dial_face*Basis(Vector3.BACK,1.1-2.2*(.06+.80*needle)-shake)
	if bolt_at>0. and bolt.visible:
		var f:=t-bolt_at
		bolt.position=Vector3(bolt_from.x+.10*f,sunk(bolt_from.y-4.905*f*f),bolt_from.z)
		bolt.rotation=Vector3(f*7.,f*3.,f*5.)
		if f>4.5:bolt.hide()
	elif not job.is_empty() and job.side==-1 and job.grip>.4:
		bolt.position=job.aim
		bolt.basis=Basis(Quaternion(Vector3.UP,job.shape.pinch.normalized()))

# ---------------------------------------------------------------- the rope in his hands
# rope_work is like `job`, but he keeps his own eyes: after the first moment the player looks where they like.
#   kind "slack": hand over hand, until the slack is in.   kind "fight": it pulls back.

func _begin_rope(kind:String):
	rope_work={"kind":kind,"at":t,"yaw":yaw,"pitch":pitch,"from":cam.position,"heaves":0,"heave_at":-9.,"lift":0.,"lift_v":0.,"lost":-1.}
	body=Vector3.ZERO
	body_v=Vector3.ZERO
	for i in 2:_later((.50 if kind=="slack" else .72)+.16*i,func():ring("grab",LINE+Vector3(0,-.7,0),-16.,ear.randf_range(.9,1.1)))

func _near_rope()->bool:
	return Vector2(cam.position.x-1.45,cam.position.z-LINE.z).length()<1.75 and -cam.global_basis.z.dot(Vector3.RIGHT)>-.35

func _rope_spot(y:float,inward:=0.)->Vector3:return Vector3(LINE.x-.02-inward,y,LINE.z)

func _grip_rope(side:int,aim:Vector3,raise:float,close:float):
	# A fist round it, the thumb on top, the wrist straight behind it: that is how anybody pulls.
	holds[side]={"aim":aim,"raise":raise,"grip":close,"hold":["wrap",.0135],"x":Vector3.DOWN}

const WIND:=.17
func _heave():
	rope_work.heaves+=1
	rope_work.heave_at=t
	# He sets his feet and breathes in first. Then it takes the load, and the rope says so.
	_later(WIND,func():
		ring("grab",LINE+Vector3(0,-.6,0),-15.,.9)
		_at(steps.pick("res://audio/foley/rope_creak"),LINE+Vector3(0,-.5,0),-4.,ear.randf_range(.94,1.02))
		_at(steps.pick("res://audio/foley/rustle"),cam.position-Vector3.UP*.4,-7.)
		ring("groan",WINCH+Vector3(0,1.2,0),-17.,ear.randf_range(.95,1.05)))

func _at_rope(dt:float):
	var w:=rope_work
	var u:float=t-w.at
	brace=move_toward(brace,0. if w.has("end") else 1.,dt/(.75 if w.has("end") else .60))
	var b:=smoothstep(0.,1.,brace)
	if u<.7:
		var k:=smoothstep(0.,.7,u)
		yaw=lerp_angle(w.yaw,-PI/2,k)
		pitch=lerpf(w.pitch,-.73,k)
	pins.clear()
	var lean_to:=Vector3.ZERO
	if w.kind=="slack":lean_to=_hand_over_hand(w,u,dt)
	else:lean_to=_fight(w,u,dt)
	# His weight: it starts late, carries on, and settles.
	var left:=minf(dt,.1)
	while left>0.:
		var h:=minf(left,1./120.)
		left-=h
		body_v+=((lean_to-body)*58.-body_v*10.)*h
		body+=body_v*h
	var home:=Vector3(clampf(w.from.x,.9,1.25),eye,clampf(w.from.z,-3.3,-1.9))
	if w.has("end") and brace<=0.:
		cam.position=home
		stand=home
		rope_work={}
		return
	var start:Vector3=home if w.has("end") else w.from
	cam.position=start.lerp(BRACE,b)+body*b+Vector3(0,.004*sin(t*1.81),0)
	cam.rotation=Vector3(pitch,yaw,body.z*.5-body.x*.10)
	last_view=Vector2(pitch,yaw)
	stand=Vector3(clampf(cam.position.x,bounds.position.x,bounds.end.x),eye,cam.position.z)

func _hand_over_hand(w:Dictionary,u:float,dt:float)->Vector3:
	const BEAT:=1.15
	const HELD:=.62
	const STROKE:=.36
	var on:=smoothstep(.30,.62,u)
	var go:=u-.72
	var rate:=STROKE/(BEAT*HELD)
	var tug:=0.
	if go>0. and not w.has("end"):
		paid=maxf(floor_at,paid-rate*dt)
		if paid<=floor_at:
			w["end"]=t
			_later(.35,_measured)
	var off:=smoothstep(0.,.35,t-w.end) if w.has("end") else 0.
	for side in [-1,1]:
		var p:=fposmod(maxf(go,0.)/BEAT+(.5 if side>0 else .16),1.)
		if w.has("end"):p=w.get("p%d"%side,p)
		else:w["p%d"%side]=p
		var hold:=p<HELD
		var k:=p/HELD if hold else (p-HELD)/(1.-HELD)
		# Pull up to the chest; let go, pass the other hand outside, reach down, take it again.
		var y:=lerpf(1.03,1.03+STROKE,k) if hold else lerpf(1.03+STROKE,1.03,smoothstep(.08,.92,k))
		var away:=0. if hold else sin(PI*k)
		var aim:=_rope_spot(y)+Vector3(-.055*away,.02*away,.060*side*away)
		var close:=1. if hold else 1.-smoothstep(0.,.22,k)*(1.-smoothstep(.80,1.,k))
		if hold:tug+=sin(PI*k)*side
		_grip_rope(side,aim+Vector3(-.16,-.10,.05*side)*off,on*(1.-off),close*(1.-off)*smoothstep(.5,.7,u))
		if hold and on>.9 and off<=0.:pins.append(aim)
	return Vector3(-.018,-.03,.022*tug)

func _fight(w:Dictionary,u:float,dt:float)->Vector3:
	var lost:bool=w.lost>=0. and t>=w.lost
	var l:float=t-w.lost if lost else 0.
	var since_heave:float=t-w.heave_at
	var n:=float(w.heaves)
	var wind:=sin(PI*clampf(since_heave/(WIND+.06),0.,1.)) if not lost else 0.
	var tired:=minf(n*.07,.28)                 # each pull is slower and shorter than the last
	var heaving:=smoothstep(WIND-.04,WIND+.12+tired,since_heave)*(1.-smoothstep(.72,1.02,since_heave)) if not lost else 0.
	# The harder he pulls, the more it takes back.
	var want:=(.18-.06*tired)*heaving-.028*wind-(1.-heaving)*(.02+.055*n)*smoothstep(.9,1.6,u)
	if lost:want=-.34
	w.lift_v+=((want-w.lift)*(70. if heaving>.1 or lost else 26.)-w.lift_v*(13. if heaving>.1 else 8.))*minf(dt,.033)
	w.lift+=w.lift_v*minf(dt,.033)
	var shake:=.0035*strain*(1. if not soft else .3)
	for side in [-1,1]:
		var late:=.16 if side<0 else 0.
		# He reaches, stops a hand's breadth short of it, and then takes it. It is moving, and he knows what it weighs.
		var on:=smoothstep(0.+late,.40+late,u)
		var doubt:=.075*smoothstep(.15+late,.36+late,u)*(1.-smoothstep(.50+late,.64+late,u))
		var close:=smoothstep(.60+late,.80+late,u)
		var y:float=(1.20 if side>0 else .922)+w.lift
		var aim:=_rope_spot(y,.045*heaving)+Vector3(sin(t*71.+side),sin(t*83.),sin(t*67.+side*2.))*shake+Vector3(-doubt,doubt*.25,doubt*.3*side)
		if lost:
			# Pulled: the weaker hand goes first. Only held on: one hand, and then, a long moment later, the other.
			var free:float=({-1:.34,1:.48} if n>0. else {-1:.30,1:.78})[side]
			# It runs through a closed fist until he can't bear it. The hand flies open, and then it comes in close to him.
			var open:=smoothstep(free-.03,free+.05,l)
			var back:=smoothstep(free+.02,free+.60,l)
			if l<free:burnt=maxf(burnt,smoothstep(0.,free,l))
			if l>=free and not w.has("hurt%d"%side):
				w["hurt%d"%side]=true
				if not w.has("bow"):w["bow"]=t
				ring("wince%d"%(0 if side<0 else 1),cam.position+Vector3(0,-.15,0),-9. if not soft else -15.)
			var sting:=exp(-maxf(0.,l-free)*1.1)*smoothstep(0.,.1,l-free)
			sting=maxf(sting,.45*smoothstep(0.,.1,l-free)*(1.-smoothstep(2.6,4.,l)))
			# Then he only looks at them.
			var see:Vector3=cam.global_transform*Vector3(.098*side,-.135-.03*sting,-.315)+Vector3(sin(t*23.+side)+.5*sin(t*41.),sin(t*29.+side*2.),0)*(.0022+.0085*sting)*(.25 if soft else 1.)
			var down:=smoothstep(3.3+.2*late,4.1,l)
			if back<=0.:_grip_rope(side,aim,1.,1.-open)
			else:
				var palm:Vector3=-cam.global_basis.z*.80+cam.global_basis.y*.50-cam.global_basis.x*.30*side
				holds[side]={"aim":aim.lerp(see,back),"raise":1.-down,"grip":0.,"tips":Vector3(.90,-.12,-.42*side).lerp(palm,back),
					"top":Vector3(.42,.16,.90*side).lerp(-cam.global_basis.y*.85-cam.global_basis.z*.35+cam.global_basis.x*.25*side,back),
					"back":lerpf(.05,.02,back),"over":lerpf(.027,0.,back),"fingers":lerpf(.10,.24,back)+.16*sting*back+.018*sin(t*9.+side)+.045*sting*sin(t*57.+side*1.3)*(.25 if soft else 1.),"thumb":.16+.14*sting}
			if open<.5:pins.append(aim)
		else:
			_grip_rope(side,aim,on,close)
			if close>.6:pins.append(aim)
	if w.has("bow") and t-w.bow<.9:
		# His eyes go to them by themselves. After that the player has them back.
		var d:=1.-exp(-dt*5.)
		pitch=lerpf(pitch,-.42,d)
	if lost:
		if l>4.1 and not w.has("end"):w["end"]=t
		var given:=smoothstep(.0,.22,l)*(1.-smoothstep(.30 if n>0. else .74,(.30 if n>0. else .74)+.45,l))
		return Vector3(.15*given-.10*smoothstep(.4,.8,l)*(1.-smoothstep(1.6,2.6,l)),-.13*given,.03*given)
	if stage==TAUT and ((n>=3 and since_heave>1.15) or (n>0 and u>8.) or (n==0 and u>5.2)):_lose("pulled" if n>0 else "held")
	# Down and towards it, then back with everything he has, off one leg and then the other.
	return Vector3(-.19*heaving+.05*wind+.045*strain*(1.-heaving)+.02*n*(1.-heaving),-.055*wind+.02*heaving-.03*(1.-heaving),.045*heaving*(1. if w.heaves%2==0 else -1.)+.006*sin(t*11.)*strain*heaving)

# ---------------------------------------------------------------- what is at the other end

const CALLER:=Vector3(.25,6.8,3.4)           # far above and behind him somebody shouts. The echo is in the recording
func _tighten():
	to_stage(TAUT)
	running=false
	landed=false
	pace=0.
	paid=roundf(paid)
	ring("taut",LINE,-1. if not soft else -9.)
	ring("groan",WINCH+Vector3(0,1.2,0),-10.,.8)
	_hit(.55)
	# The user's own voice (tools/real_takes.py).
	for q in [[.95,"pull_line0"],[4.4,"pull_line1"]]:_later(q[0],func():
		if stage!=TAUT:return
		_shout(q[1])
		say("PULL THE LINE!",2.4))
	_later(8.6,func():
		if stage==TAUT and rope_work.is_empty():_lose("none"))

## The user's own voice. It carries all the way down, and as long as it does, everything else is under it: whatever sounds below too.
var shouted:=-99.
func _shout(n:String):
	shouted=t
	if game.sfx.sfx_vol<=0.:return
	var p:=AudioStreamPlayer3D.new()
	view.add_child(p)
	p.stream=snd(n)
	p.bus=sound_bus
	p.position=CALLER
	p.unit_size=16.
	p.max_db=6.
	p.attenuation_filter_cutoff_hz=20500.
	p.volume_db=(3. if not soft else -6.)+linear_to_db(game.sfx.sfx_vol)
	p.finished.connect(p.queue_free)
	p.play()
	for o in under_us:
		var tw:=create_tween()
		tw.tween_property(o,"volume_db",o.volume_db-14.,.12)
		tw.tween_interval(1.9)
		tw.tween_property(o,"volume_db",o.volume_db,.8)

## It goes whatever he does. Nothing here is a test, and nothing afterwards says it was.
func _lose(how:String):
	if stage!=TAUT:return
	response=how
	to_stage(LOST)
	if not rope_work.is_empty():rope_work.lost=t
	else:flinch_at=t
	line_until=t
	ring("taut",LINE,-6. if not soft else -12.,1.3)
	if not rope_work.is_empty():ring("burn",LINE+Vector3(0,-.8,0),-7. if not soft else -14.)
	_hit(.7)
	_later(1.5,func():
		ring("whip",LINE,-2. if not soft else -9.)
		ring("screech1",WINCH+Vector3(0,.8,0),-11. if not soft else -18.)
		_later(.35,func():_shout("pull_scream"))      # the man who shouted
		gone_at=t
		_cut_off()
		weight.hide()
		own_line.get_meta("node").hide()
		feed.hide())
	_later(6.4,_burst)

func _burst():
	to_stage(BLAST)
	_hit(1.6)
	flinch_at=t
	ring("blast",LINE+Vector3(0,-6.5,0),5. if not soft else -8.)
	_later(.45,func():ring("screech0",LINE+Vector3(-1.,-3.,1.),-8. if not soft else -16.))
	dust.emitting=true
	grit.emitting=true
	tin_at=t+.18
	for s in [[2.5,0,Vector3(3,-12,-9)],[3.9,1,Vector3(-5,-13,-14)],[5.1,2,Vector3(2,-10,-2)]]:
		_later(s[0],func():ring("scream%d"%s[1],cam.position+s[2],-1. if not soft else -9.,ear.randf_range(.93,1.03)))
	# In the middle of the last one, the dark takes hold of him (phone_home.gd).
	_later(6.7,func():
		to_stage(DONE)
		way_out.start())

func _hit(much:float):shock=maxf(shock,much*(1. if not soft else .25))

func _structure(dt:float):
	# Every time it takes some back it goes through his hands a little, so they are red before they are raw.
	if stage==TAUT and rope_work.get("heaves",0)>0:burnt=maxf(burnt,minf(.30,.10*rope_work.heaves))
	for side in arms:
		if not burns.has(side):burns[side]=Burn.lay_on(arms[side].arm,3.+side*2.)
		burns[side].set_shader_parameter("burn",burnt*(.45 if soft else 1.))
	strain=lerpf(strain,1. if stage==TAUT else 0.,1.-exp(-dt*(8. if stage==TAUT else 5.)))
	shock*=exp(-dt*(1.5 if stage==BLAST else 2.6))
	var hum:=strain*.0016*(1. if not soft else .3)
	# The platform rings: a slow sway and, on top of it, the plates.
	var s:=shock*Vector3(.020*sin(t*31.)+.013*sin(t*11.3),.016*sin(t*37.+1.)+.018*sin(t*8.7),.017*sin(t*29.+2.))+hum*Vector3(sin(t*97.),sin(t*113.),sin(t*89.))
	deck.position=s
	if not still_mode:
		var felt:=1.25 if not soft else .3
		cam.position+=s*felt
		cam.rotation+=Vector3(.011*sin(t*23.),.006*sin(t*17.+1.),.013*sin(t*13.))*shock*felt
	lamp_v+=(-lamp_tilt*31.-lamp_v*1.1)*minf(dt,.033)+Vector2(shock*sin(t*19.),shock*cos(t*16.))*dt*9.
	lamp_tilt+=lamp_v*minf(dt,.033)
	piece("WorkLamp").rotation=Vector3(lamp_tilt.x,0,lamp_tilt.y)*.05
	work_light.rotation=Vector3(-PI/2+.10+lamp_tilt.x*.35,0,lamp_tilt.y*.35)
	var b:=t-since if stage==BLAST else 0.
	# One slow brown-out, not a flicker.
	if stage==BLAST:work_light.light_energy=lamp_full*lerpf(1.,.30,smoothstep(0.,.5,b))*lerpf(1.,1.35,smoothstep(1.,2.4,b))
	if tin_at>0. and t>tin_at:
		var f:=t-tin_at
		var tin:=piece("Tin")
		tin.position=Vector3(1.70+.55*minf(f*2.2,1.),sunk(1.09+.5*f-4.905*f*f),-3.42+.1*f)
		tin.rotation=Vector3(f*4.,f*2.,-f*5.)
	if stage==LOST:
		# Nobody hears them go. Row after row, from the bottom up.
		var l:=t-since
		dark_below=maxf(dark_below,-112.+16.*floorf(maxf(0.,l-3.4)/.42)) if l>3.4 else -9999.
		dark_below=minf(dark_below,-18.)

## A pipe, or something asleep that is as wide as the shaft. It breathes from the first page on, each time a little less far down, and
## the moment he looks for it, it holds its breath. Nobody ever says a word about it.
const HUGE:={WRITE1:0.,BOLT2:.2,SOUND2:.4,WRITE2:.65,SOUND3:.9}
var looks:=0.
var answered_at:=-99.
func _answers(dt:float):
	looks=looks+dt if gaze>.55 else 0.
	if looks<1.5 or t-answered_at<16. or gone_at>0. or stage in [TAUT,LOST] or talking() or hushed() or told.has("stop") and stage==SOUND3:return
	if not HUGE.has(stage):return
	answered_at=t
	breaths_+=1
	var near:float=HUGE[stage]
	_sound_below("grumble%d"%(breaths_%4),Vector3(LINE.x,-lerpf(12.,6.,near),LINE.z-2.),Vector3(LINE.x,-lerpf(10.,3.5,near),LINE.z-1.),lerpf(2.,5.,near)-(9. if soft else 0.),lerpf(.88,1.,near))

func _huge(dt:float):
	_answers(dt)
	var may:bool=HUGE.has(stage) and gone_at<0. and not hushed() and not (stage==SOUND3 and told.has("stop"))
	if is_instance_valid(huge):
		huge_k=move_toward(huge_k,0. if gaze>.45 or not may else 1.,dt/.45)
		huge.volume_db=huge_db+linear_to_db(maxf(1e-5,huge_k*game.sfx.sfx_vol))
		if huge_k<=0.:
			huge.queue_free()
			huge=null
			huge_at=t+ear.randf_range(7.,12.)               # and it waits until he has given up
		return
	if not may:
		huge_at=maxf(huge_at,t+3.)
		return
	if t<huge_at or gaze>.2 or talking():return
	var near:float=HUGE[stage]
	huge=AudioStreamPlayer3D.new()
	view.add_child(huge)
	huge.stream=snd("huge%d"%(breaths_%3))
	huge.bus=sound_bus
	huge.position=Vector3(LINE.x+ear.randf_range(-1.5,1.5),-lerpf(17.,8.,near),LINE.z-3.)
	huge.unit_size=9.
	huge.max_db=0.
	huge.attenuation_filter_cutoff_hz=lerpf(900.,2000.,near)
	huge_db=lerpf(-8.,-1.,near)-(8. if soft else 0.)
	huge_k=1.
	huge.volume_db=huge_db+linear_to_db(maxf(1e-5,game.sfx.sfx_vol))
	huge.pitch_scale=ear.randf_range(.94,1.04)
	huge.finished.connect(huge.queue_free)
	huge.play()
	breaths_+=1
	huge_at=t+15.+lerpf(13.,2.,near)*ear.randf_range(.7,1.3)

## Something is in there. It is never any nearer than a sound, and the sounds say how deep: those from far down have
## the whole shaft in them, those from just under the platform have hardly any. Some of them move while they last.
func _below():
	if t<below_at or gone_at>0. or t-shouted<2.1:return
	var near:=1.
	if stage==SOUND3 and paid>70.:near=smoothstep(70.,STOP,paid)
	elif not stage in [TAUT,LOST]:return
	if stage==SOUND3 and told.has("stop"):return          # it listens too
	var tight:=smoothstep(0.,7.,t-since) if stage==TAUT else (1. if stage==LOST else 0.)
	below_at=t+(lerpf(4.2,1.6,near)*ear.randf_range(.75,1.3) if stage==SOUND3 else lerpf(1.15,.34,tight)*ear.randf_range(.8,1.25))
	# Nearest last: at first only what carries, then what it does with its hands, then its breath.
	var kinds:=["grumble","howl","metal","grumble","call"] if near<.35 else (["grumble","click","howl","grumble","click","shriek"] if stage==SOUND3 else ["grumble","frenzy","shriek","grumble","click","howl"])
	var what:String=kinds[ear.randi_range(0,kinds.size()-1)]
	if what==last_heard:what=kinds[(kinds.find(what)+1)%kinds.size()]
	last_heard=what
	var close:=what=="frenzy" or ear.randf()<(near*.75 if stage==SOUND3 else .85)
	var id:=what+str(ear.randi_range(0,2 if what=="frenzy" else 3)) if what in ["frenzy","grumble"] else "%s%d%s_%s"%[what,ear.randi_range(0,2 if what in ["howl","shriek"] else 3),"_" if what=="click" else "","near" if close else "far"]
	# Round the walls of the shaft, not in front of him: he can turn his head and place it.
	var a:=ear.randf_range(0.,TAU)
	var deep_:=lerpf(13.,5.,near)*(1. if close else 1.7) if stage==SOUND3 else lerpf(7.,3.2,tight)
	var at:=Vector3(LINE.x+cos(a)*5.5,-deep_,LINE.z-3.+sin(a)*5.5)
	var up:=at+Vector3(ear.randf_range(-2.,2.),(2.5 if what in ["metal","frenzy"] else .4)*near,ear.randf_range(-2.,2.))
	_sound_below(id,at,up,(-5. if close else -4.)+lerpf(-2.,2.5,tight)-(8. if soft else 0.),ear.randf_range(.90,1.06)*(1.+.10*tight))

func _sound_below(id:String,from:Vector3,to:Vector3,db:float,speed_:float):
	var p:=AudioStreamPlayer3D.new()
	view.add_child(p)
	p.stream=snd(id)
	p.bus=sound_bus
	p.position=from
	p.volume_db=db+linear_to_db(maxf(1e-5,game.sfx.sfx_vol))
	p.pitch_scale=speed_
	p.unit_size=9.
	p.max_db=0.
	p.attenuation_filter_cutoff_hz=lerpf(2200.,9000.,smoothstep(-16.,-3.,from.y))
	p.panning_strength=1.4
	p.play()
	create_tween().tween_property(p,"position",to,2.6)
	under_us.append(p)
	heard+=1
	p.finished.connect(func():
		under_us.erase(p)
		p.queue_free())

## The rope goes, and so does every sound that had anything to do with it, in the middle of whatever it was.
func _cut_off():
	for p in under_us:
		p.stop()
		p.queue_free()
	under_us.clear()

# ---------------------------------------------------------------- his eyes

## Is he looking down the shaft itself? Not the deck, not across, not at anything he has to read. Every trick on his eyes hangs on this.
func _into_shaft()->float:
	var ahead:=-cam.global_basis.z
	var steep:=smoothstep(.66,.90,-ahead.y)
	if steep<=0.:return 0.
	# From the rail, facing out, he sees what he'd see leaning over it.
	var eye_at:=cam.global_position
	var out:=Vector2(-sin(yaw),-cos(yaw))
	eye_at.x=maxf(eye_at.x,lerpf(eye_at.x,2.02,smoothstep(.60,.95,stand.x)*smoothstep(.45,.75,out.x)))
	eye_at.z=minf(eye_at.z,lerpf(eye_at.z,-4.82,smoothstep(-3.5,-3.95,stand.z)*smoothstep(.45,.75,-out.y)))
	var lands:=eye_at+ahead*(eye_at.y/-ahead.y)     # where that look meets the deck
	var past:=maxf(smoothstep(1.72,2.0,lands.x),smoothstep(-4.50,-4.78,lands.z))
	for thing in [counter.global_position,dial.global_position,PAGE]:
		var to:Vector3=thing-cam.global_position
		if to.length()<1.8:past*=1.-smoothstep(.90,.965,to.normalized().dot(ahead))
	return steep*past

func _eyes(dt:float):
	gaze=_into_shaft()
	# He leans out over the rail to see. The body follows the head, late.
	over_rail=move_toward(over_rail,gaze if job.is_empty() else 0.,dt*(.75 if gaze>over_rail else 1.3))
	var want:=0. if still_mode else (gaze if job.is_empty() and rope_work.is_empty() else 0.)
	if talking() or (gone>0. and t-gone<11.):want*=.3              # he has something to look at, and it has a size
	pull=move_toward(pull,want,dt*(.30 if want>pull else 2.4))
	var p:=smoothstep(0.,1.,pull)
	lens.material.set_shader_parameter("abyss",0. if soft else minf(2.2,p*(.8+1.1*drawn)))
	lens.material.set_shader_parameter("edge",lerpf(.60,.16,maxf(p,smoothstep(.2,.8,gaze))))
	# Vertigo: the longer he looks, the wider it gets. The walls beside him run outwards and past, and the middle falls away.
	var wide:=63.
	if not soft:wide+=(8.*p+37.*smoothstep(0.,1.15,tunnel))*p+5.*smoothstep(0.,.4,shock)
	# The man is close while they talk. When the light goes, so does that: the hole comes back to its own size around his lamp.
	if talking() and gone<0.:wide=lerpf(63.,54. if soft else 46.,smoothstep(.2,.7,gaze))
	elif gone>0. and t-gone<14. and not soft and not still_mode:wide=lerpf(46.,maxf(wide,84.),smoothstep(4.5,12.,t-gone)) if gaze>.3 else 63.
	# Slow in both directions while he looks. Only looking away is quick.
	cam.fov=lerpf(cam.fov,wide,1.-exp(-dt*(.8 if wide>cam.fov else (1. if talking() else 4.))))

## The longer he looks, the further away it all is. Nothing goes dark; it only keeps going. When he looks away, the hole answers.
func _closing(dt:float):
	if talking():pass
	elif gaze>.4 and not soft and not still_mode and job.is_empty() and rope_work.is_empty():tunnel+=dt*gaze*.055
	elif soft and gaze>.4:tunnel=minf(.45,tunnel+dt*gaze*.05)      # gentle: nothing moves, but it still answers once
	elif gaze<.4 or not job.is_empty():
		if tunnel>.22:_answer(tunnel)
		tunnel=move_toward(tunnel*exp(-dt*2.4),0.,dt*.05)
	drawn=0. if soft or still_mode else 2.2*(1.-exp(-tunnel*.55))

func _answer(much:float):
	if answering>0 or told.has("hush"):return
	var order:=[0,1,2,3,4]
	for i in range(4,0,-1):                          # shuffled with his own ear, so tests repeat
		var j:=ear.randi_range(0,i)
		var keep:int=order[i]
		order[i]=order[j]
		order[j]=keep
	if soft:order=[0]
	else:order=order.slice(0,clampi(2+int(much*1.6),2,5))
	answering=order.size()
	var at:=.55
	for i in order.size():
		var near:=float(i)/maxf(1.,order.size()-1.)
		_later(at,_echo.bind(order[i],near,much))
		at+=ear.randf_range(1.9,3.2)

## Each one from a little higher up than the last.
func _echo(which:int,near:float,much:float):
	answering-=1
	if stage>=SOUND3:return             # from here on, something else answers
	answered+=1
	var at:=LINE+Vector3(ear.randf_range(-3.,4.),lerpf(-11.,-3.5,near),ear.randf_range(-5.,3.))
	ring("deep%d"%which,at,-17. if soft else lerpf(-9.,-3.,clampf(much*.5+near*.4,0.,1.)),ear.randf_range(.86,1.04))

func _frame(dt:float):
	if exiting>=0:return
	if t<controls_at:
		way_in.frame(dt)
		air(dt)
		_rig(dt)
		_meeting(dt)
		level("motor",1. if pace<-.5 else 0.,dt)
		level("air",smoothstep(way_in.CUT,way_in.BACK,t),dt,2.)
		return
	if way_out.u>way_out.BLACK-.1:
		_moves()
		holds.clear()
		for n in loops:level(n,0.,dt,3.)
		way_out.frame(dt)
		hand(dt)
		return
	if way_out.u>=0.:way_out.frame(dt)
	_expose(1.12,dt)
	_moves()
	holds.clear()
	pins.clear()
	if not rope_work.is_empty():
		over_rail=move_toward(over_rail,0.,dt*2.)
		at_winch=0.
		_at_rope(dt)
	elif job.is_empty():
		cam.position=stand
		lean=.36*smoothstep(.72,1.1,pitch)-.47*smoothstep(.72,1.1,-pitch)
		speed=0. if running else 1.7
		if forced>0.:
			forced-=dt
			_turn_to(LINE+Vector3(.55,-12.,-.4),1.-exp(-dt*(2.2 if soft else 5.5)))
		elif meet==0 or (gone>0. and t-gone<3.):_turn_to(man_root.global_position+Vector3(0,1.,0),1.-exp(-dt*(1.2 if soft else 2.6)))
		walk(dt)
		# Working the brake keeps him at the winch, free to look.
		at_winch=move_toward(at_winch,1. if running else 0.,dt*2.2)
		if running:cam.position=cam.position.lerp(Vector3(AT_WINCH.x,cam.position.y,AT_WINCH.z),1.-exp(-dt*5.))
		stand=Vector3(cam.position.x,eye,cam.position.z)
		_balance(dt)
	else:
		at_winch=0.
		over_rail=move_toward(over_rail,0.,dt*2.)
		work(dt)
		stand=Vector3(clampf(cam.position.x,bounds.position.x,bounds.end.x),eye,clampf(cam.position.z,bounds.position.y,bounds.end.y))
	if at_winch>0.:
		var knob:Vector3=piece("Brake").transform*Vector3(0,.355,0)
		holds[1]={"aim":knob,"raise":smoothstep(0.,1.,at_winch),"with":piece("Brake"),"grip":smoothstep(.7,1.,at_winch),"hold":["wrap",.0175],"x":-piece("Brake").transform.basis.y}
	if job.is_empty() and over_rail>.15 and stand.x>.75:
		# A hand on the rail, because anyone would. It holds one place until he has gone too far from it, and then takes the next.
		var want:=clampf(stand.z-.36,-4.4,2.6)
		var far_:=absf(want-rail_at)>.30
		rail_grip=move_toward(rail_grip,0. if far_ else 1.,dt*4.)
		if far_ and (rail_grip<=0. or over_rail<.2):rail_at=want
		holds[-1]={"aim":deck.transform*Vector3(1.8,1.105,rail_at),"id":rail_at,"with":deck,"raise":smoothstep(.15,.7,over_rail)*lerpf(.86,1.,smoothstep(0.,1.,rail_grip)),"grip":smoothstep(.5,.8,over_rail)*rail_grip,"hold":["wrap",.021],"x":Vector3.FORWARD,"either":true}
	else:rail_grip=0.
	var f:=t-flinch_at
	if f<2. and rope_work.is_empty() and job.is_empty():
		# An arm up in front of his face, before he has thought about it.
		var up:=smoothstep(0.,.14,f)*(1.-smoothstep(.75,1.5,f))
		var c:=cam.global_transform
		holds[-1]={"aim":c*Vector3(-.02,.055,-.25),"raise":up,"grip":0.,"tips":c.basis*Vector3(.72,.62,-.15),"top":c.basis*Vector3(-.35,.15,.9),"back":.0,"over":.0,"fingers":.24,"thumb":.2}
	_line(dt)
	_structure(dt)
	if not rope_work.is_empty():torch.light_energy=lerpf(.5,.03,brace)
	torch.light_specular=0.
	_rig(dt)
	_below()
	_huge(dt)
	if stage==LOOK:
		if gaze>.75:saw_at+=dt
		if saw_at>5. and meet<0:          # the depth first, alone. Then somebody in it
			meet=0
			meet_at=t+.2
	_eyes(dt)
	_closing(dt)
	air(dt)
	hand(dt)
	_listen(dt)
	play(dt)

## Leaning out, and a body's weight that arrives after the head. The view itself always obeys at once.
func _balance(dt:float):
	var push:=Vector2(-sway.y,sway.x)*(0. if still_mode else 1.)
	var left:=minf(dt,.1)
	while left>0.:
		var h:=minf(left,1./120.)
		left-=h
		sway_speed+=((push*.35-sway_out)*26.-sway_speed*5.2)*h
		sway_out+=sway_speed*h
	var out:=smoothstep(0.,1.,over_rail)
	# His hips are against the rail: his chest points out over it, whatever his head does.
	if out>.2:trunk+=clampf(angle_difference(trunk,-PI*.5 if stand.x>.75 else 0.),-dt*out,dt*out)
	var drift:=.010*out*(0. if still_mode else 1.)
	# Out over the rail, hips against it: past the edge there is nothing but the drop.
	cam.position+=(Vector3(2.02-stand.x,0,0) if stand.x>.75 else Vector3(0,0,-4.82-stand.z))*out+Vector3(0,(-.20+.10*sin(out*PI))*out,0)
	torch.light_energy=lerpf(.5,1.3,out)
	cam.position+=cam.global_basis.x*(sway_out.x*.30+drift*sin(t*.83))+cam.global_basis.y*sway_out.y*.2
	cam.rotation.z+=sway_out.x*.10+drift*.8*sin(t*.61+1.)

func hushed()->bool:return stage==LOST and t-since>3.

func _listen(dt:float):
	var quiet:=hushed() or (stage==SOUND3 and told.has("stop"))
	var far:=smoothstep(200.,388.,paid) if stage==SOUND3 else 0.
	level("air",0. if quiet else (1.-.75*far)*(1.+.9*smoothstep(0.,1.,pull))*.8,dt,9. if quiet else 1.5)
	level("line",clampf(pace/7.,0.,1.)*(1.-.4*far) if running and not landed else 0.,dt,18. if quiet else 6.)
	loops["line"].pitch_scale=.75+.028*absf(pace)
	# One descent, one sound. These loops run from the first second to the last and are only ever bent, never started.
	var speed_now:=clampf(pace/15.,0.,1.) if running and not landed else 0.
	fall=lerpf(fall,speed_now,1.-exp(-dt*(1.1 if speed_now>fall else 2.6)))
	var sinking:=smoothstep(0.,1.,paid/maxf(1.,floor_at)) if sounding() else 0.
	var hush:=0. if quiet else 1.
	var calm:=.5 if soft else 1.
	level("dive",sqrt(fall)*(1.-.35*far)*calm*hush,dt,14. if quiet else 4.)
	loops["dive"].pitch_scale=lerpf(1.25,.52,sinking)*lerpf(.70,1.,smoothstep(0.,.5,fall))      # sinks with the line; sags under the brake
	level("gale",fall*(.5+.5*gaze)*calm*hush,dt,14. if quiet else 3.)
	loops["gale"].pitch_scale=lerpf(.7,1.25,fall)
	var looking:=0. if soft or still_mode else smoothstep(.04,1.2,tunnel)*1.25
	# Looking down has a sound of its own. It is there at once, and it does not stop growing while he looks.
	level("maw",gaze*(.30+1.05*smoothstep(0.,1.1,tunnel))*(.45 if soft else 1.)*(.35 if still_mode else 1.)*(.75 if talking() else 1.)*hush,dt,14. if quiet else 1.8)
	loops["maw"].pitch_scale=lerpf(.82,1.30,smoothstep(0.,1.8,tunnel))
	level("risset",maxf(fall*.9,looking)*hush if falling_tone and not soft else 0.,dt,14. if quiet else 1.6)
	loops["risset"].pitch_scale=lerpf(.82,1.12,fall)
	level("motor",1. if rising else 0.,dt)
	level("strain",(strain if stage==TAUT else 0.)*calm,dt)
	level("res://audio/foley/rope_strain.wav",(strain*(.55 if rope_work.is_empty() else 1.) if stage==TAUT else 0.)*calm,dt)
	loops["strain"].pitch_scale=.85+.10*rope_work.get("heaves",0)+.05*sin(t*.9)
	level("rip",calm if stage==LOST and gone_at<0. else 0.,dt,18.)
	loops["rip"].pitch_scale=lerpf(.6,1.35,smoothstep(0.,1.4,t-since))
	loops["motor"].pitch_scale=.85+.006*absf(pace)
	level("works",0. if quiet or stage>=TAUT else .55+.45*smoothstep(0.,1.2,tunnel),dt,9. if quiet else .8)
	# Somewhere in there, other machines are still running. Each sound comes from a landing that really is there.
	if t>machine_at and t>controls_at+6.:
		machine_at=t+ear.randf_range(8.,17.)
		if not quiet and answering==0:
			var depths:=MARKS.keys()
			var depth:int=depths[ear.randi_range(0,7)]
			var from:=(at_wall(MARKS[depth],-depth).origin-cam.position).normalized()*9.
			ring("mech%d"%ear.randi_range(0,3),cam.position+from,lerpf(-12.,-21.,depth/200.),ear.randf_range(.88,1.06))
	if ear.randf()<dt*.13 and not quiet:ring("drip",cam.position+Vector3(ear.randf_range(-6.,9.),ear.randf_range(-8.,-2.),ear.randf_range(-9.,1.)),-15.,ear.randf_range(.8,1.3))

## The same marks as in the other rooms. Nothing else about the encounter is changed.
func goal()->Dictionary:
	if not job.is_empty() or not rope_work.is_empty() or running or rising:return {}
	match stage:
		LOOK:return {"at":Vector3(LINE.x,-.9,LINE.z),"light":.2,"off":Vector3(0,LINE.y+2.1,0)} if meet<0 else {}      # over the rail and down, not up at the sheave
		BOLT,BOLT2:return {"at":TIN,"light":.2} if bolt_at<0. else {}
		SOUND1,SOUND2,SOUND3:return {"at":WINCH+Vector3(0,.9,0),"light":.2} if not told.has("stop") else {}
		WRITE1,WRITE2:return {"at":PAGE if written<page.length else WINCH+Vector3(0,.9,0),"light":.2}
	return {}

func _loose_things():
	flat_floor=false
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	# The deck, and nothing beyond it: what goes under the rail goes all the way down.
	loose.wall(Vector3(bounds.get_center().x,-.1,bounds.get_center().y),Vector3(bounds.size.x+.7,.2,bounds.size.y+.6))
	loose.wall(Vector3(WINCH.x,.45,WINCH.z),Vector3(.6,.9,.6))
	loose.wall(Vector3(bounds.position.x-.45,1.2,bounds.get_center().y),Vector3(.3,2.4,bounds.size.y+.6))
	loose.put("can",Vector3(1.25,.08,.4),.3)
	loose.put("can",Vector3(-1.2,.08,-1.),.9,"47543e")
	loose.put("bucket",Vector3(-1.15,.14,1.7))
	loose.put("paper",Vector3(.9,.05,1.3))
