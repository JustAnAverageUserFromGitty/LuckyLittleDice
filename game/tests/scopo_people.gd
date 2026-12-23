extends SceneTree
## The four people the director asked to see first, in one walk without a cut: a pedestrian, a neighbour who stares, a cyclist, the running man.
##   scopo_people -- shots              pictures (user://sp_NN.jpg)
##   scopo_people -- shots film         all frames, 30 a second (user://f_NNNNN.jpg)
const People:=preload("res://scripts/rooms/people.gd")
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Look:=preload("res://tests/people_look.gd")
var cam:=Camera3D.new()
var kit
var t:=0.
var me:=Vector3(-5.6,0,8.)
var yaw:=0.
var tread:=0.
func who(n:String,at:Vector3,turn:float,more:={}):
	var p=People.new()
	root.add_child(p)
	var how:Dictionary=Look.LOOKS[n].duplicate()
	how.merge(more,true)
	p.make(n,how)
	p.position=at
	p.rotation.y=turn
	return p
func _initialize():
	var args:=OS.get_cmdline_user_args()
	var film:="film" in args
	root.size=Vector2i(1920,1080) if film else Vector2i(1280,720)
	root.msaa_3d=Viewport.MSAA_4X
	await process_frame
	root.add_child(cam)
	cam.fov=63.
	cam.near=.03
	kit=Kit.new(root)
	kit.daylight(cam)
	var w0:=Time.get_ticks_msec()
	kit.lawn(Rect2(-60,-90,120,130))
	kit.box(root,Vector3(0,-.02,-25),Vector3(8,.06,130),kit.mat("asphalt","4a4a4c"))
	for s in [-1,1]:
		kit.box(root,Vector3(s*4.12,.03,-25),Vector3(.18,.13,130),kit.mat("slabs","a09c92"))
		kit.box(root,Vector3(s*5.7,.0,-25),Vector3(1.5,.07,130),kit.mat("slabs","aaa69c"))
	kit.blades(Rect2(-13,-30,6.5,40))
	kit.blades(Rect2(-4.95,-30,.75,40))
	kit.big_house(Vector3(-13.5,0,-2),0.,{"tone":"b9c6cf"})
	kit.big_house(Vector3(-13.5,0,-24),0.,{"wall":"brick","tone":"8a4a3c","shutter":"26352c"})
	kit.big_house(Vector3(13.5,0,-2),PI,{"tone":"d8cfb4","roof":"5c4334"})
	kit.big_house(Vector3(13.5,0,-24),PI,{"tone":"c4cbb8","base":true})
	kit.big_house(Vector3(-13.5,0,-46),0.,{"tone":"dcd6c8"})
	await kit.home(Vector3(13.5,0,-46),PI,{"tone":"c8d2c2"})
	kit.picket(Vector3(-7.2,0,-12.2),Vector3(-7.2,0,-19.5))
	kit.hedge(Vector3(-13.,0,-12.2),Vector3(-7.4,0,-12.2))
	for q in [[-9.6,-9.,0],[9.,-10.,1],[-9.,-33.,2],[9.4,-34.,3],[-10,-56,1],[10,-60,0]]:kit.tree(Vector3(q[0],0,q[1]),q[2],1.25)
	kit.car(Vector3(8.9,.04,4.6),PI*.5)
	kit.mailbox(Vector3(-7.1,0,-4.8),PI*.5)
	print("BUILD ms ",Time.get_ticks_msec()-w0)
	var walker=who("woman_blouse",Vector3(-5.9,.035,-16),0.)
	walker.walk_to(Vector3(-6.05,.035,14),1.28)
	var gardener=who("man_shirt",Vector3(-9.4,.0,-5.2),PI*.62)
	gardener.turning=false
	var rider=who("man_tee",Vector3(1.8,0,-52),0.,{"top":"#2f6f5a"})
	var bike:Dictionary=kit.bicycle(root)
	rider.pose="saddle"
	bike.node.position=Vector3(1.6,.01,-58)
	var still=who("man_still",Vector3(-5.7,.035,-33),PI)
	var all:=[walker,gardener,rider,still]
	var n:=0
	var dt:=1./30.
	var end:=28.
	var hose:=[]
	while t<end:
		t+=dt
		# he walks up the pavement, and looks where one would
		var v:=1.35*smoothstep(0.,1.2,t)*(1.-smoothstep(17.2,18.4,t))
		me.z-=v*dt
		tread+=v*dt*PI/.68
		var eye:=me+Vector3(.012*sin(tread*.5),1.66+.016*cos(tread),0)
		var at:=Vector3(-5.6,1.55,me.z-6.)
		at=at.lerp(walker.head(),smoothstep(1.5,3.,t)*(1.-smoothstep(5.0,6.2,t)))
		at=at.lerp(gardener.head(),smoothstep(6.0,7.4,t)*(1.-smoothstep(12.0,13.4,t)))
		at=at.lerp(rider.head(),smoothstep(12.4,13.8,t)*(1.-smoothstep(17.6,19.,t)))
		at=at.lerp(still.head(),smoothstep(18.2,19.6,t))
		cam.look_at_from_position(eye,at)
		if t>4.4:gardener.watch=eye
		if t>3.6 and t<9.:walker.watch=eye
		else:walker.watch=null
		bike.node.position.z+=5.*dt if t>7.4 else 0.
		kit.ride(bike,rider,dt,5. if t>7.4 else 0.,t>7.4)
		if t>9.5:rider.watch=eye
		if t>21.2:
			still.look.rest="Idle"
			still.watch=eye
			pass
			if still.rotation.y>1. and still.steps_.is_empty() and still._hop<.05:still.face(0.,2.5)
			elif t>24.2:still.walk_to(me+Vector3(0,.035,-.9),6.2)
		# the hose hangs from his right hand
		var hold:Transform3D=gardener.global_transform*Transform3D(Basis(Vector3.UP,PI)*Basis(Vector3.RIGHT,-.35),Vector3(-.20,1.02,.42))
		gardener.hands[-1]={"at":hold,"grip":.8}
		for p in all:p.step(dt)
		if film:
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://f_%05d.jpg"%n,.93)
		elif int(t*30)%45==0:
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://sp_%02d.jpg"%n,.92)
			if n==4:print("DRAW ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		else:continue
		n+=1
	print("PASS scopo people")
	quit()
