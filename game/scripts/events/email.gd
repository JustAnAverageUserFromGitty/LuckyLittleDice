extends "res://scripts/events/event.gd"
## The Warning Email (M041). A message arrives that isn't one of Pip's, and she climbs out of the game's window to get it.
## The desktop, its windows, the icons and the message are all drawn here. Nothing reads, opens, moves or closes anything
## on the real computer: there is no OS call in this file. F9 only.
const Crawler := preload("res://scripts/events/crawler.gd")
const Pane := preload("res://scripts/events/email_pane.gd")
const Face := preload("res://scripts/events/pip_face.gd")
const Scare := preload("res://scripts/events/scare_face.gd")
const GAME := Rect2(24, 30, 302, 184.75)
const NOTES := Rect2(92, 232, 176, 94)
const MUSIC := Rect2(284, 240, 150, 86)
const MAIL := Rect2(352, 62, 262, 168)
const FULL := 640.0 / 300.0                          # at this zoom the pretend window's inside is exactly the screen
const INK := Color("2e2638")
var loud := 0.8
var chosen := false
var paths := {}
var table_shot: Texture2D
var desk_back := Node2D.new()          # wallpaper, icons and the windows she is in front of
var desk_front := Node2D.new()         # the windows she is under
var wall := Node2D.new()
var body := Crawler.new()
var panes := {}
var stuck := {}                        # which hand holds which window, and where
var toast: PanelContainer
var toast_text: Label
var clicked := false
var card: Control
var black := ColorRect.new()
var picture := SubViewport.new()
var picture_shot := TextureRect.new()
var other                              # whoever is in the picture
var full_picture := TextureRect.new()
var scare := Scare.new()               # what it is really like (Full version only)
var out := false                       # she has left the window
var under := false
var falling := false
var idle := true
var reading := false
var watch = null                       # what her eyes are on: Vector2 on the desktop, "you", or nothing
var jolt := 0.0
var icons := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var icon_v := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var volume_bars := []
var home_desk := Vector2.ZERO
var fan

func _build() -> void:
	v = {"zoom": FULL, "x": 0.0, "y": 0.0, "r": 31.0 / FULL, "arms": 0.0, "real": 0.0, "eyes": 0.0, "smile": 0.5, "brow": 0.0, "lids": 1.0, "squint": 0.0,
		"pupil": 0.5, "jaw": 0.0, "strain": 0.0, "desk": 0.0, "toast": 0.0, "mail": 0.0, "black": 0.0, "pic": 0.0, "o_y": 470.0, "o_r": 70.0, "o_eyes": 0.0, "o_lids": 0.0, "o_real": 0.0, "o_jaw": 0.0, "o_lamp": 0.12}
	var mid := GAME.position + Vector2(151, 15 + 84.375)
	v.x = mid.x
	v.y = mid.y
	home_desk = GAME.position + Vector2(1, 15) + home() / FULL
	var words := [m.bubble_lbl.text, m.friend_lbl.text]
	borrow_pip()
	m.bubble_lbl.text = words[0]          # the table goes on looking like itself
	m.friend_lbl.text = words[1]
	root.add_child(desk_back)
	desk_back.add_child(wall)
	wall.draw.connect(_draw_wall)
	_windows()
	body.face = pip
	body.place(home_desk)
	body.landed.connect(_palm)
	root.add_child(body)
	root.move_child(pip, -1)              # the face in front of its own body
	root.add_child(desk_front)
	root.add_child(body.fingers)
	_build_toast()
	picture.size = Vector2i(1280, 720)
	picture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(picture)
	picture_shot.size = SIZE
	picture_shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture_shot.modulate = Color(0.62, 0.64, 0.72)
	var twice := Node2D.new()
	twice.scale = Vector2(2, 2)
	picture.add_child(twice)
	twice.add_child(picture_shot)
	other = Face.new()
	other.blinking = false
	twice.add_child(other)
	full_picture.size = SIZE
	full_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	full_picture.texture = picture.get_texture()
	full_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full_picture.modulate.a = 0.0
	root.add_child(full_picture)
	root.add_child(scare)
	black.size = SIZE
	black.color = Color.BLACK
	black.modulate.a = 0.0
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(black)
	desk_back.modulate.a = 0.0

# ---------- the pretend desktop ----------

func _windows() -> void:
	for k in panes:
		panes[k].queue_free()
	panes = {}
	stuck = {}
	for spec in [["notes", "to do.txt", NOTES, Color("f6efd2")], ["music", "Player", MUSIC, Color("40384f")], ["game", "Lucky Little Dice", GAME, Color("120d17")]]:
		var p := Pane.new()
		desk_back.add_child(p)
		p.setup(spec[1], spec[2], m.theme, 6.4 if spec[0] == "game" else 4.0, spec[3])
		panes[spec[0]] = p
	var g := TextureRect.new()
	g.size = Vector2(300, 168.75)
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.texture = table_shot
	panes.game.page.add_child(g)
	panes.game.set_meta("shot", g)
	_words(panes.notes, "milk\nbulbs, the small ones\nring the bank\nwash the good coat", 11, Vector2(8, 5))
	_words(panes.music, "Moonlight", 11, Vector2(9, 6), Color("e8ddf0"))
	var bars := Control.new()
	panes.music.page.add_child(bars)
	bars.draw.connect(func():
		for i in 16:
			var h := 5.0 + 22.0 * absf(sin(t * (2.1 + 0.37 * i) + i * 1.9)) * (0.4 + 0.6 * _music)
			bars.draw_rect(Rect2(10 + i * 8, 60 - h, 5, h), Color("b48ac8")))
	panes.music.set_meta("bars", bars)

func _words(p, text: String, size: int, where: Vector2, col := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.position = where
	l.scale = Vector2.ONE * size / 16.0      # drawn on the font's own grid, then shrunk, so the letters stay even
	l.size = Vector2(p.size.x - where.x * 2, 20) / l.scale
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("line_spacing", 1)
	p.page.add_child(l)
	p.set_meta("words", l)
	return l

## The message, the way any mail program shows one.
func _mail(second := false):
	if panes.has("mail"):
		panes.mail.queue_free()
	var p := Pane.new()
	desk_back.add_child(p)
	p.setup("Mail", MAIL, m.theme, 5.0, Color("f7f5f0"))
	panes.mail = p
	for row in [["From", "", 5], ["To", "you", 18], ["Subject", "(no subject)", 31]]:
		_words(p, row[0], 9, Vector2(8, row[2]), Color("8c8398"))
		_words(p, row[1], 9, Vector2(52, row[2]))
	var rule := ColorRect.new()
	rule.color = Color("d5cfda")
	rule.position = Vector2(8, 47)
	rule.size = Vector2(244, 1)
	p.page.add_child(rule)
	if not second:
		_words(p, "IT'S NOT TOO LATE.\nTURN BACK NOW.", 21, Vector2(14, 62))
	else:
		_words(p, "1 picture", 9, Vector2(180, 31), Color("8c8398"))
		var shot := TextureRect.new()
		shot.position = Vector2(50, 54)
		shot.size = Vector2(160, 90)
		shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shot.texture = picture.get_texture()
		p.page.add_child(shot)
	return p

func _draw_wall() -> void:
	for i in 24:
		var u := i / 23.0
		wall.draw_rect(Rect2(-40, -20 + i * 17, 720, 18), Color("2b3352").lerp(Color("a3667a"), pow(u, 1.5)).darkened(0.12))
	var far := PackedVector2Array([Vector2(-40, 400)])
	var near := PackedVector2Array([Vector2(-40, 400)])
	for x in range(-40, 681, 10):
		far.append(Vector2(x, 262 + 17 * sin(x * 0.013) + 7 * sin(x * 0.041 + 1.0)))
		near.append(Vector2(x, 302 + 13 * sin(x * 0.011 + 2.0) + 5 * sin(x * 0.05)))
	far.append(Vector2(680, 400))
	near.append(Vector2(680, 400))
	wall.draw_colored_polygon(far, Color("4d3a58"))
	wall.draw_colored_polygon(near, Color("33283f"))
	var font: Font = m.theme.default_font if m.theme and m.theme.default_font else ThemeDB.fallback_font
	for i in 3:
		var p: Vector2 = Vector2(600, 246 + i * 33) + icons[i]
		wall.draw_rect(Rect2(p + Vector2(-9, -5), Vector2(8, 4)), Color("c79a5c"))
		wall.draw_rect(Rect2(p + Vector2(-9, -3), Vector2(19, 13)), [Color("e0b673"), Color("e0b673"), Color("8e93a8")][i])
		wall.draw_string(font, p + Vector2(-20, 20), ["Letters", "Photos", "Bin"][i], HORIZONTAL_ALIGNMENT_CENTER, 41, 8, Color("f4eef4"))
	wall.draw_rect(Rect2(-40, 343, 720, 40), Color("221c2c"))
	for i in 4:
		wall.draw_rect(Rect2(8 + i * 20, 346, 14, 11), [Color("e6dfe9"), Color("f7a8c4"), Color("e0b673"), Color("b48ac8")][i])
	var now := Time.get_time_dict_from_system()
	wall.draw_string(font, Vector2(598, 355), "%02d:%02d" % [now.hour, now.minute], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("f4eef4"))

func _build_toast() -> void:
	toast = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("f7f5f0")
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(6)
	sb.shadow_size = 5
	sb.shadow_color = Color(0, 0, 0, 0.35)
	toast.add_theme_stylebox_override("panel", sb)
	toast.custom_minimum_size = Vector2(156, 36)
	root.add_child(toast)
	toast_text = Label.new()
	toast_text.add_theme_font_size_override("font_size", 16)
	toast_text.add_theme_color_override("font_color", INK)
	toast.add_child(toast_text)
	toast.mouse_filter = Control.MOUSE_FILTER_STOP
	toast.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			clicked = true)

func _notify(words: String, kind: String) -> void:
	clicked = false
	toast_text.text = words
	toast.size = Vector2(156, 36)
	glide("toast", 1.0, 0.35)
	noise(kind, -9.0)

# ---------- before it starts ----------

func _ask() -> void:
	card = PanelContainer.new()
	card.position = Vector2(110, 52)
	card.custom_minimum_size = Vector2(420, 0)
	card.z_index = 40
	root.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	card.add_child(col)
	for line_of in [["THE WARNING EMAIL", 18], ["About two minutes. Contains distorted voices, violent movement, shaking, and one sudden face with a loud sound.\nThe Reduced version has no sudden face, no shaking and softer voices.", 13], ["The desktop you will see is a drawing. Your own files, mail and programs are never read or touched. Esc pauses at any time.", 13]]:
		var l := Label.new()
		l.text = line_of[0]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(396, 0)
		l.add_theme_font_size_override("font_size", line_of[1])
		col.add_child(l)
	col.add_child(_volume())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	col.add_child(row)
	for b in [["Full", "full"], ["Reduced", "reduced"], ["Not now", "no"]]:
		if b[1] == "full" and soft:
			continue                     # flashes are off, or F9 asked for the gentle one
		var k: Button = m._mk_btn(b[0], _choose.bind(b[1]))
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(k)

func _choose(what: String) -> void:
	if chosen:
		return
	if what == "no":
		finish("left")
		return
	soft = what == "reduced"
	chosen = true
	card.queue_free()

func _volume() -> Control:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.text = "Scene volume"
	l.add_theme_font_size_override("font_size", 16)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = loud
	s.custom_minimum_size = Vector2(160, 18)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(_set_loud)
	row.add_child(s)
	volume_bars.append(s)
	return row

func _set_loud(x: float) -> void:
	loud = x
	for s in volume_bars:
		if is_instance_valid(s):
			s.set_value_no_signal(x)
	for p in players:
		if is_instance_valid(p):
			p.volume_db = float(p.get_meta("db", -12.0)) + linear_to_db(maxf(m.sfx.sfx_vol * loud, 0.0001))

func _build_pause() -> void:
	super()
	var v_row := _volume()
	v_row.position = Vector2(200, 226)
	v_row.size = Vector2(240, 24)
	for c in v_row.get_children():
		if c is Label:
			c.add_theme_color_override("font_color", Color("f4eef4"))
	pause_box.add_child(v_row)

## One of this scene's own sounds, at the loudness chosen for it.
func noise(id: String, db := -10.0, pitch := 1.0, loop := false) -> AudioStreamPlayer:
	if not paths.has(id):
		paths[id] = load("res://audio/email/%s.wav" % id)
		if loop and paths[id] is AudioStreamWAV:
			paths[id] = paths[id].duplicate()
			paths[id].loop_mode = AudioStreamWAV.LOOP_FORWARD
			paths[id].loop_end = int(paths[id].get_length() * paths[id].mix_rate)
	var p := sound(paths[id], db, pitch)
	p.set_meta("db", db)
	p.volume_db = db + linear_to_db(maxf(m.sfx.sfx_vol * loud, 0.0001))
	return p

# ---------- helpers for a body ----------

func _hold_on(s: int, pane, local: Vector2, secs := 0.34, dir := Vector2.ZERO, over := true) -> void:
	stuck[s] = [pane, local]
	body.reach(s, pane.spot(local), secs, over, dir)
	get_tree().create_timer(0.0)
	_later(secs, func():
		noise("fingers%d" % (randi() % 3), -15.0, randf_range(0.92, 1.08))
		pane.hit(Vector2(0, 14), 0.06 * signf(local.x - pane.size.x * 0.5)))

func _later(secs: float, what: Callable) -> void:
	await wait(secs)
	if not over:
		what.call()

func _go(to: Vector2, pace := 78.0, limit := 9.0) -> void:
	stuck.clear()
	body.goal = to
	body.pace = pace
	var until := t + limit
	while not body.arrived() and t < until:
		await ticked
	body.goal = null
	body.lean(body.at, 46.0)

func _palm(s: int, p: Vector2, hard: float) -> void:
	if stuck.has(s):
		return
	noise("palm%d" % (randi() % 5), lerpf(-21.0, -12.0, hard) - (3.0 if under else 0.0), randf_range(0.9, 1.1) * (0.82 if under else 1.0) * (1.35 if s > 1 else 1.0))
	for k in panes:
		var w = panes[k]
		if w.torn or not w.rect().grow(6).has_point(p):
			continue
		var side: float = (p.x - w.home.x) / w.size.x * 2.0 - 1.0
		w.hit(Vector2(randf_range(-30, 30), -70.0) if under else Vector2(0, 26), (0.9 if under else 0.16) * side * (0.5 if soft else 1.0))
		if under and randf() < 0.6:
			noise("creak%d" % (randi() % 3), -17.0, randf_range(0.9, 1.1))
	for i in 3:
		if p.distance_to(Vector2(600, 246 + i * 33)) < 70.0:
			icon_v[i] += Vector2(randf_range(-60, 60), -90)

func _fall_to(y: float) -> void:
	body.let_go(0)
	body.let_go(1)
	stuck.clear()
	body.loose = true
	falling = true
	var until := t + 2.0
	while body.at.y < y and t < until:
		await ticked
	falling = false
	body.loose = false
	body.vel *= 0.25
	body.lean(Vector2(body.at.x, y), 70.0)
	noise("drop", -8.0)
	_shake(3.0)

func _shake(much: float) -> void:
	if not soft:
		jolt = maxf(jolt, much)

## Both hands in the top edge, either side of where it will give. It doesn't give at once.
func _tear(pane, steps: Array, seam: float, quick := 1.0) -> void:
	pane.mat.set_shader_parameter("seam", seam)
	var x: float = pane.size.x * seam
	_hold_on(0, pane, Vector2(x - 26, 0), 0.30 * quick, Vector2(0.12, 1))
	_hold_on(1, pane, Vector2(x + 26, 0), 0.40 * quick, Vector2(-0.12, 1))
	body.lean(pane.home + Vector2(x, -17), 60.0)
	watch = pane.home + Vector2(x, 20)
	await wait(0.62 * quick)
	var n := 0
	for to in steps:
		# Gather, then pull: shoulders first, then the hands come apart.
		glide("strain", 1.0, 0.25 * quick)
		glide("jaw", 0.22, 0.2)
		glide("squint", 0.8, 0.2)
		body.lean(pane.home + Vector2(x, -23 + pane.size.y * 0.35 * pane.tear), 70.0)
		noise("effort%d" % (n % 3), -11.0, randf_range(0.94, 1.06))
		noise("creak%d" % (n % 3), -11.0)
		await wait(0.42 * quick)
		var last: bool = n == steps.size() - 1
		if last:
			noise("growl" if soft else "cry", -9.0)
			glide("jaw", 0.75, 0.15)
		noise("tear%d" % clampi(2 - n if not last else 0, 0, 2), -8.0, 1.0 if not last else 1.15)
		_shake(1.6 + 2.0 * float(last))
		var took: float = (0.55 if not last else 0.8) * quick
		var from: float = pane.tear
		var was: float = pane.open
		var start := t
		while t < start + took:
			var u := (t - start) / took
			# Fibre by fibre: it runs, catches, runs.
			var e := clampf(u + 0.05 * sin(u * 34.0), 0.0, 1.0)
			pane.tear = lerpf(from, to, e)
			pane.open = lerpf(was, 0.10 + 0.55 * minf(to, 1.0), e * e)
			_spread(pane, x)
			body.lean(pane.home + Vector2(x, -17 + pane.size.y * 0.42 * pane.tear), 50.0)
			pane.hit(Vector2(randf_range(-9, 9), 5), randf_range(-0.05, 0.05))
			await ticked
		n += 1
		if not last:
			glide("strain", 0.3, 0.2)
			glide("jaw", 0.1, 0.2)
			await wait(0.30 * quick)
	stuck.clear()
	pane.part_ways()
	_shake(4.0)
	# The arms have been pulling on something that isn't there any more.
	body.reach(0, body.at + Vector2(-44, -6), 0.16, false, Vector2(-1, -0.2), 0.75)
	body.reach(1, body.at + Vector2(44, -6), 0.16, false, Vector2(1, -0.2), 0.75)
	glide("strain", 0.0, 0.3)
	glide("jaw", 0.0, 0.4)
	glide("squint", 0.0, 0.4)
	_later(0.5, func(): noise("land%d" % (randi() % 3), -12.0))
	_later(0.75, func(): noise("land%d" % (randi() % 3), -15.0))
	await wait(0.22)

func _spread(pane, x: float) -> void:
	var apart: float = pane.open * pane.tear * pane.size.y * 0.34
	stuck[0] = [pane, Vector2(x - 26 - apart * 0.75, 0)]
	stuck[1] = [pane, Vector2(x + 26 + apart * 0.75, 0)]

# ---------- the scene ----------

func _story() -> void:
	_ask()
	while not chosen:
		await ticked
	await wait(1.6)
	music(0.5, 2.0)
	_notify("Mail\n1 new message", "mail")
	idle = false                                  # whatever she was doing, she stops in the middle of it
	await wait(0.25)
	watch = Vector2(1, 0.45)
	glide("smile", 0.2, 0.5)
	glide("lids", 1.1, 0.15)
	glide("eyes", 0.55, 2.0)
	await wait(1.3)
	watch = "you"
	pip.blink()
	await wait(0.7)
	watch = Vector2(1, 0.45)
	await say("Oh. That isn't one of mine.", 0.9)
	watch = "you"
	glide("smile", 0.7, 0.4)
	glide("lids", 1.0, 0.4)
	await say("You stay there. I'll get it.", 0.8)
	hush()
	music(0.0, 5.0)
	fan = noise("fan", -30.0, 1.0, true)
	# Back from the screen, and there is something round it.
	glide("desk", 1.0, 0.4)
	glide("zoom", 1.62, 3.6)
	glide("x", 178.0, 3.6)
	glide("y", 112.0, 3.6)
	await wait(1.5)
	await _climb_out()
	await _along()
	await _underneath()
	await _read()
	await _rip_mail()
	await _rip_the_rest()
	await _home_again()
	await _second()
	await _back()
	finish()

func _climb_out() -> void:
	var g = panes.game
	noise("drag0", -17.0, 0.7)
	watch = Vector2(52, 20)
	glide("arms", 1.0, 1.5)
	await wait(0.5)
	_hold_on(1, g, Vector2(54, 0), 0.85, Vector2(0.1, -1))
	await wait(1.05)
	watch = Vector2(30, 24)
	_hold_on(0, g, Vector2(0, 2), 0.70, Vector2(-0.1, -1))
	await wait(0.95)
	# Once, and it isn't enough.
	glide("strain", 0.7, 0.4)
	glide("squint", 0.6, 0.3)
	noise("effort0", -12.0)
	noise("creak0", -14.0)
	body.lean(home_desk + Vector2(0, -15), 60.0)
	g.load = Vector2(-0.5, 0.9)
	await wait(0.62)
	body.lean(home_desk + Vector2(0, -5), 30.0)
	glide("strain", 0.2, 0.3)
	await wait(0.55)
	noise("effort1", -11.0)
	noise("creak1", -12.0)
	glide("strain", 1.0, 0.2)
	glide("jaw", 0.2, 0.2)
	glide("r", 23.0, 1.4)
	g.load = Vector2(-0.8, 1.7)
	body.lean(Vector2(home_desk.x, 37), 80.0)
	await wait(0.75)
	out = true
	glide("y", 92.0, 1.0)
	# One hand at a time comes off the edge and goes down flat in front of her.
	stuck.erase(1)
	body.reach(1, Vector2(86, 13), 0.36, false, Vector2(0.5, -1))
	await wait(0.40)
	body.lean(Vector2(home_desk.x + 3, 22), 70.0)
	noise("drag1", -14.0)
	stuck.erase(0)
	body.reach(0, Vector2(20, 12), 0.36, false, Vector2(-0.2, -1))
	await wait(0.5)
	body.lean(Vector2(home_desk.x + 6, 15), 60.0)
	glide("strain", 0.0, 0.4)
	glide("jaw", 0.0, 0.4)
	glide("squint", 0.0, 0.4)
	noise("effort2", -14.0)
	await wait(0.7)
	watch = "you"
	glide("smile", 0.6, 0.5)
	await say("Don't look at the arms.", 0.9)
	hush()

func _along() -> void:
	var g = panes.game
	glide("zoom", 1.75, 3.0)
	glide("x", 250.0, 3.6)
	glide("y", 86.0, 3.0)
	watch = Vector2(330, 20)
	await _go(Vector2(292, 17), 92.0)
	await wait(0.25)
	watch = Vector2(340, 240)                      # it's further down than it looked
	glide("lids", 1.15, 0.2)
	await wait(0.55)
	_hold_on(0, g, Vector2(302, 12), 0.30, Vector2(-1, 0.2))
	await wait(0.34)
	_hold_on(1, g, Vector2(302, 34), 0.30, Vector2(-1, 0.1))
	await wait(0.3)
	g.load = Vector2(1.0, 2.0)
	noise("creak2", -11.0)
	body.loose = true
	body.lean(Vector2(341, 74), 26.0)
	glide("strain", 0.6, 0.4)
	await wait(0.9)
	stuck.erase(1)
	body.let_go(1)
	noise("gasp", -11.0)
	g.hit(Vector2(0, 60), 0.5)
	body.lean(Vector2(349, 78), 15.0)
	glide("zoom", 1.5, 1.6)
	glide("x", 320.0, 1.4)
	glide("y", 200.0, 1.4)
	await wait(0.95)
	noise("fingers0", -12.0)
	g.load = Vector2.ZERO
	g.hit(Vector2(0, -90), -0.8)
	glide("strain", 0.0, 0.1)
	await _fall_to(MUSIC.position.y - 13.0)
	panes.music.hit(Vector2(0, 190), 0.7)
	glide("lids", 1.0, 0.5)
	noise("rattle", -13.0)
	body.reach(0, body.at + Vector2(-40, 16), 0.12)
	body.reach(1, body.at + Vector2(40, 16), 0.12)
	await wait(0.8)

## Behind the player, under the list, and out on the other side. The windows ride over her back.
func _underneath() -> void:
	watch = null
	for k in ["music", "notes"]:
		panes[k].reparent(desk_front, false)
	under = true
	noise("drag2", -13.0)
	glide("zoom", 1.7, 2.0)
	glide("x", 270.0, 2.6)
	glide("y", 252.0, 2.0)
	await _go(Vector2(338, 284), 70.0, 4.0)
	await _go(Vector2(196, 280), 98.0, 6.0)
	noise("pant", -17.0)
	await wait(0.7)                                  # the lump stops, and breathes
	await _go(Vector2(300, 298), 120.0, 4.0)
	glide("x", 400.0, 2.0)
	await _go(Vector2(462, 284), 130.0, 5.0)
	under = false
	for k in ["music", "notes"]:
		panes[k].reparent(desk_back, false)
		panes[k].under([])
	noise("effort2", -14.0)
	watch = "you"
	pip.blink()
	glide("smile", 0.8, 0.4)
	await wait(0.6)

func _read() -> void:
	glide("zoom", 1.5, 1.8)
	glide("x", 440.0, 1.8)
	glide("y", 178.0, 1.8)
	var there := Vector2(557, 85)                   # where the notice will be when the view has settled
	watch = there
	await _go(there + Vector2(-34, 44), 110.0)
	there = body.view.affine_inverse() * Vector2(496, 40)
	there = body.shoulder(1) + (there - body.shoulder(1)).limit_length(52.0 * body.size)
	watch = there
	body.reach(1, there, 0.22, false, Vector2(0.4, -1))
	await wait(0.24)
	glide("toast", 0.0, 0.2)
	noise("click", -10.0)
	var p = _mail()
	set_now("mail", 0.0)
	glide("mail", 1.0, 0.32)
	body.let_go(1)
	await wait(0.3)
	await _go(Vector2(372, 246), 120.0, 5.0)
	body.reach(0, Vector2(352, 254), 0.25)
	body.reach(1, Vector2(392, 238), 0.25)
	reading = true
	await wait(2.3)
	glide("smile", 0.0, 1.6)
	glide("eyes", 1.0, 2.0)
	glide("brow", 0.7, 2.0)
	await wait(1.7)
	reading = false
	watch = Vector2(500, 150)
	glide("lids", 1.2, 0.6)
	glide("pupil", 0.15, 1.0)
	noise("gasp", -13.0, 0.85)
	await wait(1.2)
	await say("No.", 1.0, 0.86)
	watch = "you"
	await wait(0.5)
	await say("Did you read it?", 1.3, 0.82, 0.8)
	hush()
	await wait(0.7)
	p.hit(Vector2.ZERO)

func _rip_mail() -> void:
	watch = Vector2(480, 60)
	glide("smile", -0.5, 0.4)
	glide("brow", -0.9, 0.5)
	noise("growl", -10.0 if not soft else -18.0)
	glide("jaw", 0.35, 0.3)
	await _go(Vector2(440, 160), 190.0, 3.0)
	glide("jaw", 0.0, 0.3)
	glide("y", 120.0, 1.0)
	await _go(Vector2(483, 50), 190.0, 3.0)
	glide("zoom", 1.85, 1.2)
	glide("x", 483.0, 1.2)
	glide("y", 112.0, 1.2)
	await _tear(panes.mail, [0.16, 0.42, 0.72, 1.15], 0.5)
	watch = "you"
	glide("zoom", 1.6, 0.9)
	glide("x", 440.0, 0.9)
	glide("y", 264.0, 0.9)
	await _fall_to(314.0)
	body.reach(0, body.at + Vector2(-40, 16), 0.14)
	body.reach(1, body.at + Vector2(40, 16), 0.14)
	noise("pant", -13.0)
	await wait(2.4)
	glide("brow", 0.2, 0.8)
	glide("smile", 0.5, 0.8)
	await say("There. All gone.", 0.9, 0.95)
	hush()

## It comes back, in the list, and in the name of a song.
func _rip_the_rest() -> void:
	noise("mail_wrong", -10.0)
	panes.notes.get_meta("words").text = "milk\nbulbs, the small ones\nTURN BACK NOW."
	panes.notes.hit(Vector2(0, -40), 0.2)
	glide("zoom", 1.55, 1.0)
	glide("x", 270.0, 1.0)
	glide("y", 256.0, 1.0)
	await wait(0.35)
	watch = NOTES.position + Vector2(60, 60)
	glide("smile", -0.6, 0.15)
	glide("lids", 1.2, 0.12)
	await wait(0.75)
	noise("snarl", -9.0 if not soft else -17.0)
	glide("brow", -1.0, 0.2)
	await _go(NOTES.position + Vector2(96, -14), 250.0, 3.0)
	await _tear(panes.notes, [0.5, 1.15], 0.55, 0.62)
	noise("mail_wrong", -10.0, 0.94)
	panes.music.get_meta("words").text = "Turn Back Now"
	watch = MUSIC.position + Vector2(50, 25)
	await wait(0.45)
	noise("no", -9.0 if not soft else -17.0)
	glide("jaw", 0.5, 0.15)
	await _go(MUSIC.position + Vector2(74, -14), 270.0, 3.0)
	await _tear(panes.music, [1.15], 0.46, 0.55)
	await _fall_to(318.0)
	body.reach(0, body.at + Vector2(-40, 16), 0.14)
	body.reach(1, body.at + Vector2(40, 16), 0.14)
	noise("pant", -12.0)
	await wait(3.2)
	# And then she remembers she isn't alone.
	watch = "you"
	glide("lids", 1.1, 0.2)
	glide("brow", 0.9, 1.2)
	await wait(1.4)
	glide("smile", 0.5, 1.2)
	glide("pupil", 0.5, 2.0)
	noise("whimper", -17.0)
	await wait(1.2)
	await say("Sorry. That was a lot.", 1.2, 0.97, 0.85)
	await say("It was only junk.", 1.0)
	hush()

func _home_again() -> void:
	var g = panes.game
	watch = g.home + Vector2(290, 150)
	glide("zoom", 1.55, 3.0)
	glide("x", 262.0, 3.0)
	glide("y", 150.0, 3.0)
	await _go(Vector2(344, 178), 105.0, 4.0)
	_hold_on(0, g, Vector2(302, 120), 0.30, Vector2(-1, 0.1))
	await wait(0.25)
	_hold_on(1, g, Vector2(302, 146), 0.30, Vector2(-1, 0.1))
	await wait(0.4)
	g.load = Vector2(0.6, 1.1)
	noise("effort0", -14.0)
	body.lean(Vector2(318, 160), 60.0)
	await wait(0.45)
	body.lean(Vector2(294, 152), 70.0)
	noise("drag1", -16.0)
	glide("r", 31.0 / FULL, 1.0)
	await wait(0.55)
	g.load = Vector2.ZERO
	out = false
	watch = home_desk
	await _go(home_desk + Vector2(5, 3), 120.0, 6.0)
	body.let_go(0)
	body.let_go(1)
	body.lean(home_desk, 40.0)
	glide("arms", 0.0, 1.2)
	glide("eyes", 0.4, 2.0)
	noise("drag0", -20.0, 0.8)
	watch = "you"
	glide("smile", 0.8, 0.8)
	glide("brow", 0.2, 0.8)
	glide("zoom", 1.75, 3.0)
	glide("x", 178.0, 3.0)
	glide("y", 126.0, 3.0)
	await wait(1.4)
	await say("Now. Where were we?", 0.8)
	hush()
	await wait(1.0)

func _second() -> void:
	# The picture: this desktop, this second. Except for one thing.
	await _photograph()
	_notify("Mail\n1 new message", "mail_wrong")
	watch = Vector2(1, 0.45)
	glide("smile", 0.0, 0.4)
	glide("eyes", 0.8, 1.5)
	glide("zoom", 1.2, 2.4)
	glide("x", 300.0, 2.4)
	glide("y", 168.0, 2.4)
	await wait(1.2)
	watch = "you"
	glide("brow", 0.8, 0.6)
	await say("Leave it.", 0.8, 0.9, 0.8)
	toast_text.text = "Mail\nClick to open"
	var until := t + 9.0
	while not clicked and t < until:
		await ticked
	result.opened = clicked
	hush()
	noise("click", -10.0)
	glide("toast", 0.0, 0.2)
	_mail(true)
	picture.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	set_now("mail", 0.0)
	glide("mail", 1.0, 0.32)
	var low := noise("under", -13.0 if not soft else -22.0)
	create_tween().tween_property(fan, "volume_db", -60.0, 2.5)
	watch = Vector2(480, 150)
	await wait(1.4)
	# Closer, until the picture is all there is.
	var mid := MAIL.position + Vector2(1 + 50 + 80, 15 + 54 + 45)
	glide("zoom", 4.0, 3.8)
	glide("x", mid.x, 3.4)
	glide("y", mid.y, 3.4)
	glide("o_y", 196.0, 4.2)                        # somebody is sitting in front of it
	await wait(3.6)
	glide("pic", 1.0, 0.3)
	await wait(0.9)
	glide("o_eyes", 1.0, 0.2)
	glide("o_lids", 1.12, 1.3)
	await wait(1.0)
	await say("That isn't me.", 0.7, 0.96, 0.8)
	hush()
	if soft:
		glide("o_lamp", 0.5, 1.5)
		noise("face_soft", -12.0)
		await wait(1.8)
		glide("black", 1.0, 0.9)
		await wait(1.2)
	else:
		if is_instance_valid(low):
			low.stop()
		await wait(0.42)                              # nothing at all, for just too long
		var scream := noise("face", -3.0)
		var hit := sound(preload("res://audio/shock/grab.wav"), 1.0, 1.0)   # what the chest feels under it
		hit.volume_db = 1.0 + linear_to_db(maxf(m.sfx.sfx_vol * loud, 0.0001))
		scare.go()
		set_now("o_lamp", 0.0)
		jolt = 9.0
		while not scare.done:
			await ticked
		set_now("black", 1.0)
		scare.stop()
		if is_instance_valid(scream):
			scream.stop()                             # cut off with the picture
		if is_instance_valid(hit):
			hit.stop()
		await wait(0.75)
	# Nothing was ever torn.
	set_now("pic", 0.0)
	picture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	jolt = 0.0

func _photograph() -> void:
	if DisplayServer.get_name() == "headless":
		return
	pip.hide()
	body.hide()
	toast.hide()
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	pip.show()
	body.show()
	toast.show()
	if im:
		picture_shot.texture = ImageTexture.create_from_image(im)

func _back() -> void:
	if panes.has("mail"):
		panes.mail.queue_free()
		panes.erase("mail")
	_windows()
	body.place(home_desk)
	for k in {"zoom": 1.5, "x": 190.0, "y": 130.0, "eyes": 0.0, "brow": 0.0, "smile": 0.5, "lids": 1.0, "pupil": 0.5, "r": 31.0 / FULL, "arms": 0.0}:
		set_now(k, {"zoom": 1.5, "x": 190.0, "y": 130.0, "eyes": 0.0, "brow": 0.0, "smile": 0.5, "lids": 1.0, "pupil": 0.5, "r": 31.0 / FULL, "arms": 0.0}[k])
	watch = null
	idle = true
	glide("black", 0.0, 0.9)
	music(1.0, 3.5)
	await wait(0.7)
	var mid := GAME.position + Vector2(151, 15 + 84.375)
	glide("zoom", FULL, 1.9)
	glide("x", mid.x, 1.9)
	glide("y", mid.y, 1.9)
	await wait(1.95)
	glide("desk", 0.0, 0.25)
	await wait(0.3)
	result.line = "Hm? Nobody wrote to us. Your roll!"

# ---------- every frame ----------

func _frame(dt: float) -> void:
	jolt = maxf(0.0, jolt - dt * 9.0)
	scare.step(dt)
	var shaken := Vector2(sin(t * 91.0), sin(t * 77.0 + 1.0)) * jolt * (0.0 if soft else 1.0)
	var z: float = v.zoom
	var view := Transform2D(0.0, Vector2(z, z), 0.0, Vector2(320, 180) - Vector2(v.x, v.y) * z + shaken)
	body.view = view
	for d in [desk_back, desk_front]:
		d.transform = view
		d.modulate.a = v.desk
	body.modulate.a = 1.0
	if falling:
		body.vel.y += 640.0 * dt
		body.want = body.at + Vector2(0, 40)
		body.grip = 0.5
	for s in stuck:
		var h: Dictionary = body.hands[s]
		var p: Vector2 = stuck[s][0].spot(stuck[s][1])
		if h.u >= 1.0:
			h.at = p
		h.to = p
	body.size = v.r / 18.0
	body.arms = v.arms
	body.strain = v.strain * (0.4 if soft else 1.0)
	if panes.has("game") and out and body.goal != null and body.at.y < 40.0 and body.at.x < 330.0:
		panes.game.load = Vector2((body.at.x - 175.0) / 151.0, 1.2)
	var bob := Vector2(0, round(sin(t * 2.6) * 2.0) / FULL) if idle else Vector2.ZERO
	if idle:
		body.at = home_desk + bob
		body.want = body.at
	pip.r = v.r * z
	pip.cell = clampf(lerpf(1.0, 2.0, (z - 1.62) / (FULL - 1.62)), 1.0, 2.0) if v.desk > 0.5 else 2.0
	for k in ["real", "eyes", "smile", "brow", "lids", "pupil", "jaw", "squint"]:
		pip.set(k, v[k])
	_eyes()
	body.step(dt, mouth)
	for k in panes:
		var w = panes[k]
		if w.get_parent() == desk_front:
			w.under([body.at, body.spine[1], body.hands[body._last].at], 1.0 if under else 0.0)
		w.step(dt)
		if k == "mail" and not w.torn:
			w.scale = Vector2.ONE * lerpf(0.82, 1.0, v.mail)
			w.modulate.a = v.mail
	if panes.has("music"):
		panes.music.get_meta("bars").queue_redraw()
	for i in 3:
		icon_v[i] += (-icons[i] * 190.0 - icon_v[i] * 8.0) * minf(dt, 0.033)
		icons[i] += icon_v[i] * minf(dt, 0.033)
	if v.desk > 0.0:
		wall.queue_redraw()
	toast.position = Vector2(lerpf(650.0, 474.0, v.toast), 12)
	black.modulate.a = v.black
	full_picture.modulate.a = v.pic
	other.at = Vector2(320 + 3.0 * sin(t * 0.7), v.o_y) + shaken * 0.8
	other.r = v.o_r
	other.cell = lerpf(2.0, 0.5, v.o_real)
	other.eyes = v.o_eyes
	other.real = v.o_real
	other.lids = v.o_lids
	other.smile = lerpf(0.0, -0.6, v.o_jaw)
	other.jaw = v.o_jaw
	other.stretch = v.o_jaw
	other.pupil = 0.08
	other.lamp = v.o_lamp
	if picture.render_target_update_mode == SubViewport.UPDATE_ALWAYS:
		other.step(dt)

func _eyes() -> void:
	if reading:
		# Along a line in three or four jumps, back, and the next one. Then again, slower.
		var u := fposmod(t * 0.55, 1.0)
		var row := int(t * 0.55) % 2
		pip.look = Vector2(0.15 + 0.75 * floorf(u * 4.0) / 3.0, 0.75 - 0.22 * row)
	elif watch == null:
		pip.look = Vector2.ZERO
	elif watch is String:
		pip.look = pip.towards(Vector2(320, 200)) * 0.25
	elif watch.length() < 2.0:
		pip.look = watch
	else:
		pip.look = pip.towards(body.view * (watch as Vector2)) * 0.95

func _key(code: int) -> void:
	if code in [KEY_E, KEY_ENTER, KEY_SPACE]:
		clicked = true

func _ready() -> void:
	# The table as it is, without Pip, for the window that will be drawn round it.
	m.pip_rect.self_modulate.a = 0.0
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		if im:
			table_shot = ImageTexture.create_from_image(im)
	super()

func _restore() -> void:
	return_pip()
