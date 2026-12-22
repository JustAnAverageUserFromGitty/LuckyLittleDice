extends "res://scripts/rooms/room.gd"
## Disposable studies. The existing room owns capture, pause, sound, camera and return.
var soft:=false
var mats:={}

func setup(color:String,fog:float):
	soft=mild or not game.menus.flashes_ok
	title_out=3.6
	cam.environment.ambient_light_color=Color(color)
	cam.environment.ambient_light_energy=.26
	cam.environment.fog_enabled=true
	cam.environment.fog_density=fog
	cam.environment.fog_light_color=Color("07131b")
	_give_torch()
	torch.light_energy=.85
	torch.spot_range=9.
	torch.spot_angle=41.
	controls_at=.6

func block(p:Vector3,s:Vector3,color:String,texture:="",lit:=0.,parent:Node=null)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	var box:=BoxMesh.new()
	box.size=s
	var id:=color+texture+str(lit)
	if not mats.has(id):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(color)
		mat.roughness=.82
		if texture!="":
			var path:String={"wood":"wooden_planks","stone":"hall","brick":"worn_brick_wall","iron":"ph/rusty_painted_metal/rusty_painted_metal"}[texture]
			var tail:="2k.jpg" if texture=="iron" else ".jpg"
			var suffix:="_diff_" if texture=="iron" else ("_diff" if texture=="stone" else "_Diffuse")
			mat.albedo_texture=load("res://assets/"+path+suffix+tail)
			mat.normal_enabled=true
			mat.normal_texture=load("res://assets/"+path+"_nor_gl"+("_" if texture=="iron" else "")+tail)
			mat.uv1_triplanar=true
			mat.uv1_world_triplanar=true
			mat.uv1_scale=Vector3.ONE*.46
			if texture=="iron":
				mat.metallic=.54
				mat.roughness=.53
		if lit>0:
			mat.emission_enabled=true
			mat.emission=Color(color)
			mat.emission_energy_multiplier=lit
		mats[id]=mat
	box.material=mats[id]
	node.mesh=box
	(parent if parent!=null else view).add_child(node)
	node.position=p
	return node

func sign_at(p:Vector3,words:String,scale_m:=.0025)->Label3D:
	var l:=Label3D.new()
	l.text=words
	l.font_size=52
	l.pixel_size=scale_m
	l.outline_size=5
	l.modulate=Color("ffe5ba")
	view.add_child(l)
	l.position=p
	return l

func fixture(p:Vector3,color:String,power:float):
	block(p,Vector3(.42,.044,.09),color,"",2.)
	_lamp(p+Vector3(0,-.12,.12),color,5.,power)

func _begin():
	_foley("timber",cam.position+Vector3(-2,.8,-4),-23)

func _frame(dt:float):
	if exiting>=0 or t<controls_at:return
	_expose(1.07,dt)
	walk(dt)
	play(dt)

func play(_dt:float):
	pass
