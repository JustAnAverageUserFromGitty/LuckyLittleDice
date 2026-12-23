extends SceneTree
## The music's life: high and fast -> slower, lower, darker, more echo -> only the slowed song.
## And the sounds out of nowhere (built ones, far voices, the CC0 kit files) all play.

var main


func w(t: float) -> void:
	await create_timer(t).timeout


func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_music_dark.json"
	main.skip_menu = true
	root.add_child(main)
	await w(0.6)
	var sfx = main.sfx
	# Wait for the generated tracks (the slowed song too).
	var t0 := Time.get_ticks_msec()
	while not sfx.tracks.has("slowed") and Time.get_ticks_msec() - t0 < 120000:
		await w(0.2)
	assert(sfx.tracks.has("slowed"), "the slowed song track was made")
	sfx.set_track("jazz")
	await w(1.0)
	var rows := []
	for d in [0.0, 0.26, 0.5, 0.6, 0.7, 0.94]:
		sfx.set_dark(d)
		await w(1.0)
		var bus := AudioServer.get_bus_index("Music")
		rows.append("dark %.2f: track %-6s pitch -> %.2f  lowpass %5d Hz  reverb %.2f  fx reverb %.2f  echo %s" % [d, sfx.track, sfx._stage_pitch(),
			sfx._lowpass.cutoff_hz, sfx._reverb.wet, sfx._fx_verb.wet, AudioServer.is_bus_effect_enabled(bus, 3)])
	for r in rows:
		print("  ", r)
	assert(sfx.track == "slowed", "at the bottom, only the slowed song")
	sfx.set_dark(0.0)
	await w(1.0)
	assert(sfx.track == "jazz", "...and back, in the false normal")
	assert(sfx._stage_pitch() > 1.05, "the start: high and fast")
	# Sounds from nowhere.
	var amb = main.ambience
	assert(amb.files.size() >= 8, "the kit files are in the pool: %d" % amb.files.size())
	sfx.set_dark(0.8)
	for k in amb.KINDS + amb.FAR + amb.files:
		var got: String = amb.play_one(k)
		while amb._work: await process_frame       # made beside the game
		assert(got == k, "the one that was asked for: " + k)
		assert(amb.player.stream != null and amb.player.stream.get_length() > 0.2, "plays: " + got)
	print("  pool: %d built + %d far voices + %d recordings" % [amb.KINDS.size(), 2, amb.files.size()])
	print("MUSIC_DARK_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_music_dark.json"))
	quit()
