extends Node3D
## The sunken world around the mooring, in a hierarchy of sizes the player can measure:
##   ordinary   a 2.7 m buoy, 1.1 m railings, 1.2 m windows, 2 m pipe sections, a 12 m crane
##   large      a 34 m sailing ship (Poly Haven), 12 m containers, the 220 m container ship
##   enormous   offshore platform legs 420 m tall, a 160 m stone figure, 200 m columns
## Imported models are Poly Haven CC0 (assets/ph/CREDITS.md); the statue is Blender Studio's
## CC0 human base mesh (tools/build_statue.py). Release 003 Phase 2 will rebuild the layout.

# Panamax proportions: 294 m long on a 32 m beam. The bow runs past the diving tether into the dark.
const LENGTH := 294.
const BEAM := 32.
const DEPTH := 19.
const BOX := Vector3(12.19, 2.59, 2.44)    # a 40 ft container
const PAINTS := ["8e2a1c", "1f4f86", "b4561d", "2f6b46", "8a8f92", "6e2232"]
const PH := "res://assets/ph/"
const MEANS := {"blue_metal_plate": Vector3(.0179, .045, .0705), "rusty_painted_metal": Vector3(.1527, .0404, .0205),
	"rust_coarse_01": Vector3(.123, .0375, .0101), "container_side": Vector3(.1079, .2529, .0795)}

var cache := {}
var noise: NoiseTexture2D
var whale := Node3D.new()
var landmarks := {}    # name -> Node3D, for tests and later scripting
var stages := {}       # name -> group the room reveals as the diver reaches it
var whale_t := 0.

func steel(key: String, scan: String, paint: String, lower := "", tile := 3., rusty := .5, silt := .6, growth := .5, glass := 0.) -> ShaderMaterial:
	if cache.has(key): return cache[key]
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/rooms/dive/steel.gdshader")
	m.set_shader_parameter("crust_noise", preload("res://scripts/rooms/dive/crust.gd").noise())
	m.set_shader_parameter("albedo_tex", load(PH+scan+"/"+scan+"_diff_2k.jpg"))
	m.set_shader_parameter("normal_tex", load(PH+scan+"/"+scan+"_nor_gl_2k.jpg"))
	m.set_shader_parameter("arm_tex", load(PH+scan+"/"+scan+"_arm_2k.jpg"))
	m.set_shader_parameter("rust_tex", load(PH+"rust_coarse_01/rust_coarse_01_diff_2k.jpg"))
	m.set_shader_parameter("tex_mean", MEANS[scan])
	m.set_shader_parameter("paint", Color(paint))
	m.set_shader_parameter("lower", Color(lower if lower!="" else paint))
	m.set_shader_parameter("waterline", -10.5 if lower!="" else -100000.)
	m.set_shader_parameter("tile", tile)
	m.set_shader_parameter("rusty", rusty)
	m.set_shader_parameter("silt", silt)
	m.set_shader_parameter("growth", growth)
	m.set_shader_parameter("glass", glass)
	cache[key] = m
	return m

## An imported Poly Haven model, aged in place. Returns its root.
func relic(file: String, parent: Node, at: Transform3D, fade := .35, silt := .7, growth := .5, metal := 0., kind := 0) -> Node3D:
	var item: Node3D = load(PH+file).instantiate()
	parent.add_child(item)
	item.transform = at
	for mesh in item.find_children("*", "MeshInstance3D", true, false):
		if mesh.name.contains("sails"):
			mesh.queue_free()    # cloth does not last underwater
			continue
		for s in mesh.mesh.get_surface_count():
			var src = mesh.get_active_material(s)
			if not src is StandardMaterial3D: continue
			var key := "%s:%s:%d" % [src.resource_name, fade, kind]
			if not cache.has(key):
				var m := ShaderMaterial.new()
				m.shader = preload("res://scripts/rooms/dive/aged.gdshader")
				m.set_shader_parameter("albedo_tex", src.albedo_texture)
				m.set_shader_parameter("normal_tex", src.normal_texture)
				m.set_shader_parameter("arm_tex", src.roughness_texture)
				m.set_shader_parameter("noise_tex", noise)
				m.set_shader_parameter("fade", fade)
				m.set_shader_parameter("silt", silt)
				m.set_shader_parameter("growth", growth)
				m.set_shader_parameter("metal", metal)
				m.set_shader_parameter("kind", 2 if src.resource_name.contains("rigging") and kind==0 else kind)
				cache[key] = m
			mesh.set_surface_override_material(s, cache[key])
	return item

func build(rest: Callable):
	noise = NoiseTexture2D.new()
	noise.width = 512
	noise.height = 512
	noise.seamless = true
	var fnl := FastNoiseLite.new()
	fnl.frequency = .012
	fnl.fractal_octaves = 4
	noise.noise = fnl
	var ship := Node3D.new()
	add_child(ship)
	# Phase 2: the stern lies under the start of the line, the bow 300 m on into the dark.
	# Settled with a list and the bow down; the bridge top is 23 m under the surface.
	ship.position = Vector3(24, -52, -50)
	ship.rotation = Vector3(0, PI/2, 0)
	ship.rotate_object_local(Vector3.RIGHT, deg_to_rad(-11))
	ship.rotate_object_local(Vector3.BACK, deg_to_rad(-3.5))
	for part in [_hull, _fittings, _cargo, _house, _stern, _chain]:
		part.call(ship)
		await rest.call()
	# An old sailing ship that came down on the newer wreck's foredeck, lying on its side among the boxes.
	# Seen first, from the line, before the diver understands what it is lying on.
	var t := Transform3D(Basis.from_euler(Vector3(0, -.35, 1.12)), Vector3(70, 1.5, 3))
	landmarks.sailing = relic("dutch_ship_large_01/dutch_ship_large_01_2k.gltf", ship, t, .45, .8, .6)
	landmarks.ship = ship
	await rest.call()
	var ship_stage := Node3D.new()
	ship_stage.name = "ship"
	add_child(ship_stage)
	remove_child(ship)
	ship_stage.add_child(ship)
	stages.ship = ship_stage
	_buoy()
	await rest.call()
	_staged("platform", func(): _platform(Vector3(-62, 0, -430)))
	await rest.call()
	_staged("statue", func():
		_statue(Vector3(-6, -127, -910)))
	await rest.call()
	_staged("columns", func(): _columns(Vector3(85, 0, -560)))
	_staged("shafts", func(): _shafts())
	await rest.call()
	_staged("whale", func(): _whale())
	await rest.call()
	await _solid(self, rest)

# ---------------- the container ship ----------------

## Hull form, s = 0 at the transom to 1 at the stem. Half-breadth at the deck: the stern
## quarters round in plan and the bow narrows to a fine stem.
func _half(s: float) -> float:
	if s < .1: return BEAM*.5*(.78+.22*sin(s/.1*PI*.5))
	if s > .8: return maxf(BEAM*.5*pow(cos((s-.8)/.2*PI*.5), .6), .4)
	return BEAM*.5

## Half-breadth at the bottom: narrower than the deck at both ends (the run aft into the skeg,
## the entrance forward), so the sides flare out toward the deck.
func _bottom(s: float) -> float:
	if s < .2: return maxf(BEAM*.5*smoothstep(.0, .2, s), .7)
	if s > .68: return maxf(BEAM*.5*pow(cos((s-.68)/.32*PI*.5), 1.5), .4)
	return BEAM*.5

## Deck height: the sheer rises toward the bow.
func _sheer(s: float) -> float:
	return 4.*pow((s-.75)/.25, 2.) if s > .75 else 0.

## The keel rises steeply aft, so the transom hangs above the propeller, and a little at the forefoot.
func _keel(s: float) -> float:
	if s < .14: return -DEPTH+13.*pow(1.-s/.14, 1.6)
	if s > .88: return -DEPTH+5.*pow((s-.88)/.12, 2.)
	return -DEPTH

## Half-breadth of the side at height y (for things fixed to the plating).
func _side(s: float, y: float) -> float:
	var hb := _bottom(s)
	var r := minf(4.5, hb*.9)
	var t := clampf((y-(_keel(s)+r))/(_sheer(s)-.35-(_keel(s)+r)), 0., 1.)
	return hb+(_half(s)-hb)*pow(t, 1.8)

## The stem rakes forward: toward the bow, higher points of each section move ahead, up to 7 m
## at the deck, so the bow leans out over the bulb instead of standing like a post.
func _raked(s: float, x: float, p: Vector2) -> Vector3:
	var w := pow((s-.85)/.15, 2.) if s > .85 else 0.
	return Vector3(x+7.*w*clampf((p.y+DEPTH)/(DEPTH+4.), 0., 1.), p.y, p.x)

func _section(s: float) -> PackedVector2Array:
	var hd := _half(s)
	var hb := _bottom(s)
	var r := minf(4.5, hb*.9)
	var keel := _keel(s)
	var top := _sheer(s)
	var bev := .35
	var side := []
	for i in 10:
		var t := 1.-i/9.
		side.append(Vector2(hb+(hd-hb)*pow(t, 1.8), lerpf(keel+r, top-bev, t)))
	var pts := PackedVector2Array()
	# A rounded gunwale rather than a sharp box edge.
	pts.append(Vector2(-hd+bev, top))
	for p in side: pts.append(Vector2(-p.x, p.y))
	for i in range(1, 7):
		var a := PI + PI*.5*i/6.
		pts.append(Vector2(-hb+r+cos(a)*r, keel+r+sin(a)*r))
	for i in range(1, 6): pts.append(Vector2(lerpf(-hb+r, hb-r, i/5.), keel))
	for i in range(1, 7):
		var a := PI*1.5 + PI*.5*i/6.
		pts.append(Vector2(hb-r+cos(a)*r, keel+r+sin(a)*r))
	for i in range(side.size()-1, -1, -1): pts.append(side[i])
	pts.append(Vector2(hd-bev, top))
	return pts

func _hull(ship: Node3D):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var rows := 150
	var last := PackedVector2Array()
	for k in rows+1:
		var s := float(k)/rows
		var sec := _section(s)
		if k > 0:
			var x0 := LENGTH*(k-1)/rows
			var x1 := LENGTH*s
			var s0 := float(k-1)/rows
			for i in sec.size()-1:
				var a := _raked(s0, x0, last[i])
				var b := _raked(s0, x0, last[i+1])
				var c := _raked(s, x1, sec[i+1])
				var d := _raked(s, x1, sec[i])
				for v in [a, c, b, a, d, c]: st.add_vertex(v)
			st.set_smooth_group(1)
			for v in [_raked(s0, x0, last[0]), _raked(s0, x0, last[-1]), _raked(s, x1, sec[-1]),
					_raked(s0, x0, last[0]), _raked(s, x1, sec[-1]), _raked(s, x1, sec[0])]:
				st.add_vertex(v)
			st.set_smooth_group(0)
		last = sec
	var stern := _section(0.)
	st.set_smooth_group(2)
	for i in stern.size()-1:
		for v in [Vector3(0, (_keel(0.)+_sheer(0.))*.5, 0), Vector3(0, stern[i].y, stern[i].x), Vector3(0, stern[i+1].y, stern[i+1].x)]: st.add_vertex(v)
	st.generate_normals()
	var hull := MeshInstance3D.new()
	hull.mesh = st.commit()
	hull.material_override = steel("hull", "blue_metal_plate", "22405e", "6a231b", 3.4, .55, .7, .55)
	ship.add_child(hull)
	# Bilge keels: long fins along the turn of the bilge, a detail no primitive hull has.
	for side in [-1, 1]:
		var fin := MeshInstance3D.new()
		fin.mesh = BoxMesh.new()
		fin.mesh.size = Vector3(LENGTH*.42, .35, 1.6)
		fin.position = Vector3(LENGTH*.45, -DEPTH+1.6, side*(BEAM*.5-1.6))
		fin.rotation.x = side*.78
		fin.material_override = hull.material_override
		ship.add_child(fin)
	# The skeg: the deep fin aft that carries the propeller shaft out from under the counter.
	var skeg := MeshInstance3D.new()
	var skeg_box := BoxMesh.new()
	skeg_box.size = Vector3(34, 8, 1.4)
	skeg.mesh = skeg_box
	skeg.position = Vector3(28, -DEPTH+4, 0)
	skeg.material_override = hull.material_override
	ship.add_child(skeg)
	# The bulbous bow, below the waterline ahead of the stem.
	var bulb := MeshInstance3D.new()
	var round := SphereMesh.new()
	round.radius = 1.
	round.height = 2.
	bulb.mesh = round
	bulb.scale = Vector3(10, 3.3, 2.9)
	bulb.position = Vector3(LENGTH-3, -DEPTH+5.2, 0)
	bulb.material_override = hull.material_override
	ship.add_child(bulb)

func _multi(parent: Node, mesh: Mesh, spots: Array, mat: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
		mm.set_instance_custom_data(i, Color(fmod(i*.618, 1.), 0, 0))
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.material_override = mat
	parent.add_child(inst)
	return inst

func _fittings(ship: Node3D):
	# Railings along both deck edges: 1.1 m stanchions every 1.5 m, two rails. Human scale.
	var post := CylinderMesh.new()
	post.top_radius = .03
	post.bottom_radius = .03
	post.height = 1.1
	post.radial_segments = 6
	var rail := BoxMesh.new()
	rail.size = Vector3(1.5, .045, .045)
	var posts := []
	var rails := []
	var x := 2.
	while x < LENGTH-8.:
		for side in [-1, 1]:
			var z: float = side*(_half(x/LENGTH)-.45)
			var deck := _sheer(x/LENGTH)
			if randf() < .06: continue   # bent away and lost
			posts.append(Transform3D(Basis.IDENTITY, Vector3(x, deck+.55, z)))
			for hgt in [.5, 1.08]:
				rails.append(Transform3D(Basis.IDENTITY, Vector3(x+.75, deck+hgt, z)))
		x += 1.5
	var grey := steel("rail", "blue_metal_plate", "8b8e8a", "", 1.5, .8, .3, .4)
	_multi(ship, post, posts, grey)
	_multi(ship, rail, rails, grey)
	# Hatch covers under each bay of containers, and mooring bollards in pairs.
	var hatch := BoxMesh.new()
	hatch.size = Vector3(12.4, .9, BEAM-7.)
	var covers := []
	for bay in 11: covers.append(Transform3D(Basis.IDENTITY, Vector3(34.+bay*12.9, .45, 0)))
	_multi(ship, hatch, covers, steel("hatch", "blue_metal_plate", "6b2a20", "", 3., .6, .8, .4))
	var bitt := CylinderMesh.new()
	bitt.top_radius = .3
	bitt.bottom_radius = .32
	bitt.height = .75
	var bitts := []
	for bx in [6., 9., 24., 190., 200.]:
		for side in [-1, 1]:
			for off in [0., .95]:
				bitts.append(Transform3D(Basis.IDENTITY, Vector3(bx+off, _sheer(bx/LENGTH)+.37, side*(_half(bx/LENGTH)-1.4))))
	_multi(ship, bitt, bitts, steel("bitt", "blue_metal_plate", "1b1c1c", "", 1., .9, .7, .3))

func _cargo(ship: Node3D):
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var sets := {}
	for c in PAINTS: sets[c] = []
	for bay in 11:
		if bay in [8, 9]: continue   # where the old ship came down
		var x := 34. + bay*12.9
		for row in 10:
			var z := (row-4.5)*2.5
			var tiers := rng.randi_range(0, 4) if rng.randf() < .82 else 0
			for tier in tiers:
				var t := Transform3D(Basis.IDENTITY, Vector3(x, .9+BOX.y*(tier+.5), z))
				if tier == tiers-1 and rng.randf() < .3:
					t = t.rotated_local(Vector3.UP, rng.randf_range(-.12, .12))
				sets[PAINTS[rng.randi() % PAINTS.size()]].append(t)
	# Boxes that slid off the listing deck: against the hull, and below it in the dark.
	for i in 12:
		var t := Transform3D(Basis.from_euler(Vector3(rng.randf_range(-.9, .9), rng.randf_range(-.4, .4), rng.randf_range(-1.2, 1.2))),
			Vector3(40.+i*9.+rng.randf_range(-3, 3), -DEPTH*.4-rng.randf()*22., -BEAM*.5-2.-rng.randf()*16.))
		sets[PAINTS[i % PAINTS.size()]].append(t)
	var box := BoxMesh.new()
	box.size = BOX
	for c in sets:
		var paint := steel("box"+c, "rusty_painted_metal", c, "", 2.5, .55, .75, .5)
		paint.set_shader_parameter("box_half", BOX*.5)
		_multi(ship, box, sets[c], paint)

func _house(ship: Node3D):
	# The accommodation block: five decks, windows a person could stand behind.
	var white := steel("house", "blue_metal_plate", "85837a", "", 3., .5, .5, .45)
	var block := MeshInstance3D.new()
	block.mesh = BoxMesh.new()
	block.mesh.size = Vector3(15, 18, 26)
	block.position = Vector3(12, 9, 0)
	block.material_override = white
	ship.add_child(block)
	var bridge := MeshInstance3D.new()
	bridge.mesh = BoxMesh.new()
	bridge.mesh.size = Vector3(9, 3.2, 36)
	bridge.position = Vector3(15, 19.6, 0)
	bridge.material_override = white
	ship.add_child(bridge)
	# Each deck steps out as a ledge with a rail, so the block reads as decks, not one box.
	var ledge := BoxMesh.new()
	ledge.size = Vector3(16.4, .25, 27.2)
	var ledges := []
	var rails := []
	var rail := BoxMesh.new()
	rail.size = Vector3(.06, .06, 27.)
	for deck in range(1, 6):
		var y := deck*3.3
		ledges.append(Transform3D(Basis.IDENTITY, Vector3(12, y, 0)))
		for h in [.55, 1.05]:
			rails.append(Transform3D(Basis.IDENTITY, Vector3(12-8.1, y+h, 0)))
	_multi(ship, ledge, ledges, white)
	_multi(ship, rail, rails, white)
	# An oval, raked funnel instead of a box.
	var funnel := MeshInstance3D.new()
	var stack := CylinderMesh.new()
	stack.top_radius = 3.1
	stack.bottom_radius = 3.5
	stack.height = 11.
	stack.radial_segments = 20
	funnel.mesh = stack
	funnel.scale = Vector3(1, 1, .84)
	funnel.rotation.z = .09
	funnel.position = Vector3(4, 23.5, 0)
	funnel.material_override = steel("funnel", "blue_metal_plate", "2a2d30", "", 3., .7, .4, .3)
	ship.add_child(funnel)
	var pane := BoxMesh.new()
	pane.size = Vector3(.12, 1.05, 1.25)
	var spots := []
	for deck in 5:
		for i in 12:
			var y := 2.4 + deck*3.3
			var z := -10.8 + i*1.95
			spots.append(Transform3D(Basis.IDENTITY, Vector3(12-7.52, y, z)))   # facing the stern, toward the diver
			spots.append(Transform3D(Basis.IDENTITY, Vector3(12+7.52, y, z)))
	for i in 18:
		spots.append(Transform3D(Basis.IDENTITY, Vector3(15+4.52, 19.6, -15.5+i*1.8)))
	_multi(ship, pane, spots, steel("glass", "blue_metal_plate", "0a0c0e", "", 1., .1, .3, .2, 1.))
	# A door at each deck on the stern face.
	var door := BoxMesh.new()
	door.size = Vector3(.1, 2., .9)
	var doors := []
	for deck in 5: doors.append(Transform3D(Basis.IDENTITY, Vector3(12-7.54, 1.+deck*3.3, 11.4)))
	_multi(ship, door, doors, steel("door", "blue_metal_plate", "6f7471", "", 1., .7, .4, .3))

func _stern(ship: Node3D):
	# A five-bladed bronze propeller, 8 m across, and the rudder behind it.
	var bronze := steel("bronze", "blue_metal_plate", "6b5a35", "", 2., 0., .4, .6)
	var hub := MeshInstance3D.new()
	hub.mesh = CylinderMesh.new()
	hub.mesh.top_radius = .7
	hub.mesh.bottom_radius = 1.
	hub.mesh.height = 2.4
	hub.rotation.z = PI/2
	hub.position = Vector3(9, -DEPTH+4.6, 0)
	hub.material_override = bronze
	ship.add_child(hub)
	var blade := SphereMesh.new()
	blade.radius = 1.
	blade.height = 2.
	for i in 5:
		var b := MeshInstance3D.new()
		b.mesh = blade
		b.material_override = bronze
		var a := TAU*i/5.
		var dir := Vector3(0, cos(a), sin(a))
		b.position = hub.position + dir*2.35
		b.basis = Basis.looking_at(dir, Vector3.RIGHT).rotated(dir, .55)*Basis.from_scale(Vector3(1.25, .12, 2.)).rotated(Vector3.RIGHT, 0.)
		ship.add_child(b)
	var rudder := MeshInstance3D.new()
	# A streamlined spade rudder: a thick foil, not a plank.
	var foil := CylinderMesh.new()
	foil.top_radius = 2.4
	foil.bottom_radius = 2.0
	foil.height = 10.
	foil.radial_segments = 24
	rudder.mesh = foil
	rudder.scale = Vector3(1, 1, .2)
	rudder.position = Vector3(2.6, -DEPTH+6.4, 0)
	rudder.rotation.y = .25
	rudder.material_override = steel("hull", "blue_metal_plate", "22405e", "6a231b")
	ship.add_child(rudder)
	# Name and port of registry, painted on the transom in letters taller than a person.
	for words in [["MERIDIAN TIDE", -2., 220], ["MONROVIA", -4.5, 150]]:
		var name_plate := Label3D.new()
		name_plate.text = words[0]
		name_plate.font_size = words[2]
		name_plate.pixel_size = .011
		name_plate.outline_size = 0
		name_plate.modulate = Color("c7c4b6")
		name_plate.shaded = true
		name_plate.double_sided = false
		name_plate.position = Vector3(-.06, words[1], 0)
		name_plate.rotation.y = -PI/2
		ship.add_child(name_plate)
	# Draft marks on the stern quarter, every metre.
	for m in range(4, 18, 2):
		if -m < _keel(20./LENGTH)+1.: continue
		var mark := Label3D.new()
		mark.text = "%dM" % m
		mark.font_size = 64
		mark.pixel_size = .006
		mark.outline_size = 0
		mark.modulate = Color("d4d0c2")
		mark.shaded = true
		mark.position = Vector3(20, -m, _side(20./LENGTH, -m)+.08)
		ship.add_child(mark)

func _chain(ship: Node3D):
	# The port anchor chain, run out from the bow and down into the dark: 0.62 m links.
	var link := TorusMesh.new()
	link.inner_radius = .16
	link.outer_radius = .3
	link.rings = 12
	link.ring_segments = 6
	var top := Vector3(LENGTH-6, -2, -BEAM*.3)
	var spots := []
	for i in 190:
		var u := i/189.
		var at := top + Vector3(14.*u, -95.*u + 8.*sin(u*PI), -10.*u)
		spots.append(Transform3D(Basis.from_euler(Vector3(PI/2 if i % 2 == 0 else 0., 0, 0))*Basis.from_scale(Vector3(1.55, 1, 1)), at))
	_multi(ship, link, spots, steel("chain", "rust_coarse_01", "3a2414", "", 1.2, 1., .3, .3))

# ---------------- ordinary things near the surface ----------------

func _buoy():
	# A navigation buoy riding the swell beside the boat, its mooring chain hanging straight down.
	var buoy: Node3D = load(PH+"ocean_buoy/ocean_buoy_2k.gltf").instantiate()
	add_child(buoy)
	buoy.position = Vector3(9, -1.9, -14)
	buoy.rotation = Vector3(.06, .8, -.05)
	var link := TorusMesh.new()
	link.inner_radius = .02
	link.outer_radius = .05
	link.rings = 8
	link.ring_segments = 5
	var spots := []
	for i in 600:
		spots.append(Transform3D(Basis.from_euler(Vector3(PI/2 if i % 2 == 0 else 0., 0, 0))*Basis.from_scale(Vector3(1.5, 1, 1)),
			Vector3(9+.4*sin(i*.01), -2.-i*.085, -14)))
	_multi(self, link, spots, steel("buoychain", "rust_coarse_01", "3a2414", "", .4, 1., .2, .4))

# ---------------- enormous things, far off ----------------

func _platform(at: Vector3):
	# Four legs of an offshore platform, 11 m thick, from the surface down past any depth the
	# diver can reach, braced every 34 m. A subsea manifold with pipework and a gantry crane is
	# bolted between two legs at diving depth: ordinary machinery against an enormous structure.
	var paint := steel("rig", "blue_metal_plate", "b5541c", "", 4., .75, .35, .55)
	var leg := CylinderMesh.new()
	leg.top_radius = 5.5
	leg.bottom_radius = 5.5
	leg.height = 420
	leg.radial_segments = 28
	var brace := CylinderMesh.new()
	brace.top_radius = 1.4
	brace.bottom_radius = 1.4
	brace.height = 48
	brace.radial_segments = 12
	var corners := [Vector2(-24, -24), Vector2(24, -24), Vector2(24, 24), Vector2(-24, 24)]
	for c in corners:
		var m := MeshInstance3D.new()
		m.mesh = leg
		m.material_override = paint
		m.position = at + Vector3(c.x, -210, c.y)
		add_child(m)
	for level in 6:
		var y := -14. - level*34.
		for i in 4:
			var a: Vector2 = corners[i]
			var b: Vector2 = corners[(i+1) % 4]
			var m := MeshInstance3D.new()
			m.mesh = brace
			m.material_override = paint
			var mid := (a+b)*.5
			m.position = at + Vector3(mid.x, y, mid.y)
			m.basis = Basis.looking_at(Vector3(b.x-a.x, 0, b.y-a.y).normalized(), Vector3.UP)*Basis.from_euler(Vector3(PI/2, 0, 0))
			add_child(m)
	_jacket(at, corners, paint)
	var deck := Node3D.new()
	add_child(deck)
	deck.position = at + Vector3(24, -100, 0)
	landmarks.machinery = deck
	var frame := steel("frame", "blue_metal_plate", "c79a22", "", 2., .7, .7, .5)
	var beam := BoxMesh.new()
	beam.size = Vector3(.4, .4, 40)
	var beams := []
	for i in 9: beams.append(Transform3D(Basis.IDENTITY, Vector3(-6+i*1.5, 0, 0)))
	for i in 14: beams.append(Transform3D(Basis.from_euler(Vector3(0, PI/2, 0))*Basis.from_scale(Vector3(1, 1, .32)), Vector3(0, .2, -19+i*2.9)))
	_multi(deck, beam, beams, frame)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var pieces := ["pipe01", "pipe02", "pipe03", "pipe05", "pipe06", "pipe07", "pipe08", "pipe04"]
	for i in 26:
		var t := Transform3D(Basis.from_euler(Vector3(0, PI/2*(i % 2), PI/2 if rng.randf() < .7 else 0.)).scaled(Vector3.ONE*1.5),
			Vector3(rng.randf_range(-5, 5), .6+rng.randf()*1.6, -18+i*1.4))
		var item := relic("modular_industrial_pipes_01/modular_industrial_pipes_01_2k.gltf", deck, t, .5, .8, .6, .4, 1)
		for child in item.get_children():
			if child.name.ends_with(pieces[i % pieces.size()]) == false and rng.randf() < .7: child.queue_free()
	relic("overhead_crane/overhead_crane_2k.gltf", deck, Transform3D(Basis.IDENTITY, Vector3(0, .2, 6)), .5, .8, .5, .5, 1)
	relic("overhead_crane/overhead_crane_2k.gltf", deck, Transform3D(Basis.from_euler(Vector3(0, 0, .5)), Vector3(1, -3, -12)), .55, .9, .6, .5, 1)

## What makes a jacket read as built rather than as four columns: X bracing between the levels,
## thickened nodes where braces meet a leg, riser pipes clamped down the outside, sacrificial
## anodes on the braces, and one caged ladder with rungs a hand's width apart, the only thing
## on the structure sized for a person.
func _jacket(at: Vector3, corners: Array, paint: Material):
	var diagonal := CylinderMesh.new()
	diagonal.top_radius = 1.05
	diagonal.bottom_radius = 1.05
	diagonal.height = sqrt(48.*48.+34.*34.)
	diagonal.radial_segments = 10
	var node := CylinderMesh.new()
	node.top_radius = 6.3
	node.bottom_radius = 6.3
	node.height = 7.
	node.radial_segments = 28
	var anode := BoxMesh.new()
	anode.size = Vector3(.45, .45, 2.6)
	var x_braces := []
	var nodes := []
	var anodes := []
	for level in 5:
		var y0 := -14.-level*34.
		var y1 := y0-34.
		for i in 4:
			var a: Vector2 = corners[i]
			var b: Vector2 = corners[(i+1) % 4]
			for pair in [[Vector3(a.x, y0, a.y), Vector3(b.x, y1, b.y)], [Vector3(b.x, y0, b.y), Vector3(a.x, y1, a.y)]]:
				var p0: Vector3 = at+pair[0]
				var p1: Vector3 = at+pair[1]
				var up := (p1-p0).normalized()
				var side := up.cross(Vector3.UP if absf(up.y) < .99 else Vector3.RIGHT).normalized()
				x_braces.append(Transform3D(Basis(side, up, side.cross(up)), (p0+p1)*.5))
				for k in range(1, 7):
					var p := p0.lerp(p1, k/7.)
					anodes.append(Transform3D(Basis(side, up, side.cross(up)).rotated(up, k*.9), p+side.cross(up)*1.3))
	for level in 6:
		for c in corners: nodes.append(Transform3D(Basis.IDENTITY, at+Vector3(c.x, -14.-level*34., c.y)))
	_multi(self, diagonal, x_braces, paint)
	_multi(self, node, nodes, paint)
	_multi(self, anode, anodes, steel("anode", "rusty_painted_metal", "8d8a83", "", 1., .3, .8, .7))
	# Two risers down the outside of one leg, clamped every 12 m.
	var riser := CylinderMesh.new()
	riser.top_radius = .55
	riser.bottom_radius = .55
	riser.height = 240.
	riser.radial_segments = 12
	var clamp_ring := CylinderMesh.new()
	clamp_ring.top_radius = .8
	clamp_ring.bottom_radius = .8
	clamp_ring.height = .5
	clamp_ring.radial_segments = 12
	var rises := []
	var clamps := []
	var c0: Vector2 = corners[1]
	for k in 2:
		var p := at+Vector3(c0.x+6.6, -120., c0.y-1.5+k*3.)
		rises.append(Transform3D(Basis.IDENTITY, p))
		var y := -4.
		while y > -240.:
			clamps.append(Transform3D(Basis.IDENTITY, Vector3(p.x, y, p.z)))
			y -= 12.
	var pipe_paint := steel("riser", "rusty_painted_metal", "c2a33a", "", 1.5, .65, .7, .6)
	_multi(self, riser, rises, pipe_paint)
	_multi(self, clamp_ring, clamps, pipe_paint)
	# A caged ladder down the leg facing the wreck: rails, rungs every 30 cm, hoops every 0.9 m.
	var c1: Vector2 = corners[2]
	var foot := at+Vector3(c1.x+6., 0., c1.y)
	var rail := BoxMesh.new()
	rail.size = Vector3(.07, 110., .07)
	var rung := CylinderMesh.new()
	rung.top_radius = .016
	rung.bottom_radius = .016
	rung.height = .46
	rung.radial_segments = 6
	var hoop := TorusMesh.new()
	hoop.inner_radius = .36
	hoop.outer_radius = .4
	hoop.rings = 16
	hoop.ring_segments = 4
	var rails := []
	var rungs := []
	var hoops := []
	for s in [-.23, .23]: rails.append(Transform3D(Basis.IDENTITY, foot+Vector3(0, -55., s)))
	var y2 := -1.
	while y2 > -110.:
		rungs.append(Transform3D(Basis.from_euler(Vector3(PI/2, 0, 0)), foot+Vector3(0, y2, 0)))
		if fmod(-y2, .9) < .3: hoops.append(Transform3D(Basis.IDENTITY, foot+Vector3(.42, y2, 0)))
		y2 -= .3
	var ladder_paint := steel("ladder", "rusty_painted_metal", "d8b43a", "", .6, .8, .8, .7)
	_multi(self, rail, rails, ladder_paint)
	_multi(self, rung, rungs, ladder_paint)
	_multi(self, hoop, hoops, ladder_paint)

## Builds one stage of the dive into its own group, so the room can keep it out of sight until the
## diver reaches that stretch of the line.
func _staged(key: String, build: Callable):
	var before := get_child_count()
	build.call()
	var added := get_children().slice(before)
	var group := Node3D.new()
	group.name = key
	add_child(group)
	for c in added:
		remove_child(c)
		group.add_child(c)
	stages[key] = group

## Solid structures: nothing that swims may pass into them. Simple shapes for boxes and
## cylinders, the real triangles for everything else; small fittings (rungs, anodes, clamps) are
## left out. The whale is an animal, not a structure.
## With `rest` in steps: the shape of a big mesh takes a tenth of a second.
func _solid(root: Node, rest := Callable()):
	var shapes := {}
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		if whale.is_ancestor_of(n) or n == whale: continue
		var mesh: Mesh = null
		var spots := []
		if n is MeshInstance3D and n.mesh:
			mesh = n.mesh
			spots = [Transform3D.IDENTITY]
		elif n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
			mesh = n.multimesh.mesh
			for i in n.multimesh.instance_count: spots.append(n.multimesh.get_instance_transform(i))
		if mesh == null: continue
		var size := mesh.get_aabb().size
		if maxf(size.x, maxf(size.y, size.z)) < 3.: continue
		if not shapes.has(mesh):
			if mesh is BoxMesh:
				var box := BoxShape3D.new()
				box.size = mesh.size
				shapes[mesh] = [box]
			elif mesh is CylinderMesh:
				var post := CylinderShape3D.new()
				post.radius = maxf(mesh.top_radius, mesh.bottom_radius)
				post.height = mesh.height
				shapes[mesh] = [post]
			else:
				shapes[mesh] = await _skin(mesh, rest)
		if shapes[mesh].is_empty(): continue
		var body := StaticBody3D.new()
		n.add_child(body)
		for t in spots:
			for shape in shapes[mesh]:
				var col := CollisionShape3D.new()
				col.shape = shape
				col.transform = t
				body.add_child(col)
	if rest.is_valid(): await rest.call()

## A mesh as something solid, in pieces of 3000 triangles.
func _skin(mesh: Mesh, rest := Callable()) -> Array:
	if rest.is_valid(): await rest.call()
	var faces := mesh.get_faces()
	var out := []
	for i in range(0, faces.size(), 9000):
		var piece := ConcavePolygonShape3D.new()
		piece.set_faces(faces.slice(i, i+9000))
		out.append(piece)
		if rest.is_valid(): await rest.call()
	return out

func _stone(key: String) -> ShaderMaterial:
	if cache.has(key): return cache[key]
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scripts/rooms/dive/weather.gdshader")
	paint.set_shader_parameter("grain", preload("res://assets/dive/stone_diff.jpg"))
	paint.set_shader_parameter("relief", preload("res://assets/dive/stone_nor.jpg"))
	paint.set_shader_parameter("size", .09)
	paint.set_shader_parameter("base", Vector3(.21, .23, .22))
	paint.set_shader_parameter("oxidation", 0.)
	paint.set_shader_parameter("moss", .8)
	cache[key] = paint
	return paint

## Stone or concrete at colossal size (see colossus.gdshader). size: model units to metres.
func _colossal(key: String, size := 1., base := Vector3(.2,.22,.21), crevices := 0., rust := 0.) -> ShaderMaterial:
	if cache.has(key): return cache[key]
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/rooms/dive/colossus.gdshader")
	m.set_shader_parameter("grain", preload("res://assets/dive/stone_diff.jpg"))
	m.set_shader_parameter("relief", preload("res://assets/dive/stone_nor.jpg"))
	m.set_shader_parameter("size", size)
	m.set_shader_parameter("crust_noise", preload("res://scripts/rooms/dive/crust.gd").noise())
	m.set_shader_parameter("base", base)
	m.set_shader_parameter("crevices", crevices)
	m.set_shader_parameter("rust", rust)
	cache[key] = m
	return m

## The bearded giant, 1.7 km from hem to crown (tools/build_monk.py). His head alone is 250 m tall, level
## with the diver and 175 m in front of him. He stands wholly behind the mouth, the hands and the mitten
## (checked in tests/dive_test.gd), and goes down past anything light can reach.
const GIANT := 1000.
func _statue(at: Vector3):
	var figure: Node3D = load("res://assets/dive/monk.glb").instantiate()
	add_child(figure)
	figure.position = at-Vector3(0, 1.571*GIANT, 0)
	figure.scale = Vector3.ONE*GIANT
	landmarks.statue = figure
	for mesh in figure.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = _colossal("monk", GIANT, Vector3(.74,.82,.77), 1.)
		mesh.extra_cull_margin = 50

## A field of open shafts standing on the sea floor, 100 to 150 m across, each wall wide enough to
## drive a lorry round. Nothing lights the inside. Handrails, ladders and rib plates give the size.
const SHAFTS := [[Vector3(-4,-268,-552), 76.], [Vector3(-146,-284,-474), 60.], [Vector3(-160,-292,-620), 66.],
	[Vector3(-24,-296,-398), 64.], [Vector3(138,-290,-420), 70.], [Vector3(176,-302,-600), 62.], [Vector3(-170,-300,-330), 58.]]
func _shafts():
	var concrete := _colossal("shaft", 1., Vector3(.5,.5,.46), 0., .5)
	var plate := _colossal("shaftplate", 1., Vector3(.16,.06,.035), 0., 1.)
	var rib := BoxMesh.new()
	rib.size = Vector3(1.1, 5.2, 3.4)
	var post := CylinderMesh.new()
	post.top_radius = .035
	post.bottom_radius = .035
	post.height = 1.1
	post.radial_segments = 5
	var rail := BoxMesh.new()
	rail.size = Vector3(1., .07, .07)
	var ribs := []
	var posts := []
	var rails := []
	for shaft in SHAFTS:
		var at: Vector3 = shaft[0]
		var r: float = shaft[1]
		# Cross-section, from the bottom of the inside wall up over the lip and down the outside.
		var cut := [Vector2(r-.6,-90), Vector2(r-.6,-9), Vector2(r-.2,-8.6), Vector2(r-.2,-.5), Vector2(r+.3,0), Vector2(r+4.2,0),
			Vector2(r+4.5,-.4), Vector2(r+4.5,-2.2), Vector2(r+6.4,-2.2), Vector2(r+6.4,-1.5), Vector2(r+8.2,-1.5), Vector2(r+8.4,-1.9), Vector2(r+8.4,-11), Vector2(r+7.2,-12), Vector2(r+7.2,-90)]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var seg := 144
		for k in cut.size()-1:
			var a: Vector2 = cut[k]
			var b: Vector2 = cut[k+1]
			var nrm := Vector2(-(b-a).y, (b-a).x).normalized()
			for j in seg:
				var t0 := TAU*j/seg
				var t1 := TAU*(j+1)/seg
				# Cast in 5 m panels: a shadowed joint between them, some panels settled a little.
				for v in [[a,t0],[b,t0],[b,t1],[a,t0],[b,t1],[a,t1]]:
					st.set_normal(Vector3(cos(v[1])*nrm.x, nrm.y, sin(v[1])*nrm.x))
					st.add_vertex(Vector3(cos(v[1])*v[0].x, v[0].y, sin(v[1])*v[0].x))
		var wall := MeshInstance3D.new()
		wall.name = "shaft"
		wall.mesh = st.commit()
		wall.material_override = concrete
		wall.position = at
		add_child(wall)
		var n := int(TAU*r/5.2)
		for k in n:
			var a := TAU*k/n
			var out := Vector3(cos(a), 0, sin(a))
			var turn := Basis(Vector3.UP, -a+PI/2)
			# Rusted rib plates on the outside; gaps where they have torn away.
			if fmod(k*.618+r*.13, 1.) < .78:
				ribs.append(Transform3D(turn, at+out*(r+9.6)+Vector3(0,-4.6,0)))
		var m := int(TAU*(r+3.9)/2.4)
		for k in m:
			if fmod(floor(k/7.)*.381+r*.07, 1.) > .7: continue
			var a := TAU*k/m
			var out := Vector3(cos(a), 0, sin(a))
			posts.append(Transform3D(Basis.IDENTITY, at+out*(r+3.9)+Vector3(0,.55,0)))
			for y in [.55, 1.08]: rails.append(Transform3D(Basis(Vector3.UP, -a-TAU*.5/m+PI/2).scaled_local(Vector3(2.45,1,1)), at+out.rotated(Vector3.UP, -TAU*.5/m)*(r+3.9)+Vector3(0,y,0)))
	_multi(self, rib, ribs, plate)
	_multi(self, post, posts, steel("rail", "blue_metal_plate", "8b8e8a", "", 1.5, .8, .3, .4))
	_multi(self, rail, rails, steel("rail", "blue_metal_plate", "8b8e8a", "", 1.5, .8, .3, .4))
	landmarks.shafts = get_node("shaft")

func _columns(at: Vector3):
	# Three fluted columns rising from the deep, one broken. The second sailing ship lies
	# across the capital of the tallest, the size of a toy against it.
	var drum := CylinderMesh.new()
	drum.top_radius = 7.
	drum.bottom_radius = 7.4
	drum.height = 9.2
	drum.radial_segments = 40
	var capital := BoxMesh.new()
	capital.size = Vector3(19, 5, 19)
	var stone := _colossal("column", 1., Vector3(.22,.24,.22))
	var tops := [-100., -124., -153.]
	var spots := []
	for i in 3:
		var c: Vector3 = at + Vector3([0., 34., -28.][i], 0, [0., 22., 30.][i])
		var y := -330.
		var k := 0
		while y < tops[i]:
			spots.append(Transform3D(Basis.from_euler(Vector3(0, k*.4, 0)), Vector3(c.x+sin(k*1.7)*.1, y+4.6, c.z)))
			y += 9.35
			k += 1
		if i < 2:
			var cap := MeshInstance3D.new()
			cap.mesh = capital
			cap.material_override = stone
			cap.position = Vector3(c.x, y+2.5, c.z)
			add_child(cap)
		if i == 0:
			landmarks.perched = relic("dutch_ship_large_02/dutch_ship_large_02_2k.gltf", self,
				Transform3D(Basis.from_euler(Vector3(.2, .9, -.35)), Vector3(c.x, y+7.5, c.z)), .5, .9, .7)
	_multi(self, drum, spots, stone)

func _whale():
	# Something whale-sized, far off, moving slowly on its own business. Only ever a shape.
	var Life = load("res://scripts/rooms/dive/life.gd")
	var body := MeshInstance3D.new()
	body.mesh = Life.whale_mesh()
	body.scale = Vector3.ONE*28.
	body.material_override = Life.whale_skin()
	whale.add_child(body)
	add_child(whale)
	process_mode = Node.PROCESS_MODE_INHERIT

func _process(dt: float):
	if not is_visible_in_tree(): return
	whale_t += dt
	# A slow circle in open water east of the wreck, 44 m down, about 1.3 m/s.
	# Its route is checked against every structure in tests/bodycam_test.gd.
	var a := whale_t*.045 + 1.
	whale.position = Vector3(110.+cos(a)*30., -185.+3.*sin(whale_t*.05), -450.+sin(a)*30.)
	whale.rotation.y = -a
	whale.rotation.z = .04*sin(whale_t*.3)
