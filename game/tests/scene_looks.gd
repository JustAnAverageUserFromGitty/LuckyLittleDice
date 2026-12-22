extends SceneTree
## Jumps straight to one short piece of staging and saves a picture every few frames.
##   --fixed-fps 30 -s tests/scene_looks.gd -- man      the man in the shaft steps over to the ladder (never out of sight)
##   --fixed-fps 30 -s tests/scene_looks.gd -- reach    the hand through the mirror
var m
var r
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func open(id:String):
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	root.size=Vector2i(1920,1080)
	preload("res://scripts/core/graphics.gd").choose(2,0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	assert(m.fears.open_room(id,true))
	r=m.meta.hall
	while not r.visible:await process_frame

func snap(n:int):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://look%03d.jpg"%n)

func run():
	if OS.get_cmdline_user_args()[0]=="man":
		await open("F014")
		r._skip()
		while r.t<r.controls_at:await process_frame
		# The talk is over: straight to him going over to the ladder. "near" puts a camera and a lamp beside him.
		r.stand=Vector3(1.05,r.eye,-2.95)
		for i in 250:await process_frame
		r.meet=0
		r.meet_at=INF
		for i in 30:await process_frame
		if OS.get_cmdline_user_args().has("near"):
			var eye:=Camera3D.new()
			var lit:=OmniLight3D.new()
			r.view.add_child(eye)
			eye.add_child(lit)
			lit.light_energy=2.
			var at:Vector3=r.man.global_position-Vector3(0,.8,0)
			eye.look_at_from_position(at+r.man_root.global_basis*Vector3(-2.2,1.,3.4),at+r.man_root.global_basis*Vector3(.3,0,.3))
			eye.current=true
			r.lens.hide()
		while r.MEETING[r.meet][0]!="dark":r.meet+=1
		r.meet_at=r.t
		for i in 135:
			await process_frame
			assert(r.man_root.visible,"he vanished")
			if i%(5 if r.lens.visible==false else 9)==0 and i<(75 if r.lens.visible==false else 200):await snap(i)
	else:
		await open("F095")
		r.act=""
		r.lid.hide()
		r.lids=1.
		r.t=300.
		r.controls_at=0.
		var d:Dictionary=r.glasses[r.wrong]
		d.away=false
		d.glass.show()
		r.piece(r.CROWDS[r.wrong][0]).show()
		var g:Node3D=d.glass
		var n:Vector3=g.global_basis.z
		r.cam.position=Vector3(g.global_position.x,r.eye,g.global_position.z)+n*.9
		r.yaw=atan2(n.x,n.z)
		d.show="him"
		r.crowd_at=r.t
		await process_frame
		r._meet()
		for i in 290:
			if not is_instance_valid(r) or r.stage!=r.CLIMAX:break
			await process_frame
			if i>=150 and i%7==0:await snap(i)
	print("LOOKED")
	quit()
