extends Node3D
## M032 weather around the father's boat: a gale over open sea, at night. Steep swells roll in, the
## boat climbs and falls on them, and now and then one breaks against the hull.
##
## The boat, its people and the camera stay still in the stage's frame. This node holds
## everything outside the boat (the sea to the horizon and the falling rain) and is moved by the
## inverse of the boat's motion. Through the lens that is the boat rolling, pitching and heaving
## on the sea. Its motion is read off the waves themselves (height()), the same sum the surface
## shader draws, so it heaves and heels with the water the player can see.
const RAIN := preload("res://scripts/cinema/rain.gdshader")
const SPRAY := preload("res://scripts/cinema/spray.gdshader")
const SEA_LEVEL := -.45
const MURK := Color("070f17")              # what the rain closes down to
const FALL := Vector3(.36, -1, .5)         # rain driven before the wind
## Wave length and height factor in metres, then direction. Steep, short and crossing: a gale
## sea of roughly three metres from trough to crest.
const SWELL := [[34., 1.3, .5, .87], [21., .78, .72, .69], [13., .42, .2, .98], [7.4, .2, .86, .5], [4.4, .1, -.1, 1.], [2.6, .05, .9, .42]]
const PIVOT := Vector3(0, -.2, -3.3)       # roughly the boat's centre of roll, at the waterline

var sea := MeshInstance3D.new()
var rain := GPUParticles3D.new()
var rain_paint := ShaderMaterial.new()
var outside_sound := AudioStreamPlayer.new()
var roof_sound := AudioStreamPlayer.new()
var gale_sound := AudioStreamPlayer.new()
var roll := 0.
var pitch := 0.
var heave := 0.
var calm := 1.                            # 1 normal, lower in reduced-motion mode
var clock := 0.
var waves: PackedVector4Array = []
var speeds: PackedFloat32Array = []
var spray: Array[GPUParticles3D] = []
var burst := 0.                           # 1 as a sea breaks on the hull, then dying away
var slammed := Callable()                 # called with the strength of each blow
var _last_rise := 0.
var _next_slam := 4.
var level := 1.
var drowned := 0.                         # 1 with his ears under water: the gale is only felt

## The boat frame gets the spray emitters (spray); this node holds the sea and rain.
func setup(sea_paint: ShaderMaterial, sfx_level: float):
	level = sfx_level
	for w in SWELL:
		var k: float = TAU/w[0]
		var d := Vector2(w[2], w[3]).normalized()
		waves.append(Vector4(d.x, d.y, k, w[1]))
		speeds.append(sqrt(9.81*k))
	sea_paint.set_shader_parameter("waves", waves)
	sea_paint.set_shader_parameter("speeds", speeds)
	sea_paint.set_shader_parameter("murk", MURK)
	sea.mesh = _sheet()
	sea.custom_aabb = AABB(Vector3(-900, -8, -900), Vector3(1800, 16, 1800))
	sea.material_override = sea_paint
	sea.position.y = SEA_LEVEL
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sea)
	# Heavy rain: about 18,000 streaks in an 18 m box that follows the camera.
	rain.amount = 18000
	rain.lifetime = 1.15
	rain.preprocess = 1.2
	rain.local_coords = false
	rain.fixed_fps = 0
	rain.visibility_aabb = AABB(Vector3(-11, -14, -11), Vector3(22, 26, 22))
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(9, 1.5, 9)
	motion.direction = FALL
	motion.spread = 2.
	motion.initial_velocity_min = 11.
	motion.initial_velocity_max = 14.
	motion.gravity = Vector3(0, -2, 0)
	rain.process_material = motion
	var streak := QuadMesh.new()
	streak.size = Vector2(1, 1)
	rain_paint.shader = RAIN
	streak.material = rain_paint
	rain.draw_pass_1 = streak
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)
	# Spray off the windward side and the stern, thickest when a sea breaks there.
	for line in [[Vector3(0, .05, -8.75), Vector3(2.8, .1, .1)], [Vector3(-3.2, .05, -5.6), Vector3(.1, .1, 2.9)]]:
		var puffs := GPUParticles3D.new()
		puffs.amount = 420
		puffs.lifetime = 1.25
		puffs.local_coords = false
		puffs.position = line[0]
		puffs.visibility_aabb = AABB(Vector3(-9, -5, -9), Vector3(18, 12, 18))
		var m := ParticleProcessMaterial.new()
		m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		m.emission_box_extents = line[1]
		m.direction = Vector3(.3, 1, .35)
		m.spread = 24.
		m.initial_velocity_min = 2.
		m.initial_velocity_max = 5.6
		m.gravity = Vector3(2.4, -7.5, 3.4)
		puffs.process_material = m
		var quad := QuadMesh.new()
		var paint := ShaderMaterial.new()
		paint.shader = SPRAY
		quad.material = paint
		puffs.draw_pass_1 = quad
		puffs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		puffs.amount_ratio = .05
		spray.append(puffs)
	for pair in [[outside_sound, "rain_outside"], [roof_sound, "rain_roof"], [gale_sound, "gale"]]:
		var player: AudioStreamPlayer = pair[0]
		player.stream = _loop(load("res://assets/m032/" + pair[1] + ".wav"))
		player.volume_db = -80.
		add_child(player)
		player.play()

static func _loop(stream: AudioStream) -> AudioStream:
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
	return stream

## A round sheet of water: fine around the boat, coarser towards the murk.
static func _sheet() -> ArrayMesh:
	const RINGS := 132
	const SPOKES := 168
	var verts := PackedVector3Array([Vector3.ZERO])
	var index := PackedInt32Array()
	var radius := 0.
	for i in RINGS:
		radius += .16*pow(1.045, i)
		for j in SPOKES:
			var a := TAU*(j+.5*(i%2))/SPOKES
			verts.append(Vector3(cos(a)*radius, 0, sin(a)*radius))
	for j in SPOKES: index.append_array([0, 1+j, 1+(j+1)%SPOKES])
	for i in RINGS-1:
		var a := 1+i*SPOKES
		var b := a+SPOKES
		for j in SPOKES:
			var k := (j+1)%SPOKES
			index.append_array([a+j, b+j, b+k, a+j, b+k, a+k])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

## Height of the open sea above its mean, in the sea's own frame. Mirrors swell() in the shader.
func height(p: Vector2, t: float, count := 6) -> float:
	var h := 0.
	for i in count:
		var w := waves[i]
		h += w.w*2.*(exp(sin(w.z*(w.x*p.x+w.y*p.y)-speeds[i]*t+i*1.7)-1.)-.466)
	return h*calm

## A 40 ft hull averages the water under it: the big swells lift and heel it, ripples do not.
func boat_motion(t: float) -> Transform3D:
	var bow := height(Vector2(0, 2.4), t, 4)
	var stern := height(Vector2(0, -9.), t, 4)
	var left := height(Vector2(-3.4, -3.3), t, 4)
	var right := height(Vector2(3.4, -3.3), t, 4)
	heave = .85*(bow+stern+left+right)*.25
	roll = .25*tanh(.8*(right-left)/6.8/.25)
	pitch = .17*tanh(-.72*(bow-stern)/11.4/.17)
	var b := Basis.from_euler(Vector3(pitch, 0, roll))
	return Transform3D(Basis.IDENTITY, PIVOT + Vector3(0, heave, 0)) * Transform3D(b, Vector3.ZERO) * Transform3D(Basis.IDENTITY, -PIVOT)

## Call every frame. inside: 0 on deck, 1 in the cabin. cam: the father's eye (stage frame).
func step(t: float, cam: Camera3D, inside: float, paused: bool):
	var boat := boat_motion(t)
	transform = boat.affine_inverse()
	sea.material_override.set_shader_parameter("calm", calm)
	_strike(t, paused)
	# Keep the rain box above the camera, in the falling (outside) frame.
	rain.global_position = cam.global_position + Vector3(-2., 6., -2.8)
	rain.speed_scale = 0. if paused else 1.
	rain_paint.set_shader_parameter("fall", (global_transform.basis*FALL).normalized())
	var sea_up := global_transform.basis.y.normalized()
	var sea_at := global_transform * Vector3(0, SEA_LEVEL-1.6, 0)
	rain_paint.set_shader_parameter("sea_normal", sea_up)
	rain_paint.set_shader_parameter("sea_point", sea_at)
	# Inside: the roof drums and the sea outside is dulled. On deck: the downpour itself.
	var g := level*(1.-.93*drowned)
	outside_sound.volume_db = linear_to_db(maxf(.0001, g * lerpf(.72, .13, inside)))
	roof_sound.volume_db = linear_to_db(maxf(.0001, g * lerpf(.12, .7, inside)))
	gale_sound.volume_db = linear_to_db(maxf(.0001, g * lerpf(.95, .24, inside) * lerpf(.6, 1., calm)))
	gale_sound.stream_paused = paused
	outside_sound.stream_paused = paused
	roof_sound.stream_paused = paused

## A sea breaks on the hull when water climbs fast against the windward quarter.
func _strike(t: float, paused: bool):
	var dt := clampf(t-clock, 0., .1)
	clock = t
	var rise := surface(Vector3(-4.4, 0, -10.), t)-SEA_LEVEL
	var speed := (rise-_last_rise)/dt if dt > .0001 else 0.
	_last_rise = rise
	burst *= exp(-dt*2.1)
	if not paused and t > _next_slam and rise > .3 and speed > .8:
		burst = clampf(.45+.25*speed, .5, 1.)
		_next_slam = t+3.4
		if slammed.is_valid(): slammed.call(burst*calm)
	for puffs in spray:
		puffs.amount_ratio = clampf(.05+.95*burst, .02, 1.)*lerpf(.4, 1., calm)
		puffs.speed_scale = 0. if paused else 1.

## The father's head keeps itself partly upright against the roll.
func steady(cam: Camera3D, amount := .35):
	cam.global_basis = Basis.from_euler(Vector3(-pitch * amount, 0, -roll * amount)) * cam.global_basis

## World height of the drawn sea over a stage point, with the same limit against the hull.
func surface(p: Vector3, t: float) -> float:
	var local := transform.affine_inverse() * Vector3(p.x, SEA_LEVEL, p.z)
	var y: float = (transform * Vector3(local.x, SEA_LEVEL+height(Vector2(local.x, local.z), t), local.z)).y
	var d := Vector2(maxf(absf(p.x)-3., 0.), maxf(absf(p.z+3.5)-5.1, 0.)).length()
	var room := .12+d*.85
	return SEA_LEVEL+room*tanh((y-SEA_LEVEL)/room)

## How far a stage-frame point is under the (moving) sea.
func below_sea(p: Vector3) -> float:
	return surface(p, clock)-p.y

func silence():
	outside_sound.stop()
	roof_sound.stop()
	gale_sound.stop()
