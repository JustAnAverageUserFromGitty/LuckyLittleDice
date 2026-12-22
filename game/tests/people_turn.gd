extends SceneTree
## How they turn, frame by frame.  people_turn -- shots      five rows of twelve moments: 90, 180, whirl, walk back, stop and look round
## Also measures it: a foot that stands must not slide.
const People:=preload("res://scripts/rooms/people.gd")
const Look:=preload("res://tests/people_look.gd")
func _initialize():
	root.size=Vector2i(1600,1500)
	root.msaa_3d=Viewport.MSAA_4X
	await process_frame
	var cam:=Camera3D.new()
	root.add_child(cam)
	var e:=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color(.62,.66,.70)
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color.WHITE
	e.ambient_light_energy=.55
	cam.environment=e
	var sun:=DirectionalLight3D.new()
	sun.rotation=Vector3(-.9,.6,0)
	sun.shadow_enabled=true
	root.add_child(sun)
	var ground:=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(30,30)
	root.add_child(ground)
	cam.fov=30.
	cam.look_at_from_position(Vector3(0,1.45,4.4),Vector3(0,.90,0))
	var sheet:=Image.create(1920,1500,false,Image.FORMAT_RGB8)
	var worst:=[]
	for row in 5:
		var p=People.new()
		root.add_child(p)
		p.make(["man_tee","woman_blouse","man_still","woman_dress","man_shirt"][row],Look.LOOKS[["man_tee","woman_blouse","man_still","woman_dress","man_shirt"][row]])
		p.position=Vector3.ZERO
		p.rotation.y=[-PI*.5,PI,PI,PI*.5,0.][row]
		p._lag=.1
		if row==4:p.position.x=-1.1
		if row==4:p.rotation.y=PI*.5
		for k in 30:p.step(1./30.)
		var me:=Vector3(.1,1.6,6.)
		match row:
			0,1:p.watch=me
			2:
				p.watch=me
				p.face(0.,2.5)
			3:p.walk_to(Vector3(-1.2,0,.4),1.2)
			4:
				p.walk_to(Vector3(.2,0,0),1.2)
		var slip:=0.
		var last:={}
		var most:=0.
		var yaw_was:float=p.rotation.y
		for k in 84:
			if row==4 and k==40:p.watch=me
			p.step(1./30.)
			most=maxf(most,absf(angle_difference(yaw_was,p.rotation.y))*30.)
			yaw_was=p.rotation.y
			for s in [1,-1]:
				var f:Vector3=p.bones.global_transform*p.bones.get_bone_global_pose(p._id["foot_l" if s>0 else "foot_r"]).origin
				if last.has(s) and p._still>.9 and p.planted.has(s) and p.planted[s].u>=1. and last[s][1]:slip=maxf(slip,Vector2(f.x-last[s][0].x,f.z-last[s][0].z).length())
				last[s]=[f,p.planted.has(s) and p.planted[s].u>=1. and p._still>.9]
			if k%7==3:
				await process_frame
				await RenderingServer.frame_post_draw
				var i:=root.get_texture().get_image()
				i.convert(Image.FORMAT_RGB8)
				var hh:=i.get_height()
				var ww:=hh*.533 if row<3 else hh*.8
				i=i.get_region(Rect2i(int(i.get_width()*.5-ww*.5),0,int(ww),hh))
				i.resize(160,300,Image.INTERPOLATE_LANCZOS)
				sheet.blit_rect(i,Rect2i(0,0,160,300),Vector2i(k/7*160,row*300))
		worst.append([snappedf(slip*1000.,.1),snappedf(most,.1)])
		p.queue_free()
		await process_frame
	sheet.save_jpg("user://turn.jpg",.93)
	print("TURN slip mm a frame, most rad/s ",worst)
	print("PASS turn" if worst.all(func(w):return w[0]<4.) else "FAIL a standing foot slides")
	quit()
