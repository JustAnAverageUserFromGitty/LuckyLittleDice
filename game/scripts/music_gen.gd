extends RefCounted
## Music, played by little synth "instruments" made in code (no samples, nothing copied).
## Four tracks:
##   theme   - title screen: music box + soft piano, Pip's song
##   jazz    - playing a round: swing, walking bass, vibraphone, e-piano, brushes and ride
##   shop    - the shop: a lazy bossa nova with a flute
##   intense - late rounds / last hand: minor key, driving bass, drums, arpeggios
## cat_jazz and cat_shop are the same two tunes, note for note and just as long, where a soft cat synth (cat_voice.gd) sings half of the melody.
## _2 and _1 after the name: later in the story it sings less of it. The band never changes.
## Built on a background thread the first time, then cached in user://music/ so later launches are instant.

const RATE := 22050
const VERSION := 3
const CAT_VERSION := 3  # raise it when a cat tune or the voice changes
const CatVoice := preload("res://scripts/cat_voice.gd")
var cat: CatVoice
var voice := CatVoice.SOFT  # MeowSynth is the model. BITS is the 8-bit one
var cats := 0        # how much of this tune the cat sings: 3 half, 2 a quarter, 1 its last few notes
const CAT_LEVEL := 0.15
const CAT_UNDER := 0.45  # how much of the usual instrument is left while the cat has the melody
var cat_gain := 1.0  # tests listen to the tune with and without it

var buf := PackedFloat32Array()
var abort := false
var missing_layers:=0
const DROP_AT:={"ride":1,"shaker":1,"hat":1,"ohat":1,"brush":2,"rim":2,"snare":2,
	"epiano":3,"piano":3,"pad":3,"kick":4,"bass":5,"pluck":5,"saw":5}
var rng := RandomNumberGenerator.new()


static func hz(midi: float) -> float:
	return 440.0 * pow(2.0, (midi - 69.0) / 12.0)


## Returns 16-bit PCM bytes for a track (from the cache, or freshly made).
func render(track: String,losses:=0) -> PackedByteArray:
	missing_layers=losses
	var path := "user://music/%s_v%d.pcm" % [track, CAT_VERSION if track.begins_with("cat_") else VERSION]
	if losses==0 and FileAccess.file_exists(path):
		var b := FileAccess.get_file_as_bytes(path)
		if b.size() > 1000:
			return b
	rng.seed = hash(track.trim_prefix("cat_").trim_suffix("_2").trim_suffix("_1"))  # the band plays exactly as it does without a cat
	if track.begins_with("cat_"):
		cats = int(track.right(1)) if track.right(2) in ["_2", "_1"] else 3
	match track:
		"theme":
			_theme()
		"jazz":
			_jazz()
		"shop":
			_shop()
		"intense":
			_intense()
		"slowed":
			_slowed()
		"cat_jazz", "cat_jazz_2", "cat_jazz_1":
			_jazz()
		"cat_shop", "cat_shop_2", "cat_shop_1":
			_shop()
	if abort:
		return PackedByteArray()
	var out := _bytes()
	if losses>0:return out # Rehearsal arrangements never replace the cached originals.
	DirAccess.make_dir_recursive_absolute("user://music")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_buffer(out)
	return out


func _bytes() -> PackedByteArray:
	var peak := 0.001
	for x in buf:
		peak = maxf(peak, absf(x))
	var g := 0.85 / peak
	var out := PackedByteArray()
	out.resize(buf.size() * 2)
	for i in buf.size():
		out.encode_s16(i * 2, int(clampf(buf[i] * g, -1.0, 1.0) * 32767.0))
	return out


func _start(seconds: float) -> void:
	buf = PackedFloat32Array()
	buf.resize(int(seconds * RATE))


## One note on an instrument. start/dur in seconds. Notes that run past the end wrap
## around to the start, so the loop is seamless.
func note(start: float, dur: float, midi: float, vol: float, inst: String) -> void:
	if missing_layers>=int(DROP_AT.get(inst,99)):vol=0.
	if abort:
		return
	if inst == "cat":
		meow([[start, dur, midi]], vol)
		return
	var f := hz(midi)
	var a := int(start * RATE)
	var tail: float = {"piano": 0.6, "epiano": 0.5, "vibes": 0.9, "bell": 1.2, "bass": 0.08, "flute": 0.08, "lead": 0.05, "pad": 0.4, "pluck": 0.15, "saw": 0.05, "slowbox": 4.0, "hum": 1.5}.get(inst, 0.05)
	var n := int((dur + tail) * RATE)
	var dn := dur * RATE
	var ph := 0.0
	var ph2 := 0.0
	var size := buf.size()
	for k in n:
		var t := float(k) / RATE
		var s := 0.0
		var env := 1.0
		match inst:
			"piano":
				ph += f / RATE
				s = sin(TAU * ph) + 0.4 * sin(TAU * 2.0 * ph) * exp(-t * 6.0) + 0.15 * sin(TAU * 3.0 * ph) * exp(-t * 9.0)
				env = exp(-t * 2.6)
			"epiano":  # bell-like tine on top of a warm sine
				ph += f / RATE
				s = sin(TAU * ph + 0.9 * sin(TAU * ph) * exp(-t * 5.0)) + 0.3 * sin(TAU * 7.0 * ph) * exp(-t * 18.0)
				env = exp(-t * 1.8)
			"vibes":  # vibraphone: soft mallet + tremolo
				ph += f / RATE
				s = sin(TAU * ph) + 0.25 * sin(TAU * 4.0 * ph) * exp(-t * 8.0)
				env = exp(-t * 1.4) * (0.82 + 0.18 * sin(TAU * 5.2 * t))
			"bell":  # music box
				ph += f / RATE
				s = sin(TAU * ph) + 0.5 * sin(TAU * 2.76 * ph) * exp(-t * 4.0) + 0.25 * sin(TAU * 5.4 * ph) * exp(-t * 9.0)
				env = exp(-t * 2.2)
			"bass":  # plucked upright
				ph += f / RATE
				var p := fposmod(ph, 1.0)
				s = sin(TAU * ph) + 0.35 * (4.0 * absf(p - 0.5) - 1.0) + 0.3 * sin(TAU * 2.0 * ph) * exp(-t * 14.0)
				env = exp(-t * 3.2)
			"pluck":  # synth bass for the intense track
				ph += f / RATE
				var p2 := fposmod(ph, 1.0)
				var saw := 2.0 * p2 - 1.0
				s = lerpf(saw, sin(TAU * ph), clampf(t * 8.0, 0.0, 0.85))
				env = exp(-t * 5.0)
			"flute":
				ph += f * (1.0 + 0.004 * sin(TAU * 5.0 * t) * clampf(t * 3.0 - 0.3, 0.0, 1.0)) / RATE
				s = sin(TAU * ph) + 0.12 * sin(TAU * 2.0 * ph) + rng.randf_range(-0.06, 0.06) * exp(-t * 6.0)
				env = clampf(t * 22.0, 0.0, 1.0)
			"lead":  # square lead with vibrato
				ph += f * (1.0 + 0.007 * sin(TAU * 5.5 * t) * clampf(t * 4.0 - 0.5, 0.0, 1.0)) / RATE
				s = (1.0 if fposmod(ph, 1.0) < 0.5 else -1.0) * 0.6
				env = clampf(t * 60.0, 0.0, 1.0) * (0.8 + 0.2 * exp(-t * 6.0))
			"saw":  # arpeggio blip
				ph += f / RATE
				s = (2.0 * fposmod(ph, 1.0) - 1.0) * 0.7
				env = exp(-t * 9.0)
			"slowbox":  # the music box, slowed down until it comes apart: no attack left, just tone,
				# smeared (two copies drifting against each other), dying very slowly
				ph += f / RATE
				ph2 += f * 1.0035 / RATE
				s = sin(TAU * ph) * 0.6 + sin(TAU * ph2) * 0.4 + 0.38 * sin(TAU * 2.0 * ph) + 0.16 * sin(TAU * 3.0 * ph2)  # (overtones: so the low notes still reach small speakers)
				env = smoothstep(0.0, 0.5, t) * exp(-t * 0.55)
			"hum":  # a very low sine, barely there: something big, far below
				ph += f / RATE
				s = sin(TAU * ph) + 0.15 * sin(TAU * 2.0 * ph)
				env = smoothstep(0.0, 2.5, t)
			"pad":  # two detuned saws, slow swell
				ph += f / RATE
				ph2 += f * 1.006 / RATE
				s = (fposmod(ph, 1.0) + fposmod(ph2, 1.0) - 1.0) * 0.8
				env = clampf(t / 0.35, 0.0, 1.0)
		if k > dn:  # release
			env *= exp(-(k - dn) / RATE * 9.0)
		if k < 60:
			env *= k / 60.0
		var i := (a + k) % size
		buf[i] += s * vol * env


## Drums. kind: kick, snare, hat, ohat, ride, brush, rim, shaker.
func drum(start: float, kind: String, vol: float) -> void:
	if missing_layers>=int(DROP_AT.get(kind,99)):vol=0.
	if abort:
		return
	var a := int(start * RATE)
	var len: float = {"kick": 0.35, "snare": 0.22, "hat": 0.05, "ohat": 0.25, "ride": 0.5, "brush": 0.18, "rim": 0.05, "shaker": 0.07}[kind]
	var n := int(len * RATE)
	var ph := 0.0
	var last := 0.0
	var lp := 0.0
	var size := buf.size()
	for k in n:
		var t := float(k) / RATE
		var w := rng.randf_range(-1.0, 1.0)
		var hp := w - last  # crude high-pass
		last = w
		lp += (w - lp) * 0.2  # crude low-pass
		var s := 0.0
		match kind:
			"kick":
				ph += lerpf(130.0, 42.0, minf(1.0, t * 12.0)) / RATE
				s = sin(TAU * ph) * exp(-t * 9.0) + w * 0.1 * exp(-t * 80.0)
			"snare":
				ph += 190.0 / RATE
				s = w * 0.7 * exp(-t * 18.0) + sin(TAU * ph) * 0.4 * exp(-t * 30.0)
			"hat":
				s = hp * 0.5 * exp(-t * 70.0)
			"ohat":
				s = hp * 0.4 * exp(-t * 12.0)
			"ride":
				ph += 3400.0 / RATE
				s = hp * 0.25 * exp(-t * 7.0) + sin(TAU * ph) * 0.12 * exp(-t * 10.0)
			"brush":
				s = lp * 0.9 * sin(PI * minf(1.0, t / 0.18))
			"rim":
				ph += 820.0 / RATE
				s = sin(TAU * ph) * exp(-t * 60.0) + hp * 0.3 * exp(-t * 90.0)
			"shaker":
				s = hp * 0.35 * sin(PI * minf(1.0, t / 0.07))
		var i := (a + k) % size
		buf[i] += s * vol


# ---------- chords ----------

const Q := {"maj7": [0, 4, 7, 11], "m7": [0, 3, 7, 10], "7": [0, 4, 7, 10], "m6": [0, 3, 7, 9], "m": [0, 3, 7, 12], "maj": [0, 4, 7, 12], "7b9": [0, 4, 7, 10, 13], "6": [0, 4, 7, 9]}


## Chord tones placed close around middle C (a pianist's "rootless" style).
func voicing(root: int, q: String, low := 55) -> Array:
	var out := []
	for iv in Q[q]:
		var m: int = root + iv
		while m < low:
			m += 12
		while m >= low + 12:
			m -= 12
		out.append(m)
	out.sort()
	return out


# ---------- the tracks ----------

## THE END OF THE MUSIC (stage 8+): Pip's own title song, the same notes, the same key (you know
## it by now), slowed down about nine times and dropped two octaves, until it barely holds together.
## No playing, no drama: long tones that swell up out of nothing and fade, long empty gaps between
## them, and far underneath, a low hum. Like the song is still going after everyone has left.
func _slowed() -> void:
	var e := 2.1  # (the title song: 0.25)
	_start(64 * e)
	var mel := [[72, 2], [76, 2], [79, 2], [76, 2], [77, 2], [81, 2], [79, 4], [76, 2], [72, 2], [74, 2], [76, 2], [74, 4], [67, 4],
		[72, 2], [76, 2], [79, 2], [84, 2], [83, 2], [81, 2], [79, 4], [77, 2], [76, 2], [74, 2], [71, 2], [72, 6], [-1, 2]]
	var t := 0.0
	for nt in mel:
		if nt[0] > 0:
			note(t + rng.randf_range(0.0, 0.25), nt[1] * e * 0.7, nt[0] - 24, 0.3, "slowbox")  # two octaves down
		t += nt[1] * e
	var chords := [60, 65, 60, 67, 60, 67, 65, 60]
	for bar in 8:  # the bass of the title song's chords: now just a hum, far below, coming and going
		if bar % 2 == 0 or bar == 7:
			note(bar * 8 * e + 2 * e, 4 * e, chords[bar] - 36, 0.07, "hum")


## Title: Pip's song on a music box, with a soft piano and a gentle bass.
func _theme() -> void:
	var e := 0.25
	_start(64 * e)
	var mel := [[72, 2], [76, 2], [79, 2], [76, 2], [77, 2], [81, 2], [79, 4], [76, 2], [72, 2], [74, 2], [76, 2], [74, 4], [67, 4],
		[72, 2], [76, 2], [79, 2], [84, 2], [83, 2], [81, 2], [79, 4], [77, 2], [76, 2], [74, 2], [71, 2], [72, 6], [-1, 2]]
	var t := 0.0
	for nt in mel:
		if nt[0] > 0:
			note(t, nt[1] * e * 0.9, nt[0], 0.22, "bell")
			note(t, nt[1] * e * 0.9, nt[0] - 12, 0.05, "flute")
		t += nt[1] * e
	var chords := [[60, "maj7"], [65, "maj7"], [60, "maj7"], [67, "7"], [60, "maj7"], [67, "7"], [65, "6"], [60, "maj"]]
	for bar in 8:
		var c: Array = chords[bar]
		var b0: float = bar * 8 * e
		for k in 4:  # gentle broken chords
			var v := voicing(c[0], c[1], 52)
			note(b0 + k * 2 * e, 2 * e, v[k % v.size()], 0.09, "piano")
		note(b0, 4 * e, c[0] - 24, 0.22, "bass")
		note(b0 + 4 * e, 4 * e, c[0] - 17, 0.18, "bass")
		drum(b0, "brush", 0.15)
		drum(b0 + 4 * e, "brush", 0.12)


## Swing: 16 bars in F. Walking bass, vibraphone melody, e-piano comping, ride cymbal and brushes.
func _jazz() -> void:
	var beat := 60.0 / 132.0
	_start(64 * beat)
	var sw := 0.66  # the swung "and"
	var prog := [[65, "maj7"], [62, "m7"], [67, "m7"], [60, "7"], [69, "m7"], [62, "7"], [67, "m7"], [60, "7"],
		[65, "maj7"], [65, "7"], [70, "maj7"], [70, "m6"], [69, "m7"], [62, "7b9"], [67, "m7"], [65, "6"]]
	# The head: [midi, beat in bar, length in beats]
	var mel := [
		[[72, 0, sw], [69, sw, 1 - sw], [72, 1, 1], [76, 2, 1.5], [74, 3 + sw, 1 - sw]],
		[[72, 0, 1], [69, 1, sw], [65, 1 + sw, 2]],
		[[70, 0, sw], [74, sw, 1 - sw], [77, 1, 1], [76, 2, sw], [74, 2 + sw, 1 - sw], [72, 3, 1]],
		[[70, 0, 1.5], [69, 1 + sw, 1 - sw], [67, 2, 2]],
		[[72, 0, sw], [76, sw, 1 - sw], [79, 1, 1.5], [76, 2 + sw, 1 - sw], [72, 3, 1]],
		[[78, 0, 1], [74, 1, sw], [72, 1 + sw, 2]],
		[[70, 0, sw], [69, sw, 1 - sw], [67, 1, sw], [70, 1 + sw, 1 - sw], [74, 2, 2]],
		[[72, 0, 1], [70, 1, sw], [67, 1 + sw, 1 - sw], [64, 2, 2]],
		[[77, 0, sw], [76, sw, 1 - sw], [72, 1, 1], [69, 2, sw], [72, 2 + sw, 1.2]],
		[[75, 0, 1], [72, 1, sw], [69, 1 + sw, 1 - sw], [65, 2, 2]],
		[[74, 0, sw], [77, sw, 1 - sw], [81, 1, 1.5], [79, 2 + sw, 1 - sw], [77, 3, 1]],
		[[73, 0, 1], [77, 1, sw], [73, 1 + sw, 1 - sw], [70, 2, 2]],
		[[72, 0, sw], [69, sw, 1 - sw], [72, 1, sw], [76, 1 + sw, 1.2], [74, 3, 1]],
		[[72, 0, sw], [78, sw, 1 - sw], [74, 1, 2.5]],
		[[70, 0, sw], [74, sw, 1 - sw], [77, 1, 1], [76, 2, sw], [70, 2 + sw, 1 - sw], [72, 3, 1]],
		[[69, 0, sw], [65, sw, 3]],
	]
	for bar in 16:
		var b0: float = bar * 4 * beat
		var c: Array = prog[bar]
		var nxt: Array = prog[(bar + 1) % 16]
		var hers: bool = bar % [99, 16, 8, 4][cats] < 2 and cats > 0  # two bars of cat, then the vibraphone alone, for longer and longer
		for m in mel[bar]:
			note(b0 + m[1] * beat, m[2] * beat * 0.95, m[0], 0.2 * (CAT_UNDER if hers else 1.0), "vibes")
		if hers:
			_sing(b0, beat, mel[bar].map(func(m): return [m[1], m[2], m[0]]))
		# Comping: the "Charleston" (1, and-of-2), sometimes pushed.
		var v := voicing(c[0], c[1], 55)
		var hits := [[0.0, 0.8], [1.0 + sw, 0.6]] if rng.randf() < 0.6 else [[0.0 + sw, 0.5], [2.0 + sw, 0.9]]
		for h in hits:
			for m in v:
				note(b0 + h[0] * beat, h[1] * beat, m, 0.07, "epiano")
		# Walking bass: root, chord tone, fifth, then a step into the next chord.
		var root: int = c[0] - 24
		while root > 45:
			root -= 12
		var nroot: int = nxt[0] - 24
		while nroot > 45:
			nroot -= 12
		var third: int = root + (3 if (c[1] as String).begins_with("m") else 4)
		var walk := [root, third if rng.randf() < 0.5 else root + 7, root + 7, nroot + (1 if rng.randf() < 0.5 else -1)]
		for k in 4:
			note(b0 + k * beat, beat * 0.9, walk[k], 0.3, "bass")
		# Drums: ride "ding, ding-ga-ding", hi-hat on 2 and 4, soft brush, a feathered kick.
		for k in 4:
			drum(b0 + k * beat, "ride", 0.35)
			drum(b0 + k * beat, "kick", 0.12)
			if k % 2 == 1:
				drum(b0 + k * beat, "hat", 0.5)
				drum(b0 + (k + sw) * beat, "ride", 0.22)
		if rng.randf() < 0.5:
			drum(b0 + (3 + sw) * beat, "snare", 0.12)
		drum(b0 + 2 * beat, "brush", 0.2)


## Bossa nova in C for the shop: flute melody, nylon-ish piano, rim clicks and shaker.
func _shop() -> void:
	var beat := 60.0 / 112.0
	_start(32 * beat)
	var prog := [[60, "maj7"], [60, "maj7"], [62, "m7"], [67, "7"], [64, "m7"], [69, "7"], [62, "m7"], [67, "7"]]
	var mel := [[76, 0, 1.5], [74, 1.5, 0.5], [72, 2, 1], [69, 3, 1], [71, 4, 3], [72, 7, 1],
		[74, 8, 1.5], [77, 9.5, 0.5], [76, 10, 1], [74, 11, 1], [72, 12, 3.5], [-1, 15.5, 0.5],
		[76, 16, 1.5], [79, 17.5, 0.5], [79, 18, 1], [76, 19, 1], [73, 20, 3], [74, 23, 1],
		[77, 24, 1.5], [76, 25.5, 0.5], [74, 26, 1], [71, 27, 1], [72, 28, 4]]
	# The flute asks, the cat answers. Later only the second time, and in the end only the last three notes of it.
	var answers: Array = [[], [[26, 32]], [[24, 32]], [[8, 16], [24, 32]]][cats]
	for m in mel:
		if m[0] > 0:
			note(m[1] * beat, m[2] * beat * 0.95, m[0], 0.16 * (CAT_UNDER if answers.any(func(a): return m[1] >= a[0] and m[1] < a[1]) else 1.0), "flute")
	for a in answers:
		_sing(0.0, beat, mel.filter(func(m): return m[0] > 0 and m[1] >= a[0] and m[1] < a[1]).map(func(m): return [m[1], m[2], m[0]]))
	for bar in 8:
		var b0: float = bar * 4 * beat
		var c: Array = prog[bar]
		var v := voicing(c[0], c[1], 57)
		for h in [0.0, 1.5, 2.5, 3.5]:  # bossa comp
			for m in v:
				note(b0 + h * beat, 0.45 * beat, m, 0.05, "piano")
		var root: int = c[0] - 24
		while root > 45:
			root -= 12
		note(b0, 1.4 * beat, root, 0.3, "bass")
		note(b0 + 1.5 * beat, 0.45 * beat, root + 7, 0.26, "bass")
		note(b0 + 2 * beat, 1.4 * beat, root + 7, 0.28, "bass")
		note(b0 + 3.5 * beat, 0.45 * beat, root, 0.26, "bass")
		for k in 8:
			drum(b0 + k * 0.5 * beat, "shaker", 0.35 if k % 2 == 0 else 0.22)
		for h in [0.0, 1.5, 3.0]:
			drum(b0 + h * beat, "rim", 0.3)
		drum(b0, "kick", 0.25)
		drum(b0 + 2 * beat, "kick", 0.2)


## Intense: A minor, 150 bpm. Driving bass, four-on-the-floor in the second half, arpeggios, a pad, a lead.
func _intense() -> void:
	var beat := 60.0 / 150.0
	_start(64 * beat)
	var prog := [[57, "m"], [57, "m"], [53, "maj"], [53, "maj"], [55, "maj"], [55, "maj"], [52, "7"], [52, "7"],
		[57, "m"], [55, "maj"], [53, "maj"], [52, "7"], [50, "m"], [53, "maj"], [52, "7"], [52, "7"]]
	var lead := [[76, 0, 1.5], [74, 1.5, 0.5], [72, 2, 1], [71, 3, 1], [72, 4, 2], [69, 6, 2],
		[77, 8, 1.5], [76, 9.5, 0.5], [74, 10, 2], [72, 12, 2], [71, 14, 2],
		[79, 16, 1.5], [77, 17.5, 0.5], [76, 18, 1], [74, 19, 1], [72, 20, 2], [71, 22, 1], [72, 23, 1],
		[68, 24, 2], [71, 26, 2], [76, 28, 4]]
	for bar in 16:
		var b0: float = bar * 4 * beat
		var c: Array = prog[bar]
		var v := voicing(c[0], c[1], 57)
		for m in v.slice(0, 3):
			note(b0, 4 * beat * 0.98, m, 0.035, "pad")
		for k in 16:  # 16th-note arpeggio
			note(b0 + k * 0.25 * beat, 0.22 * beat, v[[0, 1, 2, 1][k % 4] if k % 8 < 4 else [2, 1, 0, 2][k % 4]] + 12, 0.045, "saw")
		var root: int = c[0] - 24
		while root > 43:
			root -= 12
		for k in 8:  # driving 8ths, octave jump
			note(b0 + k * 0.5 * beat, 0.45 * beat, root + (12 if k % 4 == 3 else 0), 0.24, "pluck")
		for k in 4:
			if bar >= 8 or k % 2 == 0:
				drum(b0 + k * beat, "kick", 0.55)
			if k % 2 == 1:
				drum(b0 + k * beat, "snare", 0.4)
		for k in 8:
			drum(b0 + k * 0.5 * beat, "hat" if k % 2 == 0 else "ohat", 0.25 if k % 2 == 0 else 0.12)
		if bar % 4 == 3:  # fill
			for k in 4:
				drum(b0 + (3.0 + k * 0.25) * beat, "snare", 0.2 + k * 0.06)
	for m in lead:  # the melody comes in the second time through
		note((32 + m[1]) * beat, m[2] * beat * 0.95, m[0], 0.11, "lead")


# ---------- the cats ----------

## One cat, one breath. notes: [[start, seconds, midi], ...], joined by glides. how: see cat_voice.HOW.
func meow(notes: Array, vol: float, how := {}) -> void:
	if abort:
		return
	if not cat:
		cat = CatVoice.new()
		cat.rng.seed = 7
		cat.abort = func(): return abort
	var o := voice.duplicate()
	o.merge(how, true)
	if cat_gain > 0.0:
		buf = cat.sing(buf, RATE, notes, vol * cat_gain, o)


## The tune's own melody, sung: notes that follow each other are one breath. [[beat, beats, midi], ...] from b0.
func _sing(b0: float, beat: float, notes: Array) -> void:
	var line := []
	for n in notes:
		if not line.is_empty() and b0 + n[0] * beat - line[-1][0] - line[-1][1] > .08:
			meow(line, CAT_LEVEL)
			line = []
		line.append([b0 + n[0] * beat, n[1] * beat * .97, n[2]])
	if not line.is_empty():
		meow(line, CAT_LEVEL)
