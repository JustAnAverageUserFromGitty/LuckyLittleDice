extends SceneTree
## Pictures of Pip's arms, for looking at: -s tests/paw_look.gd -- shots [level|all] [wave|poses|wipe ROUTE]
var m
var sheet: Image
var n:=0
func snap(box:Rect2i,cols:int,cell:Vector2i):
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	var k:=im.get_width()/640.
	im=im.get_region(Rect2i(Vector2(box.position)*k,Vector2(box.size)*k))
	im.resize(cell.x,cell.y,Image.INTERPOLATE_LANCZOS)
	if sheet==null:sheet=Image.create_empty(cell.x*cols,cell.y*8,false,Image.FORMAT_RGB8)
	if n<cols*8:sheet.blit_rect(im,Rect2i(Vector2i.ZERO,cell),Vector2i(n%cols,n/cols)*cell)
	n+=1
func whole(name_:String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://%s.png"%name_)
func done(name_:String,cols:int,cell:Vector2i):
	sheet.get_region(Rect2i(0,0,cell.x*cols,cell.y*ceili(minf(n,cols*8)/float(cols)))).save_png("user://%s.png"%name_)
	sheet=null
	n=0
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
	m.menus.outside_ok=false
	m.tut=-1
	Engine.time_scale=1.
	for i in 90:await process_frame
	if a[1]=="wipe":
		m.hz.answers.merge({"blood":.5,"flood":.3,"wounds":1,"sewn":1},true)
		m.pip_detail=int(a[3]) if a.size()>3 else 2
		assert(m.morph.begin_wipe())
		var w=m.morph.wipe
		w.route=a[2]
		if a[2]=="other":w.lines=["Many hands, light work.","Someone taught me that.","...","Both of mine are over here."]
		var k:=0
		var every:=int(a[4]) if a.size()>4 else 26
		var from:=int(a[5]) if a.size()>5 else 20
		while is_instance_valid(w) and w.active and k<1100 and n<40:
			m.pip_detail=int(a[3]) if a.size()>3 else 2
			if k>=from and k%every==0:await snap(Rect2i(0,0,640,360) if every>7 else Rect2i(w.spot-Vector2(130,95),Vector2i(260,190)),5,Vector2i(384,216) if every>7 else Vector2i(380,278))
			if a.has("dots"):
				if not w.has_meta("dots"):
					var d:=Node2D.new()
					w.add_child(d)
					w.set_meta("dots",d)
					d.draw.connect(func():
						for q in w.arms[0][1].tips:d.draw_circle(q,.6,Color.BLUE))
				w.get_meta("dots").queue_redraw()
			if a.has("big") and k in [150,230,330]:await whole("big%d"%k)
			await process_frame
			k+=1
		done("wipe_%s"%a[2],5,Vector2i(384,216) if every>7 else Vector2i(380,278))
	else:
		var t=m.touch
		for level in ([0,1,2,3,4] if a[1]=="all" else [int(a[1])]):
			var kinds:Array=[a[2]] if a.size()>2 else ["wave","rub","hush","press","guard","peek"]
			for g in kinds:
				m.pip_detail=level
				t.start(["look","A","first",[["happy",2.4]],g,[]],true)
				t.gesture_length=2.4
				t.long=2.6
				if n==0:print("table ",t.at_table()," paws ",t.paws.size())
				var steps:=140 if kinds.size()==1 else 60
				for k in steps:
					m.pip_detail=level
					await process_frame
					if (kinds.size()==1 and k>=2 and k%(6 if a[1]!="all" else 16)==0) or k==34 and kinds.size()>1:
						var c:Vector2=m.pip_rect.global_position
						await snap(Rect2i(c-Vector2(4,14),Vector2i(90,84)),6 if kinds.size()>1 or a[1]!="all" else 8,Vector2i(300,280))
				t.stop()
				for k in 20:await process_frame
		done("paws",6 if a.size()<3 or a[1]!="all" else 8,Vector2i(300,280))
	print("PASS paw_look")
	quit()
