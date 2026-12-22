extends "res://scripts/events/goodbye.gd"
## The corruption. Mags has found the mistake in the numbers, and the mistake is her.
## It isn't violent. It is tidy: the table repairs itself, and when it's done there were always four, and Pip means it.
## Never more than three changes a second, and only as big as Mags. Gentle: one a second.
const N := 8                      # tiles across
const LETTERS := "Mags"
var tiles: Control
var tag: Label
var note: Label
var slot := []                    # for every tile: [which tile it shows, offset, tint]
var next := 0.
var rng := RandomNumberGenerator.new()

class Tiles extends Control:
	var ev
	func _draw():
		if ev.slot.is_empty(): return
		for which in 2:
			var tx: Texture2D = ev.die.texture if which == 0 else ev.head.texture
			var size_ := Vector2(48, 48) if which == 0 else Vector2(40, 40)
			var at: Vector2 = Vector2(-24, -24) if which == 0 else ev.head.position
			var s := size_/N
			var src: Vector2 = tx.get_size()/N
			for i in N*N:
				var q: Array = ev.slot[which*N*N+i]
				if q[3] <= 0.: continue
				var cell := Vector2(i%N, i/N)
				var from := Vector2(q[0]%N, q[0]/N)
				draw_texture_rect_region(tx, Rect2((at+cell*s+q[1]).round(), s+Vector2(.6, .6)), Rect2(from*src, src), Color(q[2], q[3]))

func _build() -> void:
	_seat(2)
	rng.seed = 41
	v.merge({"break": 0., "gone": 0., "name": 0., "close": 0., "fan": 0.})
	for i in N*N*2: slot.append([i%(N*N), Vector2.ZERO, Color.WHITE, 1.])
	tiles = Tiles.new()
	tiles.ev = self
	tiles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actor.add_child(tiles)
	tag = _text(Vector2(-30, 30), Color("f4f1ea"))
	tag.size = Vector2(60, 20)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.text = LETTERS
	var back := ColorRect.new()                            # so her name can be read over the others'
	back.color = Color("1c1620")
	back.position = Vector2(-24, 32)
	back.size = Vector2(48, 16)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actor.add_child(back)
	actor.add_child(tag)
	note = _text(Vector2(104, 36), Color("9fe0c4"))             # in the empty box where Pip talks
	root.add_child(note)

func _text(at: Vector2, c: Color) -> Label:
	var l := Label.new()
	l.position = at
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

## Change a few tiles for good. how much: 0..1 of them.
func _spoil(amount: float) -> void:
	for i in int(N*N*2*amount):
		var k := rng.randi()%slot.size()
		var q: Array = slot[k]
		match rng.randi()%4:
			0: q[0] = rng.randi()%(N*N)
			1: q[1] = Vector2(rng.randi_range(-3, 3)*5., 0.)*v["break"]
			2: q[2] = [Color("9fe0c4"), Color("f4f1ea"), Color("6a5a8a"), Color.WHITE][rng.randi()%4]
			3: q[3] = 0. if rng.randf() < v["break"]*.5 else 1.

func _story() -> void:
	music(.5, 3.)
	glide("veil", 1., 3.)
	await as_("Mags", "I checked it again. Five friends. Five dice.", .7)
	hush()
	for x in [250., 300., 348.]: await hop(Vector2(x, 150.), 11., .38)
	await as_("Mags", "So why does it only add up when I leave somebody out?", 1.1)
	hush()
	glide("smile", .1, 1.)
	glide("break", .25, 2.)
	glide("fan", 1., 2.)
	fan = sound(load("res://audio/goodbye/fan.wav"), -26.)
	sound(preload("res://audio/goodbye/seek.wav"), -20.)
	company("watch")
	await wait(2.2)
	face(Vector2i(0, 1))
	_named([0, 1, 3, 4], .52)
	await as_("Mags", "Bo. Tilly. Biscuit. Nib.", .8, .8)
	await as_("Mags", "That's four. Hold on. Bo, Tilly, Biscuit, N1b.", .9, .9)
	hush()
	glide("break", .6, 3.)
	glide("name", .55, 3.)
	face(Vector2i.ZERO, 0, true)
	company("scared", [1, 3])
	sound(preload("res://audio/goodbye/seek.wav"), -21., .9)
	await wait(2.2)
	glide("brow", .8, 1.2)
	await as_("Mags", "Oh. It's not a rounding 3rror.", 1.3, .75)
	hush()
	await wait(.8)
	# It's noticed. Very politely.
	note.text = "Found 1 problem."
	sound(preload("res://audio/goodbye/relay.wav"), -15.)
	company("scared")
	await wait(2.)
	glide("name", 1., 3.)
	glide("break", 1., 4.)
	await as_("Mags", "Can you write down that I w4s", 1.4, .7)
	hush()
	reach(0, 2)                                            # Bo has always bowed to her sums
	for k in 5:
		note.text = "Repairing the table  "+"#".repeat(k+1)+".".repeat(4-k)
		sound(preload("res://audio/goodbye/relay.wav"), -19., 1.-.05*k)
		if k%2 == 0: sound(preload("res://audio/goodbye/seek.wav"), -24., 1.06-.05*k)
		glide("gone", (k+1)/5., 1.1)
		await wait(1.25)
	note.text = "Done. 4 of 4 friends found."
	v.a = 0.
	if is_instance_valid(fan): create_tween().tween_property(fan, "pitch_scale", .3, 2.4)
	glide("fan", 0., 2.4)
	await wait(1.4)
	for j in cast:                                         # all four of them, in the same frame
		cast[j].mood = "glad"
		cast[j].next = []
	await wait(1.6)
	glide("brow", 0., .8)
	glide("smile", .75, 1.2)
	await as_("Pip", "Okay! Bo, Tilly, Biscuit, Nib. Everybody's here!", 1.2)
	hush()
	company("calm")
	await wait(.5)
	reach(0, 2)
	await wait(2.)
	await as_("Bo", "That story had five endings.", 1.4, .75)
	await as_("Bo", "...Four. Four endings.", 1.3, .7)
	hush()
	company("down", [0])
	glide("smile", .2, 2.)
	pip.feel("curious", 2.)
	await as_("Pip", "Why are there five dice?", 2.4, .75)
	hush()
	note.text = ""
	pip._feel = {}
	await _end("Four friends and a spare! Lucky us!")

var fan: AudioStreamPlayer
func _named(who_: Array, gap: float) -> void:
	for j in who_:
		jump(j, 48.)
		await wait(gap)

func _act(_dt: float) -> void:
	if is_instance_valid(fan): fan.volume_db = linear_to_db(maxf(.0001, .055*v.fan*m.sfx.sfx_vol))
	die.visible = false
	head.visible = false
	tiles.queue_redraw()
	if t > next:
		next = t+(1. if soft else .34)
		if v["break"] > .02: _spoil(.05+.16*v["break"])
		var s := ""
		for i in LETTERS.length(): s += LETTERS[i] if rng.randf() > v["name"] else str(rng.randi()%10)
		tag.text = s
		if v.gone > .02:
			for q in slot:
				if rng.randf() < v.gone*.5: q[3] = 0.
			tag.text = s.substr(0, int(ceilf(4.*(1.-v.gone))))
