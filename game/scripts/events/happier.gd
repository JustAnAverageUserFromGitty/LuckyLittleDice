extends "res://scripts/events/event.gd"
## One More, Happier. Pip records her own cheering and directs it herself, in the other voice, without noticing.
## Then she asks you whether that one was good enough. "One more" costs her something.
const LINES := ["Yay! You did it!", "Yay! You did it!", "YAY! You did it!", "Yay! You did it! Yay!", "Yay. You... did it!", "Yay."]
const MORE := ["okay. one more.", "that's close. happier.", "more teeth.", "again. like you mean it.", "one more. then we're done."]
# How each take is held: skin, width of the smile, lids, voice, speed.
const REAL := [0.0, 0.16, 0.40, 0.66, 0.86, 1.0]
const WIDE := [0.15, 0.35, 0.7, 1.0, 0.85, 0.45]
const LIDS := [1.0, 1.02, 1.1, 1.18, 1.05, 0.7]
const VOICE := [1.05, 1.07, 1.12, 1.16, 1.0, 0.86]
const SPEED := [1.0, 1.0, 1.05, 1.1, 0.75, 0.5]
var take := 0
var answer := ""
var asking := false
var buttons: HBoxContainer
var rec: Label
var dot: ColorRect
var rolling := false
var clock := 0.0

func _build() -> void:
	borrow_pip()
	v = {"near": 0.0, "real": 0.0, "veil": 0.0, "smile": 0.5, "stretch": 0.0, "lids": 1.0, "tired": 0.0, "tear": 0.0, "shake": 0.0, "look": 0.0, "jaw": 0.0, "brow": 0.0}
	dot = ColorRect.new()
	dot.color = Color("e0405a")
	dot.size = Vector2(8, 8)
	dot.position = Vector2(26, 24)
	dot.visible = false
	root.add_child(dot)
	rec = Label.new()
	rec.position = Vector2(40, 16)
	rec.add_theme_color_override("font_color", Color("e8dcd8"))
	root.add_child(rec)
	buttons = HBoxContainer.new()
	buttons.position = Vector2(150, 262)
	buttons.add_theme_constant_override("separation", 12)
	for spec in [["One more   1", "more"], ["That's enough   2", "enough"]]:
		var b: Button = m._mk_btn(spec[0], _answer.bind(spec[1]))
		b.custom_minimum_size = Vector2(164, 30)
		buttons.add_child(b)
	buttons.visible = false
	root.add_child(buttons)

func _story() -> void:
	music(0.0, 2.5)
	glide("veil", 0.82, 3.5)
	glide("near", 1.0, 3.2)
	await wait(1.2)
	await say("Okay! Big smile!", 1.0)
	hush()
	await wait(1.4)
	await _take()
	await _direct(MORE[0])
	await _take()
	await _direct(MORE[1])
	await _take()
	var alone := 0
	while true:
		await _ask()
		if answer == "":
			alone += 1
		if answer == "enough" or take >= LINES.size() or alone >= 2:
			break
		await _direct(MORE[mini(take - 1, MORE.size() - 1)])
		await _take()
	result.takes = take
	result.stopped = answer == "enough"
	if answer == "enough":
		# Someone said it. It takes her a moment to believe it.
		_lights_off()
		glide("stretch", 0.0, 2.2)
		glide("smile", -0.1, 2.4)
		glide("shake", 0.0, 1.0)
		glide("lids", 0.9, 1.6)
		glide("brow", 1.0, 2.0)
		await wait(2.8)
		await say("...Really?", 2.0, 1.04, 0.6)
		hush()
		glide("look", -1.0, 0.4)
		await wait(1.6)
		glide("look", 0.0, 0.4)
	else:
		glide("stretch", 0.75, 1.0)
		await wait(1.2)
		await _direct("perfect. that's the one.")
		_lights_off()
		glide("smile", 0.1, 2.0)
		glide("stretch", 0.0, 2.0)
		glide("shake", 0.0, 2.0)
		await wait(1.6)
	await say("Can I say goodnight now?", 1.8, 1.0, 0.68)
	hush()
	await wait(1.0)
	glide("smile", 0.15, 0.5)
	await say("sure, kiddo. later.", 2.6, 0.58, 0.6)      # her own mouth says it
	hush()
	await wait(1.5)
	glide("near", 0.0, 2.6)
	glide("real", 0.0, 1.8)
	glide("tear", 0.0, 0.8)
	glide("tired", 0.0, 2.0)
	glide("lids", 1.0, 1.0)
	glide("smile", 0.5, 1.5)
	glide("brow", 0.0, 1.0)
	glide("veil", 0.0, 3.0)
	music(1.0, 3.0)
	await wait(3.1)
	result.line = "Yay! ...What? Why are you looking at me like that? Roll!"
	finish()

func _lights_off() -> void:
	sound(load("res://audio/night/switch_off.wav"), -16.0)
	dot.visible = false
	rec.visible = false

## The other voice: lower, slower, no capitals. Her own face says it, and forgets.
func _direct(text: String) -> void:
	rolling = false
	glide("smile", 0.15, 0.35)
	glide("brow", 0.0, 0.3)
	glide("stretch", 0.0, 0.35)
	glide("lids", 0.88, 0.3)
	glide("look", 0.6, 0.2)
	await wait(0.45)
	await say(text, 1.1, 0.58, 0.72)
	hush()
	glide("look", 0.0, 0.2)
	glide("lids", 1.0, 0.25)
	await wait(0.5)

func _take() -> void:
	var k := mini(take, 5)
	take += 1
	var hard := k / 5.0
	rolling = true
	clock = 0.0
	dot.visible = true
	sound(load("res://audio/night/switch_on.wav"), -20.0)
	glide("real", 0.05 * k if soft else REAL[k], 1.6)
	await wait(0.5 + 0.35 * hard)
	sound(Sounds.get_it("in"), -20.0, 1.25 - 0.2 * hard)
	glide("jaw", 0.2, 0.5)
	await wait(0.7)
	glide("smile", 1.0, 0.28)
	glide("brow", 0.3 + 0.7 * hard, 0.3)
	glide("stretch", WIDE[k], 0.3)
	glide("lids", LIDS[k], 0.4)
	glide("shake", hard, 0.6)
	glide("tired", maxf(0.0, hard * 1.2 - 0.3), 2.0)
	if k >= 3 and not soft:
		glide("tear", 0.25 + 0.3 * (k - 3), 4.0)
	await say(LINES[k], 0.5, VOICE[k], SPEED[k])
	glide("jaw", 0.30 if k >= 2 else 0.0, 0.3)
	# Holding a smile for a recording is the hard part.
	await wait(1.0 + 0.5 * k)
	hush()

func _ask() -> void:
	glide("jaw", 0.0, 0.4)
	glide("brow", 1.0, 0.8)
	glide("smile", 0.35, 0.8)
	glide("stretch", 0.0, 0.8)
	rolling = false
	answer = ""
	await say(["Was that one good?", "That one?", "Was that one?", "Was that..."][clampi(take - 3, 0, 3)], 0.2, 1.0 - 0.03 * take, 0.8)
	buttons.visible = true
	asking = true
	var until := t + 14.0
	while answer == "" and t < until:
		await ticked
	asking = false
	buttons.visible = false
	hush()
	await wait(0.4)

func _answer(what: String) -> void:
	if asking:
		answer = what

func _key(code: int) -> void:
	if code == KEY_1:
		_answer("more")
	elif code == KEY_2:
		_answer("enough")

func _frame(dt: float) -> void:
	veil.modulate.a = v.veil
	if rolling:
		clock += dt
	dot.modulate.a = 1.0 if rolling else 0.3
	rec.text = "take %d   00:%02d" % [take, int(clock)] if take > 0 else ""
	rec.modulate.a = v.veil
	var n: float = v.near
	pip.r = lerpf(31.0, 92.0, n)
	pip.at = home().lerp(Vector2(320, 142), n) + Vector2(sin(t * 0.9), 1.4 * sin(t * 1.7)) * n
	# A muscle held too long trembles: small, fast, uneven.
	var tremble: float = v.shake * v.stretch
	pip.at += Vector2(sin(t * 47.0) * sin(t * 5.0), sin(t * 39.0)) * 0.45 * tremble
	pip.cell = 2.0 if soft else lerpf(2.0, 0.5, smoothstep(0.1, 0.8, v.real))
	pip.real = v.real
	pip.smile = v.smile + 0.05 * tremble * sin(t * 31.0)
	pip.stretch = v.stretch
	pip.squint = maxf(0.0, v.smile) * (0.6 - 0.6 * v.shake)     # the smile stops reaching the eyes
	pip.brow = v.brow
	pip.eyes = 0.45 if soft else smoothstep(0.0, 1.0, take / 3.0) * smoothstep(0.1, 0.9, n)
	pip.lids = v.lids
	pip.tired = v.tired
	pip.tear = v.tear
	pip.jaw = v.jaw
	pip.pupil = 0.5 - 0.25 * v.shake
	if absf(v.look) > 0.02:
		pip.look = Vector2(v.look * 0.7, 0.25 * absf(v.look))
	else:
		pip.look = Vector2(0, -0.35) if asking else Vector2.ZERO
	pip.step(dt, mouth)

func _restore() -> void:
	return_pip()
