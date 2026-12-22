extends SceneTree
## He takes a can, paper, a carton and a block, and keeps E down: crushed, crushed, shaken, smashed. A short E still only lets go.
## -- ROOM [can|paper|carton|block] shots x    sheets user://acts_KIND.png, sixteen moments each, with a lamp on so that one sees the hand
var m
var r
func check(ok:bool,what:String):
	if ok:return
	print("FAIL ",what)
	quit(1)
	assert(false,what)
func key(down:bool):
	var e:=InputEventKey.new()
	e.keycode=KEY_E
	e.physical_keycode=KEY_E
	e.pressed=down
	Input.parse_input_event(e)
func face(p:Vector3):
	var d:Vector3=p-r.cam.position
	r.yaw=atan2(-d.x,-d.z)
	r.pitch=atan2(d.y,Vector2(d.x,d.z).length())
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var args:=OS.get_cmdline_user_args()
	load("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.fears.open_room(args[0],true)
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<r.controls_at+.6:await process_frame
	if args.has("shots"):
		var lamp:=OmniLight3D.new()
		lamp.light_energy=1.6
		lamp.omni_range=4.
		lamp.position=Vector3(-.5,.35,.1)
		r.cam.add_child(lamp)
	for b in r.loose.things.duplicate():b.queue_free()
	r.loose.things.clear()
	if args.has("film"):
		while r.t<8.:await process_frame
	var home:Vector3=r.cam.position
	for kind in (["can","paper","carton","block"] if args.size()<2 or not args[1] in ["can","paper","carton","block"] else [args[1]]):
		r.cam.position=home
		var way:Vector3=-r.cam.global_basis.z*Vector3(1,0,1)
		var at:Vector3=home+way.normalized()*.85
		var b=r.loose.put(kind,Vector3(at.x,home.y-r.eye+.16,at.z),.4)
		for i in 40:await process_frame
		for i in 60:
			face(b.global_position)
			await process_frame
			if r.loose.offering=="Pick up":break
		check(r.loose.offering=="Pick up",kind+": cannot be reached")
		key(true)
		await process_frame
		key(false)
		await process_frame
		check(r.loose.held==b,kind+": not taken")
		while r.t-r.loose.taken_at<r.loose.reaching+.5:
			r.pitch=lerpf(r.pitch,-.30,.12)
			await process_frame
		check(r.loose.offering.contains("Hold"),kind+": nothing says what E does: "+r.loose.offering)
		var before:Array=[r.loose.crushes,r.loose.shakes,r.loose.strikes]
		key(true)
		while r.loose.act=="":await process_frame
		var began:float=r.t
		var sheet:=Image.create(480*4,330*4,false,Image.FORMAT_RGB8)
		var n:=0
		while r.t-began<2.:
			if args.has("shots") and n<16 and r.t-began>=n*(.05 if kind=="block" else .12):
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				im.convert(Image.FORMAT_RGB8)
				var w:=im.get_width()
				var h:=im.get_height()
				im=im.get_region(Rect2i(int(w*.42),int(h*.44),int(w*.46),int(h*.56)))
				im.resize(480,330)
				sheet.blit_rect(im,Rect2i(0,0,480,330),Vector2i(n%4*480,n/4*330))
				n+=1
			await process_frame
		key(false)
		if n>0:sheet.save_png("user://acts_%s.png"%kind)
		print("DID ",kind," crushed ",r.loose.crushes-before[0]," shaken ",r.loose.shakes-before[1]," struck ",r.loose.strikes-before[2]," still held ",r.loose.held==b," felt in ",r.loose.feeling/1000," ms")
		match kind:
			"can","paper":check(r.loose.crushes==before[0]+1 and b.get_meta("flat",0.)>=1.,kind+": not crushed")
			"carton":check(r.loose.shakes>before[1]+3,"the carton makes no sound")
			"block":check(r.loose.strikes==before[2]+1 and r.loose.held==null,"the block was not thrown down")
		if r.loose.held!=null:
			key(true)
			await process_frame
			key(false)
			for i in 3:await process_frame
			check(r.loose.held==null,kind+": a short E does not let go")
		r.loose.things.erase(b)
		b.queue_free()
		for i in 40:await process_frame
	print("PASS hand_acts")
	quit()
