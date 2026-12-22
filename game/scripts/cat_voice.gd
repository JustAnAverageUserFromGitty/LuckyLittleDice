extends RefCounted
## A cat that can sing any note. It plays back no recording: tools/cat_voice.py measured one real meow (audio/cat/voice.json) and this
## sings with that mouth. The pitch is free, the mouth keeps its own size, so a high note is the same cat and not a sped-up one.
##   sing(buf, rate, [[start, seconds, midi], ...], vol, how)   one breath: the notes in the list are joined by glides. Call it again for another cat.
## Two voices: HOW is close to the real cat. SOFT and BITS are a synthesizer that meows: one plain wave and a filter that opens and
## closes on every note, following the way the real cat's mouth moved. BITS is the same thing on an old game console.
## Notes past the end of buf wrap to its start, so a tune can loop.

const HOW := {
	"attack": .012, "decay": .35, "sustain": .78, "release": .09,   # seconds, sustain 0..1
	"glide": .075,       # seconds from one joined note to the next
	"scoop": .6,         # how much of the real cat's slide into a note is kept
	"fall": .45,         # and of its slide down at the end
	"vibrato": 20.0, "vibrato_rate": 5.3, "vibrato_wait": .3,   # cents, times a second, seconds before it starts
	"chorus": 0.0, "chorus_cents": 9.0,   # 0..1: how loud the two other cats are, and how far off
	"drift": 5.0,        # cents: nobody holds a note perfectly
	"breath": .5,
	"size": .16,         # 0 = one mouth for all notes, 1 = the mouth shrinks as fast as the note rises (a sped-up tape)
	"mouth": 1.0,        # how far the mouth keeps moving in a long note
	"soft": 2.5,         # dB an octave taken off above 1500 a second. 0 = as bright as the recording
	"opens_in": .12, "early": .035,   # seconds to open the mouth, and how much of that comes before the beat, as singers do
	"open": .16, "wide": .30, "end": .50,   # the moments of the real meow used for: opening, holding (open..wide), closing
	"synth": false,      # true: a plain wave through a filter, instead of the measured mouth
	"low": 420.0, "high": 1900.0,     # synth: where the filter is when the mouth is closed and wide open
	"yawn": 0.0,         # seconds until a held note has closed its mouth again. 0 = stays open
	"bits": false,       # 32 steps in a wave, 16 heights, everything changes 60 times a second and the mouth 20
}
const SOFT := {"synth": true, "attack": .035, "decay": .5, "sustain": .7, "release": .13, "glide": .09, "scoop": .4, "fall": .4,
	"vibrato": 16.0, "vibrato_rate": 4.8, "vibrato_wait": .35, "chorus": .35, "chorus_cents": 7.0, "drift": 3.0, "breath": .12, "mouth": .3,
	"opens_in": .15, "early": .05, "yawn": .7, "size": .5}
const BITS := {"synth": true, "bits": true, "attack": .03, "decay": .5, "sustain": .7, "release": .11, "glide": .09, "scoop": .4, "fall": .4,
	"vibrato": 16.0, "vibrato_rate": 5.0, "vibrato_wait": .35, "drift": 0.0, "breath": 0.0, "mouth": 0.0,
	"opens_in": .15, "early": .05, "yawn": .7, "size": .5}
const N := 512
const BLOCK := 64

var ok := false
var rng := RandomNumberGenerator.new()
var abort := func(): return false
var _grid: Array
var _phase: Array
var _time: Array
var _cents: Array
var _level: Array
var _breath: Array
var _mouth: Array
var _tables := {}
var _made_for := []
var _wide := []                      # how open the mouth was at each moment, 0..1, from the recording
var _sin := PackedFloat32Array()


func _init(path := "res://audio/cat/voice.json"):
	var f := FileAccess.open(path, FileAccess.READ)
	if not f: return
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	_grid = d.grid
	_phase = d.phase
	_time = d.time
	_cents = d.cents
	_level = d.level
	_breath = d.breath
	_mouth = d.mouth
	_sin.resize(N)
	for i in N: _sin[i] = sin(TAU * i / N)
	for m in _mouth:                 # the middle of the sound between 300 and 4000 a second
		var sum := 0.
		var all := 0.
		for g in _grid.size():
			if _grid[g] < 300. or _grid[g] > 4000.: continue
			var e := pow(10., m[g] / 10.)
			sum += e * log(_grid[g])
			all += e
		_wide.append(sum / all)
	var raw := _wide.duplicate()     # a filter glides where a real mouth can snap shut
	for k in raw.size():
		var near := 0.
		var weight := 0.
		for q in raw.size():
			var w := exp(-pow((_time[q] - _time[k]) / .05, 2.))
			near += raw[q] * w
			weight += w
		_wide[k] = near / weight
	var lo: float = _wide.min()
	var hi: float = _wide.max()
	for k in _wide.size(): _wide[k] = (_wide[k] - lo) / (hi - lo)
	ok = true


## Where this second of the real meow lies among the measured moments, as 12.4 = between 12 and 13.
func _key(t: float) -> float:
	var k := clampi(_time.bsearch(t), 1, _time.size() - 1)
	return k - 1 + clampf((t - _time[k - 1]) / (_time[k] - _time[k - 1]), 0., .999)

func _at(list: Array, t: float) -> float:
	var k := clampi(_time.bsearch(t), 1, _time.size() - 1)
	return lerpf(list[k - 1], list[k], clampf((t - _time[k - 1]) / (_time[k] - _time[k - 1]), 0., 1.))

## One turn of the voice at this pitch with the mouth as it was at that moment. All turns start in step, so two can be blended without a click.
func _table(key: int, semi: int, rate: int, o: Dictionary) -> PackedFloat32Array:
	var id := (key << 8) | semi
	if _tables.has(id): return _tables[id]
	var f := 440. * pow(2., (semi - 69) / 12.)
	var grow := pow(2., (semi - 74) / 12. * o.size)
	var out := PackedFloat32Array()
	out.resize(N + 1)
	var power := 0.
	var m: Array = _mouth[key]
	var top := minf(rate * .46, 10000.)
	var g := 0
	var filter: float = o.low * pow(o.high / o.low, _wide[key]) * grow
	for h in range(1, mini(int(top / f), 160) + 1):
		var at := h * f / grow
		while g < _grid.size() - 2 and _grid[g + 1] < at: g += 1
		var u := clampf((at - _grid[g]) / (_grid[g + 1] - _grid[g]), 0., 1.)
		var a := pow(10., lerpf(m[g], m[g + 1], u) / 20. - maxf(0., log(h * f / 1500.) / log(2.)) * o.soft / 20.) * (1. - smoothstep(top * .8, top * 1.02, h * f))
		var p := posmod(int((lerpf(_phase[g], _phase[g + 1], u) / TAU + .25) * N), N)
		if o.synth:                  # softer than a saw, and a filter with a small bump where it is open
			var z := h * f / filter
			a = pow(h, -1.15) / sqrt(pow(1. - z * z, 2.) + z * z * .11) * (1. - smoothstep(4500., 8000., h * f))
			p = 0
		power += a * a
		if a < .0008: continue
		for i in N: out[i] += a * _sin[(h * i + p) & (N - 1)]
	var k := .5 / sqrt(maxf(power, 1e-9))
	for i in N: out[i] *= k
	if o.bits:
		var peak := .001
		for x in out: peak = maxf(peak, absf(x))
		var flat := PackedFloat32Array()
		for i in 32: flat.append(roundf((out[i * N / 32 + N / 64] / peak * .5 + .5) * 15.) / 7.5 - 1.)
		var mean := 0.
		for x in flat: mean += x / 32.
		for i in N:                  # stairs, with the very edge rounded so they don't hiss
			var c := i * 32 / N
			out[i] = (lerpf(flat[c], flat[(c + 1) & 31], smoothstep(.62, 1., fposmod(i * 32. / N, 1.))) - mean) * peak
	out[N] = out[0]
	_tables[id] = out
	return out


func sing(buf: PackedFloat32Array, rate: int, line: Array, vol: float, how := {}) -> PackedFloat32Array:
	if not ok or line.is_empty(): return buf
	var o := HOW.duplicate()
	o.merge(how, true)
	var kind := [rate, o.size, o.soft, o.synth, o.low, o.high, o.bits]
	if kind != _made_for:
		_tables.clear()
		_made_for = kind
	buf = _voice(buf, rate, line, vol, o, 0., 0.)
	if o.chorus > 0.:
		for side in [-1., 1.]:
			buf = _voice(buf, rate, line, vol * .62 * o.chorus, o, side * o.chorus_cents, .011 + .006 * side)
	return buf


func _voice(buf: PackedFloat32Array, rate: int, line: Array, vol: float, o: Dictionary, off: float, late: float) -> PackedFloat32Array:
	var first: float = line[0][0]
	var last: Array = line[-1]
	var length: float = last[0] + last[1] - first
	var closing := minf(.24, last[1] * .42)
	var opening := minf(o.opens_in, line[0][1] * .5)
	var total: float = length + o.release * 3.5
	var start := int((first + late - minf(o.early, opening * .4)) * rate)
	var size := buf.size()
	var blocks := int(total * rate / BLOCK)
	var dt := float(BLOCK) / rate
	var home := (_at(_cents, o.open) + _at(_cents, o.wide)) * .5
	var i := 0                       # the note being sung
	var ph := rng.randf() * N
	var beat := rng.randf() * TAU
	var wander := [rng.randf() * 99., rng.randf() * 99., rng.randf() * 99.]
	var pos := 0.                    # the mouth now, as in _key
	var semi := 0                    # the pitch the tables were made for, and how far it has blended over from the one before
	var over := 1.
	var a0: PackedFloat32Array
	var a1: PackedFloat32Array
	var b0: PackedFloat32Array
	var b1: PackedFloat32Array
	var was := 0
	var inc0 := 0.
	var amp0 := 0.
	var lp := 0.
	var lp2 := 0.
	var where := 0.
	var slow_at := 0.
	var slow_pitch := 0.
	var slow_amp := 0.
	for b in blocks:
		if b % 256 == 0 and abort.call(): return buf
		var t := b * dt
		while i < line.size() - 1 and first + t >= line[i + 1][0]: i += 1
		var since: float = first + t - line[i][0]
		# pitch: the note, the slide from the one before, the cat's own slide in and out, vibrato, and a hand that is never quite still
		var midi: float = line[i][2]
		var joined := i > 0
		var slide := minf(o.glide, line[i][1] * .4)
		if joined and since < slide: midi = lerpf(line[i - 1][2], midi, smoothstep(0., slide, since))
		var left := length - t
		# the mouth: opens as the real one did, keeps moving without ever repeating, half closes between joined notes, and closes at the end
		var held: float = lerpf(o.open, o.wide, .5 + .5 * o.mouth * _noise(t * 1.7, wander[0]))
		if o.yawn > 0.: held = lerpf(held, o.end * .9, smoothstep(0., 1., clampf((since - opening) / o.yawn, 0., 1.)))
		where = held
		if t < opening + .08: where = lerpf(lerpf(.03, o.open, minf(1., t / opening)), held, smoothstep(opening, opening + .08, t))
		if joined: where = lerpf(where, .115, .75 * exp(-pow((since - .03) / .045, 2.)))
		if left < closing: where = lerpf(where, o.end, smoothstep(closing, 0., left))
		var cents: float = off + o.drift * _noise(t * 2.3, wander[1])
		if t < opening + .1: cents += o.scoop * clampf(_at(_cents, where) - home, -330., 40.) * (1. - smoothstep(opening * .7, opening + .1, t))
		if left < closing: cents += o.fall * minf(0., _at(_cents, where) - home) * smoothstep(closing, closing * .4, left)
		var ready: float = smoothstep(o.vibrato_wait, o.vibrato_wait + .35, since if not joined else since + o.vibrato_wait * .5)
		beat += TAU * o.vibrato_rate * (1. + .07 * _noise(t * 1.1, wander[2])) * dt
		cents += o.vibrato * ready * sin(beat)
		var real := midi + cents / 100.
		if o.bits:
			if b % 6 == 0: slow_pitch = roundf(real * 16.) / 16.   # sixty times a second, in small steps
			if b % 17 == 0: slow_at = where
			real = slow_pitch
			where = slow_at
		var inc := 440. * pow(2., (real - 69.) / 12.) / rate * N
		# loudness
		var amp: float = minf(1., t / o.attack) * lerpf(o.sustain, 1., exp(-since / o.decay))
		if joined: amp *= 1. - .22 * exp(-pow((since - .02) / .035, 2.))
		amp *= pow(_at(_level, where), .3) * (1. + .05 * _noise(t * 4.1, wander[2] + 40.))
		if left < 0.: amp *= exp(left / o.release * 1.6)
		amp *= vol * (1. - .25 * smoothstep(80., 96., midi))
		if o.bits:
			if b % 6 == 0: slow_amp = roundf(amp / vol * 15.) / 15. * vol
			amp = slow_amp
		if b == blocks - 1: amp = 0.
		var to := _key(where)
		if b == 0:
			pos = to
			inc0 = inc
			semi = clampi(roundi(real), 24, 108)
			was = semi
		if over >= 1.:
			was = semi
			if absf(real - semi) > .6:
				semi = clampi(roundi(real), 24, 108)
				over = 0. if semi != was else 1.
		var key := int(pos) if to >= pos or pos > int(pos) else int(pos) - 1
		key = clampi(key, 0, _mouth.size() - 2)
		var w0 := pos - key
		var w1 := clampf(to - key, 0., 1.)   # at most one moment further in a block
		pos = key + w1
		a0 = _table(key, semi, rate, o)
		a1 = _table(key + 1, semi, rate, o)
		var s0 := over
		if over < 1.:
			b0 = _table(key, was, rate, o)
			b1 = _table(key + 1, was, rate, o)
			over = minf(1., over + .25)
		var air: float = o.breath * _at(_breath, where) * .5
		var wet: float = clampf(inc / N * 3.2, .05, .7)
		var at := posmod(start + b * BLOCK, size)
		for k in BLOCK:
			var u := (k + 1.) / BLOCK
			var j := int(ph)
			var r := ph - j
			var w := w0 + (w1 - w0) * u
			var x := a0[j] + (a0[j + 1] - a0[j]) * r
			x += (a1[j] + (a1[j + 1] - a1[j]) * r - x) * w
			if s0 < 1.:
				var y := b0[j] + (b0[j + 1] - b0[j]) * r
				y += (b1[j] + (b1[j + 1] - b1[j]) * r - y) * w
				x = y + (x - y) * (s0 + (over - s0) * u)
			lp += (rng.randf() - .5 - lp) * wet
			lp2 += (lp - lp2) * .12
			buf[at] += (x + (lp - lp2) * air) * (amp0 + (amp - amp0) * u)
			at += 1
			if at == size: at = 0
			ph += inc0 + (inc - inc0) * u
			if ph >= N: ph -= N
		inc0 = inc
		amp0 = amp
	return buf


## Smooth and never periodic, about -1..1.
func _noise(t: float, seed_at: float) -> float:
	t += seed_at
	var a := floorf(t)
	return lerpf(_rand(a), _rand(a + 1.), smoothstep(0., 1., t - a))

func _rand(x: float) -> float:
	return fposmod(sin(x * 12.9898) * 43758.5453, 1.) * 2. - 1.
