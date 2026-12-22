extends SceneTree
## Contact study only. Fixture dimensions in metres. Poses are temporary test inputs.
const Arm=preload("res://scripts/rooms/hands.gd")
const Contact=preload("res://scripts/rooms/hand_contact.gd")
var scene:=Node3D.new()
var camera:=Camera3D.new()
var arms:={}
var sockets:={}
var prop:Node3D
var edge:=false
var fixture:Node3D
var gentle:=false
var moment:=0.
var worst:=0.
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	gentle=OS.get_cmdline_user_args().has("gentle")
	call_deferred("run")

func part(base:Node3D,p:Vector3,size:Vector3,color:String,metal:=.0):
	var mesh:=MeshInstance3D.new()
	var box:=BoxMesh.new()
	box.size=size
	mesh.mesh=box
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.metallic=metal
	mat.roughness=.48
	mesh.material_override=mat
	base.add_child(mesh)
	mesh.position=p

func rail(radius:float,width:float):
	var item:=MeshInstance3D.new()
	var cyl:=CylinderMesh.new()
	cyl.top_radius=radius
	cyl.bottom_radius=radius
	cyl.height=width
	item.mesh=cyl
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("c28b47")
	mat.metallic=.48
	mat.roughness=.31
	item.material_override=mat
	prop.add_child(item)
	item.rotation.z=PI*.5

func setup(i:int):
	if prop:prop.free()
	if fixture:fixture.free()
	fixture=Node3D.new()
	scene.add_child(fixture)
	prop=Node3D.new()
	scene.add_child(prop)
	sockets.clear()
	if i==0:
		part(fixture,Vector3(-.11,.013,-.43),Vector3(.175,.028,.185),"192630")
		part(prop,Vector3(0,-.014,0),Vector3(.084,.028,.078),"b33e26")
		part(prop,Vector3(0,-.048,0),Vector3(.055,.04,.06),"25384a")
	elif i==1:
		part(fixture,Vector3(.095,.014,-.43),Vector3(.118,.03,.154),"15242f")
		rail(.016,.14)
		part(prop,Vector3(0,-.093,0),Vector3(.017,.16,.022),"456477",.52)
	else:
		rail(.019,.45)
		for side in [-1,1]:
			part(prop,Vector3(side*.214,-.06,0),Vector3(.018,.12,.025),"526a72",.5)
		part(prop,Vector3(0,-.152,0),Vector3(.48,.085,.22),"324f53")
		part(prop,Vector3(0,-.134,0),Vector3(.485,.008,.224),"c29a69",.6)
	for side in [-1,1]:
		arms[side].visible=i==2 or side==(1 if i==1 else -1)
		if not arms[side].visible:continue
		var mark:=Marker3D.new()
		prop.add_child(mark)
		mark.position=Vector3(.136*side if i==2 else 0.,[.021,.032,.035][i],.018)
		if i==0:
			mark.position.z=0.
			mark.rotation.x=.14
		sockets[side]=Contact.new(mark,[Vector4.ZERO,Vector4(.65,.77,.8,.82),Vector4(.63,.69,.74,.75)][i],[.02,.73,.64][i])

func pose(i:int,t:float):
	var reach:=smoothstep(.08,.96,t)-smoothstep(2.94,3.86,t)
	var grip:=smoothstep(.92,1.38,t)-smoothstep(2.53,2.97,t)
	var move:=smoothstep(1.4,1.88,t)-smoothstep(2.04,2.49,t)
	prop.position=Vector3([-.11,.095,0.][i],[.075,.18,.195][i],-.43)
	if i==0:prop.position.y-=move*.024
	elif i==1:
		prop.rotation.x=.53*move
		prop.position+=prop.basis.y*.17-Vector3.UP*.17
	else:prop.position.y+=move*.09
	var target:=Vector3(prop.position.x,[.085,.15,.135][i],-.407)
	camera.position=target+Vector3([-.23,.28,.065][i],.255,.31)*(1.42 if i==2 else 1.)
	if gentle:camera.position=target+Vector3(.42,.07,-.16)*(1.6 if i==2 else 1.)
	camera.look_at(target)
	for side in sockets:
		var rest:=Transform3D(Basis.IDENTITY,Vector3(.206*side,.105,-.085))
		var arm=arms[side]
		var contact=sockets[side]
		assert(contact.solve(arm,rest,Vector3(.19*side,.27,.048),Vector3(.65*side,-1,.1),reach,grip,.05 if gentle else .085))
		if t>1.4 and t<2.5:
			worst=maxf(worst,arm.global_position.distance_to(contact.marker.global_position))
			assert(worst<.0001)

func run():
	root.add_child(scene)
	scene.add_child(camera)
	camera.near=.015
	camera.fov=47
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("172531")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dfebff")
	env.ambient_light_energy=.57
	camera.environment=env
	var key:=DirectionalLight3D.new()
	scene.add_child(key)
	key.rotation_degrees=Vector3(-54,-28,0)
	key.light_energy=1.42
	key.light_color=Color("ffe3bd")
	key.shadow_enabled=true
	key.directional_shadow_max_distance=3
	part(scene,Vector3(0,-.027,-.43),Vector3(2,.052,1.8),"263b42")
	for side in [-1,1]:
		arms[side]=Arm.new().make(side)
		scene.add_child(arms[side])
	for i in 3:
		setup(i)
		moment=0.
		var checked:=false
		while moment<4.:
			await process_frame
			if Input.is_key_pressed(KEY_Q):
				quit()
				return
			var escape:=Input.is_key_pressed(KEY_ESCAPE)
			if escape and not edge:paused=not paused
			edge=escape
			if paused:continue
			pose(i,moment)
			if gentle and moment>=1.9 and not checked:
				checked=true
				var hand=arms[sockets.keys()[0]]
				var hold:Transform3D=hand.transform
				var load_pose:Transform3D=prop.transform
				paused=true
				for n in 6:await process_frame
				assert(hand.transform==hold and prop.transform==load_pose)
				paused=false
			moment+=1./30.
		print("PASS object ",i," max palm error ",worst)
	quit()
