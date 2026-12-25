extends SceneTree
## How high the rock is on both sides of the glass bridge, and where trees stand near the camp. Only numbers.   -s tests/ground_probe.gd
func _init():
	var land=load("res://assets/gorge/gorge.scn").instantiate()
	for side in [["here",range(2,62,4)],["there",range(-182,-232,-6)]]:
		var m:MeshInstance3D=land.get_node(side[0])
		var f:=m.mesh.get_faces()
		print(side[0]," ",m.mesh.get_aabb()," faces ",f.size()/3)
		var grid:={}
		for i in range(0,f.size(),3):
			var a:=f[i];var b:=f[i+1];var c:=f[i+2]
			for z in side[1]:
				if minf(a.z,minf(b.z,c.z))>z or maxf(a.z,maxf(b.z,c.z))<z:continue
				for x in range(-24,25,4):
					if minf(a.x,minf(b.x,c.x))>x or maxf(a.x,maxf(b.x,c.x))<x:continue
					if Geometry2D.point_is_inside_triangle(Vector2(x,z),Vector2(a.x,a.z),Vector2(b.x,b.z),Vector2(c.x,c.z)):
						var n:=(b-a).cross(c-a)
						if absf(n.y)<.00001:continue
						var y:float=a.y-(n.x*(x-a.x)+n.z*(z-a.z))/n.y
						var k:=Vector2i(x,z)
						if not grid.has(k) or grid[k]<y:grid[k]=y
		for z in side[1]:
			var l:="z %4d "%z
			for x in range(-24,25,4):l+=" %6.1f"%grid[Vector2i(x,z)] if grid.has(Vector2i(x,z)) else "      ."
			print(l)
	var n_:=0
	var l:=""
	for m in land.get_children():
		if not m is MultiMeshInstance3D or m.get_meta("how")!="far":continue
		for i in m.multimesh.instance_count:
			var t:Transform3D=m.multimesh.get_instance_transform(i)
			if absf(t.origin.x)<22. and t.origin.z>-2. and t.origin.z<60. and t.origin.y>-12.:
				n_+=1
				l+="%s(%.0f,%.1f,%.0f x%.1f) "%[m.get_meta("kind"),t.origin.x,t.origin.y,t.origin.z,t.basis.get_scale().y]
	print("trees ",n_," ",l)
	print("PASS probe")
	quit()
