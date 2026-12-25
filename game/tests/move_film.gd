extends SceneTree
## Pictures only: him running, crouching and looking down at himself, a strip of a stride each.   -s tests/move_film.gd -- ID [walk]
var m
var r
var n:=0
func _init():_run.call_deferred()
func hold(code:Key,down:bool):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=down
	Input.parse_input_event(k)
	Input.flush_buffered_events()
func wait(s:float):
	var to:float=r.t+s
	while is_instance_valid(r) and r.t<to:await process_frame
func strip(what:String,many:int,every:int):
	for i in many:
		for j in every:await process_frame
		if not is_instance_valid(r):return
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("user://scopo_%02d_%s.jpg"%[n,what],.92)
		n+=1
## The longest free way from here.
func turn_to_the_open():
	var best:=0.
	var way:float=r.yaw
	var me:=Vector2(r.cam.position.x,r.cam.position.z)
	for i in 24:
		var a:=i*TAU/24.
		var d:=Vector2(-sin(a),-cos(a))
		var far:=0.
		while far<9.:
			var p:=me+d*(far+.25)
			if not r.bounds.has_point(p) or r._collide(Vector3(me.x+d.x*far,0,me.y+d.y*far),p).distance_to(p)>.02:break
			far+=.25
		if far>best:
			best=far
			way=a
	r._turn_head(angle_difference(r.yaw,way))
	r.pitch=0.
	print("     free ",best)
func _run():
	var id:String=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	preload("res://scripts/core/look.gd").told=true
	m.fears.open_room(id,true)
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<maxf(r.controls_at,0.)+.3:await process_frame
	if id=="F001":
		while r.t<r.INTRO_END+.5:await process_frame
	preload("res://scripts/rooms/fright.gd").off=true
	if id=="MARCO":r.seeker.state="done"
	await wait(3.6)                               # the title is gone
	turn_to_the_open()
	await wait(.6)
	hold(KEY_W,true)
	await wait(.5)
	hold(KEY_SHIFT,true)
	await wait(.7)
	await strip("run",8,3)
	for i in 18:                                 # and the same way back, as fast as a hand turns a mouse
		r._turn_head(PI/18.)
		await process_frame
	await wait(.2)
	hold(KEY_SHIFT,false)
	hold(KEY_CTRL,true)
	await wait(.8)
	if id=="MARCO":print("     he ",r.cam.position," looks ",-r.cam.global_basis.z," it ",r.seeker.at)
	await strip("crouch",2,8)
	r.pitch=-1.08
	await wait(.3)
	await strip("crouch_down",2,8)
	hold(KEY_CTRL,false)
	await wait(.7)
	await strip("down",4,5)
	hold(KEY_W,false)
	print("PASS film")
	quit()
