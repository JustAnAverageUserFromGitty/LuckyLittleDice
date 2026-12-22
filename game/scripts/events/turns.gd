extends "res://scripts/events/event.gd"
## He Turns Around. The table goes dark and it is a screen in June's house: you are where she sat, and he is
## behind you in the glass with his back to you. Pip tells tape 031 the way she would like it to go.
## She can make him turn. She has only ever heard him say one thing.
const Room := preload("res://scripts/events/june_room.gd")
var room
var view: TextureRect

func _build() -> void:
	borrow_pip()
	v = {"veil": 0.0, "room": 0.0, "smile": 0.5, "lids": 1.0, "look": 0.0, "brow": 0.0}
	room = Room.new()
	room.ev = self
	add_child(room)
	view = TextureRect.new()
	view.texture = room.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.size = SIZE
	view.flip_h = true                        # it is a reflection
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.modulate.a = 0.0
	root.add_child(view)
	root.move_child(pip, -1)

func _story() -> void:
	music(0.25, 2.0)
	await wait(0.5)
	await say("Want to hear a story? I fixed the ending.", 1.0)
	hush()
	glide("veil", 1.0, 5.0)
	music(0.0, 4.0)
	await wait(2.2)
	var air := sound(Sounds.get_it("room"), -22.0)
	glide("room", 1.0, 5.0)
	room.typing = true
	await wait(5.4)
	v.look = 1.0
	await say("She says, \"Dad? Biscuit got out.\"", 1.6, 1.0, 0.85)
	hush()
	await wait(1.6)
	await say("She says, \"Can you come with me? It's dark.\"", 1.6, 1.0, 0.85)
	hush()
	await wait(3.0)                             # nothing but the keys
	v.look = 0.0
	await say("And then...", 1.4, 1.0, 0.7)
	hush()
	room.typing = false
	await wait(3.2)
	await room.turn_round()
	v.look = 1.0
	await say("he turns around.", 2.2, 1.0, 0.62)
	hush()
	if not soft:
		await room.come_here()
	await wait(1.4)
	glide("smile", 0.9, 1.0)
	await say("And he says,", 1.4, 1.02, 0.75)
	hush()
	await wait(1.5)
	glide("smile", 0.0, 0.2)
	await say("one more build.", 2.2, 0.58, 0.75)       # his words, out of her mouth
	hush()
	await wait(1.6)
	glide("smile", 0.5, 0.4)
	await say("No. He says,", 1.0, 1.0, 0.8)
	hush()
	await wait(2.0)
	glide("smile", -0.3, 1.6)
	glide("lids", 0.85, 1.6)
	glide("brow", 1.0, 1.6)
	await say("one more build.", 1.8, 0.58, 0.6)
	hush()
	await wait(1.2)
	# A blink, hers. Behind it he has never moved.
	glide("room", 0.0, 0.5)
	pip.slow_blink = 3.0
	pip.blink()
	await wait(0.9)
	room.as_it_was()
	pip.slow_blink = 1.0
	glide("room", 1.0, 1.4)
	await wait(5.0)
	v.look = 0.0
	await say("That's how it goes.", 2.6, 0.96, 0.6)
	hush()
	await wait(1.0)
	room.typing = false
	glide("room", 0.0, 2.6)
	await wait(1.6)
	create_tween().tween_property(air, "volume_db", -60.0, 2.5)
	glide("veil", 0.0, 3.4)
	glide("smile", 0.5, 2.4)
	glide("brow", 0.0, 2.4)
	glide("lids", 1.0, 1.4)
	music(1.0, 3.2)
	await wait(3.4)
	result.line = "It's better when you roll."
	result.expr = "normal"
	finish()

func _frame(dt: float) -> void:
	veil.modulate.a = v.veil * 0.97
	view.modulate.a = v.room * 0.94
	room.step(dt)
	pip.at = home() + Vector2(0, sin(t * 1.4) * 0.6)
	pip.smile = v.smile
	pip.lids = v.lids
	pip.brow = v.brow
	pip.lamp = 1.0 - 0.35 * v.room
	pip.look = Vector2(0.7, -0.5) * v.look
	pip.step(dt, mouth)

func _restore() -> void:
	return_pip()
