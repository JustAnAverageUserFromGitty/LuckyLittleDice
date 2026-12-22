extends "res://scripts/fears/modifier.gd"
## F001 One More Build: the dark follows you back from Dad's workshop.
## The same two rules as the room. Your light only reaches one place, and you stop when the crickets stop.

const DARK := 2           # dice that land in the dark after a roll
const DARK_CAUGHT := 3    # ...if you rolled during the silence
const LOOKS := 1          # dice the lamp can light after each roll
const HOLD_STILL := 3.2   # seconds of silence
const GRACE := 0.45       # a click already on its way isn't punished

var looks := 0
var hand_n := 0
var silence_hand := 2
var silences := 0
var silence := "waiting"  # waiting, quiet, done
var wait := 0.0
var quiet_t := 0.0
var caught := false
var last := ""
var bed: AudioStreamPlayer
var old_duck := 1.0


func goal_scale() -> float:
	return 1.0 if fears.lights_on else 0.92 if mild else 0.85


func start() -> void:
	silence_hand = randi_range(2, 3)
	old_duck = m.sfx.duck
	bed = AudioStreamPlayer.new()
	var field := preload("res://audio/night/crickets.mp3").duplicate() as AudioStreamMP3
	field.loop = true
	bed.stream = field
	bed.bus = "Fx"
	fears.add_child(bed)
	_crickets(true)
	bed.play()
	hand()


func stop() -> void:
	if is_instance_valid(bed):
		bed.stop()
		bed.queue_free()
	bed = null


func hand() -> void:
	hand_n += 1
	looks = 0
	wait = randf_range(0.9, 2.2)


func before_roll(_targets: Array) -> void:
	last = ""
	caught = silence == "quiet" and quiet_t > GRACE
	if silence == "quiet":
		_end_silence()


func rolled(targets: Array) -> void:
	looks = LOOKS
	wait = randf_range(0.9, 2.2)
	for i in targets:
		fears.hidden[i] = false
	if fears.lights_on:
		return
	var still_dark: int = fears.hidden.count(true)
	var pool := targets.filter(func(i): return not fears.steady.guards(i))
	pool.shuffle()
	for i in pool.slice(0, maxi(0, (DARK_CAUGHT if caught else 1 if mild else DARK) - still_dark)):
		fears.hidden[i] = true
	if caught:
		last = "Something moved. More of the table went dark."
		m.sfx.play("clack", -4.0)


func click(i: int) -> bool:
	if not fears.hidden[i] or looks <= 0:
		return false
	looks -= 1
	fears.hidden[i] = false
	m.sfx.play("hold")
	m.refresh()
	return true


func scoring() -> void:
	var found := PackedStringArray()
	for i in 5:
		if fears.hidden[i]:
			found.append("%s %d" % [m.FRIENDS[i]["n"], int(m.dice[i][m.cur[i]]["v"])])
	last = "In the dark: " + ", ".join(found) if not found.is_empty() else ""
	if silence == "quiet":
		_end_silence()


func tick(dt: float) -> void:
	if fears.lights_on:
		if silence == "quiet":
			_end_silence()
		return
	if silence == "quiet":
		quiet_t += dt
		if quiet_t >= HOLD_STILL:
			_end_silence()
			last = "The crickets start again."
			m.refresh()
	elif silence == "waiting" and not mild and hand_n >= silence_hand and m.cur[0] >= 0 and m.rolls > 0:
		wait -= dt
		if wait <= 0.0:
			begin_silence()


func begin_silence() -> void:
	silence = "quiet"
	quiet_t = 0.0
	_crickets(false)
	m.refresh()


func _end_silence() -> void:
	silences += 1
	# The stronger version stops the crickets twice.
	silence = "waiting" if deep and silences < 2 else "done"
	silence_hand = hand_n + 1
	_crickets(true)


func _crickets(on: bool) -> void:
	if is_instance_valid(bed):
		bed.volume_db = linear_to_db(maxf(m.sfx.sfx_vol, 0.0001)) - 15.0 if on else -80.0


func status() -> String:
	if silence == "quiet":
		return "The crickets stopped."
	if last != "":
		return last
	var dark: int = fears.hidden.count(true)
	if dark > 0 and looks > 0:
		return "Your lamp reaches one. Click a dark die."
	return "%d still in the dark." % dark if dark > 0 else ""


func dev_actions() -> Array:
	return [["Silence now", func():
		if m.cur[0] >= 0:
			begin_silence()]]
