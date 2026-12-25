extends "res://scripts/rooms/room.gd"
## F001: the Maker's workshop. Everything shared with other rooms is in rooms/room.gd.
## Only the game viewport is copied to the monitor.
var chores := preload("res://scripts/workshop_tasks.gd").new()

var lamps: Array[OmniLight3D] = []
var bo: Node3D
var back := false
var drone := AudioStreamPlayer.new()
var crickets := AudioStreamPlayer3D.new()


var screen_mat := ShaderMaterial.new()
var watcher := Node3D.new()
var peek := -1.0
var peek_z := -5.8
var return_peek := false
var exit_pose: Transform3D
var completed := false

var caught := false
var warning := -1.0
const Workshop = preload("res://scripts/workshop.gd")

const INTRO_END := 6.82
const JUNE := Color("f3cf9b")  # warmer than Dad's, so it's clear who is talking
const DAD := Color("e4e6e1")
var chair: Node3D
var cup: Node3D
var sip := -1.0
var cue := 0
var match_frame := TextureRect.new()
var water_time := -1.0
var near_since := -1.0
var turned := false
var door_time := -1.0

func _intro() -> void:
	_zoom(smoothstep(.5,3.54,t))
	torch.hide()
	var stand := smoothstep(4.62,5.7,t)
	var turn := smoothstep(5.42,INTRO_END,t)
	cam.position += Vector3(.116*sin(stand*PI),.22*stand,-.96*stand)
	cam.rotation.x -= .145*sin(stand*PI)+.045*sin(turn*PI)
	cam.rotation.z += .031*sin(turn*TAU)
	yaw = PI*(1-turn)+.052*sin(stand*PI)
	cam.rotation.y = yaw
	chair.position = Vector3(-1.43*stand,0,-.1-.54*stand)
	chair.rotation.y = -.63*stand
	if cue == 0 and t>4.7:
		cue = 1
		_foley("stand",chair.position+Vector3.UP*.54,-9)
	caption.text = ""
	if t>3.34 and t<5.71:
		caption.text = "One more build. Just a glass of water first."

func _drink(dt: float) -> void:
	sip += dt
	var lift := smoothstep(0,.69,sip)*(1-smoothstep(1.12,1.63,sip))
	cup.position = Vector3(-.24+.24*lift,-.239+.107*lift-.138*smoothstep(1.23,1.63,sip),-.55+.41*lift)
	cup.rotation.x = -.05+.85*lift
	if cue == 1 and sip>.66:
		cue = 2
		_close_sound("swallow",-11)
	if sip>=1.63:
		sip = -1
		cup.position.y = -.41


func _desk(frame: Texture2D) -> void:
	_model("metal_office_desk",view,Vector3(0,0,.92)).rotation.y = PI
	await breathe()
	_model("workstation",view)
	await breathe()
	var panel := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.28,.72)
	panel.mesh = quad
	panel.rotation.y = PI
	panel.position = Vector3(0,1.24,1.10)
	view.add_child(panel)
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded;
uniform sampler2D board : source_color,filter_linear;
uniform float pull;
uniform float wound;
uniform float fault;
void fragment(){
	float tick=floor(TIME*16.);
	float band=fract(sin(floor(UV.y*31.)+tick)*4375.19);
	vec2 uv=UV;
	uv.x+=fault*(band-.5)*.29*step(.61,band);
	vec3 col=texture(board,uv).rgb;
	col.r=texture(board,uv+vec2(.016*fault,0.)).r;
	col.b=texture(board,uv-vec2(.008*fault,0.)).b;
	col*=1.-fault*.55*step(.87,band);
	float x=UV.x*153.;
	float veins=fract(sin(floor(x)*33.2)*491.);
	float fall=wound*(.32+.68*veins)-length(vec2((UV.x-.07)*6.,max(0.,UV.y-.11)));
	float stain=smoothstep(.0,.035,fall-abs(fract(x)-.5)*.23);
	col=mix(col,vec3(.17,.005,.011)+.09*veins,stain*.88);
	vec2 tooth=UV-vec2(.071+.086*wound,.162+1.61*wound*wound);
	float chip=length(tooth*vec2(112.,61.));
	col=mix(col,vec3(.86,.76,.57),(1.-smoothstep(.75,1.,chip))*smoothstep(.02,.09,wound));
	ALBEDO=col*(1.-pull*(.22+.065*sin(UV.y*1260.)));
}"""
	screen_mat.shader = sh
	screen_mat.set_shader_parameter("board",frame)
	panel.material_override = screen_mat
	_lamp(Vector3(.03,1.21,.56),"a8ceff",2.3,.68)

func _room_tone() -> void:
	var wav := preload("res://audio/night/fridge.wav").duplicate() as AudioStreamWAV
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = int(wav.get_length()*wav.mix_rate)
	add_child(drone)
	drone.bus = sound_bus
	drone.stream = wav
	drone.volume_db = linear_to_db(game.sfx.sfx_vol)-14
	drone.play()
	view.add_child(crickets)
	crickets.position = Vector3(3.98,2.1,-10.96)
	crickets.bus = sound_bus
	crickets.unit_size = 5
	var field := preload("res://audio/night/crickets.mp3").duplicate() as AudioStreamMP3
	field.loop = true
	crickets.stream = field
	crickets.volume_db = linear_to_db(game.sfx.sfx_vol)-9
	crickets.play()


func _near_water() -> bool:
	return cam.position.z <= -19.15 and absf(cam.position.x)<1.12


func _near_desk() -> bool:
	return cam.position.z > -1.55 and absf(cam.position.x)<1.17


var crates: Array[Vector2] = []
var light_clock := 0.0
var next_cut := 2.8
var blackout := -1.0
var risk := 0
var acoustics := preload("res://scripts/workshop_audio.gd").new()
var knock_wait := 5.3
var knock_side := -1.0

func _hall() -> void:
	var building := _model("long_structure",view)
	await breathe()
	var tile := {}
	for pair in [["paving","hall_diff","hall_nor_gl"],["brick","worn_brick_wall_Diffuse","worn_brick_wall_nor_gl"],["wood","wooden_planks_Diffuse","wooden_planks_nor_gl"]]:
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://scripts/hall_surface.gdshader")
		mat.set_shader_parameter("albedo_tex",load("res://assets/"+pair[1]+".jpg"))
		mat.set_shader_parameter("normal_tex",load("res://assets/"+pair[2]+".jpg"))
		mat.set_shader_parameter("flooring",pair[0]=="paving")
		tile[pair[0]] = mat
	for mesh in building.find_children("*","MeshInstance3D",true,false):
		var original: Material = mesh.get_active_material(0)
		if original and original.resource_name in tile:
			mesh.material_override = tile[original.resource_name]
	var rng := RandomNumberGenerator.new()
	rng.seed = 1619
	for group in [Vector3(-2.72,2,-5.28),Vector3(-1.62,1,-5.42),Vector3(2.87,1,-3.48),Vector3(1.82,2,-15.49),Vector3(2.98,1,-15.57),Vector3(-3.43,3,-13.72),Vector3(2.46,2,-19.33),Vector3(-2.23,2,-21.7),Vector3(-3.33,1,-21.7)]:
		crates.append(Vector2(group.x,group.z))
		for j in int(group.y):
			var chest := _model("wooden_crate_01",view,Vector3(group.x,.64*j,group.z))
			chest.rotation.y = rng.randf_range(-.21,.21)
		await breathe()
	await breathe()
	Workshop.dress(_model("workshop",view))
	await breathe()
	Workshop.motes(view)
	bo = Workshop.memory(view)
	await breathe()
	cup = _model("water",view,Vector3(-.08,.883,-20.67))
	cup.scale = Vector3.ONE*1.18
	chair = _model("chair",view)
	chair.set_meta("moves",true)
	await breathe()
	_side_light(-1,-3.92)
	await breathe()
	var moon := SpotLight3D.new()
	view.add_child(moon)
	moon.position = Vector3(4.016,3.17,-11.59)
	moon.look_at(Vector3(-1.93,.09,-11.9))
	moon.spot_range = 11
	moon.spot_angle = 32
	moon.light_color = Color("b5d6ff")
	moon.light_energy = 10.4
	moon.light_volumetric_fog_energy = 3.6
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		moon.light_projector = Workshop.mullions()
	moon.light_size = .04
	moon.shadow_enabled = true
	moon.shadow_bias = .036
	moon.shadow_normal_bias = .42
	moon.shadow_caster_mask = 1
	slits.append(moon)
	_side_light(-1,-20.54)
	var tea := _lamp(Vector3(-.08,1.91,-20.86),"ffd99e",2.4,.47)
	tea.shadow_enabled = true
	tea.light_size = .08
	var task := _lamp(Vector3(-.755,1.312,.98),"ffbd76",2.38,1.38)
	task.shadow_enabled = true
	task.light_size = .045
	for pos in [Vector3(1.89,2.13,-5.48),Vector3(-1.93,2.13,-15.68)]:
		var light := _lamp(pos,"ffad63",4.1,.74)
		light.shadow_enabled = true
		light.light_size = .04
		light.light_volumetric_fog_energy = 1.7
		practicals.append(light)
	for i in 4:
		lamps.append(_lamp(Vector3((-1 if i%2 else 1)*2.9,2.94,-3.8-5.44*i),"849ab2",5.65,.114))
	await breathe()
	view.add_child(watcher)
	Workshop.dress(_model("shroud",watcher))
	watcher.hide()
	await breathe()
	_setup_listener()
	await breathe()
	_give_torch()

func _knock(side: float) -> void:
	var p := cam.position+cam.global_basis.x*3.25*side-cam.global_basis.z*.7
	_foley("timber",p,-6)

# The listener can cross only while the filament is dark. Moving gives it
# the player's last footfall. Bracing the lamp produces a stable, narrow beam.
# A listening interval is measured in footfall noise, not a fixed world trigger.
var threshold := 0.0
var foot_noise := 0.0
var answer_delay := -1.0
var echo_position := Vector3.ZERO
var heard_distance := 0.0
var attack_side := 1.0
var launch := Vector3.ZERO
var retreat := Vector3.ZERO
var scraps: Array[Node3D] = []
var drape_open := 0.0
var practicals: Array[Light3D] = []
var slits: Array[Light3D] = []
var skeleton: Skeleton3D
var bones := {}
var hide_after := 1.0
var door_side := 1.0
var next_peek := 0.0
const RINGS := [preload("res://audio/night/clink1_0.wav"),preload("res://audio/night/clink2.wav")]
const METAL := [preload("res://audio/night/thud2.wav"),preload("res://audio/night/thud3.wav")]
var approach: AudioStreamPlayer3D

func _rush() -> void:
	approach = AudioStreamPlayer3D.new()
	view.add_child(approach)
	approach.stream = preload("res://audio/pip_rattle.wav")
	approach.position = cam.position+launch
	approach.bus = sound_bus
	approach.unit_size = .58
	approach.volume_db = linear_to_db(game.sfx.sfx_vol) - (13 if game.menus.flashes_ok else 21)
	approach.pitch_scale = .69
	approach.play()

func _setup_listener() -> void:
	next_cut = ear.randf_range(3.5,7.4)
	knock_wait = ear.randf_range(4.0,10.8)
	knock_side = -1 if ear.randf()<.5 else 1
	next_peek = INTRO_END+ear.randf_range(.8,3.05)
	skeleton = watcher.find_children("*","Skeleton3D",true,false)[0]
	shadow_only(watcher)
	for i in skeleton.get_bone_count():
		bones[skeleton.get_bone_name(i)] = i
	for side in [-1,1]:
		var fold := _model("blackout_cloth",view,Vector3(side*.01,2.312,-15.928))
		Workshop.dress(fold)
		fold.scale.x = side
		fold.set_meta("loose",true)               # cloth: he goes through it, it gives way
		scraps.append(fold)

func _fabric(dt: float) -> void:
	var gap := absf(cam.position.z+15.93)
	var target := 1.0-smoothstep(1.36,3.43,gap)
	if back:
		target = maxf(target,.27)
	var old := drape_open
	drape_open = lerpf(old,target,1.0-exp(-dt*7))
	if old<.24 and drape_open>=.24 and target>.34:
		_at(RINGS[0],Vector3(.24,2.2,-15.95),-17,.8)
		_at(preload("res://audio/ambience/kit_slide_02.wav"),Vector3(.1,1.64,-15.92),-21,.73)
	if old<.72 and drape_open>=.72:
		_at(RINGS[1],Vector3(-.61,2.24,-15.95),-19,ear.randf_range(.75,1.08))
	for i in 2:
		var s := -1.0 if i==0 else 1.0
		var fold := scraps[i]
		fold.position.x = s*(.009+.627*drape_open)
		fold.scale.x = s*(1.0-.74*drape_open)
		fold.rotation.x = .012*sin(1.18*t+s)+.105*(target-drape_open)
		fold.rotation.z = s*(.005*cos(t*1.86)+.056*(target-drape_open))

func _try_peek() -> void:
	if peripheral:return
	if mild or steadied or peek>=0 or t<INTRO_END or (back and return_peek) or (not back and t<next_peek):
		return
	var z := cam.position.z
	if back:
		if z > -17.2 or cos(yaw)>-.47:
			return
		peek_z = -16.2
		return_peek = true
	else:
		if z < -14.55 or cos(yaw)<.45 or z < -4.68 and z > -6.36:
			return
		peek_z = -6 if z > -5 else -16.2
		# Sometimes the only answer is a creak on the other side of the door.
		if ear.randf()<(.1 if deep else .32):
			_foley("catch",Vector3(-1.1,.87,peek_z),-16)
			peek = 2
			return
	door_side = 1 if ear.randf()<.5 else -1
	hide_after = ear.randf_range(.45,.95)
	peek = 0
	blackout = 0

func _pose(point: Vector3, lean: float) -> void:
	watcher.position = point
	watcher.rotation = Vector3(.11,atan2(cam.position.x-point.x,cam.position.z-point.z),lean)
	watcher.show()

func _bend(joint: String, angles: Vector3) -> void:
	var id: int = bones[joint]
	var rest := skeleton.get_bone_rest(id).basis.get_rotation_quaternion()
	skeleton.set_bone_pose_rotation(id,rest*Quaternion.from_euler(angles))

func _tilt(angle: float) -> void:
	var reach := smoothstep(.13,.51,scare)
	var wind := smoothstep(0,.19,scare)*(1.0-reach)
	var phase := (scare if scare>=0 else peek)*10.4
	var breath := sin(t*3.11)
	_bend("Spine",Vector3(.054*breath+.238*reach-.19*wind,.1*sin(phase*.47),-angle*.24))
	_bend("Neck",Vector3(-.095*breath-.29*reach,.126*cos(phase*.6),angle))
	for side in [-1,1]:
		var suffix := "L" if side<0 else "R"
		var swing: float = side*sin(phase)
		var push := reach*(1.0 if side==attack_side else .51)
		_bend("Arm"+suffix,Vector3(.19*wind-.18*swing-1.22*push,0,side*(.08+.15*push)))
		_bend("Elbow"+suffix,Vector3(-.14-.21*wind-.32*push,.09*breath,0))
		_bend("Knee"+suffix,Vector3(swing*(.34 if scare>=0 else .048),0,.04*side))

func _listen(dt: float, moved: float) -> void:
	if answer_delay>=0:
		answer_delay -= dt
		if answer_delay<0:
			_at(SOLES[(last_sole+2)%SOLES.size()],echo_position,-11,.76)
	if warning < 0:
		foot_noise += moved*(.54 if steadied else 1.0+.9*tempo.hurry)
		if foot_noise < threshold:
			return
		warning = 0
		answer_delay = -1
		heard_distance = 0
		attack_side = -1.0 if ear.randf()<.5 else 1.0
		_at(METAL[0],cam.position+Vector3(attack_side,.14,-1.48),-16,.77)
		peek = 2
		watcher.hide()
		for light in practicals:
			light.light_energy = .033
		for light in slits:
			light.light_energy *= .105
	warning += dt
	drone.volume_db = linear_to_db(game.sfx.sfx_vol)-14-39*smoothstep(0,.42,warning)+35*smoothstep(2.4,3.53,warning)
	crickets.volume_db = drone.volume_db+5
	if warning<2.4:
		caption.text = ""
		caption.text = "The crickets…" if game.sfx.sfx_vol<.1 else ""
		if warning>.69:
			heard_distance += moved
		if heard_distance>.31 and not caught and not mild:
			caught = true
			scare = 0
			blackout = -1
			var forward := -cam.basis.z
			forward.y = 0
			forward = forward.normalized()
			var flank := cam.basis.x*attack_side
			launch = forward*1.72+flank*.68
			retreat = forward*ear.randf_range(.89,1.04)+flank*ear.randf_range(.095,.24)
			if peripheral:
				launch=forward*ear.randf_range(1.19,1.52)+flank*.42
				if absf(cam.position.x+launch.x)>3.75:launch-=flank*.84
				_at(RINGS[0],cam.position+launch,-21,.73)
			else:_rush()
			caption.text = ""
			
	elif warning < 4.68:
		caption.text = "That wasn’t my footstep." if caught else "I heard it stop when I did."
	else:
		caption.text = ""

func _breach(dt: float) -> void:
	scare += dt
	if peripheral:
		_reveal()
		return
	var reduced: bool = not game.menus.flashes_ok
	var u := smoothstep(.14,.65,scare)
	var offset := launch.lerp(retreat,u*u*(.6 if reduced else 1.0))
	var point := cam.position+offset
	if is_instance_valid(approach):
		approach.position = point
		approach.pitch_scale = .69+.21*u
		approach.volume_db = linear_to_db(game.sfx.sfx_vol)-(21 if reduced else 13)-42*smoothstep(.61,1.1,scare)
	point.y = cam.position.y-1.85-.116*u
	if scare>.13 and scare<.708:
		if not watcher.visible:
			var hit:=preload("res://scripts/rooms/shock.gd").new(self)
			hit.player("soft" if reduced else hit.variant("grab"),-15. if reduced else -2.)
			_at(METAL[1],cam.position+offset,-20 if reduced else -12,.68)
			_at(SOLES[4],cam.position+offset-Vector3.UP,-21 if reduced else -12,.71)
		_pose(point,attack_side*(.225-.315*u))
		_tilt(-attack_side*(.47-.25*u))
	else:
		watcher.hide()
	var power := smoothstep(.12,.28,scare)*(1-smoothstep(.535,.7,scare))
	torch.light_energy = .028+power*(.16 if reduced else .26)
	glimpse.light_energy = power*.009
	shade.light_energy = 0
	veil.modulate.a = smoothstep(.54,.69,scare)*(1-smoothstep(.82,1.28,scare))
	if scare > 1.28:
		if is_instance_valid(approach):
			approach.queue_free()
		scare = -1
		glimpse.light_energy = 0
		_tilt(0)
		next_cut = light_clock+ear.randf_range(4,7)

var peripheral:=false
var sightings:=0
var glimpse_time:=-1.
var retreat_at:=0.
var next_disturbance:=0.
var gate_sign:=1.

func _reveal():
	var low:bool=not game.menus.flashes_ok
	var u:=scare/(1.38 if low else 1.)
	var light:=smoothstep(.12,.26,u)*(1.-smoothstep(.39,.55,u))
	veil.modulate.a=(.38 if low else .87)*(smoothstep(.0,.12,u)*(1.-smoothstep(.12,.27,u))+smoothstep(.39,.53,u)*(1.-smoothstep(.55,.94,u)))
	torch.light_energy=2.4*(1.-smoothstep(0,.13,u)+smoothstep(.52,.94,u))
	glimpse.light_energy=light*(.012 if low else .026)
	if u>.1 and u<.53:
		if not watcher.visible:
			# Not at full: it only passes.
			var hit:=preload("res://scripts/rooms/shock.gd").new(self)
			hit.player("soft" if low else hit.variant("grab"),-15. if low else -2.)
		var p:=cam.position+launch
		p.y=cam.position.y-1.9
		_pose(p,-attack_side*.14)
		_tilt(attack_side*lerpf(.36,-.24,smoothstep(.25,.4,u)))
	else:watcher.hide()
	if u>=.95:
		scare=-1.
		veil.modulate.a=0.
		glimpse.light_energy=0.
		_tilt(0)

## Two small lights where the torch only just reaches, as high as a tall man's eyes. Point it at them and they shut.
## On the way in that is all. On the way back they don't wait: whenever they shut by themselves they open again nearer. Only his light sends them off.
var shine:Node3D
var shine_at:=-1.
var shine_next:=24.
var shine_shut:=-1.
var shines:=0
func _eyeshine(dt:float):
	if mild:return
	if shine==null:
		shine=Node3D.new()
		view.add_child(shine)
		var m:=ShaderMaterial.new()
		m.shader=preload("res://scripts/rooms/eyeshine.gdshader")
		shine_eye=m
		# What it stands in front of the last light with. Only ever seen from a hand's breadth.
		shine_head=Node3D.new()
		shine.add_child(shine_head)
		var black:=StandardMaterial3D.new()
		black.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		black.albedo_color=Color(.0015,.0015,.002)
		black.disable_fog=true
		for q in [[Vector3(0,.012,.085),Vector3(.081,.122,.10)],[Vector3(0,-.085,.080),Vector3(.062,.075,.075)],[Vector3(0,-.22,.13),Vector3(.060,.16,.065)],[Vector3(0,-.50,.17),Vector3(.27,.24,.13)],[Vector3(-.086,-.018,.115),Vector3(.010,.030,.017)],[Vector3(.086,-.018,.115),Vector3(.010,.030,.017)]]:
			var part:=MeshInstance3D.new()
			var s_:=SphereMesh.new()
			s_.radius=1.
			s_.height=2.
			part.mesh=s_
			part.material_override=black
			part.position=q[0]
			part.scale=q[1]
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			shine_head.add_child(part)
		shine_head.hide()
		var ball:=SphereMesh.new()
		ball.radius=.015
		ball.height=.030
		for s in [-1,1]:
			var e:=MeshInstance3D.new()
			e.mesh=ball
			e.material_override=m
			e.position.x=s*.036
			e.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			shine.add_child(e)
		shine.hide()
	if warning>=0 and (not back or warning<4.7) or scare>=0 or hushed() or glimpse_time>=0.:
		shine.hide()
		shine_at=-1.
		shine_near=0
		shine_next=maxf(shine_next,t+1.5)
		return
	if back:return _hunts(dt)
	var ahead:=-cam.global_basis.z
	if shine_at<0.:
		if t<shine_next or shines>=4:return
		var way:=-1. if ahead.z<0. else 1.
		var p:=Vector3((-1. if ear.randf()<.5 else 1.)*ear.randf_range(.45,.8),1.86+.07*shines,cam.position.z+way*ear.randf_range(5.6,7.6))
		var k:=ahead.dot(cam.position.direction_to(p))
		if p.z<-19. or p.z>-2. or k<.90 or k>.985:return
		shine.position=p
		shine.look_at(cam.position)
		shine.scale=Vector3.ONE
		shine.show()
		shine_at=t
		shine_shut=-1.
		shines+=1
		return
	var k:=ahead.dot(cam.position.direction_to(shine.position))
	# a blink of its own, now and then
	var lid:=1.-smoothstep(.06,.0,absf(fposmod(t-shine_at,3.1)-2.4))
	if shine_shut<0. and (k>.991 or k<.3 or cam.position.distance_to(shine.position)<3.4 or t-shine_at>9.):shine_shut=t
	if shine_shut>=0.:
		lid=minf(lid,1.-(t-shine_shut)/.11)
		if lid<=0.:
			shine.hide()
			shine_at=-1.
			shine_next=t+ear.randf_range(16.,30.)
			for i in 3:
				var where:=shine.position+Vector3(0,-1.8,signf(shine.position.z-cam.position.z)*.6*i)
				get_tree().create_timer(.18+.46*i,false).timeout.connect(func():
					if is_instance_valid(self) and exiting<0 and not room_paused:_at(SOLES[ear.randi()%SOLES.size()],where,-13.-2.*i,.66))
			return
	shine.scale.y=maxf(.02,lid)

const NEARS:=[6.4,4.0,2.3]                     # where they open, one after the other
const LASTS:=[3.1,2.6,2.2]                     # and how long he has
var hunting:=false
var shine_eye:ShaderMaterial
var shine_head:Node3D
var shine_near:=0
var shine_lit:=0.
var sent_off:=0
var taken:=-1.
var takes:=0
var taken_yaw:=0.
var taken_from:=Vector3.ZERO
var line_:=""
var line_till:=0.

func _says(words:String,secs:float):
	line_=words
	line_till=t+secs

## In front of him, at the edge of his light, and never on the other side of a gate.
func _opens(far:float)->bool:
	var near_:=-99.
	var end_:=99.
	for gate in [-16.2,-6.,.6]:
		if cam.position.z<gate:
			end_=gate-.5
			break
		near_=gate+.5
	near_=maxf(near_,-19.6)
	var f:=-cam.global_basis.z
	for i in 14:
		var a:=(1. if ear.randf()<.5 else -1.)*ear.randf_range(.36,.62)
		var way_:=Vector3(f.x,0,f.z).normalized().rotated(Vector3.UP,a)
		# Between two gates there may not be room for all of it.
		var p:Vector3=cam.position+way_*far*lerpf(1.06,.40 if shine_near==0 else .75,i/13.)
		p.y=1.90
		if absf(p.x)>3.4 or p.z>end_ or p.z<near_ or p.distance_to(shine.position)<.8 and shine_near>0:continue
		shine.position=p
		shine.look_at(cam.position)
		shine.scale=Vector3.ONE
		shine.show()
		shine_at=t
		shine_shut=-1.
		shine_lit=0.
		return true
	return false

func _hunts(dt:float):
	if not hunting:
		hunting=true
		shine_next=t+2.6
	if water_time<0. or t-water_time<2.4 or completed or cam.position.z>-1.9:
		shine.hide()
		shine_at=-1.
		return
	if shine_at<0.:
		if t<shine_next:return
		if _opens(NEARS[shine_near]):
			if shine_near>0:_at(load("res://audio/breath/in%d.wav"%ear.randi_range(0,9)),shine.position,-7.-3.*(2-shine_near),.62)
			else:_at(SOLES[ear.randi()%SOLES.size()],shine.position-Vector3(0,1.8,0),-9.,.66)
			if takes==0 and sent_off==0 and shine_near==1:_says("Dad? It doesn't like the light.",3.)
		else:shine_next=t+.35
		return
	var to_:=shine.position-cam.position
	var k:float=(-cam.global_basis.z).dot(to_.normalized())
	shine.look_at(cam.position)
	shine_lit=shine_lit+dt if k>.945 and torch.visible and torch.light_energy>.6 else maxf(0.,shine_lit-dt)
	var u:=t-shine_at
	var lid:=smoothstep(0.,.10,u)*(1.-smoothstep(.06,.0,absf(fposmod(u,2.3)-1.6)))
	if shine_shut<0. and shine_lit>.22:
		shine_shut=t
		sent_off+=1
		# It goes off, and he hears how big it is.
		var away:=signf(shine.position.z-cam.position.z)
		for i in 3:
			var where:=shine.position+Vector3(0,-1.8,away*.8*i)
			get_tree().create_timer(.10+.24*i,false).timeout.connect(func():
				if is_instance_valid(self) and exiting<0 and not room_paused:_at(SOLES[ear.randi()%SOLES.size()],where,-8.-3.*i,.62))
		_at(load("res://audio/breath/out%d.wav"%ear.randi_range(0,8)),shine.position,-9.,.55)
	if shine_shut>=0.:
		shine.scale.y=maxf(.02,minf(lid,1.-(t-shine_shut)/.09))
		if t-shine_shut>.09:
			shine.hide()
			shine_at=-1.
			shine_near=0
			shine_next=t+ear.randf_range(2.2,4.2)
		return
	shine.scale.y=maxf(.02,lid)
	u*=1.+.5*tempo.hurry                          # it hears him run
	if shine_near<2 and u>LASTS[shine_near]*(1.+.35*takes) or shine_near<2 and to_.length()<NEARS[shine_near]*.55:
		shine.hide()
		shine_at=-1.
		shine_near+=1
		shine_next=t+.55
		_at(SOLES[ear.randi()%SOLES.size()],(shine.position+cam.position)*.5-Vector3(0,1.7,0),-6.,.60)
	elif shine_near==2 and (u>LASTS[2]*(1.+.35*takes) or to_.length()<1.1):
		if takes>=3:                             # it has had its fun
			shine_near=0
			shine.hide()
			shine_at=-1.
			shine_next=t+6.
			return
		_has_him()

func _has_him():
	taken=0.
	takes+=1
	taken_yaw=yaw
	taken_from=cam.position
	blackout=-1.
	peek=-1.
	watcher.hide()
	line_till=0.
	caption.text=""
	log_dark.append([snappedf(t,.1),takes,sent_off])
	_foley("switch_off",cam.position+Vector3(.19,-.21,-.25),-9)
var log_dark:=[]

## The end (the rule of 25 December 2026: every fear ends with a fright). He is back at the desk. The screen and his torch go out, and the
## crickets stop. Then somebody else switches a torch on, at the other end, and points it at him. And again, nearer. Whoever holds it is never
## more than a black shape in front of his own light. After that the screen is on, and he sits before it as if nothing had been.
var homing:=-1.
var home_from:Transform3D
var beam:SpotLight3D
var glare:MeshInstance3D
var lights_out:=[]
const ONS:=[[2.35,3.75,Vector3(.16,1.22,-15.0)],[4.55,5.35,Vector3(-.12,1.30,-6.9)],[6.32,7.02,Vector3.ZERO]]
func _almost_home():
	homing=0.
	home_from=cam.transform
	peek=-1.
	blackout=-1.
	watcher.hide()
	if shine!=null:shine.hide()
	caption.text=""
	line_till=0.
	if beam!=null:return
	beam=SpotLight3D.new()
	view.add_child(beam)
	beam.spot_range=26.
	beam.spot_angle=17.
	beam.spot_attenuation=.35
	beam.light_color=Color("fff0d2")
	beam.shadow_enabled=true
	beam.light_volumetric_fog_energy=.16
	beam.hide()
	glare=MeshInstance3D.new()
	var quad:=QuadMesh.new()
	quad.size=Vector2(1.,1.)
	glare.mesh=quad
	var sh:=Shader.new()
	sh.code="""shader_type spatial;
render_mode unshaded,blend_add,shadows_disabled,fog_disabled,cull_disabled;
uniform float hot=1.;
void fragment(){
	vec2 p=(UV-.5)*2.;
	float d=length(p);
	float a=atan(p.y,p.x);
	float core=smoothstep(.10,.05,d)*1.6;
	float ring=.35*smoothstep(.145,.12,d)*smoothstep(.09,.12,d);
	float halo=.20*pow(max(0.,1.-d),2.6)/(d*2.6+.12);
	float rays=pow(abs(sin(a*4.+.6)),22.)*.16*pow(max(0.,1.-d),2.)/(d*3.+.2);
	ALBEDO=vec3(1.,.94,.82)*(core+ring+halo+rays)*hot*smoothstep(1.,.8,d);
}"""
	var m:=ShaderMaterial.new()
	m.shader=sh
	glare.material_override=m
	glare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(glare)
	glare.hide()

func _last_light(dt:float):
	var was:=homing
	homing+=dt
	var u:=homing
	var at_:=func(s:float)->bool:return was<s and u>=s
	# He puts the glass down, and the screen goes.
	var to_:=smoothstep(0.,.8,u)
	cam.position=home_from.origin.lerp(Vector3(0,eye,-.95),to_)
	var round_:=smoothstep(1.25,2.25,u)
	yaw=lerp_angle(home_from.basis.get_euler().y,PI,smoothstep(0.,.7,u))
	if u>1.25:yaw=lerpf(PI,0.,round_)
	pitch=lerpf(home_from.basis.get_euler().x,-.10,smoothstep(0.,.7,u))*(1.-round_)-.012
	cam.position.y+=.006*sin(u*2.1)-.025*sin(round_*PI)
	cam.rotation=Vector3(pitch+.004*sin(u*2.6),yaw,.006*sin(u*1.7)+.05*sin(round_*PI))
	last_view=Vector2(pitch,yaw)
	if u>.35 and is_instance_valid(cup) and cup.get_parent()==cam:
		cup.reparent(view,false)
		cup.position=Vector3(.54,.695,.57)
		cup.rotation=Vector3.ZERO
		_at(load("res://audio/night/clang_glass.wav"),cup.position,-19.,.8)
	var dead:=u>=.98
	match_frame.visible=not dead
	screen_mat.set_shader_parameter("fault",1. if u>.80 else 0.)
	# Every lamp there is. Only the moon stays in the slits.
	if dead and lights_out.is_empty():
		for q in view.find_children("*","Light3D",true,false):
			if q==beam or q==torch or q==shade:continue
			lights_out.append([q,q.light_energy])
		for q in view.find_children("*","MeshInstance3D",true,false):
			var m_:=(q as MeshInstance3D).get_active_material(0) as StandardMaterial3D if q.mesh!=null and q.mesh.get_surface_count()>0 else null
			if m_!=null and m_.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED and m_.albedo_color.r>1.5 and q.visible:
				lights_out.append([q,-1.])
				q.hide()
	for q in lights_out:if q[1]>=0.:q[0].light_energy=q[1]*(.22 if slits.has(q[0]) else 0.)
	caption.text=""
	if figure_below!=null:figure_below.visible=u<.95
	_expose(.62,dt)
	for q in view.find_children("*","MeshInstance3D",true,false):
		if q.material_override==screen_mat:q.visible=not dead
	torch.light_energy=0. if dead else 2.52
	shade.light_energy=0. if dead else .022
	var quiet:=smoothstep(.95,1.02,u)
	drone.volume_db=linear_to_db(game.sfx.sfx_vol)-14-60.*quiet
	crickets.volume_db=drone.volume_db+5
	if at_.call(.98):
		_foley("switch_off",Vector3(0,1.2,.8),-4)
		_foley("switch_off",cam.position+Vector3(.19,-.21,-.25),-10)
	if at_.call(1.5):_at(load("res://audio/breath/in2.wav"),cam.position-cam.global_basis.z*.4,-9.,.9)
	var on:=-1
	for i in ONS.size():
		if u>=ONS[i][0] and u<ONS[i][1]:on=i
		if at_.call(ONS[i][0]) and i<2:_foley("switch_on",ONS[i][2],1.5+3.*i)
		if at_.call(ONS[i][1]) and i<2:_foley("switch_off",ONS[i][2],1.5+3.*i)
	beam.visible=on>=0
	glare.visible=on>=0
	if on>=0:
		var p:Vector3=ONS[on][2]
		var v:float=u-ONS[on][0]
		if on==2:p=cam.position-cam.global_basis.z*(1.02-.10*smoothstep(0.,.6,v))+Vector3(.05,-.16,0)
		else:p+=Vector3(.030*sin(u*2.3),.022*sin(u*3.1),0)
		beam.position=p
		# First the floor in front of it. Then it finds him.
		var aim:=cam.position+Vector3(0,-.05,0)
		if on==0:aim=Vector3(.5,0.,-9.).lerp(aim,smoothstep(.40,.72,v))
		var far:=p.distance_to(cam.position)
		beam.look_at(aim)
		beam.light_energy=[5.,3.2,1.6][on]*(.85+.15*smoothstep(.0,.05,v))
		var at_him:=(-beam.global_basis.z).dot((cam.position-p).normalized())
		var full:=smoothstep(.93,.998,at_him)
		glare.scale=Vector3.ONE*[.6+3.0*full,.4+1.9*full,2.1][on]
		glare.position=p+(cam.position-p).normalized()*.03
		glare.look_at(cam.position,Vector3.UP)
		(glare.material_override as ShaderMaterial).set_shader_parameter("hot",[.25+1.1*full,1.5,1.25][on])
		if on==2 and shine!=null:
			shine.scale=Vector3.ONE
			shine.position=cam.position-cam.global_basis.z*(.52-.20*smoothstep(0.,.5,v))+cam.global_basis.y*.015
			shine.look_at(cam.position,Vector3.UP.rotated(cam.global_basis.z,-.22*smoothstep(.25,.6,v)))
			shine_eye.set_shader_parameter("wide",smoothstep(.03,.16,v))
			shine_eye.set_shader_parameter("glow",.27)
			shine_head.show()
			shine.show()
			cam.rotation+=Vector3(.012*sin(u*61.),.014*sin(u*47.),0)
	elif shine!=null:
		shine.hide()
		shine_head.hide()
	# In the dark, between the second and the third, it runs.
	for i in 6:if at_.call(5.50+.125*i):_at(SOLES[(i*2)%SOLES.size()],Vector3(.1*sin(i*2.),.1,-6.4+.98*i),-5.+1.4*i,.62)
	if at_.call(ONS[2][0]):
		var shock_:=preload("res://scripts/rooms/shock.gd").new(self)
		if game.menus.flashes_ok:shock_.player(shock_.variant("slam"),2.)
		else:shock_.player("soft",-12.)
		bearing.startle(1. if game.menus.flashes_ok else .3)
	if u>=ONS[2][1]:veil.modulate.a=1.
	if u>=ONS[2][1]+1.5:
		# The screen, the board, his chair. He has been sitting here for a while.
		beam.hide()
		glare.hide()
		match_frame.show()
		screen_mat.set_shader_parameter("fault",0.)
		for q in lights_out:
			if q[1]>=0.:q[0].light_energy=q[1]
			else:q[0].show()
		for q in view.find_children("*","MeshInstance3D",true,false):
			if q.material_override==screen_mat:q.show()
		crickets.volume_db=linear_to_db(game.sfx.sfx_vol)-9
		drone.volume_db=linear_to_db(game.sfx.sfx_vol)-14
		homing=-1.
		var how:=veil.modulate.a
		_return(true)
		exiting=1.10
		veil.modulate.a=how

## His light goes out, and then it is right in front of him. When it is over he stands somewhere else, and the light shows the wrong way.
func _in_the_dark(dt:float):
	var was:=taken
	taken+=dt
	var u:=taken
	var at_:=func(s:float)->bool:return was<s and u>=s
	torch.light_energy=2.52*(1.-smoothstep(0.,.07,u)) if u<2. else 2.52*(smoothstep(2.45,2.50,u)-smoothstep(2.60,2.64,u)+smoothstep(2.95,3.05,u))
	shade.light_energy=.022*(1.-smoothstep(0.,.07,u)) if u<2. else .022*smoothstep(2.9,3.1,u)
	drone.volume_db=linear_to_db(game.sfx.sfx_vol)-14-(40. if u<2.6 else 40.*(1.-smoothstep(2.6,4.,u)))
	crickets.volume_db=drone.volume_db+5
	var calm_:bool=not game.menus.flashes_ok
	if at_.call(.42):
		_at(load("res://audio/breath/in4.wav"),cam.position-cam.global_basis.z*.5,0.,.55)
	if u>.95 and u<1.62:
		# There is nothing to be seen of it but that. Nearer than any man would come.
		var near_:=lerpf(1.10,.31,1.-pow(1.-smoothstep(.95,1.13,u),2.))-.05*smoothstep(1.13,1.6,u)
		shine.scale=Vector3.ONE
		shine.position=cam.position-cam.global_basis.z*near_+cam.global_basis.y*(.012+.004*sin(u*53.))
		shine.look_at(cam.position,Vector3.UP.rotated(cam.global_basis.z,.16*smoothstep(1.15,1.45,u)))
		shine_eye.set_shader_parameter("wide",smoothstep(1.0,1.12,u))
		shine_eye.set_shader_parameter("glow",.27)
		shine_head.show()
		shine.show()
	elif u>=1.62 and shine_head.visible:
		shine.hide()
		shine_head.hide()
		shine_eye.set_shader_parameter("wide",0.)
		shine_eye.set_shader_parameter("glow",1.)
	elif u<.95 and u>.07:shine.hide()
	if at_.call(.95):
		var hit:=preload("res://scripts/rooms/shock.gd").new(self)
		hit.player("soft" if calm_ else hit.variant("grab"),-13. if calm_ else 1.)
		bearing.startle(.3 if calm_ else .9)
		_at(METAL[1],cam.position-cam.global_basis.z,-9.,.6)
	if u>.95 and u<1.62:
		cam.rotation=Vector3(pitch+.10*smoothstep(.95,1.05,u)+.012*sin(u*61.),yaw+.014*sin(u*47.),.05*smoothstep(.95,1.1,u))
	veil.modulate.a=smoothstep(1.56,1.62,u)*(1.-smoothstep(2.35,2.7,u))
	if at_.call(1.75):_at(load("res://audio/foley/cloth0.wav") if ResourceLoader.exists("res://audio/foley/cloth0.wav") else SOLES[0],cam.position,-8.,.9)
	for i in 4:if at_.call(1.70+.17*i):_at(SOLES[(i*2+1)%SOLES.size()],cam.position+Vector3(sin(i*1.6),-1.6,cos(i*1.6))*.6,-9.,.78)
	if at_.call(1.9):
		# Turned round, and further in than he was.
		var p:=taken_from
		for i in 24:
			var q:=_collide(p,Vector2(p.x,p.z-.12))
			p.x=q.x
			p.z=maxf(q.y,-19.2)
		cam.position=Vector3(p.x,taken_from.y,p.z)
		yaw=wrapf(PI*(0. if cos(taken_yaw)<0. else 1.)+ear.randf_range(-.5,.5),-PI,PI)
		pitch=-.12
		cam.rotation=Vector3(pitch,yaw,0)
		last_view=Vector2(pitch,yaw)
	if at_.call(2.45) or at_.call(2.95):_foley("switch_on",cam.position+Vector3(.22,-.2,-.35),-9)
	if u>3.05:
		taken=-1.
		veil.modulate.a=0.
		shine_near=0
		shine_at=-1.
		shine_next=t+4.5
		next_cut=light_clock+4.
		_says(["Which way was I going?","Dad? Hold it on them.","Dad? This way."][mini(takes-1,2)],3.2)

func task()->Dictionary:
	if back and taken<0. and shine_at>=0. and shine_shut<0. and (sent_off<2 or shine_near==2):return {"words":"Light on the eyes","hot":[.0,.5,1.][shine_near],"always":true}
	return {}

# Real door jambs hide the body. Only check at intervals, never on mouse motion.
func _periphery(dt:float):
	if warning>=0 or mild:
		glimpse_time=-1.
		glimpse.light_energy=0.
		watcher.hide()
		return
	if glimpse_time>=0:
		glimpse_time+=dt
		var face:=Vector3(door_side*.52,1.74,peek_z)
		var focus:float=(-cam.basis.z).dot(cam.position.direction_to(face))
		if focus>.91 or absf(cam.position.z-peek_z)<1.35:retreat_at=minf(retreat_at,glimpse_time)
		var fraction:=smoothstep(0,.32,glimpse_time)*(1.-smoothstep(retreat_at,retreat_at+.32,glimpse_time))
		_pose(Vector3(door_side*lerpf(1.5,.55,fraction),0,peek_z-.48*gate_sign),door_side*.11*fraction)
		_tilt(door_side*.19*fraction)
		if glimpse_time>retreat_at+.32:
			watcher.hide()
			glimpse_time=-1.
		return
	if steadied or t<next_disturbance:return
	next_disturbance=t+ear.randf_range(2.,4.)
	for gate in [-6.,-16.2]:
		var distance:float=absf(cam.position.z-gate)
		if distance<2.1 or distance>7.:continue
		for side in [-1,1]:
			var p:=Vector3(side*.52,1.74,gate)
			var gaze:float=(-cam.basis.z).dot(cam.position.direction_to(p))
			if gaze<.69 or gaze>.9:continue
			next_disturbance=t+ear.randf_range(9.,15.)
			var chance:=ear.randf()
			if chance<.46 and sightings<2:
				sightings+=1
				door_side=side
				peek_z=gate
				gate_sign=signf(cam.position.z-gate)
				glimpse_time=0.
				retreat_at=ear.randf_range(.54,.91)
			elif chance<.82:
				_foley("catch" if chance<.63 else "boards2",p,-21)
			return

func _filament(dt: float, moving: bool) -> void:
	light_clock += dt
	knock_wait -= dt
	if knock_wait < 0 and (warning < 0 or warning > 3.55):
		knock_wait = ear.randf_range(11.0,17.0)
		if acoustics.clock-acoustics.last_door>4.0 and absf(cam.position.z+6)>3.2 and absf(cam.position.z+16.2)>3.2:
			_foley("boards3",Vector3(knock_side*3.93,.7,cam.position.z-1.1),-18)
		knock_side *= -1
	if peripheral:
		_periphery(dt)
		torch.light_energy=3.12 if steadied else 2.52
		torch.spot_angle=lerpf(torch.spot_angle,21 if steadied else 38,minf(1,dt*7))
		shade.light_energy=.022
		lens.material.set_shader_parameter("beam",.013)
		return
	if not mild and not steadied and blackout < 0 and light_clock >= next_cut and (warning < 0 or warning > 2.4):
		blackout = 0
	var power := 1.0
	if blackout >= 0:
		var before := blackout
		blackout += dt
		var slow: bool = not game.menus.flashes_ok
		var f := blackout/(2.25 if slow else 1.0)
		power = 1.0-smoothstep(0,.11,f)+smoothstep(.27,.52,f)
		if before < (.36 if slow else .16) and f >= .16:
			_foley("switch_off",cam.position+Vector3(.19,-.21,-.25),-17)
			if moving:
				risk = mini(3,risk+1)
			else:
				risk = maxi(0,risk-1)
			if watcher.visible:
				watcher.hide()
				peek = 2
			elif peek == 0:
				var direction := -1 if back else 1
				_pose(Vector3(door_side*.82,0,peek_z-.42*direction),door_side*direction*.094)
				_tilt(door_side*.18)
				peek = .01
			elif risk > 0 and moving and warning<0 and ear.randf()<.62:
				var side := 1.0 if knock_side < 0 else -1.0
				var point := cam.position-cam.global_basis.z*(4.7-risk*.94)+cam.global_basis.x*side*(2.6-.42*risk)
				point.y = 0
				if absf(point.x)<3.93 and point.z<.1 and point.z> -22.9:
					_pose(point,side*.09)
					_tilt(-side*.26)
					peek = .01
					_foley("boards2",point+Vector3.UP,-14)
		if f >= .52:
			blackout = -1
			next_cut = light_clock+randf_range(3.2,6.1)
	if watcher.visible:
		peek += dt
		_tilt(door_side*(.08+.28*smoothstep(.09,.78,peek)))
		var aim := -cam.global_basis.z.dot(cam.position.direction_to(watcher.position+Vector3.UP*1.76))
		if blackout < 0 and (peek>hide_after or (peek>.2 and aim>.86)):
			blackout = 0
	torch.light_energy = power*(3.12 if steadied else 2.52)
	torch.spot_angle = lerpf(torch.spot_angle,21 if steadied else 38,minf(1,dt*7))
	shade.light_energy = .022*power
	lens.material.set_shader_parameter("beam",power*.013)
func _zoom(u: float) -> void:
	var arc := sin(u*PI)
	cam.rotation = Vector3(-.039*arc,PI-.054*arc,.014*arc)
	cam.position = Vector3(.084*arc,1.24-.08*u+.021*arc,1.1-.36/tan(deg_to_rad(cam.fov*.5))-.59*u)
	match_frame.modulate.a = 1.0-smoothstep(.0,.022,u)
	lens.material.set_shader_parameter("amount",smoothstep(.21,.91,u))
	screen_mat.set_shader_parameter("pull",u)
	screen_mat.set_shader_parameter("wound",u*.23)

func _return(ok: bool) -> void:
	exiting = 0
	veil.modulate.a = 0
	if is_instance_valid(approach):
		approach.stop()
	sway = Vector2.ZERO
	exit_pose = cam.transform
	completed = ok
	caption.hide()
	prompt.hide()
	glimpse.light_energy = 0
	watcher.hide()
	if back:
		cup.reparent(view,false)
		cup.position = Vector3(.54,.695,.57)
		cup.rotation = Vector3.ZERO
	_foley("sit",Vector3(0,.64,-.26),-10)
	_foley("catch",Vector3(-.64,.76,.48),-15)


## A phobia's name in tall, thin letters that surface one by one and slowly drift apart.
## Works for any length of name.

func _side_light(side: float,z: float) -> void:
	var light := SpotLight3D.new()
	view.add_child(light)
	light.position = Vector3(side*4.12,3.21,z)
	light.look_at(Vector3(-side*.55,.35,z-1.32))
	light.light_color = Color("94badf")
	light.light_energy = 6.4
	light.light_volumetric_fog_energy = 3.25
	slits.append(light)
	light.light_size = .058
	light.spot_angle = 21
	light.spot_range = 9
	light.spot_attenuation = .24
	light.shadow_enabled = true
	light.shadow_bias = .04
	light.shadow_normal_bias = .55
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color("25252a")
	iron.metallic = .72
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color = Color("688096")
	for i in range(-3,9):
		var part := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(.025,.96,1.68) if i==-1 else Vector3(.046,.028,1.74)
		box.material = glass if i==-1 else iron
		part.mesh = box
		part.position = Vector3(side*4.245,3.12,z) if i==-1 else Vector3(side*3.82,2.54+.12*i,z)
		if i < -1:
			box.size = Vector3(.49,1.11,.052)
			part.position = Vector3(side*4.04,3.04,z+(.86 if i==-2 else -.86))
		view.add_child(part)

# ---------- What the kit asks this room for ----------

func _title() -> Array:
	return ["Nyctophobia","Fear of the dark"]

func _title_blocked() -> bool:
	return watcher.visible  # the title never covers June

## When the crickets stop, so does everything else.
func hushed() -> bool:
	return warning>=0 and warning<3.8 or homing>=0

func _voice(words: String) -> Color:
	return JUNE if words.begins_with("Dad?") else DAD

func _acoustics(idx: int) -> void:
	acoustics.install(idx)

## Made ahead: what the table looks like is known only when he goes in.
func _table_known() -> void:
	screen_mat.set_shader_parameter("board",picture)
	match_frame.texture = picture

func _build() -> void:
	own_body = true
	peripheral=game.menus.peripheral_test
	next_disturbance=INTRO_END+2.
	controls_at = INTRO_END
	title_in = 5.5
	title_out = 9.6
	bounds = Rect2(-3.68,-20.03,7.36,19.75)
	lurk_area = Rect2(-3.7,-22.6,7.4,23.5)
	await _desk(picture)
	await breathe()
	cam.fov = 63
	cam.position.y = 1.17
	Workshop.atmosphere(cam.environment)
	await _hall()
	await breathe()
	match_frame.texture = picture
	match_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	match_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	match_frame.size = Vector2(640,360)  # after expand_mode, or it grows to the texture's size
	add_child(match_frame)
	chores.build(self)

func _begin() -> void:
	_room_tone()
	_foley("lean",Vector3(-.43,.84,-.39),-14)

func _silence() -> void:
	if is_instance_valid(crickets):
		crickets.stop()
	if is_instance_valid(drone) and drone.is_inside_tree():
		drone.stop()

func _music(_dt: float) -> void:
	if t<INTRO_END or exiting>=0:
		var room := smoothstep(.42,3.09,t) if exiting<0 else 1.-smoothstep(.98,3.33,exiting)
		_music_level(1.-room)
		drone.volume_db = linear_to_db(game.sfx.sfx_vol)-14-38*(1-room)
		crickets.volume_db = drone.volume_db+5

func _looked(turn: Vector2) -> void:
	if absf(turn.x)>10:
		_try_peek()

func leave(result) -> void:
	if exiting>=0 or closed:return
	_return(result is bool and result)

func _press(key: int) -> void:
	if key==KEY_H:
		chores.guide()
		return
	if key != KEY_E or sip>=0:
		return
	if not back and chores.use():
		return
	if not back and chores.ready_for_water() and _near_water():
		back = true
		chores.took_water()
		water_time = t
		caption.text = ""
		threshold = ear.randf_range(5.3,10.05)*(.7 if deep else 1.0)
		peek = -1
		watcher.hide()
		cup.reparent(cam,false)
		sip = 0
		_close_sound("sloshing",-17)
		_drink(0)
		_foley("clang_glass",cam.position+Vector3(-.13,-.27,-.45),-15)
	elif back and chores.reach()=="desk":
		if mild:leave(true)
		else:_almost_home()

func _collide(prev: Vector3, to: Vector2) -> Vector2:
	var x := to.x
	var z := to.y
	for obstacle in crates:
		if absf(x-obstacle.x)<.72 and absf(z-obstacle.y)<.59:
			if absf(prev.x-obstacle.x)>=.72:
				x = prev.x
			else:
				z = prev.z
	for gate in [-6.,-16.2]:
		var deep_ := .33 if absf(x)<1.2 else .52
		if absf(z-gate)<deep_ and absf(x)>.48:
			if absf(prev.z-gate)>=deep_ or absf(prev.x)>=.60:
				z = prev.z
			else:
				x = clampf(x,-.48,.48)
		if z < gate and z > gate-1.98:
			x = maxf(x,-.31)
	# the chair, once he has got up from it
	if chair!=null and chair.position.x<-1. and Vector2(x-chair.position.x,z-chair.position.z).length()<.46:
		var d := Vector2(x-chair.position.x,z-chair.position.z)
		var was := Vector2(prev.x-chair.position.x,prev.z-chair.position.z).length()
		if d.length()<was:             # round it, not stuck on it
			d = d.normalized()*minf(.46,was)
			x = chair.position.x+d.x
			z = chair.position.z+d.y
	# the pipe that comes down behind the first gate
	if Vector2(x+3.41,z+7.64).length()<.30 and Vector2(x+3.41,z+7.64).length()<Vector2(prev.x+3.41,prev.z+7.64).length():
		if Vector2(prev.x+3.41,z+7.64).length()>=.30:x = prev.x
		else:z = prev.z
	for pillar in [-3.48,3.48]:
		if absf(z+10.6)<.46 and absf(x-pillar)<.47:
			if absf(prev.z+10.6)>=.46:
				z = prev.z
			else:
				x = prev.x
	return Vector2(x,z)

func _stepped() -> void:
	if back and warning<0 and answer_delay<0 and ear.randf()<.54:
		answer_delay = ear.randf_range(.29,.56)
		echo_position = cam.position+cam.basis.x*knock_side*.74+cam.basis.z*1.52
		echo_position.y = .06

func _frame(dt: float) -> void:
	var gain := .76
	if t>INTRO_END and exiting<0:
		gain = 1.24 if torch.light_energy<.25 else lerpf(1.025,.8,smoothstep(18.0,20.02,-cam.position.z))
	_expose(gain,dt)
	if exiting >= 0:
		exiting += dt
		if veil.modulate.a>0. and exiting<1.7:veil.modulate.a=minf(veil.modulate.a,1.-smoothstep(1.12,1.55,exiting))
		_zoom(1-smoothstep(1.4,3.54,exiting))
		var sit := smoothstep(.21,1.17,exiting)
		chair.position = Vector3(-1.43*(1-sit),0,-.1-.54*(1-sit))
		chair.rotation.y = -.63*(1-sit)
		cam.position.y += .21*(1-sit)-.046*sin(sit*PI)
		cam.transform = exit_pose.interpolate_with(cam.transform,smoothstep(0,1.13,exiting))
		match_frame.modulate.a *= smoothstep(1.18,1.53,exiting)
		torch.visible = false
		if exiting > 3.63:
			_finish(completed)
		return
	if t < INTRO_END:
		_intro()
		return
	if sip >= 0:
		_drink(dt)
		return
	if not torch.visible:
		yaw = 0
		torch.visible = true
		last_view = Vector2(pitch,yaw)
		_foley("switch_on",cam.position+Vector3(.22,-.2,-.35),-11)
	if scare >= 0:
		_breach(dt)
		return
	if taken >= 0:
		_in_the_dark(dt)
		return
	if homing >= 0:
		_last_light(dt)
		return
	_fabric(dt)
	lean = -.185*smoothstep(18.4,20.0,-cam.position.z)
	var moved := walk(dt)
	var z := cam.position.z
	acoustics.update(self,dt,moved/maxf(dt,.0001))
	if not back and peek == 2 and peek_z == -6 and z < -7.5:
		peek = -1
	if z < -2.3 and peek < 0 and warning<0:
		_try_peek()
	_filament(dt,moved>.0001)
	_eyeshine(dt)
	lurker.update(self,dt)
	chores.update(dt)
	if not back:
		if z < -7.3 and door_time<0:
			door_time = t
		if _near_water() and near_since<0:
			near_since = t
		if near_since>=0 and _near_water():
			caption.text = "She still draws him with my pencil." if t-near_since<3 else ""
		elif door_time>=0 and t-door_time<2.7:
			caption.text = "June? I thought you were asleep."
		else:
			caption.text = ""
	else:
		if cos(yaw)<-.24:
			turned = true
		caption.text = "Dad? When the crickets stop, hold still." if t-water_time<5.9 else ""
		for i in 4:
			if z > -19.1+i*5.1 and lamps[3-i].visible:
				lamps[3-i].hide()
				if warning < 0 or warning > 3.55:
					_foley("switch_off",lamps[3-i].position,-12)
		_listen(dt,moved)
		if _near_desk() and not hushed():
			caption.text = "I promised her one more game." if turned else ""
		elif caption.text=="" and t<line_till:caption.text=line_

func goal() -> Dictionary:
	# workshop_tasks.gd already says it in words, and H asks for that.
	if chores.outage>=0 or taken>=0. or homing>=0.:return {}
	if back:return {"at":Vector3(0,1.,-.4),"light":.3} if warning<0 or warning>4.7 else {}
	return {"at":Vector3(-.08,1.,-20.6)} if chores.now()=="water" else {"at":chores.SPOT.get(chores.now(),Vector3(-.08,1.,-20.6))}

func _loose_things() -> void:
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	for c in crates:loose.wall(Vector3(c.x,.64,c.y),Vector3(.78,1.28,.6))
	for gate in [-6.,-16.2]:
		for s in [-1,1]:loose.wall(Vector3(s*2.3,1.5,gate),Vector3(3.4,3.,.3))
	loose.fence(bounds.grow(.25))
	for p in [["bucket",Vector3(2.9,.14,-8.4),""],["can",Vector3(-1.9,.07,-7.9),""],["can",Vector3(1.5,.07,-13.3),"47543e"],["tile",Vector3(-3.1,.03,-10.2),""],["tile",Vector3(-3.,.06,-10.3),""],["block",Vector3(2.2,.05,-11.8),""],["ball",Vector3(-2.7,.12,-17.8),""],["carton",Vector3(3.2,.15,-17.4),""],["paper",Vector3(.7,.05,-3.2),""]]:
		loose.put(p[0],p[1],.5,p[2])

func _frights() -> Dictionary:
	return {"kinds": ["slam","ear","steps","far","moved"], "may": func(): return warning<0 and blackout<0 and not completed and peek<0}

## A workshop at the edge of a village at night. All of it outside or in the pipes: what moves inside is never one of these.
func _life() -> Array:
	return [{"s":["res://audio/place/dog0.wav","res://audio/place/dog1.wav"],"at":[Vector3(-26,1,-30),Vector3(24,1,6)],"every":[24.0,60.0],"db":-14.0,"pace":0.06},
		{"s":["res://audio/place/car_pass.wav"],"at":[Vector3(12,.6,-4),Vector3(12,.6,-18)],"every":[26.0,64.0],"db":-14.0,"pace":0.07},
		{"s":["res://audio/place/gust.wav"],"at":[Vector3(0,6,-8),Vector3(-4,6,-16)],"every":[13.0,30.0],"db":-10.0,"pace":0.08},
		{"s":["res://audio/place/pipe0.wav","res://audio/place/pipe1.wav","res://audio/place/pipe2.wav"],"at":[Vector3(-3.4,2.6,-7.6),Vector3(3.5,2.8,-13.)],"every":[15.0,36.0],"db":-16.0,"pace":0.06}]
