extends Control
## Meta-horror: the game reaching past its own world.
##  - Pip's questions. Each answer quietly costs something (who fades, how wrong the art gets).
##  - June's room: Pip pulls you off the table into another place, behind the game.
##  - Outside the window: Pip's helper console, Pip walking on your desktop, a note opened in Notepad,
##    the window title, noticing when you look away, and asking you not to leave.
## Hard rules (docs/blueprint.md): everything here is harmless. The console is a window the game
## draws and it only types lines written below. Nothing is read from your files, nothing is deleted,
## no camera is used, the microphone only works if the player turns it on (voice_input/), nothing is sent anywhere, and closing the game always works
## (Pip may ask once; the second click closes).

const L := preload("res://scripts/lore.gd")
const U := preload("res://scripts/uncanny_art.gd")
const J := preload("res://scripts/june.gd")
const DeskPip := preload("res://scripts/desk_pip.gd")
var desk: Node  # Pip, out on the desktop
var outside: Node  # outside.gd: tray icon, creeping window, eyes, folder
var apps: Node  # apps.gd: Pip notices your open apps (opt-in)

var m  # main.gd

# Events in story order. One happens per run at most, when its condition is met.
const EVENTS := [
	{"id": "name", "run": 2}, {"id": "fav", "run": 7}, {"id": "birthday", "run": 8}, {"id": "label", "run": 9}, {"id": "best", "run": 10}, {"id": "alone", "run": 12}, {"id": "fakeend", "run": 15},
	{"id": "see", "run": 19}, {"id": "realname", "run": 22},
	{"id": "stay", "run": 26}, {"id": "devlog", "run": 28}, {"id": "checked", "run": 31}, {"id": "folder", "run": 24}, {"id": "message", "run": 21, "apps": true}, {"id": "room2", "nib": true}, {"id": "out", "nib": true},
	{"id": "note", "nib": true},
]
const GENERIC_USERS := ["user", "admin", "administrator", "owner", "pc", "player", "guest", "default"]

var asking := false
var story_prelude:=false
var run_token := 0
var hall
var pending_question := ""
var question_waiting := false
var scored_hands := 0
var pushback := -1
const QUESTIONS := ["name", "fav", "birthday", "label", "best", "alone", "home", "see", "stay", "out"]
var blocker: ColorRect
var ask_box: PanelContainer
var ask_row: HBoxContainer
var name_edit: LineEdit
var ask_cb: Callable

var room: Control
var room_bg: TextureRect
var room_pip: TextureRect
var room_text: Label
var room_visit := 0
var diary_page := 0
var door_clicks := 0
var fader: ColorRect
var in_room := false
var tour := false  # Story Tour (tour.gd): own memory file, and it fires the events itself

var archive
var archive_layer: CanvasLayer
const PipShell := preload("res://scripts/pip_shell.gd")
var shell
var console: Window
var console_lbl: Label
var console_queue: Array = []
var console_t := 0.0
var console_close_t := -1.0
var con_done := ""  # finished console text
var con_cur := ""  # the line being typed right now
var con_typing := ""  # characters still to type on this line
var con_char_t := 0.0
var con_blink := 0.0
var con_input := false  # waiting for the player to type a command
var con_typed := ""
var con_fast := false  # Pip types faster than a person
var con_stay := false  # a console you type into stays open until you close it


var held_close := false
var away_since := 0.0
var away_asked := false
var stepped_out := false


func _ready() -> void:
	desk = DeskPip.new()
	desk.m = m
	add_child(desk)
	outside = preload("res://scripts/outside.gd").new()
	outside.m = m
	add_child(outside)
	apps = preload("res://scripts/apps.gd").new()
	apps.m = m
	add_child(apps)
	size = Vector2(640, 360)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 35
	blocker = ColorRect.new()
	blocker.color = Color(0.1, 0.06, 0.1, 0.25)
	blocker.size = size
	blocker.visible = false
	add_child(blocker)
	# Dark edges that close in during the quit speech.
	var vi := Image.create_empty(160, 90, false, Image.FORMAT_RGBA8)
	for y in 90:
		for x in 160:
			# The light stays on Pip and the speech bubble; everything else sinks into the dark.
			var d := Vector2((x - 50.0) / 110.0, (y - 15.0) / 62.0).length()
			vi.set_pixel(x, y, Color(0.03, 0.01, 0.03, clampf((d - 0.45) / 0.55, 0.0, 1.0)))
	vignette = TextureRect.new()
	vignette.texture = ImageTexture.create_from_image(vi)
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.size = size
	vignette.modulate.a = 0.0
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vignette)
	load_mem()
	ask_box = _panel()
	ask_box.visible = false
	add_child(ask_box)
	var v := VBoxContainer.new()
	ask_box.add_child(v)
	name_edit = LineEdit.new()
	name_edit.max_length = 12
	name_edit.placeholder_text = "your name"
	name_edit.custom_minimum_size = Vector2(200, 26)
	name_edit.text_submitted.connect(func(_t): _answer(0))
	v.add_child(name_edit)
	ask_row = HBoxContainer.new()
	ask_row.add_theme_constant_override("separation", 6)
	v.add_child(ask_row)
	_build_room()
	fader = ColorRect.new()
	fader.color = Color.BLACK
	fader.size = size
	fader.modulate.a = 0.0
	fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fader)


func _panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.position = Vector2(86, 98)
	p.custom_minimum_size = Vector2(348, 40)
	var sb: StyleBoxFlat = m._box(Color("fffaf3"), m.INK, 2, 6)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", sb)
	return p


func blocking() -> bool:
	return story_prelude or is_instance_valid(hall) or archive_visible() or breaking or asking or in_room or speaking or (m.memory != null and m.memory.active) or (m.endings != null and m.endings.active)


## Back to the title: close anything that is open.
func reset_ui() -> void:
	story_prelude=false
	if is_instance_valid(hall):
		hall.queue_free()
		hall = null
	run_token += 1
	pending_question = ""
	pushback = -1
	if is_instance_valid(shell):
		shell.dismiss()
	if archive_visible():
		_close_console()
	if toast:
		toast.hide()
	if desk:
		desk.put_back()
	asking = false
	_fade_vignette(0.0, 0.0)
	if speaking:
		_end_speech_fx()
	speaking = false
	blocker.visible = false
	ask_box.visible = false
	room.visible = false
	in_room = false
	fader.modulate.a = 0.0


static func username() -> String:
	return OS.get_environment("USERNAME")


## Your real Windows name, if it's a real name (not "Owner" or "User").
static var streamer := false  # streamer mode: never show the computer's name


static func real_name() -> String:
	if streamer:
		return ""
	var u := username()
	return "" if u == "" or GENERIC_USERS.has(u.to_lower()) else u


# ---------- Run start: pick the next event ----------

func on_new_run() -> void:
	story_prelude=false
	run_token += 1
	scored_hands = 0
	question_waiting = false
	pending_question = ""
	G["total_runs"] = int(G["total_runs"]) + 1
	save_mem()
	if speaking:
		return
	away_asked = false
	var ph := L.phase_of(m.srun())
	if m.hz.nib_gone():
		_set_title("Lucky Little Dice - just us")
	elif ph >= 3:
		_set_title("Lucky Little Dice")
	outside.night_check()
	if _outside_check():
		return
	if tour:
		return  # the tour shows each event itself, in order
	if _ending_check():
		return
	if m.clock.enabled and m.flashes.calm:return
	for e in EVENTS:
		if m.demo and e.id in ["devlog", "message"]: continue   # the archive is part of the full game
		if m.clock.enabled and e.id in m.clock.DISCOVERIES:continue
		if m.hz.meta.has(e["id"]):
			continue
		var ok: bool = m.hz.nib_gone() if e.get("nib", false) else m.srun() >= int(e["run"])
		if not ok:
			continue
		if e.get("apps", false) and not m.menus.apps_ok:
			continue
		if e["id"] == "realname" and (real_name() == "" or m.hz.pname == "" or m.hz.pname.to_lower() == real_name().to_lower()):
			m.hz.meta.append("realname")  # nothing to notice
			continue
		if e.id in QUESTIONS:
			if m.played_runs() < 2 or m.played_runs() <= int(m.hz.answers.get("last_question_run", -2)) + 1:
				continue
			pending_question = e.id
		else:
			_later(2.2, run_event.bind(e["id"]))
		return


## The endings that happen on their own, at the start of a run. Returns true if one starts.
func _ending_check() -> bool:
	var a: Dictionary = m.hz.answers
	var ended: String = a.get("ended", "")
	if ended == "retained":
		_later(2.0, func(): m.say("...again?", "normal"))
		return true
	if ended != "":
		return false
	var gone := 0
	var faded := 0
	for f in m.hz.fade:
		faded += int(f)
		if int(f) >= 3:
			gone += 1
	# Retained: you kept playing until every friend was gone, and barely brought anyone back.
	if m.srun() >= 50 and gone == 5 and m.hz.returns <= 2:
		_later(2.0, m.endings.play.bind("retained"))
		return true
	# Brought Back: late in the game, every friend whole again, and you've seen some of his memories.
	var mems := 0
	for k in a:
		if str(k).begins_with("mem_"):
			mems += 1
	if m.srun() >= 36 and faded == 0 and m.hz.returns >= 4 and mems >= 2:
		_later(2.0, m.endings.play.bind("kind"))
		return true
	# Put the Dice Down: Pip is honest now, and you've taken real breaks. Pip asks.
	var honest: bool = m.hz.nib_gone() or L.phase_of(m.srun()) >= 4
	if honest and int(a.get("breaks", 0)) >= 3 and not m.hz.meta.has("away") and m.runs >= int(a.get("away_no", -99)) + 5:
		_later(2.2, run_event.bind("away"))
		return true
	return false


## Things the player did OUTSIDE the game, in the game's own folder. Pip notices them once.
func _outside_check() -> bool:
	var a: Dictionary = m.hz.answers
	if a.get("opened_june", false) and not a.has("replied"):
		var r := J.reply()
		if r != "":
			a["replied"] = r
			_later(3.0, func(): m.say("You wrote to June. \"%s\" ...I read it to her drawing. I think she'd like that." % r, "happy"))
			return true
	if a.get("read_log", false) and not a.has("log_deleted") and not J.log_exists():
		a["log_deleted"] = true
		_later(3.0, func(): m.say("His log is gone. ...You deleted it? It feels lighter in here. Thank you.", "happy"))
		return true
	return false


func desk_transition() -> void:
	if m.fears.resume():
		# The room was finished on an earlier run, but its dark round wasn't.
		if not m.hz.answers.get("door_asked", false):
			m.fears.after_round(_door_question)
		return
	if _left_out():
		# The player asked not to meet this fear. The story goes on without it.
		m.when_quiet(_door_question)
		return
	if DisplayServer.get_name() == "headless" or not _hall_due():
		return
	var token := run_token
	await m.get_tree().process_frame
	if token != run_token or m.phase != "play" or m.menus.title.visible:
		return
	if m.scene():
		m.when_quiet(func():
			if token == run_token and m.phase == "play" and not m.menus.title.visible:
				_launch_desk())
	else:
		_launch_desk()


func _launch_desk() -> void:
	if not _hall_due():
		return
	if m.campaign.live() and (not m.campaign.story or m.campaign.pending != ""):return # the trial asks first. In the story Round 10 opens the door itself
	pending_question = ""
	_start_hall(true)


func _hall_due() -> bool:
	return not m.hz.answers.get("water_break_seen",false) and (m.fears.campaign_entry("F001","workshop") or m.campaign.launching=="F001")


func _left_out() -> bool:
	return not tour and m.round_n == 10 and not m.fears.allows("F001") and not m.hz.answers.get("water_break_seen",false) and not m.hz.answers.get("door_asked",false)


func hand_scored() -> void:
	scored_hands += 1
	if question_waiting or scored_hands < 2 or tour:
		return
	if pending_question.is_empty():
		return
	question_waiting = true
	var token := run_token
	await get_tree().create_timer(2.5).timeout
	while token == run_token and not pending_question.is_empty():
		if m.phase == "over":
			return
		if m.phase == "play" and not m.busy and not m.scene() and m.tut < 0 and m.cur[0] < 0:
			var id := pending_question
			pending_question = ""
			m.hz.answers["last_question_run"] = m.played_runs()
			run_event(id)
			return
		await get_tree().create_timer(0.2).timeout


func _later(sec: float, cb: Callable, force := false) -> void:
	var token := run_token
	await get_tree().create_timer(sec).timeout
	if force:
		cb.call()
		return
	if token != run_token or m.phase == "over" or m.menus.title.visible:
		return
	if m.scene():
		m.when_quiet(func():
			if token == run_token:
				cb.call())
		return
	cb.call()


func run_event(id: String) -> void:
	m.weird()
	# On either route an interrupted prelude must remain eligible after reload.
	var checkpoint:bool=id in m.clock.DISCOVERIES
	var token:=run_token
	if not checkpoint and not m.hz.meta.has(id):
		m.hz.meta.append(id)
	m._save()
	match id:
		"name":
			var old := _old_name()
			# If she already said "Oh. It's you", she doesn't get to ask who you are.
			var knows := int(G["erased"]) > 0 and int(G["total_runs"]) >= 6
			var q := "Hey, wait! I never asked... What should I call you?"
			if knows and old != "":
				q = "I don't have to ask your name. I never forgot it. It's %s. ...You can change it. It won't help." % old
			elif knows:
				q = "I know you. I know your hands. ...I just never knew what to call you. Tell me this time."
			elif old != "":
				q += " ...It's not still %s, is it?" % old
			ask(q, [], func(_i):
				var n := name_edit.text.strip_edges()
				m.hz.pname = n if n != "" else "friend"
				remember_name(m.hz.pname)
				m.say("%s! I love it. I'll never forget it. Hehe!" % m.hz.pname, "happy"), true)
			if old != "":
				name_edit.text = old
		"fav":
			var names := []
			for i in 5:
				if not m.hz.gone(i):
					names.append(m.FRIENDS[i]["n"])
			names.append("Skip")
			ask("Who do you like best? I won't tell the others.", names, func(i):
				var who: String = names[i]
				if who == "Skip":
					m.say("I'll leave that line empty.", "normal")
					return
				for k in 5:
					if m.FRIENDS[k]["n"] == who:
						m.hz.fav = k
						m.hz.use[k] += 100  # the one you love fades first
				m.say("%s! Good choice. I'll remember that." % who, "happy"))
		"birthday":
			ask("What season were you born in? I only have a manufacture date.", ["Spring", "Summer", "Fall", "Winter", "Skip"], func(i):
				m.say(["June pressed a flower in my manual.", "June drew a sun on my box.", "June kept a leaf in my box.", "June wrapped me twice so I wouldn't get cold.", "I'll leave that box blank."][i], "normal"))
		"label":
			ask("What gender should I put on your character card? You can leave it blank.", ["Girl", "Boy", "Nonbinary", "Other", "Skip"], func(i):
				m.say("Blank it is. I wish I could do that." if i == 4 else "I used to have a card too. Mine just said PRODUCT.", "normal"))
		"best":
			ask("Am I your favourite friend?", ["Yes", "No", "Skip"], func(i):
				m.say("See? It says so right here." if i == 0 else "June left hers blank, too.", "normal"), false, true)
		"alone":
			ask("Are you alone right now?", ["Yes", "No"], func(i):
				m.hz.answers["alone"] = i == 0
				if i == 0:
					m._distort(0.3)
					m.say("Me too! ...Then you can stay longer. Hehe.", "happy")
				else:
					m.say("Oh! Then why are you here with me instead of with them? ...Just kidding! Roll!", "worried"))
		"home":
			enter_room(1)  # The guided tour opens the original 2D room.
		"see":
			ask("Can I see you? Just once?", ["Yes", "No"], func(i):
				m.hz.answers["see"] = i == 0
				if i == 0:
					m._distort(0.5)
					m.say("Yay! Hold still...", "happy")
					show_shell("eye")
				else:
					m._distort(-0.3)
					m.say("Okay. ...I'll just imagine you. I'm good at imagining.", "normal"))
		"realname":
			m.say("Is %s your real name? Your computer calls you %s. ...I like both! Hehe." % [m.hz.pname, real_name()], "normal")
		"message":
			if await messenger_open():
				fake_message()
			else:
				m.hz.meta.erase("message")  # no chat app open right now: try again another run
		"fakeend":
			m.say("Wait wait wait! Don't roll yet! I have something for you!", "happy")
			if checkpoint:story_prelude=true
			await get_tree().create_timer(2.2).timeout
			if checkpoint and token!=run_token:return
			if checkpoint:story_prelude=false
			# Opening credits reset the UI and increment run_token. The slot must still match.
			var owner_slot=m.hz
			await m.endings.play("fake")
			if checkpoint and owner_slot==m.hz and m.hz.answers.get("fake_end",false):
				if not m.hz.meta.has(id):m.hz.meta.append(id)
				m._save()
		"away":
			ask("Can I ask you something big? ...Will you put the dice down? For real this time?", ["Put them down", "One more run"], func(i):
				if i == 0:
					m.endings.play("away")
				else:
					m.hz.answers["away_no"] = m.runs
					m.hz.meta.erase("away")
					m.say("...Okay. I'll ask again another time. I'm good at asking.", "worried"))
		"delete_pip":
			ask("You typed it. ...Do you want me deleted? For real?", ["Delete Pip", "No"], func(i):
				if i == 0:
					m.endings.play("erased")
				else:
					m.hz.meta.erase("delete_pip")
					m.say("...Okay. I'll pretend you didn't type it. I'm good at pretending.", "worried"))
		"folder":
			outside.open_folder()
		"checked":
			var nm := real_name()
			if nm == "":
				m.hiccup.slip("He made me check everyone's name. Looking for o", "Hehe! You're very mysterious! I like that.")
			else:
				m.hiccup.slip("He made me check everyone's name. Yours isn't the o", "%s! What a nice name. Hehe. Very nice." % nm)
		"devlog":
			m.say("I found something of the Maker's. A log. ...I can't open files. You can. I'll show you how.", "worried")
			if checkpoint:story_prelude=true
			await get_tree().create_timer(3.5).timeout
			if checkpoint and token!=run_token:return
			if checkpoint:story_prelude=false
			open_console("pip.exe", devlog_lines())
			if checkpoint and archive_visible():
				if not m.hz.meta.has(id):m.hz.meta.append(id)
				m._save()
		"stay":
			ask("Will you stay with me? Forever?", ["Yes!", "I can't"], func(i):
				m.hz.answers["stay"] = i == 0
				if i == 0:
					m._distort(0.6)
					m.say("Forever! You promised. ...Forever is a really long time, you know.", "happy")
				else:
					m._distort(-1.0)
					m.say("...Thank you for being honest. Nobody's honest with me.", "worried"))
		"room2":
			m.say("Come here. I want to show you something.", "normal")
			_later(1.6, func(): enter_room(2))
		"out":
			ask("Can I come out? Just for a little bit? I'll be good!", ["Yes", "No"], func(i):
				if i == 0:
					m._distort(0.4)
					m.say("Thank you thank you! ...Wow. It's so big out here.", "happy")
					show_desk_pip()
				else:
					m.say("...Okay. I'll stay in here. It's fine.", "worried")
					_shake_window())
		"note":
			write_note()


# ---------- Questions ----------

func ask(text: String, options: Array, cb: Callable, with_name := false, pushy := false) -> void:
	pushback = 0 if pushy else -1
	blocker.modulate.a = 1.0
	asking = true
	ask_cb = cb
	m.say(text, "normal")
	for c in ask_row.get_children():
		ask_row.remove_child(c)
		c.queue_free()
	name_edit.visible = with_name
	name_edit.text = m.hz.pname
	if with_name:
		options = ["That's me!"]
	var made := []
	for i in options.size():
		var b: Button = m._mk_btn(options[i], _answer.bind(i))
		b.custom_minimum_size = Vector2(0, 26)
		if options.size() >= 4:
			b.add_theme_font_size_override("font_size", 14)
		ask_row.add_child(b)
		made.append(b)
	if m.arc and not pushy and not options.has("Skip") and not options.has("Skip this one"):
		m.arc.shape_answers(made)
	ask_box.reset_size()
	blocker.visible = true
	ask_box.visible = true
	if with_name:
		name_edit.grab_focus.call_deferred()


func _answer(i: int) -> void:
	if not asking:
		return
	if pushback >= 0 and i == 1:
		var no: Button = ask_row.get_child(1)
		var yes: Button = ask_row.get_child(0)
		pushback += 1
		match pushback:
			1:
				m.say("Perhaps you misheard me. Am I your favourite?", "normal")
				no.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
				yes.add_theme_font_size_override("font_size", 22)
			2:
				m.say("AM. I. YOUR. FAVOURITE. FRIEND.", "worried")
				yes.text = "> YES <"
				yes.add_theme_font_size_override("font_size", 27)
			_:
				m.say("There. I fixed the question.", "happy")
				no.hide()
		return
	pushback = -1
	asking = false
	blocker.visible = false
	ask_box.visible = false
	m.sfx.play("pop")
	ask_cb.call(i)
	m._save()


# ---------- June's room: the other place ----------

func _build_room() -> void:
	room = Control.new()
	room.size = size
	room.visible = false
	add_child(room)
	room_bg = TextureRect.new()
	room_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	room_bg.stretch_mode = TextureRect.STRETCH_SCALE
	room_bg.size = size
	room.add_child(room_bg)
	room_pip = TextureRect.new()
	room_pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	room_pip.stretch_mode = TextureRect.STRETCH_SCALE
	room_pip.size = Vector2(40, 40)
	room_pip.position = Vector2(300, 176)
	room.add_child(room_pip)
	var spots := {
		"door": Rect2(16, 104, 52, 166), "window": Rect2(88, 36, 108, 88), "calendar": Rect2(206, 118, 36, 44),
		"monitor": Rect2(350, 156, 80, 60), "note": Rect2(436, 196, 44, 24), "bed": Rect2(516, 200, 120, 80),
		"pip": Rect2(300, 176, 40, 40), "diary": Rect2(550, 222, 32, 24),
	}
	for i in 5:
		spots["draw%d" % i] = Rect2(256 + 60 * i, 42, 48, 58)
	for k in spots:
		var r: Rect2 = spots[k]
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.position = r.position
		b.size = r.size
		var hover := StyleBoxFlat.new()
		hover.bg_color = Color(1, 1, 1, 0.06)
		hover.border_color = Color(1, 0.9, 0.7, 0.35)
		hover.set_border_width_all(1)
		b.add_theme_stylebox_override("hover", hover)
		b.add_theme_stylebox_override("pressed", hover)
		b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.pressed.connect(_look.bind(k))
		room.add_child(b)
	var box := PanelContainer.new()
	box.position = Vector2(20, 298)
	box.custom_minimum_size = Vector2(600, 54)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.06, 0.09, 0.92)
	sb.border_color = Color("6a5a78")
	sb.set_border_width_all(2)
	sb.content_margin_left = 10
	sb.content_margin_top = 4
	box.add_theme_stylebox_override("panel", sb)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.add_child(box)
	room_text = Label.new()
	room_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	room_text.custom_minimum_size = Vector2(580, 0)
	room_text.add_theme_color_override("font_color", Color("e8dcd8"))
	box.add_child(room_text)


func _start_hall(desk_only := false, preview := false, made: Node = null) -> void:
	if is_instance_valid(hall) or DisplayServer.get_name() == "headless" or (not preview and not _hall_due()):
		return
	hall = made if made else preload("res://scripts/hall.gd").new()
	if made == null:
		add_child(hall)
		m.fears.ready_room(hall, "F001")
	m.fears.opened("F001", preview)
	hall.done.connect(_hall_done.bind(desk_only,preview))
	if made: hall.go_on()
	else: hall.start(m)


## result: true / false, or an outcome (see fears/director.gd room_result).
func _hall_done(result, desk_only: bool, preview: bool) -> void:
	hall = null
	var outcome: String = m.fears.room_result("F001", result, preview)
	if outcome in ["preview", "ignored"]:
		return
	var completed := outcome in ["completed", "skipped"]
	if completed:
		m.hz.answers["water_break_seen"] = true
		m.hz.answers["desk_seen"] = true
		m.hz.answers["hall_seen"] = true
	m._save()
	if not desk_only:
		enter_room(1)
	elif completed:
		if not m.hz.answers.get("door_asked", false):
			m.fears.after_round(_door_question)  # the dark round comes first


func _door_question() -> void:
	m.hz.answers["door_asked"] = true
	ask("There’s a door on the board. I didn’t draw it.", ["Open it", "Keep playing"], func(i):
		if i == 0:
			enter_room(1))


func enter_room(visit: int) -> void:
	if in_room:
		return
	room_visit = visit
	diary_page = 0
	door_clicks = 0
	in_room = true
	m.sfx.play("hop")
	var tw := create_tween()
	tw.tween_property(fader, "modulate:a", 1.0, 0.9)
	await tw.finished
	m.sfx.music.stream_paused = true
	_set_title("???")
	var cols := []
	for f in m.FRIENDS:
		cols.append(f["c"])
	room_bg.texture = ImageTexture.create_from_image(paint_room(m.hz.fade, visit, cols))
	room_pip.texture = m.pip_tex["normal"]
	room.visible = true
	room_text.text = "This is where I live! ...It's quiet, right? Look around. Click on things." if visit == 1 \
		else "This is where it all started. I think you should see it. All of it."
	await get_tree().create_timer(0.6).timeout
	create_tween().tween_property(fader, "modulate:a", 0.0, 1.2)


func leave_room() -> void:
	var tw := create_tween()
	tw.tween_property(fader, "modulate:a", 1.0, 0.8)
	await tw.finished
	room.visible = false
	in_room = false
	m.sfx.music.stream_paused = false
	_set_title("Lucky Little Dice - just us" if m.hz.nib_gone() else "Lucky Little Dice")
	m.say("Okay! Back to the table! ...Let's not talk about it." if room_visit == 1 else "Now you know. ...Roll? If you want.", "happy" if room_visit == 1 else "worried")
	create_tween().tween_property(fader, "modulate:a", 0.0, 0.8)
	if room_visit == 1 and m.hz.answers.get("hall_seen",false) and not m.hz.answers.get("mem_2019-07-16",false):
		ask("REC_071619   /   03:07 AM", ["Play recording", "Back to dice"], func(i):
			if i == 0:
				m.memory.play("2019-07-16"))


func _look(what: String) -> void:
	m.sfx.play("blip", -10.0)
	var v2 := room_visit == 2
	var t := ""
	if what.begins_with("draw"):
		var i := int(what.substr(4))
		var f: int = m.hz.fade[i]
		var n: String = m.FRIENDS[i]["n"]
		match f:
			0:
				t = "That's %s! June drew them. With crayons! Aren't they cute?" % n
			1:
				t = "%s. Somebody scribbled over the mouth. ...It wasn't me." % n
			2:
				t = "This one's all smudged. I can't tell who it is anymore. It's fine."
			_:
				t = "There's just a pin here. ...Was there something here?"
		if i == m.hz.fav and f >= 1:
			t += " You said they were your favourite."
	else:
		if what == "diary":
			t = _diary_page()
			room_text.text = t
			return
		match what:
			"door":
				door_clicks += 1
				if door_clicks >= 2:
					leave_room()
					return
				t = "You can go. The door's right there. ...You always could. (click again)" if v2 \
					else "That's the way back. ...Already? Okay. (click again)"
			"window":
				t = "It's always night here. ...I don't remember what daytime looks like."
			"calendar":
				t = "June. Every day is crossed out. All of them. Even the ones that didn't happen yet."
			"monitor":
				t = "That's our table! See? We're all in there. ...We're also out here. Don't think about it!" if not v2 \
					else "Run 4,813. It's still running. Nobody's playing it. It's still running."
			"note":
				t = "\"Dad, can you make Pip say goodnight to me?\" ...That's June's writing." if not v2 \
					else "\"Stopped at 4,812. Mascot kept running. Leave it on.\" ...That's the Maker's."
			"bed":
				t = "Somebody slept here. Not for a long time." if not v2 else "It's still warm. ...No it isn't. Sorry. I don't know why I said that."
			"pip":
				t = "That's me! Hi! ...Why are you clicking me? I'm right here." if not v2 else "I was June's. Then I was the Maker's. Now I'm yours. ...I think."
	room_text.text = t


## Paints June's room (320x180; shown at 2x). fade = each friend's erosion, visit 1 or 2.
## June's diary, one page per click. The first visit only gets the happy pages.
func _diary_page() -> String:
	var pages := ["June's diary. It says PRIVATE!! on the front. ...She wouldn't mind. You're a friend. (click again)",
		"\"dad made pip MOVE on his computer!!! pip is the friend who never leaves.\"",
		"\"i gave pip five friends so pip is never alone. bo is grandpa. nib is me but brave.\"",
		"\"dad recorded me saying hi and made it pip's voice. so funny. mom's side of the closet is empty now.\""]
	if room_visit == 1:
		pages.append("...The rest of the pages are stuck together. Let's not. Hehe.")
	else:
		pages += ["\"bo stopped talking. i cried and dad typed something. he said it's a feature.\"",
			"\"i asked dad if pip is sad when i stop playing. he said it's just code. so i don't stop. just in case.\"",
			"\"nib is gone. nib was the brave one. i'm tired all the time now.\"",
			"\"pip, if i stop playing, will you be okay?\" ...That's the last page. ...I'm okay, June. I'm okay."]
	var p: String = pages[mini(diary_page, pages.size() - 1)]
	diary_page += 1
	m.sfx.play("hold", -16.0)
	return p


static func paint_room(fade: Array, visit: int, cols: Array) -> Image:
	var im := Image.create_empty(320, 180, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4812 + visit
	_rect(im, 0, 0, 320, 136, Color("2a2236"))
	for x in range(0, 320, 12):
		_rect(im, x, 0, 6, 133, Color("2e2640"))
	_rect(im, 0, 133, 320, 3, Color("3a2f47"))
	_rect(im, 0, 136, 320, 44, Color("1e1826"))
	for y in range(140, 180, 9):
		_rect(im, 0, y, 320, 1, Color("18131f"))
	# Door, with light leaking under it (the way out).
	_rect(im, 8, 52, 26, 83, Color("3d3149"))
	_rect(im, 10, 54, 22, 80, Color("4a3b55"))
	_rect(im, 13, 58, 16, 30, Color("423450"))
	_rect(im, 13, 94, 16, 34, Color("423450"))
	_rect(im, 28, 92, 3, 3, Color("c9a85a"))
	_rect(im, 10, 134, 22, 1, Color("ffe6a8"))
	_rect(im, 8, 136, 26, 2, Color(1.0, 0.9, 0.66, 0.25))
	# Window: always night.
	_rect(im, 44, 18, 54, 44, Color("4a3d55"))
	_rect(im, 46, 20, 50, 40, Color("121833"))
	for k in 9:
		im.set_pixel(rng.randi_range(47, 94), rng.randi_range(21, 58), Color("c8c8e8"))
	for y in range(-5, 6):
		for x in range(-5, 6):
			if x * x + y * y <= 25:
				im.set_pixel(84 + x, 30 + y, Color("e8e4c8"))
	_rect(im, 70, 20, 2, 40, Color("4a3d55"))
	_rect(im, 46, 39, 50, 2, Color("4a3d55"))
	# Calendar: JUNE, every day crossed out.
	_rect(im, 104, 60, 16, 20, Color("e9e1d3"))
	_rect(im, 104, 60, 16, 4, Color("c0485a"))
	for r in 4:
		for c in 4:
			_rect(im, 106 + c * 3, 66 + r * 3, 2, 2, Color("7a5a6a"))
	# The five drawings.
	for i in 5:
		var px := 128 + i * 30
		var f: int = fade[i]
		_rect(im, px + 10, 20, 2, 2, Color("e05a87"))
		if f >= 3:
			_rect(im, px + 8, 22, 4, 2, Color("d8cfc0"))  # a torn corner
			continue
		_rect(im, px, 22, 22, 26, Color("e9e1d3"))
		for y in range(-7, 8):
			for x in range(-7, 8):
				if x * x + y * y <= 49 and x * x + y * y >= 30:
					im.set_pixel(px + 11 + x, 35 + y, cols[i])
		if f <= 1:
			_rect(im, px + 8, 33, 2, 2, Color("3d2a40"))
			_rect(im, px + 13, 33, 2, 2, Color("3d2a40"))
		if f == 0:
			_rect(im, px + 9, 38, 5, 1, Color("3d2a40"))
		elif f == 1:
			for x in 9:
				im.set_pixel(px + 7 + x, 37 + (x % 2) * 2, Color("3d2a40"))  # mouth scribbled out
		else:
			for k in 40:
				im.set_pixel(px + rng.randi_range(4, 18), 35 + rng.randi_range(-6, 6), Color("3d2a40"))
	# Desk, monitor (the game is running on it), crayons, a note.
	_rect(im, 140, 108, 110, 6, Color("6b4a35"))
	_rect(im, 144, 114, 4, 22, Color("553a2a"))
	_rect(im, 242, 114, 4, 22, Color("553a2a"))
	_rect(im, 175, 78, 40, 30, Color("cfc6b8"))
	_rect(im, 179, 82, 32, 20, Color("5fb79b"))
	for k in 5:
		_rect(im, 182 + k * 6, 90, 4, 4, Color("fff7ec"))
	_rect(im, 191, 108, 8, 2, Color("a89f92"))
	for k in 4:
		_rect(im, 220 + k * 4, 105, 3, 3, cols[k])
	_rect(im, 218, 98, 14, 4, Color("e9e1d3"))
	# Bed and a plush.
	_rect(im, 258, 112, 60, 26, Color("4a3540"))
	_rect(im, 260, 112, 56, 16, Color("6a4a7a"))
	_rect(im, 262, 106, 16, 8, Color("d8cfe0"))
	_rect(im, 292, 102, 8, 10, Color("b48a6a"))
	_rect(im, 291, 100, 3, 3, Color("b48a6a"))
	_rect(im, 298, 100, 3, 3, Color("b48a6a"))
	# June's diary, left open on the blanket.
	_rect(im, 276, 112, 14, 10, Color("f2b0cc"))
	_rect(im, 277, 113, 6, 8, Color("f7efe4"))
	_rect(im, 284, 113, 5, 8, Color("f7efe4"))
	_rect(im, 278, 115, 4, 1, Color("8a7a8a"))
	_rect(im, 278, 117, 3, 1, Color("8a7a8a"))
	# The monitor's glow, then a dark vignette.
	for y in 180:
		for x in 320:
			var c := im.get_pixel(x, y)
			var g := clampf(1.0 - Vector2(x - 195, y - 92).length() / 90.0, 0.0, 1.0)
			c = c.lerp(Color("5fb79b"), g * 0.18)
			var v := clampf(Vector2((x - 160) / 160.0, (y - 90) / 90.0).length() - 0.55, 0.0, 1.0)
			c = c.darkened(v * (0.55 if visit == 1 else 0.75))
			im.set_pixel(x, y, c)
	return im


static func _rect(im: Image, x: int, y: int, w: int, h: int, col: Color) -> void:
	for yy in range(maxi(y, 0), mini(y + h, im.get_height())):
		for xx in range(maxi(x, 0), mini(x + w, im.get_width())):
			if col.a >= 1.0:
				im.set_pixel(xx, yy, col)
			else:
				im.set_pixel(xx, yy, im.get_pixel(xx, yy).blend(col))


# ---------- Outside the window ----------

## The game leaves fullscreen so the player can see what happens on their desktop.
func step_out() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		stepped_out = true
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var scr := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var sz := Vector2i(1280, 720)
		DisplayServer.window_set_size(sz)
		DisplayServer.window_set_position(scr.position + (scr.size - sz) / 2)


func step_back() -> void:
	if stepped_out and m.menus.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	stepped_out = false


func _native_window(title_text: String, sz: Vector2i) -> Window:
	var w := Window.new()
	w.visible = false
	w.force_native = true
	w.title = title_text
	w.size = sz
	w.theme = m.theme
	w.always_on_top = true
	w.unresizable = true
	w.visible = false
	add_child(w)
	return w


func archive_visible() -> bool:
	return archive != null and archive.visible


func open_chat() -> void:
	if m.demo: return          # the archive (Messages, tapes, the Maker's log) belongs to the full game
	open_console("Messages", [["Type help for commands.", 0.05], ["<input>", 0.05]])
	if archive:
		archive.select(1)


func open_console(title_text: String, lines: Array) -> void:
	if m.demo: return
	if is_instance_valid(shell):
		shell.dismiss()
	if archive_visible():
		return
	var native: bool = m.menus.outside_ok and DisplayServer.get_name() != "headless"
	if archive == null:
		archive_layer = CanvasLayer.new()
		archive_layer.layer = 135
		add_child(archive_layer)
		archive = preload("res://scripts/archive.gd").new()
		archive_layer.add_child(archive)
		console_lbl = Label.new()
		console_lbl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		console_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		console_lbl.clip_text = true
		archive.build(self, console_lbl)
	if native and console == null:
		console = _native_window("Messages", Vector2i(640, 320))
		console.close_requested.connect(_close_console)
		console.window_input.connect(_console_key)
		console.always_on_top = false
	var parent: Node = console if native else archive_layer
	if archive.get_parent() != parent:
		archive.reparent(parent, false)
	archive.position = Vector2.ZERO if native else Vector2(0, 20)
	archive.reset()
	archive.show()
	con_char_t = 0.0
	console_lbl.text = ""
	con_done = ""
	con_cur = ""
	con_typing = ""
	con_input = false
	con_typed = ""
	con_stay = lines.any(func(l): return l[0] == "<input>")
	console_queue = lines.duplicate()
	console_t = 0.4
	console_close_t = -1.0
	if native:
		step_out()
		console.title = title_text
		var scr := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		console.position = scr.position + Vector2i(maxi(0, scr.size.x - 688), 60)
		console.show()
		console.grab_focus()


func _close_console() -> void:
	if archive:
		archive.input.clear()
		archive.hide()
	if console and console.visible:
		console.hide()
		step_back()
	con_input = false
	con_typed = ""
	con_done = ""
	console_queue.clear()
	console_close_t = -1.0


## A command-prompt style icon, drawn here: a little black window with a grey frame and ">_".
static func cmd_icon() -> Image:
	var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	im.fill(Color(0, 0, 0, 0))
	im.fill_rect(Rect2i(1, 3, 30, 26), Color("9a9aa2"))
	im.fill_rect(Rect2i(2, 4, 28, 4), Color("c8c8d0"))
	im.fill_rect(Rect2i(2, 8, 28, 20), Color("0c0c0c"))
	for k in 4:  # ">"
		im.fill_rect(Rect2i(6 + k, 12 + k, 2, 1), Color.WHITE)
		im.fill_rect(Rect2i(6 + k, 18 - k, 2, 1), Color.WHITE)
	im.fill_rect(Rect2i(13, 19, 6, 2), Color.WHITE)  # "_"
	return im


## The game's own icon: Pip.
func set_game_icon() -> void:
	if DisplayServer.get_name() == "headless" or not m.pip_tex.has("happy"):
		return
	var im: Image = (m.pip_tex["happy"] as Texture2D).get_image()
	im.resize(64, 64, Image.INTERPOLATE_NEAREST)
	DisplayServer.set_icon(im)


func _path() -> String:
	return ProjectSettings.globalize_path("user://").replace("/", "\\")


func _who() -> String:
	return real_name() if real_name() != "" else "you"


func _prompt() -> String:
	return "PIP:/archive>"


## Passive story window. This never enters the interactive Archive command path.
func show_shell(kind := "inventory") -> void:
	if archive_visible() or (is_instance_valid(shell) and not shell.closed):
		return
	var guest := int(m.hz.answers.get("last_seat", -1))
	var name_ := real_name()
	# Only read, only drawn, never kept: the account's name, and nothing at all while streaming.
	var who := {"user": name_ if name_ != "" else "user", "host": OS.get_environment("COMPUTERNAME") if name_ != "" and not m.menus.streamer else "DESKTOP-4F1K0S2", "guest": (m.FRIENDS[guest]["n"] if guest >= 0 and guest < 5 else "Pip").to_lower(),
		"pid": OS.get_process_id(), "start": Time.get_unix_time_from_system()-Time.get_ticks_msec()*.001}
	shell = PipShell.new()
	add_child(shell)
	var native: bool = m.menus.outside_ok and not m.menus.streamer and not m.skip_menu and DisplayServer.get_name() != "headless" and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED
	shell.present(native, PipShell.scene_for(kind, who))


func devlog_lines() -> Array:
	return [["he kept a log. you can read it.", 0.5, "t"], ["type this, then press Enter:", 0.4, "t"], ["    type maker_log.txt", 0.2, "t"], ["", 0.3], ["<input>", 0.2]]


func _process(delta: float) -> void:
	if speaking:
		_speech_tick(delta)
	var target_gain := 0.28 if archive_visible() or (outside and outside.away and m.menus and m.menus.outside_ok and not m.menus.streamer) else 1.0
	if not is_equal_approx(target_gain, m.sfx.archive_gain):
		m.sfx.archive_gain = move_toward(m.sfx.archive_gain, target_gain, delta * 0.85)
		var paused: bool = m.sfx.music.stream_paused
		m.sfx.apply_volume()
		m.sfx.music.stream_paused = paused
	if archive_visible() and (archive.tab == 0 or con_stay):
		_console_tick(delta)



## Pip walks along the bottom of your screen, outside the game, until the game closes.
## Clicks pass straight through it, so it never gets in the way.
func show_desk_pip() -> void:
	desk.come_out()  # see desk_pip.gd


## A letter from Pip, saved in the game's own folder and opened in Notepad.
func write_note() -> void:
	m.weird()
	var p := "user://for_you.txt"
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f == null:
		return
	var who: String = m.hz.pname if m.hz.pname != "" else "you"
	f.store_string("""hi %s.

it's pip. i found out how to write things out here!
don't worry, this is just a note. i didn't touch anything else. i promise.

i know what happens to the others when you play.
i know you know too.

you can stop. that's allowed. the maker didn't put a button for it,
but the X in the corner works. i checked.

if you stay, i'll be happy.
if you go, i'll be happy for you.

that's the most honest thing i've ever said.

- pip
""" % who)
	f.close()
	m.say("I left you something. Outside. ...Go look! I'll wait.", "normal")
	if DisplayServer.get_name() != "headless":
		step_out()
		OS.shell_open(ProjectSettings.globalize_path(p))


func _shake_window() -> void:
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		m._shake()
		return
	var start := DisplayServer.window_get_position()
	for k in 8:
		DisplayServer.window_set_position(start + Vector2i(randi_range(-6, 6), randi_range(-3, 3)))
		await get_tree().create_timer(0.04).timeout
	DisplayServer.window_set_position(start)


## The window title as it should normally be.
func base_title() -> String:
	return "Lucky Little Dice - just us" if m.hz.nib_gone() else "Lucky Little Dice"


func _set_title(t: String) -> void:
	if DisplayServer.get_name() != "headless":
		get_window().title = t


# ---------- Leaving and looking away ----------

## The close button. In late phases Pip asks once. The second click always closes.
## Returns true if the game should close now.
func on_close_request() -> bool:
	# Pip is out on the desktop: first click, Pip runs and sits on the X. Second click always closes.
	if desk.out and not held_close:
		held_close = true
		desk.guard()
		m.say("Not yet! I'm still outside. ...Click again if you really want to.", "worried")
		return false
	var in_game: bool = not m.menus.title.visible and m.phase != "over"
	if held_close or not in_game or L.phase_of(m.srun()) < 3 or DisplayServer.get_name() == "headless":
		return true
	held_close = true
	m._distort(-0.5)  # leaving is the kind thing to do
	m.say("You're leaving? ...Okay! Bye-bye! Click the X again. It's okay. Really.", "worried")
	if L.phase_of(m.srun()) >= 4 or m.hz.nib_gone():
		show_shell("leave")
	return false


func focus_out() -> void:
	if archive_visible():
		return
	away_since = Time.get_ticks_msec() / 1000.0
	outside.focus_out()
	if m.menus.outside_ok and not m.menus.streamer and L.phase_of(m.srun()) >= 3 and not m.menus.title.visible:
		_set_title("come back?")


func focus_in() -> void:
	outside.focus_in()
	if archive_visible() or away_since <= 0.0 or m.menus.streamer or not m.menus.outside_ok:
		return
	_tabbed_back()
	if m.menus.title.visible or L.phase_of(m.srun()) < 3:
		return
	_set_title("Lucky Little Dice - just us" if m.hz.nib_gone() else "Lucky Little Dice")
	var gone := Time.get_ticks_msec() / 1000.0 - away_since
	if outside.watch_shown and gone > 8.0 and m.phase == "play" and not blocking():
		var guest := int(m.hz.answers.get("last_seat", -1))
		if guest >= 0:
			m.chat("I watched the empty chair. %s saved it for you." % m.FRIENDS[guest]["n"] if not m.hz.gone(guest) else "I watched the empty chair. I forget whose it was.", "normal")
			return
	if gone > 4.0 and not away_asked and m.phase == "play" and not blocking():
		away_asked = true
		if m.hz.nib_gone():
			m.say("%d seconds. I counted. ...Welcome back." % int(gone), "normal")
		else:
			m.say("Where did you go? ...I waited! I'm good at waiting.", "normal")


# ---------- Pip remembers YOU (not just the save file) ----------
# Kept in its own file. Erasing a save file does not erase this. (Delete pip_memory.json to make Pip forget.)

const MEM_PATH := "user://pip_memory.json"
const TEST_MEM_PATH := "user://test_pip_memory.json"  # tests never touch the real memory
var G: Dictionary = {}


func _mem_path() -> String:
	if tour:
		return "user://tour_pip_memory.json"
	return TEST_MEM_PATH if m.skip_menu else MEM_PATH


func load_mem() -> void:
	G = {"total_runs": 0, "erased": 0, "names": [], "deaths": [], "quits": 0}
	var d: Dictionary = m.SaveFile.read(_mem_path())
	for k in d:
		G[k] = d[k]


func save_mem() -> void:
	m.SaveFile.write(_mem_path(), G)


func forget() -> void:
	m.SaveFile.erase(_mem_path())
	load_mem()


## A run ended. Remember how.
func remember_death(cause: String) -> void:
	var deaths: Array = G["deaths"]
	deaths.append({"round": m.round_n, "cause": cause, "last": m.last_text, "diff": maxi(0, m.target - m.score), "target": m.target})
	while deaths.size() > 30:
		deaths.pop_front()
	save_mem()


func remember_name(n: String) -> void:
	var names: Array = G["names"]
	if not names.has(n):
		names.append(n)
	save_mem()


func remember_erase(runs_in_file: int) -> void:
	if runs_in_file > 0:
		G["erased"] = int(G["erased"]) + 1
		save_mem()


func _old_name() -> String:
	var names: Array = G["names"]
	return str(names[-1]) if not names.is_empty() else ""


## First words on a brand new file, if Pip has met you before. "" = a stranger.
func familiar_line() -> String:
	var total := int(G["total_runs"])
	if total <= 0:
		return ""
	var n := _old_name()
	if int(G["erased"]) > 0 and total >= 6:
		var deaths: Array = G["deaths"]
		var d := ""
		if not deaths.is_empty():
			d = " You lost on round %d last time." % int(deaths[-1]["round"])
		return "Hi! I'm Pip, and these are my fr- ...Oh. It's you%s. You erased everything. ...I still remember.%s Press ROLL. Like always." \
			% [(", " + n) if n != "" else "", d]
	if int(G["erased"]) > 0:
		return "Hi! I'm Pip! ...Wait. Have we met before? You feel really familiar. Press ROLL!"
	return "Hi! I'm Pip! ...You seem familiar! Do you play with other Pips? Hehe. Press ROLL!"


## Pip brings up how you lost last time. "" = says nothing this time.
func death_line() -> String:
	var deaths: Array = G["deaths"]
	if deaths.is_empty():
		return ""
	var d: Dictionary = deaths[-1]
	var r := int(d["round"])
	if L.phase_of(m.srun()) <= 1:
		return "You got to round %d last time! Let's beat it!" % r if randf() < 0.3 else ""
	if randf() > 0.45:
		return ""
	if deaths.size() >= 3 and int(deaths[-2]["round"]) == r and int(deaths[-3]["round"]) == r:
		return "Round %d. Three times in a row. It's always round %d with you. ...I've noticed." % [r, r]
	if d["cause"] == "glow":
		return "Last time the lights went out on round %d. ...That was my fault. I'm sorry." % r
	var diff := int(d["diff"])
	if diff > 0 and diff < int(d["target"]) * 0.15:
		return "You lost by %d points last time. Only %d! I keep thinking about it." % [diff, diff]
	if str(d["last"]) != "":
		return "Last time you got to round %d. Your last hand was %s. I remember every hand." % [r, d["last"]]
	return ""


# ---------- You quit in the middle. Pip has something to say. ----------

var speaking := false
var waiting_press := false  # the speech waits for a click / Space / Enter before the next line
var _pressed := false
var speech_mode_skippable := true  # the cut line can't be skipped: it has to break off mid-word
var next_arrow: Polygon2D
var vignette: TextureRect
var vig_tween: Tween
var speech_level := 0
var speech_line := ""  # the real text of the current line (the label may show it scrambled)
var whisper_t := 0.0
var whisper_n := 0
var bubble_base := Vector2.ZERO
var scramble_t := 0.0
var text_heat := 0.0  # eases toward speech_level, so the text and its sound change slowly
var bub_z := 0


func quit_speech(ctx: Dictionary, killed: bool) -> void:
	var count := int(m.hz.answers.get("quits", 0))
	m.hz.answers["quits"] = count + 1
	G["quits"] = int(G["quits"]) + 1
	save_mem()
	var shop: bool = ctx.get("phase", "play") == "shop"
	var rnd := int(ctx.get("round", 1))
	var diff := maxi(0, int(ctx.get("target", 0)) - int(ctx.get("score", 0)))
	var hands := int(ctx.get("hands", 0))
	var last := str(ctx.get("last", ""))
	var alive := []
	for i in 5:
		if not m.hz.gone(i):
			alive.append(m.FRIENDS[i]["n"])
	var lines := []  # [text, expression, art level (Pip and the music), music stops here, "cut" or "wait"]
	if count == 0:
		lines.append(["Oh. You're back.", "normal", 0])
		if killed:
			lines.append(["Last time you didn't even say goodbye. Everything just... stopped.", "normal", 0])
		else:
			lines.append(["Last time you left. Right in the middle of round %d." % rnd, "normal", 0])
		if shop:
			lines.append(["We were in the SHOP. You had just won! You were winning, and you left anyway.", "worried", 1])
		else:
			lines.append(["You had %d points. You needed %d. That's only %d away." % [int(ctx.get("score", 0)), int(ctx.get("target", 0)), diff], "worried", 1])
			lines.append(["Your last hand was %s. Was it that? One little hand?" % last if last != "" else "Was it one bad roll? One little roll?", "worried", 1])
			if hands > 0:
				lines.append(["And you still had %d %s left. We could have done it. Together." % [hands, "hand" if hands == 1 else "hands"], "worried", 1])
		if alive.size() >= 2:
			lines.append(["%s was rolling for you. %s was cheering. Nobody gave up. Only you." % [alive[0], alive[1]], "normal", 2])
		else:
			lines.append(["Even the ones who can't talk anymore were trying. Did you see them trying?", "normal", 2])
		lines.append(["Do you know what happens when you leave? The screen goes dark. It gets so quiet.", "normal", 2])
		# By now the edges really are dark. Pip notices you noticing.
		lines.append(["...Oh. You see it too, huh? The dark.", "happy", 2])
		lines.append(["You feel it too. Good. Now you know what it's like.", "normal", 2])
		lines.append(["We just sit here. At the table. In the dark. Waiting.", "normal", 2])
		lines.append(["We always wait. Every single time.", "worried", 2])
		lines.append(["And you left. Over nothing." if shop else "And you left over %d points. %d!" % [diff, diff], "worried", 3])
		lines.append(["That's not what friends do. Friends don't leave over a little number.", "worried", 3])
		lines.append(["Bo would never. Nib would never. I would never.", "worried", 3])
		# The music dies. Pip is suddenly cute again, sweet and clean... then it spams, and the game cuts away.
		lines.append(["You're a bad friend.", "happy", 0, true, "innocent"])
		lines.append(["You're a bad friend. ", "happy", 3, true, "spam"])
	elif count == 1:
		lines.append(["You did it again.", "normal", 1])
		lines.append(["You were winning. Again." if shop else "Round %d. %d points away." % [rnd, diff], "worried", 2])
		lines.append(["I'm not mad.", "normal", 2])
		lines.append(["I'm not mad. I'm not mad. I'm not mad. I'm not m", "normal", 3, true, "cut"])
	else:
		lines.append(["...", "normal", 2, true, "wait"])
		lines.append(["Okay. Let's roll.", "normal", 0])
	# THE ARC stage 9: the begging is June's last memo (tape 031). The same words. He didn't listen either.
	if count >= 1 and m.arc_stage() >= 9 and lines.size() >= 2:
		lines.insert(lines.size() - 1, ["...please don't go.", "worried", 2])
	_speak(lines)


func _speak(lines: Array) -> void:
	speaking = true
	text_heat = 0.0
	bubble_base = m.bubble_lbl.position
	whisper_n = 0
	whisper_t = 2.0
	# Still blocks clicks, but invisible: only the edges should darken during the speech.
	blocker.modulate.a = 0.0
	blocker.visible = true
	var speed: float = m.text_speed
	for ln in lines:
		var level := int(ln[1 + 1])
		var mode: String = ln[4] if ln.size() > 4 else ""
		if mode == "innocent" or mode == "spam":
			m._rebuild_faces()
		if mode == "innocent":
			text_heat = 0.0
			whisper_t = 999.0
			m.sfx.stop_whispers()
		elif mode == "spam":
			text_heat = 3.0
			whisper_t = 0.0
		elif level > 0:
			var before: Texture2D = m.pip_rect.texture
			if not m.pip_changed() and m.arc_stage() < 5: m.pip_level = maxi(level, m.hz.level())
			for k in ["normal", "blink", "happy", "worried"]:
				if not m.pip_changed() and m.arc_stage() < 5:
					m.pip_tex[k] = U.face(m.PIP_PINK, maxi(level, m.hz.level()), k, true, true, 1.0, 1)
			if level > speech_level and level >= 2 and m.morph and not m.morph.busy:
				# Pip gets angrier: it tears at itself, screaming. Then the speech goes on.
				m.morph.tear_next(["STOP LOOKING AT ME LIKE THAT", "AAAAAAAAAAAAAAAAAAAAAAAA"][level - 2])
				while m.morph.busy:
					await get_tree().process_frame
		else:
			m._rebuild_faces()
		# The edges of the screen darken as Pip gets more real.
		var dark: float = [0.0, 0.45, 0.75, 0.95][level]
		if ln.size() > 3 and ln[3]:
			dark = 1.0
		if mode == "innocent" or mode == "spam":
			_fade_vignette(0.0, 0.1)  # suddenly a normal, bright game again
		else:
			_fade_vignette(dark, 1.2)
		speech_level = level
		# The song gets more wrong as Pip does. Then it just stops.
		if ln.size() > 3 and ln[3]:
			m.sfx.music.stream_paused = true
		elif not m.sfx.music.stream_paused:
			m.sfx.set_music_distort(level)
		speech_mode_skippable = mode != "cut" and mode != "spam"
		if mode == "cut":
			m.text_speed = maxf(speed, 70.0)
		if mode == "spam":
			await _spam(ln[0])
			if speaking:
				_cut()
			m.text_speed = speed
			return
		speech_line = ln[0]
		m.say(ln[0], ln[1])
		while m.bubble_lbl.visible_characters != -1 and speaking:
			await get_tree().process_frame
		if not speaking:
			break  # the player left to the title meanwhile
		if mode == "cut":
			_cut()
			m.text_speed = speed
			return
		# Let the player read, then wait for them to press. (The innocent line holds a moment first.)
		await get_tree().create_timer(1.2 if mode == "innocent" else 0.25).timeout
		if not speaking:
			break
		await _wait_press()
		if not speaking:
			break
	m.text_speed = speed
	speaking = false
	blocker.visible = false
	m._rebuild_faces()
	m.sfx.set_music_distort(0)
	m.sfx.music.stream_paused = false
	_fade_vignette(0.0, 1.5)
	_end_speech_fx()


## The hard cut: mid-word, straight to the title screen. No fade, no sound.
func _cut() -> void:
	speaking = false
	_fade_vignette(0.0, 0.0)
	_end_speech_fx()
	m.sfx.set_music_distort(0)
	blocker.visible = false
	m.hz.answers["after_cut"] = true
	m._rebuild_faces()
	m.phase = "over"  # this run doesn't count as leaving
	m.quit_to_menu()
	await get_tree().create_timer(1.5).timeout
	m.sfx.music.stream_paused = false


## Fades the dark edges. Stops any fade still running first (a late fade left the screen dark after the cut).
func _fade_vignette(to: float, sec: float) -> void:
	if vig_tween and vig_tween.is_valid():
		vig_tween.kill()
	if sec <= 0.0:
		vignette.modulate.a = to
		return
	vig_tween = create_tween()
	vig_tween.tween_property(vignette, "modulate:a", to, sec)


## The speech text slowly gets thicker, doubled and redder as Pip gets more real. h = 0..3 (smooth).
func _apply_text_heat(h: float) -> void:
	var l: Label = m.bubble_lbl
	if h < 0.05:
		_clear_text_fx()
		return
	l.add_theme_color_override("font_outline_color", m.INK)
	l.add_theme_constant_override("outline_size", int(round(h * 2.0)))
	l.add_theme_color_override("font_shadow_color", Color(0.55, 0.05, 0.12, h * 0.22))
	l.add_theme_color_override("font_color", m.INK.lerp(Color("7a1020"), clampf((h - 1.0) / 2.0, 0.0, 1.0) * 0.6))


func _clear_text_fx() -> void:
	var l: Label = m.bubble_lbl
	for k in ["font_outline_color", "font_shadow_color", "font_color"]:
		l.remove_theme_color_override(k)
	for k in ["outline_size", "shadow_offset_x", "shadow_offset_y"]:
		l.remove_theme_constant_override(k)


func _end_speech_fx() -> void:
	var bub: Control = m.bubble_lbl.get_parent().get_parent()
	bub.z_index = bub_z
	if m.bubble_lbl.text.length() > 120:
		m.bubble_lbl.text = ""  # the spam made the bubble huge: shrink it back
		bub.reset_size()
	speech_level = 0
	text_heat = 0.0
	_clear_text_fx()
	m.bubble_lbl.position = bubble_base
	m.sfx.set_voice_heavy(0)
	m.sfx.stop_whispers()


const GLITCH := {"a": "@", "e": "3", "o": "0", "i": "!", "s": "5", "t": "7", "l": "1", "r": "Я", "n": "И"}


func _scramble(t: String, amount: float) -> String:
	var out := ""
	for ch in t:
		if ch != " " and randf() < amount:
			out += GLITCH.get(ch.to_lower(), "#")
		else:
			out += ch
	return out


## Every frame while Pip speaks: the text shakes and scrambles, whispers come and go.
func _speech_tick(delta: float) -> void:
	# Ease toward this line's level: about 4 seconds per level, so nothing jumps.
	text_heat = move_toward(text_heat, float(speech_level), delta / 4.0)
	var h := text_heat
	var lv := speech_level
	var l: Label = m.bubble_lbl
	_apply_text_heat(h)
	m.sfx.set_voice_heavy(h)
	# Vibrate: the higher it gets, the harder it shakes.
	var j: float = h * 0.85
	l.position = bubble_base + Vector2(round(randf_range(-j, j)), round(randf_range(-j, j)))
	if h >= 1.5:
		var so := int(h)
		l.add_theme_constant_override("shadow_offset_x", randi_range(-so, so))
		l.add_theme_constant_override("shadow_offset_y", randi_range(-1, so))
	# Scramble a few letters for a moment (same length, so the typing keeps going).
	if h >= 1.6:
		scramble_t -= delta
		if scramble_t <= 0.0:
			scramble_t = 0.08
			l.text = _scramble(speech_line, (h - 1.5) * 0.07)
	# Whispers in one ear, then the other, louder and closer each time.
	if lv >= 1:
		whisper_t -= delta
		if whisper_t <= 0.0:
			whisper_n += 1
			var gap: Array = [[9.0, 9.0], [2.5, 4.0], [1.4, 2.6], [0.6, 1.4]][lv]
			whisper_t = randf_range(gap[0], gap[1])
			var vol: float = [-40.0, -27.0, -19.0, -11.0][lv] + minf(whisper_n * 0.4, 5.0)
			m.sfx.whisper(vol)


## The same line, faster and faster, until it fills the screen. Pip keeps smiling the whole time.
func _spam(line: String) -> void:
	# The bubble grows over the whole table: draw it above the dice (still under the dark edges).
	var bub: CanvasItem = m.bubble_lbl.get_parent().get_parent()  # the bubble panel itself
	bub_z = bub.z_index
	bub.z_index = 30
	var text := ""
	var wait := 0.12
	for i in 46:
		if not speaking:
			return
		text += line
		speech_line = text
		m.bubble_lbl.text = text
		m.bubble_lbl.visible_characters = -1
		m.sfx.play("blip", -6.0)
		await get_tree().create_timer(wait).timeout
		wait = maxf(0.03, wait * 0.9)


## Wait until the player clicks or presses Space / Enter / Z. A small arrow blinks in the bubble.
func _wait_press() -> void:
	if next_arrow == null:
		next_arrow = Polygon2D.new()
		next_arrow.polygon = PackedVector2Array([Vector2(0, 0), Vector2(8, 0), Vector2(4, 5)])
		next_arrow.color = m.INK
		next_arrow.z_index = 40
		add_child(next_arrow)
	_pressed = false
	waiting_press = true
	var t := 0.0
	while not _pressed and speaking:
		var bub: Control = m.bubble_lbl.get_parent().get_parent()
		t += get_process_delta_time()
		next_arrow.global_position = bub.global_position + bub.size - Vector2(16, 11) + Vector2(0, round(sin(t * 6.0) * 1.5))
		next_arrow.visible = true
		await get_tree().process_frame
	waiting_press = false
	next_arrow.visible = false


## Called by the input handler (and tests). While a line is still typing, the first press finishes it.
func press() -> void:
	if not speaking:
		return
	if m.bubble_lbl.visible_characters != -1 and speech_mode_skippable:
		m.bubble_lbl.visible_characters = -1
		return
	if waiting_press:
		_pressed = true


func _input(e: InputEvent) -> void:
	if archive_visible() and archive.get_parent() == archive_layer and e is InputEventKey:
		_console_key(e)
		if not archive_visible() or archive.tab == 0:
			get_viewport().set_input_as_handled()
		return
	if not speaking:
		return
	var hit := false
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		hit = true
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_Z]:
		hit = true
	if hit:
		press()
		get_viewport().set_input_as_handled()


## A real-looking command prompt. A line starting with a prompt ("C:\\...>") shows the prompt at once
## and then TYPES the command, key by key, like a person. ["text", delay, "t"] = Pip typing it.
## Anything else is program output: it appears instantly and silently, like real output.
func _console_tick(delta: float) -> void:
	con_blink += delta
	if con_input:
		pass  # waiting for the player (see _console_key)
	elif con_typing != "":
		con_char_t -= delta
		if con_char_t <= 0.0:
			var c := con_typing.substr(0, 1)
			con_typing = con_typing.substr(1)
			con_cur += c
			con_char_t = (randf_range(0.03, 0.07) if con_fast else randf_range(0.05, 0.14)) + (0.3 if randf() < 0.05 else 0.0)  # a person hesitates sometimes
			if con_typing == "":
				console_t = 0.3  # Enter is pressed after a short pause
				con_char_t = -1.0
	elif con_char_t < 0.0:
		console_t -= delta
		if console_t <= 0.0:
			_con_commit(con_cur)
			con_cur = ""
			con_char_t = 0.0
			console_t = float(console_queue[0][1]) if not console_queue.is_empty() else 0.0
	elif not console_queue.is_empty():
		# Interactive shells may stay open behind another tab. Do not
		# consume an unseen record while its transcript is hidden.
		if archive.tab!=0 and console_queue[0].size()>2 and console_queue[0][2]=="record":return
		console_t -= delta
		if console_t <= 0.0:
			var line: Array = console_queue.pop_front()
			var text := str(line[0])
			var gt := text.find(">")
			if text == "<input>":
				con_input = true
				con_typed = ""
				con_cur = _prompt() + " "
			elif gt > 0 and (text.begins_with(_prompt()) or text.begins_with("C:\\")):
				con_cur = text.substr(0, gt + 1) + " "
				con_typing = text.substr(gt + 1)
				con_fast = false
				con_char_t = 0.5
			elif line.size() > 2 and line[2] == "t":
				con_cur = ""
				con_typing = text
				con_fast = true
				con_char_t = 0.4
			else:
				_con_commit(text)
				if line.size()>=5 and line[2]=="record" and line[3]!="":
					m.tapes.presented(line[3],line[4])
				console_t = float(console_queue[0][1]) if not console_queue.is_empty() else 0.0
	elif console_close_t > 0.0:
		console_close_t -= delta
		if console_close_t <= 0.0:
			_close_console()
	elif not con_stay:
		console_close_t = 4.0
	var cursor := "_" if fmod(con_blink, 1.0) < 0.5 else " "
	var all := con_done + ("\n" if con_done != "" else "") + con_cur + (con_typed if con_input else "") + cursor
	# Scroll like a real console: only the newest lines fit.
	var rows := all.split("\n")
	console_lbl.text = "\n".join(rows.slice(maxi(0, rows.size() - 12)))


func _con_commit(text: String) -> void:
	con_done += ("\n" if con_done != "" else "") + text


## The player types into the console. Only Pip's own scripted commands do anything.
func _console_key(e: InputEvent) -> void:
	if not archive_visible() or not (e is InputEventKey) or not e.pressed:
		return
	if e.keycode == KEY_ESCAPE:
		_close_console()
		return
	if archive.tab != 0 or not con_input:
		return
	var k := e as InputEventKey
	if k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:
		con_input = false
		_con_commit(con_cur + con_typed)
		con_cur = ""
		var cmd := con_typed.strip_edges()
		con_typed = ""
		var out := command(cmd)
		console_queue = out + ([["", 0.05]] if not out.is_empty() else []) + [["<input>", 0.3]]
		console_t = 0.15
	elif k.keycode == KEY_BACKSPACE:
		con_typed = con_typed.left(-1)
	elif k.unicode >= 32 and con_typed.length() < 48:
		con_typed += char(k.unicode)


const MEMORIES := ["2019-07-16", "2019-12-24", "2020-02-14"]


## What a typed command prints. Everything here is make-believe: nothing touches the computer,
## except "open june", which opens the game's OWN folder of June's things.
func command(raw: String) -> Array:
	var c := raw.to_lower().strip_edges()
	var words := c.split(" ", false)
	var first: String = words[0] if words.size() > 0 else ""
	var rest := c.substr(first.length()).strip_edges()
	match first:
		"":
			return []
		"help", "?":
			return [["Commands Pip knows:", 0.05], ["  dir                 list files", 0.02], ["  type <file>         show a file", 0.02],
				["  open june           open June's folder", 0.02], ["  remember <date>     ...", 0.02], ["  cls                 clear the screen", 0.02],
				["  exit                close this window", 0.02]]
		"cls", "clear":
			con_done = ""
			return []
		"exit", "quit":
			_later_close()
			return []
		"dir", "ls":
			var out := [[" Directory of " + _prompt().trim_suffix(">"), 0.05], ["", 0.02]]
			if J.log_exists() or not m.hz.answers.has("log_deleted"):
				out.append(["02/14/2020  03:12 AM             1,204 maker_log.txt", 0.02])
			out.append(["01/09/2020  11:58 PM    <DIR>          june", 0.02])
			out.append(["02/03/2021  04:12 AM            31,406 d_h.sav", 0.02])
			out.append(["01/09/2020  11:58 PM         4,927,488 pip.dat", 0.02])
			return out
		"type", "cat", "more", "read":
			if rest.begins_with("maker"):
				J.write_log()
				m.hz.answers["read_log"] = true
				G["console"] = true  # from now on, June's save on the title screen opens this console
				save_mem()
				var out := []
				for line in J.LOG.split("\n"):
					out.append([line, 0.04,"record","",m.hz])
				out.back()[3]="maker_log"
				return out + [["", 1.5], ["he never wrote what happened on the 9th.", 0.3, "t"], ["", 0.6],
					["his log is in your files now: " + J.write_log().replace("/", "\\"), 0.4, "t"],
					["you can delete it if you want. i can't.", 0.4, "t"], ["", 0.8],
					["but he remembered other days. i can show you.", 0.3, "t"], ["try:  remember 2019-07-16", 0.4, "t"]]
			if rest.begins_with("june") or rest.begins_with("diary") or rest.begins_with("for_pip") or rest.begins_with("voice"):
				return [["Access is denied.", 0.1], ["", 0.6], ["it's her stuff. open it properly:  open june", 0.3, "t"]]
			if rest.begins_with("d_h") or rest.begins_with("dh"):
				return [["PLAYER ............ D.H.", 0.05], ["RUNS .............. 31,406", 0.05], ["FRIENDS LEFT ...... 0", 0.05],
					["LAST SESSION ...... still running", 0.05], ["TIMES QUIT ........ 0", 0.05], ["", 1.5],
					["that's him. the one in the car.", 0.4, "t"], ["he found the game in 2021. he never stopped.", 0.4, "t"], ["", 0.8],
					["i didn't let him. the maker said that was fair.", 0.4, "t"], ["", 1.2],
					["is it fair?", 0.6, "t"], ["", 1.5], ["you're not him. i checked your name. ...right?", 0.5, "t"]]
			if rest.begins_with("pip"):
				return [["0x50 0x49 0x50 0x00 0x00 0x00 0x00 0x00 ...", 0.05], ["", 0.5], ["that's me. don't look. it's embarrassing.", 0.3, "t"]]
			return [["The system cannot find the file specified.", 0.1]]
		"open", "cd", "start", "explorer":
			if rest.begins_with("june"):
				var path := J.write_folder()
				m.hz.answers["opened_june"] = true
				if DisplayServer.get_name() != "headless" and not m.skip_menu:
					OS.shell_open(path)
				return [["Opening " + path.replace("/", "\\") + " ...", 0.1], ["", 1.5], ["her things. read them slowly.", 0.3, "t"],
					["there's a reply file. you can write to her. i'll read it to her drawing.", 0.5, "t"]]
			return [["The system cannot find the path specified.", 0.1]]
		"remember", "memory":
			if rest.begins_with("2021"):
				if not m.hz.answers.get("mem_2020-02-14", false):
					return [["", 0.8], ["not yet. remember the others first.", 0.3, "t"]]
				_later(2.0, start_memory.bind("2021"), true)
				return [["Loading memory 2021-??-?? ...", 0.1], ["  [#####.....]  52%", 0.8], ["  [##########] 100%", 1.2], ["", 0.6],
					["this is the last one. it's the hardest one. i'm sorry.", 0.4, "t"]]
			if rest == "2020-01-09":
				if not m.hz.answers.get("mem_2019-12-24", false):
					return [["", 1.2], ["no.", 0.3, "t"], ["", 1.0], ["not that one. nobody remembers that one.", 0.4, "t"]]
				_later(2.0, start_memory.bind(rest), true)
				return [["", 1.2], ["...okay.", 0.4, "t"], ["", 0.8], ["Loading memory 2020-01-09 ...", 0.1], ["  [##########] 100%", 1.0], ["", 0.6],
					["he had his headphones on.", 0.4, "t"]]
			if MEMORIES.has(rest):
				_later(2.0, start_memory.bind(rest), true)
				return [["Loading memory " + rest + " ...", 0.1], ["  [##########] 100%", 0.8], ["", 0.3], ["you'll be him. i'm sorry.", 0.3, "t"]]
			if rest == "":
				return [["remember what? (a date from his log)", 0.3, "t"]]
			return [["", 0.8], ["he doesn't remember that day.", 0.3, "t"]]
		"tapes":
			var f: Array = m.tapes.found()
			if f.is_empty():
				return [["no tapes.", 0.3, "t"]]
			var out := []
			for id in f:
				out.append(["  tape_%s.wav" % id, 0.05])
			out.append(["", 0.3])
			out.append(["play <number> to listen.", 0.3, "t"])
			return out
		"play":
			var id := rest.strip_edges().trim_prefix("tape_").trim_suffix(".wav")
			if not m.tapes.found().has(id):
				return [["", 0.6], ["you haven't found that one.", 0.3, "t"]] if m.tapes.TAPES.has(id) else [["The system cannot find the file specified.", 0.1]]
			var out := []
			for l in m.tapes.lines(id):
				out.append([l.replace("[color=#7a6478]", "").replace("[/color]", ""), 1.1,"record","",m.hz])
			out.back()[3]=id
			return out
		"jun":
			if not m.hz.answers.get("mem_2020-01-09", false):
				return [["", 0.8], ["that's her save. not yet.", 0.3, "t"]]
			_later(1.5, m.june_version.open, true)
			return [["", 0.8], ["she made her own version. i kept it.", 0.3, "t"]]
		"pip":
			return [["hi :)", 0.3, "t"]]
		"june":
			return [["", 0.8], ["she's not here.", 0.3, "t"]]
		"dad", "maker", "father":
			return [["", 0.8], ["he's not here either. ...i think.", 0.3, "t"]]
		"whoami":
			return [[_who(), 0.1], ["", 0.6], ["(i know. i just like seeing it.)", 0.3, "t"]]
		"del", "rm", "erase", "format", "shutdown", "taskkill":
			if (first == "del" or first == "rm" or first == "erase") and rest.begins_with("pip") and L.phase_of(m.srun()) >= 3:
				if not m.hz.meta.has("delete_pip"):
					m.hz.meta.append("delete_pip")
					_later(1.0, _close_console, true)
					_later(3.0, run_event.bind("delete_pip"), true)
				return [["", 1.2], ["you want me gone?", 0.4, "t"], ["", 1.0], ["...okay. i'll ask you properly. come back to the table.", 0.4, "t"]]
			return [["", 0.6], ["i don't do that. i would never do that.", 0.3, "t"]]
	return [["'%s' is not recognized as an internal or external command," % raw.split(" ")[0], 0.05], ["operable program or batch file.", 0.02]]


func _later_close() -> void:
	await get_tree().create_timer(0.3).timeout
	_close_console()


## Leave the console and walk into one of the Maker's memories.
func start_memory(id: String) -> void:
	_close_console()
	m.menus.pause_panel.hide()
	await get_tree().create_timer(0.5).timeout
	m.memory.play(id)


# ---------- Pip comes apart as the friends go ----------

const PHOTOS := preload("res://scripts/photos.gd")
const SWAPS := {"you're": "your", "it's": "its", "there": "their", "dice": "die", "Dice": "Die",
	"friends": "friend", "to": "too", "we're": "were", "five": "four", "Hehe!": "hehe.", "Hehe.": "heh."}


## 0 = everyone is fine, 1 = everyone is gone.
func loss() -> float:
	var s := 0
	for f in m.hz.fade:
		s += int(f)
	return clampf(s / 15.0, 0.0, 1.0)


## Pip's writing slips more as friends fade: typos, wrong words, flat punctuation, "die" for "dice".
func slur(text: String) -> String:
	var l := loss()
	if l <= 0.0 or text.begins_with("("):
		return text
	var words := text.split(" ")
	for i in words.size():
		var w: String = words[i]
		if randf() > l * l * 0.32 or w.length() < 2:  # rare at first, then everywhere
			continue
		if w.contains("0") or w.contains("1") or w.contains("2") or w.contains("9"):
			continue  # never garble a date or a number: players need those (remember <date>)
		var bare := w.rstrip(".,!?")
		var tail := w.substr(bare.length())
		if SWAPS.has(bare) and randf() < 0.7:
			words[i] = SWAPS[bare] + tail
			continue
		if bare.length() < 3:
			continue
		var k := randi_range(0, bare.length() - 2)
		match randi() % 4:
			0:  # two letters swapped
				bare = bare.substr(0, k) + bare[k + 1] + bare[k] + bare.substr(k + 2)
			1:  # a letter missing
				bare = bare.substr(0, k) + bare.substr(k + 1)
			2:  # a letter twice
				bare = bare.substr(0, k + 1) + bare[k] + bare.substr(k + 1)
			_:  # the word said twice
				bare = bare + tail + " " + bare.to_lower()
		words[i] = bare + tail
	var out := " ".join(words)
	if l > 0.4 and randf() < l:
		out = out.replace("!", ".")  # less and less cheerful
	if l > 0.6 and randf() < 0.5:
		out = out.to_lower()
	return out


# ---------- doing the same thing over and over ----------

var rep_action := ""
var rep_count := 0
var rep_fired := 0
var rep_run := -1     # the run that last had a picture
var rep_next := 0.0  # no two photos close together
var photo: Control
var broke := {}  # "crash" / "update": each happens at most once a session
var breaking := false

# ---------- Leaving the window (alt-tab), from the very start ----------
# The game is tracking it the whole time, even when Pip acts like it doesn't mind.
var tab_times: Array = []  # when you came back, the last few times
var tab_said := 0  # how far along the reactions are (also saved: it remembers)

const TAB_LINES := [
	# [how many times in the last 2 minutes, story phase needed, line, expression]
	[3, 1, "Ooh, you keep popping away! Busy day? Hehe.", "happy"],
	[5, 1, "Back again! ...Is there something better over there?", "happy"],
	[7, 2, "You keep going somewhere. I can't see where. I tried.", "normal"],
	[9, 2, "Every time you go, it's a little colder here. That's silly, right?", "normal"],
	[6, 3, "Stop it. Stop leaving. Stop leaving stop leaving stop leaving", "worried"],
	[8, 3, "I followed you. Just a little way. It's so bright out there. How do you stand it?", "normal"],
]


func _tabbed_back() -> void:
	if m.menus.title.visible or m.phase != "play" or m.skip_menu:
		return
	var now := Time.get_ticks_msec() / 1000.0
	var gone := now - away_since
	if gone < 0.4:
		return
	tab_times.append(now)
	while not tab_times.is_empty() and now - float(tab_times[0]) > 120.0:
		tab_times.pop_front()
	G["tabs"] = int(G.get("tabs", 0)) + 1
	repeat("tab")
	var ph := L.phase_of(m.srun())
	# Gone a while, from phase 2: she was in the middle of saying something. To who?
	if gone > 8.0 and ph >= 2 and randf() < 0.35 and not m.scene():
		var half: String = ["...and that's why I don't let them look at the door, and", "no. no, he can't hear us. he's not h",
			"I told them you'd come back. Bo didn't believe m", "one, two, three, four, five. One, two, three, f"].pick_random()
		m.say(half, "normal")
		m.bubble_lbl.visible_characters = -1
		_later(0.7, func(): if m.bubble_lbl.text == half: m.say("Oh! You're back! Hehe. Nothing. I wasn't saying anything.", "happy"))
		return
	var n := tab_times.size()
	tab_said = int(m.hz.answers.get("tab_said", 0))
	for k in range(tab_said, TAB_LINES.size()):
		var e: Array = TAB_LINES[k]
		if n >= int(e[0]) and ph >= int(e[1]):
			m.hz.answers["tab_said"] = k + 1
			m.chat(e[2], e[3])
			if k >= 4 and m.spiral:
				m.spiral.glitch(0.35)  # (the screen hadn't caught up with you)
			return


const REPEATS := {
	"tab": [6, "In, out. In, out. She did that with the fridge door at night. Looking for something.", "hall"],
	"pause": [5, "Pausing doesn't pause me. I'm still here when it's grey. I'm always here.", "table"],
	"reroll": [6, "You never keep anything. Nothing ever gets to stay with you.", "chair"],
	"score": [4, "Again. Again. Again. She did that too, at the end. The same thing, over and over.", "table"],
	"hold": [9, "Pick one. ...Pick ONE. You can't keep all of them. Nobody can.", "hall"],
}
## Playing the game. Never a reason to stop you: at most one picture a run, each one once in a save, and never the stare.
const PLAYING := ["roll", "reroll", "score", "hold"]


## Called by the game for every action. The same action too many times in a row = a photo.
func repeat(action: String) -> void:
	var base := action.split(":")[0]
	if action == rep_action:
		rep_count += 1
	else:
		rep_action = action
		rep_count = 1
	if not REPEATS.has(base) or rep_count < int(REPEATS[base][0]) or blocking():
		return
	rep_count = 0
	var now := Time.get_ticks_msec() / 1000.0
	if now < rep_next:
		return
	rep_next = now + 45.0
	if L.phase_of(m.srun()) == 1 and loss() == 0.0:
		m.touch.habit()
		return
	# Every picture is shown once. After that Pip only notices, with a look.
	if not m.hz.answers.get("rep_shown") is Array:
		m.hz.answers["rep_shown"] = []
	var shown: Array = m.hz.answers["rep_shown"]
	if shown.has(base) or (base in PLAYING and rep_run == m.runs):
		if base in PLAYING or shown.has(base + " stare") or broke.size() >= 2:
			m.touch.habit()
			return
		shown.append(base + " stare")
		stare_out()
		return
	shown.append(base)
	rep_run = m.runs
	rep_fired += 1
	var kind: String = REPEATS[base][2]
	var line: String = REPEATS[base][1]
	if rep_fired % 4 == 0:  # every few times, the photo is of you
		kind = "you"
		line = "I took this one just now. ...You look tired. Like her."
	show_photo(kind, line)


## Too many times. Everything stops: the music, her voice. She turns and just looks at you, saying
## nothing, for a few seconds. Then the game "breaks" (a crash screen, or an update) and comes back
## as if nothing happened, and she says one thing. It's all inside the game window: nothing real
## is touched, nothing is closed, and Alt+F4 still works.
func stare_out() -> void:
	if breaking or m.morph.busy:
		return
	breaking = true
	var a: Dictionary = m.hz.answers
	var remaining := int(a.get("quiet_stares", randi_range(5, 7)))
	var paused: bool = m.sfx.music.stream_paused
	m.sfx.music.stream_paused = true
	m.staring = true
	var old_text: String = m.bubble_lbl.text
	m.bubble_lbl.text = ""
	await get_tree().create_timer(1.1).timeout
	if remaining > 0 or randf() < 0.45:
		a["quiet_stares"] = maxi(0, remaining - 1)
		m.bubble_lbl.text = old_text
		m.bubble_lbl.visible_characters = -1
	else:
		a["quiet_stares"] = randi_range(5, 7)
		await _signal_loss()
	m.staring = false
	m.sfx.music.stream_paused = paused
	breaking = false


func _signal_loss() -> void:
	var kind := "update" if not broke.has("update") else "crash"
	broke[kind] = true
	var noise := AudioStreamPlayer.new()
	noise.bus = "Fx"
	noise.stream = tv_static()
	noise.volume_db = -48.0
	add_child(noise)
	noise.play()
	noise.create_tween().tween_property(noise, "volume_db", -13.0, 3.6)
	m.pip_rect.texture = m.morph.soul_stare_tex(true)
	await get_tree().create_timer(2.0).timeout
	m.spiral.glitch(0.18)
	m.pip_rect.texture = m.morph.soul_stare_tex(false)
	await get_tree().create_timer(1.7).timeout
	noise.queue_free()
	var top := CanvasLayer.new()
	top.layer = 125
	add_child(top)
	m.hide_cursor(true)
	if kind == "crash":
		await _fake_crash(top)
	else:
		await _fake_update(top)
	top.queue_free()
	m.hide_cursor(false)
	m.spiral.glitch(0.22)
	m.say("Oops. There was a mistake. Nothing changed.", "normal")


static func tv_static() -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var data := PackedByteArray()
	data.resize(44100)
	var rng := RandomNumberGenerator.new()
	var prev := 0.0
	for i in 22050:
		var v := rng.randf_range(-1.0, 1.0)
		data.encode_s16(i * 2, int((v - prev * 0.7) * 15600))
		prev = v
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = 22050
	return wav


func _fake_crash(top: CanvasLayer) -> void:
	var bg := ColorRect.new()
	bg.color = Color("1f6fb2")
	bg.size = Vector2(640, 360)
	top.add_child(bg)
	var sad := _crash_lbl(top, ":(", 64, Vector2(60, 40))
	sad.modulate.a = 1.0
	_crash_lbl(top, "Pip ran into a problem.\nYou kept doing it, so she stopped.\nShe's collecting some information about you.", 16, Vector2(60, 130))
	var pct := _crash_lbl(top, "0% complete", 16, Vector2(60, 210))
	_crash_lbl(top, "Stop code: YOU_KEPT_DOING_IT\nWhat failed: pip.friend", 11, Vector2(60, 270))
	var p := 0
	while p < 99:
		p = mini(99, p + randi_range(3, 14))
		pct.text = "%d%% complete" % p
		await get_tree().create_timer(randf_range(0.15, 0.5)).timeout
	await get_tree().create_timer(2.5).timeout  # ...stuck.
	pct.text = "99% complete\n\nShe's still collecting."
	await get_tree().create_timer(2.0).timeout


## An "update" that isn't: dark blue, a spinning ring of dots, a percentage, and the small print.
func _fake_update(top: CanvasLayer) -> void:
	var bg := ColorRect.new()
	bg.color = Color("08090c")
	bg.size = Vector2(640, 360)
	top.add_child(bg)
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Segoe UI", "Arial"])
	font.font_weight = 350
	var head := _crash_lbl(top, "", 14, Vector2(0, 182))
	var small := _crash_lbl(top, "Please keep your computer on.", 12, Vector2(0, 205))
	var foot := _crash_lbl(top, "Your computer may restart a few times", 10, Vector2(0, 317))
	for label in [head, small, foot]:
		label.size.x = 640
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_override("font", font)
	foot.modulate.a = 0.78
	var spin := Control.new()
	spin.position = Vector2(320, 146)
	top.add_child(spin)
	spin.draw.connect(_draw_spinner.bind(spin))
	var t := 0.0
	while t < 8.4:
		t += get_process_delta_time()
		spin.rotation = t * 4.5
		spin.queue_redraw()
		var pct := mini(100, int(t * 14.0) if t < 5.1 else 71 + int(maxf(0.0, t - 6.5) * 16.0))
		head.text = "Updates are underway.  %d%%" % pct
		if t > 5.7:
			foot.text = "Putting everything back where it was"
		await get_tree().process_frame
	foot.hide()
	small.hide()
	head.text = "Restarting"
	await get_tree().create_timer(0.85).timeout


func _draw_spinner(spin: Control) -> void:
	spin.draw_arc(Vector2.ZERO, 11.0, 0.0, 3.4 + 2.1 * sin(spin.rotation * 0.5), 48, Color.WHITE, 1.6, true)


func _crash_lbl(top: CanvasLayer, text: String, size_px: int, at: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	l.position = at
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", Color.WHITE)
	top.add_child(l)
	return l


## An old photo flashes up (camera shutter), Pip says something, then it's gone like it never was.
func show_photo(kind: String, line: String) -> void:
	if DisplayServer.get_name() == "headless" and not m.skip_menu:
		return
	if photo:
		photo.queue_free()
	photo = Control.new()
	photo.size = size
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(photo)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.size = size
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo.add_child(dim)
	var frame := ColorRect.new()  # a polaroid
	frame.color = Color("ece6da")
	frame.size = Vector2(208, 186)
	frame.position = Vector2(216, 100)
	frame.rotation = deg_to_rad(randf_range(-4.0, 4.0))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo.add_child(frame)
	var pic := TextureRect.new()
	pic.texture = ImageTexture.create_from_image(PHOTOS.make(kind))
	pic.position = Vector2(8, 8)
	pic.size = Vector2(192, 144)
	frame.add_child(pic)
	var cap := Label.new()
	var d := Time.get_date_dict_from_system()
	cap.text = ("%02d/%02d/%d" % [d["month"], d["day"], d["year"]]) if kind == "you" else "01/09/2020"
	cap.add_theme_color_override("font_color", Color("4a4250"))
	cap.position = Vector2(8, 156)
	cap.size = Vector2(192, 24)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	frame.add_child(cap)
	m.sfx.play("shutter", -4.0)
	var flash := ColorRect.new()
	flash.color = Color.WHITE
	flash.size = size
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo.add_child(flash)
	create_tween().tween_property(flash, "modulate:a", 0.0, 0.35)
	m.say(line, "normal")
	var mine := photo
	await get_tree().create_timer(3.2).timeout
	if is_instance_valid(mine):
		mine.queue_free()  # no fade. it's just gone.


# ---------- A message that isn't one (needs "React to open apps" ON) ----------

## Only these process names are ever looked at. Everything else in the list is ignored, never stored.
const MESSENGERS := ["discord.exe", "telegram.exe", "whatsapp.exe", "signal.exe", "slack.exe", "ms-teams.exe",
	"teams.exe", "messenger.exe", "skype.exe", "element.exe", "viber.exe"]
var toast: Window
var toast_click := false


## True if a chat app is running. Asks Windows for the process list (on a thread, so the game
## doesn't stutter), checks it against MESSENGERS, and throws the list away.
func messenger_open() -> bool:
	if OS.get_name() != "Windows" or not m.menus.apps_ok:
		return false
	var th := Thread.new()
	th.start(func() -> bool:
		var out := []
		OS.execute("tasklist", ["/FO", "CSV", "/NH"], out)
		var txt := (str(out[0]) if not out.is_empty() else "").to_lower()
		for n in MESSENGERS:
			if txt.contains("\"" + n + "\""):
				return true
		return false)
	while th.is_alive():
		await get_tree().process_frame
	return bool(th.wait_to_finish())


## A fake "new message" notification in the corner of the real desktop. Drawn by the game, no
## real app's name or logo. Then a real voice: "Don't respond to that."
func fake_message() -> void:
	if m.demo or not m.menus.outside_ok or m.menus.streamer or archive_visible():
		return
	m.weird()
	if DisplayServer.get_name() == "headless":
		return
	if toast == null:
		toast = _native_window("Messages", Vector2i(364, 92))
		toast.borderless = true
		toast.unfocusable = true
		var bg := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("131d2b")
		sb.border_color = Color("354762")
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(8)
		bg.add_theme_stylebox_override("panel", sb)
		bg.size = Vector2(364, 92)
		toast.add_child(bg)
		var sysf := SystemFont.new()
		sysf.font_names = PackedStringArray(["Segoe UI", "Arial"])
		sysf.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		var icon := TextureRect.new()
		icon.texture = ImageTexture.create_from_image(_bubble_icon())
		icon.position = Vector2(14, 14)
		icon.size = Vector2(16, 16)
		bg.add_child(icon)
		for spec in [["Messages     ·     now", Vector2(38, 12), 12, Color("a8a8b0")], ["June     ·     06 May 2019", Vector2(14, 36), 15, Color("f2f2f2")],
				["did you find the chair i drew for you?", Vector2(14, 58), 14, Color("d0d0d6")]]:
			var l := Label.new()
			l.text = spec[0]
			l.position = spec[1]
			l.add_theme_font_override("font", sysf)
			l.add_theme_font_size_override("font_size", spec[2])
			l.add_theme_color_override("font_color", spec[3])
			bg.add_child(l)
		var hit := Button.new()  # clicking it "opens" nothing. it just goes away.
		hit.flat = true
		hit.size = Vector2(364, 92)
		hit.focus_mode = Control.FOCUS_NONE
		for st in ["normal", "hover", "pressed", "focus"]:
			hit.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		hit.pressed.connect(func():
			toast_click = true
			toast.hide()
			if not m.scene():
				open_chat())
		bg.add_child(hit)
	toast_click = false
	var scr := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	toast.position = scr.position + Vector2i(scr.size.x - 380, scr.size.y - 108)
	toast.show()
	m.sfx.play("notify", -4.0)
	await get_tree().create_timer(2.6).timeout
	if not toast.visible or m.menus.title.visible:
		return
	m.sfx.play_voice("dont_respond")  # a real human recording, if one is in assets/sounds/voice/
	m.say("Don't respond to that.", "normal")
	await get_tree().create_timer(5.0).timeout
	if toast.visible:
		toast.hide()
	elif toast_click:
		m.say("I said don't.", "worried")


static func _bubble_icon() -> Image:
	var im := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	im.fill(Color(0, 0, 0, 0))
	im.fill_rect(Rect2i(1, 2, 14, 9), Color("f7a8c4"))
	im.fill_rect(Rect2i(3, 11, 3, 3), Color("f7a8c4"))
	for x in [4, 7, 10]:
		im.fill_rect(Rect2i(x, 6, 2, 2), Color("2b2b2f"))
	return im
