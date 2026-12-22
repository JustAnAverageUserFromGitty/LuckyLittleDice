extends SceneTree
## A person walking, looked at: -s tests/hall_walk_look.gd -- F065|F001|MARCO.. [side]
## Real keys. Saves a strip of frames while he walks looking down, and prints the numbers of the walk.
## Numbers: time to 90% of the pace, steps a second, metres a step, rise and sway of the head, time and distance to stand still.
var m
var r
func hold(code:Key,down:bool):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var room=load("res://scripts/rooms/room.gd")
	room.leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	var a:=OS.get_cmdline_user_args()
	m.fears.open_room(a[0],true)
	r=m.meta.hall
	while not r.visible:
		await process_frame
	if a.has("cross"):
		for i in 24:
			while r.t<-1.5+i*.1:await process_frame
			await snap("cross_%02d"%i)
	while r.t<r.controls_at+.3:await process_frame
	if a.has("at"):
		var p:=a[a.find("at")+1].split_floats(",")
		r.cam.position=Vector3(p[0],r.cam.position.y,p[1])
		r.yaw=p[2]
	r.pitch=float(a[a.find("down")+1]) if a.has("down") else -.9
	for i in 8:await process_frame
	await snap("walk_00")
	var from:float=r.t
	var start:Vector3=r.cam.position
	var steps:int=r.stride
	var full:=-1.
	var hi:=-9.
	var lo:=9.
	var drift:=0.
	hold(KEY_W,true)
	var n:=1
	while r.t<from+2.2:
		await process_frame
		if full<0. and r.bearing.vel.length()>r.speed*.9:full=r.t-from
		if r.t>from+.9:
			hi=maxf(hi,r.cam.position.y)
			lo=minf(lo,r.cam.position.y)
			drift=maxf(drift,absf(r.bearing.drift.x))
		if r.t>from+n*.1 and n<16:
			await snap("walk_%02d"%n)
			n+=1
	var gone:Vector3=r.cam.position-start
	gone.y=0.
	hold(KEY_W,false)
	var s:float=r.t
	var at:Vector3=r.cam.position
	while r.bearing.vel!=Vector2.ZERO and r.t<s+2.:await process_frame
	var slid:Vector3=r.cam.position-at
	slid.y=0.
	print("WALK 90%% pace after %.2f s, %d steps in 2.2 s, %.2f m a step, rise %.1f cm, sway %.1f cm, stands after %.2f s and %.2f m"%[full,r.stride-steps,gone.length()/maxf(1.,r.stride-steps),(hi-lo)*100.,drift*200.,r.t-s,slid.length()])
	print("PASS")
	quit()

func snap(id:String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://%s.png"%id)
