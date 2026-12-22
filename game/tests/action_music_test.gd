extends SceneTree

func _init() -> void:
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://music-check.json"
	root.add_child(m)
	await process_frame
	var a = m.sfx
	while not a.tracks.has("moonlight"):
		await process_frame
	a.dark = 0
	for scenario in [["shop",3,"shop"],["shop",4,"moonlight"],["play",7,"intense"],["play",8,"long_preparation"],["play",9,"long_preparation"],["play",10,"intense"]]:
		m.phase = scenario[0]
		m.round_n = scenario[1]
		m._pick_music()
		await create_timer(1.0).timeout
		assert(a.music.stream == a.tracks[scenario[2]])
		if a.music.stream is AudioStreamOggVorbis:
			assert(a.music.stream.loop and a.music.stream.get_length()>80)
			assert(a.playing_trim<0)
		else:
			assert(a.playing_trim==0)
	a.dark = .8
	m.round_n = 8
	m._pick_music()
	assert(a.track == "slowed")
	print("PASS action music selection, loop, gain and horror override")
	quit()
