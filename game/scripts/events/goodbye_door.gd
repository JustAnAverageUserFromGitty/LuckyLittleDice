extends "res://scripts/events/goodbye.gd"
## The door. Somebody knocks the way only one person ever knocked. Biscuit is so happy.
## The other side is warm and lit; it is this side that is dark. He looks back at you once, and then he goes home.
## Everything here is a proposal, the line Pip doesn't finish most of all.
const DOOR := Vector2(438, 66)            # top left of the opening
const OPEN := Vector2(56, 112)
var stage: Control

## The door, its frame, the light behind it and the light it throws. All in the table's own two-pixel grid.
class Stage extends Control:
	var ev
	func _draw():
		var k: float = ev.v.get("door", 0.)
		if k < .01: return
		var o: float = ev.v.get("open", 0.)
		var glow: float = ev.v.get("light", 0.)
		var warm := Color(1., .84, .58)
		# Light on the floor: a thin line under the door, then a wide piece of somebody's evening.
		var floor_y := DOOR.y+OPEN.y
		var w := OPEN.x*o
		if glow > .01:
			for i in 7:
				var far := (i+1)/7.
				var a := glow*(.06+.16*o)*(1.-far*.8)
				var side := 8.+90.*far*(.35+.65*o)
				var poly := PackedVector2Array([Vector2(DOOR.x+2, floor_y), Vector2(DOOR.x+2+maxf(w, 48.*(1.-o)), floor_y), Vector2(DOOR.x+w*.8+side*.2+30.*(1.-o), floor_y+14+60.*far), Vector2(DOOR.x-side*1.7, floor_y+14+60.*far)])
				draw_colored_polygon(poly, Color(warm, a*k))
		draw_rect(Rect2(DOOR-Vector2(6, 6), OPEN+Vector2(12, 6)), Color("3d2a40", k))
		draw_rect(Rect2(DOOR-Vector2(4, 4), OPEN+Vector2(8, 4)), Color("6b4637", k))
		# The room on the other side. Too bright to see into.
		for i in 14:
			var u := i/13.
			draw_rect(Rect2(DOOR+Vector2(0., OPEN.y*i/14.), Vector2(OPEN.x, OPEN.y/14.+.5)), Color(warm.lerp(Color(1., .96, .86), .75-absf(u-.45)), k))
		# The leaf swings in: it gets narrower, and its far edge shorter.
		var leaf := OPEN.x*(1.-.86*o)
		var dip := 7.*o
		var tl := DOOR+Vector2(OPEN.x-leaf, dip)
		var wood := Color("8a5a44").lerp(Color("5a382c"), o*.5)
		var lf := func(x0: float, y0: float, x1: float, y1: float, c: Color):
			var yy := func(x: float, y: float): return tl.y+(y-.5)*(OPEN.y-2.*dip*(1.-x))+(OPEN.y*.5-dip)+(0.)
			draw_colored_polygon(PackedVector2Array([Vector2(tl.x+leaf*x0, yy.call(x0, y0)), Vector2(tl.x+leaf*x1, yy.call(x1, y0)), Vector2(tl.x+leaf*x1, yy.call(x1, y1)), Vector2(tl.x+leaf*x0, yy.call(x0, y1))]), Color(c, k))
		lf.call(0., 0., 1., .985, wood)
		lf.call(.14, .06, .86, .42, wood.lightened(.10))
		lf.call(.14, .52, .86, .92, wood.lightened(.10))
		lf.call(.18, .09, .82, .39, wood.lightened(.03))
		lf.call(.18, .55, .82, .89, wood.lightened(.03))
		lf.call(.05, .47, .16, .505, Color("ffc94d"))
		# Under the closed door: light, and somebody's two feet standing in it.
		if o < .5 and glow > .01:
			draw_rect(Rect2(DOOR+Vector2(2, OPEN.y-3), Vector2(OPEN.x-4, 3)), Color(warm, k*glow*(1.-o*2.)))
			var feet: float = ev.v.get("feet", 0.)
			for s in [0., 1.]:
				draw_rect(Rect2(DOOR+Vector2(16.+s*14.+ev.v.get("shift", 0.)*(1. if s > 0. else .4), OPEN.y-3), Vector2(8, 3)), Color(.10, .05, .07, k*glow*feet))

func _build() -> void:
	stage = Stage.new()
	stage.ev = self
	stage.size = SIZE
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_seat(3)
	root.add_child(stage)
	root.move_child(stage, actor.get_index())
	v.merge({"door": 0., "open": 0., "light": 0., "feet": 0., "shift": 0., "ears": 0., "wag": 0.})

func _knock(db: float) -> void:
	for gap in [.30, .30, .62, .22]:                     # one, two, three... and the little one after, like a joke
		sound(preload("res://audio/goodbye/knock.wav"), db, randf_range(.97, 1.03))
		await wait(gap)

func _story() -> void:
	music(.0, 5.)
	glide("veil", .55, 4.)
	await as_("Pip", "Biscuit! Your turn to do the spin!", .5)
	hush()
	await wait(.7)
	glide("light", 1., 3.)
	glide("feet", 1., 1.2)
	glide("door", 1., 3.)
	await _knock(-20.)
	# He knows that knock.
	face(Vector2i(1, 0))
	company("watch")
	glide("ears", 1., .12)
	glide("smile", .1, .6)
	await wait(1.6)
	glide("veil", 1., 3.)
	await as_("Biscuit", "...woof?", .9)
	hush()
	glide("shift", 2., .5)
	await _knock(-16.)
	glide("wag", 1., .4)
	await hop(actor.position, 9., .34)
	await hop(actor.position, 12., .34)
	face(Vector2i(1, 0), 1)
	await as_("Biscuit", "Woof! Woof woof!", .35, 1.5)
	glide("brow", 1., 1.4)
	glide("smile", -.35, 1.4)
	company("scared", [4, 2])
	await as_("Pip", "No. Biscuit. Nobody's there.", .7)
	hush()
	for x in [330., 366., 402.]: await hop(Vector2(x, 178.), 12., .40)
	await wait(.5)
	# It opens the way a door opens when the person behind it is being careful about the dog.
	sound(preload("res://audio/goodbye/latch.wav"), -14.)
	await wait(.55)
	air = sound(load("res://audio/goodbye/room.wav"), -30.)
	sound(preload("res://audio/foley/creak2.wav"), -19., .8)
	glide("feet", 0., .2)
	glide("open", 1., 3.1)
	await wait(3.4)
	company("watch")
	face(Vector2i.ZERO, 1)
	glide("wag", .4, .8)
	await wait(1.3)
	# Nobody. Only a room with the lights on. He looks back, at you, once.
	face(Vector2i(0, 1))
	glide("wag", .0, .6)
	await wait(2.3)
	await as_("Pip", "Stay. Good boy. Stay.", 1.4, .8)
	hush()
	face(Vector2i(1, 0), 1)
	glide("wag", 1.2, .4)
	reach(4, 3)                                            # Nib puts the pencil where he could still take it
	await wait(1.1)
	glide("size", .80, 1.4)
	await hop(Vector2(438., 170.), 9., .46)
	glide("a", 0., 1.1)
	glide("size", .60, 1.2)
	await hop(Vector2(462., 160.), 7., .46)
	await wait(1.6)
	sound(preload("res://audio/foley/creak4.wav"), -20., .9)
	glide("open", 0., 2.2)
	await wait(2.1)
	sound(preload("res://audio/goodbye/latch.wav"), -15., .92)
	company("down")
	await wait(1.2)
	sound(preload("res://audio/goodbye/switch.wav"), -19.)
	glide("light", 0., 1.6)                                # and they turned the light off behind them, as you do
	await wait(2.2)
	glide("door", 0., 3.)
	company("calm", [0, 1, 2])
	company("away", [4])
	cast_look()
	await as_("Pip", "He thought it was", 1.5, .7)
	glide("brow", .2, .5)
	glide("smile", .5, .9)
	await as_("Pip", "He gets confused. He's just a dog.", 2., .9)
	hush()
	await wait(.4)
	reach(4, 3)                                            # and looks at the seat next door, and waits a bit longer than anybody should
	await wait(3.6)
	await _end("Okay! Four for a bit. That's fine. Four is plenty!")

var air: AudioStreamPlayer
func cast_look() -> void:
	if cast.has(4): cast[4].mood = "calm"

func _act(_dt: float) -> void:
	stage.queue_redraw()
	if is_instance_valid(air): air.volume_db = linear_to_db(maxf(.0001, .085*v.open*m.sfx.sfx_vol))      # the room is only as loud as the door is open
	for j in cast: cast[j].lit = .75*v.open*smoothstep(230., 60., absf(cast[j].at.x-DOOR.x))
	head.rotation = .10*v.wag*sin(t*17.)-.12*v.ears*(1.-v.wag)
	die.rotation += .05*v.wag*sin(t*17.+1.2)
	# The light falls on him as he comes closer to it.
	var lit: float = smoothstep(150., 20., actor.position.distance_to(DOOR+Vector2(20, 100)))*v.open
	actor.self_modulate = Color.WHITE
	for p in [die, head]: p.modulate = Color(.86, .82, .92).lerp(Color(1.12, 1.02, .86), lit) if v.veil > .5 else Color.WHITE
