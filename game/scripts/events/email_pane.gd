extends Node2D
## A pretend window on the pretend desktop. Nothing here knows about a real one.
## It hangs on a spring: hit() knocks it, `load` drags a corner down, under() lifts it from below, rip() tears it.
const EDGE := 40.0
const BAR := 15.0
var size := Vector2(200, 120)          # with its title bar
var home := Vector2.ZERO               # top left corner
var port := SubViewport.new()
var skin := TextureRect.new()
var page := Control.new()              # put the contents here
var bar: ColorRect
var title: Label
var mat := ShaderMaterial.new()
var off := Vector2.ZERO
var off_v := Vector2.ZERO
var turn := 0.0
var turn_v := 0.0
var load := Vector2.ZERO               # weight hanging on it, and where (x: -1 left edge .. 1 right edge)
var tear := 0.0
var open := 0.0
var torn := false
var pieces := []
var lumps := [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var t := 0.0

func setup(name: String, rect: Rect2, theme: Theme, fine := 3.0, paper := Color("f4f1ea")) -> void:
	home = rect.position
	size = rect.size
	position = home + size * 0.5
	port.size = Vector2i(size * fine)
	port.transparent_bg = true
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(port)
	var big := Node2D.new()              # drawn large, so it stays sharp when the view comes close
	big.scale = Vector2(fine, fine)
	port.add_child(big)
	var back := ColorRect.new()
	back.size = size
	back.color = Color("3b3547")
	big.add_child(back)
	var body := ColorRect.new()
	body.position = Vector2(1, BAR)
	body.size = size - Vector2(2, BAR + 1)
	body.color = paper
	body.clip_contents = true
	big.add_child(body)
	page.size = body.size
	page.theme = theme
	body.add_child(page)
	bar = ColorRect.new()
	bar.position = Vector2(1, 1)
	bar.size = Vector2(size.x - 2, BAR - 1)
	bar.color = Color("6b6180")
	big.add_child(bar)
	title = Label.new()
	title.theme = theme
	title.text = name
	title.scale = Vector2.ONE * 9.0 / 16.0  # the font sits on a 16 px grid: draw it at 16 and shrink it
	title.add_theme_color_override("font_color", Color("f4f1ea"))
	title.position = Vector2(5, 0)
	title.size = Vector2((size.x - 44) * 16.0 / 9.0, 24)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.clip_text = true
	bar.add_child(title)
	for k in 3:
		var dot := ColorRect.new()
		dot.size = Vector2(6, 6)
		dot.position = Vector2(size.x - 12 - 10 * k, 4)
		dot.color = [Color("d8737f"), Color("d9b56a"), Color("8fb58a")][k]
		bar.add_child(dot)
	skin = _skin(0)
	add_child(skin)

func _skin(part: int) -> TextureRect:
	var s := TextureRect.new()
	s.texture = port.get_texture()
	s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s.size = size + Vector2(EDGE, EDGE) * 2.0
	s.position = -s.size * 0.5
	s.pivot_offset = s.size * 0.5
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := mat if part == 0 else ShaderMaterial.new()
	m.shader = preload("res://scripts/events/email_pane.gdshader")
	for k in {"size": size, "edge": EDGE, "part": part, "seed": float(hash(title.text) % 97)}:
		m.set_shader_parameter(k, {"size": size, "edge": EDGE, "part": part, "seed": float(hash(title.text) % 97)}[k])
	m.set_shader_parameter("page", port.get_texture())
	s.material = m
	return s

func rect() -> Rect2:
	return Rect2(home, size)

## A point on the desktop, in this window's own units, moved and turned as it is now.
func inside(p: Vector2) -> Vector2:
	return transform.affine_inverse() * p + size * 0.5

## And back: where a spot on the window really is at this moment, so a hand can stay on it.
func spot(p: Vector2) -> Vector2:
	return transform * (p - size * 0.5)

func seam_x(y: float) -> float:
	return size.x * float(mat.get_shader_parameter("seam") if mat.get_shader_parameter("seam") != null else 0.5)

func hit(push: Vector2, twist := 0.0) -> void:
	off_v += push
	turn_v += twist

## Something is under it. Only counts where the window really is.
func under(points: Array, much := 1.0) -> bool:
	var any := false
	for i in 3:
		var l := Vector3.ZERO
		if i < points.size():
			var q := inside(points[i])
			var near := Rect2(Vector2.ZERO, size).grow(12.0).has_point(q)
			l = Vector3(q.x, q.y, 9.0 * much if near else 0.0)
			any = any or near
		lumps[i] = Vector3(l.x, l.y, lerpf(lumps[i].z, l.z, 0.25)) if l.z > 0.0 else Vector3(lumps[i].x, lumps[i].y, lumps[i].z * 0.82)
	return any

func step(dt: float) -> void:
	t += dt
	var left := minf(dt, 0.1)
	while left > 0.0001:
		var h := minf(left, 1.0 / 60.0)
		left -= h
		off_v += ((Vector2(0, load.y * 4.0) - off) * 210.0 - off_v * 9.0) * h
		off += off_v * h
		turn_v += ((load.x * load.y * 0.034 - turn) * 150.0 - turn_v * 6.5) * h
		turn += turn_v * h
		for p in pieces:
			p.v += Vector2(0, 520.0) * h
			p.v *= 1.0 - 0.5 * h
			p.at += p.v * h
			p.a += p.w * h
			p.w += sin(t * 5.0 + p.side) * 2.2 * h        # it planes a little on the way down
	position = home + size * 0.5 + off
	rotation = turn
	for p in pieces:
		p.node.position = p.at - p.node.size * 0.5
		p.node.rotation = p.a
		p.node.visible = p.at.y < 700.0
	mat.set_shader_parameter("under", lumps)
	mat.set_shader_parameter("tear", tear)
	mat.set_shader_parameter("open", open)

## The last of it gives: two pieces, each with the throw it was given.
func part_ways(throw := 130.0) -> void:
	torn = true
	skin.hide()
	for s in [1, 2]:
		var n := _skin(s)
		add_child(n)
		n.position = skin.position
		# Each turns about its own middle, as a loose sheet does.
		var mid := Vector2(EDGE + size.x * (0.25 if s == 1 else 0.75), EDGE + size.y * 0.5)
		n.pivot_offset = mid
		pieces.append({"node": n, "at": Vector2.ZERO, "v": Vector2((-1.0 if s == 1 else 1.0) * throw, -95.0 - 30.0 * s), "a": 0.0, "w": (-1.5 if s == 1 else 1.9), "side": s})
