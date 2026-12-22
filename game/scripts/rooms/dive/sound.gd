extends Node
# Original wind, regulator and hull resonance. Each layer loops at a different period.
var layers := []
var next := 1.0
var index := 0
var rng := RandomNumberGenerator.new()
var heard := {}
var calls := []
var whisper := AudioStreamPlayer.new()
const HULL := [preload("res://audio/night/timber.wav"),preload("res://audio/night/sloshing.wav"),preload("res://audio/night/wood_tap.wav")]

## The deep set (tools/make_dive_audio.py): original, synthesised here, nothing licensed.
const DEEP := "res://audio/dive/"
var ears: Node3D
var depth := 0.
var bed := AudioStreamPlayer.new()
var hum := AudioStreamPlayer.new()
var lungs := AudioStreamPlayer.new()
var low := AudioStreamPlayer.new()      # the cello: one voice, so two giants never talk at once
var since := 99.
var next_breath := 1.5
var next_event := 14.
var last_kind := ""

func _deep(sound_name: String, loop := false) -> AudioStream:
	var s: AudioStreamWAV = load(DEEP+sound_name+".wav")
	if loop and s.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.get_length()*s.mix_rate)
	return s

## A big thing has come into view: one low bowed swell, lower and longer the bigger it is (1-6).
## Says no while another is still sounding, so the caller can ask again later.
func omen(grade: int, gain: float, now := false) -> bool:
	if since < 13. and not now: return false
	since = 0.
	low.stream = _deep("omen_%d"%grade)
	low.volume_db = -5.+linear_to_db(maxf(gain,.00001))
	low.play()
	return true

var next_call := 7.
## Real animals, far off and out of sight: dolphins only near the surface, killer whales through the
## middle water, humpback song carrying all the way down but slower and duller the deeper he is.
func _animals(dt: float, gain: float):
	next_call -= dt
	if next_call > 0.: return
	next_call = rng.randf_range(17.,34.)
	var kinds := ["hump"]
	if depth < 55.: kinds.append_array(["dolphin","dolphin"])
	if depth > 18. and depth < 135.: kinds.append("orca")
	var kind: String = kinds[rng.randi_range(0,kinds.size()-1)]
	var side := rng.randf()*TAU
	var off := Vector3(cos(side)*26., rng.randf_range(-3.,9.), sin(side)*26.)
	var sunk := clampf(depth/196.,0.,1.)
	_once("%s_%d"%[kind,rng.randi_range(1,3)], {"hump":1.,"dolphin":-7.,"orca":-4.}[kind]-5.*sunk, gain, off, rng.randf_range(.94,1.04)*(1.-.16*sunk))

## Something behind him, after a thing has gone: one of twelve, never the same one twice until all
## have been heard (tools/make_dive_audio.py, cave()).
var bag := []
func boom(gain: float): _once("boom", 5., gain, Vector3(0,-3.,-5.), rng.randf_range(.82,.94))

func cave(gain: float):
	if bag.is_empty():
		bag = range(1,13)
		bag.shuffle()
	_once("cave_%d"%bag.pop_back(), 1., gain, Vector3(rng.randf_range(-9.,9.),rng.randf_range(-2.,4.),13.))
	# Nothing else speaks over it.
	next_event = maxf(next_event, 12.)
	next_call = maxf(next_call, 14.)

func click(gain: float): _once("switch", -14., gain, Vector3(.2,-.2,-.4))
func lid(gain: float): _once("lid", -3., gain, Vector3(6,0,-6))

func _once(sound_name: String, db: float, gain: float, off: Vector3, pitch := 1.):
	if gain <= 0.: return
	var p := AudioStreamPlayer3D.new()
	add_child(p)
	p.stream = _deep(sound_name)
	p.volume_db = db+linear_to_db(gain)
	p.pitch_scale = pitch
	p.bus = "Fx"
	p.unit_size = 12.
	p.attenuation_filter_cutoff_hz = 20500.
	p.global_position = (ears.global_transform*off) if ears else off
	p.finished.connect(p.queue_free)
	p.play()

## Breathing, the bed of the sea, and now and then something in it. Long silences on purpose:
## creaks from the first wrecks down, clicking from mid-water, voices only in the deep.
func _under(dt: float, gain: float, wet: bool):
	since += dt
	var lift := linear_to_db(maxf(gain,.0001))
	for p in [[bed,-13.],[hum,lerpf(-34.,-15.,smoothstep(20.,150.,depth))]]:
		if wet and not p[0].playing: p[0].play()
		p[0].volume_db = move_toward(p[0].volume_db, p[1]+lift if wet else -80., dt*(14. if wet else 62.))
		if not wet and p[0].volume_db <= -79.: p[0].stop()
	if not wet:
		lungs.stop()
		low.stop()
		return
	next_breath -= dt
	if next_breath <= 0.:
		lungs.stream = _deep("breath_%d"%rng.randi_range(1,3))
		lungs.volume_db = -15.+lift
		lungs.pitch_scale = rng.randf_range(.94,1.05)
		lungs.play()
		next_breath = lungs.stream.get_length()+rng.randf_range(.3,1.5)
	_animals(dt, gain)
	next_event -= dt
	if next_event > 0.: return
	next_event = rng.randf_range(15.,31.)
	var kinds := ["creak"]
	if depth > 40.: kinds.append_array(["clicks","creak"])
	if depth > 75.: kinds.append("beast")
	if depth > 130.: kinds.append_array(["beast","clicks"])
	if kinds.size() > 1: kinds = kinds.filter(func(k): return k != last_kind)
	last_kind = kinds[rng.randi_range(0,kinds.size()-1)]
	var side := rng.randf()*TAU
	var off := Vector3(cos(side)*14., rng.randf_range(-7.,4.), sin(side)*14.)
	_once("%s_%d"%[last_kind, rng.randi_range(1, 4 if last_kind=="creak" else 3)], {"creak":-2.,"clicks":-5.,"beast":-1.}[last_kind], gain, off, rng.randf_range(.8,1.02))

func _ready():
	for p in [bed,hum,lungs,low]:
		add_child(p)
		p.bus = "Fx"
		p.volume_db = -80
	bed.stream = _deep("bed", true)
	hum.stream = _deep("hum", true)
	rng.seed = 847
	add_child(whisper)
	whisper.bus = "Fx"
	whisper.stream = preload("res://assets/sounds/whispers/four_voices_whispering_2.mp3")
	whisper.pitch_scale = .81
	# Shark, the two hands, the mouth, and the boat's own hull on the way back.
	for grade in [5,3,4,6,1]:
		var cue := AudioStreamPlayer.new()
		add_child(cue)
		cue.stream = _deep("omen_%d"%grade)
		cue.bus = "Fx"
		calls.append(cue)
	for i in 3:
		var stream := AudioStreamWAV.new()
		var rate := 11025
		var count := [77175,55125,66150][i] as int
		var data := PackedByteArray()
		data.resize(count*2)
		var slow := 0.
		var fast := 0.
		for j in count:
			var x := float(j)/rate
			var a := x*TAU
			var r := rng.randf_range(-1,1)
			slow = lerpf(slow,r,.046)
			fast = lerpf(fast,r,.46)
			var sample := 0.
			if i==0:
				var rain := (fast-slow)*(.24+.07*sin(3*a/7))
				sample = slow*(.54+.23*sin(a/7)) + fast*.27*pow(.5+.5*sin(2*a/7),3)+rain
			elif i==1:
				var inhale := pow(maxf(0,sin(a/5)),.8)
				var exhale := maxf(0,-sin(a/5))
				sample = (fast-slow)*.32*inhale+slow*exhale+.025*exhale*sin(a*(281+sin(a*3)))
			else:
				sample = slow+.091*sin(47*a)+.06*sin(47.5*a)+.029*sin(a*91)
			var env := minf(1,minf(j,count-j)/430.)
			data.encode_s16(2*j,clampi(int(sample*env*30000),-32767,32767))
		stream.data = data
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = rate
		stream.loop_end = count
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		var p := AudioStreamPlayer.new()
		add_child(p)
		p.stream = stream
		p.bus = "Fx"
		p.volume_db = -80
		p.play()
		layers.append(p)

func anomaly(u: float, gain: float):
	if u<0. or u>=2.15:
		if whisper.playing: whisper.stop()
		return
	if not whisper.playing: whisper.play()
	var mix := smoothstep(.0,.58,u)*(1.-smoothstep(1.31,2.1,u))
	whisper.volume_db = -29.+linear_to_db(maxf(gain*mix,.00001))

func reveal(index: int, gain: float):
	if heard.has(index): return
	heard[index] = true
	for old in calls:
		if old.playing: old.volume_db -= 5.
	low.stop()
	since = 0.
	calls[index].volume_db = -6.+linear_to_db(maxf(gain,.00001))
	calls[index].play()

func mix_room(dt: float, wet: bool, air: bool, gain: float):
	for cue in calls:
		if cue.playing and not wet: cue.volume_db = move_toward(cue.volume_db,-80,dt*32)
	for i in 3:
		var level: float = ([-80,-80,-80] if wet else [-15,-12 if air else -80,-30])[i]
		layers[i].volume_db = move_toward(layers[i].volume_db,level+linear_to_db(maxf(.0001,gain)),dt*62)
		layers[i].pitch_scale = 1.46 if air and i==1 else 1.
	_under(dt, gain, wet)
	next -= dt
	if next<=0 and gain>.05 and not wet:
		next = rng.randf_range(3.2,6.7)
		var sound := AudioStreamPlayer.new()
		add_child(sound)
		sound.stream = HULL[index%3]
		index += 1
		sound.pitch_scale = rng.randf_range(.23,.39) if wet else rng.randf_range(.65,.94)
		sound.volume_db = (-26 if wet else -19)+linear_to_db(gain)
		sound.bus = "Fx"
		sound.finished.connect(sound.queue_free)
		sound.play()
