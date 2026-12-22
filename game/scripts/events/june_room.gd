extends SubViewport
## June's living room on January 9, 2020, as her switched-off screen would show it. Few pixels, real proportions.
## z- is away from the glass. He sits with his back to us; rooms/maker.gd moves him.
const Maker := preload("res://scripts/rooms/maker.gd")
const Sounds := preload("res://scripts/events/sounds.gd")
const JUNE := Vector3(-0.17, 0.80, -0.16)
const START := {"x": 0.34, "y": 1.13, "z": -1.62, "yaw": 0.0, "pitch": -0.20, "lid": 1.0, "reach": 0.0, "turn": 0.0, "chair": 0.0, "mine": 0.0, "type": 1.0}
var ev
var dad
var pose := START.duplicate()
var _moves := {}
var typing := false
var key_at := 0.0
var tap := [0.0, 0.0]
var lid: Node3D
var screen: OmniLight3D
var glow: StandardMaterial3D
var chair: Node3D
var door: Node3D
var cold: OmniLight3D
var june: Node3D
var coat: Node3D
var t := 0.0

func _init() -> void:
	size = Vector2i(480, 270)
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	msaa_3d = Viewport.MSAA_2X

func _ready() -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.02, 0.62)
	cam.rotation = Vector3(0.03, 0, 0)
	cam.fov = 48
	add_child(cam)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("07060a")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("5a5878")
	env.environment.ambient_light_energy = 0.16
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(env)
	_house()
	_lights()
	dad = Maker.new()
	add_child(dad)

func _solid(mesh: Mesh, at: Vector3, tone: String, parent: Node, rough: float) -> MeshInstance3D:
	var b := MeshInstance3D.new()
	b.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tone)
	mat.roughness = rough
	b.material_override = mat
	b.position = at
	parent.add_child(b)
	return b

func box(at: Vector3, s: Vector3, tone: String, parent: Node = self, rough := 0.85) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = s
	return _solid(mesh, at, tone, parent, rough)

func ball(at: Vector3, r: Vector3, tone: String, parent: Node = self) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 12
	var b := _solid(mesh, at, tone, parent, 0.9)
	b.scale = r * 2.0
	return b

func _lit(b: MeshInstance3D, tone: String, energy: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = b.material_override
	mat.emission_enabled = true
	mat.emission = Color(tone)
	mat.emission_energy_multiplier = energy
	return mat

func _house() -> void:
	box(Vector3(0, -0.02, -1.6), Vector3(6, 0.04, 6), "3e2c22", self, 0.55)
	for i in 26:
		box(Vector3(-2.9 + i * 0.23, 0.001, -1.6), Vector3(0.008, 0.004, 6), "1d1410")
	box(Vector3(0, 1.3, -4.02), Vector3(6, 2.6, 0.06), "6f6657")
	box(Vector3(-2.62, 1.3, -1.6), Vector3(0.06, 2.6, 6), "685f52")
	box(Vector3(2.62, 1.3, -1.6), Vector3(0.06, 2.6, 6), "685f52")
	box(Vector3(0, 2.6, -1.6), Vector3(6, 0.05, 6), "57503f")
	box(Vector3(0, 0.06, -3.97), Vector3(6, 0.12, 0.03), "8a8270")
	# His table and the work on it.
	box(Vector3(0.34, 0.715, -2.36), Vector3(1.5, 0.035, 0.72), "5b4030", self, 0.5)
	for x in [-0.36, 1.04]:
		for z in [-2.66, -2.06]:
			box(Vector3(x, 0.35, z), Vector3(0.05, 0.70, 0.05), "4a3326")
	box(Vector3(0.34, 0.745, -2.22), Vector3(0.36, 0.018, 0.25), "2a2b30", self, 0.4)
	lid = Node3D.new()
	lid.position = Vector3(0.34, 0.755, -2.345)
	add_child(lid)
	box(Vector3(0, 0.115, 0), Vector3(0.36, 0.23, 0.010), "222328", lid, 0.4)
	glow = _lit(box(Vector3(0, 0.118, 0.006), Vector3(0.335, 0.205, 0.002), "000000", lid), "9db8d8", 1.1)
	var r := RandomNumberGenerator.new()
	r.seed = 109
	for i in 9:                                   # paper, mugs, the present he put aside
		var sheet := box(Vector3(-0.20 + r.randf() * 0.30, 0.735 + i * 0.002, -2.46 + r.randf() * 0.26), Vector3(0.21, 0.001, 0.29), "b5ab96")
		sheet.rotation.y = r.randf_range(-0.5, 0.5)
	for x in [0.72, 0.84, 0.90]:
		ball(Vector3(x, 0.775, -2.50 + (x - 0.72)), Vector3(0.036, 0.045, 0.036), "8c8478")
	box(Vector3(0.90, 0.78, -2.20), Vector3(0.20, 0.09, 0.15), "9b3f4d")
	box(Vector3(0.90, 0.781, -2.20), Vector3(0.205, 0.092, 0.022), "d9c48a")
	box(Vector3(-0.28, 0.86, -2.55), Vector3(0.02, 0.28, 0.02), "6e5a34", self, 0.4)
	_lit(ball(Vector3(-0.28, 1.06, -2.55), Vector3(0.12, 0.09, 0.12), "e8c38a"), "d8934a", 0.85)
	chair = Node3D.new()
	add_child(chair)
	box(Vector3(0, 0.45, 0), Vector3(0.42, 0.035, 0.40), "49301f", chair)
	for x in [-0.19, 0.19]:
		box(Vector3(x, 0.22, -0.17), Vector3(0.035, 0.44, 0.035), "49301f", chair)
		box(Vector3(x, 0.44, 0.19), Vector3(0.035, 0.88, 0.035), "49301f", chair)
	for y in [0.62, 0.78]:
		box(Vector3(0, y, 0.19), Vector3(0.36, 0.06, 0.02), "49301f", chair)
	# A window with the street's snow in it, curtains.
	box(Vector3(1.75, 1.42, -3.98), Vector3(0.92, 1.06, 0.03), "b0a68e")
	_lit(box(Vector3(1.75, 1.42, -3.96), Vector3(0.80, 0.94, 0.02), "0c1222"), "2c3f66", 0.8)
	box(Vector3(1.75, 1.42, -3.94), Vector3(0.025, 0.94, 0.02), "b0a68e")
	box(Vector3(1.75, 1.46, -3.94), Vector3(0.80, 0.025, 0.02), "b0a68e")
	for s in [-1, 1]:
		for k in 5:
			ball(Vector3(1.75 + s * (0.44 + k * 0.035), 1.36, -3.88 + 0.02 * (k % 2)), Vector3(0.028, 0.66, 0.03), "6d4a48")
	# The tree, unlit, still up in January.
	for k in 6:
		ball(Vector3(1.95, 0.35 + k * 0.23, -2.95), Vector3(0.40 - k * 0.058, 0.17, 0.40 - k * 0.058), "22382a")
	for k in 12:
		var a := k * 2.4
		ball(Vector3(1.95 + cos(a) * (0.38 - k * 0.027), 0.3 + k * 0.10, -2.95 + sin(a) * (0.38 - k * 0.027)), Vector3.ONE * 0.026, ["8d3038", "a98b4a", "49607a"][k % 3])
	# The way out: frame, the hall behind it, the hook with her coat.
	for x in [-1.98, -1.10]:
		box(Vector3(x, 1.04, -3.97), Vector3(0.08, 2.08, 0.07), "8a8270")
	box(Vector3(-1.54, 2.10, -3.97), Vector3(0.96, 0.08, 0.07), "8a8270")
	_lit(box(Vector3(-1.54, 1.03, -3.985), Vector3(0.80, 2.06, 0.03), "0a0d16"), "1a2740", 0.7)
	door = Node3D.new()
	door.position = Vector3(-1.94, 0, -3.95)
	add_child(door)
	box(Vector3(0.40, 1.03, 0), Vector3(0.80, 2.06, 0.04), "7c7260", door)
	for y in [0.55, 1.45]:
		box(Vector3(0.40, y, 0.022), Vector3(0.54, 0.62, 0.012), "6d6454", door)
	ball(Vector3(0.72, 1.0, 0.05), Vector3.ONE * 0.03, "a0803e", door)
	box(Vector3(-0.72, 1.52, -3.97), Vector3(0.34, 0.05, 0.03), "4a3326")
	coat = Node3D.new()
	coat.position = Vector3(-0.66, 1.48, -3.90)
	add_child(coat)
	var body := CylinderMesh.new()
	body.top_radius = 0.075
	body.bottom_radius = 0.15
	body.height = 0.46
	_solid(body, Vector3(0, -0.27, 0), "7d3a4c", coat, 0.95).scale = Vector3(1, 1, 0.42)
	ball(Vector3(0, -0.035, 0.02), Vector3(0.075, 0.055, 0.05), "6f3243", coat)
	for s in [-1, 1]:
		var sleeve := ball(Vector3(s * 0.115, -0.20, 0.01), Vector3(0.034, 0.17, 0.036), "6f3243", coat)
		sleeve.rotation.z = s * 0.20
	for k in 4:
		ball(Vector3(0, -0.12 - k * 0.095, 0.062), Vector3.ONE * 0.009, "cbb98f", coat)
	# Whoever is sitting at this screen. Small, and only an outline: a bob, two clips, narrow shoulders.
	june = Node3D.new()
	june.position = JUNE
	add_child(june)
	var hair := "1c1311"
	ball(Vector3(0, 0.205, 0), Vector3(0.080, 0.090, 0.088), hair, june)
	ball(Vector3(0, 0.165, 0.030), Vector3(0.062, 0.085, 0.066), "a77f72", june)
	for k in 17:                                   # locks, none of them the same length
		var a := lerpf(-2.0, 2.0, k / 16.0)
		var lock := ball(Vector3(sin(a) * 0.078, 0.150 - 0.012 * sin(k * 2.3), -cos(a) * 0.078), Vector3(0.016, 0.066 + 0.010 * sin(k * 1.7), 0.016), hair, june)
		lock.rotation = Vector3(0.10 * cos(a), 0, 0.16 * sin(a) + 0.06 * sin(k * 5.1))
	ball(Vector3(0, 0.075, -0.004), Vector3(0.034, 0.05, 0.036), "8d665a", june)
	var knit := "5d2d3d"
	ball(Vector3(0, -0.055, 0), Vector3(0.092, 0.135, 0.070), knit, june)
	ball(Vector3(0, 0.040, 0), Vector3(0.050, 0.022, 0.050), knit, june)
	for s in [-1, 1]:
		ball(Vector3(s * 0.070, 0.010, 0.0), Vector3(0.050, 0.036, 0.048), knit, june)
		var arm := ball(Vector3(s * 0.112, -0.085, 0.012), Vector3(0.033, 0.110, 0.036), knit, june)
		arm.rotation = Vector3(-0.30, 0, s * 0.12)
		ball(Vector3(s * 0.070, 0.235, 0.034), Vector3(0.014, 0.005, 0.008), "c9a24a", june)

func _lamp(at: Vector3, tone: String, energy: float, reach: float, shadow := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = Color(tone)
	l.light_energy = energy
	l.omni_range = reach
	l.shadow_enabled = shadow
	add_child(l)
	return l

func _lights() -> void:
	_lamp(Vector3(-0.28, 1.10, -2.50), "ffb060", 1.5, 4.2, true)
	screen = _lamp(Vector3(0.34, 0.94, -2.20), "a8c4ec", 0.9, 2.4, true)
	cold = _lamp(Vector3(-1.35, 1.5, -3.2), "6f8fc8", 0.0, 2.8)
	cold.light_specular = 0.0
	# Her own screen, on him when he comes near. Not on her: nobody gets to see her face here.
	_lamp(Vector3(0, 0.95, 0.50), "f0a8c0", 0.34, 2.3).light_cull_mask = 1
	for part in june.find_children("*", "MeshInstance3D", true, false):
		part.layers = 2
	for part in door.find_children("*", "MeshInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func glide(key: String, to: float, seconds: float) -> void:
	_moves[key] = [float(pose[key]), to, 0.0, seconds]

## He closes the laptop, waits with his hand on it, and turns: head first, as if he had only heard something.
func turn_round() -> void:
	glide("reach", 1.0, 0.8)
	await ev.wait(0.9)
	glide("lid", 0.0, 1.1)
	await ev.wait(1.0)
	ev.sound(Sounds.get_it("bump"), -22.0, 1.7)
	await ev.wait(0.6)
	glide("type", 0.0, 0.9)
	await ev.wait(1.2)
	glide("turn", 0.45, 1.5)
	await ev.wait(2.8)
	ev.sound(load("res://audio/night/stand.wav"), -15.0)
	glide("z", -1.50, 1.5)
	glide("pitch", 0.0, 1.5)
	glide("y", 1.60, 1.6)
	await ev.wait(0.5)
	glide("chair", 1.0, 0.9)
	await ev.wait(1.2)
	glide("turn", 0.0, 1.8)
	glide("x", 0.02, 2.0)
	glide("yaw", PI, 2.2)
	await ev.wait(2.6)

func come_here() -> void:
	glide("z", -0.72, 2.6)
	for k in 4:
		ev.sound(load("res://audio/night/boards%d.wav" % (k % 3 + 1)), -24.0, 1.0 + 0.05 * k)
		await ev.wait(0.62)
	await ev.wait(0.3)
	glide("pitch", -0.30, 1.6)
	glide("y", 1.24, 2.2)                   # down to her height
	await ev.wait(1.5)
	glide("mine", 1.0, 2.2)
	await ev.wait(2.6)

## He never moved. The chair at the screen is empty, her coat is gone, the door is not quite shut.
func as_it_was() -> void:
	_moves.clear()
	pose = START.duplicate()
	typing = true
	june.visible = false
	coat.visible = false
	door.rotation.y = -0.5
	cold.light_energy = 0.45
	dad.place()

func step(dt: float) -> void:
	t += dt
	for k in _moves.keys():
		var g: Array = _moves[k]
		g[2] += dt / g[3]
		var u := clampf(g[2], 0, 1)
		pose[k] = lerpf(g[0], g[1], u * u * u * (u * (u * 6.0 - 15.0) + 10.0))
		if g[2] >= 1.0:
			_moves.erase(k)
	chair.position = Vector3(0.34 + 0.30 * pose.chair, 0, -1.40 + 0.22 * pose.chair)
	chair.rotation.y = -0.5 * pose.chair
	lid.rotation.x = lerpf(PI * 0.5, -0.22, pose.lid)
	var lit := smoothstep(0.05, 0.7, pose.lid)
	screen.light_energy = 0.9 * lit
	glow.emission_energy_multiplier = 1.1 * lit
	# Typing: one hand or the other comes down, unevenly, with gaps where he reads.
	if typing and t > key_at and ev.v.room > 0.3:
		tap[randi() % 2] = 1.0
		key_at = t + (randf_range(0.07, 0.21) if randf() > 0.07 else randf_range(0.6, 1.5))
		ev.sound(ev.m.sfx.streams["key"], -25.0 + randf_range(-3, 2), randf_range(0.82, 1.05))
	for i in 2:
		tap[i] = move_toward(tap[i], 0.0, dt * 9.0)
	var will := {"hands": {}}
	if pose.type > 0.01:
		for i in 2:
			var s := i * 2 - 1
			var aim := Vector3(0.34 + s * 0.075, 0.800 - 0.016 * tap[i], -2.17 + 0.012 * sin(t * 1.3 + i))
			if i == 1:
				aim = aim.lerp(Vector3(0.37, 0.80, -2.14).lerp(Vector3(0.37, 0.985, -2.36), pose.lid), pose.reach)
			will.hands[s] = {"aim": aim, "raise": pose.type, "grip": 0.0}
	elif pose.mine > 0.0:
		# His hand comes to the shoulder of whoever is sitting here.
		will.hands[1] = {"aim": june.position + Vector3(0.075, 0.0, -0.05), "raise": pose.mine, "grip": 0.0}
	if pose.turn > 0.0:
		will.look = june.global_position
		will.turn = pose.turn
	dad.step(dt, Vector3(pose.x, pose.y, pose.z), pose.yaw, pose.pitch, will)
	june.position.y = JUNE.y + 0.0025 * sin(t * 1.9)
	june.rotation.y = 0.05 * sin(t * 0.37)
