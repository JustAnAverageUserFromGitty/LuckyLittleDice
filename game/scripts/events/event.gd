extends CanvasLayer
## One major sequence over the dice table. Extend it: _build() once, _story() is the scene (use wait()),
## _frame(dt) every frame, _restore() puts back whatever it changed outside itself.
## It runs on its own clock, so Esc can stop everything, and leaving is always one click away.
signal done(outcome: String, data: Dictionary)
signal ticked
const Sounds := preload("res://scripts/events/sounds.gd")
const SIZE := Vector2(640, 360)
var m
var soft := false
var t := 0.0
var held := false
var over := false
var v := {}                 # named numbers that glide
var _moves := {}
var root: Control           # everything in the scene; catches the mouse
var line_box: PanelContainer
var line: Label
var speaking := ""
var said := 0.0
var voice_pitch := 1.0
var mouth := 0.0            # 0..1, follows the letters being spoken
var _mouth_to := 0.0
var pause_box: Control
var players := []
var _music := 1.0
var result := {}
var pointer := Vector2(320, 240)   # the mouse, in the table's own units

func _ready() -> void:
	layer = 70
	root = Control.new()
	root.size = SIZE
	root.theme = m.theme            # a CanvasLayer doesn't inherit the game's font
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	_build()
	_build_line()
	_build_pause()
	_story()

func _build() -> void: pass
func _story() -> void: pass
func _frame(_dt: float) -> void: pass
func _restore() -> void: pass
func _key(_code: int) -> void: pass

func _process(dt: float) -> void:
	if held or over:
		return
	dt = minf(dt, 0.1)
	t += dt
	for k in _moves.keys():
		var g: Array = _moves[k]
		g[2] += dt / maxf(g[3], 0.001)
		var u := clampf(g[2], 0.0, 1.0)
		v[k] = lerpf(g[0], g[1], u * u * u * (u * (u * 6.0 - 15.0) + 10.0))
		if g[2] >= 1.0:
			_moves.erase(k)
	_speak(dt)
	_frame(dt)
	ticked.emit()

## On the scene's own clock. Stops while paused, and never comes back after the scene is over.
func wait(seconds: float) -> void:
	var until := t + seconds
	while t < until:
		await ticked

func glide(key: String, to: float, seconds: float) -> void:
	_moves[key] = [float(v.get(key, 0.0)), to, 0.0, seconds]

func set_now(key: String, to: float) -> void:
	_moves.erase(key)
	v[key] = to

# ---------- words ----------

func _build_line() -> void:
	line_box = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("fff9f2")
	sb.border_color = Color("3d2a40")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(7)
	line_box.add_theme_stylebox_override("panel", sb)
	line_box.position = Vector2(70, 300)
	line_box.custom_minimum_size = Vector2(500, 34)
	line_box.visible = false
	line_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(line_box)
	line = Label.new()
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_theme_color_override("font_color", Color("3d2a40"))
	line_box.add_child(line)

## Say it, letter by letter; her mouth and the blips follow the same letters. Then hold, so it can be read.
func say(text: String, hold := -1.0, pitch := 1.0, speed := 1.0) -> void:
	line.text = text
	line.visible_characters = 0
	line_box.visible = true
	speaking = text
	said = 0.0
	voice_pitch = pitch
	var rate: float = minf(m.text_speed, 60.0) * speed * 0.62
	set_meta("rate", rate)
	await wait(text.length() / rate + (maxf(1.1, text.length() * 0.035) if hold < 0.0 else hold))

func hush() -> void:
	line_box.visible = false
	speaking = ""

func _speak(dt: float) -> void:
	if speaking != "" and int(said) < speaking.length():
		var before := int(said)
		said += dt * float(get_meta("rate", 30.0))
		var now := mini(int(said), speaking.length())
		line.visible_characters = now
		for k in range(before, now):
			var c := speaking[k].to_lower()
			if c in "aeiouy":
				_mouth_to = {"a": 1.0, "o": 0.85, "i": 0.6, "y": 0.6, "e": 0.7, "u": 0.45}[c]
				_blip()
			elif c in "mbp.,!?":
				_mouth_to = 0.0
			elif c != " ":
				_mouth_to = maxf(_mouth_to * 0.6, 0.18)
			else:
				_mouth_to *= 0.5
	else:
		_mouth_to = 0.0
	mouth = lerpf(mouth, _mouth_to, 1.0 - exp(-dt * 17.0))

func _blip() -> void:
	m.sfx.play_pitched("blip", -13.0, m.sfx.blip_pitch * voice_pitch * randf_range(0.96, 1.05))

# ---------- Pip, standing where she always stands ----------
var pip                     # pip_face.gd, once borrow_pip() was called
var veil: ColorRect

## Hide the small Pip and put the one who can become real in exactly the same place.
func borrow_pip() -> void:
	veil = ColorRect.new()
	veil.size = SIZE
	veil.color = Color(0.055, 0.04, 0.07, 1.0)
	veil.modulate.a = 0.0
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(veil)
	pip = preload("res://scripts/events/pip_face.gd").new()
	pip.at = home()
	root.add_child(pip)
	m.pip_rect.self_modulate.a = 0.0
	m.bubble_lbl.text = ""
	m.friend_lbl.text = ""

func home() -> Vector2:
	return m.pip_rect.position + m.pip_rect.size * 0.5

func return_pip() -> void:
	m.pip_rect.self_modulate.a = 1.0

# ---------- sound ----------

func sound(stream: AudioStream, db := -10.0, pitch := 1.0, pan_x := 0.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = "Fx" if AudioServer.get_bus_index("Fx") >= 0 else "Master"
	p.volume_db = db + linear_to_db(maxf(m.sfx.sfx_vol, 0.0001))
	p.pitch_scale = pitch
	add_child(p)
	p.play()
	players.append(p)
	p.finished.connect(func(): players.erase(p); p.queue_free())
	return p

## Let the tune sink away (0) or come back (1).
func music(level: float, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_method(func(x): _music = x; m.sfx.mix_change(x), _music, level, seconds)

# ---------- pause and leaving ----------

func _build_pause() -> void:
	pause_box = ColorRect.new()
	pause_box.color = Color(0.09, 0.06, 0.11, 0.93)
	pause_box.size = SIZE
	pause_box.visible = false
	pause_box.z_index = 50
	root.add_child(pause_box)
	var col := VBoxContainer.new()
	col.position = Vector2(230, 84)
	col.custom_minimum_size = Vector2(180, 0)
	col.add_theme_constant_override("separation", 8)
	pause_box.add_child(col)
	for spec in [["Go on   Esc", hold.bind(false)], ["Leave this", finish.bind("left")]]:
		var b: Button = m._mk_btn(spec[0], spec[1])
		b.custom_minimum_size = Vector2(180, 34)
		col.add_child(b)
	for spec in [["Sounds", m.sfx.sfx_vol, _all_louder], ["Music", m.sfx.music_vol, func(x): m.sfx.music_vol = x; m.sfx.apply_volume()]]:
		var l := Label.new()
		l.text = spec[0]
		l.add_theme_color_override("font_color", Color("f4f1ea"))
		col.add_child(l)
		var s: HSlider = m.menus._slider(spec[2])
		s.set_value_no_signal(spec[1])
		col.add_child(s)

## What is already sounding follows the slider too.
func _all_louder(x: float) -> void:
	var by := linear_to_db(maxf(x, 0.0001)) - linear_to_db(maxf(m.sfx.sfx_vol, 0.0001))
	m.sfx.sfx_vol = x
	m.sfx.apply_volume()
	for p in players:
		if is_instance_valid(p):
			p.volume_db += by

func hold(on: bool) -> void:
	held = on
	pause_box.visible = on
	for p in players:
		if is_instance_valid(p):
			p.stream_paused = on

func _input(e: InputEvent) -> void:
	if e is InputEventMouse:
		pointer = e.position
	if over or not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.keycode == KEY_F11:
		return
	get_viewport().set_input_as_handled()
	if e.keycode == KEY_ESCAPE:
		hold(not held)
	elif e.keycode == KEY_F9:
		finish("cancelled")
	elif not held:
		_key(e.keycode)

func finish(outcome := "completed") -> void:
	if over:
		return
	over = true
	_restore()
	m.sfx.mix_change(1.0)
	for p in players:
		if is_instance_valid(p):
			p.stop()
	done.emit(outcome, result)
	queue_free()
