extends RefCounted
## Long grass that goes with him: meadow.gdshader puts every tuft of one patch where he needs it. `bare`: Rect2 in x and z where none grows.
var mat:=ShaderMaterial.new()
var n:MultiMeshInstance3D

func _init(to:Node,bare:Array,tall:=.27,tufts:=12000,span:=16.):
	var r:=RandomNumberGenerator.new()
	r.seed=17
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 6:
		var a:=r.randf()*TAU
		var o:=Vector3(r.randfn(0.,.045),0,r.randfn(0.,.045))
		var way:=Vector3(cos(a),0,sin(a))
		var side:=way.cross(Vector3.UP).rotated(Vector3.UP,r.randf_range(-.6,.6))*r.randf_range(.0042,.0072)
		var h:=tall*r.randf_range(.45,1.15)
		var bend:=r.randf_range(.10,.55)
		var p:=[]
		for u in [0.,.45,.78]:p.append([o+way*h*bend*u*u+Vector3(0,h*u*(1.-.12*bend*u),0),side*(1.-.55*u),u])
		for i in 2:
			for q in [[i,-1],[i,1],[i+1,1],[i,-1],[i+1,1],[i+1,-1]]:_v(st,p[q[0]][0]+p[q[0]][1]*q[1],p[q[0]][2])
		_v(st,p[2][0]-p[2][1],p[2][2])
		_v(st,p[2][0]+p[2][1],p[2][2])
		_v(st,o+way*h*bend+Vector3(0,h*(1.-.12*bend),0),1.)
	var mesh:=st.commit()
	mat.shader=preload("res://scripts/rooms/meadow.gdshader")
	mat.set_shader_parameter("span",span)
	var b:=PackedVector4Array()
	for q:Rect2 in bare:b.append(Vector4(q.get_center().x,q.get_center().y,q.size.x*.5,q.size.y*.5))
	mat.set_shader_parameter("bares",mini(16,b.size()))
	while b.size()<16:b.append(Vector4.ZERO)
	mat.set_shader_parameter("bare",b)
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=tufts
	for i in tufts:mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,r.randf()*TAU).scaled(Vector3.ONE*r.randf_range(.7,1.25)),Vector3(r.randf()*span,0,r.randf()*span)))
	mm.custom_aabb=AABB(Vector3(-200,-1,-200),Vector3(400,3,400))
	n=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=mat
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("stays",true)
	to.add_child(n)

func _v(st:SurfaceTool,at:Vector3,u:float):
	st.set_uv(Vector2(0,u))
	st.set_normal(Vector3.UP)
	st.add_vertex(at)

func frame(cam:Camera3D):mat.set_shader_parameter("feet",cam.global_position)
