extends RefCounted
## The quiet sounds of the sequences, made in code like the rest of the game's. Peaks stay under -6 dB.
const SR := 22050
static var made := {}

static func get_it(kind: String) -> AudioStreamWAV:
	if not made.has(kind):
		made[kind] = _wav(_make(kind), kind == "room")
	return made[kind]

static func _wav(x: PackedFloat32Array, loop := false) -> AudioStreamWAV:
	var peak := 0.001
	for s in x: peak = maxf(peak, absf(s))
	var bytes := PackedByteArray()
	bytes.resize(x.size() * 2)
	for i in x.size():
		bytes.encode_s16(i * 2, int(clampf(x[i] / peak * 0.5, -1, 1) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = x.size()
	return w

static func _make(kind: String) -> PackedFloat32Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash(kind)
	var secs: float = {"in": 1.5, "out": 1.9, "squeak0": 0.34, "squeak1": 0.46, "squeak2": 0.28, "room": 4.0, "paper": 0.7, "bump": 0.5, "day": 1.4, "lid": 0.09}[kind]
	var n := int(secs * SR)
	var x := PackedFloat32Array()
	x.resize(n)
	var a := 0.0
	var b := 0.0
	var ph := 0.0
	var slow := 0.0
	for i in n:
		var u := float(i) / n
		var ti := float(i) / SR
		var w := r.randf_range(-1, 1)
		match kind:
			"in", "out":
				# Air past a small wet mouth: two soft bands of noise, the centre sliding up (in) or down (out).
				var f := lerpf(900.0, 1700.0, u) if kind == "in" else lerpf(1250.0, 480.0, u)
				var k := clampf(TAU * f / SR, 0.0, 0.9)
				a += k * (w - a - 0.55 * b)
				b += k * a
				var env := pow(sin(PI * pow(u, 0.75 if kind == "in" else 0.45)), 1.5)
				x[i] = (a * 0.8 + w * 0.05) * env
			"squeak0", "squeak1", "squeak2":
				# A fingertip on wet glass: it sticks and slips, so the tone stutters and bends.
				slow = lerpf(slow, r.randf_range(-1, 1), 0.004)
				var f := 720.0 + 420.0 * sin(u * 2.6 + r.seed % 3) + slow * 900.0
				ph += TAU * f / SR
				var grab := 0.5 + 0.5 * sin(TAU * (34.0 + 16.0 * u) * ti)
				x[i] = (sin(ph) * 0.7 + sin(ph * 2.01) * 0.25 + w * 0.06) * (0.35 + 0.65 * grab) * sin(PI * u)
			"room":
				# An old house with nobody talking. Loops without a seam.
				a = lerpf(a, w, 0.012)
				x[i] = a * 2.2 + 0.035 * sin(TAU * 60.0 * ti) + 0.018 * sin(TAU * 120.0 * ti)
			"paper":
				a = lerpf(a, w, 0.5)
				x[i] = (w - a) * pow(maxf(0.0, sin(u * PI)), 2.0) * (0.3 + 0.7 * pow(absf(sin(u * 37.0 + slow)), 4.0))
			"bump":
				# Something soft and heavy, against the other side of the glass.
				ph += TAU * lerpf(74.0, 46.0, u) / SR
				a = lerpf(a, w, 0.06)
				x[i] = (sin(ph) + a * 1.6) * exp(-ti * 13.0) * minf(1.0, ti * 400.0)
			"lid":
				# Two wet edges meeting.
				a = lerpf(a, w, 0.35)
				x[i] = (w - a) * (exp(-pow((ti - 0.012) * 260.0, 2.0)) + 0.5 * exp(-pow((ti - 0.052) * 190.0, 2.0)))
			"day":
				a = lerpf(a, w, lerpf(0.02, 0.10, sin(PI * u)))
				x[i] = a * pow(sin(PI * u), 2.0)
	if kind == "room":
		var f := SR / 2
		for i in f:
			var k := float(i) / f
			x[i] = x[i] * k + x[n - f + i] * (1.0 - k)
		x.resize(n - f)
	return x
