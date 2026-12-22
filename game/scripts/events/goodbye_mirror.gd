extends "res://scripts/events/goodbye.gd"
## The reflection. Tilly practises for the last page of her scrapbook. The one in the glass is a little better at it.
## In the end only one of them is needed. Pip is kind about it and covers the mirror.
const GLASS := Rect2(414, 58, 92, 118)
var glass: Control
var other: Control                # the one in the mirror
var other_die: TextureRect
var other_head: TextureRect
var front: Control
var trail := []                   # where the real one has been: [time, offset, turn]
var pose := Vector2.ZERO
var pose_turn := 0.
var free := false                 # the one in the glass has its own face now

class Front extends Control:
	var ev
	func _draw():
		var a: float = ev.v.get("mirror", 0.)
		if a < .01: return
		var g := GLASS
		for w in [[8, Color("3d2a40")], [6, Color("c98a3c")], [3, Color("f2c14e")]]:
			draw_rect(g.grow(w[0]), Color(w[1], a), false, 3 if w[0] > 3 else 3)
		draw_rect(Rect2(g.position+Vector2(g.size.x*.5-8, -16), Vector2(16, 8)), Color(Color("f2c14e"), a))
		draw_rect(Rect2(g.position+Vector2(10, g.size.y+8), Vector2(6, 14)), Color(Color("3d2a40"), a))
		draw_rect(Rect2(g.position+Vector2(g.size.x-16, g.size.y+8), Vector2(6, 14)), Color(Color("3d2a40"), a))
		for k in 3: draw_line(g.position+Vector2(12+k*9, 40-k*4), g.position+Vector2(40+k*9, 8), Color(1, 1, 1, .16*a), 3)
		# Breath, on the inside.
		var fog: float = ev.v.get("fog", 0.)*a
		if fog > .01:
			for k in 9: draw_circle(g.position+Vector2(70, 26)+Vector2(sin(k*2.4)*7., cos(k*1.9)*5.), 8.+k, Color(.93, .95, 1., .050*fog))
			var h := g.position+Vector2(70, 26)
			for p in [[-3, -2], [-2, -3], [-1, -2], [0, -1], [1, -2], [2, -3], [3, -2], [3, -1], [2, 0], [1, 1], [0, 2], [-1, 1], [-2, 0], [-3, -1]]:
				draw_rect(Rect2(h+Vector2(p[0], p[1])*2.4-Vector2(1, 1), Vector2(2.4, 2.4)), Color(.16, .12, .22, .75*smoothstep(.5, 1., fog)))
		# The cloth comes down over it, heavier at the bottom.
		var c: float = ev.v.get("cloth", 0.)
		if c > .01:
			var bottom := g.position.y-14+(g.size.y+30)*c
			for k in 17:
				var x := g.position.x-12+k*7.
				var sway := sin(ev.t*2.+k*.8)*2.*(1.-c)+sin(k*1.7)*3.
				draw_rect(Rect2(x, g.position.y-14, 7.5, maxf(0., bottom+sway-g.position.y+14)), Color(Color("b9a6c9").darkened(.10+.12*(.5+.5*sin(k*2.1))), a))

func _build() -> void:
	_seat(1)
	v.merge({"mirror": 0., "lag": 0., "fog": 0., "cloth": 0., "crown": 0., "out": 0., "there": 1., "own": 0., "wave": 0.})
	glass = Control.new()
	glass.position = GLASS.position
	glass.size = GLASS.size
	glass.clip_contents = true
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(glass)
	var back := ColorRect.new()
	back.size = GLASS.size
	back.color = Color(.36, .40, .52)
	glass.add_child(back)
	var floor_ := ColorRect.new()
	floor_.position = Vector2(0, 88)
	floor_.size = Vector2(GLASS.size.x, 30)
	floor_.color = Color(.28, .30, .42)
	glass.add_child(floor_)
	other = Control.new()
	other.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glass.add_child(other)
	other_die = _pic(die.texture, Vector2(48, 48), Vector2(-24, -24))
	other_head = _pic(head.texture, Vector2(40, 40), Vector2(-20, -46))
	other_die.flip_h = true
	other_head.flip_h = true
	other.add_child(other_die)
	other.add_child(other_head)
	var crown := Control.new()
	crown.draw.connect(func():
		if v.get("crown", 0.) < .01: return
		for p in [[0, 4, 24, 6], [0, -2, 4, 6], [10, -4, 4, 8], [20, -2, 4, 6]]: crown.draw_rect(Rect2(p[0], p[1], p[2], p[3]), Color(Color("f2c14e"), v.crown))
		for x in [5, 11, 17]: crown.draw_rect(Rect2(x, 6, 2, 2), Color(Color("e0568b"), v.crown)))
	crown.name = "crown"
	crown.position = Vector2(8, -5)
	other_head.add_child(crown)
	front = Front.new()
	front.ev = self
	front.size = SIZE
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(front)
	root.move_child(actor, root.get_child_count()-1)

func _pose(to: Vector2, turn: float, took := .45) -> void:
	var a := pose
	var b := pose_turn
	var t0 := t
	while t < t0+took:
		var u := smoothstep(0., 1., (t-t0)/took)
		pose = a.lerp(to, u)
		pose_turn = lerpf(b, turn, u)
		await ticked

func _story() -> void:
	music(.25, 5.)
	glide("veil", 1., 3.)
	await as_("Tilly", "Wait, wait. Let me check my good side.", .2)
	glide("mirror", 1., 1.6)
	hum = sound(load("res://audio/goodbye/glass.wav"), -60.)
	company("watch")
	hush()
	for x in [200., 262., 324.]: await hop(Vector2(x, 182.), 12., .38)
	face(Vector2i(1, 0))
	await wait(.8)
	# Together.
	await _pose(Vector2(6, 0), .18)
	await wait(.4)
	await _pose(Vector2(-6, 0), -.18)
	jump(2)
	company("glad", [2, 3])
	await as_("Tilly", "Both sides! Both sides are good.", .6)
	hush()
	# Nearly together.
	glide("lag", .5, 2.)
	await _pose(Vector2(6, 0), .20)
	await wait(.9)
	await _pose(Vector2(-6, -4), -.20, .3)
	await wait(1.2)
	glide("smile", .2, 1.)
	await _pose(Vector2.ZERO, 0., .4)
	await wait(1.6)
	# She has stopped. The one in the glass hasn't.
	glide("own", 1., .5)
	company("scared")
	face(Vector2i(1, 0), 0, true)
	await wait(3.2)
	await as_("Tilly", "...I didn't do that one.", 1.2, .85)
	hush()
	glide("crown", 1., 2.4)
	await wait(2.8)
	await as_("Tilly", "That's mine. I'm not at a hundred yet.", 1.1, .9)
	hush()
	free = true
	other_head.texture = tex(Vector2i.ZERO, 1)
	glide("own", 0., 1.)                                   # it turns, and it isn't looking at her. It's looking at you
	glide("wave", 1., .6)
	await wait(2.8)
	glide("wave", 0., .6)
	glide("brow", .7, 1.)
	await hop(Vector2(352., 182.), 8., .4)
	await wait(.8)
	# The light goes, slowly, and comes back, slowly.
	glide("there", 0., 1.5)
	company("watch", [0, 2])
	await wait(1.9)
	v.a = 0.
	_moves.erase("a")
	die.visible = false
	head.visible = false
	glide("there", 1., 2.2)
	await wait(3.4)
	face(Vector2i.ZERO, 1)
	glide("brow", 0., 1.)
	glide("smile", .7, 1.5)
	await as_("Pip", "There. That's the one for the last page.", 1.4, .9)
	hush()
	glide("fog", 1., 2.6)
	await wait(3.6)
	other_head.texture = tex(Vector2i.ZERO, 0, true)
	await wait(1.5)
	sound(preload("res://audio/foley/cloth2.wav"), -13., .9)
	glide("cloth", 1., 1.5)
	await wait(1.9)
	await as_("Pip", "She's got her crown. She's so happy in there.", 1.9, .9)
	hush()
	# Somebody comes back from behind it. Same bow, same smile, the same height every time.
	company("watch", [], .3)
	back = true
	die.visible = true
	head.visible = true
	face(Vector2i.ZERO, 1)
	actor.position = Vector2(400., 182.)
	glide("mirror", 0., 2.4)
	v.a = 0.
	glide("a", 1., .9)
	await wait(1.4)
	for x in range(4): await _even(actor.position.lerp(seat, 1./(4-x)))
	company("glad", [3])
	await wait(1.1)
	# Biscuit doesn't mind who it is. Bo does.
	reach(0, 1)
	await wait(2.4)
	company("scared", [0, 2])
	await as_("Bo", "Wait, wait. That's where you do the trumpet.", 1.5, .85)
	hush()
	await wait(.6)
	speaker_two = true
	await as_("Tilly", "Hi! I'm so glad you're here! Shall we roll?", 1.5)
	speaker_two = false
	company("away", [0, 2])
	hush()
	await wait(1.)
	await _end("Hi! I'm so glad you're here! Shall we roll?")

var hum: AudioStreamPlayer
var back := false                 # the one who came back
var speaker_two := false          # said by both of them, with Pip's voice

## Not how she hops. No crouch, no landing: the same arc each time.
func _even(to: Vector2) -> void:
	var from := actor.position
	var t0 := t
	while t < t0+.5:
		var u := (t-t0)/.5
		actor.position = from.lerp(to, u)+Vector2(0., -40.*u*(1.-u))
		await ticked
	actor.position = to
	sound(preload("res://audio/goodbye/thump.wav"), -20.)
	await wait(.25)

func _act(_dt: float) -> void:
	actor.rotation = 0.
	die.position = Vector2(-24, -24)+pose*.4
	head.position.x += pose.x
	head.rotation = pose_turn
	if is_instance_valid(hum): hum.volume_db = linear_to_db(maxf(.0001, (.03+.09*v.own+.06*v.crown*(1.-v.cloth))*v.mirror*(1.-v.cloth)*m.sfx.sfx_vol))
	if back:                                               # it moves when Pip moves. Exactly when Pip moves
		pose = Vector2.ZERO
		head.position = Vector2(-20., -46.+roundf(sin(t*2.6)*2.))
		head.rotation = 0.
		die.rotation = 0.
		if speaker_two:
			speaker = "Pip"
			voice_pitch = VOICE.Pip
	trail.append([t, pose, pose_turn])
	while trail.size() > 2 and trail[1][0] < t-1.4: trail.pop_front()
	var late: Array = trail[0]
	for r in trail:
		if r[0] <= t-v.lag: late = r
	# By herself she goes through all the poses she ever had, and she does them better.
	var mine := Vector2(sin(t*2.2)*8., -absf(sin(t*4.4))*3.)
	var p: Vector2 = Vector2(-late[1].x, late[1].y).lerp(mine, v.own)
	other.position = Vector2(46, 88)+Vector2(p.x*.4, 0.)
	other.modulate = Color(.86, .90, 1., 1.)
	other_head.position = Vector2(-20.+p.x, -46.+p.y+sin(t*2.1)*.9)
	other_head.rotation = lerpf(-late[2], sin(t*2.2)*.22, v.own)+.20*v.wave*sin(t*8.)
	if not free and v.own < .5: other_head.texture = tex(Vector2i(-head_look.x, head_look.y), head_grin, head_scared)
	other_head.get_node("crown").queue_redraw()
	glass.modulate = Color(v.there, v.there, v.there, v.mirror)
	front.modulate = Color(lerpf(.25, 1., v.there), lerpf(.25, 1., v.there), lerpf(.25, 1., v.there), 1.)
	if head.visible: actor.modulate = Color(v.there, v.there, v.there, 1.)
	front.queue_redraw()
