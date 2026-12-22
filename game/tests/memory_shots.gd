extends SceneTree
## Pip remembers you: the greeting on a new file after an erase, the quit speech, the hard cut, and coming back.
## Uses test-only files (test_pip_memory.json, test_mem_slot.json). Run it windowed.

func _shot(name: String) -> void:
	await create_timer(0.4).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_%s.png" % name)


func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.text_speed = 9999.0
	main.meta.forget()
	main.meta.G = {"total_runs": 23, "erased": 1, "names": ["Sam"], "quits": 0,
		"deaths": [{"round": 6, "cause": "hands", "last": "Pair for 40", "diff": 120, "target": 910}]}
	main.meta.save_mem()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_mem_slot.json"))
	main.start_file("user://test_mem_slot.json")
	await _shot("r_familiar")
	print("familiar: ", main.bubble_lbl.text)
	main.runs = 9
	main.new_run()
	main.round_n = 3
	main.score = 236
	main.target = 270
	main.hands = 2
	main.last_text = "Two pair for 74"
	main.meta.quit_speech({"round": 3, "score": 236, "target": 270, "hands": 2, "phase": "play", "last": "Two pair for 74"}, false)
	var shots := 0
	var t := 0.0
	var seen := []
	while not main.menus.title.visible and t < 60.0:
		await create_timer(0.25).timeout
		if main.meta.waiting_press and fmod(t, 1.5) < 0.25:
			main.meta.press()  # the player reads, then clicks
		t += 0.25
		if not seen.has(main.bubble_lbl.text):
			seen.append(main.bubble_lbl.text)
			var pans: Array = main.sfx.whisper_pans.map(func(p): return snappedf(p.pan, 0.1))
			var music: String = "STOPPED" if main.sfx.music.stream_paused else "distort %d" % main.sfx.music_distort
			print("  [pans %s] [text heat %.2f] [music %s] pip: %s" % [str(pans), main.meta.text_heat, music, main.bubble_lbl.text])
			if main.bubble_lbl.text == "You're a bad friend." or (main.bubble_lbl.text.length() > 250 and shots < 2):
				await create_timer(1.3).timeout
				await _shot("r_speech_%d" % shots)
				shots += 1
	await create_timer(2.0).timeout
	print("vignette after cut: ", main.meta.vignette.modulate.a, "  whispers playing: ", main.sfx.whisper_players.any(func(p): return p.playing))
	print("cut to title: ", main.menus.title.visible, " after ", t, "s  left_midrun=", main.left_midrun)
	await _shot("r_after_cut")
	main.menus.title.visible = false
	main.tut = -1
	main.save_path = "user://test_mem_slot.json"
	main._save()
	main.start_file("user://test_mem_slot.json")
	await _shot("r_back")
	print("back: ", main.bubble_lbl.text)
	print("memory: ", main.meta.G["quits"], " quits, ", main.meta.G["total_runs"], " runs")
	main.meta.forget()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_mem_slot.json"))
	quit()
