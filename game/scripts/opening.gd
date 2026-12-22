extends Control
## Before a new game: Pip asks five questions. Then the player can start, or answer 24 more for a
## stronger, more personal experience. The answers decide which fears this save file meets.
## Nothing leaves the computer. Questions live in phobias/questions.gd.

const DB := preload("res://phobias/questions.gd")
const LIMIT_LABELS := ["I can take it","Gentler","Leave it out"]
const DAY := Color("fff4e0")
const NIGHT := Color("17121f")

var m
var list := []
var at := 0
var deeper := false
var after: Callable
var back := ColorRect.new()
var face := TextureRect.new()
var words := Label.new()
var small := Label.new()
var count := Label.new()
var row := HBoxContainer.new()
var foot := HBoxContainer.new()
var shown := 0.0
var locked := false

func _ready() -> void:
	size = Vector2(640,360)
	z_index = 30
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()
	back.size = size
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.position = Vector2(256,26)
	face.size = Vector2(128,128)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(face)
	for part in [[words,Vector2(70,166),Vector2(500,56),16],[small,Vector2(70,276),Vector2(500,34),14],[count,Vector2(540,12),Vector2(86,18),14]]:
		var l: Label = part[0]
		l.position = part[1]
		l.custom_minimum_size = part[2]
		l.size = part[2]
		l.add_theme_font_size_override("font_size",part[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(l)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for part in [[row,228.0],[foot,322.0]]:
		part[0].position = Vector2(20,part[1])
		part[0].size = Vector2(600,34)
		part[0].alignment = BoxContainer.ALIGNMENT_CENTER
		part[0].add_theme_constant_override("separation",10)
		add_child(part[0])

## A new save file, or one where the player closed the game halfway through.
func due() -> bool:
	var p: Dictionary = m.fears.prefs()
	return not p.finished and (p.started or int(m.hz.answers.get("played",0))<=1) and not m.meta.tour

func begin(then := Callable(), straight_to_deeper := false) -> void:
	after = then
	deeper = straight_to_deeper
	m.fears.prefs()["started"] = true
	var given: Dictionary = m.fears.prefs().answers
	if not deeper:
		for id in given.keys():  # a skipped question can be asked again another day
			if str(given[id]) == "skip":
				given.erase(id)
	list = _left(DB.later() if deeper else DB.intro())
	at = 0
	show()
	if list.is_empty():
		if deeper:
			_close()
		else:
			_offer()
	else:
		_ask()

func _left(all: Array) -> Array:
	return all.filter(func(q): return not m.fears.prefs().answers.has(q.id))

func _ask() -> void:
	var q: Dictionary = list[at]
	var labels: Array = LIMIT_LABELS if q.kind=="limit" else q.labels
	var line: String = q.line
	if not deeper and at==0 and list.size()==5:
		line = "Before we play, five little questions!\n"+line
	var total := DB.later().size() if deeper else DB.intro().size()
	count.text = "%d / %d" % [total-list.size()+at+1,total]
	_page(line,"Optional. Your answers help choose scenes for this save. They stay on this computer.",labels,reply)
	_button(foot,"Skip this one",reply.bind(-1))
	_button(foot,"That’s enough" if deeper else "Skip all",_enough)

func reply(i: int) -> void:
	if locked or not visible:
		return
	var q: Dictionary = list[at]
	m.fears.taste().answer(q,i)
	m.sfx.play("pop")
	m._save()
	at += 1
	if q.has("reply") and i>=0:
		# Pip says something back, then carries on.
		locked = true
		_clear()
		words.text = q.reply
		shown = 0
		await get_tree().create_timer(1.9).timeout
		locked = false
		if not visible:
			return
	if at<list.size():
		_ask()
	elif deeper:
		_goodbye()
	else:
		_offer()

func _enough() -> void:
	if locked:
		return
	if deeper:
		_goodbye()
	else:
		_close()

func _offer() -> void:
	count.text = ""
	var more := _left(DB.later()).size()
	if more == 0:
		_goodbye()
		return
	_page("That’s all I need! ...Or I could ask you more.\nThe more I know, the better I can scare you.",
		"Answer 20 or more for the stronger version. You can still leave anything out.",
		["Start the game","Ask me %d more" % more],func(i):
			m.sfx.play("pop")
			if i==0:
				_close()
			else:
				begin(after,true))

func _goodbye() -> void:
	count.text = ""
	var strong: bool = m.fears.deep()
	_page("Okay. I know you now." if strong else "Okay! That’s plenty. Let’s play!","",["Start the game"],func(_i): _close())

func _close() -> void:
	m.fears.prefs()["finished"] = true
	m._save()
	hide()
	if after.is_valid():
		after.call()

func _page(line: String, note: String, options: Array, cb: Callable) -> void:
	_clear()
	# The longer it goes on, the darker it gets and the less Pip smiles.
	var gone := clampf(m.fears.deep_answers()/20.0,0,1) if deeper else 0.0
	back.color = DAY.lerp(NIGHT,gone)
	var ink: Color = Color("4a2c40") if gone<.5 else Color("eee3ea")
	for l in [words,small,count]:
		l.add_theme_color_override("font_color",ink)
	face.texture = m.pip_tex["happy" if gone<.35 else "normal"]
	words.text = line
	small.text = note
	shown = 0
	for i in options.size():
		_button(row,options[i],cb.bind(i))

func _button(into: HBoxContainer, text: String, cb: Callable) -> void:
	var b: Button = m._mk_btn(text,cb)
	b.custom_minimum_size = Vector2(96 if into==foot else 150,26 if into==foot else 34)
	b.add_theme_font_size_override("font_size",14 if into==foot else 16)
	into.add_child(b)

func _clear() -> void:
	for box in [row,foot]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
	small.text = ""

func _process(dt: float) -> void:
	if not visible:
		return
	shown += dt*48
	words.visible_characters = -1 if shown>=words.text.length() else int(shown)
	face.position.y = 26+(0.0 if deeper and m.fears.deep_answers()>=12 else roundf(sin(m.t_time*2.2)*2))
