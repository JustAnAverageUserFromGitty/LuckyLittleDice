extends SceneTree
## Promotional screenshots: the mannequin in the Marco Polo room and the ocean dive.
## Run windowed at 1920x1080 with APPDATA inside .wipe-check/m008/ and SHOTS=<folder>.
## The trial shark is never shown (its licence is unconfirmed).
var m
var r
var folder := ""

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m008/"):
		quit(2)
		return
	folder = OS.get_environment("SHOTS")
	call_deferred("go")

func shot(name: String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+"/"+name+".png")
	print("saved ", name)

func frames(n: int):
	for i in n: await process_frame

func go():
	m = load("res://main.tscn").instantiate()
	m.save_path = "user://test_save.json"
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.tut = -1
	await marco()
	if OS.get_environment("ONLY") != "marco":
		await dive(0)
		await dive(2)
	quit(0)

## The mannequin, frozen in the dark as Marco is called; then closer.
func marco():
	if not m.fears.open_room("MARCO",true): return
	r = m.meta.hall
	while not r.visible: await process_frame
	# Past the first hint, which stays up for 4.5 s.
	while r.t < r.controls_at+10.5: await process_frame
	r.seeker.config.sight = 0.
	var s = r.seeker
	for view in [["marco_mannequin_far", Vector2(0,-10.4)], ["marco_mannequin_near", Vector2(0,-6.9)], ["marco_mannequin_close", Vector2(0,-4.6)], ["marco_mannequin_face", Vector2(0,-3.3)]]:
		s.at = view[1]; s.from = view[1]; s.to = view[1]; s.lurch = 1; s.route = []; s.facing = Vector2(0,1); s.gap = 99
		r.cam.position = Vector3(.1,1.38,-2.2)
		r.yaw = 0.
		r.line_until = 0.   # no caption in the picture
		await frames(24)
		await shot(view[0])
	r.leave(false)
	for i in 400:
		if not is_instance_valid(m.meta.hall): break
		await process_frame

func pose(at: Vector3, look: Vector3):
	var d := (look-at).normalized()
	r.cam.position = at
	r.pitch = asin(d.y)
	r.yaw = atan2(-d.x,-d.z)
	r.velocity = Vector3.ZERO
	r.cam_kit.started = false

func advance(seconds: float):
	for i in roundi(seconds/.05):
		if r.unfocused: r._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		r.resting = false
		r.last_tick = Time.get_ticks_msec()
		r._process(.05)
		if i%4 == 0: await process_frame

func flare(burn := 12.):
	if not (r.flare and r.flare.lit()):
		r.flares_left = 12
		r.light_flare()
	r.flare.burn = burn

## The dive with the Clean camera (shapes read best), then a few with Worn tape.
func dive(filter: int):
	var tag := "clean" if filter == 0 else "tape"
	m.menus.camera_filter = filter
	m.open_dive("Dive")
	await frames(6)
	r = m.dive_room
	r.guide = false
	await advance(1.)
	# Jumping in: the title, the dark, the flare just struck.
	pose(Vector3(0,-6,-4), Vector3(0,-7,-14))
	flare(.6)
	await advance(.5)
	await shot("dive_%s_title_flare" % tag)
	r.fear_card.hide()
	r.reached = 1e4
	var marks: Dictionary = r.world.wreck.landmarks
	var head: Vector3 = marks.statue.global_position+Vector3.UP*1.62*marks.statue.scale.y
	var views := [
		["dive_hull_rising", Vector3(-8,-95,-148), Vector3(14,-35,-150)],
		["dive_hull_plating", Vector3(1,-58,-83), Vector3(13,-58,-83)],
		["dive_stern_name", Vector3(21,-58,-36), Vector3(24,-58,-50)],
		["dive_jacket_in_the_dark", Vector3(-18,-132,-402), Vector3(-62,-74,-430)],
		["dive_statue_face", head+Vector3(34,-22,38), head+Vector3(0,-10,0)],
		["dive_line_and_giant", r.DROP+Vector3(4,-2,10), head+Vector3(0,-30,0)],
		["dive_mitten_bottom", r.DROP+Vector3(1.2,1.4,3.2), r.DROP],
		["dive_line_below", r.line_at(r.line_len[3])+Vector3(1.2,1.,0), r.line_at(r.line_len[3]+30.)],
	]
	for v in views:
		if filter == 2 and not v[0] in ["dive_hull_rising", "dive_mitten_bottom", "dive_stern_name"]: continue
		v[0] = v[0].replace("dive_", "dive_%s_" % tag)
		pose(v[1], v[2])
		flare()
		await advance(1.6)
		await shot(v[0])
	# A dropped flare sinking along the hull, lighting it on the way down.
	if filter == 0:
		pose(Vector3(3,-54,-120), Vector3(7,-62,-122))
		flare()
		r.drop_flare()
		await advance(2.5)
		var sinking: Vector3 = r.dropped[-1].global_position if r.dropped.size() > 0 else Vector3(7,-62,-122)
		pose(r.cam.position, sinking)
		await advance(.2)
		await shot("dive_clean_dropped_flare")
	r.leave(false)
	for i in 400:
		if not is_instance_valid(m.dive_room): break
		await process_frame
