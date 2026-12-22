extends SceneTree
## Voices: placeholder recordings (made here) go through the runtime degrade; missing ones fall back
## to the blip. Saves show_voice_f9_preview.png (the F9 preview in game) and show_voice_waveforms.png
## (one recording at stages 1 / 4 / 8 / 10, drawn as waveforms).

const DIR := "user://voice_test"
var main


func fake_voice(path: String, secs: float, f0: float) -> void:
	# Something voice-shaped: a buzzy tone in syllable bumps, 16-bit mono.
	var rate := 22050
	var n := int(rate * secs)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / rate
		var env := maxf(0.0, sin(t * TAU * 3.2)) * minf(1.0, t * 8.0) * minf(1.0, (secs - t) * 8.0)
		var v := (sin(t * TAU * f0) * 0.6 + sin(t * TAU * f0 * 2.0) * 0.3 + sin(t * TAU * f0 * 3.0) * 0.1) * env
		data.encode_s16(i * 2, int(v * 20000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	w.save_to_wav(path)


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	fake_voice(DIR + "/pip_cheese.wav", 1.6, 330.0)
	fake_voice(DIR + "/june_memo_031_dontgo.wav", 1.2, 290.0)
	fake_voice(DIR + "/june_memo_009.wav", 2.0, 280.0)
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_voice.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.hz = main.Horror.new()
	main.hz.meta.append("name")
	for e in main.meta.EVENTS:
		main.hz.meta.append(e["id"])
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.meta.ask_box.visible = false
	var v = main.voice
	v.raw_dir = DIR
	v._files.clear()
	# Stage 1 is clean; it only gets worse from there, and closer to the mic.
	var p1: Dictionary = v.profile(1)
	assert(int(p1.bits) == 16 and int(p1.hold) == 1 and int(p1.drop) == 0)
	assert(float(v.profile(3).crackle) > 0.0 and float(v.profile(4).skip) > 0.0)
	var last_bits := 17
	var last_close := -1.0
	for s in [6, 7, 8, 9, 10]:
		var p: Dictionary = v.profile(s)
		assert(int(p.bits) < last_bits and float(p.close) >= last_close, "stage %d is worse than the last" % s)
		last_bits = int(p.bits)
		last_close = float(p.close)
	assert(float(v.memo_profile("023").lp) < float(v.memo_profile("004").lp), "whispered tapes are more worn")
	# Missing file: the blip voice, as always.
	assert(not v.has_line("keep_hint"))
	main.say("Yay! Click a die to KEEP it. Then ROLL again to re-roll the others!", "happy")
	assert(not v.talking, "no recording -> blips")
	# A recorded line plays (and the blips stay quiet).
	main.say("Everyone squish in! You too! Say cheese!", "happy")
	assert(v.talking and v.talking_id == "cheese", "the recording plays")
	await create_timer(0.3).timeout
	# The bitcrush is real: fewer bits means every sample lands on the coarser grid.
	var src: AudioStreamWAV = v.stream("pip_cheese.wav")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var c10: AudioStreamWAV = v.crush(src, v.profile(10), rng)
	var step := 1 << (16 - 5)
	for i in range(0, mini(c10.data.size(), 4000), 2):
		assert(c10.data.decode_s16(i) % step == 0 or c10.data.decode_s16(i) == 32767)
	var shorter := false
	for sd in 12:
		rng.seed = sd
		if v.crush(src, v.profile(4), rng).data.size() < src.data.size():
			shorter = true
	assert(shorter, "stage 4 sometimes skips a syllable")
	# "please don't go": June's last memo, in Pip's voice.
	assert(v.play_line("dont_go", 9) and v.player.pitch_scale > 1.0)
	# Tapes: recorded -> plays; not recorded -> text only; 032 is only music.
	assert(v.play_tape("009"))
	assert(not v.play_tape("001"))
	# Started before the theme is rendered (about 15 s after the game opens), it waits and then plays. Stopped, it never does.
	assert(v.play_tape("032"))
	v.stop()
	while not main.sfx.tracks.has("theme"): await process_frame
	await process_frame
	assert(not v.player.playing, "a stopped tape doesn't start later")
	main.sfx.tracks.erase("theme")
	var theme_kept = main.sfx.music.stream
	assert(v.play_tape("032") and not v.player.playing)
	main.sfx.tracks["theme"] = theme_kept
	await process_frame
	await process_frame
	assert(v.player.playing and v.talking_id == "tape_032", "it comes in by itself")
	assert(v.play_tape("032") and v.player.playing)
	print("PASS tape 032")
	v.stop()
	# F9 preview, in game.
	main.do_roll()
	await create_timer(0.6).timeout
	v._dev_i = v.dev_ids().find("cheese")
	v._dev_stage = 7
	v.dev_stage_next()  # -> 8
	assert(v.dev_play())
	await create_timer(1.2).timeout
	await process_frame
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/show_voice_f9_preview.png")
	# The waveforms: one recording at stages 1, 4, 8, 10. Left: the whole line (dropouts, the
	# skipped syllable, the crackle). Right: 4 ms close up (the bitcrush staircase).
	var img := Image.create(1280, 720, false, Image.FORMAT_RGB8)
	img.fill(Color("fdf6ec"))
	var skip_seed := 0
	for sd in 40:  # a stage-4 take where the syllable skip happened
		rng.seed = sd
		if v.crush(src, v.profile(4), rng).data.size() < src.data.size():
			skip_seed = sd
			break
	var rows := [[1, 0], [4, skip_seed], [8, 2], [10, 4]]
	for r in rows.size():
		rng.seed = rows[r][1]
		var w: AudioStreamWAV = v.crush(src, v.profile(rows[r][0]), rng)
		var y0 := 90 + r * 170
		var col := Color("e05a87") if r == 0 else Color("6b4a63")
		img.fill_rect(Rect2i(30, y0 - 70, 820, 140), Color("f3e3d3"))
		img.fill_rect(Rect2i(870, y0 - 70, 380, 140), Color("f3e3d3"))
		var n := w.data.size() / 2
		var n0 := src.data.size() / 2
		for x in 820:  # the whole line, at the original's length (a skip leaves a gap at the end)
			var i := int(float(x) / 820.0 * n0)
			if i >= n:
				break
			var lo := 0.0
			var hi := 0.0
			for j in range(i, mini(n, i + n0 / 820)):
				var sv := w.data.decode_s16(j * 2) / 32768.0
				lo = minf(lo, sv)
				hi = maxf(hi, sv)
			img.fill_rect(Rect2i(30 + x, y0 + int(lo * 100.0), 1, int((hi - lo) * 100.0) + 1), col)
		var start := int(22050 * 0.08)  # inside the first syllable
		var prev := 0
		for x in 380:
			var i := start + x / 4  # 95 samples across 380 px
			var h := int(w.data.decode_s16(i * 2) / 32768.0 * 100.0)
			var top := mini(prev, h) if x > 0 else h
			img.fill_rect(Rect2i(870 + x, y0 - maxi(prev, h), 1, absi(h - top) + 1), col)
			prev = h
		for k in rows[r][0]:  # tick marks = the stage
			img.fill_rect(Rect2i(36 + k * 10, y0 - 66, 6, 6), Color("3a2a38"))
	img.save_png("res://tests/show_voice_waveforms.png")
	print("VOICE_OK")
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/" + f))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_voice.json"))
	quit()
