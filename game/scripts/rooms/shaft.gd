extends "res://scripts/rooms/worker.gd"
## The excavation around the platform in f014.gd. Floor y=0, shaft axis x=0 z=-20.8, the line drops past the right rail.
##   pull       0..1, how far the drop has stretched for his eyes. sunk(y) is where a true height appears.
##   lamps_to   lamps above this height are dark
##   station(turn,y) the place of another platform round the shaft. Each one is TURN further on.
const AXIS:=Vector3(0,0,-20.8)
const R:=24.
const TURN:=.158
const WINCH:=Vector3(1.42,0,-1.95)
const LINE:=Vector3(2.35,1.965,-2.50)        # where the line leaves the sheave
const PAGE:=Vector3(.55,1.0425,-4.2957)
const HEIGHT:=.48                            # of the weight, eye to foot
var pull:=0.
var lamps_to:=-2.
var dark_below:=-9999.                       # and so are the ones below this
var clock:=0.
var props:Node3D
var deck:Node3D
var watchers:Array[ShaderMaterial]=[]        # every material that knows `pull`
var loops:={}
var cold_spark:MultiMeshInstance3D           # the lamps over the landings, the one at 20 m first
var paint:={}
var hung:=[]                                 # [node, true height]: things too stiff to stretch, placed by hand every frame
const MARKS:={20:.66,40:-1.02,60:1.30,80:-.46,100:.50,130:2.30,160:-1.45,200:.82,240:-.38,290:1.75,340:.44,400:-.7}   # true depth: angle round the shaft

func piece(n:String)->Node3D:return deck.get_node(n)
## What is left of any light at this depth. Must match reach() in the shaders.
func reach(y:float)->float:return exp(minf(0.,y+3.)/34.)*(1.-smoothstep(38.,92.,-y))

func sunk(y:float)->float:
	var d:=maxf(0.,-y-2.5)
	return y-pull*(1.+drawn)*1.15*d*d/(d+7.)

func station(turn:float,y:float)->Transform3D:
	var b:=Basis(Vector3.UP,turn)
	return Transform3D(b,AXIS-b*AXIS+Vector3(0,y,0))

## Where the line from this platform meets the one below.
func landing()->Vector3:
	var p:=station(TURN,0.).affine_inverse()*LINE
	return Vector3(p.x,0,p.z)

const COAT:={"steel":["55605c","472f20",0.,.40,.6],"rail":["b98a1e","4a2c1a",0.,.46,.85],"green":["2f4a3c","5a4a3a",0.,.52,.75],"warn":["a87c1c","43301f",0.,.35,1.],
	"door":["5b5f55","4a2f20",0.,.40,.7],"rawwood":["7a5b3a","8a6743",1.,.22,.3],"enamel":["39473f","6a6a60",0.,.6,.4]}
const PLAIN:={"grate":["4b4f4e",.75,.46],"tread":["2f3131",.45,.72],"rawsteel":["8b8d8c",.9,.34],"brass":["a3793c",.95,.36],"dark":["141313",0.,.5],"paper":["6f6754",0.,.92],"lead":["5d6064",.7,.52],
	"rubber":["191716",0.,.75],"tin":["8c8f90",.9,.35],"rust":["5d3a28",.55,.7],"line":["8d7750",0.,.95],"red":["a4231a",0.,.45],"greenbtn":["2f8a4c",0.,.4],"yellow":["c9962a",0.,.4],"pencil":["c8a779",0.,.8],"eraser":["b4635c",0.,.9]}

func _stuff(id:String)->Material:
	if paint.has(id):return paint[id]
	var out:Material
	if COAT.has(id):
		var m:=ShaderMaterial.new()
		m.shader=preload("res://scripts/rooms/joinery.gdshader")
		var v:Array=COAT[id]
		for k in [["tone",Color(v[0])],["under",Color(v[1])],["grain",v[2]],["gloss",v[3]],["wear",v[4]],["paper",0.],["plank",.03]]:m.set_shader_parameter(k[0],k[1])
		out=m
	elif id in ["concrete","iron","void","sheet","tubelight"]:
		var m:=ShaderMaterial.new()
		m.shader=preload("res://scripts/rooms/shaft_wall.gdshader")
		m.set_shader_parameter("kind",{"concrete":0,"iron":1,"void":2,"sheet":3,"tubelight":4}[id])
		watchers.append(m)
		out=m
	else:
		var s:=StandardMaterial3D.new()
		var lit:Dictionary={"bulb":["ffcf8e",3.4],"glow":["ffb45e",4.5],"redlamp":["ff3a22",2.2],"pitglow":["ffb066",3.]}
		if lit.has(id):
			s.albedo_color=Color(lit[id][0])
			s.emission_enabled=true
			s.emission=Color(lit[id][0])
			s.emission_energy_multiplier=lit[id][1]
		else:
			var w:Array=PLAIN.get(id,["808080",0.,.7])
			s.albedo_color=Color(w[0])
			s.metallic=w[1]
			s.roughness=w[2]
		out=s
	paint[id]=out
	return out

## Take a part out of the model file and put it in the room.
func _take(n:String,into:Node)->Node3D:
	var p:=props.get_node(n)
	p.owner=null
	props.remove_child(p)
	into.add_child(p)
	return p

func dig():
	props=load("res://assets/shaft/shaft.glb").instantiate()
	for part in props.find_children("*","MeshInstance3D",true,false):
		for i in part.mesh.get_surface_count():part.set_surface_override_material(i,_stuff(str(part.mesh.surface_get_material(i).resource_name)))
	await breathe()
	deck=Node3D.new()
	view.add_child(deck)
	for n in ["Deck","Plate","WorkLamp","Winch","Up","Down","Drum","Crank","Brake","Davit","Sheave","Tin","Log","Paper","Doorway"]:_take(n,deck)
	await breathe()
	_lining()
	await breathe()
	_lamps()
	await breathe()
	for i in 4:
		var m:=MeshInstance3D.new()
		var disc:=CylinderMesh.new()
		disc.top_radius=R-.2
		disc.bottom_radius=R-.2
		disc.height=.01
		disc.radial_segments=40
		m.mesh=disc
		var a:=ShaderMaterial.new()
		a.shader=preload("res://scripts/rooms/shaft_air.gdshader")
		a.set_shader_parameter("seed",i*7.3)
		a.set_shader_parameter("thick",.34+.07*i)
		m.material_override=a
		m.extra_cull_margin=900.
		watchers.append(a)
		view.add_child(m)
		m.position=AXIS+Vector3(0,[-74.,-138.,-224.,-340.][i],0)
	await breathe()
	_works()
	await breathe()
	_rain()

func _many(n:String,places:Array,far:=0.):
	if places.is_empty():return
	var source:MeshInstance3D=props.get_node(n)
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=source.mesh.duplicate()
	for i in mm.mesh.get_surface_count():mm.mesh.surface_set_material(i,source.get_surface_override_material(i))
	mm.instance_count=places.size()
	var low:float=places[0].origin.y
	var high:=low
	for i in places.size():
		mm.set_instance_transform(i,places[i])
		low=minf(low,places[i].origin.y)
		high=maxf(high,places[i].origin.y)
	if low<0.:low*=2.3                       # room to stretch
	var node:=MultiMeshInstance3D.new()
	node.multimesh=mm
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb=AABB(Vector3(-R-1,low,-R-22),Vector3(2*R+2,high-low+9.,2*R+2))
	if far>0.:node.visibility_range_end=far
	view.add_child(node)

func at_wall(angle:float,y:float)->Transform3D:
	return Transform3D(Basis(Vector3.UP,angle+PI),AXIS+Vector3(sin(angle)*R,y,cos(angle)*R))

func _lining():
	for chunk in 10:
		var by:={"WallA":[],"WallB":[],"WallC":[],"WallD":[],"WallE":[],"WallF":[],"WallG":[],"Walk":[]}
		for row in 10:
			var i:=-75+chunk*10+row
			for k in 24:
				var h:=posmod(i*31+k*57+i*k*7,29)
				var n:="WallA" if posmod(i,5)==2 or posmod(i,11)==0 else ("WallE" if h<23 else ("WallF" if h<25 else "WallG"))
				# The ladder and the big pipes move over every so often, as they do when three crews build one hole.
				var shift:=posmod(floori(i/7.),3)
				if k in [2+shift,15-shift]:n="WallB"
				elif k in [6+shift,20-shift]:n="WallD"
				elif h<3 and k>1 and k<23:n="WallC"
				by[n].append(at_wall(k*TAU/24.,i*8.))
				# Walkways go part of the way round and stop, never two alike.
				var level:=floori(i/3.)
				var first:=posmod(level*7+3,24)
				if posmod(i,3)==posmod(level,2) and posmod(k-first,24)<5+posmod(level*5,9) and not (k in [0,1,2,23] and i>-16):by.Walk.append(at_wall(k*TAU/24.,i*8.))
		for n in by:_many(n,by[n])
	# Dead cables down the middle. They give the eye something to slide along.
	for c in [Vector3(5.,0,-13.),Vector3(9.5,0,-22.),Vector3(-6.,0,-27.),Vector3(1.5,0,-17.)]:
		var m:=MeshInstance3D.new()
		var tube:=CylinderMesh.new()
		tube.top_radius=.045
		tube.bottom_radius=.045
		tube.height=800.
		tube.radial_segments=6
		tube.rings=260
		m.mesh=tube
		m.material_override=_stuff("iron")
		m.extra_cull_margin=600.
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		view.add_child(m)
		m.position=c+Vector3(0,-200,0)

## What tells you how big it is: a lift mast, bridges, landings with their depth painted beside them, ducts, old cables.
func _works():
	var mast:=[]
	for i in range(-62,4):mast.append(Transform3D(Basis(Vector3.UP,.4),Vector3(9.2,i*8.,-10.5)))
	_many("Mast",mast)
	_many("Cage",[Transform3D(Basis(Vector3.UP,.4),Vector3(9.2,-93.,-10.5)+Basis(Vector3.UP,.4)*Vector3(1.95,0,0))])
	var bridges:=[]
	for b in [[-31.,.95,11.],[-67.,2.35,7.],[-118.,.35,13.],[-171.,1.75,4.],[-232.,2.75,9.],[-318.,.9,6.]]:
		var turn:=Basis(Vector3.UP,b[1])
		for k in [-1,0,1]:bridges.append(Transform3D(turn,AXIS+turn*Vector3(k*14.6,b[0],b[2])))
	_many("Bridge",bridges)
	var stages:=[]
	var cold:=[]
	for depth in MARKS:
		var at:=at_wall(MARKS[depth],-depth)
		stages.append(at)
		cold.append(Transform3D(Basis(),at*Vector3(.5,2.72,.42)))
		var sign:=Label3D.new()
		sign.font=preload("res://assets/fonts/DroidSerif-Bold.ttf")
		sign.text=str(depth)
		sign.font_size=160
		sign.pixel_size=.0135
		sign.outline_size=0
		sign.modulate=Color("8f8a78",.85*reach(-depth))
		sign.shaded=false
		sign.double_sided=false
		view.add_child(sign)
		sign.transform=Transform3D(at.basis,at*Vector3(.4,4.15,.09))
		hung.append([sign,sign.position.y])
		# And on the floor of the landing, where it can be read from above.
		var flat:Label3D=sign.duplicate()
		flat.pixel_size=.0115
		view.add_child(flat)
		flat.transform=Transform3D(at.basis*Basis(Vector3.RIGHT,-PI/2),at*Vector3(-.15,.06,1.62))
		hung.append([flat,flat.position.y])
		if depth<=40:
			var l:=OmniLight3D.new()
			view.add_child(l)
			l.position=at*Vector3(.5,2.3,1.2)
			l.light_color=Color("d4ebe6")
			l.light_energy=2.0*reach(-depth)
			l.omni_range=13.
			l.omni_attenuation=1.2
			hung.append([l,l.position.y])
	_many("Stage",stages)
	cold_spark=_cloud(cold,Vector2.ONE,glow_stuff("bfe4df",1.5,.85,false))
	var ducts:=[]
	for i in range(-13,1):ducts.append(at_wall(-.86,i*8.))
	for i in range(-44,-7):ducts.append(at_wall(1.02,i*8.))
	for i in range(-70,-21):ducts.append(at_wall(-.24,i*8.))
	_many("Duct",ducts)
	_many("Elbow",[at_wall(-.86,-112.),at_wall(1.02,-360.)])
	var swags:=[]
	for s in [[-14.,.8,Vector3(9.,0,-9.)],[-27.,2.5,Vector3(-4.,0,-16.)],[-49.,.2,Vector3(6.,0,-24.)],[-88.,1.5,Vector3(12.,0,-14.)],[-104.,2.9,Vector3(0.,0,-30.)],[-150.,.9,Vector3(3.,0,-12.)]]:
		swags.append(Transform3D(Basis(Vector3.UP,s[1]),s[2]+Vector3(0,s[0],0)))
	_many("Swag",swags)
	# Two warning lights a long way down, not quite in step.
	var far:=Node3D.new()
	view.add_child(far)
	for p in [[Vector3(9.2,-182.,-10.5),.0],[AXIS+Vector3(-15.,-263.,-9.),1.7]]:
		var red:=spark(far,p[0],"ff3a24",2.6,0.)
		red.set_meta("beat",p[1])
		hung.append([red,p[0].y])

func lamp_at(row:int,col:int)->Vector3:
	var a:=(col*25.133+posmod(row,2)*12.566)/R
	return AXIS+Vector3(sin(a)*(R-.46),6.+16.*row,cos(a)*(R-.46))

func dead(row:int,col:int)->bool:return posmod(row*7+col*3,5)==0 or posmod(row*5+col*7,3)==0 or (row<-2 and posmod(row*3+col*5,4)!=0)   # fewer and fewer work; shaft_wall knows the same rule

func _lamps():
	var bodies:=[]
	var sparks:=[]
	for row in range(-38,13):
		for col in 6:
			if dead(row,col):continue
			var p:=lamp_at(row,col)
			bodies.append(at_wall(atan2(p.x-AXIS.x,p.z-AXIS.z),p.y))
			sparks.append(Transform3D(Basis(),p))
	_many("PitLamp",bodies)
	_cloud(sparks,Vector2.ONE,glow_stuff("ffa050",1.3,1.15,false))

func _cloud(places:Array,size:Vector2,stuff:ShaderMaterial)->MultiMeshInstance3D:
	var quad:=QuadMesh.new()
	quad.size=size
	quad.material=stuff
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=quad
	mm.instance_count=places.size()
	for i in places.size():mm.set_instance_transform(i,places[i])
	var node:=MultiMeshInstance3D.new()
	node.multimesh=mm
	node.custom_aabb=AABB(Vector3(-30,-1500,-50),Vector3(60,1800,60))
	view.add_child(node)
	return node

func glow_stuff(tone:String,size:float,strength:float,one:=true)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/shaft_glow.gdshader")
	m.set_shader_parameter("tone",Color(tone))
	m.set_shader_parameter("size",size)
	m.set_shader_parameter("strength",strength)
	m.set_shader_parameter("one",one)
	if not one:watchers.append(m)
	return m

func spark(parent:Node3D,p:Vector3,tone:String,size:float,strength:float)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	m.mesh=QuadMesh.new()
	m.material_override=glow_stuff(tone,size,strength)
	m.extra_cull_margin=20.
	parent.add_child(m)
	m.position=p
	return m

## Water falling past. Each drop is a short streak, and it takes a long time to leave.
func _rain():
	var s:=ShaderMaterial.new()
	s.shader=preload("res://scripts/rooms/shaft_drip.gdshader")
	watchers.append(s)
	var g:=RandomNumberGenerator.new()
	g.seed=5
	var places:=[]
	for i in 150:
		var a:=g.randf()*TAU
		var r:=sqrt(g.randf())*21.
		var p:=AXIS+Vector3(sin(a)*r,g.randf()*97.,cos(a)*r)
		if i%3==0:p=Vector3(g.randf_range(2.2,7.),p.y,g.randf_range(-8.,1.))
		places.append(Transform3D(Basis(),p))
	_cloud(places,Vector2(.009,.34),s)

func make_line()->ShaderMaterial:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=220
	for i in n+1:
		var v:=pow(i/float(n),3.)            # close together near the top, where it can hang slack
		for s in 2:
			st.set_uv(Vector2(s,v))
			st.add_vertex(Vector3(s,v,0))
	for i in n:
		for k in [0,1,2,1,3,2]:st.add_index(i*2+k)
	var m:=MeshInstance3D.new()
	m.mesh=st.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://scripts/rooms/shaft_line.gdshader")
	m.material_override=mat
	m.custom_aabb=AABB(Vector3(-100,-2000,-100),Vector3(200,4000,200))
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(m)
	mat.set_meta("node",m)
	return mat

## How far the drop is pulled out this frame. Grows as long as he looks, and has no end of its own.
var drawn:=0.
func air(dt:float):
	clock+=dt
	for h in hung:
		h[0].position.y=sunk(h[1])
		h[0].visible=h[0] is Label3D or h[1]>=dark_below
		if h[0].has_meta("beat"):h[0].material_override.set_shader_parameter("strength",1.5*pow(maxf(0.,sin(clock*1.9+h[0].get_meta("beat"))),10.))
	for m in watchers:
		m.set_shader_parameter("pull",pull*(1.+drawn))
		m.set_shader_parameter("lit_to",lamps_to)
		m.set_shader_parameter("lit_from",dark_below)
		m.set_shader_parameter("clock",clock)

func _exit_tree():
	super()
	if is_instance_valid(props):props.free()

# ---------------------------------------------------------------- sound

func snd(n:String)->AudioStream:return load(n if n.begins_with("res://") else "res://audio/shaft/"+n+".wav")
func ring(n:String,p:Vector3,db:float,pace_:=1.):_at(snd(n),p,db,pace_)

func loop(n:String,db:float):
	var s:AudioStreamWAV=snd(n).duplicate()
	s.loop_mode=AudioStreamWAV.LOOP_FORWARD
	s.loop_begin=0
	s.loop_end=int(s.get_length()*s.mix_rate)
	var p:=AudioStreamPlayer.new()
	add_child(p)
	p.stream=s
	p.bus=sound_bus
	p.volume_db=-80.
	p.set_meta("to",db)
	p.play()
	loops[n]=p

## level 0..1 of each loop's own loudness, reached smoothly.
func level(n:String,k:float,dt:float,quick:=6.):
	var p:AudioStreamPlayer=loops[n]
	var now:=lerpf(p.get_meta("k",0.),k,1.-exp(-dt*quick))
	p.set_meta("k",now)
	p.volume_db=linear_to_db(maxf(1e-5,now*game.sfx.sfx_vol))+float(p.get_meta("to"))

func _silence():
	for p in loops.values():p.stop()

func _acoustics(bus:int):
	var big:=AudioEffectReverb.new()
	big.room_size=.94
	big.damping=.42
	big.wet=.20
	big.dry=.92
	big.spread=1.
	big.predelay_msec=90.
	AudioServer.add_bus_effect(bus,big)
	# The far wall answers, and then the one behind it.
	var back:=AudioEffectDelay.new()
	back.dry=1.
	back.feedback_active=false
	back.tap1_delay_ms=340.
	back.tap1_level_db=-15.
	back.tap1_pan=-.5
	back.tap2_delay_ms=910.
	back.tap2_level_db=-20.
	back.tap2_pan=.6
	AudioServer.add_bus_effect(bus,back,0)
	var safe:=AudioEffectHardLimiter.new()
	safe.ceiling_db=-3.
	AudioServer.add_bus_effect(bus,safe)

func _footfall():
	ground="steel"          # somebody really walking on a grating
	super()
