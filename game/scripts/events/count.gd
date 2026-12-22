extends "res://scripts/events/event.gd"
## The Count. The score doesn't stop. After a while it isn't points. The sun goes over the table once for each,
## dust settles, and Pip keeps the same face on until it reaches today. Fast days are one steady light, never a flicker.
const FROM := 1578528000.0      # 2020-01-09
const FELT := Rect2(14, 106, 414, 244)
var number: Label
var table: Control
var today := 2500
var n := 0.0
var rate := 0.0
var counting := false
var phase := 0.0
var last_whole := 0
var last_tick := 0.0
var puffs := []

class Table extends Control:
	var ev
	func _draw() -> void:
		ev.paint(self)

func _build() -> void:
	borrow_pip()
	v = {"on": 0.0, "dust": 0.0, "tired": 0.0, "smile": 0.5, "lids": 1.0, "grey": 0.0, "look": 0.0, "jaw": 0.0}
	today = clampi(int((Time.get_unix_time_from_system() - FROM) / 86400.0), 400, 9999)
	table = Table.new()
	table.ev = self
	table.size = SIZE
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(table)
	number = Label.new()
	number.add_theme_font_size_override("font_size", 32)
	number.add_theme_color_override("font_color", Color("f6eedd"))
	number.add_theme_color_override("font_outline_color", Color("2f3d3c"))
	number.add_theme_constant_override("outline_size", 6)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.position = Vector2(14, 222)
	number.size = Vector2(414, 40)
	number.modulate.a = 0.0
	root.add_child(number)

func _story() -> void:
	await wait(0.8)
	# The points go on adding up, one at a time, like a tap that wasn't closed.
	for k in 9:
		m.goal_lbl.text = "%d / %d points" % [m.score + k + 1, m.target]
		m.sfx.play_pitched("blip", -15.0, 0.9)
		if k == 3:
			v.look = 1.0
			say("Oh! It's still going.", 0.0)
		await wait(0.55 - 0.03 * k)
	hush()
	m.preview_lbl.text = ""
	music(0.0, 5.0)
	glide("on", 1.0, 2.5)
	var air := sound(Sounds.get_it("room"), -27.0)
	v.look = 0.0
	n = 1.0
	last_whole = 1
	counting = true
	rate = 0.42
	await wait(7.0)
	await say("Don't touch anything. She's only gone to get her mittens.", 1.6, 1.0, 0.85)
	hush()
	# Slow, then not slow.
	var start := t
	var from := n
	var before := t
	glide("dust", 1.0, 19.0)
	glide("tired", 0.9, 17.0)
	glide("grey", 1.0, 18.0)
	while t < start + 21.0:
		var u := (t - start) / 21.0
		var to := from + (today - 4 - from) * (0.004 * u + 0.996 * pow(u, 4.2))
		rate = maxf(0.42, (to - n) / maxf(t - before, 0.005)) if t > before else rate
		n = maxf(n, to)
		before = t
		await ticked
	glide("smile", 0.28, 4.0)
	counting = false
	# The last few come one by one again.
	for k in range(today - 3, today + 1):
		n = k
		sound(Sounds.get_it("day"), -20.0, 0.9)
		await wait(1.0)
	await wait(1.6)
	pip.slow_blink = 2.4
	pip.blink()
	await wait(1.4)
	await say("Is it today?", 2.4, 0.95, 0.6)
	hush()
	await wait(0.8)
	# She blows the dust off. It goes where a breath would push it.
	sound(Sounds.get_it("out"), -13.0, 1.2)
	glide("jaw", 0.3, 0.2)
	for i in 90:
		puffs.append([Vector2(randf_range(60, 420), randf_range(110, 200)), Vector2(randf_range(30, 130), randf_range(-46, 4)), randf_range(0.8, 2.0), 0.0])
	glide("dust", 0.0, 0.9)
	await wait(0.7)
	glide("jaw", 0.0, 0.4)
	glide("tired", 0.0, 1.6)
	glide("grey", 0.0, 2.4)
	glide("smile", 0.5, 1.2)
	glide("on", 0.0, 2.6)
	create_tween().tween_property(air, "volume_db", -60.0, 2.0)
	music(1.0, 2.6)
	await wait(2.8)
	result.days = today
	result.line = "Nice one! Same as yesterday! Go on, roll."
	finish()

func _frame(dt: float) -> void:
	if counting:
		if rate < 0.5:
			n += rate * dt
		phase = fmod(phase + minf(rate, 1.2) * dt, 1.0)
	elif n > 1.0:
		phase = lerpf(phase, 0.25, 1.0 - exp(-dt * 2.0))
	if int(n) != last_whole:
		last_whole = int(n)
		if t - last_tick > 0.13:
			last_tick = t
			if rate < 1.5 and counting:
				sound(Sounds.get_it("day"), -19.0)
			m.sfx.play_pitched("blip", -21.0 - minf(8.0, rate * 0.02), 0.7)
	if v.on > 0.0 and n >= 1.0:
		number.text = "%s day%s" % [commas(int(n)), "" if int(n) == 1 else "s"]
		m.goal_lbl.text = number.text
	number.modulate.a = v.on
	for p in puffs:
		p[0] += p[1] * dt
		p[1] *= 1.0 - 1.1 * dt
		p[1].y += 14.0 * dt
		p[3] += dt
	pip.smile = v.smile
	pip.tired = v.tired
	pip.lids = v.lids - 0.28 * v.tired
	pip.jaw = v.jaw
	pip.lamp = lerpf(1.0, 0.84, v.grey) * lerpf(1.0, 0.72 + 0.28 * daylight(), v.on)
	pip.flush = 1.0 - 0.6 * v.grey
	pip.at = home() + Vector2(0, sin(t * (1.6 - 0.9 * v.grey)) * 0.6)
	# She watches the light cross while she still can follow it, then just the side the door is on.
	if v.on > 0.2 and counting:
		pip.look = Vector2(lerpf(1.0, 0.1, phase), -0.5) if rate < 1.0 else Vector2(0.9, -0.1)
	else:
		pip.look = Vector2(0.9 * v.look, 0.1)
	pip.step(dt, mouth)
	table.queue_redraw()

static func commas(k: int) -> String:
	return str(k) if k < 1000 else "%d,%03d" % [k / 1000, k % 1000]

func fast() -> float:
	return smoothstep(0.5, 1.4, rate) if counting else 0.0

## 0 night .. 1 noon. When days go by too quickly to see, they are one even grey.
func daylight() -> float:
	return lerpf(pow(maxf(0.0, sin(phase * TAU)), 0.6), 0.5, fast())

func paint(c: Control) -> void:
	var a: float = v.on
	if a > 0.0:
		var f := fast()
		c.draw_rect(Rect2(Vector2.ZERO, SIZE), Color(0.06, 0.07, 0.17, a * (0.16 + 0.46 * (1.0 - daylight()))))
		# One window, its light sliding over the table from right to left.
		var sun := fmod(phase * 2.0, 1.0)
		var strong := sin(PI * sun) * (1.0 if phase < 0.5 else 0.0) * (1.0 - f) * a
		if strong > 0.01:
			var x := lerpf(470.0, -60.0, sun)
			var lean := lerpf(-70.0, 70.0, sun)
			var tone := Color(1.0, 0.80, 0.50).lerp(Color(1, 0.96, 0.84), sin(PI * sun))
			for k in 2:
				for row in 2:
					var y0 := 106.0 + row * 126.0
					var x0 := x + k * 44.0 + lean * row * 0.52
					_light(c, [Vector2(x0, y0), Vector2(x0 + 38, y0), Vector2(x0 + 38 + lean * 0.48, y0 + 118), Vector2(x0 + lean * 0.48, y0 + 118)], Color(tone, 0.34 * strong))
		if f > 0.0:
			c.draw_rect(FELT, Color(0.95, 0.88, 0.72, 0.10 * f * a))
	if v.dust > 0.0:
		var r := RandomNumberGenerator.new()
		r.seed = 4812
		for i in 1500:
			var p := Vector2(r.randi_range(7, 213), r.randi_range(53, 174)) * 2.0
			var pale := 0.16 + 0.24 * r.randf()
			if r.randf() < v.dust * 0.75:
				c.draw_rect(Rect2(p, Vector2(2, 2)), Color(0.78, 0.75, 0.70, pale))
		# It lies thickest on whatever sticks up: the dice, and the top of her head.
		for i in 5:
			var q: Rect2 = m.die_rects[i].get_global_rect()
			for k in 70:
				var at := Vector2(5 + r.randf() * (q.size.x - 10), 3 + pow(r.randf(), 2.2) * 17.0)
				if r.randf() < v.dust:
					c.draw_rect(Rect2((q.position + at).snapped(Vector2(2, 2)), Vector2(2, 2)), Color(0.83, 0.80, 0.75, 0.75))
		for k in 90:
			var ang := r.randf_range(-2.4, -0.74)
			var rr := 28.0 - pow(r.randf(), 2.0) * 10.0
			if r.randf() < v.dust:
				c.draw_rect(Rect2((pip.at + Vector2(cos(ang), sin(ang)) * rr).snapped(Vector2(2, 2)), Vector2(2, 2)), Color(0.85, 0.82, 0.78, 0.8))
	for p in puffs:
		if p[3] < p[2]:
			c.draw_rect(Rect2(p[0].snapped(Vector2(2, 2)), Vector2(2, 2)), Color(0.85, 0.82, 0.78, 0.6 * (1.0 - p[3] / p[2])))

func _light(c: Control, pts: Array, tone: Color) -> void:
	for part in Geometry2D.intersect_polygons(PackedVector2Array(pts), PackedVector2Array([FELT.position, Vector2(428, 106), FELT.end, Vector2(14, 350)])):
		c.draw_colored_polygon(part, tone)

func _restore() -> void:
	return_pip()
