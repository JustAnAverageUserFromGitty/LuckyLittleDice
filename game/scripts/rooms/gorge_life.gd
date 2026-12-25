extends RefCounted
## What moves over the gorge (F013): birds far below his boots, and the air he falls through.
##   rush(speed)   0 nothing. Else how many metres a second he falls: specks and rags of cloud that stay where they are while he goes past them.
## Moving past things that stand still, at the edges of what one sees, is what makes a body believe that it is the one that moves (vection).
var birds:MultiMeshInstance3D
var air:MultiMeshInstance3D
var air_mat:=ShaderMaterial.new()
var bird_mats:=[]

func _init(view:Node):
	var odds:=RandomNumberGenerator.new()
	odds.seed=8
	# [how many, how big, from, to (height), how wide they circle, metres a second, how much they glide]
	for q in [[70,.80,-11.,-95.,[6.,22.],9.,.35],[7,2.0,-30.,-110.,[16.,40.],8.,.93]]:
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_custom_data=true
		mm.mesh=_bird()
		mm.instance_count=q[0]
		var flock:=Vector3.ZERO
		for i in q[0]:
			if i%7==0:flock=Vector3(odds.randf_range(-17.,17.),odds.randf_range(q[3],q[2]),odds.randf_range(-165.,-12.))
			mm.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*q[1]*odds.randf_range(.85,1.15)),flock+Vector3(odds.randf_range(-7.,7.),odds.randf_range(-4.,4.),odds.randf_range(-7.,7.))))
			var r:float=odds.randf_range(q[4][0],q[4][1])
			mm.set_instance_custom_data(i,Color(r,q[5]/r*(1. if i%14<7 else -1.)*odds.randf_range(.9,1.1),odds.randf()*TAU,q[6]))
		var m:=ShaderMaterial.new()
		m.shader=preload("res://scripts/rooms/gorge_bird.gdshader")
		bird_mats.append(m)
		var n:=MultiMeshInstance3D.new()
		n.multimesh=mm
		n.material_override=m
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb=AABB(Vector3(-90,-240,-240),Vector3(180,250,300))
		view.add_child(n)
	var quad:=QuadMesh.new()
	quad.size=Vector2(1,1)
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=quad
	mm.instance_count=760
	for i in 760:
		mm.set_instance_transform(i,Transform3D.IDENTITY)
		mm.set_instance_custom_data(i,Color(odds.randf(),odds.randf(),odds.randf(),1. if i>=700 else 0.))
	air_mat.shader=preload("res://scripts/rooms/gorge_rush.gdshader")
	air=MultiMeshInstance3D.new()
	air.multimesh=mm
	air.material_override=air_mat
	air.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	air.custom_aabb=AABB(Vector3(-400,-900,-400),Vector3(800,1000,800))
	view.add_child(air)
	air.hide()

func rush(speed:float):
	air.visible=speed>.5
	air_mat.set_shader_parameter("speed",speed)

## Seen from above: a body, a tail, two wings in two parts each. UV.x: how far out along the wing. It flies along -z.
func _bird()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri:=func(a:Vector3,b:Vector3,c:Vector3,u:Vector3):
		for q in [[a,u.x],[b,u.y],[c,u.z]]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(q[1],0))
			st.add_vertex(q[0])
	tri.call(Vector3(0,0,-.30),Vector3(.055,0,-.08),Vector3(-.055,0,-.08),Vector3.ZERO)
	tri.call(Vector3(-.055,0,-.08),Vector3(.055,0,-.08),Vector3(0,0,.30),Vector3.ZERO)
	tri.call(Vector3(0,0,.16),Vector3(.085,0,.38),Vector3(-.085,0,.38),Vector3.ZERO)
	for s in [-1.,1.]:
		tri.call(Vector3(0,0,-.14),Vector3(s*.30,0,-.19),Vector3(0,0,.08),Vector3(0,.5,0))
		tri.call(Vector3(0,0,.08),Vector3(s*.30,0,-.19),Vector3(s*.29,0,.04),Vector3(0,.5,.5))
		tri.call(Vector3(s*.30,0,-.19),Vector3(s*.66,0,.05),Vector3(s*.29,0,.04),Vector3(.5,1,.5))
	return st.commit()
