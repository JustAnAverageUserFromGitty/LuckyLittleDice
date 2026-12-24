extends Control
## Title screen (save files), Settings, Pause, and the hidden developer panel (F9).
## Built in code like the rest of the UI. `m` is the main game script.

const L := preload("res://scripts/lore.gd")
const SETTINGS_PATH := "user://settings.json"
const SPEEDS := [["Slow", 25.0], ["Normal", 45.0], ["Fast", 90.0], ["Instant", 9999.0]]

var m  # main.gd
var fullscreen := true
var speed_i := 1

var title: Control
var title_pip: TextureRect
var title_mitts: TextureRect  # what lies there instead, the first time after January 9
var file_btns: Array = []
var erase_btns: Array = []
var settings_panel: PanelContainer
var pause_panel: PanelContainer
var pause_title: Label
var dev_panel: PanelContainer
var dev_home: VBoxContainer
var dev_columns: BoxContainer
var dev_info: Label
var dev_force_btn: Button
var fs_check: CheckButton
var music_slider: HSlider
var sfx_slider: HSlider
var speed_btn: Button
const CAMERAS := ["Clean","Tape","Worn tape"]
var camera_filter := 2
# 3D camera: shake, distortion, blur and grain from 0 to 1, beacon 0 flashing, 1 slow pulse, 2 steady.
var bodycam := {"shake":1.0,"distortion":1.0,"blur":1.0,"grain":1.0,"beacon":0}
var camera_btn: Button
var settings_from_title := false
var shade: ColorRect
var t := 0.0
var jun_t := 0.0
var jun_btn: Button
var secret_on := false
var tapes_panel: PanelContainer
var tapes_list: VBoxContainer
var tapes_text: RichTextLabel
var tapes_pic: TextureRect
var archive_btn: Button
var memory_btn: Button
var campaign_checks: Array=[]
var campaign_dependencies: Dictionary={}
var tapes_btn: Button
var _tape_play := 0  # bumps to cancel a tape that's still typing
var transcript_mode:=CheckButton.new()
var ledger_panel: PanelContainer
var ledger_text: RichTextLabel
var ledger_btn: Button
var scare_layer: Control
var warning: Control
var streamer := false  # hides personal things (computer name) from the screen
var apps_ok := false  # the player allowed the game to react to open apps
var outside_ok := true  # Pip can do things outside the game window (tray, creeping window, eyes)
var asked_privacy := false
var streamer_check: CheckButton
var apps_check: CheckButton
var outside_check: CheckButton
var flashes_ok := true  # flashes.gd: split-second pictures. Off for players sensitive to flashing.
var flashes_check: CheckButton
var more_check: CheckButton      # Astra's 27 trial items in the ordinary shop (core/builds.gd joined). Not in the demo
var title_lbl: Label
var endings_lbl: Label
var dev_horror: Label


func _ready() -> void:
	size = Vector2(640, 360)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 40
	shade = ColorRect.new()
	shade.color = Color(0.24, 0.16, 0.25, 0.45)
	shade.size = size
	shade.visible = false
	add_child(shade)
	_build_title()
	_build_settings()
	_build_pause()
	_build_dev()
	_build_ledger()
	_build_tapes()
	_build_scare()
	_build_warning()


## True while a menu covers the game (game keys are ignored then).
## Only the menus a player opens, not scenes. A scene waits while one of these is up.
func blocking_menu() -> bool:
	return (wipe_dialog != null and wipe_dialog.visible) or title.visible or settings_panel.visible or pause_panel.visible \
		or (mic_panel != null and mic_panel.visible) or mic_test.visible or (topics != null and topics.visible) or (dev_panel != null and dev_panel.visible)


func blocking() -> bool:
	return mic_test.visible or (mic_panel != null and mic_panel.visible) or (wipe_dialog != null and wipe_dialog.visible) or warning.visible or title.visible or settings_panel.visible or pause_panel.visible or ledger_panel.visible or scare_layer.visible or m.meta.blocking() \
		or (tapes_panel != null and tapes_panel.visible) or (m.june_version != null and m.june_version.visible) or opening.visible or (topics != null and topics.visible)


# ---------- Settings (saved in their own file, shared by all save files) ----------

func load_settings(apply_window := true) -> void:
	if FileAccess.file_exists(SETTINGS_PATH):
		var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f else null
		if d is Dictionary:
			fullscreen = bool(d.get("fullscreen", true))
			m.sfx.music_vol = float(d.get("music", 0.8))
			m.sfx.sfx_vol = float(d.get("sfx", 0.8))
			speed_i = clampi(int(d.get("text", 1)), 0, SPEEDS.size() - 1)
			streamer = bool(d.get("streamer", false))
			apps_ok = bool(d.get("apps", false))
			outside_ok = bool(d.get("outside", true))
			flashes_ok = bool(d.get("flashes", true))
			m.builds.joined = bool(d.get("more_items", false))
			camera_filter = clampi(int(d.get("camera_filter",2)),0,2)
			if d.get("bodycam") is Dictionary:
				for k in ["shake","distortion","blur","grain"]:
					bodycam[k] = clampf(float(d["bodycam"].get(k,bodycam[k])),0.0,1.0)
				bodycam["beacon"] = clampi(int(d["bodycam"].get("beacon",bodycam["beacon"])),0,2)
			preload("res://scripts/core/look.gd").take(d.get("look"))
			if d.get("mic") is Dictionary:
				mic_book = d["mic"]
			asked_privacy = bool(d.get("asked_privacy", false))
	m.meta.streamer = streamer
	m.text_speed = SPEEDS[speed_i][1]
	m.sfx.apply_volume()
	if apply_window:
		_apply_window()
	_sync_settings_ui()


func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"fullscreen": fullscreen, "music": m.sfx.music_vol, "sfx": m.sfx.sfx_vol, "text": speed_i,
			"streamer": streamer, "apps": apps_ok, "outside": outside_ok, "flashes": flashes_ok, "more_items": m.builds.joined, "camera_filter": camera_filter, "bodycam": bodycam, "look": preload("res://scripts/core/look.gd").keep(), "mic": mic_book, "asked_privacy": asked_privacy}))
	m.meta.streamer = streamer


func toggle_fullscreen() -> void:
	# Read the real mode: Pip may have taken the window out of fullscreen.
	fullscreen = DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN
	_apply_window()
	_sync_settings_ui()
	save_settings()


func _apply_window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)


func _sync_settings_ui() -> void:
	if not fs_check:
		return
	fs_check.set_pressed_no_signal(fullscreen)
	music_slider.set_value_no_signal(m.sfx.music_vol)
	sfx_slider.set_value_no_signal(m.sfx.sfx_vol)
	speed_btn.text = SPEEDS[speed_i][0]
	if camera_btn:
		camera_btn.text = CAMERAS[camera_filter]
	streamer_check.set_pressed_no_signal(streamer)
	if flashes_check:
		flashes_check.set_pressed_no_signal(flashes_ok)
	if more_check: more_check.set_pressed_no_signal(m.builds.joined)
	apps_check.set_pressed_no_signal(apps_ok)
	outside_check.set_pressed_no_signal(outside_ok)


# ---------- Small helpers ----------

func _panel(pos: Vector2, min_size: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = pos
	p.custom_minimum_size = min_size
	p.visible = false
	add_child(p)
	p.visibility_changed.connect(func():
		if p.visible:
			_fit.call_deferred(p))
	return p


## Every panel, when it opens: as small as its contents, centred, never off the screen.
func _fit(p: Control) -> void:
	p.reset_size()
	p.position = ((Vector2(640, 360) - p.size) * 0.5).max(Vector2(4, 4))


func _title_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_color_override("font_color", m.PINK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _btn(text: String, cb: Callable, main_btn := false, h := 26) -> Button:
	var b: Button = m._mk_btn(text, cb, main_btn)
	b.custom_minimum_size = Vector2(0, h)
	return b


# ---------- Title screen ----------

func _build_title() -> void:
	title = Control.new()
	title.size = size
	title.visible = false
	add_child(title)
	var bg := ColorRect.new()
	bg.color = Color("fbeede")
	bg.size = size
	title.add_child(bg)
	for x in range(0, 640, 16):
		var s := ColorRect.new()
		s.color = Color("f8e6d2")
		s.position = Vector2(x, 0)
		s.size = Vector2(8, 360)
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title.add_child(s)
	title_pip = TextureRect.new()
	title_pip.texture = m.pip_tex["happy"]
	title_pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_pip.stretch_mode = TextureRect.STRETCH_SCALE
	title_pip.size = Vector2(80, 80)
	title_pip.position = Vector2(280, 14)
	title.add_child(title_pip)
	title_mitts = TextureRect.new()
	title_mitts.texture = preload("res://scripts/endings.gd").mittens()
	title_mitts.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_mitts.stretch_mode = TextureRect.STRETCH_SCALE
	title_mitts.size = Vector2(72, 42)
	title_mitts.position = Vector2(284, 42)
	title_mitts.visible = false
	title.add_child(title_mitts)
	var tl := _title_label("Lucky Little Dice")
	title_lbl = tl
	tl.position = Vector2(0, 96)
	tl.size = Vector2(640, 40)
	title.add_child(tl)

	var box := VBoxContainer.new()
	box.position = Vector2(170, 142)
	box.custom_minimum_size = Vector2(300, 0)
	box.add_theme_constant_override("separation", 4)
	title.add_child(box)
	for k in 3:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		box.add_child(row)
		var b := _btn("", _pick_file.bind(k + 1), false, 30)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
		file_btns.append(b)
		var e := _btn("Erase", _erase_file.bind(k + 1), false, 30)
		e.custom_minimum_size.x = 64
		row.add_child(e)
		erase_btns.append(e)
	# A save file that isn't yours. It can't be opened.
	var jun := _btn("JUN        4,812 runs", _jun_clicked, false, 30)
	jun_btn = jun
	jun.tooltip_text = "Last played: a long time ago."
	var dim: StyleBoxFlat = m._box(Color("efe4dc"), Color("b9a9b6"), 2, 4)
	for st in ["normal", "hover", "pressed"]:
		jun.add_theme_stylebox_override(st, dim)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		jun.add_theme_color_override(c, Color("a8979f"))
	jun.mouse_default_cursor_shape = Control.CURSOR_ARROW
	box.add_child(jun)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	box.add_child(gap)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	box.add_child(bottom)
	var sb := _btn("Settings", func(): open_settings(true), false, 30)
	sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(sb)
	if OS.is_debug_build() and not preload("res://scripts/demo.gd").on():  # developer only: never in the exported game, and not in the demo at all
		var tb := _btn("Story Tour", func(): m.tour.start(), false, 30)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottom.add_child(tb)
	endings_lbl = Label.new()
	endings_lbl.position = Vector2(0, 336)
	endings_lbl.size = Vector2(632, 20)
	endings_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	endings_lbl.add_theme_color_override("font_color", Color("b9a9b6"))
	title.add_child(endings_lbl)
	var qb := _btn("Quit", func(): get_tree().quit(), false, 30)
	qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(qb)


const SaveFile := preload("res://scripts/save_file.gd")


static func file_path(k: int) -> String:
	return "user://slot%d.json" % k


func _read_file(k: int) -> Dictionary:
	return SaveFile.read(file_path(k))


const LEGACY_DONE := "user://legacy-import.done"


func _import_once() -> bool:
	if FileAccess.file_exists(LEGACY_DONE):
		return true
	if not FileAccess.file_exists(file_path(1)) and FileAccess.file_exists("user://save.json"):
		var old := FileAccess.get_file_as_string("user://save.json")
		if JSON.parse_string(old) is Dictionary:
			var nf := FileAccess.open(file_path(1), FileAccess.WRITE)
			if not nf:
				return false
			nf.store_string(old)
			nf.close()
			if FileAccess.get_file_as_string(file_path(1)) != old:
				return false
	var marker := FileAccess.open(LEGACY_DONE, FileAccess.WRITE)
	if not marker:
		return false
	marker.store_string("1")
	marker.close()
	return true


func show_title() -> void:
	dev_panel.hide()
	_import_once()
	for k in 3:
		var d := _read_file(k + 1)
		var damaged := SaveFile.damaged(file_path(k + 1))
		file_btns[k].set_meta("damaged", damaged)
		if d.is_empty():
			file_btns[k].text = "File %d    %s" % [k + 1, "Can't be read" if damaged else "   New File"]
			_dim_file(k, false)
			erase_btns[k].visible = damaged
		else:
			var ended := str((d.get("horror", {}) as Dictionary).get("answers", {}).get("ended", "")) if d.get("horror") is Dictionary else ""
			var pn := str((d["horror"] as Dictionary).get("pname", "")) if d.get("horror") is Dictionary else ""
			match ended:
				"away":
					file_btns[k].text = "File %d    Pip is asleep" % (k + 1)
				"erased":
					file_btns[k].text = "%s        %d runs" % [(pn if pn != "" else "???").to_upper(), int(d.get("runs", 0))]
				"retained":
					file_btns[k].text = "File %d    Run %d    ...again?" % [k + 1, int(d.get("runs", 0))]
				_:
					file_btns[k].text = "File %d    Run %d    Best round %d" % [k + 1, int(d.get("runs", 0)), int(d.get("best", 0))]
			_dim_file(k, ended == "erased")
			if ended != "erased":
				var a: Dictionary = d.get("horror", {}).get("answers", {})
				var wear := clampf((int(a.get("losses", 0)) + 2 * int(a.get("wounds", 0))) / 15.0, 0.0, 1.0)
				if ended == "retained":
					wear = 1.0
				_weather(file_btns[k], wear)
			erase_btns[k].visible = true
		erase_btns[k].text = "Erase"
	title_pip.texture = m.pip_tex["happy"]
	title_extras()
	var n: int = m.endings.seen().size()
	endings_lbl.text = "Endings  %d / %d" % [n, m.endings.ORDER.size()] if n > 0 else ""
	pause_panel.visible = false
	settings_panel.visible = false
	title.visible = true
	m.update_cursor()


## The title's lore: JUN's count, and (rarely) the title she drew. Reads only Pip's own memory.
func title_extras() -> void:
	# JUN still climbs. About one run a month since this game was first opened. Never explained.
	if not m.meta.G.has("born"):
		m.meta.G["born"] = Time.get_unix_time_from_system()
		m.meta.save_mem()
	var months := int((Time.get_unix_time_from_system() - float(m.meta.G["born"])) / (30.0 * 86400.0))
	var jun_runs := 4812 + (1 if m.meta.G.get("jun_loaded", false) else 0) + months
	# Somebody finished it (endings.gd, "ninth"). Exactly one more, once; nobody at the table, and no music, until a file is opened.
	var gone := int(m.meta.G.get("came", 0)) == 1
	if int(m.meta.G.get("came", 0)) > 0:
		jun_runs = 4813 if gone else maxi(4813, jun_runs)
	title_pip.visible = not gone
	title_mitts.visible = gone
	if gone:
		m.sfx.music.stream_paused = true
	jun_btn.text = "JUN        %s runs" % _commas(jun_runs)
	# Very rarely, after the story has really started: the title she drew. Three seconds.
	if int(m.meta.G["total_runs"]) >= 11 and (randf() < 1.0 / 150.0 or m.meta.G.get("dev_secret", false)):
		var today := Time.get_date_string_from_system()
		if m.meta.G.get("secret_day", "") != today or m.meta.G.get("dev_secret", false):
			m.meta.G["secret_day"] = today
			m.meta.G.erase("dev_secret")
			m.meta.save_mem()
			_secret_title()


static func _commas(n: int) -> String:
	var s := str(n)
	return s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3) if s.length() > 3 else s


## "LUKY LITEL DICE by june": her title, in her colours, for three seconds. Then ours again.
func _secret_title() -> void:
	var was := title_lbl.text
	secret_on = true
	title_lbl.text = "LUKY LITEL DICE  by june"
	title_lbl.add_theme_color_override("font_color", Color("2f7be8"))
	title_lbl.rotation = -0.03
	title_pip.modulate = Color(1, 1, 1, 0.0)  # Pip isn't there. She hadn't drawn the face yet.
	m.flashes.seen("secret_title")
	await get_tree().create_timer(3.0).timeout
	secret_on = false
	title_lbl.text = was
	title_lbl.add_theme_color_override("font_color", m.PINK)
	title_lbl.rotation = 0.0
	title_pip.modulate = Color.WHITE


## An erased file looks like June's: greyed out, and it won't open.
func _weather(b: Button, wear: float) -> void:
	if wear <= 0.0:
		return
	b.rotation = -0.012 * wear
	b.text += " " + "/".repeat(ceili(wear * 3))
	var shade_color := Color("fff6ed").lerp(Color("351a29"), wear)
	for state in ["normal", "hover", "pressed"]:
		var bg := shade_color.lightened(0.08) if state == "hover" else shade_color
		b.add_theme_stylebox_override(state, m._box(bg, Color("52283d"), 2, 4))
		b.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color("fff7ee") if bg.get_luminance() < 0.5 else Color("240f1e"))


func _dim_file(k: int, dim: bool) -> void:
	var b: Button = file_btns[k]
	b.rotation = 0.0
	for st in ["normal", "hover", "pressed"]:
		if dim:
			b.add_theme_stylebox_override(st, m._box(Color("efe4dc"), Color("b9a9b6"), 2, 4))
		else:
			b.remove_theme_stylebox_override(st)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		if dim:
			b.add_theme_color_override(c, Color("a8979f"))
		else:
			b.remove_theme_color_override(c)
	b.set_meta("erased", dim)


func _pick_file(k: int) -> void:
	if (file_btns[k - 1] as Button).get_meta("damaged", false):
		m.sfx.play("hold")  # opening it would start over on top of it. Erase does that on purpose.
		return
	if (file_btns[k - 1] as Button).get_meta("erased", false):
		m.sfx.play("hold", -14.0)  # nothing. like June's.
		title_pip.texture = m.pip_tex["normal"]
		jun_t = 1.4
		return
	if int(m.meta.G.get("came", 0)) == 1:
		m.meta.G["came"] = 2
		m.meta.save_mem()
		title_pip.visible = true
		title_mitts.visible = false
		m.sfx.music.stream_paused = false
	if m.tour.active:
		m.tour.active = false
		m.tour.bar.visible = false
		m.meta.tour = false
		m.meta.load_mem()
	m.sfx.play("pop")
	var selected: Button = file_btns[k - 1]
	if selected.rotation != 0.0:
		m.sfx.play("breath", -15.0)
		title_pip.texture = m.A.pip("worried" if selected.rotation > -0.008 else "blank")
		for button in file_btns + erase_btns:
			button.disabled = true
		await get_tree().create_timer(0.52).timeout
		for button in file_btns + erase_btns:
			button.disabled = false
	title.visible = false
	m.start_file(file_path(k))
	if m.demo and m.demo.finished():
		m.demo.comes_back()
	elif m.demo == null and opening.due():   # the demo always has the same two fears: nothing to ask
		opening.begin(_after_opening)
	elif m.played_runs()==1 and m.fears.prefs().finished and not m.mic.asked:
		# The player may have closed the window at the sound check offer.
		_after_opening()


func _erase_file(k: int) -> void:
	var b: Button = erase_btns[k - 1]
	if b.text != "Sure?":
		b.text = "Sure?"
		m.sfx.play("hold")
		return
	var attempts := int(_read_file(k).get("runs", 0))
	if (k == 1 and not _import_once()) or SaveFile.erase(file_path(k)) != OK:
		b.text = "Retry"
		return
	if m.save_path == file_path(k):
		m.save_path = ""
	m.meta.remember_erase(attempts)
	m.sfx.play("lose", -8.0)
	show_title()


func _jun_clicked() -> void:
	# The secret ending: after three other endings, June's save finally opens.
	if m.endings.real_count() >= 3 and not m.endings.has_seen("june"):
		m.endings.play("june")
		return
	# After you've read the Maker's log, June's save opens Pip's console (to type "remember <date>").
	if m.meta.G.get("console", false) and m.demo == null:
		m.meta.open_console("pip.exe", [["you came to her save. ...okay. type a date.", 0.4, "t"], ["", 0.2], ["<input>", 0.2]])
		return
	# Nothing happens. Pip stops smiling for a moment.
	m.sfx.play("hold", -14.0)
	title_pip.texture = m.pip_tex["normal"]
	jun_t = 1.4


# ---------- Settings panel ----------

func _build_settings() -> void:
	settings_panel = _panel(Vector2(160, 8), Vector2(320, 0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	settings_panel.add_child(v)
	var head := _title_label("Settings")
	head.add_theme_font_size_override("font_size", 22)
	v.add_child(head)
	var back := _btn("Back", close_settings, true, 24)
	back.add_theme_font_size_override("font_size",16)
	head.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	back.offset_left = -76
	back.offset_right = -4
	back.offset_bottom = 26
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 0)
	v.add_child(g)
	g.add_child(_row_label("Fullscreen"))
	fs_check = CheckButton.new()
	fs_check.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		fs_check.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	fs_check.toggled.connect(func(_on): toggle_fullscreen())
	g.add_child(fs_check)
	g.add_child(_row_label("Music"))
	music_slider = _slider(func(x): m.sfx.music_vol = x; m.sfx.apply_volume())
	g.add_child(music_slider)
	g.add_child(_row_label("Sounds"))
	sfx_slider = _slider(func(x): m.sfx.sfx_vol = x; m.sfx.play("hold"))
	g.add_child(sfx_slider)
	g.add_child(_row_label("Text speed"))
	speed_btn = _btn("", _next_speed)
	g.add_child(speed_btn)
	g.add_child(_row_label("Streamer mode"))
	streamer_check = _check(func(on): streamer = on; save_settings())
	g.add_child(streamer_check)
	g.add_child(_row_label("React to open apps"))
	apps_check = _check(func(on): apps_ok = on; save_settings())
	g.add_child(apps_check)
	g.add_child(_row_label("Pip can leave the window"))
	outside_check = _check(func(on): outside_ok = on; save_settings())
	g.add_child(outside_check)
	g.add_child(_row_label("Flashing images"))
	flashes_check = _check(func(on): flashes_ok = on; save_settings())
	g.add_child(flashes_check)
	if not preload("res://scripts/demo.gd").on():
		g.add_child(_row_label("More shop items (trial)"))
		more_check = _check(func(on): m.builds.joined = on; save_settings())
		g.add_child(more_check)
	g.add_child(_row_label("3D camera, mouse"))       # one row: the page is full
	camera_btn = _btn(CAMERAS[camera_filter],func():
		camera_filter = (camera_filter+1)%CAMERAS.size()
		camera_btn.text = CAMERAS[camera_filter]
		save_settings(),false,22)
	var mice := HBoxContainer.new()
	mice.add_child(camera_btn)
	for b in preload("res://scripts/core/look.gd").buttons(save_settings):
		mice.add_child(b)
		b.add_theme_font_size_override("font_size", 14)
	for b in mice.get_children(): b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_child(mice)
	g.add_child(_row_label("3D graphics"))
	var fine := HBoxContainer.new()
	for b in preload("res://scripts/core/graphics.gd").buttons():
		fine.add_child(b)
		b.add_theme_font_size_override("font_size", 14)
	g.add_child(fine)
	g.add_child(_row_label("Microphone"))
	g.add_child(_btn("Set up", open_mic, false, 22))
	for item in g.get_children():
		if item is CheckButton:          # a row may not be taller than its switch, or Microphone falls off the page
			for st in ["disabled", "focus", "normal_mirrored", "hover_mirrored", "pressed_mirrored", "hover_pressed_mirrored", "disabled_mirrored"]: item.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			item.add_theme_font_size_override("font_size",8)
		elif item is Label or item is Button:
			item.add_theme_font_size_override("font_size",16)
	for b in g.find_children("*", "Button", true, false):  # slim, so every row fits on the screen
		if b is CheckButton:
			continue
		for st in ["normal", "hover", "pressed"]:
			var slim: StyleBox = b.get_theme_stylebox(st).duplicate()
			slim.content_margin_top = 1
			slim.content_margin_bottom = 1
			b.add_theme_stylebox_override(st, slim)


func _check(cb: Callable) -> CheckButton:
	var c := CheckButton.new()
	c.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		c.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	c.toggled.connect(cb)
	c.toggled.connect(func(_on): m.sfx.kit("button_click_01", -14.0))
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	m.ui_feel(c)
	return c


# ---------- Content warning (every launch) and the privacy question (first launch) ----------

## Only what is really in the game, and all of it. Add a line when something new comes in, take one out when it goes.
## Where each is: tests/warning_test.gd.
const WARNING_TEXT := "Lucky Little Dice is a psychological horror game. It is not for children, and it may not be for you. It contains:"
const WARNING_LISTS := ["""- the death of a child, and grief
- suicide (implied, never shown)
- child neglect, manipulation
- a character who hurts themselves
- blood, wounds and body horror
- a deadly drunk-driving crash""",
"""- sudden loud sounds, jumpscares
- flashing images
- hospital, needles in face and eye
- darkness, tight spaces, deep water
- being watched, chased and eaten
- fake messages and fake windows"""]
const WARNING_CARE := "Flashing images can be turned off in Settings. Take breaks, and look after yourself. If you are struggling, you are not alone: findahelpline.com"


func _build_warning() -> void:
	warning = Control.new()
	warning.size = size
	warning.visible = false
	add_child(warning)
	var bg := ColorRect.new()
	bg.color = Color("0b090c")
	bg.size = size
	warning.add_child(bg)


func show_warning() -> void:
	for c in warning.get_children().slice(1):
		c.queue_free()
	warning.visible = true
	var head := _warn_label("CONTENT WARNING", 32, Color("e0525e"))
	head.position = Vector2(8, 10)
	head.size.y = 40
	_warn_box(_warn_label(WARNING_TEXT, 16, Color("e6dfd6")), Rect2(24, 54, 592, 44))
	for k in 2:
		var l := _warn_label(WARNING_LISTS[k], 16, Color("f0c9a8"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_warn_box(l, Rect2(36+k*292, 104, 280, 122))
	_warn_box(_warn_label(WARNING_CARE, 16, Color("e6dfd6")), Rect2(24, 236, 592, 66))
	var b := _btn("I understand", func(): pass, true, 30)
	b.pressed.connect(_card_first.bind(b))
	b.position = Vector2(230, 312)
	b.size = Vector2(180, 30)
	warning.add_child(b)


## The first time on a computer its graphics card learns the 3D rooms, and the game stands still for a second or two at a time. Better here than
## at the table. Every later start is done with it before anybody has read the page.
func _card_first(b: Button) -> void:
	var until := Time.get_ticks_msec()+25000
	while preload("res://scripts/core/first_light.gd").busy and Time.get_ticks_msec() < until:
		b.disabled = true
		b.text = "Getting ready…"
		await get_tree().process_frame
		if not is_instance_valid(b) or not is_inside_tree(): return
	_privacy_page()


## Keeps the words inside their box, whatever they say: they wrap, and if there are still too many they get smaller.
func _warn_box(l: Label, box: Rect2) -> void:
	l.position = box.position
	l.size = box.size
	var sz: int = l.get_theme_font_size("font_size")
	while sz > 8 and l.get_minimum_size().y > box.size.y:
		sz -= 1
		l.add_theme_font_size_override("font_size", sz)
	l.size = box.size


func _warn_label(text: String, sz: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART        # never past the edge of the screen
	l.position.x = 8
	l.size = Vector2(624, 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("line_spacing", -6)
	warning.add_child(l)
	return l


## First launch only: streamer mode, and whether the game may react to open apps. Both change later in Settings.
func _privacy_page() -> void:
	if asked_privacy:
		_finish_warning()
		return
	for c in warning.get_children().slice(1):
		c.queue_free()
	var head := _warn_label("Before we start", 32, Color("f7a8c4"))
	head.position = Vector2(8, 24)
	var t1 := _warn_label("STREAMER MODE\nHides your computer's name and anything personal from the screen.\nGood if you are recording or streaming.", 16, Color("e6dfd6"))
	_warn_box(t1, Rect2(16, 74, 608, 62))
	var t2 := _warn_label("OPEN APPS\nLet Pip notice some apps you have open (chat, music, streaming,\ngame launchers, browsers, Task Manager) and react? Only those names\nare checked. Nothing is saved or sent anywhere.", 16, Color("e6dfd6"))
	_warn_box(t2, Rect2(16, 170, 608, 68))
	var row1 := HBoxContainer.new()
	row1.position = Vector2(200, 140)
	row1.add_theme_constant_override("separation", 12)
	warning.add_child(row1)
	var row2 := HBoxContainer.new()
	row2.position = Vector2(200, 240)
	row2.add_theme_constant_override("separation", 12)
	warning.add_child(row2)
	var s_on := _btn("Streamer: ON", func(): streamer = true; _mark_choice(row1, 0), false, 24)
	var s_off := _btn("Streamer: OFF", func(): streamer = false; _mark_choice(row1, 1), false, 24)
	var a_yes := _btn("Apps: YES", func(): apps_ok = true; _mark_choice(row2, 0), false, 24)
	var a_no := _btn("Apps: NO", func(): apps_ok = false; _mark_choice(row2, 1), false, 24)
	for b in [s_on, s_off]:
		b.custom_minimum_size = Vector2(114, 24)
		row1.add_child(b)
	for b in [a_yes, a_no]:
		b.custom_minimum_size = Vector2(114, 24)
		row2.add_child(b)
	_mark_choice(row1, 0 if streamer else 1)
	_mark_choice(row2, 0 if apps_ok else 1)
	var go := _btn("Start", func():
		asked_privacy = true
		save_settings()
		_finish_warning(), true, 30)
	go.position = Vector2(230, 304)
	go.size = Vector2(180, 30)
	warning.add_child(go)


func _mark_choice(row: HBoxContainer, i: int) -> void:
	for k in row.get_child_count():
		(row.get_child(k) as CanvasItem).modulate = Color.WHITE if k == i else Color(1, 1, 1, 0.4)


func _finish_warning() -> void:
	warning.visible = false
	m.meta.streamer = streamer
	_sync_settings_ui()
	show_title()
	maybe_scare()
	if OS.get_cmdline_user_args().has("--tour") and not m.demo:
		m.tour.start()


func _row_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(110, 0)
	return l


func _slider(cb: Callable) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.1
	s.custom_minimum_size = Vector2(170, 20)
	s.focus_mode = Control.FOCUS_NONE
	s.value_changed.connect(func(x): cb.call(x); save_settings(); m.sfx.play_pitched("ui_hover", -12.0, 0.8 + x * 0.6))  # (a tick per step, higher as it goes up)
	s.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var track: StyleBoxFlat = m._box(Color("ead7c5"), m.INK, 2, 3)
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	s.add_theme_stylebox_override("slider", track)
	var fill: StyleBoxFlat = m._box(m.MINT, m.INK, 2, 3)
	fill.content_margin_top = 4
	fill.content_margin_bottom = 4
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	return s


func _next_speed() -> void:
	speed_i = (speed_i + 1) % SPEEDS.size()
	m.text_speed = SPEEDS[speed_i][1]
	speed_btn.text = SPEEDS[speed_i][0]
	m.sfx.play("hold")
	save_settings()


func open_settings(from_title := false) -> void:
	settings_from_title = from_title
	_sync_settings_ui()
	pause_panel.visible = false
	settings_panel.visible = true
	settings_panel.reset_size()  # centred, and never past the bottom of the screen
	settings_panel.position.y = maxf(4.0, (360.0 - settings_panel.size.y) * 0.5)


func close_settings() -> void:
	settings_panel.visible = false
	if not settings_from_title and not title.visible:
		pause_panel.visible = true


# ---------- Pause menu (Esc or the Menu button) ----------

var opening := preload("res://scripts/opening.gd").new()
var topics: PanelContainer
var topic_grid: GridContainer


## Pip's first words, now that the questions are out of the way.
func _after_opening() -> void:
	if not m.mic.asked and m.demo == null:
		intro_mic = true
		_mic_page("Want to try a sound check?")
		_mic_text("Optional. Voice controls work locally. Only settings are saved. You can always use M instead and change this in Settings.")
		mic_rows.add_child(_btn("Enable mic and calibrate", _setup_intro_mic, false, 28))
		mic_rows.add_child(_btn("Skip - Use the M key", _skip_intro_mic, true, 28))
		mic_panel.show()
		mic_panel.move_to_front()
		return
	_greet()

var intro_mic := false

func _setup_intro_mic() -> void:
	mic_panel.hide()
	m.mic.allowed = true
	m.mic.asked = true
	mic_test.open(true)

func _skip_intro_mic() -> void:
	m.mic.allowed = false
	m.mic.asked = true
	if mic_test.visible:
		mic_test.close()
	else:
		mic_panel.hide()
		_save_mic()
		_greet()

func _greet() -> void:
	intro_mic = false
	m.say(m.LINES["start"].pick_random() if m.tut < 0 else "Hi! I'm Pip, and these are my friends! Press ROLL to throw the dice!", "happy")


func _build_topics() -> void:
	opening.m = m
	add_child(opening)
	topics = _panel(Vector2(12, 20), Vector2(616, 0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	topics.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	v.add_child(top)
	if not preload("res://scripts/demo.gd").on():
		top.add_child(_btn("Answer Pip's questions", func():
			topics.hide()
			pause_panel.hide()
			opening.begin(), false, 22))
	var head := _title_label("What you can handle")
	head.add_theme_font_size_override("font_size", 16)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(head)
	top.add_child(_btn("Back", func(): topics.hide(), true, 22))
	for b in top.get_children():
		if b is Button:
			b.add_theme_font_size_override("font_size", 14)
	topic_grid = GridContainer.new()
	topic_grid.columns = 2
	topic_grid.add_theme_constant_override("h_separation", 4)
	topic_grid.add_theme_constant_override("v_separation", 1)
	v.add_child(topic_grid)


func open_topics() -> void:
	pause_panel.hide()
	_fill_topics()
	topics.show()


func _fill_topics() -> void:
	for c in topic_grid.get_children():
		topic_grid.remove_child(c)
		c.queue_free()
	var t = m.fears.taste()
	for tag in t.DB.TOPICS:
		var now: String = t.limits.get(tag, "standard")
		var b := _btn("%s: %s" % [t.DB.TOPICS[tag], {"standard": "on", "gentle": "gentler", "avoid": "left out"}[now]], func():
			t.set_limit(tag, {"standard": "gentle", "gentle": "avoid", "avoid": "standard"}[now])
			m._save()
			_fill_topics(), false, 21)
		b.custom_minimum_size.x = 300
		b.add_theme_font_size_override("font_size", 14)
		topic_grid.add_child(b)


# ---------- Microphone ----------

var mic_book := {}          # what is saved: allowed, asked, device, sensitivity, floor
var mic_panel: PanelContainer
var mic_rows: VBoxContainer
var mic_status: Label
var mic_test = preload("res://scripts/voice_input/mic_test.gd").new()
var mic_then := Callable()


## Called once main.mic exists.
func use_mic_settings() -> void:
	m.mic.from_book(mic_book)
	mic_test.setup(m)
	m.mic.status_changed.connect(_mic_changed)


func _save_mic() -> void:
	mic_book = m.mic.to_book()
	save_settings()


func _mic_changed() -> void:
	if mic_panel.visible and is_instance_valid(mic_status):
		mic_status.text = m.mic.status()


func _build_mic() -> void:
	mic_panel = _panel(Vector2(150, 60), Vector2(340, 0))
	mic_rows = VBoxContainer.new()
	mic_rows.add_theme_constant_override("separation", 5)
	mic_panel.add_child(mic_rows)
	add_child(mic_test)
	mic_test.closed.connect(func():
		if intro_mic:
			_greet()
		else:
			open_mic())


func _mic_text(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(320, 0)
	l.add_theme_font_size_override("font_size", 14)
	mic_rows.add_child(l)
	return l


func _mic_page(title_text: String) -> void:
	for c in mic_rows.get_children():
		mic_rows.remove_child(c)
		c.queue_free()
	mic_status = null
	var head := _title_label(title_text)
	head.add_theme_font_size_override("font_size", 16)
	mic_rows.add_child(head)


## A plain question, outside the story. Asked once, the first time something wants to listen.
func ask_mic(then: Callable) -> void:
	if m.mic.asked:
		then.call()
		return
	mic_then = then
	_mic_page("Use your microphone?")
	_mic_text("The next part can listen for the word \"Marco\".\nYour voice is checked on this computer. It is never recorded, saved or sent anywhere.\nIf you say no, press M instead. Nothing is missed.")
	for choice in [["No, use the M key", false], ["Yes, use my microphone", true]]:
		mic_rows.add_child(_btn(choice[0], func():
			m.mic.allowed = choice[1]
			m.mic.asked = true
			close_mic(), false, 26))
	mic_panel.show()
	mic_panel.move_to_front()


func open_mic() -> void:
	mic_then = Callable()
	_fill_mic()
	mic_panel.show()
	mic_panel.move_to_front()


func _fill_mic() -> void:
	var mic = m.mic
	_mic_page("Microphone")
	_mic_text("Optional voice controls and local voice effects. Only settings are saved. Use M instead of speaking.")
	mic_rows.add_child(_btn("Microphone: " + ("on" if mic.allowed else "off"), func():
		mic.allowed = not mic.allowed
		mic.asked = true
		if not mic.allowed:
			mic.close()
		_save_mic()
		_fill_mic(), false, 24))
	mic_rows.add_child(_btn("Set up and test", open_mic_test, false, 24))
	mic_status = _mic_text(mic.status())
	mic_rows.add_child(_btn("Back", close_mic, true, 24))
	if mic_panel.visible:
		_fit.call_deferred(mic_panel)


func open_mic_test() -> void:
	mic_panel.hide()
	mic_test.open()


func close_mic() -> void:
	var then := mic_then
	mic_then = Callable()
	mic_panel.hide()
	if not is_instance_valid(m.meta.hall):
		m.mic.close()
	_save_mic()
	if then.is_valid():
		then.call()


func _build_pause() -> void:
	_build_topics()
	_build_mic()
	pause_panel = _panel(Vector2(210, 51), Vector2(220, 0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pause_panel.add_child(v)
	pause_title = _title_label("Paused")
	v.add_child(pause_title)
	v.add_child(_btn("Keep playing", func(): pause_panel.visible = false, true, 24))
	v.add_child(_btn("Settings", func(): open_settings(false), false, 24))
	v.add_child(_btn("What you can handle", open_topics, false, 24))
	ledger_btn = _btn("Ledger", open_ledger, false, 24)
	var pair := HBoxContainer.new()
	v.add_child(pair)
	pair.add_child(ledger_btn)
	tapes_btn = _btn("Tapes", open_tapes, false, 24)
	pair.add_child(tapes_btn)
	for b in [ledger_btn, tapes_btn]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	archive_btn = _btn("Messages", m.meta.open_chat, false, 24)
	v.add_child(archive_btn)
	memory_btn=_btn("Next memory",func():
		pause_panel.hide()
		m.campaign.manual=true
		m.campaign.opportunity(),false,22)
	memory_btn.hide()
	v.add_child(memory_btn)
	v.add_child(_btn("Quit to main menu", func(): m.quit_to_menu(), false, 24))
	v.add_child(_btn("Quit game", func(): m.quit_to_menu(); get_tree().quit(), false, 24))


## Late in the game there are nine buttons in here. Quit must never fall off the screen.
func _fit_pause() -> void:
	ledger_btn.get_parent().visible = ledger_btn.visible or tapes_btn.visible
	pause_title.show()
	pause_panel.reset_size()
	if pause_panel.get_combined_minimum_size().y > 350.:
		pause_title.hide()
		pause_panel.reset_size()
	pause_panel.position.y = maxf(4., (360.-pause_panel.get_combined_minimum_size().y)*.5)

func toggle_pause() -> void:
	if settings_panel.visible:
		close_settings()  # (from the title too)
		return
	if intro_mic and (mic_panel.visible or mic_test.visible):
		_skip_intro_mic()
		return
	if mic_test.visible:
		mic_test.close()
		return
	if mic_panel.visible:
		if not mic_then.is_valid():
			close_mic()
		return
	if topics.visible:
		topics.hide()
		return
	if opening.visible:
		return
	if title.visible or m.meta.archive_visible() or m.meta.speaking or m.meta.breaking or m.props.visiting or m.morph.busy:
		return
	if pause_panel.visible and m.phase == "play":
		m.meta.repeat("pause")  # (counted as you come back from it: pause, unpause, pause...)
	if settings_panel.visible:
		close_settings()
		return
	if ledger_panel.visible:
		ledger_panel.visible = false
		return
	if scare_layer.visible:
		return
	# The Ledger only shows up once something has been lost or found.
	ledger_btn.visible = not m.hz.ledger.is_empty() or not m.hz.notes.is_empty()
	tapes_btn.visible = not m.tapes.found().is_empty() or m.hz.meta.has("devlog")
	archive_btn.visible = m.arc_stage() >= 4 or int(m.hz.answers.get("seat_count", 0)) > 0 or m.hz.notes.has(6)
	if m.demo:                 # the archive is part of the full game
		tapes_btn.hide()
		archive_btn.hide()
	memory_btn.visible=m.campaign.live() and not m.flashes.calm and m.campaign.candidate()!="" and (m.phase=="shop" or m.cur[0]<0)
	pause_panel.visible = not pause_panel.visible
	_fit_pause()
	if pause_panel.visible:
		m.flashes.on_pause()
		m.props.nudge()


# ---------- Developer panel (F9): see the uncanny side without playing 30 runs ----------

func _build_dev() -> void:
	dev_panel = _panel(Vector2(6, 6), Vector2(630, 348))
	dev_panel.z_index = 50
	dev_home = VBoxContainer.new()
	dev_home.alignment = BoxContainer.ALIGNMENT_CENTER
	dev_panel.add_child(dev_home)
	dev_home.add_child(_title_label("DEVELOPER   /   F9"))
	dev_home.add_child(_btn("Choose a file for run tools", toggle_dev, true))
	_campaign_check(dev_home)
	dev_home.add_child(_btn("True wipe clean", _confirm_wipe))
	dev_home.hide()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	var cols_box := HBoxContainer.new()
	cols_box.add_theme_constant_override("separation", 10)
	var scroll := ScrollContainer.new()
	dev_panel.add_child(scroll)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 6)
	scroll.add_child(page)
	_phobias(page)
	_table_toys(page)
	page.add_child(cols_box)
	dev_columns = page
	cols_box.add_child(v)
	var v2 := VBoxContainer.new()
	v2.add_theme_constant_override("separation", 3)
	v2.custom_minimum_size = Vector2(290, 0)
	cols_box.add_child(v2)
	var h := Label.new()
	h.text = "DEVELOPER  (F9 to hide)"
	h.add_theme_color_override("font_color", m.PINK)
	v.add_child(h)
	var reset := _btn("True wipe clean", _confirm_wipe, false, 24)
	v.add_child(reset)
	dev_info = Label.new()
	dev_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dev_info.custom_minimum_size = Vector2(290, 0)
	v.add_child(dev_info)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 4)
	g.add_theme_constant_override("v_separation", 4)
	v.add_child(g)
	g.columns = 3
	for spec in [["Next run", 0], ["+5 runs", -5], ["Run 1", 1], ["Stage 2", 5], ["Stage 3", 8], ["Stage 6", 11], ["Stage 8", 16], ["Stage 10", 18], ["Run 36", 36]]:
		var b := _btn(spec[0], _dev_runs.bind(spec[1]), false, 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(b)
	dev_force_btn = _btn("Force: none", _dev_cycle_force, false, 20)
	dev_force_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_child(dev_force_btn)
	var c := _btn("+50 coins", func(): m.coins += 50; m.refresh(), false, 20)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_child(c)
	var w := _btn("Win round", _dev_win, false, 20)
	w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_child(w)
	var r := _btn("Reload", func(): _dev_runs(-1), false, 20)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_child(r)
	var sp := _btn("Quit speech", _dev_speech, false, 20)
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_child(sp)
	var fg := _btn("Forget me", func(): m.meta.forget(); _dev_refresh(), false, 20)
	fg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_child(fg)
	fear_dev.build(self, v)
	var hh := Label.new()
	hh.text = "HORROR"
	hh.add_theme_color_override("font_color", m.PINK)
	v2.add_child(hh)
	dev_horror = Label.new()
	dev_horror.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dev_horror.custom_minimum_size = Vector2(290, 0)
	v2.add_child(dev_horror)
	var g2 := GridContainer.new()
	g2.columns = 3
	g2.add_theme_constant_override("h_separation", 4)
	g2.add_theme_constant_override("v_separation", 4)
	v2.add_child(g2)
	for spec in [["Dist +1", func(): m._distort(1.0)], ["Dist -1", func(): m._distort(-1.0)], ["Flash", func(): m._wrong_frame(false)],
			["Fade", _dev_fade], ["Return", func(): m._do_return()], ["Glow -30", func(): m.glow -= 30.0],
			["Sleepy", func(): m.sleepy[randi() % 5] = true], ["Note", _dev_note], ["Silence", func(): m._silence()],
			["6th die", func(): m.sixth_die.visible = true], ["Big scare", play_scare], ["Heal", _dev_heal],
			["Pip smack", _dev_smack], ["Lose x10", func(): m.hz.answers["lose_streak"] = 10],
			["Pic 1s", _dev_pic.bind(1.0)], ["Pic blink", _dev_pic.bind(0.0)], ["Pic: " + _pic_kind, _dev_pic_cycle],
			["Stare", func(): m.flashes.stare(4.0)], ["Cue", func(): m.sfx.play("chime", -9.0)],
			["Peek", func(): m.follower.peek()], ["Steps", func(): m.follower.footsteps(-1)], ["Nudge", func(): m.props.nudge("dev")], ["Replace", func(): m.hz.replaced[randi() % 5] = true; m._rebuild_faces()],
			["Calm run", func(): m.flashes.calm = not m.flashes.calm; _dev_refresh()], ["Autoplay", func(): m.hz.meta.erase("autoplay"); m.hz.answers.erase("big_at"); m.flashes.autoplay()],
			["Pacing reset", func(): m.flashes.quiet_until = 0.0; m.flashes.dread = 0.0; m.flashes.relaxing = false; m.hz.answers.erase("big_at")],
			["Good day", func(): m.hz.meta.erase("good_day_%d" % L.phase_of(m.srun())); m.flashes.dev_next = "good_day"; m.new_run()], ["Rest (R)", func(): m.flashes.rest()],
			["Safe tune", func(): m.flashes.play_safe(true)], ["Safe break", func(): m.hz.meta.erase("motif_broken"); m.flashes.motif_break()],
			["Ghost run", func(): m.flashes.ghost_run(); m.new_run()], ["Copy memory", func(): m.say("...", "normal", "Bo: \"%s\"" % m.flashes.copy_memory())],
			["Sins", func(): m.flashes.dev_sins = not m.flashes.dev_sins; m.queue_redraw(); m.flashes.stare(3.0)],
			["A: sync", func(): m.anim.dev_force = "sync"], ["A: turn", func(): m.anim.dev_force = "turn"],
			["A: blink", func(): m.anim.dev_force = "blink"], ["A: smear", func(): m.anim.dev_force = "smear"],
			["A: stuck eyes", func(): m.anim.dev_force = "stuck"], ["A: tip die", func(): m.anim.dev_force = "tip"],
			["Bo gasp", func(): m.anim.dev_force = "gasp"], ["Tilly pose", func(): m.anim.dev_force = "pose"],
			["Mags watch", func(): m.anim.dev_force = "watch"], ["Biscuit chew", func(): m.hz.meta.erase("pip_eaten"); m.anim.dev_force = "chew"],
			["Pip lean +3", func(): m.hz.answers["lean"] = int(m.hz.answers.get("lean", 0)) + 3], ["Greed trail", func(): m.anim.greed_trail()],
			["Bug", func(): m.arc._bug(["checker", "offset", "behind", "clip"].pick_random())], ["Bug again", func(): m.arc.again()],
			["Admit", func(): m.hz.meta.erase("admitted"); m.arc.admit()], ["Group photo", func(): m.hz.answers.erase("group_photo"); m.arc.group_photo()],
			["Love", func(): for k in 5: m.hz.meta.erase("love_%d" % k)], ["Rehearse", func(): m.arc.rehearse()],
			["Thank", func(): m.arc.thanked = false; m.arc.thank()], ["False normal", func(): m.arc.on_open_file()],
			["All tapes", func(): for id in m.tapes.TAPES: m.tapes.unlock(id, true)], ["June's version", func(): m.june_version.open()],
			["Secret title", func(): m.meta.G["dev_secret"] = true; m.quit_to_menu()], ["JUN +1 month", func(): m.meta.G["born"] = float(m.meta.G.get("born", Time.get_unix_time_from_system())) - 30.0 * 86400.0; m.meta.save_mem()],
			["Follower seen", func(): m.follower.caught(true)],
			["Puppet (inside)", func(): m.hz.meta.erase("puppet"); m.puppet.start(true)], ["Puppet (real)", func(): m.hz.meta.erase("puppet"); m.puppet.start(false)],
			["Kill Bo", _dev_kill.bind(0)], ["Kill Tilly", _dev_kill.bind(1)], ["Kill Mags", _dev_kill.bind(2)],
			["Kill Biscuit", _dev_kill.bind(3)], ["Kill Nib", _dev_kill.bind(4)], ["Friend talk", func(): m.friends.said_this_run = false; m.friends.talk(randi() % 5)],
			["Dashboard", func(): m.product.show_dash()], ["Help button", func(): m.hz.meta.erase("help_btn"); m.product.help_button()],
			["Product line", func(): m.product.said_run = false; m.product.on_scored()],
			["Pip: next step of his face", func(): pause_panel.visible = false; m.morph.next_step()],
			["Pip: the last three faces", func(): pause_panel.visible = false; m.morph.next_step(true)],
			["Pip laughs", func(): pause_panel.visible = false; m.morph.laugh()],
			["Pip: heal (dev)", func(): m.hz.answers["wounds"] = 0; m.hz.answers["shed"] = 0; m.hz.answers["sewn"] = 0; m.hz.answers["wrapped"] = false; m.hz.answers["wrap_due"] = []; m.hz.answers["friend_skin"] = {}; m.hz.answers["friend_full"] = []; m.hz.answers["warp"] = 0.0; m.hz.answers["rip_stage"] = 0; m.hz.answers["blood"] = 0.0; m.morph.cache.clear(); m.morph.pool.clear(); m.morph.runs.clear(); m.hz.answers["flood"] = 0.0; m.morph.dice_marks.clear(); m.morph.dice_sub.clear(); m.morph.flood_touched.clear(); m._rebuild_faces()],
			["Knock (real)", func(): m.knocker.knock()],
			["Sound from nowhere", func(): print("ambience: ", m.ambience.play_one())],
			["Music darker >", func(): m.sfx.set_dark(m.sfx.dark + 0.1 if m.sfx.dark < 0.95 else 0.0); print("music dark ", m.sfx.dark)],
			["Voice line >", func(): m.voice.dev_next(1)], ["Voice stage >", func(): m.voice.dev_stage_next()], ["Voice play", func(): m.voice.dev_play()]]:
		var b2 := _btn(spec[0], spec[1], false, 20)
		b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g2.add_child(b2)
	var deep_title := Label.new()
	deep_title.text = "M008   OUT OF REACH"
	deep_title.add_theme_color_override("font_color",m.PINK)
	v2.add_child(deep_title)
	var dives := GridContainer.new()
	dives.columns = 3
	v2.add_child(dives)
	for jump in ["Opening","Dive","Shark","Mitten","Ending","Return"]:
		var jump_btn := _btn("To shop" if jump=="Return" else jump,func(): toggle_dev(); m.open_dive(jump),false,18)
		jump_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dives.add_child(jump_btn)
	v2.add_child(_btn("Arm next shop",func(): toggle_dev(); m.dive_armed = true,false,18))
	_sequences(v2)
	_experiments(v2)
	var mh := Label.new()
	mh.text = "OUTSIDE THE GAME"
	mh.add_theme_color_override("font_color", m.PINK)
	v2.add_child(mh)
	var g3 := GridContainer.new()
	g3.columns = 3
	g3.add_theme_constant_override("h_separation", 4)
	g3.add_theme_constant_override("v_separation", 4)
	v2.add_child(g3)
	for spec in [["Dad 3D", func(): toggle_dev(); m.meta._start_hall(true,true)], ["Question", _dev_question], ["Room", func(): toggle_dev(); m.meta.enter_room(1)], ["Room 2", func(): toggle_dev(); m.meta.enter_room(2)],
			["Console", func(): toggle_dev(); m.meta.show_shell()], ["Messages", func(): toggle_dev(); m.meta.open_chat()], ["Pip out", func(): m.meta.show_desk_pip()], ["Notepad", func(): m.meta.write_note()],
			["Eyes", func(): m.meta.outside.dev("eyes")], ["Creep", func(): m.meta.outside.dev("creep")], ["Archive", func(): m.meta.open_chat()],
			["Flash bar", func(): m.meta.outside.dev("flash")], ["Folder", func(): m.meta.outside.open_folder()], ["Tray", func(): m.meta.outside._tray_pressed(1, Vector2i.ZERO)],
			["App: taskmgr", func(): m.meta.apps.dev("taskmgr")], ["App: music", func(): m.meta.apps.dev("music")], ["App: stream", func(): m.meta.apps.dev("stream")]]:
		var b3 := _btn(spec[0], spec[1], false, 20)
		b3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g3.add_child(b3)
	var eh := Label.new()
	eh.text = "ENDINGS"
	eh.add_theme_color_override("font_color", m.PINK)
	v2.add_child(eh)
	var g4 := GridContainer.new()
	g4.columns = 4
	g4.add_theme_constant_override("h_separation", 4)
	g4.add_theme_constant_override("v_separation", 4)
	v2.add_child(g4)
	for spec in [["Fake", "fake"], ["Retained", "retained"], ["Kind", "kind"], ["Away", "away"], ["Maker", "2021"], ["Erased", "erased"], ["June", "june"], ["Ninth", "ninth"]]:
		var b4 := _btn(spec[0], _dev_ending.bind(spec[1]), false, 20)
		b4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g4.add_child(b4)


## Flash pictures (flashes.gd). "Pic 1s" holds it for a second so you can look at it properly.
var _pic_kind := "empty"


func _dev_pic(dur: float) -> void:
	m.flashes.flash(_pic_kind, dur)


func _dev_pic_cycle() -> void:
	var ks: Array = m.flashes.KINDS.keys()
	_pic_kind = ks[(ks.find(_pic_kind) + 1) % ks.size()]
	for b in dev_panel.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with("Pic: "):
			b.text = "Pic: " + _pic_kind


func _dev_smack() -> void:
	if m.cur[0] < 0 or m.phase != "play":
		return  # roll first
	toggle_dev()
	var worst := 0
	for i in 5:
		if int(m.dice[i][m.cur[i]]["v"]) < int(m.dice[worst][m.cur[worst]]["v"]):
			worst = i
	m.smack.smack(worst)


func _dev_ending(id: String) -> void:
	toggle_dev()
	if id == "2021":
		m.memory.play("2021")  # the Maker's last memory, which ends in "The Last Entry"
	else:
		m.endings.play(id)


# Only files created by the game. Leave unrelated files and the audio cache alone.
const RESET_FILES := ["slot1.json", "slot2.json", "slot3.json", "save.json", "pip_memory.json",
	"tour_save.json", "tour_pip_memory.json", "settings.json", "legacy-import.done",
	"maker_log.txt", "for_you.txt", "june/diary.txt", "june/voice_memo_014.txt",
	"june/for_pip.txt", "june/reply_to_june.txt", "june/drawing.png",
	"for_dad/FOR DAD.png", "for_dad/read me.txt"]
var wipe_dialog: PanelContainer
var wipe_status: Label


func _confirm_wipe() -> void:
	if not wipe_dialog:
		wipe_dialog = _panel(Vector2(110,75), Vector2(420,0))
		wipe_dialog.z_index = 65
		var v := VBoxContainer.new()
		wipe_dialog.add_child(v)
		wipe_status = Label.new()
		wipe_status.custom_minimum_size.x = 394
		wipe_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(wipe_status)
		v.add_child(_btn("Cancel", _cancel_wipe))
		v.add_child(_btn("Erase everything and quit", _erase_progress))
	dev_panel.hide()
	wipe_status.text = "True wipe clean? This permanently erases all three saves, Pip's memories, endings, settings, story files and your reply to June. The game will close. Reopen it for a first launch."
	wipe_dialog.show()


func _cancel_wipe() -> void:
	wipe_dialog.hide()
	dev_panel.show()


func _erase_progress() -> void:
	if not wipe_dialog or not wipe_dialog.visible:
		return
	var dir := DirAccess.open("user://")
	if not dir or dir.is_link("june") or dir.is_link("for_dad"):
		wipe_status.text = "Reset stopped. Check the game data folder and its links."
		return
	m.morph.cancel_wipe()
	m.save_path = ""
	for item in RESET_FILES:
		if (SaveFile.erase("user://" + item) if item.ends_with(".json") else dir.remove(item) if dir.file_exists(item) else OK) != OK:
			wipe_status.text = "Could not erase " + item + ". Close any editor using the file and retry. Some files may already be gone."
			return
	# Allow the button's click signal to finish before draining the mixer.
	_quit_clean.call_deferred()


func _quit_clean() -> void:
	m.set_process_mode(Node.PROCESS_MODE_DISABLED)
	for player in m.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
	var until := Time.get_ticks_msec() + 300
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
	get_tree().quit()


func toggle_dev() -> void:
	if wipe_dialog and wipe_dialog.visible:
		_cancel_wipe()
		return
	dev_home.visible = title.visible
	dev_columns.get_parent().visible = not title.visible
	dev_panel.visible = not dev_panel.visible
	if not title.visible:
		_dev_refresh()


## n = 0: next run. n = 5: five runs ahead. n = -1: restart this run number. Else: jump to run n.
func _dev_runs(n: int) -> void:
	if n == -5:
		m.runs += 4
	elif n == -1:
		m.runs -= 1
	elif n > 0:
		m.runs = n - 1
	m.new_run(n == 0)
	_dev_refresh()


func _dev_cycle_force() -> void:
	var ids: Array = [""] + L.EFFECTS.keys()
	var i := ids.find(m.dev_force)
	m.dev_force = ids[(i + 1) % ids.size()]
	dev_force_btn.text = "Force: " + (m.dev_force if m.dev_force != "" else "none")
	_dev_runs(-1)


func _dev_win() -> void:
	if m.phase != "play":
		return
	m.score = m.target - 1
	if m.cur[0] < 0:
		m.cur = [0, 0, 0, 0, 0]
	m.do_score()
	_dev_refresh()


## PHOBIAS: one button each, first thing in the panel. A click plays the whole encounter from its first second.
func _phobias(v: Control) -> void:
	var head := Label.new()
	head.text = "PHOBIAS   (click one to play all of it, from the very start)"
	head.add_theme_color_override("font_color", m.PINK)
	v.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	grid.custom_minimum_size.x = 598   # what shows without scrolling sideways. The tools below are wider
	grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(grid)
	for row in preload("res://scripts/fears/registry.gd").PHOBIAS:
		var b := _btn("%s:  %s" % [row[1], row[2]], play_phobia.bind(row[0]), true, 28)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)


## The things on the table that otherwise only turn up now and then: dares, the cups, the box, the new charms.
func _table_toys(v: Control) -> void:
	var head := Label.new()
	head.text = "NEW ON THE TABLE"
	head.add_theme_color_override("font_color", m.PINK)
	v.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.custom_minimum_size.x = 598
	grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(grid)
	for row in [["A dare", "dare"], ["Dare: still", "still"], ["Dare: eyes", "eyes"], ["Dare: look", "look"], ["Cups (shop)", "cups"], ["The sealed box", "box"], ["5 new charms", "charms"], ["5 luck charms", "luck"], ["Next shop", "shop"], ["+20 coins", "coins"]]:
		var b := _btn(row[0], _table_toy.bind(row[1]), false, 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)

var _toy_charms := 0
var _toy_luck := 0
func _table_toy(what: String) -> void:
	match what:
		"charms":
			var fresh := ["middle", "bookends", "ladder", "lonely", "heavy", "lastlight", "thirteen", "parrot", "nightlight", "glass", "stub", "frame", "button", "tag"]
			m.charms.clear()
			for i in 5: m.charms.append(fresh[(_toy_charms+i) % fresh.size()])
			_toy_charms += 5
		"luck":
			# Five that go together, and the next five: core/lucky.gd
			var sets := [["tracing", "eight", "clover", "sock", "leader"], ["leader", "wish", "clover", "doover", "scratch"], ["domino", "hungry", "still", "raffle", "flip"], ["fuzzy", "weight6", "weight1", "tracing", "window"], ["crown", "tracing", "flip", "sample", "still"]]
			m.charms.clear()
			for id in sets[_toy_luck % sets.size()]: m._got(id)
			_toy_luck += 1
		"shop":
			toggle_dev()
			if m.phase == "play" and not m.busy and not m.scene():
				m.coins += 20
				m.score = m.target
				if m.cur[0] < 0: await m.do_roll()
				await get_tree().create_timer(1.6).timeout
				m.do_score()
		"coins": m.coins += 20
		"box":
			toggle_dev()
			m.box.buy()
		"cups":
			toggle_dev()
			if m.phase != "shop":
				m.say("(dev) The cups are in the shop. Win this round first, then press it again.", "normal")
				return
			m.coins = maxi(m.coins, 2)
			m.cups.played = false
			m.cups.start()
		_:
			toggle_dev()
			if m.phase != "play" or m.busy or m.scene():
				m.say("(dev) Dares only come while a round is being played.", "normal")
				return
			m.coins = maxi(m.coins, 5)
			m.dares.begin(m.dares.DICE.keys().pick_random() if what == "dare" else what)
	m.refresh()


## A preview: nothing is saved or unlocked.
func play_phobia(id: String) -> void:
	if dev_panel.visible:
		toggle_dev()
	pause_panel.visible = false
	if id == "MARCO" and m.fears.allows(id):
		ask_mic(_open_phobia.bind(id))
	else:
		_open_phobia(id)


func _open_phobia(id: String) -> void:
	if is_instance_valid(m.meta.hall) or is_instance_valid(m.dive_room):
		return  # one at a time
	match id:
		"M008":
			m.open_dive("Shop")  # says so itself when the answers rule it out
			if is_instance_valid(m.dive_room) or m.fears.taste().eligibility(preload("res://scripts/rooms/dive/out_of_reach.gd").TAGS) == "avoid":
				return
		"F001":
			if m.fears.allows(id):
				m.meta._start_hall(true, true)
		_:
			m.fears.open_room(id, true)
	if not is_instance_valid(m.meta.hall) and not is_instance_valid(m.dive_room):
		m.say("(dev) Not now. Finish what's on screen, or check your limits in Settings.", "normal")


var fear_dev := preload("res://scripts/fears/dev_panel.gd").new()


var peripheral_test:=false
var marco_echo_test:=false
var short_dive_test:=false   # Out of Reach: the tide carries you through the empty stretches

## MAJOR SEQUENCES: each one on its own. What they are for: scripts/events/catalogue.gd.
func _sequences(v: Control) -> void:
	var sequences := preload("res://scripts/events/catalogue.gd")
	var head := Label.new()
	head.text = "M039   MAJOR SEQUENCES"
	head.add_theme_color_override("font_color", m.PINK)
	v.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 2
	v.add_child(grid)
	for id in sequences.ids():
		var b := _btn(sequences.info(id).title, _play_sequence.bind(id), false, 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)
	for pace in [["Real eyes (slow, as in play)", {}], ["Real eyes (quick look)", {"arrive": 5.0, "stay": 25.0}]]:
		var b := _btn(pace[0], _play_eyes.bind(pace[1]), false, 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)
	var faces := Label.new()
	faces.text = "PIP'S FACE   ON THE TABLE, NOT SAVED"
	faces.add_theme_color_override("font_color", m.PINK)
	v.add_child(faces)
	var fg := GridContainer.new()
	fg.columns = 3
	v.add_child(fg)
	for f in [["Form 1", {"wounds": 1, "sewn": 0}], ["Form 2", {"wounds": 2, "sewn": 1}], ["Form 3", {"wounds": 3, "sewn": 2}], ["Form 4", {"wounds": 4, "sewn": 3}], ["Form 5", {"wounds": 5, "sewn": 4}],
			["Form 6", {"wounds": 6, "sewn": 5}], ["Healed", {"wounds": 6, "sewn": 6}], ["Last: Kept Smile", {"final": true, "design": 0, "after": false}], ["Last: Hollow", {"final": true, "design": 1, "after": false}], ["Last: Portrait", {"final": true, "design": 2, "after": false}],
			["Kept Smile, after", {"final": true, "design": 0, "after": true, "quick": true}], ["Hollow, after", {"final": true, "design": 1, "after": true, "quick": true}], ["Portrait, after", {"final": true, "design": 2, "after": true, "quick": true}],
			["Last: tape 032", {"final": true, "after": false}], ["Off", {}]]:
		var fb := _btn(f[0], func(): toggle_dev(); m.alive.preview = f[1], false, 20)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fg.add_child(fb)
	var calm := CheckButton.new()
	calm.text = "Gentle version"
	calm.add_theme_font_size_override("font_size", 14)
	calm.add_theme_color_override("font_color", m.INK)
	calm.toggled.connect(func(on): m.events.forced_gentle = on)
	v.add_child(calm)


func _play_eyes(pace: Dictionary) -> void:
	toggle_dev()
	m.events.live.stop()
	if not m.events.live.start(pace):
		m.say("(dev) The eyes only fit an unhurt, drawn Pip, at the table.", "normal")


func _play_sequence(id: String) -> void:
	if dev_panel.visible:
		toggle_dev()
	pause_panel.visible = false
	if not m.events.play(id):
		m.say("(dev) Not now: start a hand first, and let the dice stop.", "normal")


func _campaign_check(v:Control):
	var box:=CheckButton.new()
	box.text="Campaign test"
	box.add_theme_font_size_override("font_size",14)
	box.add_theme_color_override("font_color",m.INK)
	campaign_checks.append(box)
	box.toggled.connect(func(on):
		m.campaign.configure(on)
		for item in campaign_checks:item.set_pressed_no_signal(m.campaign.enabled)
		for key in campaign_dependencies:
			var option:CheckButton=campaign_dependencies[key]
			option.disabled=m.campaign.enabled
			option.set_pressed_no_signal(m.clock.get(key) if not m.campaign.enabled else key=="enabled"))
	v.add_child(box)

func _experiments(v:Control):
	_campaign_check(v)
	var feedback:=CheckButton.new()
	feedback.text="Ask after encounters"
	feedback.add_theme_font_size_override("font_size",14)
	feedback.add_theme_color_override("font_color",m.INK)
	feedback.toggled.connect(func(on):m.campaign.survey.enabled=on)
	v.add_child(feedback)
	var status:=Label.new()
	status.add_theme_font_size_override("font_size",12)
	status.add_theme_color_override("font_color",m.INK)
	var export_btn:=_btn("Export playtest report",func():
		status.text="campaign_report.json" if m.campaign.export_report() else "Enable test or check storage",false,22)
	export_btn.add_theme_font_size_override("font_size",14)
	v.add_child(export_btn)
	v.add_child(status)
	var label:=Label.new()
	label.text="CORE TESTS  /  THIS SESSION"
	label.add_theme_color_override("font_color",m.PINK)
	v.add_child(label)
	var friendship:=CheckButton.new()
	friendship.text="Friendship preview"
	friendship.add_theme_font_size_override("font_size",14)
	friendship.add_theme_color_override("font_color",m.INK)
	friendship.toggled.connect(func(on):m.friendship.configure(m,on))
	v.add_child(friendship)
	var collapse:=CheckButton.new()
	collapse.text="Collapse preview"
	collapse.add_theme_font_size_override("font_size",14)
	collapse.add_theme_color_override("font_color",m.INK)
	collapse.toggled.connect(func(on):
		if on:friendship.button_pressed=true
		m.collapse.configure(m,on))
	friendship.toggled.connect(func(on):
		if not on:collapse.button_pressed=false)
	v.add_child(collapse)
	var cats:=OptionButton.new()                      # to listen to. Nothing here is saved
	for t in ["Cat music: as the story has it","Cat music: gone","Cat music: its last few notes","Cat music: a quarter","Cat music: half (early game)","Cat song: Soft Paws","Cat song: Two Cats on a Fence","Cat song: Windowsill","Cat song: Sunday Nap","Cat song: Waiting Up"]:cats.add_item(t)
	cats.selected=m.sfx.cat_try+1 if m.sfx.song_try=="" else 5+["paws","fence","sill","nap","wait"].find(m.sfx.song_try)
	cats.add_theme_font_size_override("font_size",14)
	cats.item_selected.connect(func(i):
		m.sfx.cat_try=mini(i-1,3)
		m.sfx.song_try=["paws","fence","sill","nap","wait"][i-5] if i>4 else ""
		m.sfx.set_track(m.sfx.want)
		m.sfx._cats_ready())
	v.add_child(cats)
	for test in [["peripheral_test","Workshop: peripheral"],["marco_echo_test","Marco: echo relays"],["short_dive_test","Dive: shorter swim (tide)"]]:
		var box:=CheckButton.new()
		box.text=test[1]
		box.add_theme_font_size_override("font_size",14)
		box.add_theme_color_override("font_color",m.INK)
		box.toggled.connect(func(on):set(test[0],on))
		v.add_child(box)
	for pair in [["enabled","Story clock"],["dive","Dive after workshop + admission"],["marco","Marco after photo + admission"],["builds","Shop builds + rising prices"]]:
		var option:=CheckButton.new()
		option.text=pair[1]
		option.add_theme_font_size_override("font_size",14)
		option.add_theme_color_override("font_color",m.INK)
		option.add_theme_color_override("font_pressed_color",m.PINK)
		option.toggled.connect(_experiment.bind(pair[0]))
		if pair[0]!="builds":campaign_dependencies[pair[0]]=option
		v.add_child(option)
	var buttons:=GridContainer.new()
	buttons.columns=3
	v.add_child(buttons)
	for id in ["stage","face","friend","wrap","heal","detail"]:
		var button:=_btn("FX "+id,func(): toggle_dev(); m.spiral.signal_change(id),false,19)
		button.add_theme_font_size_override("font_size",14)
		buttons.add_child(button)
	var strength:=HSlider.new()
	strength.max_value=1.
	strength.step=.25
	strength.value=1.
	strength.tooltip_text="Transformation distortion. Reduced effects always take priority."
	strength.value_changed.connect(func(value):m.spiral.change_strength=value)
	v.add_child(strength)

func _experiment(value:bool,id:String):
	if id=="builds":m.builds.enabled=value
	else:m.clock.set(id,value)
	if id=="enabled":
		if value:
			var d:Dictionary=m.clock.data(m.hz.answers,m.legacy_story())
			m.clock.start(d,m.played_runs())
			m.flashes.calm=d.get("relief",false)
		else:m.flashes.calm=L.calm(m.legacy_story())
	_dev_refresh()
	m.refresh()

func _dev_refresh() -> void:
	if not dev_panel.visible:
		return
	fear_dev.refresh()
	var ph := L.phase_of(m.srun())
	var lines := []
	for id in m.uncanny:
		lines.append("- " + L.EFFECTS[id])
	dev_info.text = "Run %d    Phase %d: %s\nThis run:\n%s" % [m.runs, ph, L.PHASE_NAMES[ph], "\n".join(lines) if not lines.is_empty() else "- nothing odd"]
	var gap: float = maxf(0.0, m.flashes.quiet_until - Time.get_ticks_msec() / 1000.0)
	var big_wait: float = maxf(0.0, 2700.0 - (Time.get_unix_time_from_system() - float(m.hz.answers.get("big_at", 0.0))))
	if m.campaign.live():
		var timing:Dictionary=m.campaign.data()
		big_wait=maxf(0.,timing.due-timing.seconds)
	dev_info.text += "\nPacing: %s   quiet %ds   next big in %dm\nDread %d / %d%s" % ["CALM RUN" if m.flashes.calm else "normal", int(gap), int(big_wait / 60.0),
		int(m.flashes.dread), int(m.flashes._ceiling(ph)), "   RELAXING" if m.flashes.relaxing else ""]
	dev_horror.text = "Distortion %.2f (art %d)  Glow %d/%d\nFaded: %s" % [m.hz.dist, m.hz.level(), int(m.glow), int(m.hz.glow_max()), str(m.hz.fade)]
	if m.clock.enabled:
		var d:Dictionary=m.clock.data(m.hz.answers,m.legacy_story())
		dev_info.text+="\nStory %d / %.1f · %ds · %s" % [d.story,d.credit,d.seconds,m.clock.pending(d,m.hz.answers,m.hz.meta.has("admitted"),m.hz.meta)]
	dev_info.text += "\nPip remembers: %d runs, %d deaths, %d erased, %d quits" % [int(m.meta.G["total_runs"]), (m.meta.G["deaths"] as Array).size(), int(m.meta.G["erased"]), int(m.meta.G["quits"])]


func _process(delta: float) -> void:
	t += delta
	shade.visible = (pause_panel.visible or settings_panel.visible or ledger_panel.visible or tapes_panel.visible) and not title.visible
	if title.visible:
		title_pip.position.y = 14.0 + round(sin(t * 2.6) * 2.0)
		# Dice / Die: once Pip has known you a while, the title slips for a moment.
		var tr := int(m.meta.G.get("total_runs", 0))
		var every := 12.0 if tr < 36 else 5.0
		var slip := title_pip.visible and tr >= 16 and fmod(t, every) < (0.14 if tr < 36 else 0.9)
		if not secret_on:
			title_lbl.text = "Lucky You Should DIE" if slip or m.meta.G.get("retained", false) else "Lucky Little Dice"
		if jun_t > 0.0:
			jun_t -= delta
			if jun_t <= 0.0:
				title_pip.texture = m.pip_tex["happy"]


func _dev_fade() -> void:
	m.hz.extra += 1
	m.hz.erode(maxi(m.runs, 8), m.FRIENDS)
	m._rebuild_faces()
	m.refresh()
	_dev_refresh()


func _dev_note() -> void:
	var k: int = m.hz.next_note(36)
	if k >= 0:
		m.hz.notes.append(k)
	_dev_refresh()


func _dev_heal() -> void:
	var keep_scare: int = m.hz.scare
	m.hz = m.Horror.new()
	m.hz.scare = mini(keep_scare, 2)
	m.glow = 100.0
	m.sleepy = [false, false, false, false, false]
	m._rebuild_faces()
	m.refresh()
	_dev_refresh()


# ---------- The Ledger: what used to be here ----------

## TAPES: June's memos and the Maker's notes, found out of order (tapes.gd). Played as text, line by
## line, with the photo or document that goes with it beside it.
const TAPE_ART := {"006": "chair", "m05": "printout", "023": "desk3am", "029": "leash", "031": "thumb", "m02": "printout", "032": "chair", "015": "hall"}


func _build_tapes() -> void:
	tapes_panel = _panel(Vector2(20, 20), Vector2(600, 320))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	tapes_panel.add_child(v)
	v.add_child(_title_label("Tapes"))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(96, 230)
	h.add_child(sc)
	tapes_list = VBoxContainer.new()
	sc.add_child(tapes_list)
	tapes_text = RichTextLabel.new()
	tapes_text.bbcode_enabled = true
	tapes_text.custom_minimum_size = Vector2(300, 230)
	tapes_text.add_theme_color_override("default_color", m.INK)
	tapes_text.add_theme_constant_override("line_separation", -6)
	h.add_child(tapes_text)
	tapes_pic = TextureRect.new()
	tapes_pic.custom_minimum_size = Vector2(160, 120)
	tapes_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tapes_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(tapes_pic)
	tapes_text.selection_enabled=true
	tapes_text.focus_mode=Control.FOCUS_ALL
	var footer:=HBoxContainer.new()
	v.add_child(footer)
	transcript_mode.text="Text only"
	transcript_mode.tooltip_text="Select a tape to read the full transcript without audio."
	footer.add_child(transcript_mode)
	var close:=_btn("Close", func(): tapes_panel.visible = false; _tape_play += 1; m.voice.stop(), true, 28)
	close.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	close.focus_mode=Control.FOCUS_ALL
	footer.add_child(close)


func open_tapes() -> void:
	_tape_play+=1
	for c in tapes_list.get_children():
		c.queue_free()
	var f: Array = m.tapes.found()
	var ids: Array = f.duplicate()
	ids.sort()
	for id in ids:
		var item:=_btn(("TAPE " + id).to_upper(), play_tape.bind(id), false, 24)
		item.focus_mode=Control.FOCUS_ALL
		tapes_list.add_child(item)
	if m.hz.meta.has("devlog"):
		var log_btn:=_btn("Log",_read_maker_log,false,24)
		log_btn.focus_mode=Control.FOCUS_ALL
		tapes_list.add_child(log_btn)
	tapes_text.text = "[color=#7a6478]%s[/color]" % ("Pick a tape." if not f.is_empty() else "(no tapes yet)")
	tapes_pic.texture = null
	pause_panel.visible = false
	tapes_panel.visible = true
	transcript_mode.grab_focus()


func _dev_kill(i: int) -> void:
	m.hz.meta.erase("died_%d" % i)
	m.hz.fade[i] = 3
	pause_panel.visible = false
	m.friends.die(i)


func _record_when_visible(id:String,me:int,slot):
	# For long transcripts, wait for the last page. Switching slots or
	# backing out must never count as finishing a recording.
	await get_tree().process_frame
	while me==_tape_play and tapes_panel.is_visible_in_tree() and slot==m.hz:
		var bar:=tapes_text.get_v_scroll_bar()
		if tapes_text.is_finished() and bar.value+bar.page>=bar.max_value-1:
			m.tapes.presented(id,slot)
			return
		await get_tree().process_frame

func _read_maker_log():
	if not tapes_panel.is_visible_in_tree() or not m.hz.meta.has("devlog"):return
	_tape_play+=1
	var me:=_tape_play
	var slot=m.hz
	m.voice.stop()
	tapes_pic.texture=null
	tapes_text.text=m.meta.J.LOG
	tapes_text.scroll_to_line(0)
	_record_when_visible("maker_log",me,slot)

func play_tape(id: String) -> void:
	if not tapes_panel.is_visible_in_tree() or id not in m.tapes.found():return
	var slot=m.hz
	_tape_play += 1
	var me := _tape_play
	var art: String = TAPE_ART.get(id, "")
	tapes_pic.texture = ImageTexture.create_from_image(m.meta.PHOTOS.make(art)) if art != "" else null
	tapes_text.text = ""
	m.voice.stop()
	if transcript_mode.button_pressed:
		tapes_text.text="\n".join(m.tapes.lines(id))
		tapes_text.scroll_to_line(0)
		_record_when_visible(id,me,slot)
		return
	m.sfx.play("hold", -8.0)
	m.voice.play_tape(id)  # her real voice, if it's been recorded
	for l in m.tapes.lines(id):
		if me != _tape_play or not tapes_panel.is_visible_in_tree() or slot!=m.hz:
			return
		tapes_text.text += l + "\n"
		await get_tree().create_timer(0.25 if l == "" else 1.4).timeout
	_record_when_visible(id,me,slot)


func _build_ledger() -> void:
	ledger_panel = _panel(Vector2(120, 30), Vector2(400, 300))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	ledger_panel.add_child(v)
	v.add_child(_title_label("Ledger"))
	ledger_text = RichTextLabel.new()
	ledger_text.bbcode_enabled = true
	ledger_text.custom_minimum_size = Vector2(380, 220)
	ledger_text.add_theme_color_override("default_color", m.INK)
	ledger_text.add_theme_constant_override("line_separation", -6)
	v.add_child(ledger_text)
	v.add_child(_btn("Close", func(): ledger_panel.visible = false, true, 28))


func open_ledger() -> void:
	ledger_text.text = m.hz.ledger_bbcode(L.phase_of(m.srun()) >= 4 or m.flashes.dev_sins, m.runs, m.arc_stage() >= 7)
	if ledger_text.text.contains("avaritia") and not m.anim.trail_shown:
		m.anim.trail_shown = true
		m.anim.greed_trail()  # once a session: the cursor leaves something behind
	pause_panel.visible = false
	ledger_panel.visible = true
	m.sfx.play("hold", -6.0)


# ---------- The one loud scare ----------
# The first time the game opens after Nib fades, the title screen loads the old JUN save
# instead of yours, for one terrible second (docs/story.md, phase 4). It happens once per file.

func _build_scare() -> void:
	scare_layer = Control.new()
	scare_layer.size = size
	scare_layer.visible = false
	scare_layer.z_index = 60
	add_child(scare_layer)
	var bg := ColorRect.new()
	bg.color = Color("0b0709")
	bg.size = size
	scare_layer.add_child(bg)


## Returns true if the scare played (the title then shows as normal afterwards).
func maybe_scare() -> bool:
	for k in 3:
		var d := _read_file(k + 1)
		var h = d.get("horror", {})
		if h is Dictionary and int(h.get("scare", 0)) == 1:
			h["scare"] = 2
			d["horror"] = h
			SaveFile.write(file_path(k + 1), d)
			play_scare()
			return true
	return false


func play_scare() -> void:
	m.weird()
	for c in scare_layer.get_children().slice(1):
		c.queue_free()
	var face := TextureRect.new()
	face.texture = m.U.face(Color("f7a8c4"), 4, "normal", true, true, 2.0, 4812)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_SCALE
	face.size = Vector2(300, 300)
	face.position = Vector2(170, 4)
	scare_layer.add_child(face)
	var l := Label.new()
	l.text = "Loading JUN...   run 4,813"
	m.meta.G["jun_loaded"] = true
	l.add_theme_color_override("font_color", Color("e8dcd8"))
	l.position = Vector2(0, 318)
	l.size = Vector2(640, 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scare_layer.add_child(l)
	scare_layer.visible = true
	m.sfx.music.stream_paused = true
	m.sfx.play("scare", 4.0)
	var shake := create_tween().set_loops(10)
	shake.tween_property(face, "position", Vector2(166, 2), 0.03)
	shake.tween_property(face, "position", Vector2(174, 6), 0.03)
	await get_tree().create_timer(1.1).timeout
	shake.kill()
	scare_layer.visible = false
	# Then the title is just there, as if nothing happened. Pip is not smiling.
	m.sfx.music.stream_paused = false
	title_pip.texture = m.pip_tex["normal"]
	jun_t = 4.0


## Runs the next meta event that hasn't happened yet (in story order), ignoring its run number.
func _dev_question() -> void:
	toggle_dev()
	for e in m.meta.EVENTS:
		if not m.hz.meta.has(e["id"]):
			m.meta.run_event(e["id"])
			return
	m.say("(dev) All meta events done. Use Heal all to reset them.", "normal")


## Plays the quit speech as if you had quit mid-run (shift-click count: uses this file's real quit count).
func _dev_speech() -> void:
	toggle_dev()
	var ctx := {"round": m.round_n, "score": m.score, "target": m.target, "hands": m.hands, "phase": m.phase, "last": m.last_text}
	if m.phase == "over":
		ctx["phase"] = "play"
	m.meta.quit_speech(ctx, false)
