extends SceneTree
## Release 003: auto exposure in motion under several camera settings (gain limit, target).
## Run windowed, with APPDATA pointing inside .wipe-check/m008/, and --audio-driver Dummy.
var m
var room
const OUT := "res://../.wipe-check/m008/exposure_"
const SETS := [[520.,.32]]

func advance(seconds: float, step := 1./60.):
	# One rendered frame per step: auto exposure adapts in real frame time (run with --fixed-fps 60).
	for i in roundi(seconds/step):
		if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.resting = false
		room.last_tick = Time.get_ticks_msec()
		room._process(step)
		await process_frame

func pose(at: Vector3, look: Vector3):
	var d := (look-at).normalized()
	room.cam.position = at
	room.pitch = asin(d.y)
	room.yaw = atan2(-d.x,-d.z)
	room.velocity = Vector3.ZERO
	room.cam_kit.started = false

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
	await advance(4.)
	room.world.shark.visible = false
	var attrs: CameraAttributesPractical = room.cam.attributes
	for set in SETS:
		attrs.auto_exposure_max_sensitivity = set[0]
		attrs.auto_exposure_scale = set[1]
		var line := "iso %d target %.2f:" % [set[0], set[1]]
		var at := Vector3(13,-37,-45)
		for step in 44:
			var t := step*.25
			var k := smoothstep(3.,4.,t)*(1.-smoothstep(7.,8.,t))
			var y := lerp_angle(PI*.5, -PI*.5, k)
			room.cam.position = at
			room.pitch = 0.
			room.yaw = y
			room.velocity = Vector3.ZERO
			room.cam_kit.started = true
			room.cam_kit.look = Vector3(0., y, 0.)
			await advance(.25)
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			if step==2: im.save_png(OUT+"iso%d_t%.2f_water.png"%[set[0],set[1]])
			if step==26: im.save_png(OUT+"iso%d_t%.2f_hull.png"%[set[0],set[1]])
			im.resize(64,36)
			var sum := 0.
			for yy in 36:
				for x in 64:
					var c := im.get_pixel(x,yy)
					sum += (c.r+c.g+c.b)/3.
			line += " %d" % roundi(sum/(64*36)*255.)
		print(line)
	room.leave(false)
	for i in 300:
		if not is_instance_valid(m.dive_room): break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(m)
	quit(0)
