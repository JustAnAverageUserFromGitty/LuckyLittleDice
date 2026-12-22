extends "res://scripts/rooms/alpha_room.gd"
## The dressing room of "Next in the Mirror": furniture, materials, paired lamps, the clock.
## f095.gd is what happens in it. Model: tools/build_dressing.py. Mirror: looking_glass.gd.
const Glass:=preload("res://scripts/rooms/looking_glass.gd")
var glass:=Glass.new()
var props:Node3D
var twins:={}               # name: the copy that exists only in the glass
var lamps:=[]               # [light here, light there, strength, which lamp]
var bulbs:=[]               # [bulb here, bulb there, side, number]
var opal:=[]
var lit:=0.                 # the table lamps
var lit_at:=-9.
var power:=Vector2.ONE      # room, glass
var power_to:=Vector2.ONE
var dark_until:=-9.
var door_open:=Vector2.ZERO # here, there
var door_to:=Vector2.ZERO
var tick:=0.
var told:={}                # what has changed in the glass

func piece(n:String)->Node3D:return props.get_node(n)

func furnish():
	props=load("res://assets/dressing/dressing.glb").instantiate()
	view.add_child(props)
	for part in props.find_children("*","MeshInstance3D",true,false):
		for i in part.mesh.get_surface_count():part.set_surface_override_material(i,_stuff(str(part.mesh.surface_get_material(i).resource_name)))
	for n in ["Door","LockerDoor","Hour","Minute","Shade"]:_twin(n)
	_lights()

## A second copy that only exists in the glass. They agree until the room says otherwise.
func _twin(n:String):
	var here:=piece(n)
	var there:Node3D=here.duplicate()
	there.name=n+"There"
	props.add_child(there)
	glass.only_here(here)
	glass.only_there(there)
	twins[n]=there

const TIMBER:={"varnish":["3a1b0e","6b4426",1.,.62,.62],"rawwood":["8f6b45","8a6743",1.,.16,.2],"floor":["5d3a22","7d6043",1.,.46,.85],
	"paint":["a79f86","6d5238",.10,.40,.55],"child":["a8573f","8a6743",.14,.44,1.],"ivory":["cfc3a1","b5a988",0.,.6,.1],"steel":["66766a","4a3225",0.,.42,.42],"plaster":["b1a692","8d8371",0.,.08,.25],"wall":["8d8468","5f6a55",0.,.1,0.]}
const PLAIN:={"brass":["a97b3c",.95,.34],"rawbrass":["8c6a3b",.9,.48],"tin":["8c8f90",.95,.30],"dark":["15110f",0.,.55],"cushion":["1f1b1a",0.,.82],
	"ceramic":["c9c2b0",0.,.20],"paper":["cfc4a6",0.,.9],"tissue":["d8d3c8",0.,.95],"red":["a3261d",0.,.6],"cloth1":["2f3d4c",0.,.75],"cloth2":["4e5a4c",0.,.8],
	"face":["cdbf9c",0.,.4],"string":["8f7c5c",0.,1.],"rug":["4b2c2c",0.,1.],"bulb":["fff0d8",0.,.12],"opal":["d9d4c4",0.,.12]}

func _stuff(id:String)->Material:
	if mats.has(id):return mats[id]
	if TIMBER.has(id):
		var m:=ShaderMaterial.new()
		m.shader=preload("res://scripts/rooms/joinery.gdshader")
		var v:Array=TIMBER[id]
		for k in [["tone",Color(v[0])],["under",Color(v[1])],["grain",v[2]],["gloss",v[3]],["wear",v[4]],["paper",1. if id=="wall" else 0.],["plank",.12 if v[2]>.5 else .02]]:m.set_shader_parameter(k[0],k[1])
		mats[id]=m
		return m
	var s:=StandardMaterial3D.new()
	var w:Array=PLAIN.get(id,["808080",0.,.7])
	s.albedo_color=Color(w[0])
	s.metallic=w[1]
	s.roughness=w[2]
	if id=="bulb" or id=="opal":
		s.emission_enabled=true
		s.emission=Color("ffb066") if id=="bulb" else Color("ffdca8")
		s.emission_energy_multiplier=0.
		return s                     # each lamp keeps its own
	if id in ["tin","rug"]:
		s.normal_enabled=true
		s.normal_texture=_noise(.22,5.) if id=="rug" else load("res://assets/ph/rusty_painted_metal/rusty_painted_metal_nor_gl_2k.jpg")
		s.normal_scale=1. if id=="rug" else .35
		s.uv1_triplanar=true
		s.uv1_world_triplanar=id!="rug"
		s.uv1_scale=Vector3.ONE*(14. if id=="rug" else 1.4)
	mats[id]=s
	return s

func _noise(often:float,bump:float)->NoiseTexture2D:
	var n:=NoiseTexture2D.new()
	n.noise=FastNoiseLite.new()
	n.noise.frequency=often
	n.seamless=true
	n.as_normal_map=bump>0.
	if bump>0.:n.bump_strength=bump
	return n

func _label(parent:Node3D,words:String,p:Vector3,scale_m:float)->Label3D:
	var l:=sign_at(p,words,scale_m)
	l.reparent(parent,false)
	l.position=p
	l.shaded=true
	l.modulate=Color("2d1f1a")
	l.outline_size=0
	return l

## Paper is never flat. Two sides: hers and his.
func _paper_sheet(s:Vector2)->Node3D:
	var node:=Node3D.new()
	view.add_child(node)
	var n:=12
	for side in 2:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for y in n+1:
			for x in n+1:
				var u:=x/float(n)
				var v:=y/float(n)
				var bend:=.011*pow(absf(u-.5)*2.,2.)-.005*sin(v*PI)+.0025*sin(u*9.+v*5.)
				st.set_uv(Vector2(u if side==0 else 1.-u,v))
				st.add_vertex(Vector3((u-.5)*s.x,(.5-v)*s.y,bend+(.0004 if side==0 else -.0004)))
		for y in n:
			for x in n:
				var a:=y*(n+1)+x
				for i in ([a,a+1,a+n+1,a+1,a+n+2,a+n+1] if side==0 else [a,a+n+1,a+1,a+1,a+n+1,a+n+2]):st.add_index(i)
		st.generate_normals()
		var m:=MeshInstance3D.new()
		m.mesh=st.commit()
		var skin:=StandardMaterial3D.new()
		skin.albedo_texture=load("res://assets/dressing/"+("june_chair" if side==0 else "test_log")+".png")
		skin.roughness=.95
		m.material_override=skin
		node.add_child(m)
	return node

# ---------------------------------------------------------------- light

## Every lamp is two lamps: one for the room and one for the room in the glass.
func _pair(p:Vector3,tone:String,reach:float,energy:float,which:String,shadow:=false):
	var two:=[]
	for side in 2:
		var l:=_lamp(p,tone,reach,0.)
		l.layers=Glass.HERE if side==0 else Glass.THERE
		l.omni_attenuation=1.2 if which in ["ceiling","hall"] else .95
		l.shadow_enabled=shadow
		l.shadow_bias=.04
		l.shadow_blur=1.6
		two.append(l)
	lamps.append([two[0],two[1],energy,which])

func _lights():
	_pair(Vector3(0,2.30,.75),"ffd9a6",6.5,1.15,"ceiling",true)
	for side in [-1,1]:
		_pair(Vector3(side*1.42,1.86,-2.62),"ffb472",5.2,1.35,"L" if side<0 else "R",true)
		_pair(Vector3(side*1.42,1.24,-2.62),"ffae68",4.4,.75,"L" if side<0 else "R")
		for i in 5:
			var both:=[]
			for there in 2:
				var b:Node3D=piece("Bulb") if side<0 and i==0 and there==0 else piece("Bulb").duplicate()
				if b.get_parent()==null:props.add_child(b)
				b.position=Vector3(side*1.508,1.+i*.27,-2.915)
				b.set_surface_override_material(0,_stuff("bulb"))
				b.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if there==0:glass.only_here(b)
				else:glass.only_there(b)
				both.append(b.get_surface_override_material(0))
			bulbs.append(both+[side,i])
	for n in [piece("Shade"),twins.Shade]:
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.set_surface_override_material(0,_stuff("opal"))
		opal.append(n.get_surface_override_material(0))
	_pair(Vector3(-.78,2.1,3.7),"ffc98a",3.6,1.6,"hall",true)

## How bright each lamp is now. Filaments take a moment, and one is always slower.
func _shine():
	var out:=0. if t<dark_until else 1.
	for side in 2:
		var p:float=power[side]*out
		(cam if side==0 else glass.eye).environment.ambient_light_energy=.17*(.22+.78*minf(p,1.))
		for l in lamps:
			var k:float
			match l[3]:
				"ceiling":k=lerpf(.80,.62,lit)*p
				"hall":k=door_open[side]
				_:k=lit*_favour(side,-1 if l[3]=="L" else 1)*p
			l[side].light_energy=l[2]*k
		opal[side].emission_energy_multiplier=1.5*p
		for b in bulbs:
			var warm:=smoothstep(.0,.5+.13*((b[3]*7)%4),t-lit_at)*lit
			# One has failed in the glass, and nobody has said so.
			if side==1 and b[2]>0 and b[3]==3 and told.has("bulb"):warm=.05
			b[side].emission_energy_multiplier=2.6*warm*p*_favour(side,b[2])
			b[side].albedo_color=Color("fff0d8")*(.35+.65*warm)

	# While both rooms are lit alike one lamp does for both. Its shadows are the expensive part.
	for l in lamps:
		var alike:bool=absf(l[0].light_energy-l[1].light_energy)<.002
		l[0].layers=Glass.HERE|Glass.THERE if alike else Glass.HERE
		l[0].visible=l[0].light_energy>.002
		l[1].visible=not alike and l[1].light_energy>.002 and glass.in_view()

func _favour(_side_of:int,_which:int)->float:return 1.

func _clock(dt:float,ticking:bool):
	tick+=dt
	for side in 2:
		var m:=8.*60.+21.+t/60. if side==0 or not told.has("clock") else 11.*60.+58.
		(piece("Hour") if side==0 else twins.Hour).rotation.z=m/720.*TAU
		(piece("Minute") if side==0 else twins.Minute).rotation.z=fmod(m,60.)/60.*TAU
	var whole:=floorf(tick)
	var k:=minf(1.,(tick-whole)*9.)
	piece("Second").rotation.z=(whole+k+.22*sin(k*PI))/60.*TAU
	if whole>floorf(tick-dt) and ticking:_at(load("res://audio/night/clink1_0.wav"),Vector3(.62,1.98,2.4),-37,2.4)

func _cut(seconds:float):
	dark_until=t+seconds
	_foley("switch_off",Vector3(-1.5,1.6,-2.9),-24)
