extends SceneTree
## The 3D room kit, with a room that uses nothing else. Needs a renderer:
## godot --path game --windowed --audio-driver Dummy --fixed-fps 30 -s res://tests/kit_test.gd
var m
var results := []

func press(h, key: int) -> void:
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = key
	h._input(e)

func hold_w(down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_W
	e.pressed = down
	Input.parse_input_event(e)

func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://kit_%s.png" % n)

func open(calm := false):
	m.menus.flashes_ok = not calm
	var h = load("res://tests/kit_room.gd").new()
	m.meta.hall = h
	m.meta.add_child(h)
	h.done.connect(func(r): results.append(r); m.meta.hall = null)
	h.start(m)
	while not h.visible:
		await process_frame
	return h

func _init() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/"):
		quit(2)
		return
	m = load("res://main.tscn").instantiate()
	m.save_path = "user://test_save.json"
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	m.tut = -1
	m.menus.outside_ok = false
	m.round_n = 10
	m.start_round()
	m.refresh()
	await create_timer(.4).timeout
	var mode: int = m.process_mode
	var duck: float = m.sfx.duck
	var paused: bool = m.sfx.music.stream_paused
	var buses := AudioServer.bus_count
	var h = await open()
	assert(h.t<0 and h.way_over.visible and m.process_mode == Node.PROCESS_MODE_DISABLED)
	while h.t<2.6:
		await process_frame
	assert(not h.way_over.visible and h.fear_card.modulate.a>.9)
	await snap("title")
	assert(AudioServer.bus_count == buses+1)
	hold_w(true)
	while h.t<7.5:
		await process_frame
	hold_w(false)
	print("AT ",h.cam.position," steps ",h.stride)
	assert(absf(h.cam.position.z+6.0)<.02 and h.stride>4)  # stopped by the bounds
	assert(h.fear_card.modulate.a == 0 and h.prompt.modulate.a>.9 and h.prompt_text.text.ends_with("Pull the lever"))
	assert(h.figure.layers == 2)
	for light in h.view.find_children("*","Light3D",true,false):
		assert(light == h.glimpse or light.light_cull_mask & 2 == 0)
	for n in 100:
		h.lurker.left = 0
		h.lurker.begin(h)
		assert(h.lurker.left == 0 or not h.lurker.in_sight(h,h.lurker.at))
	press(h,KEY_E)
	await create_timer(.8).timeout
	assert(h.lever and h.speech.modulate.a>.9 and h.spoken.text == "It moved." and h.prompt.modulate.a == 0)
	await snap("line")
	h.leave({"outcome":"completed","data":{"lever":true}})
	h.leave(false)  # a second one is ignored
	await create_timer(1.0).timeout
	await snap("out")
	await create_timer(1.0).timeout
	assert(results.size() == 1 and results[0].data.lever and not is_instance_valid(h))
	assert(m.process_mode == mode and is_equal_approx(m.sfx.duck,duck) and m.sfx.music.stream_paused == paused)
	assert(AudioServer.bus_count == buses)
	# The dice game understands what it said.
	m.fears.opened("F001",true)
	assert(m.fears.room_result("F001",results[0],true) == "preview")
	# Escape works at any moment, even during the static, and with reduced flashes.
	h = await open(true)
	press(h,KEY_ESCAPE)
	assert(h.room_paused and h.exiting<0)
	press(h,KEY_L)
	await create_timer(2.0).timeout
	assert(results.size() == 2 and results[1] == false and not is_instance_valid(h))
	# The workshop follows the player's answers.
	for how in ["gentle","strong"]:
		m.hz.answers.prefs = {}
		if how == "gentle":
			m.fears.taste().set_limit("surprise","gentle")
		else:
			for q in m.fears.Preferences.DB.later():
				m.fears.taste().answer(q,0)
		m.meta._start_hall(true,true)
		h = m.meta.hall
		while not h.visible:
			await process_frame
		assert(h.mild == (how=="gentle") and h.deep == (how=="strong"))
		h.back = true
		h.peek = -1.0
		h.foot_noise = 99.0
		h._listen(.01,.1)
		h._listen(.8,.1)
		h._listen(.1,.5)  # moving during the silence
		assert(h.caught == (how=="strong"))
		if how == "gentle":
			h.cam.position.z = -3.0
			h.back = false
			h.t = 60.0
			for n in 50:
				h._try_peek()
			assert(h.peek < 0 or h.peek == 2)
			h.lurker.wait = 0.0
			h.warning = -1.0
			h.lurker.update(h,1.0)
			assert(h.lurker.left == 0)
		h._finish(false)
		await create_timer(.3).timeout
	m.hz.answers.erase("prefs")
	# Removed without saying goodbye: the game still gets everything back.
	h = await open()
	h.queue_free()
	await process_frame
	await process_frame
	assert(m.process_mode == mode and AudioServer.bus_count == buses)
	for p in m.find_children("*","AudioStreamPlayer",true,false):
		p.stop()
	m.queue_free()
	await process_frame
	print("PASS room kit")
	quit()
