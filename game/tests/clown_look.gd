extends SceneTree
## The mannequin walking past a fixed camera, so the motion can be judged frame by frame.
## It also checks that the standing foot never slides.
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func run():
	var world:=Node3D.new()
	root.add_child(world)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("3b4046")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color.WHITE
	env.environment.ambient_light_energy=.6
	world.add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation=Vector3(-.9,-.6,0)
	sun.shadow_enabled=true
	world.add_child(sun)
	var floor_mesh:=MeshInstance3D.new()
	floor_mesh.mesh=BoxMesh.new()
	floor_mesh.mesh.size=Vector3(12,.02,12)
	floor_mesh.position.y=-.01
	world.add_child(floor_mesh)
	for i in 24:
		var tick:=MeshInstance3D.new()
		tick.mesh=BoxMesh.new()
		tick.mesh.size=Vector3(3,.002,.012)
		tick.position=Vector3(0,.001,4-i*.25)
		tick.material_override=StandardMaterial3D.new()
		tick.material_override.albedo_color=Color("30343a")
		world.add_child(tick)
	var cam:=Camera3D.new()
	world.add_child(cam)
	cam.fov=38
	var clown=preload("res://scripts/rooms/clown.gd").new()
	world.add_child(clown)
	var slide:=0.
	for chase in [0,1]:
		var s=preload("res://scripts/rooms/seeker.gd").new()
		s.config.sight=0.
		s.place(Vector2(0,3.5),Rect2(-4,-5,8,10),[])
		s.state="chase" if chase else "wander"
		s.last_seen=Vector2(0,-3.)
		s.go(Vector2(0,-3.))
		s.ear.seed=4
		clown.position=Vector3(0,0,3.5)
		clown._placed=false
		var hurry:=float(chase)
		var old:=[Vector3.ZERO,Vector3.ZERO]
		var shots:=0
		for f in 150:
			s.state="chase" if chase else "wander"
			s.update(1./30.,Vector2(0,-40),0.)
			clown.position=Vector3(s.at.x,0,s.at.y)
			clown.rotation.y=lerp_angle(clown.rotation.y,atan2(-s.facing.x,-s.facing.y),.3)
			if f==0:clown.rotation.y=0.
			clown.look(Vector3(-3,1.6,-2))
			clown.pose(s.lurch,s.side,hurry,1./30.,s.to)
			for i in 2:
				var now:Vector3=clown.legs[i][3].global_position
				if i*2-1!=s.side and f>2 and old[i]!=Vector3.ZERO:slide=maxf(slide,Vector2(now.x-old[i].x,now.z-old[i].z).length())
				old[i]=now
			cam.position=Vector3(-4.2,1.15,clown.position.z-1.6)
			cam.look_at(Vector3(0,.92,clown.position.z))
			await process_frame
			if f>=36 and (f%(2 if chase else 3))==0 and shots<24:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://walk_%d%02d.png"%[chase,shots])
				shots+=1
	print("largest move of a standing ankle in one frame: ",snappedf(slide*100,.1)," cm")
	print("PASS clown look" if slide<.035 else "FAIL the standing foot slides")
	quit()
