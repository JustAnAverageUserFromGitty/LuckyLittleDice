extends SceneTree
## Joining pieces gives the same surface as the slow way it replaced (SurfaceTool.append_from), piece by piece.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
func _init():call_deferred("run")
func slow(mesh:Mesh,i:int,out_by:float)->ArrayMesh:
	var a:=mesh.surface_get_arrays(i) if mesh is ArrayMesh else (mesh as PrimitiveMesh).get_mesh_arrays()
	var n:int=a[Mesh.ARRAY_VERTEX].size()
	var b:=[]
	b.resize(Mesh.ARRAY_MAX)
	var at:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	for k in n:at[k]+=a[Mesh.ARRAY_NORMAL][k]*out_by
	b[Mesh.ARRAY_VERTEX]=at
	b[Mesh.ARRAY_NORMAL]=a[Mesh.ARRAY_NORMAL]
	var uv=a[Mesh.ARRAY_TEX_UV]
	if uv==null or uv.size()!=n:
		uv=PackedVector2Array()
		uv.resize(n)
	b[Mesh.ARRAY_TEX_UV]=uv
	var ix=a[Mesh.ARRAY_INDEX]
	if ix==null or ix.size()==0:ix=PackedInt32Array(range(n))
	b[Mesh.ARRAY_INDEX]=ix
	var out:=ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,b)
	return out
func corners(a:Array)->Array:
	var out:=[PackedVector3Array(),PackedVector3Array(),PackedVector2Array()]
	for i in a[Mesh.ARRAY_INDEX]:
		out[0].append(a[Mesh.ARRAY_VERTEX][i])
		out[1].append(a[Mesh.ARRAY_NORMAL][i].normalized())
		out[2].append(a[Mesh.ARRAY_TEX_UV][i])
	return out
func run():
	var bad:=0
	var pieces:=[]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var box:=BoxMesh.new()
	box.size=Vector3(.3,2.,1.)
	var holder:=Node3D.new()
	root.add_child(holder)
	var kit=Kit.new(holder)
	var skin:=kit.plain("808080")
	var kinds:=[box,Forms.block(Vector3(1,.4,.6),.05),Forms.block(Vector3(1,.4,.6),.05),Forms.pipe([Vector3.ZERO,Vector3.UP,Vector3(1,1.4,0)],.04),kit.turned(holder,[Vector2(.1,0),Vector2(.1,.5)],skin).mesh]
	var g:=RandomNumberGenerator.new()
	g.seed=3
	for k in 40:
		var mesh:Mesh=kinds[k%5]
		var where:=Transform3D(Basis.from_euler(Vector3(g.randf()*6.,g.randf()*6.,g.randf()*6.)).scaled(Vector3(1.,1.+k%3,.5)),Vector3(g.randf(),g.randf(),g.randf())*9.)
		pieces.append([Kit._numbers(mesh,0),where])
		st.append_from(slow(mesh,0,.001),0,where)
	var one:=corners(Kit.join(pieces,.001))
	var two:=corners(st.commit_to_arrays())
	var far:=0.
	var off:=0.
	var slid:=0.
	if one[0].size()!=two[0].size():bad+=1
	else:
		for i in one[0].size():
			far=maxf(far,one[0][i].distance_to(two[0][i]))
			off=maxf(off,one[1][i].distance_to(two[1][i]))
			slid=maxf(slid,one[2][i].distance_to(two[2][i]))
	print("COST corners %d and %d, furthest apart %.5f m, normals %.5f, uv %.5f"%[one[0].size(),two[0].size(),far,off,slid])
	if far>.0002 or off>.002 or slid>.0005:bad+=1
	# the simple one, for a distance: same corners, never further out than it says
	var whole:Array=Forms.block(Vector3(1,.4,.6),.02).get_meta("numbers")
	var less:Array=Forms.block(Vector3(1,.4,.6),.02).get_meta("coarse")
	var feel:=TriangleMesh.new()
	var faces:=PackedVector3Array()
	for i in less[1]:faces.append(whole[Mesh.ARRAY_VERTEX][i]*100.)
	feel.create_from_faces(faces)
	var worst:=0.
	for v in whole[Mesh.ARRAY_VERTEX]:
		var h:=feel.intersect_segment(v*300.+Vector3(.31,.17,.23),Vector3(.13,.17,.11))
		if h.is_empty():
			bad+=1
			break
		worst=maxf(worst,(h.position*.01).distance_to(v))
	print("COST simple block %d of %d triangles, out by %.4f m, says %.4f"%[less[1].size()/3,whole[Mesh.ARRAY_INDEX].size()/3,worst,less[0]])
	if worst>less[0]*1.8:bad+=1             # along a slanting line of sight it is a little more
	# asked twice, two meshes: nobody shares one he may change
	if kinds[1]==kinds[2]:bad+=1
	# a tree: what moves stays, the rest becomes one mesh for each material
	var house:=Node3D.new()
	root.add_child(house)
	for k in 6:kit.box(house,Vector3(k,0,0),Vector3.ONE,skin if k%2 else kit.plain("202020"),.02)
	var leaf:=kit.box(house,Vector3.UP,Vector3.ONE,skin)
	leaf.set_meta("moves",true)
	kit.bake(house)
	if house.get_child_count()!=3 or not is_instance_valid(leaf) or leaf.mesh==null:bad+=1
	print("COST left in the house: ",house.get_child_count())
	print("PASS bake" if bad==0 else "FAIL bake %d"%bad)
	quit(bad)
