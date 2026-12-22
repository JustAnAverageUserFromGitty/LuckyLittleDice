extends SceneTree
## Things and the way to them, in one room: -s tests/hall_loose.gd -- F065
## Everything lands and lies still inside the room; he walks into one and it moves; he picks one up, carries it and lets go; H shows the way.
var m
var r
func hold(code:Key,down:bool):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)
func press(code:Key):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	r._input(e)
func check(ok:bool,what:String):
	if ok:return
	print("FAIL ",what)
	quit(1)
	assert(false,what)
func face(p:Vector3):
	var d:Vector3=p-r.cam.position
	r.yaw=atan2(-d.x,-d.z)
	r.pitch=atan2(d.y,Vector2(d.x,d.z).length())
func snap(id:String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://%s.png"%id)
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
	var id:=OS.get_cmdline_user_args()[0]
	var began:=Time.get_ticks_msec()
	m.fears.open_room(id,true)
	r=m.meta.hall
	while not r.visible:await process_frame
	print("LOAD ",Time.get_ticks_msec()-began," ms, solids ",r.loose.ground.get_child_count())
	if id=="MARCO":r.intro.skip()
	while r.t<r.controls_at+.6:await process_frame
	for b in r.loose.things:
		print("LIES ",b.get_meta("kind")," ",b.position.snapped(Vector3.ONE*.01)," ",snappedf(b.linear_velocity.length(),.01))
		check(b.position.y>-20. and b.linear_velocity.length()<.6,b.get_meta("kind")+" doesn't lie still")
	var low:float=0.
	# Walk into the first thing with room in front of it.
	var hit=null
	for b in r.loose.things:
		if b.get_meta("kind") in ["paper","book","tile"]:continue
		for a in 12:
			var from:Vector3=b.position+Vector3(cos(a*TAU/12.),0,sin(a*TAU/12.))*1.0
			if not r.bounds.has_point(Vector2(from.x,from.z)) or r._collide(from,Vector2(from.x,from.z)).distance_to(Vector2(from.x,from.z))>.01:continue
			r.cam.position=Vector3(from.x,r.cam.position.y,from.z)
			hit=b
			break
		if hit:break
	check(hit!=null,"nowhere to stand")
	if r.get("stand")!=null and r.stand is Vector3:r.stand=Vector3(r.cam.position.x,r.eye,r.cam.position.z)
	var was:Vector3=hit.position
	low=was.y
	face(was)
	for i in 12:await process_frame
	await snap("loose_0")
	hold(KEY_W,true)
	for i in 45:
		await process_frame
		if i==26:await snap("loose_1")
	hold(KEY_W,false)
	for i in 30:await process_frame
	print("KICKED ",hit.get_meta("kind")," ",snappedf(hit.position.distance_to(was),.01)," m, boots ",r.loose.kicked,", heard ",r.loose.heard)
	check(hit.position.distance_to(was)>.12,"it didn't move")
	# Pick something up.
	var got=null
	for i in 40:
		var best=hit
		if best.position.y<r.cam.position.y-r.eye-1.:break
		var way:Vector3=(r.cam.position-best.position)*Vector3(1,0,1)
		var to:Vector3=best.position+way.normalized()*.85
		var p:Vector2=r._collide(r.cam.position,Vector2(to.x,to.z).clamp(r.bounds.position,r.bounds.end))
		r.cam.position=Vector3(p.x,r.cam.position.y,p.y)
		if r.get("stand")!=null and r.stand is Vector3:r.stand=Vector3(p.x,r.eye,p.y)
		face(best.position)
		await process_frame
		if r.loose.offering=="Pick up":
			press(KEY_E)
			got=r.loose.held
			break
	print("PICKED ",got!=null," offered '",r.offered,"'")
	if got:
		while r.t-r.loose.taken_at<r.loose.reaching:await process_frame
		await snap("loose_1b")
		for i in 45:
			r.pitch=lerpf(r.pitch,-.25,.15)
			await process_frame
		await snap("loose_2")
		check(r.loose.held==got and got.position.distance_to(r.cam.position)<.95,"it isn't in his hand")
		press(KEY_E)
		check(r.loose.held==null,"he can't let go")
		for i in 40:await process_frame
		await snap("loose_3")
	# The way.
	var g:Dictionary=r.goal()
	print("GOAL ",g)
	if not g.is_empty():
		var d:Vector3=g.at-r.cam.position
		r.yaw=atan2(-d.x,-d.z)+PI*.6
		r.pitch=0.
		press(KEY_H)
		for i in 40:await process_frame
		await snap("loose_4")
		check(r.finder.mark>.2 or r.offered!="","H shows nothing")
		r.yaw=atan2(-d.x,-d.z)
		r.pitch=atan2(d.y,Vector2(d.x,d.z).length())
		for i in 25:await process_frame
		await snap("loose_5")
	print("PASS ",id)
	quit()
