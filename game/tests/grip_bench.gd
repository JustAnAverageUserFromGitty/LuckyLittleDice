extends SceneTree
## The grips of rooms/grips.gd on plain things, from three sides, both hands: user://bench_N.png
##   -s tests/grip_bench.gd -- [pads wrap edge]
const H:=preload("res://scripts/rooms/hands.gd")
const Grips:=preload("res://scripts/rooms/grips.gd")
const Touch:=preload("res://scripts/rooms/touch.gd")
var world:Node3D
var touch

func _init():go()

func go():
	root.size=Vector2i(1280,720)
	world=Node3D.new()
	root.add_child(world)
	var e:=WorldEnvironment.new()
	e.environment=Environment.new()
	e.environment.background_mode=Environment.BG_COLOR
	e.environment.background_color=Color(.23,.25,.28)
	e.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color=Color(.75,.78,.85)
	e.environment.ambient_light_energy=.55
	world.add_child(e)
	var sun:=DirectionalLight3D.new()
	sun.rotation=Vector3(-.9,.6,0)
	sun.light_energy=1.1
	sun.shadow_enabled=true
	world.add_child(sun)
	var cam:=Camera3D.new()
	cam.fov=30
	cam.near=.02
	world.add_child(cam)
	cam.current=true
	touch=Touch.new(null)
	for i in 20:await process_frame
	var list:=[]
	var a:=OS.get_cmdline_user_args()
	if a.is_empty() or a.has("pads"):for w in [.002,.008,.02,.035,.05,.065,.08]:list.append(["pads",w])
	if a.is_empty() or a.has("wrap"):for r in [.004,.009,.014,.02,.028,.036,.045]:list.append(["wrap",r])
	if a.is_empty() or a.has("edge"):for h in [.032,.042,.055]:list.append(["edge",h])
	var sheet:Image=null
	var n:=0
	for q in list:
		var side:=1
		var arm=H.new()
		world.add_child(arm)
		arm.make(side)
		var g:=Grips.pose(q[0],q[1])
		var x:=Vector3(0,0,1) if q[0]=="pads" else Vector3(1,0,0)*(side if q[0]=="wrap" else 1)
		var y:=Vector3(.35,1,0) if q[0]=="pads" else Vector3(0,.35,1) if q[0]=="wrap" else Vector3.UP
		var palm:=Grips.place(touch,arm,side,g,Vector3.ZERO,x,y)
		for f in 4:
			for k in 3:arm._turn(Touch.FINGERS[f]+str(k),-g.bends[f][k],0.)
		for k in 3:arm._turn("thumb"+str(k),-g.bends[4][k],g.bends[4][3] if k==0 else 0.,g.bends[4][4] if k==0 else 0.)
		arm.reach(palm,palm*Vector3(.05*side,-.18,.60),Vector3(.3*side,-1,.2))
		var thing:=MeshInstance3D.new()
		var paint:=StandardMaterial3D.new()
		paint.albedo_color=Color(.75,.45,.25)
		thing.material_override=paint
		if q[0]=="wrap":
			var c:=CylinderMesh.new()
			c.top_radius=q[1]
			c.bottom_radius=q[1]
			c.height=.34
			thing.mesh=c
			thing.rotation.z=PI*.5
		else:
			var b:=BoxMesh.new()
			b.size=Vector3(.10,.06,q[1]) if q[0]=="pads" else Vector3(.12,.09,.26)
			thing.mesh=b
			thing.position=Vector3(0,-.012,0) if q[0]=="pads" else Vector3(-.06,q[1]-.045,0)
		world.add_child(thing)
		for v in 3:
			var from:Vector3=[palm.basis.y*.45+palm.basis.z*.42,palm.basis.x*-.62,palm.basis.y*-.35-palm.basis.z*.45][v]
			var mid:Vector3=palm.origin-palm.basis.y*.03-palm.basis.z*.02
			cam.look_at_from_position(mid+from,mid,palm.basis.y if v>0 else -palm.basis.z)
			for i in 3:await process_frame
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			var h_:=im.get_height()
			im=im.get_region(Rect2i((im.get_width()-h_)/2,0,h_,h_))
			im.resize(300,300,Image.INTERPOLATE_LANCZOS)
			if n%6==0 and v==0:
				if sheet!=null:sheet.save_png("user://bench_%d.png"%(n/6-1))
				sheet=Image.create(1800,900,false,Image.FORMAT_RGB8)
			sheet.blit_rect(im,Rect2i(0,0,300,300),Vector2i(n%6*300,v*300))
		var text:="%s %.3f"%q
		for f in 5:
			var p:=Grips.pad(touch,arm,g.bends,f)
			text+="  %s %s"%[Touch.FINGERS[f],(palm*p[0]).snapped(Vector3.ONE*.001)]
		print("BENCH ",n," ",text)
		n+=1
		arm.queue_free()
		thing.queue_free()
		await process_frame
	sheet.save_png("user://bench_%d.png"%((n-1)/6))
	print("PASS bench ",n)
	quit()
