extends Node
## Reusable first-person camera optics for 3D rooms: a wide lens with mild barrel distortion,
## auto exposure, filmic highlights, restrained bloom, low-light sensor noise, steadied movement
## and short motion blur. The 3D image should look like footage, while the room's own lighting
## stays readable with every effect off.
##
##   var cam_kit = preload("res://scripts/rooms/bodycam.gd").new()
##   cam_kit.attach(room, "underwater", game.menus.bodycam)   # in _build(), before other overlays
##   cam.rotation = cam_kit.steer(Vector3(pitch, yaw, 0), velocity, dt)   # every frame
##   cam_kit.use("clean")                                     # e.g. for a cutscene
##
## Player options (menus.bodycam, 0..1 each): shake, distortion, blur, grain.

const PROFILES := {
	# fov is horizontal. drift is the amount of slow handheld or buoyant movement.
	"low_light": {"fov":104., "barrel":.075, "grain":1., "vignette":.32, "glow":.42, "iso":[80.,640.],
		"follow":24., "drift":.75, "kick":0., "speed":.9, "fringe":.6},
	"underwater": {"balance":Vector3(1.2,1.,.92), "fov":100., "barrel":.10, "grain":.8, "vignette":.42, "glow":.3, "iso":[60.,520.], "meter":[.2,.8,1.25,.9],
		"follow":15., "drift":1., "kick":1., "speed":.3, "fringe":.8},
	"handheld": {"fov":102., "barrel":.07, "grain":.6, "vignette":.28, "glow":.38, "iso":[70.,480.],
		"follow":26., "drift":.6, "kick":0., "speed":1.2, "fringe":.5},
	"natural": {"fov":84., "barrel":.02, "grain":.3, "vignette":.18, "glow":.25, "iso":[90.,260.],
		"follow":30., "drift":.25, "kick":0., "speed":1.4, "fringe":0.},
	"clean": {"fov":0., "barrel":0., "grain":0., "vignette":0., "glow":0., "iso":[100.,100.],
		"follow":0., "drift":0., "kick":0., "speed":1., "fringe":0.},
}
const DEFAULTS := {"shake":1., "distortion":1., "blur":1., "grain":1.}

var room
var name_in_use := ""
var profile: Dictionary = PROFILES.clean
var options := DEFAULTS.duplicate()
var still := false                  # reduced motion: no drift, no blur
var optics := ColorRect.new()
var mat := ShaderMaterial.new()
var attrs := CameraAttributesPractical.new()
var look := Vector3.ZERO
var last := Vector3.ZERO
var started := false
var clock := 0.
var stroke := 0.
var smear := Vector2.ZERO
var old_fov := 63.
## Camera gain from the light meter. Godot's own auto exposure stays at one level in a scene
## this dark (every pixel is clamped to a floor brightness), so profiles with "meter" measure a
## 32x18 copy of the picture ten times a second and ease the gain toward a target, as a real
## body camera does: up in open water, down when the torch fills the frame.
## meter: [target mean brightness 0-1, lowest gain, highest gain, adapt speed per second]
var meter := SubViewport.new()
var gain := 1.
var metered := 0.
var waiting := false

func attach(r, which: String, opts: Dictionary = {}) -> void:
	room = r
	for k in DEFAULTS:
		options[k] = clampf(float(opts.get(k, DEFAULTS[k])), 0., 1.)
	r.add_child(self)
	old_fov = r.cam.fov
	mat.shader = preload("res://scripts/rooms/bodycam.gdshader")
	optics.material = mat
	optics.size = Vector2(640,360)
	optics.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	# Straight after the picture of the 3D view, so later overlays see the finished lens.
	var at := 0
	for i in r.get_child_count():
		var c = r.get_child(i)
		if c is TextureRect and c.texture == r.view.get_texture():
			at = i+1
			break
	r.add_child(optics)
	r.move_child(optics, at)
	r.add_child(copy)
	r.move_child(copy, at+1)
	r.cam.attributes = attrs
	meter.size = Vector2i(32,18)
	meter.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var sample := TextureRect.new()
	sample.texture = r.view.get_texture()
	sample.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sample.stretch_mode = TextureRect.STRETCH_SCALE
	sample.size = Vector2(32,18)
	sample.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	meter.add_child(sample)
	add_child(meter)
	use(which)

func use(which: String) -> void:
	name_in_use = which
	profile = PROFILES[which]
	var cam: Camera3D = room.cam
	var env: Environment = cam.environment
	var on: bool = which != "clean"
	optics.visible = on
	if on:
		cam.keep_aspect = Camera3D.KEEP_WIDTH
		cam.fov = profile.fov
	else:
		cam.keep_aspect = Camera3D.KEEP_HEIGHT
		cam.fov = old_fov
	env.tonemap_mode = Environment.TONE_MAPPER_AGX if on else Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = profile.glow > 0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_intensity = profile.glow
	env.glow_bloom = .02
	env.glow_hdr_threshold = .9
	env.glow_hdr_scale = 1.6
	for level in 7:
		env.set_glow_level(level, 1. if level in [1,2,3] else 0.)
	attrs.auto_exposure_enabled = on
	attrs.auto_exposure_min_sensitivity = profile.iso[0]
	attrs.auto_exposure_max_sensitivity = profile.iso[1]
	attrs.auto_exposure_speed = profile.speed
	attrs.auto_exposure_scale = .32
	gain = 1.
	mat.set_shader_parameter("gain", 1.)
	_apply()

func set_options(opts: Dictionary) -> void:
	for k in DEFAULTS:
		options[k] = clampf(float(opts.get(k, options[k])), 0., 1.)
	_apply()

func _apply() -> void:
	mat.set_shader_parameter("barrel", profile.barrel*options.distortion)
	mat.set_shader_parameter("fringe", profile.fringe*options.distortion)
	mat.set_shader_parameter("grain", profile.grain*options.grain)
	mat.set_shader_parameter("vignette", profile.vignette)
	# White balance a dive camera would be set to under its own lights; measured with tests/colour_chart_test.gd.
	mat.set_shader_parameter("balance", profile.get("balance", Vector3.ONE))

## Smooths the wanted view toward the target and adds slow, natural drift. Angles in radians.
## moving: the body's velocity in m/s, used for fin kicks and walking sway.
func steer(target: Vector3, moving := Vector3.ZERO, dt := 0.) -> Vector3:
	if not started or profile.follow <= 0. or dt <= 0.:
		look = target
		started = true
	else:
		look = look.lerp(target, 1.-exp(-dt*profile.follow))
	clock += dt
	var amount: float = 0. if still else profile.drift*options.shake
	var pace := clampf(moving.length()/3., 0., 1.)
	stroke += dt*(1.4+1.3*pace)
	# Slow hand and breathing drift only. Swimming must not rock the view up and down:
	# the kick is felt as a forward surge in the body's speed, not as camera bob.
	var drift := Vector3(
		.0045*_wave(clock*.29),
		.0065*_wave(clock*.21+3.),
		.009*_wave(clock*.17+7.) + .003*pace*_wave(stroke*.9+1.)*profile.kick)
	var out := look + drift*amount
	if dt > 0.:
		var turn := (out-last)/dt
		# A 1/60 s shutter: the blur is the distance the view turned while the shutter was open.
		var width: float = deg_to_rad(maxf(profile.fov, 60.))
		var aim := Vector2(-turn.y, turn.x)/width/60.
		smear = Vector2.ZERO if still else aim.limit_length(.03)*options.blur
	last = out
	mat.set_shader_parameter("smear", smear)
	mat.set_shader_parameter("clock", clock)
	_expose(dt)
	return out

func _expose(dt: float) -> void:
	if not profile.has("meter") or dt <= 0.:
		return
	metered += dt
	if metered < .1:
		return
	metered = 0.
	# Read the tiny meter picture back without stalling the frame: ask the GPU for it and use
	# the answer when it arrives (one or two frames later).
	if waiting:
		return
	var rd := RenderingServer.get_rendering_device()
	var tex := RenderingServer.texture_get_rd_texture(meter.get_texture().get_rid())
	if rd and tex.is_valid():
		waiting = true
		rd.texture_get_data_async(tex, 0, _metered)
	else:
		_metered(meter.get_texture().get_image().get_data())

func _metered(data: PackedByteArray) -> void:
	waiting = false
	if data.size() != 32*18*4:
		# Not 8-bit RGBA (an HDR target): fall back to a normal readback from now on.
		data = meter.get_texture().get_image().get_data()
		if data.size() != 32*18*4: return
	if not profile.has("meter"):
		return
	var m: Array = profile.meter
	var sum := 0.
	for i in range(0, 32*18*4, 4):
		sum += data[i]*.2126+data[i+1]*.7152+data[i+2]*.0722
	var mean := sum/(32.*18.*255.)
	var want := clampf(pow(m[0]/maxf(mean, .002), .8), m[1], m[2])
	# About ten readings a second; ease toward the wanted gain at the profile's speed.
	gain = lerpf(gain, want, 1.-exp(-.1*m[3]))
	mat.set_shader_parameter("gain", gain)

func _wave(x: float) -> float:
	return (sin(x)+.56*sin(x*2.31+1.7)+.31*sin(x*4.17+.4))/1.87
