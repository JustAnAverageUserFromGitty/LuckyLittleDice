extends Node2D
## The tissue Pip wipes with, and what it leaves behind (round_wipe.gd). Every bit of the tissue's back edge picks up the blood it goes over and
## drags it along the way the hand really went, thinner and thinner. The next pass takes most of that off again and smears the rest.
## The film lives in a picture of its own that is emptied once and then only wiped. Emptied means drawn empty: until the card has done that
## it holds whatever was in that memory before (the user had an hour of old pictures all over the screen, 24 December). Nothing here needs a renderer to run.
const SIZE := Vector2i(1280, 720)
const HALF := 35.                  # half as wide as the tissue
const TISSUE := preload("res://scripts/tissue.gdshader")
var view := SubViewport.new()
var sweep := Node2D.new()          # takes away
var brush := Node2D.new()          # leaves behind
var film := TextureRect.new()
var tissue := Node2D.new()
var over := Node2D.new()           # the paper that comes up between the fingers. The caller puts it above the hand
var heap := 0.                     # what it pushes along in front of it
var hairs := []                    # [how far across, how much it leaves, what it carries, where it was]
var lines := []                    # this frame's strokes
var stains := PackedVector3Array()
var swept := []
var at := Vector2.INF
var way := Vector2.RIGHT
var fresh := true                  # nothing has been drawn yet, so it is not empty yet
var thin := 1.                     # how much it leaves behind. Less with every clean side of the paper
var took := 0.                     # everything it picked up, for the tests
var crumple := 0.
var crumple_to := 0.
var pull := Vector2.ZERO
var also := []                     # somebody else wipes here too: [from, to, how wide]

func _ready() -> void:
	view.size = SIZE
	view.size_2d_override = Vector2i(640, 360)
	view.size_2d_override_stretch = true
	view.transparent_bg = true
	view.disable_3d = true
	view.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	RenderingServer.frame_post_draw.connect(_emptied)
	film.hide()
	var off := ShaderMaterial.new()
	off.shader = Shader.new()
	off.shader.code = "shader_type canvas_item;render_mode blend_mul;uniform float keep=1.;void fragment(){COLOR=vec4(keep);}"
	sweep.material = off
	sweep.draw.connect(func():
		for q in swept:
			sweep.draw_line(q[0], q[1], Color.WHITE, q[2]*1.7)
			sweep.draw_circle(q[1], q[2], Color.WHITE))
	brush.draw.connect(func():
		for q in lines: brush.draw_line(q[0], q[1], q[2], q[3]))
	view.add_child(sweep)
	view.add_child(brush)
	film.texture = view.get_texture()
	film.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	film.size = Vector2(640, 360)
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	film.material = ShaderMaterial.new()
	film.material.shader = preload("res://scripts/smear_film.gdshader")
	add_child(film)
	tissue.material = ShaderMaterial.new()
	tissue.material.shader = TISSUE
	tissue.draw.connect(func(): tissue.draw_rect(Rect2(-60, -60, 120, 120), Color.WHITE))
	add_child(tissue)
	over.material = ShaderMaterial.new()
	over.material.shader = TISSUE
	over.material.set_shader_parameter("front", true)
	over.draw.connect(func(): over.draw_rect(Rect2(-60, -60, 120, 120), Color.WHITE))
	for i in 8: stains.append(Vector3.ZERO)
	for i in 60: hairs.append([clampf(-1.+2.*(i+randf_range(-.5, .5))/59., -1., 1.), pow(randf(), 1.5), 0., Vector2.INF])

func _emptied() -> void:
	if not is_inside_tree() or view.render_target_clear_mode != SubViewport.CLEAR_MODE_ONCE: return
	fresh = false
	film.show()
	RenderingServer.frame_post_draw.disconnect(_emptied)

func seen(k: float) -> void: film.material.set_shader_parameter("seen", k)

## to: the middle of the tissue. dirt: how much blood there is under a point. bare: only the hand, which moves it about more than it takes.
func wipe(to: Vector2, pressure: float, dt: float, dirt: Callable, bare: bool) -> void:
	lines = []
	swept = []
	if at == Vector2.INF: at = to
	var go := to-at
	var far := go.length()
	if far > 1.2 and way.dot(go/far) < -.25 and heap > .06 and pressure > .2:
		# It turns round, and what it was pushing stays there in a crescent
		var last := Vector2.INF
		for k in 13:
			var a := -1.25+2.5*k/12.
			var p: Vector2 = at+way.rotated(a)*(HALF if not bare else 22.)*(.93+.05*sin(k*1.9+at.x))
			if last != Vector2.INF: lines.append([last, p, Color(1, 1, 1, minf(.75, heap*(.35+.65*cos(a)))), 2.2+3.4*heap*cos(a)*(.7+.3*sin(k*2.7))])
			last = p
		heap *= .35
	if far > .4: way = way.lerp(go/far, 1.-exp(-far*.16)).normalized()
	if way == Vector2.ZERO: way = Vector2.RIGHT
	pull = pull.lerp((go/maxf(dt, .004)).limit_length(460.), 1.-exp(-dt*10.))
	var wide := 24. if bare else HALF
	var down := pressure > .18 and far < 90.
	var side := way.orthogonal()
	for i in hairs.size():
		var h: Array = hairs[i]
		var a: float = h[0]
		if bare: a = [-.8, -.3, .22, .72][i%4]+(i/4)*.017           # four fingers
		var edge := sqrt(maxf(.05, 1.-a*a*.85))
		var p: Vector2 = to-way*wide*edge*(.80 if not bare else .2)+side*a*wide
		if down:
			var got: float = maxf(dirt.call(to+way*wide*edge*.7+side*a*wide), dirt.call(to+side*a*wide))
			var room: float = 1.-h[2]
			h[2] += room*got*minf(1., .05+far*.022)
			took += room*got*far*.004
			heap = minf(1., heap+got*far*.00012)
			if h[2] > .05 and stains[i%8].z < .95:
				var s: Vector3 = stains[i%8]
				if s == Vector3.ZERO: s = Vector3(a*26., -edge*18.+randf_range(-8., 14.), 0.)
				s.z = minf(.95, s.z+h[2]*far*.0004)
				stains[i%8] = s
			if h[3] != Vector2.INF and far > .3 and p.distance_to(h[3]) < 26.+far*1.5:
				# Heavy where the stroke begins, broken up where it runs dry
				var skip := .5+.5*sin(p.x*.05*(1.+a)+p.y*.07+i*2.3)
				var rim := 1.+.8*smoothstep(.84, 1., absf(a))                # pushed out to both sides
				var much: float = thin*h[2]*(.10+.90*h[1])*(.45+.55*pressure)*lerpf(skip, 1., h[2])*rim
				if i%6 == 1 and h[2] > .04: lines.push_front([h[3], p, Color(1, 1, 1, thin*minf(.12, h[2]*.14)), 15. if not bare else 10.])   # the thin film under all of it
				if much > .015: lines.append([h[3], p, Color(1, 1, 1, minf(.85, much)), lerpf(.9, 3.4, h[1]*h[2])*(1.5 if bare else 1.)])
			h[2] *= exp(-far/(190. if bare else 105.))
		h[3] = p if down else Vector2.INF
	if down:
		swept.append([at, to, wide*.92])
		if also.size() > 0: swept.append(also)
		sweep.material.set_shader_parameter("keep", exp(-pressure*(dt*2.2+far*(.009 if bare else .026))))
	also = []
	heap *= exp(-far/420.)
	at = to
	sweep.queue_redraw()
	brush.queue_redraw()
	view.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE if fresh else SubViewport.CLEAR_MODE_NEVER
	view.render_target_update_mode = SubViewport.UPDATE_ONCE

## It is bunched up in another way every time it is put down again, with a cleaner side out.
func fold_again() -> void:
	crumple_to += randf_range(.5, 1.1)
	for h in hairs: h[2] *= .30
	for i in stains.size(): stains[i].z *= .62

## tips: where the five fingertips are, thumb first. They dig in, and the paper comes up round them.
func place(where: Vector2, turn: float, pressure: float, dt: float, tips := PackedVector2Array(), toward := Vector2.UP) -> void:
	crumple = lerpf(crumple, crumple_to, 1.-exp(-dt*9.))
	var own := PackedVector2Array()
	for q in tips: own.append((q-where).rotated(-turn))
	while own.size() < 5: own.append(Vector2(500, 500))
	over.visible = tissue.visible and not tips.is_empty()
	for n in [tissue, over]:
		n.position = where
		n.rotation = turn
		var skin: ShaderMaterial = n.material
		skin.set_shader_parameter("crumple", crumple)
		skin.set_shader_parameter("pressed", pressure)
		skin.set_shader_parameter("pull", pull.rotated(-turn)/460.)
		skin.set_shader_parameter("stains", stains)
		skin.set_shader_parameter("tips", own)
		skin.set_shader_parameter("toward", toward.rotated(-turn))
