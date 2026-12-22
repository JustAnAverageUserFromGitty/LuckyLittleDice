extends SceneTree
## The player's own body from outside and from its own eyes, in plain light, walking on the spot of a treadmill.
const Own:=preload("res://scripts/rooms/own_body.gd")
class Stub:
	var loose=null
	var eye:=1.6
	var torch:=SpotLight3D.new()
	var t:=5.
	var controls_at:=0.
	var exiting:=-1.
	var scare:=-1.
	var yaw:=0.
	var pitch:=0.
	var tread:=0.
	var cam:=Node3D.new()
func _init():
	await process_frame
	var st:=Stub.new()
	var w:=Node3D.new()
	root.add_child(w)
	var sun:=DirectionalLight3D.new()
	w.add_child(sun)
	sun.rotation=Vector3(-.8,.6,0)
	sun.shadow_enabled=true
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("667078")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color.WHITE
	env.environment.ambient_light_energy=.5
	w.add_child(env)
	var floor_:=MeshInstance3D.new()
	floor_.mesh=PlaneMesh.new()
	floor_.mesh.size=Vector2(20,20)
	w.add_child(floor_)
	w.add_child(st.cam)
	var b=Own.new()
	w.add_child(b)
	b.build(st,true)
	var c:=Camera3D.new()
	w.add_child(c)
	c.current=true
	var v:float=1.35
	var len:=.75
	var dt:=1./60.
	st.cam.position=Vector3(0,1.6,0)
	var n:=0
	for i in 200:
		st.t+=dt
		var now:=v*smoothstep(.2,.8,i*dt)
		st.cam.position.z-=now*dt
		st.tread+=now*dt/len*PI
		b.frame(st,dt)
		if i>=100 and i%7==0 and n<12:
			for own in [false,true]:
				if own:
					c.position=st.cam.position
					c.rotation=Vector3(-1.0,0,0)
					c.fov=63
				else:
					c.position=st.cam.position+Vector3(2.7,-.75,0)
					c.rotation=Vector3(0,PI/2,0)
					c.fov=45
				for k in 2:await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://body_%s_%02d.png"%["own" if own else "side",n])
			n+=1
	print("PASS")
	quit()
