extends SceneTree

func _init() -> void:
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://music-check.json"
	root.add_child(m)
	await process_frame
	var a = m.sfx
	while not a.tracks.has("since_2_am"):
		await process_frame
	a.dark = 0
	a.cat_try = 0  # without the cat: its own songs take turns with the shop and the table (cat_songs)
	for scenario in [["shop",3,"shop"],["shop",4,"since_2_am"],["play",7,"intense"],["play",8,"covert_action"],["play",9,"covert_action"],["play",10,"intense"]]:
		m.phase = scenario[0]
		m.round_n = scenario[1]
		m._pick_music()
		await create_timer(1.0).timeout
		assert(a.music.stream == a.tracks[scenario[2]])
		if a.music.stream is AudioStreamOggVorbis:
			assert(a.music.stream.loop and a.music.stream.get_length()>80 and a.music.playing)
			assert(a.playing_trim<0)
		else:
			assert(a.playing_trim==0)
	# Both songs go round: from just before the end, music still plays a moment later, near the start.
	for id in ["since_2_am","covert_action"]:
		a.set_track(id)
		await create_timer(1.2).timeout
		a.music.play(a.tracks[id].get_length()-.5)
		await create_timer(2.0).timeout
		assert(a.music.playing and a.music.get_playback_position() < 10.0)
	a.dark = .8
	m.round_n = 8
	m._pick_music()
	assert(a.track == "slowed")
	for gone in ["moonlight","long_preparation"]: assert(not ResourceLoader.exists("res://audio/action/%s.ogg" % gone))
	print("PASS action music selection, loop, gain and horror override")
	quit()
