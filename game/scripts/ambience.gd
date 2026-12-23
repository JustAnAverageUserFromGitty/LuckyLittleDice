extends Node
## SOUNDS OUT OF NOWHERE. From stage 6, under the dying music, real-sounding things happen
## somewhere around you: a floorboard creaks, footsteps cross a room, a tap drips, a chair scrapes,
## someone breathes right at your ear, a glass clinks, a door shuts somewhere in the house, a phone
## buzzes on a table. Nothing in the game makes them. Nothing reacts to them.
##  - Built to sound physical (wood, water, glass, a body in a room), then placed: left or right,
##    near or far, with a small room around it. Stereo, on the "Room" bus (no game effects).
##  - Real recordings win: any .ogg / .wav / .mp3 in audio/ambience/ joins the pool.
##  - More often the darker it gets. Never over a scene, never in the false normal.

const SR := 44100
const Scream := preload("res://scripts/scream.gd")
const DIR := "res://audio/ambience"
const KINDS := ["creak", "drip", "breath", "clink", "buzz"]
# Steps, chairs, doors, blinds, a tap, typing and knuckles are the user's own recordings now: audio/ambience/real_*.wav.
const FAR := ["help", "help", "woman", "woman", "man", "man"]  # stage 8+: voices, far away, through the walls

var m  # main
var player: AudioStreamPlayer
var t := 0.0
var next_at := 90.0
var force := false  # tests
var files: Array = []
var last := ""
var _work: Thread    # a sound is made and placed beside the game: some take most of a second


func _ready() -> void:
	var b := AudioServer.get_bus_index("Room")
	if b == -1:
		AudioServer.add_bus()
		b = AudioServer.bus_count - 1
		AudioServer.set_bus_name(b, "Room")
		AudioServer.set_bus_send(b, "Master")
	player = AudioStreamPlayer.new()
	player.bus = "Room"
	add_child(player)
	files = _find_files()


static func _find_files() -> Array:
	var out := []
	var d := DirAccess.open(DIR)
	if d == null:
		return out
	for f in d.get_files():
		f = f.trim_suffix(".import").trim_suffix(".remap")
		if f.get_extension() in ["ogg", "wav", "mp3"] and not out.has(DIR + "/" + f):
			out.append(DIR + "/" + f)
	return out


func _process(delta: float) -> void:
	if _work and not _work.is_alive():
		player.stream = _work.wait_to_finish()
		_work = null
		if player.stream: player.play()
	if not m or (m.skip_menu and not force):
		return
	var d: float = m.sfx.dark
	if d < 0.38 or m.phase != "play" or (m.arc and m.arc.false_normal > 0.0) or not get_window().has_focus():
		return
	t += delta
	if t < next_at:
		return
	if (m.morph and m.morph.busy) or (m.friends and m.friends.busy) or (m.puppet and m.puppet.active) or m.knocker.player.playing:
		next_at = t + 8.0
		return
	play_one()
	next_at = t + randf_range(lerpf(80.0, 25.0, d), lerpf(200.0, 70.0, d))


func _exit_tree() -> void:
	if _work: _work.wait_to_finish()


func play_one(kind := "") -> String:
	if _work:
		return last      # one is on its way
	if kind == "":
		var pool: Array = KINDS.duplicate()
		if m.sfx.dark >= 0.68:
			pool.append_array(FAR)
		for f in files:
			pool.append(f)
		pool.erase(last)
		kind = pool.pick_random()
	last = kind
	if kind.begins_with("res://"):
		var raw := load_file(kind)
		var pcm := to_mono(raw)
		if pcm.size() > 0:
			# A recording, moved into your house: another room, or the hallway, off to one side.
			_start(_place.bind(pcm, randf_range(-1.0, 1.0), randf_range(0.02, 0.35), (raw as AudioStreamWAV).mix_rate))
			player.volume_db = -5.0
		else:
			player.stream = raw  # (mp3/ogg: as recorded)
			player.volume_db = randf_range(-14.0, -7.0)
			player.play()
		player.pitch_scale = randf_range(0.9, 1.03)
	else:
		_start(make.bind(kind, randi()))
		player.pitch_scale = 1.0
		player.volume_db = -6.0
	return kind


func _start(what: Callable) -> void:
	player.stop()
	_work = Thread.new()
	if _work.start(what) != OK:
		_work = null


## Any recording: imported if the editor has seen it, otherwise straight from the file.
static func load_file(p: String) -> AudioStream:
	if ResourceLoader.exists(p):
		return load(p)
	match p.get_extension():
		"wav":
			return AudioStreamWAV.load_from_file(p)
		"ogg":
			return AudioStreamOggVorbis.load_from_file(p)
		"mp3":
			return AudioStreamMP3.load_from_file(p)
	return null


## A 16-bit WAV as mono floats (anything else: empty, played as it is).
static func to_mono(s: AudioStream) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if not (s is AudioStreamWAV) or s.format != AudioStreamWAV.FORMAT_16_BITS:
		return out
	var d: PackedByteArray = s.data
	var ch := 2 if s.stereo else 1
	var n := d.size() / (2 * ch)
	out.resize(n)
	for i in n:
		var v := 0.0
		for c in ch:
			v += d.decode_s16((i * ch + c) * 2) / 32768.0
		out[i] = v / ch
	return out


## One sound, built and placed.
static func make(kind: String, seed: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var x := PackedFloat32Array()
	var side := rng.randf_range(-1.0, 1.0)
	var near := 0.3  # 0 far away (another room), 1 at your ear
	match kind:
		"creak":
			x = _creak(rng)
			near = 0.45
		"steps":
			x = _steps(rng)
			near = 0.25
		"drip":
			x = _drip(rng)
			near = 0.35
		"scrape":
			x = _scrape(rng)
			near = 0.4
		"breath":
			x = to_mono(load("res://audio/shock/ear_breath.wav"))      # somebody real
			near = 1.0
			side = [-1.0, 1.0].pick_random() * 0.95  # right at one ear
			return _place(x, side, near, 32000)
		"clink":
			x = _clink(rng)
			near = 0.5
		"door":
			x = _door(rng)
			near = 0.05
		"buzz":
			x = _buzz(rng)
			near = 0.6
		"help":
			x = _help(rng)
			near = 0.0
		"woman":
			x = _woman(rng)
			near = 0.0
		"man":
			x = to_mono(Scream.make(1.0, seed, 1.0))  # deep, gravelly, from somewhere far underneath
			near = 0.0
			return _place(x, side * 0.4, near, Scream.SR)
	return _place(x, side, near)


# ---------- the sounds ----------

## A floorboard taking weight: stick-slip, a burst of tiny ticks through the wood's resonances.
static func _creak(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(rng.randf_range(0.7, 1.3) * SR)
	var x := PackedFloat32Array()
	x.resize(n)
	var res := [[rng.randf_range(280, 340), 0.97], [rng.randf_range(700, 820), 0.95], [rng.randf_range(1500, 1700), 0.92]]
	var st := [[0.0, 0.0], [0.0, 0.0], [0.0, 0.0]]
	var ph := 0.0
	for i in n:
		var tt := float(i) / n
		var rate := lerpf(28.0, 95.0, sin(PI * tt)) * (1.0 + 0.25 * sin(tt * 37.0))  # the board strains, then gives
		ph += rate / SR
		var imp := 0.0
		if ph >= 1.0:
			ph -= 1.0
			imp = rng.randf_range(0.6, 1.0)
		var y := 0.0
		for j in 3:
			var w: float = TAU * res[j][0] / SR
			var r: float = res[j][1]
			var o: float = imp + 2.0 * r * cos(w) * st[j][0] - r * r * st[j][1]
			st[j][1] = st[j][0]
			st[j][0] = o
			y += o * [1.0, 0.6, 0.3][j]
		x[i] = y * 0.05 * sin(PI * tt)
	return x


## Footsteps in another room: heel, then toe, a scuff. Four or five, slowing. (Coming closer?)
static func _steps(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var count := rng.randi_range(4, 6)
	var gap := rng.randf_range(0.52, 0.64)
	var n := int((count * gap + 0.6) * SR)
	var x := PackedFloat32Array()
	x.resize(n)
	var closer := rng.randf() < 0.6
	for k in count:
		var at := int((k * gap * (1.0 + k * 0.04) + rng.randf_range(-0.02, 0.02)) * SR)
		var loud := (0.4 + 0.6 * k / float(count)) if closer else (1.0 - 0.6 * k / float(count))
		for part in [[0, 70.0, 0.09, 1.0], [int(0.07 * SR), 110.0, 0.05, 0.5]]:  # heel, toe
			var f: float = part[1] * rng.randf_range(0.9, 1.1)
			for i in int(0.25 * SR):
				var idx: int = at + part[0] + i
				if idx >= n:
					break
				var tt := float(i) / SR
				x[idx] += sin(TAU * f * tt) * exp(-tt / part[2]) * part[3] * loud
				if i < int(0.012 * SR):
					x[idx] += rng.randf_range(-1, 1) * 0.25 * loud * (1.0 - i / (0.012 * SR))
	return x


## A tap dripping into a full sink: each drop a quick upward "plip", irregular.
static func _drip(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var drops := rng.randi_range(4, 7)
	var n := int((drops * 0.9 + 0.5) * SR)
	var x := PackedFloat32Array()
	x.resize(n)
	var at := 0.0
	for k in drops:
		var f0 := rng.randf_range(900.0, 1300.0)
		var f1 := f0 * rng.randf_range(1.8, 2.6)
		var ph := 0.0
		for i in int(0.09 * SR):
			var idx := int(at * SR) + i
			if idx >= n:
				break
			var tt := float(i) / SR
			ph += lerpf(f0, f1, minf(1.0, tt / 0.02)) / SR
			x[idx] += sin(TAU * ph) * exp(-tt / 0.018) * 0.7
		at += rng.randf_range(0.55, 1.05)
	return x


## A chair dragged back on a wooden floor.
static func _scrape(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(rng.randf_range(0.5, 0.9) * SR)
	var x := PackedFloat32Array()
	x.resize(n)
	var low := 0.0
	var band := 0.0
	var ph := 0.0
	for i in n:
		var tt := float(i) / n
		ph += lerpf(60.0, 140.0, tt) / SR  # the legs chatter as they skip
		var chat := 0.5 + 0.5 * signf(sin(TAU * ph))
		var fc := lerpf(500.0, 1100.0, tt)
		var fq := 2.0 * sin(PI * fc / SR)
		var hi := rng.randf_range(-1, 1) * chat - low - 0.3 * band
		band += fq * hi
		low += fq * band
		x[i] = band * 0.5 * sin(PI * minf(1.0, tt * 1.4))
	return x


## Someone breathing out, slowly, right next to your ear.
static func _breath(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(rng.randf_range(1.6, 2.2) * SR)
	var x := PackedFloat32Array()
	x.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	for i in n:
		var tt := float(i) / n
		var w := rng.randf_range(-1, 1)
		lp += (w - lp) * 0.12
		lp2 += (lp - lp2) * 0.3
		var env := pow(sin(PI * tt), 1.5) * (0.9 + 0.1 * sin(tt * 40.0))
		x[i] = (lp - lp2 * 0.6) * env * 0.9
	return x


## A glass set down, touching another: inharmonic, bright, short.
static func _clink(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(0.9 * SR)
	var x := PackedFloat32Array()
	x.resize(n)
	var base := rng.randf_range(1900.0, 2400.0)
	for hit in [0, int(rng.randf_range(0.06, 0.12) * SR)]:
		for p in [[1.0, 0.6, 0.25], [2.32, 0.35, 0.12], [4.1, 0.2, 0.06]]:
			for i in range(0, n - hit):
				var tt := float(i) / SR
				x[hit + i] += sin(TAU * base * p[0] * tt) * exp(-tt / p[2]) * p[1] * (0.6 if hit > 0 else 1.0)
	return x


## A door, somewhere in the house, shut carefully. Then the latch.
static func _door(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(1.4 * SR)
	var x := PackedFloat32Array()
	x.resize(n)
	for i in int(0.6 * SR):
		var tt := float(i) / SR
		x[i] += sin(TAU * 58.0 * tt) * exp(-tt / 0.12) + sin(TAU * 92.0 * tt) * exp(-tt / 0.07) * 0.6
		if i < int(0.02 * SR):
			x[i] += rng.randf_range(-1, 1) * 0.4
	var lat := int(rng.randf_range(0.35, 0.6) * SR)
	for i in int(0.03 * SR):
		var tt := float(i) / SR
		x[lat + i] += (sin(TAU * 2600.0 * tt) + rng.randf_range(-0.5, 0.5)) * exp(-tt / 0.006) * 0.35
	return x


## A phone, face down on a wooden table, buzzing. Twice. (Not yours. ...Is it yours?)
static func _buzz(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(1.6 * SR)
	var x := PackedFloat32Array()
	x.resize(n)
	var f := rng.randf_range(165.0, 185.0)
	for burst in [[0.0, 0.45], [0.75, 0.45]]:
		for i in int(burst[1] * SR):
			var idx := int(burst[0] * SR) + i
			var tt := float(i) / SR
			var motor := sin(TAU * f * tt)
			var rattle := signf(motor) * 0.35 * (0.6 + 0.4 * sin(TAU * 31.0 * tt))  # it rattles on the wood
			x[idx] += (motor + rattle) * smoothstep(0.0, 0.02, tt) * (1.0 - smoothstep(burst[1] - 0.03, burst[1], tt)) * 0.5
	return x


## Someone shouting "help!" from somewhere far off. Two or three times, more desperate each time.
static func _help(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var fem := rng.randf() < 0.5
	var k := 1.17 if fem else 1.0  # (a shorter vocal tract)
	var p0 := rng.randf_range(480.0, 560.0) if fem else rng.randf_range(260.0, 320.0)
	var segs := []
	var times := rng.randi_range(2, 3)
	for r in times:
		var up := 1.0 + 0.1 * r  # louder, higher, each time
		segs.append_array([
			[0.09, p0, p0, [800, 1700, 2700], 0.0, 0.7],  # h
			[0.36 + 0.06 * r, p0 * 1.12 * up, p0 * 0.9 * up, [600 * k, 1850 * k, 2650 * k], 1.0, 0.06],  # EEE
			[0.08, p0 * 0.9 * up, p0 * 0.85 * up, [380 * k, 1050 * k, 2600 * k], 0.8, 0.0],  # l
			[0.07, p0, p0, [380, 1050, 2600], 0.0, 0.0],  # (lips shut)
			[0.025, p0, p0, [900, 1500, 2500], 0.0, 0.9],  # p
			[rng.randf_range(0.45, 0.8), p0, p0, [500, 1500, 2500], 0.0, 0.0]])
	return Scream.formants(rng, segs, 0.012, SR)


## A woman screaming, somewhere else in the building. It breaks. Then again, weaker.
static func _woman(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var p0 := rng.randf_range(880.0, 1050.0)  # a shriek: up near 1 kHz
	var ah := [1100, 1500, 3200]
	var segs := [
		[0.15, p0 * 0.7, p0 * 1.15, ah, 0.9, 0.2],
		[2.2, p0 * 1.15, p0 * 1.28, ah, 1.0, 0.12],  # long. it doesn't stop.
		[0.7, p0 * 1.28, p0 * 0.75, ah, 0.9, 0.25],  # it breaks
		[0.45, p0, p0, ah, 0.0, 0.3],  # a ragged breath
		[1.9, p0 * 1.05, p0 * 1.2, ah, 0.95, 0.2],  # again
		[0.9, p0 * 1.2, p0 * 0.55, [950, 1350, 3000], 0.6, 0.3]]  # and gives out
	return Scream.formants(rng, segs, 0.03, SR)


# ---------- the room, and where in it ----------

## Distance (quieter, duller, more room), then left/right (the far ear later, quieter, darker).
static func _place(x: PackedFloat32Array, side: float, near: float, rate := SR) -> AudioStreamWAV:
	var tail := int(lerpf(1.1, 0.15, near) * rate)
	var n := x.size() + tail
	var dry := PackedFloat32Array()
	dry.resize(n)
	var lp := 0.0
	var cut := lerpf(0.18, 0.9, near)  # far = the highs are lost in the walls
	for i in x.size():
		lp += (x[i] - lp) * cut
		dry[i] = lp
	var wet := PackedFloat32Array()
	wet.resize(n)
	var amount := lerpf(0.75, 0.08, near)
	var big := 1.0 + (1.0 - near) * 1.6  # far = a bigger, longer space (a stairwell, a corridor)
	for c in [[0.0297, 0.77], [0.0371, 0.74], [0.0411, 0.72], [0.0437, 0.7]]:  # four combs: a room
		var d := int(c[0] * big * rate)
		var fb: float = minf(0.88, c[1] * lerpf(1.12, 1.0, near))
		var comb := PackedFloat32Array()
		comb.resize(n)
		for i in n:
			comb[i] = dry[i] + (comb[i - d] * fb if i >= d else 0.0)
		for i in n:
			wet[i] += comb[i] * amount * 0.25
	var peak := 0.0
	for i in n:
		peak = maxf(peak, absf(dry[i] * lerpf(0.5, 1.0, near) + wet[i]))
	var g := 0.6 / maxf(peak, 0.0001)
	var itd := int(absf(side) * 0.00065 * rate)
	var far_g := lerpf(1.0, 0.4, absf(side))
	var bytes := PackedByteArray()
	bytes.resize(n * 4)
	var flp := 0.0
	for i in n:
		var v := (dry[i] * lerpf(0.5, 1.0, near) + wet[i]) * g
		var j := i - itd
		var fv := (dry[j] * lerpf(0.5, 1.0, near) + wet[j]) * g if j >= 0 else 0.0
		flp += (fv - flp) * 0.5
		var far := flp * far_g
		var l := v if side < 0.0 else far
		var r := far if side < 0.0 else v
		bytes.encode_s16(i * 4, int(clampf(l, -1, 1) * 32767))
		bytes.encode_s16(i * 4 + 2, int(clampf(r, -1, 1) * 32767))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.stereo = true
	s.mix_rate = rate
	s.data = bytes
	return s
