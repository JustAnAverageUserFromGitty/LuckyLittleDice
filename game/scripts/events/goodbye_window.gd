extends "res://scripts/events/goodbye.gd"
## The window. Bo finally types out the ending of his story, in a little window on the table. It stops answering.
## You can wait, or let him rest. Both are kind, and neither brings him back. There is no wrong button.
## The window is drawn by the game, in the game's own style. It is not Windows, opens nothing and closes nothing.
const AT := Rect2(196, 46, 316, 170)
const TITLE := "bo_story.txt"
const STORY := "Then the sixes showed up, and everyone went home with them. Everyone but one little four.\n\n\"Aren't you coming?\" they said. And he said, \"Somebody ought to stay and"
const MORE := " keep the light on, in case you"
var win: Control
var words: Label
var bar: Label
var ask: Control
var choice := ""
var typed := 0.
var text := ""
var rate := 13.
var waits := 0

func _build() -> void:
	_seat(0)
	v.merge({"win": 0., "pale": 0., "shrink": 0.})
	win = Control.new()
	win.position = AT.position
	win.size = AT.size
	win.pivot_offset = Vector2.ZERO
	win.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(win)
	_box(win, Rect2(Vector2(3, 4), AT.size), Color(0, 0, 0, .28))
	_box(win, Rect2(Vector2.ZERO, AT.size), Color("3d2a40"))
	_box(win, Rect2(2, 2, AT.size.x-4, 20), Color("e0568b"))
	_box(win, Rect2(2, 24, AT.size.x-4, AT.size.y-26), Color("fff9f2"))
	_box(win, Rect2(AT.size.x-18, 6, 12, 12), Color("fff9f2"))
	bar = _label(win, Rect2(8, 0, 280, 22), Color("fff9f2"))
	bar.text = TITLE
	words = _label(win, Rect2(12, 30, AT.size.x-24, AT.size.y-36), Color("3d2a40"))
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	ask = Control.new()
	ask.position = AT.position+Vector2(40, 62)
	ask.visible = false
	root.add_child(ask)
	_box(ask, Rect2(3, 4, 236, 82), Color(0, 0, 0, .28))
	_box(ask, Rect2(0, 0, 236, 82), Color("3d2a40"))
	_box(ask, Rect2(2, 2, 232, 78), Color("f6ead8"))
	_label(ask, Rect2(12, 8, 214, 22), Color("3d2a40")).text = "Bo is not responding."
	var x := 12.
	for b in [["Wait", "wait"], ["Let him rest", "rest"]]:
		var btn: Button = m._mk_btn(b[0], func(): choice = b[1])
		btn.position = Vector2(x, 42)
		btn.custom_minimum_size = Vector2(82 if b[1] == "wait" else 122, 28)
		ask.add_child(btn)
		x += 90.

func _box(to: Control, r: Rect2, c: Color) -> void:
	var b := ColorRect.new()
	b.position = r.position
	b.size = r.size
	b.color = c
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	to.add_child(b)

func _label(to: Control, r: Rect2, c: Color) -> Label:
	var l := Label.new()
	l.position = r.position
	l.size = r.size
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	to.add_child(l)
	return l

func _key(code: int) -> void:
	if ask.visible and code == KEY_1: choice = "wait"
	if ask.visible and code == KEY_2: choice = "rest"

## He types slowly, with two fingers, and stops to find the letters.
func _type(more: String) -> void:
	text += more
	while typed < text.length():
		await ticked

func _story() -> void:
	music(.4, 4.)
	glide("veil", 1., 3.)
	await as_("Bo", "I wrote it down this time, so I can't lose my place.", .5)
	hush()
	await hop(Vector2(116., 178.), 10., .5)
	await hop(Vector2(150., 178.), 8., .5)
	glide("win", 1., .5)
	sound(preload("res://audio/goodbye/switch.wav"), -16.)
	fan = sound(load("res://audio/goodbye/fan.wav"), -60.)
	glide("fan", 1., 1.6)
	company("glad", [1, 3])
	company("watch", [2, 4])
	jump(1)
	await wait(1.1)
	await as_("Pip", "It's the ending! Shh, shh. It's the ending.", .5)
	hush()
	company("watch", [], .4)
	await _type(STORY)
	# He was in the middle of a word he has known all his life.
	await wait(2.4)
	glide("smile", .25, 1.5)
	bar.text = TITLE+"   (not responding)"
	glide("pale", .5, 2.5)
	music(0., 3.)
	glide("fan", .55, 3.)
	head.texture = m.A.face_icon(m.FRIENDS[0]["c"].lerp(Color("b8b0b6"), .35), false, 0, false, false, Vector2i(0, 1))
	await wait(2.6)
	await as_("Pip", "He does that. Give him a second.", 1.)
	hush()
	reach(3, 0)                                            # he knows this bit. Two thumps, and then it is Bo's turn
	await wait(3.)
	company("watch", [3])
	if await _ask() == "wait":
		waits = 1
		glide("pale", .15, 1.2)
		bar.text = TITLE
		rate = 6.
		await wait(1.4)
		await _type(MORE)
		await wait(2.2)
		bar.text = TITLE+"   (not responding)"
		glide("pale", .7, 2.5)
		await wait(2.4)
		glide("brow", .6, 1.4)
		await as_("Pip", "...He's just thinking.", 1.2, .8)
		hush()
		if await _ask() == "wait":
			waits = 2
			await wait(4.2)                                 # nothing comes. It was good of you to wait
			await as_("Pip", "It's okay. You can stop waiting. He wouldn't mind.", 1.5, .8)
			hush()
	else:
		await wait(.8)
	result.waits = waits
	# It is put away small, back into his own seat, like folding somebody's glasses.
	company("down", [], .35)
	glide("fan", 0., 2.6)                                  # the little machine runs down
	sound(preload("res://audio/goodbye/felt.wav"), -20., .8)
	glide("shrink", 1., 2.2)
	glide("a", .0, 2.6)
	await wait(2.5)
	sound(preload("res://audio/goodbye/switch.wav"), -19., .9)
	await wait(1.2)
	glide("brow", .15, 1.)
	glide("smile", .4, 1.5)
	await as_("Pip", "I know how it ends, you know. He told me once.", 1.6, .85)
	glide("smile", .05, 1.6)
	await as_("Pip", "It's about staying.", 2.4, .7)
	hush()
	company("calm")
	reach(3, 0)
	await wait(3.1)
	await _end("Okay! Story time's over. Roll!")

func _ask() -> String:
	choice = ""
	ask.visible = true
	sound(preload("res://audio/goodbye/relay.wav"), -18., 1.1)
	var until := t+20.                                     # nobody has to decide
	while choice == "" and t < until: await ticked
	ask.visible = false
	var said_ := choice if choice != "" else "wait"
	await wait(.5)
	return said_

var fan: AudioStreamPlayer
func _act(dt: float) -> void:
	if is_instance_valid(fan):
		fan.volume_db = linear_to_db(maxf(.0001, .06*v.get("fan", 0.)*m.sfx.sfx_vol))
		fan.pitch_scale = .45+.55*v.get("fan", 0.)
	var before := int(typed)
	if typed < text.length():
		var c := text[mini(int(typed), text.length()-1)]
		typed = minf(text.length(), typed+dt*rate*(.35 if c in ",.\"?\n" else 1.)*(.6+.6*absf(sin(typed*1.7))))
		if int(typed) != before and c != " ":
			sound([preload("res://audio/goodbye/key0.wav"), preload("res://audio/goodbye/key1.wav"), preload("res://audio/goodbye/key2.wav")].pick_random(), -23.-randf()*3., randf_range(.94, 1.05))
			head.position.y += 1.                                  # he nods along with every letter
	var cursor := "_" if int(t*1.6)%2 == 0 and v.pale < .3 else ""
	words.text = text.substr(0, int(typed))+cursor
	# Away it goes, towards the place where his name is.
	var k: float = v.shrink
	win.position = AT.position.lerp(seat+Vector2(-10, 50), k)
	win.scale = Vector2.ONE*maxf(.02, v.win*(1.-k)+.03*k)
	win.modulate = Color(1., 1., 1., v.win*(1.-smoothstep(.8, 1., k))).lerp(Color(1.12, 1.12, 1.16, v.win*(1.-smoothstep(.8, 1., k))), v.pale)
	words.modulate.a = 1.-.45*v.pale
	head.rotation = .05*sin(t*1.1)*(1.-v.pale)-.16*v.pale
