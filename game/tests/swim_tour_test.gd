extends SceneTree
## Release 003: a scripted swim through the ocean using the real swim rules (kick and glide),
## for gameplay recordings and frame-time measurement. Two legs, picked with a user argument:
##   -- leg=1   descent, hull, containers        -- leg=2   platform ladder, statue, shark
## Run windowed, APPDATA inside .wipe-check/m008/, --audio-driver Dummy. Add --write-movie to record.
var m
var room
var times := []

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m008/"):
		quit(2)
		return
	call_deferred("exercise")

func exercise():
	var leg := "1"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("leg="): leg = a.substr(4)
	var short := "tide" in OS.get_cmdline_user_args()   # the shorter swim, to compare
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.menus.camera_filter = 0
	m.menus.short_dive_test = short
	m.open_dive("Dive")
	for i in 6: await process_frame
	room = m.dive_room
	for i in 900:
		if not room.line_len.is_empty() and room.is_node_ready(): break
		await process_frame
	if room.line_len.is_empty():
		print("FAIL the dive never finished building")
		quit(1)
		return
	room.guide = false
	# Phase 2: follow the shot line, 1 m off it, a stop every 24 m looking a little ahead.
	# leg=1 covers the first half of the line, leg=2 the second, leg=all the whole descent.
	var total: float = room.line_len[-1]
	var from := 0. if leg in ["1","all"] else total*.5
	var to_s := total if leg in ["2","all"] else total*.5
	if "-" in leg:                    # leg=540-600: only that stretch, in metres
		from = float(leg.split("-")[0])
		to_s = float(leg.split("-")[1])
	var route := []
	var s := from+24.
	while s < to_s:
		route.append([room.line_at(s)+Vector3(1,0,0), room.line_at(s+18.)])
		s += 24.
	if not "-" in leg: route.append([room.DROP+Vector3(0,1.4,2.4), room.DROP])
	room.cam.position = room.line_at(from)+Vector3(1,-1,0)
	room.reached = from
	var game_t := 0.
	room.pitch = 0.
	room.yaw = 0.
	var last := Time.get_ticks_usec()
	for i in 20: await process_frame
	for stop in route:
		var goal: Vector3 = stop[0]
		var look: Vector3 = stop[1]
		var t := 0.
		while t < 26.:
			var dt := 1./60.
			if not (room.flare and room.flare.lit()): room.light_flare()
			var to: Vector3 = goal-room.cam.position
			if to.length() < 2.5: break
			# Look where the swimmer is heading, turning toward the sight as it gets close.
			var aim: Vector3 = (look-room.cam.position).normalized().lerp(to.normalized(), clampf(to.length()/30.,0.,.6)).normalized()
			room.yaw = lerp_angle(room.yaw, atan2(-aim.x,-aim.z), 1.-exp(-dt*1.4))
			room.pitch = lerpf(room.pitch, asin(clampf(aim.y,-1.,1.)), 1.-exp(-dt*1.4))
			var flat := Basis(Vector3.UP, room.yaw).inverse()*Vector3(to.x,0,to.z)
			room.autopilot = Vector3(clampf(flat.x/6.,-1,1), clampf(to.y/5.,-1,1), clampf(flat.z/6.,-1,1)) if to.length() > 2.5 else Vector3.ZERO
			if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
			room.resting = false
			await process_frame
			var now := Time.get_ticks_usec()
			times.append((now-last)/1000.)
			if now-last > 45000: print("slow frame %.0f ms at %.0f m, act '%s' murk %.2f"%[(now-last)/1000.,room.line_progress(room.cam.position),room.acts.now,room.acts.murk])
			last = now
			t += dt
			game_t += dt
		room.autopilot = Vector3.ZERO
		# Glide on for a moment; real divers stop and look far more than this.
		game_t += 20./60.
		for i in 20:
			await process_frame
			var now := Time.get_ticks_usec()
			times.append((now-last)/1000.)
			if now-last > 45000: print("slow frame %.0f ms at %.0f m, act '%s' murk %.2f"%[(now-last)/1000.,room.line_progress(room.cam.position),room.acts.now,room.acts.murk])
			last = now
	times.sort()
	var n := times.size()
	var mean := 0.
	for x in times: mean += x
	mean /= n
	print("tour leg %s: %d frames, mean %.2f ms (%.1f fps), 95th %.2f ms, 99th %.2f ms, worst %.2f ms" % [leg, n, mean, 1000./mean, times[int(n*.95)], times[int(n*.99)], times[n-1]])
	print("descent: %.0f s of game time (%.1f min), %d flares used, ends %.1f m from the mitten" % [game_t, game_t/60., 12-room.flares_left, room.cam.position.distance_to(room.DROP)])
	print("video adapter: ", RenderingServer.get_video_adapter_name(), " | window ", DisplayServer.window_get_size(), " | 3D view ", room.view.size)
	room.leave(false)
	for i in 300:
		if not is_instance_valid(m.dive_room): break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(m)
	quit(0)
