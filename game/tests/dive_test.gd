extends SceneTree
var m
var room
var failed := false

func check(ok: bool, what: String):
	if not ok:
		printerr("FAIL ",what)
		failed=true
	else: print("PASS ",what)

func snap(tag: String):
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	im.resize(800,450)
	im.save_png("res://../.wipe-check/m008/"+tag+".png")
	# Resume input on the game thread, outside the renderer's post-draw callback.
	await process_frame

func key(code: int, down := true):
	# Offscreen windows may lose OS focus during captures. Simulate refocusing
	# before scripted input without taking focus from the user's desktop.
	if is_instance_valid(room) and room.unfocused:
		room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func jump(label: String):
	m.menus.toggle_dev()
	for b in m.menus.dev_panel.find_children("*","Button",true,false):
		if b.text==label:
			b.pressed.emit()
			return
	check(false,"button "+label)

func advance(seconds: float):
	for i in roundi(seconds*20):
		room.last_tick = Time.get_ticks_msec()
		room._process(.05)

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m008/"):
		quit(2)
		return
	call_deferred("exercise")

func exercise():
	var lines = preload("res://scripts/rooms/dive/lines.gd")
	check(lines.duration(59).contains("even gone for a minute") and lines.duration(60).ends_with("1 minute.") and lines.duration(1199).contains("19 minutes") and lines.duration(1200).contains("hour") and lines.duration(3600).contains("June"),"time thresholds")
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	print("loading test")
	m.save_path = "user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.tut = -1
	m.phase = "shop"
	m._gen_shop()
	m.refresh()
	if "--baseline" in OS.get_cmdline_user_args():
		m.queue_free()
		for i in 5: await process_frame
		quit()
		return
	var items = m.shop.duplicate(true)
	var money = m.coins
	jump("Arm next shop")
	m._dive_shop(2.6)
	for i in 6: await process_frame
	room = m.dive_room
	check(is_instance_valid(room),"shop entry")
	if not is_instance_valid(room):
		quit(1)
		return
	for i in 900:                              # rooms load behind the table (core/room_prep.gd)
		if room.visible and (not "take" in room or room.room_started): break
		await process_frame
	room.set_process(false)
	room.unfocused = false
	print("shop loaded")
	check(room.scene=="Shop" and room.snapshot.visible,"shop held")
	await snap("shop")
	var cinematic:bool="take" in room
	advance(14.72 if cinematic else 7.5)
	var figure=room.take.june if cinematic else room.world.silhouette
	check(figure.is_visible_in_tree() and room.soundscape.whisper.playing,"opening anomaly")
	advance(4.8)
	check(room.scene=="Opening" and room.spoken.text.contains("June"),"wake subtitles")
	await snap("wake")
	advance(127.5 if cinematic else 95)
	check(room.scene=="Dive" and not m.mic.live,"dive without mic")
	advance(2)
	await snap("water")
	check(room.soundscape.calls[0].stream.save_to_wav("res://../.wipe-check/m008/hull.wav")==OK,"render cue sample")
	var before = room.submerged
	key(KEY_P)
	advance(2)
	key(KEY_P,false)
	key(KEY_P)
	key(KEY_P,false)
	room.unfocused = true
	advance(2)
	room.unfocused = false
	m.menus.settings_panel.show()
	advance(2)
	m.menus.settings_panel.hide()
	room.last_tick=1
	room._process(9.)
	check(is_equal_approx(before,room.submerged),"pause, settings, unfocus, suspend")
	key(KEY_W)
	advance(5.4)
	room.pitch = 0
	key(KEY_W,false)
	check(room.reached>1.,"swim along the line")
	check(room.lamp_on and room.torch.visible,"flashlight on at the start")
	tap(KEY_T)
	check(not room.lamp_on and not room.torch.visible and not room.beam.visible,"flashlight off")
	tap(KEY_T)
	check(room.lamp_on and room.beam.visible,"flashlight back on")
	var before_moon: float = room.moon.light_energy
	tap(KEY_N)
	advance(2)
	check(room.blackness==1. and room.moon.light_energy<before_moon*.1,"black water")
	tap(KEY_N)
	advance(2)
	check(room.blackness==0.,"normal water again")
	tap(KEY_F)
	advance(3)
	check(room.flare!=null and room.flare.lit() and room.flares_left==11,"red flare lit beside the flashlight")
	check(in_fist(room.flare_hand,room.flare),"flare stick lies inside the closed fist")
	check(in_fist(room.lamp_hand,room.lamp_hand.get_node("lamp")),"flashlight lies inside the closed fist")
	check(statue_behind()>10.,"the statue stands clear behind the mouth, the hands and the mitten")
	check(face_off_line()>4.,"the shark face never cuts through the line")
	check(giant_hands_apart()>8.,"the two giant hands keep clear of each other and the mitten")
	var dim := []
	for deep in [20.,60.,100.,150.,196.]:
		room._water(deep)
		dim.append(room.moon.light_energy)
	check(range(1,5).all(func(i): return dim[i]<dim[i-1]),"darker with every stage down")
	if "--shadow" in OS.get_cmdline_user_args():
		# Only what passes above after the whale: before, under it, and once it has gone.
		room.acts.put("")
		room.cam.position = room.line_at(262.)
		room.yaw = PI
		room.pitch = .25
		advance(2.)
		await snap("above0")
		room.cam.position = room.line_at(272.)
		var least: float = room.moon.light_energy
		var taken := 0.
		for i in 8:
			advance(2.)
			least = minf(least,room.moon.light_energy)
			taken = maxf(taken,room.over)
			await snap("above%d"%(i+1))
			print("ABOVE ",i," over ",snappedf(room.over,.01)," moon ",snappedf(room.moon.light_energy,.001)," act ",room.acts.now," at ",snappedf(room.line_progress(room.cam.position),1.))
		check(taken>.55 and room.over==0. and least<room.moon.light_energy,"something above takes the light and gives it back")
		quit(1 if failed else 0)
		return
	# Phase 2: the dive is a ten-minute line; skip ahead along it instead of swimming it all.
	check(not room.world.wreck.stages.statue.visible,"far stages hidden at the start")
	room.cam.position = room.line_at(room.line_len[7]+32.)
	for i in 60:
		if room.acts.now=="shark": break
		advance(.5)
	advance(1.)
	check(room.crossing>0 and room.acts.now=="shark" and shown()=="","the shark has the water to itself")
	check(one_at_a_time(),"one thing at a time, all the way down and up")
	room.cam.position = room.line_at(room.line_len[8])
	room.yaw = PI*.5
	room.pitch = .35
	for i in 80:
		if room.soundscape.heard.has(0): break
		advance(.5)
	await snap("shark")
	check(room.soundscape.heard.has(0),"shark cue")
	if "--sample" in OS.get_cmdline_user_args():
		var started := Time.get_ticks_usec()
		for frame in 120:
			await process_frame
			room._process(.001)
		print("RENDER 120 frames, mean ms ",(Time.get_ticks_usec()-started)/120000.)
	var shark_x: float = room.world.shark.position.x
	room.cam.position = room.DROP+Vector3(0,9,15)
	var to: Vector3 = (room.DROP-room.cam.position).normalized()
	room.yaw = atan2(-to.x,-to.z)
	room.pitch = asin(to.y)
	room.autopilot = Vector3(0,0,-1)
	for i in 120:
		if room.cam.position.distance_to(room.DROP)<1.9: break
		advance(.5)
	room.autopilot = Vector3.ZERO
	advance(1)
	await snap("deep")
	check(room.soundscape.heard.size()==4 and room.world.shark.position.x>shark_x,"independent crossing and both hands plus intake")
	print("position ",room.cam.position)
	check(room.cam.position.distance_to(room.DROP)<2.25,"reached glove")
	key(KEY_E)
	await process_frame
	key(KEY_E,false)
	check(room.collected,"take glove")
	# The winch tows the diver up the line; it must take five minutes or less.
	var up := 0.
	while up<330. and room.cam.position.distance_to(room.BOAT)>=3.:
		advance(1.)
		up += 1.
	print("ascent seconds ",up)
	check(up<=300.,"winch ascent within five minutes")
	# Towed up under the boat: look straight up at its hull.
	room.pitch = 1.4
	advance(1.5)
	check(room.soundscape.heard.size()==5,"return hull cue")
	key(KEY_E)
	await process_frame
	key(KEY_E,false)
	check(room.scene=="Ending","board")
	if room.scene!="Ending":
		quit(1)
		return
	advance(21.75)
	await snap("return")
	advance(14)
	room.set_process(true)
	for i in 120:
		if not is_instance_valid(room): break
		if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		await process_frame
	check(m.phase=="shop" and m.shop==items and m.coins==money and m.can_process(),"shop restored")
	for label in ["Opening","Dive","Shark","Mitten","Ending","Return"]:
		jump("To shop" if label=="Return" else label)
		for i in 4: await process_frame
		room=m.dive_room
		check(is_instance_valid(room) and room.entry==label,label)
		for i in 900:
			if not is_instance_valid(room) or room.visible: break
			await process_frame
		if label!="Return" and is_instance_valid(room): room.leave(false)
		# Leaving plays 1.5 s of static; slower machines need more than 120 frames for it.
		for i in 400:
			if not is_instance_valid(room): break
			await process_frame
	m.next_round()
	await process_frame
	check(m.phase=="play","next round")
	m.menus.open_mic_test()
	for phase in ["silence","whisper","speech","loud"]:
		m.menus.mic_test._stage(phase,"listening")
		await process_frame
		check(m.menus.mic_test.mascot.phase==phase,phase)
	await snap("mic")
	check(m.menus.mic_test.get_global_rect().end.y<=360,"mic fits")
	m.menus.mic_test.close()
	var effects = m.mic.effects
	effects.on = true
	effects.use("underwater")
	effects.start(44100)
	var tones := PackedVector2Array()
	tones.resize(128)
	tones.fill(Vector2(.1,.1))
	for i in 16: effects.feed(tones,.2,.1)
	check(effects.out!=null and effects.rest>0,"synthetic feedback guard")
	effects.stop()
	await preload("res://tests/finish_audio.gd").drain(m)
	quit(1 if failed else 0)

func tap(code: int):
	key(code)
	key(code,false)

## Smallest gap in metres between any joint of one giant hand and the other hand or the mitten.
func giant_hands_apart() -> float:
	var joints := []
	for hand in room.world.giants:
		var found := []
		for bones in hand.find_children("*","Skeleton3D",true,false):
			for i in bones.get_bone_count(): found.append(bones.global_transform*bones.get_bone_global_pose(i).origin)
		if found.is_empty():
			for part in hand.find_children("*","Node3D",true,false): found.append(part.global_position)
		joints.append(found)
	var gap := 1e9
	for a in joints[0]:
		for b in joints[1]: gap = minf(gap, a.distance_to(b))
	for side in joints:
		for a in side: gap = minf(gap, a.distance_to(room.DROP))
	print("giant hands: %d and %d joints, smallest gap %.1f m"%[joints[0].size(),joints[1].size(),gap])
	return gap

## Names of the big things in the water now.
func shown() -> String:
	var out := []
	for name in room.acts.all:
		for node in room.acts.all[name]:
			if node.is_visible_in_tree() and not out.has(name): out.append(name)
	out.sort()
	return ",".join(out)

## Walk both directions without the water: each act shows only its own nodes, every change passes
## through full darkness, and each vanishing asks for exactly one sound.
func one_at_a_time() -> bool:
	var Acts = load("res://scripts/rooms/dive/acts.gd")
	var ok := true
	for rising in [false,true]:
		var acts = Acts.new()
		acts.down = room.acts.down
		acts.up = room.acts.up
		acts.all = room.acts.all
		# The way up begins with the mitten just taken: the hands are already there and fully lit.
		acts.settle("hands" if rising else "")
		var gone := 0
		var dark := 0
		var seen := ["hands"] if rising else []
		var s := 644. if rising else 0.
		while s >= 0. and s <= 644.:
			var before: String = acts.now
			var said: String = acts.step(acts.act_at(s,rising),acts.wanted_light(s,rising),.1)
			if said=="gone": gone += 1
			if said=="dark": dark += 1
			if acts.now!=before:
				# Leaves only in full darkness; arrives only dissolved in the haze and unlit.
				if acts.now=="" and acts.murk<1.: ok = false
				if acts.now!="":
					seen.append(acts.now)
					if acts.veil<1. or acts.lit>0.: ok = false
			elif acts.now!="" and seen.size() and acts.lit<1. and said=="gone" and not acts.now in ["shark","whale"]:
				printerr("%s never fully lit: %.2f"%[acts.now,acts.lit])
				ok = false
			var names := shown()
			if names!="" and names!=acts.now: ok = false
			s += (-.25 if rising else .11)
		print("acts %s: %s, %d booms"%["up" if rising else "down",seen,gone])
		if gone!=dark or gone<seen.size()-1 or seen.size()!=(acts.up if rising else acts.down).size(): ok = false
	room.acts.put("shark")
	return ok

## Every finger must curl round the stick: base and last joint on opposite sides of it, and no
## joint further from its axis than a fingers width past the surface (stick radius 2 cm).
func in_fist(hand: Node3D, stick: Node3D) -> bool:
	var axis: Vector3 = (stick.global_basis.y if stick==room.flare else stick.global_basis.z).normalized()
	var ok := true
	for finger in ["index","middle","ring","little"]:
		var far := 0.
		var sides := []
		for k in 3:
			var joint: Vector3 = (hand.bones.global_transform*hand.bones.get_bone_global_pose(hand.bones.find_bone(finger+str(k)))).origin-stick.global_position
			joint -= axis*joint.dot(axis)
			far = maxf(far, joint.length())
			sides.append(joint.normalized())
		if far>.045 or sides[0].dot(sides[2])>.3:
			printerr("%s: %.3f m from the stick, %.2f"%[finger,far,sides[0].dot(sides[2])])
			ok = false
	return ok

## Metres of open water between the statue's front and the back of everything at the bottom of the
## line, at the depths where they could hide each other (down to 340 m).
func statue_behind() -> float:
	var front := -1e9
	for part in room.world.wreck.stages.statue.find_children("*","MeshInstance3D",true,false):
		for v in part.mesh.get_faces():
			var w: Vector3 = part.global_transform*v
			if w.y>-340.: front = maxf(front, w.z)
	var back: float = room.DROP.z
	for part in room.world.bottom.find_children("*","MeshInstance3D",true,false):
		var b: AABB = part.global_transform*part.get_aabb()
		if b.size.length()<400.: back = minf(back, b.position.z)
	print("statue front z %.0f, back of the mouth and hands z %.0f"%[front,back])
	return back-front

## Closest the shark's head and body come to the shot line while it looks at him, in metres, for
## every place on the way up where it can appear.
func face_off_line() -> float:
	var shark = room.world.shark
	var keep: Transform3D = shark.transform
	var was: bool = shark.visible
	var nearest := 1e9
	for s in range(480,601,20):
		for k in 40:
			shark.stare(room.line_at(s), float(k))
			var back: Transform3D = shark.global_transform.affine_inverse()
			for m in range(0,645,4):
				var q: Vector3 = back*room.line_at(m)
				var behind: float = shark.LENGTH*.5-q.x        # metres behind the nose
				if behind<-8.:             # still in front of the nose
					nearest = minf(nearest, -behind)
					continue
				if behind>shark.LENGTH: continue
				var girth: float = shark.SIZE*.60*sqrt(clampf((behind+8.)/50.,0.,1.))
				nearest = minf(nearest, Vector2(q.y,q.z).length()-girth)
	shark.transform = keep
	shark.visible = was
	print("shark face to line: %.1f m"%nearest)
	return nearest
