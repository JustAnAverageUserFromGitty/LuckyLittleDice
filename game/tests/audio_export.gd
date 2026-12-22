extends SceneTree
## Builds the game's sounds and saves a few as WAV files to listen to (tests/listen_*.wav).
func _init() -> void:
	var t0 := Time.get_ticks_msec()
	var a = load("res://scripts/audio.gd").new()
	root.add_child(a)
	await process_frame
	print("sounds built in %d ms" % (Time.get_ticks_msec() - t0))
	# All six dice hits in a row, a beat apart, then a full throw (five landing, staggered).
	var rate := 44100
	var out := PackedFloat32Array()
	out.resize(int(rate * 3.2))
	var at := 0.0
	for v in 6:
		_mix(out, a.streams["die_hit%d" % v], at, rate)
		at += 0.32
	at += 0.3
	for k in 5:
		_mix(out, a.streams["die_hit%d" % (k % 6)], at + [0.0, 0.07, 0.15, 0.2, 0.29][k], rate)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	var bytes := PackedByteArray()
	bytes.resize(out.size() * 2)
	for i in out.size():
		bytes.encode_s16(i * 2, int(clampf(out[i], -1.0, 1.0) * 32767.0))
	w.data = bytes
	w.save_to_wav("res://tests/listen_dice_hits.wav")
	for n in ["paper_peel", "paper_snap"]:
		a.streams[n].save_to_wav("res://tests/listen_%s.wav" % n)
	print("AUDIO_OK")
	quit()


func _mix(out: PackedFloat32Array, s: AudioStreamWAV, at: float, rate: int) -> void:
	var d := s.data
	var a := int(at * rate)
	for k in d.size() / 2:
		if a + k < out.size():
			out[a + k] += d.decode_s16(k * 2) / 32767.0
