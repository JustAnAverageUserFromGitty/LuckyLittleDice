extends Node3D
class_name Flare
## A hand-held pyrotechnic marine flare, studied from real red hand flares (for example the
## Pains Wessex Mk8: about 60 s, roughly 15,000 cd, red). It carries its own oxidiser, so it keeps
## burning underwater: a hard, restless red light, a fierce stream of gas bubbles and a glowing
## cloud of combustion particles around the head. Red light dies within metres in seawater, so a
## flare shows a small, shifting pocket of the dark, never a beam. When dropped it sinks, still
## burning, and lights whatever lies below on its way down.
## It is lit the real way: the cap twists off, is turned over, and its rough face is struck across
## the striker on the head, like a match. A strike can fail and only throw sparks. Near the end
## of its 60 s the composition coughs and sputters, the light dips and dies, a last fizz, and a
## dark casing with a cooling ember is left. The stick's axis is the node's +Y; the head is up.
const LIFE := 60.
const IGNITE := 1.3
const FADE := 5.
const COOL := 6.             # the spent head glows a little longer, then goes dark
const STRIKE := preload("res://assets/dive/flare_strike.wav")
const CATCH := preload("res://assets/dive/flare_ignite.wav")
const ROAR := preload("res://assets/dive/flare_burn.wav")
const OUT := preload("res://assets/dive/flare_out.wav")

var light := OmniLight3D.new()
var head := MeshInstance3D.new()
var stick := MeshInstance3D.new()
var bubbles := CPUParticles3D.new()
var cloud := CPUParticles3D.new()
var burn := -1.
var gentle := false          # reduced flashing: a steadier flame
var sinking := false
var cap := MeshInstance3D.new()   # over the head until it is twisted off
var sparks := CPUParticles3D.new()
var roar := AudioStreamPlayer3D.new()
var level := 1.                   # sound effects volume, 0-1
var _out_played := false
var _flash := 0.                  # a strike's spark lights the hands for a moment
var drift := Vector3.ZERO
var spin := Vector3.ZERO
var _glow := StandardMaterial3D.new()
var _seed := randf()*100.
## The hand and stick sit 15 cm from the flame. Lit by the real light they would burn out to
## white and force the lens to close, hiding everything else, so they have their own small light
## (render layer 2) and the main light skips them.
const NEAR_LAYER := 2
var fill := OmniLight3D.new()
var _smoke := ShaderMaterial.new()
var _gas := ShaderMaterial.new()
static var smoke_tex: Texture2D
static var bubble_tex: Texture2D

static func _textures():
	if smoke_tex: return
	var noise := FastNoiseLite.new()
	noise.frequency = .035
	noise.fractal_octaves = 4
	var img := Image.create(96,96,false,Image.FORMAT_RGBA8)
	var ring := Image.create(48,48,false,Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			var r := (Vector2(x,y)-Vector2(47.5,47.5)).length()/48.
			var n := .5+.5*noise.get_noise_2d(x,y)
			var a := clampf(exp(-r*r*3.6)*(.35+1.3*n)-.08, 0., 1.)*(1.-smoothstep(.72,1.,r))
			img.set_pixel(x,y,Color(1,1,1,a))
	for y in 48:
		for x in 48:
			var q := (Vector2(x,y)-Vector2(23.5,23.5))/24.
			var r := q.length()
			# A gas bubble: a clear middle, a bright thin rim on the flame's side, one glint.
			var rim := smoothstep(.62,.84,r)*(1.-smoothstep(.86,.97,r))*(.35+.65*smoothstep(-.6,.9,q.y))
			var glint := 1.-smoothstep(.05,.17,(q-Vector2(-.3,-.34)).length())
			ring.set_pixel(x,y,Color(1,1,1,clampf(rim*.8+glint*.8+.05*(1.-smoothstep(.8,.92,r)),0.,1.)))
	img.generate_mipmaps()
	ring.generate_mipmaps()
	smoke_tex = ImageTexture.create_from_image(img)
	bubble_tex = ImageTexture.create_from_image(ring)

func _ramp(stops: Array) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(stops.map(func(s): return s[0]))
	g.colors = PackedColorArray(stops.map(func(s): return s[1]))
	return g

func _init():
	var tube := CylinderMesh.new()
	tube.top_radius = .019
	tube.bottom_radius = .021
	tube.height = .3
	tube.radial_segments = 10
	stick.mesh = tube
	var casing := StandardMaterial3D.new()
	casing.albedo_color = Color(.2,.035,.03)
	casing.roughness = .85
	stick.material_override = casing
	add_child(stick)
	var lid := CylinderMesh.new()
	lid.top_radius = .025
	lid.bottom_radius = .026
	lid.height = .045
	lid.radial_segments = 12
	cap.mesh = lid
	var plastic := StandardMaterial3D.new()
	plastic.albedo_color = Color(.06,.055,.05)
	plastic.roughness = .7
	cap.material_override = plastic
	cap.position = Vector3(0,.165,0)
	add_child(cap)
	var tip := SphereMesh.new()
	tip.radius = .026
	tip.height = .05
	head.mesh = tip
	_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glow.albedo_color = Color(1.,.86,.8)
	_glow.emission_enabled = true
	_glow.emission = Color(1.,.42,.3)
	head.material_override = _glow
	head.position = Vector3(0,.16,0)
	head.visible = false            # unlit: the cap covers a dull head
	add_child(head)
	light.position = head.position
	light.light_color = Color(1.,.24,.12)
	light.omni_range = 16.
	light.omni_attenuation = 1.25
	light.light_cull_mask = 0xFFFFF & ~NEAR_LAYER
	light.light_volumetric_fog_energy = .8
	light.light_specular = .35
	light.shadow_enabled = true
	light.shadow_bias = .08
	light.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
	light.light_energy = 0.
	add_child(light)
	fill.position = head.position+Vector3(0,.06,0)
	fill.light_color = Color(1.,.3,.17)
	fill.omni_range = 1.6
	fill.omni_attenuation = .7
	fill.light_cull_mask = NEAR_LAYER
	fill.light_volumetric_fog_energy = 0.
	fill.light_specular = .2
	fill.light_energy = 0.
	add_child(fill)
	for part in [stick, cap, head]:
		part.layers = NEAR_LAYER
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_textures()
	# Gas bubbles pour off the burning head and race up, wobbling, from fine to coin-sized.
	bubbles.local_coords = false
	bubbles.amount = 180
	bubbles.lifetime = 3.2
	bubbles.position = head.position
	bubbles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	bubbles.emission_sphere_radius = .02
	bubbles.direction = Vector3.UP
	bubbles.spread = 28.
	bubbles.initial_velocity_min = .5
	bubbles.initial_velocity_max = 1.4
	bubbles.gravity = Vector3(0,.9,0)
	bubbles.damping_min = .6
	bubbles.damping_max = 1.2
	bubbles.scale_amount_min = .3
	bubbles.scale_amount_max = 1.7
	bubbles.angle_max = 25.
	bubbles.color_ramp = _ramp([[0.,Color(1.5,.62,.42,.75)],[.12,Color(.75,.22,.13,.6)],[.45,Color(.2,.05,.035,.45)],[1.,Color(.03,.012,.012,0.)]])
	var b := QuadMesh.new()
	b.size = Vector2(.0125,.0125)
	_gas.shader = preload("res://scripts/rooms/dive/puff.gdshader")
	_gas.set_shader_parameter("shape", bubble_tex)
	_gas.set_shader_parameter("soft", false)
	b.material = _gas
	bubbles.mesh = b
	bubbles.emitting = false
	add_child(bubbles)
	# The milky cloud of burnt particles that hangs and drifts around the flame, lit from inside.
	cloud.local_coords = false
	cloud.amount = 90
	cloud.lifetime = 5.
	cloud.position = head.position
	cloud.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	cloud.emission_sphere_radius = .05
	cloud.direction = Vector3(0,1,0)
	cloud.spread = 70.
	cloud.initial_velocity_min = .05
	cloud.initial_velocity_max = .25
	cloud.gravity = Vector3(.02,.06,.01)
	cloud.scale_amount_min = .6
	cloud.scale_amount_max = 2.2
	cloud.angle_min = -180.
	cloud.angle_max = 180.
	cloud.angular_velocity_min = -12.
	cloud.angular_velocity_max = 12.
	var grow := Curve.new()
	grow.max_value = 2.
	grow.add_point(Vector2(0.,.3))
	grow.add_point(Vector2(.25,.9))
	grow.add_point(Vector2(1.,2.))
	cloud.scale_amount_curve = grow
	cloud.color_ramp = _ramp([[0.,Color(1.,.42,.26,0.)],[.05,Color(.9,.3,.18,.1)],[.2,Color(.5,.12,.07,.08)],[.55,Color(.16,.035,.024,.07)],[1.,Color(.03,.01,.01,0.)]])
	var puff := QuadMesh.new()
	puff.size = Vector2(.15,.15)
	_smoke.shader = preload("res://scripts/rooms/dive/puff.gdshader")
	_smoke.set_shader_parameter("shape", smoke_tex)
	puff.material = _smoke
	cloud.mesh = puff
	cloud.emitting = false
	add_child(cloud)
	# Sparks thrown off the striker: hot orange points that die within a few centimetres.
	sparks.local_coords = false
	sparks.one_shot = true
	sparks.emitting = false
	sparks.amount = 26
	sparks.lifetime = .3
	sparks.explosiveness = .9
	sparks.position = head.position+Vector3(0,.02,0)
	sparks.direction = Vector3(1,.6,0)
	sparks.spread = 70.
	sparks.initial_velocity_min = .4
	sparks.initial_velocity_max = 1.6
	sparks.damping_min = 3.
	sparks.damping_max = 6.
	sparks.gravity = Vector3.ZERO
	sparks.scale_amount_min = .4
	sparks.scale_amount_max = 1.
	var dot := SphereMesh.new()
	dot.radius = .0025
	dot.height = .005
	dot.radial_segments = 4
	dot.rings = 2
	var hot := StandardMaterial3D.new()
	hot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hot.albedo_color = Color(1.,.75,.4)
	dot.material = hot
	sparks.mesh = dot
	add_child(sparks)
	var loop = ROAR
	if loop is AudioStreamWAV and loop.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
		loop.loop_begin = 0
		loop.loop_end = int(loop.get_length()*loop.mix_rate)
	roar.stream = loop
	roar.position = head.position
	roar.unit_size = 2.
	add_child(roar)

func ignite():
	burn = 0.
	visible = true
	cap.visible = false

## One stroke of the cap across the striker. Sparks either way; only a good stroke lights it.
func scrape(catches: bool):
	_sound(STRIKE, -9., randf_range(.92,1.08))
	sparks.amount = 34 if catches else 14
	_flash = .14
	sparks.restart()
	sparks.emitting = true
	if catches:
		_sound(CATCH, -6.)
		ignite()

func _sound(stream: AudioStream, db: float, pitch := 1.):
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.position = head.position
	p.volume_db = db+linear_to_db(maxf(level,.0001))
	p.pitch_scale = pitch
	p.unit_size = 2.
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

func lit() -> bool:
	return burn >= 0. and burn < LIFE

func spent() -> bool:
	return burn >= LIFE+FADE

## A spent flare is dark and cold: nothing left to show or hear.
func cold() -> bool:
	return burn >= LIFE+FADE+COOL

## Let go of it: it keeps its place in the world and sinks, still burning.
func drop(velocity: Vector3):
	var at := global_transform
	var parent := get_parent()
	var world := parent
	while world and not (world is Node3D and world.get_parent() is SubViewport):
		world = world.get_parent()
	parent.remove_child(self)
	(world if world else parent).add_child(self)
	global_transform = at
	sinking = true
	drift = velocity*.4+Vector3(randf_range(-.08,.08),0,randf_range(-.08,.08))
	spin = Vector3(randf_range(-.6,.6),randf_range(-.4,.4),randf_range(-.6,.6))

func update(dt: float) -> void:
	if _flash > 0.:
		_flash = maxf(0., _flash-dt)
		if burn < 0.:
			light.light_energy = 2.2*_flash/.14*(.6+.4*randf())
			light.omni_range = 2.5
			fill.light_energy = .5*_flash/.14
	if burn < 0.: return
	burn += dt
	if sinking:
		# Dense casing: it sinks at about half a metre a second, tumbling a little.
		drift.y = move_toward(drift.y, -.55, dt*.8)
		drift.x = move_toward(drift.x, 0., dt*.3)
		drift.z = move_toward(drift.z, 0., dt*.3)
		position += drift*dt
		rotation += spin*dt
	var strength := smoothstep(0., IGNITE, burn)*(1.-smoothstep(LIFE-FADE*.4, LIFE+FADE, burn))
	# A pyrotechnic flame is never still: fast sputter on a slower breathing, with brief dips.
	var t := burn+_seed
	var flicker := 1.
	var dying := smoothstep(LIFE-9., LIFE, burn)
	if gentle:
		flicker = .92+.08*sin(t*3.1)
	else:
		flicker = .78+.12*sin(t*23.)*sin(t*7.3+1.)+.1*sin(t*41.+2.)
		if fmod(t*1.7, 5.3) < .06: flicker *= .55
		# The last of the composition: the flame coughs, drops to an ember and catches again.
		if dying > 0. and fmod(t*(2.1+3.*dying), 1.) < .18+.3*dying: flicker *= 1.-.75*dying
	# A real hand flare underwater lights about 10-12 m of nearby structure, fading fast (its
	# red is what seawater absorbs first). Past that, everything stays a guess.
	var e := 6.*strength*flicker
	light.light_energy = e
	light.omni_range = 6.+8.*strength
	fill.light_energy = .75*strength*flicker
	_smoke.set_shader_parameter("lit", strength*flicker)
	_gas.set_shader_parameter("lit", strength*flicker)
	_glow.emission_energy_multiplier = 5.*strength*flicker
	# Once out, the head is a dull ember for a few seconds and then just a dark tip.
	var ember := (1.-smoothstep(LIFE+FADE*.6, LIFE+FADE+COOL, burn))*float(burn > LIFE)
	_glow.emission_energy_multiplier = maxf(_glow.emission_energy_multiplier, .5*ember)
	_glow.albedo_color = Color(1.,.86,.8).lerp(Color(.08,.03,.025), smoothstep(LIFE, LIFE+FADE+COOL, burn))
	head.visible = strength > .02 or burn > LIFE
	bubbles.emitting = strength > .05
	cloud.emitting = strength > .2
	# The roar follows the flame, and the last fizz plays as it fails.
	if strength > .05 and not roar.playing and burn < LIFE: roar.play(randf()*3.)
	roar.volume_db = linear_to_db(maxf(.0001, level*strength*(.55+.45*flicker)))-6.
	if burn > LIFE-2.6 and not _out_played:
		_out_played = true
		_sound(OUT, -5.)
	if burn > LIFE+.4: roar.stop()
