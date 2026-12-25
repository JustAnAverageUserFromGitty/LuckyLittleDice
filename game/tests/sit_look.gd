extends SceneTree
## Does cloth lie on people who sit? Daylight, a plain box to sit on, from the front, the side and near by the knee.
## -s tests/sit_look.gd -- [who:pose,…] [before]      user://sit_<who>_<pose>.jpg
const People:=preload("res://scripts/rooms/people.gd")
const POSES:={"chair":["chair",.50,false],"bed":["chair",.78,false],"floor":["floor",.125,false],"cross":["floor",.105,true]}
func _initialize():
	root.size=Vector2i(1280,800)
	await process_frame
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(.55,.57,.6)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color(.8,.85,.95)
	env.ambient_light_energy=.55
	env.tonemap_mode=Environment.TONE_MAPPER_AGX
	env.ssao_enabled=true
	var cam:=Camera3D.new()
	cam.environment=env
	cam.near=.01
	root.add_child(cam)
	var sun:=DirectionalLight3D.new()
	sun.rotation=Vector3(-.95,.7,0)
	sun.light_energy=1.5
	sun.shadow_enabled=true
	root.add_child(sun)
	var grey:=StandardMaterial3D.new()
	grey.albedo_color=Color(.34,.42,.47)
	var floor_:=MeshInstance3D.new()
	floor_.mesh=PlaneMesh.new()
	floor_.mesh.size=Vector2(6,6)
	floor_.material_override=StandardMaterial3D.new()
	floor_.material_override.albedo_color=Color(.52,.5,.47)
	root.add_child(floor_)
	var box:=MeshInstance3D.new()
	box.mesh=BoxMesh.new()
	box.material_override=grey
	root.add_child(box)
	var a:=OS.get_cmdline_user_args()
	var list:Array=Array(a[0].split(",")) if a.size() else ["man_jog:chair","woman_dress:chair","woman_dress:floor","man_gown:chair","man_gown:bed","boy:chair","boy:cross","girl:chair","girl:floor"]
	for q in list:
		var who:String=q.get_slice(":",0)
		var pose:String=q.get_slice(":",1)
		var h:float=POSES[pose][1] if not (who in ["boy","girl"] and pose=="chair") else .35
		var p:Node3D=People.new()
		root.add_child(p)
		p.make(who,{"seed":4,"bottom":"#7d7a72"})
		p.sit(POSES[pose][0],Vector3(0,h,0),0.,0.,{"cross":POSES[pose][2]})
		if a.has("before"):p.lay("")
		for i in 60:
			p.step(1./60.)
			await process_frame
		if a.has("before"):p.lay("")
		var bones:Skeleton3D=p.bones
		var knee:Vector3=bones.global_transform*bones.get_bone_global_pose(bones.find_bone("calf_l")).origin
		box.visible=h>.3
		box.mesh.size=Vector3(.50,.05,.46)
		box.position=Vector3(0,h-.115*knee.z/.40,knee.z-.11-.23)
		var sheet:=Image.create(1280*2,800*2,false,Image.FORMAT_RGB8)
		var k:=0
		var mid:=Vector3(0,h+.02,knee.z*.6)
		for view in [[Vector3(0,.42,1.25),mid,30.],[Vector3(1.25,.25,.25),mid,30.],[Vector3(.75,.62,.85),mid,30.],[knee+Vector3(.20,.24,.50)-mid,knee-Vector3(0,.02,.06),38.]]:
			cam.look_at_from_position(mid+view[0],view[1])
			cam.fov=view[2]
			await process_frame
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(im,Rect2i(0,0,1280,800),Vector2i(k%2*1280,k/2*800))
			k+=1
		sheet.resize(1280,800,Image.INTERPOLATE_LANCZOS)
		sheet.save_jpg("user://sit_%s_%s.jpg"%[who,pose],.92)
		p.queue_free()
		await process_frame
	print("PASS sit_look")
	quit()
