extends SceneTree
## Checks the whisper recordings in assets/sounds/whispers load and play.
func _init() -> void:
	var a = load("res://scripts/audio.gd").new()
	root.add_child(a)
	await process_frame
	print("whispers loaded: ", a.whispers.size(), "  lengths: ", a.whispers.map(func(s): return snappedf(s.get_length(), 0.1)))
	a.whisper(-20.0)
	await create_timer(0.5).timeout
	print("playing: ", a.whisper_players.any(func(p): return p.playing))
	quit()
