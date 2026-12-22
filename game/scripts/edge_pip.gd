extends Control
## Draw in a 56-unit square. Only the transparent viewport clips the body.
const Art := preload("res://scripts/art.gd")
var faces := {}
var cache := {}
var custom := false
var late := false
var edge := 1
var variant_id := 0
var elapsed := 0.0
var retreat := -1.0
var look := Vector2.ZERO
var center := Vector2.ZERO
var normal := Vector2.LEFT

## Pip's own hands (pip_morph._paw), hooked over the edge of the screen. Without them: two small drawn paws.
const PawPose := preload("res://scripts/paw_pose.gd")
var hands: Array[TextureRect] = []
var fingers := []
var clock := 0.
var tops := PackedFloat32Array()   # where the drawing of the hand begins in each of its columns

func setup(textures: Dictionary, changed: bool, eerie: bool, side: int, visit: int, hand: Texture2D = null, smooth := false) -> void:
	for h in hands: h.queue_free()
	hands.clear()
	fingers.clear()
	if hand:
		var im := hand.get_image()
		tops.clear()
		for i in 25:
			var y := 0
			while y < im.get_height() and im.get_pixel(int((i+.5)/25.*im.get_width()), y).a < .5: y += 1
			tops.append(y/float(im.get_height()))
		for k in 2:
			var h := TextureRect.new()
			h.texture = hand
			h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			h.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if smooth else CanvasItem.TEXTURE_FILTER_NEAREST
			h.flip_h = k == 0 if side == 0 else (k == 0) == (side < 0)
			add_child(h)
			hands.append(h)
			var f := PawPose.new()
			f.dress(h, false)
			fingers.append(f)
	faces = textures
	custom = changed
	late = eerie
	edge = side
	variant_id = visit % 3
	normal = Vector2.UP if edge == 0 else Vector2(-edge, 0)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	elapsed = 0.0
	retreat = -1.0
	look = normal
	advance(0.0, Vector2.ZERO)

func advance(dt: float, cursor: Vector2) -> void:
	elapsed += dt
	if retreat >= 0.0:
		retreat += dt
	var reach := 0.44 * smoothstep(0.18, 0.92, elapsed)
	reach += 0.56 * smoothstep(1.14, 1.78, elapsed)
	if variant_id == 1:
		reach -= 0.27 * sin(PI * smoothstep(2.14, 3.22, elapsed))
	var depth := lerpf(-19.0, 9.5, reach) + 0.62 * sin(elapsed * 3.0)
	depth -= 32.0 * smoothstep(0.0, 0.34, retreat)
	center = Vector2.ONE * 28.0 + normal * (depth - 28.0)
	var aim := (cursor - center).normalized()
	look = look.lerp(aim, 1.0 - exp(-6.5 * dt))
	clock = dt
	_place_hands()
	queue_redraw()

func _face() -> Texture2D:
	var expr := "normal"
	if retreat >= 0.0:
		expr = "worried" if not late else "happy"
	elif absf(elapsed - 1.93) < 0.075 or (not late and absf(elapsed - 4.22) < 0.07):
		expr = "blink"
	elif elapsed > 3.4:
		expr = "blank" if late else ("happy" if variant_id == 0 else "worried")
	if custom:
		return faces.get(expr, faces.normal)
	var shift := Vector2i(roundi(look.x * 2.0), roundi(look.y))
	var key := Vector3i(shift.x, shift.y, ["normal", "happy", "blink", "worried", "blank"].find(expr))
	if not cache.has(key):
		cache[key] = Art.pip(expr, shift)
	return cache[key]

## The fingers come over the edge one hand after the other, feel for a hold, and take Pip's weight.
func _place_hands() -> void:
	var unit := size.x / 56.0
	for k in hands.size():
		var h := hands[k]
		var late_by := 0. if k == 0 else .29
		var out := smoothstep(late_by, late_by+.30, elapsed)-smoothstep(.16+late_by*.35, .44+late_by*.35, retreat)
		var pull := smoothstep(.75, 1.7, elapsed)               # hauling itself up: the hands sink a little and the fingers dig in
		h.size = Vector2.ONE*25.*unit
		h.pivot_offset = h.size*Vector2(.47 if not h.flip_h else .53, .52)
		var at := Vector2.ONE*28.+normal*(-41.+out*14.5-pull*1.2)+Vector2(absf(normal.y), absf(normal.x))*(-1. if k == 0 else 1.)*17.5
		h.position = at*unit-h.pivot_offset
		h.rotation = normal.angle()+PI*.5+(-1. if k == 0 else 1.)*(-.16 if edge != 0 else .16)*(1. if edge >= 0 else -1.)
		fingers[k].frame(clock, "open" if out < .8 or retreat >= 0. else "hook")

## The outline of everything that shows, from the edge of the screen in: one shape for the window itself (outside.gd), so nothing but
## Pip is ever on the screen, whether or not the graphics driver can make a window see-through.
func outline() -> PackedVector2Array:
	var unit := size.x/56.
	var across := Vector2(absf(normal.y), absf(normal.x))
	var foot := Vector2.ONE*28.-normal*28.-across*28.
	var low := (center-Vector2.ONE*28.).dot(across)+28.
	var deep := (center-foot).dot(normal)
	var pts := PackedVector2Array([foot*unit])
	for i in 113:
		var x := i*.5
		var d := 0.
		var a := absf(x-low)
		if a < 16.9: d = maxf(d, deep+sqrt(16.9*16.9-a*a))
		for h in hands:
			# How far in the fingers reach here, turned with the hand.
			var mid := (h.position+h.pivot_offset)/unit
			var back := Transform2D(h.rotation, Vector2.ZERO).affine_inverse()
			var c := (back*(across*(x-(mid-foot).dot(across)))).x/25.
			var col := int((c+h.pivot_offset.x/h.size.x)*25.)
			if h.flip_h: col = 24-col
			var top := 1.
			for n in [-1, 0, 1]:
				if col+n >= 0 and col+n < 25: top = minf(top, tops[col+n])
			if top < .95: d = maxf(d, (mid-foot).dot(normal)+(.52-top)*25.+.8)
		if hands.is_empty() and absf(a-14.) < 6.: d = maxf(d, 9.)
		pts.append((foot+across*x+normal*clampf(d, 0., 56.))*unit)
	pts.append((foot+across*56.)*unit)
	return pts

func _draw() -> void:
	var unit := size.x / 56.0
	var lean := -edge * (0.29 + 0.12 * sin(elapsed * 1.9)) + look.x * 0.10
	draw_set_transform(center * unit, lean, Vector2.ONE * unit)
	draw_texture_rect(_face(), Rect2(-17, -17, 34, 34), false)
	if not hands.is_empty(): return
	for sign_y in [-1, 1]:
		var delay := 0.0 if sign_y < 0 else 0.29
		var grip := smoothstep(delay, delay + 0.27, elapsed)
		grip -= smoothstep(0.18 + delay * 0.35, 0.42 + delay * 0.35, retreat)
		var pos := Vector2.ONE * 28.0 + normal * (-34.0 + grip * 9.0)
		pos += Vector2(absf(normal.y), absf(normal.x)) * sign_y * 14.0
		draw_set_transform((pos * unit).round(), normal.angle(), Vector2.ONE * unit)
		draw_rect(Rect2(-6,-4,10,8), Color("503047"))
		draw_rect(Rect2(-6,-5,8,10), Color("503047"))
		draw_rect(Rect2(-6,-3,11,6), Color("503047"))
		draw_rect(Rect2(-6,-3,10,6), Color("e285ac"))
		draw_rect(Rect2(-6,-4,8,8), Color("ffaecb"))
		draw_rect(Rect2(1,-3,2,5), Color("ffcede"))
		for y in [-2,1]:
			draw_rect(Rect2(0,y,4,1), Color("b85e86"))
