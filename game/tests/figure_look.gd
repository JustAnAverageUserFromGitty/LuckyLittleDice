extends SceneTree
## Close pictures of whoever has the cover on (rooms/f065_it.gd), alone: in a plain light, and in the light of a lamp in a dark room.
##   -s tests/figure_look.gd           user://fig_<n>.png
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
	var cover:=MeshInstance3D.new()
	v.add_child(cover)
	var it=load("res://scripts/rooms/f065_it.gd").new({"cover":cover,"view":v})
	it.shows(1.)
	# how it stands · where from · how high · how far · opening · dark
	var all:=[[[0.,0.,0.,0.],.35,1.1,3.0,38.,false],[[0.,0.,0.,0.],.25,1.50,1.25,24.,false],[[1.,.05,0.,0.],.9,1.0,3.0,38.,false],[[1.,.55,0.,0.],.5,1.0,3.0,38.,true],
		[[0.,0.,1.,0.],.3,1.4,1.3,30.,false],[[0.,0.,1.,0.],.0,1.4,1.0,34.,true],[[0.,0.,0.,.6],.3,1.2,2.4,40.,false],[[0.,0.,0.,1.],.05,1.45,1.1,42.,true]]
	for i in all.size():
		var q:Array=all[i]
		it._pose(q[0][0],q[0][1],q[0][2],q[0][3])
		it.mat.set_shader_parameter("suck",1. if q[5] else .3)
		env.ambient_light_energy=.03 if q[5] else .5
		lamp.light_energy=2.2 if q[5] else 4.
		cam.fov=q[4]
		var f:Vector3=it.own_face()
		var to_:=Vector3(0,.88,.1) if q[3]>2. else f
		cam.position=to_+Vector3(sin(q[1])*q[3],q[2]-to_.y,cos(q[1])*q[3])
		cam.look_at(to_)
		for k in 4:await process_frame
		await RenderingServer.frame_post_draw
		v.get_texture().get_image().save_png("user://fig_%02d.png"%i)
	print("PASS figure_look")
	quit()
