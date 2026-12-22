extends SceneTree
## Side-on frames of June running and walking, for reviewing the gait by eye.
## Run windowed with APPDATA inside .wipe-check/m032/. Saves gait_<speed>_<n>.png there.
const Actor=preload("res://scripts/cinema/june_actor.gd")
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m032/"):
		quit(2)
		return
	call_deferred("go")
func go():
	var view:=SubViewport.new()
	view.size=Vector2i(360,480)
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world:=Node3D.new()
	view.add_child(world)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color(.55,.6,.66)
	env.environment.ambient_light_color=Color.WHITE
	env.environment.ambient_light_energy=.6
	world.add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-40,60,0)
	world.add_child(sun)
	var floor:=MeshInstance3D.new()
	floor.mesh=PlaneMesh.new()
	floor.mesh.size=Vector2(60,60)
	world.add_child(floor)
	var actor:=Actor.new()
	world.add_child(actor)
	var cam:=Camera3D.new()
	world.add_child(cam)
	cam.fov=30
	var dir:=OS.get_user_data_dir()+"/"
	for rate in [1.0,2.6]:
		var d:=0.
		var t:=0.
		for i in 150:
			t+=1./60.
			d+=rate/60.
			actor.position.z=d
			actor.pose(t,d,rate,0,0,0,0,0,0)
			if i>=110 and (i-110)%5==0:
				cam.position=Vector3(3.2,.62,d)
				cam.look_at(Vector3(0,.55,d))
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				view.get_texture().get_image().save_png(dir+"gait_%s_%d.png"%[str(rate),(i-110)/5])
			else:
				await process_frame
	quit(0)
