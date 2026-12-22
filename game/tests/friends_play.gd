extends SceneTree
## The ones who are left, on the real table: every gesture with nobody to answer it, the win that stops at a gap, and Pip trying to copy.
## -- shots | film | (checks). A pretend loss in a throwaway save; the previews' own signals start everything.
var m
var args:=OS.get_cmdline_user_args()
var n:=0
var strips:=[]
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)
func secs(s:float,every:=0.):
	var to:float=m.t_time+s
	var next:float=m.t_time
	while m.t_time<to:
		m.glow=80.
		await process_frame
		if every>0. and args.has("shots") and m.t_time>=next:
			next+=every
			await RenderingServer.frame_post_draw
			var im:Image=root.get_texture().get_image()
			var f:float=im.get_width()/640.
			im=im.get_region(Rect2i(Vector2i(Vector2(20,180)*f),Vector2i(Vector2(408,50)*f)))
			im.resize(1224,150,Image.INTERPOLATE_NEAREST)
			im.save_png("user://sv_%03d.png"%n)
			n+=1
func lose(gone:Array):
	for i in 5:
		m.hz.fade[i]=3 if i in gone else 0
		m.hz.meta.erase("died_%d"%i)
		if i in gone:m.hz.meta.append("died_%d"%i)
	m._rebuild_faces()
	m.collapse.refresh_photo(m)
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.text_speed=45.
	for k in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.memory,m.campaign,m.clock,m.morph]:
		if k is Node:k.set_process(false)
	m.do_roll()
	while m.busy:await process_frame
	m.friendship.configure(m,true)
	m.collapse.configure(m,true)
	var F=m.friend_acts
	F.idle_at=999.
	for row in [[0,1,"Bo bows. Tilly used to answer."],[1,0,"Tilly hops twice. The second one was for two."],[2,4,"Mags counts to three. Nib said four."],[3,2,"Biscuit thumps twice, and listens."],[4,3,"Nib turns to Biscuit's seat."]]:
		lose([row[1]])
		check(m.friendship.available(m,row[0]) and not m.friendship.available(m,row[1]),"seats %s"%[row])
		if args.has("film"):
			m.say(row[2],"normal")
			await secs(2.6)
		m.friendship.ritual.emit(row[0],row[1],true)
		await secs(1.2,.3)
		check(F.busy(row[0]) and not F.busy(row[1]),"only the one who is left moves %s"%[row])
		await secs(4.3,.3)
		check(F.now.is_empty(),"and stops %s"%[row])
	if args.has("film"):
		lose([])
		m.say("With an answer, it was like this.","happy")
		await secs(2.4)
		m.friendship.ritual.emit(3,4,false)
		await secs(4.)
	lose([3])
	if args.has("film"):
		m.say("A win goes along the row. It stops at the gap.","happy")
		await secs(2.4)
	F.waves=0
	for i in 5:if m.friendship.available(m,i):m.friendship.motion.emit(i,"celebrate")
	await secs(3.4,.25)
	check(F.now.is_empty(),"the win ends")
	for k in 3:
		if args.has("film"):
			m.say(["Woof?!","That's how it went, right?","Like this. Like..."][k],"happy" if k<2 else "worried")
			await secs(1.4)
		m.collapse.imitation.emit(3,k+1)
		check(m.alive.act=="thump","Pip tries")
		await secs(3.2,.3)
		check(m.alive.act=="","and gives up")
	m.menus.flashes_ok=false
	m.friendship.ritual.emit(4,3,true)
	await secs(1.5)
	check(F.now.is_empty(),"reduced effects: nobody moves")
	m.menus.flashes_ok=true
	m.collapse.configure(m,false)
	m.friendship.configure(m,false)
	print("PASS friends play")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
