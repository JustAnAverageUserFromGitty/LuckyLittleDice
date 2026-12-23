extends Control
## Messages: the father's old phone. People, numbers and lines are in texts.gd. It took the place of the Pip Archive (the user, 2026-12-22).
## Everything is scripted and stays inside this panel: no message, number, command or search ever leaves the game.
## tab 0 = Records (the console the maker's log is read in, driven by meta.gd), tab 1 = messages.
const T := preload("res://scripts/texts.gd")
const SIDE := 196.
const BG := Color("111317")
const PANE := Color("191c22")
const LINE := Color("2a2f38")
var m
var host
var tab := 1
var who := "pip"
var terminal: Label
var input: LineEdit                 # the "To" field
var side := Control.new()
var pane := Control.new()
var scroll: ScrollContainer
var flow: VBoxContainer
var head: Label
var sub: Label
var buttons: Array = []
var hint: Label
var records: Button
var rows: Array = []
var queue: Array = []               # what they are still going to say
var wait := 0.
var typing: Control
var fresh := {}                     # threads with something new in them
var pip_turn := 0
var pip_log: Array = []
var font := SystemFont.new()
var bold := SystemFont.new()
var mono := SystemFont.new()
var clock := 0.
var last_h := -1.

func build(owner_meta, log_view: Label) -> void:
	host = owner_meta
	m = host.m
	terminal = log_view
	size = Vector2(640, 320)
	clip_contents = true
	font.font_names = PackedStringArray(["Segoe UI", "Arial"])
	bold.font_names = font.font_names
	bold.font_weight = 600
	mono.font_names = PackedStringArray(["Cascadia Mono", "Consolas", "Courier New"])
	_rect(self, Vector2.ZERO, size, BG)
	add_child(side)
	_rect(side, Vector2(SIDE, 0), Vector2(1, 320), LINE)
	_text(side, "Messages", Vector2(14, 9), 17, Color("f1f3f6"), bold)
	input = LineEdit.new()
	input.position = Vector2(12, 40)
	input.size = Vector2(SIDE-24, 28)
	input.max_length = 14
	input.placeholder_text = "To: enter a number"
	input.add_theme_font_override("font", font)
	input.add_theme_font_size_override("font_size", 13)
	input.add_theme_stylebox_override("normal", _round(Color("23272f"), 8, 9))
	input.add_theme_stylebox_override("focus", _round(Color("2b303a"), 8, 9))
	input.add_theme_color_override("font_color", Color("f0f3f8"))
	input.add_theme_color_override("font_placeholder_color", Color("858d9b"))
	input.text_submitted.connect(submit)
	side.add_child(input)
	records = _flat(side, "Records", Vector2(12, 290), Vector2(80, 24), 12)
	records.pressed.connect(func(): select(1 if tab == 0 else 0))
	pane.position = Vector2(SIDE+1, 0)
	pane.size = Vector2(640-SIDE-1, 320)
	add_child(pane)
	_rect(pane, Vector2.ZERO, pane.size, PANE)
	_rect(pane, Vector2(0, 45), Vector2(pane.size.x, 1), LINE)
	head = _text(pane, "", Vector2(16, 5), 15, Color("f1f3f6"), bold)
	sub = _text(pane, "", Vector2(16, 25), 11, Color("8b94a3"), font)
	scroll = ScrollContainer.new()
	scroll.position = Vector2(0, 46)
	scroll.size = Vector2(pane.size.x, 224)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pane.add_child(scroll)
	flow = VBoxContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.custom_minimum_size.x = pane.size.x-10
	flow.add_theme_constant_override("separation", 3)
	scroll.add_child(flow)
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 5
	for q in ["scroll", "scroll_focus"]: bar.add_theme_stylebox_override(q, StyleBoxEmpty.new())
	for q in ["grabber", "grabber_highlight", "grabber_pressed"]: bar.add_theme_stylebox_override(q, _round(Color("3a404b"), 2, 0))
	for i in 2:
		var b := Button.new()
		b.position = Vector2(12+i*211, 277)
		b.size = Vector2(207, 34)
		b.clip_text = true
		b.add_theme_font_override("font", font)
		b.add_theme_font_size_override("font_size", 13)
		for q in [["normal", "2a3140"], ["hover", "36405a"], ["pressed", "202633"], ["disabled", "1d2027"], ["focus", "36405a"]]: b.add_theme_stylebox_override(q[0], _round(Color(q[1]), 16, 8))
		for q in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(q, Color("e9eefc"))
		b.pressed.connect(pick.bind(i))
		pane.add_child(b)
		buttons.append(b)
	hint = _text(pane, "", Vector2(16, 284), 12, Color("858d9b"), font)
	var close := _flat(self, "×", Vector2(604, 6), Vector2(30, 30), 18)
	close.pressed.connect(host._close_console)
	add_child(terminal)
	terminal.position = Vector2(SIDE+16, 14)
	terminal.size = Vector2(395, 292)
	terminal.add_theme_font_override("font", mono)
	terminal.add_theme_font_size_override("font_size", 12)
	terminal.add_theme_color_override("font_color", Color("d6dfec"))
	reset()

# ---------- the parts ----------

func _rect(on: Control, at: Vector2, sz: Vector2, c: Color) -> void:
	var r := ColorRect.new()
	r.position = at
	r.size = sz
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(r)

func _text(on: Control, value: String, at: Vector2, px: int, c: Color, f: Font) -> Label:
	var l := Label.new()
	l.position = at
	l.text = value
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", c)
	on.add_child(l)
	return l

func _round(c: Color, r: int, pad: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = 4
	s.content_margin_bottom = 5
	return s

func _flat(on: Control, value: String, at: Vector2, sz: Vector2, px: int) -> Button:
	var b := Button.new()
	b.flat = true
	b.text = value
	b.position = at
	b.size = sz
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", px)
	b.add_theme_color_override("font_color", Color("98a1b0"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	on.add_child(b)
	return b

func _list() -> void:
	for r in rows: r.queue_free()
	rows.clear()
	var ids := ["pip"]+T.ORDER.filter(func(x): return knows(x))
	for i in ids.size():
		var id: String = ids[i]
		var b := Button.new()
		b.position = Vector2(6, 74+i*30)
		b.size = Vector2(SIDE-12, 29)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_stylebox_override("normal", _round(Color("262b35") if id == who and tab == 1 else Color(0, 0, 0, 0), 8, 8))
		for q in ["hover", "pressed"]: b.add_theme_stylebox_override(q, _round(Color("2c323e"), 8, 8))
		b.pressed.connect(open.bind(id))
		side.add_child(b)
		rows.append(b)
		var face := Panel.new()
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.position = Vector2(7, 4)
		face.size = Vector2(21, 21)
		face.add_theme_stylebox_override("panel", _round(Color("f08aa8") if id == "pip" else Color(T.WHO[id].tint), 11, 0))
		b.add_child(face)
		var letter := _text(face, name_of(id).left(1).to_upper(), Vector2.ZERO, 11, Color.WHITE, bold)
		letter.size = face.size
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var l := _text(b, name_of(id), Vector2(36, 5), 13, Color.WHITE if fresh.has(id) else Color("c4cad4"), bold if fresh.has(id) else font)
		l.size = Vector2(124, 20)
		l.clip_text = true
		if fresh.has(id):
			var dot := Panel.new()
			dot.position = Vector2(SIDE-32, 11)
			dot.size = Vector2(8, 8)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.add_theme_stylebox_override("panel", _round(Color("6ea8ff"), 4, 0))
			b.add_child(dot)

func _day(value: String) -> void:
	var l := _text(flow, value, Vector2.ZERO, 11, Color("7d8694"), font)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.y = 24
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM

func _bubble(value: String, mine: bool, faint := false) -> Control:
	var line := MarginContainer.new()
	line.add_theme_constant_override("margin_left", 14)
	line.add_theme_constant_override("margin_right", 14)
	var box := PanelContainer.new()
	box.size_flags_horizontal = Control.SIZE_SHRINK_END if mine else Control.SIZE_SHRINK_BEGIN
	var style := _round((Color("3d6fd6") if not faint else Color("3a4a69")) if mine else Color("2a2f39"), 13, 11)
	if mine: style.corner_radius_bottom_right = 4
	else: style.corner_radius_bottom_left = 4
	box.add_theme_stylebox_override("panel", style)
	var l := Label.new()
	l.text = value
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color("eef2fa") if not faint else Color("c9cfda"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = minf(290., font.get_multiline_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x+3.)
	box.add_child(l)
	line.add_child(box)
	flow.add_child(line)
	return line

func _dots() -> Control:
	var line := MarginContainer.new()
	line.add_theme_constant_override("margin_left", 14)
	var box := PanelContainer.new()
	box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_theme_stylebox_override("panel", _round(Color("2a2f39"), 13, 11))
	var c := Control.new()
	c.custom_minimum_size = Vector2(26, 16)
	c.draw.connect(func():
		for i in 3: c.draw_circle(Vector2(4+i*9, 9-2.*maxf(0., sin(clock*7.-i*.9))), 2.6, Color(.62, .67, .75, .5+.5*maxf(0., sin(clock*7.-i*.9))), true, -1, true))
	box.add_child(c)
	line.add_child(box)
	line.set_meta("c", c)
	flow.add_child(line)
	return line

# ---------- people ----------

func name_of(id: String) -> String: return "Pip" if id == "pip" else T.WHO[id].name
func threads() -> Dictionary:
	if not m.hz.answers.has("texts"): m.hz.answers["texts"] = {}
	return m.hz.answers["texts"]
func knows(id: String) -> bool: return m.hz.answers.get("texts", {}).has(id)
func _save() -> void:
	if not m.menus.title.visible: m._save()

func reset() -> void:
	queue.clear()
	typing = null
	pip_turn = 0
	pip_log = []
	fresh.clear()
	who = "pip"
	records.visible = m.hz.meta.has("devlog")
	select(0)

func select(i: int) -> void:
	tab = i
	terminal.visible = i == 0
	pane.visible = i != 0
	input.editable = true
	records.text = "Records" if i != 0 else "Back"
	records.visible = i == 0 or m.hz.meta.has("devlog")
	if i != 0: open(who)
	else:
		_list()
		input.release_focus()

func open(id: String) -> void:
	_land()
	who = id
	tab = 1
	terminal.visible = false
	pane.visible = true
	records.text = "Records"
	records.visible = m.hz.meta.has("devlog")
	fresh.erase(id)
	head.text = name_of(id)
	sub.text = "" if id == "pip" else T.WHO[id].n
	for c in flow.get_children():
		flow.remove_child(c)
		c.queue_free()
	mark = null
	typing = null
	for o in (T.PIP_OLD if id == "pip" else T.WHO[id].old):
		if o[0] != "": _day(o[0])
		_bubble(o[2], o[1] == "me", true)
	_day("Today")
	if id == "pip":
		if pip_log.is_empty():
			pip_log = [[false, "I kept the chair."] if m.hz.answers.get("seat_reply", false) else [false, "Can you type \"save me a seat\" in here?"]]
			if not m.hz.answers.get("seat_reply", false): pip_log.append([false, "she used to leave this window open after school."])
		for b in pip_log: _bubble(b[1], b[0])
	else:
		var path: String = threads().get(id, "")
		var talk: Array = T.WHO[id].talk
		for k in path.length():
			for l in talk[k][0]: _bubble(l, false)
			var a := int(path[k])
			_bubble(talk[k][1+a*2], true)
			for l in talk[k][2+a*2]:
				if l != "...": _bubble(l, false)
		if path == "": _hear(talk[0][0])
		elif path.length() < talk.size():
			for l in talk[path.length()][0]: _bubble(l, false)
		else: _day(T.WHO[id].end)
	_choices()
	_list()
	last_h = -1.

## What can be said now: always two things, or nothing any more.
func options() -> Array:
	if who == "pip":
		var a: Array = T.PIP_ASKS[pip_turn%T.PIP_ASKS.size()]
		return ["Is the chair still there?", a[1]] if pip_turn == 0 and m.hz.answers.get("seat_reply", false) else a
	var path: String = threads().get(who, "")
	var talk: Array = T.WHO[who].talk
	return [talk[path.length()][1], talk[path.length()][3]] if path.length() < talk.size() else []

func _choices() -> void:
	var o := options()
	for i in 2:
		buttons[i].visible = not o.is_empty() and queue.is_empty()
		if not o.is_empty():
			buttons[i].text = o[i]
			buttons[i].tooltip_text = o[i]
			var px := 13
			while px > 10 and font.get_string_size(o[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > 188.: px -= 1
			buttons[i].add_theme_font_size_override("font_size", px)
	hint.text = "You can't reply to this conversation." if o.is_empty() and queue.is_empty() else ""

func pick(i: int) -> void:
	var o := options()
	if o.is_empty() or not queue.is_empty(): return
	_bubble(o[i], true)
	_blip("out")
	if mark: mark.queue_free()
	mark = _text(flow, "Delivered", Vector2.ZERO, 10, Color("7d8694"), font)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	mark.text = "Delivered     "
	if who == "pip":
		var ask: String = "save me a seat" if o[i] == "Is the chair still there?" else o[i]
		if ask == "save me a seat":
			m.hz.answers["seat_reply"] = true
			_save()
		var says := T.pip_says(m, ask, lookup)
		pip_log.append([true, o[i]])
		for l in says: pip_log.append([false, l])
		pip_turn += 1
		_hear(says)
	else:
		var k: int = String(threads().get(who, "")).length()
		var talk: Array = T.WHO[who].talk
		threads()[who] = String(threads().get(who, ""))+str(i)
		_save()
		var next: Array = talk[k][2+i*2].duplicate()
		if k+1 < talk.size(): next.append_array(talk[k+1][0])
		else: next.append("|"+T.WHO[who].end)
		_hear(next)
	_choices()
	last_h = -1.

func _hear(says: Array) -> void:
	queue = says.duplicate()
	wait = _pause()

func _pause() -> float:
	if queue.is_empty(): return 0.
	var q: String = queue[0]
	if q == "...": return 5.
	return clampf(.8+q.length()*.032, 1., 3.6)/(1.6 if who == "pip" else float(T.WHO[who].speed))

func _process(dt: float) -> void:
	if not visible: return
	clock += dt
	if tab == 1 and not queue.is_empty():
		wait -= dt
		var quiet := .55
		if typing == null and wait > .05 and clock-_said > quiet:
			if mark: mark.text = "Read     "
			typing = _dots()
			last_h = -1.
		if typing: typing.get_meta("c").queue_redraw()
		if wait <= 0.:
			if typing: typing.queue_free()
			typing = null
			_said = clock
			var l: String = queue.pop_front()
			if l == "...": pass                         # they were writing something. They stopped
			elif l.begins_with("|"): _day(l.substr(1))
			else:
				if mark: mark.queue_free()
				mark = null
				_bubble(l, false)
				_blip("in")
			wait = _pause()+(1.2 if l == "..." else 0.)
			last_h = -1.
			if queue.is_empty(): _choices()
	# keep the newest message in sight, and leave the wheel alone afterwards
	if last_h < 0. or absf(last_h) < 3.:
		last_h = 1. if last_h < 0. else last_h+1.
		scroll.scroll_vertical = 100000
var _said := -9.
var mark: Label                     # Delivered, then Read

## Leaving a thread half way: what they were going to say has been said.
func _land() -> void:
	queue.clear()
	if typing: typing.queue_free()
	typing = null

func _blip(kind: String) -> void:
	m.sfx.play_pitched("hold", -19. if kind == "in" else -23., .82 if kind == "in" else 1.1)

## A number somebody typed in.
func submit(raw: String) -> void:
	var id := T.by_number(raw)
	input.clear()
	if id == "":
		input.placeholder_text = "Not in service" if raw.strip_edges() != "" else "To: enter a number"
		return
	input.placeholder_text = "To: enter a number"
	if not knows(id):
		threads()[id] = ""
		_save()
	open(id)

## June's notes: what used to be the archive's search. Pip answers with these.
func lookup(key: String) -> String:
	key = key.strip_edges().to_lower()
	if key in ["006", "chair", "six"]:
		if not m.tapes.found().has("m05"): return "it's a page. five names in pencil, and YOU in blue crayon.\nthe ink on the back shows through. save three seats and i'll turn it over."
		return "the back of the page, in his writing:\n\"five controls. one customer.\"\nhe crossed out customer. it says sample."
	if key in ["december", "june", "2019-12-24"]:
		return "she put the headphones on and turned them up." if not m.hz.answers.get("sat_with_june", false) else "he sat on the floor with her. she let the song loop twice."
	for i in 5:
		if key == m.FRIENDS[i]["n"].to_lower():
			var counts: Array = m.hz.answers.get("seats", [0, 0, 0, 0, 0])
			if m.hz.killed(i): return "%s isn't here.\ndon't ask me that one." % m.FRIENDS[i]["n"]
			var note: String = m.seat.absence(m, i) if m.hz.gone(i) else m.seat.FIRST[i]
			return "%s\nyou saved that seat %d time%s." % [note if note != "" else "%s doesn't say much." % m.FRIENDS[i]["n"], int(counts[i]), "" if int(counts[i]) == 1 else "s"]
	return "i don't have that one."
