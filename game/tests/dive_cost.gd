extends SceneTree
## What costs time at one place in the dive. Usage: -s tests/dive_cost.gd -- METRES [yaw,pitch]
## Run windowed and alone, APPDATA inside .wipe-check/m008/. Prints processor and graphics time with
## each part switched off in turn.
var room
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m008/"):
		quit(2)
		return
	call_deferred("begin")

func begin():
	var args := OS.get_cmdline_user_args()
	var s := float(args[0])
	var turn: PackedFloat64Array = args[1].split_floats(",") if args.size()>1 else PackedFloat64Array([0.,10.])
	var m = load("res://main.tscn").instantiate()
	m.save_path = "user://test_save.json"
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.menus.camera_filter = 0
	m.open_dive("Dive")
	for i in 6: await process_frame
	room = m.dive_room
	room.guide = false
	var here: Vector3 = room.line_at(s)+Vector3(.8,.5,0)
	var ahead: Vector3 = room.line_at(s+12.)-room.line_at(s)
	room.reached = s
	room.acts.settle(room.acts.act_at(s,false))
	var hold := func():
		if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.resting = false
		room.cam.position = here
		room.velocity = Vector3.ZERO
		room.yaw = atan2(-ahead.x,-ahead.z)+deg_to_rad(turn[0])
		room.pitch = deg_to_rad(turn[1])
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	for v in room.find_children("*","SubViewport",true,false): RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(), true)
	var life = room.world.life
	var off := {"everything on": [], "fish": [life.far_fish], "statue": [room.world.wreck.stages.statue], "beam": [room.beam], "torch": [room.torch, room.spill],
		"moon": [room.moon], "dust snow rush": [room.world.dust, room.world.snow, room.world.rush], "water planes": room.water_planes}
	if OS.get_environment("PLAIN") != "":
		for part in room.world.wreck.stages.statue.find_children("*","MeshInstance3D",true,false):
			if OS.get_environment("PLAIN") == "1": part.material_override = StandardMaterial3D.new()
			else:
				var tiny := ImageTexture.create_from_image(Image.create(4,4,true,Image.FORMAT_RGB8))
				for slot in ["grain","relief"]: part.material_override.set_shader_parameter(slot, tiny)
	for i in 90:
		hold.call()
		await process_frame
	for name in off:
		var was := []
		var cpu := 0.
		var gpu := 0.
		var frames := 0.
		for i in 60:
			hold.call()
			if i == 10: frames = -Time.get_ticks_usec()
			for node in off[name]:
				if i == 0: was.append(node.visible)
				node.visible = false
			await process_frame
			if i < 10: continue
			for v in [root]+room.find_children("*","SubViewport",true,false):
				cpu += RenderingServer.viewport_get_measured_render_time_cpu(v.get_viewport_rid())
				gpu += RenderingServer.viewport_get_measured_render_time_gpu(v.get_viewport_rid())
		frames += Time.get_ticks_usec()
		for i in off[name].size(): off[name][i].visible = was[i]
		print("COST without %-16s frame %.1f ms   render cpu %.1f   gpu %.1f   script %.1f   physics %.1f"%[name,frames/50000.,cpu/50.,gpu/50.,Performance.get_monitor(Performance.TIME_PROCESS)*1000.,Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.])
	quit(0)
