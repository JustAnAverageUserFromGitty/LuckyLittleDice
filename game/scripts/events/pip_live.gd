extends Node
## Real eyes in the drawn Pip, during ordinary play. The game's own sprite is never touched: only the eyes are laid
## over it, so Pip keeps bobbing, cheering and talking while they change. They come slowly and go in one blink.
## Look straight at Pip for a moment and the eyes look back; then Pip blinks, and it was nothing.
## Nothing here decides when. start() from a director, or F9.
signal left(how: String)            # "noticed", "unnoticed", "cancelled"
const Face := preload("res://scripts/events/pip_face.gd")
const Sounds := preload("res://scripts/events/sounds.gd")
const A := preload("res://scripts/art.gd")
const FEELS := {"happy": "happy", "normal": "calm", "worried": "worried", "sad": "sad", "blank": "blank", "blink": "calm"}
var m
var face
var on := false
var waiting := false         # for the sprite's next blink: the eyes that open again are these
var mouse := Vector2(320, 240)
var t := 0.0
var plan := {}
var most := 1.0
var gaze_hold := 0.0
var met := -1.0             # when you looked back
var leaving := false
var roll_at := -9.0
var was_busy := false
var was_shut := false
var wander := Vector2.ZERO
var wander_at := 0.0
var blink_sound: AudioStreamPlayer

func _input(e: InputEvent) -> void:
	if e is InputEventMouse:
		mouse = e.position

func _process(dt: float) -> void:
	if on:
		_run(minf(dt, 0.1))

## Only over the Pip everyone knows: not a torn, sewn or redrawn one.
func ready_for() -> bool:
	return not on and m.phase == "play" and m.pip_home() and not m.pip_changed() and not m.menus.title.visible \
		and m.pip_tex["normal"].get_image().get_data() == A.pip("normal").get_image().get_data()

## arrive: seconds until the eyes are fully real. stay: seconds after that. gentle: they grow detailed, never white.
func start(options := {}) -> bool:
	if not ready_for():
		return false
	plan = {"arrive": float(options.get("arrive", 26.0)), "stay": float(options.get("stay", 45.0))}
	most = 0.42 if options.get("gentle", m.events.gentle()) else 1.0
	face = Face.new()
	var s := maxi(2, ceili(m.get_window().size.y / 360.0))
	face.port.size = Vector2i(68, 68) * s
	face.mat.set_shader_parameter("canvas", Vector2(68, 68))
	face.mat.set_shader_parameter("only_eyes", true)
	face.size = Vector2(68, 68)
	face.pivot_offset = Vector2(34, 34)
	face.at = Vector2(34, 35)
	face.r = 31.2
	m.pip_rect.get_parent().add_child(face)
	m.pip_rect.get_parent().move_child(face, m.pip_rect.get_index() + 1)
	blink_sound = AudioStreamPlayer.new()
	blink_sound.stream = Sounds.get_it("lid")
	blink_sound.bus = "Fx"
	add_child(blink_sound)
	t = 0.0
	met = -1.0
	gaze_hold = 0.0
	leaving = false
	was_shut = false
	on = true
	face.visible = false
	waiting = true
	return true

func stop(how := "cancelled") -> void:
	if not on:
		return
	on = false
	face.queue_free()
	blink_sound.queue_free()
	if met >= 0.0:
		m.sfx.mix_change(1.0)
	left.emit(how)

func _run(dt: float) -> void:
	var p: TextureRect = m.pip_rect
	if m.menus.title.visible or m.events.active != "" or m.pip_changed() or m.phase == "over":
		stop()
		return
	# Anything else that is using Pip's face goes first. The eyes wait underneath.
	face.visible = p.visible and not p.flip_v and m.pip_home() and not m.staring and not m.morph.busy and not m.smack.active
	if not face.visible or m.menus.blocking():
		return
	if waiting:
		face.visible = false
		if p.texture != m.pip_tex["blink"]:
			return
		waiting = false
		face._blink = face.t - 0.1
	t += dt
	face.position = p.position
	face.scale = p.scale
	face.rotation = p.rotation
	face.modulate = p.modulate * p.self_modulate
	# First the black gets an iris, over most of the time. The white comes in the last third.
	var u: float = clampf(t / plan.arrive, 0.0, 1.0)
	if not leaving:
		face.eyes = most * (0.5 * smoothstep(0.0, 0.6, u) + 0.5 * smoothstep(0.55, 1.0, u))
	face.feel(FEELS.get(m.pip_expr, "calm"), 5.0)
	_look(dt)
	_leave(dt)
	face.late = 0.0 if leaving or met >= 0.0 else face.late
	face.step(dt)
	var shut: bool = face.shut > 0.9
	if shut and not was_shut:
		if face.eyes > 0.5:
			blink_sound.volume_db = -27.0 + linear_to_db(maxf(m.sfx.sfx_vol, 0.0001))
			blink_sound.pitch_scale = randf_range(0.9, 1.1)
			blink_sound.play()
		if leaving:
			stop("noticed" if met >= 0.0 else "unnoticed")
			return
	elif was_shut and not shut:
		face.late = randf_range(0.06, 0.12) if face.eyes > 0.8 and randf() < 0.35 else 0.0   # one lid is slower, sometimes
	was_shut = shut

## Both follow the dice, but one of them would rather look at you.
func _look(dt: float) -> void:
	if m.busy and not was_busy:
		roll_at = t
	was_busy = m.busy
	var middle: Vector2 = m.pip_rect.position + Vector2(34, 34)
	var close := mouse.distance_to(middle) < 44.0
	if met >= 0.0 or (close and face.eyes > 0.8):
		face.look = Vector2.ZERO
		face.apart = 0.0
	elif t - roll_at < 1.5:
		face.look = Vector2(lerpf(0.25, 0.95, clampf((t - roll_at) / 0.9, 0.0, 1.0)), -0.75)
		face.look_r = Vector2.ZERO
		face.apart = smoothstep(0.55, 0.9, face.eyes) * smoothstep(0.25, 0.5, t - roll_at)
	else:
		face.apart = move_toward(face.apart, 0.0, dt * 3.0)
		if t > wander_at:
			wander_at = t + randf_range(1.2, 3.6)
			var d := (mouse - middle) / 260.0
			wander = Vector2.ZERO if randf() < 0.35 else Vector2(clampf(d.x, -0.9, 0.9), clampf(-d.y, -0.8, 0.6))
		face.look = wander
	# You looked.
	if met < 0.0 and not leaving and face.eyes > 0.8 * most and t > plan.arrive * 0.9:
		gaze_hold = gaze_hold + dt if close else 0.0
		if gaze_hold > 0.55:
			met = t
			face.blinking = false
			face._blink = -9.0
			face.pupil = 0.9
			m.sfx.mix_change(0.25)

func _leave(_dt: float) -> void:
	if leaving:
		return
	if (met >= 0.0 and t - met > 1.9) or (met < 0.0 and t > plan.arrive + plan.stay):
		leaving = true
		face.slow_blink = 1.25
		face.blinking = false
		face.blink()
