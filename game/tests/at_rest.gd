extends "res://tests/scopo_play.gd"
## Everything loose lies ON what is under it, four seconds after a room has begun: not in it, and not above it.
##   -s tests/at_rest.gd -- ROOM
func _process(_dt:float)->bool:return false

func run():
	var id:String=args[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room(id,true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<4.:await process_frame
	var bad:=0
	for q in r.loose.things:
		if not is_instance_valid(q) or not q.visible:continue
		var low:=INF
		var high:=-INF
		var parts:=""
		for g in q.find_children("*","MeshInstance3D",true,false):
			if g.mesh==null or not g.is_visible_in_tree():continue
			var mine:=INF
			for v in g.mesh.get_faces():
				var y:float=(g.global_transform*v).y
				mine=minf(mine,y)
				high=maxf(high,y)
			low=minf(low,mine)
			parts+=" %.3f"%mine
		var ask:=PhysicsRayQueryParameters3D.create(Vector3(q.global_position.x,high+.02,q.global_position.z),q.global_position-Vector3.UP*2.)
		ask.exclude=[q.get_rid()]
		ask.collision_mask=1
		var hit:Dictionary=q.get_world_3d().direct_space_state.intersect_ray(ask)
		var floor_:float=hit.position.y if hit else NAN
		var gap:=low-floor_
		var put:Vector3=q.get_meta("put")
		var slid:=Vector2(q.global_position.x-put.x,q.global_position.z-put.z).length()
		if slid>.06:                                                  # something pushed it out: it was put INTO something
			bad+=1
			print("REST %s %s was put into something at %s, slid %.2f   <<<"%[id,q.get_meta("kind","?"),put,slid])
		if absf(gap)>.012:bad+=1
		print("REST %s %-7s at %s gap %.3f%s  parts%s"%[id,q.get_meta("kind","?"),q.global_position.snapped(Vector3.ONE*.01),gap,"   <<<" if absf(gap)>.012 else "",parts])
	print("PASS at rest %s, %d to look at"%[id,bad])
	quit()
