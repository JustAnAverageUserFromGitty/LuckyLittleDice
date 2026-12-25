extends SceneTree
## Pictures of the gorge and the bridge alone (F013), without the room round them.
##   -s tests/gorge_look.gd -- [name of a picture ...] [speed]
const Place:=preload("res://scripts/rooms/gorge.gd")
var shots:={
	"start":[Vector3(0,1.62,4.),Vector3(0,1.2,-30),84.],
	"on":[Vector3(0,1.62,-34),Vector3(0,.4,-60),84.],
	"right":[Vector3(.8,1.62,-50),Vector3(60,-30,-70),84.],
	"left":[Vector3(-.8,1.62,-80),Vector3(-80,-40,-120),84.],
	"down":[Vector3(0,1.62,-88),Vector3(.1,-10,-90.5),84.],
	"edge":[Vector3(0,1.62,-2.),Vector3(0,-12,-7.),84.],
	"back":[Vector3(0,1.62,-120),Vector3(0,3,0),84.],
	"far":[Vector3(60,40,30),Vector3(-10,-20,-110),60.],
	"cracks":[Vector3(0,1.62,-88),Vector3(0,0,-90.6),84.],
}
var cam:=Camera3D.new()
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func run():
	var v:=SubViewport.new()
	v.size=Vector2i(1280,720)
	v.own_world_3d=true
	v.msaa_3d=Viewport.MSAA_2X
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	cam.environment=Environment.new()
	v.add_child(cam)
	cam.current=true
	cam.near=.03
	var t:=Time.get_ticks_msec()
	var p:=Place.new(v)
	p.breathe=func():await process_frame
	await p.build(cam)
	print("made in ",Time.get_ticks_msec()-t," ms")
	var args:=OS.get_cmdline_user_args()
	RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(),true)
	for n in shots:
		if not args.is_empty() and not n in args and not (args.size()==1 and args[0]=="speed"):continue
		var s:Array=shots[n]
		cam.position=s[0]
		cam.look_at(s[1])
		cam.fov=s[2]*.72
		if n=="cracks":
			p.crack(30,"real",1.)
			p.crack(29,"show",1.)
		for i in 12:await process_frame
		await RenderingServer.frame_post_draw
		v.get_texture().get_image().save_png("user://gorge_%s.png"%n)
		print(n," gpu %.1f ms cpu %.1f"%[RenderingServer.viewport_get_measured_render_time_gpu(v.get_viewport_rid()),RenderingServer.viewport_get_measured_render_time_cpu(v.get_viewport_rid())])
	print("PASS gorge_look")
	quit()
