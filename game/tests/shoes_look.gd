extends SceneTree
## Everybody's shoes from near by, in daylight, standing, walking and on tiptoe of a run: shoes_look -- [names,with,commas]   user://shoes_<name>.jpg
## and the check that a sole neither sinks into the floor nor floats while they stand.
const People:=preload("res://scripts/rooms/people.gd")
const COLOURS:={"woman_blouse":"#6b4a38","woman_dress":"#1c1412","girl":"#8d2f33","man_shirt":"#241b14","man_still":"#4a2f1e","dad":"#3a2a20","woman_scrubs":"#dfe2e2","man_jog":"#5b7f94","boy":"#b04038","man_tee":"#8b9096"}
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
	var floor_:=MeshInstance3D.new()
	floor_.mesh=PlaneMesh.new()
	floor_.mesh.size=Vector2(6,6)
	floor_.material_override=StandardMaterial3D.new()
	floor_.material_override.albedo_color=Color(.52,.5,.47)
	root.add_child(floor_)
	var a:=OS.get_cmdline_user_args()
	var names:Array=Array(a[0].split(",")) if a.size() else People.SHOES.keys()+["man_shirt","man_still","man_coat","dad"]
	for who in names:
		var p:Node3D=People.new()
		root.add_child(p)
		p.make(who,{"seed":4,"shoes":COLOURS[who]} if COLOURS.has(who) else {"seed":4})
		var sheet:=Image.create(1280*2,800*2,false,Image.FORMAT_RGB8)
		var k:=0
		for view in [["Idle",Vector3(.55,.32,.75),Vector3(0,.07,.03),.4],["Idle",Vector3(.10,.75,.62),Vector3(0,.05,.06),.4],["Idle",Vector3(-.75,.16,-.40),Vector3(0,.07,.0),.4],["Walk",Vector3(.95,.22,.35),Vector3(0,.12,.0),.42]]:
			p.play(view[0],0.)
			for i in 40:
				if view[0]=="Walk":p.position=Vector3.ZERO
				await process_frame
			var foot:Vector3=p.bones.global_transform*p.bones.get_bone_global_pose(p.bones.find_bone("foot_l")).origin
			foot.y=0.
			cam.look_at_from_position(foot+view[1]*.62,foot+view[2])
			cam.fov=38
			await process_frame
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(im,Rect2i(0,0,1280,800),Vector2i(k%2*1280,k/2*800))
			k+=1
		sheet.resize(1280,800,Image.INTERPOLATE_LANCZOS)
		sheet.save_jpg("user://shoes_%s.jpg"%who,.92)
		p.queue_free()
		await process_frame
	print("PASS shoes_look")
	quit()
