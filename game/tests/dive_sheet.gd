extends SceneTree
## Photograph the dive at chosen places on the shot line, as the player would see it.
## Usage: godot --path game -s tests/dive_sheet.gd -- PREFIX s,yaw,pitch,flare[,crossing] ...
##   s metres along the line; yaw in degrees off the line's own heading; pitch in degrees;
##   flare 1 lit, 0 dark. FILTER=0..2 picks the tape (default 0). APPDATA inside .wipe-check/m008/.
const DIR := "res://../.wipe-check/m008/"
var room
var table
var day := false

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m008/"):
		quit(2)
		return
	call_deferred("begin")

func begin():
	var args := OS.get_cmdline_user_args()
	table = load("res://main.tscn").instantiate()
	table.save_path = "user://test_save.json"
	table.skip_menu = true
	root.add_child(table)
	table.menus.outside_ok = false
	table.mic.allowed = false
	table.menus.camera_filter = int(OS.get_environment("FILTER")) if OS.get_environment("FILTER") != "" else 0
	table.tut = -1
	await process_frame
	table.open_dive("Dive")
	for i in 6: await process_frame
	room = table.dive_room
	room.set_process(false)
	room.guide = false
	for i in 30: await frame(1./30.)
	if OS.get_environment("DAY") != "":
		# Shape review only, never what the player sees: clear water and a bright key light.
		for plane in room.water_planes: plane.visible = false
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-38, 40, 0)
		sun.light_energy = 2.2
		room.world.sea.add_child(sun)
		room.cam.far = 1500.
		room.cam.environment.volumetric_fog_enabled = false
		day = true
	room.black = OS.get_environment("BLACK") != ""
	room.blackness = 1. if room.black else 0.
	if OS.get_environment("HANDS") != "":   # hands only, brightly lit, to judge a grip
		var key_light := DirectionalLight3D.new()
		key_light.light_cull_mask = 1 << 1
		key_light.light_energy = 1.5
		key_light.rotation_degrees = Vector3(-40,-25,0)
		room.cam.add_child(key_light)
	if OS.get_environment("LAMP") == "0": room.lamp(false)
	for a in args.slice(1):
		var v := a.split_floats(",")
		var s: float = v[0]
		var here: Vector3 = room.line_at(s)
		var ahead: Vector3 = room.line_at(s+12.)-here
		room.cam.position = here+Vector3(.8,.5,0)
		room.velocity = Vector3.ZERO
		room.reached = maxf(room.reached, s)
		if v.size() > 4: room.crossing = v[4]
		if v[3] > 0. and not (room.flare and room.flare.lit()):
			room.flares_left = 12
			room.light_flare()
			room.flare.ignite()
			room.flare.burn = 4.
		elif v[3] <= 0. and room.flare:
			room.drop_flare()
			for f in room.dropped: f.queue_free()
			room.dropped.clear()
		room.collected = v.size() > 5 and v[5] >= 0.
		if not room.collected: room.staring = -1.
		var want: String = room.acts.act_at(s, room.collected)
		if v.size() > 5 and v[5] >= 0. and v[5] < 40.: want = "face"
		room.reel = s
		room.acts.settle(want)
		var lit := OS.get_environment("LIT")
		if lit != "":            # LIT=-1 seeping in, 0 shape, .5 half lit, 2 the dark closing
			room.acts.lit = clampf(float(lit),0.,1.)
			room.acts.veil = 1. if float(lit) < 0. else 0.
		for i in 75:
			room.yaw = atan2(-ahead.x, -ahead.z)+deg_to_rad(v[1])
			room.pitch = deg_to_rad(v[2])
			room.cam.position = here+Vector3(.8,.5,0)
			room.title_in = 1e6
			if v.size() > 4: room.crossing = v[4]
			if v.size() > 5:
				room.staring = v[5]-(74-i)/30.
				room.reel = s if v[5] >= 40. else 1e3
			if v.size() > 6 and v[6] >= 0.:
				room.world.life.whale.show()
				room.world.life.whale_s = v[6]-(74-i)/30.
			if lit != "":
				room.acts.lit = clampf(float(lit),0.,1.)
				room.acts.veil = .5 if float(lit) < 0. else 0.
				room.acts.murk = .6 if float(lit) > 1. else 0.
			await frame(1./30.)
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png(DIR+args[0]+"_%03d_%d_%d_%d.png" % [int(s), int(v[1]), int(v[2]), int(v[3])])
		print("SHOT s %.0f depth %.0f gain %.2f" % [s, -here.y, room.cam_kit.gain])
	room.leave(false)
	room.set_process(true)
	for i in 600:
		if not is_instance_valid(room): break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(table)
	quit(0)

func frame(dt: float):
	if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	room.last_tick = Time.get_ticks_msec()
	room._process(dt)
	if day: room.cam.environment.ambient_light_energy = 1.2
	await process_frame
