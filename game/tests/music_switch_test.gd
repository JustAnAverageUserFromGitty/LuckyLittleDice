extends SceneTree
var main
func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	var w := 0
	while main.sfx.tracks.size() < 4 and w < 200:
		await create_timer(0.1).timeout
		w += 1
	print("tracks ready after ", w * 0.1, " s: ", main.sfx.tracks.keys())
	main.tut = -1
	main.new_run()
	main.round_n = 1
	main.phase = "play"
	await create_timer(1.5).timeout
	print("play round 1 -> ", main.sfx.track)
	main.phase = "shop"
	await create_timer(1.5).timeout
	print("shop -> ", main.sfx.track)
	main.phase = "play"
	main.round_n = 7
	await create_timer(1.5).timeout
	print("round 7 -> ", main.sfx.track, "  playing ", main.sfx.music.playing)
	for s in ["rattle", "combo", "jackpot", "power", "sell", "treat", "round", "tick", "heart"]:
		main.sfx.play(s)
		await create_timer(0.05).timeout
	print("sfx ok")
	await preload("res://tests/finish_audio.gd").drain(main)
	quit()
