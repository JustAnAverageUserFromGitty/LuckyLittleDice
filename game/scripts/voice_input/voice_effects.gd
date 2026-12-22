extends Node
## Plays the player's own voice back to them, changed: muffled, under water, in a big hall.
## Off unless the player turns it on. It plays what arrives and keeps nothing.
##
##   main.mic.effects.use("underwater")     main.mic.effects.volume = .5

signal feedback_stopped                 # it began to howl through the speakers, so it was cut

const BUS := "Voice"
## low pass in Hz, reverb size, reverb amount, wobble, dry amount
const KINDS := {
	"clean": {"cut": 20000.0, "room": 0.0, "wet": 0.0, "wobble": 0.0, "dry": 1.0, "gain": 0.0},
	"muffled": {"cut": 900.0, "room": .2, "wet": .06, "wobble": 0.0, "dry": 1.0, "gain": 3.0},
	"underwater": {"cut": 520.0, "room": .75, "wet": .34, "wobble": .5, "dry": .85, "gain": 6.0},
	"hall": {"cut": 7000.0, "room": .92, "wet": .42, "wobble": 0.0, "dry": .8, "gain": 0.0},
}
const BUFFER := .06         # seconds. Smaller is quicker, but can crackle
const HOWL := 1.1           # seconds of unbroken, steady, loud sound

var on := false
var kind := "clean"
var volume := .5: set = _set_volume
var player := AudioStreamPlayer.new()
var out: AudioStreamGeneratorPlayback
var low := [AudioEffectLowPassFilter.new(),AudioEffectLowPassFilter.new()]
var wobble := AudioEffectChorus.new()
var reverb := AudioEffectReverb.new()
var limit := AudioEffectHardLimiter.new()
var bus := -1
var steady := 0.0
var last := 0.0
var rest := 0.0             # seconds of forced silence after a howl
var dropped := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bus = AudioServer.get_bus_index(BUS)
	if bus<0:
		AudioServer.add_bus()
		bus = AudioServer.bus_count-1
		AudioServer.set_bus_name(bus,BUS)
	while AudioServer.get_bus_effect_count(bus)>0:
		AudioServer.remove_bus_effect(bus,0)
	wobble.voice_count = 2
	for v in 2:
		wobble.set_voice_delay_ms(v,[9.0,14.0][v])
		wobble.set_voice_rate_hz(v,[.7,1.1][v])
		wobble.set_voice_depth_ms(v,[3.2,4.4][v])
		wobble.set_voice_level_db(v,-3)
	reverb.hipass = .05
	reverb.predelay_msec = 20
	reverb.predelay_feedback = .2
	limit.ceiling_db = -6       # never louder than this, whatever is shouted
	for e in [low[0],low[1],wobble,reverb,limit]:
		AudioServer.add_bus_effect(bus,e)
	var stream := AudioStreamGenerator.new()
	stream.buffer_length = BUFFER
	player.stream = stream
	player.bus = BUS
	add_child(player)
	use(kind)
	_set_volume(volume)

func use(name: String) -> void:
	kind = name if KINDS.has(name) else "clean"
	var k: Dictionary = KINDS[kind]
	for f in low:
		f.cutoff_hz = k.cut
		f.resonance = .35
	wobble.wet = k.wobble
	wobble.dry = 1.0-k.wobble*.5
	reverb.room_size = k.room
	reverb.wet = k.wet
	reverb.dry = k.dry
	reverb.damping = .7 if k.cut<2000 else .35
	limit.pre_gain_db = k.gain
	AudioServer.set_bus_effect_enabled(bus,0,k.cut<15000)
	AudioServer.set_bus_effect_enabled(bus,1,k.cut<15000)
	AudioServer.set_bus_effect_enabled(bus,2,k.wobble>0)
	AudioServer.set_bus_effect_enabled(bus,3,k.wet>0)

func _set_volume(v: float) -> void:
	volume = clampf(v,0,1)
	if bus>=0:
		AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(volume,.0001)))

func start(rate: float) -> void:
	if not on or player.playing:
		return
	player.stream.mix_rate = rate
	player.play()
	out = player.get_stream_playback()
	steady = 0
	rest = 0

func stop() -> void:
	player.stop()
	out = null

## Time from the microphone's sound arriving to it leaving the speaker, in milliseconds.
func delay() -> float:
	return (BUFFER+AudioServer.get_output_latency()+AudioServer.get_time_to_next_mix())*1000.0

## `frames` is what the microphone just heard, and `rms` how loud it was.
func feed(frames: PackedVector2Array, rms: float, dt: float) -> void:
	if out == null:
		return
	# Speakers feeding the microphone make one long, loud note. Speech rises, falls and stops.
	steady = steady+dt if rms>.12 and absf(rms-last)<maxf(rms,last)*.22 else maxf(0,steady-dt*3)
	last = rms
	rest = maxf(0,rest-dt)
	if steady>HOWL:
		steady = 0
		rest = 3
		feedback_stopped.emit()
	if rest>0:
		return
	# If playback has fallen behind, skip ahead: an old voice is worse than a small gap.
	var space := out.get_frames_available()
	if frames.size()>space:
		dropped += frames.size()-space
		frames = frames.slice(frames.size()-space)
	if not frames.is_empty():
		out.push_buffer(frames)

func _exit_tree() -> void:
	stop()
