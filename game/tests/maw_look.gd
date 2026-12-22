extends SceneTree
## The mouth, close, from the front and the side, at every stage: -s tests/maw_look.gd -- shots x
func _init():call_deferred("run")
func run():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	var w:=Node3D.new()
	root.add_child(w)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("9fb4bd")
	env.environment.ambient_light_color=Color.WHITE
	env.environment.ambient_light_energy=.30
	w.add_child(env)
	var sun:=DirectionalLight3D.new()
	w.add_child(sun)
	sun.rotation=Vector3(-.8,.5,0)
	sun.shadow_enabled=true
	var cam:=Camera3D.new()
	cam.near=.01
	cam.fov=50
	w.add_child(cam)
	cam.current=true
	var p=load("res://scripts/rooms/people.gd").new()
	w.add_child(p)
	p.make("man_still",{"seed":3})
	var maw=load("res://scripts/rooms/maw.gd").new(p)
	var i:=0
	for q in [[0.,0.],[.05,.6],[.25,1.],[.6,1.],[1.,1.]]:
		maw.want=q[0]
		maw.blood=q[1]
		for k in 3:
			p.step(.033)
			maw.frame(0.)
		var h:Vector3=maw.at.global_position+Vector3(0,-.02,0)
		for k in 6:await process_frame
		for a in [0.,.7,1.5]:
			cam.global_position=h+Vector3(sin(a),.02,cos(a))*(.25 if a<1. else .34)
			cam.look_at(h)
			for k in 3:await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://scopo_%02d_maw.jpg"%i,.92)
			i+=1
	print("PASS maw")
	quit()
