extends Node3D
## Something lies against the rope near the bottom. Most of it is dark hide; then a lid draws
## back, and the pupil alone is as tall as the diver (2 m; the whole eye is 7 m across). It
## follows him, closes down when the torch is on it, opens wide in the dark, and blinks.
## Local -X faces the rope.
const PUPIL := 1.                # radius in metres when relaxed
var ball := MeshInstance3D.new()
var lids := MeshInstance3D.new()
var skin := ShaderMaterial.new()
var iris := ShaderMaterial.new()
var open := 0.
var look := Vector2.ZERO
var pupil := PUPIL
var blink := 0.
var next_blink := 6.
var opened := false
var t := 0.

func _init():
	var orb := SphereMesh.new()
	orb.radius = 4.
	orb.height = 8.
	orb.radial_segments = 96
	orb.rings = 48
	ball.mesh = orb
	iris.shader = preload("res://scripts/rooms/dive/eye_ball.gdshader")
	ball.material_override = iris
	add_child(ball)
	# The hide round it: a ring grid from the lid edge (v = 0) round to the back of the body.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 160
	var rows := 90
	for k in rows+1:
		for j in seg+1:
			st.set_uv(Vector2(float(j)/seg, float(k)/rows))
			st.add_vertex(Vector3(float(j)/seg, float(k)/rows, 0))
	for k in rows:
		for j in seg:
			var a := k*(seg+1)+j
			for i in [a, a+1, a+seg+1, a+1, a+seg+2, a+seg+1]: st.add_index(i)
	lids.mesh = st.commit()
	lids.custom_aabb = AABB(Vector3(-8,-24,-28), Vector3(48,48,56))
	skin.shader = preload("res://scripts/rooms/dive/eye_hide.gdshader")
	skin.set_shader_parameter("relief", preload("res://assets/dive/stone_nor.jpg"))
	skin.set_shader_parameter("grain", preload("res://assets/dive/stone_diff.jpg"))
	skin.set_shader_parameter("crust_noise", preload("res://scripts/rooms/dive/crust.gd").noise())
	lids.material_override = skin
	add_child(lids)
	var solid := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = 15.
	shape.position.x = 10.8
	solid.add_child(shape)
	add_child(solid)

## Returns true on the frame the lid first starts to move.
func watch(diver: Vector3, lit: bool, dt: float) -> bool:
	t += dt
	var local := to_local(diver)
	var near := local.length()
	var first := false
	if not opened and near < 25.:
		opened = true
		first = true
	var want := 1. if opened and near < 46. else 0.
	open = move_toward(open, want, dt*(.34 if want > open else .5))
	next_blink -= dt
	if next_blink <= 0.:
		next_blink = 5.+fmod(t*7.7, 6.)
		blink = 1.
	blink = move_toward(blink, 0., dt*1.5)
	skin.set_shader_parameter("open", smoothstep(0.,1.,open)*(1.-sin(PI*blink)*.97))
	var dir := local.normalized()
	var aim := (Vector2(dir.z, dir.y)*1.5).limit_length(1.1)
	# It does not glide: it holds, then flicks to where he has gone.
	if aim.distance_to(look) > .10: look = look.lerp(aim, 1.-exp(-dt*9.))
	iris.set_shader_parameter("look", look)
	pupil = lerpf(pupil, PUPIL*(.82 if lit else 1.28)+.03*sin(t*1.7), 1.-exp(-dt*2.2))
	iris.set_shader_parameter("pupil", pupil)
	return first
