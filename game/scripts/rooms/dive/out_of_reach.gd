extends "res://scripts/rooms/room.gd"
const Set3D = preload("res://scripts/rooms/dive/set.gd")
const Lines = preload("res://scripts/rooms/dive/lines.gd")
const DROP = Set3D.DROP
const BOAT = Vector3(0,-2,0)
const TAGS = {"category":"water","tags":["water","depth","space","motion","sound","dark"]}
var world := Set3D.new()
var soundscape := preload("res://scripts/rooms/dive/sound.gd").new()
var entry := "Shop"
var scene := ""
var elapsed := 0.
var submerged := 0.
var crossing := -1.
var collected := false
var reduced := false
var resting := false
var unfocused := false
var prior_effect := ""
var owned_mic := false
var snapshot := TextureRect.new()
var hint := Label.new()
var arm = preload("res://scripts/rooms/hands.gd").new()
# The flare is held in the father's left hand; his right hand twists the cap off and strikes it.
var flare_hand = preload("res://scripts/rooms/hands.gd").new()
var strike_hand = preload("res://scripts/rooms/hands.gd").new()
var striking := -1.          # seconds into lighting a flare, -1 when not lighting
var releasing := -1.         # seconds since the left hand let a flare go
var loose_caps: Array = []   # [cap, velocity, age]
var gift: Node3D
var script_lines := []
var velocity := Vector3.ZERO
## Comparison only (F9, Core Tests): a tide runs down the line where there is nothing new to see, and
## takes a diver who swims with it. Every landmark, its light and its sound stay where they are.
const TIDE := [[44.,186.],[228.,274.],[300.,345.],[372.,437.]]
var tidal := false
var tide := 0.
var fx := ShaderMaterial.new()
var next_line := 0
var last_tick := 0
var guide := true
var cam_kit = preload("res://scripts/rooms/bodycam.gd").new()
var moon := DirectionalLight3D.new()
var sea_sky := ShaderMaterial.new()
var absorb := ShaderMaterial.new()
var inscatter := ShaderMaterial.new()
var water_planes: Array[MeshInstance3D] = []
var spill := SpotLight3D.new()
## Seconds per fin kick.
const KICK := .95
## Torch output away from the mooring (it dims near the beacon so the mitten is not washed out).
var torch_power := 4.2
## Swim input for scripted tours (x right, y up, z back), used only when not zero.
var autopilot := Vector3.ZERO
## Phase 2: how far along the shot line the diver has come (metres, never goes back down),
## and on the way up, how far the winch has reeled them back.
var reached := 0.
var reel := 0.
var line_len := []
## Flares: none lit when the diver goes in. Twelve in the pouch, about a minute each.
var flares_left := 12
var flare: Flare = null
var dropped := []
var body := SphereShape3D.new()
## The stage of the dive each group of things belongs to, and how far along the line it shows.
var kick := -1.
var thrust := 0.
## The water at the top of the dive and down at the mitten, linear colours: [above, level, below].
## Sampled from the user's reference pictures: a teal one for the giants, a blue one for the deep.
const TEAL := [Vector3(.004,.43,.56), Vector3(.0008,.029,.052), Vector3(.0002,.0018,.004)]
const BLUE := [Vector3(.003,.10,.34), Vector3(.0014,.017,.068), Vector3(.0003,.002,.009)]
## The diver's two lights: a torch for seeing, red flares for close, living light.
var lamp_on := false
var lamp_hand = preload("res://scripts/rooms/hands.gd").new()
var lamp_up := 0.
## Near-black water: only what the torch or a flare touches can be seen. N switches it; the choice
## lasts until the game closes.
static var black := false
var blackness := 0.
var beam := MeshInstance3D.new()
var beam_paint := ShaderMaterial.new()
## What is in the water at each stretch of the line, one thing at a time (acts.gd).
var acts := preload("res://scripts/rooms/dive/acts.gd").new()
## Seconds into the shark's stare on the way up, -1 before it.
var staring := -1.

func _init():
	crossing_in = false
	title_in = 1e6
	controls_at = 1e6

func _title():
	return ["MEGALOPHOBIA","Fear of enormous things"]

## The scene on the boat is a film of its own (cinema/out_of_reach_intro.gd), and the small old cabin isn't needed.
func _filmed() -> bool:
	return false

func _build():
	guided = false                      # it has its own way of showing where to go
	reduced = mild or not game.menus.flashes_ok
	view.add_child(world)
	await world.build(breathe, not _filmed())
	cam.far = 760
	cam.near = .035
	cam_kit.attach(self,"underwater",game.menus.bodycam)
	cam_kit.still = reduced
	var env := cam.environment
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.24
	sea_sky.shader = preload("res://scripts/rooms/dive/night_sea.gdshader")
	env.sky = Sky.new()
	env.sky.sky_material = sea_sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(.09,.34,.43)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	# Water scatters forward: the torch beam shows when you look along it, not across it.
	env.volumetric_fog_density = .003
	env.volumetric_fog_albedo = Color(.56,.66,.76)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_anisotropy = .72
	env.volumetric_fog_length = 42
	env.volumetric_fog_detail_spread = 1.6
	env.volumetric_fog_sky_affect = 0.
	env.volumetric_fog_ambient_inject = 0.
	env.volumetric_fog_gi_inject = 0.
	env.ssao_intensity = 1.6
	env.ssao_radius = .6
	# One soft light from far above shapes every giant: lit brows, black eye sockets, dark bellies.
	world.sea.add_child(moon)
	moon.rotation_degrees = Vector3(-71,-28,0)
	moon.light_color = Color(.42,.9,1.)
	moon.light_angular_distance = 3.
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.directional_shadow_max_distance = 420
	moon.directional_shadow_split_1 = .16
	moon.shadow_blur = 2.
	moon.shadow_bias = .12
	moon.shadow_normal_bias = 2.5
	moon.light_volumetric_fog_energy = 0
	absorb.shader = preload("res://scripts/rooms/dive/water_absorb.gdshader")
	inscatter.shader = preload("res://scripts/rooms/dive/water_scatter.gdshader")
	absorb.render_priority = 100
	inscatter.render_priority = 101
	for paint in [absorb,inscatter]:
		var plane := MeshInstance3D.new()
		plane.mesh = QuadMesh.new()
		plane.material_override = paint
		plane.extra_cull_margin = 16384
		plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		plane.ignore_occlusion_culling = true
		plane.position.z = -.5
		cam.add_child(plane)
		water_planes.append(plane)
	beam_paint.shader = preload("res://scripts/rooms/dive/beam.gdshader")
	beam_paint.render_priority = 102
	beam.mesh = QuadMesh.new()
	beam.material_override = beam_paint
	beam.extra_cull_margin = 16384
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.ignore_occlusion_culling = true
	beam.position.z = -.5
	cam.add_child(beam)
	body.radius = .45
	var run := 0.
	line_len = [0.]
	for i in range(1, Set3D.LINE.size()):
		run += Set3D.LINE[i].distance_to(Set3D.LINE[i-1])
		line_len.append(run)
	var there: Dictionary = world.wreck.stages
	var living = world.life
	acts.add(acts.down, "ship", 14., 196., [there.ship], 1)
	acts.add(acts.down, "whale", 205., 266., [], 3)
	acts.add(acts.down, "reef", 276., 337., [living.reef, living.reef_sharks], 2)
	acts.add(acts.down, "rig", 347., 432., [there.platform, living.rig_fish], 3)
	acts.add(acts.down, "mines", 439., 470., [world.mines], 2)
	acts.add(acts.down, "shark", 476., 530., [])
	acts.add(acts.down, "shafts", 536., 554., [there.shafts], 4)
	acts.add(acts.down, "giant", 558., 591., [there.statue, living.far_fish], 5)
	acts.add(acts.down, "eye", 594., 618., [world.eye])
	acts.add(acts.down, "hands", 622., 1e6, [world.bottom])
	acts.add(acts.up, "hands", 634., 1e6, [world.bottom])
	acts.add(acts.up, "columns", 582., 627., [there.columns], 4)
	acts.add(acts.up, "coil", 428., 482., [living.coil], 2)
	acts.add(acts.up, "jelly", 345., 418., [living.giant_jelly], 2)
	acts.add(acts.up, "ship", 24., 196., [there.ship], 1)
	acts.all["old whale"] = [there.whale]      # the far silhouette gave way to the real one
	acts.settle("")
	tidal = game.menus.short_dive_test
	cam.add_child(torch)
	cam.add_child(spill)
	cam.add_child(shade)
	shade.light_energy = 0
	# A real dive torch throws a faint wide spill around its hot beam.
	spill.position = Vector3(.24,-.2,-.02)
	spill.spot_angle = 58
	spill.spot_angle_attenuation = 1.6
	spill.spot_range = 16
	spill.light_energy = .9
	spill.light_color = Color(.84,.95,1.)
	spill.light_volumetric_fog_energy = 0.
	spill.light_specular = .3
	# A hand-held dive torch, a little right of and below the lens, so its beam is visible.
	torch.position = Vector3(.24,-.2,-.02)
	# Converges on the middle of the view about 18 m out, where the circle of light sits.
	torch.rotation_degrees = Vector3(.64,.76,0)
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		torch.light_projector = beam_pattern()
	torch.spot_range = 110
	# Chosen by tests/torch_compare_test.gd (T2): wide enough to show a plate's size and orientation.
	torch.spot_angle = 30
	torch.spot_angle_attenuation = .34
	torch.spot_attenuation = .35
	torch.light_energy = 7.
	torch.light_color = Color(.84,.95,1.)
	torch.light_volumetric_fog_energy = 0.
	torch.shadow_enabled = true
	torch.light_cull_mask = 0xFFFFF & ~Flare.NEAR_LAYER
	spill.light_cull_mask = torch.light_cull_mask
	torch.shadow_bias = .05
	torch.shadow_normal_bias = 1.2
	cam.add_child(arm.make(1))
	cam.add_child(flare_hand.make(-1))
	cam.add_child(strike_hand.make(1))
	flare_hand.hide()
	strike_hand.hide()
	gift = world.mitten(arm)
	cam.add_child(lamp_hand.make(1))
	lamp_hand.hide()
	lamp_hand.add_child(_torch_body())
	# Light thrown back from the water in front of the lens: just enough to see the hand by.
	cam.add_child(lamp_glow)
	lamp_glow.position = Vector3(.16,.02,-.46)
	lamp_glow.light_color = Color(.62,.86,1.)
	lamp_glow.omni_range = .9
	lamp_glow.light_cull_mask = Flare.NEAR_LAYER
	lamp_glow.light_specular = .4
	lamp_glow.light_volumetric_fog_energy = 0.
	for near in [arm, flare_hand, strike_hand, lamp_hand]: _near(near)
	gift.position = Vector3(0,-.056,-.092)
	gift.rotation.x = -1.4
	fx.shader = preload("res://scripts/rooms/dive/dive.gdshader")
	var optics := ColorRect.new()
	optics.size = lens.size
	optics.mouse_filter = Control.MOUSE_FILTER_IGNORE
	optics.material = fx
	add_child(optics)
	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(copy)
	move_child(lens,-1)
	snapshot.texture = picture
	snapshot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	snapshot.size = Vector2(640,360)
	snapshot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(snapshot)

func _table_known():
	snapshot.texture = picture

func _begin():
	add_child(soundscape)
	hint.size = Vector2(640,65)
	hint.position.y = 252
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",12)
	hint.add_theme_constant_override("outline_size",6)
	hint.add_theme_color_override("font_outline_color",Color.BLACK)
	add_child(hint)
	# The dive is footage from a cheap camera in a housing: stronger tape character than the house
	# rooms (Tape 0.6, Worn tape 1.0). Clean stays clean.
	if lens.material: lens.material.set_shader_parameter("vhs", [0., .6, 1.][clampi(game.menus.camera_filter, 0, 2)])
	_change(entry)
	last_tick = Time.get_ticks_msec()

func _change(which: String):
	elapsed = 0
	next_line = 0
	caption.text = ""
	speech.modulate.a = 0
	hint.text = ""
	scene = which
	snapshot.visible = scene=="Shop"
	var underwater := scene in ["Dive","Shark","Mitten"]
	world.sea.visible = underwater
	world.cabin.visible = not underwater
	# The diver goes in with the torch on; T (or 1) turns it off and on, F (or 2) strikes a flare.
	lamp(underwater)
	arm.hide()
	var env := cam.environment
	for plane in water_planes: plane.visible = underwater
	env.volumetric_fog_enabled = underwater
	env.ssao_enabled = underwater
	env.background_mode = Environment.BG_SKY if underwater else Environment.BG_COLOR
	env.fog_enabled = not underwater
	cam_kit.use("underwater" if underwater else "clean")
	if underwater:
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.tonemap_exposure = 1.1
	fx.set_shader_parameter("wet",underwater)
	fx.set_shader_parameter("lid",.77)
	fx.set_shader_parameter("blur",0.)
	veil.modulate.a = 0
	controls_at = 1e6
	title_in = 1e6
	if not underwater:
		_stop_monitor()
		cam.environment.fog_density = .004
		cam.environment.background_color = Color("0b2339")
		cam.environment.fog_light_color = Color("030812")
		cam.environment.ambient_light_energy = .098
		if world.ashore: world.june.glove.visible = which!="Ending"
		script_lines = Lines.ending(submerged) if which=="Ending" else Lines.WAKE
		world.clock.text = "08:47" if which=="Ending" else "04:03"
		if which=="Return": leave(true)
		return
	scene = "Dive"
	controls_at = t
	title_in = t+.5 if which=="Dive" else 1e6
	title_out = title_in+4.2
	cam.position = BOAT
	pitch = -.63
	yaw = 0.
	reached = 0.
	if which=="Shark":
		cam.position = line_at(line_len[8])
		pitch = .35
		yaw = PI*.5
		crossing = 36.
		reached = line_len[8]
		light_flare()
	elif which=="Mitten":
		cam.position = DROP+Vector3(0,.36,1.35)
		crossing = 99.
		pitch = -.22
		reached = line_len[10]-2.
		light_flare()
	if game.mic.allowed and game.mic.effects.on and not game.mic.live:
		prior_effect = game.mic.effects.kind
		game.mic.effects.use("underwater")
		owned_mic = game.mic.open()
		if not owned_mic: game.mic.effects.use(prior_effect)

func _stop_monitor():
	if owned_mic:
		game.mic.close()
		game.mic.effects.use(prior_effect)
		owned_mic = false

func _silence():
	_stop_monitor()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
		unfocused = true
		last_tick = 0
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN or what==NOTIFICATION_APPLICATION_RESUMED:
		unfocused = false
		last_tick = 0

func _process(dt: float):
	if not visible or closed or game==null: return
	var now := Time.get_ticks_msec()
	var gap := last_tick==0 or now-last_tick>500
	last_tick = now
	var held: bool = resting or unfocused or get_tree().paused or game.menus.settings_panel.visible or game.menus.pause_panel.visible or get_window().mode==Window.MODE_MINIMIZED
	if held and exiting<0:
		if owned_mic: game.mic.effects.stop()
		for player in soundscape.get_children(): player.stream_paused = true
		if old_camera != null: old_camera.still(true)
		_hush_flares(true)
		hint.text = "Paused    •    P  Resume     R  Reduced motion  %s     Esc  Leave"%("on" if reduced else "off")
		return
	for player in soundscape.get_children(): player.stream_paused = false
	if old_camera != null: old_camera.still(false)
	_hush_flares(false)
	if owned_mic and game.mic.effects.out==null and game.mic.effects.on:
		game.mic.effects.start(AudioServer.get_input_mix_rate())
	if gap and dt>0: return
	super(dt)

func _neck() -> float:return PI if scene=="Dive" else NECK      # in the water all of him turns

func _input(e: InputEvent):
	if not visible or closed or exiting>=0: return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_P: resting = not resting
			KEY_R: reduced = not reduced
			KEY_H: guide = not guide
			KEY_V: super(e)
			KEY_ESCAPE: leave(false)
			KEY_ENTER:
				if scene in ["Shop","Opening"]: _change("Dive")
				elif scene=="Ending": leave(true)
			_:
				if not resting and not unfocused: super(e)
				return
		get_viewport().set_input_as_handled()
	elif not resting and not unfocused: super(e)

func _press(key: int):
	if scene=="Dive" and key in [KEY_T,KEY_1]:
		lamp(not lamp_on)
		return
	if scene=="Dive" and key==KEY_N:
		black = not black
		soundscape.click(game.sfx.sfx_vol)
		return
	if scene=="Dive" and key in [KEY_F,KEY_2]:
		light_flare()
		return
	if scene=="Dive" and key==KEY_G:
		drop_flare()
		return
	if key!=KEY_E or scene!="Dive": return
	if not collected and cam.position.distance_to(DROP)<2.25:
		collected = true
		reel = reached
		world.pink.hide()
		guide = true
		say("Dad   •   Got it. Back up the line.",3)
	elif collected and cam.position.distance_to(BOAT)<3.4:
		_change("Ending")

func lamp(on: bool):
	if on != lamp_on and scene=="Dive" and elapsed > .1: soundscape.click(game.sfx.sfx_vol)
	lamp_on = on
	lamp_glow.visible = on
	beam.visible = on
	torch.visible = on
	spill.visible = on

## A 24 cm aluminium dive torch, gripped with the lens forward (local -Z).
func _torch_body() -> Node3D:
	var root := Node3D.new()
	root.name = "lamp"
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(.055,.06,.065)
	metal.roughness = .42
	metal.metallic = .35
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color = Color(1.,.96,.86)
	for piece in [[.018,.018,.16,.0],[.033,.02,.035,-.095],[.035,.035,.03,-.125],[.021,.021,.012,.085],[.0205,.0205,.004,-.062],[.0205,.0205,.004,-.054],[.0205,.0205,.004,.062],[.0205,.0205,.004,.070],[.0385,.0385,.006,-.112],[.0385,.0385,.006,-.128]]:
		var tube := CylinderMesh.new()
		tube.top_radius = piece[0]
		tube.bottom_radius = piece[1]
		tube.height = piece[2]
		tube.radial_segments = 20
		var part := MeshInstance3D.new()
		part.mesh = tube
		part.material_override = metal
		part.rotation.x = -PI/2
		part.position.z = piece[3]
		root.add_child(part)
	var lens_mesh := CylinderMesh.new()
	lens_mesh.top_radius = .029
	lens_mesh.bottom_radius = .029
	lens_mesh.height = .002
	var front := MeshInstance3D.new()
	front.name = "glass"
	front.mesh = lens_mesh
	front.material_override = glass
	front.rotation.x = -PI/2
	front.position.z = -.141
	root.add_child(front)
	# The rim catches its own light, so from behind it still looks switched on.
	var rim_mesh := TorusMesh.new()
	rim_mesh.inner_radius = .031
	rim_mesh.outer_radius = .0365
	var rim := MeshInstance3D.new()
	rim.mesh = rim_mesh
	var lit_rim := glass.duplicate()
	lit_rim.albedo_color = Color(.55,.78,.9)
	rim.material_override = lit_rim
	rim.rotation.x = -PI/2
	rim.position.z = -.141
	root.add_child(rim)
	return root

## The torch in the right fist, lowered out of the way while that hand is needed elsewhere.
func _lamp_pose(dt: float, busy: bool):
	lamp_up = move_toward(lamp_up, 1. if lamp_on and not busy else 0., dt*2.6)
	lamp_hand.visible = lamp_up > .01
	if not lamp_hand.visible: return
	var u := smoothstep(0.,1.,lamp_up)
	var sway := Vector3(.008*sin(t*1.1+2.), .01*sin(t*1.9), 0.)*(0. if reduced else 1.)
	# Underhand, as a diver holds it: palm up, fingers closed over the barrel, thumb along it towards
	# the lens, forearm coming in from the lower right.
	var thumb := Vector3(-.10,.10,-1.).normalized()
	var lie := Vector3(-.78,.46,-.2)
	var fingers := (lie-thumb*lie.dot(thumb)).normalized()
	var b := Basis(-thumb, (-fingers).cross(-thumb), -fingers)
	lamp_hand.fold(FIST[0], FIST[1])
	lamp_hand.reach(Transform3D(b, Vector3(.4,-.8,-.28).lerp(Vector3(.36,-.29,-.5),u)+sway), Vector3(.19,-.2,.04), Vector3(1,-.45,0))
	# The barrel goes through the middle of the closed fist, along the line the fingers close on.
	var body_of: Node3D = lamp_hand.get_node("lamp")
	var lens := Vector3.LEFT
	body_of.transform = Transform3D(Basis(Vector3.FORWARD, Vector3.UP, -lens), GRIP)
	lamp_glow.light_energy = lerpf(.55,.30,blackness)*u*(1.-.7*acts.murk)

## Light and colour of the water at this depth. `murk` is stirred-up water under the waves: the
## first thing the diver sees is haze, and the giants come out of it one by one.
var over := 0.                 # how much of the light something up there is taking
var over_s := -1.

## After the whale has gone by, the light goes too, for a while. Whatever it was swimming away from
## passes between him and the surface. It is never seen. It takes eleven seconds.
func _above(dt: float):
	if over_s < 0.:
		if collected or acts.now=="whale" or line_progress(cam.position) < 266. or line_progress(cam.position) > 300.: return
		over_s = 0.
		var call_ := AudioStreamPlayer3D.new()
		add_child(call_)
		call_.stream = world.life.voice.stream
		call_.bus = "Fx"
		call_.unit_size = 70.
		call_.max_distance = 900.
		call_.pitch_scale = .34
		call_.volume_db = linear_to_db(maxf(game.sfx.sfx_vol, .0001))-(9. if reduced else 1.)
		call_.position = cam.position+Vector3(0, 60., 40.)
		call_.finished.connect(call_.queue_free)
		call_.play()
	over_s += dt
	over = smoothstep(1., 3.6, over_s)*(1.-smoothstep(8.4, 12., over_s))*(.6 if reduced else 1.)

func _water(metres: float):
	var deep := smoothstep(70., 190., metres)
	# Every metre down is a little darker than the last, all the way to the mitten.
	var left := exp(-metres/128.)*lerpf(.8, 1., smoothstep(0., 14., metres))*lerpf(1., .018, blackness)*(1.-.94*acts.murk)*(1.-.93*over)
	absorb.set_shader_parameter("path", lerpf(lerpf(1., .5, clearing), 16., acts.murk*acts.murk))
	for paint in [sea_sky,inscatter]:
		paint.set_shader_parameter("crown", TEAL[0].lerp(BLUE[0], deep))
		paint.set_shader_parameter("level", TEAL[1].lerp(BLUE[1], deep))
		paint.set_shader_parameter("abyss", TEAL[2].lerp(BLUE[2], deep))
		paint.set_shader_parameter("light", left)
		paint.set_shader_parameter("ripple", 0. if reduced else t)
	# Around the giant the water is at its clearest: he is 175 m away and has to be seen whole.
	inscatter.set_shader_parameter("scatter", (lerpf(.03, .0105, smoothstep(3., 24., metres))-.0056*smoothstep(50.,110.,metres))*lerpf(1.,.5,clearing))
	moon.light_color = Color(.42,.9,1.).lerp(Color(.3,.62,1.), deep)
	moon.light_energy = 1.9*left
	cam.environment.ambient_light_color = Color(.09,.34,.43).lerp(Color(.06,.2,.45), deep)
	cam.environment.ambient_light_energy = .3*left

## Hands and what they hold are lit by the flare's small second light (see flare.gd).
func _near(root: Node):
	for part in root.find_children("*","VisualInstance3D",true,false):
		if not part is Light3D:
			part.layers = Flare.NEAR_LAYER
			# The torch and the flare sit among the hands: their shadows would cut up the beam.
			if part is GeometryInstance3D: part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Take a new flare from the pouch and light it, if none is burning and the pouch is not empty.
## The lighting takes about two seconds (see _strike); the flare is held in the left hand.
func light_flare() -> bool:
	if (flare and flare.lit()) or striking >= 0. or flares_left <= 0: return false
	if flare: drop_flare()
	flares_left -= 1
	flare = Flare.new()
	flare.level = game.sfx.sfx_vol if game else 1.
	flare_hand.add_child(flare)
	# In the fist: the stick runs across the palm and the head stands out past the thumb.
	flare.transform = Transform3D(Basis(Vector3.UP, Vector3.RIGHT, Vector3.BACK*-1.), GRIP+Vector3(.045,0,0))
	striking = 0.
	releasing = -1.
	_strike(0.)
	return true

## Let the flare go: it sinks, still burning, and lights what lies below.
func drop_flare():
	if flare == null: return
	if striking >= 0.: _end_strike()
	flare.drop(velocity)
	dropped.append(flare)
	flare = null
	releasing = 0.

## Where the left hand holds the flare, in camera space: low at the left, head up and away.
func _hold_pose(out: float) -> Transform3D:
	var thumb := Vector3(.25,.82,-.5).normalized()
	var fingers := (Vector3(.62,-.05,-.75)-thumb*Vector3(.62,-.05,-.75).dot(thumb)).normalized()
	var b := Basis(thumb, (-fingers).cross(thumb), -fingers)
	var near := Vector3(-.14,-.21,-.42)
	var far := Vector3(-.3,-.25,-.58)
	return Transform3D(b, near.lerp(far, out))

func _ease(a: float, b: float, s: float) -> float:
	return smoothstep(a, b, s)

## Lighting, s seconds in. 0-.45 the flare comes up; .3-.6 the right hand takes the cap;
## .6-.85 twists it; .85-1 pulls it off; 1-1.2 turns it over; 1.25-1.45 the first stroke only
## sparks; 1.55-1.75 the second catches; then the right hand lets the cap go and the left arm
## carries the burning flare out to arm's length.
func _strike(s: float):
	var rise := _ease(0., .45, s)
	var hold := _hold_pose(_ease(1.9, 2.6, s))
	var low := Transform3D(hold.basis, Vector3(-.36,-.78,-.3))
	var at := low.interpolate_with(hold, rise)
	flare_hand.visible = true
	flare_hand.fold(FIST[0], FIST[1])
	flare_hand.reach(at, Vector3(-.19,-.2,.04), Vector3(-1,-.45,0))
	if flare == null: return
	# Flare frame in camera space: its +Y is the stick axis, the head at +.16.
	var f := at*flare.transform
	var axis := f.basis.y.normalized()
	var top := f*Vector3(0,.165,0)
	var across := axis.cross(Vector3.BACK).normalized()
	var twist := 1.25*_ease(.6, .85, s)
	var lift := .055*(_ease(.85, 1., s)-_ease(1.1, 1.22, s))
	var flip := PI*_ease(1., 1.2, s)
	var stroke := 0.
	for w in [[1.25,1.45],[1.55,1.75]]:
		var k := clampf((s-w[0])/(w[1]-w[0]), 0., 1.)
		if k > 0. and k < 1.: stroke = sin(PI*k)
	var sweep := 0.
	if s > 1.2 and s < 1.8:
		var k1 := clampf((s-1.25)/.2, 0., 1.)
		var k2 := clampf((s-1.55)/.2, 0., 1.)
		sweep = (k2 if s >= 1.5 else k1)*2.-1.
	var palm_up := Basis(axis.cross(across).normalized(), axis, -axis.cross(axis.cross(across)).normalized()).orthonormalized()
	var grip_basis := Basis(axis, twist)*palm_up
	var hand_at := top+axis*(.03+lift) + across*(.075*sweep*_ease(1.2,1.25,s)) - axis*.012*stroke
	var away := _ease(1.8, 2.25, s)
	hand_at = hand_at.lerp(Vector3(.34,-.8,-.25), away)
	var reach_in := _ease(.3, .6, s)
	hand_at = Vector3(.34,-.8,-.25).lerp(hand_at, reach_in)
	strike_hand.visible = reach_in > .01 and away < .99
	strike_hand.fold(.62, .55)
	strike_hand.reach(Transform3D(grip_basis, hand_at), Vector3(.19,-.2,.04), Vector3(1,-.45,0))
	# The cap rides on the head, then in the right hand, then is let go to sink away.
	if flare.cap.get_parent() == flare and s >= .85:
		var keep := flare.cap.global_transform
		flare.remove_child(flare.cap)
		strike_hand.add_child(flare.cap)
		flare.cap.global_transform = keep
		flare.cap.set_meta("held", flare.cap.transform)
	if flare.cap.get_parent() == strike_hand:
		# Turned over in the fingers so its rough top faces the striker.
		var held: Transform3D = flare.cap.get_meta("held")
		flare.cap.transform = Transform3D(held.basis*Basis(Vector3.RIGHT, flip), held.origin)
	if flare.cap.get_parent() == flare:
		flare.cap.rotation.y = twist
	if flare.cap.get_parent() == strike_hand and s >= 1.85:
		var keep := flare.cap.global_transform
		strike_hand.remove_child(flare.cap)
		_world().add_child(flare.cap)
		flare.cap.global_transform = keep
		loose_caps.append([flare.cap, velocity*.4+Vector3(0,-.1,0), 0.])

func _hush_flares(on: bool):
	for f in dropped+([flare] if flare else []):
		for p in f.find_children("*","AudioStreamPlayer3D",false,false): p.stream_paused = on

func _world() -> Node3D:
	return world

func _end_strike():
	striking = -1.
	strike_hand.hide()
	if flare and flare.cap.get_parent() != flare and is_instance_valid(flare.cap) and flare.cap.get_parent() == strike_hand:
		strike_hand.remove_child(flare.cap)
		flare.cap.queue_free()

func _music(dt: float):
	if exiting>=0:
		super(dt)
	else:
		_music_level(1.-smoothstep(.45,6.6,elapsed) if scene=="Shop" else 0.)

func _voice(words: String):
	return Color("ffce9b") if words.begins_with("June") else Color("edf5ff")

func _frame(dt: float):
	if exiting>=0:
		hint.hide()
		soundscape.mix_room(dt,false,false,0)
		return
	elapsed += dt
	var u := elapsed
	soundscape.anomaly(u if scene=="Opening" and not mild else -1.,game.sfx.sfx_vol)
	fx.set_shader_parameter("clock",0. if reduced else t)
	soundscape.ears = cam
	soundscape.depth = -cam.position.y
	soundscape.mix_room(dt,scene=="Dive",scene=="Ending" and u<4,game.sfx.sfx_vol*(smoothstep(.1,6,u) if scene=="Shop" else 1.))
	hint.text = ""
	if scene=="Shop":
		hint.position.y = 86
		hint.text = "June    Dad? Dad, wake up!" if u<2.4 else ("Pip    What's going on...?" if u<4.7 else "Pip    Is that June?")
		veil.modulate.a = smoothstep(5.9,7.2,u)
		if u>=7.25: _change("Opening")
	elif scene=="Dive":
		_swim(dt)
	else:
		_film(u)

func _film(u: float):
	var end := scene=="Ending"
	while next_line<script_lines.size() and u>=script_lines[next_line][0]:
		var beat = script_lines[next_line]
		caption.text = (beat[1]+"   " if beat[1]!="" else "")+beat[2]
		next_line += 1
	var doll = world.june
	world.silhouette.visible = not end and u<1.87 and not mild
	doll.visible = not world.silhouette.visible
	var run := 1.-smoothstep(2.7,5.3,u) if end else smoothstep(83.3,86.1,u)
	doll.position = Vector3(1.18*run,.063+run*.038*absf(sin(12*u)),-.43-1.02*run)
	doll.rotation.y = -.59*run if end else 2.58*smoothstep(82.6,83.5,u)
	var down := pulse(u,21,25) if end else pulse(u,16,23)+pulse(u,59,64)+pulse(u,39,45)
	var nod := sin(5*u)*(pulse(u,28,30.5)+pulse(u,53,56)) if not end else 0.
	doll.pose(u,down,nod,run,caption.text.begins_with("June"))
	var watch := 0. if end or reduced else pulse(u,5.9,10.6)
	var window := 0. if end or reduced else pulse(u,25.5,30.)+smoothstep(84,88,u)
	var angle := 0. if reduced else .012*sin(u*.85)
	cam.position = Vector3(0,1.12+angle,.87).lerp(Vector3(.65,1.35,-.61),window)
	var target := Vector3(0,.98,-.43).lerp(world.clock.position,watch).lerp(Vector3(1.11,1.26,-2.2),window)
	cam.look_at(target)
	cam.rotate_object_local(Vector3.BACK,angle)
	if end:
		var give := pulse(u,19.8,24.5)
		_hand(give,true)
		doll.glove.visible = u>=23.4
		gift.visible = u<23.4
		fx.set_shader_parameter("blur",0. if reduced else smoothstep(31.,35.,u)*3.4)
		veil.modulate.a = 1.-smoothstep(0,.85,u)
		if u>35: leave(true)
	else:
		var blink := 1.-pulse(u,1.35,2.39,.42)
		fx.set_shader_parameter("lid",.76*smoothstep(.02,1.02,u)*(1. if reduced else blink))
		fx.set_shader_parameter("blur",0. if reduced else (1.-smoothstep(.55,5.1,u))*3.45)
		veil.modulate.a = smoothstep(97,99,u)
		if u>99: _change("Dive")

func pulse(u: float, a: float, b: float, ramp := .93) -> float:
	return smoothstep(a,a+ramp,u)*(1.-smoothstep(b-ramp,b,u))

## While the right hand is busy striking a flare, the mitten hand is tucked away.
func _striker_out() -> float:
	return 0. if striking < 0. else smoothstep(0.,.3,striking)*(1.-smoothstep(2.,2.5,striking))

func _hand(amount: float, holding: bool):
	amount *= 1.-_striker_out()
	arm.visible = amount>.01
	if not arm.visible: return
	gift.visible = holding
	var point := Vector3(.28,-.52,-.28).lerp(Vector3(.103,-.124,-.53),amount)
	arm.fold(.48 if holding else .14,.33)
	arm.reach(Transform3D(Basis.from_euler(Vector3(.2,.12,-.87)),point),Vector3(.19,-.20,.04),Vector3(1,-.45,0))

func _drift(dt: float, swim: Vector3):
	var s := line_progress(cam.position)
	var along := (line_at(s+2.)-line_at(s)).normalized()
	var empty := false
	for reach in TIDE: empty = empty or (s>reach[0] and s<reach[1])
	var wanted := empty and not collected and swim.dot(along)>.35 and cam.position.distance_to(line_at(s))<14.
	# It takes hold and lets go over a few seconds, as moving water does.
	tide = move_toward(tide, 1.9 if wanted else 0., dt*(.45 if wanted else .6))
	if tide>0.: cam.position = _move(cam.position, along*tide*dt)

func _swim(dt: float):
	submerged += dt
	veil.modulate.a = 1.-smoothstep(0,.76,elapsed)
	cam_kit.still = reduced
	cam.rotation = cam_kit.steer(Vector3(pitch,yaw,0),velocity,dt)
	var dir := Vector3(axis(KEY_D,KEY_A),axis(KEY_SPACE,KEY_CTRL),axis(KEY_S,KEY_W))
	# Tests and recordings steer with this instead of the keys (same kick-and-glide rules).
	if autopilot != Vector3.ZERO: dir = autopilot
	var swim := (cam.basis*Vector3(dir.x,0,dir.z)+Vector3.UP*dir.y).normalized()
	# A calm diver on a line cruises at about 1.25 m/s: 644 m takes eight and a half minutes
	# swimming straight, about ten with stops to look.
	# Kick and glide: each fin kick pushes forward for a moment, then the body coasts and
	# water drag slowly takes the speed away. A new swim starts with a kick at once.
	if swim==Vector3.ZERO: kick = -1.
	else:
		if kick<0: kick = 0.
		kick += dt
		var phase := fmod(kick,KICK)/KICK
		thrust = sin(PI*clampf(phase/.42,0.,1.)) if phase<.42 else 0.
		velocity += swim*thrust*5.*dt
	if swim==Vector3.ZERO: thrust = 0.
	# Drag grows with speed, so a glide lasts a few seconds and never stops dead.
	velocity -= velocity*(.75+.25*velocity.length())*dt
	if collected: _reel(dt)
	if tidal: _drift(dt, swim)
	cam.position = _move(cam.position, velocity*dt)
	if collected and staring<0. and reel<line_len[9]-4.:
		staring = 0.
		soundscape.omen(6, game.sfx.sfx_vol, true)
	if staring>=0.: staring += dt
	if staring>=0. and staring<world.shark.STARE: world.shark.stare(cam.position, staring)
	else: world.shark.pass_at(crossing)
	var pos := world.shark.keep_clear(cam.position)
	# A loose tether to the line: room to explore every stage, not to swim off forever.
	pos.y = clampf(pos.y,-240,-1.42)
	pos.z = clampf(pos.z,-640,20)
	pos.x = clampf(pos.x,-180,180)
	cam.position = pos
	reached = maxf(reached, line_progress(pos))
	_acts(dt)
	_flares(dt)
	_lamp_pose(dt, striking>=0. or collected or pos.distance_to(DROP)<2.9)
	var depth := smoothstep(0,43,-pos.y)
	blackness = move_toward(blackness, 1. if black else 0., dt*.7)
	torch.light_energy = lerpf(.5,1.,smoothstep(1.,12.,pos.distance_to(DROP)))*torch_power*lerpf(1.,1.9,blackness)*lerpf(1.,lerpf(1.6,2.8,blackness),clearing)
	# The giant stands 175 m off: in the clear water round him the flashlight reaches that far.
	torch.spot_range = lerpf(110.,420.,clearing)
	torch.shadow_enabled = clearing <= 0.    # its shadow map breaks into patches at that distance
	torch.spot_angle = lerpf(31.,28.,blackness)
	spill.light_energy = lerpf(.22,.12,blackness)
	beam_paint.set_shader_parameter("aim", Vector3(0,0,-1))
	beam_paint.set_shader_parameter("power", lerpf(.7,1.,blackness)*lerpf(.75,1.25,smoothstep(10.,150.,-pos.y)))
	beam_paint.set_shader_parameter("clock", 0. if reduced else t)
	if world.eye.visible and world.eye.watch(pos, lamp_on, dt):
		soundscape.omen(6, game.sfx.sfx_vol, true)
		soundscape.lid(game.sfx.sfx_vol)
	_water(-pos.y)
	# Centred on the lens: a flake drawn at an emitter's own centre falls behind the near plane
	# instead of hanging in the middle of the picture (tests showed a fixed bright dot there).
	world.snow.global_position = cam.global_position
	world.dust.global_position = cam.global_position
	var beacon := int(game.menus.bodycam.get("beacon",0))
	world.strobe(elapsed,1 if beacon==0 and (reduced or not game.menus.flashes_ok) else beacon)
	fx.set_shader_parameter("depth",depth)
	# The whale overtakes on the open side while the diver is between the ship and the rig.
	if acts.now=="whale" and world.life.whale_s < 0.: world.life.pass_by(game.sfx.sfx_vol)
	if acts.now!="whale" and acts.murk>.95: world.life.whale.hide()
	_above(dt)
	world.life.step(dt)
	if crossing<0 and acts.now=="shark": crossing = 14.     # already on its way in, still out of sight
	if crossing>=0: crossing+=dt
	if collected: _reveal(4,Vector3.ZERO,15.)
	if crossing>=0 and crossing<world.shark.STRAIGHT/world.shark.SPEED:
		_reveal(0,world.shark.position+Vector3(clampf(pos.x-world.shark.position.x,-60,60),0,0),100.)
	if depth>.68:
		_reveal(1,DROP+Vector3(-9,4,-6),25.)
		_reveal(2,DROP+Vector3(8,-1,-6),18.)
		_reveal(3,DROP+Vector3(0,1,-13),17.)
	for giant in world.giants: giant.fold(.34+.08*sin(elapsed*.23),.21,.84)
	var distance := pos.distance_to(BOAT if collected else DROP)
	_hand(.57 if collected else smoothstep(0,1,1.-distance/2.9),collected)
	if distance<(3.4 if collected else 2.25):
		offer("Climb aboard" if collected else "Take June's mitten")
	elif guide:
		hint.position.y = 24
		# Point along the line a few metres ahead, so the guide leads past each stage in turn.
		var goal: Vector3 = line_at(reel-8.) if collected else (DROP if distance<14. else line_at(reached+10.))
		var local := cam.to_local(goal).normalized()
		var where := "Behind" if local.z>0 else ("Left" if local.x<-.26 else ("Right" if local.x>.26 else "Ahead"))
		if absf(local.y)>.24: where += "  /  "+("above" if local.y>0 else "below")
		var left_m: float = reel if collected else line_len[-1]-reached
		hint.text = "%s    %s    %d m"%["Boat" if collected else ("Mitten" if distance<14. else "Line"),where,ceili(left_m)]
		if not collected and not (flare and flare.lit()):
			hint.text += "\nT  flashlight %s    "%("off" if lamp_on else "on")+("F  red flare  (%d left)"%flares_left if flares_left>0 else "No flares left")
		if elapsed<14:
			hint.text += "\nWASD swim   Space rise   Ctrl dive   T flashlight   F red flare   G drop flare   N black water   H guide   P pause"

## Arc length along the shot line of the point nearest to p.
func line_progress(p: Vector3) -> float:
	var best := 1e9
	var at := 0.
	for i in range(1, Set3D.LINE.size()):
		var a: Vector3 = Set3D.LINE[i-1]
		var b: Vector3 = Set3D.LINE[i]
		var ab := b-a
		var u := clampf((p-a).dot(ab)/ab.length_squared(), 0., 1.)
		var d := p.distance_to(a+ab*u)
		if d < best:
			best = d
			at = line_len[i-1]+ab.length()*u
	return at

## The point s metres along the shot line.
func line_at(s: float) -> Vector3:
	s = clampf(s, 0., line_len[-1])
	for i in range(1, Set3D.LINE.size()):
		if s <= line_len[i]:
			return Set3D.LINE[i-1].lerp(Set3D.LINE[i], (s-line_len[i-1])/(line_len[i]-line_len[i-1]))
	return Set3D.LINE[-1]

## Swim without passing into anything: sweep the diver's body along the motion and slide along
## whatever it meets, as a body does along a hull.
func _move(from: Vector3, motion: Vector3) -> Vector3:
	var space := cam.get_world_3d().direct_space_state
	if space == null or motion.length() < .00001: return from+motion
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = body
	var pos := from
	for i in 3:
		q.transform = Transform3D(Basis.IDENTITY, pos)
		q.motion = motion
		var hit := space.cast_motion(q)
		if hit.is_empty() or hit[0] >= 1.:
			pos += motion
			break
		pos += motion*hit[0]
		q.transform = Transform3D(Basis.IDENTITY, pos+motion*hit[1])
		q.motion = Vector3.ZERO
		var rest := space.get_rest_info(q)
		if rest.is_empty(): break
		var n: Vector3 = rest.normal
		motion = motion*(1.-hit[0])
		motion -= n*motion.dot(n)
		velocity -= n*minf(velocity.dot(n), 0.)
	# Sliding along a concave hull can let the body creep in a little: push it back out.
	q.motion = Vector3.ZERO
	for i in 4:
		q.transform = Transform3D(Basis.IDENTITY, pos)
		var touch := space.get_rest_info(q)
		if touch.is_empty(): break
		var n: Vector3 = touch.normal
		var gap: float = (pos-touch.point).dot(n)
		pos += n*maxf(body.radius-gap+.01, .01)
	return pos

## Which single thing is out there now, how far the light has got over it, and what is heard as it
## changes. The shark keeps its stretch until it has gone by, and the face has the water to itself.
var quake := 0.
var clearing := 0.
## The middle of the closed fist in the hand's own space, measured from the finger joints: a 4 cm
## stick here touches the palm, all four fingers and the thumb. FIST is how far they close on it.
const GRIP := Vector3(0,-.034,-.029)
const FIST := [.62,.82]
var lamp_glow := OmniLight3D.new()
func _acts(dt: float):
	var s := reel if collected else line_progress(cam.position)
	var want: String = acts.act_at(s, collected)
	if staring>=0. and staring<world.shark.STARE: want = "face"
	elif acts.now=="shark" and crossing<66. and s>470. and s<556.: want = "shark"
	var light: float = acts.wanted_light(s, collected)
	# Animals come to him, so their light follows them and not the line.
	match acts.now:
		"face":
			light = smoothstep(5.,14.,staring)
			_animal_box(world.shark.position, world.shark.position+world.shark.basis.x*world.shark.LENGTH*.5)
		"shark":
			light = smoothstep(24.,38.,crossing)
			_animal_box(world.shark.position, world.shark.position+world.shark.basis.x*world.shark.LENGTH*.5)
		"whale":
			light = 1.-smoothstep(42.,85.,cam.position.distance_to(world.life.whale.position))
			_animal_box(world.life.whale.position, world.life.whale.position+world.life.whale.basis.x*31.)
	var loud: float = game.sfx.sfx_vol*(.6 if mild else 1.)
	match acts.step(want, light, dt):
		"gone":
			soundscape.boom(loud)
			quake = 1.
		"dark": soundscape.cave(loud)
		"shown":
			var note: int = acts.note_of(acts.now)
			if note>0: soundscape.omen(note, loud, true)
	# The blow is felt: the picture shudders as it lands (1.1 s into the sound) and dies away.
	quake = move_toward(quake, 0., dt*.3)
	var hit := quake*quake*smoothstep(0.,.25,1.-quake)*(0. if reduced or mild else 1.)
	cam.h_offset = .020*hit*sin(t*41.)
	cam.v_offset = .026*hit*sin(t*33.+1.)
	clearing = move_toward(clearing, 1. if acts.now=="giant" else 0., dt*.25)
	var edge: Array = acts.light_front(cam.position)
	absorb.set_shader_parameter("front", edge[0])
	absorb.set_shader_parameter("soft", edge[1])
	absorb.set_shader_parameter("ragged", edge[2])
	inscatter.set_shader_parameter("veil", smoothstep(0.,1.,acts.veil))
	world.rush.global_position = cam.global_position+Vector3(0,-4,-6)
	world.rush.speed_scale = 1.+1.6*acts.murk
	(world.rush.mesh.material as ShaderMaterial).set_shader_parameter("own", lerpf(.85,.22,blackness)*(1.-.5*acts.murk))

func _animal_box(at: Vector3, nose: Vector3):
	acts.box = AABB(nose,Vector3.ZERO).expand(at).grow(6.)

## The way up: Dad winches the line in at about 2.6 m/s; the diver is towed along it and can still
## look around and kick away from it a little.
func _reel(dt: float):
	# The winch never runs more than a few metres ahead of the diver on the line.
	reel = maxf(maxf(0., reel-2.6*dt), line_progress(cam.position)-7.)
	var goal := line_at(reel)
	var want := (goal-cam.position)*1.4
	velocity = velocity.lerp(want.limit_length(3.), 1.-exp(-dt*5.))

func _flares(dt: float):
	var gentle: bool = reduced or not game.menus.flashes_ok
	if striking >= 0.:
		var before := striking
		striking += dt
		if flare and flare.burn >= 0. and before < 1.63:
			# Lit some other way (a test bench or a debug entry): go straight to holding it.
			_end_strike()
		else:
			if flare and before < 1.33 and striking >= 1.33: flare.scrape(false)
			if flare and before < 1.63 and striking >= 1.63 and flare.burn < 0.: flare.scrape(true)
			_strike(striking)
			if striking >= 2.6: _end_strike()
	elif flare:
		flare_hand.visible = true
		flare_hand.fold(FIST[0], FIST[1])
		# The arm sways a little with each kick.
		var sway := Vector3(.01*sin(t*1.3), .012*sin(t*2.1), 0.)*(0. if reduced else 1.)
		var h := _hold_pose(1.)
		flare_hand.reach(Transform3D(h.basis, h.origin+sway), Vector3(-.19,-.2,.04), Vector3(-1,-.45,0))
	if flare:
		flare.gentle = gentle
		flare.update(dt)
		# Burnt out in his hand: he opens it and the dead casing sinks away.
		if flare.spent(): drop_flare()
	elif releasing >= 0.:
		releasing += dt
		var h := _hold_pose(1.)
		var down := Transform3D(h.basis, Vector3(-.36,-.8,-.3))
		flare_hand.fold(.2, .2)
		flare_hand.reach(h.interpolate_with(down, smoothstep(0., .6, releasing)), Vector3(-.19,-.2,.04), Vector3(-1,-.45,0))
		if releasing > .6:
			releasing = -1.
			flare_hand.hide()
	for f in dropped.duplicate():
		f.gentle = gentle
		f.update(dt)
		if f.cold() and f.burn > Flare.LIFE+Flare.FADE+Flare.COOL+8.:
			dropped.erase(f)
			f.queue_free()
	for c in loose_caps.duplicate():
		c[2] += dt
		c[1].y = move_toward(c[1].y, -.3, dt*.5)
		c[0].position += c[1]*dt
		c[0].rotation += Vector3(1.3,.4,.9)*dt
		if c[2] > 6.:
			loose_caps.erase(c)
			c[0].queue_free()

## A diving torch's beam: a smooth hot centre and a soft falloff, no reflector rings.
static func beam_pattern() -> Texture2D:
	var img := Image.create(128,128,false,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var d := (Vector2(x,y)-Vector2(63.5,63.5)).length()/64.
			# A modest hot centre on a broad, even shoulder: the centre no longer burns to white.
			var v := .4*exp(-d*d*7.)+.6*(1.-smoothstep(.3,1.,d))
			img.set_pixel(x,y,Color(v,v*.985,v*.955,1))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _reveal(index: int, at: Vector3, radius: float):
	if cam.position.distance_to(at)<radius and cam.is_position_in_frustum(at):
		soundscape.reveal(index,game.sfx.sfx_vol*(.48 if mild else 1.))

func axis(plus: int, minus: int) -> float:
	return float(Input.is_key_pressed(plus))-float(Input.is_key_pressed(minus))
