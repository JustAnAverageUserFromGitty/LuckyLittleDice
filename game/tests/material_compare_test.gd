extends SceneTree
## Release 003: original Poly Haven materials beside their weathered underwater versions,
## photographed in a neutral studio light. Windowed; writes .wipe-check/m008/mat_*.png.
const Wreck = preload("res://scripts/rooms/dive/wreck.gd")
const OUT := "res://../.wipe-check/m008/mat_"
var world := Node3D.new()
var cam := Camera3D.new()

func clean(scan: String, tile: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var base := "res://assets/ph/%s/%s" % [scan, scan]
	m.albedo_texture = load(base+"_diff_2k.jpg")
	m.normal_enabled = true
	m.normal_texture = load(base+"_nor_gl_2k.jpg")
	m.roughness_texture = load(base+"_arm_2k.jpg")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.ao_enabled = true
	m.ao_texture = m.roughness_texture
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE/tile
	return m

func shape(mesh: Mesh, mat: Material, at: Vector3, parent: Node = null) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = mesh
	i.material_override = mat
	i.position = at
	(parent if parent else world).add_child(i)
	return i

func label(text: String, at: Vector3):
	var l := Label3D.new()
	l.text = text
	l.font_size = 48
	l.pixel_size = .006
	l.position = at
	world.add_child(l)

func snap(tag: String):
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+tag+".png")

func _init():
	call_deferred("run")

func run():
	root.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("2b2d30")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8a8f96")
	env.ambient_light_energy = .45
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	cam.environment = env
	world.add_child(cam)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38, -32, 0)
	key.light_energy = 1.6
	key.shadow_enabled = true
	world.add_child(key)
	var w = Wreck.new()
	w.noise = NoiseTexture2D.new()
	w.noise.width = 256
	w.noise.height = 256
	w.noise.seamless = true
	w.noise.noise = FastNoiseLite.new()
	w.noise.noise.frequency = .012
	# Row 1: container wall, hull plate, rust. Left of each pair: as downloaded.
	var box := BoxMesh.new()
	box.size = Wreck.BOX*Vector3(.5, 1, 1)
	var slab := BoxMesh.new()
	slab.size = Vector3(5, 3, .3)
	var aged_box: ShaderMaterial = w.steel("box1f4f86", "rusty_painted_metal", "1f4f86", "", 2.5, .55, .75, .5)
	aged_box.set_shader_parameter("box_half", box.size*.5)
	aged_box.set_shader_parameter("downwell", 0.)
	var aged_hull: ShaderMaterial = w.steel("hull", "blue_metal_plate", "22405e", "6a231b", 3.4, .55, .7, .55)
	aged_hull.set_shader_parameter("downwell", 0.)
	shape(box, clean("rusty_painted_metal", 2.5), Vector3(-9.5, 0, 0)).rotation.y = .5
	shape(box, aged_box, Vector3(-3.2, 0, 0)).rotation.y = .5
	shape(slab, clean("blue_metal_plate", 3.4), Vector3(3.4, 0, 0)).rotation.y = -.2
	shape(slab, aged_hull, Vector3(9.2, 0, 0)).rotation.y = -.2
	label("container: scan  |  aged", Vector3(-6.3, 2.2, 0))
	label("hull plate: scan  |  aged", Vector3(6.3, 2.2, 0))
	cam.position = Vector3(0, .6, 14.5)
	cam.fov = 50
	await snap("steel")
	# Row 2: the crane and the pipes, as downloaded and aged.
	for c in world.get_children():
		if c is MeshInstance3D or c is Label3D: c.queue_free()
	var crane: Node3D = load("res://assets/ph/overhead_crane/overhead_crane_2k.gltf").instantiate()
	world.add_child(crane)
	crane.position = Vector3(-7, -2, 0)
	w.relic("overhead_crane/overhead_crane_2k.gltf", world, Transform3D(Basis.IDENTITY, Vector3(7, -2, 0)), .5, .8, .5, .5, 1)
	for m in world.find_children("*", "ShaderMaterial", true, false): pass
	label("crane: as downloaded  |  aged steel", Vector3(0, 4.2, 0))
	cam.position = Vector3(0, 2.5, 17)
	cam.look_at(Vector3(0, .3, 0))
	await snap("crane")
	crane.queue_free()
	for c in world.get_children():
		if c is Node3D and c.scene_file_path != "" or c is Label3D: c.queue_free()
	# Row 3: the sailing ship, as downloaded and as a wreck (wood and rope age differently).
	var ship: Node3D = load("res://assets/ph/dutch_ship_large_01/dutch_ship_large_01_2k.gltf").instantiate()
	world.add_child(ship)
	ship.position = Vector3(-10, -10, 0)
	ship.rotation.y = PI/2
	w.relic("dutch_ship_large_01/dutch_ship_large_01_2k.gltf", world, Transform3D(Basis.from_euler(Vector3(0, PI/2, 0)), Vector3(10, -10, 0)), .45, .8, .6)
	cam.position = Vector3(0, 6, 46)
	cam.look_at(Vector3(0, 2, 0))
	key.rotation_degrees = Vector3(-40, 30, 0)
	await snap("ship")
	w.free()
	quit(0)
