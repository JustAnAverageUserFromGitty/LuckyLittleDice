extends CanvasLayer
## "LUKY LITEL DICE by june" (horror-notes Part 2n). The version she made. Found by scoring exactly
## 109 points in one hand (1/09). Crayon, slow, sweet and broken: three dice, everyone says yay,
## nobody fades, and there is a big STOP button that actually stops. Pip has no face yet.
## At the end: tape 019.

const KidDraw := preload("res://scripts/kid_draw.gd")
const INK := Color("18121a")

var m
var pic: TextureRect
var rolls := 0
var root: Control


func build(main) -> void:
	m = main
	layer = 96
	visible = false
	root = Control.new()
	root.size = Vector2(640, 360)
	add_child(root)
	var bg := ColorRect.new()
	bg.color = Color("f7f2e6")
	bg.size = Vector2(640, 360)
	root.add_child(bg)
	pic = TextureRect.new()
	pic.position = Vector2(80, 0)
	pic.size = Vector2(480, 360)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_SCALE
	root.add_child(pic)
	# Her buttons are drawn on the paper; these invisible ones sit on top of them.
	for spec in [[Rect2(96, 296, 120, 52), _roll], [Rect2(424, 290, 136, 60), close]]:
		var b := Button.new()
		b.flat = true
		b.position = spec[0].position
		b.size = spec[0].size
		b.modulate.a = 0.02
		b.pressed.connect(spec[1])
		root.add_child(b)


func open() -> void:
	if visible:
		return
	rolls = 0
	visible = true
	m.flashes.seen("june_version")
	_draw_page([0, 0, 0], false)
	m.sfx.duck = 0.25
	m.sfx.apply_volume()


func _roll() -> void:
	if rolls >= 3:
		return
	rolls += 1
	m.sfx.play("rattle", -6.0)
	_draw_page([randi_range(1, 6), randi_range(1, 6), randi_range(1, 6)], rolls >= 3)
	if rolls >= 3:
		m.tapes.unlock("019")


func close() -> void:
	visible = false
	m.sfx.duck = 1.0
	m.sfx.apply_volume()


func _draw_page(dice: Array, won: bool) -> void:
	var d := KidDraw.new(1009 + rolls)
	d.sky(26.0)
	d.grass(330.0)
	d.sun(Vector2(440, 36), 22.0)
	d.write("LUKY LITEL DICE", Vector2(70, 46), 26.0, Color("e0559a"), "K", 0.02)
	d.write("by june", Vector2(300, 92), 16.0, INK, "j")
	# Pip, pink, round. No face yet. She was going to do the face last.
	d.fill_circle(Vector2(80, 180), 34.0, 32.0, Color("f28ab8"))
	d.loop(Vector2(80, 180), 34.0, 32.0, Color("c24d86"), 3.0)
	d.write("PIP", Vector2(58, 228), 16.0, INK)
	# The Five, tiny, all smiling, nobody faded.
	var cols := [Color("5fc9a0"), Color("f2b632"), Color("6aa0e8"), Color("e88a64"), Color("a98ae0")]
	for i in 5:
		var c := Vector2(160 + i * 40, 250)
		d.fill_circle(c, 13.0, 12.0, cols[i], 4.0)
		d.loop(c, 13.0, 12.0, INK, 2.2)
		d._smile(c + Vector2(0, 2), 6.0, 4.0)
	# Three dice.
	for k in 3:
		var c := Vector2(190 + k * 70, 166)
		d.die(c, 44.0, int(dice[k]))
	if won:
		d.write("YOU WIN!! YAY", Vector2(150, 108), 20.0, Color("2f7be8"), "", -0.03)
		d.heart(Vector2(392, 118), 12.0, Color("e0559a"))
	# Her buttons. ROL, and a big STOP. "if you want to stop you can stop."
	d.loop(Vector2(76, 320), 50.0, 20.0, Color("2f9e54"), 3.0)
	d.write("ROL", Vector2(52, 312), 18.0, Color("2f9e54"), "")
	d.loop(Vector2(422, 318), 62.0, 26.0, Color("e03a3a"), 4.0)
	d.write("STOP", Vector2(384, 308), 22.0, Color("e03a3a"), "S")
	pic.texture = ImageTexture.create_from_image(d.im)
