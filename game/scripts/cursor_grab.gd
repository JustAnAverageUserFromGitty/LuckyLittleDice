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
var limp := Control.new()          # the thrown one: it has no bones
var rag := []                      # its spine, from the tip down: where each joint is
var rag_was := []                  # and where it was a moment ago
var link := 3.
var left := 0.                     # time not simulated yet
var knock := 0.
var stand := []                    # lying still, on its way back up
const JOINTS := 5
const STEP := 1./120.
const ROOM := Rect2(5., 5., 630., 347.)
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
	limp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	limp.set_anchors_preset(Control.PRESET_FULL_RECT)
	limp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	limp.draw.connect(_draw_limp)
	limp.hide()
	add_child(toy)
	add_child(limp)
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
	toy.position = at-Vector2.ONE       # now, not next frame: a frame late it trembles in the hand

func throw_it(v: Vector2) -> void:
	loose = true
	rest = 0.
	speed = v
	left = 0.
	stand = []
	# Pip let go of the top of it. The rest has to catch up, so it whips round.
	rag = []
	rag_was = []
	link = (toy.size.y-2.)/(JOINTS-1)
	var down := Vector2.DOWN.rotated(toy.rotation)
	var round_ := down.orthogonal()*signf(v.x)*randf_range(150., 230.)
	for k in JOINTS:
		rag.append(at+down*link*k)
		rag_was.append(rag[k]-(v+round_*(k/float(JOINTS-1)))*STEP)
	toy.hide()
	limp.show()
	_hear("throw", -8.)

## You get it back: at the place the drawing is now, or where your hand has been all the time.
func give(here := true) -> void:
	if not on: return
	on = false
	loose = false
	rag = []
	limp.hide()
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
		_flop(dt)
		return
	toy.position = at-Vector2.ONE

## Thrown away: no bones in it at all. It turns over, slaps against the edges, folds, slides and lies there. Then it gets up again.
func _flop(dt: float) -> void:
	knock -= dt
	if not stand.is_empty():
		rest += dt
		var u := smoothstep(0., .34, rest)
		for k in JOINTS: rag[k] = (stand[k] as Vector2).lerp((stand[JOINTS-1] as Vector2)+Vector2(0, -link*(JOINTS-1-k)), u)
		at = rag[0]
		limp.queue_redraw()
		if rest > .42: give()
		return
	left = minf(left+dt, .1)
	var hit := 0.
	while left >= STEP:
		left -= STEP
		for k in JOINTS:
			var p: Vector2 = rag[k]
			var v: Vector2 = (p-rag_was[k])*.9985
			rag_was[k] = p
			rag[k] = p+v+Vector2(0., 760.)*STEP*STEP
		for n in 5:
			for k in JOINTS-1: _tie(k, k+1, link, 1., false)
			for k in JOINTS-2: _tie(k, k+2, link*1.25, .35, true)       # it bends, but not flat onto itself
		for k in JOINTS:
			var p: Vector2 = rag[k]
			var v: Vector2 = p-rag_was[k]
			if p.x < ROOM.position.x or p.x > ROOM.end.x:
				hit = maxf(hit, absf(v.x)/STEP)
				p.x = clampf(p.x, ROOM.position.x, ROOM.end.x)
				v = Vector2(-v.x*.45, v.y*.9)
			if p.y < ROOM.position.y or p.y > ROOM.end.y:
				hit = maxf(hit, absf(v.y)/STEP)
				p.y = clampf(p.y, ROOM.position.y, ROOM.end.y)
				v = Vector2(v.x*.93, -v.y*.42 if absf(v.y)/STEP > 40. else 0.)
			rag[k] = p
			rag_was[k] = p-v
	at = rag[0]
	limp.queue_redraw()
	if hit > 70. and knock <= 0.:
		knock = .09
		bounces += 1
		_hear("land", lerpf(-22., -6., clampf(hit/460., 0., 1.)), randf_range(.8, 1.1))
	var fast := 0.
	for k in JOINTS: fast = maxf(fast, (rag[k]-rag_was[k]).length()/STEP)
	rest = rest+dt if fast < 24. else 0.
	if rest > .55:                        # long enough to look really dead
		stand = rag.duplicate()
		rest = 0.

func _tie(a: int, b: int, long_: float, k: float, only_push: bool) -> void:
	var d: Vector2 = rag[b]-rag[a]
	var l := maxf(d.length(), .001)
	if only_push and l >= long_: return
	var fix := d*(l-long_)/l*.5*k
	rag[a] += fix
	rag[b] -= fix

## The same drawing, bent along its spine.
func _draw_limp() -> void:
	if rag.size() < JOINTS or toy.texture == null: return
	var w: float = toy.size.x
	var l := []
	var r := []
	for k in JOINTS:
		var way: Vector2 = (rag[mini(k+1, JOINTS-1)]-rag[maxi(k-1, 0)]).normalized()
		var side := Vector2(way.y, -way.x)
		var add := way*(-1. if k == 0 else 1. if k == JOINTS-1 else 0.)
		l.append(rag[k]-side*1.+add)                # the tip is one pixel in from the left
		r.append(rag[k]+side*(w-1.)+add)
	for k in JOINTS-1:
		var a := k/float(JOINTS-1)
		var b := (k+1)/float(JOINTS-1)
		limp.draw_polygon(PackedVector2Array([l[k], r[k], r[k+1], l[k+1]]), PackedColorArray([Color.WHITE]), PackedVector2Array([Vector2(0, a), Vector2(1, a), Vector2(1, b), Vector2(0, b)]), toy.texture)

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
