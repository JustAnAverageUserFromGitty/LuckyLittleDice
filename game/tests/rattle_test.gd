extends SceneTree

func _init() -> void:
	var fx = preload("res://scripts/audio.gd").new()
	root.add_child(fx)
	await process_frame
	fx.sfx_vol = 0.0
	assert(not fx.pip_rattle(false))
	fx.sfx_vol = 0.5
	for big in [false,true]:
		fx.next_rattle_ms = 0
		assert(fx.pip_rattle(big))
		assert(not fx.pip_rattle(big))
		var clip = fx.streams["pip_unwind" if big else "pip_rattle"]
		assert(absf(clip.get_length() - (5.4 if big else 1.52)) < 0.01)
		var played := false
		for p in fx.pool:
			if p.stream == clip and p.playing:
				assert(p.bus == "Fx" and p.volume_db < -12.0)
				played = true
		assert(played)
	await preload("res://tests/finish_audio.gd").drain(fx)
	print("PASS processed Pip cues, mute, volume, cooldown")
	quit()
