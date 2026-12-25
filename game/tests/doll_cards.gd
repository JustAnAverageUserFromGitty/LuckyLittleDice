extends "res://tests/scopo_play.gd"
## Five of June's dolls as small pictures for the dice table (rooms/ui_in.gd "dolls"): photographed from the room itself, so they are the same ones.
##   -s tests/doll_cards.gd -- F032 write      -> res://assets/attic/table_dolls.res: five side by side, 84 high with shut eyes, 84 with open eyes, 230 high
const SIZES:=[[38,84,true],[38,84,false],[104,230,false]]
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room("F032",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.:await process_frame
	r.set_process(false)
	var keep:=[]
	for q in r.view.find_children("*","MultiMeshInstance3D",true,false):keep.append(q)
	for q in r.view.find_children("*","GeometryInstance3D",true,false):if not q in keep:q.hide()
	for q in r.view.find_children("*","Light3D",true,false):q.hide()
	for q in r.view.find_children("*","WorldEnvironment",true,false):q.queue_free()
	var shop:=SubViewport.new()
	shop.transparent_bg=true
	shop.world_3d=r.view.find_world_3d()
	shop.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	shop.msaa_3d=Viewport.MSAA_4X
	root.add_child(shop)
	var env:=Environment.new()
	env.background_mode=Environment.BG_CLEAR_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("8a7f86")
	env.ambient_light_energy=.75
	var eye_:=Camera3D.new()
	eye_.environment=env
	eye_.projection=Camera3D.PROJECTION_ORTHOGONAL
	eye_.near=.02
	eye_.far=1.1
	shop.add_child(eye_)
	eye_.make_current()
	var key_:=DirectionalLight3D.new()
	key_.light_color=Color("ffe2b8")
	key_.light_energy=1.15
	key_.rotation=Vector3(-.75,.55,0)
	shop.add_child(key_)
	var out:=Image.create_empty(520,84*2+230,false,Image.FORMAT_RGBA8)
	var y:=0
	for size in SIZES:
		for i in 5:
			var id:int=r.crowd.ON_SILL+i
			for k in r.crowd.who.size():
				r.crowd.who[k].next={}
				r.crowd.who[k].how=r.crowd.STAND if k==id else r.crowd.GONE
				r.crowd._lay(k)
			r.crowd.shut(id,1. if size[2] else 0.)
			var p:Vector3=r.crowd.who[id].p
			var tall:float=.62*float(r.crowd.HOME[id][3])
			r.crowd.look(id,p+Vector3(0,tall*.84,2.))
			for k in 4:r.crowd.frame(.2)
			shop.size=Vector2i(size[0],size[1])*4
			eye_.size=tall*1.10
			eye_.position=p+Vector3(0,tall*.53,1.)
			for k in 4:await process_frame
			await RenderingServer.frame_post_draw
			var pic:=shop.get_texture().get_image()
			pic.convert(Image.FORMAT_RGBA8)
			pic.resize(size[0],size[1],Image.INTERPOLATE_LANCZOS)
			# as hard at the edge as everything else on that table
			for v in pic.get_height():
				for u in pic.get_width():
					var c:=pic.get_pixel(u,v)
					c.a=float(c.a>.5)
					pic.set_pixel(u,v,c)
			out.blit_rect(pic,Rect2i(Vector2i.ZERO,pic.get_size()),Vector2i(i*104,y))
		y+=size[1]
	out.save_png("user://table_dolls.png")
	if args.has("write"):check(ResourceSaver.save(ImageTexture.create_from_image(out),"res://assets/attic/table_dolls.res",ResourceSaver.FLAG_COMPRESS)==OK,"kept")
	print("PASS cards")
	quit()
