extends SceneTree
## Marco Polo's arcade, stood in front of. Pictures only, and how long it takes to build.  -s tests/arcade_look.gd -- shots x
var m
var r
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func snap(id:String):
	for i in 6:await process_frame
	await RenderingServer.frame_post_draw
	r.view.get_texture().get_image().save_png("user://arcade_"+id+".png")
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.mic.allowed=false
	assert(m.fears.open_room("MARCO",true))
	r=m.meta.hall
	while not r.visible:await process_frame
	r.set_process(false)
	r.intro.ended=true
	r.veil.modulate.a=0.
	r.clown.hide()
	r.lens.material.set_shader_parameter("clean",1.5)
	r.torch.light_energy=0.
	r.cam.environment.ambient_light_energy=.5
	var lamp:=OmniLight3D.new()
	lamp.light_energy=1.6
	lamp.omni_range=7.
	r.cam.add_child(lamp)
	lamp.position=Vector3(.3,.3,0)
	for id in ["carousel","claw","band"]:r._started(id)
	for q in [["sheet",Vector3(-4.6,1.6,-17.2),Vector3(-5.1,1.3,-18.9)],["sheet2",Vector3(7.4,1.6,-8.6),Vector3(8.7,1.4,-7.4)],["carousel",Vector3(-7.7,1.7,-16.2),Vector3(-8.62,1.75,-16.6)],["claw",Vector3(7.75,1.75,-10.6),Vector3(8.62,1.85,-11.)],["band",Vector3(-7.75,1.75,-4.0),Vector3(-8.62,1.75,-4.4)],["end",Vector3(-3.9,1.6,-1.6),Vector3(-5.8,1.,-3.6)],["prizes",Vector3(.5,1.6,-9.6),Vector3(0,1.3,-12.)],["screens",Vector3(-4.,1.6,-10.6),Vector3(-5.2,1.3,-11.6)],["down",Vector3(-2.3,2.6,-1.5),Vector3(3.,.4,-10.)]]:
		r.cam.look_at_from_position(q[1],q[2])
		r.torch.global_transform=r.cam.global_transform
		for i in 30:r.arcade.step(.1,r.cam.global_position,func(_p):return i%2==0)
		await snap(q[0])
	print("PASS arcade ",r.view.find_children("*","MeshInstance3D",true,false).size())
	var at:=Time.get_ticks_msec()
	var again=load("res://scripts/rooms/arcade.gd").new()
	again.build(r,r.BLOCKS)
	print("BUILD ms ",Time.get_ticks_msec()-at)
	quit()
