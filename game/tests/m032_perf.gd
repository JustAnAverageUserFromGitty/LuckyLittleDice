extends SceneTree
## Frame times of the M032 take in real time, worn tape on. Run windowed and alone (nothing else on
## the GPU) with APPDATA inside .wipe-check/m032/. Prints average, 95th percentile and worst frame.
const MARKS := {"cabin, June talking": 20., "getting up, mirror live": 70., "deck, storm": 92., "mask, storm": 119.}
var room
var table

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m032/"):
		quit(2)
		return
	call_deferred("begin")

func begin():
	table = load("res://main.tscn").instantiate()
	table.save_path = "user://test_save.json"
	table.skip_menu = true
	root.add_child(table)
	table.menus.outside_ok = false
	table.mic.allowed = false
	table.menus.camera_filter = 2
	table.tut = -1
	table.phase = "shop"
	table._gen_shop()
	table.refresh()
	await process_frame
	table.dive_armed = true
	table._dive_shop(2.6)
	for i in 6: await process_frame
	room = table.dive_room
	if not is_instance_valid(room):
		print("M032 launch failure")
		quit(2)
		return
	room.set_process(false)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var time := 0.
	for label in MARKS:
		while time < MARKS[label]:
			frame(1./30.)
			time += 1./30.
		for i in 40: await step()
		var samples := []
		var from := Time.get_ticks_usec()
		while Time.get_ticks_usec()-from < 3500000:
			var a := Time.get_ticks_usec()
			await step()
			samples.append((Time.get_ticks_usec()-a)/1000.)
		time = room.sequence.time
		samples.sort()
		var sum := 0.
		for s in samples: sum += s
		print("PERF %s: avg %.2f ms, 95%% %.2f ms, worst %.2f ms, %d frames at %s" % [label, sum/samples.size(), samples[int(samples.size()*.95)], samples[-1], samples.size(), root.size])
	room.sequence.finish("leave")
	room.set_process(true)
	for i in 4000:
		if not is_instance_valid(room): break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(table)
	quit(0)

var _tick := 0
func step():
	await process_frame
	var now := Time.get_ticks_usec()
	var dt := clampf((now-_tick)/1000000., .0005, .1) if _tick else .016
	_tick = now
	frame(dt)

func frame(dt: float):
	if room.unfocused:
		room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.sequence._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	room.last_tick = Time.get_ticks_msec()
	room._process(dt)
