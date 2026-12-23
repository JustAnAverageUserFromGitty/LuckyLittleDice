extends SceneTree
## Somebody at the player's own door: the user's own three recordings, in stereo, never the same one twice, and nothing left of the untraceable one.
const Knock := preload("res://scripts/knock.gd")
class Stub extends Node:
	var hz := {"answers": {}}
	var phase := "play"
	func arc_stage() -> int: return 4

func _initialize() -> void:
	var m := Stub.new(); root.add_child(m)
	var k = Knock.new(); k.m = null; root.add_child(k); await process_frame
	k.m = m; k.set_process(false)
	var heard := {}; var before = null; var bad := 0
	for i in 40:
		k.knock()
		var s: AudioStream = k.player.stream
		if s == before or not s in Knock.OWN: bad += 1
		if i == 0 and s != Knock.OWN[0]: bad += 1
		before = s; heard[s] = true
	for s: AudioStreamWAV in Knock.OWN:
		if not s.stereo or s.mix_rate != 48000 or s.loop_mode != AudioStreamWAV.LOOP_DISABLED or s.get_length() < 4.0 or s.get_length() > 8.0: bad += 1; print("odd stream ", s.resource_path, " ", s.get_length(), " ", s.mix_rate)
	k.knock("single")
	if k.player.stream in Knock.OWN: bad += 1
	if int(m.hz.answers.knocks) != 41: bad += 1
	for gone in ["res://audio/knock/knock_real.mp3", "res://assets/dive/shark_trial/shark_trial.glb"]:
		if ResourceLoader.exists(gone): bad += 1; print("still there: ", gone)
	print("PASS knock_test" if bad == 0 and heard.size() == 3 else "FAIL knock_test %d %d" % [bad, heard.size()])
	quit(bad)
