extends Control
## A PowerShell window that opens by itself, and somebody types in it. It is a DRAWING: there is no interpreter in here, nothing is run, no file is opened,
## and the text comes from scene_for() below. Esc, the ×, Alt+F4 and closing the game always work. It never takes the keyboard from what the player is doing.
## What makes it believable (the user, 2026-12-22): the size, corners and shadow of a real Windows Terminal, working buttons, real commands with real layouts, and hands that
## hesitate and mistype. What makes it frightening is one line in an ordinary table. It threatens nothing and claims to take nothing.
const FULL := Vector2(1113, 628)
const EDGE := 20.                   # room for the shadow
const START_DELAY := .85
const INK := Color("cccccc")
const YELLOW := Color("f9f1a5")
const GREY := Color("767676")
const CYAN := Color("3a96dd")
const RED := Color("e74856")
var u := 1.                         # one real pixel
var chrome := Control.new()
var frame := Control.new()
var panel := RichTextLabel.new()
var ui := SystemFont.new()
var mono := SystemFont.new()
var steps: Array = []               # [when, what, text]
var lines: Array = []               # finished rows, each a list of [text, colour]
var typed := ""
var prompt := ""
var busy := false                   # a command is running: no prompt, no cursor movement
var elapsed := 0.
var current := ""
var closed := false
var popup: Window
var overlay: CanvasLayer
var hot := -1                       # the button under the mouse
var grab := Vector2.INF
var grown := false
var home := Rect2()
var room := Rect2()
var dirty := true

func present(native: bool, script: Array) -> void:
	steps = script
	elapsed = -START_DELAY
	ui.font_names = PackedStringArray(["Segoe UI Variable Text", "Segoe UI", "Arial"])
	mono.font_names = PackedStringArray(["Cascadia Mono", "Cascadia Code", "Consolas", "Courier New"])
	if native:
		var screen := DisplayServer.window_get_current_screen()
		room = Rect2(DisplayServer.screen_get_usable_rect(screen))
		u = maxf(1., DisplayServer.screen_get_dpi(screen)/96.)
		popup = Window.new()
		popup.hide()
		popup.title = "Windows PowerShell"
		popup.borderless = true
		popup.transparent = true
		popup.transparent_bg = true
		popup.force_native = true
		popup.unresizable = true
		popup.unfocusable = true
		popup.close_requested.connect(dismiss)
		add_child(popup)
		popup.add_child(frame)
	else:
		overlay = CanvasLayer.new()
		overlay.layer = 138
		add_child(overlay)
		overlay.add_child(frame)
		room = Rect2(Vector2.ZERO, get_viewport_rect().size)
		u = 1./maxf(.5, get_viewport().get_final_transform().get_scale().x)
	u = minf(u, minf((room.size.x-2*EDGE*u)/FULL.x, (room.size.y-2*EDGE*u)/FULL.y))
	# a new window opens a little up and to the left, never exactly in the middle
	home = Rect2(room.position+(room.size-FULL*u)*Vector2(.38, .34), FULL*u)
	frame.draw.connect(_back)
	frame.add_child(chrome)
	chrome.draw.connect(_bar)
	chrome.gui_input.connect(_mouse)
	chrome.mouse_exited.connect(func():
		hot = -1
		chrome.queue_redraw())
	panel.scroll_active = false
	panel.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var px := maxi(1, roundi(16*u))
	panel.add_theme_font_override("normal_font", mono)
	panel.add_theme_font_size_override("normal_font_size", px)
	panel.add_theme_constant_override("line_separation", roundi(19*u-mono.get_height(px)))
	frame.add_child(panel)
	_place(home)
	if native: popup.show()
	_process(0.)

func _place(r: Rect2) -> void:
	var pad := 0. if grown else EDGE*u
	frame.size = r.size+Vector2.ONE*pad*2
	if popup:
		popup.size = Vector2i(frame.size)
		popup.position = Vector2i(r.position-Vector2.ONE*pad)
		# the shadow is only a shadow: clicks go through it to whatever is behind
		popup.mouse_passthrough_polygon = PackedVector2Array([Vector2(pad, pad), Vector2(pad+r.size.x, pad), Vector2(pad+r.size.x, pad+r.size.y), Vector2(pad, pad+r.size.y)])
	else: frame.position = r.position-Vector2.ONE*pad
	chrome.position = Vector2.ONE*pad
	chrome.size = Vector2(r.size.x, 40*u)
	panel.position = Vector2(pad+8*u, pad+48*u)
	panel.size = r.size-Vector2(12, 52)*u
	frame.queue_redraw()
	chrome.queue_redraw()

func _back() -> void:
	var body := Rect2(chrome.position, frame.size-chrome.position*2.)
	var box := StyleBoxFlat.new()
	box.bg_color = Color("0c0c0c")
	box.set_corner_radius_all(0 if grown else roundi(8*u))
	box.corner_detail = 6
	if not grown:
		for k in 7:
			var s := StyleBoxFlat.new()
			s.bg_color = Color(0, 0, 0, .035+.006*k)
			s.set_corner_radius_all(roundi((20-k*1.6)*u))
			frame.draw_style_box(s, body.grow((14.-k*2.)*u).grow_side(SIDE_TOP, -8.*u))
		var rim := StyleBoxFlat.new()
		rim.bg_color = Color("3a3a3a")
		rim.set_corner_radius_all(roundi(9*u))
		frame.draw_style_box(rim, body.grow(maxf(u, .34)))
	frame.draw_style_box(box, body)

func _spots() -> Array:
	var w := chrome.size.x
	return [Rect2(w-138*u, 0, 46*u, 40*u), Rect2(w-92*u, 0, 46*u, 40*u), Rect2(w-46*u, 0, 46*u, 40*u), Rect2(213*u, 13*u, 24*u, 22*u)]

func _bar() -> void:
	var w := chrome.size.x
	var white := Color("ffffff")
	var bar := StyleBoxFlat.new()
	bar.bg_color = Color("2e2e2e")
	if not grown:
		bar.corner_radius_top_left = roundi(8*u)
		bar.corner_radius_top_right = roundi(8*u)
	chrome.draw_style_box(bar, Rect2(0, 0, w, 40*u))
	var tab := StyleBoxFlat.new()
	tab.bg_color = Color("0c0c0c")
	tab.corner_radius_top_left = roundi(8*u)
	tab.corner_radius_top_right = roundi(8*u)
	chrome.draw_style_box(tab, Rect2(8*u, 8*u, 240*u, 32*u))
	var spots := _spots()
	if hot >= 0:
		var s := StyleBoxFlat.new()
		s.bg_color = [Color("414141"), Color("414141"), Color("c42b1c"), Color("333333")][hot]
		if hot == 2 and not grown: s.corner_radius_top_right = roundi(8*u)
		if hot == 3: s.set_corner_radius_all(roundi(4*u))
		chrome.draw_style_box(s, spots[hot])
	var y := 24.*u
	var p := func(x: float, dy: float) -> Vector2: return Vector2(x*u, y+dy*u)
	chrome.draw_colored_polygon(PackedVector2Array([p.call(22, -6.5), p.call(36, -6.5), p.call(33, 6.5), p.call(19, 6.5)]), Color("2671be"))
	chrome.draw_polyline(PackedVector2Array([p.call(24.5, -3.8), p.call(28.3, 0), p.call(22.6, 4)]), white, 1.5*u, true)
	chrome.draw_line(p.call(28, 3.9), p.call(32, 3.9), white, 1.4*u, true)
	chrome.draw_string(ui, p.call(46, 4.4), "Windows PowerShell", HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(1, roundi(12*u)), white)
	for q in [[-4., -4., 4., 4.], [-4., 4., 4., -4.]]: chrome.draw_line(p.call(225+q[0], q[1]), p.call(225+q[2], q[3]), Color("d0d0d0"), u, true)
	chrome.draw_line(p.call(266, 0), p.call(277, 0), Color("d8d8d8"), u, true)
	chrome.draw_line(p.call(271.5, -5.5), p.call(271.5, 5.5), Color("d8d8d8"), u, true)
	chrome.draw_line(p.call(290, -9), p.call(290, 9), Color("4a4a4a"), u)
	chrome.draw_polyline(PackedVector2Array([p.call(302, -2), p.call(306, 2), p.call(310, -2)]), Color("d8d8d8"), u, true)
	var c: Array = spots.map(func(r): return r.get_center())
	chrome.draw_line(c[0]+Vector2(-5, 0)*u, c[0]+Vector2(5, 0)*u, white, u)
	chrome.draw_rect(Rect2(c[1]-Vector2(5, 5)*u, Vector2(10, 10)*u), white, false, u)
	for q in [Vector2(5, 5), Vector2(5, -5)]: chrome.draw_line(c[2]-q*u, c[2]+q*u, white, u, true)

## It behaves like a window: it can be dragged, put away, made big and closed.
func _mouse(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if grab != Vector2.INF:
			if popup: popup.position = DisplayServer.mouse_get_position()-Vector2i(grab)
			else: frame.position += e.relative
			return
		var was := hot
		hot = -1
		for k in 4:
			if _spots()[k].has_point(e.position): hot = k
		if hot != was: chrome.queue_redraw()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if not e.pressed:
			grab = Vector2.INF
			return
		if hot in [2, 3]: dismiss()
		elif hot == 1 or (hot < 0 and e.double_click): _grow()
		elif hot == 0:
			if popup: popup.hide()
			else: frame.hide()
		elif not grown: grab = e.position+chrome.position

func _grow() -> void:
	grown = not grown
	_place(room if grown else home)

func dismiss() -> void:
	closed = true
	if popup: popup.hide()
	if overlay: overlay.hide()
	queue_free()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		dismiss()

func _process(delta: float) -> void:
	if closed: return
	elapsed += delta
	while not steps.is_empty() and elapsed >= float(steps[0][0]):
		var s: Array = steps.pop_front()
		dirty = true
		match s[1]:
			"key": typed += s[2]
			"back": typed = typed.left(-1)
			"enter":
				lines.append([[prompt, INK]]+_paint(typed))
				typed = ""
				busy = true
			"out": lines.append([[s[2], INK]])
			"red": lines.append([[s[2], RED]])
			"prompt":
				prompt = s[2]
				busy = false
			"hang": busy = true
			"close":
				dismiss()
				return
	var on := fmod(elapsed+START_DELAY, 1.06) < .53
	if on != bool(get_meta("on", false)):
		set_meta("on", on)
		dirty = true
	if not dirty: return
	dirty = false
	var shown := lines.duplicate()
	if busy or prompt == "": shown.append([["", INK]])
	else: shown.append([[prompt, INK]]+_paint(typed))
	if on: shown[-1] = shown[-1]+[["▏", Color.WHITE]]
	shown = shown.slice(maxi(0, shown.size()-28))
	panel.clear()
	current = ""
	for r in shown:
		for q in r:
			panel.push_color(q[1])
			panel.add_text(q[0])
			panel.pop()
			current += q[0]
		panel.add_text("\n")
		current += "\n"

## The colours PowerShell gives a command while it is being typed.
static func _paint(line: String) -> Array:
	var out := []
	var word := ""
	var first := true
	for c in line+" ":
		if c != " ":
			word += c
			continue
		var col := INK
		if word == "|":
			first = true
			col = GREY
		elif word != "":
			if first: col = YELLOW
			elif word.begins_with("-") or word.begins_with("/"): col = GREY
			elif word.begins_with("'"): col = CYAN
			first = false
		out.append([word+" ", col])
		word = ""
	out[-1][0] = out[-1][0].left(-1)
	return out

# ---------- what is on it ----------

static func stamp(d: Dictionary, sec := false) -> String:
	var h: int = d.hour%12
	return "%d/%d/%d %d:%02d%s %s" % [d.month, d.day, d.year, 12 if h == 0 else h, d.minute, ":%02d" % d.second if sec else "", "AM" if d.hour < 12 else "PM"]

## who: {user, host, guest, pid, start (seconds)}. Everything after "guest" is only read out of the game itself.
static func scene_for(kind: String, who: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind+str(who.guest))
	var user: String = who.user
	var ps := "PS C:\\Users\\%s> " % user
	var s := {"t": 0., "out": []}
	var add := func(what: String, text := ""): s.out.append([s.t, what, text])
	# A person at a keyboard: quick through words they know, slower at the start of a parameter, and now and then a wrong key.
	var type := func(text: String, slip := -1):
		for i in text.length():
			if i == slip:
				add.call("key", "abdeinorst"[rng.randi()%10])
				s.t += rng.randf_range(.16, .30)
				add.call("back")
				s.t += rng.randf_range(.12, .2)
			add.call("key", text[i])
			s.t += rng.randf_range(.030, .085)+(.12 if text[i] in " -\\" and rng.randf() < .5 else 0.)
	var run := func(text: String, wait: float, out: Array, slip := -1, next := ps):
		type.call(text, slip)
		s.t += .22
		add.call("enter")
		s.t += wait
		for l in out:
			add.call("red" if l.begins_with("!") else "out", l.trim_prefix("!"))
		s.t += .05
		add.call("prompt", next)
	for l in ["Windows PowerShell", "Copyright (C) Microsoft Corporation. All rights reserved.", "", "Install the latest PowerShell for new features and improvements! https://aka.ms/PSWindows", ""]: s.out.append([-START_DELAY, "out", l])
	s.t = -.15
	add.call("prompt", ps)
	var now := Time.get_datetime_dict_from_system()
	var past := Time.get_datetime_dict_from_unix_time(int(who.start)+int(Time.get_time_zone_from_system().bias)*60)
	var days := int((Time.get_unix_time_from_system()-Time.get_unix_time_from_datetime_string("2020-01-09T23:58:00"))/86400.)
	var g: String = who.guest
	match kind:
		"restore":
			s.t = .5
			run.call("cd .\\table_06", .1, [], -1, "PS C:\\Users\\%s\\table_06> " % user)
			ps = "PS C:\\Users\\%s\\table_06> " % user
			s.t += .5
			run.call("Copy-Item .\\%s.bak .\\%s.dat" % [g, g], .35, ["!Copy-Item : Cannot find path 'C:\\Users\\%s\\table_06\\%s.bak' because it does not exist." % [user, g], "!At line:1 char:1", "!+ Copy-Item .\\%s.bak .\\%s.dat" % [g, g], "!+ "+"~".repeat(21+g.length()*2),
				"!    + CategoryInfo          : ObjectNotFound: (C:\\Users\\%s\\table_06\\%s.bak:String) [Copy-Item], ItemNotFoundException" % [user, g], "!    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.CopyItemCommand", " "], 13, ps)
			s.t += 1.5
			run.call("Copy-Item .\\%s.dat .\\%s.dat" % [user, g], .5, [], -1, ps)
			s.t += 1.1
			run.call("exit", 5., [])
			s.out[-1] = [s.out[-2][0]+.15, "close", ""]
		"glow":
			s.t = .5
			run.call("powercfg /requests", .6, ["DISPLAY:", "[PROCESS] \\Device\\HarddiskVolume3\\Users\\%s\\LuckyLittleDice.exe" % user, "please leave the light on", "", "SYSTEM:", "None.", "", "AWAYMODE:", "[PROCESS] \\Device\\HarddiskVolume3\\Users\\%s\\LuckyLittleDice.exe" % user, "i can tell when you are away", "", "EXECUTION:", "None.", ""], 6)
			s.t += 4.2
			add.call("close")
		"eye":
			s.t = .5
			run.call("Get-Item .\\Pictures\\june_06.png | fl Name,LastAccessTime", .5, ["", "", "Name           : june_06.png", "LastAccessTime : "+stamp(now, true), "", "", ""], 21)
			s.t += 1.5
			run.call("Get-Item .\\Pictures\\%s.png | fl Name,LastAccessTime" % user, .5, ["", "", "Name           : %s.png" % user, "LastAccessTime : "+stamp(Time.get_datetime_dict_from_unix_time(int(Time.get_unix_time_from_datetime_dict(now))+int(s.t)), true), "", "", ""])
			s.t += 2.6
			add.call("close")
		"leave":
			s.t = .1
			run.call("Wait-Process -Id %d" % who.pid, 5., [], 9)
			s.out.pop_back()
			s.t -= 2.6
			add.call("close")
		_:
			var row := func(active: bool, name_: String, session: String, id: int, idle: String, since: String) -> String: return "%s%-22s%-19s%2d  Active %10s  %s" % [">" if active else " ", name_.to_lower().left(20), session, id, idle, since]
			var top := " USERNAME              SESSIONNAME        ID  STATE   IDLE TIME  LOGON TIME"
			s.t = .6
			run.call("whoami", .16, ["%s\\%s" % [String(who.host).to_lower(), user.to_lower()]])
			s.t += .7
			run.call("query user", .55, [top, row.call(true, user, "console", 1, "none", stamp(past)), row.call(false, "june", "rdp-tcp#6", 6, "%d+00:02" % days, "1/9/2020 11:58 PM")], 7)
			s.t += 2.4
			run.call("logoff 1 /v", 1.3, ["Logging off session ID 1"], -1, "PS C:\\Users\\june> ")
			s.t += 1.6
			run.call("query user", .55, [top, row.call(true, "june", "console", 1, "none", "1/9/2020 11:58 PM")], -1, "PS C:\\Users\\june> ")
			s.t += 2.2
			type.call("hi")
			s.t += 1.3
			for k in 2:
				add.call("back")
				s.t += .16
			s.t += .5
			type.call("exit")
			s.t += .25
			add.call("close")
	return s.out
