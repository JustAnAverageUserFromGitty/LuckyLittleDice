extends "res://scripts/events/event.gd"
## Closer. Pip can't make you out from in there, so she comes nearer. The nearer she is, the less drawn she is:
## she was only ever that simple because she was far away. She follows the pointer, so moving is an answer.
const Breath := preload("res://scripts/events/breath.gd")
var fog
var watching := false
var moved := 0.0
var last := Vector2.ZERO

func _build() -> void:
	borrow_pip()
	fog = Breath.new()
	root.add_child(fog)
	v = {"near": 0.0, "real": 0.0, "eye": 0.0, "veil": 0.0, "lids": 1.0, "smile": 0.5, "pupil": 0.5, "jaw": 0.0, "brow": 0.0}

func _story() -> void:
	music(0.35, 4.0)
	await wait(0.6)
	await say("Hold on. Don't roll.")
	glide("lids", 0.62, 0.7)
	glide("smile", 0.3, 1.0)
	glide("brow", 0.5, 1.0)
	await say("I can't see you very well from here.")
	hush()
	music(0.0, 5.0)
	glide("veil", 0.80, 5.0)
	glide("near", 0.45, 4.2)
	glide("real", 0.2, 5.0)
	await wait(2.6)
	glide("lids", 1.0, 1.2)
	await wait(1.8)
	var air := sound(Sounds.get_it("room"), -24.0)
	await say("You're a sort of shape.", 0.9)
	hush()
	glide("near", 1.0, 5.2)
	glide("real", 0.34 if soft else 1.0, 5.6)
	await wait(5.0)
	sound(Sounds.get_it("bump"), -11.0)          # she has reached the glass
	pip.blink()
	await wait(1.2)
	await _breathe()
	await say("There's glass.", 1.0, 0.96)
	hush()
	await _breathe()
	await _wipe()
	if not soft:
		glide("eye", 1.0, 6.5)
		glide("pupil", 0.12, 2.0)
		glide("lids", 1.12, 3.0)
		await wait(5.2)
	last = pointer
	moved = 0.0
	watching = true
	glide("pupil", 0.95, 4.0)
	await wait(4.2)
	await say("You moved." if moved > 60.0 else "Good. You're keeping still.", 1.6, 0.94, 0.8)
	hush()
	await wait(2.4)
	var hour: int = Time.get_time_dict_from_system().hour
	await say("It's late where you are." if hour >= 23 or hour < 5 else "You look tired.", 1.8, 0.94, 0.75)
	hush()
	await _breathe()
	await wait(1.0)
	glide("smile", -0.2, 2.5)
	glide("brow", 1.0, 2.5)
	glide("lids", 0.82, 2.5)
	await say("I thought you'd be smaller.", 2.8, 0.92, 0.62)
	hush()
	result.moved = moved > 60.0
	# Back to being far away.
	watching = false
	glide("eye", 0.0, 3.6)
	glide("pupil", 0.5, 2.0)
	await wait(1.6)
	glide("near", 0.0, 3.8)
	glide("real", 0.0, 3.2)
	glide("veil", 0.0, 4.2)
	glide("lids", 1.0, 1.5)
	glide("smile", 0.5, 3.0)
	glide("brow", 0.0, 2.0)
	create_tween().tween_property(air, "volume_db", -60.0, 3.0)
	music(1.0, 4.0)
	await wait(4.2)
	result.line = "There! All clean! Where were we?"
	# What she left on the glass stays a little while. It's only her breath.
	fog.stay(m)
	finish()

func _breathe() -> void:
	glide("jaw", 0.14, 1.2)
	sound(Sounds.get_it("in"), -17.0)
	await wait(1.5)
	glide("jaw", 0.34, 0.7)
	sound(Sounds.get_it("out"), -14.0)
	fog.puff(Vector2(pip.at.x, minf(330.0, pip.at.y + 0.36 * pip.r)), clampf(pip.r * 0.62, 40.0, 190.0))
	await wait(1.7)
	glide("jaw", 0.0, 0.8)
	await wait(0.5)

## She rubs a place to look through: three strokes, each slowing at its ends as a hand does.
func _wipe() -> void:
	var c: Vector2 = pip.at + Vector2(0, 0.30 * pip.r)
	for k in 3:
		var a := c + Vector2(-58 + 12 * k, -16 + 15 * k)
		var b := c + Vector2(56 - 8 * k, -22 + 17 * k)
		if k == 1:
			var swap := a
			a = b
			b = swap
		sound(Sounds.get_it("squeak%d" % k), -21.0, 0.9 + 0.08 * k)
		var took := 0.42 - 0.05 * k
		var start := t
		while t < start + took:
			var u := smoothstep(0.0, 1.0, (t - start) / took)
			for j in 4:
				var w := maxf(0.0, u - j * 0.03)
				fog.wipe(a.lerp(b, w) + Vector2(0, sin(w * PI) * 6.0), 11.0 + 3.0 * sin(w * PI))
			await ticked
		await wait(0.12)

func _frame(dt: float) -> void:
	veil.modulate.a = v.veil
	var n: float = v.near
	var r := 31.0 * pow(4.4 if soft else 5.4, n)       # equal steps look like equal steps
	var mid := Vector2(320, 172)
	var spot := home().lerp(mid, smoothstep(0.0, 0.75, n))
	if v.eye > 0.0:
		r *= pow(5.2, v.eye)
		spot = mid.lerp(Vector2(320, 166) + Vector2(0.35, 0.04) * r, smoothstep(0.0, 0.7, v.eye))
	# Nobody holds perfectly still, and the nearer she is the more it shows.
	spot += Vector2(sin(t * 0.83) + 0.4 * sin(t * 2.1), 0.8 * sin(t * 1.13 + 1.0)) * (0.5 * n + 1.5 * n * n + 3.0 * v.eye)
	pip.at = spot
	pip.r = r
	pip.cell = lerpf(2.0, 0.5, smoothstep(0.25, 0.9, n)) if not soft else lerpf(2.0, 1.5, n)
	pip.real = v.real
	pip.lids = v.lids
	pip.smile = v.smile
	pip.brow = v.brow
	pip.eyes = smoothstep(0.12, 0.6, n)            # the eyes are first, as they are when anyone comes near
	pip.pupil = v.pupil
	pip.jaw = v.jaw
	pip.tilt = 0.035 * sin(t * 0.6) * n
	pip.slow_blink = 1.0 + 0.7 * v.eye
	var mouse := pointer
	if watching:
		moved += mouse.distance_to(last)
	last = mouse
	if n < 0.2:
		pip.look = Vector2.ZERO
	elif v.eye > 0.3:
		pip.look = Vector2(clampf((mouse.x - 320) / 260.0, -1, 1), clampf((180 - mouse.y) / 200.0, -0.9, 0.8)) if watching else Vector2.ZERO
	else:
		pip.look = pip.towards(mouse) * 0.8
	pip.step(dt, mouth)
	fog.step(dt)

func _restore() -> void:
	return_pip()
