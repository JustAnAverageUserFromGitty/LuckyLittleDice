extends Control
## A speech bubble in front of everything, for scenes that darken the table behind it (friend_end.gd, demo_door.gd). Asked for by the user
## on 2026-12-23: what somebody says there has to be easy to read. say() types it; "" takes it away.
const PAPER := Color("fff8f0")
const LINE := Color("3d2a40")
var words := Label.new()
var mouth := Vector2.ZERO          # who is talking: the tail points there
var room := Rect2(6, 6, 628, 348)  # it never leaves this
var below := true                  # under the speaker, or over
var wide := 250.
var fixed := Rect2()               # always here instead (Pip has a place of its own)
var shown := 0.
var typed := 0.
var box := Rect2()
var tick := Callable()             # called every few letters
var pace := 34.

func _init(theme_: Theme = null, big := 20) -> void:
	theme = theme_
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 360)
	z_index = 12
	words.add_theme_font_size_override("font_size", big)
	words.add_theme_color_override("font_color", LINE)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(words)
	modulate.a = 0.

func say(line: String) -> void:
	if line == "":
		typed = -1.
		return
	words.text = line
	typed = 0.
	words.visible_characters = 0
	var font := words.get_theme_font("font")
	var big := words.get_theme_font_size("font_size")
	var most := fixed.size.x-18. if fixed.has_area() else wide
	var w := minf(most, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x+4.)
	var count := func(at_most: float) -> int: return roundi(font.get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, at_most, big).y/font.get_height(big))
	var rows: int = count.call(w-1.)
	# No single word on a line of its own: as narrow as it goes with the same number of lines
	while rows > 1 and not fixed.has_area() and w > 80. and count.call(w-7.) == rows: w -= 6.
	words.custom_minimum_size = Vector2(w, 0)
	words.size = Vector2(w, 0)
	var s := Vector2(w, rows*(font.get_height(big)+words.get_theme_constant("line_spacing")))+Vector2(18, 10)
	if fixed.has_area(): box = Rect2(fixed.position, Vector2(fixed.size.x, maxf(s.y, fixed.size.y)))
	else:
		var p := Vector2(mouth.x-s.x*.5, mouth.y+15. if below else mouth.y-s.y-15.)
		box = Rect2(p.clamp(room.position, room.end-s), s)
	words.position = box.position+Vector2(9, 4)
	queue_redraw()

func _process(dt: float) -> void:
	shown = move_toward(shown, 1. if typed >= 0. else 0., dt/.12)
	modulate.a = shown
	if typed < 0. or words.visible_characters == -1: return
	var was := int(typed)
	typed += dt*pace
	words.visible_characters = int(typed)
	if int(typed)/3 != was/3 and tick.is_valid(): tick.call()
	if typed >= words.text.length(): words.visible_characters = -1

func _draw() -> void:
	if not box.has_area(): return
	var look := StyleBoxFlat.new()
	look.bg_color = PAPER
	look.border_color = LINE
	look.set_border_width_all(2)
	look.set_corner_radius_all(7)
	look.shadow_color = Color(0, 0, 0, .22)
	look.shadow_size = 3
	draw_style_box(look, box)
	# The tail: out of the edge that is nearest to whoever speaks
	var c := box.get_center()
	var a: Vector2
	var side: Vector2
	if mouth.x < box.position.x or mouth.x > box.end.x:
		a = Vector2(box.position.x+1. if mouth.x < c.x else box.end.x-1., clampf(mouth.y, box.position.y+14., box.end.y-14.))
		side = Vector2(0, 7)
	else:
		a = Vector2(clampf(mouth.x, box.position.x+16., box.end.x-16.), box.position.y+1. if mouth.y < c.y else box.end.y-1.)
		side = Vector2(7, 0)
	var to := a+(mouth-a).limit_length(12.)
	draw_colored_polygon(PackedVector2Array([a-side, to, a+side]), PAPER)
	draw_polyline(PackedVector2Array([a-side, to, a+side]), LINE, 2.)
	draw_line(a-side*.75, a+side*.75, PAPER, 3.)
