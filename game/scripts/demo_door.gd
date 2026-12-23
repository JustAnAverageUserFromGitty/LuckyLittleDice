extends "res://scripts/friend_end.gd"
## The end of the demo: Next does not go down, because Pip's hand is on it.
const LINES := ["You can't go in there yet.", "Not yet.", "I said not yet."]    # Proposed, after the user's own words
var button: Button
var cover := Button.new()
var hand: Array
var pushes := 0
var spot := Vector2.ZERO
var card: Control
var resting := false

func hold(main_, next: Button) -> void:
	m = main_
	button = next
	layer = m.morph.layer.layer
	face.hide()
	add_child(ground)
	hand = _hand(1.)
	hand[0].z_index = 3
	cover.flat = true
	cover.focus_mode = Control.FOCUS_NONE
	for q in ["normal", "hover", "pressed", "focus"]: cover.add_theme_stylebox_override(q, StyleBoxEmpty.new())
	cover.button_down.connect(press_next)
	add_child(cover)
	hand[0].hide()
	for k in 3: await get_tree().process_frame     # the shop is laid out first
	hand[0].show()
	hand[1].show()
	_find()
	_go(hand, spot+Vector2(-14, -30), _way(), "reach")
	await _w(1.2)
	if card: return
	_go(hand, spot, _way(), "flat", 1.)
	resting = true
	await _w(.35)
	_sound("res://audio/goodbye/felt.wav", -14.)

func _find() -> void:
	var r: Rect2 = button.get_global_rect()
	cover.position = r.position
	cover.size = r.size
	at = r.get_center()
	spot = at+Vector2(-4, -7)

func press_next() -> void:
	if card or not resting or pushes >= 3 or hand[3].distance_to(spot) > 14.: return
	pushes += 1
	# It gives by nothing at all. The hand takes the push, and pushes back.
	_sound("res://audio/goodbye/felt.wav", -7.-pushes, .8)
	_sound("res://audio/killed/press.wav", -19.+3*pushes, .9)
	hand[5] += Vector2(0, -52)
	var x := button.position
	var shake_ := create_tween()
	for k in 5: shake_.tween_property(button, "position", x+Vector2([1., -1., .7, -.5, 0.][k], 0), .03)
	_pip(LINES[pushes-1])
	if pushes < 3: return
	await _w(1.5)
	hand[8] = "grab"
	await _w(1.2)
	finish()

func finish() -> void:
	if card: return
	card = Control.new()
	card.size = Vector2(640, 360)
	card.z_index = 20
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(card)
	var black := ColorRect.new()
	black.color = Color(0, 0, 0, 0)
	black.size = card.size
	card.add_child(black)
	var t := create_tween()
	t.tween_property(black, "color:a", 1., 2.2)
	t.parallel().tween_method(func(v): m.sfx.mix_change(v), 1., .0, 2.2)
	await t.finished
	hand[0].hide()
	await _w(1.)
	var line := Label.new()
	line.text = "Demo finishes here"
	line.theme = m.theme
	line.add_theme_font_size_override("font_size", 32)
	line.add_theme_color_override("font_color", Color("f3e9e4"))
	line.size = Vector2(640, 40)
	line.position = Vector2(0, 142)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.modulate.a = 0.
	card.add_child(line)
	create_tween().tween_property(line, "modulate:a", 1., 1.4)
	await _w(2.)
	var row := HBoxContainer.new()
	row.theme = m.theme
	row.position = Vector2(200, 222)
	row.size = Vector2(240, 34)
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)
	for q in [["Main menu", _menu], ["Quit", _quit]]:
		var b: Button = m._mk_btn(q[0], q[1], false)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	row.modulate.a = 0.
	create_tween().tween_property(row, "modulate:a", 1., .6)

func _menu() -> void:
	m.quit_to_menu()      # shuts this too (demo.shut_door)

func _quit() -> void:
	m.quit_to_menu()
	get_tree().quit()

func go_away() -> void:
	m.sfx.mix_change(1.)
	queue_free()

func _process(dt: float) -> void:
	if resting and card == null:
		_find()
		hand[4] = spot
	if button and is_instance_valid(button): cover.visible = button.is_visible_in_tree() and card == null
	super(dt)
