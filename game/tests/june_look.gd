extends SceneTree
## June (or anybody) on a plain floor under two lamps, to be looked at closely. Pictures in .wipe-check/core/june/.
## Usage: godot --path game -s tests/june_look.gd -- WHO view ...   views: front back side three mitten palm hand head boots walk run
const DIR:="res://../.wipe-check/core/june/"
const HOW:={"june":{"hair_wet":.7,"bone":1.5,"top":"#c2922a","knit":{"wet":.8},"mitten_how":{"wet":.35},"bottom":"#7d8fb0","bottom_weave":1,"bottom_how":{"pattern":3,"second":Color("#d8dce4"),"grid":.042},"hair":"#58371f","skin":"#d3a283"},"dad":{"top":"#39424c","knit":{"low":.84},"bottom":"#2b2f36","hair":"#2b211b","skin":"#b98a6c"}}
var one
var cam:=Camera3D.new()
func _init():
	call_deferred("go")

func go():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var args:=OS.get_cmdline_user_args()
	var world:=Node3D.new()
	root.add_child(world)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("5c6874")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("9db0c4")
	env.environment.ambient_light_energy=.45
	env.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	world.add_child(env)
	for l in [[Vector3(1.6,2.2,2.),"ffd9ae",2.4],[Vector3(-2.,1.6,-1.2),"9fc4ff",1.4]]:
		var lamp:=OmniLight3D.new()
		world.add_child(lamp)
		lamp.position=l[0]
		lamp.light_color=Color(l[1])
		lamp.light_energy=l[2]
		lamp.omni_range=7.
		lamp.shadow_enabled=true
	var ground:=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(12,12)
	world.add_child(ground)
	world.add_child(cam)
	cam.near=.02
	cam.fov=34.
	cam.current=true
	one=preload("res://scripts/rooms/people.gd").new()
	world.add_child(one)
	one.make(args[0],HOW.get(args[0],{}))
	var tall:float=one.bones.get_bone_global_rest(one.bones.find_bone("Head")).origin.y+.2
	for i in 40:one.step(1./30.)
	for v in args.slice(1):
		match v:
			"front":look(Vector3(0,tall*.55,tall*2.),Vector3(0,tall*.5,0))
			"back":look(Vector3(0,tall*.55,-tall*2.),Vector3(0,tall*.5,0))
			"side":look(Vector3(tall*2.,tall*.55,0),Vector3(0,tall*.5,0))
			"three":look(Vector3(tall*.8,tall*.9,tall*1.1),Vector3(0,tall*.62,0))
			"head":look(Vector3(.25,tall*.95,tall*.75),Vector3(0,tall*.82,0))
			"hem":look(Vector3(-.45,.66,-.45),Vector3(-.10,.62,-.03))
			"nape":look(Vector3(.15,tall*.95,-tall*.85),Vector3(0,tall*.76,0))
			"boots":look(Vector3(.4,.35,.7),Vector3(0,.16,.03))
			"mitten","palm","hand":
				var h:Vector3=one.bones.global_transform*one.bones.get_bone_global_pose(one.bones.find_bone("middle_01_"+("r" if v=="hand" else "l"))).origin
				look(h+Vector3(-.32 if v!="mitten" else .34,.06,.14),h)
			"walk","run":
				for k in 8:
					one.position=Vector3(0,0,-1.2)
					one.rotation=Vector3.ZERO
					one.walk_to(Vector3(0,0,40.),1.05 if v=="walk" else 2.9)
					for i in 60+k*3:one.step(1./30.)
					look(one.position+Vector3(tall*2.2,tall*.6,0),one.position+Vector3(0,tall*.5,0))
					await shot(args[0]+"_"+v+str(k))
				continue
		await shot(args[0]+"_"+v)
	print("PASS looked at ",args[0])
	quit(0)

func look(from:Vector3,to:Vector3):
	cam.look_at_from_position(from,to)

func shot(what:String):
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(DIR+what+".png")
