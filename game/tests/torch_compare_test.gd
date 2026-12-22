extends SceneTree
## Release 003: the same views with several torch beams, to choose one by comparison.
## Run windowed, with APPDATA pointing inside .wipe-check/m008/, and --audio-driver Dummy.
var m
var room
const OUT := "res://../.wipe-check/m008/torch_"
const BEAMS := {
	"T1_gate1": {"angle":21., "soft":.55, "power":13., "spill":.7},
	"T5_chosen_soft_core": {"angle":30., "soft":.75, "power":15., "spill":.9},
}

func advance(seconds: float, step := .05):
	for i in roundi(seconds/step):
		if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.resting = false
		room.last_tick = Time.get_ticks_msec()
		room._process(step)
		if i%4==0: await process_frame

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
	# Bench for the retired dive torch (Gate 1); the dive itself is now lit by flares.
	room.torch.visible = true
	room.spill.visible = true
	await advance(4.)
	var views := [["hull5", Vector3(19,-36,-45), Vector3(25,-37,-45)], ["hull9", Vector3(15,-36,-45), Vector3(25,-37,-45)],
		["boxes", Vector3(24,-20,-60), Vector3(33,-26,-66)]]
	for b in BEAMS:
		var beam: Dictionary = BEAMS[b]
		room.torch.spot_angle = beam.angle
		room.torch.spot_angle_attenuation = beam.soft
		room.torch_power = beam.power
		room.spill.light_energy = beam.spill
		for v in views:
			pose(v[1], v[2])
			await advance(1.4)
			for i in 3: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT+b+"_"+v[0]+".png")
	room.leave(false)
	for i in 300:
		if not is_instance_valid(m.dive_room): break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(m)
	quit(0)
