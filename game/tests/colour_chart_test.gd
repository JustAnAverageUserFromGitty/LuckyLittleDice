extends SceneTree
## Release 003: measures how the night water changes known colours in front of the torch.
## Eight patches (white, grey, container red, blue paint, machinery yellow, wood, bronze, mitten pink)
## at 1.5, 3, 6 and 12 m, for several water and camera settings. Prints the linear colour of each
## patch as the 3D view sees it, then multiplied by the camera's white balance. Saves pictures.
## Run windowed, with APPDATA pointing inside .wipe-check/m008/, and --audio-driver Dummy.
var m
var room
const OUT := "res://../.wipe-check/m008/chart_"
const PATCHES := [["white",Color(.9,.9,.88)],["grey",Color(.46,.46,.46)],["red",Color(.55,.16,.12)],["blue",Color(.13,.25,.37)],
	["yellow",Color(.78,.6,.12)],["wood",Color(.42,.28,.16)],["bronze",Color(.55,.4,.22)],["pink",Color(.9,.55,.65)]]
const SPOT := Vector3(-12,-14,-165)

func advance(seconds: float, step := .05):
	for i in roundi(seconds/step):
		if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.resting = false
		room.last_tick = Time.get_ticks_msec()
		room._process(step)
		if i%4==0: await process_frame

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m008/"):
		quit(2)
		return
	call_deferred("exercise")

func exercise():
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.menus.camera_filter = 0
	m.open_dive("Dive")
	for i in 6: await process_frame
	room = m.dive_room
	room.guide = false
	# Bench for the retired dive torch (Gate 1); the dive itself is now lit by flares.
	room.torch.visible = true
	room.spill.visible = true
	await advance(4.)
	room.world.wreck.whale.visible = false
	room.world.snow.visible = false
	room.world.dust.visible = false
	var chart := Node3D.new()
	room.world.add_child(chart)
	var cards := []
	for i in PATCHES.size():
		var card := MeshInstance3D.new()
		card.mesh = QuadMesh.new()
		var mat := StandardMaterial3D.new()
		mat.albedo_color = PATCHES[i][1]
		mat.roughness = .85
		card.material_override = mat
		chart.add_child(card)
		cards.append(card)
	var env: Environment = room.cam.environment
	var kit_mat: ShaderMaterial = room.cam_kit.mat
	var variants := {
		"A_current": func():
			kit_mat.set_shader_parameter("balance", Vector3.ONE)
			room.absorb.set_shader_parameter("extinction", Vector3(.17,.055,.048)),
		"B_neutral_haze": func():
			env.volumetric_fog_albedo = Color(.74,.75,.72)
			room.torch.light_volumetric_fog_energy = 1.6
			room.spill.light_volumetric_fog_energy = .3,
		"C_white_balance": func():
			kit_mat.set_shader_parameter("balance", Vector3(1.2,1.,.92)),
		"D_chosen_less_red_loss": func():
			room.absorb.set_shader_parameter("extinction", Vector3(.12,.06,.042)),
	}
	for v in variants:
		variants[v].call()
		var b = kit_mat.get_shader_parameter("balance")
		var balance: Vector3 = b if b is Vector3 else Vector3.ONE
		for d: float in [1.5,3.,6.,12.]:
			room.cam.position = SPOT
			room.pitch = 0.
			room.yaw = 0.
			room.velocity = Vector3.ZERO
			room.cam_kit.started = false
			await advance(.6)
			var fwd: Vector3 = -room.cam.global_basis.z
			var right: Vector3 = room.cam.global_basis.x
			var size: float = .075*d
			for i in cards.size():
				var c: MeshInstance3D = cards[i]
				c.mesh.size = Vector2(size*.92,size*.92)
				c.global_position = room.cam.global_position+fwd*d+right*(i-3.5)*size-room.cam.global_basis.y*.05*d
				c.look_at(room.cam.global_position, Vector3.UP)
				c.rotate_object_local(Vector3.UP, PI)
			await advance(1.2)
			for i in 3: await process_frame
			await RenderingServer.frame_post_draw
			var view_img: Image = room.view.get_texture().get_image()
			var line := "%s %4.1fm" % [v, d]
			for i in cards.size():
				var p: Vector2 = room.cam.unproject_position(cards[i].global_position)
				var px := Vector2i(clampi(int(p.x),0,view_img.get_width()-1), clampi(int(p.y),0,view_img.get_height()-1))
				var s := Color(0,0,0)
				for oy in [-1,0,1]:
					for ox in [-1,0,1]:
						s += view_img.get_pixel(clampi(px.x+ox,0,view_img.get_width()-1), clampi(px.y+oy,0,view_img.get_height()-1))
				s = s/9.
				var lin := s.srgb_to_linear()
				line += "  %s %.3f/%.3f/%.3f" % [PATCHES[i][0], lin.r*balance.x, lin.g*balance.y, lin.b*balance.z]
			print(line)
			if d==3.:
				root.get_texture().get_image().save_png(OUT+v+".png")
	room.leave(false)
	for i in 300:
		if not is_instance_valid(m.dive_room): break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(m)
	quit(0)
