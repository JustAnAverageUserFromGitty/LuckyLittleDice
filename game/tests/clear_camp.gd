extends SceneTree
## Takes the trees out of assets/gorge/gorge.scn that stand where the camp, the cables and the drive are (f013_camp.gd, CLEAR). Once after bake_gorge.gd.
##   -s tests/clear_camp.gd        (needs a renderer: a headless one does not give the trees back)
const Camp:=preload("res://scripts/rooms/f013_camp.gd")
func _init():
	var land=load("res://assets/gorge/gorge.scn").instantiate()
	var out:=0
	var all_:=0
	for n in land.get_children():
		if not n is MultiMeshInstance3D:continue
		var mm:MultiMesh=n.multimesh
		var keep:=[]
		for i in mm.instance_count:
			var x:=mm.get_instance_transform(i)
			var stands:=true
			for r in Camp.CLEAR:
				if x.origin.y>-3. and x.origin.x>r[0] and x.origin.x<r[2] and x.origin.z>r[1] and x.origin.z<r[3]:stands=false
			if stands:keep.append([x,mm.get_instance_custom_data(i)])
		all_+=mm.instance_count
		if keep.size()==mm.instance_count:continue
		out+=mm.instance_count-keep.size()
		var box:=mm.custom_aabb
		var one:=MultiMesh.new()
		one.transform_format=MultiMesh.TRANSFORM_3D
		one.use_custom_data=true
		one.mesh=mm.mesh
		one.instance_count=keep.size()
		for i in keep.size():
			one.set_instance_transform(i,keep[i][0])
			one.set_instance_custom_data(i,keep[i][1])
		one.custom_aabb=box
		n.multimesh=one
	print("trees ",all_," taken out ",out)
	if all_<1000 or out<1:
		print("FAIL nothing to take out")
		quit(1)
		return
	for n in land.get_children():n.owner=land
	var s:=PackedScene.new()
	s.pack(land)
	print("PASS cleared ",ResourceSaver.save(s,"res://assets/gorge/gorge.scn",ResourceSaver.FLAG_COMPRESS))
	quit()
