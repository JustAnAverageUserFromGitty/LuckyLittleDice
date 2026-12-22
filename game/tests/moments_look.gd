extends SceneTree
## The small new moments, put in front of the camera. Pictures only.  -s tests/moments_look.gd -- F095|F001|F002 shots x
var m
var r
var n:=0
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func frames(k:int):
	for i in k:await process_frame
func snap(id:String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://m_%02d_%s.png"%[n,id])
	n+=1
func run():
	var id:String=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.mic.allowed=false
	m.menus.outside_ok=false
	if id=="F001":m.menus._try_room() if m.menus.has_method("_try_room") else m.fears.open_room(id,true)
	else:assert(m.fears.open_room(id,true))
	while m.meta.hall==null:await process_frame
	r=m.meta.hall
	while not r.visible:await process_frame
	await call("look_"+id)
	print("PASS moments ",id)
	quit()

func look_F095():
	r._skip()
	await frames(20)
	r.t+=40.
	r.act=""
	r.to_stage(r.HOUSE)
	for k in r.OTHERS:r.glasses[k].told=true
	r.lights.living.on=1.
	for k in ["living","hall","bath"]:r.switch(k,true)
	for i in 12:
		r.cam.position=Vector3(-2.5,1.6,2.6)
		r._prints()
		await process_frame
	for k in ["bath","tv","window","crack","cheval"]:
		print(k," ",r.glasses[k].get("pressed","no"))
		var g:Node3D=r.glasses[k].glass
		r.set_process(false)
		r.cam.global_position=g.to_global(Vector3(.25,.05,.75))
		r.cam.look_at(g.global_position)
		g.step(.03)
		await frames(5)
		await snap(k)

func look_F001():
	await frames(20)
	r.t=30.
	r.torch.visible=true
	r.set_process(false)
	r.cam.position=Vector3(0,1.62,-8.)
	r.cam.rotation=Vector3(0,.22,0)
	var tries:=0
	while r.shine_at<0. and tries<4000:
		tries+=1
		r.t+=.03
		r._eyeshine(.03)
	print("shine after ",tries," at ",r.shine.position if r.shine else "never")
	for i in 60:
		r.t+=.01
		r._eyeshine(.01)
	await frames(4)
	r.view.get_texture().get_image().save_png("user://m_00_eyes.png")

func look_F002():
	r.t=60.
	r.done_.from=[Vector3(-.2,r.eye,.2),0.,0.]
	r.title_out=0.
	r.phase="alone"
	r.scare=0.
	for i in 210:
		await process_frame
		if i in [120,160,200]:await snap("crowd")
