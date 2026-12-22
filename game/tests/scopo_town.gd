extends SceneTree
## Looks at the whole neighbourhood and everyone in it: before and after they notice.  scopo_town -- shots x [from [to]]
const Town:=preload("res://scripts/rooms/scopo_town.gd")
func _initialize():
	root.size=Vector2i(1280,720)
	root.msaa_3d=Viewport.MSAA_4X
	await process_frame
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.fov=60.
	cam.near=.03
	var w0:=Time.get_ticks_msec()
	var town=Town.new(root)
	town.build(cam)
	var w1:=Time.get_ticks_msec()
	town.populate()
	print("BUILD ms ",w1-w0," people ms ",Time.get_ticks_msec()-w1," folk ",town.folk.size())
	# where from, what at
	var views:=[[Vector3(-5.6,1.65,0),Vector3(-9.,1.,-12)],[Vector3(-7.2,1.6,-10.),Vector3(-10.0,1.0,-12.6)],[Vector3(6.4,1.6,-11.),Vector3(9.4,1.1,-13.8)],[Vector3(6.6,1.6,-13.),Vector3(14.,4.4,-12.6)],[Vector3(7.,1.5,-23.6),Vector3(9.6,.4,-25.6)],[Vector3(-8.6,1.4,-34.),Vector3(-10.9,.9,-35.6)],[Vector3(-7.4,1.6,-5.0),Vector3(-9.1,.95,-6.6)],[Vector3(-8.2,1.5,-47.8),Vector3(-10.4,.8,-49.7)],
		[Vector3(-1,1.65,-66),Vector3(-3,1.,-85)],[Vector3(-7.5,1.5,-75.4),Vector3(-9.5,1.,-79.2)],[Vector3(-4.6,1.4,-83.6),Vector3(-6.6,.6,-87.)],[Vector3(7.,1.6,-74.),Vector3(9.4,1.,-78.)],[Vector3(5.8,1.5,-87.2),Vector3(8.2,.4,-89.4)],[Vector3(2.,1.5,-82.6),Vector3(5.,.9,-82.)],[Vector3(-8.4,1.7,-86.4),Vector3(-11.6,1.6,-90.)],[Vector3(5.6,1.5,-37.),Vector3(2.9,.6,-34.)],[Vector3(4.,1.5,5.),Vector3(9.4,.6,1.6)],[Vector3(-15.,1.6,6.),Vector3(-18.,1.,3.)],[Vector3(-17.,1.6,6.),Vector3(-13.5,1.4,3.1)]]
	var args:=OS.get_cmdline_user_args()
	if args.size()>2:views=Array(args[2].split(",")).map(func(q):return views[int(q)])
	var n:=0
	for round_ in 2:
		if round_==1:
			for f in town.folk:f.notice()
		for i in views.size():
			var v:Array=views[i]
			cam.look_at_from_position(v[0],v[1])
			for k in (75 if round_==1 and i==0 else 8):
				for f in town.folk:
					f.owed=0.
					f.turn=5
					f.frame(1./30.,v[0])
					if f.every>1 and k%2==0:pass
				town.cycle(1./30.,4.4,v[0] if round_==1 else null)
				town.stranger.step(1./30.)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://town_%02d.jpg"%n,.9)
			if i in [0,8]:print("DRAW ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			n+=1
	var t0:=Time.get_ticks_usec()
	for k in 30:
		for f in town.folk:f.p.step(1./60.)
	print("STEP usec for one person ",(Time.get_ticks_usec()-t0)/30/town.folk.size())
	print("PASS town")
	quit()
