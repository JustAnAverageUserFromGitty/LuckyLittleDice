extends SceneTree
## However far he bends down or crouches, his boots stand on the floor: never in it, never over it.
##   -s tests/boots_low.gd        headless
const Maker:=preload("res://scripts/rooms/maker.gd")
func _init():run()
func run():
	var man=Maker.new()
	root.add_child(man)
	await process_frame
	var bad:=0
	for squats in [false,true]:
		for e in [1.62,1.5,1.4,1.3,1.2,1.1,1.05,1.,.95]:
			man.place()
			var will:={"hang":true,"hands":{}}
			var drop:float=Maker.STAND-e
			if squats:will["bow"]=-1.15*drop
			elif man.has_method("low_"):pass
			for i in 60:man.step(1./30.,Vector3(0,e,0),0.,-.4,will)
			await process_frame
			await process_frame
			var y:=[]
			for n in ["bootLeft","bootRight"]:
				var b:MeshInstance3D=man.bones.find_child(n,true,false)
				var m:=b.bake_mesh_from_current_skeleton_pose()
				var low:=9.
				for v in m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:low=minf(low,(b.global_transform*v).y)
				y.append(snappedf(low,.001))
			var hip:float=(man.global_transform*man._pose("LeftThigh").origin).y
			var fine:bool=y.min()>-.012 and y.max()<.02
			if not fine:bad+=1
			print("%s eyes %.2f  boots %s  hips %.2f  %s"%["crouches" if squats else "bends   ",e,y,hip,"" if fine else "<<"])
	# While he walks, runs, and bends down in the middle of it: the toe pushes off the floor, not through it.
	for way in [[1.3,1.62,1.62],[2.9,1.62,1.62],[.7,1.62,1.62],[0.,1.62,1.06],[0.,1.62,.95],[1.0,1.10,1.10]]:
		man.place()
		var z:=0.
		var deepest:=9.
		var highest:=0.
		for i in 75:
			z-=way[0]/30.
			var e:float=lerpf(way[1],way[2],smoothstep(.3,1.,i/30.))
			man.step(1./30.,Vector3(0,e,z),0.,-.4,{"hang":true,"hands":{},"phase":-z/lerpf(.62,.95,smoothstep(1.,2.9,way[0]))-.75})
			await process_frame
			if i<12:continue
			var both:=[]
			for n in ["bootLeft","bootRight"]:
				var b:MeshInstance3D=man.bones.find_child(n,true,false)
				var low:=9.
				for v in b.bake_mesh_from_current_skeleton_pose().surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:low=minf(low,(b.global_transform*v).y)
				both.append(low)
			deepest=minf(deepest,both.min())
			highest=maxf(highest,both.min())
		var fine:=deepest>-.014
		if not fine:bad+=1
		print("eyes: goes %.1f m/s, eyes %.2f to %.2f   deepest %.3f   lower boot at most %.3f  %s"%[way[0],way[1],way[2],deepest,highest,"" if fine else "<<"])
	print("PASS boots_low" if bad==0 else "FAIL boots_low: %d"%bad)
	quit(0 if bad==0 else 1)
