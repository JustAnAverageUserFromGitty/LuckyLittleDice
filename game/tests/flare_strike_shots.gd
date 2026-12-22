extends SceneTree
## Frames of the father lighting a flare in the dive (F), holding it, and the flare burning out.
## Run windowed with APPDATA inside .wipe-check/m008/. Saves fs_*.png beside the other benches.
var m
var room
var failed := false
const OUT := "res://../.wipe-check/m008/fs_"

func check(ok: bool, what: String):
	if not ok:
		printerr("FAIL ",what)
		failed = true
	else: print("PASS ",what)

func snap(tag: String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+tag+".png")

func advance(seconds: float, step := 1./30.):
	for i in roundi(seconds/step):
		if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.resting = false
		room.last_tick = Time.get_ticks_msec()
		room._process(step)
		await process_frame

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m008/"):
		quit(2)
		return
	call_deferred("go")

func go():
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
	room.set_process(false)    # this bench drives the room's clock itself
	await advance(7.)          # past the title card
	room.cam.position = Vector3(0,-6,-4)
	room.pitch = -.1
	room.yaw = 0.
	room.velocity = Vector3.ZERO
	await advance(2.)
	var left: int = room.flares_left
	check(room.light_flare(), "F starts lighting a flare")
	check(not room.light_flare(), "a second F while lighting does nothing")
	var marks := [.2,.45,.7,.9,1.1,1.36,1.5,1.66,1.85,2.2,2.7]
	var s := 0.
	for i in marks.size():
		await advance(marks[i]-s)
		s = marks[i]
		await snap("%02d_%.2f" % [i, s])
	check(room.flare.lit() and room.flares_left == left-1, "lit on the second stroke, one flare used")
	check(room.flare_hand.visible and not room.strike_hand.visible, "held in the left hand, right hand away")
	# Near the end of its life: sputtering, then out and let go.
	room.flare.burn = room.flare.LIFE-6.
	await advance(2.)
	await snap("20_sputter")
	await advance(4.6)
	await snap("21_dying")
	await advance(5.)
	check(room.flare == null and room.dropped.size() > 0, "a burnt-out flare is let go")
	await snap("22_let_go")
	await advance(1.)
	await snap("23_dark")
	room.set_process(true)
	room.leave(false)
	for i in 400:
		if not is_instance_valid(m.dive_room): break
		await process_frame
	print("flare strike done ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
