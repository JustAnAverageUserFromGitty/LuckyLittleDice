extends RefCounted
## Desktop lighting and set dressing. The encounter owns all nodes and audio.
const WEAR = preload("res://scripts/workshop_wear.gdshader")
const PATINA = preload("res://assets/hall_diff.jpg")
const GRIT = preload("res://assets/hall_nor_gl.jpg")
const DRAWING = preload("res://assets/night/june_bo.svg")

static func dress(model: Node3D) -> void:
	for surface in model.find_children("*","MeshInstance3D",true,false):
		var old := surface.get_active_material(0) as StandardMaterial3D
		if old == null:
			continue
		if "filament" in surface.name or "clerestory" in surface.name:
			var glow := StandardMaterial3D.new()
			glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			glow.albedo_color = Color(5.6,3.2,1.45)
			if "clerestory" in surface.name:
				glow.albedo_color = Color(.52,.65,.81)
			surface.material_override = glow
			surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			continue
		var mat := ShaderMaterial.new()
		mat.shader = WEAR
		mat.set_shader_parameter("pigment",old.albedo_color)
		mat.set_shader_parameter("metal",old.metallic)
		mat.set_shader_parameter("matte",old.roughness)
		mat.set_shader_parameter("aged","enamel" in surface.name or "oak" in surface.name or "graphite" in surface.name)
		mat.set_shader_parameter("cloth","detail" not in surface.name)
		mat.set_shader_parameter("patina",PATINA)
		mat.set_shader_parameter("grit",GRIT)
		surface.material_override = mat

static func memory(view: SubViewport) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = DRAWING
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.roughness = .94
	var sheet := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(.474,.576)
	mesh.material = mat
	sheet.mesh = mesh
	sheet.position = Vector3(.279,1.51,-21.141)
	sheet.rotation.z = -.041
	view.add_child(sheet)
	return sheet

static func atmosphere(env: Environment) -> void:
	env.ambient_light_color = Color("899abc")
	env.ambient_light_energy = .09
	env.fog_enabled = true
	env.fog_light_color = Color("556477")
	env.fog_light_energy = .23
	env.fog_density = .025
	if RenderingServer.get_current_rendering_method() != "forward_plus":
		return
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.16
	env.tonemap_white = 4.2
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = .022
	env.volumetric_fog_albedo = Color("b2b6bd")
	env.volumetric_fog_anisotropy = .42
	env.volumetric_fog_length = 23
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_temporal_reprojection_amount = .68
	env.ssao_enabled = true
	env.ssao_radius = .47
	env.ssao_intensity = 3.4
	env.ssil_enabled = true
	env.ssil_radius = 1.26
	env.ssil_intensity = 1.05
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.glow_enabled = true
	env.glow_intensity = .46
	env.glow_bloom = .035
	env.glow_hdr_threshold = 1.15

# The ridges, dim spill and off-centre reflector are projected on actual surfaces.
static func reflector() -> Texture2D:
	var img := Image.create(256,256,false,Image.FORMAT_RGBA8)
	for y in 256:
		for x in 256:
			var p := Vector2(x-127.5,y-127.5)/128.0
			var d := p.length()
			var a := p.angle()
			var rr := d+.008*sin(a*9.0)+.003*sin(a*34.0)
			var hot := 1.0-smoothstep(.12,.36,(p-Vector2(.018,.022)).length())
			var spill := (.49+.03*sin(rr*41.0))*(1.0-smoothstep(.46,.95,d))
			var rim := .14*exp(-absf(rr-.69)*82.0)+.08*exp(-absf(rr-.54)*46.0)
			var value := minf(1,hot*.53+spill+rim)
			img.set_pixel(x,y,Color(value,value*.984,value*.95,1))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

static func mullions() -> Texture2D:
	var img := Image.create(192,192,false,Image.FORMAT_RGBA8)
	for y in 192:
		for x in 192:
			var u := x/192.0
			var v := y/192.0
			var crossbar := minf(absf(fposmod(u*7.0+.27,1)-.5),absf(fposmod(v*3.0,1)-.5))
			var shade := smoothstep(.039,.073,crossbar)
			if x>110 and x<159 and absf(y-72+.5*(x-133))<6:
				shade *= .05
			img.set_pixel(x,y,Color(shade,shade,shade,1))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

static func motes(view: SubViewport) -> void:
	var dust := GPUParticles3D.new()
	var sim := ParticleProcessMaterial.new()
	sim.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	sim.emission_box_extents = Vector3(4.0,1.88,12.6)
	sim.direction = Vector3(.45,-.3,.11)
	sim.spread = 82
	sim.initial_velocity_min = .015
	sim.initial_velocity_max = .067
	sim.gravity = Vector3(0,-.005,0)
	sim.scale_min = .32
	sim.scale_max = 1.0
	var speck := QuadMesh.new()
	speck.size = Vector2(.004,.004)
	var mat := StandardMaterial3D.new()
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(.78,.74,.68,.48)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	speck.material = mat
	dust.process_material = sim
	dust.draw_pass_1 = speck
	dust.amount = 1750
	dust.lifetime = 9
	dust.preprocess = 2
	dust.visibility_aabb = AABB(Vector3(-5,-3,-14),Vector3(10,6,28))
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust.position = Vector3(0,2,-10.7)
	view.add_child(dust)
