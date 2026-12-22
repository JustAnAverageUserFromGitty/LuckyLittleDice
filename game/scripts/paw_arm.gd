extends Node2D
## The arm of one of Pip's paws. It begins behind Pip's body, bends at the elbow out in the open, and the forearm carries on exactly
## where the drawing of the hand ends: same width, same colours, read from the drawing itself.
## Add it above the hand's parent like any node; `upper` goes behind main.pip_rect.
const UPPER := 17.
const FORE := 20.
const LANES := 9
static var skins := {}             # texture -> the colours across its wrist
var upper := Node2D.new()
var elbow := Vector2.ZERO
var pts := PackedVector2Array()
var wide := PackedFloat32Array()
var tone := PackedColorArray()
var split := 0

func _exit_tree() -> void:
	if is_instance_valid(upper): upper.queue_free()

func _ready() -> void:
	draw.connect(_paint.bind(self))
	upper.draw.connect(_paint.bind(upper))

## Where the drawing's wrist is: middle, half its width, which way the arm leaves it.
static func wrist_of(grip: bool, palm: bool) -> Array:
	if grip: return [Vector2(.875, .385), .132, Vector2(1., .05)]
	return [Vector2(.548 if palm else .434, .885), .139, Vector2(0., 1.)]

static func colours(tex: Texture2D, grip: bool, palm: bool) -> PackedColorArray:
	if skins.has(tex): return skins[tex]
	var im := tex.get_image()
	var w := im.get_width()
	var at: Array = wrist_of(grip, palm)
	var out := PackedColorArray()
	# Find the two edges of the wrist, then read across between them.
	var line := []
	for k in w:
		var c := im.get_pixel(clampi(int((at[0].x-.04)*w), 0, w-1), k) if grip else im.get_pixel(k, clampi(int((at[0].y-.03)*w), 0, w-1))
		if c.a > .5: line.append(c)
	for i in LANES:
		out.append(line[clampi(int(i*(line.size()-1)/float(LANES-1)), 0, line.size()-1)] if not line.is_empty() else Color("f69eaa"))
	skins[tex] = out
	return out

## side: -1 left, 1 right. body: the middle of Pip.
func follow(paw: TextureRect, shoulder: Vector2, side: float, grip: bool, palm: bool) -> void:
	tone = colours(paw.texture, grip, palm)
	var w := wrist_of(grip, palm)
	var at: Vector2 = w[0]
	var way: Vector2 = w[2]
	if paw.flip_h:
		at.x = 1.-at.x
		way.x = -way.x
	var turn := paw.get_transform()
	var wrist: Vector2 = turn*(at*paw.size)
	way = turn.basis_xform(way).normalized()
	var r: float = w[1]*paw.size.x*paw.scale.x
	# Two bones. If the hand is further away than they reach, they both give a little.
	var gap := wrist-shoulder
	var d := maxf(gap.length(), 5.)
	var k := maxf(1., d/((UPPER+FORE)*.985))
	var a := UPPER*k
	var b := FORE*k
	var along := clampf((a*a-b*b+d*d)/(2.*d), -a, a)
	var high := sqrt(maxf(0., a*a-along*along))
	var dir := gap/d if gap.length() > .1 else Vector2(0, -1)
	var off := dir.orthogonal()
	if off.dot(Vector2(side, .75)) < 0.: off = -off
	var want := shoulder+dir*along+off*high
	elbow = want if pts.is_empty() else elbow.lerp(want, .45)
	pts.clear()
	wide.clear()
	var near := wrist+way*minf(5., wrist.distance_to(elbow)*.35)
	for i in 9: _add(_curve(wrist, near, near.lerp(elbow, .62), i/9.), r*(1.+.10*sin(i/9.*PI)))
	for i in 9: _add(_curve(near.lerp(elbow, .62), elbow, elbow.lerp(shoulder, .42), i/9.), r*1.06)
	for i in 7: _add(elbow.lerp(shoulder, .42).lerp(shoulder, i/6.), r*(1.06+.16*i/6.))
	split = 13
	queue_redraw()
	upper.queue_redraw()

func _add(p: Vector2, r: float) -> void:
	if not pts.is_empty() and pts[-1].distance_to(p) < .05: return
	pts.append(p)
	wide.append(r)

static func _curve(a: Vector2, b: Vector2, c: Vector2, u: float) -> Vector2: return a.lerp(b, u).lerp(b.lerp(c, u), u)

func _paint(on: Node2D) -> void:
	if pts.size() < 4: return
	var from := 0 if on == self else maxi(0, mini(split, pts.size()-2)-3)
	var to := mini(split, pts.size()-1) if on == self else pts.size()-1
	var p := PackedVector2Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()
	for i in range(from, to+1):
		var across := -(pts[mini(i+1, pts.size()-1)]-pts[maxi(i-1, 0)]).normalized().orthogonal()
		for l in LANES:
			p.append(pts[i]+across*wide[i]*(l/float(LANES-1)*2.-1.))
			c.append(tone[l].darkened(.20*smoothstep(.55, 1., i/float(pts.size()-1))))
	for i in to-from:
		for l in LANES-1:
			var q := i*LANES+l
			ix.append_array([q, q+1, q+LANES, q+1, q+LANES+1, q+LANES])
	RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), ix, p, c)
