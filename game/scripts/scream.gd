extends RefCounted
## PIP'S SCREAM, from cute to tortured. agony 0..1 (how far Pip is into its true form):
##   0.0  an innocent little "ow!": a child's squeak, high, short, almost funny.
##   0.5  a real cry: longer, wavering, cracking, a gasp for air, then again.
##   1.0  a grown man screaming under torture: deep, rough, strained to breaking, voice cracking
##        an octave, a ragged gasp, a longer second scream, then choking sobs at the bottom.
## Built like a voice: a pulsing throat (glottal pulses with jitter and shimmer), vocal tract
## resonances (formants) that move from a child's "ee" to a man's open "AH", breath noise, and,
## as it gets worse, strain (overdrive), roughness (period doubling) and vocal fry.
## If real recordings exist (audio/scream/scream_1..4, mild to worst), those are used instead.

const SR := 22050
const DIR := "res://audio/scream"


## A recording for this much agony, if someone has recorded one.
static func recorded(agony: float) -> AudioStream:
	var n := clampi(1 + int(agony * 3.999), 1, 4)
	for ext in ["ogg", "wav", "mp3"]:
		var p := "%s/scream_%d.%s" % [DIR, n, ext]
		if ResourceLoader.exists(p):
			return load(p)
	return null


static func make(agony: float, seed := 0, deep := 0.0) -> AudioStreamWAV:
	var a := clampf(agony, 0.0, 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed if seed != 0 else randi()
	var buf := PackedFloat32Array()
	var segs := []  # [kind, dur]
	if deep > 0.0:
		segs = [["cry", 2.5], ["gasp", 0.5], ["cry", 3.3], ["gasp", 0.35], ["sob", 0.7]]  # it goes on and on
	elif a < 0.25:
		segs = [["puppy", 1.9]]  # the first time: a hurt puppy
	elif a < 0.6:
		segs = [["cry", 0.9 + a], ["gasp", 0.35], ["cry", 0.7 + a]]
	else:
		segs = [["cry", 1.4 + a * 0.6], ["gasp", 0.45], ["cry", 1.9 + a * 0.5], ["sob", 0.32], ["sob", 0.28], ["gasp", 0.3], ["sob", 0.5]]
	var total := 0.0
	for s in segs:
		total += s[1]
	buf.resize(int((total + 0.3) * SR))
	var at := 0
	var k := 0
	for s in segs:
		var n := int(s[1] * SR)
		match s[0]:
			"cry":
				_voice(buf, at, n, a, rng, 1.0 if k == 0 else 1.08, false, deep)
			"sob":
				_voice(buf, at, n, a, rng, 0.55, true, deep)
			"gasp":
				_gasp(buf, at, n, a, rng)
			"puppy":
				var p := _puppy(rng)
				for i in mini(p.size(), buf.size() - at):
					buf[at + i] += p[i]
		at += n
		k += 1
	# Normalize, then a touch of room so it isn't dry in the headphones.
	var peak := 0.0
	for i in buf.size():
		peak = maxf(peak, absf(buf[i]))
	var g := 0.8 / maxf(peak, 0.0001)
	var out := PackedFloat32Array(buf)
	for d in [[int(0.023 * SR), 0.18], [int(0.041 * SR), 0.12], [int(0.067 * SR), 0.07]]:
		for i in range(d[0], buf.size()):
			out[i] += buf[i - d[0]] * d[1]
	var bytes := PackedByteArray()
	bytes.resize(out.size() * 2)
	for i in out.size():
		bytes.encode_s16(i * 2, int(clampf(out[i] * g, -1.0, 1.0) * 32767))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.data = bytes
	return w


## One voiced burst. sob = short, low, broken, choking.
static func _voice(buf: PackedFloat32Array, start: int, n: int, a: float, rng: RandomNumberGenerator, lift: float, sob: bool, deep := 0.0) -> void:
	# The throat: a child's high squeak -> a man's deep, straining yell.
	var f0 := lerpf(640.0, 165.0, pow(a, 0.8)) * lift * rng.randf_range(0.96, 1.04)
	if sob:
		f0 *= rng.randf_range(0.9, 1.0)
	f0 *= lerpf(1.0, 0.58, deep)  # deep: far below a man's voice
	var peak_rise := lerpf(1.25, 1.55, a)  # how far it climbs as it builds
	var jitter := lerpf(0.004, 0.035, a)
	var shimmer := lerpf(0.03, 0.25, a)
	var breath := lerpf(0.04, 0.3, a) + (0.25 if sob else 0.0)
	var drive := lerpf(1.0, 4.5, a)  # strain: the voice clipping in the throat
	var rough := maxf(clampf((a - 0.45) * 1.8, 0.0, 1.0), deep)  # period doubling (a torn, gravelly scream)
	drive *= 1.0 + deep * 0.6
	var vib_rate := lerpf(6.5, 4.0, a) + rng.randf_range(-0.5, 0.5)
	var vib := lerpf(0.015, 0.06, a)
	# The vocal tract: "ee" (small, bright) -> "AH" (big, open, male). Three resonances.
	var tract := lerpf(1.25, 0.86, a) * lerpf(1.0, 0.8, deep)  # a child's short tract -> a man's long one -> bigger
	var fm := [lerpf(420.0, 760.0, a) * tract, lerpf(2500.0, 1180.0, a) * tract, lerpf(3300.0, 2450.0, a) * tract]
	var bw := [lerpf(90.0, 130.0, a), lerpf(140.0, 120.0, a), lerpf(200.0, 170.0, a)]
	var gains := [1.0, lerpf(0.7, 0.55, a), lerpf(0.35, 0.3, a)]
	var st := []  # biquad state per formant [x1, x2, y1, y2] + coefficients
	for j in 3:
		st.append([0.0, 0.0, 0.0, 0.0])
	# Voice cracks: moments where it flips up (into a shriek) for a split second.
	var cracks := []
	if not sob and a > 0.4:
		for c in int(1 + a * 3):
			cracks.append([rng.randi_range(int(n * 0.2), int(n * 0.85)), int(rng.randf_range(0.05, 0.12) * SR)])
	var ph := 0.0
	var per_amp := 1.0
	var pulse_i := 0
	var cur_jit := 1.0
	var lp := 0.0
	for i in n:
		var t := float(i) / n
		# Pitch contour: rise into it, hold and tremble, sag at the end (sob: falls throughout).
		var contour: float
		if sob:
			contour = lerpf(1.1, 0.75, t)
		else:
			contour = lerpf(1.0, peak_rise, smoothstep(0.0, 0.25, t)) * lerpf(1.0, 0.72, smoothstep(0.75, 1.0, t))
		var f := f0 * contour * (1.0 + vib * sin(TAU * vib_rate * i / SR)) * cur_jit
		for c in cracks:
			if i >= c[0] and i < c[0] + c[1]:
				f *= 1.9  # the voice breaks
		if sob or (a > 0.7 and t > 0.9):
			f = minf(f, 95.0 + 30.0 * sin(i * 0.002))  # vocal fry: the scream runs out into a groan
		ph += f / SR
		if ph >= 1.0:
			ph -= 1.0
			pulse_i += 1
			cur_jit = 1.0 + rng.randf_range(-jitter, jitter)
			per_amp = 1.0 + rng.randf_range(-shimmer, shimmer)
			if rough > 0.0 and pulse_i % 2 == 1:
				per_amp *= 1.0 - 0.6 * rough  # every other pulse weaker: the torn, doubled sound
		# Glottal pulse: a sharp close, a slow open (bright, buzzy, like a real throat).
		var g := (1.0 - ph) * (1.0 - ph) * 2.0 - 0.66
		var src := g * per_amp + rng.randf_range(-1.0, 1.0) * breath
		if deep > 0.0:  # a second throat an octave under the first: the depth
			src += sin(PI * (ph + float(pulse_i % 2))) * deep * 0.9
		# Through the tract.
		var y := 0.0
		for j in 3:
			var w0: float = TAU * fm[j] * (1.0 + 0.03 * sin(i * 0.0007 + j)) / SR
			var alpha: float = sin(w0) * bw[j] / (2.0 * fm[j])
			var a0: float = 1.0 + alpha
			var s: Array = st[j]
			var o: float = (alpha * src - alpha * s[1] + 2.0 * cos(w0) * s[2] - (1.0 - alpha) * s[3]) / a0
			s[1] = s[0]
			s[0] = src
			s[3] = s[2]
			s[2] = o
			y += o * gains[j]
		# Strain: the throat clips.
		y = tanh(y * drive) / tanh(drive) if drive > 1.0 else y
		# Envelope: in hard, shaking with effort, out ragged.
		var env := smoothstep(0.0, 0.03 if not sob else 0.06, t) * (1.0 - smoothstep(0.82 if not sob else 0.5, 1.0, t))
		env *= 1.0 + 0.25 * a * sin(TAU * lerpf(3.0, 9.0, a) * i / SR)  # shaking
		lp += (y - lp) * lerpf(0.9, 0.55, a)  # deeper voice, darker sound
		var idx := start + i
		if idx < buf.size():
			buf[idx] += lp * env


## A hurt puppy: three sharp yips (each jumps up and falls), then a long, nasal whimper.
static func _puppy(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var nose := [1050.0, 2400.0, 3900.0]  # small, nasal
	var segs := []
	for y in 3:
		var p := rng.randf_range(950.0, 1150.0) * (1.0 + 0.08 * y)
		segs.append_array([
			[0.03, p * 0.7, p * 1.45, nose, 1.0, 0.35],  # the yelp catches
			[0.1, p * 1.45, p * 0.85, nose, 1.0, 0.1],
			[rng.randf_range(0.07, 0.12), p, p, nose, 0.0, 0.0]])
	segs.append_array([
		[0.85, 1250.0, 1000.0, [800.0, 2100.0, 3600.0], 0.55, 0.06],  # the whimper
		[0.45, 1000.0, 820.0, [700.0, 1900.0, 3400.0], 0.25, 0.08]])
	return formants(rng, segs, 0.045)


## A ragged breath in, through a raw throat.
static func _gasp(buf: PackedFloat32Array, start: int, n: int, a: float, rng: RandomNumberGenerator) -> void:
	var lp := 0.0
	var bp := 0.0
	for i in n:
		var t := float(i) / n
		var x := rng.randf_range(-1.0, 1.0)
		lp += (x - lp) * 0.25
		bp += (lp - bp) * 0.5
		var catch_ := 1.0 if fmod(t * lerpf(2.0, 6.0, a), 1.0) > 0.18 else 0.25  # it catches
		var env := sin(PI * t) * catch_ * lerpf(0.12, 0.35, a)
		var idx := start + i
		if idx < buf.size():
			buf[idx] += (lp - bp) * env * 3.0


## A tiny voice: glottal pulses (with jitter) and breath, through three moving resonances.
## segs: [seconds, pitch from, pitch to, [F1, F2, F3], voiced, breath]
static func formants(rng: RandomNumberGenerator, segs: Array, wobble := 0.012, rate := SR) -> PackedFloat32Array:
	var total := 0.0
	for s in segs:
		total += s[0]
	var x := PackedFloat32Array()
	x.resize(int(total * rate) + 10)
	var st := [[0.0, 0.0, 0.0, 0.0], [0.0, 0.0, 0.0, 0.0], [0.0, 0.0, 0.0, 0.0]]
	var fprev: Array = segs[0][3]
	var ph := 0.0
	var jit := 1.0
	var vprev := 0.0
	var i0 := 0
	for s in segs:
		var n := int(s[0] * rate)
		for i in n:
			var tt := float(i) / n
			var mv := smoothstep(0.0, 0.4, tt)
			var f0: float = lerpf(s[1], s[2], tt) * jit * (1.0 + wobble * sin(TAU * 5.5 * (i0 + i) / rate))
			ph += f0 / rate
			if ph >= 1.0:
				ph -= 1.0
				jit = 1.0 + rng.randf_range(-0.02, 0.02)
			var g := (1.0 - ph) * (1.0 - ph) * 2.0 - 0.66
			var voiced: float = lerpf(vprev, s[4], smoothstep(0.0, 0.15, tt))
			var src: float = g * voiced + rng.randf_range(-1.0, 1.0) * s[5]
			var y := 0.0
			for j in 3:
				var fc: float = lerpf(fprev[j], s[3][j], mv)
				var w0: float = TAU * fc / rate
				var alpha: float = sin(w0) * (90.0 + 40.0 * j) / (2.0 * fc)
				var a0: float = 1.0 + alpha
				var z: Array = st[j]
				var o: float = (alpha * src - alpha * z[1] + 2.0 * cos(w0) * z[2] - (1.0 - alpha) * z[3]) / a0
				z[1] = z[0]
				z[0] = src
				z[3] = z[2]
				z[2] = o
				y += o * [1.0, 0.6, 0.3][j]
			x[i0 + i] = tanh(y * 2.5) * 0.5
		fprev = s[3]
		vprev = s[4]
		i0 += n
	return x


## PIP LAUGHING, and it won't stop: "ha" after "ha", faster and higher, squealing gasps for air in
## between, then it slows, and comes apart. Returns the sound and the times of each "ha" (so the
## screen can jolt on every one).
static func laugh(seed := 0, phase := 0.0) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed if seed != 0 else randi()
	var segs := []
	var hits := []
	var t := 0.0
	# Every phase its own laugh: lower and rougher, more ragged, more gasping, the deeper she is.
	var p := rng.randf_range(330.0, 380.0) * lerpf(1.0, 0.55, phase)
	var vow: float = [1.0, 0.85, 1.15, 0.75][rng.randi_range(0, 3)]  # "ha", "heh", "hee", "ho"
	var ah := [900.0 * vow, 1350.0 * (2.0 - vow), 2900.0 * 1.1]
	var count := rng.randi_range(22, 30) + int(phase * 14)
	var gasps := []
	for k in rng.randi_range(2, 3 + int(phase * 4)):
		gasps.append(rng.randi_range(5, count - 3))
	var stop_at := int(count * rng.randf_range(0.45, 0.6))
	var boost := 1.0
	for k in count:
		var prog := float(k) / count
		if k == stop_at:
			# It stops. Dead. Nothing at all, for a whole second... then it comes back WORSE.
			segs.append([1.1, p, p, ah, 0.0, 0.0])
			t += 1.1
			boost = 1.3
		var climb := (1.0 + 0.9 * sin(PI * minf(1.0, prog * 1.3)) * 0.8) * boost  # up, up, then it breaks
		var syl := lerpf(0.16, 0.085, minf(1.0, prog * 1.6)) * rng.randf_range(1.0 - 0.15 - phase * 0.3, 1.15 + phase * 0.5)
		if boost > 1.0:
			syl *= 0.78  # after the stop: faster, shriller
		if prog > 0.85:
			syl *= 1.7  # slowing. coming apart.
		var f := p * climb * rng.randf_range(0.94, 1.08)
		segs.append([0.025, f, f, ah, 0.0, 0.55])  # h
		segs.append([syl * 0.7, f * 1.06, f * 0.9, ah, 1.0, 0.18 + phase * 0.4])  # a (rougher, deeper in)
		segs.append([syl * 0.3, f, f, ah, 0.0, 0.0])
		hits.append(t)
		t += 0.025 + syl
		if k in gasps:  # a gasp for air: a thin squeal, in
			segs.append([0.32, f * 2.4, f * 2.9, [1400.0, 2600.0, 3600.0], 0.35, 0.7])
			t += 0.32
	var x := formants(rng, segs, 0.03)
	var peak := 0.0
	for i in x.size():
		peak = maxf(peak, absf(x[i]))
	var bytes := PackedByteArray()
	bytes.resize(x.size() * 2)
	for i in x.size():
		bytes.encode_s16(i * 2, int(clampf(x[i] * 0.85 / maxf(peak, 0.0001), -1.0, 1.0) * 32767))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.data = bytes
	return [w, hits]
