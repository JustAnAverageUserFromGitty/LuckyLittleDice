extends "res://scripts/rooms/worker.gd"
## The father's house: rooms, light, water, and everything in it that reflects. f095.gd is what happens there.
## Model: tools/build_house.py. Each reflecting thing is an entry of `glasses`:
##   glass (looking_glass.gd), faces (what the player sees), him (his double, seen in this one only), show (what he does there)
## Nothing that exists only in a glass is ever drawn in the house itself.
const Glass:=preload("res://scripts/rooms/looking_glass.gd")
const Maker:=preload("res://scripts/rooms/maker.gd")
const BLANK:=preload("res://assets/night/maker_blank.glb")
const GLASS:=preload("res://scripts/rooms/house_glass.gdshader")
const WALL:=preload("res://scripts/rooms/house_wall.gdshader")
const WOOD:=preload("res://scripts/rooms/joinery.gdshader")
const SINK:=Vector3(-1.9,.86,-2.36)
const STREAM:=Vector3(-1.9,.95,-2.394)
const OUT:=131072                     # what has come out of a glass: lit like what is in it
const CORD:=Vector3(-.80,1.305,-.02)
const LAMP:=Vector3(-4.20,.985,1.13)
var props:Node3D
var glasses:={}
var lights:={}                        # name: {light, shade, on, power, rooms}
var solid:Array[Rect2]=[]
var bus_echo:AudioEffectReverb
var loops:={}
var water:=0.
var stream:MeshInstance3D
var pool:MeshInstance3D
var drops:GPUParticles3D
var duvet:MeshInstance3D
var lid:ColorRect
var kin:OmniLight3D                  # what the wall he faces gives back. It falls on his doubles only
var lids:=0.                          # 0 shut, 1 open
var poses:=[]                         # [t, eye, yaw, pitch, hands]
const DEEPER:=3.5                    # how much further away the front of the long house is
var long_house:=false                 # house_long.glb, with a wing on both sides: tools/build_house.py
var ROOMS:={"bedroom":Rect2(-4.4,.3,3.7,3.6),"bathroom":Rect2(-3.1,-2.6,2.4,2.8),"hall":Rect2(-.7,-2.6,1.4,6.5),"living":Rect2(.7,-2.6,4.3,6.5)}

func piece(n:String)->Node3D:return props.get_node(n)

func here()->String:
	var p:=Vector2(cam.position.x,cam.position.z)
	for n in ROOMS:
		if ROOMS[n].has_point(p):return n
	return "hall"

func ground_at(p:Vector3)->String:
	var q:=Vector2(p.x,p.z)
	if ROOMS.bedroom.has_point(q) or Rect2(-.36,-.9,.72,3.6+(4. if long_house else 0.)).has_point(q) or long_house and Rect2(2.2,4.55,3.,2.1).has_point(q) or Rect2(1.55,-1.2,2.3,1.7).has_point(q):return "carpet"
	return "tile" if ROOMS.bathroom.has_point(q) else "wood"

const TIMBER:={"varnish":["4a2716","7a5234",1.,.50,.45],"floor":["6b4529","8a6a48",1.,.40,.75],"white":["c9c2b2","8d7a5f",.06,.42,.35],"gilt":["8f6a2c","4a2f16",.12,.62,.55],
	"paper1":["a59b7f","7b7150",0.,.1,0.],"paper2":["7f8a86","5c6963",0.,.1,0.],"paper3":["9a8468","785e42",0.,.1,0.]}
const PILE:={"carpet":["6a6a5c","3f4037",2],"rug":["6b3230","331c1e",2],"towel":["b9b29f","7d776a",2],"towel2":["5f7476","34464a",2],"tile":["bfbaad","aaa698",0],"tilefloor":["a8a594","2e3433",1],"ceiling":["b9b3a2","a39c8a",4],
	"linen":["a9a799","8a887c",3],"linen2":["b6b3a6","95938a",3],"curtain":["4c4538","2e2a22",3],"shower":["a9aba2","8a8c84",3],"sofa":["4d4f3f","31332a",3],"coat1":["2c3138","191c20",3],"coat2":["5a4a34","3a2f21",3],"slipper":["4a3a2c","2b2119",2],"shade":["c8ad80","a88c62",3]}
const PLAIN:={"brass":["a67c3e",.55,.34],"chrome":["b4b8b8",.42,.16],"ceramic":["c3bba6",0.,.22],"porcelain":["cdcbc1",0.,.10],"dark":["15110f",0.,.55],"black":["0c0c0e",0.,.32],"paper":["c9bfa3",0.,.9],"leather":["2c1b12",0.,.45],
	"red":["7c2620",0.,.75],"cloth1":["2f3d4c",0.,.8],"cloth2":["4e5a4c",0.,.8],"ivory":["cdbf9c",0.,.35],"soap":["b9b48c",0.,.30],"clay":["8a4c30",0.,.85],"leaf":["2c4424",0.,.55],"cord":["b5ab95",0.,.9],"glassy":["8fa09b",0.,.05]}

func _stuff(id:String)->Material:
	if mats.has(id):return mats[id]
	if TIMBER.has(id) or PILE.has(id):
		var m:=ShaderMaterial.new()
		var v:Array=TIMBER.get(id,PILE.get(id))
		m.shader=WOOD if TIMBER.has(id) else WALL
		m.set_shader_parameter("tone",Color(v[0]))
		m.set_shader_parameter("under",Color(v[1]))
		if TIMBER.has(id):
			for k in [["grain",v[2]],["gloss",v[3]],["wear",v[4]],["paper",1. if id.begins_with("paper") else 0.],["plank",.12 if v[2]>.5 else .02]]:m.set_shader_parameter(k[0],k[1])
		else:
			m.set_shader_parameter("kind",v[2])
			m.set_shader_parameter("gloss",.72 if v[2]<2 else .1)
		mats[id]=m
		return m
	var s:=StandardMaterial3D.new()
	var w:Array=PLAIN.get(id,["808080",0.,.7])
	s.albedo_color=Color(w[0])
	s.metallic=w[1]
	s.roughness=w[2]
	if id=="glassy":
		s.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		s.albedo_color.a=.22
	if id in ["leaf","paper"]:s.cull_mode=BaseMaterial3D.CULL_DISABLED
	mats[id]=s
	return s

func _dress(n:Node):
	for part in n.find_children("*","MeshInstance3D",true,false)+([n] if n is MeshInstance3D else []):
		for i in part.mesh.get_surface_count():part.set_surface_override_material(i,_stuff(str(part.mesh.surface_get_material(i).resource_name)))

func build_house():
	kin=_lamp(Vector3.ZERO,"ffe2bd",2.2,0.)
	kin.shadow_enabled=false
	kin.light_specular=.15
	kin.light_cull_mask=OUT
	for bit in Glass.LAYERS:kin.light_cull_mask|=bit
	props=load("res://assets/house/house_long.glb" if long_house else "res://assets/house/house.glb").instantiate()
	var d:=DEEPER if long_house else 0.
	view.add_child(props)
	await breathe()
	_dress(props)
	await breathe()
	for n in ["curtain","shower","shade","coat1","coat2"]:mats[n].shader=_double_sided(WALL)
	await breathe()
	for r in [Rect2(-.7,-2.6,.1,1.66),Rect2(-.7,-.16,.1,.66),Rect2(-.7,1.34,.1,2.56+d),Rect2(.6,-2.6,.1,2.65),Rect2(.6,1.15,.1,2.75+d),Rect2(-4.4,.2,3.7,.1),Rect2(-4.5,-2.7,1.4,2.9)]:
		walls.append(r)
		solid.append(r)
	for r in [Rect2(-4.4,1.46,1.97,1.5),Rect2(-4.36,.98,.44,.44),Rect2(-3.4,.3,1.0,.46),Rect2(-1.2,3.25+d,.4,.45),Rect2(-.6,2.2,.3,.8),Rect2(.36,2.06,.24,1.),Rect2(-2.2,-2.6,.6,.47),Rect2(-1.25,-2.6,.46,.55),
		Rect2(-3.03,-2.6,.5,.47),Rect2(-3.1,-1.6,.76,1.8),Rect2(1.8,-2.6,1.6,.5),Rect2(2.07,-.58,1.06,.56),Rect2(1.6,.80,2.,.95),Rect2(.7,1.7,.36,1.32),Rect2(4.3,-2.05,.3,.3),Rect2(4.25,2.4,.4,.4),
		Rect2(-1.5,.46,.8,.07),Rect2(-1.45,-.97,.75,.07)]:solid.append(r)
	bounds=Rect2(-4.2,-2.4,9.,6.02)
	if long_house:_wings()
	piece("DoorBed").rotation.y=-1.52
	piece("DoorBath").rotation.y=-1.50
	for n in ["FrameOval","FrameTall","FrameWide","FrameSmall","FrameOld"]:piece(n).hide()
	piece("Handle").position=SINK+Vector3(-.105,0,-.15)
	var other:=piece("Handle").duplicate()
	other.name="Handle2"
	props.add_child(other)
	other.position=SINK+Vector3(.105,0,-.15)
	await breathe()
	_lights()
	await breathe()
	_water()
	_duvet()
	await breathe()
	_lid()

## Where the walls of the long house stand, and what is in the part further away.
func _wings():
	bounds=Rect2(-6.4,-2.4,13.4,9.62)
	ROOMS={"bedroom":Rect2(-6.6,.3,5.9,7.1),"bathroom":ROOMS.bathroom,"hall":Rect2(-.7,-2.6,1.4,10.),"living":Rect2(.7,-2.6,6.5,10.)}
	for r in [Rect2(-6.8,.2,2.4,3.2),Rect2(5.,-2.7,2.4,6.1)]:
		walls.append(r)
		solid.append(r)
	for r in [Rect2(-6.6,3.88,.62,1.74),Rect2(-6.16,6.72,1.32,.68),Rect2(-5.67,6.22,.44,.46),Rect2(-4.70,6.36,.90,.80),Rect2(.33,4.0,.27,1.1),
		Rect2(2.93,4.75,1.54,1.70),Rect2(2.26,5.38,.44,.44),Rect2(4.93,5.56,.46,.46),Rect2(5.62,3.4,1.48,.50),Rect2(6.75,4.82,.45,1.56),Rect2(2.75,5.12,1.90,.96)]:solid.append(r)

func _double_sided(s:Shader)->Shader:
	var d:=Shader.new()
	d.code=s.code.replace("render_mode diffuse","render_mode cull_disabled,diffuse")
	return d

# ---------------------------------------------------------------- light

func _lit(n:String,p:Vector3,tone:String,reach_:float,power:float,rooms:Array,shade_:Node3D=null,shadow:=true):
	var l:=_lamp(p,tone,reach_,0.)
	l.omni_attenuation=1.15
	l.light_cull_mask=0xFFFFF
	l.shadow_enabled=shadow
	l.shadow_bias=.05
	l.shadow_blur=1.8
	l.light_size=.04
	var glow:Array=[]
	if shade_:
		for m in shade_.find_children("*","MeshInstance3D",true,false)+([shade_] if shade_ is MeshInstance3D else []):
			m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var s:=StandardMaterial3D.new()
			s.albedo_color=Color(tone).lerp(Color("c8ad80"),.6)
			s.roughness=.9
			s.cull_mode=BaseMaterial3D.CULL_DISABLED
			s.emission_enabled=true
			s.emission=Color(tone)
			s.emission_energy_multiplier=0.
			m.material_override=s
			glow.append(s)
	lights[n]={"light":l,"power":power,"on":0.,"to":0.,"rooms":rooms,"glow":glow,"dip":1.}

func _lights():
	var bed:=piece("LampShade")
	bed.position=Vector3(LAMP.x,.80,LAMP.z)
	_lit("lamp",Vector3(LAMP.x,.90,LAMP.z),"ffb56b",5.6,1.6,["bedroom"],bed)
	var stand_:=piece("FloorShade")
	stand_.position=Vector3(4.45,1.40,-1.9)
	_lit("living",Vector3(4.45,1.50,-1.9),"ffbd78",7.,1.5,["living"],stand_)
	var tube_:=block(Vector3(SINK.x,1.860,-2.560),Vector3(.56,.012,.034),"fff2dc")
	_lit("bath",Vector3(SINK.x,1.94,-2.36),"ffeed2",4.6,.62,["bathroom"],tube_)
	# White tiles, the basin and the mirror itself send light back into a face.
	_lit("bounce",Vector3(SINK.x,1.40,-2.52),"fff0da",2.4,.16,["bathroom"],null,false)
	lights.bounce.light.light_specular=0.
	var globe:=block(Vector3(0,2.28,.9),Vector3(.001,.001,.001),"ffdca8")
	globe.mesh=SphereMesh.new()
	globe.mesh.radius=.095
	globe.mesh.height=.18
	_lit("hall",Vector3(0,2.24,.9),"ffcf97",5.6,.80,["hall"],globe)
	var sconce:=block(Vector3(0,2.06,-2.50),Vector3(.30,.030,.050),"ffd9a0")
	_lit("sconce",Vector3(0,2.02,-2.36),"ffcf97",3.2,.62,["hall"],sconce,false)
	if long_house:
		# a second globe in the hall and a lamp over the table. They go on and off with the first ones
		var far_globe:=globe.duplicate()
		view.add_child(far_globe)
		far_globe.position.z=5.2
		_lit("hall2",Vector3(0,2.24,5.2),"ffcf97",5.6,.80,["hall"],far_globe)
		var hang:=stand_.duplicate()
		props.add_child(hang)
		hang.position=Vector3(3.7,1.62,5.6)
		var flex:=block(Vector3(3.7,2.19,5.6),Vector3(.006,.62,.006),"1a1614")
		flex.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_lit("living2",Vector3(3.7,1.72,5.6),"ffbd78",6.,1.1,["living"],hang)
	_lit("blue",Vector3(-3.1,1.7,3.45 if not long_house else 5.6),"86a0bd",5.2 if not long_house else 7.5,.34 if not long_house else .52,["bedroom"],null,false)      # what gets round the curtains
	var moon:=SpotLight3D.new()
	view.add_child(moon)
	moon.position=Vector3(7.2,3.2,.2)
	moon.look_at(Vector3(2.9,.2,.8))
	moon.light_color=Color("8fa8c4")
	moon.light_energy=2.2
	moon.spot_range=8.
	moon.spot_angle=26.
	moon.shadow_enabled=true
	lights.moon={"light":moon,"power":2.2,"on":1.,"to":1.,"rooms":["living"],"glow":[],"dip":1.}
	var night:=SpotLight3D.new()
	view.add_child(night)
	night.position=Vector3(-3.55,3.05,6.1) if not long_house else Vector3(-3.6,2.9,10.6)
	night.look_at(Vector3(-2.95,.35,1.4) if not long_house else Vector3(-3.0,.5,2.2))
	night.light_color=Color("93abc6")
	night.light_energy=5.5
	night.spot_range=9. if not long_house else 16.
	night.spot_angle=30.
	night.shadow_enabled=true
	night.shadow_blur=2.
	lights.night={"light":night,"power":5.5,"on":1.,"to":1.,"rooms":["bedroom"],"glow":[],"dip":1.}
	for n in ["hall","living","sconce","blue"]:switch(n,true)
	for n in lights:lights[n].on=lights[n].to

func switch(n:String,on:bool):
	lights[n].to=1. if on else 0.
	if n=="bath":lights.bounce.to=lights[n].to

func _shine(dt:float):
	var at:=here()
	for n in lights:
		var l:Dictionary=lights[n]
		if n.ends_with("2"):
			l.to=lights[n.trim_suffix("2")].to
			l.dip=lights[n.trim_suffix("2")].dip
		l.on=move_toward(l.on,l.to,dt*9.)
		l.light.light_energy=l.power*l.on*l.dip
		# A lamp two rooms away can't be seen from here, and neither can its shadows.
		l.light.visible=l.light.light_energy>.002 and (at in l.rooms or at=="hall" or "hall" in l.rooms)
		for g in l.glow:g.emission_energy_multiplier=(2.1 if n=="bath" else 1.3)*l.on*l.dip
		if l.light.visible and l.light is OmniLight3D:l.light.shadow_enabled=cam.position.distance_to(l.light.position)<5.5

# ---------------------------------------------------------------- what reflects

## size: of the whole reflecting plane. faces: [centre on that plane, size, {shader parameter: value}], or [] for one pane.
func mirror(n:String,p:Vector3,turn:float,size:Vector2,pixels:int,faces:=[],more:={}):
	var g:=Glass.new()
	g.there=Glass.LAYERS[glasses.size()]
	g.deep=more.get("deep",9.)
	view.add_child(g)
	g.position=p
	g.rotation.y=turn
	g.open(cam,size,Graphics.mirror(pixels))
	g.pane.hide()
	var shown:=[]
	for f in (faces if not faces.is_empty() else [[Vector2.ZERO,size,{}]]):
		var q:=MeshInstance3D.new()
		q.mesh=QuadMesh.new()
		q.mesh.size=f[1]
		var m:=ShaderMaterial.new()
		m.shader=GLASS
		m.set_shader_parameter("seen",g.picture.get_texture())
		m.set_shader_parameter("size",f[1])
		# The picture is as seen from behind the glass: its left is our right.
		var part:Vector2=f[1]/size
		m.set_shader_parameter("part",Vector4(.5-f[0].x/size.x-part.x*.5,.5-f[0].y/size.y-part.y*.5,part.x,part.y))
		for k in more.get("look",{}):m.set_shader_parameter(k,more.look[k])
		for k in f[2]:m.set_shader_parameter(k,f[2][k])
		q.material_override=m
		q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.add_child(q)
		q.position=Vector3(f[0].x,f[0].y,0)
		g.only_here(q)
		shown.append(m)
	glasses[n]={"glass":g,"faces":shown,"him":null,"blank":null,"show":"him","size":size,"since":t,"seen":0.,"told":false}
	return g

## His double for one glass. Made when the room is built, so nothing stops later.
func double(n:String,blank:=false):
	var d:Dictionary=glasses[n]
	for kind in (["him","blank"] if blank else ["him"]):
		var m:=Maker.new()
		if kind=="blank":m.body=BLANK
		view.add_child(m)
		for part in m.find_children("*","GeometryInstance3D",true,false):part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if n in ["bath","cheval"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		d.glass.only_there(m)
		m.hide()
		d[kind]=m

func line_of_sight(a:Vector3,b:Vector3)->bool:
	var p:=Vector2(a.x,a.z)
	var q:=Vector2(b.x,b.z)
	for r in walls:
		for e in [[r.position,Vector2(r.end.x,r.position.y)],[Vector2(r.end.x,r.position.y),r.end],[r.end,Vector2(r.position.x,r.end.y)],[Vector2(r.position.x,r.end.y),r.position]]:
			if Geometry2D.segment_intersects_segment(p,q,e[0],e[1])!=null:return false
	return true

func _awake(d:Dictionary)->bool:
	var g:Node3D=d.glass
	if d.get("away",false):return false
	var into:Vector3=g.global_transform.affine_inverse()*cam.global_position
	if into.z<=0. or into.length()>8.6:return false
	for k in [-.5,0.,.5]:
		if line_of_sight(cam.global_position,g.global_transform*Vector3(k*d.size.x*.96,0,.06)):return true
	return false

## Is the player looking into it, from near enough to notice?
func looking_into(n:String,near:=1.9,narrow:=.80)->bool:
	var g:Node3D=glasses[n].glass
	var d:=g.global_position-cam.global_position
	return glasses[n].glass.on and g.in_view() and d.length()<near and d.normalized().dot(-cam.global_basis.z)>narrow

func pose_now()->Dictionary:
	var hands:={}
	for side in arms:
		var a=arms[side]
		if a._weight>.01 and a.arm.visible:hands[side]={"raise":smoothstep(0.,.8,a._weight),"place":a.arm.global_transform,"curls":a.curl.duplicate()}
	return {"eye":cam.global_position,"yaw":cam.rotation.y,"pitch":cam.rotation.x,"hands":hands}

func pose_then(ago:float)->Dictionary:
	var when:=t-ago
	for i in range(poses.size()-1,0,-1):
		if poses[i-1][0]<=when:
			var a:Dictionary=poses[i-1][1]
			var b:Dictionary=poses[i][1]
			var u:=clampf((when-poses[i-1][0])/maxf(.0001,poses[i][0]-poses[i-1][0]),0.,1.)
			return {"eye":a.eye.lerp(b.eye,u),"yaw":lerp_angle(a.yaw,b.yaw,u),"pitch":lerpf(a.pitch,b.pitch,u),"hands":a.hands if u<.5 else b.hands}
	return poses[0][1] if not poses.is_empty() else pose_now()

## Call last, when the camera and the hands are where they will be drawn.
func reflect(dt:float):
	poses.append([t,pose_now()])
	while poses.size()>2 and poses[1][0]<t-1.6:poses.pop_front()
	var lit:=0.
	for n in lights:
		if here() in lights[n].rooms and n!="moon" and n!="night":lit=maxf(lit,lights[n].on*lights[n].dip*(.4 if n=="blue" else 1.))
	kin.global_position=cam.global_transform*Vector3(.10,.05,-.62)
	kin.light_energy=.15*lit*(0. if here()=="bathroom" else 1.)
	for n in glasses:
		var d:Dictionary=glasses[n]
		d.glass.on=_awake(d)
		d.glass.step(dt)
		var live:bool=d.glass.picture.render_target_update_mode==SubViewport.UPDATE_ALWAYS
		if live and looking_into(n,d.get("near",1.9),d.get("narrow",.80)) and d.glass.visible_at(Vector3(cam.global_position.x,cam.global_position.y-d.get("chin",.16),cam.global_position.z),-.04 if n!="hand" else .03):d.seen+=dt
		if d.has("shade"):_shade(d,live)
		for kind in ["him","blank","shade"]:
			var m=d.get(kind)
			if m==null:continue
			m.visible=live and (d.show==kind if kind!="shade" else d.get("shade_on",false))
			if not m.visible:
				m.set_meta("away",true)
				continue
			if m.get_meta("away",true):
				m.set_meta("away",false)
				m.place()
			var p:=act_in(n,d,dt,kind)
			m.step(dt,p.eye,p.yaw,p.pitch,p.will)

## What the one in glass `n` does now. The house is honest; f095.gd is not.
func act_in(_n:String,_d:Dictionary,_dt:float,_kind:="him")->Dictionary:return same(pose_now())

func _shade(_d:Dictionary,_live:bool):pass

func same(p:Dictionary,will:={})->Dictionary:
	var w:={"hands":p.hands}
	w.merge(will,true)
	return {"eye":p.eye,"yaw":p.yaw,"pitch":p.pitch,"will":w}

# ---------------------------------------------------------------- water, bedclothes, eyelids

func _water():
	stream=MeshInstance3D.new()
	var c:=CylinderMesh.new()
	c.top_radius=.0062
	c.bottom_radius=.0048
	c.height=.215
	c.radial_segments=14
	c.rings=24
	stream.mesh=c
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/water.gdshader")
	stream.material_override=m
	stream.position=STREAM-Vector3(0,.1075,0)
	stream.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(stream)
	pool=MeshInstance3D.new()
	var q:=PlaneMesh.new()
	q.size=Vector2(.30,.20)
	q.subdivide_width=2
	pool.mesh=q
	var w:=ShaderMaterial.new()
	w.shader=m.shader
	w.set_shader_parameter("flat_",1.)
	pool.material_override=w
	pool.position=SINK+Vector3(0,-.108,.040)
	view.add_child(pool)
	drops=GPUParticles3D.new()
	drops.amount=46
	drops.lifetime=.34
	var p:=ParticleProcessMaterial.new()
	p.direction=Vector3.UP
	p.spread=62.
	p.initial_velocity_min=.35
	p.initial_velocity_max=1.05
	p.gravity=Vector3(0,-9.8,0)
	p.scale_min=.4
	p.scale_max=1.2
	drops.process_material=p
	var s:=SphereMesh.new()
	s.radius=.0022
	s.height=.0048
	s.radial_segments=6
	s.rings=3
	var wet:=StandardMaterial3D.new()
	wet.albedo_color=Color(.75,.80,.80,.55)
	wet.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	wet.roughness=.05
	s.material=wet
	drops.draw_pass_1=s
	drops.position=STREAM-Vector3(0,.205,0)
	drops.emitting=false
	view.add_child(drops)
	for n in [stream,pool]:n.hide()

## `to`: how far the tap is open. `cut`: the height where hands catch it.
func _flow(to:float,dt:float,cut:=0.):
	water=move_toward(water,to,dt*2.6)
	stream.visible=water>.01
	pool.visible=water>.05
	drops.emitting=water>.4
	var bottom:=cut if cut>0. else STREAM.y-.212
	stream.scale=Vector3(sqrt(water)*1.15,(STREAM.y-bottom)/.215,sqrt(water)*1.15)
	stream.position.y=(STREAM.y+bottom)*.5
	drops.position.y=bottom+.006
	pool.material_override.set_shader_parameter("power",water)
	stream.material_override.set_shader_parameter("lit",lights.bath.on*lights.bath.dip)
	piece("Handle2").rotation.y=-water*1.5

func _duvet():
	duvet=MeshInstance3D.new()
	duvet.material_override=_stuff("linen2").duplicate()
	duvet.material_override.shader=_double_sided(WALL)
	duvet.material_override.set_shader_parameter("tone",Color("6d7768"))
	duvet.material_override.set_shader_parameter("under",Color("4b5347"))
	view.add_child(duvet)
	_throw(0.)

## k 0: over him. 1: thrown back to the far side. lying: how much of him is under it, if that isn't simply what the throw leaves.
func _throw(k:float,lying:=-1.):
	if lying<0.:lying=1.-k
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx:=44
	var nz:=48
	# One row of the cloth always lies exactly in the fold, or its edge would be a saw.
	var fold_row:=clampi(roundi(nz*(lerpf(1.0,2.28,k)-1.10)/2.12),1,nz-1)
	for j in nz+1:
		for i in nx+1:
			var u:=i/float(nx)
			var v:=j/float(nz)*1.0
			var x:=lerpf(-3.80,-2.50,u)
			var z:=lerpf(1.10,3.22,v)
			var crease:=lerpf(1.0,2.28,k)+.10*sin(u*5.+1.)+.16*(u-.5)
			if k>0. and crease>1.12:z=lerpf(1.10,crease,j/float(fold_row)) if j<=fold_row else lerpf(crease,3.22,(j-fold_row)/float(nz-fold_row))
			var y:=.535
			# Over the edges of the mattress it hangs.
			var over:=maxf(1.50-z,z-2.90)
			if over>0.:
				y-=minf(.13,over*.8)
				z=(1.50-minf(.05,over*.3) if z<2. else 2.90+minf(.05,over*.3))
			# Him, on his back, one knee a little up.
			var him:=exp(-pow((z-1.88)/.21,2.))*(.17-.05*u+.07*exp(-pow((u-.52)/.14,2.)))*lying
			var folds:=.014*sin(x*9.+z*6.+2.*sin(z*4.+x*3.))+.007*sin(z*17.-x*8.+1.5*sin(x*7.))
			y+=him+folds
			# Thrown: whatever is this side of the fold goes over it.
			var past:=crease-z
			if k>0. and past>0.:
				# Thick stuff: it goes round in a roll, not in a crease.
				var round_:=clampf(past/.13,0.,1.)
				z=crease+past*.62-.075*sin(PI*round_)
				y=lerpf(y,.60+.055*sin(PI*clampf(past/.9,0.,1.))+folds*1.6+.05*k*(1.-u),smoothstep(0.,1.,round_))
			st.set_uv(Vector2(x,z))
			st.add_vertex(Vector3(x,y,z))
	for j in nz:
		for i in nx:
			var a:=j*(nx+1)+i
			for e in [a,a+1,a+nx+1,a+1,a+nx+2,a+nx+1]:st.add_index(e)
	st.generate_normals()
	duvet.mesh=st.commit()

func _lid():
	lid=preload("res://scripts/rooms/eyelids.gd").new().put(self)

# ---------------------------------------------------------------- sound

func hum(n:String,path:String,db:float,at_:=Vector3.INF):
	var s=load(path)
	if s is AudioStreamWAV:
		s=s.duplicate()
		s.loop_mode=AudioStreamWAV.LOOP_FORWARD
		s.loop_begin=0
		s.loop_end=int(s.get_length()*s.mix_rate)
	elif s is AudioStreamMP3 or s is AudioStreamOggVorbis:
		s=s.duplicate()
		s.loop=true
	var p:Node
	if at_==Vector3.INF:p=AudioStreamPlayer.new()
	else:
		p=AudioStreamPlayer3D.new()
		p.position=at_
		p.unit_size=1.6
		p.max_distance=16.
	(self if at_==Vector3.INF else view).add_child(p)
	p.stream=s
	p.bus=sound_bus
	p.volume_db=-80.
	p.play()
	loops[n]={"p":p,"db":db,"k":0.,"at":at_}

func level(n:String,k:float,dt:float,quick:=5.):
	var l:Dictionary=loops[n]
	l.k=lerpf(l.k,k,1.-exp(-dt*quick))
	var w:=behind_wall(l.at) if l.at!=Vector3.INF else 0.
	l.p.volume_db=l.db+linear_to_db(maxf(1e-5,l.k*game.sfx.sfx_vol))-10.*w
	if l.at!=Vector3.INF:l.p.attenuation_filter_cutoff_hz=lerpf(12000.,600.,w)

func foley(n:String,p:Vector3,db:float,pace:=1.):_at(steps.pick("res://audio/foley/"+n),p,db,pace*ear.randf_range(.97,1.03))
func house_sound(n:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/night/"+n+".wav"),p,db,pace)

func _acoustics(bus:int):
	bus_echo=AudioEffectReverb.new()
	bus_echo.room_size=.28
	bus_echo.damping=.6
	bus_echo.wet=.06
	bus_echo.hipass=.15
	AudioServer.add_bus_effect(bus,bus_echo)
	var safe:=AudioEffectHardLimiter.new()
	safe.ceiling_db=-3.
	AudioServer.add_bus_effect(bus,safe)

func _space(dt:float):
	var r:String=here()
	var to:Vector3={"bathroom":Vector3(.46,.16,.24),"hall":Vector3(.40,.45,.11),"bedroom":Vector3(.25,.85,.035),"living":Vector3(.42,.70,.07)}[r]
	var k:=1.-exp(-dt*4.)
	bus_echo.room_size=lerpf(bus_echo.room_size,to.x,k)
	bus_echo.damping=lerpf(bus_echo.damping,to.y,k)
	bus_echo.wet=lerpf(bus_echo.wet,to.z,k)

func _silence():
	for l in loops.values():l.p.stop()

# ---------------------------------------------------------------- walking round the furniture

func _near(p:Vector3,reach_:=1.,narrow:=.55)->bool:
	var d:=p-cam.position
	return Vector2(d.x,d.z).length()<reach_ and d.normalized().dot(-cam.global_basis.z)>narrow

func _collide(prev:Vector3,to:Vector2)->Vector2:
	var was:=Vector2(prev.x,prev.z)
	for r in solid:
		var wide:=r.grow(.20)
		if not wide.has_point(to) or wide.has_point(was):continue
		if not wide.has_point(Vector2(was.x,to.y)):to.x=was.x
		elif not wide.has_point(Vector2(to.x,was.y)):to.y=was.y
		else:return was
	return to
