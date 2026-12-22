extends Node2D
## One of Pip's hands: a real one with every finger (tools/long_hand.py pip, moved by rooms/hands.gd), lit and drawn into the flat table.
## It ends at the wrist, rounded off. The user asked for no arm on 2026-12-22: the hands look more natural without one.
## Whoever moves the hand still moves an ordinary TextureRect (pip_morph._fit_paw): follow() reads where it is, how it is turned and,
## from paw_pose.gd, how the fingers are, hides that drawing and shows this hand there instead.
## Looks: 0 pixels like Pip, 1 finer pixels, 2 smooth and pink, 3 skin, still pink, 4 a person's.
## `upper` is an empty node that keeps the hand's place behind Pip for the callers that sort it.
## What a hand can say about itself, as meta: "tip" where the first fingertip must be, exactly. "tilt" how the hand leans out of the
## picture (radians: fingers away, thumb side away). "shade" how far away its shadow falls.
const Hand := preload("res://scripts/rooms/hands.gd")
const ARM := preload("res://assets/pip/arm.glb")
const SKIN := preload("res://scripts/pip_skin.gdshader")
const FLAT := preload("res://scripts/pip_limb.gdshader")
const LONG := .197                # wrist to the tip of the middle finger, in the model
const PINCH := [.50, .42, .62, .74, .80, .0]
const TEXEL := [1., .62, .36, .34, .34]
const STEPS := [80., 128., 200., 300., 420., 640., 1000.]
var upper := Node2D.new()
var elbow := Vector2.ZERO
var tip := Vector2.ZERO           # of the first finger, on the table
var tips := PackedVector2Array()  # how far every finger reaches as you see it, bent or not, thumb first
var view: SubViewport
var eye: Camera3D
var hands := {}                   # which hand -> the model
var skin: ShaderMaterial
var look := -1
var rect := Rect2()
var shade := Vector2(1.5, 2.5)
var was := Vector2.INF
var drift := Vector2.ZERO
var paint := ShaderMaterial.new()

func _exit_tree() -> void:
	if is_instance_valid(upper): upper.queue_free()

func _ready() -> void:
	paint.shader = FLAT
	material = paint
	view = SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(view)
	eye = Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.position.z = 2.
	eye.near = .05
	eye.far = 4.
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color(0, 0, 0, 0)
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("d9d3dc")
	air.ambient_light_energy = .62
	eye.environment = air
	view.add_child(eye)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-.85, -.55, 0)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 4.
	view.add_child(sun)
	skin = ShaderMaterial.new()
	skin.shader = SKIN
	visibility_changed.connect(func(): if not is_visible_in_tree(): view.render_target_update_mode = SubViewport.UPDATE_DISABLED)

func _hand(which: int) -> Node3D:
	for k in hands: hands[k].visible = k == which
	if not hands.has(which):
		var h := Hand.new()
		h.scene = ARM
		h.make(which)
		for part in h.model.find_children("*", "MeshInstance3D", true, false):
			part.material_override = skin
			part.lod_bias = 2.
		view.add_child(h)
		hands[which] = h
	return hands[which]

## Where the drawing's wrist is: middle, half its width, which way the arm leaves it.
static func wrist_of(grip: bool, palm: bool) -> Array:
	if grip: return [Vector2(.875, .385), .132, Vector2(1., .05)]
	return [Vector2(.548 if palm else .434, .885), .139, Vector2(0., 1.)]

## side: -1 left, 1 right.
func follow(paw: TextureRect, shoulder: Vector2, side: float, grip: bool, palm: bool) -> void:
	paw.self_modulate.a = 0.
	if view == null or not is_visible_in_tree(): return
	var level: int = clampi(int(paw.get_meta("level", 0)), 0, 4)
	if level != look:
		look = level
		skin.set_shader_parameter("look", level)
		paint.set_shader_parameter("pixels", level < 2)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if level < 2 else CanvasItem.TEXTURE_FILTER_LINEAR
	var h := _hand(1 if paw.flip_h else -1)
	var w := wrist_of(grip, palm)
	var at: Vector2 = w[0]
	var way: Vector2 = w[2]
	if paw.flip_h:
		at.x = 1.-at.x
		way.x = -way.x
	var turn := paw.get_transform()
	var wrist: Vector2 = turn*(at*paw.size)
	way = turn.basis_xform(way).normalized()
	var big := .5*(paw.scale.x+paw.scale.y)*paw.size.y*(.82 if not grip else .92)
	var u := LONG/maxf(big, 1.)                                  # metres in one point of the table
	# The fingers
	var fingers = paw.get_meta("fingers") if paw.has_meta("fingers") else null
	var c: Array = PINCH if grip or fingers == null else fingers.living()
	h.articulate(Vector4(c[1], c[2], c[3], c[4])*.92+Vector4.ONE*.05, c[0]*.9, c[5]/.12+.25)
	# A hand that is moved quickly is left behind a little: it leans the other way
	if was == Vector2.INF: was = wrist
	drift = drift.lerp((wrist-was).limit_length(14.), .25)
	was = wrist
	var tilt: Vector2 = paw.get_meta("tilt", Vector2(.16, .0))
	tilt += Vector2(clampf(-drift.y*.045, -.35, .35), clampf(drift.x*.045, -.35, .35))
	if grip: tilt += Vector2(.25, -.75*(1. if paw.flip_h else -1.))
	var toward := -way
	var basis3 := Basis(Vector3.BACK, -atan2(toward.x, -toward.y))*Basis(Vector3.RIGHT, -tilt.x)*Basis(Vector3.UP, tilt.y)
	basis3 = basis3*(Basis(Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN) if palm and not grip else Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN))
	# Everything is laid out round the wrist first, then the picture is put where it belongs
	var hand_bone: Transform3D = h.model.transform*h._above(h.bones)*h._rest("hand")
	var place := Transform3D(basis3, -(basis3*hand_bone.origin))
	if grip or paw.has_meta("tip"):
		var now := place*_end(h, "index", hand_bone)
		var p := Vector2(now.x, -now.y)/u
		if paw.has_meta("tip"):
			wrist = paw.get_meta("tip")-p
		else:
			var th := place*_end(h, "thumb", hand_bone)
			wrist = turn*paw.pivot_offset-(p+Vector2(th.x, -th.y)/u)*.5
	# The forearm carries straight on from the hand, so the wrist ends the way it points
	h.reach(place, basis3*Vector3(0., 0., h.fore+h.upper-.01), Vector3.DOWN)
	elbow = wrist+(shoulder-wrist).normalized()*h.fore/u       # where it would be, for whoever lines the hand up with it
	var end := place*_end(h, "index", hand_bone)
	tip = wrist+Vector2(end.x, -end.y)/u
	tips.resize(5)
	for i in 5:
		var name_: String = ["thumb", "index", "middle", "ring", "little"][i]
		var one := place*_end(h, name_, hand_bone)
		tips[i] = wrist+Vector2(one.x, -one.y)/u
		if i > 0:
			for k in ["1", "2"]:
				var joint: Vector3 = place*(h.model.transform*h._above(h.bones)*h.bones.get_bone_global_pose(h.bones.find_bone(name_+k)).origin)
				var p := wrist+Vector2(joint.x, -joint.y)/u
				if p.dot(toward) > tips[i].dot(toward): tips[i] = p
			tips[i] += toward*.007/u
	# How much of the table is in the picture
	var middle := wrist+toward*big*.42
	var need := big*2.1
	var size := 640.
	for s in STEPS:
		if s >= need:
			size = s
			break
	var texel: float = maxf(TEXEL[look]*(1. if look > 1 else maxf(1., big/34.)), size/1100.)
	var many := int(ceilf(size/texel/2.))*2
	size = many*texel
	var corner := middle-Vector2.ONE*size*.5
	if look < 2: corner = (corner/texel).round()*texel
	rect = Rect2(corner, Vector2.ONE*size)
	if view.size.x != many: view.size = Vector2i(many, many)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	eye.size = size*u
	h.position = place.origin+Vector3((wrist.x-rect.get_center().x)*u, -(wrist.y-rect.get_center().y)*u, 0.)
	skin.set_shader_parameter("puff", [.0062, .0036, .0016, .0, .0][look])
	shade = paw.get_meta("shade", Vector2(1.5, 2.5))
	paint.set_shader_parameter("wrist", (wrist-rect.position)/rect.size)
	paint.set_shader_parameter("toward", toward)
	paint.set_shader_parameter("big", big/rect.size.x)
	paint.set_shader_parameter("shift", shade/rect.size)
	paint.set_shader_parameter("soft", clampf(shade.length()*.35, .8, 5.)/rect.size.x)
	queue_redraw()

## The end of a finger, in the palm's own space.
func _end(h: Node3D, finger: String, _hand_bone: Transform3D) -> Vector3:
	var t: Transform3D = h.bones.get_bone_global_pose(h.bones.find_bone(finger+"2"))
	return h.model.transform*h._above(h.bones)*(t.origin+t.basis.y.normalized()*.0235)

func _draw() -> void:
	if view == null or rect.size.x < 1.: return
	var tex := view.get_texture()
	if shade != Vector2.ZERO: draw_texture_rect(tex, Rect2(rect.position+shade, rect.size), false, Color(0, 0, 0, .26))
	draw_texture_rect(tex, rect, false)
