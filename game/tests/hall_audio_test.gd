extends SceneTree

func _init() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/"):
		quit(1)
		return
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://night_audio_test.json"
	root.add_child(m)
	await process_frame
	m.meta._start_hall(true,true)
	await create_timer(.7).timeout
	var h = m.meta.hall
	while not h.visible or h.t<.3:                  # its sound comes with the room, after the crossing
		await process_frame
	h.set_process(false)
	h.drone.stop()
	h.crickets.stop()
	for existing in h.view.find_children("*","AudioStreamPlayer3D",true,false):
		existing.stop()
	var bus := AudioServer.get_bus_index(h.sound_bus)
	var meter := AudioEffectCapture.new()
	meter.buffer_length = 1.0
	AudioServer.add_bus_effect(bus,meter,0)
	assert(AudioServer.get_bus_effect_count(bus) == 3)
	var acoustics = h.acoustics
	acoustics.clock += 1
	acoustics.mix(Vector3.ZERO,0,1.)
	var desk_wet: float = acoustics.echo.wet
	acoustics.clock += 1
	acoustics.mix(Vector3(0,1.4,-11),2.,1.)
	assert(acoustics.echo.wet>desk_wet+.08)
	assert(acoustics.crossed("test",.5,1.,2.))
	acoustics.clock += 5
	assert(not acoustics.crossed("test",.51,1.,2.))
	assert(not acoustics.crossed("test",2.1,1.,2.))
	assert(acoustics.crossed("test",.8,1.,2.))
	for sound in h.SOLES + h.RINGS + h.METAL:
		assert(sound.get_length() > .035)
	var previous := -1
	for i in 6:
		h.stride += 1
		h._footfall()
		assert(h.last_sole != previous)
		previous = h.last_sole
		await create_timer(.4).timeout
	await create_timer(.8).timeout
	var foot_power := Vector2.ZERO
	for frame in meter.get_buffer(meter.get_frames_available()):
		foot_power += frame*frame
	print("Recorded footfalls ",foot_power)
	assert(foot_power.length()>0)
	for source in h.view.find_children("*","AudioStreamPlayer3D",true,false):
		source.stop()
	await create_timer(.4).timeout
	for side in [-1,1]:
		meter.clear_buffer()
		h._knock(side)
		var power := Vector2.ZERO
		var until := Time.get_ticks_msec()+3300
		while Time.get_ticks_msec() < until:
			await process_frame
			var count := meter.get_frames_available()
			if count>0:
				for frame in meter.get_buffer(count):
					power += frame*frame
		print("Knock ", side, " stereo energy ", power)
		assert(power.x>power.y*1.2 if side<0 else power.y>power.x*1.2)
		for source in h.view.find_children("*","AudioStreamPlayer3D",true,false):
			source.stop()
			source.queue_free()
		await create_timer(.15).timeout
	h._finish(false)
	await create_timer(.5).timeout
	for player in m.find_children("*","AudioStreamPlayer",true,false):
		player.stream_paused = false
		player.stop()
	m.queue_free()
	await process_frame
	var drain := Time.get_ticks_msec()+850
	while Time.get_ticks_msec()<drain:
		await process_frame
	print("PASS directional knocks")
	quit()
