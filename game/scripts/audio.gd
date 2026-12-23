extends Node
## Chiptune music and sound effects, generated in code.
## Pip's theme loops in the background. Later, erosion can remove its notes.

var RATE := 16000  # (the old blips; everything after the paper sounds is made at 44.1 kHz)
var streams := {}
var music: AudioStreamPlayer
var pool: Array = []
var _buf := PackedFloat32Array()
# Settings (0..1) and the "uncanny" sound tweaks.
var music_vol := 0.8
var archive_gain := 1.0
var duck := 1.0  # flashes.gd: the music drains away when you stop touching the game
var sfx_vol := 0.8
var blip_pitch := 1.0
# Music distortion (0 = clean .. 3 = wrong): slower, muffled, crunchy, wobbling. See set_music_distort().
var music_base_pitch := 1.0  # (uncanny "slow" runs: 0.98)
var dark := 0.0  # how far into the dark the music is (0 = high and fast, 1 = the title song slowed to almost nothing)
const SLOWED_AT := 0.68  # from here, the songs are gone: only the slowed title song
var _pitch_now := 1.08
var pitch_mul := 1.0
var warp := 0.0  # Pip's beats: the song bends more after each one. Never back.
var _wwob := 0.0
var _fx_verb: AudioEffectReverb
var _echo: AudioEffectDelay  # a momentary dip (hiccup.gd)
var music_distort := 0
var _wob := 0.0
var _lowpass: AudioEffectLowPassFilter
var _crunch: AudioEffectDistortion
# Pip's voice gets heavier during the quit speech (0..3). Whispers play in one ear at a time.
var voice_heavy := 0.0  # 0..3, eases in smoothly
var _voice_lp: AudioEffectLowPassFilter
var whisper_players: Array = []
var whispers: Array = []
var whisper_pans: Array = []  # one panner per whisper player, so each whisper can drift across
# Music tracks (see music_gen.gd). Built on a thread, then switched with a short fade.
const MusicGen := preload("res://scripts/music_gen.gd")
var tracks := {}  # name -> AudioStream
const ACTION_MUSIC := {
	"since_2_am": preload("res://audio/action/since_2_am.ogg"),  # TAD, CC0: the shop at night
	"covert_action": preload("res://audio/action/covert_action.ogg")  # congusbongus, CC0: rounds 8 and 9
}
const TRACK_TRIM := {"since_2_am": -0.5, "covert_action": -3.0}  # both about -21 dB, like the two they replaced
var playing_trim := 0.0
var track := "theme"
var want := "theme"
var _gen: RefCounted
var _thread: Thread
var _fade := 1.0  # 0..1, multiplies the music volume while switching
var _switch: Tween
# Morph (0..1): every weird thing that happens bends the music a little more, for good (see main.weird()).
# Lower, slower, wobblier, more muffled, more echo. Stacks on top of the horror distortion.
var morph := 0.0
var _reverb: AudioEffectReverb
var _positions := {}  # where each track was, so it resumes instead of restarting

const MELODY := [
	["C5", 2], ["E5", 2], ["G5", 2], ["E5", 2],
	["F5", 2], ["A5", 2], ["G5", 4],
	["E5", 2], ["C5", 2], ["D5", 2], ["E5", 2],
	["D5", 4], ["G4", 4],
	["C5", 2], ["E5", 2], ["G5", 2], ["C6", 2],
	["B5", 2], ["A5", 2], ["G5", 4],
	["F5", 2], ["E5", 2], ["D5", 2], ["B4", 2],
	["C5", 6], ["R", 2],
]
const CHORDS := ["C", "F", "C", "G", "C", "G", "G", "C"]
const BASS := {"C": ["C3", "G3"], "F": ["F2", "C3"], "G": ["G2", "D3"]}


func _ready() -> void:
	_build()
	music = AudioStreamPlayer.new()
	music.stream = streams["theme"]
	_build_music_bus()
	_build_voice_buses()
	music.bus = "Music"
	apply_volume()
	add_child(music)
	music.play()
	_gen = MusicGen.new()
	_thread = Thread.new()
	_thread.start(_make_tracks)
	for k in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)


func _make_tracks() -> void:
	var out := {}
	for t in ["theme", "jazz", "shop", "intense", "slowed"]:
		var b: PackedByteArray = _gen.render(t)
		if b.is_empty():
			return
		out[t] = b
	call_deferred("_tracks_ready", out)


func _tracks_ready(out: Dictionary) -> void:
	for name_id in ACTION_MUSIC:
		var song := ACTION_MUSIC[name_id].duplicate() as AudioStreamOggVorbis
		song.loop = true
		tracks[name_id] = song
	for t in out:
		var s := AudioStreamWAV.new()
		s.format = AudioStreamWAV.FORMAT_16_BITS
		s.mix_rate = MusicGen.RATE
		s.stereo = false
		s.data = out[t]
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = out[t].size() / 2
		tracks[t] = s
	# Swap the simple placeholder theme for the real one.
	track = ""
	set_track(want)
	_cats_ready()


var _losses:=0
var _mix_worker:Thread
var _mix_gen:RefCounted
var _mix_key:=""

func set_absences(n:int,mask:=-1):
	# With a mask (the collapse preview): one instrument for each friend, and the ones who are gone stop playing. Nothing else changes.
	if mask>=0:
		_mask=mask
		if not _band:
			_band=true
			_losses=0
			set_track(want)
		return
	if n==_losses and not _band:return
	_band=false
	_losses=clampi(n,0,5)
	set_track(want)

var _band:=false
var _mask:=0
const FRIEND_TRACKS:=["jazz","shop","intense"]

## Six recordings that run together: Bo, Tilly, Mags, Biscuit, Nib, Pip (tools/friend_music.py).
func _friends_track(t:String)->String:
	var key:=t+"~"
	if not tracks.has(key):
		var all:=AudioStreamSynchronized.new()
		all.stream_count=6
		for i in 6:
			var w:AudioStreamWAV=load("res://audio/friends/%s_%d.wav"%[t,i])
			w.loop_mode=AudioStreamWAV.LOOP_FORWARD
			w.loop_end=int(roundf(w.get_length()*w.mix_rate))
			all.set_sync_stream(i,w)
			all.set_sync_stream_volume(i,-60. if _mask>>i&1 else 0.)
		tracks[key]=all
	return key

func _band_levels(dt:float):
	if not (_band and music.stream is AudioStreamSynchronized):return
	for i in 5:                                       # Pip always plays
		var now:float=music.stream.get_sync_stream_volume(i)
		var to:=-60. if _mask>>i&1 else 0.
		if now!=to:music.stream.set_sync_stream_volume(i,move_toward(now,to,dt*(11. if to<now else 24.)))

## A soft cat sings half of the melody in the table and shop tunes. Same tune, same length, so they swap without losing the place.
## Late rounds never have one. How much of it is left (3 half .. 1 a few notes, 0 gone for good) is up to the story: friends.cat_left().
## Once a friend's instrument is missing (set_absences) there is none either.
## Nothing in here brings it back: not the shop, not a lighter mood, not another tune.
const CAT_TUNES:={"jazz":"cat_jazz","shop":"cat_shop"}
## The cat's own songs (tools/cat_songs.py): it sings the whole tune. They take turns with the original from round to round, only while
## the cat is as it was at the start. They are the first thing to go when it sings less.
const CAT_SONGS:={"jazz":["","paws","fence","wait"],"shop":["","sill","nap"]}
var song_turn:=0                                   # main.gd counts it up every round
var song_try:=""                                   # F9 only: one song, whatever is asked for
var cat_left:=0
var cat_try:=-1                                    # F9 only: listen to one amount, saved nowhere

func set_cat(left:int):
	cat_left=left
	set_track(want)

func cat_here()->int:
	return 0 if _band or _losses>0 or music_distort>0 else cat_try if cat_try>=0 else cat_left

func cat_tune(t:String)->String:
	return CAT_TUNES[t]+["","_1","_2",""][cat_here()]

func _base(t:String)->String:
	t=t.get_slice("@",0).trim_suffix("~")
	return t.trim_prefix("cat_").get_slice("_",0) if t.begins_with("cat_") else t

## The song whose turn it is, or "" for the original tune.
func cat_song(t:String)->String:
	if t not in CAT_SONGS or cat_here()<3:return ""
	var n:String=song_try if song_try!="" else CAT_SONGS[t][posmod(song_turn,CAT_SONGS[t].size())]
	if n=="":return ""
	var key:="meow_"+n
	if not tracks.has(key):
		var song:=load("res://audio/meow/%s.ogg"%n) as AudioStreamOggVorbis
		if song==null:return ""
		song.loop=true
		tracks[key]=song
	return key

func _arrangement(t:String)->String:
	if cat_song(t)!="":return cat_song(t)
	if cat_here()>0 and t in CAT_TUNES and tracks.has(t):
		var made:=cat_tune(t)
		if tracks.has(made):return made
		_make(made)
		return t                                      # the ordinary tune goes on until the cats are ready
	if _band and t in FRIEND_TRACKS and tracks.has(t):return _friends_track(t)
	if _losses==0 or t not in ["jazz","shop","intense"] or not tracks.has(t):return t
	var key:="%s@%d"%[t,_losses]
	if tracks.has(key):return key
	_make(key)
	return t

func _make(key:String):
	if _mix_worker:return
	_mix_key=key
	_mix_gen=MusicGen.new()
	_mix_worker=Thread.new()
	if _mix_worker.start(_mix_gen.render.bind(key.get_slice("@",0),int(key.get_slice("@",1)) if "@" in key else 0))!=OK:_mix_worker=null

func _finish_mix():
	var bytes:PackedByteArray=_mix_worker.wait_to_finish()
	_mix_worker=null
	_mix_gen=null
	if bytes.is_empty():return
	var stream:AudioStreamWAV=tracks[_base(_mix_key)].duplicate()
	stream.data=bytes
	stream.loop_end=bytes.size()/2
	tracks[_mix_key]=stream
	set_track(want)
	_cats_ready()

## Both cat tunes are made early, one after the other, so the shop doesn't have to wait for its own.
func _cats_ready():
	if cat_here()==0 or not tracks.has("jazz"):return
	for t in CAT_TUNES:
		if not tracks.has(cat_tune(t)):
			_make(cat_tune(t))
			return

func _exit_tree() -> void:
	if _mix_worker:
		_mix_gen.abort=true
		_mix_worker.wait_to_finish()
	if _thread and _thread.is_started():
		_gen.abort = true
		_thread.wait_to_finish()


## Switch tracks with a fade and resume each song at its last position.
func set_track(t: String) -> void:
	want = t
	if dark >= SLOWED_AT and tracks.has("slowed"):
		t = "slowed"  # whatever was asked for, it's this now
	t=_arrangement(t)
	if t == track or not tracks.has(t):
		return
	var old := track
	track = t
	if _switch and _switch.is_valid():
		_switch.kill()  # a switch still fading: drop it, or its callback would put the old track back
		if music.stream != tracks.get(old):
			old = ""  # its stream never changed: nothing to remember
	var tw := create_tween()
	_switch = tw
	tw.tween_method(func(x): _fade = x; apply_volume(), _fade, 0.0, 0.35 if old != "" else 0.01)
	tw.tween_callback(func():
		if old != "" and music.playing:
			_positions[_base(old)] = music.get_playback_position()
		var paused := music.stream_paused
		music.stream = tracks[t]
		playing_trim = TRACK_TRIM.get(t,0.0)
		if "@" in t:playing_trim-=1.5*float(t.get_slice("@",1))
		if t == "slowed" or old == "slowed":
			_pitch_now = _stage_pitch()  # a different piece: no glide between them
		music.play(_positions.get(_base(t), 0.0) if t != "theme" else 0.0)
		music.stream_paused = paused)
	tw.tween_method(func(x): _fade = x; apply_volume(), 0.0, 1.0, 0.5)


## Pip's farewell: the title song on a piano (tools/farewell_piano.py), once, from start to end. A player of its own, straight to the
## speakers, because by then the music bus is dark and far away. Follows the music volume.
const FAREWELL := "res://audio/farewell/piano.mp3"
const FAREWELL_DB := -5.0
var farewell: AudioStreamPlayer
var _farewell_fade: Tween
var _farewell_gain := 1.0

func farewell_start() -> void:
	if farewell == null:
		farewell = AudioStreamPlayer.new()
		farewell.stream = load(FAREWELL)
		add_child(farewell)
	if _farewell_fade: _farewell_fade.kill()
	_farewell_gain = 1.0
	farewell.play()
	apply_volume()

func _farewell_level() -> void:
	if farewell: farewell.volume_db = FAREWELL_DB + linear_to_db(maxf(music_vol * _farewell_gain, 0.0001))

func farewell_playing() -> bool:
	return farewell != null and farewell.playing

func farewell_stop(fade := 0.0) -> void:
	if not farewell_playing(): return
	if _farewell_fade: _farewell_fade.kill()
	if fade <= 0.0:
		farewell.stop()
		return
	_farewell_fade = create_tween()
	_farewell_fade.tween_method(func(x): _farewell_gain = x; _farewell_level(), _farewell_gain, 0.0, fade)
	_farewell_fade.tween_callback(farewell.stop)


var change_gain:=1.

func mix_change(gain:float):
	change_gain=gain
	_music_level()

func _music_level():
	music.volume_db = -10.0 + playing_trim + linear_to_db(maxf(music_vol * _fade * duck * archive_gain * change_gain, 0.001))

func apply_volume() -> void:
	_music_level()
	music.stream_paused = music_vol <= 0.001 or farewell_playing()  # nothing under the piano
	_farewell_level()


## The CC0 Game Jam Audio Kit (audio/kit/), layered onto the game's own cute sounds. They're the
## happiest sounds in the game, so they follow the music down: the darker it is, the slower and
## lower the victory jingle plays.
const KIT_ON := {"win": ["victory", -7.0], "round": ["player_win", -9.0], "lose": ["player_loss", -6.0],
	"buy": ["unlock", -8.0], "coin": ["pickup_02", -10.0], "jackpot": ["achievement", -8.0]}
var _kit := {}


func kit(name: String, vol_db := -6.0, follow := true) -> void:
	if sfx_vol <= 0.001:
		return
	if not _kit.has(name):
		var p := "res://audio/kit/%s.wav" % name
		_kit[name] = load(p) if ResourceLoader.exists(p) else (AudioStreamWAV.load_from_file(p) if FileAccess.file_exists(p) else null)
	if _kit[name] == null:
		return
	var q := AudioStreamPlayer.new()
	q.stream = _kit[name]
	q.bus = "Fx"
	q.volume_db = vol_db + linear_to_db(sfx_vol)
	q.pitch_scale = maxf(0.3, _pitch_now * music_base_pitch) if follow else 1.0
	add_child(q)
	q.play()
	q.finished.connect(q.queue_free)


## A sound at a set pitch (a rising count).
func play_pitched(sound: String, vol_db: float, pitch: float) -> void:
	if not streams.has(sound) or sfx_vol <= 0.001:
		return
	var p: AudioStreamPlayer = pool[0]
	for q in pool:
		if not q.playing:
			p = q
			break
	p.stream = streams[sound]
	p.volume_db = vol_db + linear_to_db(sfx_vol)
	p.pitch_scale = pitch
	p.bus = "Fx"
	p.play()


var next_rattle_ms := 0

func pip_rattle(final_form: bool) -> bool:
	if sfx_vol <= 0.001 or Time.get_ticks_msec() < next_rattle_ms:
		return false
	var cue := "pip_unwind" if final_form else "pip_rattle"
	if not streams.has(cue):
		var path := "res://audio/%s.wav" % cue
		var clip: AudioStream = load(path) if ResourceLoader.exists(path) else AudioStreamWAV.load_from_file(path)
		if clip == null:
			return false
		streams[cue] = clip
	play(cue, -9.0 if final_form else -7.0)
	next_rattle_ms = Time.get_ticks_msec() + 45000
	return true


func play(sound: String, vol_db := 0.0) -> void:
	if KIT_ON.has(sound):
		kit(KIT_ON[sound][0], KIT_ON[sound][1] + vol_db)
	if not streams.has(sound):
		return
	if sfx_vol <= 0.001:
		return
	var p: AudioStreamPlayer = pool[0]
	for q in pool:
		if not q.playing:
			p = q
			break
	p.stream = streams[sound]
	p.volume_db = vol_db + linear_to_db(sfx_vol)
	p.pitch_scale = blip_pitch if sound == "blip" else 1.0
	if sound.begins_with("die_hit"):
		p.pitch_scale = randf_range(0.9, 1.12)  # every die, every landing: a little different
	if sound == "flesh" or sound == "squish":
		p.pitch_scale = randf_range(0.82, 1.18)  # no two tears sound the same
	p.bus = "Fx"
	if sound == "blip" and voice_heavy > 0.05:
		# Heavier: deeper and more muffled (no crunch, it sounded like rubbing).
		p.pitch_scale = blip_pitch * lerpf(1.0, 0.58, voice_heavy / 3.0)
		p.volume_db += voice_heavy * 0.8
		p.bus = "Voice"
	p.play()


static func _hz(n: String) -> float:
	var semis := {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
	var octave := int(n.substr(n.length() - 1))
	var m: int = 12 * (octave + 1) + semis[n.substr(0, 1)]
	if n.length() == 3 and n.substr(1, 1) == "#":
		m += 1
	return 440.0 * pow(2.0, (m - 69) / 12.0)


func _new_buf(seconds: float) -> void:
	_buf = PackedFloat32Array()
	_buf.resize(int(seconds * RATE))


func _tone(start: float, dur: float, f0: float, f1: float, vol: float, wave: String, duty := 0.5, decay := 0.0) -> void:
	var a := int(start * RATE)
	var n := int(dur * RATE)
	var rel := 0.02 * RATE
	var ph := 0.0
	for k in n:
		var t := float(k) / n
		ph += lerpf(f0, f1, t) / RATE
		var p := fposmod(ph, 1.0)
		var s := 0.0
		if wave == "sq":
			s = 1.0 if p < duty else -1.0
		elif wave == "tri":
			s = 4.0 * absf(p - 0.5) - 1.0
		else:
			s = randf_range(-1.0, 1.0)
		var env := 1.0 - decay * t
		if k > n - rel:
			env *= (n - k) / rel
		if k < 40:
			env *= k / 40.0
		var i := a + k
		if i < _buf.size():
			_buf[i] += s * vol * env


## A ringing partial: a sine that dies away exponentially (tau: seconds to fall to 1/e).
func _modal(start: float, f: float, amp: float, tau: float) -> void:
	var a := int(start * RATE)
	var n := int(tau * 6.0 * RATE)
	var w := TAU * f / RATE
	for k in n:
		var i := a + k
		if i >= _buf.size():
			break
		var env := exp(-float(k) / (tau * RATE)) * minf(1.0, k / 12.0)
		_buf[i] += sin(w * k) * amp * env


## A bright click: high-passed noise, a few milliseconds long.
func _click(start: float, dur: float, amp: float) -> void:
	var a := int(start * RATE)
	var n := int(dur * RATE)
	var prev := 0.0
	for k in n:
		var i := a + k
		if i >= _buf.size():
			break
		var x := randf_range(-1.0, 1.0)
		_buf[i] += (x - prev) * 0.5 * amp * exp(-float(k) / (n * 0.35))
		prev = x


## Bring the buffer up (or down) so its loudest moment is at peak.
func _normalize(peak: float) -> void:
	var mx := 0.0
	for x in _buf:
		mx = maxf(mx, absf(x))
	if mx > 0.0001:
		var g := peak / mx
		for i in _buf.size():
			_buf[i] *= g


func _wav(loop := false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(_buf.size() * 2)
	for i in _buf.size():
		bytes.encode_s16(i * 2, int(clampf(_buf[i], -1.0, 1.0) * 32767.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = _buf.size()
	return s


var scratch_count := 0


func scratch(cloth: bool, quick := false) -> void:
	var id := ("gauze" if cloth else "brush") + str(scratch_count % 3)
	scratch_count += 1
	var speed := 1.22 if quick else 1.0
	play_pitched(id, -6.0 if cloth else -4.5, speed + 0.035 * sin(scratch_count * 4.2))


func _build_scratches() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9861
	for cloth in [false, true]:
		for variant in 3:
			_new_buf((0.26 if cloth else 0.19) + variant * 0.009)
			var low := 0.0
			var high := 0.0
			var grain := 0.0
			var drag := 0.0
			for i in _buf.size():
				var u := float(i) / _buf.size()
				var velocity := sin(PI * u)
				var noise := rng.randf_range(-1.0, 1.0)
				low += (noise - low) * (0.045 if cloth else 0.12)
				high += (noise - high) * (0.24 if cloth else 0.54)
				if i % 92 == 0:
					drag = rng.randf_range(0.2, 1.0)
				grain += 0.035 * (drag - grain)
				var ridges := 0.77 + 0.23 * sin(38.0 * u + 74.0 * u * u)
				var env := pow(velocity, 1.3) * grain * ridges
				_buf[i] = (high - low + low * 0.38) * env
			_normalize(0.52)
			streams[("gauze" if cloth else "brush") + str(variant)] = _wav()


func _build() -> void:
	var e := 0.25
	_new_buf(64 * e)
	var t := 0.0
	for note in MELODY:
		var dur_s: float = note[1] * e
		if note[0] != "R":
			var f := _hz(note[0])
			_tone(t, dur_s * 0.92, f, f, 0.09, "sq", 0.25, 0.5)
		t += dur_s
	for bar in CHORDS.size():
		var pair: Array = BASS[CHORDS[bar]]
		var b0 := bar * 8 * e
		_tone(b0, 4 * e * 0.9, _hz(pair[0]), _hz(pair[0]), 0.16, "tri")
		_tone(b0 + 4 * e, 4 * e * 0.9, _hz(pair[1]), _hz(pair[1]), 0.16, "tri")
	for beat in 32:
		_tone(beat * 2 * e, 0.02, 1.0, 1.0, 0.025, "noise", 0.5, 1.0)
	streams["theme"] = _wav(true)

	_new_buf(0.06)
	_tone(0.0, 0.04, 1.0, 1.0, 0.35, "noise", 0.5, 1.0)
	_tone(0.0, 0.015, 1400.0, 1100.0, 0.15, "sq")
	streams["clack"] = _wav()

	_new_buf(0.04)
	_tone(0.0, 0.03, 700.0, 700.0, 0.12, "sq", 0.5)
	streams["blip"] = _wav()

	_new_buf(0.06)
	_tone(0.0, 0.05, 520.0, 620.0, 0.25, "tri")
	streams["hold"] = _wav()

	# Keyboard: a short plastic tick plus a soft low thump, like a real key going down.
	_new_buf(0.05)
	_tone(0.0, 0.006, 1.0, 1.0, 0.5, "noise", 0.5, 1.0)
	_tone(0.0, 0.03, 180.0, 120.0, 0.18, "tri", 0.5, 1.0)
	streams["key"] = load("res://audio/keys/0.wav")
	# An old camera: the shutter snaps, then the film winds on.
	_new_buf(0.3)
	_tone(0.0, 0.012, 1.0, 1.0, 0.6, "noise", 0.5, 1.0)
	_tone(0.05, 0.02, 1.0, 1.0, 0.45, "noise", 0.5, 1.0)
	_tone(0.12, 0.16, 1.0, 1.0, 0.12, "noise", 0.5, 0.3)
	streams["shutter"] = _wav()
	# Our own "new message" ping: two soft quick notes, up then down. (Not any real app's sound.)
	_new_buf(0.32)
	_tone(0.0, 0.11, 1568.0, 1568.0, 0.16, "tri", 0.5, 0.7)
	_tone(0.09, 0.2, 1175.0, 1175.0, 0.18, "tri", 0.5, 0.9)
	streams["notify"] = _wav()
	_new_buf(0.08)
	_tone(0.0, 0.01, 1.0, 1.0, 0.55, "noise", 0.5, 1.0)
	_tone(0.0, 0.05, 140.0, 90.0, 0.28, "tri", 0.5, 1.0)
	streams["key_big"] = load("res://audio/keys/big0.wav")

	_new_buf(0.2)
	_tone(0.0, 0.15, 400.0, 900.0, 0.2, "sq", 0.5, 0.6)
	streams["pop"] = _wav()

	_new_buf(0.22)
	_tone(0.0, 0.06, 988.0, 988.0, 0.18, "sq")
	_tone(0.06, 0.14, 1319.0, 1319.0, 0.18, "sq", 0.5, 0.6)
	streams["coin"] = _wav()

	_new_buf(0.32)
	var arp := ["C5", "E5", "G5", "C6"]
	for k in 4:
		_tone(k * 0.07, 0.08, _hz(arp[k]), _hz(arp[k]), 0.16, "sq", 0.25)
	streams["win"] = _wav()

	_new_buf(0.5)
	_tone(0.0, 0.45, 500.0, 180.0, 0.18, "sq", 0.5, 0.7)
	streams["lose"] = _wav()

	# Buying something: coin, then a happy rising chime.
	_new_buf(0.42)
	_tone(0.0, 0.05, 988.0, 988.0, 0.16, "sq")
	_tone(0.05, 0.08, 1319.0, 1319.0, 0.16, "sq")
	var up := ["E5", "G5", "B5", "E6"]
	for k in 4:
		_tone(0.14 + k * 0.05, 0.1, _hz(up[k]), _hz(up[k]), 0.12, "sq", 0.25, 0.5)
	streams["buy"] = _wav()

	# A sticker slapping onto a die, then a sparkle.
	_new_buf(0.4)
	_tone(0.0, 0.05, 1.0, 1.0, 0.4, "noise", 0.5, 1.0)
	_tone(0.0, 0.06, 260.0, 120.0, 0.25, "tri")
	_tone(0.1, 0.07, 1568.0, 1568.0, 0.1, "sq", 0.125, 0.6)
	_tone(0.17, 0.07, 2093.0, 2093.0, 0.1, "sq", 0.125, 0.6)
	_tone(0.24, 0.12, 2637.0, 2637.0, 0.08, "sq", 0.125, 0.8)
	streams["stick"] = _wav()

	# A charm landing in your pocket.
	_new_buf(0.25)
	_tone(0.0, 0.2, 1760.0, 2637.0, 0.1, "tri", 0.5, 0.7)
	streams["sparkle"] = _wav()

	# Dice rattling in a cup when you roll.
	_new_buf(0.32)
	for k in 7:
		var st := k * 0.04 + randf() * 0.015
		_tone(st, 0.025, 1.0, 1.0, 0.22 - k * 0.02, "noise", 0.5, 1.0)
		_tone(st, 0.012, 1800.0 - k * 90.0, 1300.0, 0.07, "tri")
	streams["rattle"] = _wav()

	# A big combo: a bright little fanfare.
	_new_buf(0.5)
	var fan4 := [523.25, 659.25, 783.99, 1046.5]
	for k in 4:
		_tone(k * 0.06, 0.16, fan4[k], fan4[k], 0.1, "sq", 0.25, 0.6)
		_tone(k * 0.06, 0.16, fan4[k] * 2.0, fan4[k] * 2.0, 0.04, "tri", 0.5, 0.8)
	_tone(0.24, 0.24, 1046.5, 1046.5, 0.08, "sq", 0.125, 0.9)
	streams["combo"] = _wav()

	# Five of a kind / huge hand: longer, with a drum hit.
	_new_buf(1.0)
	_tone(0.0, 0.12, 120.0, 45.0, 0.4, "tri", 0.5, 1.0)
	var fan := [523.25, 659.25, 783.99, 1046.5, 1318.5, 1568.0]
	for k in 6:
		_tone(k * 0.07, 0.2, fan[k], fan[k], 0.09, "sq", 0.25, 0.5)
	_tone(0.45, 0.5, 2093.0, 2093.0, 0.06, "sq", 0.125, 0.95)
	_tone(0.45, 0.5, 1568.0, 1568.0, 0.06, "tri", 0.5, 0.95)
	_tone(0.42, 0.3, 1.0, 1.0, 0.08, "noise", 0.5, 1.0)
	streams["jackpot"] = _wav()

	# A friend power: a whoosh up, then a chime.
	_new_buf(0.6)
	_tone(0.0, 0.25, 220.0, 1320.0, 0.12, "tri", 0.5, 0.2)
	_tone(0.0, 0.25, 1.0, 1.0, 0.05, "noise", 0.5, 0.9)
	_tone(0.24, 0.3, 1318.5, 1318.5, 0.08, "sq", 0.125, 0.9)
	_tone(0.3, 0.3, 1975.5, 1975.5, 0.06, "sq", 0.125, 0.9)
	streams["power"] = _wav()

	# Selling: coins pouring out, ka-ching.
	_new_buf(0.5)
	for k in 4:
		_tone(k * 0.05, 0.05, 2600.0 - k * 200.0, 2400.0 - k * 200.0, 0.07, "sq", 0.25, 0.5)
	_tone(0.24, 0.06, 1975.5, 1975.5, 0.1, "sq", 0.5, 0.3)
	_tone(0.3, 0.18, 2637.0, 2637.0, 0.09, "sq", 0.5, 0.8)
	streams["sell"] = _wav()

	# Eating a treat: crunch + happy blip.
	_new_buf(0.35)
	_tone(0.0, 0.05, 1.0, 1.0, 0.18, "noise", 0.5, 1.0)
	_tone(0.08, 0.05, 1.0, 1.0, 0.14, "noise", 0.5, 1.0)
	_tone(0.18, 0.14, 660.0, 990.0, 0.12, "tri", 0.5, 0.5)
	streams["treat"] = _wav()

	# A new round starting.
	_new_buf(0.55)
	_tone(0.0, 0.1, 392.0, 392.0, 0.09, "sq", 0.25, 0.4)
	_tone(0.11, 0.1, 523.25, 523.25, 0.09, "sq", 0.25, 0.4)
	_tone(0.22, 0.28, 659.25, 659.25, 0.09, "sq", 0.25, 0.8)
	_tone(0.22, 0.28, 329.63, 329.63, 0.12, "tri", 0.5, 0.8)
	streams["round"] = _wav()

	# Points counting up.
	_new_buf(0.03)
	_tone(0.0, 0.02, 1800.0, 1800.0, 0.06, "sq", 0.5, 1.0)
	streams["tick"] = _wav()

	# flashes.gd: the cue. A little music box, three notes going down, slightly out of tune.
	_new_buf(1.4)
	for k in 3:
		var f: float = [1046.5, 880.0, 739.99][k] * (1.0 - k * 0.012)
		_tone(k * 0.32, 0.7, f, f, 0.1, "tri", 0.5, 1.0)
		_tone(k * 0.32, 0.5, f * 2.01, f * 2.01, 0.025, "tri", 0.5, 1.0)
	streams["chime"] = _wav()

	# THE SAFE MOTIF (Part 2j): four warm notes going up, soft and slow, a held chord underneath.
	# It only ever plays when it is safe: calm runs, relax windows, the shop. Players learn it.
	# (Once, very late, it plays and it isn't safe. See flashes.gd, motif_break.)
	_new_buf(2.4)
	var safe_notes := [523.25, 659.25, 783.99, 1046.5]
	for k in 4:
		_tone(k * 0.28, 1.3, safe_notes[k], safe_notes[k], 0.09, "tri", 0.5, 1.0)
	for f in [261.63, 329.63, 392.0]:
		_tone(0.0, 2.3, f, f, 0.035, "tri", 0.5, 0.6)
	streams["safe"] = _wav()

	# Too close (THE ARC stage 8): a tiny wet click, like lips parting right at the microphone.
	_new_buf(0.09)
	_tone(0.0, 0.03, 1800.0, 900.0, 0.12, "noise", 0.0, 1.0)
	_tone(0.035, 0.04, 700.0, 300.0, 0.08, "noise", 0.0, 1.0)
	streams["mouth"] = _wav()

	# Paper tearing (the credits): a run of uneven crackles that gets faster.
	_new_buf(0.8)
	var tt := 0.0
	var kk := 0
	while tt < 0.74:
		_tone(tt, randf_range(0.008, 0.02), 2400.0, 1200.0, randf_range(0.05, 0.14), "noise", 0.0, 1.0)
		tt += maxf(0.006, 0.03 - kk * 0.0006)
		kk += 1
	streams["rip"] = _wav()

	RATE = 44100  # from here on: full quality
	_build_scratches()

	# Dice hitting the table. Built like the real thing: a resin cube striking wood is a short
	# thump (the table), a few inharmonic ringing partials that die away fast (the die), and a
	# bright click (the corner touching first). Six different ones; often a little bounce after.
	var drng := RandomNumberGenerator.new()
	drng.seed = 6061
	for v in 6:
		_new_buf(0.22)
		var bounce := v % 3 != 2
		for hit in (2 if bounce else 1):
			var t0 := 0.0 if hit == 0 else drng.randf_range(0.045, 0.075)
			var g := 1.0 if hit == 0 else drng.randf_range(0.3, 0.45)
			_modal(t0, drng.randf_range(140.0, 190.0), 0.35 * g, 0.028)  # the table
			var f0 := drng.randf_range(1650.0, 2450.0)
			var ratios := [1.0, 1.59, 2.31, 3.07, 4.18]
			for r in ratios.size():
				_modal(t0, f0 * ratios[r] * drng.randf_range(0.98, 1.02), [0.2, 0.15, 0.11, 0.07, 0.045][r] * g, [0.042, 0.033, 0.026, 0.019, 0.014][r])
			_click(t0, 0.004, 0.55 * g)
		streams["die_hit%d" % v] = _wav()

	# The UI's own touch: a tiny soft tick, like a fingernail on card.
	_new_buf(0.03)
	_click(0.0, 0.003, 0.22)
	_modal(0.0, 3300.0, 0.05, 0.006)
	streams["ui_hover"] = _wav()

	# Pip's tear, as paper. A tear is thousands of tiny fibre-snaps: dense, uneven crackle, in
	# bursts (it catches, then runs). paper_tick: one short run. paper_peel: the long one, as the
	# piece folds back. paper_snap: the last bit letting go.
	_new_buf(0.16)
	var pt := 0.0
	while pt < 0.13:
		_tone(pt, randf_range(0.002, 0.006), randf_range(2600.0, 4200.0), 1500.0, randf_range(0.04, 0.12) * (1.0 - pt * 5.0), "noise", 0.0, 1.0)
		pt += randf_range(0.002, 0.009)
	_normalize(0.55)
	streams["paper_tick"] = _wav()
	_new_buf(1.8)
	pt = 0.0
	while pt < 1.7:
		var run := fposmod(pt, 0.42) < 0.3  # it runs, catches, runs
		_tone(pt, randf_range(0.002, 0.007), randf_range(2000.0, 4600.0), 1300.0, randf_range(0.03, 0.11) * (1.0 if run else 0.35), "noise", 0.0, 1.0)
		pt += randf_range(0.0025, 0.008) * (1.0 if run else 2.5)
	_tone(0.0, 1.7, 1.0, 1.0, 0.025, "noise", 0.5, 0.0)  # the soft hiss under it
	_normalize(0.5)
	streams["paper_peel"] = _wav()
	_new_buf(0.2)
	for j in 14:
		_tone(j * 0.006, 0.006, 3800.0, 1600.0, 0.2 - j * 0.012, "noise", 0.0, 1.0)
	_tone(0.0, 0.05, 900.0, 300.0, 0.12, "noise", 0.5, 1.0)
	_normalize(0.8)
	streams["paper_snap"] = _wav()
	# An old door, opening: slow low clicks (a hinge), rising.
	_new_buf(1.1)
	for j in 30:
		_tone(j * 0.035, 0.012, 140.0 + j * 6.0, 120.0 + j * 6.0, 0.09, "sq", 0.15, 1.0)
	streams["creak"] = _wav()
	# ...and shutting.
	_new_buf(0.5)
	_tone(0.0, 0.06, 900.0, 300.0, 0.25, "noise", 0.0, 1.0)
	_tone(0.0, 0.4, 70.0, 45.0, 0.3, "tri", 0.5, 1.0)
	streams["slam"] = _wav()
	# A heartbeat, felt more than heard.
	_new_buf(0.25)
	_tone(0.0, 0.18, 62.0, 40.0, 0.35, "tri", 0.5, 1.0)
	streams["thump"] = _wav()
	# Pip screaming: a high, cracking, wobbling howl that tears apart, with a wet rasp under it.
	_new_buf(1.6)
	for j in 40:
		var f0 := 900.0 + sin(j * 0.9) * 140.0 + randf_range(-80, 80)
		_tone(j * 0.038, 0.05, f0, f0 * 0.93, 0.13 + (0.08 if j % 7 == 0 else 0.0), "sq", 0.2, 1.0)
		_tone(j * 0.038, 0.05, f0 * 1.51, f0 * 1.4, 0.05, "tri", 0.2, 1.0)
	_tone(0.0, 1.55, 3000.0, 1400.0, 0.1, "noise", 0.3, 1.0)
	_tone(1.1, 0.45, 500.0, 120.0, 0.12, "sq", 0.0, 1.0)  # it breaks
	streams["scream"] = _wav()
	# Skin tearing (Pip's face): a stretch (a low, straining creak), the tear (a dense run of
	# crackles, faster and faster), then a wet slap and a squelch as it comes free.
	_new_buf(0.95)
	for j in 14:
		_tone(j * 0.016, 0.02, 180.0 + j * 9.0, 160.0 + j * 9.0, 0.06 + j * 0.004, "sq", 0.12, 1.0)
	var ft := 0.22
	var fk := 0
	while ft < 0.6:
		_tone(ft, randf_range(0.004, 0.014), 1700.0, 500.0, randf_range(0.1, 0.24), "noise", 0.0, 1.0)
		if fk % 3 == 0:
			_tone(ft, 0.012, 320.0, 140.0, 0.12, "tri", 0.0, 1.0)  # the thick part
		ft += maxf(0.004, 0.022 - fk * 0.0005)
		fk += 1
	_tone(0.6, 0.05, 900.0, 200.0, 0.32, "noise", 0.0, 1.0)  # free: a wet slap
	_tone(0.6, 0.14, 120.0, 50.0, 0.3, "tri", 0.0, 1.0)
	for j in 5:  # ...and it drips
		_tone(0.68 + j * 0.045 + randf() * 0.02, 0.03, 600.0, 220.0, 0.1, "tri", 0.0, 1.0)
	streams["flesh"] = _wav()
	# Blood reaching something: a small, thick, wet squelch.
	_new_buf(0.32)
	_tone(0.0, 0.09, 260.0, 70.0, 0.34, "tri", 0.0, 1.0)
	_tone(0.0, 0.05, 1100.0, 300.0, 0.14, "noise", 0.0, 1.0)
	_tone(0.06, 0.12, 180.0, 60.0, 0.22, "tri", 0.0, 1.0)
	for j in 4:
		_tone(0.08 + j * 0.035 + randf() * 0.015, 0.02, 900.0 - j * 120.0, 300.0, 0.08, "noise", 0.0, 1.0)
	streams["squish"] = _wav()

	# A camera: the shutter (click-clack), then the little motor pushing the picture out.
	_new_buf(0.75)
	_tone(0.0, 0.012, 1.0, 1.0, 0.55, "noise", 0.5, 1.0)
	_tone(0.0, 0.03, 2400.0, 1800.0, 0.18, "sq", 0.3, 1.0)
	_tone(0.055, 0.02, 1.0, 1.0, 0.45, "noise", 0.5, 1.0)
	_tone(0.055, 0.04, 1300.0, 900.0, 0.15, "sq", 0.3, 1.0)
	_tone(0.18, 0.5, 210.0, 240.0, 0.07, "sq", 0.5, 0.2)
	_tone(0.18, 0.5, 1.0, 1.0, 0.04, "noise", 0.5, 0.2)
	streams["shutter"] = _wav()

	# follower.gd: one soft footstep, heard through a wall.
	_new_buf(0.22)
	_tone(0.0, 0.09, 1.0, 1.0, 0.3, "noise", 0.5, 1.0)
	_tone(0.0, 0.12, 95.0, 60.0, 0.35, "tri", 0.5, 1.0)
	_tone(0.07, 0.1, 1.0, 1.0, 0.12, "noise", 0.5, 1.0)
	streams["step"] = _wav()

	# Last hand: a low heartbeat.
	_new_buf(0.6)
	_tone(0.0, 0.1, 70.0, 45.0, 0.45, "tri", 0.5, 1.0)
	_tone(0.18, 0.12, 65.0, 40.0, 0.35, "tri", 0.5, 1.0)
	streams["heart"] = _wav()

	# A friend hopping.
	_new_buf(0.1)
	_tone(0.0, 0.08, 300.0, 700.0, 0.12, "sq", 0.25, 0.5)
	streams["hop"] = _wav()

	# High distortion: the text blip turns into a soft breath.
	_new_buf(0.09)
	_tone(0.0, 0.08, 1.0, 1.0, 0.07, "noise", 0.5, 0.3)
	_tone(0.0, 0.08, 180.0, 160.0, 0.04, "tri")
	streams["breath"] = _wav()

	# The one loud scare: a harsh crash and a low, wrong chord.
	_new_buf(1.2)
	_tone(0.0, 0.35, 1.0, 1.0, 0.6, "noise", 0.5, 0.6)
	for hz_ in [55.0, 58.3, 82.4, 87.3, 116.5]:
		_tone(0.0, 1.15, hz_, hz_ * 0.97, 0.16, "sq", 0.5, 0.4)
	streams["scare"] = _wav()

	# Pip glitching: broken little bursts of static and stuck square-wave chirps.
	_new_buf(0.65)
	for k in 11:
		var st := k * 0.058
		_tone(st, 0.03, 1.0, 1.0, 0.22, "noise", 0.5, 1.0)
		_tone(st + 0.02, 0.025, 300.0 + randf() * 2400.0, 200.0 + randf() * 900.0, 0.1, "sq", 0.2, 0.8)
	streams["glitch"] = _wav()
	# The smack: a heavy, dull thud with a crack on top.
	_new_buf(0.5)
	_tone(0.0, 0.05, 1.0, 1.0, 0.7, "noise", 0.5, 1.0)
	_tone(0.0, 0.38, 120.0, 38.0, 0.6, "tri", 0.5, 0.9)
	_tone(0.0, 0.12, 900.0, 140.0, 0.22, "sq", 0.5, 1.0)
	streams["smack"] = _wav()


## The music gets its own bus so it can be distorted without touching the sound effects.
func _build_music_bus() -> void:
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Music")
	var b := AudioServer.get_bus_index("Music")
	_lowpass = AudioEffectLowPassFilter.new()
	_lowpass.cutoff_hz = 20000.0
	_crunch = AudioEffectDistortion.new()
	_crunch.mode = AudioEffectDistortion.MODE_LOFI
	_crunch.drive = 0.0
	_reverb = AudioEffectReverb.new()
	_reverb.room_size = 0.7
	_reverb.damping = 0.6
	_reverb.dry = 1.0
	_reverb.wet = 0.0
	AudioServer.add_bus_effect(b, _crunch)
	AudioServer.add_bus_effect(b, _lowpass)
	AudioServer.add_bus_effect(b, _reverb)
	AudioServer.set_bus_effect_enabled(b, 0, false)
	AudioServer.set_bus_effect_enabled(b, 1, false)
	AudioServer.set_bus_effect_enabled(b, 2, false)
	# Master: a gentle compressor (it all sits together) and a limiter (it never clips).
	var mb := AudioServer.get_bus_index("Master")
	var comp := AudioEffectCompressor.new()
	comp.threshold = -14.0
	comp.ratio = 2.5
	comp.attack_us = 8000.0
	comp.release_ms = 140.0
	AudioServer.add_bus_effect(mb, comp)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -0.6
	AudioServer.add_bus_effect(mb, lim)
	# "Fx": the game's own sounds. Dry at first; a bigger, emptier room the darker it gets.
	var fx := _add_bus("Fx")
	_fx_verb = AudioEffectReverb.new()
	_fx_verb.room_size = 0.6
	_fx_verb.damping = 0.4
	_fx_verb.dry = 1.0
	_fx_verb.wet = 0.0
	_fx_verb.predelay_msec = 40.0
	AudioServer.add_bus_effect(fx, _fx_verb)
	_echo = AudioEffectDelay.new()  # and, at the bottom, an echo off far walls
	_echo.dry = 1.0
	_echo.tap1_delay_ms = 340.0
	_echo.tap1_level_db = -14.0
	_echo.tap2_delay_ms = 690.0
	_echo.tap2_level_db = -20.0
	_echo.feedback_active = true
	_echo.feedback_delay_ms = 340.0
	_echo.feedback_level_db = -18.0
	AudioServer.add_bus_effect(b, _echo)  # (on the music)
	AudioServer.set_bus_effect_enabled(b, 3, false)


## 0 = the normal song. Each level is slower, more muffled, more crunchy, and wobbles more.
## The music's whole life (main sets it each run from the story stage): at first a little high and
## fast, then slower and lower and darker every stage, until it's only the title song, slowed to almost nothing, sinking.
func set_dark(d: float) -> void:
	dark = clampf(d, 0.0, 1.0)
	set_track(want)
	_apply_bus()


## Where the pitch (and with it the tempo) should be right now.
func _stage_pitch() -> float:
	if track == "slowed":
		return lerpf(0.9, 0.62, clampf((dark - SLOWED_AT) / (1.0 - SLOWED_AT), 0.0, 1.0))
	return lerpf(1.08, 0.72, clampf(dark / SLOWED_AT, 0.0, 1.0))


func set_music_distort(level: int) -> void:
	music_distort = clampi(level, 0, 3)
	set_track(want)                                # no cat in a tune that has gone wrong
	_apply_bus()


## Morph the song (0..1). Called by main.weird() each time something wrong happens.
func set_morph(x: float) -> void:
	morph = clampf(x, 0.0, 1.0)
	_apply_bus()


func _apply_bus() -> void:
	var b := AudioServer.get_bus_index("Music")
	var on := music_distort > 0 or morph > 0.01 or dark > 0.12
	AudioServer.set_bus_effect_enabled(b, 0, music_distort >= 2)
	AudioServer.set_bus_effect_enabled(b, 1, on)
	AudioServer.set_bus_effect_enabled(b, 2, morph > 0.02)
	_lowpass.cutoff_hz = minf(minf([20000.0, 5000.0, 2200.0, 900.0][music_distort], lerpf(20000.0, 2400.0, pow(morph, 0.7))),
		20000.0 * pow(1300.0 / 20000.0, pow(dark, 0.75)))  # darker: the highs go first (half way: ~3.5 kHz)
	_crunch.drive = [0.0, 0.0, 0.35, 0.7][music_distort]
	_reverb.wet = maxf(0.38 * morph, 0.6 * dark)  # and it gets further away, into a huge empty room
	_reverb.room_size = 0.5 + 0.45 * maxf(morph, dark)
	if _fx_verb:
		_fx_verb.wet = 0.45 * pow(dark, 1.3)
		_fx_verb.room_size = lerpf(0.5, 0.95, dark)
		AudioServer.set_bus_effect_enabled(b, 3, dark > 0.55)
	if dark > 0.12:
		AudioServer.set_bus_effect_enabled(b, 2, true)


func _process(delta: float) -> void:
	if _mix_worker and not _mix_worker.is_alive():_finish_mix()
	# The pitch glides (over half a minute or so) to where this stage wants it.
	_band_levels(delta)
	_pitch_now = lerpf(_pitch_now, _stage_pitch(), 1.0 - exp(-0.08 * delta))
	if not (music_distort > 0 or morph > 0.01):
		music.pitch_scale = maxf(0.1, music_base_pitch * _pitch_now * pitch_mul)
	else:
		_wob += delta
		var base: float = [1.0, 0.96, 0.9, 0.82][music_distort] * (1.0 - 0.09 * morph)
		var depth: float = [0.0, 0.008, 0.02, 0.045][music_distort] + 0.014 * morph
		# Two wobbles that don't line up: it never quite settles.
		var wob := sin(_wob * (2.0 + music_distort)) * 0.7 + sin(_wob * 0.37 + 1.3) * 0.3
		music.pitch_scale = maxf(0.1, (music_base_pitch * _pitch_now * base + wob * depth) * pitch_mul)
	if warp > 0.0:
		# Warped like a stretched tape: it sags flat, it seasicks up and down, and the more it's
		# been warped the slower and deeper the swing.
		_wwob += delta
		var swing := sin(_wwob * lerpf(1.6, 0.5, warp)) * 0.6 + sin(_wwob * 0.23 + 2.0) * 0.4
		music.pitch_scale = maxf(0.1, music.pitch_scale * (1.0 - warp * 0.1 + swing * warp * 0.09))


func _add_bus(bus_name: String) -> int:
	var i := AudioServer.get_bus_index(bus_name)
	if i == -1:
		AudioServer.add_bus()
		i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, bus_name)
	return i


## "Voice": Pip's heavy text sound. "WhisperL"/"WhisperR": a whisper in the left or right ear.
func _build_voice_buses() -> void:
	var v := _add_bus("Voice")
	_voice_lp = AudioEffectLowPassFilter.new()
	_voice_lp.cutoff_hz = 8000.0
	AudioServer.add_bus_effect(v, _voice_lp)
	for k in 3:
		var b := _add_bus("Whisper%d" % k)
		var pan := AudioEffectPanner.new()
		AudioServer.add_bus_effect(b, pan)
		whisper_pans.append(pan)
		var p := AudioStreamPlayer.new()
		p.bus = "Whisper%d" % k
		add_child(p)
		whisper_players.append(p)
	_load_whisper_files()


func set_voice_heavy(level: float) -> void:
	voice_heavy = clampf(level, 0.0, 3.0)
	_voice_lp.cutoff_hz = lerpf(8000.0, 900.0, voice_heavy / 3.0)


## Real whisper recordings from assets/sounds/whispers (.ogg, .wav, .mp3). Code-made whispers
## sounded like rubbing, so without recordings there are simply no whispers.
const WHISPER_DIR := "res://assets/sounds/whispers"


func _load_whisper_files() -> void:
	var dir := DirAccess.open(WHISPER_DIR)
	if dir == null:
		return
	for f0 in dir.get_files():
		# In an exported game the folder lists "x.mp3.import"; the sound itself is then loaded with load().
		var f := f0.trim_suffix(".import")
		var p := WHISPER_DIR + "/" + f
		var s: AudioStream = null
		if ResourceLoader.exists(p):
			var r = load(p)
			if r is AudioStream and not whispers.has(r):
				whispers.append(r)
			continue
		if f != f0:
			continue
		match f.get_extension().to_lower():
			"ogg":
				s = AudioStreamOggVorbis.load_from_file(p)
			"wav":
				s = AudioStreamWAV.load_from_file(p)
			"mp3":
				s = AudioStreamMP3.load_from_file(p)
		if s:
			whispers.append(s)


## One whisper in a random ear.
func whisper(vol_db: float) -> void:
	if whispers.is_empty():
		return
	var k := 0
	for i in whisper_players.size():
		if not whisper_players[i].playing:
			k = i
			break
	var p: AudioStreamPlayer = whisper_players[k]
	p.stream = whispers.pick_random()
	p.pitch_scale = randf_range(0.92, 1.05)
	var target := vol_db + linear_to_db(maxf(sfx_vol, 0.001))
	# A random 2-4 second piece of the recording, faded in and out so it never clicks.
	var length := p.stream.get_length()
	var piece := minf(randf_range(2.0, 4.0), length)
	p.volume_db = -60.0
	p.play(randf_range(0.0, maxf(0.0, length - piece)))
	# Start in a random ear, then drift slowly across to the other one.
	var pan: AudioEffectPanner = whisper_pans[k]
	var from := -0.95 if randf() < 0.5 else 0.95
	pan.pan = from
	create_tween().tween_property(pan, "pan", -from, piece)
	var tw := create_tween()
	tw.tween_property(p, "volume_db", target, 0.35)
	tw.tween_interval(maxf(0.1, piece - 0.85))
	tw.tween_property(p, "volume_db", -60.0, 0.5)
	tw.tween_callback(p.stop)


func stop_whispers() -> void:
	for p in whisper_players:
		p.stop()


var _key := 0

## One key press. Every key sounds a little different, like a real keyboard.
func key_click(space := false, enter := false) -> void:
	if sfx_vol <= 0.001:
		return
	var p: AudioStreamPlayer = pool[0]
	for q in pool:
		if not q.playing:
			p = q
			break
	# A real keyboard (tools/real_takes.py), never the same key twice running.
	if space or enter:
		p.stream = load("res://audio/keys/big%d.wav" % (1 if space else 0))
	else:
		_key = (_key + randi_range(1, 9)) % 10
		p.stream = load("res://audio/keys/%d.wav" % _key)
	p.volume_db = randf_range(-15.0, -11.0) + (2.0 if enter else 0.0) + linear_to_db(sfx_vol)
	p.pitch_scale = randf_range(0.95, 1.06)
	p.play()


## A real recorded voice line from assets/sounds/voice/<name>.ogg / .wav / .mp3. Silent if missing.
func play_voice(name: String) -> void:
	var st: AudioStream = null
	for ext in ["ogg", "wav", "mp3"]:
		var path := "res://assets/sounds/voice/%s.%s" % [name, ext]
		if ResourceLoader.exists(path):
			st = load(path)
			break
		if FileAccess.file_exists(path):
			if ext == "ogg":
				st = AudioStreamOggVorbis.load_from_file(path)
			elif ext == "wav":
				st = AudioStreamWAV.load_from_file(path)
			else:
				st = AudioStreamMP3.load_from_file(path)
			break
	if st == null or sfx_vol <= 0.001:
		return
	var p := AudioStreamPlayer.new()
	p.stream = st
	p.volume_db = linear_to_db(sfx_vol)
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
