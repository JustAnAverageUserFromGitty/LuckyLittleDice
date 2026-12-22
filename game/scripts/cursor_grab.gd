extends CanvasLayer
## main.cursor_grab: Pip takes your cursor. Pip's hand closes on it, and then throws it across the table, chews on it and spits it out,
## bends it, or leaves something on it.
## Only ever the game's own cursor over the game's own window. The real pointer is never held: a click, any key, the menu, losing the
## window or simply pulling hard enough gives it back at once. The tip still clicks where it always did, however the rest looks.
const LASTS := 45.                 # seconds a bend or a stain stays
const AGAIN := 40.                 # at least this long between two
const PULL := 150.                 # how far you have to pull to get it out of Pip's hand
var m
var on := false
var t := 0.
var way := ""                      # throw, eat, bend, stain, keep
var toy := TextureRect.new()
var at := Vector2.ZERO             # the tip, in game pixels
var speed := Vector2.ZERO
var spin := 0.
var loose := false                 # out of the hand, in the air
var bounces := 0
var rest := 0.
var from := Vector2.ZERO           # where the real pointer was when it was taken
var last_at := -9999.
var over := 0.
var mark := ""                     # what is still wrong with it
var mark_t := 0.
var drops := []
var paint := Control.new()
static var leave_mouse := false    # tests: never move the real one

func _ready() -> void:
	layer = 40
	toy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	toy.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	toy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toy.hide()
	paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paint.set_anchors_preset(Control.PRESET_FULL_RECT)
	paint.draw.connect(_draw_drops)
	add_child(toy)
	add_child(paint)

func mouse() -> Vector2: return m.touch.mouse

## May it happen now? Never while something else needs the pointer.
func ready_() -> bool:
	return not on and m.t_time-last_at > AGAIN and m.touch.at_table() and m.tut < 0 and m.pending == "" and not m.busy and m.cursor_hides == 0 and not m.menus.blocking_menu()

## The hand has closed on it.
func take(kind: String) -> void:
	on = true
	loose = false
	t = 0.
	way = kind
	bounces = 0
	rest = 0.
	spin = 0.
	from = mouse()
	at = from
	last_at = m.t_time
	var im: Image = m.cursor_image()
	toy.texture = ImageTexture.create_from_image(im)
	toy.size = Vector2(im.get_size())
	toy.pivot_offset = Vector2.ONE
	toy.rotation = 0.
	toy.scale = Vector2.ONE
	toy.show()
	m.hide_cursor(true)
	_hear("take", -7.)

func _hear(id: String, db := -8., pitch := 1.) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://audio/wipe/%s.wav" % id)
	p.volume_db = db
	p.pitch_scale = pitch*randf_range(.95, 1.05)
	p.bus = "Fx"
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

## Pip's fingers have it. hand: where they are. pip_touch calls this every frame until it is thrown or given back.
func carry(hand: Vector2, turn: float) -> void:
	at = hand
	toy.rotation = turn

func throw_it(v: Vector2) -> void:
	loose = true
	rest = 0.
	speed = v
	spin = signf(v.x)*randf_range(9., 14.)
	_hear("throw", -8.)

## You get it back: at the place the drawing is now, or where your hand has been all the time.
func give(here := true) -> void:
	if not on: return
	on = false
	loose = false
	toy.hide()
	m.hide_cursor(false)
	if here and not leave_mouse and DisplayServer.window_is_focused():
		m.get_viewport().warp_mouse(m.stage.get_global_transform_with_canvas()*at.clamp(Vector2(4, 4), Vector2(630, 350)))

func set_mark(what: String) -> void:
	mark = what
	mark_t = LASTS
	m.cursor_key = ""
	m.update_cursor()
	if on: toy.texture = ImageTexture.create_from_image(m.cursor_image())

func _input(e: InputEvent) -> void:
	if not on: return
	# Whatever you do, you are never waiting for Pip.
	if e is InputEventMouseButton and e.pressed and mouse().distance_to(m.pip_rect.position+Vector2(34, 34)) < 34.: return     # still poking Pip
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed and not e.echo): give(loose)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_MOUSE_EXIT: give(false)

func _process(dt: float) -> void:
	if mark != "":
		mark_t -= dt
		if mark_t <= 0. or (m.arc and m.arc.false_normal > 0.):
			mark = ""
			m.cursor_key = ""
			m.update_cursor()
	for d in drops.duplicate():
		d[1].y += 420.*dt
		d[0] += d[1]*dt
		d[2] -= dt
		if d[2] <= 0.: drops.erase(d)
	if not drops.is_empty() or paint.visible: paint.queue_redraw()
	paint.visible = not drops.is_empty()
	if not on:
		# Leave it lying on Pip long enough, and Pip will have it.
		var on_pip: bool = m.pip_rect and mouse().distance_to(m.pip_rect.position+Vector2(34, 34)) < 27.
		over = over+dt if on_pip and m.touch.now.is_empty() and ready_() else 0.
		if over > 3.2:
			over = 0.
			m.touch.grab()
		return
	t += dt
	if m.menus.blocking_menu() or m.menus.title.visible or m.scene() or not m.pip_rect.is_visible_in_tree() or t > 8.:
		give(false)
		return
	if loose:
		# It has weight: it falls, turns over, knocks against the edges of the window and comes to lie.
		speed.y += 760.*dt
		at += speed*dt
		toy.rotation += spin*dt
		var hit := 0.
		if at.x < 8. or at.x > 628.:
			hit = absf(speed.x)
			at.x = clampf(at.x, 8., 628.)
			speed.x *= -.52
			spin *= -.6
		if at.y < 8.:
			at.y = 8.
			speed.y = absf(speed.y)*.4
		if at.y > 338.:
			hit = maxf(hit, absf(speed.y))
			at.y = 338.
			speed.y = -absf(speed.y)*.46 if absf(speed.y) > 70. else 0.
			speed.x *= .66
			spin = speed.x*.06
		if hit > 55.:
			bounces += 1
			_hear("land", lerpf(-22., -6., clampf(hit/420., 0., 1.)), randf_range(.85, 1.1))
		if speed.length() < 26. and at.y > 336.:
			rest += dt
			toy.rotation = lerp_angle(toy.rotation, 0., 1.-exp(-dt*9.))      # it picks itself up
			if rest > .34: give()
	toy.position = at-Vector2.ONE

func spray(p: Vector2, v: Vector2, red := false) -> void:
	for k in 9: drops.append([p, v*randf_range(.2, .8)+Vector2(randf_range(-40, 40), randf_range(-60, 10)), randf_range(.25, .5), red])

func _draw_drops() -> void:
	for d in drops: paint.draw_rect(Rect2(d[0].round(), Vector2.ONE*(2. if d[2] > .2 else 1.)), Color("8e0b16") if d[3] else Color(.86, .93, 1., .9))

## What Pip did to it, on the drawing (the tip stays the tip).
static func spoil(im: Image, what: String) -> Image:
	var w := im.get_width()
	var h := im.get_height()
	var out := im.duplicate() as Image
	out.convert(Image.FORMAT_RGBA8)
	match what:
		"bent":
			out.fill(Color(0, 0, 0, 0))
			for y in h:
				var push := int(maxf(0., (y-h*.38)/(h*.62))*w*.42*(1. if y < h*.8 else .85))
				for x in w:
					var c := im.get_pixel(x, y)
					if c.a > .5: out.set_pixel(clampi(x+push, 0, w-1), y, c)
		"bitten":
			for y in h:
				for x in w:
					for q in [Vector3(.98, .60, .24), Vector3(.86, .80, .19), Vector3(.40, 1.02, .20)]:
						var d := Vector2(x/float(w)-q.x, y/float(h)-q.y).length()
						if d < q.z and out.get_pixel(x, y).a > .5: out.set_pixel(x, y, Color(0, 0, 0, 0))
			var cut := out.duplicate() as Image
			for y in h:
				for x in w:
					if im.get_pixel(x, y).a > .5 and cut.get_pixel(x, y).a < .5:
						for o in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1)]:
							var p: Vector2i = Vector2i(x, y)+o
							if p.x >= 0 and p.y >= 0 and p.x < w and p.y < h and cut.get_pixelv(p).a > .5:
								out.set_pixel(x, y, Color("3d2a40"))
								break
		"stained":
			for y in h:
				for x in w:
					var c := im.get_pixel(x, y)
					if c.a < .5 or c.v < .4: continue
					var n := sin(x*2.1+y*.7)*sin(y*1.9-x*.4)
					if y > h*.30 and n > -.15: out.set_pixel(x, y, c.lerp(Color("8e0b16") if n > .2 else Color("5c0610"), .82))
	return out
