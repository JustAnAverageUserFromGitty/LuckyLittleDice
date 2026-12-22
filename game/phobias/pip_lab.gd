extends Control
## Standalone design lab. No main scene, platform integration or production saves.
const DB := preload("res://phobias/questions.gd")
const Prefs := preload("res://phobias/preferences.gd")
const A := preload("res://scripts/art.gd")
const R := preload("res://scripts/rules.gd")
const INK := Color("412c44")
const PAPER := Color("fffaf2")
const MINT := Color("a8dfcb")
const PINK := Color("ff96b6")
var model
var intro: Array
var current := {}
var rounds := 0
var faces := []
var holds := []
var rolls := 3
var note := ""
var notice := ""
var study := false
var variant := 5
var seen := []
var anchor := -1
var prior := -1
var charge := false
var first_ms := 0
var elapsed_ms := -1


var dev: PanelContainer

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
		get_viewport().set_input_as_handled()
		_toggle_dev()

func _toggle_dev() -> void:
	if is_instance_valid(dev):
		dev.queue_free()
		dev = null
		return
	dev = PanelContainer.new()
	dev.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dev)
	var list := VBoxContainer.new()
	list.alignment = BoxContainer.ALIGNMENT_CENTER
	dev.add_child(list)
	var info := Label.new()
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.text = "DEVELOPER   /   PIP LAB\n%d answers    •    %d practice hands\nFull run tools are in the main game after choosing a file." % [model.answers.size(),rounds]
	list.add_child(info)
	for caption in ["Resume   (F9)", "Preferences", "Reset practice profile…"]:
		var button := Button.new()
		button.text = caption
		button.pressed.connect(_toggle_dev)
		if caption == "Preferences":
			button.pressed.connect(_settings)
		elif caption.begins_with("Reset"):
			button.pressed.connect(_reset_prompt)
		list.add_child(button)

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg in ["--pip-study=3","--pip-study=5","--pip-study=8"]:
			variant = int(arg.get_slice("=",1))
			study = true
			model = Prefs.new()
	if model == null:
		model = Prefs.new("user://pip_design_lab_v1.json")
	rounds = model.last_round
	intro = DB.intro(variant,study)
	first_ms = Time.get_ticks_msec()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if model.invalid:
		_reset_prompt()
	elif model.finished:
		_table()
	else:
		_next()

func _box(rect: Rect2, tint: Color) -> void:
	var panel := Panel.new()
	panel.position = rect.position
	panel.size = rect.size
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.border_color = INK
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel",style)
	add_child(panel)

func _text(s: String,x:int,y:int,w:int,h:int,sz:=14,center:=false) -> void:
	var label := Label.new()
	label.text = s
	label.position = Vector2(x,y)
	label.size = Vector2(w,h)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_font_size_override("font_size",sz)
	label.add_theme_color_override("font_color",INK)
	add_child(label)

func _button(s:String,x:int,y:int,w:int,h:int,cb:Callable,tint:=PAPER) -> Button:
	var b := Button.new()
	b.text = s
	b.position = Vector2(x,y)
	b.size = Vector2(w,h)
	b.add_theme_font_size_override("font_size",13)
	for state in ["normal","hover","pressed","focus","hover_pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = tint if state=="normal" else tint.lightened(.28)
		style.border_color = INK if state=="normal" else Color("a62d62")
		style.set_border_width_all(2 if state=="normal" else 3)
		style.set_corner_radius_all(5)
		b.add_theme_stylebox_override(state,style)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		b.add_theme_color_override(key,INK)
	b.pressed.connect(func():
		if b.is_inside_tree() and not b.is_queued_for_deletion():
			cb.call())
	add_child(b)
	return b

func _base() -> void:
	for child in get_children():
		child.hide()
		child.queue_free()
	var bg := ColorRect.new()
	bg.color = Color("f6e2c8")
	bg.size = Vector2(640,360)
	add_child(bg)
	for i in 14:
		var stripe := ColorRect.new()
		stripe.color = Color("fff3dd80")
		stripe.size = Vector2(23,360)
		stripe.position.x = 48*i
		add_child(stripe)
	if notice!="":
		_text(notice,12,333,616,24,11,true)

func _header(line: String) -> void:
	_base()
	var pip := TextureRect.new()
	pip.texture = A.pip("happy")
	pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pip.size = Vector2(76,76)
	pip.position = Vector2(28,24)
	add_child(pip)
	_box(Rect2(117,16,502,94),PAPER)
	_text(line,133,23,468,79,16)
	_box(Rect2(21,124,598,199),MINT)

func _saved(ok: bool) -> void:
	notice = "" if ok else "Couldn’t save. Changes are for this session only."

func _next() -> void:
	for q in intro:
		if not model.answers.has(q.id):
			current = q
			_question()
			return
	_finish(false)

func _question() -> void:
	var opening: bool = not model.finished
	_header(current.line)
	var tag := "PIP   •   %d / %d"%[intro.find(current)+1,intro.size()] if opening else "A MOMENT WITH PIP"
	_text(tag,42,135,300,26,12)
	_button("Preferences",475,134,124,29,_settings)
	var count: int = current.labels.size()
	var width_each := int(558.0/count)
	for i in count:
		_button(current.labels[i],43+i*width_each,176,width_each-6,48,_reply.bind(i))
	_text("Your choices can change which stories appear. They stay on this device.",36,232,568,28,13,true)
	_button("Skip this one",43,272,164,34,_reply.bind(-1))
	_button("Skip to game" if opening else "No more questions",399,272,195,34,_finish.bind(true),PINK)

func _reply(index:int) -> void:
	var q: Dictionary = current
	_saved(model.answer(q,index))
	if not model.finished:
		_next()
	else:
		if index>=0:
			note = q.get("reply","Okay. I’ll remember that.")
		current = {}
		_table()

func _finish(skip:bool) -> void:
	if model.finished and not current.is_empty():
		model.answer(current,-1)
	current = {}
	_saved(model.finish_intro(skip or (not model.finished and model.answers.values().count('skip') == intro.size())))
	if elapsed_ms<0:
		elapsed_ms = Time.get_ticks_msec()-first_ms
		if study:
			print("Study opening ",variant," questions, ",elapsed_ms," ms, skip to game ",skip)
	_table()

func _settings() -> void:
	_base()
	_box(Rect2(16,12,608,315),PAPER)
	_text("Your preferences",31,18,294,36,18)
	_text("Tap to cycle   •   Standard / Gentle / Avoid",270,22,337,30,12)
	var tags := DB.TOPICS.keys()
	for i in tags.size():
		var tag: String = tags[i]
		var mode: String = model.limits.get(tag,"standard")
		_button(DB.TOPICS[tag]+"  ·  "+mode.capitalize(),29+293*(i%2),59+26*int(i/2),287,24,_cycle.bind(tag),{"avoid":PINK,"gentle":MINT}.get(mode,PAPER))
	_button("Reset…",30,277,96,34,_reset_prompt)
	_button("Pip chats   "+("On" if model.chats else "Off"),136,277,154,34,_toggle)
	_button("Story interests",300,277,180,34,_interests)
	_button("Done",493,277,117,34,_resume,PINK)

func _interests() -> void:
	_base()
	_box(Rect2(16,12,608,315),PAPER)
	_text("Story interests",36,19,554,34,18)
	_text("These choices never override Gentle or Avoid.",36,55,554,27,13)
	var items := DB.intro()
	for i in items.size():
		var q: Dictionary = items[i]
		for j in 3:
			var selected: bool = model.answers.get(q.id,"neutral")==q.keys[j]
			_button(q.labels[j],37+190*j,90+i*36,184,32,_prefer.bind(q,j),MINT if selected else PAPER)
	_button("Done",493,277,117,34,_settings,PINK)

func _prefer(q:Dictionary,index:int) -> void:
	model.answers.erase(q.id)
	var pending: String = model.pending
	_saved(model.answer(q,index))
	model.pending = pending
	_interests()

func _toggle() -> void:
	model.chats = not model.chats
	_saved(model.save())
	_settings()

func _cycle(tag:String) -> void:
	var mode: String = model.limits.get(tag,"standard")
	_saved(model.set_limit(tag,{"standard":"gentle","gentle":"avoid","avoid":"standard"}[mode]))
	_settings()

func _resume() -> void:
	if not model.finished:
		_next()
	elif not current.is_empty() and model.chats:
		_question()
	elif not current.is_empty():
		_finish(true)
	else:
		_table()

func _reset_prompt() -> void:
	_header("Reset this practice profile? This clears all preferences, including Avoid, and starts a new practice table.")
	_button("Reset profile",325,205,220,43,_reset,PINK)
	_button("Play without saving" if model.invalid else "Cancel",80,205,220,43,_cancel)

func _cancel() -> void:
	if model.invalid:
		model = Prefs.new()
		model.finished = true
		model.chats = false
		for tag in DB.TOPICS:
			model.limits[tag] = "avoid"
		_table()
	else:
		_settings()

func _reset() -> void:
	_saved(model.reset())
	rounds = 0
	seen.clear()
	_clear_hand()
	current = {}
	note = ""
	elapsed_ms = -1
	first_ms = Time.get_ticks_msec()
	_next()

func _clear_hand() -> void:
	faces.clear()
	holds.clear()
	rolls = 3
	charge = false
	anchor = -1
	prior = -1

func _table() -> void:
	_header(note if note!="" else "Let’s roll! Tap dice to keep them. You’ve got three rolls.")
	_text("PRACTICE   •   Hand %d"%(rounds+1),36,129,270,27,12)
	_button("Preferences",471,130,133,27,_settings)
	for i in 5:
		var b := _button("",69+103*i,168,86,65,_hold.bind(i),PINK if holds.size()>i and holds[i] else PAPER)
		var icon := TextureRect.new()
		icon.texture = A.die([Color("9de3ce"),Color("ffd37e"),Color("aacaf2"),Color("f6b8a7"),Color("c5b8ed")][i],faces[i].v if faces.size()>i else 1,faces.size()>i)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(17,7)
		icon.size = Vector2(52,52)
		b.add_child(icon)
	_button("Roll  (%d)"%rolls,45,244,158,36,_roll,PINK).disabled = rolls==0
	_button("Score",213,244,158,36,_score).disabled = faces.is_empty()
	if faces.is_empty():
		_button("Preview draw",381,244,210,36,_draw_preview)
		_button("Try Steady",381,286,210,28,_trial)
	elif charge and rolls>0 and prior<0:
		_button("Steady a free die",381,244,210,36,_steady)
	elif prior>0:
		_button("Restore %d on die %d"%[prior,anchor+1],381,244,210,36,_restore)
	_text("Sandbox   •   No story saves",45,286,316,25,12)

func _trial() -> void:
	charge = true
	note = "Sample reward · Steady lets you reroll a free die and take its old face back once."
	_table()

func _roll() -> void:
	if rolls==0:
		return
	if faces.is_empty():
		holds = [false,false,false,false,false]
		for i in 5:
			faces.append({"v":1,"mod":""})
	if prior>0:
		prior = -1
		anchor = -1
	elif anchor>=0:
		prior = faces[anchor].v
		charge = false
	for i in 5:
		if not holds[i]:
			faces[i].v = randi_range(1,6)
	rolls -= 1
	note = "Score now or take the old face back." if prior>0 else "Pick the dice you want to keep." if rolls>0 else "That’s the last roll. Let’s score!"
	_table()

func _hold(i:int) -> void:
	if faces.is_empty():
		return
	holds[i] = not holds[i]
	if i==anchor and prior<0:
		anchor = -1
	_table()

func _steady() -> void:
	anchor = holds.find(false)
	note = "Free up a die first." if anchor<0 else "Die %d has the lantern. Roll to compare."%(anchor+1)
	_table()

func _restore() -> void:
	if prior>0:
		faces[anchor].v = prior
		prior = -1
		anchor = -1
		note = "Back where we started. Just that one."
		_table()

func _score() -> void:
	if faces.is_empty():
		return
	var result := R.evaluate(faces,[],rolls,0)
	rounds += 1
	note = "%s • %d points"%[R.HANDS[result.t][0],result.total]
	_clear_hand()
	current = model.offer(DB.WINDOWS[int(rounds/2-1)%6] if rounds>=2 else "round",rounds,true)
	if current.is_empty():
		_table()
	else:
		current.line = note+"   /   "+current.line
		_question()

func _draw_preview() -> void:
	var examples := {}
	for row in Prefs.Catalog.ROWS:
		examples[row.id] = ["standard","gentle"]
	var result: Dictionary = model.pick(examples,seen)
	if result.mode=="summary":
		note = "All routes filtered. You can keep playing."
	else:
		note = "Design preview only   /   %s   ·   %s"%[result.title,result.mode]
		seen.append(result.id)
		model.record_visit(result)
	_table()
