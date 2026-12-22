extends Control
## A silent prop. Only renders scripted rows. No command interpreter or file access.
const PROMPT := "PS C:\\Users\\Player\\AppData\\Roaming\\Microsoft\\Windows\\Start Menu\\Programs\\Windows PowerShell> "
const FULL := Vector2i(1112, 628)
const START_DELAY := 0.85
var compact := false
var chrome: Control
var frame: ColorRect
var ui := SystemFont.new()
var rows: Array = []
var cues: Array = []
var elapsed := 0.0
var current := ""
var closed := false
var panel: RichTextLabel
var popup: Window
var overlay: CanvasLayer

func present(native: bool, script: Array) -> void:
	cues = script.duplicate(true)
	elapsed = -START_DELAY
	var area := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()) if native else Rect2i(Vector2i.ZERO, Vector2i(get_viewport_rect().size))
	compact = area.size.x < FULL.x or area.size.y < FULL.y
	var bounds := Vector2i(604, 340) if compact else FULL
	if native:
		popup = Window.new()
		popup.hide()
		popup.title = "Windows PowerShell"
		popup.borderless = true
		popup.size = bounds
		popup.force_native = true
		popup.unresizable = true
		popup.unfocusable = true
		popup.close_requested.connect(dismiss)
		add_child(popup)
		popup.position = area.position + (area.size - bounds) / 2
	else:
		overlay = CanvasLayer.new()
		overlay.layer = 138
		add_child(overlay)
	frame = ColorRect.new()
	frame.color = Color("0c0c0c")
	frame.size = Vector2(bounds)
	if native:
		popup.add_child(frame)
	else:
		overlay.add_child(frame)
		frame.position = Vector2((area.size - bounds) / 2)
	ui.font_names = PackedStringArray(["Segoe UI", "Arial"])
	ui.font_weight = 600
	chrome = Control.new()
	chrome.size = Vector2(bounds.x, 32 if compact else 40)
	frame.add_child(chrome)
	chrome.draw.connect(_bar)
	_close_button(169 if compact else 204, 36, true)
	_close_button(bounds.x - 46, 46, false)
	panel = RichTextLabel.new()
	panel.position = Vector2(8, chrome.size.y + (5 if compact else 9))
	panel.size = frame.size - panel.position - Vector2(6, 3)
	panel.scroll_active = false
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mono := SystemFont.new()
	mono.font_names = PackedStringArray(["Cascadia Mono", "Cascadia Code", "Consolas", "Courier New"])
	panel.add_theme_font_override("normal_font", mono)
	panel.add_theme_font_size_override("normal_font_size", 12 if compact else 16)
	panel.add_theme_constant_override("line_separation", (15 if compact else 19) - ceili(mono.get_height(12 if compact else 16)))
	frame.add_child(panel)
	if native:
		popup.show()
	_process(0.0)

func _bar() -> void:
	var w := chrome.size.x
	var h := chrome.size.y
	var cy := h * 0.5
	var ink := Color("eeeeee")
	chrome.draw_rect(Rect2(0, 0, w, h), Color("2d2d2d"))
	var tab := StyleBoxFlat.new()
	tab.bg_color = frame.color
	tab.corner_radius_top_left = 8
	tab.corner_radius_top_right = 8
	var end := 205.0 if compact else 248.0
	chrome.draw_style_box(tab, Rect2(8, h * 0.2, end - 8, h * 0.8))
	var y := roundf(h * 0.6)
	chrome.draw_colored_polygon(PackedVector2Array([Vector2(19,y-6),Vector2(34,y-6),Vector2(31,y+6),Vector2(16,y+6)]), Color("2771cc"))
	chrome.draw_polyline(PackedVector2Array([Vector2(22,y-4),Vector2(25,y),Vector2(20,y+4)]), ink, 1.5, true)
	chrome.draw_line(Vector2(25,y+3), Vector2(30,y+3), ink)
	chrome.draw_string(ui, Vector2(43,y+5), "Windows PowerShell", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
	chrome.draw_line(Vector2(end+17,y), Vector2(end+27,y), ink)
	chrome.draw_line(Vector2(end+22,y-5), Vector2(end+22,y+5), ink)
	chrome.draw_line(Vector2(end+38,y-11), Vector2(end+38,y+11), Color("414141"))
	chrome.draw_polyline(PackedVector2Array([Vector2(end+47,y-2),Vector2(end+51,y+2),Vector2(end+55,y-2)]), ink, 1.0, true)
	chrome.draw_line(Vector2(w-119,cy),Vector2(w-109,cy),ink)
	chrome.draw_rect(Rect2(w-73,cy-5,9,9),ink,false,1.0)


func _close_button(x: float, width: float, tab: bool) -> void:
	var button := Button.new()
	button.position = Vector2(x, chrome.size.y * 0.2 if tab else 0.0)
	button.size = Vector2(width, chrome.size.y - button.position.y)
	button.focus_mode = Control.FOCUS_NONE
	button.flat = true
	button.text = "×"
	button.add_theme_font_override("font", ui)
	button.add_theme_font_size_override("font_size", 15 if tab else 17)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color("333333") if tab else Color("c42b1c")
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(dismiss)
	chrome.add_child(button)


func dismiss() -> void:
	closed = true
	if popup:
		popup.hide()
	if overlay:
		overlay.hide()
	queue_free()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		dismiss()

func _prompt() -> String:
	return "PS C:\\Users\\Player\\AppData\\Roaming> " if compact else PROMPT


func _process(delta: float) -> void:
	if closed or not panel:
		return
	elapsed += delta
	while not cues.is_empty() and elapsed >= float(cues[0][0]):
		var cue: Array = cues.pop_front()
		match cue[1]:
			"close":
				dismiss()
				return
			"erase":
				if not rows.is_empty():
					rows.pop_back()
			"clear":
				rows.clear()
			_:
				rows.append(cue)
	var body := ""
	for row in rows.slice(maxi(0, rows.size() - 13)):
		var value: String = str(row[2]).replace(PROMPT, _prompt())
		match row[1]:
			"cmd", "type":
				var n := clampi(int((elapsed - float(row[0])) * 24.0), 0, value.length())
				var prefix := _prompt() if row[1] == "cmd" else ""
				body += prefix + "[color=#f9e69b]" + value.left(n) + "[/color]"
			"bar":
				var progress := smoothstep(0.0, 1.48, elapsed - float(row[0]))
				var width := roundi(26 * progress)
				body += "[color=#8dd3d0]" + value + "  [" + "#".repeat(width) + ".".repeat(26 - width) + "] %3d%%[/color]" % roundi(progress * 100)
			"warn":
				body += "[color=#ff8383]" + value + "[/color]"
			_:
				body += value
		body += "\n"
	if elapsed < 0.0:
		body = "Windows PowerShell 5.1\nCopyright (C) Microsoft Corporation. All rights reserved.\n\n" + _prompt().trim_suffix(" ")
		if fmod(elapsed + START_DELAY, 1.0) < 0.5:
			body += "│"
	elif not rows.is_empty() and rows.back()[1] != "bar" and fmod(elapsed, 0.9) < 0.5:
		body = body.trim_suffix("\n") + "│"
	if body != current:
		current = body
		panel.clear()
		panel.push_color(Color("cccccc"))
		panel.append_text(body)
		panel.pop()

static func scene_for(kind: String, guest: String, count: int) -> Array:
	var start := [
		[0, "line", "Windows PowerShell 5.1"],
		[0, "line", "Copyright (C) Microsoft Corporation. All rights reserved."],
		[0, "line", ""],
		[0, "line", PROMPT + "pip_helper.exe /resume"],
		[0, "line", "Restoring interrupted session ... OK"],
		[0, "line", "Working copy:  .\\June\\table_06.dat"],
		[0, "line", ""]]
	match kind:
		"restore":
			return start + [
				[0.2,"cmd","Restore-PipFriend -Last"],
				[1.45,"line","Portrait                         OK"],
				[1.56,"line","Voice                            OK"],
				[1.72,"warn","Memory                           No matching copy"],
				[2.6,"cmd","Copy-PipMemory -From Player"],
				[4.0,"bar","Replacing missing records"],
				[5.9,"line","Source retained: False"], [7.6,"close"]]
		"glow":
			return start + [
				[0.3,"cmd","Get-PipPower"], [1.1,"warn","Glow reserve below threshold."],
				[1.8,"line","Fallback source:  Player / time away"],
				[2.65,"bar","Reallocating idle time"], [4.4,"line","Estimated time remaining:  00:00:06"],
				[5.3,"erase"], [5.3,"line","Estimated time remaining:  until you close it"], [7.1,"close"]]
		"eye":
			return start + [
				[0.3,"cmd","Find-PipPortrait -Seat 06"], [1.7,"warn","No portrait on file."],
				[2.5,"line","Using June's drawing instead."], [3.2,"type","that's not how i remember you."], [6.0,"close"]]
		"leave":
			return start + [
				[0.1,"warn","Session ended by player."], [0.8,"cmd","Save-PipState -KeepSeat"],
				[2.0,"line","Chair 06 reserved."], [2.8,"type","leave the light on?"], [4.5,"close"]]
		_:
			return start + [
				[0.22,"cmd","Get-PipSeat -Index 06"],
				[1.36,"line","Owner       Recall cue     Returns    Type"],
				[1.4,"line","-----       ----------     -------    ----"],
				[1.48,"line","Player      %-14s %07d    OBSERVER" % [guest, count]],
				[2.45,"cmd","Set-PipSeat 06 Inventory"],
				[4.0,"bar","Updating player profile"],
				[5.65,"warn","Write conflict: player is still watching."],
				[6.8,"type","you weren't supposed to see this"],
				[8.8,"clear"], [8.82,"line",PROMPT + "pip_helper.exe /status"],
				[8.92,"line","No changes detected."], [10.25,"close"]]

