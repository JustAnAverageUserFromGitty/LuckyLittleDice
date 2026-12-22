extends SceneTree
## Every gesture Pip makes with its hands, close up: -s tests/alive_hands.gd -- STAGE_RUNS [wounds sewn] [only=peek,wave]
var m
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var a:=OS.get_cmdline_user_args()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.morph.set_process(false)
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock]:
		if n is Node:n.set_process(false)
	m.runs=int(a[0]) if a.size() else 1
	m.hz.answers.merge({"group_photo":true,"fake_end":true,"story":0.},true)
	for k in ["admitted","devlog","fakeend"]:
		if not m.hz.meta.has(k):m.hz.meta.append(k)
	if a.size()>2:
		m.alive.preview={"wounds":int(a[1]),"sewn":int(a[2])}
	m._rebuild_faces()
	m.do_roll()
	while m.busy:await process_frame
	var to:float=m.t_time+1.2
	while m.t_time<to:await process_frame
	var only:=""
	for x in a:
		if x.begins_with("only="):only=x.substr(5)
	var T=m.touch
	for g in ["peek","hide","wave","rub","hush","guard","press","hold","push"]:
		if only!="" and not g in only.split(","):continue
		var e:=InputEventMouseMotion.new()
		e.position=Vector2(66,84)
		root.push_input(e,true)
		T.mouse=Vector2(66,84)
		T.start(["x_"+g,"A","any",[["watch",2.6]],g,[]],true)
		for k in 6:
			var until:float=[.10,.28,.55,1.1,1.6,2.45][k]*T.MOOD[T.stage()]
			while not T.now.is_empty() and T.t<until:await process_frame
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			var s:=im.get_width()/640.
			var c:Vector2=m.pip_rect.get_global_rect().get_center()
			im.get_region(Rect2i(Vector2i((c-Vector2(58,52))*s),Vector2i(Vector2(116,112)*s))).save_png("user://hand_%s_%d.png"%[g,k])
		while not T.now.is_empty():await process_frame
	print("PASS form ",m.alive.form," phase ",m.morph._hand_phase())
	quit()
