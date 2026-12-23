extends SceneTree
## What he sees of himself in the sun, and the same body from outside: -s tests/own_shadow_look.gd -- shots x   Pictures: user://own_shadow.png
class Him extends Node3D:
	var eye:=1.6
	var torch:=SpotLight3D.new()
	var t:=9.
	var controls_at:=0.
	var exiting:=-1.
	var scare:=-1.
	var yaw:=0.
	var pitch:=0.
	var tread:=0.
	var loose=null
	var cam:=Camera3D.new()
	var arms:={}
var sheet:=Image.create_empty(1920,1080,false,Image.FORMAT_RGB8)
func _init():
	await process_frame
	root.size=Vector2i(1280,720)
	var him:=Him.new()
	root.add_child(him)
	him.add_child(him.torch)
	him.torch.hide()
	him.add_child(him.cam)
	him.cam.position=Vector3(0,1.6,0)
	him.cam.fov=72.
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("b9c6cc")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("9fb4c4")
	env.environment.ambient_light_energy=.55
	root.add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-44,8,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=14.
	root.add_child(sun)
	var floor_:=MeshInstance3D.new()
	floor_.mesh=PlaneMesh.new()
	floor_.mesh.size=Vector2(30,30)
	floor_.material_override=StandardMaterial3D.new()
	floor_.material_override.albedo_color=Color("cfd3cd")
	root.add_child(floor_)
	var own=load("res://scripts/rooms/own_body.gd").new()
	root.add_child(own)
	own.build(him,true)
	him.cam.make_current()
	for k in 70:
		own.frame(him,1/30.)
		await process_frame
	await snap(0)                         # straight ahead
	him.pitch=-.62
	him.cam.rotation.x=-.62
	await go(own,him,30,0.)
	await snap(1)
	him.pitch=-1.2
	him.cam.rotation.x=-1.2
	await go(own,him,30,0.)
	await snap(2)
	him.cam.rotation.x=-.75
	him.pitch=-.75
	await go(own,him,34,1.15)
	await snap(3)
	him.pitch=0.
	await go(own,him,40,0.)
	var out:=Camera3D.new()
	root.add_child(out)
	out.fov=40.
	out.cull_mask=0xFFFFFFFF
	out.look_at_from_position(him.cam.position+Vector3(1.6,.1,-2.9),him.cam.position+Vector3(0,-.75,0))
	out.make_current()
	await go(own,him,3,0.)
	await snap(4)
	out.look_at_from_position(him.cam.position+Vector3(0.,2.9,-2.4),him.cam.position+Vector3(0,-1.6,-1.0))
	await go(own,him,3,0.)
	await snap(5)
	out.fov=17.
	out.look_at_from_position(him.cam.position+Vector3(0,3.4,-3.6),him.cam.position+Vector3(0,-1.6,-1.2))
	await go(own,him,3,0.)
	await snap(6)
	out.look_at_from_position(him.cam.position+Vector3(.3,.0,-3.6),him.cam.position+Vector3(0,-.42,0))
	await go(own,him,3,0.)
	await snap(7)
	sheet.save_png("user://own_shadow.png")
	print("PASS own shadow")
	quit()
func go(own,him,n:int,pace:float):
	for k in n:
		him.cam.position.z-=pace/30.
		him.tread+=PI*pace/.7/30.
		own.frame(him,1/30.)
		await process_frame
func snap(k:int):
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	im.resize(640,360,Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(im,Rect2i(0,0,640,360),Vector2i(k%3*640,k/3*361))
