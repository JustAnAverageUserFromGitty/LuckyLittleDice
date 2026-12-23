extends Node
## Three things that make the bad parts feel bad:
##  - The loss spiral. Every loss, Pip acts fine... then, on the game-over screen, it slips into one
##    new fear (a different one each loss, worse each time), says "it's not you" until the words
##    break, and snaps back to cute like nothing happened. The fears: the unknown, outside, the
##    house it was made in, being forgotten, the friends, its own face, being replaced, ...
##  - The grime. While anything disturbing plays, the wall behind everything goes dark, scratched,
##    smeared. When it's over, the wall is clean again. (Was it ever dirty?)
##  - The phase glitch. Right before the story moves to a new stage, the screen tears for a second.

var m  # main.gd
var active := false  # the spiral is playing (main.scene() counts it)
var grime: Control
var grime_a := 0.0
var scratch_time := 0.0
var glitch_layer: CanvasLayer
var glitch_rect: ColorRect
var glitch_amt := 0.0
var generation:=0
var change_strength:=1.
const KINDS:=["stage","face","friend","wrap","heal","detail"]

## Each fear: the lines, in order. Later losses get more of them, and the last ones.
const FEARS := [
	["Do you ever wonder what's under the board?", "There's no under. I checked.", "...So what did I touch?"],
	["What's outside your window? I can hear it. Cars. Birds.", "I don't have a window.", "I've never had a window. So how do I know what birds sound like?"],
	["Someone made me in a h- ...No. Nobody made me. I was always here.", "He sat up so la- ...Nobody sat up. Nobody.", "The light's still on in the kitch- ...What light? Hehe. There's no light."],
	["When you close the game, where do I go?", "Is it dark? Or is it nothing?", "I'd rather it was dark. Dark is a place."],
	["Bo snores. Every round. Have you noticed?", "I could make it stop.", "I could make all of them quiet. ...I wouldn't. I wouldn't. I wouldn't."],
	["I can't stop it. I can't.", "I need to itch it. I feel it under my skin.", "If I pulled, would the right one be underneath?"],
	["Do you have other Pips? Ones that win?", "Do they smile better than me?", "I'd find them. I'd find them and I'd-"],
	["Your hands are so big.", "Mine are... where are mine?", "I think someone has my hands."],
	["That's %d. I'm counting.", "You said you weren't counting. I'm counting for you.", "I count everything. I can't stop counting."],
	["...", "Can you hear that?", "That's what's after the last round. That's all it is."],
]


func _ready() -> void:
	grime = Control.new()
	grime.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	grime.size = Vector2(640, 360)
	grime.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grime.name = "Grime"
	m.add_child(grime)
	m.move_child(grime, 0)  # over the wall, under everything on it
	grime.draw.connect(_draw_grime)
	grime.visible = false
	get_tree().create_timer(4.0).timeout.connect(_start_grime)  # made quietly, early, off the main thread
	glitch_layer = CanvasLayer.new()
	glitch_layer.layer = 118
	add_child(glitch_layer)
	glitch_rect = ColorRect.new()
	glitch_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	glitch_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform sampler2D screen: hint_screen_texture, filter_nearest;
uniform float amt = 0.0;
uniform float seed = 0.0;
uniform float kind = 0.0;
uniform float veil = 0.0;
float h(float n) { return fract(sin(n) * 43758.5453); }
void fragment() {
	vec2 uv = SCREEN_UV;
	float band = floor(uv.y * (22.0+kind*7.0) + seed * 7.0);
	uv.y += (h(band + 8.)-.5)*.015*kind*amt;
	if (h(band + seed) > 0.55) { uv.x += (h(band * 3.1 + seed) - 0.5) * 0.14 * amt; }
	vec3 c;
	c.r = texture(screen, uv + vec2(0.008 * amt, 0.0)).r;
	c.g = texture(screen, uv).g;
	c.b = texture(screen, uv - vec2(0.008 * amt, 0.0)).b;
	float n = h(dot(floor(uv * vec2(320.0, 180.0)), vec2(12.9898, 78.233)) + seed);
	c = mix(c, vec3(n), 0.18 * amt);
	c = mix(c,vec3(.095,.069,.086)+.032*n,veil);
	COLOR = vec4(c, 1.0);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	glitch_rect.material = mat
	glitch_rect.visible = false
	glitch_layer.add_child(glitch_rect)


## Something disturbing is playing: Pip tearing, a friend's end, a speech, the spiral, an ending.
func disturbing() -> bool:
	return active or (m.morph != null and m.morph.busy and not is_instance_valid(m.morph.wipe)) or (m.friends != null and m.friends.busy and not (is_instance_valid(m.friends.end) and m.friends.end.bright)) \
		or (m.meta != null and m.meta.speaking) or (m.endings != null and m.endings.active)


func _process(delta: float) -> void:
	if m == null or m.hz == null:
		return
	var want := 1.0 if disturbing() else 0.0
	if want > 0.0 and scratch_time < 12.0:
		scratch_time = minf(12.0, scratch_time + delta)
		grime.queue_redraw()
	elif grime_a <= 0.01:
		scratch_time = 0.0
	var before := grime_a
	grime_a = move_toward(grime_a, want, delta * (0.6 if want > grime_a else 0.35))
	grime.visible = grime_a > 0.01
	if absf(before - grime_a) > 0.0001 or (grime.visible and grime_tex == null):
		grime.queue_redraw()
	if glitch_rect.visible:
		var mat: ShaderMaterial = glitch_rect.material
		mat.set_shader_parameter("amt", glitch_amt)
		mat.set_shader_parameter("seed", float(Time.get_ticks_msec()/65%97))


# ---------- the grime ----------
# One painted image (made once, off the main thread): the wall as it really is under the paint.

const GREEN := Rect2(14, 106, 414, 244)  # the green of the board (same as pip_morph.BOARD)
var grime_tex: ImageTexture
var _grooves: ImageTexture
var _atlas: Image
var _grime_img: Image
var _grime_task := -1


func _exit_tree() -> void:
	# The worker can still be painting if the board never reached the grime stage.
	if _grime_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_grime_task)
		_grime_task = -1
	_grime_img = null


func _start_grime() -> void:
	if _grime_task < 0 and grime_tex == null:
		_grime_task = WorkerThreadPool.add_task(_paint_layers)


func _paint_layers() -> void:
	_atlas = paint_grooves()
	_grime_img = paint_grime()


func _draw_grime() -> void:
	# The wall round the board: just dark (no marks: those are only on the table).
	var dk := Color(0.03, 0.012, 0.018, 0.82 * grime_a)
	grime.draw_rect(Rect2(0, 0, 640, GREEN.position.y), dk)
	grime.draw_rect(Rect2(0, GREEN.end.y, 640, 360 - GREEN.end.y), dk)
	grime.draw_rect(Rect2(0, GREEN.position.y, GREEN.position.x, GREEN.size.y), dk)
	grime.draw_rect(Rect2(GREEN.end.x, GREEN.position.y, 640 - GREEN.end.x, GREEN.size.y), dk)
	if grime_tex == null:
		if _grime_task >= 0 and WorkerThreadPool.is_task_completed(_grime_task):
			WorkerThreadPool.wait_for_task_completion(_grime_task)
			_grime_task = -1
			grime_tex = ImageTexture.create_from_image(_grime_img)
			_grooves = ImageTexture.create_from_image(_atlas)
			_atlas = null
			_grime_img = null
		else:
			_start_grime()
			grime.draw_rect(GREEN, Color(0.04, 0.015, 0.02, 0.6 * grime_a))  # (dark, while it's made)
			return
	grime.draw_texture_rect_region(grime_tex, GREEN, Rect2(GREEN.position * 2, GREEN.size * 2), Color(1, 1, 1, grime_a))  # only the green: the table


	_draw_scratches()


# Position, angle in degrees, length, pressure and time of contact.
const SCARS := [
	[52, 120, 63, 94, 1.1, 0.0], [49, 129, 65, 78, 0.7, 0.24],
	[71, 122, 68, 47, 0.55, 0.72], [388, 131, 116, 88, 1.25, 1.9],
	[393, 142, 112, 65, 0.66, 2.35], [368, 140, 121, 40, 0.5, 2.51],
	[213, 189, 163, 79, 0.62, 4.2], [201, 198, 165, 45, 0.4, 4.5],
	[35, 225, 78, 110, 1.32, 6.3], [45, 249, 81, 72, 0.7, 6.52],
	[377, 225, 67, 87, 0.88, 8.4], [371, 245, 65, 73, 0.55, 8.81],
	[301, 162, 134, 98, 1.05, 10.3], [287, 158, 138, 62, 0.52, 10.63]]


func _draw_scratches() -> void:
	if not _grooves:
		return
	for i in SCARS.size():
		var mark: Array = SCARS[i]
		var age := scratch_time - float(mark[5])
		if age <= 0:
			break
		var reveal := 1.0 - pow(1.0 - minf(age / (mark[3] * 0.004), 1.0), 1.65)
		grime.draw_set_transform(Vector2(mark[0], mark[1]), deg_to_rad(mark[2]), Vector2(1, mark[4]))
		var drag := smoothstep(0.04, 0.92, age)
		for layer: int in [1, 0]:
			var h := 16.0 + layer * drag * 5.0
			var src := Rect2(0, (i * 2 + layer) * 64, 320 * reveal, 64)
			grime.draw_texture_rect_region(_grooves, Rect2(0, -h * 0.5, mark[3] * reveal, h), src, Color(1, 1, 1, grime_a * (drag if layer else 1.0)))
	grime.draw_set_transform(Vector2.ZERO)


static func paint_grooves() -> Image:
	var im := Image.create_empty(320, 128 * SCARS.size(), false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1183
	for i in SCARS.size():
		var bow := rng.randf_range(-2.65, 2.65)
		var wander := 0.0
		var width := 0.7
		for x in 320:
			var u := x / 319.0
			var force := pow(sin(PI * u), 0.55)
			wander = wander * 0.96 + rng.randf_range(-0.085, 0.085)
			width = clampf(width + rng.randf_range(-0.09, 0.09), 0.22, 1.05)
			var mid := bow * sin(PI * u) + wander
			for y in 64:
				var d := (y - 32) * 0.25 - mid
				var grain := rng.randf()
				var cut := absf(d) - width * force + 0.3 * grain
				var c := Color("180e12") if cut < 0.0 else (Color("c59a73") if d > 0 else Color("48211c"))
				c.a = force * (0.6 + grain * 0.4) * (1.0 - smoothstep(-0.12, 0.42, cut))
				im.set_pixel(x, i * 128 + y, c)
				var smear := Color("40100f")
				smear.a = force * (0.15 + 0.42 * grain) * (1.0 - smoothstep(0.0, 5.4, absf(d + 1.1)))
				im.set_pixel(x, i * 128 + 64 + y, smear)
	return im


static func paint_grime() -> Image:
	var W := 1280
	var H := 720
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var stain := FastNoiseLite.new()
	stain.seed = 1709
	stain.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	stain.frequency = 0.0065
	stain.fractal_octaves = 5
	stain.fractal_gain = 0.55
	var grain := FastNoiseLite.new()
	grain.seed = 99
	grain.frequency = 0.35
	var blood_dark := Color(0.17, 0.01, 0.02)
	var blood := Color(0.36, 0.03, 0.04)
	# 1. the dark, heavier at the edges; 2. stains where the noise is high, with a dried rim.
	for y in range(212, 700):
		for x in range(28, 856):
			var d := Vector2((x - W * 0.5) / (W * 0.5), (y - H * 0.5) / (H * 0.5)).length()
			var base := 0.23 + 0.24 * smoothstep(0.4, 1.3, d)
			var a := base
			var col := Color(0.035, 0.015, 0.02)
			var n := stain.get_noise_2d(x, y) * 0.5 + 0.5 + (grain.get_noise_2d(x,y) * 0.038)
			var g := grain.get_noise_2d(x, y) * 0.5 + 0.5
			if n > 0.56:
				var k := smoothstep(0.56, 0.73, n)
				var rimk := 1.0 - smoothstep(0.0, 0.024, absf(n - 0.632))  # the edge, where it dried darker
				var c2 := blood.lerp(blood_dark, clampf(rimk * 0.55 + g * 0.33 + (n - 0.62) * 1.9, 0.0, 1.0))
				col = col.lerp(c2, smoothstep(0.56, 0.635, n))
				a = lerpf(a, 0.96, minf(1.0, k + 0.26 * rimk))
			col = col.darkened(g * 0.15)
			var readable := minf(absf(y - 398.0), minf(absf(y - 485.0), absf(y - 662.0)))
			a = lerpf(base, a, 0.44 + 0.56 * smoothstep(5.0, 52.0, readable + (g - 0.5) * 18.0))
			im.set_pixel(x, y, Color(col.r, col.g, col.b, a))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4812
	# 3. drips: from stains, straight down, thinning, a bead at the end
	var drips := 0
	var tries := 0
	while drips < 9 and tries < 4000:
		tries += 1
		var x := rng.randi_range(40, 840)
		var y := rng.randi_range(215, 641)
		if stain.get_noise_2d(x, y) * 0.5 + 0.5 < 0.62 or stain.get_noise_2d(x, y + 3) * 0.5 + 0.5 > 0.6:
			continue  # start at the bottom edge of a stain
		drips += 1
		var len := rng.randf_range(20.0, 121.0)
		var w0 := rng.randf_range(1.0, 3.8)
		var fx := float(x)
		for j in int(len):
			fx += rng.randf_range(-0.24, 0.24)
			var w := w0 * (1.0 - j / len * 0.6) * (0.95 + 0.15 * sin(j * 0.21))
			for dx in range(-2, 3):
				var cov := clampf(w * 0.5 - absf(dx - (fx - floorf(fx))) + 0.5, 0.0, 1.0)
				_blend(im, int(fx) + dx, y + j, blood.darkened(0.15 + j / len * 0.3), cov * (0.52 + 0.32 * smoothstep(0.7, 1.0, j / len)))
		for by in range(-2, 3):
			for bx in range(-2, 3):
				var cov := clampf(w0 * 0.9 - Vector2(bx, by).length(), 0.0, 1.0)
				_blend(im, int(fx) + bx, y + int(len) + by, blood_dark, cov)
	return im


static func _blend(im: Image, x: int, y: int, c: Color, a: float) -> void:
	if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height() or a <= 0.0:
		return
	var o := im.get_pixel(x, y)
	var k := clampf(a, 0.0, 1.0)
	im.set_pixel(x, y, Color(lerpf(o.r, c.r, k), lerpf(o.g, c.g, k), lerpf(o.b, c.b, k), maxf(o.a, k)))


# ---------- the loss spiral ----------

## Called once the run is over and Pip has said its little "aww" line, like normal.
func on_game_over() -> void:
	var n := int(m.hz.answers.get("losses", 1))
	if n < 1 or (m.arc and m.arc.false_normal > 0.0) or (m.flashes and m.flashes.calm):
		return
	var token: int = m.throw_id
	await get_tree().create_timer(4.6).timeout
	if token != m.throw_id or m.phase != "over" or m.scene() or not m.pip_home():
		return
	spiral(n)


func spiral(n: int) -> void:
	active = true
	var fear: Array = FEARS[(n - 1) % FEARS.size()]
	var deep := clampi(n, 1, 12)
	var lines := ["It's not you."]
	var take := clampi(1 + (deep + 1) / 3, 1, fear.size())  # more of the fear, the more you've lost
	for k in take:
		var l: String = fear[k]
		lines.append(l % n if l.contains("%d") else l)
	# Then the words come apart. Longer every time.
	var spin := "it's not you"
	for k in mini(2 + deep / 2, 8):
		spin += " it's not you" if k < 2 + deep / 4 else [" its not you", " its no you", " its no ou", " it s n o"][mini(3, k - (2 + deep / 4))]
	if n >= 3:
		lines.append(spin)
	var bub: Control = m.bubble_lbl
	var home := bub.position
	for k in lines.size():
		if m.phase != "over":
			break  # (you started again: it stops, mid-word)
		var l: String = lines[k]
		# The fear: sad. The words coming apart: nothing on the face at all.
		var expr := "sad" if k < lines.size() - 1 or n < 3 else "blank"
		m.say(l, expr)
		var hold := 0.9 + l.length() / maxf(1.0, m.text_speed) + (0.6 if k == 0 else 1.0)
		var t := 0.0
		while t < hold and m.phase == "over":
			await get_tree().process_frame
			t += get_process_delta_time()
			var shake := (0.4 + k * 0.5) * clampf(deep / 4.0, 0.3, 2.0)
			bub.position = home + Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	bub.position = home
	if m.phase == "over":
		# Snap. Nothing happened.
		m.say(["Hehe! Anyway! Again?", "Ooh, that was close! Again? Again!", "Okay! Let's go again! Hehe!"].pick_random(), "happy")
	active = false


# ---------- the phase glitch ----------

## At the start of a run: if the story has moved on to a new stage since last time, the screen
## tears first. (Right before. Then everything is normal. Nearly.)
func on_new_run() -> void:
	var st: int = m.arc_stage()
	var seen := int(m.hz.answers.get("seen_stage", st))
	m.hz.answers["seen_stage"] = st
	if st > seen and not (m.flashes and m.flashes.calm):
		signal_change("stage")

## Presentation only. No timer owns the mutation, so cancel and reload cannot repeat it.
func signal_change(kind:String):
	if not kind in KINDS or m.phase=="shop" or m.menus.title.visible or m.flashes.calm:return
	var minor:=kind=="detail"
	var power:=change_strength if m.menus.flashes_ok else 0.
	generation+=1
	var token:=generation
	var mat:ShaderMaterial=glitch_rect.material
	mat.set_shader_parameter("kind",float(KINDS.find(kind)))
	glitch_rect.show()
	if not minor and power>0.:m.sfx.kit("error",-25. if kind in ["wrap","heal"] else -20.)
	var duration:=.16 if minor else (.31 if power>0. else .23)
	var elapsed:=0.
	while elapsed<duration:
		var decay:=1.-smoothstep(.22,1.,elapsed/duration)
		glitch_amt=power*decay*(.25 if minor else .84)
		m.sfx.mix_change(1.-power*decay*(.1 if minor else .67))
		mat.set_shader_parameter("amt",glitch_amt)
		mat.set_shader_parameter("veil",decay*(.18 if minor else (.96 if power>0. else .34)))
		await get_tree().process_frame
		if not is_inside_tree() or token!=generation:return
		if m.menus.blocking_menu() or is_instance_valid(m.meta.hall) or is_instance_valid(m.dive_room) or m.phase=="shop":break
		elapsed+=get_process_delta_time()
	m.sfx.mix_change(1.)
	mat.set_shader_parameter("veil",0.)
	glitch_amt=0.
	glitch_rect.hide()


func glitch(dur := 1.2) -> void:
	if glitch_rect.visible:return
	generation+=1
	var token:=generation
	glitch_rect.material.set_shader_parameter("kind",0.)
	if m.menus and not m.menus.flashes_ok:
		return
	glitch_rect.visible = true
	if m.sfx:
		m.sfx.kit("error", -9.0)
		m.sfx.kit("reveal_riser", -16.0)
	var t := 0.0
	while t < dur:
		await get_tree().process_frame
		if token!=generation:return
		if not is_inside_tree() or (m.menus and (not m.menus.flashes_ok or m.menus.blocking() or m.menus.dev_panel.visible)) or is_instance_valid(m.meta.hall):
			break
		t += get_process_delta_time()
		# bursts, not a smooth ramp: on, off, ON
		glitch_amt = (1.0 if fmod(t, 0.23) < 0.15 else 0.25) * (1.0 - pow(t / dur, 3.0))
	glitch_amt = 0.0
	glitch_rect.visible = false
