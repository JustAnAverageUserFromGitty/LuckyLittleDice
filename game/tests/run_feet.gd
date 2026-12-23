extends SceneTree
## Do running feet stay where they come down? For each person and speed: how far the ball of the foot moves on the ground, in
## mm a frame at 60 pictures a second (middle of all frames in which it carries), and how far the body moves meanwhile.
## godot --headless --path game -s tests/run_feet.gd
const Person:=preload("res://scripts/rooms/people.gd")
func _init():call_deferred("run")
func run():
	if "strip" in OS.get_cmdline_user_args():
		await strip()
		return
	var bad:=0
	for who in [["june",2.7],["june",2.9],["june",3.6],["dad",3.0],["dad",4.8],["dad",6.0]]:
		var p=Person.new()
		root.add_child(p)
		p.make(who[0],{})
		p.step(1./60.)
		var ground:=minf(p.bones.get_bone_global_pose(p._id.ball_l).origin.y,p.bones.get_bone_global_pose(p._id.ball_r).origin.y)
		p.walk_to(Vector3(0,0,60),who[1])
		var was:={}
		var all:=[]
		var gone:=0.
		for i in 300:
			var z0:float=p.global_position.z
			p.step(1./60.)
			gone=p.global_position.z-z0
			for s in ["l","r"]:
				var b:Vector3=p.bones.global_transform*p.bones.get_bone_global_pose(p._id["ball_"+s]).origin
				if i>150 and was.has(s) and b.y<ground+.006 and was[s].y<ground+.006:all.append(Vector2(b.x-was[s].x,b.z-was[s].z).length()*1000.)
				if OS.get_environment("TRACE")!="" and s=="l" and i>240 and i<285 and was.has(s):print("  %d y %.3f moved %.0f"%[i,b.y-ground,(b.z-was[s].z)*1000.])
				was[s]=b
		all.sort()
		var mid:float=-1. if all.is_empty() else all[all.size()/2]
		print("%s %.1f m/s  body %.0f mm a frame  foot %.1f  frames %d  stride %.2f scale %.2f go %.2f pace %.2f"%[who[0],who[1],gone*1000.,mid,all.size(),p._stride,p.player.speed_scale,p._go,p.pace(p.clip)])
		if mid<0. or mid>gone*1000.*.22:bad+=1
		p.queue_free()
	print("PASS running feet hold" if bad==0 else "FAIL running feet slide: %d"%bad)
	quit(1 if bad else 0)

## Twelve pictures of one stride from the side, for two runners: does it look like running? Windowed, into .wipe-check/core/june/.
func strip():
	var args:=OS.get_cmdline_user_args()
	var view:=root
	var w:=WorldEnvironment.new()
	w.environment=Environment.new()
	w.environment.background_mode=Environment.BG_COLOR
	w.environment.background_color=Color("8a949c")
	w.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	w.environment.ambient_light_color=Color.WHITE
	w.environment.ambient_light_energy=.5
	root.add_child(w)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-50,40,0)
	sun.shadow_enabled=true
	root.add_child(sun)
	var floor_:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(200,200)
	floor_.mesh=plane
	root.add_child(floor_)
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	var p=Person.new()
	root.add_child(p)
	p.make(args[1],{})
	p.walk_to(Vector3(0,0,90),float(args[2]))
	for i in 150:p.step(1./60.)
	var tall:float=p.bones.get_bone_global_rest(p._id.Head).origin.y*p.look.get("size",1.)
	cam.size=tall*1.45
	var every:=int(args[3]) if args.size()>3 else 3
	for n in 12:
		for i in every:p.step(1./60.)
		cam.position=Vector3(6,tall*.62,p.position.z)
		cam.look_at(Vector3(0,tall*.62,p.position.z))
		await process_frame
		await RenderingServer.frame_post_draw
		view.get_texture().get_image().save_png("res://../.wipe-check/core/june/strip_%s_%02d.png"%[args[1]+args[2].replace(".",""),n])
	print("PASS strip")
	quit()
