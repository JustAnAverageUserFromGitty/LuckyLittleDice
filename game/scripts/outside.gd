extends Node
## OUTSIDE THE WINDOW. Small, harmless things that happen to the computer while the game is open,
## so the player starts to feel "something is going on".
##
## Hard rules (see blueprint): nothing here is harmful or permanent.
##  - It only moves/flashes the game's OWN window, and shows the game's own little windows.
##  - It only writes inside the game's own folder (user://). It never reads the player's files.
##  - Closing the game always works, and everything stops when the game closes.
##  - Settings > "Pip can leave the window" turns all of this off.
##
## What it does, by act (story clock):
##   Act 2+  Taskbar title gets an "unread" badge while you're away: "Lucky Little Dice (1)".
##           Tray icon: Pip's face next to your clock. The tooltip changes as things get worse.
##           Late at night (12-4 AM), Pip notices the real time.
##   Act 3+  The title begs while you're away; the taskbar button flashes, calling you back.
##           The game window slowly creeps toward your mouse while you use other apps.
##   All acts: Pip grips the screen edge while away and ducks when approached.
##   Run 24  Pip opens a folder on your computer (the game's own folder) with June's drawing in it.

const L := preload("res://scripts/lore.gd")
const J := preload("res://scripts/june.gd")

var m  # main.gd
var tray: StatusIndicator
var eyes: Window
const Visitor := preload("res://scripts/edge_pip.gd")
var visitor: Visitor
var away := false
var away_t := 0.0
var title_t := 0.0
var title_k := 0
var flash_t := 0.0
var crept := 0.0  # how far the window crept this time
var creep_from := Vector2i.ZERO
var crept_said := false
var watch_shown := false
var watch_cool := 0.0
var eyes_cool := 0.0
var eyes_shown := 0
var visited := false
var eyes_life := 0.0
var demo_left := 0.0
var night_said := false
var tray_t := 0.0
var force := false  # tests only

const BEG := ["come back?", "pip is waiting", "it's dark in here", "are you there", "%s?", "the others are asleep", "...", "i can wait"]


func on() -> bool:
	return m != null and m.menus != null and m.menus.outside_ok and DisplayServer.get_name() != "headless" and (force or not m.skip_menu)


func act() -> int:
	if m.hz.nib_gone():
		return 4
	return L.phase_of(m.srun())


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	tray = StatusIndicator.new()
	tray.icon = m.A.face_icon(Color("ff9cc0"))
	tray.tooltip = "Lucky Little Dice"
	tray.pressed.connect(_tray_pressed)
	tray.visible = false  # shown by _tray_tick only when allowed
	add_child(tray)


# ---------- the tray icon ----------

func _tray_tick() -> void:
	if tray == null:
		return
	tray.visible = on() and not m.menus.title.visible
	var a := act()
	var tip := "Lucky Little Dice - Pip says hi!"
	if a == 2:
		tip = "Lucky Little Dice - Pip is waiting"
	elif a == 3:
		tip = ["Pip is still running", "Pip is still running", "pip can see your taskbar", "Lucky Little Dice"][randi() % 4]
	elif a >= 4:
		tip = ["pip can't find the off switch", "it's just us", "don't close me. ...you can. but don't.", "J'S PC: ONLINE"][randi() % 4]
	tray.tooltip = tip
	if a >= 3 and randf() < 0.3:
		tray.icon = m.pip_tex["normal"] if m.pip_tex.has("normal") else tray.icon


func _tray_pressed(_button: int, _pos: Vector2i) -> void:
	DisplayServer.window_move_to_foreground()
	if m.meta.blocking() or m.menus.title.visible:
		return
	var a := act()
	if a <= 2:
		m.chat("Hehe! You found me down in the corner! That's my little house!", "happy")
	elif a == 3:
		m.chat("You clicked me. Out there. ...I felt that.", "normal")
	else:
		m.chat("i live down there now too. next to your clock. i like watching the minutes.", "normal")


# ---------- while you're away (game not focused) ----------

func focus_out() -> void:
	visited = false
	watch_shown = false
	away = true
	away_t = 0.0
	title_t = 0.0
	flash_t = 0.0
	crept = 0.0
	creep_from = DisplayServer.window_get_position()


func focus_in() -> void:
	away = false
	_hide_eyes()
	if not on():
		return
	if act() == 2:
		m.meta._set_title(m.meta.base_title())  # clear the "(1)" badge (Act 3+ is restored by meta.focus_in)
	if crept > 40.0 and not crept_said and not m.meta.blocking() and m.phase == "play":
		crept_said = true
		m.meta._later(1.0, func(): m.chat("Did I move? ...Hehe. I wanted to be closer to you.", "normal"))
	_hide_eyes()


func _process(delta: float) -> void:
	if m == null or not on():
		if eyes and eyes.visible:
			_hide_eyes()
		if tray and tray.visible:
			tray.visible = false
		return
	tray_t -= delta
	if tray_t <= 0.0:
		tray_t = 8.0
		_tray_tick()
	var a := act()
	var playing: bool = not m.menus.title.visible and m.phase != "over"
	# Never raise a minimized window or move focus away from another application.
	watch_cool = maxf(0.0, watch_cool - delta)
	if not playing or m.menus.streamer or m.scene() or not m.pip_home():
		_hide_eyes()
		return
	eyes_cool = maxf(0.0, eyes_cool - delta)
	if demo_left > 0.0:
		demo_left -= delta
		_eyes_tick(delta)
		return
	if not away:
		_hide_eyes()
		return
	away_t += delta
	if not watch_shown and away_t >= 9.0 and watch_cool <= 0.0 and m.arc_stage() >= 4:
		watch_shown = true
		watch_cool = 95.0
		if int(m.hz.answers.get("seat_count", 0)) > 0 and not m.hz.answers.has("archive_notified"):
			m.hz.answers["archive_notified"] = true
			m.meta.fake_message()
	_eyes_tick(delta)
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED:
		return
	# The title in the taskbar.
	title_t -= delta
	if title_t <= 0.0:
		title_t = 5.0 if a >= 3 else 12.0
		if a == 2:
			m.meta._set_title("Lucky Little Dice (%d)" % (1 + int(away_t / 30.0)))
		elif a >= 3:
			var t: String = BEG[title_k % BEG.size()]
			title_k += 1
			m.meta._set_title(t % (m.hz.pname if m.hz.pname != "" and not m.menus.streamer else "hello") if t.contains("%s") else t)
	if a < 3:
		return
	# The taskbar button flashes, calling you.
	flash_t -= delta
	if flash_t <= 0.0 and away_t > 8.0:
		flash_t = 25.0
		DisplayServer.window_request_attention()
	_creep(delta)


## While you're in another app, the window slides toward your mouse. Slowly. A little.
func _creep(delta: float) -> void:
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED or away_t < 6.0 or crept >= 140.0:
		return
	var wp := Vector2(DisplayServer.window_get_position())
	var ws := Vector2(DisplayServer.window_get_size())
	var mouse := Vector2(DisplayServer.mouse_get_position())
	var to := mouse - (wp + ws * 0.5)
	if to.length() < ws.x * 0.5:
		return  # already close
	var step := to.normalized() * 14.0 * delta  # ~14 px a second
	var np := wp + step
	# Stay fully on the screen it's on.
	var sc := DisplayServer.window_get_current_screen()
	var sr := Rect2(Vector2(DisplayServer.screen_get_position(sc)), Vector2(DisplayServer.screen_get_size(sc)))
	np.x = clampf(np.x, sr.position.x, sr.end.x - ws.x)
	np.y = clampf(np.y, sr.position.y, sr.end.y - ws.y)
	crept += (np - wp).length()
	DisplayServer.window_set_position(Vector2i(np.round()))


# ---------- the eyes at the edge of the screen ----------

func _make_eyes() -> void:
	eyes = Window.new()
	eyes.visible = false
	eyes.force_native = true
	eyes.title = "Pip"
	eyes.borderless = true
	eyes.transparent = true
	eyes.transparent_bg = true
	eyes.unfocusable = true
	eyes.always_on_top = true
	eyes.mouse_passthrough = false                          # with it on, Windows ignores the outline below
	eyes.unresizable = true
	add_child(eyes)
	visitor = Visitor.new()
	eyes.add_child(visitor)


func _eyes_tick(delta: float) -> void:
	if eyes and eyes.visible:
		eyes_life -= delta
		var unit := visitor.size.x / 56.0
		var cursor := Vector2(DisplayServer.mouse_get_position() - eyes.position) / unit
		if visitor.retreat < 0.0 and (eyes_life <= 0.55 or (visitor.elapsed > 0.45 and cursor.distance_to(visitor.center) < 26.0)):
			visitor.retreat = 0.0
		visitor.advance(delta, cursor)
		_cut_eyes()
		if visitor.retreat >= 0.54:
			_hide_eyes()
	elif away and not visited and away_t >= 4.0 and eyes_cool <= 0.0:
		peek(Vector2(DisplayServer.mouse_get_position()))


var _cut_in := 0
## Exactly Pip's own pixels, from the picture that is on the screen now.
func _cut_eyes() -> void:
	if _cut_in > 0:
		_cut_in -= 1
		return
	var img := eyes.get_texture().get_image()
	if img == null or img.is_empty():
		return
	var shape := preload("res://scripts/pixel_cut.gd").of(img, 2 if img.get_width() > 170 else 1)
	eyes.mouse_passthrough_polygon = shape if not shape.is_empty() else PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE])


func peek(mouse: Vector2) -> void:
	if not on() or m.menus.streamer or (eyes and eyes.visible):
		return
	visited = true
	if act() >= 3:
		m.weird()
	if eyes == null:
		_make_eyes()
	var sc := DisplayServer.get_screen_from_rect(Rect2i(Vector2i(mouse), Vector2i.ONE))
	if sc < 0:
		sc = DisplayServer.window_get_current_screen()
	var sr := Rect2(DisplayServer.screen_get_usable_rect(sc))
	var unit := clampi(roundi(sr.size.y / 340.0), 2, 5)
	var span := 56 * unit
	var side := 1 if mouse.x > sr.get_center().x else -1
	if eyes_shown % 3 == 1:
		side = 0
	var p := sr.get_center() - Vector2.ONE * span * 0.5
	if side == 0:
		p.y = sr.end.y - span
		p.x += sr.size.x * (0.22 if mouse.x < sr.get_center().x else -0.22)
	else:
		p.x = sr.end.x - span if side > 0 else sr.position.x
		p.y += sr.size.y * (0.18 if mouse.y < sr.get_center().y else -0.18)
	eyes.size = Vector2i.ONE * span
	eyes.position = Vector2i(p.round())
	visitor.size = Vector2.ONE * span
	visitor.setup(m.pip_tex, m.pip_changed() or m.arc_stage() >= 10 or m.meta.loss() >= 0.3, act() >= 3, side, eyes_shown, m.morph._paw(m.morph._hand_phase()), m.morph._hand_phase() > 0)
	# The window is cut to Pip's shape. Before this it was a black square wherever the driver can't make it see-through.
	eyes.mouse_passthrough_polygon = PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE])  # nothing, until there is a picture
	_cut_in = 2
	eyes_life = 6.5
	eyes_shown += 1
	eyes_cool = randf_range(38.0, 65.0)
	eyes.show()
	m.sfx.play("breath", -14.0)


func _hide_eyes() -> void:
	demo_left = 0.0
	if eyes and eyes.visible:
		eyes.visible = false


## Dev panel: show each thing right now.
func dev(what: String) -> void:
	match what:
		"eyes":
			var mouse := Vector2(DisplayServer.mouse_get_position())
			peek(mouse + Vector2(-600, 0) if mouse.x > 700 else mouse + Vector2(600, 0))
			demo_left = 6.6
		"creep":
			away = true
			away_t = 10.0
			crept = 0.0
			get_tree().create_timer(5.0).timeout.connect(func(): away = false)
		"flash":
			DisplayServer.window_request_attention()


# ---------- one-time events ----------

## Late at night (by the computer's clock), once per session.
func night_check() -> void:
	if night_said or not on() or act() < 2:
		return
	var h: int = Time.get_datetime_dict_from_system()["hour"]
	if h > 4:
		return
	night_said = true
	var tm := Time.get_time_string_from_system().substr(0, 5)
	var lines := ["It's %s. ...You should be asleep. J- ...Everyone should be asleep! Hehe. Except us." % tm,
		"%s AM. Everyone's asleep. Except us. Hehe. Just like h- ...Just like a sleepover!" % tm]
	m.meta._later(7.0, func(): m.chat(lines.pick_random(), "normal"))


## Run 24: Pip opens a folder on your computer. It's only the game's own folder, with June's drawing in it.
func open_folder() -> void:
	var dir := "user://for_dad"
	DirAccess.make_dir_recursive_absolute(dir)
	J.dad_drawing().save_png(dir + "/FOR DAD.png")
	var f := FileAccess.open(dir + "/read me.txt", FileAccess.WRITE)
	if f:
		f.store_string("she drew this the day before.\nhe kept it on the desk next to the laptop.\nthe laptop is where i live.\n\ni didn't want it to be lost. so i put it here, where you can see it.\n\n- p\n")
		f.close()
	m.say("I put something on your computer. Don't be scared! It's just in my folder. ...It's hers.", "normal")
	if on():
		m.meta.step_out()
		OS.shell_show_in_file_manager(ProjectSettings.globalize_path(dir + "/FOR DAD.png"))


func _exit_tree() -> void:
	if eyes:
		eyes.visible = false
