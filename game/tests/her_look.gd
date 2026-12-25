extends SceneTree
## The spider of F042 by herself: standing, walking on the floor, going up a wall and under a roof.  -s tests/her_look.gd -- [stand walk wall dead]
var view:Node3D
var cam:=Camera3D.new()
var her
var n_:=0
var where:=OS.get_user_data_dir()+"/"
func _initialize():run()
func shot(id:String):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(where+"her_%02d_%s.jpg"%[n_,id],.9)
	n_+=1
func eye(from:Vector3,to:Vector3,fov:=50.):
	cam.look_at_from_position(from,to)
	cam.fov=fov
func surf(p:Vector3,up:Vector3)->Array:
	var best:=[]
	var by:=99.
	for q in [[Vector3.ZERO,Vector3.UP],[Vector3(2.2,0,0),Vector3.LEFT],[Vector3(0,2.6,0),Vector3.DOWN]]:
		if (q[1] as Vector3).dot(up)<-.3:continue
		var d:float=(p-q[0]).dot(q[1])
		var at:Vector3=p-q[1]*d
		if at.y<-.01 or at.y>2.61 or at.x>2.21:continue
		if absf(d)<by:
			by=absf(d)
			best=[at,q[1]]
	return best
func run():
	view=Node3D.new()
	root.add_child(view)
	view.add_child(cam)
	var e:=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("20242a")
	e.ambient_light_color=Color("8a9ab0")
	e.ambient_light_energy=.35
	e.ssao_enabled=true
	e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	cam.environment=e
	cam.near=.03
	var lamp:=SpotLight3D.new()
	view.add_child(lamp)
	lamp.look_at_from_position(Vector3(-1.4,2.4,-1.8),Vector3.ZERO)
	lamp.light_energy=5.
	lamp.spot_range=8.
	lamp.spot_angle=50.
	lamp.light_color=Color("ffd2a0")
	lamp.shadow_enabled=true
	for q in [[Vector3(6,.1,6),Vector3(0,-.05,0)],[Vector3(.1,3,6),Vector3(2.25,1.3,0)],[Vector3(6,.1,6),Vector3(0,2.68,0)]]:
		var m:=MeshInstance3D.new()
		var b:=BoxMesh.new()
		b.size=q[0]
		m.mesh=b
		m.position=q[1]
		var s:=StandardMaterial3D.new()
		s.albedo_color=Color("6a665e")
		m.material_override=s
		if q[1].y>2.:m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		view.add_child(m)
	her=load("res://scripts/rooms/f042_her.gd").new({"view":view})
	her.surface=surf
	her.show(true)
	her.put(Vector3.ZERO,Vector3.UP,Vector3.FORWARD)
	her.frame(.01)
	var a:=OS.get_cmdline_user_args()
	if a.is_empty() or a.has("stand"):
		eye(Vector3(-1.25,.95,-1.5),Vector3(0,.25,0))
		await shot("three")
		eye(Vector3(0,.35,-1.25),Vector3(0,.27,0),40.)
		await shot("front")
		eye(Vector3(.04,.36,-.66),Vector3(0,.29,-.1),40.)
		await shot("face")
		eye(Vector3(.8,1.3,1.0),Vector3(0,.3,.25),40.)
		await shot("back")
		eye(Vector3(0,2.3,.02),Vector3(0,0,0),60.)
		await shot("top")
		eye(Vector3(1.9,.35,.1),Vector3(0,.3,.1),50.)
		await shot("side")
		her.raise_to=1.
		her.tilt_to=.5
		her.gape_to=1.
		for k in 30:her.frame(1./30.)
		eye(Vector3(.25,.45,-1.6),Vector3(0,.55,0),55.)
		await shot("threat")
		her.raise_to=0.
		her.tilt_to=0.
		her.gape_to=0.
	if a.is_empty() or a.has("wall"):
		her.put(Vector3(-1.3,0,.4),Vector3.UP,Vector3.RIGHT)
		her.go([[Vector3(1.55,0,.2),Vector3.UP],[Vector3(2.2,.65,.1),Vector3.LEFT],[Vector3(2.2,1.9,0),Vector3.LEFT],[Vector3(1.5,2.6,0),Vector3.DOWN],[Vector3(-1.,2.6,-.2),Vector3.DOWN]],1.5)
		eye(Vector3(-1.6,1.2,-3.),Vector3(.6,1.2,0),62.)
		for k in 14:
			for i in 7:her.frame(1./30.)
			await shot("wall")
	if a.is_empty() or a.has("dead"):
		her.put(Vector3.ZERO,Vector3.UP,Vector3.FORWARD)
		her.tall_to=.14
		eye(Vector3(-1.1,.9,-1.2),Vector3(0,.15,0))
		for k in 4:
			for i in 10:
				her.curl=minf(1.,her.curl+.03)
				her.frame(1./30.)
			await shot("dead")
	print("PASS her look ",n_)
	quit(0)
