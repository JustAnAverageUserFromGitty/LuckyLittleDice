extends "res://scripts/friend_end.gd"
## The end of the demo (asked for by the user on 2026-12-23: an ominous statement and an uncomfortable ending, instead of a hand on the button).
## The last shop looks like every other. Next goes down and nothing happens. Then there is only Pip, closer all the time, and Pip is very calm.
## Nothing jumps out and nobody is hurt. Lines are Proposed. Esc, the menu and closing the window work all the way through.
const NEAR := 3.1                   # how close it gets
const PIP := Vector2(46, 46)        # the middle of Pip on the table
var button: Button
var cover := ColorRect.new()        # nothing on the table can be clicked any more
var edges := TextureRect.new()
var card: Control
var pressed_at := -1.
var close := 0.                     # 0..1 on the way to Pip
var said := 0
var thin: Tween
var after: Label

func hold(main_, next: Button) -> void:
	m = main_
	button = next
	layer = m.morph.layer.layer
	face.hide()
	cover.color = Color(0, 0, 0, 0)
	cover.size = Vector2(640, 360)
	cover.hide()
	add_child(cover)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([.0, .34, .62, 1.])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(.02, .0, .02, .86), Color(.02, .0, .02, 1.)])
	var round_ := GradientTexture2D.new()
	round_.gradient = g
	round_.fill = GradientTexture2D.FILL_RADIAL
	round_.fill_from = Vector2(.5, .5)
	round_.fill_to = Vector2(.5, 1.)
	round_.width = 256
	round_.height = 256
	edges.texture = round_
	edges.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	edges.size = Vector2(1500, 1500)
	edges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edges.modulate.a = 0.
	add_child(edges)
	pips = Speech.new(m.theme, 20)
	pips.wide = 400.
	pips.pace = 17.
	add_child(pips)
	# The song is a little quieter than it was, and then a little quieter than that.
	thin = create_tween()
	thin.tween_method(m.sfx.mix_change, 1., .4, 14.)

## What Pip says. It knows how often you threw: it was there every time.
func lines() -> Array:
	var n: int = maxi(1, int(m.hz.answers.get("demo_rolls", 0)))
	return [
		["You already pressed it.", 2.2],
		["You rolled %d time%s. I counted every one." % [n, "" if n == 1 else "s"], 2.8],
		["I know what your clicking sounds like now.", 3.0],
		["You can close the game. It's okay. Everybody does.", 3.0],
		["It doesn't get quiet in here when you do.", 3.6]]

func press_next() -> void:
	if pressed_at >= 0.: return
	pressed_at = t
	cover.show()
	m.busy = true
	button.disabled = true
	thin.kill()
	m.sfx.mix_change(0.)               # the click never comes, and the music isn't there any more
	_quiet()
	m.say("", "blank")
	await _w(3.2)
	for l in lines():
		m.pip_expr = "blank"
		pips.say(l[0])
		said += 1
		if said in [2, 4]: _sound("res://audio/breath/in%d.wav" % said, -27., .84)
		await _w(l[0].length()/pips.pace+l[1])
		if said in [2, 4]: _sound("res://audio/breath/out%d.wav" % said, -28., .84)
		pips.say("")
		await _w(1.1)
	# It says nothing for a while. It does not look away.
	await _w(2.6)
	finish()

func finish() -> void:
	if card: return
	m.hz.answers["demo_over"] = true   # opening this file again: demo.gd comes_back()
	m._save()
	card = Control.new()
	card.size = Vector2(640, 360)
	card.z_index = 20
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(card)
	var black := ColorRect.new()
	black.color = Color.BLACK          # not a fade: a light that goes out
	black.size = card.size
	card.add_child(black)
	pips.say("")
	_sound("res://audio/goodbye/switch.wav", -14., .8)
	await _w(3.)
	create_tween().tween_property(_line("Demo finishes here", 142, 32, Color("f3e9e4")), "modulate:a", 1., 1.4)
	await _w(2.2)
	var row := HBoxContainer.new()
	row.theme = m.theme
	row.position = Vector2(200, 252)
	row.size = Vector2(240, 34)
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)
	for q in [["Main menu", _menu], ["Quit", _quit]]:
		var b: Button = m._mk_btn(q[0], q[1], false)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	row.modulate.a = 0.
	create_tween().tween_property(row, "modulate:a", 1., .6)
	# Long enough to have read it and reached for the button.
	await _w(5.)
	after = _line("I don't.", 184, 20, Color("a9929b"))
	create_tween().tween_property(after, "modulate:a", 1., 3.)

func _line(text: String, y: float, big: int, colour: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.theme = m.theme
	l.add_theme_font_size_override("font_size", big)
	l.add_theme_color_override("font_color", colour)
	l.size = Vector2(640, 40)
	l.position = Vector2(0, y)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.modulate.a = 0.
	card.add_child(l)
	return l

func _shown() -> bool: return card != null or not _paused()

func _menu() -> void:
	m.quit_to_menu()      # shuts this too (demo.shut_door)

func _quit() -> void:
	m.quit_to_menu()
	get_tree().quit()

func go_away() -> void:
	thin.kill()
	m.sfx.mix_change(1.)
	m.stage.scale = Vector2.ONE
	m.stage.position = Vector2.ZERO
	if pressed_at >= 0.:
		m.busy = false
		button.disabled = false
	queue_free()

func _process(dt: float) -> void:
	super(dt)
	if not visible: return
	if pressed_at < 0. or card: return
	# So slow that you see it has happened, and never that it is happening.
	close = minf(1., close+dt/31.)
	var k := smoothstep(0., 1., clampf((close-.05)/.95, 0., 1.))
	if not m.menus.flashes_ok: k *= .4
	var s := lerpf(1., NEAR, k)
	var there := PIP.lerp(Vector2(320, 150), k)
	m.stage.scale = Vector2.ONE*s
	m.stage.position = there-PIP*s
	# In the end there is nothing left on the table but Pip.
	edges.size = Vector2.ONE*maxf(lerpf(1500., 700., k), 2.*(646.-there.x))
	edges.position = there-edges.size*.5
	edges.modulate.a = smoothstep(.02, .45, close)
	pips.mouth = there+Vector2(0, 35.*s)
