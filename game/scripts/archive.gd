extends Control
## Local story UI. No commands, searches or messages leave this panel.
var m
var host
var tab := 0
var output: Label
var input: LineEdit
var tabs := []
var terminal: Label
var status: Label
var chat := ""
var result := ""
var font := SystemFont.new()
var mono := SystemFont.new()

func build(owner_meta, log_view: Label) -> void:
	host = owner_meta
	m = host.m
	terminal = log_view
	size = Vector2(640, 320)
	font.font_names = PackedStringArray(["Segoe UI", "Arial"])
	mono.font_names = PackedStringArray(["Cascadia Mono", "Consolas", "Courier New"])
	_rect(Vector2.ZERO, size, "10151e")
	_rect(Vector2.ZERO, Vector2(640, 46), "192230")
	_rect(Vector2(0, 46), Vector2(640, 1), "334052")
	_text("PIP  /  06", Vector2(19, 12), 15, "f6b6c9")
	for i in 3:
		var b := Button.new()
		b.flat = true
		b.text = ["Console", "Chat", "Search"][i]
		b.position = Vector2(135 + 96 * i, 6)
		b.size = Vector2(92, 34)
		b.add_theme_font_override("font", font)
		b.add_theme_font_size_override("font_size", 14)
		b.pressed.connect(select.bind(i))
		add_child(b)
		tabs.append(b)
	var close := Button.new()
	close.text = "×"
	close.flat = true
	close.position = Vector2(596, 6)
	close.size = Vector2(34, 32)
	close.add_theme_font_override("font", font)
	close.pressed.connect(host._close_console)
	add_child(close)
	_text("LOCAL", Vector2(529, 15), 11, "8bd6bb")
	add_child(terminal)
	terminal.position = Vector2(20, 55)
	terminal.size = Vector2(600, 227)
	terminal.add_theme_font_override("font", mono)
	terminal.add_theme_font_size_override("font_size", 14)
	terminal.add_theme_color_override("font_color", Color("d6dfec"))
	output = _text("", Vector2(22, 64), 16, "e0e7f1")
	output.size = Vector2(596, 166)
	output.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	output.clip_text = true
	input = LineEdit.new()
	input.position = Vector2(18, 238)
	input.size = Vector2(604, 40)
	input.max_length = 48
	input.add_theme_font_override("font", font)
	input.add_theme_font_size_override("font_size", 16)
	input.add_theme_stylebox_override("normal", m._box(Color("1b2534"), Color("445268"), 1, 6))
	input.add_theme_stylebox_override("focus", m._box(Color("1b2534"), Color("8bd6bb"), 1, 6))
	input.add_theme_color_override("font_color", Color("f0f5ff"))
	input.add_theme_color_override("font_placeholder_color", Color("a3b2c4"))
	input.text_submitted.connect(submit)
	add_child(input)
	_rect(Vector2(0, 288), Vector2(640, 1), "334052")
	status = _text("", Vector2(20, 295), 12, "95abc3")
	reset()

func _rect(at: Vector2, sz: Vector2, color: String) -> void:
	var block := ColorRect.new()
	block.position = at
	block.size = sz
	block.color = Color(color)
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(block)

func _text(value: String, at: Vector2, px: int, color: String) -> Label:
	var l := Label.new()
	l.position = at
	l.text = value
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", Color(color))
	add_child(l)
	return l

func reset() -> void:
	chat = "Pip     Can you type “save me a seat” in here?\n\nPip     She used to leave this window open after school."
	if m.hz.answers.get("seat_reply", false):
		chat = "Pip     I kept the chair.\n\nJune    Look up the number 006 in Search."
	result = "June's local archive\n\nTry   006   /   chair   /   december   /   a friend's name"
	select(0)

func select(i: int) -> void:
	tab = i
	terminal.visible = i == 0
	output.visible = i != 0
	input.visible = i != 0
	input.clear()
	for j in 3:
		tabs[j].add_theme_color_override("font_color", Color("9ae5cb") if i == j else Color("adbbcc"))
	status.text = ["Pip Console     /     scripted session     ·     Esc to close", "Local chat     /     scripted replies only     ·     nothing sent", "Offline index     /     June's notes     ·     Enter to search"][i]
	if i != 0:
		output.text = chat if i == 1 else result
		input.placeholder_text = "Reply to Pip" if i == 1 else "Search June's notes"
		input.grab_focus()

func submit(raw: String) -> void:
	var key := raw.strip_edges().to_lower()
	input.clear()
	if tab == 2:
		result = lookup(key)
		output.text = result
	elif tab == 1:
		if key == "save me a seat":
			if not m.menus.title.visible:
				m.hz.answers["seat_reply"] = true
				m._save()
			chat = "You     save me a seat\n\nPip     I did.\nJune    That's my handwriting. Who put a number over it?\n\nPip     Try 006 in Search."
		elif key == "no":
			chat = "Pip     Okay. You can just sit here."
		else:
			chat = "Pip     I only know the line she taught me.\n\n          save me a seat     /     no"
		output.text = chat

func lookup(key: String) -> String:
	key = key.strip_edges().to_lower()
	if key in ["006", "chair", "six"]:
		if not m.tapes.found().has("m05"):
			return "06 MAY 2019    /    Seating plan\n\nJune     Five names in pencil. YOU in blue crayon.\n\nThe ink on the back is showing through.\n\nReverse scan locked    /    save three seats to recover it."
		return "06 MAY 2019    /    Seating plan\n\nJune     Five names in pencil. YOU in blue crayon.\n\n17 JUL 2019    /    Same page, reverse\n\nMaker    Five controls. One customer. Correction: one sample."
	if key in ["december", "june", "2019-12-24"]:
		return "24 DEC 2019    /    Audio, left channel\n\n" + ("June    He sat on the floor. I let the song loop twice." if m.hz.answers.get("sat_with_june", false) else "June    I turned the headphones up so it sounded like two people.")
	for i in 5:
		if key == m.FRIENDS[i]["n"].to_lower():
			var counts: Array = m.hz.answers.get("seats", [0, 0, 0, 0, 0])
			var note: String = m.seat.absence(m, i) if m.hz.gone(i) else m.seat.FIRST[i]
			return "PLACE %02d    /    %s\n\n%s\n\nTimes you saved this seat    %d" % [i + 1, m.FRIENDS[i]["n"], note if note != "" else "No recording.", int(counts[i])]
	return "No match in this copy.\n\nTry   006   /   chair   /   december   /   a friend's name"

