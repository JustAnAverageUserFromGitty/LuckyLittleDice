extends SceneTree
## The outline of his real head (face, ears, hair) as one light shape, only for his shadow. 268 000 points become about a thousand.
##   godot --headless --path game -s ../tools/head_shade.gd      writes assets/night/head_shade.res
const A:=40
const B:=26
func _init():
	var s=load("res://assets/night/maker.glb").instantiate()
	var mid:=Vector3(0,.012,.012)
	var far:=PackedFloat32Array()
	far.resize(A*(B+1))
	for p in s.find_children("*","MeshInstance3D",true,false):
		if not (p.name in ["face","hair"] or p.name.begins_with("ear")):continue
		for k in p.mesh.get_surface_count():
			for v:Vector3 in p.mesh.surface_get_arrays(k)[Mesh.ARRAY_VERTEX]:
				var d:=v-mid
				var r:=d.length()
				if r<.03 or v.y<-.12:continue
				var a:=int(round(fposmod(atan2(d.x,d.z),TAU)/TAU*A))%A
				var b:=int(round(acos(clampf(d.y/r,-1.,1.))/PI*B))
				far[b*A+a]=maxf(far[b*A+a],r)
	for pass_ in 3:                                   # nothing was found in that direction: like its neighbours
		for b in B+1:
			for a in A:
				if far[b*A+a]>0.:continue
				var most:=0.
				for q in [[b,(a+1)%A],[b,(a+A-1)%A],[maxi(b-1,0),a],[mini(b+1,B),a]]:most=maxf(most,far[q[0]*A+q[1]])
				far[b*A+a]=most*.97
	var tool_:=SurfaceTool.new()
	tool_.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in B+1:
		for a in A:
			var th:=PI*b/B
			var ph:=TAU*a/A
			tool_.add_vertex(mid+Vector3(sin(th)*sin(ph),cos(th),sin(th)*cos(ph))*maxf(far[b*A+a],.05))
	for b in B:
		for a in A:
			var i:=b*A+a
			var j:=b*A+(a+1)%A
			for q in [i,i+A,j,j,i+A,j+A]:tool_.add_index(q)
	tool_.generate_normals()
	var m:=tool_.commit()
	print("head: ",m.get_aabb()," points ",A*(B+1)," saved ",ResourceSaver.save(m,"res://assets/night/head_shade.res",ResourceSaver.FLAG_COMPRESS))
	s.free()
	quit()
