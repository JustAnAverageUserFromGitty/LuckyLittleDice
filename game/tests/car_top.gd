extends "res://tests/scopo_play.gd"
## How high the surface under a point is, for hands that lie on something.   -s tests/car_top.gd -- ROOM x0,x1,z0,z1,step[,from_y]
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room(args[0],true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.:await process_frame
	var v:=Array(args[1].split_floats(","))
	var top:float=v[5] if v.size()>5 else 1.6
	var area:=AABB(Vector3(v[0],-1.,v[2]),Vector3(v[1]-v[0],top+1.,v[3]-v[2]))
	var all:=[]
	for q in r.view.find_children("*","MeshInstance3D",true,false):
		if q.mesh==null or not q.is_visible_in_tree() or q.skin!=null or not (q.global_transform*q.get_aabb()).intersects(area):continue
		var tm:TriangleMesh=q.mesh.generate_triangle_mesh()
		if tm!=null:all.append([q,tm])
	print("meshes ",all.size())
	var z:float=v[2]
	while z<=v[3]+.001:
		var line:="z %6.2f "%z
		var x:float=v[0]
		while x<=v[1]+.001:
			var best:=-1.
			for a in all:
				var inv:Transform3D=a[0].global_transform.affine_inverse()
				var hit:Dictionary=a[1].intersect_ray(inv*Vector3(x,top,z),(inv.basis*Vector3.DOWN).normalized())
				if not hit.is_empty():best=maxf(best,(a[0].global_transform*hit.position).y)
			line+=" %5.3f"%best
			x+=v[4]
		print(line)
		z+=v[4]
	print("PASS top x from ",v[0]," to ",v[1])
	quit()
