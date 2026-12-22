extends SceneTree
## One man on a lawn, seen close from the side and from the front: how he turns round and how he breaks into a run.
## -- side|front shots x [fine]   pictures user://run_N.png, forty-odd moments; prints what the body does.   -- film: both, one after the other
const People:=preload("res://scripts/rooms/people.gd")
var p
var cam:Camera3D
func _init():go.call_deferred()
func go():
	var args:=OS.get_cmdline_user_args()
	var front:=args.has("front")
	root.size=Vector2i(1280,720)
	var w:=Node3D.new()
	root.add_child(w)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("9fb0b8")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color(.6,.62,.66)
	w.add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation=Vector3(-.9,.6,0)
	sun.shadow_enabled=true
	w.add_child(sun)
	for i in 90:                                 # a floor one can measure on: every slab is half a metre
		var m:=MeshInstance3D.new()
		m.mesh=BoxMesh.new()
		m.mesh.size=Vector3(3.,.02,.49)
		m.position=Vector3(0,-.01,-2.+i*.5)
		m.material_override=StandardMaterial3D.new()
		m.material_override.albedo_color=Color("6f7f62") if i%2==0 else Color("64745a")
		w.add_child(m)
	p=People.new()
	w.add_child(p)
	p.make("man_still",{"seed":3})
	p.look.restless=0.
	p.rotation.y=PI
	cam=Camera3D.new()
	cam.fov=34.
	w.add_child(cam)
	for i in 60:p.step(1./60.)
	var eye:=Vector3(0,1.55,12.)
	var k:=0
	var n:=0
	var sheet:Image=null
	var dt:=1./60.
	var u:=0.
	var last:=0.
	if args.has("film"):
		for view in [false,true]:
			front=view
			p.queue_free()
			p=People.new()
			w.add_child(p)
			p.make("man_still",{"seed":3})
			p.look.restless=0.
			p.rotation.y=PI
			for i in 60:p.step(1./60.)
			u=0.
			while u<4.9:
				u+=1./30.
				act(u,1./30.,eye)
				for i in 2:p.step(1./60.)
				place(front)
				await process_frame
		print("PASS run_look")
		quit()
		return
	while u<4.6:
		u+=dt
		act(u,dt,eye)
		p.step(dt)
		place(front)
		if u>=last:
			last+=.1 if not args.has("fine") or u<2.36 or u>3. else .04
			await process_frame
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			var q:=float(im.get_height())/720.
			im=im.get_region(Rect2i(int(im.get_width()*.5-240*q),int(20*q),int(480*q),int(690*q)))
			im.resize(240,345)
			if n%16==0:sheet=Image.create(240*8,345*2,false,Image.FORMAT_RGB8)
			sheet.blit_rect(im,Rect2i(0,0,240,345),Vector2i(n%8*240,n/8%2*345))
			n+=1
			if n%16==0:
				sheet.save_png("user://run_%d.png"%k)
				k+=1
			print("U %.2f yaw %4d head %4d v %.2f clip %s"%[u,rad_to_deg(p.rotation.y),rad_to_deg(p._head.x),p.velocity,p.clip])
	if n%16!=0:sheet.save_png("user://run_%d.png"%k)
	print("PASS run_look")
	quit()
func place(front:bool):
	var c:Vector3=p.global_position*Vector3(0,0,1)
	cam.position=c+(Vector3(4.6,1.15,0) if not front else Vector3(.9,1.25,4.6))
	cam.look_at(c+Vector3(0,.92,0))
func act(u:float,dt:float,eye:Vector3):
	if u<=dt*1.5:
		p.watch=eye
		p.calm=.15
		p.face(0.,1.9)
	if u>1.95 and p._back.is_empty() and p.brace==0.:p.ready_()
	if u>1.95 and u<2.45:p.brace=smoothstep(1.95,2.32,u)
	if u>2.42:                               # as in scopo.gd
		p.walk_to(eye+Vector3(0,0,20),6.)
