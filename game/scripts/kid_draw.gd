extends RefCounted
## Crayon drawings by a six-year-old. Everything here copies how young kids really draw:
##  - wobbly strokes with waxy gaps (the crayon skips over the paper's tooth), uneven pressure
##  - circles that don't quite close, lines that overshoot their ends
##  - colouring-in as back-and-forth scribble that goes over the edges and leaves white gaps
##  - the sky is a blue strip at the top, the grass a green strip at the bottom, air in between
##  - people: a big head, a stick body, arms straight out, 5-6 lines for fingers, a huge smile
##  - size means "how important", not how big things are
##  - a sun with a face in the corner (even indoors)
##  - wobbly capital letters, bad spelling, some letters backwards, running out of room

const W := 480
const H := 360
const INK := Color("18121a")

var im: Image
var rng := RandomNumberGenerator.new()
var tooth := PackedFloat32Array()


func _init(seed_n: int) -> void:
	rng.seed = seed_n
	im = Image.create(W, H, false, Image.FORMAT_RGBA8)
	im.fill(Color("f7f2e6"))
	tooth.resize(W * H)
	for i in W * H:
		# The paper's tooth: mostly random, a little streaky sideways (like real paper grain).
		tooth[i] = rng.randf() * 0.75 + 0.25 * sin(float(i % W) * 0.9 + float(i / W) * 0.17)
	for k in 900:  # paper specks
		var x := rng.randi_range(0, W - 1)
		var y := rng.randi_range(0, H - 1)
		im.set_pixel(x, y, Color("ebe4d4"))


# ---------- the crayon ----------

## One crayon stroke along a path. w = thickness, p = how hard she pressed (0..1).
func stroke(pts: Array, col: Color, w := 3.0, p := 0.85) -> void:
	if pts.size() < 2:
		return
	var ph1 := rng.randf() * TAU
	var ph2 := rng.randf() * TAU
	var f1 := rng.randf_range(0.04, 0.09)
	var f2 := rng.randf_range(0.15, 0.3)
	var dist := 0.0
	var press_ph := rng.randf() * TAU
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var seg := b - a
		var ln := seg.length()
		if ln < 0.01:
			continue
		var nrm := Vector2(-seg.y, seg.x) / ln
		var steps := int(ceil(ln / 1.2))
		for s in steps:
			var t := float(s) / steps
			dist += ln / steps
			var wob := sin(dist * f1 + ph1) * 1.3 + sin(dist * f2 + ph2) * 0.5
			var c := a + seg * t + nrm * wob
			var pr := clampf(p * (0.8 + 0.25 * sin(dist * 0.05 + press_ph)), 0.2, 1.0)
			_stamp(c, w * 0.5 * (0.8 + 0.3 * pr), col, pr)


func _stamp(c: Vector2, r: float, col: Color, pr: float) -> void:
	r *= 1.5  # a real crayon is fat
	var r2 := r * r
	var core := r2 * 0.4
	var lim_edge := 0.6 - pr * 0.35  # the wax only breaks up at the edges of the line
	var lim_core := 0.22 - pr * 0.2
	for dy in range(int(floor(-r)), int(ceil(r)) + 1):
		for dx in range(int(floor(-r)), int(ceil(r)) + 1):
			if dx * dx + dy * dy > r2:
				continue
			var x := int(c.x) + dx
			var y := int(c.y) + dy
			if x < 0 or y < 0 or x >= W or y >= H:
				continue
			var d2 := dx * dx + dy * dy
			if tooth[y * W + x] < (lim_core if d2 < core else lim_edge):
				continue  # the crayon skipped over this bit of paper
			var old := im.get_pixel(x, y)
			im.set_pixel(x, y, old.lerp(col, 0.93))


## A lumpy circle that overshoots where it started (kids go round a bit too far).
func loop(ctr: Vector2, rx: float, ry: float, col: Color, w := 3.0, p := 0.85) -> void:
	var pts := []
	var a0 := rng.randf() * TAU
	var extra := rng.randf_range(0.06, 0.18)
	var lump := rng.randf() * TAU
	var n := maxi(16, int((rx + ry) * 0.9))
	for k in n + 1:
		var a := a0 + TAU * (1.0 + extra) * k / n
		var rr := 1.0 + 0.07 * sin(a * 2.0 + lump) + 0.04 * sin(a * 5.0)
		var drift := Vector2(1, 1) * (float(k) / n) * 2.0  # the end doesn't land on the start
		pts.append(ctr + Vector2(cos(a) * rx, sin(a) * ry) * rr + drift)
	stroke(pts, col, w, p)


## Colouring-in: zigzag scribble inside a shape, over the edges, with gaps.
func scribble(inside: Callable, box: Rect2, col: Color, gap := 5.0, angle := -0.5, w := 2.6, p := 0.7) -> void:
	gap *= 0.8
	p = maxf(p, 0.85)
	var dir := Vector2(cos(angle), sin(angle))
	var across := Vector2(-dir.y, dir.x)
	var ctr := box.get_center()
	var half := box.size.length() * 0.5
	var lines := []
	var off := -half
	while off < half:
		var seg := []
		var t := -half
		var start := Vector2.INF
		while t <= half:
			var q := ctr + across * off + dir * t
			var inn: bool = inside.call(q)
			if inn and start == Vector2.INF:
				start = q
			if (not inn or t + 1.5 > half) and start != Vector2.INF:
				seg = [start - dir * rng.randf_range(0, 4), q + dir * rng.randf_range(0, 4)]
				break
			t += 1.5
		if not seg.is_empty():
			lines.append(seg)
		off += gap * rng.randf_range(0.7, 1.3)
	var flip := false
	var last := Vector2.INF
	for seg in lines:
		if rng.randf() < 0.07:
			last = Vector2.INF
			continue  # missed a bit
		var a: Vector2 = seg[1] if flip else seg[0]
		var b: Vector2 = seg[0] if flip else seg[1]
		if last != Vector2.INF and last.distance_to(a) < gap * 3.0:
			stroke([last, a, b], col, w, p)
		else:
			stroke([a, b], col, w, p)
		last = b
		flip = not flip


func fill_circle(ctr: Vector2, rx: float, ry: float, col: Color, gap := 5.0) -> void:
	scribble(func(q: Vector2) -> bool: return pow((q.x - ctr.x) / rx, 2) + pow((q.y - ctr.y) / ry, 2) <= 1.0,
		Rect2(ctr - Vector2(rx, ry), Vector2(rx, ry) * 2.0), col, gap, rng.randf_range(-0.8, -0.3))


func fill_poly(poly: PackedVector2Array, col: Color, gap := 5.0) -> void:
	var box := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		box = box.expand(q)
	scribble(func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, poly), box, col, gap, rng.randf_range(-0.8, -0.3))


func dot(c: Vector2, r: float, col: Color) -> void:
	for k in 3:
		loop(c, r * (1.0 - k * 0.3), r * (1.0 - k * 0.3), col, 2.6, 1.0)


# ---------- letters (wobbly capitals, some backwards) ----------

const GLYPHS := {
	"A": [[[0, 1], [0.5, 0], [1, 1]], [[0.2, 0.62], [0.8, 0.6]]],
	"B": [[[0, 0], [0, 1]], [[0, 0], [0.7, 0.05], [0.75, 0.3], [0, 0.48]], [[0, 0.48], [0.9, 0.62], [0.85, 0.92], [0, 1]]],
	"C": [[[0.9, 0.15], [0.5, 0], [0.1, 0.2], [0, 0.5], [0.1, 0.8], [0.5, 1], [0.9, 0.85]]],
	"D": [[[0, 0], [0, 1]], [[0, 0], [0.6, 0.1], [0.95, 0.5], [0.6, 0.9], [0, 1]]],
	"E": [[[0.9, 0], [0, 0], [0, 1], [0.9, 1]], [[0, 0.5], [0.7, 0.5]]],
	"F": [[[0.9, 0], [0, 0], [0, 1]], [[0, 0.48], [0.7, 0.5]]],
	"G": [[[0.9, 0.15], [0.5, 0], [0.1, 0.2], [0, 0.5], [0.1, 0.8], [0.5, 1], [0.9, 0.8], [0.9, 0.55], [0.5, 0.55]]],
	"H": [[[0, 0], [0, 1]], [[1, 0], [1, 1]], [[0, 0.5], [1, 0.48]]],
	"I": [[[0.5, 0], [0.5, 1]]],
	"J": [[[0.8, 0], [0.8, 0.8], [0.5, 1], [0.1, 0.8]]],
	"K": [[[0, 0], [0, 1]], [[0.9, 0], [0, 0.55], [0.9, 1]]],
	"L": [[[0, 0], [0, 1], [0.8, 1]]],
	"M": [[[0, 1], [0, 0], [0.5, 0.6], [1, 0], [1, 1]]],
	"N": [[[0, 1], [0, 0], [1, 1], [1, 0]]],
	"O": [],
	"P": [[[0, 1], [0, 0], [0.7, 0.05], [0.85, 0.25], [0.7, 0.45], [0, 0.5]]],
	"R": [[[0, 1], [0, 0], [0.7, 0.05], [0.85, 0.25], [0.7, 0.45], [0, 0.5]], [[0.3, 0.5], [0.9, 1]]],
	"S": [[[0.9, 0.1], [0.5, 0], [0.1, 0.15], [0.15, 0.4], [0.85, 0.6], [0.9, 0.85], [0.5, 1], [0.05, 0.9]]],
	"T": [[[0, 0], [1, 0.03]], [[0.5, 0], [0.5, 1]]],
	"U": [[[0, 0], [0, 0.75], [0.3, 1], [0.7, 1], [1, 0.75], [1, 0]]],
	"V": [[[0, 0], [0.5, 1], [1, 0]]],
	"W": [[[0, 0], [0.25, 1], [0.5, 0.4], [0.75, 1], [1, 0]]],
	"Y": [[[0, 0], [0.5, 0.5], [1, 0]], [[0.5, 0.5], [0.5, 1]]],
	"-": [[[0.1, 0.55], [0.8, 0.5]]],
	"?": [[[0.1, 0.25], [0.3, 0], [0.8, 0.05], [0.9, 0.3], [0.5, 0.5], [0.5, 0.75]], [[0.5, 0.92], [0.52, 1.0]]],
}


## Writes a word. Letters wander in size and height. Letters in `backwards` are mirrored.
func write(text: String, at: Vector2, size: float, col: Color, backwards := "", slope := 0.0) -> float:
	var x := at.x
	for ch in text:
		if ch == " ":
			x += size * rng.randf_range(0.5, 0.9)
			continue
		var s := size * rng.randf_range(0.8, 1.2)
		var wdt := s * (0.25 if ch == "I" else 0.7)
		var y := at.y + (x - at.x) * slope + rng.randf_range(-size * 0.12, size * 0.12)
		var mir := backwards.contains(ch)
		if ch == "O":
			loop(Vector2(x + wdt * 0.5, y + s * 0.5), wdt * 0.55, s * 0.5, col, 2.6, 0.95)
		elif GLYPHS.has(ch):
			for part in GLYPHS[ch]:
				var pts := []
				for q in part:
					var u: float = (1.0 - float(q[0])) if mir else float(q[0])
					pts.append(Vector2(x + u * wdt, y + float(q[1]) * s))
				stroke(pts, col, 2.6, 0.95)
		x += wdt + size * rng.randf_range(0.2, 0.45)
	return x


# ---------- the things she draws ----------

func sun(c: Vector2, r: float) -> void:
	fill_circle(c, r, r, Color("ffd000"), 4.0)
	loop(c, r, r, Color("ff7a10"), 3.2)
	var n := rng.randi_range(9, 12)
	for k in n:
		var a := TAU * k / n + rng.randf_range(-0.15, 0.15)
		var l := rng.randf_range(r * 0.45, r * 0.95)
		stroke([c + Vector2(cos(a), sin(a)) * (r + 4), c + Vector2(cos(a), sin(a)) * (r + 4 + l)], Color("ff7a10"), 3.0)
	dot(c + Vector2(-r * 0.35, -r * 0.2), 2.0, INK)
	dot(c + Vector2(r * 0.35, -r * 0.2), 2.0, INK)
	_smile(c + Vector2(0, r * 0.15), r * 0.45, r * 0.35)


func _smile(c: Vector2, half_w: float, depth: float, col := INK) -> void:
	var pts := []
	for k in 13:
		var t := k / 12.0
		pts.append(c + Vector2(lerpf(-half_w, half_w, t), sin(t * PI) * depth))
	stroke(pts, col, 2.8, 0.95)


func sky(h: float) -> void:
	scribble(func(q: Vector2) -> bool: return q.y < h + 4.0 * sin(q.x * 0.03), Rect2(0, 0, W, h + 6), Color("3d93f2"), 5.0, 0.05, 3.0, 0.75)


func grass(top: float) -> void:
	scribble(func(q: Vector2) -> bool: return q.y > top + 3.0 * sin(q.x * 0.05), Rect2(0, top - 4, W, H - top + 4), Color("35b23a"), 5.0, -0.1, 3.0, 0.75)
	var x := 4.0
	while x < W:
		var h := rng.randf_range(6, 14)
		stroke([Vector2(x, top + 4), Vector2(x + rng.randf_range(-2, 3), top - h), Vector2(x + 5, top + 4)], Color("1b7a26"), 2.4)
		x += rng.randf_range(7, 13)


## A person: big head, stick body or triangle dress, arms out, fingers, legs, feet.
## opts: hair ("spiky" "long" "pigtails" "bald" "messy"), glasses, dress, color, arms ("out" "up" "one").
func person(feet: Vector2, height: float, opts: Dictionary) -> Dictionary:
	var col: Color = opts.get("color", Color("3d93f2"))
	var hr := height * 0.2
	var head := feet + Vector2(0, -height + hr)
	var neck := head + Vector2(0, hr)
	var hip := feet + Vector2(0, -height * 0.32)
	var p: float = opts.get("p", 0.85)
	var w: float = opts.get("w", 3.0)
	var skin := Color("f7b98a")
	if not opts.get("unfinished", false):
		fill_circle(head, hr, hr * 1.05, skin, 5.0)
	loop(head, hr, hr * 1.05, INK if not opts.has("line") else opts["line"], w, p)
	if opts.get("dress", false):
		var tri := PackedVector2Array([neck, hip + Vector2(-hr * 1.4, 4), hip + Vector2(hr * 1.4, 2)])
		fill_poly(tri, col)
		stroke([neck, hip + Vector2(-hr * 1.4, 4), hip + Vector2(hr * 1.4, 2), neck], col.darkened(0.3), w, p)
	elif opts.has("color"):
		var body := PackedVector2Array([neck + Vector2(-hr * 0.6, 0), neck + Vector2(hr * 0.6, 0), hip + Vector2(hr * 0.6, 0), hip + Vector2(-hr * 0.6, 0)])
		fill_poly(body, col)
		stroke([neck + Vector2(-hr * 0.6, 0), neck + Vector2(hr * 0.6, 0), hip + Vector2(hr * 0.6, 0), hip + Vector2(-hr * 0.6, 0), neck + Vector2(-hr * 0.6, 0)], col.darkened(0.3), w, p)
	else:
		stroke([neck, hip], opts.get("line", INK), w, p)
	var line_col: Color = opts.get("line", INK)
	# Legs: two straight lines. Feet: both point the same way.
	if not opts.get("no_legs", false):
		for s in [-1.0, 1.0]:
			var top := hip + Vector2(s * hr * 0.4, 0)
			var bot := feet + Vector2(s * hr * 0.6, 0)
			stroke([top, bot], line_col, w, p)
			loop(bot + Vector2(hr * 0.35, 0), hr * 0.38, hr * 0.18, line_col, w * 0.8, p)
	# Arms: straight out from the body, then a fan of fingers.
	var arms: String = opts.get("arms", "out")
	var shoulder := neck + Vector2(0, hr * 0.5)
	var hands := []
	var sides := [-1.0] if arms == "one" else [-1.0, 1.0]
	for s in sides:
		var up := -0.9 if arms == "up" else rng.randf_range(-0.35, 0.1)
		var reach: float = opts.get("reach", height * 0.42)
		var hand: Vector2 = shoulder + Vector2(s, up).normalized() * reach * rng.randf_range(0.85, 1.15)
		stroke([shoulder, hand], line_col, w, p)
		if not opts.get("unfinished", false):
			_fingers(hand, Vector2(s, up).normalized(), hr * 0.45, line_col)
		hands.append(hand)
	# Face: dot eyes, a smile too wide for the face, pink cheeks.
	if not opts.get("unfinished", false):
		var eye_y := head.y - hr * 0.15
		dot(Vector2(head.x - hr * 0.38, eye_y), 1.6 + rng.randf() * 0.6, INK)
		dot(Vector2(head.x + hr * 0.38, eye_y + rng.randf_range(-1, 1)), 1.6 + rng.randf() * 0.6, INK)
		_smile(head + Vector2(0, hr * 0.3), hr * 0.6, hr * 0.4)
		if opts.get("glasses", false):
			loop(Vector2(head.x - hr * 0.38, eye_y), hr * 0.3, hr * 0.26, INK, 2.2)
			loop(Vector2(head.x + hr * 0.38, eye_y), hr * 0.3, hr * 0.26, INK, 2.2)
			stroke([Vector2(head.x - hr * 0.1, eye_y), Vector2(head.x + hr * 0.1, eye_y)], INK, 2.0)
	_hair(head, hr, opts.get("hair", "spiky"), opts.get("hair_col", Color("5a2e10")))
	return {"head": head, "hands": hands, "top": head - Vector2(0, hr)}


func _fingers(hand: Vector2, dir: Vector2, l: float, col: Color) -> void:
	var n := rng.randi_range(5, 6)  # five, usually. sometimes six.
	for k in n:
		var a := dir.angle() + lerpf(-0.9, 0.9, float(k) / (n - 1))
		stroke([hand, hand + Vector2(cos(a), sin(a)) * l * rng.randf_range(0.8, 1.2)], col, 2.0)


func _hair(head: Vector2, hr: float, kind: String, col: Color) -> void:
	match kind:
		"spiky":
			for k in 7:
				var a := lerpf(PI * 1.15, PI * 1.85, k / 6.0)
				var b := head + Vector2(cos(a), sin(a)) * hr
				stroke([b, b + Vector2(cos(a), sin(a)) * hr * rng.randf_range(0.3, 0.6)], col, 2.6)
		"messy":
			var pts := []
			for k in 24:
				var a := lerpf(PI * 1.05, PI * 1.95, k / 23.0)
				pts.append(head + Vector2(cos(a), sin(a)) * hr * (1.05 + 0.25 * (k % 2)))
			stroke(pts, col, 3.0)
			stroke(pts.slice(2, 20), col, 3.0)
		"long":
			for s in [-1.0, 1.0]:
				for k in 4:
					var st := head + Vector2(s * hr * (0.75 + k * 0.08), -hr * 0.6)
					stroke([st, st + Vector2(s * hr * 0.15, hr * (1.4 + k * 0.15))], col, 2.6)
			stroke([head + Vector2(-hr * 0.9, -hr * 0.5), head + Vector2(0, -hr * 1.1), head + Vector2(hr * 0.9, -hr * 0.5)], col, 3.0)
		"pigtails":
			for s in [-1.0, 1.0]:
				var c := head + Vector2(s * hr * 1.3, -hr * 0.3)
				fill_circle(c, hr * 0.4, hr * 0.4, col, 3.0)
				loop(c, hr * 0.4, hr * 0.4, col.darkened(0.3), 2.4)
			stroke([head + Vector2(-hr * 0.8, -hr * 0.6), head + Vector2(0, -hr * 1.08), head + Vector2(hr * 0.8, -hr * 0.6)], col, 3.0)
		"bald":
			for s in [-1.0, 1.0]:  # a few hairs on the sides
				stroke([head + Vector2(s * hr * 0.95, -hr * 0.1), head + Vector2(s * hr * 1.2, -hr * 0.3)], Color("8a8a8a"), 2.2)
		"bow":
			_hair(head, hr, "long", col)
			var b := head + Vector2(hr * 0.5, -hr * 1.0)
			fill_poly(PackedVector2Array([b, b + Vector2(-9, -6), b + Vector2(-9, 6)]), Color("ff1f4f"), 2.5)
			fill_poly(PackedVector2Array([b, b + Vector2(9, -6), b + Vector2(9, 6)]), Color("ff1f4f"), 2.5)


func dog(c: Vector2, l: float, col: Color) -> Vector2:
	fill_circle(c, l * 0.5, l * 0.26, col)
	loop(c, l * 0.5, l * 0.26, col.darkened(0.4), 3.0)
	for k in 4:  # four stick legs, evenly spaced, very straight
		var x := c.x - l * 0.35 + k * l * 0.23
		stroke([Vector2(x, c.y + l * 0.2), Vector2(x + rng.randf_range(-2, 2), c.y + l * 0.55)], INK, 3.0)
	stroke([c + Vector2(-l * 0.48, -l * 0.05), c + Vector2(-l * 0.7, -l * 0.4)], INK, 3.0)  # tail, straight up
	var hd := c + Vector2(l * 0.5, -l * 0.3)
	fill_circle(hd, l * 0.22, l * 0.22, col)
	loop(hd, l * 0.22, l * 0.22, col.darkened(0.4), 3.0)
	for s in [-1.0, 1.0]:  # floppy ears
		stroke([hd + Vector2(s * l * 0.15, -l * 0.15), hd + Vector2(s * l * 0.28, -l * 0.02), hd + Vector2(s * l * 0.2, l * 0.1)], col.darkened(0.4), 3.0)
	dot(hd + Vector2(-l * 0.08, -l * 0.04), 1.6, INK)  # both eyes, even from the side
	dot(hd + Vector2(l * 0.08, -l * 0.04), 1.6, INK)
	_smile(hd + Vector2(0, l * 0.06), l * 0.1, l * 0.06)
	fill_circle(hd + Vector2(l * 0.02, l * 0.16), 3.5, 5.0, Color("ff1f4f"), 2.0)  # tongue
	return hd


func heart(c: Vector2, s: float, col: Color) -> void:
	var pts := []
	for k in 33:
		var t := TAU * k / 32.0
		pts.append(c + Vector2(16 * pow(sin(t), 3), -(13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t))) * s / 16.0)
	fill_poly(PackedVector2Array(pts), col, 3.0)
	stroke(pts, col.darkened(0.25), 2.6)


func bird(c: Vector2, s: float) -> void:
	stroke([c + Vector2(-s, 0), c + Vector2(-s * 0.5, -s * 0.5), c, c + Vector2(s * 0.5, -s * 0.5), c + Vector2(s, 0)], INK, 2.4)


func die(c: Vector2, s: float, dots: int) -> void:
	var r := Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s))
	stroke([r.position, Vector2(r.end.x, r.position.y + 2), r.end, Vector2(r.position.x + 1, r.end.y), r.position], INK, 2.6)
	for k in dots:  # she counts the dots wrong. there are too many.
		dot(r.position + Vector2(s * (0.25 + 0.25 * (k % 3)), s * (0.25 + 0.25 * (k / 3))), 1.6, INK)


# ---------- June's two drawings ----------

## "PIP THE FREND WHO NEVR LEEVS": Pip and the Five. unfinished = the extra figure she never finished.
func pip_and_friends(unfinished := false) -> Image:
	var d = self
	d.sky(30.0)
	d.grass(318.0)
	d.sun(Vector2(438, 40), 26.0)
	d.bird(Vector2(300, 22), 9.0)
	d.bird(Vector2(330, 34), 7.0)
	var red := Color("e8201a")
	d.write("PIP THE FREND", Vector2(18, 44), 22.0, red, "N", 0.02)
	d.write("HOO NEVR LEEVS", Vector2(26, 74), 21.0, red, "NS", 0.04)
	# Pip: the biggest thing on the page, by a lot.
	var pc := Vector2(250, 178)
	d.fill_circle(pc, 80, 76, Color("ff5ea8"), 4.5)
	d.loop(pc, 80, 76, Color("d42a6c"), 3.4)
	d.dot(pc + Vector2(-26, -20), 5.0, INK)
	d.dot(pc + Vector2(24, -22), 4.0, INK)
	d.fill_circle(pc + Vector2(-48, 6), 10, 7, Color("ff1f4f"), 3.0)
	d.fill_circle(pc + Vector2(48, 4), 10, 7, Color("ff1f4f"), 3.0)
	d._smile(pc + Vector2(0, 8), 46, 36)
	d.stroke([pc + Vector2(-78, 20), pc + Vector2(-120, 56)], INK, 3.0)  # Pip has arms in her drawing
	d._fingers(pc + Vector2(-120, 56), Vector2(-1, 1).normalized(), 9.0, INK)
	d.stroke([pc + Vector2(80, 10), pc + Vector2(128, -18)], INK, 3.0)
	d._fingers(pc + Vector2(128, -18), Vector2(1, -0.6).normalized(), 9.0, INK)
	d.write("PIP", Vector2(330, 100), 20.0, INK)
	d.stroke([Vector2(334, 124), Vector2(318, 140), Vector2(312, 134)], INK, 2.4)  # an arrow, so you know which one is Pip
	d.stroke([Vector2(318, 140), Vector2(324, 146)], INK, 2.4)
	# The Five. People, not dice. (They were people.)
	var bo: Dictionary = d.person(Vector2(46, 322), 122.0, {"color": Color("1fae6e"), "hair": "bald", "glasses": true})
	d.stroke([Vector2(70, 240), Vector2(74, 322)], Color("6a3410"), 3.0)  # his cane
	d.write("BO", bo["top"] + Vector2(-14, -30), 19.0, INK)
	var ti: Dictionary = d.person(Vector2(112, 326), 98.0, {"color": Color("ffc61a"), "dress": true, "hair": "pigtails", "hair_col": Color("d9661a")})
	d.write("TILY", ti["top"] + Vector2(-24, -32), 18.0, INK)
	var nib: Dictionary = d.person(Vector2(196, 330), 64.0, {"color": Color("8a52d6"), "hair": "bow", "hair_col": Color("5a2e10"), "arms": "up"})
	d.write("NIB", nib["top"] + Vector2(-20, -26), 17.0, INK, "N")
	d.heart(Vector2(146, 128), 12.0, Color("ff1f4f"))
	d.dog(Vector2(300, 304), 56.0, Color("c8742e"))
	d.write("BISKIT", Vector2(232, 258), 16.0, INK, "S", 0.03)
	d.person(Vector2(404, 324), 156.0, {"color": Color("2f7be8"), "dress": true, "hair": "long", "hair_col": Color("f2a900")})
	d.write("MAGS", Vector2(406, 120), 18.0, INK, "S")
	if unfinished:
		# Off to the side, in a different crayon, pressed lightly. One arm. The head doesn't close. "?"
		var u: Dictionary = d.person(Vector2(460, 320), 84.0, {"line": Color("5f86e8"), "unfinished": true, "arms": "one", "p": 0.5, "w": 2.4, "hair": "none"})
		d.write("?", u["top"] + Vector2(-6, -26), 18.0, Color("5f86e8"))
	return d.im


## The Christmas present: "for dad. you can play too." Dad, June and Pip at a table, two chairs.
func for_dad() -> Image:
	var d = self
	d.sun(Vector2(40, 38), 22.0)  # a sun, indoors. of course.
	var red := Color("e8201a")
	d.write("FOR DAD", Vector2(150, 18), 26.0, red, "", 0.01)
	d.heart(Vector2(352, 34), 13.0, Color("ff1f4f"))
	d.heart(Vector2(384, 52), 8.0, Color("ff1f4f"))
	var brown := Color("7a3e12")
	d.stroke([Vector2(0, 320), Vector2(W, 318)], brown, 3.0)  # the floor
	# The table, flat, with everything floating on top of it.
	var tb := PackedVector2Array([Vector2(130, 232), Vector2(352, 228), Vector2(354, 246), Vector2(128, 250)])
	d.fill_poly(tb, Color("c46a22"), 4.0)
	d.stroke([Vector2(130, 232), Vector2(352, 228), Vector2(354, 246), Vector2(128, 250), Vector2(130, 232)], brown, 3.0)
	for x in [146.0, 336.0]:
		d.stroke([Vector2(x, 248), Vector2(x + 2, 320)], brown, 3.0)
	# Two chairs: an "h" each.
	for c in [[Vector2(66, 320), 1.0], [Vector2(416, 320), -1.0]]:
		var b: Vector2 = c[0]
		var s: float = c[1]
		d.stroke([b + Vector2(-s * 22, 0), b + Vector2(-s * 22, -120)], Color("2f9a2f"), 3.4)
		d.stroke([b + Vector2(-s * 22, -50), b + Vector2(s * 22, -50), b + Vector2(s * 22, 0)], Color("2f9a2f"), 3.4)
	# Dad: tall, glasses, messy hair. She drew him smiling.
	var dad: Dictionary = d.person(Vector2(88, 322), 178.0, {"color": Color("2a46b0"), "hair": "messy", "hair_col": Color("241410"), "glasses": true, "reach": 64.0})
	d.write("DAD", dad["top"] + Vector2(-22, -28), 18.0, INK)
	# June: smaller, pink dress, a bow.
	var me: Dictionary = d.person(Vector2(396, 322), 112.0, {"color": Color("ff5ea8"), "dress": true, "hair": "bow", "hair_col": Color("5a2e10"), "reach": 50.0})
	d.write("ME", me["top"] + Vector2(-12, -28), 18.0, INK)
	# Pip, sitting on the table, nearly as big as she is.
	var pc := Vector2(240, 190)
	d.fill_circle(pc, 36, 34, Color("ff5ea8"), 4.0)
	d.loop(pc, 36, 34, Color("d42a6c"), 3.0)
	d.dot(pc + Vector2(-12, -8), 3.0, INK)
	d.dot(pc + Vector2(11, -9), 3.0, INK)
	d._smile(pc + Vector2(0, 4), 20, 15)
	d.write("PIP", pc + Vector2(-18, -66), 16.0, INK)
	d.die(Vector2(176, 214), 22.0, 7)  # seven dots. a die doesn't have seven.
	d.die(Vector2(306, 212), 20.0, 3)
	d.write("U CAN PLAY TOO", Vector2(70, 330), 18.0, red, "N", -0.01)
	d.write("-JUNE", Vector2(330, 330), 19.0, Color("5a2e10"), "N", 0.03)
	return d.im
