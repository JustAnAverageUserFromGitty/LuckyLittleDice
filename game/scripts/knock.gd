extends Node
## KNOCKING. Rarely, at a quiet moment, someone knocks on a door. Not a door in the game: it's
## mixed to sound like it's in YOUR room, behind you and off to one side, outside your headphones.
##  - Real stereo (a 44.1 kHz stereo stream on its own bus, not the game's 16 kHz mono blips),
##    with the delay and level difference between the ears that the brain uses to place a sound.
##  - A knuckle on a hollow wooden door: a sharp contact click, then the door panel ringing
##    (a few low resonances that die fast), muffled by distance, then a short room echo.
##  - Every knock is a little different (force, timing, where on the door). People don't knock evenly.
##  - Nothing on screen reacts. The music doesn't duck. The game pretends it didn't hear it.
##    Only much later, sometimes, Pip asks: "...Did you get that?"
## From stage 4. Not in the false normal, not on the title, not while the window is unfocused.

const SR := 44100
const REAL := "res://audio/knock/knock_real.mp3"  # a real recording (stereo: both ears, as recorded)
const FIRST_AFTER := 240.0  # seconds of play (in a stage that allows it) before the first one
const GAP := Vector2(420.0, 1100.0)  # then this far apart, randomly

var m  # main
var player: AudioStreamPlayer
var t := 0.0
var next_at := FIRST_AFTER
var count := 0
var force := false  # tests
var real: AudioStream = null


func _ready() -> void:
	var b := AudioServer.get_bus_index("Room")
	if b == -1:
		AudioServer.add_bus()
		b = AudioServer.bus_count - 1
		AudioServer.set_bus_name(b, "Room")
		AudioServer.set_bus_send(b, "Master")  # straight out: none of the game's own effects
	real = _load_real()
	player = AudioStreamPlayer.new()
	player.bus = "Room"
	add_child(player)


func _process(delta: float) -> void:
	if not m or m.skip_menu and not force:
		return
	if not _allowed():
		return
	t += delta
	if t < next_at:
		return
	if m.flashes and not m.flashes.can_beat():
		next_at = t + 20.0  # not over something else: wait for a quiet moment
		return
	if not m.scene() and randf() < 0.15 and not m.hz.answers.get("heard_knock", false):
		m.hz.answers["heard_knock"] = true
		knock("single")
	next_at = t + randf_range(GAP.x, GAP.y)


func _allowed() -> bool:
	if m.phase != "play" or not m.arc or m.arc_stage() < 4 or m.arc.false_normal > 0.0:
		return false
	if not get_window().has_focus():
		return false
	return true


## Knock. pattern: "two", "three", "slow", "shave" (shave-and-a-haircut, no answer); side: -1 left, 1 right.
func knock(pattern := "", side := 0.0) -> void:
	if pattern == "":
		pattern = ["two", "three", "three", "slow"].pick_random() if count < 4 else ["three", "slow", "shave", "many"].pick_random()
	if real and pattern != "single":
		player.stream = real  # the recording, untouched: both channels, both ears
		player.volume_db = -4.0
	else:
		if side == 0.0:
			side = [-1.0, 1.0].pick_random() * randf_range(0.1, 0.3)  # both ears; only a hint of a side
		player.stream = make(pattern, side, randi())
		player.volume_db = -7.0
	player.play()
	count += 1
	m.hz.answers["knocks"] = int(m.hz.answers.get("knocks", 0)) + 1
	# Pip pretends not to hear. Until it doesn't.
	if count >= 3 and randf() < 0.35 and m.arc_stage() >= 7:
		await get_tree().create_timer(player.stream.get_length() + randf_range(5.0, 9.0)).timeout
		if m.phase == "play":
			m.chat(["...Did you get that?", "Don't get it.", "It's not for me. I don't have a door.", "You should see who it is. ...No. Stay."].pick_random(), "normal")


## The recording: imported if the editor has seen it, otherwise read straight from the file.
static func _load_real() -> AudioStream:
	if ResourceLoader.exists(REAL):
		var s = load(REAL)
		if s is AudioStream:
			if s is AudioStreamMP3:
				s.loop = false
			return s
	if FileAccess.file_exists(REAL):
		var mp := AudioStreamMP3.new()
		mp.data = FileAccess.get_file_as_bytes(REAL)
		return mp if mp.get_length() > 0.0 else null
	return null


## The fallback (no recording): built from scratch, as a stereo stream.
static func make(pattern: String, side: float, seed: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var times := []  # [when, force]
	match pattern:
		"single":
			times = [[0.0, 1.0]]
		"two":
			times = [[0.0, 1.0], [0.21, 0.9]]
		"three":
			times = [[0.0, 0.95], [0.19, 1.0], [0.38, 0.85]]
		"slow":
			times = [[0.0, 1.0], [0.9, 1.0], [1.8, 1.05]]
		"shave":
			times = [[0.0, 0.9], [0.3, 0.8], [0.45, 0.8], [0.6, 0.9], [0.9, 0.95]]  # ...and no "two bits"
		"many":
			for k in 7:
				times.append([k * 0.16, 0.9 + k * 0.04])  # faster, harder
	var dur: float = times[-1][0] + 1.6
	var n := int(dur * SR)
	var dry := PackedFloat32Array()
	dry.resize(n)
	# The door: a hollow panel. Its low modes, slightly different every time (where the knuckle lands).
	var modes := [[rng.randf_range(88, 104), 0.07, 1.0], [rng.randf_range(150, 175), 0.05, 0.7],
		[rng.randf_range(228, 260), 0.035, 0.45], [rng.randf_range(390, 440), 0.022, 0.25], [rng.randf_range(820, 900), 0.01, 0.12]]
	for h in times:
		var at := int((h[0] + rng.randf_range(-0.012, 0.012)) * SR)  # people don't knock in time
		var fo: float = h[1] * rng.randf_range(0.85, 1.1)
		# The knuckle: a few ms of filtered noise (the contact).
		var lp := 0.0
		for i in int(0.006 * SR):
			if at + i >= n:
				break
			lp += (rng.randf_range(-1, 1) - lp) * 0.35
			dry[at + i] += lp * fo * 0.9 * (1.0 - i / (0.006 * SR))
		# The panel rings, and dies quickly.
		for md in modes:
			var f: float = md[0] * rng.randf_range(0.98, 1.02)
			var tau: float = md[1] * rng.randf_range(0.85, 1.15)
			var ph := rng.randf() * TAU
			for i in int(tau * 6.0 * SR):
				if at + i >= n:
					break
				var tt := float(i) / SR
				var att := minf(1.0, i / (0.0015 * SR))
				dry[at + i] += sin(TAU * f * tt + ph) * exp(-tt / tau) * md[2] * fo * att * 0.6
	# Heard from across a room: the highs go (a gentle low-pass), a little.
	var lpv := 0.0
	for i in n:
		lpv += (dry[i] - lpv) * 0.32
		dry[i] = lpv
	# The room: a few early reflections (walls, floor), then a short diffuse tail.
	var wet := PackedFloat32Array()
	wet.resize(n)
	for r in [[0.011, 0.35], [0.017, 0.28], [0.026, 0.22], [0.039, 0.16]]:
		var d := int(r[0] * SR)
		for i in range(d, n):
			wet[i] += dry[i - d] * r[1]
	var tail := PackedFloat32Array()
	var tl := int(0.45 * SR)
	tail.resize(tl)
	for i in tl:
		tail[i] = rng.randf_range(-1, 1) * exp(-float(i) / (0.09 * SR)) * 0.012
	var step := 4  # (a sparse convolution: plenty for a quiet room)
	for i in range(0, n, step):
		var x := dry[i]
		if absf(x) < 0.002:
			continue
		for j in range(0, tl, 3):
			if i + j < n:
				wet[i + j] += x * tail[j] * step * 3
	# Placing it: behind you and to one side. The far ear hears it later, quieter and duller.
	var itd := int(absf(side) * 0.00062 * SR)
	var far_gain := lerpf(1.0, 0.45, absf(side))
	var bytes := PackedByteArray()
	bytes.resize(n * 4)
	var far_lp := 0.0
	var peak := 0.0
	for i in n:
		peak = maxf(peak, absf(dry[i] + wet[i]))
	var norm := 0.5 / maxf(peak, 0.0001)
	for i in n:
		var near := (dry[i] + wet[i]) * norm
		var fi := i - itd
		var fs := (dry[fi] * 0.85 + wet[fi]) * norm if fi >= 0 else 0.0
		far_lp += (fs - far_lp) * 0.45  # the head is in the way: the far ear loses the highs
		var far := far_lp * far_gain
		var l := near if side < 0.0 else far
		var r := far if side < 0.0 else near
		bytes.encode_s16(i * 4, int(clampf(l, -1, 1) * 32767))
		bytes.encode_s16(i * 4 + 2, int(clampf(r, -1, 1) * 32767))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.stereo = true
	s.mix_rate = SR
	s.data = bytes
	return s
