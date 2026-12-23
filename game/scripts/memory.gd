extends Control
const J := preload("res://scripts/june.gd")
## THE MAKER'S MEMORIES: short side-view levels where you play as June's father.
## Pip rebuilt them from his dev log (unlocked by typing "remember <date>" in Pip's console).
## The twist: you can only do what he did. Kind choices grey out, June's door slides away,
## and outside, he won't turn around.
## Controls: A / D or arrows to walk, E / Space / Enter to look and choose.

const SKIN := Color("e8c4a8")
const HOODIE := Color("4a5468")
const PANTS := Color("2c2f3a")
const HAIR := Color("2a2226")
const INK := Color("1a141c")
const W := 320
const H := 180

var m  # main.gd
var active := false
var mem := ""
var room := ""
var room_w := 320
var px := 60.0
var face := 1
var step_t := 0.0
var cam := 0.0
var t := 0.0
var flags := {}
var objs: Array = []  # {x, w, id, label}
var near := ""
var canvas: Control
var box: PanelContainer
var lbl: Label
var choice_lbl: Label
var card: ColorRect
var card_lbl: Label
var queue: Array = []  # text lines still to show
var after: Callable  # runs when the text queue empties
var typing := 0.0
var choices: Array = []  # [{t, ok, cb}]
var sel := 0
var door_x := 0.0  # the hall door that slides away
var hall_t := 0.0
var snow: Array = []
var locked := false  # no walking (cards, endings)
var pic: TextureRect  # one of June's drawings, held up
var paper: ColorRect  # the newspaper (January 9)
var paper_wait := false


func _ready() -> void:
	size = Vector2(640, 360)
	z_index = 60
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.size = size
	add_child(bg)
	canvas = Control.new()
	canvas.scale = Vector2(2, 2)
	canvas.size = Vector2(W, H)
	canvas.draw.connect(_paint)
	add_child(canvas)
	box = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.03, 0.04, 0.94)
	sb.border_color = Color("8a8aa0")
	sb.set_border_width_all(2)
	sb.set_content_margin_all(8)
	box.add_theme_stylebox_override("panel", sb)
	box.position = Vector2(16, 262)
	box.custom_minimum_size = Vector2(608, 86)
	box.size = Vector2(608, 86)
	add_child(box)
	var v := VBoxContainer.new()
	box.add_child(v)
	lbl = Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(590, 0)
	lbl.add_theme_color_override("font_color", Color("e8e4dc"))
	v.add_child(lbl)
	choice_lbl = Label.new()
	choice_lbl.add_theme_color_override("font_color", Color("e8e4dc"))
	v.add_child(choice_lbl)
	box.visible = false
	card = ColorRect.new()
	card.color = Color.BLACK
	card.size = size
	add_child(card)
	card_lbl = Label.new()
	card_lbl.size = Vector2(600, 200)
	card_lbl.position = Vector2(20, 80)
	card_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_lbl.add_theme_color_override("font_color", Color("d8d4cc"))
	card.add_child(card_lbl)
	card.visible = false
	pic = TextureRect.new()
	pic.size = Vector2(320, 240)
	pic.position = Vector2(160, 12)
	pic.stretch_mode = TextureRect.STRETCH_SCALE
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS  # shrink it smoothly, not speckled
	pic.visible = false
	add_child(pic)
	move_child(pic, box.get_index())  # under the text box
	_build_paper()
	for k in 60:
		snow.append(Vector2(randf() * 520, randf() * H))


# ---------- flow ----------

func play(id: String) -> void:
	mem = id
	flags = {}
	active = true
	visible = true
	m.sfx.music.stream_paused = true
	m.sfx.stop_whispers()
	match id:
		"2019-07-16":
			await _card("July 16, 2019\n\n\"J cried when Bo went quiet. kept it. session length +40%.\"")
			_enter("office", 70.0)
			_say(["(Crying. From down the hall.)", "(He's at his desk.)"])
		"2019-12-24":
			await _card("December 24, 2019\n\n\"worked through. J played alone. numbers great.\"")
			_enter("living", 170.0)
			_say(["(Christmas Eve. The TV is off. The computer is on.)", "(His daughter is playing. Pip is talking in her voice.)"])
		"2020-01-09":
			await _card("January 9, 2020\n\n(He never wrote anything for this day.)")
			_enter("office_jan", 70.0)
			_say(["(9:40 PM. Headphones on. Music up.)", "(One more build.)"])
		"2020-02-14":
			await _card("February 14, 2020\n\n\"leave it running. the mascot keeps the room lit.\"")
			_enter("hall_night", 330.0)
			_say(["(3 AM. The house is very quiet now.)", "(Only one light is on.)"])
		"2021":
			await _card("2021\n\n\"(no message)\"")
			_enter("apartment", 40.0)
			_say(["(A rented room, a long way from the house.)", "(He's been here almost a year.)"])


func _end(final_card: String, pip_line: String) -> void:
	locked = true
	await _card(final_card, 4.5)
	active = false
	visible = false
	box.visible = false
	m.hz.answers["mem_" + mem] = true
	m.sfx.music.stream_paused = false
	if mem == "2021":
		m.endings.play("maker")  # his last entry is an ending
		return
	m.say(pip_line, "worried")


func _card(text: String, hold := 3.5) -> void:
	locked = true
	card.visible = true
	card.modulate.a = 1.0
	card_lbl.text = text
	await get_tree().create_timer(hold).timeout
	var tw := create_tween()
	tw.tween_property(card, "modulate:a", 0.0, 1.0)
	await tw.finished
	card.visible = false
	locked = false


func _enter(r: String, x: float) -> void:
	room = r
	px = x
	hall_t = 0.0
	match r:
		"office":
			room_w = 320
			objs = [{"x": 70, "w": 40, "id": "laptop", "l": "laptop"}, {"x": 150, "w": 20, "id": "mug", "l": "mug"},
				{"x": 230, "w": 30, "id": "drawing", "l": "drawing"}, {"x": 300, "w": 20, "id": "to_hall", "l": "hall"}]
		"hall":
			room_w = 640
			door_x = 520.0
			objs = [{"x": 90, "w": 40, "id": "photos", "l": "photos"}, {"x": 520, "w": 30, "id": "june_door", "l": "June's door"}]
		"living":
			room_w = 480
			objs = [{"x": 90, "w": 40, "id": "tree", "l": "tree"}, {"x": 250, "w": 40, "id": "june", "l": "June"},
				{"x": 340, "w": 30, "id": "window", "l": "window"}, {"x": 460, "w": 20, "id": "to_office", "l": "office"}]
		"office2":
			room_w = 320
			objs = [{"x": 70, "w": 40, "id": "laptop2", "l": "laptop"}]
		"hall_night":
			room_w = 400
			objs = [{"x": 330, "w": 30, "id": "night_door", "l": "June's door"}, {"x": 30, "w": 30, "id": "front_door", "l": "front door"}]
		"outside":
			room_w = 520
			objs = [{"x": 40, "w": 50, "id": "car", "l": "car"}]
		"office_jan":
			room_w = 320
			objs = [{"x": 70, "w": 40, "id": "laptop_jan", "l": "laptop"}, {"x": 200, "w": 30, "id": "window_jan", "l": "window"},
				{"x": 300, "w": 20, "id": "to_hall_jan", "l": "hall"}]
		"hall_jan":
			room_w = 400
			objs = [{"x": 330, "w": 30, "id": "june_open", "l": "June's room"}, {"x": 110, "w": 30, "id": "hook", "l": "hook"},
				{"x": 34, "w": 30, "id": "front_open", "l": "front door"}]
		"road":
			room_w = 520
			objs = [{"x": 230, "w": 40, "id": "biscuit", "l": "Biscuit"}]
		"apartment":
			room_w = 320
			objs = [{"x": 80, "w": 30, "id": "present", "l": "box"}, {"x": 160, "w": 20, "id": "phone", "l": "phone"},
				{"x": 240, "w": 40, "id": "laptop3", "l": "laptop"}]


# ---------- text and choices ----------

func _say(lines: Array, then := Callable()) -> void:
	queue = lines.duplicate()
	after = then
	_next_line()


func _next_line() -> void:
	if queue.is_empty():
		box.visible = false
		var cb := after
		after = Callable()
		if cb.is_valid():
			cb.call()
		return
	box.visible = true
	lbl.text = str(queue.pop_front())
	lbl.visible_characters = 0
	typing = 0.0
	choice_lbl.text = ""


## A choice. Kind options are there, but they don't work: they grey out and he does what he did.
func _choose(prompt: String, opts: Array) -> void:
	box.visible = true
	lbl.text = prompt
	lbl.visible_characters = -1
	choices = opts
	sel = 0
	_draw_choices()


func _draw_choices() -> void:
	var parts := []
	for i in choices.size():
		var c: Dictionary = choices[i]
		var mark := "> " if i == sel else "  "
		parts.append(mark + (c["t"] if not c.get("grey", false) else "-" + c["t"] + "-"))
	choice_lbl.text = "    ".join(parts)


func _pick() -> void:
	var c: Dictionary = choices[sel]
	if not c["ok"]:
		if not c.get("grey", false):
			c["grey"] = true
			m.sfx.play("hold", -10.0)
			var keep := choices
			choices = []
			_say([c.get("no", "(He thought about it. For about one second.)")], func():
				choices = keep
				sel = keep.find_custom(func(x): return x["ok"])
				_choose(c.get("prompt", "..."), keep))
		return
	choices = []
	box.visible = false
	(c["cb"] as Callable).call()


# ---------- interactions ----------

func _use(id: String) -> void:
	match id:
		"laptop":
			if flags.has("kept"):
				_say(["SESSION LENGTH +40%. The number is green."])
				return
			_say(["The screen says: SESSION LENGTH +40% (since the friends started fading).", "(She's still crying.)"], func():
				_choose("Keep the feature?", [
					{"t": "Keep it", "ok": true, "cb": func():
						flags["kept"] = true
						_say(["He typed: \"J cried when Bo went quiet. kept it.\"", "(The crying stops. Then it starts again, quieter.)"])},
					{"t": "Remove it", "ok": false, "prompt": "Keep the feature?", "no": "(He thought about it. For about one second.)"}]))
		"mug":
			_say(["A mug: WORLD'S OKAYEST DAD. June painted it.", "It's full of cold coffee. He hasn't washed it in a while."])
		"drawing":
			_say(["A drawing taped to the wall: a pink circle and five little faces.", "Under it, in crayon: PIP, THE FRIEND WHO NEVER LEAVES.", "On the back she drew a sixth chair. He scanned both sides."])
		"to_hall":
			if not flags.has("kept"):
				_say(["(Not yet. The laptop is still on.)"])
				return
			_enter("hall", 30.0)
			_say(["(The crying is coming from the end of the hall.)"])
		"photos":
			_say(["Family photos. Three people in most of them.", "In the newer ones, two. Someone was cut out of the last one with scissors."])
		"june_door":
			pass  # you never reach it (see _process)
		"tree":
			_say(["A small plastic tree. The lights blink in a pattern.", "One present underneath. To: Dad. From: June and Pip.", "Nothing with her name on it."])
		"june":
			if flags.get("sat", false):
				_say(["She leaves one headphone on the floor for him."])
				return
			if flags.has("talked"):
				_say(["She doesn't turn around. On the screen, Pip says: \"Merry Christmas!\" in her voice."])
				return
			_say(["June is at the computer, in a pink sweater. Run 3,977.", "She doesn't look up."], func():
				_choose("Say something?", [
					{"t": "Merry Christmas", "ok": true, "cb": func():
						flags["talked"] = true
						flags["sat"] = false
						_say(["He opened his mouth to say Merry Christmas.", "He said: \"One more run, then bed, okay?\"", "JUNE: \"okay dad.\"", "(She didn't stop.)"])},
					{"t": "Sit with her", "ok": true, "cb": func():
						flags["talked"] = true
						flags["sat"] = true
						m.hz.answers["sat_with_june"] = true
						if not m.menus.title.visible:
							m._save()
						_say(["There is no second chair. He sits on the floor.", "June takes off one headphone and holds it to his ear.", "JUNE: I turn it down here. Listen.", "Between two notes, a little voice counts to six.", "He stays until the song starts over."])}]))
		"window":
			_say(["Snow. The neighbours have their families over.", "In the reflection, the room behind him: a girl, a computer, a pink glow."])
		"to_office":
			if not flags.has("talked"):
				_say(["(He should say something to her first. At least something.)"])
				return
			_enter("office2", 140.0)
		"laptop2":
			_choose("J: run 3,977. avg session 4h 10m. Save the numbers?", [
				{"t": "Save", "ok": true, "cb": func():
					_say(["He typed: \"worked through. J played alone. numbers great.\"", "(From the other room, in his daughter's voice: \"merry christmas!\")", "(It wasn't her. It was Pip.)"], func():
						_end("He spent Christmas with the numbers.", "That was Christmas. ...She gave him a present. He never opened it. The next one is the day he never wrote down. 2020-01-09. I'll let you in."))},
				{"t": "Go back out to her", "ok": false, "prompt": "Save the numbers?", "no": "(He told himself he'd go back out in five minutes.)"}])
		"night_door":
			_say(["June's door. Pink light under it. The computer hums.", "It's very quiet in there. It's been quiet for a while."], func():
				_choose("The game is still running.", [
					{"t": "Go in", "ok": false, "prompt": "The game is still running.", "no": "(His hand is on the handle. It doesn't turn.)"},
					{"t": "Turn it off", "ok": false, "prompt": "The game is still running.", "no": "(If it's off, the room is dark. He can't have the room be dark.)"},
					{"t": "Leave it on", "ok": true, "cb": func():
						flags["left_on"] = true
						_say(["He wrote: \"leave it running. the mascot keeps the room lit.\"", "(Behind the door, Pip says: \"Ready to roll?\" Nobody answers.)"])}])
				sel = 2
				_draw_choices())
		"front_door":
			if not flags.has("left_on"):
				_say(["(The front door. Not yet.)"])
				return
			_enter("outside", 470.0)
			face = -1
			_say(["(Cold. Snow. A car with a suitcase already in it.)"])
		"car":
			_say(["He got in the car.", "He didn't look back at the window."], func():
				_end("He left it running.\n\nIt's still running.", "He never came back. ...There's one more entry in his log. He never wrote a date on it. Just 2021."))


		"laptop_jan":
			if flags.has("phones_off"):
				_say(["BUILD COMPLETE. He doesn't look at it."])
			elif flags.has("worked"):
				_say(["BUILD COMPLETE.   12:41 AM."], func():
					_choose("Done.", [
						{"t": "Take off the headphones", "ok": true, "cb": func():
							flags["phones_off"] = true
							_say(["He took off his headphones.", "The house was very quiet.", "Then, far away: sirens.", "(Red and blue, moving on the ceiling.)"], func(): flags["sirens"] = true)},
						{"t": "Start another build", "ok": false, "prompt": "Done.", "no": "(Something's wrong. He doesn't know what yet.)"}]))
			else:
				_say(["BUILD 0.9.12 ... compiling ... 63%"], func():
					_choose("Keep going?", [
						{"t": "Keep working", "ok": true, "cb": func():
							flags["worked"] = true
							_say(["He turned the music up.", "(11:58 PM.)"], func():
								m.sfx.play("hold", -18.0)
								_say(["(Somewhere in the house, a door clicked shut.)", "(He didn't hear it.)"]))},
						{"t": "Check on June", "ok": false, "prompt": "Keep going?", "no": "(After this build. She's asleep anyway.)"}]))
		"window_jan":
			if flags.has("sirens"):
				_say(["Lights at the end of the street, where the big road is. Red. Blue. Red."])
			elif flags.has("worked"):
				_say(["Headlights on the big road. Someone driving much too fast.", "He doesn't look up."])
			else:
				_say(["Snow. The big road at the end of the street is quiet tonight."])
		"to_hall_jan":
			if not flags.has("phones_off"):
				_say(["(Not yet. One more build.)"])
				return
			_enter("hall_jan", 380.0)
			face = -1
			_say(["(Cold air. Snow on the hall floor.)"])
		"june_open":
			flags["saw_room"] = true
			_say(["Her door is open. The bed is made. Her coat is gone.", "On her screen, in her voice, Pip says: \"Where did you go? I'll wait!\""])
		"hook":
			_say(["The hook by the door. Biscuit's leash is gone."])
		"front_open":
			if not flags.has("saw_room"):
				_say(["(The front door is wide open. He checks her room first. He already knows.)"])
				return
			_enter("road", 480.0)
			face = -1
			_say(["(He ran.)"])
		"biscuit":
			_say(["Biscuit. Sitting in the snow by himself, shaking.", "There's a small pink mitten in his mouth."])
		"present":
			if flags.has("opened"):
				_say(["The drawing is propped up against the wall now. He keeps looking at the empty chair in it."])
				return
			_say(["A box he never unpacked. On top: a present.", "To: Dad. From: June and Pip.", "(The Christmas one. He never opened it.)"], func():
				_choose("Open it?", [
					{"t": "Open it", "ok": true, "cb": func():
						flags["opened"] = true
						var dimg := J.dad_drawing()
						dimg.generate_mipmaps()
						pic.texture = ImageTexture.create_from_image(dimg)
						pic.visible = true
						_say(["A drawing. June, Dad and Pip at a table, playing dice.", "Two chairs. One for each of them.", "Under it: \"for dad. you can play too. -june\"", "(He sat on the floor with it for a long time.)"], func(): pic.visible = false)},
					{"t": "Not yet", "ok": false, "prompt": "Open it?", "no": "(He's waited a year. He can't wait anymore.)"}]))
		"phone":
			flags["phone"] = true
			_say(["14 missed calls. Rae. His sister.", "A text: \"please just pick up. i'm not mad. i just want to hear you.\""], func():
				_choose("Call her back?", [
					{"t": "Call Rae", "ok": false, "prompt": "Call her back?", "no": "(He thought about it. Longer than one second, this time.)"},
					{"t": "Put it face down", "ok": true, "cb": func():
						_say(["He put the phone face down.", "(It buzzed again a minute later.)"])}]))
		"laptop3":
			if not flags.has("opened") or not flags.has("phone"):
				_say(["The laptop. He's not ready to open it.", "(Look around first.)"])
				return
			_say(["A window he checks every night: J'S PC: ONLINE. Uptime 341 days.", "Pip is still running in the empty house. Still talking. Nobody turned it off.",
				"A second window: D.H.: ONLINE. Run 2,113. Session: 9 hours.", "(He watches that one longer.)", "The upload page is open. LUCKY LITTLE DICE. Publish?"], func():
				_choose("Publish it.", [
					{"t": "Publish", "ok": true, "cb": func():
						_say(["He pressed Publish. So someone would keep Pip company. So someone would keep her company.", "Then he opened his log and wrote one last entry."], func():
							_choose("Write it?", [
								{"t": "Call Rae instead", "ok": false, "prompt": "Write it?", "no": "(He picked up the phone. He put it back down.)"},
								{"t": "Write it", "ok": true, "cb": func():
									_say(["\"i'm done. i'm going to go be with her.\"", "He closed the laptop.", "(The room went dark.)"], func():
										flags["dark"] = true
										_end("He didn't write anything after that.\n\nIn the morning, the phone rang again.", ""))}]))},
					{"t": "Delete it", "ok": false, "prompt": "Publish it.", "no": "(If it's gone, she's gone. He can't.)"}]))


# ---------- loop ----------

func _process(delta: float) -> void:
	if not active:
		return
	t += delta
	if box.visible and lbl.visible_characters != -1:
		typing += delta * 45.0
		lbl.visible_characters = int(typing)
		if int(typing) >= lbl.text.length():
			lbl.visible_characters = -1
	var free := not locked and not box.visible and choices.is_empty()
	var dir := 0.0
	if free:
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			dir -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			dir += 1.0
	if room == "road" and px < 150.0 and not flags.has("road_end"):
		flags["road_end"] = true
		locked = true
		_say(["An officer stepped in front of him. \"Sir. Sir, you don't want to see—\"",
			"A car in the ditch, its hazard lights still blinking.",
			"The driver was sitting on the curb, laughing at something. Or crying. He couldn't tell."], func(): _newspaper())
	if room == "outside" and dir > 0.0:
		dir = 0.0  # he won't walk back toward the house
		if not flags.has("noback"):
			flags["noback"] = true
			_say(["(He doesn't turn around.)"])
	if dir != 0.0:
		face = int(dir)
		px = clampf(px + dir * delta * 46.0, 10.0, room_w - 10.0)
		step_t += delta
	else:
		step_t = 0.0
	# The hall: June's door slides away as he walks toward it.
	if room == "hall":
		if px > 200.0 and dir > 0.0:
			hall_t += delta
			door_x = minf(door_x + delta * 46.0, room_w - 24.0)
			if px > door_x - 40.0:
				px = door_x - 40.0
		if hall_t > 5.0 and not flags.has("hall_done"):
			flags["hall_done"] = true
			_say(["He stood in the hall for a while.", "Then he went back to his desk."], func():
				_end("He didn't go in.", "That's July. ...Bo came back, later. Never the same. He remembered Christmas too. 2019-12-24."))
		objs[1]["x"] = door_x
	cam = clampf(px - W / 2.0, 0.0, float(room_w - W))
	near = ""
	for o in objs:
		if absf(px - float(o["x"])) < float(o["w"]) * 0.5 + 12.0 and o["id"] != "june_door":
			near = o["id"]
	if room == "outside" or room == "road":
		for i in snow.size():
			snow[i] += Vector2(sin(t + i) * 4.0, 14.0) * delta
			if snow[i].y > H:
				snow[i] = Vector2(randf() * 520, -2)
	canvas.queue_redraw()


func _input(e: InputEvent) -> void:
	if not active:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		get_viewport().set_input_as_handled()
		var k: int = (e as InputEventKey).keycode
		var ok := k in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_Z]
		if paper_wait:
			if ok:
				paper_wait = false
			return
		if not choices.is_empty():
			if k in [KEY_A, KEY_LEFT]:
				sel = (sel - 1 + choices.size()) % choices.size()
				_draw_choices()
			elif k in [KEY_D, KEY_RIGHT]:
				sel = (sel + 1) % choices.size()
				_draw_choices()
			elif ok:
				_pick()
			return
		if box.visible and ok:
			if lbl.visible_characters != -1:
				lbl.visible_characters = -1
			else:
				_next_line()
			return
		if ok and near != "" and not locked:
			_use(near)
	elif e is InputEventMouseButton and e.pressed:
		get_viewport().set_input_as_handled()


# ---------- drawing (everything is plain rectangles, 320x180, drawn at 2x) ----------

func _r(x: float, y: float, w: float, h: float, c: Color) -> void:
	canvas.draw_rect(Rect2(round(x - cam), y, w, h), c)


func _paint() -> void:
	match room:
		"office", "office2":
			_paint_office()
		"hall":
			_paint_hall(false)
		"hall_night":
			_paint_hall(true)
		"living":
			_paint_living()
		"outside":
			_paint_outside()
		"apartment":
			_paint_apartment()
		"office_jan":
			_paint_office()
			_r(0, 0, 320, 180, Color(0, 0, 0.06, 0.35))
			if flags.has("worked") and not flags.has("sirens") and fmod(t, 4.0) < 0.5:
				_r(180 + fmod(t, 4.0) * 80.0, 40, 6, 6, Color(1, 0.95, 0.7, 0.8))  # headlights, too fast
		"hall_jan":
			_paint_hall(true)
			_r(30, 100, 22, 44, Color("c8d0e0"))  # the front door, wide open. snow outside.
			_r(30, 140, 60, 4, Color("e8ecf4"))  # snow blown in
			_r(318, 100, 24, 44, Color("140c14"))  # her door, open. dark inside.
			_r(330, 112, 10, 8, Color(1.0, 0.6, 0.8, 0.5 + 0.2 * sin(t * 3.0)))  # her screen, still on
		"road":
			_paint_road()
	if room == "apartment" and flags.has("dark"):
		canvas.draw_rect(Rect2(0, 0, W, H), Color.BLACK)
		return
	_paint_dad()
	if flags.has("sirens") and room != "road":
		canvas.draw_rect(Rect2(0, 0, W, H), Color(0.9, 0.1, 0.1, 0.1) if fmod(t, 0.8) < 0.4 else Color(0.1, 0.2, 0.9, 0.1))
	if near != "" and not box.visible and choices.is_empty() and not locked:
		for o in objs:
			if o["id"] == near:
				_r(float(o["x"]) - 9, 70, 18, 11, Color(0, 0, 0, 0.7))
				canvas.draw_string(get_theme_default_font(), Vector2(round(float(o["x"]) - 6 - cam), 79), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
	# Pip rebuilt this memory: it flickers a little at the edges.
	if randf() < 0.03:
		canvas.draw_rect(Rect2(0, randi() % H, W, 1), Color(1, 0.6, 0.8, 0.25))


func _paint_dad() -> void:
	var x: float = round(px - cam)
	var y := 104.0
	var leg := int(step_t * 6.0) % 2 if step_t > 0.0 else -1
	canvas.draw_rect(Rect2(x - 5, y + 28, 4, 12 if leg != 0 else 11), PANTS)
	canvas.draw_rect(Rect2(x + 1, y + 28, 4, 12 if leg != 1 else 11), PANTS)
	canvas.draw_rect(Rect2(x - 7, y + 11, 14, 18), HOODIE)
	canvas.draw_rect(Rect2(x - 7 + (11 if face > 0 else 0), y + 14, 3, 12), HOODIE.darkened(0.2))
	canvas.draw_rect(Rect2(x - 4, y, 9, 11), SKIN)
	canvas.draw_rect(Rect2(x - 5, y - 2, 11, 4), HAIR)
	canvas.draw_rect(Rect2(x - 5, y, 2 if face > 0 else 1, 5), HAIR)
	if mem == "2020-01-09" and not flags.has("phones_off"):  # headphones
		canvas.draw_rect(Rect2(x - 6, y - 4, 13, 2), Color("1c1c22"))
		canvas.draw_rect(Rect2(x - 7, y + 2, 3, 6), Color("1c1c22"))
		canvas.draw_rect(Rect2(x + 5, y + 2, 3, 6), Color("1c1c22"))
	# Glasses that catch the screen light. No eyes.
	canvas.draw_rect(Rect2(x + (0 if face > 0 else -4), y + 4, 4, 2), Color(0.75, 0.85, 0.95, 0.9))


func _paint_office() -> void:
	_r(0, 0, 320, 180, Color("23202c"))
	_r(0, 144, 320, 36, Color("2e2a26"))
	_r(180, 30, 40, 36, Color("0e1424"))  # night window
	_r(199, 30, 2, 36, Color("3a3646"))
	_r(40, 112, 70, 6, Color("5a4232"))  # desk
	_r(44, 118, 4, 26, Color("4a3628"))
	_r(102, 118, 4, 26, Color("4a3628"))
	var glow := Color(0.55, 0.9, 0.6) if room == "office" else Color(0.7, 0.8, 1.0)
	_r(56, 96, 28, 16, Color("101418"))  # laptop
	_r(58, 98, 24, 12, glow.darkened(0.55))
	_r(60, 104, 6, 4, glow)
	_r(68, 101, 6, 7, glow)
	_r(76, 99, 4, 9, glow)
	_r(146, 106, 8, 7, Color("d8d0c4"))  # mug
	_r(222, 70, 18, 22, Color("f4efe4"))  # June's drawing
	_r(227, 75, 8, 8, Color("f39ac0"))
	_r(296, 100, 18, 44, Color("3e3428"))  # door
	_r(0, 0, 320, 180, Color(0.1, 0.25, 0.15, 0.06 + 0.02 * sin(t * 3.0)))


func _paint_hall(night: bool) -> void:
	var wall := Color("1a1820") if night else Color("2c2834")
	_r(0, 0, room_w, 180, wall)
	_r(0, 144, room_w, 36, Color("231f1c") if night else Color("3a3029"))
	for i in 4:
		var fx := 70.0 + i * 34.0
		_r(fx, 60, 22, 18, Color("6a5a48"))
		_r(fx + 2, 62, 18, 14, Color("a89a88") if not night else Color("4a443c"))
		if i == 3:
			_r(fx + 12, 62, 7, 14, Color("6a5a48"))  # the cut-out one
	if night:
		_r(30, 100, 22, 44, Color("2a2620"))  # front door, ajar
		_r(50, 100, 3, 44, Color("8090b0"))
		var dx := 330.0
		_r(dx - 12, 100, 24, 44, Color("3a2a34"))
		_r(dx - 12, 142, 24, 2, Color(1.0, 0.55, 0.8, 0.6 + 0.2 * sin(t * 2.0)))  # pink light under the door
		_r(0, 0, room_w, 180, Color(0, 0, 0.05, 0.35))
	else:
		_r(door_x - 12, 100, 24, 44, Color("6a4a5a"))
		_r(door_x - 8, 110, 16, 8, Color("f4efe4"))  # crayon sign
		_r(door_x - 6, 112, 4, 4, Color("f39ac0"))
		_r(door_x + 1, 112, 5, 4, Color("8fdcc0"))


func _paint_living() -> void:
	_r(0, 0, 480, 180, Color("2a2430"))
	_r(0, 144, 480, 36, Color("3b2e2a"))
	_r(320, 40, 44, 40, Color("1c2440"))  # window
	_r(341, 40, 2, 40, Color("3a3646"))
	_r(80, 84, 20, 60, Color("2e5a3a"))  # tree
	_r(72, 104, 36, 40, Color("2e5a3a"))
	for i in 6:
		var on := int(t * 2.0 + i) % 2 == 0
		_r(76 + (i * 7) % 30, 92 + i * 8, 2, 2, Color("f7d06a") if on else Color("6a5a30"))
	_r(86, 136, 10, 8, Color("c04a5a"))  # one present
	_r(230, 112, 46, 6, Color("4a3a30"))  # desk
	_r(236, 92, 30, 20, Color("101418"))  # monitor
	_r(238, 94, 26, 16, Color("f8c0d8"))
	_r(246, 98, 10, 9, Color("f39ac0"))
	_r(244, 122, 12, 22, Color("f39ac0"))  # June from behind, pink sweater
	_r(245, 112, 10, 10, Color("3a2a22"))  # her hair
	_r(0, 0, 480, 180, Color(1.0, 0.6, 0.8, 0.04))


func _paint_outside() -> void:
	_r(0, 0, 520, 180, Color("0c1020"))
	_r(0, 150, 520, 30, Color("d8dce8"))
	_r(360, 70, 120, 80, Color("2a2a34"))  # the house
	_r(350, 56, 140, 16, Color("1e1e28"))
	_r(380, 96, 24, 20, Color("101018"))
	var lit := Color(1.0, 0.6, 0.8, 0.85 + 0.1 * sin(t * 2.0))
	_r(430, 96, 24, 20, lit)  # June's window, still lit
	_r(438, 102, 8, 8, Color("f39ac0").lightened(0.2))  # Pip, watching
	_r(440, 104, 1, 1, INK)
	_r(443, 104, 1, 1, INK)
	_r(20, 132, 50, 18, Color("3a3e4a"))  # car
	_r(28, 124, 30, 10, Color("2e323c"))
	for s in snow:
		_r(s.x, s.y, 1, 1, Color(1, 1, 1, 0.8))


func _paint_apartment() -> void:
	_r(0, 0, 320, 180, Color("1c1c22"))
	_r(0, 144, 320, 36, Color("26241f"))
	_r(120, 36, 36, 30, Color("101626"))  # window, night
	_r(137, 36, 2, 30, Color("2a2a36"))
	_r(14, 132, 70, 12, Color("5a5a66"))  # mattress on the floor
	_r(16, 128, 22, 6, Color("8a8a96"))
	_r(70, 122, 24, 22, Color("6a5440"))  # the unpacked box
	_r(73, 114, 18, 9, Color("c04a5a"))  # the present
	_r(81, 114, 2, 9, Color("f7d06a"))
	if flags.has("opened"):
		_r(98, 112, 16, 12, Color("fdfaf2"))  # the drawing, leaning on the wall
		_r(102, 115, 4, 4, Color("f39ac0"))
	_r(156, 141, 8, 3, Color("0e0e12"))  # phone on the floor
	if fmod(t, 3.0) < 0.3 and not flags.has("dark"):
		_r(157, 141, 6, 1, Color("8fdcc0"))  # it lights up
	_r(222, 134, 40, 10, Color("3a3028"))  # low table
	_r(228, 120, 28, 14, Color("101418"))  # laptop
	_r(230, 122, 24, 10, Color(0.45, 0.55, 0.85, 0.7))
	_r(0, 0, 320, 180, Color(0.2, 0.25, 0.5, 0.05))


func _paint_road() -> void:
	_r(0, 0, 520, 180, Color("0a0c18"))
	_r(0, 150, 520, 30, Color("d8dce8"))
	_r(0, 140, 140, 40, Color("2a2a30"))  # the big road
	for k in 5:
		_r(8 + k * 28, 158, 12, 2, Color("c8b040"))
	_r(150, 60, 3, 90, Color("3a3a44"))  # streetlight
	_r(146, 58, 12, 4, Color("f0e0a0"))
	_r(0, 0, 520, 180, Color(1, 0.9, 0.6, 0.03))
	# A car in the ditch, hazards blinking.
	_r(40, 126, 48, 16, Color("40404a"))
	_r(48, 118, 28, 10, Color("34343c"))
	if fmod(t, 1.0) < 0.5:
		_r(40, 130, 3, 3, Color("ffa020"))
		_r(85, 130, 3, 3, Color("ffa020"))
	# Police lights, everywhere.
	var red := fmod(t, 0.6) < 0.3
	var glow := Color(0.9, 0.1, 0.1) if red else Color(0.1, 0.2, 0.95)
	canvas.draw_rect(Rect2(0, 0, W, H), Color(glow, 0.07))  # the whole night flashes, softly
	for k in 4:  # brighter near the lights
		_r(100 - 30 - k * 18, 100 - k * 14, 74 + k * 36, 60 + k * 28, Color(glow, 0.05))
	_r(100, 132, 14, 4, Color("e02020") if red else Color("2050f0"))
	# Biscuit, sitting by himself.
	_r(224, 138, 12, 10, Color("c8742e"))
	_r(232, 132, 7, 7, Color("c8742e"))
	_r(236, 137, 3, 2, Color("ff5ea8"))  # her mitten
	# Home, back there. Door still open.
	_r(430, 70, 90, 80, Color("22222c"))
	_r(450, 110, 14, 40, Color("c8d0e0"))
	for s in snow:
		_r(s.x, s.y, 1, 1, Color(1, 1, 1, 0.8))


func _build_paper() -> void:
	paper = ColorRect.new()
	paper.color = Color("e8e2d2")
	paper.size = Vector2(440, 268)
	paper.position = Vector2(100, 4)
	paper.rotation = -0.02
	paper.visible = false
	add_child(paper)
	var ink := Color("2a2622")
	var specs := [["THE RIVERSIDE COURIER", Vector2(0, 6), 16, true], ["Saturday, January 11, 2020", Vector2(0, 26), 16, true],
		["GIRL, 8, KILLED BY", Vector2(0, 48), 32, true], ["DRUNK DRIVER", Vector2(0, 82), 32, true]]
	for sp in specs:
		var l := Label.new()
		l.text = sp[0]
		l.position = sp[1]
		l.size = Vector2(440, 30)
		if sp[3]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", sp[2])
		l.add_theme_color_override("font_color", ink)
		paper.add_child(l)
	var rule := ColorRect.new()
	rule.color = ink
	rule.position = Vector2(16, 46)
	rule.size = Vector2(408, 2)
	paper.add_child(rule)
	var photo := ColorRect.new()  # her school photo. too grainy to make out.
	photo.color = Color("9a948a")
	photo.position = Vector2(18, 124)
	photo.size = Vector2(84, 100)
	paper.add_child(photo)
	var head := ColorRect.new()
	head.color = Color("6e6a62")
	head.position = Vector2(46, 146)
	head.size = Vector2(28, 30)
	paper.add_child(head)
	var shoulders := ColorRect.new()
	shoulders.color = Color("6e6a62")
	shoulders.position = Vector2(34, 180)
	shoulders.size = Vector2(52, 44)
	paper.add_child(shoulders)
	var body := Label.new()
	body.text = "An 8-year-old girl was struck on Route 9 shortly before midnight while walking her dog. Her father told police he did not hear her leave the house. The driver, D.H., 34, had twice the legal limit."
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.position = Vector2(114, 118)
	body.size = Vector2(316, 140)
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", ink)
	body.add_theme_constant_override("line_spacing", -3)
	paper.add_child(body)


func _newspaper() -> void:
	await get_tree().create_timer(0.6).timeout
	paper.visible = true
	paper.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(paper, "modulate:a", 1.0, 1.2)
	await tw.finished
	paper_wait = true
	while paper_wait:
		await get_tree().process_frame
	paper.visible = false
	_end("He didn't hear the door.", "That's the one nobody remembers. ...He remembered it every day after. He just never wrote it down. After that, he only wrote about one person. 2020-02-14.")
