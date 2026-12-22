extends SceneTree
## The man who goes down the stairs in front of him (F051), seen from the side: -- shots x    sheet user://stairs.png
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	load("res://scripts/rooms/room.gd").leave_mouse=true
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.fears.open_room("F051",true)
	var r=m.meta.hall
	while not r.visible or r.t<r.controls_at+.3:await process_frame
	r.marks=2
	r.gap=4.
	r.was_z=r.cam.position.z
	var eye:=Camera3D.new()
	eye.fov=62.
	r.view.add_child(eye)
	var lamp:=OmniLight3D.new()
	lamp.omni_range=6.
	lamp.light_energy=1.
	eye.add_child(lamp)
	var sheet:=Image.create(240*8,360*3,false,Image.FORMAT_RGB8)
	for i in 30:await process_frame
	r.set_process(false)
	r.man.show()
	r.man.rotation.y=PI
	var z:=-.6
	var on:=0.
	for n in 24:
		for i in 4:
			var goes:=n<17
			z-=1.3/60. if goes else 0.
			on=move_toward(on,0. if goes else 1.,3.5/60.)
			r.man.position=Vector3(-.3,lerpf(r.floor_at(z),r.step_at(Vector3(0,0,z)),smoothstep(0.,1.,on)),z)
			r.man.velocity=1.3 if goes else 0.
			if goes:r.man.amble(1.3)
			else:r.man.play("Idle",.35)
			r.man.step(1./60.,false)
		eye.position=r.man.position+Vector3(1.55,.75,-.1)
		eye.look_at(r.man.global_position+Vector3(0,.55,0))
		eye.current=true
		await process_frame
		await RenderingServer.frame_post_draw
		var im:Image=r.view.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		var h:=im.get_height()
		im=im.get_region(Rect2i(int(im.get_width()*.5-h/3.),0,int(h/1.5),h))
		im.resize(240,360)
		sheet.blit_rect(im,Rect2i(0,0,240,360),Vector2i(n%8*240,n/8*360))
	sheet.save_png("user://stairs.png")
	print("PASS stairs_look ",r.man.velocity," ",r.height/9.)
	quit()
