extends RefCounted

## Accelerated headless tests can exit before the mixer retires playback handles.
static func drain(game: Node) -> void:
	var tree := game.get_tree()
	for player in game.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
	game.queue_free()
	await tree.process_frame
	for tick in 20:
		OS.delay_msec(20)
		await tree.process_frame
