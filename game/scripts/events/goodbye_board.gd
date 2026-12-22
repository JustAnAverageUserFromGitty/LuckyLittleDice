extends "res://scripts/events/goodbye.gd"
## The box. Nib always worried about being the wrong size for things. The board opens, politely, and underneath there is a tray,
## the kind that games come in, and one space in it is exactly the right size. Then it closes, and there was never a line there.
const W := 88.
const STEP := Vector2(-64., 50.)          # where Nib steps to: open felt, in front of the row
var under: Control
var lip: Control
var clip: Control
var pencils: Control
var pen := {"x": 0., "y": 0., "turn": 0., "a": 0.}

## Back of the hole, the tray inside it, and the two halves of the board hanging down into it.
class Under extends Control:
	var ev
	func _draw():
		var o: float = ev.v.get("gap", 0.)
		var seam: float = ev.v.get("seam", 0.)
		var c := Vector2(ev.v.get("hole_x", ev.seat.x), ev.v.get("hole_y", ev.seat.y))
		var y0 := c.y+7.
		var y1 := c.y+31.
		if seam > .01 and o < .02:
			for k in 11: draw_rect(Rect2(c.x-W*.5*seam+k*W*seam/11., y0+11.+(k%3-1)*.5, W*seam/11.+.5, 2.), Color(.05, .03, .06, .9))
			return
		if o < .02: return
		var w := W*o
		var r := Rect2(c.x-w*.5, y0, w, y1-y0)
		draw_rect(r, Color("120b14"))
		# The tray: two shelves down, lined, with places cut in it. Four are the wrong shape. They are taken, or they are waiting.
		var deep: float = ev.v.get("deep", 0.)
		for i in 7:
			var u := i/6.
			draw_rect(Rect2(r.position.x, y0+u*10., w, 2.), Color("6b4637").darkened(.15+.7*u))
		var inner := Rect2(c.x-minf(w*.5, 34.), y0+8., minf(w, 68.), 15.)
		if o > .5:
			var a := smoothstep(.5, .9, o)*(1.-.8*deep)
			draw_rect(inner, Color(Color("3f6b60").darkened(.35), a))
			draw_rect(Rect2(c.x-13, y0+11., 26, 12.), Color(Color("1a1220"), a))
			draw_rect(Rect2(c.x-13, y0+11., 26, 1.), Color(Color("cfc6f2"), a*.55))          # lined in lilac. Somebody thought of that
			draw_rect(Rect2(c.x-13, y0+11., 1., 12.), Color(Color("cfc6f2"), a*.35))
			draw_rect(Rect2(c.x+12, y0+11., 1., 12.), Color(Color("cfc6f2"), a*.35))
		# The two halves. They fold down from the outer edges, so they get shorter and darker as they go.
		for s in [-1., 1.]:
			var hinge: float = c.x+s*W*.5
			var edge: float = c.x+s*w*.5
			var sink := 13.*sin(o*PI*.5)
			var g := Color(.165, .22, .205).lightened(.07*o)
			draw_colored_polygon(PackedVector2Array([Vector2(hinge, y0), Vector2(edge, y0+sink*.55), Vector2(edge, y1+sink*.15), Vector2(hinge, y1)]), g)
			draw_line(Vector2(edge, y0+sink*.55), Vector2(edge, y1+sink*.15), Color("c9986f").darkened(.35), 2.)

## The front edge of the board, in front of whoever is standing in the hole.
class Lip extends Control:
	var ev
	func _draw():
		var o: float = ev.v.get("gap", 0.)
		if o < .02: return
		var c := Vector2(ev.v.get("hole_x", ev.seat.x), ev.v.get("hole_y", ev.seat.y))
		draw_rect(Rect2(c.x-W*.5*o-1., c.y+30., W*o+2., 4.), Color("c9986f").darkened(.42))
		draw_rect(Rect2(c.x-W*.5*o-1., c.y+30., W*o+2., 1.), Color("c9986f").darkened(.18))

func _build() -> void:
	_seat(4)
	v.merge({"gap": 0., "seam": 0., "deep": 0., "hole_x": seat.x, "hole_y": seat.y, "sink": 0., "draft": 0., "tilt": 0., "tremble": 0.})
	under = Under.new()
	under.ev = self
	under.size = SIZE
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(under)
	root.move_child(under, actor.get_index())
	clip = Control.new()                                   # nothing below the front edge can be seen
	clip.size = SIZE
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(clip)
	actor.reparent(clip)
	lip = Lip.new()
	lip.ev = self
	lip.size = SIZE
	lip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(lip)
	pencils = Control.new()
	pencils.size = SIZE
	pencils.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(pencils)
	pencils.draw.connect(func():
		if pen.a > .01: Acts.draw_pencil(pencils, Vector2(pen.x, pen.y), pen.turn, pen.a))

## The pencil goes from where it is to there, turning as it rolls.
func _roll(to: Vector2, took: float, spin: float) -> void:
	var from := Vector2(pen.x, pen.y)
	var turn: float = pen.turn
	var t0 := t
	while t < t0+took:
		var u := (t-t0)/took
		var k := u*u*(1.6-.6*u)                               # slow, and then not
		var at := from.lerp(to, k)
		pen.x = at.x
		pen.y = at.y
		pen.turn = turn+spin*k
		await ticked

func _story() -> void:
	music(.35, 5.)
	glide("veil", .7, 4.)
	pen.x = seat.x-44.
	pen.y = seat.y+30.
	glide("pen", 1., 1.)
	await as_("Nib", "I saved everybody a space.", .8, .85)
	hush()
	await wait(.8)
	# A line in the felt that wasn't there.
	glide("seam", 1., 2.6)
	sound(preload("res://audio/goodbye/felt.wav"), -15., .7)
	air = sound(load("res://audio/goodbye/draft.wav"), -60.)
	glide("draft", .4, 3.)
	music(0., 3.)
	await wait(1.7)
	face(Vector2i(0, 1))
	glide("tilt", 1., .5)
	company("watch", [3, 2], .4)
	await wait(1.5)
	await as_("Nib", "...There's a draft.", .8, .8)
	hush()
	glide("veil", 1., 2.)
	# The pencil has noticed as well.
	sound(preload("res://audio/goodbye/roll.wav"), -13., .95)
	await _roll(Vector2(seat.x-3., seat.y+20.), 1.7, .5)
	pen.a = 0.
	_moves.erase("pen")
	v["pen"] = 0.
	face(Vector2i(0, 1), 0, true)
	company("scared", [3])
	glide("smile", .2, 1.)
	await wait(2.7)                                        # everybody is listening for it
	await as_("Nib", "It didn't land.", 1.2, .8)
	hush()
	# A step to the side. The line comes along.
	face(Vector2i(-1, 0), 0, true)
	company("watch")
	await wait(.5)
	await hop(seat+STEP*.5, 10., .44)
	await hop(seat+STEP, 10., .44)
	await wait(.9)
	glide("hole_x", seat.x+STEP.x, 1.7)
	glide("hole_y", seat.y+STEP.y, 1.7)
	sound(preload("res://audio/goodbye/felt.wav"), -15., .62)
	await wait(2.1)
	face(Vector2i(0, 1), 0, true)
	glide("tremble", 1., .6)
	glide("brow", .6, 1.)
	await wait(1.1)
	await as_("Bo", "Nib. Look at me, Nib. Once upon a time...", .7, .95)
	hush()
	face(Vector2i(-1, 0))
	glide("tremble", .15, .8)
	reach(0, 4)
	await wait(1.4)
	# It opens the way a good box opens.
	sound(preload("res://audio/goodbye/open.wav"), -11.)
	glide("gap", 1., 3.2)
	glide("draft", 1., 3.)
	company("scared")
	actor.position = seat+STEP
	await wait(3.)
	face(Vector2i(0, 1))
	glide("tremble", 0., 1.2)
	glide("tilt", -.6, 1.)
	await wait(1.8)
	await as_("Nib", "Oh. It's my size.", 1.5, .75)
	hush()
	await as_("Pip", "That's only where the pieces go.", 1.2, .85)
	hush()
	glide("tilt", 0., .8)
	await wait(.6)
	# Down on the knees first, then as far as the eyes. Then a look back, because Nib always did.
	glide("sink", 20., 1.7)
	sound(preload("res://audio/goodbye/felt.wav"), -17., .85)
	await wait(2.)
	face(Vector2i(-1, 0))
	company("watch")
	await wait(1.4)
	face(Vector2i.ZERO)
	glide("sink", 15., .5)                                 # up a little: the way Nib used to peek
	await wait(1.7)
	await as_("Nib", "You can have my turn.", 1.5, .8)
	hush()
	glide("sink", 76., 2.6)
	glide("deep", 1., 3.)
	await wait(2.5)
	v.a = 0.
	company("scared", [3])
	sound(preload("res://audio/goodbye/close.wav"), -11.)
	glide("gap", 0., 1.9)
	glide("draft", 0., 2.2)
	await wait(1.95)
	for j in cast: jump(j, 26.)                              # the whole table feels it shut
	glide("seam", 0., 1.6)
	await wait(2.4)
	# Something was left over.
	company("down", [], .3)
	pen.x = seat.x+STEP.x+4.
	pen.y = seat.y+STEP.y+18.
	pen.turn = .1
	glide("pen", 1., .9)
	await wait(1.4)
	reach(3, 4)
	await wait(2.8)
	await as_("Bo", "Once upon a...", 1.8, .75)
	hush()
	company("down", [0])
	await wait(.4)
	glide("brow", 0., 1.)
	glide("smile", .7, 1.4)
	await as_("Pip", "There! All tidy.", .9, .9)
	glide("smile", .3, 2.)
	await as_("Pip", "Everybody goes back in the box in the end.", 2.1, .8)
	hush()
	glide("pen", 0., 1.4)
	await wait(.8)
	await _end("Okay! Lots of room now. Roll!")

var air: AudioStreamPlayer
func _act(_dt: float) -> void:
	under.queue_redraw()
	lip.queue_redraw()
	pencils.queue_redraw()
	pen.a = v.get("pen", 0.)
	clip.size = Vector2(640., v.hole_y+31. if v.gap > .02 else 360.)
	clip.clip_contents = v.gap > .02
	if is_instance_valid(air): air.volume_db = linear_to_db(maxf(.0001, .075*v.draft*m.sfx.sfx_vol))
	head.rotation = .17*v.tilt+.02*sin(t*1.7)
	var shake: float = 0. if soft else .7*v.tremble*sin(t*43.)
	if v.sink > .5: actor.position.y = v.hole_y+v.sink
	die.position.x = -24.+shake
	head.position.x += shake*1.4
	# Holding on to the edge squeezes everybody a little.
	head.scale = Vector2(1.+.05*v.tremble, 1.-.07*v.tremble)
	for p in [die, head]: p.modulate = Color.WHITE.lerp(Color(.42, .36, .5), smoothstep(10., 60., v.sink)) if v.sink > .5 else Color.WHITE
