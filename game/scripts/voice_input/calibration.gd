extends RefCounted
## Four short stages that measure one player in one room. Nobody has to be loud: every limit comes
## from the difference between that player's own voice and their own background noise.

signal stage_changed(stage, state)      # state: "listening", "done", "unheard"
signal progress(stage, amount)          # 0 to 1
signal finished(result)

const STAGES := ["silence","whisper","speech","loud"]
const SILENCE := 2.0        # seconds measured
const VOICE := 1.2          # seconds of actual voice wanted in the other stages
const PATIENCE := 9.0       # then "unheard": the player can try again or skip

var stage := -1
var time := 0.0
var voiced := 0.0
var heard: Array = []
var noise := 0.0            # ordinary background
var noise_top := 0.0        # its louder moments
var levels := {}            # whisper, speech, loud

func running() -> bool:
	return stage>=0

func start() -> void:
	levels = {}
	begin(0)

func begin(which: int) -> void:
	stage = which
	time = 0
	voiced = 0
	heard = []
	stage_changed.emit(STAGES[stage],"listening")
	progress.emit(STAGES[stage],0.0)

func stop() -> void:
	stage = -1

## A whisper the microphone can't pick up, or a player who would rather not.
func skip() -> void:
	if stage>0:
		_next()

func again() -> void:
	if stage>=0:
		begin(stage)

func feed(rms: float, dt: float) -> void:
	if stage<0 or time<0:
		return
	time += dt
	if stage==0:
		heard.append(rms)
		progress.emit(STAGES[0],minf(1,time/SILENCE))
		if time>=SILENCE:
			heard.sort()
			noise = maxf(.0001,heard[int(heard.size()*.5)])
			noise_top = maxf(noise,heard[int(heard.size()*.95)])
			stage_changed.emit(STAGES[0],"done")
			_next()
		return
	if rms>noise_top*1.35:
		heard.append(rms)
		voiced += dt
		progress.emit(STAGES[stage],minf(1,voiced/VOICE))
	if voiced>=VOICE:
		heard.sort()
		levels[STAGES[stage]] = heard[int(heard.size()*.6)]
		stage_changed.emit(STAGES[stage],"done")
		_next()
	elif time>PATIENCE:
		time = -1      # waits here for again() or skip()
		stage_changed.emit(STAGES[stage],"unheard")

func _next() -> void:
	if stage<STAGES.size()-1:
		begin(stage+1)
		return
	stage = -1
	finished.emit(result())

## What the microphone should use from now on.
func result() -> Dictionary:
	var quietest: float = levels.get("whisper",levels.get("speech",levels.get("loud",noise_top*4.0)))
	# If a whisper barely clears the room, trust the ordinary voice instead of hearing the room talk.
	if quietest<noise_top*1.8 and levels.has("speech"):
		quietest = levels.speech
	var start_at := clampf(sqrt(noise_top*quietest),noise_top*1.3,maxf(noise_top*1.3,quietest*.8))
	var speech: float = levels.get("speech",quietest*2.0)
	var whisper: float = minf(levels.get("whisper",speech*.4),speech)
	var loud: float = maxf(levels.get("loud",speech*2.0),speech*1.3)
	return {"floor": noise, "top": noise_top, "start": start_at,
		"speak": sqrt(whisper*speech) if whisper<speech*.9 else speech*.7,
		"loud": sqrt(speech*loud), "speech": speech,
		"noisy": speech<noise_top*2.5, "heard": levels.keys()}
