extends SceneTree
## Does a leg or a seat come out through a skirt or shorts while they walk, run or stand? Twelve pictures of one stride each.
## -s tests/walk_cloth.gd     user://cloth_<who>_<clip>.jpg
const People:=preload("res://scripts/rooms/people.gd")
func _initialize():
	root.size=Vector2i(1280,800)
	await process_frame
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(.55,.57,.6)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color(.8,.85,.95)
	env.ambient_light_energy=.6
	env.tonemap_mode=Environment.TONE_MAPPER_AGX
	var cam:=Camera3D.new()
	cam.environment=env
	cam.near=.01
	cam.fov=30
	root.add_child(cam)
	var sun:=DirectionalLight3D.new()
	sun.rotation=Vector3(-.75,.7,0)
	sun.light_energy=1.4
	root.add_child(sun)
	for q in [["woman_dress","Walk"],["man_gown","Walk"],["girl","Walk"],["girl","Jog_Fwd"],["boy","Jog_Fwd"],["man_jog","Jog_Fwd"],["man_jog","Walk"]]:
		var p:Node3D=People.new()
		root.add_child(p)
		p.make(q[0],{"seed":4,"bottom":"#7d7a72"})
		var fast:bool=q[1]!="Walk"
		p.walk_to(Vector3(0,0,40),2.9 if fast else 1.1)
		if fast:p.play(q[1],0.)
		for i in 60:p.step(1./60.)
		var sheet:=Image.create(480*6,560*2,false,Image.FORMAT_RGB8)
		var hip:float=p.bones.get_bone_global_rest(p.bones.find_bone("pelvis")).origin.y
		for k in 12:
			for i in 5 if not fast else 3:p.step(1./60.)
			var c:Vector3=p.global_position+Vector3(0,hip*.80,0)
			cam.look_at_from_position(c+[Vector3(1.5,.15,.9),Vector3(.5,.1,-1.7)][k%2]*hip/.95,c)
			await process_frame
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			im.resize(im.get_width()*560/im.get_height(),560,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(im,Rect2i(maxi(0,im.get_width()/2-240),0,480,560),Vector2i(k%6*480,k/6*560))
		sheet.save_jpg("user://cloth_%s_%s.jpg"%q,.9)
		p.queue_free()
		await process_frame
	print("PASS walk_cloth")
	quit()
