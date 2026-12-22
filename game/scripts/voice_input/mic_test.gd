extends PanelContainer
## Pip's optional sound check. Always use the original pastel sprites.
## It only uses main.mic's own functions and signals, so the new page can do the same:
##   start_calibration(), calibration.again() / skip(), use_device(), use_output(), set_feedback(),
##   effects.use(), and the signals at the top of microphone.gd.

signal closed

const PHRASES := ["hello pip","lucky little dice","rainbow butterfly","marco"]
const SAY := {"silence": "Stay quiet. Measuring your room...", "whisper": "Now whisper anything you like.",
	"speech": "Now talk normally.", "loud": "Now a bit louder. Only as loud as is comfortable."}

class StageArt extends Control:
	var faces: Dictionary
	var beat := 0.
	var phase := "speech"
	var level := 0.
	func _process(dt: float):
		if is_visible_in_tree():
			beat += dt
			queue_redraw()

	func _draw():
		var ink := Color("3e283f")
		var metal := phase=="loud"
		var x := 144.
		var y := 23.+roundf(sin(beat*(9 if metal else 2))*2.)
		draw_rect(Rect2(0,0,size.x,49),Color("473051" if metal else "f7e5d3"))
		for s in [-1,1]:
			for i in 7:
				var h := 3.+roundf((7-i)*2.7*(.25+level+.18*sin(beat*4+i)))
				draw_rect(Rect2(x+s*(48+i*11)-3,25-h,6,h*2),Color("ffce5c" if metal else "e7769a"))
		draw_texture_rect(faces["blink" if phase=="silence" else ("normal" if phase=="whisper" else "happy")],Rect2(x-22,y-22,44,44),false)
		if phase=="whisper":
			draw_line(Vector2(x,y+6),Vector2(x,46),ink,8)
			draw_line(Vector2(x,y+6),Vector2(x,46),Color("ffb4ce"),5)
			draw_circle(Vector2(x,y+6),3,Color("ffb4ce"))
		elif metal:
			draw_rect(Rect2(x-17,y-4,34,3),ink)
			for s in [-1,1]:
				draw_rect(Rect2(x+s*8-6,y-3,12,8),ink)
				draw_rect(Rect2(x+s*8-4,y-2,3,2),Color.WHITE)
			draw_line(Vector2(x-5,y+15),Vector2(x+34,y+3),ink,6)
			draw_circle(Vector2(x-7,y+15),9,ink)
			draw_circle(Vector2(x-7,y+15),7,Color("f15074"))
			draw_line(Vector2(x-6,y+15),Vector2(x+34,y+3),Color("ffc452"),2)

var mascot := StageArt.new()
var m
var mic
var left := VBoxContainer.new()
var right := VBoxContainer.new()
var bar := ProgressBar.new()
var mark := ColorRect.new()
var heard := Label.new()
var guide := Label.new()
var progress := ProgressBar.new()
var retry: Button
var skip: Button
var note := Label.new()
var ticks := {}
var found := {}

func setup(main) -> void:
	m = main
	mascot.faces = {"blink":m.A.pip("blink"),"normal":m.A.pip("normal"),"happy":m.A.pip("happy")}
	mascot.custom_minimum_size = Vector2(290,49)
	mascot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("fff8ef")
	paper.border_color = Color("422c40")
	paper.set_border_width_all(2)
	paper.set_corner_radius_all(7)
	paper.set_content_margin_all(7)
	add_theme_stylebox_override("panel",paper)
	for part in [mascot,bar,heard,guide,progress,note]:
		add_child(part)
	bar.add_child(mark)
	mark.color = Color("d8425c")
	mark.size = Vector2(2,12)
	add_child(left)
	add_child(right)
	mic = m.mic
	hide()
	mic.level_changed.connect(_level)
	mic.voice_changed.connect(func(k): if visible: _state(k))
	mic.word.connect(_word)
	mic.device_error.connect(func(text): if visible: note.text = text)
	mic.calibration_stage.connect(_stage)
	mic.calibration_progress.connect(func(_s,x): progress.value = x)
	mic.calibration_done.connect(_done)
	mic.status_changed.connect(func(): if visible: _state(mic.voice))

func open(first_setup := false) -> void:
	found.clear()
	note.text = "Nothing is recorded, saved or sent."
	mascot.phase = "speech"
	guide.text = "Let's do a sound check! Headphones work best."
	show()
	if mic.allowed:
		mic.open(PHRASES)
	_fill()
	move_to_front()
	if first_setup:
		if mic.live:
			mic.start_calibration()
		else:
			guide.text = "No microphone available. Use M or try again in Settings."

func _fit_sound_check():
	if not visible: return
	reset_size()
	scale = Vector2.ONE*minf(1.,minf(630./size.x,350./size.y))
	position = ((Vector2(640,360)-size*scale)*.5).floor()

func close() -> void:
	mic.calibration.stop()
	mic.close()
	m.menus._save_mic()
	hide()
	closed.emit()

func _label(text: String, into: Node, size := 13) -> Label:
	var l := Label.new()
	into.add_child(l)
	_dress(l,size)
	l.text = text
	return l

func _dress(l: Label, size := 13) -> void:
	l.add_theme_font_size_override("font_size",size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 290

func _button(text: String, into: Node, what: Callable) -> Button:
	var b: Button = m.menus._btn(text,what,false,20)
	b.add_theme_font_size_override("font_size",13)
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	into.add_child(b)
	return b

func _slide(text: String, into: Node, low: float, high: float, step: float, value: float, what: Callable) -> void:
	var row := HBoxContainer.new()
	into.add_child(row)
	var l := _label(text,row)
	l.custom_minimum_size.x = 120
	var s := HSlider.new()
	s.min_value = low
	s.max_value = high
	s.step = step
	s.value = value
	s.focus_mode = Control.FOCUS_NONE
	s.custom_minimum_size = Vector2(120,16)
	row.add_child(s)
	var n := _label("",row)
	n.custom_minimum_size.x = 44
	var show_it := func(v): n.text = ("%+d dB" % v) if high>2 else ("%d%%" % roundi(v/high*100))
	show_it.call(value)
	s.value_changed.connect(func(v): what.call(v); show_it.call(v))

## The old parts are thrown away each time, except the ones that keep moving.
func _fill() -> void:
	for keep in [bar,heard,guide,progress,note,mascot]:
		if keep.get_parent():
			keep.get_parent().remove_child(keep)
	for c in get_children():
		remove_child(c)
		c.queue_free()
	ticks.clear()
	var all := VBoxContainer.new()
	all.add_theme_constant_override("separation",3)
	add_child(all)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation",12)
	all.add_child(columns)
	left = VBoxContainer.new()
	right = VBoxContainer.new()
	for c in [left,right]:
		c.custom_minimum_size.x = 292
		c.add_theme_constant_override("separation",3)
		columns.add_child(c)
	_button("Microphone: "+("on" if mic.allowed else "off"),left,_toggle)
	_button("Input: "+mic.device,left,func(): _step(mic.devices(),mic.device,mic.use_device))
	_button("Output: "+mic.output,left,func(): _step(mic.outputs(),mic.output,mic.use_output))
	_button("Sensitivity: "+mic.mode.capitalize(),left,_next_mode)
	if mic.mode=="custom":
		_slide("Custom",left,0,1,.05,mic.sensitivity,func(v): mic.sensitivity = v)
	_slide("Input gain",left,-12,24,1,mic.gain_db,func(v): mic.gain_db = v)
	_slide("Noise threshold",left,0,.1,.002,mic.gate,func(v): mic.gate = v)
	bar.max_value = 1
	bar.step = .005
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(290,12)
	left.add_child(bar)
	if mark.get_parent()==null:
		mark.color = Color("d8425c")
		mark.size = Vector2(2,12)
		bar.add_child(mark)
	_dress(heard)
	left.add_child(heard)
	right.add_child(mascot)
	_dress(guide)
	right.add_child(guide)
	progress.max_value = 1
	progress.step = .01
	progress.show_percentage = false
	progress.custom_minimum_size = Vector2(290,8)
	right.add_child(progress)
	var row := HBoxContainer.new()
	right.add_child(row)
	_button("Calibrate",row,func(): if mic.live: mic.start_calibration())
	retry = _button("Try again",row,func(): mic.calibration.again())
	skip = _button("Skip this one",row,func(): mic.calibration.skip())
	retry.visible = false
	skip.visible = mic.calibration.running() and mic.calibration.stage>0
	_label("Say these, or click them instead:",right)
	var grid := GridContainer.new()
	grid.columns = 2
	right.add_child(grid)
	for p in PHRASES:
		ticks[p] = _button("",grid,func(): mic.press(p))
		ticks[p].custom_minimum_size.x = 142
		_tick(p)
	_button("Hear yourself: "+("on" if mic.effects.on else "off")+"  (use headphones)",right,func(): mic.set_feedback(not mic.effects.on); _fill())
	_button("Effect: "+mic.effects.kind.capitalize(),right,_next_effect)
	_slide("Voice volume",right,0,1,.05,mic.effects.volume,func(v): mic.effects.volume = v)
	_dress(note,12)
	note.custom_minimum_size.x = 380 if m.menus.intro_mic else 500
	var foot := HBoxContainer.new()
	all.add_child(foot)
	foot.add_child(note)
	if m.menus.intro_mic:
		_button("Skip - Use M",foot,m.menus._skip_intro_mic).custom_minimum_size.x = 108
	_button("Play" if m.menus.intro_mic else "Back",foot,close).custom_minimum_size.x = 80
	_state(mic.voice)
	_fit_sound_check.call_deferred()

func _toggle() -> void:
	mic.allowed = not mic.allowed
	mic.asked = true
	if mic.allowed:
		mic.open(PHRASES)
	else:
		mic.close()
	_fill()

func _step(list: Array, now: String, use: Callable) -> void:
	if not list.is_empty():
		use.call(list[(list.find(now)+1)%list.size()])
	_fill()

func _next_mode() -> void:
	var list: Array = mic.MODES.filter(func(x): return x != "auto" or not mic.measured.is_empty())
	mic.mode = list[(list.find(mic.mode)+1)%list.size()]
	_fill()

func _next_effect() -> void:
	var list: Array = mic.effects.KINDS.keys()
	mic.effects.use(list[(list.find(mic.effects.kind)+1)%list.size()])
	_fill()

func _level(x: float) -> void:
	if visible:
		mascot.level = clampf(x,0,1)
		bar.value = x
		mark.position.x = mic.meter_level(mic.threshold())*bar.size.x

func _state(kind: String) -> void:
	if not mic.live:
		heard.text = "Microphone off. Everything also works without it."
		return
	var words: String = {"ready": "ready","starting": "getting ready"}.get(mic.words.state,"not available")
	heard.text = "Hearing: %s. Words: %s%s" % [{"quiet": "nothing","whisper": "a whisper","speech": "speech","loud": "a loud voice"}[kind],words,
		(". Delay about %d ms" % mic.effects.delay()) if mic.effects.out else ""]

func _tick(p: String) -> void:
	ticks[p].text = ("✓ " if found.has(p) else "")+{"hello pip": "Hello, Pip!","lucky little dice": "Lucky Little Dice!","rainbow butterfly": "Rainbow butterfly!","marco": "Marco"}[p]

func _word(said: String, _sure: float, source: String) -> void:
	if visible and ticks.has(said):
		found[said] = true
		_tick(said)
		note.text = "Heard: "+ticks[said].text.trim_prefix("✓ ") if source=="voice" else "Chosen without a microphone."

func _stage(stage: String, state: String) -> void:
	if not visible:
		return
	retry.visible = state=="unheard"
	skip.visible = stage != "silence"
	if state=="listening":
		mascot.phase = stage
		guide.text = SAY[stage]
	elif state=="unheard":
		guide.text = "I didn't catch that one. Try again, or skip it."
	_fit_sound_check.call_deferred()

func _done(result: Dictionary) -> void:
	if not visible:
		return
	_fill()
	progress.value = 1
	guide.text = "All set. Sensitivity is now Automatic."
	mascot.phase = "speech"
	if result.noisy:
		guide.text += " Your room is quite loud, so a headset would help."
