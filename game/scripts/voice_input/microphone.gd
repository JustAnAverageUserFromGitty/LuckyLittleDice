extends Node
## The microphone, for any fear (main.mic). It is off until the player turns it on, and even then it
## only listens while something has called open(). Sound is measured, passed to the offline word
## recogniser and thrown away: nothing is saved or sent anywhere.
##
##   main.mic.word.connect(...)      open(["marco"])      close()
##
## calibration measures the player and the room. effects plays their voice back, changed.
## press("marco") is the keyboard version of a word. It sends the same signal, so every encounter
## works without a microphone.

signal level_changed(level)             # 0 to 1, every frame while listening
signal sound_started
signal sound_ended(seconds)
signal rhythm(gap)                      # four sounds evenly spaced, `gap` seconds apart
signal word(text, sure, source)         # source: "voice" or "key"
signal status_changed
signal device_error(message)            # plain words, safe to show
signal voice_changed(kind)              # "quiet", "whisper", "speech" or "loud"
signal calibration_stage(stage, state)  # see calibration.gd
signal calibration_progress(stage, amount)
signal calibration_done(result)

const Words := preload("res://scripts/voice_input/words.gd")
const Calibration := preload("res://scripts/voice_input/calibration.gd")
const Effects := preload("res://scripts/voice_input/voice_effects.gd")
const RATE := 16000
const MODES := ["auto","low","normal","high","custom"]
const FEEL := {"low": .1, "normal": .5, "high": .9}

var allowed := false        # the player said yes
var asked := false
var device := "Default"
var output := "Default"
var mode := "normal"        # one of MODES. "auto" uses the calibration
var sensitivity := .5       # 0 to 1, used by "custom"
var gain_db := 0.0
var gate := 0.0             # noise threshold the player sets by hand; nothing quieter counts. 0 is off
var measured := {}          # the last calibration
var floor_level := .004     # the room's own noise, from calibrate()
var live := false
var level := 0.0
var loud := false
var words := Words.new()
var calibration := Calibration.new()
var effects := Effects.new()
var voice := "quiet"
var recent := []            # the quietest moments lately: finds a fan that was switched on
var room := 0.0
var silent := 0.0           # seconds since the device sent anything
var check := 0.0
var last_word := ["",-9.0]
var last_loud := -9.0
var deaf := 0.0             # seconds to ignore, while the game itself is making a loud sound
var sounding := 0.0
var quiet := 0.0
var onsets := []
var clock := 0.0
var calibrating := -1.0
var samples := []
var carry := PackedFloat32Array()
var sign_layer := CanvasLayer.new()
var meter := ColorRect.new()
var sign_box := Panel.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(effects)
	effects.feedback_stopped.connect(func(): device_error.emit("Your speakers were feeding back into the microphone, so voice playback was paused. Headphones fix this."))
	calibration.stage_changed.connect(func(s,state): calibration_stage.emit(s,state))
	calibration.progress.connect(func(s,x): calibration_progress.emit(s,x))
	calibration.finished.connect(_measured)
	sign_layer.layer = 120
	add_child(sign_layer)
	# Shown whenever the microphone is on, over everything.
	sign_box.position = Vector2(574,4)
	sign_box.size = Vector2(62,18)
	sign_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look := StyleBoxFlat.new()
	look.bg_color = Color(.05,.04,.07,.8)
	look.set_corner_radius_all(3)
	sign_box.add_theme_stylebox_override("panel",look)
	var dot := ColorRect.new()
	dot.color = Color("e0433a")
	dot.position = Vector2(5,6)
	dot.size = Vector2(6,6)
	sign_box.add_child(dot)
	var name_label := Label.new()
	name_label.text = "MIC"
	name_label.position = Vector2(14,0)
	name_label.add_theme_font_size_override("font_size",12)
	name_label.add_theme_color_override("font_color",Color.WHITE)
	sign_box.add_child(name_label)
	meter.color = Color("8fe0a8")
	meter.position = Vector2(38,7)
	meter.size = Vector2(0,4)
	sign_box.add_child(meter)
	sign_layer.add_child(sign_box)
	sign_layer.hide()

func devices() -> Array:
	return Array(AudioServer.get_input_device_list())

func outputs() -> Array:
	return Array(AudioServer.get_output_device_list())

## Changes the microphone, also while it is on. Falls back to the default if it has gone.
func use_device(name: String) -> bool:
	var found := name=="Default" or devices().has(name)
	device = name if found else "Default"
	if not found:
		device_error.emit("That microphone isn't connected. Using the default one.")
	if live:
		AudioServer.set_input_device_active(false)
		AudioServer.input_device = device
		if AudioServer.set_input_device_active(true) != OK:
			close()
			device_error.emit("The microphone couldn't be started.")
			return false
		silent = 0
		_reset()
	status_changed.emit()
	return found

func use_output(name: String) -> bool:
	var found := name=="Default" or outputs().has(name)
	output = name if found else "Default"
	if not found:
		device_error.emit("Those speakers aren't connected. Using the default ones.")
	if AudioServer.output_device != output:
		AudioServer.output_device = output
	return found

## Everything worth saving. Settings only: never sound or words.
func to_book() -> Dictionary:
	return {"allowed": allowed, "asked": asked, "device": device, "output": output, "mode": mode,
		"sensitivity": sensitivity, "floor": floor_level, "gain": gain_db, "gate": gate, "measured": measured,
		"feedback": effects.on, "feedback_volume": effects.volume, "effect": effects.kind}

func from_book(d: Dictionary) -> void:
	allowed = d.get("allowed",false) == true
	asked = d.get("asked",false) == true
	device = str(d.get("device","Default"))
	sensitivity = clampf(float(d.get("sensitivity",.5)),0,1)
	# Settings from before there were modes keep the sensitivity they had.
	mode = str(d.get("mode","custom" if d.has("sensitivity") else "normal"))
	if not mode in MODES:
		mode = "normal"
	floor_level = clampf(float(d.get("floor",.004)),.0001,.1)
	gain_db = clampf(float(d.get("gain",0)),-12,24)
	gate = clampf(float(d.get("gate",0)),0,.2)
	measured = {}
	var old = d.get("measured",{})
	if old is Dictionary and ["floor","top","start","speak","loud"].all(func(k): return typeof(old.get(k)) in [TYPE_FLOAT,TYPE_INT] and old[k]>0):
		measured = old
	if mode=="auto" and measured.is_empty():
		mode = "normal"
	effects.on = d.get("feedback",false) == true
	effects.volume = float(d.get("feedback_volume",.5))
	effects.use(str(d.get("effect","clean")))
	var wanted := str(d.get("output","Default"))
	if wanted != "Default" or output != "Default":
		use_output(wanted)

## One short line about what is happening, for the settings page.
func status() -> String:
	if not allowed:
		return "Off"
	if not live:
		return "On. Only used when a scene needs it"
	if calibrating>=0:
		return "Stay quiet for a moment..."
	if calibration.running():
		return "Calibrating"
	match words.state:
		"starting": return "Getting ready..."
		"missing": return "Hears sound, but not words. Use the M key"
	return "Listening"

func open(list := []) -> bool:
	if not allowed or live:
		return live
	var name := device
	if name != "Default" and not devices().has(name):
		name = "Default"    # keep the choice: it may only be unplugged
		device_error.emit("Your chosen microphone isn't connected. Using the default one.")
	AudioServer.input_device = name
	if AudioServer.set_input_device_active(true) != OK:
		device_error.emit("The microphone couldn't be started. Check that Windows allows apps to use it.")
		status_changed.emit()
		return false
	if not list.is_empty():
		words.start(list)
	live = true
	silent = 0
	_reset()
	effects.start(AudioServer.get_input_mix_rate())
	sign_layer.show()
	status_changed.emit()
	return true

func close() -> void:
	if live:
		AudioServer.set_input_device_active(false)
	live = false
	words.stop()
	effects.stop()
	calibration.stop()
	_reset()
	sign_layer.hide()
	status_changed.emit()

func _reset() -> void:
	carry.clear()
	level = 0
	loud = false
	sounding = 0
	quiet = 0
	calibrating = -1
	onsets.clear()
	recent.clear()
	room = 0
	voice = "quiet"

## Turns hearing your own voice on or off, also while the microphone is on.
func set_feedback(yes: bool) -> void:
	effects.on = yes
	if yes and live:
		effects.start(AudioServer.get_input_mix_rate())
	elif not yes:
		effects.stop()

## Silence, whisper, speech, loud. Follow it with the calibration signals.
func start_calibration() -> void:
	_reset()
	calibration.start()

func _measured(result: Dictionary) -> void:
	measured = result
	floor_level = clampf(result.floor,.0001,.1)
	mode = "auto"
	calibration_done.emit(result)
	status_changed.emit()

## Measures the room for a moment and sets the noise level from it.
func calibrate() -> void:
	samples.clear()
	calibrating = 0

## Ignore the next moment: the game is about to be loud through the speakers.
func cover(seconds: float) -> void:
	deaf = maxf(deaf,seconds)

func press(text: String) -> void:
	word.emit(text,1.0,"key")

## How loud a sound has to be to count. It rises by itself if the room gets noisier.
func threshold() -> float:
	var base: float
	if mode=="auto" and not measured.is_empty():
		base = measured.start
	else:
		base = maxf(.002,floor_level*lerpf(7.0,1.8,FEEL.get(mode,sensitivity)))
	return maxf(maxf(base,gate),room*1.6)

## Compared with this player's own voice when calibrated, so nobody has to shout.
func kind_of(rms: float) -> String:
	if rms<=threshold():
		return "quiet"
	var speak: float = measured.get("speak",threshold()*2.2)
	var strong: float = measured.get("loud",maxf(.16,speak*3.0))
	return "whisper" if rms<speak else "speech" if rms<strong else "loud"

func _process(dt: float) -> void:
	if not live:
		return
	var ready := AudioServer.get_input_frames_available()
	if ready>0:
		silent = 0
		feed(AudioServer.get_input_frames(ready),AudioServer.get_input_mix_rate())
	else:
		silent += dt
		if silent>3:
			silent = -1e9    # say it once
			device_error.emit("No sound is arriving from the microphone.")
	check -= dt
	if check<=0:
		check = 1.5
		_devices_still_there()
	hear_words()
	level_changed.emit(level)
	meter.size.x = 20*level

func _devices_still_there() -> void:
	if AudioServer.input_device != "Default" and not devices().has(AudioServer.input_device):
		device_error.emit("Your microphone was disconnected. Using the default one.")
		AudioServer.set_input_device_active(false)
		AudioServer.input_device = "Default"
		if AudioServer.set_input_device_active(true) != OK:
			close()
	if output != "Default" and not outputs().has(output):
		use_output("Default")
		device_error.emit("Your speakers were disconnected. Using the default ones.")

func hear_words() -> void:
	for hit in words.poll():
		# With playback on, the game's copy of a word can come back through the speakers.
		var echo: bool = effects.out != null and hit[0]==last_word[0] and clock-last_word[1]<1.5
		last_word = [hit[0],clock]
		# Talk from another room is below the threshold, so it doesn't count.
		if not echo and clock-last_loud<2.5:
			word.emit(hit[0],hit[1],"voice")

## Everything the microphone hears passes through here. Tests call it with made-up sound.
func feed(frames: PackedVector2Array, rate: float) -> void:
	if frames.is_empty():
		return
	var dt := frames.size()/rate
	clock += dt
	deaf = maxf(0,deaf-dt)
	var power := 0.0
	var gain := db_to_linear(gain_db)
	for i in frames.size():
		var x := clampf((frames[i].x+frames[i].y)*.5*gain,-1,1)
		frames[i] = Vector2(x,x)
		carry.append(x)
		power += x*x
	var rms := sqrt(power/frames.size()) if deaf<=0 else 0.0
	_to_words(rate)
	effects.feed(frames,rms,dt)
	if calibration.running():
		level = meter_level(rms)
		calibration.feed(rms,dt)
		return
	if calibrating>=0:
		samples.append(rms)
		calibrating += dt
		if calibrating>1.5:
			samples.sort()
			floor_level = clampf(samples[int(samples.size()*.8)],.0005,.1)
			calibrating = -1
			status_changed.emit()
		return
	level = meter_level(rms)
	_follow_room(rms,dt)
	var now := kind_of(rms)
	if now != "quiet":
		_say_kind(now)
	if rms>threshold():
		quiet = 0
		last_loud = clock
		sounding += dt
		if not loud and sounding>=.03:
			loud = true
			sound_started.emit()
			_beat()
	else:
		quiet += dt
		if loud and quiet>.12:
			loud = false
			sound_ended.emit(sounding)
			_say_kind("quiet")
		if not loud:
			sounding = 0

func meter_level(rms: float) -> float:
	return clampf(inverse_lerp(-60,-12,linear_to_db(maxf(rms,.00001))),0,1)

func _say_kind(now: String) -> void:
	if now != voice:
		voice = now
		voice_changed.emit(now)

## Speech has gaps. A fan doesn't. So the quietest half second of the last five is the room.
func _follow_room(rms: float, dt: float) -> void:
	if deaf>0:
		return
	if recent.is_empty() or recent[-1][0]>=.5:
		recent.append([0.0,0.0])
		if recent.size()>11:
			recent.pop_front()
	recent[-1][0] += dt
	recent[-1][1] += rms*dt
	if recent.size()>10:
		room = recent.slice(0,10).map(func(r): return r[1]/r[0]).min()

func _beat() -> void:
	onsets.append(clock)
	if onsets.size()>4:
		onsets.pop_front()
	if onsets.size()<4:
		return
	var gaps := [onsets[1]-onsets[0],onsets[2]-onsets[1],onsets[3]-onsets[2]]
	var mean: float = (gaps[0]+gaps[1]+gaps[2])/3.0
	if mean<1.6 and gaps.all(func(g): return absf(g-mean)<mean*.22):
		onsets.clear()
		rhythm.emit(mean)

## 16 kHz, 16-bit, mono: what the recogniser wants.
func _to_words(rate: float) -> void:
	var ratio := rate/RATE
	var count := int(carry.size()/ratio)
	if count<=0:
		return
	var pcm := PackedByteArray()
	pcm.resize(count*2)
	for i in count:
		var a := int(i*ratio)
		var b := maxi(a+1,int((i+1)*ratio))
		var sum := 0.0
		for j in range(a,mini(b,carry.size())):
			sum += carry[j]
		pcm.encode_s16(i*2,int(clampf(sum/(b-a),-1,1)*32767) if deaf<=0 else 0)
	carry = carry.slice(int(count*ratio))
	words.send(pcm)

func _exit_tree() -> void:
	close()
