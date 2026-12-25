extends SceneTree
## Close pictures of the father as the mirrors show him (rooms/maker.gd). "blank": without a face.
##   -s tests/father_look.gd           user://fig_<n>.png
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func run():
	var v:=SubViewport.new()
	v.size=Vector2i(480,640)
	v.own_world_3d=true
	v.msaa_3d=Viewport.MSAA_4X
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var cam:=Camera3D.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(.05,.05,.055)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color(.6,.65,.75)
	env.tonemap_mode=Environment.TONE_MAPPER_AGX
	cam.environment=env
	v.add_child(cam)
	cam.current=true
	var lamp:=SpotLight3D.new()
	v.add_child(lamp)
	lamp.spot_range=9.
	lamp.spot_angle=40.
	lamp.shadow_enabled=true
	lamp.light_color=Color("ffe6bd")
	lamp.position=Vector3(1.7,1.9,1.9)
	lamp.look_at(Vector3(0,1.0,0))
	var ground:=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	(ground.mesh as PlaneMesh).size=Vector2(8,8)
	v.add_child(ground)
	var man=load("res://scripts/rooms/maker.gd").new()
	if OS.get_cmdline_user_args().has("blank"):man.body=load("res://assets/night/maker_blank.glb")
	v.add_child(man)
	ground.position.y=0.
	var eye:=Vector3(0,1.6,0)
	for k in 60:
		man.step(1./60.,eye,0.,0.,{})
		await process_frame
	# from where · how high · how far · opening · lids · dark
	var all:=[[.0,1.59,.75,24.,0.,false],[.7,1.62,.75,24.,0.,false],[1.5,1.6,.8,24.,0.,false],[.1,1.60,.42,24.,0.,false],[.1,1.60,.42,24.,1.,false],[.35,1.40,1.5,34.,0.,false],[.4,1.0,3.0,38.,0.,false],[2.6,1.3,2.0,40.,0.,false],[.0,1.59,.8,26.,0.,true]]
	for i in all.size():
		var q:Array=all[i]
		env.ambient_light_energy=.03 if q[5] else .5
		lamp.light_energy=2.2 if q[5] else 4.
		lamp.position=Vector3(.2,2.4,-1.) if q[5] else Vector3(1.7,2.1,-1.9)
		lamp.look_at(Vector3(0,1.4,0))
		for k in 40:man.step(1./60.,eye,0.,0.,{"lids":q[4]})
		cam.fov=q[3]
		var to_:=Vector3(0,.85,0) if q[2]>=3. else (Vector3(0,1.32,0) if q[2]>1. else eye+Vector3(0,-.02,0))
		cam.position=to_+Vector3(sin(q[0])*q[2],q[1]-to_.y,-cos(q[0])*q[2])
		cam.look_at(to_)
		for k in 4:await process_frame
		await RenderingServer.frame_post_draw
		v.get_texture().get_image().save_png("user://fig_%02d.png"%i)
	print("PASS father_look")
	quit()
