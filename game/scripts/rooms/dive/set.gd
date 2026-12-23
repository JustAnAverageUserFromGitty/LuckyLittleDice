extends Node3D
const Hand = preload("res://scripts/rooms/hands.gd")
## Release 003 Phase 2: the mitten lies about 200 m down. The mooring model was built around the
## old spot; everything of it except the boat is moved down with OLD_DROP -> DROP.
const OLD_DROP := Vector3(0,-40,-52)
const DROP := Vector3(2,-196,-590)
## The shot line the diver follows from the boat. Each stretch shows one thing at a time:
## the sailing wreck on a deck, then the container ship's hull, the platform, the stone figure,
## the shark's crossing, then the mooring's own rope to the mitten. About 650 m, roughly ten
## minutes down at a calm fin pace. The last two points are the mooring rope itself.
const LINE := [Vector3(0,-2,0), Vector3(2,-16,-24), Vector3(-8,-38,-70), Vector3(-8,-48,-120),
	Vector3(-14,-66,-200), Vector3(-16,-86,-320), Vector3(-26,-92,-400), Vector3(-22,-104,-444),
	Vector3(-6,-120,-512), Vector3(1,-157.5,-540), Vector3(1,-196,-589)]
var bottom := Node3D.new()           # the mooring weight, the intake and the stone hands
var cabin := Node3D.new()
var sea := Node3D.new()
var shark := preload("res://scripts/rooms/dive/shark.gd").new()
var june := preload("res://scripts/rooms/dive/june.gd").new()
var pink: Node3D
var clock := Label3D.new()
var fish: Node3D
var eye := preload("res://scripts/rooms/dive/eye.gd").new()
var life := preload("res://scripts/rooms/dive/life.gd").new()
var giants := []
var silhouette: Node3D
var weather := {}
var beacon := OmniLight3D.new()     # the red strobe on the mooring weight
var beacon_glow := []
var snow := CPUParticles3D.new()     # marine snow: specks that only the torch shows
var wreck := preload("res://scripts/rooms/dive/wreck.gd").new()

func patina(key:String, color:Color, wood:=false, deep:=false) -> ShaderMaterial:
	if not weather.has(key):
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://scripts/rooms/dive/weather.gdshader")
		paint.set_shader_parameter("grain",preload("res://assets/wooden_planks_Diffuse.jpg") if wood else preload("res://assets/dive/stone_diff.jpg"))
		paint.set_shader_parameter("relief",preload("res://assets/wooden_planks_nor_gl.jpg") if wood else preload("res://assets/dive/stone_nor.jpg"))
		paint.set_shader_parameter("size",.21 if deep else 1.2)
		paint.set_shader_parameter("base",Vector3(color.r,color.g,color.b))
		paint.set_shader_parameter("oxidation",.12 if wood else .87)
		paint.set_shader_parameter("moss",1. if deep else .51)
		weather[key] = paint
	return weather[key]

func model(parent:Node, asset:String, p:=Vector3.ZERO) -> Node3D:
	var item:Node3D = load("res://assets/dive/"+asset+".glb").instantiate()
	parent.add_child(item)
	item.position=p
	for obj in item.find_children("*","MeshInstance3D",true,false):
		var mat = obj.get_active_material(0)
		var key:String = mat.resource_name
		if key.begins_with("lit"):
			var glow = mat.duplicate()
			glow.emission_enabled = true
			glow.emission = mat.albedo_color
			glow.emission_energy_multiplier = 1.6
			obj.material_override = glow
			if key.contains("ff6233"):
				beacon_glow.append(glow)
				beacon.position = obj.global_transform*obj.get_aabb().get_center() if obj.is_inside_tree() else obj.position
		elif key=="cf9377" or asset in ["jumper","sleeve","trousers","mitten"]:
			var thread := ShaderMaterial.new()
			thread.shader = preload("res://scripts/rooms/dive/fiber.gdshader")
			thread.set_shader_parameter("dye",mat.albedo_color)
			thread.set_shader_parameter("skin",key=="cf9377")
			obj.material_override=thread
		elif asset=="leviathan" and not key.begins_with("glass"):
			var hide_mat:=ShaderMaterial.new()
			hide_mat.shader=preload("res://scripts/rooms/dive/shark.gdshader")
			obj.material_override=hide_mat
			obj.extra_cull_margin=5
		elif asset=="ocean":
			var wet:=ShaderMaterial.new()
			wet.shader=preload("res://scripts/rooms/dive/waves.gdshader")
			obj.material_override=wet
		elif asset in ["mooring","cabin","intake"]:
			obj.material_override=patina(key,mat.albedo_color,key.begins_with("oak"),asset=="intake")
		elif asset=="glass":
			var drops:=ShaderMaterial.new()
			drops.shader=preload("res://scripts/rooms/dive/rain.gdshader")
			obj.material_override=drops
	return item

func light(parent: Node, p: Vector3, c: String, energy: float, reach: float):
	var l := OmniLight3D.new()
	parent.add_child(l)
	l.position = p
	l.light_color = Color(c)
	l.light_energy = energy
	l.omni_range = reach
	return l

## The one she lost: knitted by the same hands as the one she still has (tools/build_people.py, rooms/knit.gdshader).
func mitten(parent: Node) -> Node3D:
	var it: Node3D = preload("res://assets/people/mitten.glb").instantiate()
	parent.add_child(it)
	var wool := ShaderMaterial.new()
	wool.shader = preload("res://scripts/rooms/knit.gdshader")
	var how := {"tone": Color("#c8476e"), "own": 1, "gauge": Vector2(.0045, .0034), "cuff": .046, "heart": 1., "wet": .7}
	for k in how: wool.set_shader_parameter(k, how[k])
	for m in it.find_children("*", "MeshInstance3D", true, false): m.material_override = wool
	return it

var ashore := false                   # the small old cabin is made too: only without the film on the boat (cinema/)
## Made in steps, so the window goes on answering: `rest` is the room's breathe().
func build(rest: Callable, with_cabin: bool):
	add_child(cabin)
	add_child(sea)
	if with_cabin: _cabin()
	await rest.call()
	sea.add_child(shark)
	# Our own sculpt for both the crossing and the stare; the licence-pending trial model is not loaded.
	shark.dress()
	await rest.call()
	sea.add_child(life)
	await life.build(rest)
	life.rock.material_override = wreck._colossal("reef", 1., Vector3(.15,.155,.135))
	await wreck._solid(life.rock.get_parent(), rest)
	await rest.call()
	_relics()
	await rest.call()
	fish=life.shoal(sea, Vector3(-9,-11,-20), 170, .26, 1.1, 3.5, 8.5, 2.2)
	await rest.call()
	var moor := model(sea,"mooring")
	# Move the mooring weight and its rope down to the new depth; the boat stays on the surface.
	for obj in moor.find_children("*","MeshInstance3D",true,false):
		if (obj.global_transform*obj.get_aabb()).get_center().y < -5.: obj.global_position += DROP-OLD_DROP
	if beacon.position!=Vector3.ZERO: beacon.position += DROP-OLD_DROP
	sea.add_child(bottom)
	# Far below and behind the mitten, clear of the two hands.
	var mouth := model(bottom,"intake",DROP+Vector3(0,-64,-58))
	mouth.scale = Vector3.ONE*1.9
	for part in mouth.find_children("*","MeshInstance3D",true,false):
		part.material_override = wreck._colossal("intake", 1., Vector3(.27,.33,.31), 0., .25)
	await rest.call()
	# No floodlights on the giant things: only the torch, the boat and the beacon light the sea.
	light(sea,Vector3(0,-1.35,0),"fff2bb",2.6,9)
	for s in [-1,1]:
		var rig := Node3D.new()
		bottom.add_child(rig)
		# Each hand has its own side: open, 60 m long, reaching up past the mitten and never
		# touching it, each other or the mouth behind (checked in tests/dive_test.gd).
		rig.position = DROP+Vector3(s*44,-34 if s<0 else -41,-16)
		rig.scale = Vector3.ONE*300
		rig.rotation = Vector3(1.39,.3*s,-s*.34)
		var hand = Hand.new().make(s)
		rig.add_child(hand)
		hand.fold(.28,.2,.9)
		giants.append(hand)
		for obj in hand.model.find_children("*","MeshInstance3D",true,false):
			obj.material_override=wreck._colossal("bighand", obj.global_basis.get_scale().x, Vector3(.44,.5,.48))
		await rest.call()
	await wreck._solid(bottom, rest)
	sea.add_child(eye)
	await rest.call()
	eye.position = Vector3(17.5,-172,-563)
	pink = mitten(sea)
	pink.position = DROP+Vector3(0,.07,.04)
	pink.rotation.z = .4
	sea.add_child(beacon)
	if beacon.position==Vector3.ZERO: beacon.position = DROP+Vector3(-.97,.1,0)
	beacon.light_color = Color("ff2a14")
	beacon.omni_range = 7.5
	beacon.omni_attenuation = 1.6
	beacon.light_volumetric_fog_energy = 2.2
	_snow()
	_haze()
	await rest.call()
	_line()
	await rest.call()
	sea.add_child(wreck)
	await wreck.build(rest)
	sea.hide()

func _cabin():
	ashore = true
	model(cabin,"cabin")
	model(cabin,"ocean")
	model(cabin,"glass")
	cabin.add_child(clock)
	clock.position = Vector3(1.41,.87,-1.606)
	clock.pixel_size = .00175
	clock.font_size = 62
	clock.modulate = Color("ff7241")
	clock.outline_size = 0
	light(cabin,Vector3(-1.29,1.19,-1.51),"ffae59",.86,4).shadow_enabled = true
	light(cabin,Vector3(.61,1.6,-2.04),"70b5ed",.63,3)
	light(cabin,Vector3(.38,1.36,.52),"ffcfad",.22,2.6)
	cabin.add_child(june)
	june.build(self)
	silhouette=model(cabin,"shadow")
	var rain := CPUParticles3D.new()
	cabin.add_child(rain)
	rain.position=Vector3(0,3,-3.9)
	rain.amount=970
	rain.lifetime=.55
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(4,.3,1.61)
	rain.gravity=Vector3(1,-5,0)
	rain.direction=Vector3(.14,-1,0)
	rain.spread=6
	rain.initial_velocity_min=6
	rain.initial_velocity_max=8
	rain.mesh=QuadMesh.new()
	rain.mesh.size=Vector2(.003,.12)
	rain.mesh.material=StandardMaterial3D.new()
	rain.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	rain.mesh.material.albedo_color=Color("476177")

## Our own wreckage (tools/build_relics.py): a whale's skeleton, an anchor, a diving helmet and
## amphorae on the pinnacle, then a field of old contact mines on their chains below the rig.
var mines := Node3D.new()
func _relics():
	sea.add_child(mines)
	var top := Node3D.new()
	life.rock.add_child(top)
	var iron := wreck._colossal("iron", 1., Vector3(.15,.14,.13), 0., 1.)
	var brass := wreck._colossal("brass", 1., Vector3(.17,.16,.085), 0., .25)
	var bone := wreck._colossal("bone", 1., Vector3(.40,.37,.29), 0., .12)
	var clay := wreck._colossal("clay", 1., Vector3(.26,.125,.07), 0., 0.)
	for job in [[iron,.32,Vector4(.7,1.5,.5,1.3)],[brass,.09,Vector4(1.,.35,.5,.9)],[bone,.2,Vector4(.75,.3,.15,.8)],[clay,.13,Vector4(.8,0.,.7,1.1)]]:
		job[0].set_shader_parameter("unit", job[1])
		job[0].set_shader_parameter("crusted", job[2])
	_relic("whalebones", top, Vector3(.6,.25,0), Vector3(0,.6,.02), 1., bone)
	_relic("anchor", top, Vector3(-5.4,1.5,-4.4), Vector3(.5,.7,1.15), .8, iron)
	_relic("helmet", top, Vector3(-5.6,.35,2.2), Vector3(.25,-1.9,.3), 1.15, brass)
	_relic("amphorae", top, Vector3(-4.3,.1,3.9), Vector3(0,.4,0), 1.25, clay)
	var link := TorusMesh.new()
	link.inner_radius = .055
	link.outer_radius = .095
	link.rings = 12
	link.ring_segments = 8
	var links := []
	var n := 0
	for at in [Vector3(-11,-101,-447),Vector3(-30,-108,-457),Vector3(-6,-112,-465),Vector3(-24,-115,-476),Vector3(3,-106,-458),Vector3(-12,-124,-482),Vector3(-38,-104,-470),Vector3(8,-121,-478),Vector3(-21,-97,-466)]:
		_relic("mine", mines, at, Vector3(.12*sin(n*2.),n*1.3,.1*cos(n*3.)), 2.2, iron)
		var y: float = at.y-1.62
		while y > -262.:
			links.append(Transform3D(Basis.from_euler(Vector3(PI*.5,0,0)).rotated(Vector3.UP,PI*.5*(links.size()%2)).scaled(Vector3(1,1.5,1)), Vector3(at.x,y,at.z)))
			y -= .21
		n += 1
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = link
	mm.instance_count = links.size()
	for i in links.size(): mm.set_instance_transform(i, links[i])
	var chain := MultiMeshInstance3D.new()
	chain.multimesh = mm
	chain.material_override = iron
	mines.add_child(chain)

func _relic(asset: String, parent: Node3D, at: Vector3, turn: Vector3, big: float, paint: Material):
	var item: Node3D = load("res://assets/dive/%s.glb"%asset).instantiate()
	parent.add_child(item)
	item.position = at
	item.rotation = turn
	item.scale = Vector3.ONE*big
	for part in item.find_children("*","MeshInstance3D",true,false): part.material_override = paint
	wreck._solid(item)

## Tiny suspended specks, much denser than the snow, only near the lens.
var dust := CPUParticles3D.new()
## The shot line: 14 mm yellow polypropylene, the one ordinary, human-made thing the diver can
## always find. It sags a little between its weights and carries a depth tag every 10 m.
func _line():
	var rope := CylinderMesh.new()
	rope.top_radius = .007
	rope.bottom_radius = .007
	rope.height = 1.
	rope.rings = 1
	rope.material = _sway_paint(Color(.62,.52,.22), .95, 1.)
	rope.radial_segments = 10
	var tag := BoxMesh.new()
	tag.size = Vector3(.06,.12,.004)
	tag.material = _sway_paint(Color(.85,.84,.8), .6)
	var pieces := []
	var tags := []
	var next_tag := 10.
	# A smooth curve through the line's points (Catmull-Rom), never a kink, with a little slack
	# hanging between them. The current moves it in the vertex shader.
	# It comes down from its float beside the boat, an arm's length in front of him where he goes in.
	var pts: Array = [Vector3(.64,-1.9,-.60)]+LINE.slice(1, LINE.size()-1)
	var prev: Vector3 = Vector3(.62,.5,-.45)
	for i in pts.size()-1:
		var p0: Vector3 = pts[maxi(i-1, 0)]
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[i+1]
		var p3: Vector3 = pts[mini(i+2, pts.size()-1)] if i+2 < pts.size() else LINE[-1]
		var n := maxi(4, ceili(p1.distance_to(p2)/(1.2 if i>0 else .4)))
		for k in range(1, n+1):
			var u := float(k)/n
			var p := 0.5*((2.*p1)+(p2-p0)*u+(2.*p0-5.*p1+4.*p2-p3)*u*u+(3.*p1-p0-3.*p2+p3)*u*u*u)
			p += Vector3.DOWN*sin(PI*u)*p1.distance_to(p2)*.015
			if i==0:                                   # straight down from the float at first, then away
				p = p1.bezier_interpolate(p1+Vector3(.02,-4.,-.2), p2-(p3-p1)/6., p2, u) if k>0 else p1
			var d := p-prev
			var up := d.normalized()
			var side := up.cross(Vector3.RIGHT if absf(up.x) < .9 else Vector3.FORWARD).normalized()
			pieces.append(Transform3D(Basis(side, up*d.length(), side.cross(up)), (p+prev)*.5))
			if -p.y >= next_tag:
				tags.append(Transform3D(Basis(side, up, side.cross(up)), p+side*.012))
				next_tag += 10.
			prev = p
	_line_meshes(rope, pieces, tag, tags)

## A rope in water never hangs still: a slow sway along its length, strongest mid-water, with
## the boat end and the weighted end steady. Offsets depend only on world position, so the
## pieces stay joined.
func _sway_paint(c: Color, rough: float, laid := 0.) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = """
shader_type spatial;
render_mode world_vertex_coords;
uniform vec3 tint;
uniform float rough;
uniform float laid;       // three strands, seen from near by
void vertex() {
	float y = VERTEX.y;
	float amp = .6*sin(3.14159*clamp((-y-2.)/155., 0., 1.));
	VERTEX.x += amp*sin(TIME*.21+y*.05)+.08*amp*sin(TIME*1.3+y*.6);
	VERTEX.z += .8*amp*sin(TIME*.16+y*.037+1.7);
}
void fragment() {
	float strand = fract(UV.x*3.+UV.y*52.);
	float near = laid*clamp(1.4-fwidth(UV.y*52.)*2.2, 0., 1.);
	ALBEDO = tint*mix(1., .30+.95*smoothstep(0., .3, strand)*smoothstep(1., .7, strand), near);
	ROUGHNESS = rough;
}
void light() {
	// Capped, so the line beside the lens never burns into a white bar under the torch.
	vec3 l = LIGHT_COLOR*ATTENUATION/PI;
	float m = max(l.r, max(l.g, l.b));
	DIFFUSE_LIGHT += l*clamp(dot(NORMAL, LIGHT), 0., 1.)*(.55/(.55+m));
}
"""
	paint.set_shader_parameter("tint", Vector3(c.r, c.g, c.b))
	paint.set_shader_parameter("rough", rough)
	paint.set_shader_parameter("laid", laid)
	return paint

func _line_meshes(rope: Mesh, pieces: Array, tag: Mesh, tags: Array):
	for job in [[rope, pieces], [tag, tags]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = job[0]
		mm.instance_count = job[1].size()
		for i in job[1].size(): mm.set_instance_transform(i, job[1][i])
		var inst := MultiMeshInstance3D.new()
		inst.multimesh = mm
		sea.add_child(inst)

## White specks carried past him fast: they say how quickly he is going down. The room pushes
## them harder while the dark closes.
var rush := CPUParticles3D.new()
func _rush():
	sea.add_child(rush)
	rush.local_coords = false
	rush.amount = 2400
	rush.lifetime = 3.6
	rush.preprocess = 3.6
	rush.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rush.emission_box_extents = Vector3(7,5,7.5)
	rush.direction = Vector3(.12,.62,.78)
	rush.spread = 9
	rush.gravity = Vector3.ZERO
	rush.initial_velocity_min = 2.2
	rush.initial_velocity_max = 5.5
	rush.angle_min = -180.
	rush.angle_max = 180.
	rush.scale_amount_min = .4
	rush.scale_amount_max = 1.5
	rush.visibility_aabb = AABB(Vector3(-60,-60,-60),Vector3(120,120,120))
	rush.mesh = flake(.021, Color(.9,.95,.97,.85), 13.)

func _haze():
	_rush()
	sea.add_child(dust)
	dust.local_coords = false
	dust.amount = 5200
	dust.angle_min = -180.
	dust.angle_max = 180.
	dust.angular_velocity_min = -9.
	dust.angular_velocity_max = 9.
	dust.lifetime = 10
	dust.preprocess = 10
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(2.4,1.6,3.8)
	dust.spread = 180
	dust.gravity = Vector3(.018,-.004,.01)
	dust.initial_velocity_min = .003
	dust.initial_velocity_max = .03
	dust.scale_amount_min = .3
	dust.scale_amount_max = 1.8
	dust.visibility_aabb = AABB(Vector3(-60,-60,-60),Vector3(120,120,120))
	dust.mesh = flake(.0085, Color(.72,.79,.76,.6), 6.)
	# Clouds of fine sediment: the torch beam thickens and thins as it passes through them.
	var cloud := FogVolume.new()
	sea.add_child(cloud)
	cloud.position = Vector3(-10,-120,-320)
	cloud.size = Vector3(280,250,700)
	var mat := FogMaterial.new()
	mat.density = .004
	mat.albedo = Color(.62,.7,.66)
	mat.edge_fade = .3
	var tex := NoiseTexture3D.new()
	tex.width = 64
	tex.height = 48
	tex.depth = 64
	tex.seamless = true
	var noise := FastNoiseLite.new()
	noise.frequency = .045
	noise.fractal_octaves = 3
	tex.noise = noise
	mat.density_texture = tex
	cloud.material = mat

## mode: 0 flashing (about once every 1.6 s, never faster than 1 Hz), 1 slow pulse, 2 steady.
func strobe(t: float, mode: int):
	var on := 1.
	if mode==0: on = 1.-smoothstep(.0,.14,fposmod(t,1.6))
	elif mode==1: on = .2+.8*pow(.5+.5*sin(t*TAU/3.2),2.)
	else: on = .75
	beacon.light_energy = 3.2*on
	for glow in beacon_glow: glow.emission_energy_multiplier = .15+4.*on

func _snow():
	sea.add_child(snow)
	snow.local_coords = false
	snow.amount = 2600
	snow.angle_min = -180.
	snow.angle_max = 180.
	snow.angular_velocity_min = -9.
	snow.angular_velocity_max = 9.
	snow.lifetime = 14
	snow.preprocess = 14
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(3.2,2.4,5.)
	snow.direction = Vector3(0,-1,0)
	snow.spread = 180
	snow.gravity = Vector3(.022,-.01,.012)     # a slow current: specks drift past, they don't hang like stars
	snow.initial_velocity_min = .005
	snow.initial_velocity_max = .05
	snow.scale_amount_min = .25
	snow.scale_amount_max = 2.6
	snow.visibility_aabb = AABB(Vector3(-60,-60,-60),Vector3(120,120,120))
	snow.mesh = flake(0.0099, Color(.75,.8,.74,.7), 7.)

## A soft, slightly irregular flake facing the lens: lit only by the torch, so specks appear
## where the beam is and vanish outside it. Close ones are large and soft, like out-of-focus
## particles in footage.
static var flake_tex: Texture2D
func flake(size: float, tint: Color, gone := 9.) -> QuadMesh:
	if flake_tex == null:
		var img := Image.create(64,64,false,Image.FORMAT_RGBA8)
		var rag := FastNoiseLite.new()
		rag.frequency = .06
		rag.fractal_octaves = 3
		for y in 64:
			for x in 64:
				# Ragged clumps and strings of detritus, as in survey footage, not round dots.
				var r := (Vector2(x,y)-Vector2(31.5,31.5)).length()/32.
				var n := .5+.5*rag.get_noise_2d(x*1.6,y*.9)
				img.set_pixel(x,y,Color(1,1,1,clampf(smoothstep(.34,.66,n+.28*(1.-2.*r)),0,1)*(1.-smoothstep(.55,1.,r))))
		img.generate_mipmaps()
		flake_tex = ImageTexture.create_from_image(img)
	var q := QuadMesh.new()
	q.size = Vector2(size,size)
	# Lit only by flares and the beacon, with a cap (see flake.gdshader), so nothing hangs in the
	# dark like stars. Specks thin out with distance and are gone by `gone` metres.
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/rooms/dive/flake.gdshader")
	m.set_shader_parameter("shape", flake_tex)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("gone", gone)
	q.material = m
	return q
