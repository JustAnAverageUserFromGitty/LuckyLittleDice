extends SceneTree

func snap(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	picture.resize(768,432)
	picture.save_png("user://"+name+".png")

func _init() -> void:
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/"):
		quit(1)
		return
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://test_save.json"
	var target: Viewport = root
	if "--night-4k" in OS.get_cmdline_user_args():
		var offscreen := SubViewport.new()
		offscreen.size = Vector2i(3840,2160)
		offscreen.global_canvas_transform = Transform2D.IDENTITY.scaled(Vector2(6,6))
		offscreen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(offscreen)
		target = offscreen
	target.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	var variant:bool="peripheral" in OS.get_cmdline_user_args()
	m.menus.peripheral_test=variant
	m.tut = -1
	m.hz.answers.erase("water_break_seen")
	m.hz.answers["desk_seen"] = true
	m.hz.answers.erase("hall_seen")
	m.hz.answers.erase("hall_retry")
	m.hz.answers.erase("mem_2019-07-16")
	m.hz.meta.erase("home")
	m.hz.answers.played = 1
	m.round_n = 1
	assert(not m.meta._hall_due())
	m.hz.answers.played = 18
	m.hz.meta.append("home")
	for early in range(1,10):
		m.round_n = early
		assert(not m.meta._hall_due())
		m.meta.desk_transition()
		await process_frame
		assert(not is_instance_valid(m.meta.hall))
	var faces := []
	for die in m.dice:
		faces.append(die[0])
	var base: Dictionary = m.R.evaluate(faces,[],2,0,{},6)
	var powered: Dictionary = m.R.evaluate(faces,["rent","film","echo"],2,0,{},6)
	assert(powered.total > base.total*2)
	print("Round 10 target ",m.R.target(10,18))
	m.charms.clear()
	m.coins = 10
	m.shop = [{"k":"c","id":"weight6"}]
	m.buy(0)
	assert(m.coins == 0 and m.charms.has("weight6"))
	for n in 2:
		var hits := 0
		for i in 60000:
			if m.dice[0][m.weighted_face(m.dice[0])].v == 6:
				hits += 1
		print("Six rate ",hits/60000.0)
		assert(absf(hits/60000.0-.21667)<.009)
		m.charms.append("weight1")
	m.phase = "shop"
	m.round_n = 9
	m.next_round()
	await create_timer(.4).timeout
	assert(is_instance_valid(m.meta.hall) and m.round_n == 10)
	var h = m.meta.hall
	# The walkthrough supplies its own look direction and interaction events.
	h.set_process_input(false)
	assert(m.scene())
	while not h.visible:await process_frame      # it loads behind a cover first; its sound and clock start after
	var room_bus: String = h.sound_bus
	await create_timer(.9).timeout
	assert(h.t < 0 and h.way_over.visible)
	assert(h.match_frame.size == Vector2(640,360))
	await snap("static")
	await create_timer(2.15+h.LEAD-.95).timeout
	assert(not h.way_over.visible)
	await snap("dad-desk")
	await create_timer(1.61).timeout
	await snap("dad-seated")
	assert(h.caption.text.contains("water"))
	await create_timer(3.1).timeout
	assert(h.fear_card.modulate.a > .95)
	await snap("fear-title")
	h._try_peek()
	await create_timer(.42).timeout
	if "--night-4k" in OS.get_cmdline_user_args():
		print("3D viewport ",h.view.size)
		assert(h.view.size == Vector2i(3840,2160))
		await RenderingServer.frame_post_draw
		target.get_texture().get_image().save_png("res://../docs/night-4k.png")
		h._finish(false)
		for player in m.find_children("*","AudioStreamPlayer",true,false):
			player.stop()
		target.queue_free()
		await create_timer(1).timeout
		print("PASS 4K")
		quit()
		return
	await snap("june-hall")
	# The title gets out of the way as soon as June can be seen.
	var june_seen: bool = h.watcher.visible
	h.watcher.show()
	for frame in 12:
		h._title_frame()
	assert(h.title_yield == 0.0 and h.fear_card.modulate.a == 0.0)
	h.watcher.visible = june_seen
	await create_timer(3.6).timeout
	assert(h.fear_card.modulate.a == 0)
	var toggle := InputEventKey.new()
	toggle.pressed=true
	toggle.keycode=KEY_ESCAPE
	h._input(toggle)
	var paused_at:float=h.t
	toggle.keycode=KEY_ENTER
	h._input(toggle)
	await create_timer(.3).timeout
	assert(h.room_paused and h.t==paused_at and h.exiting<0)
	toggle.keycode=KEY_ESCAPE
	h._input(toggle)
	assert(not h.room_paused)
	h._press(KEY_H)
	assert(h.line.contains("work light"))
	toggle.keycode = KEY_V
	toggle.pressed = true
	if not h.tape:
		h._input(toggle)
	await snap("night-passage")
	h._input(toggle)
	assert(not h.tape)
	await snap("night-clean")
	h._input(toggle)
	assert(h.tape)
	var walk := InputEventKey.new()
	walk.keycode = KEY_W
	walk.pressed = true
	Input.parse_input_event(walk)
	await create_timer(4.86).timeout
	walk.pressed = false
	Input.parse_input_event(walk)
	await process_frame
	h.yaw = -1.21
	await create_timer(.39).timeout
	await snap("workshop-window")
	h.yaw = 0
	walk.pressed = true
	Input.parse_input_event(walk)
	await create_timer(5.1).timeout
	print("Water approach ",h.cam.position," yaw ",h.yaw," stride ",h.stride)
	assert(h.cam.position.z < -19.15)
	assert(h.acoustics.door_count == [1,1])
	assert(h.acoustics.inside.has("clang_glass"))
	walk.pressed = false
	Input.parse_input_event(walk)
	await snap("dad-water")
	# The water comes last. Do each job in order, standing where a player would.
	var here: Vector3 = h.cam.position
	var act := InputEventKey.new()
	act.pressed = true
	act.keycode = KEY_E
	h._input(act)
	assert(not h.back and h.chores.stage == 0)
	for job in [["light",Vector3(1.0,1.38,-4.7),0.0],["page",Vector3(-.5,1.38,-10.3),.25],["breaker",Vector3(-2.7,1.38,-8.6),PI*.5],["pin",here,0.0]]:
		h.cam.position = job[1]
		h.yaw = job[2]
		h.pitch = -.55 if job[0]=="page" else 0.0
		await create_timer(.7).timeout
		assert(h.chores.reach() == job[0])
		assert(h.prompt.modulate.a > .9)
		await snap("task-"+job[0])
		h._input(act)
		assert(h.chores.reach() != job[0])
		if job[0]=="page":
			await create_timer(2.4).timeout
			assert(h.practicals[1].light_energy == 0)
	assert(h.practicals[0].light_energy > .5 and h.practicals[1].light_energy > .5)
	assert(h.chores.pinned.visible and h.chores.ready_for_water())
	h.pitch = 0.0
	# Footsteps never come from where the player is looking, and stop if they turn around.
	for n in 200:
		h.lurker.left = 0
		h.lurker.begin(h)
		if h.lurker.left > 0:
			assert(not h.lurker.in_sight(h,h.lurker.at))
	while h.lurker.left <= 0:
		h.lurker.begin(h)
	var steps: int = h.lurker.heard
	h.lurker.update(h,.8)
	assert(h.lurker.heard == steps+1)
	var look: Vector3 = h.cam.rotation
	h.cam.look_at(Vector3(h.lurker.at.x,h.cam.position.y,h.lurker.at.z))
	h.lurker.update(h,.8)
	assert(h.lurker.heard == steps+1 and h.lurker.left == 0)
	h.cam.rotation = look
	await create_timer(.3).timeout
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_E
	h._input(key)
	await create_timer(1.6).timeout
	assert(h.back and h.cup.get_parent() == h.cam)
	await create_timer(1.2).timeout  # June speaks once the cup is down
	assert(h.speech.modulate.a > .9 and h.spoken.text == h.caption.text)
	assert(h.speech.position.y+h.speech.size.y <= 360 and h.speech.position.x >= 0)
	await snap("june-line")
	assert(h.bones.size()>=9 and h.threshold>=5.3 and h.threshold<=10.05)
	h.yaw = PI
	h._try_peek()
	assert(h.return_peek!=variant)
	if variant:
		assert(h.blackout<0 and h.sightings<=2)
		var start:int=h.sightings
		for turn in 15:h._looked(Vector2(90,0))
		assert(h.sightings==start)
		# Supply repeatable opportunities without imposing a guaranteed turn trigger.
		var old_aim:Vector3=h.cam.rotation
		h.cam.rotation=Vector3(0,PI+.64,0)
		h.ear.seed=413
		h.sightings=0
		h.glimpse_time=-1
		h.steadied=false
		for chance in 20:
			h.next_disturbance=0.
			h._periphery(.03)
			if h.glimpse_time>=0:break
		assert(h.sightings==1)
		h._periphery(.35)
		assert(h.watcher.visible and absf(h.watcher.position.x)<.65)
		h.yaw=PI+.64
		await snap("doorway")
		h.yaw=PI
		h.cam.rotation=Vector3(0,PI,0)
		h._periphery(.02)
		h._periphery(.36)
		assert(not h.watcher.visible and absf(h.watcher.position.x)>1.25)
		h.cam.rotation=old_aim
		h.mild=true
		h.next_disturbance=0.
		h._periphery(.1)
		assert(not h.watcher.visible and h.sightings==1)
		h.mild=false
	# Cross the noise threshold with one simulated step, then stop.
	h.foot_noise = h.threshold
	h._listen(.01,0)
	assert(h.warning >= 0)
	await create_timer(2.6).timeout
	assert(h.warning >= 2.4 and not h.caught)
	h.warning = -1.0
	h.foot_noise = 0.0
	for light in h.slits:
		light.light_energy = 6.4
	h.threshold = 6.0
	walk.pressed = true
	Input.parse_input_event(walk)
	var walk_started:float=h.t
	while h.t-walk_started<8.:
		await process_frame
		if h.scare>=.34:
			break
	await snap("listener-step")
	print("Listener at ",h.scare," after ",h.t-walk_started,"s. Side ",h.attack_side)
	assert(h.scare>=.34 and h.scare<.708)
	assert(h.caught)
	assert(h.watcher.visible)
	# The leading arm depends on which side the Listener chose.
	var leading:int=h.bones["ArmL" if h.attack_side<0 else "ArmR"]
	assert(h.skeleton.get_bone_pose_rotation(leading).angle_to(h.skeleton.get_bone_rest(leading).basis.get_rotation_quaternion()) > .18)
	if variant:
		assert(not is_instance_valid(h.approach))
		assert(absf(h.watcher.position.z-h.cam.position.z-h.launch.z)<.01)
	else:
		assert(is_instance_valid(h.approach) and h.approach.bus==room_bus)
		assert(h.approach.position.distance_to(h.cam.position)<h.launch.length())
	await snap("june-scare")
	await create_timer(7.42).timeout
	walk.pressed = false
	Input.parse_input_event(walk)
	assert(h.cam.position.z > -1.55)
	# On the way back, his work has been undone.
	assert(h.chores.undone and not h.chores.pinned.visible and h.chores.page.visible)
	assert(h.practicals[0].light_energy < .05)
	h._input(key)
	assert(h.homing>=0)                # somebody else's torch comes first (tests/dark_play.gd home)
	await create_timer(13).timeout
	# The room hands over to the dice: the dark round plays first, then the door question.
	assert(m.fears.active != null and m.fears.active.id=="F001" and m.fears.room_done("F001") and m.fears.owns("steady"))
	assert(not m.meta.asking and m.phase=="play" and m.round_n==10)
	m.do_roll()
	await create_timer(1.6).timeout
	assert(m.fears.any_hidden())
	await snap("dark-round")
	m.fears.round_over()
	assert(m.fears.complete("F001"))
	await create_timer(1.8).timeout
	assert(m.meta.asking and m.phase=="play" and m.round_n==10)
	assert(AudioServer.get_bus_index(room_bus) < 0)
	assert(m.hz.answers.water_break_seen and not m.meta._hall_due())
	assert(m.hz.answers.desk_seen and not is_instance_valid(m.meta.hall))
	m.meta._answer(0)
	await create_timer(2.9).timeout
	assert(m.meta.room.visible and m.hz.answers.hall_seen and not m.meta._hall_due())
	await m.meta.leave_room()
	assert(m.meta.asking)
	m.meta._answer(0)
	assert(m.memory.active)
	await create_timer(5.5).timeout
	for player in m.find_children("*","AudioStreamPlayer",true,false):
		player.stream_paused = false
		player.stop()
	m.queue_free()
	await process_frame
	var drain := Time.get_ticks_msec()+850
	while Time.get_ticks_msec()<drain:
		await process_frame
	print("PASS hall, room, memory and weights")
	quit()
