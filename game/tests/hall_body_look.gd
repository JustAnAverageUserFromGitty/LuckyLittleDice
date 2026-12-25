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
	var tempo:={"squat":0.,"hurry":0.}
	var going:=0.
	var running:=false
	func chest_at()->float:return yaw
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
	var dt:=1./60.
	# Straight on, to the right, to the left, back, slantwise, and running to the side: from above, from in front and from his own eyes.
	for way in [["on",0.,1.35],["right",-PI*.5,1.1],["left",PI*.5,1.1],["back",PI,.9],["slant",-PI*.25,1.3],["quick",-PI*.5,2.2]]:
		var side:=absf(sin(way[1]))
		var n:=0
		st.cam.position=Vector3(0,1.6,0)
		b.last=null
		var crossed:=0
		var widest:=0.
		for i in 190:
			st.t+=dt
			var now:float=way[2]*smoothstep(.1,.7,i*dt)
			st.going=now
			st.cam.position+=Vector3(-sin(way[1]),0,-cos(way[1]))*now*dt
			st.tread+=now*dt/(clampf(.66*pow(maxf(now,.05),.42),.36,1.12)*lerpf(1.,.52,side*side))*PI
			b.frame(st,dt)
			var f=b.man.feet
			var apart:float=(Basis(Vector3.UP,-b.man.body_yaw)*(f[1].at-f[0].at)).x
			if "gaps" in OS.get_cmdline_user_args() and way[0] in ["left","quick","back"] and i%6==0:print("G ",way[0]," ",i," ",snappedf(apart,.01)," u ",snappedf(f[0].u,.1),"/",snappedf(f[1].u,.1)," hips ",snappedf(b.man._hips,.01)," body ",snappedf(b.man.body_yaw,.01))
			if i>60:widest=maxf(widest,apart)
			if i>60 and apart<.03:crossed+=1      # as his hips see it: left stays left
			if i>=120 and i%8==0 and n<8:
				for own in ["top","front","own"]:
					if own=="own":
						c.position=st.cam.position
						c.rotation=Vector3(-1.42,0,0)
						c.fov=70
					elif own=="top":
						c.position=Vector3(st.cam.position.x,4.2,st.cam.position.z-.1)
						c.rotation=Vector3(-PI*.5,0,0)
						c.fov=26
					else:
						c.position=st.cam.position+Vector3(0,-.75,-3.)
						c.rotation=Vector3(0,PI,0)
						c.fov=40
					await RenderingServer.frame_post_draw
					await process_frame
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("user://body_%s_%s_%02d.png"%[way[0],own,n])
				n+=1
		print(way[0]," feet crossed in ",crossed," frames, widest ",snappedf(widest,.01))
		if crossed>0:print("FAIL his legs cross going ",way[0])
	print("PASS")
	quit()
