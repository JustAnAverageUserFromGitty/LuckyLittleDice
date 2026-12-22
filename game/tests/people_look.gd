extends SceneTree
## Pictures of the people in daylight: from the front, close to the face, and through a walk.  people_look -- shots [names,with,commas]
const People:=preload("res://scripts/rooms/people.gd")
var cam:=Camera3D.new()
var n:=0
func shot(id:String):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://look_%02d_%s.jpg"%[n,id],.92)
	n+=1
func aim(from:Vector3,to:Vector3,fov:float):
	cam.look_at_from_position(from,to)
	cam.fov=fov
func _initialize():
	root.size=Vector2i(1280,720)
	await process_frame
	var env:=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.sky_material=ProceduralSkyMaterial.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy=.8
	env.tonemap_mode=Environment.TONE_MAPPER_AGX
	env.ssao_enabled=true
	cam.environment=env
	root.add_child(cam)
	var sun:=DirectionalLight3D.new()
	sun.rotation=Vector3(-.85,.6,0)
	sun.light_energy=1.7
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=30.
	root.add_child(sun)
	var floor_:=MeshInstance3D.new()
	floor_.mesh=PlaneMesh.new()
	floor_.mesh.size=Vector2(60,60)
	root.add_child(floor_)
	var args:=OS.get_cmdline_user_args()
	var names:Array=Array(args[1].split(",")) if args.size()>1 else People.EXTRA.keys()
	var all:=[]
	for i in names.size():
		var p:=People.new()
		root.add_child(p)
		p.make(names[i],LOOKS.get(names[i],{}))
		p.position.x=(i-(names.size()-1)*.5)*.85
		all.append(p)
	aim(Vector3(0,1.25,names.size()*.75+1.6),Vector3(0,.88,0),40.)
	for k in 40:
		for p in all:p.step(1./30.)
	print("PEOPLE ",all.map(func(p):return [snappedf(p.head().y,.01),snappedf(p.bones.global_position.y,.003)])," pace ",all[0].pace("Walk")," jog ",all[0].pace("Jog_Fwd")," sprint ",all[0].pace("Sprint"))
	await shot("row")
	for p in all:
		p.watch=p.position+Vector3(.16,1.66,1.1)
	for k in 60:
		for p in all:p.step(1./30.)
	for p in all:
		var h:Vector3=p.head()
		aim(h+Vector3(.16,-.01,.62),h+Vector3(0,.0,0),30.)
		p.step(.0)
		await shot("face")
	var w=all[0]
	for k in 4:
		for p in all:
			p.watch=null
			if k==0:
				p.play("Walk",0.)
				p._still=0.
			p.player.seek(p.player.current_animation_length*k/4.,true)
			p.step(.0,false)
		aim(Vector3(2.6,1.2,2.0+names.size()*.4),Vector3(0,.85,0),44.)
		await shot("walk")
	print("PASS people")
	quit()
const LOOKS:={"man_tee":{"top":"#7d2f2b","hair":"#2a1a10"},"woman_scrubs":{"top":"#3f7f8c","bottom":"#3f7f8c","bottom_weave":1,"weave":1,"hair":"#3a2416","shoes":"#d8d8d4","skin":"#d6a88c","eyes":"#4d6a72"},
	"man_shirt":{"top":"#8fa3b8","second":"#ffffff","weave":1,"top_how":{"pattern":3,"second":Color("#dfe6ea"),"grid":.03,"buttons":1.},"bottom":"#8a7a5c","bottom_weave":1,"hair":"#6b5a48","skin":"#d3a184"},
	"man_still":{"top":"#d9d6cc","weave":1,"top_how":{"buttons":1.},"bottom":"#4a4640","bottom_weave":1,"hair":"#4a3626","skin":"#c9a188","eyes":"#5d6f78"},"man_jog":{"top":"#2f5f7a","bottom":"#22262c","bottom_weave":0,"hair":"#15100c","skin":"#7a4f36","shoes":"#c8ccd0"},
	"man_coat":{"top":"#9db0c4","weave":1,"bottom":"#3a3f4a","bottom_weave":3,"hair":"#3b2c20"},"man_gown":{"top":"#a9c4c8","weave":1,"top_how":{"pattern":5,"second":Color("#5d8296"),"grid":.022},"hair":"#8a8078"},
	"woman_blouse":{"top":"#c98a7a","weave":1,"hair":"#7a4a26","shoes":"#6b4a38","skin":"#dcb196","eyes":"#5b7248"},"woman_dress":{"top":"#41618f","weave":1,"top_how":{"pattern":4,"second":Color("#f0e6d2"),"grid":.045},"hair":"#1a120d","skin":"#a8714f","shoes":"#c9b79a"},
	"woman_old":{"top":"#8f7fa0","weave":3,"bottom":"#5b5648","bottom_weave":1,"hair":"#8d8984","skin":"#d9b09a"},"boy":{"top":"#d2a23c","top_how":{"pattern":1,"second":Color("#f2efe4"),"grid":.05},"bottom":"#5f6b4c","bottom_weave":1,"hair":"#5b3a1f","skin":"#dcae92","shoes":"#b04038"},"girl":{"top":"#d77f86","weave":1,"hair":"#8a5a2c","skin":"#e0b59c","shoes":"#e6e2da"}}
